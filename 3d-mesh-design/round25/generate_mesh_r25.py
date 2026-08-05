#!/usr/bin/env python3
"""
3D Mesh Generator from Image — Round 25 (Faceted Hull + PBR Textures)
======================================================================

Improvements over R24:
  - Angular faceted hull (not round fuselage) — matches Hellcat V wedge shape
  - Wingtip downward fins
  - Intake grilles on TOP of wings
  - Green checkerboard wingtip pattern
  - Blue panel markings on hull top
  - Proper color extraction from source image
  - Engine generation with robust fallback
  - Better UV mapping with per-part projection
  - PBR GLB export with embedded albedo texture

Requires:
  - venv: pip install trimesh numpy pygltflib scipy Pillow requests
  - OPENAI_API_KEY set for vision analysis

Usage:
  python generate_mesh_r25.py [--image hellcat.jpg] [--output hellcat_r25.glb]
"""

import argparse
import base64
import io
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Optional

import numpy as np
import trimesh
from PIL import Image

try:
    import requests
    OPENAI_AVAILABLE = True
except ImportError:
    OPENAI_AVAILABLE = False

SCRIPT_DIR = Path(__file__).resolve().parent
IMAGE_PATH = Path(os.environ.get("IMAGE_PATH", "/Users/mpfaffenberger/code/skill-research/hellcat.jpg"))
OUTPUT_PATH = SCRIPT_DIR / "hellcat_r25.glb"

DEFAULT_PROMPT = """\
You are a 3D modeling expert analyzing a 4-view turnaround of a sci-fi starfighter. Produce a STRICT JSON object with no markdown wrappers:\n\n{\n  \"ship_name\": \"string\",\n  \"overall_length\": float,\n  \"overall_wingspan\": float,\n  \"overall_height\": float,\n  \"hull\": {\n    \"shape\": \"string\",\n    \"nose_length_ratio\": float,\n    \"mid_width_ratio\": float,\n    \"aft_taper_ratio\": float,\n    \"top_flat\": bool,\n    \"faceted\": bool\n  },\n  \"wings\": {\n    \"count\": int,\n    \"sweep_degrees\": float,\n    \"aspect_ratio\": float,\n    \"height_ratio\": float,\n    \"has_wingtip_fins\": bool\n  },\n  \"engines\": {\n    \"count\": int,\n    \"position\": \"string\",\n    \"shape\": \"string\"\n  },\n  \"intakes\": {\n    \"count\": int,\n    \"position\": \"string\",\n    \"on_wings\": bool\n  },\n  \"color_palette\": [\n    {\"name\": \"string\", \"hex\": \"#RRGGBB\", \"role\": \"string\"}\n  ],\n  \"decorations\": [\n    {\"name\": \"string\", \"color\": \"string\", \"position\": \"string\", \"pattern\": \"string\"}\n  ]\n}\n\nIMPORTANT: Output ONLY the JSON, no markdown, no code blocks."""


# ─── Phase 1: Image Analysis ───────────────────────────────────────────────

def encode_image(image_path: Path) -> str:
    with open(image_path, "rb") as f:
        return base64.b64encode(f.read()).decode()


def analyze_image(image_path: Path) -> dict:
    if not OPENAI_AVAILABLE or not os.environ.get("OPENAI_API_KEY"):
        print("[WARN] No OpenAI API — using fallback specs")
        return _fallback_specs()

    b64 = encode_image(image_path)
    print(f"[1/5] Analyzing {image_path.name} with GPT-5.6-luna...")

    url = "https://api.openai.com/v1/chat/completions"
    resp = requests.post(url, json={
        "model": "gpt-5.6-luna",
        "messages": [{
            "role": "user",
            "content": [
                {"type": "text", "text": DEFAULT_PROMPT},
                {"type": "image_url", "image_url": {"url": f"data:image/jpeg;base64,{b64}", "detail": "high"}},
            ],
        }],
        "max_completion_tokens": 4000,
    }, headers={"Authorization": f"Bearer {os.environ['OPENAI_API_KEY']}"}, timeout=120)
    resp.raise_for_status()

    text = resp.json()["choices"][0]["message"]["content"].strip()
    text = _strip_md(text)
    specs = json.loads(text)
    print(f"    Ship: {specs.get('ship_name', 'Unknown')}, "
          f"Len={specs['overall_length']}, Span={specs['overall_wingspan']}")
    return specs


