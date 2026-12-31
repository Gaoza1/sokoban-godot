shader_type canvas_item;
render_mode unshaded;

uniform vec4 stain_color : source_color = vec4(0.345, 0.271, 0.176, 1.0);
uniform float grain_strength : hint_range(0.0, 1.0) = 0.24;
uniform float edge_strength : hint_range(0.0, 1.0) = 0.42;

float hash21(vec2 point) {
	return fract(sin(dot(point, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 local = fract(point);
	local = local * local * (3.0 - 2.0 * local);
	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
}

void fragment() {
	vec2 uv = UV;
	float fibers = value_noise(uv * vec2(86.0, 190.0));
	float dust = value_noise(uv * vec2(230.0, 230.0));
	float cloudy = value_noise(uv * vec2(7.0, 9.0));
	float grain = (fibers * 0.48 + dust * 0.32 + cloudy * 0.20) * grain_strength;
	float edge_distance = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
	float worn_edge = (1.0 - smoothstep(0.0, 0.095, edge_distance)) * edge_strength;
	float corner = (1.0 - smoothstep(0.0, 0.07, length(uv - vec2(0.0, 0.0)))) + (1.0 - smoothstep(0.0, 0.07, length(uv - vec2(1.0, 0.0)))) + (1.0 - smoothstep(0.0, 0.07, length(uv - vec2(0.0, 1.0)))) + (1.0 - smoothstep(0.0, 0.07, length(uv - vec2(1.0, 1.0))));
	float alpha = clamp(grain * 0.42 + worn_edge * 0.58 + corner * 0.12, 0.0, 0.72);
	COLOR = vec4(stain_color.rgb, alpha);
}
