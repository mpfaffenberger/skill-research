"""
Dissolve Shader with Glowing Edges — Blender Shader Nodes
=========================================================

Creates a material that simulates a melting/burning dissolve effect
with a glowing edge at the dissolve boundary.

Node graph overview:

  Texture Coordinate (Generated) → Mapping → Noise Texture (3D, fBM)
                                                         │
                                         ┌───────────────┼───────────────┐
                                         ▼               ▼               ▼
                                   ColorRamp       Math(Power)      Math(Subtract)
                                  (dissolve       (edge steep-     (edge steep-
                                   curve)         ness ↑)           ness ↓)
                                         │               │               │
                                         ▼               ▼               ▼
                                  ┌─── Math(Subtract) ← Math(Divide, normalize range)
                                  │        │                              ▲
                                  ▼        ▼                              │
                            Principled    Math(Multiply)                  │
                            BSDF Alpha      │                             │
                                  │         ▼                             │
                                  │     ColorRamp                         │
                                  │     (glow color gradient)             │
                                  │         │                             │
                                  │         ▼                             │
                                  │     Emission Shader ──→ Mix Shader ←──┘
                                  │                              │
                                  └──────────────────────────────┘
                                         Mix Shader output
                                              │
                                      Material Output (Surface)

How to use:
  1. Open Blender and switch to the Scripting workspace.
  2. Paste this script (or run: bpy.ops.script.python_filepath(filepath="..."))
  3. The material "Dissolve_Glow" is created and auto-assigned to the
     active object. If nothing is selected, a UV sphere is created.
  4. To animate the dissolve, keyframe the "Dissolve Amount" driver variable
     or add an animation node that feeds the W input on the Noise Texture.

Author: Biscuit (code-puppy) — generated from blender-shader-nodes skill
"""

import bpy
import math


# ── Configuration ──────────────────────────────────────────────────────────
MATERIAL_NAME = "Dissolve_Glow"
NOISE_SCALE = 4.0
NOISE_DETAIL = 6
NOISE_ROUGHNESS = 0.5
DISSOLVE_THRESHOLD = 0.5        # 0–1: where the dissolve cuts
EDGE_WIDTH = 0.15               # Width of the glow band (0–1)
GLOW_COLOR = (1.0, 0.4, 0.1)   # Warm orange-ish ember
GLOW_INTENSITY = 5.0
BASE_COLOR = (0.08, 0.08, 0.1) # Dark surface color
ROUGHNESS = 0.85
METALLIC = 0.1


