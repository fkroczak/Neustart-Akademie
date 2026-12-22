class_name ProfilListe
extends RefCounted
## Benutzerprofile in der Registrierung von Fenster OS (4.31), wie der Schlüssel ProfileList unter Windows:
## je Konto ein Unterschlüssel mit der SID, darin ProfileImagePath (Profilordner), State und RefCount. Ist ein
## Profil beim Anmelden nicht ladbar, legt das System einen zweiten Schlüssel an und benennt den alten in „SID.bak“
## um; der Benutzer landet dann im temporären Profil C:\Users\TEMP (Ereignis User Profile Service 1511/1515).
## Reparatur wie in der Praxis: Schlüssel ohne .bak löschen, .bak umbenennen, RefCount und State auf 0.
## Keine Geometrie. Fall-Hook `registrierung_geaendert(art, schluessel, detail)`.

const PFAD := "HKEY_LOCAL_MACHINE\\SOFTWARE\\Fenster NT\\CurrentVersion\\ProfileList"
const SID_SYSTEM := "S-1-5-18"

## Schlüssel: [{name, werte: {ProfileImagePath, State, RefCount}}]
var schluessel: Array = []
var exportiert := false


## Normale Liste: Systemprofil und ein Benutzerprofil.
static func neu(benutzer: String, sid: String) -> ProfilListe:
	var p := ProfilListe.new()
	p.schluessel = [
		{"name": SID_SYSTEM, "werte": {"ProfileImagePath": "%systemroot%\\system32\\config\\systemprofile", "State": 0, "RefCount": 0}},
		{"name": sid, "werte": {"ProfileImagePath": "C:\\Users\\" + benutzer, "State": 0, "RefCount": 0}},
	]
	return p


## Beschädigte Liste: der echte Schlüssel heißt SID.bak, ein neuer SID-Schlüssel zeigt auf TEMP.
static func beschaedigt(benutzer: String, sid: String) -> ProfilListe:
	var p := ProfilListe.new()
	p.schluessel = [
		{"name": SID_SYSTEM, "werte": {"ProfileImagePath": "%systemroot%\\system32\\config\\systemprofile", "State": 0, "RefCount": 0}},
		{"name": sid, "werte": {"ProfileImagePath": "C:\\Users\\TEMP", "State": 0, "RefCount": 0}},
		{"name": sid + ".bak", "werte": {"ProfileImagePath": "C:\\Users\\" + benutzer, "State": 0x8000, "RefCount": 1}},
	]
	return p


func finde(name: String) -> Variant:
	for s in schluessel:
		if s["name"] == name:
			return s
	return null


## Profilordner, den das System beim Anmelden für die SID lädt: "" = keiner (neues Profil wird angelegt).
func profil_fuer(sid: String) -> String:
	var s = finde(sid)
	if s == null:
		return ""
	if int(s["werte"]["State"]) != 0 or int(s["werte"]["RefCount"]) != 0:
		return "C:\\Users\\TEMP"
	return s["werte"]["ProfileImagePath"]


func umbenennen(alt: String, neu_name: String) -> String:
	var s = finde(alt)
	if s == null:
		return ""
	neu_name = neu_name.strip_edges()
	if neu_name == "" or finde(neu_name) != null:
		return "Der Schlüssel kann nicht umbenannt werden. Es gibt bereits einen Schlüssel mit diesem Namen."
	s["name"] = neu_name
	Game.add_time(Peripherie.eingabe_zeit(20))
	_melden("Umbenannt", alt, neu_name)
	return ""


func loeschen(name: String) -> void:
	var s = finde(name)
	if s == null:
		return
	schluessel.erase(s)
	Game.add_time(Peripherie.eingabe_zeit(10))
	_melden("Gelöscht", name, s["werte"]["ProfileImagePath"])


func wert_setzen(name: String, wert: String, inhalt: Variant) -> void:
	var s = finde(name)
	if s == null:
		return
	s["werte"][wert] = inhalt
	Game.add_time(Peripherie.eingabe_zeit(15))
	_melden("Wert geändert", name, "%s = %s" % [wert, str(inhalt)])


func exportieren() -> void:
	exportiert = true
	Game.add_time(Peripherie.eingabe_zeit(30))
	_melden("Exportiert", "ProfileList", "C:\\Users\\Public\\ProfileList.reg")


## Anzeige eines Werts wie im Registrierungs-Editor (DWORD hexadezimal und dezimal).
static func wert_text(v: Variant) -> String:
	if v is int:
		return "0x%08x (%d)" % [v, v]
	return str(v)


func _melden(art: String, name: String, detail: String) -> void:
	if Game.fall:
		Game.fall.log_event("Registrierung: %s %s – %s" % [art, name, detail])
		if Game.fall.has_method("registrierung_geaendert"):
			Game.fall.registrierung_geaendert(art, name, detail)
