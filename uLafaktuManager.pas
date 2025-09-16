unit uLafaktuManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,Typen,Data.Win.ADODB,
  uGutschrift, uRechnung, uLafaktuDB, uLafaktu, uAuftragKopf, uAuftragPos, uRechnungPos, uGutschriftPos,
  System.Generics.Collections, System.Generics.Defaults, uException, uInfoTextManager,
  Data.DB,SyncObjs,uLafaktuMemData, uArtikelManager, uProtokoll, dProbe, uLafaktuTyp;

type
  TFakturKopfDB_Fn = procedure (aBelegKopf: IFakturBelegKopf) of object;
  TFakturSavePosFn = function (aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer): Integer of object;
  TFakturPosFn = procedure (aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>) of object;
  TFakturPosCheckFn = reference to function(aPosNr:Integer;aFakturPos: IFakturBelegPos):Boolean;
  TLafaktuActionFn = reference to procedure( aJahr : Integer);
  TLafaktuFehlerFn = reference to procedure;
  TLafaktuDoLockedMemDataFn = reference to procedure;
  TLafaktuDoFakturRecordisLocked = reference to procedure(E:EFakturRecordisLocked);
  TLafaktuDoEFakturFileNotExists = reference to procedure(E:EFakturFileNotExists);
  TBuchungSetValueFn = reference to procedure;
  TDoAfterLoadBeleg = reference to procedure(aFakturBelegKopf: IFakturBelegKopf);
  TOpenBelegDateiFn = reference to procedure;

  TSaveAuftragKopfPrimFn = function (aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: integer; aBestellDat: Tdatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: integer; aRechDat: TDateTime; const aRechnungNummer: string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: integer; aSkontoProzent: extended; aNettoTage: integer; aSkontoZiel: TDateTime; aSkontoAbzug: int64; aNettoZiel: TDateTime; aErledigt, aFibuFertig: integer; const aKuName3: string; aSprache, aMwstKz, aPaList01,
      aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20, aPaList21, aPaList22, aPaList23, aPaList24, aPaList25, aPaList26, aPaList27, aPaList28, aPaList29, aPaList30: integer; const aUmstId: string; aAltRgKopf: integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: integer; aID: integer = 0): Integer of object;
  TSaveAuftragPosPrimFn = function (aAuftragKopfNummer, aBelegNr, aPos: Integer; aBelegArt: char; aLaNummer: integer; const aBezeichnung: string; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto: extended; aMwstKz: integer; aGesamtBrutto: extended; const aEinheit: string; aBemerkungKennz: integer; aRabattProzent: extended; aBiodataArbeit_, aPaketFlag: integer; const aStrukturKey: string; aEinzelUsd, aGesamtUsd: extended; aStatus: TLafaktuStatus; aUlfd: integer; aID: integer = 0): Integer of object;
  TSaveAuftragKopf = function (aFakturBelegKopf: IFakturBelegKopf; aID: Integer = 0): Integer of object;
  TLafaktuManager = class(TInterfacedObject)
  private
    type
      TAuswertDatum = record
        VonDatumInt: Integer;
        BisDatumInt: Integer;
        VonDatum: TDateTime;
        BisDatum: TDateTime;
      end;

  private
    fAbbruch: Boolean;
    fArtikelManager: TArtikelManager;
    fEqualCheck: Boolean;
    fFehler: TStringlist;
    fGutschriftFileStream: TFileStream;
    fGutschriftList: TGutschriftList;
    fLafaktuDB: TLafaktuDB;
    fLafaktuMemData: TLafaktuMemData;
    fMemDataIsLoadingEvent: THandle;
    fMitInfo: Boolean;
    fMsgWin: THandle;
    {{
    Field fProgressbarData.
    }
    fProgressbarData: TProgressbarHelper;
    fQR_Beleg: TADOQuery;
    fQR_Buchung: TADOQuery;
    fQR_Keyword: TADOQuery;
    fRechnungFileStream: TFileStream;
    fRechnungList: TRechnungList;
    fAutoExport: Boolean;
    fProtokoll: TProtokoll;
    fProbeData: TProbeData;
    fFaktuSatzList: TFaktusatzList;
    function CreateFakturPos(aBelegArt: Char; aJahr, aNummer: Integer): IFakturBelegPos;
    procedure DoCopyBelegKopfToMemTable(aFakturBelegKopf: IFakturBelegKopf);
    procedure DoExportBelegKopfDB(aFakturBelegKopf: IFakturBelegKopf);
    procedure DoExportGutPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
    procedure DoExportPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>; aFileStream: TFileStream; aBelegArt: Char);
    procedure DoExportPrim(aVonDatum, aBisDatum: TDateTime; aExportBelegKopfDB: TFakturKopfDB_Fn; aExportBelegPosFn: TFakturPosFn; aLafaktuBelegTyp: TLafaktuBelegTyp; aLafaktuDoFakturRecordisLocked: TLafaktuDoFakturRecordisLocked; aLafaktuDoEFakturFileNotExists: TLafaktuDoEFakturFileNotExists);
    procedure DoExportBeleg(aBelegKopf: IFakturBelegKopf; aExportBelegKopfDB: TFakturKopfDB_Fn; aExportBelegPosFn: TFakturPosFn; aLafaktuBelegTyp: TLafaktuBelegTyp; aLafaktuDoFakturRecordisLocked: TLafaktuDoFakturRecordisLocked; aLafaktuDoEFakturFileNotExists: TLafaktuDoEFakturFileNotExists; aExportInfoListe: TStringList = nil); overload;
    procedure DoExportPrimLevel2(aBelegKopf: IFakturBelegKopf; aExportBelegKopfDB: TFakturKopfDB_Fn; aExportBelegPosFn: TFakturPosFn; aLafaktuBelegTyp: TLafaktuBelegTyp; aExportInfoListe: TStringList = nil); overload;
    procedure DoExportRgPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
    procedure DoInfo(aAutoRun: Boolean; aInfoFn: TInfoFn);
    procedure DoMemDataPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf);
    procedure DoPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aFileStream: TFileStream; aBelegArt: Char; aExportFakturSavePosFn: TFakturSavePosFn; aFakturPosCheckFn: TFakturPosCheckFn = nil);
    function GetMemDataKopf: TDataset;
    function GetMemDataPos: TDataset;
    procedure DoBelegDatei(var aBelegDatei: Textfile; const aBelegDateiName: string; aOpenBelegDateiFn: TOpenBelegDateiFn); overload;
    function PruefAuswertDatum(const aData: AuftragType_LaFaktu; aAuswertDatum: TAuswertDatum; aAutoRun: Boolean): Boolean;
    function SaveAuftragKopf(aFakturBelegKopf: IFakturBelegKopf; aSaveAuftragKopfPrimFn: TSaveAuftragKopfPrimFn): Integer;
    function SaveAuftragPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer): Integer;
    {{
    Vergleicht den Ladis-Beleg-Kopf mit dem, aus dem DB-Datensatz, auf dem Query aktuell steht.
    Gibt „true“ bei Gleichheit zurueck, sonst „false“.
    Etwaige Ungleichheiten werden in der Protokoll-Liste „fUngleichheiten“ notiert.
    }
    function VergleicheKopf(aBelegKopf: AuftragType): Boolean;
    function VergleichePos(aBelegPos: LafaktuAuftragPostenType): Boolean;
    function Weitermachen(aLastModyfiedDateUnix, aRechnungNr: int64): Boolean;
  public
    constructor Create(aMitInfo: Boolean; aMsgWin: THandle); reintroduce;
    destructor Destroy; override;
    procedure AuswertWirtschaftsprueferCSV(aAutoRun: Boolean; vz: string = '');
    procedure AuswertWirtschaftsprueferDB(aAutoRun: Boolean; vz: string = '');
    procedure ClearBrowData;
    procedure DoAbbruch(Sender: TObject);
    procedure DoAction(aActionProc: TLafaktuActionFn; aFehlerProc: TLafaktuFehlerFn = nil; const aInfoText: string = '');
    {{
    Diese Methode dient dem automatischen Export von Gutschriften und Rechnungen in die DB.
    In der Ladis.ini ist der Name einer Textdatei, in der sich die Rechnungs und Gutschriftsnummern aus Lafaktu befinden,
    die beim Speichern in Lafaktu dort hineingeschrieben werden.
    }
    procedure DoAutoExport;
    procedure DoExport(aVonDatum, aBisDatum: TDateTime);
    procedure DoExportBelegDB(aBelegKopf: IFakturBelegKopf; aLafaktuBelegTyp: TLafaktuBelegTyp; aLafaktuDoFakturRecordisLocked: TLafaktuDoFakturRecordisLocked; aLafaktuDoEFakturFileNotExists: TLafaktuDoEFakturFileNotExists);
    procedure DoMemData(aClearBrowData: Boolean);
    function LadeEinenBeleg(aBelegNr: Integer; aLafakturBelegTyp: TLafaktuBelegTyp; aLafaktuDoFakturRecordisLocked: TLafaktuDoFakturRecordisLocked; aLafaktuDoEFakturFileNotExists: TLafaktuDoEFakturFileNotExists; aDoAfterLoadBeleg: TDoAfterLoadBeleg = nil): Boolean;
    procedure LadisLoadVonBisBelegDatum(aVonDatum, aBisDatum: TDateTime; aBelegListe: TLafaktuKopfDataListe; aBelegTyp: TLafaktuBelegTyp); overload; stdcall;
    class procedure StaticAuswertWirtschaftsprueferCSV(aAutoRun: Boolean; const aFiBuUebergabeVerzeichnis: string = ''); static;
    class procedure StaticAuswertWirtschaftsprueferDB(aAutoRun: Boolean; const aFiBuUebergabeVerzeichnis: string = ''); static;
    class procedure StaticDoAutoExport;
    class procedure StaticDoExport(aVonDatum, aBisDatum: TDateTime; aMitInfo: Boolean); static;
    class procedure StaticShowBelege; static;
    {{
    Dieser Code dieser Routine simuliert die Rechnungserstellung, wie sie in LaFaktu durchgeführt wird. Simulieren heißt, es wird nicht gespeichert.
    }
    procedure DoRechnungPA;
    class procedure StaticDoRechnungPA; static;
    procedure LadeAlleLafaktusaetze(aFaktsatzListe: TFaktusatzList = nil);
    function LadeEinenLafaktusatz(aPA: Integer; var aFaktuSatz: TFaktuTyp): Boolean;
    class procedure StaticDoFaktuSaetze; static;
    function NeuLafaktu(aPA, aKundeNr: Integer; aPaDat, aPiDat: TDatetime): Integer;
    class function StaticNeuLafaktu(aPA, aKundeNr: Integer; aPaDat, aPiDat: TDatetime): Integer; static;
    property EqualCheck: Boolean read fEqualCheck write fEqualCheck;
    property GutschriftList: TGutschriftList read fGutschriftList write fGutschriftList;
    property LafaktuMemData: TLafaktuMemData read fLafaktuMemData write fLafaktuMemData;
    property MemDataIsLoadingEvent: THandle read fMemDataIsLoadingEvent;
    property MemDataKopf: TDataset read GetMemDataKopf;
    property MemDataPos: TDataset read GetMemDataPos;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property RechnungList: TRechnungList read fRechnungList write fRechnungList;
    property FaktuSatzList: TFaktusatzList read fFaktuSatzList;
  end;


implementation

uses uDatei, Funktion, IOUtils, Sonstig, FmtBCD, uLafaktuBelegForm, DateUtils,Variants,inifiles, dDB,
  Calls, uConvertDatum, Druck1, Mvz, InfoText, NetzIO, uLafaktuFixDaten, uEMail, JclStrings, uNummernliste, uStringlistEx, uBuchung, uProbe;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TLafaktuManager ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TLafaktuManager.Create(aMitInfo: Boolean; aMsgWin: THandle);
var
  s: string;
begin
  inherited Create;
  fProbeData:= TProbeData.Create(nil);
  fLafaktuMemData := TLafaktuMemData.Create(nil);
  fMemDataIsLoadingEvent := CreateEvent(nil, true, true, '');
  fGutschriftList := TGutschriftList.Create();
  fRechnungList := TRechnungList.Create();
  fLafaktuDB := TLafaktuDB.Create();
  fFehler := TStringList.Create();
  fProgressbarData := TProgressbarHelper.Create(Integer(Self), DoAbbruch);
  fMitInfo := aMitInfo;
  fMsgWin := aMsgWin;

  fQR_Buchung := TADOQuery.Create(nil);
  fQR_Buchung.Connection:= DataDB.MainCon;
  fQR_Buchung.Prepared := true;

  fQR_Beleg:= TADOQuery.Create(nil);
  fQR_Beleg.Connection:= DataDB.MainCon;
  fQR_Beleg.Prepared := true;

  fQR_Keyword := TADOQuery.Create(nil);
  fQR_Keyword.Connection:= DataDB.MainCon;
  fArtikelManager := TArtikelManager.Create();

  s := ExtractFilePath(ParamStr(0)) +'Lafaktu-Import';
  fProtokoll :=  TProtokoll.Create( s
                                   ,'Lafaktu-Import'
                                   ,'.prot' // Prot-Datei-Extension
                                   ,30 // TageZurueck
                                   , 10000 // MaxProtZeilen
                                   ,uqfTag
                                   ,' --- Import-Start' // HeaderSuffix,
                                   ,' --- Import-Ende' // FooterSuffix
                                   ,TEmail.TEmailTyp.LafaktuImport
                                   ,'Fehler bei Lafaktu-Import');
  fFaktuSatzList := TFaktuSatzList.Create();
end;

destructor TLafaktuManager.Destroy;
begin
  FreeAndNil(fFaktuSatzList);
  FreeAndNil(fProbeData);
  FreeAndNil(fProtokoll);
  FreeAndNil(fArtikelManager);
  FreeAndNil(fQR_Keyword);
  FreeAndNil(fQR_Buchung);
  FreeAndNil(fQR_Beleg);
  FreeAndNil(fLafaktuMemData);
  FreeAndNil(fProgressbarData);
  FreeAndNil(fFehler);
  FreeAndNil(fLafaktuDB);
  FreeAndNil(fRechnungList);
  FreeAndNil(fGutschriftList);
  inherited Destroy;
end;

procedure TLafaktuManager.AuswertWirtschaftsprueferCSV(aAutoRun: Boolean; vz: string = '');
var z,k,ks,nr,sn,MerkLaNr : integer;
    st,fn : string;
    sa : astring;
    ne,br : int64;
    //GutSumE,RgSumE,GutSumD,RgSumD_ : int64;
    GutAnz,RgAnz : integer;
    //BiodataRgNetto,BiodataRgBrutto,BiodataGutNetto,BiodataGutBrutto : int64;
    ApplicaRgNettoE,ApplicaRgBruttoE,ApplicaGutNettoE,ApplicaGutBruttoE : int64;
    ApplicaRgNettoD,ApplicaRgBruttoD,ApplicaGutNettoD,ApplicaGutBruttoD : array [0..3] of int64;
    b,found : boolean;
    //Errorcode : integer;
    BuchMJ : TMonatJahr;
    KostenStl : TStringlist;
    KontenStl : TStringlist;
    KontoStkzStl : TStringlist;
    IntercompanyStl : TStringlist;
    Data : AuftragType_LaFaktu;
    KuSatz : KundenType;
    Drucker:TDru;
    Jahr : integer;
    Struktur : StrukturType;
    fAuftrag : integer;
    AuftragNrVz : TMVerz;
    fProforma : integer;
    ProformaVz : TMVerz;
    AnSatz : AnalyseType;
    ArSatz : ArtikelType;
    PaketSatz : PaketType;
    VonDat,BisDat : TTag;
    Info : TInfoTextanzeige;
    CsvFs : TFileStream;
    mLafaktuFixDaten: TLafaktuFixDaten;
    KostArr : array [1..5] of record Kostenstelle,Anteil : integer; end;
    ar : record
                               Konto,GKonto : integer;
                               Netto,Mw,Brutto : int64;
                               Mwkz : byte;
                               Kost : integer;
                           end;
    procedure BucheCSV(StKz1:byte; Kto1,GKto1,Kost1:integer; Betrag1,Netto1:int64; PiNr,PbNr,PaNr,ArtNr,Probenbez:string; PosNr:integer);
    var i,j : integer;
        In16 : boolean;
        txt,st,ps : string;
        sa : astring;
        sh : char;
    begin
      if Gkto1=0 then exit;
      //Kost1:=0;  // derzeit hier nicht verwenden
      GetKunde(Data.KuNummer,KuSatz);
      In16:=false;
      if StKz1=3 then In16:=true;  // 07.07.2020 es muss der zweite Eintrag hinter dem Konto genommen werden
      StKz1:=0; // jetzt automatisch selbst belegen
      for i:=0 to KontoStkzStl.Count-1 do
        begin
          st:=KontoStkzStl[i];
          j:=Pos(';',st);
          if j>0
            then
              begin
                if ValNr(Copy(st,1,j-1))=GKto1
                  then
                    begin
                      StKz1:=ValNr(Copy(st,j+1,5));  // wird hiermit neu belegt
                      if In16
                        then
                          begin
                            Delete(st,1,j);
                            j:=Pos(';',st);
                            if j>0
                              then StKz1:=ValNr(Copy(st,j+1,5));  // den zweiten Eintrag nehmen
                          end;
                      break;                         // nicht mehr weitersuchen, 1.Fundstelle nehmen
                    end;
              end;
        end;
      if KuSatz.InterCompanyKz=1   // 1=Intercompany-Kennzeichen, Konto übersetzen
        then
          begin
            for i:=0 to IntercompanyStl.Count-1 do
              begin
                st:=IntercompanyStl[i];
                j:=Pos(';',st);
                if j>0
                  then
                    begin
                      if ValNr(Copy(st,1,j-1))=GKto1
                        then
                          begin
                            GKto1:=ValNr(Copy(st,j+1,8));  // wird hiermit neu belegt
                            break;                         // nicht nochmal weitersuchen!
                          end;
                    end;
              end;
          end;
      sh:='S';
      Txt:='K:'+Strip(Data.KuName1);
      if (Data.RechGut='G') or (Data.RechGut='H')
        then
          begin
            Betrag1:=-Betrag1;                   // nicht umdrehen
            Netto1:=-Netto1;
            ar.Netto:=-ar.Netto;   // hinzugefügt 18.05.2009 fraglich 30.10.2017
            ar.Mw:=-ar.Mw;
            ar.Brutto:=-ar.Brutto;
            Txt:='G:'+Strip(Data.KuName1);
          end;
      if Data.KuNummer>0
        then
          begin
            if (KuSatz.FibuKuNr<>KuSatz.Nummer) and (KuSatz.FibuKuNr>0)
              then
                begin
                  Txt:=Txt+' '+Stri(KuSatz.Nummer); // 09.08.2016 Fr.Gamradt
                  {Data.KuNummer:=KuSatz.FibuKuNr;  // 20.06.2016 neues Feld umsetzen, falls belegt
                  if (Data.KuNummer<10000) or (Data.KuNummer>29999)
                    then Data.KuNummer:=0; // Fehler vermeiden/produzieren
                  Kto1:=Data.KuNummer; } // 22.08.2016 nachgebessert
                  Kto1:=KuSatz.FibuKuNr; // 29.08.2016 nachgebessert, nicht den übergeordneten Datensatz ändern!!! Folgezeile sonst falsch
                  if (Kto1<10000) or (Kto1>29999)
                    then Kto1:=0; // Fehler vermeiden/produzieren
                end;
          end;
      if ar.Mwkz=1
        then                // mw neu errechnen wg. Verprobung, P.Schneider(Desk) 07.06.2010
          begin
            ar.Mw:=Val64(Rdm(ar.Netto*19/10000));  // 19%
            ar.Brutto:=ar.Netto+ar.Mw;
            Betrag1:=ar.Brutto;
            Netto1:=ar.Netto;
          end;
      if ar.Mwkz=3
        then                // mw neu errechnen 07.07.2020 mit 16%
          begin
            ar.Mw:=Val64(Rdm(ar.Netto*16/10000));  // 16%
            ar.Brutto:=ar.Netto+ar.Mw;
            Betrag1:=ar.Brutto;
            Netto1:=ar.Netto;
          end;

      with Drucker do
        begin
          if (PrintNr<=0) or (PrintNr>65)
            then
              begin
                if PrintNr>0 then PrintNewpage;
                StartPage(2,Sonstig.WFix.DruckerOffset[PrintNr].x,WFix.DruckerOffset[PrintNr].y);
//                PrintStand('Wirtschaftsprüfer-Liste '+DatumStriKurz(VonDat)+'-'+DatumStriKurz(BisDat));
                PrintNr:=5;
                SetSchrift(36,0,0,'');
                PrintXYR(8,-1,'Ku.Nr');
                PrintXYR(17,-1,'Konto');
                PrintXYR(23,-1,'Mw-Kz');
                PrintXYR(32,-1,'Netto');
                PrintXYR(45,-1,'Bruttobetrag');
                PrintXY(50,-1,'Rg-Nummer');
                PrintXY(60,-1,'Buchungstext');
                RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                PrintNewline;
              end;
          PrintXYR( 8,-1,Stri(Kto1));
          PrintXYR(17,-1,Stri(GKto1));
          PrintXYR(23,-1,Stri(Stkz1));
          PrintXYR(32,-1,Rdm64(Netto1));
          PrintXYR(45,-1,Rdm64(Betrag1));
          PrintXY (47,-1,sh);
          PrintXY (50,-1,Lefts(Strip(Data.RechnungNummer),12));
          PrintXY (60,-1,Lefts(Txt,22));
          if Data.UsdEurKurs_>0
            then
              case Data.UsdArt of
               0 : PrintXY(80,-1,'$');  // in USD erstellt
               1 : PrintXY(81,-1,'CAD');  // 27.08.2019
               else PrintXY(80,-1,'---');
              end;
          PrintNewline;
        end;

      ps:='"'+Strip(Data.RechnungNummer)+'";'+
          '"'+Stri(PosNr)+'";'+
          '"D'+Stri(Kto1)+'";"'+
          Rights('00000'+Stri(GKto1),5)+'";"'+
          Stri(StKz1)+'";"'+     // abhängig vom Erlöskonto, 101 o. 226 o. 0 o. 99, s.o.
          Rdm64k(Netto1)+'";"'+
          Rdm64k(Betrag1)+'";"'+
          Strip(Txt)+'";"';
      st:=DatumStri(Data.RechDat); Delete(st,7,2);
      ps:=ps+
          st+'";';
      if Data.UsdEurKurs_>0   // 10.07.2017 lt. Mail Fr.Nolte
        then
          case Data.UsdArt of
           0 : ps:=ps+'"USD";';
           1 : ps:=ps+'"CAD";';
           2 : ps:=ps+'"---";';
          end
        else ps:=ps+'"EUR";';
      ps:=ps+
          '"'+Strip(PiNr)+'";'+
          '"'+Strip(PbNr)+'";'+
          '"'+Strip(PaNr)+'";'+
          '"'+Strip(ArtNr)+'";'+
          '"'+Strip(ProbenBez)+'";';  // 19.02.2019

      ps:=ps+#$0d#$0a;
      sa:=Ansistring(ps);
      CsvFs.Write(sa[1],Length(sa));

      if (Data.RechGut='G') or (Data.RechGut='H')
        then
                  begin
                    GutAnz:=GutAnz+1;
                    {if Data.UsdEurKurs>0
                      then GutSumD:=GutSumD+Betrag1
                      else GutSumE:=GutSumE+Betrag1;}
                  end
        else
                  begin
                    RgAnz:=RgAnz+1;
                    {if Data.UsdEurKurs>0
                      then RgSumD_:=RgSumD_+Betrag1
                      else RgSumE:=RgSumE+Betrag1;}
                  end;
      //zs:=Rights('0'+Stri(Data.SkontoTage),2)+'00'+Rights('0'+Stri(Data.NettoTage),2);
    end;
    procedure Einsummieren(Netto,Brutto:int64);
    begin
                            if (Data.RechGut='G') or (Data.RechGut='H')
                              then
                                begin
                                  if Data.UsdEurKurs_>0
                                    then
                                      begin
                                        ApplicaGutNettoD[Data.UsdArt]:=ApplicaGutNettoD[Data.UsdArt]-Netto;
                                        ApplicaGutBruttoD[Data.UsdArt]:=ApplicaGutBruttoD[Data.UsdArt]-Brutto;
                                      end
                                    else
                                      begin
                                        ApplicaGutNettoE:=ApplicaGutNettoE-Netto;
                                        ApplicaGutBruttoE:=ApplicaGutBruttoE-Brutto;
                                      end;
                                end
                              else
                                begin
                                  if Data.UsdEurKurs_>0
                                    then
                                      begin
                                        ApplicaRgNettoD[Data.UsdArt]:=ApplicaRgNettoD[Data.UsdArt]+Netto;
                                        ApplicaRgBruttoD[Data.UsdArt]:=ApplicaRgBruttoD[Data.UsdArt]+Brutto;
                                      end
                                    else
                                      begin
                                        ApplicaRgNettoE:=ApplicaRgNettoE+Netto;
                                        ApplicaRgBruttoE:=ApplicaRgBruttoE+Brutto;
                                      end;
                                end;
    end;
    procedure EinenAuftragVerbuchen(RgArt,nr:integer; PRabatt:real);
    var i,j,k,AnzKs,MwKz,PosNr : integer;
        r,MwSatz : real;
        //cbr,cne,gbr,gne : int64;
        mj,LastArchivMJ : TMonatJahr;
        //traceflag : boolean;
        //NichtNull : boolean;
        BereitsGebuchtFlag : boolean;
        st : string;
        LastPiNr,LastPbNr,LastPaNr,LastProbBez : string;
        //Stl : TStringlist;
        fa : TFilestream;
        PrSatz : ProbenType;
        AufSatz : AuftragPostenType_LaFaktu;
    begin
      //Stl:=TStringlist.Create;
      Clear(ar,Sizeof(ar));
      MerkLaNr:=0; LastPiNr:=''; LastArchivMj:=0; LastPbNr:=''; LastPaNr:=''; LastProbBez:='';
      OpenAuftrag(RgArt,Jahr,nr,fa);
      fa.Position:=0;
      //gbr:=0; gne:=0;
      PosNr:=0; BereitsGebuchtFlag:=false;
      while fa.Position<fa.Size do
        begin
          fa.Read(AufSatz,Sizeof(AufSatz));
          if AufSatz.LaNummer>0
            then MerkLaNr:=AufSatz.LaNummer;
          if 40811>0 then PosNr:=PosNr+1;
          st:=Strip(AufSatz.Bezeichnung);
          if (Pos('Intertek-Auftrag-Nr. ',st)=1) or        // nach PA-Nr suchen, ist so fest verankert
             (Pos('Intertek-Order-No. ',st)=1)
            then
              begin
                i:=Pos(' ',st); if i>0 then Delete(st,1,i);
                st:=Strip(st);
                LastPaNr:=Copy(st,1,8);  // PA-Nr extrahiert
              end;
          st:=Strip(AufSatz.Bezeichnung);
          if (Pos('Prüfbericht-Nr. PB',st)=1)          // nach PB-Nr suchen, mit festen Texten
            then
              begin
                i:=Pos('PB',st); if i>0 then Delete(st,1,i+1);
                i:=Pos('vom',st); if i>0 then Delete(st,i,255);
                st:=Strip(st);
                LastPbNr:='PB'+Copy(st,1,14);  // PB-Nr extrahiert
              end;
          st:=Strip(AufSatz.Bezeichnung);
          if (Pos('Analytical Report No.',st)=1)
            then
              begin
                i:=Pos('No.',st); if i>0 then Delete(st,1,i+2);
                i:=Pos('dated',st); if i>0 then Delete(st,i,255);
                st:=Strip(st);
                LastPbNr:='PB'+Copy(st,1,14);  // PB-Nr extrahiert
              end;

          st:=Strip(AufSatz.Bezeichnung);
          if (Pos('Unsere Nr: PI',st)=1) or        // 17.02.2012 zusätzliche Suche über PI eingebaut
             (Pos('Our Reference: PI',st)=1)
            then
              begin
                i:=Pos(':',st); if i>0 then Delete(st,1,i);
                st:=Strip(st);
                if Copy(st,1,2)='PI' then Delete(st,1,2) else st:='';
                LastPiNr:=Copy(st,1,10);  // PI-Nr extrahiert
                mj:=GetMJ(Vali(Copy(LastPiNr,3,2)),Vali(Copy(LastPiNr,1,2))+2000);
                if mj<>LastArchivMj
                  then OpenArchiv(mj);
                LastArchivMj:=mj;
              end;

          st:=Strip(AufSatz.Bezeichnung);
          if (Pos('Ihre Probe: ',st)=1) or        // 19.02.2019 zusätzliche Angabe für Excelliste
             (Pos('Your Reference: ',st)=1)
            then
              begin
                i:=Pos(':',st); if i>0 then Delete(st,1,i);
                st:=Strip(st);
                LastProbBez:=st;  // Probenbezeichnung extrahiert
              end;

          if RgArt=2
            then    // eine Proforma-Rg verbuchen, Rabatt berücksichtigen
              begin
                AufSatz.RabattProzentNeu:=AufSatz.RabattProzentNeu+PRabatt;
                r:=Round(AufSatz.Menge*AufSatz.Einzelpreis);
                r:=Round(r-r*AufSatz.RabattProzentNeu/100);
                AufSatz.GesamtNetto:=Val64(Rdms(r));
                AufSatz.GesamtBrutto:=AufSatz.GesamtNetto;
                MwKz:=AufSatz.MwstKz;
                if Data.MwstKz=0 then MwKz:=0;
                if MwKz in [1..3]
                  then MwSatz:=Data.RechnungMwstSatz[MwKz]
                  else MwSatz:=0;
                if MwSatz>0
                  then AufSatz.GesamtBrutto:=AufSatz.GesamtBrutto+Val64(Rdm(AufSatz.GesamtNetto*MwSatz/10000));
              end;
          if AufSatz.GesamtNetto<>0  // true nicht möglich 09.08.2016 auch Null-Rechnungen verbuchen
            then
              begin
                //traceflag:=false;
                //cbr:=0; cne:=0;
                //gbr:=gbr+AufSatz.GesamtBrutto;
                //gne:=gne+AufSatz.GesamtNetto;
                {
                if (MerkLanr=13037021) or
                 (MerkLanr=13037170) or
                 (MerkLanr=13037031) or
                 (MerkLanr=13037020) or
                 (MerkLanr=13037030)
                then
                  begin
                    for j:=1 to ParamCount do if Ups(ParamStr(j))='/T' then TraceFlag:=true;
                  end; }
                k:=AnalyseVz.ReadInt(MerkLanr);           // Umstieg in 5/2011 von alt auf neu: andere Nr
                if (Length(Stri(MerkLaNr))>=8) or (k>0)
                  then
                    begin
                      //k:=AnalyseVz.ReadInt(MerkLanr);
                      LoadAnalyseart(k,AnSatz);
                      //k:=0;
                      j:=StrukturVz.ReadStr(AufSatz.StrukturKey); // für eindeutige Zuordnung notwendig
                      if j=0
                        then     // hole jetzt über die PI-Nummer die gültige Struktur
                          begin
                            j:=ProbPiVz.ReadStr(Ansistring(LastPiNr));
                            LoadProbe(j,PrSatz);
                            j:=StrukturVz.ReadStr(Ansistring(PrSatz.StrukturKey));
                          end;
                      if (j=0) and (LastArchivMj>0)
                        then     // hole jetzt über die Archiv-PI-Nummer die gültige Struktur
                          begin
                            j:=ArProbPiVz.ReadStr(Ansistring(LastPiNr));
                            LoadArProbe(j,PrSatz);
                            j:=StrukturVz.ReadStr(PrSatz.StrukturKey);
                          end;
                      if j=0 then j:=StrukturVz.ReadStr(AnSatz.StrukturKey[1]); // Zuordnung nach Analysenart nur für (1) möglich
                      ReadDatenSatz(fStruktur,j,Struktur);

                      if AufSatz.MwstKz>0
                        then
                          begin
                            k:=Struktur.KontoInland;
                            if Length(Strip(Data.KuLand))>0
                            then
                            if Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU'
                              then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
                              //then k:=Struktur.KontoEgAusland;  // 19.01.2012 Sonderfälle mit MWSt+ohne UStID
                          end
                        else
                          if Length(Strip(Data.UmstId))>0
                            then k:=Struktur.KontoEgAusland
                            else k:=Struktur.KontoSoAusland;
                      //ks:=AnSatz.Kostenstellen[1].Kostenstelle; // hier anteilig einbauen!
                      Clear(KostArr,Sizeof(KostArr));
                      Anzks:=0;
                      for i:=1 to 5 do
                        if (AnSatz.Kostenstellen5[i].Kostenstelle>0) and (AnSatz.Kostenstellen5[i].Anteil>0)
                          then
                            begin
                              AnzKs:=AnzKs+1;
                              KostArr[AnzKs].Kostenstelle:=AnSatz.Kostenstellen5[i].Kostenstelle;
                              KostArr[AnzKs].Anteil:=AnSatz.Kostenstellen5[i].Anteil;
                            end;
                      //if Anzks=0 then Anzks:=1; // Kst=Null übergeben
                    end
                  else
                if AufSatz.PaketFlag=1
                  then
                    begin
                      GetPaket(MerkLaNr,PaketSatz);
                      k:=AnalyseVz.ReadInt(PaketSatz.AnalyseArr15[1].e[1]);
                      LoadAnalyseart(k,AnSatz);
                      //k:=0;
                      j:=StrukturVz.ReadStr(AufSatz.StrukturKey);
                      if j=0
                        then     // hole jetzt über die PI-Nummer die gültige Struktur
                          begin
                            j:=ProbPiVz.ReadStr(Ansistring(LastPiNr));
                            LoadProbe(j,PrSatz);
                            j:=StrukturVz.ReadStr(PrSatz.StrukturKey);
                          end;
                      if (j=0) and (LastArchivMj>0)
                        then     // hole jetzt über die Archiv-PI-Nummer die gültige Struktur
                          begin
                            j:=ArProbPiVz.ReadStr(Ansistring(LastPiNr));
                            LoadArProbe(j,PrSatz);
                            j:=StrukturVz.ReadStr(PrSatz.StrukturKey);
                          end;
                      if j=0 then j:=StrukturVz.ReadStr(AnSatz.StrukturKey[1]);
                      ReadDatensatz(fStruktur,j,Struktur);
                      if AufSatz.MwstKz>0
                        then
                          begin
                            k:=Struktur.KontoInland;
                            if Length(Strip(Data.KuLand))>0
                            then
                            if Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU'
                              then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
                              //then k:=Struktur.KontoEgAusland;  // 19.01.2012 Sonderfälle mit MWSt+ohne UStID
                          end
                        else
                          if Length(Strip(Data.UmstId))>0
                            then k:=Struktur.KontoEgAusland
                            else k:=Struktur.KontoSoAusland;
                      Clear(KostArr,Sizeof(KostArr));
                      Anzks:=0;
                      for i:=1 to 5 do
                        if (PaketSatz.Kostenstellen[i].Kostenstelle>0) and (PaketSatz.Kostenstellen[i].Anteil>0)
                          then
                            begin
                              AnzKs:=AnzKs+1;
                              KostArr[AnzKs].Kostenstelle:=PaketSatz.Kostenstellen[i].Kostenstelle;
                              KostArr[AnzKs].Anteil:=PaketSatz.Kostenstellen[i].Anteil;
                            end;
                      //if Anzks=0 then Anzks:=1; // Kst=Null übergeben
                    end
                  else
                    begin
                      LoadLager(LagerNrVz.ReadInt(MerkLanr),ArSatz);
                      if AufSatz.MwstKz>0
                        then
                          begin
                            k:=ArSatz.KontoInland;
                            if Length(Strip(Data.KuLand))>0
                            then
                            if Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU'
                              then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
                              //then k:=ArSatz.KontoEgAusland;  // 19.01.2012 Sonderfälle mit MWSt+ohne UStID
                          end
                        else
                          if Length(Strip(Data.UmstId))>0
                            then k:=ArSatz.KontoEgAusland
                            else k:=ArSatz.KontoSoAusland;
                      if k=0
                        then k:=1;
                      Clear(KostArr,Sizeof(KostArr));
                      //Anzks:=1;
                      KostArr[1].Kostenstelle:=ArSatz.Kostenstelle;
                    end;

                //k:=1;  // alles an Kostenstellen rauslassen, k ist Konto Konto nicht auf Null setzen!
                Clear(KostArr,Sizeof(KostArr));
                //Anzks:=1;
                if k>0
                 then
                  //if AnzKs=1
                  // then    // wie bisher in einem Durchgang rechnen
                    begin
                      Clear(ar,Sizeof(ar));  // immer nur noch eine Zeile verbuchen, nicht sammeln
                      ks:=KostArr[1].Kostenstelle;
                      {st:=Rights('00000000'+Stri(k),8)+Rights('0000000'+Stri(ks),8)+Stri(AufSatz.Mwstkz);
                      j:=Stl.IndexOf(st);
                      if true // j<0
                        then begin j:=Stl.Count; Stl.Add(st); end; }
                      ar.Konto:=1400;  // z.Zt fest
                      if mLafaktuFixDaten.FixData.FibuArt in [2,3] // Voreinstellung=DATEV gibt Ku-Nr vor
                        then ar.Konto:=Data.KuNummer;
                      ar.GKonto:=k;
                      ar.Kost:=0; //ks;
                      ne:=AufSatz.GesamtNetto;
                      br:=AufSatz.GesamtBrutto;
                      if Data.UsdEurKurs_>0
                        then  // 10.07.2017 USD ausgeben, umrechnung per Umrechnungskurs
                          begin
                            ne:=AufSatz.GesamtUsd;
                            br:=AufSatz.GesamtUsd;
                          end;
                      ar.Netto:=ne;
                      ar.Brutto:=br;
                      ar.Mw:=br-ne;
                      ar.MwKz:=AufSatz.MwstKz;
                      Einsummieren(ne,br);
                      //cbr:=cbr+br;
                      //cne:=cne+ne;
                      BucheCSV(ar.MwKz,ar.Konto,ar.GKonto,ar.Kost,ar.Brutto,ar.Netto,'PI'+LastPinr,LastPbNr,LastPaNr,Stri(MerkLaNr),LastProbBez,PosNr);
                      BereitsGebuchtFlag:=true;  // mind. ein Posten wurde gebucht, damit ist die Rg-Nr bekannt
                    end;

                {if traceflag
                  then trace(Strip(Data.RechnungNummer)+';'+Stri(Data.KuNummer)+';'+
                           Stri(AnzKs)+';'+
                           Stri(KostArr[1].Kostenstelle)+';'+Stri(KostArr[1].Anteil)+';'+
                           Stri(KostArr[2].Kostenstelle)+';'+Stri(KostArr[2].Anteil)+';'+
                           Stri(KostArr[3].Kostenstelle)+';'+Stri(KostArr[3].Anteil)+';'+
                           Stri(KostArr[4].Kostenstelle)+';'+Stri(KostArr[4].Anteil)+';'+
                           Stri(KostArr[5].Kostenstelle)+';'+Stri(KostArr[5].Anteil)+';'+
                           Rdm64(AufSatz.GesamtNetto)+';'+
                           Stri(MerkLaNr)+';'
                            ); {}
                {if (cbr<>AufSatz.GesamtBrutto) or
                   (cne<>AufSatz.GesamtNetto)
                  then trace(Strip(Data.RechnungNummer)+';'+Stri(Data.KuNummer)+';'+    // schlägt bei allen USD-Rechnungen an
                           Stri(AnzKs)+';'+
                           Rdm64(AufSatz.GesamtBrutto)+';'+Rdm64(cbr)+';'+
                           Rdm64(AufSatz.GesamtNetto)+';'+Rdm64(cne)+';');{}
              end;
        end;
      //if Stl.Count=0  // Null-Betrags-Rechnungen auch buchen, um RgNr zu übermitteln, 09.08.2016
      if BereitsGebuchtFlag=false  // Rechnungen ohne Posten auch buchen, um RgNr zu übermitteln
        then
          begin
            Clear(AufSatz,Sizeof(AufSatz));  // mit Leersatz verbuchen
            AufSatz.MwstKz:=Data.MwstKz;
            {j:=1; // welche Struktur verwenden?
                      j:=StrukturVz.ReadStr(AufSatz.StrukturKey); // für eindeutige Zuordnung notwendig
                      if j=0
                        then     // hole jetzt über die PI-Nummer die gültige Struktur
                          begin
                            j:=ProbPiVz.ReadStr(LastPiNr);
                            LoadProbe(j,PrSatz);
                            j:=StrukturVz.ReadStr(PrSatz.StrukturKey);
                          end;
                      if (j=0) and (LastArchivMj>0)
                        then     // hole jetzt über die Archiv-PI-Nummer die gültige Struktur
                          begin
                            j:=ArProbPiVz.ReadStr(LastPiNr);
                            LoadArProbe(j,PrSatz);
                            j:=StrukturVz.ReadStr(PrSatz.StrukturKey);
                          end;
            if j=0 then j:=StrukturVz.ReadStr(AnSatz.StrukturKey[1]); // Zuordnung nach Analysenart nur für (1) möglich
            if j=0 then j:=1; // erste beliebige Struktur verwenden oder Nr nach Absprache
            }
            for j:=1 to fFilesize(fStruktur)-1 do
              begin
                ReadDatenSatz(fStruktur,j,Struktur);
                if (Struktur.KontoInland>0) and (Struktur.KontoEgAusland>0) and (Struktur.KontoSoAusland>0)
                  then break;  // ok, habe Struktur mit Werten gefunden
              end;
            if Data.MwstKz>0
                        then
                          begin
                            k:=Struktur.KontoInland;
                            if Length(Strip(Data.KuLand))>0
                            then
                            if Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU'
                              then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
                              //then k:=Struktur.KontoEgAusland;  // 19.01.2012 Sonderfälle mit MWSt+ohne UStID
                          end
                        else
                          if Length(Strip(Data.UmstId))>0
                            then k:=Struktur.KontoEgAusland
                            else k:=Struktur.KontoSoAusland;
                      //ks:=AnSatz.Kostenstellen[1].Kostenstelle; // hier anteilig einbauen!
                      Clear(KostArr,Sizeof(KostArr));
                      Clear(ar,Sizeof(ar));  // immer nur noch eine Zeile verbuchen, nicht sammeln
                      Anzks:=0;
                      AnzKs:=AnzKs+1;
                      KostArr[AnzKs].Kostenstelle:=50110;
                      KostArr[AnzKs].Anteil:=100;
                      ks:=KostArr[1].Kostenstelle;
                      {st:=Rights('00000000'+Stri(k),8)+Rights('0000000'+Stri(ks),8)+Stri(AufSatz.Mwstkz);
                      j:=Stl.IndexOf(st);
                      if j<0 then begin Stl.Add(st); j:=Stl.IndexOf(st); end; {}
                      ar.Konto:=1400;  // z.Zt fest
                      if mLafaktuFixDaten.FixData.FibuArt in [2,3] // Voreinstellung=DATEV gibt Ku-Nr vor
                        then ar.Konto:=Data.KuNummer;
                      ar.GKonto:=k;
                      ar.Kost:=0; //ks;
                      if Data.UsdEurKurs_>0
                        then  // 10.07.2017 USD ausgeben, umrechnung per Umrechnungskurs
                          begin
                            ar.Netto:=AufSatz.GesamtUsd;
                            ar.Brutto:=AufSatz.GesamtUsd;
                          end
                        else
                          begin
                            ar.Netto:=AufSatz.GesamtNetto;
                            ar.Brutto:=AufSatz.GesamtBrutto;
                            ar.Mw:=AufSatz.GesamtBrutto-AufSatz.GesamtNetto;
                          end;
                      ar.MwKz:=AufSatz.MwstKz;
                      Einsummieren(AufSatz.GesamtNetto,AufSatz.GesamtBrutto);
                      //trace(Strip(Data.RechnungNummer)+';'+Stri(Data.KuNummer)+': Diese Rg ist eine Null-Rechnung.');
                      z:=z+1;
                      if true // (ar[j].Brutto<>0) or (ar[j].Netto<>0)
                       then
                        begin
                          BucheCSV(ar.MwKz,ar.Konto,ar.GKonto,ar.Kost,ar.Brutto,ar.Netto,'PI'+LastPiNr,'PB','PA',Stri(MerkLaNr),LastProbBez,PosNr);
                        end;

          end;
      {NichtNull:=false;
      for j:=0 to Stl.Count-1 do
        begin
          if (ar[j].Brutto<>0) or (ar[j].Netto<>0)  // netto ab 29.05.2013
            then NichtNull:=true;
        end;}
      //if NichtNull=false  // 09.08.2016 auch NullRechnungen übertragen
      //  then trace(Strip(Data.RechnungNummer)+';'+Stri(Data.KuNummer)+': Diese Rg enthält keine eingebuchte Zeile.');

      {ne1:=0; br1:=0;
      if Stl.Count>0
        then
          for j:=0 to Stl.Count-1 do
            begin
              ne1:=ne1+ar[j].Netto;
              br1:=br1+ar[j].Brutto;
            end;
      if (br1<>gbr) or
         (ne1<>gne)
        then trace(Strip(Data.RechnungNummer)+';'+Stri(Data.KuNummer)+';'+
                           'Endsumme;'+
                           Rdm64(br1)+';'+Rdm64(gbr)+';'+
                           Rdm64(ne1)+';'+Rdm64(gne)+';'); {}

      //Stl.Free;
      CloseAuftrag(fa);
      //if LastArchivMj>0     nicht notwendig, wird später irgendwann geschlossen, falls offen
      //  then CloseArchiv;
    end;
    procedure AlleSammelArtikelNachVerbuchen(var fa : TFilestream);
    var k,MerkLaNr,PosNr : integer;
        AufSatz : AuftragPostenType_LaFaktu;
    begin
      //Stl:=TStringlist.Create;
      Clear(ar,Sizeof(ar));
      MerkLaNr:=0;
      //gbr:=0; gne:=0;
      PosNr:=0;
      fa.Position:=0;
      while fa.Position<fa.Size
      do begin
        fa.Read(AufSatz,Sizeof(AufSatz));

        if (AufSatz.LaNummer > 0)
        then begin
          MerkLaNr:=AufSatz.LaNummer;
          PosNr := PosNr+1;
          //mParameterListe.Clear;
        end;//if

        if AufSatz.GesamtNetto<>0
        then begin
          k:=ProformaVz.ReadInt(MerkLanr);
          if k>0
          then k:=0
          else k:=LagerNrVz.ReadInt(MerkLanr);

          if k>0
          then begin
            // hier handelt es sich um einen gefundenen Artikel, keine Sammelrechnung
            LoadLager(k,ArSatz);
            if AufSatz.MwstKz>0
            then begin
              k:=ArSatz.KontoInland;
              if (Length(Strip(Data.KuLand))>0)
              and (Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU')
              then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
            end
            else if Length(Strip(Data.UmstId))>0
            then k:=ArSatz.KontoEgAusland
            else k:=ArSatz.KontoSoAusland;

            if k=0
            then k:=1;  // Notfall: Kontonummer fehlt

            Clear(KostArr,Sizeof(KostArr));
            KostArr[1].Kostenstelle:=ArSatz.Kostenstelle;
            Clear(ar,Sizeof(ar)); // hier wird nur noch [1] verwendet

            ks:=KostArr[1].Kostenstelle;
            //st:=Rights('00000000'+Stri(k),8)+Rights('0000000'+Stri(ks),8)+Stri(AufSatz.Mwstkz);
            //j:=Stl.IndexOf(st);
            //if j<0 then begin Stl.Add(st); j:=Stl.IndexOf(st); end;
            ar.Konto:=1400;  // z.Zt fest
            if mLafaktuFixDaten.FixData.FibuArt in [2,3] // Voreinstellung=DATEV gibt Ku-Nr vor
            then ar.Konto:=Data.KuNummer;

            ar.GKonto:=k;
            ar.Kost:=ks;
            ar.Netto:=AufSatz.GesamtNetto;
            ar.Brutto:=AufSatz.GesamtBrutto;
            ar.Mw:=AufSatz.GesamtBrutto-AufSatz.GesamtNetto;
            ar.MwKz:=AufSatz.MwstKz;
            Einsummieren(AufSatz.GesamtNetto,AufSatz.GesamtBrutto);
            z:=z+1;
            if (ar.Brutto<>0) or (ar.Netto<>0)
            then BucheCSV(ar.MwKz,ar.Konto,ar.GKonto,ar.Kost,ar.Brutto,ar.Netto,'PI','PB','PA',Stri(MerkLaNr),'',PosNr);
          end;//if
        end;//if
      end;//while
    end;

    procedure EineSammelrechnungVerbuchen(nr:integer);  // mit SR-kennzeichen=1 enthält statt LaNr die Proforma-RgNr
    var k,MerkLanr : integer;
        ra : real;
        EinzelartikelFlag : boolean;
        fa : TFilestream;
        AufSatz : AuftragPostenType_LaFaktu;
    begin
      EinzelartikelFlag:=false;
      MerkLaNr:=0;
      OpenAuftrag(1,Jahr,nr,fa);
      fa.Position:=0;
      while fa.Position<fa.Size do
        begin
          fa.Read(AufSatz,Sizeof(AufSatz));
          if AufSatz.LaNummer>0
          then MerkLaNr:=AufSatz.LaNummer;

          if (MerkLaNr>0) and (AufSatz.GesamtNetto<>0)
            then
              begin
                k:=ProformaVz.ReadInt(MerkLaNr);
                if k>0
                  then
                    begin
                      //ReadDatenSatz(fProforma,k,Data);  nicht neu laden, sonst ist die RgNr falsch
                      ra:=AufSatz.RabattProzentNeu;
                      if ra=0 then ra:=AufSatz.RabattProzentAlt;
                      EinenAuftragVerbuchen(2,MerkLaNr,ra);
                    end
                  else
                    EinzelartikelFlag:=true; // hier sind noch Lagernummern vorhanden
              end;
        end;

      if EinzelartikelFlag
      then AlleSammelArtikelNachVerbuchen(fa);
      CloseAuftrag(fa);
    end;
begin
  mLafaktuFixDaten:= TLafaktuFixDaten.Create;
  try
    mLafaktuFixDaten.LoadFixDaten;
    if vz=''
      then vz:=Strip(mLafaktuFixDaten.FixData.FibuDatei);
    if Rights(vz,1)<>'\' then vz:=vz+'\';
    //Kopfms:=nil;
    //ms:=nil;
    //mxKto:=0;
    KostenStl:=TStringlist.Create;
    KontenStl:=TStringlist.Create;
    KontoStkzStl:=TStringlist.Create;
    IntercompanyStl:=TStringlist.Create;

    st:=Strip(InputBox('Buchungen als CSV-Datei','Buchungen speichern in CSV-Datei:',
                       'C:\WiPr_'+Copy(Datum,9,2)+Copy(Datum,4,2)+Copy(Datum,1,2)+'.CSV'));
    CsvFs:=TFileStream.Create(st,fmCreate or fmShareExclusive);
    CsvFs.Size:=0;
    st:='Rechnungnr;PosNr;Kundennr;Konto;StKz;Nettobetrag;Bruttobetrag;Text;Rechnungdatum;Währung;PI-Nr;PB-Nr;PA-Nr;LabCode/Paket/ArtNr;Probenbezeichnung;';
    st:=st+#$0d#$0a;
    sa:=AnsiString(st);
    CsvFs.Write(sa[1],Length(sa));
    fn:=NormDirVz+'LAFAKTU\KONTSTKZ.TXT';
    if FileExists(fn)
      then KontoStkzStl.LoadFromFile(fn);
    fn:=NormDirVz+'LAFAKTU\KONTENIC.TXT';
    if FileExists(fn)
      then IntercompanyStl.LoadFromFile(fn);

    VonDat:=0; BisDat:=0;

           //ErrorCode:=0;
           BuchMJ:=GetMJ(Vali(Copy(Datum,4,2)),Vali(Copy(Datum,7,4)));
           VonDat:=DatumGeti(1,GetMonat(BuchMJ),GetJahr(BuchMJ));
           BisDat:=DatumGeti(GetMaxTag(BuchMJ),GetMonat(BuchMJ),GetJahr(BuchMJ));
           st:=Strip(InputBox('Buchungs-Zeitraum','Nur Rechnungen im Zeitraum',DatumStri(VonDat)+'-'+DatumStri(BisDat)));
           k:=Pos('-',st);
           if k=0 then exit;
           VonDat:=DatumVali(FormDatum(Copy(st,1,k-1)));
           BisDat:=DatumVali(FormDatum(Copy(st,k+1,10)));
           if BisDat<VonDat then exit;

    z:=0;
    GutAnz:=0; RgAnz:=0;
    //GutSumD:=0; RgSumD_:=0; GutSumE:=0; RgSumE:=0;
    //BiodataRgNetto:=0; BiodataRgBrutto:=0; BiodataGutNetto:=0; BiodataGutBrutto:=0;
    ApplicaRgNettoE:=0; ApplicaRgBruttoE:=0; ApplicaGutNettoE:=0; ApplicaGutBruttoE:=0;
    Clear(ApplicaRgNettoD,Sizeof(ApplicaRgNettoD));
    ApplicaRgBruttoD:=ApplicaRgNettoD;
    ApplicaGutNettoD:=ApplicaRgNettoD;
    ApplicaGutBruttoD:=ApplicaRgNettoD;

    Drucker:=TDru.Create();
    Drucker.Reset(1);
    Drucker.Titel:='Fibu-Übergabe';
    Application.CreateForm(TInfoTextanzeige,Info);
    Info.ObenText.Caption:='Die Buchungsliste wird erstellt.';

    for Jahr:=GetJahr(GetMjausDat(VonDat)) to GetJahr(GetMjausDat(BisDat)) do
     begin
      OpenJahr(1,Jahr,fAuftrag,AuftragNrVz);
      OpenJahr(2,Jahr,fProforma,ProformaVz);
      Info.SetMax(AuftragNrVz.Anzahl,'Die Rechnungen werden durchsucht...');

      AuftragNrVz.FirstInt(nr,sn,found);
      while found do
       begin
        fSeek(fAuftrag,sn);
        fRead(fAuftrag,Data);
        Info.Up;
        {if ((Data.FibuFertig=1) and (Data.Erledigt=3))
           or
           ((Data.FibuFertig in [1,2]) and (FibuAnschluss=4))
         then raus 25.01.2011 Antje}    // fertig gedruckt=3, Kreuz für Fibu=1
         b:=false;
         if (Data.RechGut='R') and (Vali(LizPrgNummer)=9999)
           then b:=true;

         //if (Data.RechGut='R') and (Valr(Data.RechnungNummer)>=50000) // 26.05.11 nur Ausgabe der neuen Rechnungen, keine übernommene
         if (Data.RechGut='R') and (Valr(Data.RechnungNummer)>=1) // 05.04.2018 alle Nummern
           then b:=true;
         //if (Data.RechGut='G') and (Valr(Data.RechnungNummer)>=800) // 26.05.11 nur Ausgabe der neuen Rechnungen, keine übernommene
         if (Data.RechGut='G') and (Valr(Data.RechnungNummer)>=1) // 05.04.2018 alle Nummern
           then b:=true;
         if (Data.RechGut='P') and (Valr(Data.RechnungNummer)>=1) // 13.10.11 nur Ausgabe der Proforma-Rechnungen, keine übernommene
           then b:=true;
         if (Data.RechGut='H') and (Valr(Data.RechnungNummer)>=1) // 13.10.11 nur Ausgabe der Proforma-Rechnungen, keine übernommene
           then b:=true;
         //if (FibuAnschluss=4) and ((Data.RechGut='R') or (Data.RechGut='G'))
         //  then b:=true;
         if b  // 26.05.11 nur Ausgabe der neuen Rechnungen und Gutschriften, keine übernommene aus dem alten Ladis
         then
         if (BisDat=0) or ((Data.RechDat>=VonDat) and (Data.RechDat<=BisDat))
          then
           begin
              // diesen Auftrag verbuchen
              if Data.SammelKz=1
                then EineSammelrechnungVerbuchen(nr) // ab 14.10.11 statt dieser Rg die enthaltenen Rgs buchen
                else EinenAuftragVerbuchen(1,nr,0);    // normaler Weg, einfach diese Rg verbuchen
            end;
        AuftragNrVz.NextInt(nr,sn,found);
       end;
      Info.Up;
      CloseJahr(Jahr,fAuftrag,AuftragNrVz);
      CloseJahr(Jahr,fProforma,ProformaVz);
     end;
    Info.Free;
    KostenStl.Free;
    KontenStl.Free;

    if (GutAnz>0) or (RgAnz>0) or (Drucker.PrintNr>0)
      then
           with Drucker do
             begin
               if PrintNr>58
                then
                begin
                  if PrintNr>0 then PrintNewpage;
                  StartPage(2,Sonstig.WFix.DruckerOffset[PrintNr].x,Sonstig.WFix.DruckerOffset[PrintNr].y);
                  PrintStand('Wirtschaftsprüfer-CSV-Liste');
                  PrintNr:=5;
                  SetSchrift(36,0,0,'');
                end;
               PrintNewline;
               PrintXY(1,-1,'Summen');
               PrintXYR(45,-1,'Bruttobetrag');
               PrintXYR(65,-1,'Nettobetrag');
               RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
               PrintNewline;
               PrintXY(1,-1,'Gutschriftsbetrag in EUR: ');
               PrintXYR(65,-1,Rdm64(ApplicaGutNettoE));
               PrintXYR(45,-1,Rdm64(ApplicaGutBruttoE));
               PrintNewline;
               PrintXY(1,-1,'Rechnungsbetrag   in EUR: ');
               PrintXYR(65,-1,Rdm64(ApplicaRgNettoE));
               PrintXYR(45,-1,Rdm64(ApplicaRgBruttoE));
               PrintNewline;
               PrintXY(1,-1,'Gesamtbetrag      in EUR: ');
               PrintXYR(65,-1,Rdm64(ApplicaRgNettoE+ApplicaGutNettoE));
               PrintXYR(45,-1,Rdm64(ApplicaRgBruttoE+ApplicaGutBruttoE));
               PrintNewline;
               PrintXY(1,-1,'Gutschriftsbetrag in USD: ');
               PrintXYR(65,-1,Rdm64(ApplicaGutNettoD[0]));
               PrintXYR(45,-1,Rdm64(ApplicaGutBruttoD[0]));
               PrintNewline;
               PrintXY(1,-1,'Rechnungsbetrag   in USD: ');
               PrintXYR(65,-1,Rdm64(ApplicaRgNettoD[0]));
               PrintXYR(45,-1,Rdm64(ApplicaRgBruttoD[0]));
               PrintNewline;
               PrintXY(1,-1,'Gesamtbetrag      in USD: ');
               PrintXYR(65,-1,Rdm64(ApplicaRgNettoD[0]+ApplicaGutNettoD[0]));
               PrintXYR(45,-1,Rdm64(ApplicaRgBruttoD[0]+ApplicaGutBruttoD[0]));

               if (ApplicaGutNettoD[1]<>0) or (ApplicaGutBruttoD[1]<>0) or (ApplicaRgNettoD[1]<>0) or (ApplicaRgBruttoD[1]<>0)
               then
               begin
               PrintNewline;
               PrintXY(1,-1,'Gutschriftsbetrag in CAD: ');
               PrintXYR(65,-1,Rdm64(ApplicaGutNettoD[1]));
               PrintXYR(45,-1,Rdm64(ApplicaGutBruttoD[1]));
               PrintNewline;
               PrintXY(1,-1,'Rechnungsbetrag   in CAD: ');
               PrintXYR(65,-1,Rdm64(ApplicaRgNettoD[1]));
               PrintXYR(45,-1,Rdm64(ApplicaRgBruttoD[1]));
               PrintNewline;
               PrintXY(1,-1,'Gesamtbetrag      in CAD: ');
               PrintXYR(65,-1,Rdm64(ApplicaRgNettoD[1]+ApplicaGutNettoD[1]));
               PrintXYR(45,-1,Rdm64(ApplicaRgBruttoD[1]+ApplicaGutBruttoD[1]));
               end;
               RahmenXY(1,PrintNr-5,80,PrintNr,1,0,0);
               RahmenXY(1,PrintNr-2,80,PrintNr,1,0,0);
               PrintNewline;
             end;
    if Drucker.PrintNr>0
      then Drucker.PrintNewPage;
    { jetzt als stringstream oben anfangen
    st:=Strip(InputBox('Buchungen als CSV-Datei','Buchungen speichern in CSV-Datei:',
                       'C:\WiPr_'+Copy(Datum,9,2)+Copy(Datum,4,2)+Copy(Datum,1,2)+'.CSV'));
    if Length(st)>0
      then
        try
          CsvStl.SaveToFile(st,TEncoding.ANSI);
        except
          ZurInfo('Die Datei '+st+' kann nicht beschrieben werden.');
        end;
    }
    KontoStkzStl.Free;
    IntercompanyStl.Free;
    CsvFs.Free;

    Drucker.Preview;
    Drucker.Free;
  finally
    mLafaktuFixDaten.Free;
  end;
end;

procedure TLafaktuManager.AuswertWirtschaftsprueferDB(aAutoRun: Boolean; vz: string = '');
const
  cSleepMSec = 50;
  cSleepMaxLoops = 20;

var z,k,ks,nr,sn,MerkLaNr : integer;
    st,fn : string;
    sa : astring;
    ne,br : int64;
    //GutSumE,RgSumE,GutSumD,RgSumD_ : int64;
    GutAnz,RgAnz : integer;
    //BiodataRgNetto,BiodataRgBrutto,BiodataGutNetto,BiodataGutBrutto : int64;
    ApplicaRgNettoE,ApplicaRgBruttoE,ApplicaGutNettoE,ApplicaGutBruttoE : int64;
    ApplicaRgNettoD,ApplicaRgBruttoD,ApplicaGutNettoD,ApplicaGutBruttoD : array [0..3] of int64;
    b,found : boolean;
    //Errorcode : integer;
    BuchMJ : TMonatJahr;
    mKostenStl : TStringlist;
    mKontenStl : TStringlist;
    mKontoStkzStl : TStringlist;
    mIntercompanyStl : TStringlist;
    KuSatz : KundenType;
    Jahr : integer;
    Struktur : StrukturType;
    fAuftrag : integer;
    AuftragNrVz : TMVerz;
    fProforma : integer;
    ProformaVz : TMVerz;
    AnSatz : AnalyseType;
    ArSatz : ArtikelType;
    PaketSatz : PaketType;
    VonDat,BisDat : TTag;
    CsvFs : TFileStream;
    mLafaktuFixDaten: TLafaktuFixDaten;
    mBuchListe: TBuchListe;
    KostArr : array [1..5] of record Kostenstelle,Anteil : integer; end;
    ar : record
                               Konto,GKonto : integer;
                               Netto,Mw,Brutto : int64;
                               Mwkz : byte;
                               Kost : integer;
                           end;
    Data : AuftragType_LaFaktu;

//    const
//      cKeyWords : array[0..10] of string = ('Intertek-Auftrag-Nr. ',
//                                            'Intertek-Order-No. ',
//                                            'Prüfbericht-Nr. PB',
//                                            'Analytical Report No.' ,
//                                            'Unsere Nr: PI',
//                                            'Our Reference: PI',
//                                            'Ihre Probe: ',
//                                            'Your Reference: ',
//                                            'with following parameter(s)',
//                                            'mit folgenden Parameter(n)',
//                                            '<L>'
//                                            );


    function CheckKeyword(const aText: string):TLafaktuDB.TKeywordAttr;
    var
      s: string;
    begin
      result := TLafaktuDB.TKeywordAttr.IsNoKeyword;
      if fQR_Keyword.Locate('KeyWord',Trim(aText),[loCaseInsensitive,loPartialKey])
      then result := TLafaktuDB.TKeywordAttr(fQR_Keyword.FieldByName('Attribute').AsInteger)
      else begin
        fQR_Keyword.First;
        while not fQR_Keyword.Eof
        do begin
          s := Trim(fQR_Keyword.FieldByName('KeyWord').AsString);
          if(StrFind(Trim(fQR_Keyword.FieldByName('KeyWord').AsString),aText) > 0)
          then begin
            result := TLafaktuDB.TKeywordAttr(fQR_Keyword.FieldByName('Attribute').AsInteger);
            exit;
          end;//if
          fQR_Keyword.Next;
        end;//while
      end;
//      result := fQR_Keyword.Locate('KeyWord;Attribute',
//                                   VarArrayOf([Trim(aText),Integer(TLafaktuDB.TKeywordAttr.ParameterStart)]),
//                                   [loCaseInsensitive]);
    end;

    function CheckBuchung(aAufSatz : AuftragPostenType_LaFaktu):Boolean;
    begin
      result := (aAufSatz.GesamtNetto <> 0);
    end;

    function SaveBuchung(aID: Integer; aRechnungNr: int64; aPosNr, aKto, aGKto: integer; aStKz: Byte; aNetto, aBetrag: Extended; aTxt: string; aBelegDatum: TDateTime; const aWaehrung: string; aPI: Int64; const aPB: string; aPA: Int64; aAnalyseNr, aPaketNr: integer;
                         const aProbenbezeichnung: string; aLaNr: Integer; aAenderungAmUnix: int64; const aParameters : string; aExpress: Integer;
                         const aProbenBezDetails: string): Integer;
    var
      mSaveCount: integer;
    begin
      mSaveCount := 0;
      repeat
        try
          fLafaktuDB.SaveBuchung( aID,
                                  aRechnungNr,
                                  aPosNr,
                                  aKto,
                                  aGKto,
                                  aStkz,
                                  aNetto,
                                  aBetrag,
                                  aTxt, // aBuchText
                                  aBelegDatum, // TConvertDatum.StaticIntDateToDateTime(Data.RechDat), //aRechnungdatum
                                  aWaehrung,
                                  aPI,
                                  aPb,
                                  aPA,
                                  aAnalyseNr,
                                  aPaketNr,
                                  aProbenbezeichnung, //Strip(ProbenBez),
                                  aLaNr,
                                  aAenderungAmUnix,
                                  aParameters,
                                  aExpress,
                                  aProbenBezDetails
                                  );
          break;
        except
          on E: Exception
          do begin
           if(mSaveCount > cSleepMaxLoops)
           then break;

           Inc(mSaveCount);
           sleep(cSleepMSec);
          end;
        end;
      until (false);
    end;

    procedure SaveBuchungen(aBuchListe: TBuchListe);
    var
      i: Integer;
      mRecID: integer;
      mPtrBuchung: TBuchung;
    begin
      for I := 0 to aBuchListe.Count - 1
      do begin
        mPtrBuchung := aBuchListe[i] as TBuchung;

        fLafaktuDB.FindBuchung(mPtrBuchung.BelegNr,
                               mPtrBuchung.PosNr,
                               fQR_Buchung);

        if not((fQR_Buchung.Locate('PosNr;KundenNr;Konto;StKz',
                                         VarArrayOf([mPtrBuchung.PosNr,
                                                     mPtrBuchung.Konto,
                                                     mPtrBuchung.GegenKonto,
                                                     mPtrBuchung.SteuerKz]),
                                                     [] // TLocateOptions
                                                   )))
        then mRecID := 0
        else mRecID := fQR_Buchung.FieldByName('ID').AsInteger;

        SaveBuchung(mRecID,
                    mPtrBuchung.BelegNr,
                    mPtrBuchung.PosNr,
                    mPtrBuchung.Konto,
                    mPtrBuchung.GegenKonto,
                    mPtrBuchung.SteuerKz,
                    mPtrBuchung.Nettobetrag,
                    mPtrBuchung.Bruttobetrag,
                    mPtrBuchung.BuchText,
                    mPtrBuchung.Belegdatum,
                    mPtrBuchung.Waehrung,
                    mPtrBuchung.PI,
                    mPtrBuchung.PbMitVersion,
                    mPtrBuchung.PA,
                    mPtrBuchung.AnalyseAsInt,
                    mPtrBuchung.Paket,
                    mPtrBuchung.Probenbezeichnung,
                    mPtrBuchung.LaNummer,
                    mPtrBuchung.AenderungsdatUnix,
                    mPtrBuchung.ParameterList.Text,
                    mPtrBuchung.Express,
                    mPtrBuchung.ProbenBezDetails
                    );
      end;//for
    end;

    function BucheDB(StKz1:byte;
                     Kto1,
                     GKto1,
                     Kost1:integer;
                     Betrag1,
                     Netto1:int64;
                     PiNr,
                     PbNr,
                     PaNr,
                     ArtNr,
                     Probenbez:string;
                     PosNr:integer;
                     aLaNr,
                     aPaketNr: Integer;
                     aBuchListe: TBuchListe;
                     aParameterListe: TStringlist;
                     aAenderungDatumUnix: int64;
                     aKompletteProbenbez:string;
                     aExpress: Integer;
                     aManuellerArtikel: Boolean):Boolean;
    var i,j : integer;
        In16 : boolean;
        txt,st,ps, mWaehrung : string;
        sa : astring;
        sh : char;
        mBuchung: TBuchung;
        mFindListe: TBuchListe;
        mRechnungNr: Int64;
        mPI64: Int64;
        mPB64: Int64;
        mPA: integer;
    begin
      result := false;

      if Gkto1=0
      then exit;

     //Rechnung-Nr
     TryStrToInt64(Strip(Data.RechnungNummer),mRechnungNr);

      GetKunde(Data.KuNummer,KuSatz);
      In16:=false;
      if StKz1=3 then In16:=true;  // 07.07.2020 es muss der zweite Eintrag hinter dem Konto genommen werden
      StKz1:=0; // jetzt automatisch selbst belegen
      for i:=0 to mKontoStkzStl.Count-1 do
        begin
          st:=mKontoStkzStl[i];
          j:=Pos(';',st);
          if j>0
            then
              begin
                if ValNr(Copy(st,1,j-1))=GKto1
                  then
                    begin
                      StKz1:=ValNr(Copy(st,j+1,5));  // wird hiermit neu belegt
                      if In16
                        then
                          begin
                            Delete(st,1,j);
                            j:=Pos(';',st);
                            if j>0
                              then StKz1:=ValNr(Copy(st,j+1,5));  // den zweiten Eintrag nehmen
                          end;
                      break;                         // nicht mehr weitersuchen, 1.Fundstelle nehmen
                    end;
              end;
        end;
      if KuSatz.InterCompanyKz=1   // 1=Intercompany-Kennzeichen, Konto übersetzen
        then
          begin
            for i:=0 to mIntercompanyStl.Count-1 do
              begin
                st:=mIntercompanyStl[i];
                j:=Pos(';',st);
                if j>0
                  then
                    begin
                      if ValNr(Copy(st,1,j-1))=GKto1
                        then
                          begin
                            GKto1:=ValNr(Copy(st,j+1,8));  // wird hiermit neu belegt
                            break;                         // nicht nochmal weitersuchen!
                          end;
                    end;
              end;
          end;
      sh:='S';
      Txt:='K:'+Strip(Data.KuName1);
      if (Data.RechGut='G') or (Data.RechGut='H')
        then
          begin
            Betrag1:=-Betrag1;                   // nicht umdrehen
            Netto1:=-Netto1;
            ar.Netto:=-ar.Netto;   // hinzugefügt 18.05.2009 fraglich 30.10.2017
            ar.Mw:=-ar.Mw;
            ar.Brutto:=-ar.Brutto;
            Txt:='G:'+Strip(Data.KuName1);
          end;
      if Data.KuNummer>0
        then
          begin
            if (KuSatz.FibuKuNr<>KuSatz.Nummer) and (KuSatz.FibuKuNr>0)
              then
                begin
                  Txt:=Txt+' '+Stri(KuSatz.Nummer); // 09.08.2016 Fr.Gamradt
                  Kto1:=KuSatz.FibuKuNr; // 29.08.2016 nachgebessert, nicht den übergeordneten Datensatz ändern!!! Folgezeile sonst falsch
                  if (Kto1<10000) or (Kto1>29999)
                    then Kto1:=0; // Fehler vermeiden/produzieren
                end;
          end;
      if ar.Mwkz=1
        then                // mw neu errechnen wg. Verprobung, P.Schneider(Desk) 07.06.2010
          begin
            ar.Mw:=Val64(Rdm(ar.Netto*19/10000));  // 19%
            ar.Brutto:=ar.Netto+ar.Mw;
            Betrag1:=ar.Brutto;
            Netto1:=ar.Netto;
          end;
      if ar.Mwkz=3
        then                // mw neu errechnen 07.07.2020 mit 16%
          begin
            ar.Mw:=Val64(Rdm(ar.Netto*16/10000));  // 16%
            ar.Brutto:=ar.Netto+ar.Mw;
            Betrag1:=ar.Brutto;
            Netto1:=ar.Netto;
          end;


     if Data.UsdEurKurs_> 0
     then begin
       case Data.UsdArt of
         0 : mWaehrung := 'USD';
         1 : mWaehrung := 'CAD';
         2 : mWaehrung := '---';
       end
     end else mWaehrung := 'EUR';

     mFindListe:= TBuchListe.Create;
     try
       // Gibt es schon eine Buchung mit den Suchparametern in der Liste?
       if aBuchListe.FindBeleg(mRechnungNr,
                               PosNr,
                               Kto1,
                               GKto1,
                               StKz1,
                               mFindListe)
        then begin
         // Es gibt schon eine Buchung mit den Suchparametern in der Liste.
          mBuchung := mFindListe[0] as TBuchung;
          mBuchung.Nettobetrag := mBuchung.Nettobetrag + Netto1 / 100;
          mBuchung.Bruttobetrag := mBuchung.Bruttobetrag + Betrag1 / 100;
        end else
        begin
          // Es noch keine Buchung mit den Suchparametern in der Liste.
          mBuchung := TBuchung.Create;
          mBuchung.BelegNr := mRechnungNr;
          mBuchung.PosNr := PosNr;
          mBuchung.Nettobetrag := Netto1;
          mBuchung.Bruttobetrag := Betrag1;
          mBuchung.LaNummer := aLaNr;
          // PiNr
          if(not aManuellerArtikel)
          then begin
            st := StrKeepChars(PiNr, Typen.cZiffern);
            TryStrToInt64(st,mPI64);
            mBuchung.PI := mPI64;
          end
          else mBuchung.PI := 0;
          //Analyse
          mBuchung.Analyse := ArtNr;
          // PB
          if(not aManuellerArtikel)
          then begin
            st := StringReplace(PbNr,'PB','',[]);
            TryStrToInt64(st,mPB64);
            mBuchung.PB := mPB64;
          end
          else mBuchung.PB := 0;
          //PaNr
          if(not aManuellerArtikel)
          then begin
            st := StrKeepChars(PaNr, Typen.cZiffern);
            TryStrToInt(st,mPA);
            mBuchung.PA := mPA;
          end
          else mBuchung.PA := 0;
          //Konto
          mBuchung.Konto := Kto1;
          //Gegenkonto
          mBuchung.GegenKonto := GKto1;
          //Stkz
          mBuchung.SteuerKz := StKz1;
          //Netto
          mBuchung.Nettobetrag := Netto1 / 100;
          //Brutto
          mBuchung.Bruttobetrag := Betrag1 / 100;
          //Buchtext
          mBuchung.BuchText := Txt;
          //Belegdatum
          mBuchung.Belegdatum := TConvertDatum.StaticIntDateToDateTime(Data.RechDat);
          //Währung
          mBuchung.Waehrung := mWaehrung;
          //Analyse-Nr
          mBuchung.Analyse := Trim(ArtNr);
          //Paket-Nr
          mBuchung.Paket := aPaketNr;
          //AenderungsdatUnix
          mBuchung.AenderungsdatUnix := aAenderungDatumUnix;
          //Express
          mBuchung.Express := aExpress;
         //Probenbezeichnung
          mBuchung.Probenbezeichnung := Probenbez;

          aBuchListe.add(mBuchung);
        end;//if

       //ProbenbezDetail
        mBuchung.ProbenBezDetails := aKompletteProbenbez;
        //Parameter
        mBuchung.ParameterList.Assign(aParameterListe);
      finally
        mFindListe.Free;
      end;

      result := true;
    end;

    procedure Einsummieren(Netto,Brutto:int64);
    begin
                            if (Data.RechGut='G') or (Data.RechGut='H')
                              then
                                begin
                                  if Data.UsdEurKurs_>0
                                    then
                                      begin
                                        ApplicaGutNettoD[Data.UsdArt]:=ApplicaGutNettoD[Data.UsdArt]-Netto;
                                        ApplicaGutBruttoD[Data.UsdArt]:=ApplicaGutBruttoD[Data.UsdArt]-Brutto;
                                      end
                                    else
                                      begin
                                        ApplicaGutNettoE:=ApplicaGutNettoE-Netto;
                                        ApplicaGutBruttoE:=ApplicaGutBruttoE-Brutto;
                                      end;
                                end
                              else
                                begin
                                  if Data.UsdEurKurs_>0
                                    then
                                      begin
                                        ApplicaRgNettoD[Data.UsdArt]:=ApplicaRgNettoD[Data.UsdArt]+Netto;
                                        ApplicaRgBruttoD[Data.UsdArt]:=ApplicaRgBruttoD[Data.UsdArt]+Brutto;
                                      end
                                    else
                                      begin
                                        ApplicaRgNettoE:=ApplicaRgNettoE+Netto;
                                        ApplicaRgBruttoE:=ApplicaRgBruttoE+Brutto;
                                      end;
                                end;
    end;

    procedure EinenAuftragVerbuchen(RgArt,nr:integer; PRabatt:real; aRechnungNr: Int64; aBuchListe: TBuchListe);
    var
      i,j,k,AnzKs,MwKz,PosNr, mSubPosNr : integer;
      r,MwSatz : real;
      mj,LastArchivMJ : TMonatJahr;
      BereitsGebuchtFlag : boolean;
      st : string;
      LastPiNr,LastPbNr,LastPaNr,mLastProbBez: string;
      fa : TFilestream;
      PrSatz : ProbenType;
      mAufSatz : AuftragPostenType_LaFaktu;
      mPaketNr: Integer;
      mParameterModus: Boolean;
      mAktuelleBuchung: TBuchung;
      mPaNr: Integer;
      mPB: int64;
      mPI: int64;
      s: string;
      mParameterListe: TStringList;
      mKompletteProbenBezListe: TStringList;
      mLastFileModified: Int64;
      mExpress: Integer;
      mManuellerArtikel: Boolean;
    begin
      mExpress := 0;
      mPaketNr := 0;
      Clear(ar,Sizeof(ar));
      MerkLaNr:=0;
      LastPiNr:='';
      LastArchivMj:=0;
      LastPbNr:='';
      LastPaNr:='';
      mLastProbBez:='';
      mAktuelleBuchung := nil;
      mParameterListe:= TStringList.Create;
      mKompletteProbenBezListe:= TStringList.Create;
      OpenAuftrag(RgArt,Jahr,nr,fa);
      try
        // Wenn es ein Problem beim Öffnen gab, ist fa = nil.
        // Das ist zum Beispiel der Fall, wenn der Datensatz gesperrt ist. (Lock)
        if (fa = nil)
        then exit;

        mLastFileModified := TConvertDatum.StaticGetFileLastModifiedUnix(fa.FileName);
        if not Weitermachen(mLastFileModified,aRechnungNr)
        then exit;

        fa.Position:=0;
        PosNr:=0;
        mSubPosNr := 0;
        BereitsGebuchtFlag:=false;
        mParameterModus := false;

        aBuchListe.Clear;
        while fa.Position<fa.Size
        do begin
          if fAbbruch
          then exit;

          fa.Read(mAufSatz,Sizeof(mAufSatz));
          mManuellerArtikel:= false;

          if (mAufSatz.LaNummer>0)
          then begin
            MerkLaNr:=mAufSatz.LaNummer;
            PosNr:=PosNr+1;
            mParameterListe.Clear;
            mKompletteProbenBezListe.Clear;
            mExpress := 0;
          end;//if

          if mParameterModus
          then begin
            if (CheckKeyword(Trim(Strip(mAufSatz.Bezeichnung))) = TLafaktuDB.TKeywordAttr.Ohne)
            then mParameterModus := false
            else mParameterListe.Add(Trim(Strip(mAufSatz.Bezeichnung)));
          end;//if

          if (CheckKeyword(Trim(Strip(mAufSatz.Bezeichnung))) = TLafaktuDB.TKeywordAttr.Express)
          then begin
            s := StrKeepChars(Strip(mAufSatz.Bezeichnung),cZiffern);
            TryStrToInt(s,mExpress);
          end;//if

          st:=Strip(mAufSatz.Bezeichnung);
          if (Pos('Intertek-Auftrag-Nr. ',st)=1) or        // nach PA-Nr suchen, ist so fest verankert
             (Pos('Intertek-Order-No. ',st)=1)
          then begin
            i:=Pos(' ',st); if i>0 then Delete(st,1,i);
            st:=Strip(st);
            LastPaNr:=Copy(st,1,8);  // PA-Nr extrahiert
          end;

          st:=Strip(mAufSatz.Bezeichnung);
          if (Pos('Prüfbericht-Nr. PB',st)=1)          // nach PB-Nr suchen, mit festen Texten
          then begin
            i:=Pos('PB',st); if i>0 then Delete(st,1,i+1);
            i:=Pos('vom',st); if i>0 then Delete(st,i,255);
            st:=Strip(st);
            LastPbNr:='PB'+Copy(st,1,14);  // PB-Nr extrahiert
          end;

          st:=Strip(mAufSatz.Bezeichnung);
          if (Pos('Analytical Report No.',st)=1)
          then begin
            i:=Pos('No.',st); if i>0 then Delete(st,1,i+2);
            i:=Pos('dated',st); if i>0 then Delete(st,i,255);
            st:=Strip(st);
            LastPbNr:='PB'+Copy(st,1,14);  // PB-Nr extrahiert
          end;

          st:=Strip(mAufSatz.Bezeichnung);
          if (Pos('Unsere Nr: PI',st)=1) or        // 17.02.2012 zusätzliche Suche über PI eingebaut
             (Pos('Our Reference: PI',st)=1)
          then begin
            i:=Pos(':',st); if i>0 then Delete(st,1,i);
            st:=Strip(st);
            if Copy(st,1,2)='PI' then Delete(st,1,2) else st:='';
            LastPiNr:=Copy(st,1,10);  // PI-Nr extrahiert
            mj:=GetMJ(Vali(Copy(LastPiNr,3,2)),Vali(Copy(LastPiNr,1,2))+2000);

            if mj<>LastArchivMj
            then OpenArchiv(mj);

            LastArchivMj:=mj;
          end;

          st:=Strip(mAufSatz.Bezeichnung);
          if (Pos('Ihre Probe: ',st)=1) or        // 19.02.2019 zusätzliche Angabe für Excelliste
             (Pos('Your Reference: ',st)=1)
          then begin
            i:=Pos(':',st);

            if i>0
            then Delete(st,1,i);

            st:=Strip(st);
            mLastProbBez:=st;  // Probenbezeichnung extrahiert
          end;

          mKompletteProbenBezListe.Add(Strip(mAufSatz.Bezeichnung));

          if RgArt=2
          // eine Proforma-Rg verbuchen, Rabatt berücksichtigen
          then begin
            mAufSatz.RabattProzentNeu:=mAufSatz.RabattProzentNeu+PRabatt;
            r:=Round(mAufSatz.Menge*mAufSatz.Einzelpreis);
            r:=Round(r-r*mAufSatz.RabattProzentNeu/100);
            mAufSatz.GesamtNetto:=Val64(Rdms(r));
            mAufSatz.GesamtBrutto:=mAufSatz.GesamtNetto;
            MwKz:=mAufSatz.MwstKz;

            if Data.MwstKz=0
            then MwKz:=0;

            if MwKz in [1..3]
            then MwSatz:=Data.RechnungMwstSatz[MwKz]
            else MwSatz:=0;

            if MwSatz>0
            then mAufSatz.GesamtBrutto:=mAufSatz.GesamtBrutto+Val64(Rdm(mAufSatz.GesamtNetto*MwSatz/10000));
          end;

          if CheckBuchung(mAufSatz)
          then begin
            k:=AnalyseVz.ReadInt(MerkLanr);           // Umstieg in 5/2011 von alt auf neu: andere Nr
            FillChar(AnSatz,SizeOf(AnSatz),0);
            if (Length(Stri(MerkLaNr))>=8)
            or (k>0)
            then begin
              LoadAnalyseart(k,AnSatz);
              j:=StrukturVz.ReadStr(mAufSatz.StrukturKey); // für eindeutige Zuordnung notwendig
              if j=0
                then     // hole jetzt über die PI-Nummer die gültige Struktur
                  begin
                    j:=ProbPiVz.ReadStr(Ansistring(LastPiNr));
                    LoadProbe(j,PrSatz);
                    j:=StrukturVz.ReadStr(Ansistring(PrSatz.StrukturKey));
                  end;
              if (j=0) and (LastArchivMj>0)
                then     // hole jetzt über die Archiv-PI-Nummer die gültige Struktur
                  begin
                    j:=ArProbPiVz.ReadStr(Ansistring(LastPiNr));
                    LoadArProbe(j,PrSatz);
                    j:=StrukturVz.ReadStr(PrSatz.StrukturKey);
                  end;
              if j=0 then j:=StrukturVz.ReadStr(AnSatz.StrukturKey[1]); // Zuordnung nach Analysenart nur für (1) möglich
              ReadDatenSatz(fStruktur,j,Struktur);

              if mAufSatz.MwstKz>0
                then
                  begin
                    k:=Struktur.KontoInland;
                    if Length(Strip(Data.KuLand))>0
                    then
                    if Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU'
                      then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
                      //then k:=Struktur.KontoEgAusland;  // 19.01.2012 Sonderfälle mit MWSt+ohne UStID
                  end
                else
                  if Length(Strip(Data.UmstId))>0
                    then k:=Struktur.KontoEgAusland
                    else k:=Struktur.KontoSoAusland;
              //ks:=AnSatz.Kostenstellen[1].Kostenstelle; // hier anteilig einbauen!
              Clear(KostArr,Sizeof(KostArr));
              Anzks:=0;
              for i:=1 to 5
              do begin
                if (AnSatz.Kostenstellen5[i].Kostenstelle>0) and (AnSatz.Kostenstellen5[i].Anteil>0)
                then begin
                  AnzKs:=AnzKs+1;
                  KostArr[AnzKs].Kostenstelle:=AnSatz.Kostenstellen5[i].Kostenstelle;
                  KostArr[AnzKs].Anteil:=AnSatz.Kostenstellen5[i].Anteil;
                end;
              end;//for
            end
            else if mAufSatz.PaketFlag=1
            then begin
              GetPaket(MerkLaNr,PaketSatz);
              mPaketNr := PaketSatz.Nummer;
              k:=AnalyseVz.ReadInt(PaketSatz.AnalyseArr15[1].e[1]);
              LoadAnalyseart(k,AnSatz);
              //k:=0;
              j:=StrukturVz.ReadStr(mAufSatz.StrukturKey);
              if j=0
              // hole jetzt über die PI-Nummer die gültige Struktur
              then begin
                j:=ProbPiVz.ReadStr(Ansistring(LastPiNr));
                LoadProbe(j,PrSatz);
                j:=StrukturVz.ReadStr(PrSatz.StrukturKey);
              end;

              if (j=0)
              and (LastArchivMj>0)
              // hole jetzt über die Archiv-PI-Nummer die gültige Struktur
              then begin
                j:=ArProbPiVz.ReadStr(Ansistring(LastPiNr));
                LoadArProbe(j,PrSatz);
                j:=StrukturVz.ReadStr(PrSatz.StrukturKey);
              end;

              if j=0
              then j:=StrukturVz.ReadStr(AnSatz.StrukturKey[1]);

              ReadDatensatz(fStruktur,j,Struktur);
              if mAufSatz.MwstKz>0
              then begin
                k:=Struktur.KontoInland;
                if Length(Strip(Data.KuLand))>0
                then
                  if Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU'
                  then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
              end
              else if Length(Strip(Data.UmstId))>0
              then k:=Struktur.KontoEgAusland
              else k:=Struktur.KontoSoAusland;

              Clear(KostArr,Sizeof(KostArr));
              Anzks:=0;
              for i:=1 to 5
              do begin
                if (PaketSatz.Kostenstellen[i].Kostenstelle>0) and (PaketSatz.Kostenstellen[i].Anteil>0)
                then begin
                  AnzKs:=AnzKs+1;
                  KostArr[AnzKs].Kostenstelle:=PaketSatz.Kostenstellen[i].Kostenstelle;
                  KostArr[AnzKs].Anteil:=PaketSatz.Kostenstellen[i].Anteil;
                end;//if
              end;//for
              //if Anzks=0 then Anzks:=1; // Kst=Null übergeben
            end
            else begin
              LoadLager(LagerNrVz.ReadInt(MerkLanr),ArSatz);
              mManuellerArtikel := true;

              if mAufSatz.MwstKz>0
              then begin
                k:=ArSatz.KontoInland;
                if (Length(Strip(Data.KuLand))>0)
                and (Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU')
                then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
              end
              else if Length(Strip(Data.UmstId))>0
              then k:=ArSatz.KontoEgAusland
              else k:=ArSatz.KontoSoAusland;

              if k=0
              then k:=1;

              Clear(KostArr,Sizeof(KostArr));
              //Anzks:=1;
              KostArr[1].Kostenstelle:=ArSatz.Kostenstelle;
            end; //if

            Clear(KostArr,Sizeof(KostArr));
            if k>0
            then Clear(ar,Sizeof(ar));  // immer nur noch eine Zeile verbuchen, nicht sammeln

            ks:=KostArr[1].Kostenstelle;
            ar.Konto:=1400;  // z.Zt fest

            if mLafaktuFixDaten.FixData.FibuArt in [2,3] // Voreinstellung=DATEV gibt Ku-Nr vor
            then ar.Konto:=Data.KuNummer;

            ar.GKonto:=k;
            ar.Kost:=0; //ks;
            ne:=mAufSatz.GesamtNetto;
            br:=mAufSatz.GesamtBrutto;

            if Data.UsdEurKurs_>0
            // 10.07.2017 USD ausgeben, umrechnung per Umrechnungskurs
            then begin
              ne:=mAufSatz.GesamtUsd;
              br:=mAufSatz.GesamtUsd;
            end;

            ar.Netto:=ne;
            ar.Brutto:=br;
            ar.Mw:=br-ne;
            ar.MwKz:=mAufSatz.MwstKz;
            Einsummieren(ne,br);
            BucheDB(ar.MwKz,
                    ar.Konto,
                    ar.GKonto,
                    ar.Kost,
                    ar.Brutto,
                    ar.Netto,
                    'PI'+LastPinr,
                    LastPbNr,
                    LastPaNr,
                    Stri(AnSatz.Nummer),
                    mLastProbBez,
                    PosNr,
                    MerkLaNr,
                    mPaketNr,
                    aBuchListe,
                    mParameterListe,
                    mLastFileModified,
                    mKompletteProbenBezListe.Text,
                    mExpress,
                    mManuellerArtikel);
            BereitsGebuchtFlag:=true;  // mind. ein Posten wurde gebucht, damit ist die Rg-Nr bekannt
          end;//if

          if not mParameterModus
          and (CheckKeyword(Trim(Strip(mAufSatz.Bezeichnung))) = TLafaktuDB.TKeywordAttr.ParameterStart)
          then mParameterModus := true;
        end; // while

        if (BereitsGebuchtFlag=false)  // Rechnungen ohne Posten auch buchen, um RgNr zu übermitteln
          then
            begin
              Clear(mAufSatz,Sizeof(mAufSatz));  // mit Leersatz verbuchen
              mAufSatz.MwstKz:=Data.MwstKz;
              for j:=1 to fFilesize(fStruktur)-1 do
              begin
                ReadDatenSatz(fStruktur,j,Struktur);
                if (Struktur.KontoInland>0)
                and (Struktur.KontoEgAusland>0)
                and (Struktur.KontoSoAusland>0)
                then break;  // ok, habe Struktur mit Werten gefunden
              end;

              if Data.MwstKz>0
              then begin
                k:=Struktur.KontoInland;
                if Length(Strip(Data.KuLand))>0
                then
                if Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU'
                then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
              end
              else if Length(Strip(Data.UmstId))>0
              then k:=Struktur.KontoEgAusland
              else k:=Struktur.KontoSoAusland;

            Clear(KostArr,Sizeof(KostArr));
            Clear(ar,Sizeof(ar));  // immer nur noch eine Zeile verbuchen, nicht sammeln
            Anzks:=0;
            AnzKs:=AnzKs+1;
            KostArr[AnzKs].Kostenstelle:=50110;
            KostArr[AnzKs].Anteil:=100;
            ks:=KostArr[1].Kostenstelle;
            ar.Konto:=1400;  // z.Zt fest

            if mLafaktuFixDaten.FixData.FibuArt in [2,3] // Voreinstellung=DATEV gibt Ku-Nr vor
            then ar.Konto:=Data.KuNummer;

            ar.GKonto:=k;
            ar.Kost:=0; //ks;

            if Data.UsdEurKurs_>0
              then  // 10.07.2017 USD ausgeben, umrechnung per Umrechnungskurs
                begin
                  ar.Netto:=mAufSatz.GesamtUsd;
                  ar.Brutto:=mAufSatz.GesamtUsd;
                end
              else
                begin
                  ar.Netto:=mAufSatz.GesamtNetto;
                  ar.Brutto:=mAufSatz.GesamtBrutto;
                  ar.Mw:=mAufSatz.GesamtBrutto-mAufSatz.GesamtNetto;
                end;

            ar.MwKz:=mAufSatz.MwstKz;
            Einsummieren(mAufSatz.GesamtNetto,mAufSatz.GesamtBrutto);
            //trace(Strip(Data.RechnungNummer)+';'+Stri(Data.KuNummer)+': Diese Rg ist eine Null-Rechnung.');
            z:=z+1;
            if true // (ar[j].Brutto<>0) or (ar[j].Netto<>0)
             then
              begin
                BucheDB(ar.MwKz,
                        ar.Konto,
                        ar.GKonto,
                        ar.Kost,
                        ar.Brutto,
                        ar.Netto,
                        'PI'+LastPiNr,
                        'PB',
                        'PA',
                        Stri(AnSatz.Nummer),
                        mLastProbBez,
                        PosNr,
                        MerkLaNr,
                        mPaketNr,
                        mBuchListe,
                        mParameterListe,
                        mLastFileModified,
                        mKompletteProbenBezListe.Text,
                        mExpress,
                        false // Manueller Artikel
                        );
              end; //if
            end;//if

            SaveBuchungen(mBuchListe);
      finally
        mParameterListe.Free;
        mKompletteProbenBezListe.Free;
        CloseAuftrag(fa);
      end;
    end;

    procedure AlleSammelArtikelNachVerbuchenEx(var fa : TFilestream; aBuchListe: TBuchListe; aAenderungDatumUnix: int64);
    var k,MerkLaNr,PosNr : integer;
        AufSatz : AuftragPostenType_LaFaktu;
        mPaketNr: integer;
        mKompletteProbenBezListe,
        mParameterListe: TStringList;
        mParameterModus: Boolean;
        mRechnungVorhanden: Boolean;
        mExpress: integer;
        s: string;
        mManuellerArtikel: Boolean;
    begin
      mKompletteProbenBezListe:= TStringList.Create;
      mParameterListe:= TStringList.Create;
      try
        mParameterModus := false;
        mPaketNr := 0;
        mExpress := 0;
        Clear(ar,Sizeof(ar));
        MerkLaNr:=0;
        PosNr:=0;
        fa.Position:=0;
        while fa.Position<fa.Size
        do begin
          if fAbbruch
          then exit;

          fa.Read(AufSatz,Sizeof(AufSatz));
          mManuellerArtikel := false;

          if AufSatz.LaNummer>0
          then begin
            MerkLaNr:=AufSatz.LaNummer;
            PosNr:=PosNr+1;
            mParameterListe.Clear;
            mKompletteProbenBezListe.Clear;
          end;

          if (AufSatz.GesamtNetto <> 0)
          then begin
            k:=ProformaVz.ReadInt(MerkLanr);
            if k>0
            then k:=0
            else k:=LagerNrVz.ReadInt(MerkLanr);

            if mParameterModus
            then begin
              if (CheckKeyword(Trim(Strip(AufSatz.Bezeichnung))) = TLafaktuDB.TKeywordAttr.Ohne)
              then mParameterModus := false
              else mParameterListe.Add(Trim(Strip(AufSatz.Bezeichnung)));
            end;//if

            if (CheckKeyword(Trim(Strip(AufSatz.Bezeichnung))) = TLafaktuDB.TKeywordAttr.Express)
            then begin
              s := StrKeepChars(Strip(AufSatz.Bezeichnung),cZiffern);
              TryStrToInt(s,mExpress);
            end;//if

            if k>0
            then begin
              // hier handelt es sich um einen gefundenen Artikel, keine Sammelrechnung
              LoadLager(k,ArSatz);
              mManuellerArtikel := true;

              if AufSatz.MwstKz>0
              then begin
                k:=ArSatz.KontoInland;
                if (Length(Strip(Data.KuLand))>0)
                and (Ups(Copy(Strip(Data.KuLand),1,3))<>'DEU')
                then k:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
              end
              else if Length(Strip(Data.UmstId))>0
              then k:=ArSatz.KontoEgAusland
              else k:=ArSatz.KontoSoAusland;

              if k=0
              then k:=1;  // Notfall: Kontonummer fehlt

              Clear(KostArr,Sizeof(KostArr));
              KostArr[1].Kostenstelle:=ArSatz.Kostenstelle;
              Clear(ar,Sizeof(ar)); // hier wird nur noch [1] verwendet

              ks:=KostArr[1].Kostenstelle;
              ar.Konto:=1400;  // z.Zt fest

              if mLafaktuFixDaten.FixData.FibuArt in [2,3] // Voreinstellung=DATEV gibt Ku-Nr vor
              then ar.Konto:=Data.KuNummer;

              ar.GKonto:=k;
              ar.Kost:=ks;
              ar.Netto:=AufSatz.GesamtNetto;
              ar.Brutto:=AufSatz.GesamtBrutto;
              ar.Mw:=AufSatz.GesamtBrutto-AufSatz.GesamtNetto;
              ar.MwKz:=AufSatz.MwstKz;
              Einsummieren(AufSatz.GesamtNetto,AufSatz.GesamtBrutto);
              z:=z+1;

              if (ar.Brutto<>0)
              or (ar.Netto<>0)

              then BucheDB(ar.MwKz,
                           ar.Konto,
                           ar.GKonto,
                           ar.Kost,
                           ar.Brutto,
                           ar.Netto,
                           'PI',
                           'PB',
                           'PA',
                           Stri(MerkLaNr),
                           '', // Probenbez
                           PosNr,
                           MerkLaNr,
                           mPaketNr,
                           aBuchListe,
                           mParameterListe,
                           aAenderungDatumUnix,
                           mKompletteProbenBezListe.Text,
                           mExpress,
                           mManuellerArtikel);
            end; //if

            if not mParameterModus
            and (CheckKeyword(Trim(Strip(AufSatz.Bezeichnung))) = TLafaktuDB.TKeywordAttr.ParameterStart)
            then mParameterModus := true;
          end;//if
        end; //while
      finally
        mKompletteProbenBezListe.Free;
        mParameterListe.Free;
      end;
    end;

    procedure EineSammelrechnungVerbuchen(nr:integer; aBuchListe: TBuchListe; aRechnungNr: int64);  // mit SR-kennzeichen=1 enthält statt LaNr die Proforma-RgNr
    var k,MerkLanr : integer;
        ra : real;
        EinzelartikelFlag : boolean;
        fa : TFilestream;
        AufSatz : AuftragPostenType_LaFaktu;
        mLastFileModified: int64;
    begin
      EinzelartikelFlag:=false;
      MerkLaNr:=0;
      OpenAuftrag(1,Jahr,nr,fa);

      mLastFileModified := TConvertDatum.StaticGetFileLastModifiedUnix(fa.FileName);
      if not Weitermachen(mLastFileModified,aRechnungNr)
      then exit;

      fa.Position:=0;
      while fa.Position<fa.Size
      do begin
        try
          if fAbbruch
          then exit;

          fa.Read(AufSatz,Sizeof(AufSatz));

          if AufSatz.LaNummer>0
          then MerkLaNr:=AufSatz.LaNummer;

          if (MerkLaNr>0)
          and (AufSatz.GesamtNetto<>0)
          then begin
            k:=ProformaVz.ReadInt(MerkLaNr);
            if k>0
            then begin
              //ReadDatenSatz(fProforma,k,Data);  nicht neu laden, sonst ist die RgNr falsch
              ra:=AufSatz.RabattProzentNeu;

              if ra=0
              then ra:=AufSatz.RabattProzentAlt;

              EinenAuftragVerbuchen(2,MerkLaNr,ra, aRechnungNr, aBuchListe);
            end
            else EinzelartikelFlag := true; // hier sind noch Lagernummern vorhanden
          end;//if
        finally
          CloseAuftrag(fa);
        end;//try
      end;//while

      if EinzelartikelFlag
      then AlleSammelArtikelNachVerbuchenEx(fa, aBuchListe, mLastFileModified);
  end;
var
  mHeute: TDateTime;
  mTagHeute: word;
  mStrDatum: string;
  mVonJahr, mBisJahr: Integer;
  mAuswertDatum: TAuswertDatum;
  i : Integer;
  mLastFileModified,mRechnungNr: int64;
  mRechnungVorhanden: Boolean;
begin
  Jahr := 0;
  FillChar(mAuswertDatum,SizeOf(mAuswertDatum),0);
  mLafaktuFixDaten:= TLafaktuFixDaten.Create;
  mKostenStl:=TStringlist.Create;
  mKontenStl:=TStringlist.Create;
  mKontoStkzStl:=TStringlist.Create;
  mIntercompanyStl:=TStringlist.Create;
  mBuchListe := TBuchListe.Create;
  try
    mLafaktuFixDaten.LoadFixDaten;
    fLafaktuDB.LadeKeywords(fQR_Keyword);

    if vz=''
    then vz:=Strip(mLafaktuFixDaten.FixData.FibuDatei);

    if Rights(vz,1)<>'\'
    then vz:=vz+'\';

    fn:=NormDirVz+'LAFAKTU\KONTSTKZ.TXT';
    if FileExists(fn)
    then mKontoStkzStl.LoadFromFile(fn);

    fn:=NormDirVz+'LAFAKTU\KONTENIC.TXT';
    if FileExists(fn)
    then mIntercompanyStl.LoadFromFile(fn);

    VonDat:=0;
    BisDat:=0;

    if aAutoRun
    then begin
      mHeute := now;

      if(Main.prpDevMode)
      then mHeute := StrToDateTime('26.09.2022 00:00:00.000');

      mVonJahr := YearOf(mHeute);
      mBisJahr := mVonJahr;
      mAuswertDatum.VonDatumInt := DatumVali(DateToStr(mHeute));
      mAuswertDatum.BisDatumInt := mAuswertDatum.VonDatumInt;
      mAuswertDatum.VonDatum := TConvertDatum.StaticIntDateToDateTime(VonDat);
      mAuswertDatum.BisDatum := TConvertDatum.StaticIntDateToDateTime(BisDat);
    end
    else begin
      BuchMJ:=GetMJ(Vali(Copy(Datum,4,2)),Vali(Copy(Datum,7,4)));
      VonDat:=DatumGeti(1,GetMonat(BuchMJ),GetJahr(BuchMJ));
      BisDat:=DatumGeti(GetMaxTag(BuchMJ),GetMonat(BuchMJ),GetJahr(BuchMJ));
      st:=Strip(InputBox('Buchungs-Zeitraum','Nur Rechnungen im Zeitraum',DatumStri(VonDat)+'-'+DatumStri(BisDat)));
      k:=Pos('-',st);

      if k=0
      then exit;

      VonDat:=DatumVali(FormDatum(Copy(st,1,k-1)));
      BisDat:=DatumVali(FormDatum(Copy(st,k+1,10)));
      mVonJahr := GetJahr(GetMjausDat(VonDat));
      mBisJahr := GetJahr(GetMjausDat(BisDat));

      mAuswertDatum.VonDatumInt := VonDat;
      mAuswertDatum.BisDatumInt := BisDat;
      mAuswertDatum.VonDatum := TConvertDatum.StaticIntDateToDateTime(VonDat);
      mAuswertDatum.BisDatum := TConvertDatum.StaticIntDateToDateTime(BisDat);
    end;//if

    if BisDat<VonDat
    then exit;

    z:=0;
    GutAnz:=0;
    RgAnz:=0;
    //GutSumD:=0; RgSumD_:=0; GutSumE:=0; RgSumE:=0;
    //BiodataRgNetto:=0; BiodataRgBrutto:=0; BiodataGutNetto:=0; BiodataGutBrutto:=0;
    ApplicaRgNettoE:=0; ApplicaRgBruttoE:=0; ApplicaGutNettoE:=0; ApplicaGutBruttoE:=0;
    Clear(ApplicaRgNettoD,Sizeof(ApplicaRgNettoD));
    ApplicaRgBruttoD:=ApplicaRgNettoD;
    ApplicaGutNettoD:=ApplicaRgNettoD;
    ApplicaGutBruttoD:=ApplicaRgNettoD;

    for Jahr := mVonJahr to mBisJahr
    do begin
      try
        if fAbbruch
        then exit;

        OpenJahr(1,Jahr,fAuftrag,AuftragNrVz);
        OpenJahr(2,Jahr,fProforma,ProformaVz);

        fProgressbarData.Max := AuftragNrVz.Anzahl;

        DoInfo(aAutoRun,
          procedure
          begin
//                fProgressbarData.UntenText := Format('Beleg-Nr: %s Pos: %d',[IntToStr(mRechnungNr), PosNr]);
            SendMessage(Application.MainFormHandle,
                        cOnProgressbar,
                        Integer(TProgressbarAction.pbaStart),
                        Integer(fProgressbarData));
          end // DoInfo
        );

        AuftragNrVz.FirstInt(nr,sn,found);
        while found
        do begin
          if fAbbruch
          then exit;

          fSeek(fAuftrag,sn);
          fRead(fAuftrag,Data);

          // Beleg-Nr ermitteln
          TryStrToInt64(Strip(Data.RechnungNummer),mRechnungNr);
          fLafaktuDB.FindBeleg(mRechnungNr, fQR_Beleg);

          b:=false;
          if (Data.RechGut='R') and (Vali(LizPrgNummer)=9999)
          then b:=true;

          if (Data.RechGut='R') and (Valr(Data.RechnungNummer)>=1) // 05.04.2018 alle Nummern
          then b:=true;

          if (Data.RechGut='G') and (Valr(Data.RechnungNummer)>=1) // 05.04.2018 alle Nummern
          then b:=true;

          if (Data.RechGut='P') and (Valr(Data.RechnungNummer)>=1) // 13.10.11 nur Ausgabe der Proforma-Rechnungen, keine übernommene
          then b:=true;

          if (Data.RechGut='H') and (Valr(Data.RechnungNummer)>=1) // 13.10.11 nur Ausgabe der Proforma-Rechnungen, keine übernommene
          then b:=true;

          if b
          and PruefAuswertDatum(Data, mAuswertDatum, aAutoRun)
          then begin

           if Data.SammelKz=1
            then EineSammelrechnungVerbuchen(nr,
                                             mBuchListe,
                                             mRechnungNr
                                             ) // ab 14.10.11 statt dieser Rg die enthaltenen Rgs buchen
            else EinenAuftragVerbuchen(1, // RgArt
                                       nr,
                                       0, // PRabatt
                                       mRechnungNr,
                                       mBuchListe);    // normaler Weg, einfach diese Rg verbuchen

            fProgressbarData.UntenText := '';
            DoInfo(aAutoRun,
              procedure
              begin
//                fProgressbarData.UntenText := Format('Beleg-Nr: %s Pos: %d',[IntToStr(mRechnungNr), PosNr]);
                SendMessage(Application.MainFormHandle,
                            cOnProgressbar,
                            Integer(TProgressbarAction.pbaProgress),
                            Integer(fProgressbarData));
              end
            );//DoInfo
           end;//if

           AuftragNrVz.NextInt(nr,sn,found);
         end;//while
       finally
         CloseJahr(Jahr,fAuftrag,AuftragNrVz);
         CloseJahr(Jahr,fProforma,ProformaVz);

         DoInfo(aAutoRun,
                procedure
                begin
                  fProgressbarData.Info := '';
                  fProgressbarData.UntenText := '';
                  SendMessage(Application.MainFormHandle,
                              cOnProgressbar,
                              Integer(TProgressbarAction.pbaEnd),
                              Integer(fProgressbarData));
                end // DoInfo
                );

       end;
     end;//for
  finally
    mKostenStl.Free;
    mKontenStl.Free;
    mKontoStkzStl.Free;
    mIntercompanyStl.Free;
    mLafaktuFixDaten.Free;
    mBuchListe.Free;
  end;
end;

procedure TLafaktuManager.ClearBrowData;
begin
  fLafaktuMemData.mtFakturKopf.EmptyDataSet;
  fLafaktuMemData.mtFakturPos.EmptyDataSet;
end;

function TLafaktuManager.CreateFakturPos(aBelegArt: Char; aJahr, aNummer: Integer): IFakturBelegPos;
begin
  result := nil;
  case aBelegArt of
    TLafaktu.cRechnung: result := TRechnungPos.Create(aJahr, aNummer);
    TLafaktu.cGutschrift: result := TGutschriftPos.Create(aJahr, aNummer);
    else raise ELafaktu.CreateFmt('TLafaktuExportManager.CreateFakturPos'+#13+#10'"%s" ist ungültig!',[aBelegArt]);
  end;
end;

procedure TLafaktuManager.DoAbbruch(Sender: TObject);
begin
  if LadisJaNein('Abbrechen?')
  then fAbbruch := true;
end;

procedure TLafaktuManager.DoAction(aActionProc: TLafaktuActionFn; aFehlerProc: TLafaktuFehlerFn = nil; const aInfoText: string = '');
var
  mJahr: Integer;
begin
  fFehler.Clear;
  fAbbruch := false;

  if fMitInfo
  then begin
    fProgressbarData.Info := aInfoText;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
  end;//if

  try
//    for mJahr := fStartJahr to fEndJahr
//    do begin
      // Action-Proc
      aActionProc(mJahr);

//      if fAbbruch
//      then exit;
//    end;// for
  finally
    if fMitInfo
    then begin
      fProgressbarData.NeuMax := false;
      fProgressbarData.UntenText := '';
      SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
    end;//if
  end;//finally

  // Fehler-Proc
  if Assigned(aFehlerProc)
  then aFehlerProc();
end;

{{
Diese Methode dient dem automatischen Export von Gutschriften und Rechnungen in die DB.
In der Ladis.ini ist der Name einer Textdatei, in der sich die Rechnungs und Gutschriftsnummern aus Lafaktu befinden,
die beim Speichern in Lafaktu dort hineingeschrieben werden.
}
procedure TLafaktuManager.DoAutoExport;
var
  mBelegDateiName,mBelegNrOrg, mBelegNr, mTextZeile: string;
  i,mBelegNrInt : Integer;
  mLafaktuBelegTyp: TLafaktuBelegTyp;
  mBelegDatei: TextFile;
  mIsOpened: Boolean;
  mInifile: TInifile;
  mBelegListe: TStringlist;
  mIsGeladen,
  mIsLocked: Boolean;
begin
  fAutoExport := true;
  mIsOpened := False;
  mBelegListe:= TStringlist.Create;
  try
    mBelegListe.Sorted := true;
    mBelegListe.Duplicates := TDuplicates.dupIgnore;
    try
      mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
      try
        mBelegDateiName := mInifile.ReadString('Lafaktu','ExportDatei','');
//        [Lafaktu] ExportDatei=LafaktuBelegNr.txt
      finally
        mInifile.Free;
      end;

      if (Trim(mBelegDateiName) = '')
      then raise Exception.Create('Lafaktu-Export ist nicht in Ladis.ini gesetzt!');

      if not FileExists(mBelegDateiName)
      then raise Exception.CreateFmt('Lafaktu-Export aus Ladis.ini existiert nicht!',[mBelegDateiName]);

      // Öffnet die Belegdatei exklusiv, liest die Daten (siehe TOpenBelegDateiFn) aus, löscht alle Daten und schließt die Belegdatei danach
      DoBelegDatei(mBelegDatei,
                   mBelegDateiName,
                   // TOpenBelegDateiFn
                   procedure
                   begin
                     // Hier ist die Datei exklusiv geöffnet worden.
                     // Die Belegnummern werden in die Belegnummern-Liste geschrieben.
                     while not Eof(mBelegDatei)
                     do begin
                       ReadLn(mBelegDatei, mTextZeile);

                       if(Trim(mTextZeile) <> '')
                       then mBelegListe.Add(mTextZeile);
                     end;//while
                     // Datei-Inhalt löschen
                     Rewrite(mBelegDatei);
                   end // <<< TOpenBelegDateiFn
                   );

      if(mBelegListe.Count = 0)
      then exit;

      fProtokoll.ProtokollStart();

      i := 0;
      while ((i < mBelegListe.Count)
      and(mBelegListe.Count > 0))
      do begin
        try
          mBelegNr := Trim(mBelegListe[i]);
          mBelegNrOrg := mBelegNr;

          if(mBelegNr[1] = 'G')
          then begin
            mLafaktuBelegTyp := TLafaktuBelegTyp.laGutschrift;
            mBelegNr := JclStrings.StrRestOf(mBelegNr, 2);
          end
          else mLafaktuBelegTyp := TLafaktuBelegTyp.laRechnung;

          TryStrToInt(mBelegNr,mBelegNrInt);

          if(mBelegNrInt = 0)
          then begin
            mBelegListe.Delete(i);
            continue;
          end;

          mIsLocked := false;
          mIsGeladen := LadeEinenBeleg(mBelegNrInt,
                                       mLafaktuBelegTyp,
                                       // TLafaktuDoFakturRecordisLocked
                                       procedure(E:EFakturRecordisLocked)
                                       begin
                                         // Datei-Lock vorhanden.
                                         mIsLocked := true;
                                       end, // <<< TLafaktuDoFakturRecordisLocked
                                       nil, //  TLafaktuDoEFakturFileNotExists
                                       procedure(aFakturBelegKopf: IFakturBelegKopf)
                                       begin
                                         DoExportBelegDB(aFakturBelegKopf,
                                                         mLafaktuBelegTyp,
                                                         // TLafaktuDoFakturRecordisLocked
                                                         procedure(E:EFakturRecordisLocked)
                                                         begin
                                                           // Datei-Lock vorhanden.
                                                           mIsLocked := true;
                                                         end,
                                                         nil // TLafaktuDoEFakturFileNotExists
                                                         );
                                       end // <<< TDoAfterLoadBeleg
                                       );
          // Der Beleg konnte nicht geladen werden.
          if not mIsGeladen
          // Oder es liegt ein Lock vor.
          or mIsLocked
          // Daher die Belegnummer in der Liste lassen, die später weiter unten wieder zurück in die Datei geschrieben wird.
          then begin
            Inc(i);
            if not mIsGeladen
            then fProtokoll.AddProtokollEintrag(Format('%s konnte nicht geladen werden!', [mBelegNrOrg]))
            else fProtokoll.AddProtokollEintrag(Format('%s ist momentan gesperrt und wird später importiert!', [mBelegNrOrg]))
          end
          else begin
            mBelegListe.Delete(i);
            fProtokoll.AddProtokollEintrag(Format('%s importiert!', [mBelegNrOrg]));
          end; //if
        except
          on E:Exception
          do begin
            // Den Eintrag aus mBelegListe löschen, da er sonst bei jedem Durchlauf einen neuen Fehler-Eintrag erzeugen würde.
            mBelegListe.Delete(i);
            fProtokoll.AddFehlerEintrag(Format('%s - Fehler beim Import! -> %s', [mBelegNrOrg,E.Message]));
          end;
        end;
      end;//while

      if(mBelegListe.Count > 0)
      // Es konnten nicht alle Belege in die DB exportiert werden
      then DoBelegDatei( mBelegDatei,
                         mBelegDateiName,
                         // TOpenBelegDateiFn
                         // Nicht verarbeitete Beleg-Nummern zurück in die Datei schreiben
                         procedure
                         var
                           i: integer;
                         begin
                           // Hier ist die Datei exklusiv geöffnet worden.
                           // Die Belegnummern werden in die Belegnummern-Liste geschrieben.
                           if(Eof(mBelegDatei))
                           then Rewrite(mBelegDatei)
                           else begin
                             while not Eof(mBelegDatei)
                             do begin
                               ReadLn(mBelegDatei, mTextZeile);
                               // Leerzeilen weglassen
                               if(Trim(mTextZeile) <> '')
                               then mBelegListe.Add(mTextZeile);
                             end;//while
                           end;
                           // Listen-Inhalt in Datei zurückschreiben.
                           for I := 0 to mBelegListe.Count - 1
                           do WriteLn(mBelegDatei,mBelegListe[i]);
                         end // <<< TOpenBelegDateiFn
                         );
    except
      on E : Exception
      do begin
        fProtokoll.AddFehlerEintrag(Format('Ende --- Import --- Fehler beim Import von %s', [mBelegNrOrg]));
      // TEmail.StaticSendeEmailSMTP(E.Message,'Fehler in TLafaktuManager.DoAutoExport',TEmail.TEmailTyp.LafaktuImport);
      end;
    end;
  finally
    mBelegListe.Free;
    fAutoExport := False;
  end;

  fProtokoll.ProtokollEnde();
end;

procedure TLafaktuManager.DoBelegDatei(var aBelegDatei: Textfile; const aBelegDateiName: string; aOpenBelegDateiFn: TOpenBelegDateiFn);
var
  mIsOpened: Boolean;
  mSleepCounter: Integer;
begin
  mSleepCounter := 0;
  mIsOpened := false;
  repeat
    try
      try
        // Lafaktu öffnet die Datei exklusiv und schreibt die Belegnummern
        // Hier wird die Datei auch exklusiv geöffnet.
        // Datei exklusiv öffnen
        FileMode := fmOpenReadWrite or fmExclusive;
        AssignFile(aBelegDatei, aBelegDateiName);
        Reset(aBelegDatei);

        // Merken, dass die Datei geöffnet ist
        mIsOpened := true;
      except
        Inc(mSleepCounter);

        if (mSleepCounter > 4)
        then raise Exception.CreateFmt('Kann die Datei "%s" für die Lafaktu-Belegnummern nicht exklusiv öffnen!',[aBelegDateiName]);

        sleep(100);
      end;

      aOpenBelegDateiFn;
      break;
    finally
      if mIsOpened
      then CloseFile(aBelegDatei);
    end;
  until false;
end;

procedure TLafaktuManager.DoCopyBelegKopfToMemTable(aFakturBelegKopf: IFakturBelegKopf);
begin
  SaveAuftragKopf(aFakturBelegKopf, fLafaktuMemData.SaveAuftragKopf);
end;

procedure TLafaktuManager.DoExport(aVonDatum, aBisDatum: TDateTime);
begin
  if Trunc(aVonDatum) > Trunc(aBisDatum)
  then raise ELadisException.Create('Von-Datum ist größer als Bis-Datum!');
  fAbbruch := false;

  fEqualCheck := true;

  SendMessage(MsgWin,cOnLafaktuExportStart,Integer(PChar('')),0);
  DoAction(// Action-Proc
           procedure(aJahr: Integer)
           begin
             DoExportPrim(aVonDatum,
                          aBisDatum,
                          DoExportBelegKopfDB,
                          DoExportRgPos,
                          TLafaktuBelegTyp.laRechnung,
                          nil, // TLafaktuDoFakturRecordisLocked
                          nil  // TLafaktuDoEFakturFileNotExists
                          );

             DoExportPrim(aVonDatum,
                          aBisDatum,
                          DoExportBelegKopfDB,
                          DoExportGutPos,
                          TLafaktuBelegTyp.laGutschrift,
                          nil, // TLafaktuDoFakturRecordisLocked
                          nil  // TLafaktuDoEFakturFileNotExists
                          );
           end,
           // Fehler-Proc
           procedure
           begin
             // Etwaige Fehler speichern
             if(fFehler.Count > 0)
             then TFile.AppendAllText(TDatei.StaticMakeFileNameTag(TLafaktu.StaticProtokollOrdner,TLafaktu.cExportFehlerProtokollDatei,'.prot'), fFehler.Text);
           end,
           // Info-Text
           'Lafaktu-Export');

  SendMessage(MsgWin,cOnLafaktuExportEnd,Integer(PChar('')),0);
end;

procedure TLafaktuManager.DoExportBeleg(aBelegKopf: IFakturBelegKopf; aExportBelegKopfDB: TFakturKopfDB_Fn; aExportBelegPosFn: TFakturPosFn; aLafaktuBelegTyp: TLafaktuBelegTyp; aLafaktuDoFakturRecordisLocked: TLafaktuDoFakturRecordisLocked; aLafaktuDoEFakturFileNotExists: TLafaktuDoEFakturFileNotExists; aExportInfoListe: TStringList = nil);
var
  mBelegKopfOk: Boolean;
  mNotEqualPosList: TList<IFakturBelegPos>;
  mActionStr: string;
begin
  mBelegKopfOk := True;
  mNotEqualPosList:= TList<IFakturBelegPos>.Create;
  try
    fLafaktuDB.LafaktuConPtr.BeginTrans;
    try
    //        Die Daten des Fakturkopfes aus Ladis werden mit denen aus der DB geprueft.
    //        Wenn sie gleich sind, wird mBelegKopfOk auf „true“ gesetzt, sonst auf „false“.
      if VergleicheKopf(aBelegKopf.LadisAuftrag)
      then begin
        mBelegKopfOk := true;
        aExportBelegKopfDB(aBelegKopf);
      end
      else mBelegKopfOk := false;
    //        Jeder Ladis-Datensatz der Faktur-Positionen wird in "aExportBelegPos"
    //        mit dem Entsprechenden aus der DB geprueft.
    //        Wenn Ungleichheiten auftreten, werden sie in der Liste „mNotEqualPosList“ gesammelt.
      mNotEqualPosList.Clear;
      aExportBelegPosFn(aBelegKopf,
                        aBelegKopf.Jahr,
                        aBelegKopf.GetNummer,
                        mNotEqualPosList);
  //          (aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>) of object;
    //        Falls die Liste „mNotEqualPosList“ nicht leer ist oder „mBelegKopfOk“ „false“ ist, wird per
    //        „EFakturUngleich“-Execption ein Rollback ausgefuehrt.
      if (mNotEqualPosList.Count > 0)
      or not mBelegKopfOk
      then raise EFakturUngleich.Create('');
    //        Alles Ok
      fLafaktuDB.LafaktuConPtr.CommitTrans;

      if (aBelegKopf.DbID = 0)
      then mActionStr := 'angelegt'
      else mActionStr := 'geändert';

      if Assigned(aExportInfoListe)
      then begin
        if(aLafaktuBelegTyp = laRechnung)
        then aExportInfoListe.Add(Format('Rechnung-Nr: %d vom %s in DB %s!', [aBelegKopf.GetNummer,FormatDateTime('dd.mm.yyyy',TConvertDatum.StaticIntDateToDateTime(aBelegKopf.LadisAuftrag.RechDat)), mActionStr]))
        else aExportInfoListe.Add(Format('Gutschrift-Nr: %d vom %s in DB %s!', [aBelegKopf.GetNummer,FormatDateTime('dd.mm.yyyy',TConvertDatum.StaticIntDateToDateTime(aBelegKopf.LadisAuftrag.RechDat)), mActionStr]))
      end; //if
    except
      on E : EFakturUngleich
      do begin
        fLafaktuDB.LafaktuConPtr.RollbackTrans;

        if(fAutoExport = true)
        then raise EFakturAutoExport.Create(E.Message);

        SendMessage(MsgWin,cOnLafaktuExportError, Integer(PChar(E.Message)), 0);
      end;

      on E : EFakturRecordisLocked
      do begin
        // Transaction-Rollback
        fLafaktuDB.LafaktuConPtr.RollbackTrans;
        // Datei-Lock vorhanden.
        if Assigned(aLafaktuDoFakturRecordisLocked)
        then begin
          // Die Reaktion auf das Datei-Lock wird von außen gesteuert.
          aLafaktuDoFakturRecordisLocked(E);
          exit;
        end; //if
      end;

      on E : EFakturFileNotExists
      do begin
        // Transaction-Rollback
        fLafaktuDB.LafaktuConPtr.RollbackTrans;
        // Die Datei für den Faktur-Beleg oder dessen Positionen-Datei sind nicht vorhanden
        if Assigned(aLafaktuDoEFakturFileNotExists)
        then begin
          // Die Reaktion auf das Fehlen der Datei für den Faktur-Beleg oder dessen Positionen-Datei wird von außen gesteuert.
          aLafaktuDoEFakturFileNotExists(E);
          exit;
        end; //if
      end;

      on E : Exception
      do begin
        trace('TLafaktuExportManager.DoExportPrim -> ' + E.Message);
        fLafaktuDB.LafaktuConPtr.RollbackTrans;

        if(fAutoExport = true)
        then raise EFakturAutoExport.Create(E.Message);

        if (fFehler.Count > 0)
        then fFehler.Add('');

        fFehler.Add('------ '+aBelegKopf.BelegTyp+' -----');
        fFehler.Add(E.Message);

        SendMessage(MsgWin,cOnLafaktuExportError, Integer(PChar(E.Message)), 0);
      end;
    end;
  finally
    mNotEqualPosList.Free;
  end;
end;

procedure TLafaktuManager.DoExportBelegDB(aBelegKopf: IFakturBelegKopf; aLafaktuBelegTyp: TLafaktuBelegTyp; aLafaktuDoFakturRecordisLocked: TLafaktuDoFakturRecordisLocked; aLafaktuDoEFakturFileNotExists: TLafaktuDoEFakturFileNotExists);
var
  mExportBelegPosFn: TFakturPosFn;
begin
  if (aLafaktuBelegTyp = TLafaktuBelegTyp.laRechnung)
  then mExportBelegPosFn := DoExportRgPos
  else mExportBelegPosFn := DoExportGutPos;

  aBelegKopf.DbID := fLafaktuDB.LadeKopf(Abs(aBelegKopf.LadisAuftrag.Nummer));
  DoExportBeleg(aBelegKopf,
                DoExportBelegKopfDB,
                mExportBelegPosFn,
                aLafaktuBelegTyp,
                aLafaktuDoFakturRecordisLocked,
                aLafaktuDoEFakturFileNotExists
                );
end;

procedure TLafaktuManager.DoExportBelegKopfDB(aFakturBelegKopf: IFakturBelegKopf);
var
  mUniquePaList: TStringList;
  mPa: integer;
  i: integer;
begin
  SaveAuftragKopf(aFakturBelegKopf, fLafaktuDB.SaveAuftragKopf);
  mUniquePaList:= TStringList.Create;
  try
    mUniquePaList.Sorted := true;
    mUniquePaList.Duplicates := TDuplicates.dupIgnore;

    for I := 0 to aFakturBelegKopf.PaListe.Count - 1
    do mUniquePaList.Add(IntToStr(aFakturBelegKopf.PaListe[i]));

    for I := 0 to mUniquePaList.Count - 1
    do begin
      mPa := StrToInt(mUniquePaList[i]);

      if (mPA > 0)
      then ;
    end;


  finally
    mUniquePaList.Free;
  end;
end;

procedure TLafaktuManager.DoExportGutPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
begin
  DoExportPos(aBelegKopf,
              aJahr,
              aNummer,
              aNotEqualList,
              TLafaktu.StaticGetGuPosDatei(aJahr,aNummer),
              TLafaktu.cGutschrift);
end;

procedure TLafaktuManager.DoExportPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>; aFileStream: TFileStream; aBelegArt: Char);
begin
  DoPos(aBelegKopf,
        aJahr,
        aNummer,
        aFileStream,
        aBelegArt,
        fLafaktuDB.SaveRgPos,
        function(aPosNr: integer; aFakturPos: IFakturBelegPos):Boolean
        begin
          if(fLafaktuDB.QR_AuftragPos.RecordCount > 1)
          then raise ELafaktu.CreateFmt('TLafaktuExportManager.DoPos'+#13#10+
                                        'Beleg-Nr: %d  ---  Pos-Nr: %d'+#13#10+
                                        'ist %d-mal vorhanden!',[aNummer,aPosNr,fLafaktuDB.QR_AuftragPos.RecordCount]);

          if not(VergleichePos(aFakturPos.LadisAuftragPos))
          then begin
            aFakturPos.Status := TLafaktuStatus.lafUngleich;
            result := true;
          end
          else result := false;
        end);
end;

procedure TLafaktuManager.DoExportPrim(aVonDatum, aBisDatum: TDateTime; aExportBelegKopfDB: TFakturKopfDB_Fn; aExportBelegPosFn: TFakturPosFn; aLafaktuBelegTyp: TLafaktuBelegTyp; aLafaktuDoFakturRecordisLocked: TLafaktuDoFakturRecordisLocked; aLafaktuDoEFakturFileNotExists: TLafaktuDoEFakturFileNotExists);
var
  i : integer;
  mJahr: integer;
  mPosSatzNr: integer;
  mBelegKopfOk: Boolean;
  mBelegListe:  TLafaktuKopfDataListe;
//  mLadisKopfData: TLadisKopfData;
  mHilfsBelegKopf: IFakturBelegKopf;
  mExportInfoListe: TStringlist;
  mActionStr: string;
begin
  case aLafaktuBelegTyp of
    laRechnung: mHilfsBelegKopf := TRechnungKopf.Create(0);
    laGutschrift: mHilfsBelegKopf := TGutschriftKopf.Create(0);
    else exit;
  end;

  if fAbbruch
  then exit;

  mExportInfoListe:= TStringlist.Create;
  mBelegListe:= TLafaktuKopfDataListe.Create;
  try
    LadisLoadVonBisBelegDatum(aVonDatum,
                              aBisDatum,
                              mBelegListe,
                              aLafaktuBelegTyp);

    if fMitInfo
    then begin
      fProgressbarData.Max := mBelegListe.Count;
      fProgressbarData.NeuMax := true;
      SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
    end;//if

    if (mBelegListe.Count > 0)
    then begin
      if(aLafaktuBelegTyp = laRechnung)
      then SendMessage(MsgWin,cOnLafaktuBelegExportStart, Integer(PChar(Format('Starte Export von %d Rechnungen', [mBelegListe.Count]))), mBelegListe.Count)
      else SendMessage(MsgWin,cOnLafaktuBelegExportStart, Integer(PChar(Format('Starte Export von %d Gutschriften', [mBelegListe.Count]))), mBelegListe.Count);
    end else
    begin
      if(aLafaktuBelegTyp = laRechnung)
      then SendMessage(MsgWin,cOnLafaktuBelegExportStart, Integer(PChar('Keine Rechnungen gefunden')), mBelegListe.Count)
      else SendMessage(MsgWin,cOnLafaktuBelegExportStart, Integer(PChar('Keine Gutschriften gefunden')), mBelegListe.Count);
      exit;
    end;

    for I := 0 to mBelegListe.Count-1
    do begin
      if fAbbruch
      then exit;

      mHilfsBelegKopf.LadisAuftrag := mBelegListe[i].LadisFakturAuftragType;
      mHilfsBelegKopf.Jahr := mBelegListe[i].Jahr;
      mHilfsBelegKopf.DbID := fLafaktuDB.LadeKopf(mHilfsBelegKopf.GetNummer);

      DoExportBeleg( mHilfsBelegKopf,
                     aExportBelegKopfDB,
                     aExportBelegPosFn,
                     aLafaktuBelegTyp,
                     aLafaktuDoFakturRecordisLocked,
                     aLafaktuDoEFakturFileNotExists,
                     mExportInfoListe
                     );

      if(mExportInfoListe.count mod 10 = 0)
      then begin
        SendMessage(MsgWin,cOnLafaktuExportInfo, Integer(PChar(mExportInfoListe.Text)), mExportInfoListe.count);
        mExportInfoListe.Clear;
      end;
      Application.ProcessMessages;
    end;//for

    if(mExportInfoListe.count > 0)
    then SendMessage(MsgWin,cOnLafaktuExportInfo, Integer(PChar(mExportInfoListe.Text)), mExportInfoListe.count);
  finally
    mExportInfoListe.Free;
    mBelegListe.Free;
    mHilfsBelegKopf := nil;
  end;
end;

procedure TLafaktuManager.DoExportPrimLevel2(aBelegKopf: IFakturBelegKopf; aExportBelegKopfDB: TFakturKopfDB_Fn; aExportBelegPosFn: TFakturPosFn; aLafaktuBelegTyp: TLafaktuBelegTyp; aExportInfoListe: TStringList = nil);
begin
end;

procedure TLafaktuManager.DoExportRgPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
var
  mFileStream : TFileStream;
begin
  DoExportPos( aBelegKopf,
               aJahr,
               aNummer,
               aNotEqualList,
               TLafaktu.StaticGetRgPosDatei(aJahr,aNummer),
               TLafaktu.cRechnung);
end;

procedure TLafaktuManager.DoInfo(aAutoRun: Boolean; aInfoFn: TInfoFn);
begin
  if aAutoRun
  then exit;

  if aAutoRun
  and not Assigned(aInfoFn)
  then begin
    LadisMessage(['TLafaktuManager.DoInfo','aInfoFn ist nicht zugwiesen!']);
    exit;
  end;//if

  aInfoFn();
end;

procedure TLafaktuManager.DoMemData(aClearBrowData: Boolean);
begin
  if (WaitForSingleObject(MemDataIsLoadingEvent, 0) <> WAIT_OBJECT_0)
  then begin
    // Mem-Daten werden schon geladen.
    PostMessage(MsgWin, cOnLafaktuLoading, 0,0);
    exit;
  end;

  if aClearBrowData
  then ClearBrowData();

  fLafaktuMemData.mtFakturKopf.DisableControls;
  fLafaktuMemData.mtFakturPos.DisableControls;
  try
    DoAction(// Action-Proc
             procedure(aJahr: Integer)
             var
               mFileStream : TFileStream;
             begin
               mFileStream := TLafaktu.StaticGetRgKopfDatei(aJahr);
               if Assigned(mFileStream)
               then begin
                 try
                   DoMemDataPrim(aJahr,
                                 mFileStream,
                                 TRechnungKopf.Create(aJahr));
                 finally
                   mFileStream.Free;
                 end;
               end;//if

               mFileStream := TLafaktu.StaticGetGuKopfDatei(aJahr);
               if Assigned(mFileStream)
               then begin
                 try
                   DoMemDataPrim(aJahr,
                                 mFileStream,
                                 TGutschriftKopf.Create(aJahr));
                 finally
                   mFileStream.Free;
                 end;
               end;//if
             end,
             // Fehler-Proc
             nil,
             // Info-Text
             'Lade Rechnungen und Gutschriften');
  finally
    fLafaktuMemData.mtFakturKopf.EnableControls;
    fLafaktuMemData.mtFakturPos.EnableControls;
  end;
end;

procedure TLafaktuManager.DoMemDataPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf);
var
  mAnzRecords : integer;
  mKopfSatzNr: integer;
  mPosSatzNr: integer;
  mBelegTyp : Char;
  mAuftragType: AuftragType;
begin
  if not Assigned(aFileStream)
  then exit;

  mAnzRecords := aFakturBelegKopf.GetAnzRecords(aJahr,aFileStream);

  if(mAnzRecords <= 0)
  then exit;

  mKopfSatzNr := 0;

  if fMitInfo
  then begin
    fProgressbarData.Max := mAnzRecords;
    fProgressbarData.NeuMax := true;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
  end;//if

  while (mKopfSatzNr < mAnzRecords)
  and not fAbbruch
  do begin
    // Kopf-Daten aus Ladis laden.
    aFakturBelegKopf.LadisLoad(mKopfSatzNr,aJahr,aFileStream, mAuftragType);

    if((aFakturBelegKopf.GetNummer > 0)
    and(aFakturBelegKopf.BelegTyp = aFakturBelegKopf.LadisAuftrag.RechGut))
    then begin
      try
        // DB-ID holen. (Falls vorhanden)
        aFakturBelegKopf.DbID := fLafaktuDB.LadeKopf(aFakturBelegKopf.GetNummer);

        if fMitInfo
        then begin
          fProgressbarData.NeuMax := false;
          fProgressbarData.CountUp := true;
          fProgressbarData.UntenText := 'Beleg-Nr: ' + IntToStr(aFakturBelegKopf.GetNummer);
          fProgressbarData.Info := Format('Lafaktu --- Jahr %d --- %s --- %d/%d',[aJahr, aFakturBelegKopf.BelegTyp, mKopfSatzNr+1, mAnzRecords]);
          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
        end;//if

        SaveAuftragKopf(aFakturBelegKopf,
                        fLafaktuMemData.SaveAuftragKopf);

        DoPos(aFakturBelegKopf,
              aJahr,
              aFakturBelegKopf.GetNummer,
              TLafaktu.StaticGetRgPosDatei(aJahr,aFakturBelegKopf.GetNummer),
              Char(aFakturBelegKopf.LadisAuftrag.RechGut),
              SaveAuftragPos);

//        aExportBelegPosFn(aJahr,aFakturBelegKopf.GetNummer,mNotEqualPosList);
      except
        on E : Exception
        do begin
          trace('TLafaktuExportManager.DoMemDataPrim -> ' + E.Message);

          if (fFehler.Count > 0)
          then fFehler.Add('');

          fFehler.Add('------ '+aFakturBelegKopf.BelegTyp+' -----');
          fFehler.Add(E.Message);
        end;
      end;
    end;//if

    Inc(mKopfSatzNr);
  end;//while
end;

procedure TLafaktuManager.DoPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aFileStream: TFileStream; aBelegArt: Char; aExportFakturSavePosFn: TFakturSavePosFn; aFakturPosCheckFn: TFakturPosCheckFn = nil);
var
  mAnzRecords : integer;
  mSatzNr: integer;
  mPosNr : integer;
  mMaxPosNr : integer;
  mLaNr : integer;
  mFakturPos: IFakturBelegPos;
  mBetrag : Int64;
  mNextPosNrOk : Boolean;
  mAuftragType: AuftragType;
begin
  if(aNummer <= 0)
  or not Assigned(aFileStream)
  then exit;

  if(aBelegKopf.BelegTyp = cLafaktuBelegTyp[TLafaktuBelegTyp.laRechnung])
  then mAnzRecords := TAuftragPos.StaticGetAnzRecords(aJahr,aNummer,aFileStream,TLafaktuBelegTyp.laRechnung)
  else mAnzRecords := TAuftragPos.StaticGetAnzRecords(aJahr,aNummer,aFileStream,TLafaktuBelegTyp.laGutschrift);

  if(mAnzRecords <= 0)
  then exit;

  mSatzNr := 0;
  mPosNr := 0;
  mBetrag := 0;
  mMaxPosNr := 0;
  mLaNr := 0;
  mNextPosNrOk := true;
  while (mSatzNr < mAnzRecords)
  do begin
    try
      mFakturPos := CreateFakturPos(aBelegArt, aJahr, aNummer);

      if not mFakturPos.LadisLoad(mSatzNr,aJahr,aFileStream,mAuftragType)
      then continue;

      if((mFakturPos.LadisAuftragPos.LaNummer > 0)
      and(mFakturPos.LadisAuftragPos.LaNummer <> mLaNr))
      then begin
        mNextPosNrOk := false;
        Inc(mMaxPosNr);
        mPosNr := mMaxPosNr;
      end
      else if(SameText(Trim(Strip(mFakturPos.LadisAuftragPos.Bezeichnung)), '<L>' ))
      then begin
        mPosNr := 0;
        mNextPosNrOk := true;
      end;

      mFakturPos.PosIndex := mPosNr;
      mFakturPos.Ulfd := mSatzNr;

      if fMitInfo
      then begin
        fProgressbarData.CountUp := false;
        fProgressbarData.UntenText := Format('Beleg-Nr: %d  ---  Pos-Nr: %d',[aNummer,mPosNr]);
        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
      end;//if

      fLafaktuDB.LadePos(aNummer, mSatzNr);
      mFakturPos.DbID := fLafaktuDB.QR_AuftragPos.FieldByName('REC_ID').AsInteger;

      if EqualCheck
      and Assigned(aFakturPosCheckFn)
      and not aFakturPosCheckFn(mPosNr,mFakturPos)
      then continue;

      aExportFakturSavePosFn(aBelegKopf,
                             mFakturPos as TAuftragPos,
                             mFakturPos.DbID);

      if(mBetrag <> mFakturPos.LadisAuftragPos.GesamtNetto)
      and (mFakturPos.LadisAuftragPos.GesamtNetto > 0)
      and mNextPosNrOk
      then begin
        Inc(mMaxPosNr);
        mPosNr := mMaxPosNr;
      end;

      mBetrag := mFakturPos.LadisAuftragPos.GesamtNetto;
      mLaNr := mFakturPos.LadisAuftragPos.LaNummer;
    finally
      // Interface-Object -> Einfach auf nil setzen
      mFakturPos := nil;
      Inc(mSatzNr);
    end;
  end;//while
end;

{{
Dieser Code dieser Routine simuliert die Rechnungserstellung, wie sie in LaFaktu durchgeführt wird. Simulieren heißt, es wird nicht gespeichert.
}
procedure TLafaktuManager.DoRechnungPA;
var i,j,k,pn,nr,sn,hn,pk,NeuNr,PaNr,PaAnz,ArtNr,ze,control,RgArt : integer;
    st,sh,fn,PaDats : string;
    ky : astring;
    r,r1 : real;
    found,b,b1,PaketMwst16 : boolean;
    e1 : integer;
    NurAuftrag : boolean;
    mPA_Used,mPI_Used,NeuPiFlag,NichtOk : boolean;
    BiodataFlag : boolean;
    mNetto64,mBrutto64 : int64;
    ms,hs : TMemorystream;
    Stl,PiStl,EStl : TStringlist;
    ErrorStl,InfoStl : TStringlist;  // 20.06.2020 als Fehlerprotokoll mitschreiben und anzeigen
//    n1 : TTreeNode;
    mAuSatz : AuftragPostenType_LaFaktu;
    KuSatz : KundenType;
    PrSatz : ProbenType;
//    PruefArr : PruefArrayType;
    PruefArr : PPruefArrayType;
    AnSatz : AnalyseType;
    FaktuSatz : FaktuType;
    AuftragNrVz : TMVerz;
    fAuftrag : integer;
    PaketSatz : PaketType;
    PaketArr : array [1..MaxPruefAuftrag] of record PaketNr,lfdNr:integer; pbnr:char20; end;
//    Data: AuftragType;
    mAuftragType_LaFaktu: AuftragType_LaFaktu;
    //----------------
    procedure AddZeile(aArtNr:integer; aSt:string; aPreis:real; aBiodataFlag,aPaketFlag:boolean; aZeile:integer);
    var MaxRabatt : integer;
        mIntDatum : TTag;
    begin
      aPreis:=Round(aPreis);
      Clear(mAuSatz,Sizeof(mAuSatz));
      SetStr('',mAuSatz.Einheit,Sizeof(mAuSatz.Einheit));
      SetStr(aSt,mAuSatz.Bezeichnung,Sizeof(mAuSatz.Bezeichnung));
      mAuSatz.StrukturKey:=PrSatz.StrukturKey;  // ab 26.04.2011 je nach Probeneingruppierung
      mAuSatz.LaNummer:=aArtNr;
      mAuSatz.Einzelpreis:=Round(aPreis);  // 18.01.2021 lt. Gamradt gerundet
      mIntDatum:=PrSatz.PruefAuftrag[aZeile].PBDat;  // 02.07.2020 pbdat statt pblfd !!!

      if aPaketFlag
      then if (aArtNr<>0) or (aPreis<>0)
      then mAuSatz.PaketFlag:=1; // 26.03.2010

      if aPreis<>0
      then begin
        mAuSatz.Menge:=1;
        mAuSatz.RabattProzentAlt:=0; // unbenutzt
        mAuSatz.RabattProzentNeu:=0; // 15.03.2018 statt KuSatz.RabattProzent_alt;

        if KuSatz.RabattProzent_Neu<>0
        then mAuSatz.RabattProzentNeu:=KuSatz.RabattProzent_Neu;

        if aPaketFlag
        then MaxRabatt:=PaketSatz.MaxRabatt  // neu ab 02.03.2013
        else MaxRabatt:=AnSatz.MaxRabatt;

        if MaxRabatt=255
        then mAuSatz.RabattProzentNeu:=0
        else if MaxRabatt>0
        then if mAuSatz.RabattProzentNeu>MaxRabatt
        then mAuSatz.RabattProzentNeu:=MaxRabatt;

        mAuSatz.MwstKz:=KuSatz.MwstKz; // 0 oder 1
        if mAuSatz.MwstKz>1
        then mAuSatz.MwstKz:=1; // nichts anderes zulassen
        // 20.06.2020 Steuer umsetzen!! 1->3 19 / 16
        if (mAuSatz.MwstKz=1) and (mIntDatum>=DatumGeti(1,7,2020))
        and (mIntDatum<=DatumGeti(31,12,2020))
        then mAuSatz.MwstKz:=3; // aus 19% mache 16%

        if aPaketFlag and (mAuSatz.MwstKz>0)
        // prüfen, welches MWStKz diesmal genommen werden muss
        then begin
          mAuSatz.MwstKz:=1;

          if PaketMwst16
          then mAuSatz.MwstKz:=3; // statt der üblichen 19% wird auf 16% umgeschaltet
        end;//if

        if PruefArr[aZeile].Unterauftrag=1
        then ; // AuSatz.RabattProzent:=0; // kein Rabatt bei Unterauftrag, raus 14.12.2011

        if mAuSatz.RabattProzentNeu<>0
        then aPreis:=Round(aPreis-Round(aPreis*mAuSatz.RabattProzentNeu/100));

        mAuSatz.GesamtNetto:=Val64(Rdm(aPreis));

        if mAuSatz.MwstKz=0
        then mAuSatz.GesamtBrutto:=mAuSatz.GesamtNetto
        else mAuSatz.GesamtBrutto:=Val64(Rdm(aPreis*(100+Fix.FixData.MwStSatz[mAuSatz.MwstKz])/100));
      end;//if
      ms.Write(mAuSatz,Sizeof(mAuSatz));
    end;
    //----------------
    function Metallpreis(DateiNr,MetallNr:integer) : real;
    var fs : TFilestream;
        ParaFix : ParaFixType;
    begin
      OpenParaFix(DateiNr,fs);
      LoadParaFix(MetallNr,ParaFix,fs);
      fs.Free;
      Result:=ParaFix.Preis/100;
      if KuSatz.FixParaPreisNr=2
        then Result:=ParaFix.Preis2/100; // ab 2021
    end;
    function Metalltext(DateiNr,MetallNr:integer) : string;
    var fs : TFilestream;
        ParaFix : ParaFixType;
    begin
      OpenParaFix(DateiNr,fs);
      LoadParaFix(MetallNr,ParaFix,fs);
      fs.Free;
      if mAuftragType_LaFaktu.Sprache=1
        then Result:=Strip(ParaFix.TextE)
        else Result:=Strip(ParaFix.TextD);
      if ParaFix.PBFlag>0 then Result:='';  // keine Angabe gewünscht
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

      Result:=r;
    end;

    procedure PaketDurchsuchen;
    var i,j,k,l,ze,pn,sn,jp : integer;
        b,found : boolean;
        r : real;
        st,sh : string;
        harr : array [1..15] of integer;
        harn : array [1..15] of integer;
        Stl : TStringlist;
    begin
      Clear(PaketArr,Sizeof(PaketArr));
      if DatumVali(Datum)<DatumGeti(1,4,2010) then exit;
      Stl:=TStringlist.Create;
      PaketVz.FirstInt(pn,sn,found);
      while found do
        begin
          LoadPaket(sn,PaketSatz);
          if pn<>PaketSatz.Nummer
            then ErrorStl.Add('Fehler in den Paketen: gesucht='+Stri(pn)+' gefunden='+Stri(PaketSatz.Nummer));
          if PaketSatz.Aktiv=true   // 12.08.2020 nur aktive Paketpreise zulassen, Type-Änderung von Michael Schumacher
          then
          begin
          j:=0;
          for i:=1 to 15 do if PaketSatz.AnalyseArr15[i].e[1]>0 then j:=j+1;
          b:=false;
          for i:=1 to 40 do if PaketSatz.NurKunde[i]>0 then b:=true;  // einschränkung vorhanden
          // 08.06.2019 den niedrigsten möglichen VK-Preis finden, falls mehrere Pakete möglich sind
          jp:=1;
          if (KuSatz.PreisKategorie in [1..4]) and (KuSatz.PreisKategorie>jp)    // 4 statt 3 ab 2021
            then jp:=KuSatz.PreisKategorie;
          sh:=Rdms(PaketSatz.VkPreis[jp]);   // Preis 1, 2 oder 3 nehmen, 12.06.2019 zum Sortieren verwenden
          i:=Pos('.',sh); if i>0 then Delete(sh,i,1);
          i:=Pos(',',sh); if i>0 then Delete(sh,i,1);
          i:=99999999-Vali(sh);  // bedingt, dass max. 999999.99 EUR pro Paket berechnet werden dürfen
          sh:=Rights('00000000'+Stri(i),8);  // der niedrigste Preis steht nach dem Sort oben!
          if b // evtl. nicht nehmen
            then
              for i:=1 to 40 do if PaketSatz.NurKunde[i]=KuSatz.Nummer then b:=false;
          if b=false
            then // 15.02.2011 eingeschränkt um Kundennummer, false=ohne Einschränkung
              Stl.Add(Rights('0'+Stri(j),2)+sh+Rights('00000000'+Stri(pn),8));  // 08.06.2019 sh erweitert um Rückwärts-Preis
          end;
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
                      if (PrSatz.PruefAuftrag[ze].Status in [1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
                         or
                         ((PrSatz.PruefAuftrag[ze].Status=0) and NurAuftrag) // zusätzlich ab 2.9.06
                        then
                        if PrSatz.PruefAuftrag[ze].PaNr=PaNr
                        then
                        if (PrSatz.PruefAuftrag[ze].PBDat=0) and (NurAuftrag=false)
                        then NichtOk:=true
                        else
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
      Stl.Free;  // 27.10.2017 hinzugefügt
    end;
    procedure Aufbereiten;
    var i,j,k,mZeile : integer;
        r,r1,r2,sum16,sum19 : real;
        b : boolean;
        st : string;
        hAnSatz : AnalyseType;
    begin
          NeuPiFlag:=true;
          PrSatz.PiDat:=DatumVali(DatumStri(PrSatz.PiDat));
          for i:=1 to MaxPruefAuftrag do
            PrSatz.PruefAuftrag[i].PBDat:=DatumVali(DatumStri(PrSatz.PruefAuftrag[i].PBDat));
          // hier durchsuchen, ob Analysen zum Paket zusammengefasst werden können.
          // Array 1..24/30 mit Paketnummer und Kz für erstmalige Anzeige und wiederholt wg. PB-Nr
          // aufbauen, mit denselben Prüfkriterien wie unten
          // erst kurz vor dem Ausdruck unten ersetzen und anderen Text nehmen
          PaketDurchsuchen; // 26.03.2010 baut Array auf, versucht Paketpreise zu ermitteln

          for mZeile:=1 to MaxPruefAuftrag do
            if PrSatz.PruefAuftrag[mZeile].Art>0
             then
              if (PrSatz.PruefAuftrag[mZeile].Status in [1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
                or
                ((PrSatz.PruefAuftrag[mZeile].Status=0) and NurAuftrag) // zusätzlich ab 2.9.06
                or
                ((PrSatz.PruefAuftrag[mZeile].Status=0) and (RgArt=2))  // zusätzlich ab 26.03.13
               then
                begin
                  if PruefArr[mZeile].PaNr=PaNr
                    then
                  if (PrSatz.PruefAuftrag[mZeile].PBDat=0) and (NurAuftrag=false) and (RgArt<>2)
                    then NichtOk:=true
                    else  // muß mindestens existieren
                      begin
                        if mPA_Used=false
                          then
                            begin
                              if mAuftragType_LaFaktu.Sprache=1
                              then Addzeile(0,// ArtNr
                                            'Intertek-Order-No. '+Stri(PaNr),
                                            0, // Preis
                                            false, // BiodataFlag
                                            false, // PaketFlag
                                            mZeile)
                                            //AddZeile(ArtNr:integer; st:string; Preis:real; BiodataFlag,PaketFlag:boolean; ze:integer);
                              else Addzeile(0,
                                            'Intertek-Auftrag-Nr. '+Stri(PaNr),
                                            0, // Preis
                                            false,// BiodataFlag
                                            false, // PaketFlag
                                            mZeile);
                              mPA_Used:=true;
                              mPI_Used:=false;
                            end;
                        if NeuPiFlag
                          then
                            begin
                              if mPI_Used
                                then st:='<L>'
                                else st:='';
                              Addzeile(0,st,0,false,false,mZeile);
                              if mAuftragType_LaFaktu.Sprache=1
                                then st:='Your Reference: '
                                else st:='Ihre Probe: ';
                              st:=st+Strip(PrSatz.Charge1);
                              sh:=Strip(PrSatz.Charge2);
                              // aufteilen in mehrere Zeilen ...  sonstig.GetArialTextLen
                              // 19.10.2011 auf 60 Zeichen begrenzen und auf 4,0 breite achten
                              st:=Strip(st+' '+sh); sh:='';
                              while (GetArialTextLen(40,0,0,0,st)>4.0) or (Length(st)>60) do
                                begin
                                  k:=0;
                                  for j:=1 to Length(st) do
                                    if Copy(st,j,1)=' '
                                      then
                                        if (GetArialTextLen(40,0,0,0,Copy(st,1,j-1))<=4.0) and
                                           (j<=60)
                                          then k:=j;
                                  if k=0
                                    then  // kein Blank gefunden, Trennung erzwingen
                                      for j:=1 to Length(st) do
                                        if (GetArialTextLen(40,0,0,0,Copy(st,1,j))<=4.0) and
                                           (j<=60)
                                          then k:=j;
                                  Addzeile(0,Strip(Copy(st,1,k)),0,false,false,mZeile);
                                  Delete(st,1,k);
                                end;
                              // 19.10.2011 Ende der Zerteilungsroutine für zu lange Bezeichnungen
                              if Length(sh)>0
                                then
                                  if (GetArialTextLen(40,0,0,0,st+' '+sh)<=4.0)
                                    then st:=st+' '+sh
                                    else begin Addzeile(0,st,0,false,false,mZeile); st:=sh; end;
                              Addzeile(0,st,0,false,false,mZeile);
                              if mAuftragType_LaFaktu.Sprache=1
                                then st:='Our Reference: PI'+GetPiKey(PrSatz.PiDat,PrSatz.PiLfd)+' dated '
                                else st:='Unsere Nr: PI'+GetPiKey(PrSatz.PiDat,PrSatz.PiLfd)+' vom ';
                              Addzeile(0,st+Datumstri(PrSatz.PIDat),0,false,false,mZeile);
                              NeuPiFlag:=false;
                            end;
                        LoadAnalyseart(AnalyseVz.ReadInt(PruefArr[mZeile].Analyseart),AnSatz);
                        BiodataFlag:=false;
                        if AnSatz.Nummer<>PruefArr[mZeile].Analyseart
                          then ErrorStl.Add('Fehler bei Analysenart: gesucht='+Stri(PruefArr[mZeile].Analyseart)+'  gefunden='+Stri(AnSatz.Nummer));
                        // hier prüfen, ob Teil eines Paket und ob 1.Zeile oder Folgezeile
                        // anders darstellen, textlich anders aufbereiten, PB-Nrn aufzählen
                        // zwei Wege daraus machen, a) den neuen, b) den alten unverändert lassen
                      if PaketArr[mZeile].PaketNr<>0
                      then  // Paket verwenden
                       begin
                        if PaketArr[mZeile].lfdNr=1
                        then
                        begin
                        GetPaket(PaketArr[mZeile].PaketNr,PaketSatz);
                        if PaketArr[mZeile].PaketNr<>PaketSatz.Nummer
                          then ErrorStl.Add('Fehler bei Paketen: gesucht='+Stri(PaketArr[mZeile].PaketNr)+'  gefunden='+Stri(PaketSatz.Nummer));
                        j:=1;
                        if (KuSatz.PreisKategorie in [1..4]) and (KuSatz.PreisKategorie>j)  // 4 statt 3 ab 2021
                          then j:=KuSatz.PreisKategorie;
                        r:=PaketSatz.VkPreis[j];  // Preis 1, 2 oder 3 nehmen

                        sum16:=0; sum19:=0;       // 20.06.2020 jetzt Aufteilung nach Zeiträumen vornehmen, Verhältnis bilden
                        j:=0;
                        for i:=1 to MaxPruefAuftrag do
                          if (PaketArr[i].PaketNr=PaketSatz.Nummer) and (PrSatz.PruefAuftrag[i].Art>0)
                            then
                              begin
                                if (PrSatz.PruefAuftrag[i].PBDat>=DatumGeti(1,7,2020)) and
                                   (PrSatz.PruefAuftrag[i].PBDat<=DatumGeti(31,12,2020))
                                  then j:=j or 1
                                  else j:=j or 2;
                              end;
                        if j in [1,2,3]  // 14.07.2020 alle Fälle genau durchrechnen und aufteilen, auch nur-16-Prozent-Zeitraum entdecken
                         then  // es sind beide Steuersätze in diesem Paket abzurechnen, deshalb Aufteilung nach Listenpreis-Verhältnis
                          for i:=1 to MaxPruefAuftrag do
                           if (PaketArr[i].PaketNr=PaketSatz.Nummer) and (PrSatz.PruefAuftrag[i].Art>0)
                            then
                              begin
                                GetAnalyseart(PrSatz.PruefAuftrag[i].Art,hAnSatz);
                                if (PrSatz.PruefAuftrag[i].PBDat>=DatumGeti(1,7,2020)) and
                                   (PrSatz.PruefAuftrag[i].PBDat<=DatumGeti(31,12,2020))
                                  then sum16:=sum16+hAnSatz.VkPreis[1]
                                  else sum19:=sum19+hAnSatz.VkPreis[1];
                              end;

                        Stl:=TStringlist.Create;
                        if KuSatz.Sprache=1
                          then GetStlFromBuffer(PaketSatz.LangtextE,Sizeof(PaketSatz.LangtextE),Stl)
                          else GetStlFromBuffer(PaketSatz.LangtextD,Sizeof(PaketSatz.LangtextD),Stl);
                        //st:=Stl.Text;
                        ArtNr:=PaketSatz.Nummer;
                        for i:=0 to Stl.Count-1-1 do // den letzten nicht mehr
                          begin
                            Addzeile(ArtNr,Stl[i],0,false,true,mZeile);
                            ArtNr:=0;
                          end;
                        st:=Stl[Stl.Count-1];
                        Stl.Free;
                        sh:=Strip(PruefArr[mZeile].KundenAuftrag);
                        if Length(sh)>0
                          then
                            begin
                              if KuSatz.Sprache=1
                                then sh:='Your Order-No. : '+sh
                                else sh:='Ihre Auftragsnummer: '+sh;
                              if (GetArialTextLen(40,0,0,0,st+', '+sh)<=4.0) and
                                 (Length(st+', '+sh)<=60)  // 28.09.2017 Fr.Gamradt
                                then
                                  begin
                                    st:=st+', '+sh;
                                    sh:='';
                                  end;
                            end;
                        r1:=0; if NurAuftrag and (Length(sh)=0) then r1:=r;
                        Addzeile(ArtNr,Strip(st),r1,BiodataFlag,true,mZeile);  // Rest einfügen vom Text, evtl. Preis
                        if Length(sh)>0
                          then
                            begin
                              r1:=0; if NurAuftrag then r1:=r;
                              Addzeile(0,sh,r1,BiodataFlag,true,mZeile);
                            end;
                        if NurAuftrag=false
                        then
                         begin
                          j:=0;
                          for i:=mZeile to MaxPruefAuftrag do
                            if PaketArr[i].PaketNr=PaketSatz.Nummer
                              then j:=i;  // den letzten Eintrag dieses Pakets suchen, nur dieser wird mit dem Endpreis versehen
                          for i:=1 to MaxPruefAuftrag do
                          if PaketArr[i].PaketNr=PaketSatz.Nummer
                            then
                              begin
                                st:=GetPiKey(PrSatz.PruefAuftrag[i].PBDat,PrSatz.PruefAuftrag[i].PbLfd);
                                if KuSatz.Sprache=1
                                  then st:='Analytical Report No.'+st+' dated '+DatumStri(PrSatz.PruefAuftrag[i].PBDat)
                                  else st:='Prüfbericht-Nr. PB'+st+' vom '+DatumStri(PrSatz.PruefAuftrag[i].PBDat);
                                if i=j then r1:=r else r1:=0;   // nur beim letzten Eintrag den Preis
                                if (sum16>0) and (sum19>0) and (r1<>0) and (mAuftragType_LaFaktu.MwstKz>0)
                                  then   // diesen Punkt nur in Sonderfällen: beide Steuersätze und Preisberechnung
                                    begin
                                      PaketMwst16:=true;
                                      Addzeile(0,st,0,BiodataFlag,true,mZeile);  // Rest einfügen ohne Preis
                                      r2:=sum16/(sum16+sum19);   // Verhältnis von 16% zu 19% über Listenpreis ermittelt
                                      r2:=Round(r1*r2);
                                      Addzeile(0,'Leistungen mit Steuersatz 16%',r2,BiodataFlag,true,mZeile);  // Rest einfügen und Preis
                                      PaketMwst16:=false;
                                      r2:=Round(r1-r2);
                                      Addzeile(0,'Leistungen mit Steuersatz 19%',r2,BiodataFlag,true,mZeile);  // Rest einfügen und Preis
                                    end
                                  else
                                if (sum16>0) and (r1<>0) and (mAuftragType_LaFaktu.MwstKz>0)  // nur Spezialfall mit 16% MWSt und Berechnung
                                  then
                                    begin
                                      PaketMwst16:=true;
                                      Addzeile(0,st,r1,BiodataFlag,true,mZeile);  // Rest einfügen und Preis
                                    end
                                  else   // alle übrigen Fälle laufen hier rüber
                                    begin
                                      PaketMwst16:=false;
                                      Addzeile(0,st,r1,BiodataFlag,true,mZeile);  // Rest einfügen und Preis
                                    end;
                              end;
                         end;
                         mNetto64:=mNetto64+Val64(Rdm(r)); // der Nettopreis wird hier eingerechnet
                        end; // nur bei lfd=1 anzeigen, nicht die Folgepunkte
                       end  // Paketpreis verwendet
                      else  // kein Paketpreis verwendet
                       begin
                        b:=false;
                        for j:=1 to AnSatz.AnzahlWerte do
                          if PruefArr[mZeile].Messwert[j].FixListItem>0 then begin b:=true; break; end;
                        j:=1;
                        if (KuSatz.PreisKategorie in [1..4]) and (KuSatz.PreisKategorie>j)  // 4 statt 3 ab 2021
                          then j:=KuSatz.PreisKategorie;
                        //if b // Schwermetalle usw    bis 25.02.2021
                        if b and (j=3) // 25.02.2021 Schwermetalle und Mineralien usw, nur von 3 wegnehmen und auf 1 setzen, sonst die Kategorie lassen
                          then j:=1;      // grundsätzlich hier den ersten Preis nehmen. wg. Max s.u.
                        r:=AnSatz.VkPreis[j];  // Preis 1, 2 oder 3 nehmen, 4 ab 2021 möglich
                        r:=r+SucheMetallpreis(AnSatz,PruefArr[mZeile]); // 25.07.2015 incl. Paketsuche

                        if b // eigentlich nur bei Mineralien
                             // hier Kennzeichen für nach-oben-begrenzen-auf-VK3 einbauen
                          then
                            if AnSatz.VkPreis[3]>AnSatz.VkPreis[1]  // Obergrenze vorhanden
                              then
                                if r>AnSatz.VkPreis[3]  // falls Obergrenze überschritten, dann begrenzen
                                  then
                                    begin
                                      r:=AnSatz.VkPreis[3]; // 27.05.09 begrenzt
                                    end;
                        if Round(r)=0   // 12.08.2020 eine Zeile tiefer gesetzt, jetzt Prüfung incl. Metallpreis
                          then InfoStl.Add('PI'+GetPiKey(PrSatz.PiDat,PrSatz.PiLfd)+' -- Möglicher Fehler bei Analyseart Nr. '+Stri(AnSatz.Nummer)+' : Preis-Nr.'+Stri(j)+' ist Null!');
                        if KuSatz.Sprache=1
                          then st:=AnSatz.LangtextE
                          else st:=AnSatz.LangtextD;
                        ArtNr:=AnSatz.Nummer;
                        st:=Strip(st);
                        while GetArialTextLen(40,0,0,0,st)>4.0 do
                          begin
                            k:=0;
                            for j:=1 to Length(st) do
                              if Copy(st,j,1)=' '
                                then
                                  if GetArialTextLen(40,0,0,0,Copy(st,1,j-1))<=4.0
                                    then k:=j;
                            if k=0
                              then  // kein Blank gefunden, Trennung erzwingen
                                for j:=1 to Length(st) do
                                  if GetArialTextLen(40,0,0,0,Copy(st,1,j))<=4.0
                                    then k:=j;
                            Addzeile(ArtNr,Strip(Copy(st,1,k)),0,false,false,mZeile);
                            ArtNr:=0;
                            Delete(st,1,k);
                          end;

                        sh:=Strip(PruefArr[mZeile].KundenAuftrag);
                        if Length(sh)>0
                          then
                            begin
                              if KuSatz.Sprache=1
                                then sh:='Your Order-No. : '+sh
                                else sh:='Ihre Auftragsnummer: '+sh;
                              if (GetArialTextLen(40,0,0,0,st+', '+sh)<=4.0) and
                                 (Length(st+', '+sh)<=60)  // 28.09.2017 Fr.Gamradt
                                then
                                  begin
                                    st:=st+', '+sh;
                                    sh:='';
                                  end;
                            end;
                        r1:=0; if NurAuftrag and (Length(sh)=0) then r1:=r;
                        Addzeile(ArtNr,Strip(st),r1,BiodataFlag,false,mZeile);  // Rest einfügen vom Text, evtl. Preis
                        if Length(sh)>0
                          then
                            begin
                              r1:=0; if NurAuftrag then r1:=r;
                              Addzeile(0,sh,r1,BiodataFlag,false,mZeile);
                            end;

                        st:='';  // 29.11.2012 Fixliste-Texte auch anzeigen
                        for j:=1 to AnSatz.AnzahlWerte do
                          if (PruefArr[mZeile].Messwert[j].FixListItem>0) and
                             (AnSatz.Teil[j].FixListeNr>0)
                            then
                              begin
                                sh:=Metalltext(AnSatz.Teil[j].FixListeNr,PruefArr[mZeile].Messwert[j].FixListItem);
                                if Length(sh)>0   // 04.12.2012 nicht bei unterdrückten Texten
                                 then
                                  begin
                                    if Length(st)>0 then st:=st+', ';
                                    st:=st+sh;
                                  end;
                              end;
                        if Length(st)>0
                         then
                          begin
                           if KuSatz.Sprache = 1
                             then Addzeile(0,'with following parameter(s)',0,false,false,mZeile)
                             else Addzeile(0,'mit folgenden Parameter(n)',0,false,false,mZeile);

                           while GetArialTextLen(40,0,0,0,st)>4.0 do
                            begin
                             k:=0;
                             for j:=1 to Length(st) do
                              if Copy(st,j,1)=' '
                                then
                                  if GetArialTextLen(40,0,0,0,Copy(st,1,j-1))<=4.0
                                    then k:=j;
                             if k=0
                              then  // kein Blank gefunden, Trennung erzwingen
                                for j:=1 to Length(st) do
                                  if GetArialTextLen(40,0,0,0,Copy(st,1,j))<=4.0
                                    then k:=j;
                             Addzeile(0,Strip(Copy(st,1,k)),0,false,false,mZeile);
                             Delete(st,1,k);
                            end;
                           if Length(st)>0
                             then Addzeile(0,st,0,false,false,mZeile);
                           st:='';
                          end;    // Ende Fixliste Texte anzeigen 29.11.2012


                        if NurAuftrag=false
                        then
                         begin
                          st:=GetPiKey(PrSatz.PruefAuftrag[mZeile].PBDat,PrSatz.PruefAuftrag[mZeile].PbLfd);
                          if KuSatz.Sprache=1
                           then st:='Analytical Report No.'+st+' dated '+DatumStri(PrSatz.PruefAuftrag[mZeile].PBDat)
                           else st:='Prüfbericht-Nr. PB'+st+' vom '+DatumStri(PrSatz.PruefAuftrag[mZeile].PBDat);
                          if PrSatz.PruefAuftrag[mZeile].PBDat=0 then st:=''; // ohne Text
                          Addzeile(0,st,r,BiodataFlag,false,mZeile);  // Rest einfügen und Preis
                         end;
                        //Addzeile(0,'',0);  // Leerzeile  nicht notwendig, automatisch beim nä.Posten
                        mNetto64:=mNetto64+Val64(Rdm(r));
                       end;  // kein Paketpreis verwendet
                        mPI_Used:=true;
                        if mAuftragType_LaFaktu.LeistVonDat=0 then mAuftragType_LaFaktu.LeistVonDat:=PrSatz.PIDat;
                        if PrSatz.PIDat<mAuftragType_LaFaktu.LeistVonDat then mAuftragType_LaFaktu.LeistVonDat:=PrSatz.PIDat;
                        if mAuftragType_LaFaktu.LeistBisDat=0 then mAuftragType_LaFaktu.LeistBisDat:=PrSatz.PIDat;
                        if mAuftragType_LaFaktu.LeistBisDat<PrSatz.PIDat then mAuftragType_LaFaktu.LeistBisDat:=PrSatz.PIDat;
                        if mAuftragType_LaFaktu.LeistBisDat<PrSatz.PruefAuftrag[mZeile].PBDat then mAuftragType_LaFaktu.LeistBisDat:=PrSatz.PruefAuftrag[mZeile].PBDat;
                      end;
                end;

    end;
    function PaEnthalten (nr:integer; Archiv:boolean) : boolean;
    var i : integer;
    begin
      Result:=false;
      if Archiv
        then LoadArProbe(nr,PrSatz)
        else LoadProbe(nr,PrSatz);
      for i:=1 to MaxPruefAuftrag do
        if PrSatz.PruefAuftrag[i].PaNr=PaNr then begin Result:=true; break; end;
    end;
//    procedure Vereinbarungen1Click(Sender: TObject);
//    var Stl : TStringlist;
//        Memo : TMemotext;
//    begin
//      Application.CreateForm(TMemotext,Memo);
//      Memo.InfoLabel.Caption:='Folgende Vereinbarungen bestehen mit diesem Kunden:';
//      Memo.Caption:='Vereinbarungen';
//      Memo.TextFeld.Color:=TColor($00E000);  // etwa clLime
//      Stl:=TStringlist.Create;
//      GetStlFromBuffer(KuSatz.FaktuNotizen2,Sizeof(KuSatz.FaktuNotizen2),Stl);
//      Memo.Textfeld.Lines.Clear;
//      Memo.Textfeld.Lines.AddStrings(Stl);
//      Stl.Free;
//      Memo.Init;  // muss später selbst geschlossen werden
//      MerkVereinbarungHwnd:=Memo.Handle;
//      self.BringToFront; // das aktuelle Fenster bleibt aktiv!
//    end;
begin
  if CheckZugriffT(234)=false then exit;
//  NurAuftrag:= Sender=Auftragsbestaetigung1;
  NurAuftrag:= false;
  RgArt:=1;
//  if Sender=NeueProformaRechnung1 then RgArt:=2;
//  if Sender=Auftragsbestaetigung1 then RgArt:=3;

  new(PruefArr);
  try
    st:='Neue PA-Rechnung';
    if NurAuftrag
    then st:='Neue Auftragsbestätigung';

    if RgArt=2
    then st:='Neue Proforma-Rechnung';

    st:=Strip(InputBox(st,'PA-Nummer eingeben:',''));

    if Length(st)=0
    then exit;

    PaNr:=Vali(st);

    if PaNr=0
    then exit;

    nr:=FaktuVz.ReadInt(PaNr);
    //trace('suche PaNr='+stri(PaNr)+'  sn='+Stri(nr)+'  Anz='+Stri(FaktuVz.Anzahl));
    if nr=0
      then
        begin
          ZurInfo('Die PA-Nummer '+Stri(PaNr)+' ist nicht vorhanden.');
          exit;
        end;
    fSeek(fFaktu,nr);
    fRead(fFaktu,FaktuSatz);
    if (FaktuSatz.RechNr<>0) and (NurAuftrag=false)
      then
        begin
          WinClr('PA-Nr. '+Stri(PaNr));
          WinSet('Die PA-Nr. '+Stri(PaNr)+' wurde am '+DatumStri(FaktuSatz.FaktuDat)+' mit Rg-Nr. '+Stri(FaktuSatz.RechNr)+' fakturiert.');
          WinSet('Soll der Datensatz nochmals fakturiert werden ?');
          WinShowIcon(3,3,control);
          if control<>0
            then exit;
        end;
    pn:=FaktuSatz.KuNr;
    i:= KundenNrVz.ReadInt(pn);
    if i=0 then begin ZurInfo('Die Kundennummer '+Stri(pn)+' ist nicht ok.'); exit; end;
    LoadKunde(i,KuSatz);
    // hier falls nötig popup-Fenster
    if KuSatz.Nummer>0
      then
        begin
          Stl:=TStringlist.Create;
          GetStlFromBuffer(KuSatz.FaktuNotizen2,Sizeof(KuSatz.FaktuNotizen2),Stl);
          b:=Stl.Count>0;
          Stl.Free;
  //        if b then Vereinbarungen1Click(nil);
        end;

    PaDats:=GetPiKey(FaktuSatz.PiDat,0);
    PaDats:=Copy(PaDats,1,6); // nur das Datum behalten, zur Prüfung gegen PI-Datum

    //Show;
  //  ActJob(NetJobNr,self);
    ms:=TMemorystream.Create;

    Clear(mAuftragType_LaFaktu,Sizeof(mAuftragType_LaFaktu));
    mAuftragType_LaFaktu.Nummer:=0;   // noch, erst vorm Speichern festlegen!
    mAuftragType_LaFaktu.Aenderungsdat:=Now;
    mAuftragType_LaFaktu.BestellDat:=DatumVali(Datum);
    mAuftragType_LaFaktu.FibuFertig:=1;
    mAuftragType_LaFaktu.Erledigt:=0;
    mAuftragType_LaFaktu.RechDat:=DatumVali(Datum);
    mAuftragType_LaFaktu.KuNummer:=Pn;
    GetKunde(Pn,KuSatz);
    st:=Strip(Copy(KuSatz.KKuerzel,1,13))+' PA'+Stri(PaNr);
    SetStr(st,mAuftragType_LaFaktu.Kuerzel,Sizeof(mAuftragType_LaFaktu.Kuerzel));
    mAuftragType_LaFaktu.KuName1:=KuSatz.Firma;
    SetStr(KuSatz.Zusatz1,mAuftragType_LaFaktu.KuName2,Sizeof(mAuftragType_LaFaktu.KuName2));
    mAuftragType_LaFaktu.KuName3:=KuSatz.Zusatz2;  // zusätzlich ab 06.09.06
    SetStr(KuSatz.KStrasse,mAuftragType_LaFaktu.KuStrasse,Sizeof(mAuftragType_LaFaktu.KuStrasse));
    SetStr(Strip(Strip(KuSatz.Plz)+' '+Strip(KuSatz.Ort)),mAuftragType_LaFaktu.KuOrt,Sizeof(mAuftragType_LaFaktu.KuOrt));
    SetStr(KuSatz.Telefon,mAuftragType_LaFaktu.KuTelefon,Sizeof(mAuftragType_LaFaktu.KuTelefon));
    //Data.KuLand:=LandausLandKz(KuSatz.LandKz,true);
    SetStr(LandausLandKz(KuSatz.LandKz,KuSatz.Sprache=0),mAuftragType_LaFaktu.KuLand,Sizeof(mAuftragType_LaFaktu.KuLand));
    if Length(Strip(KuSatz.Rechnungadresse.Firma))>0
      then
        begin
          mAuftragType_LaFaktu.KuName1:=KuSatz.Rechnungadresse.Firma;
          SetStr(KuSatz.Rechnungadresse.Zusatz,mAuftragType_LaFaktu.KuName2,Sizeof(mAuftragType_LaFaktu.KuName2));
          SetStr(KuSatz.Rechnungadresse.Strasse,mAuftragType_LaFaktu.KuStrasse,Sizeof(mAuftragType_LaFaktu.KuStrasse));
          SetStr(Strip(Strip(KuSatz.Rechnungadresse.Plz)+' '+Strip(KuSatz.Rechnungadresse.Ort)),mAuftragType_LaFaktu.KuOrt,Sizeof(mAuftragType_LaFaktu.KuOrt));
          mAuftragType_LaFaktu.KuLand:=KuSatz.RgLand; // ist eigentlich zu kurz
        end;

    mAuftragType_LaFaktu.UmstId:=KuSatz.UmstId;
    mAuftragType_LaFaktu.MwstKz:=KuSatz.MwstKz;
    mAuftragType_LaFaktu.Sprache:=KuSatz.Sprache;
    mAuftragType_LaFaktu.SkontoTage:=KuSatz.SkontoTage;
    mAuftragType_LaFaktu.SkontoProzent:=KuSatz.SkontoProzent;
    mAuftragType_LaFaktu.NettoTage:=KuSatz.NettoTage;
    mAuftragType_LaFaktu.UsdEurKurs_:=0;
  //  if KuSatz.RechnungUSD=1
  //    then Data.UsdEurKurs_:=calls.GiveWaehrungKurs(Data.RechDat); // 15.03.2018 neues Kennzeichen belegt den Kurs
    if KuSatz.KeineGedruckteRg then mAuftragType_LaFaktu.KeinePapierRg:=1;  // 21.01.2021 mit Anzeige
    Blank(mAuftragType_LaFaktu.RechnungNummer,Sizeof(mAuftragType_LaFaktu.RechnungNummer));
    Stl:=TStringlist.Create;
    Stl.Add('<Z> <R>');
    SetStlToBuffer(mAuftragType_LaFaktu.Fusstext,Sizeof(mAuftragType_LaFaktu.Fusstext),Stl);
    Stl.Free;

    ms.Position:=0;

    mNetto64:=0;
    PaAnz:=0;
    repeat
      NichtOk:=false;
      mPA_Used:=false;
      st:='';
      ErrorStl:=TStringlist.Create;
      InfoStl:=TStringlist.Create;
      hs:=TMemorystream.Create;
      ky:=calls.GetProbenKey(mAuftragType_LaFaktu.KuNummer,FaktuSatz.PiDat,0);
      ProbenVz.GetTeilSatznrListe(ky,14,hs); // holt Liste der Sätze
      if panr<0 then hs.Size:=0;
      for hn:=0 to (hs.Size div 4)-1 do
        begin
          hs.Position:=hn*4;
          hs.Read(nr,4);
          LoadProbe(nr,PrSatz);
          if PrSatz.PIDat<>FaktuSatz.PiDat
            then ErrorStl.Add('Fehler bei Proben: gesucht wird PI-Datum '+DatumStri(FaktuSatz.PiDat)+', gefunden wurde PI'+GetPikey(PrSatz.PIDat,PrSatz.PILfd));
          //trace(Strip(PrSatz.Charge1)+' PANR='+Stri(PrSatz.Pruefauftrag[1].panr));
          for i:=1 to MaxPruefAuftrag do
            if PrSatz.PruefAuftrag[i].Art>0
             then
               if (PrSatz.PruefAuftrag[i].PaNr=PaNr)
                then
                  if (PrSatz.PruefAuftrag[i].Status in [1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
                     or
                     ((PrSatz.PruefAuftrag[i].Status=0) and NurAuftrag) // zusätzlich ab 2.9.06
                     or
                     ((PrSatz.PruefAuftrag[i].Status=0) and (RgArt=2))  // zusätzlich ab 26.03.2013
                    then
                      begin
                        if (PrSatz.PruefAuftrag[i].PBDat=0) and (NurAuftrag=false) and (RgArt<>2)
                          then begin NichtOk:=true; st:=GetPiKey(PrSatz.PiDat,PrSatz.PiLfd); break; end
                          else mPA_Used:=true;
                      end;
          if NichtOk
            then break; //found:=false;
        end;

      OpenArchiv(GetMjAusDat(FaktuSatz.PiDat));
      ky:=calls.GetProbenKey(mAuftragType_LaFaktu.KuNummer,FaktuSatz.PiDat,0);
      ArProbenVz.GetTeilSatznrListe(ky,14,hs); // holt Liste der Sätze
      if (panr<0) or NichtOk then hs.Size:=0;
      for hn:=0 to (hs.Size div 4)-1 do
        begin
          hs.Position:=hn*4;
          hs.Read(nr,4);
          LoadArProbe(nr,PrSatz);
          if PrSatz.PIDat<>FaktuSatz.PiDat
            then ErrorStl.Add('Fehler bei Archiv-Proben: gesucht wird PI-Datum '+DatumStri(FaktuSatz.PiDat)+', gefunden wurde PI'+GetPikey(PrSatz.PIDat,PrSatz.PILfd));
          for i:=1 to MaxPruefAuftrag do
            if PrSatz.PruefAuftrag[i].Art>0
             then
               if (PrSatz.PruefAuftrag[i].PaNr=PaNr)
                then
                  if (PrSatz.PruefAuftrag[i].Status in [1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
                     or
                     ((PrSatz.PruefAuftrag[i].Status=0) and NurAuftrag) // zusätzlich ab 2.9.06
                    then
                      begin
                        if (PrSatz.PruefAuftrag[i].Status in [2]) and (PrSatz.PruefAuftrag[i].PBDat=0)
                          then InfoStl.Add('Fehler in der PI'+GetPikey(PrSatz.PIDat,PrSatz.PILfd)+' : Zeile '+Stri(i)+' sollte ein PB-Datum enthalten.');
                        if (PrSatz.PruefAuftrag[i].PBDat=0) and (NurAuftrag=false) and (RgArt<>2)
                          then begin NichtOk:=true; st:=GetPiKey(PrSatz.PiDat,PrSatz.PiLfd); break; end
                          else mPA_Used:=true;
                      end;
          if NichtOk then break;
        end;

      if NichtOk
        then ZurInfo('Für die Probe PI'+st+' ist noch kein Prüfbericht erstellt worden.')
        else
      if mPA_Used=false
        then
          begin
            ZurInfo('Die PA-Nr. '+Stri(PaNr)+' wurde bislang nicht verwendet.');
            NichtOk:=true;
          end;
      mPA_Used:=false;
      mPI_Used:=false;

      PiStl:=TStringlist.Create;
      ProbenVz.FirstStr(ky,nr,found);
      if panr<0 then found:=false;
      if NichtOk then found:=false;     // nicht erlaubt, nicht vollständig

      while found do
        begin
          if Vali(Copy(ky,1,8))=mAuftragType_LaFaktu.KuNummer
            then
              if Copy(ky,9,6)=PaDats   // nur die Proben mit diesem PI-Datum prüfen (Wunsch, evtl. anders?)
              then
              if PaEnthalten(nr,false)
                then PiStl.Add(Copy(ky,9,10)+'0'+Stri(nr)); // PI(10stell)+0(lfd)+Satznr
          ProbenVz.NextStr(ky,nr,found);
        end;
      ArProbenVz.FirstStr(ky,nr,found);
      if panr<0 then found:=false;
      if NichtOk then found:=false;     // nicht erlaubt, nicht vollständig
      while found do
        begin
          if Vali(Copy(ky,1,8))=mAuftragType_LaFaktu.KuNummer
            then
              if Copy(ky,9,6)=PaDats   // nur die Proben mit diesem PI-Datum prüfen (Wunsch, evtl. anders?)
              then
              if PaEnthalten(nr,true)
                then PiStl.Add(Copy(ky,9,10)+'1'+Stri(nr)); // PI(10stell)+0(lfd)+Satznr
          ArProbenVz.NextStr(ky,nr,found);
        end;

      PiStl.Sort;  // 24.06.2011 nach PI-Nummern sortieren, übersichtlicher auf der Rechnung
      for pk:=0 to PiStl.Count-1 do
        begin
          nr:=Vali(Copy(PiStl[pk],12,255));
           // LoadProbeUndPruefArr(sn:integer; var Satz : ProbenType; var PruefArr:PPruefArrayType);
          if Copy(PiStl[pk],11,1)='0'
            then LoadProbeUndPruefArr(nr,PrSatz,PruefArr)
            else LoadArProbeUndPruefArr(nr,PrSatz,PruefArr);
          // 25.04.2019 weitere Abprüfungen, Vz und Daten gegenchecken
          b1:=true;
          EStl:=TStringlist.Create;
          if RgArt=1  // nur beim echten Rechnungschreiben, nicht bei Auftragsbestätigung oder Proformarechnungen
           then
           for i:=1 to MaxPruefAuftrag do
            if (PrSatz.PruefAuftrag[i].Art>0)
              then
                if PrSatz.PruefAuftrag[i].PaNr=PaNr
                  then
                    begin
                      e1:=EStl.Count;
                      if (PrSatz.PIDat<>PruefArr[i].PiDat)
                        then EStl.Add('Proben-PI-Datum ist '+DatumStri(PrSatz.PIDat)+', Prüfauftrag-PI-Datum ist '+DatumStri(PruefArr[i].PiDat));
                      if (PrSatz.PILfd<>PruefArr[i].PiLfd)
                        then EStl.Add('Proben-PI-Lfd ist '+Stri(PrSatz.PiLfd)+', Prüfauftrag-PI-Lfd ist '+Stri(PruefArr[i].PiLfd));
                      if (PruefArr[i].PbDat=0) or (PruefArr[i].PbLfd=0)
                        then EStl.Add('Prüfauftrag-PB-Datum ist '+DatumStri(PruefArr[i].PbDat)+', Prüfauftrag-PB-Lfd ist '+Stri(PruefArr[i].PbLfd));
                      if (PruefArr[i].PaNr<>PaNr)
                        then EStl.Add('Prüfauftrag-PA-Nummer ist '+Stri(PruefArr[i].PaNr)+', abgerufene PA-Nummer ist '+Stri(PaNr));
                      if (PruefArr[i].Analyseart<>PrSatz.PruefAuftrag[i].Art)
                        then EStl.Add('Prüfauftrag-Analyseart ist '+Stri(PruefArr[i].Analyseart)+', Proben-Analyseart ist '+Stri(PrSatz.PruefAuftrag[i].Art));
                      {if (PrSatz.Gesamtergebnis=0)    raus, ist an dieser Stelle unwichtig lt. M.Schumacher
                        then EStl.Add('Proben-Gesamtergebnis ist '+Stri(PrSatz.Gesamtergebnis)); }
                      if (PruefArr[i].GesamtErgebnis=0)
                        then EStl.Add('Prüfauftrag-Gesamtergebnis ist '+Stri(PruefArr[i].GesamtErgebnis));
                      if (PruefArr[i].ULfd<>i)
                        then EStl.Add('bearbeitete Zeile ist '+Stri(i)+', Prüfauftrag-Zeile ist '+Stri(PruefArr[i].ULfd));
                      if EStl.Count>e1 then EStl.Add('in Zeile '+Stri(i)+', LabCode '+Stri(PrSatz.PruefAuftrag[i].Art));

                      {if (PrSatz.PIDat<>PruefArr[i].PiDat) or (PrSatz.PILfd<>PruefArr[i].PiLfd) or
                         (PruefArr[i].PbDat=0) or (PruefArr[i].PbLfd=0) or
                         (PruefArr[i].PaNr<>PaNr) or (PruefArr[i].Analyseart<>PrSatz.PruefAuftrag[i].Art) or
                         (PrSatz.Gesamtergebnis=0) or (PruefArr[i].GesamtErgebnis=0) or
                         (PruefArr[i].ULfd<>i)
                        then b1:=false;  // einen Fehler gefunden
                      }
                    end;

          for i:=0 to ErrorStl.Count-1 do  // 20.06.2020 zusätzliche Prüfungen noch anfügen
            EStl.Add(ErrorStl[i]);
          if EStl.Count>0 // b1=false // 25.04.2019 diesen defekten Posten nicht übernehmen und sichtbar anmeckern
            then
              begin
                WinClr('Rechnung kann nicht erstellt werden');
                WinSet('Die PI-Nummer '+GetPiKey(PrSatz.PIDat,PrSatz.PILfd)+' ist defekt und wird nicht einbezogen!');
                WinSet('Folgende(r) Fehler wurde(n) erkannt:');
                for i:=0 to EStl.Count-1 do WinSet(EStl[i]);
                WinSet('Reorganisieren oder reparieren!');
                WinShowIcon(0,2,i);
              end
            else
              begin
                i:=0;
                if InfoStl.Count>0
                  then
                    begin
                      WinClr('Rechnung muss nochmals überprüft werden');
                      WinSet('Die PI-Nummer '+GetPiKey(PrSatz.PIDat,PrSatz.PILfd)+' könnte defekt sein, bitte prüfen!');
                      WinSet('Folgende Fehler oder Hinweise wurden erkannt:');
                      for i:=0 to InfoStl.Count-1 do WinSet(InfoStl[i]);
                      WinSet('Soll diese PI dennoch eingerechnet werden ?');
                      WinShowIcon(3,3,i); // kommt evtl. mit i=0 =ja raus
                      InfoStl.Clear;
                    end;
                if i=0
                  then Aufbereiten;
              end;
          EStl.Free;
        end;
      PiStl.Free;
      if InfoStl.Count>0
       then
        begin
          WinClr('Infos zur Rechnungserstellung');
          WinSet('Bei der Erstellung der Rechnung sind Hinweise aufgetreten:');
          for i:=0 to InfoStl.Count-1 do
            WinSet(InfoStl[i]);
          WinShowIcon(0,1,controL);
        end;
      ErrorStl.Free;
      InfoStl.Free;

      if mPA_Used
        then
          begin
            if NichtOk
              then ZurInfo('Die PA-Nr. '+Stri(PaNr)+' enthält Prüfaufträge, die noch nicht fertig sind.');
            Addzeile(0,'<L>',0,false,false,ze);
            PaAnz:=PaAnz+1;
            case PaAnz of
             1..20 : mAuftragType_LaFaktu.PaList1[PaAnz]:=PaNr;
             21..30: mAuftragType_LaFaktu.PaList2[PaAnz]:=PaNr;   // 16.03.2015 erweitert
            end;
            if PaAnz>1
              then
                begin
                  st:=Strip(mAuftragType_LaFaktu.Kuerzel)+','+Stri(PaNr);
                  SetStr(st,mAuftragType_LaFaktu.Kuerzel,Sizeof(mAuftragType_LaFaktu.Kuerzel)); // solange es passt...
                end;
          end;
      if PaAnz<30
        then
          begin
            st:=Strip(InputBox('Weitere PA-Nummer','Weitere PA-Nummer eingeben:',''));
            PaNr:=Vali(st);
          end
        else
          begin
            ZurInfo('Es wurden 30 PA-Nummern verarbeitet. Weiteres bitte in einer neuen Rechnung eingeben.');
            PaNr:=0;
          end;
      if PaNr>0
        then
          begin
            k:=0;
            for i:=1 to PaAnz do if GetPaNrAusPaList(i,mAuftragType_LaFaktu)=PaNr then k:=i;
            if k>0
              then
                begin
                  ZurInfo('Die PA-Nr. '+Stri(PaNr)+' wurde bereits an der '+Stri(k)+'. Stelle eingegeben.');
                  PaNr:=-1;
                end;
          end;
      if PaNr>0
        then
          begin
            nr:=FaktuVz.ReadInt(PaNr);
            if nr=0
              then
                begin
                  ZurInfo('Die PA-Nummer '+Stri(PaNr)+' ist nicht vorhanden.');
                  PaNr:=-1;
                end
              else
                begin
                  fSeek(fFaktu,nr);
                  fRead(fFaktu,FaktuSatz);
                  PaDats:=GetPiKey(FaktuSatz.PiDat,0);
                  PaDats:=Copy(PaDats,1,6); // nur das Datum behalten, zur Prüfung gegen PI-Datum
                  if FaktuSatz.RechNr<>0
                    then
                      begin
                        //ZurInfo('Die PA-Nr. '+Stri(PaNr)+' wurde am '+DatumStri(FaktuSatz.FaktuDat)+
                        //        ' mit der Rg-Nr. '+Stri(FaktuSatz.RechNr)+' fakturiert.');
                        WinClr('PA-Nr. '+Stri(PaNr));
                        WinSet('Die PA-Nr. '+Stri(PaNr)+' wurde am '+DatumStri(FaktuSatz.FaktuDat)+
                               ' mit Rg-Nr. '+Stri(FaktuSatz.RechNr)+' fakturiert.');
                        WinSet('Soll der Datensatz nochmals fakturiert werden ?');
                        WinShowIcon(3,3,control);
                        if control<>0
                          then PaNr:=-1;
                      end;
                  if FaktuSatz.KuNr<>mAuftragType_LaFaktu.KuNummer
                    then
                      begin
                        ZurInfo('Die PA-Nr. '+Stri(PaNr)+' gehört nicht zu diesem Kunden.');
                        PaNr:=-1;
                      end;
                end;
          end;
    until PaNr=0;

    if KuSatz.MwstKz=1
      then i:=1
      else i:=0;
    if i=0
      then
        begin
          mBrutto64:=mNetto64;
        end
      else
        begin
          try
            mBrutto64:=Val64(Rdm(mNetto64/100*(100+Fix.FixData.MwStSatz[i])/100));
          except
            mBrutto64:=0;
          end;
          mAuftragType_LaFaktu.RechnungMwstSatz[i]:=Fix.FixData.MwStSatz[i]/100;
        end;
    mAuftragType_LaFaktu.RechnungNetto[i]:=mNetto64;
    mAuftragType_LaFaktu.RechnungBrutto[i]:=mBrutto64;
    mAuftragType_LaFaktu.RechnungMwst[i]:=mBrutto64-mNetto64;
    mAuftragType_LaFaktu.Endbetrag:=mBrutto64;
    ms.Position:=0;

    if PaAnz=0
      then
        begin
  //        if MerkVereinbarungHwnd<>0  // 21.05.2011 erweitert um popup-Fenster
  //          then
  //            begin
  //              PostMessage(MerkVereinbarungHwnd,WM_USER+1,11,0);
  //              MerkVereinbarungHwnd:=0;
  //              Application.ProcessMessages;
  //            end;
          ZurInfo('Es wurde keine PA-Nummer verwendet. Es wird keine Rechnung angelegt.')
        end
      else
        begin
          NeuNr:=PcNr;
//          case RgArt of
//           1 : begin
//                 OpenJahr(RgArt,0,fAuftrag,AuftragNrVz);   // im Jahre 0 = Entwürfe
//                 fn:=NormDirVz+'LAFAKTU\R'+Stri(0)+'\R'+Stri(NeuNr)+'.DES';
//               end;
//           2 : begin
//                 fn:=NormDirVz+'LAFAKTU\R'+Stri(0)+'\P'+Stri(NeuNr)+'.DES';
//                 OpenJahr(RgArt,0,fAuftrag,AuftragNrVz);
//               end;
//           3 : begin
//                 OpenJahr(RgArt,0,fAuftrag,AuftragNrVz);   // im Jahre 0 = Entwürfe
//                 fn:=NormDirVz+'LAFAKTU\R'+Stri(0)+'\A'+Stri(NeuNr)+'.DES';
//               end;
//          end;
//          sn:=AuftragNrVz.ReadInt(NeuNr);
//          if sn=0
//            then InsertIntegerSatz(fAuftrag,NeuNr,sn);
//          mAuftragType_LaFaktu.Nummer:=0;     // zunächst auf Null stehen lassen
//          mAuftragType_LaFaktu.RechGut:='R';
//          st:='****';
//          case RgArt of
//           1 : ;
//           2 : begin   // Proformarechnung
//                 mAuftragType_LaFaktu.RechGut:='P';
//                 st:='';
//                 for i:=1 to PaAnz do st:=st+Stri(GetPaNrAusPaList(i,mAuftragType_LaFaktu))+' ';
//               end;
//           3 : begin   // Auftragsbestätigung
//                 mAuftragType_LaFaktu.RechGut:='A';
//                 st:='';
//                 for i:=1 to PaAnz do st:=st+Stri(GetPaNrAusPaList(i,mAuftragType_LaFaktu))+' ';
//               end;
//          end;
//          SetStr(st,mAuftragType_LaFaktu.RechnungNummer,Sizeof(mAuftragType_LaFaktu.RechnungNummer));
//          mAuftragType_LaFaktu.RechDat:=DatumVali(Datum);
//          mAuftragType_LaFaktu.Aenderungsdat:=Now;
//          fSeek(fAuftrag,sn);
//          fWrite(fAuftrag,mAuftragType_LaFaktu);
//          ms.Position:=0;
//          ms.SaveToFile(fn);
//          AuftragNrVz.InsertInt(NeuNr,sn);
//          CloseJahr(0,fAuftrag,AuftragNrVz);
          // nun zur Eingabe gehen
  //        SatzEingabe(0,RgArt);
          //ErneutAnzeigen:=true;
          // 29.09.2011 beschleunigen: statt komplett neuer Anzeige jetzt nur einen Posten nachtragen
  //        n1:=TreeView.Items.GetFirstNode;
  //        if n1<>nil
  //          then n1:=n1.getFirstChild;
  //        case AnzeigeArt of
  //         0,1,2 : begin
  //               while (n1<>nil) and (n1.Data<>Ptr(-1)) do n1:=n1.getNextSibling;
  //               if n1<>nil
  //                 then
  //                   begin
  //                     st:='vorläufig: '+Strip(Data.Kuerzel);
  //                     TreeView.Items.AddChildObjectFirst(n1,st,Ptr(sn));
  //                     n1.Expand(false);
  //                   end;
  //             end;

  //        end;
        end;
    ms.Free;
  finally
    Dispose(PruefArr);
  end;
end;

function TLafaktuManager.GetMemDataKopf: TDataset;
begin
  result := fLafaktuMemData.mtFakturKopf;
end;

function TLafaktuManager.GetMemDataPos: TDataset;
begin
  result := fLafaktuMemData.mtFakturPos;
end;

procedure TLafaktuManager.LadeAlleLafaktusaetze(aFaktsatzListe: TFaktusatzList = nil);
var
  mFaktTypSatzNr: Integer;
  mFileSize: Integer;
  mLadisFaktuSatz: FaktuType;
  mFaktuSatz: TFaktuTyp;
  mFaktsatzListPtr: TFaktusatzList;
begin
  if Assigned(aFaktsatzListe)
  then mFaktsatzListPtr := aFaktsatzListe
  else mFaktsatzListPtr := fFaktuSatzList;

  mFaktsatzListPtr.Clear;
  mFileSize := fFilesize(fFaktu);
  for mFaktTypSatzNr := 1 to mFileSize-1
  do begin
    mFaktuSatz:= TFaktuTyp.Create;
    mFaktuSatz.LadeFaktuSatz(mFaktTypSatzNr);
    mFaktsatzListPtr.Add(mFaktuSatz);
  end;//for
end;

function TLafaktuManager.LadeEinenBeleg(aBelegNr: Integer; aLafakturBelegTyp: TLafaktuBelegTyp; aLafaktuDoFakturRecordisLocked: TLafaktuDoFakturRecordisLocked; aLafaktuDoEFakturFileNotExists: TLafaktuDoEFakturFileNotExists; aDoAfterLoadBeleg: TDoAfterLoadBeleg = nil): Boolean;
var
  mFakturBelegKopf : IFakturBelegKopf;
  mLadisFakturAuftrag: AuftragType;
begin
  result := false;
  if (aLafakturBelegTyp = TLafaktuBelegTyp.laRechnung)
  then mFakturBelegKopf := TRechnungKopf.Create(0)
  else mFakturBelegKopf := TGutschriftKopf.Create(0);

  try
    if mFakturBelegKopf.LadisLoadBelegNr(aBelegNr, aLafakturBelegTyp)
    then begin
      result := true;
      if(Assigned(aDoAfterLoadBeleg))
      then aDoAfterLoadBeleg(mFakturBelegKopf)
      else begin
        SaveAuftragKopf(mFakturBelegKopf,
                        fLafaktuMemData.SaveAuftragKopf);

        DoPos(mFakturBelegKopf,
              mFakturBelegKopf.Jahr,
              aBelegNr,
              TLafaktu.StaticGetRgPosDatei(mFakturBelegKopf.Jahr,aBelegNr),
              Char(mFakturBelegKopf.BelegTyp),
              SaveAuftragPos,
              nil);
      end;//if
    end;//if
  finally
    mFakturBelegKopf := nil;
  end;
end;

function TLafaktuManager.LadeEinenLafaktusatz(aPA: Integer; var aFaktuSatz: TFaktuTyp): Boolean;
var
  i : Integer;
begin
  result := false;
  i := FaktuVz.ReadInt(aPA);

  if (i <= 0)
  then raise ELadisException.CreateFmt('TLafaktuManager.LadeEinenLafaktusatz'+#13#10+'PA %d exsistiert nicht!',[aPA]);

  result := aFaktuSatz.LadeFaktuSatz(i);
end;

procedure TLafaktuManager.LadisLoadVonBisBelegDatum(aVonDatum, aBisDatum: TDateTime; aBelegListe: TLafaktuKopfDataListe; aBelegTyp: TLafaktuBelegTyp);
var
  mJahr: Integer;
  i :Integer;
  mVonJahr: Integer;
  mBisJahr: Integer;
  mAuftragKopf : IFakturBelegKopf;
begin
  aBelegListe.Clear;
  mVonJahr := YearOf(aVonDatum);
  mBisJahr := YearOf(aBisDatum);
  for mJahr := mVonJahr to mBisJahr
  do begin
    case aBelegTyp of
      TLafaktuBelegTyp.laRechnung: mAuftragKopf := TRechnungKopf.Create(mJahr);
      TLafaktuBelegTyp.laGutschrift: mAuftragKopf := TGutschriftKopf.Create(mJahr);
      else exit;
    end;

    try
      mAuftragKopf.LadisLoad(
                mJahr,
                aBelegTyp,
                // TLadisBeforeLoadKopfFn = reference to procedure(aLadisKopfFnData: TLadisKopfFnData);
                procedure (var aLadisKopfFnData: TLafaktuKopfLoadData)
                var
                  s : string;
                begin
                  if (MsgWin > 0)
                  then begin
                    if(aLadisKopfFnData.LafaktuBelegTyp = TLafaktuBelegTyp.laRechnung)
                    then s := Format('%d Rechnungen in %s gefunden',[aLadisKopfFnData.AnzahlRecords, aLadisKopfFnData.Dateiname])
                    else s := Format('%d Gutschriften in %s gefunden',[aLadisKopfFnData.AnzahlRecords, aLadisKopfFnData.Dateiname]);
                    SendMessage(MsgWin, cOnLafaktuStartBelegPruefung, Integer(PChar(s)), 0);
                  end;
                  Inc(i);
                  Application.ProcessMessages;
                end,
                // TLadisLoadKopfFn = reference to procedure(aKopf: IFakturBelegKopf);
                procedure(aKopf:TLadisKopfData; var aLadisKopfFnData: TLafaktuKopfLoadData)
                var
                  mBelegDatum: TDateTime;
                  s : string;
                begin
                  mBelegDatum := TConvertDatum.StaticIntDateToDateTime(aKopf.LadisFakturAuftragType.RechDat);
                  Application.ProcessMessages;

                  if ((mBelegDatum >= Trunc(aVonDatum))and(mBelegDatum < DateUtils.IncDay(Trunc(aBisDatum))))
                  then begin
                    if(aLadisKopfFnData.LafaktuBelegTyp = TLafaktuBelegTyp.laRechnung)
                    then begin
                      if(aKopf.LadisFakturAuftragType.RechGut <> TLafaktu.cRechnung)
                      then exit;
                      s := Format('Rechnung %d vom %s in Liste eingetragen',[Abs(aKopf.LadisFakturAuftragType.Nummer), FormatDateTime('dd.mm.yyyy',TConvertDatum.StaticIntDateToDateTime(aKopf.LadisFakturAuftragType.RechDat))])
                    end
                    else begin
                      if(aKopf.LadisFakturAuftragType.RechGut <> TLafaktu.cGutschrift)
                      then exit;
                      s := Format('Gutschrift %d vom %s in Liste eingetragen',[Abs(aKopf.LadisFakturAuftragType.Nummer), FormatDateTime('dd.mm.yyyy',TConvertDatum.StaticIntDateToDateTime(aKopf.LadisFakturAuftragType.RechDat))]);
                    end;

                    aKopf.Jahr := mJahr;
                    aBelegListe.Add(aKopf);
                    aLadisKopfFnData.TouchedRecords := aBelegListe.Count;

                    if (MsgWin > 0)
                    then SendMessage(MsgWin, cOnLafaktuExportInfo, Integer(PChar(s)), i);
                  end;
                end,
                // TLadisAbbruchKopfFn = reference to function (var aLadisKopfFnData: TLafaktuKopfLoadData): Boolean;
                function (var aLadisKopfFnData: TLafaktuKopfLoadData):Boolean
                begin
                  result := fAbbruch;
                end,
                //TLadisAfterLoadKopfFn = reference to procedure(aLadisKopfFnData: TLadisKopfFnData);
                procedure (var aLadisKopfFnData: TLafaktuKopfLoadData)
                var
                  s: string;
                begin
                  if (MsgWin > 0)
                  then begin
                    if(aLadisKopfFnData.LafaktuBelegTyp = TLafaktuBelegTyp.laRechnung)
                    then s := Format('%d Rechnungen für den Export vorbereitet',[aLadisKopfFnData.TouchedRecords])
                    else s := Format('%d Gutschriften für den Export vorbereitet',[aLadisKopfFnData.TouchedRecords]);
                    SendMessage(MsgWin, cOnLafaktuEndBelegPruefung, Integer(PChar(s)), i);
                  end;//if
                end
                );
    finally
      mAuftragKopf := nil;
    end;
  end;//for
end;

function TLafaktuManager.NeuLafaktu(aPA, aKundeNr: Integer; aPaDat, aPiDat: TDatetime): Integer;
begin
  result := fLafaktuDB.IU_Lafaktu(aPA,
                                  aKundeNr,
                                  aPiDat,
                                  TConvertDatum.Static_GetLadisMinDateTime,//  aFaktuDat
                                  0, // aAnzahlPBs
                                  0, // aEndpreis
                                  0, // aRechNr
                                  aPaDat,
                                  0, // aRechArt,
                                  0 // aErweiterbar: Byte
                                  );
end;

function TLafaktuManager.PruefAuswertDatum(const aData: AuftragType_LaFaktu; aAuswertDatum: TAuswertDatum; aAutoRun: Boolean): Boolean;
begin
//  if aAutoRun
//  then result := (aData.Aenderungsdat < aAuswertDatum.BisDatum) or (aAuswertDatum.BisDatum = 0)
//  then result := (aData.RechDat =)
//  else result := ((aAuswertDatum.BisDatumInt = 0) or ((aData.RechDat >= aAuswertDatum.VonDatumInt) and (aData.RechDat <= aAuswertDatum.BisDatumInt)));
  result := ((aAuswertDatum.BisDatumInt = 0) or ((aData.RechDat >= aAuswertDatum.VonDatumInt) and (aData.RechDat <= aAuswertDatum.BisDatumInt)));
end;

function TLafaktuManager.SaveAuftragKopf(aFakturBelegKopf: IFakturBelegKopf; aSaveAuftragKopfPrimFn: TSaveAuftragKopfPrimFn): Integer;
var
  mAenderungsDatumStr : string;
  mBestellDatum : TDateTime;
  mBelegDatum : TDateTime;
  mSkontoZiel : TDateTime;
  mNettoZiel : TDateTime;
  mLeistVonDat : TDateTime;
  mLeistBisDat: TDateTime;
  mPaListe: TStringlist;
  i, mPaNr: integer;
begin
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.BestellDat),mBestellDatum);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.RechDat),mBelegDatum);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.SkontoZiel),mSkontoZiel);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.NettoZiel),mNettoZiel);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.LeistVonDat),mLeistVonDat);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.LeistBisDat),mLeistBisDat);

  mAenderungsDatumStr := DateTimeToStr(aFakturBelegKopf.LadisAuftrag.Aenderungsdat);

  aSaveAuftragKopfPrimFn( Abs(aFakturBelegKopf.LadisAuftrag.Nummer),
                          aFakturBelegKopf.BelegTyp,
                          Strip(aFakturBelegKopf.LadisAuftrag.Kuerzel),
                          aFakturBelegKopf.LadisAuftrag.Aenderungsdat,
                          aFakturBelegKopf.LadisAuftrag.KuNummer,
                          Strip(aFakturBelegKopf.LadisAuftrag.KuName1),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuName2),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuStrasse),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuOrt),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuTelefon),
                          aFakturBelegKopf.LadisAuftrag.LiNummer,
                          Strip(aFakturBelegKopf.LadisAuftrag.LiName1),
                          Strip(aFakturBelegKopf.LadisAuftrag.LiName2),
                          Strip(aFakturBelegKopf.LadisAuftrag.LiStrasse),
                          Strip(aFakturBelegKopf.LadisAuftrag.LiOrt),
                          Strip(aFakturBelegKopf.LadisAuftrag.LiBemerk),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuLand),
                          aFakturBelegKopf.LadisAuftrag.PreisTabelle,
                          mBestellDatum,
                          Strip(aFakturBelegKopf.LadisAuftrag.BestellName),
                          Strip(aFakturBelegKopf.LadisAuftrag.BestellZeichen),
                          Strip(aFakturBelegKopf.LadisAuftrag.UnserZeichen),
                          Strip(aFakturBelegKopf.LadisAuftrag.Termin),
                          Strip(aFakturBelegKopf.LadisAuftrag.FussText),
                          aFakturBelegKopf.LadisAuftrag.RechnungFlag,
                          mBelegDatum,
                          Strip(aFakturBelegKopf.LadisAuftrag.RechnungNummer),
                          aFakturBelegKopf.LadisAuftrag.RechnungNetto[0],
                          aFakturBelegKopf.LadisAuftrag.RechnungNetto[1],
                          aFakturBelegKopf.LadisAuftrag.RechnungNetto[2],
                          aFakturBelegKopf.LadisAuftrag.RechnungNetto[3],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwst[1],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwst[2],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwst[3],
                          aFakturBelegKopf.LadisAuftrag.RechnungBrutto[1],
                          aFakturBelegKopf.LadisAuftrag.RechnungBrutto[2],
                          aFakturBelegKopf.LadisAuftrag.RechnungBrutto[3],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[1],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[2],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[3],
                          aFakturBelegKopf.LadisAuftrag.Endbetrag,
                          aFakturBelegKopf.LadisAuftrag.SkontoTage,
                          aFakturBelegKopf.LadisAuftrag.SkontoProzent,
                          aFakturBelegKopf.LadisAuftrag.NettoTage,
                          mSkontoZiel,
                          aFakturBelegKopf.LadisAuftrag.SkontoAbzug,
                          mNettoZiel,
                          aFakturBelegKopf.LadisAuftrag.Erledigt,
                          aFakturBelegKopf.LadisAuftrag.FibuFertig,
                          Strip(aFakturBelegKopf.LadisAuftrag.KuName3),
                          aFakturBelegKopf.LadisAuftrag.Sprache,
                          aFakturBelegKopf.LadisAuftrag.MwstKz,
                          aFakturBelegKopf.LadisAuftrag.PaList[1],
                          aFakturBelegKopf.LadisAuftrag.PaList[2],
                          aFakturBelegKopf.LadisAuftrag.PaList[3],
                          aFakturBelegKopf.LadisAuftrag.PaList[4],
                          aFakturBelegKopf.LadisAuftrag.PaList[5],
                          aFakturBelegKopf.LadisAuftrag.PaList[6],
                          aFakturBelegKopf.LadisAuftrag.PaList[7],
                          aFakturBelegKopf.LadisAuftrag.PaList[8],
                          aFakturBelegKopf.LadisAuftrag.PaList[9],
                          aFakturBelegKopf.LadisAuftrag.PaList[10],
                          aFakturBelegKopf.LadisAuftrag.PaList[11],
                          aFakturBelegKopf.LadisAuftrag.PaList[12],
                          aFakturBelegKopf.LadisAuftrag.PaList[13],
                          aFakturBelegKopf.LadisAuftrag.PaList[14],
                          aFakturBelegKopf.LadisAuftrag.PaList[15],
                          aFakturBelegKopf.LadisAuftrag.PaList[16],
                          aFakturBelegKopf.LadisAuftrag.PaList[17],
                          aFakturBelegKopf.LadisAuftrag.PaList[18],
                          aFakturBelegKopf.LadisAuftrag.PaList[19],
                          aFakturBelegKopf.LadisAuftrag.PaList[20],
                          aFakturBelegKopf.LadisAuftrag.PaList2[21],
                          aFakturBelegKopf.LadisAuftrag.PaList2[22],
                          aFakturBelegKopf.LadisAuftrag.PaList2[23],
                          aFakturBelegKopf.LadisAuftrag.PaList2[24],
                          aFakturBelegKopf.LadisAuftrag.PaList2[25],
                          aFakturBelegKopf.LadisAuftrag.PaList2[26],
                          aFakturBelegKopf.LadisAuftrag.PaList2[27],
                          aFakturBelegKopf.LadisAuftrag.PaList2[28],
                          aFakturBelegKopf.LadisAuftrag.PaList2[29],
                          aFakturBelegKopf.LadisAuftrag.PaList2[30],
                          Strip(aFakturBelegKopf.LadisAuftrag.UmstId),
                          aFakturBelegKopf.LadisAuftrag.AltRgKopf,
                          mLeistVonDat,
                          mLeistBisDat,
                          aFakturBelegKopf.LadisAuftrag.UsdEurKurs,
                          aFakturBelegKopf.LadisAuftrag.UsdEndbetrag,
                          aFakturBelegKopf.LadisAuftrag.SammelKz,
                          aFakturBelegKopf.LadisAuftrag.SammelRgNr,
                          aFakturBelegKopf.DbID);


//  mPaListe:= TStringlist.Create;
//  try
//    mPaListe.Sorted := true;
//    mPaListe.Duplicates := TDuplicates.dupIgnore;
//
//    for I := 0 to aFakturBelegKopf.PaListe.Count - 1
//    do mPaListe.Add(IntToStr(aFakturBelegKopf.PaListe[i]));
//
//    for I := 0 to mPaListe.Count - 1
//    do begin
//      mPaNr := StrToInt(mPaListe[i]);
//
//      if(mPaNr > 0)
//      then fProbeData.SetPA_RechnungsNr(mPaNr);
//    end;
//  finally
//    mPaListe.Free;
//  end;
end;

function TLafaktuManager.SaveAuftragPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer): Integer;
begin
  fLafaktuMemData.SaveAuftragPos(aBelegKopf.GetNummer, //aBelegNr
                                 aBelegKopf.GetNummer,
                                 aAuftragPos.PosIndex,
                                 Char(aBelegKopf.BelegTyp) ,//aBelegArt,
                                 aAuftragPos.LadisAuftragPos.LaNummer, // aLaNummer: integer;
                                 Strip(aAuftragPos.LadisAuftragPos.Bezeichnung),
                                 aAuftragPos.LadisAuftragPos.Menge,
                                 aAuftragPos.LadisAuftragPos.Einzelpreis,
                                 aAuftragPos.LadisAuftragPos.RabattPreis / 100,
                                 aAuftragPos.LadisAuftragPos.GesamtNetto / 100,
                                 aAuftragPos.LadisAuftragPos.MwstKz,
                                 aAuftragPos.LadisAuftragPos.GesamtBrutto / 100,
                                 Strip(aAuftragPos.LadisAuftragPos.Einheit),
                                 aAuftragPos.LadisAuftragPos.BemerkungKennz,
                                 aAuftragPos.LadisAuftragPos.RabattProzentNeu,
                                 aAuftragPos.LadisAuftragPos.BiodataArbeit_,
                                 aAuftragPos.LadisAuftragPos.PaketFlag,
                                 Strip(aAuftragPos.LadisAuftragPos.StrukturKey),
                                 aAuftragPos.LadisAuftragPos.EinzelUsd,
                                 aAuftragPos.LadisAuftragPos.GesamtUsd /100,
                                 aAuftragPos.Status,
                                 aAuftragPos.Ulfd,
                                 aID);
