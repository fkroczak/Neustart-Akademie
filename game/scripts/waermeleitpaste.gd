class_name Waermeleitpaste
extends RefCounted
## Simulation der Wärmeleitpaste zwischen Heatspreader und Kühlerboden (Minispiel, Auftrag 1.5).
## Raster N × N über 56 × 56 mm, 1 mm je Zelle, Mitte = Mitte des Heatspreaders (AM5, 40 × 40 mm
## mit vier Aussparungen zu den Kondensatoren). x nach rechts, y nach unten (Draufsicht wie im Overlay).
## h = Pastenhöhe über dem Deckel in mm, d = angetrocknete alte Paste (0 … 1), g = Spalt zum Kühlerboden.
## Unter Druck fließt Paste, die höher als der Spalt steht, zu den Nachbarn mit niedrigerem Überdruck;
## Luft, die ringsum von Paste mit Kontakt eingeschlossen ist, kann nicht entweichen.
## Restschichtdicke nach dem Anziehen 0,03 mm; Wärmeleitfähigkeit Luft 0,026 W/(m·K), Paste 4–12 W/(m·K).

const N := 56
const C := 1.0               ## mm je Zelle
const HALF := 28.0
const CA := C * C
const PLATE := 22.0          ## halbe Kantenlänge des Kühlerbodens in mm
const BLT := 0.03            ## Restschicht in mm, wenn alle Schrauben fest sind
const DICHTE := 2.6          ## g/cm³ = mg/mm³
const SPATEL_BREITE := 8.0   ## Klingenbreite des Spatels in mm
const STUFEN := 8            ## halbe Umdrehungen je Federschraube bis fest
const SCHRAUBEN := [Vector2(-25, -25), Vector2(25, -25), Vector2(25, 25), Vector2(-25, 25)]
const DIES := [
	{"name": "Rechenkern 1", "x": -9.0, "y": -6.5, "w": 10.0, "h": 8.0, "wt": 1.0},
	{"name": "Rechenkern 2", "x": -9.0, "y": 6.5, "w": 10.0, "h": 8.0, "wt": 1.0},
	{"name": "I/O-Chip", "x": 6.5, "y": 0.0, "w": 11.0, "h": 14.0, "wt": 0.6},
]
const NOTCHES := [Vector2(-10, -1), Vector2(10, -1), Vector2(-10, 1), Vector2(10, 1)]   ## x-Mitte, Seite (oben/unten)
const MUSTER := {"punkt": "Punkt", "fuenf": "Fünf Punkte", "linie": "Linie", "x": "X", "kreuz": "Kreuz +", "ring": "Ring", "flaeche": "Verstrichen"}
## Kurzinfo je Muster für die Seite „Muster testen“
const MUSTER_INFO := {
	"punkt": "Ein erbsengroßer Punkt in der Mitte. Der Anpressdruck schiebt die Paste gleichmäßig nach außen, die Luft entweicht zum Rand. Einfach und fast immer gut – bei großen Deckeln bleiben die Ecken eher frei.",
	"fuenf": "Ein Punkt in der Mitte und vier kleine darum. Deckt große Deckel bis in die Ecken ab. Sind die Punkte zu klein, bleiben zwischen ihnen Lücken.",
	"linie": "Eine Linie längs über den Deckel. Passt zu länglichen Chips. Quer zur Linie muss die Paste weit fließen, die Ränder bleiben bei wenig Menge frei.",
	"x": "Ein X von Ecke zu Ecke. Verteilt sich bis in die Ecken, die Luft kann zwischen den Armen nach außen entweichen. Bei AM5 mit mehreren Chips eine sehr gute Wahl.",
	"kreuz": "Ein Plus aus zwei Linien. Ähnlich wie das X, die Ecken bleiben aber leichter frei.",
	"ring": "Ein Kreis aus Paste. Beim Andrücken schließt der Ring die Luft in der Mitte ein – sie kann nicht entweichen und isoliert genau über den Chips. Nicht machen.",
	"flaeche": "Vorher dünn mit dem Spatel verstrichen. Deckt sicher alles ab, braucht aber Übung: Riefen und zu dicke Stellen schließen beim Aufsetzen feine Luftblasen ein.",
}

