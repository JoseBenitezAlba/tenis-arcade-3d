extends SceneTree
# Hub: foco visible y navegacion con teclado (SINTETICO: eventos de teclado en el viewport). Capturas en /tmp/cq3.
func _initialize(): call_deferred("run")
func key(k: int):
	for pr in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k
		e.physical_keycode = k
		e.pressed = pr
		root.push_input(e)
	for i in 6:
		await process_frame
func shot(label: String):
	for i in 8:
		await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/cq3/foco_" + label + ".png")
func ck(c: bool, msg: String):
	if not c:
		print("FAIL ", msg)
		quit(1)
func run():
	DirAccess.make_dir_recursive_absolute("/tmp/cq3")
	var sfx := SoundKit.new()
	root.add_child(sfx)
	var m := GameMenus.new(sfx)
	root.add_child(m)
	for i in 4:
		await process_frame
	var c := Career.new()
	c.new_career("Foco")
	c.data.week = c.weeks()[0]
	m.career = c
	m.show_hub("")
	await shot("hub_0")
	var f0 = root.gui_get_focus_owner()
	ck(f0 is Button, "hay foco inicial en el hub")
	await key(KEY_RIGHT)
	await shot("hub_1")
	var f1 = root.gui_get_focus_owner()
	ck(f1 != f0 and f1 is Button, "derecha mueve el foco a otra tarjeta")
	await key(KEY_RIGHT)
	await shot("hub_2")
	var f2 = root.gui_get_focus_owner()
	ck(f2 != f1, "derecha mueve a la tercera")
	await key(KEY_DOWN)
	var f3 = root.gui_get_focus_owner()
	ck(f3 != f2 and f3 is Button, "abajo sale de las tarjetas")
	print("PASS hub foco/teclado: ", f0.get_class(), " > ", f1.get_class(), " > ", f2.get_class(), " > ", f3.text)
	m.show_calendar(0)
	await shot("cal_0")
	await key(KEY_DOWN)
	await shot("cal_1")
	m.show_trophies()
	await shot("trofeos")
	var ft = root.gui_get_focus_owner()
	print("trofeos foco: ", ft.text if ft is Button else str(ft))
	ck(ft is Button and ft.text == "TROFEOS", "vitrina con foco en su pestaña")
	await key(KEY_LEFT)
	var ft2 = root.gui_get_focus_owner()
	ck(ft2 is Button and ft2.text == "CALENDARIO", "izquierda en la barra va a CALENDARIO")
	print("PASS foco nav")
	Career.delete_save()
	quit(0)
