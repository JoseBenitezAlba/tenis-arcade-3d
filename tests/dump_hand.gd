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
	print("HAND ", sk.get_bone_name(h), " fc=", a._fist_center_hand, " gy=", a.grip_basis.y)
	var inv := (sk.get_bone_global_pose(h)).affine_inverse()
	for n in ["Index1_R","Index2_R","Index3_R","Index4_R","Middle1_R","Middle2_R","Middle3_R","Middle4_R","Pinky1_R","Pinky3_R","Thumb1_R","Thumb2_R"]:
		var b := sk.find_bone(n)
		if b >= 0: print("B ", n, " ", inv * sk.get_bone_global_pose(b).origin, " scale_unit")
	print("CS ", a.CHAR_SCALE, " skelscale ", sk.global_transform.basis.get_scale())
	quit()
