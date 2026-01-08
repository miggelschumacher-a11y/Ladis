unit uPrognose;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, Typen, uStringlistEx, System.Generics.Collections,
  Generics.Defaults, uObjectList, uProbe, uPerformanceInfo, uProtokoll, uPrognoseDB;

type
  TPrognose = class;
//  TPrognoseSaveFn = reference to procedure(aPerformanceInfo: TPerformanceInfo);

  TPrognose = class(TInterfacedObject)
  private
    type
      TPaketFund = class
        fPaketNr: Integer;
        ErsterFundImAuftrag: Boolean;
      end;

      TAuftragAnalyse = class(TObject)
        fAnalyseNr: Integer;
        fPaketNr: Integer;
        fPaketSpalte: Integer;
        fPaketSubNr: Integer;
        fPaNr: Integer;
        fZeile: Integer;
        fPaketErsterFund:TPaketFund;
        constructor create; reintroduce;
        destructor destroy; override;
        function GetIsZuerstGefundenePaketZeile: Boolean;
        property IsZuerstGefundenePaketZeile: Boolean read GetIsZuerstGefundenePaketZeile;
        function Copy: TPrognose.TAuftragAnalyse;
      end;

      TAuftragAnalysenListe = class(TObjectList<TAuftragAnalyse>)
        function FindAnalysenNr(aAnalysenNr : integer): Boolean;
        function FindAnalysePerZeilenNr(aZeilenNr: integer): TPrognose.TAuftragAnalyse;
      end;

      TPaketSpalte = class(TObject)
        fAnalyseNummer: Integer;
        fPaketSpalte: Integer;
      end;

      TPaketZeile = class(TObject)
        fAnzahl: Integer;
        fPaketSpaltenListe: TList<TPaketSpalte>;
        constructor create; reintroduce;
        destructor destroy; override;
      end;

      TPaket = class(TObject)
      strict private
        fLadisPaket: PaketType;
      private
        function PaketGefunden(aImAuftragGefundeneAnalysen: TAuftragAnalysenListe): Boolean;
      public
        fBenoetigtePaketSpaltenListe: TList<Integer>;
        fPaketZeilenListe: TObjectList<TPaketZeile>;
        constructor create; reintroduce;
        destructor destroy; override;
        procedure AddLadisPaket(aLadisPaket: PaketType);
        function Copy: TPrognose.TPaket;
        property LadisPaket: PaketType read fLadisPaket;
      end;

      TPaketList = class(TObjectList<TPaket>)
        function Find(aPaketNr : integer): TPrognose.TPaket;
        procedure SortiereAnalyseZeile(aAnalysenListe : TAuftragAnalysenListe);
      end;

  private
      fAuftragAnalysenListe: TPrognose.TAuftragAnalysenListe;
      fCancelPrognoseZeitraum: Boolean;
      fPaketListe: TPrognose.TPaketList;
      fLadisMitarbeiterNr: Integer;
      fProtokoll: TProtokoll;
      fMitProtokoll: Boolean;
      fPrognoseDB: TPrognoseDB;
    procedure AddInfo(const aText: string);
    procedure BestimmePaketeFuerAuftragszeilen(aPaNr: Integer);
    function HoleAnalyseAuftragIndex(aAnalyseNr: Integer; aAuftragAnalysenListe, aIgnorelist: TStringlistEx): Integer;
    function IsPaketZeile(aZeile, aAnalyseNr, aPaNr: Integer; out aAuftragAnalyse: TAuftragAnalyse): Boolean;
    procedure ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean);
  public
    const
      cAnalyseNr = 'AnalyseNr';
      cBezeichnung = 'Bezeichnung';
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
      cLadisMitarbeiterNr = 'LadisMitarbeiterNr';
      cHinweisPI = 'HinweisPI';
      cHinweisPA = 'HinweisPA';
    constructor Create; reintroduce;
    destructor Destroy; reintroduce; override;
    procedure CancelPrognoseZeitraum(Sender: TObject);
    procedure DoPrognose(aProbe: TProbe; aDoProtokoll: Boolean);
    procedure DoPrognoseZeitraum(aVonDatum, aBisDatum: TDateTime; aShowProgressBar: Boolean = true);
    procedure PreiseErmitteln(aProbe: ProbenType; aKunde: KundenType; var aAnzahlPAs, aAnzahlPos: Integer; var aEndbetrag: real; var aPaNrStl, aBuchStl: TStringlistEx);
    class procedure StaticDoPrognose(aProbe: TProbe; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean); overload; static;
    class procedure StaticDoPrognosePI_List(aPI_List: TStringList; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean); overload; static;
    class procedure StaticDoPrognose(aAnalysen: TStringlistEx; aMitProtokoll: Boolean; aInfo: TStringlistEx = nil); overload; static;
    class procedure StaticDoPrognoseAktuellerMonat(aMitProtokoll: Boolean); static;
    class procedure StaticDoPrognoseZeitraum(aVonDatum: TDateTime; aMitProtokoll: Boolean; aBisDatum: TDateTime = 0); static;
    property LadisMitarbeiterNr: Integer read fLadisMitarbeiterNr write fLadisMitarbeiterNr;
    property Protokoll: TProtokoll read fProtokoll;
    property MitProtokoll: Boolean read fMitProtokoll write fMitProtokoll;
    property PrognoseDB: TPrognoseDB read fPrognoseDB;
  end;

implementation

uses
  Calls, Sonstig, NetzIO, dPerformanceInfo, uEmail, JclAnsiStrings, DateUtils, uKunde,
  JvProgressDialog, uEvalDB, uPruefsatz, Bemerkung, uDatei, Inifiles, dDB;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPrognose ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognose.Create;
begin
  inherited Create;
  fPaketListe := TPaketList.Create;
  fAuftragAnalysenListe := TAuftragAnalysenListe.Create;
  fProtokoll :=  TProtokoll.Create( ExtractFilePath(ParamStr(0)) +'Prognose-Check'
                                   ,'Prognose-Check'
                                   ,'.prot' // Prot-Datei-Extension
                                   ,30 // TageZurueck
                                   , 100000 // MaxProtZeilen
                                   ,uqfTag
                                   ,' --- Start-Prognose-Check' // HeaderSuffix,
                                   ,' --- End-Prognose-Check' // FooterSuffix
                                   ,TEmail.TEmailTyp.Prognose
                                   ,'Fehler bei Prognose-Check');
  fPrognoseDB := TPrognoseDB.Create(DataDB.MainCon);
end;

destructor TPrognose.Destroy;
begin
  FreeAndNil(fPrognoseDB);
  FreeAndNil(fProtokoll);
  fAuftragAnalysenListe.Free;
  fPaketListe.Free;
  inherited Destroy;
end;

procedure TPrognose.AddInfo(const aText: string);
begin
end;

procedure TPrognose.BestimmePaketeFuerAuftragszeilen(aPaNr: Integer);
var
  mPaket : TPaket;
  mAuftragAnalyse : TAuftragAnalyse;
  I: Integer;
  j: Integer;
  m: Integer;
  n: Integer;
  k: Integer;
  mPaketZeile : TPaketZeile;
  mPaketSpalte : TPaketSpalte;
  // Eine Kopie für jede gefundene Auftrags-Analyse wird in dieser Liste verwaltet.
  mGefundeneAnalysenListe : TAuftragAnalysenListe;
  mPaketGefunden : Boolean;
  // Falls ein Paket in einem Auftrag vorkommt, werden die entsprechenden
  // Auftragzeilen mit der Paket-Nr und der Paket-Sub-Nr versehen.
  // Sollte mehrere Pakete in einem Auftrag mehrfach vorkommen, ist die Paket-Sub-Nr
  // im ersten Paket 1 im zweiten 2 usw.
  mPaketSubNr : Integer;
