extends FSMState

@onready var player: Player = $"../.."

func enter() -> void:
    player.velocity = Vector3.ZERO

func physics_update(_delta: float) -> void:
    var direction: Vector2i = player._get_run_direction()
    if direction != Vector2i.ZERO:
        state_change.emit("PlayerStateRun")
