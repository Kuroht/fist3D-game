"""Models the parts we add to KayKit characters: beast-folk ears and tails,
elf ears, Tobin's lantern, Maren's throwing spear. Writes
game/art/models/custom/character_parts.glb, one object per part, each with
its base at the origin. CharacterExtras fixes them to the head and hip
bones, so they move with every animation.

Names matter: "BeastEar" and "BeastTail" parts are white so a look's
tint gives their colour; "InnerEar", "TailTip", "ElfEar" and the lantern keep their own.
Run: node tools/blender.js character_parts.py"""
import os
import sys

import bpy

sys.path.append(os.path.dirname(__file__))
import common  # noqa: E402
import shapes  # noqa: E402

FUR = (1.0, 1.0, 1.0)
INNER_EAR = (0.96, 0.66, 0.68)
TIP = (0.98, 0.97, 0.94)
SKIN = (0.98, 0.78, 0.62)
IRON = (0.22, 0.19, 0.18)
WOOD = (0.45, 0.28, 0.16)
STEEL = (0.78, 0.8, 0.84)
FLAME = (1.0, 0.82, 0.38)

# A tail goes back (+Y) and up (+Z).


def main(project_dir, log, rest):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    _ear("Wolf", radius=0.13, length=0.30)
    _ear("Fox", radius=0.12, length=0.38)
    _ear("Cat", radius=0.13, length=0.22)
    _elf_ear()
    # Bushy tails: thick in the middle, tapering to the tip.
    _tail("BeastTail_Wolf", [(0, 0, 0), (0, 0.18, 0.06), (0, 0.34, 0.22), (0, 0.40, 0.42), (0, 0.36, 0.58)],
          [0.35, 0.9, 1.0, 0.8, 0.25], 0.12, FUR)
    _tail("BeastTail_Fox", [(0, 0, 0), (0, 0.18, 0.05), (0, 0.36, 0.2), (0, 0.44, 0.4), (0, 0.42, 0.56)],
          [0.35, 0.95, 1.15, 1.0, 0.7], 0.13, FUR)
    _tail("TailTip_Fox", [(0, 0.42, 0.56), (0, 0.39, 0.66), (0, 0.34, 0.72)], [0.7, 0.55, 0.1], 0.13, TIP)
    # A thin cat tail with a curl at the end.
    _tail("BeastTail_Cat", [(0, 0, 0), (0, 0.2, 0.02), (0, 0.34, 0.2), (0, 0.32, 0.42), (0, 0.2, 0.52), (0, 0.12, 0.46)],
          [1.0, 1.0, 0.95, 0.9, 0.8, 0.5], 0.04, FUR)
    _lantern()
    _spear()
    out_dir = os.path.join(project_dir, "game", "art", "models", "custom")
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, "character_parts.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True)
    log("wrote", path, [obj.name for obj in bpy.data.objects])


def _lantern():
    """A small hanging lantern: a glowing glass body between an iron cap and
    base, with a ring on top. Its origin is the ring, so it hangs down."""
    bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.1, depth=0.2, location=(0, 0, -0.2))
    glow = bpy.context.active_object
    glow.name = "LanternGlow"
    glow.data.materials.append(shapes.material("LanternGlow", FLAME))
    shapes.apply(glow)  # its origin goes to the ring too
    bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=0.14, radius2=0.03, depth=0.09, location=(0, 0, -0.06))
    cap = bpy.context.active_object
    bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.13, depth=0.04, location=(0, 0, -0.32))
    base = bpy.context.active_object
    bpy.ops.mesh.primitive_torus_add(major_radius=0.035, minor_radius=0.012, location=(0, 0, 0.0), rotation=(1.5708, 0, 0))
    ring = bpy.context.active_object
    for part in (cap, base, ring):
        shapes.apply(part)
    frame = shapes.join([cap, base, ring], "LanternFrame", IRON)
    bpy.ops.object.shade_flat()
    return frame


def _spear():
    """A throwing spear lying along the front axis (-Y, Godot's +Z), tip
    first: a wooden shaft and a steel head. Its origin is its middle."""
    bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=0.035, depth=1.5, rotation=(1.5708, 0, 0))
    shaft = bpy.context.active_object
    shapes.apply(shaft)
    shapes.join([shaft], "SpearShaft", WOOD)
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.08, radius2=0.0, depth=0.32, location=(0, -0.9, 0), rotation=(1.5708, 0, 0))
    head = bpy.context.active_object
    shapes.apply(head)
    shapes.join([head], "SpearHead", STEEL)
    bpy.ops.object.shade_flat()


def _ear(kind, radius, length):
    """An animal ear: a flattened cone, with a pink inside facing forward."""
    outer = _cone("BeastEar_" + kind, radius, length, flatten=0.5, colour=FUR)
    inner = _cone("InnerEar_" + kind, radius * 0.62, length * 0.72, flatten=0.3, colour=INNER_EAR)
    inner.location = (0.0, -radius * 0.22, length * 0.04)
    shapes.apply(inner)
    return outer


def _elf_ear():
    """A long pointed ear, skin coloured; CharacterExtras turns it to point outwards."""
    _cone("ElfEar", 0.075, 0.34, flatten=0.35, colour=SKIN)


def _cone(name, radius, length, flatten, colour):
    obj = shapes.spike((0, 0, 0), (0, 0, length), radius, flatten=flatten, vertices=10)
    obj.name = name
    bpy.ops.object.shade_smooth()
    obj.data.materials.append(shapes.material(name.split("_")[0], colour))
    return obj


def _tail(name, points, radii, thickness, colour):
    obj = shapes.tube(name, points, radii, thickness)
    obj.name = name
    bpy.ops.object.shade_smooth()
    obj.data.materials.append(shapes.material(name.split("_")[0], colour))
    return obj


common.run(main)
