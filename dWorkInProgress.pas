unit dWorkInProgress;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Data.FmtBCD, uPruefsatz, dDB, Data.Bind.ObjectScope, Data.Bind.Components,
  Data.Bind.DBScope, Data.Bind.EngExt, Vcl.Bind.DBEngExt, Datasnap.Provider, Datasnap.DBClient, Typen;


type
  TWorkInProgressData = class(TDataModule)
    Conn: TADOConnection;
    qrWIP: TADOQuery;
    prcIU_WIP: TADOStoredProc;
    prcD_WIP: TADOStoredProc;
    prcEmptyWIP: TADOStoredProc;
    qrArchivedWIP: TADOQuery;
    prcIU_ArchivedWIP: TADOStoredProc;
    prcD_ArchivedWIP: TADOStoredProc;
    qrIsArchivEmpty: TADOQuery;
    prcU_ArchivedWIP_FakturDatum: TADOStoredProc;
    prcU_WIP_FakturDatum: TADOStoredProc;
    cdsWIP: TClientDataSet;
    cdsWIPPI: TStringField;
    cdsWIPDatei: TStringField;
    cdsWIPAnalysename: TStringField;
    cdsWIPAnalyseNr: TIntegerField;
    cdsWIPEndpreis: TFloatField;
    cdsWIPFaktuDat: TDateTimeField;
    cdsWIPKonto: TIntegerField;
    cdsWIPKost1: TIntegerField;
    cdsWIPKost2: TIntegerField;
    cdsWIPKost3: TIntegerField;
    cdsWIPKost4: TIntegerField;
    cdsWIPKost5: TIntegerField;
    cdsWIPKostBetrag1: TFloatField;
    cdsWIPKostBetrag2: TFloatField;
    cdsWIPKostBetrag3: TFloatField;
    cdsWIPKostBetrag4: TFloatField;
    cdsWIPKostBetrag5: TFloatField;
    cdsWIPKundeNr: TIntegerField;
    cdsWIPPaketNr: TIntegerField;
    cdsWIPPA_Dat: TDateTimeField;
    cdsWIPPA_Status: TStringField;
    cdsWIPPB_Nr: TStringField;
    cdsWIPPB_Status: TStringField;
    cdsWIPRabatt: TFloatField;
    cdsWIPPA_Nr: TIntegerField;
    cdsWIPVkPreis: TFloatField;
    cdsWIPKundeName: TStringField;
    cdsWIPText: TMemoField;
    prcUebernahmeWorkInProgressBackup: TADOStoredProc;
    qrSageTest: TADOQuery;
    qrBelegExists: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure ConnBeforeConnect(Sender: TObject);
    procedure cdsWIPPA_DatGetText(Sender: TField; var Text: string; DisplayText: Boolean);
  private
    fWhereSQL: TStringlist;
    function LadeWIP(aQuery: TADOQuery; const aTable, aPI, aPB: string; aUlfd: Integer; aFaktuDatum, aAngelegtAm: TDateTime; aPA: Integer; aAfterLoadPrc: TAfterLoad = nil): Boolean;
    function MakeSQL(const aTable: string): string;
    procedure SetWhereSQL_AngelegtAm;
    procedure SetWhereSQL_PA;
    procedure SetWhereSQL_PB;
    procedure SetWhereSQL_PI;
    procedure SetWhereSQL_Ulfd;
    procedure SetFaktuDatumNullWhereSQL;
    procedure SetFaktuDatumWhereSQL;
  public
    procedure NewWIP_Entry(const aPI, aText, aDateiname, aAnalysename: string; aAnalyseNr: Integer; aEndpreis: Double; aFaktuDatum: TDateTime; aKonto, aKost1, aKost2, aKost3, aKost4, aKost5: Integer; aKostBetrag1, aKostBetrag2, aKostBetrag3, aKostBetrag4, aKostBetrag5: Double; const aKundeName: string; aKundeNr, aPaketNr, aPA_Nr: Integer; const aPA_Status: string; aPA_Dat: TDateTime; const aPB_Nr, aPB_Status: string; aRabatt, aVkPreis: Double);
    function IU_ArchivedWIP(aID: Integer; const aPI, aPB: string; aPA: Integer; aPA_Datum: TDateTime; aKundeNr: Integer; const aKundeName: string; aAnalyseNr: Integer; const aAnalyseName: string; aVK_Preis, aRabatt, aEndPreis: TBCD; const aKonto: string; aPB_Status: TPruefStatus; aPA_Status: TPA_Status; aKostenstelle1, aKostenstelle2, aKostenstelle3, aKostenstelle4, aKostenstelle5: Integer; aKostBetrag1, aKostBetrag2, aKostBetrag3, aKostBetrag4, aKostBetrag5: TBCD; aFaktuDatum: TDateTime; const aPaket: string; aUlfd: Integer): Integer;
    procedure U_WIP_FakturDatum(aPA: Integer; aFakturDatum: TDateTime);
    procedure U_ArchivedWIP_FakturDatum(aPA: Integer; aFakturDatum: TDateTime);
    function IU_WorkInProgress(aID: Integer; const aPI, aPB: string; aPA: Integer; aPA_Datum: TDateTime; aKundeNr: Integer; const aKundeName: string; aAnalyseNr: Integer; const aAnalyseName: string; aVK_Preis, aRabatt, aEndPreis: Extended; const aKonto: string; aPB_Status: TPruefStatus; aPA_Status: TPA_Status; aKostenstelle1, aKostenstelle2, aKostenstelle3, aKostenstelle4, aKostenstelle5: Integer; aKostBetrag1, aKostBetrag2, aKostBetrag3, aKostBetrag4, aKostBetrag5: Extended; aFaktuDatum: TDateTime; const aPaket: string; aUlfd: Integer; aPabattPrz: real): Integer;
    procedure D_WorkInProgess(aID: Integer); overload;
    procedure D_WorkInProgess(const aPI: string); overload;
    procedure D_WorkInProgess(const aPI: string; aUlfd: Integer); overload;
    procedure EmptyWIP;
    function LadeWIP_AngelegtAm(aAngelegtAm: TDateTime): Boolean;
    function LadeWIP_PA(aPA: Integer): Boolean;
    function LadeWIP_PB(const aPB: string): Boolean;
    function LadeArchivedWIP_PI_Ulfd(const aPI: string; aUlfd: Integer): Boolean;
    function LadeWIP_PI_Ulfd(const aPI: string; aUlfd: Integer): Boolean;
    function LadeAlle: Boolean;
    function LadeArchivAlle: Boolean;
    function LadeArchivNichtFakturiert(aAfterLoadPrc: TAfterLoad = nil): Boolean;
    function LadeNichtFakturiert: Boolean;
    function isEmptyWIP: Boolean;
    procedure Backup;
    /// <summary>
    /// Prüft, ob der PA in sage vorhanden ist.
    /// Wenn ja, wird geprüft, ob eine Rechnungsnummer vorliegt.
    /// Falls vorhanden, wird sie in dem Parameter aBelegnummer,die Rechnungsart in aBelegTyp gesetzt und die Routine wird verlassen.
    /// Falls keine Rechnung vorhanden ist, wird geprüft, ob ein Lieferschein vorliegt.
    /// Wenn ja, werden aBelegnummer und aBelegTyp gesetzt.
    /// </summary>
    function BelegExists(aPA: Integer; var aBelegNummer: Integer; var aBelegTyp: string): Boolean;
    /// <summary>
    /// Prüft, ob das Flag für SageTest in der Konfig-Tabelle gesetzt ist.
    /// </summary>
    function isSageTest: Boolean;
  end;


