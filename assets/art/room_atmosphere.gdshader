shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform int mode = 0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.4;
uniform bool animate = true;

void fragment() {
	float clock = animate ? TIME : 0.0;
	float halo;
	if (mode == 2) {
		float envelope = smoothstep(0.02, 0.20, UV.y) * (1.0 - smoothstep(0.49, 1.0, UV.y));
		float soft_edge = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.8);
		float dust = pow(max(0.0, sin(UV.x * 313.0 + UV.y * 77.0 + clock * 0.21)
			* sin(UV.y * 119.0 + UV.x * 93.0 - clock * 0.32)), 19.0);
		halo = envelope * soft_edge * (0.09 + dust * 0.22);
	} else if (mode == 0) {
		vec2 center = (UV - vec2(0.37, 0.35)) / vec2(0.66, 0.62);
		float edge = (1.0 - smoothstep(0.15, 1.0, length(center)));
		float slant = 1.0 - smoothstep(0.15, 0.53, abs(UV.x - 0.23 - UV.y * 0.35));
		float dust = pow(max(0.0, sin(UV.x * 84.0 + UV.y * 34.0 - clock * 0.23)
				* sin(UV.y * 119.0 + UV.x * 17.0 + clock * 0.40)), 21.0);
		halo = edge * slant * (0.17 + dust * 0.45);
	} else {
		float plume = 0.5 + sin(UV.y * 6.9 - clock * 1.8) * (0.24 - UV.y * 0.11);
		float body = 1.0 - smoothstep(0.04, 0.28 - UV.y * 0.14, abs(UV.x - plume));
		float tips = smoothstep(0.05, 0.29, UV.y) * (1.0 - smoothstep(0.82, 1.0, UV.y));
		halo = body * tips * (0.20 + sin(clock * 1.65 + UV.y * 7.0) * 0.035);
	}
	ALBEDO = tint.rgb;
	ALPHA = halo * strength * tint.a;
}
