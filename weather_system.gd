class_name WeatherSystem
extends Node3D

const PRESETS: Array[Dictionary] = [
	# Level 1: Alpine Midday (Ясный день)
	{
		"name_ru": "Ясный день (4K Облака)",
		"name_en": "Alpine Midday (4K Clouds)",
		"sky_top": Color(0.06, 0.28, 0.65),
		"sky_horizon": Color(0.68, 0.84, 0.98),
		"ground_bottom": Color(0.06, 0.10, 0.14),
		"ground_horizon": Color(0.42, 0.52, 0.62),
		"sun_dir": Vector3(0.55, 0.72, -0.45),
		"sun_color": Color(1.0, 0.96, 0.88),
		"sun_energy": 1.6,
		"sun_size": 0.045,
		"sun_glow": 0.35,
		"is_night": false,
		"clouds_enabled": true,
		"cloud_bright": Color(1.0, 1.0, 1.0),
		"cloud_dark": Color(0.65, 0.74, 0.86),
		"cloud_coverage": 0.44,
		"cloud_density": 0.95,
		"cloud_wind": Vector2(0.012, 0.006),
		"cloud_scale": 0.16,
		"star_density": 0.0,
		"nebula_intensity": 0.0,
		"aurora_intensity": 0.0,
		"fog_color": Color(0.68, 0.84, 0.98),
		"fog_density": 0.003,
		"particles": "none"
	},
	# Level 2: Neon Dusk / Sunset (Закатные сумерки)
	{
		"name_ru": "Закатные сумерки (Неоновый закат)",
		"name_en": "Neon Sunset (Dusk Horizon)",
		"sky_top": Color(0.18, 0.08, 0.36),
		"sky_horizon": Color(0.98, 0.42, 0.22),
		"ground_bottom": Color(0.08, 0.04, 0.14),
		"ground_horizon": Color(0.48, 0.22, 0.32),
		"sun_dir": Vector3(-0.85, 0.25, -0.45),
		"sun_color": Color(1.0, 0.52, 0.22),
		"sun_energy": 1.5,
		"sun_size": 0.06,
		"sun_glow": 0.55,
		"is_night": false,
		"clouds_enabled": true,
		"cloud_bright": Color(1.0, 0.65, 0.38),
		"cloud_dark": Color(0.38, 0.18, 0.36),
		"cloud_coverage": 0.48,
		"cloud_density": 0.95,
		"cloud_wind": Vector2(0.015, -0.005),
		"cloud_scale": 0.18,
		"star_density": 0.15,
		"nebula_intensity": 0.0,
		"aurora_intensity": 0.0,
		"fog_color": Color(0.85, 0.40, 0.32),
		"fog_density": 0.004,
		"particles": "stardust"
	},
	# Level 3: Deep 4K Starry Night & Moon (Звездная ночь 4K)
	{
		"name_ru": "Звездная ночь 4K (Глубокий космос)",
		"name_en": "4K Starry Night (Deep Cosmos)",
		"sky_top": Color(0.015, 0.02, 0.055),
		"sky_horizon": Color(0.08, 0.12, 0.24),
		"ground_bottom": Color(0.01, 0.015, 0.03),
		"ground_horizon": Color(0.05, 0.07, 0.14),
		"sun_dir": Vector3(0.2, -0.8, 0.4),
		"sun_color": Color(0.1, 0.15, 0.25),
		"sun_energy": 0.2,
		"sun_size": 0.01,
		"sun_glow": 0.0,
		"is_night": true,
		"moon_dir": Vector3(-0.45, 0.72, 0.52),
		"moon_color": Color(0.92, 0.96, 1.0),
		"moon_size": 0.045,
		"clouds_enabled": true,
		"cloud_bright": Color(0.18, 0.22, 0.35),
		"cloud_dark": Color(0.05, 0.07, 0.12),
		"cloud_coverage": 0.26,
		"cloud_density": 0.75,
		"cloud_wind": Vector2(0.008, 0.004),
		"cloud_scale": 0.22,
		"star_density": 1.0,
		"star_twinkle_speed": 3.5,
		"nebula_color": Color(0.35, 0.20, 0.65),
		"nebula_intensity": 0.65,
		"aurora_intensity": 0.0,
		"fog_color": Color(0.08, 0.12, 0.24),
		"fog_density": 0.002,
		"particles": "stardust"
	},
	# Level 4: Golden Hour Sky (Золотой час)
	{
		"name_ru": "Золотой час (Солнечные лучи)",
		"name_en": "Golden Hour (Sunbeams)",
		"sky_top": Color(0.12, 0.22, 0.48),
		"sky_horizon": Color(0.96, 0.72, 0.32),
		"ground_bottom": Color(0.08, 0.08, 0.10),
		"ground_horizon": Color(0.55, 0.42, 0.25),
		"sun_dir": Vector3(0.75, 0.35, -0.55),
		"sun_color": Color(1.0, 0.85, 0.45),
		"sun_energy": 1.8,
		"sun_size": 0.05,
		"sun_glow": 0.45,
		"is_night": false,
		"clouds_enabled": true,
		"cloud_bright": Color(1.0, 0.88, 0.55),
		"cloud_dark": Color(0.52, 0.38, 0.28),
		"cloud_coverage": 0.42,
		"cloud_density": 0.92,
		"cloud_wind": Vector2(0.016, 0.008),
		"cloud_scale": 0.17,
		"star_density": 0.0,
		"nebula_intensity": 0.0,
		"aurora_intensity": 0.0,
		"fog_color": Color(0.92, 0.68, 0.35),
		"fog_density": 0.003,
		"particles": "none"
	},
	# Level 5: Thunderstorm & Rain (Грозовой шторм)
	{
		"name_ru": "Грозовой шторм (Молнии и дождь)",
		"name_en": "Thunderstorm (Lightning & Rain)",
		"sky_top": Color(0.06, 0.08, 0.12),
		"sky_horizon": Color(0.18, 0.22, 0.28),
		"ground_bottom": Color(0.03, 0.04, 0.06),
		"ground_horizon": Color(0.12, 0.15, 0.20),
		"sun_dir": Vector3(0.4, 0.6, -0.4),
		"sun_color": Color(0.65, 0.72, 0.85),
		"sun_energy": 0.8,
		"sun_size": 0.03,
		"sun_glow": 0.1,
		"is_night": false,
		"clouds_enabled": true,
		"cloud_bright": Color(0.35, 0.38, 0.45),
		"cloud_dark": Color(0.10, 0.12, 0.16),
		"cloud_coverage": 0.78,
		"cloud_density": 1.25,
		"cloud_wind": Vector2(0.035, 0.018),
		"cloud_scale": 0.15,
		"star_density": 0.0,
		"nebula_intensity": 0.0,
		"aurora_intensity": 0.0,
		"fog_color": Color(0.18, 0.22, 0.28),
		"fog_density": 0.008,
		"particles": "rain",
		"has_lightning": true
	},
	# Level 6: Crimson Blood Moon / Eclipse (Багровое затмение)
	{
		"name_ru": "Багровое затмение (Пепел и огонь)",
		"name_en": "Blood Moon Eclipse (Embers)",
		"sky_top": Color(0.04, 0.01, 0.02),
		"sky_horizon": Color(0.72, 0.08, 0.12),
		"ground_bottom": Color(0.03, 0.01, 0.01),
		"ground_horizon": Color(0.32, 0.06, 0.08),
		"sun_dir": Vector3(0.2, 0.5, -0.8),
		"sun_color": Color(1.0, 0.15, 0.1),
		"sun_energy": 1.4,
		"sun_size": 0.055,
		"sun_glow": 0.65,
		"is_night": true,
		"moon_dir": Vector3(0.2, 0.5, -0.8),
		"moon_color": Color(0.9, 0.1, 0.1),
		"moon_size": 0.05,
		"clouds_enabled": true,
		"cloud_bright": Color(0.85, 0.22, 0.15),
		"cloud_dark": Color(0.16, 0.04, 0.04),
		"cloud_coverage": 0.52,
		"cloud_density": 1.05,
		"cloud_wind": Vector2(0.018, -0.008),
		"cloud_scale": 0.17,
		"star_density": 0.45,
		"nebula_color": Color(0.85, 0.12, 0.12),
		"nebula_intensity": 0.4,
		"aurora_intensity": 0.0,
		"fog_color": Color(0.55, 0.06, 0.08),
		"fog_density": 0.005,
		"particles": "embers"
	},
	# Level 7: Arctic Blizzard (Ледяной буран)
	{
		"name_ru": "Ледяной буран (Арктический снег)",
		"name_en": "Arctic Blizzard (Snow)",
		"sky_top": Color(0.25, 0.45, 0.68),
		"sky_horizon": Color(0.85, 0.94, 1.0),
		"ground_bottom": Color(0.12, 0.18, 0.26),
		"ground_horizon": Color(0.65, 0.78, 0.90),
		"sun_dir": Vector3(0.5, 0.6, -0.5),
		"sun_color": Color(0.95, 0.98, 1.0),
		"sun_energy": 1.5,
		"sun_size": 0.04,
		"sun_glow": 0.35,
		"is_night": false,
		"clouds_enabled": true,
		"cloud_bright": Color(0.95, 0.98, 1.0),
		"cloud_dark": Color(0.58, 0.70, 0.82),
		"cloud_coverage": 0.62,
		"cloud_density": 1.15,
		"cloud_wind": Vector2(0.048, 0.016),
		"cloud_scale": 0.19,
		"star_density": 0.0,
		"nebula_intensity": 0.0,
		"aurora_intensity": 0.0,
		"fog_color": Color(0.82, 0.92, 0.98),
		"fog_density": 0.007,
		"particles": "snow"
	},
	# Level 8: Aurora Borealis (Северное сияние)
	{
		"name_ru": "Северное сияние (Аврора и звезды)",
		"name_en": "Aurora Borealis (Polar Lights)",
		"sky_top": Color(0.01, 0.03, 0.08),
		"sky_horizon": Color(0.05, 0.15, 0.22),
		"ground_bottom": Color(0.01, 0.02, 0.04),
		"ground_horizon": Color(0.04, 0.08, 0.12),
		"sun_dir": Vector3(-0.3, -0.7, 0.5),
		"sun_color": Color(0.1, 0.2, 0.3),
		"sun_energy": 0.2,
		"sun_size": 0.01,
		"sun_glow": 0.0,
		"is_night": true,
		"moon_dir": Vector3(0.55, 0.65, -0.45),
		"moon_color": Color(0.88, 0.96, 1.0),
		"moon_size": 0.042,
		"clouds_enabled": false,
		"star_density": 0.95,
		"star_twinkle_speed": 4.0,
		"nebula_color": Color(0.15, 0.45, 0.55),
		"nebula_intensity": 0.4,
		"aurora_intensity": 1.25,
		"aurora_color_a": Color(0.0, 1.0, 0.65),
		"aurora_color_b": Color(0.35, 0.2, 0.95),
		"fog_color": Color(0.05, 0.15, 0.22),
		"fog_density": 0.002,
		"particles": "stardust"
	},
	# Level 9: Desert Sandstorm (Песчаная буря)
	{
		"name_ru": "Песчаная буря (Пустынный мираж)",
		"name_en": "Desert Sandstorm (Mirage)",
		"sky_top": Color(0.52, 0.36, 0.18),
		"sky_horizon": Color(0.88, 0.65, 0.35),
		"ground_bottom": Color(0.18, 0.10, 0.04),
		"ground_horizon": Color(0.62, 0.42, 0.20),
		"sun_dir": Vector3(0.65, 0.75, -0.3),
		"sun_color": Color(1.0, 0.92, 0.72),
		"sun_energy": 1.7,
		"sun_size": 0.065,
		"sun_glow": 0.6,
		"is_night": false,
		"clouds_enabled": true,
		"cloud_bright": Color(0.92, 0.72, 0.45),
		"cloud_dark": Color(0.48, 0.32, 0.18),
		"cloud_coverage": 0.55,
		"cloud_density": 1.1,
		"cloud_wind": Vector2(0.038, 0.012),
		"cloud_scale": 0.16,
		"star_density": 0.0,
		"nebula_intensity": 0.0,
		"aurora_intensity": 0.0,
		"fog_color": Color(0.85, 0.62, 0.32),
		"fog_density": 0.009,
		"particles": "dust"
	},
	# Level 10: Cosmic Nebula Void (Космическая бездна 4K)
	{
		"name_ru": "Космическая бездна (Туманность и звезды)",
		"name_en": "Cosmic Void (Nebula & Starlight)",
		"sky_top": Color(0.01, 0.01, 0.03),
		"sky_horizon": Color(0.04, 0.06, 0.15),
		"ground_bottom": Color(0.005, 0.005, 0.015),
		"ground_horizon": Color(0.03, 0.04, 0.08),
		"sun_dir": Vector3(0.1, -0.9, 0.2),
		"sun_color": Color(0.2, 0.3, 0.5),
		"sun_energy": 0.3,
		"sun_size": 0.01,
		"sun_glow": 0.0,
		"is_night": true,
		"moon_dir": Vector3(-0.6, 0.65, 0.45),
		"moon_color": Color(0.75, 0.85, 1.0),
		"moon_size": 0.038,
		"clouds_enabled": true,
		"cloud_bright": Color(0.42, 0.25, 0.65),
		"cloud_dark": Color(0.08, 0.05, 0.16),
		"cloud_coverage": 0.32,
		"cloud_density": 0.85,
		"cloud_wind": Vector2(0.006, 0.003),
		"cloud_scale": 0.24,
		"star_density": 1.25,
		"star_twinkle_speed": 4.5,
		"nebula_color": Color(0.72, 0.25, 0.88),
		"nebula_intensity": 1.15,
		"aurora_intensity": 0.35,
		"aurora_color_a": Color(0.2, 0.85, 1.0),
		"aurora_color_b": Color(0.85, 0.2, 0.75),
		"fog_color": Color(0.06, 0.08, 0.18),
		"fog_density": 0.0015,
		"particles": "stardust"
	}
]

