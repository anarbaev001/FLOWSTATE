@tool
class_name SteampunkCharacter
extends Node3D

const PBRTextures = preload("res://pbr_textures.gd")

var torso_pivot: Node3D
var head_pivot: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D

var _built: bool = false

func _ready() -> void:
	if not _built:
		build_model()

func build_model() -> void:
	if _built:
		return
	_built = true
	
	for c in get_children():
		remove_child(c)
		c.queue_free()
	
	# Steampunk Gentleman Materials (matching reference character)
	var skin_mat := _mat(Color("#f5dec0"), 0.48, 0.0)
	var shirt_mat := _mat(Color("#eff3f8"), 0.65, 0.0)
	var vest_mat := _mat(Color("#1b3764"), 0.56, 0.14)
	var vest_pattern_mat := _mat(Color("#13284d"), 0.62, 0.1)
	var tie_mat := _mat(Color("#1c2028"), 0.42, 0.05)
	var pants_mat := _mat(Color("#1c2027"), 0.72, 0.05)
	var stripe_mat := _mat(Color("#4c5563"), 0.75, 0.05)
	var leather_mat := _mat(Color("#5b3b27"), 0.55, 0.08)
	var hat_band_mat := _mat(Color("#261913"), 0.48, 0.1)
	var brass_mat := _mat(Color("#e09f26"), 0.24, 0.88)
	var bronze_mat := _mat(Color("#8c5c1d"), 0.32, 0.84)
	var ink_mat := _mat(Color("#121316"), 0.35, 0.0)
	
	var glow_cyan_mat := StandardMaterial3D.new()
	glow_cyan_mat.albedo_color = Color("#5ce6ff")
	glow_cyan_mat.roughness = 0.14
	glow_cyan_mat.metallic = 0.2
	glow_cyan_mat.emission_enabled = true
	glow_cyan_mat.emission = Color("#3ad6ff")
	glow_cyan_mat.emission_energy_multiplier = 2.0
	
	# ── TORSO PIVOT (y = 1.02) ───────────────────────────────────────────────
	torso_pivot = Node3D.new()
	torso_pivot.name = "Torso"
	torso_pivot.position = Vector3(0.0, 1.02, 0.0)
	add_child(torso_pivot)
	
	# Main Navy Vest Body
	_add_box(torso_pivot, Vector3(0.46, 0.56, 0.25), Vector3(0.0, 0.0, 0.0), vest_mat)
	# Embroidered Brocade Shoulder Panels
	_add_box(torso_pivot, Vector3(0.13, 0.54, 0.26), Vector3(-0.15, 0.01, 0.0), vest_pattern_mat)
	_add_box(torso_pivot, Vector3(0.13, 0.54, 0.26), Vector3(0.15, 0.01, 0.0), vest_pattern_mat)
	
	# Crisp White Shirt Collar V-Front & Tie (-Z faces forward)
	_add_box(torso_pivot, Vector3(0.16, 0.17, 0.025), Vector3(0.0, 0.195, -0.122), shirt_mat)
	_add_box(torso_pivot, Vector3(0.18, 0.05, 0.20), Vector3(0.0, 0.265, -0.02), shirt_mat)
	_add_box(torso_pivot, Vector3(0.055, 0.22, 0.032), Vector3(0.0, 0.16, -0.128), tie_mat)
	
	# Gold Waistcoat Buttons (3 vertical buttons down -Z chest)
	for by in [0.02, -0.06, -0.14]:
		var btn := _add_cyl(torso_pivot, 0.015, 0.015, 0.022, Vector3(0.0, by, -0.132), brass_mat)
		btn.rotation_degrees.x = 90.0
	
	# Curved Gold Pocket Watch Chain on Vest Right
	var chain := MeshInstance3D.new()
	var chain_m := TorusMesh.new()
	chain_m.inner_radius = 0.045
	chain_m.outer_radius = 0.056
	chain.mesh = chain_m
	chain.position = Vector3(0.065, -0.05, -0.128)
	chain.rotation_degrees = Vector3(90.0, 0.0, -25.0)
	chain.scale = Vector3(1.1, 1.0, 0.75)
	chain.material_override = brass_mat
	torso_pivot.add_child(chain)
	_add_box(torso_pivot, Vector3(0.045, 0.018, 0.02), Vector3(0.12, -0.035, -0.13), brass_mat)
	
	# Brown Leather Waist Belt & Shiny Brass Buckle
	_add_box(torso_pivot, Vector3(0.48, 0.085, 0.275), Vector3(0.0, -0.245, 0.0), leather_mat)
	_add_box(torso_pivot, Vector3(0.095, 0.105, 0.03), Vector3(0.0, -0.245, -0.132), brass_mat)
	_add_box(torso_pivot, Vector3(0.05, 0.06, 0.035), Vector3(0.0, -0.245, -0.133), hat_band_mat)
	
	# Back Tailcoat/Vest Detail
	_add_box(torso_pivot, Vector3(0.32, 0.40, 0.025), Vector3(0.0, -0.03, 0.125), vest_pattern_mat)
	_add_box(torso_pivot, Vector3(0.12, 0.03, 0.03), Vector3(0.0, -0.15, 0.13), brass_mat)
	
	# ── HEAD PIVOT (top hat + goggles + smirk face) ──────────────────────────
	head_pivot = Node3D.new()
	head_pivot.name = "Head"
	head_pivot.position = Vector3(0.0, 0.30, 0.0)
	torso_pivot.add_child(head_pivot)
	
	# Smooth Cream Block/Cylinder Head
	var head_cyl := _add_cyl(head_pivot, 0.145, 0.145, 0.27, Vector3(0.0, 0.14, 0.0), skin_mat)
	head_cyl.scale = Vector3(1.04, 1.0, 1.02)
	var head_dome := MeshInstance3D.new()
	var dome_m := SphereMesh.new()
	dome_m.radius = 0.145
	dome_m.height = 0.09
	head_dome.mesh = dome_m
	head_dome.position = Vector3(0.0, 0.27, 0.0)
	head_dome.scale = Vector3(1.04, 1.0, 1.02)
	head_dome.material_override = skin_mat
	head_pivot.add_child(head_dome)
	
	# Classic Roblox Smirk Face (-Z front)
	# Eyes
	var eye_l := _add_cyl(head_pivot, 0.015, 0.015, 0.02, Vector3(-0.046, 0.165, -0.142), ink_mat)
	eye_l.rotation_degrees.x = 90.0
	eye_l.scale = Vector3(0.85, 1.0, 1.35)
	var eye_r := _add_cyl(head_pivot, 0.015, 0.015, 0.02, Vector3(0.046, 0.168, -0.142), ink_mat)
	eye_r.rotation_degrees.x = 90.0
	eye_r.scale = Vector3(0.85, 1.0, 1.35)
	# Cocky Smirk Brow
	var brow_l := _add_box(head_pivot, Vector3(0.038, 0.011, 0.018), Vector3(-0.048, 0.196, -0.142), ink_mat)
	brow_l.rotation_degrees.z = -12.0
	# Curved Smile
	var smile_c := _add_box(head_pivot, Vector3(0.068, 0.014, 0.018), Vector3(0.0, 0.088, -0.142), ink_mat)
	var smile_l := _add_box(head_pivot, Vector3(0.032, 0.013, 0.018), Vector3(-0.042, 0.097, -0.140), ink_mat)
	smile_l.rotation_degrees.z = -28.0
	var smile_r := _add_box(head_pivot, Vector3(0.036, 0.013, 0.018), Vector3(0.044, 0.100, -0.140), ink_mat)
	smile_r.rotation_degrees.z = 32.0
	
	# Brown Steampunk Top Hat
	var hat_brim := _add_cyl(head_pivot, 0.225, 0.235, 0.022, Vector3(0.0, 0.275, 0.0), leather_mat)
	hat_brim.scale = Vector3(1.02, 1.0, 1.06)
	_add_cyl(head_pivot, 0.175, 0.155, 0.23, Vector3(0.0, 0.39, 0.0), leather_mat)
	_add_cyl(head_pivot, 0.166, 0.162, 0.055, Vector3(0.0, 0.312, 0.0), hat_band_mat)
	
	# Front Glowing Cyan Goggles Mounted on Hatband (-Z)
	for gx in [-0.056, 0.056]:
		var g_rim := _add_cyl(head_pivot, 0.045, 0.045, 0.04, Vector3(gx, 0.335, -0.145), brass_mat)
		g_rim.rotation_degrees.x = 90.0
		g_rim.rotation_degrees.y = -12.0 if gx < 0.0 else 12.0
		var g_lens := MeshInstance3D.new()
		var lm := SphereMesh.new()
		lm.radius = 0.034
		lm.height = 0.04
		g_lens.mesh = lm
		g_lens.position = Vector3(gx, 0.335, -0.162)
		g_lens.scale = Vector3(1.0, 1.0, 0.45)
		g_lens.material_override = glow_cyan_mat
		head_pivot.add_child(g_lens)
	_add_box(head_pivot, Vector3(0.045, 0.016, 0.022), Vector3(0.0, 0.335, -0.160), brass_mat)
	
	# ── ARMS WITH BRASS STEAMPUNK GAUNTLETS ──────────────────────────────────
	left_arm_pivot = _build_steampunk_arm(-1.0, skin_mat, shirt_mat, leather_mat, brass_mat, bronze_mat, glow_cyan_mat)
	left_arm_pivot.name = "LeftArm"
	left_arm_pivot.position = Vector3(-0.32, 0.22, 0.0)
	torso_pivot.add_child(left_arm_pivot)
	
	right_arm_pivot = _build_steampunk_arm(1.0, skin_mat, shirt_mat, leather_mat, brass_mat, bronze_mat, glow_cyan_mat)
	right_arm_pivot.name = "RightArm"
	right_arm_pivot.position = Vector3(0.32, 0.22, 0.0)
	torso_pivot.add_child(right_arm_pivot)
	
	# ── LEGS (CHARCOAL PINSTRIPE TROUSERS + STEAMPUNK BOOTS) ─────────────────
	left_leg_pivot = _build_steampunk_leg(-1.0, pants_mat, stripe_mat, leather_mat, brass_mat, bronze_mat, glow_cyan_mat)
	left_leg_pivot.name = "LeftLeg"
	left_leg_pivot.position = Vector3(-0.12, 0.72, 0.0)
	add_child(left_leg_pivot)
	
	right_leg_pivot = _build_steampunk_leg(1.0, pants_mat, stripe_mat, leather_mat, brass_mat, bronze_mat, glow_cyan_mat)
	right_leg_pivot.name = "RightLeg"
	right_leg_pivot.position = Vector3(0.12, 0.72, 0.0)
	add_child(right_leg_pivot)

