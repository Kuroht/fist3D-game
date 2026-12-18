# The built content matches reference/data.js.
extends TestCase


func test_counts() -> void:
	var data := Content.data()
	check_equal(data.heroes.size(), 3, "heroes")
	check_equal(data.foes.size(), 8, "foes")
	check_equal(data.floors.size(), 5, "home floors")
	check_equal(data.expedition.floors.size(), 3, "expedition floors")
	check_equal(data.species.size(), 5, "species")
	check_equal(data.ranks.size(), 3, "ranks")
	check_equal(data.events.size(), 3, "events")


func test_some_values() -> void:
	var data := Content.data()
	check_equal(data.skill("kindle").power, 1.55, "kindle power")
	check_equal(data.skill("tonic").item, "tonics", "tonic item")
	check_equal(data.skill("f_lift").charge_move, "f_lock", "wind-up move")
	check_equal(data.hero("sefa").skill_levels, [1, 1, 1, 4, 6] as Array[int], "sefa unlock levels")
	check_equal(data.foe("warden").cycle, ["f_key", "f_key", "f_lift"] as Array[String], "warden cycle")
	check_equal(data.foe("capling").move_weights, [3, 2] as Array[int], "capling move weights")
	check_equal(data.floors[0].fits, "garden", "cellar fits")
	check_equal(data.floors[4].fits, "", "core fits nothing")
	check_equal(data.floors[3].chest, {"gear": 1} as Dictionary[String, int], "forge chest")
	check_equal(data.events[4].option_a.need_coins, 30, "event 4 needs coins")
	check_equal(data.talk["intro"].lines[0].speaker, "tobin", "first line speaker")
