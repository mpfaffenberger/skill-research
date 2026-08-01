// ============================================================
// DISSOLVE + GLOW SHADER
// Organic dissolve effect with luminous edge glow
// 
// Uses multi-octave simplex noise for organic dissolve masks
// and neighboring brightness sampling for the glow effect.
// ============================================================

// 1. UNIFORMS (declare + configure in TD parameter pages)
uniform float uDissolveAmount;    // 0.0 = intact, 1.0 = fully dissolved
uniform float uEdgeSoftness;      // Sharpness of the dissolve edge (0.05-0.3)
uniform float uGlowIntensity;     // Strength of the edge glow (0.0-5.0)
uniform float uGlowWidth;         // Width of the glow band (0.5-10.0)
uniform vec3  uGlowColor;         // Color of the glow
uniform float uTime;              // Animation time for animated dissolve

// 2. CONSTANTS
const float PI = 3.14159265359;

// 3. HELPER FUNCTIONS

// Fractal noise: layers 3 octaves of simplex for organic detail
float fractalNoise(vec2 uv) {
    float value = 0.0;
    
    // Octave 1: base pattern (50% weight)
    value += TDSimplexNoise(uv) * 0.5;
    
    // Octave 2: mid detail (25% weight, 2x frequency)
    value += TDSimplexNoise(uv * 2.0) * 0.25;
    
    // Octave 3: fine detail (12.5% weight, 4x frequency)
    value += TDSimplexNoise(uv * 4.0) * 0.125;
    
    return value;
}

// 4. OUTPUT DECLARATION (must be global, before main)
out vec4 fragColor;

// 5. MAIN FUNCTION
void main() {
    // --- Sample input texture ---
    vec4 inputColor = texture(sTD2DInputs[0], vUV.st);
    
    // --- Build the dissolve mask ---
    // Scale UV for noise domain; larger = bigger dissolve features
    vec2 noiseUV = vUV.st * 3.0;
    
    // Animate noise slowly over time for a creeping dissolve
    float noiseValue = fractalNoise(noiseUV + uTime * 0.1);
    
    // --- Calculate brightness for glow ---
    // Sample neighboring pixels to find nearby dissolved edges
    vec2 texelSize = 1.0 / vec2(textureSize(sTD2DInputs[0], 0));
    float glowScale = uGlowWidth;
    vec2 glowOffset = texelSize * glowScale;
    
    // Average brightness of the input (perceptual weights)
    float centerBright = dot(inputColor.rgb, vec3(0.299, 0.587, 0.114));
    
    // Sample 8 neighbors for edge glow calculation
    float neighborBright = 0.0;
    neighborBright += dot(texture(sTD2DInputs[0], vUV.st + vec2(-1, -1) * glowOffset).rgb, vec3(0.299, 0.587, 0.114));
    neighborBright += dot(texture(sTD2DInputs[0], vUV.st + vec2( 0, -1) * glowOffset).rgb, vec3(0.299, 0.587, 0.114));
    neighborBright += dot(texture(sTD2DInputs[0], vUV.st + vec2( 1, -1) * glowOffset).rgb, vec3(0.299, 0.587, 0.114));
    neighborBright += dot(texture(sTD2DInputs[0], vUV.st + vec2(-1,  0) * glowOffset).rgb, vec3(0.299, 0.587, 0.114));
    neighborBright += dot(texture(sTD2DInputs[0], vUV.st + vec2( 1,  0) * glowOffset).rgb, vec3(0.299, 0.587, 0.114));
    neighborBright += dot(texture(sTD2DInputs[0], vUV.st + vec2(-1,  1) * glowOffset).rgb, vec3(0.299, 0.587, 0.114));
    neighborBright += dot(texture(sTD2DInputs[0], vUV.st + vec2( 0,  1) * glowOffset).rgb, vec3(0.299, 0.587, 0.114));
    neighborBright += dot(texture(sTD2DInputs[0], vUV.st + vec2( 1,  1) * glowOffset).rgb, vec3(0.299, 0.587, 0.114));
    neighborBright /= 8.0;
    
    // Edge detection: difference between center and neighbors
    float edgeGlow = abs(centerBright - neighborBright);
    
    // --- Dissolve threshold ---
    // smoothstep creates a soft transition between intact and dissolved
    // noiseValue < uDissolveAmount => still visible
    // noiseValue > uDissolveAmount => dissolved (transparent)
    float dissolveMask = smoothstep(uDissolveAmount - uEdgeSoftness, 
                                     uDissolveAmount + uEdgeSoftness, 
                                     noiseValue);
    
    // --- The glow band ---
    // Concentrated right at the dissolve edge (where mask transitions)
    float edgeBand = smoothstep(uDissolveAmount - uEdgeSoftness * 2.0, 
                                 uDissolveAmount, 
                                 noiseValue) * 
                     (1.0 - smoothstep(uDissolveAmount, 
                                        uDissolveAmount + uEdgeSoftness * 2.0, 
                                        noiseValue));
    
    // --- Compose the final color ---
    // Glow color, intensified at the edge and by input brightness
    vec3 glow = uGlowColor * edgeBand * edgeGlow * uGlowIntensity;
    glow += uGlowColor * edgeBand * uGlowIntensity * 0.5; // Base glow even on dark areas
    
    // Blend: input color + glow, then mask by dissolve
    vec3 resultColor = inputColor.rgb + glow;
    
    // Alpha: dissolved areas become transparent
    float alpha = 1.0 - dissolveMask;
    
    // If second input exists, use it as the background behind the dissolve
    // (optional - commented out; requires 2 inputs connected)
    // vec4 bg = texture(sTD2DInputs[1], vUV.st);
    // resultColor = mix(bg.rgb, resultColor, alpha);
    // alpha = max(bg.a, alpha);
    
    fragColor = TDOutputSwizzle(vec4(resultColor, alpha));
}

