unit dLabor;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TLaborDaten = class(TDataModule)
    qrPruefInOut: TADOQuery;
    Connection: TADOConnection;
    prcIU_wpruef_inout: TADOStoredProc;
    qrPruefInOut_CheckOhneBefund_V: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure ConnectionAfterConnect(Sender: TObject);
  private
    fWhereSql: TStringList;
    procedure PrepInOutWhereSql;
    procedure PrepCheckBefundWhereSql;
    procedure PrepOhneBefundWhereSql;
    procedure PrepSetOutAsNd1WhereSql(aMitTransacZeit: Boolean = true);
    {{
    Stored-Procedure-Parameter müssen vorher gesetzt werden
    }
    function IU_PruefInOutPrim: Integer;
  public
    type
      TQueryArt = ( BefundCheck, KeinBefundCheck);
      TSetOutND1_Status = ( Mit, Ohne );
      TOhneBefundStatus = ( Unbearbeitet,
                            Erledigt,
                            // Ab hier Fehler
                            Allgemeiner_Fehler,
                            Probe_Existiert_Nicht,
                            Probe_Konnte_Nicht_Gesperrt_Werden,
                            Pruef_Existiert_Nicht,
                            Pruef_Konnte_Nicht_Gesperrt_Werden,
                            Probe_Ist_Schon_Abgeschlossen,
                            Analyse_Existiert_Nicht,
                            Wirkstoff_Fehler,
                            Bruker_Fehler,
                            Benutzer_Nicht_In_Ladis_Gefunden,
                            PruefAuftrag_Ist_Schon_Fertig,
                            Check_Ohne_Befund_Ist_nicht_Gesetzt
                            );
    function MakeSql(aQueryArt: TQueryArt): string;
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aBefundStatus: TOhneBefundStatus; aOutIn: Integer; aSetOutAsNd1: TSetOutND1_Status; aQueryArt: TQueryArt; aCheckOhneBefund: Boolean): Boolean;
    function LadeOhneBefund: Boolean;
    procedure SetzeBefund(aID: Integer; aBefund: TOhneBefundStatus);
    function IU_PruefInOut(const aPI: string; aOutIn: Integer; aTransacZeit: TDatetime; const aTransacGuid, aUserIP: string; aUserID: Integer; const aUserKz: string; NewParam: Integer; const aStatus: string; aAnzahlEtiketten: Integer; const AppVersion, aAppVersion: string; aSetOutAsNd1, aOhneBefundStatus: Integer; aID: integer = 0): Integer;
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

function TLaborDaten.IU_PruefInOut(const aPI: string; aOutIn: Integer; aTransacZeit: TDatetime; const aTransacGuid, aUserIP: string; aUserID: Integer; const aUserKz: string; NewParam: Integer; const aStatus: string; aAnzahlEtiketten: Integer; const AppVersion, aAppVersion: string; aSetOutAsNd1, aOhneBefundStatus: Integer; aID: integer = 0): Integer;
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
    prcIU_wpruef_inout.Parameters.ParamByName('@OhneBefundStatus').Value := aOhneBefundStatus;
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
    do raise ELadisException.Create('TLaborDaten.IU_PruefInOutPrim '+ E.Message);
  end;
end;

function TLaborDaten.LadeDaten(aQuery: TADOQuery; aID: Integer; aBefundStatus: TOhneBefundStatus; aOutIn: Integer; aSetOutAsNd1: TSetOutND1_Status; aQueryArt: TQueryArt; aCheckOhneBefund: Boolean): Boolean;
var
  mPara : TParameter;
begin
  try
    aQuery.Close;
    aQuery.Sql.Text := MakeSql(aQueryArt);
    aQuery.Sql.AddStrings(fWhereSql);

    mPara := aQuery.Parameters.FindParam('ID');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := aQuery.Parameters.FindParam('OhneBefundStatus');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := Integer(aBefundStatus);
    end;

    mPara := aQuery.Parameters.FindParam('OutIn');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aOutIn;
    end;

    mPara := aQuery.Parameters.FindParam('SetOutAsNd1');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := Integer(aSetOutAsNd1);
    end;

    mPara := aQuery.Parameters.FindParam('CheckOhneBefund');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := Integer(aCheckOhneBefund);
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
 // PrepCheckBefundWhereSql;
  PrepInOutWhereSql;
  PrepSetOutAsNd1WhereSql;
  PrepOhneBefundWhereSql;

