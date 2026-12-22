# Rosenweg Salz – Anleitung

Die App führt den Salzvorrat der Enthärtungsanlagen in Rosenweg 2, 4, 9 und der
Kooperation (Lager im Rosenweg 10).

## Anlieferung buchen

Lager wählen, Barcode eines Sacks scannen, Anzahl Säcke wählen, buchen.

## Sack eingefüllt

Lager wählen und den Sack scannen. Damit ist ein Sack abgebucht.

Wer nur in einem Lager buchen darf (Bewohnerinnen und Bewohner: das eigene Haus),
bekommt keine Lagerwahl und kommt direkt zum Scanner.

## Unbekannter Barcode

Ist ein Barcode noch unbekannt, erfasst die Technik ihn einmal mit Bezeichnung und
Gewicht je Sack. Wer keine Sorten erfassen darf, sieht stattdessen den Hinweis, die
Technik zu fragen, und kann einen anderen Sack scannen.

## Startseite

Auf der Startseite stehen für jedes Lager der Ort, der Bestand, die Reichweite und
„Nächster Sack etwa am …“ (wenn die API einen Termin liefert). Eine Buchung lässt
sich gleich danach rückgängig machen.

Die Mail zum Nachbestellen geht an die Technik und die Hauswart-Adressen des Lagers;
am fälligen Tag erinnert die App den Hauswart ans Einfüllen (Mail, Web-Push).
Dieselben Meldungen zeigt die App als Benachrichtigung („Salz nachbestellen“, „Nächster Sack“) –
für Hauswarte und Technik, auf Android sofort (Google FCM, sonst eigene Verbindung zum Rosenweg;
spätestens nach 15 Minuten), auch bei geschlossener App. Ist nachbestellt bzw. eingefüllt, verschwindet sie.

## Auf den geteilten Rosenweg-Telefonen

Auf den geteilten Telefonen (Anmeldung per Karte am Sperrbildschirm) zeigt die App
keinen Anmeldeschirm und kein „Abmelden“: sie arbeitet für die Person, die gerade am
Telefon angemeldet ist. Ist niemand angemeldet, steht dort „Bitte zuerst mit der
Karte anmelden“.
