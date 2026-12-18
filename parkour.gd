extends Node3D

const ParkourSkins = preload("res://parkour_skins.gd")

const LEVEL_SCENES: Array[String] = [
	"res://parkour_level.tscn",
	"res://parkour_level_2.tscn",
	"res://parkour_level_3.tscn",
	"res://parkour_level_4.tscn",
	"res://parkour_level_5.tscn",
	"res://parkour_level_6.tscn",
	"res://parkour_level_7.tscn",
	"res://parkour_level_8.tscn",
	"res://parkour_level_9.tscn",
	"res://parkour_level_10.tscn"
]

const LEVEL_NAMES_EN: Array[String] = [
	"1. Rooftop Flow", "2. Neon Switchbacks", "3. Skyline Gauntlet", "4. Kinetic Oscillation",
	"5. Phantom Precipice", "6. Spiral Citadel", "7. Gravity Rift", "8. Laser Vector",
	"9. Vortex of the Abyss", "10. Apex Zenith"
]
const LEVEL_NAMES_RU: Array[String] = [
	"1. Крыши Небоскрёбов", "2. Неоновый Зигзаг", "3. Высотный Вызов", "4. Маятник Скорости",
	"5. Призрачные Мосты", "6. Спиральная Цитадель", "7. Гравитационный Разлом", "8. Лазерный Вектор",
	"9. Вихрь Бездны", "10. Абсолютный Зенит"
]

const LEVEL_NOTES_EN: Array[String] = [
	"Basic jumps • wall run • slide under beams",
	"Zigzag turns • narrow balance beam • drop platforms",
	"Ascending climb • high mantle • moving chasm beam",
	"Synchronized moving blocks • elevator • speed bounce launch",
	"Crumbling fade blocks • quick reaction • sprint bridge",
	"Spiral tower climb • 3D curved wall runs • slide-bounce combo",
	"Moving vanishing blocks • narrow perches • long gap launch",
	"Laser vector corridor • rapid slides • micro perches",
	"Toxic abyss spires • triple wall runs • leap of faith",
	"Hardcore Grandmaster gauntlet • 0 checkpoints • apex peak"
]
const LEVEL_NOTES_RU: Array[String] = [
	"Базовые прыжки • бег по стенам • подкат под балкой",
	"Зигзаг повороты • узкая балка • падающие блоки",
	"Высотный подъём • вертикальный зацеп • движущаяся балка",
	"Синхронные платформы • лифт • батутный прыжок",
	"Исчезающие блоки • реакция на скорость • мост без остановки",
	"Спиральная башня • круговой бег по стене • подкат-трамплин",
	"Движущиеся исчезающие блоки • узкие карнизы • дальний перелёт",
	"Лазерный коридор • скоростной слайд • микро-платформы",
	"Токсичная бездна • тройной бег по стенам • слепой прыжок",
	"Финальный рубеж мастеров • 0 чекпоинтов • абсолютный зенит"
]

const LEVEL_MEDALS_GOLD: Array[float] = [14.0, 17.0, 20.0, 24.0, 28.0, 32.0, 36.0, 40.0, 45.0, 52.0]
const LEVEL_MEDALS_SILVER: Array[float] = [20.0, 24.0, 28.0, 34.0, 40.0, 46.0, 52.0, 58.0, 65.0, 75.0]
const LEVEL_MEDALS_BRONZE: Array[float] = [30.0, 36.0, 42.0, 50.0, 58.0, 66.0, 74.0, 82.0, 92.0, 110.0]

const DIFFICULTY_NAMES_EN: Array[String] = ["ROOKIE", "FLOW", "EXTREME"]
const DIFFICULTY_NAMES_RU: Array[String] = ["НОВИЧОК", "ПОТОК", "ЭКСТРИМ"]

const DIFFICULTY_DESCS_EN: Array[String] = [
	"Forgiving gravity (18 m/s²), high air control & generous coyote time",
	"Balanced speed & athletic gravity (22 m/s²) for optimal parkour flow",
	"High velocity (12.5 m/s sprint), heavy gravity (26 m/s²) & tight timing"
]
const DIFFICULTY_DESCS_RU: Array[String] = [
	"Мягкая гравитация (18 м/с²), повышенный контроль в воздухе",
	"Идеальный баланс скорости и динамики (22 м/с²) для потока",
	"Экстремальная скорость (12.5 м/с), жёсткая гравитация (26 м/с²)"
]

# Audio Manager
var audio_mgr: AudioSynth
var weather_mgr: WeatherSystem

# Player and Camera nodes
var player: CharacterBody3D
var camera: Camera3D
var body_shape: CollisionShape3D
var camera_pivot: Node3D
var spring_arm: SpringArm3D

# Third Person ("3 Face" / 3rd Person Perspective) Mode & Character Model
var is_third_person: bool = false
var runner_avatar: Node3D
var runner_torso: Node3D
var runner_head: Node3D
var runner_left_arm: Node3D
var runner_right_arm: Node3D
var runner_left_leg: Node3D
var runner_right_leg: Node3D
var run_anim_time: float = 0.0

# First Person Right Hand ("1 Face" / Steampunk Brass Gauntlet Arm)
var fp_hand_root: Node3D
var fp_hand_mesh: Node3D
var fp_hand_base_pos: Vector3 = Vector3(0.30, -0.24, -0.45)
var fp_hand_base_rot: Vector3 = Vector3(deg_to_rad(-14.0), deg_to_rad(-16.0), deg_to_rad(8.0))

# Overlay UI
var overlay: CanvasLayer
var hud_root: Control
var speedometer_label: Label
var speed_tier_label: Label
var speed_bar: ProgressBar
var timer_label: Label
var split_label: Label
var hud_home_btn: Button
var crosshair: Control
var mantle_prompt: Label
var notification_label: Label
var speed_lines_overlay: Control
var vignette_rect: ColorRect

# Menus
var home_root: Control
var menu_panel: PanelContainer
var home_hint_label: Label
var victory_modal: PanelContainer
var settings_modal: PanelContainer
var home_backdrop: Node3D
var home_camera: Camera3D
var home_cam_time: float = 0.0

# Game State
var course_root: Node3D
var goal_area: Area3D

var started: bool = false
var is_paused: bool = false
var current_language: String = "RU" # "RU" or "EN"

# Controls & Settings
var mouse_sensitivity: float = 1.0
var base_fov: float = 85.0
var mouse_pitch: float = 0.0
var camera_roll: float = 0.0
var camera_target_roll: float = 0.0
var camera_land_offset: float = 0.0
var head_bob_time: float = 0.0

# Movement physics state
var jump_buffer: float = 0.0
var coyote_time: float = 0.0
var double_jump_ready: bool = true
var slide_timer: float = 0.0
var is_sliding: bool = false
var is_wall_running: bool = false
var wall_run_clock: float = 0.0
var vault_cooldown: float = 0.0
var mantle_target_pos: Vector3 = Vector3.ZERO
var is_mantling: bool = false
var mantle_progress: float = 0.0
var mantle_start_pos: Vector3 = Vector3.ZERO
var prev_velocity_y: float = 0.0
var lowest_platform_y: float = -8.0

# Time & Progression (0 checkpoints - respawn is always at course_start)
var timer: float = 0.0
var selected_level: int = 0
var selected_skin: int = 0
var home_tab: int = 0 # 0 = Courses, 1 = Skins
var difficulty: int = 1
var best_times: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var course_start: Vector3 = Vector3(0, 1.0, 3)
var notification_timer: float = 0.0
var home_hero_char: Node3D

func _ready() -> void:
	# Initialize procedural audio
	audio_mgr = AudioSynth.new()
	audio_mgr.name = "AudioSynth"
	add_child(audio_mgr)
	
	# Initialize dynamic 4K weather system
	weather_mgr = WeatherSystem.new()
	weather_mgr.name = "WeatherSystem"
	add_child(weather_mgr)
	
	build_player()
	build_hud()
	
	# Clean up any static/placeholder course instances from editor
	for child in get_children():
		if child is Node3D and child != player and (child.name.begins_with("ParkourCourse") or child.has_node("GoalArea")):
			remove_child(child)
			child.queue_free()
	
	_build_home_backdrop()
	unload_level_scene()
	show_main_menu()

