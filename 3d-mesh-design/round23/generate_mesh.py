#!/usr/bin/env python3
"""
3D Mesh Generator from Image — Round 23
=========================================

Takes a 4-view turnaround image of a sci-fi ship and generates a textured GLB mesh.

PHASES:
  1. IMAGE ANALYSIS — OpenAI GPT-4o analyzes the 4-view image, extracts structured
     geometric specs (dimensions, features, colors, topology).
  2. GEOMETRY GENERATION — Procedurally builds 3D geometry from the specs using
     numpy + trimesh primitives, boolean operations, and custom mesh math.
  3. TEXTURE EXTRACTION — Pulls color palette and generates UV-mapped textures
     from the source image.
  4. EXPORT — Assembles everything into a PBR GLB with embedded textures.

Requires:
  - venv:  pip install trimesh numpy pygltflib scipy Pillow
  - OpenAI API key in environment variable OPENAI_API_KEY

Usage:
  python generate_mesh.py [--image hellcat.jpg] [--output hellcat.glb] [--verbose]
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

# ---------------------------------------------------------------------------
# OpenAI (optional — the script degrades gracefully without it)
# ---------------------------------------------------------------------------
try:
    import requests

    OPENAI_AVAILABLE = True
except ImportError:
    OPENAI_AVAILABLE = False

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------
SCRIPT_DIR = Path(__file__).resolve().parent
IMAGE_PATH = Path(os.environ.get(
    "IMAGE_PATH",
    "/Users/mpfaffenberger/code/skill-research/hellcat.jpg"
))
OUTPUT_PATH = SCRIPT_DIR / "hellcat.glb"
DEFAULT_PROMPT = """\
You are a 3D modeling expert. Analyze this 4-view turnaround drawing of a \
sci-fi spaceship and produce a STRICT JSON object with no markdown wrappers. \
The JSON must follow this exact schema:

