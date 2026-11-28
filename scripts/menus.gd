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
var career_bold: FontVariation
var career_news_sel: = 0
var version_label: Label
var menu_bg: Control
var menu_vignette: Control
var career_backdrop_root: Control
var career_backdrop_vp: SubViewport

func _init(p_sfx: SoundKit) -> void :
	sfx = p_sfx

func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	career_bold = FontVariation.new()
	career_bold.base_font = ThemeDB.fallback_font
	career_bold.variation_embolden = 0.55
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
	menu_bg = bg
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
	menu_vignette = vg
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
	version_label = Label.new()
	version_label.text = VERSION
	version_label.add_theme_font_size_override("font_size", 14)
	version_label.add_theme_color_override("font_color", Color(0.62, 0.7, 0.92, 0.5))
	version_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	version_label.offset_left = 12
	version_label.offset_top = -26
	version_label.offset_right = 120
	version_label.offset_bottom = -6
	version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(version_label)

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

func _ensure_career_backdrop() -> void:
	if career_backdrop_root != null:
		return
	career_backdrop_root = Control.new()
	career_backdrop_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	career_backdrop_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(career_backdrop_root)
	move_child(career_backdrop_root, 0)
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	svc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	career_backdrop_root.add_child(svc)
	career_backdrop_vp = SubViewport.new()
	career_backdrop_vp.size = Vector2i(1280, 720)
	career_backdrop_vp.own_world_3d = true
	career_backdrop_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svc.add_child(career_backdrop_vp)
	career_backdrop_vp.add_child(CourtBuilder.build("hard", 0))
	var crowd := CrowdFX.new()
	crowd.night = false
	career_backdrop_vp.add_child(crowd)
	crowd.build()
	var cam := Camera3D.new()
	career_backdrop_vp.add_child(cam)
	cam.fov = 45.0
	cam.transform = Transform3D(Basis(), Vector3(0.0, 18.0, 40.0)).looking_at(Vector3(0.0, 0.0, 11.885), Vector3.UP)
	cam.current = true
	var dim := ColorRect.new()
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0.02, 0.05, 0.10, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	career_backdrop_root.add_child(dim)
	var bottom := TextureRect.new()
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.12), Color(0, 0, 0, 0.72)])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 4
	gt.height = 256
	bottom.texture = gt
	bottom.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bottom.stretch_mode = TextureRect.STRETCH_SCALE
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	career_backdrop_root.add_child(bottom)
	career_backdrop_root.visible = false
	_settle_career_backdrop()

func _settle_career_backdrop() -> void:
	for i in 24:
		await get_tree().process_frame
	if career_backdrop_vp != null:
		career_backdrop_vp.render_target_update_mode = SubViewport.UPDATE_ONCE

func _set_career_backdrop(active: bool) -> void:
	if active:
		_ensure_career_backdrop()
		career_backdrop_root.visible = true
		if menu_bg != null:
			menu_bg.visible = false
		if menu_vignette != null:
			menu_vignette.visible = false
	else:
		if career_backdrop_root != null:
			career_backdrop_root.visible = false
		if menu_bg != null:
			menu_bg.visible = true
		if menu_vignette != null:
			menu_vignette.visible = true

func _clear() -> void :
	for c in root_box.get_children():
		c.queue_free()
	focus_first = null
	if version_label != null:
		version_label.visible = false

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



# ===================== MODO CARRERA: PIEZAS DE INTERFAZ =====================

const CareerIconScript = preload("res://scripts/career_icon.gd")

const CC_NAVY := Color("#06111f")
const CC_PANEL := Color("#0b1b2e")
const CC_PANEL2 := Color("#10263d")
const CC_BORDER := Color("#244a66")
const CC_GOLD := Color("#f0b64a")
const CC_GOLD2 := Color("#ffd27a")
const CC_CYAN := Color("#5cc8e8")
const CC_GREEN := Color("#63d66e")
const CC_TEXT := Color("#dbe8f7")
const CC_MUTED := Color("#8ea9c2")
const CC_RED := Color("#e86a5c")
const CC_MONTHS := ["ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO", "JULIO", "AGOSTO", "SEPTIEMBRE", "OCTUBRE", "NOVIEMBRE", "DICIEMBRE"]

func _career_style(bg: Color, border: Color, radius: int = 12, margin: int = 0, top: int = 1) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.border_width_left = 1
	st.border_width_right = 1
	st.border_width_top = top
	st.border_width_bottom = 1
	st.set_corner_radius_all(radius)
	st.content_margin_left = margin
	st.content_margin_right = margin
	st.content_margin_top = margin
	st.content_margin_bottom = margin
	st.shadow_color = Color(0, 0, 0, 0.28)
	st.shadow_size = 6
	st.shadow_offset = Vector2(0, 3)
	return st

func _career_panel(bg: Color = CC_PANEL, border: Color = CC_BORDER, radius: int = 12, margin: int = 0, top: int = 1) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _career_style(bg, border, radius, margin, top))
	return p

func _career_label(txt: String, size: int = 14, col: Color = CC_TEXT, align: int = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false, width: float = -1.0, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = txt
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if width > 0.0:
		l.custom_minimum_size = Vector2(width, 0)
	if bold and career_bold != null:
		l.add_theme_font_override("font", career_bold)
	return l

func _career_icon(kind: String, size: int, col: Color = CC_GOLD, accent: Color = CC_CYAN) -> Control:
	var ic = CareerIconScript.new()
	ic.kind = kind
	ic.tint = col
	ic.accent = accent
	ic.custom_minimum_size = Vector2(size, size)
	ic.size = Vector2(size, size)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return ic

func _career_center(c: Control) -> CenterContainer:
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(c)
	return cc

func _career_bar(value: float, maxv: float, col: Color, width: float = 140.0, height: float = 10.0) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pb.min_value = 0.0
	pb.max_value = maxv
	pb.value = clampf(value, 0.0, maxv)
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(width, height)
	pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fg := StyleBoxFlat.new()
	fg.bg_color = col
	fg.set_corner_radius_all(int(maxf(2.0, height * 0.5)))
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#06111f")
	bg.set_corner_radius_all(int(maxf(2.0, height * 0.5)))
	pb.add_theme_stylebox_override("fill", fg)
	pb.add_theme_stylebox_override("background", bg)
	return pb

func _career_segments(value: float, maxv: float, col: Color, segments: int = 10, width: float = 120.0, height: float = 7.0) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 3)
	var filled := int(round(clampf(value / maxf(1.0, maxv), 0.0, 1.0) * segments))
	var seg_w: float = maxf(3.0, (width - 3.0 * float(segments - 1)) / float(segments))
	for i in segments:
		var r := ColorRect.new()
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.custom_minimum_size = Vector2(seg_w, height)
		r.color = col if i < filled else Color(col.r, col.g, col.b, 0.16)
		h.add_child(r)
	return h

