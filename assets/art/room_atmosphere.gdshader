## Шейдер: Шейдер атмосферы комнаты: рассеянный свет и цветовые эффекты сцены.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec4 tint : source_color = vec4(1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.4;
uniform bool animate = true;

void fragment() {
	float clock = animate ? TIME : 0.0;
	float plume = 0.5 + sin(UV.y * 6.9 - clock * 1.8) * (0.24 - UV.y * 0.11);
	float body = 1.0 - smoothstep(0.04, 0.28 - UV.y * 0.14, abs(UV.x - plume));
	float tips = smoothstep(0.05, 0.29, UV.y) * (1.0 - smoothstep(0.82, 1.0, UV.y));
	float halo = body * tips * (0.20 + sin(clock * 1.65 + UV.y * 7.0) * 0.035);
	ALBEDO = tint.rgb;
	ALPHA = halo * strength * tint.a;
}
