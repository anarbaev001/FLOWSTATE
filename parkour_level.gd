@tool
extends Node3D

@export var goal_position: Vector3 = Vector3(2, 9, -82)

var goal_beacon: Node3D
var _goal_ring: MeshInstance3D
var _goal_crystal: MeshInstance3D
var _anim_time: float = 0.0

func _ready() -> void:
	_enhance_environment()
	_setup_goal_beacon()
	
	if Engine.is_editor_hint():
		return
	
	var g_area: Area3D = get_node_or_null("GoalArea") as Area3D
	if g_area != null:
		goal_position = g_area.global_position
		if not g_area.body_entered.is_connected(_on_goal_entered):
			g_area.body_entered.connect(_on_goal_entered)

func _process(delta: float) -> void:
	_anim_time += delta
	if _goal_crystal != null:
		_goal_crystal.rotate_y(delta * 2.2)
		_goal_crystal.position.y = 1.8 + sin(_anim_time * 3.0) * 0.2
	if _goal_ring != null:
		_goal_ring.rotate_z(delta * 1.8)
		_goal_ring.rotate_y(delta * 1.2)

func _enhance_environment() -> void:
	var we: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we != null and we.environment != null:
		var env: Environment = we.environment
		env.glow_enabled = true
		env.glow_intensity = 0.8
		env.glow_bloom = 0.25
		env.glow_hdr_threshold = 0.85
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.tonemap_exposure = 1.05
	
	var sun: DirectionalLight3D = get_node_or_null("Sunlight") as DirectionalLight3D
	if sun != null:
		sun.shadow_enabled = true
		sun.shadow_bias = 0.04
		sun.directional_shadow_max_distance = 150.0

func _setup_goal_beacon() -> void:
	var g_area: Area3D = get_node_or_null("GoalArea") as Area3D
	if g_area != null and g_area.get_node_or_null("VisualBeacon") == null:
		goal_beacon = Node3D.new()
		goal_beacon.name = "VisualBeacon"
		g_area.add_child(goal_beacon)
		
		# Golden Portal Gate
		var gold_mat: StandardMaterial3D = StandardMaterial3D.new()
		gold_mat.albedo_color = Color("#ffc048")
		gold_mat.emission_enabled = true
		gold_mat.emission = Color("#ff9f1a")
		gold_mat.emission_energy_multiplier = 2.5
		
		var left_pillar: MeshInstance3D = MeshInstance3D.new()
		var p_mesh: BoxMesh = BoxMesh.new()
		p_mesh.size = Vector3(0.3, 4.0, 0.3)
		left_pillar.mesh = p_mesh
		left_pillar.position = Vector3(-1.8, 2.0, 0.0)
		left_pillar.material_override = gold_mat
		goal_beacon.add_child(left_pillar)
		
		var right_pillar: MeshInstance3D = MeshInstance3D.new()
		right_pillar.mesh = p_mesh
		right_pillar.position = Vector3(1.8, 2.0, 0.0)
		right_pillar.material_override = gold_mat
		goal_beacon.add_child(right_pillar)
		
		var top_arch: MeshInstance3D = MeshInstance3D.new()
		var a_mesh: BoxMesh = BoxMesh.new()
		a_mesh.size = Vector3(3.9, 0.3, 0.3)
		top_arch.mesh = a_mesh
		top_arch.position = Vector3(0.0, 4.0, 0.0)
		top_arch.material_override = gold_mat
		goal_beacon.add_child(top_arch)
		
		# Golden Floating Crown / Star
		_goal_crystal = MeshInstance3D.new()
		var star_m: BoxMesh = BoxMesh.new()
		star_m.size = Vector3(0.8, 0.8, 0.8)
		_goal_crystal.mesh = star_m
		_goal_crystal.position.y = 2.0
		_goal_crystal.material_override = gold_mat
		goal_beacon.add_child(_goal_crystal)
		
		# Orbiting gold ring
		_goal_ring = MeshInstance3D.new()
		var g_torus: TorusMesh = TorusMesh.new()
		g_torus.inner_radius = 1.05
		g_torus.outer_radius = 1.15
		_goal_ring.mesh = g_torus
		_goal_ring.position.y = 2.0
		_goal_ring.material_override = gold_mat
		goal_beacon.add_child(_goal_ring)

func _on_goal_entered(body: Node3D) -> void:
	if not is_inside_tree():
		return
	if body.is_in_group("runner"):
		var game: Node = get_tree().current_scene
		if game != null and game.get("course_root") == self and game.has_method("finish_course"):
			game.call("finish_course")
