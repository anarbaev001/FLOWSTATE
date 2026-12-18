shader_type sky;

// Sky & Horizon Colors
uniform vec3 sky_top_color : source_color = vec3(0.02, 0.24, 0.62);
uniform vec3 sky_mid_color : source_color = vec3(0.09, 0.44, 0.82);
uniform vec3 sky_horizon_color : source_color = vec3(0.54, 0.78, 0.96);
uniform vec3 ground_bottom_color : source_color = vec3(0.05, 0.08, 0.12);
uniform vec3 ground_horizon_color : source_color = vec3(0.45, 0.55, 0.65);

// Sun & Moon
uniform vec3 sun_direction = vec3(0.5, 0.6, -0.6);
uniform vec3 sun_color : source_color = vec3(1.0, 0.96, 0.88);
uniform float sun_size = 0.04;
uniform float sun_glow = 0.25;
uniform bool is_night = false;
uniform vec3 moon_direction = vec3(-0.4, 0.7, 0.5);
uniform vec3 moon_color : source_color = vec3(0.9, 0.95, 1.0);
uniform float moon_size = 0.045;

// Dynamic 4K Clouds
uniform bool clouds_enabled = true;
uniform bool volumetric_cumulus = true;
uniform vec3 cloud_color_bright : source_color = vec3(1.0, 0.99, 0.97);
uniform vec3 cloud_color_dark : source_color = vec3(0.42, 0.56, 0.76);
uniform float cloud_coverage = 0.48;
uniform float cloud_density = 1.0;
uniform vec2 cloud_wind_dir = vec2(0.004, 0.002);
uniform float cloud_scale = 0.16;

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

// Ultra-fast trigonometric-free 2D hash (Dave Hoskins style - 4 ALU cycles, zero sin())
float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

// Smooth C2 quintic value noise (organic photographic curves, zero blocky artifacts)
float vnoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// Fast 3-octave FBM
float fbm3(vec2 p) {
    float v = 0.52 * vnoise(p);
    p = p * 2.04 + vec2(19.3, 47.1);
    v += 0.28 * vnoise(p);
    p = p * 2.07 + vec2(11.7, 29.3);
    v += 0.14 * vnoise(p);
    return v;
}

// Photorealistic cumulus cauliflower billow generator (5 fast lookups)
float cumulus_shape(vec2 p) {
    float macro = vnoise(p * 0.46);
    float billow1 = 1.0 - abs(vnoise(p * 1.12) * 2.0 - 1.0);
    float billow2 = 1.0 - abs(vnoise(p * 2.40 + vec2(13.1, 7.4)) * 2.0 - 1.0);
    float fine_edge = 1.0 - abs(vnoise(p * 5.40 + vec2(3.7, 17.9)) * 2.0 - 1.0);
    float wisp = vnoise(p * 9.8 + vec2(21.1, 5.3));
    return macro * 0.44 + billow1 * 0.29 + billow2 * 0.16 + fine_edge * 0.07 + wisp * 0.04;
}

// Fast 4K Starfield
float stars(vec3 dir, float time) {
    vec2 sp = vec2(atan(dir.z, dir.x), asin(clamp(dir.y, -1.0, 1.0)));
    vec2 grid_uv = sp * 240.0;
    vec2 id = floor(grid_uv);
    vec2 f = fract(grid_uv) - 0.5;
    float rnd = hash12(id);
    if (rnd < 0.955) return 0.0;
    float dist = length(f);
    float twinkle = 0.72 + 0.28 * sin(time * star_twinkle_speed + rnd * 6.2831);
    float mag = smoothstep(0.35, 0.02, dist) * twinkle;
    if (rnd > 0.995) {
        mag += smoothstep(0.5, 0.0, dist) * 1.5;
    }
    return mag;
}

