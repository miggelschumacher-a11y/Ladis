unit uTextbausteinManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, Data.DB, Data.Win.ADODB, uStringlistEx;

type
  TTextbausteinLadeKategorie = ( lkgAlles, lkgBrowse, lkgEdit );

  TTextbausteinKategorie01 = (  ktg01Ungueltig,
                                ktg01Textbaustein,
                                ktg01KundeText,
                                ktg01VersandPB,
                                ktg01Sensorik,
                                ktg01ZusatzText,
                                ktg01ErgebnisText,
                                ktg01AuftragsBestaetigungLink);

  TTextbausteinKategorie02 = ( ktg02Keine );
  TTextbausteinKategorie03 = ( ktg03Keine );

  TTextbausteinManager = class(TInterfacedObject)
  private
    fDB: TAdoConnection;
    fqSelectTextbausteinBrow: TADOQuery;
    fqSelectTextbausteinEdit: TADOQuery;
    fSelectKundenTextBasisSql: TStringlistEx;
    fSelectKundenTextBlobSql: TStringlistEx;
    fSelectKundenTextFromSql: TStringlistEx;
    fSelectKundenTextQuery: TADOQuery;
    fSelectKundenTextSql: TStringlistEx;
    fSelectTextbausteinBasisSql: TStringlistEx;
    fSelectTextbausteinBlobsSql: TStringlistEx;
    fSelectTextbausteinFromSql: TStringlistEx;
    fWhereSelectKundeText: TStringlistEx;
    fWhereSelectTextbaustein: TStringlistEx;
    function LadeTextbausteine(aID: Integer; const aSuchbegriff: string; aKategorie: TTextbausteinKategorie01; aKundeNr: Integer; aQuery: TADOQuery): Boolean; overload;
    procedure PrepKundeTextSql(aID, aKundeNr: Integer; const aBezeichnung: string; aLadeKategorie: TTextbausteinLadeKategorie; aQuery: TADOQuery);
    procedure PrepTextbausteinSql(aID: Integer; const aBezeichnung: string; aLadeKategorie: TTextbausteinLadeKategorie; aQuery: TADOQuery);
    procedure PrepWhereBezeichnung(aSql: TStrings);
    procedure PrepWhereID(aSql: TStrings);
    procedure PrepWhereKategorie01(aSql: TStrings);
    procedure PrepWhereKundeNr(aSql: TStrings);
    procedure GueltigAbGetText(Sender: TField; var Text: string; DisplayText: Boolean);
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    procedure LadeKundenTextbausteine(aKundeNr, aTextID: Integer);
    function LadeTextbausteine(aDatasource: TDataSource; aKategorie: TTextbausteinKategorie01): Boolean; overload;
    function LadeTextbausteineEdit(aID: Integer; aDatasource: TDataSource): Boolean; overload;
    procedure OnAfterOpenTextbaustein(aDataset: TDataset);
    procedure OnAfterPostTextbaustein(aDataset: TDataset);
    procedure OnNewRecordTextbaustein(aDataset: TDataset);
    property SelectKundenTextQuery: TADOQuery read fSelectKundenTextQuery;
  end;


implementation

uses
  Calls;

const
  cKeinKunde = 0;