end;

class procedure TLafaktuManager.StaticAuswertWirtschaftsprueferCSV(aAutoRun: Boolean; const aFiBuUebergabeVerzeichnis: string = '');
var
  mLafaktuManager: TLafaktuManager;
begin
  mLafaktuManager := TLafaktuManager.Create(false, //aMitInfo
                                            0 //aMsgWin
                                            );
  try
    mLafaktuManager.AuswertWirtschaftsprueferCSV(aAutoRun,aFiBuUebergabeVerzeichnis);
  finally
    mLafaktuManager.Free;
  end;
end;

class procedure TLafaktuManager.StaticAuswertWirtschaftsprueferDB(aAutoRun: Boolean; const aFiBuUebergabeVerzeichnis: string = '');
var
  mLafaktuManager: TLafaktuManager;
begin
  mLafaktuManager := TLafaktuManager.Create(false, //aMitInfo
                                            0 //aMsgWin
                                            );
  try
    mLafaktuManager.AuswertWirtschaftsprueferDB(aAutoRun,aFiBuUebergabeVerzeichnis);
  finally
    mLafaktuManager.Free;
  end;
end;

class procedure TLafaktuManager.StaticDoAutoExport;
var
  mLafaktuManager: TLafaktuManager;
begin
  mLafaktuManager := TLafaktuManager.Create(false, //MitInfo
                                            0 // MsgWin
                                            );
  try
    mLafaktuManager.DoAutoExport;
  finally
    mLafaktuManager.Free;
  end;
