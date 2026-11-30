extends SceneTree
# Compara equilibrio de partidos completos (solo sim, sin render). Args: seeds=N frames=F
func _initialize(): call_deferred("run")
func run():
	var n := 6; var fr := 60000
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seeds="): n = int(a.substr(6))
		if a.begins_with("frames="): fr = int(a.substr(7))
	var host = load("res://scripts/main.gd").new()
	var D = host.DIFF_PARAMS[1]
	var kinds := {}; var tot := {"pts0": 0, "pts1": 0, "aces": 0, "winners": 0, "errors": 0, "df": 0, "matches": 0, "frames": 0, "net_hits_hi": 0, "smash_net": 0, "volley": 0}
	for sd in n:
		seed(1000 + sd)
		var s = TennisSim.new(true, D, {"speed": 7.0, "T": 1.0, "err": 1.0}, "CPU", 1)
		var prev := [0.0, 0.0]; var i := 0
		while i < fr and not s.match_over:
			s.update(1.0 / 60.0); i += 1
			for a in 2:
				var e = s.pl[a]
				if e.swing > prev[a] and e.kind != "serve":
					kinds[e.kind] = kinds.get(e.kind, 0) + 1
					if absf(e.z - s.NZ) < 6.2 and s.ball.y > 2.15: tot.net_hits_hi += 1
				prev[a] = e.swing
		tot.matches += 1; tot.frames += i
		for k in ["aces", "winners", "errors", "df"]: tot[k] += s.stats[0][k] + s.stats[1][k]
		tot.pts0 += s.stats[0].points; tot.pts1 += s.stats[1].points
	print("BAL ", JSON.stringify(tot), " kinds=", JSON.stringify(kinds))
	quit()