begin
  mGefundeneAnalysenListe := TAuftragAnalysenListe.Create;
  try
    // Bei Start der Paket-Pruefung ist mPaketSubNr 1
    mPaketSubNr := 1;
    // Alle in Frage kommenden Pakete sind in "fPaketListe".
    // Sie sind aber nocht nicht den einzelnen Auftrags-Analysen zugeordnet.
    for j := 0 to fPaketListe.Count-1 do
    begin
      mPaket := fPaketListe[j];
      // Nach dem Finden eines Paketes in den Auftragszeilen, werden diese nochmal geprueft,
      // denn es ist kann sein, dass das gleiche Paket mehrfach im Auftrag vorhanden ist.
      repeat
        // Hier ist praktisch der Startpunkt des Pruefens der Paketzeilen.
        // Daher die Liste fuer die gefundenen Analysen leeren.
        mGefundeneAnalysenListe.Clear;
        // Jetzt alle Paketzeilen pruefen.
        for k := 0 to fPaketListe[j].fPaketZeilenListe.Count-1 do
        begin
          mPaketZeile := fPaketListe[j].fPaketZeilenListe[k];
          // Alle Auftrags-Analysen mit allen Paketzeilen-Analysen vergleichen.
          for I := 0 to fAuftragAnalysenListe.Count-1 do
          begin
            mPaketGefunden := false;
            mAuftragAnalyse := fAuftragAnalysenListe[i];
            // Ist schon eine Paket-Nr. zugeordnet?
            if(mAuftragAnalyse.fPaketNr > 0)
            // oder ist die PaNr ungleich Parameter-PaNr? (Pakete werden nur bei gleicher PaNr zugeordnet!)
            or(mAuftragAnalyse.fPaNr <> aPaNr)
            // ...oder ist die Analysen-Nr schon in "mGefundeneAnalysenListe"?
            or(mGefundeneAnalysenListe.FindAnalysenNr(mAuftragAnalyse.fAnalyseNr))
            then continue;

            // Die aktuelle Auftragszeile "mAuftragAnalyse" mit den Paketspalten vergleichen
            for m := 0 to mPaketZeile.fPaketSpaltenListe.count-1
            do begin
              mPaketSpalte := mPaketZeile.fPaketSpaltenListe[m];
              // Ist die Paketspalte gueltig?
              if(mPaketSpalte.fAnalyseNummer <= 0)
              then continue;

              // Ist Analysen-Nr der Paketspalte gleich der Auftrags-Analyse?
              if((mPaketSpalte.fAnalyseNummer div 10) = (mAuftragAnalyse.fAnalyseNr div 10))
              then begin
                // Die Auftrag-Analysen-Nummer entspricht der Paket-Spalten-Analyse-Nummer
                // Die Paket-Spalten-Nummer in "mAuftragAnalyse" schreiben
                mAuftragAnalyse.fPaketSpalte := mPaketSpalte.fPaketSpalte;
                // Die Auftrags-Analyse in die Liste der fuer das aktuelle Paket gefundenen Auftrags-Analysen kopieren.
                mGefundeneAnalysenListe.Add(mAuftragAnalyse.Copy);
                // Ist das Paket vollstaendig vorhanden?
                if mPaket.PaketGefunden(mGefundeneAnalysenListe)
                then begin
                  // Das Paket ist vollstaendig vorhanden.
                  // Jetzt alle fuer das aktuelle Paket gefundenen Auftrags-Analysen durchlaufen.
                  for n := 0 to mGefundeneAnalysenListe.Count -1
                  do begin
                    // Anhand der Auftragszeile "mGefundeneAnalysenListe[n].fZeile" die originale AuftragAnalyse suchen.
                    // (Die muss zu finden sein, da die Auftragszeile aus "mGefundeneAnalysenListe[n]" ja eine Kopie davon ist.)
                    mAuftragAnalyse := fAuftragAnalysenListe.FindAnalysePerZeilenNr(mGefundeneAnalysenListe[n].fZeile);
                    // Paket-Nr setzen.
                    mAuftragAnalyse.fPaketNr := fPaketListe[j].LadisPaket.Nummer;
                    mAuftragAnalyse.fPaketErsterFund.fPaketNr := fPaketListe[j].LadisPaket.Nummer;
                    mAuftragAnalyse.fPaketErsterFund.ErsterFundImAuftrag := (n = 0);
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
              end;

              // Ist das Paket gefunden worden?
              if mPaketGefunden
                // Das Paket ist gefunden worden.
                // Die Paket-Spalten muessen nicht mehr weiter geprueft werden.
              then break;
            end; //for

            // Ist das Paket gefunden worden?
            if mPaketGefunden
              // Das Paket ist gefunden worden
              // Die Auftrags-Analysen muessen nicht mehr weiter geprueft werden.
            then break;
          end; // for

          // Ist das Paket gefunden worden?
          if mPaketGefunden
            // Das Paket ist gefunden worden
            // Die Paket-Zeilen muessen nicht mehr weiter geprueft werden.
          then break;
        end; //for

        // Wenn das Paket gefunden worden ist, pruefen, ob es nochmal vorhanden ist.
        // Ist das Paket gefunden worden?
      until (not mPaketGefunden);
      // Naechstes Paket holen.
    end; //for
  finally
    mGefundeneAnalysenListe.Free;
  end;
end;

procedure TPrognose.CancelPrognoseZeitraum(Sender: TObject);
begin
  fCancelPrognoseZeitraum := true;
end;

procedure TPrognose.DoPrognose(aProbe: TProbe; aDoProtokoll: Boolean);
var
  I: Integer;
  mAnzahlPAs, mAnzahlPos: Integer;
  mEndbetrag: real;
  mPaNrStl, mBuchStl: TStringlistEx;
begin
  mPaNrStl := TStringlistEx.Create;
  mBuchStl := TStringlistEx.Create;
  try
    for i := 0 to aProbe.KundenListe.Count-1 do
    begin
      mPaNrStl.Clear;
      mBuchStl.Clear;
      mAnzahlPAs := 0;
      mAnzahlPos := 0;
      mEndbetrag := 0;

      if Application.Terminated
      then exit;

      PreiseErmitteln(aProbe.LadisProbe,
                      aProbe.KundenListe[i].LadisKunde ,
                      mAnzahlPAs,
                      mAnzahlPos,
                      mEndbetrag,
                      mPaNrStl,
                      mBuchStl);

      if Application.Terminated
      then exit;

      ResultsToDB(mBuchStl,
                  aDoProtokoll);
    end;
  finally
    mPaNrStl.Free;
    mBuchStl.Free;
  end;
end;

procedure TPrognose.DoPrognoseZeitraum(aVonDatum, aBisDatum: TDateTime; aShowProgressBar: Boolean = true);
var
  mProbe : TProbe;
  mDatum : TDateTime;
  mBisDatum : TDateTime;
  mLadisDatum : Integer;
  mPiLfdNr : Integer;
  s,mPiStr : String;
  I: Integer;
  mKusatz : KundenType;
  mInfoWin : TJvProgressDialog;
  mTagNr : integer;
  mTagMaxTage : integer;
  mMaxLfdNr: integer;
