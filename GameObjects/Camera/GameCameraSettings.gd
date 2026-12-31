class_name GameCameraSettings extends Resource

enum Mode { ROTATABLE, LOCKED }

@export var mouse_sensitivity: float = 0.003
@export_range(-89.0, 89.0) var min_pitch_degrees: float = -89.0
@export_range(-89.0, 89.0) var max_pitch_degrees: float = 89.0

@export var relative_to_parent: bool = true
@export var mode: Mode = Mode.ROTATABLE
