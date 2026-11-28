class_name WeaponCatalog
extends RefCounted

static func get_all_weapons() -> Array[Dictionary]:
	return [
		# 1. Assault Rifles (10)
		{"id":"akm","name":"AKM","cat":"AR","dmg":47,"rpm":600,"vel":715,"mag":30,"reload":2.4,"style":"wood_ak","color":Color(0.22,0.22,0.24)},
		{"id":"m416","name":"M416","cat":"AR","dmg":41,"rpm":750,"vel":880,"mag":30,"reload":2.1,"style":"ar_rail","color":Color(0.18,0.19,0.21)},
		{"id":"scar_l","name":"SCAR-L","cat":"AR","dmg":43,"rpm":700,"vel":850,"mag":30,"reload":2.2,"style":"ar_fold","color":Color(0.68,0.58,0.42)},
		{"id":"m762","name":"M762","cat":"AR","dmg":46,"rpm":720,"vel":730,"mag":30,"reload":2.3,"style":"ak_short","color":Color(0.16,0.16,0.18)},
		{"id":"qbz95","name":"QBZ95","cat":"AR","dmg":44,"rpm":730,"vel":840,"mag":30,"reload":2.2,"style":"bullpup","color":Color(0.24,0.28,0.22)},
		{"id":"groza","name":"Groza","cat":"AR","dmg":49,"rpm":700,"vel":720,"mag":30,"reload":2.5,"style":"bullpup_short","color":Color(0.20,0.20,0.22)},
		{"id":"mk47","name":"Mk47","cat":"AR","dmg":52,"rpm":600,"vel":700,"mag":20,"reload":2.4,"style":"ar_rail","color":Color(0.25,0.25,0.27)},
		{"id":"aug","name":"AUG","cat":"AR","dmg":40,"rpm":720,"vel":860,"mag":30,"reload":2.1,"style":"bullpup","color":Color(0.32,0.36,0.26)},
		{"id":"ace32","name":"ACE32","cat":"AR","dmg":45,"rpm":680,"vel":720,"mag":30,"reload":2.3,"style":"ar_rail","color":Color(0.18,0.18,0.20)},
		{"id":"m16a4","name":"M16A4","cat":"AR","dmg":43,"rpm":800,"vel":900,"mag":30,"reload":2.2,"style":"carry_handle","color":Color(0.15,0.15,0.17)},
		# 2. DMR (5)
		{"id":"mk14","name":"Mk14","cat":"DMR","dmg":62,"rpm":200,"vel":840,"mag":20,"reload":3.2,"style":"long_dmr","color":Color(0.28,0.26,0.22)},
		{"id":"slr","name":"SLR","cat":"DMR","dmg":58,"rpm":240,"vel":830,"mag":10,"reload":3.0,"style":"long_dmr","color":Color(0.20,0.20,0.22)},
		{"id":"sks","name":"SKS","cat":"DMR","dmg":53,"rpm":260,"vel":800,"mag":10,"reload":2.8,"style":"wood_rifle","color":Color(0.45,0.28,0.16)},
		{"id":"mini14","name":"Mini14","cat":"DMR","dmg":46,"rpm":300,"vel":880,"mag":20,"reload":2.6,"style":"long_dmr","color":Color(0.35,0.36,0.38)},
		{"id":"vss","name":"VSS","cat":"DMR","dmg":41,"rpm":900,"vel":820,"mag":10,"reload":2.8,"style":"vss_int","color":Color(0.22,0.22,0.24)},
		# 3. Sniper (6)
		{"id":"awm","name":"AWM","cat":"SR","dmg":132,"rpm":40,"vel":945,"mag":5,"reload":4.5,"style":"sniper_heavy","color":Color(0.24,0.36,0.22)},
		{"id":"kar98k","name":"Kar98k","cat":"SR","dmg":79,"rpm":60,"vel":850,"mag":5,"reload":3.5,"style":"wood_rifle","color":Color(0.48,0.30,0.18)},
		{"id":"m24","name":"M24","cat":"SR","dmg":88,"rpm":50,"vel":860,"mag":5,"reload":3.6,"style":"sniper_heavy","color":Color(0.38,0.36,0.30)},
		{"id":"svd","name":"SVD","cat":"SR","dmg":72,"rpm":80,"vel":830,"mag":10,"reload":3.5,"style":"wood_ak","color":Color(0.42,0.26,0.16)},
		{"id":"amr","name":"AMR","cat":"SR","dmg":120,"rpm":45,"vel":850,"mag":5,"reload":4.8,"style":"sniper_amr","color":Color(0.26,0.24,0.22)},
		{"id":"win94","name":"Win94","cat":"SR","dmg":66,"rpm":40,"vel":760,"mag":8,"reload":4.0,"style":"wood_rifle","color":Color(0.46,0.28,0.16)},
		# 4. SMG (7)
		{"id":"uzi","name":"UZI","cat":"SMG","dmg":26,"rpm":1200,"vel":400,"mag":25,"reload":1.8,"style":"smg_compact","color":Color(0.18,0.18,0.20)},
		{"id":"vector","name":"Vector","cat":"SMG","dmg":31,"rpm":1100,"vel":420,"mag":19,"reload":1.7,"style":"smg_box","color":Color(0.22,0.22,0.24)},
		{"id":"ump45","name":"UMP45","cat":"SMG","dmg":41,"rpm":850,"vel":400,"mag":25,"reload":1.9,"style":"smg_box","color":Color(0.16,0.17,0.19)},
		{"id":"p90","name":"P90","cat":"SMG","dmg":26,"rpm":900,"vel":430,"mag":50,"reload":2.4,"style":"smg_p90","color":Color(0.25,0.24,0.22)},
		{"id":"mp5k","name":"MP5K","cat":"SMG","dmg":33,"rpm":900,"vel":400,"mag":30,"reload":1.9,"style":"smg_compact","color":Color(0.18,0.18,0.20)},
		{"id":"tommy","name":"TommyGun","cat":"SMG","dmg":40,"rpm":700,"vel":380,"mag":50,"reload":2.2,"style":"smg_drum","color":Color(0.45,0.28,0.16)},
		{"id":"pp19","name":"PP-19","cat":"SMG","dmg":28,"rpm":1100,"vel":420,"mag":53,"reload":2.3,"style":"smg_helical","color":Color(0.20,0.20,0.22)},
		# 5. Shotgun (5)
		{"id":"s686","name":"S686","cat":"SG","dmg":198,"rpm":120,"vel":380,"mag":2,"reload":2.6,"style":"wood_rifle","color":Color(0.46,0.28,0.16)},
		{"id":"s1897","name":"S1897","cat":"SG","dmg":216,"rpm":60,"vel":380,"mag":5,"reload":3.2,"style":"wood_rifle","color":Color(0.40,0.25,0.15)},
		{"id":"s12k","name":"S12K","cat":"SG","dmg":180,"rpm":180,"vel":370,"mag":5,"reload":2.8,"style":"ar_rail","color":Color(0.18,0.18,0.20)},
		{"id":"dbs","name":"DBS","cat":"SG","dmg":207,"rpm":120,"vel":380,"mag":14,"reload":3.0,"style":"bullpup_short","color":Color(0.20,0.22,0.24)},
		{"id":"m590","name":"M590","cat":"SG","dmg":152,"rpm":70,"vel":380,"mag":7,"reload":2.7,"style":"long_dmr","color":Color(0.20,0.20,0.22)},
		# 6. LMG (4)
		{"id":"m249","name":"M249","cat":"LMG","dmg":45,"rpm":750,"vel":850,"mag":100,"reload":5.5,"style":"lmg_box","color":Color(0.22,0.24,0.20)},
		{"id":"dp28","name":"DP-28","cat":"LMG","dmg":51,"rpm":600,"vel":780,"mag":47,"reload":4.8,"style":"lmg_pan","color":Color(0.32,0.24,0.18)},
		{"id":"mg3","name":"MG3","cat":"LMG","dmg":45,"rpm":900,"vel":830,"mag":75,"reload":5.2,"style":"lmg_box","color":Color(0.18,0.18,0.20)},
		{"id":"m60","name":"M60","cat":"LMG","dmg":55,"rpm":700,"vel":790,"mag":100,"reload":5.2,"style":"lmg_box","color":Color(0.24,0.24,0.22)},
		# 7. Pistols (6)
		{"id":"p92","name":"P92","cat":"Pistol","dmg":35,"rpm":400,"vel":380,"mag":15,"reload":1.6,"style":"pistol","color":Color(0.18,0.18,0.20)},
		{"id":"p18c","name":"P18C","cat":"Pistol","dmg":30,"rpm":900,"vel":370,"mag":17,"reload":1.7,"style":"pistol","color":Color(0.22,0.22,0.24)},
		{"id":"r45","name":"R45","cat":"Pistol","dmg":34,"rpm":700,"vel":330,"mag":8,"reload":1.6,"style":"revolver","color":Color(0.38,0.38,0.40)},
		{"id":"m1873","name":"M1873","cat":"Pistol","dmg":55,"rpm":200,"vel":380,"mag":6,"reload":2.2,"style":"revolver","color":Color(0.42,0.34,0.24)},
		{"id":"deagle","name":"Deagle","cat":"Pistol","dmg":60,"rpm":200,"vel":420,"mag":7,"reload":2.4,"style":"pistol_heavy","color":Color(0.55,0.56,0.58)},
		{"id":"dual_beretta","name":"DualBerettas","cat":"Pistol","dmg":40,"rpm":1000,"vel":380,"mag":30,"reload":2.2,"style":"pistol","color":Color(0.24,0.24,0.26)},
		# 8. Special & Melee (8)
		{"id":"crossbow","name":"Crossbow","cat":"Special","dmg":105,"rpm":40,"vel":200,"mag":1,"reload":2.0,"style":"crossbow","color":Color(0.28,0.24,0.20)},
		{"id":"bow","name":"Bow","cat":"Special","dmg":90,"rpm":50,"vel":160,"mag":1,"reload":1.5,"style":"bow","color":Color(0.38,0.26,0.16)},
		{"id":"rpg7","name":"RPG-7","cat":"Special","dmg":150,"rpm":20,"vel":250,"mag":1,"reload":4.0,"style":"rpg","color":Color(0.26,0.32,0.20)},
		{"id":"gl","name":"GrenadeLauncher","cat":"Special","dmg":120,"rpm":60,"vel":180,"mag":6,"reload":4.5,"style":"lmg_pan","color":Color(0.20,0.20,0.22)},
		{"id":"pan","name":"Pan","cat":"Melee","dmg":80,"rpm":120,"vel":0,"mag":0,"reload":0.0,"style":"pan","color":Color(0.12,0.12,0.13)},
		{"id":"machete","name":"Machete","cat":"Melee","dmg":60,"rpm":140,"vel":0,"mag":0,"reload":0.0,"style":"blade","color":Color(0.45,0.46,0.48)},
		{"id":"crowbar","name":"Crowbar","cat":"Melee","dmg":55,"rpm":140,"vel":0,"mag":0,"reload":0.0,"style":"crowbar","color":Color(0.55,0.16,0.16)},
		{"id":"flare","name":"FlareGun","cat":"Special","dmg":0,"rpm":30,"vel":200,"mag":1,"reload":2.5,"style":"pistol_heavy","color":Color(0.75,0.22,0.16)},
	]
