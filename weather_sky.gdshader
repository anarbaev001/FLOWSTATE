shader_type sky;

// Sky & Horizon Colors
uniform vec3 sky_top_color : source_color = vec3(0.08, 0.18, 0.38);
uniform vec3 sky_horizon_color : source_color = vec3(0.65, 0.78, 0.92);
uniform vec3 ground_bottom_color : source_color = vec3(0.05, 0.08, 0.12);
uniform vec3 ground_horizon_color : source_color = vec3(0.45, 0.55, 0.65);

// Sun & Moon
uniform vec3 sun_direction = vec3(0.5, 0.6, -0.6);
uniform vec3 sun_color : source_color = vec3(1.0, 0.95, 0.85);
uniform float sun_size = 0.04;
uniform float sun_glow = 0.25;
uniform bool is_night = false;
uniform vec3 moon_direction = vec3(-0.4, 0.7, 0.5);
uniform vec3 moon_color : source_color = vec3(0.9, 0.95, 1.0);
uniform float moon_size = 0.045;

// Dynamic Clouds
uniform bool clouds_enabled = true;
uniform vec3 cloud_color_bright : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 cloud_color_dark : source_color = vec3(0.55, 0.62, 0.72);
uniform float cloud_coverage = 0.45;
uniform float cloud_density = 1.0;
uniform vec2 cloud_wind_dir = vec2(0.015, 0.008);
uniform float cloud_scale = 0.18;

// Starry Night & Deep Space
uniform float star_density = 0.0;
uniform float star_twinkle_speed = 3.0;
uniform vec3 nebula_color : source_color = vec3(0.4, 0.15, 0.6);
uniform float nebula_intensity = 0.0;

// Aurora Borealis
uniform float aurora_intensity = 0.0;
uniform vec3 aurora_color_a : source_color = vec3(0.0, 0.95, 0.55);
uniform vec3 aurora_color_b : source_color = vec3(0.2, 0.4, 0.95);

// Thunderstorm Lightning
uniform float lightning_flash = 0.0;

// Procedural Hash & Noise
vec2 hash2(vec2 p) {
    p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
    return -1.0 + 2.0 * fract(sin(p) * 43758.5453123);
}

