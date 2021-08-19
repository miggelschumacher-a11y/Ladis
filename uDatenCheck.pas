unit uDatenCheck;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, uObjectList, uStringlistEx;

type
  TDatenCheckData = class;
  TDatenCheckDataList = class;

  TDatenCheck = class(TInterfacedObject)
  private
    fDataList: TDatenCheckDataList;
    procedure CheckDatenPrim(aMonateZurueck: Integer);
    function Pruefen(aPruefSatz: PruefType; aProbe: ProbenType; aLfdNr: integer): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    procedure CheckDaten(aMonateZurueck: Integer);
    function PasstPruefsatzZuPruefauftrag(aPruefSatz: PruefType; aProbe : ProbenType; aLfdNr : integer; aFehlerInfo : TStrings): Boolean;
    class procedure StaticCheckDaten(aMonateZurueck: Integer); overload; static;
  end;

  TDatenCheckData = class(TObject)
  private
    fPI: string;
    fPruefauftragAnalyseNr: Integer;
    fPruefauftragPaNr: Integer;
    fPruefauftragPbDat: Integer;
    fPruefauftragPbLfd: Integer;
    fPruefsatzAnalyseNr: Integer;
    fPruefsatzPaNr: Integer;
    fPruefsatzPbDat: Integer;
    fPruefsatzPbLfd: Integer;
    fULfd: Integer;
    fInfoText: TStringlistEx;
  public
    constructor Create;
    destructor Destroy; override;
    property PI: string read fPI write fPI;
    property PruefauftragAnalyseNr: Integer read fPruefauftragAnalyseNr write fPruefauftragAnalyseNr;
    property PruefauftragPaNr: Integer read fPruefauftragPaNr write fPruefauftragPaNr;
    property PruefauftragPbDat: Integer read fPruefauftragPbDat write fPruefauftragPbDat;
    property PruefauftragPbLfd: Integer read fPruefauftragPbLfd write fPruefauftragPbLfd;
    property PruefsatzAnalyseNr: Integer read fPruefsatzAnalyseNr write fPruefsatzAnalyseNr;
    property PruefsatzPaNr: Integer read fPruefsatzPaNr write fPruefsatzPaNr;
    property PruefsatzPbDat: Integer read fPruefsatzPbDat write fPruefsatzPbDat;
    property PruefsatzPbLfd: Integer read fPruefsatzPbLfd write fPruefsatzPbLfd;
    property ULfd: Integer read fULfd write fULfd;
    property InfoText: TStringlistEx read fInfoText write fInfoText;
  end;

  TDatenCheckDataList = class(TObjectList<TDatenCheckData>)
  end;


implementation

uses
  Calls, Sonstig, uProbe, uPruefSatz, InfoText, DateUtils;

{
*************************************************************************************************************************************************************************************************************************************************** TDatenCheck ****************************************************************************************************************************************************************************************************************************************************
}
constructor TDatenCheck.Create;
begin
  inherited Create;
  fDataList := TDatenCheckDataList.Create();
end;

destructor TDatenCheck.Destroy;
begin
  FreeAndNil(fDataList);
  inherited Destroy;
end;

procedure TDatenCheck.CheckDaten(aMonateZurueck: Integer);
var
  mVonTag : word;
  mVonMonat : word;
  mVonJahr: word;
  mBisTag : word;
  mBisMonat : word;
  mBisJahr: word;
  mDatum : TDateTime;
  mVonDatum : TDateTime;
  mBisDatum : TDateTime;
  mKomplettInfo : TStringlistEx;
  mInfo : TStringlistEx;
  mPiLfdNr : integer;
  I, mIndex: Integer;
  mLadisDatum : Integer;
  s, mPiStr : string;
  mProbe : TProbe;
  mInfoWin : TInfoTextanzeige;
  mAnzTage : integer;
  mDatenCheckData : TDatenCheckData;
