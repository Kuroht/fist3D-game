# The equipment half of the stats page: one button per slot (weapon,
# armour, charm). Pressing a slot lists the items that fit; picking one
# puts it on (taking it off whoever wore it). Emits `changed` after.
class_name EquipmentColumn
extends VBoxContainer

signal changed

const SLOT_NAMES: Dictionary[String, String] = {"weapon": "Weapon", "armor": "Armour", "charm": "Charm"}
const DIM_COLOR := Color(0.78, 0.72, 0.7)
const BONUS_COLOR := Color(0.6, 0.9, 0.6)

var _state: GameState
var _hero_id: String = ""


## Shows a hero's three slots.
func show_hero(state: GameState, hero_id: String) -> void:
	_state = state
	_hero_id = hero_id
	_clear()
	add_child(BattleIcons.make_title("Equipment", 26))
	for slot: String in EquipmentDef.SLOTS:
		var item := EquipmentList.item(Equipment.worn(state, hero_id, slot))
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.text = "%s:  %s" % [SLOT_NAMES[slot], item.display_name if item != null else "(empty)"]
		button.pressed.connect(_open_picker.bind(slot))
		add_child(button)
		var bonus_label := BattleIcons.make_label(item.bonus_text() if item != null else "", 15)
		bonus_label.add_theme_color_override("font_color", BONUS_COLOR)
		add_child(bonus_label)


## The first slot button, for keyboard and gamepad focus.
func first_button() -> Button:
	for child: Node in get_children():
		if child is Button and not child.is_queued_for_deletion():
			return child
	return null


# Lists what fits this slot, with each item's bonuses and who wears it now.
func _open_picker(slot: String) -> void:
	_clear()
	add_child(BattleIcons.make_title(SLOT_NAMES[slot], 26))
	var worn_now := Equipment.worn(_state, _hero_id, slot)
	for item_id: String in Equipment.choices(_state, _hero_id, slot):
		var item := EquipmentList.item(item_id)
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.text = item.display_name + ("  (worn)" if item_id == worn_now else "")
		button.tooltip_text = item.description
		button.pressed.connect(_pick.bind(item_id))
		add_child(button)
		var wearer := Equipment.wearer(_state, item_id)
		var note := item.bonus_text()
		if wearer != "" and wearer != _hero_id:
			note += "   worn by " + Content.data().hero(wearer).display_name
		var note_label := BattleIcons.make_label(note, 15)
		note_label.add_theme_color_override("font_color", BONUS_COLOR if wearer == "" or wearer == _hero_id else DIM_COLOR)
		add_child(note_label)
	if worn_now != "":
		var off_button := Button.new()
		off_button.text = "Take off"
		off_button.pressed.connect(_take_off.bind(slot))
		add_child(off_button)
	var back_button := Button.new()
	back_button.text = "Back"
	back_button.pressed.connect(show_hero.bind(_state, _hero_id))
	add_child(back_button)
	(first_button() as Button).grab_focus.call_deferred()


func _pick(item_id: String) -> void:
	Equipment.equip(_state, _hero_id, item_id)
	changed.emit()


func _take_off(slot: String) -> void:
	Equipment.take_off(_state, _hero_id, slot)
	changed.emit()


func _clear() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
