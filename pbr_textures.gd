extends RefCounted

static var _initialized: bool = false
static var _concrete_alb: Texture2D
static var _concrete_norm: Texture2D
static var _concrete_rough: Texture2D
static var _fabric_norm: Texture2D
static var _city_alb: Texture2D
static var _city_emissive: Texture2D

static func _ensure_init() -> void:
	if _initialized:
		return
	_initialized = true
	
	# 1. High-Res 512x512 Architectural Concrete & Expansion Joint Maps
	var fn := FastNoiseLite.new()
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.frequency = 0.045
	fn.fractal_octaves = 5
	fn.fractal_lacunarity = 2.15
	fn.fractal_gain = 0.54
	
	var fine := FastNoiseLite.new()
	fine.noise_type = FastNoiseLite.TYPE_CELLULAR
	fine.frequency = 0.14
	fine.cellular_jitter = 0.90
	fine.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2
	
	var sz: int = 512
	var img_alb := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var img_h := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var img_r := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	
	var base_img: Image = fn.get_seamless_image(sz, sz)
	var fine_img: Image = fine.get_seamless_image(sz, sz)
	
	for y in range(sz):
		var my: int = y % 256
		var seam_y: bool = my < 3 or my == 255
		var bevel_y: bool = (not seam_y) and (my < 6 or my > 252)
		for x in range(sz):
			var mx: int = x % 256
			var seam_x: bool = mx < 3 or mx == 255
			var bevel_x: bool = (not seam_x) and (mx < 6 or mx > 252)
			var n_val: float = base_img.get_pixel(x, y).r
			var f_val: float = fine_img.get_pixel(x, y).r
			var h: float = n_val * 0.65 + f_val * 0.35
			if seam_x or seam_y:
				h *= 0.18
			elif bevel_x or bevel_y:
				h = h * 0.65 + 0.15
			
			var tone: float = lerpf(0.70, 1.0, h)
			if seam_x or seam_y:
				tone *= 0.55
			img_alb.set_pixel(x, y, Color(tone, tone, tone, 1.0))
			img_h.set_pixel(x, y, Color(h, h, h, 1.0))
			
			var rough: float = lerpf(0.36, 0.86, 1.0 - n_val * 0.72)
			if seam_x or seam_y:
				rough = 0.96
			img_r.set_pixel(x, y, Color(rough, rough, rough, 1.0))
	
	img_h.bump_map_to_normal_map(4.2)
	img_alb.generate_mipmaps()
	img_h.generate_mipmaps()
	img_r.generate_mipmaps()
	
	_concrete_alb = ImageTexture.create_from_image(img_alb)
	_concrete_norm = ImageTexture.create_from_image(img_h)
	_concrete_rough = ImageTexture.create_from_image(img_r)
	
	# 2. High-Res 256x256 Cloth / Leather / Brushed Metal Micro-Normal
	var fn_fab := FastNoiseLite.new()
	fn_fab.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn_fab.frequency = 0.22
	fn_fab.fractal_octaves = 4
	var fab_img: Image = fn_fab.get_seamless_image(256, 256)
	fab_img.bump_map_to_normal_map(2.2)
	fab_img.generate_mipmaps()
	_fabric_norm = ImageTexture.create_from_image(fab_img)
	
	# 3. High-Res 256x512 Glass Skyscraper Curtain Wall Grid
	var city_a := Image.create(256, 512, false, Image.FORMAT_RGBA8)
	var city_e := Image.create(256, 512, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	for y in range(512):
		var floor_band: bool = (y % 32) >= 7 and (y % 32) <= 27
		for x in range(256):
			var win_col: bool = (x % 32) >= 5 and (x % 32) <= 25
			if floor_band and win_col:
				var cell_seed: int = (x / 32) * 193 + (y / 32) * 1217
				rng.seed = cell_seed
				var lit: bool = rng.randf() > 0.60
				var shade: float = rng.randf_range(0.14, 0.24)
				city_a.set_pixel(x, y, Color(shade, shade * 1.15, shade * 1.35, 1.0))
				if lit:
					var warm: float = rng.randf_range(0.65, 1.0)
					city_e.set_pixel(x, y, Color(1.0 * warm, 0.88 * warm, 0.68 * warm, 1.0))
				else:
					city_e.set_pixel(x, y, Color(0.0, 0.0, 0.0, 1.0))
			else:
				city_a.set_pixel(x, y, Color(0.26, 0.29, 0.34, 1.0))
				city_e.set_pixel(x, y, Color(0.0, 0.0, 0.0, 1.0))
	city_a.generate_mipmaps()
	city_e.generate_mipmaps()
	_city_alb = ImageTexture.create_from_image(city_a)
	_city_emissive = ImageTexture.create_from_image(city_e)

static func get_concrete_albedo() -> Texture2D:
	_ensure_init()
	return _concrete_alb

static func get_concrete_normal() -> Texture2D:
	_ensure_init()
	return _concrete_norm

static func get_concrete_roughness() -> Texture2D:
	_ensure_init()
	return _concrete_rough

static func get_fabric_normal() -> Texture2D:
	_ensure_init()
	return _fabric_norm

static func get_city_albedo() -> Texture2D:
	_ensure_init()
	return _city_alb

static func get_city_emissive() -> Texture2D:
	_ensure_init()
	return _city_emissive
