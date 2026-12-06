extends CanvasLayer
## Persistent mobile settings for audio, display, controls and HUD.
const SAVE_PATH := "user://afterlight_settings.cfg"
const ACCENT := Color("#53e2d2")
const ICON_SCRIPT = preload("res://scripts/vector_icon.gd")
const LOC = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")
var config := ConfigFile.new()
var panel: Panel
var root_control: Control
var settings_open := false
var active_page := "AUDIO"
var page_body: VBoxContainer
var heading_label: Label
var footer_label: Label
var page_buttons: Dictionary = {}
var master_slider: HSlider
var music_slider: HSlider
var sfx_slider: HSlider
var fps_option: OptionButton
var quality_option: OptionButton
var hud_slider: HSlider
var handed_option: OptionButton
var touch_size_slider: HSlider
var touch_opacity_slider: HSlider
var hud_scale_slider: HSlider
var shake_toggle: CheckButton
var particles_toggle: CheckButton
var remap_label: Label

func _ready() -> void:
	layer = 30
	_load_settings()
	_ensure_audio_buses()
	_apply_all()
	_build()

func _load_settings() -> void:
	var err := config.load(SAVE_PATH)
	if err != OK:
		config.set_value("audio", "master", 0.85)
		config.set_value("audio", "music", 0.65)
		config.set_value("audio", "sfx", 0.8)
		config.set_value("display", "fps", 60)
		config.set_value("display", "quality", "Balanced")
		config.set_value("display", "screen_shake", true)
		config.set_value("display", "particles", true)
		config.set_value("interface", "hud_scale", 1.0)
		config.set_value("controls", "handedness", "Left")
		_save_settings()
	if not config.has_section_key("interface", "language"):
		config.set_value("interface", "language", "ru")
		_save_settings()

func _save_settings() -> void:
	config.save(SAVE_PATH)

func _ensure_audio_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")

func _apply_all() -> void:
	LOC.set_language(str(config.get_value("interface", "language", "ru")))
	var fps := int(config.get_value("display", "fps", 60))
	Engine.max_fps = fps
	var quality := str(config.get_value("display", "quality", "Balanced"))
	# Compatibility renderer keeps the visual pipeline stable across Android GPUs.
	RenderingServer.set_default_clear_color(Color("#080f20"))
	_apply_volume("Master", float(config.get_value("audio", "master", 0.85)))
	_apply_volume("Music", float(config.get_value("audio", "music", 0.65)))
	_apply_volume("SFX", float(config.get_value("audio", "sfx", 0.8)))
	var hud_scale := float(config.get_value("interface", "hud_scale", 1.0))
	var game := get_parent()
	if is_instance_valid(game):
		game.set("hud_scale", hud_scale)
		game.set("visual_quality", quality)
		game.set("atmospheric_particles", bool(config.get_value("display", "particles", true)))
		game.set("screen_shake_enabled", bool(config.get_value("display", "screen_shake", true)))
		game.set("joystick_on_right", str(config.get_value("controls", "handedness", "Left")) == "Right")
		game.set("touch_button_scale", float(config.get_value("controls", "button_scale", 1.0)))
		game.set("touch_button_opacity", float(config.get_value("controls", "button_opacity", 0.8)))

func _apply_volume(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_mute(idx, value <= 0.001)
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(value, 0.001)))

func _build() -> void:
	root_control = Control.new()
	root_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI_THEME.apply(root_control)
	add_child(root_control)

	var open_button := Button.new()
	open_button.text = ""
	open_button.tooltip_text = "Settings"
	open_button.position = Vector2(-66, 14)
	open_button.anchor_left = 1.0
	open_button.anchor_right = 1.0
	open_button.size = Vector2(50, 46)
	_style_button(open_button, true)
	_add_icon(open_button, "settings", Vector2(13, 11), Vector2(24, 24))
	open_button.pressed.connect(_toggle)
	root_control.add_child(open_button)

	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 46
	panel.offset_top = 34
	panel.offset_right = -46
	panel.offset_bottom = -34
	panel.visible = false
	panel.modulate.a = 0.0
	panel.add_theme_stylebox_override("panel", _panel_style())
	root_control.add_child(panel)

	var outer := VBoxContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("separation", 12)
	panel.add_child(outer)

	var header := HBoxContainer.new()
	outer.add_child(header)
	var heading := Label.new()
	heading.text = LOC.t("SYSTEM SETTINGS")
	heading_label = heading
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", Color("#c7fff8"))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	var close := Button.new()
	close.text = ""
	close.custom_minimum_size = Vector2(48, 42)
	_style_button(close, false)
	_add_icon(close, "close", Vector2(12, 9), Vector2(24, 24))
	close.pressed.connect(_toggle)
	header.add_child(close)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(content)

	var nav := VBoxContainer.new()
	nav.custom_minimum_size.x = 150
	content.add_child(nav)
	for page in ["AUDIO", "DISPLAY", "INTERFACE", "CONTROLS"]:
		var b := Button.new()
		b.text = LOC.t(page)
		b.custom_minimum_size.y = 46
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(b, page == active_page)
		var page_icon: String = str({"AUDIO":"audio", "DISPLAY":"display", "INTERFACE":"interface", "CONTROLS":"controls"}[page])
		_add_icon(b, page_icon, Vector2(10, 11), Vector2(24, 24))
		b.pressed.connect(_show_page.bind(page))
		nav.add_child(b)
		page_buttons[page] = b

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(scroll)
	page_body = VBoxContainer.new()
	page_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_body.add_theme_constant_override("separation", 12)
	scroll.add_child(page_body)
	_show_page(active_page)
	_apply_all()

	var footer := Label.new()
	footer.text = LOC.t("Changes save automatically  •  AFTERLIGHT DEVICE PROFILE")
	footer_label = footer
	footer.add_theme_color_override("font_color", Color("#648f9a"))
	outer.add_child(footer)