static var IHS := PackedByteArray()
static var NOTCH := PackedByteArray()
static var PLT := PackedByteArray()
static var DIE := PackedByteArray()
static var W := PackedFloat32Array()
static var IHS_N := 0

var h := PackedFloat32Array()
var d := PackedFloat32Array()
var d0 := PackedFloat32Array()
var g := PackedFloat32Array()
var enc := PackedByteArray()
var z := [50.0, 50.0, 50.0, 50.0]
var z_ziel := [50.0, 50.0, 50.0, 50.0]
var z0 := 3.0
var n := [0, 0, 0, 0]
var film := false
var boden_sauber := true   ## Kühlerboden von alter Paste befreit
var aufgesetzt := false
var max_schief := 0
var aktiv := false
var _sweep := 0


static func mm(i: int) -> float:
	return (i + 0.5) * C - HALF


static func _masken() -> void:
	if IHS.size() == N * N:
		return
	for a in [IHS, NOTCH, PLT, DIE]:
		a.resize(N * N)
	W.resize(N * N)
	for y in N:
		for x in N:
			var i := y * N + x
			var X := mm(x)
			var Y := mm(y)
			var in_ihs := absf(X) <= 20.0 and absf(Y) <= 20.0
			var in_notch := false
			for nt in NOTCHES:
				if absf(X - nt.x) < 4.0 and Y * nt.y > 16.0 and absf(Y) <= 20.0:
					in_notch = true
			if in_notch:
				in_ihs = false
			IHS[i] = 1 if in_ihs else 0
			NOTCH[i] = 1 if in_notch else 0
			PLT[i] = 1 if absf(X) <= PLATE and absf(Y) <= PLATE else 0
			var w := 0.15 if in_ihs else 0.0
			DIE[i] = 0
			for k in DIES.size():
				var dd: Dictionary = DIES[k]
				if in_ihs and absf(X - dd.x) <= dd.w / 2 and absf(Y - dd.y) <= dd.h / 2:
					w = dd.wt
					DIE[i] = k + 1
			W[i] = w
	IHS_N = 0
	for v in IHS:
		IHS_N += v


func _init() -> void:
	_masken()
	for a in [h, d, d0, g]:
		a.resize(N * N)
		a.fill(0.0)
	g.fill(50.0)
	enc.resize(N * N)


## Alte, angetrocknete Paste: Flecken auf dem ganzen Deckel, dick in der Mitte, auch in den Aussparungen.
func alte_paste(seed_wert: int = 11) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_wert
	var blobs: Array = []
	for k in 45:
		blobs.append([rng.randf_range(-19, 19), rng.randf_range(-19, 19), rng.randf_range(2, 8), rng.randf_range(0.4, 1.0)])
	for y in N:
		for x in N:
			var i := y * N + x
			if not IHS[i] and not NOTCH[i]:
				continue
			var X := mm(x)
			var Y := mm(y)
			var v := 0.0
			for b in blobs:
				var q: float = ((X - b[0]) ** 2 + (Y - b[1]) ** 2) / (b[2] * b[2])
				if q < 1.0:
					v = maxf(v, b[3] * (1.0 - q * q))
			var r := Vector2(X, Y).length()
			if r < 14.0:
				v = maxf(v, 0.6 - 0.25 * r / 14.0)
			if NOTCH[i]:
				v *= 0.7
			d[i] = clampf(v, 0.0, 1.0)
			d0[i] = d[i]


## Rückstände alter Paste auf dem Deckel (0 … 1).
func rueckstand() -> float:
	var r := 0.0
	for i in N * N:
		if IHS[i]:
			r += d[i]
	return r / IHS_N


## Paste in mm³ insgesamt.
func volumen() -> float:
	var v := 0.0
	for x in h:
		v += x
	return v * CA


func gramm() -> float:
	return volumen() * DICHTE / 1000.0


