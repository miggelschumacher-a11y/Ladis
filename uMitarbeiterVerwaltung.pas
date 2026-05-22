unit uMitarbeiterVerwaltung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uDocumentTyp, uNummernliste;

type
  TMitarbeiterVerwaltung = class(TInterfacedObject)
  private
    fMitarbeiterOrdnerSelectQuery: TADOQuery;
    fMitarbeiterOrdnerSelectSql: TStringlist;
    fMitarbeiterOrdnerWhereSql: TStringlist;
    fEigeneConnection: TAdoConnection;
    //1 Es wird keine Instanz erzeugt
    fConnectionPtr: TAdoConnection;
    function LadeMitarbeiterOrdnerPrim(aMitarbeiterNr: Integer; aDocumentTyp: TDocumentTyp; aAutoCloseDataset: Boolean = false): Boolean;
    procedure PrepFormularTypWhereSql;
    procedure PrepMitarbeiterNrWhereSql;
  public
    constructor Create(aConnection: TAdoConnection = nil); reintroduce;
    destructor Destroy; override;
    procedure FormularGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure FormularSetText(Sender: TField; const Text: string);
    /// Gibt zurueck, ob Autosave fuer "aDocumentTyp" aktiv ist.
    /// Wenn ja, wird der AutoSave-Ordner fuer "aDocumentTyp" des Mitarbeiters gesetzt.
    function MitarbeiterAutoDoc(aMitarbeiterNr: Integer; aDocumentTyp: TDocumentTyp; out aAutoSaveOrdner: string): Boolean;
    /// Gibt zurueck, ob Autosave fuer Pruefberichte aktiv ist.
    /// Wenn ja, wird der AutoSave-Ordner fuer Pruefberichte des Mitarbeiters gesetzt.
    function MitarbeiterAutoPB(aMitarbeiterNr: Integer; out aAutoSaveOrdner: string): Boolean;
    class function StaticMitarbeiterAutoPB(aMitarbeiterNr: Integer; out aAutoSaveOrdner: string; aConnection: TAdoConnection = nil): Boolean;
    /// Laedt den AutoSave-Ordner fuer Pruefberichte des Mitarbeiters.
    /// Es wird nicht geprueft ob Autosave fuer Pruefberichte aktiv ist.
    function MitarbeiterOrdnerPB(aMitarbeiterNr: Integer): string;
    class function StaticMitarbeiterOrdnerPB(aMitarbeiterNr: Integer; aConnection: TAdoConnection = nil): string;
    function LadeMitarbeiterOrdner(aMitarbeiterNr: Integer): TDataset; overload;
    procedure LadeMitarbeiterOrdner(aMitarbeiterNr: Integer; aDatasource: TDataSource); overload;
    /// Uebertragen der Daten aus "aDataset", das ein ClientDataset ist,in die DB.
    /// Es wird sozusagen im "Cached-Update-Modus" verfahren.
    /// Zusaetzlich wird eine Liste der Datensaetze, die aus "aDataset" geloescht wurden, uebergeben.
    /// Diese Liste beinhaltet lediglich die IDs der Datensaetze, die aus der DB geloescht werden sollen.
    /// "fMitarbeiterOrdnerSelectQuery" und "aDataset" muessen geoeffnet sein!
    procedure SaveMitarbeiterOrdnerToDB(aDataset: TDataset; aLoeschListe: TNummernliste);
    property MitarbeiterOrdnerSelectQuery: TADOQuery read fMitarbeiterOrdnerSelectQuery;
  end;


implementation

uses Math, Variants, dDB, uException;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TMitarbeiterVerwaltung ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TMitarbeiterVerwaltung.Create(aConnection: TAdoConnection = nil);
begin
  inherited Create;
  fEigeneConnection := TAdoConnection.Create(nil);
  fEigeneConnection.LoginPrompt := false;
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

  fMitarbeiterOrdnerSelectQuery := TADOQuery.Create(nil);
  fMitarbeiterOrdnerSelectQuery.Connection := fConnectionPtr;
  fMitarbeiterOrdnerSelectQuery.Prepared := true;

  fMitarbeiterOrdnerWhereSql := TStringList.Create();

  fMitarbeiterOrdnerSelectSql := TStringList.Create();
  fMitarbeiterOrdnerSelectSql.Add('select');
  fMitarbeiterOrdnerSelectSql.Add('ID');
  fMitarbeiterOrdnerSelectSql.Add(',AngelegtAm');
  fMitarbeiterOrdnerSelectSql.Add(',AngelegtVon');
  fMitarbeiterOrdnerSelectSql.Add(',Ordner');
  fMitarbeiterOrdnerSelectSql.Add(',MitArbeiterNr');
  fMitarbeiterOrdnerSelectSql.Add(',Formular');
  fMitarbeiterOrdnerSelectSql.Add(',Aktiv');
  fMitarbeiterOrdnerSelectSql.Add('FROM AutoPDF_V');
  fMitarbeiterOrdnerSelectSql.Add('where 1=1');
end;

