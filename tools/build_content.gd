# Turns tools/generated/data.json (exported from reference/data.js) into
# typed Resource files under content/data/. Run it with: npm run content
# Why a script: numbers are copied by code, never by hand, so the Godot
# content can't drift away from the reference.
extends SceneTree

const JSON_PATH := "res://tools/generated/data.json"
const OUT_DIR := "res://content/data"

var _failed := false


func _initialize() -> void:
	var text := FileAccess.get_file_as_string(JSON_PATH)
	var source: Dictionary = JSON.parse_string(text) as Dictionary
	if source.is_empty():
		push_error("Could not read " + JSON_PATH)
		quit(1)
		return

	var data := GameData.new()
	for type_id: String in source["types"]:
		data.damage_types[type_id] = str(source["types"][type_id])
	for skill_id: String in source["skills"]:
		data.skills[skill_id] = _save(_build_skill(skill_id, source["skills"][skill_id]), "skills/%s.tres" % skill_id)
	for hero_id: String in source["heroes"]:
		data.heroes[hero_id] = _save(_build_hero(hero_id, source["heroes"][hero_id]), "heroes/%s.tres" % hero_id)
	for foe_id: String in source["foes"]:
		data.foes[foe_id] = _save(_build_foe(foe_id, source["foes"][foe_id]), "foes/%s.tres" % foe_id)
	var floor_list: Array = source["floors"]
	for index: int in floor_list.size():
		data.floors.append(_save(_build_floor(floor_list[index]), "floors/floor_%d.tres" % (index + 1)))
	data.expedition = _build_expedition(source["expedition"])
	for use_id: String in source["uses"]:
		data.uses[use_id] = _build_use(use_id, source["uses"][use_id])
	for species_id: String in source["species"]:
		data.species[species_id] = _save(_build_species(species_id, source["species"][species_id]), "species/%s.tres" % species_id)
	for rank: Dictionary in source["ranks"]:
		data.ranks.append(_build_rank(rank))
	for day_key: String in source["events"]:
		var day := int(day_key)
		data.events[day] = _save(_build_event(day, source["events"][day_key]), "events/day_%d.tres" % day)
	for talk_id: String in source["talk"]:
		data.talk[talk_id] = _save(_build_conversation(talk_id, source["talk"][talk_id]), "talk/%s.tres" % talk_id)

	_save(data, "game_data.tres")
	print("Content built in ", OUT_DIR)
	quit(1 if _failed else 0)


# Saves a resource to OUT_DIR/relative_path and returns it.
# take_over_path() makes the resource remember its file, so game_data.tres
# links to that file instead of copying the resource inside itself.
func _save(resource: Resource, relative_path: String) -> Resource:
	var path := OUT_DIR + "/" + relative_path
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var error := ResourceSaver.save(resource, path)
	if error != OK:
		push_error("Could not save %s (error %d)" % [path, error])
		_failed = true
	resource.take_over_path(path)
	return resource


func _build_skill(skill_id: String, entry: Dictionary) -> SkillDef:
	var skill := SkillDef.new()
	skill.id = skill_id
	skill.display_name = _text(entry, "name")
	skill.damage_type = _text(entry, "type")
	skill.stat = _text(entry, "stat")
	skill.power = _number(entry, "pow")
	skill.sp_cost = int(_number(entry, "sp"))
	skill.target = _text(entry, "to")
	skill.basic = _flag(entry, "basic")
	skill.reveal = _flag(entry, "reveal")
	skill.wall_rounds = int(_number(entry, "wall"))
	skill.guard = _flag(entry, "guard")
	skill.no_flame = _flag(entry, "noFlame")
	skill.heal = _flag(entry, "heal")
	skill.heal_percent = _number(entry, "pct")
	skill.item = _text(entry, "item")
	skill.charge_move = _text(entry, "charge")
	skill.tell = _text(entry, "tell")
	skill.info = _text(entry, "info")
	return skill


# Fills the stats that heroes and species share.
func _fill_growth(unit: GrowingUnitDef, unit_id: String, entry: Dictionary) -> void:
	unit.id = unit_id
	unit.display_name = _text(entry, "name")
	unit.role = _text(entry, "role")
	unit.hp = _number(entry, "hp")
	unit.hp_growth = _number(entry, "hpG")
	unit.sp = _number(entry, "sp")
	unit.sp_growth = _number(entry, "spG")
	unit.atk = _number(entry, "atk")
	unit.atk_growth = _number(entry, "atkG")
	unit.mag = _number(entry, "mag")
	unit.mag_growth = _number(entry, "magG")
	unit.defense = _number(entry, "def")
	unit.defense_growth = _number(entry, "defG")
	unit.speed = _number(entry, "spd")


func _build_hero(hero_id: String, entry: Dictionary) -> HeroDef:
	var hero := HeroDef.new()
	_fill_growth(hero, hero_id, entry)
	# JS stores skills as [id, level] pairs.
	for pair: Array in entry["skills"]:
		hero.skill_ids.append(str(pair[0]))
		hero.skill_levels.append(int(pair[1]))
	return hero