begin
  if (aBisDatum = 0)
  then mBisDatum := Trunc(now)
  else mBisDatum := Trunc(aBisDatum);

  if(aShowProgressBar)
  then mInfoWin:= TJvProgressDialog.Create(nil)
  else mInfoWin:= nil;

  try
    fCancelPrognoseZeitraum := false;
    mDatum := Trunc(aVonDatum);
    mTagMaxTage := DaysBetween(mBisDatum, mDatum) + 1;
    mMaxLfdNr := 9999;

    if Assigned(mInfoWin)
    then begin
      mInfoWin.ScreenPosition := poScreenCenter;
      mInfoWin.Max := mMaxLfdNr;
      mInfoWin.Caption := 'Prognosen-Check';
      mInfoWin.Show;
      mInfoWin.OnCancel := CancelPrognoseZeitraum;
    end;//if

    mTagNr := 1;
    Application.ProcessMessages;

    if MitProtokoll
    then Protokoll.ProtokollStart();

    while(mDatum <= mBisDatum)
    do begin
      s := FormatDatetime('dd.mm.yyyy', mDatum);
      mLadisDatum := DatumVali(s);

      if Assigned(mInfoWin)
      then begin
        mInfoWin.Caption := Format('Prognosen-Check Tag %d/%d',[mTagNr,mTagMaxTage]);
        mInfoWin.Text := 'Prüfe Proben am ' + s;
        mInfoWin.Position := 0;
      end;//if

      Inc(mTagNr);

      for mPiLfdNr := 1 to mMaxLfdNr
      do begin
        if Application.Terminated
        then exit;

        mPiStr := GetPiKey(mLadisDatum, mPiLfdNr);
        mProbe := TProbe.Create;
        try
          if Application.Terminated
          then exit;

          if mProbe.LoadProbe(mPiStr)
          then begin
            GetKunde(mProbe.LadisProbe.KundenNummer0, mKusatz);
            mProbe.KundenListe.Add(TKunde.Create(mKusatz));

            if Application.Terminated
            then exit;

            // Jetzt die Prognose durchfuehren.
            DoPrognose(mProbe,
                       true // aDoProtokoll
                      );
          end;

          if Application.Terminated
          then exit;

          if Assigned(mInfoWin)
          then begin
            mInfoWin.Position := mInfoWin.Position + 1;
            Application.ProcessMessages;
          end;//if
        finally
          mProbe.Free;
        end;

        if fCancelPrognoseZeitraum
        then exit;
      end; //for
      mDatum := IncDay(mDatum);
    end; //while
  finally
    if Assigned(mInfoWin)
    then mInfoWin.Free;

    if MitProtokoll
    then Protokoll.ProtokollEnde();
  end;
end;

function TPrognose.HoleAnalyseAuftragIndex(aAnalyseNr: Integer; aAuftragAnalysenListe, aIgnorelist: TStringlistEx): Integer;
var
  i : integer;
begin
  result := -1;
  for I := 0 to aAuftragAnalysenListe.count-1 do
  begin
    if (TAuftragAnalyse(aAuftragAnalysenListe.Objects[i]).fAnalyseNr = aAnalyseNr)
    and (not Assigned(aIgnorelist) or (aIgnorelist.IndexOf(IntToStr(i)) = -1)) then
    begin
      result := i;
      exit;
    end;
  end;
end;

function TPrognose.IsPaketZeile(aZeile, aAnalyseNr, aPaNr: Integer; out aAuftragAnalyse: TAuftragAnalyse): Boolean;
var
  I: Integer;
  mAuftragAnalyse: TAuftragAnalyse;
begin
  result := false;
  for I := 0 to fAuftragAnalysenListe.Count-1 do
  begin
    mAuftragAnalyse := fAuftragAnalysenListe[i];
    if (mAuftragAnalyse.fPaketNr > 0)
    and (mAuftragAnalyse.fAnalyseNr = aAnalyseNr)
    and(mAuftragAnalyse.fZeile = aZeile)
    and(mAuftragAnalyse.fPaNr = aPaNr)then
    begin
      result := true;
      aAuftragAnalyse := mAuftragAnalyse;
      exit;
    end;
  end; //for
end;

procedure TPrognose.PreiseErmitteln(aProbe: ProbenType; aKunde: KundenType; var aAnzahlPAs, aAnzahlPos: Integer; var aEndbetrag: real; var aPaNrStl, aBuchStl: TStringlistEx);
type
  AuftragPostenType_LaFaktu = record
    LaNummer: Integer;
    Bezeichnung: array [1 .. 60] of achar;
    Menge: real;
    Einzelpreis: real;
    RabattPreis: int64;
    GesamtNetto: int64;
    MwstKz: byte;
    GesamtBrutto: int64;
    Einheit: char10;
    BemerkungKennz: Integer; // z.B. wird nachgeliefert
    RabattProzentAlt: byte; // zwischen 0 und 100
    BiodataArbeit_: byte; // 04.08.2009 1=Biodata nicht mehr ab 2011
    PaketFlag: byte; // 26.03.2010 1=Paket statt Analyse
    StrukturKey: char11; // 07.01.2011 zur Kontobestimmung
    EinzelUsd: real; // 24.08.2011 für Rg in US-$
    GesamtUsd: int64;
    RabattProzentNeu: real; // 17.08.2012 MD einbauen, lazy-convert
    Reserve: array [158 .. 200] of byte;
  end;

var
  mPaketNr: Integer;
  mAuftragAnalyse : TAuftragAnalyse;
  I, j, k, ze, mPaSn, mPaNr, z: Integer;
  mPreis, r1, r2: real;
  n64: int64;
  b, mPaketMwst16: Boolean;
  st: string;
  // BuchStl,PaNrStl : TStringlist;
  mKuSatz: KundenType;
  mAnSatz: AnalyseType;
  mAuSatz: AuftragPostenType_LaFaktu;
  mProbenSatz: Probentype;
  mPruefSatz: PruefType;
  mPaketSatz: PaketType;
  mPaketArr: array [1 .. MaxPruefAuftrag] of record PaketNr, lfdNr: Integer;
  mPaketIndex: Integer;
  mPB_Nr: char20;