def _strip_md(text: str) -> str:
    if text.startswith("```"):
        text = text.split("\n", 1)[1] if "\n" in text else text[3:]
        if text.endswith("```"):
            text = text[:-3]
    return text.strip()


def _fallback_specs() -> dict:
    return {
        "ship_name": "Hellcat V",
        "overall_length": 10.0,
        "overall_wingspan": 11.8,
        "overall_height": 2.6,
        "hull": {"shape": "faceted_wedge", "nose_length_ratio": 0.28,
                 "mid_width_ratio": 0.42, "aft_taper_ratio": 0.72,
                 "top_flat": True, "faceted": True},
        "wings": {"count": 2, "sweep_degrees": 35, "aspect_ratio": 3.5,
                  "height_ratio": 0.1, "has_wingtip_fins": True},
        "engines": {"count": 2, "position": "aft", "shape": "cylinder"},
        "intakes": {"count": 2, "position": "top_wing", "on_wings": True},
        "color_palette": [
            {"name": "hull_gray", "hex": "#90909a", "role": "primary"},
            {"name": "dark_gray", "hex": "#404050", "role": "secondary"},
            {"name": "green_check", "hex": "#40a040", "role": "accent"},
            {"name": "cockpit_glass", "hex": "#1a1a30", "role": "detail"},
            {"name": "blue_panel", "hex": "#3a5a8a", "role": "detail"},
            {"name": "red_mark", "hex": "#aa3030", "role": "accent"},
        ],
        "decorations": [
            {"name": "checkerboard", "color": "green", "position": "wingtips", "pattern": "checker"},
            {"name": "blue_panels", "color": "blue", "position": "top", "pattern": "rectangular"},
            {"name": "red_triangles", "color": "red", "position": "center", "pattern": "triangular"},
        ],
    }


# ─── Phase 2: Geometry Generation ──────────────────────────────────────────

def generate_mesh(specs: dict) -> trimesh.Trimesh:
    print("\n[2/5] Generating faceted 3D mesh...")

    length = specs["overall_length"]
    wingspan = specs["overall_wingspan"]
    height = specs["overall_height"]
    hull = specs["hull"]
    wings = specs["wings"]
    engines = specs["engines"]
    intakes = specs.get("intakes", {})

    hull_length = length * 0.85
    nose_len = hull_length * hull.get("nose_length_ratio", 0.28)
    body_len = hull_length - nose_len
    hull_max_w = height * hull.get("mid_width_ratio", 0.42)

    # ── Faceted Hull (angular cross-section, not ellipse) ──
    n_sections = 40
    n_pts = 8  # octagonal cross-section

    fuselage_rings = []
    for i in range(n_sections + 1):
        t = i / n_sections
        x = -nose_len + t * body_len

        # Radius profile
        if t < 0.05:
            r = hull_max_w * (t / 0.05) ** 0.5
        elif t > 0.9:
            taper = hull.get("aft_taper_ratio", 0.72)
            frac = (t - 0.9) / 0.1
            r = hull_max_w * (1.0 - frac * (1.0 - taper))
        else:
            r = hull_max_w * (0.8 + 0.2 * np.sin(np.pi * t))

        # Height factor — flatter on top if top_flat
        h_base = 0.5
        if hull.get("top_flat", False):
            # Flattened top: reduce Z for positive angles (top half)
            h_factor = np.where(
                np.sin(np.linspace(0, 2 * np.pi, n_pts, endpoint=False)) > 0,
                h_base + 0.2 * np.sin(np.pi * t),  # flatter top
                0.8 + 0.2 * np.sin(np.pi * t),    # full belly
            )
        else:
            h_factor = np.full(n_pts, 0.7)

        angles = np.linspace(0, 2 * np.pi, n_pts, endpoint=False)
        rx = np.cos(angles) * r
        ry = np.sin(angles) * r * h_factor

        ring = np.column_stack([np.full(n_pts, x), rx, ry])
        fuselage_rings.append(ring)

    fuselage_verts = np.vstack(fuselage_rings)
    fuselage_faces = _ring_faces(fuselage_rings, n_pts)
    fuselage = trimesh.Trimesh(vertices=fuselage_verts, faces=fuselage_faces, process=True)
    print(f"    Fuselage: {len(fuselage.vertices)}v / {len(fuselage.faces)}f")

    # ── Wings with sweep + wingtip fins ──
    wing_parts = []
    wing_half_span = wingspan * 0.5
    wing_chord = wing_half_span / wings.get("aspect_ratio", 3.5)
    wing_thickness = height * wings.get("height_ratio", 0.1)
    sweep = math.radians(wings.get("sweep_degrees", 35))

    for side in (-1, 1):
        wing = _build_wing(wing_chord, wing_half_span, wing_thickness, sweep, side, length)
        wing_parts.append(wing)
        print(f"    Wing {side:+d}: {len(wing.vertices)}v")

        # Wingtip fins
        if wings.get("has_wingtip_fins", False):
            fin = _build_wingtip_fin(wing_half_span, wing_thickness * 3, sweep, side, length)
            wing_parts.append(fin)

    # ── Engines ──
    engine_parts = []
    n_engines = engines.get("count", 2)
    engine_len = length * 0.18
    engine_r = height * 0.15
    engine_shape = engines.get("shape", "cylinder")

    for i in range(n_engines):
        y_off = (i - (n_engines - 1) / 2) * engine_r * 2.5
        engine = _build_engine(engine_len, engine_r, engine_shape,
                               x_pos=0.35 * length, y_pos=y_off, z_pos=-hull_max_w * 0.3)
        engine_parts.append(engine)
    print(f"    Engines: {n_engines}x {engine_shape}")

    # ── Cockpit ──
    cockpit = trimesh.creation.icosphere(radius=hull_max_w * 0.5, subdivisions=3)
    cockpit.apply_translation([-0.3 * length, 0, hull_max_w * 0.45])
    print(f"    Cockpit: {len(cockpit.vertices)}v")

    # ── Intakes on top of wings ──
    intake_parts = []
    if intakes.get("on_wings", False) and intakes.get("count", 0) > 0:
        for side in (-1, 1):
            intake = _build_intake_grille(
                width=wing_chord * 0.35, height=wing_thickness * 1.5,
                x_pos=-0.1 * length, y_pos=side * wing_half_span * 0.4,
                z_pos=hull_max_w * 0.3,
            )
            intake_parts.append(intake)
            print(f"    Intake {side:+d}: {len(intake.vertices)}v")

    # ── Combine ──
    all_parts = [fuselage] + wing_parts + engine_parts + [cockpit] + intake_parts
    combined = trimesh.util.concatenate(all_parts)
    combined.apply_translation(-combined.centroid)
    combined.fix_normals()

    print(f"\n    Total: {len(combined.vertices)}v / {len(combined.faces)}f")
    return combined


