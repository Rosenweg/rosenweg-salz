// SPDX-License-Identifier: GPL-3.0-or-later
/// Abfrage fuer Benachrichtigungen: was der Server per Mail meldet (Vorrat
/// knapp, naechster Sack faellig; Website api/routes/salz.js), zeigt die App
/// als Benachrichtigung.
///
/// Android: sofort nach einer Push-Meldung (FCM, sonst eigene Verbindung;
/// main.dart, Arten `vorrat-knapp` und `einfuellen`) und etwa alle 15 Minuten
/// im Hintergrund; iOS wann iOS will; am Computer solange die App laeuft.
library;

import 'package:rosenweg_basis/rosenweg_basis.dart';

import 'salz/modell.dart';
import 'salz/salz_api.dart';

/// Schluessel der gemerkten Liste ([Neuigkeiten]).
const salzMeldungenSchluessel = 'salz-meldungen';

/// Android-Kanal der Benachrichtigungen.
const salzKanal = 'salzvorrat';

/// Benachrichtigungs-Nummer je Meldung (gleiche Nummer ersetzt die fruehere).
int benachrichtigungFuer(String schluessel) => Benachrichtigung.idFuer('salz-$schluessel');

/// Eine Meldung zu einem Lager. [stand] aendert sich, wenn der Server neu
/// meldet (Erinnerung, neue Faelligkeit) – dann kommt die Benachrichtigung nochmals.
class SalzMeldung {
  const SalzMeldung({required this.schluessel, required this.stand, required this.titel, required this.text});
  final String schluessel;
  final String stand;
  final String titel;
  final String text;
}

/// Wer Meldungen bekommt: dieselben wie die Mail des Servers – Hauswarte und
/// Technik/Praesident (`darf_sorten_erfassen` bzw. `darf_einstellen` in
/// /api/salz/ich). Bewohner buchen nur und bekommen nichts.
bool bekommtMeldungen(Ich ich) => ich.darfSortenErfassen || ich.darfEinstellen;

/// Was gerade gemeldet ist – nur, was der Server selbst gemeldet hat
/// (`meldung_seit` bzw. `einfuellen_gemeldet_fuer`), damit Mail, Push und
/// Benachrichtigung zusammenpassen.
List<SalzMeldung> salzMeldungen(List<Lager> lager, {DateTime? heute}) {
  final aus = <SalzMeldung>[];
  for (final l in lager) {
    final seit = l.meldungSeit;
    if (l.knapp && seit != null) {
      aus.add(SalzMeldung(
        schluessel: 'knapp-${l.id}',
        stand: (l.meldungZuletzt ?? seit).toUtc().toIso8601String(),
        titel: 'Salz nachbestellen – ${l.name}',
        text: l.modus == 'reichweite' ? 'Noch ${l.saeckeText}, ${l.reichweiteText}.' : 'Noch ${l.saeckeText} im Lager.',
      ));
    }
    final faellig = l.naechsterSack;
    if (faellig != null && l.einfuellenGemeldetFuer == faellig) {
      final ort = l.ort;
      aus.add(SalzMeldung(
        schluessel: 'sack-${l.id}',
        stand: '${faellig.year}-${faellig.month}-${faellig.day}',
        titel: 'Nächster Sack Salz – ${l.name}',
        text: '${l.naechsterSackText(heute: heute)}${ort == null || ort.isEmpty ? '' : ' ($ort)'}.',
      ));
    }
  }
  return aus;
}

/// Die Abfrage im Hintergrund (main.dart).
Future<void> salzAbfrage(HintergrundKontext k) => lagerMelden(k.speicher, SalzApi(k.sitzung.api));

/// Holt den Stand und meldet ihn. Am Computer ruft die laufende App das nach
/// dem Laden der Uebersicht (dort gibt es keine Abfrage des Systems).
Future<void> lagerMelden(AppSpeicher speicher, SalzQuelle quelle, {Ich? ich, List<Lager>? lager}) async {
  final wer = ich ?? await quelle.ich();
  final liste = !wer.darfBuchen || !bekommtMeldungen(wer) ? const <Lager>[] : (lager ?? await quelle.lager());
  await meldungenZeigen(speicher, salzMeldungen(liste));
}

/// Vergleicht [meldungen] mit dem gemerkten Stand in [speicher], benachrichtigt
/// bei Neuem und raeumt Erledigtes weg (nachbestellt, eingefuellt). Beim
/// allerersten Lauf merkt sie sich nur den Stand.
Future<void> meldungenZeigen(AppSpeicher speicher, List<SalzMeldung> meldungen) async {
  final vorher = await speicher.lesen('neuigkeiten:$salzMeldungenSchluessel');
  final bekannt = vorher is Map ? vorher.keys.map((x) => '$x').toSet() : const <String>{};
  final neu = await Neuigkeiten(speicher, salzMeldungenSchluessel).vergleichen({for (final m in meldungen) m.schluessel: m.stand});
  for (final m in meldungen) {
    if (!neu.contains(m.schluessel)) continue;
    await Benachrichtigung.zeigen(id: benachrichtigungFuer(m.schluessel), titel: m.titel, text: m.text, kanal: salzKanal);
  }
  final jetzt = {for (final m in meldungen) m.schluessel};
  for (final s in bekannt.difference(jetzt)) {
    await Benachrichtigung.entfernen(benachrichtigungFuer(s));
  }
}