implementation

uses
  Funktion, uException, uConvertDatum, Calls;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWorkInProgressData **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TWorkInProgressData.Backup;
begin
  try
    prcUebernahmeWorkInProgressBackup.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.Backup-> PI'+#13#10+E.Message);
  end;
end;

/// <summary>
/// Prüft, ob der PA in sage vorhanden ist.
/// Wenn ja, wird geprüft, ob eine Rechnungsnummer vorliegt.
/// Falls vorhanden, wird sie in dem Parameter aBelegnummer,die Rechnungsart in aBelegTyp gesetzt und die Routine wird verlassen.
/// Falls keine Rechnung vorhanden ist, wird geprüft, ob ein Lieferschein vorliegt.
/// Wenn ja, werden aBelegnummer und aBelegTyp gesetzt.
/// </summary>
function TWorkInProgressData.BelegExists(aPA: Integer; var aBelegNummer: Integer; var aBelegTyp: string): Boolean;
begin
  aBelegNummer := 0;
  aBelegTyp := '';
  try
    qrBelegExists.Close;
    qrBelegExists.Parameters.ParamValues['PA'] := aPA;
    qrBelegExists.Open;
    try
      result := not qrBelegExists.IsEmpty;
      if(not qrBelegExists.IsEmpty)then
      begin
        qrBelegExists.First;
        // Wenn eine Rechnungsart gefunden wurde, wird sie genommen und die Felder werden gesetzt.
        // Danach wird die Routine verlassen
        while not qrBelegExists.Eof do
        begin
          if(SameText(Trim(qrBelegExists.FieldByName('Belegart').AsString),'Sammelrechnung'))
          or(SameText(Trim(qrBelegExists.FieldByName('Belegart').AsString),'Rechnung'))
          or(SameText(Trim(qrBelegExists.FieldByName('Belegart').AsString),'Sofortrechnung')) then
          begin
            aBelegNummer := qrBelegExists.FieldByName('Belegnummer').AsInteger;
            aBelegTyp := Trim(qrBelegExists.FieldByName('Belegart').AsString);
            exit;
          end;//if
          qrBelegExists.Next;
        end;//while

        // Wenn keine Rechnungsart gefunden wurde, wird geprüft, ob es einen Lieferscheineintrag gibt.
        // Sobald ein Eintrag gefunden wird, werden die Felder gesetzt und der Prüfvorgang abgebrochen.
        qrBelegExists.First;
        while not qrBelegExists.Eof do
        begin
          if(SameText(Trim(qrBelegExists.FieldByName('Belegart').AsString),'Lieferschein'))then
          begin
            aBelegNummer := qrBelegExists.FieldByName('Belegnummer').AsInteger;
            aBelegTyp := Trim(qrBelegExists.FieldByName('Belegart').AsString);
            break;
          end;//if
          qrBelegExists.Next;
        end;//while
      end;//if
    finally
      qrBelegExists.Close;
    end;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.BelegExists'+#13#10+E.Message);
  end;
