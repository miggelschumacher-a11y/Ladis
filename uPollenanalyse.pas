unit uPollenanalyse;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen, System.IOUtils, uShowPDF, vcl.graphics,
  vcl.imaging.Jpeg, PngImage, uPDF, uPoaPara, uException;

{ TODO -cPolle : Daten für XML }
//  select
//   p.Familie,
//   p.GenusSpeciesDE,
//   p.GenusSpeciesEN,
//   p.Nectar
//
//  from PollenanalysePI PI
//  join PollenAnalyseMst m on m.Fk_PollenanalysePI = PI.ID
//  join PollenAnalyseDtl d on d.FK_PollenAnalyseMst = m.id
//  join PollenArt P on P.ID = d.Fk_PollenArt
//  where PI.PI = 2204050227
// -- and Familie = 'Apiaceae'
// and selected = 1
// order by Nectar desc, p.Familie

type
  TPollenanalyseSuchResult = (
                  poaGefunden,
                  poaReferenzNichtGefunden,
                  poaGroessereReferenzGefunden,
                  poaDruckDataNichtGefundenPDF,
                  poaDruckDataNichtGefundenPapier,
                  poaMussVorhandenSein,
                  poaAutoSet,
                  poaMussAbgeschlossenSein,
                  poaKeineVorgesehen
                );

  E_POA_Pruefbericht = class(ELadisException)
  private
    fPollenanalyseSuchResult: TPollenanalyseSuchResult;
  public
    constructor Create(const aText: string; aPollenanalyseSuchResult: TPollenanalyseSuchResult); reintroduce;
    property PollenanalyseSuchResult: TPollenanalyseSuchResult read fPollenanalyseSuchResult write fPollenanalyseSuchResult;
  end;

  TPollenanalyseData = class(TDataModule)
    qrPDF01: TADOQuery;
    qrKonfig: TADOQuery;
    qrPDF02: TADOQuery;
    qrMaxID: TADOQuery;
    DB: TADOConnection;
    ADOQuery1: TADOQuery;
    qrPolleCSV: TADOQuery;
    procedure DataModuleDestroy(Sender: TObject);
    procedure DBBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
  private
    FFilenames: TStringList;
    fConnectionPtr: TAdoConnection;
    fPolleCSV_Where: TStringList;
    function ladePI(aPara : TStringlist): Int64; overload;
    procedure SavePDFtoFile01(const aOrdner, aFeld, aSprachKuezrel : string; aAnalyseNr : Integer);
    procedure SavePDFtoFile02(const aOrdner : string; aAnalyseNr : Integer; aSprache : TSprache);
    function ExecuteQuery(aQuery : TADOQuery; aPara: TStringlist): Int64;
    function MakePolleCsvSql: string;
    procedure PrepPolleCsvWhereID;
    procedure PrepPolleCsvWherePI;
    function LadePollenDatenCSV(aID: Integer; aPI: int64): Boolean;
  public
    type
      TStatus = ( Ohne, Bearbeitbar, Abgeschlossen);
    constructor Create(aOwner: TComponent; aConnection: TAdoConnection = nil); reintroduce;
    class function StaticPruefVersion(aReferenz: Cardinal; out aMaxReferenz: Cardinal; aPI: Int64; aSprachen: array of TSprache; aZielTypen: array of TZielTyp; aConnection: TAdoConnection): TPollenanalyseSuchResult; static;
    class procedure SaveToFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer); static;
    class function SuchePOA(aPara : TStringlist): Cardinal; overload; static;
    class function SuchePOA(aID : Integer): Cardinal; overload; static;
    class function SuchePOAinPI(aPI : Cardinal): Cardinal; static;
    function LadeID(aReferenz: Cardinal; aSources : array of TDataSource; aStatus : TStatus): Integer;
    class function GetMaxID(aPI : Int64): Integer;
    class function StaticPoaExists(aID: Integer; aConnection: TAdoConnection = nil): Boolean;
    class function StaticIsAbgeschlossen(aReferenz: Integer; aConnection: TAdoConnection): Boolean;
    class function StaticLadePI(aReferenz: Cardinal; aConnection: TAdoConnection = nil): Int64; overload;
    class function StaticPrepPDF(aOwner: TComponent; aPoaRef: Int64; aAnalyseNr: Integer; aSprachen: array of TSprache; aConnection: TAdoConnection; aFileNames: TStrings = nil): TShowPDF;
    class function StaticPrepMultiPDF(aOwner: TComponent; aPara, aMeldungen: TStringlist; aConnection: TAdoConnection): TShowPDF;
    class function StaticGetPoaData(aReferenz: Cardinal; aStream: TMemoryStream; aSprachen: array of TSprache; aZielTyp: TZielTyp; aConnection: TAdoConnection): Boolean;
    function LadeMaxID(aPI : Int64; aStatus : TStatus;out oMaxRef : Cardinal): Int64;
    procedure SavePDFtoFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer; aSprache : TSprache); overload;
    procedure SavePDFtoFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer; aSprachen : array of TSprache); overload;
    function LadePerPIundAnalyse(const aPI: string; aAnalyseNr: Integer): Integer;
    function LadePolleCSV(aPI: int64): Boolean;
    property prpFilenames: TStringList read FFilenames;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Inifiles,  TypInfo, Calls, Dialogs, Funktion, dDB;

