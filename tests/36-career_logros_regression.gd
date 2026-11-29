extends SceneTree
# Carrera nueva: sin partidos no hay logros; con progreso real aparecen.
func _initialize(): call_deferred("run")
func _texts(n: Node, out: Array) -> void:
	if n is Label:
		out.append((n as Label).text)
	for c in n.get_children():
		_texts(c, out)
func run():
	var sfx := SoundKit.new()
	root.add_child(sfx)
	var menus := GameMenus.new(sfx)
	root.add_child(menus)
	await process_frame
	var c := Career.new()
	c.new_career("Logros")
	menus.career = c
	var t: Array = []
	_texts(menus._career_history_card(), t)
	var j := " | ".join(t)
	var bad := false
	for k in ["TOP 200", "TOP 100", "CONVOCATORIA", "PRIMER TÍTULO"]:
		if j.find(k) >= 0:
			bad = true
			print("FAIL logro indebido: ", k)
	if j.find("#1000") < 0:
		bad = true
		print("FAIL no muestra #1000: ", j)
	c.data.won = 3
	# la curva de ranking v3 ya no da TOP 100 con 400 pts: se sube hasta que el ranking real lo permita
	c.data.pts = 400
	while c.my_rank() > 100 and int(c.data.pts) < 100000:
		c.data.pts = int(c.data.pts) + 100
	c.data.facts.best_rank = c.my_rank()
	t = []
	_texts(menus._career_history_card(), t)
	j = " | ".join(t)
	if j.find("TOP 200") < 0 or j.find("TOP 100") < 0:
		bad = true
		print("FAIL no aparecen logros con progreso: ", j)
	Career.delete_save()
	print("career_logros_regression ", "FALLO" if bad else "OK")
	quit(1 if bad else 0)
