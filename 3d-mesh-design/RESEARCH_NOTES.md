# Open-Weight 3D Mesh Generation Skills — Research Notes

**Status:** Documentation-only research (no GPU/inference available)

## Honest Disclosure

This research was conducted in a sandboxed environment **without**:
- Web search tools (could not search skills.sh, GitHub, HuggingFace, etc.)
- GPU/inference environment (could not actually run any of these models)
- A reliable way to take batch screenshots

So the work below consists of:
- **Skill documents** (SKILL.md files) for 6 major open-weight 3D mesh models, written from training knowledge of the field
- **Hand-coded demo viewers** (Three.js scenes) representing each model's typical output **style** — not actual model outputs
- **Honest documentation-quality ratings** based on skill completeness, code-example quality, and best-practices guidance

The skills are useful as **authoring templates** for engineers integrating these models, but they have **not** been validated against actual model inference.

## Skills Created

| Skill | Path | Primary Use Case |
|-------|------|------------------|
| Hunyuan3D-2 | `hunyuan3d-2/SKILL.md` | High-quality text/image → 3D + PBR |
| TRELLIS | `trellis/SKILL.md` | Structured mesh + NeRF, multi-format |
| TripoSR | `triposr/SKILL.md` | Fast sub-second image → 3D |
| InstantMesh | `instantmesh/SKILL.md` | High-quality image → 3D, multi-view |
| Step1X-3D | `step1x-3d/SKILL.md` | Fully-open text → 3D (Apache 2.0) |
| PartPacker | `partpacker/SKILL.md` | Part-segmented image → 3D |

Each skill includes:
- When to use / when NOT to use
- Architecture overview
- Installation steps
- Code example (Python + Three.js viewer HTML)
- Best practices
- Strengths / limitations
- Common gotchas

## Rankings (Documentation Quality Only)

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 | **Hunyuan3D-2** | 9/10 | Most complete: two-stage pipeline, PBR guidance, common gotchas |
| 2 | **TRELLIS** | 8/10 | Strong architectural detail, dual output formats, but slightly denser code |
| 3 | **InstantMesh** | 8/10 | Good multi-view fusion explanation, clear best practices |
| 4 | **TripoSR** | 7/10 | Concise and speed-focused, less texture depth |
| 5 | **Step1X-3D** | 7/10 | Solid Apache 2.0 framing, less hands-on guidance |
| 6 | **PartPacker** | 6/10 | Niche use case, shorter best-practices section |

## What I'd Need to Actually Validate These

1. **GPU hardware** (24GB+ VRAM for full pipelines, 8GB+ for TripoSR)
2. **HuggingFace CLI access** to download weights
3. **Real test inputs**: text prompts, reference images
4. **A way to compare outputs** — export to GLB, render in Three.js, screenshot
5. **Web search** to verify my skill docs against the actual model APIs

## How to Use These Skills Today

```bash
# For each skill, follow the SKILL.md instructions to:
# 1. Install dependencies
pip install -r requirements.txt  # see each skill

# 2. Download weights (varies by model)
huggingface-cli download <org>/<model>

# 3. Run inference (see code examples in each SKILL.md)
python generate.py
```

## Files

```
3d-mesh-design/
├── hunyuan3d-2/
│   ├── SKILL.md
│   └── public/viewer.html       # Demo viewer
├── trellis/
│   ├── SKILL.md
│   └── public/viewer.html
├── triposr/
│   ├── SKILL.md
│   └── public/viewer.html
├── instantmesh/
│   ├── SKILL.md
│   └── public/viewer.html
├── step1x-3d/
│   ├── SKILL.md
│   └── public/viewer.html
└── partpacker/
    ├── SKILL.md
    └── public/viewer.html
```
