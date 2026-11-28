extends SceneTree
# Los pasos no deben dispararse en bucle a 0.2 s (ametralladora).
func _initialize(): call_deferred("run")
func run():
	for spd in [2.5, 4.0, 5.5, 7.6]:
		var d: float = MatchView.step_interval(spd)
		assert(d >= 0.28)
		assert(d <= 0.55)
		print("PASS step interval spd=", spd, " dt=", snappedf(d, 0.001))
	quit()
