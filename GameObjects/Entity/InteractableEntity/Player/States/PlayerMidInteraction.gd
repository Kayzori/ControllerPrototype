extends FSMState

@onready var player: Player = $"../.."

func enter() -> void:
    player.mid_interaction = true
    player.velocity = Vector3.ZERO

func exit() -> void:
    player.mid_interaction = false
