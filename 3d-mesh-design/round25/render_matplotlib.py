#!/usr/bin/env python3
"""Matplotlib-based renderer for Round 25."""

import sys
sys.path.insert(0, '../round23')

import trimesh
import numpy as np
from PIL import Image
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

SCRIPT_DIR = Path(__file__).resolve().parent
MESH_PATH = SCRIPT_DIR / "hellcat_r25.glb"
DESKTOP_PATH = SCRIPT_DIR / "desktop.png"
MOBILE_PATH = SCRIPT_DIR / "mobile.png"

def render_mesh(mesh, width, height, azim=45, elev=-20, dpi=150):
    """Render mesh using matplotlib with proper vertex colors."""
    
    # Get mesh data
    verts = mesh.vertices.copy()
    faces = mesh.faces.copy()
    
    # Get vertex colors
    if mesh.visual.vertex_colors is not None:
        vc = mesh.visual.vertex_colors[:, :3].astype(float) / 255.0
    else:
        vc = np.ones((len(verts), 3)) * 0.7
    
    # Compute face colors from vertex colors
    face_colors = vc[faces].mean(axis=1)
    
    # Build polygons
    polygons = [verts[f] for f in faces]
    
    # Create figure
    fig = plt.figure(figsize=(width/100, height/100), dpi=100)
    ax = fig.add_subplot(111, projection='3d')
    
    # Add collection
    collection = Poly3DCollection(polygons, facecolors=face_colors,
                                  edgecolors='none', alpha=1.0,
                                  shade=True, lightsource=None)
    ax.add_collection3d(collection)
    
    # Set limits
    bounds = mesh.bounds
    center = (bounds[0] + bounds[1]) / 2
    extent = max(bounds[1] - bounds[0])
    
    ax.set_xlim(center[0] - extent*0.7, center[0] + extent*0.7)
    ax.set_ylim(center[1] - extent*0.7, center[1] + extent*0.7)
    ax.set_zlim(center[2] - extent*0.7, center[2] + extent*0.7)
    
    # View
    ax.view_init(elev=elev, azim=azim)
    ax.set_facecolor([0.02, 0.02, 0.05])
    fig.patch.set_facecolor([0.02, 0.02, 0.05])
    ax.grid(False)
    ax.set_axis_off()
    ax.dist = 8  # Camera distance
    
    # Save
    fig.savefig(str(DESKTOP_PATH), dpi=100, bbox_inches='tight',
                facecolor=fig.get_facecolor(), transparent=False)
    plt.close(fig)
    return width, height

def main():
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
    render_mesh(mesh, 1440, 900)
    print(f"  Saved {DESKTOP_PATH}")
    
    # Render mobile  
    print("Rendering mobile (390x844)...")
    # For mobile, use different angle
    fig = plt.figure(figsize=(390/100, 844/100), dpi=100)
    ax = fig.add_subplot(111, projection='3d')
    
    verts = mesh.vertices
    faces = mesh.faces
    vc = mesh.visual.vertex_colors[:, :3].astype(float) / 255.0
    face_colors = vc[faces].mean(axis=1)
    polygons = [verts[f] for f in faces]
    
    collection = Poly3DCollection(polygons, facecolors=face_colors,
                                  edgecolors='none', alpha=1.0)
    ax.add_collection3d(collection)
    
    bounds = mesh.bounds
    center = (bounds[0] + bounds[1]) / 2
    extent = max(bounds[1] - bounds[0])
    ax.set_xlim(center[0] - extent*0.7, center[0] + extent*0.7)
    ax.set_ylim(center[1] - extent*0.7, center[1] + extent*0.7)
    ax.set_zlim(center[2] - extent*0.7, center[2] + extent*0.7)
    ax.view_init(elev=-30, azim=60)
    ax.set_facecolor([0.02, 0.02, 0.05])
    fig.patch.set_facecolor([0.02, 0.02, 0.05])
    ax.grid(False)
    ax.set_axis_off()
    ax.dist = 8
    
    fig.savefig(str(MOBILE_PATH), dpi=100, bbox_inches='tight',
                facecolor=fig.get_facecolor(), transparent=False)
    plt.close(fig)
    print(f"  Saved {MOBILE_PATH}")

if __name__ == "__main__":
    main()
