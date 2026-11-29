extends SceneTree
# Captura del jugador: camara real del juego y primer plano, mismas semillas antes/despues. Uso: -- out=/tmp/x
var out := "/tmp/pl"
func _initialize(): call_deferred("run")
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("out="): out = arg.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(42117)
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame; mv.set_physics_process(false)
	for i in 60 * 9:
		mv._physics_process(1.0 / 60)
		if i in [150, 300, 420, 500]:
			await process_frame; await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out + "/juego_%d.png" % i)
		if i in [150, 300, 420, 500]:
			var cam_old := mv.cam.global_transform; var fov_old := mv.cam.fov
			var actor = mv.rigs[0]
			mv.cam.position = actor.position + Vector3(-1.6, 1.5, 2.6)
			mv.cam.look_at(actor.position + Vector3(0, 1.0, 0)); mv.cam.fov = 34; mv.cam.near = 0.05
			await process_frame; await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out + "/cerca_%d.png" % i)
			mv.cam.global_transform = cam_old; mv.cam.fov = fov_old
	mv._amb.stop(); mv.queue_free(); host.free(); await process_frame; quit()
