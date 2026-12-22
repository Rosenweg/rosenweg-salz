// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:rosenweg_basis/rosenweg_basis.dart';

import 'abfrage.dart';
import 'oberflaeche/salz_haupt.dart';
import 'oberflaeche/scanner_seite.dart';
import 'oberflaeche/umgebung.dart';
import 'salz/salz_api.dart';
import 'salz_app.dart';

/// Abfrage im Hintergrund (Android WorkManager, iOS BGAppRefreshTask): eigener
/// Isolate, meldet still mit der bestehenden Anmeldung an. Zeigt "Salz
/// nachbestellen" und "Nächster Sack".
@pragma('vm:entry-point')
void hintergrund() => HintergrundAbfrage.ausfuehren(salzApp, salzAbfrage);

/// push: Meldungen ueber FCM, sonst eigene Verbindung (rosenweg_basis
/// docs/push.md). Der Server meldet "Vorrat knapp" und "naechster Sack"
/// (`art: vorrat-knapp`, `einfuellen`); die Meldung stoesst [salzAbfrage]
/// sofort an, bei offener App laedt die Uebersicht neu ([neueDaten]). Ohne
/// beides bleibt die Abfrage alle 15 Minuten.
///
/// Die Abfrage meldet erst [SalzHaupt] beim System an (nach der Anmeldung,
/// nur wer Meldungen bekommt); "Abmelden" meldet sie wieder ab.
void main() => rosenwegStarten(
      salzApp,
      (sitzung) => SalzHaupt(
        umgebung: Umgebung(
          quelle: SalzApi(sitzung.api),
          scannen: scannerOeffnen,
          abmelden: sitzung.abmelden,
          darfAbmelden: !sitzung.geteiltesTelefon,
          sitzung: sitzung,
          hintergrund: () => HintergrundAbfrage.anmelden(salzApp, hintergrund),
        ),
      ),
      push: RosenwegPush(beiNachricht: (_) => neueDaten.value++),
    );
