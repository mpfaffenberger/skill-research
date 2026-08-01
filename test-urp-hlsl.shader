Shader "Custom/URP_Dissolve_Glow"
{
    Properties
    {
        [Header(Main)]
        _BaseMap("Base Map", 2D) = "white" {}
        _BaseColor("Base Color", Color) = (1, 1, 1, 1)

        [Header(Dissolve)]
        _DissolveTime("Dissolve Time", Range(0, 1)) = 0
        _DissolveSmoothness("Dissolve Smoothness", Range(0.01, 0.5)) = 0.1
        _NoiseScale("Noise Scale", Float) = 3.0
        _NoiseOctaves("Noise Octaves", Range(1, 6)) = 4

        [Header(Glow)]
        _GlowWhite("Glow White Intensity", Range(0, 3)) = 1.0
        _GlowOrange("Glow Orange Intensity", Range(0, 3)) = 0.8
        _GlowRed("Glow Red Intensity", Range(0, 3)) = 0.6
        _GlowWidth("Glow Width", Range(0.01, 0.5)) = 0.12
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Transparent"
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Geometry+1"
            "IgnoreProjector" = "True"
        }

        // ─────────────────────────────────────────
        // Forward Lit Pass
        // ─────────────────────────────────────────
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            ZWrite On
            Cull Back

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile_fog

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            // ── SRP Batcher: all material properties in CBUFFER ──
            CBUFFER_START(UnityPerMaterial)
                float4 _BaseMap_ST;
                half4 _BaseColor;

                half _DissolveTime;
                half _DissolveSmoothness;
                float _NoiseScale;
                int   _NoiseOctaves;

                half _GlowWhite;
                half _GlowOrange;
                half _GlowRed;
                half _GlowWidth;
            CBUFFER_END

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);

            // ── Hash-based noise functions ──
            half hash11(half x)
            {
                return frac(sin(x) * 43758.5453123);
            }

            half2 hash21(half p)
            {
                return frac(sin(frac(p) * float2(503.714, 289.311)) * 43758.5453123);
            }

            half noise2D(half2 p)
            {
                half2 i = floor(p);
                half2 f = frac(p);
                half2 u = f * f * (3.0 - 2.0 * f);

                half a = hash11(dot(i, half2(129.898, 78.233)));
                half b = hash11(dot(i + half2(1.0, 0.0), half2(129.898, 78.233)));
                half c = hash11(dot(i + half2(0.0, 1.0), half2(129.898, 78.233)));
                half d = hash11(dot(i + half2(1.0, 1.0), half2(129.898, 78.233)));

                return lerp(
                    lerp(a, b, u.x),
                    lerp(c, d, u.x),
                    u.y
                );
            }

            half FBM(half2 p, int octaves)
            {
                half value = 0.0;
                half amplitude = 0.5;
                half frequency = 1.0;

                for (int i = 0; i < 6; i++)
                {
                    if (i >= octaves) break;
                    value += amplitude * noise2D(p * frequency);
                    frequency *= 2.0;
                    amplitude *= 0.5;
                }

                return value;
            }

            // ── Input / Output structs ──
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS   : SV_POSITION;
                float2 uv           : TEXCOORD0;
                float3 normalWS     : TEXCOORD1;
                float3 positionWS   : TEXCOORD2;
                half    fogFactor   : TEXCOORD3;
            };

            // ── Vertex shader ──
            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs posInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normInputs = GetVertexNormalInputs(input.normalOS);

                output.positionCS = posInputs.positionCS;
                output.positionWS = posInputs.positionWS;
                output.normalWS = normInputs.normalWS;
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap);
                output.fogFactor = ComputeFogFactor(posInputs.positionCS.z);

                return output;
            }

            // ── Fragment shader ──
            half4 frag(Varyings input) : SV_Target
            {
                // Sample base texture
                half4 baseColor = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv) * _BaseColor;

                // Dissolve noise driven by _DissolveTime
                half2 noiseUV = input.uv * _NoiseScale;
                half noiseValue = FBM(noiseUV, _NoiseOctaves);

                // Dissolve threshold with smoothness
                half dissolveThreshold = _DissolveTime;
                half dissolveEdge = smoothstep(
                    dissolveThreshold - _DissolveSmoothness,
                    dissolveThreshold + _DissolveSmoothness,
                    noiseValue
                );

                // Distance from the dissolve front (-1 = behind, 0 = at front, +1 = ahead)
                half edgeDist = (noiseValue - dissolveThreshold) / _DissolveSmoothness;

                // Multi-layered glow (only near the edge)
                half glowMask = saturate(abs(edgeDist) / (_GlowWidth * 2.0));
                glowMask = 1.0 - glowMask;

                half whiteBand  = saturate(edgeDist / _GlowWidth) * (1.0 - glowMask) * step(edgeDist, 0.0);
                half orangeBand = glowMask * smoothstep(1.0, 0.0, abs(edgeDist) / _GlowWidth) * step(edgeDist, 0.0) * step(edgeDist, -_GlowWidth * 0.5);
                half redBand    = glowMask * smoothstep(0.5, 0.0, abs(edgeDist) / _GlowWidth) * step(edgeDist, -_GlowWidth * 0.5);

                half3 glowColor = half3(0.0, 0.0, 0.0);
                glowColor += half3(1.0, 1.0, 1.0) * _GlowWhite * whiteBand;
                glowColor += half3(1.0, 0.5, 0.1) * _GlowOrange * orangeBand;
                glowColor += half3(0.9, 0.1, 0.05) * _GlowRed * redBand;

                // Lighting
                half3 normal = normalize(input.normalWS);
                float4 shadowCoord = TransformWorldToShadowCoord(input.positionWS);
                Light mainLight = GetMainLight(shadowCoord);

                half NdotL = saturate(dot(normal, mainLight.direction));
                half3 diffuse = baseColor.rgb * mainLight.color * NdotL * mainLight.shadowAttenuation;
                half3 ambient = SampleSH(normal) * baseColor.rgb;

                half3 finalColor = diffuse + ambient + glowColor;
                finalColor = MixFog(finalColor, input.fogFactor);

                // Discard dissolved pixels
                if (dissolveEdge < 0.5)
                    discard;

                return half4(finalColor, baseColor.a);
            }
            ENDHLSL
        }

        // ─────────────────────────────────────────
        // Shadow Caster Pass
        // ─────────────────────────────────────────
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }

            ZWrite On ZTest LEqual ColorMask 0

            HLSLPROGRAM
            #pragma vertex ShadowPassVertex
            #pragma fragment ShadowPassFragment

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/Shaders/ShadowCasterPass.hlsl"

            CBUFFER_START(UnityPerMaterial)
                half _DissolveTime;
                half _DissolveSmoothness;
                float _NoiseScale;
                int   _NoiseOctaves;
            CBUFFER_END

            // Reuse noise for shadow dissolve
            half hash11(half x)
            {
                return frac(sin(x) * 43758.5453123);
            }

            half noise2D(half2 p)
            {
                half2 i = floor(p);
                half2 f = frac(p);
                half2 u = f * f * (3.0 - 2.0 * f);

                half a = hash11(dot(i, half2(129.898, 78.233)));
                half b = hash11(dot(i + half2(1.0, 0.0), half2(129.898, 78.233)));
                half c = hash11(dot(i + half2(0.0, 1.0), half2(129.898, 78.233)));
                half d = hash11(dot(i + half2(1.0, 1.0), half2(129.898, 78.233)));

                return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
            }

            half FBM(half2 p, int octaves)
            {
                half value = 0.0;
                half amplitude = 0.5;
                half frequency = 1.0;

                for (int i = 0; i < 6; i++)
                {
                    if (i >= octaves) break;
                    value += amplitude * noise2D(p * frequency);
                    frequency *= 2.0;
                    amplitude *= 0.5;
                }
                return value;
            }

            struct ShadowDissolveAttr
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct ShadowDissolveVary
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            half4 ShadowPassVertex(ShadowDissolveAttr input) : SV_POSITION
            {
                float4 positionCS = TransformObjectToHClip(input.positionOS.xyz);
                return positionCS;
            }

            half ShadowPassFragment(ShadowDissolveVary input) : SV_Target
            {
                half noiseValue = FBM(input.uv * _NoiseScale, _NoiseOctaves);
                half dissolveEdge = smoothstep(
                    _DissolveTime - _DissolveSmoothness,
                    _DissolveTime + _DissolveSmoothness,
                    noiseValue
                );

                if (dissolveEdge < 0.5) discard;

                return 1.0;
            }
            ENDHLSL
        }

        // ─────────────────────────────────────────
        // Depth Only Pass
        // ─────────────────────────────────────────
        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }

            ZWrite On ColorMask R

            HLSLPROGRAM
            #pragma vertex DepthOnlyVertex
            #pragma fragment DepthOnlyFragment

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            CBUFFER_START(UnityPerMaterial)
                half _DissolveTime;
                half _DissolveSmoothness;
                float _NoiseScale;
                int   _NoiseOctaves;
            CBUFFER_END

            half hash11(half x)
            {
                return frac(sin(x) * 43758.5453123);
            }

            half noise2D(half2 p)
            {
                half2 i = floor(p);
                half2 f = frac(p);
                half2 u = f * f * (3.0 - 2.0 * f);

                half a = hash11(dot(i, half2(129.898, 78.233)));
                half b = hash11(dot(i + half2(1.0, 0.0), half2(129.898, 78.233)));
                half c = hash11(dot(i + half2(0.0, 1.0), half2(129.898, 78.233)));
                half d = hash11(dot(i + half2(1.0, 1.0), half2(129.898, 78.233)));

                return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
            }

            half FBM(half2 p, int octaves)
            {
                half value = 0.0;
                half amplitude = 0.5;
                half frequency = 1.0;

                for (int i = 0; i < 6; i++)
                {
                    if (i >= octaves) break;
                    value += amplitude * noise2D(p * frequency);
                    frequency *= 2.0;
                    amplitude *= 0.5;
                }
                return value;
            }

            struct DepthDissolveAttr
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct DepthDissolveVary
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            DepthDissolveVary DepthOnlyVertex(DepthDissolveAttr input)
            {
                DepthDissolveVary output;
                output.positionCS = TransformObjectToHClip(input.positionOS.xyz);
                output.uv = input.uv;
                return output;
            }

            half DepthOnlyFragment(DepthDissolveVary input) : SV_Target
            {
                half noiseValue = FBM(input.uv * _NoiseScale, _NoiseOctaves);
                half dissolveEdge = smoothstep(
                    _DissolveTime - _DissolveSmoothness,
                    _DissolveTime + _DissolveSmoothness,
                    noiseValue
                );

                if (dissolveEdge < 0.5) discard;

                return 1.0;
            }
            ENDHLSL
        }
    }

    Fallback "Universal Render Pipeline/Lit"
}