func _build_home_backdrop() -> void:
	home_backdrop = Node3D.new()
	home_backdrop.name = "HomeBackdrop"
	add_child(home_backdrop)
	
	home_camera = Camera3D.new()
	home_camera.name = "HomeCamera"
	home_camera.fov = 58.0
	home_camera.position = Vector3(-4.5, 5.2, 6.0)
	home_camera.rotation_degrees = Vector3(6.0, -16.0, 0.0)
	home_backdrop.add_child(home_camera)
	
	# Minimalist brutalist architectural skyline silhouette on the right vista
	var concrete_dark: StandardMaterial3D = StandardMaterial3D.new()
	concrete_dark.albedo_color = Color(0.11, 0.13, 0.16)
	concrete_dark.roughness = 0.72
	concrete_dark.metallic = 0.1
	
	var concrete_light: StandardMaterial3D = StandardMaterial3D.new()
	concrete_light.albedo_color = Color(0.84, 0.86, 0.89)
	concrete_light.roughness = 0.55
	
	var coral_accent: StandardMaterial3D = StandardMaterial3D.new()
	coral_accent.albedo_color = Color(1.0, 0.24, 0.14)
	coral_accent.emission_enabled = true
	coral_accent.emission = Color(1.0, 0.24, 0.14)
	coral_accent.emission_energy_multiplier = 1.6
	
	var arch_specs: Array = [
		[Vector3(10.5, -2.0, -24.0), Vector3(6.5, 16.0, 6.5), concrete_light],
		[Vector3(18.5, -4.5, -31.0), Vector3(8.0, 21.0, 8.0), concrete_dark],
		[Vector3(2.8, -5.0, -34.0), Vector3(5.0, 12.0, 5.0), concrete_dark],
		[Vector3(13.0, -6.5, -16.0), Vector3(11.0, 4.5, 4.0), concrete_light],
		[Vector3(10.5, 4.2, -20.72), Vector3(0.18, 3.2, 0.12), coral_accent],
		[Vector3(-2.7, 3.7, 2.7), Vector3(2.2, 1.0, 2.2), concrete_dark],
	]
	for spec in arch_specs:
		var mi: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = spec[1]
		mi.mesh = bm
		mi.position = spec[0]
		mi.material_override = spec[2]
		home_backdrop.add_child(mi)
	
	# Showcase 3D Hero Character on Rooftop Plinth against the Moving Clouds
	_rebuild_home_hero()

func _rebuild_home_hero() -> void:
	if home_backdrop == null:
		return
	if home_hero_char != null and is_instance_valid(home_hero_char):
		home_backdrop.remove_child(home_hero_char)
		home_hero_char.queue_free()
	home_hero_char = ParkourSkins.build_skin_model(selected_skin)
	home_hero_char.name = "HomeHeroCharacter"
	home_hero_char.position = Vector3(-2.7, 4.2, 2.7)
	home_hero_char.rotation_degrees.y = 158.0
	home_backdrop.add_child(home_hero_char)

func _process(delta: float) -> void:
	if not started and home_backdrop != null and home_backdrop.visible and home_camera != null:
		home_cam_time += delta
		# Gentle editorial drift framing the right-hand skyline, character & moving cumulus clouds
		home_camera.rotation_degrees.y = -16.0 + sin(home_cam_time * 0.14) * 3.0
		home_camera.rotation_degrees.x = 6.0 + cos(home_cam_time * 0.11) * 1.2
		if home_hero_char != null and is_instance_valid(home_hero_char):
			if home_tab == 1:
				home_hero_char.rotate_y(delta * 0.65)
			else:
				home_hero_char.rotation.y = lerp_angle(home_hero_char.rotation.y, deg_to_rad(158.0), delta * 6.0)

func play_sfx(sfx_name: String, pitch: float = 1.0, vol: float = 1.0) -> void:
	if audio_mgr != null:
		audio_mgr.play(sfx_name, pitch, vol)

func show_notification(text: String, duration: float = 2.0) -> void:
	if notification_label != null:
		notification_label.text = text
		notification_label.visible = true
		notification_timer = duration

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if started:
				toggle_pause()
			else:
				if settings_modal.visible:
					settings_modal.visible = false
					if home_root != null:
						home_root.visible = true
					menu_panel.visible = true
		elif event.keycode == KEY_H:
			if started:
				return_to_home()
		elif started and not is_paused:
			if event.keycode == KEY_SPACE:
				jump_buffer = 0.18
			elif event.keycode == KEY_CTRL:
				try_start_slide()
			elif event.keycode == KEY_E:
				try_mantle()
			elif event.keycode == KEY_V or event.keycode == KEY_F5 or event.keycode == KEY_C:
				toggle_camera_mode()
			elif event.keycode == KEY_R:
				play_sfx("fall", 1.2)
				respawn()
	
	if event is InputEventMouseMotion and started and not is_paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens_factor: float = 0.0018 * mouse_sensitivity
		player.rotate_y(-event.relative.x * sens_factor)
		mouse_pitch = clampf(mouse_pitch - event.relative.y * sens_factor, -1.35, 1.35)
		if camera_pivot != null:
			camera_pivot.rotation.x = mouse_pitch

func _physics_process(delta: float) -> void:
	if not started or is_paused or player == null or camera == null or not is_inside_tree() or not player.is_inside_tree():
		return
	
	timer += delta
	jump_buffer = maxf(0.0, jump_buffer - delta)
	coyote_time = maxf(0.0, coyote_time - delta)
	vault_cooldown = maxf(0.0, vault_cooldown - delta)
	slide_timer = maxf(0.0, slide_timer - delta)
	
	if notification_timer > 0.0:
		notification_timer -= delta
		if notification_timer <= 0.0:
			notification_label.visible = false
	
	# Handle Mantling
	if is_mantling:
		mantle_progress += delta * 4.5
		player.global_position = mantle_start_pos.lerp(mantle_target_pos, minf(1.0, mantle_progress))
		player.velocity = Vector3.ZERO
		if mantle_progress >= 1.0:
			is_mantling = false
		return
	
	# Movement Input Vector
	var input_vec: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): input_vec.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): input_vec.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): input_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): input_vec.x += 1.0
	input_vec = input_vec.normalized()
	
	var forward: Vector3 = -player.global_transform.basis.z
	var right: Vector3 = player.global_transform.basis.x
	var wish: Vector3 = (forward * -input_vec.y + right * input_vec.x).normalized()
	
	var grounded: bool = player.is_on_floor()
	
	# Landing detection & impact sound
	if grounded and prev_velocity_y < -4.0:
		var impact_vol: float = clampf(abs(prev_velocity_y) / 14.0, 0.4, 1.0)
		play_sfx("land", 1.0, impact_vol)
		camera_land_offset = -clampf(abs(prev_velocity_y) * 0.025, 0.05, 0.18)
	
	camera_land_offset = move_toward(camera_land_offset, 0.0, delta * 0.9)
	
	# Platform notification check
	if grounded:
		coyote_time = 0.15
		wall_run_clock = 0.0
		is_wall_running = false
		double_jump_ready = true
		camera_target_roll = 0.0
		
		# Notify platform below
		for i in range(player.get_slide_collision_count()):
			var col: KinematicCollision3D = player.get_slide_collision(i)
			var col_obj: Object = col.get_collider()
			if col_obj != null and col_obj.has_method("notify_player_landed"):
				col_obj.call("notify_player_landed", player)
		
		if player.velocity.y < 0.0:
			player.velocity.y = -0.15
	else:
		var grav: float = 22.0
		if difficulty == 0: grav = 18.0
		elif difficulty == 2: grav = 26.0
		player.velocity.y -= grav * delta
	
	# Check Jump & Double Jump
	if jump_buffer > 0.0:
		if grounded or coyote_time > 0.0:
			jump_buffer = 0.0
			coyote_time = 0.0
			var j_power: float = 8.6
			# Slide-hop momentum bonus!
			if is_sliding:
				j_power = 9.2
				player.velocity += forward * 2.5
				show_notification("СЛАЙД-ПРЫЖОК! / SLIDE HOP!" if current_language == "RU" else "SLIDE HOP!")
			player.velocity.y = j_power
			play_sfx("jump", 1.0)
		elif is_wall_running:
			jump_buffer = 0.0
			var wall_n: Vector3 = find_wall_normal()
			player.velocity = (wall_n * 6.5 + forward * 6.2 + Vector3.UP * 8.2)
			is_wall_running = false
			camera_target_roll = 0.0
			play_sfx("jump", 1.25)
			show_notification("ОТТАЛКИВАНИЕ ОТ СТЕНЫ!" if current_language == "RU" else "WALL JUMP!")
		elif double_jump_ready:
			jump_buffer = 0.0
			double_jump_ready = false
			player.velocity.y = 8.0
			# Air direction push
			if wish.length() > 0.0:
				player.velocity.x = wish.x * 9.5
				player.velocity.z = wish.z * 9.5
			play_sfx("double_jump", 1.0)
			show_notification("ДВОЙНОЙ ПРЫЖОК!" if current_language == "RU" else "DOUBLE JUMP!")
	
	# Speed calculation
	var base_speed: float = 8.5
	var sprinting: bool = Input.is_key_pressed(KEY_SHIFT)
	if sprinting: base_speed = 11.2
	if difficulty == 2: base_speed = 12.5 if sprinting else 9.5
	elif difficulty == 0: base_speed = 9.8 if sprinting else 7.8
	
	is_sliding = slide_timer > 0.0
	var horizontal: Vector3 = Vector3(player.velocity.x, 0.0, player.velocity.z)
	
	if is_sliding:
		base_speed = maxf(9.0, horizontal.length())
		if wish.length() > 0.0:
			horizontal = horizontal.move_toward(wish * base_speed, 3.5 * delta)
		else:
			horizontal *= pow(0.982, delta * 60.0)
	elif wish.length() > 0.0:
		horizontal = horizontal.move_toward(wish * base_speed, (14.0 if grounded else 5.5) * delta)
	else:
		horizontal = horizontal.move_toward(Vector3.ZERO, (4.5 if grounded else 0.5) * delta)
	
	# Wall running
	var wall_normal: Vector3 = find_wall_normal()
	if not grounded and horizontal.length() > 5.0 and wall_normal != Vector3.ZERO and wall_run_clock < 2.0:
		is_wall_running = true
		wall_run_clock += delta
		double_jump_ready = true # Wall run refreshes double jump!
		player.velocity.y = maxf(player.velocity.y, -1.0) # Float along the wall
		
		# Roll camera towards wall
		var side_dot: float = right.dot(wall_normal)
		camera_target_roll = -0.16 if side_dot > 0.0 else 0.16
		
		if fmod(wall_run_clock, 0.22) < delta:
			play_sfx("wall_run", randf_range(0.9, 1.1))
	else:
		is_wall_running = false
		if not is_sliding:
			camera_target_roll = -input_vec.x * 0.035
	
	# Camera Roll smoothing
	camera_roll = lerpf(camera_roll, camera_target_roll, delta * 10.0)
	if camera != null:
		camera.rotation.z = camera_roll * (0.4 if is_third_person else 1.0)
	
	# Footsteps sound & Head bobbing
	if grounded and horizontal.length() > 2.0 and not is_sliding:
		var bob_speed: float = 12.0 if sprinting else 8.5
		head_bob_time += delta * bob_speed
		var bob_y: float = sin(head_bob_time) * (0.045 if sprinting else 0.025)
		if camera_pivot != null:
			camera_pivot.position.y = 1.45 + (0.0 if is_third_person else bob_y) + camera_land_offset
		if sin(head_bob_time) < -0.95 and cos(head_bob_time) > 0.0:
			play_sfx("footstep", randf_range(0.85, 1.15))
	else:
		if camera_pivot != null:
			var target_py: float = 1.45 + camera_land_offset
			if not is_third_person and is_sliding:
				target_py = 1.05 + camera_land_offset
			camera_pivot.position.y = lerpf(camera_pivot.position.y, target_py, delta * 12.0)
	
	# Animate runner character avatar in 3rd person mode or first-person hand in 1st person
	if is_third_person and runner_avatar != null and runner_avatar.visible:
		_animate_runner_avatar(delta, horizontal, grounded, sprinting)
	elif not is_third_person and fp_hand_mesh != null and fp_hand_root != null and fp_hand_root.visible:
		_animate_fp_hand(delta, horizontal, grounded, sprinting)
	
	# Slide capsule height
	if is_sliding:
		(body_shape.shape as CapsuleShape3D).height = 1.05
		body_shape.position.y = 0.52
	else:
		(body_shape.shape as CapsuleShape3D).height = 1.75
		body_shape.position.y = 0.88
	
	# Auto-mantle detection & prompt
	check_mantle_prompt()
	
	player.velocity.x = horizontal.x
	player.velocity.z = horizontal.z
	prev_velocity_y = player.velocity.y
	player.move_and_slide()
	
	# Fall recovery (0 checkpoints - long dramatic freefall through the sky before restart)
	if player.global_position.y < lowest_platform_y - 80.0:
		play_sfx("fall", 1.0)
		show_notification("ПАДЕНИЕ! Возврат на старт" if current_language == "RU" else "FALL! Returning to start")
		respawn()
	
	# Dynamic FOV
	var speed_val: float = horizontal.length()
	var target_fov: float = base_fov + clampf((speed_val - 7.0) * 1.5, 0.0, 16.0)
	camera.fov = lerpf(camera.fov, target_fov, delta * 8.0)
	
	update_hud_display(speed_val)

