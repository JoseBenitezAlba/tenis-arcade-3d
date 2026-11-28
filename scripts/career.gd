class_name Career
extends RefCounted


const SAVE_PATH: = "user://career.save"

const SAVE_TMP: = "user://career.save.tmp"
const SAVE_BAK: = "user://career.save.bak"
const SAVE_VERSION: = 2
const RNAMES: = ["Octavos", "Cuartos", "Semifinal", "Final"]


const POOL0: = [
	["Alex Zvereff", 0.99, 2000, 1], ["Janiel Sinnar", 0.985, 2800, 1], ["Carlos Alcaca", 0.97, 2600, 2],
	["Ben Chelton", 0.9, 1500, 2], ["Daniil Medelle", 0.9, 1700, 0], ["Novak Djokovitz", 0.86, 2200, 0],
	["Jack Drapper", 0.82, 1500, 2], ["Taylor Fritzz", 0.82, 1500, 2], ["Alex de Minaurr", 0.82, 1150, 0],
	["Frances Tiafo", 0.79, 700, 2], ["Kasper Ruud", 0.78, 1300, 0], ["Holger Runne", 0.7, 1300, 2], ["Lorenzo Musseti", 0.74, 1050, 1],
	["Andrei Rubleff", 0.76, 1250, 2], ["Stefanos Tsitsipass", 0.72, 1000, 1],
	["Tommy Paull", 0.7, 850, 1], ["Grigor Dimitroff", 0.7, 800, 1], ["Hubert Hurkatz", 0.68, 750, 2],
	["Sebastian Kordda", 0.66, 500, 1], ["Alexei Popyrine", 0.64, 600, 2], ["Francisco Serundolo", 0.62, 550, 0],
	["Ugo Humber", 0.6, 450, 1], ["Jakub Mensikk", 0.6, 400, 2], ["Joao Fonsecca", 0.6, 350, 2], 
]

const RENAME: = {"Carlos Alcaraz": "Carlos Alcaca", "Jannik Sinner": "Janiel Sinnar", "Novak Djokovic": "Novak Djokovitz", "Alexander Zverev": "Alex Zvereff", "Daniil Medvedev": "Daniil Medelle", "Jack Draper": "Jack Drapper", "Taylor Fritz": "Taylor Fritzz", "Holger Rune": "Holger Runne", "Casper Ruud": "Kasper Ruud", "Andrey Rublev": "Andrei Rubleff", "Alex de Minaurr": "Alex de Minaurr", "Lorenzo Musetti": "Lorenzo Musseti", "Stefanos Tsitsipas": "Stefanos Tsitsipass", "Ben Shelton": "Ben Chelton", "Tommy Paul": "Tommy Paull", "Grigor Dimitrov": "Grigor Dimitroff", "Hubert Hurkacz": "Hubert Hurkatz", "Frances Tiafoe": "Frances Tiafo", "Alexei Popyrin": "Alexei Popyrine", "Francisco Cerúndolo": "Francisco Serundolo", "Sebastian Korda": "Sebastian Kordda", "Ugo Humbert": "Ugo Humber", "Jakub Mensik": "Jakub Mensikk", "Joao Fonseca": "Joao Fonsecca"}

