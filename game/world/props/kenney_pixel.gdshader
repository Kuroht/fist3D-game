// Makes Kenney's smooth low-poly models (CC0) sit in our pixel-art rooms:
// keeps each model's own colours (its colormap), warms them with a tint,
// and overlays a 16-pixels-per-unit grain in world space, like the room
// materials' world-triplanar textures. Used by KenneyProp.
shader_type spatial;
render_mode cull_back;

uniform sampler2D colormap : source_color, filter_nearest;
uniform sampler2D grain : filter_nearest, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
// How much the grain brightens and darkens (0 = flat colours).
uniform float grain_strength = 0.45;
uniform float roughness = 0.9;
// Kenney's colours are bright toy colours: pull them halfway to grey and
// down a little, so the room's lights and the tint give the colour.
uniform float desaturate = 0.55;
uniform float brightness = 0.8;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// One grain texture tile per world unit, picked by the face's direction.
float grain_at(vec3 position, vec3 normal) {
	vec3 weights = abs(normal);
	if (weights.x > weights.y && weights.x > weights.z) {
		return texture(grain, position.zy).r;
	}
	if (weights.y > weights.z) {
		return texture(grain, position.xz).r;
	}
	return texture(grain, position.xy).r;
}

void fragment() {
	vec3 color = texture(colormap, UV).rgb;
	float luminance = dot(color, vec3(0.299, 0.587, 0.114));
	vec3 base = mix(color, vec3(luminance), desaturate) * brightness * tint.rgb;
	float shade = 1.0 + (grain_at(world_position, world_normal) - 0.5) * 2.0 * grain_strength;
	ALBEDO = base * shade;
	ROUGHNESS = roughness;
}
