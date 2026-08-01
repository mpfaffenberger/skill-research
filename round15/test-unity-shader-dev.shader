// =============================================================================
// Dissolve Shader with Glowing Edge — Unity URP
// =============================================================================
// Delivery path : Material / Surface (transparent)
// Template basis: assets/templates/urp-transparent.shader
// Governing recipe: reference/recipes/mesh-surface-effect.md
// Noise include   : assets/includes/Noise.hlsl (inlined for portability)
//
// Effect description:
//   - Surface dissolves over time driven by _DissolveProgress (0 → 1).
//   - Organic pattern via procedural FBM noise.
//   - Glowing edge along the dissolve boundary: white → yellow → orange → red.
//   - Driven from a C# script by setting material.SetFloat("_DissolveProgress", t).
// =============================================================================
Shader "Custom/URP/DissolveGlow"
{
    Properties
    {
        // -- Surface appearance --
        _BaseColor("Base Color", Color) = (0.6, 0.6, 0.6, 1)
        _BaseMap("Base Map", 2D) = "white" {}

        // -- Dissolve control --
        _DissolveProgress("Dissolve Progress", Range(0.0, 1.0)) = 0.0
        _NoiseScale("Noise Scale", Range(1.0, 10.0)) = 3.0
        _NoiseOctaves("Noise Octaves", Range(1, 8)) = 5

        // -- Glow edge --
        _GlowWidth("Glow Width", Range(0.01, 0.5)) = 0.12
        _GlowColor1("Glow Inner (White)", Color) = (1, 1, 1, 1)
        _GlowColor2("Glow Mid (Orange)", Color) = (1, 0.45, 0.05, 1)
        _GlowColor3("Glow Outer (Red)", Color) = (0.8, 0.05, 0.02, 1)
        _GlowIntensity("Glow Intensity", Range(0.0, 5.0)) = 2.0

        // -- Dissolved surface tint (visible beneath the hole) --
        _DissolvedColor("Dissolved Color", Color) = (0.15, 0.05, 0.02, 1)
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Transparent"
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Transparent"
            "IgnoreProjector" = "True"
        }

        // ---- Forward Dissolve Pass ----
        Pass
        {
            Name "ForwardDissolve"
            Tags { "LightMode" = "UniversalForward" }

            // Alpha blending: dissolve is inherently transparent at the edge.
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            Cull Back

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment Frag
            #pragma target 3.5

            #pragma multi_compile_instancing

            // URP Core
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            // =================================================================
            // CBUFFER — mirrors Properties exactly (skill rule)
            // =================================================================
            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor;
                float4 _BaseMap_ST;

                float _DissolveProgress;
                float _NoiseScale;
                int   _NoiseOctaves;

                float _GlowWidth;
                float4 _GlowColor1;
                float4 _GlowColor2;
                float4 _GlowColor3;
                float _GlowIntensity;

                float4 _DissolvedColor;
            CBUFFER_END

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);

            // =================================================================
            // Noise implementation (from assets/includes/Noise.hlsl)
            // Inlined for single-file portability.
            // =================================================================
            float hash21(float2 p)
            {
                p = frac(p * float2(234.34, 435.345));
                p += dot(p, p + 34.23);
                return frac(p.x * p.y);
            }

            float valueNoise(float2 p)
            {
                float2 i = floor(p);
                float2 f = frac(p);
                float2 u = f * f * (3.0 - 2.0 * f);   // Hermite smoothstep

                float a = hash21(i);
                float b = hash21(i + float2(1.0, 0.0));
                float c = hash21(i + float2(0.0, 1.0));
                float d = hash21(i + float2(1.0, 1.0));

                return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
            }

            // FBM — manually unrolled for performance (shader has no dynamic
            // loop guarantee on all platforms). Uses inter-octave rotation
            // to break axis-aligned artifacts per skill guidance.
            float fbm(float2 p, int octaves)
            {
                float value = 0.0;
                float amplitude = 0.5;
                float frequency = 1.0;
                float2 rot = float2(0.8, 0.6);   // rotation matrix first column

                for (int i = 0; i < octaves; i++)
                {
                    value += amplitude * valueNoise(p * frequency);

                    // Rotation + scale (lacunarity ~2.0)
                    p = float2(
                        p.x * rot.x - p.y * rot.y,
                        p.x * rot.y + p.y * rot.x
                    ) * 2.0;
                    amplitude *= 0.5;
                }
                return value;
            }

            // =================================================================
            // Structs
            // =================================================================
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 positionWS : TEXCOORD1;
                float3 normalWS : TEXCOORD2;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            // =================================================================
            // Vertex
            // =================================================================
            Varyings Vert(Attributes input)
            {
                Varyings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);

                VertexPositionInputs posInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normalOS, float4(0,0,1,0));

                output.positionCS = posInputs.positionCS;
                output.positionWS = posInputs.positionWS;
                output.normalWS = normalInputs.normalWS;
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap);

                return output;
            }

            // =================================================================
            // Fragment
            // =================================================================
            half4 Frag(Varyings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);

                // --- Sample base texture ---
                half4 texSample = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv);
                half3 albedo = texSample.rgb * _BaseColor.rgb;

                // --- Organic dissolve pattern via FBM noise ---
                float noiseVal = fbm(input.uv * _NoiseScale, _NoiseOctaves);
                float dissolveThreshold = _DissolveProgress;

                // Distance from the dissolve boundary [0,1] where 0 = boundary
                float dissolveDist = noiseVal - dissolveThreshold;

                // --- Glow edge computation ---
                // The glow is visible in a band around the dissolve boundary.
                float glowFactor = saturate(_GlowWidth - abs(dissolveDist)) / _GlowWidth;
                // glowFactor: 1 at boundary, 0 outside the glow band.

                // Blend glow colors across the band:
                // Inner (boundary): white  →  Mid: orange  →  Outer edge: red
                float glowBlend = saturate(_GlowWidth - dissolveDist) / (2.0 * _GlowWidth);
                half3 glowColor;

                if (glowBlend < 0.5)
                    glowColor = lerp(_GlowColor1.rgb, _GlowColor2.rgb, glowBlend * 2.0);
                else
                    glowColor = lerp(_GlowColor2.rgb, _GlowColor3.rgb, (glowBlend - 0.5) * 2.0);

                // --- Determine visibility ---
                // Pixel is fully dissolved if noiseVal < threshold (below threshold = gone)
                float alpha = 1.0;

                if (dissolveDist < 0.0)
                {
                    // Below the threshold: this pixel is dissolved (transparent).
                    // Still draw the dissolved surface color behind, fully transparent.
                    alpha = 0.0;
                }

                // --- Compose final color ---
                half3 color = albedo;

                // Add glow at the boundary
                if (glowFactor > 0.0 && dissolveDist >= -_GlowWidth)
                {
                    // Additive-ish glow: blend glow on top of albedo.
                    color += glowColor * glowFactor * _GlowIntensity;
                    // Slightly brighten near boundary
                    color = lerp(color, glowColor, glowFactor * 0.3);
                }

                // If fully dissolved, show the dissolved tint
                if (dissolveDist < 0.0)
                {
                    color = _DissolvedColor.rgb * 0.3;
                    alpha = 0.0;   // transparent — the "hole"
                }

                // Subtle rim light on the glow for extra pop
                if (glowFactor > 0.0 && dissolveDist >= 0.0)
                {
                    float3 viewDirWS = SafeNormalize(GetCameraPositionWS() - input.positionWS);
                    float rim = 1.0 - saturate(dot(input.normalWS, viewDirWS));
                    color += glowColor * rim * glowFactor * _GlowIntensity * 0.5;
                }

                return half4(color, alpha);
            }
            ENDHLSL
        }

        // ---- DepthOnly Pass (write depth for non-dissolved areas) ----
        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }

            ZWrite On
            ColorMask 0
            Cull Back

            HLSLPROGRAM
            #pragma vertex DepthVert
            #pragma fragment DepthFrag
            #pragma target 3.5

            #pragma multi_compile_instancing

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor;
                float4 _BaseMap_ST;
                float _DissolveProgress;
                float _NoiseScale;
                int   _NoiseOctaves;
                float _GlowWidth;
            CBUFFER_END

            float hash21(float2 p)
            {
                p = frac(p * float2(234.34, 435.345));
                p += dot(p, p + 34.23);
                return frac(p.x * p.y);
            }

            float valueNoise(float2 p)
            {
                float2 i = floor(p);
                float2 f = frac(p);
                float2 u = f * f * (3.0 - 2.0 * f);
                float a = hash21(i);
                float b = hash21(i + float2(1.0, 0.0));
                float c = hash21(i + float2(0.0, 1.0));
                float d = hash21(i + float2(1.0, 1.0));
                return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
            }

            float fbm(float2 p, int octaves)
            {
                float value = 0.0;
                float amplitude = 0.5;
                float frequency = 1.0;
                float2 rot = float2(0.8, 0.6);
                for (int i = 0; i < octaves; i++)
                {
                    value += amplitude * valueNoise(p * frequency);
                    p = float2(p.x * rot.x - p.y * rot.y, p.x * rot.y + p.y * rot.x) * 2.0;
                    amplitude *= 0.5;
                }
                return value;
            }

            struct DepthAttributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct DepthVaryings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            DepthVaryings DepthVert(DepthAttributes input)
            {
                DepthVaryings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap_ST);
                return output;
            }

            half4 DepthFrag(DepthVaryings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);

                float noiseVal = fbm(input.uv * _NoiseScale, _NoiseOctaves);
                if (noiseVal < _DissolveProgress)
                    discard;   // dissolved pixels don't write depth

                return 0;
            }
            ENDHLSL
        }

        // ---- ShadowCaster Pass ----
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }

            ZWrite On
            ZTest LEqual
            ColorMask 0
            Cull Back

            HLSLPROGRAM
            #pragma vertex ShadowVert
            #pragma fragment ShadowFrag
            #pragma target 3.5

            #pragma multi_compile_instancing

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"

            float3 _LightDirection;

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor;
                float4 _BaseMap_ST;
                float _DissolveProgress;
                float _NoiseScale;
                int   _NoiseOctaves;
            CBUFFER_END

            float hash21(float2 p)
            {
                p = frac(p * float2(234.34, 435.345));
                p += dot(p, p + 34.23);
                return frac(p.x * p.y);
            }

            float valueNoise(float2 p)
            {
                float2 i = floor(p);
                float2 f = frac(p);
                float2 u = f * f * (3.0 - 2.0 * f);
                float a = hash21(i);
                float b = hash21(i + float2(1.0, 0.0));
                float c = hash21(i + float2(0.0, 1.0));
                float d = hash21(i + float2(1.0, 1.0));
                return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
            }

            float fbm(float2 p, int octaves)
            {
                float value = 0.0;
                float amplitude = 0.5;
                float frequency = 1.0;
                float2 rot = float2(0.8, 0.6);
                for (int i = 0; i < octaves; i++)
                {
                    value += amplitude * valueNoise(p * frequency);
                    p = float2(p.x * rot.x - p.y * rot.y, p.x * rot.y + p.y * rot.x) * 2.0;
                    amplitude *= 0.5;
                }
                return value;
            }

            struct ShadowAttributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct ShadowVaryings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            ShadowVaryings ShadowVert(ShadowAttributes input)
            {
                ShadowVaryings output;
                UNITY_SETUP_INSTANCE_ID(input);
                UNITY_TRANSFER_INSTANCE_ID(input, output);
                float3 positionWS = TransformObjectToWorld(input.positionOS.xyz);
                float3 normalWS = TransformObjectToWorldNormal(input.normalOS);
                output.positionCS = TransformWorldToHClip(ApplyShadowBias(positionWS, normalWS, _LightDirection));
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap_ST);

                #if UNITY_REVERSED_Z
                    output.positionCS.z = min(output.positionCS.z, UNITY_NEAR_CLIP_VALUE);
                #else
                    output.positionCS.z = max(output.positionCS.z, UNITY_NEAR_CLIP_VALUE);
                #endif
                return output;
            }

            half4 ShadowFrag(ShadowVaryings input) : SV_Target
            {
                UNITY_SETUP_INSTANCE_ID(input);

                float noiseVal = fbm(input.uv * _NoiseScale, _NoiseOctaves);
                if (noiseVal < _DissolveProgress)
                    discard;

                return 0;
            }
            ENDHLSL
        }
    }

    FallBack "Hidden/Universal Render Pipeline/FallbackError"
}
