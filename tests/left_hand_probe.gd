extends SceneTree
# Mano izquierda: visibilidad de la mano cerrada/abierta y distancias a la raqueta. Uso: -- seed=42117 actor=1 from=232 to=248
func _initialize(): call_deferred("run")
func run():
	var sd := 42117; var ac := 1; var f0 := 232; var f1 := 248
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed="): sd = int(arg.substr(5))
		if arg.begins_with("actor="): ac = int(arg.substr(6))
		if arg.begins_with("from="): f0 = int(arg.substr(5))
		if arg.begins_with("to="): f1 = int(arg.substr(3))
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	if OS.get_environment("NORESEED") == "": seed(sd)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame; mv.set_physics_process(false)
	var a = mv.rigs[ac]; var sk: Skeleton3D = a.skel
	for i in f1 + 1:
		mv._physics_process(1.0 / 60)
		if i >= f0:
			await process_frame
			var cl: Node3D = a.get("_closed_left"); var ol: Node3D = a.get("_open_left")
			var w: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Wrist_L")).origin
			var rk: Vector3 = a.racket_node.global_position
			print("LH f=", i, " cerrada=", cl.visible, " abierta=", ol.visible, " d(muneca,raqueta)=", snappedf(w.distance_to(rk), 0.001), " d(cerrada,raqueta)=", snappedf(cl.global_position.distance_to(rk), 0.001), " d(abierta,raqueta)=", snappedf(ol.global_position.distance_to(rk), 0.001), " hold=", snappedf(float(a.get("_left_hold")), 0.01))
	quit()
