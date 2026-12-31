extends Node

@onready var iec: InteractableEntityComponent = $InteractableEntityComponent

func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("Exit"):
        iec.release_controller()
