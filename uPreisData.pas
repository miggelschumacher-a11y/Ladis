unit uPreisData;

interface

uses
  System.SysUtils, System.Classes, Data.DB, JvMemoryDataset, uPreisManager, uStringListEx,
  uModulPreis, uPaket, uFixParaPreis, Typen, uInfoTextManager;

type
  TPreisData = class(TDataModule)
    mtAnalysePreis: TJvMemoryData;
    mtAnalysePreisAktivPreisKat2: TBooleanField;
    mtAnalysePreisAktivSonderPreis: TBooleanField;
    mtAnalysePreisAktivVkPreis: TBooleanField;
    mtAnalysePreisAnalyseBez: TStringField;
    mtAnalysePreisAnalyseNr: TIntegerField;
    mtAnalysePreisNeuPreisKat2: TFloatField;
    mtAnalysePreisNeuSonderPreis: TFloatField;
    mtAnalysePreisNeuVkPreis: TFloatField;
    mtAnalysePreisPreisKat2: TFloatField;
    mtAnalysePreisSonderpreis: TFloatField;
    mtAnalysePreisVkPreis: TFloatField;
    mtFixParaPreis: TJvMemoryData;
    mtFixParaPreisAktivVkPreis: TBooleanField;
    mtFixParaPreisListenNr: TIntegerField;
    mtFixParaPreisNeuVkPreis: TFloatField;
    mtFixParaPreisParaFixBez: TStringField;
    mtFixParaPreisParaFixGruppe: TStringField;
    mtFixParaPreisSatzNr: TIntegerField;
    mtFixParaPreisVkPreis: TFloatField;
    mtPaketPreis: TJvMemoryData;
    mtPaketPreisAktivPreisKat2: TBooleanField;
    mtPaketPreisAktivSonderPreis: TBooleanField;
    mtPaketPreisAktivVkPreis: TBooleanField;
    mtPaketPreisNeuPreisKat2: TFloatField;
    mtPaketPreisNeusonderPreis: TFloatField;
    mtPaketPreisNeuVkPreis: TFloatField;
    mtPaketPreisPaketBez: TStringField;
    mtPaketPreisPaketNr: TIntegerField;
    mtPaketPreisPreisKat2: TFloatField;
    mtPaketPreisSonderPreis: TFloatField;
    mtPaketPreisVkPreis: TFloatField;
    mtAnalysePreisPreisKat3: TFloatField;
    mtPaketPreisPreisKat3: TFloatField;
    mtAnalysePreisNeuPreisKat3: TFloatField;
    mtPaketPreisNeuPreisKat3: TFloatField;
    mtFixParaPreisVkPreis2: TFloatField;
    mtFixParaPreisNeuVkPreis2: TFloatField;
    mtFixParaPreisAktivVkPreis2: TBooleanField;
    mtPaketPreisAktivPreisKat4: TBooleanField;
    mtAnalysePreisAktivPreisKat4: TBooleanField;
    procedure mtAnalysePreisNewRecord(DataSet: TDataSet);
    procedure mtFixParaPreisNewRecord(DataSet: TDataSet);
  private
    fPreisManager: TPreisManager;
    fProgressbarHelper: TProgressbarHelper;
    procedure FuelleAnalysenPreisListe(aDatasource: TDataSource);
    procedure FuelleFixParaPreisListe(aDatasource: TDataSource);
    procedure FuellePaketPreisListe(aDatasource: TDataSource);
    function GetPreisOrdnerDASI: string;
    procedure SetAenderStatus(aStatus: Boolean; const aFieldName: string; aDataset: TDataset);
  public
    constructor Create(aOwner: TComponent); reintroduce;
    destructor Destroy; override;
    function PreisBerechnen(aAlterPreis, aFaktor: Double): Double;
    procedure AnalysenPreiseUebernehmen(aInfo: TStringlistEx);
    {{
    Erzeugt eine CSV-Datei der Preise und gibt den Dateinamen zurueck.
    }
    function ErzeugeDASI(const aDateiname: string = ''): string;
    procedure FixParaPreiseUebernehmen(aInfo: TStringlistEx);
    procedure FuellePreisListen; overload;
    procedure FuellePreisListen(aAnalysePreisSrc, aPaketPreisSrc,aFixParaPreisSrc: TDataSource); overload;
    procedure PaketPreiseUebernehmen(aInfo: TStringlistEx);
    procedure PreiseBerechnen(aFaktor: Double; aDataset: TDataset);
    procedure PreiseUebernehmen(aInfo: TStringlistEx);
    procedure SetAlleStatusPreisKat2(aStatus: Boolean; aDataset: TDataset);
    procedure SetAlleStatusPreisKat4(aStatus: Boolean; aDataset: TDataset);
    procedure SetAlleStatusSonderPreis(aStatus: Boolean; aDataset: TDataset);
    procedure SetAlleStatusVkPreis(aStatus: Boolean; aDataset: TDataset);
    procedure SetAlleStatusVkPreis2(aStatus: Boolean; aDataset: TDataset);
    procedure SetzePreisAusDASI(const aCsvDateiname: string; aInfo: TStringlistEx);
    property PreisManager: TPreisManager read fPreisManager;
    property PreisOrdnerDASI: string read GetPreisOrdnerDASI;
  end;


implementation


uses uPreis, System.Generics.Collections, System.Generics.Defaults, Data.FmtBCD, Math,
     Windows, uAnalyse, Forms, uAnalysenPreis, uPaketPreis, uFixPara, uPreisListe;
{
**************************************************************************************************************************************************************************************************************************************************** TPreisData ****************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisData.Create(aOwner: TComponent);
begin
  inherited Create(aOwner);
  fPreisManager := TPreisManager.Create();
  fProgressbarHelper:= TProgressbarHelper.Create(Integer(Self));
end;

destructor TPreisData.Destroy;
begin
  FreeAndNil(fProgressbarHelper);
  FreeAndNil(fPreisManager);
  inherited Destroy;
end;

procedure TPreisData.AnalysenPreiseUebernehmen(aInfo: TStringlistEx);
var
  mBookmark : TBookmark;
  mAnalyse : TAnalyse;
  mLadisAnalyse : AnalyseType;
  mAnzUebernommen : integer;
begin
  mAnzUebernommen := 0;
  mBookmark := mtAnalysePreis.GetBookmark;
  mtAnalysePreis.DisableControls;
  fProgressbarHelper.Info := 'Analysen-Preise in Ladis eintragen';
  fProgressbarHelper.Max := mtAnalysePreis.RecordCount;
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarHelper));
  try
    mtAnalysePreis.First;
    while (not mtAnalysePreis.Eof) do begin
      if((mtAnalysePreis.FieldByName('AktivVkPreis').AsBoolean)
      or (mtAnalysePreis.FieldByName('AktivPreisKat2').AsBoolean)
      or (mtAnalysePreis.FieldByName('AktivPreisKat4').AsBoolean)
      or (mtAnalysePreis.FieldByName('AktivSonderPreis').AsBoolean))then begin
        mAnalyse := fPreisManager.AnalysenListe.FindByAnalyseNr(mtAnalysePreis.FieldByName('AnalyseNr').AsInteger);
        if Assigned(mAnalyse)then begin
          mLadisAnalyse := mAnalyse.LadisAnalyse;

          if(mtAnalysePreis.FieldByName('AktivPreisKat4').AsBoolean)then begin
            // MS: 17.12.2020
            mLadisAnalyse.VkPreis[Integer(TPreisKategorie02.pkago02PreisKat4)] := mtAnalysePreis.FieldByName('NeuPreisKat4').AsFloat;
            Inc(mAnzUebernommen);
          end;

          if(mtAnalysePreis.FieldByName('AktivVkPreis').AsBoolean)then begin
            mLadisAnalyse.VkPreis[Integer(TPreisKategorie02.pkago02VkPreis)] := mtAnalysePreis.FieldByName('NeuVkPreis').AsFloat;
            Inc(mAnzUebernommen);
          end;

          if(mtAnalysePreis.FieldByName('AktivPreisKat2').AsBoolean)then begin
            mLadisAnalyse.VkPreis[Integer(TPreisKategorie02.pkago02PreisKat2)] := mtAnalysePreis.FieldByName('NeuPreisKat2').AsFloat;
            Inc(mAnzUebernommen);
          end;

          if(mtAnalysePreis.FieldByName('AktivSonderPreis').AsBoolean)then begin
            mLadisAnalyse.VkPreis[Integer(TPreisKategorie02.pkago02SonderPreis)] := mtAnalysePreis.FieldByName('NeuSonderPreis').AsFloat;
            Inc(mAnzUebernommen);
          end;

          mAnalyse.LadisAnalyse := mLadisAnalyse;
          mAnalyse.SaveAnalyseArt;
          PostMessage(Application.MainFormHandle, cOnRefeshAnalyse, mtAnalysePreis.FieldByName('AnalyseNr').AsInteger, 0);
        end;//if
      end;//if

      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarHelper));
      mtAnalysePreis.Next;
    end;//while
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarHelper));

    if mtAnalysePreis.BookmarkValid(mBookmark)then
      mtAnalysePreis.GotoBookmark(mBookmark);
  finally
    mtAnalysePreis.EnableControls;
  end;//finally

  aInfo.Add(Format('Anzahl gespeicherter Analysen-Preise: %d', [mAnzUebernommen]));