end;

procedure TWorkInProgressData.cdsWIPPA_DatGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  if (FormatDateTime('dd.mm.yyyy',TDateTimeField(Sender).AsDateTime) = '30.12.1899')
  then Text := ''
  else Text := FormatDateTime('dd.mm.yyyy',TDateTimeField(Sender).AsDateTime);
end;

procedure TWorkInProgressData.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TWorkInProgressData.DataModuleCreate(Sender: TObject);
begin
  fWhereSQL := TStringList.Create;
end;

procedure TWorkInProgressData.DataModuleDestroy(Sender: TObject);
begin
  if(Assigned(fWhereSQL))
  then FreeAndNil(fWhereSQL);
end;

procedure TWorkInProgressData.D_WorkInProgess(aID: Integer);
begin
  try
    prcD_WIP.Parameters.Refresh;
    prcD_WIP.Parameters.ParamByName('@ID').Value := aID;
    prcD_WIP.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.D_WorkInProgress -> ID'+#13#10+E.Message);
  end;
end;

procedure TWorkInProgressData.D_WorkInProgess(const aPI: string);
begin
  try
    prcD_WIP.Parameters.Refresh;
    prcD_WIP.Parameters.ParamByName('@PI').Value := aPI;
    prcD_WIP.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.D_WorkInProgress -> PI'+#13#10+E.Message);
  end;
end;

procedure TWorkInProgressData.D_WorkInProgess(const aPI: string; aUlfd: Integer);
begin
  try
    prcD_WIP.Parameters.Refresh;
    prcD_WIP.Parameters.ParamByName('@PI').Value := aPI;
    prcD_WIP.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcD_WIP.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.D_WorkInProgress -> PI + Ulfd'+#13#10+E.Message);
  end;
end;

procedure TWorkInProgressData.EmptyWIP;
begin
  try
    prcEmptyWIP.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.EmptyWIP -> PI + Ulfd'+#13#10+E.Message);
  end;
end;