func _animate_runner_avatar(delta: float, horiz: Vector3, grounded: bool, sprinting: bool) -> void:
	if runner_avatar == null or runner_torso == null:
		return
	
	if is_sliding:
		runner_avatar.position.y = -0.38
		runner_avatar.rotation = Vector3.ZERO
		runner_torso.rotation.x = 0.45
		runner_left_leg.rotation.x = 1.15
		runner_right_leg.rotation.x = -0.25
		runner_left_arm.rotation.x = -0.35
		runner_right_arm.rotation.x = 0.35
	elif is_wall_running:
		runner_avatar.position.y = 0.0
		runner_avatar.rotation.z = camera_roll * 1.6
		runner_torso.rotation = Vector3.ZERO
		runner_left_leg.rotation.x = -0.3
		runner_right_leg.rotation.x = 0.3
		runner_left_arm.rotation.x = 0.25
		runner_right_arm.rotation.x = -0.25
	elif not grounded:
		runner_avatar.position.y = 0.0
		runner_avatar.rotation.z = 0.0
		runner_torso.rotation.x = -0.14
		runner_left_leg.rotation.x = 0.42
		runner_right_leg.rotation.x = -0.32
		runner_left_arm.rotation.x = -0.55
		runner_right_arm.rotation.x = -0.55
	elif horiz.length() > 1.2:
		runner_avatar.position.y = 0.0
		runner_avatar.rotation.z = 0.0
		run_anim_time += delta * (14.0 if sprinting else 9.5)
		var swing: float = sin(run_anim_time)
		runner_torso.rotation.x = -0.16 if sprinting else -0.08
		runner_left_leg.rotation.x = swing * 0.65
		runner_right_leg.rotation.x = -swing * 0.65
		runner_left_arm.rotation.x = -swing * 0.55
		runner_right_arm.rotation.x = swing * 0.55
	else:
		runner_avatar.position = Vector3.ZERO
		runner_avatar.rotation = Vector3.ZERO
		runner_torso.rotation = Vector3.ZERO
		runner_left_leg.rotation = Vector3.ZERO
		runner_right_leg.rotation = Vector3.ZERO
		runner_left_arm.rotation = Vector3.ZERO
		runner_right_arm.rotation = Vector3.ZERO

func check_mantle_prompt() -> void:
	if vault_cooldown > 0.0:
		mantle_prompt.visible = false
		return
	
	var w3d: World3D = get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
	var dir: Vector3 = -player.global_transform.basis.z
	dir.y = 0.0
	dir = dir.normalized()
	
	var chest_origin: Vector3 = player.global_position + Vector3.UP * 1.0
	var low_ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(chest_origin, chest_origin + dir * 1.25)
	low_ray.exclude = [player]
	var low_hit: Dictionary = space.intersect_ray(low_ray)
	
	if not low_hit.is_empty():
		var head_origin: Vector3 = player.global_position + Vector3.UP * 1.95
		var high_ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(head_origin, head_origin + dir * 1.35)
		high_ray.exclude = [player]
		var high_hit: Dictionary = space.intersect_ray(high_ray)
		
		if high_hit.is_empty():
			mantle_prompt.visible = true
			mantle_prompt.text = "[ E / ПРОБЕЛ: ПОДТЯНУТЬСЯ ]" if current_language == "RU" else "[ E / SPACE: MANTLE ]"
			return
	
	mantle_prompt.visible = false

func try_mantle() -> void:
	if vault_cooldown > 0.0 or is_mantling:
		return
	
	var w3d: World3D = get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
	var dir: Vector3 = -player.global_transform.basis.z
	dir.y = 0.0
	dir = dir.normalized()
	
	var chest_origin: Vector3 = player.global_position + Vector3.UP * 1.0
	var low_ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(chest_origin, chest_origin + dir * 1.3)
	low_ray.exclude = [player]
	var low_hit: Dictionary = space.intersect_ray(low_ray)
	
	if not low_hit.is_empty():
		var head_origin: Vector3 = player.global_position + Vector3.UP * 1.95
		var high_ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(head_origin, head_origin + dir * 1.4)
		high_ray.exclude = [player]
		if space.intersect_ray(high_ray).is_empty():
			# Mantle success!
			is_mantling = true
			mantle_progress = 0.0
			mantle_start_pos = player.global_position
			mantle_target_pos = low_hit["position"] + Vector3.UP * 1.1 + dir * 0.6
			vault_cooldown = 0.6
			play_sfx("vault", 1.0)
			show_notification("ПОДТЯГИВАНИЕ!" if current_language == "RU" else "MANTLE!")

func try_start_slide() -> void:
	var horiz_spd: float = Vector2(player.velocity.x, player.velocity.z).length()
	if player.is_on_floor() and horiz_spd > 5.0:
		slide_timer = 1.0
		play_sfx("slide", 1.0)
		show_notification("СКОЛЬЖЕНИЕ!" if current_language == "RU" else "SLIDE!")
	else:
		show_notification("РАЗГОНИТЕСЬ ДЛЯ ПОДКАТА" if current_language == "RU" else "BUILD SPEED TO SLIDE")

func on_player_bounced() -> void:
	double_jump_ready = true
	show_notification("ТРАМПЛИН!" if current_language == "RU" else "BOUNCE PAD!")

func find_wall_normal() -> Vector3:
	var w3d: World3D = get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return Vector3.ZERO
	var space: PhysicsDirectSpaceState3D = w3d.direct_space_state
	var origin: Vector3 = player.global_position + Vector3.UP * 0.9
	var side: Vector3 = player.global_transform.basis.x
	for factor in [-1.0, 1.0]:
		var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + side * factor * 0.85)
		ray.exclude = [player]
		var hit: Dictionary = space.intersect_ray(ray)
		if not hit.is_empty():
			return hit["normal"]
	return Vector3.ZERO

# ─────────────────────────────────────────────────────────────────────────────
# Level Management (0 Checkpoints & 1 Finish Point)
# ─────────────────────────────────────────────────────────────────────────────

