extends SceneTree
# Coste de CPU: tiempo de montar el partido y ms medios por frame de fisica+proceso (headless, sin GPU).
func _initialize(): call_deferred("run")
func run():
	var host = load("res://scripts/main.gd").new(); host._register_inputs()
	seed(42117)
	var t0 := Time.get_ticks_usec()
	var mv := MatchView.new(); mv.set_meta("surface", "clay")
	mv.setup({"demo": true, "surface": "clay", "AIP": host.DIFF_PARAMS[1], "sets_to_win": 1}); root.add_child(mv)
	await process_frame
	var t1 := Time.get_ticks_usec()
	print("COST setup_ms=", (t1 - t0) / 1000.0, " mem_mb=", OS.get_static_memory_usage() / 1048576.0)
	mv.set_physics_process(false)
	var n := 600
	var t2 := Time.get_ticks_usec(); var worst := 0.0
	for i in n:
		var a := Time.get_ticks_usec()
		mv._physics_process(1.0 / 60)
		await process_frame
		worst = maxf(worst, (Time.get_ticks_usec() - a) / 1000.0)
	print("COST frame_ms_avg=", (Time.get_ticks_usec() - t2) / 1000.0 / n, " worst_ms=", worst, " mem_mb=", OS.get_static_memory_usage() / 1048576.0)
	quit()
