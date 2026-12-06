extends Node2D

const LOC = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")

const WORLD_SIZE := Vector2(960.0, 540.0)
const TARGET_SHARDS := 6
const PLAYER_SPEED := 245.0
const JOYSTICK_RADIUS := 66.0

var player := Vector2(480.0, 285.0)
var shards: Array[Vector2] = []
var collected := 0
var move_input := Vector2.ZERO
var joystick_origin := Vector2.ZERO
var joystick_pos := Vector2.ZERO
var joystick_active := false
var dash_cooldown := 0.0
var pulse_time := 0.0
var elapsed := 0.0
var won := false
var buildings: Array[Rect2] = []
var stars: Array[Vector2] = []
var rng := RandomNumberGenerator.new()
var joystick_on_right := false
var visual_quality := "Balanced"
var atmospheric_particles := true
var screen_shake_enabled := true
var touch_button_scale := 1.0
var touch_button_opacity := 0.8
var hud_scale := 1.0
var tutorial_open := false

func _ready() -> void:
	var saved_settings := ConfigFile.new()
	if saved_settings.load("user://afterlight_settings.cfg") == OK:
		LOC.set_language(str(saved_settings.get_value("interface", "language", "ru")))
	rng.randomize()
	var inventory := CanvasLayer.new()
	inventory.set_script(preload("res://scripts/inventory_ui.gd"))
	add_child(inventory)
	var settings := CanvasLayer.new()
	settings.set_script(preload("res://scripts/settings_ui.gd"))
	add_child(settings)
	var welcome := CanvasLayer.new()
	welcome.set_script(preload("res://scripts/welcome_ui.gd"))
	add_child(welcome)
	var tutorial := CanvasLayer.new()
	tutorial.set_script(preload("res://scripts/tutorial_ui.gd"))
	add_child(tutorial)
	_make_city()
	_spawn_shards()

func _make_city() -> void:
	buildings.clear()
	stars.clear()
	for i in range(34):
		var w := rng.randf_range(42.0, 112.0)
		var h := rng.randf_range(34.0, 92.0)
		var x := rng.randf_range(18.0, WORLD_SIZE.x - w - 18.0)
		var y := rng.randf_range(18.0, WORLD_SIZE.y - h - 18.0)
		var rect := Rect2(x, y, w, h)
		if rect.grow(18.0).has_point(player):
			continue
		buildings.append(rect)
	for i in range(90):
		stars.append(Vector2(rng.randf_range(0, WORLD_SIZE.x), rng.randf_range(0, WORLD_SIZE.y)))

func _spawn_shards() -> void:
	shards.clear()
	for i in range(TARGET_SHARDS):
		var point := Vector2.ZERO
		var valid := false
		for attempt in range(80):
			point = Vector2(rng.randf_range(90, 870), rng.randf_range(90, 450))
			valid = point.distance_to(player) > 125.0
			for b in buildings:
				if b.grow(22.0).has_point(point):
					valid = false
					break
			if valid:
				break
		shards.append(point)

func _process(delta: float) -> void:
	elapsed += delta
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	pulse_time = maxf(0.0, pulse_time - delta)
	if not won and not tutorial_open:
		var direction := move_input
		if Input.is_action_pressed("ui_left"):
			direction.x -= 1.0
		if Input.is_action_pressed("ui_right"):
			direction.x += 1.0
		if Input.is_action_pressed("ui_up"):
			direction.y -= 1.0
		if Input.is_action_pressed("ui_down"):
			direction.y += 1.0
		if direction.length() > 1.0:
			direction = direction.normalized()
		player += direction * PLAYER_SPEED * delta
		player.x = clampf(player.x, 34.0, WORLD_SIZE.x - 34.0)
		player.y = clampf(player.y, 70.0, WORLD_SIZE.y - 36.0)
		for i in range(shards.size() - 1, -1, -1):
			if player.distance_to(shards[i]) < 28.0:
				shards.remove_at(i)
				collected += 1
				pulse_time = 0.38
				if collected >= TARGET_SHARDS:
					won = true
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var p := _to_world(event.position)
		if event.pressed:
			if won:
				_restart()
			elif _is_joystick_zone(p):
				joystick_active = true
				joystick_origin = p
				joystick_pos = p
				_update_joystick(p)
			else:
				_dash()
		else:
			joystick_active = false
			move_input = Vector2.ZERO
	elif event is InputEventScreenDrag and joystick_active:
		_update_joystick(_to_world(event.position))
	elif event is InputEventMouseButton:
		if event.pressed:
			var p := _to_world(event.position)
			if won:
				_restart()
			elif _is_joystick_zone(p):
				joystick_active = true
				joystick_origin = p
				joystick_pos = p
				_update_joystick(p)
			else:
				_dash()
		else:
			joystick_active = false
			move_input = Vector2.ZERO
	elif event is InputEventMouseMotion and joystick_active and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_joystick(_to_world(event.position))