func unload_level_scene() -> void:
	if goal_area != null and is_instance_valid(goal_area):
		goal_area.monitoring = false
	goal_area = null
	
	if course_root != null and is_instance_valid(course_root):
		remove_child(course_root)
		course_root.queue_free()
	course_root = null
	
	for child in get_children():
		if child is Node3D and child != player and child != home_backdrop and (child.name.begins_with("ParkourCourse") or child.has_node("GoalArea")):
			remove_child(child)
			child.queue_free()
	
	if player != null:
		player.visible = false
		player.velocity = Vector3.ZERO
	if runner_avatar != null:
		runner_avatar.visible = false
	if fp_hand_root != null:
		fp_hand_root.visible = false
	if hud_root != null:
		hud_root.visible = false
	
	if home_backdrop != null:
		home_backdrop.visible = true
		if home_camera != null:
			home_camera.make_current()
		if weather_mgr != null:
			weather_mgr.apply_weather(selected_level, home_backdrop, null, audio_mgr)

func load_level_scene() -> void:
	# Disable old goal monitoring immediately to prevent spurious transition triggers
	if goal_area != null and is_instance_valid(goal_area):
		goal_area.monitoring = false
	goal_area = null
	
	# Reset player position in tree & physics server before loading next level's GoalArea
	if player != null:
		player.position = Vector3(0.0, 1.5, 0.0)
		player.velocity = Vector3.ZERO
		if player.is_inside_tree():
			player.force_update_transform()
			PhysicsServer3D.body_set_state(player.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, player.global_transform)
	
	# Remove any existing course nodes in children to guarantee exactly 1 course in the scene
	for child in get_children():
		if child is Node3D and child != player and child != home_backdrop and (child.name.begins_with("ParkourCourse") or child.has_node("GoalArea") or child == course_root):
			remove_child(child)
			child.queue_free()
	course_root = null
	
	if home_backdrop != null:
		home_backdrop.visible = false
	
	var scene_res: PackedScene = load(LEVEL_SCENES[selected_level]) as PackedScene
	course_root = scene_res.instantiate() as Node3D
	course_root.name = "ParkourCourse"
	add_child(course_root)
	
	goal_area = course_root.get_node_or_null("GoalArea") as Area3D

	# Calculate lowest platform Y for fall detection
	lowest_platform_y = -8.0
	var platforms_node: Node = course_root.get_node_or_null("Platforms")
	if platforms_node != null:
		var found_min: bool = false
		for p in platforms_node.get_children():
			if p is Node3D:
				var py: float = (p as Node3D).position.y
				if not found_min or py < lowest_platform_y:
					lowest_platform_y = py
					found_min = true
	
	# Find starting position dynamically
	course_start = Vector3(0, 1.0, 3)
	if platforms_node != null:
		var start_plat: Node3D = platforms_node.get_node_or_null("Start") as Node3D
		if start_plat == null:
			start_plat = platforms_node.get_node_or_null("StartRoof") as Node3D
		if start_plat != null:
			course_start = start_plat.position + Vector3(0.0, 1.2, 0.0)
	
	if player != null:
		player.position = course_start
		player.velocity = Vector3.ZERO
		if player.is_inside_tree():
			player.force_update_transform()
			PhysicsServer3D.body_set_state(player.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, player.global_transform)
		if player.is_inside_tree():
			player.force_update_transform()
			PhysicsServer3D.body_set_state(player.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, player.global_transform)
	
	# Apply 4K dynamic weather preset for this level
	if weather_mgr != null:
		weather_mgr.apply_weather(selected_level, course_root, player, audio_mgr)

func respawn() -> void:
	# 0 checkpoints: respawn always puts the player back at the beginning of the level!
	if player != null:
		player.position = course_start
		player.velocity = Vector3.ZERO
		if player.is_inside_tree():
			player.force_update_transform()
			PhysicsServer3D.body_set_state(player.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, player.global_transform)
	is_mantling = false
	is_sliding = false
	slide_timer = 0.0
	camera_roll = 0.0
	camera_target_roll = 0.0

func finish_course() -> void:
	if not started:
		return
	# Guard against stale physics overlap during level transition / teleport
	if timer < 0.4:
		return
	if goal_area != null and is_instance_valid(goal_area) and player != null and player.is_inside_tree():
		if player.global_position.distance_to(goal_area.global_position) > 6.5:
			return
	started = false
	play_sfx("finish", 1.0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	var cur_best: float = best_times[selected_level]
	var is_new_record: bool = (cur_best == 0.0 or timer < cur_best)
	if is_new_record:
		best_times[selected_level] = timer
	
	show_victory_screen(timer, is_new_record)

# ─────────────────────────────────────────────────────────────────────────────
# Player, Camera Rig ("3 Face") & UI Builders
# ─────────────────────────────────────────────────────────────────────────────

func build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Runner"
	player.add_to_group("runner")
	player.floor_snap_length = 0.35
	
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.75
	body_shape = CollisionShape3D.new()
	body_shape.shape = capsule
	body_shape.position.y = 0.88
	player.add_child(body_shape)
	
	# Build 3D Character Avatar for 3rd Person Mode ("3 Face")
	_build_runner_avatar()
	
	# Camera Rig with SpringArm3D
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0.0, 1.45, 0.0)
	player.add_child(camera_pivot)
	
	spring_arm = SpringArm3D.new()
	spring_arm.name = "SpringArm"
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = 0.2
	spring_arm.shape = sphere
	spring_arm.margin = 0.15
	spring_arm.add_excluded_object(player.get_rid())
	camera_pivot.add_child(spring_arm)
	
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = base_fov
	camera.near = 0.05
	spring_arm.add_child(camera)
	
	# Build First Person Minecraft-style Right Hand
	_build_fp_hand()
	
	apply_camera_mode()
	add_child(player)

func _build_runner_avatar() -> void:
	if runner_avatar != null and is_instance_valid(runner_avatar):
		player.remove_child(runner_avatar)
		runner_avatar.queue_free()
	var model: Node3D = ParkourSkins.build_skin_model(selected_skin)
	model.name = "RunnerAvatar"
	player.add_child(model)
	
	runner_avatar = model
	if model.has_meta("torso_pivot"):
		runner_torso = model.get_meta("torso_pivot") as Node3D
		runner_head = model.get_meta("head_pivot") as Node3D
		runner_left_arm = model.get_meta("left_arm_pivot") as Node3D
		runner_right_arm = model.get_meta("right_arm_pivot") as Node3D
		runner_left_leg = model.get_meta("left_leg_pivot") as Node3D
		runner_right_leg = model.get_meta("right_leg_pivot") as Node3D
	else:
		runner_torso = model.get("torso_pivot") as Node3D
		runner_head = model.get("head_pivot") as Node3D
		runner_left_arm = model.get("left_arm_pivot") as Node3D
		runner_right_arm = model.get("right_arm_pivot") as Node3D
		runner_left_leg = model.get("left_leg_pivot") as Node3D
		runner_right_leg = model.get("right_leg_pivot") as Node3D

func _build_fp_hand() -> void:
	if fp_hand_root == null:
		fp_hand_root = Node3D.new()
		fp_hand_root.name = "FPHandRoot"
		camera.add_child(fp_hand_root)
		
		fp_hand_mesh = Node3D.new()
		fp_hand_mesh.name = "FPHandMesh"
		fp_hand_mesh.position = fp_hand_base_pos
		fp_hand_mesh.rotation = fp_hand_base_rot
		fp_hand_root.add_child(fp_hand_mesh)
	
	ParkourSkins.build_fp_arm(selected_skin, fp_hand_mesh)

func rebuild_player_skin() -> void:
	_rebuild_home_hero()
	if player != null:
		_build_runner_avatar()
		_build_fp_hand()
		apply_camera_mode()

func _animate_fp_hand(delta: float, horiz: Vector3, grounded: bool, sprinting: bool) -> void:
	if fp_hand_mesh == null:
		return
	
	var target_pos: Vector3 = fp_hand_base_pos
	var target_rot: Vector3 = fp_hand_base_rot
	
	if is_sliding:
		# Lower arm and angle forward for slide bracing
		target_pos += Vector3(-0.06, -0.06, -0.04)
		target_rot += Vector3(deg_to_rad(18.0), deg_to_rad(12.0), deg_to_rad(-16.0))
	elif is_mantling:
		# Hand reaches up then pulls down during mantle
		var m_y: float = sin(mantle_progress * PI) * 0.12
		target_pos += Vector3(-0.05, m_y, -0.08)
		target_rot += Vector3(deg_to_rad(25.0), deg_to_rad(10.0), 0.0)
	elif not grounded:
		# In air: jump up causes arm to lift, falling causes downward drag
		var vy: float = clampf(player.velocity.y, -30.0, 15.0)
		var air_pitch: float = -vy * 0.018
		var air_y: float = clampf(-vy * 0.004, -0.06, 0.05)
		target_pos += Vector3(0.0, air_y, 0.0)
		target_rot += Vector3(air_pitch, 0.0, 0.0)
	elif horiz.length() > 1.2:
		# Minecraft-style walking/sprinting arm bobbing
		var sway_amp: float = 0.032 if sprinting else 0.018
		var bob_amp: float = 0.025 if sprinting else 0.014
		
		var sway_x: float = sin(head_bob_time * 0.5) * sway_amp
		var bob_y: float = -abs(sin(head_bob_time)) * bob_amp
		var bob_pitch: float = sin(head_bob_time) * (0.08 if sprinting else 0.045)
		var bob_yaw: float = sin(head_bob_time * 0.5) * (0.07 if sprinting else 0.035)
		
		target_pos += Vector3(sway_x, bob_y, 0.0)
		target_rot += Vector3(bob_pitch, bob_yaw, sway_x * 1.5)
	else:
		# Idle breathing sway
		var breathe: float = sin(timer * 2.2) * 0.005
		target_pos += Vector3(0.0, breathe, 0.0)
		target_rot += Vector3(breathe * 0.6, 0.0, 0.0)
	
	# Smooth interpolation
	var lerp_spd: float = delta * 14.0
	fp_hand_mesh.position = fp_hand_mesh.position.lerp(target_pos, lerp_spd)
	fp_hand_mesh.rotation.x = lerp_angle(fp_hand_mesh.rotation.x, target_rot.x, lerp_spd)
	fp_hand_mesh.rotation.y = lerp_angle(fp_hand_mesh.rotation.y, target_rot.y, lerp_spd)
	fp_hand_mesh.rotation.z = lerp_angle(fp_hand_mesh.rotation.z, target_rot.z, lerp_spd)