begin
  mKomplettInfo := TStringlistEx.Create;
  mInfo := TStringlistEx.Create;
  mProbe := TProbe.Create;
  mInfoWin := TInfoTextanzeige.Create(nil);
  try
    mBisDatum := now;
    DecodeDate(mBisDatum, mBisJahr, mBisMonat, mBisTag);
    mVonDatum := IncMonth(mBisDatum, -aMonateZurueck);
    DecodeDate(mVonDatum, mVonJahr, mVonMonat, mVonTag);

    mAnzTage := 0;
    mDatum := mVonDatum;
    while (mDatum <= mBisDatum) do
    begin
      if not(DayOfWeek(mDatum) in [1,7]) then
        Inc(mAnzTage);
      mDatum := IncDay(mDatum);
    end;//while

    mInfoWin.SetText(Format('Daten-Check von %s bis %s',[FormatDateTime('dd.mm.yyyy', mVonDatum), FormatDateTime('dd.mm.yyyy', mBisDatum)]));
    mInfoWin.SetMax(mAnzTage * 9999, '' );
    mInfoWin.ProgressBar.Position := 0;

    mDatum := mVonDatum;
    while (mDatum <= mBisDatum) do
    begin
      if not(DayOfWeek(mDatum) in [1,7]) then
      begin
        mInfo.Clear;
        s := FormatDatetime('dd.mm.yyyy', mDatum);
        mLadisDatum := DatumVali(s);
        for mPiLfdNr := 1 to 9999 do
        begin
          mInfoWin.ProgressBar.Position := mInfoWin.ProgressBar.Position + 1;
          if (mPiLfdNr mod 1000 = 0) then
          begin
            Application.ProcessMessages;
          end;

          mPiStr := GetPiKey(mLadisDatum, mPiLfdNr);
          if mProbe.LoadProbe(mPiStr) then
          begin
            for I := 1 to Length(mProbe.LadisProbe.PruefAuftrag) do
            begin
              if (mProbe.LadisProbe.PruefAuftrag[i].Art > 0) then
              begin
                mIndex := mProbe.PruefsatzListe.Find(mProbe.GetPI, i);
                if (mIndex < 0) then
                begin
                  continue;
                end;

                PasstPruefsatzZuPruefauftrag(TPruefSatz(mProbe.PruefsatzListe[mIndex]).LadisPruefsatz,
                                             mProbe.LadisProbe,i,mInfo);
                if (mInfo.Count > 0) then
                begin
                  mKomplettInfo.Add('');
                  mKomplettInfo.Add('PI' + mPiStr );
                  mKomplettInfo.AddStrings(mInfo);
                  mInfo.Clear;
                end;
              end;//if
            end; //for
          end;//if
        end; //for
      end;//fi
      mDatum := IncDay(mDatum);
    end;//while

    if (mKomplettInfo.Count > 0) then
      mKomplettInfo.SaveToFile('CheckDaten.txt');
  finally
    mInfoWin.Close;
    mInfo.Free;
    mKomplettInfo.Free;
    mProbe.Free;
  end;
end;

procedure TDatenCheck.CheckDatenPrim(aMonateZurueck: Integer);
var
  mVonTag : word;
  mVonMonat : word;
  mVonJahr: word;
  mBisTag : word;
  mBisMonat : word;
  mBisJahr: word;
  mDatum : TDateTime;
  mVonDatum : TDateTime;
  mBisDatum : TDateTime;
  mKomplettInfo : TStringlistEx;
  mInfo : TStringlistEx;
  mPiLfdNr : integer;
  I, mIndex: Integer;
  mLadisDatum : Integer;
  s, mPiStr : string;
  mProbe : TProbe;
  mInfoWin : TInfoTextanzeige;
  mAnzTage : integer;
  mLadisPruefsatz : PruefType;
  mDatenCheckData : TDatenCheckData;