{
*********************************************************************************************************************************************************************************************************************************************** TTextbausteinManager ***********************************************************************************************************************************************************************************************************************************************
}
constructor TTextbausteinManager.Create(const aConnectionString: string);
begin
  inherited Create;
  fDB := TAdoConnection.Create(Application);
  fDB.ConnectionString := aConnectionString;
  fDB.LoginPrompt := false;
  fDB.Open;

  // Allgemeine Textbausteine
  fSelectTextbausteinBasisSql := TStringlistEx.Create();
  fSelectTextbausteinBasisSql.Add('SELECT');
  fSelectTextbausteinBasisSql.Add(' ID');
  fSelectTextbausteinBasisSql.Add(',Bezeichnung');
  fSelectTextbausteinBasisSql.Add(',AngelegtVon');
  fSelectTextbausteinBasisSql.Add(',AngelegtAm');
  fSelectTextbausteinBasisSql.Add(',Kategorie01');
  fSelectTextbausteinBasisSql.Add(',Kategorie02');
  fSelectTextbausteinBasisSql.Add(',Kategorie03');
  fSelectTextbausteinBasisSql.Add(',GueltigAb');

  fSelectTextbausteinBlobsSql := TStringlistEx.Create();
  fSelectTextbausteinBlobsSql.Add(',InhaltDE');
  fSelectTextbausteinBlobsSql.Add(',InhaltEN');

  fSelectTextbausteinFromSql := TStringlistEx.Create();
  fSelectTextbausteinFromSql.Add('FROM Textbaustein_V');
  fSelectTextbausteinFromSql.Add('where 1=1');

  fqSelectTextbausteinEdit := TADOQuery.Create(nil);
  fqSelectTextbausteinEdit.Connection := fDB;
  fqSelectTextbausteinEdit.Prepared := true;
  fqSelectTextbausteinEdit.OnNewRecord := OnNewRecordTextbaustein;
  fqSelectTextbausteinEdit.AfterPost := OnAfterPostTextbaustein;
  fqSelectTextbausteinEdit.AfterOpen := OnAfterOpenTextbaustein;

  fqSelectTextbausteinBrow := TADOQuery.Create(nil);
  fqSelectTextbausteinBrow.Connection := fDB;
  fqSelectTextbausteinBrow.Prepared := true;
  fqSelectTextbausteinBrow.AfterOpen := OnAfterOpenTextbaustein;

  fWhereSelectTextbaustein := TStringlistEx.Create();

  // Kunden-Textbausteine
  fSelectKundenTextBasisSql := TStringlistEx.Create();
  fSelectKundenTextBasisSql.Add('SELECT');
  fSelectKundenTextBasisSql.Add(' ID');
  fSelectKundenTextBasisSql.Add(',KundeNr');
  fSelectKundenTextBasisSql.Add(',AngelegtAm');
  fSelectKundenTextBasisSql.Add(',AngelegtVon');
  fSelectKundenTextBasisSql.Add(',Ref_Textbaustein');
  fSelectKundenTextBasisSql.Add(',Aktiv');
  fSelectKundenTextBasisSql.Add(',Kategorie01');
  fSelectKundenTextBasisSql.Add(',Kategorie02');
  fSelectKundenTextBasisSql.Add(',Kategorie03');
  fSelectKundenTextBasisSql.Add(',Bezeichnung');
  fSelectKundenTextBasisSql.Add(',GueltigAb');

  fSelectKundenTextBlobSql := TStringlistEx.Create();
  fSelectKundenTextBlobSql.Add(',InhaltDE');
  fSelectKundenTextBlobSql.Add(',InhaltEN');

  fSelectKundenTextFromSql := TStringlistEx.Create();
  fSelectKundenTextFromSql.Add('FROM Kunde_Text_V');
  fSelectKundenTextFromSql.Add('where 1=1');

  fSelectKundenTextQuery := TADOQuery.Create(nil);
  SelectKundenTextQuery.Connection := fDB;
  SelectKundenTextQuery.Prepared := true;
  SelectKundenTextQuery.AfterOpen := OnAfterOpenTextbaustein;
  fWhereSelectKundeText := TStringlistEx.Create();
end;