end;

class procedure TLafaktuManager.StaticDoExport(aVonDatum, aBisDatum: TDateTime; aMitInfo: Boolean);
var
  mLafaktuManager: TLafaktuManager;
begin
  mLafaktuManager := TLafaktuManager.Create(aMitInfo, 0);
  try
    mLafaktuManager.DoExport(aVonDatum, aBisDatum);
  finally
    mLafaktuManager.Free;
  end;
end;

class procedure TLafaktuManager.StaticDoFaktuSaetze;
var
  mLafaktuManager: TLafaktuManager;
begin
  mLafaktuManager := TLafaktuManager.Create(false,// aMitInfo,
                                            0 //aMsgWin
                                            );
  try
    mLafaktuManager.LadeAlleLafaktusaetze;
  finally
    mLafaktuManager.Free;
  end;
end;

class procedure TLafaktuManager.StaticDoRechnungPA;
var
  mLafaktuManager: TLafaktuManager;
begin
  mLafaktuManager := TLafaktuManager.Create(false, 0);
  try
   mLafaktuManager.DoRechnungPA;
  finally
    mLafaktuManager.Free;
  end;
end;

class function TLafaktuManager.StaticNeuLafaktu(aPA, aKundeNr: Integer; aPaDat, aPiDat: TDatetime): Integer;
var
  mLafaktuManager: TLafaktuManager;
