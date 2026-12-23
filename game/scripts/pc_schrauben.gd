class_name PcSchrauben
extends Node3D
## Verschraubung des Gaming-PC: vier 6-32-Schrauben am Netzteil (Rückwand), zwei an der Slotblende der Grafikkarte,
## zwei seitlich an der 3,5"-Festplatte (Laufwerkskäfig) und zwei M3 an der 2,5"-SSD-Halterung.
## Bauteile lassen sich nur ausbauen, wenn ihre Schrauben gelöst sind; frisch eingesetzte Bauteile sitzen ohne
## Schrauben nur lose. Lockere Schrauben fallen durch Vibration (Lüfter im Betrieb, Tragen, Drehen) heraus.
## Hält ein Bauteil keine Schraube mehr und wird der PC bewegt, verrutscht es: Grafikkarte rutscht aus dem Slot,
## Platten reißen ihren SATA-Stromstecker ab, das Netzteil zieht den 24-Pin halb heraus.
## Lokal: Kind des GamingPC (nicht des Innenlebens), gleiche Achsen wie der PC: Front −Z, Rückseite +Z, Glasseite +X.

const BEWEGT_FAKTOR := 60.0   ## s Vibration je Sekunde Bewegung (Tragen, Drehen)

var pc = null   ## GamingPC
var schrauben: Dictionary = {}   ## Bauteil -> Array[Schraube]
var _letzte := Transform3D()
var _verrutscht: Dictionary = {}
var _esd: EsdLadung = null   ## Leiste der statischen Aufladung (HUD), wird einmal angelegt


func baue(pc_) -> PcSchrauben:
	pc = pc_
	var rz: float = pc.GD / 2 + 0.0035
	var hinten := Basis.IDENTITY
	for p in [Vector3(-0.092, 0.018, rz), Vector3(-0.092, 0.088, rz), Vector3(0.092, 0.018, rz), Vector3(0.092, 0.088, rz)]:
		_neu("netzteil", "6-32 UNC", Transform3D(hinten, p))
	for i in [1, 2]:
		_neu("gpu", "6-32 UNC", Transform3D(hinten, Vector3(0.008, 0.262 - i * pc.SLOT, pc.GD / 2 + 0.0025)))
	var seite := Basis(Vector3.UP, PI / 2)   # +Z zeigt nach +X (Glasseite)
	for z in [-0.165, -0.075]:
		_neu("hdd", "6-32 UNC", Transform3D(seite, Vector3(0.0718, 0.118, z)))
	var oben := Basis(Vector3.RIGHT, -PI / 2)   # +Z zeigt nach oben
	for x in [-0.012, 0.052]:
		_neu("ssd", "M3", Transform3D(oben, Vector3(x, 0.1118, 0.105)))
	_letzte = pc.global_transform
	return self


## Weitere Schraube anlegen (z. B. Mainboard und M.2 beim Boardtausch, siehe MainboardTausch).
func neu(bauteil: String, art: String, xf: Transform3D) -> void:
	_neu(bauteil, art, xf)


func _neu(bauteil: String, art: String, xf: Transform3D) -> void:
	var s := Schraube.new()
	s.transform = xf
	add_child(s)
	s.baue(bauteil, art, 0.0032 if art != "M3" else 0.0026)
	s.geaendert.connect(_geaendert)
	if not schrauben.has(bauteil):
		schrauben[bauteil] = []
	schrauben[bauteil].append(s)


func _geaendert(s: Schraube) -> void:
	if Game.fall:
		match s.zustand:
			"lose":
				Game.fall.log_event("Schraube gelöst (%s)" % s.bauteil)
			"locker":
				Game.fall.log_event("Schraube nur handfest angezogen (%s)" % s.bauteil)
			"fest":
				Game.fall.log_event("Schraube festgezogen (%s)%s" % [s.bauteil, ", überdreht" if s.ueberdreht else ""])
			"fehlt":
				Game.fall.log_event("Schraube fehlt (%s)" % s.bauteil)
	if s.ist_drin():
		_verrutscht.erase(s.bauteil)


## Alle Schrauben eines Bauteils herausgedreht (oder herausgefallen) – Ausbau möglich.
func alle_lose(bauteil: String) -> bool:
	for s in schrauben.get(bauteil, []):
		if s.ist_drin():
			return false
	return true


func alle_fest(bauteil: String) -> bool:
	for s in schrauben.get(bauteil, []):
		if s.zustand != "fest":
			return false
	return true


## Schrauben, die an einem Bauteil noch fehlen oder nur locker sitzen (Anzeigenamen der Bauteile).
func nicht_fest() -> Array:
	var l: Array = []
	for b in schrauben:
		if _bauteil_da(b) and not alle_fest(b):
			l.append(NAMEN[b])
	return l


const NAMEN := {"netzteil": "Netzteil", "gpu": "Slotblende Grafikkarte", "hdd": "Festplatte", "ssd": "SSD-Halterung",
	"mainboard": "Mainboard", "m2": "M.2-SSD"}


## Alle Schrauben eines Bauteils lösen (Tests, Fälle mit vorbereitetem Zustand).
func alle_loesen(bauteil: String) -> void:
	for s in schrauben.get(bauteil, []):
		if s.ist_drin():
			s.loesen()


## Alle Schrauben eines Bauteils mit Anteil w der Drehmomentskala anziehen (Tests).
func alle_anziehen(bauteil: String, w := 0.65) -> void:
	for s in schrauben.get(bauteil, []):
		if not s.ist_drin():
			s.anziehen(w)