const TIERS: = {
	"C": {"n": "Challenger", "pts": 80, "rounds": 3, "lo": 10, "hi": 23}, 
	"250": {"n": "ATP 250", "pts": 250, "rounds": 3, "lo": 6, "hi": 23}, 
	"500": {"n": "ATP 500", "pts": 500, "rounds": 4, "lo": 3, "hi": 23}, 
	"1000": {"n": "Masters 1000", "pts": 1000, "rounds": 4, "lo": 0, "hi": 23}, 
	"GS": {"n": "Grand Slam", "pts": 2000, "rounds": 4, "lo": 0, "hi": 23}, 
	"F": {"n": "Finales", "pts": 1500, "rounds": 3, "lo": 0, "hi": 11}, 
}
const CAL: = [
	{"n": "Challenger del Sur", "t": "C", "s": "clay", "d": true, "city": "Buenos Aires", "country": "ARG"},
	{"n": "Open Costa Azul", "t": "250", "s": "hard", "d": true, "city": "Niza", "country": "FRA"},
	{"n": "Abierto de Oceanía", "t": "GS", "s": "hard", "d": false, "city": "Melbourne", "country": "AUS"},
	{"n": "Copa del Golfo", "t": "500", "s": "hard", "d": true, "city": "Dubái", "country": "UAE"},
	{"n": "Masters Palmeral", "t": "1000", "s": "grass", "d": true, "city": "Miami", "country": "USA"},
	{"n": "Masters Tierra Roja", "t": "1000", "s": "clay", "d": true, "city": "Madrid", "country": "ESP"},
	{"n": "Gran Premio Condal", "t": "500", "s": "grass", "d": true, "city": "Barcelona", "country": "ESP"},
	{"n": "Grand Slam de la Capital", "t": "GS", "s": "clay", "d": true, "city": "París", "country": "FRA"},
	{"n": "Abierto del Atlántico", "t": "500", "s": "hard", "d": false, "city": "Nueva York", "country": "USA"},
	{"n": "Finales del Circuito", "t": "F", "s": "hard", "d": false, "city": "Turín", "country": "ITA"},
]

# Semana del año en que empieza cada torneo (52 semanas por temporada).
const WEEKS: = [3, 8, 13, 19, 24, 29, 34, 39, 44, 50]
# Valores provisionales de balance, pendientes de probar jugando.
const ENERGY_COST: = {"C": 15, "250": 20, "500": 25, "1000": 30, "GS": 35, "F": 30}
const TRAIN_COST: = 20
const FORM_START: = 50.0

var data: = {}

static func randn() -> float:
	return (randf() + randf() + randf() - 1.5) / 0.75

static func exists_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_BAK)

static func _load_from(path: String) -> Career:
	if not FileAccess.file_exists(path):
		return null
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var txt: = f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("v", 0)) not in [1, 2]:
		return null
	var c: = Career.new()
	c.data = parsed
	c.migrate_v2()
	return c

static func load_saved() -> Career:


	var c: = _load_from(SAVE_PATH)
	if c == null:
		c = _load_from(SAVE_BAK)
	if c == null:
		return null
	c._migrate_names()
	return c

func _migrate_names() -> void :

	if data.has("pool"):
		for pl in data.pool:
			if RENAME.has(pl.get("n", "")):
				pl.n = RENAME[pl.n]

			if not pl.has("sty"):
				pl["sty"] = _style_of(pl.get("n", ""))
	if data.has("tour") and typeof(data.tour) == TYPE_DICTIONARY:
		var t: Dictionary = data.tour
		for k in ["opps", "field"]:
			if t.has(k) and typeof(t[k]) == TYPE_ARRAY:
				for i in t[k].size():
					if RENAME.has(t[k][i]):
						t[k][i] = RENAME[t[k][i]]
		save()

static func delete_save() -> void :
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

func new_career(pname: String) -> void :
	var pool: = []
	for p in POOL0:
		pool.append({"n": p[0], "r": p[1], "pts": p[2], "sty": int(p[3]) if p.size() > 3 else hash(p[0]) % 3})
	data = {
		"v": 2, "name": pname, "stats": {"pw": 3, "sp": 3, "pr": 3}, "free": 3, 
		"season": 1, "tIdx": 0, "pts": 0, "pool": pool, "tour": null, 
		"hist": [], "won": 0, "lost": 0, "titles": 0, 
	}
	migrate_v2()
	save()

