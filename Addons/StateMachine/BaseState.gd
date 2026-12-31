@abstract
class_name BaseState extends Node

@export_flags(
    "Enter",
    "Exit",
    "Update",
    "Physics Update",
    "Input Update"
) var disable: int

@warning_ignore_start("unused_parameter")
@warning_ignore_start("unused_signal")

signal state_entered()
signal state_exited()

func enter() -> void:
    pass

func update(delta: float) -> void:
    pass

func physics_update(delta: float) -> void:
    pass

func input_update(event: InputEvent) -> void:
    pass

func exit() -> void:
    pass
