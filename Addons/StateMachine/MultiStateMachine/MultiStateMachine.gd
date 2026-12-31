class_name MultiStateMachine extends BaseStateMachine

func _ready() -> void:
    super._ready()
    current_states[0].state_load.connect(state_load)
    current_states[0].state_terminate.connect(state_terminate.bind(0))

func state_terminate(idx: int) -> void:
    if current_states[idx]:
        if current_states[idx].state_loaded.is_connected(state_load):
            current_states[idx].state_loaded.disconnect(state_load)
        if current_states[idx].state_terminated.is_connected(state_terminate):
            current_states[idx].state_terminated.disconnect(state_terminate)
        if !(current_states[idx].disable & 0b00010):
            current_states[idx].exit()
            current_states[idx].state_exited.emit()

func state_load(path: NodePath) -> void:
    var new_state: Node = get_node_or_null(path)
    if not new_state:
        push_error("State not found: " + str(path))
        return

    current_states.append(new_state)
    current_states[-1].state_load.connect(state_load)
    current_states[-1].state_terminate.connect(state_terminate.bind(current_states.size() - 1))
    if !(current_states[-1].disable & 0b00001):
        current_states[-1].state_entered.emit()
        current_states[-1].enter()