destructor TMitarbeiterVerwaltung.Destroy;
begin
  FreeAndNil(fEigeneConnection);
  FreeAndNil(fMitarbeiterOrdnerSelectSql);
  FreeAndNil(fMitarbeiterOrdnerWhereSql);
  FreeAndNil(fMitarbeiterOrdnerSelectQuery);
  inherited Destroy;
end;

procedure TMitarbeiterVerwaltung.FormularGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  if (Sender.Value <> Variants.Null)
  and Math.InRange(Integer(Sender.Value),Integer(Low(TDocumentTyp)),Integer(High(TDocumentTyp)))then
    Text := cDocumentTyp[TDocumentTyp(Sender.Value)];
end;

procedure TMitarbeiterVerwaltung.FormularSetText(Sender: TField; const Text: string);
begin
  Sender.Value := Integer(TDocumentTypHelper.StaticErmittleDocumentTyp(Text));
end;

function TMitarbeiterVerwaltung.LadeMitarbeiterOrdner(aMitarbeiterNr: Integer): TDataset;
begin
  fMitarbeiterOrdnerWhereSql.Clear;
  PrepMitarbeiterNrWhereSql;
  LadeMitarbeiterOrdnerPrim(aMitarbeiterNr, docDummy);
  result := fMitarbeiterOrdnerSelectQuery;
end;

procedure TMitarbeiterVerwaltung.LadeMitarbeiterOrdner(aMitarbeiterNr: Integer; aDatasource: TDataSource);
begin
  fMitarbeiterOrdnerWhereSql.Clear;
  PrepMitarbeiterNrWhereSql;
  LadeMitarbeiterOrdnerPrim(aMitarbeiterNr, docDummy);
  aDatasource.DataSet := fMitarbeiterOrdnerSelectQuery;
end;

function TMitarbeiterVerwaltung.LadeMitarbeiterOrdnerPrim(aMitarbeiterNr: Integer; aDocumentTyp: TDocumentTyp; aAutoCloseDataset: Boolean = false): Boolean;
var
  mPara : TParameter;
begin
  fMitarbeiterOrdnerSelectQuery.Sql.Clear;
  fMitarbeiterOrdnerSelectQuery.Sql.AddStrings(fMitarbeiterOrdnerSelectSql);
  fMitarbeiterOrdnerSelectQuery.Sql.AddStrings(fMitarbeiterOrdnerWhereSql);

  mPara := fMitarbeiterOrdnerSelectQuery.Parameters.FindParam('MitArbeiterNr');
  if Assigned(mPara) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aMitArbeiterNr;
  end;

  mPara := fMitarbeiterOrdnerSelectQuery.Parameters.FindParam('DocumentTyp');
  if Assigned(mPara) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aDocumentTyp;
  end;

  fMitarbeiterOrdnerSelectQuery.Open;
  fMitarbeiterOrdnerSelectQuery.FieldByName('Formular').OnGetText := FormularGetText;
  fMitarbeiterOrdnerSelectQuery.FieldByName('Formular').OnSetText := FormularSetText;
  fMitarbeiterOrdnerSelectQuery.FieldByName('Formular').Required := true;
  fMitarbeiterOrdnerSelectQuery.FieldByName('MitarbeiterNr').Required := true;
  fMitarbeiterOrdnerSelectQuery.FieldByName('Ordner').Required := true;

  result := not fMitarbeiterOrdnerSelectQuery.IsEmpty;
  if aAutoCloseDataset then
    fMitarbeiterOrdnerSelectQuery.Close;
end;

/// Gibt zurueck, ob Autosave fuer "aDocumentTyp" aktiv ist.
/// Wenn ja, wird der AutoSave-Ordner fuer "aDocumentTyp" des Mitarbeiters gesetzt.
function TMitarbeiterVerwaltung.MitarbeiterAutoDoc(aMitarbeiterNr: Integer; aDocumentTyp: TDocumentTyp; out aAutoSaveOrdner: string): Boolean;
begin
  aAutoSaveOrdner := '';
  fMitarbeiterOrdnerWhereSql.Clear;
  PrepMitarbeiterNrWhereSql;
  PrepFormularTypWhereSql;
  // Ist der Mitarbeiter mit "aDocumentTyp" vorhanden?
  if not LadeMitarbeiterOrdnerPrim(aMitarbeiterNr, aDocumentTyp) then begin
    // Der Mitarbeiter ist nicht vorhanden.
    result := false;
    exit;
  end;

  // Der Mitarbeiter ist vorhanden.
  // Ist der automatische Versand fuer "aDocumentTyp" bei dem Mitarbeiter aktiv?
  if(Boolean(fMitarbeiterOrdnerSelectQuery.FieldByName('Aktiv').AsInteger) = false)then begin
    // Der automatische Versand der Pruefberichte bei dem Mitarbeiter ist nicht aktiv.
    result := false;
    exit;
  end;

  // Der automatische Versand fuer "aDocumentTyp" ist bei dem Mitarbeiter aktiv.
  aAutoSaveOrdner := fMitarbeiterOrdnerSelectQuery.FieldByName('Ordner').AsString;
  result := true;
end;

