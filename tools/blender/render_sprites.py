"""Renders characters into pixel-art sprite sheets for the game:
game/art/sprites/<id>.png (one row per action and direction) and <id>.json
(where each row is, its frame count, speed and whether it loops).
Run with: npm run sprites [-- tobin maren]   (no names = every look)"""
import json
import math
import os
import sys

import bpy
import numpy

sys.path.append(os.path.dirname(__file__))
import assemble  # noqa: E402  (needs the path above)
import common  # noqa: E402
import pixel_post  # noqa: E402
import toon  # noqa: E402

## Frame size in pixels (square). Characters stand height_px tall inside it.
CELL = 96
## Clear rows under the feet, for the outline and shadow.
FEET_MARGIN = 4
## The camera looks down a little, like the game's camera.
PITCH_DEGREES = 12.0
## The rig's turn for each direction (the models face the camera at 0).
DIRECTIONS = {"down": 0.0, "up": 180.0, "side": 90.0}
## Walking needs every direction; battle actions are only seen from the side.
ALL_DIRECTION_ACTIONS = ("idle", "walk")
FRAMES_PER_SECOND = 10


def main(project_dir, log, wanted):
    with open(os.path.join(project_dir, "tools", "blender", "looks.json"), encoding="utf-8") as file:
        config = json.load(file)
    models_dir = os.path.join(project_dir, "game", "art", "models", "quaternius")
    out_dir = os.path.join(project_dir, "game", "art", "sprites")
    os.makedirs(out_dir, exist_ok=True)
    for look_id, look in config["looks"].items():
        if wanted and look_id not in wanted:
            continue
        kind = config.get(look.get("kind", ""))
        _render_look(look_id, look, kind, models_dir, out_dir, log)


def _render_look(look_id, look, kind, models_dir, out_dir, log):
    log("rendering", look_id)
    _empty_scene()
    rig, meshes = assemble.build(look, kind, models_dir, log)
    toon.apply(meshes, look.get("colours", {}), log)
    actions = kind["actions"] if kind else look["actions"]
    rig.rotation_mode = "XYZ"  # imported rigs turn by quaternion; we turn by angle
    _scale_bones(rig, kind["scale_bones"] if kind else {}, log)
    camera = _set_up_stage()
    _play(rig, actions["idle"][0], 0.0)
    _frame_camera(camera, meshes, look["height_px"], log)
    if "Head" in rig.pose.bones:
        head = rig.pose.bones["Head"]
        log("  head scale", tuple(head.scale), "matrix scale", tuple(head.matrix.to_scale()), "inherit", rig.data.bones["Head"].inherit_scale)
    rows = []
    for action, (animation, frame_count, loops) in actions.items():
        directions = DIRECTIONS if action in ALL_DIRECTION_ACTIONS else {"side": DIRECTIONS["side"]}
        for direction, turn in directions.items():
            rig.rotation_euler.z = math.radians(turn)
            frames = [_render_pose(rig, animation, index, frame_count, loops) for index in range(frame_count)]
            rows.append((action, direction, frames, loops))
    _save_sheet(look_id, rows, out_dir, log)


def _empty_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.eevee.taa_render_samples = 1  # one sample: crisp pixels, no smoothing
    scene.render.resolution_x = CELL
    scene.render.resolution_y = CELL
    scene.render.film_transparent = True
    scene.render.filter_size = 0.0
    scene.view_settings.view_transform = "Standard"  # true texture colours
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"


