## Шейдер: Шейдер светового луча для объемного освещения комнаты.
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec4 tint : source_color = vec4(1.0);
uniform float strength : hint_range(0.0, 0.12) = 0.04;
varying float along_beam;

void vertex() {
	along_beam = 0.5 - VERTEX.y;
}

void fragment() {
	float distance_fade = smoothstep(0.0, 0.12, along_beam) * (1.0 - smoothstep(0.16, 1.0, along_beam));
	float facing = max(dot(normalize(NORMAL), VIEW), 0.0);
	ALBEDO = tint.rgb;
	ALPHA = strength * distance_fade * facing * facing;
}