function TWorkInProgressData.isEmptyWIP: Boolean;
begin
  qrIsArchivEmpty.Close;
  qrIsArchivEmpty.Open;
  result := qrWIP.IsEmpty;
  qrIsArchivEmpty.Close;
end;

/// <summary>
/// Prüft, ob das Flag für SageTest in der Konfig-Tabelle gesetzt ist.
/// </summary>
function TWorkInProgressData.isSageTest: Boolean;
begin
  try
    qrSageTest.Close;
    qrSageTest.Open;
    result := qrSageTest.FieldByName('SageTest').AsInteger = 0;
    qrSageTest.Close;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.isSageTest'+#13#10+E.Message);
  end;
end;

function TWorkInProgressData.IU_ArchivedWIP(aID: Integer; const aPI, aPB: string; aPA: Integer; aPA_Datum: TDateTime; aKundeNr: Integer; const aKundeName: string; aAnalyseNr: Integer; const aAnalyseName: string; aVK_Preis, aRabatt, aEndPreis: TBCD; const aKonto: string; aPB_Status: TPruefStatus; aPA_Status: TPA_Status; aKostenstelle1, aKostenstelle2, aKostenstelle3, aKostenstelle4, aKostenstelle5: Integer; aKostBetrag1, aKostBetrag2, aKostBetrag3, aKostBetrag4, aKostBetrag5: TBCD; aFaktuDatum: TDateTime; const aPaket: string; aUlfd: Integer): Integer;
begin
  try
    prcIU_ArchivedWIP.Parameters.Refresh;
    prcIU_ArchivedWIP.Parameters.ParamByName('@ID').Value := aID;
    prcIU_ArchivedWIP.Parameters.ParamByName('@PI').Value := aPI;
    prcIU_ArchivedWIP.Parameters.ParamByName('@PB').Value := aPB;
    prcIU_ArchivedWIP.Parameters.ParamByName('@PA').Value := aPA;

    if (DateToStr(aPA_Datum) <> '30.12.1899')
    then prcIU_ArchivedWIP.Parameters.ParamByName('@PA_Datum').Value := aPA_Datum;

    if (DateToStr(aFaktuDatum) <> '30.12.1899')
    then prcIU_ArchivedWIP.Parameters.ParamByName('@FaktuDatum').Value := aFaktuDatum;

    prcIU_ArchivedWIP.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    prcIU_ArchivedWIP.Parameters.ParamByName('@KundeName').Value := aKundeName;
    prcIU_ArchivedWIP.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    prcIU_ArchivedWIP.Parameters.ParamByName('@AnalyseName').Value := aAnalyseName;
    prcIU_ArchivedWIP.Parameters.ParamByName('@VK_Preis').Value := BcdToDouble(aVK_Preis);
    prcIU_ArchivedWIP.Parameters.ParamByName('@Rabatt').Value := BcdToDouble(aRabatt);
    prcIU_ArchivedWIP.Parameters.ParamByName('@Endpreis').Value := BcdToDouble(aEndPreis);
    prcIU_ArchivedWIP.Parameters.ParamByName('@Konto').Value := aKonto;
    prcIU_ArchivedWIP.Parameters.ParamByName('@PB_Status').Value := aPB_Status;
    prcIU_ArchivedWIP.Parameters.ParamByName('@PA_Status').Value := aPA_Status;
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt1').Value := aKostenstelle1;
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt2').Value := aKostenstelle2;
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt3').Value := aKostenstelle3;
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt4').Value := aKostenstelle4;
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt5').Value := aKostenstelle5;
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt1Betrag').Value := BcdToDouble(aKostBetrag1);
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt2Betrag').Value := BcdToDouble(aKostBetrag2);
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt3Betrag').Value := BcdToDouble(aKostBetrag3);
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt4Betrag').Value := BcdToDouble(aKostBetrag4);
    prcIU_ArchivedWIP.Parameters.ParamByName('@KoSt5Betrag').Value := BcdToDouble(aKostBetrag5);
    prcIU_ArchivedWIP.Parameters.ParamByName('@Paket').Value := aPaket;
    prcIU_ArchivedWIP.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcIU_ArchivedWIP.ExecProc;
    result := prcIU_ArchivedWIP.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.IU_ArchivedWIP'+#13#10+E.Message);
  end;
