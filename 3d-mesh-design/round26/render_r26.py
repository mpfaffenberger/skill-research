#!/usr/bin/env python3
"""Renderer for Round 26 mesh - pyrender offscreen with vertex colors."""

import numpy as np
import trimesh
import pyrender
from PIL import Image
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
MESH_PATH = SCRIPT_DIR / "hellcat_r26.glb"
DESKTOP_PATH = SCRIPT_DIR / "desktop.png"
MOBILE_PATH = SCRIPT_DIR / "mobile.png"


def render_mesh(mesh, width=1440, height=900, bg_color=(10, 10, 30)):
    """Render mesh splitting by color zones."""
    extents = mesh.bounding_box.extents
    max_e = max(extents)

    # Rotate mesh -90° around X so ship's large face (XY plane) faces camera
    # Pyrender camera: looks along -Z, +Y up
    rot = trimesh.transformations.rotation_matrix(np.radians(-90), [1, 0, 0])
    mesh = mesh.copy()
    mesh.apply_transform(rot)

    new_extents = mesh.bounding_box.extents
    new_center = mesh.bounds.mean(axis=0)
    new_max_e = max(new_extents)

    vc = mesh.visual.vertex_colors[:, :3].astype(np.float32) / 255.0
    vc_q = np.round(vc * 7) / 7
    unique = np.unique(vc_q, axis=0)

    scene = pyrender.Scene(bg_color=np.array(bg_color) / 255.0)
    assigned = np.zeros(len(mesh.faces), dtype=bool)

    for color in unique:
        mask = np.all(np.abs(vc_q - color) < 0.06, axis=1)
        face_matches = mask[mesh.faces].sum(axis=1)
        new_faces = mesh.faces[~assigned & (face_matches >= 2)]
        if len(new_faces) == 0:
            continue
        assigned[~assigned & (face_matches >= 2)] = True
        vi = np.unique(new_faces.flatten())
        vmap = np.full(len(mesh.vertices), -1, dtype=int)
        vmap[vi] = np.arange(len(vi))
        sf = vmap[new_faces]
        sub = trimesh.Trimesh(vertices=mesh.vertices[vi], faces=sf, process=False)
        mat = pyrender.MetallicRoughnessMaterial(
            baseColorFactor=[color[0], color[1], color[2], 1.0],
            metallicFactor=0.15, roughnessFactor=0.55,
        )
        scene.add(pyrender.Mesh.from_trimesh(sub, smooth=False, material=mat))

    remaining = mesh.faces[~assigned]
    if len(remaining) > 0:
        vi = np.unique(remaining.flatten())
        vmap = np.full(len(mesh.vertices), -1, dtype=int)
        vmap[vi] = np.arange(len(vi))
        sf = vmap[remaining]
        sub = trimesh.Trimesh(vertices=mesh.vertices[vi], faces=sf, process=False)
        mat = pyrender.MetallicRoughnessMaterial(
            baseColorFactor=[0.5, 0.5, 0.55, 1.0],
            metallicFactor=0.1, roughnessFactor=0.7,
        )
        scene.add(pyrender.Mesh.from_trimesh(sub, smooth=False, material=mat))

    # Lighting
    scene.add(pyrender.DirectionalLight(color=np.ones(3), intensity=3.0))
    scene.add(pyrender.DirectionalLight(color=np.array([1.0, 0.95, 0.9]), intensity=3.0))
    scene.add(pyrender.DirectionalLight(color=np.array([0.7, 0.7, 0.8]), intensity=2.0))

    # Camera - pyrender looks along -Z, +Y up
    # Rotated ship is in XZ plane, large face perpendicular to -Z
    is_portrait = height > width
    yfov = np.pi / 2.5 if is_portrait else np.pi / 4  # Wider FOV for portrait
    cam_dist = new_max_e * 1.2 if is_portrait else new_max_e * 0.9
    camera = pyrender.PerspectiveCamera(yfov=yfov, aspectRatio=width / height)
    cam_pose = np.eye(4)
    cam_pose[:3, 3] = [0, new_center[1] + new_max_e * 0.15, cam_dist]
    scene.add(camera, pose=cam_pose)

    renderer = pyrender.OffscreenRenderer(width, height)
    color, _ = renderer.render(scene)
    renderer.delete()
    return color


def main():
    mesh = trimesh.load(str(MESH_PATH), force="mesh")

    img = render_mesh(mesh, 1440, 900)
    Image.fromarray(img).save(str(DESKTOP_PATH))
    print(f"Saved {DESKTOP_PATH} ({img.shape[1]}x{img.shape[0]})")

    img2 = render_mesh(mesh, 390, 844)
    Image.fromarray(img2).save(str(MOBILE_PATH))
    print(f"Saved {MOBILE_PATH} ({img2.shape[1]}x{img2.shape[0]})")


if __name__ == "__main__":
    main()
