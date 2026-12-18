@tool
extends AnimatableBody3D

const PBRTextures = preload("res://pbr_textures.gd")

enum PlatformType { AUTO, STATIC, MOVING, FADING, DROP, BOUNCE, BOOST }

@export var dimensions: Vector3 = Vector3(4.0, 1.0, 4.0):
	set(value):
		dimensions = value
		_refresh()

@export var platform_color: Color = Color("#16c6b4"):
	set(value):
		platform_color = value
		_refresh()

@export var show_edge_glow: bool = true:
	set(value):
		show_edge_glow = value
		_refresh()

@export var platform_type: PlatformType = PlatformType.AUTO:
	set(value):
		platform_type = value
		_refresh()

@export var move_distance: float = 3.5
@export var move_speed: float = 1.8
@export var move_direction: Vector3 = Vector3.RIGHT

var _visual: MeshInstance3D
var _collision: CollisionShape3D
var _glow_nodes: Array[MeshInstance3D] = []
var _accent_mesh: MeshInstance3D

var _base_position: Vector3
var _time_passed: float = 0.0
var _active_type: PlatformType = PlatformType.STATIC
var _shake_timer: float = 0.0
var _disappear_timer: float = 0.0
var _is_faded_out: bool = false
var _player_touching: bool = false
var _drop_offset: float = 0.0

func _ready() -> void:
	sync_to_physics = true
	_base_position = position
	_determine_type()
	_refresh()

func _determine_type() -> void:
	if platform_type != PlatformType.AUTO:
		_active_type = platform_type
		return
	
	var n: String = name.to_lower()
	if "bounce" in n or "launch" in n or "spring" in n:
		_active_type = PlatformType.BOUNCE
	elif "boost" in n or "speed" in n:
		_active_type = PlatformType.BOOST
	elif "fade" in n or "disappear" in n:
		_active_type = PlatformType.FADING
	elif "drop" in n:
		_active_type = PlatformType.DROP
	elif "elevator" in n:
		_active_type = PlatformType.MOVING
		move_direction = Vector3.UP
		move_distance = 2.4
		move_speed = 1.6
	elif "shuttle" in n:
		_active_type = PlatformType.MOVING
		move_direction = Vector3.RIGHT
		move_distance = 3.5
		move_speed = 1.8
	elif "move" in n or "moving" in n:
		_active_type = PlatformType.MOVING
		if "beam" in n or "cruiser" in n:
			move_direction = Vector3.FORWARD
			move_distance = 3.2
			move_speed = 1.7
		elif "1" in n or "a" in n:
			move_direction = Vector3.RIGHT
			move_distance = 3.2
			move_speed = 1.8
		elif "2" in n or "b" in n:
			move_direction = Vector3.LEFT
			move_distance = 3.2
			move_speed = 1.8
		elif "3" in n:
			move_direction = Vector3.UP
			move_distance = 2.2
			move_speed = 1.6
	else:
		_active_type = PlatformType.STATIC

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	_time_passed += delta
	
	match _active_type:
		PlatformType.MOVING:
			var offset: float = sin(_time_passed * move_speed) * move_distance
			position = _base_position + move_direction.normalized() * offset
		
		PlatformType.DROP:
			if _player_touching:
				_drop_offset = move_toward(_drop_offset, 1.2, delta * 3.5)
			else:
				_drop_offset = move_toward(_drop_offset, 0.0, delta * 2.0)
			position = _base_position - Vector3.UP * _drop_offset
			_player_touching = false
		
		PlatformType.FADING:
			if _shake_timer > 0.0:
				_shake_timer -= delta
				# Visual shake
				var shake_val: float = sin(_time_passed * 45.0) * 0.08
				if _visual != null:
					_visual.position.x = shake_val
				if _shake_timer <= 0.0:
					# Disappear
					_is_faded_out = true
					_disappear_timer = 2.2
					_set_platform_visible(false)
			elif _disappear_timer > 0.0:
				_disappear_timer -= delta
				if _disappear_timer <= 0.0:
					# Reappear
					_is_faded_out = false
					_set_platform_visible(true)
					if _visual != null:
						_visual.position = Vector3.ZERO

