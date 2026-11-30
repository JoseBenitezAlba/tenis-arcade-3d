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
func run():
	var sd := 42117; var ac := 1; var f0 := 236; var f1 := 250; var fr := 20
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed="): sd = int(arg.substr(5))
		if arg.begins_with("actor="): ac = int(arg.substr(6))
		if arg.begins_with("from="): f0 = int(arg.substr(5))
		if arg.begins_with("to="): f1 = int(arg.substr(3))
		if arg.begins_with("ref="): fr = int(arg.substr(4))
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(sd)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame; mv.set_physics_process(false)
	var a = mv.rigs[ac]; var sk: Skeleton3D = a.skel
	var meshes: Array = sk.find_children("*", "MeshInstance3D", true, false)
	var refp := {}
	var tris := {}
	for i in f1 + 1:
		mv._physics_process(1.0 / 60)
		if i == fr or i >= f0:
			await process_frame
			for mi in meshes:
				if mi.mesh == null or mi.skin == null: continue
				for si in mi.mesh.get_surface_count():
					var key := "%s/%d" % [mi.name, si]
					var sp := skinned(mi, sk, si, a)
					if i == fr:
						refp[key] = sp
						var idx: PackedInt32Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_INDEX]
						tris[key] = idx
					elif refp.has(key):
						var idx: PackedInt32Array = tris[key]; var rp: PackedVector3Array = refp[key]
						var worst := 0.0; var wv := -1
						for t in idx.size() / 3:
							for e in 3:
								var p: int = idx[t * 3 + e]; var q: int = idx[t * 3 + (e + 1) % 3]
								var l0 := rp[p].distance_to(rp[q])
								if l0 < 0.002: continue
								var r := sp[p].distance_to(sp[q]) / l0
								if r > worst: worst = r; wv = p
								if r > 3.0 and i == 242 and String(mi.name) == "Human_male_casualsuit06": print("EDGE ", snappedf(r, 0.1), " rest=", rp[p].snappedf(0.01), " ", rp[q].snappedf(0.01), " bones=", vbones(mi, sk, si, p), "| ", vbones(mi, sk, si, q))
						if i == 242 and (String(mi.name) == "Human_male_casualsuit06" or String(mi.name) == "Human"):
							var emap := {}
							for t in idx.size() / 3:
								for e in 3:
									var u: int = idx[t * 3 + e]; var v: int = idx[t * 3 + (e + 1) % 3]
									var k := Vector2i(mini(u, v), maxi(u, v))
									if not emap.has(k): emap[k] = []
									emap[k].append(t)
							# pliegues locales: el angulo entre triangulos vecinos pasa de suave (<40 grados) a plegado (>100)
							var folds := 0; var bb := {}
							for k in emap:
								var tl: Array = emap[k]
								if tl.size() != 2: continue
								var ns: Array = []
								for src_p in [rp, sp]:
									var nn: Array = []
									for t in tl:
										var a0: int = idx[t * 3]; var b0: int = idx[t * 3 + 1]; var c0: int = idx[t * 3 + 2]
										nn.append((src_p[b0] - src_p[a0]).cross(src_p[c0] - src_p[a0]).normalized())
									ns.append(rad_to_deg(acos(clampf((nn[0] as Vector3).dot(nn[1]), -1.0, 1.0))))
								if ns[0] < 40.0 and ns[1] > 100.0:
									folds += 1
									var q: Vector3 = (rp[k.x] + rp[k.y]) / 2.0
									var kk := Vector3(snappedf(q.x, 0.05), snappedf(q.y, 0.05), snappedf(q.z, 0.05))
									bb[kk] = bb.get(kk, 0) + 1
							print("FOLDS ", mi.name, " aristas plegadas=", folds, " de ", emap.size(), " ", bb)
						if worst > 1.8: print("STRETCH f=", i, " ", key, " mat=", mi.mesh.surface_get_material(si).resource_name if mi.mesh.surface_get_material(si) else "-", " max_ratio=", snappedf(worst, 0.01), " vtx=", wv, " bones=", vbones(mi, sk, si, wv))
	print("DONE")
	quit()