destructor TTextbausteinManager.Destroy;
begin
  FreeAndNil(fWhereSelectKundeText);
  FreeAndNil(fSelectKundenTextFromSql);
  FreeAndNil(fSelectKundenTextBasisSql);
  FreeAndNil(fSelectKundenTextBlobSql);
  FreeAndNil(fSelectKundenTextFromSql);
  FreeAndNil(fSelectKundenTextQuery);
  FreeAndNil(fSelectKundenTextSql);
  FreeAndNil(fSelectTextbausteinFromSql);
  FreeAndNil(fSelectTextbausteinBlobsSql);
  FreeAndNil(fSelectTextbausteinBasisSql);
  FreeAndNil(fWhereSelectTextbaustein);
  FreeAndNil(fqSelectTextbausteinEdit);
  FreeAndNil(fqSelectTextbausteinBrow);
  inherited Destroy;
end;

procedure TTextbausteinManager.GueltigAbGetText(Sender: TField;
  var Text: string; DisplayText: Boolean);
begin
  Text := '';
  if (Sender.AsDateTime = 0)
  then exit;

  Text := FormatDateTime('dd.mm.yyyy', Sender.AsDateTime);
end;

procedure TTextbausteinManager.LadeKundenTextbausteine(aKundeNr, aTextID: Integer);
begin
  SelectKundenTextQuery.DisableControls;
  try
    PrepKundeTextSql(aTextID, aKundeNr, '', lkgBrowse, SelectKundenTextQuery);
//    LadeTextbausteine(aTextID,'',  lkgBrowse, aKundeNr, SelectKundenTextQuery);
    SelectKundenTextQuery.Sort := 'KundeNr;Bezeichnung';
  finally
    SelectKundenTextQuery.EnableControls;
  end;
end;

function TTextbausteinManager.LadeTextbausteine(aID: Integer; const aSuchbegriff: string; aKategorie: TTextbausteinKategorie01; aKundeNr: Integer; aQuery: TADOQuery): Boolean;
var
  mPara : TParameter;
begin
  aQuery.close;

  mPara := aQuery.Parameters.FindParam('ID');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aID;
  end;

  mPara := aQuery.Parameters.FindParam('KundeNr');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aKundeNr;
  end;

  mPara := aQuery.Parameters.FindParam('Kategorie01');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := Integer(aKategorie);
  end;

  mPara := aQuery.Parameters.FindParam('Bezeichnung');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftString;
    mPara.Value := aSuchbegriff;
  end;

  LadisSaveToFile(aQuery.SQL);
  aQuery.Open;
  aQuery.FieldByName('GueltigAb').OnGetText := GueltigAbGetText;
  result := not aQuery.IsEmpty;
end;

function TTextbausteinManager.LadeTextbausteine(aDatasource: TDataSource; aKategorie: TTextbausteinKategorie01): Boolean;
begin
  fqSelectTextbausteinBrow.DisableControls;
  try
    fqSelectTextbausteinBrow.Sql.Clear;
    fqSelectTextbausteinBrow.Sql.AddStrings(fSelectTextbausteinBasisSql);
    fqSelectTextbausteinBrow.Sql.AddStrings(fSelectTextbausteinFromSql);

    PrepWhereKategorie01(fqSelectTextbausteinBrow.SQL);
    LadeTextbausteine(0,'', aKategorie , cKeinKunde, fqSelectTextbausteinBrow);
    fqSelectTextbausteinBrow.Sort := 'Bezeichnung';

    if(fqSelectTextbausteinEdit.Active)then
      fqSelectTextbausteinBrow.Locate('ID', fqSelectTextbausteinEdit.FieldByName('ID').AsInteger,[]);

    aDataSource.Dataset := fqSelectTextbausteinBrow;
  finally
    fqSelectTextbausteinBrow.EnableControls;
  end;
end;

function TTextbausteinManager.LadeTextbausteineEdit(aID: Integer; aDatasource: TDataSource): Boolean;
begin
  raise Exception.Create('LadeTextbausteineEdit -> noch nicht fertig');
//  PrepTextbausteinSql(aID,'', lkgEdit, fqSelectTextbausteinEdit);
//  LadeTextbausteine(aID,'', lkgEdit, cKeinKunde, fqSelectTextbausteinEdit);
//  aDataSource.Dataset := fqSelectTextbausteinEdit;
end;

