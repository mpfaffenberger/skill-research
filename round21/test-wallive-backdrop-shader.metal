// Dissolve Edge Glow — Wallive Dynamic Island ambient glow shader
// The island's edges appear to dissolve into misty embers, with soft
// noise-driven boundaries that breathe with the music.
//
// Bass  → glow thickness / reach
// Mid   → dissolve activity (churn)
// Beat  → brightness pulses
// Treble → hue shimmer
//
// IMPORTANT: This is ONLY the glowShader function. Wallive supplies
// the prelude, vertex/fragment wrappers, uniforms, helpers, blending,
// and clipping. Do NOT add #include, main, vertex, fragment, or
// custom uniforms.

float4 islandCustomGlow(float2 frag, float2 uv, constant GlowUniforms& u) {
    // --- Position relative to island center ---
    float2 p = frag - u.islandCenter;
    float2 halfSize = u.islandSize * 0.5;

    // --- Distance to island edge (negative = inside) ---
    float d = sdRoundedBox(p, halfSize, u.cornerRadius);

    // Only render outside the island shell
    float outside = max(d, 0.0);
    if (outside < 0.0) {
        return float4(0.0, 0.0, 0.0, 0.0);
    }

    // --- Clamp music params for safety ---
    float bass   = clamp(u.bass,   0.0, 1.0);
    float mid    = clamp(u.mid,    0.0, 1.0);
    float beat   = clamp(u.beat,   0.0, 1.0);
    float treble = clamp(u.treble, 0.0, 1.0);
    float time   = u.time;

    // --- Shader parameter aliases ---
    float speed = max(u.shaderParameters.x, 0.18);
    float range = max(u.shaderParameters.y, 0.35);

    // ============================================================
    // DISSOLVE NOISE LAYERS
    // Three octaves of noise at different frequencies create the
    // organic "melting" edge effect. Each layer is modulated by
    // a different music param.
    // ============================================================

    // Coarse dissolve — bass-driven, slow and thick
    float coarseNoise = noise(uv * 3.5 + time * speed * 0.15);
    coarseNoise = 0.5 + 0.5 * (2.0 * coarseNoise - 1.0) * (0.6 + bass * 0.4);

    // Medium dissolve — mid-driven, more activity
    float medNoise = noise(uv * 7.0 + time * speed * 0.35 + 17.0);
    medNoise = 0.5 + 0.5 * (2.0 * medNoise - 1.0) * (0.5 + mid * 0.5);

    // Fine dissolve — subtle detail shimmer
    float fineNoise = noise(uv * 14.0 + time * speed * 0.6 + 43.0);
    fineNoise = 0.5 + 0.5 * (2.0 * fineNoise - 1.0) * 0.4;

    // Blend layers into a unified dissolve mask
    float dissolveMask = coarseNoise * 0.5 + medNoise * 0.35 + fineNoise * 0.15;
    dissolveMask = clamp(dissolveMask, 0.0, 1.0);

    // ============================================================
    // GLOW FALLOFF — multi-layered exponential decay
    // ============================================================

    // Bass expands the near-glow reach; mid expands the far halo
    float nearDecay  = 32.0 * range + bass * 28.0;
    float farDecay   = 90.0 * range + mid * 22.0;
    float ultraFar   = 160.0 * range + bass * 40.0;

    float nearGlow   = exp(-outside / max(nearDecay,  1.0));
    float farGlow    = exp(-outside / max(farDecay,   1.0));
    float ultraGlow  = exp(-outside / max(ultraFar,   1.0));

    // ============================================================
    // DISSOLVE EDGE — noise modulates the glow boundary
    // ============================================================

    // Near the edge, dissolveMask carves holes in the glow.
    // The transition zone is controlled by a smoothstep width.
    float dissolveWidth = 18.0 + bass * 24.0 + mid * 14.0;
    float edgeTransition = smoothstep(0.0, dissolveWidth, outside);

    // Dissolve pattern fades in as you leave the edge, then
    // smooths out further away (so the outer glow stays soft)
    float dissolveInfluence = smoothstep(0.0, dissolveWidth * 1.5, outside);
    dissolveInfluence *= smoothstep(dissolveWidth * 4.0, dissolveWidth * 2.0, outside);

    // Apply dissolve to carve noisy holes near the edge
    float dissolveCarve = mix(1.0, dissolveMask, dissolveInfluence);

    // ============================================================
    // COLOR — drifting hues with treble shimmer
    // ============================================================

    float hueBase = u.shaderParameters.w + u.hueShift * 0.1;

    // Slow hue drift based on position and time
    float hueDrift = sin(uv.x * 3.14159 * 0.8 + time * speed * 0.2) * 0.04;
    float hueDriftY = cos(uv.y * 3.14159 * 0.6 + time * speed * 0.15) * 0.03;

    // Treble adds subtle hue shimmer — more in the near glow
    float hueShimmer = treble * 0.05 * (noise(uv * 5.0 + time * 0.5 + 99.0) - 0.5);

    // Three color layers for depth
    float hueNear  = hueBase + hueDrift + hueShimmer;
    float hueFar   = hueBase + hueDriftY + 0.07;
    float hueUltra = hueBase + 0.13 + treble * 0.03;

    float3 nearColor  = islandHSV(float3(hueNear,  0.55, 1.0));
    float3 farColor   = islandHSV(float3(hueFar,   0.42, 0.78));
    float3 ultraColor = islandHSV(float3(hueUltra, 0.35, 0.55));

    // ============================================================
    // COMPOSITE — blend layers with dissolve carving
    // ============================================================

    // Weighted color blend
    float3 color = nearColor * nearGlow * 0.5
                 + farColor  * farGlow  * 0.35
                 + ultraColor * ultraGlow * 0.15;
    color *= dissolveCarve;

    // ============================================================
    // ALPHA — dissolve carves holes, beat adds pulse
    // ============================================================

    float alpha = (nearGlow * 0.32
                 + farGlow  * 0.22
                 + ultraGlow * 0.12)
                 * dissolveCarve;

    // Beat creates gentle brightness breathing
    float beatBreath = 0.85 + 0.15 * beat;
    alpha *= beatBreath;

    // ============================================================
    // VIGNETTE / EDGE FEATHER — fade at screen edges
    // ============================================================

    float2 fade = min(uv, 1.0 - uv);
    float screenFeather = smoothstep(0.0, 0.14, fade.x)
                        * smoothstep(0.0, 0.18, fade.y);
    alpha *= screenFeather;

    // Only show when outside the island
    float outsideMask = smoothstep(0.0, 14.0, outside);
    alpha *= outsideMask;

    // Scale by user intensity and clamp to soft range
    alpha *= u.intensity;
    alpha = clamp(alpha, 0.0, 0.48);

    return float4(color, alpha);
}
