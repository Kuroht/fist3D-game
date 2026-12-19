# Spell effects made from Godot's own particles (no art needed): a fireball or
# ice arrow that flies to its target (`fly`), and a short glowing burst where a
# spell lands (`burst`), coloured by its kind: fire, frost, light, or a heal.
# Each lights up its spot for a moment and frees itself.
class_name SpellEffect
extends Node3D

## Each kind: colours (start, end), how many sparks, how fast and which way
## they fly, how they fall (positive gravity rises), their size and life, the
## flash of light, and where they start (height on the body, 0 = feet, 1 = head).
## "down" sends them downward; "shards" draws thin shards instead of dots;
## "projectile" is what flies to a single target ("ball" or "arrow").
const KINDS: Dictionary[String, Dictionary] = {
	# Embers that burst out and float up.
	"fire": {
		"colours": [Color(1.0, 0.62, 0.12), Color(0.85, 0.12, 0.02)], "amount": 55,
		"speed": Vector2(1.2, 2.6), "spread": 180.0, "gravity": 2.5,
		"size": 0.26, "life": 0.7, "light": Color(1.0, 0.5, 0.15), "at": 0.45, "projectile": "ball",
	},
	# Ice shards that burst out and drop.
	"frost": {
		"colours": [Color(0.75, 0.92, 1.0), Color(0.2, 0.45, 1.0)], "amount": 36,
		"speed": Vector2(1.6, 3.0), "spread": 180.0, "gravity": -6.0,
		"size": 0.16, "life": 0.65, "light": Color(0.45, 0.7, 1.0), "at": 0.5, "shards": true, "projectile": "arrow",
	},
	# Golden motes that rain down from just above the head.
	"light": {
		"colours": [Color(1.0, 0.95, 0.55), Color(1.0, 0.7, 0.15)], "amount": 40,
		"speed": Vector2(1.0, 2.0), "spread": 20.0, "gravity": -3.0, "down": true,
		"size": 0.18, "life": 0.8, "light": Color(1.0, 0.9, 0.55), "at": 1.1,
	},
	# Soft green sparkles that rise around the one being healed.
	"heal": {
		"colours": [Color(0.6, 1.0, 0.65), Color(0.15, 0.8, 0.4)], "amount": 45,
		"speed": Vector2(0.4, 1.0), "spread": 30.0, "gravity": 2.0,
		"size": 0.18, "life": 0.9, "light": Color(0.4, 1.0, 0.6), "at": 0.3,
	},
}
const LIGHT_ENERGY := 2.0
## How fast projectiles fly (units a second) and how high they arc.
const FLIGHT_SPEED := 9.0
const FLIGHT_ARC := 0.6
## Spells on every enemy rain down from this far above each one's head.
const RAIN_HEIGHT := 1.2


## True when there is an effect for this kind (a spell's damage type or "heal").
static func has_kind(kind: String) -> bool:
	return KINDS.has(kind)


## True when this kind sends something flying to a single target.
static func has_projectile(kind: String) -> bool:
	return KINDS.has(kind) and KINDS[kind].has("projectile")


## Adds a burst to `parent` on a unit `height` tall standing at `feet` (global).
## `raining`: it falls from above instead (spells on every enemy).
static func burst(parent: Node3D, kind: String, feet: Vector3, height: float, raining: bool = false) -> void:
	var settings := KINDS[kind].duplicate()
	if raining:
		settings["down"] = true
		settings["spread"] = 15.0
		settings["gravity"] = -6.0
		settings["at"] = 1.0 + RAIN_HEIGHT / height
	var effect := SpellEffect.new()
	parent.add_child(effect)
	effect.global_position = feet + Vector3.UP * height * float(settings["at"])
	effect.add_child(_sparks(settings, height))
	effect.add_child(_flash(settings["light"]))
	# Free it once the last spark is gone.
	effect.get_tree().create_timer(float(settings["life"]) * 2.0).timeout.connect(effect.queue_free)


