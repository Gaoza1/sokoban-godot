class_name BoardState
extends RefCounted

enum Status { ACTIVE, WON }

var definition: LevelDefinition
var player: Vector2i
var boxes: Array[Vector2i] = []
var steps: int = 0
var pushes: int = 0
var status: int = Status.ACTIVE


func _init(level_definition: LevelDefinition) -> void:
	definition = level_definition
	player = definition.initial_player
	boxes = definition.initial_boxes.duplicate()


func clone() -> BoardState:
	var copy := BoardState.new(definition)
	copy.player = player
	copy.boxes = boxes.duplicate()
	copy.steps = steps
	copy.pushes = pushes
	copy.status = status
	return copy


func box_index_at(cell: Vector2i) -> int:
	return boxes.find(cell)


func is_box_at(cell: Vector2i) -> bool:
	return boxes.has(cell)


func boxes_on_goals() -> int:
	var total := 0
	for box_cell in boxes:
		if definition.is_goal(box_cell):
			total += 1
	return total


func all_boxes_on_goals() -> bool:
	if boxes.is_empty():
		return false
	for box_cell in boxes:
		if not definition.is_goal(box_cell):
			return false
	return true


func state_signature() -> String:
	var box_parts: Array[String] = []
	for box_cell in boxes:
		box_parts.append("%d,%d" % [box_cell.x, box_cell.y])
	return "player=%d,%d;boxes=%s;steps=%d;pushes=%d;status=%d" % [
		player.x, player.y, "|".join(box_parts), steps, pushes, status
	]