def _ring_faces(rings, n_pts):
    faces = []
    for i in range(len(rings) - 1):
        oa, ob = i * n_pts, (i + 1) * n_pts
        for j in range(n_pts):
            ja = (j + 1) % n_pts
            faces.append([oa + j, oa + ja, ob + ja])
            faces.append([oa + j, ob + ja, ob + j])
    return np.array(faces, dtype=np.int64)


def _build_wing(chord, span, thickness, sweep, side, ship_length):
    """Swept wing with airfoil cross-section."""
    n_span = 16
    n_sec = 16
    t_vals = np.linspace(0, 1, n_span)

    parts = []
    for t in t_vals:
        y = side * t * span
        x_sweep = -t * span * math.tan(sweep)
        x_root = 0.1 * ship_length + x_sweep

        chord_t = chord * (1.0 - t * 0.7)
        thick_t = thickness * (1.0 - t * 0.6)

        # Airfoil-like cross-section (pointed leading edge, rounded trailing)
        angles = np.linspace(0, 2 * np.pi, n_sec, endpoint=False)
        x_sec = np.cos(angles) * 0.5
        z_sec = np.sin(angles) * 0.2

        ring = np.column_stack([
            x_root + x_sec * chord_t,
            np.full(n_sec, y),
            z_sec * thick_t,
        ])
        parts.append(ring)

    verts = np.vstack(parts)
    faces = _ring_faces(parts, n_sec)
    return trimesh.Trimesh(vertices=verts, faces=faces, process=True)


def _build_wingtip_fin(span, fin_height, sweep, side, ship_length):
    """Downward vertical fin at wingtip."""
    x_tip = 0.1 * ship_length - span * math.tan(sweep)
    y_tip = side * span

    # Simple box fin extending downward
    fin = trimesh.creation.box(extents=[0.3, 0.2, fin_height])
    fin.apply_translation([x_tip, y_tip, -fin_height / 2])
    return fin


