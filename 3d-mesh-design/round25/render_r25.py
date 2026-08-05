#!/usr/bin/env python3
"""Renderer that splits mesh by color, using baseColorFactor per submesh."""

import trimesh
import numpy as np
import pyrender
from PIL import Image
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
MESH_PATH = SCRIPT_DIR / "hellcat_r25.glb"
DESKTOP_PATH = SCRIPT_DIR / "desktop.png"
MOBILE_PATH = SCRIPT_DIR / "mobile.png"


def render_mesh(mesh, width=1440, height=900, bg_color=(10, 10, 30)):
    vc = mesh.visual.vertex_colors[:, :3].astype(np.float32) / 255.0

    # Quantize to 7 levels per channel
    vc_q = np.round(vc * 7) / 7
    unique = np.unique(vc_q, axis=0)

    scene = pyrender.Scene(bg_color=np.array(bg_color) / 255.0)

    # Track which faces have been assigned
    assigned = np.zeros(len(mesh.faces), dtype=bool)

    for color in unique:
        mask = np.all(np.abs(vc_q - color) < 0.05, axis=1)
        # Assign to faces where at least 2 vertices match (prevents gaps)
        face_match_count = mask[mesh.faces].sum(axis=1)
        faces = mesh.faces[~assigned & (face_match_count >= 2)]
        if len(faces) == 0:
            continue
        
        assigned[~assigned & (face_match_count >= 2)] = True

        # Build submesh
        vi = np.unique(faces.flatten())
        vmap = np.full(len(mesh.vertices), -1, dtype=int)
        vmap[vi] = np.arange(len(vi))
        sf = vmap[faces]

        sub = trimesh.Trimesh(vertices=mesh.vertices[vi], faces=sf, process=False)

        # Material with this color
        mat = pyrender.MetallicRoughnessMaterial(
            baseColorFactor=[color[0], color[1], color[2], 1.0],
            metallicFactor=0.0,
            roughnessFactor=0.8,
        )
        scene.add(pyrender.Mesh.from_trimesh(sub, smooth=False, material=mat))

    # Assign any remaining unassigned faces to nearest color
    if not assigned.all():
        remaining_faces = mesh.faces[~assigned]
        if len(remaining_faces) > 0:
            vi = np.unique(remaining_faces.flatten())
            vmap = np.full(len(mesh.vertices), -1, dtype=int)
            vmap[vi] = np.arange(len(vi))
            sf = vmap[remaining_faces]
            sub = trimesh.Trimesh(vertices=mesh.vertices[vi], faces=sf, process=False)
            mat = pyrender.MetallicRoughnessMaterial(
                baseColorFactor=[0.3, 0.3, 0.35, 1.0],
                metallicFactor=0.0,
                roughnessFactor=0.8,
            )
            scene.add(pyrender.Mesh.from_trimesh(sub, smooth=False, material=mat))

    # Lighting - softer for better color visibility
    scene.add(pyrender.DirectionalLight(color=np.ones(3), intensity=2.0))
    scene.add(pyrender.DirectionalLight(
        color=np.array([1.0, 0.95, 0.9]), intensity=3.0
    ))
    scene.add(pyrender.DirectionalLight(
        color=np.array([0.7, 0.7, 0.8]), intensity=2.0
    ))

    # Camera
    extents = mesh.bounding_box.extents
    max_extent = max(extents)
    dist = max_extent * 2.0  # Closer
    camera = pyrender.PerspectiveCamera(yfov=np.pi/4, aspectRatio=width/height)
    cam_pose = np.eye(4)
    cam_pose[:3, 3] = [0, max_extent * 0.3, dist]
    scene.add(camera, pose=cam_pose)

    renderer = pyrender.OffscreenRenderer(width, height)
    color, _ = renderer.render(scene)
    renderer.delete()
    return color


def main():
    mesh = trimesh.load(str(MESH_PATH), force='mesh')

    img = render_mesh(mesh, 1440, 900)
    Image.fromarray(img).save(str(DESKTOP_PATH))
    print(f"Saved {DESKTOP_PATH}")

    img2 = render_mesh(mesh, 390, 844)
    Image.fromarray(img2).save(str(MOBILE_PATH))
    print(f"Saved {MOBILE_PATH}")


if __name__ == "__main__":
    main()