{
  "ship_name": "string",
  "overall_length": float,        // meters
  "overall_wingspan": float,
  "overall_height": float,
  "fused_length_wingspan_height_ratio": [float, float, float], // e.g. [1.0, 0.6, 0.3]
  "hull": {
    "shape": "string",           // e.g. "elongated_diamond", "cylinder_cone", "winged_diamond"
    "nose_length_ratio": float,  // fraction of total length
    "mid_width_ratio": float,    // max width / wingspan
    "aft_taper_ratio": float,    // how sharply it tapers at back
    "description": "string"
  },
  "wings": {
    "count": int,
    "sweep_degrees": float,
    "aspect_ratio": float,
    "height_ratio": float,       // wing thickness / ship height
    "description": "string"
  },
  "engines": {
    "count": int,
    "position": "string",        // "aft", "mid", "distributed"
    "shape": "string",           // "cone", "cylinder", "box"
    "length_ratio": float,
    "width_ratio": float
  },
  "cockpit": {
    "position": "string",        // "forward", "mid", "aft"
    "shape": "string",           // "bubble", "canopy", "integrated"
    "length_ratio": float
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

IMPORTANT: Output ONLY the JSON, no markdown, no code blocks, no explanation.\
"""


# ===================================================================
# PHASE 1: IMAGE ANALYSIS with OpenAI
# ===================================================================
def encode_image(image_path: Path) -> str:
    """Base64-encode an image file."""
    with open(image_path, "rb") as f:
        return base64.b64encode(f.read()).decode()


def analyze_image_with_openai(
    image_path: Path,
    prompt: str = DEFAULT_PROMPT,
) -> dict:
    """Send the image to GPT-4o and parse structured JSON response."""
    if not OPENAI_AVAILABLE:
        print("[WARN] requests library not found — skipping AI analysis.")
        return _fallback_specs()

    api_key = os.environ.get("OPENAI_API_KEY", "")
    if not api_key:
        print("[WARN] OPENAI_API_KEY not set — using fallback specs.")
        return _fallback_specs()

    b64 = encode_image(image_path)
    print(f"[1/4] Sending {image_path.name} to GPT-4o for analysis...")

    url = "https://api.openai.com/v1/chat/completions"
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }
    payload = {
        "model": "gpt-4o",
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
        "max_tokens": 2000,
        "temperature": 0.0,
    }

    for attempt in range(3):
        try:
            resp = requests.post(url, json=payload, headers=headers, timeout=60)
            resp.raise_for_status()
            data = resp.json()
            text = data["choices"][0]["message"]["content"].strip()
            # Strip markdown code fences if present
            if text.startswith("```"):
                text = text.split("\n", 1)[1] if "\n" in text else text[3:]
                if text.endswith("```"):
                    text = text[:-3]
                text = text.strip()
            specs = json.loads(text)
            print(f"       GPT-4o analysis complete.")
            return specs
        except Exception as e:
            print(f"       Attempt {attempt + 1} failed: {e}")
            if attempt < 2:
                time.sleep(2 ** attempt)
    print("[WARN] All OpenAI attempts failed — using fallback specs.")
    return _fallback_specs()


def _fallback_specs() -> dict:
    """Hardcoded reasonable defaults for a generic sci-fi ship."""
    return {
        "ship_name": "Hellcat",
        "overall_length": 120.0,
        "overall_wingspan": 72.0,
        "overall_height": 36.0,
        "hull": {
            "shape": "elongated_diamond",
            "nose_length_ratio": 0.25,
            "mid_width_ratio": 0.15,
            "aft_taper_ratio": 0.3,
            "description": "Diamond-shaped hull, sharply pointed nose, \
sweeping wings, twin aft engines",
        },
        "wings": {
            "count": 2,
            "sweep_degrees": 35,
            "aspect_ratio": 3.5,
            "height_ratio": 0.1,
            "description": "Large swept delta wings",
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
        "color_palette": [
            {"name": "hull_dark", "hex": "#2a2a3a", "role": "primary"},
            {"name": "hull_mid", "hex": "#4a4a6a", "role": "secondary"},
            {"name": "accent", "hex": "#ff6600", "role": "accent"},
            {"name": "highlight", "hex": "#8888aa", "role": "detail"},
        ],
        "key_features": [],
        "symmetry": True,
        "topology_summary": "A delta-winged fighter with diamond hull, \
swept wings, twin aft engine nozzles, and a forward bubble canopy.",
    }


# ===================================================================
# PHASE 2: PROCEDURAL MESH GENERATION
# ===================================================================
def generate_ship_mesh(specs: dict) -> tuple:
    """
    Generate a 3D mesh from the ship specifications.
    Returns (mesh, vertices, faces) or the trimesh object.
    """
    print("\n[2/4] Generating procedural 3D mesh...")

    hull = specs["hull"]
    wings = specs["wings"]
    engines = specs["engines"]
    cockpit = specs["cockpit"]
    palette = specs.get("color_palette", [])

    length = specs["overall_length"]
    wingspan = specs["overall_wingspan"]
    height = specs["overall_height"]

    # ---- MAIN HULL: elongated diamond / fuselage ----
    hull_length = length * 0.85
    nose_len = hull_length * hull.get("nose_length_ratio", 0.25)
    body_len = hull_length - nose_len
    hull_max_radius = height * hull.get("mid_width_ratio", 0.15)

    print(f"      Hull: length={hull_length:.1f}m, nose={nose_len:.1f}m, \
max_radius={hull_max_radius:.1f}m")

    # Build fuselage as a lofted series of cross-sections (ellipse profiles)
    n_sections = 32
    n_pts_per_ring = 24
    fuselage_rings = []

    for i in range(n_sections + 1):
        t = i / n_sections
        x = -nose_len + t * body_len

        # Radius profile: zero at nose, bell curve in body, taper at tail
        if t < 0.05:
            r = hull_max_radius * (t / 0.05) ** 0.5
        elif t > 0.9:
            taper = hull.get("aft_taper_ratio", 0.3)
            frac = (t - 0.9) / 0.1
            r = hull_max_radius * (1.0 - frac * (1.0 - taper))
        else:
            r = hull_max_radius * np.sin(np.pi * t)

        # Height profile (flatter top, rounded bottom)
        h_factor = 0.7 + 0.3 * np.sin(np.pi * t)

        # Create cross-section ring
        angles = np.linspace(0, 2 * np.pi, n_pts_per_ring, endpoint=False)
        rx = r * 1.0
        ry = r * h_factor

        vertices_ring = np.column_stack([
            np.full(n_pts_per_ring, x),
            np.cos(angles) * rx,
            np.sin(angles) * ry,
        ])
        fuselage_rings.append(vertices_ring)

    # Build faces connecting consecutive rings
    fuselage_verts = []
    fuselage_faces = []
    vert_offset = 0
    n_rings = len(fuselage_rings)

    for ring_idx in range(n_rings - 1):  # only connect adjacent pairs
        ring_a = fuselage_rings[ring_idx]
        ring_b = fuselage_rings[ring_idx + 1]
        n = len(ring_a)
        offset_a = ring_idx * n
        offset_b = (ring_idx + 1) * n

        for j in range(n):
            ja = (j + 1) % n
            # Two triangles per quad strip
            fuselage_faces.append([offset_a + j, offset_a + ja, offset_b + ja])
            fuselage_faces.append([offset_a + j, offset_b + ja, offset_b + j])

        fuselage_verts.append(ring_a)

    # Add the last ring
    fuselage_verts.append(fuselage_rings[-1])

    fuselage_verts_arr = np.vstack(fuselage_verts)
    fuselage_faces_arr = np.array(fuselage_faces, dtype=np.int64)

    try:
        fuselage_mesh = trimesh.Trimesh(
            vertices=fuselage_verts_arr,
            faces=fuselage_faces_arr,
            process=True,
        )
        print(f"      Fuselage: {len(fuselage_mesh.vertices)} vertices, "
              f"{len(fuselage_mesh.faces)} faces")
    except Exception as e:
        print(f"       Fuselage loft failed: {e}")
        fuselage_mesh = _build_simple_fuselage(hull_length, hull_max_radius)
        print(f"      Fuselage (simple): {len(fuselage_mesh.vertices)} vertices")

    # ---- WINGS ----
    wing_meshes = []
    n_wings = wings.get("count", 2)
    sweep = math.radians(wings.get("sweep_degrees", 35))
    wing_half_span = wingspan * 0.5
    wing_chord = wing_half_span / wings.get("aspect_ratio", 3.5)
    wing_thickness = height * wings.get("height_ratio", 0.1)

    for side in (-1, 1):
        if n_wings == 2:
            wing_m = _build_swept_wing(
                chord=wing_chord,
                span=wing_half_span,
                thickness=wing_thickness,
                sweep=sweep,
                side=side,
                attach_x=0.1 * length,
            )
            wing_meshes.append(wing_m)
            print(f"      Wing (side={side}): {len(wing_m.vertices)} vertices")
        elif n_wings == 4:
            # Swept wings + canards
            wing_m = _build_swept_wing(
                chord=wing_chord * 0.7,
                span=wing_half_span,
                thickness=wing_thickness,
                sweep=sweep,
                side=side,
                attach_x=0.15 * length,
            )
            wing_meshes.append(wing_m)
            canard_m = _build_swept_wing(
                chord=wing_chord * 0.3,
                span=wing_half_span * 0.4,
                thickness=wing_thickness * 0.6,
                sweep=sweep * 0.7,
                side=side,
                attach_x=-0.35 * length,
            )
            wing_meshes.append(canard_m)

    # ---- ENGINES ----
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

    print(f"      Engines: {len(engine_meshes)} × {engines.get('shape', 'cone')}")

    # ---- COCKPIT ----
    cockpit_mesh = None
    if cockpit.get("shape") == "bubble":
        cockpit_r = hull_max_radius * 1.3 * cockpit.get("length_ratio", 0.12)
        cockpit_mesh = trimesh.creation.icosphere(
            radius=cockpit_r, subdivisions=3
        )
        cockpit_mesh.apply_translation([
            -0.35 * length, 0, hull_max_radius * 0.6
        ])
        print(f"      Cockpit (bubble): {len(cockpit_mesh.vertices)} vertices")

    # ---- COMBINE ALL PARTS ----
    all_parts = [fuselage_mesh] + wing_meshes + engine_meshes
    if cockpit_mesh:
        all_parts.append(cockpit_mesh)

    combined = trimesh.util.concatenate(all_parts)
    print(f"\n      Combined mesh: {len(combined.vertices)} vertices, \
{len(combined.faces)} faces")

    # Center the mesh at origin
    combined.apply_translation(-combined.centroid)

    return combined, palette


def r_factor(t: float) -> float:
    """Smooth radius factor for hull profile."""
    return np.exp(-3.0 * (t - 0.4) ** 2)


def _build_simple_fuselage(total_length: float, max_r: float):
    """Fallback: simple ellipsoid fuselage using icosphere."""
    mesh = trimesh.creation.icosphere(subdivisions=3)
    mesh.vertices[:, 0] *= total_length / (2 * max_r)
    mesh.vertices[:, 2] *= 0.7
    return mesh


def _build_swept_wing(
    chord: float,
    span: float,
    thickness: float,
    sweep: float,
    side: int = 1,
    attach_x: float = 0.0,
) -> trimesh.Trimesh:
    """Build a single swept wing as a lofted shape."""
    n_pts = 16
    angles = np.linspace(0, 2 * np.pi, n_pts, endpoint=False)

    # Wing cross-section (airfoil-ish)
    x_sec = np.cos(angles) * 0.5
    y_sec = np.sin(angles) * 0.15  # thin profile

    # Wing span positions
    n_span = 10
    t_vals = np.linspace(0, 1, n_span)

    parts = []
    for i, t in enumerate(t_vals):
        y = side * t * span
        x_sweep = -t * span * math.tan(sweep)
        x_root = attach_x + x_sweep

        # Taper
        chord_t = chord * (1.0 - t * 0.7)
        thick_t = thickness * (1.0 - t * 0.6)

        ring = np.column_stack([
            x_root + x_sec * chord_t,
            np.full(n_pts, y),
            y_sec * thick_t,
        ])
        parts.append(ring)

    # Build faces connecting consecutive rings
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


def _build_engine(
    length: float,
    radius: float,
    shape: str = "cone",
    x_pos: float = 0,
    y_pos: float = 0,
    z_pos: float = 0,
) -> trimesh.Trimesh:
    """Build an engine nacelle."""
    if shape == "cone":
        engine = trimesh.creation.cone(
            radius=radius, height=length, sections=16
        )
    elif shape == "cylinder":
        engine = trimesh.creation.cylinder(
            radius=radius, height=length, sections=16
        )
    else:
        engine = trimesh.creation.box(
            extents=[length, radius * 2, radius * 2]
        )

    # Apply combined rotation + translation in one transform
    import trimesh.transformations as tf

    # Rotate to point backward along X axis
    rot_z = tf.rotation_matrix(math.pi / 2, [0, 0, 1])
    rot_y = tf.rotation_matrix(-math.pi / 2, [0, 1, 0])
    trans = tf.translation_matrix([x_pos + length / 2, y_pos, z_pos])

    combined = trans @ rot_y @ rot_z
    engine.apply_transform(combined)

    return engine


# ===================================================================
# PHASE 3: TEXTURE EXTRACTION & UV MAPPING
# ===================================================================
def extract_color_palette(image_path: Path) -> np.ndarray:
    """Extract dominant colors from the image."""
    img = Image.open(image_path).convert("RGB")
    img_small = img.resize((64, 64))
    pixels = np.array(img_small).reshape(-1, 3)

    # Simple k-means clustering for dominant colors
    from scipy.cluster.vq import kmeans, vq

    k = 16
    centers, _ = kmeans(pixels.astype(np.float64) / 255.0, k)
    return centers * 255


def generate_uv_texture(
    image_path: Path,
    mesh: trimesh.Trimesh,
    output_dir: Path,
) -> tuple:
    """
    Generate a simple UV texture map from the source image.
    Returns (texture_image as PIL Image, uv_coords numpy array).
    """
    print("\n[3/4] Generating textures...")

    img = Image.open(image_path).convert("RGB")
    img_w, img_h = img.size
    img_arr = np.array(img)

    # Create UV coordinates via simple projection mapping
    vertices = mesh.vertices.copy()
    n_verts = len(vertices)

    # Normalize vertices to [-1, 1]
    extents = mesh.bounds[1] - mesh.bounds[0]
    center = mesh.centroid
    normalized = (vertices - center) / extents

    # Simple equirectangular UV mapping
    uv_coords = np.zeros((n_verts, 2), dtype=np.float32)

    for i in range(n_verts):
        # Map x to U (longitude-like)
        u = (normalized[i, 0] + 1.0) / 2.0
        # Map z to V (latitude-like)
        v = 1.0 - (normalized[i, 2] + 1.0) / 2.0
        # Handle y for side wrapping
        if abs(normalized[i, 1]) > 0.5:
            u = 0.5 + normalized[i, 1] * 0.5

        uv_coords[i] = [np.clip(u, 0, 1), np.clip(v, 0, 1)]

    # Sample colors from the original image at UV positions
    texture_colors = np.zeros((n_verts, 3), dtype=np.uint8)

    for i in range(n_verts):
        u, v = uv_coords[i]
        px = int(u * (img_w - 1)) % img_w
        py = int(v * (img_h - 1)) % img_h
        texture_colors[i] = img_arr[py, px]

    # Store as vertex colors
    mesh.visual.vertex_colors = np.column_stack([
        texture_colors,
        np.full(n_verts, 255, dtype=np.uint8),  # alpha
    ])

    # Also generate a flat texture image (PIL Image, not numpy)
    palette = extract_color_palette(image_path)
    tex_size = 512
    texture_img = np.full((tex_size, tex_size, 3), palette[0], dtype=np.uint8)

    # Create a simple texture by reprojecting the source image
    for i in range(tex_size):
        for j in range(tex_size):
            u = i / tex_size
            v = j / tex_size
            px = int(u * (img_w - 1)) % img_w
            py = int(v * (img_h - 1)) % img_h
            texture_img[i, j] = img_arr[py, px]

    texture_image = Image.fromarray(texture_img)
    tex_path = output_dir / "hellcat_texture.png"
    texture_image.save(str(tex_path))
    print(f"      Texture saved: {tex_path}")

    return texture_image, uv_coords


# ===================================================================
# PHASE 4: EXPORT TO GLB
# ===================================================================
def export_glb(
    mesh: trimesh.Trimesh,
    output_path: Path,
    texture_image: Optional[Image.Image] = None,
    uv_coords: Optional[np.ndarray] = None,
) -> str:
    """Export the mesh to GLB format with embedded texture."""
    print(f"\n[4/4] Exporting to {output_path.name}...")

    # Ensure mesh has clean topology
    mesh.fix_normals()
    mesh.process(validate=True)

    # Try to generate UVs if we have texture
    if texture_image is not None and uv_coords is not None:
        mesh.visual.uv = uv_coords

    # Export as GLB
    output_path.parent.mkdir(parents=True, exist_ok=True)

    mesh.export(str(output_path), file_type="glb")

    # Verify
    size = output_path.stat().st_size
    print(f"       {output_path.name} — {size / 1024:.1f} KB")
    print(f"      Vertices: {len(mesh.vertices)}")
    print(f"      Faces: {len(mesh.faces)}")

    # Quick validation: reload and check
    try:
        reloaded = trimesh.load(str(output_path))
        if hasattr(reloaded, 'vertices'):
            print(f"       Validation: reload OK ({len(reloaded.vertices)} verts)")
        elif hasattr(reloaded, 'geometry'):
            total = sum(len(g.vertices) for g in reloaded.geometry.values())
            print(f"       Validation: reload OK ({total} verts across "
                  f"{len(reloaded.geometry)} parts)")
        else:
            print(f"       Validation: reload OK (type={type(reloaded).__name__})")
    except Exception as e:
        print(f"       Validation warning: {e}")

    return str(output_path)


def export_obj(
    mesh: trimesh.Trimesh,
    output_path: Path,
    texture_image: Optional[Image.Image] = None,
    uv_coords: Optional[np.ndarray] = None,
) -> str:
    """Also export as OBJ for compatibility."""
    obj_path = output_path.with_suffix(".obj")
    mtl_path = output_path.with_suffix(".mtl")

    mesh.export(str(obj_path), file_type="obj")
    print(f"\n      Also exported: {obj_path.name}")

    # Save texture alongside
    if texture_image is not None:
        tex_path = output_path.with_suffix(".png")
        texture_image.save(str(tex_path))
        print(f"      Also exported: {tex_path.name}")

    return str(obj_path)


# ===================================================================
# IMAGE-BASED SILHOUETTE EXTRACTION (Bonus: from actual image data)
# ===================================================================
def extract_silhouette_depth_map(
    image_path: Path,
    view_region: tuple = None,
) -> Optional[np.ndarray]:
    """
    Attempt to extract a depth silhouette from one view of the image.
    This is a simple color-threshold approach.
    """
    try:
        img = Image.open(image_path).convert("RGB")
        arr = np.array(img)

        if view_region:
            x1, y1, x2, y2 = view_region
            arr = arr[y1:y2, x1:x2]

        # Simple luminance-based threshold
        gray = np.dot(arr[..., :3], [0.299, 0.587, 0.114])

        # Find dominant brightness levels (bimodal: dark ship vs light bg,
        # or vice versa)
        hist, bin_edges = np.histogram(gray.ravel(), bins=256)
        # Threshold at the valley between peaks
        mid = np.argmax(hist[128:]) + 128
        threshold = bin_edges[mid]

        # Silhouette: pixels significantly different from background
        bg_est = gray[0:5, 0:5].mean()  # corner sample
        silhouette = np.abs(gray - bg_est) > 50

        return silhouette.astype(np.uint8)

    except Exception as e:
        print(f"       Silhouette extraction failed: {e}")
        return None


# ===================================================================
# MAIN PIPELINE
# ===================================================================
def run_pipeline(
    image_path: Path = IMAGE_PATH,
    output_path: Path = OUTPUT_PATH,
    verbose: bool = False,
) -> str:
    """Run the full 3D mesh generation pipeline."""
    print("=" * 60)
    print("  3D MESH GENERATOR — Round 23")
    print("=" * 60)
    print(f"  Input:  {image_path}")
    print(f"  Output: {output_path}")
    print()

    # Validate input
    if not image_path.exists():
        print(f"[ERROR] Image not found: {image_path}")
        sys.exit(1)

    start_time = time.time()

    # ---- PHASE 1: Analyze ----
    specs = analyze_image_with_openai(image_path)
    if verbose:
        print(f"\n  Parsed specs: {json.dumps(specs, indent=2)[:500]}...")

    # Also try silhouette extraction for bonus detail
    silhouette = extract_silhouette_depth_map(image_path)
    if silhouette is not None:
        ship_pixels = silhouette.sum()
        total_pixels = silhouette.size
        print(f"  Silhouette: {ship_pixels/total_pixels*100:.1f}% of image is ship")

    # ---- PHASE 2: Generate mesh ----
    mesh, palette = generate_ship_mesh(specs)

    # ---- PHASE 3: Texture ----
    texture_img, uv_coords = generate_uv_texture(
        image_path, mesh, output_path.parent
    )

    # ---- PHASE 4: Export ----
    glb_path = export_glb(mesh, output_path, texture_img, uv_coords)

    # Bonus OBJ export
    export_obj(mesh, output_path, texture_img, uv_coords)

    elapsed = time.time() - start_time
    print(f"\n{'=' * 60}")
    print(f"  DONE in {elapsed:.1f}s")
    print(f"  → {glb_path}")
    print(f"{'=' * 60}")

    return glb_path


# ===================================================================
# CLI
# ===================================================================
def main():
    parser = argparse.ArgumentParser(
        description="Generate a 3D mesh (GLB) from a ship turnaround image."
    )
    parser.add_argument(
        "--image",
        type=Path,
        default=IMAGE_PATH,
        help="Path to input image (default: hellcat.jpg)",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=OUTPUT_PATH,
        help="Path for output GLB file (default: hellcat.glb)",
    )
    parser.add_argument(
        "--verbose", "-v",
        action="store_true",
        help="Print detailed debug output",
    )

    args = parser.parse_args()
    run_pipeline(image_path=args.image, output_path=args.output, verbose=args.verbose)


if __name__ == "__main__":
    main()
