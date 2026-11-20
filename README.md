# Delegations-Check live

Interaktives Tool zum Maturitätsmodell Delegation (V0.2) der Lerngruppe 2, CAS Führungskompetenz entwickeln, FHNW.

- Live: https://delegation.wollebservices.ch/ (nur mit Link erreichbar, nicht in Suchmaschinen)
- Tests und Veröffentlichungen: Reiter «Actions» in diesem Repository

Das ganze Tool steckt in `dist/index.html`. Eingaben werden nur im Browser der Nutzenden gespeichert (`localStorage`), es gibt keinen Server-Teil und keine Statistik.

## Änderungen

1. Neuen Branch anlegen (`claude/…` oder `codex/…`), nicht direkt auf `main` arbeiten.
2. Pull Request auf `main` öffnen. Die Tests (`scripts/browser.spec.cjs`, iPhone-Grösse in WebKit und Desktop in Chromium) prüfen, dass die Seite lädt, rechnet und die Quellen öffnet.
3. Sind die Tests grün, wird der PR automatisch gemergt und auf cyon veröffentlicht: bisherigen Stand sichern, `dist/` übertragen, Live-Test. Schlägt der Live-Test fehl, wird der vorherige Stand automatisch wiederhergestellt.
4. Manueller Rollback: Actions → «Tests und Veröffentlichung» → Run workflow, im Feld `version` einen `deploy-…`-Tag angeben.

Lokale Vorschau: `python3 -m http.server 8765 --directory dist`

## Hosting

- cyon, Webordner `/home/wandertl/public_html/delegation/`, Sicherungen in `/home/wandertl/delegation-backups/` (werden nicht automatisch gelöscht).
- Der SSH-Schlüssel liegt nur im Secret `CYON_SSH_PRIVATE_KEY`, nie im Repository.
- Sicherheits-Header und Sperre für Suchmaschinen in `dist/.htaccess`. Extern geladen werden nur die Schriften von Google Fonts; neue externe Quellen müssen in der Content-Security-Policy ergänzt werden.
- `live-check.yml` prüft die Seite täglich; bei einem Fehler verschickt GitHub ein Mail.
