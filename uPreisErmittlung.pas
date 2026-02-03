unit uPreisErmittlung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Typen, uProtokoll, System.Generics.Collections, Generics.Defaults,
  uObjectList,
  uStringlistEx, uProbe, uPruefsatz, uPaket, uBasisList;

type
  TFilterPreisErmittelnFn = reference to function(aProbe: ProbenType;
    aZeile: integer; aFaktuSatz: FaktuType): Boolean;

  { :
    Bei der Prognose werden die Paketpreise für jede Probenanalysen-Zeile in die DB geschrieben.
    Bei der Erstellung der WIP-Daten werden die Paketpreise nur in einer Probenanalysen-Zeile des betreffenden Paketes geschrieben.
    Alle anderen Preise der Probenanalysen-Zeilen des Paketes werden auf 0 gesetzt.
    Daher werden zur Ermittlung des Paketpreises für die Prognose und für WIP unterschiedliche Routinen verwendet.
  }
  TPreisErmittlung = class abstract(TInterfacedObject)
  private
    type
      TPaketNrVorkommnisse = array [1 .. 15] of integer;
      TAuftragsZeilenVorkommnisse = array [1 .. 15] of integer;
      TPaketArrItem = record
        PaketNr: Integer;
        lfdNr: Integer;
        PaketIndex: Integer;
        Ulfd: Integer;
        PB_Nr: char20;
      end;

      TAnalysenNrList = class(TList<Integer>)
      public
        destructor destroy; override;
      end;

      TAuftragAnalyse = class(TObject)
      private
        function GetAnalyseNr: Integer;
      public
        fAnalyse: AnalyseType;
        fPaketNr: Integer;
        fPaketSubNr: Integer;
        fZeile: Integer;
        fIsZuerstGefundenePaketZeile: Boolean;
        function Copy: TPreisErmittlung.TAuftragAnalyse;
        property AnalyseNr: Integer read GetAnalyseNr;
      end;

      TAuftragAnalysenListe = class(TObjectList<TAuftragAnalyse>)
        procedure FindPaketAnalysenNr(aPaketNr: integer; aPaketAnalysenNummern: TEineAnalyseKombination; var aPaketNrVorkommnisse: TPaketNrVorkommnisse; var aAuftragsZeilenVorkommnisse: TAuftragsZeilenVorkommnisse);
        function FindAnalysenNr(aAnalysenNr: integer): Boolean;
        function FindAnalysenPerAnalysenNr(aAnalysenNr: integer): TPreisErmittlung.TAuftragAnalyse;
        function FindAnalysePerZeilenNr(aZeilenNr: integer): TPreisErmittlung.TAuftragAnalyse;
      end;

      TPaketSpalte = class(TObject)
        fAnalyseNummer: Integer;
        fPaketSpalte: Integer;
      end;

      TKombination = class(TObject)
        procedure AddAnalyseNr(aAnalyseNr: integer);
        procedure AddPaket(aLadisPaket: PaketType);
        function Copy: TPreisErmittlung.TKombination;
        function GetAnzahl: Integer;
        function PaketGefunden(aImAuftragGefundeneAnalysen : TAuftragAnalysenListe): Boolean;
      strict private
        fPaketAnalysenList: TDictionary<integer, TAnalysenNrList>;
      public
        constructor create;
        destructor destroy; override;
        function GetAnzahlAnalyen: Integer;
        function FindPaketAnalysenNr(aPaketNr: integer): TPreisErmittlung.TAnalysenNrList;
        {{
        Key: Paket-Nr
        Value: Analysen-Nr-Liste
        }
        property AnalysenList: TDictionary<integer, TAnalysenNrList> read fPaketAnalysenList;
        property AnzahlAnalyen: Integer read GetAnzahlAnalyen;
      end;

      TKombinationsList = class(TBasisList<TKombination>)
        type
          TSortAnzahlAnalysenDesc = class(TComparer<TKombination>)
          public
            function Compare(const aKombination1, aKombination2: TKombination): Integer; override;
          end;

        procedure SortiereAnzahlAnalysen;
      end;

      TPreisfindungsPaket = class(TPaketEx)
      strict private
        fBesterKundenPreisAsInt: Integer;
        function GetAnzahlAnalysen: Integer;
      public
        fBenoetigteAnalysenListe: TList<Integer>;
        constructor CreatePaket(aLadisPaket: PaketType); reintroduce;
        destructor destroy; override;
        function PaketGefunden(aImAuftragGefundeneAnalysen : TAuftragAnalysenListe): Boolean;
        procedure AddAnalyseNr(aAnalyseNr: integer);
        function Copy: TPreisErmittlung.TKombination;
        property AnzahlAnalysen: Integer read GetAnzahlAnalysen;
        property BesterKundenPreisAsInt: Integer read fBesterKundenPreisAsInt write fBesterKundenPreisAsInt;
        property BenoetigteAnalysenListe: TList<Integer> read fBenoetigteAnalysenListe write fBenoetigteAnalysenListe;
      end;

      TPreisfindungsPaketListe = class(TPaketExList)
      strict private
        type
          TSortBesterKundenPreis = class(TComparer<TPaketEx>)
          public
            function Compare(const aPreisfindungsPaket1, aPreisfindungsPaket2: TPaketEx): Integer; override;
          end;

          TSortAnzahlAnalysenDesc = class(TComparer<TPaketEx>)
          public
            function Compare(const aPreisfindungsPaket1, aPreisfindungsPaket2: TPaketEx): Integer; override;
          end;
      public
        procedure SortBesterKundenPreis;
        procedure SortAnzahlDesc;
        procedure Add(aLadisPaket: PaketType) overload;
      end;

      TPA = class(TObject)
      private
        fFaktuSatz: FaktuType;
        fAuftragAnalysenListe: TPreisErmittlung.TAuftragAnalysenListe;
        fKunde: KundenType;
        fRelevantePaketListe: TPreisErmittlung.TPreisfindungsPaketListe;
        fKombinationsList: TPreisErmittlung.TKombinationsList;
        fKundenPaketListe: TPreisfindungsPaketListe;
      public
        constructor create;
        destructor destroy; override;
        property FaktuSatz: FaktuType read fFaktuSatz write fFaktuSatz;
        property AuftragAnalysenListe: TPreisErmittlung.TAuftragAnalysenListe read fAuftragAnalysenListe;
        property Kunde: KundenType read fKunde;
        property RelevantePaketListe: TPreisErmittlung.TPreisfindungsPaketListe read fRelevantePaketListe;
        property KombinationsList: TPreisErmittlung.TKombinationsList read fKombinationsList;
      end;

  private
      fKostArr: array [1 .. 5] of record Kostenstelle: integer; Anteil: integer; Betrag: integer; end;
      fPaketArr: array [1 .. MaxPruefAuftrag] of TPaketArrItem;
      fPaketListe: TDictionary<integer, PaketType>;
      fLadisMitarbeiterNr: Integer;
      fMitProtokoll: Boolean;
      fProbenSatz: ProbenType;
      fAnSatz: AnalyseType;
      fPruefSatz: PruefType;
      fPaketSatz: PaketType;
      fPaketMwst16: Boolean;
      fAnzahlPos: Integer;
      fBuchStlPtr: TStringlistEx;
      fPA_Liste: TDictionary<integer, TPA>;
      fPaketeAlleKunden: TPreisfindungsPaketListe;
    function SucheMetallpreis(var AnSatz: AnalyseType; var Pruef: PruefType; aFixParaPreisNr: byte): Real;
    function Metallpreis(aDateiNr, aMetallNr: integer; aFixParaPreisNr: byte): Real;
    procedure Paketedurchsuchen(aPA: TPA);
    procedure AddInfo(const aText: string);
    procedure BestimmePaketeFuerAuftragszeilen(aPA: TPA);
    function HoleAnalyseAuftragIndex(aAnalyseNr: integer; aAuftragAnalysenListe, aIgnorelist: TStringlistEx): Integer;
    function IsPaketZeile(aZeile, aAnalyseNr, aPaNr: integer; out aAuftragAnalyse: TAuftragAnalyse): Boolean;
    procedure AddZeile(aPaketNr, aPaketSubNr, aArtNr: integer; st: string; aPreis: Real; aNotusedFlag, aPaketFlag: Boolean; aZeile: integer; aPaketSatz: PaketType; const aPB: string; aPA: integer; aPA_Datum: TDateTime; aKonto: integer; aPA_Status: TPA_Status; aPruefStatus: TPruefStatus; aKost1, aKost2, aKost3, aKost4, aKost5: integer; aKost1Betrag, aKost2Betrag, aKost3Betrag, aKost4Betrag, aKost5Betrag: Extended; aFaktuDatum: TDateTime; aKundenSatz: KundenType);
    procedure CalcKostenstellen(aAnsatz: AnalyseType);
    {{
    Prüft, ob das Paket Kunden zugeordnet ist und gibt die Kunden-Nummern in der Liste zurück.
    Falls keine spezielle Zuordnung vorhanden ist, ist die Liste leer.
    }
    procedure PruefePaketZuordnung(aPaketSatz: PaketType; aKundenListe: TStringlist);
    {{
    Sammelt alle aktiven Pakete in eine Paketliste
    }
    procedure FuellePaketListen(aPA: TPA);
  protected
      fProtokoll: TProtokoll;
      fCancel: Boolean;
    {{
    Standardmäßig werden die Paketpreise nur in einer Probenanalysen-Zeile des betreffenden Paketes geschrieben.
    Alle anderen Preise der Probenanalysen-Zeilen des Paketes werden auf 0 gesetzt.
    Bei der Prognose werden die Paketpreise für jede Probenanalysen-Zeile in die DB geschrieben.
    }
    function DoPaketPreis(aIsZuerstGefundenePaketZeile: Boolean; aPreis: Real): Real; virtual;
    procedure ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean); virtual; abstract;
  public
    const
      cAnalyseNr = 'AnalyseNr';
      cAnalysename = 'Analysename';
      cEinzelpreis = 'Einzelpreis';
      cGesamtBrutto = 'GesamtBrutto';
      cGesamtNetto = 'GesamtNetto';
      cMenge = 'Menge';
      cMwstKz = 'MwstKz';
      cPaketNr = 'PaketNr';
      cPaketSubNr = 'PaketSubNr';
      cRabattPreis = 'RabattPreis';
      cRabattProzentNeu = 'RabattProzentNeu';
      cULfd = 'ULfd';
      cKundeNr = 'KundeNr';
      cKundeKuerzel = 'KundeKuerzel';
      cLadisMitarbeiterNr = 'LadisMitarbeiterNr';
      cHinweisPI = 'HinweisPI';
      cHinweisPA = 'HinweisPA';
      cPB_Nummer = 'PB_Nummer';
      cPA_Nummer = 'PA_Nummer';
      cPA_Datum = 'PA_Datum';
      cRabattBetrag = 'RabattBetrag';
      cKonto = 'Konto';
      cPA_Status = 'cPA_Status';
      cPruefStatus = 'PruefStatus';
      cKost1 = 'Kost1';
      cKost2 = 'Kost2';
      cKost3 = 'Kost3';
      cKost4 = 'Kost4';
      cKost5 = 'Kost5';
      cKost1Betrag = 'Kost1Betrag';
      cKost2Betrag = 'Kost2Betrag';
      cKost3Betrag = 'Kost3Betrag';
      cKost4Betrag = 'Kost4Betrag';
      cKost5Betrag = 'Kost5Betrag';
      cFakturDatum = 'FakturDatum';
      cPaketname = 'Paketname';
      cPaketAlleKunden = 0;
    constructor create; reintroduce;
    destructor destroy; reintroduce; override;
    procedure Cancel(Sender: TObject);
    procedure Execute(aProbe: TProbe; aDoProtokoll: Boolean; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
    procedure PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
    procedure InitProtokoll; virtual;
    function CheckKundeGegenPaket(aPaketSatz: PaketType; aKundeNr: integer): Boolean;
    property LadisMitarbeiterNr: Integer read fLadisMitarbeiterNr write fLadisMitarbeiterNr;
    property Protokoll: TProtokoll read fProtokoll;
    property MitProtokoll: Boolean read fMitProtokoll write fMitProtokoll;
  end;

implementation

uses
  Calls, Sonstig, NetzIO, dPerformanceInfo, uEmail, JclAnsiStrings, DateUtils,
  uKunde, JclStrings,
  JvProgressDialog, uEvalDB, Bemerkung, uDatei, Inifiles, dDB, uConvertDatum;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisErmittlung.create;
begin
  inherited create;
  InitProtokoll();
  fPaketListe := TDictionary<integer, PaketType>.create();
  fPA_Liste := TDictionary<integer, TPA>.create();
  fPaketeAlleKunden := TPreisfindungsPaketListe.create();
end;

destructor TPreisErmittlung.destroy;
var
  I, mPA_Nr: integer;
  mPA_Array: TArray<integer>;
  mPA_Ptr: TPA;
begin
  FreeAndNil(fPaketeAlleKunden);

  mPA_Array := fPA_Liste.Keys.ToArray;
  for I := 0 to Length(mPA_Array) - 1 do
  begin
    mPA_Nr := mPA_Array[I];
    fPA_Liste.TryGetValue(mPA_Nr, mPA_Ptr);
    mPA_Ptr.Free;
  end;

  FreeAndNil(fPA_Liste);
  FreeAndNil(fProtokoll);
  FreeAndNil(fPaketListe);
  inherited destroy;
end;

procedure TPreisErmittlung.AddInfo(const aText: string);
begin
end;

procedure TPreisErmittlung.AddZeile(aPaketNr, aPaketSubNr, aArtNr: integer; st: string; aPreis: Real; aNotusedFlag, aPaketFlag: Boolean; aZeile: integer; aPaketSatz: PaketType; const aPB: string; aPA: integer; aPA_Datum: TDateTime; aKonto: integer; aPA_Status: TPA_Status; aPruefStatus: TPruefStatus; aKost1, aKost2, aKost3, aKost4, aKost5: integer; aKost1Betrag, aKost2Betrag, aKost3Betrag, aKost4Betrag, aKost5Betrag: Extended; aFaktuDatum: TDateTime; aKundenSatz: KundenType);
var
  mMaxRabatt: integer;
  mPbDat: TTag;
  mBuchzeile: TStringlistEx;
  mRabattBetrag: Real;
  mAuftragsSatz: AuftragPostenType_Lafaktu;
begin
  Clear(mAuftragsSatz, Sizeof(mAuftragsSatz));
  SetStr('', mAuftragsSatz.Einheit, Sizeof(mAuftragsSatz.Einheit));
  SetStr(st, mAuftragsSatz.Bezeichnung, Sizeof(mAuftragsSatz.Bezeichnung));
  mAuftragsSatz.StrukturKey := fProbenSatz.StrukturKey;
  // ab 26.04.2011 je nach Probeneingruppierung

  mAuftragsSatz.LaNummer := aArtNr;
  mAuftragsSatz.Einzelpreis := aPreis;
  // MS 06.07.2020
  // Hier muss PB-Datum und nicht PbLfd genommen werden.
  mPbDat := fProbenSatz.PruefAuftrag[aZeile].PBDat; // .PbLfd;
  if aPaketFlag then
    if (aArtNr <> 0) or (aPreis <> 0) then
      mAuftragsSatz.PaketFlag := 1; // 26.03.2010

  if aPreis <> 0 then
  begin
    mAuftragsSatz.Menge := 1;
    mAuftragsSatz.RabattProzentAlt := 0; // unbenutzt
    mAuftragsSatz.RabattProzentNeu := 0;
    // 15.03.2018 statt KuSatz.RabattProzent_alt;
    if aKundenSatz.RabattProzent_Neu <> 0 then
      mAuftragsSatz.RabattProzentNeu := aKundenSatz.RabattProzent_Neu;

    if aPaketFlag then
      mMaxRabatt := fPaketSatz.MaxRabatt // neu ab 02.03.2013
    else
      mMaxRabatt := fAnSatz.MaxRabatt;

    if mMaxRabatt = 255 then
      mAuftragsSatz.RabattProzentNeu := 0
    else if mMaxRabatt > 0 then
      if mAuftragsSatz.RabattProzentNeu > mMaxRabatt then
        mAuftragsSatz.RabattProzentNeu := mMaxRabatt;

    mAuftragsSatz.MwstKz := aKundenSatz.MwstKz; // 0 oder 1

    if mAuftragsSatz.MwstKz > 1 then
      mAuftragsSatz.MwstKz := 1; // nichts anderes zulassen

    // 20.06.2020 Steuer umsetzen!! 1->3 19 / 16
    if (mAuftragsSatz.MwstKz = 1) and (mPbDat >= DatumGeti(1, 7, 2020)) and
      (mPbDat <= DatumGeti(31, 12, 2020)) then
      mAuftragsSatz.MwstKz := 3; // aus 19% mache 16%

    // prüfen, welches MWStKz diesmal genommen werden muss
    if aPaketFlag and (mAuftragsSatz.MwstKz > 0) then
    begin
      mAuftragsSatz.MwstKz := 1;
      if fPaketMwst16 then
        mAuftragsSatz.MwstKz := 3;
      // statt der üblichen 19% wird auf 16% umgeschaltet
    end;

    mRabattBetrag := 0;
    if mAuftragsSatz.RabattProzentNeu <> 0 then
      mRabattBetrag := aPreis * (0 + mAuftragsSatz.RabattProzentNeu / 100);
    aPreis := Round(aPreis - mRabattBetrag);

    mAuftragsSatz.GesamtNetto := Val64(Rdm(aPreis));

    if mAuftragsSatz.MwstKz = 0 then
      mAuftragsSatz.GesamtBrutto := mAuftragsSatz.GesamtNetto
    else
      mAuftragsSatz.GesamtBrutto :=
        Val64(Rdm(aPreis * (100 + Fix.FixData.MwStSatz
        [mAuftragsSatz.MwstKz]) / 100));

    fAnzahlPos := fAnzahlPos + 1;
  end;
  st := Stri(mAuftragsSatz.LaNummer) + ';';

  // Freigabe erfolgt bei Aufruf des Destruktors von "BuchStl"
  mBuchzeile := TStringlistEx.create;
  mBuchzeile.Values[cPaketNr] := IntToStr(aPaketNr);
  mBuchzeile.Values[cPaketSubNr] := IntToStr(aPaketSubNr);
  mBuchzeile.Values[cPaketname] := Strip(aPaketSatz.LangtextD);
  mBuchzeile.Values[cAnalyseNr] := IntToStr(aArtNr);
  mBuchzeile.Values[cULfd] := IntToStr(aZeile);
  mBuchzeile.Values[cMenge] := Strr(mAuftragsSatz.Menge);
  mBuchzeile.Values[cEinzelpreis] := Rdms(mAuftragsSatz.Einzelpreis);
  mBuchzeile.Values[cRabattBetrag] := Rdm(mRabattBetrag);
  mBuchzeile.Values[cGesamtNetto] := Rdm64(mAuftragsSatz.GesamtNetto);
  mBuchzeile.Values[cGesamtBrutto] := Rdm64(mAuftragsSatz.GesamtBrutto);
  mBuchzeile.Values[cMwstKz] := Stri(mAuftragsSatz.MwstKz);
  mBuchzeile.Values[cLadisMitarbeiterNr] := IntToStr(LadisMitarbeiterNr);
  mBuchzeile.Values[cPA_Nummer] := IntToStr(aPA);
  mBuchzeile.Values[cPA_Datum] := DateTimeToStr(aPA_Datum);
  mBuchzeile.Values[cKonto] := IntToStr(aKonto);
  mBuchzeile.Values[cPA_Status] := IntToStr(integer(aPA_Status));
  mBuchzeile.Values[cPruefStatus] := IntToStr(integer(aPruefStatus));
  mBuchzeile.Values[cKost1] := IntToStr(aKost1);
  mBuchzeile.Values[cKost2] := IntToStr(aKost2);
  mBuchzeile.Values[cKost3] := IntToStr(aKost3);
  mBuchzeile.Values[cKost4] := IntToStr(aKost4);
  mBuchzeile.Values[cKost5] := IntToStr(aKost5);
  mBuchzeile.Values[cKost1Betrag] := Rdms(aKost1Betrag);
  mBuchzeile.Values[cKost2Betrag] := Rdms(aKost2Betrag);
  mBuchzeile.Values[cKost3Betrag] := Rdms(aKost3Betrag);
  mBuchzeile.Values[cKost4Betrag] := Rdms(aKost4Betrag);
  mBuchzeile.Values[cKost5Betrag] := Rdms(aKost5Betrag);
  mBuchzeile.Values[cFakturDatum] := DateTimeToStr(aFaktuDatum);

  if mAuftragsSatz.MwstKz in [1 .. 3] then
    mBuchzeile.Values[cMwstKz] :=
      Strr(Fix.FixData.MwStSatz[mAuftragsSatz.MwstKz])
  else
    mBuchzeile.Values[cMwstKz] := Strr(0);

  mBuchzeile.Values[cRabattProzentNeu] := Strr(mAuftragsSatz.RabattProzentNeu);
  mBuchzeile.Values[cAnalysename] := Strip(mAuftragsSatz.Bezeichnung);
  mBuchzeile.Values[cKundeNr] := IntToStr(aKundenSatz.Nummer);
  fBuchStlPtr.AddObject(GetPiKey(fProbenSatz.PiDat, fProbenSatz.PiLfd),mBuchzeile);
end;

procedure TPreisErmittlung.BestimmePaketeFuerAuftragszeilen(aPA: TPA);
var
  mPaket: TPreisfindungsPaket;
  mPaketArrItem: TPaketArrItem;
  mAuftragAnalyse: TAuftragAnalyse;
  mAuftragsZeile: integer;
  j: integer;
  m: integer;
  n: integer;
  k: Integer;
  p: integer;
  // mPaketZeile : TPaketZeile;
  mPaketSpalte: TPaketSpalte;
  // Eine Kopie für jede gefundene Auftrags-Analyse wird in dieser Liste verwaltet.
  mGefundeneAnalysenListe: TAuftragAnalysenListe;
  mPaketGefunden: Boolean;
  // Falls ein Paket in einem Auftrag vorkommt, werden die entsprechenden
  // Auftragzeilen mit der Paket-Nr und der Paket-Sub-Nr versehen.
  // Sollte mehrere Pakete in einem Auftrag mehrfach vorkommen, ist die Paket-Sub-Nr
  // im ersten Paket 1 im zweiten 2 usw.
  mPaketSubNr: integer;
begin
  // Die Liste erzeugt keinen Speicher für ihre Elemente, sondern führt lediglich Pointer aus aPA.AuftragAnalysenListe
  mGefundeneAnalysenListe := TAuftragAnalysenListe.Create(false(* Keine eigenen Objekte*) );
  try
    // Bei Start der Paket-Pruefung ist mPaketSubNr 1
    mPaketSubNr := 1;
    // Alle in Frage kommenden Pakete sind in "fPaketArr".
    // Sie sind aber noch nicht den einzelnen Auftrags-Analysen zugeordnet.
    for j := 1 to Length(fPaketArr) do
    begin
      mPaketArrItem := fPaketArr[j];

      if(mPaketArrItem.PaketNr <= 0)
      then continue;

      mPaket := TPreisfindungsPaket(aPA.fRelevantePaketListe.FindByPaketNr(mPaketArrItem.PaketNr));
      if(mPaket = nil)
      then continue;

      // Nach dem Finden eines Paketes in den Auftragszeilen, werden diese nochmal geprueft,
      // denn es ist kann sein, dass das gleiche Paket mehrfach im Auftrag vorhanden ist.
      repeat
        // Hier ist der Startpunkt des Pruefens der Paketzeilen.
        // Daher die Liste fuer die gefundenen Analysen leeren.
        mGefundeneAnalysenListe.Clear;
        // Jetzt alle Paketzeilen pruefen.
        for k := 0 to aPA.fRelevantePaketListe.Count-1 do
        begin
          // Alle Auftrags-Analysen mit allen Paket-Analysen vergleichen.
          for mAuftragsZeile := 0 to aPA.AuftragAnalysenListe.Count - 1 do
          begin
            mPaketGefunden := false;
            mAuftragAnalyse := aPA.AuftragAnalysenListe[mAuftragsZeile];
            // Ist schon eine Paket-Nr. zugeordnet?
            if (mAuftragAnalyse.fPaketNr > 0)
            // oder ist die PaNr ungleich Parameter-PaNr? (Pakete werden nur bei gleicher PaNr zugeordnet!)
            // or(mAuftragAnalyse.fPaNr <> aPaNr)
            // ...oder ist die Analysen-Nr schon in "mGefundeneAnalysenListe"?
            or (mGefundeneAnalysenListe.FindAnalysenNr(mAuftragAnalyse.AnalyseNr))
            //or (not CheckKundeGegenPaket(mPaket.LadisPaket,mAuftragAnalyse.fKundenSatz.Nummer))
            then continue;

            // Die aktuelle Auftragszeile "mAuftragAnalyse" mit den Paketspalten vergleichen
            for m := 1 to Length(mPaket.LadisPaket.AnalyseArr15) do
            begin
              for n := 1 to Length(mPaket.LadisPaket.AnalyseArr15[m].e) do
              begin
                if(mPaket.LadisPaket.AnalyseArr15[m].e[n] <= 0)
                then continue;

                // Ist Analysen-Nr der Paketspalte gleich der Auftrags-Analyse?
                if ((mPaket.LadisPaket.AnalyseArr15[m].e[n] div 10) = (mAuftragAnalyse.fAnalyse.Nummer div 10)) then
                begin
                  // Die Auftrag-Analysen-Nummer entspricht der Paket-Spalten-Analyse-Nummer
                  // Die Auftrags-Analyse in die Liste der fuer das aktuelle Paket gefundenen Auftrags-Analysen kopieren.
                  mGefundeneAnalysenListe.Add(mAuftragAnalyse);
                  // Ist das Paket vollstaendig vorhanden?
                  if mPaket.PaketGefunden(mGefundeneAnalysenListe) then
                  begin
                    // Das Paket ist vollstaendig vorhanden.
                    // Jetzt alle fuer das aktuelle Paket gefundenen Auftrags-Analysen durchlaufen.
                    for p := 0 to mGefundeneAnalysenListe.Count - 1 do
                    begin
                      // Paket-Nr setzen.
                      mAuftragAnalyse.fPaketNr := mPaket.LadisPaket.Nummer;
                      mAuftragAnalyse.fIsZuerstGefundenePaketZeile := (m = 1);
                      // Paket-Sub-Nr setzen.
                      mAuftragAnalyse.fPaketSubNr := mPaketSubNr;
                    end;
                    // Das Paket ist gefunden worden.
                    // Daher die temporaere Auftrags-Analysen-Liste leeren.
                    mGefundeneAnalysenListe.Clear;
                    // Flag setzen.
                    mPaketGefunden := true;
                    // Paket-Sub-Nr erhoehen
                    Inc(mPaketSubNr);
                  end;
                end;//if

                if mPaketGefunden
                // Das Paket ist gefunden worden.
                // Die Paket-Spalten muessen nicht mehr weiter geprueft werden.
                then break;
              end; // for
            end; // for

            if mPaketGefunden
            // Das Paket ist gefunden worden
            // Die Auftrags-Analysen muessen nicht mehr weiter geprueft werden.
            then break;
          end; // for

          if mPaketGefunden
          // Das Paket ist gefunden worden
          // Die Paket-Zeilen muessen nicht mehr weiter geprueft werden.
          then break;
        end; // for
        // Wenn das Paket gefunden worden ist, pruefen, ob es nochmal vorhanden ist.
        // Ist das Paket gefunden worden?
      until (not mPaketGefunden);
      // Naechstes Paket holen.
    end; // for
  finally
    mGefundeneAnalysenListe.Free;
  end;
end;

procedure TPreisErmittlung.CalcKostenstellen(aAnsatz: AnalyseType);
var
  k: integer;
  mStrukturSatzNr: integer;
  mStrukturSatz: StrukturType;
begin
  { TODO -cPreisermittlung : CalcKostenstellen }
  // if (TempPreis> 0) or (fGefundenePakete[k].PaketNr>0) // PreisArr[k].Belegt   //ist oben schon geprüft worden
  // then begin
  mStrukturSatzNr := StrukturVz.ReadStr(fProbenSatz.StrukturKey);
  ReadDatenSatz(fStruktur, mStrukturSatzNr, mStrukturSatz);
  // GetKunde(mFaktuSatz.KuNr,mKuSatz);
  // if mKuSatz.Mwstkz>0
  // then begin
  // Konto:=StrukturSatz.KontoInland;
  // if Length(Strip(mKuSatz.LandKz))>0
  // then
  // if Ups(Copy(Strip(mKuSatz.LandKz),1,3))<>'DEU'
  // then Konto:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
  // end
  // else
  // if Length(Strip(mKuSatz.UmstId))>0
  // then Konto:=StrukturSatz.KontoEgAusland
  // else Konto:=StrukturSatz.KontoSoAusland;
  //
  // Clear(fKostArr,Sizeof(fKostArr));
  // if fGefundenePakete[k].PaketNr>0  // 07.07.2025 bei Paketen gilt die Analysen-Kostenstelle nicht mehr,
  // // durch Paket ersetzen
  // then begin
  // GetPaket(fGefundenePakete[k].PaketNr,mPaketSatz);
  // for i:=1 to 5 do  // einfach die bisher gespeicherten Kostenstellen durch Paket-KoSt ersetzen
  // begin
  // AnSatz.Kostenstellen5[i].Kostenstelle:=mPaketSatz.Kostenstellen[i].Kostenstelle;
  // AnSatz.Kostenstellen5[i].Anteil:=mPaketSatz.Kostenstellen[i].Anteil;
  // end;
  // end;//if
  //
  // mAnzKs:=0;
  // mAnteilSum:=0;
  //
  // for i:=1 to 5 do
  // begin
  // if (AnSatz.Kostenstellen5[i].Kostenstelle>0) and (AnSatz.Kostenstellen5[i].Anteil>0)
  // then
  // begin
  // mAnzKs:=mAnzKs+1;
  // fKostArr[mAnzKs].Kostenstelle:=AnSatz.Kostenstellen5[i].Kostenstelle;
  // fKostArr[mAnzKs].Anteil:=AnSatz.Kostenstellen5[i].Anteil;
  // mAnteilSum:=mAnteilSum+fKostArr[mAnzKs].Anteil;
  // end;
  // end;//for
  //
  // if mAnzKs=0
  // then mAnzKs:=1; // Kst=Null übergeben
  //
  // if mAnteilSum=0
  // then begin
  // mAnteilSum:=1;
  // fKostArr[mAnzKs].Anteil:=1;
  // end; // Faktor 1 vorgeben
  // end;
end;

procedure TPreisErmittlung.Cancel(Sender: TObject);
begin
  fCancel := true;
end;

function TPreisErmittlung.CheckKundeGegenPaket(aPaketSatz: PaketType; aKundeNr: integer): Boolean;
var
  I: integer;
begin
  result := true;
  for I := 1 to Length(aPaketSatz.NurKunde) do
  begin
    if aPaketSatz.NurKunde[I] = aKundeNr
    then exit;
  end;
  result := false;
end;

{{
Standardmäßig werden die Paketpreise nur in einer Probenanalysen-Zeile des betreffenden Paketes geschrieben.
Alle anderen Preise der Probenanalysen-Zeilen des Paketes werden auf 0 gesetzt.
Bei der Prognose werden die Paketpreise für jede Probenanalysen-Zeile in die DB geschrieben.
}
function TPreisErmittlung.DoPaketPreis(aIsZuerstGefundenePaketZeile: Boolean; aPreis: Real): Real;
begin
  if (aIsZuerstGefundenePaketZeile)
  then result := aPreis
  else result := 0;
end;

procedure TPreisErmittlung.Execute(aProbe: TProbe; aDoProtokoll: Boolean; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
var
  mBuchStl: TStringlistEx;
begin
  mBuchStl := TStringlistEx.create;
  try
    mBuchStl.Clear;

    if Application.Terminated then
      exit;

    PreiseErmitteln(aProbe.LadisProbe, mBuchStl, aFilterPreisErmittelnFn);

    ResultsToDB(mBuchStl, aDoProtokoll);
  finally
    mBuchStl.Free;
  end;
end;

{{
Sammelt alle aktiven Pakete in eine Paketliste
}
procedure TPreisErmittlung.FuellePaketListen(aPA: TPA);
var
  mFound: Boolean;
  mSatzNr: integer;
  mPaktNr, I: integer;
  mAlleKundenPakete: TPreisfindungsPaket;
  mKundenListe: TStringlist;
  mKundeNr: integer;
begin
  mKundenListe := TStringlist.create;
  try
    PaketVz.FirstInt(mPaktNr, mSatzNr, mFound);
    while mFound do
    begin
      try
        // Wenn das Paket schon in einer der Listen ist, kann es ignoriert werden.
        if Assigned(fPaketeAlleKunden.FindByPaketNr(mPaktNr))
        or Assigned(aPA.fKundenPaketListe.FindByPaketNr(mPaktNr))
        then continue;

        LoadPaket(mSatzNr, fPaketSatz);

        if fPaketSatz.Aktiv then
        begin
          // Prüft, ob das Paket Kunden zugeordnet ist und gibt die Kunden-Nummern in der Liste zurück.
          // Falls keine spezielle Zuordnung vorhanden ist, ist die Liste leer.
          PruefePaketZuordnung(fPaketSatz, mKundenListe);
          if (mKundenListe.Count > 0) then
          begin
            // Das Paket ist Kunden zugeordnet
            for I := 0 to mKundenListe.Count - 1 do
            begin
              mKundeNr := ValI(mKundenListe[I]);
              // Jetzt prüfen, ob der Paket-Kunde für den PA gültig ist.
              if (aPA.Kunde.Nummer = mKundeNr) then
              begin
                // Der Paket-Kunde ist für den PA gültig.
                // Jetzt prüfen, ob es schon einen Eintrag für den Kunden in der Kunden-Paketliste des PAs gibt.
                if (aPA.fKundenPaketListe.FindByPaketNr(fPaketSatz.Nummer) = nil)
                then aPA.fKundenPaketListe.Add(fPaketSatz);
              end; // if
            end; // for
          end
          // Es gibt keine spezielle Zuordnung.
          else begin
            if (fPaketeAlleKunden.FindByPaketNr(fPaketSatz.Nummer)= nil)
            then fPaketeAlleKunden.Add(fPaketSatz);
          end; // if
        end; // if
      finally
        PaketVz.NextInt(mPaktNr, mSatzNr, mFound);
      end;
    end; // while
  finally
    mKundenListe.Free;
  end;
end;

function TPreisErmittlung.HoleAnalyseAuftragIndex(aAnalyseNr: integer; aAuftragAnalysenListe, aIgnorelist: TStringlistEx): Integer;
var
  I: integer;
begin
  result := -1;
  // for I := 0 to aAuftragAnalysenListe.count-1 do
  // begin
  // if (TAuftragAnalyse(aAuftragAnalysenListe.Objects[i]).fAnalyseNr = aAnalyseNr)
  // and (not Assigned(aIgnorelist) or (aIgnorelist.IndexOf(IntToStr(i)) = -1)) then
  // begin
  // result := i;
  // exit;
  // end;
  // end;
end;

procedure TPreisErmittlung.InitProtokoll;
begin
  // fAuftragAnalysenListe := TAuftragAnalysenListe.Create;
end;

function TPreisErmittlung.IsPaketZeile(aZeile, aAnalyseNr, aPaNr: integer; out aAuftragAnalyse: TAuftragAnalyse): Boolean;
var
  I: integer;
  mAuftragAnalyse: TAuftragAnalyse;
begin
  result := false;
  // for I := 0 to fAuftragAnalysenListe.Count-1 do
  // begin
  // mAuftragAnalyse := fAuftragAnalysenListe[i];
  // if (mAuftragAnalyse.fPaketNr > 0)
  // and (mAuftragAnalyse.fAnalyseNr = aAnalyseNr)
  // and(mAuftragAnalyse.fZeile = aZeile)
  // and(mAuftragAnalyse.fPaNr = aPaNr)then
  // begin
  // result := true;
  // aAuftragAnalyse := mAuftragAnalyse;
  // exit;
  // end;
  // end; //for
end;

function TPreisErmittlung.Metallpreis(aDateiNr, aMetallNr: integer; aFixParaPreisNr: byte): Real;
var
  fs: TFilestream;
  ParaFix: ParaFixType;
begin
  OpenParaFix(aDateiNr, fs);
  LoadParaFix(aMetallNr, ParaFix, fs);
  fs.Free;
  if (aFixParaPreisNr = 1) then
    result := ParaFix.Preis / 100
  else
    result := ParaFix.Preis2 / 100
end;

procedure TPreisErmittlung.Paketedurchsuchen(aPA: TPA);
var
  I, j, k, l, ze, mPaketNr, sn, p, jp: integer;
  b, found: Boolean;
  r: Real;
  mPreisAsInt: integer;
  st, sh: string;
  mPaketNrVorkommnisse: TPaketNrVorkommnisse; // array [1 .. 15] of Integer;
  mAuftragsZeilenVorkommnisse: TAuftragsZeilenVorkommnisse;
  // array [1 .. 15] of Integer;
  // mPakete: TDictionary<integer, TRelevantesPaket>;
  mEinPaket: TKombination;
  Stl: TStringlist;
  mPaketListenIndex: integer;
  mRelevantesPaket: TPreisfindungsPaket;
  mPaketAlleKundenList, mPaketExList: TPreisfindungsPaketListe;
  mPaketIstImAuftrag: Boolean;
  mLfdNrImPaketArr: integer;
  mPreisfindungsPaket: TPreisfindungsPaket;
  mAnzahlAnalysen: Integer;
begin
  Clear(fPaketArr, Sizeof(fPaketArr));
  mPaketExList := TPreisfindungsPaketListe.Create;
  aPA.RelevantePaketListe.Clear;
  fPaketListe.Clear;
  Stl := TStringlist.create;
  try
    Stl.Sorted := true;
    Stl.Duplicates := TDuplicates.dupIgnore;

    // Die Pakete des PA-Kunden in die lokale Paketliste eintragen
    mPaketExList.AddRange(aPA.fKundenPaketListe);
    // Die Pakete, die für alle Kunden gültig sind, in die lokale Paketliste eintragen
    mPaketExList.AddRange(fPaketeAlleKunden);
    mPaketExList.SortAnzahlDesc;

    for p := 0 to mPaketExList.Count - 1 do
    begin
      mPreisfindungsPaket:=  TPreisfindungsPaket(mPaketExList[p]);
      fPaketSatz := mPreisfindungsPaket.LadisPaket;
      mPaketNr := fPaketSatz.Nummer;

      mAnzahlAnalysen := 0;
      for I := 1 to 15
      do begin
        if (fPaketSatz.AnalyseArr15[I].e[1] > 0)
        then mAnzahlAnalysen := mAnzahlAnalysen + 1;
      end;//for

      // for I := 1 to 10 do
      // if fPaketSatz.NurKunde[I] > 0
      // then b := true; // einschränkung vorhanden

      //b := (aPA.fKundenPaketListe.FindByPaketNr(mPaketNr) <> nil);
      // 08.06.2019 den niedrigsten möglichen VK-Preis finden, falls mehrere Pakete möglich sind

      jp := 1;
      if (aPA.fKunde.PreisKategorie in [1 .. cMaxPreisKategorie])
      and (aPA.fKunde.PreisKategorie > jp)
      then jp := aPA.fKunde.PreisKategorie;

      // mEinPaket:= TKombination.create;
      // mEinPaket.fPreis := fPaketSatz.VkPreis[jp];
      // mEinPaket.LadisPaket := fPaketSatz;
      // mPakete.Add(mEinPaket);
      sh := Rdms(fPaketSatz.VkPreis[jp]);
      // Preis 1, 2 oder 3 nehmen, 12.06.2019 zum Sortieren verwenden
      I := Pos('.', sh);
      if I > 0
      then Delete(sh, I, 1);

      I := Pos(',', sh);
      if I > 0
      then Delete(sh, I, 1);

      mPreisAsInt := ValI(sh);
      mPreisfindungsPaket.BesterKundenPreisAsInt := mPreisAsInt;
      I := 99999999 - mPreisAsInt;

      // bedingt, dass max. 999999.99 EUR pro Paket berechnet werden dürfen
      sh := Rights('00000000' + Stri(I), 8);
      // der niedrigste Preis steht nach dem Sort oben!
//      if b // evtl. nicht nehmen
//      then b := not(aPA.fKundenPaketListe.FindByPaketNr(mPaketNr) <> nil);
      // for I := 1 to 10 do
      // if fPaketSatz.NurKunde[I] = fKuSatz.Nummer then
      // b := false;

//      if b = false
//      then
      begin
        // 15.02.2011 eingeschränkt um Kundennummer, false=ohne Einschränkung
        Stl.Add(Rights('0' + Stri(mAnzahlAnalysen), 2) + sh + Rights('00000000' + Stri(mPaketNr), 8));
//        mRelevantesPaket := TPreisfindungsPaket(aPA.RelevantePaketListe.FindByPaketNr(fPaketSatz.Nummer));
//        if (mRelevantesPaket = nil)
//        then begin
//          mRelevantesPaket := TPreisfindungsPaket.CreatePaket(fPaketSatz);
//          mRelevantesPaket.BesterKundenPreisAsInt := mPreisAsInt;
//          aPA.RelevantePaketListe.Add(mRelevantesPaket);
//        end; // if
      end;//if
      // 08.06.2019 sh erweitert um Rückwärts-Preis
    end; // for

    // TODO -cPreisermittlung: mPaketExList.SortierePreisDesc
    //aPA.RelevantePaketListe.SortAnzahlDesc;
    Stl.Sort; // enthält alle Pakete, die für diesen Kunden erlaubt sind (ohne-Kundeneinschränkung und nur-für-diesen-Kunden)
    // Stl.SaveToFile(NormDirVz+'Lafaktu\PaketStl.txt'); // 12.06.2019 testweise
    for k := Stl.Count - 1 downto 0 do
    // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket), erst ohne=1 dann mit=0 Kundeneinschränkung 08.06.2019
    begin // prüfe ein Paket, ob es vorhanden ist
      mPreisfindungsPaket:= TPreisfindungsPaket(mPaketExList.FindByPaketNr(ValNr(Copy(Stl[k], 11, 8))));
      fPaketSatz := mPreisfindungsPaket.LadisPaket;
      mPreisAsInt := mPreisfindungsPaket.BesterKundenPreisAsInt;
      //  Stl.Add(Rights('0' + Stri(j), 2) + sh + Rights('00000000' + Stri(mPaketNr), 8));
      // 10 stellen vorweg wg. Sort: Anz.Analysen + Preis.rückwärts
      Clear(mPaketNrVorkommnisse, Sizeof(mPaketNrVorkommnisse));
      Clear(mAuftragsZeilenVorkommnisse, Sizeof(mAuftragsZeilenVorkommnisse));
      FillChar(mPaketNrVorkommnisse, Sizeof(mPaketNrVorkommnisse), -1);
      for j := 1 to 15 do
      begin
        // mPaketNrVorkommnisse[j] := -1;
        // Die erste Analyse im Paket muss gesetzt sein.
        if fPaketSatz.AnalyseArr15[j].e[1] > 0 then
        begin
          mPaketNrVorkommnisse[j] := 0;
          // muss nicht vorhanden sein, nicht definiert
          aPA.AuftragAnalysenListe.FindPaketAnalysenNr(fPaketSatz.Nummer,
                                                       fPaketSatz.AnalyseArr15[j].e,
                                                       mPaketNrVorkommnisse,
                                                       mAuftragsZeilenVorkommnisse);
          // for ze := 1 to MaxPruefAuftrag do
          // begin

          // if fPaketArr[ze].PaketNr = 0
          // // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
          // then
          // if fProbenSatz.PruefAuftrag[ze].Art > 0 then
          // if (fProbenSatz.PruefAuftrag[ze].Status in [0, 1, 2])
          // // 1=erfaßt, 2=fertig, 3=deaktiviert
          // then
          // if fProbenSatz.PruefAuftrag[ze].PaNr = aPA.fFaktuSatz.PaNr then
          // begin
          // for l := 1 to 10 do // 10 oder-Verknüpfungen möglich
          // begin
          // if (fProbenSatz.PruefAuftrag[ze].Art div 10) = (fPaketSatz.AnalyseArr15[j].e[l] div 10) then
          // begin
          // mPaketNrVorkommnisse[j] := fPaketSatz.Nummer;
          // mPaketNrVorkommnisse[j] := ze;
          // end;
          // end; // for
          // end; // if
          // end;//for
        end; // if
        // end;
        // begin
        b := true;
        for I := 1 to 15 do
          if mPaketNrVorkommnisse[I] = 0
          then b := false;

        if b then
        begin
          mLfdNrImPaketArr := 0;
          for I := 1 to 15 do
          begin
            if mPaketNrVorkommnisse[I] > 0 then
            begin
              ze := mAuftragsZeilenVorkommnisse[I];
              mRelevantesPaket := TPreisfindungsPaket(aPA.RelevantePaketListe.FindByPaketNr(fPaketSatz.Nummer));

              if (mRelevantesPaket = nil)
              then begin
                mRelevantesPaket := TPreisfindungsPaket.CreatePaket(fPaketSatz);
                mRelevantesPaket.BesterKundenPreisAsInt := mPreisAsInt;
                aPA.RelevantePaketListe.Add(mRelevantesPaket);
              end; // if
//              mRelevantesPaket.BenoetigteAnalysenListe.Add(mPaketNrVorkommnisse[I]);

              fPaketArr[ze].PaketNr := fPaketSatz.Nummer;
              mLfdNrImPaketArr := mLfdNrImPaketArr + 1;
              // zur Kennung, nur bei 1 wirklich anzeigen
              fPaketArr[ze].lfdNr := mLfdNrImPaketArr;
              fPaketArr[ze].Ulfd := ze;

              st := GetPiKey(fProbenSatz.PruefAuftrag[ze].PBDat,
                             fProbenSatz.PruefAuftrag[ze].PBLfd);
              SetStr(st,
                     fPaketArr[mAuftragsZeilenVorkommnisse[I]].PB_Nr,
                     Sizeof(fPaketArr[mAuftragsZeilenVorkommnisse[I]].PB_Nr));
            end; // if
          end; // for
        end; // if
      end; // for
    end;
  finally
    mPaketExList.Free;
    Stl.Free;
  end;
end;

procedure TPreisErmittlung.PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
type
  AuftragPostenType_Lafaktu = record
    LaNummer: integer;
    Bezeichnung: array [1 .. 60] of achar;
    Menge: Real;
    Einzelpreis: Real;
    RabattPreis: int64;
    GesamtNetto: int64;
    MwstKz: byte;
    GesamtBrutto: int64;
    Einheit: char10;
    BemerkungKennz: integer; // z.B. wird nachgeliefert
    RabattProzentAlt: byte; // zwischen 0 und 100
    BiodataArbeit_: byte; // 04.08.2009 1=Biodata nicht mehr ab 2011
    PaketFlag: byte; // 26.03.2010 1=Paket statt Analyse
    StrukturKey: char11; // 07.01.2011 zur Kontobestimmung
    EinzelUsd: Real; // 24.08.2011 für Rg in US-$
    GesamtUsd: int64;
    RabattProzentNeu: Real; // 17.08.2012 MD einbauen, lazy-convert
    Reserve: array [158 .. 200] of byte;
  end;

var
  mAuftragAnalyse: TAuftragAnalyse;
  mFaktuSatzNr, I, j, ze, mPA_Nr, mPA_Index, z: integer;
  mPreis: Real;
  n64: int64;
  b: Boolean;
  mBemerkungPA: Ansistring;
  mPiStr: string;
  mPaNrStl, mBuchzeilePtr: TStringlistEx;
  mPB_Nummer: string;
  mPA_Datum: TDateTime;
  mKonto: integer;
  mPA_Status: TPA_Status;
  mPruefStatus: TPruefStatus;
  mFaktuDatum: TDateTime;
  // mAuftragAnalysenListe: TAuftragAnalysenListe;
  mKundenArray: TArray<TPair<integer, KundenType>>;
  mPA_Array: TArray<integer>;
  mPA_Ptr: TPA;
begin
  mPiStr := GetPiKey(aProbe.PiDat, aProbe.PiLfd);
  // diese Stringliste liefert alle Buchungen, die auftreten werden, mit Labcode/Paketnr,Preis usw.
  mPaNrStl := TStringlistEx.create;
  try
    fProbenSatz := aProbe;
    fProbenSatz.PiDat := DatumVali(DatumStri(fProbenSatz.PiDat));

    if aBuchStl = nil then
      aBuchStl := TStringlistEx.create;

    aBuchStl.Clear;
    fBuchStlPtr := aBuchStl;

    // Jede PA-Nr. einmal in die Liste aufnehmen
    for I := 1 to MaxPruefAuftrag do
    begin
      // 1=erfaßt, 2=fertig, 3=deaktiviert
      if (fProbenSatz.PruefAuftrag[I].Status in [0, 1, 2]) and
        (fProbenSatz.PruefAuftrag[I].PaNr > 0) and
        not fPA_Liste.ContainsKey(fProbenSatz.PruefAuftrag[I].PaNr) then
        (fPA_Liste.Add(fProbenSatz.PruefAuftrag[I].PaNr, TPA.create))
        // if (fProbenSatz.PruefAuftrag[i].Status in [0, 1, 2])
        // and (fProbenSatz.PruefAuftrag[i].PaNr > 0)
        // and(mPaNrStl.IndexOf(Stri(fProbenSatz.PruefAuftrag[i].PaNr)) < 0)
        // then mPaNrStl.Add(Stri(fProbenSatz.PruefAuftrag[i].PaNr));
    end; // for

    // Jede PA-Nr. aus der Liste
    mPA_Array := fPA_Liste.Keys.ToArray;
    for I := 0 to Length(mPA_Array) - 1 do
    begin
      mPA_Nr := mPA_Array[I];
      fPA_Liste.TryGetValue(mPA_Nr, mPA_Ptr);

      // Faktusatz mt der PA-Nr. laden.
      mFaktuSatzNr := FaktuVz.ReadInt(mPA_Nr);

      if (mFaktuSatzNr <= 0) then
        continue;

      fSeek(fFaktu, mFaktuSatzNr);
      fRead(fFaktu, mPA_Ptr.fFaktuSatz);
      // Kundensatz für mit der Kunden-Nr aus dem Faktusatz laden.
      GetKunde(mPA_Ptr.fFaktuSatz.KuNr, mPA_Ptr.fKunde);

      for j := 1 to MaxPruefAuftrag do
      begin
        if (fProbenSatz.PruefAuftrag[j].PaNr <> mPA_Nr) then
          continue;

        fProbenSatz.PruefAuftrag[j].PBDat :=
          DatumVali(DatumStri(fProbenSatz.PruefAuftrag[j].PBDat));
        if (GetKuNrFuerAuftrag(j, aProbe) = mPA_Ptr.fFaktuSatz.KuNr) then
        begin
          LoadAnalyseart(AnalyseVz.ReadInt(fProbenSatz.PruefAuftrag[j]
            .Art), fAnSatz);
          mAuftragAnalyse := TAuftragAnalyse.create;
          mAuftragAnalyse.fAnalyse := fAnSatz;
          mAuftragAnalyse.fZeile := j;
          // Den Auftragssatz an die AuftragAnalysenListe des aktuellen PAs hängen
          mPA_Ptr.AuftragAnalysenListe.Add(mAuftragAnalyse.Copy);
        end; // if
      end; // for

      // Alle aktiven Pakete in Listen sammeln
      FuellePaketListen(mPA_Ptr);
      mPA_Ptr.fKundenPaketListe.SortByPaketNr;
    end; // for

    fPaketeAlleKunden.SortByPaketNr;

    n64 := 0;
    for mPA_Index := 0 to Length(mPA_Array) - 1 do
    begin
      mPA_Nr := mPA_Array[mPA_Index];
      fPA_Liste.TryGetValue(mPA_Nr, mPA_Ptr);
      z := 0;

      Paketedurchsuchen(mPA_Ptr);
      BestimmePaketeFuerAuftragszeilen(mPA_Ptr);

      for I := 0 to mPA_Ptr.AuftragAnalysenListe.Count - 1 do
      begin
        mAuftragAnalyse := mPA_Ptr.fAuftragAnalysenListe[I];
        ze := mAuftragAnalyse.fZeile;
        fAnSatz := mAuftragAnalyse.fAnalyse;

        if (fProbenSatz.PruefAuftrag[ze].Art > 0) and
          (GetKuNrFuerAuftrag(ze, aProbe) = mPA_Ptr.fKunde.Nummer) and
          (not Assigned(aFilterPreisErmittelnFn) or
          aFilterPreisErmittelnFn(fProbenSatz, ze, mPA_Ptr.fFaktuSatz)) then
        begin
          // 1=erfaßt, 2=fertig, 3=deaktiviert
          if (fProbenSatz.PruefAuftrag[ze].Status in [0, 1, 2]) then
          begin
            if not TPruefSatz.StaticLoadPruefsatz(GetPruefKey(fProbenSatz.PiDat,
              fProbenSatz.PiLfd, ze), fPruefSatz) then
              continue;

            mPA_Datum := TConvertDatum.StaticIntDateToDateTime(mPA_Ptr.fFaktuSatz.PaDat);
            mFaktuDatum := TConvertDatum.StaticIntDateToDateTime(mPA_Ptr.fFaktuSatz.FaktuDat);
            mKonto := 0;
            mPA_Status := TPA_Status.pasOffen;
            mPruefStatus := TPruefStatus.psOffen;

            if (fProbenSatz.PruefAuftrag[ze].PaNr = mPA_Nr) then
            begin
              mPB_Nummer := GetPiKey(fPruefSatz.PBDat, fPruefSatz.PBLfd);
              CalcKostenstellen(fAnSatz);

              if fAnSatz.Nummer <> fProbenSatz.PruefAuftrag[ze].Art
              then AddInfo('Fehler bei Analysenart: gesucht=' +
                           Stri(fProbenSatz.PruefAuftrag[ze].Art) + '  gefunden=' +
                           Stri(fAnSatz.Nummer));

              // if IsPaketZeile(ze, fProbenSatz.PruefAuftrag[ze].Art, fPaNr , mAuftragAnalyse)
              if (mAuftragAnalyse.fPaketNr > 0) then
              begin
                fPaketSatz := fPaketeAlleKunden.FindByPaketNr(mAuftragAnalyse.fPaketNr, true (* sortiert *) ).LadisPaket;
                // GetPaket(mAuftragAnalyse.fPaketNr,fPaketSatz);

                if (mAuftragAnalyse.fPaketNr <> fPaketSatz.Nummer)
                then AddInfo('Fehler bei Paketen: gesucht=' +
                             Stri(mAuftragAnalyse.fPaketNr) + '  gefunden=' +
                             Stri(fPaketSatz.Nummer));
                j := 1;
                if (mPA_Ptr.fKunde.PreisKategorie in [1 .. cMaxPreisKategorie])
                and (mPA_Ptr.fKunde.PreisKategorie > j)
                then j := mPA_Ptr.fKunde.PreisKategorie;

                {
                  MS 26.01.2026
                  DoPaketPreis ist virtual und wird in TPrognose überschrieben.
                  Standardmäßig werden die Paketpreise nur in einer Probenanalysen-Zeile des betreffenden Paketes geschrieben.
                  Alle anderen Preise der Probenanalysen-Zeilen des Paketes werden auf 0 gesetzt.
                  Bei der Prognose werden die Paketpreise für jede Probenanalysen-Zeile in die DB geschrieben.
                }
                mPreis := DoPaketPreis(mAuftragAnalyse.fIsZuerstGefundenePaketZeile,
                                       fPaketSatz.VkPreis[j]);
                // if (mAuftragAnalyse.fIsZuerstGefundenePaketZeile)
                // then mPreis := fPaketSatz.VkPreis[j] // Preis 1, 2 oder 3 nehmen
                // else mPreis := 0;

                fPaketMwst16 := false;
                AddZeile( fPaketSatz.Nummer
                         ,mAuftragAnalyse.fPaketSubNr
                         ,fProbenSatz.PruefAuftrag[ze].Art
                         ,Strip(fPaketSatz.Kuerzel)
                         ,mPreis, false // notusedFlag
                         ,true // PaketFlag
                         ,ze
                         ,fPaketSatz
                         ,mPB_Nummer
                         ,mPA_Nr
                         ,mPA_Datum
                         ,mKonto
                         ,mPA_Status, mPruefStatus
                         ,fKostArr[1].Kostenstelle
                         ,fKostArr[2].Kostenstelle
                         ,fKostArr[3].Kostenstelle
                         ,fKostArr[4].Kostenstelle
                         ,fKostArr[5].Kostenstelle
                         ,fKostArr[1].Betrag / 100
                         ,fKostArr[2].Betrag / 100
                         ,fKostArr[3].Betrag / 100
                         ,fKostArr[4].Betrag / 100
                         ,fKostArr[5].Betrag / 100
                         ,mFaktuDatum
                         ,mPA_Ptr.fKunde);
                // Rest einfügen und Preis
                n64 := n64 + Val64(Rdm(mPreis));
                // der Nettopreis wird hier eingerechnet
                z := z + 1; // Posten zählen
              end // Paketpreis verwendet
              else // kein Paketpreis verwendet
              begin
                b := false;

                for j := 1 to fAnSatz.AnzahlWerte do
                  if fPruefSatz.Messwert[j].FixListItem > 0 then
                  begin
                    b := true;
                    break;
                  end;
                j := 1;
                if (mPA_Ptr.fKunde.PreisKategorie in [1 .. cMaxPreisKategorie])
                  and (mPA_Ptr.fKunde.PreisKategorie > j) then
                  j := mPA_Ptr.fKunde.PreisKategorie;

                if b // Schwermetalle usw
                then
                  j := 1; // grundsätzlich hier den ersten Preis nehmen. wg. Max s.u.
                mPreis := fAnSatz.VkPreis[j]; // Preis 1, 2 oder 3 nehmen
                mPreis := mPreis + SucheMetallpreis(fAnSatz, fPruefSatz,
                  mPA_Ptr.fKunde.FixParaPreisNr);
                // 25.07.2015 incl. Paketsuche
                if b // eigentlich nur bei Mineralien
                // hier Kennzeichen für nach-oben-begrenzen-auf-VK3 einbauen
                then
                  if fAnSatz.VkPreis[3] > fAnSatz.VkPreis[1]
                  then begin
                    if mPreis > fAnSatz.VkPreis[3]
                    then mPreis := fAnSatz.VkPreis[3]; // 27.05.09 begrenzt
                  end;

                AddZeile( 0 // Keine Paket-Nr
                         ,0 // Keine Paket-Sub-Nr
                         ,fProbenSatz.PruefAuftrag[ze].Art
                         ,Strip(fAnSatz.LangtextD)
                         ,mPreis
                         ,false
                         ,false
                         ,ze
                         ,fPaketSatz
                         ,mPB_Nummer
                         ,mPA_Nr
                         ,mPA_Datum
                         ,mKonto
                         ,mPA_Status
                         ,mPruefStatus
                         ,fKostArr[1].Kostenstelle
                         ,fKostArr[2].Kostenstelle
                         ,fKostArr[3].Kostenstelle
                         ,fKostArr[4].Kostenstelle
                         ,fKostArr[5].Kostenstelle
                         ,fKostArr[1].Betrag / 100
                         ,fKostArr[2].Betrag / 100
                         ,fKostArr[3].Betrag / 100
                         ,fKostArr[4].Betrag / 100
                         ,fKostArr[5].Betrag / 100
                         ,mFaktuDatum, mPA_Ptr.fKunde);
                // Rest einfügen vom Text, evtl. Preis
                n64 := n64 + Val64(Rdm(mPreis));
                z := z + 1; // Posten zählen
              end; // kein Paketpreis verwendet
            end; // if
          end; // if
        end; // if
      end; // for
      // mPaNrStl[mPA_Index] := mPaNrStl[mPA_Index] + '|' + Stri(z);
    end; // for

    Sonstig.GetStr(mBemerkungPA, mBemerkungPA, Length(aProbe.PaBemerkung));

    for I := 0 to aBuchStl.Count - 1 do
    begin
      mBuchzeilePtr := TStringlistEx(aBuchStl.Objects[I]);
      mBuchzeilePtr.Values[cHinweisPA] := mBemerkungPA;
      mBuchzeilePtr.Values[cHinweisPI] := BemerkungFileOpen(aProbe, false
        // keine Bemerkung erzeugen
        );
    end; // for
  except
    on e: Exception do
      Protokoll.AddFehlerEintrag('PI' + TProbe.Static_GetPI(aProbe) + ' -> ' +
        e.Message);
  end; // except
end;

{{
Prüft, ob das Paket Kunden zugeordnet ist und gibt die Kunden-Nummern in der Liste zurück.
Falls keine spezielle Zuordnung vorhanden ist, ist die Liste leer.
}
procedure TPreisErmittlung.PruefePaketZuordnung(aPaketSatz: PaketType; aKundenListe: TStringlist);
var
  I: integer;
begin
  aKundenListe.Clear;
  for I := 1 to Length(aPaketSatz.NurKunde) do
  begin
    if (aPaketSatz.NurKunde[I] > 0) then
      aKundenListe.Add(IntToStr(aPaketSatz.NurKunde[I]));
  end;
end;

function TPreisErmittlung.SucheMetallpreis(var AnSatz: AnalyseType; var Pruef: PruefType; aFixParaPreisNr: byte): Real;
// 25.07.2015
var
  I, j, k, l, len, nr, ParaNr, ListNr: integer;
  r, Preis: Real;
  b, b1: Boolean;
  Alt1Preis, Alt2Preis, Alt3Preis, Alt4Preis: Real;
  fn, st: string;
  Alt1Flag, Alt2Flag, Alt4Flag: array [1 .. 128] of byte;
  // array für Ziffern bis 999
  hStl: TStringlist;
  ParaDateiStl: TStringlist;
  ParaItemStl: TStringlist;
  ParaStl: TStringlist;
begin
  result := 0;
  b := false;
  for j := 1 to AnSatz.AnzahlWerte do
    if Pruef.Messwert[j].FixListItem > 0 then
      b := true;
  if b = false then
    exit; // fertig, es sind keine Preise vorhanden
  ParaDateiStl := TStringlist.create;
  for j := 1 to AnSatz.AnzahlWerte do
    if Pruef.Messwert[j].FixListItem > 0 then
    begin
      nr := AnSatz.Teil[j].FixListeNr;
      if ParaDateiStl.IndexOf(Stri(nr)) < 0 then
        ParaDateiStl.Add(Stri(nr));
    end;
  Clear(Alt1Flag, Sizeof(Alt1Flag));
  Alt1Preis := 0;
  Clear(Alt2Flag, Sizeof(Alt2Flag));
  Alt2Preis := 0;
  Alt3Preis := 0;
  Alt4Preis := 0;
  for k := 0 to ParaDateiStl.Count - 1 do
  begin
    ListNr := ValI(ParaDateiStl[k]);
    ParaStl := TStringlist.create;
    ParaItemStl := TStringlist.create;
    fn := NormDirVz + 'ParaPak' + Stri(ListNr) + '.TXT';
    if FileExists(fn) then
      ParaItemStl.LoadFromFile(fn);
    // falls die Datei nicht ex, dann wird Alt3Preis dennoch gefüllt
    for l := 0 to ParaItemStl.Count - 1 do
    begin
      st := ParaItemStl[l]; // 1+2+4=165,00  (Beispiel)
      if ValNr(st) > 0 then
      begin
        hStl := TStringlist.create;
        Preis := 0;
        I := Pos('=', st);
        if I > 0 then
          Preis := Valr(Copy(st, I + 1, 255)); // Preis für nachher merken
        while Length(st) > 0 do
        begin
          I := ValNr(st);
          if I > 0 then
            hStl.Add(Rights('000' + Stri(I), 3));
          I := Pos('+', st);
          if I > 0 then
            Delete(st, 1, I)
          else
            st := '';
        end;
        hStl.Sort; // aufsteigende Reihenfolge
        st := Rights('000' + Stri(hStl.Count), 3);
        for I := 0 to hStl.Count - 1 do
          st := st + hStl[I];
        st := st + '|' + Rdms(Preis);
        ParaStl.Add(st);
        // 003001002004|165.00  immer in 3er Blöcken, beginnt mit Länge
        hStl.Free;
      end;
    end;
    ParaStl.Sort; // in Reihenfolge der Längen bringen
    // erste Alternative suchen, von lang nach kurz
    for l := ParaStl.Count - 1 downto 0 do
    begin
      st := ParaStl[l];
      len := ValI(Copy(st, 1, 3));
      I := Pos('|', st); // Trenner für Preis
      Preis := Valr(Copy(st, I + 1, 255));
      b := true;
      for I := 1 to len do
      begin
        ParaNr := ValI(Copy(st, I * 3 + 1, 3));
        // Parameternummer aus dem String extrahieren
        b1 := false; // ist dieser Parameter vorhanden?
        for j := 1 to AnSatz.AnzahlWerte do
          if Pruef.Messwert[j].FixListItem > 0 then
            if Isset(j, Alt1Flag) = false then
              if AnSatz.Teil[j].FixListeNr = ListNr then
                if Pruef.Messwert[j].FixListItem = ParaNr then
                begin
                  b1 := true;
                  break;
                end;
        if b1 = false then
        begin
          b := false;
          break;
        end; // falls ein Punkt nicht gefunden, dann gilt diese Zeile nicht
      end;
      if b then // diese Zeile gilt, alle verwendeten Punkte per Flag ausblenden und Preis addieren
      begin
        Alt1Preis := Alt1Preis + Preis;
        for I := 1 to len do
        begin
          ParaNr := ValI(Copy(st, I * 3 + 1, 3));
          // Parameternummer aus dem String extrahieren
          for j := 1 to AnSatz.AnzahlWerte do
            if Pruef.Messwert[j].FixListItem > 0 then
              if Isset(j, Alt1Flag) = false then
                if AnSatz.Teil[j].FixListeNr = ListNr then
                  if Pruef.Messwert[j].FixListItem = ParaNr then
                    SetFlag(j, Alt1Flag); // wird damit ausgeblendet
        end;
      end;
    end;
    for j := 1 to AnSatz.AnzahlWerte do
      if Pruef.Messwert[j].FixListItem > 0 then
        if Isset(j, Alt1Flag) = false then
          if AnSatz.Teil[j].FixListeNr = ListNr then
            // dieser Parameter ist noch nicht im Preis enthalten
            Alt1Preis := Alt1Preis + Metallpreis(ListNr,
              Pruef.Messwert[j].FixListItem, aFixParaPreisNr);
    // zweite Alternative suchen, von kurz nach lang
    for l := 0 to ParaStl.Count - 1 do
    begin
      st := ParaStl[l];
      len := ValI(Copy(st, 1, 3));
      I := Pos('|', st); // Trenner für Preis
      Preis := Valr(Copy(st, I + 1, 255));
      b := true;
      for I := 1 to len do
      begin
        ParaNr := ValI(Copy(st, I * 3 + 1, 3));
        // Parameternummer aus dem String extrahieren
        b1 := false; // ist dieser Parameter vorhanden?
        for j := 1 to AnSatz.AnzahlWerte do
          if Pruef.Messwert[j].FixListItem > 0 then
            if Isset(j, Alt2Flag) = false then
              if AnSatz.Teil[j].FixListeNr = ListNr then
                if Pruef.Messwert[j].FixListItem = ParaNr then
                begin
                  b1 := true;
                  break;
                end;
        if b1 = false then
        begin
          b := false;
          break;
        end; // falls ein Punkt nicht gefunden, dann gilt diese Zeile nicht
      end;
      if b then // diese Zeile gilt, alle verwendeten Punkte per Flag ausblenden und Preis addieren
      begin
        Alt2Preis := Alt2Preis + Preis;
        for I := 1 to len do
        begin
          ParaNr := ValI(Copy(st, I * 3 + 1, 3));
          // Parameternummer aus dem String extrahieren
          for j := 1 to AnSatz.AnzahlWerte do
            if Pruef.Messwert[j].FixListItem > 0 then
              if Isset(j, Alt2Flag) = false then
                if AnSatz.Teil[j].FixListeNr = ListNr then
                  if Pruef.Messwert[j].FixListItem = ParaNr then
                    SetFlag(j, Alt2Flag); // wird damit ausgeblendet
        end;
      end;
    end;
    for j := 1 to AnSatz.AnzahlWerte do
      if Pruef.Messwert[j].FixListItem > 0 then
        if Isset(j, Alt2Flag) = false then
          if AnSatz.Teil[j].FixListeNr = ListNr then
            // dieser Parameter ist noch nicht im Preis enthalten
            Alt2Preis := Alt2Preis + Metallpreis(ListNr,
              Pruef.Messwert[j].FixListItem, aFixParaPreisNr);

    // dritte Alternative suchen, alle einzeln
    for j := 1 to AnSatz.AnzahlWerte do
      if Pruef.Messwert[j].FixListItem > 0 then
        if AnSatz.Teil[j].FixListeNr = ListNr // hier nur die aus dieser Liste
        then
          Alt3Preis := Alt3Preis + Metallpreis(ListNr,
            Pruef.Messwert[j].FixListItem, aFixParaPreisNr);
    // vierte Alternative suchen, Anzahl-Eintrag suchen
    I := 0;
    for j := 1 to AnSatz.AnzahlWerte do
      if Pruef.Messwert[j].FixListItem > 0 then
        if AnSatz.Teil[j].FixListeNr = ListNr // hier nur die aus dieser Liste
        then
          I := I + 1; // nur zählen
    st := 'PAK' + Stri(I) + '=';
    b1 := false;
    for l := 0 to ParaItemStl.Count - 1 do
      if Copy(NoBlank(ParaItemStl[l]), 1, Length(st)) = st then
      begin
        st := ParaItemStl[l];
        I := Pos('=', st);
        if I > 0 then
        begin
          b1 := true;
          Alt4Preis := Alt4Preis + Valr(Copy(st, I + 1, 255));
        end;
        break;
      end;
    if b1 = false then
      for j := 1 to AnSatz.AnzahlWerte do
        if Pruef.Messwert[j].FixListItem > 0 then
          if AnSatz.Teil[j].FixListeNr = ListNr // hier nur die aus dieser Liste
          then
            Alt4Preis := Alt4Preis + Metallpreis(ListNr,
              Pruef.Messwert[j].FixListItem, aFixParaPreisNr);

    ParaItemStl.Free;
    ParaStl.Free;
  end;
  r := Alt3Preis;
  if (Alt1Preis > 0) and (Alt1Preis < r) then
    r := Alt1Preis;
  if (Alt2Preis > 0) and (Alt2Preis < r) then
    r := Alt2Preis;
  if (Alt4Preis > 0) and (Alt4Preis < r) then
    r := Alt4Preis;

  result := r;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TAnalysenNrList ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
destructor TPreisErmittlung.TAnalysenNrList.destroy;
var
  s: string;
begin
  s := '';
  inherited;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TAuftragAnalyse ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPreisErmittlung.TAuftragAnalyse.Copy: TPreisErmittlung.TAuftragAnalyse;
begin
  result := TAuftragAnalyse.create;
  result.fAnalyse := fAnalyse;
  result.fPaketNr := fPaketNr;
  result.fPaketSubNr := fPaketSubNr;
  result.fZeile := fZeile;
  result.fIsZuerstGefundenePaketZeile := fIsZuerstGefundenePaketZeile;
end;

function TPreisErmittlung.TAuftragAnalyse.GetAnalyseNr: Integer;
begin
  result := fAnalyse.Nummer;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TPreisErmittlung.TAuftragAnalysenListe ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPreisErmittlung.TAuftragAnalysenListe.FindAnalysenNr(aAnalysenNr: integer): Boolean;
var
  I: integer;
begin
  result := false;
  for I := 0 to Count - 1 do
  begin
    if (items[I].AnalyseNr = aAnalysenNr) then
    begin
      result := true;
      exit;
    end;
  end;
end;

function TPreisErmittlung.TAuftragAnalysenListe.FindAnalysenPerAnalysenNr(aAnalysenNr: integer): TPreisErmittlung.TAuftragAnalyse;
var
  I: integer;
begin
  result := nil;
  for I := 0 to Count - 1 do
  begin
    if (items[I].AnalyseNr = aAnalysenNr) then
    begin
      result := items[I];
      exit;
    end;
  end;
end;

function TPreisErmittlung.TAuftragAnalysenListe.FindAnalysePerZeilenNr(aZeilenNr: integer): TPreisErmittlung.TAuftragAnalyse;
var
  I: integer;
begin
  result := nil;
  for I := 0 to Count - 1 do
  begin
    if (items[I].fZeile = aZeilenNr) then
    begin
      result := items[I];
      exit;
    end;
  end;
end;

procedure TPreisErmittlung.TAuftragAnalysenListe.FindPaketAnalysenNr(aPaketNr: integer; aPaketAnalysenNummern: TEineAnalyseKombination; var aPaketNrVorkommnisse: TPaketNrVorkommnisse; var aAuftragsZeilenVorkommnisse: TAuftragsZeilenVorkommnisse);
var
  I: integer;
  mAuftragAnalysePtr: TAuftragAnalyse;
begin
  if (aPaketAnalysenNummern[1] = 0)
  then exit;

  for I := 1 to Length(aPaketAnalysenNummern) do
  begin
    if (aPaketAnalysenNummern[I] = 0)
    then continue;

    mAuftragAnalysePtr := FindAnalysenPerAnalysenNr(aPaketAnalysenNummern[I]);
    if not(Assigned(mAuftragAnalysePtr))
    then break;

    if ((mAuftragAnalysePtr.AnalyseNr div 10) = (aPaketAnalysenNummern[I] div 10))
    then begin
      // mAuftragAnalysePtr.fPaketNr := aPaketNr;
      aPaketNrVorkommnisse[I] := aPaketNr;
      aAuftragsZeilenVorkommnisse[I] := mAuftragAnalysePtr.fZeile;
    end;
  end;
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TKombination *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisErmittlung.TKombination.create;
begin
  inherited create;
  fPaketAnalysenList := TDictionary<integer, TAnalysenNrList>.create;
end;

destructor TPreisErmittlung.TKombination.destroy;
begin
  fPaketAnalysenList.Free;
end;

procedure TPreisErmittlung.TKombination.AddAnalyseNr(aAnalyseNr: integer);
var
  I: integer;
  // mPaketZeile : TPaketZeile;
  mPaketSpalte: TPaketSpalte;
  j: integer;
begin
  // for j := 0 to mPaketZeile.fPaketSpaltenListe.Count-1 do
  // begin
  // mPaketSpalte := mPaketZeile.fPaketSpaltenListe[j];
  //
  // if(mPaketSpalte.fAnalyseNummer > 0)
  // and (fBenoetigtePaketSpaltenListe.IndexOf(i) = -1)
  // then fBenoetigtePaketSpaltenListe.Add(i);
  // end;//for
end;

procedure TPreisErmittlung.TKombination.AddPaket(aLadisPaket: PaketType);
var
  I: integer;
  mPaketSpalte: TPaketSpalte;
  j: integer;
begin
  // self.
  // LadisPaket := aLadisPaket;
  // for i := 1 to Length(LadisPaket.AnalyseArr15)do
  // begin
  // for j := 1 to Length(LadisPaket.AnalyseArr15[i].e)do
  // begin
  // if (LadisPaket.AnalyseArr15[i].e[j] > 0)then
  // begin
  // mPaketSpalte := TPaketSpalte.create;
  // mPaketSpalte.fAnalyseNummer := LadisPaket.AnalyseArr15[i].e[j];
  // mPaketSpalte.fPaketSpalte := i;
  //
  /// /        mPaketZeile.fPaketSpaltenListe.Add(mPaketSpalte);
  // end;
  // end;//for
  // end;//for
end;

function TPreisErmittlung.TKombination.Copy: TPreisErmittlung.TKombination;
var
  mAnalyse: TPair<integer, TAnalysenNrList>;
begin
  result := TKombination.create;
  for mAnalyse in fPaketAnalysenList do
    result.fPaketAnalysenList.Add(mAnalyse.Key, mAnalyse.Value);
end;

function TPreisErmittlung.TKombination.FindPaketAnalysenNr(aPaketNr: integer): TPreisErmittlung.TAnalysenNrList;
begin
  if not fPaketAnalysenList.TryGetValue(aPaketNr, result) then
    result := nil;
end;

function TPreisErmittlung.TKombination.GetAnzahl: Integer;
begin
  result := fPaketAnalysenList.Count;
end;

function TPreisErmittlung.TKombination.GetAnzahlAnalyen: Integer;
begin
  result := AnalysenList.Count;
end;

function TPreisErmittlung.TKombination.PaketGefunden(aImAuftragGefundeneAnalysen : TAuftragAnalysenListe): Boolean;
var
  I: integer;
  mSpalte: integer;
  mAuftragAnalyse: TAuftragAnalyse;
  j: integer;
begin
  result := false;
  // Alle zur Bestimmung eines Paketes benoetigten Spalten pruefen.
  // for I := 0 to fAnalysenList.Count - 1 do
  // begin
  // result := false;
  // mSpalte := fBenoetigteAnalysenListe[i];
  // // Alle im Auftrag gefundenen Analysen-Spalten mit der benoetigeten Spalte vergleichen
  // for j := 0 to aImAuftragGefundeneAnalysen.Count-1 do
  // begin
  // mAuftragAnalyse := aImAuftragGefundeneAnalysen[j];
  // // Ist die Paket-Spalte der im Auftrag gefundenen Analyse gleich der benoetigten Spalte?
  // if(mSpalte = mAuftragAnalyse.fPaketSpalte) then
  // begin
  // // Die Paket-Spalte der im Auftrag gefundenen Analyse ist gleich der benoetigten Spalte.
  // // Damit ist die benoetigte Spalte gefunden und ein weitersuchen ist ueberfluessig.
  // // Die innere Schleife kann beendet werden.
  // result := true;
  // break;
  // end;
  // end;
  //
  // // Ist keine der im Auftrag gefundenen Analysen(-Spalten) die benoetigte Spalte?
  // if not result then
  // // Keine der im Auftrag gefundenen Analysen(-Spalten) ist die benoetigte Spalte.
  // // Weitersuchen ist daher nicht noetig.
  // exit;
  // end;//for
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TKombinationsList **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPreisErmittlung.TKombinationsList.SortiereAnzahlAnalysen;
var
  mSortAnzahlAnalysenDesc: TPreisErmittlung.TKombinationsList.
    TSortAnzahlAnalysenDesc;
begin
  mSortAnzahlAnalysenDesc := TPreisErmittlung.TKombinationsList.
    TSortAnzahlAnalysenDesc.create;
  try
    Sort(mSortAnzahlAnalysenDesc);
  finally
    mSortAnzahlAnalysenDesc.Free;
  end;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TKombinationsList.TSortAnzahlAnalysenDesc **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPreisErmittlung.TKombinationsList.TSortAnzahlAnalysenDesc.Compare(const aKombination1, aKombination2: TKombination): Integer;
begin
  result := aKombination2.AnzahlAnalyen - aKombination1.AnzahlAnalyen;
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPreisErmittlung.TPA *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisErmittlung.TPA.create;
begin
  inherited create;
  fAuftragAnalysenListe := TPreisErmittlung.TAuftragAnalysenListe.create();
  fRelevantePaketListe := TPreisErmittlung.TPreisfindungsPaketListe.create();
  fKombinationsList := TPreisErmittlung.TKombinationsList.create();
  fKundenPaketListe := TPreisfindungsPaketListe.create();
end;

destructor TPreisErmittlung.TPA.destroy;
begin
  FreeAndNil(fKundenPaketListe);
  FreeAndNil(fKombinationsList);
  FreeAndNil(fRelevantePaketListe);
  FreeAndNil(fAuftragAnalysenListe);
  inherited destroy;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TRelevantesPaket ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisErmittlung.TPreisfindungsPaket.CreatePaket(aLadisPaket: PaketType);
begin
  inherited CreatePaket(aLadisPaket);
  fBenoetigteAnalysenListe := TList<integer>.create;
end;

destructor TPreisErmittlung.TPreisfindungsPaket.destroy;
begin
  fBenoetigteAnalysenListe.Free;
  inherited destroy;
end;

procedure TPreisErmittlung.TPreisfindungsPaket.AddAnalyseNr(aAnalyseNr: integer);
begin
end;

function TPreisErmittlung.TPreisfindungsPaket.Copy: TPreisErmittlung.TKombination;
begin
end;

function TPreisErmittlung.TPreisfindungsPaket.GetAnzahlAnalysen: Integer;
begin
  result := BenoetigteAnalysenListe.Count;
end;

function TPreisErmittlung.TPreisfindungsPaket.PaketGefunden(aImAuftragGefundeneAnalysen : TAuftragAnalysenListe): Boolean;
begin
end;

{ TPreisErmittlung.TPreisfindungsPaketListe.TSortBesterKundenPreis }

function TPreisErmittlung.TPreisfindungsPaketListe.TSortBesterKundenPreis.Compare(const aPreisfindungsPaket1, aPreisfindungsPaket2: TPaketEx): Integer;
begin
  result := TPreisfindungsPaket(aPreisfindungsPaket1).BesterKundenPreisAsInt - TPreisfindungsPaket(aPreisfindungsPaket2).BesterKundenPreisAsInt;
end;

{ TPreisErmittlung.TPreisfindungsPaketListe }

procedure TPreisErmittlung.TPreisfindungsPaketListe.Add(aLadisPaket: PaketType);
begin
  Add(TPreisfindungsPaket.CreatePaket(aLadisPaket));
end;

procedure TPreisErmittlung.TPreisfindungsPaketListe.SortAnzahlDesc;
var
 mSortAnzahlAnalysenDesc: TSortAnzahlAnalysenDesc;
begin
  mSortAnzahlAnalysenDesc:= TSortAnzahlAnalysenDesc.Create;
  try
    Sort(mSortAnzahlAnalysenDesc);
  finally
    mSortAnzahlAnalysenDesc.Free;
  end;
end;

procedure TPreisErmittlung.TPreisfindungsPaketListe.SortBesterKundenPreis;
var
 mSortBesterKundenPreis: TSortBesterKundenPreis;
begin
  mSortBesterKundenPreis:= TSortBesterKundenPreis.Create;
  try
    Sort(mSortBesterKundenPreis);
  finally
    mSortBesterKundenPreis.Free;
  end;
end;

{ TPreisErmittlung.TPreisfindungsPaketListe.TSortAnzahlAnalysenDesc }

function TPreisErmittlung.TPreisfindungsPaketListe.TSortAnzahlAnalysenDesc.Compare(const aPreisfindungsPaket1, aPreisfindungsPaket2: TPaketEx): Integer;
begin
  result := TPreisfindungsPaket(aPreisfindungsPaket2).AnzahlAnalysen - TPreisfindungsPaket(aPreisfindungsPaket1).AnzahlAnalysen;
end;

end.
