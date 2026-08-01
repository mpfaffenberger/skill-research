# DISSOLVE CONTROLLER — GDScript
# Attach to the same node that has the ShaderMaterial.
# Animates the dissolve over time or triggers it on demand.

extends Node2D  # Change to Node3D for the spatial version
class_name DissolveController

# ──────────────────────────────────────────────
# CONFIGURATION
# ──────────────────────────────────────────────

@export_group("Dissolve Settings")

@export var duration: float = 2.0
    # How long the dissolve takes from start to finish.

@export var auto_dissolve_on_ready: bool = false
    # Start dissolving immediately when the scene loads.

@export var reverse: bool = false
    # If true, dissolves from fully gone → intact (reappear effect).

@export var play_once: bool = true
    # If true, the dissolve stops after reaching 0 or 1.
    # If false, it oscillates (dissolve → reappear → dissolve...).

# ──────────────────────────────────────────────
# INTERNALS
# ──────────────────────────────────────────────

var shader_material: ShaderMaterial
var elapsed: float = 0.0
var state: String = "idle" # "idle" | "dissolving" | "reappearing"

# ──────────────────────────────────────────────
# LIFECYCLE
# ──────────────────────────────────────────────

func _ready() -> void:
    # Grab the ShaderMaterial from our mesh/sprite
    if is_instance_of(self, Sprite2D):
        var sprite := self as Sprite2D
        if sprite.material:
            shader_material = sprite.material as ShaderMaterial
        else:
            shader_material = ShaderMaterial.new()
            sprite.material = shader_material
    elif is_instance_of(self, MeshInstance3D):
        var mesh := self as MeshInstance3D
        if mesh.surface_get_material(0):
            shader_material = mesh.surface_get_material(0) as ShaderMaterial
        else:
            shader_material = ShaderMaterial.new()
            mesh.surface_set_material(0, shader_material)
    else:
        # Generic: check own material or children
        if get_viewport().gui_layer != null:
            pass # Control nodes — attach manually
    
    if shader_material == null:
        push_warning("DissolveController: No ShaderMaterial found! Attach one.")
        return

    if auto_dissolve_on_ready:
        start_dissolve()

func _process(delta: float) -> void:
    if state == "idle" or shader_material == null:
        return

    elapsed += delta
    var t := clampf(elapsed / duration, 0.0, 1.0)

    # Easing: ease-in-out for organic feel
    t = _ease_in_out_cubic(t)

    if reverse:
        # Reappearing: 1 → 0
        shader_material.set_shader_parameter("dissolve_amount", 1.0 - t)
    else:
        # Dissolving: 0 → 1
        shader_material.set_shader_parameter("dissolve_amount", t)

    if t >= 1.0 and play_once:
        # Done! Snap to final state and stop
        shader_material.set_shader_parameter(
            "dissolve_amount", 0.0 if reverse else 1.0
        )
        state = "idle"
        queue_free() # Optional: clean up after yourself
    elif t >= 1.0 and not play_once:
        # Oscillate: reverse direction
        elapsed = 0.0
        reverse = not reverse
        state = "reappearing" if reverse else "dissolving"

# ──────────────────────────────────────────────
# PUBLIC API
# ──────────────────────────────────────────────

func start_dissolve() -> void:
    """Begin or resume the dissolve animation."""
    if shader_material == null:
        push_error("No ShaderMaterial attached!")
        return
    elapsed = 0.0
    state = "dissolving"

func start_reappear() -> void:
    """Reverse the dissolve (object reforms from nothing)."""
    reverse = true
    start_dissolve()

func set_glow_color(color: Color) -> void:
    """Change the glow color at runtime."""
    if shader_material:
        shader_material.set_shader_parameter("glow_color", color)

func set_glow_intensity(intensity: float) -> void:
    """Crank up or dial back the glow."""
    if shader_material:
        shader_material.set_shader_parameter("glow_intensity", intensity)

func set_detail(detail: float) -> void:
    """Adjust the noise detail at runtime."""
    if shader_material:
        shader_material.set_shader_parameter("dissolve_detail", detail)

func get_progress() -> float:
    """Returns 0.0 → 1.0 progress of current animation."""
    if state == "idle":
        return 1.0 if reverse else 0.0
    return clampf(elapsed / duration, 0.0, 1.0)

# ──────────────────────────────────────────────
# EASING
# ──────────────────────────────────────────────

func _ease_in_out_cubic(t: float) -> float:
    return t * t * (3.0 - 2.0 * t)
