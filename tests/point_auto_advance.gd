extends SceneTree
# El siguiente punto debe arrancar solo en menos de 2 s, sin pulsar ESPACIO.
func _initialize(): call_deferred("run")
func run():
	var D = load("res://scripts/main.gd").DIFF_PARAMS[1]
	var s = TennisSim.new(false, D, {"speed": 7.0, "T": 1.0, "err": 1.0}, "CPU", 1)
	s.state = "point"
	s.state_t = 1.75
	s.match_over = false
	s.update(1.0 / 60.0)
	assert(s.state == "serve")
	print("PASS point auto-advance state=", s.state, " state_t=", snappedf(s.state_t, 0.01))
	quit()