end;

  function Metallpreis(DateiNr, MetallNr: Integer; aFixParaPreisNr : byte): real;
  var
    fs: TFilestream;
    ParaFix: ParaFixType;
  begin
    OpenParaFix(DateiNr, fs);
    LoadParaFix(MetallNr, ParaFix, fs);
    fs.Free;
    if (aFixParaPreisNr = 1) then
      result := ParaFix.Preis / 100
    else
      result := ParaFix.Preis2 / 100
  end;

  function SucheMetallpreis(var AnSatz: AnalyseType; var Pruef: PruefType; aFixParaPreisNr : byte): real;
  // 25.07.2015
  var
    I, j, k, l, len, nr, ParaNr, ListNr: Integer;
    r, Preis: real;
    b, b1: Boolean;
    Alt1Preis, Alt2Preis, Alt3Preis, Alt4Preis: real;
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
    ParaDateiStl := TStringlist.Create;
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
      ParaStl := TStringlist.Create;
      ParaItemStl := TStringlist.Create;
      fn := NormDirVz + 'ParaPak' + Stri(ListNr) + '.TXT';
      if FileExists(fn) then
        ParaItemStl.LoadFromFile(fn);
      // falls die Datei nicht ex, dann wird Alt3Preis dennoch gefüllt
      for l := 0 to ParaItemStl.Count - 1 do
      begin
        st := ParaItemStl[l]; // 1+2+4=165,00  (Beispiel)
        if ValNr(st) > 0 then
        begin
          hStl := TStringlist.Create;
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
              Alt1Preis := Alt1Preis + Metallpreis(ListNr,Pruef.Messwert[j].FixListItem, aFixParaPreisNr);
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
              Alt2Preis := Alt2Preis + Metallpreis(ListNr,Pruef.Messwert[j].FixListItem, aFixParaPreisNr);

      // dritte Alternative suchen, alle einzeln
      for j := 1 to AnSatz.AnzahlWerte do
        if Pruef.Messwert[j].FixListItem > 0 then
          if AnSatz.Teil[j].FixListeNr = ListNr // hier nur die aus dieser Liste
          then
            Alt3Preis := Alt3Preis + Metallpreis(ListNr, Pruef.Messwert[j].FixListItem, aFixParaPreisNr);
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
              Alt4Preis := Alt4Preis + Metallpreis(ListNr, Pruef.Messwert[j].FixListItem, aFixParaPreisNr);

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

    { r:=0;  // ehemalige Routine ohne Suche nach Parameter-Pakete
      for j:=1 to AnSatz.AnzahlWerte do
      if Pruef.Messwert[j].FixListItem>0
      then r:=r+Metallpreis(AnSatz.Teil[j].FixListeNr,Pruef.Messwert[j].FixListItem); }
    result := r;
  end;

  procedure AddZeile(aPaketNr, aPaketSubNr, aArtNr: Integer; st: string;
                     aPreis: real; aNotusedFlag, aPaketFlag: Boolean; aZeile: Integer; aKundeNr : Integer);
  var
    MaxRabatt: Integer;
    mPbDat: TTag;
    mBuchzeile: TStringlistEx;
  begin
    Clear(mAuSatz, Sizeof(mAuSatz));
    SetStr('', mAuSatz.Einheit, Sizeof(mAuSatz.Einheit));
    SetStr(st, mAuSatz.Bezeichnung, Sizeof(mAuSatz.Bezeichnung));
    mAuSatz.StrukturKey := mProbenSatz.StrukturKey;
    // ab 26.04.2011 je nach Probeneingruppierung

    mAuSatz.LaNummer := aArtNr;
    mAuSatz.Einzelpreis := aPreis;
    // MS 06.07.2020
    // Hier muss PB-Datum und nicht PbLfd genommen werden.
    mPbDat := mProbenSatz.PruefAuftrag[aZeile].PBDat; // .PbLfd;
    if aPaketFlag then
      if (aArtNr <> 0) or (aPreis <> 0) then
        mAuSatz.PaketFlag := 1; // 26.03.2010
    if aPreis <> 0 then
    begin
      mAuSatz.Menge := 1;
      mAuSatz.RabattProzentAlt := 0; // unbenutzt
      mAuSatz.RabattProzentNeu := 0; // 15.03.2018 statt KuSatz.RabattProzent_alt;
      if mKuSatz.RabattProzent_Neu <> 0 then
        mAuSatz.RabattProzentNeu := mKuSatz.RabattProzent_Neu;
      if aPaketFlag then
        MaxRabatt := mPaketSatz.MaxRabatt // neu ab 02.03.2013
      else
        MaxRabatt := mAnSatz.MaxRabatt;
      if MaxRabatt = 255 then
        mAuSatz.RabattProzentNeu := 0
      else if MaxRabatt > 0 then
        if mAuSatz.RabattProzentNeu > MaxRabatt then
          mAuSatz.RabattProzentNeu := MaxRabatt;
      mAuSatz.MwstKz := mKuSatz.MwstKz; // 0 oder 1
      if mAuSatz.MwstKz > 1 then
        mAuSatz.MwstKz := 1; // nichts anderes zulassen
      // 20.06.2020 Steuer umsetzen!! 1->3 19 / 16
      if (mAuSatz.MwstKz = 1) and (mPbDat >= DatumGeti(1, 7, 2020)) and
        (mPbDat <= DatumGeti(31, 12, 2020)) then
        mAuSatz.MwstKz := 3; // aus 19% mache 16%
      if aPaketFlag and (mAuSatz.MwstKz > 0) then
      // prüfen, welches MWStKz diesmal genommen werden muss
      begin
        mAuSatz.MwstKz := 1;
        if mPaketMwst16 then
          mAuSatz.MwstKz := 3; // statt der üblichen 19% wird auf 16% umgeschaltet
      end;
      if mAuSatz.RabattProzentNeu <> 0 then
        aPreis := Round(aPreis - Round(aPreis * mAuSatz.RabattProzentNeu / 100));
      mAuSatz.GesamtNetto := Val64(Rdm(aPreis));
      if mAuSatz.MwstKz = 0 then
        mAuSatz.GesamtBrutto := mAuSatz.GesamtNetto
      else
        mAuSatz.GesamtBrutto :=
          Val64(Rdm(aPreis * (100 + Fix.FixData.MwStSatz[mAuSatz.MwstKz]) / 100));
      aAnzahlPos := aAnzahlPos + 1;
    end;
    st := Stri(mAuSatz.LaNummer) + ';';

    // Freigabe erfolgt bei Aufruf des Destruktors von "BuchStl"
    mBuchzeile := TStringlistEx.Create;

    // if AuSatz.PaketFlag=1 then
    mBuchzeile.Values[cPaketNr] := IntToStr(aPaketNr);
    mBuchzeile.Values[cPaketSubNr] := IntToStr(aPaketSubNr);
    // else
    mBuchzeile.Values[cAnalyseNr] := IntToStr(aArtNr);

    mBuchzeile.Values[cULfd] := IntToStr(aZeile);
    mBuchzeile.Values[cMenge] := Strr(mAuSatz.Menge);
    // st:=st+Strr(AuSatz.Menge)+';';
    mBuchzeile.Values[cEinzelpreis] := Rdms(mAuSatz.Einzelpreis);
    // st:=st+Rdms(AuSatz.Einzelpreis)+';';
    mBuchzeile.Values[cRabattPreis] := Rdm64(mAuSatz.RabattPreis);
    // st:=st+Rdm64(AuSatz.RabattPreis)+';';
    mBuchzeile.Values[cGesamtNetto] := Rdm64(mAuSatz.GesamtNetto);
    // st:=st+Rdm64(AuSatz.GesamtNetto)+';';
    mBuchzeile.Values[cGesamtBrutto] := Rdm64(mAuSatz.GesamtBrutto);
    // st:=st+Rdm64(AuSatz.GesamtBrutto)+';';
    mBuchzeile.Values[cMwstKz] := Stri(mAuSatz.MwstKz);
    // st:=st+Stri(AuSatz.MwstKz)+';';
    mBuchzeile.Values[cLadisMitarbeiterNr] := IntToStr(LadisMitarbeiterNr);

    if mAuSatz.MwstKz in [1 .. 3]
    then mBuchzeile.Values[cMwstKz] := Strr(Fix.FixData.MwStSatz[mAuSatz.MwstKz])
    else mBuchzeile.Values[cMwstKz] := Strr(0);
    // st:=st+Strr(0)+';';

    mBuchzeile.Values[cRabattProzentNeu] := Strr(mAuSatz.RabattProzentNeu);
    // st:=st+Strr(AuSatz.RabattProzentNeu)+';';
    mBuchzeile.Values[cBezeichnung] := Strip(mAuSatz.Bezeichnung);
    mBuchzeile.Values[cKundeNr] := IntToStr(aKundeNr);
    // st:=st+Strip(AuSatz.Bezeichnung);
    // BuchStl.Add(st);
    aBuchStl.AddObject(GetPiKey(aProbe.PiDat, aProbe.PiLfd), mBuchzeile);
    // ms.Write(AuSatz,Sizeof(AuSatz));
  end;

  procedure Paketdurchsuchen;
  var
    I, j, k, l, ze, pn, sn, jp: Integer;
    b, found: Boolean;
    r: real;
    st, sh: string;
    harr: array [1 .. 15] of Integer;
    harn: array [1 .. 15] of Integer;
    Stl: TStringlist;
    mPaketListenIndex: Integer;
    mPaket : TPaket;
    mPaketIstImAuftrag : Boolean;
  begin
    Clear(mPaketArr, Sizeof(mPaketArr));
    fPaketListe.Clear;
    Stl := TStringlist.Create;
    try
      PaketVz.FirstInt(pn, sn, found);
      while found do
      begin
        LoadPaket(sn, mPaketSatz);
        if mPaketSatz.Aktiv then
        begin
          if pn <> mPaketSatz.Nummer then
            AddInfo('Fehler in den Paketen: gesucht=' + Stri(pn) + ' gefunden=' + Stri(mPaketSatz.Nummer));

          j := 0;
          for I := 1 to 15 do
            if mPaketSatz.AnalyseArr15[I].e[1] > 0 then
              j := j + 1;
          b := false;

          for I := 1 to 10 do
            if mPaketSatz.NurKunde[I] > 0 then
              b := true; // einschränkung vorhanden
          // 08.06.2019 den niedrigsten möglichen VK-Preis finden, falls mehrere Pakete möglich sind
          jp := 1;
          if (mKuSatz.PreisKategorie in [1 .. cMaxPreisKategorie]) and (mKuSatz.PreisKategorie > jp) then
            jp := mKuSatz.PreisKategorie;

          sh := Rdms(mPaketSatz.VkPreis[jp]);
          // Preis 1, 2 oder 3 nehmen, 12.06.2019 zum Sortieren verwenden
          I := Pos('.', sh);
          if I > 0 then
            Delete(sh, I, 1);
          I := Pos(',', sh);
          if I > 0 then
            Delete(sh, I, 1);
          I := 99999999 - ValI(sh);
          // bedingt, dass max. 999999.99 EUR pro Paket berechnet werden dürfen
          sh := Rights('00000000' + Stri(I), 8);
          // der niedrigste Preis steht nach dem Sort oben!
          if b // evtl. nicht nehmen
          then
            for I := 1 to 10 do
              if mPaketSatz.NurKunde[I] = mKuSatz.Nummer then
                b := false;
          if b = false then
          // 15.02.2011 eingeschränkt um Kundennummer, false=ohne Einschränkung
            Stl.Add(Rights('0' + Stri(j), 2) + sh + Rights('00000000' + Stri(pn), 8));
          // 08.06.2019 sh erweitert um Rückwärts-Preis
        end;//if
        PaketVz.NextInt(pn, sn, found);
      end;
      Stl.Sort; // enthält alle Pakete, die für diesen Kunden erlaubt sind (ohne-Kundeneinschränkung und nur-für-diesen-Kunden)
      // Stl.SaveToFile(NormDirVz+'Lafaktu\PaketStl.txt'); // 12.06.2019 testweise
      for k := Stl.Count - 1 downto 0 do
      // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket), erst ohne=1 dann mit=0 Kundeneinschränkung 08.06.2019
      begin // prüfe ein Paket, ob es vorhanden ist
        GetPaket(ValNr(Copy(Stl[k], 11, 8)), mPaketSatz);
        // 10 stellen vorweg wg. Sort: Anz.Analysen + Preis.rückwärts
        Clear(harr, Sizeof(harr));
        Clear(harn, Sizeof(harn));
        for j := 1 to 15 do
        begin
          harr[j] := -1; // muss nicht vorhanden sein, nicht definiert
          if mPaketSatz.AnalyseArr15[j].e[1] > 0 then
          begin
            harr[j] := 0; // nicht vorhanden, ist zu suchen
            for ze := 1 to MaxPruefAuftrag do
              if mPaketArr[ze].PaketNr = 0
              // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
              then
                if mProbenSatz.PruefAuftrag[ze].Art > 0 then
                  if (mProbenSatz.PruefAuftrag[ze].Status in [0, 1, 2])
                  // 1=erfaßt, 2=fertig, 3=deaktiviert
                  then
                    if mProbenSatz.PruefAuftrag[ze].PaNr = mPaNr then
                    begin
                      for l := 1 to 10 do // 10 oder-Verknüpfungen möglich
                      begin
                        if (mProbenSatz.PruefAuftrag[ze].Art div 10) = (mPaketSatz.AnalyseArr15[j].e[l] div 10) then
                        begin
                          harr[j] := mPaketSatz.Nummer;
                          harn[j] := ze;
                        end;
                      end; // for
                    end; // if
          end;
        end;
        b := true;
        for I := 1 to 15 do
          if harr[I] = 0 then
            b := false;
        if b then
        begin
          j := 0;
          for I := 1 to 15 do
            if harr[I] > 0 then
            begin
              if (fPaketListe.Find(mPaketSatz.Nummer) = nil)then
              begin
                mPaket := TPaket.Create;
                mPaket.AddLadisPaket(mPaketSatz);
                fPaketListe.Add(mPaket);
              end;

              ze := harn[I];
              mPaketArr[ze].PaketNr := mPaketSatz.Nummer;
              // PaketArr[ze].PaketIndex:=PaketSatz.AnalyseArr15[0].;
              j := j + 1;
              mPaketArr[ze].lfdNr := j; // zur Kennung, nur bei 1 wirklich anzeigen
              st := GetPiKey(mProbenSatz.PruefAuftrag[ze].PBDat,mProbenSatz.PruefAuftrag[ze].PBLfd);
              SetStr(st, mPaketArr[harn[I]].mPB_Nr, Sizeof(mPaketArr[harn[I]].mPB_Nr));
            end;
        end;
      end;
    finally
      Stl.Free;
    end;
  end;

