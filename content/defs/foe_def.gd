# An enemy. Normal enemies pick moves by weight; bosses follow a fixed cycle.
class_name FoeDef
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var hp: int = 0
@export var atk: float = 0.0
@export var defense: float = 0.0  # [def]
@export var speed: float = 0.0  # [spd]
## Guard pips. Each weak hit removes one; at zero the enemy shatters.
@export var guard: int = 0
@export var weaknesses: Array[String] = []  # [weak]
@export var xp: int = 0
@export var coins: int = 0
## Bosses act twice a round.
@export var boss: bool = false
## Bosses: the moves used in order, round and round. Empty for normal enemies.
@export var cycle: Array[String] = []
## Normal enemies: move_ids[i] is picked with weight move_weights[i]. [moves]
@export var move_ids: Array[String] = []
@export var move_weights: Array[int] = []
