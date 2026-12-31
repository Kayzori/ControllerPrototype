class_name Player extends CharacterBody3D

@onready var fsm: FiniteStateMachine = $FiniteStateMachine
@export var speed: int = 100

@export var mid_interaction: bool = false

func _physics_process(_delta: float) -> void:
    move_and_slide()

func _get_run_direction() -> Vector2i:
    ## hna ta9dar tzid ability flag
    """ exemple:
    @export var can_run: bool = true # ability to run
    
    func _check_run_direction() -> Vector2i:
        if !can_run:
            return Vector2i.ZERO
        return Vector2i(
            int(Input.is_action_pressed("PlayerMoveRight")) - int(Input.is_action_pressed("PlayerMoveLeft")),
            int(Input.is_action_pressed("PlayerMoveForward")) - int(Input.is_action_pressed("PlayerMoveBackward"))
        )
    """
    return Vector2i(
        int(Input.is_action_pressed("PlayerMoveRight")) - int(Input.is_action_pressed("PlayerMoveLeft")),
        int(Input.is_action_pressed("PlayerMoveBackward")) - int(Input.is_action_pressed("PlayerMoveForward"))
        )

func _on_interactable_entity_component_controller_exited() -> void:
    fsm.change_current_state("PlayerStateMidInteraction")

func _on_interactable_entity_component_controller_entered() -> void:
    fsm.change_current_state("PlayerStateIdle")
