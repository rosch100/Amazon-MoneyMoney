# Amazon Bestellungen 2.21

Unsignierte aktuelle Version: Gutschriften auf Firmenkonten werden brutto
und mit dem Produkttext gebucht.

## Änderungen

- MWSt bei Gutschriften: Auf Geschäftskonto-Seiten steht die Zeile
  „Summe der Erstattung“ netto, während Artikelpreise und Gesamtsumme
  brutto sind (Beispiel Bestellung 303-7172429-9548350: Kauf −15,09 €,
  Erstattung laut Seite 12,68 € netto). Bisher wurde der Nettobetrag
  unverändert gebucht, sodass Kauf und Gutschrift nicht gleich hoch
  waren. Jetzt wird die Erstattung nur dann um den gesetzlichen
  MwSt-Satz (19 % oder 7 %) auf brutto hochgerechnet, wenn der
  hochgerechnete Betrag centgenau dem Wert der zurückgegebenen Artikel
  oder der Bestellsumme entspricht. Bereits brutto ausgewiesene
  Erstattungen (zum Beispiel mit einbehaltenen Rücksendekosten) bleiben
  unverändert.
- Gutschrift-Text: Erstattungen zeigen jetzt denselben Buchungstext wie
  der Kauf (Produkttitel der zurückgegebenen Artikel), statt „Erstattung
  für Bestellung …“ mit der Bestellnummer. Die Bestellnummer bleibt in
  der Referenz der Buchung erhalten. Nur wenn sich die zurückgegebenen
  Artikel nicht zuordnen lassen (mehrere Artikel ohne Rückgabekennzeichen),
  bleibt es bei der bisherigen Bezeichnung mit Bestellnummer.

## Testhinweise

1. MoneyMoney-**Beta**, Signaturprüfung für unsignierte Erweiterungen aus.
2. `amazon-bestellungen.lua` 2.21 verlinken (`./link_ext.sh`) oder aus
   dem Release kopieren.
3. Bereits gebuchte falsche Gutschriften korrigiert die Erweiterung nicht
   von selbst (das wäre eine Doppelbuchung). Betroffene Kauf- und
   Erstattungsbuchungen in MoneyMoney löschen, `resetCache` in den
   Kontonotizen auf einen neuen Wert setzen und die Historie neu
   einlesen (siehe Kontonotizen in der README).
4. Erwartung am Beispiel 303-7172429-9548350: Kauf −15,09 € und
   Gutschrift +15,09 €, beide mit dem Produkttitel als Text. Mit
   Standardeinstellungen (`keepStorno=false`) erscheint eine vollständig
   zurückgegebene Bestellung gar nicht mehr (Kauf und Erstattung heben
   sich auf); ein einbehaltener Rücksendebetrag bleibt als
   „Rücksendekosten“ sichtbar.
