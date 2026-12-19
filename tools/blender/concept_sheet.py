"""Renders the same small party (KayKit models, with weapons, in battle poses)
in several art styles, so the user can pick one before every sprite is made.
Writes screenshots/concept/<style>.png. Run: node tools/blender.js concept_sheet.py"""
import math
import os
import sys

import bpy
import numpy

sys.path.append(os.path.dirname(__file__))
import common  # noqa: E402
import pixel_post  # noqa: E402
import toon  # noqa: E402

## [model, weapon in right hand, item in left hand, animation, how far into it (0..1), colours].
PARTY = [
    ["Rogue.glb", "sword_1handed.gltf", None, "Melee_1H_Attack_Slice_Diagonal", 0.35, {}],
    ["Knight.glb", "sword_1handed.gltf", "shield_round_color.gltf", "Melee_Blocking", 0.5, {}],
    ["Mage.glb", "staff.gltf", None, "Throw", 0.45, {}],
]
## Each style: pixels tall per character, light bands, shades, smooth (no pixel finish), drawn outline.
STYLES = {
    "a_pixel_chibi": {"height_px": 72, "bands": [(0.0, 0.7), (0.25, 0.92), (0.6, 1.12)], "shades": 20, "smooth": False},
    "b_retro_pixel": {"height_px": 44, "bands": [(0.0, 0.72), (0.4, 1.08)], "shades": 10, "smooth": False},
    "c_hd_toon": {"height_px": 360, "bands": [(0.0, 0.68), (0.35, 1.08)], "shades": 0, "smooth": True},
    "d_soft_pixel": {"height_px": 100, "bands": [(0.0, 0.66), (0.2, 0.82), (0.45, 0.96), (0.7, 1.12)], "shades": 32, "smooth": False},
}
SPACING = 1.5
## The party is seen a little from the side, like battle sprites.
TURN_DEGREES = 40.0
PITCH_DEGREES = 12.0


def main(project_dir, log, rest):
    base = os.path.join(project_dir, "game", "art", "models", "kaykit")
    out_dir = os.path.join(project_dir, "screenshots", "concept")
    os.makedirs(out_dir, exist_ok=True)
    for name, style in STYLES.items():
        _render_style(base, out_dir, name, style, log)


def _render_style(base, out_dir, name, style, log):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    toon.BANDS = style["bands"]
    meshes = []
    for index, (model, right, left, animation, progress, colours) in enumerate(PARTY):
        rig, character = _add_character(base, model, right, left, animation, progress)
        rig.location.x = (index - (len(PARTY) - 1) / 2.0) * SPACING
        rig.rotation_euler.z = math.radians(TURN_DEGREES)
        toon.apply(character, colours, log)
        meshes += character
    bpy.context.view_layer.update()
    image = _render(meshes, style)
    _save(image, os.path.join(out_dir, name + ".png"))
    log("saved", name, image.shape)


def _add_character(base, model, right, left, animation, progress):
    objects = _import(os.path.join(base, "characters", model))
    rig = next(obj for obj in objects if obj.type == "ARMATURE")
    for obj in objects:
        if obj.type == "MESH" and obj.name.startswith("Icosphere"):
            bpy.data.objects.remove(obj)  # a helper shape that ships with the model
    rig.rotation_mode = "XYZ"
    meshes = [obj for obj in rig.children_recursive if obj.type == "MESH"]
    for item, slot in ((right, "handslot.r"), (left, "handslot.l")):
        if item:
            meshes += _hold(base, rig, item, slot)
    _pose(base, rig, animation, progress)
    return rig, meshes


