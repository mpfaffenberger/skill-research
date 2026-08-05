#!/usr/bin/env python3
"""Render the hellcat_r24.glb mesh using pyrender - dark background, proper lighting."""

import trimesh
import pyrender
import numpy as np
from PIL import Image
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent


def render_mesh(glb_path, output_path, width=1440, height=900):
    mesh = trimesh.load(str(glb_path), force='mesh')

    # Auto-scale and center
    bounds = mesh.bounds
    extents = bounds[1] - bounds[0]
    center = (bounds[0] + bounds[1]) / 2
    max_extent = np.max(extents)

    mesh.apply_translation(-center)
    scale_factor = 10.0 / max_extent
    mesh.vertices *= scale_factor

    # Dark background scene
    scene = pyrender.Scene(ambient_light=(0.0, 0.0, 0.0), bg_color=(10, 10, 20))

    # Gray metallic material
    material = pyrender.MetallicRoughnessMaterial(
        baseColorFactor=(0.5, 0.5, 0.55, 1.0),
        metallicFactor=0.7,
        roughnessFactor=0.4,
    )

    mesh_node = pyrender.Mesh.from_trimesh(mesh, material=material, smooth=True)
    scene.add(mesh_node)

    # Camera - positioned for a nice 3/4 view
    camera = pyrender.PerspectiveCamera(yfov=np.pi / 4.5, aspectRatio=width / height)

    # Look at origin from an angle
    dist = 25.0
    cam_pos = [dist, dist * 0.5, dist * 0.7]

    # Build lookAt transform
    target = np.array([0, 0, 0])
    forward = target - np.array(cam_pos)
    forward /= np.linalg.norm(forward)
    right = np.cross(forward, np.array([0, 1, 0]))
    right /= np.linalg.norm(right)
    up = np.cross(right, forward)

    camera_pose = np.eye(4)
    camera_pose[0, :3] = right
    camera_pose[1, :3] = up
    camera_pose[2, :3] = -forward
    camera_pose[:3, 3] = cam_pos

    scene.add(camera, pose=camera_pose)

    # Key light - main illumination
    light1 = pyrender.DirectionalLight(color=(1.0, 0.95, 0.9), intensity=1.5)
    light1_pose = np.eye(4)
    light1_pose[:3, 3] = [5, 10, 10]
    scene.add(light1, pose=light1_pose)

    # Fill light - softer, from side
    light2 = pyrender.DirectionalLight(color=(0.5, 0.5, 0.8), intensity=0.6)
    light2_pose = np.eye(4)
    light2_pose[:3, 3] = [-8, 5, -5]
    scene.add(light2, pose=light2_pose)

    # Rim light - back edge highlight
    light3 = pyrender.DirectionalLight(color=(1.0, 0.6, 0.3), intensity=0.4)
    light3_pose = np.eye(4)
    light3_pose[:3, 3] = [0, 3, -15]
    scene.add(light3, pose=light3_pose)

    # Render
    renderer = pyrender.OffscreenRenderer(width, height)
    color, depth = renderer.render(scene)

    Image.fromarray(color).save(str(output_path))
    print(f"  Saved: {output_path} ({width}x{height})")

    renderer.delete()
    return str(output_path)


if __name__ == "__main__":
    glb = SCRIPT_DIR / "hellcat_r24.glb"
    if not glb.exists():
        print(f"ERROR: {glb} not found")
        exit(1)

    print(f"Rendering {glb.name}...")
    render_mesh(glb, SCRIPT_DIR / "desktop.png", 1440, 900)
    render_mesh(glb, SCRIPT_DIR / "mobile.png", 390, 844)
    print("Done!")
