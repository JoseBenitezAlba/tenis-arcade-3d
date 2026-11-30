extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame
	var a = mv.rigs[0]; var sk: Skeleton3D = a.skel
	for i in 8: mv._physics_process(1.0/60)
	await process_frame
	a._real_grip()
	var h: int = a.racket_hand_idx
	var inv := (sk.get_bone_global_pose(h)).affine_inverse()
	var pts := {}
	for n in ["Index2_R","Index3_R","Middle2_R","Middle3_R","Ring2_R","Ring3_R","Pinky2_R","Pinky3_R","Thumb2_R"]:
		pts[n] = inv * sk.get_bone_global_pose(sk.find_bone(n)).origin
	var axes := [Vector3(-0.288,0.378,-0.879), Vector3(-0.462,0.261,-0.847), Vector3(-0.1,0.48,-0.87), Vector3(-0.2,0.6,-0.77)]
	for ax in axes:
		var d: Vector3 = ax.normalized(); var best := 1e9; var bc := Vector3.ZERO
		for x in range(-100, -20, 4):
			for y in range(40, 130, 4):
				for z in range(-70, 20, 4):
					var c := Vector3(x, y, z) * 0.001
					var cost := 0.0
					for n in pts:
						var v: Vector3 = pts[n] - c; var pp: Vector3 = v - d * v.dot(d)
						var w := 1.0 if n != "Thumb2_R" else 0.5
						cost += w * pow(pp.length() - 0.021, 2)
					if cost < best: best = cost; bc = c
		print("AXFIT ", ax, " best_c=", bc, " rms_cm=", sqrt(best / 8.5) * 100)
	quit()
