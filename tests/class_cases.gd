extends SceneTree
# Casos controlados: bola a distintas alturas y distancias de la red; registra clase, velocidad y efecto tras do_hit.
func _initialize(): call_deferred("run")
func run():
	var host = load("res://scripts/main.gd").new()
	var D = host.DIFF_PARAMS[1]
	for ai in [true, false]:
		for dist in [1.5, 4.0, 6.0, 8.0]:
			for y in [1.0, 1.8, 2.3, 2.7]:
				seed(77)
				var s = TennisSim.new(false, D, {"speed": 7.0, "T": 1.0, "err": 1.0}, "CPU", 1)
				s.state = "play"; s.serve_stage = "rally"; s.serve_unreturned = false
				var id := 1 if ai else 0
				var e = s.pl[id]
				var sign := 1.0 if id == 1 else -1.0
				e.z = s.NZ + sign * dist; e.x = 0.5
				s.ball.x = 0.5; s.ball.y = y; s.ball.z = e.z; s.ball.vx = 0.0; s.ball.vy = -1.0; s.ball.vz = -sign * 6.0
				s.ball.bounces = 0; s.ball.last = 1 - id
				s.do_hit(e, "drive", ai)
				var sp := Vector3(s.ball.vx, s.ball.vy, s.ball.vz).length()
				print("CASE ai=", ai, " dist=", dist, " y=", y, " kind=", s.ball.kind, " speed=", snappedf(sp, 0.01), " spin=", s.ball.spin, " vy=", snappedf(s.ball.vy, 0.01))
	quit()
