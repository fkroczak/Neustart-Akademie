# Neustart-Akademie – Leitfaden für Agenten und Mitwirkende

3D-Lernspiel (Egoperspektive) zum Berufsalltag von Fachinformatiker:innen Systemintegration und IT-Systemelektroniker:innen. Gebaut wird in **Godot 4.4 (GDScript)**. Konzept: [`docs/KONZEPT.md`](docs/KONZEPT.md). Das Konzept ist die fachliche Quelle; widerspricht eine Aufgabe dem Konzept, nachfragen.

## Projektstruktur

```
docs/KONZEPT.md        Spielkonzept (Fälle, Bewertung, Progression)
game/                  Godot-Projekt (project.godot)
  scenes/main.tscn     einzige Szene, nur Wurzelknoten + main.gd
  scripts/             gesamte Logik, eine Klasse pro Datei
  tests/test_runner.gd automatische Durchläufe (headless)
```

| Datei | Verantwortung |
|---|---|
| `game.gd` | Autoload `Game`: globale Referenzen, Eingabebelegung, `msg()`, `add_time()`, Zeitraffer, Auflageflächen für Kabel |
| `main.gd` | baut Raum, Möbel, Geräte, Kabel per Code auf; ohne gewählten Auftrag nur Kulisse + Hauptmenü |
| `auftraege.gd`, `hauptmenue.gd` | Auftragskatalog und gespeicherter Fortschritt (`user://fortschritt.cfg`, Freischaltung ab Bronze im Vorgänger); Hauptmenü: Startseite (Spiel starten, Freies Spiel, Tagesaufträge, Einstellungen) und Auftragsbuch |
| `einstellungen.gd`, `tagesauftraege.gd` | Einstellungen (`user://einstellungen.cfg`: Maus, Lautstärke, Vollbild, Detailstufe); drei Tagesaufträge je Kalendertag aus `Fehlerkatalog.bekannte()` |
| `fehlerkatalog.gd` | alle Fehler als Datensätze (Bereich, Stufe, Ursache, Signal, Prüfweg, Status); `bekannte()` = Pool für Zufallskunden, `pruefen()` für Tests |
| `fall_tages.gd` | Tagesauftrag (erbt `Fall1`): Laufkunde mit Fehlern aus `Game.tagesauftrag`, Lohn in die Werkstattkasse |
| `freies_spiel.gd` | Freies Spiel: Schicht mit laufender Kundschaft (`Game.frei`); Kandidaten = jeder spielbare Auftrag ab Bronze plus Laufkunden (`Tagesauftraege.zufallskunde()`), nach der Übergabe „Nächster Kunde“; Lohn nach Richtzeit (Gold + Trinkgeld) in die Werkstattkasse, Statistik in `user://freies_spiel.cfg`. Neue Aufträge kommen automatisch dazu, sobald sie in `Auftraege.KATALOG` spielbar und in `main._neuer_fall()` eingetragen sind |
| `fall1.gd`, `tresen_ablage.gd` | Fall-Logik: Kunde, Ticket, Spielzeit, Startzyklen, Bewertung; Vorlage mit überschreibbaren Falldaten (`fragen()`, `ticket_zeilen()`, `kunde()`, `neuer_pc()`, `fehler_einbauen()`); Tipp `[T]` über `tipp()`; Stellplatz für den PC auf dem Tresen |
| `fall12.gd` … `fall19.gd`, `fall21.gd` … `fall26.gd`, `fall31.gd` … `fall38.gd` | Auftrag 1.2 „Kein Bild“, 1.3 „Kurz an, sofort aus“ (erben von `Fall1`; `Fall13` bringt Gehäuse, ESD und Sicherheitsprüfung), 1.4 „Piept und startet nicht“, 1.5 „Wird zu warm“ (Belastungstest), 1.6 „Rattert und schleift“, 1.8 „Festplatte wird nicht erkannt“, 1.9 „Uhrzeit falsch, BIOS-Meldung“, 2.1 „Wird immer langsamer, klickt“, 2.2 „Zufällige Abstürze“, 2.3 „Kein Internet“, 2.4 „Nach BIOS-Update startet nichts“, 2.5 „Neue Grafikkarte, kein Bild“, 2.6 „Neuen PC zusammenbauen“, 3.1 „Bluescreen nach SSD-Tausch“, 3.2 „Bluescreen beim Spielen“, 3.3 „Zufällige Bluescreens“, 3.4 „Bluescreen nach Treiber-Update“, 3.5 „Bluescreen unter Last“, 3.6 „Startet nur noch in die Reparatur“, 3.7 „Gerät unbekannt“, 3.8 „Vermutlich ein Virus“ (erben von `Fall13`), 1.7 „Geht manchmal einfach aus“ (erbt von `Fall15`); `main.gd` wählt den Fall in `_neuer_fall()` |
| `esd_armband.gd` | ESD-Armband auf jeder Werkbank (`EsdArmband.angelegt`); löst sich, wenn man sich entfernt |
| `pc.gd`, `gaming_pc.gd`, `monitor.gd` | Geräte mit Anschlüssen und Simulation; `drehen()` (90°) und `hinlegen()` (Seitenteil oben) über `_lage_xform()`; `liefert_bild(port)` entscheidet, ob ein Ausgang Bild liefert (Gaming-PC: nur die Grafikkarte). Gaming-PC: Glasseite, Innenleben mit EPS/ATX-Steckern, Debug-LEDs, RAM-Riegeln (`set_ram_lose()`: Dauerpiepen 1× lang 2× kurz, DRAM-LED) und Kühlung (`set_kuehlung()`, CPU-Temperatur, Belastungstest im Startmenü, Notabschaltung bei 100 °C), `[R]` dreht um 90° |
| `cpu_luefter.gd` | Lüfter am CPU-Kühler des Gaming-PC: Zustände (Lager defekt, abgenommen, neu, Header CPU_FAN/CHA_FAN), Drehzahl am CPU_FAN, POST-Warnung „CPU Fan Error!“ unter 200 U/min |
| `datentraeger.gd`, `clonezilla.gd` | Festplatten im Gaming-PC: SATA-Datenkabel (ok, defekt, ab, neu), Seite „Speicherkonfiguration“ im UEFI-Setup (`[F2]` im POST, `GamingPC.bios_taste()`), Laufwerksliste auf dem Desktop; `system_hdd` (2.1): alternde System-HDD mit SMART-Bericht (Fenster OS: Startmenü-Suche „smart“ bzw. `smartctl` in cmd), 2,5"-SSD an SATA2, Altplatte ausbauen. Boot-Stick in freier USB-Buchse (`Port` fragt `device.port_frei_prompt()`), Bootmenü `[F12]`, Werkzeugauswahl am Stick, Clonezilla device-device mit `-rescue` |
| `memtest.gd` | MemTest86+ vom Boot-Stick (2.2): Durchläufe je Bestückung, Fehler bei defektem Riegel; Gaming-PC: `ram_zustand` je Steckplatz (ok, defekt, neu, ab), Riegel aus-/einbauen, Bluescreen MEMORY_MANAGEMENT mit Neustart |
| `netzwerkkarte.gd`, `kabeltester.gd` | Netzwerk des Gaming-PC (2.3): Onboard-LAN (defekt: Code 10, kein Link, ipconfig ohne Adapter), PCIe-x1-Netzwerkkarte mit Treiber vom Stick (`GamingPC.nic_ports()`/`nic_fehler()`/`nic_name()` für `Netzwerk` und Fenster OS), Geräte-Manager mit Status und „Treiber aktualisieren“; Kabeltester (Master + Remote) auf jeder Werkbank |
| `bios_flashback.gd` | UEFI-Firmware des Gaming-PC (2.4): defekte Firmware = kein POST (Lüfter an, kein Bild, Debug-LED CPU), USB-BIOS-Flashback am weiß umrandeten Port (`usb2_2`) mit Taste (3 s halten), Datei VALTOR.ROM passend zum Board; Version auf der UEFI-Seite „Main“ und in msinfo32. Fälle können am Werkstatt-PC eigene Seiten anbieten (`werkstatt_pc_optionen()`) |
| `gpu_strom.gd` | 12V-2x6-Zusatzstrom der Grafikkarte (2.5): Stecker nicht eingerastet = Karte startet nicht, POST hängt mit 1× lang, 3× kurz und Debug-LED VGA, rote LED an der Karte; Nahansicht setzt `befund` |
| `montage.gd`, `kundenkarton.gd`, `os_setup.gd` | Barebone-Montage (2.6): `GamingPC.montage`, Montagepunkte für CPU-Sockel (AM5), M.2, PCIe-x16, F_PANEL (ohne: Power-Taste ohne Reaktion), Kabelbündel; `cpu_da`/`gpu_da` am Gaming-PC (ohne Karte liefern die Mainboard-Ausgänge Bild); Kundenkarton auf der Werkbank (Teile → `Fall1.werkzeug`); Fenster-OS-Setup als drittes Werkzeug am Boot-Stick (`Datentraeger.nvme_os`) |
| `gpu_tausch.gd`, `fall27.gd` | 2.7 „Bunte Streifen auf dem Bild“: `GamingPC.gpu_vram_defekt`, `bild_artefakte(port)` (nur Ausgänge der Karte), Monitor zeigt Farbstreifen über dem Bild (`Monitor.artefakte`, schon im POST); `GpuTausch` im Innenraum: Karte ausbauen (Monitorkabel ab, Schraubendreher), Gegenprobe über die Mainboard-Grafik, Austauschkarte aus dem Ersatzteilkarton einsetzen, danach 12V-2x6 einrasten. Fall-Hooks `gpu_ausgebaut()`, `gpu_eingesetzt()` |
| `cmos_batterie.gd` | CMOS-Batterie CR2032 im Gaming-PC (Multimeter-Messung, Tausch) und UEFI-Einstellungen (Uhr, Speicherprofil XMP oder manuell übertaktet `ram_oc` (3.3: Bluescreens mit wechselnden Stoppcodes, MemTest86+ mit Fehlern), CPU-Takt manuell `cpu_oc` (3.5: unter Last WHEA-Logger 18 und Bluescreen WHEA_UNCORRECTABLE_ERROR), `[F9]` Standardwerte, Onboard-LAN, SATA-Modus AHCI/RAID; passt er nicht zu `Datentraeger.os_sata_modus`: Bluescreen INACCESSIBLE_BOOT_DEVICE beim Start, `GamingPC.bsod_code`); ohne Standby-Strom und mit leerer Zelle gehen sie verloren, POST hält mit „CMOS Checksum Bad … Press F1“; UEFI-Seite „Main“ (`GamingPC.bios_seite`): Pfeile, Enter, `[F10]` speichern |
| `grafiktreiber.gd` | Grafiktreiber des Gaming-PC (3.2, `GamingPC.gpu_treiber`, sonst null): Version (Beta/WHQL/Basisanzeigeadapter) und Treiberspeicher; Beta unter Volllast = Treiber-Reset (Ereignis Display 4101, Signal `systemereignis`), dann Bluescreen VIDEO_TDR_FAILURE; Geräte-Manager: Eigenschaften, Treiber aktualisieren, „Gerät deinstallieren“ mit „Treiber entfernen“; ohne Entfernen holt Plug and Play die Beta beim Neustart zurück. Ereignisanzeige: BugCheck 1001 bei jedem Bluescreen, Fall-Hook `ereignisse_angezeigt()` |
| `wiederherstellung.gd`, `netztreiber.gd` | Wiederherstellungsumgebung des Gaming-PC (`GamingPC.winre`): startet nach zwei Fehlstarts (`fehlstarts`) als „Automatische Reparatur“; Menüs wie Windows RE (Problembehandlung, Erweiterte Optionen, Starthilfe, Updates deinstallieren, Systemwiederherstellung, UEFI, Starteinstellungen); Startauswahl 1–9 setzt `GamingPC.abgesichert` ("minimal", "netzwerk", "cmd"; Fenster OS schwarz mit „Abgesicherter Modus“, ohne Netzwerktreiber kein Adapter). Fall-Hook `winre_aktion()`. `winre_konsole.gd` (3.6): Eingabeaufforderung der Wiederherstellung (diskpart list/sel/assign, bootrec, bcdboot) über Computerreparaturoptionen am Setup-Stick; `Datentraeger.bcd_defekt` = Startfehler 0xc000000f, Fall-Hook `winre_befehl()`. Netzwerktreiber aus Fenster Update (3.4): Bluescreen DRIVER_IRQL_NOT_LESS_OR_EQUAL mit vl25x64.sys, Geräte-Manager „Vorheriger Treiber“ |
| `chipsatz.gd` | Chipsatztreiber des Gaming-PC (3.7, `GamingPC.chipsatz`, sonst null): ohne Treiber „SM-Bus-Controller“ und „PCI-Gerät“ unter „Andere Geräte“ (Code 28), Eigenschaften mit Hardware-IDs (fiktive VEN_1F2A = Arkon), Paket vom Werkstatt-Stick, danach Code 14 bis zum Neustart |
| `adware.gd`, `fenster_sicherheit.gd` | Adware des Gaming-PC (3.8, `GamingPC.adware`): unerwünschte Programme in „Programme und Features“, Werbefenster alle 45 s, Autostart-Rest `SuchturboUpdate`; Fenster-Sicherheit (Schnellüberprüfung, „Aktionen starten“) und Autostart-Apps im Task-Manager. Fall-Hooks `programm_deinstalliert()`, `robocopy()` (cmd), `usb_prompt()`/`usb_aktion()` (eigene USB-Geräte des Falls an freien Ports) |
| `kundendomaene.gd`, `fenster_ad.gd`, `fall_admin.gd` | Kapitel 4 (Administration): Kundendomäne `kanzlei-berg.local` (DC SRV-DC01, OUs, Benutzer, Gruppen, Kennwortrichtlinie, Freigaben mit NTFS-Rechten, `zugriff()`; `Kundendomaene.aktiv`), Konsolen `dsa.msc` (Benutzer und Computer: anlegen, Kennwort, Gruppen, Aktivieren/Deaktivieren, Verschieben, Löschen) und `fsmgmt.msc /computer=SRV-DC01` (Freigaben, Berechtigungen, Effektiver Zugriff) am Admin-PC; `FallAdmin` (erbt `Fall1`): Auftrag am Tresen, Arbeit am verkabelten Admin-PC auf Werkbank 2. Fall-Hooks `ad_geaendert()`, `zugriff_geprueft()`, `berechtigungen_gelesen()`, `ad_eigenschaften()`; `fall41.gd` … `fall44.gd`: 4.1 „Neue Mitarbeiterin“, 4.2 „Passwort vergessen, Konto gesperrt“, 4.3 „Mitarbeiterin verlässt die Firma“, 4.4 „Kein Zugriff auf den Ordner“, `fall45.gd`, `fall46.gd` (s. u.) |
| `kunden_dns.gd`, `fenster_dns.gd` | DNS der Kundendomäne (4.5, `Kundendomaene.dns`): Zone mit A/CNAME, Cache des Admin-PCs (TTL 3600 s); `dnsmgmt.msc`, in cmd `nslookup` (fragt den Server), `ipconfig /flushdns` und `/displaydns`, `ping` auf Kundennamen über den Cache. Fall-Hooks `nslookup_ausgefuehrt()`, `kunde_ping()`, `dns_geleert()`, `dns_geaendert()`. 4.5 „Intranet nicht erreichbar“ |
| `kunden_wolke.gd`, `fenster_wolke.gd` | Cloud-Mandant „Wolke 365“ (4.6, `Kundendomaene.wolke`): Lizenzen (gezählt), Benutzer- und freigegebene Postfächer (Vollzugriff, „Senden als“), Umwandeln; Admin Center im Weitblick Browser über Win+R `admin.wolke365.de`. Fall-Hooks `wolke_geaendert()`, `lizenzen_angesehen()`. 4.6 „Postfach für die neue Kollegin“ |
| `kunden_geraete.gd`, `fenster_geraete.gd` | Geräteverwaltung „Wolke 365“ (4.7, `Kundendomaene.geraete`, Intune-artig): Geräte, Gerätegruppen, Richtlinien mit Zuweisung (Konformität, Laufwerkverschlüsselung, Update-Ring, bedingter Zugriff); Profile wirken nur über Gruppen und nach „Synchronisieren“; Wiederherstellungsschlüssel. Win+R `geraete.wolke365.de`. Fall-Hooks `geraet_details()`, `schluessel_angesehen()`, `geraete_geaendert()`. `fall47.gd`: 4.7 „Neues Notebook ins Firmennetz“. `fall48.gd`: 4.8 „Handy gestohlen“ – MFA in `KundenWolke` (`mfa`, `sitzungen`, `anmeldungen`), Admin Center: Authentifizierungsmethoden, Anmeldeprotokoll; Hooks `mfa_angesehen()`, `anmeldungen_angesehen()` |
| `fenster_gpo.gd`, `fall49.gd` | Gruppenrichtlinien der Kundendomäne (4.9, `Kundendomaene.GPOS`, Verknüpfung je OU): `gpmc.msc` (Gesamtstruktur, OUs mit verknüpften GPOs, Bereich und Einstellungen; Container „Users“ fehlt wie im Original), `gpresult /s PC /user Name /r` (RSoP nur mit dem richtigen Computer; Stand der letzten Anmeldung `gp_ou`). 4.9 „Neuer Kollege hat kein Laufwerk G:“. Fall-Hooks `gpo_gelesen()`, `gpresult()` |
| `fall51.gd` | Kapitel 5 „Netzwerk-Fehlersuche“ (erbt `FallAdmin`, ohne Kundendomäne): 5.1 „Internet ja, Server nein“ – interner Auftrag, Werkstatt-PC auf Werkbank 3, Patchpanel 9 steckt auf Switch-Port 18 (VLAN 30); Fall-Hook `ipconfig_ausgefuehrt()` (FensterCmd.ipconfig), `ping_ergebnis()`; `fall52.gd`: 5.2 „Netz ist plötzlich langsam“ – gequetschtes Patchkabel (`Cable.adern_offen`), `Netzwerk.mbit()`/`strecke()` (Paar 4/5 oder 7/8 offen = 100 Mbit/s, 1/2 oder 3/6 = kein Link), Kabeltester zeigt offene Adern (Hook `kabel_defekt()`), Übertragungsrate in ncpa.cpl (Hook `rate_angezeigt()`), robocopy vom Server mit Kopierrate |
| `werkstatt_dhcp.gd`, `fall53.gd` | DHCP-Server der Firewall für VLAN 20 (`Game.net.dhcp`, nur wenn ein Fall ihn setzt): Bereich, feste Adressen, Leases; ohne Lease APIPA 169.254.81.23 in ipconfig, `ipconfig /renew` mit Zeitlimit; `bereich_setzen()` lehnt feste Adressen im Bereich ab (Hook `dhcp_konflikt()`). 5.3 „Keine IP-Adresse (169.254…)“: Werkbank 3, Firewall-Seite am Werkstatt-PC (`werkstatt_pc_optionen()`) |
| `fall54.gd` | 5.4 „Das ganze Netz steht“: Schleife Dose WB1-2 <-> WB1-3 (Switch-Port 2/3), `Netzwerk.stp`/`schleife()`/`sturm()` (Broadcast-Sturm: Switch-LEDs flackern, ping überall Zeitüberschreitung), Switch-Konsole am Werkstatt-PC (Zähler, MAC-Flapping, RSTP aktivieren, Neustart als Falle) |
| `fall55.gd` | 5.5 „Neuer PC hat kein Netz (IP-Konflikt)“: `OfficePC.ip_fest` (feste IPv4, leer = DHCP), gleiche Adresse wie der Drucker = Konflikt (`FensterCmd.ip_daten` liefert APIPA mit `duplikat`, ipconfig /all „(Duplikat)“), ncpa.cpl „Eigenschaften (IPv4)“ (`FensterKonsolen.ipv4_dialog`). Fall-Hooks `ip_geaendert()`, `drucker_bedienfeld()` |
| `drucker.gd`, `fall61.gd` | Kapitel 6 „Peripherie & Arbeitsplatz“: Netzwerk-Multifunktionsgerät „Werkstatt-Laser“ neben dem Serverschrank (`Game.net.drucker`): IP fest 10.20.0.20 oder DHCP, `anschluss` = Port der PCs, Bedienfeld [E] (Konfigurationsseite, TCP/IPv4), ping auf Drucker; Druckverwaltung (printmanagement.msc) mit Status, Testseite, Anschluss ändern. Fall-Hooks `drucker_konfig()`, `drucker_ip_geaendert()`, `drucker_testseite()`, `drucker_anschluss()`. 6.1 „Drucker druckt nicht mehr“ (Firmware-Update setzt DHCP) |
| `fall62.gd` | 6.2 „Zweiter Monitor bleibt schwarz“: zweiter Monitor auf Werkbank 2 (`Monitor.zweitbildschirm`, Eingangswahl `Monitor.eingang` über [R] am Standfuß-Monitor), `OfficePC.projektion` (Win+P „Projizieren“, `bild_modus()`), Anzeigeeinstellungen `desk.cpl` mit erkannten Bildschirmen. Fall-Hooks `monitor_eingang()`, `projektion_gesetzt()`, `anzeige_gelesen()` |
| `fall63.gd` | 6.3 „Scannen in den Ordner geht nicht“: Scan an `\\fs01\scans` per SMB (`Drucker.scannen()`, `scan_kennwort` gegen `server_kennwort`, Scan-Protokoll mit Fehler 0x2F), Weboberfläche des Geräts am Werkstatt-PC (Scan-Ziel, Kennwort aus dem Kennwort-Safe nach Rückfrage). Fall-Hooks `drucker_scan()`, `scan_protokoll_gelesen()` |
| `fall64.gd` | 6.4 „Tastatur schreibt z statt y“: Tastaturlayouts in Fenster OS (`FensterOS.layouts`/`layout`, `US_ZEICHEN` beim Tippen, Win+Leertaste und Alt+Umschalt, Anzeige DEU/ENG in der Taskleiste), Sprache und Region `intl.cpl` (Layout entfernen). Fall-Hooks `layout_gewechselt()`, `layouts_gelesen()`, `layout_entfernt()` |
| `server_raid.gd`, `fall71.gd` | Kapitel 7 „Server“: acht Hot-Swap-Einschübe des RS-220 im RAID 6 (`ServerRaid` als Kind des Racks, Zustände ok/defekt/leer/rebuild, Status Optimal/Degraded/Kritisch/Offline, Rebuild in Spielzeit, `vorspulen()` für Tests, blaue Identifizieren-LED); Fernwartung (BMC) am Werkstatt-PC. 7.1 „Server meldet defektes Laufwerk“. Fall-Hooks `raid_gezogen()`, `raid_eingesetzt()`, `raid_fertig()`; gebrauchte Ersatzplatte mit Fremdkonfiguration (`ersatz_fremd`, Zustände fremd/alt_vd/bereit, `fremd_loeschen()`, `hotspare()`). `fall72.gd`: 7.2 „Ersatzplatte wird nicht übernommen“ |
| `netzteil.gd` | Netzteil des Gaming-PC: +12 V außerhalb der ATX-Toleranz (11,40 … 12,60 V), Abschaltung unter Dauerlast, ATX-24-Pin am Mainboard oder am Netzteiltester, Netzteiltausch |
| `workbench.gd`, `drawer.gd`, `kabelkanal.gd` | Werkbank-Arbeitsplatz (Schränke, Lochwand, Monitorarm), Schubladen mit Inhalt (Werkzeug entnehmen merkt sich `Fall1.werkzeug`), Brüstungskanal (Stromquelle `is_on()`) |
| `peripherie.gd`, `peripherie_modelle.gd`, `werkstatt_shop.gd` | Arbeitsplatz-Ausstattung: Tastatur-Maus-Sets (Standard, Komfort, Profi; `eingabe_zeit()` verkürzt Tippen/Klicken) und Boot-Sticks (`boot_zeit()`); Kauf aus der Werkstattkasse, aktive Teile in `user://werkstatt.cfg`; Modelle mit deutschem ISO-Layout und Office-Profil; Werkstatt-PC mit Shop am Stehpult |
| `rack.gd`, `network.gd` | Serverschrank (Patchpanel, Switch, Firewall); Netzwerkverfolgung über Patchkabel, VLAN-Status (`Game.net`) |
| `grafik.gd` | Detailstufen Niedrig/Mittel/Hoch (`Einstellungen.detailstufe`): veredelt die fertige Szene nachträglich (Spotlichter, Schatten nur auf Hoch, Reflexionsprobe, Glow, Normal-Maps aus Tex-Texturen); Niedrig = ursprüngliche Darstellung |
| `tex.gd` | prozedurale Texturen (`Tex.mat("pegboard"/"tiles"/"ceiling"/"wood"/"pflaster"/"backstein"/"sandstein", kachelgröße)`) |
| `ladenfront.gd`, `aussenbereich.gd` | Schaufensterfront (z = −5, Glastür, Kollision) und Einrichtung des Kundenbereichs; Außenkulisse ohne Kollision (Fußgängerzone, Backsteinhäuser, Linden, Kirche am Kirchplatz) |
| `werkstatt_poster.gd` | Poster mit IT-Sprüchen an den Werkstattwänden (eigene Texte); Nahansicht [F] erklärt den Fachbegriff (TCP/UDP, DNS, Loopback …) |
| `port.gd`, `plug.gd`, `cable.gd` | Buchsen, Stecker (Modelle je Typ), Kabelkurven |
| `steckerform.gd` | Normformen von Steckern und Buchsen (Stirnumriss in mm, Kontakte, Rastnasen, Schraubbolzen); `prisma()` extrudiert einen Umriss |
| `interactable.gd`, `clickable.gd` | Basis für alles Benutzbare; Clickable wird per Callables verdrahtet |
| `player.gd` | Egoperspektive, Zielhilfe, Hervorhebung, Halten-Interaktion, Hinhocken `[C]`, PC hinlegen `[L]` |
| `hud.gd` | gesamte Oberfläche (Dialoge, Ticket, Ergebnis, Meldungen, Tastenleiste unten rechts: Tipp, Ticket, Zeitraffer) |
| `bildschirmmodus.gd` | Am PC sitzen: Kamera vor dem Monitor, alle Tasten gehen an Fenster OS (Spieltasten gesperrt), Klicken nur mit Maus, Tasten nur mit Tastatur am PC; `[Esc]` 1 s halten verlässt; Maus- und Tastenereignisse werden auf das Fenster-OS-Bild umgerechnet (`os.push_input`, `taste_event`); Firmware-Tasten (UEFI, Bootmenü, Stick-Werkzeuge, Wiederherstellung) gehen über `_firmware_taste()` vor Fenster OS, für echte Tastatur und Tests gleich |
| `fenster_os.gd`, `fenster_os_fenster.gd`, `fenster_symbol.gd` | Fenster OS im Stil von Windows 11 (SubViewport 1280 × 720 auf dem Monitor): Taskleiste (Uhr = CMOS-Uhr des PCs, falls vorhanden), Startmenü mit Suche, Win+X, Win+E, Ausführen (Win+R), Energiemenü, Meldungen; Fenster mit Titelleiste; gezeichnete Symbole (fiktives Logo) |
| `fenster_befehle.gd`, `fenster_cmd.gd`, `fenster_konsolen.gd` | Befehlskatalog wie unter Windows (`explorer`, `cmd`, `diskmgmt.msc`, `appwiz.cpl` … mit Kapitel), `shutdown`-Parameter; Eingabeaufforderung (ipconfig, ping über `Game.net`, chkdsk, sfc …); alle Konsolen (Explorer „Dieser PC“ mit erkannten Laufwerken, Geräte-Manager, Datenträgerverwaltung, Computerverwaltung, Programme, Dienste, Ereignisanzeige …) |
| `tasten_hinweis.gd`, `tastenkappe.gd` | Tasten-Hinweise rechts unter dem Fadenkreuz (klein, ohne Hintergrund): zerlegt Prompts in Tastenkappe + Beschreibung, Fortschrittsring beim Halten; Tastenkappe im Look einer echten Taste (auch in der Hilfe [H]) |
| `build.gd`, `beep_codes.gd` | Geometrie-Helfer; BIOS-Signaltontabellen und Tonerzeugung |

