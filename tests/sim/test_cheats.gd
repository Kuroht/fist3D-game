# Tobin's cheats (rules v2, sim/cheats.gd): each one at its level, and none
# of them when `cheats` is off (the JS rules).
extends TestCase


func test_levels_have_no_cap() -> void:
	var state := GameState.new_game()
	PartyRules.gain_xp(state, 200000)
	check(state.level > 100, "the party keeps levelling (level %d)" % state.level)


func test_boundless_growth_makes_tobin_outgrow_the_others() -> void:
	var with_cheats := _state_at_level(10, true)
	var without := _state_at_level(10, false)
	var tobin := UnitFactory.make_hero(with_cheats, "tobin")
	var plain_tobin := UnitFactory.make_hero(without, "tobin")
	check(tobin.hp_max > plain_tobin.hp_max, "more HP than the JS rules give")
	check(tobin.atk > plain_tobin.atk, "more attack than the JS rules give")
	check_equal(UnitFactory.make_hero(with_cheats, "maren").hp_max, UnitFactory.make_hero(without, "maren").hp_max, "Maren grows normally")
	check_equal(UnitFactory.make_hero(_state_at_level(1, true), "tobin").hp_max, UnitFactory.make_hero(_state_at_level(1, false), "tobin").hp_max, "same at level 1")


func test_appraisal_shows_every_weakness_from_level_3() -> void:
	var foe_ids := Climb.next_foes(GameState.new_game())
	var before := Battle.new(_state_at_level(2, true), foe_ids, Rng.new(1))
	var after := Battle.new(_state_at_level(3, true), foe_ids, Rng.new(1))
	var off := Battle.new(_state_at_level(3, false), foe_ids, Rng.new(1))
	var foe := after.alive(Unit.SIDE_FOES)[0]
	check(not foe.weaknesses.is_empty(), "the test foe has weaknesses")
	check_equal(foe.known.size(), foe.weaknesses.size(), "all known at level 3")
	check(before.alive(Unit.SIDE_FOES)[0].known.is_empty(), "none known at level 2")
	check(off.alive(Unit.SIDE_FOES)[0].known.is_empty(), "none known with cheats off")


func test_lamps_favour_starts_fights_with_more_flames() -> void:
	var foe_ids := Climb.next_foes(GameState.new_game())
	check_equal(Battle.new(_state_at_level(4, true), foe_ids, Rng.new(1)).flames, 1, "1 flame at level 4")
	check_equal(Battle.new(_state_at_level(5, true), foe_ids, Rng.new(1)).flames, Cheats.FAVOUR_FLAMES, "3 at level 5")
	check_equal(Battle.new(_state_at_level(5, false), foe_ids, Rng.new(1)).flames, 1, "1 with cheats off")


func test_bottomless_satchel_doubles_chests_from_level_7() -> void:
	var normal := _cleared_first_floor(6)
	var doubled := _cleared_first_floor(7)
	var normal_items := Climb.open_chest(normal)
	var doubled_items := Climb.open_chest(doubled)
	check(not normal_items.is_empty(), "the first chest has something")
	for item_name: String in normal_items:
		if EquipmentList.item(item_name) != null:
			continue  # equipment is one of a kind
		check_equal(doubled_items[item_name], normal_items[item_name] * Cheats.SATCHEL_MULTIPLIER, item_name + " doubled")


func test_learned_between_names_new_cheats() -> void:
	var state := _state_at_level(1, true)
	check_equal(Cheats.learned_between(state, 2, 5), ["Appraisal", "Lamp's Favour"] as Array[String], "levels 3 and 5")
	check(Cheats.learned_between(state, 7, 20).is_empty(), "nothing new past the last one")
	state.cheats = false
	check(Cheats.learned_between(state, 2, 5).is_empty(), "nothing with cheats off")


func test_cheats_are_saved_and_old_saves_get_them() -> void:
	var state := GameState.new_game()
	state.cheats = false
	check(not SaveCodec.from_json(SaveCodec.to_json(state)).cheats, "off stays off")
	check(SaveCodec.from_json('{"version": 3, "level": 4}').cheats, "a version 3 save gets the cheats")


func _state_at_level(level: int, cheats_on: bool) -> GameState:
	var state := GameState.new_game()
	state.level = level
	state.cheats = cheats_on
	state.equipped.clear()  # only the cheats, not equipment
	return state


# A save at this level with the first floor's fights won (its chest unopened).
func _cleared_first_floor(level: int) -> GameState:
	var state := _state_at_level(level, true)
	Climb.arrive(state)
	while not Climb.floor_cleared(state):
		Climb.win_fight(state)
	return state


func test_equipment_adds_its_bonuses() -> void:
	var state := GameState.new_game()
	var bare := GameState.new_game()
	bare.equipped.clear()
	var maren := UnitFactory.make_hero(state, "maren")
	var bare_maren := UnitFactory.make_hero(bare, "maren")
	check_equal(maren.hp_max, bare_maren.hp_max, "old wall mail gives no HP")
	check_near(maren.defense, bare_maren.defense + 1.0, "old wall mail: +1 DEF")
	check_near(maren.atk, bare_maren.atk + 1.0, "wall guard's axe: +1 ATK")
	state.cheats = false
	check_equal(UnitFactory.make_hero(state, "maren").hp_max, bare_maren.hp_max, "nothing with cheats off")


func test_equipping_moves_items_between_heroes() -> void:
	var state := GameState.new_game()
	check_equal(Equipment.worn(state, "tobin", EquipmentDef.ARMOR), "travel_coat", "starting armour")
	check(not Equipment.equip(state, "maren", "lamp_pole"), "Tobin's weapon doesn't fit Maren")
	check(Equipment.equip(state, "maren", "travel_coat"), "armour fits anyone")
	check_equal(Equipment.worn(state, "maren", EquipmentDef.ARMOR), "travel_coat", "Maren wears it")
	check_equal(Equipment.worn(state, "tobin", EquipmentDef.ARMOR), "", "Tobin took it off")
	Equipment.add_item(state, "moss_charm")
	check_equal(Equipment.worn(state, "tobin", EquipmentDef.CHARM), "moss_charm", "a found charm goes on an empty slot")


func test_equipment_is_saved_and_old_saves_get_a_kit() -> void:
	var state := GameState.new_game()
	Equipment.add_item(state, "ink_tome")
	Equipment.equip(state, "maren", "ink_tome")
	var loaded := SaveCodec.from_json(SaveCodec.to_json(state))
	check(loaded.equipment.has("ink_tome"), "owned")
	check_equal(Equipment.worn(loaded, "maren", EquipmentDef.CHARM), "ink_tome", "worn by Maren")
	var old := SaveCodec.from_json('{"version": 4, "opened_chests": [0, 1]}')
	check_equal(Equipment.worn(old, "maren", EquipmentDef.WEAPON), "wall_axe", "starting kit")
	check(old.equipment.has("moss_charm") and old.equipment.has("cap_hood"), "items from chests already opened")
