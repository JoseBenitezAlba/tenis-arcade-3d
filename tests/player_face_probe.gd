extends SceneTree
# Primer plano de cara/manos/silueta del jugador con luz de retrato. Uso: -- out=/tmp/x
var out := "/tmp/face"
func _initialize(): call_deferred("run")
func run():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	var fig := PlayerFig.new(1, false)
	root.add_child(fig)
	var cam := Camera3D.new(); root.add_child(cam)
	var l := DirectionalLight3D.new(); root.add_child(l); l.rotation_degrees = Vector3(-30, -30, 0); l.light_energy = 1.0
	var l2 := DirectionalLight3D.new(); root.add_child(l2); l2.rotation_degrees = Vector3(-20, 160, 0); l2.light_energy = 0.8; l2.light_color = Color("#8fd0ff")
	var e := WorldEnvironment.new(); var en := Environment.new(); en.background_mode = Environment.BG_COLOR; en.background_color = Color("#1b2a44"); en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color = Color("#6f7f9c"); en.ambient_light_energy = 0.55; e.environment = en; root.add_child(e)
	for i in 10: await process_frame
	var views := {"cara": [Vector3(0.0, 1.78, 0.75), Vector3(0, 1.76, 0)], "cuerpo": [Vector3(0.0, 1.0, 3.6), Vector3(0, 0.95, 0)], "manos": [Vector3(-0.15, 1.0, 1.1), Vector3(0, 0.95, 0)]}
	for k in views:
		cam.transform = Transform3D(Basis(), views[k][0]).looking_at(views[k][1], Vector3.UP)
		cam.fov = 38
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out + "/" + k + ".png")
	quit()
