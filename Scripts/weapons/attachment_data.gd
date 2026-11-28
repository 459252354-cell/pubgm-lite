class_name AttachmentData
extends Resource

enum SlotType { MUZZLE, GRIP, MAG, STOCK, SCOPE, LASER }

@export var id: String = ""
@export var display_name: String = ""
@export var slot: int = SlotType.MUZZLE
@export var modifiers: Dictionary = {}
@export var install_duration: float = 0.3

static func create_preset(preset_id: String) -> AttachmentData:
	var a := AttachmentData.new()
	a.id = preset_id
	match preset_id:
		"muzzle_suppressor":
			a.display_name = "步枪消音器"
			a.slot = SlotType.MUZZLE
			a.modifiers = {"hear_dist_mult": 0.5, "damage_mult": 0.95, "hide_minimap_flash": true}
		"muzzle_compensator":
			a.display_name = "步枪补偿器"
			a.slot = SlotType.MUZZLE
			a.modifiers = {"vert_recoil_mult": 0.85, "horiz_recoil_mult": 0.90}
		"grip_vertical":
			a.display_name = "垂直握把"
			a.slot = SlotType.GRIP
			a.modifiers = {"vert_recoil_mult": 0.80}
		"grip_angled":
			a.display_name = "直角前握把"
			a.slot = SlotType.GRIP
			a.modifiers = {"horiz_recoil_mult": 0.75, "vert_recoil_mult": 1.05}
		"mag_ext_quick":
			a.display_name = "快速扩容弹匣"
			a.slot = SlotType.MAG
			a.modifiers = {"mag_bonus": 10, "reload_mult": 0.75}
		"scope_4x":
			a.display_name = "4倍镜"
			a.slot = SlotType.SCOPE
			a.modifiers = {"ads_fov": 40.0}
		"scope_reddot":
			a.display_name = "红点瞄准镜"
			a.slot = SlotType.SCOPE
			a.modifiers = {"ads_fov": 55.0}
		"laser_green":
			a.display_name = "绿激光指示器"
			a.slot = SlotType.LASER
			a.modifiers = {"hip_spread_mult": 0.80}
	return a
