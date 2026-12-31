shader_type canvas_item;
render_mode unshaded;

uniform vec4 gaslight_core : source_color = vec4(1.0, 0.843, 0.608, 1.0);
uniform vec4 gaslight_warm : source_color = vec4(0.953, 0.706, 0.373, 1.0);
uniform vec2 lamp_center = vec2(0.83, 0.12);
uniform float intensity : hint_range(0.0, 1.0) = 0.70;
uniform float breathing_speed = 0.72;

void fragment() {
	float distance_to_lamp = distance(UV, lamp_center);
	float core = exp(-distance_to_lamp * distance_to_lamp * 105.0);
	float halo = exp(-distance_to_lamp * distance_to_lamp * 10.5);
	float wide = exp(-distance_to_lamp * distance_to_lamp * 3.2);
	float breathe = 0.92 + 0.08 * sin(TIME * breathing_speed);
	float cone = smoothstep(0.62, 0.10, distance_to_lamp) * (0.18 + 0.08 * sin((UV.x - 0.82) * 4.0 + TIME * 0.11));
	float alpha = clamp((core * 0.34 + halo * 0.23 + wide * 0.09 + cone * 0.15) * intensity * breathe, 0.0, 0.70);
	vec3 color = mix(gaslight_warm.rgb, gaslight_core.rgb, clamp(core * 1.2 + halo * 0.35, 0.0, 1.0));
	COLOR = vec4(color, alpha);
}
