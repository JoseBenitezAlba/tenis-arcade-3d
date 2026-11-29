extends SceneTree
# Capturas de una carrera NUEVA (arranca en #1000), sin tocar el guardado real.
func _initialize(): call_deferred("run")
func _shot(m, label):
	for k in 14:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/cq3/n1000_" + label + ".png")
func run():
	DirAccess.make_dir_recursive_absolute("/tmp/cq3")
	var sfx := SoundKit.new()
	root.add_child(sfx)
	var m := GameMenus.new(sfx)
	root.add_child(m)
	for i in 4:
		await process_frame
	var c := Career.new()
	c.new_career("Jose Manuel")
	m.career = c
	print("rank=", c.my_rank(), " cal=", c.cal())
	assert(c.my_rank() == 1000)
	m.show_hub("")
	await _shot(m, "hub")
	m.show_career_news()
	await _shot(m, "news_debut")
	m.show_calendar(5)
	await _shot(m, "cal_locked")
	m.show_calendar(0)
	await _shot(m, "cal_open")
	m.show_trophies()
	await _shot(m, "trophies")
	# vitrina con titulos reales: se juegan dos Challenger por el flujo de produccion (inscribir, ganar rondas, cerrar torneo)
	for k in 2:
		while int(c.data.week) < c.tourn_week():
			c.rest_week()
		c.pay_tournament()
		c.start_tournament()
		var T: Dictionary = Career.TIERS[c.cal()[c.data.tour.idx].t]
		c.data.won += T.rounds
		c.finish_tournament(T.rounds)
		c.data.energy = 100.0
	m.show_trophies()
	await _shot(m, "trophies_con_titulos")
	var nvp := 0
	for ch in m.get_children():
		if ch is SubViewport:
			nvp += 1
	print("SubViewports de trofeos vivos tras hornear: ", nvp)
	var champs_bak: Array = c.data.facts.champs.duplicate(true)
	for tt in ["GS", "1000", "500", "250", "F"]:
		c.data.facts.champs.append({"season": 2, "n": "Prueba " + tt, "t": tt, "champ": String(c.data.name), "res": "¡Campeón!", "pts": 1})
	m.show_trophies()
	await _shot(m, "trophies_variadas")
	c.data.facts.champs = champs_bak
	m.show_career_news()
	await _shot(m, "news")
	m.show_training_select()
	await _shot(m, "training")
	while int(c.data.week) < c.tourn_week():
		c.rest_week()
	c.pay_tournament()
	c.start_tournament()
	m.show_career_bracket()
	await _shot(m, "bracket")
	var saved_tour = c.data.tour.duplicate(true)
	var mi := -1
	for ii in c.cal().size():
		if String(c.cal()[ii].t) == "1000":
			mi = ii
			break
	var longs := ["Alejandro Davidovich Fokina", "Juan Martín del Potro Aguirre", "Stefanos Tsitsipasss Papadakis", "Carlos Alcaraz-Garfia Ferrero"]
	c.data.tour = {"idx": mi, "round": 3, "opps": longs, "field": longs}
	m.show_career_bracket()
	await _shot(m, "bracket_final_largos")
	c.data.tour = {"idx": mi, "round": 0, "opps": longs, "field": longs}
	m.show_career_bracket()
	await _shot(m, "bracket_4rondas_inicio")
	c.data.tour = saved_tour
	m.show_over(true, 2, 1, "Alejandro Davidovich Fokina", {"msg": "¡CAMPEÓN! Ganas Masters 1000 de Roma. +1000 puntos.", "ok": true}, true)
	await _shot(m, "over_campeon")
	m.show_career_bracket()
	m.show_over(true, 2, 0, "Jakub Mensikk", {"msg": "¡Victoria! Pasas a Semifinal (Challenger Ciudad Jardín). +2 puntos de mejora.", "ok": true}, true, [{"aces": 4, "winners": 12, "errors": 9, "df": 1, "first_in": 30, "first_total": 45, "max_serve": 171, "points": 48}, {"aces": 1, "winners": 7, "errors": 14, "df": 3, "first_in": 24, "first_total": 50, "max_serve": 163, "points": 31}], 11)
	await _shot(m, "over")
	m.show_over(false, 0, 2, "Alejandro Davidovich Fokina", {"msg": "Derrota. Quedas fuera del Challenger Ciudad Jardín.", "ok": false}, true, [{"aces": 4, "winners": 12, "errors": 9, "df": 1, "first_in": 30, "first_total": 45, "max_serve": 171, "points": 48}, {"aces": 1, "winners": 7, "errors": 14, "df": 3, "first_in": 24, "first_total": 50, "max_serve": 163, "points": 31}], 11)
	await _shot(m, "over_derrota")
	m.show_player()
	await _shot(m, "player")
	print("PASS new1000 capture")
	quit(0)