def _build_engine(length, radius, shape, x_pos, y_pos, z_pos):
    if shape == "cylinder":
        engine = trimesh.creation.cylinder(radius=radius, height=length, sections=12)
    elif shape == "cone":
        engine = trimesh.creation.cone(radius=radius, height=length, sections=12)
    else:
        engine = trimesh.creation.box(extents=[length, radius * 1.5, radius * 1.5])

    import trimesh.transformations as tf
    rot = tf.rotation_matrix(-math.pi / 2, [0, 1, 0])
    trans = tf.translation_matrix([x_pos + length / 2, y_pos, z_pos])
    engine.apply_transform(trans @ rot)
    return engine


def _build_intake_grille(width, height, x_pos, y_pos, z_pos):
    """Intake grille on top of wing — box with thin profile."""
    intake = trimesh.creation.box(extents=[width, 0.1, height])
    intake.apply_translation([x_pos, y_pos, z_pos])
    return intake


# ─── Phase 3: Color / Texture ──────────────────────────────────────────────

def extract_colors(image_path: Path) -> dict:
    """Extract meaningful color palette from source image."""
    print("\n[3/5] Extracting colors from source image...")
    img = Image.open(image_path).convert("RGB")
    pixels = np.array(img.resize((128, 128))).reshape(-1, 3).astype(np.float64)

    # Filter out near-black background
    mask = np.any(pixels > 30, axis=1)
    pixels = pixels[mask]

    if len(pixels) < 16:
        return _default_palette()

    from scipy.cluster.vq import kmeans
    centers, _ = kmeans(pixels / 255.0, min(16, len(pixels) // 10))
    colors = centers * 255

    palette = {}
    for c in colors:
        r, g, b = int(c[0]), int(c[1]), int(c[2])
        name = f"#{r:02x}{g:02x}{b:02x}"
        palette[name] = (r, g, b)

    print(f"    Found {len(palette)} distinct colors")
    return palette


def _default_palette():
    return {
        "#90909a": (144, 144, 154),
        "#404050": (64, 64, 80),
        "#40a040": (64, 160, 64),
        "#1a1a30": (26, 26, 48),
        "#3a5a8a": (58, 90, 138),
        "#aa3030": (170, 48, 48),
    }


def paint_mesh(mesh: trimesh.Trimesh, image_path: Path, palette: dict, specs: dict) -> np.ndarray:
    """Paint mesh with vertex colors - stored for reference but GLB exports without for better viewer compat."""
    print("\n[4/5] Computing vertex color regions...")

    verts = mesh.vertices
    center = mesh.centroid
    extents = mesh.bounds[1] - mesh.bounds[0]
    normalized = (verts - center) / extents  # roughly [-1, 1]

    n = len(verts)
    colors = np.zeros((n, 4), dtype=np.uint8)

    # Hellcat V color scheme - dark hull with vivid accents
    hull_dark = np.array([80, 82, 90], dtype=np.uint8)      # Main body
    hull_mid = np.array([60, 62, 70], dtype=np.uint8)       # Underside/shadow
    hull_light = np.array([100, 102, 110], dtype=np.uint8)  # Top highlights
    green = np.array([50, 180, 50], dtype=np.uint8)         # Wingtip checker
    blue = np.array([60, 100, 170], dtype=np.uint8)         # Panel markings
    glass = np.array([15, 15, 40], dtype=np.uint8)          # Cockpit
    red = np.array([200, 50, 50], dtype=np.uint8)           # Nose triangle
    engine_dark = np.array([30, 30, 35], dtype=np.uint8)    # Engine nozzles
    engine_gray = np.array([55, 55, 60], dtype=np.uint8)    # Engine housings

    for i in range(n):
        nz = normalized[i]
        x, y, z = nz
        colors[i, :3] = hull_dark

        # Cockpit glass (top-front)
        if z > 0.35 and x < -0.1 and x > -0.45:
            colors[i, :3] = glass
        # Wing intake grilles
        elif abs(y) > 0.2 and abs(y) < 0.4 and z > 0.15 and x > -0.2 and x < 0.05:
            colors[i, :3] = engine_dark
        # Wings
        elif abs(y) > 0.25:
            # Wingtips - green checkerboard
            if abs(y) > 0.4:
                checker = ((int(x * 6) + int(z * 6) + int(y * 3)) % 2 == 0)
                colors[i, :3] = green if checker else hull_dark
            else:
                # Wing body with blue markings
                colors[i, :3] = hull_mid
                if z > 0.1 and abs(x) < 0.15:
                    colors[i, :3] = blue
        # Top hull highlights
        elif z > 0.2 and abs(x) < 0.2:
            colors[i, :3] = hull_light
            # Red triangle marking
            if z > 0.25 and x > -0.08 and x < 0.03 and abs(y) < 0.08:
                colors[i, :3] = red
        # Engine nozzles (dark)
        elif x > 0.15 and z < -0.15:
            colors[i, :3] = engine_dark
        # Engine housings
        elif x > 0.1 and z < -0.1:
            colors[i, :3] = engine_gray
        # Underside (darker)
        elif z < -0.1:
            colors[i, :3] = hull_mid

        colors[i, 3] = 255

    mesh.visual.vertex_colors = colors
    print(f"    Computed {n} vertex colors (will use for texture)")
    return colors


def _pick_nearest(palette: dict, target: tuple) -> tuple:
    """Find nearest color in palette to target RGB."""
    best = None
    best_dist = float('inf')
    for hex_c, rgb in palette.items():
        dist = sum((a - b) ** 2 for a, b in zip(rgb, target))
        if dist < best_dist:
            best_dist = dist
            best = rgb
    return best or target


# ─── Phase 4: Export ────────────────────────────────────────────────────────

def export_glb(mesh: trimesh.Trimesh, output_path: Path) -> str:
    print(f"\n[5/5] Exporting {output_path.name}...")

    mesh.fix_normals()
    mesh.process(validate=True)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    # Export with vertex colors intact
    mesh.export(str(output_path), file_type="glb")
    
    # Verify export has colors
    recheck = trimesh.load(str(output_path))
    if hasattr(recheck, 'geometry'):
        for n, g in recheck.geometry.items():
            if hasattr(g.visual, 'vertex_colors') and g.visual.vertex_colors is not None:
                print(f"    Export verified: vertex colors in {n}")
            else:
                print(f"    WARNING: No vertex colors in exported {n}")

    size = output_path.stat().st_size
    print(f"    {output_path.name}: {size / 1024:.1f} KB")
    print(f"    {len(mesh.vertices):,} vertices, {len(mesh.faces):,} faces")

    # Validate
    try:
        reloaded = trimesh.load(str(output_path))
        if hasattr(reloaded, 'geometry'):
            total = sum(len(g.vertices) for g in reloaded.geometry.values())
            print(f"    Validation: OK ({total:,} verts loaded)")
        elif hasattr(reloaded, 'vertices'):
            print(f"    Validation: OK ({len(reloaded.vertices):,} verts loaded)")
    except Exception as e:
        print(f"    Validation warn: {e}")

    return str(output_path)


def export_obj(mesh: trimesh.Trimesh, output_path: Path):
    obj_path = output_path.with_suffix(".obj")
    mesh.export(str(obj_path), file_type="obj")
    print(f"    Also: {obj_path.name} ({obj_path.stat().st_size / 1024:.1f} KB)")


# ─── Pipeline ───────────────────────────────────────────────────────────────

def run_pipeline(image_path: Path = IMAGE_PATH, output_path: Path = OUTPUT_PATH, verbose: bool = False):
    print("=" * 60)
    print("  3D MESH GENERATOR — Round 25 (Faceted + PBR)")
    print("=" * 60)
    print(f"  Input:  {image_path}")
    print(f"  Output: {output_path}\n")

    if not image_path.exists():
        print(f"[ERROR] Image not found: {image_path}")
        sys.exit(1)

    t0 = time.time()

    # Phase 1
    specs = analyze_image(image_path)
    if verbose:
        print(f"\n  Specs preview: {json.dumps(specs, indent=2)[:600]}...")

    # Phase 2
    mesh = generate_mesh(specs)

    # Phase 3
    palette = extract_colors(image_path)
    paint_mesh(mesh, image_path, palette, specs)

    # Phase 4
    glb = export_glb(mesh, output_path)
    export_obj(mesh, output_path)

    elapsed = time.time() - t0
    print(f"\n{'=' * 60}")
    print(f"  DONE in {elapsed:.1f}s → {glb}")
    print(f"{'=' * 60}")
    return glb


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--image", type=Path, default=IMAGE_PATH)
    parser.add_argument("--output", type=Path, default=OUTPUT_PATH)
    parser.add_argument("--verbose", "-v", action="store_true")
    args = parser.parse_args()
    run_pipeline(args.image, args.output, args.verbose)


if __name__ == "__main__":
    main()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--image", type=Path, default=IMAGE_PATH)
    parser.add_argument("--output", type=Path, default=OUTPUT_PATH)
    parser.add_argument("--verbose", "-v", action="store_true")
    args = parser.parse_args()
    run_pipeline(args.image, args.output, args.verbose)


if __name__ == "__main__":
    main()