end;

{{
Erzeugt eine CSV-Datei der Preise und gibt den Dateinamen zurueck.
}
function TPreisData.ErzeugeDASI(const aDateiname: string = ''): string;
begin
  result := fPreisManager.ErzeugeDASI(aDateiname);
end;

procedure TPreisData.FixParaPreiseUebernehmen(aInfo: TStringlistEx);
var
  mBookmark : TBookmark;
  mFixPara : TFixPara;
  mLadisParaFix : ParaFixType;
  mAnzUebernommen : integer;
begin
  fProgressbarHelper.Info := 'Fixpara-Preise in Ladis eintragen';
  fProgressbarHelper.Max := mtFixParaPreis.RecordCount;
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarHelper));
  mAnzUebernommen := 0;
  mBookmark := mtAnalysePreis.GetBookmark;
  mtFixParaPreis.DisableControls;
  try
    fPreisManager.FixParaManager.FixParaList.SortByListNr;
    mtFixParaPreis.First;
    while (not mtFixParaPreis.Eof)
    do begin
      if(mtFixParaPreis.FieldByName('AktivVkPreis').AsBoolean)
      or(mtFixParaPreis.FieldByName('AktivVkPreis2').AsBoolean) then begin
        mFixPara := fPreisManager.FixParaManager.FixParaList.FindByFixListAndSatzNr(mtFixParaPreis.FieldByName('ListenNr').AsInteger,
                                                                                    mtFixParaPreis.FieldByName('SatzNr').AsInteger,
                                                                                    true // Ist sortiert
                                                                                    ) as TFixPara;
        if Assigned(mFixPara)then begin
          mLadisParaFix := mFixPara.LadisParaFix;

        if (mtFixParaPreis.FieldByName('AktivVkPreis2').AsBoolean) then begin
          // MS: 17.12.2020
          mLadisParaFix.Preis2 := Round(mtFixParaPreis.FieldByName('NeuVkPreis2').AsFloat * 100);
          Inc(mAnzUebernommen);
        end;

        if(mtFixParaPreis.FieldByName('AktivVkPreis').AsBoolean)then begin
          mLadisParaFix.Preis := Round(mtFixParaPreis.FieldByName('NeuVkPreis').AsFloat * 100);
          Inc(mAnzUebernommen);
        end;

        mFixPara.LadisParaFix := mLadisParaFix;
        mFixPara.SaveParaFix;

        PostMessage(Application.MainFormHandle,
                    cOnRefeshFixPara,
                    mtFixParaPreis.FieldByName('ListenNr').AsInteger,
                    mtFixParaPreis.FieldByName('SatzNr').AsInteger);
        end;//if
      end;//if
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarHelper));
      mtFixParaPreis.Next;
    end;//while
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarHelper));

    if mtFixParaPreis.BookmarkValid(mBookmark)then
      mtFixParaPreis.GotoBookmark(mBookmark);
  finally
    mtFixParaPreis.EnableControls;
  end;//finally

  aInfo.Add(Format('Anzahl gespeicherter Fest-Parameter-Preise: %d', [mAnzUebernommen]));
