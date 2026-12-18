shader_type canvas_item;

// In-app stand-in for Mica: blur the already-drawn wallpaper and mix a theme tint.
// This cannot sample the real desktop or use the Windows compositor.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec4 tint_color : source_color = vec4(0.953, 0.953, 0.953, 1.0);
uniform float tint_opacity = 0.5;
uniform float blur_radius = 22.0;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_radius;
	vec3 acc = vec3(0.0);
	float wsum = 0.0;
	for (int y = -3; y <= 3; y++) {
		for (int x = -3; x <= 3; x++) {
			vec2 o = vec2(float(x), float(y)) * px / 3.0;
			float w = 1.0 - length(vec2(float(x), float(y))) / 5.0;
			acc += texture(screen_tex, SCREEN_UV + o).rgb * w;
			wsum += w;
		}
	}
	vec3 blurred = acc / max(wsum, 0.0001);
	vec3 mica = mix(blurred, tint_color.rgb, tint_opacity);
	COLOR = vec4(mica, 1.0);
}