func save() -> void :


	data["v"] = SAVE_VERSION
	var f: = FileAccess.open(SAVE_TMP, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	# La copia .bak solo se renueva si el guardado actual es legible: así un archivo roto no la pisa.
	if FileAccess.file_exists(SAVE_PATH) and _load_from(SAVE_PATH) != null:
		DirAccess.copy_absolute(SAVE_PATH, SAVE_BAK)
	DirAccess.rename_absolute(SAVE_TMP, SAVE_PATH)

func standings() -> Array:
	var a: = []
	for p in data.pool:
		a.append({"n": p.n, "pts": p.pts, "r": p.r, "me": false})
	a.append({"n": data.name, "pts": data.pts, "r": 0.0, "me": true})
	a.sort_custom( func(x, y): return x.pts > y.pts if x.pts != y.pts else x.r > y.r)
	return a

func my_rank() -> int:
	var st: = standings()
	for i in st.size():
		if st[i].me:
			return i + 1
	return st.size()

func round_name(t: Dictionary, i: int) -> String:
	return RNAMES.slice(4 - t.rounds)[i]

func start_tournament() -> void :
	var def: Dictionary = CAL[data.tIdx]
	var T: Dictionary = TIERS[def.t]
	var idxs: = range(data.pool.size())
	idxs.sort_custom( func(a, b): return data.pool[a].r > data.pool[b].r if data.pool[a].r != data.pool[b].r else a < b)
	var eligible: = []
	for i in range(T.lo, T.hi + 1):
		eligible.append(data.pool[idxs[i]])
	for i in range(eligible.size() - 1, 0, -1):
		var j: = randi() % (i + 1)
		var tmp = eligible[i]
		eligible[i] = eligible[j]
		eligible[j] = tmp
	var need: = int(pow(2, T.rounds)) - 1
	var field: Array = eligible.slice(0, need)
	if field.size() < need:
		var rest: = []
		for p in data.pool:
			if not field.has(p):
				rest.append(p)
		field.append_array(rest.slice(0, need - field.size()))
	field.sort_custom( func(a, b): return a.r < b.r)
	var opps: = []
	for i in T.rounds:
		opps.append(field[round(i * (field.size() - 1.0) / (T.rounds - 1.0))].n)
	var field_names: = []
	for f in field:
		field_names.append(f.n)
	data.tour = {"idx": data.tIdx, "round": 0, "opps": opps, "field": field_names}
	save()

func opp_profile(pname: String) -> Dictionary:
	for p in data.pool:
		if p.n == pname:
			return p
	return {}

func training_done() -> bool:
	return int(data.get("train_t", -1)) == int(data.get("tIdx", -1))

func mark_training_done() -> void :
	data["train_t"] = int(data.get("tIdx", 0))
	save()

func current_opp() -> Dictionary:
	return opp_profile(data.tour.opps[data.tour.round])

static func _style_of(pname: String) -> int:
	for p in POOL0:
		if p[0] == pname and p.size() > 3:
			return int(p[3])
	return 1

static func style_name(sty: int) -> String:
	return ["Defensivo", "Equilibrado", "Agresivo"][clampi(sty, 0, 2)]



const PERS_CURATED: = {
	"Taylor Fritzz": "sv", 
	"Alex de Minaurr": "counter", 
	"Daniil Medelle": "counter", 
	"Novak Djokovitz": "counter", 
}
static func pers_of(pname: String) -> String:
	if PERS_CURATED.has(pname):
		return PERS_CURATED[pname]
	var h: int = abs(pname.hash()) % 4
	return ["sv", "counter", "power", ""][h]

static func pers_name(pers: String) -> String:
	return {"sv": "Saque-volea", "counter": "Contragolpe", "power": "Potencia"}.get(pers, "")

static func pers_suffix(pers: String) -> String:
	return {"sv": " · S/V", "counter": " · CTR", "power": " · POT"}.get(pers, "")

static func params_for(r: float, sty: int = 1, pers: String = "", round_i: int = -1, rounds: int = 3, atp_rank: int = 0) -> Dictionary:





	var risk: float = [0.3, 0.5, 0.75][clampi(sty, 0, 2)]
	var spd: float = [1.07, 1.0, 0.97][clampi(sty, 0, 2)]
	var rea: float = [1.0, 1.0, 0.88][clampi(sty, 0, 2)]
	var errm: float = [0.82, 1.0, 1.18][clampi(sty, 0, 2)]
	var late: float = 0.0
	if round_i >= 0 and rounds > 1:
		late = clampf(float(round_i) / float(rounds - 1), 0.0, 1.0)
	var strength_elite: float = clampf((r - 0.8) / 0.2, 0.0, 1.0)
	var rank_elite: float = clampf((16.0 - float(atp_rank)) / 15.0, 0.0, 1.0) if atp_rank > 0 else 0.0
	var elite: float = maxf(strength_elite, rank_elite)
	var out: = {
		"speed": clampf((4.3 + 2.6 * r) * spd + 0.55 * elite + 0.35 * late, 3.5, 8.4),
		"react": clampf((0.46 - 0.34 * r) * rea - 0.06 * elite - 0.03 * late, 0.035, 0.5),
		"err": clampf((0.95 - 0.7 * r) * errm * (1.0 - 0.35 * elite) * (1.0 - 0.18 * late), 0.08, 1.6),
		"miss": maxf(0.015, (0.32 - 0.27 * r) * (1.0 - 0.55 * elite) * (1.0 - 0.25 * late)),
		"risk": risk, 
		"attack": 0.25 * elite + 0.15 * late,
		"serve_lo": 47.2 + 4.2 * elite + 1.0 * late,
		"serve_hi": 51.0 + 6.0 * elite + 1.5 * late,
	}

	if pers == "sv":
		out["style"] = "sv"
		out["risk"] = minf(1.0, out["risk"] + 0.1)
	elif pers == "counter":
		out["style"] = "counter"
		out["speed"] = out["speed"] + 0.4
		out["err"] = out["err"] * 0.75
		out["miss"] = out["miss"] * 0.5
		out["risk"] = out["risk"] * 0.7
	elif pers == "power":
		out["style"] = "power"
		out["speed"] = out["speed"] + 0.15
		out["err"] = out["err"] * 1.08
		out["risk"] = minf(1.0, out["risk"] + 0.15)
	return out

func player_from_stats() -> Dictionary:

	var st: Dictionary = data.get("stats", {}) if data else {}
	var sp: float = float(st.get("sp", 3))
	var pw: float = float(st.get("pw", 3))
	var pr: float = float(st.get("pr", 3))
	# Forma (±6 %) y energía baja (hasta -15 %) ajustan al jugador, con límites suaves.
	var fm: float = 1.0 + (form() - 50.0) / 50.0 * 0.06 if data.has("form") else 1.0
	var en: float = (0.85 + 0.15 * clampf(energy() / 50.0, 0.0, 1.0)) if data.has("energy") else 1.0
	return {"speed": (5.8 + 0.28 * sp) * fm * en, "T": (1.08 - 0.02 * pw) / (fm * en), "err": (1.5 - 0.1 * pr) / (fm * en)}

func finish_tournament(wins: int) -> String:
	var def: Dictionary = CAL[data.tour.idx]
	var T: Dictionary = TIERS[def.t]
	var n: int = T.rounds
	var fr: = [0.05, 0.15, 0.4, 0.7, 1.0] if n == 4 else [0.15, 0.4, 0.7, 1.0]
	var pts: = int(round(T.pts * fr[wins]))
	data.pts += pts
	var champ: = wins == n
	var res: = "¡Campeón!" if champ else ("Finalista" if wins == n - 1 else "Eliminado en " + round_name(T, wins))
	if champ:
		data.titles += 1
		var tb: Dictionary = data.facts.titles_by_tier
		tb[def.t] = int(tb.get(def.t, 0)) + 1
	if wins >= n - 1:
		data.facts.finals = int(data.facts.finals) + 1
	var others: = []
	for p in data.pool:
		if data.tour.field.has(p.n):
			others.append({"p": p, "s": p.r + randn() * 0.12})
	others.sort_custom( func(a, b): return a.s > b.s)
	var order: = [1, 0.7, 0.4, 0.4, 0.15, 0.15, 0.15, 0.15, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05, 0.05] if n == 4 else [1, 0.7, 0.4, 0.4, 0.15, 0.15, 0.15]
	var rank0: = my_rank()
	var k: = 0
	for o in others:
		var f = order[k + 1] if champ and k + 1 < order.size() else (order[k] if k < order.size() else 0.05)
		if champ:
			f = order[k + 1] if k + 1 < order.size() else 0.05
		else:
			f = order[k] if k < order.size() else 0.05
		o.p.pts += int(round(T.pts * f))
		k += 1
	data.hist.append({"n": def.n, "t": def.t, "res": res, "pts": pts})
	var champ_name: String = data.name if champ else (String(others[0].p.n) if others.size() > 0 else "")
	data.facts.champs.append({"season": int(data.season), "n": def.n, "t": def.t, "champ": champ_name, "res": res, "pts": pts})
	data.week = week_of(int(data.tour.idx)) + 1
	data.tIdx += 1
	data.tour = null
	var r1: = my_rank()
	data.facts.best_rank = mini(int(data.facts.best_rank), r1)
	save()
	return def.n + ": " + res + " · +" + str(pts) + " pts" + (" · ranking #" + str(rank0) + " -> #" + str(r1) if r1 != rank0 else " · ranking #" + str(r1))

func on_career_end(win: bool) -> Dictionary:
	var def: Dictionary = CAL[data.tour.idx]
	var T: Dictionary = TIERS[def.t]
	var gain: int
	var msg: = ""
	var ok: = false
	_record_match(win)
	if win:
		data.won += 1
		gain = 2
		data.free += gain
		data.tour.round += 1
		if data.tour.round >= T.rounds:
			msg = finish_tournament(T.rounds)
			msg += " · +" + str(gain) + " puntos de mejora"
			ok = true
		else:
			msg = "¡Victoria! Pasas a " + round_name(T, data.tour.round) + " (" + def.n + "). +" + str(gain) + " puntos de mejora."
			ok = true
			save()
	else:
		data.lost += 1
		gain = 1
		data.free += gain
		msg = finish_tournament(data.tour.round)
		msg += " · +" + str(gain) + " punto de mejora"
	save()
	return {"msg": msg, "ok": ok}

func end_season() -> void :
	data.season += 1
	data.week = week_of(0)
	data.energy = 100.0
	data.tIdx = 0
	data.tour = null
	data.pts = int(round(data.pts * 0.5))
	for p in data.pool:
		p.pts = int(round(p.pts * 0.5 + 300.0 * p.r))
	data.hist = []
	save()

static func stars(r: float) -> String:
	var n: int = clamp(int(round((r - 0.5) * 10.0)), 1, 5)
	return "*".repeat(n) + "-".repeat(5 - n)


# --- v2: semanas, energía, forma y hechos de carrera ---

func migrate_v2() -> void :
	# Una carrera v1 conserva todo; lo nuevo empieza con valores neutros, sin histórico inventado.
	if int(data.get("v", 1)) >= 2 and data.has("facts"):
		return
	data["v"] = 2
	var ti: int = clampi(int(data.get("tIdx", 0)), 0, WEEKS.size() - 1)
	if not data.has("week"):
		data["week"] = WEEKS[ti] if int(data.get("tIdx", 0)) < WEEKS.size() else 52
	if not data.has("energy"):
		data["energy"] = 100.0
	if not data.has("form"):
		data["form"] = FORM_START
	if not data.has("facts"):
		data["facts"] = {
			"champs": [], "finals": 0, "best_rank": my_rank(), "streak": 0, "best_streak": 0, 
			"titles_by_tier": {}, "skipped": 0, "since_season": int(data.get("season", 1)), 
		}

func week_of(idx: int) -> int:
	return WEEKS[idx] if idx >= 0 and idx < WEEKS.size() else 52

func tourn_week() -> int:
	return week_of(int(data.tIdx))

func tourn_cost(idx: int) -> int:
	return int(ENERGY_COST[CAL[idx].t])

func energy() -> float:
	return float(data.energy)

func form() -> float:
	return float(data.form)

# true si esta semana es la del siguiente torneo (o estás dentro de uno)
func at_tournament() -> bool:
	if int(data.tIdx) >= CAL.size():
		return false
	return data.tour != null or int(data.week) >= tourn_week()

func can_enter() -> bool:
	return int(data.tIdx) < CAL.size() and data.tour == null and int(data.week) >= tourn_week() and energy() >= tourn_cost(int(data.tIdx))

func can_train() -> bool:
	return energy() >= TRAIN_COST and data.tour == null

func _next_week() -> void :
	data.week = int(data.week) + 1

# Descansar una semana: energía al 100 %, la forma baja un poco. No toca nivel ni stats.
# Si era la semana del torneo, no te inscribes y se anota.
func rest_week() -> String:
	data.energy = 100.0
	data.form = maxf(0.0, form() - 6.0)
	var msg: = "Descansas una semana: energía al 100 %. La forma baja un poco."
	msg += _skip_if_due()
	_next_week()
	save()
	return msg

# Entrenar una semana (tras el minijuego): gasta energía, sube forma.
func train_week(good: bool) -> void :
	data.energy = maxf(0.0, energy() - TRAIN_COST)
	data.form = minf(100.0, form() + (10.0 if good else 5.0))
	_skip_if_due()
	_next_week()
	save()

func _skip_if_due() -> String:
	if int(data.tIdx) < CAL.size() and data.tour == null and int(data.week) >= tourn_week():
		var def: Dictionary = CAL[data.tIdx]
		data.facts.skipped = int(data.facts.skipped) + 1
		data.hist.append({"n": def.n, "t": def.t, "res": "No inscrito", "pts": 0})
		data.tIdx += 1
		return " No te inscribes en " + def.n + "."
	return ""

func pay_tournament() -> void :
	data.energy = maxf(0.0, energy() - tourn_cost(int(data.tIdx)))
	save()

func _record_match(win: bool) -> void :
	var f: Dictionary = data.facts
	if win:
		f.streak = int(f.streak) + 1
		f.best_streak = maxi(int(f.best_streak), int(f.streak))
		data.form = minf(100.0, form() + 5.0)
	else:
		f.streak = 0
		data.form = maxf(0.0, form() - 4.0)

# Estado de un torneo del calendario para la ficha: texto y si se puede jugar ahora.
func tourn_status(i: int) -> Dictionary:
	if i < int(data.tIdx):
		var h = data.hist[i] if i < data.hist.size() else null
		return {"txt": (String(h.res) + (" · +" + str(int(h.pts)) + " pts" if int(h.pts) > 0 else "")) if h != null else "Jugado", "play": false, "past": true}
	if i == int(data.tIdx):
		if data.tour != null:
			return {"txt": "En juego", "play": true, "past": false}
		if int(data.week) >= week_of(i):
			if energy() >= tourn_cost(i):
				return {"txt": "Esta semana: puedes inscribirte", "play": true, "past": false}
			return {"txt": "Esta semana, pero te falta energía (necesitas " + str(tourn_cost(i)) + "%)", "play": false, "past": false}
		var fw: int = week_of(i) - int(data.week)
		return {"txt": "Falta 1 semana" if fw == 1 else "Faltan " + str(fw) + " semanas", "play": false, "past": false}
	return {"txt": "Pendiente", "play": false, "past": false}

# Campeones y resultados propios de un torneo en temporadas anteriores (solo partidas reales).
func tourn_history(tname: String) -> Array:
	var out: = []
	for e in data.facts.champs:
		if e.n == tname:
			out.append(e)
	out.reverse()
	return out
