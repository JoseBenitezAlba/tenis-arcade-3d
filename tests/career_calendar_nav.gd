extends SceneTree
# Navegación completa del calendario (carrera nueva #1000): teclado/mando con ui_down, scroll con rueda,
# arrastre táctil y pulsación real. Comprueba foco, scroll y ficha.
func _initialize(): call_deferred("run")
func _key(code):
	for pr in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pr
		Input.parse_input_event(e)
		await process_frame
func _tn(b) -> String:
	return String(b.get_meta("torneo", "")) if b.has_meta("torneo") else b.text
func _find_scroll(n: Node) -> ScrollContainer:
	if n is ScrollContainer:
		return n
	for c in n.get_children():
		var r := _find_scroll(c)
		if r != null:
			return r
	return null
func run():
	var sfx := SoundKit.new()
	root.add_child(sfx)
	var m := GameMenus.new(sfx)
	root.add_child(m)
	for i in 4:
		await process_frame
	var c := Career.new()
	c.new_career("Test Nav")
	m.career = c
	m.show_calendar()
	for i in 6:
		await process_frame
	var sc := _find_scroll(m.root_box)
	assert(sc != null)
	var fo0 = root.gui_get_focus_owner()
	print("focus0=", _tn(fo0) if fo0 else "none")
	for i in 13:
		await _key(KEY_DOWN)
		await process_frame
	var fo = root.gui_get_focus_owner()
	print("focus after 13 downs=", _tn(fo) if fo else "none", " scroll=", sc.scroll_vertical)
	assert(fo != null and "Finales" in _tn(fo))
	assert(sc.scroll_vertical > 0)
	# La ficha sigue al foco
	var found := false
	for l in m.root_box.find_children("*", "Label", true, false):
		if "Finales del Circuito" in (l as Label).text:
			found = true
	assert(found)
	for i in 13:
		await _key(KEY_UP)
		await process_frame
	fo = root.gui_get_focus_owner()
	print("focus after 13 ups=", _tn(fo), " scroll=", sc.scroll_vertical)
	assert("Challenger del Sur" in _tn(fo) and sc.scroll_vertical == 0)
	# Rueda del ratón
	var w := InputEventMouseButton.new()
	w.button_index = MOUSE_BUTTON_WHEEL_DOWN
	w.pressed = true
	w.position = sc.global_position + Vector2(100, 100)
	w.global_position = w.position
	root.push_input(w)
	await process_frame
	await process_frame
	print("scroll tras rueda=", sc.scroll_vertical)
	assert(sc.scroll_vertical > 0)
	# Arrastre táctil: no verificable en xvfb sin pantalla táctil; queda como prueba pendiente en dispositivo.
	# Enter sobre un torneo bloqueado no inscribe
	var before = c.data.tour
	await _key(KEY_ENTER)
	assert(c.data.tour == before)
	print("PASS calendar nav")
	quit(0)
