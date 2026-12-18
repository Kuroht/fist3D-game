# The one pixel density shared by every sprite and texture in the game.
# Change it here and nowhere else.
class_name PixelArt
extends RefCounted

## Texture pixels per world unit, for sprites and environment textures alike.
const PIXELS_PER_UNIT := 16
## Size of one texture pixel in world units (Sprite3D.pixel_size).
const PIXEL_SIZE := 1.0 / PIXELS_PER_UNIT


## The triplanar scale a material needs so a texture of this many pixels
## comes out at PIXELS_PER_UNIT. A 64 px texture gives 0.25.
static func triplanar_scale(texture_pixels: int) -> float:
	return float(PIXELS_PER_UNIT) / texture_pixels