begin
  mLafaktuManager := TLafaktuManager.Create(false, // aMitInfo,
                                            0 // aMsgWin
                                            );
  try
    result := mLafaktuManager.NeuLafaktu(aPA,
                                         aKundeNr,
                                         aPaDat,
                                         aPiDat);
  finally
    mLafaktuManager.Free;
  end;
end;

class procedure TLafaktuManager.StaticShowBelege;
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount - 1
  do begin
    if(Screen.Forms[i] is TLafaktuBelegForm)
    then begin
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      Screen.Forms[i].BringToFront;
      exit;
    end;//if
  end;//for

  TLafaktuBelegForm.Create(Application).Show;
end;

{{
Vergleicht den Ladis-Beleg-Kopf mit dem, aus dem DB-Datensatz, auf dem Query aktuell steht.
Gibt „true“ bei Gleichheit zurueck, sonst „false“.
Etwaige Ungleichheiten werden in der Protokoll-Liste „fUngleichheiten“ notiert.
}
function TLafaktuManager.VergleicheKopf(aBelegKopf: AuftragType): Boolean;
begin
  result := true;
end;

function TLafaktuManager.VergleichePos(aBelegPos: LafaktuAuftragPostenType): Boolean;
begin
  result :=     (aBelegPos.LaNummer = fLafaktuDB.QR_AuftragPos.FieldByName('LaNummer').AsInteger)
            and (Strip(aBelegPos.Bezeichnung) = fLafaktuDB.QR_AuftragPos.FieldByName('Bezeichnung').AsString)
            and (BcdCompare(DoubleToBcd(aBelegPos.Menge),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('Menge').AsFloat)) = 0)
            and (BcdCompare(DoubleToBcd(aBelegPos.Einzelpreis),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('Einzelpreis').AsFloat)) = 0)
            and (BcdCompare(DoubleToBcd(aBelegPos.RabattPreis / 100), DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('RabattPreis').AsFloat)) = 0)
            and (BcdCompare(DoubleToBcd(aBelegPos.GesamtNetto / 100), DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('GesamtNetto').AsFloat)) = 0)
            and (aBelegPos.MwstKz = fLafaktuDB.QR_AuftragPos.FieldByName('MwstKz').AsInteger)
            and (BcdCompare(DoubleToBcd(aBelegPos.GesamtBrutto / 100), DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('GesamtBrutto').AsFloat)) = 0)
            and (Strip(aBelegPos.Einheit) = fLafaktuDB.QR_AuftragPos.FieldByName('Einheit').AsString)
            and (aBelegPos.BemerkungKennz = fLafaktuDB.QR_AuftragPos.FieldByName('BemerkungKennz').AsInteger)
            and (BcdCompare(DoubleToBcd(aBelegPos.RabattProzentNeu),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('RabattProzent').AsFloat)) = 0)
            and (aBelegPos.BiodataArbeit_ = fLafaktuDB.QR_AuftragPos.FieldByName('BiodataArbeit_').AsInteger)
            and (aBelegPos.PaketFlag = fLafaktuDB.QR_AuftragPos.FieldByName('PaketFlag').AsInteger)
            and (Strip(aBelegPos.StrukturKey) = fLafaktuDB.QR_AuftragPos.FieldByName('StrukturKey').AsString)
            and (BcdCompare(DoubleToBcd(aBelegPos.EinzelUsd),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('EinzelUsd').AsFloat)) = 0)
            and (BcdCompare(DoubleToBcd(aBelegPos.GesamtUsd / 100),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('GesamtUsd').AsFloat)) = 0)
