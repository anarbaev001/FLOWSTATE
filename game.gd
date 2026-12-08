extends Node3D

const MAPS: Array[String] = ["WINTER", "CITY", "FOREST", "DESERT / DUST ARENA"]
const SIZES: Array[String] = ["SMALL", "MEDIUM", "BIG"]
const BOT_COUNTS: Array[int] = [20, 22, 25]

var world: Node3D
var player: CharacterBody3D
var camera: Camera3D
var overlay: CanvasLayer
var menu_panel: PanelContainer
var map_index: int = 3
var size_index: int = 1
var bot_count: int = 22
var health: float = 100.0
var ammo: int = 30
var reserve: int = 120
var weapon: String = "AK-47"
var fire_cooldown: float = 0.0
var reload_time: float = 0.0
var hud_label: Label
var status_label: Label
var bots: Array[CharacterBody3D] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var pitch: float = 0.0
var move_input: Vector2 = Vector2.ZERO
var jump_requested: bool = false
var vault_requested: bool = false
var air_jumps_left: int = 1
var wall_run_time: float = 0.0
var slide_time: float = 0.0
var jump_origin_y: float = 0.0
var was_grounded: bool = true
var hit_marker_time: float = 0.0
var menu_open: bool = true

func _ready() -> void:
	rng.randomize()
	build_interface()
	build_player()
	show_menu()

func _input(event: InputEvent) -> void:
	if not menu_open:
		if event is InputEventKey:
			if event.physical_keycode == KEY_W:
				move_input.y = -1.0 if event.pressed else (1.0 if Input.is_key_pressed(KEY_S) else 0.0)
			elif event.physical_keycode == KEY_S:
				move_input.y = 1.0 if event.pressed else (-1.0 if Input.is_key_pressed(KEY_W) else 0.0)
			elif event.physical_keycode == KEY_A:
				move_input.x = -1.0 if event.pressed else (1.0 if Input.is_key_pressed(KEY_D) else 0.0)
			elif event.physical_keycode == KEY_D:
				move_input.x = 1.0 if event.pressed else (-1.0 if Input.is_key_pressed(KEY_A) else 0.0)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not menu_open:
		player.rotate_y(-event.relative.x * 0.0022)
		pitch = clampf(pitch - event.relative.y * 0.0022, -1.45, 1.45)
		camera.rotation.x = pitch
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if menu_open:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				menu_open = false
				menu_panel.visible = false
			else:
				show_menu()
		elif not menu_open:
			if event.keycode == KEY_Y:
				shoot()
			elif event.keycode == KEY_SPACE:
				jump_requested = true
			elif event.keycode == KEY_E:
				vault_requested = true
			elif event.keycode == KEY_R:
				reload_gun()
			elif event.keycode == KEY_1:
				weapon = "AK-47"
				update_hud("AK-47 equipped")
			elif event.keycode == KEY_2:
				weapon = "SNIPER"
				update_hud("Sniper equipped")
			elif event.keycode == KEY_3:
				weapon = "PISTOL"
				update_hud("Pistol equipped")

func _physics_process(delta: float) -> void:
	if menu_open:
		return
	move_player(delta)
	update_bots(delta)

func _process(delta: float) -> void:
	if menu_open:
		return
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	reload_time = maxf(0.0, reload_time - delta)
	hit_marker_time = maxf(0.0, hit_marker_time - delta)
	update_hud()

func build_interface() -> void:
	overlay = CanvasLayer.new()
	add_child(overlay)
	var cross: Label = Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size", 30)
	cross.add_theme_color_override("font_color", Color(0.9, 0.96, 0.89))
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.position = Vector2(-9, -22)
	overlay.add_child(cross)
	hud_label = Label.new()
	hud_label.position = Vector2(24, 20)
	hud_label.add_theme_font_size_override("font_size", 19)
	hud_label.add_theme_color_override("font_color", Color(0.86, 0.96, 0.90))
	overlay.add_child(hud_label)
	status_label = Label.new()
	status_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	status_label.position = Vector2(-210, -92)
	status_label.add_theme_font_size_override("font_size", 19)
	status_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
	overlay.add_child(status_label)
	menu_panel = PanelContainer.new()
	menu_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu_panel.position = Vector2(-245, -235)
	menu_panel.custom_minimum_size = Vector2(490, 470)
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.065, 0.97)
	style.border_color = Color(0.60, 0.75, 0.50)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	menu_panel.add_theme_stylebox_override("panel", style)
	overlay.add_child(menu_panel)

