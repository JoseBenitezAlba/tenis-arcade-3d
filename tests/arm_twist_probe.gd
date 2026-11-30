extends SceneTree
# Giro de los huesos del hombro respecto a la pose de reposo, por frame. Uso: -- seed=42117 actor=1 from=230 to=248
func _initialize(): call_deferred("run")
func run():
	var sd := 42117; var ac := 1; var f0 := 230; var f1 := 248
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed="): sd = int(arg.substr(5))
		if arg.begins_with("actor="): ac = int(arg.substr(6))
		if arg.begins_with("from="): f0 = int(arg.substr(5))
		if arg.begins_with("to="): f1 = int(arg.substr(3))
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(sd)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame; mv.set_physics_process(false)
	var sk: Skeleton3D = mv.rigs[ac].skel
	var names := ["Shoulder_R", "UpperArm_R", "LowerArm_R", "Shoulder_L", "UpperArm_L", "LowerArm_L"]
	for i in f1 + 1:
		mv._physics_process(1.0 / 60)
		if i >= f0:
			await process_frame
			var s := "f=%d " % i
			for n in names:
				var b := sk.find_bone(n)
				var d := sk.get_bone_pose_rotation(b) .angle_to(sk.get_bone_rest(b).basis.get_rotation_quaternion())
				s += "%s=%.0f " % [n, rad_to_deg(d)]
			var ua := sk.get_bone_global_pose(sk.find_bone("UpperArm_R")).origin
			var el := sk.get_bone_global_pose(sk.find_bone("LowerArm_R")).origin
			var ch := sk.get_bone_global_pose(sk.find_bone("Chest")).origin
			s += "elbow-chest=%.2f,%.2f,%.2f" % [(el-ch).x,(el-ch).y,(el-ch).z]
			var tr: Transform3D = sk.get_bone_global_pose(sk.find_bone("Chest")).affine_inverse()
			for n in ["LowerArm_L", "Wrist_L", "LowerArm_R", "Wrist_R"]:
				var q: Vector3 = tr * sk.get_bone_global_pose(sk.find_bone(n)).origin
				s += " %s=(%.2f,%.2f,%.2f)" % [n, q.x, q.y, q.z]
			for n in ["UpperArm_L", "UpperArm_R"]:
				var b := sk.find_bone(n)
				var dq: Quaternion = sk.get_bone_rest(b).basis.get_rotation_quaternion().inverse() * sk.get_bone_pose_rotation(b)
				var ax: Vector3 = dq.get_axis()
				s += " %s_dq axis=(%.2f,%.2f,%.2f) ang=%.0f" % [n, ax.x, ax.y, ax.z, rad_to_deg(dq.get_angle())]
			print(s)
	quit()