end;

procedure TPreisData.FuelleAnalysenPreisListe(aDatasource: TDataSource);
var
  I: Integer;
  mAnalysenPreis : TAnalysenPreis;
  mAnalysenPreisListe : TList<IModulPreis>;
begin
  mtAnalysePreis.Close;
  mtAnalysePreis.Open;
  aDatasource.DataSet := mtAnalysePreis;
  mAnalysenPreisListe := TList<IModulPreis>.Create;
  mtAnalysePreis.DisableControls;
  try
    fPreisManager.GetAnalysenPreise(mAnalysenPreisListe);
    for I := 0 to mAnalysenPreisListe.Count-1 do
    begin
      mAnalysenPreis := TAnalysenPreis(mAnalysenPreisListe[i]);
      mtAnalysePreis.Insert;
      mtAnalysePreis['AnalyseNr'] := mAnalysenPreis.AnalyseNr;
      mtAnalysePreis['AnalyseBez'] := mAnalysenPreis.AnalysenBezeichnung;
      mtAnalysePreis['VkPreis'] := mAnalysenPreis.VkPreis.Preis;
      mtAnalysePreis['SonderPreis'] := mAnalysenPreis.SonderPreis.Preis;
      mtAnalysePreis['PreisKat2'] := mAnalysenPreis.PreisKat2.Preis;
      mtAnalysePreis['PreisKat4'] := mAnalysenPreis.PreisKat4.Preis;
      mtAnalysePreis.Post;
    end;
    mtAnalysePreis.SortOnFields('AnalyseBez');
    mtAnalysePreis.First;
  finally
    FreeAndNil(mAnalysenPreisListe);
    mtAnalysePreis.EnableControls;
  end;