func show_menu() -> void:
	menu_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu_panel.visible = true
	for child: Node in menu_panel.get_children():
		child.queue_free()
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	menu_panel.add_child(box)
	var title: Label = Label.new()
	title.text = "DUSTFRONT  //  BATTLEGROUND"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 23)
	box.add_child(title)
	var subtitle: Label = Label.new()
	subtitle.text = "FIRST-PERSON COMBAT  •  20–25 HOSTILE BOTS"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	box.add_child(subtitle)
	add_menu_choice(box, "MAP:  " + MAPS[map_index], func() -> void:
		map_index = (map_index + 1) % MAPS.size()
		show_menu()
	)
	add_menu_choice(box, "MAP SIZE:  " + SIZES[size_index], func() -> void:
		size_index = (size_index + 1) % SIZES.size()
		show_menu()
	)
	add_menu_choice(box, "BOT COUNT:  " + str(BOT_COUNTS[size_index]) + "  (20–25)", func() -> void:
		bot_count = BOT_COUNTS[size_index]
		status_label.text = "Bot count set to " + str(bot_count)
		show_menu()
	)
	var note: Label = Label.new()
	note.text = "WASD move   •   Mouse aim   •   SPACE jump / double jump\nSHIFT sprint   •   CTRL slide   •   E vault / climb\nY fire   •   R reload   •   1 AK-47   •   2 Sniper\nESC menu / release cursor"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 15)
	box.add_child(note)
	var start: Button = Button.new()
	start.text = "DEPLOY TO BATTLE"
	start.custom_minimum_size.y = 48
	start.add_theme_font_size_override("font_size", 19)
	start.pressed.connect(start_match)
	box.add_child(start)

func add_menu_choice(box: VBoxContainer, text: String, callback: Callable) -> void:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size.y = 42
	button.pressed.connect(callback)
	box.add_child(button)

func start_match() -> void:
	bot_count = BOT_COUNTS[size_index]
	if world != null:
		world.queue_free()
	world = Node3D.new()
	world.name = "CombatArena"
	add_child(world)
	build_map()
	spawn_bots()
	player.global_position = Vector3(0, 1.1, 16)
	health = 100.0
	ammo = 30
	reserve = 120
	weapon = "AK-47"
	menu_open = false
	menu_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	update_hud("Match started — " + MAPS[map_index])

func build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.floor_snap_length = 0.3
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	var collision: CollisionShape3D = CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	player.add_child(collision)
	camera = Camera3D.new()
	camera.position.y = 1.58
	camera.current = true
	camera.fov = 82.0
	player.add_child(camera)
	add_child(player)