## Ruft f(i, gewicht) für alle Zellen im Kreis (Mittelpunkt in mm) auf.
func _zellen(X: float, Y: float, r: float, f: Callable) -> void:
	var cx := int(floor((X + HALF) / C))
	var cy := int(floor((Y + HALF) / C))
	var R := int(ceil(r / C))
	for y in range(cy - R, cy + R + 1):
		for x in range(cx - R, cx + R + 1):
			if x < 1 or y < 1 or x >= N - 1 or y >= N - 1:
				continue
			var q := Vector2(mm(x) - X, mm(y) - Y).length() / r
			if q <= 1.0:
				f.call(y * N + x, 1.0 - q * q)


## Wischen mit dem Tuch über die Strecke dist (mm). Trocken bleibt angetrocknete Paste zu 35 % liegen.
## Rückgabe true, wenn das trockene Tuch an seine Grenze kommt.
func wischen(X: float, Y: float, dist: float, nass: bool) -> bool:
	var grenze := [false]
	_zellen(X, Y, 3.5, func(i: int, w: float):
		if nass:
			d[i] = maxf(0.0, d[i] - 0.09 * w * dist)
		else:
			var boden := d0[i] * 0.35
			if d[i] > boden:
				d[i] = maxf(boden, d[i] - 0.03 * w * dist)
			elif d[i] > 0.05:
				grenze[0] = true
		h[i] = maxf(0.0, h[i] - (0.05 if nass else 0.02) * w * dist))
	return grenze[0]


## Paste (vol in mm³) als Gauß-Hügel an Stelle X, Y (mm) ablegen.
func deponieren(X: float, Y: float, vol: float, sigma: float = 0.8) -> void:
	var r := int(ceil(2.2 * sigma / C))
	var cx := int(floor((X + HALF) / C))
	var cy := int(floor((Y + HALF) / C))
	var ws: Array = []
	var summe := 0.0
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var x := cx + dx
			var y := cy + dy
			if x < 0 or y < 0 or x >= N or y >= N:
				continue
			var w := exp(-((mm(x) - X) ** 2 + (mm(y) - Y) ** 2) / (2.0 * sigma * sigma))
			ws.append([y * N + x, w])
			summe += w
	for e in ws:
		h[e[0]] += vol * e[1] / summe / CA


## Ungepresste Paste sackt nur ab, wo sie steiler als etwa 35° steht.
func absacken(runden: int) -> void:
	var lim := 0.7 * C
	for k in runden:
		for y in range(1, N - 1):
			for x in range(1, N - 1):
				var i := y * N + x
				if h[i] < lim:
					continue
				for j in [i + 1, i - 1, i + N, i - N]:
					var dd := h[i] - h[j] - lim
					if dd > 0.0:
						h[i] -= dd * 0.2
						h[j] += dd * 0.2


## Spatel: Klinge (breite mm quer zur Zugrichtung) schiebt Paste über der Schichtdicke vor sich her
## und lässt dahinter eine Schicht der Dicke dicke (mm) liegen. Rückgabe: Paste an der Klinge (mm³).
func spachteln(a: Vector2, b: Vector2, ladung: float, dicke: float = 0.06, breite: float = 6.0) -> float:
	var L := a.distance_to(b)
	if L < 1e-4:
		return ladung
	var richtung := (b - a) / L
	var quer := Vector2(-richtung.y, richtung.x)
	var schritte := maxi(1, int(ceil(L / (C * 0.5))))
	var last := ladung
	for k in range(1, schritte + 1):
		var p := a.lerp(b, float(k) / schritte)
		var zellen: Array = []
		_zellen(p.x, p.y, breite / 2.0 + C, func(i: int, _w: float):
			var r := Vector2(mm(i % N), mm(i / N)) - p
			if absf(r.dot(quer)) <= breite / 2.0 and absf(r.dot(richtung)) <= C * 0.75:
				zellen.append(i))
		for i in zellen:
			if h[i] > dicke:
				last += (h[i] - dicke) * CA
				h[i] = dicke
		for i in zellen:
			if last <= 0.0:
				break
			if h[i] < dicke:
				var t := minf(dicke - h[i], last / CA)
				h[i] += t
				last -= t * CA
	return last


## Was noch an der Klinge hängt, bleibt beim Absetzen als Wulst an der Stelle p liegen.
func spatel_absetzen(p: Vector2, ladung: float) -> void:
	if ladung > 0.0:
		deponieren(p.x, p.y, ladung, 1.2)