end;

procedure TPreisData.FuelleFixParaPreisListe(aDatasource: TDataSource);
var
  I: Integer;
  mTempPreis : IPreis;
  mFixParaPreis : TFixParaPreis;
  mParaFixPreisListe : TFixParaPreisListe;
  mParaFixGruppe : string;
begin
  mtFixParaPreis.Close;
  mtFixParaPreis.Open;
  aDatasource.DataSet := mtFixParaPreis;
  mParaFixPreisListe := TFixParaPreisListe.Create;
  mtFixParaPreis.DisableControls;
  try
    fPreisManager.GetFixParaPreise(mParaFixPreisListe);
    mParaFixPreisListe.Sort(TFixParaPreisListe.TSortByListNr.Create);
    for I := 0 to mParaFixPreisListe.Count-1 do
    begin
      mFixParaPreis:= TFixParaPreis(mParaFixPreisListe[i]);

      if (mFixParaPreis.LadisSatzNr = 0)then begin
        mParaFixGruppe := mFixParaPreis.Bezeichnung;
        continue;
      end;

      mtFixParaPreis.Insert;
      mtFixParaPreis['ListenNr'] := mFixParaPreis.ListNr;
      mtFixParaPreis['ParaFixBez'] := mFixParaPreis.Bezeichnung;
      mtFixParaPreis['VkPreis'] := mFixParaPreis.Preis;
      mtFixParaPreis['VkPreis2'] := mFixParaPreis.Preis2;
      mtFixParaPreis['ParaFixGruppe'] := mParaFixGruppe;
      mtFixParaPreis['SatzNr'] := mFixParaPreis.LadisSatzNr;
      mtFixParaPreis.Post;
    end;

    mtFixParaPreis.SortOnFields('ParaFixGruppe');
    mtFixParaPreis.First;
  finally
    FreeAndNil(mParaFixPreisListe);
    mtFixParaPreis.EnableControls;
  end;
end;