{
************************************************************************************************************************************************************************************************************************************************ E_POA_Pruefbericht ************************************************************************************************************************************************************************************************************************************************
}
constructor E_POA_Pruefbericht.Create(const aText: string; aPollenanalyseSuchResult: TPollenanalyseSuchResult);
begin
  inherited Create(aText);
  fPollenanalyseSuchResult:= aPollenanalyseSuchResult;
end;

{
************************************************************************************************************************************************************************************************************************************************ TPollenanalyseData ************************************************************************************************************************************************************************************************************************************************
}
constructor TPollenanalyseData.Create(aOwner: TComponent; aConnection: TAdoConnection = nil);
begin
  inherited Create(aOwner);
  FFilenames := TStringlist.Create;

  if Assigned(aConnection)
  then fConnectionPtr := aConnection
  else fConnectionPtr := DB;

  qrPDF01.Connection := fConnectionPtr;
  qrPDF02.Connection := fConnectionPtr;
  qrKonfig.Connection := fConnectionPtr;
  qrMaxID.Connection := fConnectionPtr;
end;

procedure TPollenanalyseData.DataModuleCreate(Sender: TObject);
begin
  fPolleCSV_Where := TStringList.Create;
end;

procedure TPollenanalyseData.DataModuleDestroy(Sender: TObject);
begin
  fPolleCSV_Where.Free;
  FFilenames.Free;
end;

procedure TPollenanalyseData.DBBeforeConnect(Sender: TObject);
begin
  fConnectionPtr.ConnectionString := Main.CurrentConString;
end;

function TPollenanalyseData.ExecuteQuery(aQuery : TADOQuery; aPara: TStringlist): Int64;
var
  mInt64: int64;
  mAnalyseNr: integer;
