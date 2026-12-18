# Base stats and growth per level, shared by heroes and monster species.
# Each stat is "base + growth * (level - 1)". See UnitFactory.
class_name GrowingUnitDef
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var role: String = ""
@export var hp: float = 0.0
@export var hp_growth: float = 0.0  # [hpG]
@export var sp: float = 0.0
@export var sp_growth: float = 0.0
@export var atk: float = 0.0
@export var atk_growth: float = 0.0
@export var mag: float = 0.0
@export var mag_growth: float = 0.0
@export var defense: float = 0.0  # [def]
@export var defense_growth: float = 0.0
@export var speed: float = 0.0  # [spd]
