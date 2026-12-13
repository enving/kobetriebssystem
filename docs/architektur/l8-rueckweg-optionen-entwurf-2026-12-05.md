# L8 — Rückweg ohne Lesezugriff aufs Quell-Repo: Optionen zu Issue #28 (Entwurf)

**Entwurf, mistral-large-4-0, 2026-12-05. Keine Entscheidung — entscheiden tut Tristan (PRD L8).**
Lokaler Entwurf zu [Issue #28](https://github.com/enving/kobetriebssystem/issues/28); kein Issue-Kommentar,
kein Push, keine Änderung an bestehenden Dateien. Alle Angaben verallgemeinert; die öffentliche Vorlage
macht den Punkt latent, scharf wird er in der privaten Firmen-Kopie.

## Sachstand (Belege)

- `installation/README.md`: Schritt 5 der Release-Kette — „Mitarbeitende brauchen nie Zugriff auf das
  Quell-Repo"; Abschnitt „Rückweg (Lernschleife)" — bei „Ja" erzeugt der Agent „einen PR gegen das
  **Quell-Repo**". Der Widerspruch ist dort als `[OFFEN: …]` markiert und auf PRD L8 verwiesen.
- `README.md` (Ablauf Lernschleife): „ja → Pull Request ans Repo"; `AGENTS.md` Regel 6: „Erst nach Ja
  ändern, als PR". Der PR-Rückweg ist an drei Stellen verankert, nicht nur in der Installation.
- `docs/recherche.md` §4 B: GitHub-Repository-Rollen kennen kein Schreiben ohne Lesen; `CODEOWNERS` ist
  kein Sichtbarkeitsfilter; ein gefiltertes Paket schützt nur, wenn Empfänger nicht zugleich auf das
  vollständige Quellrepo zugreifen können.
- `PRD.md` L8: Status „offen", „entscheidet: Tristan". Issue #28 endet mit „Entscheidet ein Mensch."
- Zusatzbefund (Issue-Kommentar 27.11.2026): Alles im Quell-Repo landet über das gebaute Plugin
  (`ko-basis` geht an alle Geräte). Vertrauliches darf daher unabhängig von L8 nie ins Quell-Repo
  gelangen; der Schutz verschiebt sich auf „Nicht-Hineinlassen" (Marker-Prüfung beim Bau, #17).

## Weg A — eigener Eingang ohne Leserecht, PR durch eine Betreuungs-Identität

Vorschläge laufen über einen separaten Eingang, der kein Leserecht auf das Quell-Repo erfordert
(eigenes privates Vorschlags-Repo nur mit Issues; oder Formular; oder Chat). Eine dedizierte
Betreuungs-Identität (z. B. GitHub App mit PR-Recht ausschließlich auf dem Quell-Repo) übersetzt den
Vorschlag nach menschlichem „Ja" in einen PR im Quell-Repo. Vorschlag = Ort, Wortlaut, Prüffall; keine
Rohdaten, keine Rohchats, keine Personendaten.

| Vorteile | Nachteile |
|---|---|
| Quell-Repo bleibt lesbar beschränkt auf OS-Betreuung; §4 B wird technisch statt nur prozessual erfüllt | zusätzliches Repo, das betrieben und berechtigt werden muss |
| gefilterte Pakete behalten ihre Schutzwirkung | eigene Bot-Identität: Einrichtung, Rechte-Scoping, Missbrauchs-/Leak-Pfad prüfen |
| Vorschlagende können ihren Beitrag einreichen, ohne den gesamten Quellstand zu sehen | Übersetzungs-Schritt: Vorschlag → PR kann verzerren; Original-Wortlaut muss erhalten bleiben |
| PR-Review im Quell-Repo bleibt der Freigabeort (bestehender Ablauf, AGENTS.md Regel 6) | Status-Rückmeldung an Vorschlagende ohne Leserecht lösen (Benachrichtigung/E-Mail) |

Offene Unterpunkte bei Weg A: Wo liegt der Eingang (Vorschlags-Repo nur mit Issues vs. Formular vs.
Chat)? Welche Identität erstellt den PR, und wie wird ihr Recht auf genau das Quell-Repo beschränkt?
Wie erfährt die Person den PR-Stand ohne Leserecht? Dürfen Vorschläge vertrauliche Bezüge enthalten
(heute: nein)? Was passiert mit Vorschlägen, die den Marker-Scan (#17) nicht bestehen?

## Weg B — bewusst Leserecht für alle, die PRs stellen dürfen

Akzeptiert, dass jeder PR-Steller das Quell-Repo lesen kann, und zieht die Konsequenz: keine
vertraulichen Inhalte mehr im Quell-Repo; Abteilungs-Inhalte (`ko-<abteilung>`) in getrennte Repos
auslagern, aus denen eigene Pakete gebaut werden. Der Marker-Scan beim Bau (#17) bleibt als
technische zweite Linie.

| Vorteile | Nachteile |
|---|---|
| kein zusätzliches Repo, keine Bot-Identität, kein Übersetzungs-Schritt | gefilterte Pakete verlieren ihre Schutzwirkung, sobald eine Person PRs stellen kann (§4 B) |
| einfachster möglicher Rückweg: PR direkt aus dem Gerät | Schutz verlagert sich vollständig auf „Nicht-Hineinlassen" — ein Scan, kein Recht |
| transparent für alle Beteiligten | in der privaten Firmen-Kopie: vertrauliche Firmeninhalte dürfen nie ins Quell-Repo; bei Weg B müsste die Firmen-Kopie ganz ohne Quell-Repo-Zugriff für Mitarbeitende auskommen oder die Inhalte müssten in getrennte Repos — sonst ist der Verstoß vorprogrammiert |
| geringerer Betriebsaufwand | höheres Risiko durch menschliches Versehen: ein vertraulicher Inhalt im Repo landet über `ko-basis` auf allen Geräten |

## Vergleich

| Kriterium | Weg A (Vorschlags-Repo + Bot) | Weg B (Leserecht für alle) |
|---|---|---|
| Technische Durchsetzung „kein Lesen" | ja, über getrennte Rechte | nein, bewusst aufgegeben |
| Schutz vertraulicher Inhalte | Rechte + Paket-Filter greifen beide | nur Scan-Regel (#17) |
| Betriebsaufwand | +1 Repo, +1 Identität, +1 Übersetzungsschritt | minimal |
| Nachvollziehbarkeit für Vorschlagende | über Benachrichtigung | direkt im Repo |
| Risiko bei Fehlbedienung | begrenzt auf Vorschlags-Repo | Quell-Repo auf allen Geräten verteilt |

## Randbedingungen (unabhängig von der Wahl)

- Ein gefiltertes Paket allein schützt nie, solange Empfänger auf das Quell-Repo zugreifen können
  (recherche §4 B) — Paket-Filter ist keine Option statt A oder B.
- `CODEOWNERS` trennt Review-Pflicht, nicht Sichtbarkeit (recherche §4 B).
- Vertrauliches gehört nie ins Quell-Repo, weil `ko-basis` an alle Geräte geht (unabhängig von L8).

## Offene Fragen (Entscheidung: Tristan)

1. Weg A oder Weg B?
2. Bei Weg A: Eingang (Vorschlags-Repo nur mit Issues / Formular / Chat), Bot-Identität und deren
   Rechte-Scope, Status-Benachrichtigung ohne Leserecht.
3. Bei Weg B: Konsequenz für die private Firmen-Kopie und für Abteilungs-Repos festhalten.

## Nächste Schritte nach der Entscheidung (als PR, Freigabe Tristan)

1. `[OFFEN]`-Vermerk in `installation/README.md` („Rückweg (Lernschleife)") durch den beschlossenen
   Weg ersetzen.
2. PRD L8 aktualisieren (Status, Umgehung, Entscheider).
3. Ggf. README-Flowchart und Architektur-Skizzen (v2–v4 zeichnen bereits einen Pflege-Bot, der nur
   ins OS-Repo schreibt) auf den beschlossenen Weg prüfen.
