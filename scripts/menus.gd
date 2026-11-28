class_name GameMenus
extends Control

const VERSION: = "v0.236 RC7 - 25NOV"

signal quick_match(surface: String, diff: int, sets: int, tod: int, style: int)
signal play_career_match
signal play_training
signal play_tournament
signal tourney_play_match
signal rematch
signal back_to_menu
signal career_deleted
signal pad_invert(axis_x: bool, inverted: bool)

const DIFFS: = ["FÁCIL", "NORMAL", "DIFÍCIL"]
var surface: = "clay"
var diff: = 1
var sets: = 1
var tod: = 0
var style: = 0
var career: Career
var tab: = "cal"
var career_msg: = ""
var career_msg_ok: = true
var training_from: = "career"
var training_mode: = "cans"
var pad_inv_x: = false
var pad_inv_y: = false
var root_box: VBoxContainer
var sfx: SoundKit
var focus_first: Control

func _init(p_sfx: SoundKit) -> void :
	sfx = p_sfx

func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: = TextureRect.new()
	var grad: = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.52, 1.0])
	grad.colors = PackedColorArray([Color("#15265a"), Color("#080d1e"), Color("#03050c")])
	var gt: = GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 4
	gt.height = 256
	bg.texture = gt
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var vg: = TextureRect.new()
	var vgrad: = Gradient.new()
	vgrad.offsets = PackedFloat32Array([0.0, 0.58, 1.0])
	vgrad.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.06), Color(0, 0, 0, 0.62)])
	var vt: = GradientTexture2D.new()
	vt.gradient = vgrad
	vt.fill = GradientTexture2D.FILL_RADIAL
	vt.fill_from = Vector2(0.5, 0.46)
	vt.fill_to = Vector2(0.94, 0.46)
	vt.width = 256
	vt.height = 256
	vg.texture = vt
	vg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vg.stretch_mode = TextureRect.STRETCH_SCALE
	vg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(vg)
	var scroll: = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	var center: = CenterContainer.new()
	center.custom_minimum_size = Vector2(1280, 720)
	scroll.add_child(center)
	root_box = VBoxContainer.new()
	root_box.alignment = BoxContainer.ALIGNMENT_CENTER
	root_box.add_theme_constant_override("separation", 12)
	center.add_child(root_box)
	var vl: = Label.new()
	vl.text = VERSION
	vl.add_theme_font_size_override("font_size", 14)
	vl.add_theme_color_override("font_color", Color(0.62, 0.7, 0.92, 0.5))
	vl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	vl.offset_left = 12
	vl.offset_top = -26
	vl.offset_right = 90
	vl.offset_bottom = -6
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(vl)

func _btn(txt: String, gold: = false, green: = false) -> Button:
	var b: = Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(200, 46)
	b.add_theme_font_size_override("font_size", 20)
	var mk: = func(col: Color, border: Color) -> StyleBoxFlat:
		var s: = StyleBoxFlat.new()
		s.bg_color = col
		s.border_color = border
		s.set_border_width_all(2)
		s.set_corner_radius_all(23)
		s.content_margin_left = 18
		s.content_margin_right = 18
		return s
	if green:
		b.add_theme_stylebox_override("normal", mk.call(Color("#14c25e"), Color("#0a7a3a")))
		b.add_theme_stylebox_override("hover", mk.call(Color("#3ddc82"), Color("#0a7a3a")))
		b.add_theme_stylebox_override("pressed", mk.call(Color("#0e9b4b"), Color("#0a7a3a")))
		b.add_theme_color_override("font_color", Color("#032312"))
		b.add_theme_color_override("font_hover_color", Color("#032312"))
	elif gold:
		b.add_theme_stylebox_override("normal", mk.call(Color("#ffa622"), Color("#a8620a")))
		b.add_theme_stylebox_override("hover", mk.call(Color("#ffc14d"), Color("#a8620a")))
		b.add_theme_stylebox_override("pressed", mk.call(Color("#d98a1a"), Color("#a8620a")))
		b.add_theme_color_override("font_color", Color("#2a1700"))
		b.add_theme_color_override("font_hover_color", Color("#2a1700"))
	else:
		b.add_theme_stylebox_override("normal", mk.call(Color("#121b3a"), Color("#3a4a80")))
		b.add_theme_stylebox_override("hover", mk.call(Color("#1c2a55"), Color("#5a6cb0")))
		b.add_theme_stylebox_override("pressed", mk.call(Color("#0d1430"), Color("#3a4a80")))
		b.add_theme_color_override("font_color", Color("#c9d6ff"))
		b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_stylebox_override("focus", mk.call(Color.TRANSPARENT, Color("#ffd23f")))
	return b