## Ausführen und testen

```bash
godot --path game                                    # spielen
godot --headless --import --path game                # nach neuen Skripten: Import/Parse-Prüfung
for m in gold silber bronze keine menu tages frei; do godot --headless --path game -- --test=$m; done
for a in 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2.1 2.2 2.3 2.4 2.5 2.6 2.7 3.1 3.2 3.3 3.4 3.5 3.6 3.7 3.8 4.1 4.2 4.3 4.4 4.5 4.6 4.7 4.8 4.9 5.1 5.2 5.3 5.4 5.5 6.1 6.2 6.3 6.4 7.1 7.2; do for m in gold silber bronze keine; do godot --headless --path game -- --test=$m --auftrag=$a; done; done
SHOT_DIR=/tmp/shots xvfb-run -a godot --path game --rendering-driver opengl3 -- --test=shot
SHOT_DIR=/tmp/shots xvfb-run -a godot --path game --rendering-driver opengl3 -- --test=shot --auftrag=1.2   # bzw. 1.3 … 7.2
```

- **Jede Änderung muss alle Testmodi bestehen** (gold, silber, bronze, keine, menu, tages, frei sowie gold … keine mit `--auftrag=1.2` bis `1.9` und `2.1` bis `2.7` sowie `3.1` bis `3.8` sowie `4.1` bis `4.9` sowie `5.1` bis `5.5` sowie `6.1` bis `6.4` sowie `7.1` bis `7.2`; jeweils `FERTIG: 0 Fehler`, Exit-Code 0). Neue Spiellogik bekommt eigene `check(...)`-Zeilen in `tests/test_runner.gd`.
- Visuelle Änderungen mit dem `shot`-Modus prüfen und die Screenshots ansehen; bei Bedarf neue Kameraposition in `_screenshots()` ergänzen.
- Die Oberfläche skaliert über `stretch/mode = canvas_items` (Basis 1600 × 900, `expand`). HUD-Maße auf diese Basis auslegen.
- `--check-only -s datei.gd` meldet bei Skripten, die `Game` nutzen, fälschlich „Identifier not found: Game“ (Autoloads fehlen in diesem Modus). Stattdessen `--import` oder einen Testlauf verwenden.