func _build_steampunk_arm(side: float, skin_mat: Material, shirt_mat: Material, leather_mat: Material, brass_mat: Material, bronze_mat: Material, glow_mat: Material) -> Node3D:
	var arm_root := Node3D.new()
	
	# White Shirt Shoulder Sleeve Rim
	_add_cyl(arm_root, 0.088, 0.085, 0.055, Vector3(0.0, -0.015, 0.0), shirt_mat)
	# Bare Bicep Upper Arm
	_add_cyl(arm_root, 0.075, 0.078, 0.20, Vector3(0.0, -0.12, 0.0), skin_mat)
	
	# Heavy Gold & Leather Steampunk Forearm Gauntlet
	_add_cyl(arm_root, 0.095, 0.088, 0.05, Vector3(0.0, -0.22, 0.0), leather_mat)
	_add_cyl(arm_root, 0.092, 0.082, 0.20, Vector3(0.0, -0.32, 0.0), brass_mat)
	# Armor shoulder ridge & bronze plate
	_add_box(arm_root, Vector3(0.07, 0.16, 0.12), Vector3(side * 0.065, -0.31, 0.0), brass_mat)
	_add_box(arm_root, Vector3(0.11, 0.04, 0.16), Vector3(0.0, -0.38, 0.0), bronze_mat)
	
	# Glowing Cyan Energy Orb Core on Outer Forearm
	var bezel := _add_cyl(arm_root, 0.042, 0.042, 0.025, Vector3(side * 0.092, -0.30, 0.0), bronze_mat)
	bezel.rotation_degrees.z = 90.0
	var core := MeshInstance3D.new()
	var cm := SphereMesh.new()
	cm.radius = 0.032
	cm.height = 0.05
	core.mesh = cm
	core.position = Vector3(side * 0.102, -0.30, 0.0)
	core.scale = Vector3(0.55, 1.0, 1.0)
	core.material_override = glow_mat
	arm_root.add_child(core)
	
	# Armored Golden Glove Fist
	_add_box(arm_root, Vector3(0.11, 0.11, 0.12), Vector3(0.0, -0.455, 0.0), bronze_mat)
	_add_box(arm_root, Vector3(0.12, 0.05, 0.13), Vector3(0.0, -0.43, -0.005), brass_mat)
	
	return arm_root

