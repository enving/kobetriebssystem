---
type: Analyse
title: Sprachassistent im Unternehmen – kobetriebssystem als Onboarding-Vorlage
description: Analyse, welche Teile der Vorlage für den Einstieg eines Sprachassistenten (Voice-Agent als Frontend, MCP-Backend auf dem Endgerät) übernommen werden können, was fehlt und welches Onboarding-Konzept sich daraus ableitet. Verallgemeinert: keine Kunden-, Personen- oder Zugangsdaten.
timestamp: 2026-12-01T12:00:00+01:00
---

# Sprachassistent-Onboarding: kobetriebssystem als Vorlage

**Analyse (mistral-large-4-0, 2026-12-01).** Einschätzungen sind als solche gekennzeichnet; entscheiden tut ein Mensch.
Verallgemeinerte Fassung für ein öffentliches Repo: keine echten Namen, keine internen URLs, keine Zugangsdaten,
Beispiele nur erfunden (vgl. [CONTRIBUTING.md](../CONTRIBUTING.md)).

## 1. Zusammenfassung

kobetriebssystem ist als Onboarding-Vorlage für einen Sprachassistenten im Unternehmen **größtenteils übertragbar,
aber nicht 1:1**: Die Vorlage beschreibt Text- und Terminal-Agenten (Claude Code, Codex, schlanke Firmen-Harnesses,
Slack als zweiter Schritt), einen Sprachkanal deckt sie bisher nicht ab. Übernehmen sollte man das *Steuerungsmodell*,
nicht die Werkzeuge: die Lesereihenfolge (beim Start nur wenige Pflichtdateien, alles andere bei Bedarf – das ist
genau das "wenig Kontext zuerst, dann tiefer"-Prinzip), die Ampel (grün/gelb/rot als Voice-Äquivalent: auskunft
ja, Auftrag starten nur mit Bestätigung, senden/veröffentlichen nie), die Landkarte der externen Systeme inklusive
"darf/nie" je Tool, das Glossar als STT-Kontext-Bias-Quelle, die Lernschleife als Review-Schleife nach jedem Anruf
(Korrektur → Vorschlag mit Prüffall → Ja → PR → neue Agent-Version), die versionierte Release-Kette für die
Agent-Konfiguration (Instructions/Tools/Modell-Pins im Repo, Änderung nur per PR, Deploy per PUT) und das
KI-Inventar mit Rollenprüfung vor dem ersten Einsatz. Fehlt in der Vorlage: alles Sprachspezifische – Latenz und
Barge-in, STT-Bias-Regeln, Modell-Pinning gegen UI-Overrides, Duplikatschutz bei verhört/Retries, das
MCP-Connector-Muster (Cloud-Voice-Frontend ↔ lokaler MCP-Server auf dem Endgerät über Tunnel, API-Schlüssel ohne
Pfad-Scope), voice-spezifischer Datenschutz (Sprachdaten beim Anbieter, TKG bei Telefonie, Transkripte lokal) und
die Rechtefrage der headless gestarteten Hintergrundläufe. Das Referenz-Setup in [Koprotokoll
(docs/jarvis-voice-agent.md)](https://github.com/enving/Koprotokoll/blob/main/docs/jarvis-voice-agent.md) liefert
diese Praxiserfahrung und sollte als öffentliches Beispiel in die Vorlage zurückfließen.

## 2. Vorgehen und Quellen

Top-down, wenig Kontext zuerst: `README.md` (Navigation, Bausteine, Lesereihenfolge) → `PRD.md` (MVP, Stufen,
Lückenregister §9) → `installation/` (Release-Kette, Paketbau, Markerprüfung) → `kontext/` (Index, Landkarte,
Glossar) → `system/` (Hooks, Sperren, Testbatterie) → `ki-inventar/`, `docs/` (Szenarien, Architektur, Einstieg).
Stand der Analyse: `origin/main` @ `4dbe2d8` (2026-11-27), geprüft 2026-12-01.

Vergleichsquelle ist das öffentliche Setup-Dokument eines persönlichen Voice-Agenten in
[enving/Koprotokoll, docs/jarvis-voice-agent.md](https://github.com/enving/Koprotokoll/blob/main/docs/jarvis-voice-agent.md)
(gelesen 2026-12-01): fertiger Voice-Agent beim Modellanbieter (Voxtral STT/TTS, VAD, Barge-in) als
Sprach-Frontend, schlüsselgeschützter MCP-Endpunkt auf dem lokalen Rechner als Backend, Aufträge als headless
Agent-Läufe, Status-Abruf, Review-Schleife nach Anrufen. Verallgemeinerte Architektur:

```
Voice-Agent (Cloud: STT/TTS/VAD) ──MCP-Connector (Bearer-Key)──► MCP-Server auf dem Endgerät (Tunnel-URL)
                                                                      │ Tool-Call: Auftrag starten
                                                                      ▼
                                                           headless Agent-Lauf (Auto-Approve)
                                                                      │
                                                                      ▼
                                                           Status/Ergebnis zurück an den Voice-Agenten
```

## 3. Was die Vorlage heute bietet (Überblick)

| Baustein | Datei/Ort | Kernidee | Relevanz für Voice |
|---|---|---|---|
| Grundregeln + Ampel | `AGENTS.md` | 8 Regeln; 🟢 darf / 🟡 fragt / 🔴 nie; Änderungen nur per PR, nur durch Menschen | direkt übertragbar als Voice-Ampel |
| Lesereihenfolge | `README.md` „Für Agenten" | Start: nur `AGENTS.md`, `kontext/index.md`, `landkarte.md`, eigene Anweisungen; dann bei Bedarf Skill + Kontext; nie alles lesen | direkt übertragbar als Prompt-/Kontext-Layering |
| Skills mit Evals | `.agents/skills/`, `beispiel/skills/` | Ziel + „Fertig heißt" + Prüffälle (Normalfall, fehlende Info, Grenzfall) | Voice-Aufgaben als Skills im headless Lauf |
| Kontext/Wiki | `kontext/` | index, Landkarte (darf/nie je externem System), Glossar, eine Aussage = eine Quelle + Prüfdatum | Landkarte = Tool-/Konnektor-Regeln; Glossar = STT-Bias-Liste |
| Lernschleife | `README.md`, `AGENTS.md` Regel 6 | Korrektur → einmalig/Regel → Vorschlag mit Ort, Wortlaut, Prüffall → Ja → PR → Prüfung → Merge → neue Version überall | Review-Schleife nach Anrufen (besteht im Referenz-Setup bereits als Auto-Feedback) |
| Release-Kette | `installation/README.md`, `bauen.sh` | PR → CI-Prüfung → Merge → Paketbau → Freigabe-Klick → privates Release-Repo → Geräte aktualisieren; Version = Datum+Hash | Agent-Konfiguration (Instructions, Tools, Modell-Pins) analog versionieren und per PR deployen |
| Markerprüfung | `installation/` Bau, `system/tests/klassifizierung.py` | Bau verweigert bei `klassifizierung: vertraulich/streng`; Scan auf Personen-/Kundendaten und Secrets | gitleaks + private-Begriffe gegen den Diff vor jedem Push (bei diesem Repo bereits Praxis) |
| KI-Inventar / Rollenprüfung | `ki-inventar/` | je Agent eine Datei vor erstem Einsatz und bei Zweck-/Modell-/Plattformwechsel; Anbieter-/Betreiberrolle, Risikoklasse | eigener Eintrag für den Voice-Agenten, inkl. Hosting der Sprachdaten |
| Lückenregister | `PRD.md` §9 | jede Architekturlücke mit Kennung und Status (offen/Arbeitsannahme/entschieden) | Voice-Lücken konsequent als neue Kennungen eintragen |
| Prüfer | `agents/pruefer.md` | lesender Unteragent prüft Entwurf gegen Kriterien + Quellen vor Freigabe | Tool-Allowlist/Pre-Call-Check serverseitig, nicht nur im Prompt |
| Hooks/Sperren | `system/hooks/`, `sperren.txt`, `SICHERHEIT.md` | Textfilter als zweite Linie; verbindliche Sperren im Dateisystem/Rechtekonzept | MCP-Server erzwingt Rechte serverseitig (Key-Scopes), Prompt ist nur zweite Linie |

## 4. Referenz-Setup Voice-Agent: was sich in der Praxis bewährt hat (aus dem öffentlichen Koprotokoll-Dokument)

- **Trennung Frontend/Backend:** Cloud-Voice-Agent (STT/TTS/VAD, eigene geklonte Stimme) + lokaler MCP-Server
  auf dem Endgerät. Der Agent erhält Aufträge als Tool-Calls (`auftrag`, `auftrag_status`, Thread-Tools) und
  startet damit headless Läufe; Ergebnisse holt er per Status ab. Vorteil: Rechte bleiben lokal, das Gerät
  arbeitet mit seinen eigenen Rechten.
- **Tunnel:** die Cloud erreicht das lokale Netz nicht; öffentlicher Tunnel auf den MCP-Port nötig.
  Quick-Tunnel-URLs sind vergänglich → fester Hostname im benannten Tunnel. DNS-Rebinding-Schutz des MCP-Endpunkts
  ist auf dem Tunnel abgeschaltet, dafür Bearer-Auth aktiv.
- **Schlüssel ohne Pfad-Scope:** ein geleakter Key hat vollen API-Zugriff → Key nur beim Voice-Agenten hinterlegen,
  nicht im Repo, nicht im Chat; bei Missbrauch löschen und neu anlegen.
- **STT-Regeln:** Kontext-Bias nur mit Eigennamen/Fachbegriffen der Zielsprache, nie mit Sprachwörtern
  (sonst genau das Gegenteil); stabile Modellversionen serverseitig pinnen, weil die Anruf-UI die Modellwahl
  pro Anruf überschreibt.
- **Duplikatschutz:** bei STT-Fehlern retried der Agent denselben Auftrag → gleicher normalisierter Auftrag
  innerhalb kurzer Zeit wird nicht doppelt gestartet, sondern meldet „läuft bereits".
- **Sprechbare Ausgaben:** Thread-Titel statt IDs vorlesen; Projektwahl per Name/Pfad oder Fuzzy-Match im
  Auftragstext.
- **Review-Schleife (Lernschleife):** jeder beendete Anruf landet in einer Review-Liste; ein Routine-Lauf
  analysiert die Mitschnitte, schlägt Verbesserungen für den Agenten vor und trägt sie ein – analog Korrektur →
  Vorschlag → Ja → PR → neue Version.
- **Offen im Referenz-Setup:** Datenschutz/TKG (gehosteter Voice-Dienst verarbeitet Sprachdaten beim Anbieter;
  Transkripte müssten für lokale Nachvollziehbarkeit zurückgeliefert werden), Telefonie (eigene Nummer nur im
  Enterprise-Tarif), Kosten/Anbieterabhängigkeit, ACP statt headless als Folgepunkt.

## 5. Abgleich: übernehmen, anpassen, neu bauen

### 5.1 Übernahme-Mapping

| Aus kobetriebssystem | Voice-Äquivalent | Konkrete Übernahme |
|---|---|---|
| Lesereihenfolge (README) | Prompt-Layering E0–E3 (§6.1) | E0 nur Rolle, Sprache, Ampel, Tool-Namen im System-Prompt; tieferer Kontext erst per Tool-Aufruf |
| Ampel (`AGENTS.md`) | Voice-Ampel | 🟢 Auskünfte/Lesen mit den Rechten der Person; 🟡 Auftrag/headless Lauf nur nach expliziter Bestätigung im Gespräch; 🔴 senden, veröffentlichen, löschen, bezahlen, Daten an Dritte – der Voice-Agent bereitet nur Entwürfe vor |
| Landkarte (`kontext/landkarte.md`) | Tool-/Konnektor-Landkarte | je MCP-Tool: wofür, darf/nie; plus Schlüsselregeln (kein Pfad-Scope → wie Vollzugriff behandeln) und Tunnel-Regeln |
| Glossar (`kontext/glossar/`) | STT-Kontext-Bias + Vokabular | kontrollierte Eigennamen/Fachbegriffe der Firma als Bias; Regel: nie Sprachwörter in den Bias |
| Lernschleife (README/AGENTS.md) | Review-Schleife nach Anrufen | Review-Liste pro Anruf → Analyse-Lauf → Vorschlag mit Prüffall → Ja der Person → PR → Agent-Update per PUT → Versionshinweis |
| Release-Kette (`installation/`) | Agent-Konfig versionieren | Instructions, Tool-Schema, Modell-Pins als Text im Firmen-Repo; Änderung nur per PR; Deploy per PUT (PATCH wird abgelehnt) und danach Connector-Credentials prüfen |
| Markerprüfung + Secret-Scan | Pre-Push-Checks | gitleaks + private-Begriffe gegen den Diff, 0 Treffer erwartet; Bau/Deploy verweigert bei klassifizierten Inhalten |
| KI-Inventar (`ki-inventar/`) | Eintrag Voice-Agent | vor erstem Einsatz ausfüllen: Zweck, Grenzen, Modell/Plattform/Hosting (Sprachdaten beim Anbieter!), Anbieter-/Betreiberrolle, Risikoklasse, benannte Aufsicht |
| Lückenregister (PRD §9) | Voice-Lückenregister | neue Kennungen für die Lücken aus §5.2; Status-Regeln übernehmen (nur Menschen setzen „entschieden“) |
| Prüfer (`agents/pruefer.md`) | Pre-Call-Gate | risikoreiche Tool-Calls serverseitig freigeben (Allowlist am MCP-Server), nicht nur per Prompt; Entwurf-Prinzip: nichts geht nach außen ohne menschlichen Klick |
| Evals mit frischem Kontext | Voice-Smoke-Tests | nach jeder Konfigänderung: text-only Tool-Call, scripted Session, ein echter Anruf; UI-Modellwahl mit prüfen |
| Rechtekreise (`daten-bau/rechte.yaml`-Muster) | je Rolle eigene Konnektoren/Tools | Vertrieb sieht CRM, Technik sieht Tickets usw.; der Voice-Agent erbt nie mehr als die Person |

### 5.2 Was in kobetriebssystem fehlt (Lücken für den Voice-Einstieg)

1. **Kein Sprachkanal.** PRD L4 („Mitarbeitende ohne Terminal“) meint Chat-Apps; Sprache bringt eigene
   Randbedingungen: Latenz, Barge-in/Unterbrechungen, VAD, Sprechtempo. [OFFEN: eigene Voice-Leitplanken-Seite]
2. **Kein MCP-Connector-Muster.** `plugins/` nennt externe Konnektoren, aber nicht das Muster „Cloud-Frontend ↔
   lokaler MCP-Server über Tunnel“ mit seinen Fallen (vergängliche Tunnel-URLs, DNS-Rebinding, Key ohne
   Pfad-Scope). [OFFEN: Architekturdoku + Key-Scoping beim Backend]
3. **Keine Realtime-Ops-Regeln:** Modell-Pinning gegen UI-Override pro Anruf, STT-Bias-Regel, Duplikatschutz bei
   Retries, sprechbare Titel statt IDs. [OFFEN: Betriebskapitel Voice]
4. **Voice-Datenschutz unscharf:** L16 nennt Personenbezug/Mitbestimmung allgemein; Sprache fügt hinzu: Sprachdaten
   beim Anbieter (AVV, Serverstandort), TKG bei Telefonie, Sprecherverifizierung, Mitschnitte/Transkripte lokal
   nachweisbar. [OFFEN: TKG/DSGVO-Check vor produktivem Einsatz, analog `ki-inventar/`-Freigabe]
5. **Identität der Hintergrundläufe:** der Voice-Agent startet headless Läufe mit Auto-Approve im Namen der
   Person – L1/L13-Analog: welches Konto, welche Rechte, wer haftet, wann wird eine Freigabe abgebaut.
   [OFFEN: Menschenentscheid]
6. **Audit-Standard für Anrufe:** Anruf-Log (wer, wann, welcher Auftrag, welches Ergebnis) als Nachweis –
   das Logbuch-Konzept existiert, aber nicht für Voice-Calls. [OFFEN: Log-Format]
7. **Telefonie-Kanal:** eigene Nummer nur im Enterprise-Tarif des Anbieters; bis dahin Browser-/App-Anruf.
   [OFFEN: Tarif/Anbieterentscheid]

## 6. Onboarding-Konzept: wenig Kontext zuerst, dann tiefere Ebenen

### 6.1 Kontextebenen (das „wenig zuerst“ für den Voice-Agenten)

| Ebene | Inhalt | Wann geladen |
|---|---|---|
| **E0 – immer** | System-Prompt: Rolle, Sprache, Kürze, Voice-Ampel (grün/gelb/rot), Namen der verfügbaren Tools – sonst nichts | jeder Anruf |
| **E1 – bei Bedarf** | Tool-/Konnektor-Landkarte: darf/nie je Tool, Schlüsselregeln, Tunnel, erlaubte Projekte | wenn der Agent ein Tool wählt |
| **E2 – bei Auftrag** | Skill für die Aufgabe (Ziel, „Fertig heißt“, Prüffälle) + dessen `nutzt_kontext`-Dateien | im headless Lauf auf dem Endgerät, dort mit vollem Plugin-Kontext |
| **E3 – on demand** | Wiki/Kompass/Fachwissen (`kontext/`, persönlicher Kompass) | erst per Tool-Aufruf (z. B. Such-Tool), nie als Volltext in den Prompt |

Regel (aus der Lesereihenfolge übernommen): Nie alles in den System-Prompt laden. Je weniger am Anfang steht,
desto besser bleibt der Agent bei der Aufgabe – und desto weniger Sprach-/Kontextdaten verlassen das Endgerät.

### 6.2 Phasenplan

| Phase | Umfang | Tor zum nächsten Schritt |
|---|---|---|
| **0 – Vor dem ersten Anruf** | KI-Inventar-Eintrag + Rollenprüfung (Menschenentscheid); Datenschutz/TKG-Check; Voice-Ampel festlegen; Tool-Landkarte; Schlüssel anlegen und nur im Agenten hinterlegen; Tunnel mit festem Hostnamen | Freigabe durch benannte Aufsicht + Compliance, als PR/Merge dokumentiert |
| **1 – Ein Person, manuell** | E0-Prompt minimal; nur lesende Tools + Auftrag-Tool; Smoke-Tests text-only, dann erster echter Anruf; Review jedes Anrufs von Hand | 3 saubere Anrufe, Review-Vorschläge eingearbeitet |
| **2 – Stabil** | Review-Schleife automatisiert (Takt, z. B. täglich); Duplikatschutz; Modell-Pins serverseitig; Agent-Config versioniert im Repo, Änderungen per PR, Deploy per PUT; Evals nach jeder Änderung | Lernschleife läuft: Korrektur → PR → neue Version, nachweisbar |
| **3 – Team** | Agent-Config aus dem Firmen-Repo an alle verteilt (Release-Kette analog `installation/`); je Rolle eigene Konnektoren/Tools (Rechtekreise); Landkarte je Kreis | zwei Personen, getrennte Kreise, kein Marker-Leck (Prüffall wie im MVP) |
| **4 – Firma** | verwaltete Voice-Agenten (Org-Funktionen des Anbieters), Telefonie nach TKG-Klärung, AI-Act-/ISO-42001-Nachweise (L17/L18), OS-Check über Anrufe (Zähler ohne Inhalte, „ab drei gleichen Fällen“) | Inventar aktuell, Risikoregister gepflegt, Abnahme durch Aufsicht |

## 7. Risiken und offene Punkte

- **Anbieterabhängigkeit & Kosten** des Cloud-Voice-Frontends; Ausfall = kein Sprachkanal. [OFFEN: Exit/Second-Provider]
- **Sprachdaten beim Anbieter** – AVV, Serverstandort, Löschfristen, Transkript-Rückfluss für lokale
  Nachvollziehbarkeit. [OFFEN: TKG/DSGVO vor produktiv]
- **Headless-Läufe mit Auto-Approve** handeln faktisch mit den Rechten der Person – Identitäts- und
  Haftungsfrage (L1/L13-Analog) muss ein Mensch entscheiden.
- **STT-Fehler** erzeugen doppelte oder falsche Aufträge – Duplikatschutz und sprechbare Bestätigung („Meintest
  du X?“ ) sind Pflicht, nicht Kosmetik.
- **UI überschreibt Server-Konfig** (Modellwahl pro Anruf) – nach jedem App-Update Pins erneut prüfen.

## 8. Quellen und Belege

- Dieses Repo, `origin/main` @ `4dbe2d8` (2026-11-27), gelesen 2026-12-01: `README.md` (Bausteine,
  Lesereihenfolge, Lernschleife), `PRD.md` (§6 MVP, §6b MVP 2, §7 Stufen, §9 Lückenregister L1–L25),
  `AGENTS.md` (Regeln, Ampel), `installation/README.md` + `bauen.sh` + `system/tests/` (Release-Kette,
  Markerprüfung, Testbatterie), `kontext/` (index, landkarte, glossar), `ki-inventar/README.md` +
  `_rollenpruefung-vorlage.md`, `agents/pruefer.md`, `system/hooks/` + `SICHERHEIT.md`, `docs/einstieg.md`,
  `docs/szenarien.md`, `daten-bau/rechte.yaml`, `CONTRIBUTING.md`.
- Öffentliches Referenz-Setup: [enving/Koprotokoll, `docs/jarvis-voice-agent.md`](https://github.com/enving/Koprotokoll/blob/main/docs/jarvis-voice-agent.md)
  (Voice-Agent-Frontend + MCP-Backend auf dem Endgerät, Tool-Schema, Tunnel, STT-Bias, Duplikatschutz,
  Review-Schleife, offene Punkte), gelesen 2026-12-01. Verallgemeinert übernommen; keine Personennamen,
  Schlüssel oder internen URLs in diese Datei.
- Verallgemeinerungsregeln: `CONTRIBUTING.md` („Was zurück gehört / Was bei euch bleibt“) und die
  Sichtbarkeitsregeln des Betreibers (öffentliches Repo: nur Verallgemeinertes und Erfundenes; vor jedem Push
  gitleaks + private-Begriffe gegen den Diff, 0 Treffer erwartet).

*Einschätzung (mistral-large-4-0, 2026-12-01):* Die Vorlage taugt als Onboarding-Rahmen, weil ihr Steuerungsmodell
(channel-unabhängig) ist; die Voice-spezifischen Lücken aus §5.2 sollten als eigenes Kapitel mit Kennungen ins
Lückenregister und als öffentliches Beispiel-Dokument zurück in die Vorlage fließen.
