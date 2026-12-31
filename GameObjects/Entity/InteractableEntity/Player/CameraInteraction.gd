extends CameraInteractionComponent

func _process(_delta: float) -> void:
    var camera := InteractableEntityComponent.game_camera
    if not Input.is_action_just_pressed("PlayerInteract") or not is_instance_valid(camera):
        return
    var object := camera.get_pointing_body_object()
    if object and object.has_node("InteractableEntityComponent"):
        object.get_node("InteractableEntityComponent").grab_controller()