## Grundprinzipien (aus dem Konzept)

1. **Technik ist ehrlich, Grafik darf stilisiert sein.** Stecker, Ports, Beep-Codes, Stop-Codes und Abläufe müssen fachlich stimmen. Im Zweifel recherchieren und die Quelle im Commit oder Kommentar nennen.
2. **Fiktive Marken.** Hersteller und kommerzielle Software tragen erfundene Namen (Kronwerk, Fenster OS, …). Offene Standards (USB, HDMI, DDR5), genormte Codes (Windows-Stop-Codes) und Open-Source-Tools (MemTest86+, Clonezilla) dürfen echt heißen. Keine echten Logos oder Markennamen.
3. **Methode vor Glück.** Systematisches Vorgehen muss schneller sein als wahlloses Tauschen.
4. **Prüfen gehört zur Reparatur:** Bronze = behoben, Silber = plus dokumentierter Funktionstest, Gold = plus Sonderleistung und Richtzeit.
5. **Fehler kosten, beenden aber nicht das Spiel.** Abzüge, Reklamation, Ruf – kein Game Over.

## Code-Konventionen

- **Alles wird per Code gebaut.** Keine neuen `.tscn`-Szenen und keine importierten 3D-Modelle; Geometrie mit `Build.box/cylinder/label/collider` bzw. eigenen Helfern. Texturen prozedural erzeugen (keine Binärdateien ins Repo, außer ausdrücklich abgesprochen).
- **Eine Klasse pro Datei** mit `class_name` und einem `##`-Doku-Kommentar darunter, der Zweck und Koordinatenkonvention nennt.
- **Sprache:** Oberfläche, Kommentare, Fall-Texte und Bezeichner aus der Fachdomäne auf **Deutsch** (`Fall1`, `RICHTZEIT`, `ticket_created`); technische Standardbegriffe dürfen englisch bleiben (`state`, `port`, `plug`). Commit-Nachrichten auf Englisch.
- **Typisierung:** Typen angeben, wo sie bekannt sind. `:=` nur, wenn die rechte Seite einen festen Typ hat. Bei Variant-Werten (Dictionary-Zugriff, untypisierte Rückgaben, Ternär mit Node-Referenzen) `var x: Typ = ...` oder `var x = ...` verwenden, sonst bricht der Parser ab („Cannot infer the type“). Funktionen, die `null` oder einen Wert liefern, mit `-> Variant` deklarieren.
- Tabs zur Einrückung, `snake_case` für Funktionen/Variablen, `PascalCase` für Klassen, `UPPER_CASE` für Konstanten, private Helfer mit `_`-Präfix.
- Kleine, gezielte Änderungen; keine Umformatierung fremder Dateien.