func build_map() -> void:
	var colors: Dictionary = {
		"WINTER": [Color(0.72, 0.83, 0.86), Color(0.78, 0.84, 0.83), Color(0.32, 0.43, 0.48)],
		"CITY": [Color(0.34, 0.39, 0.42), Color(0.53, 0.49, 0.42), Color(0.26, 0.31, 0.34)],
		"FOREST": [Color(0.13, 0.31, 0.19), Color(0.30, 0.28, 0.19), Color(0.10, 0.20, 0.15)],
		"DESERT / DUST ARENA": [Color(0.65, 0.52, 0.34), Color(0.72, 0.59, 0.40), Color(0.52, 0.39, 0.26)]
	}
	var palette: Array = colors[MAPS[map_index]]
	var environment: WorldEnvironment = WorldEnvironment.new()
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: Sky = Sky.new()
	var sky_mat: ProceduralSkyMaterial = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.23, 0.38, 0.52) if map_index != 0 else Color(0.32, 0.49, 0.63)
	sky_mat.sky_horizon_color = Color(0.78, 0.70, 0.56)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.72, 0.76)
	env.ambient_light_energy = 0.8
	environment.environment = env
	world.add_child(environment)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -32, 0)
	sun.light_energy = 1.5
	world.add_child(sun)
	var map_scale: float = [0.72, 1.0, 1.38][size_index]
	make_box("Ground", Vector3(0, -0.5, 0), Vector3(60 * map_scale, 1, 60 * map_scale), palette[1], true)
	var wall_color: Color = palette[0]
	# Dust-arena inspired twin lanes, central mid cover, long sightlines and bombsite courtyards.
	make_box("A Long outer wall", Vector3(-8, 2, -18), Vector3(2, 4, 30), wall_color, true)
	make_box("A Long opposite wall", Vector3(8, 2, -18), Vector3(2, 4, 30), wall_color, true)
	make_box("A Long end", Vector3(0, 2, -33), Vector3(18, 4, 2), wall_color, true)
	make_box("B lane left", Vector3(-22, 2, 3), Vector3(18, 4, 2), wall_color, true)
	make_box("B lane right", Vector3(-22, 2, 13), Vector3(18, 4, 2), wall_color, true)
	make_box("B site far", Vector3(-32, 2, 8), Vector3(2, 4, 12), wall_color, true)
	make_box("Mid arch wall left", Vector3(13, 2, 0), Vector3(2, 4, 28), wall_color, true)
	make_box("Mid arch wall right", Vector3(24, 2, -2), Vector3(2, 4, 24), wall_color, true)
	make_box("Mid divider", Vector3(19, 2, 5), Vector3(10, 4, 2), wall_color, true)
	make_box("Spawn cover", Vector3(0, 1, 8), Vector3(4, 2, 2), palette[2], true)
	for i: int in range(5):
		var z: float = -25.0 + float(i) * 9.0
		make_box("Long crate " + str(i), Vector3(-3.0, 0.8, z), Vector3(2.2, 1.6, 2.0), palette[2], true)
		make_box("Mid cover " + str(i), Vector3(18.0, 0.65, -13.0 + float(i) * 7.0), Vector3(2.5, 1.3, 2.5), palette[2], true)
	for i: int in range(8):
		var x: float = rng.randf_range(-27.0, 27.0)
		var z: float = rng.randf_range(-27.0, 26.0)
		if absf(x) < 10.0 and z > 10.0:
			continue
		make_box("Scattered cover " + str(i), Vector3(x, 0.75, z), Vector3(rng.randf_range(1.5, 3.0), 1.5, rng.randf_range(1.5, 3.0)), palette[2], true)
	if map_index == 0:
		for i: int in range(18):
			var rock_x: float = rng.randf_range(-27.0, 27.0)
			var rock_z: float = rng.randf_range(-27.0, 27.0)
			make_box("Snow ridge", Vector3(rock_x, 1.7, rock_z), Vector3(5, 3.4, 5), Color(0.90, 0.95, 0.96), true)
	elif map_index == 1:
		for i: int in range(12):
			var x: float = -25.0 + float(i % 4) * 16.0
			var z: float = -25.0 + float(i / 4) * 20.0
			make_box("City block", Vector3(x, 4, z), Vector3(7, 8, 7), palette[2], true)
	elif map_index == 2:
		for i: int in range(24):
			var x: float = rng.randf_range(-27.0, 27.0)
			var z: float = rng.randf_range(-27.0, 27.0)
			make_cylinder("Forest trunk", Vector3(x, 2, z), 0.45, 4, Color(0.24, 0.16, 0.09), true)
			make_sphere("Forest canopy", Vector3(x, 4.6, z), 2.4, Color(0.12, 0.31, 0.15), false)
	elif map_index == 3:
		# Elevated sandstone ridges create risky drops; fall damage is based on landing height.
		make_box("Dust ridge left", Vector3(-28, 4, -20), Vector3(8, 8, 22), Color(0.56, 0.38, 0.23), true)
		make_box("Dust ridge right", Vector3(28, 5, 18), Vector3(9, 10, 18), Color(0.62, 0.43, 0.27), true)
		make_box("Short A ramp", Vector3(5, 1.5, -25), Vector3(7, 3, 8), Color(0.75, 0.60, 0.41), true)
	var hill: StaticBody3D = StaticBody3D.new()
	hill.name = "Practice hill"
	var hill_shape: CollisionShape3D = CollisionShape3D.new()
	var hill_mesh: BoxShape3D = BoxShape3D.new()
	hill_mesh.size = Vector3(12, 16, 12)
	hill_shape.shape = hill_mesh
	hill_shape.position = Vector3(-42, 8, 0)
	hill.add_child(hill_shape)
	world.add_child(hill)
	var hill_visual: MeshInstance3D = MeshInstance3D.new()
	var hm: BoxMesh = BoxMesh.new()
	hm.size = Vector3(12, 16, 12)
	hill_visual.mesh = hm
	hill_visual.position = Vector3(-42, 8, 0)
	var hmat: StandardMaterial3D = StandardMaterial3D.new()
	hmat.albedo_color = wall_color.darkened(0.15)
	hill_visual.material_override = hmat
	world.add_child(hill_visual)

