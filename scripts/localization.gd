extends RefCounted
## Lightweight in-game language pack. "Sixseven" and "Melstroy" are playful text styles.
static var language := "ru"

static func set_language(value: String) -> void:
	language = value

static func t(key: String) -> String:
	var packs := {
		"ПРИВЕТСТВУЕМ ВАС!": ["WELCOME!", "欢迎！", "SIX SEVEN!", "ЗДАРОВА, БРАТВА!"],
		"Хорошей игры!": ["Have a great game!", "祝你游戏愉快！", "HAVE A SIXSEVEN GAME!", "ХОРОШЕЙ ИГРЫ, БРАТ!"],
		"SYSTEM SETTINGS": ["SYSTEM SETTINGS", "系统设置", "SIXSEVEN SETTINGS", "НАСТРОЙКИ БРАТА"],
		"AUDIO": ["AUDIO", "音频", "SIXSEVEN AUDIO", "ЗВУК"],
		"DISPLAY": ["DISPLAY", "画面", "SIXSEVEN DISPLAY", "КАРТИНКА"],
		"INTERFACE": ["INTERFACE", "界面", "SIXSEVEN UI", "ИНТЕРФЕЙС"],
		"CONTROLS": ["CONTROLS", "控制", "SIXSEVEN CONTROLS", "УПРАВЛЕНИЕ"],
		"AUDIO MIXER": ["AUDIO MIXER", "音频混音器", "SIXSEVEN MIXER", "ЗВУКОВОЙ МИКШЕР"],
		"Master volume": ["Master volume", "主音量", "BIG SIXSEVEN VOLUME", "ОБЩАЯ ГРОМКОСТЬ"],
		"Music volume": ["Music volume", "音乐音量", "MUSIC SIXSEVEN", "ГРОМКОСТЬ МУЗЫКИ"],
		"Sound effects": ["Sound effects", "音效", "SFX SIXSEVEN", "ЗВУКОВЫЕ ЭФФЕКТЫ"],
		"GRAPHICS & PERFORMANCE": ["GRAPHICS & PERFORMANCE", "画质与性能", "SIXSEVEN GRAPHICS", "ГРАФИКА И ПРОИЗВОДИТЕЛЬНОСТЬ"],
		"Visual quality": ["Visual quality", "画质", "SIXSEVEN QUALITY", "КАЧЕСТВО ГРАФИКИ"],
		"Frame-rate limit": ["Frame-rate limit", "帧率限制", "FPS SIXSEVEN LIMIT", "ОГРАНИЧЕНИЕ FPS"],
		"Screen shake": ["Screen shake", "屏幕震动", "SIXSEVEN SHAKE", "ТРЯСКА ЭКРАНА"],
		"Atmospheric particles": ["Atmospheric particles", "环境粒子", "SIXSEVEN PARTICLES", "АТМОСФЕРНЫЕ ЧАСТИЦЫ"],
		"HUD & READABILITY": ["HUD & READABILITY", "界面与可读性", "SIXSEVEN HUD", "ИНТЕРФЕЙС И ЧИТАЕМОСТЬ"],
		"Interface scale": ["Interface scale", "界面缩放", "SIXSEVEN SCALE", "МАСШТАБ ИНТЕРФЕЙСА"],
		"TOUCH CONTROLS": ["TOUCH CONTROLS", "触控操作", "SIXSEVEN TOUCH", "СЕНСОРНОЕ УПРАВЛЕНИЕ"],
		"Movement stick side": ["Movement stick side", "移动摇杆位置", "SIXSEVEN STICK SIDE", "СТОРОНА ДЖОЙСТИКА"],
		"Touch button size": ["Touch button size", "触控按钮大小", "SIXSEVEN BUTTON SIZE", "РАЗМЕР КНОПОК"],
		"Touch button opacity": ["Touch button opacity", "触控按钮透明度", "SIXSEVEN BUTTON OPACITY", "ПРОЗРАЧНОСТЬ КНОПОК"],
		"Language": ["Language", "语言", "SIXSEVEN LANGUAGE", "ЯЗЫК"],
		"Changes save automatically  •  AFTERLIGHT DEVICE PROFILE": ["Changes save automatically  •  AFTERLIGHT DEVICE PROFILE", "更改会自动保存  •  AFTERLIGHT 设备配置", "SIXSEVEN CHANGES AUTO-SAVE", "ИЗМЕНЕНИЯ СОХРАНЯЮТСЯ АВТОМАТИЧЕСКИ"],
		"SECTOR 07  /  THE SILENT DISTRICT": ["SECTOR 07  /  THE SILENT DISTRICT", "07区  /  寂静城区", "SECTOR SIXSEVEN", "СЕКТОР 07  /  ТИХИЙ РАЙОН"],
		"SIGNAL FRAGMENTS": ["SIGNAL FRAGMENTS", "信号碎片", "SIXSEVEN SIGNALS", "ФРАГМЕНТЫ СИГНАЛА"],
		"SIGNAL RESTORED": ["SIGNAL RESTORED", "信号已恢复", "SIGNAL SIXSEVEN RESTORED", "СИГНАЛ ВОССТАНОВЛЕН"],
		"THE CITY REMEMBERS YOU": ["THE CITY REMEMBERS YOU", "这座城市记得你", "CITY REMEMBERS SIXSEVEN", "ГОРОД ТЕБЯ ПОМНИТ"],
		"TAP TO EXPLORE AGAIN": ["TAP TO EXPLORE AGAIN", "点击再次探索", "TAP FOR MORE SIXSEVEN", "НАЖМИ, ЧТОБЫ ИССЛЕДОВАТЬ СНОВА"],
		"INVENTORY": ["INVENTORY", "背包", "SIXSEVEN INVENTORY", "ИНВЕНТАРЬ"],
		"CRAFTING": ["CRAFTING", "制作", "SIXSEVEN CRAFTING", "КРАФТ"],
		"SHOP": ["SHOP", "商店", "SIXSEVEN SHOP", "МАГАЗИН"],
		"VENDOR": ["VENDOR", "商人", "SIXSEVEN VENDOR", "ТОРГОВЕЦ"],
		"AFTERLIGHT  /  OPERATIVE LOADOUT": ["AFTERLIGHT  /  OPERATIVE LOADOUT", "AFTERLIGHT  /  特工装备", "SIXSEVEN LOADOUT", "AFTERLIGHT  /  СНАРЯЖЕНИЕ"],
		"EQUIPMENT & COMPONENTS     •     08 / 48": ["EQUIPMENT & COMPONENTS     •     08 / 48", "装备与组件     •     08 / 48", "SIXSEVEN GEAR     •     08 / 48", "СНАРЯЖЕНИЕ И ДЕТАЛИ     •     08 / 48"],
		"NEURAL OPERATIVE": ["NEURAL OPERATIVE", "神经特工", "SIXSEVEN OPERATIVE", "НЕЙРООПЕРАТИВНИК"],
		"EQUIP / USE": ["EQUIP / USE", "装备 / 使用", "EQUIP SIXSEVEN", "ЭКИПИРОВАТЬ / ИСПОЛЬЗОВАТЬ"]
	}
	if not packs.has(key):
		return key
	if language == "ru":
		return key
	var index := {"en": 0, "zh": 1, "sixseven": 2, "melstroy": 3}.get(language, 0)
	return packs[key][index]
