class_name BeepCodes
extends RefCounted
## BIOS-Signaltöne je BIOS-Familie. Muster = Liste von Tondauern in Sekunden.
## Quelle: Handbücher der jeweiligen BIOS-Familien (vereinfacht). Herstellernamen
## im Spiel sind fiktiv; die Schemata entsprechen realen Familien.
## UEFI (AMI-basiert): Tabelle laut ASUS-FAQ 1029959 (Buzzer-Fehlercodes).

const K := 0.18   ## kurz
const L := 0.7    ## lang

const TABLES := {
	"uefi_ami": {
		"name": "UEFI (AMI-basiert, moderne Boards)",
		"codes": {
			"post_ok": {"muster": [K], "text": "1× kurz – POST erfolgreich"},
			"no_ram": {"muster": [L, K, K], "text": "1× lang, 2× kurz – kein/defekter Arbeitsspeicher"},
			"no_vga": {"muster": [L, K, K, K], "text": "1× lang, 3× kurz – keine Grafikausgabe gefunden"},
			"hw_fail": {"muster": [L, K, K, K, K], "text": "1× lang, 4× kurz – Hardwarefehler (z. B. CPU-Lüfter, Übertemperatur)"},
		},
	},
	"ami_legacy": {
		"name": "AMI-BIOS (klassisch)",
		"codes": {
			"dram_refresh": {"muster": [K], "text": "1× – DRAM-Refresh-Fehler"},
			"parity": {"muster": [K, K], "text": "2× – Paritätsfehler"},
			"base_64k": {"muster": [K, K, K], "text": "3× – Fehler in den ersten 64 KB RAM"},
			"cpu": {"muster": [K, K, K, K, K], "text": "5× – Prozessorfehler"},
			"gate_a20": {"muster": [K, K, K, K, K, K], "text": "6× – Gate A20 / Tastaturcontroller"},
			"video_mem": {"muster": [K, K, K, K, K, K, K, K], "text": "8× – Grafikspeicher-Fehler"},
			"rom_checksum": {"muster": [K, K, K, K, K, K, K, K, K], "text": "9× – BIOS-ROM-Prüfsummenfehler"},
		},
	},
	"award": {
		"name": "Award/Phoenix-artig (Altgeräte)",
		"codes": {
			"post_ok": {"muster": [K], "text": "1× kurz – POST erfolgreich"},
			"memory": {"muster": [L, L, L], "text": "lang, wiederholt – Speicherproblem"},
			"video": {"muster": [L, K, K], "text": "1× lang, 2× kurz – Grafikfehler"},
			"video_kbd": {"muster": [L, K, K, K], "text": "1× lang, 3× kurz – Grafik-/Tastaturfehler"},
		},
	},
	"oem_business": {
		"name": "Business-OEM (Zahlenschema)",
		"codes": {
			"rom": {"muster": [K], "text": "1 – BIOS-ROM-Prüfsumme"},
			"no_ram": {"muster": [K, K], "text": "2 – kein RAM erkannt"},
			"chipset": {"muster": [K, K, K], "text": "3 – Chipsatz-/Uhrenfehler"},
			"ram_fail": {"muster": [K, K, K, K], "text": "4 – RAM-Fehler"},
			"cmos": {"muster": [K, K, K, K, K], "text": "5 – CMOS-Batterie"},
			"video": {"muster": [K, K, K, K, K, K], "text": "6 – Grafikfehler"},
			"cpu": {"muster": [K, K, K, K, K, K, K], "text": "7 – CPU-Fehler"},
		},
	},
}


static func get_code(vendor: String, code: String) -> Dictionary:
	return TABLES[vendor]["codes"][code]


static var _streams := {}


## Piezo-artiger Ton (Rechteck, leicht geglättet) als WAV-Stream.
static func tone(duration: float, freq := 1000.0) -> AudioStreamWAV:
	var key := "%s_%s" % [duration, freq]
	if _streams.has(key):
		return _streams[key]
	var rate := 22050
	var n := int(rate * duration)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var env := minf(1.0, minf(i, n - i) / 200.0)
		var s := signf(sin(TAU * freq * i / rate)) * 0.3 * env
		data.encode_s16(i * 2, int(s * 32767))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	_streams[key] = w
	return w
