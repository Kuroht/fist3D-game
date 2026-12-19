"""Finishes a rendered frame as pixel art: every pixel fully solid or fully
clear, colours snapped to a few shades per channel, and a dark 1-pixel
outline around the figure. Frames are numpy arrays (height, width, 4), 0..1."""
import numpy

## Shades per colour channel (fewer = chunkier pixel-art colour).
SHADES = 20
## A pixel counts as solid at this much coverage.
SOLID = 0.5
## Outline colour: the neighbouring colour times this, nudged toward purple.
OUTLINE_DARKEN = 0.28
OUTLINE_TINT = numpy.array([0.05, 0.02, 0.07])


def finish(frame):
    result = frame.copy()
    solid = result[:, :, 3] >= SOLID
    result[:, :, 3] = numpy.where(solid, 1.0, 0.0)
    result[:, :, :3] = numpy.round(numpy.clip(result[:, :, :3], 0.0, 1.0) * (SHADES - 1)) / (SHADES - 1)
    result[~solid, :3] = 0.0
    _outline(result, solid)
    return result


def _outline(frame, solid):
    """Clear pixels touching a solid one (left, right, up, down) become a
    dark copy of that neighbour."""
    height, width = solid.shape
    border = numpy.zeros_like(solid)
    colour = numpy.zeros((height, width, 3))
    for shift_y, shift_x in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        neighbour_solid = _shifted(solid, shift_y, shift_x, False)
        neighbour_colour = _shifted(frame[:, :, :3], shift_y, shift_x, 0.0)
        new = neighbour_solid & ~solid & ~border
        colour[new] = neighbour_colour[new]
        border |= new
    frame[border, :3] = colour[border] * OUTLINE_DARKEN + OUTLINE_TINT
    frame[border, 3] = 1.0


def _shifted(array, shift_y, shift_x, fill):
    """The array moved by (shift_y, shift_x), with `fill` where nothing moved in."""
    result = numpy.full_like(array, fill)
    height, width = array.shape[:2]
    source_y = slice(max(0, -shift_y), height - max(0, shift_y))
    source_x = slice(max(0, -shift_x), width - max(0, shift_x))
    target_y = slice(max(0, shift_y), height - max(0, -shift_y))
    target_x = slice(max(0, shift_x), width - max(0, -shift_x))
    result[target_y, target_x] = array[source_y, source_x]
    return result
