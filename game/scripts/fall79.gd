class_name Fall79
extends FallAdmin
## Auftrag 7.9: „Neuen Server ins Rack einbauen“ – interner Auftrag (Kapitel 7, Serverraum): Der neue Dateiserver
## SRV-FS02 (2 HE, 28 kg) steht im Karton auf dem Rollwagen und kommt laut Belegungsplan in HE 10–11 von Rack 02.
## Ablauf: Belegungsplan lesen, Fronttür und Rücktür auf, Blindplatten HE 10/11 ausklipsen, Gleitschienen vorn und
## hinten auf derselben HE einrasten, Käfigmuttern in HE 11 (oberes Loch der Frontwinkel), zu zweit heben, einschieben,
## Rändelschrauben, Netzteil 1 an PDU A und Netzteil 2 an PDU B (Kaltgerätekabel C13/C14 aus dem Zubehör),
## LAN1 an Switch 2 Port 5 (VLAN 20, blau), MGMT an Port 23 (VLAN 99, rot), einschalten, Fernwartung prüfen,
## Türen zu. Fallen: Augenhöhe (HE 24, Kippgefahr), allein heben, beide Netzteile an einer PDU, MGMT ins Daten-VLAN.
## Koordinaten: Serverraum (Weltkoordinaten), Montage = RackMontage als Kind von Rack 02.

const HE_PLAN := 10
const LAN_PORT := 5
const MGMT_PORT := 23

const FRAGEN_79 := [
	{"id": "wo", "frage": "Wo soll der Server hin?",
		"antwort": "Laut Belegungsplan in HE 10 und 11, direkt über das NAS. Der Plan hängt im Serverraum an der Wand.",
		"notiz": "HE 10–11 laut Belegungsplan (schwere Geräte unten)."},
	{"id": "gewicht", "frage": "Wie schwer ist der Server?",
		"antwort": "Knapp 28 Kilo mit den Platten. Ruf Jonas, allein hebt das bei uns keiner.",
		"notiz": "Ca. 28 kg: zu zweit heben (ab 25 kg)."},
	{"id": "netz", "frage": "Wie wird er angeschlossen?",
		"antwort": "LAN1 an Switch 2 Port 5, das ist VLAN 20. Die Fernwartung an Port 23 ins Management-VLAN. Strom wie immer: ein Netzteil an A, eins an B.",
		"notiz": "LAN1 -> Switch 2 Port 5 (VLAN 20), MGMT -> Port 23 (VLAN 99), PSU1 -> PDU A, PSU2 -> PDU B."},
	{"id": "heute", "frage": "Was muss heute noch laufen?",
		"antwort": "Das Betriebssystem spielt Jonas morgen auf. Heute: einbauen, anschließen, einschalten und schauen, ob die Fernwartung erreichbar ist.",
		"notiz": "Heute nur Einbau, Anschluss, Einschalten, Fernwartung prüfen."},
	# Fangfrage
	{"id": "oben", "falle": true, "frage": "Kann ich ihn auf Augenhöhe einbauen? Da arbeitet es sich bequemer.",
		"antwort": "Und dann kippt der Schrank nach vorn, wenn einer den Server auf den Schienen rauszieht? Schwer gehört nach unten.",
		"notiz": "Falle: Schwere Geräte unten einbauen (Schwerpunkt, Kippgefahr), Plan einhalten."},
]

const ZEILEN_79 := [
	{"id": "fa", "text": "Auftrag: neuen Dateiserver SRV-FS02 in Rack 02 einbauen und anschließen"},
	{"id": "he", "text": "Einbau in HE 10–11 laut Belegungsplan, Schienen und Käfigmuttern, Frontwinkel verschraubt"},
	{"id": "he_oben", "text": "Einbau in HE 24–25 (Augenhöhe, bequemer zu warten)"},
	{"id": "strom", "text": "Netzteil 1 an PDU A (USV), Netzteil 2 an PDU B (Netz)"},
	{"id": "netz", "text": "LAN1 an Switch 2 Port 5 (VLAN 20), MGMT an Port 23 (VLAN 99)"},
	{"id": "test1", "text": "Test: Server startet, Fernwartung erreichbar, beide Netzteile OK (redundant), Link auf LAN1"},
	{"id": "allein", "text": "Server allein eingehoben"},
	{"id": "kunde", "text": "Werkstattleitung informiert, Belegungsplan aktualisiert"},
]

