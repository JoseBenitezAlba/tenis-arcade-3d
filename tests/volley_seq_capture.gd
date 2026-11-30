extends SceneTree
# Secuencia continua de la volea alta (seed 42117, actor 1, contacto en el frame 1326). Uso: -- out=/tmp/x
var out := "/tmp/vs"
var sd := 42117
var fc := 1326
var ac := 1
var find := false
var nofx := false
var clip := false
var close := false
var lh := false
var ft := false
var cfrom := -36
var cto := 30
var prev_sw := [0.0, 0.0]
var has_fix := false
var fix_tgt := Vector3.ZERO
func _initialize(): call_deferred("run")
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="): out = arg.substr(4)
		if arg == "find": find = true
		if arg == "nofx": nofx = true
		if arg == "clip": clip = true
		if arg == "close": close = true
		if arg == "lh": lh = true; close = true
		if arg == "ft": ft = true; close = true
		if arg.begins_with("cfrom="): cfrom = int(arg.substr(6))
		if arg.begins_with("cto="): cto = int(arg.substr(4))
		if arg.begins_with("seed="): sd = int(arg.substr(5))
		if arg.begins_with("frame="): fc = int(arg.substr(6))
		if arg.begins_with("actor="): ac = int(arg.substr(6))
	DirAccess.make_dir_recursive_absolute(out)
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(sd)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	mv.set_physics_process(false); await process_frame
	if OS.get_environment('NORESEED') == '': seed(sd)
	var c2 := Camera3D.new(); mv.add_child(c2)
	if OS.get_environment('DIAG') != '':
		var ol := OmniLight3D.new(); ol.omni_range = 4.0; ol.light_energy = 6.0; c2.add_child(ol)
	if OS.get_environment('WIRE') != '': root.debug_draw = Viewport.DEBUG_DRAW_WIREFRAME
	if OS.get_environment('TINT') != '':
		for nm in ['_closed_left', '_open_left', '_closed_hand']:
			var nd = mv.rigs[ac].get(nm)
			if nd == null: continue
			var col := Color(1, 0, 0) if nm == '_closed_left' else (Color(0, 1, 0) if nm == '_open_left' else Color(1, 0, 1))
			for mi in nd.find_children('*', 'MeshInstance3D', true, false):
				var tm := StandardMaterial3D.new(); tm.albedo_color = col; tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mi.material_override = tm
	if OS.get_environment('NOSHADOW') != '':
		for lt in mv.find_children('*', 'Light3D', true, false): (lt as Light3D).shadow_enabled = false
	var hide := OS.get_environment('HIDE')
	if hide != '':
		for mi in mv.rigs[ac].skel.find_children('*', 'MeshInstance3D', true, false):
			if String(mi.name) == hide: mi.visible = false
	if OS.get_environment('CULLOFF') != '':
		for mi in mv.rigs[ac].skel.find_children('*', 'MeshInstance3D', true, false):
			if String(mi.name) == OS.get_environment('CULLOFF'):
				var mt = mi.get_surface_override_material(0)
				if mt == null: mt = mi.mesh.surface_get_material(0)
				mt = mt.duplicate(); mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mi.set_surface_override_material(0, mt)
	for i in fc + maxi(14, cto + 1):
		mv._physics_process(1.0 / 60)
		for a in 2:
			var ee = mv.sim.pl[a]
			if find and ee.swing > prev_sw[a] and ee.kind != "serve": print("EDGE frame=", i, " actor=", a, " kind=", ee.kind, " side=", ee.hit_side)
			prev_sw[a] = ee.swing
		if i >= fc - 3 and i <= fc + 3: print("SIMY ", i, " sim_y=", mv.sim.ball.y, " mesh_y=", mv.ball_mesh.global_position.y, " kind=", mv.sim.pl[ac].kind, " dx=", mv.sim.ball.x-mv.sim.pl[ac].x, " dz=", mv.sim.ball.z-mv.sim.pl[ac].z, " rigpos=", mv.rigs[ac].position, " vc=", mv.rigs[ac].visual_contact)
		if i == fc + 1 and not find:
			var bp0: Vector3 = mv.ball_mesh.global_position
			for n in mv.find_children("*", "VisualInstance3D", true, false):
				var vi := n as VisualInstance3D
				if vi.is_visible_in_tree() and vi.global_position.distance_to(bp0) < 1.2:
					print("NEARBALL ", vi.get_class(), " ", vi.name, " mesh=", ((vi as MeshInstance3D).mesh.get_class() if vi is MeshInstance3D and (vi as MeshInstance3D).mesh else ""), " bb=", ((vi as MeshInstance3D).get("material_override") != null if vi is MeshInstance3D else false), " scale=", vi.global_transform.basis.get_scale(), " hitfx=", (mv.hit_fx.size()), " ring=", (mv.bounce_ring == vi), " parent=", vi.get_parent().name, " d=", vi.global_position.distance_to(bp0))
		if find: continue
		if nofx:
			mv.hit_fx.clear(); mv.ring_pool.clear()
		if clip:
			if i >= fc + cfrom and i <= fc + cto:
				await process_frame; await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(out + "/c_%04d.png" % i)
				var pp = mv.cam.unproject_position(mv.rigs[ac].position + Vector3(0, 1.0, 0)); print("CLIPF ", i, " scr=", pp, " act=", ac, " kind=", mv.sim.pl[ac].kind, " sw=", mv.sim.pl[ac].swing, " pos=", mv.sim.pl[ac].x, ",", mv.sim.pl[ac].z, " ball=", mv.sim.ball.x, ",", mv.sim.ball.y, ",", mv.sim.ball.z)
			continue
		if i >= fc + cfrom and i <= fc + cto and (i % 2 == 0 or close):
			var actor = mv.rigs[ac]
			var cam_old := mv.cam.global_transform; var fov_old := mv.cam.fov
			var bp: Vector3 = mv.ball_mesh.global_position
			var mid: Vector3 = (actor.position + Vector3(0, 1.2, 0)).lerp(bp, 0.5)
			mv.cam.position = mid + Vector3(3.2, 0.8, 1.6)
			if close:
				mid = actor.racket_node.global_position; mv.cam.position = mid + Vector3(1.1, 0.2, 0.8) * (float(OS.get_environment("CAMS")) if OS.get_environment("CAMS") != "" else 1.0)
				if lh:
					var sk0: Skeleton3D = actor.skel
					mid = sk0.global_transform * sk0.get_bone_global_pose(sk0.find_bone("LowerArm_L")).origin; mv.cam.position = mid + Vector3(-1.0, 0.4, -1.5)
				if ft:
					mid = actor.position + Vector3(0, 0.55, 0); mv.cam.position = mid + Vector3(2.4, 0.5, 2.4)
			mv.cam.look_at(mid); mv.cam.fov = 25 if close else 55
			var cv := Vector3.ZERO
			if close:
				cv = Vector3(1.1, 0.2, 0.8) * (float(OS.get_environment('CAMS')) if OS.get_environment('CAMS') != '' else 1.0)
				if OS.get_environment('CAMV') != '':
					var qq := OS.get_environment('CAMV').split(','); cv = Vector3(float(qq[0]), float(qq[1]), float(qq[2]))
				var tgt: Vector3 = actor.racket_node.global_position
				if OS.get_environment('MIDLH') != '':
					var skm: Skeleton3D = actor.skel; tgt = (tgt + skm.global_transform * skm.get_bone_global_pose(skm.find_bone('Wrist_L')).origin) * 0.5
				if OS.get_environment('FIXCAM') != '': tgt = actor.position + Vector3(0, 1.25, 0)
				c2.global_position = tgt + cv; c2.look_at(tgt); c2.fov = (float(OS.get_environment('FOVV')) if OS.get_environment('FOVV') != '' else 25.0); c2.near = 0.03; c2.current = true
			print("CAPF racket=", actor.racket_node.global_position, " act=", actor.position, " vis=", actor.racket_node.visible, " ", i, " kind=", mv.sim.pl[ac].kind, " sw=", mv.sim.pl[ac].swing, " ball=", bp); mv.cam.near = 0.05
			await process_frame
			if close:
				var tgt: Vector3 = actor.racket_node.global_position
				if OS.get_environment('MIDLH') != '':
					var skm: Skeleton3D = actor.skel; tgt = (tgt + skm.global_transform * skm.get_bone_global_pose(skm.find_bone('Wrist_L')).origin) * 0.5
				if OS.get_environment('FIXCAM') != '': tgt = actor.position + Vector3(0, 1.25, 0)
				c2.global_position = tgt + cv; c2.look_at(tgt)
				await process_frame
			if nofx:
				var rn: Node3D = actor.racket_node; var sk: Skeleton3D = actor.skel
				var o: Vector3 = rn.global_position; var d: Vector3 = rn.global_basis.y.normalized()
				var line := "GRIPD " + str(i)
				for nm in ["Index2_R","Index3_R","Middle2_R","Middle3_R","Ring2_R","Ring3_R","Pinky2_R","Pinky3_R","Thumb2_R"]:
					var b := sk.find_bone(nm)
					if b < 0: continue
					var pp: Vector3 = sk.global_transform * sk.get_bone_global_pose(b).origin
					var v := pp - o; var perp := v - d * v.dot(d)
					line += " %s=%.3f/%.3f" % [nm.substr(0,3)+nm.substr(nm.length()-3,1) if false else nm.substr(0,nm.length()-2), perp.length(), v.dot(d)]
				print(line)
			if nofx and mv.bounce_ring != null: mv.bounce_ring.visible = false
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out + "/v_%d.png" % i)
			mv.cam.global_transform = cam_old; mv.cam.fov = fov_old
	mv._amb.stop(); mv.queue_free(); host.free(); await process_frame; quit()
