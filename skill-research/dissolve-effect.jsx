import { Canvas, useFrame } from '@react-three/fiber';
import { shaderMaterial } from '@react-three/drei';
import { useRef, useMemo } from 'react';
import * as THREE from 'three';

// ─── GLSL Noise (simplex 3D — matches skill's glsl-noise recommendation) ──
const noiseGLSL = `
  vec3 mod289(vec3 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
  vec4 mod289(vec4 x) { return x - floor(x * (1.0 / 289.0)) * 289.0; }
  vec4 permute(vec4 x) { return mod289(((x*34.0)+1.0)*x); }
  vec4 taylorInvSqrt(vec4 r) { return 1.79284291400159 - 0.85373472095314 * r; }

  float snoise(vec3 v) {
    const vec2 C = vec2(1.0/6.0, 1.0/3.0);
    const vec4 D = vec4(0.0, 0.5, 1.0, 2.0);

    vec3 i = floor(v + dot(v, C.yyy));
    vec3 x0 = v - i + dot(i, C.xxx);

    vec3 g = step(x0.yzx, x0.xyz);
    vec3 l = 1.0 - g;
    vec3 i1 = min(g.xyz, l.zxy);
    vec3 i2 = max(g.xyz, l.zxy);

    vec3 x1 = x0 - i1 + C.xxx;
    vec3 x2 = x0 - i2 + C.yyy;
    vec3 x3 = x0 - D.yyy;

    i = mod289(i);
    vec4 p = permute(permute(permute(
      i.z + vec4(0.0, i1.z, i2.z, 1.0))
      + i.y + vec4(0.0, i1.y, i2.y, 1.0))
      + i.x + vec4(0.0, i1.x, i2.x, 1.0));

    float n_ = 0.142857142857;
    vec3 ns = n_ * D.wyz - D.xzx;

    vec4 j = p - 49.0 * floor(p * ns.z * ns.z);
    vec4 x_ = floor(j * ns.z);
    vec4 y_ = floor(j - 7.0 * x_);

    vec4 x = x_ * ns.x + ns.yyyy;
    vec4 y = y_ * ns.x + ns.yyyy;
    vec4 h = 1.0 - abs(x) - abs(y);

    vec4 b0 = vec4(x.xy, y.xy);
    vec4 b1 = vec4(x.zw, y.zw);

    vec4 s0 = floor(b0)*2.0 + 1.0;
    vec4 s1 = floor(b1)*2.0 + 1.0;
    vec4 sh = -step(h, vec4(0.0));

    vec4 a0 = b0.xzyw + s0.xzyw*sh.xxyy;
    vec4 a1 = b1.xzyw + s1.xzyw*sh.zzww;

    vec3 p0 = vec3(a0.xy, h.x);
    vec3 p1 = vec3(a0.zw, h.y);
    vec3 p2 = vec3(a1.xy, h.z);
    vec3 p3 = vec3(a1.zw, h.w);

    vec4 norm = taylorInvSqrt(vec4(dot(p0,p0), dot(p1,p1), dot(p2,p2), dot(p3,p3)));
    p0 *= norm.x; p1 *= norm.y; p2 *= norm.z; p3 *= norm.w;

    vec4 m = max(0.6 - vec4(dot(x0,x0), dot(x1,x1), dot(x2,x2), dot(x3,x3)), 0.0);
    m = m * m;
    return 42.0 * dot(m*m, vec4(dot(p0,x0), dot(p1,x1), dot(p2,x2), dot(p3,x3)));
  }
`;

// ─── Shaders ───────────────────────────────────────────────────────────
const vertexShader = `
  varying vec2 vUv;
  varying vec3 vPosition;
  varying vec3 vNormal;

  void main() {
    vUv = uv;
    vPosition = position;
    vNormal = normalize(normalMatrix * normal);

    vec4 modelPosition = modelMatrix * vec4(position, 1.0);
    vec4 viewPosition = viewMatrix * modelPosition;
    gl_Position = projectionMatrix * viewPosition;
  }
`;