func _career_stat_row(label: String, value: int, col: Color) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 6)
	var l := _career_label(label, 10, CC_MUTED)
	l.custom_minimum_size = Vector2(64, 0)
	h.add_child(l)
	h.add_child(_career_segments(value, 99, col, 10, 118, 7))
	var v := _career_label(str(value), 11, CC_TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	v.custom_minimum_size = Vector2(24, 0)
	h.add_child(v)
	return h

func _career_vsep() -> ColorRect:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.color = Color(1, 1, 1, 0.10)
	r.custom_minimum_size = Vector2(1, 42)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return r

func _career_stat_block(label: String, value: String, icon_kind: String, col: Color, width: float = 120.0) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.custom_minimum_size = Vector2(width, 0)
	v.add_theme_constant_override("separation", 1)
	v.add_child(_career_label(label.to_upper(), 9, CC_MUTED))
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 4)
	if icon_kind != "":
		h.add_child(_career_icon(icon_kind, 18, col))
	h.add_child(_career_label(value, 18, col, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(h)
	return v

func _career_money(n: int) -> String:
	var txt := str(absi(n))
	var out := ""
	var count := 0
	for i in range(txt.length() - 1, -1, -1):
		out = txt[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = "," + out
	return ("-" if n < 0 else "") + out

func _career_month(week: int) -> String:
	var idx := clampi(int(floor(float(maxi(1, week) - 1) / 4.345)), 0, 11)
	return CC_MONTHS[idx]

func _career_level() -> int:
	if career == null:
		return 1
	return clampi(1 + int(career.data.get("pts", 0) / 400) + int(career.data.get("titles", 0)), 1, 99)

func _career_status() -> String:
	if career == null:
		return "PROMESA DEL CIRCUITO"
	var rank := career.my_rank()
	var titles := int(career.data.get("titles", 0))
	if titles >= 3 or rank <= 3:
		return "LEYENDA DEL CIRCUITO"
	if rank <= 8:
		return "ÉLITE ATP"
	if rank <= 15:
		return "TOP 100 MUNDIAL"
	if rank <= 24 or titles >= 1:
		return "PROMESA EN ASCENSO"
	return "PROMESA DEL CIRCUITO"

func _career_best_rank() -> int:
	if career == null:
		return 1000
	var facts: Dictionary = career.data.get("facts", {})
	return int(facts.get("best_rank", career.my_rank()))

func _career_prize() -> int:
	if career == null:
		return 0
	var d = career.data
	var facts: Dictionary = d.get("facts", {})
	return int(d.get("pts", 0)) * 900 + int(d.get("titles", 0)) * 120000 + int(facts.get("finals", 0)) * 35000

func _career_attr(key: String) -> int:
	var st: Dictionary = career.data.get("stats", {}) if career != null else {}
	var pw: float = float(st.get("pw", 3))
	var sp: float = float(st.get("sp", 3))
	var pr: float = float(st.get("pr", 3))
	var v := 0.0
	match key:
		"saque":
			v = 18.0 + pw * 4.0 + pr * 2.0
		"derecha":
			v = 20.0 + pw * 6.0 + sp * 1.0
		"reves":
			v = 22.0 + pr * 5.0 + sp * 2.0
		"volea":
			v = 16.0 + sp * 4.0 + pr * 3.0
		"velocidad":
			v = 30.0 + sp * 6.0
	return clampi(int(round(v)), 10, 99)

func _career_surface_name(s: String) -> String:
	return {"clay": "TIERRA BATIDA (ARCILLA)", "hard": "PISTA DURA", "grass": "CÉSPED"}.get(s, "PISTA")

func _career_surface_color(s: String) -> Color:
	return {"clay": Color("#b5502a"), "hard": Color("#2b5fa8"), "grass": Color("#2f8a3e")}.get(s, CC_CYAN)

func _career_surface_for(tname: String) -> String:
	for c in Career.CAL:
		if String(c.n) == tname:
			return String(c.s)
	return "hard"

func _career_next_event() -> Dictionary:
	if career == null:
		return {"title": "Sin carrera", "sub": "", "week": 0, "idx": 0}
	var d = career.data
	if int(d.get("tIdx", 0)) >= Career.CAL.size():
		return {"title": "Temporada completada", "sub": "Descansa y prepara la próxima temporada.", "week": 52, "idx": 0}
	var idx := int(d.tIdx)
	var def: Dictionary = Career.CAL[idx]
	var w := career.week_of(idx)
	var weeks := maxi(0, w - int(d.week))
	var when := "Esta semana" if weeks == 0 else ("En 1 semana" if weeks == 1 else "En " + str(weeks) + " semanas")
	var title := String(def.n)
	var sub := "Semana " + str(w) + " · " + _career_month(w) + " · " + _career_surface_name(String(def.s)) + " · " + when
	if d.get("tour", null) != null:
		title = "Torneo en curso"
		sub = String(def.n) + " · " + career.round_name(Career.TIERS[def.t], int(d.tour.round))
	return {"title": title, "sub": sub, "week": w, "idx": idx, "def": def}

func _career_news_items() -> Array:
	var out: Array = []
	if career == null:
		return [{"tag": "OFICIAL", "title": "EL CAMINO COMIENZA", "body": "Crea tu carrera para empezar.", "date": "", "cta": "", "action": "", "surface": "hard"}]
	var d = career.data
	var facts: Dictionary = d.get("facts", {})
	var rank := career.my_rank()
	var champs: Array = facts.get("champs", [])
	var hist: Array = d.get("hist", [])
	if champs.size() > 0:
		var last: Dictionary = champs[champs.size() - 1]
		if String(last.get("champ", "")) == String(d.name):
			out.append({"tag": "TÍTULO", "title": "¡CAMPEÓN EN " + String(last.get("n", "")).to_upper() + "!", "body": "Has conquistado el título en la temporada " + str(int(last.get("season", 1))) + ". El circuito empieza a mirar tu nombre.", "date": "Temporada " + str(int(last.get("season", 1))), "cta": "VER VITRINA", "action": "trophies", "surface": _career_surface_for(String(last.get("n", "")))})
	if hist.size() > 0:
		var h: Dictionary = hist[hist.size() - 1]
		out.append({"tag": "RESULTADO", "title": String(h.get("n", "Torneo")) + " · " + String(h.get("res", "")), "body": "Balance de la última cita: " + String(h.get("res", "")) + ". Puntos sumados: " + str(int(h.get("pts", 0))) + " ATP.", "date": "Temporada " + str(int(d.season)), "cta": "VER CALENDARIO", "action": "calendar", "surface": _career_surface_for(String(h.get("n", "")))})
	var best := int(facts.get("best_rank", rank))
	out.append({"tag": "RANKING", "title": "PUESTO #" + str(rank) + " ATP", "body": "Tu mejor ranking es #" + str(best) + ". " + ("Estás en zona de clasificación directa." if rank <= 100 else "Sigue sumando puntos para entrar en el cuadro principal."), "date": "Semana " + str(int(d.week)), "cta": "VER RANKING", "action": "player", "surface": "hard"})
	var nxt := _career_next_event()
	var nsurf := String(nxt.get("def", {}).get("s", "hard")) if nxt.has("def") else "hard"
	out.append({"tag": "PRÓXIMO", "title": String(nxt.title), "body": String(nxt.sub) + ". Prepara la semana: entrena, descansa o inscríbete.", "date": "Semana " + str(int(d.week)), "cta": "ABRIR CALENDARIO", "action": "calendar", "surface": nsurf})
	if rank <= 100 or int(d.get("titles", 0)) >= 2:
		out.push_front({"tag": "OFICIAL · EVENTO ESPECIAL", "title": "¡CONVOCADO CON LA SELECCIÓN PARA LA COPA DAVIS!", "body": "Tu racha no ha pasado desapercibida. El seleccionador te convoca para la próxima eliminatoria. Representa a tu país y suma reputación.", "date": "Temporada " + str(int(d.season)), "cta": "VER CALENDARIO", "action": "calendar", "surface": "clay"})
	if hist.is_empty() and champs.is_empty():
		out.push_front({"tag": "OFICIAL · DEBUT", "title": "¡EL CAMINO COMIENZA!", "body": "Debut en el circuito profesional: arrancas en el puesto #" + str(rank) + " del ranking ATP. Tienes 10 torneos por temporada para escalar.", "date": "Temporada " + str(int(d.season)), "cta": "VER CALENDARIO", "action": "calendar", "surface": "hard"})
	return out

func _career_card_style(bg: Color, border: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.border_width_left = 1
	st.border_width_right = 1
	st.border_width_top = 3
	st.border_width_bottom = 1
	st.set_corner_radius_all(12)
	st.shadow_color = Color(0, 0, 0, 0.35)
	st.shadow_size = 8
	st.shadow_offset = Vector2(0, 4)
	return st

func _career_stars(n: int, total: int = 5, size: int = 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 2)
	for i in total:
		var ic := _career_icon("star", size, CC_GOLD if i < n else CC_MUTED)
		if i >= n:
			ic.dim = true
		h.add_child(ic)
	return h

func _career_action_card(title: String, subtitle: String, icon_kind: String, accent: Color, on_press: Callable, enabled: bool = true, badge: String = "", footer: String = "", height: float = 350.0, width: float = 196.0, stars: int = 0) -> Button:
	var b := Button.new()
	b.flat = false
	b.custom_minimum_size = Vector2(width, height)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("normal", _career_card_style(accent.darkened(0.80), accent.darkened(0.32)))
	b.add_theme_stylebox_override("hover", _career_card_style(accent.darkened(0.68), accent))
	b.add_theme_stylebox_override("pressed", _career_card_style(accent.darkened(0.86), accent))
	b.add_theme_stylebox_override("focus", _career_card_style(accent.darkened(0.80), CC_GOLD))
	b.add_theme_stylebox_override("disabled", _career_card_style(Color("#0a1626"), CC_BORDER.darkened(0.25)))
	b.disabled = not enabled
	var wm := _career_icon(icon_kind, 190, accent, accent)
	wm.modulate = Color(1, 1, 1, 0.055)
	wm.position = Vector2(width * 0.5 - 95.0, height - 210.0)
	wm.size = Vector2(190, 190)
	b.add_child(wm)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 12)
	m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_top", 12)
	m.add_theme_constant_override("margin_bottom", 12)
	b.add_child(m)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	m.add_child(v)
	if badge != "":
		v.add_child(_career_label(badge, 9, accent if enabled else CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, width - 30.0, true))
	var ic := _career_icon(icon_kind, 72, accent if enabled else CC_MUTED, accent)
	if not enabled:
		ic.dim = true
	v.add_child(_career_center(ic))
	v.add_child(_career_label(title, 20, CC_TEXT if enabled else CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, true, width - 28.0, true))
	v.add_child(_career_label(subtitle, 11, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, true, width - 28.0))
	if stars > 0:
		v.add_child(_career_center(_career_stars(stars)))
	if footer != "":
		v.add_child(_career_label(footer, 10, accent if enabled else CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, true, width - 28.0))
	b.pressed.connect(on_press)
	return b

func _career_topbar() -> PanelContainer:
	var d = career.data
	var p := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	p.custom_minimum_size = Vector2(1240, 86)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_right", 18)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_bottom", 8)
	p.add_child(m)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 14)
	m.add_child(h)
	var logo := HBoxContainer.new()
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.add_theme_constant_override("separation", 8)
	logo.add_child(_career_icon("ball", 44, CC_GOLD))
	var lv := VBoxContainer.new()
	lv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lv.add_theme_constant_override("separation", 0)
	lv.add_child(_career_label("MODO CARRERA", 10, CC_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	lv.add_child(_career_label(String(d.name).to_upper(), 19, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	logo.add_child(lv)
	h.add_child(logo)
	h.add_child(_career_vsep())
	h.add_child(_career_stat_block("Ranking ATP", "#" + str(career.my_rank()), "rank", CC_GOLD, 108))
	h.add_child(_career_vsep())
	var en := VBoxContainer.new()
	en.mouse_filter = Control.MOUSE_FILTER_IGNORE
	en.add_theme_constant_override("separation", 1)
	en.add_child(_career_label("ENERGÍA", 9, CC_MUTED))
	var er := HBoxContainer.new()
	er.mouse_filter = Control.MOUSE_FILTER_IGNORE
	er.add_theme_constant_override("separation", 6)
	er.add_child(_career_bar(career.energy(), 100.0, CC_GREEN, 124.0, 12.0))
	er.add_child(_career_label(str(int(round(career.energy()))) + "%", 12, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	en.add_child(er)
	h.add_child(en)
	h.add_child(_career_vsep())
	var lf := VBoxContainer.new()
	lf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lf.add_theme_constant_override("separation", 1)
	lf.add_child(_career_label("NIVEL / FORMA", 9, CC_MUTED))
	var lr := HBoxContainer.new()
	lr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lr.add_theme_constant_override("separation", 6)
	lr.add_child(_career_label("NIVEL " + str(_career_level()), 13, CC_CYAN, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	lr.add_child(_career_bar(career.form(), 100.0, CC_CYAN, 82.0, 9.0))
	lr.add_child(_career_label(str(int(round(career.form()))), 11, CC_TEXT))
	lf.add_child(lr)
	h.add_child(lf)
	h.add_child(_career_vsep())
	h.add_child(_career_stat_block("Puntos", _career_money(int(d.pts)) + " PT", "coin", CC_GOLD, 118))
	h.add_child(_career_vsep())
	var wk := VBoxContainer.new()
	wk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wk.add_theme_constant_override("separation", 0)
	wk.add_child(_career_label("CALENDARIO", 9, CC_MUTED))
	var wr := HBoxContainer.new()
	wr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wr.add_theme_constant_override("separation", 5)
	wr.add_child(_career_icon("calendar", 17, CC_CYAN))
	wr.add_child(_career_label("SEMANA " + str(int(d.week)) + " / " + _career_month(int(d.week)), 12, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	wk.add_child(wr)
	wk.add_child(_career_label("TEMPORADA " + str(int(d.season)), 9, CC_MUTED))
	h.add_child(wk)
	return p

func _career_nav(active: String) -> PanelContainer:
	var p := _career_panel(CC_PANEL, CC_BORDER, 12, 0, 1)
	p.custom_minimum_size = Vector2(1240, 46)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 8)
	m.add_theme_constant_override("margin_right", 8)
	m.add_theme_constant_override("margin_top", 5)
	m.add_theme_constant_override("margin_bottom", 5)
	p.add_child(m)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 6)
	m.add_child(h)
	var items: Array = [
		["inicio", "INICIO", func(): show_hub("")],
		["noticias", "NOTICIAS", func(): show_career_news()],
		["calendario", "CALENDARIO", func(): show_calendar()],
		["trofeos", "TROFEOS", func(): show_trophies()],
		["entrenar", "ENTRENAR", func(): show_training_select()],
	]
	for item in items:
		var b := _btn(String(item[1]), String(item[0]) == active)
		b.custom_minimum_size = Vector2(112, 30)
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(item[2])
		h.add_child(b)
	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(spacer)
	h.add_child(_career_label("A SELECCIONAR · B VOLVER · START OPCIONES", 9, CC_MUTED))
	var mb := _btn("MENÚ")
	mb.custom_minimum_size = Vector2(90, 30)
	mb.add_theme_font_size_override("font_size", 11)
	mb.pressed.connect(func(): sfx.play("click"); back_to_menu.emit())
	h.add_child(mb)
	return p

func _career_portrait(w: int, h: int) -> SubViewportContainer:
	var svc := SubViewportContainer.new()
	svc.custom_minimum_size = Vector2(w, h)
	svc.stretch = true
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new()
	vp.size = Vector2i(w, h)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	svc.add_child(vp)
	var fig := PlayerFig.new(1, false)
	vp.add_child(fig)
	var cam := Camera3D.new()
	vp.add_child(cam)
	cam.fov = 38.0
	cam.transform = Transform3D(Basis(), Vector3(0.0, 1.52, 2.35)).looking_at(Vector3(0.0, 1.38, 0.0), Vector3.UP)
	var key := DirectionalLight3D.new()
	vp.add_child(key)
	key.rotation_degrees = Vector3(-35.0, -35.0, 0.0)
	key.light_energy = 1.4
	key.light_color = Color("#fff2dc")
	var rim := DirectionalLight3D.new()
	vp.add_child(rim)
	rim.rotation_degrees = Vector3(-20.0, 160.0, 0.0)
	rim.light_energy = 1.1
	rim.light_color = Color("#8fd0ff")
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.background_color = Color(0, 0, 0, 0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#7d8fae")
	e.ambient_light_energy = 0.6
	env.environment = e
	vp.add_child(env)
	return svc

func _career_player_card() -> PanelContainer:
	var d = career.data
	var p := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	p.custom_minimum_size = Vector2(292, 520)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 12)
	m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_bottom", 10)
	p.add_child(m)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 5)
	m.add_child(v)
	v.add_child(_career_portrait(260, 218))
	v.add_child(_career_label(String(d.name).to_upper(), 21, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label(_career_status(), 10, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label("MEJOR RANKING #" + str(_career_best_rank()) + " · TEMPORADA " + str(int(d.season)), 9, CC_MUTED))
	v.add_child(_career_label("AÑOS EN EL CIRCUITO: " + str(int(d.season)), 9, CC_MUTED))
	v.add_child(HSeparator.new())
	for row in [["SAQUE", "saque", CC_GOLD], ["DERECHA", "derecha", CC_GREEN], ["REVÉS", "reves", CC_CYAN], ["VOLEA", "volea", CC_GOLD2], ["VELOCIDAD", "velocidad", CC_GREEN]]:
		v.add_child(_career_stat_row(String(row[0]), _career_attr(String(row[1])), row[2]))
	var b := _btn("EQUIPAMIENTO / HABILIDADES")
	b.custom_minimum_size = Vector2(260, 34)
	b.add_theme_font_size_override("font_size", 11)
	b.pressed.connect(func(): sfx.play("click"); show_player())
	v.add_child(b)
	return p

func _career_news_panel() -> PanelContainer:
	var p := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	p.custom_minimum_size = Vector2(296, 520)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 12)
	m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 10)
	p.add_child(m)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 7)
	m.add_child(v)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 6)
	head.add_child(_career_icon("news", 20, CC_GOLD))
	head.add_child(_career_label("NOTICIAS DEL CIRCUITO", 13, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(head)
	var items := _career_news_items()
	var it: Dictionary = items[0]
	v.add_child(_career_label(String(it.tag), 9, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label(String(it.title), 19, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 264.0, true))
	v.add_child(_career_label(String(it.body), 11, CC_MUTED, HORIZONTAL_ALIGNMENT_LEFT, true, 264.0))
	var nb := _btn("VER TODAS LAS NOTICIAS")
	nb.custom_minimum_size = Vector2(264, 32)
	nb.add_theme_font_size_override("font_size", 10)
	nb.pressed.connect(func(): sfx.play("click"); show_career_news())
	v.add_child(nb)
	v.add_child(HSeparator.new())
	var nxt := _career_next_event()
	v.add_child(_career_label("PRÓXIMO EVENTO", 9, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label(String(nxt.title), 15, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 264.0, true))
	v.add_child(_career_label(String(nxt.sub), 10, CC_MUTED, HORIZONTAL_ALIGNMENT_LEFT, true, 264.0))
	var cb := _btn("ABRIR CALENDARIO")
	cb.custom_minimum_size = Vector2(264, 32)
	cb.add_theme_font_size_override("font_size", 10)
	cb.pressed.connect(func(): sfx.play("click"); show_calendar())
	v.add_child(cb)
	return p

func _career_next_strip() -> PanelContainer:
	var nxt := _career_next_event()
	var p := _career_panel(CC_PANEL, CC_BORDER, 12, 0, 1)
	p.custom_minimum_size = Vector2(620, 140)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 10)
	p.add_child(m)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 12)
	m.add_child(h)
	h.add_child(_career_center(_career_icon("calendar", 54, CC_CYAN)))
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	v.add_child(_career_label("PRÓXIMO TORNEO", 9, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label(String(nxt.title), 21, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label(String(nxt.sub), 11, CC_MUTED, HORIZONTAL_ALIGNMENT_LEFT, true, 380.0))
	h.add_child(v)
	var b := _btn("VER CALENDARIO")
	b.custom_minimum_size = Vector2(150, 34)
	b.add_theme_font_size_override("font_size", 10)
	b.pressed.connect(func(): sfx.play("click"); show_calendar())
	h.add_child(_career_center(b))
	return p

func _career_trophy_card(name: String, season: int, locked: bool, requirement: String = "") -> PanelContainer:
	var p := _career_panel(CC_PANEL, CC_BORDER, 12, 0, 1)
	p.custom_minimum_size = Vector2(390, 180)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 10)
	m.add_theme_constant_override("margin_right", 10)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_bottom", 8)
	p.add_child(m)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 3)
	m.add_child(v)
	var ic := _career_icon("trophy", 62, CC_GOLD if not locked else CC_MUTED, CC_CYAN)
	ic.dim = locked
	v.add_child(_career_center(ic))
	v.add_child(_career_label(name.to_upper(), 13, CC_TEXT if not locked else CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, true, 360.0, true))
	v.add_child(_career_label(("CAMPEÓN · TEMPORADA " + str(season)) if not locked else requirement, 10, CC_GOLD if not locked else CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, true, 360.0))
	if locked:
		v.add_child(_career_center(_career_icon("lock", 18, CC_MUTED)))
	return p


func show_menu(p_career: Career) -> void :
	career = p_career
	_set_career_backdrop(false)
	_clear()
	if version_label != null:
		version_label.visible = true
	root_box.add_child(_title("TENIS ARCADE 3D"))
	root_box.add_child(_sub("CONSTRUYE TU LEYENDA EN EL CIRCUITO"))
	var wt: = _btn("MODO CARRERA", true)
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
	_set_career_backdrop(true)
	if version_label != null:
		version_label.visible = true
	root_box.add_child(_career_label("MODO CARRERA", 34, CC_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	root_box.add_child(_career_label("CREA TU JUGADOR Y EMPIEZA EN EL CIRCUITO", 12, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	var body := HBoxContainer.new()
	body.custom_minimum_size = Vector2(1240, 480)
	body.add_theme_constant_override("separation", 14)
	root_box.add_child(body)
	var left := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	left.custom_minimum_size = Vector2(360, 480)
	body.add_child(left)
	var lm := MarginContainer.new()
	lm.add_theme_constant_override("margin_left", 12)
	lm.add_theme_constant_override("margin_right", 12)
	lm.add_theme_constant_override("margin_top", 8)
	lm.add_theme_constant_override("margin_bottom", 10)
	left.add_child(lm)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 5)
	lm.add_child(lv)
	lv.add_child(_career_portrait(330, 280))
	var preview := _career_label("NUEVO JUGADOR", 22, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true)
	lv.add_child(preview)
	lv.add_child(_career_label("PROMESA DEL CIRCUITO", 10, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	lv.add_child(_career_label("Empiezas en el puesto #25 del ranking ATP.", 10, CC_MUTED))
	lv.add_child(HSeparator.new())
	for row in [["SAQUE", "saque", CC_GOLD], ["DERECHA", "derecha", CC_GREEN], ["REVÉS", "reves", CC_CYAN], ["VOLEA", "volea", CC_GOLD2], ["VELOCIDAD", "velocidad", CC_GREEN]]:
		lv.add_child(_career_stat_row(String(row[0]), _career_attr(String(row[1])), row[2]))
	var right := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	right.custom_minimum_size = Vector2(866, 480)
	body.add_child(right)
	var rm := MarginContainer.new()
	rm.add_theme_constant_override("margin_left", 18)
	rm.add_theme_constant_override("margin_right", 18)
	rm.add_theme_constant_override("margin_top", 14)
	rm.add_theme_constant_override("margin_bottom", 14)
	right.add_child(rm)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 10)
	rm.add_child(rv)
	rv.add_child(_career_label("DATOS DEL JUGADOR", 12, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	var name_in := LineEdit.new()
	name_in.max_length = 14
	name_in.placeholder_text = "Tu nombre"
	name_in.text = career.data.name if career != null else ""
	name_in.custom_minimum_size = Vector2(520, 54)
	name_in.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_in.add_theme_font_size_override("font_size", 24)
	name_in.add_theme_color_override("font_color", CC_TEXT)
	name_in.add_theme_color_override("font_placeholder_color", CC_MUTED)
	name_in.add_theme_color_override("caret_color", CC_GOLD)
	name_in.add_theme_stylebox_override("normal", _career_style(CC_PANEL2, CC_BORDER, 10, 8, 1))
	name_in.add_theme_stylebox_override("focus", _career_style(CC_PANEL2, CC_GOLD, 10, 8, 2))
	name_in.text_changed.connect(func(t: String): preview.text = (t.strip_edges().to_upper() if t.strip_edges() != "" else "NUEVO JUGADOR"))
	rv.add_child(_career_center(name_in))
	rv.add_child(_career_label("Tu nombre aparecerá en el ranking, las noticias y la vitrina de trofeos.", 10, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var stats_row := HBoxContainer.new()
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_theme_constant_override("separation", 8)
	stats_row.add_child(_career_news_mini("RANKING INICIAL", "#25", CC_GOLD))
	stats_row.add_child(_career_news_mini("TORNEOS", "10", CC_CYAN))
	stats_row.add_child(_career_news_mini("ENERGÍA", "100%", CC_GREEN))
	rv.add_child(stats_row)
	var info := _career_panel(CC_PANEL2, CC_BORDER, 10, 12, 1)
	info.custom_minimum_size = Vector2(820, 0)
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 4)
	info.add_child(iv)
	iv.add_child(_career_label("EMPIEZAS CON 3 PUNTOS DE MEJORA", 11, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	iv.add_child(_career_label("Sube potencia, velocidad o precisión desde JUGADOR / HABILIDADES. Cada victoria suma puntos de mejora y cada torneo consume energía.", 11, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 790.0))
	iv.add_child(_career_label("La carrera se guarda automáticamente. Puedes descansar, entrenar y competir en 10 torneos por temporada.", 10, CC_MUTED, HORIZONTAL_ALIGNMENT_LEFT, true, 790.0))
	rv.add_child(info)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(spacer)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 12)
	var start := _btn("EMPEZAR CARRERA", true)
	start.custom_minimum_size = Vector2(260, 46)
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
	btns.add_child(start)
	var back := _btn("VOLVER")
	back.custom_minimum_size = Vector2(180, 46)
	back.pressed.connect(func(): sfx.play("click"); back_to_menu.emit())
	btns.add_child(back)
	rv.add_child(btns)
	name_in.grab_focus()

func _career_kv(label: String, value: String, col: Color = CC_TEXT) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 8)
	h.add_child(_career_label(label, 11, CC_MUTED))
	var sp := Control.new()
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	h.add_child(_career_label(value, 12, col, HORIZONTAL_ALIGNMENT_RIGHT, false, -1.0, true))
	return h

func show_hub(msg: String, ok: = true) -> void :
	if msg != "":
		career_msg = msg
		career_msg_ok = ok
	_clear()
	_set_career_backdrop(true)
	if career == null:
		show_menu(null)
		return
	var d = career.data
	root_box.add_child(_career_topbar())
	if career_msg != "":
		var mp := _career_panel(CC_PANEL2, CC_BORDER, 10, 10, 1)
		mp.custom_minimum_size = Vector2(1240, 0)
		mp.add_child(_career_label(career_msg, 12, CC_GREEN if career_msg_ok else CC_RED, HORIZONTAL_ALIGNMENT_LEFT, true, 1210.0))
		root_box.add_child(mp)
		career_msg = ""
	var body := HBoxContainer.new()
	body.custom_minimum_size = Vector2(1240, 520)
	body.add_theme_constant_override("separation", 14)
	root_box.add_child(body)
	body.add_child(_career_player_card())
	var center := VBoxContainer.new()
	center.custom_minimum_size = Vector2(620, 520)
	center.add_theme_constant_override("separation", 12)
	body.add_child(center)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	center.add_child(actions)
	var can_train := career.can_train()
	var train_card := _career_action_card("ENTRENAR", "Mejora tus atributos y táctica", "train", CC_GREEN, func(): sfx.play("click"); show_training_select(), can_train, "SEMANA DE TRABAJO", "-" + str(Career.TRAIN_COST) + "% ENERGÍA")
	actions.add_child(train_card)
	var season_over := int(d.tIdx) >= Career.CAL.size()
	var due := career.at_tournament()
	var title := "TORNEO"
	var sub := "Compite en el circuito y suma puntos ATP"
	var footer := "PRÓXIMO: " + String(_career_next_event().title)
	var tour_action: Callable
	if season_over:
		title = "NUEVA TEMPORADA"
		sub = "Cierra el año y empieza el siguiente"
		footer = "LOS PUNTOS SE REDUCEN A LA MITAD"
		tour_action = func(): sfx.play("click"); career.end_season(); show_hub("Empieza la temporada " + str(int(career.data.season)) + ".")
	elif due and d.tour != null:
		title = "CONTINUAR"
		sub = "Tu torneo está en marcha"
		footer = "RONDA: " + career.round_name(Career.TIERS[Career.CAL[int(d.tour.idx)].t], int(d.tour.round)).to_upper()
		tour_action = func(): sfx.play("click"); show_calendar()
	elif due and career.can_enter():
		title = "INSCRIPCIÓN ABIERTA"
		sub = "Consulta el torneo y confirma tu inscripción"
		footer = "COSTE: -" + str(career.tourn_cost(int(d.tIdx))) + "% ENERGÍA"
		tour_action = func(): sfx.play("click"); show_calendar()
	else:
		footer = "ABRE EL CALENDARIO PARA VER LA SEMANA"
		tour_action = func(): sfx.play("click"); show_calendar()
	var tour_card := _career_action_card(title, sub, "trophy", CC_GOLD, tour_action, true, "CIRCUITO ATP", footer)
	actions.add_child(tour_card)
	var rest_footer := "ENERGÍA AL 100%" if not due else "SI DESCANSAS, NO TE INSCRIBES"
	var rest_card := _career_action_card("DESCANSAR", "Recupera energía y reduce fatiga", "rest", CC_CYAN, func(): sfx.play("click"); show_hub(career.rest_week()), d.tour == null, "RECUPERACIÓN", rest_footer)
	actions.add_child(rest_card)
	center.add_child(_career_next_strip())
	body.add_child(_career_news_panel())
	root_box.add_child(_career_nav("inicio"))
	if focus_first == null:
		focus_first = train_card if can_train else tour_card
	if focus_first != null:
		focus_first.grab_focus()

func show_player() -> void :
	_clear()
	_set_career_backdrop(true)
	if career == null:
		show_menu(null)
		return
	var d = career.data
	root_box.add_child(_career_topbar())
	root_box.add_child(_career_label("JUGADOR / HABILIDADES", 28, CC_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	var body := HBoxContainer.new()
	body.custom_minimum_size = Vector2(1240, 500)
	body.add_theme_constant_override("separation", 14)
	root_box.add_child(body)
	var left := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	left.custom_minimum_size = Vector2(340, 500)
	body.add_child(left)
	var lm := MarginContainer.new()
	lm.add_theme_constant_override("margin_left", 12)
	lm.add_theme_constant_override("margin_right", 12)
	lm.add_theme_constant_override("margin_top", 8)
	lm.add_theme_constant_override("margin_bottom", 10)
	left.add_child(lm)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 5)
	lm.add_child(lv)
	lv.add_child(_career_portrait(310, 220))
	lv.add_child(_career_label(String(d.name).to_upper(), 24, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	lv.add_child(_career_label(_career_status(), 11, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	lv.add_child(_career_label("MEJOR RANKING #" + str(_career_best_rank()) + " · TEMPORADA " + str(int(d.season)), 9, CC_MUTED))
	lv.add_child(HSeparator.new())
	for row in [["SAQUE", "saque", CC_GOLD], ["DERECHA", "derecha", CC_GREEN], ["REVÉS", "reves", CC_CYAN], ["VOLEA", "volea", CC_GOLD2], ["VELOCIDAD", "velocidad", CC_GREEN]]:
		lv.add_child(_career_stat_row(String(row[0]), _career_attr(String(row[1])), row[2]))
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(880, 500)
	right.add_theme_constant_override("separation", 10)
	body.add_child(right)
	var rp := _career_panel(CC_PANEL, CC_BORDER, 12, 10, 2)
	rp.custom_minimum_size = Vector2(880, 236)
	right.add_child(rp)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 4)
	rp.add_child(rv)
	rv.add_child(_career_label("CLASIFICACIÓN ATP", 12, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(856, 190)
	rv.add_child(scroll)
	scroll.add_child(_rank_table())
	var up := _career_panel(CC_PANEL, CC_BORDER, 12, 10, 2)
	up.custom_minimum_size = Vector2(880, 250)
	up.add_child(_stats_table())
	right.add_child(up)
	var del := Button.new()
	del.text = "BORRAR CARRERA"
	del.flat = true
	del.add_theme_font_size_override("font_size", 9)
	del.add_theme_color_override("font_color", CC_RED)
	del.add_theme_color_override("font_hover_color", Color("#ff9b91"))
	del.pressed.connect(func(): sfx.play("click"); Career.delete_save(); career_deleted.emit())
	lv.add_child(del)
	root_box.add_child(_career_nav("inicio"))

func _news_list_button(item: Dictionary, selected: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(392, 82)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_stylebox_override("normal", _career_card_style(CC_PANEL2 if selected else CC_PANEL, CC_GOLD if selected else CC_BORDER))
	b.add_theme_stylebox_override("hover", _career_card_style(CC_PANEL2, CC_GOLD))
	b.add_theme_stylebox_override("pressed", _career_card_style(CC_PANEL, CC_GOLD))
	b.add_theme_stylebox_override("focus", _career_card_style(Color(0, 0, 0, 0), CC_GOLD2))
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 10)
	m.add_theme_constant_override("margin_right", 10)
	m.add_theme_constant_override("margin_top", 7)
	m.add_theme_constant_override("margin_bottom", 7)
	b.add_child(m)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 1)
	m.add_child(v)
	v.add_child(_career_label(String(item.get("tag", "")), 8, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label(String(item.get("title", "")), 12, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 366.0, true))
	v.add_child(_career_label(String(item.get("date", "")), 8, CC_MUTED))
	return b

func _career_news_mini(label: String, value: String, col: Color) -> PanelContainer:
	var p := _career_panel(CC_PANEL2, CC_BORDER, 8, 8, 1)
	p.custom_minimum_size = Vector2(250, 78)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 1)
	p.add_child(v)
	v.add_child(_career_label(label, 9, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	v.add_child(_career_label(value, 15, col, HORIZONTAL_ALIGNMENT_CENTER, true, 234.0, true))
	return p

func _career_featured_news(item: Dictionary) -> PanelContainer:
	var surf := String(item.get("surface", "hard"))
	var accent := _career_surface_color(surf)
	var p := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	p.custom_minimum_size = Vector2(806, 520)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.add_theme_constant_override("margin_top", 12)
	m.add_theme_constant_override("margin_bottom", 12)
	p.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	var banner := PanelContainer.new()
	banner.custom_minimum_size = Vector2(778, 160)
	var bs := _career_style(accent.darkened(0.44), accent, 12, 0, 2)
	banner.add_theme_stylebox_override("panel", bs)
	v.add_child(banner)
	var bh := HBoxContainer.new()
	bh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bh.alignment = BoxContainer.ALIGNMENT_CENTER
	banner.add_child(bh)
	var news_tag := String(item.get("tag", ""))
	if news_tag.find("OFICIAL") >= 0:
		bh.add_child(_career_portrait(300, 160))
		var bv := VBoxContainer.new()
		bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bv.add_child(_career_center(_career_icon("medal", 52, CC_GOLD2, CC_CYAN)))
		bv.add_child(_career_label("SELECCIÓN NACIONAL · COPA DAVIS", 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true, 430.0, true))
		bh.add_child(bv)
	else:
		var bc := CenterContainer.new()
		bc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		banner.add_child(bc)
		var icon_kind := "trophy" if news_tag.find("TÍTULO") >= 0 else "ball"
		bc.add_child(_career_icon(icon_kind, 96, CC_GOLD2, CC_CYAN))
	var badge_row := HBoxContainer.new()
	badge_row.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_row.add_theme_constant_override("separation", 6)
	badge_row.add_child(_career_icon("star", 14, CC_GOLD))
	badge_row.add_child(_career_label("NOTICIA DE PORTADA · " + String(item.get("tag", "")), 9, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(badge_row)
	v.add_child(_career_label(String(item.get("title", "")), 26, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 770.0, true))
	v.add_child(_career_label(String(item.get("date", "")) + " · Circuito ATP", 10, CC_MUTED))
	v.add_child(_career_label(String(item.get("body", "")), 13, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 770.0))
	var tag := String(item.get("tag", ""))
	var reward_txt := ""
	if tag.find("OFICIAL") >= 0:
		reward_txt = "RECOMPENSAS DE CONVOCATORIA: +500 REPUTACIÓN · +15% MENTALIDAD · EVENTO ESPECIAL DESBLOQUEADO"
	elif tag.find("TÍTULO") >= 0:
		reward_txt = "TÍTULO OFICIAL · TROFEO DESBLOQUEADO · PUNTOS ATP ACREDITADOS"
	elif tag.find("RANKING") >= 0:
		reward_txt = "OBJETIVO: TOP 100 · +REPUTACIÓN · NUEVAS INVITACIONES"
	elif tag.find("RESULTADO") >= 0:
		reward_txt = "PUNTOS ATP SUMADOS · FORMA ACTUALIZADA"
	elif tag.find("PRÓXIMO") >= 0:
		reward_txt = "INSCRIPCIÓN ABIERTA · PREPARA LA SEMANA"
	if reward_txt != "":
		var rew := _career_panel(CC_PANEL2, CC_GOLD.darkened(0.35), 8, 8, 1)
		rew.custom_minimum_size = Vector2(770, 0)
		rew.add_child(_career_label(reward_txt, 10, CC_GOLD2, HORIZONTAL_ALIGNMENT_CENTER, true, 750.0))
		v.add_child(rew)
	var cta := String(item.get("cta", ""))
	if cta != "":
		var b := _btn(cta, true)
		b.custom_minimum_size = Vector2(340, 42)
		b.pressed.connect(func(): sfx.play("click"); _career_news_action(String(item.get("action", ""))))
		v.add_child(_career_center(b))
	v.add_child(HSeparator.new())
	var stats := HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 8)
	stats.add_child(_career_news_mini("RANKING ATP", "#" + str(career.my_rank()), CC_GOLD))
	stats.add_child(_career_news_mini("TÍTULOS", str(int(career.data.get("titles", 0))), CC_GOLD2))
	stats.add_child(_career_news_mini("PRÓXIMO", String(_career_next_event().title), CC_CYAN))
	v.add_child(stats)
	return p

func _career_news_action(action: String) -> void:
	match action:
		"calendar":
			show_calendar()
		"trophies":
			show_trophies()
		"player":
			show_player()
		_:
			show_calendar()

func show_career_news() -> void :
	_clear()
	_set_career_backdrop(true)
	if career == null:
		show_menu(null)
		return
	root_box.add_child(_career_topbar())
	root_box.add_child(_career_label("NOTICIAS DEL CIRCUITO", 28, CC_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	var body := HBoxContainer.new()
	body.custom_minimum_size = Vector2(1240, 520)
	body.add_theme_constant_override("separation", 14)
	root_box.add_child(body)
	var items := _career_news_items()
	career_news_sel = clampi(career_news_sel, 0, items.size() - 1)
	var left := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	left.custom_minimum_size = Vector2(420, 520)
	body.add_child(left)
	var lm := MarginContainer.new()
	lm.add_theme_constant_override("margin_left", 12)
	lm.add_theme_constant_override("margin_right", 12)
	lm.add_theme_constant_override("margin_top", 10)
	lm.add_theme_constant_override("margin_bottom", 10)
	left.add_child(lm)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 6)
	lm.add_child(lv)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	head.add_child(_career_icon("news", 20, CC_GOLD))
	head.add_child(_career_label("FEED DE NOTICIAS", 12, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	lv.add_child(head)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(394, 448)
	lv.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	for i in items.size():
		var idx: int = i
		var b := _news_list_button(items[i], i == career_news_sel)
		b.pressed.connect(func(): sfx.play("click"); career_news_sel = idx; show_career_news())
		list.add_child(b)
	body.add_child(_career_featured_news(items[career_news_sel]))
	root_box.add_child(_career_nav("noticias"))
	if list.get_child_count() > 0:
		(list.get_child(clampi(career_news_sel, 0, list.get_child_count() - 1)) as Control).grab_focus()

func _career_history_card() -> PanelContainer:
	var d = career.data
	var facts: Dictionary = d.get("facts", {})
	var p := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	p.custom_minimum_size = Vector2(360, 520)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 12)
	m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 10)
	p.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	m.add_child(v)
	v.add_child(_career_label("HISTORIAL DE CARRERA", 12, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label(String(d.name).to_upper(), 22, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_label(_career_status(), 10, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	v.add_child(_career_kv("MEJOR RANKING", "#" + str(_career_best_rank()), CC_GOLD))
	v.add_child(_career_kv("AÑOS EN EL CIRCUITO", str(int(d.season))))
	v.add_child(HSeparator.new())
	v.add_child(_career_kv("PARTIDOS JUGADOS", str(int(d.won) + int(d.lost))))
	v.add_child(_career_kv("VICTORIAS / DERROTAS", str(int(d.won)) + " - " + str(int(d.lost))))
	v.add_child(_career_kv("TÍTULOS TOTALES", str(int(d.titles)), CC_GOLD))
	v.add_child(_career_kv("FINALES DISPUTADAS", str(int(facts.get("finals", 0)))))
	v.add_child(_career_kv("PREMIOS GANADOS", "$" + _career_money(_career_prize()), CC_GOLD2))
	v.add_child(_career_kv("MEJOR RACHA", str(int(facts.get("best_streak", 0))) + " victorias"))
	v.add_child(HSeparator.new())
	v.add_child(_career_label("RECONOCIMIENTOS / LOGROS", 11, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	var achievements: Array = []
	if int(d.titles) > 0:
		achievements.append("PRIMER TÍTULO PROFESIONAL")
	if _career_best_rank() <= 200:
		achievements.append("TOP 200 ATP")
	if _career_best_rank() <= 100:
		achievements.append("TOP 100 ATP")
	if int(facts.get("best_streak", 0)) >= 3:
		achievements.append("RACHA DE " + str(int(facts.get("best_streak", 0))) + " VICTORIAS")
	if int(d.season) > 1:
		achievements.append("TEMPORADA " + str(int(d.season)) + " COMPLETADA")
	if career.my_rank() <= 100:
		achievements.append("CONVOCATORIA COPA DAVIS")
	if achievements.is_empty():
		achievements.append("EMPIEZA A GANAR PARTIDOS PARA DESBLOQUEAR LOGROS")
	for a in achievements:
		v.add_child(_career_label("✓  " + String(a), 10, CC_GREEN, HORIZONTAL_ALIGNMENT_LEFT, true, 330.0))
	return p

func _career_trophy_shelf() -> PanelContainer:
	var d = career.data
	var facts: Dictionary = d.get("facts", {})
	var by_tier: Dictionary = facts.get("titles_by_tier", {})
	var p := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	p.custom_minimum_size = Vector2(866, 520)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 12)
	m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 10)
	p.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	v.add_child(_career_label("VITRINA DE TROFEOS", 16, CC_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(840, 410)
	v.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)
	var won: Array = []
	for e in facts.get("champs", []):
		if String(e.get("champ", "")) == String(d.name):
			won.append(e)
	won.reverse()
	var shown := 0
	for e in won:
		if shown >= 4:
			break
		grid.add_child(_career_trophy_card(String(e.get("n", "")), int(e.get("season", 1)), false))
		shown += 1
	var locks: Array = []
	if int(by_tier.get("GS", 0)) == 0:
		locks.append(["GRAND SLAM", "GANA UN GRAND SLAM"])
	if int(by_tier.get("1000", 0)) == 0:
		locks.append(["MASTERS 1000", "GANA UN MASTERS 1000"])
	if int(by_tier.get("500", 0)) == 0:
		locks.append(["ATP 500", "GANA UN ATP 500"])
	locks.append(["COPA DAVIS", "REPRESENTA A TU PAÍS"])
	for lk in locks:
		if shown >= 4:
			break
		grid.add_child(_career_trophy_card(String(lk[0]), 0, true, String(lk[1])))
		shown += 1
	if shown == 0:
		grid.add_child(_career_trophy_card("PRIMER TÍTULO", 0, true, "GANA TU PRIMER TORNEO"))
	if won.size() > 4:
		v.add_child(_career_label("Y " + str(won.size() - 4) + " TÍTULOS MÁS EN EL HISTORIAL", 9, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	v.add_child(HSeparator.new())
	var summary := "GRAND SLAMS: " + str(int(by_tier.get("GS", 0))) + "  ·  MASTERS 1000: " + str(int(by_tier.get("1000", 0))) + "  ·  ATP 500: " + str(int(by_tier.get("500", 0))) + "  ·  ATP 250: " + str(int(by_tier.get("250", 0))) + "  ·  CHALLENGERS: " + str(int(by_tier.get("C", 0)))
	v.add_child(_career_label(summary, 10, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, true, 840.0, true))
	return p

func show_trophies() -> void :
	_clear()
	_set_career_backdrop(true)
	if career == null:
		show_menu(null)
		return
	root_box.add_child(_career_topbar())
	root_box.add_child(_career_label("HISTORIAL DE CARRERA · VITRINA DE TROFEOS", 28, CC_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	var body := HBoxContainer.new()
	body.custom_minimum_size = Vector2(1240, 520)
	body.add_theme_constant_override("separation", 14)
	root_box.add_child(body)
	body.add_child(_career_history_card())
	body.add_child(_career_trophy_shelf())
	root_box.add_child(_career_nav("trofeos"))

func show_training_select() -> void :
	_clear()
	_set_career_backdrop(true)
	if career == null:
		show_menu(null)
		return
	root_box.add_child(_career_topbar())
	root_box.add_child(_career_label("SELECCIONA UN MINIJUEGO DE ENTRENAMIENTO", 27, CC_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	root_box.add_child(_career_label("Mejora tus atributos antes del próximo torneo · Coste: -" + str(Career.TRAIN_COST) + "% Energía", 12, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var can_train := career.can_train()
	if not can_train:
		root_box.add_child(_career_label("No puedes entrenar ahora: energía insuficiente o torneo en curso.", 11, CC_RED, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(1240, 410)
	row.add_theme_constant_override("separation", 12)
	root_box.add_child(row)
	var c1 := _career_action_card("DERRIBO DE LATAS", "SAQUE · Derriba las latas del cuadro de saque antes de que se agote el tiempo.", "train", CC_GOLD, func(): _start_training("cans"), can_train, "RECOMENDADO · FÁCIL", "10 SAQUES · +FORMA · +1 MEJORA", 410.0, 290.0, 1)
	row.add_child(c1)
	var c2 := _career_action_card("LA MÁQUINA LOCA", "DERECHA / REVÉS · Devuelve las bolas a las dianas marcadas. Precisión y colocación.", "ball", CC_CYAN, func(): _start_training("targets"), can_train, "PRECISIÓN · MEDIO", "10 SAQUES · +FORMA", 410.0, 290.0, 3)
	row.add_child(c2)
	row.add_child(_career_action_card("MURO DE REFLEJOS", "VOLEA / VELOCIDAD · Encadena voleas sin que la bola toque el suelo.", "medal", CC_MUTED, func(): pass, false, "PRÓXIMAMENTE", "EN DISEÑO", 410.0, 290.0, 0))
	row.add_child(_career_action_card("CIRCUITO DE AGILIDAD", "VELOCIDAD / RESISTENCIA · Esprinta entre conos y completa el circuito.", "energy", CC_MUTED, func(): pass, false, "PRÓXIMAMENTE", "EN DISEÑO", 410.0, 290.0, 0))
	root_box.add_child(_career_label("La recompensa se aplica al volver al vestuario. Si no terminas el minijuego, la semana no cuenta.", 10, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	root_box.add_child(_career_nav("entrenar"))
	if can_train:
		c1.grab_focus()

func _start_training(mode: String) -> void :
	if career == null:
		return
	if not career.can_train():
		show_hub("No puedes entrenar ahora: revisa la energía o termina el torneo.", false)
		return
	sfx.play("click")
	training_from = "career"
	training_mode = mode
	play_training.emit()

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
	v.add_theme_constant_override("separation", 8)
	var d = career.data
	v.add_child(_career_label("PUNTOS DE MEJORA DISPONIBLES: " + str(int(d.free)) + "   (+2 por victoria, +1 por derrota)", 11, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	for s in [["pw", "POTENCIA", "Golpes más rápidos y duros"], ["sp", "VELOCIDAD", "Corres más rápido"], ["pr", "PRECISIÓN", "Menos errores al apuntar"]]:
		var h: = HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		var nm: = _career_label(String(s[1]), 11, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true)
		nm.custom_minimum_size = Vector2(96, 0)
		h.add_child(nm)
		h.add_child(_career_segments(float(d.stats[s[0]]), 10.0, CC_CYAN, 10, 280.0, 10.0))
		var val: = _career_label(str(int(d.stats[s[0]])) + "/10", 10, CC_MUTED)
		val.custom_minimum_size = Vector2(42, 0)
		h.add_child(val)
		var plus: = _btn("+")
		plus.custom_minimum_size = Vector2(40, 30)
		plus.disabled = d.free <= 0 or d.stats[s[0]] >= 10
		var key: String = s[0]
		plus.pressed.connect( func():
			sfx.play("click")
			if career.data.free > 0 and career.data.stats[key] < 10:
				career.data.stats[key] += 1
				career.data.free -= 1
				career.save()
			show_player())
		h.add_child(plus)
		var desc: = _career_label(String(s[2]), 10, CC_MUTED)
		desc.custom_minimum_size = Vector2(230, 0)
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
func _career_location(def: Dictionary) -> String:
	var city := String(def.get("city", ""))
	var country := String(def.get("country", ""))
	if city == "":
		return "Circuito ATP"
	return city + ((", " + country) if country != "" else "")

func _career_prize_for(t: String) -> String:
	var pts: int = int(Career.TIERS[t].pts)
	return "$" + _career_money(pts * 1200)

func show_calendar(sel: = -1) -> void :
	_clear()
	_set_career_backdrop(true)
	if career == null:
		show_menu(null)
		return
	var d = career.data
	root_box.add_child(_career_topbar())
	root_box.add_child(_career_label("CALENDARIO DE TORNEOS ATP / INFO DE TORNEO", 24, CC_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	root_box.add_child(_career_label("SEMANA " + str(int(d.week)) + " / " + _career_month(int(d.week)) + " (TEMPORADA " + str(int(d.season)) + ")", 11, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	if sel < 0:
		sel = clampi(int(d.tIdx), 0, Career.CAL.size() - 1)
	var cols: = HBoxContainer.new()
	cols.custom_minimum_size = Vector2(1240, 500)
	cols.add_theme_constant_override("separation", 12)
	root_box.add_child(cols)
	var left := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	left.custom_minimum_size = Vector2(300, 500)
	cols.add_child(left)
	var lm := MarginContainer.new()
	lm.add_theme_constant_override("margin_left", 10)
	lm.add_theme_constant_override("margin_right", 10)
	lm.add_theme_constant_override("margin_top", 9)
	lm.add_theme_constant_override("margin_bottom", 9)
	left.add_child(lm)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 4)
	lm.add_child(lv)
	lv.add_child(_career_label("CALENDARIO SEMANAL · " + _career_month(int(d.week)), 10, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	var mid := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	mid.custom_minimum_size = Vector2(430, 500)
	var right := _career_panel(CC_PANEL, CC_BORDER, 14, 0, 2)
	right.custom_minimum_size = Vector2(486, 500)
	cols.add_child(mid)
	cols.add_child(right)
	var focus_btn: Button = null
	for i in Career.CAL.size():
		var def: Dictionary = Career.CAL[i]
		var stt: Dictionary = career.tourn_status(i)
		var label: String = "SEM " + str(career.week_of(i)) + "  " + String(def.n)
		var b := _btn(label, i == sel)
		b.custom_minimum_size = Vector2(272, 34)
		b.add_theme_font_size_override("font_size", 10)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var idx: int = i
		b.focus_entered.connect( func(): _fill_sheet(mid, right, idx))
		b.pressed.connect( func(): sfx.play("click"); _fill_sheet(mid, right, idx))
		lv.add_child(b)
		if i == sel:
			focus_btn = b
	_fill_sheet(mid, right, sel)
	root_box.add_child(_career_nav("calendario"))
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
	var surf := String(def.s)
	var accent := _career_surface_color(surf)
	var mm := MarginContainer.new()
	mm.add_theme_constant_override("margin_left", 12)
	mm.add_theme_constant_override("margin_right", 12)
	mm.add_theme_constant_override("margin_top", 10)
	mm.add_theme_constant_override("margin_bottom", 10)
	mid.add_child(mm)
	var mv: = VBoxContainer.new()
	mv.add_theme_constant_override("separation", 6)
	mm.add_child(mv)
	var ban := PanelContainer.new()
	ban.custom_minimum_size = Vector2(406, 92)
	ban.add_theme_stylebox_override("panel", _career_style(accent.darkened(0.42), accent, 10, 10, 2))
	mv.add_child(ban)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 10)
	ban.add_child(bh)
	bh.add_child(_career_center(_career_icon("trophy", 48, CC_GOLD2, CC_CYAN)))
	var bv := VBoxContainer.new()
	bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bv.add_theme_constant_override("separation", 1)
	bv.add_child(_career_label(String(def.n).to_upper(), 19, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true, 330.0, true))
	bv.add_child(_career_label(String(T.n).to_upper() + " · " + _career_location(def), 10, Color(1, 1, 1, 0.82), HORIZONTAL_ALIGNMENT_LEFT, true, 330.0))
	bh.add_child(bv)
	mv.add_child(_career_label("SUPERFICIE: " + _career_surface_name(surf), 11, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	mv.add_child(_career_kv("PUNTOS AL CAMPEÓN", str(int(T.pts)) + " PTS", CC_GOLD))
	mv.add_child(_career_kv("PREMIO", _career_prize_for(String(def.t)), CC_GOLD2))
	mv.add_child(_career_kv("CUADRO", str(int(pow(2, T.rounds))) + " JUGADORES", CC_TEXT))
	mv.add_child(_career_kv("REQUISITO RANKING", "TOP " + str(int(T.hi) + 1) + " O CLASIFICATORIA", CC_TEXT))
	mv.add_child(_career_kv("COSTE DE ENERGÍA", str(career.tourn_cost(i)) + "%", CC_TEXT))
	mv.add_child(_career_kv("TU ESTADO", String(stt.txt), CC_GOLD if stt.play else CC_MUTED))
	mv.add_child(HSeparator.new())
	if i == int(d.tIdx) and (stt.play or d.tour != null):
		var brow := HBoxContainer.new()
		brow.alignment = BoxContainer.ALIGNMENT_CENTER
		brow.add_theme_constant_override("separation", 8)
		var pb: = _btn("CONTINUAR TORNEO" if d.tour else "INSCRIBIRSE", false, true)
		pb.custom_minimum_size = Vector2(220, 40)
		pb.pressed.connect( func(): sfx.play("click"); play_career_match.emit())
		brow.add_child(pb)
		if d.tour != null:
			var bb: = _btn("VER CUADRO")
			bb.custom_minimum_size = Vector2(150, 40)
			bb.pressed.connect(func(): sfx.play("click"); show_career_bracket())
			brow.add_child(bb)
		mv.add_child(brow)
	var vb: = _btn("VER VITRINA DE TROFEOS")
	vb.custom_minimum_size = Vector2(300, 32)
	vb.add_theme_font_size_override("font_size", 10)
	vb.pressed.connect(func(): sfx.play("click"); show_trophies())
	mv.add_child(_career_center(vb))
	var rm := MarginContainer.new()
	rm.add_theme_constant_override("margin_left", 12)
	rm.add_theme_constant_override("margin_right", 12)
	rm.add_theme_constant_override("margin_top", 10)
	rm.add_theme_constant_override("margin_bottom", 10)
	right.add_child(rm)
	var rv: = VBoxContainer.new()
	rv.add_theme_constant_override("separation", 5)
	rm.add_child(rv)
	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 6)
	rh.add_child(_career_icon("medal", 20, CC_GOLD))
	rh.add_child(_career_label("HISTORIAL Y ÚLTIMOS CAMPEONES", 10, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	rv.add_child(rh)
	rv.add_child(_career_label(String(def.n), 16, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	var hist: = career.tourn_history(String(def.n))
	if hist.is_empty():
		rv.add_child(_career_label("Aún no se ha jugado este torneo en tu carrera. Aquí aparecerán el campeón y tu resultado de cada temporada.", 10, CC_MUTED, HORIZONTAL_ALIGNMENT_LEFT, true, 440.0))
	else:
		for e in hist.slice(0, mini(6, hist.size())):
			var row := _career_panel(CC_PANEL2, CC_BORDER, 8, 7, 1)
			row.custom_minimum_size = Vector2(440, 0)
			var rvv := VBoxContainer.new()
			rvv.add_theme_constant_override("separation", 1)
			row.add_child(rvv)
			rvv.add_child(_career_label("TEMPORADA " + str(int(e.get("season", 1))) + " · " + String(e.get("res", "")), 9, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
			rvv.add_child(_career_label("Campeón: " + String(e.get("champ", "—")), 10, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
			rv.add_child(row)
	var mine: Array = []
	for h in d.get("hist", []):
		if String(h.get("n", "")) == String(def.n):
			mine.append(h)
	if not mine.is_empty():
		rv.add_child(HSeparator.new())
		rv.add_child(_career_label("TU HISTORIAL EN ESTE TORNEO", 10, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
		for h in mine:
			rv.add_child(_career_label(String(h.get("res", "")) + " · +" + str(int(h.get("pts", 0))) + " pts", 10, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 440.0))

func show_career_bracket() -> void :
	_clear()
	if career == null:
		show_menu(null)
		return
	if career.data.get("tour", null) == null:
		show_calendar()
		return
	_set_career_backdrop(true)
	root_box.add_child(_career_topbar())
	var d = career.data
	var t: Dictionary = d.tour
	var def: Dictionary = Career.CAL[int(t.idx)]
	var T: Dictionary = Career.TIERS[def.t]
	root_box.add_child(_career_label("CUADRO · " + String(def.n).to_upper(), 24, CC_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
	root_box.add_child(_career_label(String(T.n).to_upper() + " · " + _career_location(def) + " · " + _career_surface_name(String(def.s)), 11, CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var body := HBoxContainer.new()
	body.custom_minimum_size = Vector2(1240, 380)
	body.add_theme_constant_override("separation", 12)
	root_box.add_child(body)
	var rounds_row := HBoxContainer.new()
	rounds_row.custom_minimum_size = Vector2(870, 380)
	rounds_row.add_theme_constant_override("separation", 10)
	body.add_child(rounds_row)
	var round_now: int = int(t.get("round", 0))
	var opps: Array = t.get("opps", [])
	for i in int(T.rounds):
		var card := _career_panel(CC_PANEL, CC_BORDER, 12, 0, 2)
		card.custom_minimum_size = Vector2(205, 220)
		card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var cm := MarginContainer.new()
		cm.add_theme_constant_override("margin_left", 10)
		cm.add_theme_constant_override("margin_right", 10)
		cm.add_theme_constant_override("margin_top", 10)
		cm.add_theme_constant_override("margin_bottom", 10)
		card.add_child(cm)
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 5)
		cm.add_child(cv)
		var won: bool = i < round_now
		var live: bool = i == round_now
		var icon_kind := "trophy" if won else ("ball" if live else "lock")
		var ic := _career_icon(icon_kind, 52, CC_GOLD if won else (CC_CYAN if live else CC_MUTED), CC_CYAN)
		if not won and not live:
			ic.dim = true
		cv.add_child(_career_center(ic))
		cv.add_child(_career_label(career.round_name(T, i).to_upper(), 10, CC_GOLD if live else CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
		var opp_name: String = String(opps[i]) if i < opps.size() else "—"
		cv.add_child(_career_label(opp_name, 11, CC_TEXT if (won or live) else CC_MUTED, HORIZONTAL_ALIGNMENT_CENTER, true, 180.0, true))
		var status := "GANADO" if won else ("EN JUEGO" if live else "PENDIENTE")
		cv.add_child(_career_label(status, 9, CC_GREEN if won else (CC_GOLD if live else CC_MUTED), HORIZONTAL_ALIGNMENT_CENTER, false, -1.0, true))
		rounds_row.add_child(card)
	var field := _career_panel(CC_PANEL, CC_BORDER, 12, 0, 2)
	field.custom_minimum_size = Vector2(350, 380)
	body.add_child(field)
	var fm := MarginContainer.new()
	fm.add_theme_constant_override("margin_left", 12)
	fm.add_theme_constant_override("margin_right", 12)
	fm.add_theme_constant_override("margin_top", 10)
	fm.add_theme_constant_override("margin_bottom", 10)
	field.add_child(fm)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 2)
	fm.add_child(fv)
	fv.add_child(_career_label("JUGADORES DEL CUADRO", 10, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	fv.add_child(_career_label("TÚ", 11, CC_GOLD, HORIZONTAL_ALIGNMENT_LEFT, false, -1.0, true))
	for nm in t.get("field", []):
		fv.add_child(_career_label(String(nm), 9, CC_TEXT, HORIZONTAL_ALIGNMENT_LEFT, true, 320.0))
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 10)
	if not bool(t.get("done", false)) and not bool(t.get("eliminated", false)):
		var pb := _btn("JUGAR PARTIDO", false, true)
		pb.custom_minimum_size = Vector2(240, 40)
		pb.pressed.connect(func(): sfx.play("click"); play_career_match.emit())
		btns.add_child(pb)
	var back := _btn("VOLVER AL CALENDARIO")
	back.custom_minimum_size = Vector2(240, 40)
	back.pressed.connect(func(): sfx.play("click"); show_calendar())
	btns.add_child(back)
	root_box.add_child(btns)
	root_box.add_child(_career_nav("calendario"))