procedure TPreisData.FuellePaketPreisListe(aDatasource: TDataSource);
var
  I: Integer;
  mPaketPreis : TPaketPreis;
  mPaketPreisListe : TList<IModulPreis>;
begin
  mtPaketPreis.Close;
  mtPaketPreis.Open;
  aDatasource.DataSet := mtPaketPreis;
  mPaketPreisListe := TList<IModulPreis>.Create;
  mtPaketPreis.DisableControls;
  try
    fPreisManager.GetPaketPreise(mPaketPreisListe);
    for I := 0 to mPaketPreisListe.Count-1 do
    begin
      mPaketPreis := TPaketPreis(mPaketPreisListe[i]);
      mtPaketPreis.Insert;
      mtPaketPreis['PaketNr'] := mPaketPreis.PaketNr;
      mtPaketPreis['PaketBez'] := mPaketPreis.PaketBezeichnung;
      mtPaketPreis['VkPreis'] := mPaketPreis.VkPreis.Preis;
      mtPaketPreis['SonderPreis'] := mPaketPreis.SonderPreis.Preis;
      mtPaketPreis['PreisKat2'] := mPaketPreis.PreisKat2.Preis;
      mtPaketPreis['PreisKat4'] := mPaketPreis.PreisKat4.Preis;
      mtPaketPreis.Post;
    end;
    mtPaketPreis.SortOnFields('PaketBez');
    mtPaketPreis.First;
  finally
    FreeAndNil(mPaketPreisListe);
    mtPaketPreis.EnableControls;
  end;
end;

procedure TPreisData.FuellePreisListen;
begin
  fPreisManager.FuellePreisListe;
end;

procedure TPreisData.FuellePreisListen(aAnalysePreisSrc, aPaketPreisSrc,aFixParaPreisSrc: TDataSource);
begin
  FuellePreisListen();
  FuelleAnalysenPreisListe(aAnalysePreisSrc);
  FuellePaketPreisListe(aPaketPreisSrc);
  FuelleFixParaPreisListe(aFixParaPreisSrc);
end;

function TPreisData.GetPreisOrdnerDASI: string;
begin
  result := fPreisManager.PreisOrdnerDASI;
end;

procedure TPreisData.mtAnalysePreisNewRecord(DataSet: TDataSet);
begin
  DataSet['AktivPreisKat2'] := true;
  DataSet['AktivPreisKat4'] := true;
  DataSet['AktivVkPreis'] := true;
  DataSet['AktivSonderPreis'] := true;
end;

procedure TPreisData.mtFixParaPreisNewRecord(DataSet: TDataSet);
begin
  Dataset['AktivVkPreis'] := true;
  Dataset['AktivVkPreis2'] := true;
end;

procedure TPreisData.PaketPreiseUebernehmen(aInfo: TStringlistEx);
var
  mBookmark : TBookmark;
  mPaket : TPaketEx;
  mLadisPaket : PaketType;
  mAnzUebernommen : integer;
