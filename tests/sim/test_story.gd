# The rules v2 story (content/data/story_list.gd).
extends TestCase


func test_every_js_talk_has_a_v2_version() -> void:
	for talk_id: String in Content.data().talk:
		check(StoryList.talk(talk_id, true) != null, "v2 has " + talk_id)


func test_cheats_off_plays_the_js_story() -> void:
	check(StoryList.talk("intro", false) == Content.data().talk["intro"], "the JS intro")
	check(StoryList.talk("intro", true) != Content.data().talk["intro"], "the v2 intro")
	check(StoryList.talk("awakening", false) == null, "no awakening in the JS story")


func test_every_speaker_is_a_hero_or_a_foe() -> void:
	for talk_id: String in StoryList.TALKS:
		for line: TalkLine in StoryList.talk(talk_id, true).lines:
			var known := Content.data().heroes.has(line.speaker) or Content.data().foes.has(line.speaker)
			check(known, "%s: %s speaks" % [talk_id, line.speaker])
