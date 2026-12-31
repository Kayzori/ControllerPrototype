class_name InteractableEntityComponent extends Node

signal controller_exited
signal controller_entered

const TRANSITION_DURATION: float = 1.0

@export var parent: Node3D

@export_group("Camera Settings")
@export var grab_controller_at_start: bool = false
@export var camera_settings: GameCameraSettings = GameCameraSettings.new()
@export var camera_position: Node3D
@export var camera_lock: Node3D

static var game_camera: GameCamera
static var controller_stack: Array[InteractableEntityComponent] = []

var view_pitch: float = 0.0
var view_yaw: float = 0.0
var is_view_aimed: bool = false

func _ready() -> void:
    if parent and grab_controller_at_start:
        grab_controller.call_deferred()

func _exit_tree() -> void:
    if not controller_stack.is_empty() and controller_stack.back() == self:
        restore_controller.call_deferred()

## Takes control of the camera and puts this component on top of the stack.
func grab_controller() -> void:
    prune_stack()
    if not controller_stack.is_empty():
        if controller_stack.back() == self:
            return
        controller_stack.back()._alter_controller()
    controller_stack.erase(self)
    controller_stack.push_back(self)
    _take_camera()

## Gives control back to the last usable controller, if there is one.
func release_controller() -> void:
    if controller_stack.is_empty() or controller_stack.back() != self:
        controller_stack.erase(self)
        return
    controller_stack.pop_back()
    prune_stack()
    if controller_stack.is_empty():
        controller_stack.push_back(self)
        return
    _alter_controller()
    controller_stack.back()._take_camera()

func _take_camera() -> void:
    var is_new_camera := not is_instance_valid(game_camera)
    if is_new_camera:
        game_camera = preload("res://GameObjects/Camera/GameCamera.tscn").instantiate()
        get_tree().root.add_child(game_camera)
    if not is_view_aimed and camera_settings.mode == GameCameraSettings.Mode.ROTATABLE:
        aim_at_lock()
    game_camera.follow(self, 0.0 if is_new_camera else TRANSITION_DURATION)
    set_interaction_enabled(true)
    controller_entered.emit()

func _alter_controller() -> void:
    set_interaction_enabled(false)
    controller_exited.emit()

func aim_at_lock() -> void:
    is_view_aimed = true
    if not camera_lock:
        return
    var offset := camera_lock.global_position - camera_position.global_position
    view_pitch = clamp_pitch(atan2(offset.y, Vector2(offset.x, offset.z).length()))
    view_yaw = atan2(-offset.x, -offset.z)
    if camera_settings.relative_to_parent:
        parent.global_rotation.y = view_yaw
        view_yaw = 0.0

func rotate_view(rotation_amount: Vector2) -> void:
    if camera_settings.relative_to_parent:
        parent.rotate_y(-rotation_amount.x)
    else:
        view_yaw -= rotation_amount.x
    view_pitch = clamp_pitch(view_pitch - rotation_amount.y)

func clamp_pitch(pitch: float) -> float:
    return clampf(pitch, deg_to_rad(camera_settings.min_pitch_degrees), deg_to_rad(camera_settings.max_pitch_degrees))

func get_camera_transform() -> Transform3D:
    var origin := camera_position.global_position
    if camera_settings.mode == GameCameraSettings.Mode.LOCKED and camera_lock:
        return Transform3D(Basis.IDENTITY, origin).looking_at(camera_lock.global_position)
    var yaw := view_yaw
    if camera_settings.relative_to_parent:
        yaw += parent.global_rotation.y
    return Transform3D(Basis.from_euler(Vector3(view_pitch, yaw, 0.0)), origin)

func set_interaction_enabled(is_enabled: bool) -> void:
    if parent.has_node("CameraInteractionComponent"):
        parent.get_node("CameraInteractionComponent").process_mode = Node.PROCESS_MODE_INHERIT if is_enabled else Node.PROCESS_MODE_DISABLED

static func restore_controller() -> void:
    var previous_size := controller_stack.size()
    prune_stack()
    if controller_stack.size() < previous_size and not controller_stack.is_empty():
        controller_stack.back()._take_camera()

static func prune_stack() -> void:
    while not controller_stack.is_empty() and not is_usable(controller_stack.back()):
        controller_stack.pop_back()

static func is_usable(component: Variant) -> bool:
    return is_instance_valid(component) and component.is_inside_tree() and is_instance_valid(component.parent) and not component.parent.is_queued_for_deletion()
