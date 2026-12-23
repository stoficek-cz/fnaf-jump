shader_type canvas_item;

// Soft CRT / old-monitor overlay for a subtle retro FNaF 3 / 5 minigame look.
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float curvature : hint_range(0.0, 0.4) = 0.08;
uniform float scanline_opacity : hint_range(0.0, 1.0) = 0.48;
uniform float scanline_count : hint_range(1.0, 960.0) = 220.0;
uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.48;
uniform vec4 border_color : source_color = vec4(0.025, 0.025, 0.03, 1.0);
uniform float rolling_bar_strength : hint_range(0.0, 0.15) = 0.025;
uniform float rolling_bar_speed : hint_range(0.0, 0.5) = 0.06;
uniform float grain_strength : hint_range(0.0, 0.1) = 0.018;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	// Gentle barrel distortion; UVs outside 0.0..1.0 form the rounded border.
	vec2 centered = UV * 2.0 - 1.0;
	float radial = dot(centered, centered) * 0.25;
	vec2 warped = centered * (1.0 + curvature * radial);
	vec2 curved_uv = warped * 0.5 + 0.5;

	if (curved_uv.x < 0.0 || curved_uv.x > 1.0 || curved_uv.y < 0.0 || curved_uv.y > 1.0) {
		COLOR = border_color;
	} else {
		vec3 color = texture(screen_texture, curved_uv).rgb;

		// Hard-edged, slightly squared horizontal scanlines for a classic minigame CRT look.
		float scan_wave = sin(UV.y * scanline_count * TAU);
		float dark_line = smoothstep(-0.1, 0.1, -scan_wave);
		color *= 1.0 - scanline_opacity * dark_line;

		// Very subtle, slow-moving horizontal tracking / rolling bar.
		float bar_pos = fract(TIME * rolling_bar_speed);
		float bar_dy = abs(fract(UV.y - bar_pos + 0.5) - 0.5);
		float rolling_bar = exp(-bar_dy * bar_dy * 400.0);
		color *= 1.0 + rolling_bar_strength * rolling_bar;

		// Faint animated grain, quantized to ~24fps for a retro feel.
		float grain_t = floor(TIME * 24.0);
		vec2 grain_coord = floor(UV / SCREEN_PIXEL_SIZE) + vec2(grain_t * 17.0, grain_t * 31.0);
		float grain = hash21(grain_coord) - 0.5;
		color = clamp(color + vec3(grain * grain_strength), 0.0, 1.0);

		// Soft corner vignette.
		float vig = clamp(pow(16.0 * curved_uv.x * curved_uv.y * (1.0 - curved_uv.x) * (1.0 - curved_uv.y), 0.25), 0.0, 1.0);
		color *= mix(1.0, vig, vignette_intensity);

		// Subtle 1-2px inner glass rim just inside the curved border.
		vec2 edge_px = min(curved_uv, 1.0 - curved_uv) / SCREEN_PIXEL_SIZE;
		float rim = 1.0 - smoothstep(0.0, 2.0, min(edge_px.x, edge_px.y));
		color *= 1.0 - 0.22 * rim;

		COLOR = vec4(color, 1.0);
	}
}
