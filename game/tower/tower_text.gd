# Words for the tower screens: names of uses and residents, what a floor
# makes, and what the adventurers' mood means. No rules here, only text.
class_name TowerText
extends RefCounted

const MOOD_TEXT: Dictionary[String, String] = {
	Forecast.MOOD_BORED: "Bored: no danger, so few adventurers come.",
	Forecast.MOOD_SCARED: "Scared: danger is above comfort, so many stay away.",
	Forecast.MOOD_CALM: "Calm: very safe, a little dull.",
	Forecast.MOOD_KEEN: "Keen: just the right amount of danger.",
}


static func use_name(use: String) -> String:
	return Content.data().uses[use].display_name


## "Gloop" or, once evolved, "Great Gloop".
static func resident_name(resident: Resident) -> String:
	var species := Content.data().species_def(resident.species)
	return species.evolved_name if resident.tier >= 2 else species.display_name


## Where a resident is: "Fungus hall", "In the party" or "No floor yet".
static func resident_place(state: GameState, resident: Resident) -> String:
	if resident.id == state.ally_id:
		return "In the party"
	if resident.floor_index == Resident.NOWHERE:
		return "No floor yet"
	return Content.data().floors[resident.floor_index].display_name


## How close a resident is to evolving, or "" once it has.
static func growth_text(resident: Resident) -> String:
	if resident.tier >= 2:
		return ""
	return "grows %d/%d" % [resident.growth, Tower.GROWTH_TO_EVOLVE]


## "+12 essence, +3 tonics", or "nothing" for an empty floor.
static func yield_text(floor_yield: FloorYield) -> String:
	var parts: Array[String] = []
	for entry: Array in [[floor_yield.coins, "coins"], [floor_yield.essence, "essence"], [floor_yield.xp, "experience"], [floor_yield.tonics, "tonics"], [floor_yield.forge, "forge"]]:
		if int(entry[0]) > 0:
			parts.append("+%d %s" % [entry[0], entry[1]])
	return ", ".join(parts) if not parts.is_empty() else "nothing"


## One line of news after a day: an evolution, a level or better gear.
static func news_text(news: TowerNews) -> String:
	match news.kind:
		TowerNews.EVOLVE:
			var species := Content.data().species_def(news.species)
			return "%s evolved into %s!" % [species.display_name, species.evolved_name]
		TowerNews.LEVEL:
			return "The party reached level %d." % news.value
		TowerNews.CHEAT:
			return Cheats.learned_line(news.cheat_name)
		TowerNews.GEAR:
			return "The forge finished new gear (level %d)." % news.value
	return ""