def create_dissolve_glow_material():
    """Build and return a dissolve-glow material with full node graph."""

    # ── 1. Create the material & node tree ──────────────────────────────
    mat = bpy.data.materials.new(name=MATERIAL_NAME)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links

    # Clear the default nodes so we build from scratch
    nodes.clear()

    # ── 2. Create all nodes ────────────────────────────────────────────
    # Helper to position nodes cleanly
    def make_node(node_type, label, x, y):
        node = nodes.new(type=node_type)
        node.label = label
        node.location = (x, y)
        return node

    # --- Texture Coordinate + Mapping ---
    tex_coord = make_node("ShaderNodeTexCoord", "Texture Coordinate", -1200, 200)
    mapping = make_node("ShaderNodeMapping", "Mapping", -1000, 200)
    mapping.inputs["Vector"].default_value = (1, 1, 1)  # Uniform scale
    mapping.inputs["Scale"].default_value = (NOISE_SCALE, NOISE_SCALE, NOISE_SCALE)

    # --- Noise Texture (3D fBM for organic dissolve pattern) ---
    noise = make_node("ShaderNodeTexNoise", "Noise Texture", -800, 200)
    noise.noise_dimensions = "3D"
    noise.noise_type = "FBM"
    noise.inputs["Detail"].default_value = NOISE_DETAIL
    noise.inputs["Roughness"].default_value = NOISE_ROUGHNESS
    noise.inputs["Scale"].default_value = 1.0

    # --- ColorRamp for dissolve curve shaping ---
    # Sharp transition near threshold for a clean burn edge
    ramp_dissolve = make_node("ShaderNodeValToRGB", "Dissolve Curve", -600, 200)
    ramp = ramp_dissolve.color_ramp
    ramp.elements.remove(ramp.elements[0])
    ramp.elements.new(0.0)
    ramp.elements.new(DISSOLVE_THRESHOLD - 0.05)
    ramp.elements.new(DISSOLVE_THRESHOLD + 0.05)
    ramp.elements.new(1.0)
    ramp.elements[0].color = (0.0, 0.0, 0.0, 1.0)
    ramp.elements[1].color = (0.0, 0.0, 0.0, 1.0)
    ramp.elements[2].color = (1.0, 1.0, 1.0, 1.0)
    ramp.elements[3].color = (1.0, 1.0, 1.0, 1.0)

    # --- Edge Detection via fwidth approximation ---
    # fwidth(x) ≈ |x - neighbor(x)|; we simulate this by computing the
    # gradient magnitude using a Power operation to steepen transitions.
    #
    # We create a "steepness" signal: raise the noise to a high power,
    # then subtract from the ramp to isolate the transition band.
    #
    # Math: dissolve_edge = (noise^high_power) * (1 - ramp)
    # This gives a bright band where the ramp is transitioning (0→1)

    # Power node — steepens the raw noise (approximates gradient magnitude)
    power_steep = make_node("ShaderNodeMath", "Power (Steepen)", -600, 0)
    power_steep.operation = "POWER"
    power_steep.inputs[1].default_value = 4.0  # Exponent for steepness

    # Subtract: 1.0 - dissolve_ramp → gives high values where dissolve is 0
    sub_inverse = make_node("ShaderNodeMath", "1 - Dissolve", -400, 0)
    sub_inverse.operation = "SUBTRACT"
    sub_inverse.inputs[0].default_value = 1.0  # Minus operand

    # Subtract: dissolve_ramp - 0.0 → pass-through for clarity
    sub_raw = make_node("ShaderNodeMath", "Dissolve Value", -400, -150)
    sub_raw.operation = "SUBTRACT"
    sub_raw.inputs[1].default_value = 0.0

    # Multiply: steep_noise * (1 - ramp) → glow band intensity
    mult_glow = make_node("ShaderNodeMath", "Glow Band", -200, 0)
    mult_glow.operation = "MULTIPLY"
    mult_glow.use_clamp = True

    # Divide to normalize the glow band (compress to 0–1)
    div_glow = make_node("ShaderNodeMath", "Normalize Glow", 0, 0)
    div_glow.operation = "DIVIDE"
    div_glow.inputs[1].default_value = EDGE_WIDTH

    # ColorRamp for glow color gradient (hot core → cool edge)
    ramp_glow = make_node("ShaderNodeValToRGB", "Glow Color Ramp", 200, 0)
    ramp_g = ramp_glow.color_ramp
    ramp_g.elements.remove(ramp_g.elements[0])
    elements = ramp_g.elements
    elements[0].color = (1.0, 1.0, 0.9, 1.0)   # Hot white-yellow core
    elements[0].position = 0.0
    mid = elements.new(0.35)
    mid.color = (*GLOW_COLOR, 1.0)             # Orange ember
    cool = elements.new(0.7)
    cool.color = (0.3, 0.05, 0.0, 1.0)         # Dark red edge
    elements[3].color = (0.0, 0.0, 0.0, 1.0)   # Fade to black
    elements[3].position = 1.0

    # --- Principled BSDF ---
    principled = make_node("ShaderNodeBsdfPrincipled", "Principled BSDF", 200, 300)
    principled.inputs["Base Color"].default_value = (*BASE_COLOR, 1.0)
    principled.inputs["Roughness"].default_value = ROUGHNESS
    principled.inputs["Metallic"].default_value = METALLIC

    # --- Emission Shader for the glow ---
    emission = make_node("ShaderNodeEmission", "Emission Glow", 400, -150)
    emission.inputs["Strength"].default_value = GLOW_INTENSITY

    # --- Mix Shader (combine Principled + Emission) ---
    mix_shader = make_node("ShaderNodeMixShader", "Mix Shaders", 600, 150)

    # --- Material Output ---
    output = make_node("ShaderNodeOutputMaterial", "Material Output", 900, 150)

    # ── 3. Connect all nodes ───────────────────────────────────────────

    # Texture Coordinate → Mapping → Noise
    links.new(tex_coord.outputs["Generated"], mapping.inputs["Vector"])
    links.new(mapping.outputs["Vector"], noise.inputs["Vector"])

    # Noise → Dissolve ColorRamp
    links.new(noise.outputs["Factor"], ramp_dissolve.inputs["Fac"])

    # Noise → Power (steepen for edge detection)
    links.new(noise.outputs["Factor"], power_steep.inputs[0])

    # Dissolve ColorRamp → 1 - Dissolve
    links.new(ramp_dissolve.outputs["Color"], sub_inverse.inputs[1])

    # Dissolve ColorRamp → Dissolve Value (for alpha)
    links.new(ramp_dissolve.outputs["Color"], sub_raw.inputs[0])

    # Steep noise + inverse ramp → Glow Band
    links.new(power_steep.outputs["Value"], mult_glow.inputs[0])
    links.new(sub_inverse.outputs["Value"], mult_glow.inputs[1])

    # Glow band → Normalize → Glow Color Ramp
    links.new(mult_glow.outputs["Value"], div_glow.inputs[0])
    links.new(div_glow.outputs["Value"], ramp_glow.inputs["Fac"])

    # Glow Color Ramp → Emission Color
    links.new(ramp_glow.outputs["Color"], emission.inputs["Color"])

    # Glow intensity → Emission Strength multiplier
    links.new(div_glow.outputs["Value"], emission.inputs["Strength"])

    # Dissolve Value → Principled BSDF Alpha (the actual dissolve!)
    links.new(sub_raw.outputs["Value"], principled.inputs["Alpha"])

    # Principled + Emission → Mix Shader
    links.new(principled.outputs["BSDF"], mix_shader.inputs[1])
    links.new(emission.outputs["Emission"], mix_shader.inputs[2])
    links.new(div_glow.outputs["Value"], mix_shader.inputs["Fac"])

    # Mix Shader → Output
    links.new(mix_shader.outputs["Shader"], output.inputs["Surface"])

    return mat


