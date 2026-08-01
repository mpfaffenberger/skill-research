#!/bin/bash
# Build contact sheet for round 10 (3 new skills)
cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design/round10

cat > contact_sheet.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Round 10 Contact Sheet — 3 New 3D Mesh Skills</title>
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
<h1>Round 10 — 3 New 3D Mesh Skills</h1>
<div class="subtitle">Wing Commander Hellcat V (F-54) — desktop (1440x900) screenshots</div>
<div class="grid">
  <div class="cell">
    <h2>TRELLIS v5 — 7/10</h2>
    <div class="meta">Dual mesh+splat export + 8K PBR + multi-modal encoder fusion • MIT</div>
    <img src="trellis5/desktop-viewport.png" alt="TRELLIS v5">
  </div>
  <div class="cell">
    <h2>MagicMesh — 6/10</h2>
    <div class="meta">Face tokens + LLM pipeline + chain-of-thought reasoning • MIT</div>
    <img src="magicmesh/desktop-viewport.png" alt="MagicMesh">
  </div>
  <div class="cell">
    <h2>Bolt3D — 5/10</h2>
    <div class="meta">Distilled feedforward + single-pass speed • MIT</div>
    <img src="bolt3d/desktop-viewport.png" alt="Bolt3D">
  </div>
</div>
</body>
</html>
EOF

echo "Contact sheet created at contact_sheet.html"