//Bedeutung der Parameter:

//aQuery: TADOQuery
//Selbsterklärend

//aID
//Primary Key des Datensatzes

//TOhneBefundStatus.Unbearbeitet
//Nur Datensätze laden, die noch nicht auf ohne Befund geprüft worden sind.

//aOutIn
//Nur Datensätze laden, die nicht mehr im Labor sind.

//TSetOutND1_Status.Ohne
//Nur Datensätze laden, die von den Kollegen im Labor, als „Ohne Befund“ gekennzeichnet worden sind.

//TQueryArt.BefundCheck
//Information für die Erzeugung der SQL-Abfrage.

//aCheckOhneBefund
//Die zu der Probenanalyse gehörende Analyse muss in den Stammdaten das Kennzeichen „Check ohne Befund“ aktiviert haben.
  result := LadeDaten(qrPruefInOut,
                      0, // ID
                      TOhneBefundStatus.Unbearbeitet,
                      0, // aOutIn
                      TSetOutND1_Status.Ohne, // Ohne Befund
                      TQueryArt.BefundCheck,
                      true // aCheckOhneBefund -> Spielt hier keine Rolle, da Check-Ohne-Befund nicht in die Where-Condition eingebaut ist.
                     );
end;

function TLaborDaten.MakeSql(aQueryArt: TQueryArt): string;
var
  mText: TStringList;
begin
  mText := TStringList.Create();
  try
    mText.Add('SELECT');
    mText.Add('p.ID');
    mText.Add(',p.PiNr');
    mText.Add(',p.NurPINr');
    mText.Add(',p.ULfd');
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
    mText.Add(',p.OhneBefundStatus');

    if(aQueryArt =  TQueryArt.KeinBefundCheck)
    then mText.Add('from wpruef_inout_V p')
    else begin
      mText.Add(',p.AnalyseArt');
      mText.Add(',p.CheckOhneBefund');
      mText.Add(',p.Oberbegriff AnalyseName');
      mText.Add('from wPruefInOut_CheckOhneBefund_V p');
    end;//if

    mText.Add('where 1=1');
    result := mText.Text;
  finally
    mText.Free;
  end;
end;

procedure TLaborDaten.PrepCheckBefundWhereSql;
begin
  fWhereSql.Add('and p.CheckOhneBefund = :CheckOhneBefund');
end;

procedure TLaborDaten.PrepInOutWhereSql;
begin
  fWhereSql.Add('and p.OutIn = :OutIn');
end;

procedure TLaborDaten.PrepOhneBefundWhereSql;
begin
  fWhereSql.Add('and p.OhneBefundStatus = :OhneBefundStatus');
end;

procedure TLaborDaten.PrepSetOutAsNd1WhereSql(aMitTransacZeit: Boolean = true);
begin
  fWhereSql.Add('and p.SetOutAsNd1 = :SetOutAsNd1');

  if(aMitTransacZeit)
  then begin
    fWhereSql.Add('and p.TransacZeit = (select max(m.TransacZeit)');
    fWhereSql.Add('                       from wpruef_inout_V m');
    fWhereSql.Add('                      where m.PiNr = p.PiNr');
    fWhereSql.Add('                        and m.OutIn = p.OutIn)');
  end; //if
end;

procedure TLaborDaten.SetzeBefund(aID: Integer; aBefund: TOhneBefundStatus);
begin
  try
    prcIU_wpruef_inout.Parameters.ParamByName('@ID').Value := aID;
    prcIU_wpruef_inout.Parameters.ParamByName('@OhneBefundStatus').Value := Integer(aBefund);
    IU_PruefInOutPrim();
  except
    on E:Exception
    do raise ELadisException.Create('TLaborDaten.SetzeBefund ' + E.Message);
  end;
end;


{$R *.dfm}

end.





































