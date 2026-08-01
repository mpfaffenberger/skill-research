Shader "Custom/URP_Dissolve_Glow"
{
    Properties
    {
        // --- Base Material ---
        _BaseMap("Base Map", 2D) = "white" {}
        _BaseColor("Base Color", Color) = (1, 1, 1, 1)

        // --- Dissolve ---
        _DissolveMap("Dissolve Map (Noise)", 2D) = "white" {}
        _DissolveAmount("Dissolve Amount", Range(0, 1)) = 0.0
        _DissolveThresholdSmooth("Dissolve Edge Softness", Range(0.01, 1)) = 0.1

        // --- Glow ---
        _GlowColor("Glow Inner Color", Color) = (1.0, 0.6, 0.15, 1)
        _GlowColorOuter("Glow Outer Color", Color) = (1.0, 0.25, 0.02, 1)
        _GlowWidth("Glow Width", Range(0.01, 1)) = 0.15
        _GlowIntensity("Glow Intensity", Range(0, 5)) = 2.0

        // --- Vertex Displacement (Melting) ---
        _DisplacementStrength("Displacement Strength", Range(0, 1)) = 0.3
        _DisplacementSpeed("Displacement Speed", Float) = 0.5

        // --- Core ---
        _Cutoff("Alpha Cutoff", Range(0, 1)) = 0.5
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

        // ================================================================
        // FORWARD LIT PASS — Dissolve + Glow + Vertex Displacement
        // ================================================================
        Pass
        {
            Name "ForwardLit"
            Tags { "LightMode" = "UniversalForward" }

            Blend SrcAlpha OneMinusSrcAlpha
            Cull Off
            ZWrite On

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _SHADOWS_SOFT
            #pragma multi_compile_fog

            // --- URP Core Includes (NOT UnityCG.cginc) ---
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            // --- SRP Batcher: ALL material properties in CBUFFER ---
            CBUFFER_START(UnityPerMaterial)
                float4 _BaseMap_ST;
                float4 _DissolveMap_ST;
                half4 _BaseColor;
                half4 _GlowColor;
                half4 _GlowColorOuter;
                half _DissolveAmount;
                half _DissolveThresholdSmooth;
                half _GlowWidth;
                half _GlowIntensity;
                half _DisplacementStrength;
                half _DisplacementSpeed;
                half _Cutoff;
            CBUFFER_END

            // --- TEXTURE2D / SAMPLER macros (NOT sampler2D) ---
            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);

            TEXTURE2D(_DissolveMap);
            SAMPLER(sampler_DissolveMap);

            // --- Time (built-in, not per-material) ---
            float _Time;

            // ============================================================
            // Simplex 3D Noise (compact implementation)
            // ============================================================
            half simplex3d_noise(float3 P)
            {
                const float F3 = 1.0 / 3.0;
                const float G3 = 1.0 / 6.0;

                float3 S = P * F3;
                float3 i0 = floor(P + S);
                float3 p0 = P - (i0 - S * G3);

                float3 e = step(float3(0, p0.yz), p0.xyx);
                float3 i1 = e * (1 - e.zxy);
                float3 i2 = 1 - e.zxy * (1 - e);

                float3 p1 = p0 - i1 + G3;
                float3 p2 = p0 - i2 + 2.0 * G3;
                float3 p3 = p0 - 1.0 + 3.0 * G3;

                float3 ip = i0 + 0.142857142857;

                float3 p_ = fmod(ip, 289.0);
                p_ = 17.0 * p_.z + 17.0 * p_.y + 17.0 * p_.x;
                p_ = fmod(p_, 289.0);
                float r0 = fmod(p_, 47.0) / 47.0;

                float3 p1_ = fmod(i0 + i1, 289.0) + 0.142857142857;
                p1_ = 17.0 * p1_.z + 17.0 * p1_.y + 17.0 * p1_.x;
                p1_ = fmod(p1_, 289.0);
                float r1 = fmod(p1_, 47.0) / 47.0;

                float3 p2_ = fmod(i0 + i2, 289.0) + 0.142857142857;
                p2_ = 17.0 * p2_.z + 17.0 * p2_.y + 17.0 * p2_.x;
                p2_ = fmod(p2_, 289.0);
                float r2 = fmod(p2_, 47.0) / 47.0;

                float3 p3_ = fmod(i0 + 1.0, 289.0) + 0.142857142857;
                p3_ = 17.0 * p3_.z + 17.0 * p3_.y + 17.0 * p3_.x;
                p3_ = fmod(p3_, 289.0);
                float r3 = fmod(p3_, 47.0) / 47.0;

                float3 g0 = 2.0 * float3(r0, fmod(floor(r0 * 7.0), 2.0) - 0.5, fmod(floor(r0 * 11.0), 3.0) - 1.0) - 1.0;
                float3 g1 = 2.0 * float3(r1, fmod(floor(r1 * 7.0), 2.0) - 0.5, fmod(floor(r1 * 11.0), 3.0) - 1.0) - 1.0;
                float3 g2 = 2.0 * float3(r2, fmod(floor(r2 * 7.0), 2.0) - 0.5, fmod(floor(r2 * 11.0), 3.0) - 1.0) - 1.0;
                float3 g3 = 2.0 * float3(r3, fmod(floor(r3 * 7.0), 2.0) - 0.5, fmod(floor(r3 * 11.0), 3.0) - 1.0) - 1.0;

                float4 t = 0.6 - float4(dot(g0, p0), dot(g1, p1), dot(g2, p2), dot(g3, p3));
                t = max(t, 0.0);
                float4 t2 = t * t;
                float4 t3 = t2 * t * t * t;

                return dot(t3, float4(1.0)) * 32.0;
            }

            // ============================================================
            // Input / Output structs
            // ============================================================
            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normalOS : NORMAL;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 normalWS : TEXCOORD1;
                float3 positionWS : TEXCOORD2;
                float3 positionOS : TEXCOORD3;
                half fogFactor : TEXCOORD4;
            };

            // ============================================================
            // Vertex Shader
            // ============================================================
            Varyings vert(Attributes input)
            {
                Varyings output;

                // --- Noise-based vertex displacement (melting effect) ---
                float3 noiseCoord = input.positionOS * 1.5 + _Time * _DisplacementSpeed;
                half noiseVal = simplex3d_noise(noiseCoord);
                float3 displacedOS = input.positionOS;
                displacedOS += input.normalOS * noiseVal * _DisplacementStrength;

                // --- URP transform macros (NOT legacy UnityObjectToClipPos) ---
                VertexPositionInputs posInputs = GetVertexPositionInputs(displacedOS);
                VertexNormalInputs normInputs = GetVertexNormalInputs(input.normalOS);

                output.positionCS = posInputs.positionCS;
                output.positionWS = posInputs.positionWS;
                output.positionOS = displacedOS;
                output.normalWS = normInputs.normalWS;
                output.uv = TRANSFORM_TEX(input.uv, _BaseMap);
                output.fogFactor = ComputeFogFactor(posInputs.positionCS.z);

                return output;
            }

            // ============================================================
            // Fragment Shader
            // ============================================================
            half4 frag(Varyings input) : SV_Target
            {
                // --- Sample textures using TEXTURE2D / SAMPLER macros ---
                half4 baseColor = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv) * _BaseColor;

                // --- Dissolve noise: combine texture noise + procedural noise ---
                half dissolveNoiseTex = SAMPLE_TEXTURE2D(_DissolveMap, sampler_DissolveMap,
                    TRANSFORM_TEX(input.uv, _DissolveMap)).r;
                half dissolveNoiseProcedural = simplex3d_noise(input.positionOS * 3.0);

                // Blend texture and procedural noise for organic dissolve
                half dissolveNoise = lerp(dissolveNoiseTex, dissolveNoiseProcedural, 0.35);

                // --- Threshold-based alpha ---
                half edgePos = dissolveNoise - _DissolveAmount;
                half alpha = 1.0 - smoothstep(_DissolveAmount - _DissolveThresholdSmooth,
                                               _DissolveAmount + _DissolveThresholdSmooth,
                                               dissolveNoise);

                // --- Glow: compute how close we are to the dissolve edge ---
                half edgeDist = abs(edgePos);
                half glowMask = smoothstep(_GlowWidth, 0.0, edgeDist);
                glowMask *= (alpha > 0.001); // Only glow on visible pixels

                // Gradient from white-hot inner glow to deep orange outer glow
                half3 glowGradient = lerp(half3(1.0, 0.95, 0.85), _GlowColorOuter.rgb, glowMask);
                glowGradient = lerp(glowGradient, _GlowColor.rgb, smoothstep(_GlowWidth * 0.5, 0.0, edgeDist));

                // --- Lighting (Lambert + Ambient, per skill template) ---
                float4 shadowCoord = TransformWorldToShadowCoord(input.positionWS);
                Light mainLight = GetMainLight(shadowCoord);

                half3 normal = normalize(input.normalWS);
                half NdotL = saturate(dot(normal, mainLight.direction));
                half3 diffuse = baseColor.rgb * mainLight.color * NdotL * mainLight.shadowAttenuation;

                half3 ambient = SampleSH(normal) * baseColor.rgb;

                // --- Compose final color ---
                half3 finalColor = diffuse + ambient;

                // Add glow on the dissolve edge (additive-ish blend)
                finalColor += glowGradient * glowMask * _GlowIntensity;

                // Boost the edge area slightly for the burning effect
                half edgeBright = smoothstep(_DissolveThresholdSmooth, 0.0, edgeDist) * _GlowIntensity * 0.5;
                finalColor += half3(1.0, 0.7, 0.3) * edgeBright * alpha;

                // --- Fog ---
                finalColor = MixFog(finalColor, input.fogFactor);

                // --- Discard pixels below threshold ---
                clip(alpha - _Cutoff * (1.0 - _DissolveAmount));

                return half4(finalColor, alpha);
            }
            ENDHLSL
        }

        // ================================================================
        // SHADOW CASTER PASS — Required for objects to cast shadows
        // Uses standard URP ShadowCasterPass include
        // ================================================================
        Pass
        {
            Name "ShadowCaster"
            Tags { "LightMode" = "ShadowCaster" }

            ZWrite On ZTest LEqual ColorMask 0

            HLSLPROGRAM
            #pragma vertex ShadowPassVertex
            #pragma fragment ShadowPassFragment
            #include "Packages/com.unity.render-pipelines.universal/Shaders/ShadowCasterPass.hlsl"
            ENDHLSL
        }

        // ================================================================
        // DEPTH ONLY PASS — Required for depth-based effects
        // Uses standard URP DepthOnlyPass include
        // ================================================================
        Pass
        {
            Name "DepthOnly"
            Tags { "LightMode" = "DepthOnly" }

            ZWrite On ColorMask R

            HLSLPROGRAM
            #pragma vertex DepthOnlyVertex
            #pragma fragment DepthOnlyFragment
            #include "Packages/com.unity.render-pipelines.universal/Shaders/DepthOnlyPass.hlsl"
            ENDHLSL
        }
    }

    Fallback "Universal Render Pipeline/Unlit"
}
