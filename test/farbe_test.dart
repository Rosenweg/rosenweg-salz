// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_test/flutter_test.dart';
import 'package:rosenweg_basis/rosenweg_basis.dart';
import 'package:rosenweg_salz/salz_app.dart';

Rechte _r(List<String> g) => Rechte.ausAuthMe({
      'user': {'groups': g, 'permissions': <String, String>{}},
    });

void main() {
  test('Technik und Praesident gruen, Ausschuss/Verwaltung/Bewohner bleiben rot', () {
    expect(gruppeAusRechten(salzApp, _r(['technik'])), RosenwegGruppe.technik);
    expect(gruppeAusRechten(salzApp, _r(['praesident'])), RosenwegGruppe.technik);
    final admin = Rechte.ausAuthMe({
      'user': {'groups': <String>[], 'permissions': <String, String>{}, 'role': 'admin', 'isAdmin': true},
    });
    expect(gruppeAusRechten(salzApp, admin), RosenwegGruppe.technik);
    expect(gruppeAusRechten(salzApp, _r(['stweg3-ausschuss'])), RosenwegGruppe.bewohner);
    expect(gruppeAusRechten(salzApp, _r(['verwaltung'])), RosenwegGruppe.bewohner);
    expect(gruppeAusRechten(salzApp, _r(['r9-bewohner'])), RosenwegGruppe.bewohner);
  });

  test('Hauswart (blau) kommt nur vom Pruefer', () {
    expect(salzApp.farbPruefer, isNotNull);
    expect(salzApp.farbNurPruefer, isTrue);
    expect(salzApp.farbGruppen, contains(RosenwegGruppe.verwaltung));
  });
}