func apply_camera_mode() -> void:
	if runner_avatar != null:
		runner_avatar.visible = started and is_third_person
	if fp_hand_root != null:
		fp_hand_root.visible = started and (not is_third_person)
	if spring_arm != null:
		if is_third_person:
			spring_arm.spring_length = 3.3
			spring_arm.position = Vector3(0.35, 0.2, 0.0)
		else:
			spring_arm.spring_length = 0.0
			spring_arm.position = Vector3(0.0, 0.1, 0.0)
	if camera != null:
		camera.position = Vector3.ZERO
		if started:
			camera.make_current()

func toggle_camera_mode() -> void:
	is_third_person = not is_third_person
	apply_camera_mode()
	play_sfx("click", 1.2)
	show_notification("РЕЖИМ: 3-Е ЛИЦО (3RD PERSON)" if is_third_person else "РЕЖИМ: 1-Е ЛИЦО (1ST PERSON)")

func build_hud() -> void:
	overlay = CanvasLayer.new()
	add_child(overlay)
	
	# Root container
	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(hud_root)
	
	# Speed lines canvas effect
	speed_lines_overlay = Control.new()
	speed_lines_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	speed_lines_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(speed_lines_overlay)
	
	# Home Button (Top Left)
	var top_box: VBoxContainer = VBoxContainer.new()
	top_box.position = Vector2(28, 22)
	hud_root.add_child(top_box)
	
	hud_home_btn = Button.new()
	hud_home_btn.text = "ДОМОЙ  [H]" if current_language == "RU" else "HOME  [H]"
	hud_home_btn.custom_minimum_size = Vector2(104, 30)
	hud_home_btn.focus_mode = Control.FOCUS_NONE
	_apply_flat_btn_style(hud_home_btn, Color(0.05, 0.06, 0.08, 0.72), Color(0.14, 0.16, 0.20, 0.9), Color(1, 1, 1, 0.18), Color("#f5f7fa"))
	hud_home_btn.add_theme_font_size_override("font_size", 12)
	hud_home_btn.pressed.connect(func() -> void:
		return_to_home()
	)
	top_box.add_child(hud_home_btn)
	
	# Timer & Split (Top Right)
	var time_box: VBoxContainer = VBoxContainer.new()
	time_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	time_box.position = Vector2(-280, 22)
	time_box.alignment = BoxContainer.ALIGNMENT_END
	hud_root.add_child(time_box)
	
	timer_label = Label.new()
	timer_label.add_theme_font_size_override("font_size", 30)
	timer_label.add_theme_color_override("font_color", Color("#ffffff"))
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_box.add_child(timer_label)
	
	split_label = Label.new()
	split_label.add_theme_font_size_override("font_size", 16)
	split_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_box.add_child(split_label)
	
	# Crosshair & Mantle Prompt (Center)
	crosshair = Control.new()
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	hud_root.add_child(crosshair)
	
	var dot: ColorRect = ColorRect.new()
	dot.size = Vector2(4, 4)
	dot.position = Vector2(-2, -2)
	dot.color = Color(1.0, 1.0, 1.0, 0.9)
	crosshair.add_child(dot)
	
	mantle_prompt = Label.new()
	mantle_prompt.position = Vector2(-150, 24)
	mantle_prompt.custom_minimum_size = Vector2(300, 30)
	mantle_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mantle_prompt.add_theme_font_size_override("font_size", 16)
	mantle_prompt.add_theme_color_override("font_color", Color("#ff9f1a"))
	mantle_prompt.visible = false
	crosshair.add_child(mantle_prompt)
	
	# Speedometer (Bottom Left)
	var speed_box: VBoxContainer = VBoxContainer.new()
	speed_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	speed_box.position = Vector2(28, -95)
	hud_root.add_child(speed_box)
	
	speedometer_label = Label.new()
	speedometer_label.add_theme_font_size_override("font_size", 26)
	speedometer_label.add_theme_color_override("font_color", Color("#ffffff"))
	speed_box.add_child(speedometer_label)
	
	speed_bar = ProgressBar.new()
	speed_bar.custom_minimum_size = Vector2(220, 10)
	speed_bar.show_percentage = false
	speed_bar.max_value = 50.0
	speed_box.add_child(speed_bar)
	
	speed_tier_label = Label.new()
	speed_tier_label.add_theme_font_size_override("font_size", 14)
	speed_tier_label.add_theme_color_override("font_color", Color("#1dd1a1"))
	speed_box.add_child(speed_tier_label)
	
	# Action Notification Banner (Center Top)
	notification_label = Label.new()
	notification_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	notification_label.position = Vector2(-250, 80)
	notification_label.custom_minimum_size = Vector2(500, 35)
	notification_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notification_label.add_theme_font_size_override("font_size", 18)
	notification_label.add_theme_color_override("font_color", Color("#ffc048"))
	notification_label.visible = false
	hud_root.add_child(notification_label)
	
	# Dedicated Asymmetric Editorial Home Screen (Left-Rail over Live Skyline & 4K Clouds)
	home_root = Control.new()
	home_root.name = "HomeScreen"
	home_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(home_root)
	
	# Smooth horizontal directional scrim: deep slate on left, completely open sky on right
	var grad: Gradient = Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.035, 0.045, 0.065, 0.90),
		Color(0.035, 0.045, 0.065, 0.62),
		Color(0.035, 0.045, 0.065, 0.0)
	])
	grad.offsets = PackedFloat32Array([0.0, 0.38, 0.80])
	var grad_tex: GradientTexture2D = GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.width = 512
	grad_tex.height = 4
	grad_tex.fill_from = Vector2(0.0, 0.5)
	grad_tex.fill_to = Vector2(1.0, 0.5)
	
	var home_scrim: TextureRect = TextureRect.new()
	home_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home_scrim.texture = grad_tex
	home_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	home_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	home_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home_root.add_child(home_scrim)
	
	var home_margin: MarginContainer = MarginContainer.new()
	home_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home_margin.add_theme_constant_override("margin_left", 56)
	home_margin.add_theme_constant_override("margin_top", 28)
	home_margin.add_theme_constant_override("margin_bottom", 26)
	home_margin.add_theme_constant_override("margin_right", 48)
	home_root.add_child(home_margin)
	
	# Borderless Left Editorial Container
	menu_panel = PanelContainer.new()
	menu_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	menu_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_panel.custom_minimum_size = Vector2(430, 0)
	var empty_style: StyleBoxEmpty = StyleBoxEmpty.new()
	menu_panel.add_theme_stylebox_override("panel", empty_style)
	home_margin.add_child(menu_panel)
	
	# Subtle bottom-right keybind whisper
	home_hint_label = Label.new()
	home_hint_label.anchor_left = 1.0
	home_hint_label.anchor_right = 1.0
	home_hint_label.anchor_top = 1.0
	home_hint_label.anchor_bottom = 1.0
	home_hint_label.offset_left = -640
	home_hint_label.offset_right = -44
	home_hint_label.offset_top = -36
	home_hint_label.offset_bottom = -14
	home_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	home_hint_label.add_theme_font_size_override("font_size", 11)
	home_hint_label.add_theme_color_override("font_color", Color(0.92, 0.95, 0.98, 0.72))
	home_root.add_child(home_hint_label)
	
	# Victory Modal
	victory_modal = PanelContainer.new()
	victory_modal.set_anchors_preset(Control.PRESET_CENTER)
	victory_modal.position = Vector2(-240, -200)
	victory_modal.custom_minimum_size = Vector2(480, 380)
	_apply_glass_style(victory_modal)
	victory_modal.visible = false
	overlay.add_child(victory_modal)
	
	# Settings Modal
	settings_modal = PanelContainer.new()
	settings_modal.set_anchors_preset(Control.PRESET_CENTER)
	settings_modal.position = Vector2(-240, -220)
	settings_modal.custom_minimum_size = Vector2(480, 440)
	_apply_glass_style(settings_modal)
	settings_modal.visible = false
	overlay.add_child(settings_modal)

func _apply_glass_style(panel: PanelContainer) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.055, 0.072, 0.96)
	style.border_color = Color(1.0, 1.0, 1.0, 0.14)
	style.set_border_width_all(1)
	style.border_width_top = 3
	style.set_corner_radius_all(2)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)