begin
//  fDataList.Clear;
//  mKomplettInfo := TStringlistEx.Create;
//  mInfo := TStringlistEx.Create;
//  mProbe := TProbe.CreateSimple;
//  mInfoWin := TInfoTextanzeige.Create(nil);
//  try
//    mBisDatum := now;
//    DecodeDate(mBisDatum, mBisJahr, mBisMonat, mBisTag);
//    mVonDatum := IncMonth(mBisDatum, -aMonateZurueck);
//    DecodeDate(mVonDatum, mVonJahr, mVonMonat, mVonTag);
//
//    mAnzTage := 0;
//    mDatum := mVonDatum;
//    while (mDatum <= mBisDatum) do
//    begin
//      if not(DayOfWeek(mDatum) in [1,7]) then
//        Inc(mAnzTage);
//      mDatum := IncDay(mDatum);
//    end;//while
//
//    mInfoWin.SetText(Format('Daten-Check von %s bis %s',[FormatDateTime('dd.mm.yyyy', mVonDatum), FormatDateTime('dd.mm.yyyy', mBisDatum)]));
//    mInfoWin.SetMax(mAnzTage * 9999, '' );
//    mInfoWin.ProgressBar.Position := 0;
//
//    mDatum := mVonDatum;
//    while (mDatum <= mBisDatum) do
//    begin
//      if not(DayOfWeek(mDatum) in [1,7]) then
//      begin
//
//        mInfo.Clear;
//        s := FormatDatetime('dd.mm.yyyy', mDatum);
//        mLadisDatum := DatumVali(s);
//        for mPiLfdNr := 1 to 9999 do
//        begin
//          mInfoWin.ProgressBar.Position := mInfoWin.ProgressBar.Position + 1;
//          if (mPiLfdNr mod 1000 = 0) then
//          begin
//            Application.ProcessMessages;
//          end;
//
//          mPiStr := GetPiKey(mLadisDatum, mPiLfdNr);
//          if mProbe.LoadProbe(mPiStr) then
//          begin
//            for I := 1 to Length(mProbe.LadisProbe.PruefAuftrag) do
//            begin
//              if (mProbe.LadisProbe.PruefAuftrag[i].Art > 0) then
//              begin
//                mDatenCheckData := TDatenCheckData.Create;
//                mDatenCheckData.fPI := mProbe.GetPI;
//                mDatenCheckData.ULfd := i;
//
//                mIndex := mProbe.PruefsatzListe.Find(mProbe.GetPI, i);
//                if (mIndex < 0) then
//                begin
//                  mDatenCheckData.InfoText.Add(Format('Prüfsatz -> ulfd %d nicht gefunden!',[i]));
//                  fDataList.Add(mDatenCheckData);
//                  continue;
//                end;

//                mLadisPruefsatz := TPruefSatz(mProbe.PruefsatzListe[mIndex]).LadisPruefsatz;
//                mDatenCheckData.PruefauftragAnalyseNr := mLadisPruefsatz.Analyseart;
//                mDatenCheckData.PruefauftragPaNr := mLadisPruefsatz.PaNr;
//                mDatenCheckData.PruefauftragPbDat := mLadisPruefsatz.PbDat;
//                mDatenCheckData.PruefauftragPbLfd := mLadisPruefsatz.PbLfd;
//
//                mDatenCheckData.PruefauftragAnalyseNr := mProbe.LadisProbe.PruefAuftrag[i].Art;
//                mDatenCheckData.PruefauftragPaNr := mProbe.LadisProbe.PruefAuftrag[i].PaNr;
//                mDatenCheckData.PruefauftragPbDat := mProbe.LadisProbe.PruefAuftrag[i].PbDat;
//                mDatenCheckData.PruefauftragPbLfd := mProbe.LadisProbe.PruefAuftrag[i].PBLfd;
//
//                if(mLadisPruefsatz.PiDat <> mProbe.LadisProbe.PIDat)then
//                  mDatenCheckData.InfoText.Add(Format('PruefSatz.PiDat: %d --- Probe.PIDat: %d',[aPruefSatz.PiDat,aProbe.PIDat]));
//
//                if(mLadisPruefsatz.PiDat <> mProbe.LadisProbe.PIDat PiLfd <> aProbe.PILfd)then
//                  mDatenCheckData.InfoText.Add(Format('PruefSatz.PiLfd: %d --- Probe.PILfd: %d',[aPruefSatz.PiLfd,aProbe.PILfd]));

