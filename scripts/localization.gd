extends RefCounted
## Localized UI strings and playful community language modes.
static var language := "ru"

static func set_language(value: String) -> void:
	language = value

static func _sixseven(value: String) -> String:
	var regex := RegEx.new()
	regex.compile("[\\p{L}\\p{N}]")
	return regex.sub(value, "67", true)

static func _melstroy(value: String) -> String:
	# Common noun forms used by the current UI. The suffix follows the
	# community meme convention; inflected and unknown words stay unchanged.
	var nouns := [
		"настройки", "звук", "микшер", "громкость", "музыки", "эффекты",
		"графика", "производительность", "качество", "изображения",
		"ограничение", "тряска", "экрана", "частицы", "интерфейс",
		"читаемость", "масштаб", "управление", "сторона", "джойстика",
		"размер", "кнопок", "прозрачность", "язык", "изменения",
		"профиль", "сектор", "район", "фрагменты", "сигнала", "город",
		"инвентарь", "крафт", "магазин", "торговец", "снаряжение",
		"детали", "нейрооперативник", "оперативник", "игры", "игра"
	]
	var words := value.split(" ", false)
	for i in range(words.size()):
		var raw := words[i]
		var prefix := ""
		var suffix := ""
		while raw.length() > 0 and not raw[0].to_lower().is_valid_identifier():
			prefix += raw[0]
			raw = raw.substr(1)
		while raw.length() > 0 and not raw[-1].to_lower().is_valid_identifier():
			suffix = raw[-1] + suffix
			raw = raw.substr(0, raw.length() - 1)
		var lower := raw.to_lower()
		if nouns.has(lower):
			raw += "ость"
		raw = raw.replace("Я", "Ч").replace("я", "ч")
		raw = raw.replace("Г", "Н").replace("г", "н")
		raw = raw.replace("Й", "Ч").replace("й", "ч")
		words[i] = prefix + raw + suffix
	return " ".join(words)

static func t(key: String) -> String:
	var packs := {
		"ПРИВЕТСТВУЕМ ВАС!": ["WELCOME!", "欢迎！", "ПРИВЕТСТВУЕМ ВАС!"],
		"Хорошей игры!": ["Have a great game!", "祝你游戏愉快！", "Хорошей игры!"],
		"SYSTEM SETTINGS": ["SYSTEM SETTINGS", "系统设置", "СИСТЕМНЫЕ НАСТРОЙКИ"],
		"AUDIO": ["AUDIO", "音频", "ЗВУК"],
		"DISPLAY": ["DISPLAY", "画面", "ЭКРАН"],
		"INTERFACE": ["INTERFACE", "界面", "ИНТЕРФЕЙС"],
		"CONTROLS": ["CONTROLS", "控制", "УПРАВЛЕНИЕ"],
		"AUDIO MIXER": ["AUDIO MIXER", "音频混音器", "ЗВУКОВОЙ МИКШЕР"],
		"Master volume": ["Master volume", "主音量", "Общая громкость"],
		"Music volume": ["Music volume", "音乐音量", "Громкость музыки"],
		"Sound effects": ["Sound effects", "音效", "Звуковые эффекты"],
		"GRAPHICS & PERFORMANCE": ["GRAPHICS & PERFORMANCE", "画质与性能", "ГРАФИКА И ПРОИЗВОДИТЕЛЬНОСТЬ"],
		"Visual quality": ["Visual quality", "画质", "Качество графики"],
		"Frame-rate limit": ["Frame-rate limit", "帧率限制", "Ограничение частоты кадров"],
		"Screen shake": ["Screen shake", "屏幕震动", "Тряска экрана"],
		"Atmospheric particles": ["Atmospheric particles", "环境粒子", "Атмосферные частицы"],
		"HUD & READABILITY": ["HUD & READABILITY", "界面与可读性", "ИНТЕРФЕЙС И ЧИТАЕМОСТЬ"],
		"Interface scale": ["Interface scale", "界面缩放", "Масштаб интерфейса"],
		"TOUCH CONTROLS": ["TOUCH CONTROLS", "触控操作", "СЕНСОРНОЕ УПРАВЛЕНИЕ"],
		"Movement stick side": ["Movement stick side", "移动摇杆位置", "Сторона джойстика"],
		"Touch button size": ["Touch button size", "触控按钮大小", "Размер сенсорных кнопок"],
		"Touch button opacity": ["Touch button opacity", "触控按钮透明度", "Прозрачность кнопок"],
		"Language": ["Language", "语言", "Язык"],
		"Changes save automatically  •  AFTERLIGHT DEVICE PROFILE": ["Changes save automatically  •  AFTERLIGHT DEVICE PROFILE", "更改会自动保存  •  AFTERLIGHT 设备配置", "Изменения сохраняются автоматически  •  ПРОФИЛЬ AFTERLIGHT"],
		"SECTOR 07  /  THE SILENT DISTRICT": ["SECTOR 07  /  THE SILENT DISTRICT", "07区  /  寂静城区", "СЕКТОР 07  /  ТИХИЙ РАЙОН"],
		"SIGNAL FRAGMENTS": ["SIGNAL FRAGMENTS", "信号碎片", "ФРАГМЕНТЫ СИГНАЛА"],
		"SIGNAL RESTORED": ["SIGNAL RESTORED", "信号已恢复", "СИГНАЛ ВОССТАНОВЛЕН"],
		"THE CITY REMEMBERS YOU": ["THE CITY REMEMBERS YOU", "这座城市记得你", "ГОРОД ТЕБЯ ПОМНИТ"],
		"TAP TO EXPLORE AGAIN": ["TAP TO EXPLORE AGAIN", "点击再次探索", "НАЖМИ, ЧТОБЫ ИССЛЕДОВАТЬ СНОВА"],
		"INVENTORY": ["INVENTORY", "背包", "ИНВЕНТАРЬ"],
		"CRAFTING": ["CRAFTING", "制作", "КРАФТ"],
		"SHOP": ["SHOP", "商店", "МАГАЗИН"],
		"VENDOR": ["VENDOR", "商人", "ТОРГОВЕЦ"],
		"AFTERLIGHT  /  OPERATIVE LOADOUT": ["AFTERLIGHT  /  OPERATIVE LOADOUT", "AFTERLIGHT  /  特工装备", "AFTERLIGHT  /  СНАРЯЖЕНИЕ ОПЕРАТИВНИКА"],
		"EQUIPMENT & COMPONENTS     •     08 / 48": ["EQUIPMENT & COMPONENTS     •     08 / 48", "装备与组件     •     08 / 48", "СНАРЯЖЕНИЕ И КОМПОНЕНТЫ     •     08 / 48"],
		"NEURAL OPERATIVE": ["NEURAL OPERATIVE", "神经特工", "НЕЙРООПЕРАТИВНИК"],
		"EQUIP / USE": ["EQUIP / USE", "装备 / 使用", "ЭКИПИРОВАТЬ / ИСПОЛЬЗОВАТЬ"]
	}
	var translated := key
	if packs.has(key):
		var index := {"en": 0, "zh": 1, "ru": 2}.get(language, 2)
		translated = packs[key][index]
	if language == "sixseven":
		return _sixseven(translated)
	if language == "melstroy":
		return _melstroy(translated)
	return translated
