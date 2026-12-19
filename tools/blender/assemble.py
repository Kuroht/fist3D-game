"""Builds one character in the Blender scene from its look: the animation
file's armature (it holds every human animation) moves the body, outfit and
hair meshes, which share its skeleton. Monsters bring their own armature."""
import os

import bmesh
import bpy


def build(look, kind, models_dir, log):
    """Returns (rig, meshes) for the look, with its animations on the rig."""
    if kind is None:
        return _build_monster(look, models_dir, log)
    rig = _import(os.path.join(models_dir, kind["animations"]))
    # The animation file comes with a grey mannequin; only its skeleton is used.
    rig_object = _first(rig, "ARMATURE")
    for obj in rig:
        if obj.type == "MESH":
            bpy.data.objects.remove(obj)
    meshes = []
    for index, part in enumerate(look["parts"]):
        for obj in _import(os.path.join(models_dir, part)):
            if obj.type == "MESH" and obj.name not in look.get("hidden", []):
                _move_to_rig(obj, rig_object)
                if index == 0:
                    _keep_bare_parts(obj, kind["body_shows"])
                meshes.append(obj)
        _remove_extra_armatures(rig_object)
    log("built", len(meshes), "meshes on", rig_object.name)
    return rig_object, meshes


def _build_monster(look, models_dir, log):
    objects = _import(os.path.join(models_dir, look["parts"][0]))
    rig_object = _first(objects, "ARMATURE")
    meshes = [obj for obj in objects if obj.type == "MESH"]
    log("built monster with", len(meshes), "meshes")
    return rig_object, meshes


def _import(path):
    """Imports a glTF or FBX file and returns the objects it added."""
    before = set(bpy.data.objects)
    if path.lower().endswith(".fbx"):
        bpy.ops.import_scene.fbx(filepath=path)
    else:
        bpy.ops.import_scene.gltf(filepath=path)
    return [obj for obj in bpy.data.objects if obj not in before]


def _first(objects, object_type):
    return next(obj for obj in objects if obj.type == object_type)


def _move_to_rig(mesh, rig_object):
    """Parents the mesh to the shared rig, keeping where it is, and points its
    armature modifier there (the bone names match)."""
    world = mesh.matrix_world.copy()
    mesh.parent = rig_object
    mesh.matrix_world = world
    for modifier in mesh.modifiers:
        if modifier.type == "ARMATURE":
            modifier.object = rig_object


def _remove_extra_armatures(rig_object):
    for obj in list(bpy.data.objects):
        if obj.type == "ARMATURE" and obj != rig_object:
            bpy.data.objects.remove(obj)


def _keep_bare_parts(body, bone_prefixes):
    """Deletes the body's vertices moved mostly by bones an outfit covers, so
    the skin doesn't poke through the clothes."""
    kept_groups = {group.index for group in body.vertex_groups
                   if any(group.name.startswith(prefix) for prefix in bone_prefixes)}
    mesh = bmesh.new()
    mesh.from_mesh(body.data)
    deform = mesh.verts.layers.deform.active
    if deform is None:
        # Not moved by bones (e.g. eyes parented to the head): keep it all.
        mesh.free()
        return
    doomed = []
    for vertex in mesh.verts:
        weights = vertex[deform]
        if not weights:
            continue
        strongest = max(weights.items(), key=lambda item: item[1])[0]
        if strongest not in kept_groups:
            doomed.append(vertex)
    bmesh.ops.delete(mesh, geom=doomed, context="VERTS")
    mesh.to_mesh(body.data)
    mesh.free()