func _show_page(page: String) -> void:
	active_page = page
	for key in page_buttons:
		_style_button(page_buttons[key], key == page)
	for child in page_body.get_children():
		child.queue_free()
	match page:
		"AUDIO":
			_add_heading("AUDIO MIXER")
			master_slider = _add_slider("Master volume", "audio", "master", 0.0, 1.0, 0.01)
			music_slider = _add_slider("Music volume", "audio", "music", 0.0, 1.0, 0.01)
			sfx_slider = _add_slider("Sound effects", "audio", "sfx", 0.0, 1.0, 0.01)
			_add_note("Music and SFX have separate mixer buses. Master volume controls the full game.")
		"DISPLAY":
			_add_heading("GRAPHICS & PERFORMANCE")
			quality_option = _add_option("Visual quality", ["Battery Saver", "Balanced", "High", "Ultra"], "display", "quality")
			fps_option = _add_option("Frame-rate limit", ["30 FPS", "60 FPS", "90 FPS", "120 FPS", "Unlimited"], "display", "fps")
			_add_note("Higher frame-rate limits increase power use and heat. The device may still render below the selected limit.")
			shake_toggle = _add_toggle("Screen shake", "display", "screen_shake")
			particles_toggle = _add_toggle("Atmospheric particles", "display", "particles")
		"INTERFACE":
			_add_heading("HUD & READABILITY")
			_add_language_option()
			hud_scale_slider = _add_slider("Interface scale", "interface", "hud_scale", 0.8, 1.3, 0.05)
			_add_note("HUD scale is saved here. Individual panels can opt into this scale as their layouts are connected.")
			_add_note("Recommended touch target: 48 dp or larger.")
		"CONTROLS":
			_add_heading("TOUCH CONTROLS")
			handed_option = _add_option("Movement stick side", ["Left", "Right"], "controls", "handedness")
			touch_size_slider = _add_slider("Touch button size", "controls", "button_scale", 0.8, 1.3, 0.05)
			touch_opacity_slider = _add_slider("Touch button opacity", "controls", "button_opacity", 0.4, 1.0, 0.05)
			_add_note("Button size and opacity update the on-screen controls immediately. The movement stick can be placed on either side.")
			remap_label = Label.new()
			remap_label.text = LOC.t("DESKTOP TEST KEYS")
			remap_label.add_theme_color_override("font_color", Color("#77b7bf"))
			page_body.add_child(remap_label)
			for action in ["ui_up", "ui_down", "ui_left", "ui_right"]:
				_add_note(action.replace("ui_", "").capitalize() + ": " + _get_action_key(action))

func _add_language_option() -> void:
	var row := HBoxContainer.new()
	page_body.add_child(row)
	var title := Label.new()
	title.text = LOC.t("Language")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#c4e7e8"))
	row.add_child(title)
	var option := OptionButton.new()
	option.custom_minimum_size = Vector2(160, 42)
	var labels := ["Русский", "English", "中文", "Сиксевен", "Мелстройность"]
	var ids := ["ru", "en", "zh", "sixseven", "melstroy"]
	for label in labels:
		option.add_item(label)
	option.select(maxi(0, ids.find(str(config.get_value("interface", "language", "ru")))))
	option.item_selected.connect(func(index: int):
		config.set_value("interface", "language", ids[index])
		_save_settings()
		_apply_all()
		heading_label.text = LOC.t("SYSTEM SETTINGS")
		footer_label.text = LOC.t("Changes save automatically  •  AFTERLIGHT DEVICE PROFILE")
		for page in page_buttons:
			page_buttons[page].text = LOC.t(page)
		_show_page(active_page)
	)
	row.add_child(option)

