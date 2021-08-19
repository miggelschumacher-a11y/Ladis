unit uSaveProbe;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uProbe,
  uLfdNr, Typen, uStringlistEx,  System.Generics.Collections ;

type
  TSaveProbe = class(TInterfacedObject)
  private
    fConnectionString: string;
    fLfdNrListe: TStringlistEx;
    fMemorystream: TMemorystream;
    fRecordIdentifikation: TRecordIdentifikation;
    procedure DateiSpeicherReservieren(aProben: TList<TProbe>);
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    procedure DatenDateiSchluesselErzeugen(aLadisDatum: word; aKundeNr: Integer);
    procedure IndexDateiSchluesselErzeugen(aLadisDatum: word);
    procedure ProbenInDateiSchreiben(aProben: TList<TProbe>; aLadisDatum: word);
    procedure PruefSaetzeInDateiSchreiben(aProben: TList<TProbe>);
    function Save(aProben: TList<TProbe>): Integer;
    class function Static_Save(const aConnectionString: string; aProben: TList<TProbe>): Integer; static;
    procedure SyncDB(aProben: TList<TProbe>);
  end;


implementation

uses
  NetzIO, Sonstig, Calls, uConvertDatum, dPerformanceInfo;

{
**************************************************************************************************************************************************************************************************************************************************** TSaveProbe ****************************************************************************************************************************************************************************************************************************************************
}
constructor TSaveProbe.Create(const aConnectionString: string);
begin
  fMemorystream := TMemorystream.Create;
  fLfdNrListe := TStringlistEx.Create;
  fConnectionString := aConnectionString;
  inherited Create;
end;

destructor TSaveProbe.Destroy;
begin
  fMemorystream.Free;
  fLfdNrListe.Free;
  inherited Destroy;
end;

procedure TSaveProbe.DateiSpeicherReservieren(aProben: TList<TProbe>);
var
  I: Integer;
begin
  for I := 0 to aProben.Count-1 do
  begin
    Clear(fRecordIdentifikation,Sizeof(fRecordIdentifikation));
    InsertIntegerSatz(Sonstig.fProben,
                      aProben[i].LadisProbe.KundenNummer0,
                      fRecordIdentifikation.snr);
    fMemorystream.Write(fRecordIdentifikation,Sizeof(fRecordIdentifikation));
  end;
end;

procedure TSaveProbe.DatenDateiSchluesselErzeugen(aLadisDatum: word; aKundeNr: Integer);
var
  I: Integer;
  mAktuelleProbe : TProbe;
begin
  ProbenVz.Lock;
  try
    for i := 0 to fLfdNrListe.Count-1 do
    begin
      fMemorystream.Position := i * Sizeof(fRecordIdentifikation);
      fMemorystream.Read(fRecordIdentifikation,Sizeof(fRecordIdentifikation));
      ProbenVz.InsertStrTemp(GetProbenKey(aKundeNr, aLadisDatum, fRecordIdentifikation.lfd),fRecordIdentifikation.snr);
    end; //for
    ProbenVz.Save;
  finally
    ProbenVz.UnLock;
  end;
end;

procedure TSaveProbe.IndexDateiSchluesselErzeugen(aLadisDatum: word);
var
  I: Integer;
  mAktuelleProbe : TProbe;
begin
  ProbPiVz.SetQuickFlag(true);
  ProbPiVz.Lock;
  try
    for i := 0 to fLfdNrListe.Count-1 do
    begin
      fMemorystream.Position := i * Sizeof(fRecordIdentifikation);
      fMemorystream.Read(fRecordIdentifikation,Sizeof(fRecordIdentifikation));
      fRecordIdentifikation.lfd := ValI(fLfdNrListe[i]);
      fMemorystream.Position := i * Sizeof(fRecordIdentifikation);
      fMemorystream.Write(fRecordIdentifikation,Sizeof(fRecordIdentifikation));
      ProbPiVz.InsertStrTemp(GetPiKey(aLadisDatum,fRecordIdentifikation.lfd),fRecordIdentifikation.snr);
    end; //for
    ProbPiVz.Save;
  finally
    ProbPiVz.UnLock;
    ProbPiVz.SetQuickFlag(false);
  end;
end;

procedure TSaveProbe.ProbenInDateiSchreiben(aProben: TList<TProbe>; aLadisDatum: word);
var
  i : integer;
  mKuSatz : KundenType;
  mAktuelleProbe : ProbenType;
begin
  for I := 0 to aProben.Count-1 do
  begin
    mAktuelleProbe := aProben[i].LadisProbe;
    fMemorystream.Position := i * Sizeof(fRecordIdentifikation);
    fMemorystream.Read(fRecordIdentifikation,Sizeof(fRecordIdentifikation));

    if Strip(mAktuelleProbe.HerkunftslandKz) = '_' then
    begin
      GetKunde(mAktuelleProbe.KundenNummer0, mKuSatz);
      mAktuelleProbe.HerkunftslandKz := mKuSatz.LandKz;
    end;

    mAktuelleProbe.PILfd := fRecordIdentifikation.lfd;
    mAktuelleProbe.PIDat := aLadisDatum;
    SetStr('#'+Stri(i+1),mAktuelleProbe.Charge1,Sizeof(mAktuelleProbe.Charge1));
    fSeek(fProben,fRecordIdentifikation.snr);
    fWrite(fProben,mAktuelleProbe);
    aProben[i].LadisProbe := mAktuelleProbe;
  end;// for