def _import(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    return [obj for obj in bpy.data.objects if obj not in before]


def _hold(base, rig, item, slot):
    """Puts an item model in a hand: parented to the hand's slot bone, at its head."""
    objects = _import(os.path.join(base, "items", item))
    meshes = [obj for obj in objects if obj.type == "MESH"]
    for obj in objects:
        if obj.parent is None:
            obj.parent = rig
            obj.parent_type = "BONE"
            obj.parent_bone = slot
            obj.matrix_parent_inverse.identity()
            obj.location = (0.0, -rig.data.bones[slot].length, 0.0)
            obj.rotation_mode = "XYZ"
            obj.rotation_euler = (0.0, 0.0, 0.0)
    return meshes


def _pose(base, rig, animation, progress):
    """Poses the rig partway through a KayKit animation (loaded once per scene)."""
    if animation not in bpy.data.actions:
        for file_name in ("Rig_Medium_General.glb", "Rig_Medium_CombatMelee.glb", "Rig_Medium_MovementBasic.glb"):
            for obj in _import(os.path.join(base, "animations", file_name)):
                bpy.data.objects.remove(obj)  # keep the animations, not their rigs
    action = bpy.data.actions[animation]
    if rig.animation_data is None:
        rig.animation_data_create()
    rig.animation_data.action = action
    if hasattr(rig.animation_data, "action_slot") and len(action.slots) > 0:
        rig.animation_data.action_slot = action.slots[0]
    start, end = action.frame_range
    frame = start + (end - start) * progress
    bpy.context.scene.frame_set(int(frame), subframe=frame - int(frame))


def _render(meshes, style):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.eevee.taa_render_samples = 16 if style["smooth"] else 1
    scene.render.film_transparent = True
    scene.render.filter_size = 1.5 if style["smooth"] else 0.0
    scene.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("Dark")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.0
    scene.world = world
    sun = bpy.data.objects.new("Key", bpy.data.lights.new("Key", "SUN"))
    sun.data.energy = 1.6
    sun.rotation_euler = (math.radians(50.0), 0.0, math.radians(-35.0))
    scene.collection.objects.link(sun)
    if style["smooth"]:
        scene.render.use_freestyle = True
        scene.render.line_thickness_mode = "ABSOLUTE"
        scene.render.line_thickness = 2.5
    low, high = _bounds(meshes)
    height = high.z - max(low.z, 0.0)
    metres_per_pixel = height / style["height_px"] * 1.0
    margin = 0.25 * height
    width_m = (high.x - low.x) + 2 * margin
    height_m = height + 2 * margin
    scene.render.resolution_x = int(width_m / metres_per_pixel)
    scene.render.resolution_y = int(height_m / metres_per_pixel)
    camera = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = max(width_m, height_m)
    pitch = math.radians(PITCH_DEGREES)
    centre_x = (high.x + low.x) / 2.0
    centre_z = height / 2.0
    camera.location = (centre_x, -20.0 * math.cos(pitch), centre_z + 20.0 * math.sin(pitch))
    camera.rotation_euler = (math.radians(90.0 - PITCH_DEGREES), 0.0, 0.0)
    scene.collection.objects.link(camera)
    scene.camera = camera
    path = os.path.join(bpy.app.tempdir, "concept.png")
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    image = bpy.data.images.load(path, check_existing=False)
    width, height_px = image.size
    pixels = numpy.array(image.pixels[:]).reshape(height_px, width, 4)[::-1]
    bpy.data.images.remove(image)
    if style["smooth"]:
        return pixels
    pixel_post.SHADES = style["shades"]
    return pixel_post.finish(pixels)


def _bounds(meshes):
    from mathutils import Vector
    depsgraph = bpy.context.evaluated_depsgraph_get()
    low = Vector((1e9, 1e9, 1e9))
    high = Vector((-1e9, -1e9, -1e9))
    for mesh in meshes:
        evaluated = mesh.evaluated_get(depsgraph)
        for corner in evaluated.bound_box:
            point = evaluated.matrix_world @ Vector(corner)
            low = Vector(map(min, low, point))
            high = Vector(map(max, high, point))
    return low, high


def _save(pixels, path):
    height, width = pixels.shape[:2]
    image = bpy.data.images.new("out", width=width, height=height, alpha=True)
    image.pixels[:] = pixels[::-1].reshape(-1)
    image.filepath_raw = path
    image.file_format = "PNG"
    image.save()


common.run(main)
