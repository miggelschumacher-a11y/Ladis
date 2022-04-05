unit uProbeManager;

interface

uses uLadisDB, uProbe, JvDataSource, uPruefsatz, uKunde, uAnalyse;

type
  TProbeManager = class(TInterfacedObject)
  private
    fLadisDB: TLadisDB;
    fProbenListe: TProbenListe;
    fPruefsatzListe: TPruefsatzListe;
    fKundenListe: TKundenListe;
    fAnalysenListe: TAnalysenListe;
    fMsgWin: THandle;
  public
    constructor Create;
    destructor Destroy; override;
    procedure LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
    procedure LadePruef(aJahr: Integer);
    procedure SortPruefDataset(const aIndexFieldName: string);
    property LadisDB: TLadisDB read fLadisDB;
    property ProbenListe: TProbenListe read fProbenListe;
    property PruefsatzListe: TPruefsatzListe read fPruefsatzListe;
    property KundenListe: TKundenListe read fKundenListe;
    property AnalysenListe: TAnalysenListe read fAnalysenListe;
    property MsgWin: THandle read fMsgWin write fMsgWin;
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

procedure TProbeManager.LadePruef(aJahr: Integer);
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
  mMessageComp : integer;
begin
  KundenListe.Clear;
  KundenListe.FuelleAusLadis;
  AnalysenListe.Clear;
  AnalysenListe.FuelleAusLadis;
  ProbenListe.Clear;
  ProbenListe.Fuelle(aJahr);
  PruefsatzListe.Clear;
  PruefsatzListe.LadisLoad(aJahr);

  mProgressbarData:= TProgressbarHelper.Create(Integer(self));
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
    mMessageComp := Max(1, (PruefsatzListe.count-1) div 100);

    for I := 0 to PruefsatzListe.count-1
    do begin
      mProgressbarData.UntenText := Format('%d/%d',[i+1,PruefsatzListe.count]);
      SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));

      mCmpJahr := TProbe.StaticExtractPiJahr(PruefsatzListe[i].GetPI);
      if(   (aJahr > 0)
         and(TProbe.StaticExtractPiJahr(PruefsatzListe[i].GetPI) <> aJahr - 2000)
         )
      then Continue;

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

      if(i mod mMessageComp = 0)
      then begin
        PostMessage(MsgWin,cOnPruefsatzInMemTable,0,0);
        Application.ProcessMessages;
      end; //if
    end; //for
    LadisDB.mtPruef.LogChanges := true;
    LadisDB.mtPruef.First;
    LadisDB.mtPruef.EnableControls;

    mProgressbarData.Info := '';
    mProgressbarData.UntenText := '';
    PostMessage(MsgWin,cOnPruefsatzInMemTable,Integer(TProgressbarAction.pbaEnd),0);
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarData));
    Application.ProcessMessages;
  finally
    mProgressbarData.Free;
  end;
end;

procedure TProbeManager.SortPruefDataset(const aIndexFieldName: string);
begin
  LadisDB.mtPruef.IndexFieldNames := aIndexFieldName;
end;


end.