## Sends a fireball or ice arrow from `from` to `to` (global), on a low arc,
## trailing sparks; returns when it arrives.
static func fly(parent: Node3D, kind: String, from: Vector3, to: Vector3) -> void:
	var settings := KINDS[kind]
	var projectile := SpellEffect.new()
	parent.add_child(projectile)
	projectile.global_position = from
	var core := _projectile_core(settings)
	projectile.add_child(core)
	var trail := _trail(settings)
	projectile.add_child(trail)
	var light := OmniLight3D.new()
	light.light_color = settings["light"]
	light.light_energy = LIGHT_ENERGY
	light.omni_range = 2.5
	projectile.add_child(light)
	var time := maxf(from.distance_to(to) / FLIGHT_SPEED, 0.2)
	var tween := projectile.create_tween()
	tween.tween_method(func(progress: float) -> void:
		var point := from.lerp(to, progress) + Vector3.UP * FLIGHT_ARC * sin(progress * PI)
		if point.distance_to(projectile.global_position) > 0.001:
			projectile.look_at(point, Vector3.UP, true)  # the arrow points where it flies
		projectile.global_position = point, 0.0, 1.0, time)
	await tween.finished
	# The core vanishes on impact; the trail's last sparks fade before it goes.
	core.visible = false
	light.visible = false
	trail.emitting = false
	projectile.get_tree().create_timer(trail.lifetime).timeout.connect(projectile.queue_free)


# A glowing ball of fire, or a pointed shard of ice (its tip toward +Z).
static func _projectile_core(settings: Dictionary) -> MeshInstance3D:
	var colours: Array = settings["colours"]
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = colours[0]
	var core := MeshInstance3D.new()
	if settings["projectile"] == "ball":
		var ball := SphereMesh.new()
		ball.radius = 0.3
		ball.height = 0.6
		core.mesh = ball
	else:
		var arrow := CylinderMesh.new()
		arrow.top_radius = 0.0
		arrow.bottom_radius = 0.07
		arrow.height = 0.7
		core.mesh = arrow
		core.rotation_degrees.x = 90.0  # lie along the flight, tip first
	core.material_override = material
	core.layers = 2
	return core


# Sparks left behind in the air as the projectile flies.
static func _trail(settings: Dictionary) -> CPUParticles3D:
	var trail := _sparks(settings, 0.6)
	trail.one_shot = false
	trail.explosiveness = 0.0
	trail.amount = 40
	trail.lifetime = 0.35
	trail.initial_velocity_min = 0.1
	trail.initial_velocity_max = 0.5
	trail.local_coords = false  # sparks stay where they were dropped
	return trail


static func _sparks(settings: Dictionary, height: float) -> CPUParticles3D:
	var sparks := CPUParticles3D.new()
	sparks.one_shot = true
	sparks.explosiveness = 0.85
	sparks.amount = int(settings["amount"])
	sparks.lifetime = float(settings["life"])
	sparks.direction = Vector3.DOWN if settings.get("down", false) else Vector3.UP
	sparks.spread = float(settings["spread"])
	var speed: Vector2 = settings["speed"]
	sparks.initial_velocity_min = speed.x
	sparks.initial_velocity_max = speed.y
	sparks.gravity = Vector3.UP * float(settings["gravity"])
	# Sparks start spread over the body, not from one point.
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = height * 0.25
	sparks.scale_amount_curve = _shrinking()
	var colours: Array = settings["colours"]
	var ramp := Gradient.new()
	ramp.set_color(0, colours[0])
	ramp.set_color(1, Color(colours[1], 0.0))
	sparks.color_ramp = ramp
	sparks.mesh = _spark_mesh(float(settings["size"]), settings.get("shards", false))
	sparks.layers = 2  # with the characters, so floor decals skip it
	sparks.emitting = true
	return sparks


# A glowing billboard dot, or a thin shard for ice.
static func _spark_mesh(size: float, shard: bool) -> Mesh:
	var quad := QuadMesh.new()
	quad.size = Vector2(size * 0.45, size * 1.6) if shard else Vector2(size, size)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true  # the colours above are sRGB; read as linear they wash out
	material.albedo_texture = _soft_dot()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quad.material = material
	return quad


static func _shrinking() -> Curve:
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.2))
	return curve


# A round dot that fades at the edge, so sparks look like glows, not squares.
static func _soft_dot() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	texture.width = 32
	texture.height = 32
	return texture


# A quick light that flares and fades, lighting the unit and the floor.
static func _flash(colour: Color) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = colour
	light.light_energy = LIGHT_ENERGY
	light.omni_range = 3.5
	light.ready.connect(func() -> void:
		light.create_tween().tween_property(light, "light_energy", 0.0, 0.5).set_ease(Tween.EASE_IN))
	return light