func _apply_flat_btn_style(btn: Button, bg: Color, hover_bg: Color, border_col: Color, text_col: Color, left_accent_w: int = 0) -> void:
	var norm: StyleBoxFlat = StyleBoxFlat.new()
	norm.bg_color = bg
	norm.border_color = border_col
	norm.set_border_width_all(1 if border_col.a > 0.01 else 0)
	if left_accent_w > 0:
		norm.border_width_left = left_accent_w
	norm.set_corner_radius_all(2)
	norm.content_margin_left = 14
	norm.content_margin_right = 14
	norm.content_margin_top = 6
	norm.content_margin_bottom = 6
	
	var hov: StyleBoxFlat = norm.duplicate() as StyleBoxFlat
	hov.bg_color = hover_bg
	
	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", hov)
	btn.add_theme_stylebox_override("focus", hov)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)

func update_hud_display(horiz_spd: float) -> void:
	var kmh: int = roundi(horiz_spd * 3.6)
	speedometer_label.text = "%03d KM/H" % kmh
	speed_bar.value = kmh
	
	var tier: String = "ХОДЬБА" if current_language == "RU" else "WALK"
	var tier_col: Color = Color("#c8d6e5")
	if kmh >= 40:
		tier = "СВЕРХСКОРОСТЬ  ///  OVERDRIVE" if current_language == "RU" else "LIGHTSPEED"
		tier_col = Color("#ff6b6b")
	elif kmh >= 28:
		tier = "ПОТОК  //  FLOW" if current_language == "RU" else "FLOW"
		tier_col = Color("#1dd1a1")
	elif kmh >= 16:
		tier = "БЕГ  /  SPRINT" if current_language == "RU" else "SPRINT"
		tier_col = Color("#54a0ff")
	
	speed_tier_label.text = tier
	speed_tier_label.add_theme_color_override("font_color", tier_col)
	
	var mins: int = int(timer) / 60
	var secs: float = fmod(timer, 60.0)
	timer_label.text = "%02d:%05.2f" % [mins, secs]
	
	var best: float = best_times[selected_level]
	if best > 0.0:
		var delta_t: float = timer - best
		if delta_t < 0.0:
			split_label.text = "РЕКОРД: %.2fs (%+.2fs)" % [best, delta_t] if current_language == "RU" else "BEST: %.2fs (%+.2fs)" % [best, delta_t]
			split_label.add_theme_color_override("font_color", Color("#1dd1a1"))
		else:
			split_label.text = "РЕКОРД: %.2fs (%+.2fs)" % [best, delta_t] if current_language == "RU" else "BEST: %.2fs (%+.2fs)" % [best, delta_t]
			split_label.add_theme_color_override("font_color", Color("#ff6b6b"))
	else:
		split_label.text = "РЕКОРД: --" if current_language == "RU" else "BEST: --"
		split_label.add_theme_color_override("font_color", Color("#8395a7"))
	
	if hud_home_btn != null:
		hud_home_btn.text = "ДОМОЙ  [H]" if current_language == "RU" else "HOME  [H]"

# ─────────────────────────────────────────────────────────────────────────────
# Menus & Screens
# ─────────────────────────────────────────────────────────────────────────────

