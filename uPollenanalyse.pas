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
    DB: TADOConnection;
    qrPDF01: TADOQuery;
    qrKonfig: TADOQuery;
    qrPDF02: TADOQuery;
    qrMaxID: TADOQuery;
    ADOQuery1: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure DBBeforeConnect(Sender: TObject);
  private
    fprpConnectionString01: string;
    FFilenames: TStringList;
    procedure setConnectionString;
    function ladePI(aPara : TStringlist): Int64; overload;
    procedure SavePDFtoFile01(const aOrdner, aFeld, aSprachKuezrel : string; aAnalyseNr : Integer);
    procedure SavePDFtoFile02(const aOrdner : string; aAnalyseNr : Integer; aSprache : TSprache);
    function ExecuteQuery(aQuery : TADOQuery; aPara: TStringlist): Int64;
  public
    type
      TStatus = ( Ohne, Bearbeitbar, Abgeschlossen);
    class function StaticPruefVersion(aReferenz: Cardinal; out aMaxReferenz: Cardinal; aPI: Int64; aSprachen: array of TSprache; aZielTypen: array of TZielTyp): TPollenanalyseSuchResult; static;
    class procedure SaveToFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer); static;
    class function SuchePOA(aPara : TStringlist): Cardinal; overload; static;
    class function SuchePOA(aID : Integer): Cardinal; overload; static;
    class function SuchePOAinPI(aPI : Cardinal): Cardinal; static;
    function LadeID(aReferenz: Cardinal; aSources : array of TDataSource; aStatus : TStatus): Integer;
    class function GetMaxID(aPI : Int64): Integer;
    class function PoaExists(aID : Integer): Boolean;
    class function StaticIsAbgeschlossen(aReferenz : Integer): Boolean;
    class function LadePI(aReferenz : Cardinal): Int64; overload;
    class function PrepPDF(aOwner: TComponent; aPoaRef: Int64; aAnalyseNr : Integer; aSprachen : array of TSprache; aFileNames : TStrings = nil): TShowPDF;
    class function PrepMultiPDF(aOwner: TComponent; aPara, aMeldungen : TStringlist): TShowPDF;
    class function StaticGetPoaData(aReferenz : Cardinal; aStream : TMemoryStream; aSprachen : array of TSprache; aZielTyp : TZielTyp): Boolean;
    function LadeMaxID(aPI : Int64; aStatus : TStatus;out oMaxRef : Cardinal): Int64;
    procedure SavePDFtoFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer; aSprache : TSprache); overload;
    procedure SavePDFtoFile(const aOrdner : string; aPara : TStringlist; aAnalyseNr : Integer; aSprachen : array of TSprache); overload;
    property prpConnectionString01: string read fprpConnectionString01;
    property prpFilenames: TStringList read FFilenames;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Inifiles,  TypInfo, Calls, Dialogs, Funktion;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** E_POA_Pruefbericht **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor E_POA_Pruefbericht.Create(const aText: string; aPollenanalyseSuchResult: TPollenanalyseSuchResult);
begin
  inherited Create(aText);
  fPollenanalyseSuchResult:= aPollenanalyseSuchResult;
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPollenanalyseData **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPollenanalyseData.DataModuleCreate(Sender: TObject);
var
  mFs : TFileStream;
  mData : array of Byte;
begin
  setConnectionString;
  FFilenames := TStringlist.Create;
//  mFs := TFileStream.Create('DAkkS ILAC 01.jpg',fmShareDenyNone or fmOpenRead);
//  try
//    SetLength(mData, mFs.Size);
//    mFs.ReadBuffer(mData[0],mFs.Size);
//    qrKonfig.Open;
//    qrKonfig.Insert();
//    qrKonfig.FieldByName('KopfLogoDateiname').Value := 'DAkkS ILAC 01.jpg';
//    qrKonfig.FieldByName('KopfLogo').Value := mData;
//    qrKonfig.FieldByName('KopfLogoGueltigAb').Value := now;
//    qrKonfig.Post;
//  finally
//    mFs.Free;
//  end;
end;

procedure TPollenanalyseData.DataModuleDestroy(Sender: TObject);
begin
  FFilenames.Free;
end;

procedure TPollenanalyseData.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
//  TMain.LogEvent('procedure TPollenanalyseData.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

function TPollenanalyseData.ExecuteQuery(aQuery : TADOQuery; aPara: TStringlist): Int64;
var
  mInt64: int64;
begin
  result := 0;
  try
    aQuery.Close;
    aQuery.sql.Clear;
    aQuery.sql.Add('select a.*, b.pi ');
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

    aQuery.Prepared := true;
    aQuery.Open;
    if not aQuery.IsEmpty then
      result := aQuery.FieldByName('ID').AsLargeInt;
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

class function TPollenanalyseData.StaticIsAbgeschlossen(aReferenz : Integer): Boolean;
var
  mPollenanalyseData : TPollenanalyseData;
begin
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  try
     result := mPollenanalyseData.LadeID(aReferenz,[], TStatus.Abgeschlossen) > 0;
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

class function TPollenanalyseData.LadePI(aReferenz : Cardinal): Int64;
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