begin
  result := 0;
  try
    aQuery.Close;
    aQuery.sql.Clear;
    aQuery.sql.Add('select a.*, b.pi, b.ID as PollenanalysePI_ID ');
    aQuery.sql.Add('from [dbo].[PollenAnalyseMst] a ');
    aQuery.sql.Add('join [dbo].[PollenanalysePI] b on b.id = a.Fk_PollenanalysePI ');
    aQuery.sql.Add('where 1=1 ');

    if(aPara.Values['ID'] <> '')then
    begin
      aQuery.sql.Add('and a.ID = :ID ');
      aQuery.Parameters.ParamByName('ID').Value := StrToInt(aPara.Values['ID']);
    end;

    if(aPara.Values['Referenz'] <> '')then
    begin
      aQuery.sql.Add('and a.Referenz = :Referenz ');
      TryStrToInt64(aPara.Values['Referenz'],mInt64);
      aQuery.Parameters.ParamByName('Referenz').Value := mInt64; //StrToInt(aPara.Values['Referenz']);
    end;

    if(aPara.Values['Status'] <> '')then
    begin
      aQuery.sql.Add('and a.Status = :Status ');
      aQuery.Parameters.ParamByName('Status').Value := aPara.Values['Status'];
    end;

    if(aPara.Values['PI'] <> '')then
    begin
      aQuery.sql.Add('and b.PI = :PI ');
      TryStrToInt64(aPara.Values['PI'],mInt64);
      aQuery.Parameters.ParamByName('PI').Value := mInt64;
    end;

    if(aPara.Values['AnalyseNr'] <> '')then
    begin
      aQuery.sql.Add('and b.AnalyseNr = :AnalyseNr');
      TryStrToInt(aPara.Values['AnalyseNr'],mAnalyseNr);
      aQuery.Parameters.ParamByName('AnalyseNr').Value := mAnalyseNr;
    end;

    aQuery.Prepared := true;
    aQuery.Open;
    if not aQuery.IsEmpty
    then result := aQuery.FieldByName('ID').AsLargeInt;
  except
    on E : Exception
    do raise ELadisException.Create('TPollenanalyseData.ExecuteQuery'+#13#10+E.Message);
  end;
end;

class function TPollenanalyseData.GetMaxID(aPI : Int64): Integer;
var
  mPollenanalyseData : TPollenanalyseData;
  mDummy : Cardinal;
begin
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  try
     result := mPollenanalyseData.LadeMaxID(aPI, TStatus.Ohne, mDummy);
  finally
    mPollenanalyseData.Free;
  end;
end;

function TPollenanalyseData.LadeID(aReferenz: Cardinal; aSources : array of TDataSource; aStatus : TStatus): Integer;
var
  i : Integer;
  mPara : TStringlist;
begin
  for i := 0 to Length(aSources)-1
  do aSources[i].DataSet := qrPDF02;

  mPara := TStringlist.Create;
  try
    mPara.Values['Referenz'] := IntToStr(aReferenz);

    if(aStatus <> TStatus.Ohne)
    then mPara.Values['Status'] := GetEnumName(TypeInfo(TStatus),Ord(aStatus));

    result := ExecuteQuery(qrPDF02,mPara);
  finally
    mPara.Free;
  end;
end;

function TPollenanalyseData.LadeMaxID(aPI : Int64; aStatus : TStatus;out oMaxRef : Cardinal): Int64;
var
  mMaxRef : Int64;
begin
  qrMaxID.Close;
  qrMaxID.SQL.Clear;
  qrMaxID.SQL.Add('select Max(PollenAnalyseMst.ID) MAX_ID,');
  qrMaxID.SQL.Add('       Max(PollenAnalyseMst.Referenz) MAX_REFERENZ');
  qrMaxID.SQL.Add('from PollenAnalysePI');
  qrMaxID.SQL.Add('join PollenAnalyseMst on PollenAnalyseMst.Fk_PollenAnalysePI = PollenAnalysePI.ID');

  if(aStatus <> TStatus.Ohne)
  then begin
    qrMaxID.SQL.Add('and PollenAnalyseMst.Status = :Status');
    qrMaxID.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TStatus),Ord(aStatus));
  end;
  qrMaxID.SQL.Add('where PollenAnalysePI.PI = :PI');


  qrMaxID.Parameters.ParamByName('PI').Value := aPI;
  qrMaxID.Open;
  TryStrToInt64(qrMaxID.FieldByName('MAX_REFERENZ').AsString, mMaxRef);
  oMaxRef := Cardinal(mMaxRef);
  result := qrMaxID.FieldByName('MAX_ID').AsInteger;
end;

function TPollenanalyseData.LadePerPIundAnalyse(const aPI: string; aAnalyseNr: Integer): Integer;
var
  mPara : TStringlist;
begin
  mPara := TStringlist.Create;
  try
    mPara.Values['PI'] := aPI;
    mPara.Values['AnalyseNr'] := IntToStr(aAnalyseNr);

    ExecuteQuery(qrPDF02,mPara);
    result := qrPDF02.FieldByName('PollenanalysePI_ID').AsInteger;
  finally
    mPara.Free;
  end;
end;

