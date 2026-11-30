extends SceneTree
# Estiramiento de aristas de la malla de ropa respecto a una pose de referencia. Uso: -- seed=42117 actor=1 from=236 to=250 ref=20
func _initialize(): call_deferred("run")
func skinned(mi: MeshInstance3D, sk: Skeleton3D, si: int, rig) -> PackedVector3Array:
	var arr: Array = mi.mesh.surface_get_arrays(si)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var b: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var w: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var per: int = b.size() / v.size()
	var skin: Skin = mi.skin
	var bm: Array = []
	for i in skin.get_bind_count():
		var bone: int = skin.get_bind_bone(i)
		if bone < 0: bone = sk.find_bone(skin.get_bind_name(i))
		bm.append(rig._current_global_pose(bone) * skin.get_bind_pose(i))
	var out := PackedVector3Array(); out.resize(v.size())
	for i in v.size():
		var p := Vector3.ZERO
		for k in per:
			var ww: float = w[i * per + k]
			if ww > 0.0: p += ww * (bm[b[i * per + k]] * v[i])
		out[i] = p
	return out
func vbones(mi: MeshInstance3D, sk: Skeleton3D, si: int, vi: int) -> String:
	var arr: Array = mi.mesh.surface_get_arrays(si)
	var b: PackedInt32Array = arr[Mesh.ARRAY_BONES]; var w: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var per: int = b.size() / (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var out := ""
	for k in per:
		if w[vi * per + k] > 0.05:
			var bone: int = mi.skin.get_bind_bone(b[vi * per + k])
			if bone < 0: bone = sk.find_bone(mi.skin.get_bind_name(b[vi * per + k]))
			out += "%s:%.2f " % [sk.get_bone_name(bone), w[vi * per + k]]
	return out
func vnormals(p: PackedVector3Array, idx: PackedInt32Array) -> PackedVector3Array:
	var n := PackedVector3Array(); n.resize(p.size())
	for t in idx.size() / 3:
		var fn := (p[idx[t*3+1]] - p[idx[t*3]]).cross(p[idx[t*3+2]] - p[idx[t*3]])
		for e in 3: n[idx[t*3+e]] += fn
	for i in n.size(): n[i] = n[i].normalized()
	return n
func run():
	var sd := 42117; var ac := 1
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(sd)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame; mv.set_physics_process(false)
	var a = mv.rigs[ac]; var sk: Skeleton3D = a.skel
	var bodyi = null; var shirti = null
	for mi in sk.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name) == "Human": bodyi = mi
		if String(mi.name).begins_with("Human_male_casualsuit06"): shirti = mi
	for i in 21: mv._physics_process(1.0 / 60)
	await process_frame
	var bp := skinned(bodyi, sk, 0, a); var sp := skinned(shirti, sk, 0, a)
	var bidx: PackedInt32Array = bodyi.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var sidx: PackedInt32Array = shirti.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var bn := vnormals(bp, bidx); var sn := vnormals(sp, sidx)
	var cell := 0.03; var grid := {}
	for i in bp.size():
		var k := Vector3i((bp[i] / cell).floor())
		if not grid.has(k): grid[k] = []
		grid[k].append(i)
	var map := []; var changed := 0; var nomatch := 0
	var sarr: Array = shirti.mesh.surface_get_arrays(0)
	for j in sp.size():
		var k := Vector3i((sp[j] / cell).floor()); var best := -1; var bd := 1e9
		for rad in [1, 2]:
			for dx in range(-rad, rad + 1):
				for dy in range(-rad, rad + 1):
					for dz in range(-rad, rad + 1):
						var kk := k + Vector3i(dx, dy, dz)
						if grid.has(kk):
							for i in grid[kk]:
								if bn[i].dot(sn[j]) < 0.5: continue
								var d := sp[j].distance_to(bp[i])
								if d < bd: bd = d; best = i
			if best >= 0: break
		if best < 0: nomatch += 1; best = -1
		map.append(best)
	var f := FileAccess.open("/tmp/map_shirt_body.json", FileAccess.WRITE); var sv: PackedVector3Array = shirti.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var bv: PackedVector3Array = bodyi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var outm := []
	for j2 in map.size():
		if map[j2] >= 0: outm.append([sv[j2].x, sv[j2].y, sv[j2].z, bv[map[j2]].x, bv[map[j2]].y, bv[map[j2]].z])
	f.store_string(JSON.stringify(outm)); f.close()
	print("MAPPED ", map.size(), " sin pareja ", nomatch)
	quit()
