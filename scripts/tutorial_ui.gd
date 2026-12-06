extends CanvasLayer
## First-run, replayable touch tutorial for AFTERLIGHT.
const UI_THEME = preload("res://scripts/ui_theme.gd")
const SAVE_PATH := "user://afterlight_progress.cfg"
const STEPS := [
	{"title":"WELCOME TO SECTOR 07","body":"You are exploring the Silent District. Your goal is to restore the signal by finding all six fragments.","hint":"There is no timer. Explore at your own pace."},
	{"title":"MOVE THROUGH THE CITY","body":"Drag the virtual movement stick in the lower corner to move. You can change its side in Settings → Controls.","hint":"Stay inside the city boundaries."},
	{"title":"FIND SIGNAL FRAGMENTS","body":"Look for glowing cyan diamonds scattered around the district. Move close to a fragment to collect it.","hint":"The counter at the top shows your progress: 0 / 6."},
	{"title":"USE YOUR PULSE DASH","body":"Tap the DASH control to make a short burst of movement. It has a brief cooldown.","hint":"The circular ring shows when it is ready again."},
	{"title":"RESTORE THE SIGNAL","body":"Collect all six fragments to complete the objective. Then tap the screen to explore a fresh district.","hint":"You can open this guide again from the HELP button."}
]
var step := 0
var card: Panel
var title_label: Label
var body_label: Label
var hint_label: Label
var progress_label: Label
var back_button: Button
var next_button: Button
var game: Node

func _ready() -> void:
	layer = 50
	game = get_parent()
	_build()
	var progress := ConfigFile.new()
	if progress.load(SAVE_PATH) != OK or not bool(progress.get_value("tutorial", "completed", false)):
		open_tutorial()
	else:
		_add_help_button()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI_THEME.apply(root)
	add_child(root)
	var help := Button.new()
	help.text = "?"
	help.position = Vector2(18, 14)
	help.custom_minimum_size = Vector2(46, 42)
	help.add_theme_font_size_override("font_size", 22)
	help.pressed.connect(open_tutorial)
	root.add_child(help)
	card = Panel.new()
	card.anchor_left = 0.5
	card.anchor_top = 0.5
	card.anchor_right = 0.5
	card.anchor_bottom = 0.5
	card.offset_left = -220
	card.offset_top = -145
	card.offset_right = 220
	card.offset_bottom = 145
	card.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#071522")
	style.border_color = Color("#38cfc2")
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 18
	card.add_theme_stylebox_override("panel", style)
	root.add_child(card)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.add_theme_constant_override("separation", 12)
	column.offset_left = 22
	column.offset_top = 20
	column.offset_right = -22
	column.offset_bottom = -18
	card.add_child(column)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 21)
	title_label.add_theme_color_override("font_color", Color("#bafff4"))
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title_label)
	progress_label = Label.new()
	progress_label.add_theme_color_override("font_color", Color("#53e2d2"))
	column.add_child(progress_label)
	body_label = Label.new()
	body_label.custom_minimum_size.y = 90
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_font_size_override("font_size", 16)
	body_label.add_theme_color_override("font_color", Color("#d0e7e8"))
	column.add_child(body_label)
	hint_label = Label.new()
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.add_theme_color_override("font_color", Color("#82aeb7"))
	column.add_child(hint_label)
	var buttons := HBoxContainer.new()
	buttons.add_spacer(false)
	back_button = Button.new()
	back_button.text = "BACK"
	back_button.pressed.connect(_previous)
	buttons.add_child(back_button)
	var skip := Button.new()
	skip.text = "SKIP"
	skip.pressed.connect(_finish)
	buttons.add_child(skip)
	next_button = Button.new()
	next_button.text = "NEXT"
	next_button.pressed.connect(_next)
	buttons.add_child(next_button)
	column.add_child(buttons)

func _add_help_button() -> void:
	# The question-mark control remains available after the first-run guide.
	pass

func open_tutorial() -> void:
	step = 0
	card.visible = true
	if is_instance_valid(game):
		game.set("tutorial_open", true)
	_update_step()

func _update_step() -> void:
	var data: Dictionary = STEPS[step]
	title_label.text = str(data.title)
	body_label.text = str(data.body)
	hint_label.text = str(data.hint)
	progress_label.text = "FIELD GUIDE  /  %02d OF %02d" % [step + 1, STEPS.size()]
	back_button.disabled = step == 0
	next_button.text = "START EXPLORING" if step == STEPS.size() - 1 else "NEXT"

func _previous() -> void:
	step = maxi(0, step - 1)
	_update_step()

func _next() -> void:
	if step >= STEPS.size() - 1:
		_finish()
	else:
		step += 1
		_update_step()

func _finish() -> void:
	var progress := ConfigFile.new()
	progress.set_value("tutorial", "completed", true)
	progress.save(SAVE_PATH)
	card.visible = false
	if is_instance_valid(game):
		game.set("tutorial_open", false)