function TPollenanalyseData.ladePI(aPara : TStringlist): Int64;
begin
  result := ExecuteQuery(qrPDF01,aPara);
end;

function TPollenanalyseData.LadePolleCSV(aPI: int64): Boolean;
begin
  fPolleCSV_Where.Clear;
  PrepPolleCsvWherePI;
  Result := LadePollenDatenCSV(0,//ID
                               aPI);
end;

function TPollenanalyseData.LadePollenDatenCSV(aID: Integer; aPI: int64): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  qrPolleCSV.Close;
  try
    qrPolleCSV.Sql.Clear;
    qrPolleCSV.Sql.Text := MakePolleCsvSql();
    qrPolleCSV.Sql.AddStrings(fPolleCSV_Where);

    mPara := qrPolleCSV.Parameters.FindParam('ID');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrPolleCSV.Parameters.FindParam('PI');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftLargeint;
      mPara.Value := aPI;
    end;
//     LadisSaveToFile(aQuery.SQL);
    qrPolleCSV.Prepared := true;
    qrPolleCSV.Open;
    result := not qrPolleCSV.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TMethodeData.LadePollenDatenCSV'+#13#10+'%s',[E.Message]);
  end;
end;

function TPollenanalyseData.MakePolleCsvSql: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT ID');
    mSql.Add(',PI');
    mSql.Add(',AnalyseNr');
    mSql.Add(',Referenz');
    mSql.Add(',Familie');
    mSql.Add(',GenusSpeciesDE');
    mSql.Add(',GenusSpeciesEN');
    mSql.Add(',PollenartDE');
    mSql.Add(',PollenartEN');
    mSql.Add(',Nectar');
    mSql.Add(',Kategorie_01');
    mSql.Add(',Kategorie_02');
    mSql.Add(',Anzahl');
    mSql.Add(',Prozent');
    mSql.Add(',PbNr');
    mSql.Add(',PbKorrNr');
    mSql.Add(',KundenNummer');
    mSql.Add(',Firma');
    mSql.Add(',Oberbegriff');
    mSql.Add(',Sprache');
    mSql.Add('FROM PollenCSV_V');
    mSql.Add('where 1=1');
    Result := mSql.Text;
  finally
    mSql.Free;
  end; //finally
end;

procedure TPollenanalyseData.PrepPolleCsvWhereID;
begin
  fPolleCSV_Where.Add(' and ID = :ID');
end;

procedure TPollenanalyseData.PrepPolleCsvWherePI;
begin
  fPolleCSV_Where.Add(' and PI = :PI');
end;

procedure TPollenanalyseData.SavePDFtoFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer; aSprachen : array of TSprache);
var
  i : integer;
begin
  if(ladePI(aPara) = 0)then
    exit;

  for i := 0 to Length(aSprachen)-1 do
    SavePDFtoFile02(aOrdner, aAnalyseNr, aSprachen[i]);
end;

procedure TPollenanalyseData.SavePDFtoFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer; aSprache : TSprache);
begin
  if(ladePI(aPara) = 0)then
    exit;

  SavePDFtoFile(aOrdner, aPara, aAnalyseNr, aSprache);
end;

procedure TPollenanalyseData.SavePDFtoFile01(const aOrdner, aFeld, aSprachKuezrel : string; aAnalyseNr : Integer);
var
  mStream : TADOBlobStream;
  mOrdner : string;
begin
  mOrdner := ExtractFilePath(IncludeTrailingPathDelimiter(Trim(aOrdner)));
  if not DirectoryExists(mOrdner) then
  begin
    LadisMessage(Format('TPollenanalyseData.SavePDFtoFile -> Ordner "%s" existiert nicht!',[mOrdner]), mtWarning);
    exit;
  end;

  mStream := TADOBlobStream.Create(qrPDF01.FieldByName(aFeld) as TBlobField, bmRead);
  try
    mOrdner := mOrdner + Format('POA_%s_%s_%s_%d.pdf',[aSprachKuezrel,qrPDF01.FieldByName('ID').AsString,qrPDF01.FieldByName('PI').AsString, aAnalyseNr]);
    mStream.SaveToFile(mOrdner);
    FFilenames.Add(mOrdner);
  finally
    mStream.Free;
  end;
