@abstract
class_name BaseStateMachine extends Node

@export var init_state: BaseState
var current_states: Array[BaseState]
var _states: Array[StringName]

func _ready() -> void:
    if !init_state:
        push_error("No init state loaded!")
        return
    
    for child in get_children():
        _states.append(child.name)

    current_states.append(init_state)
    if !(current_states[0].disable & 0b00001):
        current_states[0].state_entered.emit()
        current_states[0].enter()

func _process(delta: float) -> void:
    for state: BaseState in current_states:
        if state && !(state.disable & 0b00100):
            state.update(delta)

func _physics_process(delta: float) -> void:
    for state: BaseState in current_states:
        if state && !(state.disable & 0b01000):
            state.physics_update(delta)

func _input(event: InputEvent) -> void:
    for state: BaseState in current_states:
        if state && (state.disable & 0b10000):
            state.input_update(event)

func has_state(state: StringName) -> bool:
    return _states.has(state)

func get_states() -> Array[StringName]:
    return _states