func muster_auftragen(art: String, gramm_wert: float) -> void:
	var v := gramm_wert / DICHTE * 1000.0
	match art:
		"punkt":
			for k in 24:
				deponieren(0, 0, v / 24.0)
				absacken(3)
		"fuenf":
			for p in [[0, 0, 0.4], [-10, -10, 0.15], [10, -10, 0.15], [10, 10, 0.15], [-10, 10, 0.15]]:
				for k in 10:
					deponieren(p[0], p[1], v * p[2] / 10.0)
					absacken(2)
		"linie":
			_linie([Vector2(0, -14), Vector2(0, 14)], v)
		"x":
			_linie([Vector2(-14, -14), Vector2(14, 14), null, Vector2(14, -14), Vector2(-14, 14)], v)
		"kreuz":
			_linie([Vector2(0, -14), Vector2(0, 14), null, Vector2(-14, 0), Vector2(14, 0)], v)
		"ring":
			var pts: Array = []
			for k in 49:
				var t := k / 48.0 * TAU
				pts.append(Vector2(11 * cos(t), 11 * sin(t)))
			_linie(pts, v)
		"flaeche":
			var zellen: Array = []
			for i in N * N:
				if IHS[i] and absf(mm(i % N)) < 18.5 and absf(mm(i / N)) < 18.5:
					zellen.append(i)
			for i in zellen:
				var X := mm(i % N)
				var Y := mm(i / N)
				h[i] += v / (zellen.size() * CA) * (1.0 + 0.35 * sin(X * 1.3) * sin(Y * 0.7 + X * 0.2))


func _linie(pts: Array, v: float) -> void:
	var segs: Array = []
	var L := 0.0
	for k in range(1, pts.size()):
		if pts[k] != null and pts[k - 1] != null:
			var l: float = (pts[k] as Vector2).distance_to(pts[k - 1])
			segs.append([pts[k - 1], pts[k], l])
			L += l
	var pro := v / (L / 0.25)
	for s in segs:
		var t := 0.0
		while t <= s[2]:
			var p: Vector2 = (s[0] as Vector2).lerp(s[1], t / s[2])
			deponieren(p.x, p.y, pro, 0.7)
			t += 0.25
	absacken(20)


func _spalt() -> void:
	for y in N:
		for x in N:
			var i := y * N + x
			if not PLT[i]:
				g[i] = 50.0
				continue
			var u := (mm(x) + PLATE) / (2 * PLATE)
			var v := (mm(y) + PLATE) / (2 * PLATE)
			var zz: float = z[0] * (1 - u) * (1 - v) + z[1] * u * (1 - v) + z[2] * u * v + z[3] * (1 - u) * v
			g[i] = zz if IHS[i] else zz + 4.0


func kontakt(i: int) -> bool:
	return h[i] >= g[i] - 0.002


## Luft, die ringsum von Paste mit Kontakt umschlossen ist (nicht vom Rand des Deckels erreichbar).
func _einschluss() -> void:
	var seen := PackedByteArray()
	seen.resize(N * N)
	var q := PackedInt32Array()
	q.resize(N * N)
	var qt := 0
	for i in N * N:
		if not IHS[i] and not kontakt(i):
			seen[i] = 1
			q[qt] = i
			qt += 1
	var qh := 0
	while qh < qt:
		var i := q[qh]
		qh += 1
		var x := i % N
		for j in [i + 1 if x < N - 1 else -1, i - 1 if x > 0 else -1, i + N if i + N < N * N else -1, i - N]:
			if j < 0 or seen[j] or kontakt(j):
				continue
			seen[j] = 1
			q[qt] = j
			qt += 1
	for i in N * N:
		enc[i] = 1 if IHS[i] and not seen[i] and not kontakt(i) else 0


