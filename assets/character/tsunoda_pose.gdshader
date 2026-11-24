shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D color_texture : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 room_tint : source_color = vec4(1.0);
uniform bool is_outline = false;
uniform bool is_eye = false;
uniform mat4 mesh_to_puppet;
uniform mat4 puppet_to_mesh;
uniform vec3 eye_center = vec3(0.0);
uniform vec3 face_pose = vec3(0.0);
uniform float eye_open = 1.0;
uniform float wink = 0.0;
uniform vec2 arm_pose = vec2(0.0);
uniform vec2 ear_pose = vec2(0.0);
uniform float smile_amount = 0.0;
uniform float blush_amount = 0.0;
uniform float mouth_shape = 0.0;
uniform float mouth_open = 0.0;
uniform float walk_phase = 0.0;
uniform float walk_strength = 0.0;
uniform int wardrobe = 0;
uniform vec4 cloth_color : source_color = vec4(0.91, 0.46, 0.65, 1.0);
uniform vec4 wardrobe_color : source_color = vec4(0.15, 0.69, 0.92, 1.0);
uniform vec4 outline_tint : source_color = vec4(0.21, 0.15, 0.19, 1.0);
varying vec3 resting_point;

vec2 spin(vec2 coord, float angle) {
	float s = sin(angle);
	float c = cos(angle);
	return vec2(coord.x * c - coord.y * s, coord.x * s + coord.y * c);
}

void vertex() {
	vec3 part = (mesh_to_puppet * vec4(VERTEX, 1.0)).xyz;
	resting_point = part;
	float stride = walk_phase + step(0.08, part.x) * PI;
	float foot = (1.0 - smoothstep(0.34, 0.93, part.y)) * walk_strength;
	part.z += sin(stride) * foot * 0.28;
	part.y += max(0.0, cos(stride)) * foot * 0.19;
	if (is_eye) {
		float offset_x = (part.x - eye_center.x) / 0.26;
		float openness = max(0.045, eye_open * (1.0 - max(0.0, sign(eye_center.x) * wink)));
		part.y = eye_center.y + (part.y - eye_center.y) * openness;
		part.y += smile_amount * (0.075 - offset_x * offset_x * 0.10);
	}

	// Separate the arms and ear tips on the supplied unrigged mesh.
	float side = part.x < 0.08 ? -1.0 : 1.0;
	float arm_angle = side < 0.0 ? arm_pose.x : arm_pose.y;
	float arm_weight = smoothstep(0.49, 0.97, abs(part.x - 0.08));
	arm_weight *= smoothstep(1.02, 1.22, part.y) * (1.0 - smoothstep(1.70, 2.08, part.y));
	vec2 shoulder = vec2(0.08 + 0.48 * side, 1.48);
	part.xy = shoulder + spin(part.xy - shoulder, arm_angle * side * arm_weight);

	float ear_angle = side < 0.0 ? ear_pose.x : ear_pose.y;
	float ear_weight = smoothstep(0.64, 1.45, abs(part.x - 0.08)) * smoothstep(3.3, 3.9, part.y);
	vec2 ear_root = vec2(0.08 + 0.64 * side, 3.60);
	part.xy = ear_root + spin(part.xy - ear_root, ear_angle * side * ear_weight);

	float head_weight = smoothstep(1.65, 2.55, part.y);
	vec3 head = part - vec3(0.08, 1.97, 0.0);
	head.yz = spin(head.yz, face_pose.x * head_weight);
	head.xz = spin(head.xz, face_pose.y * head_weight);
	head.xy = spin(head.xy, face_pose.z * head_weight);
	part = head + vec3(0.08, 1.97, 0.0);
	VERTEX = (puppet_to_mesh * vec4(part, 1.0)).xyz;
}

void fragment() {
	if (is_outline) {
		ALBEDO = outline_tint.rgb;
	} else {
		vec3 base = texture(color_texture, UV).rgb;
		if (wardrobe > 0 && !is_eye && resting_point.y < 2.16) {
			float cloth = 1.0 - smoothstep(0.06, 0.18, distance(base, cloth_color.rgb));
			vec3 recolor = wardrobe_color.rgb;
			if (wardrobe == 2) {
				vec2 tile = fract(UV * 31.0) - 0.5;
				float bloom = min(length(tile + vec2(0.13, 0.0)), length(tile - vec2(0.13, 0.0)));
				bloom = min(bloom, min(length(tile + vec2(0.0, 0.13)), length(tile - vec2(0.0, 0.13))));
				recolor = mix(recolor, vec3(1.0, 0.85, 0.51), (1.0 - smoothstep(0.12, 0.16, bloom)) * 0.7);
			}
			base = mix(base, recolor, cloth);
		}
		if (!is_eye) {
			vec2 cheek = vec2((abs(resting_point.x - 0.08) - 0.61) * 5.0, (resting_point.y - 2.64) * 7.0);
			float warmth = exp(-dot(cheek, cheek)) * smoothstep(0.55, 0.93, resting_point.z);
			base = mix(base, vec3(1.0, 0.47, 0.55), warmth * blush_amount * 0.34);

			// Preserve the original mouth at rest and reveal expression on the muzzle.
			float expression = smoothstep(0.035, 0.27, max(abs(mouth_shape), mouth_open));
			vec2 mouth = resting_point.xy - vec2(0.018, 2.239);
			float muzzle = smoothstep(1.13, 1.29, resting_point.z);
			float mask = (1.0 - smoothstep(0.75, 1.23, length(mouth * vec2(3.9, 6.2)))) * muzzle;
			base = mix(base, vec3(0.985), mask * expression);
			float half_width = 0.13 + mouth_shape * 0.037 - mouth_open * 0.042;
			float u = mouth.x / max(0.066, half_width);
			float arch = clamp(u * u, 0.0, 1.0) * mouth_shape * 0.074;
			float height = 0.017 + mouth_open * 0.075;
			float ink_distance = length(vec2(u, (mouth.y - arch) / height));
			float feather = clamp(fwidth(ink_distance) * 0.7, 0.06, 0.4);
			float ink = (1.0 - smoothstep(0.94 - feather, 0.94 + feather, ink_distance)) * muzzle;
			float tongue = smoothstep(-0.04, -0.016, mouth.y) * (1.0 - smoothstep(-0.016, 0.005, mouth.y));
			vec3 ink_color = mix(vec3(0.10, 0.053, 0.05), vec3(0.79, 0.30, 0.39), tongue * mouth_open * 0.66);
			base = mix(base, ink_color, ink * expression);
		}
		vec3 norm = normalize(NORMAL);
		float light = max(dot(norm, normalize(vec3(-0.46, 0.64, 0.69))), 0.0);
		float rim = pow(1.0 - abs(norm.z), 3.0);
		ALBEDO = (base * (0.83 + 0.18 * light) + rim * vec3(0.025, 0.028, 0.069)) * tint.rgb;
	}
	ALBEDO *= room_tint.rgb;
}