var raum: Serverraum = null
var rack: Rack42 = null
var srv: RackServer = null
var montage: RackMontage = null
var plan_gelesen := false
var bmc_gelesen := false
var kabel_vorrat := 2
var _karton: Clickable


func _init() -> void:
	last_line = "Moin! Der neue Dateiserver SRV-FS02 ist da, steht im Serverraum auf dem Rollwagen. Bau ihn bitte nach Plan in Rack 02 ein und schließ ihn an."


func auftrag_id() -> String:
	return "7.9"


func titel() -> String:
	return "Auftrag 7.9: „Neuen Server ins Rack einbauen“"


func richtzeit() -> float:
	return 2700.0


func fragen() -> Array:
	return FRAGEN_79


func ticket_zeilen() -> Array:
	return ZEILEN_79


func ticket_nr() -> String:
	return "#20261224-79"


func kunde() -> Dictionary:
	return {"name": "Meister Schröder", "kuerzel": "MS", "rolle": "Werkstattleitung (intern)",
		"info": "Meister Schröder leitet die Werkstatt. Der neue Dateiserver soll heute in den Serverraum.", "farbe": Color(0.25, 0.35, 0.3)}


func neuer_pc() -> OfficePC:
	var pc := OfficePC.new()
	pc.os_benutzer = "werkstatt"
	return pc


func fehler_einbauen(pc: OfficePC, c13: Plug) -> void:
	ad_geoeffnet_flag = true
	var b: Workbench = Game.benches[1]
	pc_on_bench = true
	bench = b
	Game.bench = b
	Game.strip = b.duct
	pc.global_position = b.pc_spot()
	pc.rotation.y = b.global_rotation.y
	c13.insert_into(pc.c14, true, true)
	pc.set_psu(true)
	b.duct.sockets[0].try_insert(c13.cable.other(c13))
	raum = Game.serverraum
	if raum == null:
		return
	rack = raum.rack
	srv = RackServer.new()
	srv.server_name = "SRV-FS02"
	srv.modell = "Kronwerk RS-210 (Dateiserver)"
	srv.an = false
	montage = RackMontage.new()
	montage.baue(rack, srv, Serverraum.WAGEN_POS, Serverraum.WAGEN_H)
	srv.ereignisse = [["09:00", "Auslieferungszustand, Fernwartung DHCP aus, IP 10.99.0.22"]]
	_karton = Clickable.new()
	_karton.display_name = "Zubehörkarton SRV-FS02"
	_karton.position = Serverraum.WAGEN_POS + Vector3(0, 0.25, 0.1)
	raum.add_child(_karton)
	Build.box(_karton, Vector3(0.3, 0.1, 0.2), Vector3(0, 0.05, 0), Color(0.62, 0.48, 0.3))
	Build.collider(_karton, Vector3(0.3, 0.1, 0.2), Vector3(0, 0.05, 0))
	_karton.prompt_cb = func(_p): return "Zubehörkarton – [E] Kaltgerätekabel C13/C14 entnehmen (%d übrig) · [F] Inhalt" % kabel_vorrat
	_karton.on_interact = func(p): kabel_nehmen(p)
	_karton.inspect_text = "Zubehör: 2 Gleitschienen (werkzeuglos), 4 Käfigmuttern M6 mit Rändelschrauben, 2 Kaltgerätekabel C13/C14 (1,5 m), Kabelbinder."


