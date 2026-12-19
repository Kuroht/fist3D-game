# The story for rules v2 (docs/redesign-plan.md, "The pitch"): Tobin died in
# his old world and woke up in this one, growing faster than anyone, and all
# he wants is a quiet life. These conversations replace the JS ones (in
# reference/data.js) when the cheats are on; with them off the JS story
# plays. Talks only v2 has ("awakening") play only with the cheats on.
class_name StoryList
extends RefCounted

# Conversation id -> lines of [speaker, text]. Speakers are hero ids or foe ids.
const TALKS: Dictionary[String, Array] = {
	"intro": [
		["tobin", "Last thing I remember is a desk, a cold coffee and a deadline at three in the morning."],
		["tobin", "Then I woke up in a hay cart here, feeling better than I have in years."],
		["maren", "And then you asked the town for the quietest job it had."],
		["tobin", "Lamplighter. One lamp, on top of one tower. Nobody shouts at a lamplighter."],
		["maren", "The lamp went out eleven days ago, and the tower filled up with monsters. Nobody else will go."],
		["tobin", "Then I'll light it, and after that I'm going to sit down for a very long time."],
		["maren", "You, a stick and a lamp. Stay behind me."],
	],
	"awakening": [
		["maren", "Tobin. Your lamp is burning without oil."],
		["tobin", "Is that bad? It feels like I just remembered how to do something I never learned."],
		["maren", "Recruits take a year to get that much stronger. You took one afternoon."],
		["tobin", "I'm sure it's normal. Please don't tell anyone."],
	],
	"sefa": [
		["sefa", "Do not step on the blue ones. They scream, and then everything else wakes up."],
		["maren", "Who are you, and how long have you been in here?"],
		["sefa", "Sefa. I pick frostcap for the clinic. I have been stuck since the light went out."],
		["sefa", "Wait. You two walked through the cellar? The cellar with all the gloops?"],
		["tobin", "They were very small gloops."],
		["sefa", "They were not. Fine. I am coming with you, if only to watch."],
	],
	"library": [
		["sefa", "Somebody wrote all of this by hand. Every shelf is a list of names."],
		["tobin", "Keepers. Seven of them. The last one wanted to retire to a farm."],
		["maren", "You can read that? Nobody has read that script in a hundred years."],
		["tobin", "It just looks like handwriting to me. Bad handwriting, but handwriting."],
	],
	"warden": [
		["maren", "That armour is empty. Why is it looking at us?"],
		["warden", "THE SEVENTH KEEPER IS GONE. THE DOOR IS SHUT. LEAVE THE LAMP."],
		["tobin", "I can't. I promised the town, and I really want a day off after this."],
	],
	"claim": [
		["warden", "A LAMPLIGHTER. NOT A KING THIS TIME. AND YOU ARE STILL GROWING."],
		["warden", "THE TOWER GROWS WITH ITS KEEPER. THE FLOORS ARE YOURS. I WILL HOLD THE ONE YOU GIVE ME."],
		["tobin", "So I can live here? Quietly? Grow some herbs, read a book?"],
		["maren", "You own a cellar full of slimes, and every adventurer for a hundred miles will come to see it."],
		["sefa", "Then we charge them at the gate, and build where they can't reach. I like this."],
		["tobin", "A slow life. With a few changes."],
	],
	"carillon": [
		["sefa", "The whole tower is under the sea, and it is still ringing."],
		["maren", "Listen to the bell. Every third beat, get your shield up."],
		["tobin", "Somebody built this to keep something down. I'd like to know what, before it keeps us up at night."],
	],
	"tidebell": [
		["tobin", "It isn't guarding the bell. It is the bell."],
		["maren", "Then we break it, and you get your sleep back."],
	],
	"ending": [
		["tobin", "It stopped ringing."],
		["sefa", "Look at the horizon. Two lamps lit. I can see where a third one should be."],
		["maren", "And you are still getting stronger. I can feel it from here."],
		["tobin", "Then the tower will keep growing too. I'll need more floors for all this quiet."],
		["maren", "Of course you will. Give me one day off first."],
	],
}

## The cards at the end of a climb: [title, lines, button].
const CLAIM_CARD: Array = ["The tower is yours.", ["Every floor you climbed is now a floor you run.", "A quiet life, at last. Probably."], "Run the tower"]
const ENDING_CARD: Array = ["The bell is silent.", ["Two lamps are lit on the horizon. Somewhere out there, a third one should be.", "Tobin is still growing, and so is the tower."], "Back to Lanternspire"]

## After winning a floor by diving (Growth).
const GROWTH_CARD: Array = ["The tower grows.", ["A new floor joins Lanternspire, ready to build on.", "Above it, another is already taking shape."], "Back to the tower"]

static var _talks: Dictionary[String, Conversation] = {}


## The conversation to play: the v2 one with the cheats on, else the JS one.
## Null if this story has no such talk.
static func talk(talk_id: String, cheats: bool) -> Conversation:
	if not cheats:
		return Content.data().talk.get(talk_id) as Conversation
	if not _talks.has(talk_id) and TALKS.has(talk_id):
		var conversation := Conversation.new()
		conversation.id = talk_id
		for row: Array in TALKS[talk_id]:
			var line := TalkLine.new()
			line.speaker = row[0]
			line.text = row[1]
			conversation.lines.append(line)
		_talks[talk_id] = conversation
	return _talks.get(talk_id) as Conversation
