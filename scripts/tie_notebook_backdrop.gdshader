## Шейдер: Фоновый шейдер тетради: размытие и затемнение для модального окна.
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D room : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 scene = textureLod(room, SCREEN_UV, 3.2 * amount).rgb;
	vec3 veil = vec3(0.27, 0.22, 0.33);
	COLOR = vec4(mix(scene, veil, 0.56 * amount), 1.0);
}
