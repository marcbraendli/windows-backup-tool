# Backup-Tool

Windows-Batch-Skript, das den eigenen Benutzerordner per Doppelklick mit
Robocopy auf eine externe Festplatte sichert.

- `Datensicherung.bat` – das Skript
- `DATEN ZURÜCKHOLEN - Anleitung.txt` – Anleitung zum Sichern und
  Zurückholen, für die Person am PC

## Einrichtung

1. Festplatte mit NTFS oder exFAT formatieren (FAT32 kann keine Dateien über
   4 GB, das trifft vor allem grosse Outlook-Dateien).
2. Auf der Festplatte einen Ordner `Datensicherung` anlegen und darin eine
   leere Datei `backup-ziel.txt`. Daran erkennt das Skript die Festplatte,
   unabhängig vom Laufwerksbuchstaben.
3. `Datensicherung.bat` an einen festen Ort auf dem PC legen (nicht auf die
   Backup-Festplatte, sonst lässt sie sich nicht auswerfen).
4. Auf dem Desktop eine Verknüpfung namens `Datensicherung` darauf anlegen.
   Soll der PC danach herunterfahren, in den Eigenschaften unter *Ziel* den
   Parameter anhängen: `"C:\Pfad\Datensicherung.bat" /shutdown`
5. Bei Bedarf im Skript `HELFER` anpassen (Name in der Fehlermeldung).

Es muss eine Verknüpfung (`.lnk`) sein: Ein echter Symlink (`mklink`) kann
keine Parameter mitgeben.

## Verhalten

- Gesichert wird `%USERPROFILE%` ohne AppData nach
  `Datensicherung\<Benutzername>`. Aus AppData kommen nur Outlook-Datendateien
  (`.pst`), Outlook-Signaturen und Lesezeichen von Edge, Chrome und Firefox
  dazu. Gespeicherte Browser-Passwörter werden nicht gesichert.
- Desktop, Dokumente, Downloads, Bilder, Musik und Videos werden auch dann
  gesichert, wenn sie ausserhalb des Benutzerordners liegen (z. B. auf `D:`).
- In der Sicherung wird nie etwas gelöscht. Geänderte Dateien werden
  überschrieben, ältere Versionen gibt es nicht.
- Während der Sicherung geht der PC nicht von selbst in den Energiesparmodus.
- Nach einer erfolgreichen Sicherung wird die Festplatte ausgeworfen. Mit
  `/shutdown` fährt der PC 60 Sekunden später herunter (Taste A bricht ab).
  Bei Fehlern bleibt er an, damit die Meldung sichtbar ist.
- Auf der Festplatte liegen `letzte-sicherung.txt` (Zeitpunkt) und
  `protokoll-letzte-sicherung.txt` (Robocopy-Protokoll).

## Umstieg von v1.x

Eine Sicherung von v1.x lässt sich weiterverwenden: auf der Festplatte
`Backup_Users` in `Datensicherung` umbenennen und `backup-ziel.txt` darin
anlegen. Kopiert wird dann nur, was sich geändert hat. Voraussetzung: Der
Benutzerordner heisst gleich wie der Benutzername (`%USERNAME%`).

Anders als v1.x sichert v2 nur den angemeldeten Benutzer, nicht ganz
`C:\Users`. Bei mehreren Benutzern muss jeder die Sicherung selbst starten.

## Zeichensatz

`Datensicherung.bat` ist in CP850 mit CRLF gespeichert, passend zu `chcp 850`
im Skript. Nicht als UTF-8 speichern, sonst sind die Umlaute im Fenster
falsch. In VS Code: *Reopen with Encoding* → *CP 850*.

## Versionen

Jede Version ist ein Git-Tag: `v1.0` (2015), `v1.1` (2016), `v2.0` (2026).

## Lizenz

MIT, siehe [LICENSE](LICENSE).
