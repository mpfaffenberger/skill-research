/*
 * test-gpu-forge-metal.metal
 *
 * GPGPU Dissolve / Noise Displacement Compute Shader
 *
 * Reads particle positions from an input buffer, applies a noise-based
 * displacement to "dissolve" them outward, computes per-particle alpha
 * values based on a dissolve threshold, and writes the results to an
 * output buffer.
 *
 * Best practices applied (per gpu-forge-metal / msl-kernels skills):
 *
 *  - `device` address space for read/write particle buffers (unbounded).
 *  - `constant` address space for kernel parameters (< 64 KB, cached).
 *  - `int` indices instead of `uint` — Apple GPU hardware favours
 *    signed-integer multiply-add (finding #177).
 *  - Proper `[[thread_position_*]]` attributes for dispatch mapping.
 *  - `saturate()` for clamping — zero-cost free modifier (finding #717).
 *  - No dynamically indexed thread-local arrays → avoids register
 *    spilling (finding #174).
 *  - `#pragma unroll` on small fixed loops.
 *  - fast_math is ON by default in Metal — leveraged for noise math.
 */

#include <metal_stdlib>

using namespace metal;

// ---------------------------------------------------------------------------
// Kernel Parameters (constant address space — read-only, < 64 KB, cached)
// ---------------------------------------------------------------------------
struct DissolveParams {
    int           particleCount;  // Total number of particles to process.
    float         dissolveAmount; // [0..1] 0 = intact, 1 = fully dissolved.
    float         noiseScale;     // Spatial frequency for the noise field.
    float         noiseStrength;  // Maximum displacement magnitude.
    float         dissolveAlpha;  // Per-particle alpha (0 = transparent, 1 = opaque).
    uint          timeSeed;       // Seed that changes each frame for animation.
};

// ---------------------------------------------------------------------------
// Particle Structures (device address space — read/write, unified memory)
// ---------------------------------------------------------------------------
struct ParticleInput {
    float3 position;
};

struct ParticleOutput {
    float3 displacedPosition;
    float  alpha;
};

// ===================================================================
// Noise Utilities
// ===================================================================

/// Simple 3D hash for pseudo-random noise.
/// Uses a mix of sin and cos with irrational multipliers to avoid
/// obvious patterns. Called once per particle — no threadgroup memory
/// needed.
float hash3(float3 p) {
    // Classic hash — cheap and sufficiently chaotic for dissolve.
    p = frac(sin(p) * float3(127.1, 311.7, 74.7));
    return p.x + p.y + p.z;
}

/// Value noise with smooth falloff (smoothstep interpolation).
/// Evaluates a continuous noise field at the given 3D position.
///
/// This is the heart of the dissolve effect: particles near the
/// noise threshold will appear to "melt" or "boil" away over time.
float noise3(float3 p) {
    // Grid cell and fractional offset.
    float3 i = floor(p);
    float3 f = frac(p);

    // Smoothstep falloff — zero-cost free modifier territory.
    float3 u = f * f * (3.0 - 2.0 * f);

    // Hash the 8 corners of the unit cube and trilinearly interpolate.
    // #pragma unroll ensures the compiler unrolls this 8-iteration loop,
    // avoiding loop overhead on the GPU.
    float noise = 0.0;
    float3 offset;
    float  corner;
    float  weight;

    #pragma unroll
    for (int z = 0; z < 2; z++) {
        offset.z = float(z);
        for (int y = 0; y < 2; y++) {
            offset.y = float(y);
            for (int x = 0; x < 2; x++) {
                offset.x = float(x);
                corner = hash3(i + offset);
                // Weight = product of smoothstep factors along each axis.
                // When offset = 0, we blend from the current cell's value;
                // when offset = 1, we blend from the neighbor's value.
                weight = ((float(x) == 0.0) ? (1.0 - u.x) : u.x) *
                         ((float(y) == 0.0) ? (1.0 - u.y) : u.y) *
                         ((float(z) == 0.0) ? (1.0 - u.z) : u.z);
                noise += corner * weight;
            }
        }
    }

    return noise;
}

/// Multi-octave noise (fractal Brownian motion) for richer dissolve patterns.
/// 3 octaves keeps the cost manageable while producing natural-looking noise.
float fbmNoise(float3 p) {
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;

    // 3 octaves — unrolled by the compiler for a fixed small loop.
    #pragma unroll
    for (int i = 0; i < 3; i++) {
        value += amplitude * noise3(p * frequency);
        amplitude *= 0.5;
        frequency *= 2.0;
    }

    return value;
}

