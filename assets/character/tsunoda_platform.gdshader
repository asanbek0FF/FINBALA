## Шейдер: Шейдер платформы персонажа: освещение и фактура поверхности.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform float ring_pulse = 0.0;
uniform float shadow_amount = 1.0;
uniform vec4 platform_tint : source_color = vec4(0.25, 0.67, 0.54, 1.0);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float contact = exp(-dot(p * vec2(3.1, 5.0), p * vec2(3.1, 5.0))) * 0.47 * shadow_amount;
	float ambient = exp(-dot(p * vec2(1.85, 2.5), p * vec2(1.85, 2.5))) * 0.17;
	float ripple = (1.0 - smoothstep(0.016, 0.048, abs(r - 0.68 - ring_pulse * 0.13))) * ring_pulse * 0.36;
	ALBEDO = mix(vec3(0.045, 0.13, 0.097), platform_tint.rgb, clamp(ambient + ripple * 2.5, 0.0, 1.0));
	ALPHA = clamp(contact + ambient + ripple, 0.0, 0.57) * (1.0 - smoothstep(0.9, 1.0, r));
}
