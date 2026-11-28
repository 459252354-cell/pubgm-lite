class_name WeaponController
extends Node3D

@export var base_data: WeaponData
var current_ammo: int = 30
var is_reloading: bool = false
var is_switching: bool = false

# Computed stats (rebuilt in real time on attachment change, no stale cache)
var computed_stats: Dictionary = {}
var equipped_attachments: Dictionary = {} # SlotType -> AttachmentData
var _attachment_nodes: Dictionary = {}

var _visual_root: Node3D
var _attach_root: Node3D
var _mag_node: Node3D
var _charging_handle_node: Node3D
var _base_pos: Vector3 = Vector3.ZERO

func bind_weapon(built: Dictionary, data: WeaponData) -> void:
	base_data = data
	_visual_root = built["visual"]
	_attach_root = built["attach"]
	_mag_node = _visual_root.get_node_or_null("09_SquareMag")
	_charging_handle_node = _visual_root.get_node_or_null("07_ChargingHandle")
	_base_pos = position
	current_ammo = base_data.mag_size
	rebuild_stats()

func equip_attachment(att: AttachmentData) -> void:
	if att == null or _attach_root == null:
		return
	var slot_name := _slot_to_socket_name(att.slot)
	if _attachment_nodes.has(att.slot):
		var old_node: Node = _attachment_nodes[att.slot]
		if is_instance_valid(old_node): old_node.queue_free()

	equipped_attachments[att.slot] = att
	var socket := _attach_root.get_node_or_null(slot_name)
	if socket != null:
		var mesh_node := M416Builder.build_attachment_mesh(att.id)
		mesh_node.scale = Vector3.ONE * 0.1
		socket.add_child(mesh_node)
		_attachment_nodes[att.slot] = mesh_node
		# 0.3s install animation (Chapter 8.7)
		var tw := create_tween()
		tw.tween_property(mesh_node, "scale", Vector3.ONE, att.install_duration).set_trans(Tween.TRANS_BACK)

	rebuild_stats()

func rebuild_stats() -> void:
	if base_data == null:
		return
	computed_stats = {
		"damage": base_data.damage,
		"mag_size": base_data.mag_size,
		"reload_empty": base_data.reload_empty,
		"reload_tactical": base_data.reload_tactical,
		"vert_recoil": base_data.vert_recoil,
		"horiz_recoil": base_data.horiz_recoil,
		"hip_spread": base_data.base_spread,
		"hear_dist": 100.0,
		"ads_fov": 55.0,
	}
	for att in equipped_attachments.values():
		var m: Dictionary = att.modifiers
		if m.has("damage_mult"): computed_stats["damage"] *= m["damage_mult"]
		if m.has("vert_recoil_mult"): computed_stats["vert_recoil"] *= m["vert_recoil_mult"]
		if m.has("horiz_recoil_mult"): computed_stats["horiz_recoil"] *= m["horiz_recoil_mult"]
		if m.has("mag_bonus"): computed_stats["mag_size"] += m["mag_bonus"]
		if m.has("reload_mult"):
			computed_stats["reload_empty"] *= m["reload_mult"]
			computed_stats["reload_tactical"] *= m["reload_mult"]
		if m.has("hear_dist_mult"): computed_stats["hear_dist"] *= m["hear_dist_mult"]
		if m.has("hip_spread_mult"): computed_stats["hip_spread"] *= m["hip_spread_mult"]
		if m.has("ads_fov"): computed_stats["ads_fov"] = m["ads_fov"]

func start_reload(is_empty: bool) -> void:
	if is_reloading or is_switching or _visual_root == null:
		return
	is_reloading = true
	var dur: float = computed_stats["reload_empty"] if is_empty else computed_stats["reload_tactical"]

	# Drop old mag RigidBody3D with impulse (0.6, 1.2, 0.3), recycle after 0.8s (Chapter 9.3)
	if _mag_node != null:
		_spawn_dropped_mag(_mag_node.global_transform)
		_mag_node.visible = false

	# Tilt gun 12 deg, re-attach mag, pull charging handle 0.03m only on empty reload
	var tw := create_tween()
	tw.tween_property(_visual_root, "rotation_degrees:z", 12.0, 0.25)
	tw.tween_callback(func():
		if _mag_node != null:
			_mag_node.position.y -= 0.12
			_mag_node.visible = true
			var mag_tw := create_tween()
			mag_tw.tween_property(_mag_node, "position:y", 0.025, 0.25)
	)
	tw.tween_interval(maxf(0.1, dur - 0.8))
	if is_empty and _charging_handle_node != null:
		var orig_z := _charging_handle_node.position.z
		tw.tween_property(_charging_handle_node, "position:z", orig_z + 0.03, 0.12)
		tw.tween_property(_charging_handle_node, "position:z", orig_z, 0.12)
	tw.tween_property(_visual_root, "rotation_degrees:z", 0.0, 0.2)
	tw.tween_callback(func():
		current_ammo = computed_stats["mag_size"]
		is_reloading = false
	)

func start_switch_weapon() -> void:
	if is_switching or _visual_root == null:
		return
	is_switching = true
	is_reloading = false
	# Chapter 9.4: old gun drops Y-0.15, rotX +20 deg in 0.2s; new gun raises in 0.25s
	var tw := create_tween()
	tw.tween_property(_visual_root, "position:y", -0.15, 0.2)
	tw.parallel().tween_property(_visual_root, "rotation_degrees:x", 20.0, 0.2)
	tw.tween_property(_visual_root, "position:y", 0.0, 0.25)
	tw.parallel().tween_property(_visual_root, "rotation_degrees:x", 0.0, 0.25)
	tw.tween_callback(func(): is_switching = false)

func _spawn_dropped_mag(xform: Transform3D) -> void:
	var rb := RigidBody3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = MeshBuilder.new().add_box(0.026, 0.15, 0.064, 1).to_mesh("SM_DroppedMag", false)
	rb.add_child(mi)
	MeshBuilder.auto_collider(rb, mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	get_tree().current_scene.add_child(rb)
	rb.global_transform = xform
	rb.apply_central_impulse(Vector3(0.6, 1.2, 0.3))
	get_tree().create_timer(0.8).timeout.connect(func():
		if is_instance_valid(rb): rb.queue_free()
	)

func _slot_to_socket_name(slot: int) -> String:
	match slot:
		AttachmentData.SlotType.MUZZLE: return "Muzzle"
		AttachmentData.SlotType.GRIP: return "Foregrip"
		AttachmentData.SlotType.MAG: return "Mag"
		AttachmentData.SlotType.STOCK: return "Stock"
		AttachmentData.SlotType.SCOPE: return "Scope"
		AttachmentData.SlotType.LASER: return "Laser"
	return "Muzzle"