func _build_species(species_id: String, entry: Dictionary) -> SpeciesDef:
	var species := SpeciesDef.new()
	_fill_growth(species, species_id, entry)
	species.evolved_name = _text(entry, "evo")
	species.cost = int(_number(entry, "cost"))
	species.likes = _text(entry, "likes")
	species.skill_ids = _text_list(entry, "skills")
	species.evolved_skill = _text(entry, "evoSkill")
	species.fixed = _flag(entry, "fixed")
	return species


func _build_foe(foe_id: String, entry: Dictionary) -> FoeDef:
	var foe := FoeDef.new()
	foe.id = foe_id
	foe.display_name = _text(entry, "name")
	foe.hp = int(_number(entry, "hp"))
	foe.atk = _number(entry, "atk")
	foe.defense = _number(entry, "def")
	foe.speed = _number(entry, "spd")
	foe.guard = int(_number(entry, "guard"))
	foe.weaknesses = _text_list(entry, "weak")
	foe.xp = int(_number(entry, "xp"))
	foe.coins = int(_number(entry, "coins"))
	foe.boss = _flag(entry, "boss")
	foe.cycle = _text_list(entry, "cycle")
	# JS stores moves as [id, weight] pairs.
	if entry.has("moves"):
		for pair: Array in entry["moves"]:
			foe.move_ids.append(str(pair[0]))
			foe.move_weights.append(int(pair[1]))
	return foe


func _build_floor(entry: Dictionary) -> FloorDef:
	var floor_def := FloorDef.new()
	floor_def.display_name = _text(entry, "name")
	floor_def.theme = _text(entry, "theme")
	floor_def.fits = _text(entry, "fits")
	for foe_ids: Array in entry["fights"]:
		var fight := FightDef.new()
		for foe_id: Variant in foe_ids:
			fight.foe_ids.append(str(foe_id))
		floor_def.fights.append(fight)
	if entry.has("chest"):
		var chest: Dictionary = entry["chest"]
		for item_name: String in chest:
			floor_def.chest[item_name] = int(chest[item_name])
	return floor_def


func _build_expedition(entry: Dictionary) -> ExpeditionDef:
	var expedition := ExpeditionDef.new()
	expedition.display_name = _text(entry, "name")
	expedition.rule = _text(entry, "rule")
	var floor_list: Array = entry["floors"]
	for index: int in floor_list.size():
		var floor_def := _build_floor(floor_list[index])
		expedition.floors.append(_save(floor_def, "expedition/floor_%d.tres" % (index + 1)))
	return _save(expedition, "expedition/expedition.tres")


func _build_use(use_id: String, entry: Dictionary) -> UseDef:
	var use := UseDef.new()
	use.id = use_id
	use.display_name = _text(entry, "name")
	use.info = _text(entry, "info")
	return use


func _build_rank(entry: Dictionary) -> RankDef:
	var rank := RankDef.new()
	rank.need_level = int(_number(entry, "need"))
	rank.cost = int(_number(entry, "cost"))
	rank.slots = int(_number(entry, "slots"))
	return rank


func _build_event(day: int, entry: Dictionary) -> EventDef:
	var event := EventDef.new()
	event.day = day
	event.speaker = _text(entry, "who")
	event.title = _text(entry, "title")
	event.text = _text(entry, "text")
	event.option_a = _build_option(entry["a"])
	event.option_b = _build_option(entry["b"])
	return event


func _build_option(entry: Dictionary) -> EventOption:
	var option := EventOption.new()
	option.label = _text(entry, "label")
	option.say = _text(entry, "say")
	option.need_coins = int(_number(entry, "need"))
	option.coins = int(_number(entry, "coins"))
	option.comfort = int(_number(entry, "comfort"))
	option.xp = int(_number(entry, "xp"))
	return option


func _build_conversation(talk_id: String, lines: Array) -> Conversation:
	var conversation := Conversation.new()
	conversation.id = talk_id
	# JS stores each line as [speaker, text].
	for pair: Array in lines:
		var line := TalkLine.new()
		line.speaker = str(pair[0])
		line.text = str(pair[1])
		conversation.lines.append(line)
	return conversation


# Small readers that treat a missing (or null) JSON key as "empty".
func _text(entry: Dictionary, key: String) -> String:
	var value: Variant = entry.get(key)
	return "" if value == null else str(value)


func _number(entry: Dictionary, key: String) -> float:
	var value: Variant = entry.get(key)
	return 0.0 if value == null else float(value)


func _flag(entry: Dictionary, key: String) -> bool:
	return entry.get(key) == true


func _text_list(entry: Dictionary, key: String) -> Array[String]:
	var result: Array[String] = []
	var value: Variant = entry.get(key)
	if value is Array:
		for item: Variant in value:
			result.append(str(item))
	return result
