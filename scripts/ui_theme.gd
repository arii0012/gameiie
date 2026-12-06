extends RefCounted
## Shared AFTERLIGHT typography and UI theme.
const DISPLAY_FONT: FontFile = preload("res://assets/fonts/AfterlightSignal-Regular.woff2")

static func apply(control: Control) -> void:
	# Keep the custom geometric font as the primary face. Godot's system
	# fallback supplies CJK glyphs on supported platforms.
	DISPLAY_FONT.allow_system_fallback = true
	var theme := Theme.new()
	theme.default_font = DISPLAY_FONT
	theme.default_font_size = 16
	control.theme = theme
