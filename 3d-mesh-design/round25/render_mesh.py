#!/usr/bin/env python3
"""Round 25 mesh renderer - uses pyrender with proper color handling."""

import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'round23'))
from render_mesh import render_mesh

import trimesh
import numpy as np
from PIL import Image
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
MESH_PATH = SCRIPT_DIR / "hellcat_r25.glb"
DESKTOP_PATH = SCRIPT_DIR / "desktop.png"
MOBILE_PATH = SCRIPT_DIR / "mobile.png"

def main():
    # Load mesh
    print(f"Loading {MESH_PATH}...")
    mesh = trimesh.load(str(MESH_PATH), force='mesh')
    print(f"  {len(mesh.vertices):,} vertices, {len(mesh.faces):,} faces")
    
    # Check colors
    vc = mesh.visual.vertex_colors
    if vc is not None:
        colors = set(map(tuple, vc))
        print(f"  {len(colors)} distinct colors")
        for c in sorted(colors):
            count = np.sum(np.all(vc[:, :4] == c, axis=1))
            print(f"    RGB({c[0]}, {c[1]}, {c[2]}): {count} verts")
    
    # Render desktop
    print("\nRendering desktop (1440x900)...")
    img = render_mesh(mesh, 1440, 900)
    Image.fromarray(img).save(str(DESKTOP_PATH))
    print(f"  Saved {DESKTOP_PATH} ({img.size})")
    
    # Render mobile
    print("Rendering mobile (390x844)...")
    img2 = render_mesh(mesh, 390, 844)
    Image.fromarray(img2).save(str(MOBILE_PATH))
    print(f"  Saved {MOBILE_PATH} ({img2.size})")

if __name__ == "__main__":
    main()
