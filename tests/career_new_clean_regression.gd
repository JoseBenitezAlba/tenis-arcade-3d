extends SceneTree
# Carrera nueva desde el menu con estado limpio (sin guardado): crear jugador, pulsar JUGAR TORNEO.
var m
func ck(c:bool,msg:String):
	if not c:
		print('FAIL ',msg);quit(1)
func find_btn(n:Node,txt:String):
	if n is Button and n.text==txt:return n
	for c in n.get_children():
		var r=find_btn(c,txt)
		if r!=null:return r
	return null
func _initialize():call_deferred('run')
func run():
	for p in [Career.SAVE_PATH,Career.SAVE_BAK,Career.SAVE_TMP]:
		if FileAccess.file_exists(p):DirAccess.remove_absolute(p)
	m=load('res://scripts/main.gd').new();root.add_child(m)
	await process_frame;await process_frame
	ck(m.career==null,'estado limpio: sin carrera')
	m.menus.show_create();await process_frame
	var b=find_btn(m.menus,'EMPEZAR CARRERA')
	ck(b!=null,'boton EMPEZAR CARRERA')
	b.pressed.emit();await process_frame
	ck(m.menus.career!=null,'el menu crea la carrera')
	var e0:float=m.menus.career.energy()
	m._on_career_match();await process_frame;await process_frame
	ck(m.career!=null and m.career==m.menus.career,'main toma la carrera del menu')
	ck(m.career.data.tour!=null,'inscrito en el torneo')
	ck(m.career.energy()==e0-15.0,'cobra 15 de energia una vez')
	ck(m.in_career_match,'partido de carrera en marcha')
	print('PASS carrera nueva desde menu limpio: inscribe y empieza partido')
	# Con guardado existente: reinicio de Main y jugar
	m.queue_free();await process_frame
	m=load('res://scripts/main.gd').new();root.add_child(m)
	await process_frame;await process_frame
	ck(m.career!=null,'carga el guardado existente')
	print('PASS guardado existente se carga tras reinicio')
	quit(0)