## Eine Gauß-Seidel-Runde: Paste über dem Spalt fließt zu Nachbarn mit kleinerem Überdruck.
func _pressen() -> float:
	var richtung := _sweep & 3
	_sweep += 1
	var max_ex := 0.0
	var xs := -1 if richtung & 1 else 1
	var ys := -1 if richtung & 2 else 1
	var nb := [0, 0, 0, 0]
	var dd := [0.0, 0.0, 0.0, 0.0]
	for yy in range(1, N - 1):
		var y := yy if ys > 0 else N - 1 - yy
		for xx in range(1, N - 1):
			var x := xx if xs > 0 else N - 1 - xx
			var i := y * N + x
			var pi := h[i] - g[i]
			if pi <= 1e-6:
				continue
			max_ex = maxf(max_ex, pi)
			nb[0] = i + 1
			nb[1] = i - 1
			nb[2] = i + N
			nb[3] = i - N
			var D := 0.0
			for k in 4:
				var j: int = nb[k]
				var pj := h[j] - g[j]
				var v := pi - pj
				if v > 0.0 and pj < 0.0 and enc[j]:
					v *= 0.008
				dd[k] = maxf(v, 0.0)
				D += dd[k]
			if D <= 0.0:
				continue
			var move := minf(pi, D * 0.5)
			for k in 4:
				if dd[k] > 0.0:
					var t := minf(move * dd[k] / D, dd[k] * 0.5)
					h[i] -= t
					h[nb[k]] += t
	if _sweep % 3 == 0:
		_einschluss()
	return max_ex


## Kühler gerade aufsetzen: liegt mit seinem Gewicht auf den höchsten Stellen der Paste.
func aufsetzen() -> void:
	var m := 0.0
	for i in N * N:
		if PLT[i]:
			m = maxf(m, h[i])
	m = maxf(0.3, m * 0.85)
	z0 = m
	z = [m, m, m, m]
	z_ziel = [m, m, m, m]
	n = [0, 0, 0, 0]
	aufgesetzt = true
	max_schief = 0
	_spalt()
	_einschluss()


func abnehmen() -> void:
	aufgesetzt = false
	z = [50.0, 50.0, 50.0, 50.0]
	z_ziel = z.duplicate()
	_spalt()


## Schraube k (0 … 3, oben links im Uhrzeigersinn) um delta halbe Umdrehungen drehen.
func schraube(k: int, delta: int) -> void:
	n[k] = clampi(n[k] + delta, 0, STUFEN)
	z_ziel[k] = z0 - (z0 - BLT) * n[k] / float(STUFEN)
	max_schief = maxi(max_schief, n.max() - n.min())


func alle_fest() -> bool:
	return aufgesetzt and n.all(func(v): return v == STUFEN)


## Kühler ein Stück Richtung Ziel bewegen und die Paste fließen lassen. true, solange noch etwas fließt.
func schritt(runden: int) -> bool:
	var bewegt := false
	for k in 4:
		var dz: float = z_ziel[k] - z[k]
		if absf(dz) > 1e-5:
			z[k] += signf(dz) * minf(absf(dz), maxf(0.02, absf(dz) * 0.2))
			bewegt = true
	_spalt()
	var ex := 0.0
	for k in runden:
		ex = _pressen()
	aktiv = bewegt or ex > 2e-4
	return aktiv


## Über Kreuz anziehen (1, 3, 2, 4 in halben Umdrehungen) und warten, bis die Paste steht.
func ueber_kreuz_anziehen() -> void:
	if not aufgesetzt:
		aufsetzen()
	for r in STUFEN:
		for k in [0, 2, 1, 3]:
			if n[k] < STUFEN:
				schraube(k, 1)
			for t in 40:
				if not schritt(6):
					break
	for t in 200:
		if not schritt(6):
			break


## Schneller Vergleich: alle vier Schrauben gleichzeitig in halben Umdrehungen (für „Muster testen“).
func vergleich_anziehen() -> void:
	aufsetzen()
	for r in STUFEN:
		for k in 4:
			schraube(k, 1)
		for t in 60:
			if not schritt(8):
				break
	for t in 200:
		if not schritt(8):
			break


## Ein Muster auf sauberem Deckel testen: Menge in g, Ergebnis wie auswerten() plus "sim".
static func muster_testen(art: String, gramm_wert: float) -> Dictionary:
	var s := Waermeleitpaste.new()
	s.muster_auftragen(art, gramm_wert)
	s.vergleich_anziehen()
	var r := s.auswerten()
	r["sim"] = s
	r["art"] = art
	return r


