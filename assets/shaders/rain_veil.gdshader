shader_type canvas_item;
render_mode unshaded;

uniform vec4 rain_color : source_color = vec4(0.431, 0.510, 0.569, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.24;
uniform float fall_speed = 1.9;

float hash21(vec2 point) {
	return fract(sin(dot(point, vec2(41.13, 289.71))) * 43758.5453);
}

float rain_layer(vec2 uv, float columns, float rows, float speed, float seed) {
	vec2 grid = vec2(uv.x + uv.y * 0.16, uv.y * 0.58);
	grid *= vec2(columns, rows);
	grid.y += TIME * speed + seed;
	vec2 id = floor(grid);
	vec2 local = fract(grid);
	float random = hash21(id + vec2(seed, seed * 0.37));
	float enabled = step(0.62, hash21(id * 1.17 + vec2(5.0, seed)));
	float x = abs(local.x - (0.28 + random * 0.44));
	float thin = 1.0 - smoothstep(0.018, 0.065, x);
	float tail = smoothstep(0.0, 0.24, local.y) * (1.0 - smoothstep(0.42, 0.93, local.y));
	return thin * tail * enabled * (0.35 + random * 0.65);
}

void fragment() {
	float near_layer = rain_layer(UV, 34.0, 11.0, fall_speed, 2.0);
	float far_layer = rain_layer(UV + vec2(0.071, 0.033), 58.0, 19.0, fall_speed * 0.67, 11.0);
	float rain = clamp(near_layer * 0.72 + far_layer * 0.38, 0.0, 1.0);
	float edge_fade = smoothstep(0.0, 0.08, UV.x) * smoothstep(0.0, 0.08, 1.0 - UV.x);
	COLOR = vec4(rain_color.rgb, rain * intensity * edge_fade);
}
