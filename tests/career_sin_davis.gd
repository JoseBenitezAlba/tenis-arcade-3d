extends SceneTree
# La Copa Davis no es jugable: ninguna noticia ni logro debe anunciar convocatoria, aunque haya titulos o buen ranking.
func _initialize(): call_deferred("run")
func run():
	var sfx := SoundKit.new()
	root.add_child(sfx)
	var m := GameMenus.new(sfx)
	root.add_child(m)
	await process_frame
	var c := Career.new()
	c.new_career("T")
	m.career = c
	var bad := 0
	for case in [[0, 0], [2, 353], [5, 12]]:
		c.data.titles = case[0]
		c.data.pts = 0 if case[1] == 353 else (5000 if case[1] == 12 else 0)
		c.data.won = 6
		for it in m._career_news_items():
			var txt := (String(it.title) + String(it.body) + String(it.tag)).to_upper()
			if "DAVIS" in txt or "EVENTO ESPECIAL" in txt or "CONVOCAD" in txt:
				bad += 1
				print("FAIL noticia anuncia Davis con titulos=", case[0], ": ", it.title)
	print("rank final probado=", c.my_rank(), " fallos=", bad)
	Career.delete_save()
	quit(1 if bad > 0 else 0)
