{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.05.1998
  Stand  : 16.06.2000
  allgemeine Prozeduren und Funktionen, Umrechnungen, Erleichterungen,
  Definition globaler Typen und Variablen}

//Historie:
//MD 07.11.2011 Funktion NoSemikolon
//MD 14.11.2011 Funktion Decodestruktur
//MD 28.11.2011 Neue Funktion NRound
//MD 01.02.2012 Funktion NoKomma
//MD 08.02.2012 Funktion ParseDatum
//MD 23.02.2012 Neue Druckernummer 8 eingeführt
//MD 27.03.2012 Traceroutine geändert
//MD 03.05.2012 Neue Funktion GetStr
//MD 12.09.2013 Neue funktion MakeUniDate
//MD 03.12.2013 Neue Funktion LandausLandKz
//XF 09.02.2015 Neue TraceOut procedure
//XF 15.03.2016 Neue procedure GetStrCRLFTAB(var Ziel:astring; var Quelle; l_Quelle:integer);
//MS 27.03.2020 function GetStrEx(var Quelle; l_Quelle:integer);

unit Sonstig;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Menus, ComCtrls, Buttons, Printers, Mask, Typen, MVz, Druck1, JPeg,
  DateUtils, Math, StrUtils;

{const MaxPruefAuftrag = 30;
      MaxPruefItems   = 60; }
type
{  PBoolean = ^Boolean;
  PInteger = ^Integer;
  PByte    = ^Byte;
  PString  = ^String;
  TBitmapw = Graphics.TBitmap;
  char2 = array [1..2] of char;
  char3 = array [1..3] of char;
  char4 = array [1..4] of char;
  char5 = array [1..5] of char;
  char6 = array [1..6] of char;
  char7 = array [1..7] of char;
  char8 = array [1..8] of char;
  char9 = array [1..9] of char;
  char10 = array [1..10] of char;
  char11 = array [1..11] of char;
  char12 = array [1..12] of char;
  char15 = array [1..15] of char;
  char16 = array [1..16] of char;
  char20 = array [1..20] of char;
  char25 = array [1..25] of char;
  char27 = array [1..27] of char;
  char30 = array [1..30] of char;
  char32 = array [1..32] of char;
  char35 = array [1..35] of char;
  char40 = array [1..40] of char;
  char48 = array [1..48] of char;
  char50 = array [1..50] of char;
  char60 = array [1..60] of char;
  char75 = array [1..75] of char;
  char80 = array [1..80] of char;
  char100= array [1..100] of char;
  char255= array [1..255] of char;
  TTag       = word;
  TTime      = word;
  TMonatJahr = word;
  TKoordinaten = record x,y : smallint; end;
  TCountArray = array [1..7] of integer;
  TMethod = procedure of object;  }
  InArrType    = array [0..300] of record       // 0.Element=MaxIn
                               Sender : TWinControl;
                               PageIndex : Integer;
                               InputArt  : byte;
                             end;
//  SprachenArrayType = array [0..10000] of ansistring;

  // MS 03.07.2020
  TMwstSatz = array[1..3] of real;

  WFixType =  record
                  Gestartet       : boolean;
                  JobKoordinate   : array [1..50] of TKoordinaten;
                  KennwKoord      : TKoordinaten;
                  MainKoord       : TKoordinaten;
                  DruckFrageKoord : TKoordinaten;
                  SysKoord        : TKoordinaten;
                  Probe1Koord     : TKoordinaten;
                  Probe1KoGross   : TKoordinaten;
                  Probe2Koord     : TKoordinaten;
                  Probe3Koord     : TKoordinaten;
                  IsdnEftKoord    : TKoordinaten;
                  Kunden1Koord    : TKoordinaten;
                  Kunden1KoGross  : TKoordinaten;
                  IsdnInfoKoord   : TKoordinaten;
                  Kunden2Koord    : TKoordinaten;
                  Zeit1Koord      : TKoordinaten;
                  Zeit1KoGross    : TKoordinaten;
                  DefAn1Koord     : TKoordinaten;
                  DefAn1KoGross   : TKoordinaten;
                  DruckerOffset   : array [1..8] of TKoordinaten;
                  Archiv1Koord    : TKoordinaten;
                  Archiv1KoGross  : TKoordinaten;
                  Liefer1Koord    : TKoordinaten;
                  Liefer1KoGross  : TKoordinaten;
                  Liefer2Koord    : TKoordinaten;
                  Adress1Koord    : TKoordinaten;
                  Adress1KoGross  : TKoordinaten;
                  Adress2Koord    : TKoordinaten;
                  MemoTextKoord   : TKoordinaten;
                  MemoTextKoGross : TKoordinaten;
                  DefFp1Koord     : TKoordinaten;
                  DefFp1KoGross   : TKoordinaten;
                  DefFp2Koord     : TKoordinaten;
                  Struk1Koord     : TKoordinaten;
                  Struk1KoGross   : TKoordinaten;
                  Struk2Koord     : TKoordinaten;
                  GridAuswKoord   : TKoordinaten;
                  Leg1Koord       : TKoordinaten;
                  Leg1KoGross     : TKoordinaten;
                  Leg2Koord       : TKoordinaten;
                  GridAuswKoGross : TKoordinaten;
                  Probe1aKoord    : TKoordinaten;  // 09.01.2016 ES
                  Probe1aKoGross  : TKoordinaten;
                  KRes1           : array [1..14] of TKoordinaten;
                  PrintSofort     : boolean;   // Print oder Preview wählen
                  DruckerAnschluss: array [1..8] of char50;
                  eMailVerzeichnis: char50;    // Prüfberichte als RTF speichern in ...
                  LastUpdateVz    : char50;    // Update vorbereiten aus...
                  UserName        : char20;
                  Reserve2        : byte;
                  LastBackupLW    : AnsiChar;  // für Datensicherung
                  KKPrintSofort   : boolean;   // Print oder Preview wählen
                  Hintergrund     : byte;      // 0=ohne, 1=mit Bild, 2=nur grau
                  IsdnIgnore      : byte;      // 0=Fritz,1=Teles, Anz.Stellen
                  ErfassKuerzel_  : char10;    // Erfassungskuerzel, ehem. eigene Rufnr für ISDN-Remote
                  KundenAnzeigeArt: byte;
                  LieferAnzeigeArt: byte;
                  AdressAnzeigeArt: byte;
                  Probe1Neuaufbau : byte;      // ab 17.01.2004
                  AnalyseAnzeigeArt: byte;     // ab 15.06.2004
                  DruckerGrafikArt: array [1..2] of byte; // ab 13.01.2009 0=doppelt, 1=Bild, 2=Bildalternativ
                  Reserve         : array [1..8] of byte;
              end;

  // MS 20.09.2022
  // Herr Suhling hat diesen Daten-Typ am 20.09.2022 gesendet.
  // Er unterscheidet sich von dem, der in Ladis verwendet wird.
  // Ich habe ihn von FixType zu LafaktuFixType umbenannt.
  LafaktuFixType =   record
                  DatenVersionNr  : byte;      // einen Umstieg erleichtern
                  LastGutschriftNr: integer;   // autom. per Programm
                  LastRechnungNr  : integer;   // autom. per Programm
                  InclPreise      : integer;   // per Setflag nur incl. setzen
                  RechForm1 : record
                                 ArtSpalte : byte;
                                 TextSpalte : byte;
                                 MengeSpalte : byte;
                                 EinheitSpalte : byte;
                                 EinzelSpalte : byte;
                                 RabattEuroSpalte : byte;
                                 RabattProzentSpalte : byte;
                                 RabattEinrechnen : byte;
                                 EinzelVerbergen : byte;
                                 AdresseX : byte;
                                 AdresseY : byte;
                                 FormularNr : byte;
                                 MaxZeilen1 : byte;
                                 MaxZeilen2 : byte;
                                 ReNrArt    : byte;
                                 Reserve : array [1..13] of byte;
                             end;
                  RechForm2 : record
                                 ArtSpalte : byte;
                                 TextSpalte : byte;
                                 MengeSpalte : byte;
                                 EinheitSpalte : byte;
                                 EinzelSpalte : byte;
                                 RabattEuroSpalte : byte;
                                 RabattProzentSpalte : byte;
                                 RabattEinrechnen : byte;
                                 EinzelVerbergen : byte;
                                 AdresseX : byte;
                                 AdresseY : byte;
                                 FormularNr : byte;
                                 MaxZeilen1 : byte;
                                 MaxZeilen2 : byte;
                                 ReNrArt    : byte;
                                 Reserve : array [1..5] of byte;
                             end;
                  Reserve2        : array [1..60] of byte;
                  Ueberschrift    : char48;    // für alle Listen usw.
                  LetztesPrgDat   : TTag;      // letzter Programmstart war mit..
                  Sicherheitsberechnung : byte;// 0=aktiv, 1=deaktiviert
                  LastAbschlussJahr : word;    // das letzte, endgültig geschlossene Jahr
                  Kostenart       : byte;      // 0-3
                  LastAngebotNr   : integer;   // autom. per Programm
                  UeberschriftCrc : word;      // über die Überschrift berechnen
                  MwstSatz        : array [1..3] of real;
                  MwstKz          : array [1..3] of byte;
                  Erloeskonto     : array [0..3] of integer;
                  FibuArt         : byte;
                  FibuDatei       : char40;
                  Reserve3        : array [1..184] of byte;

                  LegitimKey      : array [1..9,1..2] of char10; // zwei pro Leg.
                  PrgLeg          : array [1..100] of word; // Leg. als Bitmap
                  Reserve4        : array [1..23] of byte;
                  Technisch       : boolean;
                  NetzWerk        : boolean;
                  NovellServer    : boolean;
                  ReserveFlags    : array [1..10] of boolean;
                  Kennwort        : array [1..9,1..2] of char10;
                  Statistik       : array [1..10] of integer;
                  KostenHauptgrp  : array [1..9] of char20;
                  BuchungsTabelleAb : array [1..20] of TMonatJahr;
                  BuchungsTabelleNr : array [1..20] of byte;
                  SchnellbuchGruppe : array [1..30] of char30;
                  SofortBuchungen : array [1..9] of word;
                  SofortBuchungText : array [1..9] of char10;

                  reserve : array [2334..5000] of byte;
                end;

  FixType =   record
                  DatenVersionNr  : byte;      // einen Umstieg erleichtern
                  Reserve1 : array [1..128] of byte;
                  Ueberschrift    : char40;    // für alle Listen usw.
                  LetztesPrgDat   : TTag;      // letzter Programmstart war mit..
                  Reserve2        : array [1..8] of byte;
                  UeberschriftCrc : word;      // über die Überschrift berechnen
                  Reserve2a       : array [1..264] of byte;

                  UeberFormBetrNr : integer;
                  LegitimKey      : array [1..9,1..2] of char10; // zwei pro Leg.
                  PrgLeg          : array [1..100] of word; // Leg. als Bitmap
                  Reserve4        : array [1..20] of byte;
                  BarcodePb       : byte;  // 0=nein, 1=ja, mit PB-Barcode
                  AkkreditLogo    : byte;  // 0=nicht, 1=angedruckt, 2=angedruckt bei Akk.
                  AnzTerminTage   : byte;  // 5 Tage als Standard
                  Technisch       : boolean;
                  NetzWerk        : boolean;
                  NovellServer    : boolean;
                  ReserveFlags    : array [1..10] of boolean;
                  //KopfVerwaltung  : array [1..1200] of byte;
                  FormularVerwaltung  : array [1..15] of record
                                            gueltigab : TTag;
                                            PbDru : record D1,D2,E1,E2 : word; end;
                                            PbPdf : record D1,D2,E1,E2 : word; end;
                                            AIDru : record D1,D2,E1,E2 : word; end;
                                            AIPdf : record D1,D2,E1,E2 : word; end;
                                            ZBDru : record D1,D2,E1,E2 : word; end;
                                            ZBPdf : record D1,D2,E1,E2 : word; end;
                                            Reserve : array [51..80] of byte;
                                        end;
                  Kennwort        : array [1..9,1..2] of char10;
                  Statistik       : array [1..10] of integer;
                  VorgabeTemp     : char5;
                  VorgabeSicht    : char10;
                  VorgabeSicherung: word;
                  VorgabeLagerort : word;
                  Reserve3        : array [1..262] of byte;
                  LastPaNr        : integer;
                  PruefleiterAnwesenheit_: array [1..30] of integer;
                  Reserve5        : array [1..2155] of byte;
                  PostKuerzel     : array [1..200] of byte;
                  ChefKennwort    : char20;
                  Reserve6        : array [1..400] of byte;
                  LebensmittelPruef_ : array [1..200] of byte;
                  PersonalKuerzel_ : array [1..1000] of byte;
                  UnterschriftPruef_ : array [1..1000] of byte;
                  RechForm1 : record
                                 ArtSpalte : byte;
                                 TextSpalte : byte;
                                 MengeSpalte : byte;
                                 EinheitSpalte : byte;
                                 EinzelSpalte : byte;
                                 RabattEuroSpalte : byte;
                                 RabattProzentSpalte : byte;
                                 RabattEinrechnen : byte;
                                 EinzelVerbergen : byte;
                                 AdresseX : byte;
                                 AdresseY : byte;
                                 FormularNr : byte;
                                 MaxZeilen1 : byte;
                                 MaxZeilen2 : byte;
                                 ReNrArt    : byte;
                                 Reserve : array [1..5] of byte;
                             end;
                  // MS 03.07.2020
                  MwstSatz: TMwstSatz;
                  reserve : array [7686..8000
                                   - SizeOf(TMwstSatz)
                                  ] of byte;
                end;
  UeberFormXYType = array [1..40] of record X1,Y1,X2,Y2 : word; end; // *100


