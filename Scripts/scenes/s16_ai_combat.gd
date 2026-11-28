extends Node3D

var _bots: Array[AIBotAgent] = []
var _bot_cursor: int = 0
@onready var _info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	var floor_mi := MeshInstance3D.new()
	floor_mi.mesh = MeshBuilder.new().add_plane(60, 60, 4).to_mesh("SM_S16_Ground", false)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = load("res://Generated/Textures/T05_Ground_MudGravel.png")
	fmat.uv1_scale = Vector3(15, 15, 1)
	floor_mi.material_override = fmat
	var sb := StaticBody3D.new()
	sb.add_child(floor_mi)
	MeshBuilder.auto_collider(sb, floor_mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	add_child(sb)

	# Cover walls
	var covers: Array[Vector3] = []
	for x in [-6.0, 0.0, 6.0]:
		var wall := StaticBody3D.new()
		wall.position = Vector3(x, 0.9, -4.0)
		var mi := MeshInstance3D.new()
		mi.mesh = MeshBuilder.new().add_box(2.4, 1.8, 0.4, 1).to_mesh("SM_AICover", false)
		wall.add_child(mi)
		MeshBuilder.auto_collider(wall, mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
		add_child(wall)
		covers.append(Vector3(x, 0, -5.2))

	var player_dummy := Node3D.new()
	player_dummy.position = Vector3(0, 0, 10)
	add_child(player_dummy)

	for i in range(4):
		var bot := AIBotAgent.new()
		bot.name = "Bot_%d" % i
		bot.position = Vector3((i - 1.5) * 4.0, 0, -10.0)
		bot.cover_points = covers
		bot.target_player = player_dummy
		bot.state = AIBotAgent.AIState.COMBAT
		add_child(bot)
		_bots.append(bot)

	_info_label.text = "S16 AI 战斗 | 4人小队分帧AI (每帧最多更新8个) | 掩体寻路 + 开火压枪"

func _physics_process(delta: float) -> void:
	# Frame-sliced AI update: max 8 bots per frame (Chapter 16.5)
	var count := mini(8, _bots.size())
	for _i in range(count):
		_bots[_bot_cursor].tick_ai_sliced(delta)
		_bot_cursor = (_bot_cursor + 1) % _bots.size()

func _on_screenshot_pressed() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("user://s16_check.png")
	print("[S16 Screenshot] Saved user://s16_check.png")
