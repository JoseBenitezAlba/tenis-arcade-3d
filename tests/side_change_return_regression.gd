extends SceneTree
# Regresión del bug de cambio de lado:
# - El restador humano debe poder conectar el saque también cuando está en la
#   mitad lejana (la bola viaja en +Z).
# - La cámara de los dos lados debe compartir altura, distancia y FOV.
func _initialize(): call_deferred("run")

func _make_receive(near: bool) -> TennisSim:
	var D = load("res://scripts/main.gd").DIFF_PARAMS[1]
	var s = TennisSim.new(false, D, {"speed": 7.0, "T": 1.0, "err": 1.0}, "CPU", 1)
	s.state = "serve"
	s.M.server = 1
	s.serve_stage = "rally"
	s.serve_unreturned = true
	s.pl[0].near = near
	s.pl[1].near = not near
	s.pl[0].x = 0.0
	s.pl[0].z = 0.0 if near else TennisSim.L
	s.pl[1].x = 0.0
	s.pl[1].z = TennisSim.L if near else 0.0
	s.ball.serving = true
	s.ball.in_play = true
	s.ball.held = false
	s.ball.toss = false
	s.ball.last = 1
	s.ball.bounces = 1
	s.ball.hit_id = 7
	s.ball.x = 0.0
	s.ball.y = 1.05
	s.ball.z = 2.0 if near else TennisSim.L - 2.0
	s.ball.vx = 0.0
	s.ball.vy = 0.0
	s.ball.vz = -20.0 if near else 20.0
	return s

func run():
	for near in [true, false]:
		var s = _make_receive(near)
		var est: Array = s._intercept(s.pl[0])
		assert(est[2] >= 0.0)
		var hit := false
		s.inp.hit = true
		for i in 18:
			s.update(1.0 / 60.0)
			for ev in s.events:
				if ev.t == "hit" and int(ev.id) == 0:
					hit = true
			s.events.clear()
			if s.state == "play" and hit:
				break
		assert(hit)
		assert(s.state == "play")
		print("PASS return after side change near=", near, " intercept_t=", snappedf(est[2], 0.01))
	for mode in [0, 1]:
		var a: Dictionary = MatchView.camera_pose(mode, true)
		var b: Dictionary = MatchView.camera_pose(mode, false)
		assert(is_equal_approx(float(a.fov), float(b.fov)))
		assert(is_equal_approx(float(a.pos.y), float(b.pos.y)))
		assert(is_equal_approx(float(a.pos.x), float(b.pos.x)))
		assert(is_equal_approx(absf(float(a.pos.z)), absf(float(b.pos.z) - TennisSim.L)))
		print("PASS camera parity mode=", mode, " y=", a.pos.y, " fov=", a.fov, " d=", absf(float(a.pos.z)))
	quit()
