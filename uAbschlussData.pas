unit uAbschlussData;

interface

uses
  System.SysUtils, System.Classes,Typen,  uProbe, Data.DB, Bde.DBTables, JvBDEMemTable, JvMemoryDataset,
  uPbVersand, JvDataSource, Datasnap.DBClient;

type
  EProbeData = class(ELadisException)
  end;

  TProbeData = class(TDataModule)
    mtVersandDtl: TClientDataSet;
    scrVersandDatei: TJvDataSource;
    mtVersandDtlMasterRef: TIntegerField;
    mtVersandDtlPI: TLargeintField;
    mtVersandDtlUlfd: TSmallintField;
    mtVersandDtlPbDat: TDateTimeField;
    mtVersandDtlAnalyseNr: TIntegerField;
    mtVersandDtlAnalyseName: TStringField;
    mtVersandDtlPB: TLargeintField;
    mtVersandMst: TClientDataSet;
    mtVersandMstDatei: TStringField;
    mtVersandMstID: TAutoIncField;
    mtVersandMstOk: TSmallintField;
    mtVersandMstStatus: TSmallintField;
    mtVersandMstKundeNr: TLongWordField;
    mtVersandMstKundeName: TStringField;
    mtVersandMstEigeneEmail: TSmallintField;
    mtVersandDtlStatus: TSmallintField;
    mtVersandDtlPbVersion: TStringField;
    mtVersandDtlID: TAutoIncField;
    mtVersandMstAnzPB: TIntegerField;
    srcVersandDtl: TJvDataSource;
    mtVersandMstDateiTyp: TStringField;
    mtVersandDtlPbMitVersion: TStringField;
    mtVersandMstVersandstatus: TSmallintField;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure mtVersandMstNewRecord(DataSet: TDataSet);
    procedure mtVersandMstKundeNrGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure mtVersandMstBeforeDelete(DataSet: TDataSet);
    procedure mtVersandDtlPBGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure mtVersandMstVersandstatusGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure mtVersandMstVersandstatusSetText(Sender: TField; const Text: string);
  private
    fPbVersandListe: TPbVersandListe;
  public
    procedure ImportPruef(aProbe: TProbe; aPruefsatzIndex: Integer; const aDatei, aPbVersion: string);
    procedure SetAlleEigeneEmail(aStatus: Boolean);
    procedure SetAlleOk(aStatus: Boolean);
    procedure FuelleVersandListe;
    {{
    Liste aller PB-Versand-Daten, die in mtVersandDtl enthalten sind.
    Die Master-Detail-Beziehung von mtVersandDtl zu mtVersandMst ist nicht relevant.
    }
    property PbVersandListe: TPbVersandListe read fPbVersandListe;
  end;

implementation

uses
  Sonstig,uPruefsatz, uAnalyse, uKunde, Variants;


{
**************************************************************************************************************************************************************************************************************************************************** TProbeData ****************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeData.DataModuleCreate(Sender: TObject);
begin
  mtVersandMst.Open;
  mtVersandDtl.Open;
  fPbVersandListe := TPbVersandListe.Create;
end;

procedure TProbeData.DataModuleDestroy(Sender: TObject);
begin
  mtVersandDtl.Close;
  mtVersandMst.Close;
  fPbVersandListe.Free;
end;

procedure TProbeData.FuelleVersandListe;
var
  mBmMaster : TBookmark;
  mBmDetail : TBookmark;
begin
  PbVersandListe.Clear;
  mBmMaster := mtVersandMst.GetBookmark;
  mBmDetail := mtVersandDtl.GetBookmark;
//  mtVersandMst.DisableControls;
//  mtVersandDtl.DisableControls;
  try
    mtVersandMst.First;
    while not mtVersandMst.Eof do begin
      mtVersandDtl.First;
      while not mtVersandDtl.Eof do begin
        PbVersandListe.Add(TPbVersand.Create( mtVersandMstDatei.AsString,
                                              mtVersandDtlPbMitVersion.AsString,
                                              mtVersandDtlPI.AsLargeInt,
                                              mtVersandDtlAnalyseNr.AsInteger,
                                              mtVersandDtlAnalyseName.AsString,
                                              mtVersandMstID.AsInteger,
                                              mtVersandMstKundeNr.AsInteger,
                                              mtVersandMstKundeName.AsString,
                                              mtVersandMstEigeneEmail.AsInteger,
                                              TPbVersandStatus(mtVersandMstVersandstatus.AsInteger)));
        mtVersandDtl.Next;
      end; //while
      mtVersandMst.Next;
    end; //while

    if mtVersandMst.BookmarkValid(mBmMaster)then
      mtVersandMst.GotoBookmark(mBmMaster);

    if mtVersandDtl.BookmarkValid(mBmDetail)then
      mtVersandDtl.GotoBookmark(mBmDetail);
  finally
    mtVersandDtl.FreeBookmark(mBmDetail);
    mtVersandMst.FreeBookmark(mBmMaster);
//    mtVersandMst.EnableControls;
//    mtVersandDtl.EnableControls;
  end;
end;

procedure TProbeData.ImportPruef(aProbe: TProbe; aPruefsatzIndex: Integer; const aDatei, aPbVersion: string);
var
  mDatum : TDateTime;
  mPruefSatz : TPruefSatz;
  mLadisAnalyse : AnalyseType;
  mAnalyse : TAnalyse;
  mKunde : TKunde;
  mLadisKunde : KundenType;
  mPruefKey : string;
  mKundeNr : integer;
begin
  FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse), 0);
  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mPruefSatz := TPruefSatz.CreateSimple;
  FillChar(mLadisKunde, SizeOf(mLadisAnalyse),0);
  mKunde := TKunde.Create(mLadisKunde);
  try
    mPruefKey := TPruefSatz.StaticGetPruefKey(aProbe.LadisProbe.PIDat, aProbe.LadisProbe.PILfd, aProbe.PruefsatzListe[aPruefsatzIndex].LadisPruefsatz.ULfd);
    if not mPruefSatz.LoadPruefsatz(mPruefKey) then
      raise EProbeData.CreateFmt('TProbeData.ImportPruef' +#13#10+ 'PI "%s" --- Konnte Prüfsatz mit Key "%s" nicht laden!',[aProbe.GetPI, mPruefKey] );

    if not mAnalyse.LoadAnalyse(aProbe.PruefsatzListe[aPruefsatzIndex].LadisPruefsatz.Analyseart, false) then
      raise EProbeData.CreateFmt('TProbeData.ImportPruef' +#13#10+ 'PI "%s" --- Konnte Analyse-Nr. "%d" nicht laden!',[aProbe.GetPI, aProbe.PruefsatzListe[aPruefsatzIndex].LadisPruefsatz.Analyseart] );

    mKundeNr := aProbe.HolePruefauftragKundeNr(aProbe.PruefsatzListe[aPruefsatzIndex].LadisPruefsatz.ULfd);
    if not mKunde.LoadKunde(mKundeNr) then
      raise EProbeData.CreateFmt('TProbeData.ImportPruef' +#13#10+ 'PI "%s" --- Konnte Kunde-Nr. "%d" nicht laden!',[aProbe.GetPI, mKundeNr]);

    if not mtVersandMst.Locate('Datei',VarArrayOf([aDatei,mKunde.LadisKunde.Nummer,Strip(mKunde.LadisKunde.Firma)]),[]) then begin
      mtVersandMst.Insert;
      mtVersandMst['Datei'] := aDatei;
      mtVersandMst['KundeNr'] := mKunde.LadisKunde.Nummer;
      mtVersandMst['KundeName'] := Strip(mKunde.LadisKunde.Firma);
      mtVersandMst['VersandStatus'] := Integer(TPbVersandStatus.pbvsNeu);
      mtVersandMst.Post;
    end;

    mtVersandDtl.Insert();
    mtVersandDtl['MasterRef'] := mtVersandMstID.AsInteger;
    mtVersandDtl['PI'] := ValI(aProbe.GetPI);
    mtVersandDtl['ULfd'] := mPruefSatz.LadisPruefsatz.ULfd;
    mtVersandDtl['PB'] := mPruefSatz.PruefberichtNr;
    mtVersandDtl['PbVersion'] := Trim(aPbVersion);
    mtVersandDtl['PbMitVersion'] := mtVersandDtlPb.AsString + mtVersandDtlPbVersion.AsString;
    mtVersandDtl['Status'] := mPruefSatz.LadisPruefsatz.Status;

    if TryStrToDate(DatumStri(mPruefSatz.LadisPruefsatz.PbDat), mDatum) then
      mtVersandDtl['PbDat'] := mDatum;

    mtVersandDtl['AnalyseNr'] := mAnalyse.LadisAnalyse.Nummer;
    mtVersandDtl['AnalyseName'] := Strip(mAnalyse.LadisAnalyse.Oberbegriff);

    PbVersandListe.Add(TPbVersand.Create( mtVersandMstDatei.AsString,
                                          mtVersandDtlPbMitVersion.AsString,
                                          mtVersandDtlPI.AsLargeInt,
                                          mtVersandDtlAnalyseNr.AsInteger,
                                          mtVersandDtlAnalyseName.AsString,
                                          mtVersandMstID.AsInteger,
                                          mtVersandMstKundeNr.AsInteger,
                                          mtVersandMstKundeName.AsString,
                                          mtVersandMstEigeneEmail.AsInteger,
                                          TPbVersandStatus(mtVersandMstVersandstatus.AsInteger)));
    mtVersandDtl.Post;

    mtVersandMst.Edit;
    mtVersandMstAnzPB.AsInteger := mtVersandMstAnzPB.AsInteger + 1;
    mtVersandMst.Post;
  finally
    mKunde.Free;
    mPruefSatz.Free;
    mAnalyse.Free;
  end;
end;

procedure TProbeData.mtVersandDtlPBGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := Trim(mtVersandDtlPB.AsString) + Trim(mtVersandDtlPbVersion.AsString);
end;

procedure TProbeData.mtVersandMstBeforeDelete(DataSet: TDataSet);
begin
  while not mtVersandDtl.IsEmpty do
    mtVersandDtl.Delete;
end;

procedure TProbeData.mtVersandMstKundeNrGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
end;

procedure TProbeData.mtVersandMstNewRecord(DataSet: TDataSet);
begin
  Dataset['Status'] := Integer(TPruefStatus.psZu);
  Dataset['Ok'] := 1;
  Dataset['EigeneEmail'] := 1;
end;

procedure TProbeData.mtVersandMstVersandstatusGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := cPbVersandStatus[TPbVersandStatus(Sender.AsInteger)];
end;

procedure TProbeData.mtVersandMstVersandstatusSetText(Sender: TField; const Text: string);
var
  I: TPbVersandStatus;
begin
  for I := Low(TPbVersandStatus) to High(TPbVersandStatus) do begin
    if (Text = cPbVersandStatus[i]) then begin
      Sender.AsInteger := integer(i);
      exit;
    end;
  end;
end;


procedure TProbeData.SetAlleEigeneEmail(aStatus: Boolean);
var
  mBm : TBookmark;
begin
  mBm := mtVersandMst.Bookmark;
  mtVersandMst.DisableControls;
  try
    mtVersandMst.First;
    while not mtVersandMst.Eof do begin
      mtVersandMst.Edit;
      mtVersandMstEigeneEmail.AsInteger := Integer(aStatus);
      mtVersandMst.Post;
      mtVersandMst.Next;
    end; //while
  finally
    if mtVersandMst.BookmarkValid(mBm)then
      mtVersandMst.GotoBookmark(mBm);
    mtVersandMst.FreeBookmark(mBm);
    mtVersandMst.EnableControls;
  end;
end;

procedure TProbeData.SetAlleOk(aStatus: Boolean);
var
  mBm : TBookmark;
begin
  mBm := mtVersandMst.Bookmark;
  mtVersandMst.DisableControls;
  try
    mtVersandMst.First;
    while not mtVersandMst.Eof do begin
      mtVersandMst.Edit;
      mtVersandMstOk.AsInteger := Integer(aStatus);
      mtVersandMst.Post;
      mtVersandMst.Next;
    end; //while
  finally
    if mtVersandMst.BookmarkValid(mBm)then
      mtVersandMst.GotoBookmark(mBm);
    mtVersandMst.FreeBookmark(mBm);
    mtVersandMst.EnableControls;
  end;
end;




{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.
