class_name CareerIcon
extends Control

# Iconos vectoriales del modo carrera. Se dibujan a cualquier tamaño y
# comparten el lenguaje visual de las tarjetas (azul noche + oro/cian).

var kind: String = "ball"
var tint: Color = Color("#f2b84b")
var accent: Color = Color("#59c7e8")
var dim: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	queue_redraw()

func _draw() -> void:
	var s: float = minf(size.x, size.y)
	if s <= 1.0:
		return
	var c: Vector2 = size * 0.5
	var col: Color = tint
	if dim:
		col = col.darkened(0.45)
		col.a = 0.75
	match kind:
		"ball":
			_draw_ball(c, s, col)
		"trophy":
			_draw_trophy(c, s, col)
		"calendar":
			_draw_calendar(c, s, col)
		"energy":
			_draw_energy(c, s, col)
		"train":
			_draw_train(c, s, col)
		"rest":
			_draw_rest(c, s, col)
		"news":
			_draw_news(c, s, col)
		"rank":
			_draw_rank(c, s, col)
		"coin":
			_draw_coin(c, s, col)
		"lock":
			_draw_lock(c, s, col)
		"star":
			_draw_star(c, s, col)
		"arrow":
			_draw_arrow(c, s, col)
		"medal":
			_draw_medal(c, s, col)
		_:
			draw_circle(c, s * 0.38, col)

func _draw_ball(c: Vector2, s: float, col: Color) -> void:
	var r: float = s * 0.40
	draw_circle(c, r, Color("#d8f34a") if not dim else col)
	var w: float = maxf(1.4, s * 0.035)
	draw_arc(c, r, -PI * 0.86, PI * 0.86, 28, Color(1, 1, 1, 0.92), w, true)
	draw_arc(c + Vector2(-r * 0.35, 0.0), r * 0.92, -PI * 0.62, PI * 0.62, 24, Color(1, 1, 1, 0.75), w, true)
	draw_circle(c + Vector2(-r * 0.25, -r * 0.25), r * 0.16, Color(1, 1, 1, 0.32))

func _draw_trophy(c: Vector2, s: float, col: Color) -> void:
	var body: Color = col
	var dark: Color = col.darkened(0.35)
	var light: Color = col.lightened(0.30)
	var w: float = s * 0.48
	var top: float = c.y - s * 0.30
	var bowl_bottom: float = c.y + s * 0.02
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(c.x - w * 0.5, top),
		Vector2(c.x + w * 0.5, top),
		Vector2(c.x + w * 0.34, bowl_bottom),
		Vector2(c.x - w * 0.34, bowl_bottom),
	])
	draw_colored_polygon(pts, body)
	draw_line(Vector2(c.x - w * 0.5, top), Vector2(c.x + w * 0.5, top), light, maxf(1.5, s * 0.025), true)
	# Asas
	draw_arc(Vector2(c.x - w * 0.5, top + s * 0.075), s * 0.13, -PI * 0.55, PI * 0.55, 18, body, maxf(2.0, s * 0.045), true)
	draw_arc(Vector2(c.x + w * 0.5, top + s * 0.075), s * 0.13, PI * 0.45, PI * 1.55, 18, body, maxf(2.0, s * 0.045), true)
	# Pie y base
	draw_rect(Rect2(c.x - s * 0.055, bowl_bottom - 1.0, s * 0.11, s * 0.19), dark)
	draw_rect(Rect2(c.x - s * 0.20, bowl_bottom + s * 0.17, s * 0.40, s * 0.075), dark)
	draw_rect(Rect2(c.x - s * 0.24, bowl_bottom + s * 0.235, s * 0.48, s * 0.055), body)
	draw_circle(Vector2(c.x - w * 0.18, top + s * 0.10), s * 0.035, Color(1, 1, 1, 0.35))

