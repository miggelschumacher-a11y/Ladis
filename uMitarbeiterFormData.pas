unit uMitarbeiterFormData;

interface

uses
  System.SysUtils, System.Classes, Data.DB, JvMemoryDataset, uMitarbeiterVerwaltung, Datasnap.DBClient, uNummernliste;

type
  TMitarbeiterFormData = class(TDataModule)
    mdMitarbeiterOrdner: TClientDataSet;
    procedure mdMitarbeiterOrdnerPostError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
    procedure mdMitarbeiterOrdnerBeforeDelete(DataSet: TDataSet);
  private
    fMitarbeiterVerwaltung: TMitarbeiterVerwaltung;
    {{
    Zur Aufnahme der IDs der gelöschten Daten aus dem ClientDataset.
    Beim Speichern in die DB werden die Datensaetze, die den IDs aus Liste ensprechen, geloescht.
    }
    fLoeschliste: TNummernliste;
  public
    constructor Create(aOwner: TComponent; const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    procedure LadeMitarbeiter(aNummer: Integer);
    procedure SaveToDB;
    procedure CopyFromDB;
  end;

implementation

uses Calls, Typen;

{
*********************************************************************************************************************************************************************************************************************************************** TMitarbeiterFormData ***********************************************************************************************************************************************************************************************************************************************
}
constructor TMitarbeiterFormData.Create(aOwner: TComponent; const aConnectionString: string);
begin
  inherited Create(aOwner);
  fMitarbeiterVerwaltung := TMitarbeiterVerwaltung.Create(aConnectionString);
  fLoeschliste := TNummernliste.Create();
end;

destructor TMitarbeiterFormData.Destroy;
begin
  FreeAndNil(fLoeschliste);
  FreeAndNil(fMitarbeiterVerwaltung);
  inherited Destroy;
end;

procedure TMitarbeiterFormData.CopyFromDB;
var
  I: Integer;
  mFieldName : string;
begin
  mdMitarbeiterOrdner.Close;
  mdMitarbeiterOrdner.Open;
  mdMitarbeiterOrdner.FieldByName('Formular').OnGetText := fMitarbeiterVerwaltung.FormularGetText;
  mdMitarbeiterOrdner.FieldByName('Formular').OnSetText := fMitarbeiterVerwaltung.FormularSetText;

  if not mdMitarbeiterOrdner.IsEmpty then
    mdMitarbeiterOrdner.EmptyDataSet;

  fMitarbeiterVerwaltung.MitarbeiterOrdnerSelectQuery.First;
  while not fMitarbeiterVerwaltung.MitarbeiterOrdnerSelectQuery.Eof do begin
    mdMitarbeiterOrdner.Insert;
    for I := 0 to fMitarbeiterVerwaltung.MitarbeiterOrdnerSelectQuery.Fields.Count-1 do begin
      mFieldName := fMitarbeiterVerwaltung.MitarbeiterOrdnerSelectQuery.Fields[i].FieldName;
      mdMitarbeiterOrdner[mFieldName] := fMitarbeiterVerwaltung.MitarbeiterOrdnerSelectQuery.FieldByName(mFieldName).Value;
    end;
    mdMitarbeiterOrdner['IsAktiv'] := Boolean(mdMitarbeiterOrdner.FieldByName('Aktiv').AsInteger);
    mdMitarbeiterOrdner.Post;
    fMitarbeiterVerwaltung.MitarbeiterOrdnerSelectQuery.Next;
  end;
end;

procedure TMitarbeiterFormData.LadeMitarbeiter(aNummer: Integer);
var
  I: Integer;
  mFieldDef : TFieldDef;
  mNeuFieldDef : TFieldDef;
  mFieldDefList : TFieldDefList;
  mNeuIndex : TIndexDef;
begin
  if (mdMitarbeiterOrdner.FieldDefs.Count = 0) then begin
    fMitarbeiterVerwaltung.LadeMitarbeiterOrdner(aNummer);
    for I := 0 to fMitarbeiterVerwaltung.MitarbeiterOrdnerSelectQuery.FieldDefList.Count-1 do begin
      mFieldDef := fMitarbeiterVerwaltung.MitarbeiterOrdnerSelectQuery.FieldDefList[i];

      if SameText(mFieldDef.Name, 'ID') then
        continue;

      mNeuFieldDef := mdMitarbeiterOrdner.FieldDefs.AddFieldDef;
      mNeuFieldDef.Assign(mFieldDef);
    end; //for

    mdMitarbeiterOrdner.FieldDefs.Add('ID', TFieldType.ftInteger);
    mdMitarbeiterOrdner.FieldDefs.Add('IsAktiv', TFieldType.ftBoolean);
    mdMitarbeiterOrdner.IndexDefs.Clear;
    mdMitarbeiterOrdner.IndexDefs.Add('IDX01','Formular',[ixUnique]);
    mdMitarbeiterOrdner.IndexName := 'IDX01';
    mdMitarbeiterOrdner.CreateDataSet;
  end
  else
    fMitarbeiterVerwaltung.LadeMitarbeiterOrdner(aNummer);

  CopyFromDB;
end;

procedure TMitarbeiterFormData.mdMitarbeiterOrdnerBeforeDelete(DataSet: TDataSet);
begin
  fLoeschliste.Add(Dataset.FieldByName('ID').AsInteger);
end;

procedure TMitarbeiterFormData.mdMitarbeiterOrdnerPostError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
begin
  LadisMessage(Format('Formular "%s" ist schon in der Liste!',[mdMitarbeiterOrdner.FieldByName('Formular').Text]));
  Action := TDataAction.daAbort;
end;

procedure TMitarbeiterFormData.SaveToDB;
begin
  if (mdMitarbeiterOrdner.State in [dsInsert,dsEdit]) then
    mdMitarbeiterOrdner.Post;

  fMitarbeiterVerwaltung.SaveMitarbeiterOrdnerToDB(mdMitarbeiterOrdner, fLoeschliste);
  fLoeschliste.Clear;
end;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.