//  if(aLfdNr > MaxPruefAuftrag)then
//  begin
//    aFehlerInfo.Add('LfdNr > MaxPruefAuftrag');
//    exit;
//  end;
//
//  if(aPruefSatz.PbDat <> aProbe.PruefAuftrag[aLfdNr].PBDat)then
//    aFehlerInfo.Add(Format('PruefSatz.PbDat: %d --- Probe.PruefAuftrag[%d].PBDat: %d',[aPruefSatz.PbDat,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PBDat]));
//
//  if(aPruefSatz.PbLfd <> aProbe.PruefAuftrag[aLfdNr].PbLfd)then
//    aFehlerInfo.Add(Format('PruefSatz.PbLfd: %d --- Probe.PruefAuftrag[%d].PbLfd: %d',[aPruefSatz.PbLfd,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PbLfd]));
//
//  if(aPruefSatz.PaNr <> aProbe.PruefAuftrag[aLfdNr].PaNr)then
//    aFehlerInfo.Add(Format('PruefSatz.PaNr: %d --- Probe.PruefAuftrag[%d].PaNr: %d',[aPruefSatz.PaNr,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PaNr]));
//
//  if(aPruefSatz.Analyseart <> aProbe.PruefAuftrag[aLfdNr].Art )then
//    aFehlerInfo.Add(Format('PruefSatz.Analyseart: %d --- Probe.PruefAuftrag[%d].Art: %d',[aPruefSatz.Analyseart,aLfdnr,aProbe.PruefAuftrag[aLfdNr].Art]));
//
//  result := aFehlerInfo.Count = 0;
//              end;//if
//            end; //for
//          end;//if
//        end; //for
//      end;//fi
//      mDatum := IncDay(mDatum);
//    end;//while
//
//    if (mKomplettInfo.Count > 0) then
//      mKomplettInfo.SaveToFile('CheckDaten.txt');
//  finally
//    mInfoWin.Close;
//    mInfo.Free;
//    mKomplettInfo.Free;
//    mProbe.Free;
//  end;
end;

function TDatenCheck.PasstPruefsatzZuPruefauftrag(aPruefSatz: PruefType; aProbe : ProbenType; aLfdNr : integer; aFehlerInfo : TStrings): Boolean;
begin
  aFehlerInfo.Clear;
  if(aPruefSatz.PiDat <> aProbe.PIDat)then
  begin
    aFehlerInfo.Add(Format('PruefSatz.PiDat: %d --- Probe.PIDat: %d',[aPruefSatz.PiDat,aProbe.PIDat]));
  end;

  if(aPruefSatz.PiLfd <> aProbe.PILfd)then
    aFehlerInfo.Add(Format('PruefSatz.PiLfd: %d --- Probe.PILfd: %d',[aPruefSatz.PiLfd,aProbe.PILfd]));

  if(aLfdNr > MaxPruefAuftrag)then
  begin
    aFehlerInfo.Add('LfdNr > MaxPruefAuftrag');
    exit;
  end;

  if(aPruefSatz.PbDat <> aProbe.PruefAuftrag[aLfdNr].PBDat)then
    aFehlerInfo.Add(Format('PruefSatz.PbDat: %d --- Probe.PruefAuftrag[%d].PBDat: %d',[aPruefSatz.PbDat,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PBDat]));

  if(aPruefSatz.PbLfd <> aProbe.PruefAuftrag[aLfdNr].PbLfd)then
    aFehlerInfo.Add(Format('PruefSatz.PbLfd: %d --- Probe.PruefAuftrag[%d].PbLfd: %d',[aPruefSatz.PbLfd,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PbLfd]));

  if(aPruefSatz.PaNr <> aProbe.PruefAuftrag[aLfdNr].PaNr)then
    aFehlerInfo.Add(Format('PruefSatz.PaNr: %d --- Probe.PruefAuftrag[%d].PaNr: %d',[aPruefSatz.PaNr,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PaNr]));

  if(aPruefSatz.Analyseart <> aProbe.PruefAuftrag[aLfdNr].Art )then
    aFehlerInfo.Add(Format('PruefSatz.Analyseart: %d --- Probe.PruefAuftrag[%d].Art: %d',[aPruefSatz.Analyseart,aLfdnr,aProbe.PruefAuftrag[aLfdNr].Art]));

  result := aFehlerInfo.Count = 0;
