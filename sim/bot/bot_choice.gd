# One decision by the bot: which skill, on whom, with how many flames.
class_name BotChoice
extends RefCounted

var skill_id: String = ""
var target_index: int = 0
var flames: int = 0


func _init(chosen_skill: String = "", chosen_target: int = 0, chosen_flames: int = 0) -> void:
	skill_id = chosen_skill
	target_index = chosen_target
	flames = chosen_flames