void sky() {
    vec3 dir = normalize(EYEDIR);
    float elevation = dir.y;
    
    // Atmospheric sky gradient
    vec3 col;
    if (elevation >= 0.0) {
        float t1 = smoothstep(0.0, 0.28, elevation);
        float t2 = smoothstep(0.18, 0.92, elevation);
        col = mix(sky_horizon_color, sky_mid_color, t1);
        col = mix(col, sky_top_color, t2);
    } else {
        float t = pow(clamp(-elevation, 0.0, 1.0), 0.75);
        col = mix(ground_horizon_color, ground_bottom_color, t);
    }
    
    vec3 sun_dir_norm = normalize(sun_direction);
    float sun_dot = max(dot(dir, sun_dir_norm), 0.0);
    float mie_wide = pow(sun_dot, 5.0) * sun_glow * 0.55;
    float sun_glow_halo = pow(sun_dot, 24.0) * sun_glow;
    float sun_disk = smoothstep(1.0 - sun_size * 0.045, 1.0 - sun_size * 0.008, sun_dot) * 2.8;
    col += (sun_color * (mie_wide + sun_glow_halo + sun_disk));
    
    // Ultra-fast skip for ambient GI / reflection cubemap pass (massive FPS boost!)
    if (AT_CUBEMAP_PASS) {
        if (clouds_enabled && elevation > 0.0) {
            col = mix(col, mix(cloud_color_dark, cloud_color_bright, 0.65), cloud_coverage * 0.35);
        }
        COLOR = col;
    } else {
        // Moon Disc and Halo
        if (is_night) {
            vec3 moon_dir_norm = normalize(moon_direction);
            float moon_dot = max(dot(dir, moon_dir_norm), 0.0);
            float moon_halo = pow(moon_dot, 16.0) * 0.4;
            float moon_disk = smoothstep(1.0 - moon_size * 0.05, 1.0 - moon_size * 0.015, moon_dot) * 1.8;
            col += (moon_color * moon_halo + moon_color * moon_disk);
        }
        
        // Starfield & Cosmic Nebula
        if (star_density > 0.0 && elevation > 0.02) {
            float star_val = stars(dir, TIME);
            float horizon_fade = smoothstep(0.02, 0.25, elevation);
            col += vec3(star_val) * star_density * horizon_fade;
            if (nebula_intensity > 0.0) {
                vec2 neb_uv = dir.xz / (dir.y + 0.4) * 0.35;
                float neb_noise = fbm3(neb_uv + vec2(0.3, 0.1));
                col += nebula_color * pow(neb_noise, 2.2) * nebula_intensity * horizon_fade;
            }
        }
        
        // Aurora Borealis
        if (aurora_intensity > 0.0 && elevation > 0.05) {
            float horizon_mask = smoothstep(0.05, 0.35, elevation);
            vec2 a_uv = dir.xz / (dir.y + 0.15) * 0.28;
            float wave1 = sin(a_uv.x * 2.5 + TIME * 0.6 + sin(a_uv.y * 3.0 + TIME * 0.3));
            float wave2 = cos(a_uv.y * 2.2 - TIME * 0.4 + wave1 * 0.8);
            float a_noise = fbm3(a_uv * 1.5 + vec2(TIME * 0.05, TIME * 0.02));
            float ribbon = smoothstep(0.1, 0.8, wave1 * 0.5 + 0.5) * smoothstep(0.1, 0.8, wave2 * 0.5 + 0.5);
            vec3 a_col = mix(aurora_color_a, aurora_color_b, a_noise);
            col += a_col * ribbon * a_noise * aurora_intensity * horizon_mask * 1.5;
        }
        
        // Fast Single-Pass 4K Volumetric-Style Cumulus & Cirrus Clouds
        if (clouds_enabled && elevation > 0.005) {
            float horizon_fade = smoothstep(0.005, 0.16, elevation);
            vec2 drift = cloud_wind_dir * TIME * 12.0;
            
            if (volumetric_cumulus) {
                // Perspective-warped UV creates towering cumulus mountains rising from the horizon
                vec2 base_uv = (dir.xz / (elevation + 0.13)) * (cloud_scale * 1.35) + drift;
                
                // Main cumulus shape (only 4 ultra-fast non-trig noise lookups!)
                float shape = cumulus_shape(base_uv);
                
                // High thin cirrus wisp layer drifting at upper altitude
                float cirrus = vnoise(base_uv * 1.7 - drift * 0.35 + vec2(7.2, 3.1));
                float cirrus_alpha = smoothstep(0.64, 0.90, cirrus) * 0.28 * horizon_fade;
                col = mix(col, mix(sky_horizon_color, cloud_color_bright, 0.85), cirrus_alpha);
                
                float c_thresh = 1.0 - cloud_coverage;
                float c_mask = smoothstep(c_thresh, c_thresh + 0.22, shape);
                
                if (c_mask > 0.001) {
                    // Single directional shadow lookup toward the sun for 3D cauliflower depth!
                    vec2 sun_offset = sun_dir_norm.xz * 0.14;
                    float shadow_sample = vnoise((base_uv + sun_offset) * 1.15);
                    float light_grad = clamp((shape - shadow_sample * 0.52) * 2.1 + elevation * 0.55, 0.0, 1.0);
                    
                    // Warm sunlit bright top edge + silver-lining forward scattering + cool steel-blue base
                    float rim = pow(sun_dot, 5.0) * 0.35 + pow(sun_dot, 16.0) * 0.38;
                    vec3 c_col = mix(cloud_color_dark, cloud_color_bright, clamp(light_grad + rim, 0.0, 1.0));
                    
                    // Soft distant horizon blend
                    c_col = mix(mix(sky_horizon_color, cloud_color_bright, 0.6), c_col, smoothstep(0.01, 0.26, elevation));
                    
                    if (lightning_flash > 0.0) {
                        c_col += vec3(0.85, 0.92, 1.0) * lightning_flash * 2.0;
                    }
                    col = mix(col, c_col, clamp(c_mask * cloud_density * horizon_fade, 0.0, 1.0));
                }
            } else {
                vec2 cloud_uv = (dir.xz / max(elevation + 0.08, 0.04)) * cloud_scale + drift;
                float c_base = fbm3(cloud_uv);
                float c_mask = smoothstep(1.0 - cloud_coverage, 1.0 - cloud_coverage + 0.35, c_base);
                if (c_mask > 0.001) {
                    float rim = pow(sun_dot, 4.0) * 0.6;
                    vec3 c_col = mix(cloud_color_dark, cloud_color_bright, smoothstep(0.2, 0.9, c_base) + rim);
                    if (lightning_flash > 0.0) {
                        c_col += vec3(0.85, 0.92, 1.0) * lightning_flash * 2.0;
                    }
                    col = mix(col, c_col, clamp(c_mask * cloud_density * horizon_fade, 0.0, 1.0));
                }
            }
        }
        
        if (lightning_flash > 0.0) {
            col += vec3(0.5, 0.6, 0.85) * lightning_flash;
        }
        
        COLOR = col;
    }
}
