extends SceneTree
# Navegación del calendario con eventos de teclado reales inyectados en el viewport (SINTÉTICO: no es un mando ni un teclado físico).
func _initialize():call_deferred('run')
func ck(c:bool):
	if not c:
		print('FAIL');quit(1)
func key(k:int):
	for pressed in [true,false]:
		var e:=InputEventKey.new();e.keycode=k;e.physical_keycode=k;e.pressed=pressed
		root.push_input(e)
	await process_frame;await process_frame
func tn(b)->String:
	return String(b.get_meta('torneo','')) if b.has_meta('torneo') else b.text
func run():
	var sfx=SoundKit.new();root.add_child(sfx)
	var menus=GameMenus.new(sfx);root.add_child(menus)
	var c:=Career.new();c.new_career('Input')
	c.data.week=c.weeks()[0];c.data.energy=100.0
	menus.show_menu(c);menus.show_calendar()
	await process_frame;await process_frame
	var f0=root.gui_get_focus_owner()
	ck(f0!=null and 'Challenger del Sur' in tn(f0))
	var fired:=[0]
	menus.play_career_match.connect(func():fired[0]+=1)
	await key(KEY_DOWN)
	var f1=root.gui_get_focus_owner()
	ck(f1!=f0 and 'Costa Dorada' in tn(f1))
	print('PASS bajar foco cambia de torneo: ',tn(f1))
	await key(KEY_UP)
	print('DBG foco tras UP: ',tn(root.gui_get_focus_owner()))
	ck('Challenger del Sur' in tn(root.gui_get_focus_owner()))
	await key(KEY_RIGHT)
	var fo=root.gui_get_focus_owner()
	print('DBG foco tras RIGHT: ',fo.text if fo is Button else fo)
	ck(fo is Button and 'INSCRIBIRSE' in fo.text)
	await key(KEY_ENTER)
	ck(fired[0]==1)
	print('PASS Enter en INSCRIBIRSE emite play_career_match (',fired[0],')')
	# sin energía, el botón no existe
	c.data.energy=5.0;menus.show_calendar();await process_frame;await process_frame
	var found:=false
	var q:=[menus]
	while q.size()>0:
		var n=q.pop_back()
		for ch in n.get_children():q.append(ch)
		if n is Button and 'INSCRIBIRSE' in n.text:found=true
	ck(not found)
	print('PASS sin energía no hay INSCRIBIRSE')
	Career.delete_save();quit(0)
