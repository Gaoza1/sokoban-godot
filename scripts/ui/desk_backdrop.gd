class_name DeskBackdrop
extends Control

var _damask: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_damask = load("res://assets/art/background/damask_tile.svg") as Texture2D
	resized.connect(queue_redraw)


func _draw() -> void:
	var width := maxf(size.x, ThemeTokens.DESIGN_WIDTH)
	var height := maxf(size.y, ThemeTokens.DESIGN_HEIGHT)
	var whole := Rect2(0.0, 0.0, width, height)

	# Deep purple night wall with a restrained vertical gradient.
	var bands := 36
	for band in range(bands):
		var t := float(band) / float(bands - 1)
		var band_color := ThemeTokens.NIGHT_VELVET.lerp(ThemeTokens.NIGHT_PLUM, smoothstep(0.0, 0.55, t))
		band_color = band_color.lerp(ThemeTokens.NIGHT_DEEP, smoothstep(0.60, 1.0, t) * 0.70)
		draw_rect(Rect2(0.0, t * height - 1.0, width, height / float(bands) + 2.0), band_color)

	# Damask wall covering, kept low contrast behind the evidence boards.
	if _damask != null:
		var tile_size := 256.0
		var modulate_color := Color(1.0, 1.0, 1.0, 0.80)
		var y := -18.0
		while y < height:
			var x := -42.0
			while x < width:
				draw_texture_rect(_damask, Rect2(x, y, tile_size, tile_size), false, modulate_color)
				x += tile_size
			y += tile_size

	# A broad mahogany-purple desk plane beneath the wall.
	var desk_top := 96.0
	for band in range(28):
		var t := float(band) / 27.0
		var desk_color := ThemeTokens.NIGHT_PLUM.lerp(ThemeTokens.NIGHT_DEEP, t * 0.78)
		draw_rect(Rect2(0.0, desk_top + t * (height - desk_top), width, (height - desk_top) / 28.0 + 1.0), desk_color)
	draw_line(Vector2(0.0, desk_top), Vector2(width, desk_top), Color(ThemeTokens.GOLD_OLD, 0.48), 2.0)
	draw_line(Vector2(0.0, desk_top + 4.0), Vector2(width, desk_top + 4.0), Color(ThemeTokens.NIGHT_DEEP, 0.78), 4.0)

	# Fine brass rails and engraved desk lines.
	draw_line(Vector2(0.0, 13.0), Vector2(width, 13.0), Color(ThemeTokens.GOLD, 0.38), 1.5)
	draw_line(Vector2(0.0, 18.0), Vector2(width, 18.0), Color(ThemeTokens.GOLD_OLD, 0.30), 1.0)
	draw_line(Vector2(0.0, height - 15.0), Vector2(width, height - 15.0), Color(ThemeTokens.GOLD, 0.30), 1.5)
	draw_line(Vector2(20.0, 28.0), Vector2(20.0, height - 28.0), Color(ThemeTokens.GOLD, 0.22), 1.5)
	draw_line(Vector2(width - 20.0, 28.0), Vector2(width - 20.0, height - 28.0), Color(ThemeTokens.GOLD, 0.22), 1.5)

	# Quiet clockwork silhouettes at the edges, deliberately behind the case files.
	_draw_gear(Vector2(74.0, height - 74.0), 86.0, 12, Color(ThemeTokens.BRASS_DARK, 0.17), 0.16)
	_draw_gear(Vector2(width - 66.0, height - 78.0), 108.0, 14, Color(ThemeTokens.STEEL, 0.15), -0.12)
	_draw_gear(Vector2(width - 142.0, height - 30.0), 45.0, 10, Color(ThemeTokens.GOLD, 0.10), 0.28)
	_draw_gear(Vector2(125.0, 72.0), 50.0, 10, Color(ThemeTokens.GOLD, 0.08), -0.24)

	# Tiny brass studs establish a bookbinding rhythm around the scene.
	for index in range(9):
		var x := 54.0 + index * (width - 108.0) / 8.0
		draw_circle(Vector2(x, 7.0), 2.2, Color(ThemeTokens.GOLD_LIGHT, 0.52))

	# Soft frame shadows keep attention toward the centre.
	var edge_alpha := 0.20
	for step in range(8):
		var shade := Color(ThemeTokens.NIGHT_DEEP, edge_alpha * (1.0 - float(step) / 8.0))
		draw_rect(Rect2(float(step) * 5.0, 0.0, 5.0, height), shade)
		draw_rect(Rect2(width - float(step + 1) * 5.0, 0.0, 5.0, height), shade)
	draw_rect(Rect2(Vector2.ZERO, whole.size), Color(ThemeTokens.GOLD_OLD, 0.24), false, 1.5)


func _draw_gear(center: Vector2, radius: float, teeth: int, color: Color, rotation: float) -> void:
	draw_set_transform(center, rotation, Vector2.ONE)
	for tooth in range(teeth):
		var angle := TAU * float(tooth) / float(teeth)
		var tooth_center := Vector2.from_angle(angle) * radius * 0.88
		draw_set_transform(center + tooth_center.rotated(rotation), rotation + angle, Vector2.ONE)
		draw_rect(Rect2(-radius * 0.13, -radius * 0.21, radius * 0.26, radius * 0.42), color)
	draw_set_transform(center, rotation, Vector2.ONE)
	draw_circle(Vector2.ZERO, radius * 0.78, color)
	draw_arc(Vector2.ZERO, radius * 0.58, 0.0, TAU, 48, Color(color.r, color.g, color.b, color.a * 1.15), maxf(1.0, radius * 0.035), true)
	draw_circle(Vector2.ZERO, radius * 0.28, ThemeTokens.NIGHT_DEEP)
	draw_arc(Vector2.ZERO, radius * 0.31, 0.0, TAU, 32, Color(color.r, color.g, color.b, color.a * 1.4), maxf(1.0, radius * 0.035), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