func _title(txt: String, size: = 64, col: = Color("#ffd23f")) -> Label:
	var l: = Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", 8)
	return l

func _sub(txt: String, size: = 15, col: = Color("#9fb3e8")) -> Label:
	var l: = Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _panel() -> PanelContainer:
	var p: = PanelContainer.new()
	var s: = StyleBoxFlat.new()
	s.bg_color = Color("#0b1431")
	s.border_color = Color("#2a3a70")
	s.set_border_width_all(1)
	s.set_corner_radius_all(12)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	p.add_theme_stylebox_override("panel", s)
	return p

func _row(controls: Array) -> HBoxContainer:
	var h: = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 10)
	for c in controls:
		h.add_child(c)
	return h

func _stat_row(a: String, b: String, c: String, head: bool = false) -> HBoxContainer:
	var col: = Color("#ffd23f") if head else Color("#e8eefc")
	var l1: = _sub(a, 15 if not head else 14, col)
	l1.custom_minimum_size = Vector2(260, 0)
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var l2: = _sub(b, 15 if not head else 14, col)
	l2.custom_minimum_size = Vector2(90, 0)
	var l3: = _sub(c, 15 if not head else 14, col)
	l3.custom_minimum_size = Vector2(90, 0)
	return _row([l1, l2, l3])

func _stats_panel(mstats: Array, rally_max: int, cpu_label: String) -> PanelContainer:
	var p: = _panel()
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	var a: Dictionary = mstats[0]
	var b: Dictionary = mstats[1]
	var f0: = str(int(round(100.0 * a.first_in / maxf(1.0, a.first_total)))) + "%"
	var f1: = str(int(round(100.0 * b.first_in / maxf(1.0, b.first_total)))) + "%"
	v.add_child(_stat_row("ESTADÍSTICAS", "TÚ", cpu_label.left(10).to_upper(), true))
	v.add_child(_stat_row("Aces", str(a.aces), str(b.aces)))
	v.add_child(_stat_row("Winners", str(a.winners), str(b.winners)))
	v.add_child(_stat_row("Errores no forzados", str(a.errors), str(b.errors)))
	v.add_child(_stat_row("Dobles faltas", str(a.df), str(b.df)))
	v.add_child(_stat_row("Primer saque", f0, f1))
	v.add_child(_stat_row("Saque más rápido", str(a.max_serve) + " km/h", str(b.max_serve) + " km/h"))
	v.add_child(_stat_row("Puntos ganados", str(a.points), str(b.points)))
	var r: = _sub("Rally más largo: " + str(rally_max) + " golpes", 14, Color("#9fb3e8"))
	v.add_child(_row([r]))
	p.add_child(v)
	return p

func _clear() -> void :
	for c in root_box.get_children():
		c.queue_free()
	focus_first = null

func _opt_group(options: Array, current_idx: int, on_pick: Callable) -> HBoxContainer:
	var h: = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	for i in options.size():
		var b: = _btn(options[i], false)
		b.custom_minimum_size = Vector2(120, 40)
		if i == current_idx:
			b.add_theme_stylebox_override("normal", ( func() -> StyleBoxFlat:
				var s: = StyleBoxFlat.new()
				s.bg_color = Color("#ffa622")
				s.set_corner_radius_all(20)
				return s).call())
			b.add_theme_color_override("font_color", Color("#2a1700"))
		var idx: = i
		b.pressed.connect( func():
			sfx.play("click")
			on_pick.call(idx))
		h.add_child(b)
	return h


