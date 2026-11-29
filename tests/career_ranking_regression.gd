extends SceneTree

var fails := 0
func chk(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", msg)

func _sim(win_mode: int, seasons: int) -> Array:
	# win_mode: 0 siempre pierde en 1a ronda, 1 gana todo, 2 gana 1 ronda menos que el cuadro (finalista)
	var c := Career.new()
	c.new_career("Sim")
	var log: Array = []
	for s in seasons:
		var entered := 0
		var locked := 0
		var guard := 0
		while int(c.data.tIdx) < c.cal().size() and guard < 400:
			guard += 1
			while int(c.data.week) < c.tourn_week():
				# entrena solo si queda energia para el torneo (si no, un entreno de mas hace perder la cita: decision del jugador, no del calendario)
				if randi() % 2 == 0 or c.energy() < c.tourn_cost(int(c.data.tIdx)) + Career.TRAIN_COST + 5:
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
				var wins: int = 0 if win_mode == 0 else (T.rounds if win_mode == 1 else T.rounds - 1)
				if win_mode == 3:
					wins = 0
					while wins < T.rounds and randf() < 0.55:
						wins += 1
				c.finish_tournament(wins)
				entered += 1
			else:
				if not c.rank_ok(int(c.data.tIdx)):
					locked += 1
				c.rest_week()
		log.append({"season": s + 1, "rank_end": c.my_rank(), "pts": c.data.pts, "entered": entered, "locked": locked, "titles": c.data.titles})
		c.end_season()
		log[-1]["rank_next_start"] = c.my_rank()
	return log

func _init() -> void:
	randomize()
	var c := Career.new()
	c.new_career("Nuevo")
	chk(c.is_v3(), "carrera nueva usa calendario 2")
	chk(c.my_rank() == 1000, "empieza en #1000, sale " + str(c.my_rank()))
	chk(int(c.data.facts.best_rank) == 1000, "best_rank inicial 1000")
	chk(c.cal().size() == 14 and c.weeks().size() == 14, "14 torneos y 14 semanas")
	# monotonia y empalme
	var prev := 100000
	for pts in range(0, 1200, 5):
		var r := c.rank_for(pts)
		chk(r <= prev, "rank monotono en " + str(pts))
		prev = r
	var low: int = c._lowest_pool_pts()
	chk(c.rank_for(1200) == 25, "con 1200 pts es #25: " + str(c.rank_for(1200)))
	chk(low >= 1200, "ningun rival por debajo del ultimo ancla: " + str(low))
	chk(c.rank_for(low + 1) <= 24, "justo por encima entra en tabla")
	chk(c.rank_for(99999) == 1, "con puntos de sobra es #1")
	print("curva: 0->", c.rank_for(0), " 80->", c.rank_for(80), " 160->", c.rank_for(160), " 240->", c.rank_for(240), " 330->", c.rank_for(330), " 350->", c.rank_for(350))
	# acceso: al principio solo Challenger abiertos
	for i in c.cal().size():
		var t: String = c.cal()[i].t
		var open: bool = c.rank_ok(i)
		chk(open == (t == "C"), "al empezar solo Challenger abierto: " + c.cal()[i].n + " " + str(open))
	c.data.week = 52
	c.data.tIdx = 5  # Copa del Golfo (500), bloqueada
	c.data.energy = 100.0
	chk(not c.can_enter(), "can_enter false con 500 bloqueado")
	chk(c.tourn_status(5).get("locked", false), "tourn_status locked")
	print("estado:", c.tourn_status(5).txt)
	# desbloqueo por umbral exacto
	c.data.pts = 300
	var rq: int = c.rank_req(5)
	chk(c.my_rank() <= rq, "con 300 pts cumple 500 (#" + str(c.my_rank()) + ")")
	chk(c.can_enter(), "can_enter true al cumplir")
	# saltar torneo bloqueado queda anotado
	var c2 := Career.new()
	c2.new_career("Salto")
	c2.data.tIdx = 3
	c2.data.week = c2.tourn_week()
	var msg: String = c2.rest_week()
	chk(msg.find("ranking") >= 0 and c2.data.hist[-1].res == "Sin ranking", "salto por ranking anotado: " + msg)
	# logros: se calculan en menus; aqui la condicion de datos
	chk(int(c.data.won) + int(c.data.lost) == 0, "carrera nueva sin partidos")
	# migracion: partida v2 antigua sin campo cal no cambia
	var old := Career.new()
	old.data = {"v": 2, "name": "Vieja", "stats": {"pw": 3, "sp": 3, "pr": 3}, "free": 3, "season": 2, "tIdx": 4, "pts": 600, "pool": [], "tour": null, "hist": [], "won": 5, "lost": 2, "titles": 1}
	for p in Career.POOL0:
		old.data.pool.append({"n": p[0], "r": p[1], "pts": p[2], "sty": int(p[3])})
	old.migrate_v2()
	chk(not old.is_v3(), "partida vieja sigue en calendario 1")
	chk(old.cal().size() == 10 and old.weeks()[4] == 24, "calendario viejo intacto")
	chk(int(old.data.week) == 24, "semana vieja calculada con WEEKS viejas: " + str(old.data.week))
	var st := old.standings()
	var exp := 0
	for i in st.size():
		if st[i].me:
			exp = i + 1
	chk(old.my_rank() == exp, "ranking viejo = posicion en tabla de 25")
	for i in 10:
		chk(old.rank_ok(i), "viejo sin bloqueo " + str(i))
	chk(not old.data.has("cal"), "no se ha escrito campo cal en la vieja")
	# migracion real con archivos: el guardado original no se modifica y queda copia
	var legacy: Dictionary = old.data.duplicate(true)
	legacy["week"] = 24
	legacy["tIdx"] = 4
	legacy["pts"] = 600
	legacy["facts"] = {"champs": [], "finals": 0, "best_rank": 7, "streak": 0, "best_streak": 0, "titles_by_tier": {}, "skipped": 0, "since_season": 2}
	legacy["energy"] = 100.0
	legacy["form"] = 50.0
	var txt: String = JSON.stringify(legacy)
	if FileAccess.file_exists(Career.SAVE_BACKUP_V2):
		DirAccess.remove_absolute(Career.SAVE_BACKUP_V2)
	var f := FileAccess.open(Career.SAVE_PATH, FileAccess.WRITE)
	f.store_string(txt)
	f.close()
	var up := Career.load_saved()
	chk(up != null and up.is_v3(), "carga y sube a calendario nuevo")
	chk(int(up.data.pts) == 600 and int(up.data.season) == 2 and int(up.data.won) == 5 and int(up.data.stats.pw) == 3, "conserva puntos, temporada y progreso")
	chk(int(up.data.tIdx) == 4 and up.weeks()[4] == 15 or up.tourn_week() >= int(up.data.week), "tIdx apunta a un torneo aun por jugar: " + str(up.data.tIdx) + " sem " + str(up.data.week) + " torneo sem " + str(up.tourn_week()))
	chk(FileAccess.file_exists(Career.SAVE_BACKUP_V2), "copia de seguridad creada")
	chk(FileAccess.get_file_as_string(Career.SAVE_BACKUP_V2) == txt, "la copia es identica al original")
	chk(FileAccess.get_file_as_string(Career.SAVE_PATH) != "" , "guardado presente")
	print("migrado: rank ", up.my_rank(), " tIdx ", up.data.tIdx, " semana ", up.data.week, " best_rank ", up.data.facts.best_rank)
	# con torneo en curso no se toca
	var mid: Dictionary = legacy.duplicate(true)
	mid["tour"] = {"idx": 3, "round": 1, "opps": ["a", "b", "c"], "field": []}
	var f2 := FileAccess.open(Career.SAVE_PATH, FileAccess.WRITE)
	f2.store_string(JSON.stringify(mid))
	f2.close()
	var up2 := Career.load_saved()
	chk(up2 != null and not up2.is_v3(), "con torneo en curso no se migra")
	DirAccess.remove_absolute(Career.SAVE_BACKUP_V2)
	Career.delete_save()
	# identidad de torneo: historial por nombre, sin repetir torneo ya jugado, doble reapertura y torneo viejo terminado antes de migrar
	var lgd: Dictionary = legacy.duplicate(true)
	lgd["week"] = 10
	lgd["tIdx"] = 2
	lgd["hist"] = [{"n": "Challenger del Sur", "t": "C", "res": "¡Campeón!", "pts": 80}, {"n": "Open Costa Azul", "t": "250", "res": "Finalista", "pts": 150}]
	lgd["facts"]["champs"] = [{"season": 2, "n": "Challenger del Sur", "t": "C", "champ": "Vieja", "res": "¡Campeón!", "pts": 80}]
	lgd["facts"]["titles_by_tier"] = {"C": 1}
	lgd["titles"] = 1
	var lgtxt: String = JSON.stringify(lgd)
	if FileAccess.file_exists(Career.SAVE_BACKUP_V2):
		DirAccess.remove_absolute(Career.SAVE_BACKUP_V2)
	var f3 := FileAccess.open(Career.SAVE_PATH, FileAccess.WRITE)
	f3.store_string(lgtxt)
	f3.close()
	var m1 := Career.load_saved()
	chk(m1.is_v3(), "migra")
	chk(m1.cal()[int(m1.data.tIdx)].n != "Open Costa Azul" and m1.cal()[int(m1.data.tIdx)].n != "Challenger del Sur", "no repite torneos jugados: " + m1.cal()[int(m1.data.tIdx)].n)
	var ia: int = -1
	for i in m1.cal().size():
		if m1.cal()[i].n == "Open Costa Azul":
			ia = i
	chk(ia < int(m1.data.tIdx) and m1.tourn_status(ia).txt.find("Finalista") >= 0, "resultado enlazado por nombre: " + str(m1.tourn_status(ia).txt))
	chk(int(m1.data.titles) == 1 and int(m1.data.facts.titles_by_tier.C) == 1 and m1.data.facts.champs[0].n == "Challenger del Sur" and m1.tourn_history("Challenger del Sur").size() == 1, "titulos y campeones intactos por nombre")
	chk(FileAccess.get_file_as_string(Career.SAVE_BACKUP_V2) == lgtxt, "backup identico al original")
	m1.save()
	var m2 := Career.load_saved()
	m2.save()
	var m3 := Career.load_saved()
	chk(m3.is_v3() and int(m3.data.tIdx) == int(m1.data.tIdx) and int(m3.data.pts) == 600 and m3.data.hist.size() == 2, "guardar/reabrir dos veces estable")
	chk(FileAccess.get_file_as_string(Career.SAVE_BACKUP_V2) == lgtxt, "backup sigue intacto tras 2 reaperturas")
	DirAccess.remove_absolute(Career.SAVE_BACKUP_V2)
	# torneo viejo en curso: se termina con el calendario viejo y luego migra
	var lt: Dictionary = lgd.duplicate(true)
	lt["tIdx"] = 1
	lt["week"] = 8
	lt["hist"] = [{"n": "Challenger del Sur", "t": "C", "res": "Finalista", "pts": 56}]
	var old2 := Career.new()
	old2.data = lt
	old2.start_tournament()
	chk(not old2.is_v3() and old2.cal()[1].n == "Open Costa Azul", "torneo viejo arranca con calendario viejo")
	var txt_mid: String = FileAccess.get_file_as_string(Career.SAVE_PATH)
	var f4 := FileAccess.open(Career.SAVE_PATH, FileAccess.WRITE)
	f4.store_string(JSON.stringify(old2.data))
	f4.close()
	var ld := Career.load_saved()
	chk(not ld.is_v3() and ld.data.tour != null, "con torneo en curso no migra")
	ld.on_career_end(true); ld.on_career_end(true); ld.on_career_end(true)
	chk(ld.data.tour == null and not ld.is_v3(), "termina el torneo viejo con su calendario")
	chk(ld.data.facts.champs[-1].n == "Open Costa Azul", "campeon registrado con nombre del torneo viejo")
	var pre: String = FileAccess.get_file_as_string(Career.SAVE_PATH)
	var ld2 := Career.load_saved()
	chk(ld2.is_v3(), "tras terminar, migra")
	chk(FileAccess.get_file_as_string(Career.SAVE_BACKUP_V2) == pre, "backup = estado justo antes de migrar")
	chk(ld2.data.facts.champs[-1].n == "Open Costa Azul" and ld2.data.hist[-1].n == "Open Costa Azul", "copa/historial siguen en Open Costa Azul")
	DirAccess.remove_absolute(Career.SAVE_BACKUP_V2)
	Career.delete_save()
	# temporadas completas
	for mode in [0, 3, 3, 2, 1]:
		var lg := _sim(mode, 4)
		print("modo ", mode, ": ", JSON.stringify(lg))
		chk(int(lg[0].entered) >= 3, "modo " + str(mode) + " siempre entra al menos en los 3 Challenger: " + str(lg[0].entered))
	print("career_ranking_regression ", "OK" if fails == 0 else "FALLOS " + str(fails))
	quit(1 if fails > 0 else 0)