end;

procedure TPollenanalyseData.SavePDFtoFile02(const aOrdner : string; aAnalyseNr : Integer; aSprache : TSprache);
begin
    if aSprache = TSprache.Deutsch then
      SavePDFtoFile01(aOrdner,'PruefberichtDE', 'DE', aAnalyseNr)
    else
      SavePDFtoFile01(aOrdner,'PruefberichtEN', 'EN', aAnalyseNr);
end;

class procedure TPollenanalyseData.SaveToFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer);
var
  mPollenanalyseData : TPollenanalyseData;
begin
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  try
    mPollenanalyseData.SavePDFtoFile(aOrdner, aPara, aAnalyseNr, [TSprache.Deutsch,TSprache.Englisch]);
  finally
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.StaticGetPoaData(aReferenz: Cardinal; aStream: TMemoryStream; aSprachen: array of TSprache; aZielTyp: TZielTyp; aConnection: TAdoConnection): Boolean;
var
  mPollenanalyseData : TPollenanalyseData;
  I: Integer;
  // -----------------
  procedure CheckData(aSprache: TSprache; const aFieldName: string; aPollenanalyseSuchResult:  TPollenanalyseSuchResult);
  begin
    if(aStream.Size <= 0)
    then begin
      if(aSprache = TSprache.Deutsch)
      then raise E_POA_Pruefbericht.Create(Format('Es gibt keine Daten in Deutsch --> Feld "%s"',[aFieldName]), aPollenanalyseSuchResult)
      else raise E_POA_Pruefbericht.Create(Format('Es gibt keine Daten in Englisch --> Feld "%s"',[aFieldName]), aPollenanalyseSuchResult)
    end;//if
  end;
  // -----------------
begin
  result := false;
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  try
    if(mPollenanalyseData.LadeID(aReferenz, [], TStatus.Ohne) > 0)
    then begin
      aStream.Clear;
      for I := 0 to Length(aSprachen)-1
      do begin
        case aSprachen[i] of
          TSprache.Deutsch:
          begin
            if aZielTyp = TZielTyp.ztPDF
            then begin
              aStream.LoadFromStream(TADOBlobStream.Create(mPollenanalyseData.qrPDF02.FieldByName('PruefberichtDE') as TBlobField, bmRead));
              CheckData(aSprachen[i],'PruefberichtDE', TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF);
            end
            else begin
              aStream.LoadFromStream(TADOBlobStream.Create(mPollenanalyseData.qrPDF02.FieldByName('PruefberichtExDE') as TBlobField, bmRead));
              CheckData(aSprachen[i],'PruefberichtExDE', TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier);
            end;//if
          end;

          TSprache.Englisch:
          begin
            if aZielTyp = TZielTyp.ztPDF
            then begin
              aStream.LoadFromStream(TADOBlobStream.Create(mPollenanalyseData.qrPDF02.FieldByName('PruefberichtEN') as TBlobField, bmRead));
              CheckData(aSprachen[i],'PruefberichtEN',TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF);
            end
            else begin
              aStream.LoadFromStream(TADOBlobStream.Create(mPollenanalyseData.qrPDF02.FieldByName('PruefberichtExEN') as TBlobField, bmRead));
              CheckData(aSprachen[i],'PruefberichtExEN',TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier);
            end;//if
          end;

          else raise ELadisException.Create('Fehler -> TPollenanalyseData.GetPoaData');
        end;//case
      end; //for
      result := aStream.Size > 0;
    end; //if
  finally
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.StaticIsAbgeschlossen(aReferenz: Integer; aConnection: TAdoConnection): Boolean;
var
  mPollenanalyseData : TPollenanalyseData;
begin
  mPollenanalyseData := TPollenanalyseData.Create(nil,aConnection);
  try
     result := mPollenanalyseData.LadeID(aReferenz,[], TStatus.Abgeschlossen) > 0;
  finally
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.StaticLadePI(aReferenz: Cardinal; aConnection: TAdoConnection = nil): Int64;
var
  mPollenanalyseData : TPollenanalyseData;
  mPara : TStringlist;