func show_menu(p_career: Career) -> void :
	career = p_career
	_clear()
	root_box.add_child(_title("TENIS ARCADE 3D"))
	root_box.add_child(_sub("ELIGE MODO DE JUEGO"))
	var wt: = _btn("WORLD TOUR", true)
	wt.custom_minimum_size = Vector2(340, 52)
	wt.pressed.connect( func():
		sfx.play("click")
		if career != null:
			show_hub("")
		else:
			show_create())
	root_box.add_child(_row([wt]))
	if career != null:
		root_box.add_child(_sub(career.data.name + " · #" + str(career.my_rank()) + " · Temporada " + str(int(career.data.season)), 14, Color("#ffe27a")))
	else:
		root_box.add_child(_sub("Crea tu jugador y conquista el circuito", 14, Color("#ffe27a")))
	var to: = _btn("TORNEO")
	to.custom_minimum_size = Vector2(340, 52)
	to.pressed.connect( func(): sfx.play("click");play_tournament.emit())
	root_box.add_child(_row([to]))
	root_box.add_child(_sub("Cuadro de 8 jugadores: cuartos, semifinal y final", 14))
	var ex: = _btn("EXHIBICIÓN")
	ex.custom_minimum_size = Vector2(340, 52)
	ex.pressed.connect( func(): sfx.play("click");show_exhibition())
	root_box.add_child(_row([ex]))
	root_box.add_child(_sub("Partido suelto: pista, rival, formato y hora a tu gusto", 14))
	var cg: = _btn("MINIJUEGOS")
	cg.custom_minimum_size = Vector2(340, 52)
	cg.pressed.connect( func(): sfx.play("click");show_games())
	root_box.add_child(_row([cg]))
	root_box.add_child(_sub("Juegos de habilidad en la pista", 14))
	root_box.add_child(_sub("AJUSTES DE MANDO", 15, Color("#ffe27a")))
	root_box.add_child(_row([_sub("Eje Y", 14), _opt_group(["NORMAL", "INVERTIDO"], 1 if pad_inv_y else 0, func(i):
		pad_invert.emit(false, i == 1))]))
	root_box.add_child(_row([_sub("Eje X", 14), _opt_group(["NORMAL", "INVERTIDO"], 1 if pad_inv_x else 0, func(i):
		pad_invert.emit(true, i == 1))]))
	root_box.add_child(_sub("Mando: stick mover · A golpe (mantén para cargar) · X globo · B dejada · LB camara · START pausa\nTeclado: WASD/flechas · ESPACIO golpe (mantén para cargar) · Z globo · SHIFT dejada · C camara · P pausa\nAl golpear, el jugador ajusta solo 1-2 pasos hacia la bola; tú controlas el resto del movimiento.", 13, Color("#8ea2d8")))
	wt.grab_focus()


func show_exhibition() -> void :
	_clear()
	root_box.add_child(_title("EXHIBICIÓN", 44))
	root_box.add_child(_sub("PARTIDO SUELTO"))
	root_box.add_child(_row([_sub("Pista", 14), _opt_group(["ARCILLA", "CÉSPED", "DURA"], ["clay", "grass", "hard"].find(surface), func(i):
		surface = ["clay", "grass", "hard"][i]
		show_exhibition())]))
	root_box.add_child(_row([_sub("Rival", 14), _opt_group(DIFFS, diff, func(i):
		diff = i
		show_exhibition())]))
	root_box.add_child(_row([_sub("Formato", 14), _opt_group(["1 SET", "MEJOR DE 3"], sets - 1, func(i):
		sets = i + 1
		show_exhibition())]))
	root_box.add_child(_row([_sub("Hora", 14), _opt_group(["DÍA", "TARDE", "NOCHE"], [0, 2, 1].find(tod), func(i):
		tod = [0, 2, 1][i]
		show_exhibition())]))
	root_box.add_child(_row([_sub("Estilo", 14), _opt_group(["NORMAL", "SAQUE-VOLEA", "CONTRAGOLPE", "POTENCIA"], style, func(i):
		style = i
		show_exhibition())]))
	var play: = _btn("JUGAR", false, true)
	play.custom_minimum_size = Vector2(340, 52)
	play.pressed.connect( func():
		sfx.play("click")
		quick_match.emit(surface, diff, sets, tod, style))
	root_box.add_child(_row([play]))
	var back: = _btn("VOLVER")
	back.pressed.connect( func(): sfx.play("click");show_menu(career))
	root_box.add_child(_row([back]))
	play.grab_focus()


func show_games(msg: = "") -> void :
	_clear()
	root_box.add_child(_title("MINIJUEGOS", 44))
	root_box.add_child(_sub("JUEGOS DE HABILIDAD EN LA PISTA"))
	if msg != "":
		root_box.add_child(_sub(msg, 15, Color("#cfffc9")))
	var t1: = _btn("DERRIBO DE LATAS · SAQUE", false, true)
	t1.custom_minimum_size = Vector2(340, 52)
	t1.pressed.connect( func():
		sfx.play("click")
		training_from = "games"
		training_mode = "cans"
		play_training.emit())
	root_box.add_child(_row([t1]))
	root_box.add_child(_sub("10 saques, 8 latas. Derriba todas las que puedas.", 14))
	var t1b: = _btn("PRECISIÓN · DIANAS EN LAS ESQUINAS", true)
	t1b.custom_minimum_size = Vector2(340, 52)
	t1b.pressed.connect( func():
		sfx.play("click")
		training_from = "games"
		training_mode = "targets"
		play_training.emit())
	root_box.add_child(_row([t1b]))
	root_box.add_child(_sub("10 saques, 4 dianas. Busca las esquinas.", 14))
	var back: = _btn("VOLVER")
	back.pressed.connect( func(): sfx.play("click");show_menu(career))
	root_box.add_child(_row([back]))
	t1.grab_focus()


