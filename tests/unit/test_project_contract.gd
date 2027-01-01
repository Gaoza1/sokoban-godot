extends RefCounted


func run(t: RefCounted) -> void:
	t.begin_suite("ProjectContract")

	t.test("palette constants match the approved art direction", func() -> void:
		var expected := {
			"NIGHT_DEEP": "120d1a", "NIGHT_PLUM": "1e152b", "NIGHT_VELVET": "2e2042",
			"GOLD": "c9a24b", "GOLD_LIGHT": "e9ce8b", "GOLD_OLD": "8a6a2f",
			"PAPER": "ede3cc", "PAPER_AGED": "d9c8a6", "PAPER_EDGE": "a98f66", "PAPER_INK": "2b2118",
			"BRASS": "b08a45", "BRASS_DARK": "6f5326", "STEEL": "39404a", "STEEL_DARK": "262b32", "STEEL_LIGHT": "6a737f",
			"SILVER": "aeb8c4", "SILVER_LIGHT": "f1f5f9", "SILVER_DARK": "7c8794",
			"GASLIGHT": "f3b45f", "GASLIGHT_LIGHT": "ffd79b", "WAX_RED": "8e2a2a", "WAX_RED_LIGHT": "b84343", "RAIN_BLUE": "6e8291"
		}
		var actual := {
			"NIGHT_DEEP": ThemeTokens.NIGHT_DEEP, "NIGHT_PLUM": ThemeTokens.NIGHT_PLUM, "NIGHT_VELVET": ThemeTokens.NIGHT_VELVET,
			"GOLD": ThemeTokens.GOLD, "GOLD_LIGHT": ThemeTokens.GOLD_LIGHT, "GOLD_OLD": ThemeTokens.GOLD_OLD,
			"PAPER": ThemeTokens.PAPER, "PAPER_AGED": ThemeTokens.PAPER_AGED, "PAPER_EDGE": ThemeTokens.PAPER_EDGE, "PAPER_INK": ThemeTokens.PAPER_INK,
			"BRASS": ThemeTokens.BRASS, "BRASS_DARK": ThemeTokens.BRASS_DARK, "STEEL": ThemeTokens.STEEL, "STEEL_DARK": ThemeTokens.STEEL_DARK, "STEEL_LIGHT": ThemeTokens.STEEL_LIGHT,
			"SILVER": ThemeTokens.SILVER, "SILVER_LIGHT": ThemeTokens.SILVER_LIGHT, "SILVER_DARK": ThemeTokens.SILVER_DARK,
			"GASLIGHT": ThemeTokens.GASLIGHT, "GASLIGHT_LIGHT": ThemeTokens.GASLIGHT_LIGHT, "WAX_RED": ThemeTokens.WAX_RED, "WAX_RED_LIGHT": ThemeTokens.WAX_RED_LIGHT, "RAIN_BLUE": ThemeTokens.RAIN_BLUE
		}
		t.equal(actual.size(), 23, "23 required palette constants")
		for token: String in expected:
			var color: Color = actual[token]
			t.equal(color.to_html(false).to_lower(), expected[token], "%s hex" % token)
		t.equal(ThemeTokens.RAIN_BLUE, Color("#6E8291"), "rain blue is exact approved hex")
	)

	t.test("OFL fonts and license originals are bundled", func() -> void:
		var font_paths := [
			ThemeTokens.DISPLAY_FONT_EN_PATH, ThemeTokens.DISPLAY_FONT_ZH_PATH,
			ThemeTokens.HEADING_FONT_EN_PATH, ThemeTokens.BODY_FONT_EN_PATH, ThemeTokens.CJK_FONT_PATH
		]
		for path in font_paths:
			t.check(FileAccess.file_exists(path), "font exists: %s" % path)
			var bytes := FileAccess.get_file_as_bytes(path)
			t.check(bytes.size() > 100_000, "font has real payload: %s (%d bytes)" % [path, bytes.size()])
			t.check(bytes.size() >= 4 and bytes[0] == 0 and bytes[1] == 1 and bytes[2] == 0 and bytes[3] == 0, "TrueType magic: %s" % path)
		for license_path in [
			"res://assets/fonts/licenses/GrenzeGotisch-OFL.txt",
			"res://assets/fonts/licenses/IMFellEnglishSC-OFL.txt",
			"res://assets/fonts/licenses/IMFellEnglish-OFL.txt",
			"res://assets/fonts/licenses/NotoSerifSC-OFL.txt",
			"res://assets/fonts/licenses/ZCOOLXiaoWei-OFL.txt"
		]:
			t.check(FileAccess.file_exists(license_path), "license exists: %s" % license_path)
			var license_text := FileAccess.get_file_as_string(license_path)
			t.check(license_text.contains("SIL Open Font License"), "OFL text present: %s" % license_path)
		t.check(not FileAccess.file_exists("res://assets/fonts/Cinzel-Variable.ttf"), "removed Cinzel font is absent")
		t.check(not FileAccess.file_exists("res://assets/fonts/licenses/Cinzel-OFL.txt"), "removed Cinzel license is absent")
	)

	t.test("generated WAV assets load with expected durations", func() -> void:
		var expected := {
			"move.wav": 0.105, "push.wav": 0.190, "goal.wav": 0.460, "win.wav": 1.520,
			"ui.wav": 0.085, "error.wav": 0.220, "bgm_rain_waltz.wav": 16.0
		}
		for filename: String in expected:
			var path := "res://assets/audio/generated/" + filename
			t.check(FileAccess.file_exists(path), "wav exists: %s" % filename)
			var stream := load(path) as AudioStreamWAV
			t.check(stream != null, "wav imports as AudioStreamWAV: %s" % filename)
			if stream != null:
				t.check(absf(stream.get_length() - float(expected[filename])) < 0.01, "%s duration %.3fs" % [filename, stream.get_length()])
				t.equal(stream.mix_rate, 22050, "%s sample rate" % filename)
				t.equal(stream.stereo, false, "%s mono" % filename)
		t.check(FileAccess.file_exists("res://tools/generate_audio.py"), "audio forge source is committed")
	)

	t.test("self-drawn SVG and all four CanvasItem shaders exist", func() -> void:
		var paths := [
			ThemeTokens.UI_PARCHMENT_PANEL, ThemeTokens.UI_BRASS_NORMAL, ThemeTokens.UI_BRASS_HOVER, ThemeTokens.UI_BRASS_PRESSED, ThemeTokens.UI_BRASS_DISABLED,
			ThemeTokens.UI_POCKET_WATCH, ThemeTokens.UI_GEAR, ThemeTokens.UI_SILVER_MIRROR, ThemeTokens.UI_MAGNIFIER, ThemeTokens.UI_WAX_SEAL,
			ThemeTokens.BOARD_FLOOR, ThemeTokens.BOARD_WALL, ThemeTokens.BOARD_GOAL, ThemeTokens.BOARD_CRATE, ThemeTokens.BOARD_CRATE_SETTLED, ThemeTokens.BOARD_PLAYER,
			ThemeTokens.SHADER_PARCHMENT, ThemeTokens.SHADER_SILVER, ThemeTokens.SHADER_GASLAMP, ThemeTokens.SHADER_RAIN
		]
		for path in paths:
			t.check(ResourceLoader.exists(path), "resource exists: %s" % path)
		for shader_path in [ThemeTokens.SHADER_PARCHMENT, ThemeTokens.SHADER_SILVER, ThemeTokens.SHADER_GASLAMP, ThemeTokens.SHADER_RAIN]:
			var shader := load(shader_path) as Shader
			t.check(shader != null, "shader loads: %s" % shader_path)
			t.check(FileAccess.get_file_as_string(shader_path).contains("shader_type canvas_item"), "CanvasItem shader: %s" % shader_path)
	)

	t.test("global brass theme registers four button states and bundled fonts", func() -> void:
		var theme := UiTheme.build("zh_CN")
		t.check(theme.default_font != null, "default CJK font is set")
		for state in ["normal", "hover", "pressed", "disabled"]:
			var style := theme.get_stylebox(state, "Button")
			t.check(style is StyleBoxTexture, "button %s is an SVG nine-slice texture" % state)
		t.check(theme.get_font("font", "Button") != null, "button font is set")
		t.equal(theme.get_color("font_color", "Button"), ThemeTokens.PAPER_INK, "pressed-ink colour on brass")
	)

	t.test("InputMap is stored in project settings with arrows plus WASD", func() -> void:
		var expected := {
			"move_up": [KEY_UP, KEY_W], "move_down": [KEY_DOWN, KEY_S],
			"move_left": [KEY_LEFT, KEY_A], "move_right": [KEY_RIGHT, KEY_D],
			"undo_move": [KEY_Z], "restart_level": [KEY_R]
		}
		for action: String in expected:
			t.check(InputMap.has_action(action), "action exists: %s" % action)
			var actual_keys: Array[Key] = []
			for event in InputMap.action_get_events(action):
				if event is InputEventKey:
					actual_keys.append(event.physical_keycode)
			for key_code: Key in expected[action]:
				t.check(key_code in actual_keys, "%s includes physical key %s" % [action, OS.get_keycode_string(key_code)])
		var controller_source := FileAccess.get_file_as_string("res://scripts/presentation/gameplay_controller.gd")
		for raw_key in ["KEY_W", "KEY_A", "KEY_S", "KEY_D", "KEY_Z", "KEY_R", "KEY_UP", "KEY_DOWN", "KEY_LEFT", "KEY_RIGHT"]:
			t.check(not controller_source.contains(raw_key), "controller uses actions instead of %s" % raw_key)
	)

	t.test("all referenced interface keys exist in both translations", func() -> void:
		var translations: Dictionary = {}
		for locale_code in ["zh_CN", "en"]:
			var resource: Resource = load("res://locale/translations.%s.translation" % locale_code)
			t.check(resource is Translation, "translation resource loads: %s" % locale_code)
			if resource is Translation:
				translations[locale_code] = resource
		var token_regex := RegEx.new()
		token_regex.compile("\"([A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+)\"")
		var referenced: Dictionary = {}
		var files: Array[String] = []
		_collect_gd("res://scripts/ui", files)
		_collect_gd("res://scripts/presentation", files)
		_collect_gd("res://scripts/app", files)
		for path in files:
			var source := FileAccess.get_file_as_string(path)
			for match_item in token_regex.search_all(source):
				referenced[match_item.get_string(1)] = path
		t.check(referenced.size() >= 35, "localized key references discovered (%d)" % referenced.size())
		for key_name: String in referenced:
			for locale_code in ["zh_CN", "en"]:
				t.check(translations.has(locale_code), "locale loaded %s" % locale_code)
				if translations.has(locale_code):
					var message := String((translations[locale_code] as Translation).get_message(StringName(key_name)))
					t.check(not message.is_empty() and message != key_name, "%s has %s (%s)" % [locale_code, key_name, referenced[key_name]])
	)

	t.test("interface scripts contain no hard-coded visible Label text", func() -> void:
		var files: Array[String] = []
		_collect_gd("res://scripts/ui", files)
		_collect_gd("res://scripts/presentation", files)
		var literal_regex := RegEx.new()
		literal_regex.compile("\\.text\\s*=\\s*\"([^\"]+)\"")
		var offending: Array[String] = []
		for path in files:
			var source := FileAccess.get_file_as_string(path)
			for found in literal_regex.search_all(source):
				var literal := found.get_string(1)
				if literal.begins_with("%"):
					continue
				offending.append("%s -> %s" % [path, literal])
		t.equal(offending.size(), 0, "only localization lookups or format templates assign visible text: %s" % str(offending))
	)

	t.test("obsolete deep-sea flat palette is absent from product scripts", func() -> void:
		var files: Array[String] = []
		_collect_gd("res://scripts", files)
		var forbidden := ["#0B132B", "#2EC4B6", "#F4A261", "#EF476F", "bg_abyss", "cn_character", "npc_portrait"]
		for path in files:
			var source := FileAccess.get_file_as_string(path).to_upper()
			for token in forbidden:
				t.check(not source.contains(token.to_upper()), "no obsolete token %s in %s" % [token, path])
	)

	t.test("M2 spacing tokens and component content margins protect text from ornament", func() -> void:
		t.equal(ThemeTokens.SPACE_1, 4, "space 4")
		t.equal(ThemeTokens.SPACE_2, 8, "space 8")
		t.equal(ThemeTokens.SPACE_3, 16, "space 16")
		t.equal(ThemeTokens.SPACE_4, 24, "space 24")
		t.equal(ThemeTokens.SPACE_5, 32, "space 32")
		t.check(ThemeTokens.MIN_BODY_FONT_SIZE >= 14, "body text minimum at least 14")
		t.check(ThemeTokens.MIN_SECONDARY_FONT_SIZE >= 12, "secondary text minimum at least 12")
		var theme := UiTheme.build("en")
		for state in ["normal", "hover", "pressed", "disabled"]:
			var style := theme.get_stylebox(state, "Button")
			t.check(style.content_margin_left >= 24.0 and style.content_margin_right >= 24.0, "%s button horizontal padding >= 24 (%.1f / %.1f)" % [state, style.content_margin_left, style.content_margin_right])
			t.check(style.content_margin_top >= 12.0 and style.content_margin_bottom >= 12.0, "%s button vertical padding >= 12 (%.1f / %.1f)" % [state, style.content_margin_top, style.content_margin_bottom])
		for type_name in ["Panel", "PanelContainer"]:
			var paper := theme.get_stylebox("panel", type_name)
			t.check(paper.content_margin_left >= 24.0 and paper.content_margin_right >= 24.0 and paper.content_margin_top >= 24.0 and paper.content_margin_bottom >= 24.0, "%s four-side padding >= 24" % type_name)
		t.check(ResourceLoader.exists("res://scripts/ui/notebook_sheet.gd"), "reusable notebook sheet component exists")
		t.check(ResourceLoader.exists("res://scenes/ui/pause_overlay.tscn"), "pause overlay scene exists")
		t.equal(ThemeTokens.BUTTON_PAD_X, 40, "button horizontal content margin clears the brass rivet head")
	)

	t.test("M3 typography role tokens select approved fonts, weights and tracking", func() -> void:
		var weight_tag := TextServerManager.get_primary_interface().name_to_tag("wght")
		var display_en := UiTheme.font_display("en") as FontVariation
		t.check(display_en != null and display_en.base_font.resource_path == ThemeTokens.DISPLAY_FONT_EN_PATH, "English display uses Grenze Gotisch variable")
		t.equal(int(display_en.variation_opentype.get(weight_tag, 0)), 700, "Grenze display weight 700 Bold")
		t.equal(display_en.spacing_glyph, 1, "Grenze display tracking")
		var display_zh := UiTheme.font_display("zh_CN") as FontVariation
		t.check(display_zh != null and display_zh.base_font.resource_path == ThemeTokens.DISPLAY_FONT_ZH_PATH, "Chinese display uses ZCOOL XiaoWei")
		t.equal(display_zh.spacing_glyph, 3, "Chinese display title tracking about +0.05em at display sizes")
		t.check(display_zh.fallbacks.size() == 1, "ZCOOL has Noto fallback for missing glyphs")
		var heading_en := UiTheme.font_heading("en") as FontVariation
		t.check(heading_en.base_font.resource_path == ThemeTokens.HEADING_FONT_EN_PATH and heading_en.spacing_glyph == 1, "English heading/button uses IM Fell English SC with tracking")
		var button_en := UiTheme.font_button("en") as FontVariation
		t.check(button_en.base_font.resource_path == ThemeTokens.HEADING_FONT_EN_PATH, "English button role uses IM Fell English SC")
		var body_en := UiTheme.font_body("en") as FontVariation
		t.check(body_en.base_font.resource_path == ThemeTokens.BODY_FONT_EN_PATH and body_en.fallbacks.size() == 1, "English body uses IM Fell English with Noto fallback")
		var body_zh := UiTheme.font_body("zh_CN") as FontVariation
		t.check(body_zh.base_font.resource_path == ThemeTokens.CJK_FONT_PATH, "Chinese body uses bundled Noto Serif SC")
		t.equal(int(body_zh.variation_opentype.get(weight_tag, 0)), 500, "Chinese body Medium weight 500")
		var button_zh := UiTheme.font_button("zh_CN") as FontVariation
		t.equal(int(button_zh.variation_opentype.get(weight_tag, 0)), 600, "Chinese button SemiBold weight 600")
		var numeric := UiTheme.font_numeric() as FontVariation
		t.check(numeric.base_font.resource_path == ThemeTokens.CJK_FONT_PATH, "HUD numeric uses Noto Serif SC digits, never blackletter")
		t.equal(int(numeric.variation_opentype.get(weight_tag, 0)), 600, "numeric weight 600")
		t.equal(numeric.spacing_glyph, 1, "numeric tracking for HUD alignment")
		t.check(UiTheme.font_brand().base_font.resource_path == ThemeTokens.DISPLAY_FONT_EN_PATH, "Chinese decorative brand line uses approved blackletter")
		var active_files: Array[String] = []
		_collect_gd("res://scripts/ui", active_files)
		_collect_gd("res://scripts/presentation", active_files)
		active_files.append("res://assets/theme/theme_tokens.gd")
		for path in active_files:
			var source := FileAccess.get_file_as_string(path)
			t.check(not source.contains("Cinzel"), "removed Cinzel has no active source reference: %s" % path)
			t.check(not source.contains("heading_font_for") and not source.contains("cjk_font()"), "screens use role tokens only: %s" % path)
	)


func _collect_gd(root_path: String, output: Array[String]) -> void:
	var directory := DirAccess.open(root_path)
	if directory == null:
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if not entry.begins_with("."):
			var full_path := root_path.path_join(entry)
			if directory.current_is_dir():
				_collect_gd(full_path, output)
			elif entry.ends_with(".gd"):
				output.append(full_path)
		entry = directory.get_next()
	directory.list_dir_end()
