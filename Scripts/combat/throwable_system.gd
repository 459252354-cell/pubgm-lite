class_name ThrowableSystem
extends Node3D

enum Kind { FRAG, MOLOTOV, FLASHBANG, SMOKE, GAS }

static func predict_trajectory(origin: Vector3, velocity: Vector3, world: World3D) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var pos := origin
	var vel := velocity
	var ray := PhysicsRayQueryParameters3D.new()
	for i in range(30): # 3s at 0.1s step (Chapter 13.1)
		pts.append(pos)
		vel.y -= 9.8 * 0.1
		var next := pos + vel * 0.1
		ray.from = pos
		ray.to = next
		var hit := world.direct_space_state.intersect_ray(ray)
		if not hit.is_empty():
			pts.append(hit["position"])
			break
		pos = next
	return pts

static func spawn_throwable(parent: Node, kind: int, origin: Vector3, velocity: Vector3) -> RigidBody3D:
	var rb := RigidBody3D.new()
	rb.position = origin
	var mi := MeshInstance3D.new()
	mi.mesh = MeshBuilder.new().add_cylinder(0.05, 0.12, 8).to_mesh("SM_Throw", false)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.35, 0.20) if kind == Kind.FRAG else Color(0.55, 0.58, 0.60)
	mi.material_override = mat
	rb.add_child(mi)
	MeshBuilder.auto_collider(rb, mi.mesh.get_aabb(), MeshBuilder.ColliderKind.BOX)
	parent.add_child(rb)
	rb.linear_velocity = velocity

	var fuse := 3.0 if kind in [Kind.FRAG, Kind.FLASHBANG] else 1.5
	parent.get_tree().create_timer(fuse).timeout.connect(func():
		if not is_instance_valid(rb): return
		_detonate(parent, kind, rb.global_position)
		rb.queue_free()
	)
	return rb

static func _detonate(parent: Node, kind: int, pos: Vector3) -> void:
	match kind:
		Kind.FRAG:
			var scorch := Decal.new()
			scorch.texture_albedo = load("res://Generated/Textures/T16_Decal_Scorch.png")
			scorch.size = Vector3(3.5, 0.8, 3.5)
			scorch.global_position = Vector3(pos.x, 0.05, pos.z)
			parent.add_child(scorch)
			if OS.has_feature("mobile"): Input.vibrate_handheld(200)
			print("[Throwable] FRAG detonated at %s (Radius 5m, Center 100 -> Edge 20)" % str(pos))
		Kind.SMOKE:
			var smoke_tex: Texture2D = load("res://Generated/Textures/T22_VFX_Smoke.png")
			var smat := StandardMaterial3D.new()
			smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			smat.albedo_texture = smoke_tex
			smat.albedo_color = Color(0.9, 0.92, 0.95, 0.8)
			var smoke_root := Node3D.new()
			smoke_root.global_position = pos + Vector3(0, 1.5, 0)
			for i in range(6):
				var bb := MeshInstance3D.new()
				bb.mesh = MeshBuilder.new().add_billboard(4.2, 4.2).to_mesh("SM_SmokeBB", false)
				bb.position = Vector3(randf_range(-1.2, 1.2), randf_range(-0.4, 1.2), randf_range(-1.2, 1.2))
				bb.material_override = smat
				smoke_root.add_child(bb)
			parent.add_child(smoke_root)
			parent.get_tree().create_timer(15.0).timeout.connect(func():
				if is_instance_valid(smoke_root): smoke_root.queue_free()
			)
