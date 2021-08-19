unit dErgebnisText;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TErgebnisTextData = class(TDataModule)
    DB: TADOConnection;
    qrErgebnisText: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
    function LadeErgebnis(aNummer : Integer):Boolean;overload;
    class procedure LadeErgebnis(aNummer : Integer; aSprache : integer; aErgebnis : TStrings);overload;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Dialogs, Calls;

{$R *.dfm}

procedure TErgebnisTextData.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
  TMain.LogEvent('procedure TErgebnisTextData.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

function TErgebnisTextData.LadeErgebnis(aNummer: Integer): Boolean;
begin
  result := false;
//  try
//    qrErgebnisText.Close;
//    qrErgebnisText.SQL.Clear;
//    qrErgebnisText.Parameters.Clear;
//    if Main.prpDevMode then
//    begin
//      qrErgebnisText.SQL.Add('select * from ztmp_ergebnis_text where Nummer = :Nummer');
//    end
//    else
//    begin
//      qrErgebnisText.SQL.Add('select * from ergebnis_text where Nummer = :Nummer');
//    end;
//
//    qrErgebnisText.Parameters.ParamByName('Nummer').Value := aNummer;
//    qrErgebnisText.Open;
//    result := not qrErgebnisText.IsEmpty;
//  except
//    on E : Exception do
//        LadisM(E.Message,mtWarning);
//  end;
end;

class procedure TErgebnisTextData.LadeErgebnis(aNummer: Integer; aSprache : integer; aErgebnis : TStrings);
var
  mErgebnisTextData : TErgebnisTextData;
begin
  aErgebnis.Clear;
//  mErgebnisTextData := TErgebnisTextData.Create(nil);
//  try
//    if mErgebnisTextData.LadeErgebnis(aNummer) then
//    begin
//      if(aSprache = 1) then
//      begin
//        if (Trim(mErgebnisTextData.qrErgebnisText.FieldByName('TextBlock_EN_Ext').AsString) <> '') then
//          aErgebnis.Text := mErgebnisTextData.qrErgebnisText.FieldByName('TextBlock_EN_Ext').AsString
//      end
//      else if (Trim(mErgebnisTextData.qrErgebnisText.FieldByName('TextBlock_DE_Ext').AsString) <> '') then
//        aErgebnis.Text := mErgebnisTextData.qrErgebnisText.FieldByName('TextBlock_DE_Ext').AsString;
//    end;
//  finally
//    mErgebnisTextData.Free;
//  end;
end;

end.
