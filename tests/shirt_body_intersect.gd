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
func cpt(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var ab := b - a; var ac := c - a; var ap := p - a
	var d1 := ab.dot(ap); var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0: return a
	var bp := p - b; var d3 := ab.dot(bp); var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3: return b
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0: return a + ab * (d1 / (d1 - d3))
	var cp := p - c; var d5 := ab.dot(cp); var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6: return c
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0: return a + ac * (d2 / (d2 - d6))
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0: return b + (c - b) * ((d4 - d3) / ((d4 - d3) + (d5 - d6)))
	var den := 1.0 / (va + vb + vc)
	return a + ab * (vb * den) + ac * (vc * den)
func signed(bp: PackedVector3Array, spv: PackedVector3Array, idx: PackedInt32Array) -> PackedFloat32Array:
	var cell := 0.05; var grid := {}
	var nt := idx.size() / 3
	for t in nt:
		var c := (spv[idx[t*3]] + spv[idx[t*3+1]] + spv[idx[t*3+2]]) / 3.0
		var k := Vector3i((c / cell).floor())
		if not grid.has(k): grid[k] = []
		grid[k].append(t)
	var out := PackedFloat32Array(); out.resize(bp.size())
	for i in bp.size():
		var k := Vector3i((bp[i] / cell).floor()); var bd := 1e9; var sg := 0.0
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				for dz in range(-1, 2):
					var kk := k + Vector3i(dx, dy, dz)
					if grid.has(kk):
						for t in grid[kk]:
							var a := spv[idx[t*3]]; var b := spv[idx[t*3+1]]; var c := spv[idx[t*3+2]]
							var q := cpt(bp[i], a, b, c); var d := bp[i].distance_to(q)
							if d < bd:
								bd = d; var n := (b - a).cross(c - a).normalized(); sg = d * (1.0 if (bp[i] - q).dot(n) >= 0.0 else -1.0)
		out[i] = sg if bd < 1e8 else -1.0
	return out
func run():
	var sd := 42117; var ac := 1; var frs := [20, 238, 242, 246]
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(sd)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame; mv.set_physics_process(false)
	var a = mv.rigs[ac]; var sk: Skeleton3D = a.skel
	var bodyi = null; var shirti = null
	for mi in sk.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name) == "Human": bodyi = mi
		if String(mi.name).begins_with("Human_male_casualsuit06") or String(mi.name) == "Human.male_casualsuit06": shirti = mi
	var idx: PackedInt32Array = shirti.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
	var base := PackedFloat32Array()
	for i in 247:
		mv._physics_process(1.0 / 60)
		if i in frs:
			await process_frame
			var sg := signed(skinned(bodyi, sk, 0, a), skinned(shirti, sk, 0, a), idx)
			var bp := skinned(bodyi, sk, 0, a)
			if i == 20: base = sg; print("BASE outside>1mm: ", sg.size() - Array(sg).filter(func(x): return x <= 0.001).size()); continue
			var rows := []
			for v in sg.size():
				if sg[v] > 0.003 and base[v] < 0.0005 and bp[v].y > 1.15: rows.append([sg[v], v])
			rows.sort_custom(func(x, y): return x[0] > y[0])
			var mn := Vector3(1e9, 1e9, 1e9); var mx := -mn; var cnt := {}
			for r in rows:
				mn = mn.min(bp[r[1]]); mx = mx.max(bp[r[1]])
				var bn := vbones(bodyi, sk, 0, r[1]).split(" ")[0]; cnt[bn] = cnt.get(bn, 0) + 1
			print("FRAME ", i, " body verts newly outside shirt >3mm: ", rows.size(), " AABB ", mn.snappedf(0.01), " ", mx.snappedf(0.01), " main bones ", cnt)
			if i == 242 and rows.size() > 0:
				var wv: int = rows[0][1]; var pw := bp[wv]; var sp := skinned(shirti, sk, 0, a)
				print("  SHIRT verts within 5cm of body v=", wv, " body weights ", vbones(bodyi, sk, 0, wv))
				var c := 0
				for j in sp.size():
					if sp[j].distance_to(pw) < 0.05 and c < 14:
						c += 1; print("     sv=", j, " d=", snappedf(sp[j].distance_to(pw) * 1000, 0.1), "mm ", vbones(shirti, sk, 0, j))
			for r in rows.slice(0, 5): print("   ", snappedf(r[0] * 1000, 0.1), "mm v=", r[1], " pos=", bp[r[1]].snappedf(0.01), " ", vbones(bodyi, sk, 0, r[1]))
	quit()