end;

function TWorkInProgressData.IU_WorkInProgress(aID: Integer; const aPI, aPB: string; aPA: Integer; aPA_Datum: TDateTime; aKundeNr: Integer; const aKundeName: string; aAnalyseNr: Integer; const aAnalyseName: string; aVK_Preis, aRabatt, aEndPreis: Extended; const aKonto: string; aPB_Status: TPruefStatus; aPA_Status: TPA_Status; aKostenstelle1, aKostenstelle2, aKostenstelle3, aKostenstelle4, aKostenstelle5: Integer; aKostBetrag1, aKostBetrag2, aKostBetrag3, aKostBetrag4, aKostBetrag5: Extended; aFaktuDatum: TDateTime; const aPaket: string; aUlfd: Integer; aPabattPrz: real): Integer;
begin
  try
    prcIU_WIP.Parameters.Refresh;
    prcIU_WIP.Parameters.ParamByName('@ID').Value := aID;
    prcIU_WIP.Parameters.ParamByName('@PI').Value := aPI;
    prcIU_WIP.Parameters.ParamByName('@PB').Value := aPB;
    prcIU_WIP.Parameters.ParamByName('@PA').Value := aPA;

    if (DateToStr(aPA_Datum) <> '30.12.1899')
    then prcIU_WIP.Parameters.ParamByName('@PA_Datum').Value := aPA_Datum;

    if (DateToStr(aFaktuDatum) <> '30.12.1899')
    then prcIU_WIP.Parameters.ParamByName('@FaktuDatum').Value := aFaktuDatum;

    prcIU_WIP.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    prcIU_WIP.Parameters.ParamByName('@KundeName').Value := aKundeName;
    prcIU_WIP.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    prcIU_WIP.Parameters.ParamByName('@AnalyseName').Value := aAnalyseName;
    prcIU_WIP.Parameters.ParamByName('@VK_Preis').Value := aVK_Preis;
    prcIU_WIP.Parameters.ParamByName('@Rabatt').Value := aRabatt;
    prcIU_WIP.Parameters.ParamByName('@Endpreis').Value := aEndPreis;
    prcIU_WIP.Parameters.ParamByName('@Konto').Value := aKonto;
    prcIU_WIP.Parameters.ParamByName('@PB_Status').Value := aPB_Status;
    prcIU_WIP.Parameters.ParamByName('@PA_Status').Value := aPA_Status;
    prcIU_WIP.Parameters.ParamByName('@KoSt1').Value := aKostenstelle1;
    prcIU_WIP.Parameters.ParamByName('@KoSt2').Value := aKostenstelle2;
    prcIU_WIP.Parameters.ParamByName('@KoSt3').Value := aKostenstelle3;
    prcIU_WIP.Parameters.ParamByName('@KoSt4').Value := aKostenstelle4;
    prcIU_WIP.Parameters.ParamByName('@KoSt5').Value := aKostenstelle5;
    prcIU_WIP.Parameters.ParamByName('@KoSt1Betrag').Value := aKostBetrag1;
    prcIU_WIP.Parameters.ParamByName('@KoSt2Betrag').Value := aKostBetrag2;
    prcIU_WIP.Parameters.ParamByName('@KoSt3Betrag').Value := aKostBetrag3;
    prcIU_WIP.Parameters.ParamByName('@KoSt4Betrag').Value := aKostBetrag4;
    prcIU_WIP.Parameters.ParamByName('@KoSt5Betrag').Value := aKostBetrag5;
    prcIU_WIP.Parameters.ParamByName('@Paket').Value := aPaket;
    prcIU_WIP.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcIU_WIP.Parameters.ParamByName('@RabattPrz').Value := aPabattPrz;
    prcIU_WIP.ExecProc;
    result := prcIU_WIP.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.IU_WorkInProgress'+#13#10+E.Message);
  end;
end;

function TWorkInProgressData.LadeAlle: Boolean;
begin
  result := LadeWIP( qrWIP
                    ,'WorkInProgress'
                    ,'' // PI
                    ,'' // PB
                    ,0  // Ulfd
                    ,0 // aFaktuDatum
                    ,0 // AngelegtAm
                    ,0 // PA
                   );
end;