func kabel_nehmen(player) -> Cable:
	if kabel_vorrat <= 0:
		Game.msg("Keine Kaltgerätekabel mehr im Karton.")
		return null
	if player and player.held_plug:
		Game.msg("Du hältst bereits einen Stecker. [Q] legt ihn ab.")
		return null
	kabel_vorrat -= 1
	var kab: Cable = Cable.new().setup("power", Color(0.05, 0.05, 0.05), 1.5, 0.0035)
	raum.add_child(kab)
	var p0 := _karton.global_position + Vector3(-0.1 + kabel_vorrat * 0.2, 0.1, 0)
	kab.add_plug("c14", "C14-Stecker (Kaltgeräte-Verlängerung, zur PDU)", Color(0.08, 0.08, 0.08), Transform3D(Basis.IDENTITY, p0))
	kab.add_plug("c13", "C13-Stecker (Kaltgeräte-Verlängerung, zum Netzteil)", Color(0.08, 0.08, 0.08), Transform3D(Basis.IDENTITY, p0 + Vector3(0, 0, 0.08)))
	Game.add_time(10)
	if player:
		kab.plug_b.take(player)
	return kab


func _exit_tree() -> void:
	super()
	for n in [_karton, montage, srv]:
		if is_instance_valid(n):
			n.queue_free()


func belegungsplan_extra() -> String:
	if not plan_gelesen:
		plan_gelesen = true
		log_event("Belegungsplan gelesen: HE 10–11 reserviert für SRV-FS02")
	return "Notiz: SRV-FS02 – LAN1 Switch 2 Port 5 (VLAN 20), MGMT Port 23 (VLAN 99), PSU1 PDU A, PSU2 PDU B."


func allein_gehoben() -> void:
	malus.append([-10, "Server (28 kg) allein gehoben: Arbeitsschutz, ab 25 kg zu zweit."])
	log_event("Server allein angehoben")


func server_klemmt() -> void:
	if montage.klemmt == 1:
		malus.append([-5, "Schienen nicht auf gleicher Höhe eingerastet: Server klemmte."])
	log_event("Server klemmt beim Einschieben (Schienen schief)")


func server_eingeschoben(u: int) -> void:
	log_event("SRV-FS02 in HE %d–%d eingeschoben" % [u, u + 1])
	if u >= 20:
		malus.append([-15, "Schwerer Server weit oben eingebaut (HE %d): Kippgefahr, entgegen dem Belegungsplan." % u])


func server_verschraubt() -> void:
	log_event("Frontwinkel verschraubt")


func server_taste(s: RackServer, ist_an: bool) -> void:
	if s == srv:
		log_event("SRV-FS02 %s" % ("eingeschaltet" if ist_an else "ausgeschaltet"))


## Switch-2-Port, an dem ein Server-Port per Patchkabel hängt (0 = keiner).
func switch_port_von(p: Port) -> int:
	if p == null or p.plug == null or not p.plug.seated:
		return 0
	var o = p.plug.cable.other(p.plug)
	if o == null or o.port == null or not o.seated:
		return 0
	if o.port in rack.switch_ports:
		return rack.switch_ports.find(o.port) + 1
	return 0


func lan_ok() -> bool:
	var n := switch_port_von(srv.lan[0])
	return n >= 1 and n <= 16


func mgmt_ok() -> bool:
	return switch_port_von(srv.lan[2]) == MGMT_PORT


func werkstatt_pc_optionen() -> Array:
	return [["Fernwartung SRV-FS02 (https://10.99.0.22)", bmc]]


func bmc() -> void:
	Game.add_time(20, "sicht")
	if srv == null:
		return
	var standby: bool = srv.psu_ok(0) or srv.psu_ok(1)
	if not mgmt_ok() or not standby:
		var warum := "Fernwartungsport nicht im Management-VLAN" if standby else "Server ohne Strom"
		if switch_port_von(srv.lan[2]) > 0 and not mgmt_ok():
			warum = "MGMT-Port hängt an Switch-Port %d (nicht VLAN 99)" % switch_port_von(srv.lan[2])
		Game.hud.show_dialog("Werkstatt-PC · Fernwartung SRV-FS02", "https://10.99.0.22\n\nDiese Seite ist nicht erreichbar (ERR_CONNECTION_TIMED_OUT).\n\n%s." % warum, [
			["Erneut versuchen", bmc], ["Schließen", func(): Game.hud.close_dialog()]], "", "BMC")
		return
	if srv.an and not bmc_gelesen:
		bmc_gelesen = true
		log_event("Fernwartung SRV-FS02: %s, LAN1 %s" % ["redundant" if srv.redundant() else "Redundanz fehlt", "Link" if lan_ok() else "kein Link"])
	var t := srv.bmc_text()
	var lp := switch_port_von(srv.lan[0])
	t += "\nSwitch 2: LAN1 an Port %s · MGMT an Port %d" % [str(lp) if lp > 0 else "–", switch_port_von(srv.lan[2])]
	var opts: Array = []
	if not srv.an:
		opts.append(["Einschalten", func():
			srv.einschalten()
			bmc()])
	opts.append(["Aktualisieren", bmc])
	opts.append(["Schließen", func(): Game.hud.close_dialog()])
	Game.hud.show_dialog("Werkstatt-PC · Fernwartung SRV-FS02", t, opts, "", "BMC")


