// Placeholder ground: the toon bands over a large world-space field pattern,
// so forward motion is readable before real terrain exists.
shader_type spatial;

uniform vec4 field_a : source_color = vec4(0.42, 0.55, 0.28, 1.0);
uniform vec4 field_b : source_color = vec4(0.55, 0.62, 0.33, 1.0);
uniform float field_size = 80.0;
uniform float band_threshold : hint_range(0.0, 1.0) = 0.35;
uniform float band_softness : hint_range(0.0, 0.2) = 0.03;
uniform float shadow_level : hint_range(0.0, 1.0) = 0.45;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 cell = floor(world_pos.xz / field_size);
	float checker = mod(cell.x + cell.y, 2.0);
	ALBEDO = mix(field_a.rgb, field_b.rgb, checker);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float ndl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float lit = smoothstep(band_threshold - band_softness, band_threshold + band_softness, ndl);
	float band = mix(shadow_level, 1.0, lit);
	DIFFUSE_LIGHT += band * LIGHT_COLOR / PI;
}