begin
  result := 0;
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  mPara := TStringlist.Create;
  try
     mPara.Values['Referenz'] := IntToStr(aReferenz);

     if (mPollenanalyseData.ExecuteQuery(mPollenanalyseData.qrPDF01, mPara) > 0)
     then result := mPollenanalyseData.qrPDF01.FieldByName('PI').AsLargeInt;
  finally
    mPara.Free;
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.StaticPoaExists(aID: Integer; aConnection: TAdoConnection = nil): Boolean;
var
  mPollenanalyseData : TPollenanalyseData;
begin
  mPollenanalyseData := TPollenanalyseData.Create(nil,aConnection);
  try
     result := mPollenanalyseData.LadeID(aID,[], TStatus.Ohne) > 0;
  finally
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.StaticPrepMultiPDF(aOwner: TComponent; aPara, aMeldungen: TStringlist; aConnection: TAdoConnection): TShowPDF;
var
  mPollenanalyseData : TPollenanalyseData;
  mZeile : TStringList;
  i, mReferenz, mMaxID, mID,
  mAnalyseNr : Integer;
  mMaxPoaRef : Cardinal;
  mSuchResult: TPollenanalyseSuchResult;
  mPI64: int64;
begin
  result := nil;
  mZeile := TStringList.Create;
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  try
    for I := 0 to aPara.Count-1 do
    begin
      mZeile := TStringList(aPara.Objects[i]);
      mReferenz := StrToInt(mZeile.Values['Referenz']);
      mID := mPollenanalyseData.LadeID(mReferenz,[], TStatus.Abgeschlossen);

      StrToInt64Def(mZeile.Values['PI'], mPI64);
      mSuchResult := StaticPruefVersion(mReferenz,
                                        mMaxPoaRef,
                                        mPI64,
                                        [], // Sprachen
                                        [], // ZielTypen
                                        aConnection
                                        );

      if(mSuchResult in [TPollenanalyseSuchResult.poaReferenzNichtGefunden,
                         TPollenanalyseSuchResult.poaGroessereReferenzGefunden])
      then begin
        if(mSuchResult = TPollenanalyseSuchResult.poaReferenzNichtGefunden)
        // Es wurde keine PI mit der Referenz gefunden
        then aMeldungen.Add(Format('PI%s -> POA-Referenz (%d) nicht gefunden',[mZeile.Values['PI'], mReferenz]))
        else if(mSuchResult = TPollenanalyseSuchResult.poaGroessereReferenzGefunden)
        // Es wurde eine größere Referenz für ddie PI gefunden
        then aMeldungen.Add(Format('PI%s -> Es gibt eine größere POA-Referenz (%d)',[mZeile.Values['PI'], mMaxPoaRef]));

        // Immer in die Meldung aufnehmen, wenn einer der Fehler auftritt.
        aMeldungen.Add('Bitte wenden Sie sich an die Fachabteilung!');
      end;//if

      mAnalyseNr := StrToInt(mZeile.Values['Art']);
      mPollenanalyseData.SavePDFtoFile(TPath.GetTempPath,mZeile, mAnalyseNr,[TSprache.Deutsch,TSprache.Englisch]);
    end;

    if mPollenanalyseData.prpFilenames.Count > 0 then
    begin
      result := TShowPDF.Prepare(aOwner,mPollenanalyseData.prpFilenames,false);
    end;
  finally
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.StaticPrepPDF(aOwner: TComponent; aPoaRef: Int64; aAnalyseNr: Integer; aSprachen: array of TSprache; aConnection: TAdoConnection; aFileNames: TStrings = nil): TShowPDF;
var
  mPollenanalyseData : TPollenanalyseData;
  mPara : TStringList;