function TWorkInProgressData.LadeArchivAlle: Boolean;
begin
  result := LadeWIP( qrArchivedWIP
                    ,'ArchivedWIP'
                    ,'' // PI
                    ,'' // PB
                    ,0  // Ulfd
                    ,0 // aFaktuDatum
                    ,0 // AngelegtAm
                    ,0 // PA
                   );
end;

function TWorkInProgressData.LadeArchivedWIP_PI_Ulfd(const aPI: string; aUlfd: Integer): Boolean;
begin
  fWhereSql.Clear;
  SetWhereSQL_PI;
  SetWhereSQL_Ulfd;
  result := LadeWIP( qrArchivedWIP
                    ,'ArchivedWIP'
                    ,aPI
                    ,'' // PB
                    ,aUlfd
                    ,0 // aFaktuDatum
                    ,0 // aAngelegtAm
                    ,0 // PA
                   );
end;

function TWorkInProgressData.LadeArchivNichtFakturiert(aAfterLoadPrc: TAfterLoad = nil): Boolean;
begin
  fWhereSQL.Clear;
  SetFaktuDatumNullWhereSQL;
  result := LadeWIP( qrArchivedWIP
                    ,'ArchivedWIP'
                    ,'' // PI
                    ,'' // PB
                    ,0 // Ulfd
                    ,0 // aFaktuDatum
                    ,0 // AngelegtAm
                    ,0 // PA
                   );
end;

function TWorkInProgressData.LadeNichtFakturiert: Boolean;
begin
  fWhereSQL.Clear;
  SetFaktuDatumNullWhereSQL;
  result := LadeWIP( qrWIP
                    ,'WorkInProgress'
                    ,'' // PI
                    ,'' // PB
                    ,0 // Ulfd
                    ,0 // aFaktuDatum
                    ,0 // AngelegtAm
                    ,0 // PA
                   );
end;

