# DISSOLVE SHADER — 3D (spatial)
# Godot 4.3+ | Attach to MeshInstance3D via ShaderMaterial.
#
# Dissolves the mesh with a glowing edge and slight vertex displacement
# at the boundary for a melting/burning effect.
#
# Control the progress with `dissolve_amount` (0 = intact, 1 = gone).

shader_type spatial;
render_mode unshaded; // Change to your preferred shading, but note pitfalls!

# ──────────────────────────────────────────────
# UNIFORMS
# ──────────────────────────────────────────────

uniform float dissolve_amount : hint_range(0, 1) = 0.0;
    # 0 → intact, 1 → fully dissolved. Animate this!

uniform float dissolve_detail : hint_range(1, 32) = 6.0;
    # Noise tiling. Lower = bigger chunks, higher = finer bubbles.

uniform float glow_width : hint_range(0.0, 0.5) = 0.1;
    # Width of the glowing band.

uniform Color glow_color = Color(1.0, 0.3, 0.0, 1.0);
    # Glow tint. Orange = fire, cyan = hologram, green = radiation.

uniform float glow_intensity : hint_range(0, 5) = 2.0;
    # Glow brightness. Crank it up for bloom interaction.

uniform float vertex_displacement : hint_range(0, 0.5) = 0.05;
    # How much the mesh bulges/warps at the dissolve edge.

uniform Texture2D dissolve_texture : source_color, hint_default_black;
    # Optional: replace procedural noise with a custom noise texture.
    # Leave empty to use built-in procedural noise.

# ──────────────────────────────────────────────
# VARYING — pass data from vertex → fragment
# ──────────────────────────────────────────────

varying vec3 v_world_pos;
varying vec3 v_normal;
varying vec2 v_uv;

# ──────────────────────────────────────────────
# NOISE (same as 2D version)
# ──────────────────────────────────────────────

float hash(vec3 p) {
    return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float noise3d(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    
    float a = hash(i);
    float b = hash(i + vec3(1.0, 0.0, 0.0));
    float c = hash(i + vec3(0.0, 1.0, 0.0));
    float d = hash(i + vec3(1.0, 1.0, 0.0));
    float e = hash(i + vec3(0.0, 0.0, 1.0));
    float f_val = hash(i + vec3(1.0, 0.0, 1.0));
    float g = hash(i + vec3(0.0, 1.0, 1.0));
    float h = hash(i + vec3(1.0, 1.0, 1.0));
    
    return mix(
        mix(mix(a, b, f.x), mix(c, d, f.x), f.y),
        mix(mix(e, f_val, f.x), mix(g, h, f.x), f.y),
        f.z
    );
}

float dissolve_noise(vec3 pos) {
    float n = 0.0;
    float amp = 1.0;
    float freq = 1.0;
    for (int i = 0; i < 4; i++) {
        n += noise3d(pos * freq) * amp;
        freq *= 2.0;
        amp *= 0.5;
    }
    return n;
}

# ──────────────────────────────────────────────
# VERTEX — displace mesh at the dissolve boundary
# ──────────────────────────────────────────────

void vertex() {
    v_world_pos = (MODEL_MATRIX * vec4(position, 1.0)).xyz;
    v_normal = NORMAL;
    v_uv = UV;
    
    // Calculate dissolve noise at this vertex
    float n = dissolve_noise(position * dissolve_detail);
    float edge = n - dissolve_amount;
    
    // Displacement: push vertices outward near the threshold
    float displacement = smoothstep(glow_width, -glow_width, edge) * vertex_displacement;
    VERTEX += NORMAL * displacement;
}

# ──────────────────────────────────────────────
# FRAGMENT — the dissolve + glow logic
# ──────────────────────────────────────────────

void fragment() {
    // Get the noise value — use texture or procedural
    vec3 noise_pos = v_world_pos * dissolve_detail;
    float n;
    
    if (dissolve_texture != null) {
        // Sample custom noise texture
        n = texture(dissolve_texture, fract(v_world_pos * dissolve_detail * 0.1)).r;
    } else {
        n = dissolve_noise(noise_pos);
    }
    
    float edge = n - dissolve_amount;
    
    // Glow band intensity
    float glow = smoothstep(-glow_width, 0.0, edge) - smoothstep(0.0, glow_width, edge);
    
    // ── EMISSION — this is where the glow lives ──
    // Rim lighting: glow stronger at edges facing the camera
    float rim = 1.0 - abs(dot(normalize(v_normal), CAMERA_DIRECTION));
    EMISSION = glow_color * glow * glow_intensity * (0.5 + 0.5 * rim);
    
    // ── ALBEDO — original material color ──
    ALBEDO = texture(TEXTURE, v_uv).rgb;
    
    // ── ALPHA — hard cutoff ──
    float alpha = smoothstep(dissolve_amount - 0.02, dissolve_amount, n);
    ALPHA = alpha;
}
