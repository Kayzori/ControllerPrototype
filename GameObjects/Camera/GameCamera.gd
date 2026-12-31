class_name GameCamera extends Node3D

@onready var pointer: RayCast3D = $HorizontalPivot/VerticalPivot/Pointer

var controller: InteractableEntityComponent
var transition_tween: Tween
var transition_start: Transform3D
var transition_weight: float = 1.0
var applied_mode: int = -1

func _process(_delta: float) -> void:
    if not InteractableEntityComponent.is_usable(controller):
        return
    if controller.camera_settings.mode != applied_mode:
        apply_mouse_mode()
    var target := controller.get_camera_transform()
    global_transform = transition_start.interpolate_with(target, transition_weight) if transition_weight < 1.0 else target

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and is_rotatable():
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventMouseMotion and can_rotate():
        controller.rotate_view(event.screen_relative * controller.camera_settings.mouse_sensitivity)

func follow(new_controller: InteractableEntityComponent, duration: float) -> void:
    controller = new_controller
    applied_mode = -1
    if transition_tween:
        transition_tween.kill()
    transition_start = global_transform
    if duration <= 0.0:
        transition_weight = 1.0
        global_transform = controller.get_camera_transform()
        return
    transition_weight = 0.0
    transition_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    transition_tween.tween_property(self, "transition_weight", 1.0, duration)

func apply_mouse_mode() -> void:
    applied_mode = controller.camera_settings.mode
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if is_rotatable() else Input.MOUSE_MODE_VISIBLE

func is_rotatable() -> bool:
    return InteractableEntityComponent.is_usable(controller) and controller.camera_settings.mode == GameCameraSettings.Mode.ROTATABLE

func can_rotate() -> bool:
    return is_rotatable() and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and transition_weight >= 1.0

func get_pointing_body_object() -> Node3D:
    if not pointer.is_colliding():
        return null
    return pointer.get_collider()