func show_main_menu() -> void:
	started = false
	is_paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if home_root != null:
		home_root.visible = true
	menu_panel.visible = true
	victory_modal.visible = false
	settings_modal.visible = false
	hud_root.visible = false
	
	if home_hint_label != null:
		if current_language == "RU":
			home_hint_label.text = "WASD БЕГ   /   SHIFT СПРИНТ   /   SPACE ПРЫЖОК   /   CTRL ПОДКАТ   /   E ЗАЦЕП   /   V ВИД   /   H ДОМОЙ"
		else:
			home_hint_label.text = "WASD MOVE   /   SHIFT SPRINT   /   SPACE JUMP   /   CTRL SLIDE   /   E MANTLE   /   V CAMERA   /   H HOME"
	
	for child in menu_panel.get_children():
		child.queue_free()
	
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_panel.add_child(col)
	
	# Top Editorial Brand Header
	var kicker_row: HBoxContainer = HBoxContainer.new()
	kicker_row.add_theme_constant_override("separation", 8)
	col.add_child(kicker_row)
	
	var cleared_cnt: int = 0
	for bt in best_times:
		if bt > 0.0:
			cleared_cnt += 1
	
	var kicker: Label = Label.new()
	kicker.text = ("СКОРОСТНОЙ ПАРКУР  //  ПРОЙДЕНО %d ИЗ %d" if current_language == "RU" else "PARKOUR TIME TRIAL  //  %d OF %d CLEARED") % [cleared_cnt, LEVEL_SCENES.size()]
	kicker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kicker.add_theme_font_size_override("font_size", 11)
	kicker.add_theme_color_override("font_color", Color("#8e9bad"))
	kicker_row.add_child(kicker)
	
	var lang_btn: Button = Button.new()
	lang_btn.text = "EN" if current_language == "RU" else "RU"
	lang_btn.custom_minimum_size = Vector2(36, 22)
	lang_btn.add_theme_font_size_override("font_size", 11)
	_apply_flat_btn_style(lang_btn, Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.14), Color("#dce3ec"))
	lang_btn.pressed.connect(func() -> void:
		play_sfx("click")
		current_language = "EN" if current_language == "RU" else "RU"
		show_main_menu()
	)
	kicker_row.add_child(lang_btn)
	
	var title: Label = Label.new()
	title.text = "FLOWSTATE"
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color("#f5f7fa"))
	col.add_child(title)
	
	# Editorial Section Navigation Tabs: COURSES | SKINS
	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 6)
	col.add_child(tab_row)
	
	var tab_courses_btn: Button = Button.new()
	tab_courses_btn.text = "ТРАССЫ  (10)" if current_language == "RU" else "COURSES  (10)"
	tab_courses_btn.custom_minimum_size = Vector2(120, 28)
	tab_courses_btn.add_theme_font_size_override("font_size", 12)
	if home_tab == 0:
		_apply_flat_btn_style(tab_courses_btn, Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.16), Color("#ff3e24"), Color("#ffffff"), 3)
	else:
		_apply_flat_btn_style(tab_courses_btn, Color(0, 0, 0, 0), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.12), Color("#8e9bad"), 0)
	tab_courses_btn.pressed.connect(func() -> void:
		play_sfx("click")
		home_tab = 0
		show_main_menu()
	)
	tab_row.add_child(tab_courses_btn)
	
	var tab_skins_btn: Button = Button.new()
	tab_skins_btn.text = ("СКИНЫ  (%d)" if current_language == "RU" else "SKINS  (%d)") % ParkourSkins.SKIN_DEFS.size()
	tab_skins_btn.custom_minimum_size = Vector2(120, 28)
	tab_skins_btn.add_theme_font_size_override("font_size", 12)
	if home_tab == 1:
		_apply_flat_btn_style(tab_skins_btn, Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.16), Color("#ff3e24"), Color("#ffffff"), 3)
	else:
		_apply_flat_btn_style(tab_skins_btn, Color(0, 0, 0, 0), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.12), Color("#8e9bad"), 0)
	tab_skins_btn.pressed.connect(func() -> void:
		play_sfx("click")
		home_tab = 1
		show_main_menu()
	)
	tab_row.add_child(tab_skins_btn)
	
	var rule1: ColorRect = ColorRect.new()
	rule1.custom_minimum_size = Vector2(0, 1)
	rule1.color = Color(1.0, 1.0, 1.0, 0.15)
	col.add_child(rule1)
	
	if home_tab == 0:
		# Frameless Vertical Course List (01 .. 10)
		var course_list: VBoxContainer = VBoxContainer.new()
		course_list.add_theme_constant_override("separation", 2)
		col.add_child(course_list)
		
		for i in range(LEVEL_SCENES.size()):
			var is_sel: bool = (i == selected_level)
			var raw_name: String = (LEVEL_NAMES_RU[i] if current_language == "RU" else LEVEL_NAMES_EN[i])
			var short_name: String = raw_name.split(". ")[1].to_upper()
			var bt: float = best_times[i]
			var rec_tag: String = "--"
			if bt > 0.0:
				var g_tag: String = "GOLD" if bt <= LEVEL_MEDALS_GOLD[i] else ("SILVER" if bt <= LEVEL_MEDALS_SILVER[i] else ("BRONZE" if bt <= LEVEL_MEDALS_BRONZE[i] else "CLEAR"))
				rec_tag = "%.2fs [%s]" % [bt, g_tag]
			
			var row_btn: Button = Button.new()
			row_btn.custom_minimum_size = Vector2(420, 26)
			row_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			row_btn.text = "%02d   %s    (%s)" % [i + 1, short_name, rec_tag] if bt > 0.0 else "%02d   %s" % [i + 1, short_name]
			row_btn.add_theme_font_size_override("font_size", 13 if is_sel else 12)
			if is_sel:
				_apply_flat_btn_style(row_btn, Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.16), Color("#ff3e24"), Color("#ffffff"), 4)
			else:
				_apply_flat_btn_style(row_btn, Color(0, 0, 0, 0), Color(1, 1, 1, 0.07), Color(0, 0, 0, 0), Color("#98a5b5"), 0)
			var idx: int = i
			row_btn.pressed.connect(func() -> void:
				play_sfx("click")
				selected_level = idx
				if home_backdrop != null and weather_mgr != null:
					weather_mgr.apply_weather(selected_level, home_backdrop, null, audio_mgr)
				show_main_menu()
			)
			course_list.add_child(row_btn)
		
		var rule2: ColorRect = ColorRect.new()
		rule2.custom_minimum_size = Vector2(0, 1)
		rule2.color = Color(1.0, 1.0, 1.0, 0.15)
		col.add_child(rule2)
		
		# Selected Course Editorial Meta Readout
		var w_name: String = WeatherSystem.get_weather_name(selected_level, current_language)
		var note_text: String = LEVEL_NOTES_RU[selected_level] if current_language == "RU" else LEVEL_NOTES_EN[selected_level]
		var weather_lbl: Label = Label.new()
		weather_lbl.text = "%s  —  %s" % [w_name, note_text]
		weather_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		weather_lbl.add_theme_font_size_override("font_size", 12)
		weather_lbl.add_theme_color_override("font_color", Color("#c4ceda"))
		col.add_child(weather_lbl)
		
		var medal_lbl: Label = Label.new()
		medal_lbl.text = _get_medal_string(selected_level, best_times[selected_level])
		medal_lbl.add_theme_font_size_override("font_size", 11)
		medal_lbl.add_theme_color_override("font_color", Color("#d8b057"))
		col.add_child(medal_lbl)
	else:
		# SKINS ARMORY SECTION (11 3D Models with Live Preview)
		var skin_list: VBoxContainer = VBoxContainer.new()
		skin_list.add_theme_constant_override("separation", 2)
		col.add_child(skin_list)
		
		for s_i in range(ParkourSkins.SKIN_DEFS.size()):
			var s_def: Dictionary = ParkourSkins.SKIN_DEFS[s_i]
			var is_sel_s: bool = (s_i == selected_skin)
			var s_name: String = s_def["name_ru"] if current_language == "RU" else s_def["name_en"]
			
			var s_btn: Button = Button.new()
			s_btn.custom_minimum_size = Vector2(420, 24)
			s_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			s_btn.text = "%02d   %s" % [s_i + 1, s_name]
			s_btn.add_theme_font_size_override("font_size", 12 if is_sel_s else 11)
			if is_sel_s:
				_apply_flat_btn_style(s_btn, Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.16), Color("#ff3e24"), Color("#ffffff"), 4)
			else:
				_apply_flat_btn_style(s_btn, Color(0, 0, 0, 0), Color(1, 1, 1, 0.07), Color(0, 0, 0, 0), Color("#98a5b5"), 0)
			var pick_idx: int = s_i
			s_btn.pressed.connect(func() -> void:
				play_sfx("click")
				selected_skin = pick_idx
				rebuild_player_skin()
				show_main_menu()
			)
			skin_list.add_child(s_btn)
		
		var rule_s: ColorRect = ColorRect.new()
		rule_s.custom_minimum_size = Vector2(0, 1)
		rule_s.color = Color(1.0, 1.0, 1.0, 0.15)
		col.add_child(rule_s)
		
		var active_skin: Dictionary = ParkourSkins.SKIN_DEFS[selected_skin]
		var s_desc: Label = Label.new()
		s_desc.text = active_skin["desc_ru"] if current_language == "RU" else active_skin["desc_en"]
		s_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s_desc.add_theme_font_size_override("font_size", 12)
		s_desc.add_theme_color_override("font_color", Color("#c4ceda"))
		col.add_child(s_desc)
		
		var view_tip: Label = Label.new()
		view_tip.text = "Нажмите V в игре для 3-го лица (полный 3D скин)" if current_language == "RU" else "Press V in-game for 3rd person view to see your full 3D model"
		view_tip.add_theme_font_size_override("font_size", 11)
		view_tip.add_theme_color_override("font_color", Color("#d8b057"))
		col.add_child(view_tip)
	
	# Mode & Settings Strip
	var mode_row: HBoxContainer = HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 8)
	col.add_child(mode_row)
	
	var diff_btn: Button = Button.new()
	var d_name: String = DIFFICULTY_NAMES_RU[difficulty] if current_language == "RU" else DIFFICULTY_NAMES_EN[difficulty]
	diff_btn.text = d_name
	diff_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	diff_btn.custom_minimum_size.y = 34
	diff_btn.add_theme_font_size_override("font_size", 12)
	_apply_flat_btn_style(diff_btn, Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.16), Color("#e6edf5"))
	diff_btn.pressed.connect(func() -> void:
		play_sfx("click")
		difficulty = (difficulty + 1) % 3
		show_main_menu()
	)
	mode_row.add_child(diff_btn)
	
	var view_mode_btn: Button = Button.new()
	var v_name: String = ("3-Е ЛИЦО" if is_third_person else "1-Е ЛИЦО") if current_language == "RU" else ("3RD PERSON" if is_third_person else "1ST PERSON")
	view_mode_btn.text = v_name
	view_mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view_mode_btn.custom_minimum_size.y = 34
	view_mode_btn.add_theme_font_size_override("font_size", 12)
	_apply_flat_btn_style(view_mode_btn, Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.16), Color("#e6edf5"))
	view_mode_btn.pressed.connect(func() -> void:
		toggle_camera_mode()
		show_main_menu()
	)
	mode_row.add_child(view_mode_btn)
	
	var set_top_btn: Button = Button.new()
	set_top_btn.text = "НАСТРОЙКИ" if current_language == "RU" else "SETTINGS"
	set_top_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	set_top_btn.custom_minimum_size.y = 34
	set_top_btn.add_theme_font_size_override("font_size", 12)
	_apply_flat_btn_style(set_top_btn, Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.16), Color("#e6edf5"))
	set_top_btn.pressed.connect(show_settings_modal)
	mode_row.add_child(set_top_btn)
	
	# High-Contrast Sharp Launch Button
	var start_btn: Button = Button.new()
	start_btn.text = ("НАЧАТЬ ТРАССУ %02d  >" if current_language == "RU" else "PLAY COURSE %02d  >") % (selected_level + 1)
	start_btn.custom_minimum_size.y = 48
	start_btn.add_theme_font_size_override("font_size", 16)
	var play_norm: StyleBoxFlat = StyleBoxFlat.new()
	play_norm.bg_color = Color("#f5f7fa")
	play_norm.set_corner_radius_all(2)
	var play_hov: StyleBoxFlat = StyleBoxFlat.new()
	play_hov.bg_color = Color("#ff3e24")
	play_hov.set_corner_radius_all(2)
	start_btn.add_theme_stylebox_override("normal", play_norm)
	start_btn.add_theme_stylebox_override("hover", play_hov)
	start_btn.add_theme_stylebox_override("pressed", play_hov)
	start_btn.add_theme_color_override("font_color", Color("#0b0e14"))
	start_btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	start_btn.add_theme_color_override("font_pressed_color", Color("#ffffff"))
	start_btn.pressed.connect(begin_run)
	col.add_child(start_btn)

func _get_medal_string(lvl_idx: int, best_t: float) -> String:
	var g: float = LEVEL_MEDALS_GOLD[lvl_idx]
	var s: float = LEVEL_MEDALS_SILVER[lvl_idx]
	var b: float = LEVEL_MEDALS_BRONZE[lvl_idx]
	var cur_str: String = "РЕКОРД: --" if current_language == "RU" else "BEST: --"
	if best_t > 0.0:
		var medal: String = "ЗОЛОТО" if current_language == "RU" else "GOLD"
		if best_t > b:
			medal = "ЗАЧЕТ" if current_language == "RU" else "CLEAR"
		elif best_t > s:
			medal = "БРОНЗА" if current_language == "RU" else "BRONZE"
		elif best_t > g:
			medal = "СЕРЕБРО" if current_language == "RU" else "SILVER"
		cur_str = ("РЕКОРД: %.2fs (%s)" if current_language == "RU" else "BEST: %.2fs (%s)") % [best_t, medal]
	return "%s   |   GOLD %.1fs   SILVER %.1fs   BRONZE %.1fs" % [cur_str, g, s, b]

