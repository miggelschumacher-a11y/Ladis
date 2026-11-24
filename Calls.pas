{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 09.07.2001
  Aufrufe von Prozeduren und Funktionen, die Global zur Verfügung stehen.
  Diverse Konstanten, Texte und Verzeichnisse laden, Datensätze lesen+schreiben}

//Historie:
//MD 27.09.2011 Konsistenzcheck der Proben- und Prüfdatei
//MD 30.09.2011 Erweiterung der Konsistenzprüfung auf Proben- und Prüf- Archive
//MD 10.10.2011 Personenkürzel präfixfrei
//MD 18.10.2011 AnalyseArten in Stringliste laden / Probenbegleitschein für Unterauftragsvergabe
//MD 25.10.2011 Versanddatum per Scanner setzen
//MD 24.11.2011 Kundenauftragsnummer setzen
//MD 02.12.2011 Neue Procedure GetParaFix
//MD 30.12.2011 Vorblatt des Probenbegleitschein nur bei "BIO-MIBI"
//MD 02.01.2012 Labcode vor dem Text des Oberbegriffs drucken
//MD 09.01.2012 Größe von Lab-Code und Oberbegriff anpassen
//MD 13.01.2012 Druckrahmen im Prüfauftrag anpassen und "Dummy"- Probenbegleitscheine verhindern
//MD 16.01.2012 Kundenauftragsnummer setzen revidiert / Einheit auf Probenbegleitschein wenn Fixpara- Liste
//MD 18.01.2012 Nur Labormitarbeiter ein Stringliste einlesen
//MD 24.01.2012 Bei "Wenn dann"- Analysen "WD" drucken und von der ersten Analyse eine Kopie
//MD 23.02.2012 WD Signalisierung bei PB- Abschluss
//MD 20.03.2012 Bestimmungsgrenzen in probe speichern
//MD 29.03.2012 Neue Prozedure "KundenReorganisieren" aus "Reorganisieren
//MD 17.04.2012 Überarbeitung der WD-Stufen- Bestellung
//MD 23.05.2012 Bestimmungsgrenzen vorbelegen
//MD 31.08.2012 Reservefeld löschen
//MD 04.09.2012 lange Parameter- Bezeichnung auf Probenbegleitschein 2-zeilig drucken
//MD 27.09.2012 Neue Prozedur "OpenMailWindow"
//MD 28.09.2012 7 statt 8 als Kenner für den Probenbegleitschein Barcode
//MD 19.02.2013 Einheit bei Auswahl von fixen Parametern als Kriterium hinzugefügt
//MD 05.03.2013 Konsistenzprüfung bei archivierten Proben
//MD 12.03.2013 Neue Routinen "SavePruef" und "SaveArPruef"
//MD 18.03.2013 Druckdatum und Endtermin auf WD- Blatt drucken
//MD 20.03.2013 Reorganisieren mit Quiet- Modus -> Textausgabe in Trace- Datei
//MD 18.04.2013 Sachbearbeiter auf Prüfauftrag
//MD 24.04.2013 bei fixen Parametern Einheit auf Prüfauftrag anfügen
//MD 13.06.2013 Erweiterung der Konsitenzprüfung bei archivierten Proben
//MD 27.06.2013 Alle Probenbegleitscheine für einen PA drucken
//MD 02.07.2013 Bei Stapeldruck von Probenbegleitscheinen kein Vorblatt drucken
//MD 11.09.2013 Datum, Untergruppe, Zweizeiliger Druck auf Proben´begleitschein
//MD 05.11.2013 Umstellung von Land als Klartext auf Land als Kürzel im Kundenstamm
//MD 03.12.2013 Feld Land aus Kundenstamm entfallen
//MD 12.12.2013 Kundenauftragsnummer auf Prüfauftrag drucken
//XF 16.06.2014 Verschiedene Änderungen
//XF 18.12.2014 Beschildern die Reorganisierung durch AMPEL-Datei, zu vermeiden IN-AUS PBgl Uploads.
//XF 19.12.2014 Procedure OpenMyWebPage & Function WebGetData(...)
//XF 06.02.2014 Procedure KundenUmbau;
//XF 16.04.2015 Änderungen in Probenbegletischein und Prüfauftrag.
//XF 28.04.2015 Änderungen in Probenbegletischein. Verschieben Text «für Unterauftrag»
//KAF 01.06.2015 Print form 'Proben-Begleitschein'. Add 6 columns when BIO-MIBI (#13037031) and height like 3 rows.
//KAF 11.06.2015 FIXPRM_MIBI.TXT
//KAF 18.06.2015 IsPrintBioMibi
//KAF 18.08.2015 Füllmenge
//KAF 08.09.2015 (AnSatz.Nummer div 10)=1110781
//XF 24.09.2015 Füllmenge ohne MiBI
//XF 04.12.2015 Kein Fettdruck für PI-Nr oder PA-Nr in «DruckeEinzelProbenBegleitschein1»
//XF 07.12.2015 «DruckeEinzelProbenBegleitschein1» kann NUR eine Spalte haben.
//XF 20.01.2016 Neue Funktion «isEULand»
//XF 07.04.2016 Änderungen in DruckeEinzelProbenBegleitschein1. Felder Herkunfstland und Struktur
//XF 06.09.2016 Procedure DruckeVorblattSnsrk
// MS 15.03.2018 Beginn
// procedure patchSpracheZuSprachePB
// Im KundenType und im ProbenType gibt es jeweils ein neues Feld PBSprache bzw. PBSpracheEx
// Bisher konnte man für die Prüfberichte nur eine Sprache auswählen.
// Durch die neuen Felder sind auch mehrere Sprachen (zurzeit Deutsch und Englisch) möglich.
// Die neuen Felder müssen nallerdings vorbelegt werden.
// Dazu dient diese procedure -> ACHTUNG nur EINMAL laufen lassen
// MS: 25.02.1019
// procedure patchKundeXML_PB;
// Neues Feld "EinXML" im KundenType wird initialisiert.
// Zur Bestimmung, ob der Kunde beim Erstellen der XML für PB eine Datei pro PB
// oder alle PB in einer zusammengefasst erhält.
// MS 24.04.2019
// PI wird unten rechts NUR auf der ersten Seite des Probengleitscheines
// vertikal als Barcode gedruckt
// MS 03.06.2019
// Probenbegleitschein
// Dritte Zeile für Produktbezeichnung eingebaut.
// MS 04.06.2019
// Probenbegleitschein
// Weiteres Vorblatt eingebaut ('Kristallisation Honig')
// MS 23.08.2019
// Der Barcode auf dem PB wird mit der PI ausgegeben.
// Bei Neuanlage eine Probe wird ein Eintrag in der Datenbank gemacht, der zur Info
// für die Anzahl der eingegangenen Proben und Tests pro Tag ist.
// Beim Speichern einer Probe werden die entsprechende Datenbank-Tabelle synchronisiert.
// MS 01.04.2020
// Die Proceduren "SaveProbe" und "SaveArProbe" senden eine Message an das Mainform.
// Dort wird dann das Update der MsSql-DB angestoßen.
// Siehe Unit "uEvalDB".
// MS 01.09.2020
// Drucken der Probenbegleitscheine sortiert nach Termin aufsteigend.

{$WARN UNIT_PLATFORM OFF}
{$WARN SYMBOL_PLATFORM OFF}

unit Calls;

interface

uses Forms,Classes,StdCtrls,ComCtrls,Windows, Messages, Controls,Dialogs,
     SysUtils, Graphics, Typen, Sonstig, Druck1, ShellApi,                      //MD 27.09.2012
     //WinInet;
     //XF 19.12.2014 ---> Noch nicht!
     // GR32, GR32_Transforms -> Bibliothekspfad setzen: C:\Projekte\LaDIS_Test\graphics32\graphics32-master\Source
     GR32, GR32_Transforms,uProbenAnalyse,Data.DB,
     DateUtils, NetzIO, Mapi, ComObj,Math, uReturnCheck,
     Barcode, dHeristo, uPruefSatz, uProbe, dParameter, uMessageReceiver;

type
  TPruefleiterResult = ( plresName, plresKuerzel);
  TDoPA_BemerkungPrc = reference to procedure(const aPI: string;
                                                    aUlfd: integer;
                                                    aPaNr: integer;
                                                    aAltePaNr: integer;
                                                    aAnalyseNr: integer;
                                                    aKuSatz: KundenType;
                                                    aAlteKundeNr: integer);
  TGetPA_BemerkungFn = reference to function(const aPI: string; aPA: integer):string;
  TSaveProbenAnalysenListe = reference to procedure (uProbenAnalysenListe: TProbenAnalysenListe);
  THoleProbenAnalysePA_BemerkungDB = reference to function(aPI: int64; aULfd: integer):string;
  TDoPruefauftragGedrucktAm = reference to procedure (aPI_Liste: TStrings);
  TPruefauftragModus = (pamDruck, pamDatensammeln);
  TMovePiLfdToArchivFn = reference to procedure(var aProbe: ProbenType);
  TMovePiArchivToLfdFn = reference to procedure();

function GetMibiTxtStr(ParamNummer, ItemNummer:Integer):MyRec;
function GetGoodLen(str:string; len:Integer) : Integer;
function  gx(st:string):string;
function  sx1(st,s1:string):string;
function  sx2(st,s1,s2:string):string;
function  sx3(st,s1,s2,s3:string):string;
procedure LoadSprachenArray;
procedure ZurInfo (st:string);
procedure WinClr(st:string);
procedure WinSet(st:string);
procedure WinShowIcon(art,icon:integer; var control:integer);
function  CheckLegitimation_(Programmteil:integer) : boolean;
function  FrageLegitimation_(Programmteil:integer) : boolean;
function  CheckZugriff(Programmteil:integer) : boolean;
function  CheckZugriffT(Programmteil:integer) : boolean;
function  CheckZugriffP(Programmumfang:string) : boolean;
function  FrageTempZugriff(Programmteil:integer) : boolean;
procedure GetZugriffKuerzelStl(var Stl:TStringlist; Laborant:boolean);
procedure LoadWFix;
procedure SaveWFix;
procedure CreateVars;
procedure CloseFiles;   // alle in Openfiles geöffneten Dateien wieder schließen
function  OpenFiles(aLetztenProgStartPruefen : Boolean = true) : boolean;  // true=alles ok, false=reorganisieren notwendig
function Reorganisieren(aZeitpunkt: TDateTime; aMitFrage, aMitCheck, aQuiet:Boolean; aMessageReceiver: TMessageReceiver = nil):Boolean;
procedure CheckKonsistenz;
procedure KillDir  (st:string);
function  FileExist(st:string) : boolean;
procedure HelpAnzeige(st:string);
procedure CheckInsertFile(var Stl:TStringlist);
function  GiveSensorikWert  (Wert,Sprache:integer) : string;
function  GiveSensorik1Wert (Wert,Sprache:integer) : string;
function  GivePollenWert    (Wert,Sprache:integer) : string;
function  GivePollenanalyseEintrag(Art,Wert,Sprache:integer) : string;
function  GiveHefeanteil    (Wert,Sprache:integer) : string;
function  GiveStaerkeanteil (Wert,Sprache:integer) : string;
function  GiveFarbeWert     (Wert,Sprache:integer) : string;
function  GiveKonsistenzWert(Wert,Sprache:integer) : string;
function  GiveGeruchWert    (Wert,Sprache:integer) : string;
function  GiveGeschmackWert (Wert,Sprache:integer) : string;
function  GiveTauelemente   (Wert,Sprache:integer) : string;
function  GiveSonstelemente (Wert,Sprache:integer) : string;
function  GiveGrFarbenWert  (Wert,Sprache:integer) : string;
function  GiveGrGeschmackWert(Wert,Sprache:integer) : string;
function  GiveGrGeruchWert  (Wert,Sprache:integer) : string;
function  GiveSchwermetallWert(Datei,Wert,Sprache:integer) : string;
function  GetKuNrFuerAuftrag(i:integer; var Data:ProbenType) : integer;
procedure LoadKunde         (Nr : integer; var Satz : KundenType);
procedure SaveKunde         (Nr : integer; var Satz : KundenType);
procedure GetKunde          (KuNr : integer; var Satz : KundenType);
procedure GetKundenVerz     (var StL : TStringList);
procedure LoadLiefer        (Nr : integer; var Satz : KundenType);
procedure SaveLiefer        (Nr : integer; var Satz : KundenType);
procedure GetLiefer         (KuNr : integer; var Satz : KundenType);
procedure LoadAdress        (Nr : integer; var Satz : KundenType);
procedure SaveAdress        (Nr : integer; var Satz : KundenType);
procedure GetAdress         (KuNr : integer; var Satz : KundenType);
procedure LoadPaket         (Nr : integer; var Satz : PaketType);
procedure SavePaket         (Nr : integer; var Satz : PaketType);
procedure GetPaket          (KuNr : integer; var Satz : PaketType);
procedure OpenParaFix       (ListNr : integer; var fs:TFilestream);
function LoadParaFix       (SatzNr : integer; var Satz : ParaFixType; var fs:TFilestream):Boolean;
procedure SaveParaFix       (SatzNr : integer; var Satz : ParaFixType; var fs:TFilestream);
procedure GetParaFix        (ListNr : integer; SatzNr : Integer; var Satz : ParaFixType);   //MD 02.12.2011
procedure OpenParaVar       (ListNr : integer; var fs:TFilestream);
procedure LoadParaVar       (SatzNr : integer; var Satz : ParaVarType; var fs:TFilestream);
procedure SaveParaVar       (SatzNr : integer; var Satz : ParaVarType; var fs:TFilestream);
procedure OpenParaWer       (ListNr : integer; var fs:TFilestream);
procedure LoadParaWer       (SatzNr : integer; var Satz : ParaWerType; var fs:TFilestream);
procedure SaveParaWer       (SatzNr : integer; var Satz : ParaWerType; var fs:TFilestream);
procedure GetParaWer        (ListNr : integer; SatzNr : integer; var Satz : ParaWerType); //MD 30.11.2011
procedure OpenZusatz        (ListNr : integer; var fs:TFilestream);
procedure LoadZusatz        (SatzNr : integer; var Satz : ZusatztextType; var fs:TFilestream);
procedure SaveZusatz        (SatzNr : integer; var Satz : ZusatztextType; var fs:TFilestream);
procedure GetZusatz         (ListNr,SatzNr : integer; var Satz : ZusatztextType);
procedure GetZusatzStl      (ListNr:integer; var Stl:TStringlist; DE : Boolean);  //MD 03.12.2013
//procedure GetZusatzStlEN    (ListNr:integer; var Stl:TStringlist);              //MD 05.11.2013
procedure LoadZugriff       (Nr : integer; var Satz : ZugriffType);
procedure SaveZugriff       (Nr : integer; var Satz : ZugriffType);
procedure GetZugriff        (PN : integer; var Satz : ZugriffType);
function  GetMitarbeiterKuerzel(PN:integer) : string;
function  GetInfoKey        (KuNr:integer; Dat:TTag) : string; // 8+8
procedure LoadInfoBlock     (Nr : integer; var Satz : InfoblockType);
procedure SaveInfoBlock     (Nr : integer; var Satz : InfoblockType);
procedure GetInfoBlock      (KuNr : integer; Tag:TTag; var Satz : InfoBlockType);
procedure SaveAnalyseart    (SatzNr : integer; var Satz : AnalyseType);
procedure LoadAnalyseart    (SatzNr : integer; var Satz : AnalyseType);
procedure GetAnalyseart     (AnalyseNr : integer; var Satz : AnalyseType);
procedure GetAnaLyseArtStl  (var Stl:TStringlist);      //MD 18.10.2011
procedure GetUauftrNehmerStl(var Stl:TStringlist);      //MD 18.10.2011
procedure LoadLieferantenliste(var CB:TComboBox); //MD 18.10.2011
procedure LoadErgebnis      (SatzNr : integer; var Satz : ErgebnisType);
procedure SaveErgebnis      (SatzNr : integer; var Satz : ErgebnisType);
procedure LoadErgText       (SatzNr : integer; var Satz : ErgTextType);
procedure SaveErgText       (SatzNr : integer; var Satz : ErgTextType);
procedure LoadMethode       (SatzNr : integer; var Satz : MethodeType);
procedure SaveMethode       (SatzNr : integer; var Satz : MethodeType);
procedure GetMethode        (MethodeNr : integer; var Satz : MethodeType);
procedure LoadStruktur      (SatzNr : integer; var Satz : StrukturType);
procedure SaveStruktur      (SatzNr : integer; var Satz : StrukturType);
procedure GetStruktur       (StrukturNr : string; var Satz : StrukturType);
procedure SetStrukturString (StrukturString:string; var Satz : StrukturType);
function  GetStrukturString (var Satz : StrukturType) : string;
function  GetStrukturKey    (var Satz : StrukturType) : string;
function  GetStrukturStringAusKey(StrukturKey:string) : string;
function  GetStrukturKeyAusString(StrukturString:string) : string;
function  GetStrukturLenAusKey(st:string) : integer;
function  GetPiKey     (PiDat:TTag; PiLfd : integer) : string; // 6+3
function  GetProbenKey (KuNr:integer; PiDat:TTag; PiLfd : integer) : string; // 8+6+3
function  GetPruefKey  (PiDat:TTag; PiLfd, AuftragLfd : integer) : string; // 6+3+2
function  SuchPiEintrag(key:string; var snr:integer; var mj:TMonatJahr):boolean;
function  SuchAPiEintrag(key:string; var snr:integer):boolean;
function  GetPassword(Leg,Teilnr:integer) : string;
function  TranslatePassword(st:string) : string;
function  GetPiBewertung    (var PiSatz:ProbenType) : integer;
procedure CheckPruefNummer  (snr,Nr:integer; var Data : ProbenType);
procedure GetPruefung  (PiDat:TTag; PiLfd:integer; ULfd:integer; var Satz : PruefType);
procedure LoadProbe         (Nr : integer; var Satz : ProbenType);
procedure SaveProbe         (Nr : integer; var Satz : ProbenType; aProbenAnalysenListe: TProbenAnalysenListe = nil);
procedure GetProbe          (PiNr: int64;PbNr,LfdNr : integer; var Satz : ProbenType);
procedure LoadAvProbe       (Nr : integer; var Satz : ProbenType);
procedure SaveAvProbe       (Nr : integer; var Satz : ProbenType);
procedure LoadPvProbe       (Nr : integer; var Satz : ProbenType);
procedure SavePvProbe       (Nr : integer; var Satz : ProbenType);
procedure GetPvProbe        (PiNr,PbNr,LfdNr : integer; var Satz : ProbenType);
procedure LoadArProbe       (Nr : integer; var Satz : ProbenType);
procedure SaveArProbe       (Nr : integer; var Satz : ProbenType; aProbenAnalysenListe: TProbenAnalysenListe = nil);
procedure GetArProbe        (PiNr: int64;PbNr,LfdNr : integer; var Satz : ProbenType);
procedure GetArPruefung     (PiDat:TTag; PiLfd:integer; ULfd:integer; var Satz : PruefType);
procedure LoadArPruef       (Nr : integer; var Satz : PruefType);               //MD 23.04.2012
procedure LoadPruef         (Nr : integer; var Satz : PruefType);               //MD 23.04.2012
procedure SaveArPruef       (Nr : integer; var Satz : PruefType);               //MD 12.03.2013
procedure SavePruef         (Nr : integer; var Satz : PruefType);               //MD 12.03.2013
procedure MovePiLfdToArchiv(PiDat:TTag; PiLfd:integer; var aSatzNr:integer; var ArchivMj:TMonatJahr; aMovePiLfdToArchivFn: TMovePiLfdToArchivFn);
function MovePiArchivToLfd(PiDat:TTag; PiLfd:integer; var aSatzNr:integer; var aArchivMj:TMonatJahr; aMovePiArchivToLfdFn: TMovePiArchivToLfdFn = nil):TReturn;
procedure LoadPruefArr(var Satz : ProbenType; var PruefArr:PPruefArrayType);
procedure PbAnlegen(PiDat:TTag; PiLfd:integer);
procedure FaktuAnlegen(PaNr,KuNr:integer; PIDat:TTag);
procedure GetProbeUndPruefArr(PiNr,PiLfd:integer; var Satz : ProbenType; var PruefArr:PPruefArrayType);
function GetPaNrAusPaList(aIndex: integer;aAuftragType_LaFaktu: AuftragType_LaFaktu):integer;
procedure LoadProbeUndPruefArr(sn:integer; var Satz : ProbenType; var PruefArr:PPruefArrayType);
procedure LoadArProbeUndPruefArr(sn:integer; var Satz : ProbenType; var PruefArr:PPruefArrayType);
procedure LoadKopfText(var Stl:TStringlist; KopfNr:integer);
function  GetUnterschrift(UnterschriftNr:integer) : string;
function  GetLaborgruppe(LaborgruppeNr:integer) : string;
function  GetStringAbschnitt(st:string; TeilstringNr:integer) : string;
function  FrageAbrechnungsbereich(Vorgabe:integer) : integer;
procedure DokumentFormPerHardcopy(Drucker:TDru; HForm : TForm; TabPage:TPageControl; KopfStr,NrStr:string);
procedure GiveBeraterDaten(BeraterNr:integer;
                      var Firma,Name,Strasse,Ort,Tel,Fax,Email,Internet:string);
procedure SuchIndexOfBoxInt (var Box:TComboBox; Nr : integer);
procedure SuchIndexOfBoxStr (var Box:TComboBox; st : shortstring);
procedure SuchIndexOfBoxStrEindeutig (var Box:TComboBox; st : shortstring); //MD 10.10.2011
procedure UnpackCprFile(fVon,fNach:string);
procedure TestNet;
function  VerbrauchePaNr : integer;
procedure SchwermetalleFragen(WerteDatei:integer; var AnSatz:AnalyseType; var PSatz:PruefType; aSatzInit : TStringlist; aDirektUebernahme : Boolean = false);
procedure DruckeProbenPruefauftrag(aPaNr,
                                   aKuNr,
                                   aArt:integer;
                                   aPiDat:TTag;
                                   var aDrucker:TDru;
                                   aDoPA_BemerkungPrc: TDoPA_BemerkungPrc;
                                   aGetPA_BemerkungFn: TGetPA_BemerkungFn;
                                   aSaveProbenListe: TSaveProbenAnalysenListe;
                                   aProbenAnlysenListe: TProbenAnalysenListe;
                                   aHoleProbenAnalysePA_BemerkungDB: THoleProbenAnalysePA_BemerkungDB;
                                   aDoPruefauftragGedrucktAm: TDoPruefauftragGedrucktAm;
                                   aPruefauftragModus: TPruefauftragModus);
// MS 01.09.2020
// Neuer Parameter „aPruefSatzListe“ fuer sortierten Druck.
procedure DruckeProbenBegleitscheine(var Data:ProbenType; var Drucker:TDru; Normal:boolean; PaNr:Integer;
                                     aProbe : TProbe
                                     );  //MD 27.06.2013
// MS 01.09.2020
// Neuer Parameter „aPruefSatzListe“ fuer sortierten Druck.
procedure DruckeProbenBegleitscheine1(var Data:ProbenType;
                                      var Drucker:TDru;
                                      Normal:boolean;
                                      PaNr:Integer;
                                      IsPrintBioMibi:boolean;
                                      MibiRefDatumPBg: TTag;
                                      aProbe: TProbe
                                      ); //KAF 18.06.2015 Send param IsPrintBioMibi when print only BioMibi doc.
procedure DruckeAiBericht(MitLogo:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru);
function  ArchivExists(mj:TMonatJahr):boolean;
procedure OpenArchiv(mj:TMonatJahr);
procedure CloseArchiv;
function AddArchiv(var PiSatz:ProbenType; PrArr:PruefArraySatznrType):Boolean;
procedure DelArchiv(snr:integer; var PiSatz:ProbenType; PrArr:PruefArraySatznrType);
procedure AddOffen(var PiSatz:ProbenType; PrArr:PruefArraySatznrType);
procedure DelOffen(snr:integer; var PiSatz:ProbenType; PrArr:PruefArraySatznrType);
function ArchivReorganisieren(aZeitpunkt: TDateTime):Boolean;
procedure LfdKonsistenzpruefung;
procedure MOKonsistenzpruefung;
function  PbAbschlussSub(PiSnr,PbSnr,ULfd:integer; var PiSatz:ProbenType) : boolean;
procedure PbWDMeldung(Pisnr,PBsnr,i: integer);                                  //MD 23.02.2012
function  PbAbschliessen(pbtxt:string; var Drucker:TDru; aMsgWin: THandle; aExtraPara  : TExtraPara = nil) : boolean;
function  MakeBarcode(Art,BarSt:string) : TBitmapw;
function MakeBarcodeEx(Art,BarSt:string) : TBitmapw;
function MakeBarcodeAlpha(BarSt:string) : TBitmapw;
procedure RotateBitmap(Bmp: TBitmap32; Degs: Integer; AdjustSize: Boolean; BkColor: TColor = clNone; Transparent: Boolean = False); overload;
procedure RotateBitmap(Bmp: TBitmap; Degs: Integer; AdjustSize: Boolean;  BkColor: TColor = clNone); overload;
procedure Komponenten_(self:TForm; fn:string);
procedure PIperScannersuchen(Sender: TObject); //MD 25.10.2011
procedure Unterauftragnehmer_ermitteln(var PSatz:Prueftype; KundenNr: Integer; AnaArt: Integer);   //MD 28.10.2011
procedure GetKundeStl(var Stl:TStringlist);                                     //MD 01.11.2011
procedure LoadKundenliste(var CB: TComboBox);                                   //MD 01.11.2011
procedure GetBestGrenzen(AnalyseNr: Integer; var Psatz: PruefType; Ueberschreiben: Boolean);             //MD 20.03.2012
procedure KundenReorganisieren;                                                 //MD 29.03.2012
procedure OpenMailWindow(Handle: Thandle; Adress: astring; Subject: astring; Body: astring);     //MD 27.09.2012
function SendEMailMAPI(Handle: THandle; Mail: TStrings):Cardinal;                   // MS 03.01.2018
procedure OpenMyWebPage(Handle: THandle; Adress: astring);                      //XF 19.12.2014
{function WebGetData(const UserAgent: string; const URL: string): string;        //XF 19.12.2014 }
Procedure KundenUmbau;                                                          //XF 06.02.2015
Procedure ListOutNetPcFile;                                                     //XF 09.02.2015
procedure MasterTrace(st:astring);                                              //XF 10.02.2015
procedure ReadFileMibiTxt;
procedure DruckeEinzelProbenBegleitschein1(Nr,Untergruppe:integer;
                                           var Data:ProbenType;
                                           var Drucker:TDru;
                                           var kopiegedruckt: Boolean;
                                           var kopiedrucken: Boolean;
                                           IsPrintBioMibi: Boolean;
                                           MibiRefDatumPBg: TTag);
function  isEULand(stLandKz:string) : boolean;                                  //XF 20.01.2016
procedure AuditTracePSatz(PrSatz : PruefType);                                  //XF 29.09.2016
procedure AuditTraceProbe(PSatz : ProbenType);                                  //XF 29.09.2016
function LogExportPB2Web(PrSatz : PruefType; KundNr : integer):string;         //XF 27.01.2017
function getBenoetigeMenge(aProbe : ProbenType):Double;
function isMengeOk(aVorhandeneMenge, aBenoetigteMenge : Double):Boolean;
procedure MessageAllForms(aMessage : Cardinal; aExcludeForms : array of THandle; aUsePostMessage : Boolean = true);overload;
procedure MessageAllForms(aMessage : TMessage; aExcludeForms : array of THandle; aUsePostMessage : Boolean = true);overload;
function erstelleTmpDatei(const aDateiName, aExt : string; mDaten : TStrings = nil):string;
procedure BringToFrontHandle(aHandle : THandle);
function holeErstenPruefleiter(aProbe : ProbenType; aAuftragLfdNr : Integer; aResultTyp : TPruefleiterResult ):string;
// MS 15.03.2018 Beginn
// Im KundenType und im ProbenType gibt es jeweils ein neues Feld PBSprache bzw. PBSpracheEx
// Bisher konnte man für die Prüfberichte nur eine Sprache auswählen.
// Durch die neuen Felder sind auch mehrere Sprachen (zurzeit Deutsch und Englisch) möglich.
// Die neuen Felder müssen allerdings vorbelegt werden.
// Dazu dient diese procedure -> ACHTUNG nur EINMAL laufen lassen
procedure patchSpracheZuSprachePB;
// MS: 25.02.2019
// Neues Feld "EinXML" im KundenType wird initialisiert.
// Zur Bestimmung, ob der Kunde beim Erstellen der XML für PB eine Datei pro PB
// oder alle PB in einer zusammengefasst erhält.
procedure patchKundeXML_PB();
// MS: 07.06.2019
procedure Copy_ListenPreis_PreisKat2();
function istSpracheGesetzt( aCmpSprache : byte; aPruefSprache : TSprache):Boolean;
// MS 15.03.2018 Ende
// MS 21.03.2018 Beginn
procedure setzeStandardTextVerwenden;
// MS 21.03.2018 Ende
// MS 20.08.2018 Beginn
procedure checkPollenanalyse;
// MS 20.08.2018 Ende
// MS 22.08.2018 Beginn
procedure KundenRechnungUSD;
// MS 22.08.2018 Beginn
// MS 24.04.2018 Beginn
function pruefLagerraum(const aLagerraum : string):Boolean;
function MessageErlaubt():Boolean;
procedure LadisMessage(const aMessage : array of string; aType : TMsgDlgType = mtWarning);overload;
procedure LadisMessage(const aMessage : string; aType : TMsgDlgType = mtWarning);overload;
function LadisJaNein(const aMessage : string; aDefaultButton: TMsgDlgBtn = mbYes):Boolean;overload;
function LadisJaNein(const aMessage : array of string; aDefaultButton: TMsgDlgBtn = mbYes):Boolean;overload;
// MS 24.04.2018 Ende
// MS 30.04.2018 Beginn
function GetAnalyseTermin(StartDat:TTag; aAnalyseart, aStandardTage : integer) : TTag;
function KalkTerminTage(aAnalyseart, aStandardTage :integer) : integer;
// MS 30.04.2018 Ende
// MS 30.05.2018
function isDeckblattAnalyse(aAnalyseart :integer) : Boolean;
// MS 26.03.2019
function PasstPruefsatzZuPruefauftrag(aPruefSatz: PruefType; aProbe : ProbenType; aLfdNr : integer; aFehlerInfo : TStrings):Boolean;
// MS 29.04.2019
function TryStrToFloatEx(const aStringWert : string; out aResult : Extended):Boolean;
// MS 15.07.2019
procedure InitKundeHeristo();
// MS 12.03.2020
procedure InitKundeExportToExcel();

procedure PreiseErmitteln(PiDat:TTag; PiLfd:integer; var AnzahlPAs,AnzahlPos:integer; var Endbetrag:real; var PaNrStl,BuchStl:TStringlist);
function ZugriffKomplettName:string;
procedure LadisSaveToFile(aText : TStrings; aFileName :string = 'Sql.txt');overload;
procedure LadisSaveToFile(const aText : String; aFileName :string = 'Sql.txt');overload;
procedure InitPaket();
// MS 22.10.2020
function GetSpecialFolder(hWindow: HWND; Folder: Integer): String;
function GetUserDocumentFolder:string;
// MS 17.12.2020
procedure InitKundeFixParaPreis();
// MS 03.09.2021
function GetLocalIP: string;
// MS 02.11.2021
procedure LoescheUngueltigeErgebnisDaten();
// MS 27.06.2022
procedure SetzeGenehmigt();

var
    BioMibiCode, BioMibiFumiCode : Integer;
    MassMibiTxt : array of MyRec;

implementation

uses LZExpand, dPerformanceInfo,Variants,
  ExtCtrls, Menus, Buttons, Mask, FileCtrl,uStapelVerarbeitung, StrUtils,
  Funktion, MVz, Film, InfoText, Combo, LegFrage, SelEin, System.IOUtils,
  uDocuware, uDocuwarePruefauftrag, uDocuwarePara, uDocuwareTyp, uPrognose, uVorblattManager,
  ActiveX, ShlObj, uReorgLog, Winsock, uProbeDruckPBG, uAnalyseDB, uDatei, dVorblatt,
  uErgebnisEx, uAnalyse, uAnalysenManager, JclStrings, dSyncDB, uException, dDB, uConvertDatum,
  uGLimsKunde, uProbeManager, uLafaktuManager;

var
  // Nur Pointer
  // Siehe Reorganisieren unf ProtMessage
  ProtokollPtr: TStringlist;

type
  TReorgProtType = (rptStart,rptNormal,rptEnde);

Procedure ReadFileMibiTxt; //KAF 11.06.2015 Read data from FIXPRM_MIBI.TXT and save them to array.
var
  i, j : Integer;
  fileName : string;
  fileLines, stl : TStringlist;
  counter : Integer;

begin
  i := 0;
  fileName := NormDirVz+'FIXPRM_MIBI.TXT';
  if not FileExists(fileName) then exit;

  fileLines:=TStringList.Create;

  try
    fileLines.LoadFromFile(fileName);
    SetLength(MassMibiTxt, fileLines.Count);

    counter := 0;
    for i := 0 to fileLines.Count - 1 do
      begin
         if Trim(fileLines.Strings[i]) = '' then Continue; // If empty string then take a next string.
         INC(counter);
         stl := TStringList.Create;
         try
            stl.Delimiter := ';';
            stl.StrictDelimiter := True;
            stl.DelimitedText := FileLines.Strings[i];
            for j := 0 to stl.Count - 1 do
            begin
              if j = 0 then MassMibiTxt[i].ParamNummer := StrToInt(stl.Strings[j]);
              if j = 1 then MassMibiTxt[i].ItemNummer := StrToInt(stl.Strings[j]);
              if j = 2 then MassMibiTxt[i].Day := StrToInt(stl.Strings[j]);
              if j = 3 then MassMibiTxt[i].Text := stl.Strings[j];
            end;
         finally
            stl.Free;
         end;
      end;
      SetLength(MassMibiTxt, Counter); // Set real size of array.
      {
      for i:=0 to High(Mass) do
        ShowMessage(inttostr(i)+'-str, 0-element = ' + IntToStr(Mass[i].f1) + ', 1-element = ' + Mass[i].f2  + ', 2-element = ' + Mass[i].f3 );
      }
  finally
  fileLines.Free;
  //Mass := nil; // Clear memory.
  end;

end;

procedure SprachenInsert(nr:integer; sh:string);  {##}
var st : string;
    Stl : TStringlist;
begin
  if (nr<=0) or (nr>10000) then exit;
  Stl:=TStringlist.Create;
  st:='LANG_ORG.TXT';
  if FileExists(OrigDirVz+st)
    then
      begin
        Stl.LoadFromFile(OrigDirVz+st);
        while nr>=Stl.Count do Stl.Add('');
        Stl[nr]:=sh;
        Stl.SaveToFile(OrigDirVz+st);
      end;
  st:='LANG_DE.TXT';
  if FileExists(OrigDirVz+st)
    then
      begin
        Stl.LoadFromFile(OrigDirVz+st);
        while nr>=Stl.Count do Stl.Add('');
        Stl[nr]:=sh;
        Stl.SaveToFile(OrigDirVz+st);
      end;
  st:='LANG_'+LizSprache+'.TXT';   // wurde in subs.pas ganz zu Anfang beim Create belegt
  if st<>'LANG_DE.TXT'
  then
  if FileExists(OrigDirVz+st)
    then
      begin
        Stl.LoadFromFile(OrigDirVz+st);
        while nr>=Stl.Count do Stl.Add('');
        Stl[nr]:=sh;
        Stl.SaveToFile(OrigDirVz+st);
      end;
  Stl.Free;
  SprachenArray^[nr]:=sh;
end;                                              {##}

procedure SprachenInsertOrg(nr:integer; sh:string);  {##}  // nur bei mir ständig aktualisieren
var st : string;
    Stl : TStringlist;
begin
  if (nr<=0) or (nr>10000) then exit;
  Stl:=TStringlist.Create;
  st:='LANG_ORG.TXT';
  if FileExists(st)
    then
      begin
        Stl.LoadFromFile(st);
        while nr>=Stl.Count do Stl.Add('');
        Stl[nr]:=sh;
        Stl.SaveToFile(st);
      end;
  Stl.Free;
  if SprachenArray^[0]='DE'
    then SprachenArray^[nr]:=sh;
end;                                              {##}

function gx(st:string) : string;
var i,j,nr : integer;
begin
  nr:=0; j:=0;
  for i:=1 to 6 do
    if (st[i]>='0') and (st[i]<='9')
      then nr:=nr*10+Ord(st[i])-Ord('0')
      else
       if st[i]=':'
        then begin j:=i; break; end // Stelle merken für später, evtl. Zahl vorne wegnehmen
        else begin Result:=st; exit; end;     // ohne Übersetzung, falscher Aufruf ohne :
  if (nr<=0) or (nr>10000)
    then begin Result:=st; exit; end;  // ohne Übersetzung, kein Sprachen-String, evtl. dokumentieren
  try
    Result:=SprachenArray^[nr];
    {
    if Legitimation<0
      then  // könnte ich sein
        if ValNr(LizPrgNummer)=9999
          then SprachenInsertOrg(nr,Copy(st,j+1,255)); // soll bei mir aktualisiert werden
    {}
    if Length(Result)=0   // keine Übersetzung vorhanden
      then
        begin
          Delete(st,1,j); // oben gemerkt, String kürzen
          if Length(st)>0
            then
              begin
                SprachenInsert(nr,st); // Sprachendatei ergänzen in ORG, DE und aktive Datei
                trace('Sprachendatei ergänzt um '+Stri(nr)+':'+st); //##
                Result:=st; // diesen Wert liefern
              end;
        end;
  except
    Result:='**no_entry**';    //##
  end;
  if SprachenDebugFlag
    then Result:=Stri(nr)+':'+Result; //##
end;

function sx1(st,s1:string) : string;
var i : integer;
begin
  Result:=st;
  i:=Pos('%1',Result);
  if i>0 then
  begin
    Delete(Result,i,2);
    Insert(s1,Result,i);
  end;
end;

function sx2(st,s1,s2:string) :string;
var i : integer;
begin
  Result:=st;
  i:=Pos('%1',Result);
  if i>0 then begin Delete(Result,i,2); Insert(s1,Result,i); end;
  i:=Pos('%2',Result);
  if i>0 then begin Delete(Result,i,2); Insert(s2,Result,i); end;
end;

function sx3(st,s1,s2,s3:string) : string;
var i : integer;
begin
  Result:=st;
  i:=Pos('%1',Result);
  if i>0 then begin Delete(Result,i,2); Insert(s1,Result,i); end;
  i:=Pos('%2',Result);
  if i>0 then begin Delete(Result,i,2); Insert(s2,Result,i); end;
  i:=Pos('%3',Result);
  if i>0 then begin Delete(Result,i,2); Insert(s3,Result,i); end;
end;

function GetMibiTxtStr(ParamNummer, ItemNummer:Integer) : MyRec; //KAF 11.06.2015 Get Mibi-text from array according params.
var i,j,nr : integer;
    empty : MyRec;
begin
  for i:=0 to High(MassMibiTxt) do
  begin
    if (MassMibiTxt[i].ParamNummer=ParamNummer) and (MassMibiTxt[i].ItemNummer=ItemNummer) then
    begin
        Result:=MassMibiTxt[i];
        break;
    end
    else
    begin
      empty.ParamNummer:=-1;
      empty.ItemNummer:=-1;
      empty.Day:=-1;
      empty.Text:='';
      Result:=empty;
    end;
  end;
end;

function GetGoodLen(str:string; len:integer) : Integer; //KAF 11.06.2015 Define lenght of print string. Whole word was broken. Now brake where SPACE.
var
  temp : string;
  i, position : Integer;
begin
  Result:=len;
  position:=AnsiPos('|', str);
  if (position > 0) then Result:=position;

  {
  if (Length(str) <= len) then Result:=len
  else
  begin
    position:=AnsiPos('|', str);
    if (position > 0) then
    begin
      if position <= len then Result:=position
      else
      begin
        // Find first space from end.
        temp:=TrimRight(Copy(str, 0, len));
        Result:=len;
        for i:=Length(temp) downto 0 do
        begin
          if temp[i]=' ' then
          begin
            Result:=i;
            break;
          end;
        end;
        // /Find first space from end.
      end;
    end
    else
    begin
      // Find first space from end.
      temp:=TrimRight(Copy(str, 0, len));
      Result:=len;
      for i:=Length(temp) downto 0 do
      begin
        if temp[i]=' ' then
        begin
          Result:=i;
          break;
        end;
      end;
      // /Find first space from end.
    end;
  end;
  }
end;

procedure LoadSprachenArray;    {##}
var i : integer;
    st : string;
    Stl : TStringlist;
begin
  Stl:=TStringlist.Create;
  st:='LANG_'+LizSprache+'.TXT';   // wurde in subs.pas ganz zu Anfang beim Create belegt
  if FileExists(st)
    then Stl.LoadFromFile(st);
  for i:=0 to Stl.Count-1 do
    SprachenArray^[i]:=Stl[i];
  SprachenArray^[0]:=LizSprache;  // aktuelle Sprachendatei merken DE oder EN oder ORG
  Stl.Free;
end;                            {##}

procedure ZurInfo(st:string);
  var i : integer;
  begin
    WinClr(gx('844:Zur Info:'));
    repeat
      i:=pos(#13,st);
      if i=0 then i:=Length(st)+1;
      WinSet(copy(st,1,i-1));
      Delete(st,1,i);
    until Length(st)=0;
    WinShowIcon(0,0,i);
  end;

procedure WinClr(st:string);
var i:integer;
  begin
    for i:=1 to 40 do WinTxt[i] := '';
    WinTxtCount:=0;
    WinTxtUeber:=st;
  end;

procedure WinSet(st:string);
begin
  WinTxtCount:=min(40,WinTxtCount+1);
  WinTxt[WinTxtCount]:=st;
end;

procedure WinShowIcon(art,icon:integer; var control:integer);
   { art: 0= nur ok abfragen, nur zur Info.
          1= Ja + Nein abfragen, Ja vorgeben
          2= Ok + Abbrechen abfragen
          3= Ja + Nein abfragen, Nein vorgeben
          4= Ok + Abbrechen abfragen, Abbrechen vorgeben
     icon: 1= Informations-Ausrufezeichen
           2= Stopschild
           3= Fragezeichen
           4= Exclamation
           5= Warnung
     control: Ok oder Ja    : 0
              Abbruch, Nein : 1
     Je nach Einstellung im Win95-System entstehen Geräusche im Lautsprecher.}
var i,ic : integer;
    s1 : ustring;   // beliebig langer String
    s2 : ustring;
    p1,p2 : pchar;
begin
  s1:='';
  for i:=1 to WinTxtCount do s1:=s1+WinTxt[i]+#13;
  s1:=s1+#0;
  s2:=WinTxtUeber+#0;
  p1:=addr(s1[1]);
  p2:=addr(s2[1]);
  ic:=0;
  case icon of
   1 : ic:=mb_IconInformation;
   2 : ic:=mb_IconStop;
   3 : ic:=mb_IconQuestion;
   4 : ic:=mb_IconExclamation;
   5 : ic:=mb_IconWarning;
  end;
  Application.ProcessMessages;  // 03.02.2011 Fehler in Polen + Indien
  control:=0;
  case art of
    0 : if Application.MessageBox(p1,p2,mb_Ok or ic)<>idOk
          then ;
    1 : if Application.MessageBox(p1,p2,mb_YesNo or ic)<>idYes
          then control:=1;
    2 : if Application.MessageBox(p1,p2,mb_OkCancel or ic)<>idOk
          then control:=1;
    3 : if Application.MessageBox(p1,p2,mb_YesNo or mb_DefButton2 or ic)<>idYes
          then control:=1;
    4 : if Application.MessageBox(p1,p2,mb_OkCancel or mb_DefButton2 or ic)<>idOk
          then control:=1;
  end;
end;

function CheckLegitimation_(Programmteil:integer) : boolean;
var w : word;
    //fs : TFileStream;
begin
  Result:=true;
  exit;
  if Legitimation=-1 then exit;
  {if (Programmteil=16) and (MandantNr>0)
    then
      begin
        fs:=TFileStream.Create(OrigDirVz+'MAND0\FIXDATEN.DES',fmOpenRead or fmShareDenyNone);
        fs.Position:=Integer(Addr(Fix.FixData.PrgLeg[16]))-Integer(Addr(Fix.FixData));
        fs.Read(w,2);
        fs.Free;
      end
    else}
  w:=Fix.FixData.PrgLeg[Programmteil];
  if (w=0) and (Legitimation=9) then exit;  // immer erlauben, falls niemand dürfte
  //if (ValNr(LizPrgNummer)<5000) or (ValNr(LizPrgNummer)>6000) then exit; // Fehler vermeiden
  if Legitimation>0 then if Isset(Legitimation,w) then exit;
  Result:=false;
end;

procedure KillDir(st:string);
var h : integer;
    Dir : TSearchRec;
begin
  if Rights(st,1)='.' then exit;
  if Rights(st,1)<>'\' then st:=st+'\';
  h:=FindFirst(st+'*.*',faArchive or faDirectory,Dir);
  while h=0 do
    begin
      try
        if Dir.Attr=faDirectory
          then KillDir(st+Dir.Name)
          else DeleteFile(st+Dir.Name);
        h:=FindNext(Dir);   // weitermachen
      except
        h:=1;
      end;
    end;
  FindClose(Dir);
  {$I-}
  if Rights(st,1)='\' then Delete(st,Length(st),1);
  RmDir(st);
  if IoResult<>0 then;
  {$I+}
end;

function FileExist(st:string) : boolean;  // liefert true, falls Dateiname ex.
var Dir : TSearchRec;
begin
  Result:=FindFirst(st,faArchive,Dir)=0;
  FindClose(Dir);
end;

procedure HelpAnzeige(st:string);
var i : integer;
begin
  st:=st+#0;
  i:=Integer(Addr(st[1]));
  Application.HelpCommand(Help_PartialKey,i);
end;

function FrageLegitimation_(Programmteil:integer) : boolean;
var LegFrage : TLegitimationFrage;
begin
  Result:=false;
  Application.CreateForm(TLegitimationFrage,LegFrage);
  LegFrage.Init(0);
  LegFrage.ShowModal;
  if LegFrage.NeuLegitimation>0
    then
      if Isset(Programmteil,LegFrage.LegSatz.Erlaubt) then Result:=true;
  LegFrage.Free;
end;

function CheckZugriff(Programmteil:integer) : boolean;
begin
  Result:=true;
  if Zugriff.Nummer=-1 then exit;  // Programmierer-Legitimation, ist erlaubt
  if (Programmteil>0) and (ProgrammTeil<800)
    then if Isset(ProgrammTeil,Zugriff.Erlaubt) then exit; // erlaubt
  Result:=false;
end;

function CheckZugriffT(Programmteil:integer) : boolean;
begin
  Result:=CheckZugriff(Programmteil);
  if Result=false
    then ZurInfo(gx('845:Für diesen Programmteil haben Sie keine Berechtigung. (')+Stri(Programmteil)+')');
end;

function CheckZugriffP(Programmumfang:string) : boolean;
begin
  Result:=Pos(Programmumfang,Config)>0;
  if Result=false
    then ZurInfo(gx('846:Diese Funktion ist nicht in Ihrem Programmumfang enthalten. (')+Programmumfang+')');
end;

function FrageTempZugriff(Programmteil:integer) : boolean;
var LegFrage : TLegitimationFrage;
begin
  if Legitimation<>0 then begin Result:=true; exit; end; // alte Version
  Result:=false;
  Application.CreateForm(TLegitimationFrage,LegFrage);
  LegFrage.Init(Zugriff.Nummer);
  LegFrage.ShowModal;
  if LegFrage.NeuLegitimation>0
    then
      if Isset(Programmteil,LegFrage.LegSatz.Erlaubt) then Result:=true;
  LegFrage.Free;
end;

procedure GetZugriffKuerzelStl(var Stl:TStringlist; laborant:boolean);
var nr,sn : integer;
    d : TTag;
    found : boolean;
    Zugriff : ZugriffType;
begin
  d:=DatumVali(Datum);
  Stl.Clear;
  ZugriffNrVz.FirstInt(nr,sn,found);
  while found do
    begin
      LoadZugriff(sn,Zugriff);
      if (Zugriff.Nummer>0) and
         ((Zugriff.Austritt=0) or (Zugriff.Austritt>=d)) and
         (Zugriff.Eintritt>0) and
         (Zugriff.Eintritt<=d)
        then                                                                    //MD 18.01.2012
          if laborant                                                           //MD 18.01.2012
//          then begin if Zugriff.Laborant = 1 then Stl.Add(Stri(nr)+' '+Strip(Zugriff.Kuerzel)); end       //MD 18.01.2012
          then begin if Zugriff.Laborant = 1 then Stl.Add(Strip(Zugriff.Kuerzel)+' '+Stri(nr)); end       //MD 05.11.2013
          else Stl.Add(Stri(nr)+' '+Strip(Zugriff.Kuerzel));
      ZugriffNrVz.NextInt(nr,sn,found);
    end;
end;

//MD 18.10.2011 Beginn
procedure GetAnaLyseArtStl(var Stl:TStringlist);
var nr,sn : integer;
    found : boolean;
    Analyse : AnalyseType;
begin
  Stl.Clear;
  AnalyseVz.FirstInt(nr,sn,found);
  while found do
    begin
      LoadAnalyseart(sn,Analyse);
      if (Analyse.DeAktiviert=0)
        then Stl.Add(Strip(Analyse.Oberbegriff)+' '+Stri(Analyse.Nummer));
      AnalyseVz.NextInt(nr,sn,found);
    end;
end;

procedure GetUauftrNehmerStl(var Stl:TStringlist);
var nr,sn : integer;
    found : boolean;
    Liefer : KundenType;
begin
  StL.Clear;
  LieferNrVz.FirstInt(nr,sn,found);
  while found do
    begin
      ReadDatenSatz(fLiefer,sn,Liefer);
      StL.Add(Strip(Liefer.LKuerzel)+' - '+(Stri(Liefer.Nummer)));
      LieferNrVz.NextInt(nr,sn,found);
    end;

end;

procedure LoadLieferantenliste(var CB: TComboBox);
var Stl: TStringlist;
begin
  Stl := TStringlist.Create;
  GetUauftrNehmerStl(Stl);
  Stl.Sort;
  CB.Items.clear;
  CB.Items.Add('');
  CB.Items.AddStrings(Stl);
  Stl.Free;
end;

procedure GetKundeStl(var Stl:TStringlist);
var nr,sn : integer;
    found : boolean;
    Kunde : KundenType;
begin
  StL.Clear;
  KundenNrVz.FirstInt(nr,sn,found);
  while found do
    begin
      ReadDatenSatz(fKunden,sn,Kunde);
      StL.Add(Strip(Kunde.KKuerzel)+' - '+(Stri(Kunde.Nummer)));
      KundenNrVz.NextInt(nr,sn,found);
    end;

end;
procedure LoadKundenliste(var CB: TComboBox);
var Stl: TStringlist;
begin
  Stl := TStringlist.Create;
  GetKundeStl(Stl);
  Stl.Sort;
  CB.Items.clear;
  CB.Items.Add('');
  CB.Items.AddStrings(Stl);
  Stl.Free;
end;
//MD 18.10.2011 Ende

procedure LoadWFix;
var fs : TFilestream;
begin
  Clear(WFix,SizeOf(WFix));
  fs:=nil;
  try
    fs:=TFilestream.Create(OrigDirVz+'WFIX'+Stri(PCNr)+'.DES',fmOpenRead or fmShareDenyNone);   // steht im Mand.HauptVz
    if fs.Size>=Sizeof(WFix)
      then fs.Read(WFix,SizeOf(WFix))
      else fs.Read(WFix,fs.Size);
    fs.Free;
  except
    Clear(WFix,Sizeof(WFix));
    FreeAndNil(fs);
  end;
end;

procedure SaveWFix;
var fs : TFilestream;
begin
  try
    fs:=TFilestream.Create(OrigDirVz+'WFIX'+Stri(PCNr)+'.DES',fmCreate or fmShareExclusive);
    fs.Write(WFix,SizeOf(WFix));
  finally
    FreeAndNil(fs);
  end;
end;

procedure CreateVars;
begin    // Achtung: noch keine Dateizugriffe möglich! Nur Speicher-Reservierung
  Clear(FStatistik,SizeOf(FStatistik));
  Clear(JobList,SizeOf(JobList));

  KundenNrVz:=TMVerz.Create;
  KundenSuVz:=TMVerz.Create;
  KundenNaVz:=TMVerz.Create;
  KundenFiVz:=TMVerz.Create;
  fKunden:=0;
  LieferNrVz:=TMVerz.Create;
  LieferSuVz:=TMVerz.Create;
  fLiefer:=0;
  AdressNrVz:=TMVerz.Create;
  AdressSuVz:=TMVerz.Create;
  fAdress:=0;
  ZugriffNrVz:=TMVerz.Create;
  ZugriffSuVz:=TMVerz.Create;
  fZugriff:=0;
  InfoVz:=TMVerz.Create;
  fInfoblock:=0;
  fInfoDef:=0;
  ProbenVz:=TMVerz.Create;
  ProbPiVz:=TMVerz.Create;
  ProbPbVz:=TMVerz.Create;
  fProben:=0;
  AvProbenVz:=TMVerz.Create;
  AvProbPiVz:=TMVerz.Create;
  fAvProben:=0;
  PvProbenVz:=TMVerz.Create;
  PvProbPiVz:=TMVerz.Create;
  fPvProben:=0;
  PruefVz:=TMVerz.Create;
  fPruef:=0;
  ArMj:=0;
  fArProben:=0;
  fArPruef:=0;
  ArProbenVz:=nil;
  ArProbPiVz:=nil;
  ArProbPbVz:=nil;
  ArPruefVz:=nil;
  StrukturVz:=TMVerz.Create;
  fStruktur:=0;
  fErgebnis:=0;
  fErgebnistext:=0;
  fAnalyseart:=0;
  AnalyseVz:=TMVerz.Create;
  fMethode:=0;
  MethodeNrVz:=TMVerz.Create;
  MethodeSuVz:=TMVerz.Create;
  fArchiv:=0; LastArchivJahr:=0;
  fFaktu:=0;
  FaktuVz:=TMVerz.Create;
  PaketVz:=TMVerz.Create;
  fPaket:=0;
  fLager := 0;
  LagerNrVz:=TMVerz.Create;
  LagerSuVz:=TMVerz.Create;
  BioMibiCode:=13037031;
  BioMibiFumiCode:=11303820;
end;

procedure CloseFiles;  // alle in Openfiles geöffneten Dateien wieder schließen
begin
  //KundenIsVz.UnAssign;
  KundenNrVz.UnAssign;
  KundenSuVz.UnAssign;
  KundenNaVz.UnAssign;
  KundenFiVz.UnAssign;
  fUnAssign(fKunden);
  LieferNrVz.UnAssign;
  LieferSuVz.UnAssign;
  fUnAssign(fLiefer);
  AdressNrVz.UnAssign;
  AdressSuVz.UnAssign;
  fUnAssign(fAdress);
  ZugriffNrVz.Unassign;
  ZugriffSuVz.Unassign;
  fUnAssign(fZugriff);
  InfoVz.UnAssign;
  fUnAssign(fInfoblock);
  fUnAssign(fInfodef);
  ProbenVz.UnAssign;
  ProbPiVz.UnAssign;
  ProbPbVz.UnAssign;
  fUnAssign(fProben);
  AvProbenVz.UnAssign;
  AvProbPiVz.UnAssign;
  fUnAssign(fAvProben);
  PvProbenVz.UnAssign;
  PvProbPiVz.UnAssign;
  fUnAssign(fPvProben);
  StrukturVz.UnAssign;
  fUnAssign(fStruktur);
  PruefVz.UnAssign;
  fUnAssign(fPruef);
  fUnAssign(fAnalyseart);
  AnalyseVz.UnAssign;
  fUnAssign(fMethode);
  MethodeNrVz.UnAssign;
  MethodeSuVz.UnAssign;
  fUnassign(fErgebnis);
  fUnassign(fErgebnistext);
  fUnassign(fArchiv);
  LastArchivJahr:=0;
  fUnAssign(fFaktu);
  FaktuVz.UnAssign;
  PaketVz.UnAssign;
  fUnAssign(fPaket);
//  LagerNrVz.Unassign;
  LagerSuVz.Unassign;
  KundenNrVz.Free;
  KundenSuVz.Free;
  KundenNaVz.Free;
  KundenFiVz.Free;
  LieferNrVz.Free;
  LieferSuVz.Free;
  AdressNrVz.Free;
  AdressSuVz.Free;
  ZugriffNrVz.Free;
  ZugriffSuVz.Free;
  InfoVz.Free;
  ProbenVz.Free;
  ProbPiVz.Free;
  ProbPbVz.Free;
  AvProbenVz.Free;
  AvProbPiVz.Free;
  PvProbenVz.Free;
  PvProbPiVz.Free;
  PruefVz.Free;
  StrukturVz.Free;
  AnalyseVz.Free;
  MethodeNrVz.Free;
  MethodeSuVz.Free;
  FaktuVz.Free;
  PaketVz.Free;
  LagerNrVz.Free;
  LagerSuVz.Free;

  if ArMj>0 then CloseArchiv;
end;

function OpenFiles(aLetztenProgStartPruefen : Boolean = true) : boolean; {##}  // true=alles ok, false=reorganisieren notwendig
var KundenSatz  : KundenType;
    AnSatz      : AnalyseType;
    Struktur    : StrukturType;
    Ergebnis    : ErgebnisType;
    ErgText     : ErgTextType;
    InfoSatz    : InfoblockType;
    InfoDefSatz : InfodefType;
    ProbenSatz  : ProbenType;
    PruefSatz   : PruefType;
    FaktuSatz   : FaktuType;
    PaketSatz   : PaketType;
    MethodeSatz : MethodeType;
    ZugriffSatz : ZugriffType;
    KontoSatz   : ArtikelType;
    procedure CheckExist(fn:shortstring);
        begin
          if FileExist(fn)=false
            then Result:=false;        // Datei fehlt, reorganisieren
        end;
begin
  Result:=true;   // Annahme: alle Dateien vorhanden

  if SysUtils.DirectoryExists(NormDirVz+'SAMPLES')=false
    then
      begin
        trace(NormDirVz+'SAMPLES wird angelegt.');
        MkDir(NormDirVz+'SAMPLES'); // anlegen
      end;

  CheckExist(NormDirVz+'DEFANALY.VES');
  AnalyseVz.Assign(NormDirVz+'DEFANALY.VES',4,0);
  fAssign(fAnalyseart,NormDirVz+'DEFANALY.DES',SizeOf(AnSatz));
  if fFileSize(fAnalyseart)=0
    then
      begin
        Clear(AnSatz,SizeOf(AnSatz));
        fSeek(fAnalyseart,0);
        fWrite(fAnalyseart,AnSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'DEFSTRUK.VES');
  StrukturVz.Assign(NormDirVz+'DEFSTRUK.VES',11,1);
  fAssign(fStruktur,NormDirVz+'DEFSTRUK.DES',SizeOf(Struktur));
  if fFileSize(fStruktur)=0
    then
      begin
        Clear(Struktur,SizeOf(Struktur));
        fSeek(fStruktur,0);
        fWrite(fStruktur,Struktur);
        Result:=false;
      end;
  fAssign(fErgebnis,NormDirVz+'ERGEBNIS.DES',SizeOf(Ergebnis));
  if fFileSize(fErgebnis)=0
    then
      begin
        Clear(Ergebnis,SizeOf(Ergebnis));
        fSeek(fErgebnis,0);
        fWrite(fErgebnis,Ergebnis);
        //Result:=false;
      end;
  fAssign(fErgebnistext,NormDirVz+'ERGTEXT.DES',SizeOf(ErgText));
  if fFileSize(fErgebnistext)=0
    then
      begin
        Clear(ErgText,SizeOf(ErgText));
        fSeek(fErgebnistext,0);
        fWrite(fErgebnistext,ErgText);
        //Result:=false; kein Reo notwendig
      end;

  //CheckExist(NormDirVz+'KUNDENIS.VES');
  CheckExist(NormDirVz+'KUNDENNR.VES');
  CheckExist(NormDirVz+'KUNDENSU.VES');
  CheckExist(NormDirVz+'KUNDENNA.VES');
  CheckExist(NormDirVz+'KUNDENFI.VES');
  //KundenIsVz.Assign(NormDirVz+'KUNDENIS.VES',20,1);
  KundenNrVz.Assign(NormDirVz+'KUNDENNR.VES',4,0);
  KundenSuVz.Assign(NormDirVz+'KUNDENSU.VES',16,1);
  KundenNaVz.Assign(NormDirVz+'KUNDENNA.VES',16,1);
  KundenFiVz.Assign(NormDirVz+'KUNDENFI.VES',16,1);
  fAssign(fKunden,NormDirVz+'KUNDEN.DES',SizeOf(KundenSatz));
  if fFileSize(fKunden)=0
    then
      begin
        Clear(KundenSatz,SizeOf(KundenSatz));
        fSeek(fKunden,0);
        fWrite(fKunden,KundenSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'LIEFERNR.VES');
  CheckExist(NormDirVz+'LIEFERSU.VES');
  LieferNrVz.Assign(NormDirVz+'LIEFERNR.VES',4,0);
  LieferSuVz.Assign(NormDirVz+'LIEFERSU.VES',16,1);
  fAssign(fLiefer,NormDirVz+'LIEFER.DES',SizeOf(KundenSatz));
  if fFileSize(fLiefer)=0
    then
      begin
        Clear(KundenSatz,SizeOf(KundenSatz));
        fSeek(fLiefer,0);
        fWrite(fLiefer,KundenSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'ADRESSNR.VES');
  CheckExist(NormDirVz+'ADRESSSU.VES');
  AdressNrVz.Assign(NormDirVz+'ADRESSNR.VES',4,0);
  AdressSuVz.Assign(NormDirVz+'ADRESSSU.VES',16,1);
  fAssign(fAdress,NormDirVz+'ADRESS.DES',SizeOf(KundenSatz));
  if fFileSize(fAdress)=0
    then
      begin
        Clear(KundenSatz,SizeOf(KundenSatz));
        fSeek(fAdress,0);
        fWrite(fAdress,KundenSatz);
        Result:=false;
      end;

  if SysUtils.DirectoryExists(NormDirVz+'PERSON')=false
    then MkDir(NormDirVz+'PERSON');
  if SysUtils.DirectoryExists(NormDirVz+'PERSON\BILDER')=false
    then MkDir(NormDirVz+'PERSON\BILDER');
  if SysUtils.DirectoryExists(NormDirVz+'PERSON\SIGN')=false
    then MkDir(NormDirVz+'PERSON\SIGN');
  CheckExist(NormDirVz+'PERSONNR.VES');
  CheckExist(NormDirVz+'PERSONSU.VES');
  ZugriffNrVz.Assign(NormDirVz+'PERSONNR.VES',4,0);
  ZugriffSuVz.Assign(NormDirVz+'PERSONSU.VES',16,1);
  fAssign(fZugriff,NormDirVz+'PERSON.DES',SizeOf(ZugriffSatz));
  if fFileSize(fZugriff)=0
    then
      begin
        Clear(ZugriffSatz,SizeOf(ZugriffSatz));
        fSeek(fZugriff,0);
        fWrite(fZugriff,ZugriffSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'METHODNR.VES');
  CheckExist(NormDirVz+'METHODSU.VES');
  MethodeNrVz.Assign(NormDirVz+'METHODNR.VES',4,0);
  MethodeSuVz.Assign(NormDirVz+'METHODSU.VES',16,1);
  fAssign(fMethode,NormDirVz+'METHODE.DES',SizeOf(MethodeSatz));
  if fFileSize(fMethode)=0
    then
      begin
        Clear(MethodeSatz,SizeOf(MethodeSatz));
        fSeek(fMethode,0);
        fWrite(fMethode,MethodeSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'INFO.VES');
  InfoVz.Assign(NormDirVz+'INFO.VES',16,1);
  fAssign(fInfoblock,NormDirVz+'INFO.DES',SizeOf(InfoSatz));
  if fFileSize(fInfoblock)=0
    then
      begin
        Clear(InfoSatz,SizeOf(InfoSatz));
        fSeek(fInfoblock,0);
        fWrite(fInfoblock,InfoSatz);
        Result:=false;
      end;
  fAssign(fInfodef,NormDirVz+'INFODEF.DES',SizeOf(InfoDefSatz));
  if fFileSize(fInfodef)=0
    then
      begin
        Clear(InfoDefSatz,SizeOf(InfoDefSatz));
        fSeek(fInfodef,0);
        fWrite(fInfodef,InfoDefSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'SAMPLES\PROBEN.VES');
  CheckExist(NormDirVz+'SAMPLES\PROBENPI.VES');
  CheckExist(NormDirVz+'SAMPLES\PROBENPB.VES');
  ProbenVz.Assign(NormDirVz+'SAMPLES\PROBEN.VES',18,1);
  ProbPiVz.Assign(NormDirVz+'SAMPLES\PROBENPI.VES',10,1);
  ProbPbVz.Assign(NormDirVz+'SAMPLES\PROBENPB.VES',10,1);
  fAssign(fProben,NormDirVz+'SAMPLES\PROBEN.DES',SizeOf(ProbenSatz));
  if fFileSize(fProben)=0
    then
      begin
        Clear(ProbenSatz,SizeOf(ProbenSatz));
        fSeek(fProben,0);
        fWrite(fProben,ProbenSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'SAMPLES\AVPROB.VES');
  CheckExist(NormDirVz+'SAMPLES\AVPROBPI.VES');
  AvProbenVz.Assign(NormDirVz+'SAMPLES\AVPROB.VES',18,1);
  AvProbPiVz.Assign(NormDirVz+'SAMPLES\AVPROBPI.VES',10,1);
  fAssign(fAvProben,NormDirVz+'SAMPLES\AVPROB.DES',SizeOf(ProbenSatz));
  if fFileSize(fAvProben)=0
    then
      begin
        Clear(ProbenSatz,SizeOf(ProbenSatz));
        fSeek(fAvProben,0);
        fWrite(fAvProben,ProbenSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'SAMPLES\PVPROB.VES');
  CheckExist(NormDirVz+'SAMPLES\PVPROBPI.VES');
  PvProbenVz.Assign(NormDirVz+'SAMPLES\PVPROB.VES',18,1);
  PvProbPiVz.Assign(NormDirVz+'SAMPLES\PVPROBPI.VES',10,1);
  fAssign(fPvProben,NormDirVz+'SAMPLES\PVPROB.DES',SizeOf(ProbenSatz));
  if fFileSize(fPvProben)=0
    then
      begin
        Clear(ProbenSatz,SizeOf(ProbenSatz));
        fSeek(fPvProben,0);
        fWrite(fPvProben,ProbenSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'SAMPLES\PRUEF.VES');
  PruefVz.Assign(NormDirVz+'SAMPLES\PRUEF.VES',12,1);
  fAssign(fPruef,NormDirVz+'SAMPLES\PRUEF.DES',SizeOf(PruefSatz));
  if fFileSize(fPruef)=0
    then
      begin
        Clear(PruefSatz,SizeOf(PruefSatz));
        fSeek(fPruef,0);
        fWrite(fPruef,PruefSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'FAKTU.VES');
  FaktuVz.Assign(NormDirVz+'FAKTU.VES',4,0);
  fAssign(fFaktu,NormDirVz+'FAKTU.DES',SizeOf(FaktuSatz));
  if fFileSize(fFaktu)=0
    then
      begin
        Clear(FaktuSatz,SizeOf(FaktuSatz));
        fSeek(fFaktu,0);
        fWrite(fFaktu,FaktuSatz);
        Result:=false;
      end;

  CheckExist(NormDirVz+'PAKET.VES');
  PaketVz.Assign(NormDirVz+'PAKET.VES',4,0);
  fAssign(fPaket,NormDirVz+'PAKET.DES',SizeOf(PaketSatz));
  if fFileSize(fPaket)=0
    then
      begin
        Clear(PaketSatz,SizeOf(PaketSatz));
        fSeek(fPaket,0);
        fWrite(fPaket,PaketSatz);
        Result:=false;
      end;

  LagerNrVz.Assign(IncludeTrailingPathDelimiter(NormDirVz)+'Lafaktu\Lager\'+'LAGERNR.VES',4,0);
  LagerSuVz.Assign(IncludeTrailingPathDelimiter(NormDirVz)+'Lafaktu\Lager\'+'LAGERSU.VES',20,1);
  fAssign(fLager,IncludeTrailingPathDelimiter(NormDirVz)+'Lafaktu\Lager\'+'LAGER.DES',SizeOf(ArtikelType));
  if fFileSize(fLager)=0
    then
      begin
        Clear(KontoSatz,SizeOf(KontoSatz));
        fSeek(fLager,0);
        fWrite(fLager,KontoSatz);
        Result:=false;
      end;

  Fix.Load(aLetztenProgStartPruefen);
end;                          {##}

function ProtMessage(const aMessage: string):Boolean;
begin
  if Assigned(ProtokollPtr)
  then ProtokollPtr.Add(aMessage);

  result := false;
end;

function Reorganisieren(aZeitpunkt: TDateTime; aMitFrage, aMitCheck, aQuiet:Boolean; aMessageReceiver: TMessageReceiver = nil):Boolean;             //MD 20.03.2013
var i,j,k,h,m,z,sn,MaxUnterschrift,LastLeer,control : integer;
    b,GenauFlag,FehlerBehoben : boolean;
    st,sh : string;
    anz : array [1..20] of integer;
    Info : TInfoTextanzeige;
    StrukturFeld : array [1..128] of byte;
    KuSatz  : KundenType;
    InfoSatz : InfoBlockType;
    ProbenSatz : ProbenType;
    AnSatz : AnalyseType;
    PSatz : PruefType;
    FaSatz : FaktuType;
    Struktur : StrukturType;
    PaketSatz : PaketType;
    MethodeSatz : MethodeType;
    ZuSatz : ZugriffType;
    buf : array [0..600] of byte;
    s,mProtDatei,mPath    : String;                                                           //XF
    mPathGruen,mPathRot   : String;                                                           //XF
    SR      : TSearchRec;                                                       //XF
    mDatum, mCmpDatum: TDatetime;
    mMessageReceiverHandle: THandle;
    //-----
    procedure Prot(const aDaten: array of string; aReorgProtType: TReorgProtType);
    var
      i: integer;
    begin
      if Assigned(aMessageReceiver)
      then begin
        for i := 0 to Length(aDaten)-1
        do begin
          case aReorgProtType of
              rptStart: aMessageReceiver.Info.Add('Starte Reorganisation von '+aDaten[i]);
              rptEnde: aMessageReceiver.Info.Add('Beende Reorganisation von '+ aDaten[i]);
              else aMessageReceiver.Info.Add(Trim(aDaten[i]));
          end;//if
        end;//for
      end;
    end;
    //-----
begin
  result := true;

  if Assigned(aMessageReceiver)
  then ProtokollPtr := aMessageReceiver.Info
  else ProtokollPtr := nil;

  try
    //XF 18.12.2014 Beginn
    mPathGruen := OrigDirVz + 'LAB-IMPORT\AMPEL.GRUEN';
    mPathRot := OrigDirVz + 'LAB-IMPORT\AMPEL.ROT';
    mPath := mPathRot;
    if FindFirst(mPath, faArchive, SR) = 0
    then begin
      if aMitFrage=true
      then begin
        WinClr('Reorganisierung ist jetzt nicht möglich weil...');
        WinSet('- Probenbegleitschein sind gerade importiert');
        WinSet('- Andere Reorganisierung läuft gerade');
        WinSet(' ');
        WinSet('Ampel-Datei ist ROT');
        WinSet('Bis GRUEN müssen wir warten');
        WinSet(' ');
        WinSet('Bitte, noch Mal versuchen');
        WinShowIcon(0,1,i);
      end;  // Anzeige nicht notwendig
      //
      Prot(['Ampel-Datei ist ROT'], TReorgProtType.rptNormal);
      result := false;
      exit;  //Dürfen nicht reorganisieren
    end;//if

    mPath := mPathGruen;

    try
      if FindFirst(mPath, faArchive, SR) = 0 then  // Beschildern die Reorganisierung
      begin
        mPathRot := ChangeFileExt(mPath, '.ROT');
        RenameFile(mPath, mPathRot);
      end;
      //XF 18.12.2014 Ende
      Clear(anz,SizeOf(anz));
      if not aQuiet
        then
          begin
            Application.CreateForm(TInfoTextanzeige,Info);
            Info.ObenText.Caption:=gx('847:Die Datenverzeichnisse werden neu aufgebaut.');
            Info.SetMax(fFileSize(fKunden) div 128+
                        fFileSize(fLiefer) div 128+
                        fFileSize(fAdress) div 128+
                        fFileSize(fInfoblock) div 128+
                        fFileSize(fProben) div 128+
                        fFileSize(fPvProben) div 128+
                        fFileSize(fPruef) div 128+
                        fFileSize(fFaktu) div 128+
                        fFileSize(fAnalyseart) div 128,gx('848:Auf keinen Fall abbrechen !'));
          end;


      if Assigned(aMessageReceiver)
      then mMessageReceiverHandle := aMessageReceiver.MsgReceiver
      else mMessageReceiverHandle := 0;

      if NetLock(fKunden,
                 -1,
                 0,
                 mMessageReceiverHandle)
      then begin
        try
          Prot([KundenNrVz.FileName,
                KundenSuVz.FileName,
                KundenNaVz.FileName,
                KundenFiVz.FileName],
                TReorgProtType.rptStart);
          KundenNrVz.Init;
          KundenSuVz.Init;
          KundenNaVz.Init;
          KundenFiVz.Init;
          if not KundenNrVz.Lock(ProtMessage) then exit;
          if not KundenSuVz.Lock(ProtMessage) then exit;
          if not KundenNaVz.Lock(ProtMessage) then exit;
          if not KundenFiVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fKunden);
          z:=0;
          for h:=1 to j-1 do
            begin
              if not aQuiet
              then if (h and $7f)=$7f
                then Info.Up;

              fSeek(fKunden,h);
              fRead(fKunden,KuSatz);
              if (KuSatz.Nummer>0) and (KuSatz.Nummer<=99999999)
                then
                  begin
                    z:=z+1;
                    if z<h
                      then
                        begin
                          fSeek(fKunden,z);
                          fWrite(fKunden,KuSatz);
                        end;
                    KundenNrVz.InsertIntTemp(KuSatz.Nummer,z);
                    KundenSuVz.InsertStrTemp(KuSatz.KKuerzel,z);
                    KundenFiVz.InsertStrTemp(KuSatz.Firma,z);
                    for m:=1 to 10 do
                      if Length(Strip(KuSatz.Ansprechpartner[m].Name))>0
                        then KundenNaVz.InsertStrTemp(KuSatz.Ansprechpartner[m].Name,z);
                  end;
            end;
          if z<j-1
          then ftruncate(fKunden,z+1);  // Rest der Datei abschneiden

          Clear(KuSatz,SizeOf(KuSatz));
          fSeek(fKunden,0);
          fWrite(fKunden,KuSatz);
          KundenNrVz.Save;
          KundenSuVz.Save;
          //KundenIsVz.Save;
          KundenNaVz.Save;
          KundenFiVz.Save;
        finally
          KundenNrVz.Unlock;
          KundenSuVz.Unlock;
          //KundenIsVz.Unlock;
          KundenNaVz.Unlock;
          KundenFiVz.Unlock;
          anz[3]:=z;
          NetUnlock(fKunden,-1,0);
          Prot([KundenNrVz.FileName,
                KundenSuVz.FileName,
                KundenNaVz.FileName,
                KundenFiVz.FileName],
                TReorgProtType.rptEnde);
        end;
      end;

      if NetLock(fLiefer,-1,0,mMessageReceiverHandle)
      then begin
        try
          LieferNrVz.Init;
          LieferSuVz.Init;
          if not LieferNrVz.Lock(ProtMessage) then exit;
          if not LieferSuVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fLiefer);
          z:=0;
          Prot([LieferNrVz.FileName,
                LieferSuVz.FileName],
                TReorgProtType.rptStart);
          for h:=1 to j-1 do
            begin
              if not aQuiet
              then if (h and $7f)=$7f
                then Info.Up;

              fSeek(fLiefer,h);
              fRead(fLiefer,KuSatz);
              if (KuSatz.Nummer>0) and (KuSatz.Nummer<=99999999)
                then
                  begin
                    z:=z+1;
                    if z<h
                      then
                        begin
                          fSeek(fLiefer,z);
                          fWrite(fLiefer,KuSatz);
                        end;
                    LieferNrVz.InsertIntTemp(KuSatz.Nummer,z);
                    LieferSuVz.InsertStrTemp(KuSatz.LKuerzel,z);
                  end;
            end;
          if z<j-1
          then ftruncate(fLiefer,z+1);  // Rest der Datei abschneiden

          Clear(KuSatz,SizeOf(KuSatz));
          fSeek(fLiefer,0);
          fWrite(fLiefer,KuSatz);
          LieferNrVz.Save;
          LieferSuVz.Save;
        finally
          LieferNrVz.Unlock;
          LieferSuVz.Unlock;
          anz[6]:=z;
          NetUnlock(fLiefer,-1,0);
          Prot([LieferNrVz.FileName,
                LieferSuVz.FileName],
                TReorgProtType.rptEnde);
        end;
      end;

      if NetLock(fAdress,-1,0,mMessageReceiverHandle)
      then begin
        try
          AdressNrVz.Init;
          AdressSuVz.Init;
          if not AdressNrVz.Lock(ProtMessage) then exit;
          if not AdressSuVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fAdress);
          z:=0;
          Prot([AdressNrVz.FileName,
                AdressSuVz.FileName],
                TReorgProtType.rptStart);
          for h:=1 to j-1 do
            begin
              if not aQuiet
                then if (h and $7f)=$7f
                then Info.Up;

              fSeek(fAdress,h);
              fRead(fAdress,KuSatz);
              if (KuSatz.Nummer>0) and (KuSatz.Nummer<=99999999)
                then
                  begin
                    z:=z+1;
                    if z<h
                      then
                        begin
                          fSeek(fAdress,z);
                          fWrite(fAdress,KuSatz);
                        end;
                    AdressNrVz.InsertIntTemp(KuSatz.Nummer,z);
                    AdressSuVz.InsertStrTemp(KuSatz.LKuerzel,z);
                  end;
            end;
          if z<j-1 then ftruncate(fAdress,z+1);  // Rest der Datei abschneiden
          Clear(KuSatz,SizeOf(KuSatz));
          fSeek(fAdress,0);
          fWrite(fAdress,KuSatz);
          AdressNrVz.Save;
          AdressSuVz.Save;
        finally
          AdressNrVz.Unlock;
          AdressSuVz.Unlock;
          anz[7]:=z;
          NetUnlock(fAdress,-1,0);
          Prot([AdressNrVz.FileName,
                AdressSuVz.FileName],
                TReorgProtType.rptEnde);
        end;
      end;//if

      if NetLock(fZugriff,-1,0,mMessageReceiverHandle) then
      begin
        try
          ZugriffNrVz.Init;
          ZugriffSuVz.Init;
          if not ZugriffNrVz.Lock(ProtMessage) then exit;;
          if not ZugriffSuVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fZugriff);
          z:=0;
          Prot([ZugriffNrVz.FileName,
                ZugriffSuVz.FileName],
                TReorgProtType.rptStart);
          for h:=1 to j-1 do
            begin
              if not aQuiet
                then if (h and $7f)=$7f
                then Info.Up;

              fSeek(fZugriff,h);
              fRead(fZugriff,ZuSatz);
              if (ZuSatz.Nummer>0) and (ZuSatz.Nummer<=99999999)
                then
                  begin
                    z:=z+1;
                    if z<h
                      then
                        begin
                          fSeek(fZugriff,z);
                          fWrite(fZugriff,ZuSatz);
                        end;
                    ZugriffNrVz.InsertIntTemp(ZuSatz.Nummer,z);
                    ZugriffSuVz.InsertStrTemp(ZuSatz.Kurzname,z);
                  end;
            end;
          if z<j-1 then ftruncate(fZugriff,z+1);  // Rest der Datei abschneiden
          Clear(ZuSatz,SizeOf(ZuSatz));
          fSeek(fZugriff,0);
          fWrite(fZugriff,ZuSatz);
          ZugriffNrVz.Save;
          ZugriffSuVz.Save;
        finally
          ZugriffNrVz.Unlock;
          ZugriffSuVz.Unlock;
          anz[13]:=z;
          NetUnlock(fZugriff,-1,0);
          Prot([ZugriffNrVz.FileName,
                ZugriffSuVz.FileName],
                TReorgProtType.rptEnde);
        end;
      end;

      if NetLock(fMethode,-1,0,mMessageReceiverHandle) then
      begin
        try
          MethodeNrVz.Init;
          MethodeSuVz.Init;
          if not MethodeNrVz.Lock(ProtMessage) then exit;
          if not MethodeSuVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fMethode);
          Prot([MethodeNrVz.FileName,
                MethodeSuVz.FileName],
                TReorgProtType.rptStart);
          z:=0;
          for h:=1 to j-1 do
            begin
              if not aQuiet
              then if (h and $7f)=$7f
                then Info.Up;

              fSeek(fMethode,h);
              fRead(fMethode,MethodeSatz);
              if (MethodeSatz.Nummer>0) and (MethodeSatz.Nummer<=99999999)
                then
                  begin
                    z:=z+1;
                    if z<h
                      then
                        begin
                          fSeek(fMethode,z);
                          fWrite(fMethode,MethodeSatz);
                        end;
                    MethodeNrVz.InsertIntTemp(MethodeSatz.Nummer,z);
                    MethodeSuVz.InsertStrTemp(MethodeSatz.Bezeichnung,z);
                  end;
            end;
          if z<j-1 then ftruncate(fMethode,z+1);  // Rest der Datei abschneiden
          Clear(MethodeSatz,SizeOf(MethodeSatz));
          fSeek(fMethode,0);
          fWrite(fMethode,MethodeSatz);
          MethodeNrVz.Save;
          MethodeSuVz.Save;
        finally
          MethodeNrVz.Unlock;
          MethodeSuVz.Unlock;
          anz[11]:=z;
          NetUnlock(fMethode,-1,0);
          Prot([MethodeNrVz.FileName,
                MethodeSuVz.FileName],
                TReorgProtType.rptEnde);
        end;
      end;

      if NetLock(fInfoblock,-1,0,mMessageReceiverHandle) then
      begin
        try
          InfoVz.Init;
          if not InfoVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fInfoblock);
          Prot([InfoVz.FileName],
                TReorgProtType.rptStart);
          z:=0;
          for i:=1 to j-1 do
            begin
              if not aQuiet
              then if (i and $7f)=$7f
                then Info.Up;
              fSeek(fInfoblock,i);
              fRead(fInfoblock,InfoSatz);
              if (InfoSatz.KuNr>0) and (InfoSatz.KuNr<=99999999)
                then
                  begin
                    z:=z+1;
                    if z<i
                      then
                        begin
                          fSeek(fInfoblock,z);
                          fWrite(fInfoblock,InfoSatz);
                        end;
                    InfoVz.InsertStrTemp(GetInfoKey(InfoSatz.KuNr,InfoSatz.Dat),z);
                  end;
            end;
          if z<j-1 then ftruncate(fInfoblock,z+1);  // Rest der Datei abschneiden
          Clear(InfoSatz,SizeOf(InfoSatz));
          fSeek(fInfoblock,0);
          fWrite(fInfoblock,InfoSatz);
          InfoVz.Save;
        finally
          InfoVz.Unlock;
          anz[2]:=z;
          NetUnlock(fInfoblock,-1,0);
          Prot([InfoVz.FileName],
                TReorgProtType.rptEnde);
        end;
      end;

      if NetLock(fStruktur,-1,0,mMessageReceiverHandle) then
      begin
        try
          StrukturVz.Init;
          if not StrukturVz.Lock(ProtMessage) then exit;
          Clear(StrukturFeld,Sizeof(StrukturFeld));
          Prot([StrukturVz.FileName],
                TReorgProtType.rptStart);
          j:=fFileSize(fStruktur);
          z:=0;
          for i:=1 to j-1 do
            begin
              fSeek(fStruktur,i);
              fRead(fStruktur,Struktur);
              k:=0;
              for m:=1 to 5 do
                if Struktur.IP[m]>0 then k:=m else break;
              if (Struktur.Nummer>0) and (k>0)
                then
                  begin
                    z:=z+1;
                    b:=z<i;
                    if Struktur.Nummer<>i
                      then
                        begin
                          Struktur.Nummer:=i;  // ist kein Schlüssel! nur lokal intern verwenden
                          b:=true;
                        end;
                    if Struktur.Stufe<>k
                      then
                        begin
                          Struktur.Stufe:=k;
                          b:=true;
                        end;
                    st:=calls.GetStrukturKey(Struktur); // aus IP lesen
                    if Struktur.Kennung<>st
                      then
                        begin
                          SetStr(st,Struktur.Kennung,Sizeof(Struktur.Kennung));
                          b:=true;
                        end;
                    if b
                      then
                        begin
                          fSeek(fStruktur,z);
                          fWrite(fStruktur,Struktur);
                        end;
                    StrukturVz.InsertStrTemp(Struktur.Kennung,z);
                    if (Struktur.Punkt>=100) and (Struktur.Punkt<=999)
                      then SetFlag(Struktur.Punkt,StrukturFeld);
                  end;
            end;//for
          if z<j-1
          then ftruncate(fStruktur,z+1);  // Rest der Datei abschneiden

          StrukturVz.Save;
        finally
          StrukturVz.Unlock;
          anz[12]:=z;
          NetUnlock(fStruktur,-1,0);
          Prot([StrukturVz.FileName],
                TReorgProtType.rptEnde);
        end;
      end;

      if NetLock(fAnalyseart,-1,0,mMessageReceiverHandle) then
      begin
        try
          StrukturVz.SetQuickFlag(true);
          AnalyseVz.Init;
          if not AnalyseVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fAnalyseart);
          Prot([StrukturVz.FileName],
                TReorgProtType.rptStart);
          z:=0;
          for k:=1 to j-1 do
            begin
              if not aQuiet
              then if (k and $7f)=$7f
                then Info.Up;

              fSeek(fAnalyseart,k);
              fRead(fAnalyseart,AnSatz);
              if (AnSatz.Nummer>0) and (Length(Strip(AnSatz.Oberbegriff))>0) and
                 //(AnSatz.StrukturArt_>0) and (AnSatz.StrukturArt_<=999) and (AnSatz.StrukturArt_ mod 100<>0) and
                 //(Isset(AnSatz.StrukturArt_,StrukturFeld)) and
                 //(StrukturVz.ReadStr(AnSatz.StrukturKey[1])>0) and  // erster Eintrag
                 (AnSatz.AnzahlWerte>0)
                then
                  begin
                    for i:=AnSatz.AnzahlWerte+1 to MaxPruefItems do
                      begin
                        Blank(AnSatz.Teil[i].BezeichnungD,Sizeof(AnSatz.Teil[i].BezeichnungD));
                        Blank(AnSatz.Teil[i].BezeichnungE,Sizeof(AnSatz.Teil[i].BezeichnungE));
                        Blank(AnSatz.Teil[i].EinheitV,Sizeof(AnSatz.Teil[i].EinheitV));
                      end;
                    z:=z+1;
                    if (z<k) or true  // Fehler ausgleichen
                      then
                        begin
                          fSeek(fAnalyseart,z);
                          fWrite(fAnalyseart,AnSatz);
                        end;
                    AnalyseVz.InsertIntTemp(AnSatz.Nummer,z);
                    //if MitDatenCheck then AnStl.Add(Stri(AnSatz.Nummer));
                  end;
            end;
          if z<j-1 then ftruncate(fAnalyseart,z+1);  // Rest der Datei abschneiden
          Clear(AnSatz,SizeOf(AnSatz));
          fSeek(fAnalyseart,0);
          fWrite(fAnalyseart,AnSatz);
          AnalyseVz.Save;
        finally
          AnalyseVz.Unlock;
          StrukturVz.SetQuickFlag(false);
          anz[4]:=z;
          NetUnlock(fAnalyseart,-1,0);
          Prot([StrukturVz.FileName],
                TReorgProtType.rptEnde);
        end;
      end;

      if Netlock(fProben,-1,0,mMessageReceiverHandle) then
      begin
        try
          ProbenVz.Init;
          ProbPiVz.Init;
          ProbPbVz.Init;
          if not ProbenVz.Lock(ProtMessage) then exit;
          if not ProbPiVz.Lock(ProtMessage) then exit;
          if not ProbPbVz.Lock(ProtMessage) then exit;
          LastLeer:=0;
          AnalyseVz.SetQuickFlag(true);
          j:=fFileSize(fProben);
          Prot([ProbenVz.FileName,
                ProbPiVz.FileName,
                ProbPbVz.FileName],
                TReorgProtType.rptStart);
          z:=0;
          for i:=1 to j-1 do
            begin
              if not aQuiet
              then if (i and $7f)=$7f
                then Info.Up;

              fSeek(fProben,i);
              fRead(fProben,ProbenSatz);
              if (ProbenSatz.KundenNummer0>0) and (ProbenSatz.KundenNummer0<=99999999)
                 and
                 (ProbenSatz.PiDat<>0)                     // am 30.04.04 hinzugefügt
                then
                  begin
                    if aMitCheck=false
                      then z:=i
                      else
                        begin
                          z:=z+1;
                          if z<i
                            then
                              begin
                                fSeek(fProben,z);
                                fWrite(fProben,ProbenSatz);
                              end;
                        end;
                    ProbPiVz.InsertStrTemp(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    ProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    if ProbenSatz.KundenNummer1>0
                      then ProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer1,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    if ProbenSatz.KundenNummer2>0
                      then ProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer2,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    for k:=1 to MaxPruefAuftrag do
                      with ProbenSatz.PruefAuftrag[k] do
                        if Art>0
                          then
                            begin
                              if aMitCheck and (AnalyseVz.ReadInt(Art)=0)
                                then
                                  begin
                                    Art:=0; PBDat:=0;
                                    //Art:=ValNr(InputBox('Art ist fehlerhaft','Analyseart bei PI'+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+'-'+stri(k),stri(art)));
                                    fSeek(fProben,z);
                                    fWrite(fProben,ProbenSatz);
                                  end;
                              if PBDat>0
                                then ProbPbVz.InsertStrTemp(GetPiKey(PBDat,PBLfd),z);
                            end;
                  end
                else
                  begin
                    if aMitCheck=false
                      then
                        begin
                          Clear(ProbenSatz,Sizeof(ProbenSatz));
                          ProbenSatz.KundenNummer0:=LastLeer;
                          fSeek(fProben,i);
                          fWrite(fProben,ProbenSatz);
                          LastLeer:=i;
                        end;
                  end;
            end;
          if (z<j-1)
          and aMitCheck
          then ftruncate(fProben,z+1);  // Rest der Datei abschneiden, falls "mit Änderung"

          Clear(ProbenSatz,SizeOf(ProbenSatz));
          ProbenSatz.KundenNummer0:=LastLeer;
          fSeek(fProben,0);
          fWrite(fProben,ProbenSatz);
          AnalyseVz.SetQuickFlag(false);
          ProbenVz.Save;
          ProbPiVz.Save;
          ProbPbVz.Save;
        finally
          ProbenVz.Unlock;
          ProbPiVz.Unlock;
          ProbPbVz.Unlock;
          anz[1]:=z;
          NetUnlock(fProben,-1,0);
          Prot([ProbenVz.FileName,
                ProbPiVz.FileName,
                ProbPbVz.FileName],
                TReorgProtType.rptEnde);
        end
      end;

      if Netlock(fPruef,-1,0,mMessageReceiverHandle)
      then begin
        try
          PruefVz.Init;
          if not PruefVz.Lock(ProtMessage) then exit;
          ProbPiVz.SetQuickFlag(true);
          Prot([ProbPiVz.FileName],
                TReorgProtType.rptStart);
          z:=0;
          j:=fFilesize(fPruef);
          for i:=1 to j-1 do
            begin
              if not aQuiet
              then if (i and $7f)=$7f
                then Info.Up;
              fSeek(fPruef,i);
              fRead(fPruef,PSatz);
              if PSatz.PiDat>0
                then
                  if (aMitCheck=false) or (ProbPiVz.ReadStr(GetPiKey(PSatz.PiDat,PSatz.PiLfd))>0)
                    then
                      begin
                        if aMitCheck=false
                          then z:=i
                          else
                            begin
                              z:=z+1;
                              if z<i
                                then
                                  begin
                                    fSeek(fPruef,z);
                                    fWrite(fPruef,PSatz);
                                  end;
                              //** 29.06.2011 Beginn Fehlerprüfung in der Anfangsphase
                              if false
                              then
                              begin
                               sn:=ProbPiVz.ReadStr(GetPiKey(PSatz.PiDat,PSatz.PiLfd));
                               fSeek(fProben,sn);
                               fRead(fProben,Probensatz);
                               if (Probensatz.PruefAuftrag[PSatz.ULfd].Art<>PSatz.Analyseart) or
                                 (Probensatz.PruefAuftrag[PSatz.ULfd].PaNr<>PSatz.PaNr)
                                then
                                  begin
                                    trace('Fehler bei PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' : lfd.'+Stri(PSatz.ULfd)+
                                          ' PA'+Stri(PSatz.PaNr)+'  PB'+GetPiKey(PSatz.PbDat,PSatz.PbLfd)+'(PB)'+
                                          ' PB'+GetPiKey(Probensatz.PruefAuftrag[PSatz.ULfd].PBDat,Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd)+'(PI)'+
                                          ' An'+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art)+'(PI)'+
                                          ' An'+Stri(PSatz.Analyseart)+'(PB)');
  //MD 20.03.2013 auch wenn nicht mehr aktiv
                                    if not aQuiet
                                      then
                                        begin
                                          WinClr('Lfd.Proben reorganisieren');
                                          WinSet('Zuordnungs-Fehler in PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' gefunden:');
                                          WinSet('im PI-Datensatz steht Analyseart '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art));
                                          WinSet('im PB-Datensatz steht Analyseart '+Stri(PSatz.Analyseart));
                                          WinSet('im PI-Datensatz steht PA-Nr '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].PaNr));
                                          WinSet('im PB-Datensatz steht PA-Nr '+Stri(PSatz.PaNr));
                                          WinSet('Sollen die Sätze angepasst werden ?');
                                          WinShowIcon(3,3,control);
                                        end
                                      else
                                        begin
                                          Trace('Lfd.Proben reorganisieren');
                                          Trace('Zuordnungs-Fehler in PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' gefunden:');
                                          Trace('im PI-Datensatz steht Analyseart '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art));
                                          Trace('im PB-Datensatz steht Analyseart '+Stri(PSatz.Analyseart));
                                          Trace('im PI-Datensatz steht PA-Nr '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].PaNr));
                                          Trace('im PB-Datensatz steht PA-Nr '+Stri(PSatz.PaNr));
                                          Trace('Diese Sätze wurden angepasst !');
                                          control:= 0;
                                        end;
                                    if control=0
                                      then
                                        begin
                                          FehlerBehoben:=true;
                                          PSatz.Analyseart:=Probensatz.PruefAuftrag[PSatz.ULfd].Art;
                                          PSatz.PaNr:=Probensatz.PruefAuftrag[PSatz.ULfd].PaNr;
                                          PSatz.Status:=Probensatz.PruefAuftrag[PSatz.ULfd].Status;
                                          PSatz.GesamtErgebnis:=Probensatz.PruefAuftrag[PSatz.ULfd].PruefErgebnis;
                                          PSatz.PbDat:=Probensatz.PruefAuftrag[PSatz.ULfd].PBDat;
                                          PSatz.PbLfd:=Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd;
                                          fSeek(fPruef,z);
                                          fWrite(fPruef,PSatz);
                                         end;
  //MD 20.03.2013
                                  end;
                              end;
                            end;
                        //** Ende 29.06.2011 Fehlerprüfung in der Anfangsphase
                        PruefVz.InsertStrTemp(GetPruefKey(PSatz.PiDat,PSatz.PiLfd,PSatz.ULfd),z);
                        //if PSatz.PaNr>0
                        //then
                        //PruefPaVz.InsertStrTemp(Rights('00000000'+Stri(PSatz.PaNr),8)+GetPruefKey(PSatz.PiDat,PSatz.PiLfd,PSatz.ULfd),z);
                        anz[5]:=anz[5]+1;
                      end
                    else
  //MD 20.03.2013 Beginn
                      if aQuiet
                        then
                          trace(sx1(gx('849:Probe %1 ex. nicht mehr'),cxPI+GetPiKey(PSatz.PiDat,PSatz.PiLfd)))
                        else begin
                          Zurinfo(sx1(gx('849:Probe %1 ex. nicht mehr'),cxPI+GetPiKey(PSatz.PiDat,PSatz.PiLfd)));
                        end;
  //MD 20.03.2013 Ende
            end;
          if z<j-1 then ftruncate(fPruef,z+1);  // Rest der Datei abschneiden
          ProbPiVz.SetQuickFlag(false);
          PruefVz.Save;
        finally
          PruefVz.Unlock;
          Clear(PSatz,Sizeof(PSatz));
          fSeek(fPruef,0);
          fWrite(fPruef,PSatz);
          Netunlock(fPruef,-1,0);
          Prot([ProbPiVz.FileName],
               TReorgProtType.rptEnde);
        end;
      end;

      if not aQuiet
      then Info.Up;

      if Netlock(fFaktu,-1,0,mMessageReceiverHandle)
      then begin
        try
          // MS: 23.05.2024
          // Nur Datensätze ab 2022 in der Datei belassen.
          // Sonst wird sie zu groß.
          //mCmpDatum := StrToDateTime('01.01.2022 00:00:00:0000');
          FaktuVz.Init;
          if not FaktuVz.Lock(ProtMessage) then exit;
          z:=0;
          j:=fFilesize(fFaktu);
          Netunlock(fPruef,-1,0);
          Prot([FaktuVz.FileName],
               TReorgProtType.rptStart);
          for i:=1 to j-1 do
            begin
              if not aQuiet
              then if (i and $7f)=$7f
                then Info.Up;

              fSeek(fFaktu,i);
              fRead(fFaktu,FaSatz);
    //              s := DatumStri(FaSatz.PiDat);
    //              TryStrToDateTime(s,mDatum);
              if (FaSatz.PaNr>0)
              //and (mDatum >= mCmpDatum) )
              then begin
                z:=z+1;
                if (z<i)
                then begin
                  fSeek(fFaktu,z);
                  fWrite(fFaktu,FaSatz);
                end;//if
                FaktuVz.InsertIntTemp(FaSatz.PaNr,z);
                anz[8]:=anz[8]+1;
              end;//if
            end;
          if z<j-1 then ftruncate(fFaktu,z+1);  // Rest der Datei abschneiden
          FaktuVz.Save;
        finally
          FaktuVz.Unlock;
          Clear(FaSatz,Sizeof(FaSatz));
          fSeek(fFaktu,0);
          fWrite(fFaktu,FaSatz);
          Netunlock(fFaktu,-1,0);
          Prot([FaktuVz.FileName],
               TReorgProtType.rptEnde);
        end;
      end;//if

      if Netlock(fAvProben,-1,0,mMessageReceiverHandle)
      then begin
        try
          AvProbenVz.Init;
          AvProbPiVz.Init;
          if not AvProbenVz.Lock(ProtMessage) then exit;
          if not AvProbPiVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fAvProben);
          Prot([AvProbenVz.FileName,
                AvProbPiVz.FileName],
               TReorgProtType.rptStart);
          z:=0;
          for i:=1 to j-1 do
            begin
              if not aQuiet
              then if (i and $7f)=$7f
                then Info.Up;

              fSeek(fAvProben,i);
              fRead(fAvProben,ProbenSatz);
              if (ProbenSatz.KundenNummer0>0) and (ProbenSatz.KundenNummer0<=99999999)
                 and
                 (ProbenSatz.PiDat<>0)                     // am 30.04.04 hinzugefügt
                then
                  begin
                    z:=z+1;
                    if z<i
                      then
                        begin
                          fSeek(fAvProben,z);
                          fWrite(fAvProben,ProbenSatz);
                        end;
                    AvProbPiVz.InsertStrTemp(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    AvProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    if ProbenSatz.KundenNummer1>0
                      then AvProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer1,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    if ProbenSatz.KundenNummer2>0
                      then AvProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer2,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                  end;
            end;
          if z<j-1 then ftruncate(fAvProben,z+1);  // Rest der Datei abschneiden
          Clear(ProbenSatz,SizeOf(ProbenSatz));
          fSeek(fAvProben,0);
          fWrite(fAvProben,ProbenSatz);
          AvProbenVz.Save;
          AvProbPiVz.Save;
        finally
          AvProbenVz.Unlock;
          AvProbPiVz.Unlock;
          anz[14]:=z;
          NetUnlock(fAvProben,-1,0);
          Prot([AvProbenVz.FileName,
                AvProbPiVz.FileName],
               TReorgProtType.rptEnde);
        end;
      end;//if

      if Netlock(fPvProben,-1,0,mMessageReceiverHandle)
      then begin
        try
          PvProbenVz.Init;
          PvProbPiVz.Init;
          if not PvProbenVz.Lock(ProtMessage) then exit;
          if not PvProbPiVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fPvProben);
          Prot([PvProbenVz.FileName,
                PvProbPiVz.FileName],
               TReorgProtType.rptStart);
          z:=0;
          for i:=1 to j-1 do
            begin
              if not aQuiet
              then if (i and $7f)=$7f
                then Info.Up;

              fSeek(fPvProben,i);
              fRead(fPvProben,ProbenSatz);
              if (ProbenSatz.KundenNummer0>0) and (ProbenSatz.KundenNummer0<=99999999)
                 and
                 (ProbenSatz.PiDat<>0)                     // am 30.04.04 hinzugefügt
                then
                  begin
                    z:=z+1;
                    if z<i
                      then
                        begin
                          fSeek(fPvProben,z);
                          fWrite(fPvProben,ProbenSatz);
                        end;
                    PvProbPiVz.InsertStrTemp(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    PvProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    if ProbenSatz.KundenNummer1>0
                      then PvProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer1,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                    if ProbenSatz.KundenNummer2>0
                      then PvProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer2,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
                  end;
            end;
          if z<j-1 then ftruncate(fPvProben,z+1);  // Rest der Datei abschneiden
          Clear(ProbenSatz,SizeOf(ProbenSatz));
          fSeek(fPvProben,0);
          fWrite(fPvProben,ProbenSatz);
          PvProbenVz.Save;
          PvProbPiVz.Save;
        finally
          PvProbenVz.Unlock;
          PvProbPiVz.Unlock;
          anz[10]:=z;
          NetUnlock(fPvProben,-1,0);
          Prot([PvProbenVz.FileName,
                PvProbPiVz.FileName],
               TReorgProtType.rptEnde);
        end;
      end;//if

      if NetLock(fPaket,-1,0,mMessageReceiverHandle)
      then begin
        try
          PaketVz.Init;
          if not PaketVz.Lock(ProtMessage) then exit;
          j:=fFileSize(fPaket);
          Prot([PaketVz.FileName],
               TReorgProtType.rptStart);
          z:=0;
          for h:=1 to j-1 do
            begin
              if not aQuiet
              then if (h and $7f)=$7f
                then Info.Up;

              fSeek(fPaket,h);
              fRead(fPaket,PaketSatz);
              if (PaketSatz.Nummer>0) and (PaketSatz.Nummer<=99999999)
                then
                  begin
                    z:=z+1;
                    if z<h
                      then
                        begin
                          fSeek(fPaket,z);
                          fWrite(fPaket,PaketSatz);
                        end;
                    PaketVz.InsertIntTemp(PaketSatz.Nummer,z);
                  end;
            end;
          if z<j-1 then ftruncate(fPaket,z+1);  // Rest der Datei abschneiden
          Clear(PaketSatz,SizeOf(PaketSatz));
          fSeek(fPaket,0);
          fWrite(fPaket,PaketSatz);
          PaketVz.Save;
        finally
          PaketVz.Unlock;
          anz[9]:=z;
          NetUnlock(fPaket,-1,0);
          Prot([PaketVz.FileName],
               TReorgProtType.rptEnde);
        end;
      end;

      if not aQuiet
      then Info.Close;

      TReorgLog.StaticInsertLog(aZeitpunkt);

      if Assigned(ProtokollPtr)
      and(ProtokollPtr.Count > 0)
      then begin
        s := IncludeTrailingPathDelimiter(NormDirVz) + 'Reorganisation-Protokolle\';
        ForceDirectories(s);
        ProtokollPtr.Insert(0,'Start '+ FormatDateTime('dd.mm.yyyy hh:nn',aZeitpunkt));
        ProtokollPtr.Add('Ende ' + FormatDateTime('dd.mm.yyyy hh:nn',now));
        ProtokollPtr.Add('');
        mProtDatei := TDatei.StaticUniqueFileName(s,'Reorganisation', '.prot',uqfTag);
        TFile.AppendAllText(mProtDatei,ProtokollPtr.Text);
        TDatei.StaticCheckProtokollOrdner(s, '.prot');
      end;//if

      if aMitFrage=false then exit;  // Anzeige nicht notwendig

      if not aQuiet
      then begin
        WinClr(gx('851:Indexdateien neu angelegt.'));
        WinSet(gx('852:Die Verzeichnisse sind neu aufgebaut worden.'));
        WinSet(gx('853:Folgende Datenmengen sind zur Zeit vorhanden:'));
        WinSet(stri(anz[3])+gx('854: Kunden'));
        WinSet(stri(anz[6])+gx('855: Lieferanten'));
        WinSet(stri(anz[7])+gx('856: Adressen'));
        WinSet(stri(anz[13])+gx('857: Mitarbeiter'));
        WinSet(stri(anz[4])+gx('858: Analysearten'));
        WinSet(stri(anz[11])+gx('859: Methoden'));
        WinSet(stri(anz[10])+gx('860: PV-Proben'));
        WinSet(stri(anz[14])+'API-Proben');
        WinSet(stri(anz[1])+gx('861: Proben'));
        WinSet(stri(anz[5])+gx('862: Einzelanalysen'));
        WinSet(stri(anz[8])+gx('863: Fakturierungs-Datensätze'));
        WinSet(stri(anz[2])+gx('864: Info-Datensätze'));
        WinSet(stri(anz[9])+gx('865: Paketpreis-Datensätze'));
        WinSet(stri(anz[12])+gx('866: Strukturen'));
        WinShowIcon(0,1,i);
      end; //if
    finally
      if FindFirst(mPathRot, faArchive, SR) = 0
      then RenameFile(mPathRot, mPathGruen);
    end;
  finally
    ProtokollPtr := nil;
  end;
end;

//MD 27.09.2011 Beginn
procedure CheckKonsistenz;
var i,j,k,z,mProbenSatzNr,mCmpSatzNr: integer;
    found, FehlerFound : boolean;          //MD 30.09.2011
    mj : TMonatJahr;                       //MD 30.09.2011
    st,sh : astring;
    Info : TInfoTextanzeige;
    ProbenSatz : ProbenType;
    PSatz : PruefType;
    FaSatz : FaktuType;
    mErrStl : TStringlist;
//MD 30.09.2011 Beginn
    procedure ErrStlAdd(st:string);
    begin
      mErrStl.Add(st);
      FehlerFound:=true;
    end;
//MD 30.09.2011 Ende
begin
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.ObenText.Caption:='Die Datenverzeichnisse werden geprüft.';
  Info.SetMax(fFileSize(fProben) div 128+
              fFileSize(fPruef) div 128+
              fFilesize(fFaktu) div 128
              ,'Prüfung der Datenkonsistenz läuft...');

  mErrStl:=TStringlist.Create;
  try
    mErrStl.Sorted := true;
    mErrStl.Duplicates := TDuplicates.dupIgnore;
    AnalyseVz.SetQuickFlag(true);
    ProbenVz.SetQuickFlag(true);
    ProbPiVz.SetQuickFlag(true);
    ProbPbVz.SetQuickFlag(true);
    z:=0;

    ProbenVz.FirstStr(sh,mProbenSatzNr,found);
    while found do
      begin
        z:=z+1;
        if (z and $7f)=$7f then Info.Up;
        fSeek(fProben,mProbenSatzNr);
        fRead(fProben,ProbenSatz);
        if (ProbenSatz.KundenNummer0>0) and (ProbenSatz.KundenNummer0<=99999999)
           and
           (ProbenSatz.PiDat<>0)
          then
            begin
              st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd);

              mCmpSatzNr := ProbPiVz.ReadStr(st);
              if mCmpSatzNr <>mProbenSatzNr
              then ErrStlAdd(Format('Fehler in ProbPiVz für '+st+' -> Satznummer falsch -- ProbPiVz-SatzNr: %d Proben-SatzNr: %d',[mCmpSatzNr,mProbenSatzNr]));            //MD 30.09.2011

              st:=GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd);
              mCmpSatzNr := ProbenVz.ReadStr(st);
              if mCmpSatzNr<>mProbenSatzNr
              then ErrStlAdd(Format('Fehler in ProbenVz für '+st+' -> Satznummer falsch -- ProbenVz-SatzNr: %d Proben-SatzNr: %d',[mCmpSatzNr,mProbenSatzNr]));            //MD 30.09.2011 ');

              if ProbenSatz.KundenNummer1>0
              then begin
                st:=GetProbenKey(ProbenSatz.KundenNummer1,ProbenSatz.PiDat,ProbenSatz.PiLfd);
                mCmpSatzNr := ProbenVz.ReadStr(st);
                if mCmpSatzNr<>mProbenSatzNr
                then ErrStlAdd(Format('Fehler in ProbenVz für '+st+' -> Satznummer falsch -- ProbenVz-SatzNr: %d Proben-SatzNr: %d',[mCmpSatzNr,mProbenSatzNr]));
              end;

              if ProbenSatz.KundenNummer2>0
              then begin
                st:=GetProbenKey(ProbenSatz.KundenNummer2,ProbenSatz.PiDat,ProbenSatz.PiLfd);
                mCmpSatzNr := ProbenVz.ReadStr(st);
                if ProbenVz.ReadStr(st)<>mProbenSatzNr
                then ErrStlAdd(Format('Fehler in ProbenVz für '+st+' -> Satznummer falsch -- ProbenVz-SatzNr: %d Proben-SatzNr: %d',[mCmpSatzNr,mProbenSatzNr]));
              end;

              for k:=1 to MaxPruefAuftrag do
                with ProbenSatz.PruefAuftrag[k] do
                  if Art>0
                    then
                      begin
                        if AnalyseVz.ReadInt(Art)=0
                          then
                            begin
                              ErrStlAdd('Fehler in den Prüfaufträgen bei '+sh+' ('+Stri(k)+'): Analysenart '+Stri(Art)+' ex. nicht'); //MD 30.09.2011
                            end;
                        if PBDat>0
                          then
                            begin
                              st:=GetPiKey(PBDat,PBLfd);
                              mCmpSatzNr := ProbPbVz.ReadStr(st);
                              if mCmpSatzNr <> mProbenSatzNr
                              then ErrStlAdd(Format('Fehler in ProbenVz für '+st+' -> Satznummer falsch -- ProbPbVz-SatzNr: %d Proben-SatzNr: %d',[mCmpSatzNr,mProbenSatzNr]));
                            end;
                      end;
            end
          else ErrStlAdd('Fehler in ProbenVz für '+sh+', Datensatz ist nicht zu finden');      //MD 30.09.2011

        ProbenVz.NextStr(sh,mProbenSatzNr,found);
      end;
    AnalyseVz.SetQuickFlag(false);
    ProbenVz.SetQuickFlag(false);
    ProbPiVz.SetQuickFlag(false);
    ProbPbVz.SetQuickFlag(false);

    //ProbPiVz.SetQuickFlag(true);  nicht festhalten, kann zwischendurch geändert werden
    j:=fFilesize(fPruef);
    for i:=1 to j-1 do
      begin
        if (i and $7f)=$7f then Info.Up;
        fSeek(fPruef,i);
        fRead(fPruef,PSatz);
        if PSatz.PiDat>0
          then
            begin
              sh:=GetPruefKey(PSatz.PiDat,PSatz.PiLfd,PSatz.ULfd);
              if PruefVz.ReadStr(sh)<>i
                then ErrStlAdd('Fehler in PruefVz bei PI'+sh+', Satznummer falsch: <fPruef> = '+stri(i)+'; <PruefVz> = ' + stri(PruefVz.ReadStr(sh)));  //MD 30.09.2011

              st:=GetPiKey(PSatz.PiDat,PSatz.PiLfd);
              mProbenSatzNr:=ProbPiVz.ReadStr(st);
              if mProbenSatzNr=0
                then ErrStlAdd('Fehler in Prüf-Datei: zugehörige PI'+st+' nicht vorhanden')   //MD 30.09.2011
                else
                  begin
                    fSeek(fProben,mProbenSatzNr);
                    fRead(fProben,Probensatz);
                    st:=GetPiKey(PSatz.PiDat,PSatz.PiLfd);
                    if (Probensatz.PruefAuftrag[PSatz.ULfd].Art<>PSatz.Analyseart)
                      then ErrStlAdd('Fehler im Prüfsatz '+sh+': Abweichung Analysenart zur Kopfdatei: <Proben.Art> '+ stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art) + '; <Pruef.Art> = ' + stri(PSatz.Analyseart));  //MD 30.09.2011
                    if (Probensatz.PruefAuftrag[PSatz.ULfd].PaNr<>PSatz.PaNr)
                      then ErrStlAdd('Fehler im Prüfsatz '+sh+': Abweichung Auftrags-Nr zur Kopfdatei: <Proben.PANr> '+ stri(Probensatz.PruefAuftrag[PSatz.ULfd].PaNr) + '; <Pruef.PaNr> = ' + stri(PSatz.PaNr));     //MD 30.09.2011
                  end;
            end;
      end;
    Info.Up;
    j:=fFilesize(fFaktu);
    for i:=1 to j-1 do
      begin
        if (i and $7f)=$7f then Info.Up;
        fSeek(fFaktu,i);
        fRead(fFaktu,FaSatz);
        if FaSatz.PaNr>0
          then
            begin
              if FaktuVz.ReadInt(FaSatz.PaNr)<>i
                then ErrStlAdd('Fehler im PA-Nr-Verzeichnis für PA-Nr. '+Stri(FaSatz.PaNr));   //MD 30.09.2011
            end;
      end;
  //MD 30.09.2011 Beginn
   repeat    // 30.09.2011 zusätzliche Archivprüfung eingebaut
    mj:=GetMonatJahr(InputBox('Monat prüfen','Welchen Monat zusätzlich prüfen?',''));
    if mj>0
    then
    if calls.ArchivExists(mj)
    then
    begin
      OpenArchiv(mj);
      mErrStl.Add('Prüfung des Monats '+GiveMonatStr(mj));  // ohne Fehlerflag setzen
      Info.SetMax(fFileSize(fArProben) div 128+
                  fFileSize(fArPruef) div 128
                  ,'Prüfung der Datenkonsistenz läuft...');

    AnalyseVz.SetQuickFlag(true);
    ArProbenVz.SetQuickFlag(true);
    ArProbPiVz.SetQuickFlag(true);
    ArProbPbVz.SetQuickFlag(true);
    z:=0;

    ArProbenVz.FirstStr(sh,mProbenSatzNr,found);
    while found do
      begin
        z:=z+1;
        if (z and $7f)=$7f then Info.Up;
        fSeek(fArProben,mProbenSatzNr);
        fRead(fArProben,ProbenSatz);
        if (ProbenSatz.KundenNummer0>0) and (ProbenSatz.KundenNummer0<=99999999)
           and
           (ProbenSatz.PiDat<>0)
          then
            begin
              st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd);
              if ArProbPiVz.ReadStr(st)<>mProbenSatzNr
                then ErrStlAdd('Fehler in ArProbPiVz für '+st+', Satznummer falsch');
              st:=GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd);
              if ArProbenVz.ReadStr(st)<>mProbenSatzNr
                then ErrStlAdd('Fehler in ArProbenVz für '+st+', Satznummer falsch');
              if ProbenSatz.KundenNummer1>0
                then
                  begin
                    st:=GetProbenKey(ProbenSatz.KundenNummer1,ProbenSatz.PiDat,ProbenSatz.PiLfd);
                    if ArProbenVz.ReadStr(st)<>mProbenSatzNr
                      then ErrStlAdd('Fehler in ArProbenVz für '+st+', Satznummer falsch');
                  end;
              if ProbenSatz.KundenNummer2>0
                then
                  begin
                    st:=GetProbenKey(ProbenSatz.KundenNummer2,ProbenSatz.PiDat,ProbenSatz.PiLfd);
                    if ArProbenVz.ReadStr(st)<>mProbenSatzNr
                      then ErrStlAdd('Fehler in ArProbenVz für '+st+', Satznummer falsch');
                  end;
              for k:=1 to MaxPruefAuftrag do
                with ProbenSatz.PruefAuftrag[k] do
                  if Art>0
                    then
                      begin
                        if AnalyseVz.ReadInt(Art)=0
                          then
                            begin
                              ErrStlAdd('Fehler in den Prüfaufträgen bei '+sh+' ('+Stri(k)+'): Analysenart '+Stri(Art)+' ex. nicht');
                            end;
                        if PBDat>0
                          then
                            begin
                              st:=GetPiKey(PBDat,PBLfd);
                              if ArProbPbVz.ReadStr(st)<>mProbenSatzNr
                                then ErrStlAdd('Fehler in ArProbPbVz für '+st+', Satznummer falsch');
                            end;
                      end;
            end
          else ErrStlAdd('Fehler in ArProbenVz für '+sh+', Datensatz ist nicht zu finden');

        ArProbenVz.NextStr(sh,mProbenSatzNr,found);
      end;
    AnalyseVz.SetQuickFlag(false);
    ArProbenVz.SetQuickFlag(false);
    ArProbPiVz.SetQuickFlag(false);
    ArProbPbVz.SetQuickFlag(false);

    //ArProbPiVz.SetQuickFlag(true);  nicht festhalten, kann zwischendurch geändert werden
    j:=fFilesize(fArPruef);
    for i:=1 to j-1 do
      begin
        if (i and $7f)=$7f then Info.Up;
        fSeek(fArPruef,i);
        fRead(fArPruef,PSatz);
        if PSatz.PiDat>0
          then
            begin
              sh:=GetPruefKey(PSatz.PiDat,PSatz.PiLfd,PSatz.ULfd);
              if ArPruefVz.ReadStr(sh)<>i
                then ErrStlAdd('Fehler in ArPruefVz bei PI'+sh+', Satznummer falsch: <fArPruef>='+Stri(i)+' <ArPruefVz>='+Stri(ArPruefVz.ReadStr(sh)));

              st:=GetPiKey(PSatz.PiDat,PSatz.PiLfd);
              mProbenSatzNr:=ArProbPiVz.ReadStr(st);
              if mProbenSatzNr=0
                then ErrStlAdd('Fehler in Prüf-Datei: zugehörige PI'+st+' nicht vorhanden')
                else
                  begin
                    fSeek(fArProben,mProbenSatzNr);
                    fRead(fArProben,Probensatz);
                    st:=GetPiKey(PSatz.PiDat,PSatz.PiLfd);
                    if (Probensatz.PruefAuftrag[PSatz.ULfd].Art<>PSatz.Analyseart)
                      then ErrStlAdd('Fehler im Prüfsatz '+sh+': Abweichung Analysenart zur Kopfdatei, Proben.Art='+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art)+' Pruef.Art='+Stri(PSatz.Analyseart));
                    if (Probensatz.PruefAuftrag[PSatz.ULfd].PaNr<>PSatz.PaNr)
                      then ErrStlAdd('Fehler im Prüfsatz '+sh+': Abweichung Auftrags-Nr zur Kopfdatei, Proben.PaNr='+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].PaNr)+' Pruef.PaNr='+Stri(PSatz.PaNr));
                  end;
            end;
      end;
    CloseArchiv;
    end;
   until mj=0;

    Info.Free;
    if FehlerFound=false
      then ZurInfo('Es wurden keine Fehler festgestellt.')
      else
        begin
          st:=Copy(TimeToStr(Now),1,5);
          while Pos(':',st)>0 do Delete(st,Pos(':',st),1);
          st:=NormDirVz+'NETSUB\ERR'+Copy(Datum,9,2)+Copy(Datum,4,2)+Copy(Datum,1,2)+st+'.txt';
          mErrStl.SaveToFile(st);
          ZurInfo('Die Fehler wurden in der Datei '+st+' gespeichert.');
        end;
  finally
    mErrStl.Free;
  end;
end;
//MD 30.09.2011 Ende
//MD 27.09.2011 Ende

procedure CheckInsertFile(var Stl:TStringlist);
var k,p1,l : integer;
    infile : boolean;
    fn : string;
    ast : ansistring;
    hStl : TStringlist;
begin
  ast:=Stl.Text;  // gesamten Text
  infile:=false;
  p1:=0; l:=0;
  k:=0;
  while k<Length(ast) do
   begin
     k:=k+1;
     case ast[k] of
      '<' : begin infile:=true; p1:=k+1; l:=0; end;
      '>' : if infile
              then
                begin
                  infile:=false;
                  if l<60
                    then fn:=Copy(ast,p1,l)
                    else fn:='';
                  if (Length(fn)>0) and (Pos('\',fn)=0)
                    then fn:=NormDirVz+fn;
                  if Length(ast)>20000 then fn:=''; // endlosschleife verhindern
                  if FileExists(fn)
                    then
                      begin
                        Delete(ast,p1-1,l+2);  // Name und Begrenzungszeichen
                        hStl:=TStringlist.Create;
                        hStl.LoadFromFile(fn);
                        Insert(hStl.Text,ast,p1);  // diesen Text einfügen
                        hStl.Free;
                      end;
                end;
      else
        if infile then l:=l+1;
     end;
   end;
  Stl.Text:=ast;
  ast:='';
end;

function GiveSensorikWert(Wert,Sprache:integer) : string;
var j : integer;
       st : string;
       Stl : TStringlist;
begin
  Stl:=TStringlist.Create;
  if FileExists(NormDirVz+'SENSORIK.TXT')   //##
    then Stl.LoadFromFile(NormDirVz+'SENSORIK.TXT'); //##
  if Wert>=Stl.Count
    then st:=''
    else st:=Stl[Wert];
  Stl.Free;
  j:=Pos('|',st);
  if j>0
    then
      if Sprache=1
        then st:=Copy(st,j+1,255) // E=hinterer Teil
        else st:=Copy(st,1,j-1);  // D=vorderer Teil
  Result:=st;
end;

function GiveSensorik1Wert(Wert,Sprache:integer) : string;
var j : integer;
       st : string;
       Stl : TStringlist;
begin
  st:=NormDirVz+'SENSOR1.TXT';  //##
  Stl:=TStringlist.Create;
  if FileExists(st)
    then Stl.LoadFromFile(st);
  if Wert>=Stl.Count
    then st:=''
    else st:=Stl[Wert];
  Stl.Free;
  j:=Pos('|',st);
  if j>0
    then
      if Sprache=1
        then st:=Copy(st,j+1,255) // E=hinterer Teil
        else st:=Copy(st,1,j-1);  // D=vorderer Teil
  Result:=st;
end;

function GivePollenWert(Wert,Sprache:integer) : string;
var i,j : integer;
    st,sh : string;
    Stl : TStringlist;
begin
  Result:='';
  if Wert=0 then exit;
  Stl:=TStringlist.Create;
  if FileExists(NormDirVz+'POLLEN.TXT')  //##
    then Stl.LoadFromFile(NormDirVz+'POLLEN.TXT'); //##
  st:='';
  for i:=0 to Stl.Count-1 do
    if ValNr(Stl[i])=Wert
      then begin st:=Stl[i]; break; end;
  Stl.Free;
  j:=Pos('=',st);
  if j>0 then Delete(st,1,j);
  sh:=st;
  j:=Pos('|',st);
  if j>0
    then
      if Sprache in [1,11]
        then st:=Copy(st,j+1,255) // E=hinterer Teil
        else st:=Copy(st,1,j-1);  // D=vorderer Teil
  j:=Pos('|',st);
  if j>0
    then Delete(Result,j,255);    // Rest wegnehmen, falls ex.
  Result:=Strip(st);
  if Sprache>=10
    then
      begin
        st:=sh;
        j:=Pos('|',st);                 // 10=deutsch|botanisch|Gruppe
        if j>0 then Delete(st,1,j);     // 11=english|botanisch|Gruppe
        j:=Pos('|',st);
        if j>0 then Delete(st,1,j);
        Result:=Result+'|'+Strip(st);   // Rest=botanische Bezeichnung anhängen
      end;
end;

function GivePollenanalyseEintrag(Art,Wert,Sprache:integer) : string; {##}
var i,j : integer;
    st : string;
    Stl : TStringlist;
begin
  if Wert=0
    then
      begin
        if Sprache=1 then Result:='n.d.' else Result:='n.n.';
        exit;
      end;
  case Art of
    11 : st:='POHEFE.TXT';
    12 : st:='POSTAERK.TXT';
    13 : st:='POFARBEN.TXT';
    14 : st:='POKONSIS.TXT';
    15 : st:='POGERUCH.TXT';
    16 : st:='POGESMAK.TXT';
    17 : st:='POTAUELE.TXT';
    18 : st:='POSONST.TXT';
    19 : st:='GRFARBEN.TXT';
    20 : st:='GRGERUCH.TXT';
    21 : st:='GRGESMAK.TXT';
    22 : st:='METALLE.TXT';
    23 : st:='PESTIZID.TXT';  // 18.02.08
    24 : st:='MIBI.TXT';      // 18.02.08
    25 : st:='MINERAL.TXT';   // 18.05.09
    26 : st:='METALLI.TXT';   // 27.05.09
    27 : st:='RUECKSTA.TXT';  // 28.08.09
    28 : st:='FLAVON.TXT';    // 06.11.09
    29 : st:='ALLERGEN.TXT';  // 12.02.10
    30 : st:='ALLERPCR.TXT';  // 04.03.10
    31 : st:='VITAMIN.TXT';   // 13.08.10
    else st:='';
  end;
  st:=NormDirVz+st;
  Stl:=TStringlist.Create;
  if FileExists(st)
    then Stl.LoadFromFile(st);
  st:='';
  for i:=0 to Stl.Count-1 do
    begin
      st:=Stl[i];
      if ValNr(st)=Wert
        then break;
    end;
  Stl.Free;
  j:=Pos('=',st);
  if j>0 then Delete(st,1,j);  // 1=xxx|yyy
  j:=Pos('|',st);
  if j>0
    then
      if Sprache=1
        then st:=Copy(st,j+1,255) // E=hinterer Teil
        else st:=Copy(st,1,j-1);  // D=vorderer Teil
  j:=Pos('|',st);
  if j>0 then Delete(st,j,255); // evtl. Reste entfernen
  Result:=Strip(st);
end;                                                                  {##}

function GiveHefeanteil(Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(11,Wert,Sprache);
end;

function GiveStaerkeanteil(Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(12,Wert,Sprache);
end;

function GiveFarbeWert     (Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(13,Wert,Sprache);
end;

function  GiveKonsistenzWert(Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(14,Wert,Sprache);
end;

function  GiveGeruchWert    (Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(15,Wert,Sprache);
end;

function  GiveGeschmackWert (Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(16,Wert,Sprache);
end;

function GiveTauelemente(Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(17,Wert,Sprache);
end;

function GiveSonstelemente(Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(18,Wert,Sprache);
end;

function GiveGrFarbenWert(Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(19,Wert,Sprache);
end;

function GiveGrGeruchWert(Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(20,Wert,Sprache);
end;

function GiveGrGeschmackWert(Wert,Sprache:integer) : string;
begin
  Result:=GivePollenanalyseEintrag(21,Wert,Sprache);
end;

function GiveSchwermetallWert(Datei,Wert,Sprache:integer) : string;
begin
  case Datei of
    1: Result:=GivePollenanalyseEintrag(22,Wert,Sprache);
    2: Result:=GivePollenanalyseEintrag(23,Wert,Sprache);
    3: Result:=GivePollenanalyseEintrag(24,Wert,Sprache);
    4: Result:=GivePollenanalyseEintrag(25,Wert,Sprache);
    5: Result:=GivePollenanalyseEintrag(26,Wert,Sprache);
    6: Result:=GivePollenanalyseEintrag(27,Wert,Sprache);
    7: Result:=GivePollenanalyseEintrag(28,Wert,Sprache);
    8: Result:=GivePollenanalyseEintrag(29,Wert,Sprache);
    9: Result:=GivePollenanalyseEintrag(30,Wert,Sprache);
    10:Result:=GivePollenanalyseEintrag(31,Wert,Sprache);
    else Result:='';
  end;
end;

function GetKuNrFuerAuftrag(i:integer; var Data:ProbenType) : integer;
begin
  Result:=0;
  if (i>=1) and (i<=MaxPruefAuftrag) and (Data.PruefAuftrag[i].Art>0)
    then
      begin
        Result:=Data.KundenNummer0;
        if Data.PruefAuftrag[i].FuerKunde=1 then Result:=Data.KundenNummer1;
        if Data.PruefAuftrag[i].FuerKunde=2 then Result:=Data.KundenNummer2;
      end;
end;

procedure LoadKunde(Nr : integer; var Satz : KundenType);
begin
  ReadDatenSatz(fKunden,Nr,Satz);
end;

procedure SaveKunde(Nr : integer; var Satz : KundenType);
begin
  //Clear(Satz.Reserve,SizeOf(Satz.Reserve));                                     //MD 31.08.2012 //XF 23.01.2017
  WriteDatenSatz(fKunden,Nr,Satz);
end;

procedure GetKunde(KuNr : integer; var Satz : KundenType);
begin
  ReadDatenSatz(fKunden,KundenNrVz.ReadInt(KuNr),Satz);
end;

procedure GetKundenVerz(var StL : TStringList);
var nr,sn : integer;
    found : boolean;
    Satz  : KundenType;
begin
  StL.Clear;
  KundenNrVz.FirstInt(nr,sn,found);
  while found do
    begin
      ReadDatenSatz(fKunden,sn,Satz);
      StL.Add(Lefts(Stri(Satz.Nummer)+'   ',3)+' '+Strip(Satz.KKuerzel));
      KundenNrVz.NextInt(nr,sn,found);
    end;
end;

procedure LoadLiefer(Nr : integer; var Satz : KundenType);
begin
  ReadDatenSatz(fLiefer,Nr,Satz);
end;

procedure SaveLiefer(Nr : integer; var Satz : KundenType);
begin
  WriteDatenSatz(fLiefer,Nr,Satz);
end;

procedure GetLiefer(KuNr : integer; var Satz : KundenType);
begin
  ReadDatenSatz(fLiefer,LieferNrVz.ReadInt(KuNr),Satz);
end;

procedure LoadAdress(Nr : integer; var Satz : KundenType);
begin
  ReadDatenSatz(fAdress,Nr,Satz);
end;

procedure SaveAdress(Nr : integer; var Satz : KundenType);
begin
  WriteDatenSatz(fAdress,Nr,Satz);
end;

procedure GetAdress(KuNr : integer; var Satz : KundenType);
begin
  ReadDatenSatz(fAdress,AdressNrVz.ReadInt(KuNr),Satz);
end;

procedure LoadPaket(Nr : integer; var Satz : PaketType);
begin
  ReadDatenSatz(fPaket,Nr,Satz);
end;

procedure SavePaket(Nr : integer; var Satz : PaketType);
begin
  WriteDatenSatz(fPaket,Nr,Satz);
end;

procedure GetPaket(KuNr : integer; var Satz : PaketType);
begin
  ReadDatenSatz(fPaket,PaketVz.ReadInt(KuNr),Satz);
end;

procedure OpenParaFix(ListNr : integer; var fs:TFilestream);
var fn : string;
begin
  fs:=nil;
  fn:=NormDirVz+'DEFFP'+Stri(ListNr)+'.DES'; //##
  if FileExists(fn)=false then exit;
  fs:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
end;

function LoadParaFix(SatzNr : integer; var Satz : ParaFixType; var fs:TFilestream):Boolean;
var mx : integer;
begin
  result := false;
  Clear(Satz,Sizeof(Satz));
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  if (SatzNr<0) or (SatzNr>=mx) then exit;
  fs.Position:=SatzNr*Sizeof(Satz);
  fs.Read(Satz,Sizeof(Satz));
  result := true;
end;

procedure SaveParaFix(SatzNr : integer; var Satz : ParaFixType; var fs:TFilestream);
var sn,mx : integer;
    hSatz : ParaFixType;
begin
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  if SatzNr>mx
    then
      begin
        Clear(hSatz,Sizeof(hSatz));
        for sn:=mx to SatzNr do
          begin
            fs.Position:=sn*Sizeof(hSatz);
            fs.Write(hSatz,Sizeof(hSatz));
          end;
      end;
  fs.Position:=SatzNr*Sizeof(Satz);
  fs.Write(Satz,Sizeof(Satz));
end;

//MD 02.12.2011 Beginn
procedure GetParaFix(ListNr : integer; SatzNr : Integer; var Satz : ParaFixType);
var fs:TFilestream;
begin
  OpenParaFix(ListNr, fs);
  LoadParaFix(SatzNr,Satz,fs);
  fs.Free;
end;

procedure OpenParaVar(ListNr : integer; var fs:TFilestream);
var fn : string;
begin
  fs:=nil;
  fn:=NormDirVz+'DEFVP'+Stri(ListNr)+'.DES'; //##
  if FileExists(fn)=false then exit;
  fs:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
end;

procedure LoadParaVar(SatzNr : integer; var Satz : ParaVarType; var fs:TFilestream);
var mx : integer;
begin
  Clear(Satz,Sizeof(Satz));
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  if (SatzNr<0) or (SatzNr>=mx) then exit;
  fs.Position:=SatzNr*Sizeof(Satz);
  fs.Read(Satz,Sizeof(Satz));
end;

procedure SaveParaVar(SatzNr : integer; var Satz : ParaVarType; var fs:TFilestream);
var sn,mx : integer;
    hSatz : ParaVarType;
begin
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  if SatzNr>mx
    then
      begin
        Clear(hSatz,Sizeof(hSatz));
        for sn:=mx to SatzNr do
          begin
            fs.Position:=sn*Sizeof(hSatz);
            fs.Write(hSatz,Sizeof(hSatz));
          end;
      end;
  fs.Position:=SatzNr*Sizeof(Satz);
  fs.Write(Satz,Sizeof(Satz));
end;

procedure OpenParaWer(ListNr : integer; var fs:TFilestream);
var fn : string;
begin
  fs:=nil;
  fn:=NormDirVz+'DEFWP'+Stri(ListNr)+'.DES'; //##
  if FileExists(fn)=false then exit;
  fs:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
end;

procedure LoadParaWer(SatzNr : integer; var Satz : ParaWerType; var fs:TFilestream);
var mx : integer;
begin
  Clear(Satz,Sizeof(Satz));
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  if (SatzNr<0) or (SatzNr>=mx) then exit;
  fs.Position:=SatzNr*Sizeof(Satz);
  fs.Read(Satz,Sizeof(Satz));
end;

procedure SaveParaWer(SatzNr : integer; var Satz : ParaWerType; var fs:TFilestream);
var sn,mx : integer;
    hSatz : ParaWerType;
begin
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  if SatzNr>mx
    then
      begin
        Clear(hSatz,Sizeof(hSatz));
        for sn:=mx to SatzNr do
          begin
            fs.Position:=sn*Sizeof(hSatz);
            fs.Write(hSatz,Sizeof(hSatz));
          end;
      end;
  fs.Position:=SatzNr*Sizeof(Satz);
  fs.Write(Satz,Sizeof(Satz));
end;
//MD 30.11.2011 Beginn
procedure GetParaWer(ListNr : integer; SatzNr : integer; var Satz : ParaWerType);
var fs:TFilestream;
begin
  OpenParaWer(ListNr,fs);
  LoadParaWer(SatzNr,Satz,fs);
  fs.Free;
end;
//MD 30.11.2011 Ende
procedure OpenZusatz(ListNr : integer; var fs:TFilestream);
var fn : string;
begin
  fs:=nil;
  fn:=NormDirVz+'DEFZU'+Stri(ListNr)+'.DES'; //##
  if FileExists(fn)=false then exit;
  fs:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
end;

procedure LoadZusatz(SatzNr : integer; var Satz : ZusatztextType; var fs:TFilestream);
var mx : integer;
begin
  Clear(Satz,Sizeof(Satz));
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  if (SatzNr<0) or (SatzNr>=mx) then exit;
  fs.Position:=SatzNr*Sizeof(Satz);
  fs.Read(Satz,Sizeof(Satz));
end;

procedure SaveZusatz(SatzNr : integer; var Satz : ZusatztextType; var fs:TFilestream);
var sn,mx : integer;
    hSatz : ZusatztextType;
begin
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  if SatzNr>mx
    then
      begin
        Clear(hSatz,Sizeof(hSatz));
        for sn:=mx to SatzNr do
          begin
            fs.Position:=sn*Sizeof(hSatz);
            fs.Write(hSatz,Sizeof(hSatz));
          end;
      end;
  fs.Position:=SatzNr*Sizeof(Satz);
  fs.Write(Satz,Sizeof(Satz));
end;

procedure GetZusatz(ListNr,SatzNr : integer; var Satz : ZusatztextType);
var fs : TFilestream;
begin
  OpenZusatz(ListNr,fs);
  LoadZusatz(SatzNr,Satz,fs);
  FreeAndNil(fs);
end;

procedure GetZusatzStl(ListNr:integer; var Stl:TStringlist; DE: Boolean);      //MD 03.12.2013
var sn,mx : integer;
    fs : TFilestream;
    Satz : ZusatztextType;
begin
  Stl.Clear;
  OpenZusatz(ListNr,fs);
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  for sn:=1 to mx-1 do
    begin
      fs.Position:=sn*Sizeof(Satz);
      fs.Read(Satz,Sizeof(Satz));
      if (Satz.Nummer>0) and (Satz.deaktiviert=0)
        then if DE= True then Stl.Add(Stri(sn)+'='+Strip(Satz.TextD))           //MD 03.12.2013
                         else if Length(Strip(Satz.TextE)) > 2 then Stl.Add(Stri(sn)+'='+Strip(Satz.TextE))          //MD 03.12.2013
                                                               else Stl.Add(Stri(sn)+'='+Strip(Satz.TextD))          //MD 03.12.2013
    end;
  fs.Free;
end;
{//MD 05.11.2013 Beginn
procedure GetZusatzStlEN(ListNr:integer; var Stl:TStringlist);
var sn,mx : integer;
    fs : TFilestream;
    Satz : ZusatztextType;
begin
  Stl.Clear;
  OpenZusatz(ListNr,fs);
  if fs=nil then exit;
  mx:=fs.Size div Sizeof(Satz);
  for sn:=1 to mx-1 do
    begin
      fs.Position:=sn*Sizeof(Satz);
      fs.Read(Satz,Sizeof(Satz));
      if (Satz.Nummer>0) and (Satz.deaktiviert=0)
        then Stl.Add(Stri(sn)+'='+Strip(Satz.TextE));
    end;
  fs.Free;
end;
//MD 05.11.2013 Ende
}

function GetInfoKey(KuNr:integer; Dat:TTag) : string; // 8+8
begin
  Result:=DatumStri(Dat);
  Result:=Rights('00000000'+Stri(KuNr),8)+Copy(Result,7,4)+Copy(Result,4,2)+Copy(Result,1,2);
end;

procedure LoadInfoBlock(Nr : integer; var Satz : InfoblockType);
begin
  ReadDatenSatz(fInfoblock,Nr,Satz);
end;

procedure SaveInfoBlock(Nr : integer; var Satz : InfoblockType);
begin
  WriteDatenSatz(fInfoblock,Nr,Satz);
end;

procedure GetInfoBlock(KuNr : integer; Tag:TTag; var Satz : InfoBlockType);
begin
  ReadDatenSatz(fInfoblock,InfoVz.ReadStr(GetInfoKey(KuNr,Tag)),Satz);
end;

procedure LoadAnalyseart(SatzNr : integer; var Satz : AnalyseType);
begin
  ReadDatenSatz(fAnalyseart,SatzNr,Satz);
end;

procedure SaveAnalyseart(SatzNr : integer; var Satz : AnalyseType);
begin
  WriteDatenSatz(fAnalyseart,SatzNr,Satz);
end;

procedure GetAnalyseart(AnalyseNr : integer; var Satz : AnalyseType);
begin
  ReadDatenSatz(fAnalyseart,AnalyseVz.ReadInt(AnalyseNr),Satz);
end;

procedure LoadErgebnis(SatzNr : integer; var Satz : ErgebnisType);
begin
  if (SatzNr>0) and (SatzNr<fFilesize(fErgebnis))
    then ReadDatenSatz(fErgebnis,SatzNr,Satz)
    else Clear(Satz,Sizeof(Satz));
end;

procedure SaveErgebnis(SatzNr : integer; var Satz : ErgebnisType);
begin
  WriteDatenSatz(fErgebnis,SatzNr,Satz);
end;

procedure LoadErgText(SatzNr : integer; var Satz : ErgTextType);
begin
{ TODO : LoadErgText anpassen }
  if (SatzNr>0) and (SatzNr<fFilesize(fErgebnistext))
    then ReadDatenSatz(fErgebnistext,SatzNr,Satz)
    else Clear(Satz,Sizeof(Satz));
end;

procedure SaveErgText(SatzNr : integer; var Satz : ErgTextType);
begin
  WriteDatenSatz(fErgebnistext,SatzNr,Satz);
end;

procedure LoadZugriff(Nr : integer; var Satz : ZugriffType);
begin
  ReadDatenSatz(fZugriff,Nr,Satz);
end;

procedure SaveZugriff(Nr : integer; var Satz : ZugriffType);
begin
  WriteDatenSatz(fZugriff,Nr,Satz);
end;

procedure GetZugriff(PN : integer; var Satz : ZugriffType);
begin
  ReadDatenSatz(fZugriff,ZugriffNrVz.ReadInt(PN),Satz);
end;

function GetMitarbeiterKuerzel(PN:integer) : string;
var Satz : ZugriffType;
begin
  GetZugriff(PN,Satz);
  Result:=Strip(Satz.Kuerzel);
end;

procedure LoadMethode(SatzNr : integer; var Satz : MethodeType);
begin
  ReadDatenSatz(fMethode,SatzNr,Satz);
end;

procedure SaveMethode(SatzNr : integer; var Satz : MethodeType);
begin
  WriteDatenSatz(fMethode,SatzNr,Satz);
end;

procedure GetMethode(MethodeNr : integer; var Satz : MethodeType);
begin
  ReadDatenSatz(fMethode,MethodeNrVz.ReadInt(MethodeNr),Satz);
end;

procedure LoadStruktur(SatzNr : integer; var Satz : StrukturType);
begin
  ReadDatenSatz(fStruktur,SatzNr,Satz);
end;

procedure SaveStruktur(SatzNr : integer; var Satz : StrukturType);
begin
  WriteDatenSatz(fStruktur,SatzNr,Satz);
end;

procedure GetStruktur(StrukturNr : string; var Satz : StrukturType);
var snr : integer;
begin
  snr:=StrukturVz.ReadStr(StrukturNr);  // 1+2+2+2+3 char als Key
  ReadDatenSatz(fStruktur,snr,Satz);
end;

procedure SetStrukturString(StrukturString:string; var Satz : StrukturType);
var i,j : integer;
    st : string;
const le : array [1..5] of byte = (1,2,2,2,3);
begin
  st:=StrukturString;
  for i:=1 to Length(st) do if Pos(st[i],'0123456789.')=0 then st[i]:=' ';
  st:=NoBlank(st);
  Clear(Satz.IP,Sizeof(Satz.IP));
  Satz.Stufe:=0;
  for j:=1 to 5 do
    begin
      i:=ValNr(st);
      if Length(Stri(i))>le[j] then i:=0;
      Satz.IP[j]:=i;
      if i=0
        then break
        else
          begin
            Satz.Stufe:=j; // ist noch belegt
            i:=Pos('.',st); if i=0 then i:=Length(st);
            if i>0 then Delete(st,1,i);   // vordere Zahl wegnehmen
          end;
    end;
  st:=GetStrukturKey(Satz); // aus IP lesen
  SetStr(st,Satz.Kennung,Sizeof(Satz.Kennung));  // 11 Zeichen
end;

function GetStrukturString(var Satz : StrukturType) : string;
var i : integer;
begin
  Result:='';
  for i:=1 to 5 do
    if Satz.IP[i]>0
      then
        begin
          if i>1 then Result:=Result+'.';
          Result:=Result+Stri(Satz.IP[i]);
        end
      else break;
end;

function GetStrukturKey(var Satz : StrukturType) : string;
var i,mx : integer;
const le : array [1..5] of byte = (1,2,2,2,3);
begin
  Result:=''; mx:=0;
  for i:=1 to 5 do
    if Satz.IP[i]>0
      then begin mx:=i; Result:=Result+Rights('000'+Stri(Satz.IP[i]),le[i]); end
      else break;
  Result:=Stri(mx)+Copy(Result+'0000000000',1,10);
  if mx=0 then Result:='';
end;

function GetStrukturStringAusKey(StrukturKey:string) : string;
var i,j,mx : integer;
    st : string;
const le : array [1..5] of byte = (1,2,2,2,3);
begin
  Result:='';
  st:=StrukturKey;
  if Length(st)<>11 then exit; // kein Key
  mx:=Vali(Copy(st,1,1));
  if (mx<=0) or (mx>5) then exit;
  Delete(st,1,1);  // 1.Stelle = Stufe
  for i:=1 to mx do
    begin
      j:=ValNr(Copy(st,1,le[i]));
      Delete(st,1,le[i]);
      if j>0
        then
          begin
            if i>1 then Result:=Result+'.';
            Result:=Result+Stri(j);
          end
        else break;
    end;
end;

function GetStrukturKeyAusString(StrukturString:string) : string;
var hSatz : StrukturType;
begin
  SetStrukturString(StrukturString,hSatz);
  Result:=hSatz.Kennung;
end;

function GetStrukturLenAusKey(st:string) : integer;
begin
  Result:=Vali(Copy(st,1,1));
end;

function GetPiKey(PiDat:TTag; PiLfd : integer) : string; // 6+3
begin
  Result:=DatumStri(PiDat);
  Result:=Copy(Result,9,2)+Copy(Result,4,2)+Copy(Result,1,2)+
          Rights('000'+Stri(PiLfd),4);   // 6+4 ab 01.12.2010
end;

function GetProbenKey(KuNr:integer; PiDat:TTag; PiLfd : integer) : string; // 8+6+3
begin
  Result:=Rights('00000000'+Stri(KuNr),8)+GetPiKey(PiDat,PiLfd);
end;

function GetPruefKey(PiDat:TTag; PiLfd, AuftragLfd : integer) : string; // 6+3+2
begin
  Result:=GetPiKey(PiDat,PiLfd)+Rights('0'+Stri(AuftragLfd),2)
end;

function SuchPiEintrag(key:string; var snr:integer; var mj:TMonatJahr):boolean;
begin   // suche aus Textbaustein (ohne cxPI) die Satznr und den Archivmonat, true=gefunden, false=nicht vorhanden
  Result:=true;
  if Copy(key,1,cxPIl)=cxPI
    then Delete(key,1,cxPIl);
  key:=Copy(key,1,10); // 10 relevante Stellen hinter PI
  mj:=0;
  { TODO -cPI suchen  : SuchPiEintrag }
//  if ValI(key) <= 0
//  then begin
//    result := false;
//    exit;
//  end;

  snr:=ProbPiVz.ReadStr(key);
  if snr>0 then exit; // gefunden, fertig
  mj:=GetMJ(ValNr(Copy(key,3,2)),ValNr(Copy(key,1,2))+2000);
  OpenArchiv(mj);
  snr:=ArProbPiVz.ReadStr(key);
  if snr>0 then exit; // gefunden, fertig
  snr:=0; mj:=0; // nicht gefunden, ist nicht vorhanden
  Result:=false;
end;

function SuchApiEintrag(key:string; var snr:integer):boolean;
begin   // suche aus Textbaustein (ohne cxPI) die Satznr und den Archivmonat, true=gefunden, false=nicht vorhanden
  Result:=true;
  if Copy(key,1,cxAPIl)=cxAPI
    then Delete(key,1,cxPIl);
  key:=Copy(key,1,10); // 10 relevante Stellen hinter PI
  snr:=AvProbPiVz.ReadStr(key);
  if snr>0 then exit; // gefunden, fertig
  snr:=0;  // nicht gefunden, ist nicht vorhanden
  Result:=false;
end;

function TranslatePassword(st:string) : string;
var i,j : integer;
begin
  for i:=1 to Length(st) do
    begin
      j:=ord(st[i]);
      j:=j xor $ff;
      j:=j shl 4;
      j:=(j and $f0) or (j shr 8);
      st[i]:=chr(j and $ff);
    end;
  Result:=st;
end;

function GetPassword(Leg,Teilnr:integer) : string;
begin
  Result:=Strip(TranslatePassword(Fix.FixData.Kennwort[Leg][Teilnr]));
end;

procedure CheckPruefNummer(snr,Nr:integer; var Data : ProbenType);
var i,sn,PbLfd,PbDat : integer;
    mj,VonMj,BisMj : TMonatJahr;
    found : boolean;
    ky,PbDats : astring;
    PSatz : PruefType;
    s1 : string;
  mErstelleZeitpunktPB: TDateTime;   // beliebig langer String
begin
  mErstelleZeitpunktPB := now;
// XF 09.03.2015 Beginn...
//  if Data.PruefAuftrag[Nr].PBDat=0
  if (Data.PruefAuftrag[Nr].PBDat=0)
      //or (Zugriff.Nummer = 995)                                                //XF 08.04.2016
// XF 09.03.2015 Ende...
    then       // neue PB-Nummer vergeben und in Data und im Prüfsatz eintragen
      begin
        i:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,Nr));
        if i>0
          then
            begin
              fSeek(fPruef,i);
              fRead(fPruef,PSatz);
              if (PSatz.PbDat>0)
                and (Zugriff.Nummer<>995)
                then
                  begin
                    LoadProbe(snr,Data);
                    Data.PruefAuftrag[Nr].PBDat:=PSatz.PbDat;
                    Data.PruefAuftrag[Nr].PBLfd:=PSatz.PbLfd;
                    SaveProbe(snr,Data);
                    s1:=gx('867:Zuordnungsfehler gefunden und behoben!')+#13+
                        gx('868:Es war bereits eine PB-Nummer vergeben, die jedoch im PI-Satz fehlte!')+#0;
                    Application.MessageBox(PChar(s1),
                                           PChar(gx('869:Fehler verhindert')+#0),
                                           mb_Ok or mb_IconWarning);
                    exit;
                  end;
            end;
        PbDat:=DatumVali(KurzDatumStr(Date));

        if DatumTest(DatumStri(PbDat))=0 then exit;  // PC-Fehler, Schrott
        // neu ab 23.06.05: gleichzeitiges Arbeiten absichern im Netz, sonst Doppelvergabe möglich
        PbDats:=GetPiKey(PbDat,0);

        PbLfd:=0;
        ProbPbVz.SetQuickFlag(true); // für Lesen ohne Zugriff vorbereiten
        ProbPbVz.Lock;               // öffnet Datei als Read/Write exclusive
        bisMj:=GetMjAusDat(PbDat);   // Konstruktionsfehler behoben am 1.6.2011
        vonMj:=bisMj-12;
        ky:=PbDats;
        ProbPbVz.SearchStr(ky,sn,found);
        while found do
          begin
            if Copy(ky,1,6)=Copy(PbDats,1,6)
              then
                begin
                  i:=Vali(Copy(ky,7,4));
                  if i>PbLfd then PbLfd:=i;
                end;
            ProbPbVz.NextStr(ky,sn,found);
          end;
        for mj:=VonMj to BisMj do
          if calls.ArchivExists(mj)
            then
              begin
                OpenArchiv(mj);
                ky:=PbDats;
                ArProbPbVz.SearchStr(ky,sn,found);
                while found do
                  begin
                    if Copy(ky,1,6)=Copy(PbDats,1,6)
                      then
                        begin
                          i:=Vali(Copy(ky,7,4));
                          if i>PbLfd then PbLfd:=i;
                        end;
                    ArProbPbVz.NextStr(ky,sn,found);
                  end;
              end;
        if Data.Abgeschlossen=1
          then OpenArchiv(GetMjAusDat(Data.PiDat)); // aktuelles Archiv wieder öffnen
        PbLfd:=PbLfd+1;  // auf nächste freie Nummer setzen

        // XF 09.03.2015 Beginn
        {
        if (Zugriff.Nummer=995) then
          begin
            if Data.PiLfd=230 then PbLfd:=464;
            if Data.PiLfd=234 then PbLfd:=470;
            if Data.PiLfd=238 then PbLfd:=476;
            if Data.PiLfd=243 then PbLfd:=483;
          end;
        }
        // XF 09.03.2015 Ende

        {OpenArchiv(GetMjAusDat(PbDat));   alt, fehlerhaft!!
        repeat
          PbLfd:=PbLfd+1;
          i:=ProbPbVz.ReadStr(GetPiKey(PbDat,PbLfd));       // ohne Lesezugriff, nur im Speicher
          if i=0
            then i:=ArProbPbVz.ReadStr(GetPiKey(PbDat,PbLfd)); // auch im Archiv nachsehen
        until (i=0) or (PbLfd>9999); }
        ProbPbVz.InsertStrTemp(GetPiKey(PbDat,PbLfd),snr);  // temporär hinzufügen, ohne r/w
        ProbPbVz.Save;                                      // r/w abschließen, Datei schließen
        ProbPbVz.UnLock;                                    // überflüssig, nur schöner
        ProbPbVz.SetQuickFlag(false);                       // hebt die ohne-Lese-Funktion wieder auf

       {repeat
          PbLfd:=PbLfd+1;
          i:=ProbPbVz.ReadStr(GetPiKey(PbDat,PbLfd));
        until (i=0) or (PbLfd>999);
        ProbPbVz.InsertStr(GetPiKey(PbDat,PbLfd),snr);  // zeigt auf aktuellen Datensatz in fProbe
        {}
        LoadProbe(snr,Data);
        Data.PruefAuftrag[Nr].PBDat:=PbDat;
        Data.PruefAuftrag[Nr].PBLfd:=PbLfd;

        // XF 09.03.2015 Beginn
        {
        if (Zugriff.Nummer=995) then
          begin
            if Data.PiLfd=230 then Data.PruefAuftrag[Nr].PaNr:=156597;
            if Data.PiLfd=234 then Data.PruefAuftrag[Nr].PaNr:=156597;
            if Data.PiLfd=238 then Data.PruefAuftrag[Nr].PaNr:=156597;
            if Data.PiLfd=243 then Data.PruefAuftrag[Nr].PaNr:=156597;
          end;
        }
        // XF 09.03.2015 Ende

        SaveProbe(snr,Data);    // das Speichern muss sichergestellt sein
        i:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,Nr));
        if i>0
          then
            begin
              fSeek(fPruef,i);
              fRead(fPruef,PSatz);
              PSatz.PbDat:=PbDat;    // trägt die Werte im Prüfsatz ein
              PSatz.PbLfd:=PbLfd;

              // XF 09.03.2015 Beginn
              {
              if (Zugriff.Nummer=995) then
                begin
                  if Data.PiLfd=230 then PSatz.PaNr:=156597;
                  if Data.PiLfd=234 then PSatz.PaNr:=156597;
                  if Data.PiLfd=238 then PSatz.PaNr:=156597;
                  if Data.PiLfd=243 then PSatz.PaNr:=156597;
                end;
              }
              // XF 09.03.2015 Ende

              TPerformanceInfoData.StaticErstelleZeitpunktPB(ValI(TProbe.Static_GetPI(Data)),
                                                             PSatz.Analyseart,
                                                             PSatz.ULfd,
                                                             Calls.ZugriffKomplettName,
                                                             mErstelleZeitpunktPB);

              fSeek(fPruef,i);
              fWrite(fPruef,PSatz);
            end
          else ZurInfo(gx('870:Zuordnungsfehler: die Probendaten existieren nicht. Reorganisieren!'));
      end;
end;

procedure GetPruefung(PiDat:TTag; PiLfd:integer; ULfd:integer; var Satz : PruefType);
var i : integer;
begin
  Clear(Satz,Sizeof(Satz));
  i:=PruefVZ.ReadStr(GetPruefKey(PiDat,PiLfd,ULfd));
  if i<=0 then exit;
  if i<fFilesize(fPruef)
    then
      begin
        fSeek(fPruef,i);
        fRead(fPruef,Satz);
      end;
end;

procedure LoadProbe(Nr : integer; var Satz : ProbenType);
begin
  ReadDatenSatz(fProben,Nr,Satz);
end;

procedure SaveProbe(Nr : integer; var Satz : ProbenType; aProbenAnalysenListe: TProbenAnalysenListe = nil);
var
  mProbeManager: TProbeManager;
//  mDummy: TProbe;
begin
  TraceEx('SaveProbe -> Start',gTraceNummern);
  mProbeManager:= TProbeManager.Create;
  try
    try
      mProbeManager.SpeicherProbeDB(Satz);
  //    mDummy:= TProbe.Create;
  //    try
  //      mDummy.LadisProbe := Satz;
  //      TPrognose.StaticDoPrognose(mDummy,
  //                                 Zugriff.Nummer,
  //                                 false //Ohne Prognose-Protokoll
  //                                 );
  //    finally
  //      mDummy.Free;
  //    end;

      if Assigned(aProbenAnalysenListe)
      then mProbeManager.SpeicherProbenAnalyse(aProbenAnalysenListe)
    finally
      WriteDatenSatz(fProben,Nr,Satz);
      //XF 29.09.2016 Beginn
      AuditTraceProbe(Satz);
      //XF 29.09.2016 Ende
    end;
  finally
    mProbeManager.Free;
  end;
  TraceEx('SaveProbe -> End',gTraceNummern);
end;

procedure GetProbe(PiNr: int64;PbNr,LfdNr : integer; var Satz : ProbenType);
var sn : integer;
begin
  if PiNr>0
    then sn:=ProbPiVz.ReadStr(GetPiKey(PiNr,LfdNr))
    else
      if PbNr>0
        then sn:=ProbPbVz.ReadStr(GetPiKey(PbNr,LfdNr))
        else sn:=0;
  ReadDatenSatz(fProben,sn,Satz);
end;

procedure LoadAvProbe(Nr : integer; var Satz : ProbenType);
begin
  ReadDatenSatz(fAvProben,Nr,Satz);
end;

procedure SaveAvProbe(Nr : integer; var Satz : ProbenType);
begin
  WriteDatenSatz(fAvProben,Nr,Satz);
end;

procedure LoadPvProbe(Nr : integer; var Satz : ProbenType);
begin
  ReadDatenSatz(fPvProben,Nr,Satz);
end;

procedure SavePvProbe(Nr : integer; var Satz : ProbenType);
begin
  WriteDatenSatz(fPvProben,Nr,Satz);
end;

procedure GetPvProbe(PiNr,PbNr,LfdNr : integer; var Satz : ProbenType);
var sn : integer;
begin
  if PiNr>0
    then sn:=PvProbPiVz.ReadStr(GetPiKey(PiNr,LfdNr))
    else sn:=0;
  ReadDatenSatz(fPvProben,sn,Satz);
end;

procedure LoadArProbe(Nr : integer; var Satz : ProbenType);
begin
  ReadDatenSatz(fArProben,Nr,Satz);
end;

procedure SaveArProbe(Nr : integer; var Satz : ProbenType; aProbenAnalysenListe: TProbenAnalysenListe = nil);
var
  mProbeManager: TProbeManager;
begin
  mProbeManager:= TProbeManager.Create;
  try
    mProbeManager.SpeicherProbeDB(Satz);

    if Assigned(aProbenAnalysenListe)
    then mProbeManager.SpeicherProbenAnalyse(aProbenAnalysenListe)
  finally
    mProbeManager.Free;
    WriteDatenSatz(fArProben,Nr,Satz);
  end;
end;

procedure GetArProbe(PiNr: int64; PbNr,LfdNr : integer; var Satz : ProbenType);
var sn : integer;
begin
  if PiNr>0
    then sn:=ArProbPiVz.ReadStr(GetPiKey(PiNr,LfdNr))
    else sn:=0;
  ReadDatenSatz(fArProben,sn,Satz);
end;

//MD 23.04.2012 Beginn
procedure LoadArPruef(Nr : integer; var Satz : PruefType);
begin
  ReadDatenSatz(fArPruef,Nr,Satz);
end;

procedure LoadPruef(Nr : integer; var Satz : PruefType);
begin
  ReadDatenSatz(fPruef,Nr,Satz);
end;
//MD 23.04.2012 Ende

//MD 12.03.2013 Beginn
procedure SavePruef(Nr : integer; var Satz : PruefType);
begin
  WriteDatenSatz(fPruef,Nr,Satz);

end;

procedure SaveArPruef(Nr : integer; var Satz : PruefType);
begin
  WriteDatenSatz(fArPruef,Nr,Satz);
end;
//MD 12.03.2013 Ende

procedure GetArPruefung(PiDat:TTag; PiLfd:integer; ULfd:integer; var Satz : PruefType);
var i : integer;
begin
  Clear(Satz,Sizeof(Satz));
  i:=ArPruefVZ.ReadStr(GetPruefKey(PiDat,PiLfd,ULfd));
  if i<=0 then exit;
  if i<fFilesize(fArPruef)
    then
      begin
        fSeek(fArPruef,i);
        fRead(fArPruef,Satz);
      end;
end;

procedure MovePiLfdToArchiv(PiDat:TTag; PiLfd:integer; var aSatzNr:integer; var ArchivMj:TMonatJahr; aMovePiLfdToArchivFn: TMovePiLfdToArchivFn);
var i,k,ka,sa : integer;
    sh : string;
    mProbe : ProbenType;
    mPrSatz : PruefType;
begin
  ArchivMj:=0;  // meine lokale Variable, die globale darf nicht einfach gesetzt werden!

  if PiDat>0
  then aSatzNr:=ProbPiVz.ReadStr(GetPiKey(PiDat,PiLfd))
  else aSatzNr:=0;

  if aSatzNr=0
  then exit;  // totaler Blödsinn, ex. schon nicht mehr im lfd. Bereich

  if NetLock(fProben,aSatzNr,0)=false
  then exit; // keine Sperre möglich

  try
    LoadProbe(aSatzNr,mProbe);
    ArchivMj:=GetMjAusDat(PiDat);
    OpenArchiv(ArchivMj);

    if not ArProbPbVz.Lock
    then exit;

    if not ArPruefVz.Lock
    then exit;

    for i:=1 to MaxPruefAuftrag
    do begin
      if mProbe.PruefAuftrag[i].Art>0
      then begin
        sh:=GetPruefKey(PiDat,PiLfd,i);
        k:=PruefVz.ReadStr(sh);
        if k>0 then
        begin
          fSeek(fPruef,k);
          fRead(fPruef,mPrSatz);
          InsertIntegerSatz(fArPruef,k,ka);

          if mPrSatz.AbschlussDat=0
          then mPrSatz.AbschlussDat:=DatumVali(Datum);

          WriteDatenSatz(fArPruef,ka,mPrSatz);
          DeleteDatenSatz(fPruef,k);
          ArPruefVz.InsertStrTemp(sh,ka);
          PruefVz.DeleteStr(sh,k);

          if mProbe.PruefAuftrag[i].PBDat>0
          then begin
            sh:=GetPiKey(mProbe.PruefAuftrag[i].PBDat,mProbe.PruefAuftrag[i].PBLfd);
            ArProbPbVz.InsertStrTemp(sh,ka);
            ProbPbVz.DeleteStr(sh,k);
          end;//if
        end;//if
      end;//if
    end;//for

    ArProbPbVz.Save;
    ArPruefVz.Save;
    ArProbPbVz.UnLock;
    ArPruefVz.UnLock;

    if Assigned(aMovePiLfdToArchivFn)
    then aMovePiLfdToArchivFn(mProbe);

    InsertIntegerSatz(fArProben,aSatzNr,sa);
    SaveArProbe(sa,mProbe);
    ArProbenVz.InsertStr(GetProbenKey(mProbe.KundenNummer0,PiDat,PiLfd),sa);

    if mProbe.KundenNummer1>0
    then ArProbenVz.InsertStr(GetProbenKey(mProbe.KundenNummer1,PiDat,PiLfd),sa);

    if mProbe.KundenNummer2>0
    then ArProbenVz.InsertStr(GetProbenKey(mProbe.KundenNummer2,PiDat,PiLfd),sa);

    ProbenVz.DeleteStr(GetProbenKey(mProbe.KundenNummer0,PiDat,PiLfd),aSatzNr);

    if mProbe.KundenNummer1>0
    then ProbenVz.DeleteStr(GetProbenKey(mProbe.KundenNummer1,PiDat,PiLfd),aSatzNr);

    if mProbe.KundenNummer2>0
    then ProbenVz.DeleteStr(GetProbenKey(mProbe.KundenNummer2,PiDat,PiLfd),aSatzNr);

    ArProbPiVz.InsertStr(GetPiKey(PiDat,PiLfd),sa);
    ProbPiVz.DeleteStr(GetPiKey(PiDat,PiLfd),aSatzNr);
  finally
    NetUnlock(fProben,aSatzNr,0);
  end;

  DeleteDatenSatz(fProben,aSatzNr);
  aSatzNr:=sa;
end;

function MovePiArchivToLfd(PiDat:TTag; PiLfd:integer; var aSatzNr:integer; var aArchivMj:TMonatJahr; aMovePiArchivToLfdFn: TMovePiArchivToLfdFn = nil):TReturn;
var i,k,ka,sa : integer;
    sh : string;
    mProbenSatz : ProbenType;
    mPruefSatz : PruefType;
begin
  result := retNotOk;

  if aArchivMj=0
  then begin
    result := retNotArchiv;
    exit;
  end;

  OpenArchiv(aArchivMj);

  if PiDat>0
  then aSatzNr:=ArProbPiVz.ReadStr(GetPiKey(PiDat,PiLfd))
  else aSatzNr:=0;

  if aSatzNr=0
  then begin
    // totaler Blödsinn, ex. schon nicht mehr im Archiv
    result := retNoSatzNr;
    exit;
  end;//if

  if NetLock(fArProben,aSatzNr,0)=false
  then begin
    // keine Sperre möglich
    result := retNoLock;
    exit;
  end;//if

  if Assigned(aMovePiArchivToLfdFn)
  then aMovePiArchivToLfdFn();

  LoadArProbe(aSatzNr,mProbenSatz);
  InsertIntegerSatz(fProben,aSatzNr,sa);   // hier den neuen Speicherplatz anfordern
  for i:=1 to MaxPruefAuftrag
  do begin
    if mProbenSatz.PruefAuftrag[i].Art>0
    then begin
      sh:=GetPruefKey(PiDat,PiLfd,i);
      k:=ArPruefVz.ReadStr(sh);
      if k>0
      then begin
        fSeek(fArPruef,k);
        fRead(fArPruef,mPruefSatz);
        //if PrSatz.AbschlussDat=0 then PrSatz.AbschlussDat:=DatumVali(Datum);
        InsertIntegerSatz(fPruef,k,ka);
        WriteDatenSatz(fPruef,ka,mPruefSatz);
        DeleteDatenSatz(fArPruef,k);
        PruefVz.InsertStr(sh,ka);
        ArPruefVz.DeleteStr(sh,k);
        if mProbenSatz.PruefAuftrag[i].PBDat>0
        then begin
          sh:=GetPiKey(mProbenSatz.PruefAuftrag[i].PBDat,mProbenSatz.PruefAuftrag[i].PBLfd);
          ProbPbVz.InsertStr(sh,sa);   // satznummer ist der PI-Datensatz (korr. 09.06.11)
          ArProbPbVz.DeleteStr(sh,aSatzNr);
        end;//if
      end;//if
    end;//if
  end;//for
  mProbenSatz.Abgeschlossen:=0; // kann nicht mehr als abgeschlossen gelten
  SaveProbe(sa,mProbenSatz);
  ProbenVz.InsertStr(GetProbenKey(mProbenSatz.KundenNummer0,PiDat,PiLfd),sa);

  if mProbenSatz.KundenNummer1>0
  then ProbenVz.InsertStr(GetProbenKey(mProbenSatz.KundenNummer1,PiDat,PiLfd),sa);

  if mProbenSatz.KundenNummer2>0
  then ProbenVz.InsertStr(GetProbenKey(mProbenSatz.KundenNummer2,PiDat,PiLfd),sa);
  ArProbenVz.DeleteStr(GetProbenKey(mProbenSatz.KundenNummer0,PiDat,PiLfd),aSatzNr);

  if mProbenSatz.KundenNummer1>0
  then ArProbenVz.DeleteStr(GetProbenKey(mProbenSatz.KundenNummer1,PiDat,PiLfd),aSatzNr);

  if mProbenSatz.KundenNummer2>0
  then ArProbenVz.DeleteStr(GetProbenKey(mProbenSatz.KundenNummer2,PiDat,PiLfd),aSatzNr);

  ProbPiVz.InsertStr(GetPiKey(PiDat,PiLfd),sa);
  ArProbPiVz.DeleteStr(GetPiKey(PiDat,PiLfd),aSatzNr);
  NetUnlock(fArProben,aSatzNr,0);
  DeleteDatenSatz(fArProben,aSatzNr);
  aSatzNr:=sa;
  aArchivMj:=0;
  result := retOk;
end;


procedure LoadPruefArr(var Satz : ProbenType; var PruefArr:PPruefArrayType);
var i,sn : integer;
begin
  Clear(PruefArr^,Sizeof(PruefArr^));
  for i:=1 to MaxPruefAuftrag do
  begin
    if Satz.PruefAuftrag[i].Art>0 then
    begin
      sn:=PruefVz.ReadStr(GetPruefKey(Satz.PiDat,Satz.PiLfd,i));
      if sn>0 then
      begin
        fSeek(fPruef,sn);
        fRead(fPruef,PruefArr^[i]);
      end
      else
      begin
        OpenArchiv(GetMjAusDat(Satz.PIDat));
        sn := ArPruefVz.ReadStr(GetPruefKey(Satz.PiDat,Satz.PiLfd,i));
        if sn>0 then
        begin
          fSeek(fArPruef,sn);
          fRead(fArPruef,PruefArr^[i]);
        end
      end;

      if (sn > 0) then
        GetBestGrenzen(Satz.PruefAuftrag[i].Art, PruefArr^[i], False);
    end;
  end;//for
end;

procedure PbAnlegen(PiDat:TTag; PiLfd:integer);
var i,sn : integer;
    PiSatz : ProbenType;
    PrSatz : PruefType;
    AnSatz : AnalyseType;
    mPI64: int64;
begin
  TryStrToInt64(GetPiKey(PIDat,PILfd),mPI64);
  GetProbe(PiDat,0,PiLfd,PiSatz); // nur zum Lesen holen, nichts eintragen, nicht speichern
  for i:=1 to MaxPruefAuftrag do
    if PiSatz.PruefAuftrag[i].Art>0
      then
        begin
          sn:=PruefVZ.ReadStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,i));
          if sn=0
            then  // falls noch kein PB-Datensatz angelegt: nun anlegen
              begin
                InsertIntegerSatz(fPruef,PiSatz.PiDat,sn);
                PruefVZ.InsertStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,i),sn);
                Clear(PrSatz,Sizeof(PrSatz));
                Blank(PrSatz.KundenAuftrag,Sizeof(PrSatz.KundenAuftrag));
                PrSatz.PiDat:=PiSatz.PIDat;
                PrSatz.PiLfd:=PiSatz.PILfd;
                PrSatz.StandardTextVerwenden := Byte(true);
                PrSatz.ULfd:=i;  // diese Nummer darf nicht mehr verschoben werden
                PrSatz.Analyseart:=PiSatz.PruefAuftrag[i].Art;
                GetAnalyseart(PrSatz.Analyseart,AnSatz);

                PrSatz.Unterauftrag:=AnSatz.Unterauftrag;  // wird vorbelegt ab 17.01.04
//MD 04.11.2011 Beginn
                if (PrSatz.Unterauftrag = 1)
                  then
                    begin
                      Unterauftragnehmer_ermitteln(PrSatz, PiSatz.KundenNummer0, AnSatz.Nummer);
                    end;
//MD 04.11.2011 Ende

{               if (Main.gKundenAuftrag ='') and (Length(strip(PrSatz.KundenAuftrag)) <> 0)   //MD 16.01.2012
                  then Main.gKundenauftrag := PrSatz.KundenAuftrag                                       //MD 31.01.2012
                  else if (Main.gKundenauftrag <> '') and  (Length(strip(PrSatz.KundenAuftrag)) <> 0)    //MD 31.01.2012
                          then Main.gKundenauftrag := PrSatz.KundenAuftrag                               //MD 31.01.2012
                          else Main.gKundenauftrag := '';
}               SetStr(Main.gKundenauftrag, PrSatz.KundenAuftrag, Sizeof(PrSatz.KundenAuftrag));
                PrSatz.Akkreditiert:=AnSatz.Akkreditiert;  // dto
                if PrSatz.BestGrenzen[1].Eingetragen <> 27 then
                  GetBestGrenzen(PiSatz.PruefAuftrag[i].Art,PrSatz, False);

                fSeek(fPruef,sn);
                fWrite(fPruef,PrSatz);
              end;
        end;
end;

function GetPaNrAusPaList(aIndex: integer;aAuftragType_LaFaktu: AuftragType_LaFaktu):integer;
begin
  if(aIndex > 0)
  and(aIndex <= Length(aAuftragType_LaFaktu.PaList1))
  then result := aAuftragType_LaFaktu.PaList1[aIndex]
  else result := 0;
end;

procedure GetProbeUndPruefArr(PiNr,PiLfd:integer; var Satz : ProbenType; var PruefArr:PPruefArrayType);
var sn : integer;
begin
  sn:=ProbPiVz.ReadStr(GetPiKey(PiNr,PiLfd));
  LoadProbe(sn,Satz);
  LoadPruefArr(Satz,PruefArr);
end;

procedure LoadProbeUndPruefArr(sn:integer; var Satz : ProbenType; var PruefArr:PPruefArrayType);
begin
  LoadProbe(sn,Satz);
  LoadPruefArr(Satz,PruefArr);
end;

procedure LoadArProbeUndPruefArr(sn:integer; var Satz : ProbenType; var PruefArr:PPruefArrayType);
begin
  LoadArProbe(sn,Satz);
  LoadPruefArr(Satz,PruefArr);
end;

procedure LoadKopfText(var Stl:TStringlist; KopfNr:integer);
var fn : string;
    fs : TFileStream;
begin
      Stl.Clear;
      fn:=NormDirVz+gx('871:FORM')+Stri(KopfNr)+'.DES';
      if FileExists(fn)=false then exit;
      try
        fs:=TFileStream.Create(fn,fmShareDenyNone or fmOpenRead);
      except
        exit;
      end;
      Stl.LoadFromStream(fs);
      fs.Free;
end;

function GetUnterschrift(UnterschriftNr:integer) : string;
var Stl : TStringlist;
begin
  Stl:=TStringlist.Create;
  GetStlFromBuffer(Fix.FixData.UnterschriftPruef_,Sizeof(Fix.FixData.UnterschriftPruef_),Stl);
  if (UnterschriftNr>=0) and (UnterschriftNr<Stl.Count)
    then Result:=Stl[UnterschriftNr]
    else Result:='';
  Stl.Free;
  if Rights(Result,1)='*'
    then Delete(Result,Length(Result),1); // hinteres Sternchen = deaktiviert 14.06.10
end;

function  GetLaborgruppe(LaborgruppeNr:integer) : string;
var //i : integer;
    //Stl : TStringlist;
    fs : TFilestream;
    Zusatz : ZusatztextType;
begin
  Result:='';
  if LaborgruppeNr=0 then exit;
  OpenZusatz(3,fs);
  LoadZusatz(LaborgruppeNr,Zusatz,fs);
  fs.Free;
  Result:=Strip(Zusatz.TextD);

  {Stl:=TStringlist.Create;
  if FileExists(NormDirVz+'LABOR.TXT')
    then Stl.LoadFromFile(NormDirVz+'LABOR.TXT');
  for i:=0 to Stl.Count-1 do
    if ValNr(Stl[i])=LaborgruppeNr
      then
        begin
          Result:=Stl[i];
          break;
        end;
  i:=Pos('=',Result);
  if i>0 then Delete(Result,1,i);  // nur Text übrig lassen
  Stl.Free; }
end;

function GetStringAbschnitt(st:string; TeilstringNr:integer) : string;
var i : integer;
begin
  while TeilstringNr>0 do
    begin
      TeilStringNr:=TeilStringNr-1;
      i:=Pos('|',st);
      if i=0 then i:=Length(st);
      Delete(st,1,i);
    end;
  Result:=st;
  i:=Pos('|',Result);
  if i>0 then Delete(Result,i,Length(Result));
  Result:=Strip(Result);
end;

function FrageAbrechnungsbereich(Vorgabe:integer) : integer;
var i : integer;
    st : string;
    ComboAuswahl : TComboAuswahl;
begin
  Application.CreateForm(TComboAuswahl,ComboAuswahl);
  ComboAuswahl.InfoLabel.Caption:=gx('872:Wählen Sie den Abrechnungsbereich aus:');
  ComboAuswahl.ComboBox.Clear;
  for i:=0 to 20 do
    begin
      st:='';
      if Length(st)>0
        then ComboAuswahl.ComboBox.Items.Add(Stri(i)+'='+st);
    end;
  if ComboAuswahl.ComboBox.Items.Count=1
    then                       // es gibt nur den Standard-Abrechnungsbereich
      begin
        Result:=0;             // Ergebnis steht fest
        ComboAuswahl.Free;
        exit;
      end;
  SuchIndexOfBoxInt(ComboAuswahl.ComboBox,Vorgabe);
  ComboAuswahl.ShowModal;
  Result:=ComboAuswahl.Ergebnis;  // -1 bei Abbruch, sonst Stringzeilen-ValNr
  ComboAuswahl.Free;
end;

procedure DokumentFormPerHardcopy(Drucker:TDru; HForm : TForm; TabPage:TPageControl; KopfStr,NrStr:string);
var i,j : integer;
    Bitmap : TBitmap;
    st : string;
    Stl : TStringlist;
begin
  Stl:=TStringlist.Create;
  for i:=0 to HForm.ComponentCount-1 do
    begin
      if hform.Components[i].ClassName='TComboBox'  //##
        then
          with hform.Components[i] as TComboBox do
            if Style=csDropDown
              then
                begin
                  st:=Text;
                  Style:=csDropDownList;
                  Items.Add(st);
                  ItemIndex:=Items.Count-1;
                  Stl.Add(Stri(i));  // Nummer merken, wurde ergänzt
                end;
    end;

  with Drucker do
    begin
      StartPage(2,0,0);
      PrintStand(KopfStr);
      PrintXY(1,4,NrStr);

      TabPage.Width:=TabPage.Width+40;   // Compiler-Fehler ausgleichen
      for i:=0 to TabPage.PageCount-1 do
        begin
          TabPage.ActivePageIndex:=i;
          Delay(0);
          Bitmap:=HForm.GetFormImage;
          {Bitmap.Canvas.CopyRect(Rect(0,0,Width,Height),
                    Self.Canvas,
                    Rect(0,0,Width,Height));}
          j:=TabPage.Top-2;
          if i>0
            then
              begin
                Bitmap.Canvas.CopyRect(
                            Rect(0,0,Bitmap.Width-1,TabPage.Height+6),
                            Bitmap.Canvas,
                            Rect(0,j,Bitmap.Width-1,j+TabPage.Height+6));
                Bitmap.Height:=TabPage.Height+5;
              end;
          j:=Bitmap.Height div 24;
          if i=0 then j:=j+1;
          if PrintNr+j>=72
            then
              begin
                PrintNewpage;
                StartPage(2,0,0);
                PrintStand(KopfStr);
                PrintXY(1,4,NrStr);
              end;
          PrintXY(1,-1,gx('873:Eingabeseite: ')+TabPage.Pages[i].Caption);
          BildXY(8,PrintNr+1,Bitmap,4);
          PrintNr:=PrintNr+j+2;
          Bitmap.Free;
        end;
      TabPage.Width:=TabPage.Width-40;  // Fehler ausgleichen
      TabPage.ActivePageIndex:=0;
      PrintNewpage;
    end;

  for j:=0 to Stl.Count-1 do
    begin
      i:=Vali(Stl[j]);
      with HForm.Components[i] as TComboBox do
        begin
          st:=Text;
          Style:=csDropDown;
          ItemIndex:=-1;
          Items.Delete(Items.Count-1);
          Text:=st;
        end;
    end;
  Stl.Free;
end;

procedure GiveBeraterDaten(BeraterNr:integer;       {##}
                      var Firma,Name,Strasse,Ort,Tel,Fax,Email,Internet:string);
begin
  case BeraterNr of
    0 : begin
          Firma:='Intertek Bremen';
          Name:='Herr Willers';
          Strasse:='Olof-Palme-Str. 8';
          Ort:='28719 Bremen';
          Tel:='0421/657271';
          Fax:='0421/657271';
          Email:='info@intertek.com';
          Internet:='www.intertek.com';
        end;
    else
      begin
          Firma:='ISEB';
          Name:='Dipl.-Inform. E. Suhling';
          Strasse:='Birkenweg 10a';
          Ort:='27721 Ritterhude';
          Tel:='04292/819155';
          Fax:='04292/819156';
          Email:='iseb.suhling@t-online.de';
          Internet:='www.iseb-suhling.de';
      end;
  end;
end;                                                {##}

procedure SuchIndexOfBoxInt(var Box:TComboBox; Nr : integer);
var i : integer;
begin
  try
    with Box do
      begin
        ItemIndex:=0;
        for i:=1 to Items.Count-1 do
          if ValNr(Items[i])=Nr then ItemIndex:= i;
      end;
  except
  end;
end;

procedure SuchIndexOfBoxStr(var Box:TComboBox; st : shortstring);
var i,len : integer;
begin
  len:=Length(st);
  try
    with Box do
      begin
        ItemIndex:=0;
        for i:=1 to Items.Count-1 do
          if Copy(Items[i],1,len)=st then ItemIndex:=i;
      end;
  except
  end;
end;
//MD 10.10.2011 Beginn
procedure SuchIndexOfBoxStrEindeutig(var Box:TComboBox; st : shortstring);
var i{,len} : integer;
begin
//  len:=Length(st);
  try
    with Box do
      begin
        ItemIndex:=0;
        for i:=1 to Items.Count-1 do
          begin
            if Strip(Items[i])=st                                                 //MD 05.11.2013
              then ItemIndex:=i;
          end;
      end;
  except
  end;
end;
//MD 10.10.2011 Ende
procedure UnpackCprFile(fVon,fNach:string);  // mit compress.exe eingepackte Datei.CPR
var i,von,nach : integer;
    pVon,pNach : PChar;
    ReOpenBuff : TOFStruct;
begin
  pVon:=PChar(fVon);
  pNach:=PChar(fNach);
  try
    von:=LZOpenFile(pVon,ReOpenBuff,of_Read);
    nach:=0;
    if FileExists(fNach)
      then DeleteFile(fNach);
    if FileExists(fNach)
      then
        begin
          WinClr(sx1(gx('874:Datei %1 ist nicht löschbar'),fNach));
          WinSet(sx1(gx('875:Die Datei %1 muss vor dem Einspielen des Updates'),fNach));
          WinSet(gx('876:gelöscht werden. Dieses ist durch einen Windows-Fehler z.Zt. nicht möglich.'));
          WinSet(gx('877:Schließen Sie bitte einmal alle Programme, fahren Sie den Computer herunter'));
          WinSet(gx('878:und führen einen Neustart durch. Starten Sie anschließend das LaDIS erneut'));
          WinSet(gx('879:und verlassen es gleich wieder. Dann wird das Einspielen der neuen Version'));
          WinSet(gx('880:sicherlich funktionieren.'));
          WinShowIcon(0,2,i);
          exit;
        end;
    try
      i:=0;
      nach:=LZOpenFile(pNach,ReOpenBuff,of_Create);
      i:=1;
      LZCopy(von,nach);   // zum Auspacken einer Datei
      LZClose(nach);
      i:=3;
    except
      if (i=1) and (nach<>0) then LZClose(nach);
    end;
    if i<3 then DeleteFile(fNach); // falls nicht zum Ende gekommen
    LZClose(von);
    DeleteFile(fVon);
  except
    ZurInfo(sx1(gx('881:Die Datei %1 kann nicht ausgepackt werden.'),fVon));
  end;
end;


procedure TestNet;    {##}
var i,j,k,z,fnr,control : integer;
    mxelem : integer;
    found : boolean;
    c80 : char80;
    st : astring;
    ti1,tim : dword;
    tia : array [1..5] of integer;
    p : pointer;
    TestSuVz : TMVerz;
    Film : TFilmanzeige;
begin
  p:=addr(i); move(p,j,4);
  Application.ProcessMessages;
//  trace('PCnr='+stri(PCnr)+'   AddrData='+stri(j));
  Clear(tia,SizeOf(tia));

//  st:=stri(getcurrentprocessid);
//  trace(st);
//  exit;

  if false
   then
   case pcnr of
    1 : begin
          fassign(fnr,'TEST.DES',10);
          zurinfo('PC1 öffnet zum Lesen');
          fopen(fnr,1);
          zurinfo('PC1 öffnet nun zum Schreiben');
          fopen(fnr,2);
          zurinfo('PC1 öffnet nun allgemein');
          fopen(fnr,0);
          fclose(fnr);
          zurinfo('PC1 hat Datei geschlossen');
          funassign(fnr);
          exit;
        end;
    2 : begin
          fassign(fnr,'TEST.DES',10);
          zurinfo('PC2 öffnet zum Lesen');
          fopen(fnr,1);
          zurinfo('PC2 öffnet nun zum Schreiben');
          fopen(fnr,2);
          zurinfo('PC2 öffnet nun allgemein');
          fopen(fnr,0);
          fclose(fnr);
          zurinfo('PC2 hat Datei geschlossen');
          funassign(fnr);
          exit;
        end;
   end;

    mxelem:=1000;

    WinClr('Geschwindigkeitstest durchführen');
    WinSet('Achtung!');
    WinSet('Dieser Geschwindigkeitstest kann ein bis zwei Minuten dauern.');
    WinSet('Möchten Sie diesen Test wirklich durchführen ?');
    WinShowIcon(1,3,control);
    if control<>0 then exit;

    Application.CreateForm(TFilmanzeige,Film);
    Film.Run(1);

    Main.AktStat('Programm wird getestet...');
    Main.Cursor:=crHourGlass;
    Delay(0);
    TestSuVz:=TMVerz.Create;
    TestSuVz.Assign(normdirvz+'TEST'+stri(pcnr)+'.VES',8,2);
    TestSuVz.Init;

    Main.AktStat('Schlüssel einfügen...');
    blank(c80,sizeof(c80));
    c80[2]:=AnsiChar(chr(64+PCnr));
    st:='GDHCIBAKEF';
    tim:=GetTickCount;
    for j:=1 to 2 do
      begin
        c80[1]:=st[j];
        for i:=1 to mxelem div 10 do TestSuVz.InsertStr(c80,i);
      end;

    ti1:=GetTickCount-tim;
    tia[1]:=ti1;

    Main.AktStat('Schlüssel anfügen...');
    Delay(0);
    TestSuVz.Init;
    TestSuVz.Lock;
    st:='GDHCIBAKEF';
    tim:=GetTickCount;
    WaitNetLock(fnr,-1,0);
    for j:=1 to 10 do
      begin
        c80[1]:=st[j];
        for i:=1 to mxelem div 10 do TestSuVz.insertStrTemp(c80,i);
      end;
    TestSuVz.Save;
    TestSuVz.Unlock;
    NetUnlock(fnr,-1,0);
    ti1:=GetTickCount-tim;
    tia[2]:=ti1;

    Main.AktStat('Schlüssel vorwärts durchsuchen...');
    Delay(0);
    tim:=GetTickCount;
    TestSuVz.FirstStr(st,i,found);
    while found do
      begin
        TestSuVz.nextStr(st,i,found);
      end;
    ti1:=GetTickCount-tim;
    tia[3]:=ti1;
    Main.AktStat('Schlüssel rückwärts durchsuchen...');
    Delay(0);
    tim:=GetTickCount;
    TestSuVz.laststr(st,i,found);
    while found do
      begin
        TestSuVz.backstr(st,i,found);
      end;
    ti1:=GetTickCount-tim;
    tia[4]:=ti1;
    Main.AktStat('Schlüssel löschen...');
    Delay(0);
    blank(c80,sizeof(c80));
    c80[2]:=AnsiChar(chr(64+PCnr));
    st:='GDHCIBAKEF';
    tim:=GetTickCount;
    for j:=1 to 10 do
      begin
        c80[1]:=st[j];
        for i:=1 to mxelem div 10 do
          begin
            TestSuVz.deleteStr(c80,i);
          end;
      end;
    ti1:=GetTickCount-tim;
    tia[5]:=ti1;
    Main.AktStat('auf Fehler prüfen...');
    Delay(0);
    z:=0;
    TestSuVz.firstStr(st,i,found);
    while found do
      begin
        z:=z+1;
        TestSuVz.nextStr(st,i,found);
      end;
    if z>0 then trace('Fehler: im Feld verblieben='+stri(z));
    Main.AktStat('Test beendet...');
    Film.Ende;
    Film.Free;
    Main.Cursor:=crDefault;

    WinClr('Geschwindigkeitstest durchgeführt');
    WinSet('Fertig.');
    WinSet('Test mit '+stri(mxelem)+' Schlüsseln durchgeführt.');
    WinSet('Die Zeitdauer ist '+stri(tia[1])+' / '+stri(tia[2])+' / '+
           stri(tia[3])+' / '+stri(tia[4])+' / '+stri(tia[5])+' msec.');
    k:=0; for i:=1 to 5 do k:=k+tia[i];
    WinSet('Dieser Test dauerte '+strr(round(k/1000))+' Sekunden.');
    WinSet('Zum Vergleich: ein PC mit einem Pentium-233-MMX benötigt');
    WinSet('  - ohne Netzwerk-Funktion ca. 35 Sekunden.');
    WinSet('  - mit Netzwerk-Funktion ca. 90 Sekunden');
    WinShowIcon(0,1,control);

    TestSuVz.Unassign;
    TestSuVz.Free;
    Main.AktStat('');
end;                  {##}

function VerbrauchePaNr : integer;
var i,zz,PaNr : integer;
    st : string;
    fs : TFilestream;
begin
  Result:=0;
  st:=NormDirVz+'PANR.DES';  //##
  if FileExists(st)=false
    then
      begin
        ZurInfo(gx('882:Die Prüfauftrag-Nummer muss in den Hilfsprogrammen eingerichtet werden!'));
        exit;
      end;
  PaNr:=0;
  zz:=0;  // als Durchlaufzähler
  repeat
          i:=0;
          fs:=nil;
          try
            fs:=TFileStream.Create(st,fmOpenReadWrite or fmShareExclusive);
            i:=1;
            fs.Position:=0;
            fs.Read(PaNr,4);
            i:=2;
            PaNr:=PaNr+1;
            fs.Position:=0;
            fs.Write(PaNr,4);
            FlushFileBuffers(fs.Handle);
            i:=3;
            fs.Free;
            i:=4;
          except
            on EFOpenError do begin Sleep(100); zz:=zz+1; end    // auf Zugriff warten
            else
              begin
                case i of
                  0 : trace(gx('883:Fehler beim Öffnen, R/W nicht möglich'));
                  1 : trace(gx('884:geöffnet, aber read nicht möglich'));
                  2 : trace(gx('885:gelesen, aber write nicht möglich'));
                  3 : trace(gx('886:r/w ok, aber schließen nicht möglich'));
                end;
                zz:=zz+1;
                Sleep(100);
                if fs<>nil then fs.Free;
              end;
          end;
  until (PaNr>0) or (zz>20);  // max. 2 Sekunden warten oder Nr ok
  Result:=PaNr;
end;

procedure FaktuAnlegen(PaNr,KuNr:integer; PIDat:TTag);
var sn : integer;
    FaSatz : FaktuType;
begin
  try
    sn:=FaktuVz.ReadInt(PaNr);
    DeleteDatenSatz(fFaktu,310788);
    DeleteDatenSatz(fFaktu,311867);

    if sn=0 then        // neuen Faktusatz anlegen
    begin
      InsertIntegerSatz(fFaktu,PaNr,sn);
      FaktuVz.InsertInt(PaNr,sn);
      Clear(FaSatz,Sizeof(FaSatz));
    end else
    begin
      fSeek(fFaktu,sn);
      fRead(fFaktu,FaSatz);
    end;

    FaSatz.PaNr:=PaNr;
    FaSatz.KuNr:=KuNr;
    FaSatz.PiDat:=PiDat;

    if FaSatz.PaDat=0
    then FaSatz.PaDat:=DatumVali(Datum);  // neu ab 28.11.2005, Tagesdatum bei älteren PI-Nachuntersuch.

//    TLafaktuManager.StaticNeuLafaktu(FaSatz.PaNr,
//                                     FaSatz.KuNr,
//                                     TConvertDatum.StaticIntDateToDateTime(FaSatz.PaDat),
//                                     TConvertDatum.StaticIntDateToDateTime(FaSatz.PiDat));

    fSeek(fFaktu,sn);
    fWrite(fFaktu,FaSatz);
  except
    on E:Exception
    do raise Exception.Create('Fehler in "FaktuAnlegen"'+#13#10+E.Message);
  end;
end;

procedure SchwermetalleFragen(WerteDatei:integer; var AnSatz:AnalyseType; var PSatz:PruefType; aSatzInit : TStringlist; aDirektUebernahme : Boolean = false);
var i,j,k,h,z,m,zz : integer;
    b : boolean;
    st : string;
    SelEin : TSelEingabe;
    ParaFix : ParaFixType;
    fs : TFilestream;
    Stl : TStringlist;
    mParameterData: TParameterData;
begin
  mParameterData:= TParameterData.Create(nil);
  try
    Application.CreateForm(TSelEingabe,SelEin);
    //SelEin.Add(true,'test');
    mParameterData.LadeFixParaEx(WerteDatei);
    OpenParaFix(WerteDatei,fs);
    LoadParaFix(0,ParaFix,fs);
    st:=Strip(ParaFix.TextD);
    zz:=0;
    for i:=1 to MaxPruefItems do
      if AnSatz.Teil[i].FixListeNr=WerteDatei then zz:=zz+1;
    SelEin.InfoLabel.Caption:=gx('887:Markieren Sie in dieser Tabelle die Auswahl ')+st+gx('888: (max.')+Stri(zz)+').';
    SelEin.Caption:='Auswahl für '+Stri(AnSatz.Nummer)+' '+Strip(AnSatz.Oberbegriff);                 //XF 25.10.2016
    Stl:=TStringlist.Create;
    for j:=1 to (fs.Size div Sizeof(ParaFix))-1 do
      begin
        fs.Position:=j*Sizeof(ParaFix);
        fs.Read(ParaFix,Sizeof(ParaFix));
        h:=ParaFix.Nummer;
        if h>0
          then Stl.Add(Lefts(ParaFix.TextD,10)+lefts(ParaFix.Vorgaben.Einheit,10)+Stri(j));  // Name + Position      //MD 19.02.2013
      end;
    Stl.Sort; // nach Name sortieren, evtl. steuerbar über irgendein Kennzeichen, ob num/alpha sortierte Liste
    for k:=0 to Stl.Count-1 do
      begin
        j:=Vali(Copy(Stl[k],21,6));     // Position lesen  //MD 19.02.2013
        fs.Position:=j*Sizeof(ParaFix);
        fs.Read(ParaFix,Sizeof(ParaFix));
        h:=ParaFix.Nummer;

        if h>0
          then
            begin
              b:=false;
              for i:=1 to MaxPruefItems do
                if (AnSatz.Teil[i].FixListeNr=WerteDatei) and   // nur zu prüfende Felder nachsehen
                   (PSatz.Messwert[i].FixListItem=h)            // dieser Wert ist bereits eingetragen
                  then b:=true;

              if mParameterData.qrFixParaEx.Locate('Nummer',ParaFix.Nummer,[])
              then st := mParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString
              else st:=GetStringAbschnitt(Strip(ParaFix.TextD),0);
              //
              //st:=Stri(ParaFix.Nummer)+' '+Strip(st)+'    '+ParaFix.Vorgaben.Einheit;     //MD 19.02.2013
              st:=Stri(ParaFix.Nummer)+' '+Strip(st);
              st:=Strip(st)+'    '+ParaFix.Vorgaben.Einheit;
              if (ParaFix.Vorgaben.MaxWertNb > 0.0) then
              begin
                st:=Strip(st)+'   / n.b. '+Strr(ParaFix.Vorgaben.MaxWertNb);
              end;
              //
              if b or (ParaFix.deaktiviert=0)then  // deaktivierte nur zeigen, wenn bereits ausgewählt
              begin
                SelEin.Add(b,st);
                if(WerteDatei in [14,16])and Assigned(aSatzInit) then
                begin
                  if aSatzInit.IndexOf(IntToStr(ParaFix.Nummer)) > -1 then
                    SelEin.CheckBox.Checked[SelEin.CheckBox.Items.Count-1] := true;
                end;
              end;
            end;
      end;

    // MS 14.02.2018
    // Bei CSM-Import werden die Parameter vorbelegt und direkt übernommen.
    // Daher ist ein Formular nicht nötig und die Übernahme kann sofort erfolgen.
    if aDirektUebernahme then
      SelEin.OkButton.Click
    else
      SelEin.ShowModal;

    if SelEin.Ergebnis=1
      then
        begin
          for i:=1 to MaxPruefItems do
           if (AnSatz.Teil[i].FixListeNr=WerteDatei) and   // nur zu prüfende Felder nachsehen
              (PSatz.Messwert[i].FixListItem>0)            // dieser Wert ist bereits eingetragen
            then
              begin
                z:=0;
                for j:=0 to SelEin.CheckBox.Items.Count-1 do
                  if (ValNr(SelEin.CheckBox.Items[j])=PSatz.Messwert[i].FixListItem) and
                     SelEin.CheckBox.Checked[j]
                    then begin z:=i; break; end;
                if z=0
                  then Clear(PSatz.Messwert[i],Sizeof(PSatz.Messwert[i])); // nicht mehr gewünschte löschen
              end;
          for j:=0 to SelEin.CheckBox.Items.Count-1 do
            if SelEin.CheckBox.Checked[j]
              then
                begin
                  m:=ValNr(SelEin.CheckBox.Items[j]);
                  z:=0;
                  for i:=1 to MaxPruefItems do
                    if (AnSatz.Teil[i].FixListeNr=WerteDatei) and   // nur zu prüfende Felder nachsehen
                       (PSatz.Messwert[i].FixListItem=m)            // suchen, ob schon vorhanden
                    then begin z:=i; break; end;                    // ja, gefunden
                  if z=0
                    then   // nicht vorhanden
                      for i:=1 to MaxPruefItems do
                        if (AnSatz.Teil[i].FixListeNr=WerteDatei) and   // nur zu prüfende Felder nachsehen
                           (PSatz.Messwert[i].FixListItem=0)  // leeren Satz gefunden
                          then begin PSatz.Messwert[i].FixListItem:=m; z:=i; break; end; // eingetragen
                  if z=0
                    then
                      begin
                        ZurInfo(sx1(gx('889:Die Auswahl %1 kann nicht gespeichert werden.'),SelEin.CheckBox.Items[j]));
                      end;
                end;
        end;
    SelEin.Free;
  finally
    mParameterData.Free;
  end;
end;

procedure DruckeProbenPruefauftrag(aPaNr,
                                   aKuNr,
                                   aArt:integer;
                                   aPiDat:TTag;
                                   var aDrucker:TDru;
                                   aDoPA_BemerkungPrc: TDoPA_BemerkungPrc;
                                   aGetPA_BemerkungFn: TGetPA_BemerkungFn;
                                   aSaveProbenListe: TSaveProbenAnalysenListe;
                                   aProbenAnlysenListe: TProbenAnalysenListe;
                                   aHoleProbenAnalysePA_BemerkungDB: THoleProbenAnalysePA_BemerkungDB;
                                   aDoPruefauftragGedrucktAm: TDoPruefauftragGedrucktAm;
                                   aPruefauftragModus: TPruefauftragModus);
var i,j,m,p,k,mx,my,myMerk,zx,snr,sn,snf,z1,z2,zz,MinPrintNr,lfdsnr : integer;
    found,ok,b : boolean;
    s,st,sh,SuchStr : astring;
    ms,hs : TMemorystream;
    Stl,hStl : TStringlist;
    mProbenSatz : ProbenType;
    mDocuwarePara: TDocuwarePara;
    PrSatz : PruefType;
    KuSatz : KundenType;
    mAnSatz : AnalyseType;
    FaSatz : FaktuType;
    ZaehlArray : array [1..100] of record Pruefart : integer; Count:word; end;
    DrKuAuftrNr: Boolean;
    mParameterData: TParameterData;

    procedure Kopf;
    var my : integer;
        bm : TBitmap;
    begin
      with aDrucker do
        begin
          StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);

          mDocuwarePara := TDocuwarePara.Create;
          try
            mDocuwarePara.DocuwareTyp := TDocuwareTyp.dwtPruefauftrag;
            mDocuwarePara.Drucker := aDrucker;
            mDocuwarePara.LadisFaktu := FaSatz;
            mDocuwarePara.LadisProbe := mProbenSatz;
            mDocuwarePara.PaNr := IntToStr(aPaNr);
            TDocuware.StaticPrepForDocuware(mDocuwarePara);
          finally
            mDocuwarePara.Free;
          end;

          SetSchrift(78,0,0,'Arial');
          //RahmenXY(1,2,80,4,1,0,0);
          SetStyle(0,1,0);
          PrintXYreal(23,2.5,gx('890:Prüfauftrag Nr. ')+Stri(aPaNr));

          SetStyle(0,-1,0);
          if KuSatz.PBstempeln=1
            then
              begin
                Printword('  -  ');
                SetStyle(0,1,0);
                Printword(gx('891:PB STEMPELN'));
                SetStyle(0,-1,0);
              end;
          if true  // ab 20.12.06 für Dokumentensystem nur Test für PAs
          then     // ab 04.02.07 jetzt immer mit ausgeben
          if Fix.FixData.BarcodePb=1
            then
              begin
                st:=Stri(aPaNr);
                bm:=MakeBarcode('PA',st);
                SetSchrift(25,0,0,'');
                BildXY(2,2.2,bm,2.2);
                BildXYalternativ(2,2.2,bm,2.2);
                PrintXYreal(4,4.5,'PA'+st);  // PI-ähnlich und Nr
                bm.Free;
              end;
          SetSchrift(32,0,0,'');
          SetStyle(0,1,0);
          PrintXYreal(2,5.3,gx('5372:Kunden-Kürzel'));
          SetStyle(0,-1,0);
          PrintXYreal(2,6.2,Strip(KuSatz.KKuerzel));

          if (KuSatz.RechZeit_u_koPBn > 4) then
          begin
            PrintXYreal(2,7.1,gx('5818:Keine original Prüfberichte erforderlich'));
          end;

          SetSchrift(40,0,0,'');
          PrintNr:=8;
          if zz<45 then PrintNr:=PrintNr+1;
          if zz<40 then PrintNr:=PrintNr+1;
          if zz<35 then PrintNr:=PrintNr+1;

          my:=PrintNr;
          PrintXY(66,my+2,gx('892:Seite ')+Stri(PrintPagenr));
          PrintXY(66,my+3,gx('893:Kd-Nr. ')+Stri(KuSatz.Nummer));
          //
          //XF 16.04.2015 Beginn --> Datum & Sachb. 1 Zeile nach oben und Kd-Auftr unten Sachb.
          PrintXY(66,my+4,gx('894:Datum ')+DatumStri(FaSatz.PaDat));
          PrintXY(66,my+5,gx('5698:Sachb. ')+Zugriff.Kuerzel);
          myMerk:=my + 6;
          //XF 16.04.2015 Ende
          //
          //
          SetSchrift(32,0,0,'');                                                //MD 12.12.2013
          SetStyle(0,1,0);
          PrintXY(2,PrintNr,gx('895:Auftraggeber: '));
          SetStyle(0,-1,0);
          SetSchrift(40,0,0,'');
          PrintNewline;
          PrintXY(2,PrintNr,Strip(KuSatz.Firma));
          PrintNewline;
          if Length(Strip(KuSatz.Zusatz1))>0
            then
              begin
                PrintXY(2,PrintNr,Strip(KuSatz.Zusatz1));
                PrintNewline;
              end;
          if Length(Strip(KuSatz.Zusatz2))>0
            then
              begin
                PrintXY(2,PrintNr,Strip(KuSatz.Zusatz2));
                PrintNewline;
              end;
          PrintXY(2,PrintNr,Strip(KuSatz.KStrasse));
          PrintNewline;
          st:=Strip(KuSatz.Plz);
          if Length(st)>0 then st:=st+' ';
          PrintXY(2,PrintNr,st+Strip(KuSatz.Ort));
          PrintNewline;
          PrintXY(2,PrintNr,Strip(LandausLandKz(KuSatz.LandKz, true)));               //MD 03.12.2013
          PrintNewline;
          SetSchrift(38,0,0,'');
          //RahmenXY(1,6,80,PrintNr-1,1,0,0);
        end;
    end;

    procedure BlockUeberschrift;
    begin
      with aDrucker do
        begin
          RahmenXY(1,PrintNr,85,PrintNr+1,4,0,0);
          RahmenXY(7,PrintNr,18,PrintNr+1,1,0,0);
          RahmenXY(42,PrintNr,71,PrintNr+1,1,0,0);                              //MD 13.01.2012 war 49
          PrintXY(2,PrintNr,gx('896:lfd.Nr.'));
          PrintXY(8,PrintNr,gx('897:Unsere Nr.'));
          PrintXY(20,PrintNr,gx('898:Probenbez. Auftraggeber'));
          PrintXY(44,PrintNr,gx('899: Prüfauftrag'));                           //MD 13.01.2012 war 51
          //PrintXY(73,PrintNr,'Methode');
          PrintXY(73,PrintNr,gx('900:Wenn-Dann'));
          PrintNr:=PrintNr+2;
        end;
    end;

    procedure ShowBlock(Nr:integer);
    var i,j,k,m,h,my,myy,MerkSchrift : integer;
        b : boolean;
        st,sh : ansistring;
        Stl : TStringlist;
        StlWD : TStringlist;
        AnSatz : AnalyseType;
        ParaFix : ParaFixType;
        fs : TFilestream;
        mPI: Int64;
        procedure Textzeile(st:string; fett:integer);
        var i,j,k : integer;
        begin
          if Fett=1 then aDrucker.SetStyle(1,0,0);
          repeat
            st:=Strip(st);
            k:=Length(st);
            while GetArialTextLen(38,fett,0,0,Copy(st,1,k))>1.80 do k:=k-1;     //MD 13.01.2012 war 2.44
            if k<Length(st)
              then   // gekürzter Ausdruck
                begin
                  j:=0;
                  for i:=1 to k do if st[i]=' ' then j:=i;
                  if j>0 then k:=j;  // letztes Blank im Text
                end;
            if k>0
              then
                with aDrucker do
                  begin
                    PrintXY(20,PrintNr,Copy(st,1,k));
                    PrintNr:=PrintNr+1;
                    Delete(st,1,k);
                  end;
          until Length(st)=0;
          if Fett=1 then aDrucker.SetStyle(-1,0,0);
        end;
    begin
      with aDrucker do
        begin
          j:=0;
          b:=false;
          TryStrToInt64(GetPiKey(mProbenSatz.PIDat,mProbenSatz.PILfd), mPI);

          for i:=1 to MaxPruefAuftrag do
            if ((mProbenSatz.PruefAuftrag[i].Art>0)
            and (mProbenSatz.PruefAuftrag[i].PaNr=aPaNr))
            then begin
                j:=j+1;
                if mProbenSatz.Pruefauftrag[i].NachuntersuchNr=0 // ein Auftrag, der keine NU ist
                then b:=true;                             // Kennzeichen: WennDann anzeigen
            end;//if

          StlWD:=TStringlist.Create;
          if b
           then
           for h:=1 to 20 do
            if mProbenSatz.WennDannTab[h].Art>0
              then
                begin
                  b:=true;
                  for i:=1 to MaxPruefAuftrag do
                    if mProbenSatz.WennDannTab[h].Art=mProbenSatz.PruefAuftrag[i].Art
                      then begin b:=false; break; end;
                  if b    // nur anzeigen, falls nicht bereits als Auftrag vorhanden
                    then
                      begin
                        GetAnalyseArt(mProbenSatz.WennDannTab[h].Art,AnSatz);
                        StlWd.Add(Stri(AnSatz.Nummer) + ' ' + Strip(AnSatz.Oberbegriff));  // offene WennDann eintragen         //MD 02.01.2012
                        m:=0;  // mitzählen in Absummierung
                        for k:=1 to zx do
                          if mProbenSatz.WennDannTab[h].Art=ZaehlArray[k].Pruefart
                            then begin m:=k; break; end;
                        if m=0
                          then
                            begin
                              zx:=zx+1;
                              m:=zx;
                              ZaehlArray[m].Pruefart:=mProbenSatz.WennDannTab[h].Art;
                            end;
                        ZaehlArray[m].Count:=ZaehlArray[m].Count+1;
                      end;
                end;
          //if StlWd.Count>j then j:=StlWd.Count; // evtl. ist die WennDann-Tabelle größer
          h:=j+StlWd.Count;  // beide links/rechts-seitig drucken, also "untereinander" versetzt
          if h<10 then h:=10;  // Mindestgröße simulieren
          if PrintNr+h>64
            then
              begin
                PrintXY(1,70,gx('901:Fortsetzung auf Seite ')+Stri(PrintPageNr+1));
                PrintNewpage;
                Kopf;
                PrintNr:= PrintNr + 2;                                          //MD 12.12.2012#
                BlockUeberschrift;
              end;
          my:=PrintNr;
          SetSchrift(38,0,0,'');
          PrintXY(2,PrintNr,Stri(Nr)+'.');
          PrintXY(8,PrintNr,cxPI+GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd));
          st:=Strip(mProbenSatz.Charge1);
          Textzeile(st,1);
          st:=Strip(mProbenSatz.Charge2);
          if Length(st)>0 then Textzeile(st,0);
          SetSchrift(38,0,0,'');
          myy:=PrintNr;
          PrintNr:=my+j;  // unten anfügen nach den Prüfaufträgen
          RahmenXY(70,my,85,my+j-1,1,0,0);    // Linientrennung
          // jetzt die WD-Tabelle drucken, soweit bekannt
          MerkSchrift:=29;                                                      //MD 09.01.2012
          repeat
            h:=MerkSchrift;
            for j:=0 to StlWD.Count-1 do
              while GetArialTextLen(MerkSchrift,0,0,0,StlWD[j])>1.06 do
                begin
                  if MerkSchrift>28
                    then MerkSchrift:=MerkSchrift-1
                    else break;
                end;
          until MerkSchrift=h;
          if MerkSchrift<>38
            then SetSchrift(MerkSchrift,0,0,'');
          for i:=0 to StlWD.Count-1 do
            begin
              st:=StlWD[i];
              while GetArialTextLen(MerkSchrift,0,0,0,st)>1.06 do
                Delete(st,Length(st),1);
              PrintXYreal(72.3,PrintNr,st);
              RahmenXY(70,my,85,PrintNr,1,0,0);    // Linientrennung
              PrintNewline;
            end;
          if MerkSchrift<>38
            then SetSchrift(38,0,0,'');
          if PrintNr>myy then myy:=PrintNr;
          StlWD.Free;

          PrintNr:=my;
          for i:=1 to MaxPruefAuftrag do
           if mProbenSatz.PruefAuftrag[i].Art>0
            then
             begin
               if mProbenSatz.Abgeschlossen=1
                 then GetArPruefung(mProbenSatz.PiDat,mProbenSatz.PiLfd,i,PrSatz)
                 else GetPruefung(mProbenSatz.PiDat,mProbenSatz.PiLfd,i,PrSatz);
               if PrSatz.PaNr=aPaNr
                then
                 begin
//MD 12.12.2013 Beginn
                   if not DrKuAuftrNr
                     then
                        begin
                        DrKuAuftrNr:= true;
                        PrintXY(66,myMerk,'Kd-Auftr.: '+Strip(PrSatz.KundenAuftrag));
                        end;
//MD 12.12.2013 Ende
                   Stl:=TStringlist.Create;
                   GetAnalyseart(mProbenSatz.PruefAuftrag[i].Art,AnSatz);
                   st:=Strip(Stri(AnSatz.Nummer) + ' ' + AnSatz.Oberbegriff);   //MD 02.01.2012
                   b:=false;
                   for j:=1 to AnSatz.AnzahlWerte do
                     if (AnSatz.Teil[j].FixListeNr>0) and
                        (PrSatz.Messwert[j].FixListItem>0)
                       then b:=true;
                   if b
                     then
                       begin
                         st:='';
                         for j:=1 to AnSatz.AnzahlWerte do
                          if (AnSatz.Teil[j].FixListeNr>0) and
                             (PrSatz.Messwert[j].FixListItem>0)
                          then
                           begin
                             OpenParaFix(AnSatz.Teil[j].FixListeNr,fs);
                             LoadParaFix(PrSatz.Messwert[j].FixListItem,ParaFix,fs);
                             fs.Free;

                             sh := '';

                             if mParameterData.LadeFixParaEx(AnSatz.Teil[j].FixListeNr,ParaFix.Nummer)
                             and (Trim(mParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString) <> '')
                             then sh := TParameterData.StaticFormatInterneBezeichnung(mParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString)
                             else sh := Strip(ParaFix.TextD);

                             sh := sh + '(' + Strip(ParaFix.Vorgaben.Einheit) + ')';  //MD 24.04.2013

                             if Length(st)>0 then st:=st+',';
                             if (GetArialTextLen(26,0,0,0,st+sh)>1.46)
                               then
                                 begin
                                   Stl.Add(st); st:='';
                                 end;
                             st:=st+sh;
                           end;
                         if Length(st)>0 then begin Stl.Add(st); st:=''; end;
                       end;
                   j:=38;                                                       //MD 09.01.2012
                   MerkSchrift:=38;                                             //MD 09.01.2012
                   if b //AnSatz.WerteDarstellung=13
                     then
                       begin
                         repeat
                           h:=MerkSchrift;
                           for j:=0 to Stl.Count-1 do
                             while GetArialTextLen(MerkSchrift,0,0,0,Stl[j])>2.03 do   //MD 13.01.2012 war 1.49
                               begin
                                 if MerkSchrift>26
                                   then MerkSchrift:=MerkSchrift-1
                                   else break;
                               end;
                         until MerkSchrift=h;
                         if Stl.Count>0 then st:=Stl[0] else st:='';
                         j:=MerkSchrift;
                       end;

                   while GetArialTextLen(j,0,0,0,st)>2.03 do                    //MD 09.01.2012 war 1.46
                     Delete(st,Length(st),1);
                   if j<>38 then SetSchrift(j,0,0,'');

//MD 12.12.2012 Beginn
//Scheitenumbruch bei fixen Parametern vorbestimmen
                  if PrintNr+stl.Count>64
                    then
                      begin
                        PrintXY(1,70,gx('901:Fortsetzung auf Seite ')+Stri(PrintPageNr+1));
                        if PrintNr<myy then PrintNr:=myy;
                        if PrintNr-my<2 then PrintNr:=PrintNr+1;
                        RahmenXY(1,my,85,PrintNr-1,4,0,0);
                        RahmenXY(7,my,18,PrintNr-1,1,0,0);
                        RahmenXY(42,my,71,PrintNr-1,2,0,0);
                        RahmenXY(44,my,69,PrintNr-1,2,0,0);  // Innenrahmen
                        PrintNewpage;
                        Kopf;
                        PrintNr:=PrintNr + 2;
                        BlockUeberschrift;
                        my:= PrintNr;
                        myy:= PrintNr;
                      end;
//MD 12.12.2012 Ende

                   PrintXY(44,PrintNr,' '+st);                                  //MD 13.01.2012 war 51

                   if j<>38 then SetSchrift(38,0,0,'');
                   {st:=Strip(AnSatz.Teil[1].Methode);     // raus ab 29.06.10, stattdessen oben WD
                   j:=38;
                   if GetArialTextLen(j,0,0,0,st)>0.95 then j:=36;
                   while GetArialTextLen(j,0,0,0,st)>0.95 do
                     Delete(st,Length(st),1);
                   if j<>38 then SetSchrift(j,0,0,'');
                   PrintXY(73,PrintNr,st);
                   if j<>38 then SetSchrift(38,0,0,'');  }

                   if Stl.Count>1
                     then    // Schwermetalle auflisten
                       begin
                         SetSchrift(MerkSchrift,0,0,'');
                         for j:=1 to Stl.Count-1 do   // 0 wurde oben schon gedruckt
                           begin
                             PrintNr:=PrintNr+1;
                             PrintXY(44,PrintNr,' '+Stl[j]);                    //MD 13.01.2012 war 51
                           end;
                         SetSchrift(38,0,0,'');
                       end;
                   RahmenXY(42,my,71,PrintNr,1,0,0);    // Linientrennung       //MD 13.01.2012 war 49
                   PrintNr:=PrintNr+1;
                   Stl.Free;
                 end;
             end;
          if PrintNr<myy then PrintNr:=myy;
          if PrintNr-my<2 then PrintNr:=PrintNr+1;
          RahmenXY(1,my,85,PrintNr-1,4,0,0);
          RahmenXY(7,my,18,PrintNr-1,1,0,0);                                    //MD 13.01.2012 war 49
          RahmenXY(42,my,71,PrintNr-1,2,0,0);
          RahmenXY(44,my,69,PrintNr-1,2,0,0);  // Innenrahmen                   //MD 13.01.2012 war 51
        end;
    end; {ShowBlock}
var
  mPI64: int64;
  mPI_Liste: TStringlist;
  mProbe: TProbe;
  mSuchListe: TProbenAnalysenListe;
  mLadisProbe : ProbenType;
  mIndex: integer;
  mKuSatz: KundenType;
  mAltePaNr: integer;
  mAlteKundeNr: integer;
begin
  if aKuNr=0 then exit;
  if aPiDat=0 then exit;
  if aArt=0
    then                      // automatisch
      begin
        if aPaNr=0 then aArt:=1;   // nur neue
        if aPaNr>0 then aArt:=2;   // nur alte
      end;
  if (aArt=2) and (aPaNr=0) then exit;
  GetKunde(aKuNr,KuSatz);
//  Drucker.Titel:= gx('902:Prüfauftrag ')+Strip(KuSatz.KKuerzel);
  ms:=TMemoryStream.Create;
  st:=GetPiKey(aPiDat,1);
  SuchStr:=Copy(st,1,6);
  snr:=0;
  DrKuAuftrNr:= False;
  mPI_Liste:= TStringlist.Create;
  mSuchListe:= TProbenAnalysenListe.Create;
  mParameterData:= TParameterData.Create(nil);
  try
    mPI_Liste.Sorted := true;
    mPI_Liste.Duplicates := TDuplicates.dupIgnore;
    ProbPiVz.SearchStr(st,snr,found);
    while found do
      begin
        if Lefts(st,6)=SuchStr
          then
            begin
              LoadProbe(snr,mProbenSatz);
              if (mProbenSatz.KundenNummer0=aKuNr) or
                 (mProbenSatz.KundenNummer1=aKuNr) or
                 (mProbenSatz.KundenNummer2=aKuNr)
              then begin
                ok:=false;
                for i:=1 to MaxPruefAuftrag
                do begin
                  if (mProbenSatz.PruefAuftrag[i].Art>0)
                  and (GetKuNrFuerAuftrag(i,mProbenSatz)=aKuNr)
                  then begin
                    //GetPruefung(PiSatz.PiDat,PiSatz.PiLfd,i,PrSatz);
                    case aArt of
                     1 : if mProbenSatz.PruefAuftrag[i].PaNr=0
                         then ok:=true;     // neue

                     2 : if mProbenSatz.PruefAuftrag[i].PaNr=aPaNr
                         then ok:=true;  // alte

                     3 : if (mProbenSatz.PruefAuftrag[i].PaNr=0)
                         or (mProbenSatz.PruefAuftrag[i].PaNr=aPaNr)
                         then ok:=true;   // neue+alte

                     //1 : if PrSatz.PaNr=0 then ok:=true;   // neue
                     //2 : if PrSatz.PaNr=PaNr then ok:=true;  // alte
                     //3 : if (PrSatz.PaNr=0) or
                     //       (PrSatz.PaNr=PaNr) then ok:=true;   // neue+alte
                    end;//case
                  end;//if
                end;//for
                if ok
                then ms.Write(mProbenSatz,Sizeof(mProbenSatz));  // merke alle betroffenen PIs
              end; //if
              ProbPiVz.NextStr(st,snr,found);
            end
          else found:=false;
      end;

    OpenArchiv(GetMjAusDat(aPiDat));
    st:=GetPiKey(aPiDat,1);
    SuchStr:=Copy(st,1,6);
    snr:=0;
    ArProbPiVz.SearchStr(st,snr,found);
    while found do
      begin
        if Lefts(st,6)=SuchStr
          then
            begin
              LoadArProbe(snr,mProbenSatz);
              if (mProbenSatz.KundenNummer0=aKuNr) or
                 (mProbenSatz.KundenNummer1=aKuNr) or
                 (mProbenSatz.KundenNummer2=aKuNr)
                then
                  begin
                    ok:=false;
                    for i:=1 to MaxPruefAuftrag do
                      if (mProbenSatz.PruefAuftrag[i].Art>0) and
                         (GetKuNrFuerAuftrag(i,mProbenSatz)=aKuNr)
                        then
                          begin
                            case aArt of
                             //1 : if PiSatz.PruefAuftrag[i].PaNr=0 then ok:=true;     // neue nicht im Archiv
                             2 : if mProbenSatz.PruefAuftrag[i].PaNr=aPaNr then ok:=true;  // alte
                             3 : if //(PiSatz.PruefAuftrag[i].PaNr=0) or
                                    (mProbenSatz.PruefAuftrag[i].PaNr=aPaNr) then ok:=true;   // neue+alte
                            end;
                          end;
                    if ok
                      then ms.Write(mProbenSatz,Sizeof(mProbenSatz));  // merke alle betroffenen PIs
                  end;
              ArProbPiVz.NextStr(st,snr,found);
            end
          else found:=false;
      end;

    mx:= ms.Size div Sizeof(mProbenSatz);
    if mx=0
    then begin
      ms.Free;
      exit;
    end;

    // 24.06.2011 sortieren nach PI-Nummern
    Stl:=TStringlist.Create;
    hs:=TMemorystream.Create;
    for i:=0 to mx-1 do
      begin
        ms.Position:=i*Sizeof(mProbenSatz);
        ms.Read(mProbenSatz,Sizeof(mProbenSatz));
        Stl.Add(GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd)+Stri(i));   // PI 10stellig + lokale Satznr
      end;
    Stl.Sort;
    for i:=0 to Stl.Count-1 do
      begin
        j:=Vali(Copy(Stl[i],11,6));  // direkt nach der PI die Satznummer lesen
        ms.Position:=j*Sizeof(mProbenSatz);
        ms.Read(mProbenSatz,Sizeof(mProbenSatz));
        hs.Write(mProbenSatz,Sizeof(mProbenSatz));
      end;
    hs.Position:=0;
    ms.Size:=0;
    ms.LoadFromStream(hs);
    hs.Free;
    Stl.Free;
    // ms enthält die PI-Datensätze in aufsteigend sortierter Reihenfolge

    if (aPaNr=0)
    then begin
      // es existiert noch keine PaNr für diesen Kunden+heute
      aPaNr:=VerbrauchePaNr;
      if aPaNr=0
      then begin
        ms.Free;
        ZurInfo(gx('903:Die Prüfauftrag-Nr. für die Fakturierung kann z.Zt. nicht ermittelt werden.'));
        exit;
      end;
    end;//if

    FaktuAnlegen(aPaNr,aKuNr,aPiDat);
    snf:=FaktuVz.ReadInt(aPaNr);
    if snf>0
    then begin
      fSeek(fFaktu,snf);
      fRead(fFaktu,FaSatz);       // Status lesen: schon abgeschlossen ?
    end
    else Clear(FaSatz,Sizeof(FaSatz));  // Fehler: dieses darf nicht auftreten!

    if aArt in [1,3]         // NurNeue oder UndNeue
     then
      if FaSatz.FaktuDat=0  // falls noch nicht in Faktu abgeschlossen
        then                // dann prüfen, ob weitere Panr=0 Analysen vorhanden sind und hinzugefügt werden können
         for j:=0 to mx-1 do
           begin
             ms.Position:=j*Sizeof(mProbenSatz);
             ms.Read(mProbenSatz,Sizeof(mProbenSatz));
             if mProbenSatz.Abgeschlossen=0     // nicht im Archiv, nur lfd
             then
              begin
                PbAnlegen(mProbenSatz.PIDat,mProbenSatz.PILfd);  // evtl. vervollständigen, aber nur in PB-Datei
                b:=false;
                mPI_Liste.Add(GetPiKey(mProbenSatz.PIDat,mProbenSatz.PILfd));

                for i:=1 to MaxPruefAuftrag
                do begin
                  if (mProbenSatz.PruefAuftrag[i].Art>0) and
                     (mProbenSatz.PruefAuftrag[i].PaNr=0) and
                     (GetKuNrFuerAuftrag(i,mProbenSatz)=aKuNr)
                  then b:=true; // die PA-Nr muss eingesetzt werden
                end;//for

                if b
                 then  // Auftrag muss um PA-Nr ergänzt werden
                  begin
                    lfdsnr:=ProbPiVz.ReadStr(GetPiKey(mProbenSatz.PIDat,mProbenSatz.PILfd));
                    if NetLock(fProben,lfdsnr,0)
                     then
                       begin
                         LoadProbe(lfdsnr,mProbenSatz); // aktuell laden (wie oben, nur neuer)
                         TryStrToInt64(GetPiKey(mProbenSatz.PIDat,mProbenSatz.PILfd), mPI64);
                         for i:=1 to MaxPruefAuftrag do
                          if (mProbenSatz.PruefAuftrag[i].Art>0) and
                             (GetKuNrFuerAuftrag(i,mProbenSatz)=aKuNr) and
                             (mProbenSatz.PruefAuftrag[i].PaNr=0)
                           then  // die PA-Nr muss eingesetzt werden
                             begin
                               sn:=PruefVZ.ReadStr(GetPruefKey(mProbenSatz.PiDat,mProbenSatz.PiLfd,i));
                               if sn>0
                                 then
                                   begin
                                     fSeek(fPruef,sn);
                                     fRead(fPruef,PrSatz);
                                     if PrSatz.PaNr=0   // falls noch keine PaNr, dann jetzt belegen
                                       then
                                         if NetLock(fPruef,sn,0)
                                           then
                                             begin
                                               fSeek(fPruef,sn);
                                               fRead(fPruef,PrSatz);
                                               PrSatz.PaNr:=aPaNr;
                                               fSeek(fPruef,sn);
                                               fWrite(fPruef,PrSatz);
                                               NetUnlock(fPruef,sn,0);
                                               mProbenSatz.PruefAuftrag[i].PaNr:=aPaNr;   // hier auch setzen und temp.speichern
                                              //
                                              // XF...15.11.2019
                                              if PrSatz.PaNr>0 then AuditTracePSatz(PrSatz);
                                              // Ende XF...15.11.2019
                                              //
                                             end
                                           else
                                             ZurInfo(sx2(gx('904:Der %1. Prüfauftrag von PI%2 wird wegen Netzwerkzugriff nicht mit einbezogen.'),
                                               Stri(i),GetPiKey(mProbenSatz.PiDat,mProbenSatz.PILfd)));
                                   end;
                             end;
                         SaveProbe(lfdsnr,mProbenSatz);       // ergänzten PI-Satz in Datei speichern
                         ms.Position:=j*Sizeof(mProbenSatz);  // und auch temporär merken
                         ms.Write(mProbenSatz,Sizeof(mProbenSatz));
                         NetUnlock(fProben,lfdsnr,0);
                       end;
                  end;
              end;
           end;

    if(aPruefauftragModus = TPruefauftragModus.pamDruck)
    then begin
      aDrucker.Titel := 'PA-' + Stri(aPaNr) + '-' + Strip(KuSatz.KKuerzel);
      zz:=0;   // Zeilenzahl im Ausdruck vorweg emitteln
      zx:=0;   // Anzahl Sätze im Array
      Clear(ZaehlArray,Sizeof(ZaehlArray));
      ms.Position:=0;
      for i:=1 to mx do
        begin
          ms.Read(mProbenSatz,Sizeof(mProbenSatz));
          z1:=1;                        // Zahl der Bezeichnung-Zeilen
          if Length(Strip(mProbenSatz.Charge2))>0 then z1:=z1+1;
          z2:=0;
          for j:=1 to MaxPruefAuftrag do
            if mProbenSatz.PruefAuftrag[j].Art>0
              then
                begin
                  if mProbenSatz.Abgeschlossen=1
                  then GetArPruefung(mProbenSatz.PiDat,mProbenSatz.PiLfd,j,PrSatz)
                  else GetPruefung(mProbenSatz.PiDat,mProbenSatz.PiLfd,j,PrSatz);

                  if PrSatz.PaNr=aPaNr
                    then
                      begin
                        z2:=z2+1;    // Zahl der Prüfaufträge berechnen
                        m:=0;
                        for k:=1 to zx do
                          if mProbenSatz.PruefAuftrag[j].Art=ZaehlArray[k].Pruefart then
                          begin
                            m:=k;
                            break;
                          end;

                        if m=0 then
                        begin
                          zx:=zx+1;
                          m:=zx;
                          ZaehlArray[m].Pruefart := mProbenSatz.PruefAuftrag[j].Art;
                        end;
                        ZaehlArray[m].Count:=ZaehlArray[m].Count+1;
                      end;
                end;
          if z1>=z2 then zz:=zz+z1 else zz:=zz+z2;
        end;

      fSeek(fFaktu,snf);        // Endpreis für die Faktu ermitteln
      fRead(fFaktu,FaSatz);
      FaSatz.AnzahlPBs:=0;      // wird jetzt neu ermittelt
      //FaSatz.Endpreis:=0;     // nicht löschen, 24.06.2011, wird ja nicht neu aufgebaut
      //j:=KuSatz.PreisKategorie;
      //if (j<1) or (j>10) then j:=1;
      for m:=1 to zx do
        begin
          GetAnalyseart(ZaehlArray[m].Pruefart,mAnSatz);
          FaSatz.AnzahlPBs:=FaSatz.AnzahlPBs+ZaehlArray[m].Count;
          //FaSatz.Endpreis:=FaSatz.Endpreis+Round(FaSatz.AnzahlPBs*AnSatz.VkPreis[j]);
        end;
      FaSatz.Endpreis:=Round(FaSatz.Endpreis);
      fSeek(fFaktu,snf);
      fWrite(fFaktu,FaSatz);

      Stl:=TStringlist.Create;
      with aDrucker
      do begin
        PrintPageNr:=0;
        Kopf;
        MinPrintNr:=PrintNr;
        b:=true;
        hStl:=TStringlist.Create;
        try
          GetStlFromBuffer(KuSatz.PaNotizen,Sizeof(KuSatz.PaNotizen),hStl);

          if hStl.Count>0
          then begin
            if PrintNr+hStl.Count>68
            then begin
              PrintXY(1,70,'Fortsetzung auf Seite '+Stri(PrintPageNr+1));
              PrintNewpage;
              Kopf;
              PrintNr:=20;
            end;//if

            b:=false;
            PrintNewline;
            PrintNewline;
            SetSchrift(44,0,0,'');
            SetStyle(1,0,0);
            PrintNewline;

            for i:=0 to hStl.Count-1
            do begin
                PrintXY(2,PrintNr,hStl[i]);
                PrintNr:=PrintNr+1;
            end;//for
            SetStyle(-1,0,0);
            SetSchrift(40,0,0,'');
            MinPrintNr:=PrintNr+1;
          end;//if
        finally
          hStl.Free;
        end;

        ms.Position:=0;
        for k:=1 to mx
        do begin
          ms.Read(mProbenSatz,Sizeof(mProbenSatz));
          hStl:=TStringlist.Create;
          try
            s := GetPiKey(mProbenSatz.PIDat,mProbenSatz.PILfd);
            hStl.Text := aGetPA_BemerkungFn(s,aPaNr);
        //    GetStlFromBuffer(PiSatz.PaBemerkung,Sizeof(PiSatz.PaBemerkung),hStl);
//                  if hStl.Count>0
            if (Trim(hStl.Text) <> '')
            then begin
              if PrintNr+hStl.Count>68
              then begin
                SetSchrift(38,0,0,'');
                PrintXY(1,70,'Fortsetzung auf Seite '+Stri(PrintPageNr+1));
                PrintNewpage;
                Kopf;
                PrintNr:=20;
                b:=false;
              end;//if

              if b then
              begin
                b:=false;
                // 2 Leerzeilen vor dem ersten Eintrag
                PrintNewline;
                PrintNewline;
              end;

              SetSchrift(40,0,0,'');
              PrintXY(2,PrintNr,'PI'+GetPiKey(mProbenSatz.PiDat,mProbenSatz.PiLfd)+': ');
              SetStyle(1,0,0);

              for i:=0 to hStl.Count-1
              do begin
                PrintXY(16,PrintNr,hStl[i]);
                PrintNr:=PrintNr+1;
              end;//for

              SetStyle(-1,0,0);
              MinPrintNr:=PrintNr+1;
            end;
          finally
            hStl.Free;
          end;
        end;//for

          Stl.Clear;
          ms.Position:=0;
          i:=72-zz-PrintNr;
          if i>0 then PrintNr:=PrintNr+(i div 2);
          if PrintNr>25 then PrintNr:=25;   // sieht sonst affig aus
          if PrintNr<MinPrintNr then PrintNr:=MinPrintNr;
          PrintXY(2,PrintNr,gx('905:Prüfmuster :'));
          PrintXY(55,PrintNr,gx('906:Eingangsdatum :'));
          my:=PrintNr;
          Stl.Clear;
          ms.Position:=0;
          for i:=1 to mx do
            begin
              ms.Read(mProbenSatz,Sizeof(mProbenSatz));
              st:=mProbenSatz.Produkt+DatumStri(mProbenSatz.ProbenEingang);
              if Stl.IndexOf(st)<0 then Stl.Add(st);
            end;
          if Stl.Count<=1
            then
              begin
                PrintXY(15,PrintNr,Strip(Copy(Stl[0],1,Length(mProbenSatz.Produkt))));
                PrintXY(70,PrintNr,Strip(Copy(Stl[0],Length(mProbenSatz.Produkt)+1,10)));
                PrintNr:=PrintNr+2;
              end
            else
              begin
                for j:=0 to Stl.Count-1 do
                  begin
                    PrintXY(23,PrintNr,Strip(Copy(Stl[j],1,Length(mProbenSatz.Produkt))));
                    PrintXY(70,PrintNr,Strip(Copy(Stl[j],Length(mProbenSatz.Produkt)+1,10)));
                    PrintNr:=PrintNr+1;
                  end;
              end;
          RahmenXY(1,my,85,PrintNr-1,4,0,0);

          PrintNr:=PrintNr+1;
          BlockUeberschrift;
          ms.Position:=0;

          for i:=1 to mx
          do begin
            ms.Read(mProbenSatz,Sizeof(mProbenSatz));
            ShowBlock(i)  // die eigentliche Darstellung der Prüfaufträge für diese PI
          end;//for

          PrintNr:=PrintNr+1;
          if (zx>1) or ((zx=1) and (ZaehlArray[zx].Count>=1))
            then
              begin
                PrintXY(2,PrintNr,gx('907:Summen:'));
                PrintNr:=PrintNr+1;
                //j:=KuSatz.PreisKategorie; if (j<1) or (j>10) then j:=1;
                st:='';
                for k:=1 to zx do
                  begin
                    GetAnalyseart(ZaehlArray[k].Pruefart,mAnSatz);
                    sh:=Stri(ZaehlArray[k].Count)+' x '+Strip(mAnSatz.Oberbegriff);  //##
                    if GetTextZollX(38,st+sh)>5.5
                      then
                        begin
                          if PrintNr>68
                            then
                              begin
                                PrintXY(1,70,gx('908:Fortsetzung auf Seite ')+Stri(PrintPageNr+1));
                                PrintNewpage;
                                Kopf;
                                BlockUeberschrift;
                                PrintXY(2,PrintNr,gx('909:Fortsetzung Summen:'));
                                PrintNr:=PrintNr+1;
                              end;
                          PrintXY(6,PrintNr,st);
                          st:=sh;
                          PrintNr:=PrintNr+1;
                        end
                      else
                        begin
                          if Length(st)>0 then st:=st+', ';
                          st:=st+sh;
                        end;
                  end; //for

                 // Summen?
                 if Length(st)>0 then
                 begin
                    PrintXY(6,PrintNr,st);
                    PrintNr:=PrintNr+1;
                 end;
                //if FaSatz.Endpreis>0
                //  then PrintXY(6,PrintNr,'Gesamtpreis : '+Rdms(FaSatz.Endpreis)+' EUR');
              end;
          //PrintXY(2,68,'Datum der EDV-Erfassung');
          //PrintXY(23,68,DatumStri(PiDat));
          //PrintXY(40,68,'Unterschrift:');
          //RahmenXY(1,67,80,69,1,0,0);
          //RahmenXY(1,2,80,69,1,0,0);  // Gesamtrahmen
          PrintNewpage;
        end;
      Stl.Free;
      ms.Free;
    end;//if

    if Assigned(aSaveProbenListe)
    and Assigned(aProbenAnlysenListe)
    and Assigned(aHoleProbenAnalysePA_BemerkungDB)
    then begin
      if Assigned(aDoPA_BemerkungPrc)
      then begin
        ms.Position:=0;
              for i:=1 to mx
        do begin
          ms.Read(mProbenSatz,Sizeof(mProbenSatz));
          aProbenAnlysenListe.SortPI_Ulfd;
          for p:=1 to MaxPruefAuftrag
          do begin
            if ((mProbenSatz.PruefAuftrag[p].Art>0)
            and (mProbenSatz.PruefAuftrag[p].PaNr=aPaNr))
            then begin
              if Assigned(aDoPA_BemerkungPrc)
              then begin
                mSuchListe.Clear;
                FillChar(mKuSatz,SizeOf(mKuSatz),0);
                TryStrToInt64(GetPiKey(mProbenSatz.PIDat,mProbenSatz.PILfd),mPI64);

                //  PruefAuftrag[p] in Liste suchen
                if aProbenAnlysenListe.FindAnalysePI_Ulfd(mPI64,
                                                          p, //ulfd
                                                          mSuchListe,
                                                          true // sortiert
                                                          )
                then begin
                  // PruefAuftrag[p] in Liste gefunden
                  // Alte PA-Nummer merken
                  mAltePaNr := mSuchListe.First.AltPA;
                  // Alte Kunden-Nummer merken
                  mAlteKundeNr := mSuchListe.First.AltKundeNr;
                end
                else begin
                  // PruefAuftrag[p] nicht in Liste gefunden
                  // Alte PA-Nummer auf aktuelle PA-Nummer setzen
                  mAltePaNr := aPaNr;
                  // Alte Kunden-Nummer auf aktuelle Kunden-Nummer setzen
                  mAlteKundeNr := aKuNr;
                end;//if

                // Den Kundensatz mit der aktuellen Kunden-Nummer laden
                GetKunde(aKuNr, mKuSatz);
                aDoPA_BemerkungPrc(GetPiKey(mProbenSatz.PIDat,mProbenSatz.PILfd),
                                   p, // aUlfd
                                   aPaNr,
                                   mAltePaNr,
                                   mProbenSatz.PruefAuftrag[p].Art,
                                   mKuSatz,
                                   mAlteKundeNr);
              end;//if

              if (mProbenSatz.PruefAuftrag[p].Art>0)
              and(mProbenSatz.PruefAuftrag[p].PaNr = aPaNr)
              then begin
                aProbenAnlysenListe.SetzePA(mPI64,
                                            p,
                                            aPaNr);
                aProbenAnlysenListe.SetzeAltPA(mPI64,
                                               p,
                                               aPaNr);
              end;//if
            end;//if
          end;//for
        end;//for
      end;//if

      for I := 0 to mPI_Liste.Count - 1
      do begin
        mProbe:= TProbe.Create;
        try
          if not mProbe.LoadProbe(mPI_Liste[i])
          then Continue;

          mLadisProbe:= mProbe.LadisProbe;
          TryStrToInt64(mPI_Liste[i], mPI64);
          for j:=1 to MaxPruefAuftrag
          do begin
            if (mLadisProbe.PruefAuftrag[j].Art>0)
            and(mLadisProbe.PruefAuftrag[j].PaNr = aPaNr)
            then begin
//              mSuchListe.Clear;
//              if(aProbenAnlysenListe.FindPI_Ulfd(mPI64,
//                                                 j, // ulfd
//                                                 mSuchListe
//                                                 ))
//              then begin
//                aProbenAnlysenListe.SetzePA(mPI64,
//                                            j, // ulfd
//                                            PaNr);
//                aProbenAnlysenListe.SetzeAltPA(mPI64,
//                                               j, // ulfd
//                                               PaNr);
//              end
//              else begin
//                mIndex := aProbenAnlysenListe.AddProbenAnalyse(mPI_Liste[i],
//                                                               j, //ulfd
//                                                               KuSatz.Nummer,
//                                                               mLadisProbe.PruefAuftrag[j]
//                                                               );
//                TProbenAnalyse(aProbenAnlysenListe[mIndex]).PIPABemerkung := aHoleProbenAnalysePA_BemerkungDB(mPI64,j);
//              end;//if
            end;//if
         end;//for
        finally
          mProbe.Free;
        end;
      end;//for

      aSaveProbenListe(aProbenAnlysenListe);
    end;//if

    if Assigned(aDoPruefauftragGedrucktAm)
    then aDoPruefauftragGedrucktAm(mPI_Liste);
  finally
    mParameterData.Free;
    mSuchListe.Free;
    mPI_Liste.Free;
  end;
end;


procedure DruckeEinzelProbenBegleitschein(Nr,
                                          Untergruppe:integer;
                                          var Data:ProbenType;
                                          var Drucker:TDru;
                                          var kopiegedruckt: Boolean;
                                          var kopiedrucken: Boolean);
begin
  DruckeEinzelProbenBegleitschein1(Nr,Untergruppe,Data, Drucker,kopiegedruckt,kopiedrucken, false, 0);
end;

procedure DruckeEinzelProbenBegleitschein1(Nr,
                                           Untergruppe:integer;
                                           var Data:ProbenType;
                                           var Drucker:TDru;
                                           var kopiegedruckt: Boolean;
                                           var kopiedrucken: Boolean;
                                           IsPrintBioMibi: Boolean;
                                           MibiRefDatumPBg: TTag);
const
//  cMaxZeile = 63;
  cMaxZeile = 66;
var i,j,k,{h,}y,my,lz,bz,NuNr,WdNr,Gruppe, zeileFuerUAuftrag, koef : integer;
    mErsterPruefleiter : string;
    Mehrfach : boolean;
    zsp : array [1..2] of integer;
    st,sh2{,sh},ps, mTerminText : string;
    PStl,Stl : TStringlist;
    AnSatz : AnalyseType;
    KuSatz : KundenType;
    LieferSatz: KundenType;                                                     //MD 18.10.2011
    ZuSatz : ZusatztextType;
    PSatz: PruefType;
    AktuellPANummer : string;                                                   //XF 24.09.2014
    Struktur : StrukturType;                                                    //XF 07.04.2016
    keinGedrPB : boolean;                                                       //XF 27.01.2017
    // MS 24.04.2019
    // NUR auf der ersten Seite eines Probenbegleitscheines soll ein Barcode für die stehen.
    mPI_BarcodeGedruckt : Boolean;
    mParameterData: TParameterData;
    Block : array [0..MaxPruefAuftrag] of record
                Art,Lines,Doppelspalte,FuerKunde,Nuz,PaNr,inr,Gruppe : integer;
                NuTermin,NuTermZeit : TTag;
            end;

    procedure DruckePI(aLeft, aTop, aSchriftGroesse: integer);
    var
      mPiStr, s: string;
      x, mBreite : Real;

    begin
      mPiStr := GetPiKey(Data.PiDat,Data.PiLfd);
      // Das Jahr aus dem PI-String extrahieren
      s := cxPI + IntToStr(TProbe.StaticExtractPiJahr(mPiStr));
      Drucker.PrintXYreal(aLeft,aTop,s);
      // Den Monat aus dem PI-String extrahieren
      s := StrPadLeft(IntToStr(TProbe.StaticExtractPiMonat(mPiStr)),2,'0');
      // Den Monat fett drucken
      Drucker.SetStyle(1,0,0);
      mBreite := GetArialTextLen(aSchriftgroesse,1,0,0,s);
      x := aLeft + 4 - 2 * mBreite;
      Drucker.PrintXYreal(x ,aTop,s);
      // Den Tag des PI-Strings nicht fett drucken
      Drucker.SetStyle(-1,0,0);
      s := StrPadLeft(IntToStr(TProbe.StaticExtractPiTag(mPiStr)),2,'0');
      mBreite := GetArialTextLen(aSchriftgroesse,1,0,0,s);
      x := aLeft + 4 + 2 - 2 * mBreite;
      Drucker.PrintXYreal(x ,aTop,s);
      // Die LfdNr. fett drucken
      Drucker.SetStyle(1,0,0);
      s := '-' + StrPadLeft(IntToStr(TProbe.StaticExtractPiLfd(mPiStr)),4,'0');
      mBreite := GetArialTextLen(aSchriftgroesse,1,0,0,s);
      x := aLeft + 4 + 3 + 2 * mBreite;
      Drucker.PrintXYreal(x ,aTop,s);
    end;

    procedure Kopf;
    var st : string;
        Bitmap,bm : TBitmap;
        LogoVersion: string;
        mChargenListe : TStringlist;
        mChargenTextY : real;
        i : Integer;
        mDocuwarePara : TDocuwarePara;
    begin
     with Drucker do
     begin
      //XF..07.03.2017
      LogoVersion := '';
      if GetPiKey(Data.PiDat,Data.PiLfd) > '1703080000' then
      begin
        LogoVersion := '2017PBegl';
      end;
      //XF..07.03.2017 Ende
      //
      StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);

      mDocuwarePara := TDocuwarePara.Create;
      try
        mDocuwarePara.DocuwareTyp := TDocuwareTyp.dwtProbenbegleitschein;
        mDocuwarePara.Drucker := Drucker;
        mDocuwarePara.LadisProbe := Data;
        mDocuwarePara.PaNr := AktuellPANummer;
        TDocuware.StaticPrepForDocuware(mDocuwarePara);
      finally
        mDocuwarePara.Free;
      end;

      SetSchrift(80,0,0,'Arial');                //##
      RahmenXY(1,2,80,4,1,0,0);
      RahmenXY(19,2,61,4,1,0,0);
      if FileExists(NormDirVz+'INTERTEK-LOGO'+LogoVersion+'.JPG') or //##
         FileExists(NormDirVz+'INTERTEK-LOGO'+LogoVersion+'.BMP')    //##
        then
          begin
            if FileExists(NormDirVz+'INTERTEK-LOGO'+LogoVersion+'.JPG')
                  then
                    begin
                      Bitmap:=GetJpegBitmap(NormDirVz+'INTERTEK-LOGO'+LogoVersion+'.JPG',0,0); // Grafik in Originalgröße aus JPG laden
                    end
                  else
                    begin
                      Bitmap:=TBitmap.Create;
                      Bitmap.LoadFromFile(NormDirVz+'INTERTEK-LOGO'+LogoVersion+'.BMP');
                    end;
            //BildXY(63,2.5,Bitmap,2.2);
            BildXYalternativ(65.5,2.2,Bitmap,1.85);
            Bitmap.Free;
          end;
      SetStyle(1,0,0);
      //PrintXYreal(2,2.5,'FO');
      PrintXYreal(23,2.5,gx('910:Proben-Begleitschein'));
      SetStyle(-1,0,0);
      RahmenXY(1,5,80,5,1,0,0);
      SetSchrift(36,0,0,'');

      //XF 16.04.2015 Beginn ==> Dieser ganzen Block, für den nächste...
      // Neuer Kode, um obere Zeile zu ersetzen. Gruppe ist nach unten PA-Nr verschoben
      if PrintPageNr>1
        then PrintXYR(17,4,gx('911:Seite ')+Stri(PrintPageNr));
      //XF 16.04.2015 Ende...
      //

      PrintXY(2,5,gx('912:Laborgruppe : ')+Stri(Gruppe));
      st:=GetLaborgruppe(Gruppe);
      st:=GetStringAbschnitt(st,0);
      // MS: 19.02.2018 >>>
      if Trim(mErsterPruefleiter) <> '' then
        st := st +  ' -- Prüfleiter: ' + mErsterPruefleiter;
      // <<< MS: 19.02.2018
      if Length(st)>0 then Printword(' '+st);
      st:='';
      if NuNr>0
        then st:=gx('913:NU ')+Stri(NuNr);
      if WdNr>0
        then
          begin
            if Length(st)>0 then st:=st+', ';
            st:=st+gx('914:WD ')+Stri(WdNr);
//MD 24.01.2012 Beginn
            SetSchrift(80,0,0,'');
            SetStyle(1,0,0);
            PrintXY(82,7,gx('914:WD'));
            SetStyle(-1,0,0);
            SetSchrift(36,0,0,'');
            kopiedrucken:= True;
            // MS 12.10.2018 Start
            // Laut Herrn Harms keine Kopien mehr bei Probenbegleitschein drucken
//            if kopiedrucken and not kopiegedruckt
//              then
//                begin
//                  SetSchrift(45,0,0,'');
//                  SetStyle(1,0,0);
//                  PrintXY(82,3,gx('5548:KOPIE'));
//                  SetStyle(-1,0,0);
//                  SetSchrift(36,0,0,'');
//               end;
            // MS 12.10.2018 Ende
            // Laut Herrn Harms keine Kopien mehr bei Probenbegleitschein drucken

//MD 24.01.2012 Ende
          end;
      if Length(st)>0
        then PrintXY(38,5,st);
//MD 11.09.2013 Beginn
//      PrintXYR(79,5,gx('915:Versions-Nr.: ')+LizVersion);                     // Versionsnummer wird nicht mehr angedruckt, da keine Informationsgehalt
        PrintXYR(79,5,gx('5723:gedruckt am: ')+DateTimeToStr(Now()));
//MD 11.09.2013 Ende

      //
      if Fix.FixData.BarcodePb=1 then
      begin
        //st:=GetPiKey(Data.PiDat,Data.PiLfd);
        //st:=Copy(GetPiKey(Data.PiDat,Data.PiLfd),2,9)+Rights('0'+Stri(Nr),2);
        st:=Rights('0000'+Stri(DatumToScanDatum(Data.PiDat)),4)+
            Rights('0000'+Stri(Data.PiLfd),4)+
            Rights('00'+Stri(Nr),2);
        bm:=MakeBarcode('PK',st);
        SetSchrift(25,0,0,'');
        //
        //XF 16.04.2015 Beginn --> NUR zeigen den Strichcode in Seite Nr 1.
        //-----------------------> Vorher war den Strichcode an jeder Seite gedruckt
        if PrintPageNr=1 then                                                   //XF 16.04.2015 - Neue IF
        begin
          BildXY(3,2.2,bm,2.0);
          BildXYalternativ(3,2.2,bm,2.0);  //zusätzlich ab 07.11.05
        end;
        //XF 16.04.2015 Ende
        //
        //
        //BildXY(71,6.5,bm,1.8);
        PrintXYreal(5,4.4,'7'+st);  // PK ist PI-ähnlich und Nr         //MD 28.09.2012
        //PrintXYreal(72,7.2,'8'+st);  // PI-ähnlich und Nr
        bm.Free;
      end;
      //

      {}
      SetSchrift(38,0,0,'');
      RahmenXY(1,6,80,9,2,0,0);
      PrintXY(2,6,'Begleitschein');                                             //XF 24.09.2015
      PrintXY(2,7,gx('917:Proben-Identifikations-Nr.:'));
      PrintXY(2,8,gx('918:Chargen-Bezeichnung:'));
      //SetStyle(1,0,0);                                                        //XF 04.12.2015
      SetStyle(0,0,0);                                                          //XF 04.12.2015
      SetSchrift(40,0,0,'');
      DruckePI(23,7, 40);
      SetStyle(1,0,0);                                                          //XF 04.12.2015
      SetSchrift(38,0,0,'');

      mChargenListe := TStringlist.Create;
      try
        if(Trim(Strip(Data.Charge1)) <> '')then
          mChargenListe.Add(Trim(Strip(Data.Charge1)));
        if(Trim(Strip(Data.Charge2)) <> '')then
          mChargenListe.Add(Trim(Strip(Data.Charge2)));
        if(Trim(Strip(Data.Charge3)) <> '')then
          mChargenListe.Add(Trim(Strip(Data.Charge3)));

        st := '';
        for i := 0 to mChargenListe.Count-1 do
        begin
          st := st + mChargenListe[i];
          if i < mChargenListe.Count-1 then
            st := st + ' ';
        end;

        if GetArialTextLen(38,1,0,0,st)>4.6 then
        begin
          SetSchrift(30,0,0,'');
          SetStyle(-1,0,0);
        end;
        mChargenTextY := 8.0;
        if GetArialTextLen(30,0,0,0,st)>4.6 then
        begin
          SetSchrift(30,0,0,'');
          for I := 0 to mChargenListe.Count-1 do
          begin
            PrintXYreal(23,mChargenTextY,mChargenListe[i]);
            mChargenTextY := mChargenTextY + 0.6;
          end;
        end
      else PrintXY(23,Trunc(mChargenTextY),st);
      finally
        mChargenListe.Free;
      end;

      //XF Beginn
      if AktuellPANummer <> '' then begin
        //SetSchrift(38,0,0,''); //PI                                           //XF 04.12.2105
        SetSchrift(40,0,0,'');                                                  //XF 04.12.2105
        //SetStyle(1,0,0);                                                      //XF 04.12.2105
        SetStyle(-1,0,0);                                                       //XF 04.12.2105
        PrintXYR(79,7,'PA'+AktuellPANummer);
        SetSchrift(38,0,0,'');                                                  //XF 04.12.2105
      end;
      //XF Ende
      SetStyle(-1,0,0);

      //
      //XF 16.04.2015 Beginn. Kode vom oben verschoben.
      if (PrintPageNr <= 1) and (Untergruppe > 0) then begin
        SetSchrift(36,0,0,'');
        PrintXYR(79,8,gx('5722:Gruppe ')+Stri(Untergruppe));
      end;
      //XF 16.04.2015 Ende
      //

      SetSchrift(38,0,0,'');
     end;

//MD 07.08.2013 Begin
     Drucker.SetSchrift(38,0,0,'');
     Drucker.SetStyle(1,0,0);
//     Drucker.PrintXYR(79,9,gx('5720:Sachbearbeiter: ')+Strip(Zugriff.Kuerzel));
     Drucker.PrintXYR(79,9,'MA: '+Strip(Zugriff.Kuerzel));
     Drucker.SetStyle(-1,0,0);
//MD 07.08.2013 Ende
    end;

    procedure ShowBlock(BlockNr:integer; IsPrintBioMibi: boolean); //KAF 18.06.2015 Send param for print BioMibi.
    var i,x,z,Spalte,Merkz, k, simbolsInRow : integer;
        st, st1, Einheit : astring;                                             //MD 16.01.2012 //MD 04.09.2012
        bm : TBitmap;
        Stl : TStringlist;
        ParaFix : ParaFixType;
        fs : TFilestream;
        isTopPage : boolean;
        mibiTxtStr : string;
        mibiRec : MyRec;
        today : TDateTime;
        mussGanzeZeile: boolean;
        MibiRefDatumStr : string;
    begin
      if (MibiRefDatumPBg = 0) then
      begin
        today := Now;
      end
      else
      begin
        MibiRefDatumStr := DatumStri(MibiRefDatumPBg);
        today := EncodeDateTime(ValNr(Copy(MibiRefDatumStr,7,4))
                                , ValNr(Copy(MibiRefDatumStr,4,2))
                                , ValNr(Copy(MibiRefDatumStr,1,2))
                                , 12, 0, 0, 0);
        //today := MibiRefDatumPBg; //XF 11.060.2017
      end;
      //
      GetAnalyseart(Block[BlockNr].Art,AnSatz);
      //
      if zsp[2]<zsp[1] then Spalte:=2 else Spalte:=1;
      if (AnSatz.ProbenscheinMitSollwert>0)
        or (AnSatz.ProbenscheinGanzeZeile>0)                                    //XF 07.12.2015
        then
          begin
            Spalte:=1;
            if zsp[1]<zsp[2] then zsp[1]:=zsp[2]; // ersten Teil weiter nach unten
          end;
      if zsp[Spalte]+Block[BlockNr].Lines>68
        then ;//ShowDoppelBlock(BlockNr);
      z:=zsp[Spalte];
      if (Block[BlockNr].Lines<40) and (Block[BlockNr].Lines+z>68)
        then
          with Drucker do
            begin
              PrintNewpage;
              Kopf;
              zsp[1]:=12;
              zsp[2]:=12;
              z:=12; Spalte:=1;
            end;
      if Spalte=1 then x:=1 else x:=42;
      GetAnalyseart(Block[BlockNr].Art,AnSatz);
      with Drucker do
        begin
          //RahmenXY(x,z,x+38,z,2,0,0);
          RahmenXY(x,z,80,z,2,0,0);
          SetSchrift(38,0,0,'');
          SetStyle(1,0,0);
          //
          //PrintXY(x+1,z,Strip(AnSatz.Oberbegriff));
          PrintXY(x+1,z,'('+ Stri(AnSatz.Nummer) + ') ' + Strip(AnSatz.Oberbegriff));  //XF 28.10.2016
          //
          if Mehrfach
            then
              begin
                if x=1 then i:=-2 else i:=83;
                PrintXY(i,z,Chr(65+Block[BlockNr].FuerKunde));
              end;
          if AnSatz.ProbenscheinMitSollwert>0 then
          begin
              RahmenXY(x,z,x+79,z,2,0,0);
              RahmenXY(x+52,z,x+65,z,2,0,0);
              PrintXYreal(x+42,z,gx('919:Min'));
              PrintXYreal(x+55,z,gx('920:Max'));
              PrintXYreal(x+69,z,gx('921:Sollwert'));
          end;
          //XF 07.12.2015
          if AnSatz.ProbenscheinGanzeZeile>0 then
          begin
              RahmenXY(x,z,x+79,z,2,0,0);
          end;
          //XF 07.12.2015
          SetStyle(-1,0,0);
          z:=z+1;

//MD 18.10.2011 Beginn :    Altes Verfahren auskommentiert
//          if Length(Strip(AnSatz.Unterauftragnehmer))>0    // ab 27.04.07
          if PSatz.Unterauftrag >0    //MD 18.10.2011
            then
              begin
//               Stl:=TStringlist.Create;
//                GetStlFromBuffer(AnSatz.Unterauftragnehmer,Sizeof(AnSatz.Unterauftragnehmer),Stl);
//                if Stl.Count>0
//                  then           // Unterauftragnehmer andrucken ab 27.04.07
//                   begin
                      if true //AnSatz.ProbenscheinMitSollwert>0
                        then i:=79   // breites Feld
                        else i:=38;  // schmales Feld
                      if PSatz.UnterauftragWer = 0 then Unterauftragnehmer_Ermitteln(PSatz,Data.KundenNummer0,AnSatz.Nummer); //Falls Lieferantennummer nicht gesetzt

                      SetStyle(1,0,0);
 {                     SetSchrift(80,255,0,'Arial');                //auf weiß setzen, um den oben schon gedruckten Text zu löschen
                      PrintXYreal(23,2.5,gx('910:Proben-Begleitschein'));}
                      SetSchrift(60,0,0,'');
{                      PrintXYreal(27,2.1,gx('910:Proben-Begleitschein')); }
                      //XF 28.04.2015 Beginn
                      //PrintXYreal(55,7,gx('5481:für Unterauftrag !'));
                      if zeileFuerUAuftrag=0 then zeileFuerUAuftrag:=5;
                      //PrintXYreal(59,zeileFuerUAuftrag,gx('5481:für Unterauftrag !'));
                      PrintXYreal(49,zeileFuerUAuftrag,gx('5481:für Unterauftrag !'));  //XF 14.04.2015 Nicht 59 sondern 49
                      //XF 28.04.2015 Ende
                      GetLiefer(Psatz.UnterauftragWer,LieferSatz);
                      RahmenXY(x,z,x+i,z+1,2,0,0);
                      SetSchrift(38,0,0,'');
                      Setstyle(1,0,0);
                      St:=gx('922:Unterauftragnehmer: ')+LieferSatz.LKuerzel;
//                      for i:=0 to Stl.Count-1 do
//                        begin
                          PrintXY(x+1,z,St);
                          z:=z+1;
//                        end;
                      SetSchrift(38,0,0,'');
                      Setstyle(-1,0,0);
//                    end;
//                Stl.Free;
//MD 18.10.2011 Ende
              end;
          Stl:=TStringlist.Create;
          GetStlFromBuffer(AnSatz.Einwaage,Sizeof(AnSatz.Einwaage),Stl);
          if Stl.Count>0
            then           // Einwaage andrucken ab 4.4.05
              begin
                if true //AnSatz.ProbenscheinMitSollwert>0
                  then i:=79   // breites Feld
                  else i:=38;  // schmales Feld
                RahmenXY(x,z,x+i,z+Stl.Count-1,2,0,0);
                SetSchrift(34,0,0,'');
                Stl[0]:=gx('923:Einwaage: ')+Stl[0];
                for i:=0 to Stl.Count-1 do
                  begin
                    PrintXY(x+1,z,Stl[i]);
                    z:=z+1;
                    if i=0 then SetSchrift(30,0,0,'');
                  end;
                SetSchrift(38,0,0,'');
              end
            else z:=z+1;                                                        //MD 03.02.2012 falls keine Einwaage definiert
          Stl.Free;
          Merkz:=z;
          if Data.Abgeschlossen=1
            then GetArPruefung(Data.PiDat,Data.PILfd,Block[BlockNr].inr,PSatz)
            else GetPruefung(Data.PiDat,Data.PILfd,Block[BlockNr].inr,PSatz);

          isTopPage:=true;

          for i:=1 to Ansatz.AnzahlWerte do
           begin

            // Draw header. //KAF 18.06.2015
            if (AnSatz.Nummer = BioMibiCode) OR (AnSatz.Nummer = BioMibiFumiCode)or isDeckblattAnalyse(AnSatz.Nummer) then
            begin
              if isTopPage and IsPrintBioMibi then
              begin
                RahmenXY(x,z,x+79,z+0,1,0,0);
                RahmenXY(x+20,z,x+31,z+0,1,0,0);
                RahmenXY(x+40,z,x+47,z+0,1,0,0);
                RahmenXY(x+56,z,x+63,z+0,1,0,0);
                RahmenXY(x+72,z,x+79,z+0,1,0,0);
                PrintXYreal(x+34,z,'10-1');
                PrintXYreal(x+42,z,'10-2');
                PrintXYreal(x+50,z,'10-3');
                PrintXYreal(x+58,z,'10-4');
                PrintXYreal(x+66,z,'10-5');
                PrintXYreal(x+74,z,'10-6');
                z:=z+1;
                isTopPage:=false;
              end;
            end;
            // / Draw header.

           if Spalte=1 then x:=1 else x:=42;
           st:=Strip(AnSatz.Teil[i].BezeichnungD);
           //if AnSatz.WerteDarstellung=10 // Pollen kürzer
           //  then if i>23 then b:=false;
           if AnSatz.Teil[i].FixListeNr>0
             then
               begin
                 st:='';
                 if PSatz.Messwert[i].FixListItem>0
                   then  // nur drucken, falls bestellt und eingetragen
                     begin
                       OpenParaFix(AnSatz.Teil[i].FixListeNr,fs);
                       LoadParaFix(PSatz.Messwert[i].FixListItem,ParaFix,fs);
                       fs.Free;

                       st:='';

                       if mParameterData.LadeFixParaEx(AnSatz.Teil[i].FixListeNr,ParaFix.Nummer)
                       and (Trim(mParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString) <> '')
                       then st := TParameterData.StaticFormatInterneBezeichnung(mParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString)
                       else st:= Strip(ParaFix.TextD);

                       Einheit:= Strip(Parafix.Vorgaben.Einheit);               //MD 16.01.2012
                     end
                   else if PSatz.BestGrenzen[i].Eingetragen <> 27
                   	then
	                   Einheit:= Strip(AnSatz.Teil[i].EinheitV)             //MD 16.01.2012
                          Else
	                   Einheit:= Strip(PSatz.BestGrenzen[i].Einheit);       //MD 16.01.2012
               end
             else if PSatz.BestGrenzen[i].Eingetragen <> 27
             	then
	                   Einheit:= Strip(AnSatz.Teil[i].EinheitV)             //MD 16.01.2012
                    Else
	                   Einheit:= Strip(PSatz.BestGrenzen[i].Einheit);       //MD 16.01.2012

           if Einheit='' then if PSatz.BestGrenzen[i].Eingetragen <> 27          //Im zweifelsfall immer aus dem Parameter //MD 19.01.2012
                   	then
	                   Einheit:= Strip(AnSatz.Teil[i].EinheitV)             //MD 16.01.2012
                          Else
	                   Einheit:= Strip(PSatz.BestGrenzen[i].Einheit);       //MD 16.01.2012

          if (AnSatz.Nummer=BioMibiCode) OR (AnSatz.Nummer=BioMibiFumiCode) or isDeckblattAnalyse(AnSatz.Nummer)
          then
            begin
              if MassMibiTxt=nil then ReadFileMibiTxt;
              if IsPrintBioMibi then mibiRec:=GetMibiTxtStr(AnSatz.Teil[i].FixListeNr, ParaFix.Nummer);
            end;

          if (AnSatz.Nummer <> BioMibiCode)
          AND (AnSatz.Nummer <> BioMibiFumiCode) //KAF 01.06.2015 BIO-MIBI. koef is height of row.
          and not isDeckblattAnalyse(AnSatz.Nummer)
          then
            begin
              koef:=0;
            end
            else
            begin
              if IsPrintBioMibi then
              begin
                if (mibiRec.ParamNummer>0) and (mibiRec.ItemNummer>0) and (mibiRec.Day>0) and (mibiRec.Text<>'') then
                  koef:=6
                  else
                  koef:=0;
              end;
            end;

           if Length(st)>0
           then
            begin
              if (AnSatz.Nummer <> BioMibiCode)
              AND (AnSatz.Nummer <> BioMibiFumiCode) //KAF 01.06.2015 BIO-MIBI
              and not isDeckblattAnalyse(AnSatz.Nummer)
              then
                begin
                  RahmenXY(x,z,x+38,z+1,1,0,0);
                  RahmenXY(x+20,z,x+26,z+1,1,0,0);
                end
              else
                begin
                    if not IsPrintBioMibi then
                    begin
                      RahmenXY(x,z,x+38,z+1,1,1,0);
                      RahmenXY(x+20,z,x+26,z+1,1,0,0);
                    end
                    else
                    begin
                      RahmenXY(x,z,x+79,z+1+koef,9,0,0);
                      RahmenXY(x+20,z,x+31,z+1+koef,1,0,0); // unit
                      RahmenXY(x+40,z,x+47,z+1+koef,1,0,0);
                      RahmenXY(x+56,z,x+63,z+1+koef,1,0,0);
                      RahmenXY(x+72,z,x+79,z+1+koef,1,0,0);
                      RahmenXY(x,z+2,x+79,z+1+koef,1,1,0); // Underline.
                      if koef<>0 then RahmenXY(x,z,x+79,z+koef-1,1,0,0);
                    end;
                end;

//MD 04.09.2012 Beginn
              SetSchrift(34,0,0,'');
              if length(st) > 24
                then
                  begin
                    St1:= copy(st, 1, 23);
                    PrintXYreal(x+1,z+0.1,st1);
                    St1:= copy(st, 24, Length(st)-23);
                    PrintXYreal(x+1,z+0.8,st1);
                    SetSchrift(38,0,0,'');
                  end
              else PrintXYreal(x+1,z+0.5,st);
//MD 04.09.2012 Ende

              if (AnSatz.Nummer <> BioMibiCode) AND (AnSatz.Nummer <> BioMibiFumiCode)
              and not isDeckblattAnalyse(AnSatz.Nummer)
              then
                begin
                  PrintXYreal(x+28,z+0.5,Einheit);
                end
              else
                begin
                    if not IsPrintBioMibi then
                    begin
                      PrintXYreal(x+28,z+0.5,Einheit);
                    end
                    else
                    begin
                      PrintXYreal(x+20.5,z+0.5,Einheit); // Move to place for second column.
                    end;
                end;


              //PrintXYreal(x+28,z+0.5,Einheit);                                  //MD 16.01.2012
              if (Untergruppe>0) and (ValNr(AnSatz.Teil[i].Formel[1])<>Untergruppe)
                then PrintXYreal(x+22,z+0.5,'XXX');  //## entwerten wg. Doppel in anderer Abteilung 18.05.06
              //PrintXYR(x+18,z,Strr(AnSatz.Teil[i].MaxWert));



              if (AnSatz.Nummer=BioMibiCode) OR (AnSatz.Nummer=BioMibiFumiCode) or isDeckblattAnalyse(AnSatz.Nummer)
              then
                begin
                  if IsPrintBioMibi then
                    begin
                      //KAF 11.06.2015 Get Mibi-text according params and print it.
                      // get early ******  mibiRec:=GetMibiTxtStr(AnSatz.Teil[i].FixListeNr, ParaFix.Nummer);

                      if (mibiRec.ParamNummer>0) and (mibiRec.ItemNummer>0) and (mibiRec.Day>0) and (mibiRec.Text<>'') then
                      begin
                        SetSchrift(31,0,0,'');

                        mibiTxtStr:=mibiRec.Text;

                        if length(mibiTxtStr)>25*4 then // Cut for 25 simbols in 4 rows.
                        mibiTxtStr:=copy(mibiTxtStr, 0, 25*4);

                        //for k:=2 to (koef div 2) + 1 do // To koef because a box can contain koef/2 (top block) string.
                        for k:=2 to koef  do
                          begin
                            if length(mibiTxtStr) > 0 then
                            begin
                                simbolsInRow:=25; // Max simbols in a print string.
                                simbolsInRow:=GetGoodLen(mibiTxtStr, simbolsInRow);
                                PrintXYreal(x+1,z+k,Trim(StringReplace(copy(mibiTxtStr, 0, simbolsInRow),'|','',[rfReplaceAll, rfIgnoreCase])));
                                Delete(mibiTxtStr, 1, simbolsInRow);
                                if simbolsInRow=0 then break;
                            end;
                          end;
                          SetSchrift(38,0,0,'');
                          SetStyle(1,0,0);
                          //XF 11.06.2017 -- Todaxy = MibiRefDatumPBg
                          PrintXYreal(x+1,z+koef div 2+3+0.5,FormatDateTime('dd.mm.yyyy', IncDay(today, mibiRec.Day)));
                          // XF 11.06.2017 Ende
                          SetStyle(-1,0,0);
                      end;
                    end;
                end;

              z:=z+koef;

              if AnSatz.ProbenscheinMitSollwert>0
                then
                  begin
                    RahmenXY(x,z,x+79,z+1,1,0,0);
                    RahmenXY(x+52,z,x+65,z+1,1,0,0);
                    PrintXYreal(x+42,z+0.5,Strr(AnSatz.Teil[i].MinWertGelbV));
                    PrintXYreal(x+55,z+0.5,Strr(AnSatz.Teil[i].MaxWertGelbV));
                    st:='';
                    if AnSatz.Teil[i].MaxWertGruenV<>AnSatz.Teil[i].MinWertGruenV
                      then st:='-'+Strr(AnSatz.Teil[i].MaxWertGruenV);
                    PrintXYreal(x+69,z+0.5,Strr(AnSatz.Teil[i].MinWertGruenV)+st);
                  end;
              //XF 07.12.2015
              if AnSatz.ProbenscheinGanzeZeile>0 then
              begin
                  RahmenXY(x,z,x+79,z+1,1,0,0);
              end;
              //XF 07.12.2015
              z:=z+2;

              //if (z>69) and (AnSatz.ProbenscheinMitSollwert=0) and (Spalte=1)
              if (z> cMaxZeile) and (AnSatz.ProbenscheinMitSollwert=0) and (Spalte=1)   //XF 17.06.2014
                and (AnSatz.ProbenscheinGanzeZeile=0)                           //XF 07.12.2015
                then
                  begin
                    if (AnSatz.Nummer <> BioMibiCode) AND (AnSatz.Nummer <> BioMibiFumiCode) //KAF 01.06.2015 BIO-MIBI
                    and not isDeckblattAnalyse(AnSatz.Nummer)
                      then
                      begin
                        z:=Merkz; Spalte:=2; // 17.11.2007 wieder oben anfangen für 2.Spalte
                      end;
                  end;

              //if z>66 // XF 17.06.2014 ---> War:: 69
              //if (z>66) or ((z>58) and ((AnSatz.Nummer=BioMibiCode) OR (AnSatz.Nummer=BioMibiFumiCode)))
              if (z> cMaxZeile) or ((z>58) and ((AnSatz.Nummer=BioMibiCode) OR (AnSatz.Nummer=BioMibiFumiCode)
              or isDeckblattAnalyse(AnSatz.Nummer)))
                then     // zwischendurch neuen Kopf
                  begin
                    PrintNewPage;
                    Kopf;
                    zsp[1]:=12; zsp[2]:=12; z:=12; Spalte:=1; x:=1;
                    isTopPage:=true;
                  end;
            end;

           end;


          //RahmenXY(x,z,x+38,z+2,1,0,0);                                       //XF 16.06.2014
          //
          if (z=Merkz) and (Spalte=2) and (x=1) then x:=42;                     //XF 17.06.2014

          RahmenXY(x,z,x+38,z+4,1,0,0);
          SetSchrift(36,0,0,'');

          //XF 08.05.2017 Beginn
          if ((AnSatz.Nummer div 10)=1101158) then
          begin
            RahmenXY(x,z,x+38,z,1,0,0);
            PrintXY(x+1,z,'Weitere Daten: siehe Exceltabelle');
            z:=z+1;
          end;
          //XF 08.05.2017 Ende

          PrintXY(x+1,z,gx('924:Ergebnis: '));
          PrintXY(x+15,z,gx('925:Beginn:'));
          PrintXY(x+24,z,gx('926:Ende:'));
          PrintXY(x+35,z,gx('927:NZ'));
          //XF 08.05.2017 Beginn
          if ((AnSatz.Nummer div 10)=1101158) then
            z:=z+4
          else
            z:=z+5;
          //XF 08.05.2017 Ende

          //XF 16.06.2014 Beginn
          //SetSchrift(38,0,0,'');
          //XF 17.06.2014 Beginn
          if (z>70) and (Spalte=1) and (x=1) then
          begin
            x:=42;
            z:=Merkz;
            Spalte:=2;
          end;
          //XF 17.06.2014 Ende
          RahmenXY(x   ,z,x+ 9,z+2,12,0,0);
          RahmenXY(x+10,z,x+19,z+2,12,0,0);
          RahmenXY(x+20,z,x+29,z+2,12,0,0);
          // MS 25.02.2021
          // Feld fuer Wirkstoff-Nr.
          RahmenXY(x+30,z,x+38,z+2,12,0,0);

          PrintXY(x+ 1,z,gx('5779:Text Nr.:'));
          PrintXY(x+11,z,gx('5779:Text Nr.:'));
          PrintXY(x+21,z,gx('5779:Text Nr.:'));
          // MS 25.02.2021
          PrintXY(x+31,z,'W-Stoff Nr.:');
          SetSchrift(38,0,0,'');
        end;
      //XF
      zsp[Spalte]:=z+3;

      //XF
      if (Spalte=1) and
         //(AnSatz.ProbenscheinMitSollwert>0                                    //XF 07.12.2015
         ((AnSatz.ProbenscheinMitSollwert>0) or (AnSatz.ProbenscheinGanzeZeile>0))  //XF 07.12.2015
        then zsp[2]:=zsp[Spalte];
    end;

//MD 11.09.2013 Beginn
    procedure TeileTextInTextfeld(ps:string; Len:real; var Stl:TStringlist);
    var i : integer;
        sh : string;
    begin {TeileTextInTextfeld}
      Stl.Clear;
      while Length(ps)>0 do
        begin
          if GetArialTextLen(36,0,0,0,ps)<=Len
            then begin Stl.Add(ps); exit; end; // schon fertig, Rest passt, evtl. einzeilig
          i:=Length(ps)-10;
          while (i>0) and (GetArialTextLen(36,0,0,0,Copy(ps,1,i))>Len) do
            i:=i-10;   // in Zehnerschritten, aber nicht negativ
          if i<0 then i:=0;
          j:=i;  // dieser Teil passt auf jeden Fall, ab hier zeichenweise Suche beginnen
          sh:=ps;
          for i:=j+1 to Length(ps) do  // nur noch max. 10mal hochgehen, exaktes Ende suchen
            if GetArialTextLen(36,0,0,0,Copy(ps,1,i))>Len then begin sh:=Copy(ps,1,i-1); break; end;
          if Length(sh)<Length(ps)
            then  // ist noch ein Teilstring, der angepasst werden sollte
              for i:=Length(sh) downto 1 do
                if (sh[i]=' ') or (sh[i]=',') or (sh[i]='.') or (sh[i]=';')
                  then begin sh:=Copy(sh,1,i); break; end;
          Stl.Add(sh);
          i:=Length(sh);  // ohne Trennzeichen: platt umbrechen, sonst am letzten Trennzeichen
          Delete(ps,1,i);
        end;
    end;{TeileTextInTextfeld}

    procedure DruckeTextfeldMehrzeilig(x,ry:integer; Len:real; st:string);
    var j : integer;
        Stl : TStringlist;
    begin {DruckeTextfeldMehrzeilig}
      Stl:=TStringlist.Create;
      TeileTextInTextfeld(st,Len,Stl);
      for j:=0 to Stl.Count-1 do
        Drucker.PrintXYreal(x,ry+j,Stl[j]);
//      if mk+Stl.Count-1>k
//        then k:=mk+Stl.Count-1;
      Stl.Free;
    end;{DruckeTextfeldMehrzeilig}
//MD 11.09.2013 ende

  // MS 08.04.2020
  // Druckt das Ergebnis, wenn nötig, in mehreren Zeilen.
  procedure PrintErgebnis(const aText: string; var y:integer; aSchriftGroesse: integer);
  var
    mZeilenText : string;
    mWoerter : TStringlist;
    i : integer;
  begin
    mWoerter := TStringlist.Create;
    try
      mZeilenText := '';
      // Den Text in die einzelnen Wörter splitten.
      mWoerter.Delimiter := ' ';
      mWoerter.DelimitedText := aText;
      // Wörterliste durchlaufen
      for I := 0 to mWoerter.Count-1 do
      begin
        // Ist das Wort ein Leerzeichen?
        if (Trim(mWoerter[i]) = '')then
          continue;

        // Passt der Zeilentext + des aktuellen Wortes in die Zeile?
        if (GetArialTextLen(aSchriftGroesse,1,0,0,mZeilenText + mWoerter[i] + ' ') < 6.2) then
        begin
          // Der Zeilentext + des aktuellen Wortes passt in die Zeile.
          mZeilenText := mZeilenText + mWoerter[i] + ' ';
        end
        else
        begin
          // Der Zeilentext + des aktuellen Wortes passt nicht in die Zeile.
          // Den Zeilen text drucken
          Drucker.PrintXY(2,y,mZeilenText);
          // Den Zeilentext mit dem aktuellen Wort neu beginnen.
          mZeilenText := Trim(mWoerter[i]);
          // Gibt es noch mehr Wörter in der Liste?
          if(i < mWoerter.Count-1)then
          begin
            // Es gibt noch mehr Wörter in der Liste.
            // Ein Leezeichen zur Worttrennung rechts einfügen.
            mZeilenText := mZeilenText + ' ';
          end;

          // Ist der Zeilentext leer?
          if (Trim(mZeilenText) <> '') then
          begin
            // Der Zeilentext ist nicht leer.
            // In die nächste Zeile gehen.
            Inc(y);
          end;
        end;
      end;//for

      // Ist der Zeilentext leer?
      if(Trim(mZeilenText) <> '')then
      begin
       // Der Zeilentext ist nicht leer.
        Drucker.PrintXY(2,y,mZeilenText);
      end;
    finally
      mWoerter.Free;
    end;
  end;
var
  mBarcodeBitmap: TBitmap;
begin
  Clear(Block,Sizeof(Block));
  NuNr:=0; WdNr:=0; Gruppe:=0;
  Drucker.PrintPageNr:=0;
  PStl:=TStringlist.Create;
  Stl:=TStringlist.Create;
  mParameterData:= TParameterData.Create(nil);
  try
    j:=0;
    zeileFuerUAuftrag := 0;                                                       //XF 28.04.2015
    AktuellPANummer := '';
    mErsterPruefleiter := '';
    //i:=nr;
    for i:=1 to MaxPruefAuftrag do
    begin
      if Data.PruefAuftrag[i].Art>0 then
      begin
        mPI_BarcodeGedruckt := false;
        GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
        Gruppe:=AnSatz.LaborGruppe;
        PStl.Add(Rights('0'+Stri(AnSatz.LaborGruppe),2)+
                 Rights('0'+Stri(Data.PruefAuftrag[i].NachuntersuchNr),2)+
                 Rights('0'+Stri(Data.PruefAuftrag[i].WennDannTabNr),2)+
                 Stri(i));

        if (i=nr) then
          begin
            mErsterPruefleiter := holeErstenPruefleiter(Data,i, TPruefleiterResult.plresKuerzel);
            j:=j+1;
            Block[j].Art:=Data.PruefAuftrag[i].Art;
            Block[j].Gruppe:=AnSatz.LaborGruppe;  // ergänzt 14.08.08
            Block[j].FuerKunde:=Data.PruefAuftrag[i].FuerKunde;
            if GetArialTextLen(38,0,0,0,st+Strip(AnSatz.Kurztext)+', ')>5.5
              then sh2:=sh2+Strip(AnSatz.Kurztext)+', '
              else st:=st+Strip(AnSatz.Kurztext)+', ';

            if Data.Abgeschlossen=1
              then GetArPruefung(Data.PiDat,Data.PILfd,i,PSatz)
              else GetPruefung(Data.PiDat,Data.PILfd,i,PSatz);
            for k:=1 to MaxPruefItems do
              if (AnSatz.Teil[k].FixListeNr>0) and
                 (PSatz.Messwert[k].FixListItem>0)
                then Block[j].Lines:=Block[j].Lines+1
                else
              if (AnSatz.Teil[k].VarListeNr>0) and
                 (PSatz.Messwert[k].VarListItem>0)
                then Block[j].Lines:=Block[j].Lines+1
                else
              if Length(Strip(AnSatz.Teil[k].BezeichnungD))>0
                then Block[j].Lines:=Block[j].Lines+1;

            Block[j].Lines:=Block[j].Lines+4;  // +Überschrift+Ergebnis+Leerz.

            if (AnSatz.ProbenscheinMitSollwert>0)
               or (AnSatz.ProbenscheinGanzeZeile>0)                           //XF 07.12.2015
              then Block[j].Doppelspalte:=1
              else Block[j].Doppelspalte:=0;
            Block[j].NuTermin:=0;
            Block[j].NuTermZeit:=0;
            k:=Data.PruefAuftrag[i].NachuntersuchNr;
            if k>0
              then
                begin
                  Block[j].NuTermin:=Data.NachuntersuchTab[k].TerminDat;
                  Block[j].NuTermZeit:=Data.NachuntersuchTab[k].TerminZeit;
                end;
            if Block[j].NuTermin=0
              then
                begin
                  Block[j].NuTermin:=Data.PruefAuftrag[i].TerminDat;
                  Block[j].NuTermZeit:=Data.PruefAuftrag[i].TerminZeit;
                end;
            if Block[j].NuTermin=0
              then
                begin
                  Block[j].NuTermin:=Data.TerminDat;
                  Block[j].NuTermZeit:=Data.TerminZeit;
                end;
            if Block[j].NuTermin=0
              then
                begin
                  Block[j].NuTermin:=Data.PIDat+7;
                  Block[j].NuTermZeit:=0; // keine Uhrzeit, als KZ für "nur grob gerechnet"
                end;
            Block[j].PaNr:=PSatz.PaNr;
            Block[j].inr:=i;
          end;
      end; //if
    end; //for

    bz:=j;
    if bz=0
      then          // keine Analysen für diese Gruppe gefunden!
        begin
          exit;
        end;
    repeat
      k:=0;
      for i:=1 to bz-1 do
        if Block[i+1].Lines+Block[i+1].Doppelspalte*1000>Block[i].Lines+Block[i].Doppelspalte*1000
          then
            begin
              k:=1;
              Block[0]:=Block[i]; Block[i]:=Block[i+1]; Block[i+1]:=Block[0];
            end;
    until k=0;    // bis fertig sortiert per Bubble-Sort a)Doppelspalte b)Länge
    //bz kann hier eigentlich nur auf 1 stehen, da pro Begleitschein nur 1 Analyse

    GetKunde(Data.KundenNummer0,KuSatz);
    Mehrfach:=false;
    if Data.KundenNummer1>0 then Mehrfach:=true;
    if Data.KundenNummer2>0 then Mehrfach:=true;
    NuNr:=Data.PruefAuftrag[nr].NachuntersuchNr;
    WdNr:=Data.PruefAuftrag[nr].WennDannTabNr;
    Gruppe:=Block[1].Gruppe;  // ergänzt 14.08.08 Peix, wurde falsch angezeigt

    with Drucker do
      begin
        keinGedrPB := false;                                                      //XF 27.01.2017
        //XF 24.09.2014 Beginn --> PA-NUMMER
        //if (Zugriff.Nummer=-1) or (Zugriff.Nummer=995) then { Superuser oder XF }
          if Block[1].PaNr>0 then AktuellPANummer:=Stri(Block[1].PaNr);
        //XF 24.09.2014 Ende --> PA-NUMMER
        Kopf;
        PrintNr:=10;
        if Mehrfach then st:='1. ' else st:='';
        PrintXY(2,-1,st+gx('928:Auftraggeber: '));
        PrintXY(23,-1,Strip(KuSatz.Firma));
        if Length(Strip(KuSatz.Zusatz1))>0
          then
            begin
              PrintWord(' '+Strip(KuSatz.Zusatz1));
              //XF 16.06.2014 Beginn
              if (Length(Strip(KuSatz.KKuerzel))>0) and (Strip(KuSatz.KKuerzel)<>Strip(KuSatz.Firma))
                then
                  begin
                    PrintNewline;
                    PrintXY(23,-1,Strip(KuSatz.KKuerzel));
                  end;
              //XF 16.06.2014 Ende
            end
          else
            begin
              //XF 16.06.2014 Beginn
              if (Length(Strip(KuSatz.KKuerzel))>0) and (Strip(KuSatz.KKuerzel)<>Strip(KuSatz.Firma))
                then
                  begin
                    PrintWord(' ['+Strip(KuSatz.KKuerzel)+']');
                  end;
              //XF 16.06.2014 Ende
            end;
        PrintNewline;

        if (KuSatz.RechZeit_u_koPBn > 4) then                                     //XF 27.01.2017
        begin
          SetStyle(0,0,1);
          PrintXY(2,-1,' (keinen gedr. PB)');
          SetStyle(0,0,-1);
          if (Data.PruefAuftrag[nr].FuerKunde=0) then keinGedrPB := true;
        end;                                                                      //XF 27.01.2017
        PrintXY(23,-1,Strip(KuSatz.KStrasse)+', ');
        st:=Strip(KuSatz.Plz);
        if Length(st)>0 then st:=st+' ';
        PrintWord(st+Strip(KuSatz.Ort)+' '+Strip(Landauslandkz(KuSatz.Landkz, True)));  //MD 03.12.2013
        PrintNewline;
        if Mehrfach
          then
            begin
              SetSchrift(80,0,0,'');
              SetStyle(1,0,0);
              PrintXY(-2,PrintNr-2,'A');
              SetStyle(-1,0,0);
              SetSchrift(38,0,0,'');
            end;
        if Data.KundenNummer1>0
          then
            begin
              GetKunde(Data.KundenNummer1,KuSatz);
              SetSchrift(80,0,0,'');
              SetStyle(1,0,0);
              PrintXY(-2,-1,'B');
              SetStyle(-1,0,0);
              SetSchrift(38,0,0,'');
              PrintXY(2,-1,gx('929:2. Auftraggeber: '));
              PrintXY(23,-1,Strip(KuSatz.Firma));
              if Length(Strip(KuSatz.Zusatz1))>0
                then PrintWord(' '+Strip(KuSatz.Zusatz1));
              PrintNewline;
              if (KuSatz.RechZeit_u_koPBn > 4) then                               //XF 27.01.2017
              begin
                SetStyle(0,0,1);
                PrintXY(2,-1,' (keinen gedr. PB)');
                SetStyle(0,0,-1);
                if (Data.PruefAuftrag[nr].FuerKunde=1) then keinGedrPB := true;
              end;                                                                //XF 27.01.2017
              PrintXY(23,-1,Strip(KuSatz.KStrasse)+', ');
              st:=Strip(KuSatz.Plz);
              if Length(st)>0 then st:=st+' ';
              PrintWord(st+Strip(KuSatz.Ort)+' '+Strip(LandausLandKz(KuSatz.Landkz, true)));  //MD 03.12.2013
              PrintNewline;
            end;
        if Data.KundenNummer2>0
          then
            begin
              GetKunde(Data.KundenNummer2,KuSatz);
              SetSchrift(80,0,0,'');
              SetStyle(1,0,0);
              PrintXY(-2,-1,'C');
              SetStyle(-1,0,0);
              SetSchrift(38,0,0,'');
              PrintXY(2,-1,gx('930:3. Auftraggeber: '));
              PrintXY(23,-1,Strip(KuSatz.Firma));
              if Length(Strip(KuSatz.Zusatz1))>0
                then PrintWord(' '+Strip(KuSatz.Zusatz1));
              PrintNewline;
              if (KuSatz.RechZeit_u_koPBn > 4) then                               //XF 27.01.2017
              begin
                SetStyle(0,0,1);
                PrintXY(2,-1,' (keinen gedr. PB)');
                SetStyle(0,0,-1);
                if (Data.PruefAuftrag[nr].FuerKunde=1) then keinGedrPB := true;
              end;                                                                //XF 27.01.2017
              PrintXY(23,-1,Strip(KuSatz.KStrasse)+', ');
              st:=Strip(KuSatz.Plz);
              if Length(st)>0 then st:=st+' ';
              PrintWord(st+Strip(KuSatz.Ort)+' '+Strip(LandausLandKz(KuSatz.LandKz, True)));   //MD 03.12.2013
              PrintNewline;
            end;
        if Mehrfach=false then PrintNewline;
        RahmenXY(1,10,80,PrintNr-1,1,0,0);
        y:=PrintNr;
        PrintXY(2,y,gx('931:Prüfmuster'));
  //      PrintXY(2,y+1,Strip(Data.Produkt));
        DruckeTextfeldMehrzeilig(2,y+1,0.8,Strip(Data.Produkt));                  //MD 11.09.2013
        PrintXY(13,y,gx('932:Eingang am'));
        PrintXY(13,y+1,DatumStri(Data.ProbenEingang));
        if Data.EingangPer>0
          then
            begin
              calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
              //PrintWord(gx('933: per ')+Strip(ZuSatz.TextD));
              PrintWord(gx('933: per '));                                         // XF 07.04.2016
              PrintXY(13,y+2,Strip(ZuSatz.TextD));                                // XF 07.04.2016
            end;
        PrintXY(31,y,gx('934:Menge'));
        PrintXY(31,y+1,Strip(Data.Anzahl));
        PrintXY(41,y,gx('935:Verpackung'));
        if Data.Verpackung>0
          then
            begin
              calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
              PrintXY(41,y+1,Strip(ZuSatz.TextD));
            end;

        PrintXY(55,y,gx('936:Lagerraum'));
        calls.GetZusatz(izuLagerraum,Data.LagerraumKz,ZuSatz);
        st:=Strip(GetStringAbschnitt(ZuSatz.TextD,0));
        Stl.Add(st);
        StlWordWrap(38,1.4,Stl);
        if Stl.Count>0
          then
            for i:=0 to Stl.Count-1 do
              PrintXY(55,y+1+i,Stl[i]);
        i:=2;
        if Stl.Count>2 then i:=Stl.Count;

        if Data.ProbLagerZeit > 0
          then
            begin
              SetStyle(1,0,0);
              PrintXY(70,y,gx('5503:Lagerzeit'));
              PrintXY(70,y+1,stri(Data.ProbLagerZeit) + ' ' + gx('5504:Monate'));
              setStyle(-1,0,0);
            end;

      RahmenXY(1,y,80,y+i,1,0,0);
      PrintNr:=y+i+1;

      PStl.Sort;

      y:=PrintNr;
      st:='';
      for i:=0 to PStl.Count-1 do
        begin
          if i=0
            then
              begin
                if PStl.Count=1
                  then st:=gx('937:Prüfauftrag : ')
                  else st:=gx('938:Prüfaufträge : ');
              end
            else
              if Copy(PStl[i],1,6)<>Copy(PStl[i-1],1,6)
                then
                  begin
                    PrintXY(2,-1,st);
                    PrintNewline;
                    st:=Space(20); // etwas einrücken
                  end;
          j:=Vali(Copy(PStl[i],7,2));
          GetAnalyseart(Data.PruefAuftrag[j].Art,AnSatz);
          if (i>0) and (Length(Strip(st))>0) then st:=st+', '; // bereits etwas drin
          if Data.PruefAuftrag[j].Status=2  // abgeschlossen
            then st:=st+'(x) '     //##
            else st:=st+'(  ) ';
          st:=st+Strip(AnSatz.Kurztext);
        end;
      if Length(Strip(st))>0
        then
          begin
            PrintXY(2,-1,st);
            PrintNewline;
          end;
      if PrintNr<=y+1 then PrintNewline; // min. 2-zeilig wg. Lesbarkeit

      //XF 07.04.2016 Beginn - Struktur und Herkunfstland
      LoadStruktur(StrukturVz.ReadStr(Data.StrukturKey),Struktur);
      st:=Strip(Struktur.Kuerzel);
      //StrukturLabel.Caption:=calls.GetStrukturString(Struktur)+' '+st;
      PrintXYR(79,y,GetStrukturStringAusKey(Data.StrukturKey) + ' - ' + st);
      PrintXYR(79,y+1,gx('2685:Herkunftsland: ')+strip(Data.HerkunftslandKz));
      //XF 07.04.2016 Ende - Struktur und Herkunfstland

      PrintNr := Math.Max(PrintNr,26);
      RahmenXY(1,y,80,PrintNr-1,1,0,0);  // um alle Prüfaufträge, evtl. mehrzeilig
      // Rahmen für Stempel
      RahmenXY(60,PrintNr-8,80,PrintNr-1,1,0,0);
      PrintXY(65,PrintNr-8,'Ersteinwaage');
      // Rahmen für Gefäß
      RahmenXY(60,PrintNr-1,80,PrintNr-1,1,0,0);
      PrintXY(61,PrintNr-1,'Gefäß    1   2   3   4   5   6');

      //XF 28.04.2015 --> Speichern Zeile um «für Unterauftrag» zu drucken...
      zeileFuerUAuftrag := y;
      //
      y:=PrintNr;
      my:=y;
      SetSchrift(42,0,0,'');
      SetStyle(1,0,0);
      if NuNr=0
        then
          begin
            PrintXY(2,y,gx('939:Ergebnis bis ')+DatumStri(Block[1].NuTermin)); // ab 17.07.06
            j:=Block[1].NuTermZeit;   // korr. 02.12.06
            if j>0 then PrintWord('  '+ZeitStri(j));
//MD 18.10.2001 Beginn
            if PSatz.Unterauftrag>0 then PrintXY(27,y,gx('5482:(abhängig vom Versandtermin der Probe)'));
//MD 18.10.2011 Ende
            y:=y+1;
            if (not keinGedrPB) then                                                //XF 27.01.2017
            begin
              SetSchrift(38,0,0,'');
              SetStyle(-1,0,1);
              PrintXY(2,y,'> Der Kunde benötigt einen gedruckten PB');
              SetSchrift(42,0,0,'');
              SetStyle(1,0,-1);
              //y:=y+1;
            end;                                                                //XF 27.01.2017
          end;

      st:=Strip(Data.IntFirma);
      if (Length(st)>0) and (Length(Strip(Data.IntLandKz))>0) and (Copy(Data.IntLandKz,1,1)<>'_')
        then st:=st+', '+Strip(Data.IntLandKz);
      if Length(st)>0 then st:=gx('940:Versender der Probe: ')+st;
      if Length(st)>0
        then
          begin
            PrintXY(2,y,st); y:=y+1;
          end;
      Stl.Clear;// :=TStringlist.Create;
      lz:=0;
      for i:=1 to 20 do
        if (Data.WennDannTab[i].Art>0) and (Data.WennDannTab[i].WdGrp>0)
          then
            begin
              Stl.Add(Rights('0'+Stri(Data.WennDannTab[i].WdGrp),2)+Rights('0'+Stri(i),2));
              if Data.WennDannTab[i].WdGrp>lz then lz:=Data.WennDannTab[i].WdGrp;// max. Gruppe suchen
            end;
      Stl.Sort;

      if WdNr>0
        then
          begin
            ps:='';
            lz:=0;
            for i:=0 to Stl.Count-1 do
              begin
                j:=Vali(Copy(Stl[i],1,2));     // alte Fälle auflisten
                if j<>lz
                  then
                    begin
                      if Length(ps)>0       // falls jede Gruppe in eigener Zeile stehen soll
                        then
                          begin
                            if lz<WdNr then SetStyle(-1,0,0);  // ohne Fettdruck
                            PrintXY(2,y,ps); ps:=''; y:=y+1;
                            if lz<WdNr then SetStyle(1,0,0);
                          end;
                      lz:=j;
                      if j<=1
                        then st:=gx('941:Wenn ')
                        else st:=gx('942:dann ');
                    end
                  else st:=gx('943: und ');
                j:=Vali(Copy(Stl[i],3,2));
                GetAnalyseart(Data.WennDannTab[j].Art,AnSatz);
                st:=st+Strip(AnSatz.Kurztext)+' ';
                if GetArialTextLen(42,0,0,0,ps+st)>6
                  then begin PrintXY(2,y,ps); ps:=''; y:=y+1; end;
                ps:=ps+st;
              end;
            if Length(ps)>0 then begin PrintXY(2,y,ps); ps:=''; y:=y+1; end;
            SetStyle(1,0,0);
          end;                       // 19.04.05, doch alle wenn/dann auflisten
        Stl.Clear;

        for j:=1 to 10 do
         if j=NuNr    // 13.04.05: nur aktive Nachuntersuchung angeben
         then
         begin
          st:='';
          for i:=1 to MaxPruefauftrag do
          begin
            if Data.PruefAuftrag[i].NachuntersuchNr = j then
            begin
              GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
              if Length(st)>0
                then st:=st+' + ';
              st:=st+Strip(AnSatz.Kurztext);
            end;
          end;

          if Length(st)>0
          then
           begin
            GetZusatz(izuNuAngefordert,Data.NachuntersuchTab[j].NachPer,ZuSatz);
            sh2:=Strip(ZuSatz.TextD);
            st:=gx('947:NU ')+st+gx('948:, angefordert am ')+
                DatumStri(Data.NachuntersuchTab[j].NachAm)+gx('949: per ')+sh2;

            if Data.NachuntersuchTab[j].TerminDat<>0
              then
                begin
                  case Data.NachuntersuchTab[j].TerminDat of
                    1 : mTerminText:=gx('950:eilt');
                    2 : mTerminText:=gx('951:dringend');
                    3 : mTerminText:=gx('952:bis zum Mittag');
                    4 : mTerminText:=gx('953:heute noch');
                    5 : mTerminText:=gx('954:umgehend');
                   else mTerminText:= DatumStri(Data.PruefAuftrag[nr].TerminDat);
                  end;
                  st:=st+gx('955:, Termin: ')+mTerminText;
                  if Data.PruefAuftrag[nr].TerminZeit > 0
                    then st:=st+'  '+ZeitStri(Data.PruefAuftrag[nr].TerminZeit);
                end;

            i:=42;
            PrintErgebnis(st, y, i);
 //           PrintXY(2,y,st);
            if i<42 then SetSchrift(42,0,0,'');
            y:=y+1;
           end;
         end;
        if y>my
          then
            begin
              y:=y+1;
              RahmenXY(1,my,80,y-1,8,0,0);
              SetSchrift(96,0,0,'');
              PrintXY(-3,my,'>');
              PrintXY(82,my,'<');
            end;
        SetSchrift(40,0,0,'');
        Stl.Clear;// :=TStringlist.Create;
        GetStlFromBuffer(Data.Infos,Sizeof(Data.Infos),Stl);
        StlWordWrap(40,6.5,Stl);
        if Stl.Count>0
          then
            begin
              SetStyle(1,0,0);
              for i:=0 to Stl.Count-1 do
                PrintXY(2,y+i,Stl[i]);
              SetStyle(-1,0,0);
              RahmenXY(1,y,80,y+Stl.Count-1,8,0,0);
            end;
        zsp[1]:=y+Stl.Count; zsp[2]:=zsp[1];

              // MS 26.05.2021
      SetSchrift(25,0,0,'');
      SetStyle(-1,0,0);
      PrintXYR(87,48,'KD-Nr.'+IntToStr(KuSatz.Nummer));
      //



        // MS 24.04.2019
        // PI wird unten rechts auf der ersten Seite des Probengleitscheines
        // vertikal als Barcode gedruckt
        if not mPI_BarcodeGedruckt then
        begin
          mPI_BarcodeGedruckt := true;
          st := GetPiKey(PSatz.PiDat,PSatz.PiLfd);
          mBarcodeBitmap := MakeBarcodeAlpha('PI'+st);
          try
            // Barcode ist horizontal, muss aber vertikal gedruckt werden.
            // Daher das Image um 90 Grad drehen.
            RotateBitmap(mBarcodeBitmap, 90, true);
            BildXY(82,50,mBarcodeBitmap,2.2);
            // MS 24.04.2019
            // PI erstmal nicht drucken
            // SetSchrift(25,0,0,'');
            // PrintXYreal(70,z+0.5,'1'+st);
          finally
            mBarcodeBitmap.Free;
          end; // try
        end;//if


        for i:=1 to bz do
          ShowBlock(i, IsPrintBioMibi);  // einzelne Darstellung aller Blöcke, nur 1 Block ab 2006 pro Seite

        PrintNewpage;
      end;
//     TraceEx(Format('DruckeEinzelProbenBegleitschein1-> mAnzahlPBG = %d',[mAnzahlPBG]), gTraceNummern);
  finally
    mParameterData.Free;
    PStl.Free;
    Stl.Free;
  end;

  TraceEx(Format('DruckeEinzelProbenBegleitschein1 Ende -> Nr. %d',[Nr]), gTraceNummern);
end;

procedure DruckeProbenBegleitscheine(var Data:ProbenType; var Drucker:TDru;
                                     Normal:Boolean;
                                     PaNr:Integer;
                                     aProbe: TProbe);
begin
  DruckeProbenBegleitscheine1(Data, Drucker, Normal, PaNr, false, 0, aProbe);
end;

procedure DruckeProbenBegleitscheine1(var Data:ProbenType; var Drucker:TDru; Normal:Boolean; PaNr:Integer;
                                      IsPrintBioMibi:boolean;
                                      MibiRefDatumPBg: TTag;
                                      aProbe: TProbe);
var //j,gr,nu,wd,
    i,j,k,bm : integer;
    found_MB, found_FM, found_SK : Boolean;
    kopiegedruckt : Boolean;                                                    //MD 24.01.2012
    kopiedrucken  : Boolean;                                                    //MD 24.01.2012
    //grFeld : array [0..99] of byte;
    //nuFeld : array [0..5] of byte;
    //wdFeld : array [0..20] of byte;
    AnSatz : AnalyseType;

//MD 09.12.2011 Beginn
    Procedure DruckeVorblatt(var Drucker:TDru);
    var Bitmap:TBitmap;
    begin

      with Drucker do
        begin
          StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
          setstyle(1,0,0);
          if FileExists(NormDirVz+'MIBIHAZARD.JPG') or //##
             FileExists(NormDirVz+'MIBIHAZARD.BMP')    //##
            then
              begin
                if FileExists(NormDirVz+'MIBIHAZARD.JPG')
                      then
                        begin
                          Bitmap:=GetJpegBitmap(NormDirVz+'MIBIHAZARD.JPG',0,0); // Grafik in Originalgröße aus JPG laden
                        end
                      else
                        begin
                          Bitmap:=TBitmap.Create;
                          Bitmap.LoadFromFile(NormDirVz+'MIBIHAZARD.BMP');
                        end;
                BildXYalternativ(35,20,Bitmap,1.85);
                Bitmap.Free;
              end;
          SetSchrift(80,0,0,'ARIAL');
          printXY(10,30,gx('5539:Achtung! Probengefäß NICHT öffnen !'));
          printXY(18,35,gx('5540:Erstzugriff der Mikrobiologie'));
          PrintXY(18,37,gx('5542:auf die Probe sicherstellen !'));
          printXY(5,42,gx('5541:Bitte mikrobiologische Abteilung informieren.'));
          PrintNewPage;
          SetSchrift(34,0,0,'ARIAL');
        end;
    end; {DruckeVorblatt}
//MD 09.12.2011 Ende

//KAF 18.08.2015 Beginn
    Procedure DruckeVorblatt_(var Drucker:TDru);
    var Bitmap:TBitmap;
    begin

      with Drucker do
        begin
          StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
          setstyle(1,0,0);
          if FileExists(NormDirVz+'MIBIHAZARD.JPG') or //##
             FileExists(NormDirVz+'MIBIHAZARD.BMP')    //##
            then
              begin
                if FileExists(NormDirVz+'MIBIHAZARD.JPG')
                      then
                        begin
                          Bitmap:=GetJpegBitmap(NormDirVz+'MIBIHAZARD.JPG',0,0); // Grafik in Originalgröße aus JPG laden
                        end
                      else
                        begin
                          Bitmap:=TBitmap.Create;
                          Bitmap.LoadFromFile(NormDirVz+'MIBIHAZARD.BMP');
                        end;
                BildXYalternativ(35,20,Bitmap,1.85);
                Bitmap.Free;
              end;
          SetSchrift(80,0,0,'ARIAL');
          printXY(10,30,gx('5539:Achtung! Probengefäß NICHT öffnen !'));
          printXY(18,35,gx('5798:Erstzugriff für Füllmenge'));
          PrintXY(18,37,gx('5542:auf die Probe sicherstellen !'));
          printXY(10,40,gx('5799:Bitte Abteilung Handel informieren.'));
          PrintNewPage;
          SetSchrift(34,0,0,'ARIAL');
        end;
    end; {DruckeVorblatt_}
//KAF 18.08.2015 Ende

//XF 06.09.2016 Beginn
    Procedure DruckeVorblattSnsrk(var Drucker:TDru);
    begin
      with Drucker do
        begin
          StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
          setstyle(1,0,0);
          SetSchrift(70,0,0,'ARIAL');
          printXY(4,25,gx('5811:ACHTUNG! Sensorikprobe! Probengefäß nicht öffnen!'));
          printXY(4,30,gx('5812:Bitte die sensorische Abteilung über den Verteiler'));
          printXY(4,32,gx('5813:_DEU_BRE_Sensorikabteilung informieren.'));
          PrintXY(4,35,gx('5814:Ungekühlte Proben in die blaue Kiste legen,'));
          PrintXY(4,37,gx('5815:gekühlte im Kühlschrank,'));
          printXY(4,39,gx('5816:tiefgekühlte im Gefrierschrank lagern.'));
          PrintNewPage;
          SetSchrift(34,0,0,'ARIAL');
        end;
    end; {DruckeVorblattSnsrk}
//XF 06.09.2016 Ende
    Procedure DruckeVorblattK_Honig(var Drucker:TDru);
    begin
      with Drucker do
        begin
          StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
          setstyle(1,0,0);
          SetSchrift(70,0,0,'ARIAL');
          printXY(4,25,'ACHTUNG FOTOGRAFISCHE AUFNAHME');
          printXY(4,27,'DES URSPRUNGSZUSTANDES ERFORDERLICH');
          PrintXYreal(4,32,'Die Probe muss vor allen Analysen');
          PrintXYreal(4,33.5,'in die Sensorik-Abteilung gereicht werden.');
          PrintNewPage;
          SetSchrift(34,0,0,'ARIAL');
        end;
    end; {DruckeVorblattSnsrk}

        Procedure DruckeVorblattHandelsanalytik(var Drucker:TDru);
    begin
      with Drucker
      do begin
        StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
        setstyle(1,0,0);
        SetSchrift(80,0,0,'ARIAL');
        printXY(10,30,gx('5539:Achtung! Probengefäß NICHT öffnen !'));
        printXY(18,35,gx('5798:Erstzugriff für Füllmenge'));
        PrintXY(18,37,gx('5542:auf die Probe sicherstellen !'));
        printXY(6,40,'Bitte Abteilung Handelsanalytik informieren.');
        PrintNewPage;
        SetSchrift(34,0,0,'ARIAL');
      end; //with
    end; {DruckeVorblattHandelsanalytik}
var
  mAnzahlPBG, mAnz, m, n : integer;
  mPruefSatz : TPruefsatz;
  mVorblattID: integer;
  mVorblattKategorie: TVorblattKategorie;
begin {DruckeProbenBegleitscheine}
  if not Assigned(aProbe)
  then begin
    LadisMessage('Fehler in "DruckeProbenBegleitscheine1" -> "aProbenListe" ist nicht gesetzt!');
    exit;
  end;

//MD 09.12.2011 Beginn
  found_MB := false;
  found_FM := false;
  found_SK := false;
  kopiedrucken:= false;                                                         //MD 24.01.2012
  kopiegedruckt:= false;                                                        //MD 02.07.2013
  i:=1;                                                                         //MD 15.07.2013
  repeat
    try
      if (Data.PruefAuftrag[i].Art>0)
      and (Data.PruefAuftrag[i].Status = 0)then
      begin
        GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
        mVorblattID := TAnalyseDB.StaticVorblattPBG(Data.PruefAuftrag[i].Art);
        if (mVorblattID = 0)
        then continue;

        mVorblattKategorie := TVorblattManager.StaticLadeVorblattKategoriePerID(mVorblattID);
        case mVorblattKategorie of
          TVorblattKategorie.vbkBio: begin
            if not found_MB
            then begin
              found_MB := true;
              DruckeVorblatt(Drucker);
            end;//if
          end;// TVorblattKategorie.vbkBio

          TVorblattKategorie.vbkHandel: begin
            if not found_FM
            then begin
              DruckeVorblatt_(Drucker);
              found_FM := True;
            end;//if
          end; // TVorblattKategorie.vbkHandel

          TVorblattKategorie.vbkSensorik: DruckeVorblattK_Honig(Drucker);

          TVorblattKategorie.vbkGefrierschrank: begin
            if not found_SK
            then begin
              DruckeVorblattSnsrk(Drucker);
              found_SK := true;
            end;//if
          end;//TVorblattKategorie.vbkGefrierschrank

          TVorblattKategorie.vbkHandelsanalytik: DruckeVorblattHandelsanalytik(Drucker);

          else begin
            LadisMessage(Format('Kann Vorblatt für Analyse "%s" nicht identifizieren!',[Strip(AnSatz.Oberbegriff)]), mtWarning);
            Continue;
          end;
        end;//case
      end;//if
    finally
      i:=i+1;
    end;
  until ( (i>=MaxPruefAuftrag) or (found_MB and found_SK) or (found_FM and found_SK) );

  TraceEx(Format('DruckeProbenBegleitscheine1 -> aProbe.PruefsatzListe.Count = %d',[aProbe.PruefsatzListe.Count]), gTraceNummern);
  // Hier ist voruebergehend nur noch ein gueltiger Pruefsatz zum Druck im Array.
  for i := 0 to aProbe.PruefsatzListe.Count-1 do
  begin
    mPruefSatz := aProbe.PruefsatzListe[i];
    mAnzahlPBG := TAnalyseDB.StaticProbenPBG(mPruefSatz.LadisPruefsatz.Analyseart);
    TraceEx(Format('DruckeProbenBegleitscheine1 -> mAnzahlPBG = %d',[mAnzahlPBG]), gTraceNummern);
    if (mAnzahlPBG = 0)
    then continue;

    // Da alle ProbenPruefauftraege bis auf den, der â€žmPruefsatzâ€œ entspricht,
    // aus dem Array geloescht wurden, wird auch nur dieser gedruckt
    if (mPruefSatz.LadisPruefsatz.Analyseart > 0)
    and ((Normal) or (mPruefSatz.LadisPruefsatz.PaNr = PaNr)) then
    begin
      GetAnalyseart(mPruefSatz.LadisPruefsatz.Analyseart,AnSatz);
      bm:=0;
      for mAnz := 0 to mAnzahlPBG-1
      do begin
        for j:=1 to AnSatz.AnzahlWerte do                                     //MD 13.01.2012
          begin
            k:=ValNr(AnSatz.Teil[j].Formel[1]);
            if k>0
              then SetFlag(k,bm);
          end;

        if bm=0 then
        begin
          if IsPrintBioMibi
          then begin //KAF 18.06.2015
            if (mPruefSatz.LadisPruefsatz.Analyseart = BioMibiCode)
            OR (mPruefSatz.LadisPruefsatz.Analyseart = BioMibiFumiCode)
            or isDeckblattAnalyse(mPruefSatz.LadisPruefsatz.Analyseart)
            then DruckeEinzelProbenBegleitschein1(mPruefSatz.LadisPruefsatz.ULfd ,0,Data,Drucker, kopiegedruckt, kopiedrucken, IsPrintBioMibi, MibiRefDatumPBg)
          end
          else DruckeEinzelProbenBegleitschein(mPruefSatz.LadisPruefsatz.ULfd ,0,Data,Drucker, kopiegedruckt, kopiedrucken)
        end
        else begin
          for j:=1 to 9
          do  begin
            if Isset(j,bm)
            and not IsPrintBioMibi //KAF 18.06.2015
            then DruckeEinzelProbenBegleitschein(mPruefSatz.LadisPruefsatz.ULfd ,j,Data,Drucker, kopiegedruckt, kopiedrucken);

          end;//for
        end; // if
      end;//for

      TPerformanceInfoData.StaticDruckZeitpunktPBS(ValI(TProbe.Static_GetPI(Data)), mPruefSatz.LadisPruefsatz.Analyseart, mPruefSatz.LadisPruefsatz.ULfd)
    end; //if
  end;// for

  TraceEx('DruckeProbenBegleitscheine-> Ende', gTraceNummern);
end; {DruckeProbenBegleitscheine}

procedure DruckeAiBericht(MitLogo:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru);
{var i,y,yy,ay,my,Len,j,k,yoffset,Sprache,UnterZ,mx,z,zz : integer;
    st,sh,psa,psb,psc : string;
    lsh,ErgebnisSt : ansistring;
    ayr : real;
    r,r1,r2,r3,r4 : real;
    b,KopfFlag : boolean;
    Unterseite : integer;
    MaxSeitenzahl : integer;
    Cnt : array [0..4] of integer;
    KuSatz,OrgKuSatz : KundenType;
    Struktur : StrukturType;
    Ergebnis : ErgebnisType;
    iStl : TStringlist;   }
{     16.11.10
    procedure PrintLogo;
    var Bitmap : TBitmap;
    begin
      with Drucker do
        begin
          if FileExists(NormDirVz+'LOGO-Untertitel.BMP')=false
            then begin PrintLogoAlt; exit; end; // mit altem Logo, falls möglich
          Bitmap:=TBitmap.Create;
          Bitmap.LoadFromFile(NormDirVz+'LOGO-Untertitel.BMP');
          if Bitmap.Width=0
            then Bitmap.LoadFromFile(NormDirVz+'LOGO-Untertitel.BMP'); // nochmals laden?
          //ZurInfo('Neues Logo verwenden x='+Stri(Bitmap.width)+' y='+Stri(Bitmap.height));
          BildXYalternativ(52,4,Bitmap,1.4);
          BildXY(52,4,Bitmap,1.4);  // 2x ausgeben
          Bitmap.Free;
          SetSchrift(40,0,0,'Arial');
          //PrintXYreal(80,5.5,'GmbH');
          //PrintXY(56,7,'Angewandte Chemische Analytik');
        end;
    end;
    procedure PrintAkkreditierungLogo;
    var Bitmap : TBitmap;
        y,gr : real;
    begin
      with Drucker do
        begin
          if FileExists(NormDirVz+'AKKRLOGO.BMP')=false
            then begin ZurInfo('Das AKKR-Logo fehlt.'); exit; end;  // ohne Logo
          if MitLogo then y:=4.0 else y:=1.7;
          if MitLogo then gr:=1.5 else gr:=1.5;
          Bitmap:=TBitmap.Create;
          Bitmap.LoadFromFile(NormDirVz+'AKKRLOGO.BMP');
          BildXYalternativ(2,y,Bitmap,gr);
          BildXY(2,y,Bitmap,gr);  // 2x ausgeben
          Bitmap.Free;
          SetSchrift(30,0,0,'Arial');
          PrintXYreal(4,y+3,'DAP-PL-3552.00');

          exit;  // wieder raus am 4.12.06, noch nicht benutzt
          Bitmap:=TBitmap.Create;
          Bitmap.LoadFromFile(NormDirVz+'DAPLOGO.BMP');
          BildXYalternativ(45,y,Bitmap,1.2);
          BildXY(45,y,Bitmap,1.2);  // 2x ausgeben
          Bitmap.Free;
          Bitmap:=TBitmap.Create;
          Bitmap.LoadFromFile(NormDirVz+'ILACLOGO.BMP');
          BildXYalternativ(46,y+1.5,Bitmap,1.2);
          BildXY(46,y+1.5,Bitmap,1.2);  // 2x ausgeben
          Bitmap.Free;

          exit;
          if FileExists(NormDirVz+'AKSLOGO.BMP')=false then exit;  // ohne Logo
          if MitLogo then y:=4.0 else y:=1.7;
          if MitLogo then gr:=2.5 else gr:=2.5;
          Bitmap:=TBitmap.Create;
          Bitmap.LoadFromFile(NormDirVz+'AKSLOGO3.BMP');
          BildXY(18,y+0.5,Bitmap,gr);
          Bitmap.Free;
          SetSchrift(30,0,0,'Arial');
          //PrintXYreal(4,y+3,'DAP-PL-3552.00');
        end;
    end;
    procedure PrintKopf;
    var st,sh : string;
        j : integer;
        zr1,zr2,zr3 : real;
        d : TTag;
        //bm : TBitmap;
        //Stl : TStringlist;
        procedure Akkreditierung;
        var x,y : real;
            procedure pr(st:string);
            begin
              while GetArialTextLen(28,0,0,0,st)<2.5 do st:=' '+st+' ';
              Drucker.PrintXYreal(x,y,st);
              y:=y+0.7;
            end;
        begin
          if MitLogo
            then PrintAkkreditierungLogo
            else
              case Fix.FixData.AkkreditLogo of
                1 : PrintAkkreditierungLogo;
                2 : if (PSatz.Akkreditiert=1) then PrintAkkreditierungLogo;
              end;
          with Drucker do
            begin
              SetSchrift(28,0,0,'');   // statt 36
              if MitLogo then y:=4.3  else y:=2.0;
              if MitLogo then x:=15.0 else if Fix.FixData.AkkreditLogo=0 then x:=11 else x:=16;
              if Sprache=1
                then
                  begin
                    pr('Testing laboratory accredited by the DAP Deutsche');
                    pr('Akkreditierungssystem Prüfwesen GmbH according to');
                    pr('DIN EN ISO/IEC 17025. The accreditation is only');
                    pr('valid for the test methods marked with (a).');
                  end
                else
                  begin
                    pr('Durch die DAP Deutsche Akkreditierungssystem');
                    pr('Prüfwesen GmbH akkreditiertes Prüflaboratorium');
                    pr('nach DIN EN ISO/IEC 17025. Die Akkreditierung gilt');
                    pr('nur für die mit (a) gekennzeichneten Prüfverfahren.');
                  end;
            end;
        end;
    begin
      //terseite:=Unterseite+1;   // wird extern hochgezählt, kurz vor Ende der Seite
      with Drucker do
        begin
          SetSchrift(44,0,0,'Arial');
          //SetStyle(0,0,0);
          RahmenXY(1,8,81,10,4,0,0);
          sh:='';
          j:=((PSatz.PbKorrNr-1) div 26);  // 0=1..26, 1=27..52 usw
          case PSatz.PbKorrNr of
           0 : ;
           1..26 : sh:=Chr(64+PSatz.PbKorrNr);
           else sh:=Chr(64+j)+Chr(96+((PSatz.PbKorrNr-1) mod 26)+1); // Aa
          end;
          sh:=GetPiKey(PSatz.PbDat,PSatz.PbLfd)+sh;
          if Sprache=1
            then st:=' Additional Information to PB'
            else st:=' Zusätzliche Informationen zum PB';
          PrintXYreal(2,8.5,'AI'+sh+st+sh);
          SetSchrift(48,0,0,'Arial');
          if Sprache=1
            then st:='DATE: '
            else st:='DATUM: ';
          d:=PSatz.PbDat;
          if PSatz.PbKorrNr<>0 then d:=PSatz.AbschlussDat;
          if d=0 then d:=DatumVali(Datum);
          //PrintXY(54,9,st+Datumstri(d));
          PrintXYR(80,-2,st+Datumstri(d));

          SetSchrift(36,0,0,'Arial');
          if Sprache=1
            then st:='(residues below and above the limit of quantification)'
            else st:='(Werte unterhalb und oberhalb der Bestimmungsgrenze)';
          PrintXYreal(2,9.8,st);

          SetSchrift(34,0,0,'');   // statt 36
          if MitLogo
            then
              begin
                if IntertekFlag=3
                  then
                    begin
                      zr1:=69.8; zr2:=70.5; zr3:=71.2;
                      SetSchrift(26,8,0,'FrutigerLTStd-Light');   // 8=Intertek-Systemfarbe
                      PrintXYreal(-3,zr1,'Intertek Food Services GmbH');
                      PrintXYreal(-3,zr2,'Olof-Palme-Straße 8');
                      PrintXYreal(-3,zr3,'28719 Bremen, Germany');
                      PrintXYreal(14,zr1,'Tel.: +49 421 65 727 1');
                      PrintXYreal(14,zr2,'Fax: +49 421 65 727 222');
                      PrintXYreal(14,zr3,'applica@intertek.com');
                      PrintXYreal(29,zr1,'Sitz Leinfelden-Echterdingen');
                      PrintXYreal(29,zr2,'Registergericht Stuttgart, HRB 730938');
                      PrintXYreal(29,zr3,'USt-IdNr. DE 185128973');
                      PrintXYreal(51.79,zr1,'Geschäftsführer');
                      PrintXYreal(51.79,zr2,'Dr. Heino Steinmetz');
                      PrintXYreal(51.79,zr3,'Dr. Jochen P. Zoller');
                      SetSchrift(18,8,0,'Arial');   // 8=Intertek-Systemfarbe
                      PrintXYreal(64,zr1,'Nach DIN EN ISO/IEC 17025 durch die');
                      PrintXYreal(64,zr1+0.4,'DAP Deutsches Akkreditierungssystem');
                      PrintXYreal(64,zr1+0.8,'Prüfwesen GmbH akkreditiertes Prüflabo-');
                      PrintXYreal(64,zr1+1.2,'ratorium. Die Akkreditierung gilt für die in');
                      PrintXYreal(64,zr1+1.6,'der Urkunde aufgeführten Prüfverfahren.');
                    end;
              end;
          PrintXY(-7,26,'-');
          SetSchrift(34,0,0,'');   // statt 36
        end;
    end;
   {procedure UnterschriftTeil;
   var i : integer;
       st,sh : string;
       procedure UnterschriftBild(nr:integer);
       var mx : integer;
           Mixed : boolean;
           y : real;
           b4 : array [1..4] of byte;
           fn : string;
           fs : TFileStream;
           ms : TMemorystream;
           bm : TBitmap;
       begin
         Mixed:=true;
         fn:=NormDirVz+'Untersch\Unt'+Stri(nr)+'.DES';  // verschlüsselte Unterschrift suchen
         if FileExists(fn)=false
           then       // nicht vorhanden, offene Bitmap suchen
             begin
               fn:=NormDirVz+'Untersch\Unt'+Stri(nr)+'.BMP';
               if FileExists(fn)=false
                 then exit;
               Mixed:=false;
             end;
         fs:=TFileStream.Create(fn,fmOpenRead or fmShareDenyNone);
         ms:=TMemorystream.Create;
         mx:=fs.Size;
         while fs.Position<mx do
           begin
             fs.Read(b4,4);
             if Mixed
               then
                 begin
                   b4[1]:=b4[1] xor $37;
                   b4[2]:=b4[2] xor $88;
                   b4[3]:=b4[3] xor $26;
                   b4[4]:=b4[4] xor $14;
                 end;
             ms.Write(b4,4);
           end;
         fs.Free;
         if Mixed=false
           then
             begin
               fn:=NormDirVz+'Untersch\Unt'+Stri(nr)+'.DES';
               fs:=TFileStream.Create(fn,fmCreate or fmShareExclusive);
               fs.Size:=0;
               mx:=ms.Size;
               ms.Position:=0;
               while ms.Position<mx do
                 begin
                   ms.Read(b4,4);
                   b4[1]:=b4[1] xor $37;
                   b4[2]:=b4[2] xor $88;
                   b4[3]:=b4[3] xor $26;
                   b4[4]:=b4[4] xor $14;
                   fs.Write(b4,4);
                 end;
               fs.Free;
               ZurInfo('Die verschlüsselte Datei '+fn+' wurde erstellt. Die Originaldatei kann gelöscht werden.');
               //fn:=NormDirVz+'Untersch\Unt'+Stri(nr)+'.BMP';
               //DeleteFile(fn);
             end;
         ms.Position:=0;
         bm:=TBitmap.Create;
         try
           bm.LoadFromStream(ms);
         except
           bm:=nil;
           ZurInfo('Die Datei '+fn+' ist keine passende Windows-Bitmap.');
         end;
         ms.Free;
         y:=bm.Height/100;
         Drucker.BildXYalternativ(1,60.9-y,bm,1.6);
         bm.Free;
       end;
   begin
     with Drucker do
       begin
         //if MitLogo=false  // ohne Unterschrift: Strich drucken 04.11.2005
         //  then RahmenXY(1,62,30,61,4,0,0);

         SetSchrift(40,0,0,'');
         st:=GetUnterschrift(PSatz.UnterschriftNr);
         sh:=GetStringAbschnitt(st,0);

         PrintXYreal(2,62.5,sh);
         SetStyle(0,0,1);
         SetSchrift(36,0,0,'');
         PrintXYreal(2,63.5,'');
         for i:=1 to 3 do
           begin
             sh:=GetStringAbschnitt(st,i);
             if Length(sh)>0
               then
                 begin
                   if i>1 then PrintWord(', ');
                   PrintWord(sh);
                 end;
           end;
         SetStyle(0,0,-1);
         //if MitLogo
         //  then UnterschriftBild(PSatz.UnterschriftNr);
       end;
   end;     {
   procedure Anfangsteil(Schongedruckt:integer);
   var i,my,x2,x4 : integer;
       st : string;
       Stl : TStringlist;
   begin
    with Drucker do
    begin
      StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
      if (Drucker.DruckerNummer=4) and
         (Copy(Drucker.Titel,1,2)='@@')  // als Kennung für PDF-Mailer
        then
          begin
            Drucker.PrintLine('@@df'+NormDirVz+'PDF@@');  // Speicherpfad
            Drucker.PrintLine('@@sfAI'+GetPiKey(PSatz.PbDat,PSatz.PbLfd)+'@@');  // Dateiname
            Drucker.PrintLine('@@bp@@');  // kein Briefpapier
            Drucker.PrintLine('@@se1@@'); // falls ex. überschreiben
            Drucker.PrintLine('@@srP@@'); // drucken erlauben
            Drucker.PrintLine('@@sd0@@'); // nicht anzeigen
            Drucker.PrintLine('@@od0@@'); // ohne Ausgabedialog
            Drucker.PrintLine('@@ml0@@'); // nicht als EMail
          end;
      if MitLogo
        then ;//PrintLogo;
      PrintKopf;
      if Schongedruckt>0
        then
          begin
            PrintNr:=15;
            y:=15;
            exit;
          end;

      y:=20; my:=y;
      RahmenXY(1,y,81,y-1,2,0,0);
      SetSchrift(36,0,0,'');
      psa:=Strip(Data.Charge1);
      psb:=Strip(Data.Charge2);
      psc:='';
      repeat
        yy:=0;
        if Length(psa)=0 then begin psa:=psb; psb:=''; yy:=yy+Length(psa); end;
        if Length(psb)=0 then begin psb:=psc; psc:=''; yy:=yy+Length(psb); end;
      until yy=0;
      if Sprache=1 then x4:=46 else x4:=50;
      if (Length(psc)>0) and (GetArialTextLen(36,1,0,0,psb+'  '+psc)<x4/10)
        then begin psb:=psb+'  '+psc; psc:=''; end;
      if (Length(psb)>0) and (GetArialTextLen(36,1,0,0,psa+'  '+psb)<x4/10)
        then begin psa:=psa+'  '+psb; psb:=psc; psc:=''; end;
      //if Length(psa)=0 then psa:=Strip(Data.Produkt);
      //if (Length(psb+psc)<50) and (Length(psc)>0)
      //  then begin psb:=psb+'  '+psc; psc:=''; end;
      //if (Length(psa+psb)<50) and (Length(psb)>0)
      //  then begin psa:=psa+'  '+psb; psb:=psc; psc:=''; end;

      yy:=0;  // psa muss immer belegt sein
      if Length(psb)>0 then yy:=yy+1;
      if Length(psc)>0 then yy:=yy+1;
      while GetArialTextLen(36,1,0,0,psa)>x4/10 do Delete(psa,Length(psa),1);
      while GetArialTextLen(36,1,0,0,psb)>x4/10 do Delete(psb,Length(psa),1);
      if Sprache=1
        then
           begin             // englisch
              SetStyle(1,0,0);
              PrintXY(2,y,'Our reference no.');
              SetStyle(-1,0,0);
              PrintXY(2,y+1,'Product');
              PrintXY(2,y+2,'Sample description / Batch');
              x2:=25;
           end
        else
            begin
              SetStyle(1,0,0);
              PrintXY(2,y,'Unsere Proben-Nr. ');
              SetStyle(-1,0,0);
              PrintXY(2,y+1,'Produkt');
              PrintXY(2,y+2,'Kennung / Charge');
              x2:=19;
            end;

      SetStyle(1,0,0);
      PrintXY(x2,y,cxPI+GetPiKey(Data.PIDat,Data.PiLfd));
      SetStyle(-1,0,0);
      PrintXY(x2,y+1,Strip(Data.Produkt));
      SetStyle(1,0,0);
      PrintXY(x2,y+2,psa);
      if yy>=1 then PrintXY(x2,y+3,psb);
      if yy>=2 then PrintXY(x2,y+4,psc);
      SetStyle(-1,0,0);
      y:=y+yy+3;
      for i:=my to y-1 do PrintXY(x2-1,i,':');

      Stl:=TStringlist.Create;
      for i:=0 to 12 do Stl.Add('');  // alle Felder als Leerfelder anlegen
      SetSchrift(30,0,0,'');
      RahmenXY(1,y+1,81,y,2,0,0);
      Stl.Free;

      my:=y+3;
      y:=50-AnSatz.AnzahlWerte-UnterZ-Schongedruckt;

      if y>29 then y:=29;          // entspricht 7 Werten als Mindestmaß
      if y<my then y:=my;          // nicht früher anfangen, als schon bedruckt

      if Sprache=1
        then st:='ANALYSIS REQUESTED: '+Strip(AnSatz.LangtextE)
        else st:='PRÜFAUFTRAG: '+Strip(AnSatz.LangtextD);
      i:=45;
      repeat
        i:=i-1;
      until GetArialTextLen(i,1,1,0,st)<6.3;
      SetSchrift(i,0,0,'');
      //SetStyle(1,1,0);
      PrintXY(2,y,st);
      //SetStyle(-1,-1,0);
      y:=y+2;
      SetSchrift(40,0,0,'');
    end;
   end;
   procedure Kopfzeile1;
   var st,sh1,sh2 : string;
   begin
     with Drucker do
       begin
             RahmenXY(1,y,81,y+1,2,0,0);
             SetSchrift(40,0,0,'');
             SetStyle(0,0,0);
             if Sprache=1
               then st:='Product Identification :  '
               else st:='Chargenbezeichnung :  ';
             PrintXY(2,y,st);
             r:=GetArialTextLen(40,0,0,0,st);
             sh1:=Strip(Data.Charge1);
             sh2:=Strip(Data.Charge2);
             r1:=GetArialTextLen(40,0,0,0,sh1);
             r2:=GetArialTextLen(40,0,0,0,sh2+' ');
             st:=sh1;
             if r+r1<8.0
               then
                 begin
                   if (Length(sh2)>0) and (r+r1+r2<7.8)
                     then st:=st+' '+sh2;
                 end;
             if r+GetArialTextLen(40,1,0,0,st)<7.9
               then SetStyle(1,0,0)
               else
                 if r+GetArialTextLen(40,0,0,0,st)<6.45
                   then
                   else
                     begin
                       i:=40;
                       repeat
                         i:=i-1;
                       until r+GetArialTextLen(i,0,0,0,st)<6.45;
                       SetSchrift(i,0,0,'');
                     end;
             PrintWord(st);
             SetStyle(-1,0,0);
             y:=y+1;
             //RahmenXY(1,y,80,y,0,0,0);
             SetSchrift(34,0,0,'');
             //PrintXYreal(2,y+0.2,'Inhaltsstoff');

             if Sprache=1
               then st:='Result  *'
               else st:='Befund  *';
             PrintXYreal(51,y+0.2,st);
             //PrintXYreal(65,y+0.2,'Einheit');
             SetSchrift(40,0,0,'');
       end;
   end;
   procedure Kopfzeile2;
   begin
     with Drucker do
       begin
             RahmenXY(1,y,80,y+1,2,0,0);
             SetSchrift(34,0,0,'');
             case Sprache of
              1 : begin   // englisch
                    PrintXYreal(2,y+0.2,'Analyte(s)');
                    SetStyle(1,0,0);
                    PrintXYreal(24,y+0.2,'Result');
                    //if AnSatz.ErgebnisDarstellung=1 then PrintWord('  *');
                    PrintXYreal(33,y+0.2,'Unit');
                    SetStyle(-1,0,0);
                    PrintXYreal(44,y+0.2,'Regular');
                    PrintXYreal(53,y+0.2,'Specification');
                    PrintXYreal(65,y+0.2,'Method');
                  end;
                else
                  begin
                    PrintXYreal(2,y+0.2,'Analyt/en');
                    SetStyle(1,0,0);
                    PrintXYreal(24,y+0.2,'Ergebnis');
                    //if AnSatz.ErgebnisDarstellung=1 then PrintWord('  *');
                    PrintXYreal(33,y+0.2,'Einheit');
                    SetStyle(-1,0,0);
                    PrintXYreal(44,y+0.2,'Sollwert');
                    PrintXYreal(53,y+0.2,'Spezifikation');
                    PrintXYreal(65,y+0.2,'Methode');
                  end;
             end;
       end;
   end;
   procedure Kopfzeile3;
   begin
     with Drucker do
       begin
         RahmenXY(1,y,81,y+1,2,0,0);
         SetSchrift(34,0,0,'');
         case Sprache of
           1 : begin   // englisch
                 PrintXYreal(2,y+1.0,'Analyte(s)');
                 PrintXYreal(39,y+1.0,'Result');
                 PrintXYreal(50,y+1.0,'Unit');
                 //PrintXYreal(61,y+1.0,'Method');
               end;
           else
               begin
                 PrintXYreal(2,y+1.0,'Analyt/en');
                 PrintXYreal(39,y+1.0,'Ergebnis');
                 PrintXYreal(49,y+1.0,'Einheit');
                 //PrintXYreal(61,y+1.0,'Methode');
               end;
         end;
         SetSchrift(40,0,0,'');
       end;
   end;
   procedure Kopfzeile5;
   begin
     with Drucker do
       begin
         RahmenXY(1,y,81,y+1,2,0,0);
         SetSchrift(34,0,0,'');
         case Sprache of
           1 : begin   // englisch
                 PrintXYreal(2,y+1.0,'Analyte(s)');
                 PrintXYreal(37,y+1.0,'Result');
                 //PrintXYreal(61,y+1.0,'Method');
               end;
           else
               begin
                 PrintXYreal(2,y+1.0,'Analyt/en');
                 PrintXYreal(37,y+1.0,'Ergebnis');
                 //PrintXYreal(61,y+1.0,'Methode');
               end;
         end;
         SetSchrift(40,0,0,'');
       end;
   end;
   procedure Kopfzeile10;  // Pollen
   begin
     with Drucker do
       begin
         if Cnt[4]>0 then y:=y+2; // mehr Platz, weil Beurteilung auf 2. Seite kommt
         SetSchrift(40,0,0,'');
         SetStyle(0,1,0);
         if Sprache=1
           then PrintXYreal(2,y-0.5,'Pollen by Microscopy:')
           else PrintXYreal(2,y-0.5,'Pollenanalyse:');
         SetStyle(0,-1,0);
         if Sprache=1
           then Printword('    DIN 10760')
           else Printword('    Mikroskopie, DIN 10760');
         if PSatz.Unterauftrag=1            // hinzugefügt 19.05.06
           then
             if Sprache=1
               then PrintWord('   (S)')
               else Printword('   (U)');
         PrintWord('  (a)');
         y:=y+1;
         RahmenXY(1,y,81,y+1,2,0,0);
         SetSchrift(40,0,0,'');
         SetStyle(1,0,0);
         case Sprache of
           1 : begin   // englisch
                 PrintXYreal(2,y+1.0,'Classification');
                 PrintXYreal(31,y+1.0,'Rel.content [%]');
                 PrintXYreal(45,y+1.0,'Pollen type');
               end;
           else
               begin
                 PrintXYreal(2,y+1.0,'Klassifizierung');
                 PrintXYreal(31,y+1.0,'rel. Anteil [%]');  // 37 -> 31  18.05.06
                 PrintXYreal(45,y+1.0,'Pollentyp');        // 53 -> 45
               end;
         end;
         SetStyle(-1,0,0);
         SetSchrift(40,0,0,'');
       end;
   end;
   procedure Kopfzeile14;  // GeleeRoyale
   begin
     with Drucker do
       begin
         y:=y+1;
         RahmenXY(1,y,81,y+1,2,0,0);
         SetSchrift(40,0,0,'');
         //SetStyle(1,0,0);
         case Sprache of
           1 : begin   // englisch
                 PrintXYreal(2,y+0.8,'Analyte(s)');
                 PrintXYreal(39,y+0.8,'Result / Unit');
                 //PrintXYreal(65,y+0.8,'Method');
               end;
           else
               begin
                 PrintXYreal(2,y+0.8,'Analyt/en');
                 PrintXYreal(39,y+0.8,'Ergebnis / Einheit');
                 //PrintXYreal(65,y+0.8,'Methode');
               end;
         end;
         //SetStyle(-1,0,0);
         SetSchrift(40,0,0,'');
       end;
   end;
   procedure PollenEintrag(Stufe:integer; Wert:real; PollenNr:integer);
   var st : string;
   begin
     y:=ay+zz+2;
     with Drucker do
       begin
         //RahmenXY(1,y,81,y+1,2,0,0);
         case Sprache of
           1 : begin   // englisch
                 case Stufe of
                  1 : begin
                        PrintXYreal(2,y,'Main pollen');
                        PrintXYreal(24,y,'(>45%)');
                      end;
                  2 : begin
                        PrintXYreal(2,y,'Accompanying pollen');
                        PrintXYreal(24,y,'(>15%)');
                      end;
                  3 : begin
                        PrintXYreal(2,y,'Significant isolated pollen');
                        PrintXYreal(24,y,'(');
                        SetSchrift(40,0,0,'Symbol');
                        Printword(#179);
                        SetSchrift(40,0,0,'Arial');
                        Printword(' 3%)');
                      end;
                 end;
                 if Wert=0
                   then
                     begin
                       st:='none';
                       if Cnt[1]+Cnt[2]+Cnt[3]=0 then st:='n.a.';
                       PrintXYreal(31,y,st);
                     end
                   else PrintXYreal(31,y,Strr(Wert));
                 if PollenNr>0
                   then
                     begin
                       st:=GivePollenWert(PollenNr,11); // engl|botanisch|Gruppe
                       sh:=GetStringAbschnitt(st,1);
                       PrintXYreal(45,y,sh);
                       sh:=GetStringAbschnitt(st,0);    // englisch
                       SetSchrift(34,0,0,'');
                       PrintXYreal(65,y,sh);
                       SetSchrift(40,0,0,'');
                     end;
               end;
           else
               begin
                 case Stufe of
                  1 : begin
                        PrintXYreal(2,y,'Leitpollen');
                        PrintXYreal(15,y,'(>45%)');
                      end;
                  2 : begin
                        PrintXYreal(2,y,'Begleitpollen');
                        PrintXYreal(15,y,'(>15%)');
                      end;
                  3 : begin
                        PrintXYreal(2,y,'Einzelpollen');
                        PrintXYreal(15,y,'(');
                        SetSchrift(40,0,0,'Symbol');
                        Printword(#179);
                        SetSchrift(40,0,0,'Arial');
                        Printword(' 3%)');
                      end;
                 end;
                 if Wert=0
                   then
                     begin
                       st:='kein';
                       if Cnt[1]+Cnt[2]+Cnt[3]=0 then st:='n.a.';
                       PrintXYreal(31,y,st);
                     end
                   else PrintXYreal(31,y,Strr(Wert));
                 if PollenNr>0
                   then
                     begin
                       st:=GivePollenWert(PollenNr,10); // deutsch|botanisch|Gruppe
                       sh:=GetStringAbschnitt(st,1);
                       PrintXYreal(45,y,sh);
                       sh:=GetStringAbschnitt(st,0);    // deutsch
                       SetSchrift(34,0,0,'');
                       PrintXYreal(65,y,sh);
                       SetSchrift(40,0,0,'');
                     end;
               end;
         end;
         RahmenXY(1,ay,81,y,2,0,0);
         RahmenXY(30,ay,81,y,1,0,0);
         RahmenXY(44,ay,81,y,1,0,0);
       end;
     //ay:=ay+1;
   end;
   procedure Kommentarzeile(NurZaehlen:boolean; sh:ansistring);
   var j : integer;
       st : string;
   begin
     sh:=LStrip(sh);
     while Pos('  ',sh)>0 do Delete(sh,Pos('  ',sh),1);  // alle Doppelblanks weg
     //if Copy(sh,1,1)=' ' then Delete(sh,1,1);
     //if Copy(sh,Length(sh),1)=' ' then Delete(sh,Length(sh),1);
     st:='';
     while Length(sh)>0 do
       begin
         j:=Pos(' ',sh); if j=0 then j:=Length(sh)+1;
         if GetArialTextLen(36,0,0,0,st+' '+Copy(sh,1,j-1))>6.5
           then      // Zeile wird sonst zu lang
             begin
               if Length(st)>0
                 then
                   begin
                     ayr:=ayr+0.9;
                     if NurZaehlen=false
                       then Drucker.PrintXYreal(2,ayr,st);    // alten Teil drucken
                   end;
               st:=Copy(sh,1,j-1);       // ohne Blank übernehmen
             end
           else
             begin
               if Length(st)>0 then st:=st+' '; // ein Blank hinzufügen
               st:=st+Copy(sh,1,j-1);           // ohne Blank hinzufügen
             end;
         Delete(sh,1,j);
       end;
     if Length(st)>0
       then
         begin
           ayr:=ayr+0.9;
           if NurZaehlen=false
             then Drucker.PrintXYreal(2,ayr,st);    // den Rest auch noch drucken
         end;
   end;
   function UnterAkkreditiert(i:integer) : string;
   var j : integer;
       Methode : MethodeType;
   begin
     Result:='';
     exit; // Angaben entfallen
     if PSatz.Unterauftrag=1
       then
         if Sprache=1
           then Result:=Result+' (S)'
           else Result:=Result+' (U)';
     if PSatz.Akkreditiert=1
       then Result:=Result+' (a)';
     if (AnSatz.Teil[i].MethodeNr>0)
       then
         begin
           j:=AnSatz.Teil[i].MethodeNr;
           j:=MethodeNrVz.ReadInt(j);
           LoadMethode(j,Methode);
           if (Length(Strip(Methode.VerfahrenD))>0) or
              (Length(Strip(Methode.VerfahrenE))>0)
             then
               begin
                 j:=VerfahrenStl.IndexOf(Stri(AnSatz.Teil[i].MethodeNr));
                 if j=-1
                   then
                     begin
                       VerfahrenStl.Add(Stri(AnSatz.Teil[i].MethodeNr));
                       j:=VerfahrenStl.IndexOf(Stri(AnSatz.Teil[i].MethodeNr));
                     end;
                 Result:=Result+' ('+Chr(65+j)+')';   // Verfahren unten erläutern
               end;
         end;
   end;
   function GetVerfahren(Nr:integer; Sprache:integer) : string;
   var i,j : integer;
       hStl : TStringlist;
   begin
     Result:='';
     if Nr=0 then exit;
     hStl:=TStringlist.Create;
     if FileExists(NormDirvz+'METHODEN.TXT')
       then hStl.LoadFromFile(NormDirvz+'METHODEN.TXT');
     for i:=0 to hStl.Count-1 do
       if ValNr(hStl[i])=Nr
         then
           begin
             Result:=hStl[i];
             j:=Pos('=',Result);
             if j>0 then Delete(Result,1,j);
             j:=Pos('|',Result);
             if j>0
               then
                 if Sprache=1
                   then Delete(Result,1,j)
                   else Delete(Result,j,255);
             Result:=Strip(Result);
             if (Length(Result)>0) and (Rights(Result,1)<>'.')
               then Result:=Result+'.';  // Satzzeichen hinzufügen
             break;
           end;
     hStl.Free;
   end;
   procedure FarbeBeurteilung(Wert:real; var Stl:TStringlist);
   var i,j : integer;
       von,bis : real;
       st : string;
   begin
        if Wert>0
          then
            begin
              for i:=0 to PollenStl.Count-1 do
                begin
                  st:=GetStringAbschnitt(PollenStl[i],0);
                  j:=Pos('-',st);
                  if j>1
                      then
                        begin
                          von:=Valr(Copy(st,1,j-1));
                          bis:=Valr(Copy(st,j+1,8));
                          if (PSatz.Messwert[1].Wert>=von) and
                             (PSatz.Messwert[1].Wert<bis)
                            then         // passenden mm-Wert gefunden
                              begin
                                st:=GetStringAbschnitt(PollenStl[i],1);
                                Stl.Add(st);
                                break;
                              end;
                        end;
                end;
            end;
   end;
   function AnzahlBeurteilungZeilen(var Stl:TStringlist) : real;
   var i,k : integer;
       lsh : ansistring;
       procedure Kommentarzeile(sh:ansistring);
       var j : integer;
           st : string;
       begin
         sh:=LStrip(sh);
         while Pos('  ',sh)>0 do Delete(sh,Pos('  ',sh),1);  // alle Doppelblanks weg
         st:='';
         while Length(sh)>0 do
           begin
             j:=Pos(' ',sh); if j=0 then j:=Length(sh)+1;
             if GetArialTextLen(36,0,0,0,st+' '+Copy(sh,1,j-1))>6.5
              then      // Zeile wird sonst zu lang
               begin
                 if Length(st)>0
                   then Result:=Result+0.9;
                 st:=Copy(sh,1,j-1);       // ohne Blank übernehmen
               end
              else
               begin
                 if Length(st)>0 then st:=st+' '; // ein Blank hinzufügen
                 st:=st+Copy(sh,1,j-1);           // ohne Blank hinzufügen
               end;
             Delete(sh,1,j);
           end;
         if Length(st)>0
           then Result:=Result+0.9;
       end;
   begin
     Result:=1;
     if Length(ErgebnisSt)>0
              then
                begin
                  lsh:=ErgebnisSt;
                  while Length(lsh)>0 do
                    begin
                      i:=Pos('|',lsh);
                      if i=0 then i:=Length(lsh)+1;
                      Kommentarzeile(Copy(lsh,1,i-1));
                      Delete(lsh,1,i);
                    end;
                end;
     if Stl.Count>0
       then            // Bemerkungen andrucken
         begin
           lsh:='';
           for i:=0 to Stl.Count-1 do
                    begin
                      if Length(Stl[i])=0
                        then
                          begin
                            if Length(lsh)=0
                              then Result:=Result+0.8    // durch Leerzeile auch Abschnitt einbauen
                              else Kommentarzeile(lsh);
                            lsh:='';
                          end
                        else lsh:=lsh+' '+LStrip(Stl[i]);
                      k:=Pos('|',lsh);
                      if k>0
                        then
                          begin
                            Kommentarzeile(Copy(lsh,1,k-1));
                            Delete(lsh,1,k);
                          end;
                    end;
           if Length(lsh)>0
             then Result:=Result+0.9;
         end;
   end;
   function DruckErgebnis(NurZaehlen:boolean) : integer;
   var i,AnfangY : integer;
       BeurtAnz : real;
       Stl,hStl : TStringlist;
       ErgText : ErgTextType;
       st : string;
   begin
     AnfangY:=ay;
     with Drucker do
     begin
      Stl:=TStringlist.Create;
      GetStlFromBuffer(Ergebnis.TextDE,Sizeof(Ergebnis.TextDE),Stl);
      while Stl.Count<8 do Stl.Add('');
      if NurZaehlen=false
        then SetSchrift(34,0,0,'');
      if Sprache=1 then i:=4 else i:=0;
      lsh:=Stl[i];
      i:=1;
      case PSatz.GesamtErgebnis of
        1 : i:=1;
        2 : i:=2;
        3 : i:=3;
      end;
      if Sprache=1 then i:=i+4;
      ErgebnisSt:=Stl[i];
      Stl.Free;
      while Length(lsh)>0 do
        begin
          i:=Pos('|',lsh);
          if i=0 then i:=Length(lsh)+1;
          st:=Copy(lsh,1,i-1);
          while GetArialTextLen(36,0,0,0,st)<6.5 do st:=' '+st+' ';
          if NurZaehlen=false
            then PrintXYreal(2,ay-0.5,st);
          Delete(lsh,1,i);
          if Length(lsh)>0 then ay:=ay+1;
        end;
      if (NurZaehlen=false) and not(AnSatz.WerteDarstellung in [10..12])
        then RahmenXY(1,y,81,ay,2,0,0);
      ay:=ay+2;
      Stl:=TStringlist.Create;
      if Sprache=1
        then
          begin
            Stl.Add('This document is made for internal use only.');
          end
        else
          begin
            Stl.Add('Diese Aufstellung ist nur für den internen Gebrauch bestimmt.');
          end;
      st:='';
      for i:=0 to Stl.Count-1 do
        begin
          if GetArialTextLen(34,0,0,0,st+' '+Stl[i])>6.5
            then
              begin
                while GetArialTextLen(34,0,0,0,st)<6.5 do st:=' '+st+' ';
                if NurZaehlen=false
                  then PrintXYreal(2,ay-0.5,st);
                ay:=ay+1;
                st:=Stl[i];
              end
            else st:=st+' '+Stl[i];
        end;
      if Length(st)>0
        then
          begin
            while GetArialTextLen(34,0,0,0,st)<6.5 do st:=' '+st+' ';
            if NurZaehlen=false
              then PrintXYreal(2,ay-0.5,st);
          end;
      if (NurZaehlen=false) and not(AnSatz.WerteDarstellung in [10..12])
        then RahmenXY(1,y,81,ay,2,0,0);
      Stl.Free;

      y:=ay+1;
      if AnSatz.WerteDarstellung in [10..12]
        then y:=y-1;  // Platz sparen bei Pollen
      if y<30 then y:=y+3;  // etwas auflockern
      hStl:=TStringlist.Create;   // jetzt den neuen Ergebnistext drucken
      Stl:=TStringlist.Create;    // jetzt die Beurteilung drucken
      if PSatz.ErgebnisTextNr>0   // 30.11.2007: neue zusätzliche Ergebnistexte eindrucken
        then
          begin
            LoadErgText(PSatz.ErgebnisTextNr,ErgText);
            GetStlFromBuffer(ErgText.Textblock,Sizeof(ErgText.Textblock),hStl);
            if Sprache=1
              then  // vorne alles wegnehmen
                begin
                  while (hStl.Count>0) and (Length(hStl[0])>0) do hStl.Delete(0);
                  if (hStl.Count>0) and (Length(hStl[0])=0) then hStl.Delete(0);
                end
              else
                begin
                  i:=0;
                  while (i<hStl.Count) and (Length(hStl[i])>0) do i:=i+1;  // bis max. zur Leerzeile
                  while hStl.Count>i do hStl.Delete(i);
                end;
          end;
      GetStlFromBuffer(PSatz.Beurteilung,Sizeof(PSatz.Beurteilung),Stl);
      Stl.Text:=hStl.Text+Stl.Text;
      //for i:=hStl.Count-1 downto 0 do
      //  Stl.Insert(0,hStl[i]);   // fügt vorne den Ergebnistext ein, aber rückwärts!
      CheckInsertFile(Stl);
      hStl.Free;
      BeurtAnz:=AnzahlBeurteilungZeilen(Stl);
      if (AnSatz.WerteDarstellung=9) and (PollenStl.Count>1)
        then      // neu ab 18.04.05 lt. Wendt
          begin
            FarbeBeurteilung(PSatz.Messwert[1].Wert,Stl);   // fügt je nach Sprache einen Text hinzu
          end;
      if (Length(ErgebnisSt)>0) or (Stl.Count>0)
        then    // es folgt eine Beurteilung
          begin
            //RahmenXY(1,y,81,ay,4,0,0);
            if PrintNr+Stl.Count<55 then y:=y+1;
            if (AnSatz.WerteDarstellung in [10..12,14]) and (Nurzaehlen=false) and (y+BeurtAnz>57)
              then    // ab 10.11.2005 immer auf 2. Seite gehen, Beurteilung bei Pollen
                begin
                  if Nurzaehlen=false
                    then
                      begin
                        PrintNewpage;
                      end;
                  Unterseite:=Unterseite+1;

                  if Nurzaehlen=false
                    then Anfangsteil(1);
                  y:=18;
                end;
            ay:=y;
            ayr:=ay+0.5;
            if NurZaehlen=false
              then
                begin
                  SetSchrift(40,0,0,'');
                  SetStyle(1,0,0);
                  if Sprache=1
                    then PrintXYreal(2,ayr,'Interpretation:')
                    else PrintXYreal(2,ayr,'Beurteilung:');
                  SetStyle(-1,0,0);
                  SetSchrift(36,0,0,'');
                end;
            ayr:=ayr+0.2;
            if Length(ErgebnisSt)>0
              then
                begin
                  lsh:=ErgebnisSt;
                  while Length(lsh)>0 do
                    begin
                      i:=Pos('|',lsh);
                      if i=0 then i:=Length(lsh)+1;
                      Kommentarzeile(NurZaehlen,Copy(lsh,1,i-1));
                      Delete(lsh,1,i);
                    end;
                end;
            if Stl.Count>0
              then            // Bemerkungen andrucken
                begin
                  lsh:='';
                  for i:=0 to Stl.Count-1 do
                    begin
                      if Length(Stl[i])=0
                        then
                          begin
                            if Length(lsh)=0
                              then ayr:=ayr+0.8    // durch Leerzeile auch Abschnitt einbauen
                              else Kommentarzeile(NurZaehlen,lsh);
                            lsh:='';
                          end
                        else lsh:=lsh+' '+LStrip(Stl[i]);
                      k:=Pos('|',lsh);
                      if k>0
                        then
                          begin
                            Kommentarzeile(NurZaehlen,Copy(lsh,1,k-1));
                            Delete(lsh,1,k);
                          end;
                    end;
                  if Length(lsh)>0
                    then Kommentarzeile(NurZaehlen,lsh);
                  ay:=ValNr(Strr(ayr-0.3))+1;  // letzte geschriebene Zeile unterstreichen
                  //if NurZaehlen=false
                  //  then RahmenXY(1,ay+1,81,ay,4,0,0); // weglassen ab 14.02.05 Blankenship
                end;
          end;
      Stl.Free;
      if NurZaehlen=false
        then //UnterschriftTeil
        else ay:=ay+3;
     end;
     Result:=ay-AnfangY;
   end; 16.11.10}
begin
 { GetKunde(GetKuNrFuerAuftrag(PSatz.ULfd,Data),OrgKuSatz);
  if KuNr=0
    then KuNr:=OrgKuSatz.Nummer; // falls 0, dann Original
  GetKunde(KuNr,KuSatz);         // kann alternativ-Kunde sein

  Sprache:=KuSatz.Sprache;  // vorläufig... könnte extern bestimmt werden
  b:=false;
  for i:=1 to fFilesize(fStruktur)-1 do
    begin
      fSeek(fStruktur,i);
      fRead(fStruktur,Struktur);
      for j:=1 to 5 do
        if Struktur.Kennung=AnSatz.StrukturKey[j] then begin b:=true; break; end;
    end;
  if b=false then Clear(Struktur,Sizeof(Struktur));  // keine Struktur gefunden
  i:=AnSatz.ErgebnisDarstellung;
  LoadErgebnis(i,Ergebnis);
  st:='';
  {mx:=AnSatz.AnzahlWerte;
  if AnSatz.NurEingetrageneWerte=1
    then
      begin
        mx:=0;
        for i:=1 to AnSatz.AnzahlWerte do
          if (PSatz.Messwert[i].Eingetragen<>2)
            then
              if (PSatz.Messwert[i].FixListItem>0) or
                 (PSatz.Messwert[i].VarListItem>0) or
                 (PSatz.Messwert[i].WerListItem>0) or
                 (PSatz.Messwert[i].Wert<>0)
                then mx:=mx+1;
      end;   }

  //if mx+UnterZ>25
  //  then MaxUnterseite:=2;
  //if mx+UnterZ>65
  //  then MaxUnterseite:=3;
  //if j>25 then MaxUnterseite:=2;   // kann bei 3. Seite noch schief laufen

  //17.11.10
  {Anfangsteil(0);                  // zählt die Seite nicht mehr hoch!
  with Drucker do
    begin
      ay:=y+1;
      case AnSatz.WerteDarstellung of
       1 : begin          // Honig, wird z.Zt. nicht benutzt
             Kopfzeile1;
             yoffset:=0;
             ay:=y;
             for i:=1 to AnSatz.AnzahlWerte do
              if (PSatz.Messwert[i].Wert<>0) and (PSatz.Messwert[i].Eingetragen<>2)
              then
               begin
                 ay:=ay+1;
                 my:=56;
                 if ((ay>=my) and (i<mx-2)) or
                    ((y+mx+UnterZ>=my) and (i=mx-2) and (yoffset=0)) or
                    ((ay+UnterZ>=my) and (i>mx-2))
                   then
                     begin
                       case Sprache of
                         1 : PrintXY(2,67,'to be continued...');
                        else PrintXY(2,67,'Fortsetzung auf der nächsten Seite');
                       end;
                       Unterseite:=Unterseite+1;
                       //if Unterseite>MaxUnterseite then MaxUnterseite:=Unterseite;
                       if Sprache=1 then st:='PAGE ' else st:='Seite ';
                       SetSchrift(48,0,0,'Arial');
                       PrintXYR(80,9,st+Stri(Unterseite-1)+'/'+Stri(MaxSeitenzahl)); // zum Schluß drucken
                       PrintNewpage;
                       Anfangsteil(i-1);
                       while (UnterZ+mx-i+PrintNr<55) and (PrintNr<27) do PrintNr:=PrintNr+1;
                       y:=PrintNr;
                       Kopfzeile1;
                       yoffset:=i-1;
                       ay:=y+i-yoffset;
                     end;
                 RahmenXY(1,y+1,81,ay,4,0,0);
                 RahmenXY(44,y+1,63,ay,0,0,0);
                 if Sprache=1
                   then PrintXY( 2,ay,Strip(AnSatz.Teil[i].BezeichnungE))
                   else PrintXY( 2,ay,Strip(AnSatz.Teil[i].BezeichnungD));
                 PrintXY(52,ay,Strr(PSatz.Messwert[i].Wert));
                 PrintXY(65,ay,Strip(AnSatz.Teil[i].Einheit));
               end;
             ay:=ay+1;  // weitermachen in nächster Zeile
           end;
       2 : begin
             Kopfzeile2;
             Len:=1;
             for i:=1 to AnSatz.AnzahlWerte do
               begin
                 j:=Length(Strip(Rdmk(12,AnSatz.Teil[i].dp,AnSatz.Teil[i].MaxWertGruen)));
                 if j>Len then Len:=j;
                 j:=Length(Strip(Rdmk(12,AnSatz.Teil[i].dp,AnSatz.Teil[i].MinWertGelb)));
                 if j>Len then Len:=j;
                 j:=Length(Strip(Rdmk(12,AnSatz.Teil[i].dp,AnSatz.Teil[i].MaxWertGelb)));
                 if j>Len then Len:=j;
               end;
             yoffset:=0;
             ay:=y;
             for i:=1 to AnSatz.AnzahlWerte do
              if (PSatz.Messwert[i].Wert<>0) and (PSatz.Messwert[i].Eingetragen<>2)
              then
               begin
                 ay:=ay+1;
                 my:=56;
                 if ((ay>=my) and (i<mx-2)) or
                    ((y+mx+UnterZ>=my) and (i=mx-2) and (yoffset=0)) or
                    ((ay+UnterZ>=my) and (i>mx-2))
                   then
                     begin
                       case Sprache of
                         1 : PrintXY(2,67,'to be continued...');
                        else PrintXY(2,67,'Fortsetzung auf der nächsten Seite');
                       end;
                       Unterseite:=Unterseite+1;
                       //if Unterseite>MaxUnterseite then MaxUnterseite:=Unterseite;
                       if Sprache=1 then st:='PAGE ' else st:='Seite ';
                       SetSchrift(48,0,0,'Arial');
                       PrintXYR(80,9,st+Stri(Unterseite-1)+'/'+Stri(MaxSeitenzahl)); // zum Schluß drucken
                       PrintNewpage;
                       Anfangsteil(i-1);
                       while (UnterZ+mx-i+PrintNr<55) and (PrintNr<27) do PrintNr:=PrintNr+1;
                       y:=PrintNr;
                       Kopfzeile2;
                       yoffset:=i-1;
                       //ay:=y+i+1-yoffset;
                       ay:=15;
                     end;
                 RahmenXY( 1,y,81,ay,2,0,0);
                 RahmenXY(23,y,31,ay,0,0,0);
                 RahmenXY(43,y,51,ay,0,0,0);
                 RahmenXY(64,y,81,ay,0,0,0);
                 SetSchrift(40,0,0,'');
                 if Sprache=1
                   then PrintXY( 2,ay,Strip(AnSatz.Teil[i].BezeichnungE))
                   else PrintXY( 2,ay,Strip(AnSatz.Teil[i].BezeichnungD));
                 SetStyle(1,0,0);
                 SetSchrift(38,0,0,'');
                 if PSatz.Messwert[i].Eingetragen=2
                   then PrintXY(24,ay,'n.a.')
                   else
                     if AnSatz.Teil[i].dp>0
                       then PrintXYR(30,ay,Rdmk(10,AnSatz.Teil[i].dp,PSatz.Messwert[i].Wert))
                       else PrintXY(24,ay,Strr(PSatz.Messwert[i].Wert));
                 PrintXY(33,ay,Strip(AnSatz.Teil[i].Einheit));
                 SetStyle(-1,0,0);
                 SetSchrift(36,0,0,'');
                 if AnSatz.Teil[i].dp>0
                   then
                     begin
                       st:='';
                       if AnSatz.Teil[i].MinWertGruen<>AnSatz.Teil[i].MaxWertGruen
                         then st:=' - '+Strip(Rdmk(Len,AnSatz.Teil[i].dp,AnSatz.Teil[i].MaxWertGruen));
                       PrintXYR(50,ay,Rdmk(Len,AnSatz.Teil[i].dp,AnSatz.Teil[i].MinWertGruen)+st);
                       PrintXY(53,ay,Rdmk(Len,AnSatz.Teil[i].dp,AnSatz.Teil[i].MinWertGelb)+' - '+
                                     Rdmk(Len,AnSatz.Teil[i].dp,AnSatz.Teil[i].MaxWertGelb));
                     end
                   else
                     begin
                       st:='';
                       if AnSatz.Teil[i].MinWertGruen<>AnSatz.Teil[i].MaxWertGruen
                         then st:=' - '+Strr(AnSatz.Teil[i].MaxWertGruen);
                       PrintXY(44,ay,Strr(AnSatz.Teil[i].MinWertGruen)+st);
                       PrintXY(53,ay,Strr(AnSatz.Teil[i].MinWertGelb)+' - '+Strr(AnSatz.Teil[i].MaxWertGelb));
                     end;
               end;
             ay:=ay+1;  // weitermachen in nächster Zeile
           end;
       3,
       4,
       6,
       7,
       8,
       9,
       13 : begin
             Kopfzeile3;
             yoffset:=0;
             ay:=y+1;

             for i:=1 to AnSatz.AnzahlWerte do
              if (PSatz.Messwert[i].Eingetragen<>2) //or
                 //(AnSatz.WerteDarstellung in [3,7])    // bei 4, 6, 8 nur eingetragene Werte
                 and (PSatz.Messwert[i].Wert<>0)
              then
              if (not(AnSatz.WerteDarstellung in [6,8,13])) or (PSatz.Messwert[i].PollenNr>0)
              then   // Pollenanalyse mit Pollen oder sonst
               begin
                 ay:=ay+1;
                 my:=56;
                 if ((ay>=my) and (i<mx-2)) or
                    ((y+mx+UnterZ>=my) and (i=mx-2) and (yoffset=0)) or
                    ((ay+UnterZ>=my) and (i>mx-2))
                   then
                     begin
                       RahmenXY(1,y,81,ay-1,2,0,0);
                       case Sprache of
                         1 : PrintXY(2,62,'to be continued...');
                        else PrintXY(2,62,'Fortsetzung auf der nächsten Seite');
                       end;
                       Unterseite:=Unterseite+1;
                       //if Unterseite>MaxUnterseite then MaxUnterseite:=Unterseite;
                       if Sprache=1 then st:='PAGE ' else st:='Seite ';
                       SetSchrift(48,0,0,'Arial');
                       PrintXYR(80,9,st+Stri(Unterseite-1));//+'/'+Stri(MaxSeitenzahl)); // zum Schluß drucken
                       PrintNewpage;
                       Anfangsteil(i-1);
                       while (UnterZ+mx-i+PrintNr<55) and (PrintNr<27) do PrintNr:=PrintNr+1;
                       y:=PrintNr;
                       Kopfzeile3;
                       yoffset:=i-1;
                       ay:=y+i+1-yoffset;
                     end;
                 RahmenXY(1,y,81,ay,2,0,0);
                 RahmenXY(36,y,46,ay,0,0,0);
                 RahmenXY(59,y,81,ay,0,0,0);
                 if Sprache=1
                   then st:=Strip(AnSatz.Teil[i].BezeichnungE)
                   else st:=Strip(AnSatz.Teil[i].BezeichnungD);
                 if AnSatz.WerteDarstellung in [6,8,13]
                   then   // Pollenanalyse, Text ersetzen
                     begin
                       st:='';
                       for j:=0 to PollenStl.Count-1 do
                         if ValNr(PollenStl[j])=PSatz.Messwert[i].PollenNr
                           then
                             begin
                               st:=PollenStl[j];
                               k:=Pos('=',st);
                               if k>0 then Delete(st,1,k);
                               break;  // in st steht die Pollenart drin
                             end
                           else st:='';
                       j:=Pos('|',st);
                       if j>0
                         then
                           if Sprache=1
                             then Delete(st,1,j)     // E
                             else Delete(st,j,255);  // D
                       j:=Pos('|',st);
                       if j>0
                         then Delete(st,j,255);  // Rest abschneiden, z.B. Preis bei 13=Metalle
                     end;
                 if AnSatz.WerteDarstellung=8
                   then
                     begin
                       if PSatz.Messwert[i].PollenNr<=9
                         then SetStyle(1,0,0)
                         else st:='  '+st;
                       PrintXY( 2,ay,st);   // Text je nach Sprache oder Pollenart
                       if PSatz.Messwert[i].PollenNr<=9
                         then SetStyle(-1,0,0);
                     end
                   else
                     PrintXY( 2,ay,st);   // Text je nach Sprache oder Pollenart
                 if (AnSatz.WerteDarstellung=8) and
                    (PSatz.Messwert[i].PollenNr<=9) and
                    (PSatz.Messwert[i].Wert>0)
                   then  // bei Hauptgruppe nichts angeben, falls Wert gefunden
                   else
                 begin
                 st:='';
                 if PSatz.Messwert[i].Eingetragen=2
                   then st:='n.a.'
                   else
                     begin
                           if Sprache=1
                             then st:=Rdmke(10,AnSatz.Teil[i].dp,PSatz.Messwert[i].Wert) // 29.05.07
                             else st:=Rdmk(10,AnSatz.Teil[i].dp,PSatz.Messwert[i].Wert);
                     end;
                 PrintXYR(44,ay,st);
                 PrintXY(49,ay,Strip(AnSatz.Teil[i].Einheit));
                 end;  // kein Ergebnis bei Pestizid-Befund bei Hauptgruppe 1-9
               end;
             RahmenXY(1,y,81,ay,2,0,0);
             ay:=ay+1;  // weitermachen in nächster Zeile
           end;
       5,
       11 : begin          // Sensorik, Texte nutzen
           end;
       10: begin          // Polle1+2+3 festes Format
           end;
       14: begin          // Gelee Royale ab 12.09.2006
             Clear(Cnt,Sizeof(Cnt));
             Kopfzeile14;
             ay:=y+2;  // etwas tiefer
             zz:=0;
             z:=1;  // feste Einträge ab hier

             if Sprache=1                              // Farbe
               then st:=AnSatz.Teil[z].BezeichnungE
               else st:=AnSatz.Teil[z].BezeichnungD;
             st:=Strip(st);
             if Rights(st,1)<>':' then st:=st+':';
             PrintXY(2,ay,st);
             st:='';
             for i:=1 to 6 do
               begin
                 j:=Vali(Strr(PSatz.Messwert[z].Wert));
                 if (j>0) or (i=1)
                   then
                     begin
                       if Length(st)>0 then st:=st+', ';
                       sh:=GiveGrFarbenWert(j,Sprache);
                       if GetArialTextLen(40,0,0,0,st+sh)>2.75
                         then
                           begin
                             PrintXY(30,ay,st);
                             st:='';
                             ay:=ay+1;
                           end;
                       st:=st+sh;
                     end;
                 z:=z+1;
               end;
             PrintXY(30,ay,st);
             RahmenXY(1,y,81,ay,2,0,0);
             ay:=ay+1;

             if Sprache=1                              // Geruch
               then st:=AnSatz.Teil[z].BezeichnungE
               else st:=AnSatz.Teil[z].BezeichnungD;
             st:=Strip(st);
             if Rights(st,1)<>':' then st:=st+':';
             PrintXY(2,ay,st);
             st:='';
             for i:=1 to 6 do
               begin
                 j:=Vali(Strr(PSatz.Messwert[z].Wert));
                 if (j>0) or (i=1)
                   then
                     begin
                       if Length(st)>0 then st:=st+', ';
                       sh:=GiveGrGeruchWert(j,Sprache);
                       if GetArialTextLen(40,0,0,0,st+sh)>2.75
                         then
                           begin
                             PrintXY(30,ay,st);
                             st:='';
                             ay:=ay+1;
                           end;
                       st:=st+sh;
                     end;
                 z:=z+1;
               end;
             PrintXY(30,ay,st);
             RahmenXY(1,y,81,ay,2,0,0);
             ay:=ay+1;

             if Sprache=1                              // Geschmack
               then st:=AnSatz.Teil[z].BezeichnungE
               else st:=AnSatz.Teil[z].BezeichnungD;
             st:=Strip(st);
             if Rights(st,1)<>':' then st:=st+':';
             PrintXY(2,ay,st);
             st:='';
             for i:=1 to 6 do
               begin
                 j:=Vali(Strr(PSatz.Messwert[z].Wert));
                 if (j>0) or (i=1)
                   then
                     begin
                       if Length(st)>0 then st:=st+', ';
                       sh:=GiveGrGeschmackWert(j,Sprache);
                       if GetArialTextLen(40,0,0,0,st+sh)>2.75
                         then
                           begin
                             PrintXY(30,ay,st);
                             st:='';
                             ay:=ay+1;
                           end;
                       st:=st+sh;
                     end;
                 z:=z+1;
               end;
             PrintXY(30,ay,st);
             RahmenXY(1,y,81,ay,2,0,0);
             ay:=ay+1;
             for i:=19 to AnSatz.AnzahlWerte do   // jetzt variabel alle Werte als Zahlen
              if (PSatz.Messwert[i].Eingetragen<>2) and
                 (PSatz.Messwert[i].Wert<>0)
              then
               begin
                 my:=56;
                 if ((ay>=my+4) and (i<mx-2)) or
                    ((ay+UnterZ>=my) and (i>mx))
                   then
                     begin
                       RahmenXY(1,y,81,ay-1,2,0,0);
                       RahmenXY(29,y,81,ay-1,1,0,0);
                       RahmenXY(64,y,81,ay-1,1,0,0);
                       case Sprache of
                         1 : PrintXY(2,62,'to be continued...');
                        else PrintXY(2,62,'Fortsetzung auf der nächsten Seite');
                       end;
                       Unterseite:=Unterseite+1;
                       PrintNewpage;
                       Anfangsteil(i-1);
                       while (UnterZ+mx-i+PrintNr<55) and (PrintNr<27) do PrintNr:=PrintNr+1;
                       y:=PrintNr;
                       Kopfzeile14;
                       ay:=y+2;
                     end;
                 RahmenXY(1,y,81,ay,2,0,0);
                 if Sprache=1
                   then st:=Strip(AnSatz.Teil[i].BezeichnungE)
                   else st:=Strip(AnSatz.Teil[i].BezeichnungD);
                 PrintXY( 2,ay,st);   // Text je nach Sprache
                 st:='';
                 if PSatz.Messwert[i].Eingetragen=2
                   then st:='n.a.'
                   else
                     begin
                           if Sprache=1
                             then st:=Rdmke(10,AnSatz.Teil[i].dp,PSatz.Messwert[i].Wert) //29.05.07
                             else st:=Rdmk(10,AnSatz.Teil[i].dp,PSatz.Messwert[i].Wert);
                     end;
                 PrintXYR(44,ay,st);
                 PrintXY(46,ay,Strip(AnSatz.Teil[i].Einheit));
                 ay:=ay+1;
               end;
             RahmenXY(1,y,81,ay-1,2,0,0);
             RahmenXY(29,y,81,ay-1,1,0,0);
             RahmenXY(64,y,81,ay-1,1,0,0);
           end;
       15: begin          // teilw. Polle, verkürzte Version
           end;
       16,17:begin
           end;
      end;
      SetSchrift(40,0,0,'');

      //DruckErgebnis(false);     // benutzt Pollenstl noch für die Beurteilung der Farbe
      PrintNewpage;
    end;  }
end;

function ArchivExists(mj:TMonatJahr) : boolean;
var Jahr,Monat: integer;
    ds : string;
begin
  Result:=false;
  if mj=0 then exit;
  Jahr:=GetJahr(mj);
  if Jahr<2010 then exit; // keine alten Sachen
  if Jahr>2036 then exit; // scancode 8 geht nicht mehr
  Monat:=GetMonat(mj);
  ds:=Rights('0'+Stri(Jahr),2)+Rights('0'+Stri(Monat),2);
  if FileExists(NormDirVz+'SAMPLES\PROB'+ds+'.DES')    //##
    then Result:=true;
end;

procedure OpenArchiv(mj:TMonatJahr);               {##}
var Jahr,Monat: integer;
    ds : string;
    b : boolean;
    ProbenSatz : ProbenType;
    PruefSatz : PruefType;
    mZeitPunkt : TDateTime;
    procedure CheckExist(fn:shortstring);
        begin
          if FileExist(fn)=false then b:=true;    // reorganisieren notwendig
        end;
begin
  if mj=ArMj then exit; // ist bereits offen
  if ArMj>0 then CloseArchiv;
  ArMj:=mj;
  if mj=0 then exit;
  Jahr:=GetJahr(mj);
  if Jahr<2010 then exit; // keine alten Sachen
  if Jahr>2036 then exit; // scancode 8 geht nicht mehr
  Monat:=GetMonat(mj);
  ds:=Rights('0'+Stri(Jahr),2)+Rights('0'+Stri(Monat),2);
  ArProbenVz:=TMVerz.Create;
  ArProbPiVz:=TMVerz.Create;
  ArProbPbVz:=TMVerz.Create;
  ArPruefVz:=TMVerz.Create;

  b:=false;
  CheckExist(NormDirVz+'SAMPLES\PROB'+ds+'.VES');
  CheckExist(NormDirVz+'SAMPLES\PRPI'+ds+'.VES');
  CheckExist(NormDirVz+'SAMPLES\PRPB'+ds+'.VES');
  ArProbenVz.Assign(NormDirVz+'SAMPLES\PROB'+ds+'.VES',18,1);
  ArProbPiVz.Assign(NormDirVz+'SAMPLES\PRPI'+ds+'.VES',10,1);
  ArProbPbVz.Assign(NormDirVz+'SAMPLES\PRPB'+ds+'.VES',10,1);
  fAssign(fArProben,NormDirVz+'SAMPLES\PROB'+ds+'.DES',SizeOf(ProbenSatz));
  if fFileSize(fArProben)=0
    then
      begin
        Clear(ProbenSatz,SizeOf(ProbenSatz));
        fSeek(fArProben,0);
        fWrite(fArProben,ProbenSatz);
        b:=true;
      end;
  CheckExist(NormDirVz+'SAMPLES\PRUF'+ds+'.VES');
  ArPruefVz.Assign(NormDirVz+'SAMPLES\PRUF'+ds+'.VES',12,1);  // PiDat6+PiLfd4+Ulfd2
  fAssign(fArPruef,NormDirVz+'SAMPLES\PRUF'+ds+'.DES',SizeOf(PruefSatz));
  if fFileSize(fArPruef)=0
    then
      begin
        Clear(PruefSatz,SizeOf(PruefSatz));
        fSeek(fArPruef,0);
        fWrite(fArPruef,PruefSatz);
        b:=true;
      end;

  mZeitPunkt := now;
  if b
    then ArchivReorganisieren(mZeitPunkt);    // jetzt reorganisieren
  if (b=false) and (Zugriff.Nummer=996) { 996=TEST Benutzer... }
    then ArchivReorganisieren(mZeitPunkt);    // jetzt reorganisieren
end;                                               {##}

function AddArchiv(var PiSatz:ProbenType; PrArr:PruefArraySatznrType):Boolean;
var k,sni,snb,KuNr : integer;
    PbSatz : PruefType;
begin
  result := false;
  KuNr:=PiSatz.KundenNummer0;
  InsertIntegerSatz(fArProben,KuNr,sni);
  WriteDatenSatz(fArProben,sni,PiSatz);
  //trace('Add-Archiv: PI'+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd)+' sni='+Stri(sni)+' '+Strip(PiSatz.Charge1)); //##
  ArProbPiVz.InsertStr(GetPiKey(PiSatz.PiDat,PiSatz.PiLfd),sni);
  ArProbenVz.InsertStr(GetProbenKey(PiSatz.KundenNummer0,PiSatz.PiDat,PiSatz.PiLfd),sni);

  if PiSatz.KundenNummer1>0
  then ArProbenVz.InsertStr(GetProbenKey(PiSatz.KundenNummer1,PiSatz.PiDat,PiSatz.PiLfd),sni);

  if PiSatz.KundenNummer2>0
  then ArProbenVz.InsertStr(GetProbenKey(PiSatz.KundenNummer2,PiSatz.PiDat,PiSatz.PiLfd),sni);

  ArProbPbVz.Lock;
  ArPruefVz.Lock;
  for k:=1 to MaxPruefAuftrag do
    with PiSatz.PruefAuftrag[k] do
      if Art>0
        then
          begin
            if PrArr[k]=0
              then PrArr[k]:=PruefVz.ReadStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,k));
            if (PBDat>0) and (PBLfd>0)
              then ArProbPbVz.InsertStrTemp(GetPiKey(PBDat,PBLfd),sni);
            ReadDatenSatz(fPruef,PrArr[k],PbSatz);
            InsertIntegerSatz(fArPruef,KuNr,snb);  // belegt neuen Speicher im Archiv
            WriteDatenSatz(fArPruef,snb,PbSatz);
            if (PbSatz.PiDat>0) and (PbSatz.PiLfd>0) and (PbSatz.ULfd>0)
              then ArPruefVz.InsertStrTemp(GetPruefKey(PbSatz.PiDat,PbSatz.PiLfd,PbSatz.ULfd),snb)
              else ZurInfo(gx('956:Fehler: Probe enthält defekten Prüfauftrag ')+Stri(k));
            //trace('Add-Archiv: PB'+GetPiKey(PBDat,PBLfd)+'  snb='+Stri(snb)); //##
            result := true;
          end;
  ArProbPbVz.Save;
  ArProbPbVz.Unlock;
  ArPruefVz.Save;
  ArPruefVz.Unlock;
end;

procedure DelArchiv(snr:integer; var PiSatz:ProbenType; PrArr:PruefArraySatznrType);
var
  j,sn : integer;
begin
    try
      ArProbPiVz.DeleteStr(GetPiKey(PiSatz.PiDat,PiSatz.PiLfd),snr);
      ArProbenVz.DeleteStr(GetProbenKey(PiSatz.KundenNummer0,PiSatz.PiDat,PiSatz.PiLfd),snr);

      if PiSatz.KundenNummer1>0
      then ArProbenVz.DeleteStr(GetProbenKey(PiSatz.KundenNummer1,PiSatz.PiDat,PiSatz.PiLfd),snr);

      if PiSatz.KundenNummer2>0
      then ArProbenVz.DeleteStr(GetProbenKey(PiSatz.KundenNummer2,PiSatz.PiDat,PiSatz.PiLfd),snr);

      for j:=1 to MaxPruefAuftrag do
        if PiSatz.PruefAuftrag[j].Art>0
          then
            begin
              sn:=PrArr[j];
              ArPruefVz.DeleteStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,j),sn);
              if PiSatz.PruefAuftrag[j].PBDat>0
              then ArProbPbVz.DeleteStr(GetPiKey(PiSatz.PruefAuftrag[j].PBDat,PiSatz.PruefAuftrag[j].PBLfd),snr);

              DeleteDatenSatz(fArPruef,sn);
            end;
      DeleteDatenSatz(fArProben,snr);
    except
      on E:Exception
      do trace('DelArchiv bei ' + GetPiKey(PiSatz.PiDat,PiSatz.PiLfd) + ' fehlgeschlagen!'+#13#10+E.Message);
    end;
end;

procedure AddOffen(var PiSatz:ProbenType; PrArr:PruefArraySatznrType);
var k,sni,snb,KuNr : integer;
    PbSatz : PruefType;
begin
  KuNr:=PiSatz.KundenNummer0;
  InsertIntegerSatz(fProben,KuNr,sni);
  WriteDatenSatz(fProben,sni,PiSatz);
  //trace('Add-Archiv: PI'+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd)+' sni='+Stri(sni)+' '+Strip(PiSatz.Charge1)); //##
  ProbPiVz.InsertStr(GetPiKey(PiSatz.PiDat,PiSatz.PiLfd),sni);
  ProbenVz.InsertStr(GetProbenKey(PiSatz.KundenNummer0,PiSatz.PiDat,PiSatz.PiLfd),sni);
  if PiSatz.KundenNummer1>0
    then ProbenVz.InsertStr(GetProbenKey(PiSatz.KundenNummer1,PiSatz.PiDat,PiSatz.PiLfd),sni);
  if PiSatz.KundenNummer2>0
    then ProbenVz.InsertStr(GetProbenKey(PiSatz.KundenNummer2,PiSatz.PiDat,PiSatz.PiLfd),sni);
  ProbPbVz.Lock;
  PruefVz.Lock;
  for k:=1 to MaxPruefAuftrag do
    with PiSatz.PruefAuftrag[k] do
      if Art>0
        then
          begin
            if (PrArr[k]=0) and Assigned(ArPruefVz)
              then PrArr[k]:=ArPruefVz.ReadStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,k));
            if PBDat>0
              then ProbPbVz.InsertStrTemp(GetPiKey(PBDat,PBLfd),sni);
            ReadDatenSatz(fArPruef,PrArr[k],PbSatz);
            InsertIntegerSatz(fPruef,KuNr,snb);  // belegt neuen Speicher im Archiv
            WriteDatenSatz(fPruef,snb,PbSatz);
            if (PbSatz.PiDat>0) and (PbSatz.PiLfd>0) and (PbSatz.ULfd>0)
              then PruefVz.InsertStrTemp(GetPruefKey(PbSatz.PiDat,PbSatz.PiLfd,PbSatz.ULfd),snb)
              else ZurInfo(gx('956:Fehler: Probe enthält defekten Prüfauftrag ')+Stri(k));
            //trace('Add-Archiv: PB'+GetPiKey(PBDat,PBLfd)+'  snb='+Stri(snb)); //##
          end;
  ProbPbVz.Save;
  ProbPbVz.Unlock;
  PruefVz.Save;
  PruefVz.Unlock;
end;

procedure DelOffen(snr:integer; var PiSatz:ProbenType; PrArr:PruefArraySatznrType);
var j,sn : integer;
begin
  try
    ProbPiVz.DeleteStr(GetPiKey(PiSatz.PiDat,PiSatz.PiLfd),snr);
    ProbenVz.DeleteStr(GetProbenKey(PiSatz.KundenNummer0,PiSatz.PiDat,PiSatz.PiLfd),snr);
    if PiSatz.KundenNummer1>0
      then ProbenVz.DeleteStr(GetProbenKey(PiSatz.KundenNummer1,PiSatz.PiDat,PiSatz.PiLfd),snr);
    if PiSatz.KundenNummer2>0
      then ProbenVz.DeleteStr(GetProbenKey(PiSatz.KundenNummer2,PiSatz.PiDat,PiSatz.PiLfd),snr);
    for j:=1 to MaxPruefAuftrag do
      if (PiSatz.PruefAuftrag[j].Art>0) and (PrArr[j]>0)
        then
          begin
            sn:=PrArr[j];
            PruefVz.DeleteStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,j),sn);
            if (PiSatz.PruefAuftrag[j].PBDat>0) and (PiSatz.PruefAuftrag[j].PBLfd>0)
              then ProbPbVz.DeleteStr(GetPiKey(PiSatz.PruefAuftrag[j].PBDat,PiSatz.PruefAuftrag[j].PBLfd),snr);
            DeleteDatenSatz(fPruef,sn);
          end;
    DeleteDatenSatz(fProben,snr);
  except
     trace('DelOffen bei ' + GetPiKey(PiSatz.PiDat,PiSatz.PiLfd) + ' fehlgeschlagen !');
  end;
end;

procedure CloseArchiv;
begin
  if ArMj=0 then exit;
  ArMj:=0;
  ArProbenVz.UnAssign; FreeAndNil(ArProbenVz);
  ArProbPiVz.UnAssign; FreeAndNil(ArProbPiVz);
  ArProbPbVz.UnAssign; FreeAndNil(ArProbPbVz);
  fUnAssign(fArProben);
  ArPruefVz.UnAssign;  FreeAndNil(ArPruefVz);
  fUnAssign(fArPruef);
end;

function ArchivReorganisieren(aZeitpunkt: TDateTime):Boolean;
var i,j,k,z,h,sn,control : integer;
    MitCheck,FehlerBehoben : boolean;
    ProbenSatz : ProbenType;
    PSatz : PruefType;
    Info : TInfoTextanzeige;
    anz : array [1..10] of integer;
begin
  //Mitcheck:=false; // als Parameter
  result := true;
  Mitcheck:=true;
  FehlerBehoben:=false;
  Clear(anz,Sizeof(anz));
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax((fFilesize(fArProben) div $80)+(fFilesize(fArPruef) div $80),
              sx1(gx('957:Archiv %1 wird reorganisiert'),GiveMonatStr(ArMj)));
  if Netlock(fArProben,-1,0)
  then
  begin
  ArProbenVz.Init;
  ArProbPiVz.Init;
  ArProbPbVz.Init;
  ArProbenVz.Lock;
  ArProbPiVz.Lock;
  ArProbPbVz.Lock;
  AnalyseVz.SetQuickFlag(true);
  j:=fFileSize(fArProben);
  z:=0;
  h:=0; // für Verkettung der Leerstellen
  for i:=1 to j-1 do
    begin
      if (i and $7f)=$7f then Info.Up;
      fSeek(fArProben,i);
      fRead(fArProben,ProbenSatz);
      if (ProbenSatz.KundenNummer0>0) and (ProbenSatz.KundenNummer0<=99999999)
         and
         (ProbenSatz.PiDat<>0)                     // am 30.04.04 hinzugefügt
        then
          begin
            if MitCheck=false
              then z:=i
              else
                begin
                  z:=z+1;
                  if z<i
                    then
                      begin
                        fSeek(fArProben,z);
                        fWrite(fArProben,ProbenSatz);
                      end;
                end;
            ArProbPiVz.InsertStrTemp(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
            ArProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
            if ProbenSatz.KundenNummer1>0
              then ArProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer1,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
            if ProbenSatz.KundenNummer2>0
              then ArProbenVz.InsertStrTemp(GetProbenKey(ProbenSatz.KundenNummer2,ProbenSatz.PiDat,ProbenSatz.PiLfd),z);
            for k:=1 to MaxPruefAuftrag do
              with ProbenSatz.PruefAuftrag[k] do
                if Art>0
                  then
                    begin
                      if MitCheck and (AnalyseVz.ReadInt(Art)=0)
                        then
                          begin
                            Art:=0; PBDat:=0;
                            //Art:=ValNr(InputBox('Art ist fehlerhaft','Analyseart bei PI'+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+'-'+stri(k),stri(art)));
                            fSeek(fArProben,z);
                            fWrite(fArProben,ProbenSatz);
                          end;
                      if PBDat>0
                        then ArProbPbVz.InsertStrTemp(GetPiKey(PBDat,PBLfd),z);
                    end;
          end
        else  // ohne Zusammenstreichen, aber Leerstellen aufräumen
          begin
            Clear(Probensatz,Sizeof(Probensatz));
            Move(h,ProbenSatz.KundenNummer0,Sizeof(h));
            fSeek(fArProben,i);
            fWrite(fArProben,ProbenSatz);
            h:=i;  // für nächste Leerstelle oder ganz unten merken
          end;
    end;
  Info.Up;
  if MitCheck
    then if z<j-1 then ftruncate(fArProben,z+1);  // Rest der Datei abschneiden
  Clear(ProbenSatz,SizeOf(ProbenSatz));
  if MitCheck=false
    then Move(h,ProbenSatz.KundenNummer0,Sizeof(h));
  fSeek(fArProben,0);
  fWrite(fArProben,ProbenSatz);
  AnalyseVz.SetQuickFlag(false);
  ArProbenVz.Save;
  ArProbPiVz.Save;
  ArProbPbVz.Save;
  ArProbenVz.Unlock;
  ArProbPiVz.Unlock;
  ArProbPbVz.Unlock;
  anz[1]:=z;
  NetUnlock(fArProben,-1,0);
  end;

  if Netlock(fArPruef,-1,0)
    then
      begin
        ArPruefVz.Init;
        ArPruefVz.Lock;
        ArProbPiVz.SetQuickFlag(true);
        z:=0;
        h:=0; // für Verkettung der Leerstellen
        j:=fFilesize(fArPruef);
        for i:=1 to j-1 do
          begin
            if (i and $7f)=$7f then Info.Up;
            fSeek(fArPruef,i);
            fRead(fArPruef,PSatz);
            if (PSatz.PiDat>0) and (PSatz.PiLfd>0) and (PSatz.ULfd>0)
             then   // nur intakte Datensätze behalten
              begin
                if (MitCheck=false) or (ArProbPiVz.ReadStr(GetPiKey(PSatz.PiDat,PSatz.PiLfd))>0)
                  then
                    begin
                      if MitCheck=false
                        then z:=i
                        else
                          begin
                            z:=z+1;
                            if z<i
                              then
                                begin
                                  fSeek(fArPruef,z);
                                  fWrite(fArPruef,PSatz);
                                end;
                            sn:=ArProbPiVz.ReadStr(GetPiKey(PSatz.PiDat,PSatz.PiLfd));
                            fSeek(fArProben,sn);
                            fRead(fArProben,Probensatz);
                            if (Probensatz.PruefAuftrag[PSatz.ULfd].Art<>PSatz.Analyseart) or
                               (Probensatz.PruefAuftrag[PSatz.ULfd].PaNr<>PSatz.PaNr)
                              then
                                begin
                                  trace('Fehler bei PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' : lfd.'+Stri(PSatz.ULfd)+
                                        ' PA'+Stri(PSatz.PaNr)+'  PB'+GetPiKey(PSatz.PbDat,PSatz.PbLfd)+'(PB)'+
                                        ' PB'+GetPiKey(Probensatz.PruefAuftrag[PSatz.ULfd].PBDat,Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd)+'(PI)'+
                                        ' An'+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art)+'(PI)'+
                                        ' An'+Stri(PSatz.Analyseart)+'(PB)');
                                  WinClr('Archiv reorganisieren');
                                  WinSet('Zuordnungs-Fehler in PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' gefunden:');
                                  WinSet('im PI-Datensatz steht Analyseart '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art));
                                  WinSet('im PB-Datensatz steht Analyseart '+Stri(PSatz.Analyseart));
                                  WinSet('im PI-Datensatz steht PA-Nr '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].PaNr));
                                  WinSet('im PB-Datensatz steht PA-Nr '+Stri(PSatz.PaNr));
                                  WinSet('Sollen die Sätze angepasst werden ?');
                                  WinShowIcon(3,3,control);
                                  if control=0
                                    then
                                      begin
                                        FehlerBehoben:=true;
                                        {Probensatz.PruefAuftrag[PSatz.ULfd].Art:=PSatz.Analyseart;
                                        Probensatz.PruefAuftrag[PSatz.ULfd].PaNr:=PSatz.PaNr;
                                        Probensatz.PruefAuftrag[PSatz.ULfd].Status:=PSatz.Status;
                                        Probensatz.PruefAuftrag[PSatz.ULfd].PruefErgebnis:=PSatz.GesamtErgebnis;
                                        Probensatz.PruefAuftrag[PSatz.ULfd].PBDat:=PSatz.PbDat;
                                        Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd:=PSatz.PbLfd;
                                        fSeek(fArProben,sn);
                                        fWrite(fArProben,Probensatz); }
                                        PSatz.Analyseart:=Probensatz.PruefAuftrag[PSatz.ULfd].Art;
                                        PSatz.PaNr:=Probensatz.PruefAuftrag[PSatz.ULfd].PaNr;
                                        PSatz.Status:=Probensatz.PruefAuftrag[PSatz.ULfd].Status;
                                        PSatz.GesamtErgebnis:=Probensatz.PruefAuftrag[PSatz.ULfd].PruefErgebnis;
                                        PSatz.PbDat:=Probensatz.PruefAuftrag[PSatz.ULfd].PBDat;
                                        PSatz.PbLfd:=Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd;
                                        fSeek(fArPruef,z);
                                        fWrite(fArPruef,PSatz);
                                       end;
                                end;
                            {if (Probensatz.PruefAuftrag[PSatz.ULfd].PBDat<>PSatz.PbDat) or
                               (Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd<>PSatz.PbLfd)
                              then
                                begin
                                  WinClr('Archiv reorganisieren');
                                  WinSet('Zuordnungs-Fehler in PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' gefunden:');
                                  WinSet('im PI-Datensatz steht PB'+GetPiKey(Probensatz.PruefAuftrag[PSatz.ULfd].PBDat,Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd));
                                  WinSet('im PB-Datensatz steht PB'+GetPiKey(PSatz.PBDat,PSatz.PBLfd));
                                  WinSet('Soll einer der Sätze angepasst werden ?');
                                  WinShowIcon(3,3,control);
                                  if control=0
                                    then
                                      begin
                                        FehlerBehoben:=true;
                                        WinClr('Archiv anpassen');
                                        WinSet('Es gibt zwei Möglichkeiten:');
                                        WinSet('1. den PI-Datensatz anpassen');
                                        WinSet('2. den PB-Datensatz anpassen');
                                        WinSet('Soll der PI-Datensatz den Schlüssel aus dem PB-Datensatz übernehmen?');
                                        WinShowIcon(3,3,control);
                                        if control=0
                                          then
                                            begin
                                              Probensatz.PruefAuftrag[PSatz.ULfd].PBDat:=PSatz.PbDat;
                                              Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd:=PSatz.PbLfd;
                                              fSeek(fArProben,sn);
                                              fWrite(fArProben,Probensatz);
                                            end
                                          else
                                            begin
                                              PSatz.PbDat:=Probensatz.PruefAuftrag[PSatz.ULfd].PBDat;
                                              PSatz.PbLfd:=Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd;
                                              fSeek(fArPruef,z);
                                              fWrite(fArPruef,PSatz);
                                            end;
                                       end;
                                end;{}

                          end;
                      ArPruefVz.InsertStrTemp(GetPruefKey(PSatz.PiDat,PSatz.PiLfd,PSatz.ULfd),z);
                      //if PSatz.PaNr>0
                      //then
                      //PruefPaVz.InsertStrTemp(Rights('00000000'+Stri(PSatz.PaNr),8)+GetPruefKey(PSatz.PiDat,PSatz.PiLfd,PSatz.ULfd),z);
                      anz[5]:=anz[5]+1;
                    end
                  else
                    begin
                      Zurinfo(sx1(gx('958:Probe PI%1 ex. nicht mehr'),GetPiKey(PSatz.PiDat,PSatz.PiLfd)));
                    end;
              end
             else  // ohne Zusammenstreichen, aber Leerstellen aufräumen
              begin
                Clear(PSatz,Sizeof(PSatz));
                Move(h,PSatz.ULfd,Sizeof(h));
                fSeek(fArPruef,i);
                fWrite(fArPruef,PSatz);
                h:=i;  // für nächste Leerstelle oder ganz unten merken
              end;
          end;
        Info.Up;
        if MitCheck
          then if z<j-1 then fTruncate(fArPruef,z+1);  // Rest der Datei abschneiden
        ArProbPiVz.SetQuickFlag(false);
        ArPruefVz.Save;
        ArPruefVz.Unlock;
        //PruefPaVz.Save;
        //PruefPaVz.Unlock;
        Clear(PSatz,Sizeof(PSatz));
        if MitCheck=false
          then Move(h,PSatz.ULfd,Sizeof(h));
        fSeek(fArPruef,0);
        fWrite(fArPruef,PSatz);
        Netunlock(fArPruef,-1,0);
        anz[2]:=z;
      end;
  Info.Free;
  WinClr(gx('959:Archiv reorganisiert'));
  WinSet(sx1(gx('960:Das Archiv %1 wurde reorganisiert.'),GiveMonatStr(ArMj)));
  WinSet(Stri(anz[1])+gx('961: Proben vorhanden'));
  WinSet(Stri(anz[2])+gx('962: Prüfaufträge vorhanden'));
  if FehlerBehoben
    then
      begin
        result := false;
        WinSet('');
        WinSet('Achtung! Sofort nochmals reorganisieren, weil ein Datenfehler korrigiert wurde.');
      end;
  WinShowIcon(0,1,control);
  // MS 27.01.2021
  TReorgLog.StaticInsertLog(aZeitpunkt);
end;

procedure LfdKonsistenzpruefung;
var i,j,k,z,sn,control : integer;
    FehlerFlag,FehlerBehoben : boolean;
    ProbenSatz : ProbenType;
    PSatz : PruefType;
    Info : TInfoTextanzeige;
    anz : array [1..10] of integer;
begin
  FehlerBehoben:=false;
  Clear(anz,Sizeof(anz));
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax((fFilesize(fProben) div $80)+(fFilesize(fPruef) div $80),
              sx1(gx('957:Archiv %1 wird reorganisiert'),GiveMonatStr(ArMj)));
  AnalyseVz.SetQuickFlag(true);
  j:=fFileSize(fProben);
  z:=0;
  for i:=1 to j-1 do
    begin
      if (i and $7f)=$7f then Info.Up;
      fSeek(fProben,i);
      fRead(fProben,ProbenSatz);
      if (ProbenSatz.KundenNummer0>0) and (ProbenSatz.KundenNummer0<=99999999)
         and
         (ProbenSatz.PiDat<>0)                     // am 30.04.04 hinzugefügt
        then
          begin
            z:=z+1;
            FehlerFlag:=false;
            if ProbPiVz.ReadStr(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd))<>i then FehlerFlag:=true;
            if ProbenVz.ReadStr(GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd))<>i then FehlerFlag:=true;
            if ProbenSatz.KundenNummer1>0
              then if ProbenVz.ReadStr(GetProbenKey(ProbenSatz.KundenNummer1,ProbenSatz.PiDat,ProbenSatz.PiLfd))<>i then FehlerFlag:=true;
            if ProbenSatz.KundenNummer2>0
              then if ProbenVz.ReadStr(GetProbenKey(ProbenSatz.KundenNummer2,ProbenSatz.PiDat,ProbenSatz.PiLfd))<>i then FehlerFlag:=true;
            for k:=1 to MaxPruefAuftrag do
              with ProbenSatz.PruefAuftrag[k] do
                if Art>0
                  then
                    if AnalyseVz.ReadInt(Art)=0
                      then FehlerFlag:=true;
            if FehlerFlag
              then
                begin
                  trace('allgemeiner Fehler bei PI'+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd));
                end;
          end;
    end;
  Info.Up;
  anz[1]:=z;

  ProbPiVz.SetQuickFlag(true);
        z:=0;
        j:=fFilesize(fPruef);
        for i:=1 to j-1 do
          begin
            if (i and $7f)=$7f then Info.Up;
            fSeek(fPruef,i);
            fRead(fPruef,PSatz);
            if (PSatz.PiDat>0) and (PSatz.PiLfd>0) and (PSatz.ULfd>0)
             then   // nur intakte Datensätze behalten
              begin
                z:=z+1;
                sn:=ProbPiVz.ReadStr(GetPiKey(PSatz.PiDat,PSatz.PiLfd));
                if sn>0
                  then
                    if NetLock(fProben,sn,0)
                      then
                        begin
                            fSeek(fProben,sn);
                            fRead(fProben,Probensatz);
                            if (Probensatz.PruefAuftrag[PSatz.ULfd].Art<>PSatz.Analyseart) or
                               (Probensatz.PruefAuftrag[PSatz.ULfd].PaNr<>PSatz.PaNr)
                              then
                                begin
                                  trace('Fehler bei PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' : lfd.'+Stri(PSatz.ULfd)+
                                        ' PA'+Stri(PSatz.PaNr)+'  PB'+GetPiKey(PSatz.PbDat,PSatz.PbLfd)+'(PB)'+
                                        ' PB'+GetPiKey(Probensatz.PruefAuftrag[PSatz.ULfd].PBDat,Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd)+'(PI)'+
                                        ' An'+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art)+'(PI)'+
                                        ' An'+Stri(PSatz.Analyseart)+'(PB)');
                                  WinClr('Lfd.Proben reorganisieren');
                                  WinSet('Zuordnungs-Fehler in PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' gefunden:');
                                  WinSet('im PI-Datensatz steht Analyseart '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art));
                                  WinSet('im PB-Datensatz steht Analyseart '+Stri(PSatz.Analyseart));
                                  WinSet('im PI-Datensatz steht PA-Nr '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].PaNr));
                                  WinSet('im PB-Datensatz steht PA-Nr '+Stri(PSatz.PaNr));
                                  WinSet('Sollen die Sätze angepasst werden ?');
                                  WinShowIcon(3,3,control);
                                  if control=0
                                    then
                                      begin
                                        FehlerBehoben:=true;
                                        PSatz.Analyseart:=Probensatz.PruefAuftrag[PSatz.ULfd].Art;
                                        PSatz.PaNr:=Probensatz.PruefAuftrag[PSatz.ULfd].PaNr;
                                        PSatz.Status:=Probensatz.PruefAuftrag[PSatz.ULfd].Status;
                                        PSatz.GesamtErgebnis:=Probensatz.PruefAuftrag[PSatz.ULfd].PruefErgebnis;
                                        PSatz.PbDat:=Probensatz.PruefAuftrag[PSatz.ULfd].PBDat;
                                        PSatz.PbLfd:=Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd;
                                        fSeek(fPruef,i);       // ist kritisch bei zwei laufenden Proben
                                        fWrite(fPruef,PSatz);
                                       end;
                                end;
                            NetUnLock(fProben,sn,0);
                        end;
              end;
          end;
  Info.Up;
  anz[2]:=z;
  ProbPiVz.SetQuickFlag(false);
  Info.Free;
  WinClr('Lfd.Proben reorganisiert');
  WinSet('Die lfd. Proben wurden reorganisiert.');
  WinSet(Stri(anz[1])+gx('961: Proben vorhanden'));
  WinSet(Stri(anz[2])+gx('962: Prüfaufträge vorhanden'));
  if FehlerBehoben
    then
      begin
        WinSet('');
        WinSet('Achtung! Sofort nochmals reorganisieren, weil ein Datenfehler korrigiert wurde.');
      end;
  WinShowIcon(0,1,control);
end;

//MD 05.03.2013 Beginn
procedure MOKonsistenzpruefung;
var i,j,k,z,sn,control : integer;
    FehlerFlag,FehlerBehoben : boolean;
    ProbenSatz : ProbenType;
    PSatz : PruefType;
    Info : TInfoTextanzeige;
    anz : array [1..10] of integer;
    st: string;
    mj: TMonatJahr;
begin
  st:=Copy(Datum,4,7);
  st[3]:='/';
  if Copy(st,1,1)='0' then Delete(st,1,1);
  mj:=GetMonatJahr(InputBox(gx('5696:Archiv- Konsistenzprüfung '),gx('2731:Welchen Monat ?'),st));
  if mj=0 then exit;
  if calls.ArchivExists(mj)=false
    then begin ZurInfo('Das Archiv '+GiveMonatStr(mj)+' ex. nicht'); exit; end;
  OpenArchiv(mj);
  if ArMj=0 then exit;

  FehlerBehoben:=false;
  Clear(anz,Sizeof(anz));
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax((fFilesize(fArProben) div $80)+(fFilesize(fArPruef) div $80),
              sx1(gx('957:Archiv %1 wird reorganisiert'),GiveMonatStr(ArMj)));
  AnalyseVz.SetQuickFlag(true);
  j:=fFileSize(fArProben);
  z:=0;
  for i:=1 to j-1 do
    begin
      if (i and $7f)=$7f then Info.Up;
      fSeek(fArProben,i);
      fRead(fArProben,ProbenSatz);
      if (ProbenSatz.KundenNummer0>0) and (ProbenSatz.KundenNummer0<=99999999)
         and
         (ProbenSatz.PiDat<>0)                     // am 30.04.04 hinzugefügt
        then
          begin
            z:=z+1;
            FehlerFlag:=false;
            if ArProbPiVz.ReadStr(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd))<>i then FehlerFlag:=true;
            if ArProbenVz.ReadStr(GetProbenKey(ProbenSatz.KundenNummer0,ProbenSatz.PiDat,ProbenSatz.PiLfd))<>i then FehlerFlag:=true;
            if ProbenSatz.KundenNummer1>0
              then if ArProbenVz.ReadStr(GetProbenKey(ProbenSatz.KundenNummer1,ProbenSatz.PiDat,ProbenSatz.PiLfd))<>i then FehlerFlag:=true;
            if ProbenSatz.KundenNummer2>0
              then if ArProbenVz.ReadStr(GetProbenKey(ProbenSatz.KundenNummer2,ProbenSatz.PiDat,ProbenSatz.PiLfd))<>i then FehlerFlag:=true;
            for k:=1 to MaxPruefAuftrag do
              with ProbenSatz.PruefAuftrag[k] do
                if Art>0
                  then
                    if AnalyseVz.ReadInt(Art)=0
                      then FehlerFlag:=true;
            if FehlerFlag
              then
                begin
                  trace('allgemeiner Fehler bei PI'+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd));
                end;
          end;
    end;
  Info.Up;
  anz[1]:=z;

  ArProbPiVz.SetQuickFlag(true);
        z:=0;
        j:=fFilesize(fArPruef);
        for i:=1 to j-1 do
          begin
            if (i and $7f)=$7f then Info.Up;
            fSeek(fArPruef,i);
            fRead(fArPruef,PSatz);
            if (PSatz.PiDat>0) and (PSatz.PiLfd>0) and (PSatz.ULfd>0)
             then   // nur intakte Datensätze behalten
              begin
                z:=z+1;
                sn:=ArProbPiVz.ReadStr(GetPiKey(PSatz.PiDat,PSatz.PiLfd));
                if sn>0
                  then
                    if NetLock(fArProben,sn,0)
                      then
                        begin
                            fSeek(fArProben,sn);
                            fRead(fArProben,Probensatz);
                            if (Probensatz.PruefAuftrag[PSatz.ULfd].Art<>PSatz.Analyseart) or
                               (Probensatz.PruefAuftrag[PSatz.ULfd].PaNr<>PSatz.PaNr) or
                               (Probensatz.PruefAuftrag[PSatz.ULfd].PBDat<>PSatz.PbDat)
                               then
                                begin
                                  trace('Fehler bei PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' : lfd.'+Stri(PSatz.ULfd)+
                                        ' PA'+Stri(PSatz.PaNr)+'  PB'+GetPiKey(PSatz.PbDat,PSatz.PbLfd)+'(PB)'+
                                        ' PB'+GetPiKey(Probensatz.PruefAuftrag[PSatz.ULfd].PBDat,Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd)+'(PI)'+
                                        ' An'+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art)+'(PI)'+
                                        ' An'+Stri(PSatz.Analyseart)+'(PB)');
                                  WinClr('Archiv-Proben reorganisieren');
                                  WinSet('Zuordnungs-Fehler in PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd)+' gefunden:');
                                  WinSet('im PI-Datensatz steht Analyseart '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].Art));
                                  WinSet('im PB-Datensatz steht Analyseart '+Stri(PSatz.Analyseart));
                                  WinSet('im PI-Datensatz steht PA-Nr '+Stri(Probensatz.PruefAuftrag[PSatz.ULfd].PaNr));
                                  WinSet('im PB-Datensatz steht PA-Nr '+Stri(PSatz.PaNr));
                                  WinSet('Sollen die Sätze angepasst werden ?');
                                  WinShowIcon(3,3,control);
                                  if control=0
                                    then
                                      begin
                                        FehlerBehoben:=true;
                                        PSatz.Analyseart:=Probensatz.PruefAuftrag[PSatz.ULfd].Art;
                                        PSatz.PaNr:=Probensatz.PruefAuftrag[PSatz.ULfd].PaNr;
                                        PSatz.Status:=Probensatz.PruefAuftrag[PSatz.ULfd].Status;
                                        PSatz.GesamtErgebnis:=Probensatz.PruefAuftrag[PSatz.ULfd].PruefErgebnis;
                                        if PSatz.PbDat = 0
                                          then
                                            begin
                                              PSatz.PbDat := Probensatz.PruefAuftrag[PSatz.ULfd].PBDat; //MD 13.06.2013
                                              PSatz.PbLfd := Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd; //MD 13.06.2013
                                            end;
                                        if Probensatz.PruefAuftrag[PSatz.ULfd].PBDat = 0
                                          then
                                            begin
                                              Probensatz.PruefAuftrag[PSatz.ULfd].PBDat:=PSatz.PbDat;        //MD 13.06.2013
                                              Probensatz.PruefAuftrag[PSatz.ULfd].PBLfd:=PSatz.PbLfd;        //MD 13.06.2013
                                              fSeek(fArProben,sn);                    //MD 13.06.2013
                                              fWrite(fArProben,Probensatz);           //MD 13.06.2013
                                            end;
                                        fSeek(fArPruef,i);       // ist kritisch bei zwei laufenden Proben
                                        fWrite(fArPruef,PSatz);
                                       end;
                                end;
                            NetUnLock(fArProben,sn,0);
                        end;
              end;
          end;
  Info.Up;
  anz[2]:=z;
  ArProbPiVz.SetQuickFlag(false);
  Info.Free;
  WinClr('Lfd.Proben reorganisiert');
  WinSet('Die lfd. Proben wurden reorganisiert.');
  WinSet(Stri(anz[1])+gx('961: Proben vorhanden'));
  WinSet(Stri(anz[2])+gx('962: Prüfaufträge vorhanden'));
  if FehlerBehoben
    then
      begin
        WinSet('');
        WinSet('Achtung! Sofort nochmals reorganisieren, weil ein Datenfehler korrigiert wurde.');
      end;
  WinShowIcon(0,1,control);
  closeArchiv;
end;
//MD 05.03.2013 Ende

function GetPiBewertung(var PiSatz:ProbenType) : integer;
var i,k : integer;
begin
  k:=0;
  for i:=1 to MaxPruefAuftrag do
    if PiSatz.PruefAuftrag[i].Art>0
      then
        case PiSatz.PruefAuftrag[i].Status of
          0,1 : k:=4;                              // min. 1x nicht abgeschlossen
          2 : begin
                if PiSatz.PruefAuftrag[i].Abgesendet=0 then k:=5; // min. 1x nicht abgesendet
                if PiSatz.PruefAuftrag[i].PruefErgebnis>k
                  then k:=PiSatz.PruefAuftrag[i].PruefErgebnis;
                if PiSatz.PruefAuftrag[i].PruefErgebnis=0 then k:=6; // fehlerhaft! Status=2,Erg=0 !!
              end;
          3 : ; // zählt nicht, ist deaktiviert
        end;
  Result:=k;  // 1 bis 3 ist eine ordnungsgemäße Bewertung, alles andere sind Fehlermeldungen
end;

function PbAbschlussSub(PiSnr,PbSnr,ULfd:integer; var PiSatz:ProbenType) : boolean;
var k : integer;
    PbSatz:PruefType;
    mPI : Int64;
begin                        // Bedingung: vorher muss PiSnr per Netlock gesperrt worden sein
  Result:=false;             // kein Abschluss durchgeführt
  Clear(PiSatz,Sizeof(PiSatz));
  Clear(PbSatz,Sizeof(PbSatz));
  if PiSnr=0 then exit;
  if PbSnr=0 then exit;
  if (ULfd<=0) or (ULfd>MaxPruefAuftrag) then exit;

  LoadProbe(PiSnr,PiSatz);   // nochmal neu laden, könnte verändert sein vor lock()
  fSeek(fPruef,PbSnr);
  fRead(fPruef,PbSatz);
  if (PbSatz.Status=1) and (PbSatz.GesamtErgebnis in [1..3])
    then       // zunächst nur diesen Prüfbericht abschließen
      begin
        PbSatz.Status:=2;       // abgeschlossen
        fSeek(fPruef,PbSnr);
        fWrite(fPruef,PbSatz);  // und merken
      end;
  if PbSatz.Status=2  // abgeschlossen
    then
      if (PiSatz.PruefAuftrag[ULfd].Abgesendet and 1)=0  // noch nicht gedruckt???
        then PiSatz.PruefAuftrag[ULfd].Abgesendet:=PiSatz.PruefAuftrag[ULfd].Abgesendet or 1;
  PiSatz.PruefAuftrag[ULfd].PruefErgebnis:=PbSatz.GesamtErgebnis; // hinzu ab 17.05.05 Sicherheit
  PiSatz.PruefAuftrag[ULfd].Status:=PbSatz.Status;

  // jetzt die Bewertung durchführen
  k:=GetPiBewertung(PiSatz);
  if k in [1..3]
    then     // ist endgültig fertig mit gültigem Ergebnis
      begin
        PiSatz.Abgeschlossen:=1;   // beim automatischen Abschluss bei der letzten Probe
        PiSatz.Gesamtergebnis:=k;  // Ergebnis merken
        Result:=true;              // wurde wirklich endgültig abgeschlossen
      end
    else     // ist nicht fertig, kein Endergebnis
      begin
        PiSatz.Abgeschlossen:=0;
        PiSatz.Gesamtergebnis:=0;
      end;
  SaveProbe(PiSnr,PiSatz);
  // abgeschlossen?
  if PbSatz.Status = 2 then
  begin
    TryStrToInt64(GetPIKey(PbSatz.PIDat,PbSatz.PiLfd),mPI);
    // Ändere den Status von "nicht_abgeschlossen" zu "nicht_versendet".
    THeristoData.AendereStatus( mPI,
                                PbSatz.Analyseart,
                                PbSatz.ULfd,
                                THeristoVorgang.AnHeristo,
                                THeristoStatus.nicht_abgeschlossen,
                                THeristoStatus.nicht_versendet);
//    THeristoData.Versenden();
    // MS 26.08.2019
    TPerformanceInfoData.StaticProbeAbschliessen(mPI,
                                                 PbSatz.Analyseart,
                                                 PbSatz.ULfd,
                                                 DataDB.MainCon);
    // MS 26.03.2026
    TProbeManager.StaticDoProbenAnalyseAbschluss(TProbe.Static_GetPI(PiSatz),
                                                 PbSatz.ULfd,
                                                 TPruefStatus.psZu,
                                                 now);
  end;
end;

function PbAbschliessen(pbtxt:string; var Drucker:TDru; aMsgWin: THandle; aExtraPara  : TExtraPara = nil) : boolean;
var i,j,k,sn,snr,kn : integer;
    b : boolean;
    PiSatz : ProbenType;
    KuSatz : KundenType;
    PrArr : PruefArraySatznrType;
    mMsgWin: THandle;
    mMsgTextList : TStringList;
    mFehlerList : TStringList;
begin
  Result:=false;
  if Lefts(Pbtxt,cxPBl)<>cxPB then exit;
  Delete(Pbtxt,1,cxPBl);
  Pbtxt:=Lefts(Pbtxt,10);
  if Length(Pbtxt)<>10 then exit;
  if Valr(Pbtxt)=0 then exit;   // ohne PB-Nummer kein Abschluss
  Clear(PrArr,Sizeof(PrArr));
  mFehlerList := TStringList.Create;
  try
    if Assigned(aExtraPara) then
    begin
      try
        snr := StrToInt(Trim(aExtraPara.prpParaList.Values['SNR']));
        if Boolean(StrToInt(Trim(aExtraPara.prpParaList.Values['AUS_ARCHIV']))) then
          LoadArProbe(snr,PiSatz)
        else
          LoadProbe(snr,PiSatz);
      except
        on E : Exception do
          raise Exception.Create('PbAbschliessen -> Fehler beim Auswerten von aExtraPara.prpParaList.Values[''SNR'']'+#13#10+e.Message);
      end;
      mMsgWin := aExtraPara.prpMsgWin;
    end
    else
    begin
      mMsgWin := 0;
      snr:=ProbPbVz.ReadStr(Pbtxt); // über 6+4 stellige PB-Nr suchen
      if((snr <= 0)
      and(aMsgWin > 0))
      then begin
        mFehlerList.Clear;
        mFehlerList.Add('Abschluss abgebrochen!');
        mFehlerList.Add(Format('Konnte keinen Datensatz mit der PB-Nr: %s finden.',[Pbtxt]));
        mFehlerList.Add('');
        mFehlerList.Add('Hinweis für die IT!');
        mFehlerList.Add('Diese Meldung kommt aus der procedure PbAbschliessen');
        SendMessage(aMsgWin,
                    cProbenAnalyseAbschluss,
                    Integer(PChar(mFehlerList.Text)),
                    0);
        exit;
      end;//if

      LoadProbe(snr,PiSatz);
    end;
    k:=0;
    for i:=1 to MaxPruefAuftrag do
      if (PiSatz.PruefAuftrag[i].Art>0) and
         // Ist die PB-Nummer des PruefAuftrags gleich der Parameters "Pbtxt"?
         (GetPiKey(PiSatz.PruefAuftrag[i].PbDat,PiSatz.PruefAuftrag[i].PbLfd)=Pbtxt)
        then begin
          // Die PB-Nummer des PruefAuftrags ist gleich der Parameters "Pbtxt"
          // gewünschten PB gefunden
          k:=i;
          break;
        end;
    i:=k;

    if((i <= 0)
    and(aMsgWin > 0))
    then begin
      mFehlerList.Clear;
      mFehlerList.Add('Abschluss abgebrochen!');
      mFehlerList.Add(Format('PI%s',[GetPiKey(PiSatz.PIDat,PiSatz.PILfd)]));
      mFehlerList.Add(Format('Konnte keine Proben-Analyse mit der PB-Nr: %s finden.',[Pbtxt]));
      mFehlerList.Add('');
      mFehlerList.Add('Hinweis für die IT!');
      mFehlerList.Add('Diese Meldung kommt aus der procedure PbAbschliessen');
      SendMessage(aMsgWin,
                  cProbenAnalyseAbschluss,
                  Integer(PChar(mFehlerList.Text)),
                  0);
      exit;
    end;//if

    // Die PB-Nummer aus dem Parameter "Pbtxt" wurde im PruefAuftrags-Array mit dem Index i gefunden
    if i>0
      then
        begin
          // Satz-Nr laden aus PruefVz
          sn:=PruefVz.ReadStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,i));
          PrArr[i]:=sn;  // merken für spätere Zugriffe
          if sn>0
           then
            if NetLock(fProben,snr,0, mMsgWin)
             then
              begin
                b:=false;
                if NetLock(fPruef,sn,0, mMsgWin)
                 then
                  begin
                   PbWDMeldung(snr,sn,i);
                   b:=PbAbschlussSub(snr,sn,i,PiSatz);

                   // MS 07.12.2017
                   // Laut Frau Küstner bei Scanner-Abschluss (dann sind die aExtraPara gesetzt!) kein Ausdruck.
                   if not Assigned(aExtraPara) then
                   begin
                     if Drucker<>nil
                      then   // falls Routine mit Protokollfunktion
                        with Drucker do
                          begin
                            kn:=PiSatz.KundenNummer0;
                            case PiSatz.PruefAuftrag[i].FuerKunde of
                             1 : kn:=PiSatz.KundenNummer1;
                             2 : kn:=PiSatz.KundenNummer2;
                            end;
                            GetKunde(kn,KuSatz);
                            PrintXY(1,PrintNr,cxPI+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd));
                            PrintXY(14,PrintNr,Lefts(Strip(KuSatz.KKuerzel),20));
                            PrintXY(34,PrintNr,Lefts(Strip(PiSatz.Charge1)+' '+Strip(PiSatz.Charge2),25));
                            PrintXY(60,PrintNr,'PB'+GetPiKey(PiSatz.PruefAuftrag[i].PBDat,PiSatz.PruefAuftrag[i].PbLfd));
                            if b then PrintXY(73,PrintNr,'*'); // gesamt abgeschlossen
                            PrintXY(75,PrintNr,'PA'+Stri(PiSatz.PruefAuftrag[i].PaNr));
                            PrintNewline;
                          end;
                   end;//if

                   Result:=true;
                   if Assigned(aExtraPara) then
                   begin
                     mMsgTextList := TStringList.Create;
                     try
                       mMsgTextList.Add(Format('PI: "%s" abgeschlossen!',[aExtraPara.prpParaList.Values['PROBE_PI']]));
                       PostMessage(aExtraPara.prpMsgWin, cMsgInfo, Integer(mMsgTextList) ,Integer(TInfoTyp.Ok));
                       Application.ProcessMessages;
                     finally
                       mMsgTextList.Free;
                     end;
                   end;
                   NetUnlock(fPruef,sn,0);
                  end;
                NetUnlock(fProben,snr,0);  // freigeben
                if b
                then begin
                  // der endgültige Abschluss führt zum Verschieben ins Archiv
                  // diese Funktion könnte auch etwas später über Merkfunktion ausgeführt werden
                  for j:=1 to MaxPruefAuftrag do
                    if (j<>i) and (PiSatz.PruefAuftrag[j].Art>0)
                    then PrArr[j]:=PruefVz.ReadStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,j));

                  OpenArchiv(GetMjAusDat(PiSatz.PiDat));
                  if not AddArchiv(PiSatz,PrArr)
                  then begin
                    // TODO -cPbAbschliessen: hat nicht geklappt
                  end;//if

                  DelOffen(snr,PiSatz,PrArr);
                end;//if
              end;//if
          end;//if
  finally
    mFehlerList.Free;
  end;
end;

function MakeBarcode(Art,BarSt:string) : TBitmapw;
var st : string;
    Bitmap : TBitmap;
const Hoehe = 90;
    procedure ZeichneBarcode(st:string);
     var i,j,z,Len : integer;
         Last: boolean;
         bar : array [1..200] of boolean;
         procedure BarInsert(c : char);
         var i,j,k : integer;
         const BarcodeTab : array[0..11,1..5] of byte =
                      ((3,2,1,1,0),
                       (2,2,2,1,0),
                       (2,1,2,2,0),
                       (1,4,1,1,0),
                       (1,1,3,2,0),
                       (1,2,3,1,0),
                       (1,1,1,4,0),
                       (1,3,1,2,0),
                       (1,2,1,3,0),
                       (3,1,1,2,0),
                       (1,1,1,1,1),
                       (1,1,1,0,0));
         begin
           k:=pos(c,'123456789MR'); //##
           for i:=1 to 5 do
             if BarcodeTab[k,i]>0
               then
                 begin
                   Last:=not(Last);
                   for j:=1 to BarcodeTab[k,i] do
                     begin
                       z:=z+1; bar[z]:=Last;
                     end;
                 end;
         end;
     begin
      if Odd(Length(st))=false then st:='0'+st;  // auf ungerade Länge bringen
      j:=0;
      for i:=1 to Length(st) do
        if odd(i)
          then j:=j+(ord(st[i])-$30)*3
          else j:=j+(ord(st[i])-$30)*1;
      j:=j mod 10; if j>0 then j:=10-j;
      st:=st+chr($30+j);   // Prüfziffer ergänzen

      z:=0;
      Last:=false;
      Len:=Length(st);
      BarInsert('R');
      for i:=1 to Len div 2 do BarInsert(st[i]);
      BarInsert('M');
      for i:=(Len div 2)+1 to Len do BarInsert(st[i]);
      BarInsert('R');
      //trace(st);
      {st:=''; for i:=1 to z do st:=st+'-'; trace(st);
       st:=''; for i:=1 to z do if bar[i] then st:=st+'*' else st:=st+'.'; trace(st); {}
      //BitMap.PixelFormat:=pf24bit; // 19.01.2009
      BitMap.PixelFormat:=pf24bit; // 10.03.2011 wieder rein
      Bitmap.TransparentMode:=tmFixed;
      Bitmap.TransparentColor:=clWhite;
      Bitmap.Transparent:=false;
      Bitmap.Palette:=0;
      BitMap.Width:=z*3+1;
      BitMap.Height:=Hoehe;
      BitMap.Canvas.Pen.Width:=1;
      BitMap.Canvas.Pen.Mode:=pmWhite;
      BitMap.Canvas.Pen.Style:=psSolid;
      for i:=1 to z do
        begin
          if bar[i]=false
            then BitMap.Canvas.Pen.Mode:=pmWhite
            else BitMap.Canvas.Pen.Mode:=pmBlack;
          for j:=1 to 3 do
            begin
              BitMap.Canvas.MoveTo((i-1)*3+j-1+1,0);
              BitMap.Canvas.LineTo((i-1)*3+j-1+1,Hoehe-1);
            end;
          {for j:=1 to 5 do
            begin
              BitMap.Canvas.MoveTo((i-1)*5+j-1,0);
              BitMap.Canvas.LineTo((i-1)*5+j-1,Hoehe);
            end;}
        end;
     end;

begin                        {##}
  st:=Strip(BarSt);
  while length(st)<6 do st:='0'+st;       // auf 1+6+1=8 Bytes erweitern
  if Length(st)>6
    then
      while Length(st)<10 do st:='0'+st;  // auf 1+10+1=12 Bytes erweitern
  if Art='PI'
    then st:='1'+st
    else
  if Art='PB'
    then st:='2'+st
    else
  if Art='PV'
    then st:='3'+st
    else
  if Art='FA'
    then st:='4'+st
    else
  if Art='PA'
    then st:='5'+st
    else
  if Art='BS'
    then st:='6'+st
    else
  if Art='PK'        // Probenbegleitschein m.lfd.Nr JMMTTlllNN
    then st:='7'+st  //MD 28.09.2012 Statt '8' wg doppelter Bacode- Information
    else
  if Art='AV'
    then st:='9'+st  // ES 09.01.2016 API-Barcode
    else
      st:='0'+st;  // Kennung hinzufügen lt. Tabelle
  BitMap:=TBitmap.Create;
  ZeichneBarcode(st);
  Result:=Bitmap;
end;

function MakeBarcodeEx(Art,BarSt:string) : TBitmapw;
var st : string;
    Bitmap : TBitmap;
const Hoehe = 90;
   //---
   procedure ZeichneBarcode(st:string);
   var i,j,z,Len : integer;
       Last: boolean;
       bar : array [1..200] of boolean;
     //---
     procedure BarInsert(c : char);
     var i,j,k : integer;
     const BarcodeTab : array[0..11,1..5] of byte =
                  ((3,2,1,1,0),
                   (2,2,2,1,0),
                   (2,1,2,2,0),
                   (1,4,1,1,0),
                   (1,1,3,2,0),
                   (1,2,3,1,0),
                   (1,1,1,4,0),
                   (1,3,1,2,0),
                   (1,2,1,3,0),
                   (3,1,1,2,0),
                   (1,1,1,1,1),
                   (1,1,1,0,0));
     begin
       k:=pos(c,'123456789MR'); //##
       for i:=1 to 5 do
         if BarcodeTab[k,i]>0
           then
             begin
               Last:=not(Last);
               for j:=1 to BarcodeTab[k,i] do
                 begin
                   z:=z+1; bar[z]:=Last;
                 end;
             end;
     end;
     //---
   begin
    while (Length(st)<12) do
    begin
      st:='0'+st;
    end;
    j:=0;
    for i:=1 to Length(st) do
      if odd(i)
        then j:=j+(ord(st[i])-$30)*3
        else j:=j+(ord(st[i])-$30)*1;
    j:=j mod 10; if j>0 then j:=10-j;
    z:=0;
    Last:=false;
    Len:=Length(st);
    BarInsert('R');
    for i:=1 to 6 do
      BarInsert(st[i]);
    BarInsert('M');
    for i:=7 to 12 do
      BarInsert(st[i]);
    BarInsert('R');
    //trace(st);
    {st:=''; for i:=1 to z do st:=st+'-'; trace(st);
     st:=''; for i:=1 to z do if bar[i] then st:=st+'*' else st:=st+'.'; trace(st); {}
    //BitMap.PixelFormat:=pf24bit; // 19.01.2009
    BitMap.PixelFormat:=pf24bit; // 10.03.2011 wieder rein
    Bitmap.TransparentMode:=tmFixed;
    Bitmap.TransparentColor:=clWhite;
    Bitmap.Transparent:=false;
    Bitmap.Palette:=0;
    BitMap.Width:=z*3+1;
    BitMap.Height:=Hoehe;
    BitMap.Canvas.Pen.Width:=1;
    BitMap.Canvas.Pen.Mode:=pmWhite;
    BitMap.Canvas.Pen.Style:=psSolid;
    for i:=1 to z do
      begin
        if bar[i]=false
          then BitMap.Canvas.Pen.Mode:=pmWhite
          else BitMap.Canvas.Pen.Mode:=pmBlack;
        for j:=1 to 3 do
          begin
            BitMap.Canvas.MoveTo((i-1)*3+j-1+1,0);
            BitMap.Canvas.LineTo((i-1)*3+j-1+1,Hoehe-1);
          end;
        {for j:=1 to 5 do
          begin
            BitMap.Canvas.MoveTo((i-1)*5+j-1,0);
            BitMap.Canvas.LineTo((i-1)*5+j-1,Hoehe);
          end;}
      end;
   end;

begin                        {##}
  st:=Strip(BarSt);
  while length(st)<6 do st:='0'+st;       // auf 1+6+1=8 Bytes erweitern
  if Length(st)>6
    then
      while Length(st)<10 do st:='0'+st;  // auf 1+10+1=12 Bytes erweitern
  if Art='PI'
    then st:='1'+st
    else
  if Art='PB'
    then st:='2'+st
    else
  if Art='PV'
    then st:='3'+st
    else
  if Art='FA'
    then st:='4'+st
    else
  if Art='PA'
    then st:='5'+st
    else
  if Art='BS'
    then st:='6'+st
    else
  if Art='PK'        // Probenbegleitschein m.lfd.Nr JMMTTlllNN
    then st:='7'+st  //MD 28.09.2012 Statt '8' wg doppelter Bacode- Information
    else
  if Art='AV'
    then st:='9'+st  // ES 09.01.2016 API-Barcode
    else
  if Art='*PI*'
    then st:=st  // XF Barcode erlaubt für LABOR scannen
    else
      st:='0'+st;  // Kennung hinzufügen lt. Tabelle
  BitMap:=TBitmap.Create;
  ZeichneBarcode(st);
  Result:=Bitmap;
end;

// ------
function MakeBarcodeAlpha(BarSt:string) : TBitmapw;
var
  tmpbarcode, bc : TAsBarcode;
  BitMap : TBitmap;
begin
  bc := TAsBarcode.Create(nil);
  bc.Top := 0;
  bc.Left := 0;
  // MS 22.12.2020
  // Von Typ bcCode128A zu bcCode128B geändert.
  // Typ bcCode128A wird mit einem Prefix erzeugt, den wir nicht brauchen.
  bc.Typ := TBarCodeType.bcCode128B;
  bc.Modul := 3;
  bc.Ratio := 2.2;
  bc.Height := 100;
  bc.Text := BarSt;
  bc.ShowText := TBarcodeOption.bcoCode;
  bc.ShowTextPosition := TShowTextPosition.stpTopLeft;
//  bc.Angle := 90;
  bc.Checksum := false;
  //
  tmpbarcode := TAsBarcode.Create(nil);
  tmpbarcode.Assign(bc);
  //
  BitMap:=TBitmap.Create;
  BitMap.PixelFormat:=pf24bit; // 10.03.2011 wieder rein
  Bitmap.TransparentMode:=tmFixed;
  Bitmap.TransparentColor:=clWhite;
  Bitmap.Transparent:=false;
  Bitmap.Palette:=0;
  BitMap.Width:=1000;
  BitMap.Height:=100;
  tmpbarcode.ShowTextFont.Size := 30;
  tmpbarcode.DrawBarcode(BitMap.Canvas);
  //
  Result := BitMap;
end;
// ------

procedure RotateBitmap(Bmp: TBitmap32; Degs: Integer; AdjustSize: Boolean;
  BkColor: TColor = clNone; Transparent: Boolean = False); overload;
var
  Tmp: TBitmap32;
  Transformation: TAffineTransformation;
begin
  Tmp := TBitmap32.Create;
  Transformation := TAffineTransformation.Create;
  try
    Transformation.BeginUpdate;
    Transformation.SrcRect := FloatRect(0, 0, Bmp.Width, Bmp.Height);
    Transformation.Translate(-0.5 * Bmp.Width, -0.5 * Bmp.Height);
    Transformation.Rotate(0, 0, -Degs);
    if AdjustSize then
      with Transformation.GetTransformedBounds do
        Tmp.SetSize(Trunc(Round(Right - Left)), Trunc(Round(Bottom - Top)))
    else
      Tmp.SetSize(Bmp.Width, Bmp.Height);
    Transformation.Translate(0.5 * Tmp.Width, 0.5 * Tmp.Height);
    Transformation.EndUpdate;
    Tmp.Clear(Color32(BkColor));
    if not Transparent then
      Bmp.DrawMode := dmTransparent;
    Transform(Tmp, Bmp, Transformation);
    Bmp.Assign(Tmp);
    Bmp.OuterColor := Color32(BkColor);
    if Transparent then
      Bmp.DrawMode := dmTransparent;
  finally
    Transformation.Free;
    Tmp.Free;
  end;
end;

procedure RotateBitmap(Bmp: TBitmap; Degs: Integer; AdjustSize: Boolean;
  BkColor: TColor = clNone); overload;
var
  Tmp: TBitmap32;
  Transparent: Boolean;
begin
  Tmp := TBitmap32.Create;
  try
    Transparent := Bmp.Transparent;
    Tmp.Assign(Bmp);
    RotateBitmap(Tmp, Degs, AdjustSize, BkColor, Transparent);
    Bmp.Assign(Tmp);
    if Transparent then
      Bmp.Transparent := True;
  finally
    Tmp.Free;
  end;
end;

procedure Komponenten_(self:TForm; fn:string);    {##} // ausgeklammert 16.03.2011, einmalige Nutzung ist vorbei
var i,j : integer;
    Stl : TStringlist;
begin
  trace('unbeabsichtigter Aufruf von "Komponenten" für '+fn);
  exit;
  Stl:=TStringlist.Create;
  Stl.Add('//******************************** Komponenten-Definition ********************');
  Stl.Add('  //Caption:');
  Stl.Add('  Caption:='+
              #39+(self.Caption)+#39+';');

  Stl.Add('  //Labels:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TLabel'
     then
      Stl.Add('  '+self.Components[i].Name+'.Caption:='+
              #39+(self.Components[i] as TLabel).Caption+#39+';');
  Stl.Add('  //MenuItems:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TMenuItem'
     then
      Stl.Add('  '+self.Components[i].Name+'.Caption:='+
              #39+(self.Components[i] as TMenuItem).Caption+#39+';');
  Stl.Add('  //TabSheets:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TTabSheet'
     then
      Stl.Add('  '+self.Components[i].Name+'.Caption:='+
              #39+(self.Components[i] as TTabSheet).Caption+#39+';');
  Stl.Add('  //GroupBox:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TGroupBox'
     then
      Stl.Add('  '+self.Components[i].Name+'.Caption:='+
              #39+(self.Components[i] as TGroupBox).Caption+#39+';');
  Stl.Add('  //Buttons:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TButton'
     then
     begin
      Stl.Add('  '+self.Components[i].Name+'.Caption:='+
              #39+(self.Components[i] as TButton).Caption+#39+';');
      Stl.Add('  '+self.Components[i].Name+'.Hint:='+
              #39+(self.Components[i] as TButton).Hint+#39+';');
     end;
  Stl.Add('  //BitButtons:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TBitBtn'
     then
     begin
      Stl.Add('  '+self.Components[i].Name+'.Caption:='+
              #39+(self.Components[i] as TBitBtn).Caption+#39+';');
      Stl.Add('  '+self.Components[i].Name+'.Hint:='+
              #39+(self.Components[i] as TBitBtn).Hint+#39+';');
     end;
  Stl.Add('  //CheckBox:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TCheckBox'
     then
     begin
      Stl.Add('  '+self.Components[i].Name+'.Caption:='+
              #39+(self.Components[i] as TCheckBox).Caption+#39+';');
      Stl.Add('  '+self.Components[i].Name+'.Hint:='+
              #39+(self.Components[i] as TCheckBox).Hint+#39+';');
     end;
  Stl.Add('  //Edits:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TEdit'
     then
      Stl.Add('  '+self.Components[i].Name+'.Hint:='+
              #39+(self.Components[i] as TEdit).Hint+#39+';');
  Stl.Add('  //ComboBox:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TComboBox'
     then
     begin
      Stl.Add('  '+self.Components[i].Name+'.Hint:='+
              #39+(self.Components[i] as TComboBox).Hint+#39+';');
      Stl.Add('  '+self.Components[i].Name+'.Items.Clear;');
      for j:=0 to (self.Components[i] as TComboBox).Items.Count-1 do
      Stl.Add('  '+self.Components[i].Name+'.Items.Add('+
              #39+(self.Components[i] as TComboBox).Items[j]+#39+');');
     end;
  Stl.Add('  //RadioGroup:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TRadioGroup'
     then
     begin
      Stl.Add('  '+self.Components[i].Name+'.Hint:='+
              #39+(self.Components[i] as TRadioGroup).Hint+#39+';');
      Stl.Add('  '+self.Components[i].Name+'.Items.Clear;');
      for j:=0 to (self.Components[i] as TRadioGroup).Items.Count-1 do
      Stl.Add('  '+self.Components[i].Name+'.Items.Add('+
              #39+(self.Components[i] as TRadioGroup).Items[j]+#39+');');
     end;
  Stl.Add('  //Memo:');
  for i:=0 to self.ComponentCount-1 do
    if self.Components[i].ClassName='TMemo'
     then
     begin
      Stl.Add('  '+self.Components[i].Name+'.Hint:='+
              #39+(self.Components[i] as TMemo).Hint+#39+';');
     end;
  Stl.Add('//*************************** Ende Komponenten-Definition ********************');

  Stl.SaveToFile(NormDirVz+'SPRACHE\'+fn+'.TXT');
  Stl.Free;
end;                                             {##}

//MD 25.10.2011 beginn
//Procedure aus Proben4.pas genommen und angepasst.
procedure PIperScannersuchen(Sender: TObject);
var st : string;
    nr,lfd,u : integer;
    Data     : ProbenType;
    Psatz    : PruefType;

    procedure StartPieingabe(st:astring; Ulfd:integer);
    var sn, sp : integer;
        jahr, mon, tag : word;
        Ansatz : AnalyseType;
        StartDat: TTag;

    begin
      if calls.CheckZugriffT(61)=false then exit;
      sn:=ProbPIVz.ReadStr(st);
      if sn>0
        then
          begin
            Application.ProcessMessages; // 06.05.2011
            LoadProbe(sn,Data);
            if data.Abgeschlossen=0
              then
                begin
                  sp:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PILfd,Ulfd));
                  GetPruefung(Data.PiDat,Data.PILfd,Ulfd,PSatz);
                  if PSatz.Status = 0
                    then
                       begin
                          if PSatz.Unterauftrag=1
                            then
                               begin
                                  if PSatz.UnterauftragWer>0
                                     then
                                        begin
                                          DecodeDate(Date,jahr,mon,tag);
                                          st:=Rights('0'+stri(tag),2)+'.'+Rights('0'+stri(mon),2)+'.'+
                                              Rights('0000'+stri(jahr),4);
                                          PSatz.VersDatum:= DatumVali(st);
                                          //Fertigstellungstermin setzen -> ergibts sich aus Versandtermin + 1 + Dauer der Analyse
                                          GetanalyseArt(Psatz.Analyseart,AnSatz);
                                          Startdat:= PSatz.VersDatum + AnSatz.DauerTage;
                                          //Den Fertigstellungstermin auf einen Wochentag setzen
                                          repeat
                                            StartDat:=StartDat+1;
                                          until DatumTest(DatumStri(StartDat)) in [1..5];
                                          Data.PruefAuftrag[Ulfd].TerminDat := StartDat;
                                          SaveProbe(sn,data);
                                          fSeek(fPruef,sp);
                                          fWrite(fPruef,PSatz);
                                        end
                                     else
                                       begin
                                         //kein Unterauftragnehmer zugeordnet
                                         ZurInfo(gx('5485:kein Unterauftragsnehmer zugeordnet!  '));
                                       end;
                               end
                            else
                               begin
                                 //keine Unterauftragsvergabe
                                 ZurInfo(gx('5484:keine Unterauftragsvergabe aktiviert!  '));
                               end;
                       end
                    else
                      begin
                        //schon Ergebnisse erfasst
                        ZurInfo(gx('5499:bereits analysewerte erfasst!'));
                      end;
                end
              else
                begin
                  //Probe schon abgeschlossen
                  ZurInfo(gx('5483:Probe bereits abgeschlossen!  '));
                end;
           end
        else
          begin
            ZurInfo(gx('5492:Probe schon archiviert!  '));
          end;
    end; //StartPIEingabe
{
    procedure StartPveingabe(st:string);
    var sn : integer;
        cxPV : astring;

    begin
      if calls.CheckZugriffT(66)=false then exit;
      sn:=PvProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      cxPV := 'PV';
      if sn>0
        then
          begin
            LoadPvProbe(sn,Data);
            SatzPvEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd);
          end
        else ZurInfo(sx1(gx('2687:Diese %1-Nummer existiert nicht!  '),cxPV)+cxPV+st);
    end; //StartPVEingabe

    procedure StartPbeingabe(st:string);
    var i,sn : integer;
        mj : TMonatJahr;
        cxPB : astring;
    begin
      if calls.CheckZugriffT(70)=false then exit;
      sn:=ProbPbVz.ReadStr(st);  // 10-stell. PB-Schlüssel
      cxPB := 'PB';
      if sn>0
        then
          begin
            LoadProbe(sn,Data);
            SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,0); // ab 26.05.05
          end
        else
          begin
            mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
            for i:=0 to 11 do      // max 1 Jahr rückwärts durchsuchen
              if ArchivExists(mj-i)
                then
                  begin
                    OpenArchiv(mj-i);
                    sn:=ArProbPbVz.ReadStr(st);
                    if sn>0
                      then
                        begin
                          LoadArProbe(sn,Data);
                          SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,mj-i);
                          exit;  // gefunden, Eingabe durchführen
                        end;
                  end;
            ZurInfo(sx1(gx('2688:Diese %1-Nummer existiert nicht!  '),cxPB)+cxPB+st);
          end;
    end; //StartPBEingabe
}
begin
  if CheckZugriffT(61)=false then exit;
  repeat
    st:='';
    st:=Strip(InputBox(gx('5486:Versanddatum per Scanner setzen'),gx('5487:Bitte die Beleg-Nr abscannen:'),''));
    if Length(st)>0
     then
     begin
      if Length(st)=13
        then Delete(st,1,1);
      if Length(st)=11
        then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
      if Length(st)=12
       then
        begin
          if Lefts(st,1)='2'  // Kennzeichen für PB
            then
              begin
                st:=Copy(st,2,10);
//               StartPbeingabe(st);
                 ZurInfo(gx('5488:Scannen einer Prüfberichtsnummer nicht erlaubt !'));
//                st:='';
              end
            else
          if Lefts(st,1)='1'  // Etikettendrucker gescannt
            then
              begin
                st:=Copy(st,2,10);
//                StartPieingabe(st,0);  // PI aufrufen
                 ZurInfo(gx('5489:Scannen einer Proben- ID- Nummer nicht erlaubt !'));
//                st:='';
              end
            else
          if Lefts(st,1)='3'  // PV-Etikettendrucker gescannt
            then
              begin
                st:=Copy(st,2,10);
//                StartPveingabe(st);  // PV aufrufen
                 ZurInfo(gx('5490:Scannen einer vorläufigen Probe nicht erlaubt !'));
                st:='';
              end
            else
          if Lefts(st,1)='8'  // Probenbegleitschein gescannt
            then
              begin
                nr:=Vali(Copy(st,2,4));  // 1=Kennziffer, 2-5=ScanDat, 6-9=lfdnr 10-11=ulfd
                lfd:=Vali(Copy(st,6,4));
                u:=Vali(Copy(st,10,2));  // lfd. Nummer im PI-Datensatz
                st:=GetPiKey(ScanDatumtoDatum(nr),lfd);    // umsetzen auf normalen Suchstring
                if (nr>0) and (lfd>0)
                  then
                    begin
                      StartPieingabe(st,u); // PI aufrufen

                    end;
//               st:='';
              end
            else ZurInfo(gx('2691:falsches Label gescannt !'));
        end
      else ZurInfo(gx('2692:falsches Label gescannt !'));
     end;
  until Length(st)=0;
end;
//MD 25.10.2011 Ende

//MD 18.10.2011 Beginn
procedure Unterauftragnehmer_ermitteln(var PSatz:PruefType; KundenNr: Integer; AnaArt: Integer);
var Knd: Kundentype;
    I: Integer;
    ASatz: AnalyseType;

begin
   GetKunde(KundenNr, Knd);
   for I := 1 to 10 do
      begin
        if knd.AnaUnterAuftr[I].ANummer > 0
          then
            begin
              if knd.AnaUnterAuftr[I].ANummer = Psatz.Analyseart
                then Psatz.UnterauftragWer := knd.AnaUnterAuftr[I].LNummer
            end;
      end;
   if PSatz.UnterauftragWer = 0
     then
        begin
          GetanalyseArt(AnaArt, ASatz);
          Psatz.UnterauftragWer := ASatz.StdUAuftrNehmer;
        end;
end;
//MD 18.10.2011 Ende

//MD 23.02.2012 Beginn
procedure PbWDMeldung(Pisnr,PBsnr,i: integer);
var PiSatz: Probentype;
    Drucker: TDru;
    kn, j, k: Integer;
    Kusatz: KundenType;
    AnSatz: AnalyseType;
    PrSatz: PruefType;
    bm: TBitmap;
    st: aString;
    b: boolean;
    stl: TStringList;
    GesamtOffen: Byte;                                                          //MD 17.04.2012
    GesamtStatus: Byte;                                                         //MD 17.04.2012
    WDStufe: Byte;                                                              //MD 17.04.2012
    Termin: TTag;                                                               //MD 18.03.2013
begin
  LoadProbe(Pisnr,PiSatz);
//vor dem Archivieren "Wenn/dann- Aktion" abfragen
//Ist eine WD-Stufe eingetragen
  if PISatz.PruefAuftrag[i].WennDannTabNr > 0 then
    begin
//gibt es eine höhere Wenn- Dann- Stufe
      j:= 1;
//      b:= False;
      repeat
       if (PiSatz.WennDannTab[j].WdGrp > PISatz.PruefAuftrag[i].WennDannTabNr) and (PiSatz.WennDannTab[j].Art > 0)
          then b:= True                                                         //höhere WD- Stufe gefunden
          else b:= False;                                                       //keine  höhere WD- Stufe
       j:= j + 1;
      until (b) or (j>20);                                                      //max 20 WD- Einträe möglich

//Für die WD-Stufe dieser PI wurde schon ein Druck ausgelöst
      if (b) and (PISatz.WDDruckStufe >= PISatz.PruefAuftrag[i].WennDannTabNr) then b:= false;

      j:=1;
      GesamtOffen  := 3;
      GesamtStatus := 0;
      while (b) and (j <= Maxpruefauftrag)  do
        begin
           if (PiSatz.PruefAuftrag[j].Art > 0) and
              (PISatz.PruefAuftrag[j].WennDannTabNr > 0) and
              (PISatz.PruefAuftrag[i].WennDannTabNr = PISatz.PruefAuftrag[j].WennDannTabNr)
              then
                begin
                  if PISatz.PruefAuftrag[j].PruefErgebnis = 0 then GesamtOffen:= 0;
                  if PISatz.PruefAuftrag[j].PruefErgebnis > GesamtStatus then GesamtStatus := PISatz.PruefAuftrag[j].PruefErgebnis;
                end;
           j:=j+1;
        end;

   //Steht das Ergenis einer Analysenart noch aus
      if (b) and (GesamtOffen = 0)then b:= false;
   //Ist das Ergebnis einer Analysenart der WD- Stufe rot
      if (b) and (GesamtStatus = 3) then b:= false;
   //Prüfbericht war schon einmal abgeschlossen -> bei Korrekturen keine erneute Bestellung
      if (b)
        then
          begin
            GetPruefung(PiSatz.PIDat,PiSatz.PILfd,i,PrSatz);
            if (PrSatz.PbKorrNr > 0) then b:= false;
          end;

      if b then
          begin
  //Ist Drucker bereit
            Drucker:= TDru.Create();
            Drucker.Reset(8);                                                   // Drucker 8 ist der Spezialdrucker für das Prüfberichtswesen
            Drucker.Titel:= gx('5631:Wenn/Dann- Meldung');
            Drucker.StartPage(1,0,0);
  //Hinweis drucken
            with Drucker do
              begin
                GetAnalyseArt(PiSatz.PruefAuftrag[i].Art, AnSatz);

                kn:=PiSatz.KundenNummer0;
                case PiSatz.PruefAuftrag[i].FuerKunde of
                 1 : kn:=PiSatz.KundenNummer1;
                 2 : kn:=PiSatz.KundenNummer2;
                end;
                //Barcode vom Probenbegleitschein drucken
                if Fix.FixData.BarcodePb=1
                 then
                    begin
                      st:=Rights('0000'+Stri(DatumToScanDatum(PiSatz.PiDat)),4)+
                          Rights('0000'+Stri(PiSatz.PiLfd),4)+
                          Rights('00'+Stri(i),2);

                      bm:=MakeBarcode('PK',st);
                      SetSchrift(25,0,0,'');
                      BildXY(3,2.2,bm,2.0);
                      BildXYalternativ(3,2.2,bm,2.0);  //zusätzlich ab 07.11.05
                      PrintXYreal(5,4.4,'7'+st);  // PK ist PI-ähnlich und Nr   //MD 28.09.2012
                      bm.Free;

                      //zweiter Barcode mit PI- Nummer
                      st:=GetPiKey(PISatz.PiDat,PISatz.PiLfd);
                      bm:=MakeBarcode('PI',st);
                      SetSchrift(25,0,0,'');
                      BildXY(70,2.2,bm,2.0);
                      BildXYalternativ(70,2.2,bm,2.0);  //zusätzlich ab 07.11.05
                      PrintXYreal(72,4.4,'1'+st);
                      bm.Free;
                    end;

                GetKunde(kn,KuSatz);
                setStyle(1,0,0);
                SetSchrift(50,0,255,'Arial');
                WDStufe:= PISatz.PruefAuftrag[i].WennDannTabNr;
                PrintXY(5,15,sx1(gx('5632:Für folgende Probe kann die nächste Wenn/Dann- Stufe (%1) ausgelöst werden:'), stri(WDStufe + 1)));
                SetSchrift(34,0,255,'Arial');
                PrintXY(5,41,gx('5633:Besteller des nächsten WD- Schritts:'));
                PrintXY(30,41,Strip(Zugriff.Kuerzel));
                PrintXY(5,35,gx('5634:auslösende Analysenart:'));
                PrintXY(20,35,strip(Ansatz.Oberbegriff));

                if PiSatz.PruefAuftrag[i].TerminDat > 0 then Termin:= PiSatz.PruefAuftrag[i].TerminDat   //MD 18.03.2013
                                                        else Termin:= PiSatz.TerminDat;                  //MD 18.03.2013

//MD 05.02.2013 Beginn
                IF (Ansatz.Nummer = 11018011) or (Ansatz.Nummer = 13037170)
                  then //gilt nur für PA- Projekt (11018011) oder GVO- Projekt (13037170)
                    begin
                       setStyle(1,0,0);
                       SetSchrift(50,0,255,'Arial');
                       PrintXY(30,55,gx('5692:Achtung, Projekt- Analyse!! Bitte W/D erst zum ') + DatumStri(Termin) + ' ' + gx('5693:auslösen')); //MD 18.03.2013
                       SetSchrift(34,0,255,'Arial');
                       setStyle(0,0,0);
                    end;
//MD 05.02.2013 Ende
                case GesamtStatus of
                  1: begin
                       PrintXY(40,35,gx('5635:Das Gesamtergebnis der Stufe ist grün'));
                     end;
                  2: begin
                       setStyle(1,1,0);
                       PrintXY(40,35,gx('5636:Das Gesamtergebnis der Stufe ist gelb'));
                       setStyle(0,0,0);
                       PrintXY(65,35,'<--------');
                       setStyle(1,0,0);
                       SetSchrift(50,0,255,'Arial');
                       PrintXY(30,50,gx('5637:Achtung, das Gesamtergebnis der Stufe ist gelb'));
                       SetSchrift(34,0,255,'Arial');
                       setStyle(1,-1,0);
                     end;
                end;

                PrintXY(5,25,gx('5638:Datum:'));
                PrintXY(20,25,Datum + '   ' + Timetostr(Now()));                //MD 18.03.2013
                PrintXY(5,27,gx('5639:PI- Nummer:'));
                PrintXY(20,27,cxPI+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd));
                PrintXY(5,29,gx('5640:Kundenkürzel:'));
                PrintXY(20,29,Strip(KuSatz.KKuerzel));
                PrintXY(5,31,gx('5641:Charge:'));
                PrintXY(20,31,Lefts(Strip(PiSatz.Charge1)+' '+Strip(PiSatz.Charge2),25));
                PrintXY(5,37,gx('5642:PB- Nummer:'));
                PrintXY(20,37,'PB'+GetPiKey(PiSatz.PruefAuftrag[i].PBDat,PiSatz.PruefAuftrag[i].PbLfd));
                PrintXY(5,33,gx('5643:PA- Nummer:'));
                PrintXY(20,33,'PA'+Stri(PiSatz.PruefAuftrag[i].PaNr));

                PrintXY(5,39,gx('5697:Termin:'));                               //MD 18.03.2013
                PrintXY(20,39,DatumStri(Termin));                               //MD 18.03.2013
                PrintXY(5,45,gx('5644:Probeninformation:'));
//                setStr(st,KuSatz.ProbeneingangNotizen,Sizeof(KuSatz.ProbeneingangNotizen));
                Stl:= TStringList.Create;
                GetStlFromBuffer(PiSatz.Infos,Sizeof(PiSatz.Infos),Stl);
                if Stl.Count > 0
                  then
                    begin
                      for k := 0 to Stl.Count -1 do PrintXY(5,46+k,stl[k]);
                    end
                  else PrintXY(5,46,'- / -');
                STL.Free;
                PrintNewPage;
//                Drucker.Preview;
                Drucker.Print;
                Drucker.Free;
                PiSatz.WDDruckStufe:= WDStufe;                                  //MD 17.04.2012
                SaveProbe(PiSNr,PiSatz);                                        //MD 17.04.2012
              end;
          end;
    end;
end;
//MD 23.02.2012 Ende

//MD 20.03.2012 Beginn
Procedure GetBestGrenzen(AnalyseNr: Integer; var Psatz: Prueftype; Ueberschreiben: Boolean);
var i: Integer;
	AnSatz: AnalyseType;
    ParaFix: ParaFixType;
Begin
	GetAnalyseArt(AnalyseNr,Ansatz);
  for I := 1 to AnSatz.AnzahlWerte do
    begin
      if (PSatz.Messwert[i].Eingetragen <= 1) and ((PSatz.BestGrenzen[i].Eingetragen <> 27) or Ueberschreiben) then
         begin
           if AnSatz.Teil[i].FixListeNr > 0 then
           	 begin
               GetParaFix(AnSatz.Teil[i].FixListeNr,PSatz.Messwert[i].FixListItem,ParaFix);
               if Parafix.Methode > 0
                then
                  begin
                    PSatz.BestGrenzen[i].MinWertGruen := Parafix.Vorgaben.MinWertGruen;
                    PSatz.BestGrenzen[i].MaxWertGruen := Parafix.Vorgaben.MaxWertGruen;
                    PSatz.BestGrenzen[i].MinWertGelb := Parafix.Vorgaben.MinWertGelb;
                    PSatz.BestGrenzen[i].MaxWertGelb := Parafix.Vorgaben.MaxWertGelb;
                    PSatz.BestGrenzen[i].MaxWertNn := Parafix.Vorgaben.MaxWertNn;
                    PSatz.BestGrenzen[i].MaxWertNb := Parafix.Vorgaben.MaxWertNb;
                    PSatz.BestGrenzen[i].Einheit := Parafix.Vorgaben.Einheit;
                    PSatz.BestGrenzen[i].dp := Parafix.Vorgaben.dp;
                    Psatz.BestGrenzen[i].Eingetragen := 27;                          //Flagge für eingetragen
                 end
                else
                  begin
                  //Wenn die Methode in den Parameterliste nicht eingetragen ist, dann die Werte aus der Analysenart nehmen
                    PSatz.BestGrenzen[i].MinWertGruen := AnSatz.Teil[i].MinWertGruenV;
                    PSatz.BestGrenzen[i].MaxWertGruen := AnSatz.Teil[i].MaxWertGruenV;
                    PSatz.BestGrenzen[i].MinWertGelb := AnSatz.Teil[i].MinWertGelbV;
                    PSatz.BestGrenzen[i].MaxWertGelb := AnSatz.Teil[i].MaxWertGelbV;
                    PSatz.BestGrenzen[i].MaxWertNn := AnSatz.Teil[i].MaxWertNnV;
                    PSatz.BestGrenzen[i].MaxWertNb := AnSatz.Teil[i].MaxWertNbV;
                    PSatz.BestGrenzen[i].Einheit := AnSatz.Teil[i].EinheitV;
                    PSatz.BestGrenzen[i].dp := AnSatz.Teil[i].dpV;
                    Psatz.BestGrenzen[i].Eingetragen := 27;                          //Flagge für eingetragen
                 end;
             end
           else
           	 begin
               PSatz.BestGrenzen[i].MinWertGruen := AnSatz.Teil[i].MinWertGruenV;
               PSatz.BestGrenzen[i].MaxWertGruen := AnSatz.Teil[i].MaxWertGruenV;
               PSatz.BestGrenzen[i].MinWertGelb := AnSatz.Teil[i].MinWertGelbV;
               PSatz.BestGrenzen[i].MaxWertGelb := AnSatz.Teil[i].MaxWertGelbV;
               PSatz.BestGrenzen[i].MaxWertNn := AnSatz.Teil[i].MaxWertNnV;
               PSatz.BestGrenzen[i].MaxWertNb := AnSatz.Teil[i].MaxWertNbV;
               PSatz.BestGrenzen[i].Einheit := AnSatz.Teil[i].EinheitV;
               PSatz.BestGrenzen[i].dp := AnSatz.Teil[i].dpV;
               Psatz.BestGrenzen[i].Eingetragen := 27;                          //Flagge für eingetragen
             end;
         end;
    end;
End;
//MD 20.03.2012 Ende


//XF 10.02.2015
procedure MasterTrace(st:astring);                                              //XF 10.02.2015
var hd : integer;
    MySettings : TFormatSettings;
begin
  //
  GetLocaleFormatSettings(GetUserDefaultLCID, MySettings);
  MySettings.ShortDateFormat := 'dd.mm.yyyy';
  //
  st:=st+#13#10;
  repeat
    hd:=FileOpen(NormDirVz+'MASTER_TRACE.LOG',fmOpenReadWrite or fmShareDenyWrite);
    if hd<=0
      then
        begin
          hd:=FileCreate(NormDirVz+'MASTER_TRACE.LOG');
          FileClose(hd);
          hd:=0;
        end;
  until hd>0;
  FileSeek(hd,0,2);
  st:=DateTimeToStr(Now, MySettings)+' '+st;
  FileWrite(hd,st[1],Length(st));
  FileClose(hd);
end;
//XF 10.02.2015

function GetSpecialFolder(hWindow: HWND; Folder: Integer): String;
var
  pMalloc: IMalloc;
  pidl: PItemIDList;
  Path: PChar;
begin
  // get IMalloc interface pointer
  if (SHGetMalloc(pMalloc) <> S_OK) then
  begin
    MessageBox(hWindow, 'Couldn''t get pointer to IMalloc interface.',
               'SHGetMalloc(pMalloc)', 16);
    Exit;
  end;

  try
    SHGetSpecialFolderLocation(hWindow, Folder, pidl);
    try
      GetMem(Path, MAX_PATH);
      SHGetPathFromIDList(pidl, Path);
      Result := Path;
    finally
      FreeMem(Path);
    end;
  finally
    pMalloc.Free(pidl);
  end;
end;

function GetUserDocumentFolder:string;
begin
  result := GetSpecialFolder(0,CSIDL_PERSONAL);
end;



//XF 29.09.2016 Beginn
procedure AuditTracePSatz(PrSatz : PruefType);
var hd, I : integer;
    st, sh, trenn, nameLog :astring;
    MySettings : TFormatSettings;
begin
  //if ((pcnr <> 72) and (pcnr <> 101)) then exit;
  //if (Zugriff.Nummer = 995) then exit;
  if PrSatz.PiDat <=0 then exit;
  //
  GetLocaleFormatSettings(GetUserDefaultLCID, MySettings);
  MySettings.ShortDateFormat := 'dd.mm.yyyy';
  //
  trenn := '#'+#254+'#';
  st:=DateTimeToStr(Now, MySettings) + trenn + 'PRUEF';
  nameLog := 'AUDITLOG\AUDIT' +
             COPY(st,7,4) + COPY(st,4,2) + COPY(st,1,2) +
             'PC' + stri(pcnr) +
             'Z' + stri(Zugriff.Nummer);
  //
  try
    With PrSatz do
    begin
      st:=st+ trenn + DatumStri(PiDat);
      st:=st+ trenn + Stri(PiLfd);
      st:=st+ trenn + Stri(ULfd);
      st:=st+ trenn + DatumStri(PbDat);
      st:=st+ trenn + Stri(PbLfd);
      st:=st+ trenn + Stri(PbKorrNr);
      st:=st+ trenn + Stri(PaNr);
      st:=st+ trenn + Stri(Analyseart);
      st:=st+ trenn + Stri(UnterschriftNr);
      st:=st+ trenn + Stri(Status);
      st:=st+ trenn + Stri(GesamtErgebnis);
      st:=st+ trenn + Stri(Akkreditiert);
      st:=st+ trenn + Stri(Unterauftrag);
      st:=st+ trenn + Stri(UnterauftragWer);
      st:=st+ trenn + Stri(Beginn.Wer);
      st:=st+ trenn + DatumStri(Beginn.Dat);
      st:=st+ trenn + ZeitStri(Beginn.Zeit);
      st:=st+ trenn + Stri(Ende.Wer);
      st:=st+ trenn + DatumStri(Ende.Dat);
      st:=st+ trenn + ZeitStri(Ende.Zeit);
      GetStr(sh, Beurteilung, SizeOf(Beurteilung));
      st:=st+ trenn + sh;
      st:=st+ trenn + DatumStri(AbschlussDat);
      st:=st+ trenn + Stri(ErfassKz);
      GetStr(sh, KundenAuftrag, SizeOf(KundenAuftrag));
      st:=st+ trenn + sh;
      st:=st+ trenn + DatumStri(VersDatum);
      st:=st+ trenn + Stri(ErgebnisTextNrArr[1]);
      st:=st+ trenn + Stri(ErgebnisTextNrArr[2]);
      st:=st+ trenn + Stri(ErgebnisTextNrArr[3]);
      st:=st+ trenn + Stri(ErgebnisTextNrArr[4]);
      st:=st+ trenn + Stri(ErgebnisTextNrArr[5]);
      GetStr(sh, Historie, SizeOf(Historie));
      st:=st+ trenn + sh;
      st:=st+ trenn + stri(PBGenehmigung.Genehmigt);
      st:=st+ trenn + stri(PBGenehmigung.Wer);
      st:=st+ trenn + DatumStri(PBGenehmigung.Dat);
      st:=st+ trenn + ZeitStri(PBGenehmigung.Zeit);
      st:=st+ trenn + stri(PiInLabor.Status);
      st:=st+ trenn + stri(PiInLabor.WerIn);
      st:=st+ trenn + DatumStri(PiInLabor.DatIn);
      st:=st+ trenn + ZeitStri(PiInLabor.ZeitIn);
      st:=st+ trenn + stri(PiInLabor.WerAus);
      st:=st+ trenn + DatumStri(PiInLabor.DatAus);
      st:=st+ trenn + ZeitStri(PiInLabor.ZeitAus);
      //
      for I := 1 to MaxPruefItems do
      begin
        st:=st+ trenn + '[AW' + Stri(I) + ']';
        st:=st+ trenn + Stri(Messwert[I].Eingetragen);
        st:=st+ trenn + Stri(Messwert[I].Ergebnis);
        st:=st+ trenn + Stri(Messwert[I].FixListItem);
        st:=st+ trenn + Stri(Messwert[I].VarListItem);
        st:=st+ trenn + Stri(Messwert[I].WerListItem);
        st:=st+ trenn + Rdms(Messwert[I].Wert);
        st:=st+ trenn + Stri(Messwert[I].EnAltMeth);
        st:=st+ trenn + '[MW' + Stri(I) + ']';
        st:=st+ trenn + Rdms(BestGrenzen[I].MinWertGruen);
        st:=st+ trenn + Rdms(BestGrenzen[I].MaxWertGruen);
        st:=st+ trenn + Rdms(BestGrenzen[I].MinWertGelb);
        st:=st+ trenn + Rdms(BestGrenzen[I].MaxWertGelb);
        st:=st+ trenn + Rdms(BestGrenzen[I].MaxWertNn);
        st:=st+ trenn + Rdms(BestGrenzen[I].MaxWertNb);
        GetStr(sh, BestGrenzen[I].Einheit, SizeOf(BestGrenzen[I].Einheit));
        st:=st+ trenn + sh;
        st:=st+ trenn + Stri(BestGrenzen[I].dp);
        st:=st+ trenn + Stri(BestGrenzen[I].Eingetragen);
      end;
      //
    end;
    st:=st+#13#10;
  except
    hd:=-1;
  end;
  //
  hd:=FileOpen(NormDirVz+nameLog {},fmOpenReadWrite or fmShareDenyWrite);
  if hd<=0 then
  begin
    try
      hd:=FileCreate(NormDirVz+nameLog {});
      FileClose(hd);
      hd:=FileOpen(NormDirVz+nameLog {},fmOpenReadWrite or fmShareDenyWrite);
    except
      hd:=-1;
    end;
  end;
  if hd>0 then
  begin
    FileSeek(hd,0,2);
    FileWrite(hd,st[1],Length(st));
    FileClose(hd);
  end;
end;

procedure AuditTraceProbe(PSatz : ProbenType);
var hd, I : integer;
    st, sh, trenn, nameLog :astring;
    MySettings: TFormatSettings;
begin
  //if ((pcnr <> 72) and (pcnr <> 101)) then exit;
  //if (Zugriff.Nummer = 995) then exit;
  if PSatz.PiDat <=0 then exit;
  //
  GetLocaleFormatSettings(GetUserDefaultLCID, MySettings);
  MySettings.ShortDateFormat := 'dd.mm.yyyy';
  //
  trenn := '#'+#254+'#';
  st:=DateTimeToStr(Now, MySettings) + trenn + 'PROBE';
  nameLog := 'AUDITLOG\AUDIT' +
             COPY(st,7,4) + COPY(st,4,2) + COPY(st,1,2) +
             'PC' + stri(pcnr) +
             'Z' + stri(Zugriff.Nummer);
  //
  try
    With PSatz do
    begin
      st:=st+ trenn + DatumStri(PiDat);
      st:=st+ trenn + Stri(PiLfd);
      st:=st+ trenn + Stri(KundenNummer0);
      st:=st+ trenn + Stri(KundenNummer1);
      st:=st+ trenn + Stri(KundenNummer2);
      st:=st+ trenn + Stri(KopieNr);
      GetStr(sh, StrukturKey, SizeOf(StrukturKey));
      st:=st+ trenn + sh;
      st:=st+ trenn + Stri(Abgeschlossen);
      st:=st+ trenn + Stri(Gesamtergebnis);
      st:=st+ trenn + Stri(VorlaeufigKz);
      st:=st+ trenn + DatumStri(PVDat);
      st:=st+ trenn + Stri(PVLfd);
      st:=st+ trenn + Stri(WDDruckStufe);
      st:=st+ trenn + Stri(PBSprache);
      for I := 1 to MaxPruefAuftrag do
      begin
        st:=st+ trenn + '[AG' + Stri(I) + ']';
        st:=st+ trenn + Stri(PruefAuftrag[I].Art);
        st:=st+ trenn + Stri(PruefAuftrag[I].PaNr);
        st:=st+ trenn + DatumStri(PruefAuftrag[I].PBDat);
        st:=st+ trenn + Stri(PruefAuftrag[I].PBLfd);
        st:=st+ trenn + Stri(PruefAuftrag[I].ULfd);
        st:=st+ trenn + Stri(PruefAuftrag[I].Status);
        st:=st+ trenn + Stri(PruefAuftrag[I].PruefErgebnis);
        st:=st+ trenn + Stri(PruefAuftrag[I].Abgesendet);
        st:=st+ trenn + Stri(PruefAuftrag[I].FibuAusgegeben_);
        st:=st+ trenn + Stri(PruefAuftrag[I].FuerKunde);
        st:=st+ trenn + Stri(PruefAuftrag[I].NachuntersuchNr);
        st:=st+ trenn + Stri(PruefAuftrag[I].WennDannTabNr);
        st:=st+ trenn + DatumStri(PruefAuftrag[I].TerminDat);
        st:=st+ trenn + ZeitStri(PruefAuftrag[I].TerminZeit);
        st:=st+ trenn + Stri(PruefAuftrag[I].TempSnr);
        st:=st+ trenn + Stri(PruefAuftrag[I].ABSent);
        st:=st+ trenn + Stri(PruefAuftrag[I].StatusLabor);
      end;
      st:=st+ trenn + Stri(ErfassKz);
      st:=st+ trenn + DatumStri(ProbenEingang);
      st:=st+ trenn + DatumStri(VerfallDat);
      st:=st+ trenn + Stri(EingangPer);
      st:=st+ trenn + Stri(Verpackung);
      GetStr(sh, Anzahl, SizeOf(Anzahl));
      st:=st+ trenn + sh;
      GetStr(sh, Temperatur, SizeOf(Temperatur));
      st:=st+ trenn + sh;
      st:=st+ trenn + Stri(Sicherung);
      GetStr(sh, Sichtpruefung, SizeOf(Sichtpruefung));
      st:=st+ trenn + sh;
      GetStr(sh, Infos, SizeOf(Infos));
      st:=st+ trenn + sh;
      GetStr(sh, Produkt, SizeOf(Produkt));
      st:=st+ trenn + sh;
      GetStr(sh, Charge1, SizeOf(Charge1));
      st:=st+ trenn + sh;
      GetStr(sh, Charge2, SizeOf(Charge2));
      st:=st+ trenn + sh;
      GetStr(sh, Probenentnahme, SizeOf(Probenentnahme));
      st:=st+ trenn + sh;
      st:=st+ trenn + DatumStri(TerminDat);
      st:=st+ trenn + ZeitStri(TerminZeit);
      GetStr(sh, IntFirma, SizeOf(IntFirma));
      st:=st+ trenn + sh;
      GetStr(sh, IntLandKz, SizeOf(IntLandKz));
      st:=st+ trenn + sh;
      st:=st+ trenn + Stri(LagerraumKz);
      GetStr(sh, HerkunftslandKz, SizeOf(HerkunftslandKz));
      st:=st+ trenn + sh;
      GetStr(sh, IntKopierGrund, SizeOf(IntKopierGrund));
      st:=st+ trenn + sh;
      for I := 1 to 10 do
      begin
        st:=st+ trenn + '[NU' + Stri(I) + ']';
        st:=st+ trenn + DatumStri(NachuntersuchTab[I].NachAm);
        st:=st+ trenn + DatumStri(NachuntersuchTab[I].TerminDat);
        st:=st+ trenn + ZeitStri(NachuntersuchTab[I].TerminZeit);
        st:=st+ trenn + Stri(NachuntersuchTab[I].NachWer);
      end;
      for I := 1 to 20 do
      begin
        st:=st+ trenn + '[WD' + Stri(I) + ']';
        st:=st+ trenn + Stri(WennDannTab[I].Art);
        st:=st+ trenn + Stri(WennDannTab[I].WdWer);
        st:=st+ trenn + Stri(WennDannTab[I].WdGrp);
        st:=st+ trenn + DatumStri(WennDannTab[I].WdDat);
        st:=st+ trenn + DatumStri(WennDannTab[I].TerminDat);
        st:=st+ trenn + ZeitStri(WennDannTab[I].TerminZeit);
      end;
      GetStr(sh, PaBemerkung, SizeOf(PaBemerkung));
      st:=st+ trenn + sh;
      GetStr(sh, Siegelnummer, SizeOf(Siegelnummer));
      st:=st+ trenn + sh;
      st:=st+ trenn + Stri(ProbLagerZeit);
      GetStr(sh, Historie, SizeOf(Historie));
      st:=st+ trenn + sh;
      st:=st+ trenn + Stri(DruckKz);
      st:=st+ trenn + Stri(SPBVers);
      GetStr(sh, SPB_PAs, SizeOf(SPB_PAs));
      st:=st+ trenn + sh;
      st:=st+ trenn + DatumStri(SPB_Dat);
      GetStr(sh, SPB_Beurteilung, SizeOf(SPB_Beurteilung));
      st:=st+ trenn + sh;
      st:=st+ trenn + Stri(OnHold);
      st:=st+ trenn + Stri(Nachmuster);
      GetStr(sh, VersenderLandKz, SizeOf(VersenderLandKz));
      st:=st+ trenn + sh;
      //
    end;
    st:=st+#13#10;
  except
    hd:=-1;
  end;
  //
  hd:=FileOpen(NormDirVz+nameLog {},fmOpenReadWrite or fmShareDenyWrite);
  if hd<=0 then
  begin
    try
      hd:=FileCreate(NormDirVz+nameLog {});
      FileClose(hd);
      hd:=FileOpen(NormDirVz+nameLog {}, fmOpenReadWrite or fmShareDenyWrite);
    except
      hd:=-1;
    end;
  end;
  if hd>0 then
  begin
    FileSeek(hd,0,2);
    FileWrite(hd,st[1],Length(st));
    FileClose(hd);
  end;
end;
//XF 29.09.2016 Ende

//XF 27.01.2017 Beginn. PB Datei log
function LogExportPB2Web(PrSatz : PruefType; KundNr : integer):string;
var hd, I : integer;
    st, sh, trenn, nameLog :astring;
    MySettings : TFormatSettings;
begin
  //if ((pcnr <> 72) and (pcnr <> 101)) then exit;
  //if (Zugriff.Nummer = 995) then exit;
  if PrSatz.PiDat <= 0 then
  begin
    LadisMessage('Export-Abbruch in "LogExportPB2Web" -> PrSatz.PiDat <= 0'+#13#10+'Es werden keine Daten für das Portal vorbereitet!', mtWarning);
    exit;
  end;
  if PrSatz.PbDat <= 0 then
  begin
    LadisMessage('Export-Abbruch in "LogExportPB2Web" -> PrSatz.PbDat <= 0'+#13#10+'Es werden keine Daten für das Portal vorbereitet!', mtWarning);
    exit;
  end;
  //

  GetLocaleFormatSettings(GetUserDefaultLCID, MySettings);
  MySettings.ShortDateFormat := 'dd.mm.yyyy';
  //
  trenn := '#'+#254+'#';
  st := DateTimeToStr(Now, MySettings) + trenn + 'PB2WEB';
  nameLog := 'AUDITPBS\2WEB-PB' + GetPiKey(PrSatz.PBDat, PrSatz.PBLfd) + '.TXT';
  //
  st := st+ trenn + GetPiKey(PrSatz.PBDat, PrSatz.PBLfd);
  st := st+ trenn + Stri(PrSatz.PbKorrNr);
  st := st+ trenn + Stri(PrSatz.PaNr);
  st := st+ trenn + GetPiKey(PrSatz.PiDat, PrSatz.PiLfd);
  st := st+ trenn + Stri(PrSatz.ULfd);
  st := st+ trenn + Stri(PrSatz.Analyseart);
  st := st+ trenn + Stri(KundNr);
  st := st+ trenn + Stri(PrSatz.UnterschriftNr);
  st := st+ trenn + Stri(Zugriff.Nummer);
  //
  hd:=FileCreate(NormDirVz+nameLog {});
  if hd<=0 then
  begin
    try
      FileClose(hd);
      hd:=FileOpen(NormDirVz+nameLog {},fmOpenReadWrite or fmShareDenyWrite);
    except
      hd:=-1;
      LadisMessage('"LogExportPB2Web" -> Daten können nicht für das Portal bereitgestellt werden!', mtWarning);
    end;
  end;
  if hd>0 then
  begin
    try
      FileSeek(hd,0,2);
      FileWrite(hd,st[1],Length(st));
      FileClose(hd);
    except
      on E : Exception do
        LadisMessage('"LogExportPB2Web" -> ' + E.Message, mtWarning);
    end;
//    LadisMessage('"LogExportPB2Web" -> Daten für das Portal bereitgestellt! ' + NormDirVz+nameLog , mtWarning);
  end;
  result := nameLog;
end;
//XF 27.01.2017 Ende


//XF 09.02.2015 Beginn
Procedure ListOutNetPcFile;
var
  i, fh, control : Integer;
  fn : string;
  pgm : string;
  outFile, belegtFrei : string;
  PCListe : array [1..MaxNetPCs] of PCListeType;
begin
  control := 0;
  fn:=Ups(Strip(NetDirVz+NetPcFile));
  if (FileExists(fn)=false) then
    begin
      WinClr('Listing NetPc File');
      WinSet(sx1(gx('5:Die Datei %1 exisitiert nicht.'),fn));
      WinShowIcon(3,5,control);
      exit;
    end;
  fh:=FileOpen(fn,fmOpenRead or fmShareDenyNone);  // ohne Exclusiv
  FileSeek(fh,0,0);
  i:=FileRead(fh,PCListe,SizeOf(PCListe));
  if i<SizeOf(PCListe) then
    begin
      WinClr('Listing NetPc File');
      WinSet(sx1(gx('5:Die Datei %1 ist leer.'),fn));
      WinShowIcon(3,5,control);
      exit;
    end;
  FileClose(fh);
  //
  outFile := 'NETPCFILE.TXT';
  if FileExists(OrigDirVz+outFile) then DeleteFile(OrigDirVz+outFile);
  //
  for i:=1 to MaxNetPCs do
  begin
    // 0=LaDis, 1=LaFaktu, 2=LaBest
    pgm := 'LaDIS';
    if PCListe[i].PrgKennung = 1 then pgm := 'LaFaktu';
    if PCListe[i].PrgKennung = 2 then pgm := 'LaBest';
    if PCListe[i].belegt = 1 then belegtFrei:='BELEGT' else belegtFrei:='FREI';

    TraceOut(outFile, Stri(i)+#09+belegtFrei+#09+Ups(Strip(PCListe[i].Name))+#09+Strip(PCListe[i].Mitarb)+#09+pgm);
  end;
  WinClr('Listing NetPc File');
  WinSet('Die Ergebnisliste können Sie in «NETPCFILE.TXT» Datei finden');
  WinShowIcon(3,5,control);
end;
//XF 09.02.2015 Ende

//XF 06.02.2015 Beginn
Procedure KundenUmbau;
  var i, fh : Integer;
      sz : Integer;
  	fs, fn: TFilestream;
      KuSatz, KuSatz_alt : KundenType;
  begin
   	fs:=TFilestream.Create(NormDirVz+'KUNDEN.DES',fmOpenReadWrite or fmShareDenyNone);
    sz := sizeof(KundenType);
    fh:= FileCreate(NormDirVz+'KUNDEN_N.DES');
    fileclose(fh);
    if fh > 0
      then
        begin
          fn:=TFilestream.Create(NormDirVz+'KUNDEN_N.DES',fmOpenReadWrite or fmShareDenyNone);
          fn.Size:= 0;
          //
          sz := sizeof(KundenType);
          sz := (fs.Size div sz);
          //
          for i := 0 to (sz-1) do
            begin
              fs.Position:= i * sizeof(KuSatz_alt);
              fs.Read(KuSatz_alt,sizeof(KuSatz_alt));
              EntschluesselnBuf(KuSatz_alt, SizeOf(KuSatz_alt));
              clear(KuSatz,SizeOf(KuSatz));
              move(KuSatz_alt,KuSatz,SizeOf(KuSatz_alt));
              //
              trace('Kunden: '+Stri(KuSatz.Nummer)+' - '+KuSatz.Firma);
              if (KuSatz.Nummer=23314) then
                begin
                  trace('+++: '+Stri(KuSatz.Nummer)+' - '+KuSatz.KKuerzel);
                  if (Trim(KuSatz.Firma)<>'Dextro Energy GmbH & Co. KG')
                    then KuSatz.Nummer:=23350;
                end;
              //
              VerschluesselnBuf(KuSatz, SizeOf(KuSatz));
              fn.Position := i * SizeOf(KuSatz);
              fn.Write(KuSatz,Sizeof(KuSatz));
            end;
          fn.Free;
        end;
    fs.Free;
    //RenameFile(NormDirVz+'KUNDEN.DES', NormDirVz+'ALT_KUNDEN.DES');
    //RenameFile(NormDirVz+'KUNDEN_N.DES', NormDirVz+'KUNDEN.DES');
  end;
//XF 06.02.2015 Ende

//MD 29.03.2012 Beginn
procedure KundenReorganisieren;
var j,h,m,z, i : integer;
    anz : array [1..20] of integer;
    Info : TInfoTextanzeige;
    KuSatz  : KundenType;
    Stl : TStringlist;
begin
  Clear(anz,SizeOf(anz));
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.ObenText.Caption:=gx('847:Die Datenverzeichnisse werden neu aufgebaut.');
  Info.SetMax(fFileSize(fKunden) div 128,gx('848:Auf keinen Fall abbrechen !'));

  if NetLock(fKunden,-1,0)
  then
  begin
    try
      KundenNrVz.Init;
      KundenSuVz.Init;
      KundenNaVz.Init;
      KundenFiVz.Init;
      KundenNrVz.Lock;
      KundenSuVz.Lock;
      KundenNaVz.Lock;
      KundenFiVz.Lock;
      Stl:=TStringlist.Create;
      j:=fFileSize(fKunden);
      z:=0;
      for h:=1 to j-1 do
        begin
          if (h and $7f)=$7f then Info.Up;
          fSeek(fKunden,h);
          fRead(fKunden,KuSatz);
          if (KuSatz.Nummer>0) and (KuSatz.Nummer<=99999999)
            then
              begin
                z:=z+1;
                if z<h
                  then
                    begin
                      fSeek(fKunden,z);
                      fWrite(fKunden,KuSatz);
                    end;
                KundenNrVz.InsertIntTemp(KuSatz.Nummer,z);
                KundenSuVz.InsertStrTemp(KuSatz.KKuerzel,z);
                KundenFiVz.InsertStrTemp(KuSatz.Firma,z);
                for m:=1 to 10 do
                  if Length(Strip(KuSatz.Ansprechpartner[m].Name))>0
                    then KundenNaVz.InsertStrTemp(KuSatz.Ansprechpartner[m].Name,z);
              end;
        end;
      if z<j-1 then ftruncate(fKunden,z+1);  // Rest der Datei abschneiden
      Stl.Free;
      Clear(KuSatz,SizeOf(KuSatz));
      fSeek(fKunden,0);
      fWrite(fKunden,KuSatz);
      KundenNrVz.Save;
      KundenSuVz.Save;
      KundenNaVz.Save;
      KundenFiVz.Save;
      KundenNrVz.Unlock;
      KundenSuVz.Unlock;
      KundenNaVz.Unlock;
      KundenFiVz.Unlock;
      anz[3]:=z;
    finally
      NetUnlock(fKunden,-1,0);
    end;
  end;

  Info.Close;

  WinClr(gx('851:Indexdateien neu angelegt.'));
  WinSet(gx('852:Die Verzeichnisse sind neu aufgebaut worden.'));
  WinSet(gx('853:Folgende Datenmengen sind zur Zeit vorhanden:'));
  WinSet(stri(anz[3])+gx('854: Kunden'));
  WinShowIcon(0,1,i);

end;

//MD 27.09.2012 Beginn
Procedure OpenMailWindow(Handle: THandle; Adress: astring; subject: astring; Body: astring);
{ Es wird wie bei "mailto" üblich ein Mailfenster mit dem Standard- Mailprogramm geöffnet.

  "Handle" ist Pointer auf ein (offenes) Fenster des Programms und muss
  initialisiert sein (nicht "null")

  "Adress" enthält die eMail- Adresse(n) in korrekter eMail- Schreibweise, also
  "xxx@yyy.dd; aaa@bbb.cc;...". Diese Variable darf nicht leer sein

  "Subject" ist die Betreffzeile (darf auch leer sein)

  "Body" ist der eMail- Text.  Für Zeilenumbrüche im Body verwendet man "%0D%0A"
  (Wichtig: nicht wie in Delphi üblich #13#10 !!! ).

  Es können leider keine Attachments verwendet werden.

  Wenn "Body" leer ist, wird die im Mailprogramm (Outlook) hinterlegte Signatur verwendet
}
var param: string;
begin
  Param := 'mailto:' + Adress + '?subject=' + Subject + '&Body=' + Body;
  ShellExecute(Handle, 'open', PChar(Param), nil, nil, SW_SHOWNORMAL);
end; {OpenMailWindow}
//MD 27.09.2012 Ende

function SendEMailMAPI(Handle: THandle; Mail: TStrings):Cardinal;
type
  TAttachAccessArray = array [0..0] of TMapiFileDesc;
  PAttachAccessArray = ^TAttachAccessArray;
var
  MapiMessage:TMapiMessage;
  Receip: array of TMapiRecipDesc;
  Attachments: PAttachAccessArray;
  AttachCount: Integer;
  s,FileName: Ansistring;
  dwRet: Cardinal;
//  MAPI_Session: LPLHandle;
  MAPI_Session: NativeUInt;
  WndList: Pointer;
  sError : string;
  I : Integer;
  mAdresseVorhanden : Boolean;
begin
  Result := MAPI_E_USER_ABORT;
  mAdresseVorhanden := false;
  dwRet:=MapiLogon(Handle, PAnsiChar(''), PAnsiChar(''),
                   MAPI_LOGON_UI or MAPI_NEW_SESSION,0, @MAPI_Session);

  if(dwRet <> SUCCESS_SUCCESS)then
  begin
     MessageBox(Handle,
                PChar('Error while trying to send email'),
                PChar('Error'),
                MB_ICONERROR or MB_OK);
    exit;
  end;

  try
    FillChar(MapiMessage, SizeOf(MapiMessage), #0);
    Attachments := nil;
    i := 1;
    s := '';
//    while Pos(Format('to%.2d',[i]), Mail.Text) > 0  do
    while Trim(Mail.Values[Format('to%.2d',[i])]) <> '' do
    begin
      SetLength(Receip, Length(Receip)+1);
      FillChar(Receip[Length(Receip)-1], SizeOf(Receip),#0);
      Receip[Length(Receip)-1].ulReserved := 0;
      Receip[Length(Receip)-1].ulRecipClass := MAPI_TO;
      if Trim(Mail.Values[Format('name%.2d',[i])]) <> '' then
        Receip[Length(Receip)-1].lpszName := StrNew(PAnsiChar(AnsiString(Mail.Values[Format('name%.2d',[i])])))
      else
        Receip[Length(Receip)-1].lpszName := StrNew(PAnsiChar(AnsiString(Mail.Values[Format('to%.2d',[i])])));
      Receip[Length(Receip)-1].ulEIDSize := 0;
      Receip[Length(Receip)-1].lpEntryID := nil;
//      Receip[Length(Receip)-1].lpszAddress := StrNew(PAnsiChar(AnsiString('SMTP:' + Mail.Values[Format('to%.2d',[i])])));
      Receip[Length(Receip)-1].lpszAddress := StrNew(PAnsiChar(AnsiString('mailto:' + Mail.Values[Format('to%.2d',[i])])));
      Inc(i);
      mAdresseVorhanden := true;
    end;

    if not mAdresseVorhanden then
      raise Exception.Create('Keine Empfänger-Emailadresse gefunden');
    MapiMessage.nRecipCount := Length(Receip);
    MapiMessage.lpRecips := @Receip[0];
    AttachCount := 0;

    for i := 0 to MaxInt do
    begin
      if Mail.Values[Format('attachment%.2d',[i+1])] = ''then
        break;
      Inc(AttachCount);
    end;

    if AttachCount > 0 then
    begin
      GetMem(Attachments,SizeOf(TMapiFileDesc) * AttachCount);
      for i := 0 to AttachCount - 1 do
      begin
        FileName := Mail.Values[Format('attachment%.2d',[i+1])];
        Attachments[i].ulReserved := 0;
        Attachments[i].flFlags := 0;
        Attachments[i].nPosition := ULONG($FFFFFFFF);
        Attachments[i].lpszPathName := StrNew(PAnsiChar(AnsiString(FileName)));
        Attachments[i].lpszFileName := StrNew(PAnsiChar(AnsiString(ExtractFileName(FileName))));
        Attachments[i].lpFileType := nil;
      end;
      MapiMessage.nFileCount := AttachCount;
      MapiMessage.lpFiles := @Attachments^;
    end;

    if Mail.Values['subject'] <> '' then
      MapiMessage.lpszSubject := StrNew(PAnsiChar(AnsiString(Mail.Values['subject'])));
    if Mail.Values['body'] <> '' then
      MapiMessage.lpszNoteText := StrNew(PAnsiChar(AnsiString(Mail.Values['body'])));

    WndList := DisableTaskWindows(0);
    try
      Result := MapiSendMail(MAPI_Session,Handle,MapiMessage,MAPI_DIALOG,0);
      if Result <> SUCCESS_SUCCESS then
      begin
        case Result of
          MAPI_E_ACCESS_DENIED: sError := 'Access denied.';
          MAPI_E_AMBIGUOUS_RECIPIENT: sError := 'Ambiguous recipient.';
          MAPI_E_ATTACHMENT_NOT_FOUND:sError := 'Attachment not found.';
          MAPI_E_ATTACHMENT_OPEN_FAILURE: sError := 'Attachment open failure.';
          MAPI_E_ATTACHMENT_WRITE_FAILURE: sError := 'Attachment write failure.';
          MAPI_E_BAD_RECIPTYPE: sError := 'Bad recipient type.';
          MAPI_E_DISK_FULL: sError := 'Disk full.';
          MAPI_E_FAILURE: sError := 'Failure';
          MAPI_E_INSUFFICIENT_MEMORY: sError := 'Insufficient Memory.';
          MAPI_E_INVALID_EDITFIELDS: sError := 'Invalid Editfields.';
          MAPI_E_INVALID_MESSAGE: sError := 'Invalid message.';
          MAPI_E_INVALID_RECIPS: sError := 'Invalid recipients.';
          MAPI_E_INVALID_SESSION: sError := 'Invalid session.';
          MAPI_E_LOGIN_FAILURE: sError := 'Login failure.';
          MAPI_E_MESSAGE_IN_USE: sError := 'Message in use.';
          MAPI_E_NETWORK_FAILURE: sError := 'Network failure.';
          MAPI_E_NO_MESSAGES: sError := 'No messages.';
          MAPI_E_NOT_SUPPORTED: sError := 'Not supported.';
          MAPI_E_TEXT_TOO_LARGE: sError := 'Text too large.';
          MAPI_E_TOO_MANY_FILES: sError := 'Too many files.';
          MAPI_E_TOO_MANY_RECIPIENTS: sError := 'Too many recipients.';
          MAPI_E_TOO_MANY_SESSIONS: sError := 'Too many sessions.';
          MAPI_E_TYPE_NOT_SUPPORTED: sError := 'Type not supported.';
          MAPI_E_UNKNOWN_RECIPIENT: sError := 'Unknown Recipient';
          MAPI_E_USER_ABORT: sError := 'Versand durch Anwender abgebrochen!';
          else
            sError := 'Unbekannter MAPI-Fehler!';
        end;
        if result <> MAPI_E_USER_ABORT then
          raise Exception.Create(sError);
      end;
    finally
      EnableTaskWindows(WndList);
    end;

    for i := 0 to AttachCount - 1 do
    begin
      StrDispose(Attachments[i].lpszPathName);
      StrDispose(Attachments[i].lpszFileName);
    end;

    if Assigned(MapiMessage.lpszSubject)then
      StrDispose(MapiMessage.lpszSubject);
    if Assigned(MapiMessage.lpszNoteText) then
      StrDispose(MapiMessage.lpszNoteText);
    for I := 0 to Length(Receip)-1 do
    begin
      if Assigned(Receip[i].lpszAddress) then
        StrDispose(Receip[i].lpszAddress);
      if Assigned(Receip[i].lpszName) then
        StrDispose(Receip[i].lpszName);
    end;
  finally
    MapiLogOff(MAPI_Session,Handle,0,0);
  end;
end;


//XF 19.12.2014 Beginn
Procedure OpenMyWebPage(Handle: THandle; Adress: astring);
var http: string;
begin
  http := StringReplace(Adress, '"', '%22', [rfReplaceAll]);
  //ShellExecute(Handle, PChar(http), nil, nil, nil, SW_SHOWNORMAL);
  ShellExecute(Handle, 'open', PChar(http), nil, nil, SW_SHOWNORMAL);
end;
{
function WebGetData(const UserAgent: string; const URL: string): string;
var
  hInet: HINTERNET;
  hURL: HINTERNET;
  Buffer: array[0..1023] of AnsiChar;
  BufferLen: cardinal;
begin
  result := '';
  hInet := InternetOpen(PChar(UserAgent), INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  if hInet = nil then RaiseLastOSError;
  try
    hURL := InternetOpenUrl(hInet, PChar(URL), nil, 0, 0, 0);
    if hURL = nil then RaiseLastOSError;
    try
      repeat
        if not InternetReadFile(hURL, @Buffer, SizeOf(Buffer), BufferLen) then
          RaiseLastOSError;
        result := result + UTF8Decode(Copy(Buffer, 1, BufferLen))
      until BufferLen = 0;
    finally
      InternetCloseHandle(hURL);
    end;
  finally
    InternetCloseHandle(hInet);
  end;
end;
}
//XF 19.12.2014 Ende

//XF 20.01.2016 Beginn
function  isEULand(stLandKz:string) : boolean;
begin
  if (AnsiUpperCase(Trim(stLandKz))='AT') or
     (AnsiUpperCase(Trim(stLandKz))='BE') or
     (AnsiUpperCase(Trim(stLandKz))='BG') or
     (AnsiUpperCase(Trim(stLandKz))='CY') or
     (AnsiUpperCase(Trim(stLandKz))='CZ') or
     (AnsiUpperCase(Trim(stLandKz))='DE') or
     (AnsiUpperCase(Trim(stLandKz))='DK') or
     (AnsiUpperCase(Trim(stLandKz))='EE') or
     (AnsiUpperCase(Trim(stLandKz))='ES') or
     (AnsiUpperCase(Trim(stLandKz))='FI') or
     (AnsiUpperCase(Trim(stLandKz))='FR') or
     (AnsiUpperCase(Trim(stLandKz))='GB') or
     (AnsiUpperCase(Trim(stLandKz))='GR') or
     (AnsiUpperCase(Trim(stLandKz))='HR') or
     (AnsiUpperCase(Trim(stLandKz))='HU') or
     (AnsiUpperCase(Trim(stLandKz))='IE') or
     (AnsiUpperCase(Trim(stLandKz))='IT') or
     (AnsiUpperCase(Trim(stLandKz))='LT') or
     (AnsiUpperCase(Trim(stLandKz))='LU') or
     (AnsiUpperCase(Trim(stLandKz))='LV') or
     (AnsiUpperCase(Trim(stLandKz))='MT') or
     (AnsiUpperCase(Trim(stLandKz))='NL') or
     (AnsiUpperCase(Trim(stLandKz))='PL') or
     (AnsiUpperCase(Trim(stLandKz))='PT') or
     (AnsiUpperCase(Trim(stLandKz))='RO') or
     (AnsiUpperCase(Trim(stLandKz))='SE') or
     (AnsiUpperCase(Trim(stLandKz))='SI') or
     (AnsiUpperCase(Trim(stLandKz))='SK') or
     (AnsiUpperCase(Trim(stLandKz))='UK')
  then Result:=true
  else Result:=false;
end;
//XF 20.01.2016 Ende

function getBenoetigeMenge(aProbe : ProbenType):Double;
var
  mAnalyseSatz : AnalyseType;
  i : integer;
begin
  result := 0;
  for I := 1 to MaxPruefAuftrag do
  begin
    if aProbe.PruefAuftrag[i].Art > 0 then
    begin
      GetAnalyseart(aProbe.PruefAuftrag[i].Art, mAnalyseSatz);
      result := result + mAnalyseSatz.ProbenMenge;
    end;
  end;
end;

function isMengeOk(aVorhandeneMenge, aBenoetigteMenge : Double):Boolean;
begin
  result := true;
  // MS 10.01.2018
  // Nach Absprache mit Herrn Kastirr, ersteinmal nicht verwenden
  exit;
  if aVorhandeneMenge - aBenoetigteMenge < 0 then
  begin
    MessageDlg(Format('Die vorhandene Menge ist für die gewünschten Analysen nicht ausreichend!'+#13#10+
                       'Vorhanden: %10.2f Benötigt: %10.2f',[aVorhandeneMenge, aBenoetigteMenge]), mtWarning,[mbOk],0);
    result := false;
  end;
end;

procedure MessageAllForms(aMessage : Cardinal; aExcludeForms : array of THandle; aUsePostMessage : Boolean = true);
var
  mMessage : TMessage;
begin
  FillChar(mMessage,SizeOf(mMessage),0);
  mMessage.Msg := aMessage;
  MessageAllForms(mMessage, aExcludeForms, aUsePostMessage);
end;

procedure MessageAllForms(aMessage : TMessage; aExcludeForms : array of THandle; aUsePostMessage : Boolean = true);
var
  i : Integer;
  j: Integer;
  mSkip : Boolean;
begin
  for i := 0 to Screen.FormCount-1 do
  begin
    mSkip := false;
    for j := 0 to Length(aExcludeForms) do
    begin
      if Screen.Forms[i].Handle = aExcludeForms[j] then
      begin
        mSkip := true;
        break;
      end;
    end;

    if not mSkip then
    begin
      if aUsePostMessage then
        PostMessage(Screen.Forms[i].Handle, aMessage.Msg , aMessage.WParam , aMessage.LParam)
      else
        SendMessage(Screen.Forms[i].Handle, aMessage.Msg , aMessage.WParam , aMessage.LParam);
    end;
  end;
end;

function erstelleTmpDatei(const aDateiName, aExt: string; mDaten : TStrings):string;
begin
  result := aDateiName + '.' +aExt;
  repeat
    if not FileExists(result) then
    begin
      if Assigned(mDaten) then
        mDaten.SaveToFile(result);
      break;
    end;
    result := aDateiName + FormatDateTime('_ddmmyy_hhnnss', now) + '.' + aExt;
  until false;
end;

procedure BringToFrontHandle(aHandle : THandle);
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount-1 do
  begin
    if Screen.Forms[i].Handle = aHandle then
    begin
      Screen.Forms[i].BringToFront;
      break;
    end;

  end;
end;

function holeErstenPruefleiter(aProbe : ProbenType; aAuftragLfdNr : Integer; aResultTyp : TPruefleiterResult):string;
var
  mAnSatz : AnalyseType;
  s : string;
  mPuefleiterListe,
  mZeile : TStringlist;
  i,j,p : Integer;
  hZugriff : ZugriffType;
begin
  result := '';
  mPuefleiterListe := TStringlist.Create;
  try
    for i:=1 to fFilesize(fZugriff)-1 do
    begin
        fSeek(fZugriff,i);
        fRead(fZugriff,hZugriff);
        if (hZugriff.Nummer>0) and (hZugriff.Laborleiter=1) then
        begin
          mZeile := TStringList.Create;
          mZeile.Values['Nummer'] := Stri(hZugriff.Nummer);
          mZeile.Values['Name'] := Strip(hZugriff.Vorname) +' '+ Strip(hZugriff.Nachname);
          mZeile.Values['Kuerzel'] := Strip(hZugriff.Kuerzel);
          mZeile.Values['Funktion'] := Strip(hZugriff.Funktion);
          mPuefleiterListe.AddObject(Stri(hZugriff.Nummer)+'='+Strip(hZugriff.Vorname)+' '+
                                     Strip(hZugriff.Nachname)+'|'+Strip(hZugriff.Funktion), mZeile);
        end;
    end;

    GetAnalyseart(aProbe.PruefAuftrag[aAuftragLfdNr].Art,mAnSatz);
    s:=GetLaborgruppe(mAnSatz.LaborGruppe);  // liefert Laborname|UnterschriftNr,UnterschriftNr,...
    s:=GetStringabschnitt(s,1);

    if Length(s)>0 then   // es gibt eine Definition, nur diese übernehmen
    begin
      repeat
        j :=ValNr(s);
        for i:=0 to mPuefleiterListe.Count-1 do
        begin
          mZeile := TStringList(mPuefleiterListe.Objects[i]);
          if ValNr(mZeile.Values['Nummer'])= j then
          begin
            j:=i;
            break;
          end;
        end;

        if (j>=0) and (mZeile.Values['Funktion'] <>'*') then // keine ausgeschiedenen
        begin
          if aResultTyp = TPruefleiterResult.plresName  then
            result := mZeile.Values['Name']
          else
            result := mZeile.Values['Kuerzel'];
        end;
      until Trim(result) <> '';
    end;
  finally
    for i := 0 to mPuefleiterListe.Count-1 do
    begin
      if Assigned(mPuefleiterListe.Objects[i]) then
        mPuefleiterListe.Objects[i].Free;
    end;
    mPuefleiterListe.Free;
  end;
end;

procedure checkPollenanalyse;
begin
{ TODO : checkPollenanalyse }
end;

procedure KundenRechnungUSD;
var
  mParaFound : Boolean;
  mKunde : KundenType;
  mSatzNr, mx, i : Integer;
  ms : TMemorystream;
  mKundenUSD : TStringlist;
  mZeile : string;
begin
  mParaFound := false;
  for I := 1 to ParamCount do
  begin
    if Paramstr(i) = '/KUNDEN_USD' then
    begin
      mParaFound := true;
      break;
    end;
  end;

  if not mParaFound then
    exit;

  ms:=TMemorystream.Create;
  mKundenUSD := TStringlist.Create;
  try
    KundenNrVz.GetSatznrListe(ms);
    for mSatzNr :=1 to fFilesize(fKunden)-1 do
    begin
      LoadKunde(mSatzNr,mKunde);
      if (mKunde.Deaktiviert = 0)and(mKunde.RechnungUSD = 1) then
      begin
        mZeile := IntToStr(mKunde.Nummer) +
                  ';' + Strip(mKunde.KKuerzel) +
                  ';' + Strip(mKunde.Firma) +
                  ';' + Strip(mKunde.eMail);
        mKundenUSD.Add(mZeile);
      end;
    end;

    if(mKundenUSD.Count > 0)then
    begin
      mKundenUSD.Insert(0,'Nummer;Kuerzel;Firma;Email');
      mKundenUSD.SaveToFile('C:\Temp\KundenRechnungUSD.csv');
    end;
  finally
    mKundenUSD.Free;
    ms.Free;
  end;
end;

procedure setzeStandardTextVerwenden;
var
  mFound : Boolean;
  st : Ansistring;
  mKunde : KundenType;
  mPruefSatz : PruefType;
  mCmpPruefSatz : PruefType;
  sn,mx, i : Integer;
  ms : TMemorystream;
  Info : TInfoTextanzeige;
  mParaFound : Boolean;
  j,m: Integer;
  mFehlerListe : TStringlist;
begin
  mParaFound := false;
  for I := 1 to ParamCount do
  begin
    if Paramstr(i) = '/STANDARD_TEXT' then
    begin
      mParaFound := true;
      break;
    end;
  end;

  if not mParaFound then
    exit;

  mFehlerListe := TStringlist.Create;
  ms:=TMemorystream.Create;
  Application.CreateForm(TInfoTextanzeige,Info);
  try
    PruefVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    Info.SetText('"StandardTextVerwenden" setzen');
    Info.SetMax(mx-1,'Prüfdaten');
    for i:=mx-1 downto 0 do
    begin
      ms.Position:=i*4;
      ms.Read(sn,4);
      LoadPruef(sn,mPruefSatz);
      mPruefSatz.StandardTextVerwenden := Byte(True);
      SavePruef(sn,mPruefSatz);
      LoadPruef(sn,mCmpPruefSatz);
      Info.Up;

      if mCmpPruefSatz.PiDat <> mPruefSatz.PiDat then
      begin
        mFehlerListe.Add(Format('PI%s Pruefsatz.PIDat <> CmpPruefsatz.PIDat!'+#13#10+'Aktion wird beendet!',[GetPiKey(mPruefSatz.PiDat,mPruefSatz.PiLfd)]));
        continue;
      end;

      if mCmpPruefSatz.PiLfd <> mPruefSatz.PiLfd then
      begin
        mFehlerListe.Add(Format('PI%s Pruefsatz.PILfd <> CmpPruefsatz.PILfd!'+#13#10+'Aktion wird beendet!',[GetPiKey(mPruefSatz.PiDat,mPruefSatz.PiLfd)]));
        continue;
      end;

      if mCmpPruefSatz.ULfd <> mPruefSatz.ULfd then
      begin
        mFehlerListe.Add(Format('PI%s Pruefsatz.ULfd <> CmpPruefsatz.ULfd!'+#13#10+'Aktion wird beendet!',[GetPiKey(mPruefSatz.PiDat,mPruefSatz.PiLfd)]));
      end;
    end;

    for j := 2017 to 2018 do
    begin
      for m := 1 to 12 do
      begin
        if (j = 2018)and (m > 4)then
          break;
        OpenArchiv(GetMJ(m,j));
        ArPruefVz.SetQuickFlag(true);
        ms.Clear;
        ArPruefVz.GetSatznrListe(ms);
        mx:=ms.Size div 4;
        Info.SetText('"StandardTextVerwenden" setzen');
        Info.SetMax(fFilesize(fArPruef),Format('Prüfdaten-Archiv %d/%d',[m,j]));
        for i:=mx-1 downto 0 do
        begin
          ms.Position:=i*4;
          ms.Read(sn,4);
          LoadArPruef(sn,mPruefSatz);
          mPruefSatz.StandardTextVerwenden := Byte(True);
          SaveArPruef(sn,mPruefSatz);
          LoadArPruef(sn,mCmpPruefSatz);
          Info.Up;

          if mCmpPruefSatz.PiDat <> mPruefSatz.PiDat then
          begin
            mFehlerListe.Add(Format('PI%s Pruefsatz.PIDat <> CmpPruefsatz.PIDat!'+#13#10+'Aktion wird beendet!',[GetPiKey(mPruefSatz.PiDat,mPruefSatz.PiLfd)]));
            continue;
          end;

          if mCmpPruefSatz.PiLfd <> mPruefSatz.PiLfd then
          begin
            mFehlerListe.Add(Format('PI%s Pruefsatz.PILfd <> CmpPruefsatz.PILfd!'+#13#10+'Aktion wird beendet!',[GetPiKey(mPruefSatz.PiDat,mPruefSatz.PiLfd)]));
            continue;
          end;

          if mCmpPruefSatz.ULfd <> mPruefSatz.ULfd then
          begin
            mFehlerListe.Add(Format('PI%s Pruefsatz.ULfd <> CmpPruefsatz.ULfd!'+#13#10+'Aktion wird beendet!',[GetPiKey(mPruefSatz.PiDat,mPruefSatz.PiLfd)]));
          end;
        end;
      end;
    end;

    if mFehlerListe.Count > 0 then
    begin
      st := ExtractFilePath(ParamStr(0)) + 'Init-StandardText.txt';
      mFehlerListe.SaveToFile(st);
      MessageDlg('Es sind Fehler aufgetreten!'+#13#10+'Siehe: ' + st,mtWarning,[mbOK],0);
    end;

  finally
    mFehlerListe.Free;
    ms.Free;
    Info.Close;
  end;
end;

procedure Copy_ListenPreis_PreisKat2();
var nr,sn : integer;
    found : boolean;
    Analyse : AnalyseType;
    mCmp : TStringlist;
begin
  mCmp := TStringlist.Create;
  try
    AnalyseVz.FirstInt(nr,sn,found);
    while found do
    begin
      LoadAnalyseart(sn,Analyse);
      Analyse.VkPreis[2] := Analyse.VkPreis[1];
      SaveAnalyseart(sn,Analyse);
      AnalyseVz.NextInt(nr,sn,found);
    end;

    AnalyseVz.FirstInt(nr,sn,found);
    while found do
    begin
      LoadAnalyseart(sn,Analyse);
      if mCmp.IndexOf(IntToStr(Analyse.Nummer)) > -1 then
        raise Exception.CreateFmt('Analyse.Nummer %d ist nicht eindeutig!',[Analyse.Nummer]);
      mCmp.Add(IntToStr(Analyse.Nummer));
      AnalyseVz.NextInt(nr,sn,found);
    end;
  finally
    mCmp.Free;
  end;
end;

procedure patchKundeXML_PB;
var
  mKunde : KundenType;
  sn,mx, i : Integer;
  ms : TMemorystream;
  Info : TInfoTextanzeige;
  mParaFound : Boolean;
begin
  mParaFound := false;
  for I := 1 to ParamCount do
  begin
    if Paramstr(i) = '/PATCH_XML_KUNDE' then
    begin
      mParaFound := true;
      break;
    end;
  end;

  if not mParaFound then
    exit;

  ms:=TMemorystream.Create;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'Setze XML-Erstell-Flag aller Kunden');
  try
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then
        Info.Up;
      ms.Position:=i*4;
      ms.Read(sn,4);
      LoadKunde(sn,mKunde);
      mKunde.AutoXML := false;
      SaveKunde(sn,mKunde);
    end;
  finally
    ms.Free;
    Info.Close;
  end;
end;

procedure InitKundeFixParaPreis;
var
  mKunde : KundenType;
  sn,mx, i : Integer;
  ms : TMemorystream;
  Info : TInfoTextanzeige;
  mParaFound : Boolean;
begin
  mParaFound := false;
  for I := 1 to ParamCount do
  begin
    if Paramstr(i) = '/FIXPARA_PREIS_KUNDE' then
    begin
      mParaFound := true;
      break;
    end;
  end;

  if not mParaFound then
    exit;

  ms:=TMemorystream.Create;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'Setze Fix-Para-Preis aller Kunden');
  try
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then
        Info.Up;
      ms.Position:=i*4;
      ms.Read(sn,4);
      LoadKunde(sn,mKunde);

      if (mKunde.PreisKategorie in [1,3])then
        mKunde.FixParaPreisNr := 1
      else
        mKunde.FixParaPreisNr := 2;

      SaveKunde(sn,mKunde);
    end;
  finally
    ms.Free;
    Info.Close;
  end;
end;


procedure InitKundeHeristo;
var
  mKunde : KundenType;
  sn,mx, i : Integer;
  ms : TMemorystream;
  Info : TInfoTextanzeige;
  mParaFound : Boolean;
begin
  mParaFound := false;
  for I := 1 to ParamCount do
  begin
    if Paramstr(i) = '/INIT_HERISTO' then
    begin
      mParaFound := true;
      break;
    end;
  end;

  if not mParaFound then
    exit;

  ms:=TMemorystream.Create;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'Setze Probenbezeichnung1_In_PB_PDF-Flag aller Kunden auf "false"');
  try
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then
        Info.Up;
      ms.Position:=i*4;
      ms.Read(sn,4);
      LoadKunde(sn,mKunde);
      mKunde.Probenbezeichnung1_In_PB_PDF := false;
      SaveKunde(sn,mKunde);
    end;
  finally
    ms.Free;
    Info.Close;
  end;
end;

procedure InitKundeExportToExcel;
var
  mKunde : KundenType;
  sn,mx, i : Integer;
  ms : TMemorystream;
  Info : TInfoTextanzeige;
  mParaFound : Boolean;
begin
exit;
  mParaFound := false;
  for I := 1 to ParamCount do
  begin
    if Paramstr(i) = '/INIT_EXPORT_TO_EXCEL' then
    begin
      mParaFound := true;
      break;
    end;
  end;

  if not mParaFound then
    exit;

  ms:=TMemorystream.Create;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'Setze ExportToExcel-Flag aller Kunden auf "false"');
  try
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then
        Info.Up;
      ms.Position:=i*4;
      ms.Read(sn,4);
      LoadKunde(sn,mKunde);
      mKunde.ExportToExcel := false;
      mKunde.EigeneParameter := false;
      SaveKunde(sn,mKunde);
    end;
  finally
    ms.Free;
    Info.Close;
  end;
end;

procedure patchSpracheZuSprachePB;
var
  mFound : Boolean;
  st : Ansistring;
  mKunde : KundenType;
  mProbe : ProbenType;
  sn,mx, i : Integer;
  ms : TMemorystream;
  Info : TInfoTextanzeige;
  mParaFound : Boolean;
  j,m: Integer;
  // ---------------
  procedure patchProbenSprache;
  begin
    if mProbe.PBSprache = 0 then
      mProbe.PBSpracheEx := (mProbe.PBSpracheEx or cSprachenBitMasks[TSprache.Deutsch]);
    // Ist die PBSprache "Englisch"?
    if mProbe.PBSprache = 1 then
      mProbe.PBSpracheEx := (mProbe.PBSpracheEx or cSprachenBitMasks[TSprache.Englisch]);
    // Ist Proben->PB-Sprache "Wie Kunde"?
    if mProbe.PBSprache = 2 then
    begin
      // Kunde laden
      LoadKunde(KundenNrVz.ReadInt(mProbe.KundenNummer0),mKunde);
      // PBSprache aus Kunde übernehmen
      mProbe.PBSpracheEx := mKunde.PBSprache;
    end;
  end;
  // ---------------
begin
  mParaFound := false;
  for I := 1 to ParamCount do
  begin
    if Paramstr(i) = '/PATCH_SPRACHE' then
    begin
      mParaFound := true;
      break;
    end;
  end;

  if not mParaFound then
    exit;

  ms:=TMemorystream.Create;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'Prüfbericht-Sprache in Kunden anpassen');
  try
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then
        Info.Up;
      ms.Position:=i*4;
      ms.Read(sn,4);
      LoadKunde(sn,mKunde);
      mKunde.PBSprache := 0;
      if mKunde.Sprache = 0 then
        mKunde.PBSprache := (mKunde.PBSprache or cSprachenBitMasks[TSprache.Deutsch]);
      if mKunde.Sprache = 1 then
        mKunde.PBSprache := (mKunde.PBSprache or cSprachenBitMasks[TSprache.Englisch]);
      SaveKunde(sn,mKunde);
    end;

    Info.SetMax(fFilesize(fProben),'Sprache in Proben anpassen');
    ProbPiVz.FirstStr(st,sn,mFound);
    while mFound do
    begin
      LoadProbe(sn, mProbe);
      patchProbenSprache;
      SaveProbe(sn,mProbe);
      Info.Up;
      ProbPiVz.NextStr(st,sn,mFound);
    end;

    for j := 2017 to 2018 do
    begin
      for m := 1 to 12 do
      begin
        if (j = 2018)and (m > 3)then
          break;
        OpenArchiv(GetMJ(m,j));
        ArProbenVz.SetQuickFlag(true);
        Info.SetMax(fFilesize(fArProben),Format('Sprache in Proben aus Archiv %d/%d anpassen',[m,j]));
        ArProbenVz.FirstStr(st,sn,mFound);
        while mFound do
        begin
          LoadArProbe(sn,mProbe);
          patchProbenSprache;
          SaveArProbe(sn,mProbe);
          Info.Up;
          ArProbenVz.NextStr(st,sn,mFound);
        end;
      end;
    end;
  finally
    ms.Free;
    Info.Close;
  end;
end;




function istSpracheGesetzt( aCmpSprache : byte; aPruefSprache : TSprache):Boolean;
begin
  // Beispiel
  // Maske für Englisch vorbereiten: (High(Byte) xor cSprachenBitMasks[TSprache.Englisch]))
  // High(Byte)-Binär ->  11111111
  // Englisch-Binär   ->  00000010
  //              xor ->  11111101 ist die vorbereitete Maske
  // Vorbereitete Maske mit Data.PBSprache "verodern"
  // Falls Data.PBSprache = 2 - Binär -> 00000010
  //                               or -> 11111101
  //      ist das Ergebnis High(Byte) -> 11111111
  result := (aCmpSprache or (High(Byte) xor cSprachenBitMasks[aPruefSprache]) = High(Byte));
end;

function pruefLagerraum(const aLagerraum : string):Boolean;
var
  i : Integer;
  mCmpLager : string;
begin
  result := false;
  for I := 0 to Length(cErlaubteLager)-1 do
  begin
    mCmpLager := Copy(aLagerraum,Pos('=',aLagerraum)+1,Length(aLagerraum));
    if mCmpLager = cErlaubteLager[i] then
    begin
      result := true;
      break;
    end;
  end;
end;

function MessageErlaubt():Boolean;
var
  i : integer;
begin
  result := true;
  for I := 1 to ParamCount do
  begin
    if SameText(Paramstr(i),'/CLRNET')
    or SameText(Paramstr(i),'/EXPORT')
    or SameText(Paramstr(i),'/FTP')
    or SameText(Paramstr(i),'/UPLOAD-IO-LAB')
    or SameText(Paramstr(i),'/FTP_TRANSFER')
    or SameText(Paramstr(i),'/XML-PBEXPORT')
    or SameText(Paramstr(i),'/XML-PBEXPALL')
    or SameText(Paramstr(i),'/IMPORT_GLIMS')
    or SameText(Paramstr(i),'/TagesstatistikInBB')
    or SameText(Paramstr(i),'/FIXPARA_PREIS_KUNDE')
    or SameText(Paramstr(i),'/XML-PDFBATCH')then
    begin
      result := false;
      exit;
    end;
  end;
end;

procedure LadisMessage(const aMessage : array of string; aType : TMsgDlgType = mtWarning);
var
  mMessage : TStringlist;
  I: Integer;
begin
  mMessage := TStringlist.Create;
  try
    for I := 0 to Length(aMessage) - 1
    do mMessage.Add(aMessage[i]);

    LadisMessage(mMessage.Text,aType);
  finally
    mMessage.Free;
  end;
end;

function GetLocalIP: string;
type
  TaPInAddr = array [0..10] of PInAddr;
  PaPInAddr = ^TaPInAddr;
var
  phe: PHostEnt;
  pptr: PaPInAddr;
  Buffer: array [0..63] of Ansichar;
  i: Integer;
  GInitData: TWSADATA;
begin
  WSAStartup($101, GInitData);
  Result := '';
  GetHostName(Buffer, SizeOf(Buffer));
  phe := GetHostByName(Buffer);
  if phe = nil then
    Exit;
  pptr := PaPInAddr(phe^.h_addr_list);
  i := 0;
  while pptr^[i] <> nil do
  begin
    Result := StrPas(inet_ntoa(pptr^[i]^));
    Inc(i);
  end;
  WSACleanup;
end;

procedure LadisMessage(const aMessage : string; aType : TMsgDlgType = mtWarning);
begin
  if MessageErlaubt() then
    MessageDlg(aMessage,aType,[mbOk],0)
  else
    trace(aMessage);
end;

function LadisJaNein(const aMessage : array of string; aDefaultButton: TMsgDlgBtn = mbYes):Boolean;
var
  mMessage : TStringlist;
  I: Integer;
begin
  mMessage := TStringlist.Create;
  try
    for I := 0 to Length(aMessage) - 1
    do mMessage.Add(aMessage[i]);

    result := LadisJaNein(mMessage.Text,aDefaultButton);
  finally
    mMessage.Free;
  end;
end;

function LadisJaNein(const aMessage : string; aDefaultButton: TMsgDlgBtn = mbYes):Boolean;
begin
  result := false;
  if MessageErlaubt() then
    result := (MessageDlg(aMessage,mtConfirmation,[mbYes,mbNo],0, aDefaultButton) = mrYes)
  else
    trace(aMessage);
end;

function GetAnalyseTermin(StartDat:TTag; aAnalyseart, aStandardTage :integer) : TTag;
var j : integer;
    d : TTag;
    hAnSatz : AnalyseType;
begin
  d:=StartDat;
  if d=0 then d:=DatumVali(Datum);
  GetAnalyseart(aAnalyseart,hAnSatz);
  j:= aStandardTage;
  if hAnSatz.DauerTage>0 then
    j := hAnSatz.DauerTage;

  j := Max(j, hAnsatz.DauerTageMin);
  repeat
    d:=d+1;
    if DatumTest(DatumStri(d)) in [1..5] then
      j:=j-1;
  until j=0;
  Result:=d;
end;

function KalkTerminTage(aAnalyseart, aStandardTage :integer) : integer;
var j : integer;
    hAnSatz : AnalyseType;
begin
  GetAnalyseart(aAnalyseart,hAnSatz);
//  if hAnSatz.DauerTage > 0 then
//    j := hAnSatz.DauerTage
//  else
    j := aStandardTage;

  if(hAnsatz.DauerTageMin > j)then
    j := hAnsatz.DauerTageMin;
  result := j;
end;

// MS 30.05.2018
function isDeckblattAnalyse(aAnalyseart :integer) : Boolean;
const
  cDeckblattAnalysen : array[0..5] of integer = (15100200,15100300,15200100,15200200,15200300,15200400);
var
  i : Integer;
begin
  result := false;
  for I := 0 to Length(cDeckblattAnalysen)-1 do
  begin
    if(cDeckblattAnalysen[i] = aAnalyseart)then
    begin
      result := true;
      break;
    end;
  end;
end;

function PasstPruefsatzZuPruefauftrag(aPruefSatz: PruefType; aProbe : ProbenType; aLfdNr : integer; aFehlerInfo : TStrings):Boolean;
begin
  aFehlerInfo.Clear;
  if(aPruefSatz.PiDat <> aProbe.PIDat)then
    aFehlerInfo.Add(Format('PruefSatz.PiDat: %d --- Probe.PIDat: %d',[aPruefSatz.PiDat,aProbe.PIDat]));

  if(aPruefSatz.PiLfd <> aProbe.PILfd)then
    aFehlerInfo.Add(Format('PruefSatz.PiLfd: %d --- Probe.PILfd: %d',[aPruefSatz.PiLfd,aProbe.PILfd]));

  if(aLfdNr > MaxPruefAuftrag)then
  begin
    aFehlerInfo.Add('LfdNr > MaxPruefAuftrag');
    exit;
  end;

  if(aPruefSatz.Analyseart <> aProbe.PruefAuftrag[aLfdNr].Art )then
    aFehlerInfo.Add(Format('PruefSatz.Analyseart: %d --- Probe.PruefAuftrag[%d].Art: %d',[aPruefSatz.Analyseart,aLfdnr,aProbe.PruefAuftrag[aLfdNr].Art]));

  result := aFehlerInfo.Count = 0;
end;

// MS 29.04.2019
// Erweiterung der Routine "TryStrToFloat", die nicht mit Tausender-Trennzeichen
// umgehen kann.
// Der Punkt wird, falls er in "aStringWert" als Dezimal-Trennzeichen
// verwendet wird, durch das Komma ersetzt.
// Alle anderen Punkte werden entfernt.
function TryStrToFloatEx(const aStringWert : string; out aResult : Extended):Boolean;
var
  w,mVor,mNach : string;
  i : integer;
  f : double;
begin
  // Z.B. könnte der Wert von aStringWert "123,456.789 sein
  w := Trim(aStringWert);
  // Hat w irgendwo einen Punkt?
  if(Pos('.',w) > 0)then
  begin
    // w hat irgendwo einen Punkt.
    // Jetzt prüfen, ob er als Dezimal-Trennzeichen verwendet wird.
    // Über den String von hinten iterieren.
    for I := Length(w)-1 downto 1 do
    begin
      // Z.B. könnte w so aussehen "123.456,789"
      // Das bedeutet das Dezimal-Trennzeichen im String ist das Komma.
      // Eine weitere Untersuchung ist nicht nötig.
      if(w[i] = ',')then
        break;

      // Z.B. könnte der Wert von aStringWert "123,456.789 sein
      if(w[i] = '.')then
      begin
        // Das bedeutet das Dezimal-Trennzeichen im String ist der Punkt.
        // Alle Zeichen vor dem Punkte in mVor kopieren
        mVor := LeftStr(w,i-1);
        // Alle Zeichen nach dem Punkte in mNach kopieren
        mNach := RightStr(w,Length(w) - i);
        // Alle Kommas aus mVor entfernen
        mVor := StringReplace(mVor,',','',[rfReplaceAll]);
        // mVor und mNach mit Komma als Dezimal-Trennzeichen wieder zusammensetzen
        w := mVor + ',' + mNach;
        break;
      end;
    end;
  end;
  // Alle Punkte entfernen
  w := StringReplace(w,'.','',[rfReplaceAll]);
  result := TryStrToFloat(w, aResult);
end;


procedure PreiseErmitteln(PiDat:TTag; PiLfd:integer; var AnzahlPAs,AnzahlPos:integer; var Endbetrag:real; var PaNrStl,BuchStl:TStringlist);
type AuftragPostenType_LaFaktu=record
                  LaNummer       : integer;
                  Bezeichnung    : array [1..60] of achar;
                  Menge          : real;
                  Einzelpreis    : real;
                  RabattPreis    : int64;
                  GesamtNetto    : int64;
                  MwstKz         : byte;
                  GesamtBrutto   : int64;
                  Einheit        : char10;
                  BemerkungKennz : integer;  // z.B. wird nachgeliefert
                  RabattProzentAlt: byte;     // zwischen 0 und 100
                  BiodataArbeit_ : byte;     // 04.08.2009 1=Biodata nicht mehr ab 2011
                  PaketFlag      : byte;     // 26.03.2010 1=Paket statt Analyse
                  StrukturKey    : char11;   // 07.01.2011 zur Kontobestimmung
                  EinzelUsd      : real;     // 24.08.2011 für Rg in US-$
                  GesamtUsd      : int64;
                  RabattProzentNeu: real; // 17.08.2012 MD einbauen, lazy-convert
                  Reserve    : array [158..200] of byte;
                end;
var i,j,k,ze,PaSn,PaNr,z : integer;
    r,r1,r2 : real;
    n64 : int64;
    b,PaketMwst16 : boolean;
    st : string;
    //BuchStl,PaNrStl : TStringlist;
    KuSatz : KundenType;
    AnSatz : AnalyseType;
    AuSatz : AuftragPostenType_LaFaktu;
    PrSatz : ProbenType;
    PruefSatz : PruefType;
    PaketSatz : PaketType;
    PaketArr : array [1..MaxPruefAuftrag] of record PaketNr,lfdNr:integer; pbnr:char20; end;
    function Metallpreis(DateiNr,MetallNr:integer) : real;
    var fs : TFilestream;
        ParaFix : ParaFixType;
    begin
      OpenParaFix(DateiNr,fs);
      LoadParaFix(MetallNr,ParaFix,fs);
      fs.Free;
      Result:=ParaFix.Preis/100;
    end;
    function SucheMetallpreis(var AnSatz:AnalyseType; var Pruef:PruefType):real;  // 25.07.2015
    var i,j,k,l,len,nr,ParaNr,ListNr : integer;
        r,Preis : real;
        b,b1 : boolean;
        Alt1Preis,Alt2Preis,Alt3Preis,Alt4Preis : real;
        fn,st : string;
        Alt1Flag,Alt2Flag,Alt4Flag : array [1..128] of byte;  // array für Ziffern bis 999
        hStl : TStringlist;
        ParaDateiStl : TStringlist;
        ParaItemStl : TStringlist;
        ParaStl : TStringlist;
    begin
      Result:=0;
      b:=false;
      for j:=1 to AnSatz.AnzahlWerte do
        if Pruef.Messwert[j].FixListItem>0
          then b:=true;
      if b=false then exit;  // fertig, es sind keine Preise vorhanden
      ParaDateiStl:=TStringlist.Create;
      for j:=1 to AnSatz.AnzahlWerte do
        if Pruef.Messwert[j].FixListItem>0
          then
            begin
              nr:=AnSatz.Teil[j].FixListeNr;
              if ParaDateiStl.IndexOf(Stri(nr))<0
                then ParaDateiStl.Add(Stri(nr));
            end;
      Clear(Alt1Flag,Sizeof(Alt1Flag)); Alt1Preis:=0;
      Clear(Alt2Flag,Sizeof(Alt2Flag)); Alt2Preis:=0;
      Alt3Preis:=0;
      Alt4Preis:=0;
      for k:=0 to ParaDateiStl.Count-1 do
        begin
          ListNr:=Vali(ParaDateiStl[k]);
          ParaStl:=TStringlist.Create;
          ParaItemStl:=TStringlist.Create;
          fn:=NormDirVz+'ParaPak'+Stri(ListNr)+'.TXT';
          if FileExists(fn)
            then ParaItemStl.LoadFromFile(fn); // falls die Datei nicht ex, dann wird Alt3Preis dennoch gefüllt
          for l:=0 to ParaItemStl.Count-1 do
            begin
              st:=ParaItemStl[l];  // 1+2+4=165,00  (Beispiel)
              if ValNr(st)>0
                then
                  begin
                    hStl:=TStringlist.Create;
                    Preis:=0;
                    i:=Pos('=',st);
                    if i>0 then Preis:=Valr(Copy(st,i+1,255));  // Preis für nachher merken
                    while Length(st)>0 do
                      begin
                        i:=ValNr(st);
                        if i>0 then hStl.Add(Rights('000'+Stri(i),3));
                        i:=Pos('+',st);
                        if i>0 then Delete(st,1,i) else st:='';
                      end;
                    hStl.Sort;  // aufsteigende Reihenfolge
                    st:=Rights('000'+Stri(hStl.Count),3);
                    for i:=0 to hStl.Count-1 do st:=st+hStl[i];
                    st:=st+'|'+Rdms(Preis);
                    ParaStl.Add(st);  // 003001002004|165.00  immer in 3er Blöcken, beginnt mit Länge
                    hStl.Free;
                  end;
            end;
          ParaStl.Sort;  // in Reihenfolge der Längen bringen
          // erste Alternative suchen, von lang nach kurz
          for l:=ParaStl.Count-1 downto 0 do
            begin
              st:=ParaStl[l];
              len:=Vali(Copy(st,1,3));
              i:=Pos('|',st);  // Trenner für Preis
              Preis:=Valr(Copy(st,i+1,255));
              b:=true;
              for i:=1 to len do
                begin
                  ParaNr:=Vali(Copy(st,i*3+1,3));  // Parameternummer aus dem String extrahieren
                  b1:=false;  // ist dieser Parameter vorhanden?
                  for j:=1 to AnSatz.AnzahlWerte do
                    if Pruef.Messwert[j].FixListItem>0
                     then
                      if Isset(j,Alt1Flag)=false
                       then
                        if AnSatz.Teil[j].FixListeNr=ListNr
                          then
                            if Pruef.Messwert[j].FixListItem=ParaNr
                              then begin b1:=true; break; end;
                  if b1=false
                    then begin b:=false; break; end; // falls ein Punkt nicht gefunden, dann gilt diese Zeile nicht
                end;
              if b
                then  // diese Zeile gilt, alle verwendeten Punkte per Flag ausblenden und Preis addieren
                  begin
                    Alt1Preis:=Alt1Preis+Preis;
                    for i:=1 to len do
                     begin
                      ParaNr:=Vali(Copy(st,i*3+1,3));  // Parameternummer aus dem String extrahieren
                      for j:=1 to AnSatz.AnzahlWerte do
                       if Pruef.Messwert[j].FixListItem>0
                        then
                         if Isset(j,Alt1Flag)=false
                          then
                           if AnSatz.Teil[j].FixListeNr=ListNr
                            then
                             if Pruef.Messwert[j].FixListItem=ParaNr
                              then SetFlag(j,Alt1Flag);  // wird damit ausgeblendet
                     end;
                  end;
            end;
          for j:=1 to AnSatz.AnzahlWerte do
            if Pruef.Messwert[j].FixListItem>0
              then
                if Isset(j,Alt1Flag)=false
                  then
                    if AnSatz.Teil[j].FixListeNr=ListNr
                      then    // dieser Parameter ist noch nicht im Preis enthalten
                        Alt1Preis:=Alt1Preis+MetallPreis(ListNr,Pruef.Messwert[j].FixListItem);
          // zweite Alternative suchen, von kurz nach lang
          for l:=0 to ParaStl.Count-1 do
            begin
              st:=ParaStl[l];
              len:=Vali(Copy(st,1,3));
              i:=Pos('|',st);  // Trenner für Preis
              Preis:=Valr(Copy(st,i+1,255));
              b:=true;
              for i:=1 to len do
                begin
                  ParaNr:=Vali(Copy(st,i*3+1,3));  // Parameternummer aus dem String extrahieren
                  b1:=false;  // ist dieser Parameter vorhanden?
                  for j:=1 to AnSatz.AnzahlWerte do
                    if Pruef.Messwert[j].FixListItem>0
                     then
                      if Isset(j,Alt2Flag)=false
                       then
                        if AnSatz.Teil[j].FixListeNr=ListNr
                          then
                            if Pruef.Messwert[j].FixListItem=ParaNr
                              then begin b1:=true; break; end;
                  if b1=false
                    then begin b:=false; break; end; // falls ein Punkt nicht gefunden, dann gilt diese Zeile nicht
                end;
              if b
                then  // diese Zeile gilt, alle verwendeten Punkte per Flag ausblenden und Preis addieren
                  begin
                    Alt2Preis:=Alt2Preis+Preis;
                    for i:=1 to len do
                     begin
                      ParaNr:=Vali(Copy(st,i*3+1,3));  // Parameternummer aus dem String extrahieren
                      for j:=1 to AnSatz.AnzahlWerte do
                       if Pruef.Messwert[j].FixListItem>0
                        then
                         if Isset(j,Alt2Flag)=false
                          then
                           if AnSatz.Teil[j].FixListeNr=ListNr
                            then
                             if Pruef.Messwert[j].FixListItem=ParaNr
                              then SetFlag(j,Alt2Flag);  // wird damit ausgeblendet
                     end;
                  end;
            end;
          for j:=1 to AnSatz.AnzahlWerte do
            if Pruef.Messwert[j].FixListItem>0
              then
                if Isset(j,Alt2Flag)=false
                  then
                    if AnSatz.Teil[j].FixListeNr=ListNr
                      then    // dieser Parameter ist noch nicht im Preis enthalten
                        Alt2Preis:=Alt2Preis+MetallPreis(ListNr,Pruef.Messwert[j].FixListItem);

          // dritte Alternative suchen, alle einzeln
          for j:=1 to AnSatz.AnzahlWerte do
            if Pruef.Messwert[j].FixListItem>0
              then
                if AnSatz.Teil[j].FixListeNr=ListNr // hier nur die aus dieser Liste
                  then Alt3Preis:=Alt3Preis+MetallPreis(ListNr,Pruef.Messwert[j].FixListItem);
          // vierte Alternative suchen, Anzahl-Eintrag suchen
          i:=0;
          for j:=1 to AnSatz.AnzahlWerte do
            if Pruef.Messwert[j].FixListItem>0
              then
                if AnSatz.Teil[j].FixListeNr=ListNr // hier nur die aus dieser Liste
                  then i:=i+1;  // nur zählen
          st:='PAK'+Stri(i)+'=';
          b1:=false;
          for l:=0 to ParaItemStl.Count-1 do
            if Copy(NoBlank(ParaItemStl[l]),1,Length(st))=st
              then
                begin
                  st:=ParaItemStl[l];
                  i:=Pos('=',st);
                  if i>0
                    then
                      begin
                        b1:=true;
                        Alt4Preis:=Alt4Preis+Valr(Copy(st,i+1,255));
                      end;
                  break;
                end;
          if b1=false
           then
            for j:=1 to AnSatz.AnzahlWerte do
             if Pruef.Messwert[j].FixListItem>0
              then
                if AnSatz.Teil[j].FixListeNr=ListNr // hier nur die aus dieser Liste
                  then Alt4Preis:=Alt4Preis+MetallPreis(ListNr,Pruef.Messwert[j].FixListItem);

          ParaItemStl.Free;
          ParaStl.Free;
        end;
      r:=Alt3Preis;
      if (Alt1Preis>0) and (Alt1Preis<r)
        then r:=Alt1Preis;
      if (Alt2Preis>0) and (Alt2Preis<r)
        then r:=Alt2Preis;
      if (Alt4Preis>0) and (Alt4Preis<r)
        then r:=Alt4Preis;

      {r:=0;  // ehemalige Routine ohne Suche nach Parameter-Pakete
      for j:=1 to AnSatz.AnzahlWerte do
        if Pruef.Messwert[j].FixListItem>0
          then r:=r+Metallpreis(AnSatz.Teil[j].FixListeNr,Pruef.Messwert[j].FixListItem);}
      Result:=r;
    end;
    procedure AddZeile(ArtNr:integer; st:string; Preis:real; notusedFlag,PaketFlag:boolean; ze:integer);
    var MaxRabatt : integer;
        d : TTag;
    begin
      Clear(AuSatz,Sizeof(AuSatz));
      SetStr('',AuSatz.Einheit,Sizeof(AuSatz.Einheit));
      SetStr(st,AuSatz.Bezeichnung,Sizeof(AuSatz.Bezeichnung));
      AuSatz.StrukturKey:=PrSatz.StrukturKey;  // ab 26.04.2011 je nach Probeneingruppierung
      AuSatz.LaNummer:=ArtNr;
      AuSatz.Einzelpreis:=Preis;
      d:=PrSatz.PruefAuftrag[ze].PbLfd;
      if PaketFlag
        then if (ArtNr<>0) or (Preis<>0) then AuSatz.PaketFlag:=1; // 26.03.2010
      if Preis<>0
        then
          begin
            AuSatz.Menge:=1;
            AuSatz.RabattProzentAlt:=0; // unbenutzt
            AuSatz.RabattProzentNeu:=0; // 15.03.2018 statt KuSatz.RabattProzent_alt;
            if KuSatz.RabattProzent_Neu<>0
              then AuSatz.RabattProzentNeu:=KuSatz.RabattProzent_Neu;
            if PaketFlag
              then MaxRabatt:=PaketSatz.MaxRabatt  // neu ab 02.03.2013
              else MaxRabatt:=AnSatz.MaxRabatt;
            if MaxRabatt=255
              then AuSatz.RabattProzentNeu:=0
              else
            if MaxRabatt>0
              then if AuSatz.RabattProzentNeu>MaxRabatt then AuSatz.RabattProzentNeu:=MaxRabatt;
            AuSatz.MwstKz:=KuSatz.MwstKz; // 0 oder 1
            if AuSatz.MwstKz>1 then AuSatz.MwstKz:=1; // nichts anderes zulassen
            // 20.06.2020 Steuer umsetzen!! 1->3 19 / 16
            if (AuSatz.MwstKz=1) and (d>=DatumGeti(1,7,2020)) and (d<=DatumGeti(31,12,2020))
              then AuSatz.MwstKz:=3; // aus 19% mache 16%
            if PaketFlag and (AuSatz.MwstKz>0)
              then  // prüfen, welches MWStKz diesmal genommen werden muss
                begin
                  AuSatz.MwstKz:=1;
                  if PaketMwst16 then AuSatz.MwstKz:=3; // statt der üblichen 19% wird auf 16% umgeschaltet
                end;
            if AuSatz.RabattProzentNeu<>0
              then Preis:=Round(Preis-Round(Preis*AuSatz.RabattProzentNeu/100));
            AuSatz.GesamtNetto:=Val64(Rdm(Preis));
            if AuSatz.MwstKz=0
              then AuSatz.GesamtBrutto:=AuSatz.GesamtNetto
              else AuSatz.GesamtBrutto:=Val64(Rdm(Preis*(100+Fix.FixData.MwStSatz[AuSatz.MwstKz])/100));
            AnzahlPos:=AnzahlPos+1;
          end;
      st:=Stri(AuSatz.LaNummer)+';'; if AuSatz.PaketFlag=1 then st:='P'+st;
      st:=st+Strr(AuSatz.Menge)+';';
      st:=st+Rdms(AuSatz.Einzelpreis)+';';
      st:=st+Rdm64(AuSatz.RabattPreis)+';';
      st:=st+Rdm64(AuSatz.GesamtNetto)+';';
      st:=st+Rdm64(AuSatz.GesamtBrutto)+';';
      st:=st+Stri(AuSatz.MwstKz)+';';
      if AuSatz.MwstKz in [1..3]
        then st:=st+Strr(Fix.FixData.MwStSatz[AuSatz.MwstKz])+';'
        else st:=st+Strr(0)+';';
      st:=st+Strr(AuSatz.RabattProzentNeu)+';';
      st:=st+Strip(AuSatz.Bezeichnung);
      BuchStl.Add(st);
      //ms.Write(AuSatz,Sizeof(AuSatz));
    end;
    procedure Paketdurchsuchen;
    var i,j,k,l,ze,pn,sn,jp : integer;
        b,found : boolean;
        r : real;
        st,sh : string;
        harr : array [1..15] of integer;
        harn : array [1..15] of integer;
        Stl : TStringlist;
    begin
      Clear(PaketArr,Sizeof(PaketArr));
      Stl:=TStringlist.Create;
      PaketVz.FirstInt(pn,sn,found);
      while found do
        begin
          LoadPaket(sn,PaketSatz);
          if pn<>PaketSatz.Nummer
            then ZurInfo('Fehler in den Paketen: gesucht='+Stri(pn)+' gefunden='+Stri(PaketSatz.Nummer));
          j:=0;
          for i:=1 to 15 do if PaketSatz.AnalyseArr15[i].e[1]>0 then j:=j+1;
          b:=false;
          for i:=1 to 10 do if PaketSatz.NurKunde[i]>0 then b:=true;  // einschränkung vorhanden
          // 08.06.2019 den niedrigsten möglichen VK-Preis finden, falls mehrere Pakete möglich sind
          jp:=1;
          if (KuSatz.PreisKategorie in [1..3]) and (KuSatz.PreisKategorie>jp)
            then jp:=KuSatz.PreisKategorie;
          sh:=Rdms(PaketSatz.VkPreis[jp]);   // Preis 1, 2 oder 3 nehmen, 12.06.2019 zum Sortieren verwenden
          i:=Pos('.',sh); if i>0 then Delete(sh,i,1);
          i:=Pos(',',sh); if i>0 then Delete(sh,i,1);
          i:=99999999-Vali(sh);  // bedingt, dass max. 999999.99 EUR pro Paket berechnet werden dürfen
          sh:=Rights('00000000'+Stri(i),8);  // der niedrigste Preis steht nach dem Sort oben!
          if b // evtl. nicht nehmen
            then
              for i:=1 to 10 do if PaketSatz.NurKunde[i]=KuSatz.Nummer then b:=false;
          if b=false
            then // 15.02.2011 eingeschränkt um Kundennummer, false=ohne Einschränkung
              Stl.Add(Rights('0'+Stri(j),2)+sh+Rights('00000000'+Stri(pn),8));  // 08.06.2019 sh erweitert um Rückwärts-Preis
          PaketVz.NextInt(pn,sn,found);
        end;
      Stl.Sort;  // enthält alle Pakete, die für diesen Kunden erlaubt sind (ohne-Kundeneinschränkung und nur-für-diesen-Kunden)
      //Stl.SaveToFile(NormDirVz+'Lafaktu\PaketStl.txt'); // 12.06.2019 testweise
      for k:=Stl.Count-1 downto 0 do // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket), erst ohne=1 dann mit=0 Kundeneinschränkung 08.06.2019
        begin   // prüfe ein Paket, ob es vorhanden ist
          GetPaket(ValNr(Copy(Stl[k],11,8)),PaketSatz);   // 10 stellen vorweg wg. Sort: Anz.Analysen + Preis.rückwärts
          Clear(harr,Sizeof(harr));
          Clear(harn,Sizeof(harn));
          for j:=1 to 15 do
            begin
              harr[j]:=-1; // muss nicht vorhanden sein, nicht definiert
              if PaketSatz.AnalyseArr15[j].e[1]>0
                then
                  begin
                    harr[j]:=0;  // nicht vorhanden, ist zu suchen
                    for ze:=1 to MaxPruefAuftrag do
                      if PaketArr[ze].PaketNr=0  // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
                      then
                      if PrSatz.PruefAuftrag[ze].Art>0
                      then
                      if (PrSatz.PruefAuftrag[ze].Status in [0,1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
                       then
                        if PrSatz.PruefAuftrag[ze].PaNr=PaNr
                        then
                         for l:=1 to 10 do  // 10 oder-Verknüpfungen möglich
                          if (PrSatz.PruefAuftrag[ze].Art div 10)=(PaketSatz.AnalyseArr15[j].e[l] div 10)
                            then
                              begin
                                harr[j]:=PaketSatz.Nummer;
                                harn[j]:=ze;
                              end;
                  end;
            end;
          b:=true;
          for i:=1 to 15 do if harr[i]=0 then b:=false;
          if b
            then
              begin
                j:=0;
                for i:=1 to 15 do
                  if harr[i]>0
                    then
                      begin
                        ze:=harn[i];
                        PaketArr[ze].PaketNr:=PaketSatz.Nummer;
                        j:=j+1;
                        PaketArr[ze].lfdNr:=j;  // zur Kennung, nur bei 1 wirklich anzeigen
                        st:=GetPiKey(PrSatz.PruefAuftrag[ze].PBDat,PrSatz.PruefAuftrag[ze].PBLfd);
                        SetStr(st,PaketArr[harn[i]].pbnr,Sizeof(PaketArr[harn[i]].pbnr));
                      end;
              end;
        end;
      Stl.Free;
    end;
    begin
      i:=ProbPiVz.ReadStr(calls.GetPiKey(PiDat,PiLfd));   // ich gehe davon aus, dass diese Probe noch nicht im Archiv steht!
      LoadProbe(i,PrSatz);
      GetKunde(PrSatz.KundenNummer0,KuSatz);
      if BuchStl=nil
        then BuchStl:=TStringlist.Create;
      BuchStl.Clear;  // diese Stringliste liefert alle Buchungen, die auftreten werden, mit Labcode/Paketnr,Preis usw.
      if PaNrStl=nil
        then PaNrStl:=TStringlist.Create;
      PaNrStl.Clear;  // diese Stringliste liefert alle PA-Nummern und den Separator | und die Anzahl der Posten dazu
      PrSatz.PiDat:=DatumVali(DatumStri(PrSatz.PiDat));
      for i:=1 to MaxPruefAuftrag do
        PrSatz.PruefAuftrag[i].PBDat:=DatumVali(DatumStri(PrSatz.PruefAuftrag[i].PBDat));
      for ze:=1 to MaxPruefAuftrag do
        if PrSatz.PruefAuftrag[ze].Art>0
          then
            if (PrSatz.PruefAuftrag[ze].Status in [0,1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
              then
                if PaNrStl.IndexOf(Stri(PrSatz.PruefAuftrag[ze].PaNr))=-1
                  then PaNrStl.Add(Stri(PrSatz.PruefAuftrag[ze].PaNr));    // kann auch 0 sein, falls noch nicht belegt
      n64:=0;
      AnzahlPAs:=PaNrStl.Count;  // die Zahl der Prüfaufträge insgesamt derzeit in dieser PI
      AnzahlPos:=0;
      for PaSn:=0 to PaNrStl.Count-1 do
       begin
        PaNr:=Vali(PaNrStl[PaSn]);
        z:=0;
          // hier durchsuchen, ob Analysen zum Paket zusammengefasst werden können.
          // Array 1..24/30 mit Paketnummer und Kz für erstmalige Anzeige und wiederholt wg. PB-Nr
          // aufbauen, mit denselben Prüfkriterien wie unten
          // erst kurz vor dem Ausdruck unten ersetzen und anderen Text nehmen
          PaketDurchsuchen; // 26.03.2010 baut Array auf, versucht Paketpreise zu ermitteln

          for ze:=1 to MaxPruefAuftrag do
            if PrSatz.PruefAuftrag[ze].Art>0
             then
              if (PrSatz.PruefAuftrag[ze].Status in [0,1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
               then
                begin
                  if PrSatz.PruefAuftrag[ze].PaNr=PaNr
                    then
                      begin
                        LoadAnalyseart(AnalyseVz.ReadInt(PrSatz.PruefAuftrag[ze].Art),AnSatz);
                        if AnSatz.Nummer<>PrSatz.PruefAuftrag[ze].Art
                          then ZurInfo('Fehler bei Analysenart: gesucht='+Stri(PrSatz.PruefAuftrag[ze].Art)+'  gefunden='+Stri(AnSatz.Nummer));
                        // hier prüfen, ob Teil eines Paket und ob 1.Zeile oder Folgezeile
                        // anders darstellen, textlich anders aufbereiten, PB-Nrn aufzählen
                        // zwei Wege daraus machen, a) den neuen, b) den alten unverändert lassen
                      if PaketArr[ze].PaketNr<>0
                      then  // Paket verwenden
                       begin
                        if PaketArr[ze].lfdNr=1
                        then
                         begin
                          GetPaket(PaketArr[ze].PaketNr,PaketSatz);
                          if PaketArr[ze].PaketNr<>PaketSatz.Nummer
                            then ZurInfo('Fehler bei Paketen: gesucht='+Stri(PaketArr[ze].PaketNr)+'  gefunden='+Stri(PaketSatz.Nummer));
                          j:=1;
                          if (KuSatz.PreisKategorie in [1..3]) and (KuSatz.PreisKategorie>j)
                            then j:=KuSatz.PreisKategorie;
                          r:=PaketSatz.VkPreis[j];  // Preis 1, 2 oder 3 nehmen
                          PaketMwst16:=false;
                          Addzeile(PaketSatz.Nummer,Strip(PaketSatz.Kuerzel),r,false,true,ze);  // Rest einfügen und Preis
                          n64:=n64+Val64(Rdm(r)); // der Nettopreis wird hier eingerechnet
                          z:=z+1;  // Posten zählen
                         end; // nur bei lfd=1 anzeigen, nicht die Folgepunkte
                       end  // Paketpreis verwendet
                      else  // kein Paketpreis verwendet
                       begin
                        b:=false;
                        i:=PruefVz.ReadStr(GetPruefKey(PrSatz.PIDat,PrSatz.PILfd,ze));
                        ReadDatenSatz(fPruef,i,PruefSatz);
                        for j:=1 to AnSatz.AnzahlWerte do
                          if PruefSatz.Messwert[j].FixListItem>0 then begin b:=true; break; end;
                        j:=1;
                        if (KuSatz.PreisKategorie in [1..3]) and (KuSatz.PreisKategorie>j)
                          then j:=KuSatz.PreisKategorie;
                        if b // Schwermetalle usw
                          then j:=1;      // grundsätzlich hier den ersten Preis nehmen. wg. Max s.u.
                        r:=AnSatz.VkPreis[j];  // Preis 1, 2 oder 3 nehmen
                        if Round(r)=0
                          then ZurInfo('Möglicher Fehler bei Analyseart Nr. '+Stri(AnSatz.Nummer)+' : Preis-Nr.'+Stri(j)+' ist Null!');
                        r:=r+SucheMetallpreis(AnSatz,PruefSatz); // 25.07.2015 incl. Paketsuche
                        if b // eigentlich nur bei Mineralien
                             // hier Kennzeichen für nach-oben-begrenzen-auf-VK3 einbauen
                          then
                            if AnSatz.VkPreis[3]>AnSatz.VkPreis[1]
                              then
                                if r>AnSatz.VkPreis[3]
                                  then r:=AnSatz.VkPreis[3]; // 27.05.09 begrenzt
                        Addzeile(AnSatz.Nummer,Strip(AnSatz.LangtextD),r,false,false,ze);  // Rest einfügen vom Text, evtl. Preis
                        n64:=n64+Val64(Rdm(r));
                        z:=z+1;  // Posten zählen
                       end;  // kein Paketpreis verwendet
                      end;
                end;
        PaNrStl[PaSn]:=PaNrStl[PaSn]+'|'+Stri(z);
       end;
      Endbetrag:=n64/100;  // der Gesamt-Nettobetrag wird zurückgeliefert
    end;

function ZugriffKomplettName:string;
begin
  result := Trim(Trim(Zugriff.Vorname) + ' ' + Trim(Zugriff.Nachname));
end;

procedure LadisSaveToFile(aText : TStrings; aFileName :string = 'Sql.txt');
begin
  if Main.prpDevMode  then
    aText.SaveToFile(aFileName);
end;

procedure LadisSaveToFile(const aText : string; aFileName :string = 'Sql.txt');
var
  mTextListe : TStringlist;
begin
  mTextListe := TStringlist.Create;
  try
    mTextListe.Add(aText);
    LadisSaveToFile(mTextListe, aFileName);
  finally
    mTextListe.Free;
  end;
end;


procedure InitPaket();
var
  pn, sn : Integer;
  found: Boolean;
  mPaketSatz : PaketType;
begin
  LadisMessage('InitPaket wird nicht ausgeführt!');
exit;
  PaketVz.FirstInt(pn, sn, found);
  while found do
  begin
    LoadPaket(sn, mPaketSatz);
    mPaketSatz.Aktiv := true;
    SavePaket(sn,mPaketSatz);
    PaketVz.NextInt(pn, sn, found);
  end;
  LadisMessage('Paket-Init done!');
end;

procedure SetzeGenehmigt();
var
  pn, sn, i, mFileSize : Integer;
  found: Boolean;
  mProbensatz : ProbenType;
begin
 mFileSize := fFilesize(fProben);

  for sn := 1 to mFileSize-1
  do begin
    LoadProbe(sn, mProbensatz);
    for I := 1 to Length(mProbensatz.PruefAuftrag)
    do mProbensatz.PruefAuftrag[i].Genehmigt := 1;
    SaveProbe(sn,mProbensatz);
  end;

//  ProbenVz.FirstInt(pn, sn, found);
//  while found do
//    ProbenVz.NextInt(pn, sn, found);

//  for nr:=1 to mFileSize-1
//  do begin
//    LoadErgebnis(nr,mLadisErgebnis);
//    Info.Up;
//    if (mLadisErgebnis.Nummer > 0)
//    then begin
//      mErgebnis := TErgebnisEx.Create;
//      //mLadisErgebnis.Nummer stellt die Satznummer dar.
//      //Diese wird als Referenz für die Darstellungsmethode in den Analysen verwendet.
//      //Normalerweise muss der Wert gleich „nr“ sein.
//      //mErgebnis.SatzNr auf mLadisErgebnis.Nummer, um später vergleichen zu können.
//      mErgebnis.SatzNr := mLadisErgebnis.Nummer;
//      mErgebnis.LadisErgebnis := mLadisErgebnis;
//      mErgebnisListe.Add(mErgebnis);
//    end; //if
//  end;//for
end;

procedure LoescheUngueltigeErgebnisDaten();
var
  mLadisErgebnis : ErgebnisType;
  mErgebnis : TErgebnisEx;
  mErgebnisListe : TErgebnisListe;
  mFound : Boolean;
  sn,mx, i : Integer;
  Info : TInfoTextanzeige;
  mParaFound : Boolean;
  nr, mFileSize: Integer;
  mAnalysenSuchListe : TAnalysenListe;
  mAnalysenManager: TAnalysenManager;
  mAnalyse : TAnalyse;
  mLadisAnalyse : AnalyseType;
  j: Integer;
  mProtokoll : TStringlist;
  s : string;
begin
  mParaFound := false;
  for I := 1 to ParamCount
  do begin
    if Paramstr(i) = '/CLEAN_RESULTS' then
    begin
      mParaFound := true;
      break;
    end;
  end;

  if not mParaFound
  then exit;

  mProtokoll := TStringlist.Create;
  mAnalysenManager := TAnalysenManager.Create;
  mAnalysenSuchListe := TAnalysenListe.Create;
  mErgebnisListe := TErgebnisListe.Create;
  Info := TInfoTextanzeige.Create(nil);
  try
    // Backups erstellen
    s := TDatei.StaticUniqueFileName(NormDirVz, 'ERGEBNIS', 'DES', TUniqueFileTyp.uqfDateTime);
    TFile.Copy(NormDirVz + 'ERGEBNIS.DES',s);
    mProtokoll.Add(Format('Kopie von ERGEBNIS.DES mit Namen %s erstellt',[s]));

    s := TDatei.StaticUniqueFileName(NormDirVz, 'DEFANALY', 'DES', TUniqueFileTyp.uqfDateTime);
    TFile.Copy(NormDirVz + 'DEFANALY.DES', s);
    mProtokoll.Add(Format('Kopie von DEFANALY.DES mit Namen %s erstellt',[s]));
    //Leerzeile
    mProtokoll.Add('');

    mFileSize := fFilesize(fErgebnis);
    Info.SetMax(mFileSize-1,'Ergebnis prüfen');

    for nr:=1 to mFileSize-1
    do begin
      LoadErgebnis(nr,mLadisErgebnis);
      Info.Up;
      if (mLadisErgebnis.Nummer > 0)
      then begin
        mErgebnis := TErgebnisEx.Create;
        //mLadisErgebnis.Nummer stellt die Satznummer dar.
        //Diese wird als Referenz für die Darstellungsmethode in den Analysen verwendet.
        //Normalerweise muss der Wert gleich „nr“ sein.
        //mErgebnis.SatzNr auf mLadisErgebnis.Nummer, um später vergleichen zu können.
        mErgebnis.SatzNr := mLadisErgebnis.Nummer;
        mErgebnis.LadisErgebnis := mLadisErgebnis;
        mErgebnisListe.Add(mErgebnis);
      end; //if
    end;//for

    fClose(fErgebnis);

   // Ergebnis-Datei löschen
    DeleteFile(NormDirVz + 'ERGEBNIS.DES');

    // Ergebnis-Datei neu erstellen.
    fAssign(fErgebnis,NormDirVz+'ERGEBNIS.DES',SizeOf(mLadisErgebnis));
    if fFileSize(fErgebnis)=0
    then begin
      Clear(mLadisErgebnis,SizeOf(mLadisErgebnis));
      fSeek(fErgebnis,0);
      fWrite(fErgebnis,mLadisErgebnis);
    end;

    mAnalysenManager.FuelleAnalysenListeAusLadis(false); // false => Auch inaktive laden
    mAnalysenManager.AnalysenListe.SortErgebnisDarstellung;

    for I := 0 to mErgebnisListe.Count-1
    do begin
      mErgebnis := mErgebnisListe[i];
      mLadisErgebnis := mErgebnis.LadisErgebnis;
      mAnalysenSuchListe.Clear;
      // Liste der Analysen mit der ErgebnisDarstellungs-Nummer = mLadisErgebnis.SatzNr laden
      mAnalysenManager.AnalysenListe.FindErgebnisDarstellung(mErgebnis.SatzNr, mAnalysenSuchListe);
      // mLadisErgebnis.Nummer auf i + 1 setzen.
      mLadisErgebnis.Nummer := i+1;
      // Jetzt die ErgebnisDarstellung-Nummer in den gefunden Analysen
      // aus der mAnalysenSuchListe auf die mLadisErgebnis.Nummer setzen.
      // Die ErgebnisDarstellung-Nummer kann, aber muss sich nicht geändert haben.
      for j := 0 to mAnalysenSuchListe.Count-1
      do begin
        mAnalyse := mAnalysenSuchListe[j];
        mLadisAnalyse := mAnalyse.LadisAnalyse;
        mProtokoll.Add(Format('Analyse-Nr: %-8d Analyse-Name: %-30s --- Alte Ergebnis-Nr: %-8d Neue Ergebnis-Nr: %-8d',
                       [mLadisAnalyse.Nummer,
                        Strip(mLadisAnalyse.Oberbegriff),
                        mLadisAnalyse.ErgebnisDarstellung,
                        mLadisErgebnis.Nummer
                        ]));
        // Wenn die Nummern gleich sind, sofort zur nächsten Analyse gehen
        if (mLadisAnalyse.ErgebnisDarstellung = mLadisErgebnis.Nummer)
        then continue;

        mLadisAnalyse.ErgebnisDarstellung := mLadisErgebnis.Nummer;
        mAnalyse.LadisAnalyse := mLadisAnalyse;
        mAnalyse.SaveAnalyseArt;
      end; //for
      // Jetzt das Ergebnis speichern.
      SaveErgebnis(mLadisErgebnis.Nummer, mLadisErgebnis);
    end;

    // Protokoll speichern
    mProtokoll.SaveToFile('Analysen-ErgebnisDarstellung.txt');
    fClose(fErgebnis);
  finally
    mProtokoll.Free;
    mAnalysenManager.Free;
    mAnalysenSuchListe.Free;
    mErgebnisListe.Free;
    Info.Close;
  end;
end;

{s. d. g.}
end.