begin
  mPaket := nil;
  fProgressbarHelper.Info := 'Paket-Preise in Ladis eintragen';
  fProgressbarHelper.Max := mtPaketPreis.RecordCount;
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarHelper));
  mAnzUebernommen := 0;
  mBookmark := mtAnalysePreis.GetBookmark;
  mtPaketPreis.DisableControls;
  try
    mtPaketPreis.First;
    while (not mtPaketPreis.Eof) do begin
      if(   (mtPaketPreis.FieldByName('AktivVkPreis').AsBoolean)
      or (mtPaketPreis.FieldByName('AktivPreisKat2').AsBoolean)
      or (mtPaketPreis.FieldByName('AktivPreisKat4').AsBoolean)
      or (mtPaketPreis.FieldByName('AktivSonderPreis').AsBoolean))
      then begin
        mPaket := fPreisManager.PaketList.FindByPaketNr(mtPaketPreis.FieldByName('PaketNr').AsInteger);
        if Assigned(mPaket)
        then begin
          mLadisPaket := mPaket.LadisPaket;

          if(mtPaketPreis.FieldByName('AktivPreisKat4').AsBoolean)then begin
            // MS: 17.12.2020
            mLadisPaket.VkPreis[Integer(TPreisKategorie02.pkago02PreisKat4)] := mtPaketPreis.FieldByName('NeuPreisKat4').AsFloat;
            Inc(mAnzUebernommen);
          end;

          if(mtPaketPreis.FieldByName('AktivVkPreis').AsBoolean)then begin
            mLadisPaket.VkPreis[Integer(TPreisKategorie02.pkago02VkPreis)] := mtPaketPreis.FieldByName('NeuVkPreis').AsFloat;
            Inc(mAnzUebernommen);
          end;

          if(mtPaketPreis.FieldByName('AktivPreisKat2').AsBoolean)then begin
            mLadisPaket.VkPreis[Integer(TPreisKategorie02.pkago02PreisKat2)] := mtPaketPreis.FieldByName('NeuPreisKat2').AsFloat;
            Inc(mAnzUebernommen);
          end;

          if(mtPaketPreis.FieldByName('AktivSonderPreis').AsBoolean)then begin
            mLadisPaket.VkPreis[Integer(TPreisKategorie02.pkago02SonderPreis)] := mtPaketPreis.FieldByName('NeuSonderPreis').AsFloat;
            Inc(mAnzUebernommen);
          end;

          mPaket.LadisPaket := mLadisPaket;
          mPaket.SavePaket;
          FreeAndNil(mPaket);
          PostMessage(Application.MainFormHandle, cOnRefeshPaket, mtPaketPreis.FieldByName('PaketNr').AsInteger, 0);
          SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarHelper));
        end;//if
      end;//if
      mtPaketPreis.Next;
    end;//while
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarHelper));

    if mtPaketPreis.BookmarkValid(mBookmark)then
      mtPaketPreis.GotoBookmark(mBookmark);
  finally
    mtPaketPreis.EnableControls;
  end;//finally

  aInfo.Add(Format('Anzahl gespeicherter Paket-Preise: %d', [mAnzUebernommen]));
end;

function TPreisData.PreisBerechnen(aAlterPreis, aFaktor: Double): Double;
var
  mAlterPreisBCD : TBCD;
  mFaktorBCD : TBCD;
  mDiffBCD : TBCD;
  mNeuerPreisBCD : TBCD;
  mFaktor : Double;
begin
  result := 0;
  DoubleToBcd(aFaktor, mFaktorBCD);
  // Parameter in BCD konvertieren
  DoubleToBcd(aFaktor, mFaktorBCD);
  BcdDivide(mFaktorBCD,IntegerToBcd(100),mFaktorBCD);
  DoubleToBcd(aAlterPreis, mAlterPreisBCD);
  // Die Differenz berechnen
  BcdMultiply(mAlterPreisBCD, mFaktorBCD, mDiffBcd);
  // Die Differenz zum alten Preis addieren
  BcdAdd(mAlterPreisBCD,mDiffBCD,mNeuerPreisBCD);
  result := Math.Max(0, BcdToDouble(mNeuerPreisBCD));
end;

procedure TPreisData.PreiseBerechnen(aFaktor: Double; aDataset: TDataset);
var
  mBookmark : TBookmark;
