extends Node3D

@onready var _root: Node3D = $ShowcaseRoot

func _ready() -> void:
	var surfaces := [
		["T04_Grass", "res://Generated/Textures/T04_Ground_Grass.png", "res://Generated/Textures/T04_Ground_Grass_N.png"],
		["T05_Mud", "res://Generated/Textures/T05_Ground_MudGravel.png", "res://Generated/Textures/T05_Ground_MudGravel_N.png"],
		["T06_Concrete", "res://Generated/Textures/T06_Ground_Concrete.png", "res://Generated/Textures/T06_Ground_Concrete_N.png"],
		["T07_Wood", "res://Generated/Textures/T07_Wood_Plank.png", "res://Generated/Textures/T07_Wood_Plank_N.png"],
		["T09_Tile", "res://Generated/Textures/T09_Wall_Tile.png", "res://Generated/Textures/T09_Wall_Tile_N.png"],
	]
	for i in range(surfaces.size()):
		var x_pos := (i - 2) * 3.2
		var plane := MeshInstance3D.new()
		plane.name = surfaces[i][0]
		plane.mesh = MeshBuilder.new().add_plane(2.8, 2.8, 1).to_mesh("SM_S08_" + surfaces[i][0])
		plane.position = Vector3(x_pos, 0, 0)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = load(surfaces[i][1])
		mat.normal_enabled = true
		mat.normal_texture = load(surfaces[i][2])
		mat.uv1_scale = Vector3(2, 2, 1)
		plane.material_override = mat
		_root.add_child(plane)

	var decals := [
		"res://Generated/Textures/T14_Decal_BulletHole.png",
		"res://Generated/Textures/T15_Decal_Blood.png",
		"res://Generated/Textures/T16_Decal_Scorch.png",
		"res://Generated/Textures/T17_Decal_TireTrack.png",
	]
	for i in range(decals.size()):
		var d := Decal.new()
		d.texture_albedo = load(decals[i])
		d.size = Vector3(1.2, 0.5, 1.2)
		d.position = Vector3((i - 1.5) * 3.2, 0.05, 0.0)
		_root.add_child(d)

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s08_check.png")
	print("[S08 Screenshot] Saved user://s08_check.png")
