// =============================================================================
// Mobile Water Shader with Dissolve/Fade & Glowing Foam Edge — Unity URP
// Generated following the water-fluid-shaders (adevra) skill guidelines.
// =============================================================================
// MOBILE CONSTRAINTS (per skill rules):
//   - ≤ 4 texture samples (we use 1: normal map)
//   - No tessellation; vertex displacement only
//   - Half precision for water calcs (except world pos + UVs)
//   - 2-3 Gerstner wave octaves max
//   - Depth texture for shoreline detection
// =============================================================================

Shader "Mobile/Water_DissolveFoam"
{
    Properties
    {
        // --- Depth-based coloring ---
        _ShallowColor ("Shallow Color", Color) = (0.3, 0.8, 0.9, 0.6)
        _DeepColor    ("Deep Color",    Color) = (0.1, 0.2, 0.5, 0.9)
        _DepthMaxDist ("Depth Max Distance", Float) = 3.0

        // --- Animated normal map (single sample per skill rule #4) ---
        _NormalMap   ("Normal Map (Tiled)", 2D) = "bump" {}
        _NormalScale ("Normal Scale", Range(0, 2)) = 0.5
        _WaveSpeed   ("Wave / Scroll Speed", Float) = 0.05

        // --- Dissolve / fade effect ---
        _DissolveProgress ("Dissolve Progress [0=full, 1=gone]", Range(0, 1)) = 0.0
        _DissolveSmooth   ("Dissolve Smoothness", Range(0.01, 0.5)) = 0.1
        _DissolveNoise    ("Dissolve Noise Scale", Range(0.5, 5.0)) = 1.5

        // --- Foam edge glow ---
        _FoamColorInner   ("Foam Inner Color (White)",  Color) = (1, 1, 1, 1)
        _FoamColorOuter   ("Foam Outer Glow (Orange)", Color) = (1, 0.5, 0.1, 1)
        _FoamGlowWidth    ("Foam Glow Width", Range(0.01, 1.0)) = 0.2
        _FoamGlowIntensity("Foam Glow Intensity", Range(0, 3)) = 1.5

        // --- Shoreline depth foam ---
        _ShoreFoamColor   ("Shore Foam Color", Color) = (1, 1, 1, 1)
        _ShoreFoamDist    ("Shore Foam Distance", Float) = 0.4
        _ShoreFoamCutoff  ("Shore Foam Cutoff", Float) = 0.5

        // --- Fresnel ---
        _FresnelPower     ("Fresnel Power", Range(1, 6)) = 3.0
    }

    SubShader
    {
        Tags {
            "RenderType"        = "Transparent"
            "Queue"            = "Transparent+1"   // Render after main water
            "RenderPipeline"   = "UniversalPipeline"
            "IgnoreProjector"  = "True"
        }

        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            Cull Back

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            // URP core includes
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DeclareDepthTexture.hlsl"

            // -----------------------------------------------------------------
            // Material properties (half precision per skill rule #6)
            // -----------------------------------------------------------------
            CBUFFER_START(UnityPerMaterial)
                half4 _ShallowColor;
                half4 _DeepColor;
                half  _DepthMaxDist;

                float4 _NormalMap_ST;
                half   _NormalScale;
                half   _WaveSpeed;

                half   _DissolveProgress;
                half   _DissolveSmooth;
                half   _DissolveNoise;

                half4  _FoamColorInner;
                half4  _FoamColorOuter;
                half   _FoamGlowWidth;
                half   _FoamGlowIntensity;

                half4  _ShoreFoamColor;
                half   _ShoreFoamDist;
                half   _ShoreFoamCutoff;

                half   _FresnelPower;
            CBUFFER_END

            TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);

            // -----------------------------------------------------------------
            // Interpolation structs
            // -----------------------------------------------------------------
            struct Attributes
            {
                float4 positionOS  : POSITION;
                float3 normalOS    : NORMAL;
                float2 uv          : TEXCOORD0;
                float4 color       : COLOR;         // Optional vertex color depth hint
            };

            struct Varyings
            {
                float4 positionCS   : SV_POSITION;
                float2 uv           : TEXCOORD0;
                float4 screenPos    : TEXCOORD1;
                float3 positionWS   : TEXCOORD2;
                half3  normalWS     : TEXCOORD3;
                half3  worldPosWS   : TEXCOORD4;     // Pre-wave world pos for dissolve noise
            };

            // -----------------------------------------------------------------
            // Gerstner Wave (skill rule #5: vertex shader only, 2-3 octaves)
            // Returns displacement + contributes to tangent-space normal
            // -----------------------------------------------------------------
            half3 GerstnerWave(float3 worldPos, half2 direction, half steepness,
                               float wavelength, half speed, out half3 tangent, out half3 binormal)
            {
                half k = 6.28318h / wavelength;          // 2*PI / wavelength
                half c = 3.13h;                           // Phase speed (sqrt(9.8/k) simplified)
                half2 d = normalize(direction);
                half f = k * (dot(d, worldPos.xz) - c * speed * _Time.y);
                half a = steepness / k;                   // Amplitude

                tangent  = half3(1 - d.x * d.x * a * k * sin(f),
                                 d.x * a * k * cos(f),
                                 -d.x * d.y * a * k * sin(f));
                binormal = half3(-d.x * d.y * a * k * sin(f),
                                 d.y * a * k * cos(f),
                                 1 - d.y * d.y * a * k * sin(f));

                return half3(
                    d.x * a * cos(f),
                    a * sin(f),
                    d.y * a * cos(f)
                );
            }

            // -----------------------------------------------------------------
            // Simple hash noise for dissolve edges (no texture cost!)
            // -----------------------------------------------------------------
            half DissolveNoise(float2 uv)
            {
                // Cheap procedural noise — avoids extra texture samples
                half2 s = uv * _DissolveNoise;
                half n1 = frac(sin(dot(floor(s * 2.0), half2(12.9898, 78.233))) * 43758.5453);
                half n2 = frac(sin(dot(floor(s * 2.0 + half2(1, 0)), half2(12.9898, 78.233))) * 43758.5453);
                half n3 = frac(sin(dot(floor(s * 2.0 + half2(0, 1)), half2(12.9898, 78.233))) * 43758.5453);
                half n4 = frac(sin(dot(floor(s * 2.0 + half2(1, 1)), half2(12.9898, 78.233))) * 43758.5453);
                return (n1 + n2 + n3 + n4) * 0.25;
            }

            // -----------------------------------------------------------------
            // Vertex Shader — Gerstner waves + normal computation
            // -----------------------------------------------------------------
            Varyings vert(Attributes v)
            {
                Varyings o;
                float3 posOS = v.positionOS.xyz;

                // Transform base position to world space
                float3 worldPos = TransformObjectToWorld(posOS);

                // --- Gerstner Waves: 2 octaves for mobile (skill rule #5) ---
                half3 tan1, bin1, tan2, bin2;
                half3 wave1 = GerstnerWave(worldPos, half2(1.0, 0.4), 0.20, 8.0, 1.0, tan1, bin1);
                half3 wave2 = GerstnerWave(worldPos, half2(0.3, 1.0), 0.12, 4.0, 1.3, tan2, bin2);

                worldPos += wave1 + wave2;

                // Compute wave normal from tangents (cross product)
                half3 waveNormal = normalize(cross(tan1 + tan2, bin1 + bin2));

                // --- Position outputs ---
                VertexPositionInputs posInputs = GetVertexPositionInputs(worldPos);
                o.positionCS   = posInputs.positionCS;
                o.positionWS   = posInputs.positionWS;
                o.screenPos    = ComputeScreenPos(o.positionCS);
                o.uv           = TRANSFORM_TEX(v.uv, _NormalMap);
                o.normalWS     = waveNormal;
                o.worldPosWS   = worldPos;

                return o;
            }

            // -----------------------------------------------------------------
            // Fragment Shader
            // -----------------------------------------------------------------
            half4 frag(Varyings i) : SV_Target
            {
                // ===========================================================
                // 1. DEPTH-BASED COLORING (shallow → deep)
                //    Skill rule #3: depth texture must be enabled in URP asset
                // ===========================================================
                float2 screenUV = i.screenPos.xy / i.screenPos.w;

                // Clamp screenUV to prevent edge artifacts
                screenUV = saturate(screenUV);

                float rawDepth    = SampleSceneDepth(screenUV);
                float sceneDepth  = LinearEyeDepth(rawDepth, _ZBufferParams);
                float surfaceDepth = i.screenPos.w;

                half depthDiff = saturate((sceneDepth - surfaceDepth) / _DepthMaxDist);

                // Lerp shallow (bright teal) → deep (dark blue)
                half4 waterColor = lerp(_ShallowColor, _DeepColor, depthDiff);

                // ===========================================================
                // 2. ANIMATED NORMAL MAP (single sample — skill rule #4)
                // ===========================================================
                float2 scrollUV = i.uv + _Time.y * _WaveSpeed;
                half3 normalTS = UnpackNormalScale(
                    SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, scrollUV),
                    _NormalScale
                );

                // Blend wave normal with texture normal
                half3 normalWS = normalize(i.normalWS * 0.6 + normalTS * 0.4);

                // ===========================================================
                // 3. FRESNEL (angle-based alpha)
                // ===========================================================
                half3 viewDir = normalize(_WorldSpaceCameraPos - i.positionWS);
                half NdV = saturate(dot(normalWS, viewDir));
                half fresnel = pow(1.0h - NdV, _FresnelPower);

                // ===========================================================
                // 4. SHORELINE FOAM (depth-based — skill depth foam section)
                // ===========================================================
                half shoreFoamDepth = saturate((sceneDepth - surfaceDepth) / _ShoreFoamDist);
                half shoreFoam = step(shoreFoamDepth, _ShoreFoamCutoff);
                waterColor.rgb = lerp(waterColor.rgb, _ShoreFoamColor.rgb, shoreFoam * _ShoreFoamColor.a);

                // ===========================================================
                // 5. DISSOLVE / FADE EFFECT with procedural noise
                //    Noise-based edge detection for organic dissolve
                // ===========================================================
                half noise = DissolveNoise(i.uv + _Time.y * 0.02);
                half dissolveEdge = smoothstep(
                    _DissolveProgress - _DissolveSmooth,
                    _DissolveProgress + _DissolveSmooth,
                    noise
                );

                // ===========================================================
                // 6. FOAM EDGE GLOW (white inner → orange outer)
                //    Based on dissolve edge proximity
                // ===========================================================
                half glowDist = abs(dissolveEdge - 0.5h) * 2.0h;  // 0 at edge center, 1 at full
                half glow     = smoothstep(1.0h, 0.0h, glowDist);
                glow = pow(glow, 1.0h / _FoamGlowWidth);            // Sharpen the glow falloff

                // Blend inner (white) → outer (orange) based on distance from edge
                half blend = smoothstep(0.0h, _FoamGlowWidth * 0.5h, glowDist);
                half4 foamGlow = lerp(_FoamColorInner, _FoamColorOuter, blend);
                foamGlow.rgb *= _FoamGlowIntensity;

                // Only apply glow near the dissolve edge
                half edgeMask = saturate(glow * 2.0h);
                waterColor.rgb = lerp(waterColor.rgb, foamGlow.rgb, edgeMask * foamGlow.a);

                // ===========================================================
                // 7. SIMPLE LIGHTING (main light only for mobile)
                // ===========================================================
                Light mainLight = GetMainLight();
                half NdotL = saturate(dot(normalWS, mainLight.direction));
                half diffuse = NdotL * 0.3h;                       // Soft diffuse for underwater feel
                waterColor.rgb += diffuse * waterColor.rgb;

                // Add fresnel to brightness (screen-edge shimmer)
                waterColor.rgb += fresnel * half3(0.3, 0.4, 0.5) * 0.3h;

                // ===========================================================
                // 8. ALPHA COMPOSITION
                // ===========================================================
                half finalAlpha = lerp(0.6h, 0.95h, fresnel);

                // Apply dissolve: clip fragments past the dissolve front
                // Use smooth alpha near edge for soft dissolve
                if (dissolveEdge > 0.95h)
                    discard;

                // Soft fade near dissolve edge
                finalAlpha *= 1.0h - saturate(dissolveEdge - 0.5h) * 0.5h;
                finalAlpha = max(finalAlpha, waterColor.a * (1.0h - dissolveEdge));

                return half4(waterColor.rgb, finalAlpha * (1.0h - dissolveEdge));
            }
            ENDHLSL
        }
    }

    Fallback "Universal Render Pipeline/Unlit"
}
