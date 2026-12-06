extends Control
## Small hand-drawn vector icon set for AFTERLIGHT. No emoji fonts required.
@export_enum("inventory", "settings", "close", "signal", "operative", "audio", "display", "interface", "controls", "crafting", "shop", "vendor") var icon_name := "signal"
@export var icon_color := Color("#75f5e6")
@export_range(1.0, 4.0, 0.25) var stroke_width := 2.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(24, 24)

func _draw() -> void:
	var c := icon_color
	var w := stroke_width
	var center := size * 0.5
	match icon_name:
		"inventory":
			draw_rect(Rect2(center - Vector2(8, 8), Vector2(16, 16)), c, false, w)
			draw_line(center + Vector2(-3, -8), center + Vector2(-3, 8), c, w)
			draw_line(center + Vector2(3, -8), center + Vector2(3, 8), c, w)
		"settings":
			draw_arc(center, 6.5, 0, TAU, 32, c, w)
			draw_circle(center, 2.3, c, false, w)
			for i in range(8):
				var a := TAU * float(i) / 8.0
				draw_line(center + Vector2.from_angle(a) * 8.0, center + Vector2.from_angle(a) * 10.5, c, w)
		"close":
			draw_line(center + Vector2(-6, -6), center + Vector2(6, 6), c, w)
			draw_line(center + Vector2(6, -6), center + Vector2(-6, 6), c, w)
		"signal":
			draw_circle(center, 2.0, c)
			draw_arc(center, 6.0, -PI * 0.78, -PI * 0.22, 24, c, w)
			draw_arc(center, 10.0, -PI * 0.78, -PI * 0.22, 24, c, w)
		"operative":
			draw_circle(center + Vector2(0, -3), 4.0, c, false, w)
			draw_arc(center + Vector2(0, 9), 8.0, PI, TAU, 24, c, w)
		"audio":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-8,-4), center + Vector2(-4,-4), center + Vector2(2,-9), center + Vector2(2,9), center + Vector2(-4,4), center + Vector2(-8,4)]), c)
			draw_arc(center + Vector2(1,0), 7.0, -0.9, 0.9, 20, c, w)
		"display":
			draw_rect(Rect2(center + Vector2(-9,-7), Vector2(18,13)), c, false, w)
			draw_line(center + Vector2(0,6), center + Vector2(0,9), c, w)
			draw_line(center + Vector2(-5,9), center + Vector2(5,9), c, w)
		"interface":
			for i in range(3):
				draw_line(center + Vector2(-8, -6 + i * 6), center + Vector2(8, -6 + i * 6), c, w)
				draw_circle(Vector2(center.x + [-3, 4, -1][i], center.y - 6 + i * 6), 1.8, c)
		"controls":
			draw_circle(center, 8.0, c, false, w)
			draw_line(center + Vector2(-4,0), center + Vector2(4,0), c, w)
			draw_line(center + Vector2(0,-4), center + Vector2(0,4), c, w)
		"crafting":
			draw_line(center + Vector2(-7,-6), center + Vector2(7,6), c, w)
			draw_line(center + Vector2(7,-6), center + Vector2(-7,6), c, w)
			draw_circle(center, 3.0, c, false, w)
		"shop":
			draw_line(center + Vector2(-8,-5), center + Vector2(8,-5), c, w)
			draw_line(center + Vector2(-6,-5), center + Vector2(-4,7), c, w)
			draw_line(center + Vector2(6,-5), center + Vector2(4,7), c, w)
			draw_line(center + Vector2(-4,7), center + Vector2(4,7), c, w)
		"vendor":
			draw_circle(center + Vector2(0,-4), 3.5, c, false, w)
			draw_arc(center + Vector2(0,9), 7.0, PI, TAU, 24, c, w)