func show_settings_modal() -> void:
	play_sfx("click")
	if home_root != null:
		home_root.visible = false
	menu_panel.visible = false
	settings_modal.visible = true
	
	for c in settings_modal.get_children():
		c.queue_free()
	
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	settings_modal.add_child(col)
	
	var title: Label = Label.new()
	title.text = ("ПАУЗА  //  НАСТРОЙКИ" if current_language == "RU" else "PAUSE  //  SETTINGS") if started else ("НАСТРОЙКИ" if current_language == "RU" else "SETTINGS")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f5f7fa"))
	col.add_child(title)
	
	# Camera View Mode Toggle Button
	var cam_view_btn: Button = Button.new()
	var v_text: String = "3-Е ЛИЦО (3RD PERSON)" if is_third_person else "1-Е ЛИЦО (1ST PERSON)"
	cam_view_btn.text = ("РЕЖИМ КАМЕРЫ: " if current_language == "RU" else "CAMERA MODE: ") + v_text
	cam_view_btn.custom_minimum_size.y = 38
	_apply_flat_btn_style(cam_view_btn, Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.16), Color("#f5f7fa"))
	cam_view_btn.pressed.connect(func() -> void:
		toggle_camera_mode()
		show_settings_modal()
	)
	col.add_child(cam_view_btn)
	
	# Sensitivity Slider
	var sens_lbl: Label = Label.new()
	sens_lbl.text = ("Чувствительность мыши: %.1fx" if current_language == "RU" else "Mouse Sensitivity: %.1fx") % mouse_sensitivity
	col.add_child(sens_lbl)
	var sens_slider: HSlider = HSlider.new()
	sens_slider.min_value = 0.4
	sens_slider.max_value = 3.0
	sens_slider.step = 0.1
	sens_slider.value = mouse_sensitivity
	sens_slider.value_changed.connect(func(val: float) -> void:
		mouse_sensitivity = val
		sens_lbl.text = ("Чувствительность мыши: %.1fx" if current_language == "RU" else "Mouse Sensitivity: %.1fx") % val
	)
	col.add_child(sens_slider)
	
	# FOV Slider
	var fov_lbl: Label = Label.new()
	fov_lbl.text = ("Поле зрения (FOV): %d°" if current_language == "RU" else "Field of View (FOV): %d°") % int(base_fov)
	col.add_child(fov_lbl)
	var fov_slider: HSlider = HSlider.new()
	fov_slider.min_value = 75.0
	fov_slider.max_value = 110.0
	fov_slider.step = 1.0
	fov_slider.value = base_fov
	fov_slider.value_changed.connect(func(val: float) -> void:
		base_fov = val
		fov_lbl.text = ("Поле зрения (FOV): %d°" if current_language == "RU" else "Field of View (FOV): %d°") % int(val)
	)
	col.add_child(fov_slider)
	
	# SFX Volume
	var sfx_lbl: Label = Label.new()
	sfx_lbl.text = ("Громкость звуков: %d%%" if current_language == "RU" else "SFX Volume: %d%%") % int(audio_mgr.sfx_volume * 100.0)
	col.add_child(sfx_lbl)
	var sfx_slider: HSlider = HSlider.new()
	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.05
	sfx_slider.value = audio_mgr.sfx_volume
	sfx_slider.value_changed.connect(func(val: float) -> void:
		audio_mgr.set_sfx_volume(val)
		sfx_lbl.text = ("Громкость звуков: %d%%" if current_language == "RU" else "SFX Volume: %d%%") % int(val * 100.0)
		play_sfx("click")
	)
	col.add_child(sfx_slider)
	
	# Music Volume
	var mus_lbl: Label = Label.new()
	mus_lbl.text = ("Громкость музыки: %d%%" if current_language == "RU" else "Music Volume: %d%%") % int(audio_mgr.music_volume * 100.0)
	col.add_child(mus_lbl)
	var mus_slider: HSlider = HSlider.new()
	mus_slider.min_value = 0.0
	mus_slider.max_value = 1.0
	mus_slider.step = 0.05
	mus_slider.value = audio_mgr.music_volume
	mus_slider.value_changed.connect(func(val: float) -> void:
		audio_mgr.set_music_volume(val)
		mus_lbl.text = ("Громкость музыки: %d%%" if current_language == "RU" else "Music Volume: %d%%") % int(val * 100.0)
	)
	col.add_child(mus_slider)
	
	if started:
		var resume_btn: Button = Button.new()
		resume_btn.text = "ПРОДОЛЖИТЬ" if current_language == "RU" else "RESUME RUN"
		resume_btn.custom_minimum_size.y = 42
		_apply_flat_btn_style(resume_btn, Color("#f5f7fa"), Color("#ff3e24"), Color(0, 0, 0, 0), Color("#0b0e14"))
		resume_btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
		resume_btn.pressed.connect(func() -> void:
			play_sfx("click")
			toggle_pause()
		)
		col.add_child(resume_btn)
		
		var home_btn: Button = Button.new()
		home_btn.text = "ВЫЙТИ В МЕНЮ (ДОМОЙ)" if current_language == "RU" else "RETURN TO HOME"
		home_btn.custom_minimum_size.y = 40
		_apply_flat_btn_style(home_btn, Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.16), Color("#f5f7fa"))
		home_btn.pressed.connect(func() -> void:
			return_to_home()
		)
		col.add_child(home_btn)
	else:
		var back_btn: Button = Button.new()
		back_btn.text = "НАЗАД В МЕНЮ" if current_language == "RU" else "BACK TO HOME"
		back_btn.custom_minimum_size.y = 40
		_apply_flat_btn_style(back_btn, Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.18), Color("#f5f7fa"))
		back_btn.pressed.connect(func() -> void:
			play_sfx("click")
			settings_modal.visible = false
			show_main_menu()
		)
		col.add_child(back_btn)

func show_victory_screen(time_taken: float, is_record: bool) -> void:
	victory_modal.visible = true
	hud_root.visible = false
	
	for c in victory_modal.get_children():
		c.queue_free()
	
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	victory_modal.add_child(col)
	
	var title: Label = Label.new()
	title.text = "УРОВЕНЬ ПРОЙДЕН" if current_language == "RU" else "COURSE COMPLETE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#f5f7fa"))
	col.add_child(title)
	
	var gold: float = LEVEL_MEDALS_GOLD[selected_level]
	var silver: float = LEVEL_MEDALS_SILVER[selected_level]
	var bronze: float = LEVEL_MEDALS_BRONZE[selected_level]
	
	var medal_str: String = "GOLD" if time_taken <= gold else ("SILVER" if time_taken <= silver else ("BRONZE" if time_taken <= bronze else "CLEARED"))
	if current_language == "RU":
		medal_str = "ЗОЛОТОЙ РЕКОРД" if time_taken <= gold else ("СЕРЕБРО" if time_taken <= silver else ("БРОНЗА" if time_taken <= bronze else "ЗАЧЁТ"))
	var medal_lbl: Label = Label.new()
	medal_lbl.text = medal_str
	medal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	medal_lbl.add_theme_font_size_override("font_size", 18)
	medal_lbl.add_theme_color_override("font_color", Color("#d8b057"))
	col.add_child(medal_lbl)
	
	var time_lbl: Label = Label.new()
	time_lbl.text = ("ВРЕМЯ: %.2fs   |   РЕКОРД: %.2fs" if current_language == "RU" else "TIME: %.2fs   |   BEST: %.2fs") % [time_taken, best_times[selected_level]]
	if is_record:
		time_lbl.text += ("
НОВЫЙ РЕКОРД ТРАССЫ" if current_language == "RU" else "
NEW PERSONAL BEST")
	time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_lbl.add_theme_font_size_override("font_size", 15)
	time_lbl.add_theme_color_override("font_color", Color("#c8d6e5"))
	col.add_child(time_lbl)
	
	var next_btn: Button = Button.new()
	next_btn.text = "СЛЕДУЮЩИЙ УРОВЕНЬ  >" if current_language == "RU" else "NEXT COURSE  >"
	next_btn.custom_minimum_size.y = 44
	_apply_flat_btn_style(next_btn, Color("#f5f7fa"), Color("#ff3e24"), Color(0, 0, 0, 0), Color("#0b0e14"))
	next_btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	next_btn.pressed.connect(func() -> void:
		play_sfx("click")
		selected_level = (selected_level + 1) % LEVEL_SCENES.size()
		load_level_scene()
		begin_run()
	)
	col.add_child(next_btn)
	
	var retry_btn: Button = Button.new()
	retry_btn.text = "ПОВТОРИТЬ" if current_language == "RU" else "RETRY"
	retry_btn.custom_minimum_size.y = 38
	_apply_flat_btn_style(retry_btn, Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.16), Color("#f5f7fa"))
	retry_btn.pressed.connect(func() -> void:
		play_sfx("click")
		begin_run()
	)
	col.add_child(retry_btn)
	
	var menu_btn: Button = Button.new()
	menu_btn.text = "ДОМОЙ" if current_language == "RU" else "HOME"
	menu_btn.custom_minimum_size.y = 38
	_apply_flat_btn_style(menu_btn, Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.12), Color("#a6b4c4"))
	menu_btn.pressed.connect(func() -> void:
		return_to_home()
	)
	col.add_child(menu_btn)

func toggle_pause() -> void:
	is_paused = not is_paused
	if is_paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		show_settings_modal()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		settings_modal.visible = false

func begin_run() -> void:
	play_sfx("click")
	if home_backdrop != null:
		home_backdrop.visible = false
	if course_root == null or not is_instance_valid(course_root):
		load_level_scene()
	
	started = true
	is_paused = false
	if player != null:
		player.visible = true
	apply_camera_mode()
	if home_root != null: home_root.visible = false
	if menu_panel != null: menu_panel.visible = false
	if victory_modal != null: victory_modal.visible = false
	if settings_modal != null: settings_modal.visible = false
	if hud_root != null: hud_root.visible = true
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if player != null:
		player.position = course_start
		player.velocity = Vector3.ZERO
		if player.is_inside_tree():
			player.force_update_transform()
			PhysicsServer3D.body_set_state(player.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, player.global_transform)
	timer = 0.0
	coyote_time = 0.0
	jump_buffer = 0.0
	double_jump_ready = true
	is_sliding = false
	slide_timer = 0.0
	camera_roll = 0.0
	camera_target_roll = 0.0
	
	show_notification("ЗАБЕГ НАЧАТ! ВПЕРЁД!" if current_language == "RU" else "RUN STARTED! GO!")

func return_to_home() -> void:
	play_sfx("click")
	started = false
	is_paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if settings_modal != null: settings_modal.visible = false
	if victory_modal != null: victory_modal.visible = false
	unload_level_scene()
	show_main_menu()
