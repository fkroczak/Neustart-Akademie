class_name WinreKonsole
extends RefCounted
## Eingabeaufforderung der Wiederherstellungsumgebung (X:\Windows\System32) mit den Befehlen, die man für
## einen defekten Start braucht (Auftrag 3.6): diskpart (list disk/vol, select vol, assign letter, exit), bootrec
## (/fixmbr, /fixboot, /scanos, /rebuildbcd), bcdboot, dir, chkdsk, sfc, cls, help, exit. Verhalten wie auf einem
## UEFI-System mit GPT: bootrec /fixboot meldet „Zugriff verweigert“, /rebuildbcd findet keine Installation;
## die Startdateien entstehen mit bcdboot auf der eingebundenen EFI-Partition (FAT32).
## Quellen: Microsoft Learn, „BCDBoot Command-Line Options“, „Use Bootrec.exe“, „DiskPart“.
## Textoberfläche über Wiederherstellung.text(); keine Koordinaten.

const MAX_ZEILEN := 11

var pc
var zeilen: Array = []
var eingabe := ""
var diskpart := false
var vol := -1                ## in diskpart gewähltes Volume


func _init(pc_) -> void:
	pc = pc_
	zeilen = ["Fenster OS – Wiederherstellungskonsole", ""]


func prompt() -> String:
	return "DISKPART> " if diskpart else "X:\\Windows\\System32>"


func text() -> String:
	var z: Array = zeilen.slice(maxi(0, zeilen.size() - MAX_ZEILEN))
	return "Administrator: X:\\Windows\\system32\\cmd.exe\n" + "\n".join(z) + "\n" + prompt() + eingabe + "_"


func zeichen(c: String) -> void:
	if eingabe.length() < 60:
		eingabe += c


## Liefert true, wenn die Konsole beendet werden soll (exit).
func taste(code: int) -> bool:
	match code:
		KEY_BACKSPACE:
			eingabe = eingabe.left(maxi(0, eingabe.length() - 1))
		KEY_ENTER, KEY_KP_ENTER:
			var b := eingabe.strip_edges()
			zeilen.append(prompt() + eingabe)
			eingabe = ""
			Game.add_time(Peripherie.eingabe_zeit(maxf(2.0, b.length() * 0.4)))
			if b == "":
				return false
			if Game.fall and Game.fall.has_method("winre_befehl"):
				Game.fall.winre_befehl(b.to_lower())
			if diskpart:
				_diskpart(b.to_lower())
				return false
			return _befehl(b)
	return false


func _aus(t: String) -> void:
	for z in t.split("\n"):
		zeilen.append(z)


func _befehl(b: String) -> bool:
	var teile := b.to_lower().split(" ", false)
	var sp: Datentraeger = pc.speicher
	match teile[0]:
		"exit":
			return true
		"cls":
			zeilen.clear()
		"help":
			_aus("BCDBOOT  BOOTREC  CHKDSK  CLS  DIR  DISKPART  EXIT  SFC")
		"diskpart":
			diskpart = true
			vol = -1
			_aus("Fenster DiskPart, Version 11.4\nAuf Computer: MINWINPC")
		"bootrec":
			var p := teile[1] if teile.size() > 1 else ""
			match p:
				"/fixmbr":
					_aus("Der Vorgang wurde erfolgreich beendet.")
				"/fixboot":
					_aus("Zugriff verweigert")
				"/scanos", "/rebuildbcd":
					_aus("Alle Datenträger werden nach Fenster-Installationen durchsucht.\nGesamtzahl identifizierter Fenster-Installationen: 0\nDer Vorgang wurde erfolgreich beendet.")
				_:
					_aus("BOOTREC [/FIXMBR | /FIXBOOT | /SCANOS | /REBUILDBCD]")
		"bcdboot":
			_bcdboot(teile)
		"dir":
			var lw := teile[1] if teile.size() > 1 else "x:"
			if lw.begins_with("c:"):
				_aus(" Verzeichnis von C:\\\n  <DIR>  Programme\n  <DIR>  Benutzer\n  <DIR>  Fenster\n  <DIR>  Windows")
			elif sp.esp_buchstabe != "" and lw.begins_with(sp.esp_buchstabe.to_lower() + ":"):
				_aus(" Verzeichnis von %s:\\\n  <DIR>  EFI" % sp.esp_buchstabe)
			else:
				_aus("Das System kann das angegebene Laufwerk nicht finden.")
		"chkdsk":
			Game.add_time(120)
			_aus("Das Dateisystem wurde überprüft, es wurden keine Probleme festgestellt.")
		"sfc":
			Game.add_time(300)
			_aus("Der Fenster-Ressourcenschutz hat keine Integritätsverletzungen gefunden.")
		_:
			_aus("Der Befehl „%s“ ist entweder falsch geschrieben oder\nkonnte nicht gefunden werden." % teile[0])
	return false


