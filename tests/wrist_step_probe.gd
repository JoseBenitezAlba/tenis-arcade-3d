extends SceneTree
# Salto por frame de la muneca izquierda alrededor de un contacto. Uso: -- seed=42117 frame=1326 actor=1 from=-12 to=4
func _initialize(): call_deferred("run")
func run():
	var sd:=42117; var fc:=1326; var ac:=1; var f0:=-12; var f1:=4
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed="): sd=int(arg.substr(5))
		if arg.begins_with("frame="): fc=int(arg.substr(6))
		if arg.begins_with("actor="): ac=int(arg.substr(6))
		if arg.begins_with("from="): f0=int(arg.substr(5))
		if arg.begins_with("to="): f1=int(arg.substr(3))
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(sd)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	mv.set_physics_process(false); await process_frame; seed(sd)
	var prev:=Vector3.ZERO; var have:=false; var mx:=0.0
	for i in fc+f1+1:
		mv._physics_process(1.0/60)
		if i>=fc+f0-1:
			await process_frame
			var a=mv.rigs[ac]; var sk:Skeleton3D=a.skel
			var w:Vector3=sk.global_transform*sk.get_bone_global_pose(sk.find_bone("Wrist_L")).origin
			if have and i>=fc+f0:
				var st:=w.distance_to(prev); mx=maxf(mx,st)
				print("WSTEP f=",i-fc," step_m=",snappedf(st,0.001)," y=",snappedf(w.y,0.001)," st=",a.state," usw=",snappedf(a.upper_stroke_weight,0.001)," hold=",snappedf(a._left_hold,0.001)," rec=",a._left_recovering," vcy=",snappedf(a.visual_contact.y,0.01)," sw=",snappedf(mv.sim.pl[ac].swing,0.001)," kind=",mv.sim.pl[ac].kind)
			prev=w; have=true
	print("WMAX ",mx)
	quit()