func _is_joystick_zone(p: Vector2) -> bool:
	return p.x > WORLD_SIZE.x * 0.52 and p.y > WORLD_SIZE.y * 0.48 if joystick_on_right else p.x < WORLD_SIZE.x * 0.48 and p.y > WORLD_SIZE.y * 0.48

func _to_world(p: Vector2) -> Vector2:
	var size := get_viewport_rect().size
	return Vector2(p.x * WORLD_SIZE.x / size.x, p.y * WORLD_SIZE.y / size.y)

func _update_joystick(p: Vector2) -> void:
	var offset := p - joystick_origin
	if offset.length() > JOYSTICK_RADIUS:
		offset = offset.normalized() * JOYSTICK_RADIUS
	joystick_pos = joystick_origin + offset
	move_input = offset / JOYSTICK_RADIUS

func _dash() -> void:
	if dash_cooldown > 0.0 or won:
		return
	var direction := move_input
	if direction.length() < 0.1:
		direction = Vector2.RIGHT.rotated(elapsed * 0.8)
	player += direction.normalized() * 92.0
	player.x = clampf(player.x, 34.0, WORLD_SIZE.x - 34.0)
	player.y = clampf(player.y, 70.0, WORLD_SIZE.y - 36.0)
	dash_cooldown = 1.15
	pulse_time = 0.28

func _restart() -> void:
	player = Vector2(480.0, 285.0)
	collected = 0
	won = false
	elapsed = 0.0
	dash_cooldown = 0.0
	move_input = Vector2.ZERO
	joystick_active = false
	_make_city()
	_spawn_shards()

func _draw() -> void:
	var size := get_viewport_rect().size
	var sx := size.x / WORLD_SIZE.x
	var sy := size.y / WORLD_SIZE.y
	var shake := Vector2.ZERO
	if screen_shake_enabled and pulse_time > 0.18:
		shake = Vector2(sin(elapsed * 75.0), cos(elapsed * 61.0)) * 1.8
	draw_set_transform(shake, 0.0, Vector2(sx, sy))
	_draw_city()
	_draw_shards()
	_draw_player()
	var hud_offset := Vector2(480.0, 270.0) * (1.0 - hud_scale)
	draw_set_transform(shake + hud_offset, 0.0, Vector2(sx * hud_scale, sy * hud_scale))
	_draw_hud()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_city() -> void:
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color("#080f20"))
	for i in range(0, 960, 48):
		draw_line(Vector2(i, 0), Vector2(i, 540), Color(0.13, 0.23, 0.34, 0.12), 1.0)
	for i in range(0, 540, 48):
		draw_line(Vector2(0, i), Vector2(960, i), Color(0.13, 0.23, 0.34, 0.12), 1.0)
	draw_rect(Rect2(0, 250, 960, 44), Color("#101d30"))
	draw_rect(Rect2(0, 270, 960, 3), Color(0.12, 0.68, 0.76, 0.18))
	var star_limit := 20 if visual_quality == "Battery Saver" else 45 if visual_quality == "Balanced" else stars.size()
	if atmospheric_particles:
		for i in range(mini(stars.size(), star_limit)):
			var p: Vector2 = stars[i]
			var twinkle := 0.25 + 0.25 * sin(elapsed * 1.4 + i)
			draw_circle(p, 1.0 + fmod(float(i), 2.0), Color(0.45, 0.72, 0.92, twinkle))
	for i in range(buildings.size()):
		var b := buildings[i]
		draw_rect(b.grow(5.0), Color(0.02, 0.05, 0.10, 0.7))
		draw_rect(b, Color("#111d30"))
		draw_rect(Rect2(b.position + Vector2(5, 5), Vector2(b.size.x - 10, 3)), Color(0.16, 0.35, 0.46, 0.5))
		for wx in range(int(b.position.x + 9), int(b.end.x - 7), 15):
			for wy in range(int(b.position.y + 13), int(b.end.y - 7), 17):
				var lit := fmod(float(wx * 3 + wy * 7 + i), 5.0) < 1.0
				if lit:
					draw_rect(Rect2(wx, wy, 4, 5), Color(0.15, 0.67, 0.75, 0.55))
	draw_rect(Rect2(0, 0, 960, 62), Color(0.015, 0.025, 0.05, 0.92))
	draw_line(Vector2(0, 62), Vector2(960, 62), Color(0.2, 0.72, 0.82, 0.25), 1.0)
	if atmospheric_particles and visual_quality != "Battery Saver":
		var scan_y := fmod(elapsed * 38.0, WORLD_SIZE.y)
		draw_line(Vector2(0, scan_y), Vector2(WORLD_SIZE.x, scan_y), Color(0.15, 0.82, 0.82, 0.055), 2.0)

