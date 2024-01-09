unit dLabor;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TLaborDaten = class(TDataModule)
    qrPruefInOut: TADOQuery;
    Connection: TADOConnection;
    prcIU_wpruef_inout: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure ConnectionAfterConnect(Sender: TObject);
  private
    fWhereSql: TStringList;
    procedure PrepInOutWhereSql;
    procedure PrepOhneBefundWhereSql;
    {{
    Stored-Procedure-Parameter müssen vorher gesetzt werden
    }
    function IU_PruefInOutPrim: Integer;
  public
    type
      TBefundStatus = ( Mit, Ohne, Erledigt);
    function MakeSql: string;
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aBefundStatus: TBefundStatus; aOutIn: Integer): Boolean;
    function LadeOhneBefund: Boolean;
    procedure SetzeBefund(aID: Integer; aBefund: TBefundStatus);
    function IU_PruefInOut(const aPI: string; aOutIn: Integer; aTransacZeit: TDatetime; const aTransacGuid, aUserIP: string; aUserID: Integer; const aUserKz: string; NewParam: Integer; const aStatus: string; aAnzahlEtiketten: Integer; const AppVersion, aAppVersion: string; aSetOutAsNd1: Integer; aID: integer = 0): Integer;
  end;

implementation

uses
  Variants,uException;

{
*************************************************************************************************************************************************************************************************************************************************** TLaborDaten ****************************************************************************************************************************************************************************************************************************************************
}
procedure TLaborDaten.ConnectionAfterConnect(Sender: TObject);
begin
  prcIU_wpruef_inout.Parameters.Refresh;
end;

procedure TLaborDaten.DataModuleCreate(Sender: TObject);
begin
  fWhereSql := TStringList.Create;
end;

procedure TLaborDaten.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TLaborDaten.IU_PruefInOut(const aPI: string; aOutIn: Integer; aTransacZeit: TDatetime; const aTransacGuid, aUserIP: string; aUserID: Integer; const aUserKz: string; NewParam: Integer; const aStatus: string; aAnzahlEtiketten: Integer; const AppVersion, aAppVersion: string; aSetOutAsNd1: Integer; aID: integer = 0): Integer;
begin
  try
    prcIU_wpruef_inout.Parameters.ParamByName('@ID').Value := aID;
    prcIU_wpruef_inout.Parameters.ParamByName('@PINr').Value := aPI;
    prcIU_wpruef_inout.Parameters.ParamByName('@OutIn').Value := aOutIn;
    prcIU_wpruef_inout.Parameters.ParamByName('@TransacZeit').Value := aTransacZeit;
    prcIU_wpruef_inout.Parameters.ParamByName('@TransacGuid').Value := aTransacGuid;
    prcIU_wpruef_inout.Parameters.ParamByName('@UserIP').Value := aUserIP;
    prcIU_wpruef_inout.Parameters.ParamByName('@UserID').Value := aUserID;
    prcIU_wpruef_inout.Parameters.ParamByName('@UserKz').Value := aUserKz;
    prcIU_wpruef_inout.Parameters.ParamByName('@Status').Value := aStatus;
    prcIU_wpruef_inout.Parameters.ParamByName('@AnzahlEtiketten').Value := aAnzahlEtiketten;
    prcIU_wpruef_inout.Parameters.ParamByName('@AppVersion').Value := aAppVersion;
    prcIU_wpruef_inout.Parameters.ParamByName('@SetOutAsNd1').Value := aSetOutAsNd1;
    result := IU_PruefInOutPrim();
  except
    on E:Exception
    do raise ELadisException.Create('TLaborDaten.IU_PruefInOut');
  end;
end;

{{
Stored-Procedure-Parameter müssen vorher gesetzt werden
}
function TLaborDaten.IU_PruefInOutPrim: Integer;
begin
  try
    prcIU_wpruef_inout.ExecProc;
    result :=  prcIU_wpruef_inout.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do raise ELadisException.Create('TLaborDaten.IU_PruefInOutPrim');
  end;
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
  try
    prcIU_wpruef_inout.Parameters.ParamByName('@ID').Value := aID;
    prcIU_wpruef_inout.Parameters.ParamByName('@SetOutAsNd1').Value := Integer(aBefund);
    IU_PruefInOutPrim();
  except
    on E:Exception
    do raise ELadisException.Create('TLaborDaten.SetzeBefund');
  end;
end;


{$R *.dfm}

end.


