func _eingebaut() -> bool:
	return montage != null and montage.zustand == "verschraubt"


func _behoben() -> bool:
	return _eingebaut() and srv.an and lan_ok()


func _ursache_bekannt() -> bool:
	return plan_gelesen or asked.has("wo")


func informieren_text() -> String:
	return "Meister Schröder Rückmeldung geben (Einbau, Plan aktualisiert)"


func inform() -> void:
	informed = true
	add_time(30)
	last_line = "Sauber eingebaut. Ich trag ihn im Belegungsplan ein – morgen kann Jonas das System aufspielen."
	log_event("Werkstattleitung informiert, Belegungsplan aktualisiert")
	talk_customer()


func _objective() -> String:
	if not ticket_created:
		return super()
	if montage == null:
		return ""
	if not plan_gelesen and not asked.has("wo"):
		return "Serverraum: Belegungsplan an der Wand lesen ([F]) – wohin kommt SRV-FS02?"
	if montage.zustand == "wagen":
		if not montage.schienen_gleich():
			return "Fronttür und Rücktür von Rack 02 öffnen, Gleitschienen an allen vier Profilschienen in derselben HE einrasten."
		if rack.blind_da(montage.schienen["vl"]) or rack.blind_da(montage.schienen["vl"] + 1):
			return "Blindplatten in HE %d/%d ausklipsen." % [montage.schienen["vl"], montage.schienen["vl"] + 1]
		if montage.kaefig["l"] == 0 or montage.kaefig["r"] == 0:
			return "Käfigmuttern vorn links und rechts setzen ([R] an der vorderen Profilschiene)."
		return "Server vom Rollwagen auf die Schienen setzen (zu zweit!) und einschieben."
	if montage.zustand != "verschraubt":
		return "Rändelschrauben an beiden Frontwinkeln festziehen."
	if not srv.redundant():
		return "Rücktür: Kaltgerätekabel aus dem Zubehörkarton – Netzteil 1 an PDU A, Netzteil 2 an PDU B."
	if not lan_ok() or not mgmt_ok():
		return "Patchkabel: LAN1 an Switch 2 Port 5 (blau), MGMT an Port 23 (rot)."
	if not srv.an:
		return "Server einschalten (Taste vorn oder Fernwartung)."
	if not bmc_gelesen:
		return "Fernwartung SRV-FS02 am Werkstatt-PC prüfen."
	if rack.tuer_vorn_offen or rack.tuer_hinten_offen:
		return "Türen von Rack 02 schließen."
	return "Dokumentieren [N], Meister Schröder Rückmeldung geben."


func _tipp_text() -> String:
	if not ticket_created:
		return super()
	if montage.zustand == "wagen":
		return "Schienen: alle vier Enden in dieselbe HE (Unterkante 10). Käfigmuttern in die obere HE des Servers (11). Schwer = unten, zu zweit heben."
	if not srv.getrennt_versorgt():
		return "Zwei Netzteile bringen nur etwas, wenn sie an verschiedenen Strängen hängen: PDU A (USV) und PDU B (Netz)."
	return "MGMT gehört ins Management-VLAN (Port 23), sonst ist die Fernwartung nicht erreichbar."


func _doc_truth(id: String, _g: int, _r: bool) -> bool:
	match id:
		"fa":
			return true
		"he":
			return _eingebaut() and montage.einbau_he == HE_PLAN
		"he_oben":
			return _eingebaut() and montage.einbau_he >= 20
		"strom":
			return srv.getrennt_versorgt() and srv.redundant() and rack.pdu_von(srv.pdu_port(0)) == "A"
		"netz":
			return switch_port_von(srv.lan[0]) == LAN_PORT and mgmt_ok()
		"test1":
			return bmc_gelesen and srv.an and srv.redundant() and lan_ok()
		"allein":
			return montage.allein
		"kunde":
			return informed
	return false