func show_tourney(st: Dictionary, msg: = "") -> void :
	_clear()
	root_box.add_child(_title("TORNEO", 44))
	var rn: String = ["Cuartos de final", "Semifinal", "FINAL"][st.round]
	var surf_name: String = {"clay": "Arcilla", "grass": "Césped", "hard": "Pista dura"}[st.surface]
	root_box.add_child(_sub(rn.to_upper() + " · " + surf_name + " · " + ("Día" if st.day else "Noche"), 16, Color("#ffe27a")))
	if msg != "":
		var mp: = _panel()
		var ml: = _sub(msg, 15, Color("#cfffc9"))
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ml.custom_minimum_size = Vector2(860, 0)
		mp.add_child(ml)
		root_box.add_child(mp)
	var card: = _panel()
	var vb: = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	card.add_child(vb)
	if st.done:
		vb.add_child(_title("CAMPEÓN: " + st.champion, 30, Color("#ffd23f")))
		if st.results.size() > 0:
			vb.add_child(_sub("Resultados:", 13))
		for r in st.results:
			vb.add_child(_sub(r, 14))
	else:
		for m in st.bracket_text:
			vb.add_child(_sub(m, 16, Color("#ffe27a") if m.find("TÚ") >= 0 else Color("#c9d6ff")))
	root_box.add_child(card)
	var btns: = []
	var focus_btn: Control = null
	if not st.done and not st.eliminated:
		var pb: = _btn("JUGAR PARTIDO", false, true)
		pb.custom_minimum_size = Vector2(260, 52)
		pb.pressed.connect( func(): sfx.play("click");tourney_play_match.emit())
		btns.append(pb)
		focus_btn = pb
	else:
		var nb: = _btn("NUEVO TORNEO", true)
		nb.custom_minimum_size = Vector2(260, 52)
		nb.pressed.connect( func(): sfx.play("click");play_tournament.emit())
		btns.append(nb)
		focus_btn = nb
	var mb: = _btn("MENÚ PRINCIPAL")
	mb.pressed.connect( func(): sfx.play("click");back_to_menu.emit())
	btns.append(mb)
	root_box.add_child(_row(btns))
	if focus_btn:
		focus_btn.grab_focus()


func show_create() -> void :
	_clear()
	root_box.add_child(_title("MODO CARRERA", 44))
	root_box.add_child(_sub("CREA TU JUGADOR"))
	var name_in: = LineEdit.new()
	name_in.max_length = 14
	name_in.placeholder_text = "Tu nombre"
	name_in.text = career.data.name if career != null else ""
	name_in.custom_minimum_size = Vector2(320, 52)
	name_in.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_in.add_theme_font_size_override("font_size", 24)
	root_box.add_child(_row([name_in]))
	root_box.add_child(_sub("Empiezas en el último puesto del ranking de 25 jugadores. 10 torneos por temporada."))
	var start: = _btn("EMPEZAR CARRERA", false, true)
	start.pressed.connect( func():
		sfx.play("click")
		var nm: = name_in.text.strip_edges()
		if nm == "":
			nm = "Jugador"
		if career == null:
			career = Career.new()
		career.new_career(nm)
		tab = "cal"
		show_hub(""))
	root_box.add_child(_row([start]))
	var back: = _btn("VOLVER")
	back.pressed.connect( func(): sfx.play("click");back_to_menu.emit())
	root_box.add_child(_row([back]))
	start.grab_focus()