func _add_heading(value: String) -> void:
	var label := Label.new()
	label.text = LOC.t(value)
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", ACCENT)
	page_body.add_child(label)

func _add_note(value: String) -> void:
	var label := Label.new()
	label.text = LOC.t(value)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("#8db2bb"))
	page_body.add_child(label)

func _add_slider(caption: String, section: String, key: String, low: float, high: float, step: float) -> HSlider:
	var row := VBoxContainer.new()
	page_body.add_child(row)
	var top := HBoxContainer.new()
	row.add_child(top)
	var title := Label.new()
	title.text = LOC.t(caption)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#c4e7e8"))
	top.add_child(title)
	var value_label := Label.new()
	value_label.add_theme_color_override("font_color", ACCENT)
	top.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 28
	slider.value = float(config.get_value(section, key, 1.0))
	value_label.text = LOC.t(str(roundf(slider.value * 100.0)) + "%")
	slider.value_changed.connect(func(value: float):
		config.set_value(section, key, value)
		value_label.text = LOC.t(str(roundf(value * 100.0)) + "%")
		_save_settings()
		_apply_all()
	)
	row.add_child(slider)
	return slider

func _add_option(caption: String, options: Array, section: String, key: String) -> OptionButton:
	var row := HBoxContainer.new()
	page_body.add_child(row)
	var title := Label.new()
	title.text = LOC.t(caption)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#c4e7e8"))
	row.add_child(title)
	var option := OptionButton.new()
	option.custom_minimum_size = Vector2(160, 42)
	for item in options:
		option.add_item(LOC.t(str(item)))
	var current = config.get_value(section, key, options[0])
	var selected_index := 0
	if key == "fps":
		var fps_values := [30, 60, 90, 120, 0]
		selected_index = fps_values.find(int(current))
	else:
		selected_index = options.find(current)
	option.select(maxi(0, selected_index))
	option.item_selected.connect(func(index: int):
		var value = options[index]
		if key == "fps":
			var fps_values := [30, 60, 90, 120, 0]
			value = fps_values[index]
		config.set_value(section, key, value)
		_save_settings()
		_apply_all()
	)
	row.add_child(option)
	return option

func _add_toggle(caption: String, section: String, key: String) -> CheckButton:
	var row := HBoxContainer.new()
	page_body.add_child(row)
	var title := Label.new()
	title.text = LOC.t(caption)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#c4e7e8"))
	row.add_child(title)
	var toggle := CheckButton.new()
	toggle.button_pressed = bool(config.get_value(section, key, true))
	toggle.toggled.connect(func(value: bool):
		config.set_value(section, key, value)
		_save_settings()
		_apply_all()
	)
	row.add_child(toggle)
	return toggle

func _get_action_key(action: String) -> String:
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return "Not assigned"
	var event: InputEvent = events[0]
	if event is InputEventKey:
		return OS.get_keycode_string(event.physical_keycode if event.physical_keycode != 0 else event.keycode)
	return event.as_text()

func _toggle() -> void:
	settings_open = not settings_open
	if settings_open:
		panel.visible = true
		panel.scale = Vector2(0.97, 0.97)
		panel.pivot_offset = panel.size * 0.5
		var tween := create_tween().set_parallel(true)
		tween.tween_property(panel, "modulate:a", 1.0, 0.18)
		tween.tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		var tween := create_tween()
		tween.tween_property(panel, "modulate:a", 0.0, 0.14)
		tween.tween_callback(func(): panel.visible = false)

func _style_button(button: Button, active: bool) -> void:
	button.add_theme_color_override("font_color", Color("#c8fff7") if active else Color("#78aab4"))
	button.add_theme_stylebox_override("normal", _button_style(active))
	button.add_theme_stylebox_override("hover", _button_style(true))
	button.add_theme_font_size_override("font_size", 13)

func _button_style(active: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.035, 0.13, 0.15, 0.98) if active else Color(0.025, 0.075, 0.095, 0.98)
	s.border_color = ACCENT if active else Color("#24535d")
	s.set_border_width_all(2 if active else 1)
	s.set_corner_radius_all(8)
	return s

func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.012, 0.035, 0.052, 0.985)
	s.border_color = Color("#237d83")
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	return s

func _add_icon(parent: Control, name: String, at: Vector2, dimensions: Vector2) -> void:
	var icon := Control.new()
	icon.set_script(ICON_SCRIPT)
	icon.set("icon_name", name)
	icon.position = at
	icon.size = dimensions
	parent.add_child(icon)
