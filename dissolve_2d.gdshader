# DISSOLVE SHADER — 2D (canvas_item)
# Godot 4.3+ | Drop onto any Sprite2D, TextureRect, or Control via ShaderMaterial.
#
# Creates a noisy dissolve with a colored glowing edge.
# Control the progress with `dissolve_amount` (0 = intact, 1 = gone).

shader_type canvas_item;

# ──────────────────────────────────────────────
# UNIFORMS — tweak these in the inspector or via GDScript
# ──────────────────────────────────────────────

uniform float dissolve_amount : hint_range(0, 1) = 0.0;
    # 0 → nothing dissolved, 1 → fully dissolved. Animate this!

uniform float dissolve_detail : hint_range(1, 32) = 8.0;
    # Tiling scale on the noise. Higher = finer bubbles.

uniform float glow_width : hint_range(0.0, 0.5) = 0.08;
    # Width of the glowing edge band (in normalized threshold space).

uniform Color glow_color = Color(1.0, 0.4, 0.0, 1.0);
    # Color of the glowing edge. Try blue for icy, green for toxic.

uniform float glow_intensity : hint_range(0, 3) = 1.5;
    # How bright the glow pops.

uniform bool use_screen_read : hint_default_off = false;
    # When enabled, the glow tints with the screen color behind
    # the dissolving sprite for a "burning through background" look.

uniform Texture2D screen_texture : hint_screen_texture, renderer_screen_texture;
    # Required when use_screen_read is enabled.

# ──────────────────────────────────────────────
# NOISE — compact hash-based value noise (no texture needed)
# ──────────────────────────────────────────────

// 2D hash → pseudo-random float in [0,1]
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Smooth value noise via bilinear interpolation
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f); // smoothstep
    
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Layered (fBm-like) noise for organic dissolve
float dissolve_noise(vec2 uv) {
    float n = 0.0;
    float amp = 1.0;
    float freq = 1.0;
    for (int i = 0; i < 4; i++) {
        n += noise(uv * freq) * amp;
        freq *= 2.0;
        amp *= 0.5;
    }
    return n;
}

# ──────────────────────────────────────────────
# FRAGMENT — the actual pixel magic
# ──────────────────────────────────────────────

void fragment() {
    // Base color from the underlying texture (or material color)
    vec4 base = texture(TEXTURE, UV);
    
    // ── Dissolve mask ──
    float n = dissolve_noise(UV * dissolve_detail);
    float edge = n - dissolve_amount;
    
    // Glow: the narrow band around the threshold
    float glow = smoothstep(-glow_width, 0.0, edge) - smoothstep(0.0, glow_width, edge);
    
    // When use_screen_read is on, tint glow with what's behind us
    vec4 final_color = base;
    if (use_screen_read) {
        vec4 bg = texture(screen_texture, SCREEN_UV);
        final_color.rgb += glow_color.rgb * glow * glow_intensity * bg.rgb;
    } else {
        final_color.rgb += glow_color.rgb * glow * glow_intensity;
    }
    
    // Hard cutoff: pixels beyond the dissolve threshold become transparent
    float alpha = smoothstep(dissolve_amount - 0.02, dissolve_amount, n);
    final_color.a *= alpha;
    
    // Opt-in to transparency rendering (see pitfalls!)
    final_color.a = mix(final_color.a, base.a, 1.0);
    
    COLOR = final_color;
}