var active_mat: ShaderMaterial
var active_light: DirectionalLight3D
var active_env: Environment
var active_particles: CPUParticles3D
var target_player: Node3D

var lightning_active: bool = false
var lightning_timer: float = 0.0
var flash_value: float = 0.0
var base_sun_energy: float = 1.0
var audio_manager: Node

func _ready() -> void:
	name = "WeatherSystem"

func apply_weather(level_idx: int, course_node: Node3D, player_node: Node3D, audio_node: Node = null) -> void:
	target_player = player_node
	audio_manager = audio_node
	var safe_idx: int = clampi(level_idx, 0, PRESETS.size() - 1)
	var preset: Dictionary = PRESETS[safe_idx]
	
	# 1. Setup Sky Shader
	var shader_res: Shader = load("res://weather_sky.gdshader") as Shader
	active_mat = ShaderMaterial.new()
	active_mat.shader = shader_res
	
	# Apply uniforms
	active_mat.set_shader_parameter("sky_top_color", preset["sky_top"])
	active_mat.set_shader_parameter("sky_horizon_color", preset["sky_horizon"])
	active_mat.set_shader_parameter("ground_bottom_color", preset["ground_bottom"])
	active_mat.set_shader_parameter("ground_horizon_color", preset["ground_horizon"])
	active_mat.set_shader_parameter("sun_direction", preset["sun_dir"])
	active_mat.set_shader_parameter("sun_color", preset["sun_color"])
	active_mat.set_shader_parameter("sun_size", preset["sun_size"])
	active_mat.set_shader_parameter("sun_glow", preset["sun_glow"])
	active_mat.set_shader_parameter("is_night", preset["is_night"])
	if preset["is_night"]:
		active_mat.set_shader_parameter("moon_direction", preset.get("moon_dir", Vector3(-0.4, 0.7, 0.5)))
		active_mat.set_shader_parameter("moon_color", preset.get("moon_color", Color(0.9, 0.95, 1.0)))
		active_mat.set_shader_parameter("moon_size", preset.get("moon_size", 0.045))
	
	active_mat.set_shader_parameter("clouds_enabled", preset["clouds_enabled"])
	if preset["clouds_enabled"]:
		active_mat.set_shader_parameter("cloud_color_bright", preset["cloud_bright"])
		active_mat.set_shader_parameter("cloud_color_dark", preset["cloud_dark"])
		active_mat.set_shader_parameter("cloud_coverage", preset["cloud_coverage"])
		active_mat.set_shader_parameter("cloud_density", preset["cloud_density"])
		active_mat.set_shader_parameter("cloud_wind_dir", preset["cloud_wind"])
		active_mat.set_shader_parameter("cloud_scale", preset["cloud_scale"])
	
	active_mat.set_shader_parameter("star_density", preset["star_density"])
	if preset["star_density"] > 0.0:
		active_mat.set_shader_parameter("star_twinkle_speed", preset.get("star_twinkle_speed", 3.0))
		active_mat.set_shader_parameter("nebula_intensity", preset["nebula_intensity"])
		if preset["nebula_intensity"] > 0.0:
			active_mat.set_shader_parameter("nebula_color", preset.get("nebula_color", Color(0.4, 0.15, 0.6)))
	
	active_mat.set_shader_parameter("aurora_intensity", preset["aurora_intensity"])
	if preset["aurora_intensity"] > 0.0:
		active_mat.set_shader_parameter("aurora_color_a", preset.get("aurora_color_a", Color(0.0, 1.0, 0.65)))
		active_mat.set_shader_parameter("aurora_color_b", preset.get("aurora_color_b", Color(0.35, 0.2, 0.95)))
	
	active_mat.set_shader_parameter("lightning_flash", 0.0)
	
	# 2. Setup Environment
	var env_node: WorldEnvironment = course_node.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if env_node == null:
		env_node = WorldEnvironment.new()
		env_node.name = "WorldEnvironment"
		course_node.add_child(env_node)
	
	var sky: Sky = Sky.new()
	sky.sky_material = active_mat
	
	active_env = Environment.new()
	active_env.background_mode = Environment.BG_SKY
	active_env.sky = sky
	active_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	active_env.ambient_light_sky_contribution = 0.85
	active_env.glow_enabled = true
	active_env.glow_bloom = 0.2
	active_env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	active_env.fog_enabled = true
	active_env.fog_light_color = preset["fog_color"]
	active_env.fog_density = preset["fog_density"]
	env_node.environment = active_env
	
	# 3. Setup Directional Light (Sun / Moon)
	active_light = course_node.get_node_or_null("Sunlight") as DirectionalLight3D
	if active_light == null:
		active_light = DirectionalLight3D.new()
		active_light.name = "Sunlight"
		course_node.add_child(active_light)
	
	var sun_v: Vector3 = preset["sun_dir"].normalized()
	# Point light in direction of sun rays (opposite of sun vector)
	var look_target: Vector3 = -sun_v
	active_light.look_at_from_position(Vector3.ZERO, look_target, Vector3.UP)
	active_light.light_color = preset["sun_color"]
	base_sun_energy = preset["sun_energy"]
	active_light.light_energy = base_sun_energy
	active_light.shadow_enabled = true
	
	# 4. Lightning setup
	lightning_active = preset.get("has_lightning", false)
	lightning_timer = randf_range(3.0, 7.0)
	flash_value = 0.0
	
	# 5. Weather Particles
	_setup_particles(preset["particles"])

