// Inverted-hull outline: draws the back faces pushed out along their normals.
// Width is scaled by view depth so outlines stay a similar thickness on screen.
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

uniform vec4 outline_color : source_color = vec4(0.06, 0.06, 0.08, 1.0);
// Outline thickness, in world units per metre of distance from the camera.
uniform float outline_width : hint_range(0.0, 0.02) = 0.006;
// Keeps nearby outlines from vanishing and distant ones from ballooning.
uniform float min_width = 0.03;
uniform float max_width = 0.6;

void vertex() {
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float dist = length(CAMERA_POSITION_WORLD - world_pos);
	float width = clamp(outline_width * dist, min_width, max_width);
	// VERTEX is in model space: undo the node's (uniform) scale so width stays in world units.
	float model_scale = length(MODEL_MATRIX[0].xyz);
	VERTEX += NORMAL * width / max(model_scale, 0.0001);
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
