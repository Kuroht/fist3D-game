"""Models the extra parts that make our races: beast-folk ears and tails, elf
ears. Writes game/art/models/custom/beast_parts.glb, one object per part,
each with its base at the origin. ToonCharacter fixes them to the head and
hip bones (CharacterLooks "extras"), so they move with every animation.

Names matter: "BeastEar"/"BeastTail" parts are white so a look's tint gives
the fur colour; "InnerEar", "TailTip" and "ElfEar" keep their own colours.
Run: node tools/blender.js beast_parts.py"""
import os
import sys

import bpy

sys.path.append(os.path.dirname(__file__))
import common  # noqa: E402

FUR = (1.0, 1.0, 1.0)
INNER_EAR = (0.96, 0.66, 0.68)
TIP = (0.98, 0.97, 0.94)
SKIN = (0.98, 0.78, 0.62)

# Blender is Z up and -Y is the front: a tail goes back (+Y) and up (+Z).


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
    out_dir = os.path.join(project_dir, "game", "art", "models", "custom")
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, "beast_parts.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True)
    log("wrote", path, [obj.name for obj in bpy.data.objects])


def _material(name, colour):
    material = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    material.use_nodes = True
    material.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*colour, 1.0)
    return material


def _ear(kind, radius, length):
    """An animal ear: a flattened cone, with a pink inside facing forward."""
    outer = _cone("BeastEar_" + kind, radius, length, flatten=0.5, colour=FUR)
    inner = _cone("InnerEar_" + kind, radius * 0.62, length * 0.72, flatten=0.3, colour=INNER_EAR)
    inner.location = (0.0, -radius * 0.22, length * 0.04)
    _apply(inner)
    return outer


def _elf_ear():
    """A long pointed ear, skin coloured; ToonCharacter turns it to point outwards."""
    _cone("ElfEar", 0.075, 0.34, flatten=0.35, colour=SKIN)


def _cone(name, radius, length, flatten, colour):
    bpy.ops.mesh.primitive_cone_add(vertices=10, radius1=radius, radius2=0.0, depth=length, location=(0, 0, length / 2.0))
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = (1.0, flatten, 1.0)
    _apply(obj)
    obj.location = (0, 0, 0)
    bpy.ops.object.shade_smooth()
    obj.data.materials.append(_material(name.split("_")[0], colour))
    return obj


def _tail(name, points, radii, thickness, colour):
    """A tail along a curve, thickness set per point, turned into a mesh."""
    curve = bpy.data.curves.new(name, "CURVE")
    curve.dimensions = "3D"
    curve.bevel_depth = thickness
    curve.bevel_resolution = 3
    curve.resolution_u = 8
    curve.use_fill_caps = True
    spline = curve.splines.new("NURBS")
    spline.points.add(len(points) - 1)
    for point, position, radius in zip(spline.points, points, radii):
        point.co = (*position, 1.0)
        point.radius = radius
    spline.use_endpoint_u = True
    spline.order_u = 3
    obj = bpy.data.objects.new(name, curve)
    bpy.context.scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    for other in bpy.context.selected_objects:
        other.select_set(False)
    obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.active_object
    bpy.ops.object.shade_smooth()
    obj.data.materials.append(_material(name.split("_")[0], colour))
    return obj


def _apply(obj):
    for other in bpy.context.selected_objects:
        other.select_set(False)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)


common.run(main)
