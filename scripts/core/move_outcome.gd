class_name MoveOutcome
extends RefCounted

enum Kind { NONE, WALK, PUSH, BLOCKED, UNDO, RESTART }

var kind: int = Kind.NONE
var reason: StringName = &""
var direction: Vector2i = Vector2i.ZERO
var player_from: Vector2i = Vector2i.ZERO
var player_to: Vector2i = Vector2i.ZERO
var box_index: int = -1
var box_from: Vector2i = Vector2i.ZERO
var box_to: Vector2i = Vector2i.ZERO
var arrived_on_goal: bool = false
var won: bool = false
var steps: int = 0
var pushes: int = 0


static func blocked(block_reason: StringName, attempted_direction: Vector2i) -> MoveOutcome:
	var outcome := MoveOutcome.new()
	outcome.kind = Kind.BLOCKED
	outcome.reason = block_reason
	outcome.direction = attempted_direction
	return outcome


func is_successful_move() -> bool:
	return kind == Kind.WALK or kind == Kind.PUSH
