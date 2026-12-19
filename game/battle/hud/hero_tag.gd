# A hero's name over their head in battle, so you can tell who is who on
# the stage. It turns rose while that hero is choosing an action (the same
# colour as their row in the party panel).
class_name HeroTag
extends Label

## World units above the top of the sprite (the party panel covers the feet
## of the heroes nearest the camera, so names go overhead).
const HEAD_ROOM := 0.15
const ACTIVE_COLOR := Color(1.0, 0.56, 0.48)

var unit_index: int = -1

var _view: BattleUnitView
var _camera: Camera3D


func setup(view: BattleUnitView, camera: Camera3D) -> void:
	_view = view
	_camera = camera
	unit_index = view.unit.index
	text = view.unit.display_name
	add_theme_font_size_override("font_size", BattleIcons.readable_size(16))
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_active(active: bool) -> void:
	modulate = ACTIVE_COLOR if active else Color.WHITE


func _process(_delta: float) -> void:
	if _view == null:
		return
	# Centre the name over the hero's head, wherever the camera is.
	var head := _view.global_position + Vector3.UP * (UnitArt.height(_view.unit) + HEAD_ROOM)
	position = _camera.unproject_position(head) - Vector2(size.x / 2.0, size.y)
	visible = _view.visible