func show_hub(msg: String, ok: = true) -> void :
	if msg != "":
		career_msg = msg
		career_msg_ok = ok
	_clear()
	var d = career.data
	root_box.add_child(_career_header())
	if career_msg != "":
		var mp: = _panel()
		var ml: = _sub(career_msg, 15, Color("#cfffc9") if career_msg_ok else Color("#ffd0d0"))
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ml.custom_minimum_size = Vector2(860, 0)
		mp.add_child(ml)
		root_box.add_child(mp)
		career_msg = ""
	var season_over: bool = d.tIdx >= Career.CAL.size()
	if not season_over:
		var idx: int = d.tour.idx if d.tour else d.tIdx
		var def: Dictionary = Career.CAL[idx]
		var T: Dictionary = Career.TIERS[def.t]
		var card: = _panel()
		var vb: = VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		card.add_child(vb)
		vb.add_child(_sub(T.n + " · " + ({"clay": "Arcilla", "grass": "Césped", "hard": "Pista dura"}[def.s]) + " · " + str(int(pow(2, T.rounds))) + " jugadores", 13))
		var rd: String
		var opp = null
		if d.tour:
			rd = career.round_name(T, d.tour.round)
			opp = career.current_opp()
		else:
			rd = career.round_name(T, 0)
		vb.add_child(_title(def.n + " · " + rd, 26, Color.WHITE))
		if opp != null:
			var st: = career.standings()
			var orank: = 1
			for i in st.size():
				if st[i].n == opp.n:
					orank = i + 1
			var sty_txt: = " · " + Career.style_name(int(opp.get("sty", 1)))
			var pers_txt: String = Career.pers_name(Career.pers_of(opp.n))
			if pers_txt != "":
				sty_txt += " · " + pers_txt
			vb.add_child(_sub("Rival: " + opp.n + " (#" + str(orank) + ") " + Career.stars(opp.r) + sty_txt + " · Nivel " + str(int(round(float(opp.r) * 100.0))) + "%", 15, Color("#ffe27a")))
			var brtxt: = ""
			var cur_round: int = d.tour.round if d.tour else 0
			for ri in T.rounds:
				var rname: String = career.round_name(T, ri)
				brtxt += (" > " if ri > 0 else "") + ("[" + rname + "]" if ri == cur_round else rname)
			vb.add_child(_sub("Cuadro: " + brtxt, 13, Color("#9fb3e8")))
		else:
			vb.add_child(_sub("Se sortea el cuadro al empezar. Cada ronda: 1 set (GS: mejor de 3 desde semis).", 13))
		var btns: = []
		var due: bool = career.at_tournament()
		if not d.tour:
			vb.add_child(_sub("Torneo: -" + str(career.tourn_cost(idx)) + "% energía · Entrenar: -" + str(Career.TRAIN_COST) + "% · Descansar: energía al 100%, la forma baja un poco" + (" · Descansar o entrenar esta semana = no te inscribes" if due else ""), 12, Color("#9fb3e8")))
		var cost: int = career.tourn_cost(idx)
		if due:
			var pb: = _btn("JUGAR " + ("PARTIDO" if d.tour else "TORNEO"), false, true)
			pb.disabled = not d.tour and not career.can_enter()
			pb.pressed.connect( func(): sfx.play("click");play_career_match.emit())
			btns.append(pb)
			focus_first = pb
			if not d.tour and career.energy() < cost:
				vb.add_child(_sub("Sin energía para inscribirte (necesitas " + str(cost) + "%). Descansa para recuperarla.", 13, Color("#ffd0d0")))
		else:
			var fw: int = career.tourn_week() - int(d.week)
			vb.add_child(_sub("El torneo empieza en la semana " + str(career.tourn_week()) + ". " + ("Falta 1 semana." if fw == 1 else "Faltan " + str(fw) + " semanas."), 13, Color("#ffe27a")))
		if not d.tour:
			var rb: = _btn("DESCANSAR", not due)
			rb.pressed.connect( func():
				sfx.play("click")
				show_hub(career.rest_week()))
			btns.append(rb)
			if not due:
				focus_first = rb
			var tb2: = _btn("ENTRENAR · LATAS", true)
			tb2.disabled = not career.can_train()
			tb2.pressed.connect( func():
				sfx.play("click")
				training_from = "career"
				training_mode = "cans"
				play_training.emit())
			btns.append(tb2)
			var tb3: = _btn("ENTRENAR · DIANAS", false)
			tb3.disabled = not career.can_train()
			tb3.pressed.connect( func():
				sfx.play("click")
				training_from = "career"
				training_mode = "targets"
				play_training.emit())
			btns.append(tb3)
		if d.free > 0:
			var up: = _btn("MEJORAR (" + str(int(d.free)) + ")", true)
			up.pressed.connect( func(): sfx.play("click");tab = "stats";show_hub(""))
			btns.append(up)
		vb.add_child(_row(btns))
		root_box.add_child(card)
	else:
		var st: = career.standings()
		var card: = _panel()
		var vb: = VBoxContainer.new()
		card.add_child(vb)
		vb.add_child(_title("Fin de temporada " + str(d.season), 26, Color("#ffd23f")))
		vb.add_child(_sub("Terminas #" + str(career.my_rank()) + " con " + str(d.pts) + " puntos. Campeón: " + st[0].n + "."))
		var nb: = _btn("NUEVA TEMPORADA", true)
		nb.pressed.connect( func():
			sfx.play("click")
			career.end_season()
			show_hub("Empieza la temporada " + str(career.data.season) + ". Los puntos se reducen a la mitad."))
		vb.add_child(_row([nb]))
		focus_first = nb
		root_box.add_child(card)

	var tabs: = HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 8)
	for t in [["cal", "CALENDARIO"], ["rank", "RANKING"], ["stats", "JUGADOR" + (" (" + str(d.free) + ")" if d.free > 0 else "")]]:
		var tb: = _btn(t[1])
		tb.custom_minimum_size = Vector2(150, 36)
		var tid: String = t[0]
		if tid == tab:
			tb.add_theme_stylebox_override("normal", ( func() -> StyleBoxFlat:
				var s: = StyleBoxFlat.new()
				s.bg_color = Color("#3a5cd4")
				s.set_corner_radius_all(18)
				return s).call())
		if tid == "cal":
			tb.pressed.connect( func(): sfx.play("click");show_calendar())
		else:
			tb.pressed.connect( func(): sfx.play("click");tab = tid;show_hub(""))
		tabs.add_child(tb)
	root_box.add_child(tabs)
	var content: = _panel()
	content.custom_minimum_size = Vector2(900, 260)
	root_box.add_child(content)
	if tab == "cal":
		content.add_child(_calendar_table())
	elif tab == "rank":
		content.add_child(_rank_table())
	else:
		content.add_child(_stats_table())
	var bot: = []
	var mb: = _btn("MENÚ PRINCIPAL")
	mb.pressed.connect( func(): sfx.play("click");back_to_menu.emit())
	bot.append(mb)
	var del: = _btn("BORRAR CARRERA")
	del.pressed.connect( func():
		sfx.play("click")
		Career.delete_save()
		career_deleted.emit())
	bot.append(del)
	root_box.add_child(_row(bot))
	if focus_first == null:
		for c in tabs.get_children():
			if c is Button:
				focus_first = c
				break
	if focus_first != null:
		focus_first.grab_focus()

