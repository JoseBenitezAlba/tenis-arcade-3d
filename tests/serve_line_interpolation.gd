extends SceneTree
# El centro de la bola puede pasar de la línea entre dos frames. El juez debe
# usar el cruce real con y=BR, no el punto discretizado que ya sobrepasó.
func _initialize(): call_deferred("run")

func _sim() -> TennisSim:
	var D = load("res://scripts/main.gd").DIFF_PARAMS[1]
	var s = TennisSim.new(false, D, {"speed": 7.0, "T": 1.0, "err": 1.0}, "CPU", 1)
	s.state = "serve"
	s.M.server = 0
	s.serve_stage = "rally"
	s.ball.serving = true
	s.ball.in_play = true
	s.ball.held = false
	s.ball.toss = false
	s.ball.last = 0
	s.ball.serve_token = 7
	s.serve_fault_armed = true
	s.last_fault_token = -1
	s.pl[0].near = true
	s.pl[0].x = 1.0
	return s

func run():
	var inside = _sim()
	inside.ball.px = -1.0
	inside.ball.py = 0.30
	inside.ball.pz = 18.15
	inside.ball.x = -1.0
	inside.ball.y = 0.10
	inside.ball.z = 18.55
	var bc: Vector3 = inside._bounce_crossing()
	assert(is_equal_approx(bc.y, TennisSim.BR))
	assert(bc.z < TennisSim.NZ + 6.4 + TennisSim.BR)
	inside.judge_landing(bc.x, bc.z)
	assert(inside.serve_fault == 0)
	assert(inside.state == "play")
	print("PASS interpolated serve line z=", snappedf(bc.z, 0.001), " state=", inside.state)

	var outside = _sim()
	outside.ball.px = -1.0
	outside.ball.py = 0.30
	outside.ball.pz = 18.15
	outside.ball.x = -1.0
	outside.ball.y = 0.10
	outside.ball.z = 18.55
	outside.judge_landing()
	assert(outside.serve_fault == 1)
	print("PASS discrete overshoot is out only when the crossing is out")

	var deep = _sim()
	deep.ball.px = -1.0
	deep.ball.py = 0.30
	deep.ball.pz = 18.30
	deep.ball.x = -1.0
	deep.ball.y = 0.10
	deep.ball.z = 18.70
	var bd: Vector3 = deep._bounce_crossing()
	deep.judge_landing(bd.x, bd.z)
	assert(deep.serve_fault == 1)
	print("PASS truly deep serve is still a fault z=", snappedf(bd.z, 0.001))
	quit()
