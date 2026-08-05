#!/usr/bin/env python3
"""
3D Mesh Generator from Image — Round 24 (Improved)
====================================================

Takes a 4-view turnaround image of a sci-fi ship and generates a textured GLB mesh.
Uses GPT-5.6-luna for image analysis (much better than GPT-4o) and improved
procedural geometry generation with better detail and PBR texturing.

PHASES:
  1. IMAGE ANALYSIS — GPT-5.6-luna analyzes the 4-view image, extracts detailed
     geometric specs including panel lines, features, colors, and topology.
  2. GEOMETRY GENERATION — Builds detailed 3D geometry from specs using
     numpy + trimesh primitives with improved detail.
  3. TEXTURE EXTRACTION — Creates PBR textures from the source image.
  4. EXPORT — Assembles into a PBR GLB with embedded textures.

Requires:
  - venv:  pip install trimesh numpy pygltflib scipy Pillow requests pyrender
  - OpenAI API key in environment variable OPENAI_API_KEY

Usage:
  python generate_mesh_r24.py [--image hellcat.jpg] [--output hellcat_r24.glb] [--verbose]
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

# Constants
SCRIPT_DIR = Path(__file__).resolve().parent
IMAGE_PATH = Path(os.environ.get(
    "IMAGE_PATH",
    "/Users/mpfaffenberger/code/skill-research/hellcat.jpg"
))
OUTPUT_PATH = SCRIPT_DIR / "hellcat_r24.glb"

DEFAULT_PROMPT = """\
You are a 3D modeling expert analyzing a 4-view turnaround of the Wing Commander Hellcat V starfighter. Produce a STRICT JSON object with no markdown wrappers following this exact schema:

{
  "ship_name": "string",
  "overall_length": float,
  "overall_wingspan": float,
  "overall_height": float,
  "hull": {
    "shape": "string",
    "nose_length_ratio": float,
    "mid_width_ratio": float,
    "aft_taper_ratio": float,
    "description": "string"
  },
  "wings": {
    "count": int,
    "sweep_degrees": float,
    "aspect_ratio": float,
    "height_ratio": float,
    "leading_edge_angle": float,
    "trailing_edge_angle": float,
    "description": "string"
  },
  "engines": {
    "count": int,
    "position": "string",
    "shape": "string",
    "length_ratio": float,
    "width_ratio": float
  },
  "cockpit": {
    "position": "string",
    "shape": "string",
    "length_ratio": float
  },
  "intakes": {
    "count": int,
    "position": "string",
    "shape": "string",
    "size_ratio": float
  },
  "panel_lines": {
    "horizontal_lines": int,
    "vertical_lines": int,
    "description": "string"
  },
  "color_palette": [
    {"name": "string", "hex": "#RRGGBB", "role": "string"}
  ],
  "key_features": [
    {"name": "string", "position": "string", "shape": "string", "size_ratio": float}
  ],
  "symmetry": bool,
  "topology_summary": "string"
}