end;

procedure TSaveProbe.PruefSaetzeInDateiSchreiben(aProben: TList<TProbe>);
var
  i,j : integer;
  mAktuelleProbe : ProbenType;
  mPrSatz : PruefType;
  mSatzNr : Integer;
begin
  PruefVz.Lock;
  try
    for I := 0 to aProben.Count-1 do
    begin
      mAktuelleProbe := aProben[i].LadisProbe;
      for j:=1 to Length(mAktuelleProbe.PruefAuftrag) do
      begin
        if mAktuelleProbe.PruefAuftrag[j].Art <= 0 then
          continue;

        mPrSatz.PiDat := mAktuelleProbe.PIDat;
        mPrSatz.PiLfd := mAktuelleProbe.PILfd;
        mPrSatz.ULfd := j;
        mPrSatz.Analyseart:= mAktuelleProbe.PruefAuftrag[j].Art;
        SetStr(aProben[i].KundenAuftrag,mPrSatz.KundenAuftrag,Sizeof(mPrSatz.KundenAuftrag));
        InsertIntegerSatz(fPruef, j, mSatzNr);
        GetBestGrenzen(mAktuelleProbe.PruefAuftrag[j].Art,mPrSatz,True);
        fSeek(fPruef,mSatzNr);
        mPrSatz.StandardTextVerwenden := Byte(true);
        fWrite(fPruef,mPrSatz);
        PruefVz.InsertStrTemp(GetPruefKey(mPrSatz.PiDat,mPrSatz.PiLfd,mPrSatz.ULfd),mSatzNr);
      end; //for
      PruefVz.Save;
    end;// for
  finally
    PruefVz.UnLock;
  end;
end;

function TSaveProbe.Save(aProben: TList<TProbe>): Integer;
var
  mAktuelleProbe : TProbe;
  mRecordIdentifikation : TRecordIdentifikation;
  mDatum : TDateTime;
  mLfdNr: Integer;
  mLfdnrData : TLfdnr;
begin
  result := 0;
  if (aProben.Count <= 0) then
    exit;

  fLfdNrListe.Clear;
  TryStrToDateTime(Sonstig.DatumStri(aProben[0].LadisProbe.PIDat), mDatum);
  mLfdnrData := TLfdnr.Create(fConnectionString);
  try
    mLfdnrData.HoleFreieLfdNrVonBis(TLfdNrTyp.PI, mDatum, fLfdNrListe, aProben.Count);
  finally
    mLfdnrData.Free;
  end;
  if (fLfdNrListe.Count <= 0) then
    raise Exception.Create('Fehler in "TSaveProbe.Save"' + #13#10 + 'Konnte keine Lfd-Nr. erzeugen!');

  // Naechste LfdNr holen.
  // Sie sind in "fLfdNrListe"
  mLfdNr := ValI(fLfdNrListe[fLfdNrListe.Count-1]);
  if ((mLfdNr <= 0)or(mLfdNr > 9999)) then
    raise Exception.CreateFmt('Fehler in "TSaveProbe.Save"' + #13#10 + 'Lfd-Nr. (%d) ist ungültig!', [mLfdNr]);

  DateiSpeicherReservieren(aProben);
  IndexDateiSchluesselErzeugen(aProben[0].LadisProbe.PIDat);
  DatenDateiSchluesselErzeugen(aProben[0].LadisProbe.PIDat, aProben[0].LadisProbe.KundenNummer0);
  ProbenInDateiSchreiben(aProben, aProben[0].LadisProbe.PIDat);
  PruefSaetzeInDateiSchreiben(aProben);
  SyncDB(aProben);
  result := aProben.Count;
end;

class function TSaveProbe.Static_Save(const aConnectionString: string; aProben: TList<TProbe>): Integer;
var
  mSaveProbe : TSaveProbe;
begin
  mSaveProbe := TSaveProbe.Create(aConnectionString);
  try
    result := mSaveProbe.Save(aProben);
  finally
    mSaveProbe.Free;
  end;
end;

procedure TSaveProbe.SyncDB(aProben: TList<TProbe>);
var
  I: Integer;
  mKuSatz : KundenType;
  mAktuelleProbe : TProbe;
  mPerformanceInfoData : TPerformanceInfoData;
begin
  mPerformanceInfoData := TPerformanceInfoData.Create(fConnectionString);
  try
    for I := 0 to aProben.Count - 1 do
    begin
      mAktuelleProbe := aProben[i];
      LoadKunde(KundenNrVz.ReadInt(mAktuelleProbe.LadisProbe.KundenNummer0), mKuSatz);
      if (mKuSatz.Nummer > 10) then
      begin
        mPerformanceInfoData.PruefeProbe(mAktuelleProbe.LadisProbe);
      end;
    end;
  finally
    mPerformanceInfoData.Free;
  end;
end;


end.
