#!/usr/bin/env python3
"""
Split a 4-view turnaround sheet into individual views.
Uses horizontal and vertical gap detection to find panel boundaries.
"""

import sys
sys.path.insert(0, '../round25')
sys.path.insert(0, '../round23')

import numpy as np
from PIL import Image
from pathlib import Path
import cv2
import json

SCRIPT_DIR = Path(__file__).resolve().parent
IMAGE_PATH = Path("/Users/mpfaffenberger/code/skill-research/hellcat.jpg")
OUTPUT_DIR = SCRIPT_DIR / "views"


def detect_panel_gaps(img):
    """Find horizontal and vertical gaps in a 2x2 turnaround sheet."""
    gray = np.mean(img, axis=2)
    h, w = gray.shape
    
    # Horizontal scan: find rows that are mostly dark (gap between top/bottom rows of panels)
    row_brightness = gray.mean(axis=1)
    # Vertical scan: find cols that are mostly dark (gap between left/right panels)
    col_brightness = gray.mean(axis=0)
    
    # Normalize
    row_norm = row_brightness / row_brightness.max()
    col_norm = col_brightness / col_brightness.max()
    
    # Find dark bands (below 20% brightness and at least 20px wide)
    row_dark = np.where(row_norm < 0.15)[0]
    col_dark = np.where(col_norm < 0.15)[0]
    
    # Group consecutive dark rows/cols into bands
    def find_bands(dark_indices, min_width=20):
        if len(dark_indices) == 0:
            return []
        bands = []
        start = dark_indices[0]
        prev = dark_indices[0]
        for idx in dark_indices[1:]:
            if idx - prev > 1:
                if prev - start + 1 >= min_width:
                    bands.append((start, prev + 1))
                start = idx
            prev = idx
        if prev - start + 1 >= min_width:
            bands.append((start, prev + 1))
        return bands
    
    row_bands = find_bands(row_dark, min_width=10)
    col_bands = find_bands(col_dark, min_width=10)
    
    print(f"Image size: {w}x{h}")
    print(f"Row gaps (dark bands): {row_bands}")
    print(f"Column gaps (dark bands): {col_bands}")
    
    # If we can't find gaps, estimate from image size (2x2 grid)
    if not row_bands:
        mid_h = h // 2
        row_bands = [(mid_h - 10, mid_h + 10)]
        print(f"Estimated row gap at y={mid_h}")
    
    if not col_bands:
        mid_w = w // 2
        col_bands = [(mid_w - 10, mid_w + 10)]
        print(f"Estimated column gap at x={mid_w}")
    
    # Filter out edge bands (within 5% of image edge)
    def filter_edge_bands(bands, total_size, edge_pct=0.05):
        return [b for b in bands if b[0] > total_size * edge_pct and b[1] < total_size * (1 - edge_pct)]
    
    row_internal = filter_edge_bands(row_bands, h)
    col_internal = filter_edge_bands(col_bands, w)
    
    if not row_internal:
        row_internal = [(h // 2 - 10, h // 2 + 10)]
    if not col_internal:
        col_internal = [(w // 2 - 10, w // 2 + 10)]
    
    return row_internal[0], col_internal[0]


def extract_silhouette(crop):
    """Extract silhouette mask and contour from a cropped view."""
    img = np.array(crop)
    gray = np.mean(img, axis=2)
    mask = gray > 15
    mask_uint8 = (mask * 255).astype(np.uint8)
    
    # Morphological cleanup
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
    cleaned = cv2.morphologyEx(mask_uint8, cv2.MORPH_CLOSE, kernel)
    
    # Find largest contour
    contours, _ = cv2.findContours(cleaned, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    if not contours:
        return mask, None
    
    largest = max(contours, key=cv2.contourArea)
    return mask, largest


def get_filled_silhouette(mask, axis='horizontal', downsample=1):
    """Extract filled silhouette profile from a binary mask.
    For each x (horizontal axis), returns (y_min, y_max) of filled region.
    For each y (vertical axis), returns (x_min, x_max) of filled region.
    """
    mh, mw = mask.shape
    profile = {}
    
    if axis == 'horizontal':
        for x in range(0, mw, downsample):
            ys = np.where(mask[:, x])[0]
            if len(ys) > 0:
                profile[x] = (int(ys.min()), int(ys.max()))
    else:
        for y in range(0, mh, downsample):
            xs = np.where(mask[y, :])[0]
            if len(xs) > 0:
                profile[y] = (int(xs.min()), int(xs.max()))
    return profile


def extract_color_samples(crop, num_samples=32):
    """Extract representative color samples from a cropped view."""
    img = np.array(crop).astype(float)
    gray = np.mean(img, axis=2)
    mask = gray > 15
    
    # Resample to smaller grid for color extraction
    h, w = img.shape[:2]
    step_x = max(1, w // num_samples)
    step_y = max(1, h // num_samples)
    
    colors = []
    for y in range(0, h, step_y):
        for x in range(0, w, step_x):
            if mask[y, x]:
                colors.append(img[y, x].tolist())
    
    # Cluster colors
    if len(colors) < 4:
        return np.array(colors) if colors else np.array([[128, 128, 140]])
    
    colors_arr = np.array(colors)
    # Simple k-means with k=8
    from scipy.cluster.vq import kmeans, vq
    centers, _ = kmeans(colors_arr / 255.0, 8)
    return (centers * 255).astype(int)


def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    
    img = np.array(Image.open(IMAGE_PATH))
    h, w = img.shape[:2]
    
    # Detect panel gaps
    row_gap, col_gap = detect_panel_gaps(img)
    row_split = (row_gap[0] + row_gap[1]) // 2
    col_split = (col_gap[0] + col_gap[1]) // 2
    
    print(f"\nSplitting at row={row_split}, col={col_split}")
    
    # Extract 4 panels
    panels = {
        'front': img[:row_split, :col_split],       # top-left
        'side': img[:row_split, col_split:],         # top-right
        'top': img[row_split:, :col_split],          # bottom-left
        'iso': img[row_split:, col_split:],          # bottom-right
    }
    
    profiles = {}
    
    for name, panel in panels.items():
        print(f"\n{name} view: {panel.shape[1]}x{panel.shape[0]}")
        
        # Crop to content (remove black borders)
        gray = np.mean(panel, axis=2)
        mask = gray > 15
        rows = np.where(mask.any(axis=1))[0]
        cols = np.where(mask.any(axis=0))[0]
        
        ch, cw = panel.shape[:2]
        if len(rows) > 10 and len(cols) > 10:
            content = panel[rows.min():rows.max()+1, cols.min():cols.max()+1]
            cbbox = (int(cols.min()), int(rows.min()), int(cols.max()-cols.min()+1), int(rows.max()-rows.min()+1))
        else:
            content = panel
            cbbox = (0, 0, cw, ch)
        
        # Save cropped view
        view_path = OUTPUT_DIR / f"{name}.png"
        Image.fromarray(content).save(view_path)
        
        # Extract filled silhouette profiles directly from mask
        cgray = np.mean(content, axis=2)
        cmask = cgray > 15
        
        # Save mask
        mask_path = OUTPUT_DIR / f"{name}_mask.png"
        Image.fromarray((cmask * 255).astype(np.uint8)).save(mask_path)
        
        # Downsample for compactness
        ds = max(1, content.shape[1] // 300)  # target ~300 points
        h_profile = get_filled_silhouette(cmask, 'horizontal', downsample=ds)
        v_profile = get_filled_silhouette(cmask, 'vertical', downsample=ds)
        
        profiles[name] = {
            'h_profile': h_profile,
            'v_profile': v_profile,
            'size': (content.shape[1], content.shape[0]),
            'content_bbox': cbbox,
        }
        
        # Extract colors
        color_centers = extract_color_samples(content)
        profiles[name]['colors'] = color_centers.tolist()
        
        print(f"  Content: {content.shape[1]}x{content.shape[0]}")
        print(f"  H-profile points: {len(h_profile)}")
        print(f"  V-profile points: {len(v_profile)}")
    
    # Save all profiles as JSON
    with open(OUTPUT_DIR / "profiles.json", 'w') as f:
        json.dump(profiles, f, default=str)
    
    print(f"\n Saved views and profiles to {OUTPUT_DIR}/")


if __name__ == "__main__":
    main()
