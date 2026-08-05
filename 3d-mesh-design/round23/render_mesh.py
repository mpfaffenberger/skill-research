#!/usr/bin/env python3
"""Offscreen 3D renderer using pyrender + trimesh."""
import numpy as np
import trimesh
import pyrender


def render_mesh(mesh, width=1440, height=900, bg_color=(10, 10, 30)):
    """Render a trimesh mesh to an RGBA image array.

    Args:
        mesh: trimesh.Trimesh object
        width: Output width in pixels
        height: Output height in pixels
        bg_color: Background color as (R, G, B) tuple (0-255)

    Returns:
        numpy array of shape (height, width, 3) with uint8 RGB values
    """
    # Brighten vertex colors for better visibility
    bright_mesh = mesh.copy()
    vc = bright_mesh.visual.vertex_colors.copy()
    rgb = vc[:, :3].astype(np.float32)
    rgb = np.power(rgb / 255.0, 1 / 2.2)  # gamma to linear
    rgb = rgb * 2.5 + 0.3  # boost brightness
    rgb = np.clip(rgb, 0, 1)
    rgb = (np.power(rgb, 2.2) * 255).astype(np.uint8)
    bright_mesh.visual.vertex_colors = np.column_stack([rgb, vc[:, 3]])

    # Scene setup
    scene = pyrender.Scene(bg_color=np.array(bg_color) / 255.0)
    pr_mesh = pyrender.Mesh.from_trimesh(bright_mesh, smooth=True)
    scene.add(pr_mesh)

    # Lighting
    dlight = pyrender.DirectionalLight(color=np.ones(3), intensity=5.0)
    scene.add(dlight)

    dlight2 = pyrender.DirectionalLight(
        color=np.array([1.0, 0.95, 0.9]), intensity=8.0
    )
    light_pose = np.eye(4)
    light_pose[:3, 3] = [10, 20, 30]
    scene.add(dlight2, pose=light_pose)

    dlight3 = pyrender.DirectionalLight(
        color=np.array([0.6, 0.6, 1.0]), intensity=4.0
    )
    light_pose2 = np.eye(4)
    light_pose2[:3, 3] = [-15, 10, -20]
    scene.add(dlight3, pose=light_pose2)

    # Camera positioning
    extents = mesh.bounding_box.extents
    max_extent = max(extents)
    dist = max_extent * 2.5
    aspect = width / height

    camera = pyrender.PerspectiveCamera(yfov=np.pi / 4, aspectRatio=aspect)
    cam_pose = np.eye(4)
    cam_pose[:3, 3] = [0, max_extent * 0.5, dist]
    scene.add(camera, pose=cam_pose)

    # Render
    renderer = pyrender.OffscreenRenderer(width, height)
    color, _ = renderer.render(scene)
    renderer.delete()

    return color


if __name__ == "__main__":
    import argparse
    from PIL import Image

    parser = argparse.ArgumentParser(description="Render a 3D mesh to PNG")
    parser.add_argument("mesh", help="Path to GLB or OBJ file")
    parser.add_argument("--output", "-o", default="render.png", help="Output PNG path")
    parser.add_argument("--width", "-W", type=int, default=1440)
    parser.add_argument("--height", "-H", type=int, default=900)

    args = parser.parse_args()

    mesh = trimesh.load(args.mesh, force="mesh")
    image = render_mesh(mesh, args.width, args.height)

    Image.fromarray(image).save(args.output)
    print(f"Saved {args.output} ({args.width}x{args.height})")