function  InputBox(const ACaption, APrompt, ADefault: string): string; // 23.10.2010 überschreibt die Standardfunktion
function  InputBoxE(const ACaption, APrompt, ADefault: string): string; // 14.03.2011 übernimmt bei Abbruch die Vorgabe
// MS 06.07.2023
procedure TraceEx(st:astring; aTracePcNummern: TStringList);
// MS 07.07.2023
procedure LadeTraceNummern(aTraceNummern: TStringlist);
procedure trace(st:astring; aLadeTraceNummern: Boolean = false);                                                    //MD 27.03.2012
function  OffsetStr(var p,q) : string;
procedure Delay(milli:dword);
function  Min(i1,i2:integer) : integer;
function  Max(i1,i2:integer) : integer;
procedure Swap4 (var k; var c);
function  GetTastenCode : string;
function  ConvertDosToWin(st:shortstring) : string;
function  ConvertWinToDos(st:shortstring) : string;
function  Ups      (st:shortstring) : string;
function  NoBlank  (st:string) : string;
function  NoNull   (st:string) : string;
function  NoUmlaute(st:ansistring) : string;
function  NoSemikolon(st:ansistring) : astring;                                 //MD 07.11.2011
function  NoKomma(st:ansistring) : astring;                                     //MD 01.02.2012
function  NoLiteral(st:ansistring; Literal:astring) : astring;                                     //MD 08.02.2012
function  Replace(S, OldPattern, NewPattern: astring;  Flags: TReplaceFlags): astring;
function  DecodeStruktur(StrukString:char11; Quote:Boolean):astring;                               //MD 14.11.2011    //MD 08.06.2012
function  MulStr(Anzahl:integer; Strg:shortstring) : shortstring;
function  Lefts(st:shortstring; l:integer) : shortstring;
function  Rights(st:shortstring; l:integer) : shortstring;
function  StripCRLFTAB(st:astring) : astring;                                   //XF 15.04.2016
function  Strip(st:astring) : astring;
function  LStrip(st:astring) : astring;
function  StrCmp(var s1,s2; l:integer) : integer;
function  Stri(i:integer) : string;
function  Vali(st:shortstring) : int64;
//function  Vali(st:shortstring) : integer;
function  ValNr(st:shortstring) : integer;
//function StrToFloatEx(st:shortstring) : Double;
function  ZeitValiDezimal(st:string) : integer;
function  Strr(r:real) : string;
function  Strr0(r:real) : string;
function  Rdmx(r:real; l:integer) : string;
function  Rdm(r:real) : string;
function  Rdms(r:real) : string;
function  Rdms0(r:real) : string;
function  Rdmk(Len,Nachkomma:integer; r:real) : shortstring;
function  Rdmke(Len,Nachkomma:integer; r:real) : shortstring;
function  Valr(st:shortstring) : real;
function  Val64(st:string) : int64;
function  Rdm64k(i64:int64) : string;
function  Rdm64(i64:int64) : string;
function  Round(r:extended) : real;
function  NRound(r:extended; dec:Integer) : real;                               //MD 28.11.2011
function  RoundTxt(st:String) : string;
function  Space(l:integer) : astring;
function  MakeUniDate(GerDate:String):String;                                    //MD 12.09.2013
procedure Clear(var p; l:integer);
procedure Blank(var p; l:integer);
procedure Setflag (i : integer; var feld);
procedure Clrflag (i : integer; var feld);
function  Isset (i : integer; var feld) : boolean;
function  Freeflag (var feld; MaxNr:integer) : integer;
procedure SetStr(st:astring; var p; l:integer);
procedure GetStr(var Ziel:astring; var Quelle; l_Quelle:integer);               //MD 03.05.2012
procedure GetStrCRLFTAB(var Ziel:astring; var Quelle; l_Quelle:integer);        //XF 15.03.2016
// MS 27.03.2020
function GetStrEx(var Quelle; l_Quelle:integer):string;
procedure SetStlToBuffer(var bufp; mxlen:integer; var Stl:TStringList);
procedure GetStlFromBuffer(var bufp; mxlen:integer; var Stl:TStringList);
function  GetArialTextLen(Schriftgroesse,Fett,Kursiv,Unter : integer; st:string) : real;
function  GetTextZollX(Schriftgroesse:integer; st:string) : real;
function  GetSchriftGroesse(MinGroesse,MaxGroesse: integer; LenInZoll:real; st:string):integer;
procedure StlWordWrap(Schriftgroesse:integer; ZollX:real; var Stl:TStringlist);
function  GetJpegBitmap(fn:string; dx,dy:integer) : TBitmapw;
procedure HoleComputerInfos;
procedure KeyInControl(InArt : integer; var control:integer);
procedure KeyInput(art:integer; var InputKey:char);
procedure IMerkeKeyDown(Sender: TObject; Key: Word; Shift: TShiftState);
procedure IncMonat (var mj : TMonatJahr);
procedure DecMonat (var mj : TMonatJahr);
function  GetMonat (mj : TMonatJahr) : integer;
function  GetJahr  (mj : TMonatJahr) : integer;
function  GetMaxTag(mj : TMonatJahr) : integer;
procedure TeileMonatStr(st:shortstring; var mj : TMonatJahr);
function  GetMonatJahr (st:string) : TMonatJahr;
function  GetMJ(m,j:integer) : TMonatJahr;
function  GetMJausDat(Dat:TTag) : TMonatJahr;
function  GiveMonatStr(mj:TMonatJahr) : string;
function  ZeitStri(Uhr: TTime) : string;
function  ZeitVali(st:string) : TTime;
function  DatumStri(dat: TTag) : string;
function  DatumVali(st:shortstring) : TTag;
function  DatumTest(st:string) : integer;  // Wochentag 0=err, 1=Mo, .., 7=So
function  DatumGeti(t,m,j:integer) : TTag;
function  DatumGetMJ(t:integer; mj:TMonatJahr) : TTag;
function  FormDatum(st:shortstring) : string;
function  KurzDatumStr(DelphiDate:TDateTime) : string;
function  Wochentagnr(t,m,j:integer) : integer; // Wochentag 1=Mo, .., 7=So
function  WochenNr(st:string) : integer; // WochenNr ermitteln 1-53
function  DatumToScanDatum(dat:TTag) : TTag;
function  ScanDatumToDatum(dat:TTag) : TTag;
function  ParseDatum(Dstr:astring):TTag;                                        //MD 08.02.2012
function  TelStringAufbereiten(st:shortstring) : string;
function  AddJob (Form:TForm; Name:string; Lesen0_RW1:integer) : integer;
procedure DelJob (JobNr:integer);
procedure ActJob (JobNr:integer; Form:TForm);
function  GetInArr(Sender:TObject; var InArr: InArrType) : integer;
function  GetInArt(Sender:TObject; var InArr: InArrType) : integer;
procedure CheckJobChange(NetJobNr:integer);
procedure PassMuxe(var c:ansichar);
function  PassMuxs(st:astring) : astring;
procedure SetPrinterNr(WFixNr:integer);
procedure CheckScreenPosition(Form:TForm);
procedure SetScreenPosition(Form:TForm; Koordinaten:TKoordinaten; JobNr:integer);
procedure MerkScreenPosition(Form:TForm; var Koordinaten:TKoordinaten);
procedure SetScreenPosSize(Form:TForm; PosKoord,SizeKoord:TKoordinaten; JobNr:integer);
procedure MerkScreenPosSize(Form:TForm; var PosKoord,SizeKoord:TKoordinaten);
Function LandausLandKz(LandKz: Char3; DE : Boolean): astring;                                        //MD 03.12.2013
procedure TraceOut(ff: astring; st:astring);                                    //XF 09.02.2015
function EinheitUebersetzen(st:string) : string;                                //XF 23.12.2016
function EinheitUebersetzenXml(st:string) : string;//XF 23.12.2016
// MS 20.09.2022
procedure OpenAuftrag(RgArt,Jahr,Nr : integer; var fs : TFileStream);
// MS 20.09.2022
procedure CloseAuftrag(var fs : TFileStream);
// MS 20.09.2022
procedure LoadLager(Nr : integer; var Satz : ArtikelType);
// MS 20.09.2022
procedure OpenJahr(RgArt,Jahr:integer; var fAuftrag:integer; var AuftragNrVz : TMVerz);
// MS 20.09.2022
procedure CloseJahr(Jahr:integer; var fAuftrag:integer; var AuftragNrVz : TMVerz);


type
TFix = class
           procedure Load(aLetztenProgStartPruefen : Boolean = true);
           procedure Save;
           private
           public
           FixData : FixType;
       end;

//**************** Globale Variablen für das ganze Programm *******************
var
  gTraceNummern: TStringlist;
  VMerkeKeyDown : record
                      Sender  : TObject;
                      Key     : word;
                      Shift   : TShiftState;
                      Control : integer;
                  end;
  Legitimation : integer;   // eine Zahl zwischen 1 und 9, 10=Programmierer
  PCnr       : word;        // im Netzwerk eine eindeutige PCnr ermitteln
  Config     : string;      // Konfigurationsstring speichern
  NetWorkFlag: boolean;     // True: Netzwerk mit Sperren usw., False:schneller
  BeraterNr  : byte;        // 0=ISEB, 3=Marh, 7=Görg, 8=Renn, 2=EDV-P 4=Fisch
  MaxProbenZahl  : integer; // Zahl der erlaubten Proben : 1000/5000/10000/50000/100000/1000000
  ScreenWidth,ScreenHeight : integer;

  NetDirVz   : string; // kompletter Pfadname für Netz-IO-Dateien
  NormDirVz  : string; // kompletter Pfadname für Normale Dateien
  OrigDirVz  : string; // kompletter Pfadname für Mandanten-Hauptverzeichnis
  Datum      : char10;      // aktuelles Tagesdatum
  SprachenArray : ^SprachenArrayType;
  VerschluesselFlag : boolean; // globaler Schalter für Verschlüsselung
  LizEintrag1 : astring;
  LizEintrag2 : astring;
  LizEintrag3 : astring;
  LizSprache  : astring;
  LizDezimalKz : integer; // 0=deutsch, 1=englisch in rdm() usw
  cxPI,cxPB,cxPV,cxPA,cxAPI : string[3];   // zur festen Übersetzung, in subs.pas belegt
  cxPIl,cxPBl,cxPVl,cxPAl,cxAPIl : integer; // Länge der Variablen, schneller als Length()
  SprachenDebugFlag : boolean;  // gibt die textnr mit aus
  sLizPrgNummer : astring;


  LastDruckerAnschluss : shortstring; // als globale Variable für SetDruckerNr()
  Fix        : TFix;        // Instanz erzeugen einer einfachen Klasse
  WFix       : WFixType;    // eine Variable nur für diesen PC, eigene Einstellungen
  FStatistik : array [0..10] of integer;   // für verschiedene Zwecke
  JobList    : array [0..100] of record
                               Active : byte;      // Prüfung, wegen Schließen
                               Top,Left : integer; // Formular-Koordinaten
                               Focus: TMethod;  // Zeiger auf SetFocus-Methode
                               Close: TMethod;  // Zeiger auf Close-Methode
                               FormHandle : hWnd;
                               Name : string[40];  // zur Anzeige im Main-Form
                               ReadWriteMode : byte; // autom. schließbar? 1=n
                             end;
  WinTxtCount : integer;
  WinTxt : array [1..40] of astring;  // Anzeige-Feld
  WinTxtUeber : string[60];
  SysInfo : record
                ComputerName : astring;
                WindowsPath  : astring;
                SystemPath   : astring;
                UserName     : astring;
                Files        : integer;
                WinVersion   : integer;
            end;
  Ueberschrift    : string[48];       // nur bei Mandantenversion

  fKunden         : integer;          // Dateivariable für Kundenstamm-Zugriff
  KundenNrVz      : TMVerz;           // Globale Instanz für Verzeichnis
  KundenSuVz      : TMVerz;           // Globale Instanz für Verzeichnis
  KundenNaVz      : TMVerz;           // Globale Instanz für Verzeichnis
  KundenFiVz      : TMVerz;           // Globale Instanz für Verzeichnis
  fLiefer         : integer;          // Dateivariable für Lieferstamm-Zugriff
  LieferNrVz      : TMVerz;           // Globale Instanz für Verzeichnis
  LieferSuVz      : TMVerz;           // Globale Instanz für Verzeichnis
  fAdress         : integer;          // Dateivariable für AdressStamm-Zugriff
  AdressNrVz      : TMVerz;           // Globale Instanz für Verzeichnis
  AdressSuVz      : TMVerz;           // Globale Instanz für Verzeichnis
  fZugriff        : integer;          // Dateivariable für Zugriff-Zugriff
  ZugriffNrVz     : TMVerz;           // Globale Instanz für Zugriff
  ZugriffSuVz     : TMVerz;           // Globale Instanz für Zugriff
  fInfoBlock      : integer;
  InfoVz          : TMVerz;           // Globale Instanz für Verzeichnis
  fInfoDef        : integer;
  fProben         : integer;          // alle Proben hier speichern
  ProbenVz        : TMVerz;           // Ku8+Dat6+Lfd4=18 Direktzugriff
  ProbPiVz        : TMVerz;           // Proben-Eingang Dat6+Lfd4 Schnellzugriff
  ProbPbVz        : TMVerz;           // Proben-Prüfbericht Dat6+Lfd4 Schnellzugriff 2er Scancode
  fPruef          : integer;          // eine Datei für alle Prüfergebnisse
  PruefVz         : TMVerz;           // Dat6+Lfd4+ULfd2=12 Direktzugriff    8er Scancode
  ArMj            : TMonatJahr;       // gerade geöffnetes Archiv
  fArProben       : integer;          // Archivdateien pro Monat, global
  fArPruef        : integer;
  ArProbenVz      : TMVerz;           // Ku8+Dat6+Lfd4=17 Direktzugriff
  ArProbPiVz      : TMVerz;           // Proben-Eingang Dat6+Lfd4 Schnellzugriff
  ArProbPbVz      : TMVerz;           // Proben-Prüfbericht Dat6+Lfd4 Schnellzugriff 2er Scancode
  ArPruefVz       : TMVerz;           // Dat6+Lfd4+ULfd2=12 Direktzugriff    8er Scancode
  fPvProben       : integer;          // alle PVProben hier speichern
  PvProbenVz      : TMVerz;           // Ku8+Dat6+Lfd3=17 Direktzugriff PV
  PvProbPiVz      : TMVerz;           // PV-Proben-Eingang Dat6+Lfd3 Schnellzugriff 05.05.10
  fAvProben       : integer;          // alle AVProben hier speichern
  AvProbenVz      : TMVerz;           // Ku8+Dat6+Lfd4=18 Direktzugriff API
  AvProbPiVz      : TMVerz;           // AV-Proben-Eingang Dat6+Lfd4=10 Schnellzugriff
  fAnalyseart     : integer;          // enthält Prüfauftragsarten
  AnalyseVz       : TMVerz;           // Verzeichnis der Analysearten 3 Bytes
  fMethode        : integer;          // enthält Methoden, in Analysearten verwendet
  MethodeNrVz     : TMVerz;           // Verzeichnis der Methoden
  MethodeSuVz     : TMVerz;           // Verzeichnis der Methoden
  fStruktur       : integer;          // beinhaltet nur die Anzeige-Struktur
  StrukturVz      : TMVerz;           // Struktur-Darstellung 1/2/2/2/3 Ziffern
  fErgebnis       : integer;          // beinhaltet die Ergebnis-Texte-Struktur
  fErgebnistext   : integer;          // beinhaltet die Ergebnistexte-Struktur
  fArchiv         : integer;          // Archiv-Datei wird nur beschrieben und ausgelesen
  LastArchivJahr  : integer;          // Jahreszahl, pro Jahr eine Datei
  fFaktu          : integer;
  FaktuVz         : TMVerz;           // enthält die PA-Nr für schnelle Zugriffe
  PaketVz         : TMVerz;           // Globale Instanz für Verzeichnis
  fPaket          : integer;
  fLager          : integer;          // Dateivariable für Artikel-Zugriff
  LagerNrVz       : TMVerz;           // Globale Instanz für Verzeichnis
  LagerSuVz       : TMVerz;           // Globale Instanz für Verzeichnis

  Zugriff         : ZugriffType;      // eine globale Variable für gerade aktuelle Zugriffserlaubnis

