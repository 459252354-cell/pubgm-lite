class_name ObjectPool
extends RefCounted

var _pool: Array[Node3D] = []
var _scene: PackedScene
var _parent: Node

func _init(scene: PackedScene, preload_count: int, parent: Node) -> void:
	_scene = scene
	_parent = parent
	for _i in range(preload_count):
		var inst := _scene.instantiate() as Node3D
		inst.hide()
		inst.set_process(false)
		inst.set_physics_process(false)
		_parent.add_child(inst)
		_pool.append(inst)

func dequeue(pos: Vector3, basis: Basis = Basis.IDENTITY) -> Node3D:
	var inst: Node3D = _pool.pop_back() if not _pool.is_empty() else _scene.instantiate() as Node3D
	if inst.get_parent() == null:
		_parent.add_child(inst)
	inst.global_transform = Transform3D(basis, pos)
	inst.show()
	inst.set_process(true)
	inst.set_physics_process(true)
	return inst

func enqueue(inst: Node3D) -> void:
	if inst == null:
		return
	inst.hide()
	inst.set_process(false)
	inst.set_physics_process(false)
	_pool.append(inst)
