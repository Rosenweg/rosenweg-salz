// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:rosenweg_basis/rosenweg_basis.dart';

import 'salz/salz_api.dart';

/// Angaben der App fuer rosenweg_basis. kennung = applicationId = Schema des
/// Ruecksprungs (ch.rosenweg4303.salz:/anmeldung, in Authentik eintragen).
const salzApp = RosenwegApp(
  kennung: 'ch.rosenweg4303.salz',
  name: 'Rosenweg Salz',
  ordner: 'rosenweg-salz',
  beschreibung: 'Salzvorrat der Enthärtungsanlagen: Anlieferung und eingefüllte Säcke buchen.',
  logo: AssetImage('assets/logo/rosenweg-salz-512.png'),
  // Anmeldeschirm in der Gruppenfarbe (rosenweg_basis 0.6.1), wie das Logo
  gruppe: RosenwegGruppe.bewohner,
  // Farbe nach freigeschalteter Funktion (rosenweg-basis docs/gruppenfarbe.md): Technik/Praesident: alle Lager, neue Sorten erfassen
  // Technik/Praesident/Admin gruen (aus den Rechten); blau nur, wer alle Lager
  // und neue Sorten erfassen darf, ohne Technik zu sein (Hauswart, SALZ_GRUPPEN
  // des Servers): das steht nur in /api/salz/ich. Ausschuss/Verwaltung bleiben rot.
  farbGruppen: {RosenwegGruppe.technik, RosenwegGruppe.verwaltung},
  farbNurPruefer: true,
  farbPruefer: salzFarbe,
);

/// Farbe nach `/api/salz/ich`: darf_sorten_erfassen = Hauswart u. a. = blau.
Future<RosenwegGruppe?> salzFarbe(RosenwegSitzung sitzung) async {
  final ich = await SalzApi(sitzung.api).ich();
  return ich.darfSortenErfassen ? RosenwegGruppe.verwaltung : null;
}

/// Zaehlt Push-Meldungen bei offener App (main.dart, `RosenwegPush.beiNachricht`):
/// die Startseite laedt dann neu.
final neueDaten = ValueNotifier<int>(0);
