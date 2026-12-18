shader_type canvas_item;

uniform vec4 color_a : source_color = vec4(0.18, 0.42, 0.78, 1.0);
uniform vec4 color_b : source_color = vec4(0.55, 0.28, 0.72, 1.0);
uniform vec4 color_c : source_color = vec4(0.12, 0.62, 0.58, 1.0);
uniform vec4 color_d : source_color = vec4(0.86, 0.46, 0.28, 1.0);

void fragment() {
	vec2 uv = UV;
	float n1 = smoothstep(0.0, 1.0, 1.0 - distance(uv, vec2(0.22, 0.28)) * 1.35);
	float n2 = smoothstep(0.0, 1.0, 1.0 - distance(uv, vec2(0.78, 0.22)) * 1.45);
	float n3 = smoothstep(0.0, 1.0, 1.0 - distance(uv, vec2(0.62, 0.78)) * 1.25);
	float n4 = smoothstep(0.0, 1.0, 1.0 - distance(uv, vec2(0.18, 0.82)) * 1.55);
	vec3 col = mix(color_a.rgb, color_b.rgb, n1);
	col = mix(col, color_c.rgb, n2 * 0.85);
	col = mix(col, color_d.rgb, n3 * 0.55);
	col = mix(col, color_b.rgb, n4 * 0.4);
	COLOR = vec4(col, 1.0);
}