const
  LizVorabPruefsumme : integer=$55AA;
  LizPrgNummer   : char8  = '9999    '; // 11001=Applica, ...
  //zLizenzName  : char48 = 'Applica GmbH, Bremen                            '; //##
  LizLizenzName  : char48 = 'ISEB E. Suhling, Ritterhude                     '; //##
  LizUmfang      : integer = $050200ee;  // vorbelegt. 3.Byte 3Bit=Mand-zahl 5Bit=Berater 4.Byte=frei
  LizVirCheckLen : char4  = 'Vlen';      //##
  LizVirCheckSum : char4  = 'Vsum';      //##
  LizNachCheckWert : integer = $11228844;
  LizVersion     : char4  = '2.10';    // Versionsnummer jeweils nachtragen
                                       // 1.11 bis 31.01.2002, div. Versionen
                                       // 1.12 ab 01.02.2002 mit Unterschrift wählbar
                                       // 2.00 ab 20.12.2002 neue Version LaDIS
                                       // 2.01 ab 22.06.2003 mit Verbesserungen/Bespr.19.06.
                                       // 2.02 ab 18.01.2004 mit Änderungen/Bespr.08.01. Pollen
                                       // 2.03 ab 20.08.2004 mit 3 Kunden pro PI
                                       // 2.04 ab 15.02.2005 mit erweit.Proben
                                       // 2.05 ab 13.02.2005 mit Etikettendrucker, PI-Scan usw.

