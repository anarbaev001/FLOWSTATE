extends RefCounted

const PBRTextures = preload("res://pbr_textures.gd")

const SKIN_DEFS: Array[Dictionary] = [
	{
		"name_en": "STEAMPUNK GENTLEMAN",
		"name_ru": "СТИМПАНК ДЖЕНТЛЬМЕН",
		"desc_en": "Top hat with cyan goggles, navy brocade vest & brass gauntlets",
		"desc_ru": "Цилиндр с голубыми очками, синий жилет и золотые наручи"
	},
	{
		"name_en": "CRIMSON GOLD KNIGHT",
		"name_ru": "ЗОЛОТОЙ РЫЦАРЬ",
		"desc_en": "Embossed crimson-gold plate armor, greathelm, broadsword & kite shield",
		"desc_ru": "Ало-золотые латы, шлем с гребнем, золотой меч и щит"
	},
	{
		"name_en": "CLASSIC NOOB",
		"name_ru": "КЛАССИЧЕСКИЙ НУБ",
		"desc_en": "Iconic yellow brick head & arms, blue R-badge torso & green legs",
		"desc_ru": "Классический жёлтый скин, синий торс со знаком R и зелёные ноги"
	},
	{
		"name_en": "TEAL SCARF RUNNER",
		"name_ru": "БЕГУН В ШАРФЕ",
		"desc_en": "Spiky dark hair, wrapped teal scarf, street jacket & graphic tee",
		"desc_ru": "Тёмные шипастые волосы, бирюзовый шарф и уличная куртка"
	},
	{
		"name_en": "NEON CYBER HOODIE",
		"name_ru": "НЕОНОВЫЙ ХАКЕР",
		"desc_en": "Black & toxic-green hoodie, neon shutter shades & glowing headphones",
		"desc_ru": "Чёрно-зелёное худи, неоновые очки-решётки и наушники"
	},
	{
		"name_en": "CRIMSON BEANIE SKATER",
		"name_ru": "СКЕЙТЕР В ШАПКЕ",
		"desc_en": "Red knit beanie, blonde bangs, dark lace top, skirt & tall boots",
		"desc_ru": "Красная шапка, светлые волосы, тёмный топ и высокие сапоги"
	},
	{
		"name_en": "BLUE HEADPHONES GAMER",
		"name_ru": "ГЕЙМЕР В НАУШНИКАХ",
		"desc_en": "Sky-blue headphones, cyber zip hoodie, katana on back & street kicks",
		"desc_ru": "Голубые наушники, кибер-худи и катана за спиной"
	},
	{
		"name_en": "YELLOW STICKER JACKET",
		"name_ru": "ЖЁЛТАЯ КУРТКА",
		"desc_en": "Canary varsity jacket with patches, swept hair, jeans & white gloves",
		"desc_ru": "Ярко-жёлтая куртка с нашивками, джинсы и белые перчатки"
	},
	{
		"name_en": "MONOCHROME CAP AGENT",
		"name_ru": "МОНОХРОМ АГЕНТ",
		"desc_en": "Black cap, pale classic skin, matte black zip jacket & white claws",
		"desc_ru": "Чёрная кепка, классический светлый тон и чёрная куртка"
	},
	{
		"name_en": "VALKYRIE CANNON",
		"name_ru": "ВАЛЬКИРИЯ ПУШКАРЬ",
		"desc_en": "Cobalt spiky hair with white Valkyrie wings & heavy red plasma cannon",
		"desc_ru": "Синие волосы с крыльями Валькирии и красная плазменная пушка"
	},
	{
		"name_en": "CARDBOARD BOX BOT",
		"name_ru": "КАРТОННЫЙ РОБОТ",
		"desc_en": "Cardboard box head with drawn smile, keypad chest & dish antennas",
		"desc_ru": "Картонная коробка-голова, панель кнопок, антенны и трубы-руки"
	}
]

static func build_skin_model(skin_idx: int) -> Node3D:
	var idx: int = clampi(skin_idx, 0, SKIN_DEFS.size() - 1)
	if idx == 0:
		var sp_scene: PackedScene = load("res://steampunk_character.tscn") as PackedScene
		var model: Node3D = sp_scene.instantiate() as Node3D
		model.call("build_model")
		return model
	
	var root := Node3D.new()
	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0.0, 1.02, 0.0)
	root.add_child(torso)
	
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 0.30, 0.0)
	torso.add_child(head)
	
	var l_arm := Node3D.new()
	l_arm.name = "LeftArm"
	l_arm.position = Vector3(-0.32, 0.22, 0.0)
	torso.add_child(l_arm)
	
	var r_arm := Node3D.new()
	r_arm.name = "RightArm"
	r_arm.position = Vector3(0.32, 0.22, 0.0)
	torso.add_child(r_arm)
	
	var l_leg := Node3D.new()
	l_leg.name = "LeftLeg"
	l_leg.position = Vector3(-0.12, 0.72, 0.0)
	root.add_child(l_leg)
	
	var r_leg := Node3D.new()
	r_leg.name = "RightLeg"
	r_leg.position = Vector3(0.12, 0.72, 0.0)
	root.add_child(r_leg)
	
	root.set_meta("torso_pivot", torso)
	root.set_meta("head_pivot", head)
	root.set_meta("left_arm_pivot", l_arm)
	root.set_meta("right_arm_pivot", r_arm)
	root.set_meta("left_leg_pivot", l_leg)
	root.set_meta("right_leg_pivot", r_leg)
	
	match idx:
		1: _build_knight(torso, head, l_arm, r_arm, l_leg, r_leg)
		2: _build_noob(torso, head, l_arm, r_arm, l_leg, r_leg)
		3: _build_scarf_runner(torso, head, l_arm, r_arm, l_leg, r_leg)
		4: _build_neon_hacker(torso, head, l_arm, r_arm, l_leg, r_leg)
		5: _build_beanie_girl(torso, head, l_arm, r_arm, l_leg, r_leg)
		6: _build_blue_gamer(torso, head, l_arm, r_arm, l_leg, r_leg)
		7: _build_yellow_jacket(torso, head, l_arm, r_arm, l_leg, r_leg)
		8: _build_mono_cap(torso, head, l_arm, r_arm, l_leg, r_leg)
		9: _build_valkyrie_cannon(torso, head, l_arm, r_arm, l_leg, r_leg)
		10: _build_cardboard_bot(torso, head, l_arm, r_arm, l_leg, r_leg)
	
	return root

