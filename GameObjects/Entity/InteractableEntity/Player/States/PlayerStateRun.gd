extends FSMState

@onready var player: Player = $"../.."

func enter() -> void:
    player.velocity = Vector3.ZERO

func physics_update(_delta: float) -> void:
    var direction: Vector2 = player._get_run_direction()
    if direction == Vector2.ZERO:
        state_change.emit("PlayerStateIdle")
    var direction_motion: Vector3 = player.transform.basis * Vector3(direction.x, 0.0, direction.y)
    player.velocity = lerp(player.velocity, direction_motion * player.speed, 0.1)
