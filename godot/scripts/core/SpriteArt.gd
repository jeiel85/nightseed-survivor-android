class_name SpriteArt
extends RefCounted

## Sizing rule for battlefield sprites. Callers say how wide a sprite should look,
## not a stretch factor. The art is painted at two to four times its on-screen
## size and drawn with mipmaps, so it stays sharp under the camera zoom.

## Uniform scale that makes `tex` appear `display_px` wide.
static func scale_for(tex: Texture2D, display_px: float) -> float:
	if tex == null or tex.get_width() <= 0:
		return 1.0
	return display_px / float(tex.get_width())
