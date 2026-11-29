extends SceneTree
# Informe de progresion provisional: por probabilidad de ganar cada ronda, cuantas temporadas hasta cada umbral de ranking
# y cuantos titulos acumulados. NO es prueba de equilibrio: la curva y los umbrales son provisionales.
func _initialize(): call_deferred("run")
func _season(c: Career, p: float) -> Dictionary:
	var entered := 0
	var titles0: int = int(c.data.titles)
	var guard := 0
	while int(c.data.tIdx) < c.cal().size() and guard < 400:
		guard += 1
		while int(c.data.week) < c.tourn_week():
			if c.energy() < c.tourn_cost(int(c.data.tIdx)) + Career.TRAIN_COST + 5 or randi() % 2 == 0:
				c.rest_week()
			else:
				c.train_week(true)
			if int(c.data.tIdx) >= c.cal().size():
				break
		if int(c.data.tIdx) >= c.cal().size():
			break
		if c.can_enter():
			c.pay_tournament()
			c.start_tournament()
			var T: Dictionary = Career.TIERS[c.cal()[c.data.tour.idx].t]
			var wins := 0
			while wins < T.rounds and randf() < p:
				wins += 1
			c.finish_tournament(wins)
			entered += 1
		else:
			c.rest_week()
	var r: int = c.my_rank()
	var res := {"rank": r, "entered": entered, "titles": int(c.data.titles) - titles0}
	c.end_season()
	return res
func run():
	randomize()
	var thresholds := [450, 150, 40, 30, 12, 1]
	for p in [0.40, 0.50, 0.55, 0.60, 0.70]:
		var first := {}
		for t in thresholds:
			first[t] = []
		var tit := []
		var rank_s := [[], [], [], [], [], []]
		var N := 30
		for run_i in N:
			var c := Career.new()
			c.new_career("Sim")
			var got := {}
			var total_titles := 0
			for s in 6:
				var r := _season(c, p)
				total_titles += int(r.titles)
				rank_s[s].append(int(r.rank))
				for t in thresholds:
					if not got.has(t) and int(r.rank) <= t:
						got[t] = s + 1
			for t in thresholds:
				first[t].append(int(got.get(t, 99)))
			tit.append(total_titles)
		var line := "p=%.2f" % p
		for t in thresholds:
			var arr: Array = first[t]
			arr.sort()
			var reach := 0
			for v in arr:
				if v <= 6:
					reach += 1
			line += " | top%d: mediana temp %s, alcanzan en 6 temp %d/%d" % [t, str(arr[N / 2]) if arr[N / 2] <= 6 else ">6", reach, N]
		var med := []
		for s in 6:
			var a: Array = rank_s[s]
			a.sort()
			med.append(a[N / 2])
		tit.sort()
		print(line)
		print("   rango mediano fin de temporada 1..6: ", med, " titulos acumulados 6 temp (mediana): ", tit[N / 2])
	# Ascensos y descensos: nivel alto 3 temporadas, luego bajo 3, luego medio 2 (p por temporada)
	for plan in [[0.65, 0.65, 0.65, 0.30, 0.30, 0.30, 0.50, 0.50], [0.30, 0.30, 0.30, 0.30, 0.30, 0.30, 0.30, 0.30], [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]]:
		var rows := []
		for s2 in plan.size():
			rows.append([])
		for run_i in 20:
			var c2 := Career.new()
			c2.new_career("Sim")
			for s2 in plan.size():
				rows[s2].append(int(_season(c2, plan[s2]).rank))
		var med := []
		for s2 in plan.size():
			var a: Array = rows[s2]
			a.sort()
			med.append(a[10])
		print("plan ", plan, " rango mediano por temporada: ", med)
	Career.delete_save()
	quit(0)