## Bewertung: Chips zählen am meisten (quadratisch, halb bedeckt = Hitzenest), dazu Deckelfläche,
## eingeschlossene Luft, Überstand in den Aussparungen, Verkanten, Schutzfolie.
func auswerten() -> Dictionary:
	_einschluss()
	var cov := 0.0
	var luft := 0
	var luft_chip := 0
	var trocken := 0
	var neben := 0.0
	var aussparung := 0.0
	var res := 0.0
	var chips: Array = []
	for k in DIES.size():
		chips.append([0.0, 0])
	for i in N * N:
		if IHS[i]:
			var c := kontakt(i)
			if c:
				cov += 1.0 - d[i]
			elif enc[i]:
				luft += 1
				if DIE[i]:
					luft_chip += 1
			else:
				trocken += 1
			res += d[i]
			if DIE[i]:
				chips[DIE[i] - 1][1] += 1
				if c:
					chips[DIE[i] - 1][0] += 1.0 - d[i]
		else:
			neben += h[i]
			if NOTCH[i]:
				aussparung += h[i]
	var r := {
		"deckel": cov / IHS_N, "luft": luft * CA, "luft_chip": luft_chip * CA, "trocken": trocken * CA,
		"neben": neben * CA, "aussparung": aussparung * CA, "rueckstand": res / IHS_N, "gramm": gramm(),
		"chips": chips.map(func(e): return e[0] / e[1]), "film": film, "schief": max_schief, "boden": boden_sauber}
	var wt := 0.0
	var dt := 0.0
	for k in DIES.size():
		wt += DIES[k].wt
		dt += DIES[k].wt * r.chips[k] ** 2
	var q: float = 100.0 * (0.65 * dt / wt + 0.35 * r.deckel)
	q -= r.luft * 0.05 + r.luft_chip * 0.3
	if film:
		q *= 0.12
	if max_schief >= 4:
		q -= 3.0
	if not boden_sauber:
		q -= 10.0
	if r.aussparung > 45.0:
		q -= minf(8.0, (r.aussparung - 45.0) * 0.2)
	r["qualitaet"] = clampf(q, 0.0, 100.0)
	return r


## Nachbesprechung in kurzen Sätzen.
static func notizen(r: Dictionary) -> Array:
	var t: Array = []
	if r.film:
		t.append("Die Schutzfolie war noch auf dem Kühlerboden. Sie isoliert, die CPU läuft unter Last in die Notabschaltung.")
	if not r.boden:
		t.append("Kühlerboden nicht gereinigt: Die alten Krusten am Kupfer verhindern den Kontakt.")
	if r.rueckstand > 0.03:
		t.append("Alte Paste nicht ganz entfernt (%d %%). Angetrocknete Reste verhindern den Kontakt." % roundi(r.rueckstand * 100))
	for k in DIES.size():
		if r.chips[k] < 0.95:
			t.append("%s nur zu %d %% bedeckt: Dort entstehen Hitzenester." % [DIES[k].name, roundi(r.chips[k] * 100)])
	if r.luft > 5.0:
		t.append("%d mm² Luft eingeschlossen. Geschlossene Formen wie ein Ring sperren Luft ein, Punkt, X oder Linie lassen sie entweichen." % roundi(r.luft))
	if r.aussparung > 45.0:
		t.append("Zu viel Paste: %d mm³ sind in die Aussparungen zu den Kondensatoren gequollen." % roundi(r.aussparung))
	if r.schief >= 4:
		t.append("Eine Schraube weit vor den anderen angezogen: Der Kühler verkantet. Über Kreuz in kleinen Schritten anziehen.")
	if t.is_empty() or (r.qualitaet >= 94.0 and not r.film):
		t.append("Saubere Arbeit: Chips vollständig bedeckt, kaum Überstand, keine Luft.")
	return t


## Medaille des Minispiels: Gold ab 94 %, Silber ab 86 %, Bronze ab 72 %.
static func stufe(q: float) -> String:
	if q >= 94.0:
		return "Gold"
	if q >= 86.0:
		return "Silber"
	if q >= 72.0:
		return "Bronze"
	return "Nacharbeit nötig"