/*
 ============================================================
 TOUCHDESIGNER SETUP INSTRUCTIONS
 ============================================================

 CREATE: 1x GLSL TOP, connect image/video to input 0

 --- Vectors 1 (Parameter Page) ---
 Parameter: uDissolveAmount
   Name:  uDissolveAmount
   Type:  float
   Value: 0.0          (animate 0->1 for dissolve-out)

 --- Vectors 2 (Parameter Page) ---
 Parameter: uEdgeSoftness
   Name:  uEdgeSoftness
   Type:  float
   Value: 0.12         (lower = sharper edge)

 --- Vectors 3 (Parameter Page) ---
 Parameter: uGlowIntensity
   Name:  uGlowIntensity
   Type:  float
   Value: 2.5          (higher = brighter glow)

 --- Vectors 4 (Parameter Page) ---
 Parameter: uGlowWidth
   Name:  uGlowWidth
   Type:  float
   Value: 3.0          (how many pixels the glow spans)

 --- Vectors 5 (Parameter Page) ---
 Parameter: uTime
   Name:  uTime
   Type:  float
   Value: absTime.seconds

 --- Colors 1 (Parameter Page) ---
 Parameter: uGlowColor
   Name:  uGlowColor
   Type:  vec3
   Value: 1.0, 0.6, 0.1   (warm orange-gold glow)

 TIP: Click "Load Uniform Names" after pasting the shader
      to auto-populate uniform parameters.
 */

/*
 ============================================================
 HOW THE DISSOLVE + GLOW WORKS
 ============================================================

 DISSOLVE:
   - Multi-octave simplex noise creates an organic, irregular mask
     across the screen. Three octaves (1x, 2x, 4x frequency) blend
     together for natural-looking detail at multiple scales.
   - uDissolveAmount (0-1) acts as a threshold: pixels where the
     noise value is BELOW the threshold stay visible; above it, they
     become transparent. Increasing it "eats away" the image.
   - uEdgeSoftness controls the smoothstep range, determining how
     sharp or feathered the dissolve edge is.
   - uTime slowly offsets the noise domain so the pattern creeps
     subtly over time, giving a living, animated feel.

 GLOW:
   - A second pass of smoothstep creates a narrow "edge band"
     that is 1.0 only where the noise is right at the dissolve
     threshold—the boundary between visible and dissolved pixels.
   - We also sample 8 neighboring pixels of the input image to
     compute edgeGlow (brightness contrast). This makes the glow
     stronger where the underlying image has edges (e.g., object
     boundaries against dark backgrounds), and softer in flat areas.
   - The final glow color (uGlowColor) is scaled by both the edge
     band position and the edge contrast, then added to the original
     pixel color before the dissolve alpha mask is applied.

 RESULT:
   - At uDissolveAmount=0: full image, no effect.
   - As you increase it: organic patches begin to dissolve, with
     a luminous colored rim tracing the boundary.
   - At uDissolveAmount=1: everything dissolved (transparent).
   - Animate uDissolveAmount from 0 to 1 for a dramatic transition.
 */
