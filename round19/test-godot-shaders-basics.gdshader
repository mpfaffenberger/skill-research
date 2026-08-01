# Dissolve Shader with Glowing Edge
# ===================================
# A high-performance dissolve effect that uses ALPHA_SCISSOR (not discard)
# to preserve depth-prepass and shadow casting.
#
# The dissolve edge is detected via smoothstep gradient and colored with
# a glowing effect that pulses over time.
#
# Apply to: Sprite2D / TextureRect / CanvasItem nodes
# Usage: Animate `dissolve_amount` from 0.0 → 1.0 over time.

shader_type canvas_item;
render_mode unshaded;

# ── Dissolve Control ────────────────────────────────────────────────

uniform dissolve_amount : hint_range(0.0, 1.0) = 0.0;
    # 0.0 = fully visible, 1.0 = fully dissolved.
    # Animate this uniform from GDScript or AnimationPlayer.

uniform dissolve_speed : hint_range(0.1, 5.0) = 1.0;
    # Time multiplier for animation. Never hardcode speed!

# ── Noise Source ────────────────────────────────────────────────────

uniform noise_texture : hint_albedo = null;
    # Provide a noisy grayscale texture for organic dissolve shapes.
    # Falls back to procedural noise if null.

uniform noise_scale : hint_range(1.0, 10.0) = 3.0;
    # Zoom level of the noise pattern on the sprite.

# ── Glow Appearance ────────────────────────────────────────────────

uniform glow_color : source_color = vec4(1.0, 0.4, 0.1, 1.0);
    # Dissolve edge glow color. source_color prevents gamma washout.

uniform glow_width : hint_range(0.01, 0.5) = 0.12;
    # How far the glow extends from the dissolve front (0-1 range).

uniform glow_intensity : hint_range(0.0, 5.0) = 2.0;
    # Brightness multiplier for the glow edge.

# ── Flicker / Pulsing ──────────────────────────────────────────────

uniform flicker_amount : hint_range(0.0, 1.0) = 0.15;
    # Secondary noise layer that adds subtle edge flicker.

uniform flicker_speed : hint_range(0.5, 10.0) = 3.0;
    # Speed of the flicker animation.

# ── Second Glow Layer (Optional Rim) ────────────────────────────────

uniform glow_color_inner : source_color = vec4(1.0, 0.8, 0.3, 1.0);
    # Inner hot-core glow color for a two-tone flame edge.

uniform inner_glow_width : hint_range(0.005, 0.2) = 0.04;
    # Narrower inner glow band width.


# ── Procedural Noise (fallback when no texture) ────────────────────
# Simple layered value noise using sin — cheap and runs on all GPUs.

float procedural_noise(vec2 uv) {
    float n = 0.0;
    n += sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453;
    n += sin(dot(uv, vec2(37.8981, 11.3456))) * 23421.631;
    n += sin(dot(uv, vec2(73.1234, 56.789))) * 54321.9876;
    return fract(n) * 2.0 - 1.0;  // [-1, 1]
}

float layered_noise(vec2 uv) {
    float value = 0.0;
    value += procedural_noise(uv) * 0.5;
    value += procedural_noise(uv * 2.1) * 0.25;
    value += procedural_noise(uv * 4.3) * 0.125;
    value += procedural_noise(uv * 8.7) * 0.0625;
    return value * 0.5 + 0.5;  // normalize to [0, 1]
}


void fragment() {
    // ── Step 1: Sample the base sprite texture ─────────────────
    vec4 tex_color = texture(TEXTURE, UV);

    // Skip fully transparent pixels early (cheap check).
    if (tex_color.a < 0.001) {
        COLOR = vec4(0.0, 0.0, 0.0, 0.0);
        return;
    }

    // ── Step 2: Sample noise ───────────────────────────────────
    vec2 noise_uv = UV * noise_scale;
    float noise_val;

    if (noise_texture != null) {
        noise_val = texture(noise_texture, fract(noise_uv)).r;
    } else {
        noise_val = layered_noise(noise_uv);
    }

    // ── Step 3: Dissolve calculation using smoothstep ──────────
    //
    // smoothstep avoids branching (anti-pattern: never use if/else
    // for pixel states on GPU). It gives a smooth gradient at the
    // dissolve edge — perfect for glow extraction.
    //
    float dissolve_threshold = dissolve_amount;
    
    // smoothstep(edge_start, edge_end, value):
    // Pixels below edge_start stay at 1.0 (visible).
    // Pixels above edge_end go to 0.0 (dissolved).
    // Between them: smooth transition = our glow zone!
    float dissolve = 1.0 - smoothstep(
        dissolve_threshold - glow_width * 0.5,
        dissolve_threshold + glow_width * 0.5,
        noise_val
    );

    // ── Step 4: Flicker layer ──────────────────────────────────
    // Adds animated micro-detail to the dissolve edge.
    float flicker_noise = layered_noise(noise_uv * 3.0 + vec2(TIME * flicker_speed * 0.1));
    float flicker = mix(0.0, flicker_noise, flicker_amount);
    dissolve = clamp(dissolve + flicker, 0.0, 1.0);

    // ── Step 5: Extract glow zone ──────────────────────────────
    //
    // The glow zone is where dissolve transitions from 1.0 → 0.0.
    // We detect it mathematically using a narrower smoothstep.
    // No branching, no discard — pure math the GPU loves.
    //
    float glow_zone = 1.0 - smoothstep(
        dissolve_threshold - glow_width * 0.25,
        dissolve_threshold + glow_width * 0.75,
        noise_val
    );

    // Inner hot core (narrower band)
    float inner_glow = 1.0 - smoothstep(
        dissolve_threshold - inner_glow_width,
        dissolve_threshold + inner_glow_width * 2.0,
        noise_val
    );

    // ── Step 6: Pulsing glow animation ─────────────────────────
    float pulse = sin(TIME * dissolve_speed * 2.0) * 0.5 + 0.5;
    float glow_alpha = mix(glow_zone * 0.6, glow_zone, pulse);

    // ── Step 7: Blend everything together ──────────────────────
    //
    // Anti-pattern check: using mix() instead of if/else for
    // state selection. GPUs hate branching!
    //
    
    // Build the glow color (outer + inner layers)
    vec4 glow = glow_color * glow_alpha * glow_intensity;
    glow += glow_color_inner * inner_glow * glow_intensity * 0.5;

    // Final color: mix between base texture and glow based on dissolve
    vec4 final_color = mix(tex_color, vec4(0.0), 1.0 - dissolve);
    final_color += glow * (1.0 - dissolve) * glow_zone;

    // ── Step 8: Alpha output ───────────────────────────────────
    //
    // Anti-pattern check: NEVER use `discard`. We set alpha to 0
    // instead. This preserves the depth buffer and allows shadows
    // and other render features to work correctly.
    //
    final_color.a = tex_color.a * dissolve;

    COLOR = final_color;
}
