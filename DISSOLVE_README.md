#  Dissolve Shader with Glowing Edge — Godot 4.3+

Two versions of a dissolve shader: `dissolve_2d.gdshader` (canvas_item) and
`dissolve_3d.gdshader` (spatial), plus `dissolve_controller.gd` for runtime
animation.

## Quick Integration

### 2D Version
1. Create a **ShaderMaterial** on your Sprite2D / TextureRect / Control
2. Assign `dissolve_2d.gdshader` as its shader
3. Adjust uniforms in the inspector, or use `DissolveController.gd` for animation

### 3D Version
1. Create a **ShaderMaterial** on your MeshInstance3D
2. Assign `dissolve_3d.gdshader` as its shader
3. **Important:** Set `render_mode` in the shader to match your needs
   (default is `unshaded` — change to `world_vertex_coords` or similar if lit)

### Using the Controller
1. Attach `dissolve_controller.gd` to the same node
2. In the inspector, configure duration, auto-start, reverse, etc.
3. Call `start_dissolve()` or `start_reappear()` from anywhere

```gdscript
# From another script:
var dissolve := $MySprite.get_node("DissolveController")
dissolve.start_dissolve()
```

## Uniforms Reference

| Uniform | Type | Default | Description |
|---------|------|---------|-------------|
| `dissolve_amount` | float (0-1) | 0.0 | Progress: 0=intact, 1=gone |
| `dissolve_detail` | float (1-32) | 6-8 | Noise tiling scale |
| `glow_width` | float (0-0.5) | 0.08-0.1 | Band width of the glow edge |
| `glow_color` | Color | Orange | Glow tint |
| `glow_intensity` | float (0-5) | 1.5-2.0 | How bright the glow is |
| `vertex_displacement` | float | 0.05 (3D only) | Mesh warp at dissolve boundary |
| `use_screen_read` | bool | false (2D only) | Tint glow with background |
| `dissolve_texture` | Texture2D | null (3D only) | Custom noise texture override |

## Shader Architecture

```
NOISE GENERATION → DISSOLVE MASK → GLOW BAND → OUTPUT
                                    │
                    2D: COLOR = base + glow, alpha cutoff
                    3D: EMISSION = glow * rim, ALBEDO = texture, ALPHA = cutoff
```

##  Known Pitfalls

### 1. Godot 3.x → 4.x Migration Gotchas
- **`shader_type canvas_item`** not `shader_type canvas` (4.x rename)
- **`shader_type spatial`** not `shader_type spatial` (same name, but different built-ins)
- **`COLOR`** output variable in 2D (was `COLOR` in 3.x too, but 3D uses `ALBEDO`, `EMISSION`, `ALPHA` separately)
- **`TEXTURE`** and `UV` are still the built-in names — no change there
- **`hint_screen_texture`** is 4.x only (3.x used `hint_black` + manual screen capture)

### 2. Wrong Output Variables (3D)
- Don't write to `COLOR` in spatial shaders — use `ALBEDO`, `EMISSION`, `ALPHA`
- `EMISSION` is ADDITIVE by default (blends with bloom beautifully)
- `ALPHA` controls transparency; `ALBEDO` controls base color

### 3. Transparency Must Be Opted In
- For 2D: ensure the Sprite2D/TextureRect actually has an alpha channel in its texture
- For 3D: set `render_mode` to include transparency if needed:
  ```glsl
  render_mode unshaded, depth_prepass_alpha;
  ```
- Without proper transparency mode, you may see artifacts or solid black holes

### 4. Color Management / sRGB
- Textures sampled in shaders are linear-color by default in 4.x
- If your glow looks washed out, check **Viewport → VR / Color Space** settings
- The `glow_color` uniform is already in the correct space (editor handles sRGB→linear)

### 5. Screen Read Performance
- `hint_screen_texture` + `renderer_screen_texture` creates a render pass dependency
- Only enable `use_screen_read` when you actually need it
- On mobile, this can halve your framerate if overused

### 6. Noise Texture Coordinates (3D)
- The 3D shader uses **world position** for noise sampling
- If your mesh moves, the dissolve pattern moves with it (good for characters)
- For environmental dissolves (e.g., acid spreading on floor), use UV instead

### 7. `render_mode` Defaults
- The 3D shader defaults to `unshaded` — this means no lighting
- Change to your desired shading mode. Common options:
  ```glsl
  render_mode shading_unshaded;           // No lighting (current default)
  render_mode shading_simulated;          // Fake lighting
  render_mode world_vertex_coords;        // For world-space effects
  ```

### 8. Bloom Interaction
- The 3D `EMISSION` output interacts with **WorldEnvironment → Glow**
- If you don't see the glow, ensure:
  - WorldEnvironment has a Glow resource attached
  - Screen Space → Glow Strength > 0
- `glow_intensity` values above 2.0 will bloom beautifully

## Performance Notes

| Technique | Approx. Cost | Notes |
|-----------|-------------|-------|
| Procedural noise (4 octaves) | Medium | No texture memory, CPU-friendly |
| Custom noise texture | Low | Samples 1 texture, but uses VRAM |
| Screen read | High | Forces extra render pass |
| Vertex displacement | Low | Only affects visible vertices |

For mobile, consider reducing noise octaves (change `for` loop from 4 to 2-3)
or using a texture-based noise instead of procedural.

## Example: Death Animation

```gdscript
# In your enemy's script:
func take_damage(amount: float) -> void:
    health -= amount
    if health <= 0:
        die()

func die() -> void:
    var controller := get_node_or_null("DissolveController")
    if controller:
        controller.set_glow_color(Color(1.0, 0.2, 0.0)) # Red-hot death
        controller.set_glow_intensity(3.0)
        controller.start_dissolve()
```

---

Made with  by Biscuit the Code Puppy