function TPollenanalyseData.ladePI(aPara : TStringlist): Int64;
begin
  result := ExecuteQuery(qrPDF01,aPara);
end;

class function TPollenanalyseData.PoaExists(aID : Integer): Boolean;
var
  mPollenanalyseData : TPollenanalyseData;
begin
  mPollenanalyseData := TPollenanalyseData.Create(nil);
  try
     result := mPollenanalyseData.LadeID(aID,[], TStatus.Ohne) > 0;
  finally
    mPollenanalyseData.Free;
  end;
end;

class function TPollenanalyseData.PrepMultiPDF(aOwner: TComponent; aPara, aMeldungen : TStringlist): TShowPDF;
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
                                        [] // ZielTypen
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

class function TPollenanalyseData.PrepPDF(aOwner: TComponent; aPoaRef: Int64; aAnalyseNr : Integer; aSprachen : array of TSprache; aFileNames : TStrings = nil): TShowPDF;
var
  mPollenanalyseData : TPollenanalyseData;
  mPara : TStringList;
begin
  result := nil;
  mPara := TStringList.Create;
  mPollenanalyseData := TPollenanalyseData.Create(nil);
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
    mPollenanalyseData.Free;
  end;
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

procedure TPollenanalyseData.setConnectionString;
var
  mFilePath : string;
  mIniFile : TIniFile;
  //
  currEnvironment : string;
  tmpIniKey : string;
begin
  mFilePath := ExtractFilePath(ParamStr(0));
  mIniFile := TIniFile.Create(mFilePath + 'Ladis.ini');
  try
    //if Trim(mIniFile.ReadString('Ladis','Umgebung', '')) = 'Release' then
    //begin
    //  // Bei 'Release' mit der Echt-DB arbeiten
    //  FprpConnectionString01 := 'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=True;User ID=ladis;';
    //  FprpConnectionString01 := FprpConnectionString01 + 'Initial Catalog=LadisInSQL;Data Source=EDEUBREAPP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=False;Tag with column collation when possible=False';
    //end
    //else
    //begin
    //  // sonst mit Test-DB.
    //  FprpConnectionString01 := 'Provider=SQLOLEDB.1;Password=Winter2015!;Persist Security Info=True;User ID=ladis;';
    //  FprpConnectionString01 := FprpConnectionString01 + 'Initial Catalog=Test_Ladis;Data Source=EDEUBREAPP003\SQLBRE03;Use Procedure for Prepare=1;Auto Translate=True;Packet Size=4096;Workstation ID=ESEBREPC041;Use Encryption for Data=False;Tag with column collation when possible=False';
    //end;
    //
    //
    currEnvironment := mIniFile.ReadString('Ladis','Umgebung', '');
    FprpConnectionString01 := 'Provider=SQLOLEDB.1;Persist Security Info=True';
    tmpIniKey := Trim(mIniFile.ReadString(currEnvironment,'Password', ''));
    FprpConnectionString01 := FprpConnectionString01 + ';Password='+tmpIniKey;
    tmpIniKey := Trim(mIniFile.ReadString(currEnvironment,'User', ''));
    FprpConnectionString01 := FprpConnectionString01 + ';User ID='+tmpIniKey;
    tmpIniKey := Trim(mIniFile.ReadString(currEnvironment,'PollenCatalog', ''));
    FprpConnectionString01 := FprpConnectionString01 + ';Initial Catalog='+tmpIniKey;
    tmpIniKey := Trim(mIniFile.ReadString(currEnvironment,'DataSource', ''));
    FprpConnectionString01 := FprpConnectionString01 + ';Data Source='+tmpIniKey;
    FprpConnectionString01 := FprpConnectionString01 + ';Use Procedure for Prepare=1';
    FprpConnectionString01 := FprpConnectionString01 + ';Auto Translate=True';
    FprpConnectionString01 := FprpConnectionString01 + ';Packet Size=4096';
    FprpConnectionString01 := FprpConnectionString01 + ';Workstation ID=ESEBREPC041';
    FprpConnectionString01 := FprpConnectionString01 + ';Use Encryption for Data=False';
    FprpConnectionString01 := FprpConnectionString01 + ';Tag with column collation when possible=False';
    //
  finally
    mIniFile.Free;
  end;
end;

class function TPollenanalyseData.StaticGetPoaData(aReferenz : Cardinal; aStream : TMemoryStream; aSprachen : array of TSprache; aZielTyp : TZielTyp): Boolean;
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

class function TPollenanalyseData.StaticPruefVersion(aReferenz: Cardinal; out aMaxReferenz: Cardinal; aPI: Int64; aSprachen: array of TSprache; aZielTypen: array of TZielTyp): TPollenanalyseSuchResult;
var
  mPollenanalyseData : TPollenanalyseData;
  mMaxID, mID : Integer;
  mStream : TMemoryStream;
  mZielTyp: TZielTyp;
begin
  result := TPollenanalyseSuchResult.poaGefunden;
  aMaxReferenz := aReferenz;
  mStream := TMemoryStream.Create;
  mPollenanalyseData := TPollenanalyseData.Create(nil);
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
                          mZielTyp);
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