end;

function TDatenCheck.Pruefen(aPruefSatz: PruefType; aProbe: ProbenType; aLfdNr: integer): Boolean;
begin
//  aFehlerInfo.Clear;
//  if(aPruefSatz.PiDat <> aProbe.PIDat)then
//  begin
//    aFehlerInfo.Add(Format('PruefSatz.PiDat: %d --- Probe.PIDat: %d',[aPruefSatz.PiDat,aProbe.PIDat]));
//  end;
//
//  if(aPruefSatz.PiLfd <> aProbe.PILfd)then
//    aFehlerInfo.Add(Format('PruefSatz.PiLfd: %d --- Probe.PILfd: %d',[aPruefSatz.PiLfd,aProbe.PILfd]));
//
//  if(aLfdNr > MaxPruefAuftrag)then
//  begin
//    aFehlerInfo.Add('LfdNr > MaxPruefAuftrag');
//    exit;
//  end;
//
//  if(aPruefSatz.PbDat <> aProbe.PruefAuftrag[aLfdNr].PBDat)then
//    aFehlerInfo.Add(Format('PruefSatz.PbDat: %d --- Probe.PruefAuftrag[%d].PBDat: %d',[aPruefSatz.PbDat,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PBDat]));
//
//  if(aPruefSatz.PbLfd <> aProbe.PruefAuftrag[aLfdNr].PbLfd)then
//    aFehlerInfo.Add(Format('PruefSatz.PbLfd: %d --- Probe.PruefAuftrag[%d].PbLfd: %d',[aPruefSatz.PbLfd,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PbLfd]));
//
//  if(aPruefSatz.PaNr <> aProbe.PruefAuftrag[aLfdNr].PaNr)then
//    aFehlerInfo.Add(Format('PruefSatz.PaNr: %d --- Probe.PruefAuftrag[%d].PaNr: %d',[aPruefSatz.PaNr,aLfdnr,aProbe.PruefAuftrag[aLfdNr].PaNr]));
//
//  if(aPruefSatz.Analyseart <> aProbe.PruefAuftrag[aLfdNr].Art )then
//    aFehlerInfo.Add(Format('PruefSatz.Analyseart: %d --- Probe.PruefAuftrag[%d].Art: %d',[aPruefSatz.Analyseart,aLfdnr,aProbe.PruefAuftrag[aLfdNr].Art]));
//
//  result := aFehlerInfo.Count = 0;
end;

class procedure TDatenCheck.StaticCheckDaten(aMonateZurueck: Integer);
var
  mDatenCheck : TDatenCheck;
begin
  mDatenCheck := TDatenCheck.Create;
  try
    mDatenCheck.CheckDaten(aMonateZurueck);
  finally
    mDatenCheck.Free;
  end;
end;

{
************************************************************************************************************************************************************************************************************************************************* TDatenCheckData **************************************************************************************************************************************************************************************************************************************************
}
constructor TDatenCheckData.Create;
begin
  inherited Create;
  fInfoText := TStringlistEx.Create();
end;

destructor TDatenCheckData.Destroy;
begin
  FreeAndNil(fInfoText);
  inherited Destroy;
end;



end.