func _mk_row(cells: Array, widths: Array, cols: Array = [], bold: = false) -> HBoxContainer:
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	for i in cells.size():
		var l: = Label.new()
		l.text = str(cells[i])
		l.custom_minimum_size = Vector2(widths[i], 0)
		l.add_theme_font_size_override("font_size", 15)
		var col: Color = cols[i] if i < cols.size() and cols[i] != null else Color("#c9d6ff")
		l.add_theme_color_override("font_color", col)
		if bold:
			l.add_theme_color_override("font_color", Color("#ffe27a"))
		h.add_child(l)
	return h

func _calendar_table() -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.add_child(_mk_row(["Sem.", "Torneo", "Categoría", "Resultado"], [50, 310, 160, 340], [Color("#8ea2d8"), Color("#8ea2d8"), Color("#8ea2d8"), Color("#8ea2d8")]))
	var d = career.data
	for i in Career.CAL.size():
		var def: Dictionary = Career.CAL[i]
		var T: Dictionary = Career.TIERS[def.t]
		var hi = d.hist[i] if i < d.hist.size() else null
		var res: = "—"
		if hi != null:
			res = hi.res + " · +" + str(hi.pts)
		elif i == d.tIdx:
			res = "En juego" if d.tour else "Siguiente"
		v.add_child(_mk_row([career.week_of(i), def.n, T.n, res], [50, 310, 160, 340], [], i == d.tIdx))
	return v

func _rank_table() -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.add_child(_mk_row(["#", "Jugador", "Nivel", "Puntos"], [40, 340, 140, 120], [Color("#8ea2d8"), Color("#8ea2d8"), Color("#8ea2d8"), Color("#8ea2d8")]))
	var st: = career.standings()
	for i in st.size():
		var s = st[i]
		v.add_child(_mk_row([i + 1, s.n + (" (tú)" if s.me else ""), "—" if s.me else Career.stars(s.r), s.pts], [40, 340, 140, 120], [], s.me))
	return v

func _stats_table() -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	var d = career.data
	v.add_child(_sub("Puntos de mejora disponibles: " + str(d.free) + " (+2 por victoria, +1 por derrota)", 15, Color("#ffd23f")))
	for s in [["pw", "Potencia", "Golpes más rápidos y duros"], ["sp", "Velocidad", "Corres más rápido"], ["pr", "Precisión", "Menos errores al apuntar"]]:
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var nm: = _sub(s[1], 16, Color.WHITE)
		nm.custom_minimum_size = Vector2(110, 0)
		h.add_child(nm)
		var bar: = ProgressBar.new()
		bar.min_value = 0
		bar.max_value = 10
		bar.value = d.stats[s[0]]
		bar.custom_minimum_size = Vector2(400, 22)
		bar.show_percentage = false
		h.add_child(bar)
		var val: = _sub(str(d.stats[s[0]]), 16, Color.WHITE)
		val.custom_minimum_size = Vector2(30, 0)
		h.add_child(val)
		var plus: = _btn("+")
		plus.custom_minimum_size = Vector2(44, 36)
		plus.disabled = d.free <= 0 or d.stats[s[0]] >= 10
		var key: String = s[0]
		plus.pressed.connect( func():
			sfx.play("click")
			if career.data.free > 0 and career.data.stats[key] < 10:
				career.data.stats[key] += 1
				career.data.free -= 1
				career.save()
			show_hub(""))
		h.add_child(plus)
		var desc: = _sub(s[2], 12)
		desc.custom_minimum_size = Vector2(260, 0)
		h.add_child(desc)
		v.add_child(h)
	return v