func _draw_shards() -> void:
	for i in range(shards.size()):
		var p := shards[i]
		var bob := sin(elapsed * 2.8 + i * 1.7) * 4.0
		draw_circle(p + Vector2(0, bob), 18.0, Color(0.12, 0.78, 0.86, 0.09))
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -11 + bob), p + Vector2(8, bob), p + Vector2(0, 11 + bob), p + Vector2(-8, bob)]), Color("#78f5e8"))
		draw_circle(p + Vector2(0, bob), 3.0, Color.WHITE)

func _draw_player() -> void:
	if pulse_time > 0.0:
		draw_arc(player, 28.0 + (0.38 - pulse_time) * 100.0, 0.0, TAU, 48, Color(0.35, 0.95, 0.92, pulse_time * 1.7), 2.0)
	draw_circle(player + Vector2(0, 5), 17.0, Color(0, 0, 0, 0.35))
	draw_circle(player, 13.0, Color(0.2, 0.9, 0.85, 0.18))
	draw_circle(player, 8.0, Color("#c7fff8"))
	draw_circle(player, 4.0, Color("#24cbbb"))
	draw_line(player + Vector2(0, -24), player + Vector2(0, -14), Color("#b5fff7"), 2.0)

func _draw_hud() -> void:
	draw_string(UI_THEME.DISPLAY_FONT, Vector2(28, 29), LOC.t("A F T E R L I G H T"), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#c5f8f2"))
	draw_string(UI_THEME.DISPLAY_FONT, Vector2(28, 48), LOC.t("SECTOR 07  /  THE SILENT DISTRICT"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#638b9e"))
	draw_string(UI_THEME.DISPLAY_FONT, Vector2(790, 29), LOC.t("SIGNAL FRAGMENTS"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#83aebc"))
	draw_string(UI_THEME.DISPLAY_FONT, Vector2(790, 49), LOC.t("%02d / %02d" % [collected, TARGET_SHARDS]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#c5fff5"))
	draw_rect(Rect2(790, 54, 140, 2), Color("#203d4b"))
	draw_rect(Rect2(790, 54, 140.0 * collected / TARGET_SHARDS, 2), Color("#51e4d3"))
	_draw_controls()
	if won:
		draw_rect(Rect2(0, 0, 960, 540), Color(0.01, 0.03, 0.07, 0.82))
		draw_string(UI_THEME.DISPLAY_FONT, Vector2(0, 242), LOC.t("SIGNAL RESTORED"), HORIZONTAL_ALIGNMENT_CENTER, 960, 30, Color("#bafff4"))
		draw_string(UI_THEME.DISPLAY_FONT, Vector2(0, 278), LOC.t("THE CITY REMEMBERS YOU"), HORIZONTAL_ALIGNMENT_CENTER, 960, 12, Color("#81aeb8"))
		draw_string(UI_THEME.DISPLAY_FONT, Vector2(0, 326), LOC.t("TAP TO EXPLORE AGAIN"), HORIZONTAL_ALIGNMENT_CENTER, 960, 10, Color("#e0fff9"))

func _draw_controls() -> void:
	var stick_x := 848.0 if joystick_on_right else 112.0
	var dash_x := 112.0 if joystick_on_right else 850.0
	var base := joystick_origin if joystick_active else Vector2(stick_x, 432)
	var radius := JOYSTICK_RADIUS * touch_button_scale
	draw_circle(base, radius + 12.0 * touch_button_scale, Color(0.25, 0.75, 0.78, 0.07 * touch_button_opacity))
	draw_circle(base, radius, Color(0.35, 0.72, 0.76, 0.10 * touch_button_opacity))
	draw_arc(base, radius, 0, TAU, 48, Color(0.55, 0.91, 0.9, 0.28 * touch_button_opacity), 1.5)
	var knob := joystick_pos if joystick_active else base
	draw_circle(knob, 24.0 * touch_button_scale, Color(0.55, 0.92, 0.88, 0.18 * touch_button_opacity))
	draw_circle(knob, 8.0 * touch_button_scale, Color("#9ffff2"))
	var dash_color := Color("#53e2d2") if dash_cooldown <= 0.0 else Color("#38515b")
	var dash_radius := 42.0 * touch_button_scale
	draw_circle(Vector2(dash_x, 430), dash_radius, Color(0.25, 0.8, 0.77, 0.10 * touch_button_opacity))
	draw_arc(Vector2(dash_x, 430), dash_radius, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - dash_cooldown / 1.15), 48, Color(0.6, 0.95, 0.9, 0.55 * touch_button_opacity), 3.0)
	draw_string(UI_THEME.DISPLAY_FONT, Vector2(dash_x, 435), LOC.t("DASH"), HORIZONTAL_ALIGNMENT_CENTER, -1, 11, dash_color)
	draw_string(UI_THEME.DISPLAY_FONT, Vector2(dash_x, 490), LOC.t("PULSE"), HORIZONTAL_ALIGNMENT_CENTER, -1, 8, Color("#7196a4"))
