class_name RoadNetwork
extends RefCounted

static func build_network() -> Array:
	var names_ := IslandRegions.region_names()
	var in_tree := [names_[0]]
	var edges: Array = []
	while in_tree.size() < names_.size():
		var best := {"d": 1e20, "a": "", "b": ""}
		for a in in_tree:
			var pa: Vector2 = IslandRegions.REGIONS[a]["pos"]
			for b in names_:
				if a == b or in_tree.has(b): continue
				var pb: Vector2 = IslandRegions.REGIONS[b]["pos"]
				var dd := pa.distance_to(pb)
				if dd < float(best["d"]):
					best = {"d": dd, "a": a, "b": b}
		in_tree.append(best["b"])
		edges.append([best["a"], best["b"]])
	return edges