function TWorkInProgressData.LadeWIP(aQuery: TADOQuery; const aTable, aPI, aPB: string; aUlfd: Integer; aFaktuDatum, aAngelegtAm: TDateTime; aPA: Integer; aAfterLoadPrc: TAfterLoad = nil): Boolean;
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  result := false;
  try
    aQuery.Close;
    aQuery.Sql.Clear;
    aQuery.Sql.Text := MakeSql(aTable);
    aQuery.Sql.AddStrings(fWhereSQL);
    aQuery.Prepared := true;

    mPara := aQuery.Parameters.FindParam('PB');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aPB;
    end;

    mPara := aQuery.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aPI;
    end;

    mPara := aQuery.Parameters.FindParam('Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

    mPara := aQuery.Parameters.FindParam('FaktuDatum');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftDateTime;
      mPara.Value := aFaktuDatum;
    end;

    mPara := aQuery.Parameters.FindParam('AngelegtAm');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftDateTime;
      mPara.Value := aAngelegtAm;
    end;

    mPara := aQuery.Parameters.FindParam('PA');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPA;
    end;


//  mPara := aQuery.Parameters.FindParam('PANr');
//  if (mPara <> nil) then
//  begin
//    mPara.Direction := TParameterDirection.pdInput;
//    mPara.DataType := TFieldType.ftInteger;
//    mPara.Value := aPANr;
//    end;

//  mPara := aQuery.Parameters.FindParam('KundenNummer');
//  if (mPara <> nil) then
//  begin
//    mPara.Direction := TParameterDirection.pdInput;
//    mPara.DataType := TFieldType.ftInteger;
//    mPara.Value := aKundenNummer;
//  end;



//  mPara := aQuery.Parameters.FindParam('AnalyseArt');
//  if (mPara <> nil) then
//  begin
//    mPara.Direction := TParameterDirection.pdInput;
//    mPara.DataType := TFieldType.ftInteger;
//    mPara.Value := aAnalyseNr;
//  end;


     // LadisSaveToFile(aQuery.SQL);
    aQuery.Open;

    if not aQuery.IsEmpty
    then begin
      result := true;

      if Assigned(aAfterLoadPrc)
      then aAfterLoadPrc(aQuery);
    end
    else result := false;
  except
    on E : Exception
    do raise Exception.CreateFmt('TWorkInProgressData.LadeWIP'+#13#10+'%s',[E.Message]);
  end;
end;

function TWorkInProgressData.LadeWIP_AngelegtAm(aAngelegtAm: TDateTime): Boolean;
begin
  fWhereSql.Clear;
  SetWhereSQL_AngelegtAm;
  result := LadeWIP( qrWIP
                    ,'WorkInProgress'
                    ,'' // PI
                    ,'' // PB
                    ,0  // Ulfd
                    ,0  // aFaktuDatum
                    ,aAngelegtAm
                    ,0 // PA
                   );
end;

function TWorkInProgressData.LadeWIP_PA(aPA: Integer): Boolean;
begin
  fWhereSql.Clear;
  SetWhereSQL_PA;
  result := LadeWIP( qrWIP
                    ,'WorkInProgress'
                    ,'' // PI
                    ,'' // PB
                    ,0 // Ulfd
                    ,0 // aFaktuDatum
                    ,0 // aAngelegtAm
                    ,aPA
                   );
end;

function TWorkInProgressData.LadeWIP_PB(const aPB: string): Boolean;
begin
  fWhereSql.Clear;
  SetWhereSQL_PB;
  result := LadeWIP( qrWIP
                    ,'WorkInProgress'
                    ,'' // PI
                    ,aPB
                    ,0 // aUlfd
                    ,0 // aFaktuDatum
                    ,0 // aAngelegtAm
                    ,0 // aPA
                   );
end;

function TWorkInProgressData.LadeWIP_PI_Ulfd(const aPI: string; aUlfd: Integer): Boolean;
begin
  fWhereSql.Clear;
  SetWhereSQL_PI;
  SetWhereSQL_Ulfd;
  result := LadeWIP( qrWIP
                    ,'WorkInProgress'
                    ,aPI
                    ,'' // PB
                    ,aUlfd
                    ,0 // aFaktuDatum
                    ,0 // aAngelegtAm
                    ,0 // PA
                   );
end;

function TWorkInProgressData.MakeSQL(const aTable: string): string;
var
  mSQL: TStringlist;
begin
  mSQL := TStringlist.Create();
  try
    mSQL.Add('SELECT ID');
    mSQL.Add(',PI');
    mSQL.Add(',PB');
    mSQL.Add(',PA');
    mSQL.Add(',PA_Datum');
    mSQL.Add(',FaktuDatum');
    mSQL.Add(',KundeNr');
    mSQL.Add(',KundeName');
    mSQL.Add(',AnalyseNr');
    mSQL.Add(',AnalyseName');
    mSQL.Add(',VK_Preis');
    mSQL.Add(',Rabatt');
    mSQL.Add(',Endpreis');
    mSQL.Add(',Konto');
    mSQL.Add(',PB_Status');
    mSQL.Add(',PA_Status');
    mSQL.Add(',KoSt1');
    mSQL.Add(',KoSt1Betrag');
    mSQL.Add(',KoSt2');
    mSQL.Add(',KoSt2Betrag');
    mSQL.Add(',KoSt3');
    mSQL.Add(',KoSt3Betrag');
    mSQL.Add(',KoSt4');
    mSQL.Add(',KoSt4Betrag');
    mSQL.Add(',KoSt5');
    mSQL.Add(',KoSt5Betrag');
    mSQL.Add(',Paket');
    mSQL.Add(',PB_StatusTxt');
    mSQL.Add(',PA_StatusTxt');
    mSQL.Add(',Ulfd');
    mSQL.Add(',AngelegtAm');
    mSQL.Add(',GeaendertAm');
    mSQL.Add(',RabattPrz');
    mSQL.Add('  FROM ' + aTable);
    mSQL.Add('where 1=1');
    result := mSQL.Text;
  finally
    mSQL.Free;
  end;
end;

procedure TWorkInProgressData.NewWIP_Entry(const aPI, aText, aDateiname, aAnalysename: string; aAnalyseNr: Integer; aEndpreis: Double; aFaktuDatum: TDateTime; aKonto, aKost1, aKost2, aKost3, aKost4, aKost5: Integer; aKostBetrag1, aKostBetrag2, aKostBetrag3, aKostBetrag4, aKostBetrag5: Double; const aKundeName: string; aKundeNr, aPaketNr, aPA_Nr: Integer; const aPA_Status: string; aPA_Dat: TDateTime; const aPB_Nr, aPB_Status: string; aRabatt, aVkPreis: Double);
begin
  cdsWIP.Append;
  cdsWIP['PI'] := aPI;
  cdsWIP['Text'] := aText;
  cdsWIP['Datei'] := aDateiname;
  cdsWIP['Analysename'] := aAnalysename;
  cdsWIP['AnalyseNr'] := aAnalyseNr;
  cdsWIP['Endpreis'] := aEndpreis;
  cdsWIP['FaktuDat'] := aFaktuDatum;
  cdsWIP['Konto'] := aKonto;
  cdsWIP['Kost1'] := aKost1;
  cdsWIP['Kost2'] := aKost2;
  cdsWIP['Kost3'] := aKost3;
  cdsWIP['Kost4'] := aKost4;
  cdsWIP['Kost5'] := aKost5;
  cdsWIP['KostBetrag1'] := aKostBetrag1;
  cdsWIP['KostBetrag2'] := aKostBetrag2;
  cdsWIP['KostBetrag3'] := aKostBetrag3;
  cdsWIP['KostBetrag4'] := aKostBetrag4;
  cdsWIP['KostBetrag5'] := aKostBetrag5;
  cdsWIP['KundeNr'] := aKundeNr;
  cdsWIP['PaketNr'] := aPaketNr;
  cdsWIP['PA_Dat'] := aPA_Dat;
  cdsWIP['PA_Status'] := aPA_Status;
  cdsWIP['PB_Nr'] := aPB_Nr;
  cdsWIP['PB_Status'] := aPB_Status;
  cdsWIP['Rabatt'] := aRabatt;
  cdsWIP['PA_Nr'] := aPA_Nr;
  cdsWIP['VkPreis'] := aVkPreis;
  cdsWIP['KundeName'] := aKundeName;
  cdsWIP.Post;
end;

procedure TWorkInProgressData.SetFaktuDatumNullWhereSQL;
begin
  fWhereSQL.Add(' and FaktuDatum is Null');
end;

procedure TWorkInProgressData.SetFaktuDatumWhereSQL;
begin
  fWhereSQL.Add(' and FaktuDatum = :FaktuDatum');
end;

procedure TWorkInProgressData.SetWhereSQL_AngelegtAm;
begin
  fWhereSQL.Add(' and AngelegtAm = :AngelegtAm');
end;

procedure TWorkInProgressData.SetWhereSQL_PA;
begin
  fWhereSQL.Add(' and PA = :PA');
end;

procedure TWorkInProgressData.SetWhereSQL_PB;
begin
  fWhereSQL.Add(' and PB = :PB');
end;

procedure TWorkInProgressData.SetWhereSQL_PI;
begin
  fWhereSQL.Add(' and PI = :PI');
end;

procedure TWorkInProgressData.SetWhereSQL_Ulfd;
begin
  fWhereSQL.Add(' and Ulfd = :Ulfd');
end;

procedure TWorkInProgressData.U_ArchivedWIP_FakturDatum(aPA: Integer; aFakturDatum: TDateTime);
begin
  try
    prcU_ArchivedWIP_FakturDatum.Parameters.Refresh;
    prcU_ArchivedWIP_FakturDatum.Parameters.ParamByName('@PA').Value := aPA;
    prcU_ArchivedWIP_FakturDatum.Parameters.ParamByName('@FaktuDatum').Value := aFakturDatum;
    prcU_ArchivedWIP_FakturDatum.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.U_ArchivedWIP_FakturDatum'+#13#10+E.Message);
  end;
end;

procedure TWorkInProgressData.U_WIP_FakturDatum(aPA: Integer; aFakturDatum: TDateTime);
begin
  try
    prcU_WIP_FakturDatum.Parameters.Refresh;
    prcU_WIP_FakturDatum.Parameters.ParamByName('@PA').Value := aPA;
    prcU_WIP_FakturDatum.Parameters.ParamByName('@FaktuDatum').Value := aFakturDatum;
    prcU_WIP_FakturDatum.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TWorkInProgressData.U_WIP_FakturDatum'+#13#10+E.Message);
  end;
end;

end.









