float hash1(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise2d(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(dot(hash2(i + vec2(0.0, 0.0)), f - vec2(0.0, 0.0)),
                   dot(hash2(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0)), u.x),
               mix(dot(hash2(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0)),
                   dot(hash2(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p, int octaves) {
    float val = 0.0;
    float amp = 0.5;
    mat2 rot = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6));
    for (int i = 0; i < octaves; i++) {
        val += amp * (noise2d(p) * 0.5 + 0.5);
        p = rot * p;
        amp *= 0.5;
    }
    return val;
}

// 4K Starfield generator
float stars(vec3 dir, float time) {
    vec2 sp = vec2(atan(dir.z, dir.x), asin(clamp(dir.y, -1.0, 1.0)));
    vec2 grid_uv = sp * 240.0;
    vec2 id = floor(grid_uv);
    vec2 f = fract(grid_uv) - 0.5;
    
    float rnd = hash1(id);
    if (rnd < 0.955) return 0.0;
    
    float dist = length(f);
    float twinkle = 0.7 + 0.3 * sin(time * star_twinkle_speed + rnd * 6.2831);
    float star_mag = smoothstep(0.35, 0.02, dist) * twinkle;
    
    // Add extra bright stars occasionally
    if (rnd > 0.995) {
        star_mag += smoothstep(0.5, 0.0, dist) * 1.5;
    }
    return star_mag;
}

void sky() {
    vec3 dir = normalize(EYEDIR);
    float elevation = dir.y;
    
    // Base Sky & Ground Gradient
    vec3 col;
    if (elevation >= 0.0) {
        float t = pow(clamp(elevation, 0.0, 1.0), 0.65);
        col = mix(sky_horizon_color, sky_top_color, t);
    } else {
        float t = pow(clamp(-elevation, 0.0, 1.0), 0.75);
        col = mix(ground_horizon_color, ground_bottom_color, t);
    }
    
    vec3 sun_dir_norm = normalize(sun_direction);
    vec3 moon_dir_norm = normalize(moon_direction);
    
    // Sun Disc and Atmospheric Sun Glow
    float sun_dot = max(dot(dir, sun_dir_norm), 0.0);
    float sun_glow_halo = pow(sun_dot, 8.0) * sun_glow;
    float sun_disk = smoothstep(1.0 - sun_size * 0.05, 1.0 - sun_size * 0.01, sun_dot) * 2.5;
    col += (sun_color * sun_glow_halo + sun_color * sun_disk);
    
    // Moon Disc and Halo (for night skies)
    if (is_night) {
        float moon_dot = max(dot(dir, moon_dir_norm), 0.0);
        float moon_halo = pow(moon_dot, 16.0) * 0.4;
        float moon_disk = smoothstep(1.0 - moon_size * 0.05, 1.0 - moon_size * 0.015, moon_dot) * 1.8;
        col += (moon_color * moon_halo + moon_color * moon_disk);
    }
    
    // Starfield & Cosmic Nebula (if star density > 0.0 and above horizon)
    if (star_density > 0.0 && elevation > 0.02) {
        float star_val = stars(dir, TIME);
        float horizon_fade = smoothstep(0.02, 0.25, elevation);
        col += vec3(star_val) * star_density * horizon_fade;
        
        // Cosmic Nebula ribbons
        if (nebula_intensity > 0.0) {
            vec2 neb_uv = dir.xz / (dir.y + 0.4) * 0.35;
            float neb_noise = fbm(neb_uv + vec2(0.3, 0.1), 3);
            vec3 neb = nebula_color * pow(neb_noise, 2.2) * nebula_intensity;
            col += neb * horizon_fade;
        }
    }
    
    // Aurora Borealis (Northern Lights ribbons)
    if (aurora_intensity > 0.0 && elevation > 0.05) {
        float horizon_mask = smoothstep(0.05, 0.35, elevation);
        vec2 a_uv = dir.xz / (dir.y + 0.15) * 0.28;
        float wave1 = sin(a_uv.x * 2.5 + TIME * 0.6 + sin(a_uv.y * 3.0 + TIME * 0.3));
        float wave2 = cos(a_uv.y * 2.2 - TIME * 0.4 + wave1 * 0.8);
        float a_noise = fbm(a_uv * 1.5 + vec2(TIME * 0.05, TIME * 0.02), 3);
        float ribbon = smoothstep(0.1, 0.8, wave1 * 0.5 + 0.5) * smoothstep(0.1, 0.8, wave2 * 0.5 + 0.5);
        vec3 a_col = mix(aurora_color_a, aurora_color_b, a_noise);
        col += a_col * ribbon * a_noise * aurora_intensity * horizon_mask * 1.5;
    }
    
    // Moving 4K Real-life Clouds
    if (clouds_enabled && elevation > 0.01) {
        float cloud_fade = smoothstep(0.01, 0.28, elevation);
        vec2 cloud_uv = (dir.xz / max(elevation + 0.08, 0.04)) * cloud_scale;
        vec2 wind_offset = cloud_wind_dir * TIME * 60.0;
        
        // Multi-layered cloud sampling for realistic depth
        float c_base = fbm(cloud_uv + wind_offset, 4);
        float c_detail = fbm(cloud_uv * 2.4 - wind_offset * 0.6, 3);
        float cloud_shape = c_base * 0.75 + c_detail * 0.25;
        
        // Cloud density threshold
        float c_mask = smoothstep(1.0 - cloud_coverage, 1.0 - cloud_coverage + 0.35, cloud_shape);
        
        if (c_mask > 0.001) {
            // Volumetric lighting approximation (sun light through clouds)
            float sun_forward = max(dot(dir, sun_dir_norm), 0.0);
            float rim_light = pow(sun_forward, 4.0) * 0.6;
            
            // Cloud depth shading
            vec3 c_shaded = mix(cloud_color_dark, cloud_color_bright, smoothstep(0.2, 0.9, cloud_shape) + rim_light);
            
            // Lightning flash illumination for storms
            if (lightning_flash > 0.0) {
                c_shaded += vec3(0.85, 0.92, 1.0) * lightning_flash * 2.0;
            }
            
            float alpha = clamp(c_mask * cloud_density * cloud_fade, 0.0, 1.0);
            col = mix(col, c_shaded, alpha);
        }
    }
    
    // Full sky lightning flash
    if (lightning_flash > 0.0) {
        col += vec3(0.5, 0.6, 0.85) * lightning_flash;
    }
    
    COLOR = col;
}
