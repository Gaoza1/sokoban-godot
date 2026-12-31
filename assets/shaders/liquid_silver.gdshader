shader_type canvas_item;
render_mode unshaded;

uniform vec4 silver_deep : source_color = vec4(0.486, 0.529, 0.580, 1.0);
uniform vec4 silver_base : source_color = vec4(0.682, 0.722, 0.769, 1.0);
uniform vec4 silver_light : source_color = vec4(0.945, 0.961, 0.976, 1.0);
uniform float flow_speed = 0.62;
uniform float light_strength : hint_range(0.0, 1.0) = 0.62;

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	float diagonal = UV.x * 7.5 + UV.y * 4.2;
	float wave_a = 0.5 + 0.5 * sin(diagonal - TIME * flow_speed * 1.7);
	float wave_b = 0.5 + 0.5 * sin(diagonal * 1.9 + UV.y * 8.0 - TIME * flow_speed);
	float ribbon = smoothstep(0.69, 0.97, wave_a * 0.72 + wave_b * 0.28);
	float glint = pow(max(0.0, 1.0 - distance(UV, vec2(0.38 + sin(TIME * 0.23) * 0.08, 0.31)) * 2.15), 5.0);
	vec3 cool_base = mix(silver_deep.rgb, silver_base.rgb, clamp(wave_b * 0.82 + 0.15, 0.0, 1.0));
	vec3 lit = mix(cool_base, silver_light.rgb, clamp(ribbon * light_strength + glint * 0.34, 0.0, 1.0));
	// Keep the hand-drawn dark outlines and alpha intact while letting the metal surface flow.
	float luminance = dot(source.rgb, vec3(0.299, 0.587, 0.114));
	float colored_mix = smoothstep(0.18, 0.46, source.a) * smoothstep(0.20, 0.62, luminance);
	COLOR = vec4(mix(source.rgb, lit, colored_mix), source.a);
}
