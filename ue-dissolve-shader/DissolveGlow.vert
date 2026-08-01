// ============================================================================
// Dissolve + Glowing Edge Shader — Vertex Stage
// Target: OpenGL 3.3+ / WebGL 2.0 (GLSL 300 es)
// ============================================================================
//
// Minimal pass-through vertex shader. Interpolates UV, world position,
// world normal, and view direction for the fragment shader.
//
// EXPECTED ATTRIBUTES (bind via glVertexAttribPointer):
//   aPosition   — Vertex position in MODEL space (vec3)
//   aNormal     — Vertex normal in MODEL space (vec3)
//   aUV         — Texture coordinates (vec2)
//
// EXPECTED UNIFORMS (set via glUniform):
//   uModel      — Model transform matrix (mat4)
//   uView       — View transform matrix (mat4)
//   uProjection — Projection matrix (mat4)
//   uViewPos    — Camera position in world space (vec3)
//
// ============================================================================

#version 330 core
// For WebGL 2.0, replace with: #version 300 es
// and add: precision highp float;

in vec3 aPosition;
in vec3 aNormal;
in vec2 aUV;

uniform mat4 uModel;
uniform mat4 uView;
uniform mat4 uProjection;
uniform vec3 uViewPos;

// Interpolated to fragment shader
out vec2  vUV;
out vec3  vWorldPos;
out vec3  vWorldNormal;
out vec3  vViewDir;

void main()
{
    // Model-space position -> clip space
    vec4 worldPos = uModel * vec4(aPosition, 1.0);
    gl_Position   = uProjection * uView * worldPos;

    // Pass UV directly (already in [0,1] from mesh data)
    vUV = aUV;

    // World-space position
    vWorldPos = worldPos.xyz;

    // World-space normal
    // Transform by upper-left 3x3 (rotation/scale only, no translation).
    // For non-uniform scale, use the proper normal matrix (ITN of model).
    // This is the #1 source of rim-lighting bugs — make sure normals
    // match the coordinate space of vViewDir.
    mat3 normalMat = mat3(transpose(inverse(uModel)));
    vWorldNormal   = normalize(normalMat * aNormal);

    // View direction: from fragment toward camera, in world space
    // Computed per-vertex here, then interpolated. For very large meshes
    // or extreme close-ups, compute per-pixel in the fragment shader instead.
    vViewDir = normalize(uViewPos - worldPos.xyz);
}