{$I CURRDATE.PAS}

  WoKurz :  array [1..7] of char2 = ('Mo','Di','Mi','Do','Fr','Sa','So');  {##}
  WochenTag:array [1..7] of char10=('Montag    ',
                                    'Dienstag  ',
                                    'Mittwoch  ',
                                    'Donnerstag',
                                    'Freitag   ',
                                    'Samstag   ',
                                    'Sonntag   ');                          {##}

implementation

uses Funktion,Calls, NetzIO, WinSpool, System.UITypes, IniFiles;

function InputBox(const ACaption, APrompt, ADefault: string): string; // 23.10.2010 überschreibt die Standardfunktion
begin
  Result := ADefault;
  if InputQuery(ACaption, APrompt, Result)=false
    then Result:='';
end;

function InputBoxE(const ACaption, APrompt, ADefault: string): string; // 14.03.2011 übernimmt bei Abbruch die Vorgabe
begin
  Result := ADefault;
  if InputQuery(ACaption, APrompt, Result)=false
    then Result:=aDefault;
end;

procedure LadeTraceNummern(aTraceNummern: TStringlist);
var
  mInifile: TIniFile;
begin
  mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    aTraceNummern.Delimiter := ',';
    aTraceNummern.DelimitedText := mInifile.ReadString('Ladis','TraceNr','');
  finally
    mInifile.Free;
  end;
end;

procedure TraceEx(st:astring; aTracePcNummern: TStringList);
var
  s:string;
begin
  // -1 -> Kein Trace
  if(aTracePcNummern.IndexOf('-1') > -1)
  then exit;

  // 0 -> Trace jede PC-Nr
  if(aTracePcNummern.IndexOf('0') < 0)
  then begin
    // 0 ist nicht in der Liste
    s := IntToStr(pcnr);
    if(aTracePcNummern.IndexOf(s) < 0)
    // pcnr ist auch nicht in der Liste
    then exit;
  end; //if

  // 0 oder die PcNr ist der Liste.
  Trace(st);
end;

//MD 27.03.2012
procedure Trace(st:astring; aLadeTraceNummern: Boolean = false);
var
  hd : integer;
  mIniTraceNummern: TStringlist;
  s:string;
begin
  try
    if aLadeTraceNummern
    then begin
      mIniTraceNummern:= TStringlist.Create;
      LadeTraceNummern(mIniTraceNummern)
    end
    else mIniTraceNummern:= gTraceNummern;

    // -1 -> Kein Trace
    if(mIniTraceNummern.IndexOf('-1') > -1)
    then exit;

    // 0 -> Trace jede PC-Nr
    if(mIniTraceNummern.IndexOf('0') < 0)
    then begin
      // 0 ist nicht in der Liste
      s := IntToStr(pcnr);
      if(mIniTraceNummern.IndexOf(s) < 0)
      // pcnr ist auch nicht in der Liste
      then exit;
    end; //if
  finally
    if aLadeTraceNummern
    // Speicher für mIniTraceNummern wurde in der Routine geholt.
    then mIniTraceNummern.Free;
  end;

  st:=st+#13#10;
  repeat
    hd:=FileOpen(NormDirVz+'TRACE'+stri(pcnr){},fmOpenReadWrite or fmShareDenyWrite);  //##
    if hd<=0
      then
        begin
          hd:=FileCreate(NormDirVz+'TRACE'+stri(pcnr){});                              //##
          FileClose(hd);
          hd:=0;
        end;
  until hd>0;
  FileSeek(hd,0,2);
  st:=DateTimeToStr(Now)+' '+st;  // zusätzlich ab 20.05.05
  FileWrite(hd,st[1],Length(st));
  FileClose(hd);
end;

//XF 09.02.2015
procedure TraceOut(ff: astring; st:astring);
var hd : integer;
begin
  st:=st+#13#10;
  repeat
    hd:=FileOpen(NormDirVz+ff,fmOpenWrite);
    if hd<=0 then
      begin
        hd:=FileCreate(NormDirVz+ff);
        FileClose(hd);
        hd:=0;
      end;
  until hd>0;
  FileSeek(hd,0,2);
  FileWrite(hd,st[1],Length(st));
  FileClose(hd);
end;
//XF 09.02.2015


function OffsetStr(var p,q) : string;
begin
  Result:=Stri(longint(addr(q))-longint(addr(p)));
end;

procedure Delay(Milli:dword);
  var Old : dword;
  begin
    Old:=GetTickCount;
    repeat
      Application.ProcessMessages;
      if Milli>0 then Sleep(Milli);
    until GetTickCount-Old>Milli;
  end;

function Min(i1,i2:integer) : integer;
begin
  if i1<i2 then Min:=i1 else Min:=i2;
end;

function Max(i1,i2:integer) : integer;
begin
  if i1>i2 then Max:=i1 else Max:=i2;
end;

procedure Swap4 (var k; var c);
    var ar : array [1..4] of byte;
        cr : array [1..4] of byte absolute c;
    begin
      Move(k,ar,4);  // zunächst die Quelle retten, falls identischer Speicher
      cr[4]:=ar[1];
      cr[3]:=ar[2];
      cr[2]:=ar[3];
      cr[1]:=ar[4];
    end;

function ConvertDosToWin(st:shortstring) : string;
  var i : integer;
  begin
    for i:=1 to length(st) do
      case Ord(st[i]) of
       38  : st[i]:='&';
       142 : st[i]:=#196;
       153 : st[i]:=#214;
       154 : st[i]:=#220;
       132 : st[i]:=#228;
       148 : st[i]:=#246;
       129 : st[i]:=#252;
       225 : st[i]:=#223;
      end;

//    for i:=1 to length(st) do
//      case st[i] of
//       #38  : st[i]:='&';
//       #142 : st[i]:=#196;
//       #153 : st[i]:=#214;
//       #154 : st[i]:=#220;
//       #132 : st[i]:=#228;
//       #148 : st[i]:=#246;
//       #129 : st[i]:=#252;
//       #225 : st[i]:=#223;
//      end;
    Result:=st;
  end;

function ConvertWinToDos(st:shortstring) : string;
  var i : integer;
  begin
    for i:=1 to length(st) do
      case st[i] of
       #196 : st[i]:=#142;
       #214 : st[i]:=#153;
       #220 : st[i]:=#154;
       #228 : st[i]:=#132;
       #246 : st[i]:=#148;
       #252 : st[i]:=#129;
       #223 : st[i]:=#225;
      end;
    Result:=st;
  end;

function Ups(st:Shortstring) : string;
  var i : integer;
  begin
    for i:=1 to length(st) do
      case st[i] of
       'ä' : st[i]:='Ä';
       'ö' : st[i]:='Ö';
       'ü' : st[i]:='Ü';
       else st[i]:=upcase(st[i]);
      end;
    Result:=st;
  end;

function NoBlank(st:string) : string;
  var i : integer;
  begin
    repeat
      i:=pos(' ',st);
      if i=0 then i:=pos(#0,st);
      if i>0 then delete(st,i,1);
    until i=0;
    Result:=st;
  end;

function NoNull(st:string) : string;
  var i : integer;
  begin
    repeat
      i:=pos(#0,st);
      if i>0 then delete(st,i,1);
    until i=0;
    Result:=st;
  end;

//MD 07.11.2011 Beginn
function NoSemikolon(st:astring) : astring;
  var i : integer;
  begin
    repeat
      i:=pos(';',st);
      if i>0 then delete(st,i,1);
    until i=0;
    Result:=st;
  end;
//MD 07.11.2011 Ende

//MD 01.02.2012 Beginn
function NoKomma(st:astring) : astring;
  var i : integer;
  begin
    repeat
      i:=pos(',',st);
      if i>0 then delete(st,i,1);
    until i=0;
    Result:=st;
  end;
//MD 01.02.2012 Ende

//MD 08.02.2012 Beginn
function NoLiteral(st:astring; Literal: astring) : astring;
  var i : integer;
  begin
    repeat
      i:=pos(Literal,st);
      if i>0 then delete(st,i,1);
    until i=0;
    Result:=st;
  end;
//MD 08.02.2012 Ende

function NoUmlaute(st:astring) : string;   {##}
  var i : integer;
  begin
    Result:='';
    for i:=1 to length(st) do
      case st[i] of
        #0,' ' : ;
        'a'..'z' : Result:=Result+Upcase(st[i]);
        'ä' : Result:=Result+'AE';
        'ö' : Result:=Result+'OE';
        'ü' : Result:=Result+'UE';
        'ß' : Result:=Result+'SS';
        'Ä' : Result:=Result+'AE';
        'Ö' : Result:=Result+'OE';
        'Ü' : Result:=Result+'UE';
        #$21..#$60 : Result:=Result+st[i];
      end;
  end;                                         {##}

function EinheitUebersetzen(st:string) : string;
begin
  //Result := AnsiReplaceStr(st, '(%o)', '(‰)'); // Noch nicht erledigt. Elflein ==> XF
  Result := st;
end;

function EinheitUebersetzenXml(st:string) : string;
begin
//  Result := AnsiReplaceStr(st, '(%o)', '(‰)'); // Noch nicht erledigt. Elflein ==> XF
  Result := st;
end;

function Strip(st:astring) : astring;    // aus Kompatibilitätsgründen!
  begin
    Result:=LStrip(st);    // nur bis max. 255 Zeichen
  end;

function LStrip(st:astring) : astring;
  var j : integer;
  begin
    j:=pos(#0,st);
    if j>0 then SetLength(st,j-1);
    repeat
      j:=Length(st);
      if (j>0) and (st[j]=' ') then SetLength(st,j-1) else j:=0;
    until j=0;
    repeat
      j:=0;
      if Length(st)>0
        then if st[1]=' ' then begin Delete(st,1,1); j:=1; end;
    until j=0;  // bis nichts mehr rausgeworfen
    Result:=st;
  end;

function MulStr(Anzahl:integer; Strg:shortstring) : shortstring;
begin
  Result:='';
  while Anzahl>0 do
    begin
      Result:=Result+Strg;
      Anzahl:=Anzahl-1;
    end;
end;

function Lefts(st:shortstring; l:integer) : shortstring;
  begin
    Lefts:=copy(st,1,l);
  end;

function Rights(st:shortstring; l:integer) : shortstring;
  begin
    Rights:=copy(st,max(1,Length(st)-l+1),l);
  end;

function StrCmp(var s1,s2; l:integer) : integer; {##}
var i : integer;
  //  j : integer;
  //  st : string;
    c1 : array [1..maxint] of ansichar absolute s1;
    c2 : array [1..maxint] of ansichar absolute s2;
    procedure ZeigeDifferenz;
    var j : integer;
        st : string;
    begin
      trace('StrCmp i='+stri(i));
      st:='';
      for j:=-80 to -1 do
        if i+j>0 then st:=st+' '+stri(ord(c1[i+j]));
      trace('vorher='+st);
      st:='';
      for j:=0 to 80 do st:=st+' '+stri(ord(c1[i+j]));
      trace('c1='+st);
      st:='';
      for j:=0 to 80 do st:=st+' '+stri(ord(c2[i+j]));
      trace('c2='+st);
    end;
begin
  Result:=0;   // 0=identische Speicherflächen
  for i:=1 to l do
    if c1[i]<>c2[i]
      then
        begin
//          ZeigeDifferenz;  // zur Fehlersuche im Programm
          if c1[i]<c2[i] then Result:=-i else Result:=i;
          exit;  // nun ist es entschieden, wer größer ist...
        end;
end;                                             {##}

function Valr(st:shortstring) : real;
  var i,j,n : integer;
      r : real;
  begin
    n:=pos('-',st);
    j:=0;
    for i:=1 to length(st) do
      begin
        if st[i]=',' then st[i]:='.';
        if pos(st[i],'0123456789 +-.')>0 then j:=i;
        if pos(st[i],'0123456789.')=0 then st[i]:=' ';
      end;
    st:=NoBlank(Lefts(st,j));
    val(st,r,i);
    if n=0 then Result:=r else Result:=-r;
  end;


//function StrToFloatEx(st:shortstring) : Double;
//var i,j,n : integer;
//    r : real;
//    s : string;
//    pPunkt : integer;
//begin
//  s := st;
//  pPunkt := Pos('.',s);
//  if pPunkt > 0 then
//  begin
//    // Z.B:  3.141,6
//    // Den ersten Punkt temporär durch Pipe ersetzen
////    s := StringReplace(s,'.','|',[]);
////    // Alle Kommas entfernen
////    s := StringReplace(s,',','',[rfReplaceAll]);
////    // Pipe durch Komma ersetzen
////    s := StringReplace(s,'|',',',[]);
//  end;
//  val(s,r,i);
//  result := r;
//end;
//


function Strr(r:real) : string;
  var s : string;
  begin
    str(r:1:5,s);
    while s[length(s)]='0' do SetLength(s,length(s)-1);
    if s[length(s)]='.' then SetLength(s,length(s)-1);
    Strr:=s;
  end;

function Strr0(r:real) : string;
  begin
    Result:=Strr(r);
    if Valr(Result)=0 then Result:='';
  end;

function Rdmx(r:real; l:integer) : string;
  begin
    if r=-0 then r:=0;
    if r>0 then r:=r+0.0000000001;
    if r<0 then r:=r-0.0000000001;
    str(r:l:2,Result);
    if Length(Result)>l then str(r:l:0,Result);
    if Length(Result)>l
      then begin str(r/1000:l-1:0,Result); Result:=Result+'T'; end;
    if Length(Result)>l
      then begin str(r/1000000:l-1:0,Result); Result:=Result+'M'; end;
  end;

function Rdm(r:real) : string;
  begin
    Result:=Rdmx(r,12);
  end;

function Rdms(r:real) : string;
  begin
    Result:=Strip(Rdmx(r,12));
  end;

function Rdms0(r:real) : string;
  begin
    Result:=Strip(Rdmx(r,12)); if Valr(Result)=0 then Result:='';
  end;

function Rdmk(Len,Nachkomma:integer; r:real) : shortstring;
  var i : integer;
  begin
    if r=-0 then r:=0;
    if r>0 then r:=r+0.0000000001;
    if r<0 then r:=r-0.0000000001;

    if (Nachkomma=1) then r:=RoundTo(r, -1);                                    //XF 20.04.2016

    str(r:Len:Nachkomma,Result);
    if Length(Result)>Len then str(r:Len:0,Result);
    if Length(Result)>Len
      then begin str(r/1000:Len-1:0,Result); Result:=Result+'T'; end;
    if Length(Result)>Len
      then begin str(r/1000000:Len-1:0,Result); Result:=Result+'M'; end;
    if sonstig.LizDezimalKz=0
      then
        begin
          i:=Pos('.',Result);
          if i>0 then Result[i]:=',';
        end;
  end;

function Rdmke(Len,Nachkomma:integer; r:real) : shortstring;   // englisch: thhh.cc
  //var i : integer;
  begin
    if r=-0 then r:=0;
    if r>0 then r:=r+0.0000000001;
    if r<0 then r:=r-0.0000000001;

    if (Nachkomma=1) then r:=RoundTo(r, -1);                                    //XF 20.04.2016

    str(r:Len:Nachkomma,Result);
    if Length(Result)>Len then str(r:Len:0,Result);
    if Length(Result)>Len
      then begin str(r/1000:Len-1:0,Result); Result:=Result+'T'; end;
    if Length(Result)>Len
      then begin str(r/1000000:Len-1:0,Result); Result:=Result+'M'; end;
    //i:=Pos('.',Result);
    //if i>0 then Result[i]:=',';
  end;

function Rdm64(i64:int64) : string;
var neg : boolean;
begin
  neg:=i64<0;
  if neg then i64:=-i64;
  Result:=IntToStr(i64);
  while Length(Result)<3 do Result:='0'+Result;
  Insert('.',Result,Length(Result)-1);
  if neg then Insert('-',Result,1);
  //while Length(Result)<14 do Result:=' '+Result;  // wird meist rechtsbündig gezeigt
end;

function Rdm64k(i64:int64) : string;
var neg : boolean;
    c : char;
begin
  neg:=i64<0;
  if neg then i64:=-i64;
  Result:=IntToStr(i64);
  while Length(Result)<3 do Result:='0'+Result;
  if LizDezimalKz=0 then c:=',' else c:='.';
  Insert(c,Result,Length(Result)-1);
  if LizDezimalKz=0 then c:='.' else c:=',';
  if Length(Result)>6 then Insert(c,Result,Length(Result)-5);
  if Length(Result)>10 then Insert(c,Result,Length(Result)-9);
  if Length(Result)>14 then Insert(c,Result,Length(Result)-13);
  if neg then Insert('-',Result,1);
end;

function Val64(st:string) : int64;
var Neg,Dezimal : boolean;
    i,NochStellen : integer;
    sh : string;
begin
  sh:=''; Dezimal:=false; Neg:=false;
  while Copy(st,1,1)=' ' do Delete(st,1,1);
  if Copy(st,1,1)='-' then begin Neg:=true; Delete(st,1,1); end;
  if Copy(st,1,1)='+' then Delete(st,1,1);
  NochStellen:=Length(st);
  for i:=1 to Length(st) do
    begin
      case st[i] of
       ',','.' : if Dezimal
                   then break
                   else begin NochStellen:=2; Dezimal:=true; end;
       '0'..'9' : begin sh:=sh+st[i]; NochStellen:=NochStellen-1; end;
       else break;
      end;
      if NochStellen=0 then break;
    end;
  if Dezimal=false then NochStellen:=2;
  while NochStellen>0 do begin sh:=sh+'0'; NochStellen:=NochStellen-1; end;
  try
    Result:=StrToInt64(sh);
    except
    Result:=0;
  end;
  if Neg then Result:=-Result;
  sh:=IntToStr(Result);
  if sh=st then;
end;

function Vali(st:shortstring) : int64;
  var mWert64:  int64;
  begin
    TryStrToInt64(st,mWert64);
    result := mWert64;
//    n:=pos('-',st);
//    j:=0;
//    for i:=1 to length(st) do
//      begin
//        if pos(st[i],'0123456789 +-')>0 then j:=i;
//        if pos(st[i],'0123456789')=0 then st[i]:=' ';
//      end;
//    st:=NoBlank(Lefts(st,j));
//    val(st,j,i);
//    if n=0 then Vali:=j else Vali:=-j;

  end;

//function Vali(st:shortstring) : integer;
//  var i,j,n : integer;
//  begin
//    n:=pos('-',st);
//    j:=0;
//    for i:=1 to length(st) do
//      begin
//        if pos(st[i],'0123456789 +-')>0 then j:=i;
//        if pos(st[i],'0123456789')=0 then st[i]:=' ';
//      end;
//    st:=NoBlank(Lefts(st,j));
//    val(st,j,i);
//    if n=0 then Vali:=j else Vali:=-j;
//  end;


function ValNr(st:shortstring) : integer;
  var i : integer;
  begin
    st:=Strip(st);
    i:=0;
    while i<Length(st) do
      begin
        i:=i+1;
        if (st[i]<'0') or (st[i]>'9') then delete(st,i,255);
      end;
    val(st,Result,i);
  end;

function ZeitValiDezimal(st:string) : integer;
  var i : integer;
  begin
    st:=Strip(st);
    Result:=ValNr(st)*100;
    i:=Pos(':',st);
    if i>0
      then
        begin
          Delete(st,1,i);
          i:=ValNr(st);
          i:=(i*100) div 60;
          Result:=Result+i;
        end
      else Result:=Trunc(Valr(st)*100);
  end;

function Stri(i:integer) : string;
  begin
    Stri:=IntToStr(i);
  end;

function Round(r:extended) : real;
var i : integer;
    st : string;
begin
  if r>0 then r:=r+0.00001;
  if r<0 then r:=r-0.00001;
  Str(r:1:2,st);      // aus genauem Wert nun zwei Stellen übrig lassen
  Val(st,r,i);
  if r=-0 then r:=0;  // Problem: 0 und -0 sind beide möglich
  Round:=r;
end;

//MD 28.11.2011 Beginn
function NRound(r:extended; dec:Integer) : real;
var i : integer;
    st : string;
begin
  if r>0 then r:=r+0.00001;
  if r<0 then r:=r-0.00001;
  Str(r:8:dec,st);      // aus genauem Wert nun dec Stellen übrig lassen
  Val(st,r,i);
  if r=-0 then r:=0;  // Problem: 0 und -0 sind beide möglich
  NRound:=r;
end;
//MD 28.11.2011 Ende

function RoundTxt(st:string) : string;
var i : integer;
    r : real;
begin
  Val(st,r,i);
  Str(r:1:2,Result);
//trace('RoundTxt('+st+')='+Result);
end;

procedure Clear(var p; l:integer);
  begin
    fillchar(p,l,#0);
  end;

procedure Blank(var p; l:integer);
  begin
    fillchar(p,l,' ');
  end;

function Space(l:integer) : astring;
  var st : char255;
  begin
    Blank(st,SizeOf(st));
    Space:=copy(st,1,l);
  end;

procedure SetStr(st:astring; var p; l:integer);
  begin
    st:=LStrip(st)+space(l);
    move(st[1],p,l);
  end;

//MD 03.05.2012 Beginn
procedure GetStr(var Ziel:astring; var Quelle; l_Quelle:integer);
var i : integer;
    st : astring;
    buf : array [1..1000] of byte absolute Quelle;
begin
  st:='';
  for i:=1 to l_Quelle do
    case buf[i] of
      13 : begin st:=st+' '; end;
       9 : begin st:=st+' '; end;
       0 :;
      else st:=st+ansichar(chr(buf[i]));
    end;
  if Length(st)>0 then Ziel:=st
                  else Ziel:='';
end;
//MD 03.05.2012 Ende

//XF 15.03.2016 Beginn
procedure GetStrCRLFTAB(var Ziel:astring; var Quelle; l_Quelle:integer);
var i : integer;
    st : astring;
    buf : array [1..1000] of byte absolute Quelle;
begin
  st:='';
  for i:=1 to l_Quelle do
    case buf[i] of
      13 : begin st:=st+' '; end;
      10 : begin st:=st+' '; end;
       9 : begin st:=st+' '; end;
       0 :;
      else st:=st+ansichar(chr(buf[i]));
    end;
  if Length(st)>0 then Ziel:=st
                  else Ziel:='';
end;
//XF 15.03.2016 Ende

// MS 27.03.2020
function GetStrEx(var Quelle; l_Quelle:integer):string;
var
  mZiel: astring;
begin
  GetStrCRLFTAB(mZiel, Quelle, l_Quelle);
  result := mZiel;
end;

//XF 15.04.2016 Beginn
function StripCRLFTAB(st:astring) : astring;
var i:integer;
begin
  st := Strip(st);
  st := StringReplace(st,#1,'',[rfReplaceAll]);
  st := StringReplace(st,#9,'',[rfReplaceAll]);
  st := StringReplace(st,#$A,'',[rfReplaceAll]);
  st := StringReplace(st,#$D,'',[rfReplaceAll]);
  Result := st;
end;
//XF 15.04.2016 Ende

procedure Setflag (i : integer; var feld);
    var  j   : integer;
         fe  : array [0..1] of byte absolute feld;  // reine Um-Definition
    begin
      j:=i shr 3;
      fe[j]:=fe[j] or (1 shl (i and 7));
    end;

procedure Clrflag (i : integer; var feld);
    var  j  : integer;
         h  : byte;
         fe : array [0..1] of byte absolute feld;
    begin
      j:=i shr 3;
      h:=1 shl (i and 7);
      fe[j]:=(fe[j] or h) xor h;
    end;

function Isset (i : integer; var feld) : boolean;
    var  fe  : array [0..1] of byte absolute feld;
    begin
      isset:= (fe[i shr 3] and (1 shl (i and 7)))>0;
    end;

function Freeflag (var feld; MaxNr:integer) : integer;
    var  i,j : integer;
         h   : byte;
         fe  : array [0..1] of byte absolute feld;
    begin
      i:=0;
      freeflag:=0;
      h:=fe[0]; fe[0]:=fe[0] or 1;  // das 0. Element ist immer belegt !
      while i<MaxNr do
        if fe[i]=$ff
          then i:=i+1
          else
            begin
              for j:=7 downto 0 do
                if (fe[i] and (1 shl j))=0 then freeflag:=(i shl 3) or j;
              i:=MaxNr;
            end;
      fe[0]:=h;
    end;

procedure SetStlToBuffer(var bufp; mxlen:integer; var Stl:TStringlist);
var i,j,l,z : integer;
    st : ansistring;
    buf : array [1..1000] of byte absolute bufp;
begin
  Clear(buf,mxlen);
  repeat
    z:=0;
    j:=Stl.Count;
    if (j>0) and (Length(Stl[j-1])=0)
      then begin Stl.Delete(j-1); z:=1; end;
  until z=0;
  z:=0;
  for i:=0 to j-1 do
    begin
      st:=Stl[i]+#13;
      l:=Length(st);
      if z+l<=mxlen
        then
          begin
            Move(st[1],buf[z+1],l);
            z:=z+l;
          end
        else
          begin
            l:=mxlen-z;  // Rest an Platz vorhanden
            if l>0
              then
                begin
                  Move(st[1],buf[z+1],l);
                  z:=z+l;
                end;
          end;
    end;
end;

{procedure GetStlFromBuffer(var bufp; mxlen:integer; var Stl:TStringList);
var i : integer;
    st : ansistring;
    buf : array [1..1000] of ansichar absolute bufp;
begin
  Stl.Clear;
  st:='';
  for i:=1 to mxlen do
    case buf[i] of
      #13 : begin Stl.Add(st); st:=''; end;
       #0 :;
      else st:=st+buf[i];
    end;
  if Length(st)>0 then Stl.Add(st);  // zusätzlich ab 23.01.2006
end;}
procedure GetStlFromBuffer(var bufp; mxlen:integer; var Stl:TStringList);
var i : integer;
    st : astring;
    buf : array [1..1000] of byte absolute bufp;
begin
  Stl.Clear;
  st:='';
  for i:=1 to mxlen do
    case buf[i] of
      13 : begin Stl.Add(st); st:=''; end;
       9 : begin Stl.Add(st); st:=''; end;
       0 :;
      else st:=st+ansichar(chr(buf[i]));
    end;
  if Length(st)>0 then Stl.Add(st);  // zusätzlich ab 23.01.2006
end;
function GetArialTextLen(Schriftgroesse,Fett,Kursiv,Unter : integer; st:string) : real;
var Lab : TLabel;
begin
  Lab:=TLabel.Create(nil);
  Lab.Parent:=Main;
  Lab.Visible:=false;
  //PixelsPerInch:=96;  einstellen, sonst falsche Darstellung
  Lab.Canvas.Font.Name:='Arial';
  Lab.Canvas.Font.Size:=Schriftgroesse;  // benötigte Schrift fiktiv setzen
  if Fett=1 then Lab.Canvas.Font.Style:=Lab.Canvas.Font.Style+[fsBold];
  if Kursiv=1 then Lab.Canvas.Font.Style:=Lab.Canvas.Font.Style+[fsItalic];
  if Unter=1 then Lab.Canvas.Font.Style:=Lab.Canvas.Font.Style+[fsUnderline];
  Result:=Lab.Canvas.TextWidth(st)/4/96;
  Lab.Free;
  //Zurinfo('Text <'+st+'> = '+strr(Result)+' Zoll');
end;

function GetTextZollX(Schriftgroesse:integer; st:string) : real;
var Lab : TLabel;
begin
  Lab:=TLabel.Create(nil);
  Lab.Parent:=Main;
  Lab.Visible:=false;
  Lab.Canvas.Font.Size:=Schriftgroesse;  // benötigte Schrift fiktiv setzen
  Result:=Lab.Canvas.TextWidth(st)/4/96;
  Lab.Free;
  //Zurinfo('Text <'+st+'> = '+strr(Result)+' Zoll');
end;

function GetSchriftGroesse(MinGroesse,MaxGroesse: integer; LenInZoll:real; st:string):integer;
begin
  Result:=MaxGroesse;
  while (GetTextZollX(Result,st)>=LenInZoll) and (Result>MinGroesse) do
    Result:=Result-1;
end;

procedure StlWordWrap(Schriftgroesse:integer; ZollX:real; var Stl:TStringlist);
var i,k,mxl : integer;
    s,st,sh : string;
    DStl : TStringList;
    //Can : TCanvas;
    Lab : TLabel;
begin
  {Can:=TCanvas.Create;
  Can.Font.Name:='Arial';
  Can.Font.Size:=Schriftgroesse;  // benötigte Schrift fiktiv setzen  }
  Lab:=TLabel.Create(nil);
  Lab.Parent:=Main;
  Lab.Visible:=false;
  Lab.Canvas.Font.Size:=Schriftgroesse;  // benötigte Schrift fiktiv setzen
  mxl:=Trunc(96*4*Zollx);

  {winClr('stlwordwrap');
  WinSet('mxl='+stri(mxl)+' Zoll='+strr(Zollx));
  for i:=0 to Stl.Count-1 do WinSet(Stri(Lab.Canvas.TextWidth(Stl[i]))+': '+Stl[i]);
  WinShowIcon(0,1,i);}

  DStl:=TStringlist.Create;
  sh:='';
  for k:=0 to Stl.Count-1 do
    begin
      st:=Stl[k];
      repeat
        i:=pos(' ',st);
        if i=0
          then begin s:=st; st:=''; end
          else begin s:=Copy(st,1,i); Delete(st,1,i); end;
        if Lab.Canvas.TextWidth(sh+s)>mxl
          then begin DStl.Add(sh); sh:=''; end;
        sh:=sh+s;
      until Length(st)=0;
    end;
  if Length(sh)>0 then DStl.Add(sh);
  while (Stl.Count>0) and (Length(Stl[Stl.Count-1])=0) do
    Stl.Delete(Stl.Count-1);  // hinten Leerzeilen löschen
  Stl.Clear;
  Stl.AddStrings(DStl);
  {winClr('stlwordwrap');
  WinSet('mxl='+stri(mxl)+' Zoll='+strr(zollx));
  for i:=0 to Stl.Count-1 do WinSet(Stri(Lab.Canvas.TextWidth(Stl[i]))+': '+Stl[i]);
  WinShowIcon(0,1,i);}

  DStl.Free;
  Lab.Free;
end;

function GetJpegBitmap(fn:string; dx,dy:integer) : TBitmapw;
var im : TImage;
    ratio : real;
begin
  Result:=nil;
  if FileExists(fn)=false then exit;
  im:=TImage.Create(Application.MainForm);
  im.Picture.LoadFromFile(fn);
  Result:=TBitmap.Create;
  if im.Picture.Graphic is TJPegImage
    then
      begin
        TjpegImage(im.Picture.Graphic).DibNeeded;
      end;
  if (dx=0) and (dy>0)   // Trick: dy ist Maximalauflösung der größten Seite
    then
      begin
        ratio:=0;
        if Im.Picture.Width>0 then ratio:=Im.Picture.Height/Im.Picture.Width;
        if ratio<1
          then begin dx:=dy; dy:=Trunc(dx*ratio); end
          else begin dy:=dy; dx:=Trunc(dy/ratio); end;
      end;
  if (dx=0) or (dy=0)
    then
      begin
        dx:=Im.Picture.Width;
        dy:=Im.Picture.Height;
      end;
  Result.Width:=dx;
  Result.Height:=dy;
  Result.Canvas.StretchDraw(Rect(0,0,dx,dy),im.Picture.Graphic);
  im.free;
end;

procedure HoleComputerInfos;
var i : integer;
    w : dword;
    PC : PChar;
begin
  GetMem(PC, 255);
  Clear(SysInfo,SizeOf(SysInfo));
  w:=255;
  if GetComputerName(PC,w) then SysInfo.ComputerName:=PC;
  if GetUserName(PC,w) then SysInfo.UserName:=PC;
  i:=255;
  if GetSystemDirectory(PC,i)>0 then SysInfo.SystemPath:=PC;
  i:=255;
  if GetWindowsDirectory(PC,i)>0 then SysInfo.WindowsPath:=PC;
  SysInfo.WinVersion:=GetVersion;
  FreeMem(PC);
end;


function GetTastenCode : string;       {##}
  var st : string;
  begin
    st:='Taste '+IntToStr(VMerkeKeyDown.key)+' ';
    if ssShift in VMerkeKeyDown.shift then st:=st+'Shift ';
    if ssAlt   in VMerkeKeyDown.shift then st:=st+'Alt ';
    if ssCtrl  in VMerkeKeyDown.shift then st:=st+'Ctrl ';
    if ssRight in VMerkeKeyDown.shift then st:=st+'Right ';
    if ssLeft  in VMerkeKeyDown.shift then st:=st+'Left ';
    if ssMiddle in VMerkeKeyDown.shift then st:=st+'Middle ';
    if ssDouble in VMerkeKeyDown.shift then st:=st+'Double ';
    GetTastenCode:=st;
  end;                                 {##}

procedure KeyInControl(InArt : integer; var control:integer);
  var key:word;
      ShiftState:TShiftState;
  begin
    Key:=VMerkeKeyDown.key;  // vorher bei OnKeyDown gemerkt
    ShiftState:=VMerkeKeyDown.shift;
//trace('Taste '+stri(key));
    control:=0;
    case InArt of
     0..6 : begin   // für alle normalen Eingabefelder
           if key=38 then control:=8;   //als Cursor up merken
           if key=40 then control:=2;   //als Cursor dn merken
           if key=36 then control:=7;   //home
           if key=35 then control:=1;   //ende
           if key=33 then control:=9;   //pg up
           if key=34 then control:=3;   //pg dn
           if key=13 then control:=13;  //Enter
         end;
     7 : begin   // für Grid-Auswahlfelder mit Einfügen/Entfernen
           if key=33 then control:=9;   //pg up
           if key=34 then control:=3;   //pg dn
           if key=13 then control:=13;  //Enter
         end;
     8 : begin   // für Memo-Eingabefelder
           if key=33 then control:=9;   //pg up
           if key=34 then control:=3;   //pg dn
         end;
     9 : begin   // für Grid-Auswahlfelder
           if key=33 then control:=9;   //pg up
           if key=34 then control:=3;   //pg dn
           if key=13 then control:=13;  //Enter
           if key=45 then control:=12;  //Einfügen-Taste
           if key=46 then control:=11;  //Entfernen-Taste
         end;
    end;
    if key=27 then control:=27;    //ESC, gilt immer
    if key=112 then control:=201;  //F1-Taste
    if key=113 then control:=202;  //F2-Taste
    if key=114 then control:=203;  //F3-Taste
    if key=115 then control:=204;  //F4-Taste
    if key=116 then control:=205;  //F5-Taste
    if key=117 then control:=206;  //F6-Taste
    if key=118 then control:=207;  //F7-Taste
    if key=119 then control:=208;  //F8-Taste
    if key=120 then control:=209;  //F9-Taste
    if key=121 then control:=210;  //F10-Taste
    if key=122 then control:=311;  //F11-Taste  = Drucken
    if key=123 then control:=312;  //F12-Taste
    case control of
     201..210 :
        begin
          if ShiftState=[ssShift] then control:=control+10; //mit Shift-Taste
          if ShiftState=[ssCtrl]  then control:=control+20; //mit Strg-Taste
          if ShiftState=[ssAlt]   then control:=control+30; //mit Alt-Taste
        end;
     311..312 :
        begin
          if ShiftState=[ssShift] then control:=control+10; //mit Shift-Taste
          if ShiftState=[ssCtrl]  then control:=control+20; //mit Strg-Taste
          if ShiftState=[ssAlt]   then control:=control+30; //mit Alt-Taste
        end;
     1..27 :
        begin
          if ShiftState=[ssShift] then control:=control+100; //mit Shift-Taste
          if ShiftState=[ssCtrl]  then control:=control+120; //mit Strg-Taste
          if ShiftState=[ssCtrl,ssAlt] then control:=control+140; //mit Alt+Ctrl
        end;
    end;
    VMerkeKeyDown.Control:=control;   // merken für den Folge-Aufruf
  end;

procedure KeyInput(art:integer; var InputKey:char);
  var key:word;
  begin
    if VMerkeKeyDown.Control>0 then begin InputKey:=#0; exit; end; // bereits ok
    Key:=VMerkeKeyDown.key;               // vorher bei OnKeyDown gemerkt
    if Key=110 then InputKey:='.';        // generell das Dezimalkomma als Punkt
    case art of
     1,
     2,
     4 : if Key=44  then InputKey:='.';               // Dezimales
     5 : if Key in [44,46,110] then InputKey:='/';    // MM/JJJJ
     6 : if Key in [44,46,110] then InputKey:=':';    // Uhrzeit
    end;
    case art of
     1 : if pos(InputKey,#8'0123456789.+- ')=0 then InputKey:=#0;
     2 : if pos(InputKey,#8'0123456789. ')=0 then InputKey:=#0;  // Prozentsatz
     3 : if pos(InputKey,#8'0123456789 ')=0 then InputKey:=#0;
     4 : if pos(InputKey,#8'0123456789. ')=0 then InputKey:=#0;
     5 : if pos(InputKey,#8'0123456789/ ')=0 then InputKey:=#0;  // MJ eingeben
     6 : if pos(InputKey,#8'0123456789: ')=0 then InputKey:=#0;  // Uhrzeit
     8 : ;                                                       // Memofeld
     9 : ;                                                       // Gridfeld
    end;
  end;

procedure IMerkeKeyDown(Sender: TObject; Key: Word; Shift: TShiftState);
begin
//trace('merke Taste '+stri(key));
  VMerkeKeyDown.Key:=Key;
  VMerkeKeyDown.Shift:=Shift;
  VMerkeKeyDown.Sender:=Sender;
  VMerkeKeyDown.Control:=0;      // zunächst auf Null setzen
end;

procedure IncMonat (var mj : TMonatJahr);
begin
  mj:=mj+1;
  if mj<1 then mj:=0;
  if mj>480 then mj:=480;
end;

procedure DecMonat (var mj : TMonatJahr);
begin
  mj:=mj-1;
  if mj<1 then mj:=0;
  if mj>480 then mj:=480;
end;

function GetMonat (mj : TMonatJahr) : integer;
begin
  if mj=0 then Result:=0 else Result:=((mj-1) mod 12)+1;     // Anteil Monat
end;

function GetJahr (mj : TMonatJahr) : integer;
begin
  if mj=0 then Result:=0 else Result:=((mj-1) div 12)+1999;  // Anteil Jahr
end;

function  GetMaxTag(mj : TMonatJahr) : integer;  // Zahl der Tage in einem Monat
  function schaltjahr(j:integer) : boolean;
  begin
    schaltjahr:=(j mod 4)=0;   // verkürzte Version für die Jahre 1901-2099
  end;
begin
  case GetMonat(mj) of
    1,3,5,7,8,10,12 : Result:=31;
    4,6,9,11 : Result:=30;
    2 : if schaltjahr(GetJahr(mj)) then Result:=29 else Result:=28;
    else Result:=0;    // Daten- oder Programmfehler
  end;
end;

procedure TeileMonatStr(st:shortstring; var mj : TMonatJahr);
var i,j,m : integer;
begin
  mj:=0;
  for i:=1 to length(st) do
    begin
      if pos(st[i],'/:.,')>0 then st[i]:='/';
      if pos(st[i],'0123456789/')=0 then st[i]:=' ';
    end;
  st:=NoBlank(st);
  if Length(st)=0 then exit;
  if st='0/0' then exit;
  if st='0/0000' then exit;
  i:=pos('/',st);
  m:=1; j:=1999;
  if i>1 then m:=vali(copy(st,1,i-1));
  if i>1 then j:=vali(copy(st,i+1,4));
  while j<1999 do j:=j+100;
  if j>2050 then j:=1999;
  mj:=(j-1999)*12+m;            // 1/1999 entspricht dem Wert 1
end;

function GetMonatJahr (st:string) : TMonatJahr;
begin
  TeileMonatStr(st,Result);
end;

function GetMJ(m,j:integer) : TMonatJahr;
begin
  Result:=GetMonatJahr(Stri(m)+'/'+Stri(j));
end;

function GetMJausDat(Dat:TTag) : TMonatJahr;
var st : string;
begin
  st:=DatumStri(dat);
  Result:=GetMonatJahr(Copy(st,4,2)+'/'+Copy(st,7,4));
end;

function GiveMonatStr(mj:TMonatJahr) : string;
var m,j : integer;
    st : string;
begin
  if mj=0 then begin GiveMonatStr:=' 0/0000'; exit; end;
  j:=GetJahr(mj);
  m:=GetMonat(mj);
  while j<1999 do j:=j+100;
  if j>2050 then j:=2050;
  if m>12 then m:=12;
  if m<1 then m:=1;
  st:=stri(m);
  if length(st)<2 then st:=' '+st;
  GiveMonatStr:=st+'/'+Stri(j);
end;

function  ZeitStri(uhr: TTime) : string;
begin
  Result:='0:00';
  if (Uhr<=0) or (Uhr>1440) then exit;
  Result:=Stri(Uhr div 60)+':'+Rights('0'+Stri(Uhr mod 60),2);
end;

function  ZeitVali(st:string) : TTime;
var i : integer;
begin
  st:=NoBlank(st);
  i:=ValNr(st); if i>23 then i:=0;
  Result:=i*60;
  while Pos(Copy(st,1,1),'0123456789')>0 do Delete(st,1,1);
  while (Length(st)>0) and (Pos(Copy(st,1,1),'0123456789')=0) do Delete(st,1,1);
  i:=ValNr(st);
  if i>=60 then i:=0;
  Result:=Result+i;
end;

function  DatumStri(dat: TTag) : string;
var t,m,j,tag : integer;
begin
  tag:=0;
  Move(dat,tag,SizeOf(dat)); // aus negativem Word mache positives 32-Bit-Int
  if tag=0
    then DatumStri:='00.00.0000'
    else
      begin
        j:=(tag-1) div 372; tag:=tag-j*372; j:=j+1900;  // 176 Jahre möglich
        m:=(tag-1) div 31;  tag:=tag-m*31;  m:=m+1;     //
        t:=tag;
        DatumStri:=Rights('0'+Stri(t),2)+'.'+          // von 01.01.1900
                   Rights('0'+Stri(m),2)+'.'+          // bis 01.03.2076
                   Rights('000'+Stri(j),4);
      end;
end;

function  DatumVali(st:shortstring) : TTag;
var i,t,m,j : integer;
    tag : TTag;
begin
  j:=0;
  for i:=1 to Length(st) do if st[i]='.' then j:=j+1;
  if j=2
    then
      begin
        t:=ValNr(st);
        Delete(st,1,pos('.',st));
        m:=ValNr(st);
        Delete(st,1,pos('.',st));
        j:=ValNr(st);
      end
    else
      begin
        while Length(st)<10 do st:=st+' ';
        for i:=1 to 10 do if not(st[i] in ['.','0'..'9']) then st[i]:='0';
        j:=Vali(Copy(st,7,4));
        t:=Vali(Copy(st,1,2)); if t>31 then t:=0;
        m:=Vali(Copy(st,4,2)); if m>12 then m:=0;
      end;
  while j>2075 do j:=j-100;
  while j<=1930 do j:=j+100;
  if (t=0) or (m=0) or (j=0)
    then i:=0
    else i:=(j-1900)*372+(m-1)*31+t;  // Primfaktorzerlegung (372/31/1) ab 1900
                                      // in DOS-Programmen (385/32/1) ab 1980
  Move(i,tag,SizeOf(tag));            // 16-bit kopieren, mit Vorzeichen !
  Result:=tag;                        // als Word, bleibt auch negativ noch ok!
end;

function  DatumTest(st:string) : integer;  // Wochentag 0=err, 1=Mo, .., 7=So
var i,t,m,j : integer;
  function schaltjahr(j:integer) : boolean;
  begin
    schaltjahr:=(j mod 4)=0;   // verkürzte Version für die Jahre 1901-2099
  end;
begin
  DatumTest:=0;
  st:=NoBlank(st);
  j:=0;
  for i:=1 to Length(st) do if st[i]='.' then j:=j+1;
  if j=2
    then
      begin
        t:=ValNr(st);
        Delete(st,1,pos('.',st));
        m:=ValNr(st);
        Delete(st,1,pos('.',st));
        j:=ValNr(st);
        while j<=1900 do j:=j+100;
      end
    else
      begin
        repeat
          i:=pos('.',st);
          if i>0 then delete(st,i,1);
        until i=0;
        if Length(st)=8 then delete(st,5,2);
        if Length(st)<>6 then exit;
        for i:=1 to length(st) do if pos(st[i],'0123456789')=0 then exit;
        t:=Vali(Copy(st,1,2)); if t<1 then exit;
        m:=Vali(Copy(st,3,2)); if m<1 then exit;
        j:=Vali(Copy(st,5,2)); while j<=1900 do j:=j+100;
      end;
  case m of
   2 : if schaltjahr(j)
         then begin if t>29 then exit; end
         else if t>28 then exit;
   1,3,5,7,8,10,12 : if t>31 then exit;
   4,6,9,11 : if t>30 then exit;
   else exit;
  end;
  Result:=WochenTagNr(t,m,j);
end;

function DatumGeti(t,m,j:integer) : TTag;
var i : integer;
    tag : TTag;
begin
  while j>2075 do j:=j-100;
  while j<1900 do j:=j+100;
  if (t=0) or (m=0) or (j=0)
    then i:=0
    else i:=(j-1900)*372+(m-1)*31+t;  // Primfaktorzerlegung (372/31/1) ab 1900
                                      // in DOS-Programmen (385/32/1) ab 1980
  Move(i,tag,SizeOf(tag));            // 16-bit kopieren, mit Vorzeichen !
  Result:=tag;                        // als Word, bleibt auch negativ noch ok!
end;

function DatumGetMJ(t:integer; mj:TMonatJahr) : TTag;
begin
  Result:=DatumGeti(t,GetMonat(mj),GetJahr(mj));
end;

function  FormDatum(st:shortstring) : string;
var j,t,m : integer;
    procedure Nichtzifferweg;
    begin
      while (Pos(st[1],'0123456789')=0) and (Length(st)>0) do Delete(st,1,1);
    end;
    procedure Zifferweg;
    begin
      while (Pos(st[1],'0123456789')>0) and (Length(st)>0) do Delete(st,1,1);
    end;
begin
  st:=Strip(st);
  NichtZifferweg;
  if Length(st) in [6,8]    // aus 010101 mache 01.01.2001
    then
      begin
        j:=0;
        for t:=1 to Length(st) do
          if Pos(st[t],'0123456789')=0 then j:=1;
        if j=0 then begin Insert('.',st,3); Insert('.',st,6); end;
      end;
  t:=ValNr(st);
  Zifferweg;
  NichtZifferweg;
  m:=ValNr(st);
  Zifferweg;
  NichtZifferweg;
  j:=ValNr(st);
  if t>31 then t:=0;
  if m>12 then m:=0;
  if t>0
    then
      begin
        if m=0 then m:=Vali(Copy(Datum,4,2));
        if j=0 then j:=Vali(Copy(Datum,7,4));
      end;
  if j<20 then j:=j+2000;
  while j<=1930 do j:=j+100;  // bis 2010 Zeit, ältere Menschen arbeiten nicht.
  if j>2100 then m:=0;
  if (t=0) or (m=0)
    then Result:=''
    else Result:=Rights('0'+Stri(t),2)+'.'+Rights('0'+Stri(m),2)+'.'+Rights(Stri(j),4);
end;

function KurzDatumStr(DelphiDate:TDateTime) : string;
begin
  Result:=FormatDateTime('ddmmyyyy',DelphiDate);
  //Result:=DateToStr(DelphiDate);  7.2.2011
  Result:=Copy(Result,1,2)+'.'+Copy(Result,3,2)+'.'+Copy(Result,5,4);
  if Length(Result)=10 then Delete(Result,7,2);
end;

//MD 12.09.2013 Beginn
Function MakeUniDate(GerDate:String):String;
//wandelt ein Datum TT.MM.JJJJ in YYYY-MM-DD um
Begin
  if Length(GerDate) <> 10
    then Result:='1989-12-31'
    else Result:= Copy(GerDate,7,4)+'-'+Copy(GerDate,4,2)+'-'+Copy(GerDate,1,2);
End;
//MD 12.09.2013 Ende

function Wochentagnr(t,m,j:integer) : integer; // Wochentag 1=Mo, .., 7=So
const Tage : array [1..12] of byte=(31,28,31,30,31,30,31,31,30,31,30,31);
var i : integer;
    r : real;
begin
  for i:=1 to m-1 do t:=t+Tage[i];
  if (m>2) and ((j mod 4)=0) then t:=t+1;   // Schaltjahr
  r:=(j-1)*365.25+t;
  r:=int(r);
  i:=trunc(r-7.0*int(r/7))+6;
  while i>7 do i:=i-7;
  Result:=i;
end;

function WochenNr_neu(st:string) : integer; // WochenNr ermitteln 1-53
var date,d1 : TDateTime;                // neu ab 06.10.2007, nur 4,5% der Zeit s.u. notwendig
    h,t,y : word;                       // Fehler von 1999 und 2010 jetzt raus!
begin
  date:=EncodeDate(Vali(Copy(st,7,4)),Vali(Copy(st,4,2)),Vali(Copy(st,1,2)));
  t:=DayOfWeek(date)-1; if t<=0 then t:=7;  // umwandeln von usa auf deutsch
  DecodeDate(date+4-t,y,h,h);
  d1:=EncodeDate(y,1,1);  // Jahresanfang, evtl. Vorjahr
  date:=date+8-t;
  Result:=System.Round((date-d1)/7);
end;

function WochenNr(st:string) : integer; // WochenNr ermitteln 1-53
var i,akttag,wonr : integer;
begin
  Result:=0;
  akttag:=DatumVali(st);
  if akttag=0 then exit;
  i:=DatumVali('04.01.'+Rights(DatumStri(akttag),4));
  Wonr:=1;
  repeat
    if DatumTest(DatumStri(i))=1 then i:=i+6;
    if i<akttag then if datumtest(datumstri(i))=7 then wonr:=wonr+1;
    i:=i+1;
  until i>=akttag;
  Result:=wonr;
end;

function DatumToScanDatum(dat:TTag) : TTag;
var tag : integer;
begin
  tag:=0;
  Move(dat,tag,SizeOf(dat)); // aus negativem Word mache positives 32-Bit-Int
  if tag<40920
    then Result:=0
    else Result:=tag-110*372;  // genau 110 Jahre abziehen 2010-1900=110
end;

function ScanDatumToDatum(dat:TTag) : TTag;
var tag : integer;
begin
  tag:=0;
  Move(dat,tag,SizeOf(dat)); // aus negativem Word mache positives 32-Bit-Int
  if tag=0
    then Result:=0
    else Result:=tag+110*372;  // genau 110 Jahre hinzurechnen 2010-1900=110
end;

function TelStringAufbereiten(st:shortstring) : string;
var j : integer;
begin
  st:=Strip(st);
  for j:=1 to Length(st) do
    if Pos(st[j],'0123456789')=0 then st[j]:=' ';
  Result:=NoBlank(st);
end;

function AddJob (Form:TForm; Name:string; Lesen0_RW1:integer) : integer;
var i : integer;
begin
  Result:=0;
  for i:=1 to 100 do
    if JobList[i].Active=0
      then
        begin
          JobList[i].Active:=1;
          JobList[i].Top:=Form.Top;
          JobList[i].Left:=Form.Left;
          JobList[i].Focus:=Form.SetFocus;  // Focus;
          JobList[i].Close:=Form.Close;     // automatisches Schließen
          JobList[i].FormHandle:=Form.Handle;   // für Fensterzugriffe
          JobList[i].Name:=Name;
          JobList[i].ReadWriteMode:=Lesen0_RW1; // 0=schließbar, 1=nachfragen
          Result:=i;
          exit;
        end;
end;

procedure DelJob (JobNr:integer);
begin
  if JobNr=0 then exit;   // Fehlerfall ignorieren
  NetUnLock(-1,-1,JobNr);  // Alle Dateien dieses Jobs freigeben
  Clear(JobList[JobNr],SizeOf(JobList[JobNr]));
end;

procedure ActJob (JobNr:integer; Form:TForm);
begin
  if JobNr=0 then exit;   // Fehlerfall ignorieren
  if JobList[JobNr].Active>0
    then
      begin
        JobList[JobNr].Top:=Form.Top;
        JobList[JobNr].Left:=Form.Left;
      end;
end;

function GetInArr(Sender:TObject; var InArr: InArrType) : integer;
var i,MaxIn : integer;
begin
  GetInArr:=1;
  MaxIn:=InArr[0].InputArt;           // Zeiger auf das letzte Element
  for i:=1 to MaxIn do
    if InArr[i].Sender=Sender then begin GetInArr:=i; exit; end;
end;

function GetInArt(Sender:TObject; var InArr: InArrType) : integer;
var i,MaxIn : integer;
begin
  GetInArt:=0;   // Eingabe-Art notfalls universell
  MaxIn:=InArr[0].InputArt;           // Zeiger auf das letzte Element
  for i:=1 to MaxIn do
    if InArr[i].Sender=Sender
      then begin GetInArt:=InArr[i].InputArt; exit; end;
end;

procedure CheckJobChange(NetJobNr:integer);  // auf nächstes Formular weiterblättern
var i : integer;
begin
  for i:=NetJobNr+1 to 100 do
    if JobList[i].Active>0
      then
        begin
          JobList[i].Focus;
          //ShowWindow(JobList[i].FormHandle,SW_ShowNormal);
          exit;
        end;
  Main.SetFocus;   // falls nichts anderes gefunden, dann Main aktivieren
end;

procedure PassMuxe(var c:ansichar);
var i,j : integer;
begin
  i:=Ord(c);
  j:=(((i shl 4) or (i shr 4)) and $ff)  xor $22;
  c:=ansiChar(Chr(j));
end;

function PassMuxs(st:astring) : astring;
var i : integer;
begin
  for i:=1 to Length(st) do PassMuxe(ansiChar(st[i]));
  Result:=st;  // String muss entkoppelt werden!
end;

procedure CheckScreenPosition(Form:TForm);
begin
  with Form do
    begin
      if (Left+(Width div 2)>Screen.Width) or (Left<0) then Left:=0;
      if (Top+(Height div 2)>Screen.Height) or (Top<0) then Top:=0;
      if Width<100 then Width:=100;
      if Height<100 then Height:=100;
    end;
end;

procedure SetScreenPosition(Form:TForm; Koordinaten:TKoordinaten; JobNr:integer);
var i : integer;
    ok : boolean;
begin
  with Form do
    begin
      Left:=Koordinaten.x;
      Top:=Koordinaten.y;
      if (Left+(Width div 2)>Screen.Width) or (Left<0) then Left:=0;
      if (Top+(Height div 2)>Screen.Height) or (Top<0) then Top:=0;
      Visible:=false;
      if biHelp in BorderIcons then BorderIcons:=BorderIcons - [biHelp];
      if biMaximize in BorderIcons then BorderIcons:=BorderIcons - [biMaximize];
      // form.SetFocus;
      repeat
        ok:=true;
        for i:=1 to 100 do
          if (JobList[i].Active>0) and (i<>JobNr)
            then
              if (Left=JobList[i].Left) and (Top=JobList[i].Top)
                then begin Left:=Left+20; Top:=Top+20; ok:=false; break; end;
      until ok;
      ActJob(JobNr,Form);
    end;
end;

procedure MerkScreenPosition(Form:TForm; var Koordinaten:TKoordinaten);
begin
  Koordinaten.x:=Form.Left;
  Koordinaten.y:=Form.Top;
  SaveWFix;   // hier sind die Koordinaten gespeichert
end;

procedure SetScreenPosSize(Form:TForm; PosKoord,SizeKoord:TKoordinaten; JobNr:integer);
var i : integer;
    ok : boolean;
begin
  with Form do
    begin
      Left:=PosKoord.x;
      Top:=PosKoord.y;
      Width:=SizeKoord.x;
      Height:=SizeKoord.y;
      if Width>Screen.Width then Width:=Screen.Width;
      if Width<80 then Width:=100;
      if Height>Screen.Height then Height:=Screen.Height;
      if Height<50 then Height:=80;
      if (Left+(Width div 2)>Screen.Width) or (Left<0) then Left:=0;
      if (Top+(Height div 2)>Screen.Height) or (Top<0) then Top:=0;
      Visible:=false;
      if biHelp in BorderIcons then BorderIcons:=BorderIcons - [biHelp];
      if biMaximize in BorderIcons then BorderIcons:=BorderIcons - [biMaximize];
      //trace(Form.ClassName+' Size='+Stri(Form.InstanceSize)+'  ComponentCount='+Stri(form.ComponentCount));
      //form.SetFocus;
      repeat
        ok:=true;
        for i:=1 to 100 do
          if (JobList[i].Active>0) and (i<>JobNr)
            then
              if (Left=JobList[i].Left) and (Top=JobList[i].Top)
                then begin Left:=Left+20; Top:=Top+20; ok:=false; break; end;
      until ok;
      ActJob(JobNr,Form);
    end;
end;

procedure MerkScreenPosSize(Form:TForm; var PosKoord,SizeKoord:TKoordinaten);
begin
  PosKoord.x:=Form.Left;
  PosKoord.y:=Form.Top;
  SizeKoord.x:=Form.Width;
  SizeKoord.y:=Form.Height;
  SaveWFix;   // hier sind die Koordinaten gespeichert
end;

//XF 21.01.2016 Beginn
function searchWD_Druckername : string;
var Stl : TStringList;
    i,pos : integer;
    s   : string;
begin
  s:='';
  try
    Stl := TStringList.Create;
    Stl.Clear;
    Stl.AddStrings(Printer.Printers);
    for i:=1 to Stl.Count do
    begin
      s := Ups(Strip(Stl[i]));
      if (AnsiPos(' WD-PROBE', s)>0) then
      begin
        Result := s;
        exit;            // Gefunden ==> Exit
      end;
    end;
  except
    s:= '';
  end;
  //
  Result := Ups(Strip(WFix.DruckerAnschluss[1]));
end;
//XF 21.01.2016 Ene
//

procedure SetPrinterNr(WFixNr:integer);
var i,j,control : integer;
    hp : cardinal;
    st,vz : string;
begin
  //exit; // grundsätzlich nichts machen (als Test ab 8.1.2002 wegen Abstürze)

  vz:=GetCurrentDir;
  if (WFixNr<=0) or (WFixNr>4)            // ungültiger Eintrag ?
    then if WFixNr = 8 then                                                     //MD 23.02.2012
            //st:= Ups(Strip('HP LaserJet P2015 Series  WD-Probe'))             //MD 23.02.2012
            st:= searchWD_Druckername                                           //XF 21.01.2016
         else  st:=Ups(Strip(WFix.DruckerAnschluss[1]))                         // Standarddrucker für Listen usw.         //MD 23.02.2012
    else  st:=Ups(Strip(WFix.DruckerAnschluss[WFixNr]));                        //MD 23.02.2012
  //if Drucker<>nil
  //  then Drucker.FilePcnr:=PcNr;                 // neu ab 8.1.2004, PrintXX.yyy aufbauen
  if Length(st)=0 then exit;              // fehlerhafter Eintrag, nichts einstellen
  j:=Printer.PrinterIndex;
  Delay(0);
  i:=Printer.PrinterIndex;                // nochmal, falls etwas nicht ok war
  if i<>j then ;                          // falls unterschiedlich: merkwürdig
  if i>=0
    then
      if st=Ups(Copy(Printer.Printers[i],1,Length(st)))
        then exit;

  for i:=0 to Printer.Printers.Count-1 do
    if Ups(Copy(Printer.Printers[i],1,Length(st)))=st
      then
        begin
          LastDruckerAnschluss:=st;
          Printer.PrinterIndex:=i;        // Drucker in Liste gefunden
          //trace('auf Drucker i='+stri(i)+'  '+st+' umgeschaltet.');
          break;
        end;
  //WinSpool.ClosePrinter(Printer.Handle);  // gefährlich: Handle nicht für Winspool
  try
    Printers.SetPrinter(Printer);
    hp:=Printer.Handle;            // erzeugt ein gültiges Handle, öffnet Drucker
    //trace('Drucker-Handle geholt');
    if hp=HFILE_ERROR
      then hp:=0;                  // illegales Printerhandle
  except
    hp:=0;
  end;
  if hp=0                          // falls nicht umgestellt werden konnte
    then
      begin
        //Printer.PrinterIndex:=-1;  // wieder auf Standarddrucker zurückschalten
        repeat
          if Main.PrinterSetupDialog1.Execute  // automatisch Anwahl starten
            then i:=1
            else
              begin
                Printer.Refresh;                        // gibt alte Drucker frei
                WinClr(gx('3239:Drucker auswählen'));
                WinSet(gx('3240:Sie müssen einen Drucker auswählen und mit OK bestätigen !'));
                WinShowIcon(0,1,control);
                i:=0;
              end;
        until i<>0;
      end;
  st:=GetCurrentDir;
  if st<>vz             // 17.11.2007: PDF-XChange-Professional stellt currendir um!!!
    then
      begin
        //trace('Drucker hatte CurrentDir umgestellt auf '+st);
        SetCurrentDir(vz);
      end;
end;

procedure LoadLager(Nr : integer; var Satz : ArtikelType);
begin
  ReadDatenSatz(fLager,Nr,Satz);
end;

procedure OpenAuftrag(RgArt,Jahr,Nr : integer; var fs : TFileStream);
var fn : string;
begin
  if Nr=0 then begin fs:=nil; exit; end;
  fn:=NormDirvz+'LAFAKTU\R'+Stri(Jahr);
  case RgArt of
   1 : if Nr>0 then fn:=fn+'\R'+Stri(Nr)+'.DES' else fn:=fn+'\G'+Stri(-Nr)+'.DES';
   2 : if Nr>0 then fn:=fn+'\P'+Stri(Nr)+'.DES' else fn:=fn+'\H'+Stri(-Nr)+'.DES';
   3 : if Nr>0 then fn:=fn+'\A'+Stri(Nr)+'.DES' else fn:=fn+'\I'+Stri(-Nr)+'.DES';
  end;
  if FileExists(fn)=false
    then
      try
        fs:=TFileStream.Create(fn,fmCreate or fmShareDenyWrite);
        fs.Free;
      except
        fs:=nil;    // als Fehlermeldung zurück
        exit;
      end;

  try
    fs:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyWrite);
  except
    fs:=nil;    // als Fehlermeldung zurück
  end;
end;


procedure CloseAuftrag(var fs : TFileStream);
begin
  if fs<>nil
    then begin fs.Free; fs:=nil; end;
end;
procedure OpenJahrSub(RgArt,Jahr:integer; var fAuftrag:integer; var AuftragNrVz : TMVerz);
var fn,fn1,fn2 : string;
    AuSatz : AuftragType_LaFaktu;
begin
//  CheckJahr(Jahr);
  fn:=NormDirVz+'LAFAKTU\R'+Stri(Jahr);
  case RgArt of
   1 : begin
         fn1:=fn+'\AUFTRNR.VES';
         fn2:=fn+'\AUFTRAG.DES'
       end;
   2 : begin
         fn1:=fn+'\PROFORMA.VES';
         fn2:=fn+'\PROFORMA.DES'
       end;
   3 : begin
         fn1:=fn+'\AUFBEST.VES';
         fn2:=fn+'\AUFBEST.DES'
       end;
   else begin LadisMessage('Programmfehler!'); exit; end;
  end;
  AuftragNrVz:=TMVerz.Create;
  AuftragNrVz.Assign(fn1,4,0);
  fAssign(fAuftrag,fn2,Sizeof(AuSatz));
  if fFilesize(fAuftrag)=0
    then
      begin
        Clear(AuSatz,Sizeof(AuSatz));
        fWrite(fAuftrag,AuSatz);
      end;
end;

procedure OpenJahr(RgArt,Jahr:integer; var fAuftrag:integer; var AuftragNrVz : TMVerz);
begin
  OpenJahrSub(RgArt,Jahr,fAuftrag,AuftragNrVz);
  if (AuftragNrVz.Anzahl=0) and (fFilesize(fAuftrag)>1) and (Jahr>0)
  then begin
    CloseJahr(Jahr,fAuftrag,AuftragNrVz);
    OpenJahrSub(RgArt,Jahr,fAuftrag,AuftragNrVz);
  end;
end;

procedure CloseJahr(Jahr:integer; var fAuftrag:integer; var AuftragNrVz : TMVerz);
begin
  AuftragNrVz.Unassign;
  AuftragNrVz:=nil;
  fUnassign(fAuftrag);
end;


//***************** hier folgen Methoden der einfachen Datentypen *************

procedure TFix.Load;
var Len : integer;
    fs : TFilestream;
begin
 if FileExists(NormDirVz+'FIXDATEN.DES')=false    //##
   then
     begin
       LadisMessage(gx('3241:Kein Zugriff auf das Datenverzeichnis ')+NormDirVz);
       Application.Terminate;
       Halt(1);
       exit;
     end;
 repeat
  fs:=TFileStream.Create(NormDirVz+'FIXDATEN.DES',fmOpenRead or fmShareDenyNone);   //##
  Len:=fs.Size;
  if Len=0
    then
      begin
        LadisMessage(gx('3242:Keine Zugriffsberechtigung auf Datei FIXDATEN.DES')+#13+
                gx('3243:oder die Datei ist defekt.'));
      end;
  if Len<SizeOf(FixData)
    then
      begin
        Clear(FixData,Sizeof(FixData));
        if Len>0 then fs.Read(FixData,Len);
      end
    else fs.Read(FixData,Sizeof(FixData));
  fs.Free;
  Delay(0);  // alles andere muss erledigt sein.
 until (Len>0);
  Clear(Fix.Fixdata.Reserve,Sizeof(Fix.FixData.Reserve));
  Clear(Fix.Fixdata.Reserve2,Sizeof(Fix.FixData.Reserve2));
  Clear(Fix.Fixdata.Reserve3,Sizeof(Fix.FixData.Reserve3));
  Clear(Fix.Fixdata.Reserve4,Sizeof(Fix.FixData.Reserve4));
  Clear(Fix.Fixdata.Reserve5,Sizeof(Fix.FixData.Reserve5));
  Clear(Fix.Fixdata.Reserve6,Sizeof(Fix.FixData.Reserve6));

  Fix.Fixdata.MwstSatz[1] := 19;
  Fix.Fixdata.MwstSatz[3] := 16;

//MD 05.09.2013

  if aLetztenProgStartPruefen
  and (FixData.LetztesPrgDat <= DatumVali('01.01.2011'))//  DatumVali(ErstellDatum)
    then
      begin
       LadisMessage(gx('5721:Das letzte Programmstartdatum liegt zu weit zurück')+#13+
                    gx('3243:oder die Datei ist defekt.'));
       Application.Terminate;
       Halt(1);
       exit;
      end;
//MD 05.09.2013
end;

procedure TFix.Save;
var fs : TFilestream;
begin
  fs:=TFileStream.Create(NormDirVz+'FIXDATEN.DES',fmOpenReadWrite or fmShareDenyNone); //##
  fs.Size:=0;
  fs.Write(FixData,Sizeof(FixData));
  fs.Free;
end;

//MD 14.10.2011 Beginn
function DecodeStruktur(StrukString:char11; Quote:Boolean):astring;             //MD 08.06.2012
var st,sh, s   : astring;
    Stufe, I : integer;
begin
  result:= '';
  s := strip(StrukString);
  if strip(StrukString) = '' then
    exit   //leerer StrukString übergeben
  else
    begin
      Stufe := vali(copy(strukString,1,1));
      I:= 0;
      while i < Stufe do
        begin
          if(i < Stufe-1)
          then sh:= copy(Strukstring,(I * 2) + 1, 2)
          else sh:= copy(Strukstring,(I * 2) + 1, 3);

          if I=0
          then st:= copy(sh,2,1)
          else st:= st + '.' + stri(vali(sh));
         I:= I + 1;
        end;
      if Quote then result := '"' + st + '"'
               else result := st;
    end
end;
//MD 14.10.2011 Ende

//MD 08.02.2012 Beginn
function  ParseDatum(Dstr:astring):TTag;
{Diese Funktion "parsed" eine Eingabezeichenkette nach Datumsqualitäten.
 Kann die Eingabe nicht interpretiert werden, wird das heute Datum zurückgeliefert.
 Es wird der System- Datums- Delimitter verwendet.
 Folgende Ausdrücke sind möglich:
 t -> heutiges Datum
 t+[Zahl] -> Heute plus [Zahl] Tage (Samstag und Sonntag zählen mit)
 t+[Zahl]w -> Heute plus [Zahl] Arbeitstage. Rückgabe nächster, in der Zukunft liegender Arbeitstag.
 t-[Zahl] -> Heute minus [Zahl] Tage (Samstag und Sonntag zählen mit)
 t-[Zahl]w -> Heute minus [Zahl] Arbeitstage. Rückgabe nächster, in der vorhergehender Arbeitstag.
 dd oder dd.-> dd im aktuellen Monat und Jahr
 ddmm oder dd.mm. -> Tag und Monat im aktuellem Jahr
 ddmmjj oder ddmmjjjj -> Datum: dd.mm.jjjj
 dd.mm.jj oder dd.mm.jjjj -> dto.
}
var DummyDate: astring;
    currentDay, currentmonth, currentyear, YY, MM, DD, Offset : integer;
    currentDate : TTag;
    Workday : Boolean;
begin
DummyDate:= Noblank(Dstr);
currentday:= DayOfTheMonth(Today);
currentmonth:= MonthofTheYear(Today);
currentyear:=yearof(today);
if Length(DummyDate) > 10
  then result:= datumgeti(currentday,currentmonth,currentyear)                  //fehlerhafte Eingabe
  else
    begin
      if pos(FormatSettings.DateSeparator,DummyDate) > 0
        then
           Begin
             DummyDate:= NoLiteral(DummyDate,FormatSettings.DateSeparator);
             DummyDate:= copy(DummyDate,1,8);                                   //Nur die linken 8 Zeichen berücksichtigen
             if Length(DummyDate) > 4
               then
                 {eingegeben dd.mm.jj oder dd.mm.jjjj}
                 Begin
                   if Length(DummyDate) > 6
                     then result:=Datumgeti(vali(copy(DummyDate,1,2)),vali(copy(DummyDate,3,2)),vali(copy(DummyDate,5)))
                     else result:=Datumgeti(vali(copy(DummyDate,1,2)),vali(copy(DummyDate,3,2)),vali(copy(DummyDate,5))+ 2000)
                 End
               else
                 {entweder dd.mm oder dd.mm.}
                 Begin
                   result:=Datumgeti(vali(copy(DummyDate,1,2)),vali(copy(DummyDate,3,2)),currentyear);
                 End;
           End
        else
           Begin
             if Length(DummyDate) > 8
               then result:= datumgeti(currentday,currentmonth,currentyear)     //fehlerhafte Eingabe
               else
                 if Length(DummyDate)= 1
                   then result:= datumgeti(currentday,currentmonth,currentyear) //egal welcher Buchstabe eingegeben wurde, es wird das heuteige Datum genommen
                   else
                     if Pos('T',Ups(DummyDate))= 1
                       then
                         {T- Interpreter}
                         if (Pos('-',DummyDate) = 0) and (Pos('+',DummyDate) = 0)
                           then result:= datumgeti(currentday,currentmonth,currentyear) // Fehlerhafte Eingabe
                           else
                             Begin
                               if ups(RightS(DummyDate,1)) = 'C' then Workday:= false
                                                                 else Workday:= True;
                               if workday then Offset:= vali(copy(DummyDate,3,Length(DummyDate)-2))
                                          else Offset:= vali(copy(DummyDate,3,Length(DummyDate)-3));
                               currentdate:= datumgeti(currentday,currentmonth,currentyear);
                               if Pos('-',DummyDate) = 2
                                 then
                                    if workday
                                      then
                                        begin
                                          while offset>0 do
                                            begin
                                              currentdate:=currentdate-1; if DatumTest(DatumStri(currentdate)) in [1..5] then offset:=offset-1;
                                            end;
                                        end
                                      else
                                        begin
                                          while offset>0 do
                                            begin
                                              currentdate:=currentdate-1; if DatumTest(DatumStri(currentdate)) in [1..7] then offset:=offset-1;
                                            end;
                                        end
                                 else if Pos('+',DummyDate) = 2
                                        then
                                          if workday
                                            then
                                              begin
                                                while offset>0 do
                                                  begin
                                                    currentdate:=currentdate+1; if DatumTest(DatumStri(currentdate)) in [1..5] then offset:=offset-1;
                                                  end;
                                              end
                                            else
                                              begin
                                                while offset>0 do
                                                  begin
                                                    currentdate:=currentdate+1; if DatumTest(DatumStri(currentdate)) in [1..7] then offset:=offset-1;
                                                  end;
                                              end;
                               result:=currentdate;
                             End
                       else
                         Begin
                           YY:= vali(copy(DummyDate,5));
                           if YY < 1
                             then YY:= currentyear                              // Jahr falsch oder gar nicht angegeben
                             else
                               if YY <= 75
                                 then YY:= YY + 2000
                                 else if (YY < 1900) or (YY > 2075)
                                        then YY:= currentyear;                  // Jahr falsch oder gar nicht angegeben
                           MM:= vali(copy(DummyDate,3,2));
                           if MM < 1
                             then MM:= currentmonth                             // Monat falsch oder nicht angegeben
                             else
                                if MM > 12 then MM := currentmonth;             // Monat falsch oder nicht angegeben
                           DD:= vali(copy(DummyDate,1,2));
                           if DD < 1
                             then DD := currentday                              // Tag falsch oder nicht angegeben
                             else
                               if DD > 31 then DD := currentday;                // Tag falsch oder nicht angegeben
                           result := Datumgeti(DD, MM, YY);
                         End;
           End;
    End;
end;
//MD 08.02.2012 Ende
function Replace(S, OldPattern, NewPattern: astring;  Flags: TReplaceFlags): astring;
var
  SearchStr, Patt, NewStr: string;
  Offset: Integer;
begin
  if rfIgnoreCase in Flags then
  begin
    SearchStr := AnsiUpperCase(S);
    Patt := AnsiUpperCase(OldPattern);
  end else
  begin
    SearchStr := S;
    Patt := OldPattern;
  end;
  NewStr := S;
  Result := '';
  while SearchStr <> '' do
  begin
    Offset := AnsiPos(Patt, SearchStr);
    if Offset = 0 then
    begin
      Result := Result + NewStr;
      Break;
    end;
    Result := Result + Copy(NewStr, 1, Offset - 1) + NewPattern;
    NewStr := Copy(NewStr, Offset + Length(OldPattern), MaxInt);
    if not (rfReplaceAll in Flags) then
    begin
      Result := Result + NewStr;
      Break;
    end;
    SearchStr := Copy(SearchStr, Offset + Length(Patt), MaxInt);
  end;
end;
//MD 03.12.2013 Beginn
function LandausLandKz(LandKz: Char3; DE: Boolean): astring;
var LaenderListe : TStringList;
    I, J: Integer;
    sh, lk : astring;
Begin
  Result:='';
  lk:= Ups(Strip(LandKz));
  if Length(lk) = 0 then exit;
  LaenderListe:=TStringlist.Create;
  GetZusatzStl(5,Laenderliste, DE);
  for I := 0 to LaenderListe.Count-1 do
     begin
      sh:=Laenderliste[i];      // Aufbau: 1=Afganistan|AF
      j:=Pos('=',sh);
      if j>0 then Delete(sh,1,j);
      j:=Pos('|',sh);
      if j>1 then if lk=Strip(Copy(sh,J+1,Length(sh) - J))
        then begin Result:=Strip(Copy(sh,1,J-1)); break; end;
     end;
  LaenderListe.Free;
End;
//MD 03.12.2013 Ende

//************** hier folgen globale Read/Write-Routinen *********************
{s. d. g.}
initialization
  gTraceNummern := TStringList.Create;
  LadeTraceNummern(gTraceNummern);
finalization
  gTraceNummern.Free;


end.


