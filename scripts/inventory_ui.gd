extends CanvasLayer
## Touch-friendly inventory, crafting, shop and vendor panel.
const ICON_SCRIPT = preload("res://scripts/vector_icon.gd")
const LOC = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")
const ITEMS := [
 {"name":"MK-II Data-Stream Module","type":"Neural / Power","rarity":"EPIC","effect":"+15% processing speed\nUnlocks Level 3 hacking","color":Color("#46e9dc")},
 {"name":"Flux Cell","type":"Power Cell","rarity":"RARE","effect":"Restores 40 energy\nUsed in weapon crafting","color":Color("#49b9ff")},
 {"name":"Ghost Link","type":"Neural Implant","rarity":"RARE","effect":"+12% scan range\n+8% hack speed","color":Color("#9a82ff")},
 {"name":"BioGel Injector","type":"Consumable","rarity":"COMMON","effect":"Restores health\nQuick-use item","color":Color("#53d7a1")},
 {"name":"Signal Glass","type":"Crafting Material","rarity":"UNCOMMON","effect":"Neural-grade component\nUsed at a neural bench","color":Color("#52e6f4")},
 {"name":"Pulse Pistol","type":"Sidearm","rarity":"EPIC","effect":"Damage: 42\nAccuracy: 86\nFire rate: 5.2","color":Color("#d77cff")},
 {"name":"Reinforced Plate","type":"Armor Mod","rarity":"UNCOMMON","effect":"+18 armor\nTorso slot","color":Color("#6db9d9")},
 {"name":"Quantum Lattice","type":"Advanced Material","rarity":"LEGENDARY","effect":"Extremely rare\nEndgame crafting","color":Color("#ffcb68")}
]
var panel: Panel
var detail: Label
var selected := 0
var active_tab := "INVENTORY"
var inventory_open := false
var item_cards: Array[Button] = []
var tab_buttons: Dictionary = {}
var equipped_index := -1
var action_status: Label

func _ready() -> void:
	layer = 20
	_build()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UI_THEME.apply(root)
	add_child(root)
	var open_button := Button.new()
	open_button.text = LOC.t("INVENTORY")
	open_button.position = Vector2(18, 14)
	open_button.size = Vector2(170, 48)
	_style_button(open_button, true)
	_add_icon(open_button, "inventory", Vector2(10, 12), Vector2(24, 24))
	open_button.pressed.connect(_toggle)
	root.add_child(open_button)

	panel = Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 20
	panel.offset_top = 72
	panel.offset_right = -20
	panel.offset_bottom = -18
	panel.visible = false
	panel.add_theme_stylebox_override("panel", _panel_style())
	root.add_child(panel)

	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 10)
	panel.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	var heading := Label.new()
	heading.text = LOC.t("AFTERLIGHT  /  OPERATIVE LOADOUT")
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size", 20)
	heading.add_theme_color_override("font_color", Color("#b9fff5"))
	header.add_child(heading)
	var close := Button.new()
	close.text = ""
	close.custom_minimum_size = Vector2(48, 42)
	_style_button(close, false)
	_add_icon(close, "close", Vector2(12, 9), Vector2(24, 24))
	close.pressed.connect(_toggle)
	header.add_child(close)

	var tabs := HBoxContainer.new()
	layout.add_child(tabs)
	for tab in ["INVENTORY", "CRAFTING", "SHOP", "VENDOR"]:
		var b := Button.new()
		b.text = LOC.t(tab)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 42
		_style_button(b, tab == active_tab)
		b.pressed.connect(_set_tab.bind(tab))
		tabs.add_child(b)
		tab_buttons[tab] = b

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(body)

	var grid_panel := VBoxContainer.new()
	grid_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_panel.size_flags_stretch_ratio = 1.65
	body.add_child(grid_panel)
	var caption := Label.new()
	caption.text = LOC.t("EQUIPMENT & COMPONENTS     •     08 / 48")
	caption.add_theme_color_override("font_color", Color("#6eabb6"))
	grid_panel.add_child(caption)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid_panel.add_child(grid)
	item_cards.clear()
	for i in range(ITEMS.size()):
		var item: Dictionary = ITEMS[i]
		var card := Button.new()
		card.custom_minimum_size = Vector2(84, 76)
		card.text = "◇\n" + LOC.t(str(item.name).split(" ")[0])
		card.add_theme_font_size_override("font_size", 11)
		_add_icon(card, "signal", Vector2(30, 8), Vector2(24, 24))
		card.add_theme_color_override("font_color", item.color)
		card.add_theme_stylebox_override("normal", _item_style(item.color, false))
		card.add_theme_stylebox_override("hover", _item_style(item.color, true))
		card.pressed.connect(_select_item.bind(i))
		grid.add_child(card)
		item_cards.append(card)

	var info := VBoxContainer.new()
	info.custom_minimum_size.x = 220
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(info)
	var portrait := Panel.new()
	portrait.custom_minimum_size = Vector2(0, 112)
	portrait.add_theme_stylebox_override("panel", _panel_style())
	info.add_child(portrait)
	var avatar := Label.new()
	avatar.text = "◉\n" + LOC.t("NEURAL OPERATIVE")
	avatar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar.add_theme_color_override("font_color", Color("#6ff8e9"))
	portrait.add_child(avatar)
	var operative_icon := Control.new()
	operative_icon.set_script(ICON_SCRIPT)
	operative_icon.set("icon_name", "operative")
	operative_icon.position = Vector2(96, 8)
	operative_icon.size = Vector2(28, 28)
	portrait.add_child(operative_icon)
	detail = Label.new()
	detail.text = ""
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_theme_color_override("font_color", Color("#c7e9e9"))
	info.add_child(detail)
	var equip := Button.new()
	equip.text = LOC.t("EQUIP / USE")
	equip.custom_minimum_size.y = 44
	_style_button(equip, true)
	equip.pressed.connect(_equip_selected)
	info.add_child(equip)
	action_status = Label.new()
	action_status.text = LOC.t("Choose an item to inspect it.")
	action_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action_status.add_theme_color_override("font_color", Color("#79b5b8"))
	info.add_child(action_status)
	_select_item(0)

	var footer := Label.new()
	footer.text = LOC.t("LV 18     HP 450 / 450     EN 210 / 210     TECH 42     CREDITS  12,480")
	footer.add_theme_color_override("font_color", Color("#5fe6d9"))
	layout.add_child(footer)

