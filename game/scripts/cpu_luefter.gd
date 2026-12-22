class_name CpuLuefter
extends Clickable
## 120-mm-Lüfter (4-Pin-PWM) vorn am CPU-Tower-Kühler des GamingPC (Auftrag 1.6: Lager defekt).
## Zustände: "ok", "defekt" (Lager ausgeschlagen, ~150 U/min, schleift), "ab" (abgeclipst),
## "neu_lose" (neuer Lüfter aufgeclipst, Kabel offen), "cpu_fan" bzw. "cha_fan" (Kabel am Header).
## Das UEFI überwacht beim POST nur den Header CPU_FAN: unter 200 U/min (Werkseinstellung
## „CPU Fan Speed Low Limit“) meldet es „CPU Fan Error!“ (Quelle: ASUS-FAQ 1006064).
## Lokal: Rahmen in der XY-Ebene, Luft strömt nach +Z in die Lamellen; Mittelpunkt im Ursprung.

const GRENZE := 200   ## U/min, Low Limit am CPU_FAN

var zustand := "ok"
var pc = null                   ## GamingPC
var _teile: Node3D
var _rotor: Node3D
var _wackel_t := 0.0


## Baut Rahmen, Rotor und Leuchtstreifen; rgb/staub sammeln die Meshes für den PC.
func baue(pc_, rgb: Array, staub: Array) -> CpuLuefter:
	pc = pc_
	display_name = "CPU-Lüfter"
	_teile = Node3D.new()
	add_child(_teile)
	Build.box(_teile, Vector3(0.12, 0.12, 0.025), Vector3.ZERO, Color(0.09, 0.09, 0.1))
	_rotor = Node3D.new()
	_rotor.position = Vector3(0, 0, -0.013)
	_teile.add_child(_rotor)
	Build.cylinder(_rotor, 0.0165, 0.003, Vector3.ZERO, Color(0.25, 0.25, 0.27), true)
	for i in 7:
		var piv := Node3D.new()
		piv.rotation.z = i * TAU / 7
		_rotor.add_child(piv)
		var blade := Build.box(piv, Vector3(0.023, 0.04, 0.001), Vector3(0, 0.033, 0), Color(0.16, 0.16, 0.18))
		blade.rotation.y = 0.45
	rgb.append(Build.box(_teile, Vector3(0.122, 0.006, 0.026), Vector3(0, 0.063, 0), Color(0.2, 0.2, 0.22)))
	staub.append(Build.box(_teile, Vector3(0.11, 0.11, 0.002), Vector3(0, 0, -0.015), pc.STAUB))
	Build.collider(self, Vector3(0.12, 0.12, 0.03))
	prompt_cb = func(_p): return _prompt()
	on_interact = func(_p): _taste_e()
	on_alt = func(_p): _taste_r()
	inspect_cb = func(): return _ansicht()
	return self


## Fehler einbauen bzw. Zustand setzen (ohne Zeit/Meldung).
func set_zustand(z: String) -> void:
	zustand = z
	_teile.visible = z != "ab"


func am_cpu_fan() -> bool:
	return zustand in ["ok", "defekt", "cpu_fan"]


## Der Lüfter bewegt Luft durch den Kühler (egal an welchem Header).
func kuehlt() -> bool:
	return zustand in ["ok", "cpu_fan", "cha_fan"]


## Drehzahl, die das UEFI am Header CPU_FAN misst.
func drehzahl_cpu_fan(temp: float) -> int:
	match zustand:
		"ok", "cpu_fan":
			return 900 + roundi(clampf((temp - 35.0) / 50.0, 0.0, 1.0) * 1500.0)
		"defekt":
			return 150
	return 0


## POST-Prüfung: Drehzahl am CPU_FAN unter dem Low Limit.
func fan_error() -> bool:
	return drehzahl_cpu_fan(40.0) < GRENZE


## Rotor drehen: defektes Lager ruckelt und schleift (Rotor taumelt).
func drehen(real_delta: float, an: bool, temp: float) -> void:
	if not an or zustand in ["ab", "neu_lose"]:
		return
	if zustand == "defekt":
		# Ausgeschlagenes Lager: dreht langsam und ruckend, die Nabe taumelt sichtbar (Kippen + Versatz)
		_wackel_t += real_delta
		var spin := _rotor.rotation.z + real_delta * (6.0 if fmod(_wackel_t, 0.7) < 0.45 else 0.8)
		_rotor.rotation = Vector3(sin(_wackel_t * 23.0) * 0.07, cos(_wackel_t * 19.0) * 0.07, spin)
		_rotor.position = Vector3(sin(_wackel_t * 31.0) * 0.002, cos(_wackel_t * 27.0) * 0.002, -0.013)
		return
	_rotor.position = Vector3(0, 0, -0.013)
	_rotor.rotation.x = 0.0
	_rotor.rotation.y = 0.0
	var u: float = drehzahl_cpu_fan(temp) if zustand != "cha_fan" else 1000.0
	_rotor.rotate_object_local(Vector3.BACK, real_delta * u / 40.0)


