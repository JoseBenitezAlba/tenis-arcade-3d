extends SceneTree
# Contactos de reves a >2.15 m: la mano izquierda se suelta de forma continua y el apoyo es real (sin pie colgando).
func _initialize():call_deferred("run")
func run():
	var host=load("res://scripts/main.gd").new();host._register_inputs()
	var found:int=0;var bad:int=0
	for test_seed in [int(OS.get_environment("OSEED") if OS.get_environment("OSEED")!="" else "42117")]:
		seed(test_seed)
		var mv=MatchView.new();mv.set_meta("surface","clay");mv.setup({"demo":true,"surface":"clay","AIP":host.DIFF_PARAMS[1],"sets_to_win":1});root.add_child(mv);mv.set_physics_process(false);await process_frame;seed(test_seed)
		var hist:Array=[[],[]];var swing:Array=[0.0,0.0];var pend:Array=[-1,-1];var info:Array=[{},{}]
		for frame in int(OS.get_environment("OFR") if OS.get_environment("OFR")!="" else "1360"):
			mv._physics_process(1.0/60.0)
			for a in 2:
				var f=mv.rigs[a];var e=mv.sim.pl[a]
				var lw:Vector3=f._current_global_pose(f.skel.find_bone("Wrist_L")).origin-f._current_global_pose(f.skel.find_bone("UpperArm_L")).origin
				var sole:float=INF
				for side in ["L","R"]:
					var foot:int=f.skel.find_bone("Foot_"+side);var fp:Transform3D=f.skel.global_transform*f._current_global_pose(foot)
					for point in f._foot_points.get(foot,[]):sole=minf(sole,(fp*point).y)
				hist[a].append({"closed":f._closed_left.visible,"lw":lw,"sole":sole})
				if f.has_visual_contact and e.swing>swing[a] and e.kind!="serve" and e.kind!="smash" and f.visual_contact.y>2.15 and e.hit_side=="back":
					pend[a]=frame;info[a]={"seed":test_seed,"frame":frame,"kind":e.kind,"y":f.visual_contact.y}
				swing[a]=e.swing
				if pend[a]>=0 and frame==pend[a]+30:
					var h:Array=hist[a];var c:int=pend[a];found+=1
					var maxstep:float=0.0
					for k in range(c-4,c+8):maxstep=maxf(maxstep,h[k].lw.distance_to(h[k-1].lw))
					var steps:String=""
					for k in range(c-6,c+8):steps+="%d:%.2f " % [k-c,h[k].lw.distance_to(h[k-1].lw)]
					print("STEPS ",steps);var ss:String="";for k in range(c-10,c+12,2):ss+="%d:%.3f " % [k-c,h[k].sole-0.004];print("SOLE ",ss)
					var states:String=""
					for k in range(c-12,c+30,3):states+="1" if h[k].closed else "0"
					var ok:bool=(not h[c].closed) and absf(h[c].sole-0.004)<=0.005 and maxstep<=0.40
					if not ok:bad+=1
					print("OVERHEAD ",info[a]," closed_at_contact=",h[c].closed," sole_err=",h[c].sole-0.004," left_wrist_max_step_m=",maxstep," closed_states(-12..+30 step3)=",states," ok=",ok)
					pend[a]=-1
		mv._amb.stop();mv.queue_free();await process_frame
	print("OVERHEAD_SUMMARY contacts=",found," bad=",bad)
	assert(bad==0)
	quit()