## Koordinaten und Maße

- Einheiten in **Metern**, y = oben, Boden bei y = 0.
- **Geräte:** Vorderseite zeigt lokal nach **−Z**, Rückseite nach **+Z** (PC, Monitor). Gerätefuß bei lokal y = 0.
- **Ports:** lokale **+Z-Achse zeigt aus dem Gerät heraus**; Ports auf der Vorderseite werden um 180° um Y gedreht, nach oben zeigende Buchsen um −90° um X.
- **Stecker:** Kontaktspitze bei lokal z = 0, Körper erstreckt sich nach +Z. `insert_depth` legt fest, wie weit der Stecker in der Buchse verschwindet; lose Stecker stehen `LOOSE_GAP` (1,2 cm) weiter heraus.
- Realistische Größen verwenden (z. B. HDMI-Buchse 15 × 5,5 mm, Mini-Tower 18 × 38 × 40 cm).
- Neue Tische/Ablagen in `Game.surfaces` eintragen, damit Kabel darauf aufliegen.
- **Raum:** Ladenlokal mit Glasfront bei z = −5 (draußen z < −5, Pflaster eine Stufe tiefer), Kundenbereich z < −1 (Tresen z = −3), Glaswand bei z = −1, Werkstatt dahinter. Werkbänke an der Rückwand (z = 3,55), aus Spielersicht von links nach rechts Werkbank 1–3; Serverschrank an der Wand x = −5.
- **Blickrichtung:** Wer vor einem Gerät steht (Blick nach +Z), hat lokal +X links. Das gilt auch für Werkbank-Layouts.