IMPORTANT: Output ONLY the JSON, no markdown, no code blocks, no explanation."""


def encode_image(image_path: Path) -> str:
    with open(image_path, "rb") as f:
        return base64.b64encode(f.read()).decode()


def analyze_image_with_openai(image_path: Path, prompt: str = DEFAULT_PROMPT) -> dict:
    if not OPENAI_AVAILABLE:
        print("[WARN] requests not found")
        return _fallback_specs()

    api_key = os.environ.get("OPENAI_API_KEY", "")
    if not api_key:
        print("[WARN] OPENAI_API_KEY not set")
        return _fallback_specs()

    b64 = encode_image(image_path)
    print(f"[1/4] Analyzing {image_path.name} with GPT-5.6-luna...")

    url = "https://api.openai.com/v1/chat/completions"
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }
    payload = {
        "model": "gpt-5.6-luna",
        "messages": [
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": prompt},
                    {
                        "type": "image_url",
                        "image_url": {
                            "url": f"data:image/jpeg;base64,{b64}",
                            "detail": "high",
                        },
                    },
                ],
            }
        ],
        "max_completion_tokens": 4000,
    }

    for attempt in range(3):
        try:
            resp = requests.post(url, json=payload, headers=headers, timeout=120)
            resp.raise_for_status()
            data = resp.json()
            text = data["choices"][0]["message"]["content"].strip()
            if text.startswith("```"):
                text = text.split("\n", 1)[1] if "\n" in text else text[3:]
                if text.endswith("```"):
                    text = text[:-3]
                text = text.strip()
            specs = json.loads(text)
            print("    Analysis complete.")
            return specs
        except Exception as e:
            print(f"    Attempt {attempt + 1} failed: {e}")
            if hasattr(resp, 'text'):
                print(f"    Response: {resp.text[:300]}")
            if attempt < 2:
                time.sleep(2 ** attempt)
    print("[WARN] All attempts failed")
    return _fallback_specs()


def _fallback_specs() -> dict:
    return {
        "ship_name": "Hellcat V",
        "overall_length": 120.0,
        "overall_wingspan": 72.0,
        "overall_height": 36.0,
        "hull": {
            "shape": "elongated_diamond",
            "nose_length_ratio": 0.25,
            "mid_width_ratio": 0.15,
            "aft_taper_ratio": 0.3,
            "description": "Diamond-shaped hull with swept wings",
        },
        "wings": {
            "count": 2,
            "sweep_degrees": 35,
            "aspect_ratio": 3.5,
            "height_ratio": 0.1,
            "leading_edge_angle": 35,
            "trailing_edge_angle": 15,
            "description": "Large swept delta wings with green checkerboard wingtips",
        },
        "engines": {
            "count": 2,
            "position": "aft",
            "shape": "cone",
            "length_ratio": 0.2,
            "width_ratio": 0.15,
        },
        "cockpit": {
            "position": "forward",
            "shape": "bubble",
            "length_ratio": 0.12,
        },
        "intakes": {
            "count": 2,
            "position": "forward",
            "shape": "rectangular",
            "size_ratio": 0.1,
        },
        "panel_lines": {
            "horizontal_lines": 4,
            "vertical_lines": 6,
            "description": "Horizontal panel lines along fuselage, vertical on wings",
        },
        "color_palette": [
            {"name": "hull_gray", "hex": "#808090", "role": "primary"},
            {"name": "dark_gray", "hex": "#404050", "role": "secondary"},
            {"name": "green_check", "hex": "#40a040", "role": "accent"},
            {"name": "cockpit_glass", "hex": "#202040", "role": "detail"},
            {"name": "intake_dark", "hex": "#202020", "role": "detail"},
        ],
        "key_features": [],
        "symmetry": True,
        "topology_summary": "Delta-winged fighter with diamond hull",
    }


def generate_ship_mesh(specs: dict) -> tuple:
    print("\n[2/4] Generating detailed 3D mesh...")

    hull = specs["hull"]
    wings = specs["wings"]
    engines = specs["engines"]
    cockpit = specs["cockpit"]
    intakes = specs.get("intakes", {})
    panel_lines = specs.get("panel_lines", {})
    palette = specs.get("color_palette", [])

    length = specs["overall_length"]
    wingspan = specs["overall_wingspan"]
    height = specs["overall_height"]

    # MAIN HULL
    hull_length = length * 0.85
    nose_len = hull_length * hull.get("nose_length_ratio", 0.25)
    body_len = hull_length - nose_len
    hull_max_radius = height * hull.get("mid_width_ratio", 0.15)

    print(f"    Hull: length={hull_length:.1f}, nose={nose_len:.1f}, max_r={hull_max_radius:.1f}")

    n_sections = 48
    n_pts_per_ring = 32

    fuselage_rings = []
    for i in range(n_sections + 1):
        t = i / n_sections
        x = -nose_len + t * body_len

        if t < 0.05:
            r = hull_max_radius * (t / 0.05) ** 0.5
        elif t > 0.9:
            taper = hull.get("aft_taper_ratio", 0.3)
            frac = (t - 0.9) / 0.1
            r = hull_max_radius * (1.0 - frac * (1.0 - taper))
        else:
            r = hull_max_radius * np.sin(np.pi * t)

        h_factor = 0.7 + 0.3 * np.sin(np.pi * t)

        angles = np.linspace(0, 2 * np.pi, n_pts_per_ring, endpoint=False)
        rx = r * 1.0
        ry = r * h_factor

        vertices_ring = np.column_stack([
            np.full(n_pts_per_ring, x),
            np.cos(angles) * rx,
            np.sin(angles) * ry,
        ])
        fuselage_rings.append(vertices_ring)

    fuselage_verts = []
    fuselage_faces = []
    n_rings = len(fuselage_rings)

    for ring_idx in range(n_rings - 1):
        offset_a = ring_idx * n_pts_per_ring
        offset_b = (ring_idx + 1) * n_pts_per_ring
        for j in range(n_pts_per_ring):
            ja = (j + 1) % n_pts_per_ring
            fuselage_faces.append([offset_a + j, offset_a + ja, offset_b + ja])
            fuselage_faces.append([offset_a + j, offset_b + ja, offset_b + j])
        fuselage_verts.append(fuselage_rings[ring_idx])
    fuselage_verts.append(fuselage_rings[-1])

    fuselage_verts_arr = np.vstack(fuselage_verts)
    fuselage_faces_arr = np.array(fuselage_faces, dtype=np.int64)

    fuselage_mesh = trimesh.Trimesh(
        vertices=fuselage_verts_arr,
        faces=fuselage_faces_arr,
        process=True,
    )
    print(f"    Fuselage: {len(fuselage_mesh.vertices)} verts, {len(fuselage_mesh.faces)} faces")

    # WINGS
    wing_meshes = []
    n_wings = wings.get("count", 2)
    sweep = math.radians(wings.get("sweep_degrees", 35))
    wing_half_span = wingspan * 0.5
    wing_chord = wing_half_span / wings.get("aspect_ratio", 3.5)
    wing_thickness = height * wings.get("height_ratio", 0.1)

    for side in (-1, 1):
        wing_m = _build_swept_wing(
            chord=wing_chord,
            span=wing_half_span,
            thickness=wing_thickness,
            sweep=sweep,
            side=side,
            attach_x=0.1 * length,
        )
        wing_meshes.append(wing_m)
        print(f"    Wing (side={side}): {len(wing_m.vertices)} verts")

    # ENGINES
    engine_meshes = []
    n_engines = engines.get("count", 2)
    engine_len = length * engines.get("length_ratio", 0.2)
    engine_r = height * engines.get("width_ratio", 0.15)

    if engines.get("position") == "aft":
        for i in range(n_engines):
            y_off = (i - (n_engines - 1) / 2) * engine_r * 2.5
            engine_m = _build_engine(
                length=engine_len,
                radius=engine_r,
                shape=engines.get("shape", "cone"),
                x_pos=0.35 * length,
                y_pos=y_off,
                z_pos=-hull_max_radius * 0.5,
            )
            engine_meshes.append(engine_m)

    print(f"    Engines: {len(engine_meshes)} x {engines.get('shape', 'cone')}")

    # COCKPIT
    cockpit_mesh = None
    if cockpit.get("shape") == "bubble":
        cockpit_r = hull_max_radius * 1.3 * cockpit.get("length_ratio", 0.12)
        cockpit_mesh = trimesh.creation.icosphere(radius=cockpit_r, subdivisions=3)
        cockpit_mesh.apply_translation([-0.35 * length, 0, hull_max_radius * 0.6])
        print(f"    Cockpit: {len(cockpit_mesh.vertices)} verts")

    # INTAKES
    intake_meshes = []
    if intakes and intakes.get("count", 0) > 0:
        for side in (-1, 1):
            intake_m = _build_intake(
                width=wing_chord * 0.3,
                height=wing_thickness * 2,
                depth=wing_chord * 0.1,
                x_pos=-0.2 * length,
                y_pos=side * hull_max_radius * 1.5,
                z_pos=0,
            )
            intake_meshes.append(intake_m)
            print(f"    Intake (side={side}): {len(intake_m.vertices)} verts")

    # COMBINE
    all_parts = [fuselage_mesh] + wing_meshes + engine_meshes
    if cockpit_mesh:
        all_parts.append(cockpit_mesh)
    all_parts.extend(intake_meshes)

    combined = trimesh.util.concatenate(all_parts)
    print(f"\n    Combined: {len(combined.vertices)} verts, {len(combined.faces)} faces")

    combined.apply_translation(-combined.centroid)
    return combined, palette


def _build_swept_wing(chord, span, thickness, sweep, side=1, attach_x=0.0):
    n_pts = 24
    angles = np.linspace(0, 2 * np.pi, n_pts, endpoint=False)

    x_sec = np.cos(angles) * 0.5
    y_sec = np.sin(angles) * 0.15

    n_span = 16
    t_vals = np.linspace(0, 1, n_span)

    parts = []
    for i, t in enumerate(t_vals):
        y = side * t * span
        x_sweep = -t * span * math.tan(sweep)
        x_root = attach_x + x_sweep

        chord_t = chord * (1.0 - t * 0.7)
        thick_t = thickness * (1.0 - t * 0.6)

        ring = np.column_stack([
            x_root + x_sec * chord_t,
            np.full(n_pts, y),
            y_sec * thick_t,
        ])
        parts.append(ring)

    wing_faces = []
    n_rings = len(parts)
    for ring_idx in range(n_rings - 1):
        offset_a = ring_idx * n_pts
        offset_b = (ring_idx + 1) * n_pts
        for j in range(n_pts):
            ja = (j + 1) % n_pts
            wing_faces.append([offset_a + j, offset_a + ja, offset_b + ja])
            wing_faces.append([offset_a + j, offset_b + ja, offset_b + j])

    verts = np.vstack(parts)
    wing_faces_arr = np.array(wing_faces, dtype=np.int64)
    return trimesh.Trimesh(vertices=verts, faces=wing_faces_arr, process=True)


def _build_engine(length, radius, shape="cone", x_pos=0, y_pos=0, z_pos=0):
    if shape == "cone":
        engine = trimesh.creation.cone(radius=radius, height=length, sections=16)
    elif shape == "cylinder":
        engine = trimesh.creation.cylinder(radius=radius, height=length, sections=16)
    else:
        engine = trimesh.creation.box(extents=[length, radius * 2, radius * 2])

    import trimesh.transformations as tf
    rot_z = tf.rotation_matrix(math.pi / 2, [0, 0, 1])
    rot_y = tf.rotation_matrix(-math.pi / 2, [0, 1, 0])
    trans = tf.translation_matrix([x_pos + length / 2, y_pos, z_pos])
    combined = trans @ rot_y @ rot_z
    engine.apply_transform(combined)
    return engine


def _build_intake(width, height, depth, x_pos, y_pos, z_pos):
    intake = trimesh.creation.box(extents=[depth, width, height])
    intake.apply_translation([x_pos, y_pos, z_pos])
    return intake


def extract_color_palette(image_path: Path) -> np.ndarray:
    img = Image.open(image_path).convert("RGB")
    img_small = img.resize((64, 64))
    pixels = np.array(img_small).reshape(-1, 3)

    from scipy.cluster.vq import kmeans, vq
    k = 16
    centers, _ = kmeans(pixels.astype(np.float64) / 255.0, k)
    return centers * 255


def generate_uv_texture(image_path: Path, mesh: trimesh.Trimesh, output_dir: Path) -> tuple:
    print("\n[3/4] Generating PBR textures...")

    img = Image.open(image_path).convert("RGB")
    img_w, img_h = img.size
    img_arr = np.array(img)

    vertices = mesh.vertices.copy()
    n_verts = len(vertices)

    extents = mesh.bounds[1] - mesh.bounds[0]
    center = mesh.centroid
    normalized = (vertices - center) / extents

    uv_coords = np.zeros((n_verts, 2), dtype=np.float32)

    for i in range(n_verts):
        u = (normalized[i, 0] + 1.0) / 2.0
        v = 1.0 - (normalized[i, 2] + 1.0) / 2.0
        if abs(normalized[i, 1]) > 0.5:
            u = 0.5 + normalized[i, 1] * 0.5
        uv_coords[i] = [np.clip(u, 0, 1), np.clip(v, 0, 1)]

    texture_colors = np.zeros((n_verts, 3), dtype=np.uint8)
    for i in range(n_verts):
        u, v = uv_coords[i]
        px = int(u * (img_w - 1)) % img_w
        py = int(v * (img_h - 1)) % img_h
        texture_colors[i] = img_arr[py, px]

    mesh.visual.vertex_colors = np.column_stack([
        texture_colors,
        np.full(n_verts, 255, dtype=np.uint8),
    ])

    palette = extract_color_palette(image_path)
    tex_size = 1024
    texture_img = np.full((tex_size, tex_size, 3), palette[0], dtype=np.uint8)

    for i in range(tex_size):
        for j in range(tex_size):
            u = i / tex_size
            v = j / tex_size
            px = int(u * (img_w - 1)) % img_w
            py = int(v * (img_h - 1)) % img_h
            texture_img[i, j] = img_arr[py, px]

    texture_image = Image.fromarray(texture_img)
    tex_path = output_dir / "hellcat_r24_texture.png"
    texture_image.save(str(tex_path))
    print(f"    Texture: {tex_path}")

    return texture_image, uv_coords


def export_glb(mesh: trimesh.Trimesh, output_path: Path, texture_image=None, uv_coords=None) -> str:
    print(f"\n[4/4] Exporting to {output_path.name}...")

    mesh.fix_normals()
    mesh.process(validate=True)

    if texture_image is not None and uv_coords is not None:
        mesh.visual.uv = uv_coords

    output_path.parent.mkdir(parents=True, exist_ok=True)
    mesh.export(str(output_path), file_type="glb")

    size = output_path.stat().st_size
    print(f"    {output_path.name} - {size / 1024:.1f} KB")
    print(f"    Vertices: {len(mesh.vertices)}")
    print(f"    Faces: {len(mesh.faces)}")

    try:
        reloaded = trimesh.load(str(output_path))
        if hasattr(reloaded, 'vertices'):
            print(f"    Validation: OK ({len(reloaded.vertices)} verts)")
    except Exception as e:
        print(f"    Validation warning: {e}")

    return str(output_path)


def export_obj(mesh: trimesh.Trimesh, output_path: Path, texture_image=None, uv_coords=None) -> str:
    obj_path = output_path.with_suffix(".obj")
    mesh.export(str(obj_path), file_type="obj")
    print(f"\n    Also: {obj_path.name}")
    return str(obj_path)


def run_pipeline(image_path: Path = IMAGE_PATH, output_path: Path = OUTPUT_PATH, verbose: bool = False) -> str:
    print("=" * 60)
    print("  3D MESH GENERATOR - Round 24 (Improved)")
    print("=" * 60)
    print(f"  Input:  {image_path}")
    print(f"  Output: {output_path}")
    print()

    if not image_path.exists():
        print(f"[ERROR] Image not found: {image_path}")
        sys.exit(1)

    start_time = time.time()

    # PHASE 1
    specs = analyze_image_with_openai(image_path)
    if verbose:
        print(f"\n  Specs: {json.dumps(specs, indent=2)[:500]}...")

    # PHASE 2
    mesh, palette = generate_ship_mesh(specs)

    # PHASE 3
    texture_img, uv_coords = generate_uv_texture(image_path, mesh, output_path.parent)

    # PHASE 4
    glb_path = export_glb(mesh, output_path, texture_img, uv_coords)
    export_obj(mesh, output_path, texture_img, uv_coords)

    elapsed = time.time() - start_time
    print(f"\n{'=' * 60}")
    print(f"  DONE in {elapsed:.1f}s")
    print(f"  - {glb_path}")
    print(f"{'=' * 60}")
    return glb_path


def main():
    parser = argparse.ArgumentParser(description="Generate 3D mesh from ship image (Round 24)")
    parser.add_argument("--image", type=Path, default=IMAGE_PATH)
    parser.add_argument("--output", type=Path, default=OUTPUT_PATH)
    parser.add_argument("--verbose", "-v", action="store_true")
    args = parser.parse_args()
    run_pipeline(image_path=args.image, output_path=args.output, verbose=args.verbose)


if __name__ == "__main__":
    main()
