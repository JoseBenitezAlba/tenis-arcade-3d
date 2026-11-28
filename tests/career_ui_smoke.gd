extends SceneTree
# Humo del rediseño de carrera: las cinco pantallas deben construirse sin
# errores y con contenido, sin tocar la partida guardada del jugador.
func _initialize(): call_deferred("run")

func _sample() -> Career:
	var c := Career.new()
	var pool := []
	for p in Career.POOL0:
		pool.append({"n": p[0], "r": p[1], "pts": p[2], "sty": int(p[3]) if p.size() > 3 else 1})
	c.data = {
		"v": 2, "name": "Jose Manuel", "stats": {"pw": 4, "sp": 5, "pr": 4}, "free": 3,
		"season": 1, "tIdx": 4, "pts": 420, "pool": pool, "tour": null,
		"hist": [
			{"n": "Challenger del Sur", "t": "C", "res": "¡Campeón!", "pts": 80},
			{"n": "Open Costa Azul", "t": "250", "res": "Finalista", "pts": 150},
		],
		"won": 22, "lost": 14, "titles": 1,
		"energy": 78.0, "form": 64.0, "week": 22,
		"facts": {
			"champs": [
				{"season": 1, "n": "ATP 250 Buenos Aires", "t": "250", "champ": "Jose Manuel", "res": "¡Campeón!", "pts": 250},
			],
			"finals": 2, "best_rank": 18, "streak": 3, "best_streak": 5,
			"titles_by_tier": {"250": 1}, "skipped": 0, "since_season": 1,
		},
	}
	c.migrate_v2()
	return c

func _check(menus: GameMenus, label: String) -> void:
	await process_frame
	assert(menus.root_box != null)
	assert(menus.root_box.get_child_count() > 0)
	print("PASS career ui ", label, " children=", menus.root_box.get_child_count())

func run():
	var sfx := SoundKit.new()
	root.add_child(sfx)
	var menus := GameMenus.new(sfx)
	root.add_child(menus)
	for i in 4:
		await process_frame
	menus.career = _sample()
	assert(menus._career_news_items().size() >= 3)
	menus.show_hub("")
	await _check(menus, "hub")
	menus.show_career_news()
	await _check(menus, "news")
	menus.show_calendar()
	await _check(menus, "calendar")
	menus.show_trophies()
	await _check(menus, "trophies")
	menus.show_training_select()
	await _check(menus, "training")
	menus.show_player()
	await _check(menus, "player")
	var field := []
	for p in Career.POOL0.slice(0, 15):
		field.append(p[0])
	menus.career.data.tour = {"idx": 4, "round": 1, "opps": ["Alex Zvereff", "Carlos Alcaca", "Janiel Sinnar", "Novak Djokovitz"], "field": field}
	menus.show_career_bracket()
	await _check(menus, "bracket")
	menus.queue_free()
	sfx.queue_free()
	await process_frame
	print("PASS career ui smoke")
	quit(0)
