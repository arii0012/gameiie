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
	# Translate remaining inventory labels before applying the meme spelling.
	var terms := {
		"DASH": "РЫВОК",
		"PULSE": "ИМПУЛЬС",
		"BATTERY SAVER": "ЭКОНОМИЯ ЗАРЯДА",
		"BALANCED": "СБАЛАНСИРОВАННЫЙ",
		"HIGH": "ВЫСОКОЕ",
		"ULTRA": "УЛЬТРА",
		"30 FPS": "30 КАДРОВ В СЕКУНДУ",
		"60 FPS": "60 КАДРОВ В СЕКУНДУ",
		"90 FPS": "90 КАДРОВ В СЕКУНДУ",
		"120 FPS": "120 КАДРОВ В СЕКУНДУ",
		"UNLIMITED": "БЕЗ ОГРАНИЧЕНИЯ",
		"MK-II DATA-STREAM MODULE": "МОДУЛЬ ПОТОКА ДАННЫХ MK-II",
		"FLUX CELL": "ЭНЕРГОЯЧЕЙКА ФЛЮКС",
		"GHOST LINK": "ПРИЗРАЧНЫЙ КАНАЛ",
		"BIOGEL INJECTOR": "ИНЖЕКТОР БИОГЕЛЯ",
		"SIGNAL GLASS": "СИГНАЛЬНОЕ СТЕКЛО",
		"PULSE PISTOL": "ИМПУЛЬСНЫЙ ПИСТОЛЕТ",
		"REINFORCED PLATE": "УСИЛЕННАЯ ПЛАСТИНА",
		"QUANTUM LATTICE": "КВАНТОВАЯ РЕШЕТКА",
		"EPIC": "ЭПИЧЕСКИЙ",
		"RARE": "РЕДКИЙ",
		"COMMON": "ОБЫЧНЫЙ",
		"UNCOMMON": "НЕОБЫЧНЫЙ",
		"LEGENDARY": "ЛЕГЕНДАРНЫЙ",
		"NEURAL / POWER": "НЕЙРОННЫЙ / ЭНЕРГИЯ",
		"POWER CELL": "ЭНЕРГОЯЧЕЙКА",
		"NEURAL IMPLANT": "НЕЙРОИМПЛАНТ",
		"CONSUMABLE": "РАСХОДНИК",
		"CRAFTING MATERIAL": "МАТЕРИАЛ ДЛЯ КРАФТА",
		"SIDEARM": "ЛИЧНОЕ СНАРЯЖЕНИЕ",
		"ARMOR MOD": "МОДИФИКАЦИЯ БРОНИ",
		"ADVANCED MATERIAL": "ПРОДВИНУТЫЙ МАТЕРИАЛ",
		"+15% PROCESSING SPEED\nUNLOCKS LEVEL 3 HACKING": "+15% К СКОРОСТИ ОБРАБОТКИ\nОТКРЫВАЕТ ВЗЛОМ ТРЕТЬЕГО УРОВНЯ",
		"RESTORES 40 ENERGY\nUSED IN WEAPON CRAFTING": "ВОССТАНАВЛИВАЕТ 40 ЭНЕРГИИ\nИСПОЛЬЗУЕТСЯ В СОЗДАНИИ СНАРЯЖЕНИЯ",
		"+12% SCAN RANGE\n+8% HACK SPEED": "+12% К РАДИУСУ СКАНИРОВАНИЯ\n+8% К СКОРОСТИ ВЗЛОМА",
		"RESTORES HEALTH\nQUICK-USE ITEM": "ВОССТАНАВЛИВАЕТ ЗДОРОВЬЕ\nБЫСТРОЕ ПРИМЕНЕНИЕ",
		"NEURAL-GRADE COMPONENT\nUSED AT A NEURAL BENCH": "НЕЙРОННЫЙ КОМПОНЕНТ\nИСПОЛЬЗУЕТСЯ НА НЕЙРОСТАНЦИИ",
		"DAMAGE: 42\nACCURACY: 86\nFIRE RATE: 5.2": "УРОН: 42\nТОЧНОСТЬ: 86\nСКОРОСТРЕЛЬНОСТЬ: 5.2",
		"+18 ARMOR\nTORSO SLOT": "+18 К БРОНЕ\nСЛОТ ТОРСА",
		"EXTREMELY RARE\nENDGAME CRAFTING": "КРАЙНЕ РЕДКИЙ МАТЕРИАЛ\nКРАФТ ФИНАЛЬНОГО ЭТАПА",
		"VALUE: 240 CR": "ЦЕНА: 240 КР",
		"STACK: 01": "КОЛИЧЕСТВО: 01"
	}
	value = str(terms.get(value.to_upper(), value))
	# Apply the meme spelling rules to Russian words while preserving spacing,
	# punctuation and line breaks.
	var nouns := [
		"настройки", "звук", "микшер", "громкость", "музыки", "эффекты",
		"графика", "производительность", "качество", "изображения",
		"ограничение", "частоты", "кадров", "тряска", "экрана", "частицы",
		"интерфейс", "читаемость", "масштаб", "управление", "сторона",
		"джойстика", "размер", "кнопок", "прозрачность", "язык",
		"изменения", "профиль", "сектор", "район", "фрагменты", "сигнала",
		"город", "инвентарь", "крафт", "магазин", "торговец", "снаряжение",
		"детали", "компоненты", "нейрооперативник", "оперативника",
		"игры", "игра", "громкость", "частота"
	]
	var word_regex := RegEx.new()
	word_regex.compile("[\\p{L}\\p{N}]+")
	var result := ""
	var cursor := 0
	for found in word_regex.search_all(value):
		var word: String = found.get_string()
		result += value.substr(cursor, found.get_start() - cursor)
		if nouns.has(word.to_lower()):
			word += "ость"
		word = word.replace("Я", "Ч").replace("я", "ч")
		word = word.replace("Г", "Н").replace("г", "н")
		word = word.replace("Й", "Ч").replace("й", "ч")
		result += word
		cursor = found.get_end()
	result += value.substr(cursor)
	return result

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
		"EQUIP / USE": ["EQUIP / USE", "装备 / 使用", "ЭКИПИРОВАТЬ / ИСПОЛЬЗОВАТЬ"],
		"DESKTOP TEST KEYS": ["DESKTOP TEST KEYS", "桌面测试按键", "КЛАВИШИ ДЛЯ ПК"],
		"Battery Saver": ["Battery Saver", "省电模式", "Экономия заряда"],
		"Balanced": ["Balanced", "均衡", "Сбалансированный"],
		"High": ["High", "高", "Высокое"],
		"Ultra": ["Ultra", "极高", "Ультра"],
		"30 FPS": ["30 FPS", "30 FPS", "30 кадров/с"],
		"60 FPS": ["60 FPS", "60 FPS", "60 кадров/с"],
		"90 FPS": ["90 FPS", "90 FPS", "90 кадров/с"],
		"120 FPS": ["120 FPS", "120 FPS", "120 кадров/с"],
		"Unlimited": ["Unlimited", "无限制", "Без ограничения"],
		"Left": ["Left", "左侧", "Слева"],
		"Right": ["Right", "右侧", "Справа"],
		"Music and SFX have separate mixer buses. Master volume controls the full game.": ["Music and SFX have separate mixer buses. Master volume controls the full game.", "音乐和音效使用独立混音通道。主音量控制整个游戏。", "Музыка и эффекты имеют отдельные каналы. Общая громкость управляет всей игрой."],
		"Higher frame-rate limits increase power use and heat. The device may still render below the selected limit.": ["Higher frame-rate limits increase power use and heat. The device may still render below the selected limit.", "更高的帧率上限会增加耗电和发热。设备实际帧率可能低于所选上限。", "Высокий лимит FPS увеличивает расход заряда и нагрев. Фактическая частота может быть ниже выбранной."],
		"HUD scale is saved here. Individual panels can opt into this scale as their layouts are connected.": ["HUD scale is saved here. Individual panels can opt into this scale as their layouts are connected.", "HUD 缩放比例会保存在此处。各面板接入布局后可使用此比例。", "Масштаб HUD сохраняется здесь. Отдельные панели смогут использовать его после подключения."],
		"Recommended touch target: 48 dp or larger.": ["Recommended touch target: 48 dp or larger.", "建议触控区域不小于 48 dp。", "Рекомендуемая область нажатия — от 48 dp."],
		"Button size and opacity update the on-screen controls immediately. The movement stick can be placed on either side.": ["Button size and opacity update the on-screen controls immediately. The movement stick can be placed on either side.", "按钮大小和透明度会立即应用。移动摇杆可以放在屏幕任意一侧。", "Размер и прозрачность кнопок применяются сразу. Джойстик можно разместить с любой стороны."],
		"CRAFTING BENCH\n\nChoose a blueprint to preview its materials and output.\n\nFIELD PATCH\n2 BioGel + 1 Conductive Fiber\n\nPULSE CELL\n1 Flux Cell + 3 Conductive Fiber + 1 Signal Glass": ["CRAFTING BENCH\n\nChoose a blueprint to preview its materials and output.\n\nFIELD PATCH\n2 BioGel + 1 Conductive Fiber\n\nPULSE CELL\n1 Flux Cell + 3 Conductive Fiber + 1 Signal Glass", "制作台\n\n选择蓝图以预览材料和产物。\n\n战地修补包\n2 生物凝胶 + 1 导电纤维\n\n脉冲电池\n1 通量电池 + 3 导电纤维 + 1 信号玻璃", "СТАНЦИЯ КРАФТА\n\nВыберите чертёж, чтобы посмотреть материалы и результат.\n\nПОЛЕВОЙ НАБОР\n2 биогеля + 1 проводящее волокно\n\nИМПУЛЬСНАЯ ЯЧЕЙКА\n1 энергоячейка + 3 проводящих волокна + 1 сигнальное стекло"],
		"BLACK MARKET\n\nRotating stock\nWeapon mods\nMedical supplies\nBlueprints": ["BLACK MARKET\n\nRotating stock\nWeapon mods\nMedical supplies\nBlueprints", "黑市\n\n轮换商品\n武器改装\n医疗用品\n蓝图", "ЧЁРНЫЙ РЫНОК\n\nМеняющийся ассортимент\nМодификации снаряжения\nМедицинские наборы\nЧертежи"],
		"IVO SATO  /  FIXER\n\nSell recovered components, trade district intel and unlock rare stock through reputation.": ["IVO SATO  /  FIXER\n\nSell recovered components, trade district intel and unlock rare stock through reputation.", "伊沃·佐藤 / 中间人\n\n出售回收组件、交易区域情报，并通过声望解锁稀有商品。", "ИВО САТО / ПОСРЕДНИК\n\nПродавайте найденные компоненты, обменивайте сведения о районах и открывайте редкие товары за репутацию."],
		"LV 18     HP 450 / 450     EN 210 / 210     TECH 42     CREDITS  12,480": ["LV 18     HP 450 / 450     EN 210 / 210     TECH 42     CREDITS  12,480", "等级 18     生命 450 / 450     能量 210 / 210     技术 42     货币 12,480", "УР. 18     HP 450 / 450     ЭН 210 / 210     ТЕХ 42     КРЕДИТЫ 12 480"],
		"DASH": ["DASH", "冲刺", "РЫВОК"],
		"PULSE": ["PULSE", "脉冲", "ИМПУЛЬС"]
	}
	var translated := key
	if packs.has(key):
		var index: int = int({"en": 0, "zh": 1, "ru": 2}.get(language, 2))
		translated = packs[key][index]
	if language == "sixseven":
		return _sixseven(translated)
	if language == "melstroy":
		return _melstroy(translated)
	return translated
