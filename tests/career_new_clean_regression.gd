extends SceneTree
# Carrera nueva desde el menu con estado limpio (sin guardado): crear jugador,
# pulsar JUGAR TORNEO. El test preserva y restaura la partida real del jugador.
var m
var _paths: Array = []
var _had: Dictionary = {}

func _initialize(): call_deferred("run")

func _snapshot() -> void:
	_paths = [Career.SAVE_PATH, Career.SAVE_BAK, Career.SAVE_TMP]
	for p in _paths:
		var abs: String = ProjectSettings.globalize_path(String(p))
		_had[p] = FileAccess.file_exists(abs)
		if _had[p]:
			DirAccess.copy_absolute(abs, abs + ".preserve")
		if FileAccess.file_exists(abs):
			DirAccess.remove_absolute(abs)

func _restore() -> void:
	for p in _paths:
		var abs: String = ProjectSettings.globalize_path(String(p))
		if FileAccess.file_exists(abs):
			DirAccess.remove_absolute(abs)
		if bool(_had.get(p, false)) and FileAccess.file_exists(abs + ".preserve"):
			DirAccess.copy_absolute(abs + ".preserve", abs)
		if FileAccess.file_exists(abs + ".preserve"):
			DirAccess.remove_absolute(abs + ".preserve")

func ck(c: bool, msg: String) -> void:
	if not c:
		print("FAIL ", msg)
		_restore()
		quit(1)

func find_btn(n: Node, txt: String) -> Button:
	if n is Button and n.text == txt:
		return n
	for c in n.get_children():
		var r: Button = find_btn(c, txt)
		if r != null:
			return r
	return null

func run():
	_snapshot()
	m = load("res://scripts/main.gd").new()
	root.add_child(m)
	await process_frame
	await process_frame
	ck(m.career == null, "estado limpio: sin carrera")
	m.menus.show_create()
	await process_frame
	var b: Button = find_btn(m.menus, "EMPEZAR CARRERA")
	ck(b != null, "boton EMPEZAR CARRERA")
	b.pressed.emit()
	await process_frame
	ck(m.menus.career != null, "el menu crea la carrera")
	var e0: float = m.menus.career.energy()
	m._on_career_match()
	await process_frame
	await process_frame
	ck(m.career != null and m.career == m.menus.career, "main toma la carrera del menu")
	ck(m.career.data.tour != null, "inscrito en el torneo")
	ck(m.career.energy() == e0 - 15.0, "cobra 15 de energia una vez")
	ck(m.in_career_match, "partido de carrera en marcha")
	print("PASS carrera nueva desde menu limpio: inscribe y empieza partido")
	m.queue_free()
	await process_frame
	m = load("res://scripts/main.gd").new()
	root.add_child(m)
	await process_frame
	await process_frame
	ck(m.career != null, "carga el guardado existente")
	print("PASS guardado existente se carga tras reinicio")
	m.queue_free()
	await process_frame
	_restore()
	quit(0)