## Bauteil neu eingesetzt: Schrauben stecken noch nicht.
func eingesetzt(bauteil: String) -> void:
	for s in schrauben.get(bauteil, []):
		s.zustand = "lose"
		s.ueberdreht = false
		s.zu_lang = false
		s._aktualisieren()


## Was beim Abrutschen des Schraubendrehers (Cam-out) getroffen wird: [Bauteil, Folge, Euro].
const ABRUTSCHEN := {
	"gpu": ["Mainboard", "Schraubendreher abgerutscht: Leiterbahnen neben dem PCIe-Slot zerkratzt", 189],
	"netzteil": ["Gehäuse", "Schraubendreher abgerutscht: Lack der Rückwand zerkratzt (nur optisch)", 0],
	"hdd": ["Festplatte", "Schraubendreher abgerutscht: Platinenrand der HDD angeritzt", 79],
}
## Zu lange Ersatzschraube: [Bauteil, Folge, Euro] (Netzteil: Kurzschluss beim nächsten Einschalten, siehe Netzteil).
const ZU_LANG := {
	"ssd": ["SSD", "zu lange M3-Schraube hat die Platine der SSD durchstoßen", 59],
	"hdd": ["Festplatte", "zu lange Schraube drückt innen gegen die Platine der HDD", 79],
}


## Panne einer Schraube (abgerutscht, zu lang) – Schaden in die Schadenskasse.
func panne(s: Schraube, was: String) -> void:
	if was == "abgerutscht" and s.bauteil == "mainboard" and pc.mainboard:
		pc.mainboard.abgerutscht(s)
		return
	if was == "zu_lang" and s.bauteil == "netzteil":
		pc.netzteil.kurzschluss = true
		if Game.fall:
			Game.fall.log_event("Zu lange Schraube ins Netzteil gedreht – stößt innen an")
		return
	var t: Dictionary = ABRUTSCHEN if was == "abgerutscht" else ZU_LANG
	if not t.has(s.bauteil):
		return
	var e: Array = t[s.bauteil]
	Schadenskasse.melden(e[0], e[1], e[2])
	if was == "zu_lang":
		Game.msg("Die Schraube ist zu lang und stößt innen an: %s." % e[1])


func _bauteil_da(b: String) -> bool:
	match b:
		"gpu":
			return pc.gpu_da
		"hdd":
			return pc.speicher.hdd_da
		"ssd":
			return pc.speicher.ssd
		"mainboard":
			return pc.mainboard == null or pc.mainboard.board != "draussen"
		"m2":
			return pc.mainboard != null and pc.mainboard.board != "draussen" and pc.mainboard.m2_da
	return true


func _process(delta: float) -> void:
	if not pc:
		return
	if not _esd and Game.hud:
		_esd = EsdLadung.holen()
	for b in schrauben:
		var da := _bauteil_da(b)
		for s in schrauben[b]:
			if s.visible != da:
				s.visible = da
				for c in s.find_children("*", "CollisionShape3D", true, false):
					c.disabled = not da
	var vib := 0.0
	if pc.state == OfficePC.S.RUNNING:
		vib += delta * Game.speed
	var g: Transform3D = pc.global_transform
	var bewegt: bool = g.origin.distance_to(_letzte.origin) > 0.002 or not g.basis.is_equal_approx(_letzte.basis)
	_letzte = g
	if bewegt:
		vib += delta * BEWEGT_FAKTOR
	if vib <= 0.0:
		return
	for b in schrauben:
		if not _bauteil_da(b):
			continue
		for s in schrauben[b]:
			if s.ruetteln(vib):
				Game.msg("Klappern im Gehäuse – eine lockere Schraube ist herausgefallen (%s)." % NAMEN[b])
		if bewegt and alle_lose(b) and not _verrutscht.has(b):
			_verrutscht[b] = true
			_verrutschen(b)


## Bauteil ohne Schrauben wird beim Bewegen des PCs aus seiner Lage gerissen.
func _verrutschen(b: String) -> void:
	var t := ""
	match b:
		"gpu":
			if pc.gpu_sitz and pc.gpu_sitz.sitzt:
				pc.gpu_sitz.set_sitzt(false)
				t = "Die Grafikkarte hat keine Slotschrauben – sie ist beim Bewegen aus dem PCIe-Slot gerutscht."
		"hdd":
			if pc.verkabelung.hdd_strom:
				pc.verkabelung.hdd_strom = false
				t = "Die unverschraubte Festplatte ist verrutscht und hat den SATA-Stromstecker abgezogen."
		"ssd":
			if pc.verkabelung.ssd_strom:
				pc.verkabelung.ssd_strom = false
				t = "Die unverschraubte SSD ist verrutscht – der SATA-Stromstecker hängt lose."
		"netzteil":
			if pc.netzteil.atx_am_board:
				pc.netzteil.atx_am_board = false
				pc.netzteil.atx_halb = true
				t = "Das Netzteil ist nicht verschraubt und im Gehäuse verrutscht – der 24-Pin wurde halb herausgezogen."
		"mainboard":
			if pc.mainboard:
				t = pc.mainboard.verrutschen()
		"m2":
			if pc.mainboard and pc.mainboard.m2_da and pc.speicher.nvme_da:
				pc.speicher.nvme_da = false
				t = "Die M.2-SSD ohne Halteschraube ist schräg hochgesprungen – sie hat keinen Kontakt mehr."
	if t != "":
		Game.msg(t)
		if Game.fall:
			Game.fall.log_event(t)
