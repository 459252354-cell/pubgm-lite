class_name AudioBusManager
extends Node

const BUS_NAMES := ["Gunshot", "Footstep", "Ambient", "UI", "Voice", "Music"]
const MAX_ACTIVE_3D_VOICES := 8

func _ready() -> void:
	for b_name in BUS_NAMES:
		if AudioServer.get_bus_index(b_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, b_name)

func set_smoke_muffle(in_smoke: bool) -> void:
	var master_idx := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master_idx, -6.0 if in_smoke else 0.0)

static func create_spatial_player(parent: Node3D, bus_name: String = "Gunshot") -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.unit_size = 1.0
	p.max_distance = 50.0
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_LOGARITHMIC
	p.bus = bus_name
	parent.add_child(p)
	return p