func make_box(label: String, position: Vector3, dimensions: Vector3, color: Color, solid: bool) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = label
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = dimensions
	mesh_node.mesh = mesh
	mesh_node.position = position
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	mesh_node.material_override = material
	world.add_child(mesh_node)
	if solid:
		var body: StaticBody3D = StaticBody3D.new()
		body.position = position
		var shape: CollisionShape3D = CollisionShape3D.new()
		var box_shape: BoxShape3D = BoxShape3D.new()
		box_shape.size = dimensions
		shape.shape = box_shape
		body.add_child(shape)
		world.add_child(body)

func make_cylinder(label: String, position: Vector3, radius: float, height: float, color: Color, solid: bool) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = label
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh_node.mesh = mesh
	mesh_node.position = position
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	mesh_node.material_override = material
	world.add_child(mesh_node)
	if solid:
		var body: StaticBody3D = StaticBody3D.new()
		body.position = position
		var shape: CollisionShape3D = CollisionShape3D.new()
		var cylinder_shape: CylinderShape3D = CylinderShape3D.new()
		cylinder_shape.radius = radius
		cylinder_shape.height = height
		shape.shape = cylinder_shape
		body.add_child(shape)
		world.add_child(body)

func make_sphere(label: String, position: Vector3, radius: float, color: Color, solid: bool) -> void:
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = label
	var mesh: SphereMesh = SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh_node.mesh = mesh
	mesh_node.position = position
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	mesh_node.material_override = material
	world.add_child(mesh_node)

func spawn_bots() -> void:
	bots.clear()
	for i: int in range(bot_count):
		var bot: CharacterBody3D = CharacterBody3D.new()
		bot.name = "HostileBot_%02d" % i
		bot.set_meta("health", 100.0)
		bot.set_meta("think", rng.randf_range(0.1, 1.0))
		bot.set_meta("wander", Vector3(rng.randf_range(-26.0, 26.0), 0, rng.randf_range(-27.0, 27.0)))
		var shape: CollisionShape3D = CollisionShape3D.new()
		var capsule: CapsuleShape3D = CapsuleShape3D.new()
		capsule.radius = 0.38
		capsule.height = 1.8
		shape.shape = capsule
		shape.position.y = 0.9
		bot.add_child(shape)
		var torso: MeshInstance3D = MeshInstance3D.new()
		var torso_mesh: CapsuleMesh = CapsuleMesh.new()
		torso_mesh.radius = 0.36
		torso_mesh.height = 1.8
		torso.mesh = torso_mesh
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = Color(0.55, 0.17, 0.12) if i % 2 == 0 else Color(0.15, 0.28, 0.44)
		torso.material_override = mat
		bot.add_child(torso)
		var head: MeshInstance3D = MeshInstance3D.new()
		var head_mesh: SphereMesh = SphereMesh.new()
		head_mesh.radius = 0.22
		head_mesh.height = 0.44
		head.mesh = head_mesh
		head.position.y = 1.92
		var head_mat: StandardMaterial3D = StandardMaterial3D.new()
		head_mat.albedo_color = Color(0.72, 0.57, 0.42)
		head.material_override = head_mat
		bot.add_child(head)
		bot.position = Vector3(rng.randf_range(-27.0, 27.0), 0.05, rng.randf_range(-27.0, 27.0))
		world.add_child(bot)
		bots.append(bot)

