# Loads the small battle icons and makes pixel-sharp icon nodes from them.
class_name BattleIcons
extends RefCounted

const TITLE_FONT := preload("res://game/ui/fonts/title_font.tres")

const ICON_PATH := "res://game/art/ui/%s.png"
## UI icons are drawn this many times bigger than their pixel size.
const ICON_SCALE := 3


## Icon for a damage type ("fire"), or the "?" icon for an unknown weakness.
static func damage_type(type_name: String) -> Texture2D:
	var path := ICON_PATH % ("type_" + type_name)
	if not ResourceLoader.exists(path):
		path = ICON_PATH % "type_unknown"
	return load(path) as Texture2D


static func named(icon_name: String) -> Texture2D:
	return load(ICON_PATH % icon_name) as Texture2D


## A TextureRect showing the texture at a whole-number zoom.
static func make_rect(texture: Texture2D, zoom: int = ICON_SCALE) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = texture.get_size() * zoom
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## A label with a given font size (the theme sets colour and outline).
static func make_label(text: String, font_size: int = 18) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", readable_size(font_size))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## A label in the title font (Grenze Gotisch): screen titles, place names,
## the speaker in a conversation.
static func make_title(text: String, font_size: int = 30) -> Label:
	var label := make_label(text, font_size)
	label.add_theme_font_override("font", TITLE_FONT)
	return label


## Alegreya Sans is small for its size, so small text is drawn bigger than
## asked: +3 up to 16, +2 up to 19 (14 becomes 17, 18 becomes 20). Titles
## (20 and up) stay as they are. One place, so every HUD grows the same.
static func readable_size(font_size: int) -> int:
	if font_size <= 16:
		return font_size + 3
	if font_size < 20:
		return font_size + 2
	return font_size


## A thin bar for health or skill points.
static func make_bar(fill: Color, width: float, height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width, height)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = fill
	fill_style.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fill_style)
	return bar
