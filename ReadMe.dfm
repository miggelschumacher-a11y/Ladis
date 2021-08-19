object ReadMeText: TReadMeText
  Left = 294
  Top = 210
  ActiveControl = Button1
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Read-Me Anzeigen (zur Info).'
  ClientHeight = 305
  ClientWidth = 426
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = True
  OnClose = FormClose
  OnCreate = FormCreate
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 8
    Top = 8
    Width = 397
    Height = 26
    Caption = 
      'Lesen Sie diesen Text bitte sorgf'#228'ltig durch. Hier stehen Hinwei' +
      'se und die neuesten '#196'nderungen dieser Programmversion. '
    WordWrap = True
  end
  object Memo1: TMemo
    Left = 9
    Top = 40
    Width = 409
    Height = 215
    Lines.Strings = (
      'Informationen zum Programmsystem ISEB - LaDIS.'
      '========================================'
      
        'Das vorliegende Programm ist f'#252'r den Einsatz in einem Windows-Sy' +
        'stem '
      
        'vorgesehen. Es l'#228'uft auf den Betriebssystemen Windows95, Windows' +
        '98 und'
      'allen Versionen von Windows-NT, 2000 und XP.'
      ''
      
        'ISEB-LaDIS ist ein Labor-Daten-Informations-System f'#252'r den Einsa' +
        'tz in'
      
        'chemischen Pr'#252'flabors. Das Programm unterst'#252'tzt den t'#228'glichen Ab' +
        'lauf von'
      
        'der Aufnahme eines Pr'#252'fauftrags zu einer Untersuchungsprobe, ers' +
        'tellt dazu'
      
        'einen internen "Laufzettel", speichert die Me'#223'werte der einzelne' +
        'n Parameter'
      'und erstellt daraus einen bewerteten Pr'#252'fbericht. '
      ''
      
        'Die vorgenommenen Untersuchungen werden f'#252'r die Fakturierung zus' +
        'ammen-'
      
        'gefa'#223't und k'#246'nnen dort in Rechnung gestellt werden. Die Rechnung' +
        'sbetr'#228'ge'
      
        'werden zur Kontrolle aus der Kombination "Kunde / Preisspalte" u' +
        'nd "Preis einer'
      'Analyse" errechnet und dargestellt.'
      ''
      
        'Zur Langzeit-Speicherung wird ein j'#228'hrliches Archiv angelegt, in' +
        ' dem '#228'ltere '
      
        'abgeschlossene Proben mit all den "damals" g'#252'ltigen Daten gespei' +
        'chert werden.'
      
        'Eine archivierte Probe kann f'#252'r Ver'#228'nderungen wieder reaktiviert' +
        ' werden.'
      ''
      ''
      
        'Das Programm ist einfach zu bedienen, l'#228'uft als echtes 32-Bit-Pr' +
        'ogramm '
      
        #228'u'#223'erst schnell, ist sehr robust und laufsicher. Bei der Program' +
        'mierung wurde '
      
        'bewu'#223't auf spezielle Funktionen des PC-Betriebssystems verzichte' +
        't, um auch '
      'auf schlecht eingerichteten Systemen stabil zu laufen.'
      ''
      
        'Die Druckfunktionen erlauben eine Vorschau auf die zu erwartende' +
        ' Drucker-'
      
        'ausgabe. Das Layout einer Seite kann vorab visuell gepr'#252'ft werde' +
        'n, um '
      'anschlie'#223'end alle oder einige spezielle Seiten auszugeben.'
      ''
      
        'Das Copyright (c) f'#252'r dieses Programm liegt ausschlie'#223'lich bei d' +
        'em Hersteller'
      ''
      'Intertek Food Service GmbH'
      'Mathias Dahlke'
      'Olof- Palme- Str. 8'
      'D-28729 Bremen'
      ''
      
        'Hier folgt eine Liste der '#196'nderungen in der jeweils aktuellen Ve' +
        'rsion:'
      ''
      
        'bis 4/2003: Viele '#196'nderungsw'#252'nsche und Anpassungen und Fehlerkor' +
        'rekturen.'
      '02.05.2003: Pr'#252'fbericht enth'#228'lt nun auch den Eintrag "Menge".'
      
        '27.05.2003: Bei der Vervielfachung einer Probe wird nun auch die' +
        ' Proben-'
      'bezeichnung gel'#246'scht.'
      '22.06.2003: Viele '#196'nderungen lt. Besprechung vom 19.06.2003:'
      
        'Bei der Vervielfachung einer Probe werden auch die Pr'#252'fauftr'#228'ge ' +
        'insgesamt '
      
        'gel'#246'scht. Texteingabe f'#252'r Sensorik m'#246'glich (Datei SENSORIK.TXT e' +
        'rstellen!).'
      
        'Nachuntersuchung ist nun ganz einfach f'#252'r abgeschlossene Proben ' +
        'm'#246'glich.'
      
        'Rechte Maustaste in Ergebnis'#252'bersicht, Auftrag hinzuf'#252'gen, ferti' +
        'g.'
      
        'Zus'#228'tzliche Zeile zur '#196'nderungs-Doku nach '#214'ffnen bei "Bemerkunge' +
        'n".'
      'Sperrvermerk im Kundensatz gibt Hinweis beim Probeneingang.'
      'Offene-Proben-Liste wird mit Probenbezeichnung dargestellt.'
      
        'Zus'#228'tzliche Beurteilungen k'#246'nnen gespeichert und abgerufen werde' +
        'n.'
      
        'Internes - Abruftexte erweitert. Mehrere PBs erfassen "gleichzei' +
        'tig" m'#246'glich.'
      
        '11.07.2003: Der Abschlu'#223' einer PI wurde aus der Probenerfassung ' +
        'in die '
      
        'Probenauswahl verlagert. Dort mit der rechten Maustaste auf die ' +
        'PI-Nummer '
      'klicken.'
      
        '17.07.2003: Pr'#252'fbericht um  (U)=Unterauftr'#228'ge bzw. (S)=Subcontra' +
        'ctor erweitert.'
      '08.01.2004: Netzwerkkollisionen beim Druckbefehl abgestellt.'
      
        '17.01.2004: Daten umgesetzt, auf 24 Pr'#252'fungen pro PI erweitert. ' +
        'DAR-Nummer'
      
        'und Logo im PDF-Pr'#252'fbericht. Akkreditiert als Zusatz (a) im Pr'#252'f' +
        'bericht.'
      
        '26.01.2004: Akkreditiert-Kennzeichen auch im anderen Programmzwe' +
        'ig auto-'
      'matisch vorbelegen, dto. Unterauftragsvergabe.'
      '15.03.2004: Statistik-Abruf um Excel-Ausgabe erweitert.'
      
        '22.03.2004: Textsuche im Archiv und in abgeschlossenen Proben ve' +
        'rbessert'
      
        '15.04.2004: Statistik-Abruf um freie Eingabe erweitert. MWSt-Kz ' +
        'im Kundensatz.'
      
        '23.04.2004: Ergebnistexte erweitert: mit rechter Maustaste komfo' +
        'rtable Eingabe.'
      
        'Analyse-Definition "Wertedarstellung 7" f'#252'r positive und negativ' +
        'e Bewertung: '
      'bis<von bedeutet "rot" bei Unterschreitung des Sollwertes, '
      'bis>=von bedeutet "rot" bei '#220'berschreitung des Sollwertes. '
      
        'Auswertungen um Kundennummer erweitert. Rabatt-Angaben im Kunden' +
        'satz.'
      
        '03.05.2004: Erweiterung der Ergebnistexte um mehr Speicherplatz.' +
        ' '#196'nderung '
      
        'der internationalen Anschriften auf L'#228'ndernamen statt K'#252'rzel. Ad' +
        'ressen werden'
      
        'jetzt nach den Vorgaben der Post anders dargestellt. USt-IdNr im' +
        ' Kundensatz'
      
        'f'#252'r die Fakturierung. Darstellung des Pr'#252'fberichtes geringf'#252'gig ' +
        'ge'#228'ndert.'
      
        '06.05.2004: Erweiterung der Analyse-Definition um Buchungskonto ' +
        'und Kosten-'
      
        'stelle als Vorbereitung zur Daten'#252'bergabe der Fakturierungsdaten' +
        '.'
      
        '12.05.2004: Buchungskonten in Struktur-Definition (Hilfsprogramm' +
        'e, System-'
      'stammdaten) eingebaut, aus Analysen wieder entfernt. '
      
        '21.05.2004: Fakturierungsdaten in der Kundenmaske auf extra Eing' +
        'abeseite'
      'verlagert und per Legitimation im Zugriff eingeschr'#228'nkt.'
      
        '09.06.2004: Ver'#228'nderungen in den Zugriffsbeschr'#228'nkungen bzgl. Fa' +
        'kturierung.'
      
        'Intern... "wenn negativ, dann..." von 10 auf 20 Zeichen pro Zeil' +
        'e erweitert.'
      'Schnellsuche nach PA-Nummern erg'#228'nzt.'
      
        '17.06.2004: Erg'#228'nzung um Notizfelder f'#252'r Probeneingang und Pr'#252'fb' +
        'erichte, '
      
        'jeweils ein Button zum Abruf der Eingaben. '#196'nderung ist legitima' +
        'tionsgesteuert.'
      
        '18.06.2004: Die Fenster erscheinen z.T. automatisch als "Nebenfe' +
        'nster".'
      
        '30.06.2004: Die Fenster erscheinen nicht bei Mehrfachproben. Nam' +
        'ensk'#252'rzel'
      'k'#246'nnen in Systemstammdaten mit vollem Namen erg'#228'nzt werden.'
      
        '06.07.2004: Kundendaten umgesetzt, Notizfeld f'#252'r Probeneingang a' +
        'uf 800 '
      'Zeichen erweitert.'
      '25.08.2004: Version 2.03 mit vielen Ver'#228'nderungen: '
      
        'bis zu 3 Kunden pro PI einzutragen, Kunden-Auftragsnummer pro PB' +
        ' eingebbar,'
      '"Unsere Kundennummer" auf alphanumerisches Feld umgesetzt, neue '
      'Verwaltung'
      
        'f'#252'r Methoden-Zusatztexte, die als Verfahren in der Analysen-Defi' +
        'nition zeilenweise'
      
        'zugeordnet werden kann, AKS-Logo vorbereitet (noch nicht aktivie' +
        'rt), Zugriffs-'
      'rechte geregelt.'
      
        '27.08.2004: Kunden-Auftragsnummer kopierbar, Rechtsklick auf Kun' +
        'denname'
      'in der Probeneingabe f'#252'r Nummern'#228'nderung und Kundenanwahl.'
      
        'Eine Analyse kann nicht doppelt in einer PI auftreten (Meldung).' +
        ' '
      
        '01.09.2004: Eingabedaten "Temperatur", "Eingang per...", "Verpac' +
        'kung" '
      
        'ver'#228'ndert. PB an mehrere Kunden werden bei PDF- und Fax-Abruf ge' +
        'trennt '
      'behandelt und mit einer weiteren Ziffer als PB... gespeichert.'
      '08.09.2004: Beurteilung l'#228#223't nur noch maximale L'#228'nge zu.'
      
        '10.09.2004: Erweiterung der Analyse-Def. um die Spalten von-gr'#252'n' +
        ', bis-gr'#252'n,'
      
        'bis-n.b. und bis-n.n. sowie Umstellung der Bewertungs- und Druck' +
        'routinen.'
      
        '16.09.2004: Herkunftsland unter Verwaltungen definierbar und in ' +
        'jeder Probe'
      'ausw'#228'hlbar. Statistische Auswertungen verwenden diese Zuordnung.'
      
        '17.09.2004: Neue Auswertung PI + gr'#252'n/gelb/rot + Herkunft + Prod' +
        'ukt.'
      
        '21.09.2004: '#196'nderung im Anmeldevorgang, falls Doppelstart, falsc' +
        'he PC-Nr'
      
        'oder "kein Zugriff" als Fehlermeldung erscheint. Eine Liste der ' +
        'aktiven PCs ist'
      'unter Hilfsprogramme abrufbar.'
      
        '30.09.2004: Beim Ausdruck eines PBs werden 3 Zeilen auf die Folg' +
        'eseite'
      #252'bernommen, falls nicht alles auf eine Seite pa'#223't.'
      
        '23.10.2004: Pestizid-Analyse hinzugef'#252'gt. Wertedarstellung=8, Te' +
        'xte '#228'hnlich'
      
        'der Pollenanalyse unter Verwaltungen hinterlegen. Pestizid-Arten' +
        ' 1 bis 9 sind'
      'Gruppenbezeichnungen und werden besonders behandelt.'
      
        '07.11.2004: In Probenauswahl liefert der Knopf "offen" eine List' +
        'e zur Ansicht.'
      
        '22.02.2005: Erweiterung der gespeicherten Daten: Analyten D/E 40' +
        ' Zeichen,'
      
        'Beurteilung in einem Pr'#252'fbericht 600 Zeichen, Wenn/Dann-Tabelle ' +
        '20 Eintr'#228'ge,'
      
        'Nachuntersuchung 5 Eintr'#228'ge. Umsetzung der Daten nach einigen Ve' +
        'rsuchen'
      'jetzt erfolgreich.'
      
        '03.03.2005: Der Proben-Begleitschein enth'#228'lt nun die neuen Wenn/' +
        'Dann-'
      'Eintr'#228'ge und die Nachuntersuchungen werden ebenso angedruckt.'
      
        '02.04.2005: Pr'#252'fberichte werden beim Drucken nicht mehr automati' +
        'sch ab-'
      
        'geschlossen. Daf'#252'r gibt es eine neue Funktion: per Scanner absch' +
        'lie'#223'en.'
      
        'Proben-Begleitscheine werden jetzt per Laborgruppe getrennt ausg' +
        'edruckt.'
      
        'S'#228'mtliche Zusatzfunktionen (Unterschriftenliste, Laborgruppendef' +
        'inition, Zuord-'
      
        'nung der Analysen zu Laborgruppen, usw.) integriert und angeschl' +
        'ossen.'
      
        '07.04.2005: Scanner-Abschlu'#223' nochmals beschleunigt, Abschlu'#223' jet' +
        'zt komplett.'
      
        '13.04.2005: Sortierung nach Laborgruppe, '#196'nderungen im Probenbeg' +
        'leitschein.'
      
        '14.04.2005: Offene-Proben-Liste mit "N" und Nachuntersuchungsdat' +
        'um.'
      'Probenbegleitschein nochmals ver'#228'ndert f'#252'r NU-Posten.'
      
        '22.04.2005: Neue Wertedarstellung f'#252'r Farbbestimmung eingebaut, ' +
        'mit auto-'
      
        'matischen Beurteilungstexten im Klartext. Texteingaben unter Ver' +
        'waltungen.'
      
        '05.05.2005: Pr'#252'fauftrag mit breiterem Textfeld f'#252'r die Analysena' +
        'rt. '#220'bernahme'
      'des n'#228'chsten Wenn/Dann-Posten '#252'berarbeitet.'
      
        '17.05.2005: "Eigene Kundennummer" im Lieferantensatz auf 16 Stel' +
        'len erweitert.'
      
        'Weiteren Sicherheitsschritt beim Abschlu'#223' einer Probe per Scanne' +
        'r eingebaut.'
      'Sensorik-Texte sind per F8 alphabetisch zu suchen.'
      
        '22.05.2005: Einige Programmfunktionen optimiert und beschleunigt' +
        '.'
      
        '23.05.2005: Probenbegleitscheine werden je Analyse einzeln mit B' +
        'arcode '
      
        'ausgedruckt, die Eingabe der Ergebnisse l'#228#223't sich mit dem Scanne' +
        'r aufrufen. '
      
        '26.05.2005: Scan-Funktion verbessert, Aufruf von PB- und PI-Eing' +
        'abe, R'#252'ck-'
      'kehr in Scan-Funktion nach dem Schlie'#223'en beider Fenster.'
      
        'Der Knopf "fertig+druck" setzt das "fertig"-H'#228'kchen, speichert d' +
        'en Inhalt ab, '
      
        'druckt den PB ohne R'#252'ckfrage aus, erstellt keine PDF mehr. Hinwe' +
        'is bei der '
      'letzten Probe, damit die PDF-Dateien nicht vergessen werden.'
      
        '10.06.2005: Die Pollenanalyse als eigenst'#228'ndigen Bereich eingeba' +
        'ut. Viele Texte'
      
        'in den Verwaltungen manuell ver'#228'nderbar, die Pollenanalyse hat e' +
        'inen fest-'
      'gelegten Aufbau (Hefe/St'#228'rke/Farbe usw.).'
      
        '14.06.2005: Legitimationen erweitert, Nur-Lese-Betrieb ist m'#246'gli' +
        'ch. '
      
        '20.06.2005: Pr'#252'fbericht ist jetzt zus'#228'tzlich im Ergebnisbereich ' +
        'abschlie'#223'bar.'
      '23.06.2005: Doppelte Vergabe von PB-Nummern abgesichert.'
      '24.06.2005: Pollenanalyse um 2.Seite mit Einzelpollen erweitert.'
      
        '06.07.2005: Statistik um zus'#228'tzliche Abfrage nach Herkunftsland ' +
        'erweitert.'
      
        '07.07.2005: Zus'#228'tzliche Statistik f'#252'r mehrere Analysen gleichzei' +
        'tig. Kunden-'
      
        'Adressfeld um eine Zeile "Zusatz 2" erweitert und im Pr'#252'fbericht' +
        ' angeschlossen.'
      
        '08.07.2005: Herkunftsland ist per Rechtsklick in der Auswahl '#228'nd' +
        'erbar.'
      
        '20.07.2005: Wiederholungen bei Sensorik-Pr'#252'fberichten unterdr'#252'ck' +
        't.'
      'Pr'#252'fbericht f'#252'r die Pollenanalyse '#252'berarbeitet.'
      
        '28.07.2005: Pollenanalyse gek'#252'rzt, jetzt sind 31 Pollenarten m'#246'g' +
        'lich (Nr.20-50)'
      
        '29.07.2005: Suchfunktion in Pollenanalyse ver'#228'ndert. Adresse zum' +
        ' 1.8. ge'#228'ndert.'
      '26.08.2005: Lesezugriffe f'#252'r Legitimation 1 eingerichtet.'
      
        '16.09.2005: Die Kundenauftragsnummer wurde auf 30 Stellen verl'#228'n' +
        'gert und wird'
      'ab sofort auch auf dem Pr'#252'fbericht angegeben.'
      
        '03.11.2005: Lagerraum in Verbindung mit Lagertemperatur und Raum' +
        'nummer'
      'erg'#228'nzt (Verwaltung, Probeneingang).'
      'Unterschriften werden nun auf PDF-Pr'#252'fberichten eingeblendet.'
      
        '10.11.2005: Proben-Eingabemaske umgestellt. Im Pollen-Pr'#252'fberich' +
        't wird die'
      
        'Beurteilung nun immer auf die Folgeseite '#252'bernommen. In der Beur' +
        'teilung k'#246'nnen'
      
        'Textbausteine z.B. per <Bl'#252'te.txt> eingebaut werden. Das spart T' +
        'ipparbeit und'
      'schafft Platz f'#252'r lange Beurteilungen.'
      
        '14.11.2005: Kunden k'#246'nnen deaktiviert werden. Automatische Funkt' +
        'ion zum '
      
        'Setzen/L'#246'schen dieses Kennzeichens per Rechtsklick in der Kunden' +
        'verwaltung.'
      
        '21.12.2005: Lesezugriffe f'#252'r Leg.1 bei "Liste einer w'#228'hlbaren An' +
        'alyse" und f'#252'r '
      'die Ergebniseingabe (zur Ansicht) eingebaut.'
      '03.01.2006: Etikettendruck ver'#228'ndert (ohne lfd.Nr, ohne PA-Nr).'
      
        '09.01.2006: Etikettendruck ver'#228'ndert. Neue M'#246'glichkeit per Scann' +
        'er in eine PI'
      
        'zu springen unter ->Proben ->weitere Funktionen ->PI per Scanner' +
        ' aufrufen.'
      
        '28.01.2006: Etikettendruck nochmals ver'#228'ndert. Probeneingabe mit' +
        ' neuer '
      'Serien-Funktion vereinfacht.'
      
        '13.02.2006: Neue Kundenliste "Preisstufe und Rabatte". Zus'#228'tzlic' +
        'he Sensorik-'
      
        'Datei eingebaut mit Werte-Kennzeichen=11. Die linke SCAN-Funktio' +
        'n kann jetzt'
      'auch Pr'#252'fberichte scannen und die zugeh'#246'rige PI '#246'ffnen. '
      
        'Zus'#228'tzliche Sicherheitsfunktion bei der Vergabe von PB-Nummern e' +
        'ingebaut.'
      
        '28.02.2006: Auswertung '#252'ber mehrere Jahre korrigiert und erweite' +
        'rt.'
      
        '18.05.2006: Fructose-Glucose-Berechnung per Formel "02" automati' +
        'siert.'
      
        'Handelsanalyse mit Formel "1" und "2" aufteilen, zwei Probenbegl' +
        'eitscheine.'
      
        'PA-Nummer auf PB und Probenbegleitschein ausgedruckt. WD-Funktio' +
        'n '
      
        'korrigiert. Pollenpr'#252'fbericht erweitert und '#252'berarbeitet (lange ' +
        'Zeilen umbrechen,'
      
        '10 Pollenarten auf 1.Seite). Texteingabe f'#252'r Pollenarten breiter' +
        ' gestaltet.'
      
        '22.05.2006: Einzelpollen um 50 Eingaben erweitert. Pr'#252'fbericht f' +
        #252'r Pollen '
      'mehrseitig angepasst.'
      
        '06.06.2006: Analysenauswertung um PI-Liste und Excel-Ausgabe erg' +
        #228'nzt.'
      
        '07.06.2006: Offene-Proben-Liste um Terminangabe erweitert. Zusam' +
        'men-'
      'fassenden Pr'#252'fbericht neu programmiert.'
      
        '05.07.2006: Die Funktion Deaktivieren/Aktivieren von Kunden durc' +
        'hsucht jetzt'
      'auch die Archive des angegebenen Zeitraums. '
      
        'Das Feld Internes/Termin wird bei neuen Proben automatisch auf "' +
        'bis... fertig" '
      
        'gesetzt. Falls kein g'#252'ltiges Datum eingetragen wird, setzt das P' +
        'rogramm den '
      'Termin automatisch auf "PI-Datum plus 5 Arbeitstage".'
      '10.07.2006: Zusammenfassenden Pr'#252'fbericht nochmals angepasst. '
      'Polleneingabe bei der Prozenterfassung wesentlich vereinfacht '
      '(Tabelleneingabe).'
      
        '11.07.2006: Auswertung "Anzahl PIs und PBs" erg'#228'nzt. Kundenfelde' +
        'r ver'#228'ndert.'
      
        'Zus'#228'tzliche Wertedarstellung "Schwermetalle" eingebaut, mit Text' +
        'en und Kenn-'
      
        'ziffer, als Vorbereitung auf vereinfachte Fakturierung (Preis pr' +
        'o Metall).'
      
        '18.07.2006: Zus'#228'tzliche Termin-Eingabe bei Pr'#252'fdatenerfassung, a' +
        'uch spezielle'
      
        'Termine per Rechtsklick in Ergebnisliste. Schnelleingabe 3T = 3 ' +
        'Tage m'#246'glich. '
      
        'Offene-Proben-Liste ver'#228'ndert, nach Eingangsdatum oder Termin so' +
        'rtierbar, jetzt'
      'auch f'#252'r gezielte Analysen selektierbar (Laborbereiche).'
      
        '19.07.2006: Gedruckte PBs werden in der Ergebnisliste gekennzeic' +
        'hnet.'
      
        '25.07.2006: Analysenstammdaten um das Feld "Maximaler Rabatt" er' +
        'weitert.'
      
        '26.07.2006: Deaktivierte Analysen in Analysenverwaltung in Unter' +
        'punkt '
      
        'verschoben. Terminanzeige auf Probenbegleitschein bei NU unterdr' +
        #252'ckt.'
      
        '02.09.2006: Analysenliste als alphabetischer Ausdruck in Verwalt' +
        'ungen abrufbar.'
      
        '11.09.2006: Wenn-Dann-Eintr'#228'ge in Tabellenform umgestellt und um' +
        ' Termin-'
      
        'Eintr'#228'ge erweitert. Auf der Ergebnisseite lassen sich die Zusatz' +
        'eingaben per F2'
      'anw'#228'hlen.'
      
        '12.09.2006: Analysenart "Gelee Royale" mit teilweise festen Eing' +
        'abefeldern '
      
        'eingebaut. Texteingaben, Auswahl, Ausdruck entsprechend erweiter' +
        't.'
      
        '25.10.2006: Eingabe von Pr'#252'fdaten wird bei nicht ausreichender L' +
        'egitimation'
      'fr'#252'hzeitig verhindert.'
      
        '28.10.2006: Eingabefeld "Notizen" in der Lieferantenverwaltung v' +
        'ergr'#246#223'ert auf'
      '800 Zeichen.'
      
        '04.11.2006: Erweiterung des Kunden-K'#252'rzels auf 30 Stellen und St' +
        'ra'#223'e auf '
      '40 Stellen.'
      
        '02.12.2006: PA-Nummer wird bereits zum Drucken des Probenbegleit' +
        'scheins '
      
        'vergeben und erscheint automatisch im Kopfteil. Schwermetalle we' +
        'rden bei der'
      
        'Erfassung einer Probe abgefragt und entsprechend auf dem Probenb' +
        'egleitschein'
      
        'angedruckt. Verarbeitung auch in der Faktu mit speziellen Preise' +
        'n als Zusatz-'
      
        'betr'#228'ge. Bis zu drei Kostenstellen in Analyse-Definition hinterl' +
        'egen, mit Gewich-'
      
        'tung. Diese wird in der '#220'bergabe der Faktu-Daten zur Fibu verwen' +
        'det (auch '
      
        'nachtr'#228'glich). Termine f'#252'r Wenn/Dann und Uhrzeiten usw. auf Prob' +
        'enbegleit-'
      
        'schein '#252'berpr'#252'ft und korrigiert. Eingaben f'#252'r Wenn/Dann vereinfa' +
        'cht.'
      
        'Vereinbarungen-Anzeigefenster kann in der Gr'#246#223'e ver'#228'ndert werden' +
        '.'
      
        '07.12.2006: Probenbegleitschein-Druck beschleunigt, Vergabe der ' +
        'Pa-Nr '
      
        #252'berarbeitet. Export von Kundenadressen an Outlook im TAB- oder ' +
        'CSV-Format.'
      
        '15.01.2007: Neue Auswertung "Welche Kunden haben diese Analyse g' +
        'ehabt?"'
      
        '18.01.2007: Vorbereitungen f'#252'r die Archivierungssoftware. Bestim' +
        'mte Doku-'
      
        'mente werden gleichzeitig mit dem Druck archiviert. Der 3. Druck' +
        'er-Eintrag in '
      
        'den Systemstammdaten ist f'#252'r den "Archivierungsdrucker" bestimmt' +
        '.'
      
        '04.02.2007: Herzlichen Gl'#252'ckwunsch zum 10-j'#228'hrigen Firmenjubil'#228'u' +
        'm !'
      
        'Pr'#252'fauftrag wird mit Barcode ausgegeben. Barcode auf Probenbegle' +
        'itschein'
      'etwas vergr'#246#223'ert wegen Archivierungssystem.'
      
        '29.03.2007: Doppelte PB-Nummer suchen und auf Null setzen (Serve' +
        'r-Problem).'
      
        '18.04.2007: Zus'#228'tzliche Auswertung: Werte einer Analysenart in E' +
        'XCEL-Datei'
      'schreiben.'
      
        '27.04.2007: Unterauftragsnehmer in Analysendefinition hinterlege' +
        'n und auf '
      
        'Probenbegleitschein ausdrucken. Auftragsbest'#228'tigung per Drucker ' +
        'und als PDF'
      
        'direkt aus der Probeneingabe heraus abrufbar. Formulardefinition' +
        ' und -einstellung'
      'in den Systemeinstellungen aus LaFaktu '#252'bernehmen. '
      
        '22.05.2007: Neue Liste in Def.-Analysenarten: Unterauftragnehmer' +
        ' + Einwaage.'
      'Termin auf Probenbegleitschein f'#252'r Sonderf'#228'lle korrigiert.'
      
        '29.05.2007: Neue Verwaltung "Sorten" eingebaut. Zus'#228'tzliches Abf' +
        'ragefeld '
      
        '"Sorte" und "best'#228'tigt" in der Probenerfassung. Die Auswertung "' +
        'Liste einer'
      'Analyse" um die Sortenauswahl erweitert. '
      
        'Liste der offenen Proben jetzt schneller per Knopf "suchen" mit ' +
        'Anfangsbuch-'
      'staben abrufbar (z.B. CAP = alle CAP-Analysen).'
      
        'Definition der Ergebnistexte kann jetzt auch alphabetisch einges' +
        'tellt werden.'
      
        'Auf dem englischen Pr'#252'fbericht werden die Werte jetzt mit Dezima' +
        'lpunkt dar-'
      'gestellt.'
      
        '23.07.2007: Unterauftragsvergabe erweitert. Dauer und Preis in E' +
        'ingabe der '
      
        'Analysenart m'#246'glich, Ausdruck in Unterauftragnehmer-Liste, Termi' +
        'n beim Hinzu-'
      
        'f'#252'gen automatisch eingerechnet, Kennzeichen "u" in der Terminspa' +
        'lte auf der'
      'Ergebnisseite.'
      
        'Anpassung der Auftragsbest'#228'tigung in deutsch und englisch vorgen' +
        'ommen.'
      
        '25.07.2007: Neue Auswertung "alle Pr'#252'fberichte eines Kunden" als' +
        ' Excel-Liste'
      'abrufbar.'
      '11.09.2007: Neue Analysenart "15 = Pollen, kurz" eingerichtet.'
      
        '24.09.2007: Neuen Speicher "Notizen" in den Analysearten eingeba' +
        'ut.'
      
        '15.11.2007: Auftragsbest'#228'tigung geringf'#252'gig angepasst. Zus'#228'tzlic' +
        'he Eingabe-'
      
        'felder in der Analysenart eingebaut: "Ben'#246'tigte Probenmenge" und' +
        ' "Preislisten-'
      
        'Kennzeichen". Kundenstamm um das Kennzeichen "vorl'#228'ufig" erweite' +
        'rt. '
      
        '17.11.2007: Neue Statistik "Analysen eines Kunden mit Rot/Gelb/G' +
        'r'#252'n".'
      
        'Zus'#228'tzliche Spalte "Termin" auf der automatischen Auftragsbest'#228't' +
        'igung.'
      
        '30.11.2007: Zus'#228'tzliche Ergebnistexte: in Verwaltungen definiere' +
        'n, bei der Pr'#252'f-'
      
        'dateneingabe ausw'#228'hlen bzw. eintragen. Wird im Pr'#252'fbericht zus'#228't' +
        'zlich ange-'
      
        'druckt und kann die bisherigen Ergebnis-Einstellungen ersetzen o' +
        'der erg'#228'nzen.'
      '06.12.2007: Auftragsbest'#228'tigung Termine f'#252'r NU+WD nachgebessert.'
      
        '30.01.2008: Textspalte in Auftragsbest'#228'tigung vergr'#246#223'ert, Fax-Nr' +
        ' eingebaut.'
      '14.02.2008: VK-Preis-2 aus Analysendefinition entfernt.'
      
        '17.02.2008: Zus'#228'tzliche Erstellung von "Additional Informations"' +
        ' als PDF zu '
      
        'den PBs, wenn in der Analysenart das entsprechende H'#228'kchen geset' +
        'zt ist.'
      
        'Unterdr'#252'ckung eines Erfassungswertes im PB, wenn die Formel in d' +
        'er Analysen-'
      
        'art den Eintrag AI enth'#228'lt. Dieser Wert wird nur im AI ausgedruc' +
        'kt.'
      
        '18.02.2008: Analog zu den Schwermetallen k'#246'nnen jetzt auch Pesti' +
        'zide und '
      
        'Mikrobiologie-Parameter eingegeben werden. In der Analysendefini' +
        'tion ist daf'#252'r'
      
        'ein zus'#228'tzliches Feld "welche Datei" vorhanden (gilt bei Werteda' +
        'rstellung=13).'
      
        'Ausdruck der Schwermetalle, Pestizide, MiBi'#39's im Pr'#252'fauftrag jet' +
        'zt auch mehrzeilig.'
      
        'Probenerfassung "weitere Serie" '#252'bernimmt auch die Schwermetall-' +
        'Auswahl.'
      
        '04.03.2008: Automatische Pr'#252'fberichterstellung als PDF-Datei (in' +
        'cl. AI-PDF) mit'
      
        'Protokollierung in Protokoll.PDF und vollautomatischer EMail-Ers' +
        'tellung. Neues'
      
        'Eingabefeld f'#252'r mehrere EMail-Adressen im Kundensatz (PDF-Pr'#252'fbe' +
        'richte).'
      
        '12.03.2008: Automatische Pr'#252'fberichte per PDF-Mailer je nach Kun' +
        'denwunsch'
      
        'per PI-PDF oder per PB-PDF. Einstellung im Kundenfeld. Komplett ' +
        #252'berarbeitet.'
      
        'Pr'#252'fberichte so weit als m'#246'glich gek'#252'rzt, um 1-seitigen Ausdruck' +
        ' zu erhalten.'
      
        '17.04.2008: Pr'#252'fberichte mit Korrektur-Kennzeichen A, B, usw. en' +
        'thalten einen '
      
        'zus'#228'tzlichen Hinweis "Dieser Pr'#252'fbericht ersetzt Pr'#252'fbericht PB.' +
        '..".'
      
        '16.05.2008: Automatikfunktion "Deaktivieren von Kunden" aktivier' +
        't die Kunden'
      'nicht mehr, auch wenn ein Kunde aktuell Proben laufen hat.'
      '17.06.2008: Neue Excel-Ausgabe mit Messwerten abrufbar.'
      
        '30.06.2008: Auftragsbest'#228'tigung ber'#252'cksichtigt auch Mehrfachkund' +
        'eneingabe.'
      '14.08.2008: Laborgruppe auf Probenbegleitschein korrigiert.'
      
        '02.09.2008: Erg'#228'nzung der Kunden-Faktudaten um einen alternative' +
        'n Text.'
      
        '08.09.2008: Erweiterung der letzten Excel-Auswertung um den Labo' +
        'rcode.'
      
        '10.12.2008: Vorbereitungen auf die Layout-'#196'nderung zum 1.1.2009 ' +
        'zum Test '
      'freigegeben.'
      
        '23.01.2009: Anpassung des Layouts beim Zusammenfassenden Bericht' +
        '.'
      
        '27.02.2009: Anpassung des Layouts zum 1.3.2009 im Pr'#252'fbericht un' +
        'd im '
      'Zusammenfassenden Bericht.'
      
        '22.03.2009: Ausgabe der Analysenarten und Kundendaten f'#252'r das ne' +
        'ue LIMS'
      'unter -->Datei abrufbar.'
      '24.04.2009: Ausgabe von Lieferanten an Sage-CL vorbereitet.'
      
        'In den Analysearten ist die Unterauftragsvergabe f'#252'r alle sichtb' +
        'ar, aber nur von'
      'zugelassenen Anwendern '#228'nderbar.'
      'Neue Auswertung f'#252'r Excel '#252'ber Schwermetalle verf'#252'gbar.'
      
        '27.05.2009: Erweiterung der Methode f'#252'r "Schwermetalle in Linden' +
        '".'
      'Lieferanten-Auswahl wird jetzt mit Nummer angezeigt.'
      
        '16.06.2009: Neue Pollenart 17 (wie 16, ohne *-Hinweis) eingerich' +
        'tet.'
      
        '30.06.2009: PB-PDFs und AI-PDFs werden ab sofort mit der PI-Numm' +
        'er vorweg'
      'im Namen gespeichert.'
      '01.08.2009: Anpassung des Hinweises auf AGB August 2009.'
      
        '04.08.2009: Erweiterung der Analysenarten um eine Biodata-Kosten' +
        'stelle und den'
      
        'Biodata-Sachkonten. Per Rechtsklick kann eine Analyse in der Erg' +
        'ebnisseite mit'
      'dem Kennzeichen "von Biodata ausgef'#252'hrt" versehen werden.'
      
        '05.08.2009: Sicherheitsprogrammierung f'#252'r "Pr'#252'fbericht f'#252'r ander' +
        'en Kunden".'
      
        '31.08.2009: Neue Analysenart "R'#252'ckst'#228'nde" eingebaut. Excel-Auswe' +
        'rtung'
      
        '"Liste einer w'#228'hlbaren Analyse"  zum leichteren Sortieren abge'#228'n' +
        'dert.'
      
        '01.09.2009: Excel-Ausgabe der Analysearten mit Unterauftragnehme' +
        'r+Einwaage.'
      
        '09.09.2009: Neuen Briefbogen ab 15.09.09 bei PDF-Ausdrucken eing' +
        'earbeitet.'
      
        '23.09.2009: '#196'nderung des Kennzeichens "Akkreditiert" pro Analyse' +
        'nmethode,'
      
        'in der Anzeige im Pr'#252'fbericht (a/na) und im Fu'#223'text des Pr'#252'fberi' +
        'chts. '#220'bernahme'
      'der Daten aus dem ehemaligen Kennzeichen in einzelne Methoden.'
      
        '28.09.2009: Neue Liste "Meldung von Probeneing'#228'ngen aus Drittsta' +
        'aten".'
      '01.10.2009: Kennzeichen (a) bei Polle3 hinzugef'#252'gt.'
      
        '21.10.2009: Polle3 ohne Leerfelder f'#252'r bestimmte Kunden (Werteda' +
        'rstellung 18).'
      '06.11.2009: Neue Anlaysenart "Flavonoide" eingebaut.'
      
        '19.01.2010: Adressenliste Word/Outlook auch f'#252'r deaktivierte Kun' +
        'den m'#246'glich.'
      '26.01.2010: Anpassung des Hinweises auf die aktuellen AGBs.'
      '12.02.2010: Neue Analysenart "Allergene" eingebaut.'
      
        '17.02.2010: Excelausgabe der Ergebnis-Definitionen und Zusatz-Er' +
        'gebnistexte.'
      '04.03.2010: Neue Analysenart "Allergene PCR" eingebaut.'
      
        '23.03.2010: Neue Definition von Paketpreisen f'#252'r Analysearten zu' +
        'r Vorbereitung'
      'f'#252'r die Fakturierung von Set-Preisen.'
      
        '12.04.2010: Neue Definition von Vermittlern und Eingabem'#246'glichke' +
        'it im Kunden-'
      'satz. Kleine Anpassungen bei den neuen Set-Preisen.'
      '08.05.2010: Neue PV-Proben: vorl'#228'ufige Proben werden gesondert '
      'aufgenommen'
      
        'und unter <PV> unter einem Kunden gezeigt. PVs k'#246'nnen zu PIs '#252'be' +
        'rnommen'
      
        'werden. Offene PVs werden als Liste aufbereitet. PVs k'#246'nnen per ' +
        'Rechtsklick'
      'auch wieder gel'#246'scht werden.'
      
        '11.05.2010: Kurze PV-'#220'bersicht bei der PV-Eingabe per Knopfdruck' +
        ' abrufbar.'
      
        '10.06.2010: Das neue Programmiersystem wird nicht mehr verwendet' +
        '.'
      
        '14.06.2010: Stillgelegte Pr'#252'fleiter und Namensk'#252'rzel k'#246'nnen mit ' +
        'einem Sternchen'
      
        'am Ende deaktiviert werden und erscheinen nicht mehr in der Ausw' +
        'ahl.'
      
        '22.06.2010: Excel-Auswertung "Anzahl je Analysenart in einem Zei' +
        'traum".'
      
        '29.06.2010: Im Pr'#252'fauftrag wurde die rechte Spalte "Methode" dur' +
        'ch die Spalte'
      '"Wenn-Dann" ersetzt.'
      '14.08.2010: Neue Analysenart f'#252'r Vitamine eingebaut.'
      
        '04.10.2010: Bei Neukunden im Inland wird das MWSt-Kennz. automat' +
        'isch '
      'gesetzt.'
      
        '25.05.2011: Das neue Programmsystem LaDIS-i f'#252'r den internationa' +
        'len Gebrauch'
      
        'wird aktiv eingesetzt. Die Datenspeicherung wurde mit einem auto' +
        'matisierten'
      
        'Archivsystem versehen, dadurch werden Zugriffe auch bei hohen Da' +
        'tenmengen'
      
        'schneller ablaufen. Die Zahl der Pr'#252'fberichte pro Tag wurde auf ' +
        '9999 '
      'erh'#246'ht.'
      'Start neuer '#196'nderungsdokumentation ab dem 20.01.2012: '
      
        '20.01.2012: Korrektur der Liste "Excel-Ausgabe von Analysewerten' +
        '"'
      '23.01.2012: Keine Nachuntersuchungen bei gesperrten Kunden'
      
        '24.01.2012: Steuerzeichen #9 (Tab) zum Trennen von Zeilen in zus' +
        '. '
      'Ergebnistexten'
      
        '24.01.2012: Bei "Wenn dann"- Analysen "WD" drucken und von der e' +
        'rsten '
      'Analyse eine Kopie'
      '30.01.2012: Zusammenfassende Beurteilung '#252'berarbeitet'
      '01.02.2012: Kundenauftragsnummer merken - '#252'berarbeitet'
      
        '07.02.2012: Erweiterung Kundenexport / "Shipment" auf Pr'#252'fberich' +
        't'
      
        '13.02.2012: Termindatum im Proben setzen / Terminzeit nicht '#195#188'be' +
        'rschreiben'
      
        '17.02.2012: Nachuntersuchungen nicht auf zusammenfassende Beurte' +
        'ilung '
      'drucken, falls PB abgeschlossen'
      '27.02.2012: automatische Bestellung von WD- Analysen'
      '06.03.2012: Bestimmungsgrenzen in Probe speichern'
      
        '05.04.2012: Formular zum Ausdrucken der Analysearten, Neuanlaged' +
        'atum'
      
        '12.10.2012: Erweiterung der Ergebnisse in Textform auf 800 Zeich' +
        'en'
      
        '14.01.2013: Verwendung von Methoden und Ergebnistexten in Analys' +
        'en zeigen'
      '18:01.2013: Analysen mit UA farbig hinterlegen'
      
        '08.02.2013: WD bei Projektanalysen und PB- Version bei "zusfasse' +
        'nder '
      'Beurteilung"'
      '21.02.2013: Unit als zus. Auswahlkriterium bei fixen Parametern'
      '27.02.2013: Pr'#252'fberichtssprache in Probe speichern            '
      '13.05.2013: Einf'#252'hrung Sammelpr'#252'fberichte                '
      '04.06.2013: Pr'#252'fbericht einzeln auf anderen Kunden drucken'
      '---'
      
        '13.12.2013: Neues Intercompany-Kennzeichen in Kundensatz eingeba' +
        'ut.'
      
        '16.12.2013: M'#246'glichkeiten der doppelten PI-Nummernvergabe einges' +
        'chr'#228'nkt.'
      
        '03.01.2014: Analyseneingabetabelle im Probendatensatz '#252'berarbeit' +
        'et.'
      
        '04.03.2014: Im Kundensatz kann ein Infofeld nur mit Berechtigung' +
        ' r'#252'ckgesetzt'
      'werden.'
      
        '09.01.2016: Ein Probeneingang ohne Pr'#252'fauftrag kann als API erfa' +
        'sst und'
      'sp'#228'ter zu einer PI '#252'bernommen werden.'
      
        '10.08.2016: Die Kostenstellen in den Analysearten und Paketen wu' +
        'rden von 3'
      
        'auf 5 erweitert. Die Anzahl der Analysegruppen (mit jeweils max.' +
        ' 10 Analysen) '
      
        'in Paketen wurde von 10 auf 15 erweitert. Im Kundensatz ist ein ' +
        'neues Feld '
      '"Fibu-Ausgabe-Nr" hinzugekommen.')
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 0
  end
  object Button1: TButton
    Left = 176
    Top = 272
    Width = 75
    Height = 25
    Cancel = True
    Caption = 'OK'
    Default = True
    TabOrder = 1
    OnClick = Button1Click
  end
  object Timer1: TTimer
    Enabled = False
    OnTimer = Timer1Timer
    Left = 16
    Top = 272
  end
end
