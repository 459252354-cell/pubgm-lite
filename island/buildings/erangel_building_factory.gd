class_name ErangelBuildingFactory
extends RefCounted

const BUILDING_CATALOG := [
	{"id":"01_two_story","name":"普通二层楼","w":10.0,"d":8.0,"h":7.0,"wall":"plaster_white","roof":"roof_tile_red","floors":2,"balcony":false},
	{"id":"02_double_balcony","name":"双阳台楼","w":11.0,"d":9.0,"h":7.0,"wall":"plaster_white","roof":"roof_tile_grey","floors":2,"balcony":true},
	{"id":"03_seaview","name":"海景房","w":12.0,"d":9.0,"h":7.0,"wall":"plaster_white","roof":"ground_concrete","floors":2,"balcony":true},
	{"id":"04_fake_garage","name":"假车库","w":9.0,"d":10.0,"h":7.0,"wall":"red_brick","roof":"ground_concrete","floors":2,"garage":true},
	{"id":"05_shan_shape","name":"山字楼","w":14.0,"d":9.0,"h":9.0,"wall":"plaster_white","roof":"roof_tile_red","floors":2,"shan":true},
	{"id":"06_maze","name":"迷宫楼","w":12.0,"d":11.0,"h":7.0,"wall":"red_brick","roof":"ground_concrete","floors":2,"balcony":true},
	{"id":"07_rotating","name":"旋转楼","w":10.0,"d":10.0,"h":10.0,"wall":"plaster_white","roof":"ground_concrete","floors":3,"rotate":true},
	{"id":"08_target","name":"打靶楼","w":11.0,"d":10.0,"h":10.0,"wall":"concrete_wall","roof":"ground_concrete","floors":3,"balcony":true},
	{"id":"09_kitchen","name":"厨房楼","w":10.0,"d":9.0,"h":7.0,"wall":"plaster_white","roof":"roof_tile_grey","floors":2},
	{"id":"10_shop","name":"店铺楼/村长楼","w":12.0,"d":10.0,"h":10.0,"wall":"plaster_white","roof":"ground_concrete","floors":3,"shop":true},
	{"id":"11_one_half","name":"一层半阁楼","w":9.0,"d":8.0,"h":6.0,"wall":"plaster_white","roof":"roof_tile_red","floors":1,"gable":true},
	{"id":"12_wood_cabin","name":"木板房","w":8.0,"d":7.0,"h":3.5,"wall":"wood_plank","roof":"corrugated_metal","floors":1,"gable":true},
	{"id":"13_outhouse","name":"厕所","w":2.5,"d":2.5,"h":2.8,"wall":"concrete_wall","roof":"corrugated_metal","floors":1},
	{"id":"14_big_warehouse","name":"大仓","w":20.0,"d":15.0,"h":8.0,"wall":"corrugated_metal","roof":"corrugated_metal","floors":1,"gable":true},
	{"id":"15_barn","name":"谷仓","w":16.0,"d":10.0,"h":7.0,"wall":"red_brick","roof":"roof_tile_red","floors":2,"gable":true},
	{"id":"16_restaurant","name":"餐厅","w":15.0,"d":10.0,"h":4.0,"wall":"concrete_wall","roof":"ground_concrete","floors":1,"shop":true},
	{"id":"17_church","name":"教堂","w":12.0,"d":20.0,"h":18.0,"wall":"plaster_white","roof":"roof_tile_grey","floors":2,"church":true},
	{"id":"18_police","name":"警察局","w":14.0,"d":12.0,"h":11.0,"wall":"plaster_white","roof":"ground_concrete","floors":3},
	{"id":"19_water_tower","name":"水塔","w":6.0,"d":6.0,"h":16.0,"wall":"concrete_wall","roof":"corrugated_metal","special":"water_tower"},
	{"id":"20_gas_station","name":"加油站","w":12.0,"d":8.0,"h":4.0,"wall":"concrete_wall","roof":"corrugated_metal","special":"gas_station"},
	{"id":"21_military","name":"军事基地C字楼","w":25.0,"d":15.0,"h":9.0,"wall":"concrete_wall","roof":"corrugated_metal","floors":2},
	{"id":"22_bunker","name":"防空洞入口","w":4.0,"d":20.0,"h":3.0,"wall":"concrete_wall","roof":"concrete_wall","special":"bunker"},
	{"id":"23_mylta_power","name":"核电站冷却塔","w":30.0,"d":30.0,"h":50.0,"wall":"concrete_wall","roof":"concrete_wall","special":"cooling_tower"},
	{"id":"24_prison","name":"监狱主楼","w":30.0,"d":12.0,"h":10.0,"wall":"concrete_wall","roof":"ground_concrete","floors":3},
	{"id":"25_satellite","name":"卫星楼","w":10.0,"d":10.0,"h":8.0,"wall":"plaster_white","roof":"corrugated_metal","special":"satellite"},
]

static var _mat_cache: Dictionary = {}

static func get_pbr_material(tex_key: String, uv_scale: Vector2 = Vector2(2, 2)) -> StandardMaterial3D:
	var cache_key := "%s_%.1f_%.1f" % [tex_key, uv_scale.x, uv_scale.y]
	if _mat_cache.has(cache_key):
		return _mat_cache[cache_key]
	var m := StandardMaterial3D.new()
	var p := "res://island/textures/pbr/%s" % tex_key
	m.albedo_texture = load(p + "_albedo.png")
	m.normal_enabled = true
	m.normal_texture = load(p + "_normal.png")
	m.roughness_texture = load(p + "_roughness.png")
	m.ao_enabled = true
	m.ao_texture = load(p + "_ao.png")
	m.uv1_scale = Vector3(uv_scale.x, uv_scale.y, 1.0)
	if tex_key == "corrugated_metal":
		m.metallic = 0.6
	elif tex_key == "window_glass_boarded":
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1, 1, 1, 0.72)
	_mat_cache[cache_key] = m
	return m

