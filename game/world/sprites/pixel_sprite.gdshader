// Pixel-art sprite for the HD-2D look, used by every PixelSprite3D.
// - Billboarded on the Y axis only: it turns to face the camera but stays upright.
// - Lit by the scene's lights ("shaded").
// - Alpha cut (not blended), so it sorts with 3D objects and casts shadows.
// Why a custom shader instead of Sprite3D's built-in one: a standing sprite
// faces the camera, so a light from above hits it edge-on and leaves it dark.
// normal_up_tilt bends its lighting normal upwards so overhead lights work.
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_disabled;

uniform sampler2D texture_albedo : source_color, filter_nearest;
// Off for things fixed to a wall or lying flat.
uniform bool billboard = true;
// 0 = lit as if facing the camera, 1 = lit as if facing straight up.
uniform float normal_up_tilt : hint_range(0.0, 1.0) = 0.45;
// Makes the sprite glow (lanterns, mushrooms). 0 = no glow.
uniform float emission_energy : hint_range(0.0, 16.0) = 0.0;
// Turns the sprite white for a moment when it is hit. 0 = normal, 1 = white.
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	if (billboard) {
		// Same maths as Godot's own Y-billboard. MAIN_CAM_INV_VIEW_MATRIX keeps the
		// sprite facing the main camera even in the shadow pass, so shadows match.
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
			vec4(normalize(cross(vec3(0.0, 1.0, 0.0), MAIN_CAM_INV_VIEW_MATRIX[2].xyz)), 0.0),
			vec4(0.0, 1.0, 0.0, 0.0),
			vec4(normalize(cross(MAIN_CAM_INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0),
			MODEL_MATRIX[3]);
		MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
			vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
			vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
			vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
			vec4(0.0, 0.0, 0.0, 1.0));
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	}
}

void fragment() {
	vec4 texel = texture(texture_albedo, UV);
	// COLOR carries the Sprite3D's modulate colour.
	ALBEDO = texel.rgb * COLOR.rgb;
	ALPHA = texel.a * COLOR.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	vec3 up_in_view = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	NORMAL = normalize(mix(NORMAL, up_in_view, normal_up_tilt));
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * emission_energy + vec3(flash * 1.5);
	ALBEDO = mix(ALBEDO, vec3(1.0), flash);
}
