extends SceneTree
# Huesos con giro local respecto al reposo > umbral en un frame. Uso: -- seed=42117 actor=1 frame=244 min=15
func _initialize(): call_deferred("run")
func run():
	var sd := 42117; var ac := 1; var fr := 244; var mn := 15.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed="): sd = int(arg.substr(5))
		if arg.begins_with("actor="): ac = int(arg.substr(6))
		if arg.begins_with("frame="): fr = int(arg.substr(6))
		if arg.begins_with("min="): mn = float(arg.substr(4))
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(sd)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame; mv.set_physics_process(false)
	var sk: Skeleton3D = mv.rigs[ac].skel
	for i in fr + 1:
		mv._physics_process(1.0 / 60)
	await process_frame
	for b in sk.get_bone_count():
		var par := sk.get_bone_parent(b)
		var lg: Basis = sk.get_bone_global_pose(b).basis
		if par >= 0: lg = sk.get_bone_global_pose(par).basis.inverse() * lg
		var dq: Quaternion = sk.get_bone_rest(b).basis.get_rotation_quaternion().inverse() * lg.orthonormalized().get_rotation_quaternion()
		var a := rad_to_deg(dq.get_angle())
		if a > mn and not "Finger" in sk.get_bone_name(b): print("BONE ", sk.get_bone_name(b), " ", snappedf(a, 1.0), " axis=", dq.get_axis().snappedf(0.01))
	quit()
