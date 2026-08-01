#include <flutter/runtime_effect.glsl>
precision highp float;

uniform vec2 uSize;
uniform float uTime;

out vec4 fragColor;

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;
    // If the image appears upside-down, uncomment:
    // fragCoord.y = uSize.y - fragCoord.y;

    vec2 uv = fragCoord / uSize;
    float t = uTime * 0.5;
    
    // Simple noise for dissolve
    float n = fract(sin(dot(fragCoord, vec2(12.9898, 78.233))) * 43758.5453);
    float dissolve = smoothstep(0.4 + 0.1*sin(t), 0.6 + 0.1*sin(t), n);
    
    // Glow at edge
    float edge = abs(dissolve - 0.5) * 2.0;
    vec3 glow = vec3(1.0, 0.5, 0.1) * (1.0 - edge);
    
    vec3 col = vec3(0.1, 0.1, 0.2) + glow * 0.5;
    fragColor = vec4(col * dissolve, dissolve);
}
