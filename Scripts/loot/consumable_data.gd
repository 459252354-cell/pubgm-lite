class_name ConsumableData
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var use_duration: float = 4.0
@export var hp_restore: float = 0.0
@export var hp_cap: float = 100.0
@export var energy_gain: float = 0.0
@export var signal_restore: float = 0.0
@export var weight: float = 6.0

static func create_preset(cid: String) -> ConsumableData:
	var c := ConsumableData.new()
	c.id = cid
	match cid:
		"bandage":
			c.display_name = "绷带"; c.use_duration = 4.0; c.hp_restore = 10.0; c.hp_cap = 75.0; c.weight = 4.0
		"first_aid":
			c.display_name = "急救包"; c.use_duration = 6.0; c.hp_restore = 75.0; c.hp_cap = 75.0; c.weight = 10.0
		"energy_drink":
			c.display_name = "能量饮料"; c.use_duration = 4.0; c.energy_gain = 40.0; c.weight = 4.0
		"painkiller":
			c.display_name = "止痛药"; c.use_duration = 6.0; c.energy_gain = 60.0; c.weight = 8.0
		"adrenaline":
			c.display_name = "肾上腺素"; c.use_duration = 8.0; c.energy_gain = 100.0; c.weight = 12.0
		"med_kit":
			c.display_name = "全能医疗箱"; c.use_duration = 8.0; c.hp_restore = 100.0; c.hp_cap = 100.0; c.signal_restore = 100.0; c.weight = 12.0
	return c