func show_over(win: bool, sets0: int, sets1: int, cpu_label: String, career_result: Dictionary, is_career: bool, mstats: Array = [], rally_max: int = 0) -> void :
	_clear()
	root_box.add_child(_title("¡VICTORIA!" if win else "DERROTA", 60, Color("#7dffa8") if win else Color("#ff9c9c")))
	root_box.add_child(_sub(("Ganas " if win else "Pierdes ") + ("contra " + cpu_label + " " if is_career else "") + "· " + str(sets0) + "-" + str(sets1) + " en sets", 20, Color.WHITE))
	if mstats.size() == 2:
		root_box.add_child(_stats_panel(mstats, rally_max, cpu_label))
	if is_career and career_result.has("msg"):
		var mp: = _panel()
		var ml: = _sub(career_result.msg, 16, Color("#cfffc9") if career_result.ok else Color("#ffd0d0"))
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ml.custom_minimum_size = Vector2(700, 0)
		mp.add_child(ml)
		root_box.add_child(mp)
		var cont: = _btn("CONTINUAR", false, true)
		cont.pressed.connect( func(): sfx.play("click");show_hub(""))
		root_box.add_child(_row([cont]))
		cont.grab_focus()
	else:
		var again: = _btn("REVANCHA", false, true)
		again.pressed.connect( func(): sfx.play("click");rematch.emit())
		root_box.add_child(_row([again]))
		var menu: = _btn("MENÚ")
		menu.pressed.connect( func(): sfx.play("click");back_to_menu.emit())
		root_box.add_child(_row([menu]))
		again.grab_focus()


# Calendario en tres paneles: semanas, ficha del torneo y su historial. Solo datos de la partida.
func _chip(label: String, value: String, col: = Color.WHITE) -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var a: = _sub(label, 11, Color("#8ea2d8"))
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var b: = _sub(value, 22, col)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	v.add_child(a)
	v.add_child(b)
	return v

func _energy_bar(pct: float, w: = 170) -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	var a: = _sub("ENERGÍA " + str(int(round(pct))) + "%", 11, Color("#8ea2d8"))
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var pb: = ProgressBar.new()
	pb.min_value = 0
	pb.max_value = 100
	pb.value = pct
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(w, 16)
	var fg: = StyleBoxFlat.new()
	fg.bg_color = Color("#3ddc82") if pct >= 50.0 else (Color("#ffc14d") if pct >= 25.0 else Color("#ff6b6b"))
	fg.set_corner_radius_all(6)
	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color("#121b3a")
	bg.set_corner_radius_all(6)
	pb.add_theme_stylebox_override("fill", fg)
	pb.add_theme_stylebox_override("background", bg)
	v.add_child(a)
	v.add_child(pb)
	return v

func _career_header() -> PanelContainer:
	var d = career.data
	var head: = _panel()
	var hb: = HBoxContainer.new()
	hb.add_theme_constant_override("separation", 34)
	head.add_child(hb)
	hb.add_child(_chip("MODO CARRERA", String(d.name), Color("#ffd23f")))
	hb.add_child(_chip("RANKING", "#" + str(career.my_rank()), Color.WHITE))
	hb.add_child(_energy_bar(career.energy()))
	hb.add_child(_chip("FORMA", str(int(round(career.form()))), Color("#9fe8b0")))
	hb.add_child(_chip("SEMANA", str(int(d.week)) + " · Temp. " + str(int(d.season)), Color.WHITE))
	hb.add_child(_chip("PUNTOS", str(int(d.pts)), Color("#ffd23f")))
	hb.add_child(_chip("BALANCE", str(d.won) + "V-" + str(d.lost) + "D · " + str(d.titles) + " tít.", Color("#c9d6ff")))
	return head

