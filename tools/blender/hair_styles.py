"""Anime hairstyles, modelled around a round skull of radius 1 at the origin
(Z up, -Y the front). Godot stretches each one over the model's real skull
(CharacterExtras), so one style fits any KayKit head. Hair is white: the
look's tint gives its colour."""
import math

import bmesh
import bpy
from mathutils import Vector

import shapes

WHITE = (1.0, 1.0, 1.0)


def make_all():
    spiky()
    ponytail()
    long_straight()


def spiky():
    """Short, spiky hair: locks pointing out and up all round, a few over the brow."""
    pieces = [_cap()]
    for azimuth in range(0, 360, 40):
        if 130 < azimuth < 230:
            continue  # the face
        for elevation in (20, 55):
            pieces.append(_lock(azimuth, elevation, length=0.75, radius=0.42, lift=0.35))
    pieces.append(_lock(0, 85, length=0.7, radius=0.4, lift=0.0))
    pieces += _bangs(count=5, spread=50, length=0.6, radius=0.36)
    shapes.join(pieces, "Hair_Spiky", WHITE)


def ponytail():
    """Choppy bangs, locks framing the face and a high ponytail at the back."""
    pieces = [_cap()]
    pieces += _bangs(count=7, spread=55, length=0.62, radius=0.32)
    for side in (-1, 1):
        pieces.append(shapes.spike((side * 0.82, -0.45, 0.25), (side * 0.9, -0.62, -0.75), 0.24, flatten=0.45))
    tail = shapes.tube("Ponytail",
                       [(0, 0.8, 0.65), (0, 1.25, 0.6), (0, 1.55, 0.1), (0, 1.5, -0.7), (0, 1.3, -1.4)],
                       [0.9, 1.0, 1.0, 0.75, 0.15], 0.38)
    pieces.append(tail)
    shapes.join(pieces, "Hair_Ponytail", WHITE)


def long_straight():
    """Long straight hair down the back, straight bangs and long side locks."""
    pieces = [_cap()]
    pieces += _bangs(count=8, spread=55, length=0.62, radius=0.28)
    for side in (-1, 1):
        pieces.append(shapes.spike((side * 0.85, -0.4, 0.3), (side * 0.85, -0.5, -1.9), 0.26, flatten=0.4))
    # The back: thick locks falling from the back of the head past the shoulders.
    for azimuth in (-75, -45, -15, 15, 45, 75):
        base = _direction(azimuth, 15) * 0.9
        tip = Vector((base.x * 1.15, base.y * 0.9 + 0.2, -2.1 + abs(azimuth) / 150.0))
        pieces.append(shapes.spike(base, tip, 0.5, flatten=0.55))
    shapes.join(pieces, "Hair_Long", WHITE)


def _cap():
    """The hair over the skull: a sphere a little bigger than it, open at the face and neck."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=16, radius=1.1)
    cap = bpy.context.active_object
    mesh = bmesh.new()
    mesh.from_mesh(cap.data)
    gone = [vertex for vertex in mesh.verts
            if vertex.co.z < -0.55 or (vertex.co.y < -0.25 and vertex.co.z < 0.45)]
    bmesh.ops.delete(mesh, geom=gone, context="VERTS")
    mesh.to_mesh(cap.data)
    mesh.free()
    return cap


def _direction(azimuth, elevation):
    """A direction out of the skull: azimuth 0 = straight back, 180 = the face."""
    a = math.radians(azimuth)
    e = math.radians(elevation)
    return Vector((math.sin(a) * math.cos(e), math.cos(a) * math.cos(e), math.sin(e)))


def _lock(azimuth, elevation, length, radius, lift):
    out = _direction(azimuth, elevation)
    base = out * 0.95
    tip = base + (out + Vector((0, 0, lift))).normalized() * length
    return shapes.spike(base, tip, radius, flatten=0.55)


def _bangs(count, spread, length, radius):
    """Locks from the hairline hanging over the forehead, down to the brows."""
    pieces = []
    for index in range(count):
        side = (index / (count - 1)) * 2.0 - 1.0
        base = _direction(180 + side * spread, 64) * 1.05
        tip = base + Vector((side * 0.12, -0.3, -length))
        pieces.append(shapes.spike(base, tip, radius, flatten=0.6))
    return pieces
