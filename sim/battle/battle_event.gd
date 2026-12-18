# Something that happened in a battle. The battle scene plays a list of these
# back as animation. Only the fields that matter for each kind are set.
class_name BattleEvent
extends RefCounted

# The kinds of event, matching "t" in reference/sim.js.
const USE := "use"  # unit, skill, flames, targets
const CHARGE := "charge"  # unit, text: a wind-up has started
const GUARD := "guard"  # unit: started defending or walling
const REVEAL := "reveal"  # unit, count: weaknesses revealed
const HEAL := "heal"  # target, amount, revived
const HIT := "hit"  # unit (-1 = the bell), target, damage, damage_type, weak
const SHATTER := "shatter"  # unit
const KO := "ko"  # unit
const RECOVER := "recover"  # unit: guard pips came back
const ROUND := "round"  # count: the new round number
const TOLL := "toll"  # the bell rang
const END := "end"  # win, xp, coins, level_ups

## The bell's "unit" number in HIT events.
const BELL := -1

var kind: String = ""
## Who acted, or who it happened to. [u]
var unit: int = -1
## Who was hit or healed. [to]
var target: int = -1
## Everyone a USE affects. [to]
var targets: Array[int] = []
var skill: String = ""
var flames: int = 0
var damage: int = 0  # [dmg]
var damage_type: String = ""  # [type]
var weak: bool = false
var amount: int = 0  # [amt]
## A heal that brought a knocked-out unit back. [up]
var revived: bool = false
## Weaknesses revealed, or the round number. [n]
var count: int = 0
var text: String = ""
var win: bool = false
var xp: int = 0
var coins: int = 0
var level_ups: int = 0  # [ups]


func _init(event_kind: String = "", unit_index: int = -1) -> void:
	kind = event_kind
	unit = unit_index
