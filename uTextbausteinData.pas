unit uTextbausteinData;

interface

uses
  System.SysUtils, System.Classes, uTextbausteinManager, Data.DB, JvMemoryDataset, Data.Win.ADODB, JvDataSource;

type
  TTextbausteinData = class(TDataModule)
    JvMemoryData2: TJvMemoryData;
    JvMemoryData3: TJvMemoryData;
    JvMemoryData4: TJvMemoryData;
    JvMemoryData5: TJvMemoryData;
    mtKundeTxt: TJvMemoryData;
    mtKunde: TJvMemoryData;
    mtKundeID: TIntegerField;
    mtKundeBez: TJvMemoryData;
    mtKundeKundeNr: TIntegerField;
    mtKundeFirma: TStringField;
    mtKundeBezKundeNr: TIntegerField;
    mtKundeBezRefText: TIntegerField;
    mtKundeBezBezeichnung: TStringField;
    mtKundeBezID: TAutoIncField;
    mtKundeTxtRefKundeBez: TIntegerField;
    mtKundeTxtTxtDE: TMemoField;
    mtKundeTxtTxtEN: TMemoField;
    srcKunde: TJvDataSource;
    JvDataSource2: TJvDataSource;
  private
    fTextbausteinManager: TTextbausteinManager;
  public
    constructor Create(aOwner: TComponent; const aConnectionString: string);
    destructor Destroy; override;
    procedure FuelleKundeEmail(aQuelle: TDataset; aTextID: Integer);
    function LadeTextbausteineBrow(aDatasource: TDataSource): Boolean; overload;
    function LadeTextbausteineEdit(aID: Integer; aDatasource: TDataSource): Boolean;
  end;


implementation

uses Forms;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************ TTextbausteinData *************************************************************************************************************************************************************************************************************************************************
}
constructor TTextbausteinData.Create(aOwner: TComponent; const aConnectionString: string);
begin
  inherited Create(aOwner);
  fTextbausteinManager := TTextbausteinManager.Create(aConnectionString);
end;

destructor TTextbausteinData.Destroy;
begin
  FreeAndNil(fTextbausteinManager);
  inherited Destroy;
end;

procedure TTextbausteinData.FuelleKundeEmail(aQuelle: TDataset; aTextID: Integer);
begin
//  if not mtKundeEmail.Active then
//    mtKundeEmail.Open;
//
//  mtKundeEmail.DisableControls;
//  try
//    aQuelle.First;
//    while not aQuelle.eof do begin
//      if not mtKundeEmail.Locate('KundeNr', aQuelle.FieldByName('Nummer').AsInteger, []) then
//      begin
//        mtKundeEmail.Insert();
//        mtKundeEmail['KundeNr'] := aQuelle.FieldByName('Nummer').AsInteger;
//        mtKundeEmail['Firma'] :=  aQuelle.FieldByName('Firma').AsString;
//        mtKundeEmail['TextID'] := aTextID;
//      end;
//      aQuelle.Next;
//    end;
//    mtKundeEmail.SortOnFields('Firma');
//  finally
//    mtKundeEmail.EnableControls;
//  end;
end;

function TTextbausteinData.LadeTextbausteineBrow(aDatasource: TDataSource): Boolean;
begin
  raise Exception.Create('LadeTextbausteineBrow -> Noch nicht fertig!');
//  fTextbausteinManager.LadeTextbausteine(aDatasource);
end;

function TTextbausteinData.LadeTextbausteineEdit(aID: Integer; aDatasource: TDataSource): Boolean;
begin
  fTextbausteinManager.LadeTextbausteineEdit(aID,aDatasource);
end;

end.