def assign_material_to_active(mat):
    """Assign material to the active object, creating a UV sphere if needed."""
    obj = bpy.context.active_object

    if obj is None:
        # Create a UV sphere as the default display object
        bpy.ops.mesh.primitive_uv_sphere_add(
            segments=64, ring_count=32, radius=2, location=(0, 0, 0)
        )
        obj = bpy.context.active_object

    # Ensure the object is in mesh mode and has a material slot
    if len(obj.material_slots) == 0:
        obj.data.materials.append(mat)
    else:
        obj.material_slots[0].material = mat

    # Enable film transparency so dissolve actually shows alpha
    scene = bpy.context.scene
    if scene.render.engine == "CYCLES":
        scene.render.film_transparent = True
    elif scene.render.engine == "BLENDER_EEVEE_NEXT":
        scene.eevee.taa_translucency_support = True


# ── Main ───────────────────────────────────────────────────────────────────
if __name__ == "__main__":
    # Remove old material if it exists (for re-runnability)
    if MATERIAL_NAME in bpy.data.materials:
        bpy.data.materials.remove(bpy.data.materials[MATERIAL_NAME])

    # Build the material
    mat = create_dissolve_glow_material()

    # Apply to active object
    assign_material_to_active(mat)

    print(f" Material '{MATERIAL_NAME}' created and assigned!")
    print(f"   Nodes: {len(mat.node_tree.nodes)}")
    print(f"   Links: {len(mat.node_tree.links)}")
