class_name VehicleData
extends Resource

@export var id: String = "sedan"
@export var display_name: String = "轿车"
@export var seats: int = 4
@export var top_speed_kmh: float = 150.0
@export var max_hp: float = 500.0
@export var mass_kg: float = 1200.0
@export var engine_power: float = 800.0
@export var is_awd: bool = true

static func get_preset(vid: String) -> VehicleData:
	var v := VehicleData.new()
	v.id = vid
	match vid:
		"sedan": v.display_name="轿车"; v.seats=4; v.top_speed_kmh=150; v.max_hp=500; v.mass_kg=1200; v.engine_power=600; v.is_awd=false
		"jeep": v.display_name="吉普"; v.seats=4; v.top_speed_kmh=120; v.max_hp=700; v.mass_kg=1600; v.engine_power=800; v.is_awd=true
		"moto": v.display_name="摩托"; v.seats=2; v.top_speed_kmh=90; v.max_hp=300; v.mass_kg=200; v.engine_power=400; v.is_awd=false
		"tuktuk": v.display_name="三轮蹦蹦"; v.seats=3; v.top_speed_kmh=80; v.max_hp=350; v.mass_kg=450; v.engine_power=400; v.is_awd=false
		"pickup": v.display_name="皮卡"; v.seats=4; v.top_speed_kmh=130; v.max_hp=650; v.mass_kg=1500; v.engine_power=800; v.is_awd=true
		"amphibious": v.display_name="两栖车"; v.seats=4; v.top_speed_kmh=110; v.max_hp=600; v.mass_kg=1400; v.engine_power=800; v.is_awd=true
		"boat": v.display_name="快艇"; v.seats=4; v.top_speed_kmh=60; v.max_hp=550; v.mass_kg=900; v.engine_power=600; v.is_awd=false
		"armored": v.display_name="装甲车"; v.seats=2; v.top_speed_kmh=100; v.max_hp=1200; v.mass_kg=2400; v.engine_power=900; v.is_awd=true
		"buggy": v.display_name="沙地越野车"; v.seats=2; v.top_speed_kmh=140; v.max_hp=450; v.mass_kg=750; v.engine_power=750; v.is_awd=false
	return v