## Wichtige Bausteine

- **Neuer Anschlusstyp:** Umriss, Buchse und Stecker in `Steckerform` (`umriss()`, `buchse()`, `stecker()`) ergänzen, Aufschrift in `Plug._spec()`; Buchse mit `Port.build_face()` erzeugen; `port_type` der Buchse = `connector` des Steckers.
- **Neues Gerät:** eigene Klasse mit Ports (`device = self`), `has_power()`/Zustandsmaschine nach dem Muster von `OfficePC`. Gerätezeiten mit `delta * Game.speed` rechnen (Zeitraffer).
- **Netzwerk:** Ports tragen Meta `net` (`nic`, `jack`, `panel`, `switch`, `fw`) und ggf. `idx`/`panel`. `Netzwerk.trace()` folgt Patchkabeln und den fest verlegten Strecken Dose ↔ Patchpanel. Neue Netzwerkgeräte bekommen eine passende `net`-Rolle.
- **Ablagen in bewegten Objekten:** `Plug.set_rest_local(node, xform)` bzw. `set_rest(xform, node)` – der Stecker wandert mit (Schublade, getragener PC).
- **Interaktion:** `Clickable` mit `prompt_cb`, `on_interact` (E), `on_alt` (R), `on_hold` (4 s halten), `inspect_text`/`inspect_cb` (Nahansicht F). Prompts nennen die Taste: `"Objekt – [E] Aktion · [R] Aktion"`. `TastenHinweis` zeigt den Text vor der ersten Taste als Titel und jede `[Taste]` als eigene Zeile; enthält die Beschreibung „halten“, füllt sich beim Gedrückthalten ein Ring um die Taste.
- **Zeit:** Handgriffe kosten Spielzeit über `Game.add_time(sekunden)` (realistische Dauer des Handgriffs). Die Uhr läuft in Echtzeit, `[Z]` schaltet Zeitraffer ×10 (logischer Keycode, passt auf QWERTZ und QWERTY). `[T]` gibt einen Tipp zur Lage (`Fall1.tipp()`, kostet 30 s).
- **Meldungen:** `Game.msg(text)` für kurze Rückmeldungen; Fall-Ereignisse mit `fall.log_event()` für die Nachbesprechung protokollieren.

