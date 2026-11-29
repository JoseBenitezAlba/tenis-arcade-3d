extends SceneTree
# Capturas del calendario (nueva carrera #1000, bloqueado, y con titulos reales). No toca el guardado real.
func _initialize(): call_deferred("run")
func _shot(label):
	for k in 14:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/cq2/cal_" + label + ".png")
func run():
	DirAccess.make_dir_recursive_absolute("/tmp/cq2")
	var sfx := SoundKit.new()
	root.add_child(sfx)
	var m := GameMenus.new(sfx)
	root.add_child(m)
	for i in 4:
		await process_frame
	var c := Career.new()
	c.new_career("Jose Manuel")
	m.career = c
	m.show_calendar(0)
	await _shot("abierto")
	m.show_calendar(6)
	await _shot("bloqueado")
	m.show_calendar(13)
	for k in 40:
		await process_frame
	await _shot("ultimo")
	var sc: ScrollContainer = null
	var q: Array = [m]
	while q.size() > 0:
		var n = q.pop_back()
		for ch in n.get_children():
			q.append(ch)
		if n is ScrollContainer and n.get_child_count() > 0 and n.get_child(0).get_child_count() == 14:
			sc = n
	print("scroll_ultimo=", sc.scroll_vertical if sc else -1)
	assert(sc != null and sc.scroll_vertical > 0)
	for k in 2:
		while int(c.data.week) < c.tourn_week():
			c.rest_week()
		c.pay_tournament()
		c.start_tournament()
		var T: Dictionary = Career.TIERS[c.cal()[c.data.tour.idx].t]
		c.data.won += T.rounds
		c.finish_tournament(T.rounds)
		c.data.energy = 100.0
	m.show_calendar(0)
	await _shot("con_historial")
	print("PASS cal capture")
	quit()