//            (aBelegPos.Bold = fLafaktuDB.QR_AuftragPos.FieldByName('').AsInteger)
//            (aBelegPos.StatusTest = fLafaktuDB.QR_AuftragPos.FieldByName('').AsInteger);
end;

function TLafaktuManager.Weitermachen(aLastModyfiedDateUnix, aRechnungNr: int64): Boolean;
begin
  if fQR_Beleg.IsEmpty
  then begin
    result := true;
    exit;
  end;//if

  result := false;
  // Es gibt in der DB schon einen Eintrag für die Rechnung
  fQR_Beleg.First;
  while not fQR_Beleg.Eof
  do begin
    // Wenn aLastModyfiedDateUnix grösser ist, als das der Datenbank, ist die Rechnung geändert worden.
    if(aLastModyfiedDateUnix > fQR_Beleg.FieldByName('AenderungAmUnix').AsLargeInt)
    then begin
      // Da aLastModyfiedDateUnix ist grösser, als das der Datenbank.
      // Alle Einträge für diese Rechnung/Gutschrift löschen.
      // Rechnungsnummer wurde weiter oben schon ermittelt
      fLafaktuDB.LoescheBeleg(aRechnungNr);
      // Da die Rechnung gerade gelöscht worden ist, kann false zurückgegeben werden.
      result := true;
      exit;
    end;//if
    fQR_Beleg.Next;
  end;//while
end;







end.