func show_calendar(sel: = -1) -> void :
	_clear()
	var d = career.data
	root_box.add_child(_career_header())
	if sel < 0:
		sel = clampi(int(d.tIdx), 0, Career.CAL.size() - 1)
	var cols: = HBoxContainer.new()
	cols.add_theme_constant_override("separation", 10)
	root_box.add_child(cols)
	var left: = _panel()
	left.custom_minimum_size = Vector2(300, 440)
	var lv: = VBoxContainer.new()
	lv.add_theme_constant_override("separation", 4)
	left.add_child(lv)
	lv.add_child(_sub("CALENDARIO · TEMPORADA " + str(int(d.season)), 14, Color("#ffd23f")))
	var mid: = _panel()
	mid.custom_minimum_size = Vector2(340, 440)
	var right: = _panel()
	right.custom_minimum_size = Vector2(260, 440)
	cols.add_child(left)
	cols.add_child(mid)
	cols.add_child(right)
	var focus_btn: Button = null
	for i in Career.CAL.size():
		var def: Dictionary = Career.CAL[i]
		var stt: Dictionary = career.tourn_status(i)
		var lb: = _btn("Sem " + str(career.week_of(i)) + " · " + def.n + (" ●" if i == int(d.tIdx) else (" ✓" if stt.past else "")), i == sel)
		lb.custom_minimum_size = Vector2(270, 34)
		lb.add_theme_font_size_override("font_size", 14)
		lb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var idx: int = i
		lb.focus_entered.connect( func(): _fill_sheet(mid, right, idx))
		lb.pressed.connect( func(): sfx.play("click");_fill_sheet(mid, right, idx))
		lv.add_child(lb)
		if i == sel:
			focus_btn = lb
	_fill_sheet(mid, right, sel)
	var back: = _btn("VOLVER")
	back.pressed.connect( func(): sfx.play("click");show_hub(""))
	root_box.add_child(_row([back]))
	if focus_btn != null:
		focus_btn.grab_focus()

func _wrap(l: Label, w: = 300) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(w, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return l

func _fill_sheet(mid: PanelContainer, right: PanelContainer, i: int) -> void :
	for p in [mid, right]:
		for c in p.get_children():
			p.remove_child(c)
			c.queue_free()
	var d = career.data
	var def: Dictionary = Career.CAL[i]
	var T: Dictionary = Career.TIERS[def.t]
	var stt: Dictionary = career.tourn_status(i)
	var mv: = VBoxContainer.new()
	mv.add_theme_constant_override("separation", 6)
	mid.add_child(mv)
	var ban: = PanelContainer.new()
	var bs: = StyleBoxFlat.new()
	bs.bg_color = {"clay": Color("#b5502a"), "grass": Color("#2f8a3e"), "hard": Color("#2b5fa8")}[def.s]
	bs.set_corner_radius_all(10)
	bs.content_margin_left = 12
	bs.content_margin_top = 10
	bs.content_margin_bottom = 10
	ban.add_theme_stylebox_override("panel", bs)
	ban.add_child(_wrap(_sub(def.n, 24, Color.WHITE), 300))
	mv.add_child(ban)
	mv.add_child(_wrap(_sub(T.n + " · Semana " + str(career.week_of(i)), 15, Color.WHITE), 310))
	mv.add_child(_wrap(_sub("Superficie: " + ({"clay": "Arcilla", "grass": "Césped", "hard": "Pista dura"}[def.s]) + " · " + ("Día" if def.get("d", true) else "Noche"), 15, Color("#e8eefc")), 310))
	mv.add_child(_wrap(_sub("Puntos al campeón: " + str(int(T.pts)), 15, Color("#e8eefc")), 310))
	mv.add_child(_wrap(_sub("Cuadro: " + str(int(pow(2, T.rounds))) + " jugadores · " + str(int(T.rounds)) + " rondas", 15, Color("#e8eefc")), 310))
	mv.add_child(_wrap(_sub("Coste de energía: " + str(career.tourn_cost(i)) + "%", 15, Color("#e8eefc")), 310))
	var rk_lo: int = int(T.lo) + 1
	mv.add_child(_wrap(_sub("Rivales del cuadro: puestos " + str(rk_lo) + " a " + str(int(T.hi) + 1) + " por nivel", 15, Color("#e8eefc")), 310))
	mv.add_child(_wrap(_sub("Estado: " + String(stt.txt), 16, Color("#ffe27a") if stt.play else Color("#9fb3e8")), 310))
	if i == int(d.tIdx) and (stt.play or d.tour != null):
		var pb: = _btn("CONTINUAR TORNEO" if d.tour else "INSCRIBIRSE", false, true)
		pb.pressed.connect( func(): sfx.play("click");play_career_match.emit())
		mv.add_child(_row([pb]))
	var rv: = VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	right.add_child(rv)
	rv.add_child(_wrap(_sub("HISTORIAL DE ESTE TORNEO", 14, Color("#ffd23f")), 240))
	var hist: = career.tourn_history(def.n)
	if hist.is_empty():
		rv.add_child(_wrap(_sub("Aún no se ha jugado en esta carrera. Aquí aparecerán el campeón y tu resultado de cada temporada.", 14), 240))
	else:
		for e in hist:
			rv.add_child(_wrap(_sub("Temp. " + str(int(e.season)) + ": campeón " + String(e.champ), 14, Color("#e8eefc")), 240))
			rv.add_child(_wrap(_sub("   Tu resultado: " + String(e.get("res", "—")), 13), 240))
