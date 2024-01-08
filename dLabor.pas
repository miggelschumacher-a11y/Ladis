unit dLabor;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TLaborDaten = class(TDataModule)
    qrPruefInOut: TADOQuery;
    Connection: TADOConnection;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    procedure PrepInOutWhereSql;
    procedure PrepOhneBefundWhereSql;
  public
    type
      TBefundStatus = ( Mit, Ohne, Erledigt);
    function MakeSql: string;
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aBefundStatus: TBefundStatus; aOutIn: Integer): Boolean;
    function LadeOhneBefund: Boolean;
    procedure SetzeBefund(aID: Integer; aBefund: TBefundStatus);
  end;

implementation

{
*************************************************************************************************************************************************************************************************************************************************** TLaborDaten ****************************************************************************************************************************************************************************************************************************************************
}
procedure TLaborDaten.DataModuleCreate(Sender: TObject);
begin
  fWhereSql := TStringList.Create;
end;

procedure TLaborDaten.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TLaborDaten.LadeDaten(aQuery: TADOQuery; aID: Integer; aBefundStatus: TBefundStatus; aOutIn: Integer): Boolean;
var
  mPara : TParameter;
begin
  try
    aQuery.Close;
    aQuery.Sql.Text := MakeSql();
    aQuery.Sql.AddStrings(fWhereSql);

    mPara := aQuery.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := aQuery.Parameters.FindParam('BefundStatus');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := Integer(aBefundStatus);
    end;

    mPara := aQuery.Parameters.FindParam('OutIn');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aOutIn;
    end;

//    aQuery.Sql.SaveToFile('Sql.txt');
    aQuery.Open;
    result := not aQuery.IsEmpty;
  except
    on E:Exception
    do Exception.Create('TLaborDaten.LadeDaten'+#13#10+ E.Message);
  end;
end;

function TLaborDaten.LadeOhneBefund: Boolean;
begin
  fWhereSql.Clear;
  PrepInOutWhereSql;
  PrepOhneBefundWhereSql;
  result := LadeDaten(qrPruefInOut,
                      0, // ID
                      TBefundStatus.Ohne, // Ohne Befund
                      1 // aOutIn
                     );
end;

function TLaborDaten.MakeSql: string;
var
  mText: TStringList;
begin
  mText := TStringList.Create();
  try
    mText.Add('SELECT');
    mText.Add('p.ID');
    mText.Add(',p.PiNr as PiMitUlfd');
    mText.Add(',left(p.PiNr,10) as PINr');
    mText.Add(',cast(right(p.PiNr,2) as integer)as ULfdNr');
    mText.Add(',p.OutIn');
    mText.Add(',p.TransacZeit');
    mText.Add(',p.TransacGuid');
    mText.Add(',p.UserIP');
    mText.Add(',p.UserID');
    mText.Add(',p.UserKz');
    mText.Add(',p.Status');
    mText.Add(',p.AnzahlEtiketten');
    mText.Add(',p.AppVersion');
    mText.Add(',p.SetOutAsNd1');
    mText.Add('from wpruef_inout_V p');
    mText.Add('where 1=1');
    result := mText.Text;
  finally
    mText.Free;
  end;
end;

procedure TLaborDaten.PrepInOutWhereSql;
begin
  fWhereSql.Add('and p.OutIn = :OutIn');
end;

procedure TLaborDaten.PrepOhneBefundWhereSql;
begin
  fWhereSql.Add('and p.SetOutAsNd1 = :BefundStatus');
  fWhereSql.Add('and p.TransacZeit = (select max(m.TransacZeit)');
  fWhereSql.Add('                       from wpruef_inout_V m');
  fWhereSql.Add('                      where m.PiNr = p.PiNr');
  fWhereSql.Add('                        and m.OutIn = p.OutIn)');
end;

procedure TLaborDaten.SetzeBefund(aID: Integer; aBefund: TBefundStatus);
begin
end;


{$R *.dfm}

end.


















