extends Node

const MAP_SIZE := 8000.0
const RES := 2048
const SEA_LEVEL := -2.0

var _img: Image
var _ready_exr: bool = false
var _noise: FastNoiseLite
var _mask: FastNoiseLite

func _ready() -> void:
	var path := "res://island/db/heightmap.exr"
	if ResourceLoader.exists(path):
		_img = Image.load_from_file(path)
		_ready_exr = (_img != null)
	if not _ready_exr:
		_noise = FastNoiseLite.new(); _noise.seed = 20261129; _noise.fractal_octaves = 6; _noise.fractal_gain = 0.5; _noise.fractal_lacunarity = 2.1
		_mask = FastNoiseLite.new(); _mask.seed = 8877; _mask.fractal_octaves = 3; _mask.fractal_gain = 0.55

func height_at(pos: Vector3) -> float:
	var u := (pos.x + MAP_SIZE * 0.5) / MAP_SIZE
	var v := (pos.z + MAP_SIZE * 0.5) / MAP_SIZE
	if u < 0.0 or u > 1.0 or v < 0.0 or v > 1.0:
		return -50.0
	if _ready_exr:
		var fx := u * (RES - 1); var fy := v * (RES - 1)
		var x0 := int(floor(fx)); var y0 := int(floor(fy))
		var x1 := clampi(x0 + 1, 0, RES - 1); var y1 := clampi(y0 + 1, 0, RES - 1)
		var tx := fx - x0; var ty := fy - y0
		return lerpf(lerpf(_img.get_pixel(x0, y0).r, _img.get_pixel(x1, y0).r, tx), lerpf(_img.get_pixel(x0, y1).r, _img.get_pixel(x1, y1).r, tx), ty)
	# Deterministic runtime noise fallback matching Chapter 15.1 formula
	var nx := u * 12.0; var ny := v * 12.0
	var base := _noise.get_noise_2d(nx, ny)
	var m := clampf((_mask.get_noise_2d(nx * 0.35, ny * 0.35) - 0.15) * 2.4, 0.0, 1.0)
	var h := base * (18.0 + m * 95.0)
	var dx := (u - 0.5) * 2.0; var dy := (v - 0.5) * 2.0
	var dist := sqrt(dx * dx + dy * dy)
	var falloff := clampf(1.0 - pow(dist / 0.98, 3.2), 0.0, 1.0)
	h = h * falloff + (falloff - 1.0) * 26.0
	if h > SEA_LEVEL and h < SEA_LEVEL + 6.0:
		h = SEA_LEVEL + pow((h - SEA_LEVEL) / 6.0, 1.6) * 6.0
	return h

func is_land(pos: Vector3) -> bool:
	return height_at(pos) > 0.0

func snap_to_ground(node: Node3D, extra: float = 0.0) -> void:
	var p := node.global_position
	p.y = height_at(p) + extra
	node.global_position = p
