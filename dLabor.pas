unit dLabor;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, uBasisList;

type
  TLaborDaten = class(TDataModule)
    qrPruefInOut: TADOQuery;
    Connection: TADOConnection;
    prcIU_wpruef_inout: TADOStoredProc;
    qrPruefInOut_CheckOhneBefund_V: TADOQuery;
    prcU_wpruef_inout_OhneBefundStatus: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    type
      TOhneBefundStatusPrivate = (
        Unbearbeitet = 0,
        Erledigt = 1,
        // Ab hier Fehler
        Allgemeiner_Fehler = 2,
        Probe_Existiert_Nicht = 3,
        Probe_Konnte_Nicht_Gesperrt_Werden = 4,
        Pruef_Existiert_Nicht = 5,
        Pruef_Konnte_Nicht_Gesperrt_Werden = 6,
        Probe_Ist_Schon_Abgeschlossen = 7,
        Analyse_Existiert_Nicht = 8,
        Wirkstoff_Fehler = 9,
        Bruker_Fehler = 10,
        Benutzer_Nicht_In_Ladis_Gefunden = 11,
        PruefAuftrag_Ist_Schon_Fertig = 12,
        Check_Ohne_Befund_Ist_nicht_Gesetzt = 13,
        Probe_Konnte_Nicht_Gesperrt_Werden_2 = Probe_Konnte_Nicht_Gesperrt_Werden + 100,
        Pruef_Konnte_Nicht_Gesperrt_Werden_2 = Pruef_Konnte_Nicht_Gesperrt_Werden + 100,
        Veraltet = 99);
  private
    fWhereSql: TStringList;
    fMaxRecord: Integer;
    procedure PrepInOutWhereSql;
    procedure PrepCheckBefundWhereSql;
    procedure PrepOhneBefundWhereSql(aBefundStatus: Array of TOhneBefundStatusPrivate);
    procedure PrepSetOutAsNd1WhereSql;
    procedure PrepTransacZeitWhereSql;
    {{
    Stored-Procedure-Parameter müssen vorher gesetzt werden
    }
    function IU_PruefInOutPrim: Integer;
    procedure SetMaxRecords;
  public
    type
      TOhneBefundStatus = TOhneBefundStatusPrivate;
      TQueryArt = ( BefundCheck, KeinBefundCheck);
      TSetOutND1_Status = ( Mit, Ohne );
    function MakeSql(aQueryArt: TQueryArt): string;
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aBefundStatus: Array of TLaborDaten.TOhneBefundStatus; aOutIn: Integer; aSetOutAsNd1: TSetOutND1_Status; aQueryArt: TQueryArt; aCheckOhneBefund: Boolean): Boolean;
    function LadeOhneBefund(aBefundStatus: Array of TLaborDaten.TOhneBefundStatus): Boolean;
    procedure SetzeBefund(aID: Integer; aBefund: TOhneBefundStatus);
    function IU_PruefInOut(const aPI: string; aOutIn: Integer; aTransacZeit: TDatetime; const aTransacGuid, aUserIP: string; aUserID: Integer; const aUserKz: string; NewParam: Integer; const aStatus: string; aAnzahlEtiketten: Integer; const AppVersion, aAppVersion: string; aSetOutAsNd1, aOhneBefundStatus: Integer; aID: integer = 0): Integer;
    procedure SetzeVeraltet(const aPImitLfdNr: string; aTransacZeit: TDateTime);
  end;



implementation

uses
  Inifiles,Variants,uException, IOUtils, Math;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TLaborDaten **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TLaborDaten.DataModuleCreate(Sender: TObject);
begin
  fWhereSql := TStringList.Create;
  SetMaxRecords();
end;

procedure TLaborDaten.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TLaborDaten.IU_PruefInOut(const aPI: string; aOutIn: Integer; aTransacZeit: TDatetime; const aTransacGuid, aUserIP: string; aUserID: Integer; const aUserKz: string; NewParam: Integer; const aStatus: string; aAnzahlEtiketten: Integer; const AppVersion, aAppVersion: string; aSetOutAsNd1, aOhneBefundStatus: Integer; aID: integer = 0): Integer;
begin
  try
    prcIU_wpruef_inout.Parameters.Refresh;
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

