extends CanvasLayer
## Brief welcome greeting shown once each time the game is launched.
const ICON_SCRIPT = preload("res://scripts/vector_icon.gd")
const LOC = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")
var card: Panel
var visible_for := 3.8

func _ready() -> void:
	layer = 40
	_build()
	_show_intro()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI_THEME.apply(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	card = Panel.new()
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 0.0
	card.anchor_bottom = 0.0
	card.offset_left = -235
	card.offset_right = 235
	card.offset_top = 76
	card.offset_bottom = 190
	card.modulate.a = 0.0
	card.add_theme_stylebox_override("panel", _card_style())
	root.add_child(card)
	var emblem := Control.new()
	emblem.set_script(ICON_SCRIPT)
	emblem.set("icon_name", "signal")
	emblem.set("icon_color", Color("#7dfff0"))
	emblem.position = Vector2(22, 35)
	emblem.size = Vector2(42, 42)
	card.add_child(emblem)
	var title := Label.new()
	title.text = LOC.t("ПРИВЕТСТВУЕМ ВАС!")
	title.position = Vector2(78, 20)
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color("#cafff8"))
	card.add_child(title)
	var subtitle := Label.new()
	subtitle.text = LOC.t("Хорошей игры!")
	subtitle.position = Vector2(78, 55)
	subtitle.add_theme_font_size_override("font_size", 23)
	subtitle.add_theme_color_override("font_color", Color("#70e9dc"))
	card.add_child(subtitle)
	var line := ColorRect.new()
	line.position = Vector2(78, 91)
	line.size = Vector2(330, 2)
	line.color = Color(0.25, 0.9, 0.83, 0.35)
	card.add_child(line)

func _show_intro() -> void:
	var intro := create_tween()
	intro.tween_property(card, "modulate:a", 1.0, 0.35)
	intro.parallel().tween_property(card, "position:y", 76.0, 0.45).from(60.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(visible_for).timeout
	if not is_instance_valid(card):
		return
	var outro := create_tween()
	outro.tween_property(card, "modulate:a", 0.0, 0.35)
	outro.tween_callback(queue_free)

func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.012, 0.045, 0.065, 0.96)
	style.border_color = Color("#2a9c99")
	style.set_border_width_all(1)
	style.set_corner_radius_all(16)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	style.shadow_size = 12
	return style
