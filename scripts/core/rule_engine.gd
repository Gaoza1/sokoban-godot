class_name RuleEngine
extends RefCounted

const CARDINAL_DIRECTIONS: Array[Vector2i] = [
	Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT
]


static func is_cardinal(direction: Vector2i) -> bool:
	return direction in CARDINAL_DIRECTIONS


static func attempt_move(state: BoardState, direction: Vector2i) -> MoveOutcome:
	if state.status == BoardState.Status.WON:
		return MoveOutcome.blocked(&"already_won", direction)
	if not is_cardinal(direction):
		return MoveOutcome.blocked(&"invalid_direction", direction)

	var origin := state.player
	var destination := origin + direction
	var outcome := MoveOutcome.new()
	outcome.direction = direction
	outcome.player_from = origin
	outcome.player_to = destination

	if not state.definition.is_inside(destination):
		return MoveOutcome.blocked(&"boundary", direction)
	if state.definition.is_wall(destination):
		return MoveOutcome.blocked(&"wall", direction)
	if state.definition.is_void(destination):
		return MoveOutcome.blocked(&"void", direction)

	var box_index := state.box_index_at(destination)
	if box_index < 0:
		state.player = destination
		state.steps += 1
		outcome.kind = MoveOutcome.Kind.WALK
		outcome.steps = state.steps
		outcome.pushes = state.pushes
		outcome.won = state.status == BoardState.Status.WON
		return outcome

	var box_destination := destination + direction
	if not state.definition.is_inside(box_destination):
		return MoveOutcome.blocked(&"box_boundary", direction)
	if state.definition.is_wall(box_destination):
		return MoveOutcome.blocked(&"box_wall", direction)
	if state.definition.is_void(box_destination):
		return MoveOutcome.blocked(&"box_void", direction)
	if state.is_box_at(box_destination):
		return MoveOutcome.blocked(&"box_blocked_by_box", direction)

	state.boxes[box_index] = box_destination
	state.player = destination
	state.steps += 1
	state.pushes += 1
	if state.all_boxes_on_goals():
		state.status = BoardState.Status.WON

	outcome.kind = MoveOutcome.Kind.PUSH
	outcome.box_index = box_index
	outcome.box_from = destination
	outcome.box_to = box_destination
	outcome.arrived_on_goal = state.definition.is_goal(box_destination)
	outcome.steps = state.steps
	outcome.pushes = state.pushes
	outcome.won = state.status == BoardState.Status.WON
	return outcome
