# What tomorrow will bring, shown before the player ends the day.
# Totals cover every floor plus the gate fee; `floors` has each floor's share.
class_name Forecast
extends RefCounted

const MOOD_BORED := "bored"  # no danger at all, so adventurers don't bother
const MOOD_SCARED := "scared"  # danger is above comfort
const MOOD_CALM := "calm"  # comfort is far above danger
const MOOD_KEEN := "keen"  # the sweet spot

var coins: int = 0
var essence: int = 0
var xp: int = 0
var tonics: int = 0
var forge: int = 0
var danger: int = 0
var comfort: int = 0
## Adventurers expected tomorrow.
var visitors: int = 0
var mood: String = MOOD_BORED
## One entry per floor of the tower, bottom first.
var floors: Array[FloorYield] = []
