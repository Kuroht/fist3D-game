# Plays a conversation from the content (talk in reference/data.js) one
# line at a time: the speaker's face, name, and the words typed out.
# Accept (Enter, Space, gamepad A) or a click shows the whole line, then
# moves to the next.
class_name DialogueBox
extends PanelContainer

signal _advanced

## A typing blip every this many letters.
const LETTERS_PER_BLIP := 3

var _portrait := BattleIcons.make_rect(BattleIcons.named("type_unknown"), 4)
var _name_label := BattleIcons.make_title("", 26)
var _text_label := BattleIcons.make_label("", 19)
var _typing: Tween


func _ready() -> void:
	# The double frame of pop-ups (the theme's CardPanel).
	theme_type_variation = &"CardPanel"
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	_portrait.custom_minimum_size = Vector2(64, 96)
	row.add_child(_portrait)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.modulate = Color(1.0, 0.56, 0.48)  # speaker in rose
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	words.add_child(_name_label)
	words.add_child(_text_label)
	row.add_child(words)
	add_child(row)
	custom_minimum_size = Vector2(900, 130)
	hide()


## Shows every line of the conversation and returns when the last is read.
func play(conversation: Conversation) -> void:
	show()
	for line: TalkLine in conversation.lines:
		_show_line(line)
		await _advanced
	hide()


func _show_line(line: TalkLine) -> void:
	_portrait.texture = UnitArt.speaker_portrait(line.speaker)
	_name_label.text = speaker_name(line.speaker)
	_text_label.text = line.text
	_text_label.visible_characters = 0
	_typing = create_tween()
	_typing.tween_method(_type_up_to, 0, line.text.length(), line.text.length() / Settings.text_speed)


# Shows the first `count` letters, with a soft blip now and then.
func _type_up_to(count: int) -> void:
	if count > _text_label.visible_characters and count % LETTERS_PER_BLIP == 0:
		Audio.play_sound("talk")
	_text_label.visible_characters = count


## The name to show for a speaker id: a hero's name, or a monster's.
static func speaker_name(speaker_id: String) -> String:
	var data := Content.data()
	if data.heroes.has(speaker_id):
		return data.heroes[speaker_id].display_name
	if data.foes.has(speaker_id):
		return data.foes[speaker_id].display_name
	return speaker_id.capitalize()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var click := event as InputEventMouseButton
	var clicked := click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT
	if not (event.is_action_pressed("ui_accept") or clicked):
		return
	get_viewport().set_input_as_handled()
	if _typing != null and _typing.is_running():
		# First press finishes the line; the next one moves on.
		_typing.kill()
		_text_label.visible_ratio = 1.0
	else:
		_advanced.emit()
