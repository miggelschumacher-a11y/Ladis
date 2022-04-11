unit uProbeManager;

interface

uses uLadisDB, uProbe, JvDataSource, uPruefsatz, uKunde, uAnalyse, Classes,
     uFehlerForm ;

type
  TProbeManager = class(TInterfacedObject)
  private
    fLadisDB: TLadisDB;
    fProbenListe: TProbenListe;
    fPruefsatzListe: TPruefsatzListe;
    fKundenListe: TKundenListe;
    fAnalysenListe: TAnalysenListe;
    fMsgWin: THandle;
    fAbbruch: Boolean;
    fFehlerForm: TFehlerForm;
    procedure SetAbbruch(Value: Boolean);
    procedure PruefsatzToMemTable(aPruefsatz: TPruefsatz; aRefToProbe: Integer = 0);
  public
    constructor Create;
    destructor Destroy; override;
    procedure LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
    procedure LadePruef(aVonDatum, aBisDatum: TDateTime; aNurLaufende: Boolean; aAbbruchFn: TNotifyEvent);
    procedure SortPruefDataset(const aIndexFieldName: string);
    procedure DoAbbruch(aObject: TObject);
    procedure PBtoPortal;
    procedure AllePruefDatenLoeschen;
    procedure LadeEinenPruefauftrag(const aPI: string; aUlfd: Integer);
    procedure LadeEineProbe(const aPI: string);
    property LadisDB: TLadisDB read fLadisDB;
    property ProbenListe: TProbenListe read fProbenListe;
    property PruefsatzListe: TPruefsatzListe read fPruefsatzListe;
    property KundenListe: TKundenListe read fKundenListe;
    property AnalysenListe: TAnalysenListe read fAnalysenListe;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property Abbruch: Boolean read fAbbruch write SetAbbruch;
    property FehlerForm: TFehlerForm read fFehlerForm;
  end;

implementation

uses Forms, Windows, SysUtils, JclStrings, Typen, uNummernliste, Sonstig, Calls,
  uConvertDatum, DateUtils, uInfoTextManager, Math;