var
  mBemerkungPA: Ansistring;
  mPiStr : string;
  mBuchzeilePtr: TStringlistEx;
begin
  try
    mProbenSatz := aProbe;
    mKuSatz := aKunde;

    if aBuchStl = nil
    then aBuchStl := TStringlistEx.Create;

    aBuchStl.Clear;
    // diese Stringliste liefert alle Buchungen, die auftreten werden, mit Labcode/Paketnr,Preis usw.
    if aPaNrStl = nil
    then aPaNrStl := TStringlistEx.Create;

    aPaNrStl.Clear;
    mProbenSatz.PiDat := DatumVali(DatumStri(mProbenSatz.PiDat));
    for I := 1 to MaxPruefAuftrag
    do mProbenSatz.PruefAuftrag[I].PBDat := DatumVali(DatumStri(mProbenSatz.PruefAuftrag[I].PBDat));

    fAuftragAnalysenListe.Clear;
    for ze := 1 to MaxPruefAuftrag do
    begin
      if (mProbenSatz.PruefAuftrag[ze].Art > 0)
      and (GetKuNrFuerAuftrag(ze, aProbe) = mKuSatz.Nummer)
      then
      begin
        mAuftragAnalyse := TAuftragAnalyse.Create;
        mAuftragAnalyse.fAnalyseNr := mProbenSatz.PruefAuftrag[ze].Art;
        mAuftragAnalyse.fZeile := ze;
        mAuftragAnalyse.fPaNr := mProbenSatz.PruefAuftrag[ze].PaNr;
        fAuftragAnalysenListe.Add(mAuftragAnalyse);

        if (mProbenSatz.PruefAuftrag[ze].Status in [0, 1, 2])
        // 1=erfaßt, 2=fertig, 3=deaktiviert
        then
          if aPaNrStl.IndexOf(Stri(mProbenSatz.PruefAuftrag[ze].PaNr)) = -1 then
          begin
            aPaNrStl.Add(Stri(mProbenSatz.PruefAuftrag[ze].PaNr));
            // kann auch 0 sein, falls noch nicht belegt
          end;
      end;//if
    end;//for

    n64 := 0;
    aAnzahlPAs := aPaNrStl.Count;
    // die Zahl der Prüfaufträge insgesamt derzeit in dieser PI
    aAnzahlPos := 0;
    for mPaSn := 0 to aPaNrStl.Count - 1 do
    begin
      mPaNr := ValI(aPaNrStl[mPaSn]);
      z := 0;
      // hier durchsuchen, ob Analysen zum Paket zusammengefasst werden können.
      // Array 1..24/30 mit Paketnummer und Kz für erstmalige Anzeige und wiederholt wg. PB-Nr
      // aufbauen, mit denselben Prüfkriterien wie unten
      // erst kurz vor dem Ausdruck unten ersetzen und anderen Text nehmen
      Paketdurchsuchen;
      BestimmePaketeFuerAuftragszeilen(mPaNr);

      mPiStr := GetPiKey(aProbe.PIDat, aProbe.PILfd);
      for ze := 1 to MaxPruefAuftrag
      do begin
        if (mProbenSatz.PruefAuftrag[ze].Art > 0)
        and (GetKuNrFuerAuftrag(ze, aProbe) = mKuSatz.Nummer)
        then begin
          if (mProbenSatz.PruefAuftrag[ze].Status in [0, 1, 2])
          // 1=erfaßt, 2=fertig, 3=deaktiviert
          then begin
            if mProbenSatz.PruefAuftrag[ze].PaNr = mPaNr then
            begin
              LoadAnalyseart(AnalyseVz.ReadInt(mProbenSatz.PruefAuftrag[ze].Art), mAnSatz);
              if mAnSatz.Nummer <> mProbenSatz.PruefAuftrag[ze].Art then
                AddInfo('Fehler bei Analysenart: gesucht=' +
                        Stri(mProbenSatz.PruefAuftrag[ze].Art) + '  gefunden=' +
                         Stri(mAnSatz.Nummer));