## Neuen Fall anlegen

Vorlage ist `fall1.gd`, Beispiel für einen abgeleiteten Fall `fall12.gd` (überschreibt nur Falldaten, `fehler_einbauen()`, `evaluate()`, `_idealer_weg()`). In `main.gd` den Fall in `_neuer_fall()` eintragen. Ein Fall trägt seine `AUFTRAG_ID` aus `Auftraege.KATALOG` (dort `spielbar: true` setzen) und meldet das Ergebnis mit `Auftraege.eintragen()`. Ein Fall definiert: Kundenfragen (`QUESTIONS` mit Antwort und Notiz; `"falle": true` = Fangfrage mit Abzug), Ticketzeilen (`DOC_LINES`, inklusive falscher Antworten als Ablenkung), `_doc_truth()` (was wirklich getan wurde), `evaluate()` (Kriterien je Medaille) und `_result_bbcode()` (Nachbesprechung mit idealem Weg). Fehler werden in `main.gd` bzw. künftig im Fall selbst am Gerät eingebaut. Neue Fälle immer mit Testmodus in `test_runner.gd`. Die Reihenfolge der Fälle folgt dem Fallkatalog im Konzept.

## Oberfläche und Texte

- Die Standardschrift hat nicht alle Unicode-Zeichen. **Nicht verwenden:** ✓ ✔ ✘ → ← ● ◌ und Emojis. Erlaubt sind Umlaute, ß, „ “, –, …, ·, ×, °.
- Texte kurz, sachlich, in der Sprache eines Systemhauses („Kaltgerätekabel“, „Netzteilschalter auf I“).
- Fachbegriffe beim ersten Auftreten in der Nahansicht erklären (Port-`info`, Geräte-`inspect_text`).

## Git und Zusammenarbeit

- `main` ist immer spielbar und alle Tests bestehen. Arbeit auf eigenem Branch, Merge per Pull Request.
- Kleine, thematisch geschlossene Commits; Nachricht auf Englisch, erste Zeile ≤ 72 Zeichen, darunter kurz was und warum.
- **Parallelarbeit:** Vor dem Start den aktuellen `main` holen. `main.gd`, `hud.gd` und `fall1.gd` sind zentrale Dateien – dort nur das Nötigste ändern und Konflikte früh durch Rebase auf `main` auflösen. Neue Inhalte bevorzugt in **neue Dateien** (eigene Geräteklasse, eigener Fall).
- Keine Geheimnisse, Zugangsdaten oder echten Kundendaten ins Repo.
