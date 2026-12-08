extends SceneTree

func _init() -> void:
	print("--- Running Full Weather Verification ---")
	
	# 1. Test WeatherSystem standalone
	var weather: WeatherSystem = WeatherSystem.new()
	print("OK: WeatherSystem instantiated")
	
	# 2. Test AudioSynth with thunder
	var audio: AudioSynth = AudioSynth.new()
	print("OK: AudioSynth initialized with thunder sound: ", audio._sounds.has("thunder"))
	if not audio._sounds.has("thunder"):
		print("FAIL: thunder sound missing")
		quit(1)
		return
	
	# 3. Test applying weather to all 10 levels
	var dummy_course = Node3D.new()
	var dummy_player = CharacterBody3D.new()
	
	for i in range(10):
		var w_name_ru = WeatherSystem.get_weather_name(i, "RU")
		var w_name_en = WeatherSystem.get_weather_name(i, "EN")
		print("Testing Level %d: %s / %s" % [i + 1, w_name_ru, w_name_en])
		
		# Clean dummy course children
		for c in dummy_course.get_children():
			dummy_course.remove_child(c)
			c.free()
			
		weather.apply_weather(i, dummy_course, dummy_player, audio)
		
		if weather.active_mat == null:
			print("FAIL: active_mat is null for level ", i)
			quit(1)
			return
		if weather.active_env == null or weather.active_env.sky == null:
			print("FAIL: active_env or sky is null for level ", i)
			quit(1)
			return
			
		print("  -> Level %d sky material: OK, particles: %s" % [i + 1, "active" if weather.active_particles != null else "none"])
		
	# 4. Test parkour.gd full compilation and ready flow
	var main_scene = load("res://main.tscn")
	if main_scene == null:
		print("FAIL: main.tscn failed to load")
		quit(1)
		return
	var main_node = main_scene.instantiate()
	root.add_child(main_node)
	print("OK: main.tscn instantiated and added to root")
	
	# Check that weather_mgr is running
	var p_script = main_node.get_script()
	if main_node.get("weather_mgr") == null:
		print("FAIL: weather_mgr not found on main_node")
		quit(1)
		return
	print("OK: main_node.weather_mgr is active: ", main_node.get("weather_mgr").name)
	
	main_node.free()
	dummy_course.free()
	dummy_player.free()
	weather.free()
	audio.free()
	
	print("--- ALL WEATHER CHECKS PASSED SUCCESSFULLY ---")
	quit(0)