//                ZurInfo('Fehler bei Analysenart: gesucht=' +
//                  Stri(PrSatz.PruefAuftrag[ze].Art) + '  gefunden=' +
//                  Stri(AnSatz.Nummer));
              // hier prüfen, ob Teil eines Paket und ob 1.Zeile oder Folgezeile
              // anders darstellen, textlich anders aufbereiten, PB-Nrn aufzählen
              // zwei Wege daraus machen, a) den neuen, b) den alten unverändert lassen

              // if PaketArr[ze].PaketNr <> 0 then
              // if mPaketListe.IndexOf(IntToStr(PaketArr[ze].PaketNr)) > -1 then  // Paket verwenden
              if IsPaketZeile(ze, mProbenSatz.PruefAuftrag[ze].Art, mPaNr , mAuftragAnalyse) then
              begin
              //  GetPaket(PaketArr[ze].PaketNr,PaketSatz);
                GetPaket(mAuftragAnalyse.fPaketNr,mPaketSatz);
//                GetPaket(mPaketNr, PaketSatz);
                if (mAuftragAnalyse.fPaketNr <> mPaketSatz.Nummer)
                then AddInfo('Fehler bei Paketen: gesucht=' +
                             Stri(mAuftragAnalyse.fPaketNr) + '  gefunden=' +
                             Stri(mPaketSatz.Nummer));
//                  ZurInfo('Fehler bei Paketen: gesucht=' +
//                    Stri(mAuftragAnalyse.fPaketNr) + '  gefunden=' +
//                    Stri(PaketSatz.Nummer));
                j := 1;
                if (mKuSatz.PreisKategorie in [1 .. cMaxPreisKategorie])
                and (mKuSatz.PreisKategorie > j)
                then j := mKuSatz.PreisKategorie;

                if (mAuftragAnalyse.IsZuerstGefundenePaketZeile)
                then mPreis := mPaketSatz.VkPreis[j] // Preis 1, 2 oder 3 nehmen
                else mPreis := 0;

                mPaketMwst16 := false;
//                AddZeile(PaketSatz.Nummer, 1, PrSatz.PruefAuftrag[ze].Art, Strip(PaketSatz.Kuerzel), r, false, true, ze, Kusatz.Nummer);
                AddZeile(mPaketSatz.Nummer,
                         mAuftragAnalyse.fPaketSubNr,
                         mProbenSatz.PruefAuftrag[ze].Art,
                         Strip(mPaketSatz.Kuerzel),
                         mPreis,
                         false, //notusedFlag
                         true, // PaketFlag
                         ze,
                         mKuSatz.Nummer);
                // Rest einfügen und Preis
                n64 := n64 + Val64(Rdm(mPreis));
                // der Nettopreis wird hier eingerechnet
                z := z + 1; // Posten zählen
              end // Paketpreis verwendet
              else // kein Paketpreis verwendet
              begin
                b := false;
                TPruefSatz.StaticLoadPruefsatz(GetPruefKey(mProbenSatz.PiDat, mProbenSatz.PiLfd, ze), mPruefSatz);
//                I := PruefVz.ReadStr(GetPruefKey(PrSatz.PiDat, PrSatz.PiLfd, ze));
//                if i <= 0 then
//                  GetArPruefung(PrSatz.PiDat, PrSatz.PiLfd, ze, PruefSatz)
//                else
//                  ReadDatenSatz(fPruef, I, PruefSatz);

                for j := 1 to mAnSatz.AnzahlWerte do
                  if mPruefSatz.Messwert[j].FixListItem > 0 then
                  begin
                    b := true;
                    break;
                  end;
                j := 1;
                if (mKuSatz.PreisKategorie in [1 .. cMaxPreisKategorie]) and
                  (mKuSatz.PreisKategorie > j) then
                  j := mKuSatz.PreisKategorie;

                if b // Schwermetalle usw
                then
                  j := 1; // grundsätzlich hier den ersten Preis nehmen. wg. Max s.u.
                mPreis := mAnSatz.VkPreis[j]; // Preis 1, 2 oder 3 nehmen
//                if Round(r) = 0 then
//                  ZurInfo('Möglicher Fehler bei Analyseart Nr. ' +
//                    Stri(AnSatz.Nummer) + ' : Preis-Nr.' + Stri(j) +
//                    ' ist Null!');
                mPreis := mPreis + SucheMetallpreis(mAnSatz, mPruefSatz, mKuSatz.FixParaPreisNr);
                // 25.07.2015 incl. Paketsuche
                if b // eigentlich nur bei Mineralien
                // hier Kennzeichen für nach-oben-begrenzen-auf-VK3 einbauen
                then
                  if mAnSatz.VkPreis[3] > mAnSatz.VkPreis[1] then begin
                    if mPreis > mAnSatz.VkPreis[3] then
                      mPreis := mAnSatz.VkPreis[3]; // 27.05.09 begrenzt
                  end;
                AddZeile(0, // Keine Paket-Nr
                         0, // Keine Paket-Sub-Nr
                         mAnSatz.Nummer, Strip(mAnSatz.LangtextD), mPreis, false,false, ze, mKuSatz.Nummer); // Rest einfügen vom Text, evtl. Preis
                n64 := n64 + Val64(Rdm(mPreis));
                z := z + 1; // Posten zählen
              end; // kein Paketpreis verwendet
            end; //if
          end; //if
        end;//if
      end;// for
      aPaNrStl[mPaSn] := aPaNrStl[mPaSn] + '|' + Stri(z);
    end;//for
    aEndbetrag := n64 / 100; // der Gesamt-Nettobetrag wird zurückgeliefert

    Sonstig.GetStr(mBemerkungPA, mBemerkungPA, Length(aProbe.PaBemerkung));
    // BuchStl.AddObject(GetPiKey(aProbe.PiDat, aProbe.PiLfd), mBuchzeile);
    for I := 0 to aBuchStl.Count - 1
    do begin
      mBuchzeilePtr := TStringlistEx(aBuchStl.Objects[i]);
      mBuchzeilePtr.Values[cHinweisPA] := mBemerkungPA;
      mBuchzeilePtr.Values[cHinweisPI] := BemerkungFileOpen(aProbe,
                                                            false // keine Bemerkung erzeugen
                                                            );
    end;//for
  except
    on e: Exception
    do Protokoll.AddFehlerEintrag('PI' + TProbe.Static_GetPI(aProbe) + ' -> ' + E.Message);
  end; // except