func move_player(delta: float) -> void:
	var input_vector: Vector2 = move_input.normalized()
	var forward: Vector3 = -player.global_transform.basis.z
	var right: Vector3 = player.global_transform.basis.x
	var direction: Vector3 = (right * input_vector.x + forward * -input_vector.y).normalized()
	var is_sprinting: bool = Input.is_key_pressed(KEY_SHIFT)
	var is_sliding: bool = slide_time > 0.0
	if is_sliding:
		slide_time = maxf(0.0, slide_time - delta)
	var target_speed: float = 12.0 if is_sprinting else 7.0
	var acceleration: float = 13.0 if direction.length() > 0.0 else 3.5
	if is_sliding:
		target_speed = maxf(7.0, Vector2(player.velocity.x, player.velocity.z).length())
		acceleration = 1.5
	var horizontal: Vector3 = Vector3(player.velocity.x, 0.0, player.velocity.z)
	if direction.length() > 0.0:
		horizontal = horizontal.move_toward(direction * target_speed, acceleration * delta)
	else:
		horizontal = horizontal.move_toward(Vector3.ZERO, acceleration * delta)
	player.velocity.x = horizontal.x
	player.velocity.z = horizontal.z
	if player.is_on_floor():
		air_jumps_left = 1
		wall_run_time = 0.0
		if not was_grounded:
			var drop: float = jump_origin_y - player.global_position.y
			if drop > 3.0:
				var damage: float = (drop - 3.0) * 12.0
				health = maxf(0.0, health - damage)
				update_hud("Fall damage: -" + str(roundi(damage)) + " HP")
		was_grounded = true
		jump_origin_y = player.global_position.y
	else:
		player.velocity.y -= 22.0 * delta
		was_grounded = false
	if vault_requested:
		vault_requested = false
		try_vault()
	if jump_requested:
		jump_requested = false
		if player.is_on_floor():
			player.velocity.y = 8.3
			was_grounded = false
			jump_origin_y = player.global_position.y
			air_jumps_left = 1
		elif air_jumps_left > 0:
			player.velocity.y = 7.6
			air_jumps_left -= 1
			update_hud("DOUBLE JUMP")
	if Input.is_key_pressed(KEY_CTRL) and player.is_on_floor() and horizontal.length() > 5.5:
		slide_time = maxf(slide_time, 0.8)
	var wall_jump_normal: Vector3 = Vector3.ZERO
	if not player.is_on_floor() and horizontal.length() > 5.0:
		var wall_normal: Vector3 = find_wall_normal()
		if wall_normal != Vector3.ZERO and wall_run_time < 1.7:
			player.velocity.y = maxf(player.velocity.y, -1.4)
			wall_run_time += delta
			wall_jump_normal = wall_normal
	if jump_requested and wall_jump_normal != Vector3.ZERO:
		jump_requested = false
		player.velocity += wall_jump_normal * 5.5 + Vector3.UP * 7.5
	player.move_and_slide()
	if player.global_position.y < -20.0:
		player.global_position = Vector3(0, 2, 16)
		player.velocity = Vector3.ZERO
		health = maxf(1.0, health - 50.0)

func try_vault() -> void:
	var origin_low: Vector3 = camera.global_position - Vector3.UP * 0.45
	var forward: Vector3 = -camera.global_transform.basis.z
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var low_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin_low, origin_low + forward * 1.25)
	low_query.exclude = [player]
	var low_hit: Dictionary = space.intersect_ray(low_query)
	if low_hit.is_empty():
		return
	var origin_high: Vector3 = camera.global_position + Vector3.UP * 0.25
	var high_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin_high, origin_high + forward * 1.4)
	high_query.exclude = [player]
	var high_hit: Dictionary = space.intersect_ray(high_query)
	if high_hit.is_empty():
		player.velocity.y = maxf(player.velocity.y, 5.8)
		player.velocity += forward * 5.0
		update_hud("VAULT")
		return
	var head_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(camera.global_position + Vector3.UP * 0.8, camera.global_position + Vector3.UP * 0.8 + forward * 1.1)
	head_query.exclude = [player]
	if space.intersect_ray(head_query).is_empty():
		player.velocity.y = maxf(player.velocity.y, 7.5)
		player.velocity += forward * 3.5
		update_hud("CLIMB")

