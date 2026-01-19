unit uPreisErmittlung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Typen, uProtokoll, System.Generics.Collections, Generics.Defaults, uObjectList,
  uStringlistEx, uProbe, uPruefsatz, uPaket;

type
  TFilterPreisErmittelnFn = reference to function(aProbe: ProbenType; aZeile: integer; aFaktuSatz: FaktuType): Boolean;

  TPreisErmittlung = class abstract(TInterfacedObject)
  private
    type
      TPaketArrItem = record
        PaketNr: Integer;
        lfdNr: Integer;
        mPaketIndex: Integer;
        mPB_Nr: char20;
      end;

      TAuftragAnalyse = class(TObject)
      public
        fAnalyseNr: Integer;
        fPaketNr: Integer;
        fPaketSpalte: Integer;
        fPaketSubNr: Integer;
        fPaNr: Integer;
        fZeile: Integer;
        fKundeNr: Integer;
        fIsZuerstGefundenePaketZeile: Boolean;
        function Copy: TPreisErmittlung.TAuftragAnalyse;
      end;

      TAuftragAnalysenListe = class(TObjectList<TAuftragAnalyse>)
        function FindAnalysenNr(aAnalysenNr : integer): Boolean;
        function FindAnalysePerZeilenNr(aZeilenNr: integer): TPreisErmittlung.TAuftragAnalyse;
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
        function Copy: TPreisErmittlung.TPaket;
        property LadisPaket: PaketType read fLadisPaket;
      end;

      TPaketList = class(TObjectList<TPaket>)
        function Find(aPaketNr : integer): TPreisErmittlung.TPaket;
        procedure SortiereAnalyseZeile(aAnalysenListe : TAuftragAnalysenListe);
      end;

  private
      fKostArr: array [1..5] of record Kostenstelle: Integer; Anteil: Integer; Betrag: Integer; end;
      fPaketArr: array [1 .. MaxPruefAuftrag] of TPaketArrItem;
      fAuftragAnalysenListe: TPreisErmittlung.TAuftragAnalysenListe;
      fPaketListe: TPreisErmittlung.TPaketList;
      fLadisMitarbeiterNr: Integer;
      fMitProtokoll: Boolean;
      fAuSatz: AuftragPostenType_LaFaktu;
      fProbenSatz: Probentype;
      fKuSatz: KundenType;
      fAnSatz: AnalyseType;
      fPruefSatz: PruefType;
      fPaketSatz: PaketType;
      fPaketMwst16: Boolean;
      fAnzahlPos: Integer;
      fBuchStlPtr: TStringlistEx;
      fPaNr: Integer;
      fFaktuSatz: FaktuType;
      fFakturSatzZeilen: TDictionary<integer, FaktuType>;
      fAlleAktivenPakete: TPaketExList;
    function SucheMetallpreis(var AnSatz: AnalyseType; var Pruef: PruefType; aFixParaPreisNr : byte): Real;
    function Metallpreis(aDateiNr, aMetallNr: Integer; aFixParaPreisNr : byte): Real;
    procedure Paketdurchsuchen;
    procedure AddInfo(const aText: string);
    procedure BestimmePaketeFuerAuftragszeilen(aPaNr: Integer);
    function HoleAnalyseAuftragIndex(aAnalyseNr: Integer; aAuftragAnalysenListe, aIgnorelist: TStringlistEx): Integer;
    function IsPaketZeile(aZeile, aAnalyseNr, aPaNr: Integer; out aAuftragAnalyse: TAuftragAnalyse): Boolean;
    procedure AddZeile(aPaketNr, aPaketSubNr, aArtNr: Integer; st: string; aPreis: real; aNotusedFlag, aPaketFlag: Boolean; aZeile, aKundeNr: Integer; aPaketSatz: PaketType; const aPB: string; aPA: Integer; aPA_Datum: TDateTime; aKonto: Integer; aPA_Status: TPA_Status; aPruefStatus: TPruefStatus; aKost1, aKost2, aKost3, aKost4, aKost5: Integer; aKost1Betrag, aKost2Betrag, aKost3Betrag, aKost4Betrag, aKost5Betrag: Extended; aFaktuDatum: TDateTime);
    procedure CalcKostenstellen(aAnsatz: AnalyseType);
    {{
    Sammelt alle aktiven Pakete in eine Paketliste
    }
    procedure FuellePaketListe;
  protected
      fProtokoll: TProtokoll;
      fCancel: Boolean;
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
    constructor Create; reintroduce;
    destructor Destroy; reintroduce; override;
    procedure Cancel(Sender: TObject);
    procedure Execute(aProbe: TProbe; aDoProtokoll: Boolean; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
    procedure PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
    procedure InitProtokoll; virtual;
    function CheckKundeGegenPaket(aPaketSatz: PaketType; aKundeNr: Integer): Boolean;
    property LadisMitarbeiterNr: Integer read fLadisMitarbeiterNr write fLadisMitarbeiterNr;
    property Protokoll: TProtokoll read fProtokoll;
    property MitProtokoll: Boolean read fMitProtokoll write fMitProtokoll;
  end;

implementation

uses
  Calls, Sonstig, NetzIO, dPerformanceInfo, uEmail, JclAnsiStrings, DateUtils, uKunde,
  JvProgressDialog, uEvalDB, Bemerkung, uDatei, Inifiles, dDB, uConvertDatum;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisErmittlung.Create;
begin
  inherited Create;
  InitProtokoll();
  fFakturSatzZeilen:= TDictionary<integer, FaktuType>.Create;
  fAlleAktivenPakete:= TPaketExList.Create;
end;

destructor TPreisErmittlung.Destroy;
begin
  FreeAndNil(fAlleAktivenPakete);
  FreeAndNil(fFakturSatzZeilen);
  FreeAndNil(fProtokoll);
  fAuftragAnalysenListe.Free;
  fPaketListe.Free;
  inherited Destroy;
end;

procedure TPreisErmittlung.AddInfo(const aText: string);
begin
end;

procedure TPreisErmittlung.AddZeile(aPaketNr, aPaketSubNr, aArtNr: Integer; st: string; aPreis: real; aNotusedFlag, aPaketFlag: Boolean; aZeile, aKundeNr: Integer; aPaketSatz: PaketType; const aPB: string; aPA: Integer; aPA_Datum: TDateTime; aKonto: Integer; aPA_Status: TPA_Status; aPruefStatus: TPruefStatus; aKost1, aKost2, aKost3, aKost4, aKost5: Integer; aKost1Betrag, aKost2Betrag, aKost3Betrag, aKost4Betrag, aKost5Betrag: Extended; aFaktuDatum: TDateTime);
var
  mMaxRabatt: Integer;
  mPbDat: TTag;
  mBuchzeile: TStringlistEx;
  mRabattBetrag: real;
begin
  Clear(fAuSatz, Sizeof(fAuSatz));
  SetStr('', fAuSatz.Einheit, Sizeof(fAuSatz.Einheit));
  SetStr(st, fAuSatz.Bezeichnung, Sizeof(fAuSatz.Bezeichnung));
  fAuSatz.StrukturKey := fProbenSatz.StrukturKey;
  // ab 26.04.2011 je nach Probeneingruppierung

  fAuSatz.LaNummer := aArtNr;
  fAuSatz.Einzelpreis := aPreis;
  // MS 06.07.2020
  // Hier muss PB-Datum und nicht PbLfd genommen werden.
  mPbDat := fProbenSatz.PruefAuftrag[aZeile].PBDat; // .PbLfd;
  if aPaketFlag then
    if (aArtNr <> 0) or (aPreis <> 0) then
      fAuSatz.PaketFlag := 1; // 26.03.2010
  if aPreis <> 0 then
  begin
    fAuSatz.Menge := 1;
    fAuSatz.RabattProzentAlt := 0; // unbenutzt
    fAuSatz.RabattProzentNeu := 0; // 15.03.2018 statt KuSatz.RabattProzent_alt;
    if fKuSatz.RabattProzent_Neu <> 0 then
      fAuSatz.RabattProzentNeu := fKuSatz.RabattProzent_Neu;
    if aPaketFlag then
      mMaxRabatt := fPaketSatz.MaxRabatt // neu ab 02.03.2013
    else
      mMaxRabatt := fAnSatz.MaxRabatt;

    if mMaxRabatt = 255
    then fAuSatz.RabattProzentNeu := 0
    else if mMaxRabatt > 0
    then if fAuSatz.RabattProzentNeu > mMaxRabatt
         then fAuSatz.RabattProzentNeu := mMaxRabatt;

    fAuSatz.MwstKz := fKuSatz.MwstKz; // 0 oder 1

    if fAuSatz.MwstKz > 1
    then fAuSatz.MwstKz := 1; // nichts anderes zulassen

    // 20.06.2020 Steuer umsetzen!! 1->3 19 / 16
    if (fAuSatz.MwstKz = 1) and (mPbDat >= DatumGeti(1, 7, 2020))
    and (mPbDat <= DatumGeti(31, 12, 2020))
    then fAuSatz.MwstKz := 3; // aus 19% mache 16%

    // prüfen, welches MWStKz diesmal genommen werden muss
    if aPaketFlag and (fAuSatz.MwstKz > 0)
    then
    begin
      fAuSatz.MwstKz := 1;
      if fPaketMwst16
      then fAuSatz.MwstKz := 3; // statt der üblichen 19% wird auf 16% umgeschaltet
    end;

    mRabattBetrag := 0;
    if fAuSatz.RabattProzentNeu <> 0
    then mRabattBetrag := aPreis * (0 + fAuSatz.RabattProzentNeu / 100);
    aPreis := Round(aPreis - mRabattBetrag);

    fAuSatz.GesamtNetto := Val64(Rdm(aPreis));

    if fAuSatz.MwstKz = 0
    then fAuSatz.GesamtBrutto := fAuSatz.GesamtNetto
    else fAuSatz.GesamtBrutto := Val64(Rdm(aPreis * (100 + Fix.FixData.MwStSatz[fAuSatz.MwstKz]) / 100));

    fAnzahlPos := fAnzahlPos + 1;
  end;
  st := Stri(fAuSatz.LaNummer) + ';';

  // Freigabe erfolgt bei Aufruf des Destruktors von "BuchStl"
  mBuchzeile := TStringlistEx.Create;
  mBuchzeile.Values[cPaketNr] := IntToStr(aPaketNr);
  mBuchzeile.Values[cPaketSubNr] := IntToStr(aPaketSubNr);
  mBuchzeile.Values[cPaketname] := Strip(aPaketSatz.LangtextD);
  mBuchzeile.Values[cAnalyseNr] := IntToStr(aArtNr);
  mBuchzeile.Values[cULfd] := IntToStr(aZeile);
  mBuchzeile.Values[cMenge] := Strr(fAuSatz.Menge);
  mBuchzeile.Values[cEinzelpreis] := Rdms(fAuSatz.Einzelpreis);
  mBuchzeile.Values[cRabattBetrag] := Rdm(mRabattBetrag);
  mBuchzeile.Values[cGesamtNetto] := Rdm64(fAuSatz.GesamtNetto);
  mBuchzeile.Values[cGesamtBrutto] := Rdm64(fAuSatz.GesamtBrutto);
  mBuchzeile.Values[cMwstKz] := Stri(fAuSatz.MwstKz);
  mBuchzeile.Values[cLadisMitarbeiterNr] := IntToStr(LadisMitarbeiterNr);
  mBuchzeile.Values[cPA_Nummer] := IntToStr(aPA);
  mBuchzeile.Values[cPA_Datum] := DateTimeToStr(aPA_Datum);
  mBuchzeile.Values[cKonto] := IntToStr(aKonto);
  mBuchzeile.Values[cPA_Status] := IntToStr(Integer(aPA_Status));
  mBuchzeile.Values[cPruefStatus] := IntToStr(Integer(aPruefStatus));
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

  if fAuSatz.MwstKz in [1 .. 3]
  then mBuchzeile.Values[cMwstKz] := Strr(Fix.FixData.MwStSatz[fAuSatz.MwstKz])
  else mBuchzeile.Values[cMwstKz] := Strr(0);

  mBuchzeile.Values[cRabattProzentNeu] := Strr(fAuSatz.RabattProzentNeu);
  mBuchzeile.Values[cAnalysename] := Strip(fAuSatz.Bezeichnung);
  mBuchzeile.Values[cKundeNr] := IntToStr(aKundeNr);
  fBuchStlPtr.AddObject(GetPiKey(fProbenSatz.PiDat, fProbenSatz.PiLfd), mBuchzeile);
end;

procedure TPreisErmittlung.BestimmePaketeFuerAuftragszeilen(aPaNr: Integer);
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
        // Hier ist der Startpunkt des Pruefens der Paketzeilen.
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
            or(not CheckKundeGegenPaket(mPaket.LadisPaket,mAuftragAnalyse.fKundeNr))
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
                    mAuftragAnalyse.fIsZuerstGefundenePaketZeile := (n = 0);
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

              if mPaketGefunden
                // Das Paket ist gefunden worden.
                // Die Paket-Spalten muessen nicht mehr weiter geprueft werden.
              then break;
            end; //for

            if mPaketGefunden
              // Das Paket ist gefunden worden
              // Die Auftrags-Analysen muessen nicht mehr weiter geprueft werden.
            then break;
          end; // for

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

procedure TPreisErmittlung.CalcKostenstellen(aAnsatz: AnalyseType);
var
  k: Integer;
  mStrukturSatzNr: integer;
  mStrukturSatz : StrukturType;
begin
        { TODO -cPreisermittlung : CalcKostenstellen }
//  if (TempPreis> 0) or (fGefundenePakete[k].PaketNr>0) // PreisArr[k].Belegt   //ist oben schon geprüft worden
//  then begin
    mStrukturSatzNr :=StrukturVz.ReadStr(fProbenSatz.StrukturKey);
    ReadDatenSatz(fStruktur,mStrukturSatzNr,mStrukturSatz);
//    GetKunde(mFaktuSatz.KuNr,mKuSatz);
//    if mKuSatz.Mwstkz>0
//    then begin
//      Konto:=StrukturSatz.KontoInland;
//      if Length(Strip(mKuSatz.LandKz))>0
//      then
//        if Ups(Copy(Strip(mKuSatz.LandKz),1,3))<>'DEU'
//        then Konto:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
//    end
//    else
//      if Length(Strip(mKuSatz.UmstId))>0
//        then Konto:=StrukturSatz.KontoEgAusland
//        else Konto:=StrukturSatz.KontoSoAusland;
//
//    Clear(fKostArr,Sizeof(fKostArr));
//    if fGefundenePakete[k].PaketNr>0  // 07.07.2025 bei Paketen gilt die Analysen-Kostenstelle nicht mehr,
//    // durch Paket ersetzen
//    then begin
//      GetPaket(fGefundenePakete[k].PaketNr,mPaketSatz);
//      for i:=1 to 5 do  // einfach die bisher gespeicherten Kostenstellen durch Paket-KoSt ersetzen
//      begin
//        AnSatz.Kostenstellen5[i].Kostenstelle:=mPaketSatz.Kostenstellen[i].Kostenstelle;
//        AnSatz.Kostenstellen5[i].Anteil:=mPaketSatz.Kostenstellen[i].Anteil;
//      end;
//    end;//if
//
//    mAnzKs:=0;
//    mAnteilSum:=0;
//
//    for i:=1 to 5 do
//    begin
//      if (AnSatz.Kostenstellen5[i].Kostenstelle>0) and (AnSatz.Kostenstellen5[i].Anteil>0)
//      then
//      begin
//        mAnzKs:=mAnzKs+1;
//        fKostArr[mAnzKs].Kostenstelle:=AnSatz.Kostenstellen5[i].Kostenstelle;
//        fKostArr[mAnzKs].Anteil:=AnSatz.Kostenstellen5[i].Anteil;
//        mAnteilSum:=mAnteilSum+fKostArr[mAnzKs].Anteil;
//      end;
//    end;//for
//
//    if mAnzKs=0
//    then mAnzKs:=1; // Kst=Null übergeben
//
//    if mAnteilSum=0
//    then begin
//      mAnteilSum:=1;
//      fKostArr[mAnzKs].Anteil:=1;
//    end; // Faktor 1 vorgeben
//  end;
end;

procedure TPreisErmittlung.Cancel(Sender: TObject);
begin
  fCancel := true;
end;

function TPreisErmittlung.CheckKundeGegenPaket(aPaketSatz: PaketType; aKundeNr: Integer): Boolean;
var
  I: Integer;
begin
  result := true;
  for I := 1 to Length(aPaketSatz.NurKunde)
  do begin
    if aPaketSatz.NurKunde[i] = aKundeNr
    then exit;
  end;
  result := false;
end;

procedure TPreisErmittlung.Execute(aProbe: TProbe; aDoProtokoll: Boolean; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
var
  mBuchStl: TStringlistEx;
begin
  mBuchStl := TStringlistEx.Create;
  try
    mBuchStl.Clear;

    if Application.Terminated
    then exit;

    PreiseErmitteln(aProbe.LadisProbe,
                    mBuchStl,
                    aFilterPreisErmittelnFn);

    ResultsToDB(mBuchStl,
                aDoProtokoll);
  finally
    mBuchStl.Free;
  end;
end;

{{
Sammelt alle aktiven Pakete in eine Paketliste
}
procedure TPreisErmittlung.FuellePaketListe;
var
  mFound: Boolean;
  mSatzNr: Integer;
  mKey: Integer;
begin
  fAlleAktivenPakete.Clear;
  PaketVz.FirstInt(mKey, mSatzNr, mFound);
  while mFound do
  begin
    LoadPaket(mSatzNr, fPaketSatz);

    if fPaketSatz.Aktiv
    then fAlleAktivenPakete.Add(TPaketEx.Create(fPaketSatz,mSatzNr));

    PaketVz.NextInt(mKey, mSatzNr, mFound);
  end;// while
end;

function TPreisErmittlung.HoleAnalyseAuftragIndex(aAnalyseNr: Integer; aAuftragAnalysenListe, aIgnorelist: TStringlistEx): Integer;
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

procedure TPreisErmittlung.InitProtokoll;
begin
  fPaketListe := TPaketList.Create;
  fAuftragAnalysenListe := TAuftragAnalysenListe.Create;
end;

function TPreisErmittlung.IsPaketZeile(aZeile, aAnalyseNr, aPaNr: Integer; out aAuftragAnalyse: TAuftragAnalyse): Boolean;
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

function TPreisErmittlung.Metallpreis(aDateiNr, aMetallNr: Integer; aFixParaPreisNr : byte): Real;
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

procedure TPreisErmittlung.Paketdurchsuchen;
var
  I, j, k, l, ze, mPaketNr, sn, p, jp: Integer;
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
  Clear(fPaketArr, Sizeof(fPaketArr));
  fPaketListe.Clear;
  Stl := TStringlist.Create;
  try
    for p := 0 to fAlleAktivenPakete.Count-1 do
    begin
      fPaketSatz := fAlleAktivenPakete[p].LadisPaket;
      mPaketNr := fPaketSatz.Nummer;

      j := 0;
      for I := 1 to 15 do
        if fPaketSatz.AnalyseArr15[I].e[1] > 0 then
          j := j + 1;
      b := false;

      for I := 1 to 10 do
        if fPaketSatz.NurKunde[I] > 0 then
          b := true; // einschränkung vorhanden
      // 08.06.2019 den niedrigsten möglichen VK-Preis finden, falls mehrere Pakete möglich sind
      jp := 1;
      if (fKuSatz.PreisKategorie in [1 .. cMaxPreisKategorie]) and (fKuSatz.PreisKategorie > jp) then
        jp := fKuSatz.PreisKategorie;

      sh := Rdms(fPaketSatz.VkPreis[jp]);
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
          if fPaketSatz.NurKunde[I] = fKuSatz.Nummer then
            b := false;
      if b = false then
      // 15.02.2011 eingeschränkt um Kundennummer, false=ohne Einschränkung
        Stl.Add(Rights('0' + Stri(j), 2) + sh + Rights('00000000' + Stri(mPaketNr), 8));
      // 08.06.2019 sh erweitert um Rückwärts-Preis
    end;
    Stl.Sort; // enthält alle Pakete, die für diesen Kunden erlaubt sind (ohne-Kundeneinschränkung und nur-für-diesen-Kunden)
    // Stl.SaveToFile(NormDirVz+'Lafaktu\PaketStl.txt'); // 12.06.2019 testweise
    for k := Stl.Count - 1 downto 0 do
    // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket), erst ohne=1 dann mit=0 Kundeneinschränkung 08.06.2019
    begin // prüfe ein Paket, ob es vorhanden ist
      fPaketSatz := fAlleAktivenPakete.FindByPaketNr(ValNr(Copy(Stl[k], 11, 8))).LadisPaket;
      // 10 stellen vorweg wg. Sort: Anz.Analysen + Preis.rückwärts
      Clear(harr, Sizeof(harr));
      Clear(harn, Sizeof(harn));
      for j := 1 to 15 do
      begin
        harr[j] := - 1; // muss nicht vorhanden sein, nicht definiert
        if fPaketSatz.AnalyseArr15[j].e[1] > 0 then
        begin
          harr[j] := 0; // nicht vorhanden, ist zu suchen
          for ze := 1 to MaxPruefAuftrag do
            if fPaketArr[ze].PaketNr = 0
            // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
            then
              if fProbenSatz.PruefAuftrag[ze].Art > 0 then
                if (fProbenSatz.PruefAuftrag[ze].Status in [0, 1, 2])
                // 1=erfaßt, 2=fertig, 3=deaktiviert
                then
                  if fProbenSatz.PruefAuftrag[ze].PaNr = fPaNr then
                  begin
                    for l := 1 to 10 do // 10 oder-Verknüpfungen möglich
                    begin
                      if (fProbenSatz.PruefAuftrag[ze].Art div 10) = (fPaketSatz.AnalyseArr15[j].e[l] div 10) then
                      begin
                        harr[j] := fPaketSatz.Nummer;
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
            if (fPaketListe.Find(fPaketSatz.Nummer) = nil)then
            begin
              mPaket := TPaket.Create;
              mPaket.AddLadisPaket(fPaketSatz);
              fPaketListe.Add(mPaket);
            end;

            ze := harn[I];
            fPaketArr[ze].PaketNr := fPaketSatz.Nummer;
            // PaketArr[ze].PaketIndex:=PaketSatz.AnalyseArr15[0].;
            j := j + 1;
            fPaketArr[ze].lfdNr := j; // zur Kennung, nur bei 1 wirklich anzeigen
            st := GetPiKey(fProbenSatz.PruefAuftrag[ze].PBDat,fProbenSatz.PruefAuftrag[ze].PBLfd);
            SetStr(st, fPaketArr[harn[I]].mPB_Nr, Sizeof(fPaketArr[harn[I]].mPB_Nr));
          end;
      end;
    end;
  finally
    Stl.Free;
  end;
end;

procedure TPreisErmittlung.PreiseErmitteln(aProbe: ProbenType; var aBuchStl: TStringlistEx; aFilterPreisErmittelnFn: TFilterPreisErmittelnFn = nil);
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
  mAuftragAnalyse : TAuftragAnalyse;
  mFaktuSatzNr,I, j, ze, mPaSn, z: Integer;
  mPreis: real;
  n64: int64;
  b : Boolean;
  mBemerkungPA: Ansistring;
  mPiStr : string;
  mPaNrStl,
  mBuchzeilePtr: TStringlistEx;
  mPB_Nummer: string;
  mPA_Datum: TDateTime;
  mKonto: Integer;
  mPA_Status: TPA_Status;
  mPruefStatus: TPruefStatus;
  mFaktuDatum: TDateTime;
begin
  // diese Stringliste liefert alle Buchungen, die auftreten werden, mit Labcode/Paketnr,Preis usw.
  mPaNrStl := TStringlistEx.Create;
  try
    fProbenSatz := aProbe;

    if aBuchStl = nil
    then aBuchStl := TStringlistEx.Create;

    aBuchStl.Clear;
    fBuchStlPtr := aBuchStl;

    fProbenSatz.PiDat := DatumVali(DatumStri(fProbenSatz.PiDat));
    for I := 1 to MaxPruefAuftrag
    do begin
      fProbenSatz.PruefAuftrag[I].PBDat := DatumVali(DatumStri(fProbenSatz.PruefAuftrag[I].PBDat));

      if (fProbenSatz.PruefAuftrag[i].Art <= 0)
      then continue;

      mFaktuSatzNr := FaktuVz.ReadInt(fProbenSatz.PruefAuftrag[i].PaNr);
      if (mFaktuSatzNr <= 0)
      then continue;

      fSeek(fFaktu,mFaktuSatzNr);
      fRead(fFaktu,fFaktuSatz);
      fFakturSatzZeilen.Add(i,fFaktuSatz);
    end;//for

    FuellePaketListe;
    fAlleAktivenPakete.SortByPaketNr;
    fAuftragAnalysenListe.Clear;

    for ze := 1 to MaxPruefAuftrag do
    begin
      if not fFakturSatzZeilen.TryGetValue(ze,fFaktuSatz)
      then continue;

      GetKunde(fFaktuSatz.KuNr,fKuSatz);
      if (GetKuNrFuerAuftrag(ze, aProbe) = fFaktuSatz.KuNr)
      then begin
        mAuftragAnalyse := TAuftragAnalyse.Create;
        mAuftragAnalyse.fAnalyseNr := fProbenSatz.PruefAuftrag[ze].Art;
        mAuftragAnalyse.fZeile := ze;
        mAuftragAnalyse.fPaNr := fProbenSatz.PruefAuftrag[ze].PaNr;
        mAuftragAnalyse.fKundeNr := fFaktuSatz.KuNr;
        fAuftragAnalysenListe.Add(mAuftragAnalyse);

        if (fProbenSatz.PruefAuftrag[ze].Status in [0, 1, 2])
        // 1=erfaßt, 2=fertig, 3=deaktiviert
        then
          if mPaNrStl.IndexOf(Stri(fProbenSatz.PruefAuftrag[ze].PaNr)) = -1 then
          begin
            mPaNrStl.Add(Stri(fProbenSatz.PruefAuftrag[ze].PaNr));
            // kann auch 0 sein, falls noch nicht belegt
          end;
      end;//if
    end;//for

    n64 := 0;
    for mPaSn := 0 to mPaNrStl.Count - 1 do
    begin
      fPaNr := ValI(mPaNrStl[mPaSn]);
      z := 0;
      // hier durchsuchen, ob Analysen zum Paket zusammengefasst werden können.
      // Array 1..24/30 mit Paketnummer und Kz für erstmalige Anzeige und wiederholt wg. PB-Nr
      // aufbauen, mit denselben Prüfkriterien wie unten
      // erst kurz vor dem Ausdruck unten ersetzen und anderen Text nehmen
      Paketdurchsuchen;
      BestimmePaketeFuerAuftragszeilen(fPaNr);

      mPiStr := GetPiKey(aProbe.PIDat, aProbe.PILfd);
      for ze := 1 to MaxPruefAuftrag
      do begin
        if (fProbenSatz.PruefAuftrag[ze].Art > 0)
        and fFakturSatzZeilen.TryGetValue(ze,fFaktuSatz)
        and (GetKuNrFuerAuftrag(ze, aProbe) = fFaktuSatz.KuNr)
        and ( not Assigned(aFilterPreisErmittelnFn) or aFilterPreisErmittelnFn(fProbenSatz,ze, fFaktuSatz))
        then begin
          // 1=erfaßt, 2=fertig, 3=deaktiviert
          if (fProbenSatz.PruefAuftrag[ze].Status in [0, 1, 2])
          then begin
            if not TPruefSatz.StaticLoadPruefsatz(GetPruefKey(fProbenSatz.PiDat, fProbenSatz.PiLfd, ze), fPruefSatz)
            then continue;

//            GetKunde(fFaktuSatz.KuNr,fKuSatz);
//            Paketdurchsuchen;
//            BestimmePaketeFuerAuftragszeilen(fPaNr);
            mPA_Datum := TConvertDatum.StaticIntDateToDateTime(fFaktuSatz.PaDat);
            mFaktuDatum := TConvertDatum.StaticIntDateToDateTime(fFaktuSatz.FaktuDat);
            mKonto := 0;
            mPA_Status := TPA_Status.pasOffen;
            mPruefStatus := TPruefStatus.psOffen;

            if fProbenSatz.PruefAuftrag[ze].PaNr = fPaNr
            then begin
              GetKunde(fFaktuSatz.KuNr,fKuSatz);
              mPB_Nummer := GetPIKey(fPruefSatz.PbDat,fPruefSatz.PbLfd);
              LoadAnalyseart(AnalyseVz.ReadInt(fProbenSatz.PruefAuftrag[ze].Art), fAnSatz);
              CalcKostenstellen(fAnsatz);

              if fAnSatz.Nummer <> fProbenSatz.PruefAuftrag[ze].Art
              then AddInfo('Fehler bei Analysenart: gesucht=' +
                           Stri(fProbenSatz.PruefAuftrag[ze].Art) + '  gefunden=' +
                           Stri(fAnSatz.Nummer));

              if IsPaketZeile(ze, fProbenSatz.PruefAuftrag[ze].Art, fPaNr , mAuftragAnalyse)
              then begin
                fPaketSatz := fAlleAktivenPakete.FindByPaketNr(mAuftragAnalyse.fPaketNr, true (*sortiert*)).LadisPaket;
//                GetPaket(mAuftragAnalyse.fPaketNr,fPaketSatz);

                if (mAuftragAnalyse.fPaketNr <> fPaketSatz.Nummer)
                then AddInfo('Fehler bei Paketen: gesucht=' +
                             Stri(mAuftragAnalyse.fPaketNr) + '  gefunden=' +
                             Stri(fPaketSatz.Nummer));
                j := 1;
                if (fKuSatz.PreisKategorie in [1 .. cMaxPreisKategorie])
                and (fKuSatz.PreisKategorie > j)
                then j := fKuSatz.PreisKategorie;

                if (mAuftragAnalyse.fIsZuerstGefundenePaketZeile)
                then mPreis := fPaketSatz.VkPreis[j] // Preis 1, 2 oder 3 nehmen
                else mPreis := 0;

                fPaketMwst16 := false;
                AddZeile(fPaketSatz.Nummer,
                         mAuftragAnalyse.fPaketSubNr,
                         fProbenSatz.PruefAuftrag[ze].Art,
                         Strip(fPaketSatz.Kuerzel),
                         mPreis,
                         false, //notusedFlag
                         true, // PaketFlag
                         ze,
                         fKuSatz.Nummer,
                         fPaketSatz,
                         mPB_Nummer,
                         fPaNr,
                         mPA_Datum,
                         mKonto,
                         mPA_Status,
                         mPruefStatus,
                         fKostArr[1].Kostenstelle,
                         fKostArr[2].Kostenstelle,
                         fKostArr[3].Kostenstelle,
                         fKostArr[4].Kostenstelle,
                         fKostArr[5].Kostenstelle,
                         fKostArr[1].Betrag / 100,
                         fKostArr[2].Betrag / 100,
                         fKostArr[3].Betrag / 100,
                         fKostArr[4].Betrag / 100,
                         fKostArr[5].Betrag / 100,
                         mFaktuDatum
                         );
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
                if (fKuSatz.PreisKategorie in [1 .. cMaxPreisKategorie]) and
                  (fKuSatz.PreisKategorie > j) then
                  j := fKuSatz.PreisKategorie;

                if b // Schwermetalle usw
                then
                  j := 1; // grundsätzlich hier den ersten Preis nehmen. wg. Max s.u.
                mPreis := fAnSatz.VkPreis[j]; // Preis 1, 2 oder 3 nehmen
                mPreis := mPreis + SucheMetallpreis(fAnSatz, fPruefSatz, fKuSatz.FixParaPreisNr);
                // 25.07.2015 incl. Paketsuche
                if b // eigentlich nur bei Mineralien
                // hier Kennzeichen für nach-oben-begrenzen-auf-VK3 einbauen
                then
                  if fAnSatz.VkPreis[3] > fAnSatz.VkPreis[1]
                  then begin
                    if mPreis > fAnSatz.VkPreis[3]
                    then mPreis := fAnSatz.VkPreis[3]; // 27.05.09 begrenzt
                  end;
                AddZeile(0, // Keine Paket-Nr
                         0, // Keine Paket-Sub-Nr
                         fAnSatz.Nummer,
                         Strip(fAnSatz.LangtextD),
                         mPreis,
                         false,
                         false,
                         ze,
                         fKuSatz.Nummer,
                         fPaketSatz,
                         mPB_Nummer,
                         fPaNr,
                         mPA_Datum,
                         mKonto,
                         mPA_Status,
                         mPruefStatus,
                         fKostArr[1].Kostenstelle,
                         fKostArr[2].Kostenstelle,
                         fKostArr[3].Kostenstelle,
                         fKostArr[4].Kostenstelle,
                         fKostArr[5].Kostenstelle,
                         fKostArr[1].Betrag / 100,
                         fKostArr[2].Betrag / 100,
                         fKostArr[3].Betrag / 100,
                         fKostArr[4].Betrag / 100,
                         fKostArr[5].Betrag / 100,
                         mFaktuDatum
                         ); // Rest einfügen vom Text, evtl. Preis
                n64 := n64 + Val64(Rdm(mPreis));
                z := z + 1; // Posten zählen
              end; // kein Paketpreis verwendet
            end; //if
          end; //if
        end;//if
      end;// for
      mPaNrStl[mPaSn] := mPaNrStl[mPaSn] + '|' + Stri(z);
    end;//for

    Sonstig.GetStr(mBemerkungPA, mBemerkungPA, Length(aProbe.PaBemerkung));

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

function TPreisErmittlung.SucheMetallpreis(var AnSatz: AnalyseType; var Pruef: PruefType; aFixParaPreisNr : byte): Real;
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

  result := r;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TAuftragAnalyse ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPreisErmittlung.TAuftragAnalyse.Copy: TPreisErmittlung.TAuftragAnalyse;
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
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TPreisErmittlung.TAuftragAnalysenListe ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPreisErmittlung.TAuftragAnalysenListe.FindAnalysenNr(aAnalysenNr : integer): Boolean;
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

function TPreisErmittlung.TAuftragAnalysenListe.FindAnalysePerZeilenNr(aZeilenNr: integer): TPreisErmittlung.TAuftragAnalyse;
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
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPreisErmittlung.TPaket ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisErmittlung.TPaket.create;
var
  i : integer;
begin
  inherited create;
  fPaketZeilenListe := TObjectList<TPaketZeile>.Create();
  fBenoetigtePaketSpaltenListe := TList<Integer>.Create;
end;

destructor TPreisErmittlung.TPaket.destroy;
begin
  fPaketZeilenListe.Free;
  fBenoetigtePaketSpaltenListe.Free;
end;

procedure TPreisErmittlung.TPaket.AddLadisPaket(aLadisPaket: PaketType);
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

function TPreisErmittlung.TPaket.Copy: TPreisErmittlung.TPaket;
begin
  result := TPaket.Create;
  result.fLadisPaket := fLadisPaket;
end;

function TPreisErmittlung.TPaket.PaketGefunden(aImAuftragGefundeneAnalysen: TAuftragAnalysenListe): Boolean;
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
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TPaketList ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPreisErmittlung.TPaketList.Find(aPaketNr : integer): TPreisErmittlung.TPaket;
var
  I: Integer;
begin
  for I := 0 to count-1 do
  begin
    if (TPreisErmittlung.TPaket(Items[i]).LadisPaket.Nummer = aPaketNr) then
    begin
      result := Items[i];
      exit;
    end;
  end;
  result := nil;
end;

procedure TPreisErmittlung.TPaketList.SortiereAnalyseZeile(aAnalysenListe : TAuftragAnalysenListe);
var
  I: Integer;
begin
  for i := 0 to count-1 do
    items[i].fPaketZeilenListe.Sort();
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPreisErmittlung.TPaketZeile *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisErmittlung.TPaketZeile.create;
begin
  inherited create;
  fPaketSpaltenListe := TList<TPaketSpalte>.Create;
end;

destructor TPreisErmittlung.TPaketZeile.destroy;
begin
  fPaketSpaltenListe.Free;
  inherited;
end;




end.