end;

procedure TPrognose.ResultsToDB(aErgebnisse: TStringlistEx; aDoProtokoll: Boolean);
var
  mBuchungsZeile: TStringlistEx;
  mPerformanceInfo : TPerformanceInfo;
  I: Integer;
  mPI64: int64;
begin
  for I := 0 to aErgebnisse.Count - 1
  do begin
    try
      mPerformanceInfo := TPerformanceInfo.Create;
      try
        mBuchungsZeile := TStringlistEx(aErgebnisse.Objects[I]);
        TryStrToInt64(aErgebnisse[i],mPI64);
        mPerformanceInfo.PI := mPI64;
        mPerformanceInfo.AnalyseNr := ValI(mBuchungsZeile.Values[cAnalyseNr]);
        mPerformanceInfo.Bezeichnung := mBuchungsZeile.Values[cBezeichnung];
        mPerformanceInfo.Einzelpreis := Valr(mBuchungsZeile.Values[cEinzelpreis]);
        mPerformanceInfo.GesamtBrutto := Valr(mBuchungsZeile.Values[cGesamtBrutto]);
        mPerformanceInfo.GesamtNetto := Valr(mBuchungsZeile.Values[cGesamtNetto]);
        mPerformanceInfo.Menge := Valr(mBuchungsZeile.Values[cMenge]);
        mPerformanceInfo.MwstKz := Valr(mBuchungsZeile.Values[cMwstKz]);
        mPerformanceInfo.PaketNr := ValI(mBuchungsZeile.Values[cPaketNr]);
        mPerformanceInfo.PaketSubNr := ValI(mBuchungsZeile.Values[cPaketSubNr]);
        mPerformanceInfo.RabattPreis := Valr(mBuchungsZeile.Values[cRabattPreis]);
        mPerformanceInfo.RabattPrz := Valr(mBuchungsZeile.Values[cRabattProzentNeu]);
        mPerformanceInfo.ULfdnr := ValI(mBuchungsZeile.Values[cULfd]);
        mPerformanceInfo.KundeNr := ValI(mBuchungsZeile.Values[cKundeNr]);
        mPerformanceInfo.MitarbeiterNr := ValI(mBuchungsZeile.Values[cLadisMitarbeiterNr]);

        PrognoseDB.SavePrognose(mPerformanceInfo.PI,
                                mPerformanceInfo.AnalyseNr,
                                mPerformanceInfo.Bezeichnung,
                                mPerformanceInfo.Einzelpreis,
                                mPerformanceInfo.GesamtBrutto,
                                mPerformanceInfo.GesamtNetto,
                                mPerformanceInfo.Menge,
                                mPerformanceInfo.MwstKz,
                                mPerformanceInfo.RabattPreis,
                                mPerformanceInfo.RabattPrz,
                                mPerformanceInfo.ULfdnr,
                                mPerformanceInfo.PaketNr,
                                mPerformanceInfo.PaketSubNr,
                                mPerformanceInfo.KundeNr,
                                mPerformanceInfo.MitarbeiterNr);

        if aDoProtokoll
        then Protokoll.AddProtokollEintrag(Format('PI%s -- Analyse: "%s" -> OK',[aErgebnisse[i],mBuchungsZeile.Values[cBezeichnung]]));
      finally
        mPerformanceInfo.Free;
      end;
    except
      on E: Exception
      do Protokoll.AddFehlerEintrag(Format('PI%s -- Analyse: "%s" -> %s',[aErgebnisse[i],mBuchungsZeile.Values[cBezeichnung],E.Message]));
    end;
  end;//for
end;

class procedure TPrognose.StaticDoPrognose(aProbe: TProbe; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean);
var
  mPrognose: TPrognose;
  mKusatz: KundenType;
  I: Integer;
begin
  mPrognose := TPrognose.Create();
  try
    mPrognose.MitProtokoll := aMitProtokoll;

    if aMitProtokoll
    then mPrognose.Protokoll.ProtokollStart;

    for I := 0 to Length(aProbe.LadisProbe.PruefAuftrag)
    do begin
      if aProbe.LadisProbe.PruefAuftrag[i].Art > 0
      then begin
        GetKunde(aProbe.LadisProbe.KundenNummer0, mKusatz);

        if not Assigned(aProbe.KundenListe.FindByKundeNr(mKuSatz.Nummer))
        then aProbe.KundenListe.Add(TKunde.Create(mKusatz));
      end;//if
    end;//for

    mPrognose.LadisMitarbeiterNr := aLadisMitarbeiterNr;
    mPrognose.DoPrognose(aProbe,
                         true // aDoProtokoll
                         );
  finally
    if aMitProtokoll
    then mPrognose.Protokoll.ProtokollEnde;

    mPrognose.Free;
  end;
end;

class procedure TPrognose.StaticDoPrognose(aAnalysen: TStringlistEx; aMitProtokoll: Boolean; aInfo: TStringlistEx = nil);
var
  mPrognose: TPrognose;
  mEinePrognose: TStringlistEx;
  I: Integer;
begin
  mPrognose := TPrognose.Create();
  try
    mPrognose.MitProtokoll := aMitProtokoll;

    if aMitProtokoll
    then mPrognose.Protokoll.ProtokollStart();

    for I := 0 to aAnalysen.Count - 1 do
    begin
      mEinePrognose := TStringlistEx(aAnalysen.Objects[I]);
      mPrognose.ResultsToDB(mEinePrognose,
                            true // aDoProtokoll
                            );
    end;

    if aMitProtokoll
    then mPrognose.Protokoll.ProtokollEnde();

    Application.ProcessMessages;
  finally
    mPrognose.Free;
  end;
end;

class procedure TPrognose.StaticDoPrognoseAktuellerMonat(aMitProtokoll: Boolean);
var
  mPrognose: TPrognose;
  mVonDatum, mBisDatum: TDateTime;
  mYear, mMonth, mDay, mHour, mMinute, mSecond, mMilliSecond: Word;
  mInifile: TIniFile;
  mTage: integer;
begin
  mPrognose := TPrognose.Create();
  mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    mPrognose.MitProtokoll := aMitProtokoll;
    mBisDatum := now;
    DecodeDateTime(now, mYear, mMonth, mDay, mHour, mMinute, mSecond, mMilliSecond);
    mBisDatum := EncodeDateTime(mYear, mMonth, mDay, mHour, 59, 59, 999);
    mTage := Abs(mInifile.ReadInteger('Prognose','TageZurueckPrognoseCheck',38));
    mVonDatum := IncDay(mBisDatum, -mTage);
    mPrognose.DoPrognoseZeitraum(mVonDatum,
                                 mBisDatum,
                                 false// aShowProgressBar
                                 );
  finally
    mInifile.Free;
    mPrognose.Free;
  end;
end;

class procedure TPrognose.StaticDoPrognosePI_List(aPI_List: TStringList; aLadisMitarbeiterNr: Integer; aMitProtokoll: Boolean);
var
  mPrognose: TPrognose;
  mProbe: TProbe;
  i: integer;
  mKusatz: KundenType;
