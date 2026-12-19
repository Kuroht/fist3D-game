"""Small modelling helpers for character parts: cones, spikes, curved tubes,
a material per part kind. Blender is Z up and -Y is the front."""
import bpy
from mathutils import Vector


def material(name, colour):
    found = bpy.data.materials.get(name)
    if found:
        return found
    made = bpy.data.materials.new(name)
    made.use_nodes = True
    made.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*colour, 1.0)
    return made


def spike(base, tip, radius, flatten=0.5, vertices=8):
    """A cone from `base` to `tip`, flattened front to back (hair locks, ears)."""
    direction = Vector(tip) - Vector(base)
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius, radius2=0.0,
                                    depth=direction.length, location=(0, 0, direction.length / 2.0))
    obj = bpy.context.active_object
    obj.scale = (1.0, flatten, 1.0)
    apply(obj)
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(direction)
    obj.location = base
    apply(obj)
    return obj


def tube(name, points, radii, thickness):
    """A round tube along a smooth curve, thickness set per point (tails, ponytails)."""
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
    select_only(obj)
    bpy.ops.object.convert(target="MESH")
    return bpy.context.active_object


def join(objects, name, colour):
    """Joins pieces into one smooth-shaded object with one material."""
    for obj in bpy.context.selected_objects:
        obj.select_set(False)
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    if len(objects) > 1:
        bpy.ops.object.join()
    obj = bpy.context.active_object
    obj.name = name
    bpy.ops.object.shade_smooth()
    obj.data.materials.clear()
    obj.data.materials.append(material(name.split("_")[0], colour))
    return obj


def apply(obj):
    select_only(obj)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)


def select_only(obj):
    for other in bpy.context.selected_objects:
        other.select_set(False)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
