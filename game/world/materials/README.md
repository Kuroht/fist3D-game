# Materials

Environment materials use **world triplanar** mapping: the texture is laid
onto any shape by its world position, so walls, floors and props of any size
line up on one shared pixel grid.

To keep 16 pixels per world unit, `uv1_scale` must be `16 / texture size`
(see `PixelArt.triplanar_scale`):

| Texture size | uv1_scale |
|--------------|-----------|
| 16 px        | 1.0       |
| 32 px        | 0.5       |
| 64 px        | 0.25      |

`texture_filter = 4` is "nearest, with mipmaps, anisotropic": sharp pixels up
close, no shimmering on floors seen at a low angle.

Place 1 x 1 props (crates) at half-unit positions such as `x = 2.5` so their
faces line up with the grid.