func find_wall_normal() -> Vector3:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var right: Vector3 = player.global_transform.basis.x
	var origin: Vector3 = player.global_position + Vector3.UP * 1.0
	for side: float in [-1.0, 1.0]:
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + right * side * 0.8)
		query.exclude = [player]
		var result: Dictionary = space.intersect_ray(query)
		if not result.is_empty():
			return result["normal"]
	return Vector3.ZERO

func shoot() -> void:
	if fire_cooldown > 0.0 or reload_time > 0.0:
		return
	if ammo <= 0:
		reload_gun()
		return
	ammo -= 1
	fire_cooldown = 0.095 if weapon == "AK-47" else (0.8 if weapon == "SNIPER" else 0.22)
	var spread: float = 0.018 if weapon == "SNIPER" else (0.045 if weapon == "AK-47" else 0.03)
	var direction: Vector3 = -camera.global_transform.basis.z
	direction = (direction + camera.global_transform.basis.x * rng.randf_range(-spread, spread) + camera.global_transform.basis.y * rng.randf_range(-spread, spread)).normalized()
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position + direction * 150.0)
	query.exclude = [player]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider is CharacterBody3D and collider.has_meta("health"):
			var damage: float = 100.0 if weapon == "SNIPER" else (34.0 if weapon == "AK-47" else 25.0)
			var remaining: float = float(collider.get_meta("health")) - damage
			collider.set_meta("health", remaining)
			hit_marker_time = 0.12
			if remaining <= 0.0:
				bots.erase(collider)
				collider.queue_free()
				status_label.text = "TARGET ELIMINATED  •  " + str(bots.size()) + " HOSTILES LEFT"
			else:
				status_label.text = "HIT  •  " + str(roundi(remaining)) + " HP"
	if hit_marker_time > 0:
		status_label.text = "✕  HIT"

func reload_gun() -> void:
	if reload_time > 0.0 or ammo >= 30 or reserve <= 0:
		return
	reload_time = 1.65 if weapon == "AK-47" else 2.1
	var needed: int = 30 - ammo
	var loaded: int = mini(needed, reserve)
	ammo += loaded
	reserve -= loaded
	update_hud("Reloading…")

func update_bots(delta: float) -> void:
	for bot: CharacterBody3D in bots:
		if not is_instance_valid(bot):
			continue
		var to_player: Vector3 = player.global_position - bot.global_position
		var distance: float = to_player.length()
		var think: float = float(bot.get_meta("think")) - delta
		if distance < 34.0:
			var direction: Vector3 = to_player.normalized()
			if distance > 8.0:
				bot.velocity.x = direction.x * 2.6
				bot.velocity.z = direction.z * 2.6
			else:
				bot.velocity.x = 0
				bot.velocity.z = 0
			bot.look_at(Vector3(player.global_position.x, bot.global_position.y, player.global_position.z))
			if think <= 0.0 and distance < 24.0:
				think = rng.randf_range(0.8, 1.7)
				if rng.randf() < 0.28:
					health = maxf(0.0, health - rng.randf_range(4.0, 11.0))
					status_label.text = "UNDER FIRE  •  -HP"
		else:
			var wander: Vector3 = bot.get_meta("wander")
			var diff: Vector3 = wander - bot.global_position
			if diff.length() < 2.0:
				wander = Vector3(rng.randf_range(-27.0, 27.0), 0, rng.randf_range(-27.0, 27.0))
				bot.set_meta("wander", wander)
			bot.velocity.x = diff.normalized().x * 1.3
			bot.velocity.z = diff.normalized().z * 1.3
		bot.set_meta("think", think)
		bot.velocity.y -= 22.0 * delta
		bot.move_and_slide()

func update_hud(message: String = "") -> void:
	if not message.is_empty():
		status_label.text = message
	var weapon_name: String = "AK-47" if weapon == "AK-47" else ("SNIPER" if weapon == "SNIPER" else "PISTOL")
	hud_label.text = "%s  |  %s  |  %s\nHP  %03d    AMMO  %02d / %03d    HOSTILES  %02d" % [MAPS[map_index], SIZES[size_index], weapon_name, roundi(health), ammo, reserve, bots.size()]