func notify_player_landed(player_node: CharacterBody3D) -> void:
	if Engine.is_editor_hint():
		return
	
	_player_touching = true
	
	match _active_type:
		PlatformType.BOUNCE:
			player_node.velocity.y = 17.5
			var game: Node = get_tree().current_scene
			if game.has_method("play_sfx"):
				game.call("play_sfx", "bounce")
			if game.has_method("on_player_bounced"):
				game.call("on_player_bounced")
		
		PlatformType.BOOST:
			var fwd: Vector3 = -player_node.global_transform.basis.z
			fwd.y = 0.0
			player_node.velocity += fwd.normalized() * 11.0
			var game: Node = get_tree().current_scene
			if game.has_method("play_sfx"):
				game.call("play_sfx", "slide")
		
		PlatformType.FADING:
			if not _is_faded_out and _shake_timer <= 0.0:
				_shake_timer = 0.8
				# Pulse warning color
				_set_warning_color(true)

func _set_platform_visible(p_visible: bool) -> void:
	if _visual != null:
		_visual.visible = p_visible
	if _collision != null:
		_collision.disabled = not p_visible
	for g in _glow_nodes:
		if is_instance_valid(g):
			g.visible = p_visible
	if _accent_mesh != null:
		_accent_mesh.visible = p_visible
	
	if p_visible:
		_set_warning_color(false)

func _set_warning_color(warn: bool) -> void:
	if _visual == null or _visual.material_override == null:
		return
	var mat: StandardMaterial3D = _visual.material_override as StandardMaterial3D
	if mat != null:
		if warn:
			mat.albedo_color = Color(0.95, 0.25, 0.15)
			mat.emission_enabled = true
			mat.emission = Color(0.95, 0.25, 0.15)
			mat.emission_energy_multiplier = 1.8
		else:
			mat.albedo_color = Color(0.75, 0.78, 0.82).lerp(platform_color.darkened(0.35), 0.55)
			mat.emission_enabled = false

func _ensure_nodes() -> void:
	if _visual == null:
		_visual = get_node_or_null("PlatformVisual") as MeshInstance3D
	if _visual == null:
		_visual = MeshInstance3D.new()
		_visual.name = "PlatformVisual"
		add_child(_visual)
		if Engine.is_editor_hint() and get_tree().edited_scene_root:
			_visual.owner = get_tree().edited_scene_root
	
	if _collision == null:
		_collision = get_node_or_null("CollisionShape3D") as CollisionShape3D
	if _collision == null:
		_collision = CollisionShape3D.new()
		_collision.name = "CollisionShape3D"
		add_child(_collision)
		if Engine.is_editor_hint() and get_tree().edited_scene_root:
			_collision.owner = get_tree().edited_scene_root
	
	# Clear old edge glows to refresh cleanly
	for g in _glow_nodes:
		if is_instance_valid(g):
			if g.get_parent() == self:
				remove_child(g)
			g.queue_free()
	_glow_nodes.clear()
	
	var old_edge: Node = get_node_or_null("EdgeGlow")
	if old_edge != null:
		remove_child(old_edge)
		old_edge.queue_free()
	
	var old_girder: Node = get_node_or_null("UnderGirder")
	if old_girder != null:
		remove_child(old_girder)
		old_girder.queue_free()
	
	# Structural recessed steel under-frame for architectural rooftop depth
	if dimensions.y >= 0.5 and dimensions.x >= 1.2 and dimensions.z >= 1.2:
		var girder := MeshInstance3D.new()
		girder.name = "UnderGirder"
		var gm := BoxMesh.new()
		gm.size = Vector3(dimensions.x * 0.88, dimensions.y * 0.38, dimensions.z * 0.88)
		girder.mesh = gm
		girder.position = Vector3(0.0, -dimensions.y * 0.5 - gm.size.y * 0.48, 0.0)
		var g_mat := StandardMaterial3D.new()
		g_mat.albedo_color = Color(0.14, 0.16, 0.19)
		g_mat.metallic = 0.72
		g_mat.roughness = 0.42
		g_mat.normal_enabled = true
		g_mat.normal_texture = PBRTextures.get_concrete_normal()
		g_mat.uv1_triplanar = true
		girder.material_override = g_mat
		add_child(girder)
		_glow_nodes.append(girder)
		if Engine.is_editor_hint() and get_tree().edited_scene_root:
			girder.owner = get_tree().edited_scene_root
	
	if show_edge_glow:
		_build_glow_trims()