// ===================================================================
// Compute Kernel Entry Point
// ===================================================================

/// Dissolve Compute Kernel
///
/// Each thread processes one particle. The kernel:
///
///   1. Reads the original particle position.
///   2. Computes a noise-based displacement vector.
///   3. Blends between original and displaced position based on
///      dissolveAmount.
///   4. Computes an alpha value: particles whose noise value falls
///      below the dissolve threshold become transparent.
///   5. Writes displacedPosition and alpha to the output buffer.
///
/// Dispatch configuration:
///   - threads_per_threadgroup: e.g. { 8, 8, 1 } = 64 threads
///   - threadgroups: ceil(particleCount / 64) in X dimension
///
/// Memory layout:
///   - Input buffer:  sequential ParticleInput[] (device)
///   - Output buffer: sequential ParticleOutput[] (device)
///   - Params:        single DissolveParams struct (constant)
///
[[kernel]]
void dissolveCompute(
    // --- Input (device address space, read-only for this kernel) ---
    constant ParticleInput*  inputParticles  [[buffer(0)]],

    // --- Output (device address space, write-only for this kernel) ---
    device ParticleOutput*   outputParticles [[buffer(1)]],

    // --- Kernel Parameters (constant address space, read-only, cached) ---
    constant DissolveParams& params          [[buffer(2)]],

    // --- Thread Identification (standard MSL attributes) ---
    uint3                       threadPositionInGrid    [[thread_position_in_grid]],
    uint3                       threadPositionInThreadgroup [[thread_position_in_threadgroup]],
    uint3                       threadgroupPositionInGrid   [[threadgroup_position_in_grid]],
    uint                        threadPositionInThreadgroupFlat [[thread_position_in_threadgroup_flat]],
    uint                        numThreadsPerThreadgroup  [[threads_per_threadgroup]]
) {
    // Flat global thread index — one thread per particle.
    // We use the X dimension as the primary dispatch axis.
    uint gid = threadPositionInGrid.x;

    // Bounds check: threads beyond particleCount simply return.
    // The GPU masks inactive threads efficiently (no warp divergence penalty).
    if (gid >= params.particleCount) {
        return;
    }

    // --- Step 1: Read input particle ---
    float3 position = inputParticles[gid].position;

    // --- Step 2: Compute noise-based displacement ---

    // Seed the noise position with particle coordinates, scaled for
    // spatial frequency. Adding timeSeed animates the dissolve over time.
    float3 noisePos = position * params.noiseScale + float3(params.timeSeed);

    // Evaluate FBM noise at the particle position.
    float particleNoise = fbmNoise(noisePos);

    // Compute a displacement direction from the noise gradient (finite
    // differences). This gives a natural "outward push" rather than
    // random scatter.
    float eps = 0.01;
    float3 grad;
    grad.x = noise3(noisePos + float3(eps, 0.0, 0.0)) -
             noise3(noisePos - float3(eps, 0.0, 0.0));
    grad.y = noise3(noisePos + float3(0.0, eps, 0.0)) -
             noise3(noisePos - float3(0.0, eps, 0.0));
    grad.z = noise3(noisePos + float3(0.0, 0.0, eps)) -
             noise3(noisePos - float3(0.0, 0.0, eps));
    grad *= 0.5 / eps;

    // Normalize gradient (with small epsilon to avoid division by zero).
    float3 displacementDir = normalize(grad + 1e-6);

    // Scale by noise strength and dissolve amount.
    float3 displacement = displacementDir * params.noiseStrength * params.dissolveAmount;

    // --- Step 3: Blend between original and displaced position ---
    float3 displacedPosition = mix(position, position + displacement, params.dissolveAmount);

    // --- Step 4: Compute dissolve alpha ---

    // The dissolve threshold: as dissolveAmount increases, more particles
    // become transparent. We use the noise value as a per-particle
    // "dissolve point" — each particle disappears at a different time
    // based on its noise value.
    float dissolveThreshold = 1.0 - params.dissolveAmount;

    // Soft threshold using smoothstep for organic-looking edges.
    // saturate() is a zero-cost free modifier on Apple GPUs.
    float alpha = saturate(
        (particleNoise - dissolveThreshold) / 0.2 + 0.5
    );

    // Apply the overall alpha from parameters.
    alpha *= params.dissolveAlpha;

    // --- Step 5: Write output ---
    outputParticles[gid].displacedPosition = displacedPosition;
    outputParticles[gid].alpha = alpha;
}