begin
  mProbe := TProbe.Create();
  mPrognose := TPrognose.Create();
  try
    mPrognose.MitProtokoll := aMitProtokoll;

    if aMitProtokoll
    then mPrognose.Protokoll.ProtokollStart;

    mPrognose.LadisMitarbeiterNr := aLadisMitarbeiterNr;

    for I := 0 to aPI_List.Count - 1
    do begin
      if mProbe.LoadProbe(aPI_List[i],
                          true // PruefSaetze laden
                          )
      then begin
        GetKunde(mProbe.LadisProbe.KundenNummer0, mKusatz);
        mProbe.KundenListe.Add(TKunde.Create(mKusatz));
        mPrognose.DoPrognose(mProbe,
                                true // aDoProtokoll
                                );
      end;//if
    end;//for
  finally
    mProbe.Free;

    if aMitProtokoll
    then mPrognose.Protokoll.ProtokollEnde;

    mPrognose.Free;
  end;
end;

class procedure TPrognose.StaticDoPrognoseZeitraum(aVonDatum: TDateTime; aMitProtokoll: Boolean; aBisDatum: TDateTime = 0);
var
  mPrognose: TPrognose;
begin
  mPrognose := TPrognose.Create();
  try
    mPrognose.MitProtokoll := aMitProtokoll;
    mPrognose.DoPrognoseZeitraum(aVonDatum, aBisDatum);
  finally
    mPrognose.Free;
  end;
end;

{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPrognose.TAuftragAnalyse *******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPrognose.TAuftragAnalyse.Copy: TPrognose.TAuftragAnalyse;
begin
  result := TAuftragAnalyse.Create;
  result.fAnalyseNr := fAnalyseNr;
  result.fPaketNr := fPaketNr;
  result.fPaketSpalte := fPaketSpalte;
  result.fPaketSubNr := fPaketSubNr;
  result.fPaNr := fPaNr;
  result.fZeile := fZeile;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPrognose.TAuftragAnalysenListe ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPrognose.TAuftragAnalysenListe.FindAnalysenNr(aAnalysenNr : integer): Boolean;
var
  I: Integer;
begin
  result := false;
  for I := 0 to count-1 do
  begin
    if(items[i].fAnalyseNr = aAnalysenNr)then
    begin
      result := true;
      exit;
    end;
  end;
end;

function TPrognose.TAuftragAnalysenListe.FindAnalysePerZeilenNr(aZeilenNr: integer): TPrognose.TAuftragAnalyse;
var
  I: Integer;
begin
  result := nil;
  for I := 0 to count-1 do
  begin
    if(items[i].fZeile = aZeilenNr)then
    begin
      result := items[i];
      exit;
    end;
  end;
end;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPrognose.TPaket ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognose.TPaket.create;
var
  i : integer;
begin
  inherited create;
  fPaketZeilenListe := TObjectList<TPaketZeile>.Create();
  fBenoetigtePaketSpaltenListe := TList<Integer>.Create;
end;

destructor TPrognose.TPaket.destroy;
begin
  fPaketZeilenListe.Free;
  fBenoetigtePaketSpaltenListe.Free;
end;

procedure TPrognose.TPaket.AddLadisPaket(aLadisPaket: PaketType);
var
  I: Integer;
  mPaketZeile : TPaketZeile;
  mPaketSpalte : TPaketSpalte;
  j: Integer;
begin
  fLadisPaket := aLadisPaket;
  fPaketZeilenListe.Clear();
  for I := 1 to Length(fLadisPaket.AnalyseArr15) do
  begin
    fPaketZeilenListe.Add(TPaketZeile.Create());
    mPaketZeile := fPaketZeilenListe.Last;
    for j := 1 to Length(fLadisPaket.AnalyseArr15[i].e)do
    begin
      mPaketSpalte := TPaketSpalte.create;
      mPaketSpalte.fAnalyseNummer := fLadisPaket.AnalyseArr15[i].e[j];
      mPaketSpalte.fPaketSpalte := i;
      mPaketZeile.fPaketSpaltenListe.Add(mPaketSpalte);

      if(mPaketSpalte.fAnalyseNummer > 0)
      and (fBenoetigtePaketSpaltenListe.IndexOf(i) = -1)
      then fBenoetigtePaketSpaltenListe.Add(i);
    end;
  end;
end;

function TPrognose.TPaket.Copy: TPrognose.TPaket;
begin
  result := TPaket.Create;
  result.fLadisPaket := fLadisPaket;
end;

function TPrognose.TPaket.PaketGefunden(aImAuftragGefundeneAnalysen: TAuftragAnalysenListe): Boolean;
var
  i : integer;
  mSpalte : Integer;
  mAuftragAnalyse : TAuftragAnalyse;
  j: Integer;
begin
  result := false;
  // Alle zur Bestimmung eines Paketes benoetigten Spalten pruefen.
  for I := 0 to fBenoetigtePaketSpaltenListe.Count - 1 do
  begin
    result := false;
    mSpalte := fBenoetigtePaketSpaltenListe[i];
    // Alle im Auftrag gefundenen Analysen(-Spalten) mit der benoetigeten Spalte vergleichen
    for j := 0 to aImAuftragGefundeneAnalysen.Count-1 do
    begin
      mAuftragAnalyse := aImAuftragGefundeneAnalysen[j];
      // Ist die Paket-Spalte der im Auftrag gefundenen Analyse gleich der benoetigten Spalte?
      if(mSpalte = mAuftragAnalyse.fPaketSpalte) then
      begin
        // Die Paket-Spalte der im Auftrag gefundenen Analyse ist gleich der benoetigten Spalte.
        // Damit ist die benoetigte Spalte gefunden und ein weitersuchen ist ueberfluessig.
        // Die innere Schleife kann beendet werden.
        result := true;
        break;
      end;
    end;

    // Ist keine der im Auftrag gefundenen Analysen(-Spalten) die benoetigte Spalte?
    if not result then
      // Keine der im Auftrag gefundenen Analysen(-Spalten) ist die benoetigte Spalte.
      // Weitersuchen ist daher nicht noetig.
      exit;
  end;//for
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPrognose.TPaketList *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPrognose.TPaketList.Find(aPaketNr : integer): TPrognose.TPaket;
var
  I: Integer;
begin
  for I := 0 to count-1 do
  begin
    if (TPrognose.TPaket(Items[i]).LadisPaket.Nummer = aPaketNr) then
    begin
      result := Items[i];
      exit;
    end;
  end;
  result := nil;
end;

procedure TPrognose.TPaketList.SortiereAnalyseZeile(aAnalysenListe : TAuftragAnalysenListe);
var
  I: Integer;
begin
  for i := 0 to count-1 do
    items[i].fPaketZeilenListe.Sort();
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPrognose.TPaketZeile *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPrognose.TPaketZeile.create;
begin
  inherited create;
  fPaketSpaltenListe := TList<TPaketSpalte>.Create;
end;

destructor TPrognose.TPaketZeile.destroy;
begin
  fPaketSpaltenListe.Free;
  inherited;
end;



constructor TPrognose.TAuftragAnalyse.create;
begin
  fPaketErsterFund := TPaketFund.Create;
end;

destructor TPrognose.TAuftragAnalyse.destroy;
begin
  fPaketErsterFund.Free;
  inherited;
end;

function TPrognose.TAuftragAnalyse.GetIsZuerstGefundenePaketZeile: Boolean;
begin
  result := fPaketErsterFund.ErsterFundImAuftrag;
end;

end.