static func build_building(spec: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "Erangel_" + spec["id"]
	var wall_mat := get_pbr_material(spec["wall"], Vector2(3, 2))
	var roof_mat := get_pbr_material(spec["roof"], Vector2(3, 3))
	var conc_mat := get_pbr_material("ground_concrete", Vector2(2, 2))
	var glass_mat := get_pbr_material("window_glass_boarded", Vector2(1, 1))
	var metal_mat := get_pbr_material("corrugated_metal", Vector2(2, 2))

	var w: float = spec["w"]
	var d: float = spec["d"]
	var h: float = spec["h"]
	var special: String = spec.get("special", "")

	match special:
		"water_tower":
			_add_cyl(root, "TowerLeg", 2.0, 12.0, Vector3(0, 6.0, 0), conc_mat)
			_add_cyl(root, "WaterTank", 3.0, 4.0, Vector3(0, 14.0, 0), metal_mat)
		"cooling_tower":
			_add_cyl(root, "CoolingBase", 15.0, 26.0, Vector3(0, 13.0, 0), conc_mat)
			_add_cyl(root, "CoolingTop", 11.0, 24.0, Vector3(0, 38.0, 0), conc_mat)
		"gas_station":
			_add_box(root, "Canopy", Vector3(12.0, 0.5, 8.0), Vector3(0, 4.0, 0), roof_mat)
			_add_box(root, "PillarL", Vector3(0.4, 4.0, 0.4), Vector3(-4.5, 2.0, 0), conc_mat)
			_add_box(root, "PillarR", Vector3(0.4, 4.0, 0.4), Vector3(4.5, 2.0, 0), conc_mat)
			_add_box(root, "Office", Vector3(5.0, 3.0, 4.0), Vector3(8.5, 1.5, 0), wall_mat)
			for px in [-2.0, 2.0]:
				var pump := _add_box(root, "FuelPump", Vector3(0.8, 1.8, 0.6), Vector3(px, 0.9, 0), get_pbr_material("red_brick", Vector2(1, 1)))
				pump.set_meta("explodable_pump", true)
		"bunker":
			_add_box(root, "Tunnel", Vector3(4.0, 3.0, 20.0), Vector3(0, 1.5, 0), conc_mat)
			_add_box(root, "RustDoor", Vector3(1.8, 2.6, 0.2), Vector3(-0.9, 1.3, 10.1), metal_mat)
		"satellite":
			_add_box(root, "SatBody", Vector3(10.0, 8.0, 10.0), Vector3(0, 4.0, 0), wall_mat)
			_add_cyl(root, "SatDish", 4.0, 1.2, Vector3(0, 9.2, 0), metal_mat)
		_:
			var floors: int = spec.get("floors", 2)
			var floor_h := 3.0
			for f in range(floors):
				var y := f * floor_h + floor_h * 0.5
				var b := _add_box(root, "Floor_%d" % f, Vector3(w, floor_h, d), Vector3(0, y, 0), glass_mat if (f == 0 and spec.get("shop", false)) else wall_mat)
				if spec.get("rotate", false):
					b.rotation_degrees.y = f * 15.0
				# Window bands
				_add_box(root, "WinBand_%d" % f, Vector3(w + 0.08, 1.2, d * 0.72), Vector3(0, y + 0.2, 0), glass_mat)
			# Roof / Parapet / Gable / Church Spire
			var top_y := floors * floor_h
			if spec.get("gable", false):
				_add_box(root, "GableRoof", Vector3(w + 0.4, 1.4, d + 0.4), Vector3(0, top_y + 0.7, 0), roof_mat)
			else:
				_add_box(root, "FlatRoof", Vector3(w + 0.2, 0.3, d + 0.2), Vector3(0, top_y + 0.15, 0), roof_mat)
			if spec.get("church", false):
				_add_box(root, "BellTower", Vector3(4.5, 12.0, 4.5), Vector3(0, top_y + 6.0, -d * 0.35), wall_mat)
			if spec.get("balcony", false):
				_add_box(root, "Balcony", Vector3(3.0, 0.2, 1.2), Vector3(0, 3.1, d * 0.5 + 0.6), conc_mat)
			if spec.get("garage", false):
				_add_box(root, "ShutterDoor", Vector3(4.0, 2.8, 0.15), Vector3(0, 1.4, d * 0.5 + 0.05), metal_mat)
	return root

static func _add_box(parent: Node3D, n: String, size: Vector3, pos: Vector3, mat: Material) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.name = n
	sb.position = pos
	var mi := MeshInstance3D.new()
	mi.mesh = MeshBuilder.new().add_box(size.x, size.y, size.z, 1).to_mesh("SM_" + n, false, 6000)
	mi.material_override = mat
	sb.add_child(mi)
	MeshBuilder.auto_collider(sb, mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	parent.add_child(sb)
	return sb

static func _add_cyl(parent: Node3D, n: String, r: float, h: float, pos: Vector3, mat: Material) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.name = n
	sb.position = pos
	var mi := MeshInstance3D.new()
	mi.mesh = MeshBuilder.new().add_cylinder(r, h, 14).to_mesh("SM_" + n, false, 6000)
	mi.material_override = mat
	sb.add_child(mi)
	MeshBuilder.auto_collider(sb, mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	parent.add_child(sb)
	return sb
