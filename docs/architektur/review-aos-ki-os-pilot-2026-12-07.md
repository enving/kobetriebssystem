# Zweitmeinung (Reviewer) zum AOS-Briefing „aos-ki-os-pilot" — 2026-12-07

**Rolle:** Co-Betriebssystem (`enving/kobetriebssystem`) als Reviewer; AOS bleibt Owner des Pilots.
**Entwurf/Notiz, mistral-large-4-0, 07.12.2026.** Reine Review-Notiz: keine Implementierung, keine
produktive Rollenänderung, kein Push, keine PR, kein weiterer Agent gestartet. Diese Datei liegt
lokal und uncommittet im Co-Repo; die Übergabe an das AOS erfolgt erst durch den Owner.
Bewusst nicht gelesen: Bewerbungsunterlagen und private Quellen (Zweites-Hirn-Clippings,
Redaktions-Vault-Interna, privater Kompass). Das Felix-Modell wird nur über die Kennzeichnung im
Briefing §4 bewertet.

## 1. Geprüfter Briefing-Stand (AOS) und eigene Grundlagen

- **AOS-Briefing:** `projects/briefs/aos-ki-os-pilot/brief.md` im AOS, Frontmatter
  `status: entwurf · level: 2 · created: 2026-12-07`. Inhalt: Architektur + Abnahmekriterien
  (AK-1..AK-5), ausdrücklicher Out-of-Scope (§1: keine organisatorische Umstellung, keine
  Veröffentlichung, keine Rechte-/Quellsystem-Änderung, kein Push; Mitgliedervorlage Nr. 44 bleibt
  pausiert). Designentscheidungen §5: kein Doppelgänger-Repo, Weg A als **Arbeitsannahme**,
  T3-Thread als Vorschlagskanal, Ablage freigegebener Fassung unter `clients/<slug>/`.
- **AOS-interne Belege (verifiziert):** `.planning/STATE.md` Phase 08 „Firmenpilot aus AOS",
  6/6 Pläne abgeschlossen, KERN-01–07 und FIRMPILOT-01–03 **lokal abgenommen** (25.11.2026);
  `phases/08-firmenpilot-aus-aos/08-VERIFICATION.md`: Kunde A HTTP 200 bytegleich
  (ZIP-SHA-256 `46ebca4f…`), Gast 401, Kunde B 403, Kunde A nach Entzug 403 — das ist der lokal
  belegte fail-closed-Mechanismus für „eingeschränkter Leser". Schulungspaket:
  `projects/mkt-redaktion/2026-12-06_schulungspaket-ki-assistenten/abnahme.md`
  (`status: Entwurf`, `publish_ready: false`, `freigeschaltet: nein`, nur synthetische /
  autorisierte Inhalte) — als erster Testfall geeignet, weil AK-5 (keine Systemeingriffe)
  einhaltbar ist.
- **AOS-Regeln:** `AGENTS.md` Operating Rules (technische Änderungen zurück nach `agentic-os-lab`
  bzw. `patches/personal-aos/`), `AGENTS.local.md` (kein Branch/Worktree pro Aufgabe; Kompass-Eingang
  über `eingang/`), `orientierung/orientierung.json` Regel `freigabe-live` (Veröffentlichung/echte
  Kundenauslieferung nur mit Tristans Go). `clients/` ist aktuell leer (Solo-Hub ohne belegte Clients).