func _build_glow_trims() -> void:
	var trim_thickness: float = 0.08
	var trim_height: float = 0.08
	var y_pos: float = dimensions.y * 0.5 + trim_height * 0.5
	
	var edge_configs: Array[Dictionary] = [
		{"pos": Vector3(0.0, y_pos, dimensions.z * 0.5 - trim_thickness * 0.5), "size": Vector3(dimensions.x, trim_height, trim_thickness)},
		{"pos": Vector3(0.0, y_pos, -dimensions.z * 0.5 + trim_thickness * 0.5), "size": Vector3(dimensions.x, trim_height, trim_thickness)},
		{"pos": Vector3(dimensions.x * 0.5 - trim_thickness * 0.5, y_pos, 0.0), "size": Vector3(trim_thickness, trim_height, dimensions.z)},
		{"pos": Vector3(-dimensions.x * 0.5 + trim_thickness * 0.5, y_pos, 0.0), "size": Vector3(trim_thickness, trim_height, dimensions.z)}
	]
	
	var glow_mat: StandardMaterial3D = StandardMaterial3D.new()
	var glow_col: Color = platform_color.lightened(0.15)
	glow_mat.albedo_color = glow_col.darkened(0.15)
	glow_mat.metallic = 0.72
	glow_mat.roughness = 0.25
	glow_mat.emission_enabled = true
	glow_mat.emission = glow_col
	glow_mat.emission_energy_multiplier = 1.45
	
	for cfg in edge_configs:
		var edge_m: MeshInstance3D = MeshInstance3D.new()
		var bm: BoxMesh = BoxMesh.new()
		bm.size = cfg["size"]
		edge_m.mesh = bm
		edge_m.position = cfg["pos"]
		edge_m.material_override = glow_mat
		add_child(edge_m)
		_glow_nodes.append(edge_m)
		if Engine.is_editor_hint() and get_tree().edited_scene_root:
			edge_m.owner = get_tree().edited_scene_root

func _refresh() -> void:
	if not is_inside_tree():
		return
	_ensure_nodes()
	
	# Main visual
	var box_mesh: BoxMesh = _visual.mesh as BoxMesh
	if box_mesh == null:
		box_mesh = BoxMesh.new()
		_visual.mesh = box_mesh
	box_mesh.size = dimensions
	
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.78, 0.82).lerp(platform_color.darkened(0.35), 0.55)
	mat.albedo_texture = PBRTextures.get_concrete_albedo()
	mat.normal_enabled = true
	mat.normal_texture = PBRTextures.get_concrete_normal()
	mat.normal_scale = 0.85
	mat.roughness = 0.85
	mat.roughness_texture = PBRTextures.get_concrete_roughness()
	mat.metallic = 0.18
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = false
	mat.uv1_scale = Vector3(0.45, 0.45, 0.45)
	_visual.material_override = mat
	
	# Collision
	var box_shape: BoxShape3D = _collision.shape as BoxShape3D
	if box_shape == null:
		box_shape = BoxShape3D.new()
		_collision.shape = box_shape
	box_shape.size = dimensions
