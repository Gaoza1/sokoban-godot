class_name GameSession
extends RefCounted

var definition: LevelDefinition
var state: BoardState
var _initial_state: BoardState
var _history: Array[BoardState] = []


func _init(level_definition: LevelDefinition) -> void:
	definition = level_definition
	_initial_state = BoardState.new(definition)
	state = _initial_state.clone()


func try_move(direction: Vector2i) -> MoveOutcome:
	var before := state.clone()
	var outcome := RuleEngine.attempt_move(state, direction)
	if outcome.is_successful_move():
		_history.append(before)
	else:
		outcome.steps = state.steps
		outcome.pushes = state.pushes
		outcome.won = state.status == BoardState.Status.WON
	return outcome


func undo() -> bool:
	if _history.is_empty():
		return false
	state = _history.pop_back()
	return true


func restart() -> void:
	state = _initial_state.clone()
	_history.clear()


func history_size() -> int:
	return _history.size()


func can_undo() -> bool:
	return not _history.is_empty()


func completed() -> bool:
	return state.status == BoardState.Status.WON
