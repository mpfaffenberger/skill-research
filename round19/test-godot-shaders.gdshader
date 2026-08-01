# Dissolve Shader with Glowing Edge Effect
# Godot 4.3+ | canvas_item (2D)
#
# Usage:
#   1. Create a ShaderMaterial and assign this .gdshader to it.
#   2. Assign the ShaderMaterial to any CanvasItem node's `material` property.
#   3. Animate `dissolve_amount` from 0.0 → 1.0 (e.g. via GDScript or AnimationPlayer).
#
# GDScript example:
#   $Sprite2D.material.set_shader_parameter("dissolve_amount", 0.7)
#
# 3.x → 4.x migration notes:
#   - `hint_color` / `hint_albedo` / `hint_white` are now `source_color` (sRGB-correct).
#   - `hint_range` remains unchanged.
#   - `SCREEN_TEXTURE` is removed; use `uniform sampler2D x : hint_screen_texture`.
#   - Built-in `TEXTURE`, `UV`, and `TIME` still work in canvas_item shaders.
#   - Output is `COLOR` for canvas_item (not ALBEDO — that's spatial only).

shader_type canvas_item;

# ── Dissolve Controls ───────────────────────────────────────────────

uniform float dissolve_amount : hint_range(0.0, 1.0) = 0.0;
	// 0.0 = fully visible, 1.0 = fully dissolved. Animate this over time.

uniform float dissolve_speed : hint_range(0.0, 5.0) = 1.0;
	// Speed of the automatic time-based dissolve progression.
	// Set to 0.0 to control dissolve_amount entirely from code.

uniform float noise_scale : hint_range(0.5, 10.0) = 3.0;
	// Zoom level of the noise texture. Higher = finer detail.

uniform float noise_detail : hint_range(1.0, 5.0) = 3.0;
	// Number of noise octaves for organic variation. Higher = more detail.

# ── Glow Controls ───────────────────────────────────────────────────

uniform vec4 glow_color : source_color = vec4(1.0, 0.35, 0.05, 1.0);
	// source_color ensures sRGB → linear conversion in the inspector.

uniform float glow_width : hint_range(0.01, 0.5) = 0.12;
	// Width of the glow band around the dissolve edge (in normalized UV space).

uniform float glow_intensity : hint_range(0.0, 5.0) = 2.0;
	// Brightness multiplier for the glow emission.

# ── Original Texture Tint (optional) ───────────────────────────────

uniform vec4 tint : source_color = vec4(1.0);
	// Optional color multiplier for the base texture. Set to white for none.

# ── Procedural Noise ───────────────────────────────────────────────
# Simple hash → value noise → fBm. No external texture needed.
# This keeps the shader fully self-contained (single .gdshader file).

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);                       // smoothstep interpolation

	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));

	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);   // bilinear interpolation
}

float fbm_noise(vec2 p) {
	// Fractional Brownian Motion — layered noise for organic patterns.
	float value  = 0.0;
	float amplitude = 0.5;

	for (float octave = 0.0; octave < 5.0; octave++) {
		// Respect the noise_detail uniform to limit octaves.
		if (octave >= noise_detail) break;
		value += amplitude * noise(p);
		p     *= 2.0;                                   // frequency doubles each octave
		amplitude *= 0.5;                               // amplitude halves each octave
	}
	return value;
}

# ── Fragment Shader ─────────────────────────────────────────────────

void fragment() {

	// Sample the node's original texture (built-in TEXTURE uniform).
	vec4 tex_color = texture(TEXTURE, UV) * tint;

	// ── Dissolve Noise ─────────────────────────────────────────
	// Animate the noise position slowly over TIME for a "breathing" dissolve.
	// Uses fract(TIME) to avoid precision drift on long-running scenes.
	vec2 noise_uv = UV * noise_scale;
	noise_uv.x += fract(TIME * 0.05);
	noise_uv.y += fract(TIME * 0.03);

	float n = fbm_noise(noise_uv);

	// Blended threshold: combines manual dissolve_amount with auto time animation.
	// When dissolve_speed == 0, only dissolve_amount controls the effect.
	float time_progress = fract(TIME * dissolve_speed * 0.1);
	float threshold = mix(dissolve_amount, time_progress, smoothstep(0.0, 1.0, dissolve_speed));

	// Distance from the pixel's noise value to the dissolve threshold.
	// Negative = dissolved (below threshold), Positive = surviving (above threshold).
	float distance = n - threshold;

	// ── Glow Edge Detection ────────────────────────────────────
	// Smoothstep creates a soft glow band at the dissolve boundary.
	// Glow is brightest at distance == 0 (the edge) and fades outward.
	float glow = smoothstep(-glow_width, 0.0, distance);
	glow *= 1.0 - smoothstep(0.0, glow_width, distance);

	// ── Alpha Mask ─────────────────────────────────────────────
	// Soft dissolve edge: pixels near threshold fade out gradually.
	// The skill recommends avoiding discard; use COLOR.a instead.
	float alpha = smoothstep(-0.08, 0.0, distance);
	alpha *= tex_color.a;                              // respect original texture alpha

	// ── Compose Output ─────────────────────────────────────────
	// Use max(alpha, glow) so the glow stays visible even where texture is gone.
	vec4 result = tex_color;
	result.rgb += glow_color.rgb * glow * glow_intensity;
	result.a    = max(alpha, glow_color.a * glow);

	COLOR = result;
}