begin
  mBookmark := aDataset.GetBookmark;
  aDataset.DisableControls;
  fProgressbarHelper.Info := 'Preise berechnen';
  fProgressbarHelper.Max := aDataset.RecordCount;
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarHelper));
  try
    aDataset.First;
    while (not aDataset.Eof) do begin
      aDataset.Edit;

      if(Assigned(aDataset.FindField('AktivPreisKat2')))
      and(Assigned(aDataset.FindField('NeuPreisKat2')))
      and(Assigned(aDataset.FindField('PreisKat2')))
      and(aDataset.FieldByName('AktivPreisKat2').AsBoolean) then
        aDataset['NeuPreisKat2'] := PreisBerechnen(aDataset.FieldByName('PreisKat2').AsFloat,aFaktor);

      if (Assigned(aDataset.FindField('AktivVkPreis2')))
      and(Assigned(aDataset.FindField('NeuVkPreis2')))
      and(Assigned(aDataset.FindField('VkPreis2')))
      and(aDataset.FieldByName('AktivVkPreis2').AsBoolean)then
        aDataset['NeuVkPreis2'] := PreisBerechnen(aDataset.FieldByName('VkPreis2').AsFloat,aFaktor);

      if(Assigned(aDataset.FindField('AktivPreisKat4')))
      and(Assigned(aDataset.FindField('NeuPreisKat4')))
      and(Assigned(aDataset.FindField('PreisKat4')))
      and(aDataset.FieldByName('AktivPreisKat4').AsBoolean) then
        aDataset['NeuPreisKat4'] := PreisBerechnen(aDataset.FieldByName('PreisKat4').AsFloat,aFaktor);

      if(Assigned(aDataset.FindField('AktivVkPreis')))
      and(Assigned(aDataset.FindField('NeuVkPreis')))
      and(Assigned(aDataset.FindField('VkPreis')))
      and (aDataset.FieldByName('AktivVkPreis').AsBoolean) then begin
        aDataset['NeuVkPreis'] := PreisBerechnen(aDataset.FieldByName('VkPreis').AsFloat,aFaktor);
      end;

      if(Assigned(aDataset.FindField('AktivSonderPreis')))
      and(Assigned(aDataset.FindField('NeuSonderPreis')))
      and(Assigned(aDataset.FindField('SonderPreis')))
      and(aDataset.FieldByName('AktivSonderPreis').AsBoolean) then begin
        aDataset['NeuSonderPreis'] := PreisBerechnen(aDataset.FieldByName('SonderPreis').AsFloat,aFaktor);
      end;
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarHelper));
      aDataset.Next;
    end;//while

    if aDataset.BookmarkValid(mBookmark)then
      aDataset.GotoBookmark(mBookmark);
  finally
    aDataset.EnableControls;
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarHelper));
  end;//finally
end;

procedure TPreisData.PreiseUebernehmen(aInfo: TStringlistEx);
begin
  fPreisManager.ErzeugeDASI;
  aInfo.Clear;
  AnalysenPreiseUebernehmen(aInfo);
  PaketPreiseUebernehmen(aInfo);
  FixParaPreiseUebernehmen(aInfo);
end;

procedure TPreisData.SetAenderStatus(aStatus: Boolean; const aFieldName: string; aDataset: TDataset);
var
  mBookmark : TBookmark;
begin
  mBookmark := aDataset.GetBookmark;
  aDataset.DisableControls;
  try
    aDataset.First;
    while (not aDataset.Eof) do
    begin
      aDataset.Edit;
      aDataset[aFieldName] := aStatus;
      aDataset.Next;
    end;//while

    if aDataset.BookmarkValid(mBookmark)then
      aDataset.GotoBookmark(mBookmark);
  finally
    aDataset.EnableControls;
  end;//finally
end;

procedure TPreisData.SetAlleStatusPreisKat2(aStatus: Boolean; aDataset: TDataset);
begin
  SetAenderStatus(aStatus,'AktivPreisKat2',aDataset);
end;

procedure TPreisData.SetAlleStatusPreisKat4(aStatus: Boolean; aDataset: TDataset);
begin
  SetAenderStatus(aStatus,'AktivPreisKat4',aDataset);
end;

procedure TPreisData.SetAlleStatusSonderPreis(aStatus: Boolean; aDataset: TDataset);
begin
  SetAenderStatus(aStatus,'AktivSonderPreis',aDataset);
end;

procedure TPreisData.SetAlleStatusVkPreis(aStatus: Boolean; aDataset: TDataset);
begin
  SetAenderStatus(aStatus,'AktivVkPreis',aDataset);
end;

procedure TPreisData.SetAlleStatusVkPreis2(aStatus: Boolean; aDataset: TDataset);
begin
  SetAenderStatus(aStatus,'AktivVkPreis2',aDataset);
end;

procedure TPreisData.SetzePreisAusDASI(const aCsvDateiname: string; aInfo: TStringlistEx);
begin
  fPreisManager.SetzePreisAusDASI(aCsvDateiname, aInfo);
end;


{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.
