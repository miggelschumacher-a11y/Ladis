{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 18.03.2002
  Stand  : 25.06.2002
  Aufrufe von Prozeduren und Funktionen, die Global zur Verfügung stehen.
  Alle Auswertungen, kombinierbar}

//Historie:
//MD 25.07.2011 Abgrenzung der Formularverwaltung
//MD 16.09.2011 Zusammenfassung der Text- Ergebnisse bei Sensorikparametern
//MD 31.10.2011 Bei Ergebnisdarstellung = 1 nur Texte linksbündig schreiben
//MD 15.11.2011 Automatische AB drucken
//MD 25.11.2011 Falls kein Wert in der Werte Liste -> Zahl andrucken
//MD 28.11.2011 Prozentsätze auf ganze Zahlen runden
//MD 01.12.2011 Wenn Unterauftragnehmer "Linden" ist, dann "(L)" in die Legende schreiben
//MD 07.12.2011 Beurteilungstext auf zweiter Seite kleiner
//MD 12.12.2011 "nicht nachweisbar" bei MiBi- Proben
//MD 16.12.2011 Layoutänderungen im Prüfbericht
//MD 19.12.2011 Verhindern, dass beim Kopieren von Analysenarten (Tests) nicht existierende Parameter Einfluß nehmen
//MD 27.12.2011 Neues Briefpapier ab 1.1.2012
//MD 30.12.2011 "(a)" auf PB nur wenn das Kennzeichen in der Methode gesetzt ist
//MD 02.01.2012 "(a)" auf PB nur wenn die Kennzeichen in der Methode und in der Analysenart gesetzt sind
//MD 03.01.2012 LabCode hinter der der Analysebezeichnung auf dem Prüfbericht drucken
//MD 24.01.2012 Steuerzeichen #9 (Tab) zum Trennen von Zeilen in zus. Ergebnistexten
//MD 31.01.2012 Korrektur der "zusammenfassenden Beurteilung"
//MD 20.02.2012 Sammelprüfbericht
//MD 15.03.2012 Wenn Prüfergebnis "gelb" -> "*" als Ergebnistext drucken
//MD 20.03.2012 Bestimmungsgrenzen in Probe speichern
//MD 22.03.2012 Korrekturen im Prüfberichten
//MD 03.08.2012 variable Parameter und LOQ- Spalte in Auftragsbestätigung
//MD 28.08.2012 Formularänderungen
//MD 12.10.2012 Erweiterung der "Ergebnisse in Textform" von 40 auf 800 Zeichen
//MD 17.10.2012 Bei "Zusammenfassender Beurteilung" nur die PBs zusammenfassen, die auf den Kunden eingetragen sind
//              Spaltenbreite für Ergebnisdarstellung 6 geändert
//MD 25.10.2012 Für den Kunden ecocert (Frankreich) soll nachfolgender Text auf der Prüfberichtslegende stehen
//MD 06.11.2012 Alternative Methode auf Prüfbericht
//MD 08.02.2013 Revisionsnummer in der Zusammenfassenden Beurteilung andrucken
//MD 06.03.2013 Projekt- Analysen nicht in "Zusammenfassender Beurteilung andrucken
//MD 19.03.2013 Ausdruck der "Zusammenfassende Beurteilung" auf anderen Kunden ermöglichen
//MD 16.04.2013 Ausarbeitung Sammelprüfbericht nach Konzept vom 05.04.20123
//MD 30.09.2013 Fehler bei altern. Methode und festen Parametern gefixt
//MD 03.12.2013 Feld Land aus Kundenstamm entfallen
//XF 17.12.2014 New format for Auftragsbestätigung
//KAF 18.06.2015 Create XML from Analysis report.
//KAF 22.06.2015 fix error 'Listenindex überschreitet das Maximum'
//KAF 23.06.2015 XML PARAMETER ID with unique values.
//KAF 16.07.2015 If Order Confirmation = 167675 and Client-No = 20121 and TAT = '2 - 5' then change value to '20 - 25'
//KAF 22.07.2015 Show LOQ for subitems.
//KAF 23.07.2015 TAT Manuell Daten
//KAF 18.08.2015 Show result test using exponents.
//KAF 19.08.2015 Print a long string.
//KAF 26.08.2015 TAT Manuell Daten only for PI Reference = PI Number.
//KAF 18.09.2015 Cut Packaging / Quantity.
//KAF 21.09.2015 Fix Show result like exponents. 'MIBI' and 'werte eingeben'.
//KAF 25.09.2015 Cut 1st and last digit AnSatz.Nummer in title.
//KAF 29.09.2015 Use exponent when lenght of string more then 5 digits.
//KAF 29.09.2015_ "ANALYSIS REQUESTED" Cut 1st and last digit AnSatz.Nummer in title.
//ES 09.01.2016 Drucke Eingangsbestätigung API
//XF 16.02.2016 Geschäfftsführer nur Jan-Jörg Müller-Seiler
//XF 07.07.2017 Nicht drucken Firmenname in PB
//MS 03.11.17 Das Enddatum des Prüfberichts wird jetzt mit Uhrzeit gedruckt.
//MS 28.03.2018
//Die Prüfberichte sollen mehrsprachig gedruckt werden können. Derzeit sind Deutsch und Englisch möglich.
//Falls beide Sprachen gewünscht sind, sind unterschiedliche Situationen zu beachten, in denen beide Sprachen
//in einem Bericht zusammengefasst werden und solche, in denen für jede Sprache einer erzeugt wird.
//Daher haben viele der Druck-Routinen einen zusätzlichen Parameter (TStrings) für Sprachen bekommen.
//Wenn dieser nil ist, werden die Sprachen in der Routine "DruckePruefBerichtSub3" bestimmt.
//MS 08.03.2019
// 1. FTP-Versand von Prüfberichten eingebaut.
//    Flag "PB_PerFTP" aus Kundenstamm wird hierzu abgefragt.
// 2. Zusammenfassen der (in probe2.pas) ausgewählten Prüfberichte zu einer XML-Datei.
//    Flag "EinXML" aus Kundenstamm wird hierzu abgefragt.
//MS 11.03.2020
//Schnittstelle zur "Nevis"-Software eingebaut
//MS 19.10.2021
//In den Ergebnissen können jetzt Maximalwerte eingegeben werden.
//die beim Druck der Prüfberichte berücksichtigt werden, sofern in der entsprechenden Analyse
//die Ergebnisdarstellung 1,2,3 oder 6 eingestellt ist.



unit Auswert;

{$WARN UNIT_PLATFORM OFF}
{$WARN SYMBOL_PLATFORM OFF}

interface

uses Forms,Classes,StdCtrls,ComCtrls, Windows, Graphics, Controls, StrUtils,System.TypInfo,
     Typen, Sonstig, Druck1, Calls, MVz, XMLDoc, XMLIntf, RegularExpressionsCore, Inifiles, uPDF,
     dFTP, uHeristo, dHeristo, uAnHeristo, uPruefParaConst, uExportParameter;

//uses Forms,Classes,StdCtrls,ComCtrls, Graphics, Sonstig, Druck1, Calls, MVz;

const
   // Maximaler Platz, der zum Druck einer Chargenzeile in einem englischen Prüfbericht verfügbar ist.
   cVerfuegbareChargenPlatzEn = 47;
   // Maximaler Platz, der zum Druck einer Chargenzeile in einem deutschen Prüfbericht verfügbar ist.
   cVerfuegbareChargenPlatzDE = 52;
   cFTP_TransferOrdner = 'FTP_Transfer';
   cHeristo_TransferOrdner = 'Heristo_Transfer';
   cDruckAufAnderenKunden = -1;

procedure CheckTextFit(var aText, aRest : string; aX4 : Integer);

procedure DruckePruefBerichtSub(FormularArt:integer; KuNr:integer; MaxSeitenzahl:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             FuerKunde  : Byte;                                 //MD 17.10.2012
                             MitKopf    : Boolean;                             //MD 20.02.2012
                             aSprachen  : TStrings;                              //MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

procedure DruckePruefBerichtSub2(FormularArt:integer; KuNr:integer; MaxSeitenzahl:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             FuerKunde  : Byte;                                 //MD 17.10.2012
                             MitKopf    : Boolean;
                             xmlPrint: boolean;                             //KAF 22.06.2015
                             aSprachen  : TStrings;                              //MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

procedure DruckePruefBerichtSub3(FormularArt:integer; KuNr:integer; MaxSeitenzahl:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             FuerKunde  : Byte;                                 //MD 17.10.2012
                             MitKopf    : Boolean;
                             xmlPrint   : boolean;                              //KAF 22.06.2015
                             ForcedKunde: integer;                              //XF 20.03.2017
                             aSprachen  : TStrings;                              //MS 27.03.2018
                             var aAktuelleSeite : integer
                             );
procedure DruckePruefBericht(MitLogo,AiFlag:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             aEinBerichtWennMehrsprachig : Boolean;             // MS 26.03.2018
                             aSprachen : TStrings;                               // MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

procedure DruckePruefBericht2(MitLogo,AiFlag:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             xmlPrint: boolean;                                 //KAF 22.06.2015
                             aEinBerichtWennMehrsprachig : Boolean;             // MS 26.03.2018
                             aSprachen : TStrings;                               // MS 27.03.2018
                             var aAktuelleSeite : integer
                             );
procedure DruckePruefBericht3(MitLogo,AiFlag:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             xmlPrint   : boolean;
                             isBatchJob : boolean;                              //XF 19.01.2016
                             aEinBerichtWennMehrsprachig : Boolean;             // MS 26.03.2018
                             aSprachen : TStrings;                               // MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

procedure DruckePruefBericht4(MitLogo,AiFlag:boolean; aKundeNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             xmlPrint   : boolean;
                             isBatchJob : boolean;                              //XF 19.01.2016
                             ForcedKunde: integer;                              //XF 20.03.2017
                             aEinBerichtWennMehrsprachig : Boolean;             //MS 26.03.2018
                             aSprachen : TStrings;                              // MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

procedure AuftragDrucken(DokuArt,RgKopf:integer;
                         var Data:AuftragType_Ladis;
                         var ms : TMemoryStream; var Drucker:TDru;
                         PDFMailer: Boolean; PIDat: TTag; TatManuellDaten:String; PINummer:String);
//MD 20.02.2012 Beginn                                                          //MD 15.04.2013
procedure DruckeSammelPruefBericht(MitLogo:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var Drucker: TDru);
procedure DruckeSammelPruefBerichtSub(FormularArt:integer; KuNr:integer; MaxSeitenzahl:integer;
                             var Data   : ProbenType;
                             var Drucker: TDru;
                             MitKopf    : Boolean);                             //MD 20.02.2012
//MD 20.02.2012 Ende                                                            //MD 15.04.2013
procedure DruckeEingangsbestaetigung(var Data:ProbenType; var Drucker:TDru); // ES 09.01.2016



implementation

uses  Messages, SysUtils, FileCtrl, Dialogs,Math,dC13,System.Generics.Collections,uNevisconst,
      NetzIO, Funktion, Film, InfoText, Combo, dErgebnisText, uNevis, uFixPara, uStringlistEx,
      uPruefPara, uPruefsatz, uAnalyse, uKunde, uDocuwareTyp, uDocuware, uDocuwarePara, uZusatzInfo, uNummernliste, uKundeEx, uAnalysenManager,
  uProbe, uException, uMesswertExDB, uMesswertEx, uAnalyseDB, JclStrings, dKonfig,
  dMethode, uMethode, uMethodenManager, uPbVersandManager, uPbVersandDB,uPruefsatzPara,uParameterDB,
  PDFCreator_TLB, dDB, uConvertDatum, uExport, uExportCSV, dSyncDB, uHoneytraceManager;

const
  cMaxWertFloatFormat = '0.#####';

type
  // MS 01.07.2020
  // Der Record wurde bisher redundant! lokal in verschiedenen Procedures deklariert.
  TWarr = record
    aktiv: Byte;
    Para1: string;
    Para2: string;
    Wert2: string;
    Einheit: string;
    Spec1: string;
    Spec2: string;
    Meth: string;
    Hochzahl: string;
    BezeichnungD: string;
    MaxWertGruenV: string;
    MaxWertGelbV: string;
    MaxWertNnV: string;
    MaxWertNbV: string;
    Para2D: string;
    Para2E: string;
  end;

type
  TTitelSpalten = (tspParameter, tspDescription, tspResult, tspUnit, tspMaxLevel, tspMethod );
const
  cTitelText : array[TSprache.Deutsch..TSprache.Englisch, TTitelSpalten]of string[20] =
      ( ('Parameter', 'Ergebnistext', 'Ergebnis','Einheit','Höchstw.','Methode'),
        ('Parameter', 'Description', 'Result','Unit','Max. level','Method')
      );

var
       xmlTemp,
         xmlPath,xmlPathEx,
         xmlPbId,xmlDestinationFile,xmlDate,xmlNumber,xmlPaNumber,xmlClientOrder,xmlClientId,
         xmlClientName,xmlClientAddress1,xmlClientAddress2,xmlClientStreet,xmlClientPostalCode,xmlClientCity,
         xmlClientCountry,xmlClientEmail,xmlClientFax,xmlPiNumber,xmlPiNumberProduct,xmlPiNumberDescription1,
         xmlPiNumberDescription2,xmlPiNumberDescription3, xmlPiNumberDescription4,xmlPiNumberReceivedData,xmlPiNumberReceivedVia,xmlPiNumberReceivedTemperature,
         xmlPiNumberReceivedStored,xmlPiNumberReceivedPackaging,xmlPiNumberReceivedQuantity,
         xmlPiNumberReceivedSeal,xmlAnalysisId,xmlAnalysisDescription, xmlAnalysisKurzText,xmlAnalysisStart,
         xmlAnalysisEnd,xmlResultsParameter,xmlResultsParameterParam,xmlResultsParameterDescription,
         xmlResultsParameterValue,xmlResultsParameterUnits,xmlResultsParameterMethod,xmlInterpretation : string;
       xmlPathNachKunde, xmlPathNachKundeEx, FTP_XML_Pfad : string;
       xmlFixListeNr,xmlWerListeNr,xmlFixListItem : integer;
       Xml: TXMLDocument;
       f : TStringList;
       position : integer;
       regEx: TPerlRegEx;
       isOurReferenceHasPINummer : boolean;

procedure CheckTextFit(var aText, aRest : string; aX4 : Integer);
begin
  aRest := '';
  while GetArialTextLen(36,1,0,0,aText)>aX4/10 do
  begin
    aRest := aText[Length(aText)] + aRest;
    Delete(aText,Length(aText),1);
  end;
end;


//KAF 18.06.2015 Change format date 26.12.2015 to 2015-12-26
function DateFormat(var Date:string):string;
begin
  Result:=Copy(Date, 7, 4)+'-'+Copy(Date, 4, 2)+'-'+Copy(Date, 1, 2);
end;

//KAF 18.06.2015
function ClearResultsParameters(aExportParameterList: TExportParameterList;
                                aLadisPruefSatz: PruefType;
                                aLadisAnalyse: AnalyseType;
                                aLadisKunde: KundenType
                                ):IExportParameter;
begin
  xmlResultsParameterParam:='';
  xmlResultsParameterDescription:='';
  xmlResultsParameterValue:='';
  xmlResultsParameterUnits:='';
  xmlResultsParameterMethod:='';
  xmlFixListeNr:=0;
  xmlWerListeNr:=0;
  xmlFixListItem:=0;

  aExportParameterList.Add(TExportParameter.Create());
//  aExportParameterList.Add(TExportParameter.Create(aLadisPruefSatz,
//                                                   TAnalyse.Create(aLadisAnalyse),
//                                                   TKunde.Create(aLadisKunde)));
  result := TExportParameter(aExportParameterList.Last);
end;

//KAF 18.06.2015
procedure CreateResultsParameters(xmlResultsParameterParam,xmlResultsParameterDescription,xmlResultsParameterMethod,xmlResultsParameterValue,xmlResultsParameterUnits : string; xmlFixListeNr,xmlWerListeNr,xmlFixListItem,xmlItemNr : integer;
                                  aXmlResultParamterEx : TStringlist; aExportParameter: IExportParameter);
  var
    paramIdStr,xmlAnalysisIdStr : string;
    mPara : TStringlist;
begin

  xmlAnalysisIdStr:='';
  if length(xmlAnalysisId)>0 then xmlAnalysisIdStr:=Copy(xmlAnalysisId, 2, length(xmlAnalysisId)-2);

  //KAF 23.06.2015
  if xmlFixListeNr=0
  then begin
    if xmlWerListeNr<>0
    then paramIdStr:=xmlAnalysisIdStr+'_W'+IntToStr(xmlWerListeNr)
    else paramIdStr:=xmlAnalysisIdStr+'_#'+IntToStr(xmlItemNr);
  end else paramIdStr:=xmlAnalysisIdStr+'_F'+IntToStr(xmlFixListeNr)+'_P'+IntToStr(xmlFixListItem);

  //
  xmlResultsParameterMethod := StringReplace(xmlResultsParameterMethod, '(a)', '', [rfReplaceAll, rfIgnoreCase]);
  //
  xmlResultsParameter:=xmlResultsParameter+#13#10+
           '    [[[PARAMETER ID="'+paramIdStr+'"]]]'+#13#10+
           '      [[[PARAM]]]'+xmlResultsParameterParam+'[[[/PARAM]]]'+#13#10+
           '      [[[DESCRIPTION]]]'+xmlResultsParameterDescription+'[[[/DESCRIPTION]]]'+#13#10+
           '      [[[RESULT]]]'+#13#10+
           '        [[[VALUE]]]'+xmlResultsParameterValue+'[[[/VALUE]]]'+#13#10+
           '        [[[UNITS]]]'+xmlResultsParameterUnits+'[[[/UNITS]]]'+#13#10+
           '      [[[/RESULT]]]'+#13#10+
           '      [[[METHOD]]]'+xmlResultsParameterMethod+'[[[/METHOD]]]'+#13#10+
           '    [[[/PARAMETER]]]';


  mPara := TStringlist.Create;
  mPara.Values['PARAMETER'] := paramIdStr;
  mPara.Values['PARAM'] := xmlResultsParameterParam;
  mPara.Values['DESCRIPTION'] := xmlResultsParameterDescription;
  mPara.Values['RESULT_VALUE'] := xmlResultsParameterValue;
  mPara.Values['RESULT_UNITS'] := xmlResultsParameterUnits;
  mPara.Values['PARAM_METHOD'] := xmlResultsParameterMethod;
  aXmlResultParamterEx.AddObject(mPara.Values['PARAMETER'],mPara);

  aExportParameter.Description := xmlResultsParameterDescription;
  aExportParameter.ParameterName := xmlResultsParameterDescription;
  aExportParameter.Wert := xmlResultsParameterValue;
  aExportParameter.ParameterNo := paramIdStr;
  aExportParameter.BezeichnungD := xmlResultsParameterParam;
  aExportParameter.Methode := xmlResultsParameterMethod;
  aExportParameter.Einheit := xmlResultsParameterUnits;
end;

procedure BestimmeFormularNr(FormularArt,Sprache:integer; PiDat:TTag; var Formular1,Formular2:integer);
var i : integer;
{FormularArt: 1 = Papierversion Prüfbericht;
              2 = PDF- Version Prüfbericht;
              3 = PapierVersion PrüfAuftrag;
              4 = PDF- Version Prüfauftrag}
begin
  Formular1:=1; Formular2:=2;  // als Vorbelegung
  for i:=1 to 15 do
    if (Fix.FixData.FormularVerwaltung[i].gueltigab>0) and
       (Fix.FixData.FormularVerwaltung[i].gueltigab<=PiDat)                     //MD 29.08.2012 geändert weil Erstelldatum die relevant
      then
        case FormularArt of
          1 : begin
                if Sprache=1
                  then
                    begin
                      Formular1:=Fix.FixData.FormularVerwaltung[i].PbDru.E1;
                      Formular2:=Fix.FixData.FormularVerwaltung[i].PbDru.E2;
                    end
                  else
                    begin
                      Formular1:=Fix.FixData.FormularVerwaltung[i].PbDru.D1;
                      Formular2:=Fix.FixData.FormularVerwaltung[i].PbDru.D2;
                    end;
            end;
          2 : begin
                if Sprache=1
                  then
                    begin
                      Formular1:=Fix.FixData.FormularVerwaltung[i].PbPdf.E1;
                      Formular2:=Fix.FixData.FormularVerwaltung[i].PbPdf.E2;
                    end
                  else
                    begin
                      Formular1:=Fix.FixData.FormularVerwaltung[i].PbPdf.D1;
                      Formular2:=Fix.FixData.FormularVerwaltung[i].PbPdf.D2;
                    end;
            end;
          3 : begin
                if Sprache=1
                  then
                    begin
                      Formular1:=Fix.FixData.FormularVerwaltung[i].AiDru.E1;
                      Formular2:=Fix.FixData.FormularVerwaltung[i].AiDru.E2;
                    end
                  else
                    begin
                      Formular1:=Fix.FixData.FormularVerwaltung[i].AiDru.D1;
                      Formular2:=Fix.FixData.FormularVerwaltung[i].AiDru.D2;
                    end;
            end;
          4 : begin
                if Sprache=1
                  then
                    begin
                      Formular1:=Fix.FixData.FormularVerwaltung[i].AiPdf.E1;
                      Formular2:=Fix.FixData.FormularVerwaltung[i].AiPdf.E2;
                    end
                  else
                    begin
                      Formular1:=Fix.FixData.FormularVerwaltung[i].AiPdf.D1;
                      Formular2:=Fix.FixData.FormularVerwaltung[i].AiPdf.D2;
                    end;
            end;
        end;
end;

procedure PB_BriefkopfInterpreter(var Stl:TStringlist; var Drucker:TDru; {##}
                               var AddrY,AnalyseY,AnalyseEndY,PageY : real;
                               var UnterschriftY,UnterschriftDY : real;
                               var UnterschriftBildFlag : boolean;
                               GrafikArt : integer);
    var i,z : integer;
        LeftFlag,b1,b2 : boolean;
        x,y,dy,Stretchfaktor : real;
        Color,Gross,Style,Dick,Art,x1,x2,y1,y2 : integer;
        st,sh,Schrift,ImageName : string;
        Bitmap : Graphics.TBitmap;
        LSatz : Kundentype;                                                     //MD 01.11.2011
    begin
      LeftFlag:=true; Color:=0; Gross:=40; Style:=0; x:=1; y:=1; dy:=1;
      StretchFaktor:=4;
      Schrift:='COURIER NEW';
      Drucker.SetSchrift(40,0,0,'COURIER NEW');
      Drucker.SetStyle(-1,-1,-1);
      for z:=0 to Stl.Count-1 do
      begin
       st:=Stl[z];
       if Lefts(st,1)='#'
        then
          begin
            Delete(st,1,1);
            sh:=Strip(Ups(st));
            b1:=false; b2:=false;
            ImageName:='';
            while Length(sh)>0 do
             begin
              sh:=Strip(sh);
              i:=Pos(';',sh); if i=0 then i:=Length(sh)+1;
              st:=Copy(sh,1,i-1);
              Delete(sh,1,i);
              if Lefts(st,3)='XR='    then begin LeftFlag:=false; x:=Valr(Copy(st,4,15)); end;
              if Lefts(st,2)='X='     then begin LeftFlag:=true; x:=Valr(Copy(st,3,15)); end;
              if Lefts(st,2)='Y='     then y:=Valr(Copy(st,3,15));
              if Lefts(st,3)='DY='    then dy:=Valr(Copy(st,4,15));
              if Lefts(st,6)='COLOR=' then begin b1:=true; Color:=Vali(Copy(st,7,8)); end;
              if Lefts(st,2)='G='     then begin b1:=true; Gross:=Vali(Copy(st,3,3)); end;
              if Lefts(st,5)='TYPE='  then begin b1:=true; Schrift:=Copy(st,6,40); end;
              if Lefts(st,8)='STRETCH=' then StretchFaktor:=Valr(Copy(st,9,10));
              if Lefts(st,5)='BILD='  then ImageName:=Strip(Copy(st,6,50));
              if Lefts(st,6)='STYLE='
                then
                  begin
                    Style:=0; b2:=true;
                    if Pos('B',Copy(st,7,3))>0 then Style:=Style or 1;
                    if Pos('U',Copy(st,7,3))>0 then Style:=Style or 2;
                    if Pos('I',Copy(st,7,3))>0 then Style:=Style or 4;
                  end;
              if Lefts(st,7)='RAHMEN='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.RahmenXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,6)='LINIE='
                then
                  begin
                    Delete(st,1,6);
                    i:=Pos(',',st); x1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); x2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.DrawXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,7)='FLÄCHE='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Drucker.RechteckXY(x1,y1,x2,y2,Color);
                  end;
              if Lefts(st,9)='POSITION='
                then
                  begin
                    Delete(st,1,9);
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AddrY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);          // 12
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AnalyseY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);       // 20
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AnalyseEndY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);    // 65
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    PageY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);          // 9
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);  // 0
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftDY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i); // 7
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftBildFlag:=ValNr(Copy(st,1,i-1))=1; if i>0 then Delete(st,1,i); // 1
                    //i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                  end;
             end;
            if b1 then Drucker.SetSchrift(Gross,Color,0,Schrift);
            if b2
              then
                begin
                  Drucker.SetStyle(-1,-1,-1);
                  if (Style and 1)>0 then Drucker.SetStyle(1,0,0);
                  if (Style and 2)>0 then Drucker.SetStyle(0,1,0);
                  if (Style and 4)>0 then Drucker.SetStyle(0,0,1);
                end;
            if Length(ImageName)>0
              then
                begin
                  try
                    if Ups(Rights(ImageName,4))='.JPG'
                      then
                        try
                          Bitmap:=GetJpegBitmap(NormDirVz+ImageName,0,0) // Grafik in Originalgröße aus JPG laden
                        except
                          Bitmap:=nil;  // es gibt kein Bild
                        end
                      else
                        begin
                          Bitmap:=nil;
                          if FileExists(NormDirVz+ImageName)
                            then
                              try
                                Bitmap:=TBitmap.Create;
                                Bitmap.LoadFromFile(NormDirVz+ImageName)
                              except
                                FreeAndNil(Bitmap);
                              end;
                        end;
                    if Assigned(Bitmap)
                      then
                        begin
                          if GrafikArt in [0,2]
                            then Drucker.BildXYalternativ(x,y,Bitmap,StretchFaktor);
                          if GrafikArt in [0,1]
                            then Drucker.BildXY(x,y,Bitmap,StretchFaktor);
                        end;
                  finally
                    if Assigned(Bitmap) then Bitmap.Free;
                  end;
                end;
          end
        else
          begin
            if LeftFlag
              then Drucker.PrintXYreal(x,y,st)
              else
                begin
                  Drucker.PrintXYreal(x+1,y,'');
                  Drucker.PrintXYR(-1,-2,st);
                end;
            y:=y+dy;
          end;
      end;
    end;                                                                   {##}

{procedure Anfangsteil(Folgeseite:boolean; Formular1,Formular2:integer;
                               var AddrY,AnalyseY,AnalyseEndY,PageY : real;
                               var UnterschriftY,UnterschriftDY : real;
                               var UnterschriftBildFlag : boolean;
                               GrafikArt : integer;
                               var y:integer;
                               var ry:real;
                      var Drucker:TDru);
   var i,my,x1,x2,x3,x4 : integer;
       st : string;
       psa,psb : string;
       r : real;
       Stl : TStringlist;
       ZuSatz : ZusatzTextType;
   begin
    with Drucker do
    begin
      StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
      if Folgeseite=false then i:=Formular1 else i:=Formular2;
      Stl:=TStringlist.Create;
      LoadKopfText(Stl,i);
      //BriefkopfInterpreter(Stl,Drucker);   // setzt auch die Zeilenvariablen als Definition neu
      PB_BriefkopfInterpreter(Stl,Drucker,AddrY,AnalyseY,AnalyseEndY,PageY,
                              UnterschriftY,UnterschriftDY,UnterschriftBildFlag,
                              GrafikArt);
      Stl.Free;

      //PrintKopf; ******* muss sein
      if Folgeseite
        then
          begin
            PrintNr:=15;
            y:=15;  // wird für Rahmen als obere Zeile verwendet
            ry:=y;
            exit;
          end;

      psf:=Strip(KuSatz.Firma);
      psz:=Strip(KuSatz.Zusatz1);
      ps1:='';
      if Length(Strip(KuSatz.Zusatz2))>0
        then begin ps1:=psf; psf:=psz; psz:=Strip(KuSatz.Zusatz2); end; // neu ab 7.7.05
      pss:=Strip(KuSatz.Postfach);
      psl:=Strip(KuSatz.Land);
      pso:=Strip(Strip(KuSatz.PostfachPlz)+' '+Strip(KuSatz.Ort));
      if Length(pss)=0
        then
          begin
            pss:=Strip(KuSatz.KStrasse);
            pso:=Strip(Strip(KuSatz.Plz)+' '+Strip(KuSatz.Ort));
          end
        else pss:=gx('684:Postfach ')+pss;
      if Length(Strip(KuSatz.Berichtadresse.Firma))>0
        then
          begin
            ps1:='';
            psf:=Strip(KuSatz.Berichtadresse.Firma);
            psz:=Strip(KuSatz.Berichtadresse.Zusatz);
            pss:=Strip(KuSatz.Berichtadresse.Strasse);
            psl:=Strip(KuSatz.BeLand);
            pso:=Strip(Strip(KuSatz.Berichtadresse.Plz)+' '+Strip(KuSatz.Berichtadresse.Ort));
          end;
      if Length(psz)=0 then begin psz:=psf; psf:=ps1; ps1:=''; end; // erw.s.o. 7.7.05
      SetSchrift(30,0,0,'Arial');
      if Sprache=1
        then st:=gx('685:Client:')
        else st:=gx('686:Auftraggeber:');
      if Length(ps1)>0 then ry:=AddrY else ry:=AddrY+1;
      PrintXYreal(2,ry,st);
      SetSchrift(42,0,0,'Arial');
      SetStyle(1,0,0);
      r:=0;
      if Length(ps1)>0
        then PrintXYreal(2,ry+0.9,ps1);
      if Length(psf)=0
        then r:=0.5
        else PrintXYreal(2,ry+2,psf);
      PrintXYreal(2,ry+3.1-r,psz);
      PrintXYreal(2,ry+4.2-r,pss);
      if Length(psl)>0
        then
          begin
            PrintXYreal(2,ry+5.3-r,Ups(pso));
            PrintXYreal(2,ry+6.4-r,Ups(psl));
          end
        else
          begin
            PrintXYreal(2,ry+5.3,pso);
          end;
      SetStyle(-1,0,0);
      SetSchrift(36,0,0,'');
      if Length(Strip(KuSatz.Telefax))>0
        then PrintXYR(80,15,gx('687:FAX: ')+Strip(KuSatz.Telefax));
      if Length(Strip(KuSatz.eMail))>0
        then PrintXYR(80,16,gx('688:E-Mail: ')+Strip(KuSatz.eMail));
      if Length(Strip(PSatz.KundenAuftrag))>0
        then
          begin
            if Sprache=1 then st:=gx('689:Your order no. ') else st:=gx('690:Ihre Bestell-Nr. ');
            SetStyle(1,0,0);
            PrintXYR(80,17,st+Strip(PSatz.KundenAuftrag));
            SetStyle(-1,0,0);
          end;

      y:=20; my:=y;
      RahmenXY(1,y,81,y-1,2,0,0);
      SetSchrift(36,0,0,'');
      psa:=Strip(Data.Charge1);
      psb:=Strip(Data.Charge2);
      if Length(psa)=0 then begin psa:=psb; psb:=''; end;
      if Sprache=1 then x4:=46 else x4:=50;

      yy:=0;  // psa muss immer belegt sein
      if Length(psb)>0 then yy:=yy+1;
      while GetArialTextLen(36,1,0,0,psa)>x4/10 do Delete(psa,Length(psa),1);
      while GetArialTextLen(36,1,0,0,psb)>x4/10 do Delete(psb,Length(psa),1);
      if Sprache=1
        then
           begin             // englisch
              SetStyle(1,0,0);
              PrintXY(2,y,gx('691:Our reference no.'));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('692:Product'));
              PrintXY(2,y+2,gx('693:Sample description / Batch'));
              x2:=25;
           end
        else
            begin
              SetStyle(1,0,0);
              PrintXY(2,y,gx('694:Unsere Proben-Nr. '));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('695:Produkt'));
              PrintXY(2,y+2,gx('696:Kennung / Charge'));
              x2:=19;
            end;

      SetStyle(1,0,0);
      PrintXY(x2,y,cxPI+GetPiKey(Data.PIDat,Data.PiLfd));
      SetStyle(-1,0,0);
      PrintXY(x2,y+1,Strip(Data.Produkt));
      SetStyle(1,0,0);
      PrintXY(x2,y+2,psa);
      if yy>=1 then PrintXY(x2,y+3,psb);
      SetStyle(-1,0,0);
      y:=y+yy+3;
      for i:=my to y-1 do PrintXY(x2-1,i,':');

      Stl:=TStringlist.Create;
      for i:=0 to 12 do Stl.Add('');  // alle Felder als Leerfelder anlegen
      SetSchrift(30,0,0,'');
      if Sprache=1
        then
          begin             // englisch
            x1:=2; x2:=25; x3:=49; x4:=64;
            Stl[0]:=gx('697:Sample received on / transported by');
            Stl[1]:=gx('698:Sample temp. when received / stored');
            Stl[2]:=gx('699:Packaging / Quantity');
            Stl[3]:=gx('700:Seal');
            Stl[4]:=gx('701:Sampling by');
            Stl[5]:=gx('702:Start / End of analysis');
            calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
            sh:=Strip(ZuSatz.TextE);
            if Length(sh)>0 then sh:=gx('703: via ')+sh;
            Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
            Stl[7]:=Strip(Data.Temperatur);
            st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
            calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
            Stl[8]:=Strip(ZuSatz.TextE)+st;
            calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
            Stl[9]:=Strip(ZuSatz.TextE);
            sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('704:Client');
            Stl[10]:=sh;
            if PSatz.Ende.Dat=0 then PSatz.Ende.Dat:=PSatz.Beginn.Dat;
            if PSatz.Ende.Dat>0
              then Stl[11]:=DatumStri(PSatz.Beginn.Dat)+' / '+DatumStri(PSatz.Ende.Dat);
          end
        else
          begin
            x1:=2; x2:=19; x3:=42; x4:=64;
            Stl[0]:=gx('705:Probeneingang-/transport');
            Stl[1]:=gx('706:Probennahme durch');
            Stl[2]:=gx('707:Verpackung / Menge');
            Stl[3]:=gx('708:Verschlusssicherung');
            Stl[4]:=gx('709:Eingangs-/Lagertemperatur');
            Stl[5]:=gx('710:Beginn / Ende der Untersuchungen');
            calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
            sh:=Strip(ZuSatz.TextD);
            if Length(sh)>0 then sh:=gx('711: per ')+sh;
            Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
            sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('712:Auftraggeber');
            Stl[7]:=sh;
            st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
            calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
            Stl[8]:=Strip(ZuSatz.TextD)+st;
            calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
            Stl[9]:=Strip(ZuSatz.TextD);
            Stl[10]:=Strip(Data.Temperatur);
            if PSatz.Ende.Dat=0 then PSatz.Ende.Dat:=PSatz.Beginn.Dat;
            if PSatz.Ende.Dat>0
              then Stl[11]:=DatumStri(PSatz.Beginn.Dat)+' / '+DatumStri(PSatz.Ende.Dat);
          end;

      for i:=0 to 2 do
        begin
          PrintXY(x1,y+i,Stl[0+i]);
          PrintXY(x2-1,y+i,':');
          PrintXY(x2,y+i,Stl[6+i]);
          PrintXY(x3,y+i,Stl[3+i]);
          PrintXY(x4-1,y+i,':');
          PrintXY(x4,y+i,Stl[9+i]);
        end;
      y:=y+2;
      RahmenXY(1,y+1,81,y,2,0,0);
      Stl.Free;

      //my:=y+2;  // 12.03.08 Platz einsparen
      y:=y+2;
      //r:=my+LegendeYAnz+ErgebnisYAnz;
      //if UnterschriftY=0
      //  then r:=r+UnterschriftYAnz
      //  else r:=r;
      //r:=r+RumpfYAnz;
      //if UnterschriftY=0
      //  then rend:=AnalyseEndY
      //  else rend:=UnterschriftY-UnterschriftYAnz;

      //if r>AnalyseEndY
      //  then r:=r+1;  // eine Leerzeile einfügen
      //i:=Trunc(r);
      //if r>i then i:=i+1;

      if Sprache=1
        then st:=gx('713:ANALYSIS REQUESTED: ')+Strip(AnSatz.LangtextE)
        else st:=gx('714:PRÜFAUFTRAG: ')+Strip(AnSatz.LangtextD);
      i:=45;
      repeat
        i:=i-1;
      until GetArialTextLen(i,1,1,0,st)<6.3;
      SetSchrift(i,0,0,'');
      SetStyle(1,1,0);
      PrintXYreal(2,y-0.5,st);
      SetStyle(-1,-1,0);
      y:=y+1;
      SetSchrift(40,0,0,'');
      ry:=y;     // y für oberen Rand der Tabelle merken
    end;
   end;
    }


procedure DruckePruefBerichtSub(FormularArt:integer; KuNr:integer; MaxSeitenzahl:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             FuerKunde  : byte;                                 //MD 17.10.2012
                             MitKopf    : Boolean;
                             aSprachen  : TStrings;                              //MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

begin
  DruckePruefBerichtSub2(FormularArt,KuNr,MaxSeitenzahl,Data,PSatz,AnSatz,Drucker,FuerKunde,MitKopf,false,aSprachen,aAktuelleSeite);
end;

procedure DruckePruefBerichtSub2(FormularArt:integer; KuNr:integer; MaxSeitenzahl:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             FuerKunde  : byte;                                 //MD 17.10.2012
                             MitKopf    : Boolean;
                             xmlPrint   : boolean;
                             aSprachen  : TStrings;                              //MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

begin
  DruckePruefBerichtSub3(FormularArt,KuNr,MaxSeitenzahl,Data,PSatz,AnSatz,Drucker,FuerKunde,MitKopf,xmlPrint, 0, aSprachen, aAktuelleSeite);
end;

procedure PruefPB(aPSatz:PruefType; aAnSatz : AnalyseType);
var
  mPbNr: string;
  mPbNr64: Int64;
  mFehlerText: TStringList;
begin
  mFehlerText := TStringList.Create();
  try
    mPbNr := GetPiKey(aPSatz.PbDat,aPSatz.PbLfd);
    TryStrToInt64(mPbNr,mPbNr64);
    if (mPbNr64 = 0)
    then begin
      mFehlerText.Clear;
      mFehlerText.Add(Format('PI "%s" Zeile-Nr: %d',[GetPiKey(aPSatz.PiDat,aPSatz.PiLfd), aPSatz.ULfd]));
      mFehlerText.Add(Format('Analyse-Nr. %d --- %s',[aPSatz.Analyseart, Strip(aAnSatz.Oberbegriff)]));
      mFehlerText.Add('');
      mFehlerText.Add('Der Prüfbericht kann nicht gedruckt werden');
      mFehlerText.Add('Die PB-Nr. ist nicht gesetzt!');
      mFehlerText.Add('');
      mFehlerText.Add(Format('PI -> %s',[GetPiKey(aPSatz.PiDat,aPSatz.PiLfd)]));
      mFehlerText.Add(Format('PB -> %s',[mPbNr]));
      mFehlerText.Add('');
      mFehlerText.Add('Bitte prüfen Sie die PI und die PB-Nr!');
      raise Exception.Create(mFehlerText.Text);
    end;//if
  finally
    mFehlerText.Free;
  end;
end;

procedure DruckePruefBerichtSub3(FormularArt:integer; KuNr:integer; MaxSeitenzahl:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             FuerKunde  : byte;                                 //MD 17.10.2012
                             MitKopf    : Boolean;
                             xmlPrint   : boolean;
                             ForcedKunde: integer;
                             aSprachen  : TStrings;                              //MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

var i,i1,y,yy,Len,j,j1,k,mk,Sprache,mx,hx, mSprachIndex : integer;
    GrafikArt : integer;
    Formular1,Formular2 : integer;
    st,sh,ps1,mFirma,mKundeZusatz,pss,pso,psa,psb,psc,psl,sth,Lastst : astring;             //MD 12.10.2012
    lsh,ErgebnisSt : ansistring;
    UnterschriftBilddatei,Hochzahl : string;
    FortsetzungFolgt : string;
    ayr : real;
    r,r1,r2,r3,r4,zr1,zr2,zr3,ry,ny : real;
    ErgebnisStl : TStringlist;
    LegendeStl : TStringlist;
    UnterschriftStl : TStringlist;
    MethodenStl : TStringlist;
    // Der Prüfbericht kann jetzt auch in mehreren Sprachen gedruckt werden
    mSprachenListePB : TStringlist;
    // MS 15.03.2018 End
    Stlh : TStringList;                                                          //MD 12.10.2012
    ErgebnisYAnz : real;
    LegendeYAnz : real;
    UnterschriftYAnz : real;
    Wert: real;                                                                 //MD 28.11.2011
    RumpfYAnz : real;
    UnterschriftY,UnterschriftDy : real; // 0=unter dem Text, Abstand
    UnterschriftBildFlag : boolean;
    haystack : AnsiString;

    MethodenAcc : array [1..MaxPruefItems] of byte;  // 1=akkreditiert
    ParaFix : ParaFixType;
    ParaVar : ParaVarType;
    ParaWer : ParaWerType;
    fsp : TFilestream;
    MerkSt1,MerkSt2,MerkSt3 : string;
    LStatz  : Kundentype;
    // Ist in irgendeinem Ergebnis des Prüfsatztes ein Maxwert eingetragen?
    mMaxwertExists : Boolean;
    mMesswertExDB : TMesswertExDB;
    mMesswertListe : TMesswertExListe;
    mMesswertFindListe : TMesswertExListe;

    b,bn,KopfFlag,ok18 : boolean;
    //bzarr : array [1..MaxPruefItems] of byte;
    Warr :  array [1..MaxPruefItems] of TWarr;
    //IntertekFlag : integer;
    Unterseite : integer;
    Cnt : array [0..4] of integer;
    hAnSatz : AnalyseType;
    KuSatz,OrgKuSatz : KundenType;
    Struktur : StrukturType;
    Ergebnis : ErgebnisType;
    Methode : MethodeType;
    iStl,Stl : TStringlist;
    PollenStl : TStringlist;
    VerfahrenStl: TStringlist;
    AddrY,PageY,AnalyseY,AnalyseEndY : real;
    MerkPBDatum : TTag;
    HilfsPBSatz : PruefType;
    z: Integer;
    // MS 17.07.2020
    // Die AI koennen jetzt(zumindest für C13-Analysen) auch manuell bestimmt werden.
    // Das passiert nicht in Ladis, sondern extern.
    // Es werden bis zu drei Zahlen in eine DB-Tabelle geschrieben, die dann in Ladis ausgelesen wird.
    mZusatzInfoC13: TNummernListe;
    // MS 05.01.2021
    // Die AI koennen jetzt auch fuer alle auch manuell bestimmt werden.
    // Es werden bis zu fuenf Zahlen in eine DB-Tabelle geschrieben, die dann in Ladis ausgelesen wird.
    mZusatzInfoStd: TNummernListe;
    mXLinksbuendig: integer;
    mXRechtsbuendig: integer;
    mKundeEx: TKundeEx;
    mPbNrMitVersion: string;

    procedure KopiereDB_AI_In_ErgebnisTextNrArr(aNummernListe : TNummernListe);
    var
      i : integer;
    begin
       for i := 0 to aNummernListe.Count-1 do begin
         if (i > Length(PSatz.ErgebnisTextNrArr)) then
           exit;

         PSatz.ErgebnisTextNrArr[i+1] := aNummernListe.Items[i];
       end;//for
    end;

    procedure ErmittleAI(aAI_Text : TStringlist);
    var
      i,l,l1 : integer;
      mErgText : ErgTextType;
      mStl : TStringlist;
      mErgebnisExt : TStringlist;
    begin
      aAI_Text.Clear;
      mStl := TStringlist.Create;;
      mErgebnisExt := TStringlist.Create;
      try
        for l := 1 to 5 do
        begin
          // MS 20.07.2020
          // Momentan nur bei C13
          // MS 05.01.2021
          // Wird ab jetzt auch für alle anderen Analysen berücksichtigt.
          // --------------
          // PSatz.ErgebnisTextNrArr wird von aussen fuer die Routine vorbereitet!
          if (PSatz.ErgebnisTextNrArr[l] > 0)then
          begin
            mErgebnisExt.Clear;
            LoadErgText(PSatz.ErgebnisTextNrArr[l],mErgText);
            GetStlFromBuffer(mErgText.Textblock,Sizeof(mErgText.Textblock),mStl);
            if Sprache = 1
              then  // vorne alles wegnehmen
                begin
                  while (mStl.Count>0) and (Length(mStl[0])>0) do mStl.Delete(0);
                  if (mStl.Count>0) and (Length(mStl[0])=0) then mStl.Delete(0);
                end
              else
                begin
                  i:=0;
                  while (i<mStl.Count) and (Length(mStl[i])>0) do i:=i+1;  // bis max. zur Leerzeile
                  while
                  mStl.Count>i do mStl.Delete(i);
                end;
            if mStl.Count > 0 then
            begin
              for l1 := 0 to mStl.Count-1 do
                aAI_Text.Add(mStl[l1]);
            end
            else begin
              if( Sprache = 1) then
                LadisMessage('ErmittleAI -> Kein AI-Text in Englisch!')
              else
                LadisMessage('ErmittleAI -> Kein AI-Text in Deutsch!');
            end;
          end;
        end;//for
      finally
        mStl.Free;
        mErgebnisExt.Free;
      end;
    end;

    procedure BriefkopfInterpreter(var Stl:TStringlist; var Drucker:TDru); {##}
    var i,z : integer;
        LeftFlag,b1,b2 : boolean;
        x,y,dy,Stretchfaktor : real;
        Color,Gross,Style,Dick,Art,x1,x2,y1,y2 : integer;
        st,sh,Schrift,ImageName : string;
        Bitmap : Graphics.TBitmap;
    begin
      LeftFlag:=true; Color:=0; Gross:=40; Style:=0; x:=1; y:=1; dy:=1;
      StretchFaktor:=4;
      Schrift:='COURIER NEW';
      Drucker.SetSchrift(40,0,0,'COURIER NEW');
      Drucker.SetStyle(-1,-1,-1);
      for z:=0 to Stl.Count-1 do
      begin
       st:=Stl[z];
       if Lefts(st,1)='#'
        then
          begin
            Delete(st,1,1);
            sh:=Strip(Ups(st));
            b1:=false; b2:=false;
            ImageName:='';
            while Length(sh)>0 do
             begin
              sh:=Strip(sh);
              i:=Pos(';',sh); if i=0 then i:=Length(sh)+1;
              st:=Copy(sh,1,i-1);
              Delete(sh,1,i);
              if Lefts(st,3)='XR='    then begin LeftFlag:=false; x:=Valr(Copy(st,4,15)); end;
              if Lefts(st,2)='X='     then begin LeftFlag:=true; x:=Valr(Copy(st,3,15)); end;
              if Lefts(st,2)='Y='     then y:=Valr(Copy(st,3,15));
              if Lefts(st,3)='DY='    then dy:=Valr(Copy(st,4,15));
              if Lefts(st,6)='COLOR=' then begin b1:=true; Color:=Vali(Copy(st,7,8)); end;
              if Lefts(st,2)='G='     then begin b1:=true; Gross:=Vali(Copy(st,3,3)); end;
              if Lefts(st,5)='TYPE='  then begin b1:=true; Schrift:=Copy(st,6,40); end;
              if Lefts(st,8)='STRETCH=' then StretchFaktor:=Valr(Copy(st,9,10));
              if Lefts(st,5)='BILD='  then ImageName:=Strip(Copy(st,6,50));
              if Lefts(st,6)='STYLE='
                then
                  begin
                    Style:=0; b2:=true;
                    if Pos('B',Copy(st,7,3))>0 then Style:=Style or 1;
                    if Pos('U',Copy(st,7,3))>0 then Style:=Style or 2;
                    if Pos('I',Copy(st,7,3))>0 then Style:=Style or 4;
                  end;
              if Lefts(st,7)='RAHMEN='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.RahmenXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,6)='LINIE='
                then
                  begin
                    Delete(st,1,6);
                    i:=Pos(',',st); x1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); x2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.DrawXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,7)='FLÄCHE='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Drucker.RechteckXY(x1,y1,x2,y2,Color);
                  end;
              if Lefts(st,9)='POSITION='
                then
                  begin
                    Delete(st,1,9);
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AddrY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);          // 12
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AnalyseY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);       // 20
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AnalyseEndY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);    // 65
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    PageY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);          // 9
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);  // 0
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftDY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i); // 7
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftBildFlag:=ValNr(Copy(st,1,i-1))=1; if i>0 then Delete(st,1,i); // 1
                    //i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                  end;
             end;
            if b1 then Drucker.SetSchrift(Gross,Color,0,Schrift);
            if b2
              then
                begin
                  Drucker.SetStyle(-1,-1,-1);
                  if (Style and 1)>0 then Drucker.SetStyle(1,0,0);
                  if (Style and 2)>0 then Drucker.SetStyle(0,1,0);
                  if (Style and 4)>0 then Drucker.SetStyle(0,0,1);
                end;
            if Length(ImageName)>0
              then
                begin
                  try
                    if Ups(Rights(ImageName,4))='.JPG'
                      then
                        try
                          Bitmap:=GetJpegBitmap(NormDirVz+ImageName,0,0) // Grafik in Originalgröße aus JPG laden
                        except
                          Bitmap:=nil;  // es gibt kein Bild
                        end
                      else
                        begin
                          Bitmap:=nil;
                          if FileExists(NormDirVz+ImageName)
                            then
                              try
                                Bitmap:=TBitmap.Create;
                                Bitmap.LoadFromFile(NormDirVz+ImageName)
                              except
                                FreeAndNil(Bitmap);
                              end;
                        end;
                    if Assigned(Bitmap)
                      then
                        begin
                          if GrafikArt in [0,2]
                            then Drucker.BildXYalternativ(x,y,Bitmap,StretchFaktor);
                          if GrafikArt in [0,1]
                            then Drucker.BildXY(x,y,Bitmap,StretchFaktor);
                        end;
                  finally
                    if Assigned(Bitmap) then Bitmap.Free;
                  end;
                end;
          end
        else
          begin
            if LeftFlag
              then Drucker.PrintXYreal(x,y,st)
              else
                begin
                  Drucker.PrintXYreal(x+1,y,'');
                  Drucker.PrintXYR(-1,-2,st);
                end;
            y:=y+dy;
          end;
      end;
    end;                                                                   {##}
    procedure ErgebnisAufbereiten;
    var i,j,z,l,l1 : integer;                                                   //MD 08.12.2011
        Stl, StlTemp : TStringlist;                                             //MD 08.12.2011
        hStl : TStringlist;
        lsh : ansistring;
        ErgebnisSt : ansistring;
        LegendeSt  : ansistring;
        ErgText : ErgTextType;
        hZugriff : ZugriffType;
        Methode : MethodeType;
        st,sh : string;
        LSatz : Kundentype;                                                     //Md 01.11.2011
        mErgebnisExt: TStringlist;
        procedure ZeileAufbereiten(sh:astring);
        var j : integer;
            st : string;
        begin
         sh:=LStrip(sh);
         //sh := convertTabInCRLF(sh);
         while Pos('  ',sh)>0 do Delete(sh,Pos('  ',sh),1);  // alle Doppelblanks weg
         st:='';
         while Length(sh)>0 do
           begin
             j:=Pos(' ',sh); if j=0 then j:=Length(sh)+1;
             if GetArialTextLen(36,0,0,0,st+' '+Copy(sh,1,j-1))>6.5
               then      // Zeile wird sonst zu lang
                 begin
                   if Length(st)>0
                     then ErgebnisStl.Add(st);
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
           then ErgebnisStl.Add(st);
        end;
        procedure Verarbeiten(var Stl:TStringlist);
        var i,k : integer;
            lsh : ansistring;
        begin
            lsh:='';
            for i:=0 to Stl.Count-1 do
              begin
                if Length(Stl[i])=0
                  then                // eine Leerzeile erzeugt einen Absatz
                    begin
                      if Length(lsh)=0
                        then ErgebnisStl.Add('')    // durch Leerzeile auch Abschnitt einbauen
                        else ZeileAufbereiten(lsh);
                      lsh:='';
                    end
                  else lsh:=lsh+' '+LStrip(Stl[i]); // sonst verknüpfen
                repeat
                  k:=Pos('|',lsh);
                  if k>0
                    then
                      begin
                        ZeileAufbereiten(Copy(lsh,1,k-1));
                        Delete(lsh,1,k);
                      end;
//MD 24.01.2012 Beginn
                  k:=Pos(#9,lsh);
                  if k>0
                    then
                      begin
                        ZeileAufbereiten(Copy(lsh,1,k-1));
                        Delete(lsh,1,k);
                      end;
//MD 24.01.2012 Ende
                until k=0;
              end;
            if Length(lsh)>0
              then ZeileAufbereiten(lsh);
        end;



//MD 31.01.2012 Beginn
        function ZusammenfassendesErgebnis_holen(var Data:Probentype):Integer;
        var i,k:Integer;
        begin
          k:=1;                                                                   //alles ok als erste Annahme
          for i := 1 to Maxpruefauftrag do
          begin
      // MS: 15.08.2018
            if(KuSatz.Nummer = Data.PruefAuftrag[i].FuerKunde) and
              (Data.PruefAuftrag[i].PruefErgebnis > 1) then
            begin
              k:= 3;               //wenn ein Parameter falsch, dann alles falsch
            end;
          end;
          result:= k;
        end;
//MD 31.01.2012 Ende
    const cMaxLengthLegendRow = 6.5;
    var
//      mMethodenManager: TMethodenManager;
      mMethode: TMethode;
      mMethodeText: string;
    begin
      // 1. Teil: Ergebnis lt. Analysenart holen und auswerten
      if Formularart in [3,4] then exit; // Ergebnis nicht beim AI

//      mMethodenManager:= TMethodenManager.Create(Application);
      mErgebnisExt := TStringlist.Create;
      try
        Stl:=TStringlist.Create;
        try
          GetStlFromBuffer(Ergebnis.TextDE,Sizeof(Ergebnis.TextDE),Stl);
          while Stl.Count<8 do
            Stl.Add('');
          if Sprache=1 then
            i:=4
          else
            i:=0;
          LegendeSt:=Stl[i];   // Legende
          i:=1;
          // MS 28.03.2018 Beginn
          if Boolean(PSatz.StandardTextVerwenden) then
          begin
            // Standardtext. Alles wie gehabt.
            if AnSatz.WerteDarstellung=5
              then
                begin
                  i:=Zusammenfassendesergebnis_holen(Data); //MD 31.01.2012
                end
            else
              case PSatz.GesamtErgebnis of
                1 : i:=1;
                2 : i:=2;
                3 : i:=3;
              end;
          end
          else
          begin
            // Kein Standardtext. Nur Stl[0] und Stl[4] verwenden.
            Stl[1] := '';
            Stl[2] := '';
            Stl[3] := '';
            Stl[5] := '';
            Stl[6] := '';
            Stl[7] := '';
          end;
          // MS 28.03.2018 Ende
          if Sprache=1 then i:=i+4;
          ErgebnisSt:=Stl[i]; // Ergebnistext
        finally
          Stl.Free;
        end;
        // 1. feste Legende drucken
        lsh:=LegendeSt;
        if AnSatz.WerteDarstellung=5 then lsh:=''; // Zusammenfassende Beurteilung
        while Length(lsh)>0 do
          begin
            i:=Pos('|',lsh);
            if i=0 then i:=Length(lsh)+1;
            st:=Copy(lsh,1,i-1);
            while GetArialTextLen(36,0,0,0,st)<6.5 do st:=' '+st+' ';
            LegendeStl.Add(st); // merken, fertig aufbereitet
            Delete(lsh,1,i);
          end;
        if LegendeStl.Count>0 then LegendeStl.Add('<->'); // 23.05.11 Wi
        // 2. weitere Legenden drucken (programm-feste)
        // MS 22.03.2018 Beginn
        hStl:=TStringlist.Create;
       // MS 22.03.2018 Ende
        MethodenStl.Clear;
  //        hStl:=TStringlist.Create;
        Clear(MethodenAcc,Sizeof(MethodenAcc));
        for i:=1 to MaxPruefItems do
          if (Length(Strip(AnSatz.LangtextD))>0) or
             ((AnSatz.Teil[i].FixListeNr>0) and (PSatz.Messwert[i].FixListItem>0))
            then
              if PSatz.Messwert[i].EnAltMeth = 0
                then
                  begin
                    if (AnSatz.Teil[i].MethodeNr>0) and (i <= AnSatz.AnzahlWerte)       //MD 19.12.2011
                      then
                        begin
                          if MethodenStl.IndexOf(Stri(AnSatz.Teil[i].MethodeNr))<0
                            then MethodenStl.Add(Stri(AnSatz.Teil[i].MethodeNr));      // autom. aufsteigend sortiert
                        end
                      else
                        if i <= AnSatz.AnzahlWerte
                          then
                            begin
                              getParaFix(AnSatz.Teil[i].FixListeNr,PSatz.Messwert[i].FixListItem,ParaFix);
                              if MethodenStl.IndexOf(Stri(ParaFix.Methode))<0
                                then MethodenStl.Add(Stri(ParaFix.Methode));   // autom. aufsteigend sortiert
                            end
                  end
                else
  //MD 06.11.2012 Beginn
                   if (AnSatz.Teil[i].AltMethodeNr>0) and (i <= AnSatz.AnzahlWerte)
                     then
                       begin
                         if MethodenStl.IndexOf(Stri(AnSatz.Teil[i].AltMethodeNr))<0
                           then
                             if AnSatz.Teil[i].AltMethodeNr > 0
                               then MethodenStl.Add(Stri(AnSatz.Teil[i].AltMethodeNr))      // autom. aufsteigend sortiert
                               else MethodenStl.Add(Stri(AnSatz.Teil[i].MethodeNr));
                       end
                     else
                       begin
                         if (AnSatz.Teil[i].FixListeNr > 0) and (i <= AnSatz.AnzahlWerte)
                           then
                             begin
                               getParaFix(AnSatz.Teil[i].FixListeNr,PSatz.Messwert[i].FixListItem,ParaFix);
                               if MethodenStl.IndexOf(Stri(ParaFix.AltMethodeNr))<0
                                 then
                                   if ParaFix.AltMethodeNr > 0
                                     then MethodenStl.Add(Stri(ParaFix.AltMethodeNr))   // autom. aufsteigend sortiert
                                     else MethodenStl.Add(Stri(ParaFix.Methode));
                             end
                           else
                             begin
                               if i <= AnSatz.AnzahlWerte
                                 then
                                   begin
                                     if MethodenStl.IndexOf(Stri(AnSatz.Teil[i].MethodeNr))<0
                                       then MethodenStl.Add(Stri(AnSatz.Teil[i].MethodeNr))      // autom. aufsteigend sortiert
                                   end;
                             end;
                       end;

  //MD 06.11.2012 Ende
        z:=0;
        for i:=0 to MethodenStl.Count-1
        do begin
          { TODO -cMethode : GetMethode }
          GetMethode(ValNr(MethodenStl[i]),Methode);

          if Sprache=1
          then st:=Methode.VerfahrenE
          else st:=Methode.VerfahrenD;

          st:=Strip(st);
          if Length(st)>0
          then begin
            z:=z+1;
            mMethodeText := '('+Stri(z)+') '+st;  // Ziffer für später merken zum Anzeigen in den Legenden
            hStl.Add(mMethodeText);

            mMethode:= TMethode.Create;
            try
              if gMethodenManager.FindMethode(ValNr(MethodenStl[i]), mMethode)
              then begin
                if (Sprache=1)
                then hStl.AddStrings(mMethode.TextEN)
                else hStl.AddStrings(mMethode.TextDEU);
              end;
            finally
              mMethode.Free;
            end;//try
            MethodenStl[i]:=MethodenStl[i]+'A'+Stri(z);  // Unterpunkt anzeigen mit Nummer
          end;

          if (Methode.AccNac = 1)
          and (AnSatz.Akkreditiert=1)                   //MD 30.12.2011 //MD 02.01.2012
          // MS 22.04.2021 "Akkreditierung" erzwungen vom Anwender
          and (TAkkreditierStatus(PSatz.Akkreditiert) <> TAkkreditierStatus.akkNichtAkkreditiert)
          then begin
            MethodenStl[i]:=MethodenStl[i]+'a';  // acc anzeigen
            for j:=1 to MaxPruefItems
            do begin
//MD 06.11.2012 Beginn
               //falls die Methode mehrmals in der Analyse vorkommt,
               if AnSatz.Teil[j].MethodeNr=Methode.Nummer                    //auch hier das "acc"- zeichen setzen
               then MethodenAcc[j]:=1;  // für die Anzeige merken, (a) angeben

               if AnSatz.Teil[j].AltMethodeNr=Methode.Nummer
               then  MethodenAcc[j]:=1;  // für die Anzeige merken, (a) angeben

               if AnSatz.Teil[j].FixListeNr > 0
               then begin
                 getParaFix(AnSatz.Teil[j].FixListeNr,PSatz.Messwert[j].FixListItem,ParaFix);
                 if ParaFix.Methode = Methode.Nummer
                 then MethodenAcc[j]:=1;  // für die Anzeige merken, (a) angeben
               end;

               if AnSatz.Teil[j].FixListeNr > 0
               then begin
                 getParaFix(AnSatz.Teil[j].FixListeNr,PSatz.Messwert[j].FixListItem,ParaFix);

                 if ParaFix.AltMethodeNr = Methode.Nummer
                 then MethodenAcc[j]:=1;  // für die Anzeige merken, (a) angeben
               end;//if
            end; //for
          end; //if
  //MD 06.11.2012 Ende
        end;//for

          St:='';
          Stl:=TStringlist.Create;
          if Sprache=1
          then begin
//MD 01.11.2011 Begin
            Getliefer(PSatz.UnterauftragWer,LSatz);
//MD 01.11.2011 Ende
            if (PSatz.Unterauftrag=1)
            and (LSatz.Partner = 0)
            and TAnalysenManager.StaticCheckUnterauftrag(Ansatz.Nummer)                   //MD 01.11.2011
            then Stl.Add(gx('664:(S) : Placed with subcontractor.'));

            Stl.Add(gx('665:(a) : accredited method.'));
            Stl.Add(gx('666:(na) : not accredited method.'));
//            GetAnalyseart(Psatz.Analyseart,AnSatz);                             //MD 12.12.2011
//            if pos('BIO-',ups(AnSatz.Oberbegriff))> 0 then Stl.Add(gx('5544:(n.n.) : nicht nachweisbar.'));         //MD 12.12.2011

//MD 01.12.2011 Beginn
            if (PSatz.UnterauftragWer = 70815 {Linden}) and
               ((ValNr(LizPrgNummer) = 11001) or (ValNr(LizPrgNummer) = 9999))
                 then Stl.Add('(L) : location Linden.');
//MD 01.12.2011 Ende
            // Verfahrenstexte aus Methoden hinzufügen als Unterpunkte mit Großbuchstaben
            for i:=0 to hStl.Count-1
            do Stl.Add(hStl[i]);

            if AnSatz.WerteDarstellung=5 then Stl.Clear;  // Zusammenfassung
            if PSatz.PbKorrNr>0   // 17.04.2008
            then begin
              j:=PSatz.PbKorrNr-1;
              case j of
               0 : sh:='';  // Vorgänger war Original
               1..26 : sh:=Chr(64+j);
               else sh:='';
              end;
              sh:=GetPiKey(PSatz.PbDat,PSatz.PbLfd)+sh;
              if PSatz.PbKorrNr=1
                then sh:=sh+gx('667: dated ')+DatumStri(PSatz.PbDat);
              Stl.Add(gx('668:<@This report replaces report no. ')+sh+'.@>');
            end;//if
          end
          else
          begin
    //MD 01.11.2011 Begin
                Getliefer(PSatz.UnterauftragWer,LSatz);
    //MD 01.11.2011 Ende
                if (PSatz.Unterauftrag=1)
                and (LSatz.Partner = 0)
                and TAnalysenManager.StaticCheckUnterauftrag(Ansatz.Nummer)
                then Stl.Add(gx('670:(U) : Unterauftragsvergabe.'));

                Stl.Add(gx('671:(a) : akkreditierte Methode.'));
                Stl.Add(gx('672:(na) : nicht akkreditierte Methode.'));
    //MD 01.12.2011 Beginn
                if (PSatz.UnterauftragWer = 70815 {Linden}) and
                   ((ValNr(LizPrgNummer) = 11001) or (ValNr(LizPrgNummer) = 9999))
                      then Stl.Add('(L) : Standort Linden.');
    //MD 01.12.2011 Ende

                // Verfahrenstexte aus Methoden hinzufügen als Unterpunkte mit Großbuchstaben
                for i:=0 to hStl.Count-1
                do Stl.Add(hStl[i]);

                if AnSatz.WerteDarstellung=5
                then Stl.Clear;  // Zusammenfassung

                if PSatz.PbKorrNr>0
                then begin
    //                  if Length(st)>0 then Stl.Add(st);
                  j:=PSatz.PbKorrNr-1;  // die Vorversion bezeichnen
                  case j of
                   0 : sh:='';
                   1..26 : sh:=Chr(64+j);
                   else sh:='';
                  end;
                  sh:=GetPiKey(PSatz.PbDat,PSatz.PbLfd)+sh;

                  if PSatz.PbKorrNr=1
                  then sh:=sh+gx('673: vom ')+DatumStri(PSatz.PbDat);

                  Stl.Add(gx('674:<@Dieser Prüfbericht ersetzt Prüfbericht Nr. ')+sh+'.@>');
                end;//if
              end;


          st:='';

          for i:=0 to Stl.Count-1 do
            begin

              if (GetArialTextLen(34,0,0,0,st+' '+Stl[i])> cMaxLengthLegendRow) or
                 (Pos('<@',Stl[i])>0) or (Pos('@>',st)>0)  // neu ab 17.04.2008
                then
                  begin
                    while GetArialTextLen(34,0,0,0,st)< cMaxLengthLegendRow
                    do st:=' '+st+' ';
                    LegendeStl.Add(st);
                    st:=Stl[i];
                  end
                else st:=st+' '+Stl[i];
            end;
          if Length(st)>0
            then
              begin
                while GetArialTextLen(34,0,0,0,st) < cMaxLengthLegendRow
                do st:=' '+st+' ';
                LegendeStl.Add(st);
              end;
          Stl.Clear;
    //MD 25.10.2012 Für den Kunden ecocert (Frankreich) soll nachfolgender Text auf der Prüfberichtslegende stehen
          if (Data.KundenNummer0=20876) or (Data.KundenNummer1=20876) or (Data.KundenNummer2=20876) or
             (Data.KundenNummer0=21174) or (Data.KundenNummer1=21174) or (Data.KundenNummer2=21174) or
             (Data.KundenNummer0=22383) or (Data.KundenNummer1=22383) or (Data.KundenNummer2=22383)
            then
               begin
                 st:= 'habilité par INAO.';
                 while GetArialTextLen(34,0,0,0,st) < cMaxLengthLegendRow
                 do st:=' '+st+' ';
                 LegendeStl.Add(st);
               end;
    //MD 25.10.2012 Ende
          if Sprache=1
            then
              begin
                Stl.Add(gx('669:This document may only be reproduced in full. The results given herein apply to the submitted sample only.'));
              end
            else
              begin
                Stl.Add(gx('675:Der Prüfbericht darf nur vollständig vervielfältigt werden.'));
                Stl.Add(gx('676:Das Prüfergebnis bezieht sich ausschließlich auf die dieser Untersuchung zugrundeliegende Probe.'));
              end;
          for i:=0 to Stl.Count-1 do
            begin
              st:=Stl[i];
              while GetArialTextLen(34,0,0,0,st) < cMaxLengthLegendRow
              do st:=' '+st+' ';
              LegendeStl.Add(st);
            end;
        Stl.Free;
        hStl.Free;

        if Length(ErgebnisSt)>0   // 1.Teil Ergebnis aus grün/gelb/rot-Ergebniszeile
          then
            begin
              lsh:=ErgebnisSt;
              while Length(lsh)>0 do
                begin
                  i:=Pos('|',lsh);
                  if i=0 then i:=Length(lsh)+1;
                  ZeileAufbereiten(Copy(lsh,1,i-1));
                  Delete(lsh,1,i);
                end;
            end;

        Stl:=TStringlist.Create;
        StlTemp:=TStringlist.Create;
  {      if PSatz.ErgebnisTextNr>0
          then
            begin
              LoadErgText(PSatz.ErgebnisTextNr,ErgText);
              GetStlFromBuffer(ErgText.Textblock,Sizeof(ErgText.Textblock),Stl);
              if Sprache=1
                then  // vorne alles wegnehmen
                  begin
                    while (Stl.Count>0) and (Length(Stl[0])>0) do Stl.Delete(0);
                    if (Stl.Count>0) and (Length(Stl[0])=0) then Stl.Delete(0);
                  end
                else
                  begin
                    i:=0;
                    while (i<Stl.Count) and (Length(Stl[i])>0) do i:=i+1;  // bis max. zur Leerzeile
                    while Stl.Count>i do Stl.Delete(i);
                  end;
            end;
        if stl.Count > 0
          then for l := 0 to stl.Count-1 do StlTemp.Add(stl[l]);}
  //MD 08.12.2011 Beginn

        ErmittleAI(StlTemp);

//        for l := 1 to 5 do
//          begin
//            if (PSatz.ErgebnisTextNrArr[l] > 0)
//            and (mZusatzInfoC13.IndexOf(PSatz.ErgebnisTextNrArr[l]) < 0)then
//            begin
//              mErgebnisExt.Clear;
//              LoadErgText(PSatz.ErgebnisTextNrArr[l],ErgText);
//              GetStlFromBuffer(ErgText.Textblock,Sizeof(ErgText.Textblock),Stl);
//              if Sprache=1
//                then  // vorne alles wegnehmen
//                  begin
//                    while (Stl.Count>0) and (Length(Stl[0])>0) do Stl.Delete(0);
//                    if (Stl.Count>0) and (Length(Stl[0])=0) then Stl.Delete(0);
//                  end
//                else
//                  begin
//                    i:=0;
//                    while (i<Stl.Count) and (Length(Stl[i])>0) do i:=i+1;  // bis max. zur Leerzeile
//                    while Stl.Count>i do Stl.Delete(i);
//                  end;
//              if stl.Count > 0
//                then for l1 := 0 to stl.Count-1 do StlTemp.Add(stl[l1]);
//            end;
//          end;//for

  //MD 08.12.2011 Ende
        if StlTemp.Count>0
          then Verarbeiten(StlTemp);   // 2.Teil Beurteilung aus ZusatzErgebnistext

        GetStlFromBuffer(PSatz.Beurteilung,Sizeof(PSatz.Beurteilung),Stl); // manuelle Beurteilung
        if Stl.Count>0
          then Verarbeiten(Stl);   // 3.Teil manuelle Beurteilung
        Stl.Free;

        UnterschriftStl.Clear;
        if UnterschriftY>=0
          then
            begin
//              if PSatz.UnterschriftNr > 0
//              then GetZugriff(PSatz.UnterschriftNr,hZugriff)
//              else LoadZugriff(0,hZugriff);

              i:=PSatz.UnterschriftNr;
              if i>0 then i:=ZugriffNrVz.ReadInt(i) else i:=0;
              LoadZugriff(i,hZugriff);
              UnterschriftStl.Add(Strip(hZugriff.Vorname)+' '+Strip(hZugriff.Nachname));
              if Sprache = 1  then
                                lsh:=Strip(hZugriff.FunktionE)
                              else
                                lsh:=Strip(hZugriff.Funktion);
              if Length(lsh)>0
                then
                    while Length(lsh)>0 do
                      begin
                        i:=Pos('|',lsh);
                        if i=0 then i:=Length(lsh)+1;
                        UnterschriftStl.Add(Copy(lsh,1,i-1));
                        Delete(lsh,1,i);
                      end;
              if true // UnterschriftBildFlag  Variable ist noch nicht gesetzt
                then
                  begin
                    st:=Strip(hZugriff.UnterschriftDatei);
                    if Length(st)>0 then st:=NormDirVz+'PERSON\SIGN\'+st;  //##
                    UnterschriftBilddatei:=st;
                  end;
            end;
      finally
//        mMethodenManager.Free;
        mErgebnisExt.Free;
      end;
    end;

    procedure SetIdentData(aFormularTyp : TFormularTyp);
    var
      mSprache : TSprache;
      mPB_KundeNr : Integer;
    begin
      if (Sprache=1)
      then mSprache := TSprache.Englisch
      else mSprache := TSprache.Deutsch;

      Drucker.SetSchrift(2,255,0,'Arial');
//          SetSchrift(2,0,0,'Arial');
      if(Drucker.KundeNr > 0)
      // MS 21.07.2021
      // Wenn der Anwender „Druck auf anderen Kunden“ ausgelöst hat, ist in „Drucker.KundenNr“ die
      // Kundennummer des zahlenden Kunden und in „KuSatz.Nummer“ die Kundennummer des Kunden,
      // der auf den Prüfbericht erscheint.
      then begin
        Drucker.PrintXYreal(0,1,cKundeNrStart+IntToStr(Drucker.KundeNr)+cKundeNrEnde);
        mPB_KundeNr := Drucker.KundeNr;
      end
      else begin
        Drucker.PrintXYreal(0,1,cKundeNrStart+IntToStr(Kusatz.Nummer)+cKundeNrEnde);
        mPB_KundeNr := Kusatz.Nummer;
      end;


      Drucker.PrintXYreal(0,1.2,
                          TPDFdm.StaticMakeIdentString(IntToStr(mPB_KundeNr),
                                                       GetPiKey(Data.PIDat,Data.PiLfd),
                                                       GetPiKey(PSatz.PbDat,PSatz.PbLfd),
                                                       IntToStr(PSatz.Analyseart),
                                                       IntToStr(PSatz.ULfd),
                                                       aFormularTyp,
                                                       mSprache));
      Drucker.SetSchrift(30,0,0,'Arial');
    end;

    procedure Drucke_AI(aPageY : Real; aNummernListe : array of TNummernListe);
    var
      mAI_Text : TStringlist;
      i, j, mZeile : integer;
      mArbeitsListe : TNummernListe;
      mAktuelleListe : TNummernListe;
    begin
      mArbeitsListe := TNummernListe.Create;
      mAI_Text := TStringlist.Create;
      try
        // MS 20.07.2020
        // Momentan nur bei C13
        // MS 05.01.2021
        // Wird ab jetzt auch für alle anderen Analysen berücksichtigt.
        // --------------
        // In PSatz.ErgebnisTextNrArr werden die AI gesetzt.
        // Falls in PSatz.ErgebnisTextNrArr Werte aus Ladis vorhanden sind, werden sie eventuell mit den DB-Werten ueberschrieben.
        // Ob die AI gedruckt wird oder nicht, wird in der Routine ErmittleAI entschieden. (siehe unten)
        // Der bisherige Code prueft die Werte in PSatz.ErgebnisTextNrArr.
        // Da hier aber nur die AI in Frage kommen, die aus der DB kommen,
        // werden die PSatz.ErgebnisTextNrArr-Werte auf 0 gesetzt.
        FillChar(PSatz.ErgebnisTextNrArr, SizeOf(PSatz.ErgebnisTextNrArr), 0);
        // Alle Text-Nummern in mArbeitsListe kopieren.
        // Keine Mehrfach-Eintraege zulassen!
        for i := 0 to Length(aNummernListe)-1
        do begin
          mAktuelleListe := aNummernListe[i];
          for j := 0 to mAktuelleListe.Count-1
          do begin
            if(mArbeitsListe.IndexOf(mAktuelleListe.Items[j]) = -1)
            then mArbeitsListe.Add(mAktuelleListe.Items[j]);
          end; //for
        end; //for

        KopiereDB_AI_In_ErgebnisTextNrArr(mArbeitsListe);
        ErmittleAI(mAI_Text);
        mZeile := 1;
        for I := 0 to mAI_Text.Count-1
        do begin
          if(Trim(mAI_Text[i]) <> '')
          then begin
            Drucker.PrintXYreal(2, aPageY + mZeile * 0.8, mAI_Text[i]);
            Inc(mZeile);
          end;
        end;//for
      finally
        FillChar(PSatz.ErgebnisTextNrArr, SizeOf(PSatz.ErgebnisTextNrArr), 0);
        mAi_Text.Free;
        mArbeitsListe.Free;
      end;
    end;

    procedure PrintAIKopf();
    var st,sh : string;
        d : TTag;
        mVersion: TVersion;

    begin
      Unterseite:=Unterseite+1;
      with Drucker do
        begin
          SetSchrift(40,0,0,'Arial');
          if Sprache=1
            then st:=gx('5426:Additional Informations for ')
            else st:=gx('5427:Zusätzliche Informationen zum ');
          st := st + ' ';
          sh:='';
          case PSatz.PbKorrNr of
           0 : ;
           1..26 : sh:=Chr(64+PSatz.PbKorrNr);
          end;
          st:='AI'+GetPiKey(PSatz.PbDat,PSatz.PbLfd)+sh+' '+st;
          PrintXYreal(2,PageY+0.5,st+cxPB+GetPiKey(PSatz.PbDat,PSatz.PbLfd)+sh);

          SetSchrift(40,0,0,'Arial');
          if Sprache=1
            then st:=gx('679:DATE: ')
            else st:=gx('680:DATUM: ');
          d:=PSatz.PbDat;
          if PSatz.PbKorrNr<>0 then d:=PSatz.AbschlussDat;
          if d=0 then d:=DatumVali(Datum);
          PrintXYreal(80,PageY+0.5,'');
          PrintXYR(80,-2,st+Datumstri(d));
          PageY:=PageY+1;
          SetSchrift(38,0,0,'Arial');
          if Sprache=1
          then st:= '(Values below and above Limit of Quantification)'
          else st:=gx('5465:(Werte unterhalb und oberhalb der Bestimmungsgrenze)');
          PrintXYreal(2,PageY+0.5,st);
          RahmenXY(1,Trunc(PageY)-1,81,Trunc(PageY+0.9)+1,2,0,0);
          SetSchrift(34,0,0,'');   // statt 36
          SetIdentData(TFormularTyp.ftZusatzInfo);
          TPbVersandManager.StaticCheckAI(DataDB.MainCon,
                                          PSatz,
                                          KuSatz.Nummer,
                                          Zugriff.Nummer)
        end;
    end;
    procedure PrintKopf;
    var st,sh : string;
        d : TTag;
        bm : TBitmapw;
        mDocuwarePara : TDocuwarePara;
    begin
      if FormularArt in [3,4] then begin PrintAiKopf; exit; end;

      mDocuwarePara := TDocuwarePara.Create;
      try
        mDocuwarePara.DocuwareTyp := TDocuwareTyp.dwtPruefbericht;
        mDocuwarePara.Drucker := Drucker;
        mDocuwarePara.LadisProbe := Data;
        TDocuware.StaticPrepForDocuware(mDocuwarePara);
      finally
        mDocuwarePara.Free;
      end;

      Unterseite:=Unterseite+1;
      with Drucker do
        begin
          SetSchrift(50,0,0,'Arial');
          SetStyle(1,0,0);
          if Sprache=1
            then st:=gx('677:ANALYSIS REPORT No. ')
            else st:=gx('678:PRÜFBERICHT Nr. ');    // kürzer, für Archivierungssystem 24.01.07
          sh:='';
          case PSatz.PbKorrNr of
           0 : ;
           1..26 : sh:=Chr(64+PSatz.PbKorrNr);
          end;

          PruefPB(PSatz,Ansatz);

          PrintXYreal(2,PageY,st+GetPiKey(PSatz.PbDat,PSatz.PbLfd)+sh);
          xmlPbId:=GetPiKey(PSatz.PbDat,PSatz.PbLfd);

          SetSchrift(48,0,0,'Arial');
          if Sprache=1
            then st:=gx('679:DATE: ')
            else st:=gx('680:DATUM: ');
          d:=PSatz.PbDat;
          if PSatz.PbKorrNr<>0 then d:=PSatz.AbschlussDat;
          if d=0 then d:=DatumVali(Datum);
          PrintXYreal(48,PageY,st+Datumstri(d));
          xmlDate:=Datumstri(d);
          SetStyle(-1,0,0);
          if Sprache=1
            then st:=gx('681:PAGE ')
            else st:=gx('682:Seite ');
          PrintXYreal(80,PageY,'');
          PrintXYR(80,-2,st+Stri(Unterseite)+'/'+Stri(MaxSeitenzahl));

          SetSchrift(34,0,0,'');   // statt 36

          if Fix.FixData.BarcodePb=1
            then
              begin
                st:=GetPiKey(PSatz.PbDat,PSatz.PbLfd);
                //st:=Rights('0000'+Stri(sonstig.DatumToScanDatum(PSatz.PbDat)),4)+Copy(st,7,4); nicht umsetzen
                bm:=MakeBarcode('PB',st);
                SetSchrift(30,0,0,'');
                if GrafikArt in [0,2]
                  then BildXYalternativ(71,PageY+2.5,bm,1.8);
                if GrafikArt in [0,1]
                  then BildXY(71,PageY+2.5,bm,1.8);  //ist nicht besser, 7.1.2009 Willers (Blankenship)
                PrintXYreal(72,PageY+4.2,'');
                PrintXYR(80,-2,'2'+st);  // 2=Prüfbericht über PB hier oder unten über 8 drucken

                if PSatz.PaNr>0
                  then
                    begin
                      PrintXYreal(72,PageY+4.9,'');
                      PrintXYR(80,-2,cxPA+Stri(PSatz.PaNr));
                      xmlPaNumber:=Stri(PSatz.PaNr);
                    end;
                bm.Free;
              end
            else trace(gx('683:PB ohne Barcode erstellt'));
        end;
    end;

   procedure SetzeChargenZeilen( aTexte : array of string; aChargenZeilen : TStringlist; aX4 : integer);
   var
     i : integer;
     mZeileText, mRestVorzeile : string;
   begin
     aChargenZeilen.Clear;
     mRestVorzeile := '';
     for i:= 0 to Length(aTexte)-1 do
     begin
       mZeileText := Trim(aTexte[i]);
       if(mZeileText <> '')then
       begin
         if(mRestVorzeile <> '')then
           mZeileText := mRestVorzeile + ' ' + mZeileText;
         mRestVorzeile := '';
         CheckTextFit(mZeileText,mRestVorzeile,aX4);
         aChargenZeilen.Add(mZeileText);
       end;
     end;

     if(Trim(mRestVorzeile) <> '')then
       aChargenZeilen.Add(mRestVorzeile);
   end;

  // MS 08.01.2018
  // Die DAkkS möchte, dass ihr Logo nur dannn verwendet wird,
  // wenn mind. ein Ergebnis akkredidiert ist.
  procedure PruefeDAkksDaten(aDokuFussPara : TStrings; aDakksAbZeile : integer);
  var
    mMitAkk : Boolean;
    s : string;
    i : integer;
  begin
    // MS 08.01.2018
    // Die DAkkS möchte, dass ihr Logo nur dannn verwendet wird, wenn mind.
    // ein Ergebnis akkredidiert ist.
    // Zunächst davon ausgehen, dass alle Ergebnisse nicht akkredidiert sind.
    mMitAkk := false;
    // Alle Ergebnisse prüfen.
    for i := Low(Warr) to Length(Warr) do
    begin
      s := UpperCase(Warr[i].Meth);
      // Wenn mindestens ein Ergebnis akkreditiert ist, soll das DAkkS-Logos gedruckt werden.
      // Das Ergebnis ist akkreditiert, wenn in der Methode die Zeichenfolge (A)
      // ohne eine der Zeichenfolgen (U), (S) oder (NA) steht.
      // Ist das aktuelle Ergebnis akkredidiert?
      if (TAkkreditierStatus(PSatz.Akkreditiert) <> TAkkreditierStatus.akkNichtAkkreditiert)
      and ((Pos('(A)',s) > 0)
      and ((Pos('(U)',s) <= 0)) and (Pos('(S)',s) <= 0) and (Pos('(NA)',s) <= 0)) then
      begin
        // Das aktuelle Ergebnis ist akkredidiert.
        // Flag zum Abschalten des DAkkS-Logos setzen.
        mMitAkk := true;
        // Die Bedingung für das Drucken des Dakks-Logos ist erfüllt.
        // Schleife verlassen.
        break;
      end;
    end;

    if not mMitAkk then
    begin
      // DAkkS-Logo abschalten.
      // Lösche alle Einträge, die das DAkkS-Logo betreffen.
      while(aDokuFussPara.Count > aDakksAbZeile)do
        aDokuFussPara.Delete(aDokuFussPara.Count-1);
    end;
  end;

   procedure Anfangsteil(Folgeseite:boolean);
   var i, mCmpKopfNr, mDakkAbZeile, my,x1,x2,x3,x4, mDritteChargenzeileY : integer;
       mChargenZeilen : TStringlist;
       s,s1,s2,s3,st : string;
     //  psa,psb, psc : string;
       r : real;
       Stl : TStringlist;
       ZuSatz : ZusatzTextType;
       LSatz : Kundentype;                                                      //MD 01.11.2011
       mPB_KundeNr : integer;
       mSprache : TSprache;
   begin
    if (Sprache=1)
    then mSprache := TSprache.Englisch
    else mSprache := TSprache.Deutsch;

    Stl:=TStringlist.Create;
    mChargenZeilen := TStringlist.Create;
    try
      mDritteChargenzeileY := 0;
      with Drucker do
      begin
        StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
        if Folgeseite=false then
          i:=Formular1
        else
          i:=Formular2;

        LoadKopfText(Stl,i);
        // MS: 27.01.2019
        // Das Briefpapier hat keinen Fuss mehr.
        // Dieser wird jetzt vom Programm erzeugt.
        // Hintergrund ist, dass die Dakks ihr Logo nur bei bestimmten Umständen
        // auf den PB erlaubt.
        mDakkAbZeile := Stl.IndexOf('Durch die DAkkS nach DIN EN ISO/IEC');
        // Gibt es etwas über DAkks zu drucken?
        if(mDakkAbZeile > -1)then
          // Es gibt etwas über DAkks zu drucken.
          PruefeDAkksDaten(Stl,mDakkAbZeile-1);
        // MS 08.01.2018 Ende

        BriefkopfInterpreter(Stl,Drucker);   // setzt auch die Zeilenvariablen als Definition neu
        Stl.Clear;
        //PB_BriefkopfInterpreter(Stl,Drucker,AddrY,AnalyseY,AnalyseEndY,PageY,
        //                        UnterschriftY,UnterschriftDY,UnterschriftBildFlag,
        //                        GrafikArt);
        PrintKopf;
        if Folgeseite
        then begin
          PrintNr:=15;
          y:=15;  // wird für Rahmen als obere Zeile verwendet
          ry:=y;
          exit;
        end;

        if not(FormularArt in [3,4])  // nicht bei AI
        then begin
          mFirma :=Strip(KuSatz.Firma);
          mKundeZusatz :=Strip(KuSatz.Zusatz1);
          ps1:='';

          if Length(Strip(KuSatz.Zusatz2))>0
          then begin
            ps1 := mFirma;
            mFirma := mKundeZusatz;
            mKundeZusatz := Strip(KuSatz.Zusatz2);
          end; // neu ab 7.7.05

          pss:=Strip(KuSatz.Postfach);
          if Sprache=1
          then psl:=Strip(LandausLandKz(KuSatz.LandKz, false))         //MD 03.12.2013
          else psl:=Strip(LandausLandKz(KuSatz.LandKz, true));         //MD 03.12.2013

          pso:=Strip(Strip(KuSatz.PostfachPlz)+' '+Strip(KuSatz.Ort));
          if Length(pss)=0
          then begin
            pss:=Strip(KuSatz.KStrasse);
            pso:=Strip(Strip(KuSatz.Plz)+' '+Strip(KuSatz.Ort));
          end
          else pss:=gx('684:Postfach ')+pss;

          if Length(Strip(KuSatz.Berichtadresse.Firma))>0
          then begin
            ps1:='';
            mFirma:=Strip(KuSatz.Berichtadresse.Firma);
            mKundeZusatz:=Strip(KuSatz.Berichtadresse.Zusatz);
            pss:=Strip(KuSatz.Berichtadresse.Strasse);
            psl:=Strip(KuSatz.BeLand);
            pso:=Strip(Strip(KuSatz.Berichtadresse.Plz)+' '+Strip(KuSatz.Berichtadresse.Ort));
          end;

          if Length(mKundeZusatz)=0
          then begin
            mKundeZusatz:=mFirma;
            mFirma:=ps1;
            ps1:='';
          end; // erw.s.o. 7.7.05

          if Sprache=1
          then st:=gx('685:Client:')
          else st:=gx('686:Auftraggeber:');

          if Length(ps1)>0
          then ry:=AddrY
          else ry:=AddrY+1;

          SetIdentData(TFormularTyp.ftPruefberichtPDF);

          PrintXYreal(2,ry,st);

          SetSchrift(42,0,0,'Arial');
          SetStyle(1,0,0);
          r:=0;
          if Length(ps1)>0
          then PrintXYreal(2,ry+0.9,ps1);

          if Length(mFirma)=0
          then r:=0.5
          else PrintXYreal(2,ry+2,mFirma);

          PrintXYreal(2,ry+3.1-r,mKundeZusatz);
          PrintXYreal(2,ry+4.2-r,pss);
          if Length(psl)>0
          then begin
            PrintXYreal(2,ry+5.3-r,pso);
            PrintXYreal(2,ry+6.4-r,psl);
          end
          else begin
            PrintXYreal(2,ry+5.3,pso);
          end;

          SetStyle(-1,0,0);
          SetSchrift(36,0,0,'');
          if Length(Strip(KuSatz.Telefax))>0
          then PrintXYR(80,15,gx('687:FAX: ')+Strip(KuSatz.Telefax));

          if Length(Strip(KuSatz.eMail))>0
          then PrintXYR(80,16,gx('688:E-Mail: ')+Strip(KuSatz.eMail));

          if Length(Strip(PSatz.KundenAuftrag))>0
          then begin
            if Sprache=1
            then st:=gx('689:Your order no. ')
            else st:=gx('690:Ihre Bestell-Nr. ');

            SetStyle(1,0,0);
            PrintXYR(80,17,st+Strip(PSatz.KundenAuftrag));
            SetStyle(-1,0,0);
            xmlClientOrder:=Strip(PSatz.KundenAuftrag);
          end;

          if (PSatz.POA > 0)
          then begin
            if Sprache=1
            then st:= 'Attachment pollen analysis: '
            else st:= 'Anlage Pollenanalyse: ';

            SetStyle(1,0,0);
            PrintXYR(80,18,st+ StrI(PSatz.POA));
            SetStyle(-1,0,0);
          end;

          xmlClientId:=IntToStr(KuSatz.Nummer);
          xmlClientName:=mFirma;
          xmlClientAddress1:=mKundeZusatz;
          xmlClientAddress2:=pss;
          xmlClientStreet:=pss;
          position:=AnsiPos(' ', pso);
          xmlClientPostalCode:=Copy(pso,1,position-1);
          xmlClientCity:=Copy(pso,position+1,length(pso)-position);
          xmlClientEmail:=Strip(KuSatz.eMail);
          xmlClientFax:=Strip(KuSatz.Telefax);
        end;  //if -> nicht bei AI

          y:=20; my:=y;
          RahmenXY(1,y,81,y-1,2,0,0);
          SetSchrift(36,0,0,'');
          if Sprache=1 then
            x4 := cVerfuegbareChargenPlatzEn
          else
            x4 := cVerfuegbareChargenPlatzDE;

          SetzeChargenZeilen([Data.Charge1,Data.Charge2,Data.Charge3], mChargenZeilen,x4);
  //        psa:=Strip(Data.Charge1);
  //        psb:=Strip(Data.Charge2);
  //        psc:=Trim(Strip(Data.Charge3));

  //        if Length(psa)=0 then
  //        begin
  //          psa:=psb;
  //          psb:='';
  //        end;

          yy:=0;  // Erste ChargenZeile muss immer belegt sein.
          if(mChargenZeilen.Count > 2)then
            yy := yy + mChargenZeilen.Count-2;
          //if Length(psb)>0 then yy:=yy+1;
    //      while GetArialTextLen(36,1,0,0,psa)>x4/10 do Delete(psa,Length(psa),1);
  //        s1 := trim(psa);
  //        CheckTextFit(s1,s2,x4);
  //        mChargenZeilen.Add(s1);
  //
  //        s1 := trim(s2 + ' ' + trim(psb));
  //        CheckTextFit(s1,s2,x4);
  //        mChargenZeilen.Add(s1);
  //        if(trim(s2) <> '')then
  //          mChargenZeilen.Add(s2);
    //      while GetArialTextLen(36,1,0,0,psb)>x4/10 do Delete(psb,Length(psb),1);  // length(psb) statt (psa) ES 11.07.2011

          if Sprache=1
            then
               begin             // englisch
                  SetStyle(1,0,0);
                  PrintXY(2,y,gx('691:Our reference no.'));
                  SetStyle(-1,0,0);
                  PrintXY(2,y+1 ,gx('692:Product'));
                  PrintXY(2,y+2 ,gx('693:Sample description / Batch'));
                  x2:=25;
               end
            else
                begin
                  SetStyle(1,0,0);
                  PrintXY(2,y,gx('694:Unsere Proben-Nr. '));
                  SetStyle(-1,0,0);
                  PrintXY(2,y+1 ,gx('695:Produkt'));
                  PrintXY(2,y+2 ,gx('696:Kennung / Charge'));
                  x2:=19;
                end;

          SetStyle(1,0,0);
          PrintXY(x2,y ,cxPI+GetPiKey(Data.PIDat,Data.PiLfd));
          SetStyle(-1,0,0);
          PrintXY(x2,y+1 ,Strip(Data.Produkt));
          SetStyle(1,0,0);
  //        PrintXY(x2,y+2,psa);

          for i := 0 to mChargenZeilen.Count-1 do
          begin
            PrintXY(x2,y + 2 + i,mChargenZeilen[i]);
  //          case i of
  //            0: xmlPiNumberDescription1:= mChargenZeilen[i];
  //            1: xmlPiNumberDescription2:= mChargenZeilen[i];
  //            2: xmlPiNumberDescription3:= mChargenZeilen[i];
  //            else
  //              xmlPiNumberDescription4:= mChargenZeilen[i];
  //          end;//case

          end;
          xmlPiNumberDescription1 :=  mChargenZeilen.Text;

    //      if yy>=1 then
  //          PrintXY(x2,y+3,psb);

          xmlPiNumber:=GetPiKey(Data.PIDat,Data.PiLfd);
          xmlPiNumberProduct:=Strip(Data.Produkt);


  //        // Zweite ZweiteChargenZeile nur einfügen, wenn cZweiteChargenZeile > 0 ist;
  //        if(cDritteChargenZeile > 0)then
  //        begin
  //          PrintXY(x2,y+3 + cDritteChargenZeile,'Test dritte Chargenzeile');
  //          mDritteChargenzeileY := y + 3 + cDritteChargenZeile;
  //        end;

          SetStyle(-1,0,0);
          y:=y+yy+3;
          if mChargenZeilen.Count > 1 then
            Inc(y);
          for i:=my to y-1 do
          begin
            PrintXY(x2-1,i,':');
          end;

          if FormularArt in [3,4]
          then    // nur bei AI
            begin
              RahmenXY(1,y+1,81,y,2,0,0);
              y:=y+1;
            end
          else    // nicht bei AI
          begin
          Stl:=TStringlist.Create;
          for i:=0 to 12 do Stl.Add('');  // alle Felder als Leerfelder anlegen
          SetSchrift(30,0,0,'');
          if Sprache=1
            then
              begin             // englisch
                x1:=2; x2:=25; x3:=49; x4:=64;
                Stl[0]:=gx('697:Sample received on / transported by');
                Stl[1]:=gx('698:Sample temp. when received / stored');
                Stl[2]:=gx('699:Packaging / Quantity');
                Stl[3]:=gx('700:Seal');
                Stl[4]:=gx('701:Sampling');
                {--07.07.2017 XF - MK & YG möchten das nicht mehr....
                if Length(strip(Data.IntFirma)) > 0                                 //MD 07.02.2012
                  then Stl[4]:= Stl[4] + ' / ' + gx('5550:Shipment');               //MD 07.02.2012
                }
                Stl[5]:=gx('702:Start / End of analysis');
                calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
                sh:=Strip(ZuSatz.TextE);
                xmlPiNumberReceivedVia:=sh;
                if Length(sh)>0 then sh:=gx('703: via ')+sh;
                Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
                xmlPiNumberReceivedData:=DatumStri(Data.ProbenEingang);
                Stl[7]:=Strip(Data.Temperatur);
                xmlPiNumberReceivedTemperature:=Strip(Data.Temperatur);
                st:=Strip(Data.Anzahl);
                xmlPiNumberReceivedQuantity:=st;
                if Length(st)>0 then st:=' / '+st;
                calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
                Stl[8]:=Strip(ZuSatz.TextE)+st;
                xmlPiNumberReceivedPackaging:=Strip(ZuSatz.TextE);
                calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
                Stl[9]:=Strip(ZuSatz.TextE)+' '+Strip(Data.Siegelnummer);
                xmlPiNumberReceivedSeal:=Stl[9];
                sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('704:Client');
                {--07.07.2017 XF - MK & YG möchten das nicht mehr....
                if Length(strip(Data.IntFirma))>0                                   //MD 07.02.2012
                  then sh:=sh + ' / ' + copy(strip(Data.IntFirma),1,15);            //MD 07.02.2012
                }
                Stl[10]:=sh;
                if PSatz.Ende.Dat=0 then PSatz.Ende.Dat:=PSatz.Beginn.Dat;
                // MS: 03.11.2017 Beginn
    //            if PSatz.Ende.Dat>0
    //              then Stl[11]:=DatumStri(PSatz.Beginn.Dat)+' / '+DatumStri(PSatz.Ende.Dat);
                if PSatz.Ende.Dat>0
                  then
                  begin
                    Stl[11]:=DatumStri(PSatz.Beginn.Dat)+' / '+DatumStri(PSatz.Ende.Dat);
                    if PSatz.Ende.Zeit > 0 then
                    begin
                      Stl[11]:= Stl[11] + ' ' + ZeitStri(PSatz.Ende.Zeit);
                    end;
                  end;
                // MS: 03.11.2017 Ende
              end
            else
              begin
                x1:=2; x2:=19; x3:=46; x4:=68;                                      //MD 16.12.2011
                Stl[0]:=gx('705:Probeneingang-/transport');
                Stl[1]:=gx('706:Probennahme durch');
                Stl[2]:=gx('707:Verpackung / Menge');
                Stl[3]:=gx('708:Verschlusssicherung');
                Stl[4]:=gx('709:Eingangs-/Lagertemperatur');
                {--07.07.2017 XF - MK & YG möchten das nicht mehr....
                if Length(strip(Data.IntFirma)) > 0                                 //MD 07.02.2012
                  then Stl[4]:= Stl[4] + ' / ' + gx('5551:Versand');                //MD 07.02.2012
                }
                Stl[5]:=gx('710:Beginn / Ende der Untersuchungen');
                calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
                sh:=Strip(ZuSatz.TextD);
                if Length(sh)>0 then sh:=gx('711: per ')+sh;
                Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
                sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('712:Auftraggeber');
                {--07.07.2017 XF - MK & YG möchten das nicht mehr....
                if Length(Data.IntFirma)=0                                          //MD 07.02.2012
                  then sh:=sh + ' / ' + copy(strip(Data.IntFirma),1,15);            //MD 07.02.2012
                }
                Stl[7]:=sh;
                st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
                calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
                Stl[8]:=Strip(ZuSatz.TextD)+st;
                calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
                Stl[9]:=Strip(ZuSatz.TextD)+' '+Strip(Data.Siegelnummer);
                Stl[10]:=Strip(Data.Temperatur);
                if PSatz.Ende.Dat=0 then PSatz.Ende.Dat:=PSatz.Beginn.Dat;
                // MS: 03.11.2017 Beginn
    //            if PSatz.Ende.Dat>0
    //              then Stl[11]:=DatumStri(PSatz.Beginn.Dat)+' / '+DatumStri(PSatz.Ende.Dat);
                if PSatz.Ende.Dat>0
                  then
                  begin
                    Stl[11]:=DatumStri(PSatz.Beginn.Dat)+' / '+DatumStri(PSatz.Ende.Dat);
                    if PSatz.Ende.Zeit > 0 then
                    begin
                      Stl[11]:= Stl[11] + ' ' + ZeitStri(PSatz.Ende.Zeit);
                    end;
                  end;
                end;
                // MS: 03.11.2017 Ende

              //KAF 18.09.2015
              if (Length(Stl[8]) > 37) then
              begin
                Stl[8]:=Copy(Stl[8], 0, 37);
              end;

          xmlAnalysisStart:=DatumStri(PSatz.Beginn.Dat);
          xmlAnalysisEnd:=DatumStri(PSatz.Ende.Dat);

          for i:=0 to 2 do
            begin
              PrintXY(x1,y+i,Stl[0+i]);
              PrintXY(x2-1,y+i,':');
              PrintXY(x2,y+i,Stl[6+i]);
              PrintXY(x3,y+i,Stl[3+i]);
              PrintXY(x4-1,y+i,':');
              PrintXY(x4,y+i,Stl[9+i]);
            end;
          y:=y+2;
          RahmenXY(1,y+1,81,y,2,0,0);
        end;  // nicht bei AI

        //my:=y+2;  // 12.03.08 Platz einsparen
        y:=y+2;

        //r:=my+LegendeYAnz+ErgebnisYAnz;
        //if UnterschriftY=0
        //  then r:=r+UnterschriftYAnz
        //  else r:=r;
        //r:=r+RumpfYAnz;
        //if UnterschriftY=0
        //  then rend:=AnalyseEndY
        //  else rend:=UnterschriftY-UnterschriftYAnz;

        //if r>AnalyseEndY
        //  then r:=r+1;  // eine Leerzeile einfügen
        //i:=Trunc(r);
        //if r>i then i:=i+1;

        ry:=AnalyseY + mChargenZeilen.Count-1;
        xmlAnalysisId:=stri(AnSatz.Nummer);
        xmlAnalysisDescription:=Strip(AnSatz.LangtextE);
        xmlAnalysisKurzText := Strip(AnSatz.Oberbegriff);
        if y>ry then ry:=y;
        if AnSatz.WerteDarstellung=5
          then
            begin
              ry:=ry+1; // lockert das Ganze etwas auf
              if Sprache=1
                then st:=Strip(AnSatz.LangtextE) + ' (' + stri(AnSatz.Nummer) + ')'  //MD 03.01.2012
                else st:=Strip(AnSatz.LangtextD) + ' (' + stri(AnSatz.Nummer) + ')'; //MD 03.01.2012
            end
          else
            if Sprache=1
              then
  //MD 01.12.2011 Beginn
                begin
                  //st:=gx('713:ANALYSIS REQUESTED: ')+Strip(AnSatz.LangtextE) + ' (' + stri(AnSatz.Nummer) + ')'; //MD 03.01.2012
                  st:=gx('713:ANALYSIS REQUESTED: ')+Strip(AnSatz.LangtextE) + ' (' + Copy(stri(AnSatz.Nummer), 2, length(stri(AnSatz.Nummer))-2) + ')'; //KAF 29.09.2015_

                  if (PSatz.UnterauftragWer = 70815 {Linden}) and
                     ((ValNr(LizPrgNummer) = 11001) or (ValNr(LizPrgNummer) = 9999))
                       then st:= st + ' (L)';
                end
  //MD 01.12.2011 Ende
              else
  //MD 01.12.2011 Beginn
                begin
                  //st:=gx('714:PRÜFAUFTRAG: ')+Strip(AnSatz.LangtextD) + ' (' + stri(AnSatz.Nummer) + ')'; //MD 03.01.2012
                  st:=gx('714:PRÜFAUFTRAG: ')+Strip(AnSatz.LangtextD) + ' (' + Copy(stri(AnSatz.Nummer), 2, length(stri(AnSatz.Nummer))-2) + ')'; //KAF 25.09.2015
                  if (PSatz.UnterauftragWer = 70815 {Linden}) and
                     ((ValNr(LizPrgNummer) = 11001) or (ValNr(LizPrgNummer) = 9999))
                       then st:= st + ' (L)';
                end;
  //MD 01.12.2011 Ende
        i:=45;
        repeat
          i:=i-1;
        until GetArialTextLen(i,1,1,0,st)<6.3;
        SetSchrift(i,0,0,'');
        SetStyle(1,1,0);
        PrintXYreal(2,ry-0.5,st);
        SetStyle(-1,-1,0);
        ry:=ry+1;  // y für oberen Rand der Tabelle merken
        SetSchrift(40,0,0,'');
        y:=Vali(Strr(ry));  // integer aus real machen ???
        if y<ry then y:=y+1;
      end;
    finally
      Stl.Free;
      mChargenZeilen.Free;
    end;
   end;

   function ErmittleMaxLevelTitel(aTitelSprache : TSprache; aAnalyseNr : integer):string;
   begin
     result := Trim(TAnalyseDB.StaticHoleMaxLevelTitel(aAnalyseNr, aTitelSprache));
     if result = ''
     then result := cTitelText[aTitelSprache,TTitelSpalten.tspMaxLevel];
   end;

   procedure Kopfzeile1;
   var
     x : integer;
     mTitelSprache : TSprache;
   begin
     with Drucker do
       begin
         RahmenXY(1,y,81,y,2,0,0);
         SetSchrift(36,0,0,'');

         if(mMaxwertExists)
         then x := 33
         else x := 39;

         if(Sprache = 1)
         then mTitelSprache := TSprache.Englisch
         else mTitelSprache := TSprache.Deutsch;

         PrintXYreal(2,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspParameter]);
         if(mMaxwertExists)
         then begin
           PrintXYreal(x ,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);
           PrintXYreal(x + 10, y+0.0, ErmittleMaxLevelTitel(mTitelSprache,AnSatz.Nummer));
           PrintXYreal(x + 20 ,y+0.0, cTitelText[mTitelSprache,TTitelSpalten.tspUnit]);
         end else
         begin
           PrintXYreal(x,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);
           PrintXYreal(x + 11,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspUnit]);
         end;
         PrintXYreal(62,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspMethod]);

         RahmenXY( 1,y,81,y,2,0,0);
         //y:=y+1;  // merken für Rahmenoberkante
         ry:=y+1;
       end;
   end;

   procedure Kopfzeile2;
   var
     mTitelSprache : TSprache;
   begin
     if(Sprache = 1)
     then mTitelSprache := TSprache.Englisch
     else mTitelSprache := TSprache.Deutsch;

     with Drucker do
       begin
         RahmenXY(1,y,81,y,2,0,0);
         SetSchrift(36,0,0,'');

         PrintXYreal(2 ,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspParameter]);
         if(mMaxwertExists)
         then begin
           PrintXYreal(26 ,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspDescription]);
           PrintXYreal(41 ,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);
           PrintXYreal(48 ,y+0.0, ErmittleMaxLevelTitel(mTitelSprache,AnSatz.Nummer));
           PrintXYreal(57 ,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspUnit]);
         end else
         begin
           PrintXYreal(28,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspDescription]);
           PrintXYreal(44 ,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);
           PrintXYreal(54 ,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspUnit]);
         end;
         PrintXYreal(65,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspMethod]);

         ry:=y+1;
       end;
   end;

   procedure Kopfzeile3;
   var
     mTitelSprache : TSprache;
   begin
     if(Sprache = 1)
     then mTitelSprache := TSprache.Englisch
     else mTitelSprache := TSprache.Deutsch;

     with Drucker do
       begin
         RahmenXY(1,y,81,y,2,0,0);
         SetSchrift(36,0,0,'');

         PrintXYreal(2, y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspParameter]);

         if(mMaxwertExists)
         then begin
           PrintXYreal(54,y+0.0,ErmittleMaxLevelTitel(mTitelSprache,AnSatz.Nummer));
           PrintXYreal(37,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);
         end
         else PrintXYreal(40,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);

         PrintXYreal(62,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspMethod]);

//         case Sprache of
//          1 : begin   // englisch
//                PrintXYreal(2,y+0.0,gx('733:Parameter'));
//                PrintXYreal(40,y+0.0,gx('734:Result'));
//                PrintXYreal(62,y+0.0,gx('735:Method'));
//              end;
//            else
//              begin
//                PrintXYreal(2,y+0.0,gx('736:Parameter'));
//                PrintXYreal(40,y+0.0,gx('737:Ergebnis'));
//                PrintXYreal(62,y+0.0,gx('738:Methode'));
//              end;
//         end;
         RahmenXY( 1,y,81,y,2,0,0);
         //y:=y+1;  // merken für Rahmenoberkante
         ry:=y+1;
       end;
   end;

   function MakeFloatStr(aSprache: byte; aMaxwert: double):string;
   var
     s : string;
     mGesamtLaenge,
     mNachkommaStellen : integer;
   begin
     s := FloatToStr(aMaxwert);
     mGesamtLaenge := Length(s);

     s := FloatToStr(Frac(aMaxwert));
     s := StrAfter(',',s);
     mNachkommaStellen := Length(s);

     if (aSprache = 1)
     then result := Rdmke(mGesamtLaenge,mNachkommaStellen,aMaxwert)
     else result := Rdmk(mGesamtLaenge,mNachkommaStellen,aMaxwert);
   end;

   procedure Kopfzeile4; // Pharma
   begin
     with Drucker do
       begin
         RahmenXY(1,y,81,y,2,0,0);
         SetSchrift(36,0,0,'');
         case Sprache of
          1 : begin   // englisch
                PrintXYreal(2,y+0.0,gx('739:Parameter'));
                SetStyle(1,0,0);
                PrintXYreal(31,y+0.0,gx('740:Result'));
                PrintXYreal(41,y+0.0,gx('741:Unit'));
                SetStyle(-1,0,0);
                PrintXYreal(52,y+0.0,gx('742:Specification'));
                PrintXYreal(64,y+0.0,gx('743:Method'));
              end;
            else
              begin
                PrintXYreal(2,y+0.0,gx('744:Parameter'));
                SetStyle(1,0,0);
                PrintXYreal(31,y+0.0,gx('745:Ergebnis'));
                PrintXYreal(41,y+0.0,gx('746:Einheit'));
                SetStyle(-1,0,0);
                PrintXYreal(52,y+0.0,gx('747:Spezifikation'));
                PrintXYreal(64,y+0.0,gx('748:Methode'));
              end;
         end;
         RahmenXY( 1,y,81,y,2,0,0);
         //y:=y+1;  // merken für Rahmenoberkante
         ry:=y+1;
       end;
   end;

   procedure Kopfzeile5; // Zusammenfassung
   var Stl : TStringlist;
       LegendeSt : string;
   begin
     with Drucker do
       begin
         Stl:=TStringlist.Create;
         GetStlFromBuffer(Ergebnis.TextDE,Sizeof(Ergebnis.TextDE),Stl);
         while Stl.Count<8 do Stl.Add('');
         if Sprache=1 then i:=4 else i:=0;
         LegendeSt:=Stl[i];   // Legende
         Stl.Free;
         PrintXY(2,y,LegendeSt);  // 1. Teil des Ergebnistextes =Legende
         y:=y+2;
         SetSchrift(36,0,0,'');
         case Sprache of
           1 : begin   // englisch
                 PrintXYreal(8,y+0.0,gx('677:Sample Report No.'));
                 PrintXYreal(26,y+0.0,gx('739:Parameter'));
                 PrintXYreal(76,y+0.0,gx('740:Result'));                            //MD 31.01.2012
               end;
           else
               begin
                 PrintXYreal(8,y+0.0,gx('678:Prüfbericht Nr.'));
                 PrintXYreal(26,y+0.0,gx('744:Parameter'));
                 PrintXYreal(75.5,y+0.0,gx('730:Ergebnis'));                          //MD 31.01.2012
               end;
         end;
         RahmenXY( 1,y,81,y,2,0,0);
         //y:=y+1;  // merken für Rahmenoberkante
         ry:=y+1;
       end;
   end;

   procedure Kopfzeile6;
   var
     mTitelSprache : TSprache;
   begin
     if(Sprache = 1)
     then mTitelSprache := TSprache.Englisch
     else mTitelSprache := TSprache.Deutsch;

     with Drucker do
       begin
         RahmenXY(1,y,81,y,2,0,0);
         SetSchrift(36,0,0,'');

         PrintXYreal(2,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspParameter]);

         if(mMaxwertExists)
         then begin
           PrintXYreal(23,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspDescription]);
           PrintXYreal(45,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);
           PrintXYreal(55,y+0.0,ErmittleMaxLevelTitel(mTitelSprache,AnSatz.Nummer));
           PrintXYreal(65,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspMethod]);
         end
         else begin
           //PrintXYreal(40,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);
           PrintXYreal(23,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspDescription]);
           PrintXYreal(54,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspResult]);
           PrintXYreal(65,y+0.0,cTitelText[mTitelSprache,TTitelSpalten.tspMethod]);
         end;//if

         RahmenXY( 1,y,81,y,2,0,0);
         //y:=y+1;  // merken für Rahmenoberkante
         ry:=y+1;
       end;
   end;

   function UnterAkkreditiert(Zeile:integer; var Hochzahl:string) : string;
   var i,k : integer;
       st : string;
       Lsatz : KundenType;                                                      //MD 01.11.2011
       ParaFix : ParaFixType;
   begin
     Result:=''; Hochzahl:='';
//MD 01.11.2011 Begin
     Getliefer(PSatz.UnterauftragWer,LSatz);
//MD 01.11.2011 Ende
//MD 06.11.2012 Beginn
     if PSatz.Messwert[zeile].FixListItem > 0
       then
         begin
           getParaFix(AnSatz.Teil[zeile].FixListeNr,PSatz.Messwert[zeile].FixListItem,ParaFix);
         end;

//MD 06.11.2012 Ende
     if (PSatz.Unterauftrag=1) and (LSatz.Partner = 0)and TAnalysenManager.StaticCheckUnterauftrag(Ansatz.Nummer) then begin
         if Sprache=1 then
           Result:=Result+gx('749: (S)')
         else
           Result:=Result+gx('750: (U)');
     end;

     if (AnSatz.Teil[Zeile].MethodeNr>0) or (AnSatz.Teil[Zeile].AltMethodeNr>0) //MD 06.11.2012
       then
         begin
           //
           //XF 25.06.2017 - Beginn
           // 3 Zeite ersetzt durch. nächte Zeile..
           {
           if MethodenAcc[Zeile]=1
             then Result:=Result+gx('751: (a)')
             else Result:=Result+gx('752: (na)');
             }
           if (AnSatz.Teil[Zeile].IsBerechnet = 1) then // Calculated Methode!!!
           begin
             Result:=Result+' ';
           end
           else
           begin
             if MethodenAcc[Zeile]=1 then
             begin
               Result:=Result+gx('751: (a)');
             end
             else
             begin
               Result:=Result+gx('752: (na)');
             end;
           end;
           //XF 25.06.2017 - Beginn Ende
           //
           for i:=0 to MethodenStl.Count-1 do
             if (ValNr(MethodenStl[i])=AnSatz.Teil[Zeile].MethodeNr) or
                (ValNr(MethodenStl[i])=AnSatz.Teil[Zeile].AltMethodeNr) or
                ((ValNr(MethodenStl[i])=Parafix.Methode) and (PSatz.Messwert[zeile].FixListItem > 0)) or
                ((ValNr(MethodenStl[i])=Parafix.AltMethodeNr) and (PSatz.Messwert[zeile].FixListItem > 0))    //MD 06.11.2012
               then
                 begin
                   st:=MethodenStl[i];
                   k:=Pos('A',st);
                   if k>0
                     then
                       begin
                         k:=ValNr(Copy(st,k+1,2));
                         if k>0
                           //then Result:=Result+' ('+Chr(64+k)+')';
                           then Hochzahl:=' '+Stri(k);
                         break; // fertig, gefunden, entschieden
                       end;
                 end;
         end;
   end;
   procedure DruckUnterschrift;
   var i : integer;
       procedure UnterschriftBild;
       var y : real;
           fn : string;
           fs : TFileStream;
           bm : TBitmap;
       begin
         fn:=UnterschriftBilddatei;
         if FileExists(fn)=false
           then exit;   // ex. nicht
         try
           if Ups(Rights(fn,4))=gx('753:.JPG')
             then bm:=sonstig.GetJpegBitmap(fn,0,0)
             else
               begin
                 fs:=TFileStream.Create(fn,fmOpenRead or fmShareDenyNone);
                 try
                   bm:=TBitmap.Create;
                   try
                     bm.LoadFromStream(fs);
                   except
                     FreeAndNil(bm);
                     ZurInfo(sx1(gx('754:Die Datei %1 ist keine passende Windows-Bitmap.'),fn));
                   end;
                 finally
                   fs.Free;
                 end;
               end;
           if bm=nil then exit;
           y:=bm.Height/100;
           if GrafikArt in [0,2]
             then Drucker.BildXYalternativ(1,UnterschriftY-y-1,bm,1.6);
           if GrafikArt in [0,1]
             then Drucker.BildXY(1,UnterschriftY-y-1,bm,1.6);
         finally
           if Assigned(bm) then
             bm.Free;
         end;
       end;
   begin
     if FormularArt in [3,4] then exit; // beim AI keine Unterschrift
     with Drucker do
       begin
         if (ry+UnterschriftYAnz>AnalyseEndY) or
            ((UnterschriftY>0) and (ry+UnterschriftDY>UnterschriftY))
          then       // Unterschrift passt nicht auf diese Seite
            begin
              PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                    //MD 22.03.2012
              PrintNewpage;
              Anfangsteil(true);
            end;
         if UnterschriftY=0
           then UnterschriftY:=ry+UnterschriftDY;   // Abstand programmierbar
         ry:=UnterschriftY;
         i:=Trunc(ry);

         // MS 21.01.2021
         // Im Kundenstamm gibt es das Flag "AutoUnterschriftPB", das bestimmt, ob
         // ein auf Papier gedruckter PB eine automatische Unterschrift bekommt.
         // Das wird hier jetzt geprueft, wenn die Variable "UnterschriftBildFlag" nicht sowieso schon "true" ist.
         if not UnterschriftBildFlag
         then UnterschriftBildFlag := mKundeEx.KundeAutoUnterschriftPB(KuSatz.Nummer);
         //

         if UnterschriftBildFlag=false  // ohne Unterschrift: Strich drucken 04.11.2005
           then RahmenXY(1,i,30,i-1,4,0,0);
         SetSchrift(40,0,0,'');
         //
         for i:=0 to UnterschriftStl.Count-1 do
         begin
           if i=0 then SetSchrift(40,0,0,'') else SetSchrift(36,0,0,'');
           if i=0 then SetStyle(0,0,0) else SetStyle(0,0,1);
           PrintXYreal(2,UnterschriftY+i*1,UnterschriftStl[i]);
         end;
         SetStyle(0,0,-1);
         if UnterschriftBildFlag then
           UnterschriftBild();

         // MS 29.11.2017 Beginn
         // Zusätzlichen Text einbauen
//         if Sprache=1 then
//         begin
//           PrintXYreal(2,UnterschriftY + UnterschriftStl.Count + 1,'This certificate and its signature were created electronically and are therefore valid.');
//           PrintXYreal(2,UnterschriftY + UnterschriftStl.Count + 2,'The original will be sent upon request.');
//         end
//         else
//         begin
//           PrintXYreal(2,UnterschriftY + UnterschriftStl.Count + 1,'Dieser Prüfbericht mit der Unterschrift wurde elektronisch erstellt und ist somit gültig.');
//           PrintXYreal(2,UnterschriftY + UnterschriftStl.Count + 2,'Das Original wird auf Anfrage versandt.');
//         end;
         // MS 29.11.2017 Ende

         //
         {
         // XF 17.10.2017 ==> Dieses Teil ist nicht mehr nötig.
         //
         //XF 16.06.2014 Beginn
         if PSatz.PBGenehmigung.Genehmigt=1 then //Gültig ohne Unterschrift
         begin
            //SetSchrift(40,0,0,'');
            SetStyle(1,0,0);
            if Sprache=1 then
              PrintXYreal(2,(UnterschriftY + (UnterschriftStl.Count))
                        ,gx('5777:This document is valid without signature'))
            else
              PrintXYreal(2,(UnterschriftY + (UnterschriftStl.Count))
                        ,gx('5776:Bericht gültig ohne Unterschrift'));
            SetStyle(-1,0,0);
         end; //XF 16.06.2014 Ende
         //
         }
         //
       end;
   end;
   procedure DruckErgebnis;
   var i,j,k,hx,mx : integer;
       bn : boolean;
       dy : real;
       st : astring;                                                            //MD 12.10.2012
       procedure DruckLegendeStl;
       var i,hx,mx : integer;
           bn : boolean;
           st : string;
       begin
       with Drucker do
       begin
       hx:=0; mx:=0; dy:=0.8;
       for i:=0 to LegendeStl.Count-1 do
         if LegendeStl[i]<>'<->' then mx:=mx+1;   // Trennlinie programmiert
       for i:=0 to LegendeStl.Count-1 do
        begin
          hx:=hx+1;
          bn:=false;   // keine neue Seite anfangen
          if ry+(mx-hx+1)*dy>AnalyseEndY                                      //MD 22.03.2012
            then  // es passt nicht alles auf diese Seite rauf
              begin
                bn:=true;
                if (ry+dy<AnalyseEndY) and (hx<mx) then bn:=false; // eine Zeile vor Ende
                if (ry+2+dy>AnalyseEndY)
                  then bn:=true; // mehr passt nicht auf diese Seite
              end;
          if bn
            then     // Seitenwechsel ist notwendig
              begin
                k:=ValNr(Strr(ry-dy)); if Round(ry-dy)>k then k:=k+1;
                ry:=k;
                RahmenXY( 1,y,81,k,2,0,0);
                PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                  //MD 22.03.2012
                PrintNewpage;
                Anfangsteil(true);
                SetSchrift(34,0,0,'Arial');
              end;

          st:=LegendeStl[i];
          if (Copy(st,1,3)='<->') and (i>0)
            then
              begin
                Delete(st,1,3);
                k:=ValNr(Strr(ry-dy)); if Round(ry-dy)>k then k:=k+1;
                RahmenXY(1,y,81,k,2,0,0);
                if ry<k+0.2 then ry:=k+0.2;
                if Length(st)=0 then ry:=k+0.2; // wieder zurück blättern, Leerzeile nicht drucken
              end;
          j:=Pos('<@',st);
          if j=0
            then PrintXYreal(2,ry,st)
            else  // mit Fettschrift im Text
              begin
                PrintXYreal(2,ry,Copy(st,1,j-1));
                Delete(st,1,j+1);
                SetStyle(1,0,0);
                j:=Pos('@>',st); if j=0 then j:=Length(st)+1;
                PrintWord(Copy(st,1,j-1));
                SetStyle(-1,0,0);
                Delete(st,1,j+1);
                if Length(st)>0 then PrintWord(st);
              end;
          ry:=ry+dy;
        end;
       if mx>0
        then
          begin
            k:=ValNr(Strr(ry-dy)); if Round(ry-dy)>k then k:=k+1;
            ry:=k;
            RahmenXY( 1,y,81,k,2,0,0);
            ry:=ry+1;  // auf Zeile unter den Rahmen setzen
          end;
       end;
       end;
   begin
     with Drucker do
     begin
      SetSchrift(34,0,0,'Arial');
      if AnSatz.WerteDarstellung<>5 // Zusammenfassung
        then DruckLegendeStl;

      hx:=0; mx:=ErgebnisStl.Count; dy:=0.9;
      if ry+ErgebnisYAnz+UnterschriftYAnz>AnalyseEndY                         //MD 22.03.2012
        then       // passt nicht mit Unterschrift auf diese Seite
          begin
            bn:=false;
            if mx<=3
              then bn:=true   // nur drei Zeilen Beurteilung, immer auf nächste Seite nehmen
              else
                if ry+(3*dy+1)>AnalyseEndY then bn:=true;  // auch für 3 Zeilen schon zu weit //MD 22.03.2012
            if bn
             then
              begin
                PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                  //MD 22.03.2012
                PrintNewpage;
                Anfangsteil(true);
              end;
          end;

      if (ErgebnisYAnz>0) and (AnSatz.WerteDarstellung<>5)
        then
          begin
            SetSchrift(40,0,0,'Arial');
            SetStyle(1,0,0);
            if Sprache=1
              then PrintXYreal(2,ry,gx('755:Interpretation:'))
              else PrintXYreal(2,ry,gx('756:Beurteilung:'));
            SetStyle(-1,0,0);
            ry:=ry+1.0;
          end;
      SetSchrift(36,0,0,'Arial');
      for i:=0 to ErgebnisStl.Count-1 do
        begin
          hx:=hx+1;
          bn:=false;   // keine neue Seite anfangen
          if ry+(mx-hx+1)*dy+UnterschriftYAnz>AnalyseEndY                     //MD 22.03.2012
            then  // es passt nicht alles auf diese Seite rauf
              begin
                bn:=true;
                if (ry+dy<AnalyseEndY) and (hx<mx) then bn:=false; // eine Zeile vor Ende
                if (ry+dy>AnalyseEndY)
                  then bn:=true; // mehr passt nicht auf diese Seite
                if (hx>=mx-1) and (ry+(mx-hx+1)*dy+UnterschriftYAnz>AnalyseEndY) //MD 22.03.2012
                  then bn:=true;
              end;
          if bn
            then     // Seitenwechsel ist notwendig
              begin
                PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                  //MD 22.03.2012
                PrintNewpage;
                Anfangsteil(true);
                SetSchrift(36,0,0,'Arial');                                     //MD 07.12.2011
              end;

          st:=ErgebnisStl[i];
          j:=Pos('<@',st);
          if j=0
            then PrintXYreal(2,ry,st)
            else  // mit Fettschrift im Text
              begin
                PrintXYreal(2,ry,Copy(st,1,j-1));
                Delete(st,1,j+1);
                SetStyle(1,0,0);
                j:=Pos('@>',st); if j=0 then j:=Length(st)+1;
                PrintWord(Copy(st,1,j-1));
                SetStyle(-1,0,0);
                Delete(st,1,j+1);
                if Length(st)>0 then PrintWord(st);
              end;
          ry:=ry+0.9;
        end;
      if AnSatz.WerteDarstellung=5
        then
          begin
            ry:=ry+1;  // eine Leerzeile einfügen
            y:=ValNr(Strr(ry));
            if y<ry then y:=y+1;

            DruckLegendeStl;
          end;
     end;
   end;
   procedure TeileTextInTextfeld(ps:string; Len:real; var Stl:TStringlist);
   var i : integer;
       sh : string;
   begin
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
   end;

   procedure DruckeTextfeldMehrzeilig(x:integer; Len:real; st:string);
   var j : integer;
       Stl : TStringlist;
   begin
     Stl:=TStringlist.Create;
     TeileTextInTextfeld(st,Len,Stl);
     for j:=0 to Stl.Count-1 do
       Drucker.PrintXYreal(x,ry+j,Stl[j]);
     if mk+Stl.Count-1>k
       then k:=mk+Stl.Count-1;
     Stl.Free;
   end;

   // MS 02.03.2021
   // Druckt den Wert Rechtsbuendig, wenn er in eine Zeile passt, sonst linksbuendig.
   procedure DruckeTextfeldEx(xRechtsbuendig,xLinksbuendig,y:integer; aLaenge: real; st:string);
   var j : integer;
       Stl : TStringlist;
       mLaenge : integer;
   begin
     Stl:=TStringlist.Create;
     try
       TeileTextInTextfeld(st,aLaenge,Stl);

       if(Stl.Count = 1)then
         // Rechtsbuendig drucken, falls es nur eine Zeile gibt.
         Drucker.PrintXYR(xRechtsbuendig,y,st)
       else
         // Linksbuendig drucken, falls es mehrere Zeilen gibt.
         for j:=0 to Stl.Count-1 do
           Drucker.PrintXYreal(xLinksbuendig,ry + j,Stl[j]);

       if mk+Stl.Count-1>k
         then k:=mk+Stl.Count-1;
     finally
       Stl.Free;
     end;
   end;


  // MS 08.03.2019
  // Das Ziel von SendMessage ist "probe2.pas".
  // Die Routine, in der wir uns hier befinden, wird dort aufgerufen.
  // Die Empfangs-Methode in "probe2.pas" sammelt die Daten.
  procedure Send_FTP_PruefItem(aFTP_PruefListe : TStrings);
  var
    i : integer;
  begin
    aFTP_PruefListe.Insert(0,'');
    for i := 0 to Screen.FormCount-1 do
      // Es muss gewartet werden, bis die Nachricht verarbeitet worden ist.
      // Daher SendMessage verwenden!
      SendMessage(Screen.Forms[i].Handle,cOnPB_Fehler,Integer(aFTP_PruefListe),Integer(PChar(xmlPiNumber)));
  end;

  function GetUnterschrift(aUnterschriftListe : TStringlist):string;
  begin
    if aUnterschriftListe.Count > 0 then
      result := Trim(aUnterschriftListe[0])
    else
      result := '';
  end;

  function MitHeristo:Boolean;
  begin
    result := KuSatz.Heristo and Drucker.PDF_Erstellen;
  end;

  // MS 10.03.2020
  // Nevis ist eine Software, mit der Daten im Excel-Format (NICHT CSV) eingelesen werden.
  // Tatsächlich wird nur eine Excel-Datei erstellt, die von Nevis eingelesen wird.
  function MitNevis :Boolean;
  begin
    result := KuSatz.ExportToExcel and Drucker.PDF_Erstellen;
  end;

function EvalParaBezeichnung(aWarr: TWarr; aExportParameter: IExportParameter) :string;
  var
    mResult : string;
    mParameterListe: TStringList;
    mParameter : TStringlistEx;
    mDummyInfo: TStringList;
    mPruefSatzPara:TPruefsatzPara;
    mPatchParaType: TPatchParaType;
  begin
    mResult := aWarr.Para1;
    if (KuSatz.EigeneParameterName or KuSatz.EigeneParameter)
    and Drucker.PDF_Erstellen
    then begin
      if (KuSatz.EigeneParameterName)
      then mPatchParaType := TPatchParaType.pptName
      else mPatchParaType := TPatchParaType.pptNummer;

      mPruefSatzPara:= TPruefsatzPara.Create(TPruefSatz.CreateSimple);
      mDummyInfo:= TStringList.Create;
      mParameter := TStringlistEx.Create;
      mParameterListe:= TStringList.Create;
      try
        // Der Listeneintrag des angehängten Objekt bekommt die Bezeichnung "aWarr.BezeichnungD"
        // Mit dieser Bezeichnung wird in der Datenbank nach abweichenden Parameternamen gesucht.
        mParameter.AddObject(aWarr.BezeichnungD,mParameterListe);
        mParameterListe.Values[TPruefParaConst.Aktiv] := IntToStr(aWarr.aktiv);
        mParameterListe.Values[TPruefParaConst.Wert2] := aWarr.Wert2;
        mParameterListe.Values[TPruefParaConst.Einheit] := aWarr.Einheit;
        mParameterListe.Values[TPruefParaConst.Spec1] := aWarr.Spec1;
        mParameterListe.Values[TPruefParaConst.Spec2] := aWarr.Spec2;
        mParameterListe.Values[TPruefParaConst.Meth] := aWarr.Meth;
        mParameterListe.Values[TPruefParaConst.Hochzahl] := aWarr.Hochzahl;
        mParameterListe.Values[TPruefParaConst.MaxWertGruen] := aWarr.MaxWertGruenV;
        mParameterListe.Values[TPruefParaConst.MaxWertGelb] := aWarr.MaxWertGelbV;
        mParameterListe.Values[TPruefParaConst.MaxWertNn] := aWarr.MaxWertNnV;
        mParameterListe.Values[TPruefParaConst.MaxWertNb] := aWarr.MaxWertNbV;

        if TParameterDB.StaticPruefeKunde(mParameter,
                                          mPruefSatzPara,
                                          mDummyInfo,
                                          KuSatz.Nummer,
                                          mPatchParaType)
        // Das Ergebnis der Datenbanksuche wird in mPruefSatzPara.PatchedParameter.Values abgelegt
        then mResult := mPruefSatzPara.PatchedParameter.Values[aWarr.BezeichnungD];

        aExportParameter.Einheit := aWarr.Einheit;
        aExportParameter.Hochzahl := aWarr.Hochzahl;
        aExportParameter.MaxWertGelbV := aWarr.MaxWertGelbV;
        aExportParameter.MaxWertGruenV := aWarr.MaxWertGruenV;
        aExportParameter.MaxWertNnV := aWarr.MaxWertNnV;
        aExportParameter.MaxWertNbV := aWarr.MaxWertNbV;
        aExportParameter.Methode := aWarr.Meth;
        aExportParameter.BezeichnungD := mPruefSatzPara.PatchedParameter.Values[aWarr.BezeichnungD];
      finally
        mDummyInfo.Free;
        mPruefSatzPara.Free;
        mParameter.Free;
      end;
    end;

    result := mResult;
  end;

  procedure CopyWarrParaToParaList(aParaList: TStringlistEx);
  var
    i: integer;
    mParaZeile: TStringlistEx;
  begin
    aParaList.Clear;
    for i := 1 to Length(Warr) do
    begin
      if ((Warr[i].aktiv < 1)
      or (    (Trim(Warr[i].BezeichnungD) = '')
          and (Trim(Warr[i].Para1) = '')
          and (Trim(Warr[i].Para2) = '')))
      then continue;

      // Speicher-Freigabe erfolgt automatisch beim Aufruf des Destruktors von "aParaList";
      mParaZeile := TStringlistEx.Create;
      mParaZeile.Values[TPruefParaConst.Aktiv] := IntToStr(Warr[i].aktiv);
      mParaZeile.Values[TPruefParaConst.Wert2] := Warr[i].Wert2;
      mParaZeile.Values[TPruefParaConst.Einheit] := Warr[i].Einheit;
      mParaZeile.Values[TPruefParaConst.Spec1] := Warr[i].Spec1;
      mParaZeile.Values[TPruefParaConst.Spec2] := Warr[i].Spec2;
      mParaZeile.Values[TPruefParaConst.Meth] := Warr[i].Meth;
      mParaZeile.Values[TPruefParaConst.Hochzahl] := Warr[i].Hochzahl;
      mParaZeile.Values[TPruefParaConst.MaxWertGruen] := Warr[i].MaxWertGruenV;
      mParaZeile.Values[TPruefParaConst.MaxWertGelb] := Warr[i].MaxWertGelbV;
      mParaZeile.Values[TPruefParaConst.MaxWertNn] := Warr[i].MaxWertNnV;
      mParaZeile.Values[TPruefParaConst.MaxWertNb] := Warr[i].MaxWertNbV;

      if (Trim(Warr[i].Para2) <> '')
      then aParaList.AddObject(Warr[i].Para2D, mParaZeile)
      else if (Trim(Warr[i].BezeichnungD) <> '')
      then aParaList.AddObject(Warr[i].BezeichnungD, mParaZeile)
      else aParaList.AddObject(Warr[i].Para1, mParaZeile)
    end; //for
  end;

// MS 15.03.2018 Beginn
var
  mMerkSeite : integer;
  mAktuelleSeite : integer;
  x : Integer;
  // MS: 21.02.2019
  // Zur Bestimmung, ob die PB einer PI in
  // einer XML-Datei zusammengefasst werden
  mPBproPI_XML_Sammeln : Boolean;
  mPB_perFTP : Boolean;
  mPbKorrNr : Byte;
  mSammelPB : TStringlist;
  mXmlParameterEx : TStringlist;
  mXmlParameterSendEx : TStringlist;
  mFTP_PruefResult : TStringlist;
  mHeristoFehlerListe: TStringlist;
  mPB_Nummer : TStringlist;
  mPB_NummerDtl : TStringlist;
  mAnHeristo : TAnHeristo;
  // MS 11.03.2020
  // Parameter zur Schnittstelle für "Nevis"-Software
  mNevisPara : TStringlistEx;
  // MS 17.03.2020
  mOkNevis:Boolean;
  mPI64 : Int64;
  mPB64 : Int64;
  // MS 23.01.2024
  mExportParameterList: TExportParameterList;
  // MS 05.06.2024
  mCsvExportParameterList: TExportParameterList;
  // MS 05.06.2024
  mHoneytraceExportParameterList: TExportParameterList;
  // MS 07.06.2024
  mPolleCsvExportParameterList: TExportParameterList;

  mExportParameter: IExportParameter;
  { TODO :
   Wird erstmal nicht gebraucht
  mExportEigeneFeldnamen: Boolean;
}
  mHoneytraceExport,
  mCsvExport: TExportKategorie;
  mPolleCSV:Boolean;
begin
  mOkNevis := false;
  mPBproPI_XML_Sammeln := false;
  mMerkSeite := aAktuelleSeite;
  PollenStl:=TStringlist.Create;
  //BeurteilungStl := TStringlist.Create;
  mZusatzInfoC13 := TNummernListe.Create;
  mZusatzInfoC13.MaxAnzahl := 3;
  mZusatzInfoStd := TNummernListe.Create;
  mZusatzInfoStd.MaxAnzahl := 5;
  ErgebnisStl := TStringlist.Create;
  LegendeStl := TStringlist.Create;
  UnterschriftStl := TStringlist.Create;
  MethodenStl := TStringlist.Create;
  VerfahrenStl := TStringlist.Create;
  mSprachenListePB := TStringlist.Create;
  mSammelPB := TStringlist.Create;
  mXmlParameterEx := TStringlist.Create;
  mFTP_PruefResult := TStringlist.Create;
  mPB_Nummer := TStringlist.Create;
  mHeristoFehlerListe := TStringlist.Create;
  mMesswertExDB := TMesswertExDB.Create();
  mMesswertListe := TMesswertExListe.Create();
  mMesswertFindListe := TMesswertExListe.Create();
  mMaxwertExists := false;
  mKundeEx:= TKundeEx.Create(Main.CurrentConString);
  mExportParameterList:= TExportParameterList.Create;
  mCsvExportParameterList:=  TExportParameterList.Create;;
  mHoneytraceExportParameterList:=  TExportParameterList.Create;
  mPolleCsvExportParameterList:=  TExportParameterList.Create;

  mPbNrMitVersion := TPruefSatz.StaticGetPB(PSatz.PbDat,PSatz.PbLfd,PSatz.PbKorrNr);
  try
    TryStrToInt64(GetPiKey(PSatz.PbDat,PSatz.PbLfd),mPB64);

    if(TryStrToInt64(GetPiKey(Data.PIDat,Data.PILfd),mPi64))
    then begin
      mMesswertExDB.FuelleMesswertListe(mPI64, PSatz.ULfd, mMesswertListe);
      for I := 0 to mMesswertListe.Count - 1
      do begin
        if (mMesswertListe[i].MaxWert > TMesswertEx.StaticMaxWertNull)
        then begin
          mMaxwertExists := true;
          break;
        end;//if
      end;//for
    end;//if

    AddrY:=12.0;  // Vorbelegung, falls im Kopf vergessen
    PageY:=9;
    AnalyseY:=20;
    AnalyseEndY:=65;                                                              //MD 22.03.2012
    UnterschriftY:=0; // statt 58.7;
    UnterschriftDY:=7.0; // Abstand
    MerkPBDatum := PSatz.PbDat;                                                   //MD 17.02.2012
    if (MerkPBDatum = 0) or (PSatz.Status < 2) then MerkPBDatum := 65535;         //MD 17.02.2012 Analysenart noch nicht abgeschlossen


    //i:=PSatz.PbDat;
    //if PSatz.PbKorrNr<>0 then if PSatz.AbschlussDat<>0 then i:=PSatz.AbschlussDat; // <>0 05.02.2009
    //
    GetKunde(GetKuNrFuerAuftrag(PSatz.ULfd,Data),OrgKuSatz);
    if KuNr=0 then
    begin
      KuNr:=OrgKuSatz.Nummer; // falls 0, dann Original
    end;

    GetKunde(KuNr,KuSatz);         // kann alternativ-Kunde sein
    mKundeEx.SucheKunde(KuSatz.Nummer);

    if MitHeristo then
    begin
      mAnHeristo := TAnHeristo.Create;
      mAnHeristo.HeristoNr := Trim(Strip(PSatz.KundenAuftrag));
      mAnHeristo.PI := GetPiKey(Data.PIDat,Data.PILfd);
      mAnHeristo.KundeNr := KuSatz.Nummer;
      mAnHeristo.AnalyseNr := Ansatz.Nummer;
      mAnHeristo.PB_Nr := ValI(GetPiKey(PSatz.PbDat,PSatz.PBLfd));
      mAnHeristo.LfdNr := PSatz.ULfd;
    end;
    // MS: 25.02.2019

    // MS: 10.03.2020
    if MitNevis then
    begin
      mNevisPara := TStringlistEx.Create;
      mNevisPara.Values[TNevisConst.PI] := GetPiKey(Data.PIDat,Data.PILfd);
      // MS 19.03.2021
      mNevisPara.Values[TNevisConst.PB] := GetPiKey(PSatz.PbDat,PSatz.PbLfd);
      //
      mNevisPara.AddObject(TNevisConst.Pruefsatz, TPruefsatz.Create(PSatz, TAnalyse.Create(Ansatz), TKunde.Create(KuSatz)));
      mNevisPara.Values[TNevisConst.KundeNr] := IntToStr(KuNr);

      // Liste für die Bezeichnungen der Parameter,
      // wie sie im Ergebnis-Formular (Probe4.pas) Feld "Var-Wert" erscheinen.
      // Freigabe des angehaengten Objekts erfolgt beim Aufruf des Destruktors von mNevisPara automatisch.
      mNevisPara.AddObject(TNevisConst.ParameterBez,TStringlistEx.Create);
      mOkNevis := true;
    end;

    // Zur Bestimmung, wie das evt. zu erstellende XML generiert wird.
    mPBproPI_XML_Sammeln := KuSatz.EinXML;
    mPB_perFTP := Kusatz.PB_PerFTP;
    mPbKorrNr := PSatz.PbKorrNr;

//    KuSatz.FTPVerz
    GrafikArt:=WFix.DruckerGrafikart[1];                  // für Laserausdrucke
    //if MitLogo then GrafikArt:=WFix.DruckerGrafikart[2];  // für PDF-Ausdrucke

    // MS 15.03.2018
    // Der Prüfbericht kann jetzt auch in mehreren Sprachen gedruckt werden
  //MD 21.03.2013 beginn
//    if Data.PBSprache = 2
//      then Sprache:= KuSatz.Sprache
//      else Sprache:= Data.PBSprache;                                              //MD 27.02.2013
  //MD 21.03.2013 Ende
    // MS 27.03.2018 Beginn
//    if istSpracheGesetzt(Data.PBSpracheEx, TSprache.Deutsch) then
//      mSprachenListePB.Add(GetEnumName(TypeInfo(TSprache), ord(TSprache.Deutsch)));
//    if istSpracheGesetzt(Data.PBSpracheEx, TSprache.Englisch) then
//      mSprachenListePB.Add(GetEnumName(TypeInfo(TSprache), ord(TSprache.Englisch)));
    // Diese Methode (DruckePruefBerichtSub3) wird für verschiedene Aktionen verwendet.
    // In einigen werden die Sprachen als Parameter mitgegeben.
    if Assigned(aSprachen)
    then mSprachenListePB.AddStrings(aSprachen)
    else begin
      // Sprachen sind nicht als Parameter mitgegeben.
      if (KuNr = OrgKuSatz.Nummer) then
      begin
        // Falls für den Kunden aus dem Auftrag gedruckt werden soll,
        // wird die Sprache aus dem Auftrag verwendet
        if istSpracheGesetzt(Data.PBSpracheEx, TSprache.Deutsch) then
        begin
          mSprachenListePB.Add(GetEnumName(TypeInfo(TSprache), ord(TSprache.Deutsch)));
        end;

        if istSpracheGesetzt(Data.PBSpracheEx, TSprache.Englisch) then
        begin
          mSprachenListePB.Add(GetEnumName(TypeInfo(TSprache), ord(TSprache.Englisch)));
        end;
      end
      else
      begin
        // Falls für einen anderen Kunden gedruckt werden soll,
        // wird die Sprache aus dessen Einstellung im Kundenstamm verwendet.
        if istSpracheGesetzt(KuSatz.PBSprache, TSprache.Deutsch)
        then mSprachenListePB.Add(GetEnumName(TypeInfo(TSprache), ord(TSprache.Deutsch)));

        if istSpracheGesetzt(KuSatz.PBSprache, TSprache.Englisch)
        then mSprachenListePB.Add(GetEnumName(TypeInfo(TSprache), ord(TSprache.Englisch)));
      end;
    end;

    if mSprachenListePB.Count = 0 then
    begin
      LadisMessage('Keine Prüfberichtssprache gefunden!');
      exit;
    end;

    try
      if Trim(Drucker.Titel) = '' then
        Drucker.Titel := 'PI' + GetPiKey(PSatz.PiDat,PSatz.PiLfd);
      Drucker.TitelZusatz := '';

      for mSprachIndex := 0 to mSprachenListePB.Count-1 do
      begin
        if mSprachenListePB[mSprachIndex] = GetEnumName(TypeInfo(TSprache), ord(TSprache.Deutsch)) then
        begin
          Sprache := 0;
        end
        else if mSprachenListePB[mSprachIndex] = GetEnumName(TypeInfo(TSprache), ord(TSprache.Englisch)) then
        begin
          Sprache := 1;
        end
        else
        begin
          LadisMessage(Format('Sprache "%s" wird in Prüfberichten nicht unterstützt!',[mSprachenListePB[mSprachIndex]]));
          exit;
        end;

        if KuSatz.Probenbezeichnung1_In_PB_PDF
        then Drucker.TitelZusatz := Drucker.TitelZusatz + ' ' + Trim(Strip(Data.Charge1));

        if Drucker.EinzelDruckPB
        and mKundeEx.AnalyseNameInPBDateiname
        then Drucker.TitelZusatz := Drucker.TitelZusatz + ' ' + Trim(Strip(Ansatz.Oberbegriff));

        { TODO :
          Wird erstmal nicht gebraucht
          mExportEigeneFeldnamen := mKundeEx.ExportEigeneFeldnamen
          }
        mCsvExport := mKundeEx.CsvExport;
        mPolleCSV := mKundeEx.PolleCSV;
        mHoneytraceExport := mKundeEx.HoneytraceExport;

        VerfahrenStl.Clear;
        PollenStl.Clear;
        ErgebnisStl.Clear;
        LegendeStl.Clear;
        UnterschriftStl.Clear;
        MethodenStl.Clear;

        //Sprache:=KuSatz.Sprache;  // vorläufig... könnte extern bestimmt werden
        if Sprache=1
        then FortsetzungFolgt:=gx('759:to be continued...')
        else FortsetzungFolgt:=gx('760:Fortsetzung auf der nächsten Seite');

        b:=false;
        for i:=1 to fFilesize(fStruktur)-1 do
          begin
            fSeek(fStruktur,i);
            fRead(fStruktur,Struktur);
            for j:=1 to 5 do
              if Struktur.Kennung=AnSatz.StrukturKey[j] then begin b:=true; break; end;
          end;
        if b=false then Clear(Struktur,Sizeof(Struktur));  // keine Struktur gefunden
        //BeurteilungYAnz :=0;
        ErgebnisYAnz :=0;
        //LegendeYAnz :=0;
        UnterschriftYAnz :=0;
        UnterschriftBildFlag:=false;
        //RumpfYAnz :=0;
        UnterschriftBilddatei:='';

        if KuSatz.SonderKz2=1
          then i:=0
          else i:=AnSatz.ErgebnisDarstellung;
        LoadErgebnis(i,Ergebnis);

        // AI-Formular?
        if (FormularArt in [3,4]) then
        begin
          // MS 17.07.2020
          // Die AI koennen jetzt(zumindest für C13-Analysen) auch manuell bestimmt werden.
          // Das passiert nicht in Ladis, sondern extern.
          // Es werden bis zu drei Zahlen in eine DB-Tabelle geschrieben, die dann in Ladis ausgelesen wird.
          // Die folgende Routine prueft, ob es derartige Zahlen gibt und schreibt sie in die Liste mZusatzInfoC13.
          TryStrToInt64(GetPiKey(Data.PIDat,Data.PILfd),mPI64);
          TC13data.StaticFindZusatzInfo(mPI64,Ansatz.Nummer, mZusatzInfoC13);
          TZusatzInfo.StaticFindZusatzInfo(DataDB.MainCon,
                                           mPi64,
                                           PSatz.ULfd,
                                           mZusatzInfoStd);
          // Testdaten
//          mZusatzInfoC13.Add(3004);
//          mZusatzInfoC13.Add(3005);
//          mZusatzInfoC13.Add(163);
        end;

        ErgebnisAufbereiten;
        st:='';
        Unterseite:=0;
        ErgebnisYAnz:=ErgebnisStl.Count*0.9;
        if ErgebnisYAnz>0 then ErgebnisYAnz:=ErgebnisYAnz+1;  // Text Beurteilung einkalkulieren
        UnterschriftYAnz:=UnterschriftStl.Count*1+UnterschriftDY;
        LegendeYAnz:=LegendeStl.Count*0.8;  // kleiner
        //RumpfYAnz:=mx*1+3; // Kopfzeilen mitrechnen
        BestimmeFormularNr(FormularArt,Sprache,PSatz.PbDat,Formular1,Formular2);  //MD 25.07.2011 An dieser Stelle muss zur Abgrezung das Prüfberichtsdatum genommen werden (nicht das Probendatum)
        Len:=1;

        // MS 10.08.2020
        // Initialisierung der zusaeztlicen Werte in "Warr".
        // Diese werden evt. spaeter wieder ueberschrieben.
        // Momentan werden die Daten nur fuer den Excel-Export für den Kunden Apisol verwendet.
        for i:=1 to AnSatz.AnzahlWerte do
        begin
         Warr[i].BezeichnungD := Strip(Ansatz.Teil[i].BezeichnungD);
         Warr[i].MaxWertGruenV := FormatFloat(cMaxWertFloatFormat,Ansatz.Teil[i].MaxWertGruenV);
         Warr[i].MaxWertGelbV := FormatFloat(cMaxWertFloatFormat,Ansatz.Teil[i].MaxWertGelbV);
         Warr[i].MaxWertNnV := FormatFloat(cMaxWertFloatFormat,Ansatz.Teil[i].MaxWertNnV);
         Warr[i].MaxWertNbV := FormatFloat(cMaxWertFloatFormat,Ansatz.Teil[i].MaxWertNbV);
        end;

        if AnSatz.WerteDarstellung in [4]
          then  // vor der Aufbereitung bei Pharma u.ä. eine einheitliche Länge heraussuchen
            for i:=1 to AnSatz.AnzahlWerte do
              begin
                j:=Length(Strip(Rdmk(12,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MinWertGelbV)));   //MD 23.03.2012
                if j>Len then Len:=j;
                j:=Length(Strip(Rdmk(12,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MaxWertGelbV)));   //MD 23.03.2012
                if j>Len then Len:=j;
              end;

        mx:=0;
        // nicht bei zusammenfassender Beurteilung
        if AnSatz.WerteDarstellung<>5 then
        begin
          for i:=1 to MaxPruefItems do
          begin
            if (Length(Strip(AnSatz.Teil[i].BezeichnungD))>0) or
               ((AnSatz.Teil[i].FixListeNr>0) and (PSatz.Messwert[i].FixListItem>0))
              then
                begin
        // MD 16.09.2011 Beginn
        // Unabhängig von der Einstellung in der Analysenart "nur eingetragene Werte drucken" sollen die Ergebnisse der Sensorikparameter
        // (erkennbar an dem Feld Formel "Z0" bis "Zx") je Parameter zusammengefasst werden

                  st:=Strip(AnSatz.Teil[i].Formel);
                  j:=Pos('Z',st);
                  if (j>0) and
                     (((PSatz.Messwert[i].FixListItem>0) and (AnSatz.Teil[i].FixListeNr>0)) or
                      (PSatz.Messwert[i].VarListItem>0) or
                      (PSatz.Messwert[i].WerListItem>0) or
                      (PSatz.Messwert[i].Wert<>0)
                     )
                     then
                        begin
                          OpenParaWer(AnSatz.Teil[i].WerListeNr,fsp);
                          LoadParaWer(PSatz.Messwert[i].WerListItem,ParaWer,fsp);
                          Stlh:= TstringList.Create;                                    //MD 12.10.2012
                          fsp.Free;
                          if Sprache=1
                            then
                              begin
                                GetStlfromBuffer(ParaWer.TextE,SizeOf(ParaWer.TextE),Stlh);
                                Sth:= '';
                                for I1 := 0 to Stlh.Count -1 do Sth := Sth + Stlh[I1] + ' ';
                                st:= Strip(Sth);
                                Stlh.Clear;
                              end
                            else
                              begin
                                GetStlfromBuffer(ParaWer.TextD,SizeOf(ParaWer.TextD),Stlh);
                                Sth:= '';
                                for I1 := 0 to Stlh.Count -1 do Sth := Sth + Stlh[I1] + ' ';
                                st:= Strip(Sth);
                                Stlh.Clear;
                              end;
                          Stlh.Free;                                                             //MD 12.10.2012
                          Warr[i].Wert2:=st;
                          st:=Strip(AnSatz.Teil[i].Formel);
                          j:=Pos('Z',st);
                          if (j>0) and (Length(Warr[i].Wert2)>0)
                             then
                                begin
                                  j:=Vali(Copy(st,j+1,2));
                                  if (j=0) and (Length(Warr[i].Wert2) > 0) then Warr[i].aktiv:=1; // Erster Satz immer aktiv
                                  if (j>0) and (i-j>0)
                                    then
                                       begin
                                         st:=Warr[i-j].Wert2;
                                         if Length(st)>0 then st:=st+',';
                                         st:=st+Warr[i].Wert2;
                                         Warr[i-j].Wert2:=st;
                                         Warr[i-j].aktiv:=1; // ersten ParameterWert auf aktiv setzen
                                         Warr[i].aktiv:=0;  // dieser Punkt wird nicht angezeigt
                                       end;
                               end;
                      end;
        // MD 16.09.2011 Ende


                  b:=AnSatz.NurEingetrageneWerte<>1;
                  if (Strip(AnSatz.Teil[i].Formel)='AI')   // Zeile mit AI wird nur bei AI-Abruf 3/4 genommen
                     and
                     not(FormularArt in [3,4])  // AI-Bericht abrufen
                    then b:=false;
                  if (AnSatz.NurEingetrageneWerte=1) or (FormularArt in [3,4])
                    then

                      if (PSatz.Messwert[i].Eingetragen<>2)     // ohne ungeprüfte Werte
                        then
                          if (Strip(AnSatz.Teil[i].Formel)<>'AI')   // nur bei AI mitnehmen, sonst nicht
                             or
                             (FormularArt in [3,4])  // AI-Bericht abrufen
                            then
                             begin
                               if ((PSatz.Messwert[i].FixListItem>0) and (AnSatz.Teil[i].FixListeNr>0)) or
                                  (PSatz.Messwert[i].VarListItem>0) or
                                  (PSatz.Messwert[i].WerListItem>0) or
                                  (PSatz.Messwert[i].Wert<>0) or
                                  ((PSatz.Messwert[i].Wert=0) and (Pos('NA',Ups(AnSatz.Teil[i].Formel))>0))
                                 then
                                    b:=true
                                 else
                                 // Nur Test!
                                 // if i = 15 then
                                 begin
                                    { DONE : Hier evt. die Daten aus der Zählung im Portal einbauen. }
                                  //  b := true;
                                  //  PSatz.Messwert[i].VarListItem := 22;
                                 end;
                               if (FormularArt in [3,4])   // bei AI-Berichten nur die kritischen Fälle auflisten
                                  and (Strip(AnSatz.Teil[i].Formel)<>gx('757:AI'))
                                 then
                                   begin
                                     if (PSatz.Messwert[i].WerListItem>0) then b:=false;
                                     if PSatz.BestGrenzen[i].Eingetragen <> 27
                                      then
                                       if (PSatz.Messwert[i].Wert<=0) or (PSatz.Messwert[i].Wert>=AnSatz.Teil[i].MaxWertNbV)
                                         then b:=false
                                         else //nix tun
                                      else
                                       if (PSatz.Messwert[i].Wert<=0) or (PSatz.Messwert[i].Wert>=PSatz.BestGrenzen[i].MaxWertNb)
                                         then b:=false
                                         else; //nix tun
                                   end;
                             end;
                  if b
                    then
                      begin
                         mx:=mx+1;
                         st:=Strip(AnSatz.Teil[i].Formel);
                         j:=Pos('Z',st);
                         if j = 0 then Warr[i].aktiv:=1;
                         if Sprache=1
                           then st:=Strip(AnSatz.Teil[i].BezeichnungE)
                           else st:=Strip(AnSatz.Teil[i].BezeichnungD);
                         if (AnSatz.Teil[i].FixListeNr>0) and
                            (PSatz.Messwert[i].FixListItem>0)
                           then
                             begin
                               OpenParaFix(AnSatz.Teil[i].FixListeNr,fsp);
                               LoadParaFix(PSatz.Messwert[i].FixListItem,ParaFix,fsp);
                               fsp.Free;
                               if parafix.PBFlag = 0                                    //MD 04.01.2012 wird auf PB gedruckt
                                 then
                                   begin
                                     if Sprache=1
                                       then st:=Strip(ParaFix.TextE)
                                       else st:=Strip(ParaFix.TextD);
                                     if ParaFix.Methode>0
                                       then     // 10.05.11 oder anderes Kennzeichen für "Gültigkeit dieser Zeile"
                                         begin
                                           AnSatz.Teil[i].MinWertGruenV:=ParaFix.Vorgaben.MinWertGruen;
                                           AnSatz.Teil[i].MaxWertGruenV:=ParaFix.Vorgaben.MaxWertGruen;
                                           AnSatz.Teil[i].MinWertGelbV:=ParaFix.Vorgaben.MinWertGelb;
                                           AnSatz.Teil[i].MaxWertGelbV:=ParaFix.Vorgaben.MaxWertGelb;
                                           AnSatz.Teil[i].MaxWertNnV:=ParaFix.Vorgaben.MaxWertNn;
                                           AnSatz.Teil[i].MaxWertNbV:=ParaFix.Vorgaben.MaxWertNb;
                                           AnSatz.Teil[i].EinheitV:=ParaFix.Vorgaben.Einheit;
                                           AnSatz.Teil[i].dpV:=ParaFix.Vorgaben.dp;
                                           AnSatz.Teil[i].AltMethodeNr:=ParaFix.AltMethodeNr;          //MD 30.09.2013
                                           AnSatz.Teil[i].MethodeNr:=ParaFix.Methode;
                                           // MS 01.07.2020
                                           Warr[i].BezeichnungD := Strip(ParaFix.TextD);
                                           Warr[i].MaxWertGruenV := FormatFloat(cMaxWertFloatFormat,ParaFix.Vorgaben.MaxWertGruen);
                                           Warr[i].MaxWertGelbV := FormatFloat(cMaxWertFloatFormat,ParaFix.Vorgaben.MaxWertGelb);
                                           Warr[i].MaxWertNnV := FormatFloat(cMaxWertFloatFormat,ParaFix.Vorgaben.MaxWertNn);
                                           Warr[i].MaxWertNbV := FormatFloat(cMaxWertFloatFormat,ParaFix.Vorgaben.MaxWertNb);
                                         end;
                                   end
                                 else
                                   Warr[i].aktiv:=0;                                 //MD 04.01.2012 parameter ist nicht aktiv
                             end;
                         Warr[i].Para1:=st;

                         st:='';
                         if (AnSatz.Teil[i].VarListeNr>0) and
                            (PSatz.Messwert[i].VarListItem>0)
                           then
                             begin
                               OpenParaVar(AnSatz.Teil[i].VarListeNr,fsp);
                               LoadParaVar(PSatz.Messwert[i].VarListItem,ParaVar,fsp);
                               fsp.Free;
                               stl:= TStringList.Create;                                //MD 17.10.2012
                               try
                                 // Englisch
                                 GetStlfromBuffer(ParaVar.TextE,SizeOf(ParaVar.TextE),Stl);
                                 Sth:= '';
                                 for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                   Warr[i].Para2E := Strip(Sth);
                                 Stl.Clear;
                                 // Deutsch
                                 GetStlfromBuffer(ParaVar.TextD,SizeOf(ParaVar.TextD),Stl);
                                 Sth:= '';
                                 for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                   Warr[i].Para2D := Strip(Sth);
                                 Stl.Clear;
                               finally
                                 Stl.Free;                                                //MD 17.10.2012
                               end;
                               // Englisch
                               if Sprache=1 then
                                 st := Warr[i].Para2E
                               // Deutsch
                               else
                                 st := Warr[i].Para2D;
                             end;
                         Warr[i].Para2:=st;
                         if PSatz.Messwert[i].Eingetragen=2
                           then st:=gx('758:n.a.')
                           else
                            begin
                             if ((PSatz.BestGrenzen[i].dp>0) and (PSatz.BestGrenzen[i].Eingetragen = 27)) or                               //MD 20.03.2012
                                ((Ansatz.Teil[i].dpV >0) and (PSatz.BestGrenzen[i].Eingetragen <> 27))
                               then
                                 begin
                                   If PSatz.BestGrenzen[i].Eingetragen <> 27
                                     then
                                       if Sprache=1
                                         then st:=Rdmke(10,AnSatz.Teil[i].dpV,PSatz.Messwert[i].Wert)      //MD 20.03.2012
                                         else st:=Rdmk(10,AnSatz.Teil[i].dpV,PSatz.Messwert[i].Wert)       //MD 20.03.2012
                                     else
                                       if Sprache=1
                                         then st:=Rdmke(10,PSatz.BestGrenzen[i].dp,PSatz.Messwert[i].Wert)      //MD 20.03.2012
                                         else st:=Rdmk(10,PSatz.BestGrenzen[i].dp,PSatz.Messwert[i].Wert);      //MD 20.03.2012
                                 end
                               else
                                 begin
        //MD 28.11.2011 Beginn
                                   Wert := PSatz.Messwert[i].Wert;
                                   if (Wert <> 0) {and (Pos('%',AnSatz.Teil[i].Einheit) > 0)}   //MD 05.12.2011 grundsätzlich Wert auf dp Dezimalstellen runden
                                    then Wert:= Nround(PSatz.Messwert[i].Wert,PSatz.BestGrenzen[i].dp);  //MD 05.12.2011    //MD 20.03.2012
        //MD 28.11.2011 Ende
                                   st:=Strr(Wert);
                                   if (AnSatz.WerteDarstellung=6) and (PSatz.Messwert[i].Wert=0)
                                     then st:=''; // bei Polle3
                                 end;
                             if PSatz.BestGrenzen[i].Eingetragen <> 27
                             then
                               begin
                                 if (AnSatz.Teil[i].MaxWertNnV>=0) and                 //MD 20.03.2012
                                    (PSatz.Messwert[i].Wert<AnSatz.Teil[i].MaxWertNnV) and     //MD 20.03.2012
                                    not(FormularArt in [3,4]) // nicht bei AI-Bericht
                                   then
                                     begin
                                       st:=''; //Strip(AnSatz.Teil[i].NdTextD);   // fraglich, 11.04.2011 z.Zt. nicht angeschlossen
                                       if Length(st)=0
                                         then
                                           if Sprache=1
                                             then st:=gx('5462:n.d.')    // diese Texte auch übersetzen!
                                             else st:=gx('5463:n.n.');
                                     end;
                               end
                             else
                               begin
                                 if (PSatz.BestGrenzen[i].MaxWertNn>=0) and                 //MD 20.03.2012
                                    (PSatz.Messwert[i].Wert<PSatz.BestGrenzen[i].MaxWertNn) and     //MD 20.03.2012
                                    not(FormularArt in [3,4]) // nicht bei AI-Bericht
                                   then
                                     begin
                                       st:=''; //Strip(AnSatz.Teil[i].NdTextD);   // fraglich, 11.04.2011 z.Zt. nicht angeschlossen
                                       if Length(st)=0
                                         then
                                           if Sprache=1
                                             then st:=gx('5462:n.d.')    // diese Texte auch übersetzen!
                                             else st:=gx('5463:n.n.');
                                     end;
                               end;

                             if PSatz.BestGrenzen[i].Eingetragen <> 27
                               then
                                 begin
                                   if (AnSatz.Teil[i].MaxWertNbV>0) and                  //MD 20.03.2012
                                      (PSatz.Messwert[i].Wert<AnSatz.Teil[i].MaxWertNbV) and      //MD 20.03.2012
                                      not(FormularArt in [3,4]) // nicht bei AI-Bericht
                                     then
                                       begin
                                         st:=Strip(AnSatz.Teil[i].NdTextD);   // fraglich, 11.04.2011 z.Zt. nicht angeschlossen
                                         if Length(st)=0
                                           then
                                             if Sprache=1
                                               then st:=gx('5428:n.d.')    // diese Texte auch übersetzen!
                                               else st:=gx('5429:n.b.');
                                       end;
                                 end
                               else
                                 begin
                                   if (PSatz.BestGrenzen[i].MaxWertNb>0) and                  //MD 20.03.2012
                                      (PSatz.Messwert[i].Wert<PSatz.BestGrenzen[i].MaxWertNb) and      //MD 20.03.2012
                                      not(FormularArt in [3,4]) // nicht bei AI-Bericht
                                     then
                                       begin
                                         st:=Strip(AnSatz.Teil[i].NdTextD);   // fraglich, 11.04.2011 z.Zt. nicht angeschlossen
                                         if Length(st)=0
                                           then
                                             if Sprache=1
                                               then st:=gx('5428:n.d.')    // diese Texte auch übersetzen!
                                               else st:=gx('5429:n.b.');
                                       end;
                                 end;
                            end;
                         if AnSatz.Teil[i].WerListeNr>0
                           then
                             begin
                               OpenParaWer(AnSatz.Teil[i].WerListeNr,fsp);
                               LoadParaWer(PSatz.Messwert[i].WerListItem,ParaWer,fsp);

                               fsp.Free;
                               stl:= TstringList.create;                                //MD 12.10.2012
                               if Sprache=1
                                 then
        //MD 12.10.2012 Beginn
                                    begin
                                      GetStlfromBuffer(ParaWer.TextE,SizeOf(ParaWer.TextE),Stl);
                                      Sth:='';
                                      for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                      st:=Strip(Sth);
                                      Stl.Clear;
                                    end
        //MD 12.10.201 2Ende
                                 else
        //MD 12.10.2012 Beginn
                                    begin
                                      GetStlfromBuffer(ParaWer.TextD,SizeOf(ParaWer.TextD),Stl);
                                      Sth:='';
                                      for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                      st:=Strip(Sth);
                                      Stl.Clear;
                                    end;
                               Stl.Free;                                                //MD 12.10.2012

        //MD 12.10.2012 Ende
        //MD 25.11.2011 Beginn
        //                       if (length(st) = 0) and (PSatz.Messwert[i].WerListItem > mx1)
                               if ParaWer.ZusWert = 1
                               then st:= strr(PSatz.Messwert[i].Wert);
                               if PSatz.Messwert[i].WerListItem = 0 then st:='';
        //MD 25.11.2011 Ende
                             end;
                         Warr[i].Wert2:=st;
        //MD 23.03.2012 Beginn
                         if PSatz.BestGrenzen[i].Eingetragen <> 27
                          then
                             Warr[i].Einheit:=Strip(AnSatz.Teil[i].EinheitV)
                          else
                             Warr[i].Einheit:=Strip(PSatz.BestGrenzen[i].Einheit);
        //MD 23.03.2012 Ende
                         if (PSatz.Messwert[i].EnAltMeth > 0) and (AnSatz.Teil[i].AltMethodeNr > 0)
                           then
                           { TODO -cMethode : GetMethode }
                             GetMethode(AnSatz.Teil[i].AltMethodeNr,Methode)
                           else
                           { TODO -cMethode : GetMethode }
                             GetMethode(AnSatz.Teil[i].MethodeNr,Methode);
                         st:=Strip(Methode.Methode)+UnterAkkreditiert(i,Hochzahl);
                         if FormularArt in [3,4]  // nicht bei AI
                           then st:='';           // einfach leer lassen
                         Warr[i].Meth:=st;
                         Warr[i].Hochzahl:=Hochzahl;
        //MD 23.03.2012 Beginn
                         if PSatz.BestGrenzen[i].Eingetragen <> 27
                          then
                           if AnSatz.Teil[i].dpV>0
                             then
                               begin
                                 if Sprache=1
                                   then
                                     st:=Rdmke(Len,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MinWertGelbV)+' - '+ //MD 20.03.2012
                                         Rdmke(Len,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MaxWertGelbV)        //MD 20.03.2012
                                   else
                                     st:=Rdmk(Len,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MinWertGelbV)+' - '+  //MD 20.03.2012
                                         Rdmk(Len,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MaxWertGelbV);        //MD 20.03.2012
                               end
                             else st:=Strr(AnSatz.Teil[i].MinWertGelbV)+' - '+       //MD 20.03.2012
                                      Strr(AnSatz.Teil[i].MaxWertGelbV)             //MD 20.03.2012
                          else
                           if PSatz.BestGrenzen[i].dp>0
                             then
                               begin
                                 if Sprache=1
                                   then
                                     st:=Rdmke(Len,PSatz.BestGrenzen[i].dp,PSatz.BestGrenzen[i].MinWertGelb)+' - '+ //MD 20.03.2012
                                         Rdmke(Len,PSatz.BestGrenzen[i].dp,PSatz.BestGrenzen[i].MaxWertGelb)        //MD 20.03.2012
                                   else
                                     st:=Rdmk(Len,PSatz.BestGrenzen[i].dp,PSatz.BestGrenzen[i].MinWertGelb)+' - '+  //MD 20.03.2012
                                         Rdmk(Len,PSatz.BestGrenzen[i].dp,PSatz.BestGrenzen[i].MaxWertGelb);        //MD 20.03.2012
                               end
                             else st:=Strr(PSatz.BestGrenzen[i].MinWertGelb)+' - '+       //MD 20.03.2012
                                      Strr(PSatz.BestGrenzen[i].MaxWertGelb);             //MD 20.03.2012
                         Warr[i].Spec1:=st;
                         Warr[i].Spec2:='';
         // MD 16.09.2011 Programmteil nach weiter oben verschoben
        {                 st:=Strip(AnSatz.Teil[i].Formel);
                         j:=Pos('Z',st);
                         if (j>0) and (Length(Warr[i].Wert2)>0)
                            then
                              begin
                                j:=Vali(Copy(st,j+1,2));
                                if (j>0) and (i-j>0)
                                   then
                                      begin
                                        st:=Warr[i-j].Wert2;
                                        if Length(st)>0 then st:=st+',';
                                        st:=st+Warr[i].Wert2;
                                        Warr[i-j].Wert2:=st;
                                        Warr[i].aktiv:=0;  // dieser Punkt wird nicht angezeigt
                                      end;
                              end;
         }
                      end;
                end
              else
                begin
                  Warr[i].aktiv:=0;
                  Warr[i].Para1:='';
                  Warr[i].Para2:='';
                  Warr[i].Wert2:='';
                  Warr[i].Einheit:='';
                  Warr[i].Spec1:='';
                  Warr[i].Spec2:='';
                  Warr[i].Meth:='';
                  Warr[i].Hochzahl:='';
                end;
          end;//for -> MaxPruefItems
        end; // if -> AnSatz.WerteDarstellung <> 5
        {
        WinClr('Längen/Größen');
        WinSet('Tabelle: AnzZ='+Stri(mx)+' dy='+Strr(RumpfYAnz));
        WinSet('Legende: AnzZ='+Stri(LegendeStl.Count)+' dy='+Strr(LegendeYanz));
        WinSet('Beurteilung: AnzZ='+Stri(ErgebnisStl.Count)+' dy='+Strr(ErgebnisYanz));
        WinSet('Unterschrift: AnzZ='+Stri(UnterschriftStl.Count)+' dy='+Strr(UnterschriftYanz));
        WinSet('Formulare: 1. Seite '+Stri(Formular1)+', 2. Seite='+Stri(Formular2));
        WinShowIcon(0,1,i);  {}


        // hier beginnt das Ausdrucken. Ergebnis und Passagenlänge stehen vollständig fest
        with Drucker do
        begin
          if (FormularArt in [3,4])
          and ((mZusatzInfoC13.Count > 0) or (mZusatzInfoStd.Count > 0)) then
          begin
            Anfangsteil(false);
            Drucke_AI(y,[mZusatzInfoC13, mZusatzInfoStd]);
          end
          else
          begin
          xmlResultsParameter:='';

          case AnSatz.WerteDarstellung of
           1 : begin     // Ergebnis Einheit Methode
                 Anfangsteil(false);  // dieser Teil ist bei jeder Darstellung gleich
                 Kopfzeile1;          // druckt die Tabellenüberschrift
                 MerkSt1:=''; MerkSt2:=''; MerkSt3:='';
                 //ry:=y;
                 hx:=0;
                 for i:=1 to AnSatz.AnzahlWerte do
                  //if (Length(Strip(AnSatz.Teil[i].BezeichnungD))>0) or
                  //   ((AnSatz.Teil[i].FixListeNr>0) and (PSatz.Messwert[i].FixListItem>0))
                  //then
                  if Warr[i].aktiv=1   // wurde oben abgeprüft, ob gedruckt werden soll
                  then
                   begin
                     mExportParameter := ClearResultsParameters(mExportParameterList,
                                                                PSatz,
                                                                AnSatz,
                                                                KuSatz);
                     hx:=hx+1;
                     bn:=false;   // keine neue Seite anfangen
                     if ry+mx-hx+1+LegendeYAnz>=AnalyseEndY                       //MD 22.03.2012
                       then  // es passt nicht alles auf diese Seite rauf
                         begin
                           bn:=true;
                           if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                           if (ry+1>=AnalyseEndY)                                   //MD 22.03.2012
                             then bn:=true; // mehr passt nicht auf diese Seite
                         end;
                     if bn
                       then     // Seitenwechsel ist notwendig
                         begin
                           SetSchrift(36,0,0,'');
                           PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                           PrintNewpage;
                           Anfangsteil(true);
                           Kopfzeile1;
                         end;
                     k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                     ry:=k; mk:=k;
                     SetSchrift(36,0,0,'');
                     st:=Warr[i].Para2;
                     if Length(st)=0  then st:=Warr[i].Para1;
                     DruckeTextfeldMehrzeilig(2,2.81,st);
                     st:=Warr[i].Wert2;

                     if (Pos(ups('MIBI'),ups(AnSatz.Oberbegriff)) > 0) then //KAF 18.08.2015
                     begin
                       if ((AnSatz.Teil[i].WerListeNr = 29) and (PSatz.Messwert[i].WerListItem = 3)) then //KAF 21.09.2015
                       begin
                         if Length(Warr[i].Wert2)>5 then //KAF 29.09.2015
                         begin
                           if (Warr[i].Wert2=Copy(Warr[i].Wert2,1,length(Warr[i].Wert2)-3)+'000') then
                           begin
                              st:=Copy(Warr[i].Wert2, 1, 1) + '.' + Copy(Warr[i].Wert2, 2, 1) + 'x10^' + inttostr(length(Warr[i].Wert2)-1);
                           end;
                         end;
                       end;
                     end;

                     if PSatz.BestGrenzen[i].Eingetragen <> 27
                     then begin
                         if (Ansatz.Teil[i].dpV>0) or                              //MD 20.03.2012
                          ((Lefts(st,1)>='0') and (Lefts(st,1)<='9')) or
                          ((Lefts(st,2)>='-0') and (Lefts(st,2)<='-9')) or            //MD 31.10.2011
                          ((Strip(st) = 'n.a.') or (Strip(st) = 'n.b.') or (Strip(st) = 'n.d.') or (Strip(st) = 'n.n.')) //MD 31.10.2011
                         then begin
                           // in aktueller Zeile, rechtsbündig
                           if mMaxwertExists
                           then PrintXYR(40,-2,st)
                           else PrintXYR(47,-2,st);
                         end
                         else begin
                           if mMaxwertExists
                           then DruckeTextfeldMehrzeilig(35,0.75,st)
                           else DruckeTextfeldMehrzeilig(39,0.75,st);
                         end;
                     end
                     else if (PSatz.BestGrenzen[i].dp>0) or                              //MD 20.03.2012
                        ((Lefts(st,1)>='0') and (Lefts(st,1)<='9')) or
                        ((Lefts(st,2)>='-0') and (Lefts(st,2)<='-9')) or            //MD 31.10.2011
                        ((Strip(st) = 'n.a.') or (Strip(st) = 'n.b.') or (Strip(st) = 'n.d.') or (Strip(st) = 'n.n.')) //MD 31.10.2011
                     then begin
                       // in aktueller Zeile, rechtsbündig
                       if mMaxwertExists
                       then PrintXYR(40,-2,st)
                       else PrintXYR(47,-2,st)
                     end
                     else begin
                       if mMaxwertExists
                       then DruckeTextfeldMehrzeilig(35,0.75,st)
                       else DruckeTextfeldMehrzeilig(39,0.75,st);
                     end;//if

                     if mMaxwertExists
                     then begin
//                       PrintXYreal(43,ry, EinheitUebersetzen(Warr[i].Einheit)); //‰ --
                       PrintXYreal(53,ry, EinheitUebersetzen(Warr[i].Einheit)); //‰ --

                       mMesswertFindListe.Clear;
                       if (mMesswertListe.Find(mPI64, PSatz.ULfd, i, mMesswertFindListe))
                       then begin
                          if(mMesswertFindListe.First.MaxWert > TMesswertEx.StaticMaxWertNull)
                          then PrintXYR(50,-2, MakeFloatStr(Sprache,mMesswertFindListe.First.MaxWert))
                       end;
                     end
                     else PrintXYreal(50,ry, EinheitUebersetzen(Warr[i].Einheit)); //‰ --

                     DruckeTextfeldMehrzeilig(62,1.55,Warr[i].Meth);
                     Hochzahl:=Warr[i].Hochzahl;

                     xmlResultsParameterParam:= EvalParaBezeichnung(Warr[i],mExportParameter);
                     xmlResultsParameterDescription:=Warr[i].Para2;
                     xmlResultsParameterMethod:=Warr[i].Meth;
                     xmlResultsParameterValue:=Trim(Warr[i].Wert2);
                     xmlResultsParameterUnits:=EinheitUebersetzenXml(Warr[i].Einheit);

                     xmlFixListeNr:=AnSatz.Teil[i].FixListeNr;
                     xmlWerListeNr:=AnSatz.Teil[i].WerListeNr;
                     xmlFixListItem:=PSatz.Messwert[i].FixListItem;

                     CreateResultsParameters(xmlResultsParameterParam,xmlResultsParameterDescription,xmlResultsParameterMethod,
                                             xmlResultsParameterValue, xmlResultsParameterUnits,xmlFixListeNr,
                                             xmlWerListeNr,xmlFixListItem,i, mXmlParameterEx, mExportParameter);
                     if MitHeristo then
                     begin
                       THeristoData.PruefeHeristoParameter(PSatz.ULfd,AnSatz.Nummer,Trim(Strip(AnSatz.Teil[i].BezeichnungD)),mHeristoFehlerListe);
                       { DONE -cHeristo : mAnHeristo.NeueZeileSatzart2('THeristoData.AnalyseNr2Heristo(AnSatz.Nummer)' }
                       mAnHeristo.NeueZeileSatzart2('',
                                                    IntToStr(THeristoData.AnalysePara2Heristo(Warr[i].Para1, TSprache(Sprache))),
                                                    Trim(Warr[i].Wert2),
                                                    GetUnterschrift(UnterschriftStl),
                                                    StrToDate(DatumStri(PSatz.Beginn.Dat)) + StrToDateTime(ZeitStri(PSatz.Beginn.Zeit)),
                                                    StrToDate(DatumStri(PSatz.Ende.Dat)) + StrToDateTime(ZeitStri(PSatz.Ende.Zeit)));
                     end;

                     if Length(Hochzahl)>0
                       then
                         begin
                           SetSchrift(20,0,0,'');
                           Printword(Hochzahl);
                           SetSchrift(36,0,0,'');
                         end;

                     if(mMaxwertExists)
                     then begin
                       RahmenXY( 1,y,81,k,2,0,0);
                       RahmenXY(31,y,41,k,0,0,0);
                       RahmenXY(42,y,51,k,0,0,0);
                       RahmenXY(52,y,60,k,0,0,0);
//                       RahmenXY(42,y,49,k,0,0,0);
//                       RahmenXY(50,y,60,k,0,0,0);
                     end else
                     begin
                       RahmenXY( 1,y,81,k,2,0,0);
                       RahmenXY(38,y,48,k,0,0,0);
                       RahmenXY(61,y,81,k,0,0,0);
                     end;//if

                     ry:=k+1;  // ganze Zeile weiterschalten
                   end; // Ende Posten musste gedruckt werden

                  if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                  then ry:=ry+1;  // Platz genug für eine Leerzeile

                  DruckErgebnis;
                  DruckUnterschrift;
               end;
           2 : begin     // Ergebnistext Ergebnis Einheit Methode
                 Anfangsteil(false);  // dieser Teil ist bei jeder Darstellung gleich
                 Kopfzeile2;          // druckt die Tabellenüberschrift
                 //ry:=y;
                 hx:=0;
                 for i:=1 to AnSatz.AnzahlWerte do
                   if Warr[i].aktiv=1   // wurde oben abgeprüft, ob gedruckt werden soll
                   then begin
                     mExportParameter := ClearResultsParameters(mExportParameterList,
                                                                PSatz,
                                                                AnSatz,
                                                                KuSatz);
                     hx:=hx+1;
                     bn:=false;   // keine neue Seite anfangen
                     if ry+mx-hx+1+LegendeYAnz>=AnalyseEndY                       //MD 22.03.2012
                       then  // es passt nicht alles auf diese Seite rauf
                         begin
                           bn:=true;
                           if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                           if (ry+1>=AnalyseEndY)                                   //MD 22.03.2012
                             then bn:=true; // mehr passt nicht auf diese Seite
                         end;
                     if bn
                       then     // Seitenwechsel ist notwendig
                         begin
                           SetSchrift(36,0,0,'');
                           PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                           PrintNewpage;
                           Anfangsteil(true);
                           Kopfzeile2;
                         end;
                     k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                     ry:=k; mk:=k;
                     SetSchrift(36,0,0,'');
                     st:=Warr[i].Para1;

                     DruckeTextfeldMehrzeilig(1,2.35,' '+st);
                     st:=Warr[i].Para2;
                     DruckeTextfeldMehrzeilig(28,1.15,st);
                     st:=Warr[i].Wert2;

                     if mMaxwertExists
                     then mXRechtsbuendig := 46
                     else mXRechtsbuendig := 51;
                     mXLinksbuendig := mXRechtsbuendig - 8;

                     if PSatz.BestGrenzen[i].Eingetragen <> 27
                     then begin
                       if (AnSatz.Teil[i].dpV>0)
                       then PrintXYR(mXRechtsbuendig,-2,st)
                       // MS 01.03.2021
                       else DruckeTextfeldEx(mXRechtsbuendig,mXLinksbuendig,Trunc(Round(ry)), 0.71,st);
                     end
                     else begin
                       if PSatz.BestGrenzen[i].dp>0
                       then PrintXYR(mXRechtsbuendig,-2,st)
                       // MS 01.03.2021
                       else DruckeTextfeldEx(mXRechtsbuendig,mXLinksbuendig,Trunc(Round(ry)), 0.71,st);
                     end;//if

                     if mMaxwertExists
                     then begin
                       mMesswertFindListe.Clear;
                       if (mMesswertListe.Find(mPI64, PSatz.ULfd, i, mMesswertFindListe))
                       then begin
                          if(mMesswertFindListe.First.MaxWert > TMesswertEx.StaticMaxWertNull)
                          then PrintXYR(54,-2, MakeFloatStr(Sprache, mMesswertFindListe.First.MaxWert));
                       end;
                     end;

                     if mMaxwertExists
                     then begin
                       PrintXYreal(57,ry,EinheitUebersetzen(Warr[i].Einheit));
                       DruckeTextfeldMehrzeilig(65,1.35,Warr[i].Meth);
                     end
                     else begin
                       PrintXYreal(54,ry,EinheitUebersetzen(Warr[i].Einheit));
                       DruckeTextfeldMehrzeilig(64,1.35,Warr[i].Meth);
                     end;

                     Hochzahl:=Warr[i].Hochzahl;

                     xmlResultsParameterParam:= EvalParaBezeichnung(Warr[i],mExportParameter);
                     xmlResultsParameterDescription:=Warr[i].Para2;
                     xmlResultsParameterMethod:=Warr[i].Meth;
                     xmlResultsParameterValue:=Trim(Warr[i].Wert2);
                     xmlResultsParameterUnits:=EinheitUebersetzenXml(Warr[i].Einheit);

                     xmlFixListeNr:=AnSatz.Teil[i].FixListeNr;
                     xmlWerListeNr:=AnSatz.Teil[i].WerListeNr;
                     xmlFixListItem:=PSatz.Messwert[i].FixListItem;

                     CreateResultsParameters(xmlResultsParameterParam,xmlResultsParameterDescription,xmlResultsParameterMethod,xmlResultsParameterValue,xmlResultsParameterUnits,xmlFixListeNr,xmlWerListeNr,xmlFixListItem,i, mXmlParameterEx, mExportParameter);
                     if MitHeristo then
                     begin
                       THeristoData.PruefeHeristoParameter(PSatz.ULfd,AnSatz.Nummer,Trim(Strip(AnSatz.Teil[i].BezeichnungD)),mHeristoFehlerListe);
                       { DONE -cHeristo : mAnHeristo.NeueZeileSatzart2('THeristoData.AnalyseNr2Heristo(AnSatz.Nummer)' }
                       mAnHeristo.NeueZeileSatzart2('',
                                                    IntToStr(THeristoData.AnalysePara2Heristo(Warr[i].Para1,TSprache(Sprache))),
                                                    Trim(Warr[i].Wert2),
                                                    GetUnterschrift(UnterschriftStl),
                                                    StrToDate(DatumStri(PSatz.Beginn.Dat)) + StrToDateTime(ZeitStri(PSatz.Beginn.Zeit)),
                                                    StrToDate(DatumStri(PSatz.Ende.Dat)) + StrToDateTime(ZeitStri(PSatz.Ende.Zeit)));
                     end;

                     if Length(Hochzahl)>0
                       then
                         begin
                           SetSchrift(20,0,0,'');
                           Printword(Hochzahl);
                           SetSchrift(36,0,0,'');
                         end;


                   if(mMaxwertExists)
                   then begin
                     RahmenXY( 1,y,81,k,2,0,0);
                     RahmenXY(25,y,39,k,0,0,0); //TTitelSpalten.tspDescription
                     RahmenXY(40,y,46,k,0,0,0); //TTitelSpalten.tspResult
                     RahmenXY(47,y,55,k,0,0,0); //TTitelSpalten.tspMaxLevel
                     RahmenXY(56,y,63,k,0,0,0); //TTitelSpalten.tspUnit
                   end else
                   begin
                     RahmenXY( 1,y,81,k,2,0,0);
                     RahmenXY(27,y,42,k,0,0,0);
                     RahmenXY(53,y,62,k,0,0,0);
                   end;

                     ry:=k+1;  // ganze Zeile weiterschalten
                 end; // Ende Posten musste gedruckt werden

                 if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                 then ry:=ry+1;  // Platz genug für eine Leerzeile

                 DruckErgebnis;
                 DruckUnterschrift;
               end;
           3 : begin     // Ergebnis Methode
                 Anfangsteil(false);  // dieser Teil ist bei jeder Darstellung gleich
                 Kopfzeile3;          // druckt die Tabellenüberschrift
                 //ry:=y;
                 hx:=0;
                 for i:=1 to AnSatz.AnzahlWerte do
                  if Warr[i].aktiv=1
                  then        // Posten muss gedruckt werden
                   begin
                     mExportParameter := ClearResultsParameters(mExportParameterList,
                                                                PSatz,
                                                                AnSatz,
                                                                KuSatz);
                     hx:=hx+1;
                     bn:=false;   // keine neue Seite anfangen
                     if ry+mx-hx+1+LegendeYAnz>=AnalyseEndY                       //MD 22.03.2012
                       then  // es passt nicht alles auf diese Seite rauf
                         begin
                           bn:=true;
                           if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                           if (ry+3>=AnalyseEndY)                                   //MD 22.03.2012
                             then bn:=true; // mehr passt nicht auf diese Seite
                         end;
                     if bn
                       then     // Seitenwechsel ist notwendig
                         begin
                           SetSchrift(36,0,0,'');
                           PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                           PrintNewpage;
                           Anfangsteil(true);
                           Kopfzeile3;
                         end;
                     k:=ValNr(Strr(ry));

                     if Round(ry)>k
                     then k:=k+1;

                     ry:=k; mk:=k;
                     SetSchrift(36,0,0,'');
                     st:=Warr[i].Para2;

                     if Length(st)=0
                     then st:=Warr[i].Para1;

                     DruckeTextfeldMehrzeilig(2,2.92,st);
                     st:=Warr[i].Wert2;

                     if PSatz.Messwert[i].Eingetragen<>2
                     then st:=st+' '+EinheitUebersetzen(Warr[i].Einheit);

                     if PSatz.BestGrenzen[i].Eingetragen <> 27
                     then begin
                       if AnSatz.Teil[i].dpV>0                                   //MD 20.03.2012
                       then begin
                          // Messwerte werden nicht aufgeteilt
                          if(mMaxwertExists)
                          then PrintXYR(51,-2,st)
                          else PrintXYR(59,-2,st)
                       end
                       else begin
                         if(mMaxwertExists)
                         then DruckeTextfeldMehrzeilig(37,1.65,st)
                         else DruckeTextfeldMehrzeilig(40,1.65,st);
                       end;
                     end
                     else begin
                        if PSatz.BestGrenzen[i].dp>0                                   //MD 20.03.2012
                        then begin
                          // Messwerte werden nicht aufgeteilt
                          if(mMaxwertExists)
                          then PrintXYR(51,-2,st)
                          else PrintXYR(59,-2,st);
                        end
                        else begin
                          if(mMaxwertExists)
                          then DruckeTextfeldMehrzeilig(37,1.65,st)
                          else DruckeTextfeldMehrzeilig(40,1.65,st);
                        end;
                     end;//if

                     if mMaxwertExists
                     then begin
                       mMesswertFindListe.Clear;
                       if (mMesswertListe.Find(mPI64, PSatz.ULfd, i, mMesswertFindListe))
                       then begin
                         if (mMesswertFindListe.First.MaxWert > TMesswertEx.StaticMaxWertNull)
                         then PrintXYR(59,-2, MakeFloatStr(Sprache,mMesswertFindListe.First.MaxWert));
                       end;
                     end;

                     DruckeTextfeldMehrzeilig(62,1.55,Warr[i].Meth);

                     Hochzahl:=Warr[i].Hochzahl;
                     xmlResultsParameterParam:= EvalParaBezeichnung(Warr[i],mExportParameter);
                     xmlResultsParameterDescription:=Warr[i].Para2;
                     xmlResultsParameterMethod:=Warr[i].Meth;
                     xmlResultsParameterValue:=Trim(Warr[i].Wert2);
                     xmlResultsParameterUnits:=EinheitUebersetzenXml(Warr[i].Einheit);

                     xmlFixListeNr:=AnSatz.Teil[i].FixListeNr;
                     xmlWerListeNr:=AnSatz.Teil[i].WerListeNr;
                     xmlFixListItem:=PSatz.Messwert[i].FixListItem;

                     CreateResultsParameters(xmlResultsParameterParam,xmlResultsParameterDescription,xmlResultsParameterMethod,xmlResultsParameterValue,xmlResultsParameterUnits,xmlFixListeNr,xmlWerListeNr,xmlFixListItem,i,mXmlParameterEx, mExportParameter);
                     if MitHeristo then
                     begin
                       THeristoData.PruefeHeristoParameter(PSatz.ULfd,AnSatz.Nummer,Trim(Strip(AnSatz.Teil[i].BezeichnungD)),mHeristoFehlerListe);
                       { DONE -cHeristo : mAnHeristo.NeueZeileSatzart2('THeristoData.AnalyseNr2Heristo(AnSatz.Nummer)' }
                       mAnHeristo.NeueZeileSatzart2('',
                                                    IntToStr(THeristoData.AnalysePara2Heristo(Warr[i].Para1,TSprache(Sprache))),
                                                    Trim(Warr[i].Wert2),
                                                    GetUnterschrift(UnterschriftStl),
                                                    StrToDate(DatumStri(PSatz.Beginn.Dat)) + StrToDateTime(ZeitStri(PSatz.Beginn.Zeit)),
                                                    StrToDate(DatumStri(PSatz.Ende.Dat)) + StrToDateTime(ZeitStri(PSatz.Ende.Zeit)));
                     end;

                     if Length(Hochzahl)>0
                       then
                         begin
                           SetSchrift(20,0,0,'');
                           Printword(Hochzahl);  // an letzten Punkt der Methode anhängen
                           SetSchrift(36,0,0,'');
                         end;

                     RahmenXY( 1,y,81,k,2,0,0);
                     if(mMaxwertExists)
                     then begin
                       RahmenXY(36,y,52,k,0,0,0); //TTitelSpalten.tspResult
                       RahmenXY(53,y,60,k,0,0,0); //TTitelSpalten.tspMaxLevel
                     end
                     else RahmenXY(39,y,60,k,0,0,0);

                     ry:=k+1;  // ganze Zeile weiterschalten, kann intern hochgezählt worden sein
                   end; // Ende Posten musste gedruckt werden
                  if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                    then ry:=ry+1;  // Platz genug für eine Leerzeile
                  DruckErgebnis;
                  DruckUnterschrift;
               end;
           4 : begin     // Pharma-Variante
                 Anfangsteil(false);  // dieser Teil ist bei jeder Darstellung gleich
                 Kopfzeile4;          // druckt die Tabellenüberschrift
                 {Len:=1;
                 for i:=1 to AnSatz.AnzahlWerte do
                   begin
                     j:=Length(Strip(Rdmk(12,AnSatz.Teil[i].dp,AnSatz.Teil[i].MinWertGelb)));
                     if j>Len then Len:=j;
                     j:=Length(Strip(Rdmk(12,AnSatz.Teil[i].dp,AnSatz.Teil[i].MaxWertGelb)));
                     if j>Len then Len:=j;
                   end;}
                 //ry:=y;
                 hx:=0;
                 for i:=1 to AnSatz.AnzahlWerte do
                  if Warr[i].aktiv=1
                  then        // Posten muss gedruckt werden
                   begin
                     mExportParameter := ClearResultsParameters(mExportParameterList,
                                                                PSatz,
                                                                AnSatz,
                                                                KuSatz);
                     hx:=hx+1;
                     bn:=false;   // keine neue Seite anfangen
                     if ry+mx-hx+1+LegendeYAnz>=AnalyseEndY                       //MD 22.03.2012
                       then  // es passt nicht alles auf diese Seite rauf
                         begin
                           bn:=true;
                           if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                           if (ry+1>=AnalyseEndY)                                   //MD 22.03.2012
                             then bn:=true; // mehr passt nicht auf diese Seite
                         end;
                     if bn
                       then     // Seitenwechsel ist notwendig
                         begin
                           SetSchrift(36,0,0,'');
                           PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                           PrintNewpage;
                           Anfangsteil(true);
                           Kopfzeile4;
                         end;
                     k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                     ry:=k; mk:=k;
                     SetSchrift(36,0,0,'');
                     st:=Warr[i].Para2;
                     if Length(st)=0 then st:=Warr[i].Para1;
                     DruckeTextfeldMehrzeilig(2,2.18,st);
                     st:=Warr[i].Wert2;
                     if PSatz.BestGrenzen[i].Eingetragen <> 27
                       then
                         if AnSatz.Teil[i].dpV>0                                      //MD 20.03.2012
                           then PrintXYR(38,-2,st)
                           else DruckeTextfeldMehrzeilig(31,0.65,st)
                       else
                         if PSatz.BestGrenzen[i].dp>0                                   //MD 20.03.2012
                           then PrintXYR(38,-2,st)
                           else DruckeTextfeldMehrzeilig(31,0.65,st);
                     PrintXYreal(41,ry,EinheitUebersetzen(Warr[i].Einheit));
                     PrintXYreal(52,ry,Warr[i].Spec1);
                     DruckeTextfeldMehrzeilig(64,1.35,Warr[i].Meth);
                     Hochzahl:=Warr[i].Hochzahl;

                     xmlResultsParameterParam:= EvalParaBezeichnung(Warr[i],mExportParameter);
                     xmlResultsParameterDescription:=Warr[i].Para2;
                     xmlResultsParameterMethod:=Warr[i].Meth;
                     xmlResultsParameterValue:=Trim(Warr[i].Wert2);
                     xmlResultsParameterUnits:=EinheitUebersetzenXml(Warr[i].Einheit);

                     xmlFixListeNr:=AnSatz.Teil[i].FixListeNr;
                     xmlWerListeNr:=AnSatz.Teil[i].WerListeNr;
                     xmlFixListItem:=PSatz.Messwert[i].FixListItem;

                     CreateResultsParameters(xmlResultsParameterParam,xmlResultsParameterDescription,xmlResultsParameterMethod,xmlResultsParameterValue,xmlResultsParameterUnits,xmlFixListeNr,xmlWerListeNr,xmlFixListItem,i,mXmlParameterEx, mExportParameter);
                     if MitHeristo then
                     begin
                       THeristoData.PruefeHeristoParameter(PSatz.ULfd,AnSatz.Nummer,Trim(Strip(AnSatz.Teil[i].BezeichnungD)),mHeristoFehlerListe);
                       { DONE -cHeristo : mAnHeristo.NeueZeileSatzart2('THeristoData.AnalyseNr2Heristo(AnSatz.Nummer)' }
                       mAnHeristo.NeueZeileSatzart2('',
                                                    IntToStr(THeristoData.AnalysePara2Heristo(Warr[i].Para1,TSprache(Sprache))),
                                                    Trim(Warr[i].Wert2),
                                                    GetUnterschrift(UnterschriftStl),
                                                    StrToDate(DatumStri(PSatz.Beginn.Dat)) + StrToDateTime(ZeitStri(PSatz.Beginn.Zeit)),
                                                    StrToDate(DatumStri(PSatz.Ende.Dat)) + StrToDateTime(ZeitStri(PSatz.Ende.Zeit)));
                     end;

                     if Length(Hochzahl)>0
                       then
                         begin
                           SetSchrift(20,0,0,'');
                           Printword(Hochzahl);
                           SetSchrift(36,0,0,'');
                         end;
                     RahmenXY( 1,y,81,k,2,0,0);
                     RahmenXY(30,y,39,k,0,0,0);
                     RahmenXY(51,y,62,k,0,0,0);
                     ry:=k+1;  // ganze Zeile weiterschalten
                   end; // Ende Posten musste gedruckt werden
                  if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                    then ry:=ry+1;  // Platz genug für eine Leerzeile
                  DruckErgebnis;
                  DruckUnterschrift;
               end;
           5 : begin     // Zusammenfassung: PB-Nummer, Parameter
                 Anfangsteil(false);  // dieser Teil ist bei jeder Darstellung gleich
                 Kopfzeile5;          // druckt die Tabellenüberschrift
                 MerkSt1:=''; MerkSt2:=''; MerkSt3:='';
                 //ry:=y;
                 hx:=0;
                 for i:=1 to MaxPruefAuftrag do
                  if (Data.PruefAuftrag[i].PBDat>0)
                  and (Data.PruefAuftrag[i].PBLfd>0)
                  and (Data.PruefAuftrag[i].Art<>AnSatz.Nummer)
                  and (Data.PruefAuftrag[i].PBDat <= MerkPBDatum)
                  and (    (Drucker.KundenIndex = Data.PruefAuftrag[i].FuerKunde)
                        or (Drucker.KundenIndex = cDruckAufAnderenKunden)
                      )
                   //MD 17.10.2012
//                  and (FuerKunde = Data.PruefAuftrag[i].FuerKunde)                   //MD 17.10.2012
                  then
    //MD 06.03.2013 Beginn
                      IF (Data.PruefAuftrag[i].Art = 11018011) or (Data.PruefAuftrag[i].Art = 13037170)
                        then //gilt nur für PA- Projekt (11018011) oder GVO- Projekt (13037170)
                          begin
                          //nix tun
                          end
                        else
                         begin
                           mExportParameter := ClearResultsParameters(mExportParameterList,
                                                                      PSatz,
                                                                      AnSatz,
                                                                      KuSatz);
                           hx:=hx+1;
                           bn:=false;   // keine neue Seite anfangen
                           if ry+mx-hx+1+LegendeYAnz>=AnalyseEndY                       //MD 22.03.2012
                             then  // es passt nicht alles auf diese Seite rauf
                               begin
                                 bn:=true;
                                 if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                                 if (ry+1>=AnalyseEndY)                                   //MD 22.03.2012
                                   then bn:=true; // mehr passt nicht auf diese Seite
                               end;
                           if bn
                             then     // Seitenwechsel ist notwendig
                               begin
                                 k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                                 ry:=k; mk:=k;
                                 RahmenXY( 1,y,81,k,2,0,0);
                                 RahmenXY(25,y,81,k,1,0,0);
                                 SetSchrift(36,0,0,'');
                                 PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                                 PrintNewpage;
                                 Anfangsteil(true);
                                 Kopfzeile5;
                               end;
                           k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                           ry:=k; mk:=k;
                           SetSchrift(36,0,0,'');
                           st:=cxPB+GetPiKey(Data.PruefAuftrag[i].PBDat,Data.PruefAuftrag[i].PBLfd);
    //MD 08.02.2013 Beginn
                           if Data.Abgeschlossen = 1 then GetARPruefung(Data.PiDat, Data.PILfd,i,HilfsPBSatz)
                                                     else GetPruefung(Data.PiDat, Data.PILfd,i,HilfsPBSatz);
                           if HilfsPBSatz.PbKorrNr>0
                             then
                               begin
                                 case HilfsPBSatz.PbKorrNr of
                                    0 : sh:='';
                                    1..26 : sh:=Chr(64+HilfsPBSatz.PbKorrNr);
                                    else sh:='';
                                 end;
                                 st:=st + sh;
                               end;
    //MD 08.02.2013 Ende
                           PrintXYreal(8,ry,st);
                           GetAnalyseart(Data.PruefAuftrag[i].Art,hAnSatz);
                           if Sprache=1
                             then st:=hAnSatz.LangtextE
                             else st:=hAnSatz.LangtextD;
                           st:=Strip(st);
                           if Length(st)=0 then st:=Strip(hAnsatz.Oberbegriff);
                           DruckeTextfeldMehrzeilig(26,4.0,st);                           //MD 22.03.2012 war 4.4
    //MD 31.01.2012 Beginn
                           if data.PruefAuftrag[i].PruefErgebnis > 1
                             then
    //MD 15.03.2012 Beginn
                               if data.PruefAuftrag[i].PruefErgebnis = 2
                                 then
                                   if Sprache =1
                                    then PrintXYreal(76,ry,'*')
                                    else PrintXYreal(76,ry,'*')
    //MD 15.03.2012 Ende
                                 else
                                   if Sprache =1
                                    then PrintXYreal(76,ry,'failed')
                                    else PrintXYreal(76,ry,'n. i. O.')
                            else
                                   if Sprache =1
                                    then PrintXYreal(76,ry,'passed')
                                    else PrintXYreal(76,ry,'i. O.');
    //MD 31.01.2012 Ende

                           xmlResultsParameterParam:= EvalParaBezeichnung(Warr[i],mExportParameter);
                           xmlResultsParameterDescription:=Warr[i].Para2;
                           xmlResultsParameterMethod:=Warr[i].Meth;
                           xmlResultsParameterValue:=Trim(Warr[i].Wert2);
                           xmlResultsParameterUnits:=EinheitUebersetzenXml(Warr[i].Einheit);

                           xmlFixListeNr:=AnSatz.Teil[i].FixListeNr;
                           xmlWerListeNr:=AnSatz.Teil[i].WerListeNr;
                           xmlFixListItem:=PSatz.Messwert[i].FixListItem;

                           CreateResultsParameters(xmlResultsParameterParam,xmlResultsParameterDescription,xmlResultsParameterMethod,xmlResultsParameterValue,xmlResultsParameterUnits,xmlFixListeNr,xmlWerListeNr,xmlFixListItem,i,mXmlParameterEx, mExportParameter);
                           if MitHeristo then
                           begin
                             THeristoData.PruefeHeristoParameter(PSatz.ULfd,AnSatz.Nummer,Trim(Strip(AnSatz.Teil[i].BezeichnungD)),mHeristoFehlerListe);
                             { DONE -cHeristo : mAnHeristo.NeueZeileSatzart2('THeristoData.AnalyseNr2Heristo(AnSatz.Nummer)' }
                             mAnHeristo.NeueZeileSatzart2('',
                                                          IntToStr(THeristoData.AnalysePara2Heristo(Warr[i].Para1,TSprache(Sprache))),
                                                          Trim(Warr[i].Wert2),
                                                          GetUnterschrift(UnterschriftStl),
                                                          StrToDate(DatumStri(PSatz.Beginn.Dat)) + StrToDateTime(ZeitStri(PSatz.Beginn.Zeit)),
                                                          StrToDate(DatumStri(PSatz.Ende.Dat)) + StrToDateTime(ZeitStri(PSatz.Ende.Zeit)));
                           end;

                           RahmenXY( 1,y,81,k,2,0,0);
                           RahmenXY(25,y,81,k,1,0,0);
                           RahmenXY(75,y,81,k,1,0,0);                                                //MD 31.01.2012
                           ry:=k+1;  // ganze Zeile weiterschalten
                         end; // Ende Posten musste gedruckt werden
    //MD 06.03.2013 Ende
                 if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                   then ry:=ry+1;  // Platz genug für eine Leerzeile
                 DruckErgebnis;
                 DruckUnterschrift;
               end;
           6 : begin     // Ergebnistext Ergebnis Methode  (Polle3)
                 Anfangsteil(false);  // dieser Teil ist bei jeder Darstellung gleich
                 Kopfzeile6;          // druckt die Tabellenüberschrift
                 //ry:=y;
                 hx:=0;
                 for i:=1 to AnSatz.AnzahlWerte do
                  if Warr[i].aktiv=1   // wurde oben abgeprüft, ob gedruckt werden soll
                  then
                   begin
                     mExportParameter := ClearResultsParameters(mExportParameterList,
                                                                PSatz,
                                                                AnSatz,
                                                                KuSatz);
                     hx:=hx+1;
                     bn:=false;   // keine neue Seite anfangen
                     if ry+mx-hx+LegendeYAnz>=AnalyseEndY                         //MD 22.03.2012
                       then  // es passt nicht alles auf diese Seite rauf
                         begin
                           bn:=true;
                           if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                           if (ry+1>=AnalyseEndY)                                   //MD 22.03.2012
                             then bn:=true; // mehr passt nicht auf diese Seite
                         end;

                     if bn
                     then     // Seitenwechsel ist notwendig
                     begin
                       SetSchrift(36,0,0,'');
                       PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                       PrintNewpage;
                       Anfangsteil(true);
                       Kopfzeile6;
                     end;

                     k:=ValNr(Strr(ry));

                     if Round(ry)>k
                     then k:=k+1;

                     ry:=k; mk:=k;

                     if (Length(Warr[i].Para2)=0) and (Length(Warr[i].Einheit)=0)
                     then begin
                       Warr[i].Para2:=Warr[i].Wert2;
                       Warr[i].Wert2:='';
                     end; // nach vorne ziehen

                     SetSchrift(36,0,0,'');
                     st:=Warr[i].Para1;
                     DruckeTextfeldMehrzeilig(2,1.6,st);                            //MD 17.10.2012

                     st:=Warr[i].Para2;
                     DruckeTextfeldMehrzeilig(23,2.4,st);                           //MD 17.10.2012
                     st:=Warr[i].Wert2;

                     if Length(Strip(Warr[i].Einheit))>0
                     then st:=st+' '+Strip(EinheitUebersetzen(Warr[i].Einheit));

                     if(mMaxwertExists)
                     then begin
                       DruckeTextfeldMehrzeilig(44,0.82,Strip(st));            //MD 17.10.2012

                       mMesswertFindListe.Clear;
                       if (mMesswertListe.Find(mPI64, PSatz.ULfd, i, mMesswertFindListe))
                       then begin
                         if(mMesswertFindListe.First.MaxWert > TMesswertEx.StaticMaxWertNull)
                         then PrintXYR(61,-2, MakeFloatStr(Sprache,mMesswertFindListe.First.MaxWert));
                       end;
                     end
                     else DruckeTextfeldMehrzeilig(54,0.82,Strip(st));            //MD 17.10.2012

                     DruckeTextfeldMehrzeilig(64,1.55,Warr[i].Meth);                //MD 17.10.2012
                     Hochzahl:=Warr[i].Hochzahl;

                     xmlResultsParameterParam:= EvalParaBezeichnung(Warr[i],mExportParameter);
                     xmlResultsParameterDescription:=Warr[i].Para2;
                     xmlResultsParameterMethod:=Warr[i].Meth;
                     xmlResultsParameterValue:=Trim(Warr[i].Wert2);
                     xmlResultsParameterUnits:=EinheitUebersetzenXml(Warr[i].Einheit);

                     xmlFixListeNr:=AnSatz.Teil[i].FixListeNr;
                     xmlWerListeNr:=AnSatz.Teil[i].WerListeNr;
                     xmlFixListItem:=PSatz.Messwert[i].FixListItem;

                     CreateResultsParameters(xmlResultsParameterParam,xmlResultsParameterDescription,xmlResultsParameterMethod,xmlResultsParameterValue,xmlResultsParameterUnits,xmlFixListeNr,xmlWerListeNr,xmlFixListItem,i,mXmlParameterEx, mExportParameter);
                     if MitHeristo then
                     begin
                       THeristoData.PruefeHeristoParameter(PSatz.ULfd,AnSatz.Nummer,Trim(Strip(AnSatz.Teil[i].BezeichnungD)),mHeristoFehlerListe);
                       { DONE -cHeristo : mAnHeristo.NeueZeileSatzart2('THeristoData.AnalyseNr2Heristo(AnSatz.Nummer)' }
                       mAnHeristo.NeueZeileSatzart2('',
                                                    IntToStr(THeristoData.AnalysePara2Heristo(Warr[i].Para1,TSprache(Sprache))),
                                                    Trim(Warr[i].Wert2),
                                                    GetUnterschrift(UnterschriftStl),
                                                    StrToDate(DatumStri(PSatz.Beginn.Dat)) + StrToDateTime(ZeitStri(PSatz.Beginn.Zeit)),
                                                    StrToDate(DatumStri(PSatz.Ende.Dat)) + StrToDateTime(ZeitStri(PSatz.Ende.Zeit)));
                     end;

                     if Length(Hochzahl)>0
                       then
                         begin
                           SetSchrift(20,0,0,'');
                           Printword(Hochzahl);
                           SetSchrift(36,0,0,'');
                         end;

                     RahmenXY( 1,y,81,k,2,0,0);

                     if(mMaxwertExists)
                     then begin
                       RahmenXY(22,y,42,k,0,0,0); //TTitelSpalten.tspDescription
                       RahmenXY(22,y,53,k,0,0,0); //TTitelSpalten.tspResult
                       RahmenXY(22,y,62,k,0,0,0); //TTitelSpalten.tspMaxLevel
                     end
                     else begin
                       RahmenXY(22,y,52,k,0,0,0);  // 27 - 20
                       RahmenXY(22,y,63,k,0,0,0);  // 62 - 66
                     end;//if

                     ry:=k+1;  // ganze Zeile weiterschalten
                   end; // Ende Posten musste gedruckt werden

                  if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                  then ry:=ry+1;  // Platz genug für eine Leerzeile

                  DruckErgebnis;
                  DruckUnterschrift;
               end;
            end;
          end; // else
          PrintNewpage;
          // MS: 28.01.2019
          // An dieser Stelle befinden wir uns in einer For-Schleife für die Sprachen.
          // Der Wert mAktuelleSeite wird, nachdem diese Schleife beendet ist,
          // auf den VAR-Parameter aAktuelleSeite addiert.
          mAktuelleSeite := Drucker.AktuelleSeitenAnzahl;
          if (PSatz.POA > 0)
          then begin
            // Parameter für die Pollenanalyse setzen, damit diese auch, wenn mehrere PB
            // gedruckt werden, direkt nach dem relevanten PB gedruckt wird.
            if(PSatz.ULfd = 1)
            then Drucker.POA_Liste.AddPara(PSatz.POA,Math.Max(1, mMerkSeite + mAktuelleSeite ),mSprachenListePB[mSprachIndex])
            else Drucker.POA_Liste.AddPara(PSatz.POA,Math.Max(2, mMerkSeite + mAktuelleSeite ),mSprachenListePB[mSprachIndex]);
          end;
          //
        end;//with

        { DONE : Heristo-Aktion hier einbauen }
        if MitHeristo then
        begin
          if mHeristoFehlerListe.Count > 0 then
          begin
            LadisMessage(mHeristoFehlerListe.Text);
            exit;
          end;

          mAnHeristo.SetHeader();
          for x := 0 to Screen.FormCount-1 do
          begin
            // Es muss gewartet werden bis die Nachricht verarbeitet worden ist.
            // Daher SendMessage verwenden!
            // MS 13.06.2019
            // Das Ziel von SendMessage ist "probe2.pas", denn dort läuft die Schleife,
            // die die Routine, in der wir uns hier befinden, aufruft.
            // Die Empfangs-Methode in "probe2.pas" sammelt die Daten.
            // Nach Durchlauf, der oben erwähnten Schleife, werden die gesammelten
            // Daten mit dem Status "nicht_versendet" in die SQL-DB geschrieben.
            // Der eigentliche Versand erfolgt später.
            SendMessage(Screen.Forms[x].Handle,cOnHeristo_DataSent,Integer(mAnHeristo),ValI(GetPiKey(PSatz.PIDat,PSatz.PILfd)));
          end;
        end; // if -> Heristo

        for I := 0 to mExportParameterList.Count - 1
        do begin
          mExportParameter := TExportParameter(mExportParameterList[i]);
          mExportParameter.PI := mPi64;
          mExportParameter.PB := mPB64;
          mExportParameter.PA := PSatz.PaNr;
          mExportParameter.PbDatum := TConvertDatum.StaticIntDateToDateTimeStr(PSatz.PbDat, TConvertDatum.TFormatLand.USA);
          mExportParameter.AnalysisStart := DatumStri(PSatz.Beginn.Dat)+' '+ZeitStri(PSatz.Beginn.Zeit);
          mExportParameter.AnalysisEnd := DatumStri(PSatz.Ende.Dat)+' '+ZeitStri(PSatz.Ende.Zeit);
          mExportParameter.ClientOrder := Strip(PSatz.KundenAuftrag);
          mExportParameter.GesamtErgebnis := PSatz.GesamtErgebnis;
          mExportParameter.Produkt := Strip(Data.Produkt);
          mExportParameter.Anzahl := Strip(Data.Anzahl);
          mExportParameter.LotNumber := Trim(Strip(Data.Charge1)+' '+Strip(Data.Charge2)+' '+Strip(Data.Charge3));
          mExportParameter.KundeNr := KuSatz.Nummer;
          mExportParameter.KundeName := Strip(KuSatz.Firma);
          mExportParameter.Analyse := IntToStr(AnSatz.Nummer);
          mExportParameter.AnalysisDescripton := Strip(AnSatz.Oberbegriff);
        end;//for

        mHoneytraceExportParameterList.AddRange(mExportParameterList);
        mCsvExportParameterList.AddRange(mExportParameterList);
        mPolleCsvExportParameterList.AddRange(mExportParameterList);
        mExportParameterList.Clear;

        if((mPolleCSV)
        and(mPolleCsvExportParameterList.Count > 0))
        then SendMessage(Screen.Forms[x].Handle, cPolleCsvExport,Integer(mPolleCsvExportParameterList), Kusatz.Nummer);

        if (mHoneytraceExport in [TExportKategorie.EineDateiProPB,TExportKategorie.AllePBinEineDatei])
        and (mHoneytraceExportParameterList.Count > 0)
        then begin
          if (mHoneytraceExport = TExportKategorie.EineDateiProPB)
          then begin
            TExportHoneytrace.StaticDoExport(mHoneytraceExportParameterList,
                                             TExportKategorie.EineDateiProPB);
            mHoneytraceExportParameterList.Clear;
          end
          else begin
            for x := 0 to Screen.FormCount-1
            do begin
              // Es muss gewartet werden, bis die Nachricht verarbeitet worden ist.
              // Daher SendMessage verwenden!
              // MS 05.06.2024
              // Das Ziel von SendMessage ist "probe2.pas", denn dort läuft die Schleife,
              // die die Routine, in der wir uns hier befinden, aufruft.
              // Die Empfangs-Methode in "probe2.pas" sammelt die Daten.
              SendMessage(Screen.Forms[x].Handle, cHoneytraceExport,Integer(mHoneytraceExportParameterList), Kusatz.Nummer);
            end;
          end;//if
        end;//if


        if (mCsvExport in [TExportKategorie.EineDateiProPB,TExportKategorie.AllePBinEineDatei])
        and (mCsvExportParameterList.Count > 0)
        then begin

          if (mCsvExport = TExportKategorie.EineDateiProPB)
          then begin
            TExportPbCSV.StaticDoExport(mCsvExportParameterList,
                                        TExportKategorie.EineDateiProPB);
            mCsvExportParameterList.Clear;
          end
          else begin
            for x := 0 to Screen.FormCount-1
            do begin
              // Es muss gewartet werden, bis die Nachricht verarbeitet worden ist.
              // Daher SendMessage verwenden!
              // MS 10.03.2020
              // Das Ziel von SendMessage ist "probe2.pas", denn dort läuft die Schleife,
              // die die Routine, in der wir uns hier befinden, aufruft.
              // Die Empfangs-Methode in "probe2.pas" sammelt die Daten.
              SendMessage(Screen.Forms[x].Handle, cCsvExport,Integer(mCsvExportParameterList), Kusatz.Nummer);
            end;
          end;//if
        end;//if

        if MitNevis
        then begin
          mNevisPara.Values[TNevisConst.Interpretation] := Trim(ErgebnisStl.Text);
          CopyWarrParaToParaList(mNevisPara.Objects[mNevisPara.IndexOf(TNevisConst.ParameterBez)] as TStringlistEx);
          for x := 0 to Screen.FormCount-1
          do begin
            // Es muss gewartet werden, bis die Nachricht verarbeitet worden ist.
            // Daher SendMessage verwenden!
            // MS 10.03.2020
            // Das Ziel von SendMessage ist "probe2.pas", denn dort läuft die Schleife,
            // die die Routine, in der wir uns hier befinden, aufruft.
            // Die Empfangs-Methode in "probe2.pas" sammelt die Daten.
            SendMessage(Screen.Forms[x].Handle, cOnExportForNevisExcel,Integer(mNevisPara),0);
          end;
        end; // if -> Nevis

        if xmlPrint then
        begin
          //KAF 18.06.2015 Path to xml-file.
          xmlPath:=NormDirVz;
          xmlPathNachKunde := NormDirVz;
          xmlPathEx:=NormDirVz;
          xmlPathNachKundeEx := '';

          if SysUtils.DirectoryExists(xmlPath) then
          begin
            xmlPath:=xmlPath+'XMLS';
            if not SysUtils.DirectoryExists(xmlPath) then CreateDir(xmlPath);

            xmlPath:=xmlPath+'\PB';
            if not SysUtils.DirectoryExists(xmlPath) then CreateDir(xmlPath);

            xmlPath:=xmlPath+'\'+Copy(xmlDate, 7, 4);
            if not SysUtils.DirectoryExists(xmlPath) then CreateDir(xmlPath);

            xmlPath:=xmlPath+'\'+Copy(xmlDate, 4, 2);
            if not SysUtils.DirectoryExists(xmlPath) then CreateDir(xmlPath);

            xmlPath:=xmlPath+'\'+Copy(xmlDate, 1, 2);
            if not SysUtils.DirectoryExists(xmlPath) then CreateDir(xmlPath);

            if (ForcedKunde = 0) then
            begin
              xmlPathEx := xmlPath+'\K'+xmlClientId + '_PI' + xmlPiNumber + '.xml';
              xmlPath := xmlPath+'\K'+xmlClientId+'_PB'+xmlPbId+'.xml';
            end
            else
            begin
              xmlPathEx := xmlPath+'\K'+stri(ForcedKunde) + '_PI' + xmlPiNumber + '.xml';
              xmlPath := xmlPath+'\K'+stri(ForcedKunde)+'_PB'+xmlPbId+'.xml';         //XF 20.03.2017
            end;
            //
            // Nach Kunde...
            xmlPathNachKunde := xmlPathNachKunde + 'XMLS';
            if not SysUtils.DirectoryExists(xmlPathNachKunde) then CreateDir(xmlPathNachKunde);

            xmlPathNachKunde := xmlPathNachKunde + '\NACH_KUNDEN';
            if not SysUtils.DirectoryExists(xmlPathNachKunde) then CreateDir(xmlPathNachKunde);

            if (ForcedKunde = 0) then
            begin
              xmlPathNachKunde := xmlPathNachKunde + '\K' + xmlClientId;
            end
            else
            begin
              xmlPathNachKunde := xmlPathNachKunde + '\K' + stri(ForcedKunde);
            end;

            if not SysUtils.DirectoryExists(xmlPathNachKunde) then CreateDir(xmlPathNachKunde);

            if mPB_perFTP then
            begin
              // Wenn der Kunde seine PB per FTP bekommt.
              // Wird oben gesetzt.
              xmlPathEx := NormDirVz;
              if SysUtils.DirectoryExists(xmlPathEx) then
              begin
                xmlPathEx := xmlPathEx + cFTP_TransferOrdner;
                if (ForcedKunde = 0) then
                  xmlPathEx := xmlPathEx + '\K'+xmlClientId
                else
                  xmlPathEx := xmlPathEx + '\K'+stri(ForcedKunde);
                Sysutils.forcedirectories(xmlPathEx);
                xmlPathEx := xmlPathEx +'\PI'+xmlPiNumber+'_'+FormatDateTime('YYYDDMM_hhmmss',now)+'.xml'
              end;
            end;

            if (ForcedKunde = 0) then
            begin
              xmlPathNachKundeEx := xmlPathNachKunde +'\K'+ xmlClientId +'_PI' + xmlPiNumber+'.xml';
              xmlPathNachKunde := xmlPathNachKunde +'\K'+xmlClientId+'_PI'+xmlPiNumber+'_PB'+xmlPbId+'.xml';
            end
            else
            begin
              xmlPathNachKundeEx := xmlPathNachKunde +'\K'+stri(ForcedKunde)+'_PI'+xmlPiNumber+'.xml';
              xmlPathNachKunde := xmlPathNachKunde +'\K'+stri(ForcedKunde)+'_PI'+xmlPiNumber+'_PB'+xmlPbId+'.xml';
            end;
            //
          end;

          xmlInterpretation:='';
          for i:=0 to ErgebnisStl.Count-1 do
          begin
            xmlInterpretation:=xmlInterpretation+ErgebnisStl[i]+' ';
          end;

          Xml:=TXMLDocument.Create(nil);
          Xml.Active:=True;
          Xml.Options:= Xml.Options + [doNodeAutoIndent];//!

          if mPBproPI_XML_Sammeln then
          begin
            // Sollen die XML-Daten per FTP versendet werden?
            if mPB_perFTP  then
            begin
              // Sind die XML-Daten schon in der Versandliste?
              if not TFTP_Data.PruefenEx(xmlPbId, IntToStr(mPbKorrNr) ,TFTP_Data.TKategorie.Pruefbericht, mFTP_PruefResult)then
              begin
                // MS 08.03.2019
                // Die XML-Daten sind schon in der Versandliste und werden später geprüft.
                // (siehe TProbeEin.EntfernePIausVersandDaten)
                Send_FTP_PruefItem(mFTP_PruefResult);
              end;
            end;//if

            mSammelPB.Clear;
            mSammelPB.Values['PI'] := xmlPiNumber;
            mSammelPB.Values['Produkt'] := xmlPiNumberProduct;
            mSammelPB.Values['Description1'] := Trim(xmlPiNumberDescription1);
            mSammelPB.Values['Description2'] := '';
            mSammelPB.Values['RcvDatum'] := DateFormat(xmlPiNumberReceivedData);
            mSammelPB.Values['RcvVia'] := xmlPiNumberReceivedVia;
            mSammelPB.Values['RcvTemperatur'] := xmlPiNumberReceivedTemperature;
            mSammelPB.Values['RcvStored'] := '';
            mSammelPB.Values['RcvPackaging'] := xmlPiNumberReceivedPackaging;
            mSammelPB.Values['RcvQuantity'] := xmlPiNumberReceivedQuantity;
            mSammelPB.Values['RcvSeal'] := xmlPiNumberReceivedSeal;
            mSammelPB.Values['KundeNr'] := xmlClientId;
            mSammelPB.Values['Name'] := xmlClientName;
            mSammelPB.Values['Adresse1'] := xmlClientAddress1;
            mSammelPB.Values['Adresse2'] := xmlClientAddress2;
            mSammelPB.Values['Strasse'] := xmlClientStreet;
            mSammelPB.Values['Plz'] := xmlClientPostalCode;
            mSammelPB.Values['Stadt'] := xmlClientCity;;
            mSammelPB.Values['Email'] := xmlClientEmail;
            mSammelPB.Values['Fax'] := xmlClientFax;
            mSammelPB.Values['FTP_Versand'] :=  BoolToStr(mPB_perFTP, true);
            mSammelPB.Values['PB_ID'] := mPbNrMitVersion;// xmlPbId;
            mSammelPB.Values['KorrNr'] := IntToStr(mPbKorrNr);
            mSammelPB.Values['PB_Datum'] := DateFormat(xmlDate);
            mSammelPB.Values['Nummer'] := Copy(xmlPbId, Length(xmlPbId)-4+1, 4);
            mSammelPB.Values['PA_Nummer'] := xmlPaNumber;
            mSammelPB.Values['ClientOrder'] := xmlClientOrder;
            mXmlParameterSendEx := TStringlist.Create;
            mXmlParameterSendEx.AddStrings(mXmlParameterEx);
            mSammelPB.AddObject('ResultsParameter',mXmlParameterSendEx);
            xmlInterpretation := StringReplace(xmlInterpretation, '[[[', '<', [rfReplaceAll, rfIgnoreCase]);
            xmlInterpretation := StringReplace(xmlInterpretation, ']]]', '>', [rfReplaceAll, rfIgnoreCase]);
            xmlInterpretation := StringReplace(xmlInterpretation, #13#10, '', [rfReplaceAll, rfIgnoreCase]);
            mSammelPB.Values['Interpretation'] := Trim(xmlInterpretation);
            mSammelPB.Values['Scientist'] := '';
            if (UnterschriftStl<>nil) and (UnterschriftStl.Count>0) then
            begin
              mSammelPB.Values['Scientist'] := UnterschriftStl[0];
            end;
            mSammelPB.Values['XmlPath'] := xmlPathEx;
            if mPB_perFTP then
              mSammelPB.Values['XmlPathKunde'] := ''
            else
              mSammelPB.Values['XmlPathKunde'] := xmlPathNachKundeEx;
            mSammelPB.Values['AnalyseID'] := Copy(xmlAnalysisId, 2, length(xmlAnalysisId)-2);
            mSammelPB.Values['AnalyseLangID'] := xmlAnalysisId;
            mSammelPB.Values['AnalyseBeschreibung'] := xmlAnalysisDescription;
            mSammelPB.Values['AnalyseKurzText'] := xmlAnalysisKurzText;
            mSammelPB.Values['AnalyseStart'] := DateFormat(xmlAnalysisStart);
            mSammelPB.Values['AnalyseEnde'] := DateFormat(xmlAnalysisEnd);
            for x := 0 to Screen.FormCount-1
              // Es muss gewartet werden bis die Nachricht verarbeitet worden ist.
              // Daher SendMessage verwenden!
              // MS 08.03.2019
              // Das Ziel von SendMessage ist "probe2.pas", denn dort läuft die Schleife,
              // die die Routine, in der wir uns hier befinden, aufruft.
              // Die Empfangs-Methode in "probe2.pas" sammelt die Daten.
              // Nach Durchlauf, der oben erwähnten Schleife, werden die gesammelten
              // Daten mit dem Status "nicht_versendet" in die SQL-DB geschrieben.
              // Der eigentliche Versand erfolgt später.
              // Siehe in probe2.pas -> FPI_XML_Data.ErstelleXML02
            do SendMessage(Screen.Forms[x].Handle,cOnPB_DataSent,Integer(mSammelPB),Integer(PChar(xmlPiNumber)));
          end
          else
          begin
            with Xml do
            begin
              // Create root node.
              with AddChild ('INTERTEKBREMEN_PB')
                do
                begin
                  Attributes['ID']:= mPbNrMitVersion; //xmlPbId;
                  ChildValues ['DATE']:=DateFormat(xmlDate);
                  ChildValues ['NUMBER']:=Copy(xmlPbId, Length(xmlPbId)-4+1, 4);
                  ChildValues ['PANUMBER']:=xmlPaNumber;
                  ChildValues ['CLIENTORDER']:=xmlClientOrder;
                  with AddChild ('CLIENT') do
                  begin
                    Attributes['ID']:= xmlClientId;
                    ChildValues ['NAME']:=xmlClientName;
                    ChildValues ['ADDRESS1']:=xmlClientAddress1;
                    ChildValues ['ADDRESS2']:=xmlClientAddress2;
                    ChildValues ['STREET']:=xmlClientStreet;
                    ChildValues ['POSTALCODE']:=xmlClientPostalCode;
                    ChildValues ['CITY']:=xmlClientCity;
                    ChildValues ['EMAIL']:=xmlClientEmail;
                    ChildValues ['FAX']:=xmlClientFax;
                  end;
                  with AddChild ('PINUMBER') do
                  begin
                    Attributes['ID']:= xmlPiNumber;
                    ChildValues ['PRODUCT']:=xmlPiNumberProduct;

                    // Lot value.

                    xmlTemp := '';
                    regEx := TPerlRegEx.Create;
                    regEx.RegEx := '(\W|^)(lot\W[^/]+)/?';
                    // MS: 08.11.0218
                    // Laut Herrn Frigoler die neuen Texte (xmlPiNumberDescription3 und xmlPiNumberDescription4)
                    // einfach dranhängen.
                    regEx.Subject := AnsiLowerCase(xmlPiNumberDescription1) + ' ' + AnsiLowerCase(xmlPiNumberDescription2
                                                   + ' ' + xmlPiNumberDescription3 + ' ' + xmlPiNumberDescription4);
                    //AnsiReplaceStr(,,)
                    if regEx.Match then xmlTemp := regEx.Groups[2];
                    if length(Trim(xmlTemp)) > 0 then
                    begin
                      //xmlPiNumberDescription1 := StringReplace(xmlPiNumberDescription1, xmlTemp, '', [rfReplaceAll, rfIgnoreCase]);
                    // MS: 08.11.0218
                    // Laut Herrn Frigoler die neuen Texte (xmlPiNumberDescription3 und xmlPiNumberDescription4)
                    // einfach dranhängen.
                      xmlPiNumberDescription1 := xmlPiNumberDescription1 + ' ' + xmlPiNumberDescription2
                                                 + ' ' + xmlPiNumberDescription3 + ' ' + xmlPiNumberDescription4;
                      //xmlPiNumberDescription2 := xmlTemp;
                    end;
                    // MS: 11.12.0218
                    // Laut Xavier keine Daten für xmlPiNumberDescription2
                    xmlPiNumberDescription2 := '';
                    // --> Sometimes there is LOT at Descr. #2
                    haystack := AnsiLowerCase(xmlPiNumberDescription2);
                    haystack := AnsiReplaceStr(haystack, 'lot no.:', '');
                    haystack := AnsiReplaceStr(haystack, 'lot no.', '');
                    haystack := AnsiReplaceStr(haystack, 'lot-nr.', '');
                    haystack := AnsiReplaceStr(haystack, 'lot:', '');
                    haystack := AnsiReplaceStr(haystack, 'lot ', '');
                    haystack := AnsiReplaceStr(haystack, 'lot', '');
                    { DONE : ChildValues ['DESCRIPTION1']:=Trim(xmlPiNumberDescription1); }
                    ChildValues ['DESCRIPTION1']:=Trim(xmlPiNumberDescription1);
                    //ChildValues ['DESCRIPTION2']:=Trim(xmlPiNumberDescription2);
                    { DONE : ChildValues ['DESCRIPTION2']:=Trim(haystack); }
                    // MS: 11.12.0218
                    // Laut Xavier keine Daten für xmlPiNumberDescription2
                    //ChildValues ['DESCRIPTION2']:=Trim(haystack);
                    ChildValues ['DESCRIPTION2']:= '';
                    with AddChild ('RECEIVED') do
                    begin
                      ChildValues ['DATE']:=DateFormat(xmlPiNumberReceivedData);
                      ChildValues ['VIA']:=xmlPiNumberReceivedVia;
                      ChildValues ['TEMPERATURE']:=xmlPiNumberReceivedTemperature;
                      ChildValues ['STORED']:='';
                      ChildValues ['PACKAGING']:=xmlPiNumberReceivedPackaging;
                      ChildValues ['QUANTITY']:=xmlPiNumberReceivedQuantity;
                      ChildValues ['SEAL']:=xmlPiNumberReceivedSeal;
                    end;
                  end;
                  with AddChild ('ANALYSIS') do
                  begin
                    //Attributes['ID']:=xmlAnalysisId;
                    Attributes['ID']:=Copy(xmlAnalysisId, 2, length(xmlAnalysisId)-2);
                    ChildValues ['DESCRIPTION']:=xmlAnalysisDescription;
                    ChildValues ['START']:=DateFormat(xmlAnalysisStart);
                    ChildValues ['END']:=DateFormat(xmlAnalysisEnd);
                  end;
                  ChildValues ['RESULTS']:=xmlResultsParameter;
                  ChildValues ['INTERPRETATION']:=Trim(xmlInterpretation);
                  if UnterschriftStl<>nil then
                  begin
                    if UnterschriftStl.Count>0  then ChildValues ['SCIENTIST']:=UnterschriftStl[0];
                  end;
                end;
            end;

            if length(xmlPath)<>length(NormDirVz) then
            begin
              f := TStringList.Create;
              try
               xmlTemp:='<?xml version="1.0" encoding="ISO-8859-1"?>'+#13#10+Xml.XML.Text;
               f.Text:=xmlTemp;
               f.Text:=StringReplace(f.Text, '[[[', '<', [rfReplaceAll, rfIgnoreCase]);
               f.Text:=StringReplace(f.Text, ']]]', '>', [rfReplaceAll, rfIgnoreCase]);
               // Sollen die XML-Daten per FTP versendet werden?
               if mPB_perFTP
               then begin
                 // Daten werden per FTP versendet.
                 // Sind die XML-Daten schon in der Versandliste? (Nur einmal versenden!)
                 if not TFTP_Data.PruefenEx(xmlPbId, IntToStr(mPbKorrNr) ,TFTP_Data.TKategorie.Pruefbericht, mFTP_PruefResult)
                 // Die XML-Daten sind schon in der Versandliste.
                 then Send_FTP_PruefItem(mFTP_PruefResult)
                 else begin
                   // MS 08.03.2019
                   // Daten für den Versand vorbereiten.
                   mFTP_PruefResult.Clear;
                   mPB_Nummer.Clear;
                   mPB_NummerDtl := TStringList.Create;
                   mPB_NummerDtl.Values['AnalyseNr'] := xmlAnalysisId;
                   mPB_NummerDtl.Values['AnalyseText'] := xmlAnalysisKurzText;
                   mPB_NummerDtl.Values['KorrNr'] := IntToStr(mPbKorrNr);
                   mPB_Nummer.AddObject(xmlPbId,mPB_NummerDtl);
                   // MS 08.03.2019
                   // Da an dieser Stelle klar ist, dass der Kunde die Prüfberichte
                   // einzeln per FTP erhalten möchte, werden die Daten sofort in die SQL-DB
                   // mit dem Status "nicht_versendet" geschrieben.
                   // Der eigentliche Versand erfolgt später.
                   TFTP_Data.InVersandListeEx(ValI(xmlClientId), ExtractFileName(xmlPathEx), TFTP_Data.TKategorie.Pruefbericht, f, mPB_Nummer, mFTP_PruefResult);
                 end;
               end
               else begin
                  // Daten werden nicht per FTP versendet.
                 f.SaveToFile(xmlPath);
                 //
                 // XF 25.04.2017 -- Nach Kunde auch speichern...
                 if length(xmlPathNachKunde)<>length(NormDirVz)
                 then f.SaveToFile(xmlPathNachKunde);
               end; //if
               //
              finally
                 f.Free;
              end;
            end;
          end;
        end;
      end;//for
      Inc(aAktuelleSeite, mAktuelleSeite);
    except
      on E : ExcHeristo do
      begin
        LadisMessage(E.Message);
      end
      else
        raise;
    end;
  finally
    if Assigned(mSprachenListePB) then
      FreeAndNil(mSprachenListePB);

    if Assigned(MethodenStl) then
      FreeAndNil(MethodenStl);

    if Assigned(ErgebnisStl) then
      FreeAndNil(ErgebnisStl);

    if Assigned(LegendeStl) then
      FreeAndNil(LegendeStl);

    if Assigned(UnterschriftStl) then
      FreeAndNil(UnterschriftStl);

    if Assigned(PollenStl) then
      FreeAndNil(PollenStl);

    if Assigned(VerfahrenStl) then
      VerfahrenStl.Free;

    if Assigned(mHeristoFehlerListe) then
      mHeristoFehlerListe.Free;

    if Assigned(mMesswertExDB) then
      mMesswertExDB.Free;

    if Assigned(mMesswertListe) then
      mMesswertListe.Free;

    if Assigned(mMesswertFindListe) then
      mMesswertFindListe.Free;

    if Assigned(mNevisPara) then
      mNevisPara.Free;

    if Assigned(mExportParameterList) then
      mExportParameterList.Free;

    if Assigned(mCsvExportParameterList)
    then mCsvExportParameterList.Free;

    if Assigned(mHoneytraceExportParameterList)
    then mHoneytraceExportParameterList.Free;

    if Assigned(mPolleCsvExportParameterList)
    then mPolleCsvExportParameterList.Free;

    if Assigned(mSammelPB) then
    begin
      for i := 0 to mSammelPB.Count-1 do
      begin
        if Assigned(mSammelPB.Objects[i]) then
          mSammelPB.Objects[i].Free;
      end;
      mSammelPB.Free;
    end;

    if Assigned(mPB_Nummer) then
    begin
      for i := 0 to mPB_Nummer.Count-1 do
      begin
        if Assigned(mPB_Nummer.Objects[i]) then
          mPB_Nummer.Objects[i].Free;
      end;
      mPB_Nummer.Free;
    end;

    if Assigned(mFTP_PruefResult) then
      mFTP_PruefResult.Free;

    if Assigned(mXmlParameterEx) then
    begin
      for i := 0 to mXmlParameterEx.Count-1 do
      begin
        if Assigned(mXmlParameterEx.Objects[i]) then
          mXmlParameterEx.Objects[i].Free;
      end;
      mXmlParameterEx.Free;
    end;

    mZusatzInfoC13.Free;
    mZusatzInfoStd.Free;
  end;
end;

procedure DruckePruefBericht(MitLogo,AiFlag:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             aEinBerichtWennMehrsprachig : Boolean;             // MS 26.03.2018 Ende
                             aSprachen : TStrings;                               // MS 27.03.2018
                             var aAktuelleSeite : integer
                             );
begin
  DruckePruefBericht3(MitLogo,AiFlag,KuNr,Data,PSatz,AnSatz,Drucker,false,false,aEinBerichtWennMehrsprachig,aSprachen,aAktuelleSeite);
end;

procedure DruckePruefBericht2(MitLogo,AiFlag:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             xmlPrint: boolean;                                 //KAF 22.06.2015
                             aEinBerichtWennMehrsprachig : Boolean;             // MS 26.03.2018 Ende
                             aSprachen : TStrings;                               // MS 27.03.2018
                             var aAktuelleSeite : integer
                             );
begin
  DruckePruefBericht3(MitLogo,AiFlag,KuNr,Data,PSatz,AnSatz,Drucker,xmlPrint,false,aEinBerichtWennMehrsprachig, aSprachen,aAktuelleSeite);
end;

procedure DruckePruefBericht3(MitLogo,AiFlag:boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var PSatz  : PruefType;
                             var AnSatz : AnalyseType;
                             var Drucker: TDru;
                             xmlPrint   : boolean;
                             isBatchJob : boolean; //XF 19.01.2016
                             aEinBerichtWennMehrsprachig : Boolean;// MS 26.03.2018 Ende
                             aSprachen : TStrings;                  // MS 27.03.2018
                             var aAktuelleSeite : integer
                             );

begin
  DruckePruefBericht4(MitLogo,AiFlag,KuNr,Data,PSatz,AnSatz,Drucker,xmlPrint,false, 0,aEinBerichtWennMehrsprachig,aSprachen,aAktuelleSeite);
end;

procedure DruckePruefBericht4( MitLogo,
                               AiFlag:boolean;
                               aKundeNr:integer;
                               var Data   : ProbenType;
                               var PSatz  : PruefType;
                               var AnSatz : AnalyseType;
                               var Drucker: TDru;
                               xmlPrint   : boolean;
                               isBatchJob : boolean;  //XF 19.01.2016
                               ForcedKunde: integer;  //XF 20.03.2017
                               // MS 26.03.2018 Beginn
                               // Falls Flag gesetzt ist, wird bei mehreren Sprachen
                               // nur ein Bericht erzeugt, sonst wird für jede Sprache
                               // ein eigener generiert.
                               aEinBerichtWennMehrsprachig : Boolean; // MS 26.03.2018 Ende
                               aSprachen : TStrings;
                               var aAktuelleSeite : integer
                               );
var MaxSeitenzahl,FormularArt, mOrgSeite : integer;
    hDrucker : TDru;
    mAnzSprachen : integer;
begin
  if MitLogo then FormularArt:=2 else FormularArt:=1;  // Pdf / Drucker
  if AiFlag then FormularArt:=FormularArt+2; // AI mit 3 o. 4 abrufen

  // Zusammenfassender Prüfbericht wird für alle 3 Kunden gedruckt
  if AnSatz.WerteDarstellung=5
  then begin
    hDrucker:=TDru.Create();
    hDrucker.POA_Liste.Assign(Drucker.POA_Liste);
    hDrucker.Reset(1);
    hDrucker.KundenIndex := Drucker.KundenIndex;
    hDrucker.EinzelDruckPB := Drucker.EinzelDruckPB;

    DruckePruefBerichtSub(FormularArt,
                          Data.KundenNummer0,
                          MaxSeitenzahl,
                          Data,
                          PSatz,
                          AnSatz,
                          hDrucker,
                          ForcedKunde,
                          True,
                          aSprachen,
                          aAktuelleSeite); //nur als Test       //MD 17.10.2012

    MaxSeitenzahl := hDrucker.PrintPageNr;  // max.Seitenzahl dieses Berichtes
    hDrucker.NoPrint;
    Drucker.POA_Liste.Assign(hDrucker.POA_Liste);
    hDrucker.Free;

    if MaxSeitenzahl > 0
    then MaxSeitenzahl:=MaxSeitenzahl-1;

    if MaxSeitenzahl > 0
    then begin
//MD 19.03.2013 Beginn
      if (aKundeNr > 0)
      and (Data.KundenNummer0 <> aKundeNr)
      then DruckePruefBerichtSub(FormularArt,
                                 aKundeNr,
                                 MaxSeitenzahl,
                                 Data,
                                 PSatz,
                                 AnSatz,
                                 Drucker,
                                 aKundeNr,
                                 True,
                                 aSprachen,
                                 aAktuelleSeite)
      else DruckePruefBerichtSub(FormularArt,
                                 Data.KundenNummer0,
                                 MaxSeitenzahl,
                                 Data,
                                 PSatz,
                                 AnSatz,
                                 Drucker,
                                 aKundeNr,
                                 True,
                                 aSprachen,
                                 aAktuelleSeite);    //MD 17.10.2012
//MD 19.03.2013 Ende

      if (Data.KundenNummer1 > 0)
      and(Data.KundenNummer1 = Data.PruefAuftrag[PSatz.ULfd].FuerKunde)
      then DruckePruefBerichtSub(FormularArt,Data.KundenNummer1,MaxSeitenzahl,Data,PSatz,AnSatz,Drucker,1, True,aSprachen,aAktuelleSeite);   //MD 17.10.2012

      if (Data.KundenNummer2 > 0)
      and(Data.KundenNummer2 = Data.PruefAuftrag[PSatz.ULfd].FuerKunde)
      then DruckePruefBerichtSub(FormularArt,Data.KundenNummer2,MaxSeitenzahl,Data,PSatz,AnSatz,Drucker,2, True,aSprachen, aAktuelleSeite);   //MD 17.10.2012
    end;//if
    exit;
  end;

  hDrucker:=TDru.Create();
  if Assigned(Drucker)
  then begin
    hDrucker.POA_Liste.Assign(Drucker.POA_Liste);
    hDrucker.KundeNr := Drucker.KundeNr;
    hDrucker.KundenIndex := Drucker.KundenIndex;
    hDrucker.PDF_Erstellen := Drucker.PDF_Erstellen;
    hDrucker.ZielTyp := Drucker.ZielTyp;
    hDrucker.DocuwareTyp := Drucker.DocuwareTyp;
    hDrucker.PI := Drucker.PI;
    hDrucker.PB_Nr := Drucker.PB_Nr;
    hDrucker.AnalyseNr := Drucker.AnalyseNr;
    hDrucker.EinzelDruckPB := Drucker.EinzelDruckPB;
  end;
  hDrucker.Reset(1);
  if (ForcedKunde = 0)
  then DruckePruefBerichtSub2(FormularArt,aKundeNr,0,Data,PSatz,AnSatz,hDrucker,0,True,xmlPrint,aSprachen,aAktuelleSeite) //nur als Test      //MD 17.10.2012
  else DruckePruefBerichtSub3(FormularArt,aKundeNr,0,Data,PSatz,AnSatz,hDrucker,0,True,xmlPrint, ForcedKunde, aSprachen,aAktuelleSeite); //XF 20.03.2017

  MaxSeitenzahl:=hDrucker.PrintPageNr;  // max.Seitenzahl dieses Berichtes
  hDrucker.NoPrint;
  if Assigned(Drucker) then
    Drucker.POA_Liste.Assign(hDrucker.POA_Liste);
  hDrucker.Free;
  //
  if (isBatchJob and not MitLogo) then exit;
  // MS 16.03.2018 Beginn
  // Wenn in einem Ausdruck Prüfberichte in verschiedenen Sprachen zusammegefasst sind,
  // muss beim Wechsel auf eine andere Sprache die Maximale Seitenanzahl korrekt ausgegeben werden.
  // Beispiel: Ein Druck hat einen Prüfbericht in Deutsch und den Gleichen nochmal in Englisch mit jeweils einer Seite.
  // Es werden zwar zwei Seiten gedruckt, aber die Anzahl der Seiten im jeweiligen Prüfbericht ist eins.
  mAnzSprachen := 0;
  if MaxSeitenzahl>0 then
  begin
    MaxSeitenzahl := MaxSeitenzahl-1;
    // MS 26.03.2018 Beginn
    if aEinBerichtWennMehrsprachig then
    // MS 26.03.2018 Ende
    begin
      if Assigned(aSprachen)and(aSprachen.Count > 0)then
        mAnzSprachen := aSprachen.Count
      else
      begin
        if istSpracheGesetzt(Data.PBSpracheEx, TSprache.Deutsch) then
          Inc(mAnzSprachen);
        if istSpracheGesetzt(Data.PBSpracheEx, TSprache.Englisch) then
          Inc(mAnzSprachen);
      end;

      if(mAnzSprachen > 0)then
        MaxSeitenzahl := MaxSeitenzahl div mAnzSprachen;
    end;
  end;
  // MS 16.03.2018 Ende

  mOrgSeite := aAktuelleSeite;
  if MaxSeitenzahl>0
    then DruckePruefBerichtSub(FormularArt,aKundeNr,MaxSeitenzahl,Data,PSatz,AnSatz,Drucker,0,True,aSprachen,aAktuelleSeite);  //MD 17.10.2012
  aAktuelleSeite := mOrgSeite;
  //
  if (isBatchJob) then exit;
  //
  {
  //
  // XF 2017.06.30:: Diese Kodezeile sind nach PROBE4.PAS verschoben.
  //
  // XF 27.01.2017 Beginn --> Send to PB Web Control
  if (KuNr > 0) and (Data.KundenNummer0 <> KuNr)
    then LogExportPB2Web(PSatz, KuNr)
    else LogExportPB2Web(PSatz, Data.KundenNummer0);
  //
  // XF 2017.06.30:: Ende.
  }
end;

procedure AuftragDrucken(DokuArt,RgKopf:integer;
                         var Data:AuftragType_Ladis;
                         var ms : TMemoryStream; var Drucker:TDru;
                         PDFMailer: boolean; PIDat:TTag; TatManuellDaten:String; PINummer:String);
var i,j,mx,sn,Seite,FusstextZeilen,Tabs,FormularNr : integer;
    ypos : real;
    IntertekFlag : integer;
    Stl : TStringlist;
    FussStl : TStringlist;
    //Incl,RabFlag : boolean;
    BlockVon,PosLfd,VonZeile : integer;
    //Sum : int64;
    sh0,sh1,sh2 : string;
    ASatz : AuftragPostenType;
    KuSatz : KundenType;                                                        //MD 01.11.2011
    Ansatz: AnalyseType;
    AktivAenderung: integer;                                                    //XF 24.09.2014
    //
    procedure LoadKopfText(var Stl:TStringlist; KopfNr:integer);
    var fn : string;
        fs : TFileStream;
        mCEO: string;
        mIndex: integer;
    begin
      Stl.Clear;
      fn:=NormDirVz+'KOPF'+Stri(KopfNr)+'.DES';               //##
      if FileExists(fn)=false
      then fn:=NormDirVz+'LAFAKTU\KOPF'+Stri(KopfNr)+'.DES';  //##

      if FileExists(fn)=false
      then exit;
//      then raise ELadisException.CreateFmt('Modul:Auswert - Procedure:AuftragDrucken'+#13#10+'Datei "%s" ist nicht vorhanden!',[fn]);

      try
        fs:=TFileStream.Create(fn,fmShareDenyNone or fmOpenRead);
      except
        exit;
      end;

      Stl.LoadFromStream(fs);
//      mCEO := TKonfigData.StaticLadeCEO();
//      repeat
//        mIndex := Stl.IndexOf('Geschäftsführer');
//        if(mIndex < 0)
//        then break;
//        // Der Name des Geschäftsführer ist zwei Zeilen unter dem Label
////        Geschäftsführer
////        #x=20;y=70.0
////        Reinhold Gehling
//        Stl[mIndex+2] := mCEO;
//      until (false);
      fs.Free;
    end;
    procedure BriefkopfInterpreter(var Stl:TStringlist; var Drucker:TDru); {##}
    var i,z : integer;
        LeftFlag,b1,b2 : boolean;
        x,y,dy,Stretchfaktor : real;
        Color,Gross,Style,Dick,Art,x1,x2,y1,y2 : integer;
        st,sh,Schrift,ImageName : string;
        Bitmap : TBitmap;
    begin
      LeftFlag:=true; Color:=0; Gross:=40; Style:=0; x:=1; y:=1; dy:=1;
      StretchFaktor:=4;
      Schrift:='COURIER NEW';
      Drucker.SetSchrift(40,0,0,'COURIER NEW');
      Drucker.SetStyle(-1,-1,-1);
      for z:=0 to Stl.Count-1 do
      begin
       st:=Stl[z];
       if Lefts(st,1)='#'
        then
          begin
            Delete(st,1,1);
            sh:=Strip(Ups(st));
            b1:=false; b2:=false;
            ImageName:='';
            while Length(sh)>0 do
             begin
              sh:=Strip(sh);
              i:=Pos(';',sh); if i=0 then i:=Length(sh)+1;
              st:=Copy(sh,1,i-1);
              Delete(sh,1,i);
              if Lefts(st,3)='XR='    then begin LeftFlag:=false; x:=Valr(Copy(st,4,15)); end;
              if Lefts(st,2)='X='     then begin LeftFlag:=true; x:=Valr(Copy(st,3,15)); end;
              if Lefts(st,2)='Y='     then y:=Valr(Copy(st,3,15));
              if Lefts(st,3)='DY='    then dy:=Valr(Copy(st,4,15));
              if Lefts(st,6)='COLOR=' then begin b1:=true; Color:=Vali(Copy(st,7,8)); end;
              if Lefts(st,2)='G='     then begin b1:=true; Gross:=Vali(Copy(st,3,3)); end;
              if Lefts(st,5)='TYPE='  then begin b1:=true; Schrift:=Copy(st,6,40); end;
              if Lefts(st,8)='STRETCH=' then StretchFaktor:=Valr(Copy(st,9,10));
              if Lefts(st,5)='BILD='  then ImageName:=Strip(Copy(st,6,50));
              if Lefts(st,6)='STYLE='
                then
                  begin
                    Style:=0; b2:=true;
                    if Pos('B',Copy(st,7,3))>0 then Style:=Style or 1;
                    if Pos('U',Copy(st,7,3))>0 then Style:=Style or 2;
                    if Pos('I',Copy(st,7,3))>0 then Style:=Style or 4;
                  end;
              if Lefts(st,7)='RAHMEN='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.RahmenXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,6)='LINIE='
                then
                  begin
                    Delete(st,1,6);
                    i:=Pos(',',st); x1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); x2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.DrawXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,7)='FLÄCHE='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Drucker.RechteckXY(x1,y1,x2,y2,Color);
                  end;
             end;
            if b1 then Drucker.SetSchrift(Gross,Color,0,Schrift);
            if b2
              then
                begin
                  Drucker.SetStyle(-1,-1,-1);
                  if (Style and 1)>0 then Drucker.SetStyle(1,0,0);
                  if (Style and 2)>0 then Drucker.SetStyle(0,1,0);
                  if (Style and 4)>0 then Drucker.SetStyle(0,0,1);
                end;
            if Length(ImageName)>0
              then
                begin
                  try
                    Bitmap:=TBitmap.Create;
                    Bitmap.LoadFromFile(ImageName);
                    Drucker.BildXY(x,y,Bitmap,StretchFaktor);
                  finally
                    Bitmap.Free;
                  end;
                end;
          end
        else
          begin
            if LeftFlag
              then Drucker.PrintXYreal(x,y,st)
              else
                begin
                  Drucker.PrintXYreal(x+1,y,'');
                  Drucker.PrintXYR(-1,-2,st);
                end;
            y:=y+dy;
          end;
      end;
    end;                                                                   {##}

    procedure DruckeArtBezKopf2;      // ISEB
    var ArtSpalte,TextSpalte,MengeSpalte : integer;
        //EinzelSpalte,RabattProzentSpalte,RabattEuroSpalte : integer;
        st : string;
    begin
            ArtSpalte:=Fix.FixData.RechForm1.ArtSpalte;
            TextSpalte:=Fix.FixData.RechForm1.TextSpalte;
            MengeSpalte:=Fix.FixData.RechForm1.MengeSpalte;
            //EinzelSpalte:=Fix.FixData.RechForm1.EinzelSpalte;
            //RabattProzentSpalte:=Fix.FixData.RechForm1.RabattProzentSpalte;
            //RabattEuroSpalte:=Fix.FixData.RechForm1.RabattEuroSpalte;

      with Drucker do
        begin
          VonZeile:=PrintNr;
          if IntertekFlag>0
            then SetSchrift(35,0,0,'')
            else SetSchrift(40,0,0,'');
          PrintXY(1,-1,gx('767:Pos'));
          if Data.Sprache=1
            then st:=gx('768: Qty.')
            else st:=gx('769: Anzahl');
          if MengeSpalte>0
            then PrintXY(MengeSpalte,-1,st);
          if Data.Sprache=1
            then st:=gx('770:Type/Code')
            else st:=gx('771:Art.Nr. ');
          if ArtSpalte>0
            then PrintXYR(TextSpalte-1,-1,st);
          if Data.Sprache=1
            then st:=gx('772: Description')
            else st:=gx('773: Bezeichnung');
          if TextSpalte>0
            then PrintXY(TextSpalte,-1,st);
          if Data.Sprache=1                                                     //MD 03.08.2012
            then st:=gx('5648: LOQ')                                            //MD 03.08.2012
            else st:=gx('5649: LOQ');                                           //MD 03.08.2012
          if TextSpalte>0
            then PrintXY(56,-1,st);                                             //MD 03.08.2012
          {if RabFlag
            then
              begin
                if EinzelSpalte>0
                  then
                    begin
                      if Data.Sprache=1
                        then st:='Unit Price '
                        else st:='Einzelpreis';
                      PrintXYR(EinzelSpalte,PrintNr,st);
                      PrintXYR(EinzelSpalte-2,PrintNr+1,'€');
                    end;
                if Data.Sprache=1
                  then st:='Discount '
                  else st:='Rabatt ';
                if RabattProzentSpalte>0
                  then
                    begin
                      PrintXYR(RabattProzentSpalte,-1,st);
                      PrintXYR(RabattProzentSpalte,PrintNr+1,'   %  ');
                    end;
                if RabattEuroSpalte>0
                  then
                    begin
                      PrintXYR(RabattEuroSpalte,-1,st);
                      PrintXYR(RabattEuroSpalte,PrintNr+1,'€ ');
                    end;
              end;
          if Data.Sprache=1
            then st:='Price  '
            else st:='Gesamtpreis';
          PrintXYR(81,-1,st);
          PrintXYR(79,PrintNr+1,'€ ');}

          SetStyle(1,0,0);
          if Data.Sprache<>1
            then st:=gx('774:Ergebnisübermittlung ')         // 17.11.2007
            else st:=gx('775:Transmission of results ');
          PrintXYR(81,PrintNr,st);
          if Data.Sprache<>1
            then st:=gx('776:bis spätestens')
            else st:=gx('777:not later than');
          PrintXYR(80,PrintNr+1,st);
          SetStyle(-1,0,0);
          PrintNewline;
          RahmenXY(1,VonZeile,81,PrintNr,4,0,0);
          PrintNewline;
        end;
    end;
    //XF 24.09.2014 Beginn
    procedure DruckeArtBezKopf3;
    var ArtSpalte,TextSpalte,MengeSpalte : integer;
        st : string;
    begin
      ArtSpalte:=1;
      TextSpalte:=8;
      with Drucker do
        begin
          VonZeile:=PrintNr;
          if IntertekFlag>0
            then SetSchrift(35,0,0,'')
            else SetSchrift(40,0,0,'');
          st:=gx('5785: Test');
          PrintXY(ArtSpalte,-1,st);
          if Data.Sprache=1
            then st:=gx('772: Description')
            else st:=gx('773: Bezeichnung');
          if TextSpalte>0
            then PrintXY(TextSpalte,-1,st);
          st:=gx('5648: LOQ');
          PrintXY(57,-1,st);
          //
          if Data.Sprache=1
          then begin
            st:=gx('5786: TAT');
            PrintXY(70,-1,st);
          end
          else begin
            st:=gx('5791: Dauer in');
            PrintXY(68,-1,st);
            st:=gx('5792:bis spätestens');
            PrintXY(68,PrintNr+1,st);
          end;
          //SetStyle(1,0,0);
          if Data.Sprache=1
            then st:=gx('5787:* Date')
            else st:=gx('5788:* Termin');
          PrintXYR(84,PrintNr,st);
          //SetStyle(-1,0,0);
          PrintNewline;
          RahmenXY(1,VonZeile,85,PrintNr,4,0,0);
          PrintNewline;
        end;
    end;
    //XF 24.09.2014 Ende
    procedure UebertragNeukopf2;   // ISEB
    var BlockMode : boolean;
    var i,AdresseX : integer;
        st : string;
    begin
      AdresseX:=Fix.FixData.RechForm1.AdresseX;
            //TextSpalte:=Fix.FixData.RechForm1.TextSpalte;
      with Drucker do
        begin
          BlockMode:=BlockVon>0;
          if BlockMode
            then RahmenXY(1,VonZeile,81,PrintNr,4,0,0);

          {if Data.Sprache=1
            then st:=' Sum of this page'
            else st:=' Übertrag';
          PrintXY(1,-1,st);
          PrintXYR(81,-1,Rdm64k(Sum)+' ');}
          PrintNewPage;
          Seite:=Seite+1;
          Drucker.StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
          if IntertekFlag>0 then i:=4 else i:=2;
          if IntertekFlag=2 then i:=7;
          if IntertekFlag=3 then i:=10;  // 09.09.09 2.Seite
          if IntertekFlag=4 then i:=13;  // 21.12.10 2.Seite
          if IntertekFlag=5 then i:=16;  // 01.01.12 2.Seite
          if IntertekFlag=6 then i:=18;  // 29.08.12 2.Seite
          if IntertekFlag=7 then i:=21;  // 17.01.13 2.Seite
          if IntertekFlag=8 then i:=24;  // 16.02.16 2.Seite (XF)
          if IntertekFlag=9 then i:=26;  // 08.03.17 2.Seite (XF)
          // MS 11.08.2021
          // 2.Seite (
          if IntertekFlag=10
          then i:=27;

          // MS 15.03.2023
          // 2.Seite (
          if IntertekFlag=11
          then i:=28;

          // Entsprechend des Wertes von i muss die Datei KOPFXX.DES im Ladis- oder Lafaktu-Verzeichnis vorhanden sein!
          LoadKopfText(Stl,i); // 2.Seite
          if DokuArt=4
            then BriefkopfInterpreter(Stl,Drucker)
            else
              if IntertekFlag>0
                then
                  begin
                    SetSchrift(22,0,0,'FrutigerLTStd-Light');
                    //PrintXY(1,12,'Intertek Food Services GmbH · Olof-Palme-Straße 8 · D-28719 Bremen');
                  end;
          if IntertekFlag>0
            then SetSchrift(35,0,0,'Arial')               //##
            else SetSchrift(38,0,0,'Times New Roman');    //##
          PrintNr:=Fix.FixData.RechForm1.MaxZeilen2;
          if Data.Sprache=1
            then st:=gx('778:Page ')
            else st:=gx('779:Seite ');
          PrintXYR(81,PrintNr,st+Stri(Seite));

          SetSchrift(50,0,0,'');
          SetStyle(1,0,0);
          case DokuArt of
              1 : begin
                    st:=Strip(Data.RechnungNummer);
                    if Length(st)=0 then st:=Stri(Data.Nummer);
                    PrintXY(AdresseX,PrintNr,gx('780:Angebot Nr. ')+st);
                  end;
              2,4 : begin  // Rechnung, Gutschrift als PDF oder auf Papier
                    st:=Strip(Data.RechnungNummer);
                    if Length(st)=0 then st:=Stri(Data.Nummer);
                    if Data.Sprache=1
                      then
                        begin
                          case Data.RechGut of
                           'G' : st:=gx('781:Gutschrift / Credit Note No. ')+st;
                           'A' : begin
                                   SetSchrift(44,0,0,'');
                                   st:=gx('782:Auftragsbestätigung / Order Confirmation ')+st;
                                 end;
                            else st:=gx('783:Rechnung / Invoice No. ')+st;
                          end;
                        end
                      else
                        begin
                          case Data.RechGut of
                           'G' : st:=gx('784:Gutschrift Nr. ')+st;
                           'A' : st:=gx('785:Auftragsbestätigung ')+st;
                            else st:=gx('786:Rechnung Nr. ')+st;
                          end;
                        end;
                    PrintXY(AdresseX,PrintNr,st);
                  end;
              6 : begin
                    st:=Strip(Data.RechnungNummer);
                    if Length(st)=0 then st:=Stri(Data.Nummer);
                    PrintXY(AdresseX,PrintNr,gx('787:Lieferschein Nr. ')+st);
                  end;
          end;
          SetStyle(-1,0,0);

          PrintNewline;
          PrintNewline;
          //
          if AktivAenderung=0                                                   //XF 24.09.2014
            then DruckeArtBezKopf2
            else DruckeArtBezKopf3;
          //
          {if Data.Sprache=1
            then st:=' Carryover from page '
            else st:=' Übertrag von Seite ';
          PrintXY(TextSpalte,-1,st+Stri(Seite-1));
          PrintXYR(81,-1,Rdm64k(Sum)+' ');
          PrintNewline;}
          ypos:=PrintNr;
        end;
    end;
    procedure Neukopf2; // ISEB
    var i : integer;
    var AdresseX,AdresseY,MaxZeilen1 : integer;
        st : string;
    begin
      AdresseX:=Fix.FixData.RechForm1.AdresseX;
      AdresseY:=Fix.FixData.RechForm1.AdresseY;
      MaxZeilen1:=Fix.FixData.RechForm1.MaxZeilen1;
      //
      with Drucker do
        begin
          PrintPageNr:=1;
          sh0:=Strip(Data.Kuname1);
          sh1:=Strip(Data.Kuname2);
          sh2:=Strip(Data.Kuname3);
          if Length(sh2)=0
            then begin sh2:=sh1; sh1:=sh0; sh0:=''; end;
          if IntertekFlag>0
            then SetSchrift(40,0,0,'Arial')
            else SetSchrift(48,0,0,gx('788:Times New Roman'));
          if Length(sh0)>0
            then PrintXYreal(AdresseX,AdresseY-1.1,sh0);
          PrintXYreal(AdresseX,AdresseY+0.1,sh1);
          PrintXYreal(AdresseX,AdresseY+1.3,sh2);
          PrintXYreal(AdresseX,AdresseY+2.5,Strip(Data.KuStrasse));
          if Length(Strip(Data.KuLand))=0
            then PrintXYreal(AdresseX,AdresseY+4.2,Strip(Data.KuOrt))
            else
              begin
                PrintXYreal(AdresseX,AdresseY+3.7,Ups(Strip(Data.KuOrt)));
                PrintXYreal(AdresseX,AdresseY+4.9,Ups(Strip(Data.KuLand)));
              end;
          PrintNr:=MaxZeilen1;
             //if mx<66-25 then PrintNr:=PrintNr+((66-25-mx) div 4);
             //if PrintNr>30 then PrintNr:=30;   // nicht tiefer als bei 30 anfangen
          if IntertekFlag>0
            then SetSchrift(35,0,0,'')
            else SetSchrift(40,0,0,'');
          if Data.Sprache=1
            then
              begin
                PrintXY(58,21,gx('789:Page:'));
                PrintXY(58,22,gx('790:Client-No.:'));
                PrintXY(58,23,gx('791:Fax:'));
              end
            else
              begin
                PrintXY(58,21,gx('792:Seite:'));
                PrintXY(58,22,gx('793:Kunden-Nr.:'));
                PrintXY(58,23,gx('794:Fax-Nr:'));
              end;
          PrintXYR(81,21,Stri(Seite));
          PrintXYR(81,22,Stri(Data.KuNummer));
          PrintXYR(81,23,Strip(Data.KuTelefax));
          if Length(Strip(Data.UmstId))>0
            then
              begin
                if Data.Sprache=1
                  then st:=gx('795:Client')+#39+gx('796:s VAT No.:')
                  else st:=gx('797:Kunden-USt-IDNr.:');
                if IntertekFlag>0
                  then SetSchrift(35,0,0,'')
                  else SetSchrift(36,0,0,'');
                PrintXY(58,24,st);
                PrintXYR(81,24,Strip(Data.UmstId));
                if IntertekFlag>0
                  then SetSchrift(35,0,0,'')
                  else SetSchrift(40,0,0,'');
                Data.Endbetrag:=Data.RechnungNetto[0];
                for i:=1 to 3 do
                  begin
                    Data.RechnungMwst[i]:=0;
                    Data.RechnungBrutto[i]:=Data.RechnungNetto[i];
                    Data.RechnungMwstSatz[i]:=0;
                    Data.Endbetrag:=Data.Endbetrag+Data.RechnungNetto[i];
                  end;
                i:=25;
              end
            else i:=24;
          if Data.Sprache=1 then st:=gx('798:Date:') else st:=gx('799:Datum:');
          PrintXY(58,i,st);
          PrintXYR(81,i,DatumStri(Data.RechDat));
          SetSchrift(50,0,0,'');
          SetStyle(1,0,0);
          case DokuArt of
              1 : begin
                    st:=Strip(Data.RechnungNummer);
                    if Length(st)=0 then st:=Stri(Data.Nummer);
                    PrintXY(AdresseX,PrintNr,gx('800:Angebot Nr. ')+st);
                  end;
              2,4 : begin  // Rechnung, Gutschrift als PDF oder auf Papier
                    st:=Strip(Data.RechnungNummer);
                    if Length(st)=0 then st:=Stri(Data.Nummer);
                    if Data.Sprache=1
                      then
                        begin
                          case Data.RechGut of
                           'G' : st:=gx('801:Gutschrift / Credit Note No. ')+st;
                           'A' : begin
                                   SetSchrift(44,0,0,'');
                                   st:=gx('802:Auftragsbestätigung / Order Confirmation ')+st;
                                 end;
                            else st:=gx('803:Rechnung / Invoice No. ')+st;
                          end;
                        end
                      else
                        begin
                          case Data.RechGut of
                           'G' : st:=gx('804:Gutschrift Nr. ')+st;
                           'A' : st:=gx('805:Auftragsbestätigung ')+st;
                            else st:=gx('806:Rechnung Nr. ')+st;
                          end;
                        end;
                    PrintXY(AdresseX,PrintNr,st);
                  end;
              6 : begin
                    st:=Strip(Data.RechnungNummer);
                    if Length(st)=0 then st:=Stri(Data.Nummer);
                    PrintXY(AdresseX,PrintNr,gx('807:Lieferschein Nr. ')+st);
                  end;
          end;
          SetStyle(-1,-1,0);
          if IntertekFlag>0
            then SetSchrift(35,0,0,'')
            else SetSchrift(40,0,0,'');
          case DokuArt of
              1: begin
                   st:=Datum;
                   PrintXYR(81,-1,st);
                   PrintNewline;
                   PrintNewline;
                   if IntertekFlag>0
                     then SetSchrift(35,0,0,'')
                     else SetSchrift(40,0,0,'');
                   PrintXY(AdresseX,-1,gx('808:Hiermit möchten wir Ihnen folgendes Angebot unterbreiten:'));
                   PrintNewline;
                 end;
              2,4: begin
                   PrintNewline;
                   PrintNewline;
                   PrintNewline;
                   PrintNewline;
                   if IntertekFlag>0
                     then SetSchrift(35,0,0,'')
                     else SetSchrift(40,0,0,'');
                   if (Data.RechGut='A') //and (FussStl.Count>0) and (Pos('<R>',FussStl[0])>0)
                     then
                       begin
                         if AktivAenderung=0 then                               //XF 24.09.2014
                         begin
                           if Data.Sprache=1 then {Texte auf Wunsch von Frau Gamradt geändert}
                           begin  // 809+810 ist frei
                             PrintLine(gx('5435:We thank you for your order and are pleased to confirm it as stated below. '));
                             PrintLine(gx('5436:The analyses will be started immediately in order to transmit the results to you presumably by the below mentioned date. '));
                             PrintLine(gx('5512:In general, our turnaround time is 2-5 working days from receipt of samples. If the results will become available before'));
                             PrintLine(gx('5513:the below mentioned date, we will send them to you without delay.'));
                             SetStyle(1,0,0);
                             PrintLine(gx('5437:Please examine the following order confirmation carefully and give us immediate notice in case of any'));
                             PrintLine(gx('5438:discrepancies.'));
                             SetStyle(-1,0,0);
                           end
                           else
                           begin
                             PrintLine(gx('5439:Wir danken Ihnen für den uns erteilten Prüfauftrag, den wir hiermit gerne bestätigen.'));
                             PrintLine(gx('5440:Die unten aufgeführten Analysen werden umgehend begonnen, so dass Ihnen die Ergebnisse voraussichtlich bis zum unten '));
                             PrintLine(gx('5441:genannten Termin übermittelt werden. In der Regel beträgt unsere Bearbeitungszeit 2-5 Arbeitstage ab Probeneingang. Sollten '));
                             PrintLine(gx('5514:die Ergebnisse früher als bis zum unten genannten Datum vorliegen, senden wir Ihnen diese selbstverständlich unverzüglich zu. '));
                             SetStyle(1,0,0);
                             PrintLine(gx('5442:Wir bitten um sorgfältige Prüfung der folgenden Angaben und um sofortige Benachrichtigung bei etwaigen '));
                             PrintLine(gx('5443:Abweichungen zu Ihrem Auftrag.'));
                             SetStyle(-1,0,0);
                           end;
                         end
                         else
                         begin
                           if Data.Sprache=1 then {Texte auf Wunsch von Frau Gamradt geändert}
                           begin
                             PrintLine(gx('5435:We thank you for your order and are pleased to confirm it as stated below. '));
                             PrintLine(gx('5782:The analyses will be started immediately in order to transmit the results to you presumably by the below '));
                             PrintLine(gx('5783:mentioned date(*). If the results will become available before the below mentioned date, we will send them '));
                             PrintLine(gx('5784:to you without delay.'));
                             SetStyle(1,0,0);
                             PrintLine(gx('5437:Please examine the following order confirmation carefully and give us immediate notice in case of any'));
                             PrintLine(gx('5438:discrepancies.'));
                             SetStyle(-1,0,0);
                           end
                           else
                           begin
                             PrintLine(gx('5439:Wir danken Ihnen für den uns erteilten Prüfauftrag, den wir hiermit gerne bestätigen.'));
                             PrintLine(gx('5440:Die unten aufgeführten Analysen werden umgehend begonnen, so dass Ihnen die Ergebnisse voraussichtlich bis zum unten '));
                             PrintLine(gx('5780:genannten Termin übermittelt werden(*). Sollten die Ergebnisse früher als bis zum unten genannten Datum vorliegen,'));
                             PrintLine(gx('5781:senden wir Ihnen diese selbstverständlich unverzüglich zu. Bitte beachten Sie, dass sich die Bearbeitungszeit z.B. im Falle von'));
                             PrintLine(gx('5797:Bestätigungsanalysis verlängern Kann.'));
                             SetStyle(1,0,0);
                             PrintLine(gx('5442:Wir bitten um sorgfältige Prüfung der folgenden Angaben und um sofortige Benachrichtigung bei etwaigen '));
                             PrintLine(gx('5443:Abweichungen zu Ihrem Auftrag.'));
                             SetStyle(-1,0,0);
                           end;
                         end;
//MD 17.11.2011  Ende
                       end
                     else
                   if (Data.RechGut='R') and (FussStl.Count>0) and (Pos(gx('811:<R>'),FussStl[0])>0)
                     then
                       begin
                         if Data.Sprache=1
                           then
                             begin
                               PrintLine(gx('812:We thank you for your order and charge you for analyses rendered as follows:'));
                             end
                           else
                             begin
                               PrintLine(gx('813:Wir danken Ihnen für den uns erteilten Prüfauftrag und erlauben uns, folgende Analysen'));
                               PrintLine(gx('814:in Rechnung zu stellen:'));
                             end;
                       end
                     else
                   if (Data.RechGut='G') and (FussStl.Count>0) and (Pos(gx('815:<G>'),FussStl[0])>0)
                     then
                       begin
                         if Data.Sprache=1
                           then
                             begin
                               PrintLine(gx('816:These analyses have been rendered before:'));
                             end
                           else
                             begin
                               PrintLine(gx('817:Folgende Posten werden Ihnen hiermit gutgeschrieben:'));
                             end;
                       end
                     else
                       begin
                         if Data.Sprache=1
                           then
                             begin
                               if Data.RechGut='G'
                                 then PrintLine(gx('818:Please book this credit note as follows:'))
                                 else PrintLine(gx('819:We thank you for your order and charge you as follows:'));
                             end
                           else
                         if Data.RechGut='G'
                           then PrintLine(gx('820:Diese Gutschrift bitten wir wie folgt zu buchen:'))
                           else PrintLine(gx('821:Wir danken für Ihren Auftrag, den wir wie folgt berechnen:'));
                       end;
                 end;
              6: begin
                   st:=Datum;
                   st:=InputBox(gx('822:Lieferschein-Datum'),gx('823:Lieferschein-Datum :'),st);
                   PrintXYR(81,-1,st);
                   PrintNewline;
                   PrintNewline;
                   if IntertekFlag>0
                     then SetSchrift(35,0,0,'')
                     else SetSchrift(40,0,0,'');
                   PrintXY(AdresseX,-1,gx('824:Folgende Posten wurden an obige Adresse geliefert:'));
                   PrintNewline;
                 end;
          end;
          PrintNr:=PrintNr+1;
          if mx<20 then PrintNr:=PrintNr+1;
          //
          if AktivAenderung=0                                                   //XF 24.09.2014
            then DruckeArtBezKopf2
            else DruckeArtBezKopf3;
          //
          ypos:=PrintNr;
        end;
    end;

    procedure Posten2; // ISEB
    var ArtSpalte,TextSpalte,MengeSpalte : integer;
        //EinzelSpalte,RabattProzentSpalte : integer;
        st : string;
        MaxTermin: TTag;
        k: Integer;
    begin
      //trace('posten2: bez='+Strip(Asatz.Bezeichnung)+' menge='+strr(asatz.menge)+' pr='+rdms(asatz.gesamtnetto));
      ArtSpalte:=Fix.FixData.RechForm1.ArtSpalte;
      TextSpalte:=Fix.FixData.RechForm1.TextSpalte;
      //EinzelSpalte:=Fix.FixData.RechForm1.EinzelSpalte;
      //RabattProzentSpalte:=Fix.FixData.RechForm1.RabattProzentSpalte;
      MengeSpalte:=Fix.FixData.RechForm1.MengeSpalte;
      with Drucker do
       if Pos(gx('825:<L>'),ASatz.Bezeichnung)>0
        then
          begin
            RahmenXY(1,VonZeile,81,PrintNr-1,4,0,0);
            ypos:=PrintNr;
          end
        else
        begin
          if ASatz.LaNummer>0
            then ypos:=ypos+0.5;  // halbe Zeile Vorschub bei jedem neuen Posten
          if ASatz.Bold = 1 then setStyle(1,0,0);
          PrintXYreal(TextSpalte+Tabs,ypos,' '+Strip(ASatz.Bezeichnung));
          if ASatz.Bold = 1 then setStyle(-1,0,0);
          if ASatz.LaNummer>0
            then
              begin
               if pidat < Datumvali(datum)
                then MaxTermin := Datumvali(Datum)
                else MaxTermin := PIDat;
               GetAnalyseart(ASatz.LaNummer,AnSatz);
               if AnSatz.Unterauftrag>0 then k:=15 else k:=5; // Standardwerte
               while k>0 do
                 begin
                   MaxTermin:=MaxTermin+1;
                   if (DatumTest(DatumStri(MaxTermin))>0) and (DatumTest(DatumStri(MaxTermin))<=5)
                     then k:=k-1;
                 end;
                PosLfd:=PosLfd+1;
                i:=ArtSpalte;
                if MengeSpalte>0 then i:=MengeSpalte;
                PrintXYR(i-1,-2,Stri(PosLfd)+' ');
                st:=Stri(ASatz.LaNummer);
                Delete(st,Length(st),1);
                st:=Rights(st,6);
                st:=st+' ';
                if ArtSpalte>0
                  then PrintXYR(TextSpalte-1,-2,st);
                // MS 27.11.2017 Beginn
                //if Length(Asatz.LOQ_Unit) > 0 then                                          //MD 03.08.2012
                if (Length(Asatz.LOQ_Unit) > 0)and (AnSatz.BGnichtaufAB = 0) then
                // MS 27.11.2017 Ende
                  PrintXYR(65,-2,Strip(Asatz.LOQ_Unit));                         //MD 03.08.2012
                SetStyle(1,0,0);
                if ASatz.RabattPreis>0
                  then
                    begin
                      if ASatz.RabattPreis < MaxTermin
                        then
                          Begin
                            Setschrift(32,0,0,'');
                            PrintXYR(80,-2,copy(DatumStri(ASatz.RabattPreis),1,6)+ ' - ' + DatumStri(MaxTermin));        // Termin andrucken
                            setschrift(34,0,0,'');
                          End
                        else
                          Begin
                            Setschrift(32,0,0,'');
                            PrintXYR(80,-2,DatumStri(ASatz.RabattPreis));       // Termin andrucken
                            setschrift(34,0,0,'');
                          End;
                    end;
                SetStyle(-1,0,0);
              end;

         { if (ASatz.Menge<>0) or (ASatz.GesamtNetto<>0)
            then
              begin
                if ASatz.GesamtNetto<>0 then if ASatz.Menge=0 then ASatz.Menge:=1;
                if (MengeSpalte>0) and (ASatz.Menge<>0)
                  then
                    begin
                      PrintXYreal(MengeSpalte,ypos,' '+Strr(ASatz.Menge)+' '+
                                  Strip(ASatz.Einheit));
                      PrintXYR(EinzelSpalte,-2,Rdm64k(Val64(Rdm(ASatz.Einzelpreis)))+' ');
                    end;
                if Incl
                  then i64:=ASatz.GesamtBrutto
                  else i64:=ASatz.GesamtNetto;
                if ((ASatz.RabattProzent<>0) or RabFlag) and
                   (RabattProzentSpalte>0)
                  then
                    begin
                      PrintXYR(EinzelSpalte,-2,Rdm64k(Val64(Rdm(ASatz.Einzelpreis)))+' ');
                      if ASatz.RabattProzent<>0
                        then PrintXYR(RabattProzentSpalte,-2,Stri(aSatz.RabattProzent)+' ');
                    end;
                PrintXYR(81,-2,Rdm64k(i64)+' ');
                Sum:=Sum+i64;
              end;}
          PrintNewline;
          ypos:=ypos+1;
        end;
    end;
    //

    //KAF 19.08.2015
    // Calculate UpperCase anf LowerCase in a string.
    function MoreCharUpper(str:string) : boolean;
    var
        k, count: Integer;
    begin
      if (Length(str)<>0) then
      begin
        count:=0;
        for k:=Length(str) downto 0 do
        begin
          if ((str[k]=' ') or (str[k]='.') or (str[k]=',') or (str[k]=':') or (str[k]=';') or (str[k]='/') or (str[k]='\') or (str[k]='-') or (str[k]='1') or (str[k]='I'))
          then continue;

          if (str[k]=UpperCase(str[k])) then
          begin
            count:=count+1;
          end;
        end;
        if (count<(Length(str) div 2)) then
          Result:=false
        else
          Result:=true;
      end
      else
        Result:=true;
    end;

    //KAF 19.08.2015
    // Split string by separator.
    function GetLen(str:string; maxLenStr:integer) : string;
    var
        k,position: Integer;
        temp : string;
    begin
      temp:=Copy(str, 0, maxLenStr);
      if (Length(str)>maxLenStr) then
      begin
        if (Length(TrimRight(temp))=Length(temp)) then // If Length not equal after TrimRight - temp has last simbol = SPACE.
        begin
          // Find first split from end.
          position:=0;
          for k:=Length(temp) downto 0 do
          begin
            if ((temp[k]=' ') or (temp[k]='.') or (temp[k]=',') or (temp[k]='-') or (temp[k]=';') or (temp[k]='/') or (temp[k]='\') or (temp[k]='|')) then
            begin
              position:=k;
              break;
            end;
          end;
          // /Find first split from end.
          if (position>0) then
            temp:=Copy(str, 0, position)
            else
            temp:=Copy(str, 0, maxLenStr div 2);
        end;
      end;
      Result:=temp;
    end;

    //XF 24.09.2014 Beginn
    procedure Posten3;
    var ArtSpalte,TextSpalte : integer;
        st, str, stTAT : string;
        MaxTermin: TTag;
        k, maxLenStr: Integer;
        mystrRabatt, mystrDatum, temp: string;
    begin

    //KAF 26.08.2015
    // Is ASatz.Bezeichnung contain PI nummber - set isOurReferenceHasPINummer to 'true'.
    // And will print 'TAT' while 'ASatz.LaNummer' > 0.
    // If 'ASatz.LaNummer' = 0 - start another block.
    if (not isOurReferenceHasPINummer) then
    begin
      if (pos(UpperCase(PiNummer),UpperCase(Strip(ASatz.Bezeichnung)))>0) then isOurReferenceHasPINummer:=true;
    end
    else
    begin
      if (ASatz.LaNummer=0) then isOurReferenceHasPINummer:=false;
    end;

      ArtSpalte:=1;
      TextSpalte:=8;
      with Drucker do
       if Pos(gx('825:<L>'),ASatz.Bezeichnung)>0
        then
          begin
            RahmenXY(1,VonZeile,85,PrintNr-1,4,0,0);
            ypos:=PrintNr;
          end
        else
        begin
          if ASatz.LaNummer>0
            then ypos:=ypos+0.5;  // halbe Zeile Vorschub bei jedem neuen Posten
          if ASatz.Bold = 1 then setStyle(1,0,0);
          //PrintXYreal(TextSpalte+Tabs,ypos,' '+Strip(ASatz.Bezeichnung));


          //KAF 19.08.2015
          // Print a long string
          // contain two parts. The first part is printing now.
          // And the last part (2nd row, 3rd row,...) printing after printing all data.
          // Part one.

          str:=Strip(ASatz.Bezeichnung);

          // test
          //if (Length(str)>0) then str:='qwertzuio+qwertzuio+qwertzuio+qwertzuio+qwertzuio+qwertzuio+qwertzuio+qwertzuio+qwertzuio+qwertzuio+qwertzuio+qwertzuio+';
          //if (Length(str)>0) then str:='QWERTZUIO+QWERTZUIO+QWERTZUIO+QWERTZUIO+QWERTZUIO+QWERTZUIO+QWERTZUIO+QWERTZUIO+QWERTZUIO+QWERTZUIO+';
          //if (Length(str)>0) then str:='Fertigware-Frucht-Proben-Nr.40000086428-Mat.-Nr.30000591-ChaTZ-Nr.1968-ProdDatum27.07.15-L70-Meld.-Nr.200037067-Paletten';
          // /test

          if ASatz.Bold = 1 then
          begin
            if(MoreCharUpper(str)) then
              maxLenStr:=43
            else
              maxLenStr:=50;
          end
          else
          begin
            if(MoreCharUpper(str)) then
              maxLenStr:=43
            else
              maxLenStr:=60;
          end;

          temp:=GetLen(TrimLeft(str),maxLenStr);
          if (Length(temp)>0) then
          begin
            PrintXYreal(TextSpalte+Tabs,ypos,' '+Trim(temp));
            str:=Copy(TrimLeft(str),Length(temp)+1);
          end;
          // /Print a long string


          if ASatz.LaNummer=0 then //KAF 22.07.2015
          begin
            // MS 27.11.2017 Beginn
//            if Length(Asatz.LOQ_Unit) > 0 then
            if (Length(Asatz.LOQ_Unit) > 0)and (AnSatz.BGnichtaufAB = 0) then
            // MS 27.11.2017 Ende
              PrintXYR(64,-2,Strip(Asatz.LOQ_Unit));
          end;

          if ASatz.Bold = 1 then setStyle(-1,0,0);
          if ASatz.LaNummer>0
            then
              begin
                MaxTermin := PIDat;
                GetAnalyseart(ASatz.LaNummer,AnSatz);
                //
                if AnSatz.DauerTageMin>0
                  then stTAT := Stri(AnSatz.DauerTageMin)
                  else stTAT := '2'; // Standardwerte
                //
                //XF 25.09.2017
                if ((AnSatz.DauerTageMin>0) and (AnSatz.DauerTage = AnSatz.DauerTageMin)) then
                begin
                  stTAT := stTAT;
                end
                else
                begin
                  stTAT:=stTAT + ' - ';
                  if AnSatz.DauerTage>0
                    then stTAT := stTAT + Stri(AnSatz.DauerTage)
                    else stTAT := stTAT + '5';
                end;
                //
                if AnSatz.Unterauftrag>0 then k:=15 else k:=5; // Standardwerte
                while k>0 do
                begin
                  MaxTermin:=MaxTermin+1;
                  if (DatumTest(DatumStri(MaxTermin))>0) and (DatumTest(DatumStri(MaxTermin))<=5) then k:=k-1;
                end;
                //
                mystrRabatt:=DatumStri(ASatz.RabattPreis);
                mystrDatum:=DatumStri(MaxTermin);
                //
                PosLfd:=PosLfd+1;
                i:=ArtSpalte;
                st:=Stri(ASatz.LaNummer);
                Delete(st,Length(st),1);
                st:=Rights(st,6);
                st:=st+' ';
                PrintXY(1,-2,st);
                SetStyle(1,0,0);
                //
                Setschrift(32,0,0,'');

                if isOurReferenceHasPINummer then //KAF 26.08.2015
                begin
                  if length(Trim(TatManuellDaten))>0 then //KAF 23.07.2015
                  begin
                    stTAT:=Trim(TatManuellDaten);
                  end;
                end;

                // MS 27.11.2017 Beginn
              //  if Length(Asatz.LOQ_Unit) > 0 then
                if (Length(Asatz.LOQ_Unit) > 0)and (AnSatz.BGnichtaufAB = 0) then
                  PrintXYR(64,-2,Strip(Asatz.LOQ_Unit));
                // MS 27.11.2017 Ende
                if ASatz.StatusTest=0 then
                begin
                  PrintXYR(73,-2,stTAT);
                  // XF 05.01.2015 --> Änderung
                  //PrintXYR(84,-2,DatumStri(MaxTermin));
                  if ASatz.RabattPreis < MaxTermin then
                    PrintXYR(84,-2,DatumStri(ASatz.RabattPreis))
                  else
                    if ASatz.RabattPreis > 0 then
                      PrintXYR(84,-2,DatumStri(ASatz.RabattPreis))
                    else
                      PrintXYR(84,-2,DatumStri(MaxTermin));
                  // XF 05.01.2015 --> Ende
                end;
                setschrift(34,0,0,'');
                SetStyle(-1,0,0);
              end;
          PrintNewline;
          ypos:=ypos+1;


          //KAF 19.08.2015
          // Print a long string, part two.
          if ASatz.Bold = 1 then setStyle(1,0,0);
          while Length(str)>0 do
          begin
            temp:=GetLen(TrimLeft(str),maxLenStr);
            PrintXYreal(TextSpalte+Tabs,ypos,' '+Trim(temp));
            str:=Copy(TrimLeft(str),Length(temp)+1);
            PrintNewline;
            ypos:=ypos+1;
          end;
          setStyle(-1,0,0);
          // /Print a long string, part two.



        end;
    end;
    //XF 24.09.2014 Ende
    //
    procedure RahmenSchluss2; // ISEB
    var ArtSpalte,TextSpalte : integer;
        //MengeSpalte,EinzelSpalte : integer;
    begin
            ArtSpalte:=Fix.FixData.RechForm1.ArtSpalte;
            TextSpalte:=Fix.FixData.RechForm1.TextSpalte;
            //EinzelSpalte:=Fix.FixData.RechForm1.EinzelSpalte;
            //MengeSpalte:=Fix.FixData.RechForm1.MengeSpalte;
      with Drucker do
        begin
          RahmenXY(1,VonZeile,81,PrintNr-1,4,0,0);
          if ArtSpalte>0
            then RahmenXY(ArtSpalte,VonZeile,TextSpalte-1,PrintNr-1,2,0,0);     //MD 03.08.2012
          RahmenXY(TextSpalte,VonZeile,55,PrintNr-1,2,0,0);  // LOQ- Spalte   //MD 03.08.2012
          RahmenXY(68,VonZeile,81,PrintNr-1,2,0,0);  // Terminspalte
         { if MengeSpalte>0
            then RahmenXY(4,VonZeile,TextSpalte-1,PrintNr-1,2,0,0);
         { if RabFlag
            then
              begin
                if EinzelSpalte>0
                  then RahmenXY(EinzelSpalte-7,VonZeile,EinzelSpalte,PrintNr-1,2,0,0);
              end;}
        end;
    end;
    //
    //XF 24.09.2014 Beginn
    procedure RahmenSchluss3;
    var ArtSpalte,TextSpalte : integer;
    begin
      ArtSpalte:=Fix.FixData.RechForm1.ArtSpalte;   // war: 4
      TextSpalte:=Fix.FixData.RechForm1.TextSpalte; // war: 12
      with Drucker do
        begin
          RahmenXY(1,VonZeile,85,PrintNr-1,4,0,0);  // Ganz Rahmen
          RahmenXY(7,VonZeile,50,PrintNr-1,2,0,0);  // Deskription LOQ- Spalte
          RahmenXY(67,VonZeile,76,PrintNr-1,2,0,0);  // TAT- Spalte
          //RahmenXY(70,VonZeile,82,PrintNr-1,2,0,0);  // Terminspalte
        end;
    end;
    //XF 24.09.2014 Ende
    //
    procedure Schluss2; // ISEB
    var {j,}x,i : integer;
        st : string;
        mTextListe : TStringlist;
    begin
      RahmenSchluss2;
      with Drucker do
        begin
          x:=Fix.FixData.RechForm1.AdresseX;
         if true
         then  // 09.03.2011 YG: wurde oben gedruckt
         else
          begin
          if PrintNr<50 then PrintNr:=PrintNr+2;
          if PrintNr<62 then PrintNewline;
          if Data.Sprache=1
            then st:=gx('826:Please examine our confirmation of your order. In case of any discrepancies please give us')
            else st:=gx('827:Wir bitten um genaue Prüfung der o.g. Angaben. Bei etwaigen Abweichungen von Ihrem Auftrag');
          if (IntertekFlag>0) and (Data.Sprache=1) then st:=st+gx('828: immediate notice.');
          PrintXY(x,PrintNr,st);
          PrintNewline;
          if Data.Sprache=1
            then begin if IntertekFlag>0 then st:='' else st:=gx('829:immediate notice.'); end
            else st:=gx('830:bitten wir um sofortige Benachrichtigung.');
          if (IntertekFlag>0) and (Data.Sprache=1) then st:=st+'';
          PrintXY(x,PrintNr,st);
          end;
          PrintNewline;
          if PrintNr<63 then PrintNewline;

          // MS 11.01.2021
          mTextListe := TStringlist.Create;
          try
            if Data.Sprache=1
              then
                begin
                  // MS 11.01.2021
                  mTextListe.Add(gx('832:Our current General Terms and Conditions shall apply.'));
                  // MS 28.01.2022
                  mTextListe.Add('We look forward to receiving your orders via our order sheet');
                  mTextListe.Add('(https://www.intertek.com/food/general-food-order-sheet-2022/ or https://www.intertek.com/food/bee-product-order-sheet-2022/)');
                  mTextListe.Add('and kindly ask you to send them to orders.bremen@intertek.com.');
                end
              else
              begin
                mTextListe.Add(gx('833:Es gelten unsere Allgemeinen Geschäftsbedingungen in der derzeit gültigen Fassung.'));
                // MS 28.01.2022
                mTextListe.Add('Wir freuen uns auf weitere Bestellungen über unser Bestellformular');
                mTextListe.Add('(https://www.intertek.com/food/general-food-order-sheet-2022/ oder https://www.intertek.com/food/bee-product-order-sheet-2022/)');
                mTextListe.Add('von Ihrem Unternehmen und bitten Sie, diese an orders.bremen@intertek.com zu senden.');
              end;

            for i := 0 to mTextListe.Count-1 do begin
              PrintXY(x,PrintNr,mTextListe[i]);
              PrintNewline;
            end;//for
          finally
            mTextListe.Free;
          end;
        end;
    end;
    //
    //XF 24.09.2014 Beginn
    procedure Schluss3; // ISEB
    var {j,}x, i : integer;
        st : string;
        mTextListe : TStringlist;
    begin
      RahmenSchluss3;
      with Drucker do
        begin
          x:=Fix.FixData.RechForm1.AdresseX;
          if true
          then  // 09.03.2011 YG: wurde oben gedruckt
          else
            begin
              if PrintNr<50 then PrintNr:=PrintNr+2;
              if PrintNr<62 then PrintNewline;
              if Data.Sprache=1
                then st:=gx('826:Please examine our confirmation of your order. In case of any discrepancies please give us')
                else st:=gx('827:Wir bitten um genaue Prüfung der o.g. Angaben. Bei etwaigen Abweichungen von Ihrem Auftrag');
              if (IntertekFlag>0) and (Data.Sprache=1) then st:=st+gx('828: immediate notice.');
              PrintXY(x,PrintNr,st);
              PrintNewline;
              if Data.Sprache=1
                then begin if IntertekFlag>0 then st:='' else st:=gx('829:immediate notice.'); end
                else st:=gx('830:bitten wir um sofortige Benachrichtigung.');
              if (IntertekFlag>0) and (Data.Sprache=1) then st:=st+'';
              PrintXY(x,PrintNr,st);
            end;
          PrintNewline;
          if PrintNr<63 then PrintNewline;


          mTextListe := TStringlist.Create;
          try
            if Data.Sprache=1
              then
                begin
                  if Data.RechDat>=DatumGeti(27,1,2010) then begin
                    mTextListe.Add(gx('832:Our current General Terms and Conditions shall apply.'));
                    mTextListe.Add('We look forward to receiving your orders via our order sheet');
                    mTextListe.Add('(https://www.intertek.com/food/general-food-order-sheet-2022/ or https://www.intertek.com/food/bee-product-order-sheet-2022/)');
                    mTextListe.Add('kindly ask you to send them to orders.bremen@intertek.com.');
                  end;
                end
              else begin
                mTextListe.Add(gx('833:Es gelten unsere Allgemeinen Geschäftsbedingungen in der derzeit gültigen Fassung.'));
                mTextListe.Add('Wir freuen uns auf weitere Bestellungen über unser Bestellformular');
                mTextListe.Add('(https://www.intertek.com/food/general-food-order-sheet-2022/ oder https://www.intertek.com/food/bee-product-order-sheet-2022/)');
                mTextListe.Add('von Ihrem Unternehmen und bitten Sie, diese an orders.bremen@intertek.com zu senden.');

              end;

            for i := 0 to mTextListe.Count-1 do begin
              PrintXY(x,PrintNr,mTextListe[i]);
              PrintNewline;
            end; //for
          finally
            mTextListe.Free;
          end;
        end;
    end;
    //XF 24.09.2014 Ende
    //
//MD 15.11.2011 Beginn
    procedure PDFMailerSteuern(var KuSatz:Kundentype; var Drucker:TDru);
    var st, sh: string;                                                         //MD 16.08.2012
        sRN, sMailtoK, sMailtoR, sMailAdr, sBeterfK, sBeterfR: string;          //XF 16.06.2014
    begin
//MD 16.08.2012 Beginn
       sh:='';
       if length(strip(kuSatz.ABeMail)) > 0 then sh:=Strip(Kusatz.ABeMail)
                                            else sh:=Strip(KuSatz.eMail);
//MD 16.08.2012 Ende

       sRN:=Strip(Data.RechnungNummer);
       if Length(sRN)=0 then sRN:=Stri(Data.Nummer);
       sMailAdr := Strip(Zugriff.Email);
       if length(sMailAdr)=0 then
         sMailAdr := 'orders.bremen@intertek.com';
       sMailAdr := Strip(sMailAdr);
       sRN := Strip(sRN);
       sBeterfK := 'Confirm_order_'+sRN+'.__Client_'+Stri(Data.KuNummer);
       sBeterfR := 'Reject_order_'+sRN+'.__Client_'+Stri(Data.KuNummer);
       sMailtoK := ' mailto:'+sMailAdr+'?subject=Confirm_order_'+sRN+'.__Client_'+Stri(Data.KuNummer);
       sMailtoR := ' mailto:'+sMailAdr+'?subject=Reject_order_'+sRN+'.__Client_'+Stri(Data.KuNummer);
       st:= '@@aa'+sh+'@@';

//       if KuSatz.Sprache=1
//          then
//            begin
//              st:= st + '@@ma' + NormDirVz + '\LOGOS\AGB_EN.PDF@@';
//            end
//          else
//            begin
//              st:= st + '@@ma' + NormDirVz + '\LOGOS\AGB_DE.PDF@@';
//            end;

       //st:= st +  '@@ed' + gx('782:Auftragsbestätigung / Order Confirmation ') +'@@';
       st:= st +  '@@ed' + gx('782:Auftragsbestätigung / Order Confirmation ')+' - AUF'+sRN+'.@@'; //XF 08.06.2016

       if Kusatz.sprache = 1
         then
           begin
//XF 16.06.2014 Beginn
// Neuer Text
             st:=st +  '@@sa' + gx('5754:Dear valued customer,')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + 'We are pleased to confirm receipt of your sample shipment and thank you very much for your corresponding order according to our current General Terms and Conditions (https://www.intertek.de/geschaeftsbedingungen/).'+'@@';
             st:=st +  '@@sa' + gx('5756: Please examine the enclosed order confirmation carefully and inform us immediately in case of any discrepancies.')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + sx1(gx('5757:If you agree with the order confirmation, please click here (%1).'), sMailtoK)+'@@';
             st:=st +  '@@sa' + gx('5758: The analysis will be started immediately to transmit the results to you by the date mentioned in the order confirmation.')+'@@';
             st:=st +  '@@sa' + gx('5759: If the results will become available earlier, we will send them to you without any delay.')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + sx1(gx('5760:If you do not agree with the order confirmation, please click here (%1) to notify us of the necessary amendments.'), sMailtoR)+'@@';
             st:=st +  '@@sa' + gx('5761: You will receive an updated order confirmation shortly.')+'@@';
             st:=st +  '@@sa' + ''+'@@';

             st:=st +  '@@sa' + sx3(gx('5808:If the previous link does not work properly, please send us manually an e-mail to %1 with the subject «%2» or «%3».'), sMailAdr, sBeterfK, sBeterfR)+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + 'We look forward to receiving your orders via our order sheet (https://www.intertek.com/food/general-food-order-sheet-2022/ or https://www.intertek.com/food/bee-product-order-sheet-2022/)@@';
             st:=st +  '@@sa' + 'and kindly ask you to send them to orders.bremen@intertek.com.@@';
             st:=st +  '@@sa' + gx('5762:Thank you very much in advance!')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + gx('5763:Best regards,')+'@@';
             st:=st +  '@@sa' + gx('5764:Your Sample Registration Team')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + gx('5765:Intertek Food Services GmbH')+'@@';
             st:=st +  '@@sa' + gx('5766:Olof-Palme-Str. 8')+'@@';
             st:=st +  '@@sa' + gx('5767:28719 Bremen, Germany')+'@@';
             st:=st +  '@@sa' + gx('5768:Tel: +49 (0) 421 65 727 1')+'@@';
             st:=st +  '@@sa' + gx('5769:Fax: +49 (0) 421 65 727 222')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + gx('5770:Place of Business: Bremen')+'@@';
//             st:=st +  '@@sa' + gx('5771:Managing Directors: Reinhold Gehling')+'@@';
             st:=st +  '@@sa' + 'Managing Directors: '+TKonfigData.StaticLadeCEO()+'@@';


             st:=st +  '@@sa' + gx('5772:Registration Office: Amtsgericht Bremen, HRB 28046')+'@@';

//XF 16.06.2014 Ende
           end
       else
          begin
//XF 16.06.2014 Beginn
// Neuer Text
{
            st:=st +  '@@sa' + gx('5519:Sehr geehrter Kunde,')+'@@';
            st:=st +  '@@sa' + ''+'@@';
            st:=st +  '@@sa' + gx('5520:wir bestätigen hiermit den Eingang Ihrer Probe(n) und danken Ihnen für den damit verbundenen ')+'@@';
            st:=st +  '@@sa' + gx('5521:Auftrag. Bitte überprüfen Sie die beigefügte Auftragsbestätigung sorgfältig und teilen Sie uns ')+'@@';
            st:=st +  '@@sa' + gx('5522:etwaige Abweichungen umgehend mit.')+'@@';
}
             st:=st +  '@@sa' + gx('5734:Sehr geehrte Damen und Herren,')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + 'wir bestätigen Ihnen hiermit gerne den Eingang Ihrer Mustersendung und danken Ihnen für den damit verbundenen Auftrag gemäß unserer aktuellen Allgemeinen Geschäftsbedingungen (https://www.intertek.de/geschaeftsbedingungen/).'+'@@';
             st:=st +  '@@sa' + gx('5736: Bitte prüfen Sie die beigefügte Auftragsbestätigung sorgfältig und informieren Sie uns umgehend bei etwaigen Abweichungen zu Ihrem Auftrag.')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + sx1(gx('5737:Wenn die Auftragsbestätigung korrekt ist, klicken Sie bitte hier (%1).'), sMailtoK)+'@@';
             st:=st +  '@@sa' + gx('5738: Die Analysen werden umgehend begonnen, so dass Ihnen die Ergebnisse bis zu dem im Anhang genannten Termin übermittelt werden.')+'@@';
             st:=st +  '@@sa' + gx('5739: Sollten die Analysen früher abgeschlossen sein, werden wir Ihnen diese selbstverständlich unverzüglich zusenden.')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + sx1(gx('5740:Wenn die Auftragsbestätigung nicht korrekt ist, klicken Sie bitte hier (%1), um uns die notwendigen Änderungen mitzuteilen.'),sMailtoR)+'@@';
             st:=st +  '@@sa' + gx('5741: Sie werden dann in Kürze eine aktualisierte Auftragsbestätigung erhalten.')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + sx3(gx('5807:Falls der vorgegebene link nicht funktioniert, schreiben Sie uns bitte eine e-mail an %1 mit dem Betreff «%2» oder mit dem Betreff «%3».'), sMailAdr, sBeterfK, sBeterfR)+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + 'Wir freuen uns auf weitere Bestellungen über unser Bestellformular (https://www.intertek.com/food/general-food-order-sheet-2022/ oder https://www.intertek.com/food/bee-product-order-sheet-2022/)'+'@@';
             st:=st +  '@@sa' + 'von Ihrem Unternehmen und bitten Sie, diese an orders.bremen@intertek.com zu senden.@@';
             st:=st +  '@@sa' + gx('5742:Vielen Dank im Voraus!')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + gx('5743:Mit freundlichen Grüßen')+'@@';
             st:=st +  '@@sa' + gx('5744:Ihr Probenmanagement-Team')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + gx('5745:Intertek Food Services GmbH')+'@@';
             st:=st +  '@@sa' + gx('5746:Olof-Palme-Str. 8')+'@@';
             st:=st +  '@@sa' + gx('5747:28719 Bremen, Germany')+'@@';
             st:=st +  '@@sa' + gx('5748:Tel: +49 (0) 421 65 727 1')+'@@';      //Neu
             st:=st +  '@@sa' + gx('5749:Fax: +49 (0) 421 65 727 222')+'@@';
             st:=st +  '@@sa' + ''+'@@';
             st:=st +  '@@sa' + gx('5750:Place of Business: Bremen')+'@@';
//             st:=st +  '@@sa' + gx('5751:Managing Directors: Reinhold Gehling')+'@@';
             st:=st +  '@@sa' + 'Managing Directors: '+TKonfigData.StaticLadeCEO()+'@@';
             st:=st +  '@@sa' + gx('5752:Registration Office: Amtsgericht Bremen, HRB 28046')+'@@';

//XF 16.06.2014 Ende
          end;

//XF 16.06.2014 Beginn
{
       sRN:=Strip(Data.RechnungNummer);
       if Length(sRN)=0 then sRN:=Stri(Data.Nummer);
       st := st + '@@saBitte confirm die Auftrag clicking    mailto:xfrigoler@gmail.com?subject=Confirm_order_'+sRN+'.__Client_'+Stri(Data.KuNummer)+'@@';
       st := st + '@@saOder störnieren die Auftrag clicking  mailto:xfrigoler@gmail.com?subject=NOT_Approve_'+sRN+'.__Client_'+Stri(Data.KuNummer)+'@@';
       st := st + '@@sa' + ''+'@@';
       st := st + '@@saSollten Sie keinen guten Link haben, kopieren Sie die entscheidete zeile und fügen Sie sie in einem Browser ein.@@';
       st := st + '@@sa' + ''+'@@';
}
//XF 16.06.2014 Ende

       st := st + '@@mp2@@';                   //hohe Priorität funktioniert nur bei MS Outlook
       st := st + '@@od0@@';                                                    //Ausgabedialog abschalten
       {
       if KuSatz.Sprache=1
          then
            begin
              st:= st + '@@ma' + NormDirVz + '\LOGOS\AGB_EN.PDF@@';
            end
          else
            begin
              st:= st + '@@ma' + NormDirVz + '\LOGOS\AGB_DE.PDF@@';
            end;
       }
       Drucker.SetFarbe(255);                                                   //weiß ?
       Drucker.PrintXY(1,1,st);
       Drucker.SetFarbe(0);                                                     //schwarz ?
    end;
//MD 15.11.2011 Ende
begin
  //
  AktivAenderung := 0; { Set änderung als INAKTIV}                              //XF 24.09.2014
  //
  IntertekFlag:=0;
  if Data.RechDat>=DatumGeti(1,1,2009) then
  begin
    IntertekFlag:=1;
    if Data.RechDat>=DatumGeti(1,3,2009)  then IntertekFlag:=2;
    if Data.RechDat>=DatumGeti(15,9,2009) then IntertekFlag:=3;
    if Data.RechDat>=DatumGeti(1,1,2011)  then IntertekFlag:=4;
    if Data.RechDat>=DatumGeti(1,1,2012)  then IntertekFlag:=5;              //MD 27.12.2011
    if Data.RechDat>=DatumGeti(29,8,2012) then IntertekFlag:=6;             //MD 28.08.2012
    if Data.RechDat>=DatumGeti(17,1,2013) then IntertekFlag:=7;             //MD 17.01.2013
    if Data.RechDat>=DatumGeti(13,3,2016) then IntertekFlag:=8;             //XF 16.02.2016
    if Data.RechDat>=DatumGeti(8,3,2017)  then IntertekFlag:=9;              //XF 08.03.2017
    // MS 11.08.2021
    if Data.RechDat >= DatumGeti(1,9,2021)
    then IntertekFlag:=10;

    // MS 15.03.2023
    if Data.RechDat >= DatumGeti(20,03,2023)
    then IntertekFlag:=11;


    for i:=1 to Paramcount do if ParamStr(i)='/I' then IntertekFlag:=9;  //##   //MD 27.12.2011 //MD 28.08.2012 //MD 30.01.2013
  end
  else begin
    for i:=1 to Paramcount do
      if ParamStr(i)='/I'
        then IntertekFlag:=9;  //##   //MD 27.12.2011 //MD 28.08.2012 //MD 30.01.2013
  end;
  if not(RgKopf in [1,2]) then
  begin
    ZurInfo(gx('839:Die Rechnungsformular-Alternative muss 1 oder 2 sein.'));
    exit;
  end;
  //
  if Data.RechDat>=DatumGeti(01,01,2015) then AktivAenderung := 1;  { Set änderung als AKTIV}       //XF 17.12.2014
  //
  FormularNr:=2;
  GetKunde(Data.KuNummer,KuSatz);
  ms.Position:=0;
  Stl:=TStringlist.Create;
  FussStl:=TStringlist.Create;
  {GetStlFromBuffer(Data.Fusstext,Sizeof(Data.Fusstext),FussStl);
  FusstextZeilen:=FussStl.Count;
  if (FussStl.Count>0) and (Pos('<Z>',FussStl[0])>0)
    then
      begin
        if Data.Sprache=1
          then FusstextZeilen:=FusstextZeilen+3; // drei weitere Zeilen einplanen
        if (Data.SkontoTage>0) and (Data.SkontoProzent>0)
          then FusstextZeilen:=FusstextZeilen+2; // zwei weitere Zeilen einplanen
      end; {}
  FusstextZeilen:=0;

  if IntertekFlag>0 then i:=3 else i:=1;
  if IntertekFlag=2 then i:=6;
  if IntertekFlag=3 then i:=9;  //1.Seite ab 15.09.2009
  if IntertekFlag=4 then i:=12; //1.Seite ab 01.01.2011
  if IntertekFlag=5 then i:=15; //1.Seite ab 01.01.2012    //MD 27.12.2011
  if IntertekFlag=6 then i:=18; //1.Seite ab 29.08.2012    //MD 28.08.2012
  if IntertekFlag=7 then i:=21; //1.Seite ab 17.01.2013    //MD 17.01.2013
  if IntertekFlag=8 then i:=24; //1.Seite ab 13.03.2016    //XF 16.02.2016
  if IntertekFlag=9 then i:=26; //1.Seite ab 08.03.2017    //XF 08.03.2017
  // MS 11.08.2021
  // 1.Seite ab 01.09.2021
  if IntertekFlag=10
  then i:=27;

  // MS 15.03.2023
  if IntertekFlag=11
  then i:=28;


  LoadKopfText(Stl,i);
  Seite:=1;
  if DokuArt=4 then i:=4 else i:=2;
  Drucker.StartPage(2,WFix.DruckerOffset[i].x,WFix.DruckerOffset[i].y);
  if DokuArt=4 then
  begin
    BriefkopfInterpreter(Stl,Drucker);   // PDF-Datei erzeugen
    if PDFMailer then PDFMailerSteuern(KuSatz,Drucker)
  end
  else
  begin
    if IntertekFlag>0 then
    begin
      with Drucker do
      begin
        SetSchrift(22,0,0,'FrutigerLTStd-Light');
          if IntertekFlag in [2,3] then
            PrintXY(1,12,gx('840:Intertek Food Services GmbH · Olof-Palme-Straße 8 · 28719 Bremen · Germany'))
          else
          begin
            if IntertekFlag < 9 then
            begin
              PrintXY(1,12,gx('841:Intertek Food Services GmbH · Olof-Palme-Straße 8 · D-28719 Bremen'));
            end;
          end;
      end;
    end;
  end;
  mx:=ms.Size div Sizeof(ASatz);
  PosLfd:=0;
  Tabs:=0;   // nur bei ISEB, eingerückt
  case FormularNr of
    2 : NeuKopf2;
  end;
  ypos:=Drucker.PrintNr;
  for sn:=0 to mx-1 do
    begin
      ms.Position:=sn*Sizeof(ASatz);
      ms.Read(ASatz,Sizeof(ASatz));
      j:=7;
      for i:=2 to 3 do if Data.RechnungMwst[i]<>0 then j:=j+1;
      j:=j+FusstextZeilen;
      if IntertekFlag>0 then j:=j+10; // 5 Zeilen weniger Platz vorhanden
      if ((Drucker.PrintNr+j>70) and (sn=mx-1)) or                              //MD 03.08.2012
         ((Drucker.PrintNr>65) and (sn<mx-1))                                   //MD 03.08.2012
        then
          case FormularNr of
            2 : begin
                  //RahmenSchluss2;
                  if AktivAenderung=0                                           //XF 24.09.2014
                    then RahmenSchluss2
                    else RahmenSchluss3;
                  //
                  UebertragNeukopf2;
                end;
          end;
      case FormularNr of
        2 : //Posten2;   // ISEB
            //
            if AktivAenderung=0                                                 //XF 24.09.2014
              then Posten2
              else Posten3;
            //
      end;
      Drucker.PrintNr:=ValNr(Strr(ypos));
      while Drucker.PrintNr<ypos do Drucker.PrintNr:=Drucker.PrintNr+1;
    end;
  case FormularNr of
   2: //Schluss2;
      if AktivAenderung=0                                                       //XF 24.09.2014
        then Schluss2
        else Schluss3;
      //
  end;
  Drucker.PrintNewpage;
  FussStl.Free;
  Stl.Free;
end;

procedure Zusammenfassung_alt(MitLogo:boolean; KuNr,UnterschriftNr:integer;
                          var Data   : ProbenType;
                          var PSatz  : PruefType;
                          var Drucker: TDru);
var i,k,y,yy,ay,mx,j,Sprache,ge,MaxSeitenzahl,Unterseite : integer;
    ayr : real;
    IntertekFlag : integer;
    d,EndeDat : TTag;
    GrafikArt : integer;
    st,sh,lsh : string;
    KuSatz : KundenType;
    PruefArr : PPruefArrayType;
    AnSatz : AnalyseType;
    Stl : TStringlist;

    procedure PrintLogoAlt;
    var Bitmap : TBitmap;
    begin
      with Drucker do
        begin
          if FileExists(NormDirVz+'FIRMLOGO.BMP')=false  //##
            then begin ZurInfo(gx('964:Das Firmen-Logo fehlt.')); exit; end;  // ohne Logo
          Bitmap:=TBitmap.Create;
          Bitmap.LoadFromFile(NormDirVz+'FIRMLOGO.BMP'); //##
          //ZurInfo('Altes Logo verwenden x='+Stri(Bitmap.width)+' y='+Stri(Bitmap.height));
          BildXY(55,4,Bitmap,3.4);
          Bitmap.Free;
          SetSchrift(40,0,0,'Arial');
          //PrintXYreal(80,5.5,'GmbH');
          PrintXY(56,7,'Angewandte Chemische Analytik');     //##
        end;
    end;
    procedure PrintLogo2017;                                   {##}
    var Bitmap : TBitmap;
    begin
      with Drucker do
        begin
          if FileExists(NormDirVz+'INTERTEK-LOGO2017.JPG')
            then
              begin
                Bitmap:=GetJpegBitmap(NormDirVz+'INTERTEK-LOGO2017.JPG',0,0); // Grafik in Originalgröße aus JPG laden
              end
            else
              begin
                Bitmap:=TBitmap.Create;
                Bitmap.LoadFromFile(NormDirVz+'INTERTEK-LOGO2017.BMP');
              end;
          //ZurInfo('Neues Logo verwenden x='+Stri(Bitmap.width)+' y='+Stri(Bitmap.height));
          if GrafikArt in [0,2]
            then BildXYalternativ(1,3,Bitmap,2.45);
          if GrafikArt in [0,1]
            then BildXY(1,3,Bitmap,2.45);  // 2x ausgeben
          Bitmap.Free;
          if FileExists(NormDirVz+'APPLICA-LOGO.JPG')
            then
              begin
                Bitmap:=GetJpegBitmap(NormDirVz+'APPLICA-LOGO.JPG',0,0); // Grafik in Originalgröße aus JPG laden
              end
            else
              begin
                Bitmap:=TBitmap.Create;
                Bitmap.LoadFromFile(NormDirVz+'APPLICA-LOGO.BMP');
              end;
          //ZurInfo('Neues Logo verwenden x='+Stri(Bitmap.width)+' y='+Stri(Bitmap.height));
          if GrafikArt in [0,2]
            then BildXYalternativ(60,3.2,Bitmap,1.36);
          if GrafikArt in [0,1]
            then BildXY(60,3.2,Bitmap,1.36);  // 2x ausgeben
          Bitmap.Free;
          SetSchrift(40,0,0,'Arial');
        end;
    end;                                                   {##}
    procedure PrintLogo;                                   {##}
    var Bitmap : TBitmap;
    begin
      with Drucker do
        begin
          if FileExists(NormDirVz+'INTERTEK-LOGO.JPG')
            then
              begin
                Bitmap:=GetJpegBitmap(NormDirVz+'INTERTEK-LOGO.JPG',0,0); // Grafik in Originalgröße aus JPG laden
              end
            else
              begin
                Bitmap:=TBitmap.Create;
                Bitmap.LoadFromFile(NormDirVz+'INTERTEK-LOGO.BMP');
              end;
          //ZurInfo('Neues Logo verwenden x='+Stri(Bitmap.width)+' y='+Stri(Bitmap.height));
          if GrafikArt in [0,2]
            then BildXYalternativ(1,3,Bitmap,2.45);
          if GrafikArt in [0,1]
            then BildXY(1,3,Bitmap,2.45);  // 2x ausgeben
          Bitmap.Free;
          if FileExists(NormDirVz+'APPLICA-LOGO.JPG')
            then
              begin
                Bitmap:=GetJpegBitmap(NormDirVz+'APPLICA-LOGO.JPG',0,0); // Grafik in Originalgröße aus JPG laden
              end
            else
              begin
                Bitmap:=TBitmap.Create;
                Bitmap.LoadFromFile(NormDirVz+'APPLICA-LOGO.BMP');
              end;
          //ZurInfo('Neues Logo verwenden x='+Stri(Bitmap.width)+' y='+Stri(Bitmap.height));
          if GrafikArt in [0,2]
            then BildXYalternativ(60,3.2,Bitmap,1.36);
          if GrafikArt in [0,1]
            then BildXY(60,3.2,Bitmap,1.36);  // 2x ausgeben
          Bitmap.Free;
          SetSchrift(40,0,0,'Arial');
        end;
    end;                                                   {##}
    procedure PrintAkkreditierungLogo;                     {##}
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

          if MitLogo
            then  // bei PDF ab 1.3.2009 wg. neuem Geschäftspapier DAR-Logo zusätzlich
              begin
                y:=69.8; gr:=0.8;
                Bitmap:=TBitmap.Create;
                //Bitmap.LoadFromFile(NormDirVz+'DARLOGO.BMP');
                Bitmap.LoadFromFile(NormDirVz+'AKKRLOGO.BMP');
                //Bitmap:=GetJpegBitmap(NormDirVz+'INTERAK1.jpg',0,0); // Grafik in Originalgröße aus JPG laden
                Bitmap.TransparentColor:=0;
                if GrafikArt in [0,2]
                  then BildXYalternativ(79,y,Bitmap,gr);
                if GrafikArt in [0,1]
                  then BildXY(79,y,Bitmap,gr);  // 2x ausgeben
                Bitmap.Free;
                SetSchrift(22,0,0,'Arial');
                PrintXYreal(79,y+1.5,'DAP-PL-3552.00');
              end;
        end;
    end;                                                   {##}
    procedure PrintKopf;
    var st : string;
        //i : integer;
        y,gr,zr1,zr2,zr3 : real;
        d : TTag;
        bm : TBitmap;
        Bitmap : TBitmap;
        //Stl : TStringlist;
    begin
      //terseite:=Unterseite+1;   // wird extern hochgezählt, kurz vor Ende der Seite
      with Drucker do
        begin
          SetSchrift(50,0,0,'Arial');
          SetStyle(1,0,0);
          if Sprache=1
            then st:=gx('965:ANALYSIS REPORT No. ')
            else st:=gx('966:PRÜFBERICHT Nr. ');

          PrintXY(2,9,st+GetPiKey(PSatz.PbDat,PSatz.PbLfd));
          j:=((PSatz.PbKorrNr-1) div 26);  // 0=1..26, 1=27..52 usw
          case PSatz.PbKorrNr of
           0 : ;
           1..26 : PrintWord(Chr(64+PSatz.PbKorrNr));
           else PrintWord(Chr(64+j)+Chr(96+((PSatz.PbKorrNr-1) mod 26)+1)); // Aa
          end;
          SetSchrift(48,0,0,'Arial');
          if Sprache=1
            then st:=gx('967:DATE: ')
            else st:=gx('968:DATUM: ');
          d:=PSatz.PbDat;
          if PSatz.PbKorrNr<>0 then d:=PSatz.AbschlussDat;
          if d=0 then d:=DatumVali(Datum);
          PrintXY(48,9,st+Datumstri(d));
          if Sprache=1
            then st:=gx('969:PAGE ')
            else st:=gx('970:Seite ');
          // die Seitenzahl wird erst kurz vor Newpage gedruckt, um mit Maxunterseite sicher zu gehen
          //PrintXYR(80,9,st+Stri(Unterseite)+'/'+Stri(MaxUnterseite)); // vorher durchrechnen
          SetStyle(-1,0,0);

          SetSchrift(34,0,0,'');   // statt 36
          if MitLogo                                       {##}
            then
              begin
                y:=64.4; gr:=1.82;
                if FileExists(NormDirVz+'INTERAK1.BMP') and FileExists(NormDirVz+'INTERAK2.BMP')
                  then
                    begin
                      Bitmap:=TBitmap.Create;
                      Bitmap.LoadFromFile(NormDirVz+'INTERAK1.BMP');
                      //Bitmap:=GetJpegBitmap(NormDirVz+'INTERAK1.jpg',0,0); // Grafik in Originalgröße aus JPG laden
                      Bitmap.TransparentColor:=0;
                      if GrafikArt in [0,2]
                        then BildXYalternativ(1,y,Bitmap,gr);
                      if GrafikArt in [0,1]
                        then BildXY(1,y,Bitmap,gr);  // 2x ausgeben
                      Bitmap.Free;
                      Bitmap:=TBitmap.Create;
                      Bitmap.LoadFromFile(NormDirVz+'INTERAK2.BMP');
                      //Bitmap:=GetJpegBitmap(NormDirVz+'INTERAK2.jpg',0,0); // Grafik in Originalgröße aus JPG laden
                      Bitmap.TransparentColor:=0;
                      if GrafikArt in [0,2]
                        then BildXYalternativ(58,y,Bitmap,gr);
                      if GrafikArt in [0,1]
                        then BildXY(58,y,Bitmap,gr);  // 2x ausgeben
                      Bitmap.Free;
                      SetSchrift(24,0,0,'Arial');
                      if IntertekFlag=3
                        then  // bei PDF ab 1.3.2009 wg. neuem Geschäftspapier DAR-Logo zusätzlich
                          begin
                            zr1:=69.8; zr2:=70.5; zr3:=71.2;
                            SetSchrift(26,8,0,'FrutigerLTStd-Light');   // 8=Intertek-Systemfarbe
                            PrintXYreal(-3,zr1,'Intertek Food Services GmbH');
                            PrintXYreal(-3,zr2,'Olof-Palme-Straße 8');
                            PrintXYreal(-3,zr3,'28719 Bremen, Germany');
                            PrintXYreal(14,zr1,'Tel.: +49 421 65 727 1');
                            PrintXYreal(14,zr2,'Fax: +49 421 65 727 222');
                            if d <= Datumvali('28.08.2012')                     //MD 28.08.2012
                              then
                                Begin
                                  PrintXYreal(14,zr3,'applica@intertek.com');
                                  PrintXYreal(29,zr1,'Sitz Leinfelden- Echterdingen');
                                  PrintXYreal(29,zr2,'Registergericht Stuttgart, HRB 730938');
                                End
                              else                                              //MD 28.08.2012
                                begin                                           //MD 28.08.2012
                                  PrintXYreal(14,zr3,'food@intertek.com');      //MD 28.08.2012
                                  PrintXYreal(29,zr1,'Sitz Bremen');            //MD 28.08.2012
                                  PrintXYreal(29,zr2,'Registergericht Bremen, HRB 28046');    //MD 28.08.2012
                                end;
                            PrintXYreal(29,zr3,'USt-IdNr. DE185128973');
                            PrintXYreal(51.79,zr1,'Geschäftsführer');
                            if d <= Datumvali('28.08.2012') then
                            begin
                              PrintXYreal(51.79,zr2,'Dr. Heino Steinmetz');
                              if d <= Datumvali('31.12.2011') then PrintXYreal(51.79,zr3,'Dr. Jochen P. Zoller');    //MD 30.12.2011
                            end
                            else
                            begin
                              if d <= Datumvali('13.03.2016') then
                              begin
                                PrintXYreal(51.79,zr2,'Dr. Kurt-Peter Raezke');
                                PrintXYreal(51.79,zr3,'Rainer Mast');
                              end
                              else
                              begin
                                if d <= Datumvali('14.11.2016') then
                                begin
                                  PrintXYreal(51.79,zr2,'Jan-Jörg Müller-Seiler');
                                  PrintXYreal(51.79,zr3,' ');
                                end
                                else
                                begin
                                  if d <= Datumvali('31.05.2018') then
                                  begin
                                                    PrintXYreal(51.79,zr2,'Michael Jungnitsch');
                                                    PrintXYreal(51.79,zr3,' ');
                                  end
                                  else if d <= Datumvali('31.07.2019') then
                                  begin
                                                    PrintXYreal(51.79,zr2,'Graham Ritchie');
                                                    PrintXYreal(51.79,zr3,' ');
                                  end
                                  else
                                  begin
                                                    PrintXYreal(51.79,zr2,TKonfigData.StaticLadeCEO());
                                                    PrintXYreal(51.79,zr3,' ');
                                  end;
                                end;
                              end
                            end;



                            SetSchrift(18,8,0,'Arial');   // 8=Intertek-Systemfarbe
                            PrintXYreal(64,zr1,'Nach DIN EN ISO/IEC 17025 durch die');
                            PrintXYreal(64,zr1+0.4,'DAP Deutsches Akkreditierungssystem');
                            PrintXYreal(64,zr1+0.8,'Prüfwesen GmbH akkreditiertes Prüflabo-');
                            PrintXYreal(64,zr1+1.2,'ratorium. Die Akkreditierung gilt für die in');
                            PrintXYreal(64,zr1+1.6,'der Urkunde aufgeführten Prüfverfahren.');

                            y:=69.8; gr:=0.8;
                            Bitmap:=TBitmap.Create;
                            //Bitmap.LoadFromFile(NormDirVz+'DARLOGO.BMP');
                            Bitmap.LoadFromFile(NormDirVz+'AKKRLOGO.BMP');
                            //Bitmap:=GetJpegBitmap(NormDirVz+'INTERAK1.jpg',0,0); // Grafik in Originalgröße aus JPG laden
                            Bitmap.TransparentColor:=0;
                            if GrafikArt in [0,2]
                              then BildXYalternativ(79,y,Bitmap,gr);
                            if GrafikArt in [0,1]
                              then BildXY(79,y,Bitmap,gr);  // 2x ausgeben
                            Bitmap.Free;
                            SetSchrift(22,0,0,'Arial');
                            PrintXYreal(79,y+1.5,'DAP-PL-3552.00');
                          end;
                      SetSchrift(34,0,0,'Arial');
                    end
                  else
                    begin
                      st:=NormDirVz+'INTERAK.jpg';
                      Bitmap:=nil;
                      if FileExists(st)
                        then
                          begin
                            Bitmap:=GetJpegBitmap(st,0,0); // Grafik in Originalgröße aus JPG laden
                            if (Bitmap<>nil) and (Bitmap.Width=0) then FreeAndNil(Bitmap);
                          end;
                      if Bitmap=nil
                        then
                          begin
                            Bitmap:=TBitmap.Create;
                            Bitmap.LoadFromFile(NormDirVz+'INTERAK.BMP');
                          end;
                      if GrafikArt in [0,2]
                        then BildXYalternativ(1,y,Bitmap,gr);
                      if GrafikArt in [0,1]
                        then BildXY(1,y,Bitmap,gr);  // 2x ausgeben
                      Bitmap.Free;
                    end;
                SetSchrift(30,0,0,'Arial');
              end;                                         {##}
          if Fix.FixData.BarcodePb=1
            then
              begin
                st:=GetPiKey(PSatz.PbDat,PSatz.PbLfd);
                bm:=MakeBarcode('PB',st);
                SetSchrift(30,0,0,'');
                BildXYalternativ(71,11.5,bm,1.8);
                PrintXYreal(72,13.2,'');
                PrintXYR(80,-2,'2'+st);
                //PrintXYreal(72,13.2,'PB'+st);
                if PSatz.PaNr>0
                  then
                    begin
                      PrintXYreal(72,13.9,'');
                      PrintXYR(80,-2,'PA'+Stri(PSatz.PaNr));
                    end;
                bm.Free;
              end
            else trace(gx('971:PB ohne Barcode erstellt'));
        end;
    end;
   procedure Kommentarzeile(NurZaehlen:boolean; sh:ansistring);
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
   procedure UnterschriftTeil;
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
         fn:=NormDirVz+'Untersch\Unt'+Stri(nr)+'.DES';  //## verschlüsselte Unterschrift suchen
         if FileExists(fn)=false
           then       // nicht vorhanden, offene Bitmap suchen
             begin
               fn:=NormDirVz+gx('972:Untersch\Unt')+Stri(nr)+'.BMP';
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
               fn:=NormDirVz+'Untersch\Unt'+Stri(nr)+'.DES'; //##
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
               ZurInfo('Die verschlüsselte Datei '+fn+' wurde erstellt. Die Originaldatei kann gelöscht werden.');//##
               //fn:=NormDirVz+'Untersch\Unt'+Stri(nr)+'.BMP';
               //DeleteFile(fn);
             end;
         ms.Position:=0;
         bm:=TBitmap.Create;
         try
           bm.LoadFromStream(ms);
         except
           bm:=nil;
           ZurInfo(gx('973:Die Datei ')+fn+gx('974: ist keine passende Windows-Bitmap.'));
         end;
         ms.Free;
         y:=bm.Height/100;
         if IntertekFlag>0
           then Drucker.BildXYalternativ(1,57.2-y,bm,1.6)
           else Drucker.BildXYalternativ(1,60.9-y,bm,1.6);
         bm.Free;
       end;
   begin
     with Drucker do
       begin
         if IntertekFlag>0 then i:=58 else i:=61;
         if MitLogo=false  // ohne Unterschrift: Strich drucken 04.11.2005
           then RahmenXY(1,i+1,30,i,4,0,0);

         SetSchrift(40,0,0,'');
         st:=GetUnterschrift(UnterschriftNr);
         sh:=GetStringAbschnitt(st,0);

         if IntertekFlag>0 then i:=59 else i:=62;
         PrintXYreal(2,i+0.5,sh);
         SetStyle(0,0,1);
         SetSchrift(36,0,0,'');
         PrintXYreal(2,i+1.5,'');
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
         if MitLogo
           then UnterschriftBild(UnterschriftNr);
       end;
   end;
   procedure Anfangsteil(Schongedruckt:integer);
   var i,my,x1,x2,x3,x4 : integer;
       MinD,MaxD : TTag;
       r : real;
       st : string;
       ps1,psf,psz,pss,pso,psa,psb,psc,psl : string;
       Stl : TStringlist;
       Zusatz : ZusatzTextType;
       procedure AiAnfang;
       var i : integer;
       begin
        with Drucker do
        begin
         y:=20; my:=y;
         RahmenXY(1,y,81,y-1,2,0,0);
         SetSchrift(36,0,0,'');
         psa:=Strip(Data.Charge1);
         psb:=Strip(Data.Charge2);
         if Sprache=1
          then
            begin             // englisch
              SetStyle(1,0,0);
              PrintXY(2,y,gx('980:Our reference no.'));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('981:Product'));
              PrintXY(2,y+2,gx('982:Sample description / Batch'));
              x2:=25;
            end
          else
            begin
              SetStyle(1,0,0);
              PrintXY(2,y,gx('983:Unsere Proben-Nr. '));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('984:Produkt'));
              PrintXY(2,y+2,gx('985:Kennung / Charge'));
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
        end;
       end;
   begin
    with Drucker do
    begin
      StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
      if MitLogo then
      begin
        if PSatz.PBDat > DatumGeti(7,3,2017) then
        begin
          PrintLogo2017;
        end
        else
        begin
          PrintLogo;
        end;
      end;
      PrintKopf;
      if Schongedruckt>0
        then
          begin
            PrintNr:=15;
            y:=15;
            exit;
          end;
      //if FormularArt in [3,4]
      //  then begin AiAnfang; exit; end;
      MinD:=DatumVali(Datum); MaxD:=0;
      for i:=1 to MaxPruefAuftrag do
        if (Data.PruefAuftrag[i].Art>0) and (Data.PruefAuftrag[i].Status in [1,2])
          then
            begin
              if (PruefArr[i].Beginn.Dat>0) and (PruefArr[i].Beginn.Dat<MinD)
                then MinD:=PruefArr[i].Beginn.Dat;
              if (PruefArr[i].Ende.Dat>0) and (PruefArr[i].Ende.Dat>MaxD)
                then MaxD:=PruefArr[i].Ende.Dat;
            end;
      if MaxD=0 then MaxD:=MinD;

      psf:=Strip(KuSatz.Firma);
      psz:=Strip(KuSatz.Zusatz1);
      ps1:='';
      if Length(Strip(KuSatz.Zusatz2))>0
        then begin ps1:=psf; psf:=psz; psz:=Strip(KuSatz.Zusatz2); end; // neu ab 7.7.05
      pss:=Strip(KuSatz.Postfach);
      if Sprache=1 then psl:=Strip(LandausLandKz(KuSatz.LandKz, false))         //MD 03.12.2013
                   else psl:=Strip(LandausLandKz(KuSatz.LandKz, true));         //MD 03.12.2013

      pso:=Strip(Strip(KuSatz.PostfachPlz)+' '+Strip(KuSatz.Ort));
      if Length(pss)=0
        then
          begin
            pss:=Strip(KuSatz.KStrasse);
            pso:=Strip(Strip(KuSatz.Plz)+' '+Strip(KuSatz.Ort));
          end
        else pss:=gx('975:Postfach ')+pss;
      if Length(Strip(KuSatz.Berichtadresse.Firma))>0
        then
          begin
            ps1:='';
            psf:=Strip(KuSatz.Berichtadresse.Firma);
            psz:=Strip(KuSatz.Berichtadresse.Zusatz);
            pss:=Strip(KuSatz.Berichtadresse.Strasse);
            psl:=Strip(KuSatz.BeLand);
            pso:=Strip(Strip(KuSatz.Berichtadresse.Plz)+' '+Strip(KuSatz.Berichtadresse.Ort));
          end;
      if Length(psz)=0 then begin psz:=psf; psf:=ps1; ps1:=''; end; // erw.s.o. 7.7.05
      SetSchrift(30,0,0,'Arial');
      if Sprache=1
        then st:=gx('976:Client:')
        else st:=gx('977:Auftraggeber:');
      if Length(ps1)>0 then i:=12 else i:=13;
      PrintXY(2,i,st);
      SetSchrift(42,0,0,'Arial');
      SetStyle(1,0,0);
      r:=0;
      if Length(ps1)>0
        then PrintXYreal(2,12.9,ps1);
      if Length(psf)=0
        then r:=0.5
        else PrintXY(2,14,psf);
      PrintXYreal(2,15.1-r,psz);
      PrintXYreal(2,16.2-r,pss);
      if Length(psl)>0
        then
          begin
//            PrintXYreal(2,17.3-r,Ups(pso));
//            PrintXYreal(2,18.4-r,Ups(psl));
            PrintXYreal(2,17.3-r,pso);
            PrintXYreal(2,18.4-r,psl);
          end
        else
          begin
            PrintXYreal(2,17.3,pso);
          end;
      SetStyle(-1,0,0);
      SetSchrift(36,0,0,'');
      if Length(Strip(KuSatz.Telefax))>0
        then PrintXYR(80,15,gx('978:FAX: ')+Strip(KuSatz.Telefax));
      if Length(Strip(KuSatz.eMail))>0
        then PrintXYR(80,16,gx('979:E-Mail: ')+Strip(KuSatz.eMail));
      {if Length(Strip(PSatz.KundenAuftrag))>0
        then
          begin
            if Sprache=1 then st:='Your order no. ' else st:='Ihre Bestell-Nr. ';
            SetStyle(1,0,0);
            PrintXYR(80,17,st+Strip(PSatz.KundenAuftrag));
            SetStyle(-1,0,0);
          end;}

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
      if Sprache=1 then x4:=47 else x4:=52;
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
      while GetArialTextLen(36,1,0,0,psb)>x4/10 do Delete(psb,Length(psb),1);
      if Sprache=1
        then
           begin             // englisch
              SetStyle(1,0,0);
              PrintXY(2,y,gx('980:Our reference no.'));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('981:Product'));
              PrintXY(2,y+2,gx('982:Sample description / Batch'));
              x2:=25;
           end
        else
            begin
              SetStyle(1,0,0);
              PrintXY(2,y,gx('983:Unsere Proben-Nr. '));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('984:Produkt'));
              PrintXY(2,y+2,gx('985:Kennung / Charge'));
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
      if Sprache=1
        then
          begin             // englisch
            x1:=2; x2:=25; x3:=49; x4:=64;
            Stl[0]:=gx('986:Sample received on / transported by');
            Stl[1]:=gx('987:Sample temp. when received / stored');
            Stl[2]:=gx('988:Packaging / Quantity');
            Stl[3]:=gx('989:Seal');
            Stl[4]:=gx('990:Sampling by');
            Stl[5]:=gx('991:Start / End of analysis');
            calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
            sh:=Strip(ZuSatz.TextE);
            if Length(sh)>0 then sh:=gx('992: via ')+sh;
            Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
            Stl[7]:=Strip(Data.Temperatur);
            st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
            calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
            Stl[8]:=Strip(ZuSatz.TextE)+st;
            calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
            Stl[9]:=Strip(ZuSatz.TextE)+' '+Strip(Data.Siegelnummer);
            sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('993:Client');
            Stl[10]:=sh;
            Stl[11]:=DatumStri(MinD)+' / '+DatumStri(MaxD);
          end
        else
          begin
            x1:=2; x2:=19; x3:=42; x4:=64;
            Stl[0]:=gx('994:Probeneingang-/transport');
            Stl[1]:=gx('995:Probennahme durch');
            Stl[2]:=gx('996:Verpackung / Menge');
            Stl[3]:=gx('997:Verschlusssicherung');
            Stl[4]:=gx('998:Eingangs-/Lagertemperatur');
            Stl[5]:=gx('999:Beginn / Ende der Untersuchungen');
            calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
            sh:=Strip(ZuSatz.TextD);
            if Length(sh)>0 then sh:=gx('1000: per ')+sh;
            Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
            sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('1001:Auftraggeber');
            Stl[7]:=sh;
            st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
            calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
            Stl[8]:=Strip(ZuSatz.TextD)+st;
            calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
            Stl[9]:=Strip(ZuSatz.TextD)+' '+Strip(Data.Siegelnummer);
            Stl[10]:=Strip(Data.Temperatur);
            Stl[11]:=DatumStri(MinD)+' / '+DatumStri(MaxD);
          end;

          //KAF 18.09.2015
          if (Length(Stl[8]) > 37) then
          begin
            Stl[8]:=Copy(Stl[8], 0, 37);
          end;

      for i:=0 to 2 do
        begin
          PrintXY(x1,y+i,Stl[0+i]);
          PrintXY(x2-1,y+i,':');
          PrintXY(x2,y+i,Stl[6+i]);
          PrintXY(x3,y+i,Stl[3+i]);
          PrintXY(x4-1,y+i,':');
          PrintXY(x4,y+i,Stl[9+i]);
        end;
      y:=y+2;
      RahmenXY(1,y+1,81,y,2,0,0);
      Stl.Free;
    end;
   end;
begin
  IntertekFlag:=0;
  i:=PSatz.PbDat;
  if PSatz.PbKorrNr<>0 then i:=PSatz.AbschlussDat;
  if i>=DatumGeti(1,1,2009)
    then
      begin
        IntertekFlag:=1;
        if i>=DatumGeti(1,3,2009) then IntertekFlag:=2;
        if i>=DatumGeti(15,9,2009) then IntertekFlag:=3;
        for i:=1 to Paramcount do if ParamStr(i)='/I' then IntertekFlag:=3;  //##
      end
    else for i:=1 to Paramcount do if ParamStr(i)='/I' then IntertekFlag:=3; //##
  GrafikArt:=WFix.DruckerGrafikart[1];                  // für Laserausdrucke
  if MitLogo then GrafikArt:=WFix.DruckerGrafikart[2];  // für PDF-Ausdrucke
  GetKunde(KuNr,KuSatz);
  Sprache:=KuSatz.Sprache;  // vorläufig... könnte extern bestimmt werden

  New(PruefArr);
  LoadPruefArr(Data,PruefArr);

  Anfangsteil(0);                  // zählt die Seite nicht mehr hoch!
  with Drucker do
    begin
      ay:=0;
      for i:=1 to MaxPruefAuftrag do
        if (Data.PruefAuftrag[i].Art>0) and
           (Data.PruefAuftrag[i].Status in [1,2]) and
           (Data.PruefAuftrag[i].Art<>PSatz.Analyseart)
          then ay:=ay+1;
      if ay<12 then y:=y+1;
      y:=y+2;
      Unterseite:=1;
      if ay>18 then MaxSeitenzahl:=2 else MaxSeitenzahl:=1;
      if Sprache=1
        then st:=gx('1002:PAGE ')
        else st:=gx('1003:Seite ');
      SetSchrift(48,0,0,'Arial');
      PrintXYR(80,9,st+Stri(Unterseite)+'/'+Stri(MaxSeitenzahl)); // zum Schluß drucken, immer richtig
      if MaxSeitenzahl>1 then y:=y+2;
      if Sprache=1
        then st:=gx('1004:SUMMARY EVALUATION')
        else st:=gx('1005:ZUSAMMENFASSENDE BEURTEILUNG');
      SetSchrift(48,0,0,'');
      SetStyle(1,0,0);
      PrintXY(2,y,st);
      SetStyle(-1,0,0);
      if Sprache=1
        then
          begin
            PrintWord(gx('1006: of analyses rendered according to your order by e-mail'));
            y:=y+1;
            d:=Data.PiDat;
            for i:=1 to MaxPruefAuftrag do
              if (Data.PruefAuftrag[i].Art>0) and
                 (Data.PruefAuftrag[i].Art=PSatz.Analyseart)
                then d:=PruefArr[i].Beginn.Dat;  // hier wird das Auftragsdatum eingetragen
            PrintXYreal(2,y+0.5,gx('1007:dated ')+DatumStri(d));
          end;
      if MaxSeitenzahl>1 then y:=y+5 else
      if ay<=3 then y:=y+5 else
      if ay<6 then y:=y+2 else
      y:=y+2;
      if Sprache=1
        then st:=gx('1008:Regarding the examined parameters')
        else st:=gx('1009:Hinsichtlich der untersuchten Parameter');
      SetSchrift(44,0,0,'');
      PrintXY(2,y,st);
      y:=y+2;
      SetSchrift(40,0,0,'');
      SetStyle(1,0,0);
      if Sprache=1
        then st:=gx('1010:Parameter')
        else st:=gx('1011:Parameter');
      PrintXY(28,y,st);
      if Sprache=1
        then PrintXY(6,y,gx('1012:Analysis Report No'))
        else PrintXY(7,y,gx('1013:Prüfbericht Nr.'));
      SetStyle(-1,0,0);
      PrintNr:=y;
      RahmenXY(1,PrintNr,80,PrintNr,4,0,0);
      //mx:=ay;
     { if false and (ay>12)
        then
          begin
            j:=12;
            //j:=ay div 2;
            //if odd(ay) then j:=j+1;
            for i:=1 to j do
              RahmenXY(1,PrintNr,40,PrintNr+i,1,0,0);
            RahmenXY(1,PrintNr,26,PrintNr+j,1,0,0);
            RahmenXY(1,PrintNr,40,PrintNr+j,4,0,0);
            {for i:=j+1 to ay do
              RahmenXY(41,PrintNr,80,PrintNr+i-j,1,0,0);
            RahmenXY(41,PrintNr,66,PrintNr+j,1,0,0);
            RahmenXY(41,PrintNr,80,PrintNr+j,4,0,0);}
     {     end
        else
          begin
            j:=ay;
            for i:=1 to ay do
              RahmenXY(1,PrintNr,80,PrintNr+i,1,0,0);
            RahmenXY(1,PrintNr,26,PrintNr+ay,1,0,0);
            RahmenXY(1,PrintNr,80,PrintNr+ay,4,0,0);
          end;}
      y:=y+1;
      mx:=y-1;
      EndeDat:=Data.PiDat;
      ay:=0; ge:=1;
      for i:=1 to MaxPruefAuftrag do
        if (Data.PruefAuftrag[i].Art>0) and
           (Data.PruefAuftrag[i].Status in [1,2]) and
           (Data.PruefAuftrag[i].Art<>PSatz.Analyseart)
          then
            begin
              if Data.PruefAuftrag[i].PruefErgebnis in [1..3]
                then ge:=max(ge,Data.PruefAuftrag[i].PruefErgebnis)
                else ge:=0;
              ay:=ay+1;
              if (ay>12) and (MaxSeitenzahl>1)
                then
                  begin
                    RahmenXY(1,mx,80,y-1,4,0,0);
                    PrintNewpage;
                    Anfangsteil(0);
                    if Sprache=1
                      then st:=gx('1014:PAGE ')
                      else st:=gx('1015:Seite ');
                    SetSchrift(48,0,0,'Arial');
                    Unterseite:=Unterseite+1;
                    PrintXYR(80,9,st+Stri(Unterseite)+'/'+Stri(MaxSeitenzahl));
                    y:=28;
                    SetSchrift(40,0,0,'');
                    if Sprache=1
                      then st:=gx('1016:Forsetzung von Seite 1')
                      else st:=gx('1017:Forsetzung von Seite 1');
                    PrintXY(2,y,st);
                    y:=y+2;
                    SetSchrift(40,0,0,'');
                    SetStyle(1,0,0);
                    if Sprache=1
                      then st:=gx('1018:Parameter')
                      else st:=gx('1019:Parameter');
                    PrintXY(28,y,st);
                    if Sprache=1
                      then PrintXY(6,y,gx('1020:Analysis Report No'))
                      else PrintXY(7,y,gx('1021:Prüfbericht Nr.'));
                    SetStyle(-1,0,0);
                    PrintNr:=y;
                    mx:=PrintNr;
                    RahmenXY(1,mx,80,y,4,0,0);
                    RahmenXY(1,mx,26,y,1,0,0);
                    PrintNewline;
                    ay:=0;
                    y:=PrintNr;
                  end;
              GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
              if PruefArr[i].Ende.Dat>EndeDat
                then EndeDat:=PruefArr[i].Ende.Dat;  // größtmögliches Datum suchen
              if Sprache=1
                then st:=Strip(AnSatz.LangtextE)
                else st:=Strip(AnSatz.LangtextD);  // hier Sprachen?
              sh:=GetPiKey(Data.PruefAuftrag[i].PbDat,Data.PruefAuftrag[i].PbLfd);
              if true //ay<=j
                then
                  begin
                    PrintXY(28,y,st);
                    PrintXY(8,y,sh);
                    j:=ay;
                    RahmenXY(1,mx,80,y,1,0,0);
                    RahmenXY(1,mx,26,y,1,0,0);
                  end
                else
                  begin
                    PrintXY(42,y,st);
                    PrintXY(68,y,sh);
                  end;
              //if (i=j) and (j<>mx) then y:=y-j;  // wieder oben anfangen
              y:=y+1;
            end;
      RahmenXY(1,mx,80,y-1,4,0,0);
      //if (j<ay) and odd(ay) then y:=y+1;  // ein Leerfeld rechts unten
      SetSchrift(44,0,0,'');
      case ge of //Data.Gesamtergebnis of
        1,2 : if Sprache=1
                then st:=gx('1022:the sample corresponds to the legal regulations.')
                else st:=gx('1023:entspricht die untersuchte Probe den gesetzlichen Bestimmungen.');
        3   : if Sprache=1
                then st:=gx('1024:the sample does not correspond to the legal regulations.')
                else st:=gx('1025:entspricht die untersuchte Probe nicht den gesetzlichen Bestimmungen.');
        else st:=gx('1026:ist das Ergebnis noch nicht festgelegt.');
      end;
      y:=y+1;
      PrintXY(2,y,st);
      if Sprache=1
        then             // zusätzlich ab 29.04.08
          begin
            y:=y+2;
            PrintXY(2,y,gx('1027:These examinations were finished on ')+DatumStri(EndeDat));
          end;
      PrintNr:=y+1;
      SetSchrift(40,0,0,'');
      Stl:=TStringlist.Create;
      GetStlFromBuffer(PSatz.Beurteilung,Sizeof(PSatz.Beurteilung),Stl);
      if Stl.Count>0
        then
          begin
            CheckInsertFile(Stl);
            if Stl.Count>0
              then            // Bemerkungen andrucken
                begin
                  ayr:=PrintNr;
                  lsh:='';
                  for i:=0 to Stl.Count-1 do
                    begin
                      if Length(Stl[i])=0
                        then
                          begin
                            if Length(lsh)=0
                              then ayr:=ayr+0.8    // durch Leerzeile auch Abschnitt einbauen
                              else Kommentarzeile(false,lsh);
                            lsh:='';
                          end
                        else lsh:=lsh+' '+LStrip(Stl[i]);
                      k:=Pos('|',lsh);
                      if k>0
                        then
                          begin
                            Kommentarzeile(false,Copy(lsh,1,k-1));
                            Delete(lsh,1,k);
                          end;
                    end;
                  if Length(lsh)>0
                    then Kommentarzeile(false,lsh);
                  ay:=ValNr(Strr(ayr-0.3))+1;  // letzte geschriebene Zeile unterstreichen
                  PrintNr:=ay+1;
                end;

          end;
      Stl.Free;
      y:=PrintNr;
      y:=y+2;
      if y<50 then y:=y+1;
      PrintNr:=y;
      RahmenXY(1,PrintNr,80,PrintNr+1,4,0,0);
      if Sprache=1
        then
          begin
            st:=gx('1028:This document may only be reproduced in full. The results given herein apply to the submitted');
            sh:=gx('1029:sample only.');
          end
        else
          begin
            st:=gx('1030:Der Prüfbericht darf nur vollständig vervielfältigt werden. Das Prüfergebnis bezieht sich');
            sh:=gx('1031:ausschließlich auf die dieser Untersuchung zugrundeliegende Probe.');
          end;
      while GetArialTextLen(40,0,0,0,st)<6.4 do st:=' '+st+' ';
      while GetArialTextLen(40,0,0,0,sh)<6.4 do sh:=' '+sh+' ';
      PrintXY(1,-1,st);
      PrintNewline;
      PrintXY(1,-1,sh);
      UnterschriftTeil;

      Dispose(PruefArr);
      PrintNewpage;
    end;
end;
//MD 15.04.2013 Beginn
procedure DruckeSammelPruefBerichtSub(FormularArt:integer; KuNr:integer; MaxSeitenzahl:integer;
                             var Data   : ProbenType;
                             var Drucker: TDru;
                             MitKopf    : Boolean);
var i,y,yy,Len,j,k,mk,Sprache,mx,hx : integer;
    GrafikArt : integer;
    AnzahlPAs : Integer;
    Formular1,Formular2 : integer;
    st,sh,ps1,psf,psz,pss,pso,psl,sth : astring;
    lsh : ansistring;
    UnterschriftBilddatei,Hochzahl : string;
    FortsetzungFolgt : string;
    ry : real;
    ErgebnisStl : TStringlist;
    LegendeStl : TStringlist;
    UnterschriftStl : TStringlist;
    MethodenStl : TStringlist;
    Stlh : TStringList;                                                          //MD 12.10.2012
    ErgebnisYAnz : real;
    LegendeYAnz : real;
    UnterschriftYAnz : real;
    Wert: real;                                                                 //MD 28.11.2011
    UnterschriftY,UnterschriftDy : real; // 0=unter dem Text, Abstand
    UnterschriftBildFlag : boolean;

    MethodenAcc : array [1..MaxPruefItems] of byte;  // 1=akkreditiert
    ParaFix : ParaFixType;
    ParaVar : ParaVarType;
    ParaWer : ParaWerType;
    fsp : TFilestream;
    MerkSt1,MerkSt2,MerkSt3 : string;
    LStatz  : Kundentype;

    b,bn,KopfFlag,ok18 : boolean;
    //bzarr : array [1..MaxPruefItems] of byte;
    Warr :  array [1..MaxPruefItems] of TWarr;
    //IntertekFlag : integer;
    Unterseite : integer;
    Cnt : array [0..4] of integer;
    hAnSatz : AnalyseType;
    KuSatz,OrgKuSatz : KundenType;
    PSatz : PruefType;
    AnSatz : AnalyseType;
    Struktur : StrukturType;
    Ergebnis : ErgebnisType;
    Methode : MethodeType;
    iStl,Stl : TStringlist;
    PollenStl : TStringlist;
    VerfahrenStl: TStringlist;
    PAStl: TStringlist;
    AddrY,PageY,AnalyseY,AnalyseEndY : real;
    MerkPBDatum : TTag;
    HilfsPBSatz : PruefType;

    procedure PrintKopf;
    var st,sh : string;
        bm : TBitmapw;
    begin
      //if FormularArt in [3,4] then begin PrintAiKopf; exit; end; //keine AI bei Sammelprüfbericht
      Unterseite:=Unterseite+1;
      with Drucker do
        begin
          SetSchrift(50,0,0,'Arial');
          SetStyle(1,0,0);
          if Sprache=1
            then st:=gx('677:ANALYSIS REPORT No. ')
            else st:=gx('678:PRÜFBERICHT Nr. ');    // kürzer, für Archivierungssystem 24.01.07
          st:= st + 'SB';
          sh:='';
          case Data.SPBVers of
           0 : ;
           1..26 : sh:='-'+Stri(Data.SPBVers)
          end;

          PruefPB(PSatz,Ansatz);
          PrintXYreal(2,PageY,st+GetPiKey(Data.PiDat,Data.PiLfd)+sh);

          SetSchrift(48,0,0,'Arial');
          if Sprache=1
            then st:=gx('679:DATE: ')
            else st:=gx('680:DATUM: ');
          PrintXYreal(48,PageY,st+Datumstri(Data.SPB_Dat));                     //Der SPB erhält das Datum der letzten Erstellung
          SetStyle(-1,0,0);
          if Sprache=1
            then st:=gx('681:PAGE ')
            else st:=gx('682:Seite ');
          PrintXYreal(80,PageY,'');
          PrintXYR(80,-2,st+Stri(Unterseite)+'/'+Stri(MaxSeitenzahl));

          SetSchrift(34,0,0,'');   // statt 36

          if Fix.FixData.BarcodePb=1
            then
              begin
                st:=GetPiKey(Data.PiDat,Data.PiLfd);
                //st:=Rights('0000'+Stri(sonstig.DatumToScanDatum(PSatz.PbDat)),4)+Copy(st,7,4); nicht umsetzen
                bm:=MakeBarcode('PI',st);                                       // Wenn Barcode dann PINr -> SPB- Nummer
                SetSchrift(30,0,0,'');
                if GrafikArt in [0,2]
                  then BildXYalternativ(71,PageY+2.5,bm,1.8);
                if GrafikArt in [0,1]
                  then BildXY(71,PageY+2.5,bm,1.8);  //ist nicht besser, 7.1.2009 Willers (Blankenship)
                PrintXYreal(72,PageY+4.2,'');
                PrintXYR(80,-2,'1'+st);  //PINr als Barcode Unterschrift
//                if PSatz.PaNr>0                                               //keine PA- Nummer bei SPB
//                  then
//                    begin
//                      PrintXYreal(72,PageY+4.9,'');
//                      PrintXYR(80,-2,cxPA+Stri(PSatz.PaNr));
//                    end;
                bm.Free;
              end
            else trace(gx('683:PB ohne Barcode erstellt'));
        end;
    end;

    procedure BriefkopfInterpreter(var Stl:TStringlist; var Drucker:TDru); {##}
    var i,z : integer;
        LeftFlag,b1,b2 : boolean;
        x,y,dy,Stretchfaktor : real;
        Color,Gross,Style,Dick,Art,x1,x2,y1,y2 : integer;
        st,sh,Schrift,ImageName : string;
        Bitmap : Graphics.TBitmap;
    begin {BriefkopfInterpreter}
      LeftFlag:=true; Color:=0; Gross:=40; Style:=0; x:=1; y:=1; dy:=1;
      StretchFaktor:=4;
      Schrift:='COURIER NEW';
      Drucker.SetSchrift(40,0,0,'COURIER NEW');
      Drucker.SetStyle(-1,-1,-1);
      for z:=0 to Stl.Count-1 do
      begin
       st:=Stl[z];
       if Lefts(st,1)='#'
        then
          begin
            Delete(st,1,1);
            sh:=Strip(Ups(st));
            b1:=false; b2:=false;
            ImageName:='';
            while Length(sh)>0 do
             begin
              sh:=Strip(sh);
              i:=Pos(';',sh); if i=0 then i:=Length(sh)+1;
              st:=Copy(sh,1,i-1);
              Delete(sh,1,i);
              if Lefts(st,3)='XR='    then begin LeftFlag:=false; x:=Valr(Copy(st,4,15)); end;
              if Lefts(st,2)='X='     then begin LeftFlag:=true; x:=Valr(Copy(st,3,15)); end;
              if Lefts(st,2)='Y='     then y:=Valr(Copy(st,3,15));
              if Lefts(st,3)='DY='    then dy:=Valr(Copy(st,4,15));
              if Lefts(st,6)='COLOR=' then begin b1:=true; Color:=Vali(Copy(st,7,8)); end;
              if Lefts(st,2)='G='     then begin b1:=true; Gross:=Vali(Copy(st,3,3)); end;
              if Lefts(st,5)='TYPE='  then begin b1:=true; Schrift:=Copy(st,6,40); end;
              if Lefts(st,8)='STRETCH=' then StretchFaktor:=Valr(Copy(st,9,10));
              if Lefts(st,5)='BILD='  then ImageName:=Strip(Copy(st,6,50));
              if Lefts(st,6)='STYLE='
                then
                  begin
                    Style:=0; b2:=true;
                    if Pos('B',Copy(st,7,3))>0 then Style:=Style or 1;
                    if Pos('U',Copy(st,7,3))>0 then Style:=Style or 2;
                    if Pos('I',Copy(st,7,3))>0 then Style:=Style or 4;
                  end;
              if Lefts(st,7)='RAHMEN='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.RahmenXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,6)='LINIE='
                then
                  begin
                    Delete(st,1,6);
                    i:=Pos(',',st); x1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); x2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.DrawXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,7)='FLÄCHE='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Drucker.RechteckXY(x1,y1,x2,y2,Color);
                  end;
              if Lefts(st,9)='POSITION='
                then
                  begin
                    Delete(st,1,9);
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AddrY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);          // 12
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AnalyseY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);       // 20
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AnalyseEndY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);    // 65
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    PageY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);          // 9
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);  // 0
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftDY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i); // 7
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftBildFlag:=ValNr(Copy(st,1,i-1))=1; if i>0 then Delete(st,1,i); // 1
                    //i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                  end;
             end;
            if b1 then Drucker.SetSchrift(Gross,Color,0,Schrift);
            if b2
              then
                begin
                  Drucker.SetStyle(-1,-1,-1);
                  if (Style and 1)>0 then Drucker.SetStyle(1,0,0);
                  if (Style and 2)>0 then Drucker.SetStyle(0,1,0);
                  if (Style and 4)>0 then Drucker.SetStyle(0,0,1);
                end;
            if Length(ImageName)>0
              then
                begin
                  try
                    if Ups(Rights(ImageName,4))='.JPG'
                      then
                        try
                          Bitmap:=GetJpegBitmap(NormDirVz+ImageName,0,0) // Grafik in Originalgröße aus JPG laden
                        except
                          Bitmap:=nil;  // es gibt kein Bild
                        end
                      else
                        begin
                          Bitmap:=nil;
                          if FileExists(NormDirVz+ImageName)
                            then
                              try
                                Bitmap:=TBitmap.Create;
                                Bitmap.LoadFromFile(NormDirVz+ImageName)
                              except
                                FreeAndNil(Bitmap);
                              end;
                        end;
                    if Assigned(Bitmap)
                      then
                        begin
                          if GrafikArt in [0,2]
                            then Drucker.BildXYalternativ(x,y,Bitmap,StretchFaktor);
                          if GrafikArt in [0,1]
                            then Drucker.BildXY(x,y,Bitmap,StretchFaktor);
                        end;
                  finally
                    if Assigned(Bitmap) then Bitmap.Free;
                  end;
                end;
          end
        else
          begin
            if LeftFlag
              then Drucker.PrintXYreal(x,y,st)
              else
                begin
                  Drucker.PrintXYreal(x+1,y,'');
                  Drucker.PrintXYR(-1,-2,st);
                end;
            y:=y+dy;
          end;
      end;
    end; {BriefkopfInterpreter}


   procedure Anfangsteil(Folgeseite:boolean);
   var i,my,x1,x2,x3,x4 : integer;
       st : string;
       psa,psb : string;
       r : real;
       Stl : TStringlist;
       ZuSatz : ZusatzTextType;
       LSatz : Kundentype;                                                      //MD 01.11.2011
   begin {Anfangsteil}
    with Drucker do
    begin
      StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
      if Folgeseite=false then i:=Formular1 else i:=Formular2;
      Stl:=TStringlist.Create;
      LoadKopfText(Stl,i);
      BriefkopfInterpreter(Stl,Drucker);   // setzt auch die Zeilenvariablen als Definition neu
      Stl.Free;

      PrintKopf;
      if Folgeseite
        then
          begin
            PrintNr:=15;
            y:=15;  // wird für Rahmen als obere Zeile verwendet
            ry:=y;
            exit;
          end;

      if not(FormularArt in [3,4])  // nicht bei AI
      then
      begin
// hier noch einmal über die Kundennummer nachdenken ####
      psf:=Strip(KuSatz.Firma);
      psz:=Strip(KuSatz.Zusatz1);
      ps1:='';
      if Length(Strip(KuSatz.Zusatz2))>0
        then begin ps1:=psf; psf:=psz; psz:=Strip(KuSatz.Zusatz2); end; // neu ab 7.7.05
      pss:=Strip(KuSatz.Postfach);
      if Sprache=1 then psl:=Strip(LandausLandKz(KuSatz.LandKz, false))         //MD 03.12.2013
                   else psl:=Strip(LandausLandKz(KuSatz.LandKz, true));         //MD 03.12.2013

      pso:=Strip(Strip(KuSatz.PostfachPlz)+' '+Strip(KuSatz.Ort));
      if Length(pss)=0
        then
          begin
            pss:=Strip(KuSatz.KStrasse);
            pso:=Strip(Strip(KuSatz.Plz)+' '+Strip(KuSatz.Ort));
          end
        else pss:=gx('684:Postfach ')+pss;
      if Length(Strip(KuSatz.Berichtadresse.Firma))>0
        then
          begin
            ps1:='';
            psf:=Strip(KuSatz.Berichtadresse.Firma);
            psz:=Strip(KuSatz.Berichtadresse.Zusatz);
            pss:=Strip(KuSatz.Berichtadresse.Strasse);
            psl:=Strip(KuSatz.BeLand);
            pso:=Strip(Strip(KuSatz.Berichtadresse.Plz)+' '+Strip(KuSatz.Berichtadresse.Ort));
          end;
      if Length(psz)=0 then begin psz:=psf; psf:=ps1; ps1:=''; end; // erw.s.o. 7.7.05
      SetSchrift(30,0,0,'Arial');
      if Sprache=1
        then st:=gx('685:Client:')
        else st:=gx('686:Auftraggeber:');
      if Length(ps1)>0 then ry:=AddrY else ry:=AddrY+1;
      PrintXYreal(2,ry,st);
      SetSchrift(42,0,0,'Arial');
      SetStyle(1,0,0);
      r:=0;
      if Length(ps1)>0
        then PrintXYreal(2,ry+0.9,ps1);
      if Length(psf)=0
        then r:=0.5
        else PrintXYreal(2,ry+2,psf);
      PrintXYreal(2,ry+3.1-r,psz);
      PrintXYreal(2,ry+4.2-r,pss);
      if Length(psl)>0
        then
          begin
//            PrintXYreal(2,ry+5.3-r,Ups(pso));
//            PrintXYreal(2,ry+6.4-r,Ups(psl));
            PrintXYreal(2,ry+5.3-r,pso);
            PrintXYreal(2,ry+6.4-r,psl);
          end
        else
          begin
            PrintXYreal(2,ry+5.3,pso);
          end;
      SetStyle(-1,0,0);
      SetSchrift(36,0,0,'');
      if Length(Strip(KuSatz.Telefax))>0
        then PrintXYR(80,15,gx('687:FAX: ')+Strip(KuSatz.Telefax));
      if Length(Strip(KuSatz.eMail))>0
        then PrintXYR(80,16,gx('688:E-Mail: ')+Strip(KuSatz.eMail));
      if Length(Strip(PSatz.KundenAuftrag))>0
        then
          begin
            if Sprache=1 then st:=gx('689:Your order no. ') else st:=gx('690:Ihre Bestell-Nr. ');
            SetStyle(1,0,0);
            PrintXYR(80,17,st+Strip(PSatz.KundenAuftrag));
            SetStyle(-1,0,0);
          end;
      end;  // nicht bei AI
// vorheriger Programmteil setzt glütige KuNr voraus -> ggf. überarbeiten ####
      y:=20; my:=y;
      RahmenXY(1,y,81,y-1,2,0,0);
      SetSchrift(36,0,0,'');
      psa:=Strip(Data.Charge1);
      psb:=Strip(Data.Charge2);
      if Length(psa)=0 then begin psa:=psb; psb:=''; end;
      if Sprache=1 then x4:=47 else x4:=52;

      yy:=0;  // psa muss immer belegt sein
      if Length(psb)>0 then yy:=yy+1;
      while GetArialTextLen(36,1,0,0,psa)>x4/10 do Delete(psa,Length(psa),1);
      while GetArialTextLen(36,1,0,0,psb)>x4/10 do Delete(psb,Length(psb),1);  // length(psb) statt (psa) ES 11.07.2011

      if Sprache=1
        then
           begin             // englisch
              SetStyle(1,0,0);
              PrintXY(2,y,gx('691:Our reference no.'));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('692:Product'));
              PrintXY(2,y+2,gx('693:Sample description / Batch'));
              x2:=25;
           end
        else
            begin
              SetStyle(1,0,0);
              PrintXY(2,y,gx('694:Unsere Proben-Nr. '));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('695:Produkt'));
              PrintXY(2,y+2,gx('696:Kennung / Charge'));
              x2:=19;
            end;

      SetStyle(1,0,0);
      PrintXY(x2,y,cxPI+GetPiKey(Data.PIDat,Data.PiLfd));
      SetStyle(-1,0,0);
      PrintXY(x2,y+1,Strip(Data.Produkt));
      SetStyle(1,0,0);
      PrintXY(x2,y+2,psa);
      if yy>=1 then PrintXY(x2,y+3,psb);
      SetStyle(-1,0,0);
      y:=y+yy+3;
      for i:=my to y-1 do PrintXY(x2-1,i,':');

      if FormularArt in [3,4]
      then    // nur bei AI
        begin
          RahmenXY(1,y+1,81,y,2,0,0);
          y:=y+1;
        end
      else    // nicht bei AI
      begin
      Stl:=TStringlist.Create;
      for i:=0 to 12 do Stl.Add('');  // alle Felder als Leerfelder anlegen
      SetSchrift(30,0,0,'');
      if Sprache=1
        then
          begin             // englisch
            x1:=2; x2:=25; x3:=49; x4:=64;
            Stl[0]:=gx('697:Sample received on / transported by');
            Stl[1]:=gx('698:Sample temp. when received / stored');
            Stl[2]:=gx('699:Packaging / Quantity');
            Stl[3]:=gx('700:Seal');
            Stl[4]:=gx('701:Sampling');
            {--07.07.2017 XF - MK & YG möchten das nicht mehr....
            if Length(strip(Data.IntFirma)) > 0                                 //MD 07.02.2012
              then Stl[4]:= Stl[4] + ' / ' + gx('5550:Shipment');               //MD 07.02.2012
            }
            Stl[5]:=gx('702:Start / End of analysis');
            calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
            sh:=Strip(ZuSatz.TextE);
            if Length(sh)>0 then sh:=gx('703: via ')+sh;
            Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
            Stl[7]:=Strip(Data.Temperatur);
            st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
            calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
            Stl[8]:=Strip(ZuSatz.TextE)+st;
            calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
            Stl[9]:=Strip(ZuSatz.TextE)+' '+Strip(Data.Siegelnummer);
            sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('704:Client');
            {--07.07.2017 XF - MK & YG möchten das nicht mehr....
            if Length(strip(Data.IntFirma))>0                                   //MD 07.02.2012
              then sh:=sh + ' / ' + copy(strip(Data.IntFirma),1,15);            //MD 07.02.2012
            }
            Stl[10]:=sh;
            if PSatz.Ende.Dat=0 then PSatz.Ende.Dat:=PSatz.Beginn.Dat;
            if PSatz.Ende.Dat>0
              then Stl[11]:=DatumStri(PSatz.Beginn.Dat)+' / '+DatumStri(PSatz.Ende.Dat);
          end
        else
          begin
            x1:=2; x2:=19; x3:=46; x4:=68;                                      //MD 16.12.2011
            Stl[0]:=gx('705:Probeneingang-/transport');
            Stl[1]:=gx('706:Probennahme durch');
            Stl[2]:=gx('707:Verpackung / Menge');
            Stl[3]:=gx('708:Verschlusssicherung');
            Stl[4]:=gx('709:Eingangs-/Lagertemperatur');
            {--07.07.2017 XF - MK & YG möchten das nicht mehr....
            if Length(strip(Data.IntFirma)) > 0                                 //MD 07.02.2012
              then Stl[4]:= Stl[4] + ' / ' + gx('5551:Versand');                //MD 07.02.2012
            }
//            Stl[5]:=gx('710:Beginn / Ende der Untersuchungen');
            calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
            sh:=Strip(ZuSatz.TextD);
            if Length(sh)>0 then sh:=gx('711: per ')+sh;
            Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
            sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('712:Auftraggeber');
            {--07.07.2017 XF - MK & YG möchten das nicht mehr....
            if Length(Data.IntFirma)=0                                          //MD 07.02.2012
              then sh:=sh + ' / ' + copy(strip(Data.IntFirma),1,15);            //MD 07.02.2012
            }
            Stl[7]:=sh;
            st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
            calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
            Stl[8]:=Strip(ZuSatz.TextD)+st;
            calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
            Stl[9]:=Strip(ZuSatz.TextD)+' '+Strip(Data.Siegelnummer);
            Stl[10]:=Strip(Data.Temperatur);
            if PSatz.Ende.Dat=0 then PSatz.Ende.Dat:=PSatz.Beginn.Dat;
//            if PSatz.Ende.Dat>0
//              then Stl[11]:=DatumStri(PSatz.Beginn.Dat)+' / '+DatumStri(PSatz.Ende.Dat);
          end;

          //KAF 18.09.2015
          if (Length(Stl[8]) > 37) then
          begin
            Stl[8]:=Copy(Stl[8], 0, 37);
          end;

      for i:=0 to 2 do
        begin
          PrintXY(x1,y+i,Stl[0+i]);
          PrintXY(x2-1,y+i,':');
          PrintXY(x2,y+i,Stl[6+i]);
          PrintXY(x3,y+i,Stl[3+i]);
          PrintXY(x4-1,y+i,':');
          PrintXY(x4,y+i,Stl[9+i]);
        end;
      y:=y+2;
      RahmenXY(1,y+1,81,y,2,0,0);
      Stl.Free;
      end;  // nicht bei AI

      //my:=y+2;  // 12.03.08 Platz einsparen
      y:=y+2;

    end;
   end; {Anfangsteil}

   function UnterAkkreditiert(Zeile:integer; var Hochzahl:string) : string;
   var i,k : integer;
       st : string;
       Lsatz : KundenType;                                                      //MD 01.11.2011
       ParaFix : ParaFixType;
   begin {UnterAkkreditiert}
     Result:=''; Hochzahl:='';
     Getliefer(PSatz.UnterauftragWer,LSatz);
     if PSatz.Messwert[zeile].FixListItem > 0
       then
         begin
           getParaFix(AnSatz.Teil[zeile].FixListeNr,PSatz.Messwert[zeile].FixListItem,ParaFix);
         end;

     if (PSatz.Unterauftrag=1) and (LSatz.Partner = 0)and TAnalysenManager.StaticCheckUnterauftrag(Ansatz.Nummer)then begin
         if Sprache=1 then
            Result:=Result+gx('749: (S)')
         else
           Result:=Result+gx('750: (U)');
     end;

     if (AnSatz.Teil[Zeile].MethodeNr>0) or (AnSatz.Teil[Zeile].AltMethodeNr>0) //MD 06.11.2012
       then
         begin
           if MethodenAcc[Zeile]=1
             then Result:=Result+gx('751: (a)')
             else Result:=Result+gx('752: (na)');
           for i:=0 to MethodenStl.Count-1 do
             if (ValNr(MethodenStl[i])=AnSatz.Teil[Zeile].MethodeNr) or
                (ValNr(MethodenStl[i])=AnSatz.Teil[Zeile].AltMethodeNr) or
                ((ValNr(MethodenStl[i])=Parafix.Methode) and (PSatz.Messwert[zeile].FixListItem > 0)) or
                ((ValNr(MethodenStl[i])=Parafix.AltMethodeNr) and (PSatz.Messwert[zeile].FixListItem > 0))    //MD 06.11.2012
               then
                 begin
                   st:=MethodenStl[i];
                   k:=Pos('A',st);
                   if k>0
                     then
                       begin
                         k:=ValNr(Copy(st,k+1,2));
                         if k>0
                           //then Result:=Result+' ('+Chr(64+k)+')';
                           then Hochzahl:=' '+Stri(k);
                       end;
                   break; // fertig, gefunden, entschieden
                 end;
         end;
   end; {UnterAkkreditiert}


   procedure DruckArray_zusammenstellen;
   var I, I1: Integer;
   begin {DruckArray_zusammenstellen}
    for i:=1 to MaxPruefItems do
      if (Length(Strip(AnSatz.Teil[i].BezeichnungD))>0) or
         ((AnSatz.Teil[i].FixListeNr>0) and (PSatz.Messwert[i].FixListItem>0))
        then
          begin
// MD 16.09.2011 Beginn
// Unabhängig von der Einstellung in der Analysenart "nur eingetragene Werte drucken" sollen die Ergebnisse der Sensorikparameter
// (erkennbar an dem Feld Formel "Z0" bis "Zx") je Parameter zusammengefasst werden
            st:=Strip(AnSatz.Teil[i].Formel);
            j:=Pos('Z',st);
            if (j>0) and
               (((PSatz.Messwert[i].FixListItem>0) and (AnSatz.Teil[i].FixListeNr>0)) or
                (PSatz.Messwert[i].VarListItem>0) or
                (PSatz.Messwert[i].WerListItem>0) or
                (PSatz.Messwert[i].Wert<>0)
               )
               then
                  begin
                    OpenParaWer(AnSatz.Teil[i].WerListeNr,fsp);
                    LoadParaWer(PSatz.Messwert[i].WerListItem,ParaWer,fsp);
                    Stlh:= TstringList.Create;                                    //MD 12.10.2012
                    fsp.Free;
                    if Sprache=1
                      then
                        begin
                          GetStlfromBuffer(ParaWer.TextE,SizeOf(ParaWer.TextE),Stlh);
                          Sth:= '';
                          for I1 := 0 to Stlh.Count -1 do Sth := Sth + Stlh[I1] + ' ';
                          st:= Strip(Sth);
                          Stlh.Clear;
                        end
                      else
                        begin
                          GetStlfromBuffer(ParaWer.TextD,SizeOf(ParaWer.TextD),Stlh);
                          Sth:= '';
                          for I1 := 0 to Stlh.Count -1 do Sth := Sth + Stlh[I1] + ' ';
                          st:= Strip(Sth);
                          Stlh.Clear;
                        end;
                    Stlh.Free;                                                             //MD 12.10.2012
                    Warr[i].Wert2:=st;
                    st:=Strip(AnSatz.Teil[i].Formel);
                    j:=Pos('Z',st);
                    if (j>0) and (Length(Warr[i].Wert2)>0)
                       then
                          begin
                            j:=Vali(Copy(st,j+1,2));
                            if (j=0) and (Length(Warr[i].Wert2) > 0) then Warr[i].aktiv:=1; // Erster Satz immer aktiv
                            if (j>0) and (i-j>0)
                              then
                                 begin
                                   st:=Warr[i-j].Wert2;
                                   if Length(st)>0 then st:=st+',';
                                   st:=st+Warr[i].Wert2;
                                   Warr[i-j].Wert2:=st;
                                   Warr[i-j].aktiv:=1; // ersten ParameterWert auf aktiv setzen
                                   Warr[i].aktiv:=0;  // dieser Punkt wird nicht angezeigt
                                 end;
                         end;
                end;
// MD 16.09.2011 Ende


            b:=AnSatz.NurEingetrageneWerte<>1;
            if (Strip(AnSatz.Teil[i].Formel)='AI')   // Zeile mit AI wird nur bei AI-Abruf 3/4 genommen
               and
               not(FormularArt in [3,4])  // AI-Bericht abrufen
              then b:=false;
            if (AnSatz.NurEingetrageneWerte=1) or (FormularArt in [3,4])
              then
                if (PSatz.Messwert[i].Eingetragen<>2)     // ohne ungeprüfte Werte
                  then
                    if (Strip(AnSatz.Teil[i].Formel)<>'AI')   // nur bei AI mitnehmen, sonst nicht
                       or
                       (FormularArt in [3,4])  // AI-Bericht abrufen
                      then
                       begin
                         if ((PSatz.Messwert[i].FixListItem>0) and (AnSatz.Teil[i].FixListeNr>0)) or
                            (PSatz.Messwert[i].VarListItem>0) or
                            (PSatz.Messwert[i].WerListItem>0) or
                            (PSatz.Messwert[i].Wert<>0) or
                            ((PSatz.Messwert[i].Wert=0) and (Pos('NA',Ups(AnSatz.Teil[i].Formel))>0))
                           then b:=true;
                         if (FormularArt in [3,4])   // bei AI-Berichten nur die kritischen Fälle auflisten
                            and (Strip(AnSatz.Teil[i].Formel)<>gx('757:AI'))
                           then
                             begin
                               if (PSatz.Messwert[i].WerListItem>0) then b:=false;
                               if PSatz.BestGrenzen[i].Eingetragen <> 27
                                then
                                 if (PSatz.Messwert[i].Wert<=0) or (PSatz.Messwert[i].Wert>=AnSatz.Teil[i].MaxWertNbV)
                                   then b:=false
                                   else //nix tun
                                else
                                 if (PSatz.Messwert[i].Wert<=0) or (PSatz.Messwert[i].Wert>=PSatz.BestGrenzen[i].MaxWertNb)
                                   then b:=false
                                   else; //nix tun
                             end;
                       end;
            if b
              then
                begin
                   mx:=mx+1;
                   st:=Strip(AnSatz.Teil[i].Formel);
                   j:=Pos('Z',st);
                   if j = 0 then Warr[i].aktiv:=1;
                   if Sprache=1
                     then st:=Strip(AnSatz.Teil[i].BezeichnungE)
                     else st:=Strip(AnSatz.Teil[i].BezeichnungD);
                   if (AnSatz.Teil[i].FixListeNr>0) and
                      (PSatz.Messwert[i].FixListItem>0)
                     then
                       begin
                         OpenParaFix(AnSatz.Teil[i].FixListeNr,fsp);
                         LoadParaFix(PSatz.Messwert[i].FixListItem,ParaFix,fsp);
                         fsp.Free;
                         if parafix.PBFlag = 0                                    //MD 04.01.2012 wird auf PB gedruckt
                           then
                             begin
                               if Sprache=1
                                 then st:=Strip(ParaFix.TextE)
                                 else st:=Strip(ParaFix.TextD);
                               if ParaFix.Methode>0
                                 then     // 10.05.11 oder anderes Kennzeichen für "Gültigkeit dieser Zeile"
                                   begin
                                     AnSatz.Teil[i].MinWertGruenV:=ParaFix.Vorgaben.MinWertGruen;
                                     AnSatz.Teil[i].MaxWertGruenV:=ParaFix.Vorgaben.MaxWertGruen;
                                     AnSatz.Teil[i].MinWertGelbV:=ParaFix.Vorgaben.MinWertGelb;
                                     AnSatz.Teil[i].MaxWertGelbV:=ParaFix.Vorgaben.MaxWertGelb;
                                     AnSatz.Teil[i].MaxWertNnV:=ParaFix.Vorgaben.MaxWertNn;
                                     AnSatz.Teil[i].MaxWertNbV:=ParaFix.Vorgaben.MaxWertNb;
                                     AnSatz.Teil[i].EinheitV:=ParaFix.Vorgaben.Einheit;
                                     AnSatz.Teil[i].dpV:=ParaFix.Vorgaben.dp;
                                     AnSatz.Teil[i].MethodeNr:=ParaFix.Methode;
                                   end;
                             end
                           else Warr[i].aktiv:=0;                                 //MD 04.01.2012 parameter ist nicht aktiv
                       end;
                   Warr[i].Para1:=st;
                   st:='';
                   if (AnSatz.Teil[i].VarListeNr>0) and
                      (PSatz.Messwert[i].VarListItem>0)
                     then
                       begin
                         OpenParaVar(AnSatz.Teil[i].VarListeNr,fsp);
                         LoadParaVar(PSatz.Messwert[i].VarListItem,ParaVar,fsp);
                         fsp.Free;
                         stl:= TStringList.Create;                                //MD 17.10.2012
                         try
                           // Englisch
                           GetStlfromBuffer(ParaVar.TextE,SizeOf(ParaVar.TextE),Stl);
                           Sth:= '';
                           for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                             st:= Strip(Sth);
                           Warr[i].Para2E:=st;
                           Stl.Clear;
                           // Deutsch
                           GetStlfromBuffer(ParaVar.TextD,SizeOf(ParaVar.TextD),Stl);
                           Sth:= '';
                           for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                             st:= Strip(Sth);
                           Warr[i].Para2D:=st;
                           Stl.Clear;
                         finally
                           Stl.Free;
                         end;

                         // Englisch
                         if Sprache=1 then
                           st := Warr[i].Para2E
                         // Deutsch
                         else
                           st := Warr[i].Para2D;
                       end;
                   Warr[i].Para2:=st;
                   if PSatz.Messwert[i].Eingetragen=2
                     then st:=gx('758:n.a.')
                     else
                      begin
                       if ((PSatz.BestGrenzen[i].dp>0) and (PSatz.BestGrenzen[i].Eingetragen = 27)) or                               //MD 20.03.2012
                          ((Ansatz.Teil[i].dpV >0) and (PSatz.BestGrenzen[i].Eingetragen <> 27))
                         then
                           begin
                             If PSatz.BestGrenzen[i].Eingetragen <> 27
                               then
                                 if Sprache=1
                                   then st:=Rdmke(10,AnSatz.Teil[i].dpV,PSatz.Messwert[i].Wert)      //MD 20.03.2012
                                   else st:=Rdmk(10,AnSatz.Teil[i].dpV,PSatz.Messwert[i].Wert)       //MD 20.03.2012
                               else
                                 if Sprache=1
                                   then st:=Rdmke(10,PSatz.BestGrenzen[i].dp,PSatz.Messwert[i].Wert)      //MD 20.03.2012
                                   else st:=Rdmk(10,PSatz.BestGrenzen[i].dp,PSatz.Messwert[i].Wert);      //MD 20.03.2012
                           end
                         else
                           begin
//MD 28.11.2011 Beginn
                             Wert := PSatz.Messwert[i].Wert;
                             if (Wert <> 0) {and (Pos('%',AnSatz.Teil[i].Einheit) > 0)}   //MD 05.12.2011 grundsätzlich Wert auf dp Dezimalstellen runden
                              then Wert:= Nround(PSatz.Messwert[i].Wert,PSatz.BestGrenzen[i].dp);  //MD 05.12.2011    //MD 20.03.2012
//MD 28.11.2011 Ende
                             st:=Strr(Wert);
                             if (AnSatz.WerteDarstellung=6) and (PSatz.Messwert[i].Wert=0)
                               then st:=''; // bei Polle3
                           end;
                       if PSatz.BestGrenzen[i].Eingetragen <> 27
                       then
                         begin
                           if (AnSatz.Teil[i].MaxWertNnV>=0) and                 //MD 20.03.2012
                              (PSatz.Messwert[i].Wert<AnSatz.Teil[i].MaxWertNnV) and     //MD 20.03.2012
                              not(FormularArt in [3,4]) // nicht bei AI-Bericht
                             then
                               begin
                                 st:=''; //Strip(AnSatz.Teil[i].NdTextD);   // fraglich, 11.04.2011 z.Zt. nicht angeschlossen
                                 if Length(st)=0
                                   then
                                     if Sprache=1
                                       then st:=gx('5462:n.d.')    // diese Texte auch übersetzen!
                                       else st:=gx('5463:n.n.');
                               end;
                         end
                       else
                         begin
                           if (PSatz.BestGrenzen[i].MaxWertNn>=0) and                 //MD 20.03.2012
                              (PSatz.Messwert[i].Wert<PSatz.BestGrenzen[i].MaxWertNn) and     //MD 20.03.2012
                              not(FormularArt in [3,4]) // nicht bei AI-Bericht
                             then
                               begin
                                 st:=''; //Strip(AnSatz.Teil[i].NdTextD);   // fraglich, 11.04.2011 z.Zt. nicht angeschlossen
                                 if Length(st)=0
                                   then
                                     if Sprache=1
                                       then st:=gx('5462:n.d.')    // diese Texte auch übersetzen!
                                       else st:=gx('5463:n.n.');
                               end;
                         end;

                       if PSatz.BestGrenzen[i].Eingetragen <> 27
                         then
                           begin
                             if (AnSatz.Teil[i].MaxWertNbV>0) and                  //MD 20.03.2012
                                (PSatz.Messwert[i].Wert<AnSatz.Teil[i].MaxWertNbV) and      //MD 20.03.2012
                                not(FormularArt in [3,4]) // nicht bei AI-Bericht
                               then
                                 begin
                                   st:=Strip(AnSatz.Teil[i].NdTextD);   // fraglich, 11.04.2011 z.Zt. nicht angeschlossen
                                   if Length(st)=0
                                     then
                                       if Sprache=1
                                         then st:=gx('5428:n.d.')    // diese Texte auch übersetzen!
                                         else st:=gx('5429:n.b.');
                                 end;
                           end
                         else
                           begin
                             if (PSatz.BestGrenzen[i].MaxWertNb>0) and                  //MD 20.03.2012
                                (PSatz.Messwert[i].Wert<PSatz.BestGrenzen[i].MaxWertNb) and      //MD 20.03.2012
                                not(FormularArt in [3,4]) // nicht bei AI-Bericht
                               then
                                 begin
                                   st:=Strip(AnSatz.Teil[i].NdTextD);   // fraglich, 11.04.2011 z.Zt. nicht angeschlossen
                                   if Length(st)=0
                                     then
                                       if Sprache=1
                                         then st:=gx('5428:n.d.')    // diese Texte auch übersetzen!
                                         else st:=gx('5429:n.b.');
                                 end;
                           end;
                      end;
                   if AnSatz.Teil[i].WerListeNr>0
                     then
                       begin
                         OpenParaWer(AnSatz.Teil[i].WerListeNr,fsp);
                         LoadParaWer(PSatz.Messwert[i].WerListItem,ParaWer,fsp);

                         fsp.Free;
                         stl:= TstringList.create;                                //MD 12.10.2012
                         if Sprache=1
                           then
                              begin
                                GetStlfromBuffer(ParaWer.TextE,SizeOf(ParaWer.TextE),Stl);
                                Sth:='';
                                for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                st:=Strip(Sth);
                                Stl.Clear;
                              end
                           else
                              begin
                                GetStlfromBuffer(ParaWer.TextD,SizeOf(ParaWer.TextD),Stl);
                                Sth:='';
                                for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                st:=Strip(Sth);
                                Stl.Clear;
                              end;
                         Stl.Free;                                                //MD 12.10.2012

                         if ParaWer.ZusWert = 1
                         then st:= strr(PSatz.Messwert[i].Wert);
                         if PSatz.Messwert[i].WerListItem = 0 then st:='';
                       end;
                   Warr[i].Wert2:=st;
                   if PSatz.BestGrenzen[i].Eingetragen <> 27
                    then
                       Warr[i].Einheit:=Strip(AnSatz.Teil[i].EinheitV)
                    else
                       Warr[i].Einheit:=Strip(PSatz.BestGrenzen[i].Einheit);
                   if (PSatz.Messwert[i].EnAltMeth > 0) and (AnSatz.Teil[i].AltMethodeNr > 0)
                     then
                     { TODO -cMethode : GetMethode }
                       GetMethode(AnSatz.Teil[i].AltMethodeNr,Methode)
                     else
                     { TODO -cMethode : GetMethode }
                       GetMethode(AnSatz.Teil[i].MethodeNr,Methode);
                   st:=Strip(Methode.Methode)+UnterAkkreditiert(i,Hochzahl);
                   if FormularArt in [3,4]  // nicht bei AI
                     then st:='';           // einfach leer lassen
                   Warr[i].Meth:=st;
                   Warr[i].Hochzahl:=Hochzahl;
                   if PSatz.BestGrenzen[i].Eingetragen <> 27
                    then
                     if AnSatz.Teil[i].dpV>0
                       then
                         begin
                           if Sprache=1
                             then
                               st:=Rdmke(Len,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MinWertGelbV)+' - '+ //MD 20.03.2012
                                   Rdmke(Len,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MaxWertGelbV)        //MD 20.03.2012
                             else
                               st:=Rdmk(Len,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MinWertGelbV)+' - '+  //MD 20.03.2012
                                   Rdmk(Len,AnSatz.Teil[i].dpV,AnSatz.Teil[i].MaxWertGelbV);        //MD 20.03.2012
                         end
                       else st:=Strr(AnSatz.Teil[i].MinWertGelbV)+' - '+       //MD 20.03.2012
                                Strr(AnSatz.Teil[i].MaxWertGelbV)             //MD 20.03.2012
                    else
                     if PSatz.BestGrenzen[i].dp>0
                       then
                         begin
                           if Sprache=1
                             then
                               st:=Rdmke(Len,PSatz.BestGrenzen[i].dp,PSatz.BestGrenzen[i].MinWertGelb)+' - '+ //MD 20.03.2012
                                   Rdmke(Len,PSatz.BestGrenzen[i].dp,PSatz.BestGrenzen[i].MaxWertGelb)        //MD 20.03.2012
                             else
                               st:=Rdmk(Len,PSatz.BestGrenzen[i].dp,PSatz.BestGrenzen[i].MinWertGelb)+' - '+  //MD 20.03.2012
                                   Rdmk(Len,PSatz.BestGrenzen[i].dp,PSatz.BestGrenzen[i].MaxWertGelb);        //MD 20.03.2012
                         end
                       else st:=Strr(PSatz.BestGrenzen[i].MinWertGelb)+' - '+       //MD 20.03.2012
                                Strr(PSatz.BestGrenzen[i].MaxWertGelb);             //MD 20.03.2012
                   Warr[i].Spec1:=st;
                   Warr[i].Spec2:='';
                end;
          end
        else
          begin
            Warr[i].aktiv:=0;
            Warr[i].Para1:='';
            Warr[i].Para2:='';
            Warr[i].Wert2:='';
            Warr[i].Einheit:='';
            Warr[i].Spec1:='';
            Warr[i].Spec2:='';
            Warr[i].Meth:='';
            Warr[i].Hochzahl:='';
            Warr[i].MaxWertGruenV:='';
            Warr[i].MaxWertGelbV:='';
            Warr[i].MaxWertNnV:='';
            Warr[i].MaxWertNbV:='';
          end;
   end; {DruckArray_zusammenstellen}

   procedure Analyse_Werte_Drucken;
   var I: Integer;
     procedure Kopfzeile1;
     begin {Kopfzeile1}
       with Drucker do
         begin
           RahmenXY(1,y,81,y,2,0,0);
           SetSchrift(36,0,0,'');
           case Sprache of
             1 : begin   // englisch
                   PrintXYreal(2,y+0.0,gx('715:Parameter'));   // 17.02.08 auf 0.0 statt 1.0 gesetzt
                   PrintXYreal(39,y+0.0,gx('716:Result'));
                   PrintXYreal(50,y+0.0,gx('717:Unit'));
                   PrintXYreal(62,y+0.0,gx('718:Method'));
                 end;
             else
                 begin
                   PrintXYreal(2,y+0.0,gx('719:Parameter'));
                   PrintXYreal(39,y+0.0,gx('720:Ergebnis'));
                   PrintXYreal(50,y+0.0,gx('721:Einheit'));
                   PrintXYreal(62,y+0.0,gx('722:Methode'));
                 end;
           end;
           RahmenXY( 1,y,81,y,2,0,0);
           //y:=y+1;  // merken für Rahmenoberkante
           ry:=y+1;
         end;
     end; {Kopfzeile1}

     procedure Kopfzeile2;
     begin {Kopfzeile2}
       with Drucker do
         begin
           RahmenXY(1,y,81,y,2,0,0);
           SetSchrift(36,0,0,'');
           case Sprache of
            1 : begin   // englisch
                  PrintXYreal(2,y+0.0,gx('723:Parameter'));
                  PrintXYreal(28,y+0.0,gx('724:Description'));
                  PrintXYreal(44,y+0.0,gx('725:Result'));
                  PrintXYreal(54,y+0.0,gx('726:Unit'));
                  PrintXYreal(64,y+0.0,gx('727:Method'));
                end;
              else
                begin
                  PrintXYreal(2,y+0.0,gx('728:Parameter'));
                  PrintXYreal(28,y+0.0,gx('729:Ergebnistext'));
                  PrintXYreal(44,y+0.0,gx('730:Ergebnis'));
                  PrintXYreal(54,y+0.0,gx('731:Einheit'));
                  PrintXYreal(64,y+0.0,gx('732:Methode'));
                end;
           end;
           RahmenXY( 1,y,81,y,2,0,0);
           //y:=y+1;  // merken für Rahmenoberkante
           ry:=y+1;
         end;
     end; {Kopfzeile2}

     procedure Kopfzeile3;
     begin {Kopfzeile3}
       with Drucker do
         begin
           RahmenXY(1,y,81,y,2,0,0);
           SetSchrift(36,0,0,'');
           case Sprache of
            1 : begin   // englisch
                  PrintXYreal(2,y+0.0,gx('733:Parameter'));
                  PrintXYreal(40,y+0.0,gx('734:Result'));
                  PrintXYreal(62,y+0.0,gx('735:Method'));
                end;
              else
                begin
                  PrintXYreal(2,y+0.0,gx('736:Parameter'));
                  PrintXYreal(40,y+0.0,gx('737:Ergebnis'));
                  PrintXYreal(62,y+0.0,gx('738:Methode'));
                end;
           end;
           RahmenXY( 1,y,81,y,2,0,0);
           //y:=y+1;  // merken für Rahmenoberkante
           ry:=y+1;
         end;
     end; {Kopfzeile3}

     procedure Kopfzeile6;
     begin {Kopfzeile6}
       with Drucker do
         begin
           RahmenXY(1,y,81,y,2,0,0);
           SetSchrift(36,0,0,'');
           case Sprache of
            1 : begin   // englisch
                  PrintXYreal(2,y+0.0,gx('723:Parameter'));
                  PrintXYreal(23,y+0.0,gx('724:Description'));
                  PrintXYreal(54,y+0.0,gx('725:Result'));
                  PrintXYreal(65,y+0.0,gx('727:Method'));
                end;
              else
                begin
                  PrintXYreal(2,y+0.0,gx('728:Parameter'));
                  PrintXYreal(23,y+0.0,gx('729:Ergebnistext'));
                  PrintXYreal(54,y+0.0,gx('730:Ergebnis'));
                  PrintXYreal(65,y+0.0,gx('732:Methode'));
                end;
           end;
           RahmenXY( 1,y,81,y,2,0,0);
           //y:=y+1;  // merken für Rahmenoberkante
           ry:=y+1;
         end;
     end; {Kopfzeile6}

     procedure TeileTextInTextfeld(ps:string; Len:real; var Stl:TStringlist);
     var i : integer;
         sh : string;
     begin  {TeileTextInTextfeld}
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
     end; {TeileTextInTextfeld}


     procedure DruckeTextfeldMehrzeilig(x:integer; Len:real; st:string);
     var j : integer;
         Stl : TStringlist;
     begin {DruckeTextfeldMehrzeilig}
       Stl:=TStringlist.Create;
       TeileTextInTextfeld(st,Len,Stl);
       for j:=0 to Stl.Count-1 do
         Drucker.PrintXYreal(x,ry+j,Stl[j]);
       if mk+Stl.Count-1>k
         then k:=mk+Stl.Count-1;
       Stl.Free;
     end; {DruckeTextfeldMehrzeilig}


   begin {Analyse_Werte_Drucken}
    with Drucker do
      begin
        case AnSatz.WerteDarstellung of
         1 : begin     // Ergebnis Einheit Methode
               Kopfzeile1;          // druckt die Tabellenüberschrift
               MerkSt1:=''; MerkSt2:=''; MerkSt3:='';
               //ry:=y;
               hx:=0;
               for i:=1 to AnSatz.AnzahlWerte do
                //if (Length(Strip(AnSatz.Teil[i].BezeichnungD))>0) or
                //   ((AnSatz.Teil[i].FixListeNr>0) and (PSatz.Messwert[i].FixListItem>0))
                //then
                if Warr[i].aktiv=1   // wurde oben abgeprüft, ob gedruckt werden soll
                then
                 begin
                   hx:=hx+1;
                   bn:=false;   // keine neue Seite anfangen
                   if ry+mx-hx+1+LegendeYAnz>=AnalyseEndY                       //MD 22.03.2012
                     then  // es passt nicht alles auf diese Seite rauf
                       begin
                         bn:=true;
                         if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                         if (ry+1>=AnalyseEndY)                                   //MD 22.03.2012
                           then bn:=true; // mehr passt nicht auf diese Seite
                       end;
                   if bn
                     then     // Seitenwechsel ist notwendig
                       begin
                         SetSchrift(36,0,0,'');
                         PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                         PrintNewpage;
                         Anfangsteil(true);
                         Kopfzeile1;
                       end;
                   k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                   ry:=k; mk:=k;
                   SetSchrift(36,0,0,'');
                   st:=Warr[i].Para2;
                   if Length(st)=0  then st:=Warr[i].Para1;
                   DruckeTextfeldMehrzeilig(2,2.81,st);
                   st:=Warr[i].Wert2;
                   if PSatz.BestGrenzen[i].Eingetragen <> 27
                     then
                         if (Ansatz.Teil[i].dpV>0) or                              //MD 20.03.2012
                          ((Lefts(st,1)>='0') and (Lefts(st,1)<='9')) or
                          ((Lefts(st,2)>='-0') and (Lefts(st,2)<='-9')) or            //MD 31.10.2011
                          ((Strip(st) = 'n.a.') or (Strip(st) = 'n.b.') or (Strip(st) = 'n.d.') or (Strip(st) = 'n.n.')) //MD 31.10.2011
                         then PrintXYR(47,-2,st)  // in aktueller Zeile, rechtsbündig
                         else DruckeTextfeldMehrzeilig(39,0.75,st)
                     else
                       if (PSatz.BestGrenzen[i].dp>0) or                              //MD 20.03.2012
                          ((Lefts(st,1)>='0') and (Lefts(st,1)<='9')) or
                          ((Lefts(st,2)>='-0') and (Lefts(st,2)<='-9')) or            //MD 31.10.2011
                          ((Strip(st) = 'n.a.') or (Strip(st) = 'n.b.') or (Strip(st) = 'n.d.') or (Strip(st) = 'n.n.')) //MD 31.10.2011
                         then PrintXYR(47,-2,st)  // in aktueller Zeile, rechtsbündig
                         else DruckeTextfeldMehrzeilig(39,0.75,st);
                   PrintXYreal(50,ry,EinheitUebersetzen(Warr[i].Einheit));
                   DruckeTextfeldMehrzeilig(62,1.55,Warr[i].Meth);
                   Hochzahl:=Warr[i].Hochzahl;
                   if Length(Hochzahl)>0
                     then
                       begin
                         SetSchrift(20,0,0,'');
                         Printword(Hochzahl);
                         SetSchrift(36,0,0,'');
                       end;
                   RahmenXY( 1,y,81,k,2,0,0);
                   RahmenXY(38,y,48,k,0,0,0);
                   RahmenXY(61,y,81,k,0,0,0);
                   ry:=k+1;  // ganze Zeile weiterschalten
                 end; // Ende Posten musste gedruckt werden
                if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                  then ry:=ry+1;  // Platz genug für eine Leerzeile
             end;
         2 : begin     // Ergebnistext Ergebnis Einheit Methode
               Kopfzeile2;          // druckt die Tabellenüberschrift
               //ry:=y;
               hx:=0;
               for i:=1 to AnSatz.AnzahlWerte do
                if Warr[i].aktiv=1   // wurde oben abgeprüft, ob gedruckt werden soll
                then
                 begin
                   hx:=hx+1;
                   bn:=false;   // keine neue Seite anfangen
                   if ry+mx-hx+1+LegendeYAnz>=AnalyseEndY                       //MD 22.03.2012
                     then  // es passt nicht alles auf diese Seite rauf
                       begin
                         bn:=true;
                         if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                         if (ry+1>=AnalyseEndY)                                   //MD 22.03.2012
                           then bn:=true; // mehr passt nicht auf diese Seite
                       end;
                   if bn
                     then     // Seitenwechsel ist notwendig
                       begin
                         SetSchrift(36,0,0,'');
                         PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                         PrintNewpage;
                         Anfangsteil(true);
                         Kopfzeile2;
                       end;
                   k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                   ry:=k; mk:=k;
                   SetSchrift(36,0,0,'');
                   st:=Warr[i].Para1;
                   DruckeTextfeldMehrzeilig(2,1.95,st);
                   st:=Warr[i].Para2;
                   DruckeTextfeldMehrzeilig(28,1.15,st);
                   st:=Warr[i].Wert2;
                   if PSatz.BestGrenzen[i].Eingetragen <> 27
                    then
                     if AnSatz.Teil[i].dpV>0
                       then PrintXYR(51,-2,st)
                       else DruckeTextfeldMehrzeilig(44,0.71,st)
                    else
                     if PSatz.BestGrenzen[i].dp>0
                       then PrintXYR(51,-2,st)
                       else DruckeTextfeldMehrzeilig(44,0.71,st);
                   PrintXYreal(54,ry,EinheitUebersetzen(Warr[i].Einheit));
                   DruckeTextfeldMehrzeilig(64,1.35,Warr[i].Meth);
                   Hochzahl:=Warr[i].Hochzahl;
                   if Length(Hochzahl)>0
                     then
                       begin
                         SetSchrift(20,0,0,'');
                         Printword(Hochzahl);
                         SetSchrift(36,0,0,'');
                       end;
                   RahmenXY( 1,y,81,k,2,0,0);
                   RahmenXY(27,y,42,k,0,0,0);
                   RahmenXY(53,y,62,k,0,0,0);
                   ry:=k+1;  // ganze Zeile weiterschalten
                 end; // Ende Posten musste gedruckt werden
                if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                  then ry:=ry+1;  // Platz genug für eine Leerzeile
             end;
         3 : begin     // Ergebnis Methode
               Kopfzeile3;          // druckt die Tabellenüberschrift
               //ry:=y;
               hx:=0;
               for i:=1 to AnSatz.AnzahlWerte do
                if Warr[i].aktiv=1
                then        // Posten muss gedruckt werden
                 begin
                   hx:=hx+1;
                   bn:=false;   // keine neue Seite anfangen
                   if ry+mx-hx+1+LegendeYAnz>=AnalyseEndY                       //MD 22.03.2012
                     then  // es passt nicht alles auf diese Seite rauf
                       begin
                         bn:=true;
                         if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                         if (ry+3>=AnalyseEndY)                                   //MD 22.03.2012
                           then bn:=true; // mehr passt nicht auf diese Seite
                       end;
                   if bn
                     then     // Seitenwechsel ist notwendig
                       begin
                         SetSchrift(36,0,0,'');
                         PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                         PrintNewpage;
                         Anfangsteil(true);
                         Kopfzeile3;
                       end;
                   k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                   ry:=k; mk:=k;
                   SetSchrift(36,0,0,'');
                   st:=Warr[i].Para2;
                   if Length(st)=0 then st:=Warr[i].Para1;

                   DruckeTextfeldMehrzeilig(2,2.92,st);
                   st:=Warr[i].Wert2;
                   if PSatz.Messwert[i].Eingetragen<>2
                     then st:=st+' '+EinheitUebersetzen(Warr[i].Einheit);
                   if PSatz.BestGrenzen[i].Eingetragen <> 27
                    then
                       if AnSatz.Teil[i].dpV>0                                   //MD 20.03.2012
                         then PrintXYR(59,-2,st)  // Messwerte werden nicht aufgeteilt
                         else DruckeTextfeldMehrzeilig(40,1.65,st)
                    else
                       if PSatz.BestGrenzen[i].dp>0                                   //MD 20.03.2012
                         then PrintXYR(59,-2,st)  // Messwerte werden nicht aufgeteilt
                         else DruckeTextfeldMehrzeilig(40,1.65,st);
                   DruckeTextfeldMehrzeilig(62,1.55,Warr[i].Meth);
                   Hochzahl:=Warr[i].Hochzahl;
                   if Length(Hochzahl)>0
                     then
                       begin
                         SetSchrift(20,0,0,'');
                         Printword(Hochzahl);  // an letzten Punkt der Methode anhängen
                         SetSchrift(36,0,0,'');
                       end;
                   RahmenXY( 1,y,81,k,2,0,0);
                   RahmenXY(39,y,60,k,0,0,0);
                   ry:=k+1;  // ganze Zeile weiterschalten, kann intern hochgezählt worden sein
                 end; // Ende Posten musste gedruckt werden
                if ry+LegendeYAnz+ErgebnisYAnz+UnterschriftYAnz+1<AnalyseEndY
                  then ry:=ry+1;  // Platz genug für eine Leerzeile
             end;
         6 : begin     // Ergebnistext Ergebnis Methode  (Polle3)
               Kopfzeile6;          // druckt die Tabellenüberschrift
               //ry:=y;
               hx:=0;
               for i:=1 to AnSatz.AnzahlWerte do
                if Warr[i].aktiv=1   // wurde oben abgeprüft, ob gedruckt werden soll
                then
                 begin
                   hx:=hx+1;
                   bn:=false;   // keine neue Seite anfangen
                   if ry+mx-hx+LegendeYAnz>=AnalyseEndY                         //MD 22.03.2012
                     then  // es passt nicht alles auf diese Seite rauf
                       begin
                         bn:=true;
                         if (ry<AnalyseEndY) and (hx<mx-1) then bn:=false; // zwei Zeilen vor Ende
                         if (ry+1>=AnalyseEndY)                                   //MD 22.03.2012
                           then bn:=true; // mehr passt nicht auf diese Seite
                       end;
                   if bn
                     then     // Seitenwechsel ist notwendig
                       begin
                         SetSchrift(36,0,0,'');
                         PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);           //MD 22.03.2012
                         PrintNewpage;
                         Anfangsteil(true);
                         Kopfzeile6;
                       end;
                   k:=ValNr(Strr(ry)); if Round(ry)>k then k:=k+1;
                   ry:=k; mk:=k;
                   if (Length(Warr[i].Para2)=0) and (Length(Warr[i].Einheit)=0)
                     then begin Warr[i].Para2:=Warr[i].Wert2; Warr[i].Wert2:=''; end; // nach vorne ziehen
                   SetSchrift(36,0,0,'');
                   st:=Warr[i].Para1;
                   DruckeTextfeldMehrzeilig(2,1.6,st);                            //MD 17.10.2012
                   st:=Warr[i].Para2;
                   DruckeTextfeldMehrzeilig(23,2.4,st);                           //MD 17.10.2012
                   st:=Warr[i].Wert2;
                   if Length(Strip(Warr[i].Einheit))>0
                     then st:=st+' '+Strip(EinheitUebersetzen(Warr[i].Einheit));
                   if false //AnSatz.Teil[i].dp>0
                     then PrintXYR(64,-2,st)
                     else DruckeTextfeldMehrzeilig(54,0.82,Strip(st));            //MD 17.10.2012
                   DruckeTextfeldMehrzeilig(65,1.55,Warr[i].Meth);                //MD 17.10.2012
                   Hochzahl:=Warr[i].Hochzahl;
                   if Length(Hochzahl)>0
                     then
                       begin
                         SetSchrift(20,0,0,'');
                         Printword(Hochzahl);
                         SetSchrift(36,0,0,'');
                       end;
                   RahmenXY( 1,y,81,k,2,0,0);
                   RahmenXY(22,y,52,k,0,0,0);  // 27 - 20
                   RahmenXY(22,y,63,k,0,0,0);  // 62 - 66
                   ry:=k+1;  // ganze Zeile weiterschalten
                 end; // Ende Posten musste gedruckt werden
                if ry+LegendeYAnz+ErgebnisYAnz+1<AnalyseEndY
                  then ry:=ry+1;  // Platz genug für eine Leerzeile
             end;
        end;
      end;
   end;{]Analyse_Werte_Drucken}


   procedure DruckErgebnis;
   var j,k,mx : integer;
       bn : boolean;
       dy : real;
//       st : astring;                                                            //MD 12.10.2012
       procedure DruckLegendeStl;
       var i,hx,mx : integer;
           bn : boolean;
           st : string;
       begin {DruckLegendeStl}
         with Drucker do
           begin
             hx:=0; mx:=0; dy:=0.8;
             for i:=0 to LegendeStl.Count-1 do
               if LegendeStl[i]<>'<->' then mx:=mx+1;   // Trennlinie programmiert
             for i:=0 to LegendeStl.Count-1 do
              begin
                hx:=hx+1;
                bn:=false;   // keine neue Seite anfangen
                if ry+(mx-hx+1)*dy>AnalyseEndY                                      //MD 22.03.2012
                  then  // es passt nicht alles auf diese Seite rauf
                    begin
                      bn:=true;
                      if (ry+dy<AnalyseEndY) and (hx<mx) then bn:=false; // eine Zeile vor Ende
                      if (ry+2+dy>AnalyseEndY)
                        then bn:=true; // mehr passt nicht auf diese Seite
                    end;
                if bn
                  then     // Seitenwechsel ist notwendig
                    begin
                      k:=ValNr(Strr(ry-dy)); if Round(ry-dy)>k then k:=k+1;
                      ry:=k;
                      RahmenXY( 1,y,81,k,2,0,0);
                      PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                  //MD 22.03.2012
                      PrintNewpage;
                      Anfangsteil(true);
                      SetSchrift(34,0,0,'Arial');
                    end;

                st:=LegendeStl[i];
                if (Copy(st,1,3)='<->') and (i>0)
                  then
                    begin
                      Delete(st,1,3);
                      k:=ValNr(Strr(ry-dy)); if Round(ry-dy)>k then k:=k+1;
                      RahmenXY(1,y,81,k,2,0,0);
                      if ry<k+0.2 then ry:=k+0.2;
                      if Length(st)=0 then ry:=k+0.2; // wieder zurück blättern, Leerzeile nicht drucken
                    end;
                j:=Pos('<@',st);
                if j=0
                  then PrintXYreal(2,ry,st)
                  else  // mit Fettschrift im Text
                    begin
                      PrintXYreal(2,ry,Copy(st,1,j-1));
                      Delete(st,1,j+1);
                      SetStyle(1,0,0);
                      j:=Pos('@>',st); if j=0 then j:=Length(st)+1;
                      PrintWord(Copy(st,1,j-1));
                      SetStyle(-1,0,0);
                      Delete(st,1,j+1);
                      if Length(st)>0 then PrintWord(st);
                    end;
                ry:=ry+dy;
              end;
             if mx>0
              then
                begin
                  k:=ValNr(Strr(ry-dy)); if Round(ry-dy)>k then k:=k+1;
                  ry:=k;
                  RahmenXY( 1,y,81,k,2,0,0);
                  ry:=ry+1;  // auf Zeile unter den Rahmen setzen
                end;
             end;
         end; {DruckLegendeStl}
   begin
     with Drucker do
     begin
      SetSchrift(34,0,0,'Arial');
      if AnSatz.WerteDarstellung<>5 // Zusammenfassung
        then DruckLegendeStl;

      mx:=ErgebnisStl.Count; dy:=0.9;
      if ry>AnalyseEndY                         //MD 22.03.2012
        then       // passt nicht mit Unterschrift auf diese Seite
          begin
            bn:=false;
            if mx<=3
              then bn:=true   // nur drei Zeilen Beurteilung, immer auf nächste Seite nehmen
              else
                if ry+(3*dy+1)>AnalyseEndY then bn:=true;  // auch für 3 Zeilen schon zu weit //MD 22.03.2012
            if bn
             then
              begin
                PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                  //MD 22.03.2012
                PrintNewpage;
                Anfangsteil(true);
              end;
          end;

      SetSchrift(36,0,0,'Arial');
{      for i:=0 to ErgebnisStl.Count-1 do
        begin
          hx:=hx+1;
          bn:=false;   // keine neue Seite anfangen
          if ry+(mx-hx+1)*dy+UnterschriftYAnz>AnalyseEndY                     //MD 22.03.2012
            then  // es passt nicht alles auf diese Seite rauf
              begin
                bn:=true;
                if (ry+dy<AnalyseEndY) and (hx<mx) then bn:=false; // eine Zeile vor Ende
                if (ry+dy>AnalyseEndY)
                  then bn:=true; // mehr passt nicht auf diese Seite
                if (hx>=mx-1) and (ry+(mx-hx+1)*dy+UnterschriftYAnz>AnalyseEndY) //MD 22.03.2012
                  then bn:=true;
              end;
          if bn
            then     // Seitenwechsel ist notwendig
              begin
                PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                  //MD 22.03.2012
                PrintNewpage;
                Anfangsteil(true);
                SetSchrift(36,0,0,'Arial');                                     //MD 07.12.2011
              end;

          st:=ErgebnisStl[i];
          j:=Pos('<@',st);
          if j=0
            then PrintXYreal(2,ry,st)
            else  // mit Fettschrift im Text
              begin
                PrintXYreal(2,ry,Copy(st,1,j-1));
                Delete(st,1,j+1);
                SetStyle(1,0,0);
                j:=Pos('@>',st); if j=0 then j:=Length(st)+1;
                PrintWord(Copy(st,1,j-1));
                SetStyle(-1,0,0);
                Delete(st,1,j+1);
                if Length(st)>0 then PrintWord(st);
              end;
          ry:=ry+0.9;
        end;}
     end;
   end; {DruckErgebnis}

   procedure DruckUnterschrift;
   var i : integer;
       procedure UnterschriftBild;
       var y : real;
           fn : string;
           fs : TFileStream;
           bm : TBitmap;
       begin {UnterschriftBild}
         fn:=UnterschriftBilddatei;
         if FileExists(fn)=false
           then exit;   // ex. nicht
         if Ups(Rights(fn,4))=gx('753:.JPG')
           then bm:=sonstig.GetJpegBitmap(fn,0,0)
           else
             begin
               fs:=TFileStream.Create(fn,fmOpenRead or fmShareDenyNone);
               bm:=TBitmap.Create;
               try
                 bm.LoadFromStream(fs);
               except
                 bm:=nil;
                 ZurInfo(sx1(gx('754:Die Datei %1 ist keine passende Windows-Bitmap.'),fn));
               end;
               fs.Free;
             end;
         if bm=nil then exit;
         y:=bm.Height/100;
         if GrafikArt in [0,2]
           then Drucker.BildXYalternativ(1,UnterschriftY-y-1,bm,1.6);
         if GrafikArt in [0,1]
           then Drucker.BildXY(1,UnterschriftY-y-1,bm,1.6);
         bm.Free;
       end; {UnterschriftBild}
   begin {DruckUnterschrift}
     if FormularArt in [3,4] then exit; // beim AI keine Unterschrift
     with Drucker do
       begin
         if (ry+UnterschriftYAnz>AnalyseEndY) or
            ((UnterschriftY>0) and (ry+UnterschriftDY>UnterschriftY))
          then       // Unterschrift passt nicht auf diese Seite
            begin
              PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                    //MD 22.03.2012
              PrintNewpage;
              Anfangsteil(true);
            end;

         if UnterschriftY=0
           then UnterschriftY:=ry+UnterschriftDY;   // Abstand programmierbar
         ry:=UnterschriftY;
         i:=Trunc(ry);
         if UnterschriftBildFlag=false  // ohne Unterschrift: Strich drucken 04.11.2005
           then RahmenXY(1,i,30,i-1,4,0,0);

         SetSchrift(40,0,0,'');
         for i:=0 to UnterschriftStl.Count-1 do
           begin
             if i=0 then SetSchrift(40,0,0,'') else SetSchrift(36,0,0,'');
             if i=0 then SetStyle(0,0,0) else SetStyle(0,0,1);
             PrintXYreal(2,UnterschriftY+i*1,UnterschriftStl[i]);
           end;
         SetStyle(0,0,-1);
         if UnterschriftBildFlag
           then UnterschriftBild;
       end;
   end; {DruckUnterschrift}

    procedure ErgebnisAufbereiten;
    var i,j,z,l,l1 : integer;                                                   //MD 08.12.2011
        Stl, StlTemp : TStringlist;                                             //MD 08.12.2011
        hStl : TStringlist;
        lsh : ansistring;
        ErgebnisSt : ansistring;
        LegendeSt  : ansistring;
        ErgText : ErgTextType;
        Methode : MethodeType;
        st : string;
        LSatz : Kundentype;                                                     //Md 01.11.2011
        procedure ZeileAufbereiten(sh:astring);
        var j : integer;
            st : string;
        begin {ZeileAufbereiten}
         sh:=LStrip(sh);
         //sh := convertTabInCRLF(sh);
         while Pos('  ',sh)>0 do Delete(sh,Pos('  ',sh),1);  // alle Doppelblanks weg
         st:='';
         while Length(sh)>0 do
           begin
             j:=Pos(' ',sh); if j=0 then j:=Length(sh)+1;
             if GetArialTextLen(36,0,0,0,st+' '+Copy(sh,1,j-1))>6.5
               then      // Zeile wird sonst zu lang
                 begin
                   if Length(st)>0
                     then ErgebnisStl.Add(st);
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
           then ErgebnisStl.Add(st);
        end; {ZeileAufbereiten}
        procedure Verarbeiten(var Stl:TStringlist);
        var i,k : integer;
            lsh : ansistring;
        begin {Verarbeiten}
            lsh:='';
            for i:=0 to Stl.Count-1 do
              begin
                if Length(Stl[i])=0
                  then                // eine Leerzeile erzeugt einen Absatz
                    begin
                      if Length(lsh)=0
                        then ErgebnisStl.Add('')    // durch Leerzeile auch Abschnitt einbauen
                        else ZeileAufbereiten(lsh);
                      lsh:='';
                    end
                  else lsh:=lsh+' '+LStrip(Stl[i]); // sonst verknüpfen
                repeat
                  k:=Pos('|',lsh);
                  if k>0
                    then
                      begin
                        ZeileAufbereiten(Copy(lsh,1,k-1));
                        Delete(lsh,1,k);
                      end;
                  k:=Pos(#9,lsh);
                  if k>0
                    then
                      begin
                        ZeileAufbereiten(Copy(lsh,1,k-1));
                        Delete(lsh,1,k);
                      end;
                until k=0;
              end;
            if Length(lsh)>0
              then ZeileAufbereiten(lsh);
        end; {Verarbeiten}


    begin {ErgebnisAufbereiten}
      // 1. Teil: Ergebnis lt. Analysenart holen und auswerten
      if Formularart in [3,4] then exit; // Ergebnis nicht beim AI
      Stl:=TStringlist.Create;
      GetStlFromBuffer(Ergebnis.TextDE,Sizeof(Ergebnis.TextDE),Stl);
      while Stl.Count<8 do Stl.Add('');
      if Sprache=1 then i:=4 else i:=0;
      LegendeSt:=Stl[i];   // Legende
{      i:=1;
      case PSatz.GesamtErgebnis of
          1 : i:=1;
          2 : i:=2;
          3 : i:=3;
      end;
      if Sprache=1 then i:=i+4;
      ErgebnisSt:=Stl[i]; // Ergebnistext
}     Stl.Free;
      // 1. feste Legende drucken
      lsh:=LegendeSt;
      while Length(lsh)>0 do
        begin
          i:=Pos('|',lsh);
          if i=0 then i:=Length(lsh)+1;
          st:=Copy(lsh,1,i-1);
          while GetArialTextLen(36,0,0,0,st)<6.5 do st:=' '+st+' ';
          LegendeStl.Add(st); // merken, fertig aufbereitet
          Delete(lsh,1,i);
        end;
      // 2. weitere Legenden drucken (programm-feste)
      if LegendeStl.Count>0 then LegendeStl.Add('<->'); // 23.05.11 Wi
      MethodenStl.Clear;
      hStl:=TStringlist.Create;
      Clear(MethodenAcc,Sizeof(MethodenAcc));
      for i:=1 to MaxPruefItems do
        if (Length(Strip(AnSatz.LangtextD))>0) or
           ((AnSatz.Teil[i].FixListeNr>0) and (PSatz.Messwert[i].FixListItem>0))
          then
            if PSatz.Messwert[i].EnAltMeth = 0
              then
                begin
                  if (AnSatz.Teil[i].MethodeNr>0) and (i <= AnSatz.AnzahlWerte)       //MD 19.12.2011
                    then
                      begin
                        if MethodenStl.IndexOf(Stri(AnSatz.Teil[i].MethodeNr))<0
                          then MethodenStl.Add(Stri(AnSatz.Teil[i].MethodeNr));      // autom. aufsteigend sortiert
                      end
                    else
                      if i <= AnSatz.AnzahlWerte
                        then
                          begin
                            getParaFix(AnSatz.Teil[i].FixListeNr,PSatz.Messwert[i].FixListItem,ParaFix);
                            if MethodenStl.IndexOf(Stri(ParaFix.Methode))<0
                              then MethodenStl.Add(Stri(ParaFix.Methode));   // autom. aufsteigend sortiert
                          end
                end
              else
                 if (AnSatz.Teil[i].AltMethodeNr>0) and (i <= AnSatz.AnzahlWerte)
                   then
                     begin
                       if MethodenStl.IndexOf(Stri(AnSatz.Teil[i].AltMethodeNr))<0
                         then
                           if AnSatz.Teil[i].AltMethodeNr > 0
                             then MethodenStl.Add(Stri(AnSatz.Teil[i].AltMethodeNr))      // autom. aufsteigend sortiert
                             else MethodenStl.Add(Stri(AnSatz.Teil[i].MethodeNr));
                     end
                   else
                     begin
                       if (AnSatz.Teil[i].FixListeNr > 0) and (i <= AnSatz.AnzahlWerte)
                         then
                           begin
                             getParaFix(AnSatz.Teil[i].FixListeNr,PSatz.Messwert[i].FixListItem,ParaFix);
                             if MethodenStl.IndexOf(Stri(ParaFix.AltMethodeNr))<0
                               then
                                 if ParaFix.AltMethodeNr > 0
                                   then MethodenStl.Add(Stri(ParaFix.AltMethodeNr))   // autom. aufsteigend sortiert
                                   else MethodenStl.Add(Stri(ParaFix.Methode));
                           end
                         else
                           begin
                             if i <= AnSatz.AnzahlWerte
                               then
                                 begin
                                   if MethodenStl.IndexOf(Stri(AnSatz.Teil[i].MethodeNr))<0
                                     then MethodenStl.Add(Stri(AnSatz.Teil[i].MethodeNr))      // autom. aufsteigend sortiert
                                 end;
                           end;
                     end;

      z:=0;
      for i:=0 to MethodenStl.Count-1 do
        begin
        { TODO -cMethode : GetMethode }
          GetMethode(ValNr(MethodenStl[i]),Methode);
          if Sprache=1 then st:=Methode.VerfahrenE else st:=Methode.VerfahrenD;
          st:=Strip(st);
          if Length(st)>0
            then
              begin
                z:=z+1;
                hStl.Add('('+Stri(z)+') '+st);  // Ziffer für später merken zum Anzeigen in den Legenden
                MethodenStl[i]:=MethodenStl[i]+'A'+Stri(z);  // Unterpunkt anzeigen mit Nummer
              end;
          if (Methode.AccNac = 1)
          and (AnSatz.Akkreditiert=1)                   //MD 30.12.2011 //MD 02.01.2012
          // MS 22.04.2021 "Nicht-Akkreditierung" erzwungen vom Anwender
          and (TAkkreditierStatus(PSatz.Akkreditiert) <> TAkkreditierStatus.akkNichtAkkreditiert) then
              begin
                MethodenStl[i]:=MethodenStl[i]+'a';  // acc anzeigen
                for j:=1 to MaxPruefItems do
                  begin                                   //falls die Methode mehrmals in der Analyse vorkommt,
                    if AnSatz.Teil[j].MethodeNr=Methode.Nummer                    //auch hier das "acc"- zeichen setzen
                      then MethodenAcc[j]:=1;  // für die Anzeige merken, (a) angeben
                    if AnSatz.Teil[j].AltMethodeNr=Methode.Nummer
                      then  MethodenAcc[j]:=1;  // für die Anzeige merken, (a) angeben
                    if AnSatz.Teil[j].FixListeNr > 0
                      then
                        begin
                          getParaFix(AnSatz.Teil[j].FixListeNr,PSatz.Messwert[j].FixListItem,ParaFix);
                          if ParaFix.Methode = Methode.Nummer
                            then MethodenAcc[j]:=1;  // für die Anzeige merken, (a) angeben
                        end;
                    if AnSatz.Teil[j].FixListeNr > 0
                      then
                        begin
                          getParaFix(AnSatz.Teil[j].FixListeNr,PSatz.Messwert[j].FixListItem,ParaFix);
                          if ParaFix.AltMethodeNr = Methode.Nummer
                            then MethodenAcc[j]:=1;  // für die Anzeige merken, (a) angeben
                        end;
                  end;
              end;
        end;

      Stl:=TStringlist.Create;
      if Sprache=1
        then
          begin
            Getliefer(PSatz.UnterauftragWer,LSatz);
            if (PSatz.Unterauftrag=1) and (LSatz.Partner = 0) and TAnalysenManager.StaticCheckUnterauftrag(Ansatz.Nummer)then
              Stl.Add(gx('664:(S) : Placed with subcontractor.'));

            Stl.Add(gx('665:(a) : accredited method.'));
            Stl.Add(gx('666:(na) : not accredited method.'));
            if (PSatz.UnterauftragWer = 70815 {Linden}) and
               ((ValNr(LizPrgNummer) = 11001) or (ValNr(LizPrgNummer) = 9999))
                 then Stl.Add('(L) : location Linden.');
            // Verfahrenstexte aus Methoden hinzufügen als Unterpunkte mit Großbuchstaben
            for i:=0 to hStl.Count-1 do
              Stl.Add(hStl[i]);
          end
        else
          begin
            Getliefer(PSatz.UnterauftragWer,LSatz);
            if (PSatz.Unterauftrag=1) and (LSatz.Partner = 0)and TAnalysenManager.StaticCheckUnterauftrag(Ansatz.Nummer)then
              Stl.Add(gx('670:(U) : Unterauftragsvergabe.'));

            Stl.Add(gx('671:(a) : akkreditierte Methode.'));
            Stl.Add(gx('672:(na) : nicht akkreditierte Methode.'));
            if (PSatz.UnterauftragWer = 70815 {Linden}) and
               ((ValNr(LizPrgNummer) = 11001) or (ValNr(LizPrgNummer) = 9999))
                  then Stl.Add('(L) : Standort Linden.');

            // Verfahrenstexte aus Methoden hinzufügen als Unterpunkte mit Großbuchstaben
            for i:=0 to hStl.Count-1 do
              Stl.Add(hStl[i]);
          end;
      st:='';
      for i:=0 to Stl.Count-1 do
        begin
          if (GetArialTextLen(34,0,0,0,st+' '+Stl[i])>6.5) or
             (Pos('<@',Stl[i])>0) or (Pos('@>',st)>0)  // neu ab 17.04.2008
            then
              begin
                while GetArialTextLen(34,0,0,0,st)<6.5 do st:=' '+st+' ';
                LegendeStl.Add(st);
                st:=Stl[i];
              end
            else st:=st+' '+Stl[i];
        end;
      if Length(st)>0
        then
          begin
            while GetArialTextLen(34,0,0,0,st)<6.5 do st:=' '+st+' ';
            LegendeStl.Add(st);
          end;
      Stl.Clear;
//MD 25.10.2012 Für den Kunden ecocert (Frankreich) soll nachfolgender Text auf der Prüfberichtslegende stehen
      if (Data.KundenNummer0=20876) or (Data.KundenNummer1=20876) or (Data.KundenNummer2=20876) or
         (Data.KundenNummer0=21174) or (Data.KundenNummer1=21174) or (Data.KundenNummer2=21174) or
         (Data.KundenNummer0=22383) or (Data.KundenNummer1=22383) or (Data.KundenNummer2=22383)
        then
           begin
             st:= 'habilité par INAO.';
             while GetArialTextLen(34,0,0,0,st)<6.5 do st:=' '+st+' ';
             LegendeStl.Add(st);
           end;
      if Sprache=1
        then
          begin
            Stl.Add(gx('669:This document may only be reproduced in full. The results given herein apply to the submitted sample only.'));
          end
        else
          begin
            Stl.Add(gx('675:Der Prüfbericht darf nur vollständig vervielfältigt werden.'));
            Stl.Add(gx('676:Das Prüfergebnis bezieht sich ausschließlich auf die dieser Untersuchung zugrundeliegende Probe.'));
          end;
      for i:=0 to Stl.Count-1 do
        begin
          st:=Stl[i];
          while GetArialTextLen(34,0,0,0,st)<6.5 do st:=' '+st+' ';
          LegendeStl.Add(st);
        end;
      Stl.Free;
      hStl.Free;

      if Length(ErgebnisSt)>0   // 1.Teil Ergebnis aus grün/gelb/rot-Ergebniszeile
        then
          begin
            lsh:=ErgebnisSt;
            while Length(lsh)>0 do
              begin
                i:=Pos('|',lsh);
                if i=0 then i:=Length(lsh)+1;
                ZeileAufbereiten(Copy(lsh,1,i-1));
                Delete(lsh,1,i);
              end;
          end;

      Stl:=TStringlist.Create;
      StlTemp:=TStringlist.Create;
      for l := 1 to 5 do
        begin
          if PSatz.ErgebnisTextNrArr[l]>0
            then
              begin
                LoadErgText(PSatz.ErgebnisTextNrArr[l],ErgText);
                GetStlFromBuffer(ErgText.Textblock,Sizeof(ErgText.Textblock),Stl);
                if Sprache=1
                  then  // vorne alles wegnehmen
                    begin
                      while (Stl.Count>0) and (Length(Stl[0])>0) do Stl.Delete(0);
                      if (Stl.Count>0) and (Length(Stl[0])=0) then Stl.Delete(0);
                    end
                  else
                    begin
                      i:=0;
                      while (i<Stl.Count) and (Length(Stl[i])>0) do i:=i+1;  // bis max. zur Leerzeile
                      while Stl.Count>i do Stl.Delete(i);
                    end;
                if stl.Count > 0
                  then for l1 := 0 to stl.Count-1 do StlTemp.Add(stl[l1]);
              end;
        end;

      if StlTemp.Count>0
        then Verarbeiten(StlTemp);   // 2.Teil Beurteilung aus ZusatzErgebnistext
      StlTemp.Free;
      Stl.Free;

    end; {ErgebnisVerarbeiten}

    Procedure Unterschrift_Generieren;
    var hZugriff : ZugriffType;
        i1, j1, k1: Integer;
        found: boolean;
    begin {Unterschrift_Generieren}
      UnterschriftStl.Clear;
      if UnterschriftY>=0
        then
          begin
            // Vertreterregelung
              st:=GetLaborgruppe(31);  // liefert Laborname|UnterschriftNr,UnterschriftNr,... Lab-Gr 31 ist für Sammelprüfberichte
              st:=GetStringabschnitt(st,1);
              found:= false;
              k1:=1;
              if Length(st)>0
                then   // es gibt eine Definition, nur diese übernehmen
                  begin
                    while (Length(st)>0) and not found do
                      begin
                        j1:=ValNr(st);
                        if j1>0
                          then
                            for i1:=1 to 30 do
                              if Fix.FixData.PruefleiterAnwesenheit_[i1]=j1
                                then begin k1:=j1; found:=True; break; end; // Eintrag gefunden
                        if not found
                          then
                            begin
                              while (Length(st)>0) and (Pos(st[1],'0123456789')>0) do Delete(st,1,1);
                              while (Length(st)>0) and (Pos(st[1],'0123456789')=0) and (length(st) > 1) do Delete(st,1,1);
                            end;
                      end;
                  end;
            st:='';
            i:= k1;
            if i>0 then i:=ZugriffNrVz.ReadInt(i) else i:=0;
            LoadZugriff(i,hZugriff);
            UnterschriftStl.Add(Strip(hZugriff.Vorname)+' '+Strip(hZugriff.Nachname));
            if Sprache = 1  then
                              lsh:=Strip(hZugriff.FunktionE)
                            else
                              lsh:=Strip(hZugriff.Funktion);
            if Length(lsh)>0
              then
                  while Length(lsh)>0 do
                    begin
                      i:=Pos('|',lsh);
                      if i=0 then i:=Length(lsh)+1;
                      UnterschriftStl.Add(Copy(lsh,1,i-1));
                      Delete(lsh,1,i);
                    end;
            if true // UnterschriftBildFlag  Variable ist noch nicht gesetzt
              then
                begin
                  st:=Strip(hZugriff.UnterschriftDatei);
                  if Length(st)>0 then st:=NormDirVz+'PERSON\SIGN\'+st;  //##
                  UnterschriftBilddatei:=st;
                end;
          end;

    end; {Unterschrift_Generieren}


begin {DruckeSammelPruefBerichtSub}
//Voreinstellungen
  AddrY:=12.0;  // Vorbelegung, falls im Kopf vergessen
  PageY:=9;
  AnalyseY:=20;
  AnalyseEndY:=65;                                                              //MD 22.03.2012
  UnterschriftY:=0; // statt 58.7;
  UnterschriftDY:=7.0; // Abstand
  GetKunde(Data.KundenNummer0,OrgKuSatz);                                       // Vorbelegung
  if KuNr=0
    then KuNr:=OrgKuSatz.Nummer; // falls 0, dann Original
  GetKunde(KuNr,KuSatz);         // kann alternativ-Kunde sein
  GrafikArt:=WFix.DruckerGrafikart[1];                  // für Laserausdrucke
  if Data.PBSprache = 2
    then Sprache:= KuSatz.Sprache
    else Sprache:= Data.PBSprache;                                              //MD 27.02.2013
  if Sprache=1
    then FortsetzungFolgt:=gx('759:to be continued...')
    else FortsetzungFolgt:=gx('760:Fortsetzung auf der nächsten Seite');
  ErgebnisStl := TStringlist.Create;
  LegendeStl := TStringlist.Create;
  UnterschriftStl := TStringlist.Create;
  MethodenStl := TStringlist.Create;
  PAStl := TStringlist.Create;

  ErgebnisYAnz :=0;
  UnterschriftYAnz :=0;
  UnterschriftBildFlag:=false;
  UnterschriftBilddatei:='';

  BestimmeFormularNr(FormularArt,Sprache,Data.PiDat,Formular1,Formular2);

//Kopf druken (Anfangsteil?)
  Anfangsteil(false);
// für den Sammelprüfbericht markierte Analysearten holen
  GetStlFromBuffer(Data.SPB_PAs,SizeOf(Data.SPB_PAs),PAStl);
  AnzahlPAs := PAStl.Count;
  ry:=AnalyseY;
  while anzahlPAs > 0 do
    begin
//Für jeden selektierte Analyse Block drucken
      ErgebnisStl.Clear;
      LegendeStl.Clear;
      if data.PruefAuftrag[Vali(PAStl[AnzahlPAs - 1])].Art > 0 then
        begin
          GetAnalyseArt(data.PruefAuftrag[Vali(PAStl[AnzahlPAs - 1])].Art,Ansatz);

          if data.Abgeschlossen = 1
            then GetArPruefung(data.PIDat,data.PILfd,Vali(PAStl[AnzahlPAs - 1]),Psatz)
            else GetPruefung(data.PIDat,data.PILfd,Vali(PAStl[AnzahlPAs - 1]),Psatz);


          if y>ry then ry:=y;
          if Y >= AnalyseEndY
            then
              begin
                Drucker.PrintNewpage;
                Anfangsteil(true);
                Y:=20; //AnalyseY ist real und momentan 20
                ry:=AnalyseY;
              end;
          if AnSatz.WerteDarstellung<>5 then
            begin
              if Sprache=1
                then
                  begin
                    //st:=gx('713:ANALYSIS REQUESTED: ')+Strip(AnSatz.LangtextE) + ' (' + stri(AnSatz.Nummer) + ')'; //MD 03.01.2012
                    st:=gx('713:ANALYSIS REQUESTED: ')+Strip(AnSatz.LangtextE) + ' (' + Copy(stri(AnSatz.Nummer), 2, length(stri(AnSatz.Nummer))-2) + ')'; //KAF 29.09.2015_
                    if (PSatz.UnterauftragWer = 70815 {Linden}) and
                       ((ValNr(LizPrgNummer) = 11001) or (ValNr(LizPrgNummer) = 9999))
                         then st:= st + ' (L)';
                  end
                else
                  begin
                    //st:=gx('714:PRÜFAUFTRAG: ')+Strip(AnSatz.LangtextD) + ' (' + stri(AnSatz.Nummer) + ')'; //MD 03.01.2012
                    st:=gx('714:PRÜFAUFTRAG: ')+Strip(AnSatz.LangtextD) + ' (' + Copy(stri(AnSatz.Nummer), 2, length(stri(AnSatz.Nummer))-2) + ')'; //KAF 25.09.2015
                    if (PSatz.UnterauftragWer = 70815 {Linden}) and
                       ((ValNr(LizPrgNummer) = 11001) or (ValNr(LizPrgNummer) = 9999))
                         then st:= st + ' (L)';
                  end;
              i:=45;
              repeat
                i:=i-1;
              until GetArialTextLen(i,1,1,0,st)<6.3;
              Drucker.SetSchrift(i,0,0,'');
              Drucker.SetStyle(1,1,0);
              Drucker.PrintXYreal(2,ry-0.5,st);
              Drucker.SetStyle(-1,-1,0);
              ry:=ry+1;
              Drucker.SetSchrift(40,0,0,'');
              if Sprache = 1
                then st:= gx('5705:Internal reference: ')
                else st:= gx('5706:Interne Referenz: ');
              st:= st + ' ' + cxPB+GetPiKey(Data.PruefAuftrag[Vali(PAStl[AnzahlPAs - 1])].PBDat,Data.PruefAuftrag[Vali(PAStl[AnzahlPAs - 1])].PBLfd);
              Drucker.PrintXYreal(2,ry - 0.3,st);
              ry:=ry+1;
              y:=trunc(ry + 0.5); // y für oberen Rand der Tabelle merken

              if KuSatz.SonderKz2=1
                then i:=0
                else i:=AnSatz.ErgebnisDarstellung;
              LoadErgebnis(i,Ergebnis);
              ErgebnisAufbereiten;

              DruckArray_zusammenstellen;
              Analyse_Werte_Drucken;

              DruckErgebnis;
              ry:= ry + 2.5;                                                      //Zwischenraum zwischen den Analysen lassen
              y:= trunc(ry + 0.5);
            end;
        end;
     AnzahlPAs := AnzahlPAs - 1
    end;
//Unterschrift vor Beurteilung generieren, damit ein Evtl. Seitenumbruch gesetzt wird.
    Unterschrift_generieren;
//Sammelbeurteilung
    Stl:=TStringList.Create;
    GetStlFromBuffer(Data.SPB_Beurteilung,Sizeof(Data.SPB_Beurteilung),Stl); // manuelle Beurteilung
    with Drucker do
    begin
      if Stl.Count>0
        then
          begin
            if ry+(Stl.Count)*0.8+3+UnterschriftYAnz>AnalyseEndY                         //Ist nicht mehr genügend Platz für Beurteilung und Unterschrift
              then
                begin
                  PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                  //MD 22.03.2012
                  PrintNewpage;
                  Anfangsteil(true);
                  SetSchrift(36,0,0,'Arial');                                     //MD 07.12.2011
                end;
            SetSchrift(40,0,0,'Arial');
            SetStyle(1,0,0);
            if Sprache=1
              then PrintXYreal(2,ry,gx('755:Interpretation:'))
              else PrintXYreal(2,ry,gx('756:Beurteilung:'));
            SetStyle(-1,0,0);
            ry:=ry+1.0;
            SetSchrift(36,0,0,'Arial');
            for i:=0 to Stl.Count-1 do
              begin
                hx:=hx+1;
                bn:=false;   // keine neue Seite anfangen
                if ry+(mx-hx+1)*0.8+UnterschriftYAnz>AnalyseEndY                     //MD 22.03.2012
                  then  // es passt nicht alles auf diese Seite rauf
                    begin
                      bn:=true;
                      if (ry+0.8<AnalyseEndY) and (hx<mx) then bn:=false; // eine Zeile vor Ende
                      if (ry+0.8>AnalyseEndY)
                        then bn:=true; // mehr passt nicht auf diese Seite
                      if (hx>=mx-1) and (ry+(mx-hx+1)*0.8+UnterschriftYAnz>AnalyseEndY) //MD 22.03.2012
                        then bn:=true;
                    end;
                if bn
                  then     // Seitenwechsel ist notwendig
                    begin
                      PrintXYreal(2,AnalyseEndY+2,FortsetzungFolgt);                  //MD 22.03.2012
                      PrintNewpage;
                      Anfangsteil(true);
                      SetSchrift(36,0,0,'Arial');                                     //MD 07.12.2011
                    end;

                st:=Stl[i];
                j:=Pos('<@',st);
                if j=0
                  then PrintXYreal(2,ry,st)
                  else  // mit Fettschrift im Text
                    begin
                      PrintXYreal(2,ry,Copy(st,1,j-1));
                      Delete(st,1,j+1);
                      SetStyle(1,0,0);
                      j:=Pos('@>',st); if j=0 then j:=Length(st)+1;
                      PrintWord(Copy(st,1,j-1));
                      SetStyle(-1,0,0);
                      Delete(st,1,j+1);
                      if Length(st)>0 then PrintWord(st);
                    end;
                ry:=ry+0.9;
              end;

          end;
   end;
//Unterschrift

  DruckUnterschrift;
  Drucker.PrintNewpage;

  PAStl.Free;
  ErgebnisStl.Free;
  LegendeStl.Free;
  UnterschriftStl.Free;
  MethodenStl.Free;
  stl.Free;

end; {DruckeSammelPrüfberichtSub}

procedure DruckeSammelPruefBericht(MitLogo: Boolean; KuNr:integer;
                             var Data   : ProbenType;
                             var Drucker: TDru);
var MaxSeitenzahl,FormularArt : integer;
    hDrucker : TDru;
begin {DruckeSammelPrüfbericht}
  if MitLogo then FormularArt:=2 else FormularArt:=1;  // Pdf / Drucker
//Maximale Seitenanzahl ermitteln

  hDrucker:=TDru.Create();
  hDrucker.Reset(1);
  DruckeSammelPruefBerichtSub(FormularArt,KuNr,0,Data,hDrucker,True); //nur als Test      //MD 17.10.2012
  MaxSeitenzahl:=hDrucker.PrintPageNr;  // max.Seitenzahl dieses Berichtes
  hDrucker.NoPrint;
  hDrucker.Free;
  if MaxSeitenzahl>0 then MaxSeitenzahl:=MaxSeitenzahl-1;
  if MaxSeitenzahl>0
    then DruckeSammelPruefBerichtSub(FormularArt,KuNr,MaxSeitenzahl,Data,Drucker,True);  //MD 17.10.2012
end; {DruckeSammelPrüfbericht}
//MD 15.04.2013 Ende

procedure DruckeEingangsbestaetigung(var Data:ProbenType; var Drucker:TDru); // ES 09.01.2016
var y,yy,Sprache : integer;
    GrafikArt : integer;
    sh,ps1,psf,psz,pss,pso,psl : astring;             //MD 12.10.2012
    ry : real;
    UnterschriftY,UnterschriftDy : real; // 0=unter dem Text, Abstand
    UnterschriftBildFlag : boolean;
    Unterseite : integer;
    KuSatz : KundenType;
    AddrY,PageY,AnalyseY,AnalyseEndY : real;
    procedure BriefkopfInterpreter(var Stl:TStringlist; var Drucker:TDru); {##}
    var i,z : integer;
        LeftFlag,b1,b2 : boolean;
        x,y,dy,Stretchfaktor : real;
        Color,Gross,Style,Dick,Art,x1,x2,y1,y2 : integer;
        st,sh,Schrift,ImageName : string;
        Bitmap : Graphics.TBitmap;
    begin
      LeftFlag:=true; Color:=0; Gross:=40; Style:=0; x:=1; y:=1; dy:=1;
      StretchFaktor:=4;
      Schrift:='COURIER NEW';
      Drucker.SetSchrift(40,0,0,'COURIER NEW');
      Drucker.SetStyle(-1,-1,-1);
      for z:=0 to Stl.Count-1 do
      begin
       st:=Stl[z];
       if Lefts(st,1)='#'
        then
          begin
            Delete(st,1,1);
            sh:=Strip(Ups(st));
            b1:=false; b2:=false;
            ImageName:='';
            while Length(sh)>0 do
             begin
              sh:=Strip(sh);
              i:=Pos(';',sh); if i=0 then i:=Length(sh)+1;
              st:=Copy(sh,1,i-1);
              Delete(sh,1,i);
              if Lefts(st,3)='XR='    then begin LeftFlag:=false; x:=Valr(Copy(st,4,15)); end;
              if Lefts(st,2)='X='     then begin LeftFlag:=true; x:=Valr(Copy(st,3,15)); end;
              if Lefts(st,2)='Y='     then y:=Valr(Copy(st,3,15));
              if Lefts(st,3)='DY='    then dy:=Valr(Copy(st,4,15));
              if Lefts(st,6)='COLOR=' then begin b1:=true; Color:=Vali(Copy(st,7,8)); end;
              if Lefts(st,2)='G='     then begin b1:=true; Gross:=Vali(Copy(st,3,3)); end;
              if Lefts(st,5)='TYPE='  then begin b1:=true; Schrift:=Copy(st,6,40); end;
              if Lefts(st,8)='STRETCH=' then StretchFaktor:=Valr(Copy(st,9,10));
              if Lefts(st,5)='BILD='  then ImageName:=Strip(Copy(st,6,50));
              if Lefts(st,6)='STYLE='
                then
                  begin
                    Style:=0; b2:=true;
                    if Pos('B',Copy(st,7,3))>0 then Style:=Style or 1;
                    if Pos('U',Copy(st,7,3))>0 then Style:=Style or 2;
                    if Pos('I',Copy(st,7,3))>0 then Style:=Style or 4;
                  end;
              if Lefts(st,7)='RAHMEN='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.RahmenXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,6)='LINIE='
                then
                  begin
                    Delete(st,1,6);
                    i:=Pos(',',st); x1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y1:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); x2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    i:=Pos(',',st); y2:=Vali(Copy(st,1,i)); if i>0 then Delete(st,1,i);
                    Dick:=ValNr(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Art:=ValNr(st);
                    Drucker.DrawXY(x1,y1,x2,y2,dick,Color,Art);
                  end;
              if Lefts(st,7)='FLÄCHE='
                then
                  begin
                    Delete(st,1,7);
                    x1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y1:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    x2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    y2:=Vali(st); i:=Pos(',',st); if i>0 then Delete(st,1,i);
                    Drucker.RechteckXY(x1,y1,x2,y2,Color);
                  end;
              if Lefts(st,9)='POSITION='
                then
                  begin
                    Delete(st,1,9);
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AddrY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);          // 12
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AnalyseY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);       // 20
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    AnalyseEndY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);    // 65
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    PageY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);          // 9
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i);  // 0
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftDY:=Valr(Copy(st,1,i-1)); if i>0 then Delete(st,1,i); // 7
                    i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                    UnterschriftBildFlag:=ValNr(Copy(st,1,i-1))=1; if i>0 then Delete(st,1,i); // 1
                    //i:=Pos(',',st); if i=0 then i:=Length(st)+1;
                  end;
             end;
            if b1 then Drucker.SetSchrift(Gross,Color,0,Schrift);
            if b2
              then
                begin
                  Drucker.SetStyle(-1,-1,-1);
                  if (Style and 1)>0 then Drucker.SetStyle(1,0,0);
                  if (Style and 2)>0 then Drucker.SetStyle(0,1,0);
                  if (Style and 4)>0 then Drucker.SetStyle(0,0,1);
                end;
            if Length(ImageName)>0
              then
                begin
                  try
                    if Ups(Rights(ImageName,4))='.JPG'
                      then
                        try
                          Bitmap:=GetJpegBitmap(NormDirVz+ImageName,0,0) // Grafik in Originalgröße aus JPG laden
                        except
                          Bitmap:=nil;  // es gibt kein Bild
                        end
                      else
                        begin
                          Bitmap:=nil;
                          if FileExists(NormDirVz+ImageName)
                            then
                              try
                                Bitmap:=TBitmap.Create;
                                Bitmap.LoadFromFile(NormDirVz+ImageName)
                              except
                                FreeAndNil(Bitmap);
                              end;
                        end;
                    if Assigned(Bitmap)
                      then
                        begin
                          if GrafikArt in [0,2]
                            then Drucker.BildXYalternativ(x,y,Bitmap,StretchFaktor);
                          if GrafikArt in [0,1]
                            then Drucker.BildXY(x,y,Bitmap,StretchFaktor);
                        end;
                  finally
                    if Assigned(Bitmap) then Bitmap.Free;
                  end;
                end;
          end
        else
          begin
            if LeftFlag
              then Drucker.PrintXYreal(x,y,st)
              else
                begin
                  Drucker.PrintXYreal(x+1,y,'');
                  Drucker.PrintXYR(-1,-2,st);
                end;
            y:=y+dy;
          end;
      end;
    end;                                                                   {##}
    procedure PrintKopf;
    var st,sh : string;
        d : TTag;
        bm : TBitmapw;
    begin
      Unterseite:=Unterseite+1;
      with Drucker do
        begin
          SetSchrift(50,0,0,'Arial');
          SetStyle(1,0,0);
          if Sprache=1
            then st:='EINGANGS-'
            else st:='EINGANGS-';
          PrintXYreal(2,PageY-1.8,st);

          if Sprache=1
            then st:='BESTÄTIGUNG No. '
            else st:='BESTÄTIGUNG Nr. ';    // an Archivierungssystem denken!
          PrintXYreal(2,PageY,st+GetPiKey(Data.PiDat,Data.PiLfd));
          xmlPbId:=GetPiKey(Data.PiDat,Data.PiLfd);

          SetSchrift(48,0,0,'Arial');
          if Sprache=1
            then st:=gx('679:DATE: ')
            else st:=gx('680:DATUM: ');
          d:=Data.PiDat;
          if d=0 then d:=DatumVali(Datum);
          PrintXYreal(48,PageY,st+Datumstri(d));
          xmlDate:=Datumstri(d);
          SetStyle(-1,0,0);
          if Sprache=1
            then st:=gx('681:PAGE ')
            else st:=gx('682:Seite ');
          PrintXYreal(80,PageY,'');
          PrintXYR(80,-2,st+Stri(Unterseite)+'/1');    // Max=1

          SetSchrift(34,0,0,'');   // statt 36

          if true //Fix.FixData.BarcodePb=1
            then
              begin
                st:=GetPiKey(Data.PiDat,Data.PiLfd);
                //st:=Rights('0000'+Stri(sonstig.DatumToScanDatum(PSatz.PbDat)),4)+Copy(st,7,4); nicht umsetzen
                bm:=MakeBarcode('AV',st);   // API - Barcode mit 9 vorweg
                SetSchrift(30,0,0,'');
                if GrafikArt in [0,2]
                  then BildXYalternativ(71,PageY+2.5,bm,1.8);
                if GrafikArt in [0,1]
                  then BildXY(71,PageY+2.5,bm,1.8);  //ist nicht besser, 7.1.2009 Willers (Blankenship)
                PrintXYreal(72,PageY+4.2,'');
                PrintXYR(80,-2,'9'+st);  // 9=API
                bm.Free;
              end;
        end;
    end;
   procedure Anfangsteil;
   var i,my,x1,x2,x3,x4 : integer;
       st : string;
       psa,psb : string;
       r : real;
       Stl : TStringlist;
       ZuSatz : ZusatzTextType;
       LSatz : Kundentype;                                                      //MD 01.11.2011
   begin {Anfangsteil}
    with Drucker do
    begin
      StartPage(2,WFix.DruckerOffset[DruckerNummer].x,WFix.DruckerOffset[DruckerNummer].y);
      GrafikArt:=WFix.DruckerGrafikart[1];                  // für Laserausdrucke
      Unterseite:=0;
      Stl:=TStringlist.Create;
      st:=NormDirVz+'FormAPI.TXT';
      if FileExists(st)
        then Stl.LoadFromFile(st);
      BriefkopfInterpreter(Stl,Drucker);   // setzt auch die Zeilenvariablen als Definition neu
      Stl.Free;

      PrintKopf;
      // hier noch einmal über die Kundennummer nachdenken ####
      psf:=Strip(KuSatz.Firma);
      psz:=Strip(KuSatz.Zusatz1);
      ps1:='';
      if Length(Strip(KuSatz.Zusatz2))>0
      then begin
        ps1:=psf;
        psf:=psz;
        psz:=Strip(KuSatz.Zusatz2);
      end; // neu ab 7.7.05

      pss:=Strip(KuSatz.Postfach);
      if Sprache=1
      then psl:=Strip(LandausLandKz(KuSatz.LandKz, false))         //MD 03.12.2013
      else psl:=Strip(LandausLandKz(KuSatz.LandKz, true));         //MD 03.12.2013

      pso:=Strip(Strip(KuSatz.PostfachPlz)+' '+Strip(KuSatz.Ort));
      if Length(pss)=0
        then
          begin
            pss:=Strip(KuSatz.KStrasse);
            pso:=Strip(Strip(KuSatz.Plz)+' '+Strip(KuSatz.Ort));
          end
        else pss:=gx('684:Postfach ')+pss;
      if Length(Strip(KuSatz.Berichtadresse.Firma))>0
        then
          begin
            ps1:='';
            psf:=Strip(KuSatz.Berichtadresse.Firma);
            psz:=Strip(KuSatz.Berichtadresse.Zusatz);
            pss:=Strip(KuSatz.Berichtadresse.Strasse);
            psl:=Strip(KuSatz.BeLand);
            pso:=Strip(Strip(KuSatz.Berichtadresse.Plz)+' '+Strip(KuSatz.Berichtadresse.Ort));
          end;
      if Length(psz)=0 then begin psz:=psf; psf:=ps1; ps1:=''; end; // erw.s.o. 7.7.05
      SetSchrift(30,0,0,'Arial');
      if Sprache=1
        then st:=gx('685:Client:')
        else st:=gx('686:Auftraggeber:');
      if Length(ps1)>0 then ry:=AddrY else ry:=AddrY+1;
      PrintXYreal(2,ry,st);
      SetSchrift(42,0,0,'Arial');
      SetStyle(1,0,0);
      r:=0;
      if Length(ps1)>0
        then PrintXYreal(2,ry+0.9,ps1);
      if Length(psf)=0
        then r:=0.5
        else PrintXYreal(2,ry+2,psf);
      PrintXYreal(2,ry+3.1-r,psz);
      PrintXYreal(2,ry+4.2-r,pss);
      if Length(psl)>0
        then
          begin
//            PrintXYreal(2,ry+5.3-r,Ups(pso));
//            PrintXYreal(2,ry+6.4-r,Ups(psl));
            PrintXYreal(2,ry+5.3-r,pso);
            PrintXYreal(2,ry+6.4-r,psl);
          end
        else
          begin
            PrintXYreal(2,ry+5.3,pso);
          end;
      SetStyle(-1,0,0);
      SetSchrift(36,0,0,'');
      if Length(Strip(KuSatz.Telefax))>0
        then PrintXYR(80,15,gx('687:FAX: ')+Strip(KuSatz.Telefax));
      if Length(Strip(KuSatz.eMail))>0
        then PrintXYR(80,16,gx('688:E-Mail: ')+Strip(KuSatz.eMail));
      {if Length(Strip(Data.Produkt))>0
        then
          begin
            if Sprache=1 then st:=gx('689:Your order no. ') else st:=gx('690:Ihre Bestell-Nr. ');
            SetStyle(1,0,0);
            PrintXYR(80,17,st+Strip(PSatz.KundenAuftrag));
            SetStyle(-1,0,0);
          end;}
// vorheriger Programmteil setzt glütige KuNr voraus -> ggf. überarbeiten ####
      y:=26; my:=y;
      RahmenXY(1,y,81,y-1,2,0,0);
      SetSchrift(36,0,0,'');
      psa:=Strip(Data.Charge1);
      psb:=Strip(Data.Charge2);
      if Length(psa)=0 then begin psa:=psb; psb:=''; end;
      if Sprache=1 then x4:=47 else x4:=52;

      yy:=0;  // psa muss immer belegt sein
      if Length(psb)>0 then yy:=yy+1;
      while GetArialTextLen(36,1,0,0,psa)>x4/10 do Delete(psa,Length(psa),1);
      while GetArialTextLen(36,1,0,0,psb)>x4/10 do Delete(psb,Length(psb),1);  // length(psb) statt (psa) ES 11.07.2011

      if Sprache=1
        then
           begin             // englisch
              SetStyle(1,0,0);
              PrintXY(2,y,gx('691:Our reference no.'));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('692:Product'));
              PrintXY(2,y+2,gx('693:Sample description / Batch'));
              x2:=25;
           end
        else
            begin
              SetStyle(1,0,0);
              PrintXY(2,y,gx('694:Unsere Proben-Nr. '));
              SetStyle(-1,0,0);
              PrintXY(2,y+1,gx('695:Produkt'));
              PrintXY(2,y+2,gx('696:Kennung / Charge'));
              x2:=19;
            end;

      SetStyle(1,0,0);
      PrintXY(x2,y,cxAPI+GetPiKey(Data.PIDat,Data.PiLfd));
      SetStyle(-1,0,0);
      PrintXY(x2,y+1,Strip(Data.Produkt));
      SetStyle(1,0,0);
      PrintXY(x2,y+2,psa);
      if yy>=1 then PrintXY(x2,y+3,psb);
      SetStyle(-1,0,0);
      y:=y+yy+3;
      for i:=my to y-1 do PrintXY(x2-1,i,':');

      Stl:=TStringlist.Create;
      for i:=0 to 12 do Stl.Add('');  // alle Felder als Leerfelder anlegen
      SetSchrift(30,0,0,'');
      if Sprache=1
        then
          begin             // englisch
            x1:=2; x2:=25; x3:=49; x4:=64;
            Stl[0]:=gx('697:Sample received on / transported by');
            Stl[1]:=gx('698:Sample temp. when received / stored');
            Stl[2]:=gx('699:Packaging / Quantity');
            Stl[3]:=gx('700:Seal');
            Stl[4]:=gx('701:Sampling');
            {--07.07.2017 XF - MK & YG möchten das nicht mehr....
            if Length(strip(Data.IntFirma)) > 0                                 //MD 07.02.2012
              then Stl[4]:= Stl[4] + ' / ' + gx('5550:Shipment');               //MD 07.02.2012
            }
            Stl[5]:=gx('702:Start / End of analysis');
            calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
            sh:=Strip(ZuSatz.TextE);
            if Length(sh)>0 then sh:=gx('703: via ')+sh;
            Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
            Stl[7]:=Strip(Data.Temperatur);
            st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
            calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
            Stl[8]:=Strip(ZuSatz.TextE)+st;
            calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
            Stl[9]:=Strip(ZuSatz.TextE)+' '+Strip(Data.Siegelnummer);
            sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('704:Client');
            {--07.07.2017 XF - MK & YG möchten das nicht mehr....
            if Length(strip(Data.IntFirma))>0                                   //MD 07.02.2012
              then sh:=sh + ' / ' + copy(strip(Data.IntFirma),1,15);            //MD 07.02.2012
            }
            Stl[10]:=sh;
          end
        else
          begin
            x1:=2; x2:=19; x3:=46; x4:=68;                                      //MD 16.12.2011
            Stl[0]:=gx('705:Probeneingang-/transport');
            Stl[1]:=gx('706:Probennahme durch');
            Stl[2]:=gx('707:Verpackung / Menge');
            Stl[3]:=gx('708:Verschlusssicherung');
            Stl[4]:=gx('709:Eingangs-/Lagertemperatur');
            {--07.07.2017 XF - MK & YG möchten das nicht mehr....
            if Length(strip(Data.IntFirma)) > 0                                 //MD 07.02.2012
              then Stl[4]:= Stl[4] + ' / ' + gx('5551:Versand');                //MD 07.02.2012
            }
//            Stl[5]:=gx('710:Beginn / Ende der Untersuchungen');
            calls.GetZusatz(izuTransporteur,Data.EingangPer,ZuSatz);
            sh:=Strip(ZuSatz.TextD);
            if Length(sh)>0 then sh:=gx('711: per ')+sh;
            Stl[6]:=DatumStri(Data.ProbenEingang)+sh;
            sh:=Strip(Data.Probenentnahme); if Length(sh)=0 then sh:=gx('712:Auftraggeber');
            {--07.07.2017 XF - MK & YG möchten das nicht mehr....
            if Length(Data.IntFirma)=0                                          //MD 07.02.2012
              then sh:=sh + ' / ' + copy(strip(Data.IntFirma),1,15);            //MD 07.02.2012
            }
            Stl[7]:=sh;
            st:=Strip(Data.Anzahl); if Length(st)>0 then st:=' / '+st;
            calls.GetZusatz(izuVerpackung,Data.Verpackung,ZuSatz);
            Stl[8]:=Strip(ZuSatz.TextD)+st;
            calls.GetZusatz(izuSicherung,Data.Sicherung,ZuSatz);
            Stl[9]:=Strip(ZuSatz.TextD)+' '+Strip(Data.Siegelnummer);
            Stl[10]:=Strip(Data.Temperatur);
          end;

          //KAF 18.09.2015
          if (Length(Stl[8]) > 37) then
          begin
            Stl[8]:=Copy(Stl[8], 0, 37);
          end;

      for i:=0 to 2 do
        begin
          PrintXY(x1,y+i,Stl[0+i]);
          PrintXY(x2-1,y+i,':');
          PrintXY(x2,y+i,Stl[6+i]);
          PrintXY(x3,y+i,Stl[3+i]);
          PrintXY(x4-1,y+i,':');
          PrintXY(x4,y+i,Stl[9+i]);
        end;
      y:=y+2;
      RahmenXY(1,y+1,81,y,2,0,0);
      Stl.Free;

      //my:=y+2;  // 12.03.08 Platz einsparen
      SetSchrift(40,0,0,'');
      y:=y+6;

      PrintXY(x1,y,'Sehr geehrte Damen und Herren,');
      y:=y+2;
      PrintXY(x1,y,'wir haben die oben angegebene Probe erhalten und unter der Nummer '+cxAPI+GetPiKey(Data.PIDat,Data.PiLfd)+
                   ' in unserem');
      y:=y+1;
      PrintXY(x1,y,'System erfasst. Bitte senden Sie uns schnellstmöglich den zugehörigen Untersuchungsauftrag zu.');
      y:=y+2;
      PrintXY(x1,y,'Falls wir keinen Auftrag bekommen, müssen wir die Probe in 14 Tagen wieder vernichten.');
      y:=y+4;
      PrintXY(x1,y,'Mit freundlichem Gruß');
      y:=y+3;
      PrintXY(x1,y,'Intertek-Probenannahme');


    end;
   end; {Anfangsteil}
begin
  GetKunde(Data.KundenNummer0,KuSatz);
  Anfangsteil;  // verwendet die Datei FormAPI.TXT
end;

end.