/// Gibt zurueck, ob Autosave fuer Pruefberichte aktiv ist.
/// Wenn ja, wird der AutoSave-Ordner fuer Pruefberichte des Mitarbeiters gesetzt.
function TMitarbeiterVerwaltung.MitarbeiterAutoPB(aMitarbeiterNr: Integer; out aAutoSaveOrdner: string): Boolean;
begin
  result := MitarbeiterAutoDoc(aMitArbeiterNr, TDocumentTyp.docPruefbericht, aAutoSaveOrdner);
end;

/// Laedt den AutoSave-Ordner fuer Pruefberichte des Mitarbeiters.
/// Es wird nicht geprueft ob Autosave fuer Pruefberichte aktiv ist.
function TMitarbeiterVerwaltung.MitarbeiterOrdnerPB(aMitarbeiterNr: Integer): string;
begin
  if LadeMitarbeiterOrdnerPrim(aMitarbeiterNr, TDocumentTyp.docPruefbericht) then
    result := fMitarbeiterOrdnerSelectQuery.FieldByName('Ordner').AsString
  else
    result := '';
end;

procedure TMitarbeiterVerwaltung.PrepFormularTypWhereSql;
begin
  fMitarbeiterOrdnerWhereSql.Add('and Formular = :DocumentTyp');
end;

procedure TMitarbeiterVerwaltung.PrepMitarbeiterNrWhereSql;
begin
  fMitarbeiterOrdnerWhereSql.Add('and MitArbeiterNr = :MitArbeiterNr');
end;

/// Uebertragen der Daten aus "aDataset", das ein ClientDataset ist,in die DB.
/// Es wird sozusagen im "Cached-Update-Modus" verfahren.
/// Zusaetzlich wird eine Liste der Datensaetze, die aus "aDataset" geloescht wurden, uebergeben.
/// Diese Liste beinhaltet lediglich die IDs der Datensaetze, die aus der DB geloescht werden sollen.
/// "fMitarbeiterOrdnerSelectQuery" und "aDataset" muessen geoeffnet sein!
procedure TMitarbeiterVerwaltung.SaveMitarbeiterOrdnerToDB(aDataset: TDataset; aLoeschListe: TNummernliste);
var
  I: Integer;
begin
  aDataset.DisableControls;
  try
    for I := 0 to aLoeschListe.Count-1 do
    begin
      fMitarbeiterOrdnerSelectQuery.First;
      if fMitarbeiterOrdnerSelectQuery.Locate('ID',aLoeschListe.Items[i], []) then
        fMitarbeiterOrdnerSelectQuery.Delete;
    end;

    aDataset.First;
    while not aDataset.Eof do begin
      if not fMitarbeiterOrdnerSelectQuery.Locate('MitArbeiterNr;Formular'
                                             ,VarArrayOf([aDataset.FieldByName('MitArbeiterNr').AsInteger,
                                                          aDataset.FieldByName('Formular').AsInteger])
                                             ,[]) then
      begin
        fMitarbeiterOrdnerSelectQuery.Insert;
        fMitarbeiterOrdnerSelectQuery['MitArbeiterNr'] := aDataset.FieldByName('MitArbeiterNr').AsInteger;
        fMitarbeiterOrdnerSelectQuery['Formular'] := aDataset.FieldByName('Formular').AsInteger;
        fMitarbeiterOrdnerSelectQuery['AngelegtVon'] := aDataset.FieldByName('AngelegtVon').AsString;
      end
      else
        fMitarbeiterOrdnerSelectQuery.Edit;

      fMitarbeiterOrdnerSelectQuery['Ordner'] := aDataset.FieldByName('Ordner').AsString;
      fMitarbeiterOrdnerSelectQuery['Aktiv'] := Integer(aDataset.FieldByName('IsAktiv').AsBoolean);
      fMitarbeiterOrdnerSelectQuery.Post;
      aDataset.Next;
    end;
  finally
    aDataset.EnableControls;
  end;
end;

class function TMitarbeiterVerwaltung.StaticMitarbeiterAutoPB(aMitarbeiterNr: Integer; out aAutoSaveOrdner: string; aConnection: TAdoConnection = nil): Boolean;
var
  mMitarbeiterVerwaltung: TMitarbeiterVerwaltung;
begin
  mMitarbeiterVerwaltung := TMitarbeiterVerwaltung.Create(aConnection);
  try
    result := mMitarbeiterVerwaltung.MitarbeiterAutoPB(aMitarbeiterNr, aAutoSaveOrdner);
  finally
    mMitarbeiterVerwaltung.Free;
  end;
end;

class function TMitarbeiterVerwaltung.StaticMitarbeiterOrdnerPB(aMitarbeiterNr: Integer; aConnection: TAdoConnection = nil): string;
var
  mMitarbeiterVerwaltung: TMitarbeiterVerwaltung;
begin
  mMitarbeiterVerwaltung := TMitarbeiterVerwaltung.Create(aConnection);
  try
    result := mMitarbeiterVerwaltung.MitarbeiterOrdnerPB(aMitarbeiterNr);
  finally
    mMitarbeiterVerwaltung.Free;
  end;
end;





end.