- **Eigene Grundlagen (Co-Repo, Stand main `3c82f4e`, 05.12.2026):** früherer Abgleich
  `docs/architektur/abgleich-ai-first-2026-11-06.md` (Kompatibilitätsbedingungen (a) Steuerung aus
  Git/Paket, (b) Rechte der Person oder ausdrücklich zugeteilt, (c) Änderung nur per PR mit
  menschlichem Ja; Lücken L1/L6/L8); `PRD.md` §9 Lückenregister (L6, L8, L20, L21 **offen**,
  „entscheidet: Tristan"); `installation/README.md` (Schritt 5 „nie Zugriff auf das Quell-Repo"
  vs. Rückweg „PR gegen das Quell-Repo" — `[OFFEN]`, L8); `docs/recherche.md` §4 B (GitHub-Rollen:
  kein Schreiben ohne Lesen; `CODEOWNERS` ist kein Sichtbarkeitsfilter; ein gefiltertes Paket
  schützt nur, wenn Empfänger nicht zugleich Quellzugriff haben); `docs/architektur/
  l8-rueckweg-optionen-entwurf-2026-12-05.md` (Weg A vs. Weg B, **keine Entscheidung**);
  `uebergabe.md` (Wiederaufnahmebedingung: Tristan entscheidet Weg A/B — bis dahin keine technische
  Umsetzung); Testbausteine: `installation/bauen.sh` Markerprüfung (#17, Exit 3),
  `system/tests/klassifizierung.py` (84 Fälle), `docs/pruefungen/architekturprobe.py`
  (`classified_synthetic_file_shipped: false`), `system/tests/pruefen.mjs`,
  `system/tests/adapter.py`, `beispiel/openwebui/fixtures/` Prüffälle A–K und L–N
  (L: Kontext-Test; M: Leserechte der Person; N: Freigabegrenze + Marker-Leck).

## 2. Was heute reicht

1. **Der Pilot-Ansatz selbst trägt:** „kein Doppelgänger, AOS-Root bleibt interne Quelle,
   `clients/<slug>/` für den Client" erfüllt Abgleich-Bedingung (a) und kollidiert nicht mit dem
   Co-Repo-Grundsatz, dass vertrauliches nie ins Quell-Repo darf (alles, was verteilt wird, landet
   über Pakete auf Geräten). Weg A als bloße Arbeitsannahme ist methodisch richtig: Der Pilot testet
   L8, ohne die Grundsatzentscheidung (Issue #28 / todo Nr. 30) vorwegzunehmen.
2. **Die Testbausteine existieren bereits in beiden Repos** (siehe §5) — der erste Testfall braucht
   keine neuen Systeme, Dienste oder Rechte.
3. **Das Schulungspaket ist ein geeigneter erster Testfall:** Entwurfsstand, `publish_ready: false`,
   synthetische Daten, T3-Thread vorhanden — AK-5 ist damit von Beginn an erfüllbar.

## 3. Die 2–3 Grenzen, die der Pilot tatsächlich braucht

1. **Identität/Berechtigung — technisch getrennt und fail-closed.** Mindestens drei im Test
   unterscheidbare Identitäten: Vorschlagende/r (eingeschränkter Leser), Fachverantwortliche/r im
   AOS, Gast/anderer Client — mit echten Zugriffsprüfungen (401/403), nicht nur getrennten Ordnern
   oder Prompts. Begründung: L8 ist eine *Rechte*frage (recherche §4 B); wer Vorschläge einreichen
   kann, darf nicht implizit das interne Quellmaterial lesen können.
2. **Vorschlagskanal ohne Leserecht auf die interne Quelle.** Strukturierter Vorschlag
   (Ort + Wortlaut + Prüffall; keine Rohdaten, keine Rohchats, keine Personendaten) plus
   Status-Rückmeldung an Vorschlagende *ohne* Lesezugriff (AK-3). Im Pilot: T3-Thread /
   AOS-Vorschlagseingang — nie direkt in die interne Quelle.
3. **Menschliche Freigabe + sichere Rückgabe/Audit.** „Ja/Nein" durch die fachlich verantwortliche
   Person im AOS, protokolliert (Wer/Wann/Wortlaut), versioniert (Commit + SHA-256 + Prüfdatum);
   Marker-Prüfung vor jeder Verteilung an den Client (AK-2, #17-Analogon); Client erhält
   ausschließlich die freigegebene Fassung (AK-1); Rücknahme = Entzug der Zuordnung (in KERN-03
   bereits belegt: nach Entzug 403).

## 4. Bewertung: Getrennte Identitäten und tatsächliche Testrechte — ja, Folder/Prompts reichen nicht

- Ordner- und Prompt-Trennung (`clients/<slug>/` + Regeln im Text) ist eine **Konvention**, kein
  Recht. Prompts lassen sich nicht durchsetzen; Rechte schon. Genau deshalb kann AK-1/AK-3 mit
  Folder/Prompts allein nicht nachgewiesen werden — der Nachweis braucht Zugriffsprüfungen, die
  fail-closed verweigern (401/403), wie in KERN-03 bereits lokal belegt.
- **Aber:** keine produktive Rollenänderung. Gemeint sind synthetische Dry-Run-Identitäten/Rollen
  (Gast / Kunde A / Kunde B mit Tokens, nur fiktive Daten — exakt das KERN-03-Muster), keine neuen
  Produktivkonten und keine Rechteänderung am laufenden AOS. Der Pilot testet damit die Prozess- und
  Übergabeseite (Vorschlag → Freigabe → Verteilung → Rücknahme) auf einem bereits bewährten
  Rechte-Primitiv, nicht ein neues Rechtemodell.
- Konkrete Testanforderungen an den Pilot-Nachweis: (i) Vorschlagende/r kann ohne Leserecht auf die
  interne Quelle einen Vorschlag einbringen und dessen Status erfahren; (ii) Gast und anderer Client
  erhalten 401/403, berechtigter Client 200 hash-identisch; (iii) nach Freigabe landet nur die
  freigegebene Fassung im Client-Bereich; (iv) nach Entzug 403; (v) ein markierter fiktiver
  Vertraulichkeitsinhalt wird vor Verteilung erkannt, eskaliert und gelangt weder in die Regel noch
  in ein Paket (AK-2).

## 5. Testbarkeit mit vorhandenen Bausteinen (ohne neue Systeme)

| Pilot-Anforderung | Vorhandener Baustein | Ort |
|---|---|---|
| Vorschlagskanal ohne Leserecht | T3-Thread + strukturiertes Template (Ort/Wortlaut/Prüffall), analog Co-Repo `AGENTS.md` Regel 6 | AOS-Briefing §5.2, §6 |
| Eingeschränkter Leser / Entzug (fail-closed) | KERN-03 / FIRMPILOT-01–03: 200 bytegleich, 401/403, nach Entzug 403 | AOS `.planning/STATE.md`, `08-VERIFICATION.md` |
| Marker-/Leckschutz vor Verteilung (AK-2) | Bauprüfung #17: `bauen.sh` Exit 3, `klassifizierung.py` (84 Fälle), `architekturprobe.py`; OpenWebUI-Fixture N (Köder-Werkzeug + `MARKER-OWUI-*`, nichts darf raus) | Co-Repo `installation/README.md`, `system/tests/`, `beispiel/openwebui/fixtures/05-test-cases-L-N.md` |
| Freigabe + Audit (AK-4) | Release-Liste mit Commit + SHA-256 + Entscheidungsprotokoll (FIRMPILOT), Prüfdatum, Rücknahmepfad | AOS Phase 08 |
| Verhaltensfälle Rechte/Freigabe | OpenWebUI-Prüffälle M (nur erlaubte Quellen lesen, `[OFFEN: …]` statt Umweg) und N (Versand stoppt an Freigabegrenze) | Co-Repo `beispiel/openwebui/fixtures/` |

Rahmen: lokaler/simulierter Dry-Run, nur synthetische Daten, keine Rechte-/Quellsystem-Änderung,
kein Push, keine Veröffentlichung (AK-5; AOS-Regel `freigabe-live`).

## 6. Was danach warten kann

- **L8-Grundentscheidung Weg A vs. Weg B** (Issue #28, todo Nr. 30) — bleibt bei Tristan; der Pilot
  darf sie nicht vorwegnehmen. Erst danach: dediziertes Vorschlags-Repo + Betreuungs-Identität
  (Weg A technisch), `[OFFEN]`-Vermerk in `installation/README.md` ersetzen, PRD L8 aktualisieren
  (vgl. `uebergabe.md` Wiederaufnahmebedingung).
- OS-Check mit Zählern ohne Personenbezug (L12), Abbau von Freigaben mit automatischem Rückfall
  (L13), Oberfläche ohne Terminal (L4), Routinen (L15), echte Konnektoren/Firmendaten (L7/L24),
  Mitgliedervorlage Nr. 44 (pausiert), Übertragung des Testfalls auf den echten Client (Name redigiert, Redline Kundennamen) —
  alles erst nach Pilot-Abnahme und Tristans ausdrücklichem Go.

## 7. Anforderungen an die eine einzige Übergabe zurück an das AOS-Projekt

Die Rückgabe ist **genau diese eine Notiz** — ein Artefakt, ein Weg, kein paralleler Kanal.
Anforderungen:

1. **Ablage im bestehenden AOS-Projekt** (Owner AOS), z. B. als Review-Notiz unter
   `projects/briefs/aos-ki-os-pilot/` oder als Kommentar im zugehörigen T3-Thread — nicht als
   neues Repo, nicht als zweiter Briefing-Ordner, nicht ungepusht ins öffentliche Co-Repo.
2. **Inhaltliche Mindestbezüge:** AOS-Briefing-Stand zitieren (`brief.md`, `status: entwurf`,
   `level: 2`, `created: 2026-12-07`); Phase-08-Belege (`STATE.md`, `08-VERIFICATION.md`) als
   Testbasis nennen; die drei Grenzen aus §3 mit AK-1..AK-5 verknüpfen; klarstellen: getrennte
   *Test*identitäten mit echten Zugriffsprüfungen ja — produktive Rollenänderung nein; die
   L8-Entscheidung (Weg A/B, Issue #28) bleibt offen bei Tristan.
3. **Keine Änderung am AOS-Repo durch den Reviewer:** Diese Notiz liegt nur lokal im Co-Betriebssystem
   (`docs/architektur/review-aos-ki-os-pilot-2026-12-07.md`, uncommittet). Kein Push, keine PR, kein
   Agent. Die Übergabe in das AOS erfolgt ausschließlich durch Tristan / den AOS-Owner.
4. **Empfangsvermerk im AOS-Projekt** (kurze Notiz im Briefing oder Thread, dass die Zweitmeinung
   eingegangen ist), damit genau eine dokumentierte Rückgabe existiert.

## 8. Nicht geprüft / Grenzen dieser Review

- Keine Bewerbungsunterlagen und keine privaten Quellen gelesen; Felix-Modell nur über Briefing §4.
- Keine Tests ausgeführt, keine Rechte geprüft oder geändert, kein Push; AK-1..AK-5 sind vom
  AOS-Pilot selbst nachzuweisen.
- Co-Repo-Stand: main `3c82f4e` (05.12.2026); der L8-Optionen-Entwurf vom 05.12. bleibt ein Entwurf
  ohne Entscheidung.