func _setup_particles(particle_type: String) -> void:
	if active_particles != null:
		if active_particles.get_parent() != null:
			active_particles.get_parent().remove_child(active_particles)
		active_particles.queue_free()
		active_particles = null
	
	if particle_type == "none":
		return
	
	active_particles = CPUParticles3D.new()
	active_particles.name = "WeatherParticles"
	active_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	active_particles.emission_box_extents = Vector3(20.0, 10.0, 20.0)
	
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
	
	if particle_type == "rain":
		active_particles.amount = 320
		active_particles.direction = Vector3(0.2, -1.0, 0.1).normalized()
		active_particles.spread = 5.0
		active_particles.gravity = Vector3(0.0, -22.0, 0.0)
		active_particles.initial_velocity_min = 16.0
		active_particles.initial_velocity_max = 24.0
		active_particles.lifetime = 1.2
		mat.albedo_color = Color(0.75, 0.85, 1.0, 0.65)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var mesh: BoxMesh = BoxMesh.new()
		mesh.size = Vector3(0.03, 0.45, 0.03)
		mesh.material = mat
		active_particles.mesh = mesh
	elif particle_type == "snow":
		active_particles.amount = 240
		active_particles.direction = Vector3(0.4, -0.8, 0.2).normalized()
		active_particles.spread = 25.0
		active_particles.gravity = Vector3(0.0, -3.5, 0.0)
		active_particles.initial_velocity_min = 3.0
		active_particles.initial_velocity_max = 6.0
		active_particles.lifetime = 3.5
		mat.albedo_color = Color(0.95, 0.98, 1.0, 0.85)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var mesh: SphereMesh = SphereMesh.new()
		mesh.radius = 0.04
		mesh.height = 0.08
		mesh.material = mat
		active_particles.mesh = mesh
	elif particle_type == "embers":
		active_particles.amount = 120
		active_particles.direction = Vector3(0.1, 1.0, 0.1).normalized()
		active_particles.spread = 35.0
		active_particles.gravity = Vector3(0.0, 0.8, 0.0)
		active_particles.initial_velocity_min = 1.5
		active_particles.initial_velocity_max = 3.5
		active_particles.lifetime = 4.0
		mat.albedo_color = Color(1.0, 0.35, 0.1, 0.9)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.4, 0.1)
		mat.emission_energy_multiplier = 2.0
		var mesh: SphereMesh = SphereMesh.new()
		mesh.radius = 0.035
		mesh.height = 0.07
		mesh.material = mat
		active_particles.mesh = mesh
	elif particle_type == "dust":
		active_particles.amount = 180
		active_particles.direction = Vector3(0.8, -0.2, 0.4).normalized()
		active_particles.spread = 20.0
		active_particles.gravity = Vector3(0.0, -1.0, 0.0)
		active_particles.initial_velocity_min = 5.0
		active_particles.initial_velocity_max = 9.0
		active_particles.lifetime = 2.5
		mat.albedo_color = Color(0.85, 0.65, 0.38, 0.6)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var mesh: SphereMesh = SphereMesh.new()
		mesh.radius = 0.03
		mesh.height = 0.06
		mesh.material = mat
		active_particles.mesh = mesh
	elif particle_type == "stardust":
		active_particles.amount = 80
		active_particles.direction = Vector3(0.0, 0.5, 0.0)
		active_particles.spread = 180.0
		active_particles.gravity = Vector3(0.0, 0.0, 0.0)
		active_particles.initial_velocity_min = 0.4
		active_particles.initial_velocity_max = 1.2
		active_particles.lifetime = 5.0
		mat.albedo_color = Color(0.7, 0.85, 1.0, 0.8)
		mat.emission_enabled = true
		mat.emission = Color(0.6, 0.8, 1.0)
		mat.emission_energy_multiplier = 1.5
		var mesh: SphereMesh = SphereMesh.new()
		mesh.radius = 0.025
		mesh.height = 0.05
		mesh.material = mat
		active_particles.mesh = mesh
	
	add_child(active_particles)