func _draw_calendar(c: Vector2, s: float, col: Color) -> void:
	var w: float = s * 0.78
	var h: float = s * 0.72
	var r: Rect2 = Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h)
	draw_rect(r, Color("#e8f1ff") if not dim else col, true)
	draw_rect(Rect2(r.position.x, r.position.y, w, h * 0.24), accent if not dim else col.darkened(0.45), true)
	draw_rect(Rect2(r.position.x + w * 0.14, r.position.y - h * 0.08, w * 0.10, h * 0.20), col.darkened(0.25), true)
	draw_rect(Rect2(r.position.x + w * 0.76 - w * 0.10, r.position.y - h * 0.08, w * 0.10, h * 0.20), col.darkened(0.25), true)
	var line_col: Color = Color(0.12, 0.22, 0.36, 0.55) if not dim else col.darkened(0.3)
	for i in 3:
		var y: float = r.position.y + h * (0.40 + i * 0.18)
		draw_line(Vector2(r.position.x + w * 0.12, y), Vector2(r.position.x + w * 0.88, y), line_col, maxf(1.0, s * 0.018), true)
	for i in 2:
		var x: float = r.position.x + w * (0.37 + i * 0.26)
		draw_line(Vector2(x, r.position.y + h * 0.30), Vector2(x, r.position.y + h * 0.88), line_col, maxf(1.0, s * 0.018), true)

func _draw_energy(c: Vector2, s: float, col: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(c.x + s * 0.04, c.y - s * 0.46),
		Vector2(c.x - s * 0.26, c.y + s * 0.06),
		Vector2(c.x - s * 0.02, c.y + s * 0.06),
		Vector2(c.x - s * 0.12, c.y + s * 0.46),
		Vector2(c.x + s * 0.30, c.y - s * 0.10),
		Vector2(c.x + s * 0.06, c.y - s * 0.10),
	])
	draw_colored_polygon(pts, col)
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[4], pts[5], pts[0]]), col.lightened(0.25), maxf(1.0, s * 0.018), true)

func _draw_train(c: Vector2, s: float, col: Color) -> void:
	# Diana con la bola entrando.
	draw_arc(c, s * 0.34, 0.0, TAU, 32, col, maxf(2.0, s * 0.045), true)
	draw_arc(c, s * 0.20, 0.0, TAU, 28, col.darkened(0.25), maxf(1.5, s * 0.032), true)
	draw_circle(c, s * 0.095, col.lightened(0.25))
	draw_circle(c + Vector2(s * 0.30, -s * 0.28), s * 0.075, Color("#d8f34a"))
	draw_line(c + Vector2(s * 0.16, -s * 0.10), c + Vector2(s * 0.25, -s * 0.20), Color(1, 1, 1, 0.35), maxf(1.0, s * 0.018), true)

func _draw_rest(c: Vector2, s: float, col: Color) -> void:
	var w: float = s * 0.72
	var h: float = s * 0.24
	# Banco
	draw_rect(Rect2(c.x - w * 0.5, c.y + s * 0.05, w, h * 0.55), col, true)
	draw_rect(Rect2(c.x - w * 0.42, c.y - h * 0.35, w * 0.84, h * 0.48), col.darkened(0.18), true)
	draw_rect(Rect2(c.x - w * 0.42, c.y + s * 0.30, w * 0.10, s * 0.22), col.darkened(0.35), true)
	draw_rect(Rect2(c.x + w * 0.32, c.y + s * 0.30, w * 0.10, s * 0.22), col.darkened(0.35), true)
	# Luna/descanso
	draw_circle(c + Vector2(s * 0.30, -s * 0.30), s * 0.14, col.lightened(0.25))
	draw_circle(c + Vector2(s * 0.36, -s * 0.34), s * 0.12, Color(0.04, 0.08, 0.14, 0.9))

func _draw_news(c: Vector2, s: float, col: Color) -> void:
	var w: float = s * 0.74
	var h: float = s * 0.58
	var r: Rect2 = Rect2(c.x - w * 0.5, c.y - h * 0.5, w, h)
	draw_rect(r, Color("#e8f1ff") if not dim else col, true)
	draw_rect(Rect2(r.position.x, r.position.y, w * 0.42, h * 0.34), accent if not dim else col.darkened(0.4), true)
	var line_col: Color = Color(0.12, 0.22, 0.36, 0.55) if not dim else col.darkened(0.3)
	for i in 4:
		var y: float = r.position.y + h * (0.14 + i * 0.16)
		var x0: float = r.position.x + w * (0.50 if i < 2 else 0.10)
		draw_line(Vector2(x0, y), Vector2(r.position.x + w * 0.90, y), line_col, maxf(1.0, s * 0.018), true)
	draw_line(Vector2(r.position.x + w * 0.10, r.position.y + h * 0.78), Vector2(r.position.x + w * 0.90, r.position.y + h * 0.78), line_col, maxf(1.0, s * 0.018), true)

