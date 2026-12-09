## Шейдер: Шейдер пола комнаты: текстура поверхности и локальное освещение.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 wood_color : source_color = vec4(0.82, 0.60, 0.44, 1.0);
varying vec2 floor_position;

void vertex() {
	floor_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 planks = floor_position / vec2(4.6, 1.05);
	planks.x += mod(floor(planks.y), 3.0) * 0.31;
	vec2 id = floor(planks);
	vec2 tile = fract(planks);
	vec2 edge = min(tile, 1.0 - tile);
	vec2 pixels = fwidth(planks);
	float seam = min(smoothstep(0.002, 0.004 + pixels.x, edge.x),
		smoothstep(0.006, 0.009 + pixels.y, edge.y));
	float shade = fract(sin(dot(id, vec2(61.87, 29.48))) * 41389.8);
	float grain = sin(floor_position.y * 22.0 + sin(floor_position.x * 1.34) * 0.48) * 0.009;
	grain += sin(floor_position.y * 51.0 + sin(floor_position.x * 0.85) * 1.1) * 0.006;
	ALBEDO = wood_color.rgb * (0.975 + shade * 0.053 + grain) * mix(0.89, 1.0, seam);
	ROUGHNESS = mix(0.91, 0.64, seam);
}