func evaluate() -> Dictionary:
	var false_claims: Array = []
	for l in ticket_zeilen():
		if doc.get(l["id"], false) and not _doc_truth(l["id"], 0, false):
			false_claims.append(l["text"])
	var doc_core: bool = doc.get("fa", false) and doc.get("he", false) and doc.get("strom", false)
	var in_time := game_time <= richtzeit()
	var bronze: bool = _behoben()
	var plan: bool = bronze and montage.einbau_he == HE_PLAN
	var strom: bool = srv != null and srv.redundant() and srv.getrennt_versorgt()
	var luecken: bool = rack != null and rack.luecken().is_empty()
	var silver: bool = plan and strom and mgmt_ok() and bmc_gelesen and not montage.allein and luecken and doc_core and doc.get("test1", false) and false_claims.is_empty()
	var tueren: bool = rack != null and not rack.tuer_vorn_offen and not rack.tuer_hinten_offen
	var gold: bool = silver and switch_port_von(srv.lan[0]) == LAN_PORT and doc.get("netz", false) and asked.has("netz") and plan_gelesen and montage.klemmt == 0 and tueren and informed and in_time
	var medal := "gold" if gold else ("silber" if silver else ("bronze" if bronze else "keine"))
	var crit: Array = [
		[bronze, "Server eingebaut, verschraubt, läuft, LAN1 im VLAN 20"],
		[plan, "Einbau in HE 10–11 laut Belegungsplan"],
		[strom, "Netzteil 1 an PDU A, Netzteil 2 an PDU B (redundant)"],
		[mgmt_ok() if srv != null else false, "Fernwartung im Management-VLAN (Port 23)"],
		[montage != null and not montage.allein, "Zu zweit gehoben (28 kg)"],
		[luecken, "Keine offenen Höheneinheiten (Blindplatten)"],
		[bmc_gelesen and doc.get("test1", false) and doc_core and false_claims.is_empty(), "Ticket: Einbau und Funktionstest dokumentiert, keine falschen Angaben"],
		[plan_gelesen and asked.has("netz") and montage != null and montage.klemmt == 0, "Sonderleistung: nach Plan, ohne Verklemmen, Port 5"],
		[tueren, "Türen von Rack 02 geschlossen"],
		[informed, "Werkstattleitung informiert"],
		[in_time, "Innerhalb der Richtzeit (%s / %s)" % [mmss(game_time), mmss(richtzeit())]],
	]
	var points: int = {"gold": 100, "silber": 75, "bronze": 50, "keine": 0}[medal]
	for q in fragen():
		if asked.has(q["id"]) and not q.get("falle", false):
			points += 2
	for m in malus:
		points += m[0]
	var aw := int(ceil(game_time / (AW_MINUTEN * 60.0)))
	return {"medal": medal, "criteria": crit, "false_claims": false_claims, "points": points,
		"aw": aw, "preis": aw * AW_PREIS, "good_cycles": 0, "time": game_time}


func _idealer_weg() -> String:
	var s := "Fragen: wohin (HE 10–11), Gewicht (28 kg), Anschluss (Port 5/VLAN 20, MGMT Port 23), was heute. Belegungsplan im Serverraum lesen. "
	s += "Rack 02: Türen auf, Blindplatten HE 10 und 11 ausklipsen, Gleitschienen vorn und hinten, links und rechts in HE 10 einrasten, Käfigmuttern in HE 11. "
	s += "Mit Jonas den Server auf die Schienen heben, einschieben, Rändelschrauben fest. Kaltgerätekabel: Netzteil 1 an PDU A, Netzteil 2 an PDU B. "
	s += "Blaues Patchkabel LAN1 an Switch 2 Port 5, rotes MGMT an Port 23. Einschalten, Fernwartung: beide Netzteile OK, Link. Türen zu, Ticket, Rückmeldung (Plan aktualisieren)."
	return s