procedure TTextbausteinManager.OnAfterOpenTextbaustein(aDataset: TDataset);
begin
  TDateTimeField(aDataset.FieldByName('AngelegtAm')).DisplayFormat := 'dd.mm.yyyy hh:nn';
end;

procedure TTextbausteinManager.OnAfterPostTextbaustein(aDataset: TDataset);
var
  mPara : TParameter;
begin
  mPara := fqSelectTextbausteinEdit.Parameters.FindParam('ID');
  if Assigned(mPara)and(mPara.Value = -1)then begin
    mPara.Value := fqSelectTextbausteinEdit.FieldByName('ID').AsInteger;
    fqSelectTextbausteinEdit.Refresh;
  end;
end;

procedure TTextbausteinManager.OnNewRecordTextbaustein(aDataset: TDataset);
begin
  aDataset['GueltigAb'] := now;
  aDataset['AngelegtVon'] := Calls.ZugriffKomplettName;
  aDataset['Kategorie01'] := Integer(ktg01Textbaustein);
end;

procedure TTextbausteinManager.PrepKundeTextSql(aID, aKundeNr: Integer; const aBezeichnung: string; aLadeKategorie: TTextbausteinLadeKategorie; aQuery: TADOQuery);
begin
  aQuery.close;
  fWhereSelectKundeText.Clear;

  if (aID > 0)then
    PrepWhereID(fWhereSelectKundeText);

  if (aKundenr > 0)then
    PrepWhereKundeNr(fWhereSelectKundeText);

  if (Trim(aBezeichnung) <> '') then
    PrepWhereBezeichnung(fWhereSelectKundeText);

  aQuery.Sql.Clear;
  // Wird immer genommen
  aQuery.Sql.AddStrings(fSelectKundenTextBasisSql);

  if (aLadeKategorie in [lkgEdit,lkgAlles]) then
    aQuery.Sql.AddStrings(fSelectKundenTextBlobSql);

  // Wird immer genommen
  aQuery.Sql.AddStrings(fSelectKundenTextFromSql);
  aQuery.Sql.AddStrings(fWhereSelectKundeText);
end;

procedure TTextbausteinManager.PrepTextbausteinSql(aID: Integer; const aBezeichnung: string; aLadeKategorie: TTextbausteinLadeKategorie; aQuery: TADOQuery);
begin
  aQuery.close;
  fWhereSelectTextbaustein.Clear;

  if (aID > 0)then
    PrepWhereID(fWhereSelectTextbaustein);

  if (Trim(aBezeichnung) <> '') then
    PrepWhereBezeichnung(fWhereSelectTextbaustein);

  aQuery.Sql.Clear;
  // Wird immer genommen
  aQuery.Sql.AddStrings(fSelectTextbausteinBasisSql);

  if (aLadeKategorie in [lkgEdit,lkgAlles]) then
    aQuery.Sql.AddStrings(fSelectTextbausteinBlobsSql);

  // Wird immer genommen
  aQuery.Sql.AddStrings(fSelectTextbausteinFromSql);
  aQuery.Sql.AddStrings(fWhereSelectTextbaustein);
end;

procedure TTextbausteinManager.PrepWhereBezeichnung(aSql: TStrings);
begin
  aSql.Add('and Bezeichnung  = :Bezeichnung');
end;

procedure TTextbausteinManager.PrepWhereID(aSql: TStrings);
begin
  aSql.Add('and ID = :ID');
end;

procedure TTextbausteinManager.PrepWhereKategorie01(aSql: TStrings);
begin
  aSql.Add('and Kategorie01 = :Kategorie01');
end;

procedure TTextbausteinManager.PrepWhereKundeNr(aSql: TStrings);
begin
  aSql.Add('and KundeNr = :KundeNr');
end;



end.