{
  ************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
}
{
************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TProbeManager.Create;
begin
  inherited Create;
  fLadisDB := TLadisDB.Create(nil);
  fProbenListe := TProbenListe.Create();
  fPruefsatzListe := TPruefsatzListe.Create();
  fKundenListe := TKundenListe.Create();
  fAnalysenListe := TAnalysenListe.Create();
end;

destructor TProbeManager.Destroy;
begin
  FreeAndNil(fAnalysenListe);
  FreeAndNil(fKundenListe);
  FreeAndNil(fPruefsatzListe);
  FreeAndNil(fProbenListe);
  FreeAndNil(fLadisDB);
  inherited Destroy;
end;

procedure TProbeManager.AllePruefDatenLoeschen;
begin
  LadisDB.mtPruef.EmptyDataSet;
  LadisDB.mtPruef.Filtered := false;
  LadisDB.mtPruef.Filter := '';
end;

procedure TProbeManager.DoAbbruch(aObject: TObject);
begin
  if LadisJaNein('Abbrechen?')
  then Abbruch := true;
end;

procedure TProbeManager.LadeEinenPruefauftrag(const aPI: string; aUlfd: Integer);
begin
  if not ProbenListe.AddEineProbe(aPI)
  then begin
    SendMessage(MsgWin, cOnProbeNichtGefunden, Integer(PChar(aPI)), 0);
    exit;
  end;

  if not PruefsatzListe.AddEinenPruefauftrag(aPI, aUlfd)
  then begin
    SendMessage(MsgWin, cOnPruefauftragNichtGefunden, Integer(PChar(aPI)), 0);
    exit;
  end;


end;

procedure TProbeManager.LadeEineProbe(const aPI: string);
begin
  if ProbenListe.AddEineProbe(aPI)
  then begin

  end
  else SendMessage(MsgWin, cOnProbeNichtGefunden, Integer(PChar(aPI)), 0);
end;

procedure TProbeManager.LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
var
  mPIStr: string;
  I: Integer;
  mLadisProbe: ProbenType;
  mMonatJahrListe: TNummernListe;
begin
  ProbenListe.Clear;
  mMonatJahrListe := TNummernListe.Create;
  LadisDB.mtProbe.DisableControls;
  LadisDB.mtProbe.ReadOnly := False;
  try
    for I := 1 to 12 do
    begin
      mPIStr := Copy(IntToStr(aJahr), 3, 2);
      mPIStr := mPIStr + JclStrings.StrPadLeft(IntToStr(I), 2, '0');
      mPIStr := mPIStr + '010001';
      FillChar(mLadisProbe, SizeOf(mLadisProbe), 0);
      mLadisProbe.PIDat := TProbe.StaticExtractPiDat(mPIStr);
      mMonatJahrListe.Add(GetMJausDat(mLadisProbe.PIDat));
    end; // for

    if (mMonatJahrListe.Count > 0) then
    begin
      ProbenListe.FuelleAusArchiv(mMonatJahrListe);

      for I := 0 to ProbenListe.Count - 1 do
        LadisDB.IU_Probe(ProbenListe[I]);
    end;
    aDatasource.Dataset := LadisDB.mtProbe;
    LadisDB.mtProbe.ReadOnly := true;
    LadisDB.mtProbe.EnableControls;
  finally
    mMonatJahrListe.Free;
  end;

  // class function StaticExtractPiJahr(const aPI: string): Integer; static;
  // class function StaticExtractPiLfd(const aPI: string): Integer; static;
  // class function StaticExtractPiMonat(const aPI: string): Integer; static;

end;

procedure TProbeManager.LadePruef(aVonDatum, aBisDatum: TDateTime; aNurLaufende: Boolean; aAbbruchFn: TNotifyEvent);
var
  i : integer;
  mPtrProbe: TProbe;
  mLadisProbe: ProbenType;
  mPrtKunde : TKunde;
  mPtrAnalyse: TAnalyse;
  mAnalysenName: string;
  mKundeNr: integer;
  mFirma : string;
  mCmpJahr: Integer;
  mProgressbarData: TProgressbarHelper;
  mModuloWert : integer;
begin
  Abbruch := false;
  PruefsatzListe.Abbruch := false;
  PruefsatzListe.onAbbruch := aAbbruchFn;
  PruefsatzListe.NurLaufende := aNurLaufende;
  ProbenListe.Abbruch := false;
  ProbenListe.onAbbruch := aAbbruchFn;
  ProbenListe.NurLaufende := aNurLaufende;

  ProbenListe.Clear;
  ProbenListe.FuelleAusLadis(aVonDatum,aBisDatum);

  if Abbruch
  then exit;

  if(ProbenListe.Count = 0)
  then begin
    LadisMessage('Keine Proben gefunden');
    exit;
  end;

  PruefsatzListe.Clear;
  PruefsatzListe.FuelleAusLadis(aVonDatum,aBisDatum);

  if Abbruch
  then exit;

  if(PruefsatzListe.Count = 0)
  then begin
    LadisMessage('Keine Prüfaufträge gefunden');
    exit;
  end;

  KundenListe.Clear;
  KundenListe.FuelleAusLadis;
  AnalysenListe.Clear;
  AnalysenListe.FuelleAusLadis;

  mProgressbarData:= TProgressbarHelper.Create(Integer(self), aAbbruchFn);
  try
    mProgressbarData.Info := 'Lade Prüf-Aufträge';
    mProgressbarData.UntenText := '';
    mProgressbarData.Max := PruefsatzListe.count;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarData));

    LadisDB.mtPruef.LogChanges := false;
    LadisDB.mtPruef.DisableControls;
    AnalysenListe.Sort(TAnalysenListe.TSortAnalyseNr.Create);
    ProbenListe.Sort(TProbenListe.TSortPi.Create);
    KundenListe.Sort(TKundenListe.TSortKundeNr.Create);
    mModuloWert := Max(1, (PruefsatzListe.count-1) div 100);
    mProgressbarData.StepCount := mModuloWert;

    for I := 0 to PruefsatzListe.count-1
    do begin
      if Abbruch
      then exit;

      mProgressbarData.UntenText := Format('%d/%d',[i+1,PruefsatzListe.count]);

      mKundeNr := 0;
      mFirma := '';
      mAnalysenName := '';

      mPtrAnalyse := AnalysenListe.FindByAnalyseNr(PruefsatzListe[i].LadisPruefsatz.Analyseart, true);
      if Assigned(mPtrAnalyse)
      then mAnalysenName := Strip(mPtrAnalyse.LadisAnalyse.Oberbegriff);
