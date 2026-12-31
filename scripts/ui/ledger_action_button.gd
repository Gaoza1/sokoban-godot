class_name LedgerActionButton
extends Button

var action_kind: StringName = &"pause"
var _glyph: ActionGlyph


class ActionGlyph:
	extends Control
	var kind: StringName = &"pause"

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var ink := ThemeTokens.PAPER_INK
		match kind:
			&"pause":
				draw_rect(Rect2(6.0, 5.0, 7.0, 22.0), ink)
				draw_rect(Rect2(19.0, 5.0, 7.0, 22.0), ink)
				draw_line(Vector2(5.0, 4.0), Vector2(13.0, 4.0), Color(ThemeTokens.PAPER, 0.24), 1.0)
				draw_line(Vector2(18.0, 4.0), Vector2(26.0, 4.0), Color(ThemeTokens.PAPER, 0.24), 1.0)
			&"undo":
				draw_polyline(PackedVector2Array([
					Vector2(6.0, 11.0), Vector2(17.0, 11.0), Vector2(23.0, 14.5),
					Vector2(26.0, 20.0), Vector2(23.0, 25.5), Vector2(16.0, 27.0), Vector2(9.0, 27.0)
				]), ink, 3.0, true)
				draw_line(Vector2(6.0, 11.0), Vector2(12.0, 5.0), ink, 3.0, true)
				draw_line(Vector2(6.0, 11.0), Vector2(12.0, 17.0), ink, 3.0, true)
			&"restart":
				draw_arc(Vector2(16.0, 16.5), 10.5, -PI * 0.42, PI * 1.38, 30, ink, 3.0, true)
				draw_colored_polygon(PackedVector2Array([
					Vector2(25.5, 5.5), Vector2(26.0, 15.0), Vector2(17.5, 11.5)
				]), ink)
			_:
				draw_circle(Vector2(16.0, 16.0), 5.0, ink)


func setup(button_kind: StringName, localized_tooltip: String) -> void:
	action_kind = button_kind
	tooltip_text = localized_tooltip
	flat = false
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(66.0, 66.0)
	size = Vector2(66.0, 66.0)
	_glyph = ActionGlyph.new()
	_glyph.kind = button_kind
	_glyph.position = Vector2(17.0, 16.0)
	_glyph.size = Vector2(32.0, 32.0)
	add_child(_glyph)
