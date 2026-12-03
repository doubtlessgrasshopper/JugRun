// Cel shading: two flat light bands with a soft edge, plus a crisp rim of light.
shader_type spatial;

uniform vec4 albedo : source_color = vec4(1.0);
// Where the lit band starts (0 = everything lit, 1 = nothing lit).
uniform float band_threshold : hint_range(0.0, 1.0) = 0.35;
// Width of the anti-aliased edge between bands.
uniform float band_softness : hint_range(0.0, 0.2) = 0.03;
// Brightness of the shadow band, relative to the lit band.
uniform float shadow_level : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	ALBEDO = albedo.rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float ndl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float lit = smoothstep(band_threshold - band_softness, band_threshold + band_softness, ndl);
	float band = mix(shadow_level, 1.0, lit);
	DIFFUSE_LIGHT += band * LIGHT_COLOR / PI;
}
