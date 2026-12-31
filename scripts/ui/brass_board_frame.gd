class_name BrassBoardFrame
extends Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var shadow := StyleBoxFlat.new()
	shadow.bg_color = Color(ThemeTokens.NIGHT_DEEP, 0.75)
	shadow.set_corner_radius_all(24)
	draw_style_box(shadow, Rect2(3.0, 8.0, size.x, size.y))

	var frame := StyleBoxFlat.new()
	frame.bg_color = ThemeTokens.NIGHT_PLUM
	frame.border_color = ThemeTokens.BRASS_DARK
	frame.set_border_width_all(4)
	frame.set_corner_radius_all(22)
	draw_style_box(frame, Rect2(0.0, 0.0, size.x, size.y))

	var face := StyleBoxFlat.new()
	face.bg_color = ThemeTokens.NIGHT_DEEP
	face.border_color = ThemeTokens.GOLD
	face.set_border_width_all(2)
	face.set_corner_radius_all(18)
	draw_style_box(face, Rect2(7.0, 7.0, size.x - 14.0, size.y - 14.0))

	draw_line(Vector2(30.0, 4.0), Vector2(size.x - 30.0, 4.0), Color(ThemeTokens.GOLD_LIGHT, 0.68), 1.4)
	draw_line(Vector2(30.0, size.y - 5.0), Vector2(size.x - 30.0, size.y - 5.0), Color(ThemeTokens.GOLD_OLD, 0.72), 1.4)

	# Engraved brass brackets and rivets at the four corners.
	var corner := ThemeTokens.GOLD
	var shadow_corner := ThemeTokens.BRASS_DARK
	for flip_x in [false, true]:
		for flip_y in [false, true]:
			var origin := Vector2(20.0 if not flip_x else size.x - 20.0, 20.0 if not flip_y else size.y - 20.0)
			var dx := 1.0 if not flip_x else -1.0
			var dy := 1.0 if not flip_y else -1.0
			draw_line(origin, origin + Vector2(32.0 * dx, 0.0), shadow_corner, 5.0)
			draw_line(origin, origin + Vector2(0.0, 32.0 * dy), shadow_corner, 5.0)
			draw_line(origin + Vector2(0.0, -1.0), origin + Vector2(32.0 * dx, -1.0), corner, 2.0)
			draw_line(origin + Vector2(-1.0, 0.0), origin + Vector2(-1.0, 32.0 * dy), corner, 2.0)
			draw_circle(origin + Vector2(9.0 * dx, 9.0 * dy), 3.6, ThemeTokens.GOLD_LIGHT)
			draw_circle(origin + Vector2(9.0 * dx, 9.0 * dy), 1.5, ThemeTokens.BRASS_DARK)

	# Small central brass plates disguise the seam between the wooden backdrop and tray.
	for x in [size.x * 0.33, size.x * 0.67]:
		draw_line(Vector2(x - 28.0, 2.0), Vector2(x + 28.0, 2.0), ThemeTokens.GOLD_LIGHT, 3.0)
		draw_circle(Vector2(x - 34.0, 2.0), 2.0, ThemeTokens.GOLD_LIGHT)
		draw_circle(Vector2(x + 34.0, 2.0), 2.0, ThemeTokens.GOLD_LIGHT)
