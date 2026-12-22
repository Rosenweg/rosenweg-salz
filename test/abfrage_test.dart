// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_test/flutter_test.dart';
import 'package:rosenweg_basis/rosenweg_basis.dart';
import 'package:rosenweg_salz/abfrage.dart';
import 'package:rosenweg_salz/salz/modell.dart';

import 'salz_api_test.dart' show lagerJson;

Lager lager(Map<String, Object?> mehr) => Lager.ausJson({...lagerJson, ...mehr});
final hauswart = Ich(name: 'H', darfBuchen: true, darfEinstellen: false, darfSortenErfassen: true, lagerIds: const [3]);
final bewohner = Ich(name: 'B', darfBuchen: true, darfEinstellen: false, lagerIds: const [3]);

void main() {
  setUpAll(() => Protokoll.nurKonsole = true);
  setUp(() => Benachrichtigung.attrappe = []);

  test('nur was der Server gemeldet hat', () {
    expect(salzMeldungen([lager({})]), isEmpty);
    expect(salzMeldungen([lager({'knapp': true})]), isEmpty, reason: 'knapp, aber noch nicht gemeldet');
    final m = salzMeldungen([lager({'knapp': true, 'bestand_saecke': 2, 'reichweite_wochen': 2, 'meldung_seit': '2026-12-20T08:00:00Z'})]).single;
    expect(m.schluessel, 'knapp-3');
    expect(m.titel, 'Salz nachbestellen – Rosenweg 9');
    expect(m.text, 'Noch 2 Säcke, reicht etwa 2 Wochen.');
  });

  test('naechster Sack: nur fuer die gemeldete Faelligkeit', () {
    final heute = DateTime(2026, 12, 22);
    expect(salzMeldungen([lager({'naechster_sack': '2026-12-23'})], heute: heute), isEmpty);
    expect(salzMeldungen([lager({'naechster_sack': '2027-01-20', 'einfuellen_gemeldet_fuer': '2026-12-23'})], heute: heute), isEmpty,
        reason: 'seither eingefuellt');
    final m = salzMeldungen([lager({'naechster_sack': '2026-12-23', 'einfuellen_gemeldet_fuer': '2026-12-23', 'ort': 'Keller'})], heute: heute).single;
    expect(m.schluessel, 'sack-3');
    expect(m.text, 'Nächster Sack etwa morgen (Mi, 23. Dez.) (Keller).');
  });

  test('zeigen, nichts doppelt, Erinnerung nochmals, erledigt raeumt weg', () async {
    final sp = AppSpeicher.imSpeicher();
    final knapp = {'knapp': true, 'meldung_seit': '2026-12-20T08:00:00Z', 'meldung_zuletzt': '2026-12-20T08:00:00Z'};
    await meldungenZeigen(sp, salzMeldungen([lager({})])); // erster Lauf: nur merken
    await meldungenZeigen(sp, salzMeldungen([lager(knapp)]));
    expect(Benachrichtigung.attrappe!.single.titel, 'Salz nachbestellen – Rosenweg 9');
    await meldungenZeigen(sp, salzMeldungen([lager(knapp)]));
    expect(Benachrichtigung.attrappe!.length, 1);
    Benachrichtigung.attrappe!.clear();
    await meldungenZeigen(sp, salzMeldungen([lager({...knapp, 'meldung_zuletzt': '2026-12-27T08:00:00Z'})]));
    expect(Benachrichtigung.attrappe!.length, 1, reason: 'Erinnerung des Servers');
    await meldungenZeigen(sp, salzMeldungen([lager({})]));
    expect(Benachrichtigung.attrappe, isEmpty, reason: 'nachbestellt');
  });

  test('Bewohner bekommen keine Meldungen', () {
    expect(bekommtMeldungen(hauswart), isTrue);
    expect(bekommtMeldungen(bewohner), isFalse);
  });
}