//
      if(ProbenListe.FindFirst(PruefsatzListe[i].GetPI,mPtrProbe, true))
      then begin
        mLadisProbe := mPtrProbe.LadisProbe;
        mPrtKunde := KundenListe.FindByKundeNr(GetKuNrFuerAuftrag(PruefsatzListe[i].LadisPruefsatz.ULfd, mLadisProbe), true);
        if Assigned(mPrtKunde)
        then begin
          mFirma := Strip(mPrtKunde.LadisKunde.Firma);
          mKundeNr := mPrtKunde.LadisKunde.Nummer;
        end;
      end;

      LadisDB.IU_Pruef(PruefsatzListe[i],
                       0, // Keine Referenz zu mtProbe
                       mKundeNr,
                       mFirma,
                       mAnalysenName);


      if(i mod mModuloWert = 0)
      then begin
        PostMessage(MsgWin,cOnPruefsatzInMemTable,0,0);
        Application.ProcessMessages;
        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));
      end; //if
    end; //for
    LadisDB.mtPruef.LogChanges := true;
    LadisDB.mtPruef.First;
    LadisDB.mtPruef.EnableControls;
  finally
    mProgressbarData.Info := '';
    mProgressbarData.UntenText := '';
    PostMessage(MsgWin,cOnPruefsatzInMemTable,Integer(TProgressbarAction.pbaEnd),0);
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarData));
    Application.ProcessMessages;
    mProgressbarData.Free;
  end;
end;

procedure TProbeManager.PBtoPortal;
var
  mAltIndex: integer;
  mSuchIndex: integer;
  mPtrPruefSatz: TPruefsatz;
begin
  LadisDB.mtPruef.DisableControls;
  try
    PruefsatzListe.Sort(TPruefsatzListe.TSortUlfd.Create);
    mAltIndex := LadisDB.mtPruefID.AsInteger;
    LadisDB.mtPruef.First;
    while not LadisDB.mtPruef.Eof
    do begin
      if(LadisDB.mtPruefOk.AsInteger = 1)
      then begin
        mSuchIndex := PruefsatzListe.Find(LadisDB.mtPruefPI.AsString,
                                          LadisDB.mtPruefULfd.AsInteger,
                                          true // Ist sortiert
                                          );
        if(mSuchIndex > -1)
        then begin
          mPtrPruefSatz := PruefsatzListe[mSuchIndex];
          LogExportPB2Web(mPtrPruefSatz.LadisPruefsatz,
                          LadisDB.mtPruefKundeNummer.AsInteger);
        end;//if
      end;
      LadisDB.mtPruef.Next;
    end;//while
    LadisDB.mtPruef.Locate('ID',mAltIndex,[]);
  finally
    LadisDB.mtPruef.EnableControls;
  end;
end;

procedure TProbeManager.PruefsatzToMemTable(aPruefsatz: TPruefsatz; aRefToProbe: Integer = 0);
var
  mKundeNr: Integer;
  mFirma: string;
  mAnalysenName: string;
  mPtrAnalyse: TAnalyse;
  mLadisProbe: ProbenType;
  mPtrProbe: TProbe;
  mPrtKunde: TKunde;
begin
  mKundeNr := 0;
  mFirma := '';
  mAnalysenName := '';

  mPtrAnalyse := AnalysenListe.FindByAnalyseNr(aPruefsatz.LadisPruefsatz.Analyseart, true);
  if Assigned(mPtrAnalyse)
  then mAnalysenName := Strip(mPtrAnalyse.LadisAnalyse.Oberbegriff);
  //
  if(ProbenListe.FindFirst(aPruefsatz.GetPI,mPtrProbe, true))
  then begin
    mLadisProbe := mPtrProbe.LadisProbe;
    mPrtKunde := KundenListe.FindByKundeNr(GetKuNrFuerAuftrag(aPruefsatz.LadisPruefsatz.ULfd, mLadisProbe), true);
    if Assigned(mPrtKunde)
    then begin
      mFirma := Strip(mPrtKunde.LadisKunde.Firma);
      mKundeNr := mPrtKunde.LadisKunde.Nummer;
    end;
  end;

  LadisDB.IU_Pruef(aPruefsatz,
                   aRefToProbe,
                   mKundeNr,
                   mFirma,
                   mAnalysenName);
end;

procedure TProbeManager.SetAbbruch(Value: Boolean);
begin
  fAbbruch := Value;
  ProbenListe.Abbruch := Value;
  PruefsatzListe.Abbruch := Value;
end;

procedure TProbeManager.SortPruefDataset(const aIndexFieldName: string);
begin
  LadisDB.mtPruef.IndexFieldNames := aIndexFieldName;
end;


end.
