class_name NotebookSheet
extends Control

enum Binding { NONE, LEFT, CENTER }

var binding: int = Binding.CENTER
var ring_step: float = 62.0
var _grain: ColorRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)
	_grain = ColorRect.new()
	_grain.name = "ParchmentFibres"
	_grain.color = Color.WHITE
	_grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grain.material = UiTheme.make_overlay_material(ThemeTokens.SHADER_PARCHMENT)
	add_child(_grain)
	_grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var paper := UiTheme._paper_stylebox()
	draw_style_box(paper, Rect2(Vector2.ZERO, size))

	var spine_x := -1.0
	match binding:
		Binding.LEFT:
			spine_x = 68.0
		Binding.CENTER:
			spine_x = size.x * 0.5
	if spine_x < 0.0:
		return

	# Thin, soft gutter shading marks the fold without a heavy dark instrument frame.
	for offset in range(-14, 15, 2):
		var distance := float(absi(offset)) / 14.0
		var alpha := (1.0 - distance) * 0.12
		draw_line(
			Vector2(spine_x + offset, 18.0),
			Vector2(spine_x + offset, size.y - 18.0),
			Color(ThemeTokens.PAPER_INK, alpha),
			2.0
		)
	draw_line(Vector2(spine_x, 20.0), Vector2(spine_x, size.y - 20.0), Color(ThemeTokens.GOLD_OLD, 0.42), 1.0)

	var ring_x := 34.0 if binding == Binding.LEFT else spine_x
	var y := 54.0
	while y < size.y - 38.0:
		_draw_ring(Vector2(ring_x, y))
		y += ring_step


func _draw_ring(center: Vector2) -> void:
	draw_set_transform(center, 0.0, Vector2(1.0, 0.38))
	draw_arc(Vector2.ZERO, 23.0, 0.0, TAU, 36, ThemeTokens.STEEL_DARK, 6.0, true)
	draw_arc(Vector2.ZERO, 23.0, 0.0, TAU, 36, ThemeTokens.BRASS, 2.8, true)
	draw_arc(Vector2.ZERO, 23.0, PI * 1.08, PI * 1.68, 16, ThemeTokens.GOLD_LIGHT, 1.0, true)
	draw_circle(Vector2.ZERO, 4.4, Color(ThemeTokens.NIGHT_DEEP, 0.72))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
