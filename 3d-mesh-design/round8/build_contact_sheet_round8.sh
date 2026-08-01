#!/bin/bash
# Build contact sheet for round 8 (3 new 2026-era skills)

cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design/round8

cat > contact_sheet.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Round 8 Contact Sheet — 2026-Era 3D Mesh Skills</title>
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
<h1>Round 8 — 3 New 2026-Era 3D Mesh Skills</h1>
<div class="subtitle">Wing Commander Hellcat V (F-54) — desktop (1440×900) screenshots</div>
<div class="grid">
  <div class="cell">
    <h2>TRELLIS.4 — 7/10</h2>
    <div class="meta">Multi-view fusion + UV unwrap + cascaded refinement • MIT</div>
    <img src="trellis4/desktop-viewport.png" alt="TRELLIS.4">
  </div>
  <div class="cell">
    <h2>Hunyuan3D-2.5 — 6/10</h2>
    <div class="meta">Multi-view fusion + cascaded refinement + 4K PBR • Tencent</div>
    <img src="hunyuan3d25/desktop-viewport.png" alt="Hunyuan3D-2.5">
  </div>
  <div class="cell">
    <h2>GRM — 5/10</h2>
    <div class="meta">Gaussian splat reconstruction + multi-view fusion • MIT</div>
    <img src="grm/desktop-viewport.png" alt="GRM">
  </div>
</div>
</body>
</html>
EOF

echo "Contact sheet created at contact_sheet.html"
