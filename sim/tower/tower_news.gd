# Something worth telling the player after a day passes.
class_name TowerNews
extends RefCounted

const EVOLVE := "evolve"  # species: a resident evolved
const LEVEL := "level"  # value: the party's new level
const GEAR := "gear"  # value: the party's new gear level
const CHEAT := "cheat"  # cheat_name: Tobin learned a cheat

var kind: String = ""
var species: String = ""
var value: int = 0
var cheat_name: String = ""


func _init(news_kind: String = "", species_id: String = "", new_value: int = 0) -> void:
	kind = news_kind
	species = species_id
	value = new_value