func _build_steampunk_leg(side: float, pants_mat: Material, stripe_mat: Material, leather_mat: Material, brass_mat: Material, bronze_mat: Material, glow_mat: Material) -> Node3D:
	var leg_root := Node3D.new()
	
	# Charcoal Pinstripe Trousers Upper Leg
	_add_box(leg_root, Vector3(0.185, 0.36, 0.205), Vector3(0.0, -0.18, 0.0), pants_mat)
	for sx in [-0.055, 0.0, 0.055]:
		_add_box(leg_root, Vector3(0.009, 0.355, 0.212), Vector3(sx, -0.18, 0.0), stripe_mat)
	
	# Brown Leather Boot Cuff & Straps
	_add_box(leg_root, Vector3(0.205, 0.06, 0.225), Vector3(0.0, -0.37, 0.0), leather_mat)
	_add_box(leg_root, Vector3(0.195, 0.22, 0.215), Vector3(0.0, -0.49, 0.0), leather_mat)
	
	# Horizontal Straps & Brass Buckles on Boot Shin
	for sy in [-0.42, -0.52]:
		_add_box(leg_root, Vector3(0.212, 0.03, 0.228), Vector3(0.0, sy, 0.0), bronze_mat)
		_add_box(leg_root, Vector3(0.04, 0.036, 0.02), Vector3(0.0, sy, -0.115), brass_mat)
	
	# Brass Outer Boot Gear Accent & Cyan Glow Core
	var ankle_gear := _add_cyl(leg_root, 0.04, 0.04, 0.025, Vector3(side * 0.102, -0.54, 0.0), brass_mat)
	ankle_gear.rotation_degrees.z = 90.0
	var ankle_orb := MeshInstance3D.new()
	var om := SphereMesh.new()
	om.radius = 0.024
	om.height = 0.035
	ankle_orb.mesh = om
	ankle_orb.position = Vector3(side * 0.11, -0.54, 0.0)
	ankle_orb.scale = Vector3(0.5, 1.0, 1.0)
	ankle_orb.material_override = glow_mat
	leg_root.add_child(ankle_orb)
	
	# Armored Brass & Leather Steampunk Boot Foot (-Z toe)
	_add_box(leg_root, Vector3(0.205, 0.11, 0.27), Vector3(0.0, -0.645, -0.025), leather_mat)
	_add_box(leg_root, Vector3(0.215, 0.065, 0.13), Vector3(0.0, -0.668, -0.105), brass_mat)
	_add_box(leg_root, Vector3(0.215, 0.035, 0.285), Vector3(0.0, -0.702, -0.025), bronze_mat)
	
	return leg_root

func _mat(col: Color, rough: float, met: float) -> StandardMaterial3D:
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

func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _add_cyl(parent: Node3D, top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = 16
	mi.mesh = cm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi
