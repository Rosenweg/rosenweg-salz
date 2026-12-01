# Rosenweg Salz – Für Entwickler

## Server

Rosenweg-API `/api/salz` (Repo Rosenweg/Website, `api/routes/salz.js`,
Beschreibung in `docs/salzvorrat.md`). Dort werden auch die Reichweite und der
nächste Sack gerechnet; die Mail zum Nachbestellen geht an die Technik und die
Hauswart-Adressen des Lagers, am fälligen Tag erinnert sie den Hauswart ans
Einfüllen (Mail, Web-Push).

## Aufbau

- `lib/salz/`: Datenmodell und API (`SalzApi` über `RosenwegApi` aus rosenweg_basis)
- `lib/oberflaeche/`: Startseite, Buchungsablauf, Scanner (mobile_scanner)
- Anmeldung, API-Client, Thema und Rahmen liefert **rosenweg_basis**
  (privates Repo Rosenweg/rosenweg-basis, git-Abhängigkeit mit festem Tag in `pubspec.yaml`).
  Die App meldet sich mit dem Authentik-Client `rosenweg-apps` an; die Rücksprungadresse ist
  `ch.rosenweg4303.salz:/anmeldung` und muss in Authentik als „Strikt“ eingetragen sein.
- Logo: aus dem Logo-Baukasten der Basis (Turm, Weg und Rose, dazu die Plakette mit dem
  Salzsack, Zeichen `werkzeug/logo/zeichen/salz.svg` der Basis; Grund Bewohner-Rot):
  `sh assets/logo/erzeugen.sh [../rosenweg-basis]`

## Entwickeln

Gegen die Basis im Nachbarordner `../rosenweg-basis` statt gegen den Tag
entwickeln: `pubspec_overrides.yaml` anlegen (steht in `.gitignore`):

    dependency_overrides:
      rosenweg_basis:
        path: ../rosenweg-basis

Dann schreibt `flutter pub get` den path-Eintrag in `pubspec.lock`. So nicht
einchecken (die CI bricht dann ab): vor dem Commit `git checkout pubspec.lock`,
oder bei einer neuen Basis-Version den Tag in `pubspec.yaml` erhöhen,
`pubspec_overrides.yaml` kurz wegnehmen und `flutter pub get` laufen lassen.

    flutter analyze
    flutter test
    flutter test test/bildschirmfotos_test.dart --dart-define=BILDSCHIRMFOTOS=$PWD/build/bildschirmfotos
    flutter build apk --debug

## Bau auf GitHub

`.github/workflows/app.yml` (gemeinsamer Workflow aus rosenweg-basis) läuft auf einem GitHub-Runner
(`ubuntu-latest`, nie auf einem eigenen): bei jedem Push auf `main` und jedem PR
`flutter analyze`, `flutter test` und eine Release-APK. Die APK hängt als
Artefakt am Lauf (Actions → Lauf → Artifacts). Hebt ein Merge auf `main` die
`version` in `pubspec.yaml` an (z. B. `1.0.0+1`), legt der Workflow selbst den
Tag `v<version>` und ein GitHub-Release mit der APK an; von Hand taggen ist
nicht nötig.
Mit dem Rosenweg-Signierschlüssel geht die APK dabei auch an
**www.rosenweg4303.ch/apps** (Anmeldung per GitHub-OIDC, kein Geheimnis; Weg in
Rosenweg/Website, `pbx/README.md`). Ein Debug-Bau bleibt nur im GitHub-Release.

Flutter, JDK und Android-Kommandozeilenwerkzeuge kommen als feste Versionen
mit Prüfsumme, zwischen Läufen im `actions/cache`. Die Basis ist öffentlich,
`pub get` holt sie ohne Token. Signiert wird nur bei Push auf `main` oder Tag
`v*`, ein PR baut immer mit dem Debug-Schlüssel.

Secrets (Settings → Secrets and variables → Actions):

| Secret | Wozu |
|---|---|
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | Rosenweg-Signierschlüssel (optional). Fehlen sie, ist die APK mit dem Debug-Schlüssel signiert und heisst `…-debug-signiert.apk`. |

## Geteilte Rosenweg-Telefone

Auf den geteilten Telefonen (mit Rosenweg Gerät, Anmeldung per Karte am
Sperrbildschirm) zeigt die App keinen Anmeldeschirm und kein „Abmelden“: sie
arbeitet für die Person, die gerade am Telefon angemeldet ist. Jede Anfrage
geht über Rosenweg Gerät und die Telefonanlage an `/api/salz/…`
(rosenweg-basis, `docs/geteilte-telefone.md`); die App sieht kein Token. Ist
niemand angemeldet, steht dort „Bitte zuerst mit der Karte anmelden“.

Voraussetzungen:

- **Rosenweg-Signatur.** Rosenweg Gerät gibt die Anfragen nur an Apps mit
  seiner Signatur weiter (`ch.rosenweg4303.permission.ANLAGE`, signature). Ein
  Debug-Bau bekommt „Rosenweg Gerät verweigert den Zugriff (andere
  Signatur?)“. Also die vier `ANDROID_*`-Secrets oben setzen.
- **Rosenweg Gerät ab v236** (`portal_anfrage`) und die PBX-API mit
  `POST /api/telefon/portal` (Rosenweg/Website, `pbx/README.md`).
- **Katalog** der geteilten Telefone: Eintrag `ch.rosenweg4303.salz` auf
  rosenweg4303.ch/smartphones mit den Gruppen, die die App sehen. Danach
  bringt jeder Release-Tag die APK auch dorthin.