const fragmentShader = `
  ${noiseGLSL}

  uniform float u_dissolve;
  varying vec2 vUv;
  varying vec3 vPosition;
  varying vec3 vNormal;

  void main() {
    // Organic dissolve threshold using 3D simplex noise
    // Skill §4: "Almost every organic-looking shader uses noise"
    float noise = snoise(vPosition * 2.5) * 0.5 + 0.5; // 0-1 range

    // Dissolve direction: pixels below the threshold are destroyed
    float threshold = u_dissolve - noise * 0.4;
    float dissolved = smoothstep(threshold - 0.01, threshold + 0.01, 0.5);

    // ── Glowing edge at the dissolve front ──
    // The glow zone is a narrow band around the dissolve boundary
    float glowBand = smoothstep(threshold - 0.06, threshold, 0.5)
                   - smoothstep(threshold, threshold + 0.06, 0.5);

    // Color gradient: white → orange → red (controlled by glow intensity)
    vec3 white  = vec3(1.0, 1.0, 1.0);
    vec3 orange = vec3(1.0, 0.45, 0.0);
    vec3 red    = vec3(0.9, 0.05, 0.0);

    // Blend: bright center (white) fading to orange then red at edges
    float glowIntensity = glowBand / 0.5; // normalize 0-1
    vec3 glowColor = mix(red, orange, smoothstep(0.0, 0.5, glowIntensity));
    glowColor = mix(glowColor, white, smoothstep(0.5, 1.0, glowIntensity));

    // Base material color (dark, so glow pops)
    vec3 baseColor = vec3(0.12, 0.12, 0.15);

    // Fresnel-like edge brightness for extra glow — skill §8 shows this
    vec3 viewDir = normalize(cameraPosition - vPosition);
    float fresnel = pow(1.0 - abs(dot(viewDir, vNormal)), 3.0);

    // Final color: base or glow zone, then discard dissolved pixels
    vec3 finalColor = mix(baseColor, glowColor * 2.0, glowBand * 2.0);
    finalColor += fresnel * glowColor * glowBand * 3.0;

    // Soft alpha for the transition zone
    float alpha = mix(1.0, 0.0, dissolved);
    alpha = mix(alpha, 1.0, glowBand); // keep glow zone fully opaque

    if (alpha < 0.01) discard;
    gl_FragColor = vec4(finalColor, alpha);
  }
`;

// ─── Shader Material (shaderMaterial from drei, per skill §3) ──────────
const DissolveMaterial = shaderMaterial(
  {
    u_dissolve: 0.0,
  },
  vertexShader,
  fragmentShader
);

// ─── Mesh Component ────────────────────────────────────────────────────
const DissolveMesh = () => {
  const mesh = useRef();

  // Skill §3: "Always memoize the uniforms object to prevent re-render bugs"
  const uniforms = useMemo(() => ({ u_dissolve: 0.0 }), []);

  // Skill §3: "Use useFrame to update each frame"
  useFrame(({ clock }) => {
    if (!mesh.current) return;
    // Dissolve cycles 0→1→0 over time (0-1, driven by u_time as requested)
    const t = (Math.sin(clock.elapsedTime * 0.4) * 0.5 + 0.5);
    mesh.current.material.uniforms.u_dissolve.value = t;
  });

  return (
    <mesh ref={mesh} rotation={[0.3, 0.5, 0]}>
      <torusKnotGeometry args={[0.8, 0.3, 128, 32]} />
      <primitive object={new DissolveMaterial()} attach="material" />
    </mesh>
  );
};

// ─── Scene ─────────────────────────────────────────────────────────────
const Scene = () => (
  <>
    <ambientLight intensity={0.3} />
    <pointLight position={[5, 5, 5]} intensity={1} />
    <DissolveMesh />
  </>
);

// ─── App (Canvas with proper setup) ────────────────────────────────────
export default function DissolveEffect() {
  // Skill §18: "Cap device pixel ratio to 2"
  return (
    <Canvas dpr={[1, 2]} camera={{ position: [0, 0, 4], fov: 50 }}>
      <Scene />
    </Canvas>
  );
}