function TLaborDaten.LadeDaten(aQuery: TADOQuery; aID: Integer; aBefundStatus: Array of TLaborDaten.TOhneBefundStatus; aOutIn: Integer; aSetOutAsNd1: TSetOutND1_Status; aQueryArt: TQueryArt; aCheckOhneBefund: Boolean): Boolean;
var
  mPara : TParameter;
  i:integer;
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

    for i := 0 to Length(aBefundStatus)-1
    do begin
      mPara := aQuery.Parameters.FindParam('OhneBefundStatus' + IntToStr(i));
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := Integer(aBefundStatus[i]);
      end;
    end;//for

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

   // aQuery.Sql.SaveToFile('Sql.txt');
    aQuery.Open;
    result := not aQuery.IsEmpty;
  except
    on E:Exception
    do Exception.Create('TLaborDaten.LadeDaten'+#13#10+ E.Message);
  end;
end;

function TLaborDaten.LadeOhneBefund(aBefundStatus: Array of TLaborDaten.TOhneBefundStatus): Boolean;
begin
  fWhereSql.Clear;
 // PrepCheckBefundWhereSql;
  PrepSetOutAsNd1WhereSql;
  PrepInOutWhereSql;
  PrepTransacZeitWhereSql;
  PrepOhneBefundWhereSql(aBefundStatus);

//      TOhneBefundStatus = ( Unbearbeitet = 0,
//                            Erledigt = 1,
//                            // Ab hier Fehler
//                            Allgemeiner_Fehler = 2,
//                            Probe_Existiert_Nicht = 3,
//                            Probe_Konnte_Nicht_Gesperrt_Werden = 4,
//                            Pruef_Existiert_Nicht = 5,
//                            Pruef_Konnte_Nicht_Gesperrt_Werden = 6,
//                            Probe_Ist_Schon_Abgeschlossen = 7,
//                            Analyse_Existiert_Nicht = 8,
//                            Wirkstoff_Fehler = 9,
//                            Bruker_Fehler = 10,
//                            Benutzer_Nicht_In_Ladis_Gefunden = 11,
//                            PruefAuftrag_Ist_Schon_Fertig = 12,
//                            Check_Ohne_Befund_Ist_nicht_Gesetzt = 13,
//                            Probe_Konnte_Nicht_Gesperrt_Werden_2 = Probe_Konnte_Nicht_Gesperrt_Werden + 100,
//                            Pruef_Konnte_Nicht_Gesperrt_Werden_2 = Pruef_Konnte_Nicht_Gesperrt_Werden + 100,
//                            Veraltet = 99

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
                      aBefundStatus,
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
    mText.Add('SELECT top '+IntToStr(fMaxRecord));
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

procedure TLaborDaten.PrepOhneBefundWhereSql(aBefundStatus: Array of TOhneBefundStatusPrivate);
var
  I: Integer;
  s : string;
begin
  s := '';
  for I := 0 to Length(aBefundStatus)-1
  do begin
    s := s + ':OhneBefundStatus' + IntToStr(i);

    if(i < Length(aBefundStatus)-1)
    then s := s + ',';
  end;//for
  fWhereSql.Add('and p.OhneBefundStatus in ('+s+')');
end;

procedure TLaborDaten.PrepSetOutAsNd1WhereSql;
begin
  fWhereSql.Add('and p.SetOutAsNd1 = :SetOutAsNd1');
end;

procedure TLaborDaten.PrepTransacZeitWhereSql;
begin
  fWhereSql.Add('and p.TransacZeit = (select max(m.TransacZeit)');
  fWhereSql.Add('                       from wpruef_inout_V m');
  fWhereSql.Add('                      where m.PiNr = p.PiNr');
  fWhereSql.Add('                        and m.OutIn = p.OutIn)');
end;

procedure TLaborDaten.SetMaxRecords;
var
  mInifile: TIniFile;
  s,s1: string;
begin
  s := ExtractFilePath(ParamStr(0));
  s1 := TPath.GetFileNameWithoutExtension(ParamStr(0));
  mInifile:= TIniFile.Create(s + s1 + '.ini');
  try
    fMaxRecord := mInifile.ReadInteger('Ohne-Befund','MaxRecords',100000);
    fMaxRecord := Max(fMaxRecord,10);
  finally
    mInifile.Free;
  end;
end;

procedure TLaborDaten.SetzeBefund(aID: Integer; aBefund: TOhneBefundStatus);
begin
  try
    prcIU_wpruef_inout.Parameters.Refresh;
    prcIU_wpruef_inout.Parameters.ParamByName('@ID').Value := aID;
    prcIU_wpruef_inout.Parameters.ParamByName('@OhneBefundStatus').Value := Integer(aBefund);
    IU_PruefInOutPrim();
  except
    on E:Exception
    do raise ELadisException.Create('TLaborDaten.SetzeBefund ' + E.Message);
  end;
end;

procedure TLaborDaten.SetzeVeraltet(const aPImitLfdNr: string; aTransacZeit: TDateTime);
begin
  try
    prcU_wpruef_inout_OhneBefundStatus.Parameters.Refresh;
    prcU_wpruef_inout_OhneBefundStatus.Parameters.ParamByName('@PImitLfd').Value := aPImitLfdNr;
    prcU_wpruef_inout_OhneBefundStatus.Parameters.ParamByName('@OhneBefundStatus').Value := Integer(TOhneBefundStatus.Veraltet);
    prcU_wpruef_inout_OhneBefundStatus.Parameters.ParamByName('@TransacZeit').Value := aTransacZeit;
    prcU_wpruef_inout_OhneBefundStatus.ExecProc;
  except
    on E: Exception
    do raise ELadisException('TLaborDaten.SetzteVeraltet'+#13+#10+E.Message);
  end;
end;



{$R *.dfm}

end.




























