# ── SKIN 1: CRIMSON & GOLD KNIGHT ────────────────────────────────────────────
static func _build_knight(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var crimson := _mat(Color("#6b1616"), 0.42, 0.55)
	var gold := _mat(Color("#e8af2e"), 0.22, 0.90)
	var leather := _mat(Color("#472b1b"), 0.60, 0.1)
	var steel := _mat(Color("#3b414c"), 0.38, 0.80)
	var wood := _mat(Color("#7a4522"), 0.65, 0.05)
	var blade_glow := _glow_mat(Color("#ffe266"), Color("#ffb41a"), 1.6)
	var ink := _mat(Color("#120808"), 0.5, 0.0)
	
	# Ornate Crimson & Gold Cuirass
	_add_box(torso, Vector3(0.46, 0.56, 0.27), Vector3.ZERO, crimson)
	_add_box(torso, Vector3(0.48, 0.10, 0.29), Vector3(0.0, 0.18, 0.0), gold)
	_add_box(torso, Vector3(0.12, 0.42, 0.285), Vector3(0.0, -0.02, 0.0), gold)
	_add_box(torso, Vector3(0.48, 0.09, 0.29), Vector3(0.0, -0.23, 0.0), leather)
	_add_box(torso, Vector3(0.10, 0.11, 0.03), Vector3(0.0, -0.23, -0.145), gold)
	
	# Knight Greathelm + Visor + Crest Plume
	_add_cyl(head, 0.16, 0.17, 0.28, Vector3(0.0, 0.15, 0.0), crimson)
	_add_cyl(head, 0.175, 0.16, 0.08, Vector3(0.0, 0.28, 0.0), gold)
	_add_box(head, Vector3(0.24, 0.04, 0.04), Vector3(0.0, 0.15, -0.158), ink)
	_add_box(head, Vector3(0.27, 0.07, 0.05), Vector3(0.0, 0.19, -0.155), gold)
	_add_box(head, Vector3(0.05, 0.24, 0.05), Vector3(0.0, 0.13, -0.165), gold)
	_add_box(head, Vector3(0.055, 0.10, 0.22), Vector3(0.0, 0.36, 0.02), crimson)
	
	# Pauldrons + Arms + Gloves
	for arm_tuple in [[l_arm, -1.0], [r_arm, 1.0]]:
		var arm: Node3D = arm_tuple[0]
		var s: float = arm_tuple[1]
		_add_box(arm, Vector3(0.19, 0.16, 0.22), Vector3(s * 0.02, -0.02, 0.0), gold)
		_add_box(arm, Vector3(0.16, 0.12, 0.19), Vector3(s * 0.01, -0.09, 0.0), crimson)
		_add_cyl(arm, 0.075, 0.08, 0.22, Vector3(0.0, -0.21, 0.0), leather)
		_add_box(arm, Vector3(0.14, 0.12, 0.14), Vector3(0.0, -0.35, 0.0), steel)
		_add_box(arm, Vector3(0.15, 0.05, 0.15), Vector3(0.0, -0.32, 0.0), gold)
	
	# Tall Gold-Trimmed Kite Shield on Left Arm
	var shield := Node3D.new()
	shield.position = Vector3(-0.11, -0.30, -0.04)
	l_arm.add_child(shield)
	_add_box(shield, Vector3(0.04, 0.72, 0.38), Vector3.ZERO, gold)
	_add_box(shield, Vector3(0.048, 0.62, 0.30), Vector3.ZERO, wood)
	_add_box(shield, Vector3(0.055, 0.24, 0.05), Vector3.ZERO, gold)
	
	# Fiery Golden Broadsword in Right Hand (-Z forward!)
	var sword := Node3D.new()
	sword.position = Vector3(0.0, -0.40, -0.06)
	sword.rotation_degrees.x = -75.0
	r_arm.add_child(sword)
	_add_cyl(sword, 0.025, 0.025, 0.20, Vector3(0.0, -0.04, 0.0), leather)
	_add_box(sword, Vector3(0.22, 0.05, 0.06), Vector3(0.0, 0.07, 0.0), gold)
	_add_box(sword, Vector3(0.09, 0.76, 0.025), Vector3(0.0, 0.48, 0.0), blade_glow)
	_add_box(sword, Vector3(0.04, 0.70, 0.032), Vector3(0.0, 0.46, 0.0), gold)
	
	# Greaves & Sabatons
	for leg_tuple in [[l_leg, -1.0], [r_leg, 1.0]]:
		var leg: Node3D = leg_tuple[0]
		_add_box(leg, Vector3(0.19, 0.36, 0.21), Vector3(0.0, -0.18, 0.0), crimson)
		_add_box(leg, Vector3(0.20, 0.08, 0.22), Vector3(0.0, -0.34, 0.0), gold)
		_add_box(leg, Vector3(0.20, 0.24, 0.22), Vector3(0.0, -0.50, 0.0), leather)
		_add_box(leg, Vector3(0.21, 0.09, 0.27), Vector3(0.0, -0.65, -0.025), gold)

# ── SKIN 2: CLASSIC ROBLOX NOOB ──────────────────────────────────────────────
static func _build_noob(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var yellow := _mat(Color("#f4cf38"), 0.45, 0.05)
	var blue := _mat(Color("#1b6ec7"), 0.50, 0.05)
	var green := _mat(Color("#94ac3b"), 0.55, 0.05)
	var red := _mat(Color("#d92626"), 0.40, 0.1)
	var white := _mat(Color("#f5f7fa"), 0.40, 0.0)
	var ink := _mat(Color("#141416"), 0.35, 0.0)
	
	# Blue Blocky Torso + Classic R Chest Square
	_add_box(torso, Vector3(0.46, 0.56, 0.24), Vector3.ZERO, blue)
	var r_bg := _add_box(torso, Vector3(0.10, 0.10, 0.015), Vector3(0.11, 0.09, -0.123), red)
	r_bg.rotation_degrees.z = -12.0
	_add_box(torso, Vector3(0.025, 0.07, 0.02), Vector3(0.09, 0.09, -0.128), white)
	_add_box(torso, Vector3(0.05, 0.035, 0.02), Vector3(0.11, 0.11, -0.128), white)
	
	# Iconic Yellow Head + Classic Face
	_add_cyl(head, 0.145, 0.145, 0.27, Vector3(0.0, 0.14, 0.0), yellow)
	_add_classic_face(head, ink, true)
	
	# Blocky Yellow Arms
	for arm in [l_arm, r_arm]:
		_add_box(arm, Vector3(0.17, 0.52, 0.18), Vector3(0.0, -0.24, 0.0), yellow)
	
	# Blocky Green Legs
	for leg in [l_leg, r_leg]:
		_add_box(leg, Vector3(0.20, 0.68, 0.21), Vector3(0.0, -0.35, 0.0), green)

# ── SKIN 3: SPIKY HAIR TEAL SCARF RUNNER ─────────────────────────────────────
static func _build_scarf_runner(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var skin := _mat(Color("#c99d7a"), 0.48, 0.0)
	var hair := _mat(Color("#2a150e"), 0.65, 0.05)
	var teal := _mat(Color("#104a52"), 0.70, 0.05)
	var black := _mat(Color("#181b20"), 0.52, 0.1)
	var red := _mat(Color("#d43232"), 0.60, 0.0)
	var yellow := _mat(Color("#f2c230"), 0.60, 0.0)
	var steel := _mat(Color("#6a7380"), 0.45, 0.4)
	var ink := _mat(Color("#121215"), 0.4, 0.0)
	
	# Jacket + Graphic Splash Tee
	_add_box(torso, Vector3(0.46, 0.56, 0.25), Vector3.ZERO, black)
	_add_box(torso, Vector3(0.19, 0.42, 0.025), Vector3(0.0, -0.02, -0.122), red)
	_add_box(torso, Vector3(0.11, 0.22, 0.03), Vector3(-0.03, 0.06, -0.126), yellow)
	# Wrapped Teal Scarf
	_add_cyl(torso, 0.24, 0.25, 0.11, Vector3(0.0, 0.26, 0.0), teal)
	_add_box(torso, Vector3(0.09, 0.24, 0.05), Vector3(-0.14, 0.13, -0.13), teal)
	_add_box(torso, Vector3(0.09, 0.20, 0.05), Vector3(0.14, 0.15, -0.13), teal)
	
	# Head + Spiky Dark Hair + Smirk
	_add_cyl(head, 0.145, 0.145, 0.26, Vector3(0.0, 0.14, 0.0), skin)
	_add_classic_face(head, ink, false)
	_add_box(head, Vector3(0.28, 0.09, 0.27), Vector3(0.0, 0.27, 0.01), hair)
	for sx in [-0.09, -0.03, 0.04, 0.10]:
		var spike := _add_box(head, Vector3(0.055, 0.13, 0.06), Vector3(sx, 0.34, -0.05), hair)
		spike.rotation_degrees = Vector3(-18.0, 0.0, -sx * 110.0)
	
	# Sleeves + Bare Forearms
	for arm in [l_arm, r_arm]:
		_add_box(arm, Vector3(0.15, 0.28, 0.16), Vector3(0.0, -0.12, 0.0), black)
		_add_cyl(arm, 0.068, 0.072, 0.22, Vector3(0.0, -0.35, 0.0), skin)
	
	# Dark Jeans & Black Sneakers
	for leg in [l_leg, r_leg]:
		_add_box(leg, Vector3(0.19, 0.50, 0.20), Vector3(0.0, -0.25, 0.0), black)
		_add_box(leg, Vector3(0.20, 0.15, 0.25), Vector3(0.0, -0.60, -0.02), steel)

# ── SKIN 4: NEON GREEN HACKER HOODIE ─────────────────────────────────────────
static func _build_neon_hacker(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var skin := _mat(Color("#c49774"), 0.5, 0.0)
	var black := _mat(Color("#15171b"), 0.55, 0.05)
	var white := _mat(Color("#eff2f6"), 0.5, 0.0)
	var neon_g := _glow_mat(Color("#24ff4a"), Color("#18eb3c"), 1.9)
	var ink := _mat(Color("#121215"), 0.4, 0.0)
	
	_add_box(torso, Vector3(0.46, 0.56, 0.25), Vector3.ZERO, black)
	_add_box(torso, Vector3(0.18, 0.20, 0.02), Vector3(0.0, 0.04, -0.122), white)
	_add_box(torso, Vector3(0.22, 0.03, 0.022), Vector3(0.0, -0.10, -0.123), neon_g)
	_add_cyl(torso, 0.22, 0.23, 0.05, Vector3(0.0, 0.265, 0.0), neon_g)
	
	# Head + Black Hood + Neon Green Shutter Glasses & Headphones
	_add_cyl(head, 0.145, 0.145, 0.26, Vector3(0.0, 0.14, 0.0), skin)
	_add_box(head, Vector3(0.30, 0.30, 0.26), Vector3(0.0, 0.16, 0.03), black)
	_add_box(head, Vector3(0.31, 0.035, 0.04), Vector3(0.0, 0.28, -0.095), neon_g)
	# Neon Shutter Shades
	_add_box(head, Vector3(0.24, 0.075, 0.03), Vector3(0.0, 0.165, -0.148), neon_g)
	for sy in [0.145, 0.165, 0.185]:
		_add_box(head, Vector3(0.245, 0.009, 0.035), Vector3(0.0, sy, -0.152), ink)
	_add_box(head, Vector3(0.08, 0.02, 0.02), Vector3(0.0, 0.08, -0.145), white)
	# Side Green Earcups
	for gx in [-0.165, 0.165]:
		var ear := _add_cyl(head, 0.055, 0.055, 0.04, Vector3(gx, 0.15, -0.01), neon_g)
		ear.rotation_degrees.z = 90.0
	
	for arm in [l_arm, r_arm]:
		_add_box(arm, Vector3(0.15, 0.30, 0.16), Vector3(0.0, -0.13, 0.0), black)
		_add_cyl(arm, 0.068, 0.072, 0.21, Vector3(0.0, -0.37, 0.0), skin)
	
	for leg in [l_leg, r_leg]:
		_add_box(leg, Vector3(0.19, 0.50, 0.20), Vector3(0.0, -0.25, 0.0), black)
		_add_box(leg, Vector3(0.195, 0.03, 0.205), Vector3(0.0, -0.45, 0.0), neon_g)
		_add_box(leg, Vector3(0.20, 0.13, 0.26), Vector3(0.0, -0.61, -0.025), black)
		_add_box(leg, Vector3(0.205, 0.05, 0.265), Vector3(0.0, -0.66, -0.025), neon_g)

# ── SKIN 5: RED BEANIE SKATER GIRL ───────────────────────────────────────────
static func _build_beanie_girl(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var skin := _mat(Color("#f4dcc4"), 0.45, 0.0)
	var blonde := _mat(Color("#ebda98"), 0.60, 0.05)
	var beanie := _mat(Color("#961c26"), 0.72, 0.0)
	var black := _mat(Color("#191b20"), 0.55, 0.05)
	var plaid := _mat(Color("#4f545e"), 0.65, 0.05)
	var ink := _mat(Color("#121215"), 0.4, 0.0)
	var white := _mat(Color("#ffffff"), 0.4, 0.0)
	
	# Slimmer Top & Skirt Belt
	_add_box(torso, Vector3(0.41, 0.42, 0.22), Vector3(0.0, 0.06, 0.0), black)
	_add_box(torso, Vector3(0.20, 0.14, 0.21), Vector3(0.0, -0.20, 0.0), skin)
	_add_box(torso, Vector3(0.43, 0.12, 0.24), Vector3(0.0, -0.24, 0.0), plaid)
	
	# Head + Blonde Side Hair + Red Beanie + Happy Grin
	_add_cyl(head, 0.14, 0.14, 0.26, Vector3(0.0, 0.14, 0.0), skin)
	_add_box(head, Vector3(0.07, 0.22, 0.18), Vector3(-0.135, 0.12, 0.04), blonde)
	_add_box(head, Vector3(0.07, 0.22, 0.18), Vector3(0.135, 0.12, 0.04), blonde)
	_add_box(head, Vector3(0.24, 0.18, 0.08), Vector3(0.0, 0.14, 0.125), blonde)
	_add_box(head, Vector3(0.16, 0.07, 0.04), Vector3(-0.04, 0.23, -0.135), blonde)
	# Red Beanie
	_add_cyl(head, 0.162, 0.165, 0.08, Vector3(0.0, 0.265, 0.01), beanie)
	_add_cyl(head, 0.12, 0.162, 0.11, Vector3(0.0, 0.34, 0.03), beanie)
	# Big Smile
	for ex in [-0.045, 0.045]:
		_add_box(head, Vector3(0.022, 0.035, 0.018), Vector3(ex, 0.16, -0.14), ink)
	_add_box(head, Vector3(0.08, 0.028, 0.018), Vector3(0.0, 0.095, -0.142), white)
	
	for arm in [l_arm, r_arm]:
		_add_box(arm, Vector3(0.14, 0.14, 0.15), Vector3(0.0, -0.06, 0.0), black)
		_add_cyl(arm, 0.058, 0.062, 0.36, Vector3(0.0, -0.30, 0.0), skin)
		_add_box(arm, Vector3(0.13, 0.04, 0.13), Vector3(0.0, -0.26, 0.0), black)
	
	# Bare Thighs + Tall Black Laced Boots
	for leg in [l_leg, r_leg]:
		_add_cyl(leg, 0.085, 0.08, 0.24, Vector3(0.0, -0.14, 0.0), skin)
		_add_box(leg, Vector3(0.18, 0.36, 0.19), Vector3(0.0, -0.44, 0.0), black)
		_add_box(leg, Vector3(0.19, 0.10, 0.24), Vector3(0.0, -0.64, -0.025), black)

# ── SKIN 6: BLUE HEADPHONES GAMER ────────────────────────────────────────────
static func _build_blue_gamer(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var skin := _mat(Color("#ecc7a2"), 0.48, 0.0)
	var hair := _mat(Color("#3a2216"), 0.65, 0.0)
	var hoodie := _mat(Color("#14171c"), 0.52, 0.05)
	var glow_b := _glow_mat(Color("#3cbaff"), Color("#189eff"), 2.0)
	var steel := _mat(Color("#a8b2be"), 0.3, 0.7)
	var ink := _mat(Color("#121215"), 0.4, 0.0)
	
	_add_box(torso, Vector3(0.45, 0.56, 0.24), Vector3.ZERO, hoodie)
	_add_box(torso, Vector3(0.045, 0.32, 0.02), Vector3(0.0, -0.02, -0.123), glow_b)
	_add_box(torso, Vector3(0.02, 0.14, 0.02), Vector3(-0.06, 0.14, -0.123), steel)
	_add_box(torso, Vector3(0.02, 0.14, 0.02), Vector3(0.06, 0.14, -0.123), steel)
	# Cyber Sword strapped across back (+Z)
	var back_sword := _add_box(torso, Vector3(0.05, 0.72, 0.03), Vector3(0.02, 0.08, 0.145), glow_b)
	back_sword.rotation_degrees.z = 38.0
	
	# Head + Hair + Glowing Blue Headphones
	_add_cyl(head, 0.145, 0.145, 0.26, Vector3(0.0, 0.14, 0.0), skin)
	_add_classic_face(head, ink, false)
	_add_box(head, Vector3(0.28, 0.085, 0.26), Vector3(0.0, 0.27, 0.0), hair)
	_add_box(head, Vector3(0.32, 0.04, 0.06), Vector3(0.0, 0.30, 0.0), glow_b)
	for hx in [-0.165, 0.165]:
		var cup := _add_cyl(head, 0.058, 0.058, 0.045, Vector3(hx, 0.15, 0.0), glow_b)
		cup.rotation_degrees.z = 90.0
	
	for arm in [l_arm, r_arm]:
		_add_box(arm, Vector3(0.15, 0.38, 0.16), Vector3(0.0, -0.18, 0.0), hoodie)
		_add_cyl(arm, 0.068, 0.068, 0.14, Vector3(0.0, -0.42, 0.0), skin)
	
	for leg in [l_leg, r_leg]:
		_add_box(leg, Vector3(0.19, 0.52, 0.20), Vector3(0.0, -0.26, 0.0), hoodie)
		_add_box(leg, Vector3(0.20, 0.12, 0.25), Vector3(0.0, -0.62, -0.02), steel)

# ── SKIN 7: YELLOW STICKER JACKET DUDE ───────────────────────────────────────
static func _build_yellow_jacket(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var skin := _mat(Color("#f0d3b6"), 0.45, 0.0)
	var hair := _mat(Color("#382014"), 0.60, 0.0)
	var yellow_j := _mat(Color("#edd024"), 0.48, 0.05)
	var grey_tee := _mat(Color("#8c949e"), 0.65, 0.0)
	var denim := _mat(Color("#365275"), 0.72, 0.05)
	var white := _mat(Color("#f5f7fa"), 0.45, 0.0)
	var orange := _mat(Color("#f06524"), 0.5, 0.0)
	var brown := _mat(Color("#70472c"), 0.6, 0.0)
	var ink := _mat(Color("#121215"), 0.4, 0.0)
	
	# Open Yellow Jacket over Grey Tee
	_add_box(torso, Vector3(0.46, 0.55, 0.25), Vector3.ZERO, yellow_j)
	_add_box(torso, Vector3(0.16, 0.52, 0.025), Vector3(0.0, 0.01, -0.122), grey_tee)
	# Colorful Sticker Patches on Chest
	_add_box(torso, Vector3(0.07, 0.07, 0.025), Vector3(0.14, 0.14, -0.124), white)
	_add_box(torso, Vector3(0.07, 0.07, 0.025), Vector3(-0.14, -0.05, -0.124), orange)
	
	_add_cyl(head, 0.145, 0.145, 0.26, Vector3(0.0, 0.14, 0.0), skin)
	_add_classic_face(head, ink, true)
	_add_box(head, Vector3(0.28, 0.085, 0.27), Vector3(0.0, 0.275, 0.01), hair)
	_add_box(head, Vector3(0.18, 0.09, 0.12), Vector3(0.03, 0.33, -0.04), hair)
	
	for arm_tuple in [[l_arm, -1.0], [r_arm, 1.0]]:
		var arm: Node3D = arm_tuple[0]
		_add_box(arm, Vector3(0.16, 0.38, 0.17), Vector3(0.0, -0.17, 0.0), yellow_j)
		_add_box(arm, Vector3(0.17, 0.08, 0.18), Vector3(0.0, -0.06, 0.0), orange)
		_add_box(arm, Vector3(0.14, 0.13, 0.15), Vector3(0.0, -0.42, 0.0), white)
	
	for leg in [l_leg, r_leg]:
		_add_box(leg, Vector3(0.19, 0.54, 0.20), Vector3(0.0, -0.27, 0.0), denim)
		_add_box(leg, Vector3(0.20, 0.12, 0.25), Vector3(0.0, -0.63, -0.025), brown)

# ── SKIN 8: MONOCHROME BLACK CAP AGENT ───────────────────────────────────────
static func _build_mono_cap(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var pale := _mat(Color("#dde2e8"), 0.45, 0.0)
	var black := _mat(Color("#15171c"), 0.50, 0.08)
	var denim := _mat(Color("#252932"), 0.70, 0.05)
	var white := _mat(Color("#f4f6f9"), 0.45, 0.0)
	var red := _mat(Color("#d92b2b"), 0.45, 0.0)
	var ink := _mat(Color("#111114"), 0.4, 0.0)
	
	_add_box(torso, Vector3(0.45, 0.56, 0.24), Vector3.ZERO, black)
	_add_box(torso, Vector3(0.018, 0.50, 0.02), Vector3(0.0, 0.0, -0.122), white)
	_add_box(torso, Vector3(0.20, 0.04, 0.22), Vector3(0.0, 0.27, 0.0), black)
	
	# Pale Classic Head + Black Baseball Cap
	_add_cyl(head, 0.145, 0.145, 0.26, Vector3(0.0, 0.14, 0.0), pale)
	_add_classic_face(head, ink, true)
	_add_cyl(head, 0.155, 0.16, 0.11, Vector3(0.0, 0.275, 0.0), black)
	_add_box(head, Vector3(0.24, 0.022, 0.15), Vector3(0.0, 0.23, -0.16), black)
	_add_box(head, Vector3(0.08, 0.025, 0.015), Vector3(0.0, 0.28, -0.158), white)
	
	for arm in [l_arm, r_arm]:
		_add_box(arm, Vector3(0.15, 0.36, 0.16), Vector3(0.0, -0.16, 0.0), black)
		_add_box(arm, Vector3(0.14, 0.14, 0.14), Vector3(0.0, -0.41, 0.0), white)
	
	for leg in [l_leg, r_leg]:
		_add_box(leg, Vector3(0.19, 0.54, 0.20), Vector3(0.0, -0.27, 0.0), denim)
		_add_box(leg, Vector3(0.20, 0.11, 0.25), Vector3(0.0, -0.63, -0.02), white)
		_add_box(leg, Vector3(0.205, 0.055, 0.08), Vector3(0.0, -0.64, -0.11), red)

# ── SKIN 9: VALKYRIE CANNON BLASTER ──────────────────────────────────────────
static func _build_valkyrie_cannon(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var tan_skin := _mat(Color("#d9aa7e"), 0.48, 0.0)
	var blue_hair := _mat(Color("#1930d9"), 0.45, 0.15)
	var white := _mat(Color("#eff2f6"), 0.50, 0.05)
	var black := _mat(Color("#16181e"), 0.55, 0.1)
	var yellow := _mat(Color("#f2cc2c"), 0.50, 0.0)
	var crimson := _mat(Color("#9e1818"), 0.35, 0.35)
	var cannon_glow := _glow_mat(Color("#ff9d26"), Color("#ff5e12"), 2.4)
	var ink := _mat(Color("#121215"), 0.4, 0.0)
	
	# White Cyber Shirt + Yellow Pattern Tie + Belt
	_add_box(torso, Vector3(0.45, 0.55, 0.24), Vector3.ZERO, white)
	_add_box(torso, Vector3(0.06, 0.32, 0.025), Vector3(0.0, 0.04, -0.123), yellow)
	_add_box(torso, Vector3(0.46, 0.07, 0.26), Vector3(0.0, -0.24, 0.0), black)
	
	# Head + Blue Hair + White Valkyrie Wings
	_add_cyl(head, 0.145, 0.145, 0.26, Vector3(0.0, 0.14, 0.0), tan_skin)
	_add_classic_face(head, ink, false)
	_add_box(head, Vector3(0.28, 0.11, 0.28), Vector3(0.0, 0.27, 0.0), blue_hair)
	for sx in [-0.08, 0.0, 0.08]:
		var s := _add_box(head, Vector3(0.06, 0.15, 0.07), Vector3(sx, 0.34, -0.06), blue_hair)
		s.rotation_degrees.z = -sx * 140.0
	for wx in [-1.0, 1.0]:
		var wing := _add_box(head, Vector3(0.03, 0.24, 0.12), Vector3(wx * 0.175, 0.28, 0.02), white)
		wing.rotation_degrees = Vector3(18.0, 0.0, -wx * 22.0)
	
	# Left Bare Arm
	_add_box(l_arm, Vector3(0.15, 0.18, 0.16), Vector3(0.0, -0.08, 0.0), white)
	_add_cyl(l_arm, 0.065, 0.068, 0.30, Vector3(0.0, -0.30, 0.0), tan_skin)
	
	# Right Muscular White Cyber Sleeve + Giant Red Shoulder Plasma Cannon!
	_add_box(r_arm, Vector3(0.18, 0.42, 0.18), Vector3(0.0, -0.20, 0.0), white)
	var barrel := _add_cyl(r_arm, 0.16, 0.18, 0.72, Vector3(0.08, -0.10, -0.16), crimson)
	barrel.rotation_degrees.x = 90.0
	var muzzle_ring := _add_cyl(r_arm, 0.185, 0.185, 0.05, Vector3(0.08, -0.10, -0.52), yellow)
	muzzle_ring.rotation_degrees.x = 90.0
	var core := _add_cyl(r_arm, 0.11, 0.11, 0.04, Vector3(0.08, -0.10, -0.54), cannon_glow)
	core.rotation_degrees.x = 90.0
	
	# Black Pants & White Sneakers
	for leg in [l_leg, r_leg]:
		_add_box(leg, Vector3(0.19, 0.54, 0.20), Vector3(0.0, -0.27, 0.0), black)
		_add_box(leg, Vector3(0.20, 0.12, 0.25), Vector3(0.0, -0.63, -0.025), white)

# ── SKIN 10: CARDBOARD BOX BOT ───────────────────────────────────────────────
static func _build_cardboard_bot(torso: Node3D, head: Node3D, l_arm: Node3D, r_arm: Node3D, l_leg: Node3D, r_leg: Node3D) -> void:
	var box_col := _mat(Color("#ba8a56"), 0.85, 0.0)
	var box_dark := _mat(Color("#8c6238"), 0.85, 0.0)
	var pipe_grey := _mat(Color("#696f78"), 0.65, 0.15)
	var silver := _mat(Color("#cdd3db"), 0.25, 0.85)
	var black := _mat(Color("#141518"), 0.5, 0.0)
	var red := _mat(Color("#db2828"), 0.5, 0.0)
	var white := _mat(Color("#f2f4f7"), 0.5, 0.0)
	
	# Boxy Cardboard Torso + Flaps + Keypad Chest Panel
	_add_box(torso, Vector3(0.48, 0.56, 0.30), Vector3.ZERO, box_col)
	# Flaps
	var f_l := _add_box(torso, Vector3(0.14, 0.02, 0.28), Vector3(-0.27, 0.27, 0.0), box_dark)
	f_l.rotation_degrees.z = -15.0
	var f_r := _add_box(torso, Vector3(0.14, 0.02, 0.28), Vector3(0.27, 0.27, 0.0), box_dark)
	f_r.rotation_degrees.z = 15.0
	# Chest doodle label + keypad
	_add_box(torso, Vector3(0.14, 0.09, 0.02), Vector3(-0.08, 0.12, -0.155), box_dark)
	_add_box(torso, Vector3(0.11, 0.14, 0.02), Vector3(0.12, 0.06, -0.155), pipe_grey)
	_add_box(torso, Vector3(0.14, 0.03, 0.025), Vector3(0.0, -0.08, -0.156), silver)
	
	# Giant Cardboard Box Head + Marker Face + Dish Antennas
	_add_box(head, Vector3(0.36, 0.36, 0.34), Vector3(0.0, 0.19, 0.0), box_col)
	# Drawn black eyes & rectangle mouth (-Z)
	_add_box(head, Vector3(0.045, 0.065, 0.015), Vector3(-0.075, 0.23, -0.172), black)
	_add_box(head, Vector3(0.045, 0.065, 0.015), Vector3(0.075, 0.23, -0.172), black)
	_add_box(head, Vector3(0.13, 0.045, 0.015), Vector3(0.0, 0.11, -0.172), black)
	_add_box(head, Vector3(0.10, 0.022, 0.018), Vector3(0.0, 0.11, -0.174), box_dark)
	# Dish Ears & Bent Wire Antennas
	for dx in [-1.0, 1.0]:
		var dish := _add_cyl(head, 0.07, 0.03, 0.04, Vector3(dx * 0.19, 0.19, 0.0), silver)
		dish.rotation_degrees.z = dx * 90.0
	_add_cyl(head, 0.008, 0.008, 0.16, Vector3(0.0, 0.44, 0.0), silver)
	var ant_side := _add_cyl(head, 0.008, 0.008, 0.16, Vector3(0.24, 0.27, 0.0), silver)
	ant_side.rotation_degrees.z = -35.0
	
	# Ribbed Corrugated Pipe Arms + Black Claw Hands
	for arm in [l_arm, r_arm]:
		_add_cyl(arm, 0.075, 0.075, 0.36, Vector3(0.0, -0.18, 0.0), pipe_grey)
		_add_box(arm, Vector3(0.12, 0.12, 0.12), Vector3(0.0, -0.41, 0.0), black)
	
	# Pipe Legs & Bright Red Sneakers
	for leg in [l_leg, r_leg]:
		_add_cyl(leg, 0.088, 0.085, 0.52, Vector3(0.0, -0.26, 0.0), pipe_grey)
		_add_box(leg, Vector3(0.19, 0.12, 0.26), Vector3(0.0, -0.62, -0.025), red)
		_add_box(leg, Vector3(0.195, 0.04, 0.10), Vector3(0.0, -0.65, -0.11), white)

# ── FIRST-PERSON RIGHT HAND FOR SELECTED SKIN ────────────────────────────────
static func build_fp_arm(skin_idx: int, parent: Node3D) -> void:
	for c in parent.get_children():
		parent.remove_child(c)
		c.queue_free()
	
	var idx: int = clampi(skin_idx, 0, SKIN_DEFS.size() - 1)
	if idx == 0:
		# Steampunk brass gauntlet + glowing cyan core + bare arm
		var skin_mat := _mat(Color("#f5dec0"), 0.48, 0.0)
		var leather_mat := _mat(Color("#5b3b27"), 0.55, 0.08)
		var brass_mat := _mat(Color("#e09f26"), 0.24, 0.88)
		var bronze_mat := _mat(Color("#8c5c1d"), 0.32, 0.84)
		var glow_mat := _glow_mat(Color("#5ce6ff"), Color("#3ad6ff"), 2.0)
		
		_add_box(parent, Vector3(0.088, 0.088, 0.16), Vector3(0.0, 0.0, 0.14), skin_mat)
		_add_box(parent, Vector3(0.106, 0.106, 0.036), Vector3(0.0, 0.0, 0.045), leather_mat)
		_add_box(parent, Vector3(0.105, 0.105, 0.15), Vector3(0.0, 0.0, -0.045), brass_mat)
		_add_box(parent, Vector3(0.055, 0.025, 0.13), Vector3(0.0, 0.056, -0.045), brass_mat)
		var bez := _add_cyl(parent, 0.034, 0.034, 0.02, Vector3(-0.052, 0.015, -0.045), bronze_mat)
		bez.rotation_degrees.z = 90.0
		var core := _add_cyl(parent, 0.025, 0.025, 0.025, Vector3(-0.058, 0.015, -0.045), glow_mat)
		core.rotation_degrees.z = 90.0
		_add_box(parent, Vector3(0.095, 0.092, 0.105), Vector3(0.0, -0.002, -0.15), bronze_mat)
		_add_box(parent, Vector3(0.102, 0.036, 0.05), Vector3(0.0, 0.038, -0.15), brass_mat)
		return
	
	if idx == 1:
		# Knight: steel gauntlet + fiery golden sword extending forward!
		var gold := _mat(Color("#e8af2e"), 0.22, 0.90)
		var steel := _mat(Color("#3b414c"), 0.38, 0.80)
		var crimson := _mat(Color("#6b1616"), 0.42, 0.55)
		var glow := _glow_mat(Color("#ffe266"), Color("#ffb41a"), 1.6)
		_add_box(parent, Vector3(0.10, 0.10, 0.22), Vector3(0.0, 0.0, 0.06), crimson)
		_add_box(parent, Vector3(0.105, 0.105, 0.12), Vector3(0.0, 0.0, -0.10), steel)
		var sword_p := Node3D.new()
		sword_p.position = Vector3(-0.02, 0.03, -0.14)
		sword_p.rotation_degrees = Vector3(-58.0, 12.0, -8.0)
		parent.add_child(sword_p)
		_add_box(sword_p, Vector3(0.14, 0.035, 0.04), Vector3(0.0, 0.04, 0.0), gold)
		_add_box(sword_p, Vector3(0.055, 0.52, 0.018), Vector3(0.0, 0.31, 0.0), glow)
		return
	
	if idx == 9:
		# Valkyrie Cannon: massive red plasma cannon barrel in right hand!
		var crimson := _mat(Color("#9e1818"), 0.35, 0.35)
		var yellow := _mat(Color("#f2cc2c"), 0.50, 0.0)
		var cannon_glow := _glow_mat(Color("#ff9d26"), Color("#ff5e12"), 2.2)
		var bar := _add_cyl(parent, 0.09, 0.105, 0.44, Vector3(0.01, -0.01, -0.02), crimson)
		bar.rotation_degrees.x = 90.0
		var ring := _add_cyl(parent, 0.098, 0.098, 0.03, Vector3(0.01, -0.01, -0.24), yellow)
		ring.rotation_degrees.x = 90.0
		var c := _add_cyl(parent, 0.06, 0.06, 0.02, Vector3(0.01, -0.01, -0.25), cannon_glow)
		c.rotation_degrees.x = 90.0
		return
	
	# Generic themed arm styles matching each skin's sleeve + cuff + hand colors!
	var col_sleeve := Color("#181b20")
	var col_cuff := Color("#181b20")
	var col_hand := Color("#f5dec0")
	var cuff_glow := false
	match idx:
		2: # Classic Noob
			col_sleeve = Color("#f4cf38"); col_cuff = Color("#f4cf38"); col_hand = Color("#f4cf38")
		3: # Scarf Runner
			col_sleeve = Color("#181b20"); col_cuff = Color("#c99d7a"); col_hand = Color("#c99d7a")
		4: # Neon Hacker
			col_sleeve = Color("#15171b"); col_cuff = Color("#24ff4a"); col_hand = Color("#c49774"); cuff_glow = true
		5: # Beanie Girl
			col_sleeve = Color("#191b20"); col_cuff = Color("#f4dcc4"); col_hand = Color("#f4dcc4")
		6: # Blue Gamer
			col_sleeve = Color("#14171c"); col_cuff = Color("#3cbaff"); col_hand = Color("#ecc7a2"); cuff_glow = true
		7: # Yellow Jacket
			col_sleeve = Color("#edd024"); col_cuff = Color("#f06524"); col_hand = Color("#f5f7fa")
		8: # Mono Cap
			col_sleeve = Color("#15171c"); col_cuff = Color("#eff2f6"); col_hand = Color("#f4f6f9")
		10: # Cardboard Bot
			col_sleeve = Color("#696f78"); col_cuff = Color("#ba8a56"); col_hand = Color("#141518")
	
	var m_sleeve := _mat(col_sleeve, 0.5, 0.08)
	var m_cuff := _glow_mat(col_cuff, col_cuff, 2.0) if cuff_glow else _mat(col_cuff, 0.5, 0.08)
	var m_hand := _mat(col_hand, 0.48, 0.05)
	_add_box(parent, Vector3(0.095, 0.095, 0.24), Vector3(0.0, 0.0, 0.08), m_sleeve)
	_add_box(parent, Vector3(0.102, 0.102, 0.03), Vector3(0.0, 0.0, -0.05), m_cuff)
	_add_box(parent, Vector3(0.09, 0.09, 0.12), Vector3(0.0, 0.0, -0.13), m_hand)

# ── HELPERS ──────────────────────────────────────────────────────────────────
static func _add_classic_face(head: Node3D, ink: Material, happy: bool) -> void:
	for ex in [-0.045, 0.045]:
		var eye := _add_cyl(head, 0.015, 0.015, 0.02, Vector3(ex, 0.165, -0.142), ink)
		eye.rotation_degrees.x = 90.0
		eye.scale = Vector3(0.85, 1.0, 1.35)
	if not happy:
		var b := _add_box(head, Vector3(0.036, 0.011, 0.018), Vector3(-0.046, 0.195, -0.142), ink)
		b.rotation_degrees.z = -10.0
	_add_box(head, Vector3(0.068, 0.014, 0.018), Vector3(0.0, 0.088, -0.142), ink)
	var sl := _add_box(head, Vector3(0.032, 0.013, 0.018), Vector3(-0.042, 0.098, -0.140), ink)
	sl.rotation_degrees.z = -28.0
	var sr := _add_box(head, Vector3(0.034, 0.013, 0.018), Vector3(0.042, 0.098, -0.140), ink)
	sr.rotation_degrees.z = 28.0

static func _mat(col: Color, rough: float, met: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = met
	m.normal_enabled = true
	m.normal_texture = PBRTextures.get_fabric_normal()
	m.normal_scale = 0.42
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_scale = Vector3(3.2, 3.2, 3.2)
	m.rim_enabled = true
	m.rim = 0.25
	m.rim_tint = 0.65
	return m

static func _glow_mat(col: Color, em_col: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.2
	m.emission_enabled = true
	m.emission = em_col
	m.emission_energy_multiplier = energy
	return m

static func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

static func _add_cyl(parent: Node3D, top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = 14
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi
