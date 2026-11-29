extends SceneTree
# Casos deterministas del modelo de ranking arcade (puntos que se defienden). Constantes provisionales, no equilibrio.
var fails := 0
func chk(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", msg)
func _initialize(): call_deferred("run")
# mode: "win" gana todo lo inscribible, "lose" pierde en 1a ronda, "skip" no se inscribe a nada
func _season(c: Career, mode: String) -> void:
	var guard := 0
	while int(c.data.tIdx) < c.cal().size() and guard < 400:
		guard += 1
		while int(c.data.week) < c.tourn_week():
			c.rest_week()
			if int(c.data.tIdx) >= c.cal().size():
				break
		if int(c.data.tIdx) >= c.cal().size():
			break
		if mode != "skip" and c.can_enter():
			c.pay_tournament()
			c.start_tournament()
			var T: Dictionary = Career.TIERS[c.cal()[c.data.tour.idx].t]
			c.finish_tournament(T.rounds if mode == "win" else 0)
			c.data.energy = 100.0
		else:
			c.rest_week()
func run():
	seed(20241129)
	var c := Career.new()
	c.new_career("Det")
	var tops := []
	for p in c.data.pool:
		tops.append(int(p.pts))
	tops.sort()
	print("rivales pts min=", tops[0], " max=", tops[-1], " | rank_for(240)=", c.rank_for(240), " rank_for(300)=", c.rank_for(300), " rank_for(800)=", c.rank_for(800), " rank_for(1000)=", c.rank_for(1000))
	var mx := 0
	for d in c.cal():
		mx += int(Career.TIERS[d.t].pts)
	print("maximo teorico de puntos por temporada (ganar todo)=", mx)
	# 1) ganar todo
	var ranks := []
	for s in 5:
		_season(c, "win")
		ranks.append([int(c.data.pts), c.my_rank()])
		c.end_season()
	print("ganar todo (pts, puesto) fin de temporada 1..5: ", ranks)
	for rr in ranks:
		chk(int(rr[1]) == 1, "ganar todo es #1 cada temporada: " + str(rr))
	# informativo (no es un fallo): con semillas distintas, un jugador que gana todo puede quedar #2 si un rival suma mas puntos en los mismos torneos
	var no1 := 0
	var maxriv := 0
	var tot := 0
	for sd in 40:
		seed(1000 + sd)
		var cc := Career.new()
		cc.new_career("Freq")
		for s in 3:
			_season(cc, "win")
			tot += 1
			if cc.my_rank() != 1:
				no1 += 1
				print("  sin #1: semilla ", 1000 + sd, " temporada ", s + 1, " puesto ", cc.my_rank())
			for p in cc.data.pool:
				maxriv = maxi(maxriv, int(p.pts))
			cc.end_season()
	print("ganar todo con 40 semillas: temporadas sin ser #1 = ", no1, " de ", tot, " | max pts de un rival al cierre=", maxriv)
	# regresion fija: esta semilla dio #2 ganando todo con el modelo anterior (el rival sumaba base + resultados)
	seed(1021)
	var cr := Career.new()
	cr.new_career("Reg1021")
	for s in 2:
		_season(cr, "win")
		chk(cr.my_rank() == 1, "regresion semilla 1021: ganar todo es #1 en temporada " + str(s + 1) + " (puesto " + str(cr.my_rank()) + ")")
		cr.end_season()
	chk(no1 == 0, "barrido de 40 semillas ganando todo: ninguna temporada sin ser #1 (" + str(no1) + " de " + str(tot) + ")")
	seed(20241129)
	# 2) defender: repetir resultados mantiene el nivel (pts de la ultima temporada == antes de cerrarla)
	var before := int(c.data.pts)
	_season(c, "win")
	chk(int(c.data.pts) == before or abs(int(c.data.pts) - before) <= 0, "defender: mismos resultados mismos puntos " + str(before) + " vs " + str(c.data.pts))
	c.end_season()
	chk(int(c.data.pts) == before, "cerrar temporada conserva puntos defendidos: " + str(c.data.pts))
	# 3) omitir todo: los puntos caducan torneo a torneo y no suben nunca
	var last := int(c.data.pts)
	var mono := true
	var guard := 0
	while int(c.data.tIdx) < c.cal().size() and guard < 200:
		guard += 1
		c.rest_week()
		if int(c.data.pts) > last:
			mono = false
		last = int(c.data.pts)
	chk(mono, "omitir nunca sube puntos")
	chk(int(c.data.pts) == 0, "omitidos todos los torneos de la temporada los puntos caducan a 0: " + str(c.data.pts))
	chk(c.my_rank() == 1000, "sin puntos vuelves a #1000")
	# 4) perder siempre: solo participacion (Challenger 15 %) y NO se acumula entre temporadas
	var c2 := Career.new()
	c2.new_career("Det2")
	var series := []
	for s in 6:
		_season(c2, "lose")
		series.append(int(c2.data.pts))
		c2.end_season()
	print("perder siempre: pts por temporada ", series, " puesto ", c2.my_rank())
	chk(series[0] == series[-1], "perder siempre: participacion constante, sin fuga ni acumulacion")
	# 5) migracion: partida antigua con puntos
	var c3 := Career.new()
	c3.new_career("Mig")
	c3.data["cal"] = 1
	c3.data["pts"] = 600
	c3.data.erase("prev")
	c3.data.erase("carry")
	c3.data.hist = []
	c3.data.tour = null
	for p in c3.data.pool:
		p.pts = 400
	chk(c3.upgrade_to_v3(), "migra")
	chk(int(c3.data.pts) == 600, "migracion conserva puntos del jugador: " + str(c3.data.pts))
	chk(int(c3.data.carry) == 600, "carry inicial 600")
	for p in c3.data.pool:
		chk(int(p.pts) >= 1200, "rival reescalado")
	c3.end_season()
	chk(int(c3.data.pts) == 300, "carry se reduce a la mitad: " + str(c3.data.pts))
	c3.end_season()
	chk(int(c3.data.pts) == 150, "y otra vez: " + str(c3.data.pts))
	# 6) reinicio
	var c4 := Career.new()
	c4.new_career("R")
	chk(int(c4.data.pts) == 0 and c4.my_rank() == 1000 and c4.data.prev.is_empty(), "carrera nueva limpia")
	print("FALLOS: ", fails)
	Career.delete_save()
	quit(1 if fails > 0 else 0)
