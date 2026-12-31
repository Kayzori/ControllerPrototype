@icon("uid://bvlbnpfl7ierc")
class_name FiniteStateMachine extends BaseStateMachine

func _ready() -> void:
    super._ready()
    current_states[0].state_change.connect(change_current_state)

func change_current_state(to: NodePath) -> void:
    if current_states[0]:
        if current_states[0].state_change.is_connected(change_current_state):
            current_states[0].state_change.disconnect(change_current_state)
        if !(current_states[0].disable & 0b00010):
            current_states[0].exit()
            current_states[0].state_exited.emit()

    var next_state: Node = get_node_or_null(to)
    if not next_state:
        push_error("State not found: " + str(to))
        return

    current_states[0] = next_state
    current_states[0].state_change.connect(change_current_state)
    if !(current_states[0].disable & 0b00001):
        current_states[0].state_entered.emit()
        current_states[0].enter()

func get_current_state() -> StringName:
    return _states[0]