func _process(delta: float) -> void:
	# Keep weather particles centered around the player
	if active_particles != null and target_player != null and is_instance_valid(target_player):
		active_particles.global_position = target_player.global_position + Vector3(0, 4.0, 0)
	
	# Thunderstorm lightning simulation
	if lightning_active and active_mat != null:
		if flash_value > 0.0:
			flash_value = maxf(0.0, flash_value - delta * 4.5)
			active_mat.set_shader_parameter("lightning_flash", flash_value)
			if active_light != null:
				active_light.light_energy = base_sun_energy + flash_value * 3.5
		else:
			lightning_timer -= delta
			if lightning_timer <= 0.0:
				flash_value = randf_range(0.8, 1.3)
				lightning_timer = randf_range(4.0, 9.0)
				active_mat.set_shader_parameter("lightning_flash", flash_value)
				if active_light != null:
					active_light.light_energy = base_sun_energy + flash_value * 3.5
				if audio_manager != null and audio_manager.has_method("play"):
					audio_manager.call("play", "thunder", randf_range(0.85, 1.15), 0.9)

static func get_weather_name(level_idx: int, lang: String = "RU") -> String:
	var safe_idx: int = clampi(level_idx, 0, PRESETS.size() - 1)
	if lang == "RU":
		return PRESETS[safe_idx].get("name_ru", "")
	return PRESETS[safe_idx].get("name_en", "")