func _toggle() -> void:
	inventory_open = not inventory_open
	if inventory_open:
		panel.visible = true
		panel.modulate.a = 0.0
		panel.scale = Vector2(0.975, 0.975)
		panel.pivot_offset = panel.size * 0.5
		var tween := create_tween().set_parallel(true)
		tween.tween_property(panel, "modulate:a", 1.0, 0.18)
		tween.tween_property(panel, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		var tween := create_tween()
		tween.tween_property(panel, "modulate:a", 0.0, 0.14)
		tween.tween_callback(func(): panel.visible = false)

func _set_tab(tab: String) -> void:
	active_tab = tab
	for key in tab_buttons:
		_style_button(tab_buttons[key], key == tab)
	if tab == "CRAFTING":
		detail.text = LOC.t("CRAFTING BENCH\n\nChoose a blueprint to preview its materials and output.\n\nFIELD PATCH\n2 BioGel + 1 Conductive Fiber\n\nPULSE CELL\n1 Flux Cell + 3 Conductive Fiber + 1 Signal Glass")
	elif tab == "SHOP":
		detail.text = LOC.t("BLACK MARKET\n\nRotating stock\nWeapon mods\nMedical supplies\nBlueprints")
	elif tab == "VENDOR":
		detail.text = LOC.t("IVO SATO  /  FIXER\n\nSell recovered components, trade district intel and unlock rare stock through reputation.")
	else:
		_select_item(selected)
		return
	action_status.text = LOC.t("Preview only — transactions will be enabled with the campaign economy.")

func _select_item(index: int) -> void:
	selected = clampi(index, 0, ITEMS.size() - 1)
	var item: Dictionary = ITEMS[selected]
	for i in range(item_cards.size()):
		var card_item: Dictionary = ITEMS[i]
		item_cards[i].add_theme_stylebox_override("normal", _item_style(card_item.color, i == selected))
	detail.text = LOC.t(str(item.name).to_upper()) + "\n" + LOC.t(str(item.rarity)) + "  /  " + LOC.t(str(item.type)) + "\n\n" + LOC.t(str(item.effect)) + "\n\n" + LOC.t("VALUE: 240 CR") + "\n" + LOC.t("STACK: 01")
	if action_status:
		action_status.text = LOC.t("ACTIVE LOADOUT") if equipped_index == selected else LOC.t("Select EQUIP / USE to set this as your active loadout.")

func _equip_selected() -> void:
	if active_tab != "INVENTORY":
		action_status.text = LOC.t("This section is a preview in the current prototype.")
		return
	equipped_index = selected
	action_status.text = LOC.t("ACTIVE LOADOUT") + ": " + LOC.t(str(ITEMS[selected].name))

func _style_button(button: Button, active: bool) -> void:
	button.add_theme_color_override("font_color", Color("#c8fff7") if active else Color("#78aab4"))
	button.add_theme_stylebox_override("normal", _item_style(Color("#35daca"), active))
	button.add_theme_stylebox_override("hover", _item_style(Color("#75fff0"), true))
	button.add_theme_font_size_override("font_size", 13)

func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.018, 0.055, 0.075, 0.97)
	s.border_color = Color("#237d83")
	s.set_border_width_all(2)
	s.set_corner_radius_all(12)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func _item_style(accent: Color, active: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.035, 0.105, 0.13, 0.98) if active else Color(0.025, 0.075, 0.095, 0.98)
	s.border_color = accent if active else Color("#24535d")
	s.set_border_width_all(2 if active else 1)
	s.set_corner_radius_all(8)
	return s

func _add_icon(parent: Control, name: String, at: Vector2, dimensions: Vector2) -> void:
	var icon := Control.new()
	icon.set_script(ICON_SCRIPT)
	icon.set("icon_name", name)
	icon.position = at
	icon.size = dimensions
	parent.add_child(icon)