## bcdboot C:\Windows /s S: /f UEFI – Startdateien auf die EFI-Partition schreiben.
func _bcdboot(teile: Array) -> void:
	var sp: Datentraeger = pc.speicher
	if teile.size() < 2 or not str(teile[1]).begins_with("c:\\windows"):
		_aus("Fehler beim Öffnen der BCD-Vorlage aus dem angegebenen Pfad.")
		return
	var i := teile.find("/s")
	if i < 0 or i + 1 >= teile.size():
		_aus("Fehler beim Kopieren der Startdateien.")
		return
	var ziel := str(teile[i + 1]).trim_suffix(":").to_upper()
	if sp.esp_buchstabe == "" or ziel != sp.esp_buchstabe:
		_aus("Fehler beim Kopieren der Startdateien.")
		return
	Game.add_time(10)
	sp.bcd_defekt = false
	if Game.fall:
		Game.fall.log_event("bcdboot: Startdateien auf %s: (EFI-Partition) neu erstellt" % ziel)
	_aus("Startdateien wurden erfolgreich erstellt.")


func _diskpart(b: String) -> void:
	var sp: Datentraeger = pc.speicher
	var t := b.replace("volume", "vol").replace("select", "sel").replace("letter =", "letter=").split(" ", false)
	if t.is_empty():
		return
	match t[0]:
		"exit":
			diskpart = false
			_aus("DiskPart wird beendet...")
		"list":
			if t.size() > 1 and t[1] == "disk":
				_aus("  Datenträger ###  Status  Größe    Frei   GPT\n  Datenträger 0    Online  931 GB   1024 KB  *" + ("\n  Datenträger 1    Online   32 GB      0 B" if pc.boot_stick else ""))
			elif t.size() > 1 and t[1] == "vol":
				sp.volumes_gelistet = true
				var s := "  Volume ###  Bst  Bezeichnung  DS     Typ        Größe\n"
				s += "  Volume 0     C   System       NTFS   Partition   930 GB\n"
				s += "  Volume 1         Wiederherst  NTFS   Partition   750 MB  Versteckt\n"
				s += "  Volume 2     %s                FAT32  Partition   100 MB  System" % (sp.esp_buchstabe if sp.esp_buchstabe != "" else " ")
				if pc.boot_stick:
					s += "\n  Volume 3     E   FENSTER_OS   FAT32  Wechselmed   32 GB"
				_aus(s)
			else:
				_aus("LIST DISK | LIST VOLUME")
		"sel":
			if t.size() > 2 and t[1] == "vol" and t[2].is_valid_int() and int(t[2]) <= (3 if pc.boot_stick else 2):
				vol = int(t[2])
				_aus("Volume %d ist jetzt das gewählte Volume." % vol)
			elif t.size() > 2 and t[1] == "disk":
				_aus("Datenträger %s ist jetzt der gewählte Datenträger." % t[2])
			else:
				_aus("Das angegebene Volume ist ungültig.")
		"assign":
			if vol < 0:
				_aus("Es ist kein Volume ausgewählt.")
			elif t.size() > 1 and t[1].begins_with("letter="):
				var bst := t[1].trim_prefix("letter=").to_upper().left(1)
				if vol == 2:
					sp.esp_buchstabe = bst
					if Game.fall:
						Game.fall.log_event("diskpart: EFI-Partition (Volume 2) als %s: eingebunden" % bst)
				_aus("DiskPart hat den Laufwerkbuchstaben oder Bereitstellungspunkt zugewiesen.")
			else:
				_aus("ASSIGN LETTER=<Buchstabe>")
		_:
			_aus("DiskPart kennt diesen Befehl nicht. HELP zeigt die Befehle.")