func _prompt() -> String:
	match zustand:
		"ab":
			return "Lüfterhalterung (leer) – [E] neuen 120-mm-Lüfter aufclipsen"
		"neu_lose":
			return "CPU-Lüfter (neu, Kabel offen) – [E] Kabel an CPU_FAN · [R] Kabel an CHA_FAN1"
		"cha_fan":
			return "CPU-Lüfter (an CHA_FAN1) – [E] Kabel auf CPU_FAN umstecken"
	return "CPU-Lüfter – [R] Kabel abziehen, Lüfter abclipsen"


func _ansicht() -> String:
	var s := "120-mm-Lüfter, 4-Pin-PWM, mit Drahtklammern am Kühler. Pfeile am Rahmen: Luft strömt in die Lamellen.\n"
	s += "CPU_FAN: Drehzahl folgt der CPU-Temperatur und wird beim Start überwacht. CHA_FAN: für Gehäuselüfter.\n"
	match zustand:
		"defekt":
			s += "Zustand: Lager ausgeschlagen – der Rotor hat Spiel, taumelt und schleift am Rahmen."
			if pc.state != OfficePC.S.OFF:
				s += " Das Rattern kommt eindeutig von hier."
		"ab":
			s = "Leere Lüfterhalterung am Kühler. Ohne Lüfter kühlt der Tower-Kühler nur passiv."
		"neu_lose":
			s += "Zustand: neu, aufgeclipst. Das Kabel hängt noch lose."
		"cha_fan":
			s += "Zustand: neu, Kabel steckt an CHA_FAN1 – das UEFI sieht am CPU_FAN keine Drehzahl."
		_:
			s += "Zustand: läuft ruhig, Kabel an CPU_FAN."
	return s


func _taste_e() -> void:
	match zustand:
		"ab":
			if not _gehaeuse_offen("luefter"):
				return
			if not Game.fall.werkzeug.has("Gehäuselüfter 120 mm"):
				Game.msg("Dafür brauchst du einen neuen 120-mm-Lüfter – Schublade „Lüfter & Kühlung“.")
				return
			set_zustand("neu_lose")
			Game.add_time(90, "schrauben")
			Game.fall.log_event("Neuen 120-mm-PWM-Lüfter aufgeclipst (Luftrichtung zum Kühler)")
			Game.msg("Neuer Lüfter mit den Drahtklammern am Kühler befestigt, Pfeil zeigt in die Lamellen. Jetzt das Kabel anstecken.")
		"neu_lose", "cha_fan":
			_anstecken("cpu_fan")
		_:
			Game.msg("Der Lüfter sitzt fest, das Kabel steckt an CPU_FAN.")


func _taste_r() -> void:
	match zustand:
		"ok", "defekt", "cpu_fan":
			if not _gehaeuse_offen("luefter"):
				return
			var war_defekt := zustand == "defekt"
			set_zustand("ab")
			Game.add_time(60, "schrauben")
			Game.fall.log_event("CPU-Lüfter abgeclipst, Kabel von CPU_FAN abgezogen%s" % (" (Lager defekt)" if war_defekt else ""))
			Game.msg("Kabel von CPU_FAN abgezogen, Drahtklammern gelöst, Lüfter abgenommen.%s" % (
				" Das Lager hat deutlich Spiel – der Rotor wackelt." if war_defekt else ""))
		"neu_lose":
			_anstecken("cha_fan")


func _anstecken(header: String) -> void:
	if not _gehaeuse_offen("luefter"):
		return
	set_zustand(header)
	Game.add_time(20)
	var name_ := "CPU_FAN" if header == "cpu_fan" else "CHA_FAN1"
	Game.fall.log_event("Lüfterkabel an %s gesteckt" % name_)
	Game.msg("Lüfterkabel an %s gesteckt.%s" % [name_, " Achtung: CHA_FAN ist für Gehäuselüfter." if header == "cha_fan" else ""])


func _gehaeuse_offen(teil: String) -> bool:
	if not pc.side_open:
		Game.msg("Erst das Glas-Seitenteil abnehmen.")
		return false
	pc.eingriff.emit(teil)
	return true