func _draw_rank(c: Vector2, s: float, col: Color) -> void:
	var base: float = c.y + s * 0.32
	var bar_w: float = s * 0.13
	for i in 3:
		var h: float = s * (0.20 + i * 0.16)
		draw_rect(Rect2(c.x - s * 0.28 + i * s * 0.20, base - h, bar_w, h), col if i < 2 else col.lightened(0.25), true)
	draw_line(Vector2(c.x - s * 0.36, base), Vector2(c.x + s * 0.36, base), col.darkened(0.25), maxf(1.0, s * 0.025), true)

func _draw_coin(c: Vector2, s: float, col: Color) -> void:
	draw_circle(c, s * 0.38, col)
	draw_circle(c, s * 0.30, col.darkened(0.18))
	draw_circle(c, s * 0.20, col.lightened(0.16))
	var font: Font = ThemeDB.fallback_font
	if font != null:
		draw_string(font, c + Vector2(-s * 0.20, s * 0.09), "PT", HORIZONTAL_ALIGNMENT_CENTER, s * 0.40, int(maxf(8.0, s * 0.20)), Color("#3b2604"))

func _draw_lock(c: Vector2, s: float, col: Color) -> void:
	var body: Rect2 = Rect2(c.x - s * 0.22, c.y - s * 0.02, s * 0.44, s * 0.34)
	draw_rect(body, col, true)
	draw_arc(Vector2(c.x, c.y - s * 0.08), s * 0.16, PI, TAU, 20, col, maxf(2.0, s * 0.045), true)
	draw_circle(Vector2(c.x, c.y + s * 0.12), s * 0.055, Color(0.04, 0.08, 0.14, 0.9))
	draw_rect(Rect2(c.x - s * 0.025, c.y + s * 0.12, s * 0.05, s * 0.10), Color(0.04, 0.08, 0.14, 0.9), true)

func _draw_star(c: Vector2, s: float, col: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	var outer: float = s * 0.40
	var inner: float = s * 0.17
	for i in 10:
		var ang: float = -PI * 0.5 + i * PI / 5.0
		var rr: float = outer if i % 2 == 0 else inner
		pts.append(c + Vector2(cos(ang), sin(ang)) * rr)
	draw_colored_polygon(pts, col)

func _draw_arrow(c: Vector2, s: float, col: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(c.x - s * 0.30, c.y + s * 0.10),
		Vector2(c.x, c.y - s * 0.24),
		Vector2(c.x + s * 0.30, c.y + s * 0.10),
	])
	draw_polyline(pts, col, maxf(2.0, s * 0.07), true)
	draw_line(Vector2(c.x, c.y - s * 0.24), Vector2(c.x, c.y + s * 0.30), col, maxf(2.0, s * 0.07), true)

func _draw_medal(c: Vector2, s: float, col: Color) -> void:
	draw_circle(c, s * 0.30, col)
	draw_circle(c, s * 0.23, col.darkened(0.22))
	draw_colored_polygon(PackedVector2Array([
		Vector2(c.x - s * 0.26, c.y - s * 0.08),
		Vector2(c.x - s * 0.10, c.y - s * 0.42),
		Vector2(c.x + s * 0.02, c.y - s * 0.10),
	]), accent)
	draw_colored_polygon(PackedVector2Array([
		Vector2(c.x + s * 0.26, c.y - s * 0.08),
		Vector2(c.x + s * 0.10, c.y - s * 0.42),
		Vector2(c.x - s * 0.02, c.y - s * 0.10),
	]), accent.darkened(0.15))
	_draw_star(c + Vector2(0, s * 0.02), s * 0.34, col.lightened(0.35))
