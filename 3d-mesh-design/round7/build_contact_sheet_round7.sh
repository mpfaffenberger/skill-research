#!/bin/bash
# Build contact sheet for round 7 (3 new 2026-era skills)
# Shows all 3 viewers in a grid for quick comparison

cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design/round7

# Generate HTML for contact sheet
cat > contact_sheet.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Round 7 Contact Sheet — 2026-Era 3D Mesh Skills</title>
<style>
  body { margin: 0; padding: 20px; background: #0a0a14; color: #fff; font-family: ui-monospace, monospace; }
  h1 { color: #7df; margin-bottom: 8px; }
  .subtitle { opacity: 0.7; margin-bottom: 20px; font-size: 13px; }
  .grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; }
  .cell { background: rgba(255,255,255,0.03); border: 1px solid rgba(120,180,255,0.2); border-radius: 8px; overflow: hidden; }
  .cell h2 { margin: 12px; font-size: 14px; color: #7df; }
  .cell .meta { margin: 0 12px 12px; font-size: 11px; opacity: 0.7; }
  .cell img { width: 100%; display: block; }
  @media (max-width: 900px) { .grid { grid-template-columns: 1fr; } }
</style>
</head>
<body>
<h1>Round 7 — 3 New 2026-Era 3D Mesh Skills</h1>
<div class="subtitle">Wing Commander Hellcat V (F-54) — desktop (1440×900) screenshots</div>
<div class="grid">
  <div class="cell">
    <h2>TRELLIS.3 — 7/10</h2>
    <div class="meta">Hybrid o-voxel + SLAT + Gaussian splat fallback • MIT</div>
    <img src="trellis3/desktop-viewport.png" alt="TRELLIS.3">
  </div>
  <div class="cell">
    <h2>Hunyuan3D-3.0 — 7/10</h2>
    <div class="meta">8K PBR + native text encoder + cascaded refinement • Tencent</div>
    <img src="hunyuan3d3/desktop-viewport.png" alt="Hunyuan3D-3.0">
  </div>
  <div class="cell">
    <h2>GS-LRM v2 — 5/10</h2>
    <div class="meta">Multi-modal splat LRM with MIT • MIT</div>
    <img src="gslrm2/desktop-viewport.png" alt="GS-LRM v2">
  </div>
</div>
</body>
</html>
EOF

echo "Contact sheet created at contact_sheet.html"
