# Placeholder icons: damage types, unknown weakness, flames, guard pips,
# and the tower's resources (coins, essence, tonics, experience, gear).
# One letter per pixel; "." is see-through.
class_name UiIconArt
extends RefCounted

const PALETTE: Dictionary[String, Color] = {
	"o": Color("1a1418"),  # outline / dark
	"w": Color("e6eef5"),  # steel
	"g": Color("8a96a3"),  # steel shade
	"b": Color("8a5a32"),  # wood
	"r": Color("e0532e"),  # flame red
	"y": Color("ffc845"),  # flame yellow
	"W": Color("fff6d8"),  # hot white
	"c": Color("8fe0ff"),  # frost
	"l": Color("ffe37a"),  # light
	"q": Color("d8cfc0"),  # question mark
	"d": Color("3a3038"),  # empty flame
	"e": Color("5a4a55"),  # empty flame edge
	"s": Color("7fb8ff"),  # guard pip
	"S": Color("d0e6ff"),  # guard pip shine
	"k": Color("c89a2a"),  # coin shade
	"v": Color("b06ae0"),  # essence
	"V": Color("e8c8ff"),  # essence shine
	"t": Color("e04a6a"),  # tonic
	"x": Color("7ad07a"),  # experience
}

const ICONS: Dictionary[String, Array] = {
	"type_blade": [
		"......ww",
		".....wg.",
		"....wg..",
		"...wg...",
		"b.wg....",
		".bw.....",
		".bb.....",
		"b..b....",
	],
	"type_blunt": [
		".gwwwwg.",
		".gwwwwg.",
		".ggggg..",
		"...bb...",
		"...bb...",
		"...bb...",
		"...bb...",
		"...bb...",
	],
	"type_pierce": [
		"....wwww",
		"......ww",
		".....w.w",
		"....b..w",
		"...b....",
		"..b.....",
		"gb......",
		"gg......",
	],
	"type_fire": [
		"...r....",
		"...rr...",
		"..rry...",
		".rryyr..",
		".ryWyr..",
		"rryWyrr.",
		".ryyyr..",
		"..rrr...",
	],
	"type_frost": [
		"...c....",
		".c.c.c..",
		"..ccc...",
		"cccwccc.",
		"..ccc...",
		".c.c.c..",
		"...c....",
		"........",
	],
	"type_light": [
		"l..l..l.",
		".l.l.l..",
		"..lWl...",
		"llWWWll.",
		"..lWl...",
		".l.l.l..",
		"l..l..l.",
		"........",
	],
	"type_unknown": [
		"..qqqq..",
		".qq..qq.",
		".....qq.",
		"....qq..",
		"...qq...",
		"...qq...",
		"........",
		"...qq...",
	],
	"flame_full": [
		"....r.....",
		"....rr....",
		"...rrr....",
		"...rryr...",
		"..rryyr...",
		"..ryyyrr..",
		".rryyWyr..",
		".ryyWWyr..",
		".ryyWWyr..",
		".rryyyrr..",
		"..rrrrr...",
		"..........",
	],
	"flame_empty": [
		"....e.....",
		"....ee....",
		"...ede....",
		"...edde...",
		"..edddde..",
		"..eddddee.",
		".eddddde..",
		".edddddde.",
		".edddddde.",
		".eedddee..",
		"..eeeee...",
		"..........",
	],
	"pip_full": [
		".ssss.",
		"sSSsss",
		"sSssss",
		"ssssss",
		".ssss.",
		"..ss..",
	],
	"pip_empty": [
		".dddd.",
		"d....d",
		"d....d",
		"d....d",
		".d..d.",
		"..dd..",
	],
	"res_coins": [
		"..yyyy..",
		".yWyyky.",
		"yWyyyyky",
		"yyykkyky",
		"yyykkyky",
		"yyyyyyky",
		".ykkkky.",
		"..yyyy..",
	],
	"res_essence": [
		"...v....",
		"...vv...",
		"..vVv...",
		".vVVvv..",
		"vvVvvvv.",
		"vvvvvvv.",
		".vvvvv..",
		"..vvv...",
	],
	"res_tonics": [
		"...bb...",
		"...ww...",
		"..wttw..",
		".wttttw.",
		".tWtttt.",
		".tttttt.",
		".tttttt.",
		"..tttt..",
	],
	"res_xp": [
		"...x....",
		"...x....",
		"..xxx...",
		"xxxWxxx.",
		".xxxxx..",
		"..xxx...",
		".xx.xx..",
		".x...x..",
	],
	"res_gear": [
		".wwww...",
		"wwggww..",
		".wwgww..",
		"...bw...",
		"...b....",
		"..b.....",
		".b......",
		"b.......",
	],
}