def _set_up_stage():
    scene = bpy.context.scene
    world = bpy.data.worlds.new("Dark")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.0
    scene.world = world
    # Key light from the upper front left, like a lantern held high.
    sun_data = bpy.data.lights.new("Key", "SUN")
    sun_data.energy = 1.6
    sun = bpy.data.objects.new("Key", sun_data)
    sun.rotation_euler = (math.radians(50.0), 0.0, math.radians(-35.0))
    scene.collection.objects.link(sun)
    camera_data = bpy.data.cameras.new("Camera")
    camera_data.type = "ORTHO"
    camera = bpy.data.objects.new("Camera", camera_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    return camera


def _scale_bones(rig, scales, log):
    """Bigger head and hands (the genre's proportions). Their scale keys are
    removed from every animation so the bigger size stays."""
    removed = 0
    for action in bpy.data.actions:
        for fcurves in _fcurve_lists(action):
            for fcurve in list(fcurves):
                for bone in scales:
                    if fcurve.data_path == f'pose.bones["{bone}"].scale':
                        fcurves.remove(fcurve)
                        removed += 1
    log(f"  {len(bpy.data.actions)} animations, {removed} scale curves removed")
    for bone, size in scales.items():
        if bone in rig.pose.bones:
            rig.pose.bones[bone].scale = (size, size, size)


def _fcurve_lists(action):
    """An action's F-curve collections (Blender 4.4+ keeps them in layers)."""
    lists = []
    for layer in getattr(action, "layers", []):
        for strip in layer.strips:
            for channelbag in getattr(strip, "channelbags", []):
                lists.append(channelbag.fcurves)
    if not lists and hasattr(action, "fcurves"):
        lists.append(action.fcurves)
    return lists


def _action_named(name):
    """Finds an animation by name; importers add prefixes or suffixes."""
    for action in bpy.data.actions:
        if action.name == name:
            return action
    for action in bpy.data.actions:
        if name in action.name:
            return action
    raise KeyError("No animation named " + name)


def _play(rig, animation, progress):
    """Poses the rig `progress` (0..1) of the way through the animation."""
    action = _action_named(animation)
    if rig.animation_data is None:
        rig.animation_data_create()
    rig.animation_data.action = action
    if progress == 0.0:
        bpy.context.scene["last_action"] = action.name
    if hasattr(rig.animation_data, "action_slot") and len(action.slots) > 0:
        rig.animation_data.action_slot = action.slots[0]
    start, end = action.frame_range
    frame = start + (end - start) * progress
    bpy.context.scene.frame_set(int(frame), subframe=frame - int(frame))


def _render_pose(rig, animation, index, frame_count, loops):
    # Loops spread frames over the whole cycle; one-shots end on the last pose.
    progress = index / frame_count if loops else index / max(frame_count - 1, 1)
    _play(rig, animation, progress)
    path = os.path.join(bpy.app.tempdir, "frame.png")
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    image = bpy.data.images.load(path, check_existing=False)
    pixels = numpy.array(image.pixels[:]).reshape(CELL, CELL, 4)[::-1]  # Blender stores rows bottom-up
    bpy.data.images.remove(image)
    return pixel_post.finish(pixels)


def _frame_camera(camera, meshes, height_px, log):
    """Fits the character's height into height_px, feet FEET_MARGIN above the bottom."""
    depsgraph = bpy.context.evaluated_depsgraph_get()
    top = 0.0
    for mesh in meshes:
        evaluated = mesh.evaluated_get(depsgraph)
        for corner in evaluated.bound_box:
            top = max(top, (evaluated.matrix_world @ _vector(corner)).z)
    metres_per_pixel = top / height_px
    camera.data.ortho_scale = metres_per_pixel * CELL
    pitch = math.radians(PITCH_DEGREES)
    centre = (CELL / 2.0 - FEET_MARGIN) * metres_per_pixel / math.cos(pitch)
    distance = 20.0
    camera.location = (0.0, -distance * math.cos(pitch), centre + distance * math.sin(pitch))
    camera.rotation_euler = (math.radians(90.0 - PITCH_DEGREES), 0.0, 0.0)
    log(f"  stands {top:.2f} m, {metres_per_pixel:.4f} m per pixel")


def _vector(corner):
    from mathutils import Vector
    return Vector(corner)


def _save_sheet(look_id, rows, out_dir, log):
    columns = max(len(row[2]) for row in rows)
    sheet = numpy.zeros((CELL * len(rows), CELL * columns, 4))
    info = {"cell": CELL, "columns": columns, "fps": FRAMES_PER_SECOND, "rows": {}}
    for row_index, (action, direction, frames, loops) in enumerate(rows):
        for column, frame in enumerate(frames):
            sheet[row_index * CELL:(row_index + 1) * CELL, column * CELL:(column + 1) * CELL] = frame
        info["rows"][f"{action}_{direction}"] = {"row": row_index, "frames": len(frames), "loop": loops}
    image = bpy.data.images.new(look_id, width=sheet.shape[1], height=sheet.shape[0], alpha=True)
    image.pixels[:] = sheet[::-1].reshape(-1)
    image.filepath_raw = os.path.join(out_dir, look_id + ".png")
    image.file_format = "PNG"
    image.save()
    with open(os.path.join(out_dir, look_id + ".json"), "w", encoding="utf-8") as file:
        json.dump(info, file, indent=2)
    log(f"  saved {look_id}.png: {len(rows)} rows x {columns} frames")


common.run(main)