begin
  result := nil;
  mPara := TStringList.Create;
  mPollenanalyseData := TPollenanalyseData.Create(nil,aConnection);
  try
    mPara.Values['Referenz'] := IntToStr(aPoaRef);
    if mPollenanalyseData.LadeID(aPoaRef,[],TStatus.Ohne) = 0 then
    begin
      LadisMessage('PrepPDF -> Keine POA-Ref gesetzt!',mtWarning);
      exit;
    end;

    if(Length(aSprachen) = 0)then
    begin
      LadisMessage('PrepPDF -> Keine Sprachen gesetzt!',mtWarning);
      exit;
    end;

    mPollenanalyseData.SavePDFtoFile(TPath.GetTempPath,mPara, aAnalyseNr, aSprachen);
    result := TShowPDF.Prepare(aOwner,mPollenanalyseData.prpFilenames,false);

    if Assigned(aFileNames)
    then aFileNames.Assign(mPollenanalyseData.prpFilenames);
  finally
    mPara.Free;
  end;
end;

class function TPollenanalyseData.StaticPruefVersion(aReferenz: Cardinal; out aMaxReferenz: Cardinal; aPI: Int64; aSprachen: array of TSprache; aZielTypen: array of TZielTyp; aConnection: TAdoConnection): TPollenanalyseSuchResult;
var
  mPollenanalyseData : TPollenanalyseData;
  mMaxID, mID : Integer;
  mStream : TMemoryStream;
  mZielTyp: TZielTyp;
begin
  result := TPollenanalyseSuchResult.poaGefunden;
  aMaxReferenz := aReferenz;
  mStream := TMemoryStream.Create;
  mPollenanalyseData := TPollenanalyseData.Create(nil, aConnection);
  try
     mID := mPollenanalyseData.LadeID(aReferenz,[], TStatus.Ohne);
//     if (mID = 0)
//     then begin
//       result := TPollenanalyseSuchResult.poaReferenzNichtGefunden;
//       exit;
//     end;

     mMaxID := mPollenanalyseData.LadeMaxID(aPI, TStatus.Ohne ,aMaxReferenz);

     if aMaxReferenz > aReferenz
     then result := TPollenanalyseSuchResult.poaGroessereReferenzGefunden
     else if (mID = 0)
     then begin
       result := TPollenanalyseSuchResult.poaReferenzNichtGefunden;
       exit;
     end;//if

     for mZielTyp := TZielTyp.ztPDF to TZielTyp.ztDrucker
     do begin
       try
         StaticGetPoaData(aReferenz,
                          mStream,
                          aSprachen,
                          mZielTyp,
                          aConnection);
       except
         on E: E_POA_Pruefbericht
         do begin
           // E.fZielTyp sollte einer dieser Werte sein
           // TPollenanalyseSuchResult.poaDruckDataNichtGefundenPDF
           // TPollenanalyseSuchResult.poaDruckDataNichtGefundenPapier;
           result := E.PollenanalyseSuchResult;
           break;
         end;
       end; //except
     end;//for
  finally
    mStream.Free;
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.SuchePOA(aID : Integer): Cardinal;
var
  mPara : TStringlist;
begin
  mPara := TStringlist.Create;
  try
    mPara.Values['ID'] := IntToStr(aID);
    result :=  TPollenanalyseData.SuchePOA(mPara);
  finally
    mPara.Free;
  end;
end;

class function TPollenanalyseData.SuchePOA(aPara : TStringlist): Cardinal;
var
  mPollenanalyseData : TPollenanalyseData;
  mResult : Int64;
begin
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  try
    mPollenanalyseData.ladePI(aPara);
    TryStrToInt64(mPollenanalyseData.qrPDF01.FieldByName('Referenz').AsString,mResult);
    result := mResult;
  finally
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.SuchePOAinPI(aPI : Cardinal): Cardinal;
var
  mPollenanalyseData : TPollenanalyseData;
  mPara : TStringlist;
  mMaxRef : Cardinal;
begin
  mPara := TStringlist.Create;
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  try
    mPollenanalyseData.LadeMaxID(aPI, TStatus.Ohne ,mMaxRef);
    result := mMaxRef;
  finally
    mPollenanalyseData.Free;
    mPara.Free;
  end;
end;


//function TPollenanalyseData.LadeID(aReferenz: Cardinal; aSources : array of TDataSource;aStatus : TStatus = TStatus.Ohne): Integer;




end.














<<<<<<< HEAD








=======
>>>>>>> master








