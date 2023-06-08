unit uWirkstoffDocManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, Variants, uDatei, Typen, uWirkstoff, uException;

type
  EWirkstoff = class(ELadisException)
  end;

  TWirkstoffDocument = ( wsdNichtVorhanden, wsdVorhanden);
  TWirkstoffLoadMode = ( wslOhneDoc, wslMitDoc);
  TWirkstoffAktivMode = ( wsaNichtAktiv, wsaAktiv);

  TWirkstoffDocManager = class(TObject)
  private
    fDocProc: TADOStoredProc;
    fEigeneConnection: TADOConnection;
    fConnectionPtr: TADOConnection;
    fBrowSelectQuery: TADOQuery;
    fEntferneDokQuery: TADOQuery;
    fFindSelectQuery: TADOQuery;
    fDocSelectSql: TStringList;
    fDocWhereSql: TStringList;
    fMsgWin: Integer;
    fDocument: TMemoryStream;
    fShowAfterPost: Boolean;
    procedure PrepDocAktivWhereSql;
    procedure PrepDocIdWhereSql;
    procedure PrepDocNameWhereSql(aSqlWhereTyp: TSqlWhereTyp = swtGenau; aLaenge: Integer = 0);
    procedure PrepSelectSql(aMitDokument: TWirkstoffLoadMode = wslOhneDoc);
    function LadeDoc(aQuery: TADOQuery; aID: Integer; const aName: string; aOrderFields: array of string; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
    procedure OnBeforePost(DataSet: TDataSet);
    procedure OnAfterOpen(DataSet: TDataSet);
    procedure OnNewRecord(DataSet: TDataSet);
    procedure AktivGetText(Sender: TField; var Text: String;DisplayText: Boolean);
    procedure DocumentGetText(Sender: TField; var Text: String;DisplayText: Boolean);
    procedure GueligAbGetText(Sender: TField; var Text: String;DisplayText: Boolean);
    procedure BrowSelectQueryDeleteError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
    function CheckDeleteError(const aErrorMessage: string): Boolean;
  public
    constructor Create(aMsgWin: Integer; aConnection: TAdoConnection = nil); reintroduce;
    destructor Destroy; override;
    function FindDoc(aID: Integer; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean; overload;
    function FindDoc(aID: Integer; out aName: string; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean; overload;
    //1 Partiale-Suche (Name like 'abc%') des Wirkstoffes mit Namen.
    function FindDoc(const aSuchName: string; out aListe: TWirkstoffListe; aSqlWhereTyp: TSqlWhereTyp; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean; overload;
    function LadeDocuments(aDatasource: TDataSource = nil): Boolean;
    class function StaticFindDoc(const aSuchName: string; out aListe: TWirkstoffListe; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean; static;
    class procedure StaticShowDoc(aOwner: TComponent; aID: Integer); static;
    procedure ShowDoc(aOwner: TComponent; aID: Integer);
    procedure DokumentEntfernen(aID: Integer);
    procedure SaveDocToFile(aID: Integer; const aDateiname: string);
    function LadeDocStream(aID: Integer; aDocStream: TMemoryStream; aSprache: TSprache; aZielTyp: TZielTyp): Boolean;
    class function StaticLadeDocStream(aID: Integer; aDocStream: TMemoryStream; aSprache: TSprache; aZielTyp: TZielTyp): Boolean; static;
    property Document: TMemoryStream read fDocument;
    property ShowAfterPost: Boolean read fShowAfterPost write fShowAfterPost;
  end;

const
  cWirkstoffDocument : array[TWirkstoffDocument] of string[15] = ('Nicht vorhanden', 'Vorhanden');


implementation

uses Calls, uShowPDF, dDB;

{
*********************************************************************************************************************************************************************************************************************************************** TWirkstoffDocManager ***********************************************************************************************************************************************************************************************************************************************
}
constructor TWirkstoffDocManager.Create(aMsgWin: Integer; aConnection: TAdoConnection = nil);
begin
  inherited Create;
  fEigeneConnection := TADOConnection.Create(nil);
  fEigeneConnection.LogInPrompt := false;
  fEigeneConnection.ConnectionString := DataDB.MainCon.ConnectionString;

  if Assigned(aConnection)
  then fConnectionPtr := aConnection
  else fConnectionPtr := fEigeneConnection;

  if(not fConnectionPtr.Connected)
  then begin
    try
      fConnectionPtr.Open;
    except
      on E:Exception
      do raise ELadisException.Create('TMitarbeiterVerwaltung.Create'+#13#10+E.Message);
    end;
  end;


  fDocWhereSql := TStringList.Create();
  fDocSelectSql := TStringList.Create();
  // Select-Query
  fBrowSelectQuery := TADOQuery.Create(nil);
  fBrowSelectQuery.Connection := fConnectionPtr;
  fBrowSelectQuery.Prepared := true;
  fBrowSelectQuery.BeforePost := OnBeforePost;
  fBrowSelectQuery.AfterOpen := OnAfterOpen;
  fBrowSelectQuery.OnNewRecord := onNewRecord;
  fBrowSelectQuery.OnDeleteError := BrowSelectQueryDeleteError;

  // Insert / Update - Procedure
  fDocProc := TADOStoredProc.Create(nil);
  fDocProc.Connection:=  fConnectionPtr;
  fDocProc.ProcedureName  := 'prcWirkStoff';
  fDocProc.Parameters.Refresh;
  fDocProc.Prepared := true;

  fMsgWin := aMsgWin;
  fDocument := TMemoryStream.Create();

  fFindSelectQuery := TADOQuery.Create(nil);
  fFindSelectQuery.Connection:=  fConnectionPtr;
  fFindSelectQuery.Prepared := true;

  fEntferneDokQuery := TADOQuery.Create(nil);
  fEntferneDokQuery.Connection:=  fConnectionPtr;
  fEntferneDokQuery.Sql.Add('update Wirkstoff_V set Document = null where ID = :ID');
  fEntferneDokQuery.Prepared := true;
end;

destructor TWirkstoffDocManager.Destroy;
begin
  FreeAndNil(fEigeneConnection);
  FreeAndNil(fEntferneDokQuery);
  FreeAndNil(fFindSelectQuery);
  FreeAndNil(fDocument);
  FreeAndNil(fBrowSelectQuery);
  FreeAndNil(fDocProc);
  FreeAndNil(fDocWhereSql);
  FreeAndNil(fDocSelectSql);
  inherited Destroy;
end;

procedure TWirkstoffDocManager.AktivGetText(Sender: TField; var Text: String;DisplayText: Boolean);
begin
  Text := '';
end;

procedure TWirkstoffDocManager.BrowSelectQueryDeleteError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
begin
  Action := TDataAction.daAbort;
  if not CheckDeleteError(E.Message) then
    Action := TDataAction.daFail;
end;

function TWirkstoffDocManager.CheckDeleteError(const aErrorMessage: string): Boolean;
begin
  result := true;
  if(Pos('constraint "FK_WirkstoffAnalyse_Wirkstoff"',aErrorMessage) > 0)then
    LadisMessage('Löschen ist nicht möglich, weil der Datensatz in mindestens einer Analyse referenziert wird!')
  else if(Pos('constraint "FK_WirkstoffProbenAnalyse_Wirkstoff"',aErrorMessage) > 0)then
    LadisMessage('Löschen ist nicht möglich, weil der Datensatz in mindestens einer Proben-Analyse referenziert wird!')
  else
    result := false;
end;

procedure TWirkstoffDocManager.DocumentGetText(Sender: TField; var Text: String;DisplayText: Boolean);
begin
  Text := cWirkstoffDocument[TWirkstoffDocument(Sender.AsInteger)];
end;

procedure TWirkstoffDocManager.DokumentEntfernen(aID: Integer);
var
s : string;
begin
  fEntferneDokQuery.Parameters.ParamByName('ID').Value := aID;
  try
    fEntferneDokQuery.ExecSQL;
  except
    on E: Exception do begin
      if not CheckDeleteError(E.Message) then
        raise;
    end;
  end;
  PostMessage(fMsgWin, cOnAfterWirkstoffPosted, aID, 0);
end;

function TWirkstoffDocManager.FindDoc(aID: Integer; out aName: string; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
begin
  aName := '';
  fDocWhereSql.Clear;
  PrepDocIdWhereSql;
  PrepDocAktivWhereSql;
  if LadeDoc(fFindSelectQuery,aID, '', [], aAktiv, aMitDokument) then begin
    aName := fFindSelectQuery.FieldByName('Name').AsString;
    result := true;
  end //if
  else
    result := false;
end;

function TWirkstoffDocManager.FindDoc(aID: Integer; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
var
  mDummy: string;
begin
  result := FindDoc(aID, mDummy, aAktiv, aMitDokument);
end;

//1 Partiale-Suche (Name like 'abc%') des Wirkstoffes mit Namen.
function TWirkstoffDocManager.FindDoc(const aSuchName: string; out aListe: TWirkstoffListe; aSqlWhereTyp: TSqlWhereTyp; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
var
  mWirkstoff : TWirkstoff;
  mSuchName : string;
begin
  aListe.Clear;
  fDocWhereSql.Clear;
  mSuchName := Trim(aSuchName);
  if (aSqlWhereTyp = TSqlWhereTyp.swtPartialStartEx) then begin
    // Die Laenge des Such-Namens muss um eins erhoeht werden.
    // Denn in der DB kann folgendes vorhanden sein:
    // Name = "10 - w01"
    // Name = "10- w02"
    // Name = "100 - w03"
    // Name = "100- w04"
    // aSuchName ist "10" und der Anwender moechte, das dieser Datensatz geladen wird: Name = "10 - w01"
    // Mit einer "like"Abfrage findet die DB alle 4 Datensaetze.
    // Mit dieser Abfrage "Left(Name,Length(aSuchName)) findet die DB auch alle 4 Datensaetze.
    // Mit dieser Abfrage "Left(Name,Length(aSuchName) + 1 ) findet die DB den richtigen Datensatz -> Name = "10 - w01"
    PrepDocNameWhereSql(swtPartialStartEx,Length(mSuchName) + 1);
  end
  else begin
    // Normale "like" Abfrage
    PrepDocNameWhereSql(swtPartialStart);
    mSuchName := mSuchName + '%';
  end;

  PrepDocAktivWhereSql;
  if LadeDoc(fFindSelectQuery, 0, mSuchName, [], aAktiv, aMitDokument) then begin
    fFindSelectQuery.First;
    while not fFindSelectQuery.Eof do begin
      mWirkstoff := TWirkstoff.Create;
      mWirkstoff.ID := fFindSelectQuery.FieldByName('ID').AsInteger;
      mWirkstoff.Name := fFindSelectQuery.FieldByName('Name').AsString;
      aListe.Add(mWirkstoff);
      fFindSelectQuery.Next;
    end;
  end; //if
  result := (aListe.Count > 0);
end;

procedure TWirkstoffDocManager.GueligAbGetText(Sender: TField; var Text: String;DisplayText: Boolean);
begin
  if (Sender.AsDateTime > 0) then
    Text := FormatDateTime(TDateTimeField(Sender).DisplayFormat,Sender.AsDateTime)
  else
    Text := '';
end;

function TWirkstoffDocManager.LadeDoc(aQuery: TADOQuery; aID: Integer; const aName: string; aOrderFields: array of string; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
var
  mPara : TParameter;
  I: Integer;
  mName : string;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      PrepSelectSql(aMitDokument);
      aQuery.Sql.Clear;
      aQuery.Sql.AddStrings(fDocSelectSql);
      aQuery.Sql.AddStrings(fDocWhereSql);

      if (Length(aOrderFields) > 0) then begin
        aQuery.Sql.Add('order by');
        for I := 0 to Length(aOrderFields)-1 do begin
          if(i < Length(aOrderFields)-1)then
            aQuery.Sql.Add(aOrderFields[i] + ',')
          else
            aQuery.Sql.Add(aOrderFields[i]);
        end;
      end;

      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('ID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aID;
      end;

      mPara := aQuery.Parameters.FindParam('NAME');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aName;
      end;

      mPara := aQuery.Parameters.FindParam('Aktiv');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := Integer(aAktiv);
      end;

      aQuery.Open;

      result := not aQuery.IsEmpty;
    except
      on E : Exception do
        raise Exception.CreateFmt('TWirkstoffManager.LadeDoc'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

function TWirkstoffDocManager.LadeDocStream(aID: Integer; aDocStream: TMemoryStream; aSprache: TSprache; aZielTyp: TZielTyp): Boolean;
begin
  result := false;
  aDocStream.Clear;
  fDocWhereSql.Clear;
  PrepDocIdWhereSql;
  PrepDocAktivWhereSql;
  if LadeDoc(fFindSelectQuery,aID, '', [], TWirkstoffAktivMode.wsaAktiv, TWirkstoffLoadMode.wslMitDoc)then begin
    aDocStream.LoadFromStream(TADOBlobStream.Create(fFindSelectQuery.FieldByName('Document') as TBlobField, bmRead));
    result := aDocStream.Size > 0;
  end; //if
end;

function TWirkstoffDocManager.LadeDocuments(aDatasource: TDataSource = nil): Boolean;
begin
  fDocWhereSql.Clear;
  result := LadeDoc(fBrowSelectQuery, 0,'', ['Name']);

  if Assigned(aDatasource) then
    aDatasource.Dataset := fBrowSelectQuery;
end;

procedure TWirkstoffDocManager.OnAfterOpen(DataSet: TDataSet);
begin
  TDateTimeField(Dataset.FieldByName('GueltigAb')).DisplayFormat := 'dd.mm.yyyy';
  Dataset.FieldByName('GueltigAb').OnGetText := GueligAbGetText;
  Dataset.FieldByName('DocumentVorhanden').OnGetText := DocumentGetText;
  Dataset.FieldByName('Aktiv').OnGetText := AktivGetText;
end;

procedure TWirkstoffDocManager.OnBeforePost(DataSet: TDataSet);
var
  mSavedDocStream : TMemoryStream;
begin
  if(Trim(Dataset.FieldByName('Name').AsString) = '')then
    raise EWirkstoff.Create('Name ist nicht gesetzt!');

  mSavedDocStream := TMemoryStream.Create;
  try
    if (Dataset.State = dsEdit) then
      fDocProc.Parameters.ParamByName('@ID').Value := Dataset.FieldByName('ID').AsInteger
    else begin
      fDocProc.Parameters.ParamByName('@ID').Value := null;
    end;

    fDocProc.Parameters.ParamByName('@AngelegtVon').Value := Dataset.FieldByName('AngelegtVon').AsString;

    fDocProc.Parameters.ParamByName('@Name').Value := Dataset.FieldByName('Name').AsString;
    fDocProc.Parameters.ParamByName('@Aktiv').Value := Dataset.FieldByName('Aktiv').AsInteger;
    fDocProc.Parameters.ParamByName('@GueltigAb').Value := Dataset.FieldByName('GueltigAb').AsDateTime;
    fDocProc.Parameters.ParamByName('@ReturnID').Value := null;

    if FindDoc(Dataset.FieldByName('ID').AsInteger,TWirkstoffAktivMode.wsaAktiv, TWirkstoffLoadMode.wslMitDoc) then
      TBlobField(fFindSelectQuery.FieldByName('Document')).SaveToStream(mSavedDocStream);

    if (Document.Size = 0) then begin
      if(mSavedDocStream.Size = 0)then
        fDocProc.Parameters.ParamByName('@Document').Value := null
      else
        fDocProc.Parameters.ParamByName('@Document').LoadFromStream(mSavedDocStream, ftBlob);
    end
    else
      fDocProc.Parameters.ParamByName('@Document').LoadFromStream(Document, ftBlob);

    Document.Clear;
    fDocProc.ExecProc;
    PostMessage(fMsgWin, cOnAfterWirkstoffPosted, fDocProc.Parameters.ParamByName('@ReturnID').Value, 0);
    raise EStill.Create();
  finally
    mSavedDocStream.Free;
  end;
end;

procedure TWirkstoffDocManager.OnNewRecord(DataSet: TDataSet);
begin
  DataSet['Aktiv'] := 1;
  DataSet['AngelegtVon'] := Calls.ZugriffKomplettName;
  DataSet['AngelegtAm'] := now;
end;

procedure TWirkstoffDocManager.PrepDocAktivWhereSql;
begin
  fDocWhereSql.Add('and Aktiv = :Aktiv');
end;

procedure TWirkstoffDocManager.PrepDocIdWhereSql;
begin
  fDocWhereSql.Add('and ID = :ID');
end;

procedure TWirkstoffDocManager.PrepDocNameWhereSql(aSqlWhereTyp: TSqlWhereTyp = swtGenau; aLaenge: Integer = 0);
begin
  if (aSqlWhereTyp = swtGenau) then
     fDocWhereSql.Add('and Name = :Name')
  else if (aSqlWhereTyp = swtPartialStartEx) then
    fDocWhereSql.Add(Format('and Left(Name,%d) = :Name',[aLaenge]))
  else
    fDocWhereSql.Add('and Name like :Name');
end;

procedure TWirkstoffDocManager.PrepSelectSql(aMitDokument: TWirkstoffLoadMode = wslOhneDoc);
begin
  fDocSelectSql.Clear;
  fDocSelectSql.Add('SELECT ID');
  fDocSelectSql.Add('      ,Aktiv');
  fDocSelectSql.Add('      ,GueltigAb');
  fDocSelectSql.Add('      ,AngelegtAm');
  fDocSelectSql.Add('      ,AngelegtVon');
  fDocSelectSql.Add('      ,Name');
  fDocSelectSql.Add('      ,DocumentVorhanden');

  if (aMitDokument = TWirkstoffLoadMode.wslMitDoc) then
    fDocSelectSql.Add('      ,Document');

  fDocSelectSql.Add('FROM Wirkstoff_V');
  fDocSelectSql.Add('where 1=1');
end;

procedure TWirkstoffDocManager.SaveDocToFile(aID: Integer; const aDateiname: string);
begin
  if not FindDoc(aID,TWirkstoffAktivMode.wsaAktiv,TWirkstoffLoadMode.wslMitDoc) or (TBlobField(fFindSelectQuery.FieldByName('Document')).BlobSize <= 0) then begin
    LadisMessage('Kein Formular in Datenbank vorhanden!');
    exit;
  end;

 TBlobField(fFindSelectQuery.FieldByName('Document')).SaveToFile(aDateiname);
end;

procedure TWirkstoffDocManager.ShowDoc(aOwner: TComponent; aID: Integer);
const
  cDateiLoeschen = true;
var
  mTmpDateiListe : TStringlist;
  mTmpDatei : string;
  mGefunden : Boolean;
begin
  if fBrowSelectQuery.State in [dsInsert,dsEdit] then begin
    fShowAfterPost := true;
    fBrowSelectQuery.Post;
  end;

  fShowAfterPost := false;
  mGefunden := FindDoc(aID,TWirkstoffAktivMode.wsaAktiv, TWirkstoffLoadMode.wslMitDoc);

  if not mGefunden or (TBlobField(fFindSelectQuery.FieldByName('Document')).BlobSize <= 0) then begin
    if not mGefunden then
      LadisMessage('Keine Wirkstoffe vorhanden!')
    else
      LadisMessage('Für die Wirkstoffe ist kein Formular in der DB hinterlegt!');

    exit;
  end;

  mTmpDateiListe := TStringlist.Create;
  try
    mTmpDatei := TDatei.StaticUniqueFileName(IncludeTrailingPathDelimiter(GetUserDocumentFolder),'Wirkstoff','PDF', TUniqueFileTyp.uqfDateTime);
    mTmpDateiListe.Add(mTmpDatei);
    TBlobField(fFindSelectQuery.FieldByName('Document')).SaveToFile(mTmpDatei);
    TShowPDF.Prepare(aOwner,mTmpDateiListe,cDateiLoeschen, 'Wirkstoff - ' + fFindSelectQuery.FieldByName('Name').AsString).Show;
  finally
    mTmpDateiListe.Free;
  end;
end;

class function TWirkstoffDocManager.StaticFindDoc(const aSuchName: string; out aListe: TWirkstoffListe; aAktiv: TWirkstoffAktivMode = wsaAktiv; aMitDokument: TWirkstoffLoadMode = wslOhneDoc): Boolean;
var
  mWirkstoffDocManager: TWirkstoffDocManager;
begin
  mWirkstoffDocManager:= TWirkstoffDocManager.Create( 0);
  try
    result := false;
    // Zunaechst mit spezieller Such-Methodik (TSqlWhereTyp.swtPartialStartEx) den Daten zufinden. (Siehe "FindDoc")
    if mWirkstoffDocManager.FindDoc(aSuchName, aListe, TSqlWhereTyp.swtPartialStartEx, aAktiv, aMitDokument) then
      result := true
    else
      // Mit der speziellen Such-Methodik konnten die Daten nicht gefunden werden.
      // Daher jetzt mit "TSqlWhereTyp.swtPartialStart" suchen. (Siehe "FindDoc")
      result := mWirkstoffDocManager.FindDoc(aSuchName, aListe, TSqlWhereTyp.swtPartialStart, aAktiv, aMitDokument);
  finally
    mWirkstoffDocManager.Free;
  end;
end;

class function TWirkstoffDocManager.StaticLadeDocStream(aID: Integer; aDocStream: TMemoryStream; aSprache: TSprache; aZielTyp: TZielTyp): Boolean;
var
  mWirkstoffDocManager: TWirkstoffDocManager;
begin
  mWirkstoffDocManager := TWirkstoffDocManager.Create(0);
  try
    result := mWirkstoffDocManager.LadeDocStream( aID, aDocStream, aSprache, aZielTyp);
  finally
    mWirkstoffDocManager.Free;
  end;
end;

class procedure TWirkstoffDocManager.StaticShowDoc(aOwner: TComponent; aID: Integer);
var
  mWirkstoffDocManager: TWirkstoffDocManager;
begin
  mWirkstoffDocManager:= TWirkstoffDocManager.Create(0);
  try
    mWirkstoffDocManager.ShowDoc(aOwner,aID);
  finally
    mWirkstoffDocManager.Free;
  end;
end;






end.
