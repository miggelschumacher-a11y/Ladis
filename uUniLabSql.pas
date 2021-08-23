unit uUniLabSql;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, uUniLabCsv, TypInfo,
  Typen, Calls, Sonstig, NetzIO, Windows, Forms, Controls, IdBaseComponent,
  IdComponent, IdTCPConnection, IdTCPClient, IdExplicitTLSClientServerBase,
  IdMessageClient, IdSMTPBase, Datasnap.DBClient, IniFiles, uLkJSON;

type
  TdUniLabSql = class(TDataModule)
    UniLabDB: TADOConnection;
    Query: TADOQuery;
    qrMaster: TADOQuery;
    qrDetail: TADOQuery;
    qrHistMaster: TADOQuery;
    qrEmail: TADOQuery;
    qrParameter: TADOQuery;
    qrParameterID: TAutoIncField;
    qrParameterCSM_Parameter: TStringField;
    qrParameterLadisSatz: TIntegerField;
    qrParametercalcBezeichnung: TStringField;
    qrDetail01: TADOQuery;
    qrParameterHighLimit: TStringField;
    qrSatz: TADOQuery;
    qrParameterLadisAnalyseNr: TIntegerField;
    qrParametertestcode: TStringField;
    qrParametercategoryDesc: TStringField;
    qrParametertest_id: TIntegerField;
    qrKonfig: TADOQuery;
    qrCopyMaster: TADOQuery;
    ADOStoredProc1: TADOStoredProc;
    procedure qrMasterAfterOpen(DataSet: TDataSet);
    procedure qrDetailAfterOpen(DataSet: TDataSet);
    procedure qrHistMasterAfterOpen(DataSet: TDataSet);
    procedure qrEmailAfterOpen(DataSet: TDataSet);
    procedure qrEmailNewRecord(DataSet: TDataSet);
    procedure qrEmailBeforeEdit(DataSet: TDataSet);
    procedure qrParameterAfterOpen(DataSet: TDataSet);
    procedure DataModuleDestroy(Sender: TObject);
    procedure qrParameterCalcFields(DataSet: TDataSet);
    procedure qrMasterAfterScroll(DataSet: TDataSet);
    procedure qrHistMasterBeforeDelete(DataSet: TDataSet);
    procedure UniLabDBBeforeConnect(Sender: TObject);
    procedure UniLabDBAfterConnect(Sender: TObject);
    procedure qrParameterBeforeRefresh(DataSet: TDataSet);
    procedure qrParameterBeforeDelete(DataSet: TDataSet);
    procedure DataModuleCreate(Sender: TObject);
  private
    FParaFixData: ParaFixType;
    FParaTexte: TStringlist;
    FprpDevMode: Boolean;
    procedure DoRefresh(DataSet: TDataSet);
    procedure DoDelete(DataSet: TDataSet; aID : Integer);
    procedure ClearParaText;
    class procedure erstelleMasterBaseSQL(aSql : TStrings);
    function getFormatErgebnis(aPruefSatz : PruefType; aAnalyseSatz : AnalyseType; aIndex : Integer): string;
  public
    class procedure ShowFehlerInfo(E : Exception);
    class function genInSql(const aValueName : string; aParas : TStrings): string;
    class function sucheAuftrag(const aPI : string): Boolean; overload;
    class function sucheAuftrag(const aPI: string; aLfdNr : Integer): Integer; overload;
    class function sucheAuftrag(const aPI : string;aLfdNr : Integer; out aID : Integer): Boolean; overload;
    class procedure Refresh(aDataset : TDataset; aIndexField : string = 'ID');
    function Load(aPara : TStrings): Boolean;
    procedure LoadAuftrag(aID : Integer); overload;
    function LoadAuftrag(aPI, aLfdNr : integer): Boolean; overload;
    procedure UpdateProbe(aID : Integer; const aLadisPI : string; aStatus : TUniLabCSV.TStatus);
    procedure UpdatePA(aID, aPA: Integer);
    procedure setPruefAnalyseArt(aID,aAnalyseArt : Integer);
    procedure setPruefMasterData(aID : Integer; aData : TStrings);
    procedure setAnalyseErgebnis(aID : Integer; const aErgebnis, aEinheit : string);
    function getErgebnis(aErgebnisCSV, aErgebnisJson, aDetailIDs : TStringlist): Boolean;
    procedure setMasterStatus(aID : Integer; aStatus : TUniLabCSV.TStatus);
    procedure setDetailStatus(aIDs : array of Integer; aStatus : TUniLabCSV.TStatus);
    procedure resetAnalyse(aMasterID : Integer);
    procedure deleteAnalyse(aMasterID : Integer);
    function loadSaetze(aMasterID : Integer; aSaetze : TStringlist = nil): Boolean;
    procedure deleteDetails(aMasterID : Integer);
    function VersandinHistorie(const aDaten, aAbsenderEmail, aDateiname : String; aEmpfaengerEmail : TStrings): Integer;
    procedure setDataCSM(aProbe : ProbenType; aNoRefreshHandles : array of THandle); overload;
    procedure setDataCSM(aProbe : ProbenType; aNoRefreshHandles : array of THandle; aAuftragID : Integer); overload;
    function LadeVersandHistorie(aPara : TStringlist): Boolean;
    procedure getVersandEmails(aPara : TStrings; aEmails : TStrings);
    procedure LoadLadisPara;
    procedure BestimmeGrenzen(aAuftragID, aFixListNr, aAnalyseNr : Integer;var aPruefSatz : PruefType; aUberschreiben : Boolean);
    procedure bestimmeSatz(const aParameter, aHighLimit : string; out oSatzNr : Integer; out oAnalyseNr : integer; out oID : Integer); overload;
    procedure bestimmeSatz(aAnalyseNr, aSatzNr : Integer; out oHighLimit : string; out oID : Integer); overload;
    function findAnalyseNr(aAnalyseNr : Integer): Boolean;
    class function CheckAnalyseNr(aPI, aAnalyse : Integer; aFehlerliste : TStrings): Boolean; static;
    function findParameter(const aParameter : string): Boolean;
    function holeAnalysenNummern(aMasterID : Integer; aAnalysenNrListe : TStrings): Boolean;
    class function AddAuftrag(aProbenData : ProbenType; aFromPI, aLfdNr, aAnalyseArt : Integer; const aBenutzer : string): Integer; static;
    class function CheckAuftrag(aProbenData : ProbenType; aLfdNr : Integer; aFehlerliste : TStrings): Boolean; static;
    procedure Send2Worklist(aPI : string; aLfdNr : Integer; aWorklistName : string; aAnalyseart: Integer; aAnalyseDesc : string; aTermin : string; aKunde : string; aProbedesc : string; aLand : string; aStruktur : string; aProdukt : string);
    procedure Send2WorklistLOG(aPI : string; aLfdNr : Integer; aAnalyseart: Integer; aKuerzel : string);
    class procedure StaticSend2WorklistLOG(aPI : string; aLfdNr : Integer; aAnalyseart: Integer; aKuerzel : string); static;
    procedure getUserMemoLists(aUserNr: Integer; out oListeVonNamen: TStringList);
    procedure getUserMemoAnalysis(aUserNr: Integer; aListeName: string; out oListeVonAnalyen: TStringList);
    procedure SendProbe2DB(PSatz : ProbenType);
    procedure SendPruef2DB(PrSatz : PruefType);
    class procedure Static_SendProbe2DB(PSatz : ProbenType);
    class procedure Static_SendPruef2DB(PrSatz : PruefType);
  end;

var
  dUniLabSql: TdUniLabSql;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses Variants,Dialogs, Funktion, uEmail, uException;

{
*************************************************************************************************************************************************************************************************************************************************** TdUniLabSql ****************************************************************************************************************************************************************************************************************************************************
}
class function TdUniLabSql.AddAuftrag(aProbenData : ProbenType; aFromPI, aLfdNr, aAnalyseArt : Integer; const aBenutzer : string): Integer;
var
  mAltData, mNeuData : TdUniLabSql;
  mAnSatz : AnalyseType;
  mPruefSatz : PruefType;
  mParaID, i : Integer;
  mHighLimit : string;
  mFehlerList : TStringlist;
begin
  result := 0;
  mAltData := TdUniLabSql.Create(nil);
  mNeuData := TdUniLabSql.Create(nil);
  mFehlerList := TStringlist.Create;
  try
    if not mNeuData.CheckAuftrag(aProbenData,aLfdNr,mFehlerList) then
      exit;
    try
      // Neuen Auftrag vorbereiten
      mNeuData.LoadAuftrag(0);
      mNeuData.UniLabDB.BeginTrans;
      // Irgendeinen Auftrag mit der PI laden
      mAltData.LoadAuftrag(aFromPI, 0);
      if (mAltData.qrMaster.RecordCount = 1)and(mAltData.qrMaster.FieldByName('LadisAnalyseArt').AsString = '') then
      begin
        // Es gibt nur einen Datensatz, der der urspr�nglich eigelesen sein sollte.
        // Diesen mit mit der Analyseart aus den Paramtern f�llen.
        mAltData.qrMaster.Edit;
        mAltData.qrMaster['LadisAnalyseArt'] := aAnalyseArt;
        mAltData.qrMaster.Post;
        result := mAltData.qrMaster.FieldByName('ID').AsInteger;
      end
      else if mAltData.qrMaster.RecordCount > 0 then
      begin
        // Es gibt mehr als einen Datensatz.
        // Daher neuen Datensatz anlegen.
        mNeuData.qrMaster.Append;
        mNeuData.qrMaster['LadisAnalyseArt'] := aAnalyseArt;
        mNeuData.qrMaster['LfdNr'] := aLfdNr;
        if Trim(aBenutzer) <> '' then
          mNeuData.qrMaster['ImportDatei'] := 'Manuell eingefügt von ' + aBenutzer
        else
          mNeuData.qrMaster['ImportDatei'] := 'Manuell eingefügt';
        mNeuData.qrMaster['KundenNr'] :=  aProbenData.KundenNummer0;
        mNeuData.qrMaster['Status'] := GetEnumName(TypeInfo(TUniLabCSV.TStatus),Ord(TUniLabCSV.TStatus.Manuell));
        mNeuData.qrMaster['LadisPI'] := aFromPI;
        mNeuData.qrMaster['Artikelnummer'] := mAltData.qrMaster.FieldByName('Artikelnummer').Value;
        mNeuData.qrMaster['ArtikelBez'] := mAltData.qrMaster.FieldByName('ArtikelBez').Value;
        mNeuData.qrMaster['SampleCode'] := mAltData.qrMaster.FieldByName('SampleCode').Value;
        mNeuData.qrMaster.Post;
        result := mNeuData.qrMaster.FieldByName('ID').AsInteger;
      end
      else
        raise Exception.CreateFmt('PI: %d - Kann Datensatz nicht in CSM-Tabelle finden!',[aFromPI]);

      if(aProbenData.PruefAuftrag[aLfdNr].Art > 0)then
      begin
        GetAnalyseArt(aProbenData.PruefAuftrag[aLfdNr].Art,mAnSatz);
        GetPruefung(aProbenData.PiDat, aProbenData.PILfd, aLfdNr, mPruefSatz);
        for i := 1 to mAnSatz.AnzahlWerte do
        begin
          if(mPruefSatz.Messwert[i].FixListItem > 0) then
          begin
            mHighLimit := '';
            mParaID := 0;
            mNeuData.bestimmeSatz(mPruefSatz.Analyseart, mPruefSatz.Messwert[i].FixListItem, mHighLimit, mParaID);
            mNeuData.qrDetail.Append();
            mNeuData.qrDetail['FK_Master'] := result;
            mNeuData.qrDetail['FK_Parameter'] := mParaID;
            mNeuData.qrDetail['Status'] := GetEnumName(TypeInfo(TUniLabCSV.TStatus),Ord(TUniLabCSV.TStatus.Manuell));
            mNeuData.qrDetail['HighLimit'] := mHighLimit;
            mNeuData.qrDetail.Post;
          end;
        end;
      end;

      // Irgendeinen Auftrag mit der PI laden
//      if mAltData.qrMaster.RecordCount > 0 then
//      begin
//        // Daten aus vorhandenen Auftrag kopieren.
//        mNeuData.qrMaster['Artikelnummer'] := mAltData.qrMaster.FieldByName('Artikelnummer').Value;
//        mNeuData.qrMaster['ArtikelBez'] := mAltData.qrMaster.FieldByName('ArtikelBez').Value;
//        mNeuData.qrMaster['SampleCode'] := mAltData.qrMaster.FieldByName('SampleCode').Value;
//      end
//      else
//      begin
//        // Falls alle Aufträge gelöscht wurden, gibt nichts mehr, aus dem die Daten kopiert werden können.
//        mNeuData.qrMaster['Artikelnummer'] := Strip(aProbenData.Produkt);
//        mNeuData.qrMaster['ArtikelBez'] := Strip(aProbenData.Charge1);
//        mNeuData.qrMaster['SampleCode'] := 'Nicht vorhanden';
//      end;
      mNeuData.UniLabDB.CommitTrans;
    except
      on E : Exception do
      begin
        LadisMessage(E.Message, mtWarning);
        mNeuData.UniLabDB.RollbackTrans;
      end;
    end;

  finally
    if mFehlerList.Count > 0 then
    begin
      LadisMessage(mFehlerList.Text,mtWarning);
      Trace(mFehlerList.Text);
    end;
    mFehlerList.Free;
    mNeuData.Free;
    mAltData.Free;
  end;
end;

procedure TdUniLabSql.BestimmeGrenzen(aAuftragID, aFixListNr, aAnalyseNr : Integer;var aPruefSatz : PruefType; aUberschreiben : Boolean);
var
  mAnsatz : AnalyseType;
  mParaFix : ParaFixType;
  i : integer;
begin
  if(aFixListNr = 14)then
  begin
    try
      GetAnalyseArt(aAnalyseNr,mAnsatz);
      for I := 1 to mAnSatz.AnzahlWerte do
      begin
        GetParaFix(mAnSatz.Teil[i].FixListeNr,aPruefSatz.Messwert[i].FixListItem,mParaFix);
        if (mParaFix.Methode>0) and (aPruefSatz.BestGrenzen[i].Eingetragen <> 27) or aUberschreiben then  // oder anderes Kz verwenden
        begin
          if not qrDetail.Active or (aAuftragID <> qrMaster.FieldByName('ID').AsInteger) then
            LoadAuftrag(aAuftragID);

          if qrDetail.Locate('FK_Master;LadisSatz',VarArrayOf([aAuftragID,mParaFix.Nummer]),[])then
          begin
            aPruefSatz.BestGrenzen[i].MinWertGruen:= 0;
            aPruefSatz.BestGrenzen[i].MaxWertGruen:= ValR(qrDetail.FieldByName('HighLimit').AsString);
            aPruefSatz.BestGrenzen[i].MinWertGelb := 0;
            aPruefSatz.BestGrenzen[i].MaxWertGelb := 0;
            aPruefSatz.BestGrenzen[i].MaxWertNn   := 0;
            aPruefSatz.BestGrenzen[i].MaxWertNb   := 0;
            SetStr(qrDetail.FieldByName('Einheit').AsString,
                   aPruefSatz.BestGrenzen[i].Einheit,
                   SizeOf(aPruefSatz.BestGrenzen[i].Einheit));
            aPruefSatz.BestGrenzen[i].dp          := mParaFix.Vorgaben.dp;
            aPruefSatz.BestGrenzen[i].Eingetragen := 27;
          end;
        end;
      end;
    except
      on E : Exception do
      begin
        LadisMessage(E.Message,mtWarning);
      end;
    end;
  end;
end;

procedure TdUniLabSql.bestimmeSatz(aAnalyseNr, aSatzNr : Integer; out oHighLimit : string; out oID : Integer);
var
  mWert1,mWert2 : Double;
  s : string;
begin
  try
    oHighLimit := '';
    oID := -1;
    qrSatz.Close;
    qrSatz.SQL.Clear;
    qrSatz.SQL.Add('select * from CSM_Parameter_LadisSatz');
    qrSatz.SQL.Add('where LadisAnalyseNr = :LadisAnalyseNr');
    qrSatz.SQL.Add('and LadisSatz = :LadisSatz');
    qrSatz.Parameters.ParamByName('LadisAnalyseNr').DataType := ftInteger;
    qrSatz.Parameters.ParamByName('LadisAnalyseNr').Value := aAnalyseNr;
    qrSatz.Parameters.ParamByName('LadisSatz').DataType := ftInteger;
    qrSatz.Parameters.ParamByName('LadisSatz').Value := aSatzNr;
    qrSatz.Open;
    oID := qrSatz.FieldByName('ID').AsInteger;
    oHighLimit := qrSatz.FieldByName('HighLimit').AsString;
  except
    on E : Exception do
      LadisMessage(E.Message,mtWarning);
  end;
end;

procedure TdUniLabSql.bestimmeSatz(const aParameter, aHighLimit : string; out oSatzNr : Integer; out oAnalyseNr : integer; out oID : Integer);
var
  mWert1,mWert2 : Double;
  s : string;
begin
  oSatzNr := -1;
  oAnalyseNr := -1;
  oID := -1;
  qrSatz.Close;
  qrSatz.SQL.Clear;
  qrSatz.SQL.Add('select * from CSM_Parameter_LadisSatz');
  qrSatz.SQL.Add('where CSM_Parameter = :CSM_Parameter');
  qrSatz.Parameters.ParamByName('CSM_Parameter').DataType := ftString;
  qrSatz.Parameters.ParamByName('CSM_Parameter').Value := aParameter;
  qrSatz.Open;
  try
    if qrSatz.IsEmpty then
      exit;

    if qrSatz.RecordCount = 1 then
    begin
      oSatzNr := qrSatz.FieldByName('LadisSatz').AsInteger;
      oAnalyseNr := qrSatz.FieldByName('LadisAnalyseNr').AsInteger;
      oID := qrSatz.FieldByName('ID').AsInteger;
      exit;
    end;

    qrSatz.First;
    while not qrSatz.Eof do
    begin
      mWert1 := ValR(aHighLimit);
      s := qrSatz.FieldByName('HighLimit').AsString;
      if(Pos('>', s) > 0)then
      begin
        s := StringReplace(s,'>', '',[rfReplaceAll]);
        mWert2 := ValR(s);
        if mWert1 > mWert2 then
        begin
          oSatzNr := qrSatz.FieldByName('LadisSatz').AsInteger;
          oAnalyseNr := qrSatz.FieldByName('LadisAnalyseNr').AsInteger;
          oID := qrSatz.FieldByName('ID').AsInteger;
          exit;
        end;
      end;

      if(Pos('<', s) > 0)then
      begin
        s := StringReplace(s,'<', '',[rfReplaceAll]);
        mWert2 := ValR(s);
        if mWert1 < mWert2 then
        begin
          oSatzNr := qrSatz.FieldByName('LadisSatz').AsInteger;
          oAnalyseNr := qrSatz.FieldByName('LadisAnalyseNr').AsInteger;
          oID := qrSatz.FieldByName('ID').AsInteger;
          exit;
        end;
      end;
      qrSatz.Next;
    end;
  finally
    qrSatz.Filtered := false;
  end;
end;

class function TdUniLabSql.CheckAnalyseNr(aPI, aAnalyse : Integer; aFehlerliste : TStrings): Boolean;
var
  mPruefData : TdUniLabSql;
begin
  result := false;
  mPruefData := TdUniLabSql.Create(nil);
  try
    if not mPruefData.findAnalyseNr(aAnalyse)then
    begin
      aFehlerListe.Add('Ihre Auswahl kann nicht in importierte CSM-Aufträge zugefügt werden!');
      aFehlerListe.Add('---------------------');
      aFehlerListe.Add(Format('PI: %d', [aPI]));
      aFehlerListe.Add(Format('Für Analyse: "%d" gibt es keine Zuordung in der Datenbank!',[aAnalyse]));
    end;
  finally
    mPruefData.Free;
  end;
  result := aFehlerListe.Count = 0;
end;

class function TdUniLabSql.CheckAuftrag(aProbenData : ProbenType; aLfdNr : Integer; aFehlerliste : TStrings): Boolean;
var
  mAnSatz : AnalyseType;
  mPruefSatz : PruefType;
  mParaID, i : Integer;
  mHighLimit : string; // Ist hier nur Dummy
  mPruefData : TdUniLabSql;
begin
  aFehlerliste.Clear;
  mPruefData := TdUniLabSql.Create(nil);
  try
    if(aProbenData.PruefAuftrag[aLfdNr].Art > 0)then
    begin
      if not mPruefData.CheckAnalyseNr(ValI(GetPiKey(aProbenData.PIDat,aProbenData.PILfd)),
                                       aProbenData.PruefAuftrag[aLfdNr].Art, aFehlerliste)then
        exit;
      GetAnalyseArt(aProbenData.PruefAuftrag[aLfdNr].Art,mAnSatz);
      GetPruefung(aProbenData.PiDat, aProbenData.PILfd, aLfdNr, mPruefSatz);
      for i := 1 to mAnSatz.AnzahlWerte do
      begin
        if mPruefSatz.Messwert[i].FixListItem > 0 then
        begin
          mHighLimit := '';
          mParaID := 0;
          mPruefData.bestimmeSatz(mPruefSatz.Analyseart, mPruefSatz.Messwert[i].FixListItem, mHighLimit, mParaID);
          if(mParaID = 0)then
          begin
            if aFehlerListe.Count > 0 then
              aFehlerListe.Add('---------------------');
            aFehlerListe.Add(Format('PI: %s  ULfdNr: %d', [GetPiKey(aProbenData.PIDat,aProbenData.PILfd), aLfdnr]));
            aFehlerListe.Add(Format('Für Analyse: "%d" mit der SatzNr "%d" gibt es keine Zuordung in der Datenbank!',[mPruefSatz.Analyseart,mPruefSatz.Messwert[i].FixListItem]));
          end;
        end;
      end;

      if aFehlerListe.Count > 0 then
      begin
        aFehlerListe.Insert(0,'Ihre Auswahl kann nicht in importierte CSM-Aufträge zugefügt werden!');
        aFehlerListe.Insert(1,'---------------------');
      end;
    end;
  finally
    mPruefData.Free;
  end;


  result := aFehlerListe.Count = 0;
end;

procedure TdUniLabSql.ClearParaText;
var
  I: Integer;
begin
  for I := 0 to FParaTexte.Count-1 do
  begin
    if Assigned(FParaTexte.Objects[i]) then
      FParaTexte.Objects[i].Free;
  end;
  FParaTexte.Clear;
end;

procedure TdUniLabSql.DataModuleCreate(Sender: TObject);
begin
  FParaTexte := TStringlist.Create;
end;

procedure TdUniLabSql.DataModuleDestroy(Sender: TObject);
begin
  ClearParaText;
  FParaTexte.Free;
end;

procedure TdUniLabSql.deleteAnalyse(aMasterID : Integer);
begin
  try
    query.Close;
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('delete CSM_Master where ID = :ID');
    query.SQL.Add('and Status = :Status');
    query.Parameters.ParamByName('ID').DataType := ftInteger;
    query.Parameters.ParamByName('ID').Value := aMasterID;
    query.Parameters.ParamByName('Status').DataType := ftString;
    query.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TUniLabCSV.TStatus),Ord(TUniLabCSV.TStatus.Manuell));
    query.ExecSQL;
    { DONE : Kommentar einbauen}
    if(query.RowsAffected = 0)then
      resetAnalyse(aMasterID);
  except
    on E : Exception do
      LadisMessage(e.Message, mtWarning);
  end;
end;

procedure TdUniLabSql.deleteDetails(aMasterID : Integer);
begin
  try
    query.Close;
    query.Parameters.Clear;
    query.SQL.Clear;
    query.SQL.Add('delete from CSM_Detail where FK_Master = :MasterID');
    query.Parameters.ParamByName('MasterID').DataType := ftInteger;
    query.Parameters.ParamByName('MasterID').Value := aMasterID;
    query.ExecSQL;
  except
    on E : Exception do
      LadisMessage(e.Message, mtWarning);
  end;
end;

procedure TdUniLabSql.DoDelete(DataSet: TDataSet; aID : Integer);
begin
  Query.Close;
  Query.SQL.Clear;
  Query.SQL.Add('Delete from CSM_Parameter_LadisSatz where ID = :ID');
  Query.Parameters.ParamValues['ID'] := aID;
  Query.ExecSQL;
end;

procedure TdUniLabSql.DoRefresh(DataSet: TDataSet);
var
  i : integer;
begin
  i := DataSet.FieldByName('ID').AsInteger;
  DataSet.Close;
  DataSet.Open;
  DataSet.Locate('ID',i,[]);

end;

class procedure TdUniLabSql.erstelleMasterBaseSQL(aSql : TStrings);
begin
  aSQL.Add('SELECT ID');
  aSQL.Add(',Artikelnummer');
  aSQL.Add(',ArtikelBez');
  aSQL.Add(',Status');
  aSQL.Add(',EingangAm');
  aSQL.Add(',LadisPI');
  aSQL.Add(',KundenNr');
  aSQL.Add(',LadisAnalyseArt');
  aSQL.Add(',ImportDatei');
  aSQL.Add(',SampleCode');
  aSQL.Add(',LfdNr');
  aSQL.Add('FROM CSM_Master');
end;

function TdUniLabSql.findAnalyseNr(aAnalyseNr : Integer): Boolean;
begin
  result := false;
  try
    query.Close;
    query.SQL.Clear;
    query.Parameters.Clear;
    query.Sql.Add('SELECT ID');
    query.Sql.Add('from CSM_Parameter_LadisSatz');
    query.Sql.Add('where LadisAnalyseNr = :AnalyseNr');
    query.Prepared := true;
    query.Parameters.ParamByName('AnalyseNr').DataType := ftInteger;
    query.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
    query.Open;
    result := not query.IsEmpty;
    query.Close;
  except
    on E : Exception do
      LadisMessage(E.Message,mtWarning);
  end;
end;

function TdUniLabSql.findParameter(const aParameter : string): Boolean;
begin
  result := false;
  try
    query.Close;
    query.SQL.Clear;
    query.Parameters.Clear;
    query.Sql.Add('SELECT ID');
    query.Sql.Add('from CSM_Parameter_LadisSatz');
    query.Sql.Add('where CSM_Parameter = :Parameter');
    query.Prepared := true;
    query.Parameters.ParamByName('Parameter').DataType := ftString;
    query.Parameters.ParamByName('Parameter').Value := aParameter;
    query.Open;
    result := not query.IsEmpty;
    query.Close;
  except
    on E : Exception do
      LadisMessage(E.Message,mtWarning);
  end;
end;

class function TdUniLabSql.genInSql(const aValueName : string; aParas : TStrings): string;
var
  s,s1: string;
  I: Integer;
begin
  i := 1;
  s := '';
  s1 := Trim(aParas.Values[aValueName]);
  while(s1 <> '') or (i = 1)do
  begin
    if s1 <> '' then
    begin
      if s <> '' then
        s := s + ',';
      s := s + '''' + s1 + '''';
    end;
    s1 := Trim(aParas.Values[Format(aValueName + '%.2d', [i])]);
    Inc(i);
  end;
  result := s;
end;

function TdUniLabSql.getErgebnis(aErgebnisCSV, aErgebnisJson, aDetailIDs : TStringlist): Boolean;
var
  mPI,
  mSampleCode,
  mCmpSampleCode,
  mErgebnis,
  mZeile : string;
  i,
  mAnzSampleCode : Integer;
  mJsMasterList,
  mJsDetailList : TlkJSONlist;
  mJsMaster,
  mJsDetail : TlkJSONobject;
begin
  result := false;
  mJsDetailList := nil;
  mJsMaster := nil;
  mJsMasterList := TlkJSONlist.Create;
  try
    aErgebnisCSV.Clear;
    aErgebnisJson.Clear;
    aDetailIDs.Clear;
    query.Close;
    query.SQL.Clear;
    query.Parameters.Clear;

    query.Sql.Add('SELECT distinct d.ID');
    query.Sql.Add(',d.Ergebnis');
    query.Sql.Add(',d.Einheit');
    query.Sql.Add(',d.Status');
    query.Sql.Add(',d.Codierung');
    query.Sql.Add(',p.Csm_Parameter');
    query.Sql.Add(',d.Methode');
    query.Sql.Add(',d.HighLimit');
    query.Sql.Add(',m.Artikelnummer');
    query.Sql.Add(',m.ArtikelBez');
    query.Sql.Add(',m.Status');
    query.Sql.Add(',m.SampleCode');
    query.Sql.Add(',m.LadisPI');
    query.Sql.Add(',m.KundenNr');
    query.Sql.Add('from CSM_Detail d');
    query.Sql.Add('join CSM_Master m on m.ID = d.FK_Master');
    query.Sql.Add('join CSM_Parameter_LadisSatz p on p.ID = d.FK_Parameter');

    query.Sql.Add('where d.Status = :Status');
    query.Prepared := true;
    query.Parameters.ParamByName('Status').DataType := ftString;
    query.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TUniLabCSV.TStatus),Ord(TUniLabCSV.TStatus.NichtVersendet));
  //  query.Sql.SaveToFile('sql.txt');
    query.Open;
    if query.IsEmpty then
      exit;
    mSampleCode := '';
    mCmpSampleCode := '';
    mPI := '';
    mAnzSampleCode := 0;
    result := true;
    i := 0;
    while not query.Eof do
    begin
      if not query.FieldByName('Ergebnis').IsNull then
        mErgebnis := Trim(query.FieldByName('Ergebnis').AsString)
      else
        mErgebnis := '';

      if(mCmpSampleCode <> query.FieldByName('SampleCode').AsString)then
      begin
        if Assigned(mJsDetailList) and Assigned(mJsMaster) then
        begin
          mJsMaster.Add('Parameters',mJsDetailList);
          mJsMasterList.Add(mJsMaster);
        end;

        aErgebnisCSV.Add(TUniLabFertigwareCSV.getHeader(TUniLabCSV.Delimiter));
  //      aErgebnis.Add(TUniLabFertigwareCSV.getHeader(TUniLabCSV.Delimiter)+ TUniLabCSV.Delimiter + 'PI Intertek');
        mSampleCode := query.FieldByName('SampleCode').AsString;
        mJsMaster := TlkJSONobject.Create();
        mJsMaster.Add('SampleCode', query.FieldByName('SampleCode').AsString);
        mJsMaster.Add('KundenNr', query.FieldByName('KundenNr').AsString);
        mJsMaster.Add('Artikelnummer', TlkJSONstring.Generate(query.FieldByName('Artikelnummer').AsString));
        mJsMaster.Add('ArtikelBez', query.FieldByName('ArtikelBez').AsString);
        mJsMaster.Add('PI', query.FieldByName('LadisPI').AsString);
        mJsDetailList := TlkJSONlist.Create();
        mPI := query.FieldByName('LadisPI').AsString;
        mCmpSampleCode := mSampleCode;
        Inc(mAnzSampleCode);
      end;
    { DONE : Ergebnis als XML oder Json }

      mJsDetail := TlkJSONobject.Create();
      mJsDetail.Add('Parameter', TlkJSONstring.Generate(query.FieldByName('CSM_Parameter').AsString));
      mJsDetail.Add('Ergebnis', TlkJSONstring.Generate(mErgebnis));
      mJsDetail.Add('HighLimit', TlkJSONstring.Generate(query.FieldByName('HighLimit').AsString));
      mJsDetail.Add('Einheit', TlkJSONstring.Generate(query.FieldByName('Einheit').AsString));
      mJsDetail.Add('Methode', TlkJSONstring.Generate(query.FieldByName('Methode').AsString));
      mJsDetail.Add('Codierung', TlkJSONstring.Generate(query.FieldByName('Codierung').AsString));
      mJsDetailList.Add(mJsDetail);

      mZeile := mSampleCode + TUniLabCSV.Delimiter +
                query.FieldByName('Artikelnummer').AsString + TUniLabCSV.Delimiter +
                query.FieldByName('ArtikelBez').AsString + TUniLabCSV.Delimiter +
                query.FieldByName('CSM_Parameter').AsString + TUniLabCSV.Delimiter +
                mErgebnis + TUniLabCSV.Delimiter +
                query.FieldByName('HighLimit').AsString + TUniLabCSV.Delimiter +
                query.FieldByName('Einheit').AsString + TUniLabCSV.Delimiter +
                query.FieldByName('Methode').AsString + TUniLabCSV.Delimiter +
                query.FieldByName('Codierung').AsString + TUniLabCSV.Delimiter +
                mPI;

      mSampleCode := '';
      mPI := '';
      aErgebnisCSV.Add(mZeile);
      aDetailIDs.Add(query.FieldByName('ID').AsString);
      query.Next;
    end;//while
    mJsMaster.Add('Parameters',mJsDetailList);
    mJsMasterList.Add(mJsMaster);

    aErgebnisJSon.Text := GenerateReadableText(mJsMasterList, i);
//    aErgebnisJSon.SaveToFile('CsmJson.txt');

    if aErgebnisCSV.Count > 0 then
    begin
      aErgebnisCSV.Insert(0,';;;;;;;;;');
      aErgebnisCSV.Add(IntToStr(mAnzSampleCode)+';;;;;;;;;');
    end;
  finally
    mJsMasterList.Free;
  end;
end;

function TdUniLabSql.getFormatErgebnis(aPruefSatz : PruefType; aAnalyseSatz : AnalyseType; aIndex : Integer): string;
var
  i : integer;
  s,sth : string;
  fsw : TFilestream;
  stl : TStringlist;
  mParaWer : ParaWerType;
begin
  s := '';
  if aPruefSatz.Messwert[aIndex].WerListItem>0 then
  begin
    stl := TStringlist.Create;
    try
      OpenParaWer(aAnalyseSatz.Teil[aIndex].WerListeNr,fsw);
      calls.LoadParaWer(aPruefSatz.Messwert[aIndex].WerListItem,mParaWer,fsw);
      GetStlfromBuffer(mParaWer.TextD,SizeOf(mParaWer.TextD),Stl);
      sth:= '';
      for i := 0 to Stl.Count -1 do
        Sth := Sth + Stl[i] + ' ';
      Stl.Clear;
      s :=Stri(aPruefSatz.Messwert[aIndex].WerListItem)+'='+Strip(Strip(Sth));//MD 12.10.2012
      if mParaWer.ZusWert = 1 then
      begin
        s:= stri(aPruefSatz.Messwert[aIndex].WerListItem)+'='+Strr(aPruefSatz.Messwert[aIndex].Wert);
      end;
    finally
      stl.Free;
    end;
  end;
  result := s;
end;

procedure TdUniLabSql.getUserMemoAnalysis(aUserNr: Integer; aListeName: string; out oListeVonAnalyen: TStringList);
var
  s : string;
  qry : TADOQuery;
  mUniLabSql : TdUniLabSql;
begin
  try
    oListeVonAnalyen := TStringlist.Create;
    mUniLabSql := TdUniLabSql.Create(nil);
    mUniLabSql.Query.SQL.Clear;
    mUniLabSql.Query.SQL.Add('select Analyseart from vw_MyAnalysisLists ');
    mUniLabSql.Query.SQL.Add('where (Zugriff_Nummer=:BENUTZER ');
  mUniLabSql.Query.SQL.Add('  or isPublicList0=0) ');
    mUniLabSql.Query.SQL.Add('and ListeName=:LISTENAME ');
    mUniLabSql.Query.SQL.Add('order by Analyseart');
    mUniLabSql.Query.Parameters.ParamByName('BENUTZER').DataType := ftInteger;
    mUniLabSql.Query.Parameters.ParamByName('BENUTZER').Value := aUserNr;
    mUniLabSql.Query.Parameters.ParamByName('LISTENAME').DataType := ftString;
    mUniLabSql.Query.Parameters.ParamByName('LISTENAME').Value := aListeName;
    mUniLabSql.Query.Open;
    try
      if mUniLabSql.Query.IsEmpty then
        exit;
      mUniLabSql.Query.First;
      while not mUniLabSql.Query.Eof do
      begin
        s := IntToStr(mUniLabSql.Query.FieldByName('Analyseart').AsInteger);
        oListeVonAnalyen.Add(s);
        mUniLabSql.Query.Next;
      end;
    finally
      mUniLabSql.Query.Filtered := false;
    end;
  except
    on E : Exception do
      LadisMessage(E.Message,mtWarning);
  end;
end;

procedure TdUniLabSql.getUserMemoLists(aUserNr: Integer; out oListeVonNamen: TStringList);
var
  qry : TADOQuery;
  mUniLabSql : TdUniLabSql;
begin
  try
    oListeVonNamen := TStringlist.Create;
    mUniLabSql := TdUniLabSql.Create(nil);
    mUniLabSql.Query.SQL.Clear;
    mUniLabSql.Query.SQL.Add('select distinct ListeName from vw_MyAnalysisLists ');
    mUniLabSql.Query.SQL.Add('where Zugriff_Nummer=:BENUTZER ');
  mUniLabSql.Query.SQL.Add('or isPublicList0=0 ');
    mUniLabSql.Query.SQL.Add('order by ListeName');
    mUniLabSql.Query.Parameters.ParamByName('BENUTZER').DataType := ftInteger;
    mUniLabSql.Query.Parameters.ParamByName('BENUTZER').Value := aUserNr;
    mUniLabSql.Query.Open;
    try
      if mUniLabSql.Query.IsEmpty then
        exit;
      mUniLabSql.Query.First;
      while not mUniLabSql.Query.Eof do
      begin
        oListeVonNamen.Add(mUniLabSql.Query.FieldByName('ListeName').AsString);
        mUniLabSql.Query.Next;
      end;
    finally
      mUniLabSql.Query.Filtered := false;
    end;
  except
    on E : Exception do
      LadisMessage(E.Message,mtWarning);
  end;
end;

procedure TdUniLabSql.getVersandEmails(aPara : TStrings; aEmails : TStrings);
var
  I: Integer;
  s,s1 : string;
begin
  query.Close;
  query.SQL.Clear;
  query.Parameters.Clear;
  query.SQL.add('SELECT Email from VersandEmailAdresse where 1=1');

  s := genInSql('Gruppe', aPara);
  if s <> '' then
    query.SQL.add('and Klassifikation01 in ('+s+')');

  s := genInSql('Klassifikation02', aPara);
  if s <> '' then
    query.SQL.add('and Klassifikation02 in ('+s+')');

  s := genInSql('Status', aPara);
  if s <> '' then
    query.SQL.add('and Status in ('+s+')');

  query.Prepared := true;
//  query.SQL.SaveToFile('sql.txt');
  query.Open;
  aEmails.Clear;
  while not Query.eof do
  begin
    aEmails.Add(query.FieldByName('Email').AsString);
    Query.Next;
  end;
end;

function TdUniLabSql.holeAnalysenNummern(aMasterID : Integer; aAnalysenNrListe : TStrings): Boolean;
var
  I: Integer;
  s,s1 : string;
begin
  result := false;
  try
    query.Close;
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.add('SELECT distinct p.LadisAnalyseNr');
    query.SQL.add('from CSM_Detail d');
    query.SQL.add('join CSM_Parameter_LadisSatz P on p.ID = d.FK_Parameter');
    query.SQL.add('where d.FK_Master = :FK_Master');
    query.Parameters.ParamByName('FK_Master').DataType := ftInteger;
    query.Parameters.ParamByName('FK_Master').Value := aMasterID;
    query.Prepared := true;
  //  query.SQL.SaveToFile('sql.txt');
    query.Open;
    aAnalysenNrListe.Clear;
    while not Query.eof do
    begin
      aAnalysenNrListe.Add(query.FieldByName('LadisAnalyseNr').AsString);
      Query.Next;
    end;
    query.Close;
    result := true;
  except
    on E : Exception do
      ShowFehlerInfo(E);
  end;
end;

function TdUniLabSql.LadeVersandHistorie(aPara : TStringlist): Boolean;
begin
  result := false;
  try
    qrHistMaster.Close;
    qrHistMaster.SQL.Clear;
    qrHistMaster.Parameters.Clear;
    qrHistMaster.SQL.Add('SELECT ID');
    qrHistMaster.SQL.Add(',Daten');
    qrHistMaster.SQL.Add(',AbsenderEmail');
    qrHistMaster.SQL.Add(',EmpfaengerEmail');
    qrHistMaster.SQL.Add(',VersendetAm');
    qrHistMaster.SQL.Add(',Dateiname');
    qrHistMaster.SQL.Add(',Typ');
    qrHistMaster.SQL.Add('from VersandHistorie');
    qrHistMaster.SQL.Add('where 1=1');

    if Pos('VonDatum=',aPara.Text) > 0 then
    begin
      qrHistMaster.SQL.Add('and VersendetAm >= :VonDatum');
      qrHistMaster.Parameters.ParamByName('VonDatum').DataType := ftDate;
      qrHistMaster.Parameters.ParamByName('VonDatum').Value := StrToDate(aPara.Values['VonDatum']);
    end;

    if Pos('BisDatum=',aPara.Text) > 0 then
    begin
      qrHistMaster.SQL.Add('and VersendetAm < :BisDatum');
      qrHistMaster.Parameters.ParamByName('BisDatum').DataType := ftDate;
      qrHistMaster.Parameters.ParamByName('BisDatum').Value := StrToDate(aPara.Values['BisDatum'])+1;
    end;

    qrHistMaster.SQL.Add('order by VersendetAm desc');
    qrHistMaster.Prepared := true;

    qrHistMaster.Open;
    result := true;
  except
    on E : Exception do
      ShowFehlerInfo(E);
  end;
end;

function TdUniLabSql.Load(aPara : TStrings): Boolean;
var
  I: Integer;
  mVonDatum,
  mBisDatum : string;
  mDatum : TDate;
begin
  result := false;
  try
    qrMaster.Close;
    qrMaster.SQL.Clear;
    qrMaster.Parameters.Clear;
    qrDetail.Close;
    erstelleMasterBaseSQL(qrMaster.SQL);
    qrMaster.SQL.Add('where 1=1');

    if(Pos('ID=', aPara.Text) > 0)then
    begin
      qrMaster.SQL.Add('and ID = :ID'+IntToStr(i));
      qrMaster.Parameters.ParamByName('ID'+IntToStr(i)).DataType := ftInteger;
      qrMaster.Parameters.ParamByName('ID'+IntToStr(i)).Value := ValI(aPara.Values['ID']);
    end;
  {
    if(Pos('Status=', aPara.Text) > 0)then
    begin
      qrMaster.SQL.Add('and Status = :Status'+IntToStr(i));
      qrMaster.Parameters.ParamByName('Status'+IntToStr(i)).DataType := ftString;
      qrMaster.Parameters.ParamByName('Status'+IntToStr(i)).Value := aPara.Values['Status'];
    end;
  }

    // MS 27.12.2017
    // Beim Datum funktionieren die SQL-Paramter mit dem Doppelpunkt nicht!?
    // Deswegen habe ich sie direkt in das SQL eingebaut.
    if(Pos('VonDatum=', aPara.Text) > 0)then
    begin
      mDatum := StrToDate(aPara.Values['VonDatum']);
      mVonDatum := FormatDateTime('mm/dd/yyyy',mDatum);
      mVonDatum := StringReplace(mVonDatum,'.','/',[rfReplaceAll]);
    end;

    if(Pos('BisDatum=', aPara.Text) > 0) then
    begin
      mDatum := StrToDate(aPara.Values['BisDatum']) + 1;
      mBisDatum := FormatDateTime('mm/dd/yyyy',mDatum);
      mBisDatum := StringReplace(mBisDatum,'.','/',[rfReplaceAll]);
    end;

    if(Pos('VonDatum=', aPara.Text) > 0)and (Pos('BisDatum=', aPara.Text) > 0) then
      qrMaster.SQL.Add(Format('and(EingangAm > Cast(''%s'' as datetime) or EingangAm < Cast(''%s'' as datetime))',[mVonDatum,mBisDatum]))
    else if(Pos('VonDatum=', aPara.Text) > 0)then
      qrMaster.SQL.Add(Format('and EingangAm > Cast(''%s'' as datetime)',[mVonDatum]))
    else if(Pos('BisDatum=', aPara.Text) > 0) then
      qrMaster.SQL.Add(Format('and EingangAm < Cast(''%s'' as datetime)',[mBisDatum]));

    if(Pos('SampleCode=', aPara.Text) > 0)then
    begin
      if i = 0 then
        qrMaster.SQL.Add('and RequestCode = :SampleCode'+IntToStr(i))
      else
        qrMaster.SQL.Add('and SampleCode = :SampleCode'+IntToStr(i));
      qrMaster.Parameters.ParamByName('SampleCode'+IntToStr(i)).DataType := ftString;
      qrMaster.Parameters.ParamByName('SampleCode'+IntToStr(i)).Value := aPara.Values['SampleCode'];
    end;
    qrMaster.Sql.Add('order by ID');
    qrMaster.Prepared := true;
  //  qrMaster.Sql.SaveToFile('Sql.txt');
    qrMaster.Open;
    result := true;
  except
    on E : Exception do
      ShowFehlerInfo(E);
  end;
end;

procedure TdUniLabSql.LoadAuftrag(aID : Integer);
begin
  try
    qrMaster.Close;
    qrMaster.SQL.Clear;
    qrMaster.Parameters.Clear;
    erstelleMasterBaseSQL(qrMaster.SQL);
    qrMaster.SQL.Add('where ID = :ID');
    qrMaster.Parameters.ParamByName('ID').DataType := ftInteger;
    qrMaster.Parameters.ParamByName('ID').Value := aID;
    qrMaster.Open;
    qrDetail.Open;
  except
     on E : Exception do
     begin
       ShowFehlerInfo(E);
     end;
  end;
end;

function TdUniLabSql.LoadAuftrag(aPI, aLfdNr : integer): Boolean;
begin
  result := false;
  try
    qrMaster.Close;
    qrMaster.SQL.Clear;
    qrMaster.Parameters.Clear;
    erstelleMasterBaseSQL(qrMaster.SQL);
    qrMaster.SQL.Add('where LadisPI = :PI');
    qrMaster.Parameters.ParamByName('PI').DataType := ftInteger;
    qrMaster.Parameters.ParamByName('PI').Value := aPI;
    // Wenn LfdNr gesetzt ist, wird versucht einen bestimmten Auftrag zu laden.
    // Wenn LfdNr nicht gesetzt ist, wird versucht alle Auftr�ge mit der entsprecheden PI zu laden.
    if(aLfdNr > 0)then
    begin
      qrMaster.SQL.Add('and LfdNr = :LfdNr');
      qrMaster.Parameters.ParamByName('LfdNr').DataType := ftInteger;
      qrMaster.Parameters.ParamByName('LfdNr').Value := aLfdNr;
    end;
    qrMaster.Open;
    qrDetail.Open;
    result := not qrMaster.IsEmpty;
  except
     on E : Exception do
     begin
       ShowFehlerInfo(E);
     end;
  end;
end;

procedure TdUniLabSql.LoadLadisPara;
var
  mListNr,sn : Integer;
  fs : TFilestream;
  mParaText : TStringList;
begin
  ClearParaText();
  qrParameter.OnCalcFields := nil;
  qrParameter.DisableControls;
  try
    try
      mListNr := 14;
      if FileExists(NormDirVz+'DEFFP'+Stri(mListNr)+'.DES')then
      begin
        OpenParaFix(mListNr,fs);
        qrParameter.First;
        while not qrParameter.Eof do
        begin
          LoadParaFix(qrParameter.FieldByName('LadisSatz').AsInteger ,FParaFixData,fs);
          if (qrParameter.FieldByName('LadisSatz').AsInteger = FParaFixData.Nummer)
          and (FParaTexte.IndexOf(IntToStr(FParaFixData.Nummer)) = -1 ) then
          begin
            mParaText := TStringList.Create;
            mParaText.Add(FParaFixData.TextD);
            FParaTexte.AddObject(IntToStr(FParaFixData.Nummer), mParaText);
          end;
          qrParameter.Next;
        end;
      end;
    except
      on E : Exception do
      begin
        LadisMessage(E.Message,mtWarning);
      end;
    end;
  finally
    qrParameter.AutoCalcFields := true;
    qrParameter.OnCalcFields := self.qrParameterCalcFields;
    qrParameter.First;
    qrParameter.EnableControls;
  end;
end;

function TdUniLabSql.loadSaetze(aMasterID : Integer; aSaetze : TStringlist = nil): Boolean;
begin
  result := false;
  try
    qrDetail01.Close;
    qrDetail01.Parameters.ParamByName('FK_Master').Value := aMasterID;
    qrDetail01.Open;

    if Assigned(aSaetze) then
    begin
      aSaetze.Clear;
      qrDetail01.DisableControls;
      qrDetail01.First;
      while not qrDetail01.Eof do
      begin
        aSaetze.Add(qrDetail01.FieldByName('LadisSatz').AsString);
        qrDetail01.Next;
      end;
      qrDetail01.First;
      qrDetail01.EnableControls;
    end;
    result := true;
  except
    on E : Exception do
    begin
      ShowFehlerInfo(E);
      Exit;
    end;
  end;
end;

procedure TdUniLabSql.qrDetailAfterOpen(DataSet: TDataSet);
begin
  Dataset.FieldByName('DETAIL_ID').Index := 0;
  Dataset.FieldByName('DETAIL_ID').ReadOnly := true;
  Dataset.FieldByName('DETAIL_ID').DisplayLabel := 'ID';
  DataSet.FieldByName('CSM_Parameter').DisplayWidth := 20;
  DataSet.FieldByName('CSM_Parameter').DisplayLabel := 'Parameter';
  DataSet.FieldByName('LadisSatz').Index := DataSet.FieldByName('CSM_Parameter').Index + 1;
  DataSet.FieldByName('Ergebnis').DisplayWidth := 15;
  DataSet.FieldByName('Ergebnis').Alignment := TAlignment.taRightJustify;
  DataSet.FieldByName('HighLimit').DisplayWidth := 15;
  DataSet.FieldByName('Einheit').DisplayWidth := 15;
  DataSet.FieldByName('Codierung').DisplayWidth := 15;
  DataSet.FieldByName('Methode').DisplayWidth := 35;
  DataSet.FieldByName('FK_Master').Visible := false;
  DataSet.FieldByName('SATZ_ID').Visible := false;
  DataSet.FieldByName('LadisAnalyseNr').Visible := false;
  DataSet.FieldByName('FK_Parameter').Visible := false;
  DataSet.FieldByName('Status').Visible := false;
end;

procedure TdUniLabSql.qrEmailAfterOpen(DataSet: TDataSet);
begin
  Dataset.FieldByName('ID').ReadOnly := true;
  Dataset.FieldByName('Email').DisplayWidth := 50;
  Dataset.FieldByName('Email').Required := true;
  Dataset.FieldByName('Status').Required := true;
  // Klassifikation01 z.B. f�r KundenNr
  Dataset.FieldByName('Klassifikation01').DisplayWidth := 25;
  Dataset.FieldByName('Klassifikation01').Required := true;
  Dataset.FieldByName('Klassifikation02').DisplayWidth := 25;
  Dataset.FieldByName('Klassifikation02').Required := true;
end;

procedure TdUniLabSql.qrEmailBeforeEdit(DataSet: TDataSet);
begin
  if not CheckZugriffT(265) then
    Abort;
end;

procedure TdUniLabSql.qrEmailNewRecord(DataSet: TDataSet);
begin
  Dataset['Status'] := GetEnumName(TypeInfo(TEmail.TEmailStatus),ord(TEmail.TEmailStatus.Aktiv));
end;

procedure TdUniLabSql.qrHistMasterAfterOpen(DataSet: TDataSet);
begin
  DataSet.FieldByName('Daten').Visible := false;
  DataSet.FieldByName('Dateiname').DisplayWidth := 35;
  DataSet.FieldByName('AbsenderEmail').DisplayWidth := 35;
  DataSet.FieldByName('EmpfaengerEmail').DisplayWidth := 35;
  DataSet.FieldByName('EmpfaengerEmail').Visible := false;
  DataSet.FieldByName('Dateiname').Index := 1;
  DataSet.FieldByName('VersendetAm').Index := 2;
end;

procedure TdUniLabSql.qrHistMasterBeforeDelete(DataSet: TDataSet);
begin
  raise Exception.Create('L�schen ist nicht m�glich!');
end;

procedure TdUniLabSql.qrMasterAfterOpen(DataSet: TDataSet);
begin
  DataSet.FieldByName('ImportDatei').Index := DataSet.FieldCount-1;
  DataSet.FieldByName('ImportDatei').DisplayWidth := 25;
  DataSet.FieldByName('SampleCode').DisplayWidth := 15;
  DataSet.FieldByName('SampleCode').Index := 1;
  DataSet.FieldByName('Artikelnummer').DisplayWidth := 10;
  DataSet.FieldByName('ArtikelBez').DisplayWidth := 50;
  DataSet.FieldByName('Status').DisplayWidth := 5;
  DataSet.FieldByName('Status').Visible := false;
  DataSet.FieldByName('EingangAm').DisplayWidth := 18;
  DataSet.FieldByName('EingangAm').DisplayLabel := 'Eingang am';
  DataSet.FieldByName('LadisPI').DisplayWidth := 10;
  DataSet.FieldByName('LadisPI').DisplayLabel := 'Ladis-PI';
  DataSet.FieldByName('LadisAnalyseArt').DisplayLabel := 'Ladis-AnalyseArt';
  DataSet.FieldByName('LadisAnalyseArt').Visible := false;
  DataSet.FieldByName('ID').Index := 0;
  DataSet.FieldByName('LadisPI').Index := 2;
  DataSet.FieldByName('LfdNr').Index := DataSet.FieldByName('LadisPI').Index + 1;
  DataSet.FieldByName('LfdNr').DisplayWidth := 5;
end;

procedure TdUniLabSql.qrMasterAfterScroll(DataSet: TDataSet);
begin
  qrDetail.Close;
  qrDetail.Parameters.ParamByName('ID').Value := DataSet.FieldByName('ID').AsInteger;
  qrDetail.Open;
end;

procedure TdUniLabSql.qrParameterAfterOpen(DataSet: TDataSet);
begin
//  Dataset.FieldDefs.Add('Bezeichnung',);
//  Dataset.FieldByName('ID').ReadOnly := true;
//  Dataset.FieldByName('ID').DisplayWidth := 10;
//  Dataset.FieldByName('CSM_Parameter').DisplayWidth := 25;
//  Dataset.FieldByName('LadisSatz').DisplayLabel := 'Satz';
  Dataset.FieldByName('LadisAnalyseNr').Index := Dataset.FieldByName('LadisSatz').Index + 1;
  LoadLadisPara();
end;

procedure TdUniLabSql.qrParameterBeforeDelete(DataSet: TDataSet);
var
  i : integer;
begin
  i := DataSet.FieldByName('ID').AsInteger;
  DataSet.DisableControls;
  try
    DataSet.Prior;
    DoDelete(DataSet, i);
    DoRefresh(DataSet);
  finally
    DataSet.EnableControls;
  end;
  Abort;
end;

procedure TdUniLabSql.qrParameterBeforeRefresh(DataSet: TDataSet);
begin
  DoRefresh(DataSet);
  Abort;
end;

procedure TdUniLabSql.qrParameterCalcFields(DataSet: TDataSet);
var
  i : Integer;
begin
  i := FParaTexte.IndexOf(Dataset.FieldByName('LadisSatz').AsString);
  if i > -1 then
    Dataset['calcBezeichnung'] := TStrings(FParaTexte.Objects[i])[0];
end;

class procedure TdUniLabSql.Refresh(aDataset : TDataset; aIndexField : string = 'ID');
var
  i : integer;
begin
  try
    try
      aDataSet.DisableControls;
      i := aDataset.FieldByName(aIndexField).AsInteger;
      aDataSet.Close;
      aDataSet.Open;
      aDataSet.Locate(aIndexField,i,[]);
    except
      on E : Exception do
        ShowFehlerInfo(E);
    end;
  finally
    aDataSet.EnableControls;
  end;
end;

procedure TdUniLabSql.resetAnalyse(aMasterID : Integer);
begin
  try
    query.Close;
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('update CSM_Master set');
    query.SQL.Add('LadisAnalyseArt = null');
    query.SQL.Add('where ID = :ID');
    query.Parameters.ParamByName('ID').DataType := ftInteger;
    query.Parameters.ParamByName('ID').Value := aMasterID;
    query.ExecSQL;
    deleteDetails(aMasterID);
  except
    on E : Exception do
      LadisMessage(e.Message, mtWarning);
  end;
end;

procedure TdUniLabSql.Send2Worklist(aPI : string; aLfdNr : Integer; aWorklistName : string; aAnalyseart: Integer; aAnalyseDesc : string; aTermin : string; aKunde : string; aProbedesc : string; aLand : string; aStruktur : string; aProdukt : string);
var
  mUniLabSql : TdUniLabSql;
  vListName : string;
begin
  vListName := Trim(aWorklistName);
  if (length(vListName) = 0) then
    vListName := 'Default';

  try
    try
      mUniLabSql := TdUniLabSql.Create(nil);
      mUniLabSql.ADOStoredProc1.ProcedureName  := 'prcImportLABWorklist';
      //
      mUniLabSql.ADOStoredProc1.Parameters.Clear();
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, aPI);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMP_ULfd',ftInteger,pdInput, 0, aLfdNr);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMWorklist_name',ftString,pdInput, 50, vListName);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMAnalyseart',ftInteger,pdInput, 0, aAnalyseart);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRManalysedesc',ftString,pdInput,50, aAnalyseDesc);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMtermin', ftDate, pdInput, 0,  aTermin);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMKunde',ftString,pdInput, 100, aKunde);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMProbedesc',ftString,pdInput, 200, aProbedesc);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMLand',ftString,pdInput, 20, aLand);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMStruktur',ftString,pdInput, 20, aStruktur);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMProdukt',ftString,pdInput, 50, aProdukt);
      //
      try
        mUniLabSql.ADOStoredProc1.ExecProc;
      except
        mUniLabSql.ADOStoredProc1.Close();
      end;
    except
      vListName := 'XF';
    end;
  finally
    vListName := 'XF';
  end;
end;

procedure TdUniLabSql.Send2WorklistLOG(aPI : string; aLfdNr : Integer; aAnalyseart: Integer; aKuerzel : string);
var
  vUsrKuerzel : string;
begin
  try
    try
      ADOStoredProc1.ProcedureName := 'prcImportLABWorklist_Log';
      //
      ADOStoredProc1.Parameters.Clear();
      ADOStoredProc1.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, aPI);
      ADOStoredProc1.Parameters.CreateParameter('@PRMP_ULfd',ftInteger,pdInput, 0, aLfdNr);
      ADOStoredProc1.Parameters.CreateParameter('@PRMAnalyseart',ftInteger,pdInput, 0, aAnalyseart);
      ADOStoredProc1.Parameters.CreateParameter('@PRMChangedBy',ftString,pdInput, 20, aKuerzel);
      //
      try
        ADOStoredProc1.ExecProc;
      except
        ADOStoredProc1.Close();
      end;
    except
      vUsrKuerzel := 'XF';
    end;
  finally
    vUsrKuerzel := 'XF';
  end;
end;

procedure TdUniLabSql.SendProbe2DB(PSatz : ProbenType);
var
  mUniLabSql : TdUniLabSql;
  strPINr, wlPidat, wlPvdat, wlEingang, wlVerfall, wlTermin : astring;
  strStrukturKey, strAnzahl, strTemperatur, strSichtpruefung: astring;
  strInfos, strProdukt, strCharge1, strCharge2: astring;
  strIntFirma, strIntLandKz, strHerkunftslandKz : astring;
  strIntKopierGrund, strSiegelnummer, strHistorie : astring;
  strPaBemerkung, strProbenentnahme, strVersenderLandKz : astring;
  keepSending : bool;
  i : integer;
begin
  mUniLabSql := TdUniLabSql.Create(nil);
  try
    strPINr := GetPiKey(PSatz.PiDat,PSatz.PiLfd);
    wlPidat := DatumStri(PSatz.PIDat);
    wlPvdat := DatumStri(PSatz.PVDat);
    wlEingang := DatumStri(PSatz.ProbenEingang);
    wlVerfall := DatumStri(PSatz.VerfallDat);
    wlTermin := DatumStri(PSatz.TerminDat);
    strStrukturKey := DecodeStruktur(PSatz.StrukturKey, False);
    strAnzahl := Strip(PSatz.Anzahl);
    strTemperatur := Strip(PSatz.Temperatur);
    strSichtpruefung := Strip(PSatz.Sichtpruefung);
    SetString(strInfos, PAnsiChar(@PSatz.Infos), 200);
    strInfos := strip(strInfos);
    strProdukt := Strip(PSatz.Produkt);
    strCharge1 := Strip(PSatz.Charge1);
    strCharge2 := Strip(PSatz.Charge2);
    strProbenentnahme := Strip(PSatz.Probenentnahme);
    strIntFirma := Strip(PSatz.IntFirma);
    strIntLandKz := Strip(PSatz.IntLandKz);
    strHerkunftslandKz := Strip(PSatz.HerkunftslandKz);
    strIntKopierGrund := Strip(PSatz.IntKopierGrund);
    SetString(strPaBemerkung, PAnsiChar(@PSatz.PaBemerkung), 160);
    strSiegelnummer := Strip(PSatz.Siegelnummer);
    SetString(strHistorie, PAnsiChar(@PSatz.Historie), 499);
    strVersenderLandKz := Strip(PSatz.VersenderLandKz);
    try
      mUniLabSql.ADOStoredProc1.ProcedureName  := 'prcImportLABProben';
      mUniLabSql.ADOStoredProc1.Parameters.Clear();
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, strPINr);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPIDat', ftDate, pdInput, 0, Copy(wlPidat,7,4)+'/'+Copy(wlPidat,4,2)+'/'+Copy(wlPidat,1,2));
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPILfd',ftInteger,pdInput, 0, PSatz.PILfd);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMKundenNummer0',ftInteger,pdInput, 0, PSatz.KundenNummer0);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMKundenNummer1',ftInteger,pdInput, 0, PSatz.KundenNummer1);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMKundenNummer2',ftInteger,pdInput, 0, PSatz.KundenNummer2);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMKopieNr',ftInteger,pdInput, 0, PSatz.KopieNr);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMStrukturKey',ftString,pdInput, 11, strStrukturKey);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMAbgeschlossen',ftInteger,pdInput, 0, PSatz.Abgeschlossen);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMGesamtergebnis',ftInteger,pdInput, 0, PSatz.Gesamtergebnis);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMVorlaeufigKz',ftInteger,pdInput, 0, PSatz.VorlaeufigKz);
      if (Copy(wlPvdat,7,4)<>'0000') then
        mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPVDat', ftDate, pdInput, 0, Copy(wlPvdat,7,4)+'/'+Copy(wlPvdat,4,2)+'/'+Copy(wlPvdat,1,2))
      else
        mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPVDat', ftDate, pdInput, 0, null);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPVLfd',ftInteger,pdInput, 0, PSatz.PVLfd);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMReserve1',ftInteger,pdInput, 0, PSatz.WDDruckStufe);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMErfassKz',ftInteger,pdInput, 0, PSatz.ErfassKz);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMProbenEingang', ftDateTime, pdInput, 0, Copy(wlEingang,7,4)+'/'+Copy(wlEingang,4,2)+'/'+Copy(wlEingang,1,2));
      if (Copy(wlVerfall,7,4)<>'0000') then
        mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMVerfallDat', ftDateTime, pdInput, 0, Copy(wlVerfall,7,4)+'/'+Copy(wlVerfall,4,2)+'/'+Copy(wlVerfall,1,2))
      else
        mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMVerfallDat', ftDateTime, pdInput, 0, null);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMEingangPer',ftInteger,pdInput, 0, PSatz.EingangPer);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMVerpackung',ftInteger,pdInput, 0, PSatz.Verpackung);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMAnzahl',ftString,pdInput, 30, strAnzahl);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMTemperatur',ftString,pdInput, 5, strTemperatur);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMSicherung',ftInteger,pdInput, 0, PSatz.Sicherung);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMSichtpruefung',ftString,pdInput, 30, strSichtpruefung);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMInfos',ftString,pdInput, 200, strInfos);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMProdukt',ftString,pdInput, 40, strProdukt);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMCharge1',ftString,pdInput, 75, strCharge1);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMCharge2',ftString,pdInput, 75, strCharge2);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMProbenentnahme',ftString,pdInput, 30, strProbenentnahme);
      if (Copy(wlTermin,7,4)<>'0000') then
        mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMTerminDat', ftDate, pdInput, 0, Copy(wlTermin,7,4)+'/'+Copy(wlTermin,4,2)+'/'+Copy(wlTermin,1,2))
      else
        mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMTerminDat', ftDate, pdInput, 0, null);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMTerminZeit', ftTime, pdInput, 0, PSatz.TerminZeit);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMIntFirma',ftString,pdInput, 20, strIntFirma);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMIntLandKz',ftString,pdInput, 3, strIntLandKz);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMLagerraumKz',ftInteger,pdInput, 0, PSatz.LagerraumKz);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMHerkunftslandKz',ftString,pdInput, 3, strHerkunftslandKz);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMIntKopierGrund',ftString,pdInput, 100, strIntKopierGrund);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPaBemerkung',ftString,pdInput, 160, strPaBemerkung);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMSiegelnummer',ftString,pdInput, 20, strSiegelnummer);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMProbenlagerzeit',ftInteger,pdInput, 0, PSatz.ProbLagerZeit);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMHistorie',ftString,pdInput, 500, strHistorie);
      mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMVersenderLand',ftString,pdInput, 3, strVersenderLandKz);
      try
        mUniLabSql.ADOStoredProc1.ExecProc;
      except
        mUniLabSql.ADOStoredProc1.Close();
      end;
      //
      //
      // Auftrag...
      //
      keepSending := true;
      for i := 1 to MaxPruefauftrag do
      begin
        if ((PSatz.Pruefauftrag[i].Art>0) and (keepSending)) then
        begin
          mUniLabSql.ADOStoredProc1.ProcedureName  := 'prcImportLABPruefAuftrag';
          mUniLabSql.ADOStoredProc1.Parameters.Clear();
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, strPINr);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPULfd',ftInteger,pdInput, 0, i);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMArt',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].Art);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPANr',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].PaNr);
          wlPvdat := DatumStri(PSatz.Pruefauftrag[i].PBDat);
          if (Copy(wlPvdat,7,4)<>'0000') then
            mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPBDat', ftDate, pdInput, 0, Copy(wlPvdat,7,4)+'/'+Copy(wlPvdat,4,2)+'/'+Copy(wlPvdat,1,2))
          else
            mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPBDat', ftDate, pdInput, 0, null);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPBLfd',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].PBLfd);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMULfd',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].ULfd);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMStatus',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].Status);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPruefErgebnis',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].PruefErgebnis);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMAbgesendet',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].Abgesendet);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMFibuAusgegeben_',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].FibuAusgegeben_);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMFuerKunde',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].FuerKunde);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMNachuntersuchNr',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].NachuntersuchNr);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMWennDannTabNr',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].WennDannTabNr);
          wlTermin := DatumStri(PSatz.Pruefauftrag[i].TerminDat);
          if (Copy(wlTermin,7,4)<>'0000') then
            mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMTerminDat', ftDate, pdInput, 0, Copy(wlTermin,7,4)+'/'+Copy(wlTermin,4,2)+'/'+Copy(wlTermin,1,2))
          else
            mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMTerminDat', ftDate, pdInput, 0, null);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMTerminZeit', ftTime, pdInput, 0, PSatz.Pruefauftrag[i].TerminZeit);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMTempSnr',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].TempSnr);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMABSent',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].ABSent);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMStatusLabor',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].StatusLabor);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMFuerKundeZ1',ftInteger,pdInput, 0, 0);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMFuerKundeZ2',ftInteger,pdInput, 0, 0);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMGenehmigt',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].Genehmigt);
          mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMZusatzPB4KundNr',ftInteger,pdInput, 0, PSatz.Pruefauftrag[i].ZusatzPB4KundNr);
          try
            mUniLabSql.ADOStoredProc1.ExecProc;
          except
            mUniLabSql.ADOStoredProc1.Close();
            keepSending := false;
          end;  // End --> TRY...
        end;    // End --> IF...
      end;      // End --> FOR...
      //
    except
      null;
    end;
  finally
    null;
  end;
end;

procedure TdUniLabSql.SendPruef2DB(PrSatz : PruefType);
var
  AnSatz : AnalyseType;
  Pisatz : ProbenType;
  strPINr, wlPidat, wlPBdat : astring;
  strKundenAuftrag, strPBNr, strMonat : astring;
  strEinheit : astring;
  keepSending : bool;
  i, Anzahlwerte, snpi : integer;
begin
  i := 0;
  try
    strPINr := GetPiKey(PrSatz.PiDat,PrSatz.PiLfd);
    wlPidat := DatumStri(PrSatz.PIDat);
    wlPBdat := DatumStri(PrSatz.PBDat);
    strKundenAuftrag := Strip(PrSatz.KundenAuftrag);
    strPBNr := 'PB0000000000';
    strMonat := '0/0000';
    keepSending := true;
    try
      ADOStoredProc1.ProcedureName  := 'prcImportLABPruef';
      ADOStoredProc1.Parameters.Clear();
      ADOStoredProc1.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, strPINr);
      ADOStoredProc1.Parameters.CreateParameter('@PRMPIDat', ftDate, pdInput, 0, Copy(wlPidat,7,4)+'/'+Copy(wlPidat,4,2)+'/'+Copy(wlPidat,1,2));
      ADOStoredProc1.Parameters.CreateParameter('@PRMPILfd',ftInteger,pdInput, 0, PrSatz.PILfd);
      ADOStoredProc1.Parameters.CreateParameter('@PRMULfd',ftInteger,pdInput, 0, PrSatz.ULfd);
      if (Copy(wlPBdat,7,4)<>'0000') then
      begin
        ADOStoredProc1.Parameters.CreateParameter('@PRMPBDat', ftDate, pdInput, 0, Copy(wlPBdat,7,4)+'/'+Copy(wlPBdat,4,2)+'/'+Copy(wlPBdat,1,2));
        ADOStoredProc1.Parameters.CreateParameter('@PRMPBLfd',ftInteger,pdInput, 0, PrSatz.PBLfd);
        strPBNr := 'PB'+GetPiKey(PrSatz.PBDat,PrSatz.PBLfd);
      end
      else begin
        ADOStoredProc1.Parameters.CreateParameter('@PRMPBDat', ftDate, pdInput, 0, null);
        ADOStoredProc1.Parameters.CreateParameter('@PRMPBLfd',ftInteger,pdInput, 0, 0);
      end;
      ADOStoredProc1.Parameters.CreateParameter('@PRMPBKorrNr',ftInteger,pdInput, 0, PrSatz.PbKorrNr);
      ADOStoredProc1.Parameters.CreateParameter('@PRMPANr',ftInteger,pdInput, 0, PrSatz.PaNr);
      ADOStoredProc1.Parameters.CreateParameter('@PRMAnalyseart',ftInteger,pdInput, 0, PrSatz.Analyseart);
      ADOStoredProc1.Parameters.CreateParameter('@PRMUnterschriftNr',ftInteger,pdInput, 0, PrSatz.UnterschriftNr);
      ADOStoredProc1.Parameters.CreateParameter('@PRMStatus',ftInteger,pdInput, 0, PrSatz.Status);
      ADOStoredProc1.Parameters.CreateParameter('@PRMGesamtErgebnis',ftInteger,pdInput, 0, PrSatz.GesamtErgebnis);
      ADOStoredProc1.Parameters.CreateParameter('@PRMAkkreditiert',ftInteger,pdInput, 0, PrSatz.Akkreditiert);
      ADOStoredProc1.Parameters.CreateParameter('@PRMUnterauftrag',ftInteger,pdInput, 0, PrSatz.Unterauftrag);
      ADOStoredProc1.Parameters.CreateParameter('@PRMUnterauftragWer',ftInteger,pdInput, 0, PrSatz.UnterauftragWer);
      ADOStoredProc1.Parameters.CreateParameter('@PRMErfassKz',ftInteger,pdInput, 0, PrSatz.ErfassKz);
      ADOStoredProc1.Parameters.CreateParameter('@PRMKundenAuftrag',ftString,pdInput, 40, strKundenAuftrag);
      ADOStoredProc1.Parameters.CreateParameter('@PRMErgebnisTextNrArr1',ftInteger,pdInput, 0, PrSatz.ErgebnisTextNrArr[1]);
      ADOStoredProc1.Parameters.CreateParameter('@PRMErgebnisTextNrArr2',ftInteger,pdInput, 0, PrSatz.ErgebnisTextNrArr[2]);
      ADOStoredProc1.Parameters.CreateParameter('@PRMErgebnisTextNrArr3',ftInteger,pdInput, 0, PrSatz.ErgebnisTextNrArr[3]);
      ADOStoredProc1.Parameters.CreateParameter('@PRMErgebnisTextNrArr4',ftInteger,pdInput, 0, PrSatz.ErgebnisTextNrArr[4]);
      ADOStoredProc1.Parameters.CreateParameter('@PRMErgebnisTextNrArr5',ftInteger,pdInput, 0, PrSatz.ErgebnisTextNrArr[5]);
      ADOStoredProc1.Parameters.CreateParameter('@PRMPBNr',ftString,pdInput, 12, strPBNr);
      ADOStoredProc1.Parameters.CreateParameter('@PRMMonat',ftString,pdInput, 10, strMonat);
      ADOStoredProc1.Parameters.CreateParameter('@PRMSatz_Nr',ftInteger,pdInput, 0, 0);
      try
        ADOStoredProc1.ExecProc;
      except
        ADOStoredProc1.Close();
        keepSending := false;
      end;
      //
      // Messwerte...
      // Nur wenn PaNr festgelegt ist, um unnötige Doppelscheicherung zu vermeiden
      //
      if ((PrSatz.PaNr>0) and (keepSending)) then
      begin
        snpi:=ProbPiVz.ReadStr(GetPiKey(PrSatz.PIDat,PrSatz.PILfd));
        ReadDatenSatz(fProben,snpi,PiSatz);
        Getanalyseart(PiSatz.PruefAuftrag[PrSatz.ULfd].Art,AnSatz);
        Anzahlwerte := Ansatz.AnzahlWerte;
        for i := 1 to Anzahlwerte do
        begin
          {
          trace('uUniLabSql-prcImportLABMesswert-Read PI-' + strPINr
                + ' ULdf-' + stri(PrSatz.ULfd)
                + ' Art-' + stri(PiSatz.PruefAuftrag[PrSatz.ULfd].Art)
                + ' Prm-' + stri(i)
                + ' of ' + stri(Anzahlwerte)
                );
          trace('@PRMPINr - ' + strPINr);
          trace('@PRMULfd - ' + stri(PrSatz.ULfd));
          trace('@PRMParaNr - ' + stri(i));
          trace('@PRMPANr - ' + stri(PrSatz.PaNr));
          trace('@PRMEingetragen - ' + Stri(PrSatz.Messwert[i].Eingetragen));
          trace('@PRMErgebnis - ' + Stri(PrSatz.Messwert[i].Ergebnis));
          trace('@PRMFixListItem - ' + stri(PrSatz.Messwert[i].FixListItem));
          trace('@PRMVarListItem - ' + stri(PrSatz.Messwert[i].VarListItem));
          trace('@PRMWerListItem - ' + stri(PrSatz.Messwert[i].WerListItem));
          trace('@PRMWert - ' + strr(PrSatz.Messwert[i].Wert));
          trace('@PRMMinWertGruen - ' + strr(PrSatz.BestGrenzen[i].MinWertGruen));
          trace('@PRMMaxWertGruen - ' + strr(PrSatz.BestGrenzen[i].MaxWertGruen));
          trace('@PRMMinWertGelb - ' + strr(PrSatz.BestGrenzen[i].MinWertGelb));
          trace('@PRMMaxWertGelb - ' + strr(PrSatz.BestGrenzen[i].MaxWertGelb));
          trace('@PRMMaxWertNn - ' + strr(PrSatz.BestGrenzen[i].MaxWertNn));
          trace('@PRMMaxWertNb - ' + strr(PrSatz.BestGrenzen[i].MaxWertNb));
          trace('@PRMEinheit - ' + strEinheit);
          trace('@PRMDP - ' + stri(PrSatz.BestGrenzen[i].dp));
          trace('@PRMEingetragenB - ' + stri(PrSatz.BestGrenzen[i].Eingetragen));
          trace('@PRMAltern_Methode - ' + stri(PrSatz.Messwert[i].EnAltMeth));
          }
          if (keepSending) then
          begin
            if ((PrSatz.Messwert[i].FixListItem > 0) or
                (PrSatz.Messwert[i].VarListItem > 0) or
                (PrSatz.BestGrenzen[i].Eingetragen = 27) or
                (PrSatz.Messwert[i].Eingetragen > 0) or
                (PrSatz.Messwert[i].Wert > 0) or
                (Length(Strip(PrSatz.BestGrenzen[i].Einheit)) > 0)) then
            begin
              strEinheit := Strip(PrSatz.BestGrenzen[i].Einheit);
              ADOStoredProc1.ProcedureName  := 'prcImportLABMesswert';
              ADOStoredProc1.Parameters.Clear();
              ADOStoredProc1.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, strPINr);
              ADOStoredProc1.Parameters.CreateParameter('@PRMULfd',ftInteger,pdInput, 0, PrSatz.ULfd);
              ADOStoredProc1.Parameters.CreateParameter('@PRMParaNr',ftInteger,pdInput, 0, i);
              ADOStoredProc1.Parameters.CreateParameter('@PRMPANr',ftInteger,pdInput, 0, PrSatz.PaNr);
              ADOStoredProc1.Parameters.CreateParameter('@PRMEingetragen',ftString,pdInput, 1, stri(PrSatz.Messwert[i].Eingetragen));
              ADOStoredProc1.Parameters.CreateParameter('@PRMErgebnis',ftString,pdInput, 1, stri(PrSatz.Messwert[i].Ergebnis));
              ADOStoredProc1.Parameters.CreateParameter('@PRMFixListItem',ftFloat,pdInput, 0, PrSatz.Messwert[i].FixListItem);
              ADOStoredProc1.Parameters.CreateParameter('@PRMVarListItem',ftFloat,pdInput, 0, PrSatz.Messwert[i].VarListItem);
              ADOStoredProc1.Parameters.CreateParameter('@PRMWerListItem',ftFloat,pdInput, 0, PrSatz.Messwert[i].WerListItem);
              ADOStoredProc1.Parameters.CreateParameter('@PRMWert',ftFloat,pdInput, 0, PrSatz.Messwert[i].Wert);
              ADOStoredProc1.Parameters.CreateParameter('@PRMMinWertGruen',ftFloat,pdInput, 0, PrSatz.BestGrenzen[i].MinWertGruen);
              ADOStoredProc1.Parameters.CreateParameter('@PRMMaxWertGruen',ftFloat,pdInput, 0, PrSatz.BestGrenzen[i].MaxWertGruen);
              ADOStoredProc1.Parameters.CreateParameter('@PRMMinWertGelb',ftFloat,pdInput, 0, PrSatz.BestGrenzen[i].MinWertGelb);
              ADOStoredProc1.Parameters.CreateParameter('@PRMMaxWertGelb',ftFloat,pdInput, 0, PrSatz.BestGrenzen[i].MaxWertGelb);
              ADOStoredProc1.Parameters.CreateParameter('@PRMMaxWertNn',ftFloat,pdInput, 0, PrSatz.BestGrenzen[i].MaxWertNn);
              ADOStoredProc1.Parameters.CreateParameter('@PRMMaxWertNb',ftFloat,pdInput, 0, PrSatz.BestGrenzen[i].MaxWertNb);
              ADOStoredProc1.Parameters.CreateParameter('@PRMEinheit',ftString,pdInput, 45, strEinheit);
              ADOStoredProc1.Parameters.CreateParameter('@PRMDP',ftInteger,pdInput, 0, PrSatz.BestGrenzen[i].dp);
              ADOStoredProc1.Parameters.CreateParameter('@PRMEingetragenB',ftInteger,pdInput, 0, PrSatz.BestGrenzen[i].Eingetragen);
              ADOStoredProc1.Parameters.CreateParameter('@PRMAltern_Methode',ftInteger,pdInput, 0, PrSatz.Messwert[i].EnAltMeth);

              try
                ADOStoredProc1.ExecProc;
              except
                on E : Exception do
                begin
                  ADOStoredProc1.Close();
                  trace('uUniLabSql-prcImportLABMesswert-Exception class name = '+E.ClassName);
                  trace('uUniLabSql-prcImportLABMesswert-Exception message = '+E.Message);
                  keepSending := false;
                end;
              end;  // End --> TRY...
            end;    // End --> IF params...
          end;    // End --> IF keepsending...
        end;      // End --> FOR...
        //
      end;
    except
      on E : Exception do
      begin
        trace('uUniLabSql-SendPruef2DB-Exception class name = '+E.ClassName);
        trace('uUniLabSql-SendPruef2DB-Exception message = '+E.Message);
        trace('uUniLabSql-SendPruef2DB-Current val of var -i- = '+stri(i));
      end;
    end;
  finally
    null;
  end;
end;

procedure TdUniLabSql.setAnalyseErgebnis(aID : Integer; const aErgebnis, aEinheit : string);
begin
// MS 22.03.2018 Beginn
// Wird aus Neu-LIMS gesetzt
exit;
// MS 22.03.2018 End
  try
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('update CSM_Detail set');
    query.SQL.Add('Ergebnis = :Ergebnis');
    query.SQL.Add(',Einheit = :Einheit');
    query.SQL.Add('where ID = :ID');
    query.Parameters.ParamByName('Ergebnis').DataType := ftString;
    query.Parameters.ParamByName('Einheit').DataType := ftString;

    if (Trim(aErgebnis) = '')or(Trim(aErgebnis) = '0') then
      query.Parameters.ParamByName('Ergebnis').Value := Null
    else
      query.Parameters.ParamByName('Ergebnis').Value := Trim(aErgebnis);

    if (Trim(aEinheit) = '')or(Trim(aEinheit) = '0') then
      query.Parameters.ParamByName('Einheit').Value := Null
    else
      query.Parameters.ParamByName('Einheit').Value := Trim(aEinheit);
    query.Parameters.ParamByName('ID').DataType := ftInteger;
    query.Parameters.ParamByName('ID').Value := aID;
    query.ExecSQL;
  except
    on E : Exception do
    begin
      ShowFehlerInfo(E);
    end;
  end;
end;

procedure TdUniLabSql.setDataCSM(aProbe : ProbenType; aNoRefreshHandles : array of THandle);
var
  st : string;
  j, k, sn,mAuftragIndex,
  mAltIndex,mAuftrag : Integer;
  mAnalyseSatz : AnalyseType;
  mPruefSatz : PruefType;
  mj : TMonatJahr;
  mOrgCursor : TCursor;
  mParaWer : ParaWerType;
  stl : TStringlist;
  mAnzGesetzt : Integer;
  mFehlendeSaetze : TStringlist;
  mFehlendeAnalysenNr : TStringlist;
begin
  // MS 12.03.2018
  // Die Daten werden in Zukunft aus dem neuen LIMS ge�ndert.
  exit;

  mOrgCursor := Screen.Cursor;
  mFehlendeSaetze := TStringlist.Create;
  mFehlendeAnalysenNr := TStringlist.Create;
  stl := TStringlist.Create;
  try
    mAnzGesetzt := 0;
    qrParameter.Close;
    qrParameter.Open;
    Screen.Cursor := crHourglass;
    mAuftragIndex := 0;
    FillChar(mPruefSatz,SizeOf(mPruefSatz),0);
    if not qrDetail.Active then
      exit;

    qrDetail.DisableControls;
    mAltIndex := qrDetail.FieldByName('ID').AsInteger;
    qrDetail.First;

    for mAuftragIndex := 1 to Length(aProbe.PruefAuftrag) do
    begin
      if aProbe.PruefAuftrag[mAuftragIndex].Art > 0 then
      begin
        sn:=PruefVz.ReadStr(GetPruefKey(aProbe.PiDat,aProbe.PiLfd,mAuftragIndex));
        if sn=0 then
        begin
          mj:= GetMJausDat(aProbe.PiDat);
          OpenArchiv(mj);
          sn:=ARPruefVz.ReadStr(GetPruefKey(aProbe.PiDat,aProbe.PiLfd,mAuftragIndex));
        end;

        GetAnalyseart(aProbe.PruefAuftrag[mAuftragIndex].Art,mAnalyseSatz);

        if sn > 0 then
        begin
          if mj>0 then
          begin
            fSeek(fARPruef,sn);
            fRead(fARPruef,mPruefSatz);
          end
          else
          begin
            fSeek(fPruef,sn);
            fRead(fPruef,mPruefSatz);
          end;

          k := 1;
          for j:=1 to mAnalyseSatz.AnzahlWerte do
          begin
            if (Length(Strip(mAnalyseSatz.Teil[j].BezeichnungD))>0)
            or((mAnalyseSatz.Teil[j].FixListeNr>0)and (mPruefSatz.Messwert[j].FixListItem > 0)) then
              k:=j;
          end;

          if k = 1 then
          begin
            if(mPruefSatz.Messwert[k].FixListItem <> 4 {Probenvorbereitung Mikrobiologie}) then
            begin
              if not qrParameter.Locate('LadisAnalyseNr',aProbe.PruefAuftrag[mAuftragIndex].Art,[])then
                mFehlendeAnalysenNr.Add(Format('Analyse: %s Nr: %d', [Strip(mAnalyseSatz.Oberbegriff), aProbe.PruefAuftrag[mAuftragIndex].Art]));

              if not qrDetail.Locate('LadisAnalyseNr',qrParameter.FieldByName('LadisAnalyseNr').AsString,[]) then
              begin
                MessageDlg(Format('1-CSM-Detail (%s) nicht gefunden!',[qrParameter.FieldByName('CSM_Parameter').AsString]),mtWarning,[mbOk],0);
                exit;
              end;

              st := getFormatErgebnis(mPruefSatz,mAnalyseSatz,k);
              setAnalyseErgebnis(qrDetail.FieldByName('ID').AsInteger, st , mPruefSatz.BestGrenzen[k].Einheit);
              inc(mAnzGesetzt);
              if mAnzGesetzt >= qrDetail.RecordCount  then
                break;
            end;
          end
          else
          begin
            for j:=1 to k do
            begin
              if (mPruefSatz.Messwert[j].WerListItem >0)
              and (mPruefSatz.Messwert[j].FixListItem > 0)
              and (mPruefSatz.Messwert[j].FixListItem <> 4 {Probenvorbereitung Mikrobiologie}) then
              begin
                st:='';
                if not qrParameter.Locate('LadisSatz',mPruefSatz.Messwert[j].FixListItem,[])then
                  mFehlendeAnalysenNr.Add(Format('Analyse: %s Nr: %d Satz: %d', [Strip(mAnalyseSatz.Oberbegriff), mAnalyseSatz.Nummer, mPruefSatz.Messwert[j].FixListItem]));

                if not qrDetail.Locate('Parameter',qrParameter.FieldByName('CSM_Parameter').AsString,[]) then
                begin
                  MessageDlg(Format('2-CSM-Detail (%s) nicht gefunden!',[qrParameter.FieldByName('CSM_Parameter').AsString]),mtWarning,[mbOk],0);
                  exit;
                end;

                if mPruefSatz.Messwert[j].WerListItem>0 then
                  st := getFormatErgebnis(mPruefSatz,mAnalyseSatz,j)
                else
                begin
                  case mPruefSatz.MessWert[j].Eingetragen of
                    1  : st:=Strr(mPruefSatz.MessWert[j].Wert);
                    2  : st:=gx('3037:n.a.');
                  end;
                end;//else

                setAnalyseErgebnis(qrDetail.FieldByName('ID').AsInteger, st , mPruefSatz.BestGrenzen[j].Einheit);
                inc(mAnzGesetzt);
                if mAnzGesetzt >= qrDetail.RecordCount  then
                  break;
              end;//if

              if mAnzGesetzt >= qrDetail.RecordCount  then
                break;
            end;//for
          end;//else
        end;

        if(qrMaster.FieldByName('LadisAnalyseArt').AsInteger <> mAnalyseSatz.Nummer)then
        begin
          setPruefAnalyseArt(qrMaster.FieldByName('ID').AsInteger, mAnalyseSatz.Nummer);
        end;
      end;
    end;

    if mFehlendeSaetze.Count > 0 then
    begin
      mFehlendeSaetze.Insert(0,'Parameter-Sätze nicht gefunden!');
      ShowMessage(mFehlendeSaetze.Text);
    end;

    if mFehlendeAnalysenNr.Count > 0 then
    begin
      mFehlendeAnalysenNr.Insert(0,'Analysen-Sätze nicht gefunden!');
      ShowMessage(mFehlendeAnalysenNr.Text);
    end;

    Refresh(qrMaster);
    qrDetail.Locate('ID',mAltIndex,[]);
    qrDetail.EnableControls;
    MessageAllForms(cUniLabRefresh,aNoRefreshHandles);
  finally
    mFehlendeAnalysenNr.Free;
    mFehlendeSaetze.Free;
    stl.Free;
    Screen.Cursor := mOrgCursor;
  end;

end;

procedure TdUniLabSql.setDataCSM(aProbe : ProbenType; aNoRefreshHandles : array of THandle; aAuftragID : Integer);
var
  mPara : TStringlist;
begin
  mPara := TStringlist.Create();
  try
    mPara.Values['ID'] := IntToStr(aAuftragID);
    if not qrMaster.Active or (qrMaster.FieldByName('ID').AsInteger <> aAuftragID)then
      Load(mPara);
    setDataCSM(aProbe,aNoRefreshHandles);
  finally
    mPara.Free;
  end;
end;

procedure TdUniLabSql.setDetailStatus(aIDs : array of Integer; aStatus : TUniLabCSV.TStatus);
var
  s : string;
  I: Integer;
begin
  if Length(aIDs) <= 0 then
    exit;
  try
    query.Close;
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('update CSM_Detail set Status = :Status');
    query.SQL.Add('where 1= 1');
    for I := 0 to Length(aIDs)-1 do
    begin
      s := s + IntToStr(aIDs[i]);
      if i < Length(aIDs)-1 then
        s := s + ',';
    end;
    query.SQL.Add('and ID in ('+s+')');
    query.Prepared := true;
    query.Parameters.ParamByName('Status').DataType := ftString;
    query.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TUniLabCSV.TStatus),Ord(aStatus));
    query.ExecSQL;
  except
    on E : Exception do
    begin
      ShowFehlerInfo(E);
    end;
  end;
end;

procedure TdUniLabSql.setMasterStatus(aID : Integer; aStatus : TUniLabCSV.TStatus);
begin
  // Master
  query.Close;
  query.SQL.Clear;
  query.Parameters.Clear;
  query.SQL.Add('update CSM_Master set');
  query.SQL.Add('Status = :Status');
  query.SQL.Add('where ID = :ID');
  query.Prepared := true;
  query.Parameters.ParamByName('Status').DataType := ftString;
  query.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TUniLabCSV.TStatus),Ord(aStatus));
  query.Parameters.ParamByName('ID').DataType := ftInteger;
  query.Parameters.ParamByName('ID').Value := aID;
  try
    UniLabDB.BeginTrans;
    query.ExecSQL;
    // Detail
    query.Close;
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('update CSM_Detail set Status = :Status');
    query.SQL.Add('where FK_ Master = :ID');
    query.Prepared := true;
    query.Parameters.ParamByName('Status').DataType := ftString;
    query.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TUniLabCSV.TStatus),Ord(aStatus));
    query.Parameters.ParamByName('ID').DataType := ftInteger;
    query.Parameters.ParamByName('ID').Value := aID;
    query.ExecSQL;
    UniLabDB.CommitTrans;
  except
    on E : Exception do
    begin
      UniLabDB.RollbackTrans;
      ShowFehlerInfo(E);
    end;
  end;
end;

procedure TdUniLabSql.setPruefAnalyseArt(aID,aAnalyseArt : Integer);
begin
  try
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('update CSM_Master set');
    query.SQL.Add('LadisAnalyseArt = :AnalyseArt');
    query.SQL.Add('where ID = :ID');
    query.Parameters.ParamByName('AnalyseArt').DataType := ftInteger;

    if aAnalyseArt <= 0 then
      query.Parameters.ParamByName('AnalyseArt').Value := Null
    else
      query.Parameters.ParamByName('AnalyseArt').Value := aAnalyseArt;
    query.Parameters.ParamByName('ID').DataType := ftInteger;
    query.Parameters.ParamByName('ID').Value := aID;
    query.Prepared := true;
    query.ExecSQL;
  except
    on E : Exception do
      ShowFehlerInfo(E);
  end;
end;

procedure TdUniLabSql.setPruefMasterData(aID : Integer; aData : TStrings);
var
  s : string;
  mIntData : integer;
begin
  try
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('update CSM_Master set');

    s := Trim(aData.Values['AnalyseArt']);
    if s <> '' then
    begin
      query.SQL.Add('LadisAnalyseArt = :AnalyseArt');
      query.Parameters.ParamByName('AnalyseArt').DataType := ftInteger;
      mIntData := Vali(s);
      if mIntData <= 0 then
        query.Parameters.ParamByName('AnalyseArt').Value := Null
      else
        query.Parameters.ParamByName('AnalyseArt').Value := mIntData;
    end;

    query.SQL.Add('where ID = :ID');
    query.Parameters.ParamByName('ID').DataType := ftInteger;
    query.Parameters.ParamByName('ID').Value := aID;
    query.Prepared := true;
    query.ExecSQL;
  except
    on E : Exception do
      ShowFehlerInfo(E);
  end;
end;

class procedure TdUniLabSql.ShowFehlerInfo(E : Exception);
begin
  LadisMessage('Es gab einen Datenbank-Fehler!'+ #13#10+
               'Bitte melden Sie diesen Fehler an geeigneter Stelle.'+#13#10#13#10+
               'Fehlermeldung'+#13#10+E.Message+#13#10+
                E.StackTrace, mtWarning);
end;

class procedure TdUniLabSql.StaticSend2WorklistLOG(aPI : string; aLfdNr : Integer; aAnalyseart: Integer; aKuerzel : string);
var
  mUniLabSql : TdUniLabSql;
  vUsrKuerzel : string;
begin
  try
    mUniLabSql := TdUniLabSql.Create(nil);
    mUniLabSql.ADOStoredProc1.ProcedureName := 'prcImportLABWorklist_Log';
    //
    mUniLabSql.ADOStoredProc1.Parameters.Clear();
    mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMPINr',ftString,pdInput, 10, aPI);
    mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMP_ULfd',ftInteger,pdInput, 0, aLfdNr);
    mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMAnalyseart',ftInteger,pdInput, 0, aAnalyseart);
    mUniLabSql.ADOStoredProc1.Parameters.CreateParameter('@PRMChangedBy',ftString,pdInput, 20, aKuerzel);
    //
    try
      mUniLabSql.ADOStoredProc1.ExecProc;
    except
      on E : Exception
      do begin
        mUniLabSql.ADOStoredProc1.Close();
        raise ESend2WorklistLOG.Create(E.Message);
      end;
    end;
  finally
    vUsrKuerzel := 'XF';
  end;
end;

class procedure TdUniLabSql.Static_SendProbe2DB(PSatz : ProbenType);
var
  mUniLabSql : TdUniLabSql;
begin
  mUniLabSql := TdUniLabSql.Create(nil);
  try
    mUniLabSql.SendProbe2DB(PSatz);
  finally
    mUniLabSql.Free;
  end;
end;

class procedure TdUniLabSql.Static_SendPruef2DB(PrSatz : PruefType);
var
  mUniLabSql : TdUniLabSql;
begin
  mUniLabSql := TdUniLabSql.Create(nil);
  try
    mUniLabSql.SendPruef2DB(PrSatz);
  finally
    mUniLabSql.Free;
  end;
end;

class function TdUniLabSql.sucheAuftrag(const aPI : string): Boolean;
var
  mUniLabSql : TdUniLabSql;
begin
  mUniLabSql := TdUniLabSql.Create(nil);
  try
    try
      result := false;
      mUniLabSql.qrMaster.Close;
      mUniLabSql.qrMaster.SQL.Clear;
      mUniLabSql.qrMaster.Parameters.Clear;
      erstelleMasterBaseSQL(mUniLabSql.qrMaster.SQL);
      mUniLabSql.qrMaster.SQL.Add('where LadisPI = :LadisPI');
      mUniLabSql.qrMaster.Parameters.ParamByName('LadisPI').DataType := ftString;
      mUniLabSql.qrMaster.Parameters.ParamByName('LadisPI').Value := aPI;
      mUniLabSql.qrMaster.Open;
      result := mUniLabSql.qrMaster.FieldByName('ID').AsInteger > 0;
    except
       on E : Exception do
       begin
         ShowFehlerInfo(E);
       end;
    end;
  finally
    mUniLabSql.Free;
  end;
end;

class function TdUniLabSql.sucheAuftrag(const aPI: string; aLfdNr : Integer): Integer;
var
  mUniLabSql : TdUniLabSql;
begin
  mUniLabSql := TdUniLabSql.Create(nil);
  try
    try
      result := 0;
      mUniLabSql.qrMaster.Close;
      mUniLabSql.qrMaster.SQL.Clear;
      mUniLabSql.qrMaster.Parameters.Clear;
      erstelleMasterBaseSQL(mUniLabSql.qrMaster.SQL);
      mUniLabSql.qrMaster.SQL.Add('where LadisPI = :LadisPI');
      mUniLabSql.qrMaster.SQL.Add('and LfdNr = :LfdNr');
      mUniLabSql.qrMaster.Parameters.ParamByName('LadisPI').DataType := ftString;
      mUniLabSql.qrMaster.Parameters.ParamByName('LadisPI').Value := aPI;
      mUniLabSql.qrMaster.Parameters.ParamByName('LfdNr').DataType := ftString;
      mUniLabSql.qrMaster.Parameters.ParamByName('LfdNr').Value := aLfdNr;
      mUniLabSql.qrMaster.Open;
      result := mUniLabSql.qrMaster.FieldByName('ID').AsInteger;
    except
       on E : Exception do
       begin
         ShowFehlerInfo(E);
       end;
    end;
  finally
    mUniLabSql.Free;
  end;
end;

class function TdUniLabSql.sucheAuftrag(const aPI : string;aLfdNr : Integer; out aID : Integer): Boolean;
var
  mUniLabSql : TdUniLabSql;
begin
  result := false;
  aID := 0;
  mUniLabSql := TdUniLabSql.Create(nil);
  try
    try
      mUniLabSql.qrMaster.Close;
      mUniLabSql.qrMaster.SQL.Clear;
      mUniLabSql.qrMaster.Parameters.Clear;
      erstelleMasterBaseSQL(mUniLabSql.qrMaster.SQL);
      mUniLabSql.qrMaster.SQL.Add('where LadisPI = :LadisPI');
      mUniLabSql.qrMaster.SQL.Add('and LfdNr = :LfdNr');
      mUniLabSql.qrMaster.Parameters.ParamByName('LadisPI').DataType := ftString;
      mUniLabSql.qrMaster.Parameters.ParamByName('LadisPI').Value := aPI;
      mUniLabSql.qrMaster.Parameters.ParamByName('LfdNr').DataType := ftString;
      mUniLabSql.qrMaster.Parameters.ParamByName('LfdNr').Value := aLfdNr;
      mUniLabSql.qrMaster.Open;
      aID := mUniLabSql.qrMaster.FieldByName('ID').AsInteger;
      result :=  mUniLabSql.qrMaster.FieldByName('ID').AsInteger > 0;
    except
       on E : Exception do
       begin
         ShowFehlerInfo(E);
       end;
    end;
  finally
    mUniLabSql.Free;
  end;
end;

procedure TdUniLabSql.UniLabDBAfterConnect(Sender: TObject);
begin
  try
    qrKonfig.Open;
  except
    on E : Exception do
      ShowFehlerInfo(E);
  end;
end;

procedure TdUniLabSql.UniLabDBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    UniLabDB.ConnectionString := Main.prpConnectionString02
  else
    UniLabDB.ConnectionString := Main.prpConnectionString01;
 //   UniLabDB.ConnectionString := Main.prpConnectionString01;
 // TMain.LogEvent('procedure TdUniLabSql.DBBeforeConnect -> Conn-String: ' +UniLabDB.ConnectionString);
end;

procedure TdUniLabSql.UpdatePA(aID, aPA: Integer);
begin
  try
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('update CSM_Master set');
    query.SQL.Add('LadisPA = :LadisPA');
    query.SQL.Add('where ID = :ID');
    query.Prepared := true;
    query.Parameters.ParamByName('LadisPA').DataType := ftInteger;
    if(aPA = 0)then
      query.Parameters.ParamByName('LadisPA').Value := Null
    else
      query.Parameters.ParamByName('LadisPA').Value := aPA;
    query.Parameters.ParamByName('ID').DataType := ftInteger;
    query.Parameters.ParamByName('ID').Value := aID;
    query.ExecSQL;
  except
    on E : Exception do
      ShowFehlerInfo(E);
  end;
end;

procedure TdUniLabSql.UpdateProbe(aID : Integer; const aLadisPI : string; aStatus : TUniLabCSV.TStatus);
begin
  try
    query.SQL.Clear;
    query.Parameters.Clear;
    query.SQL.Add('update CSM_Master set');
    query.SQL.Add('Status = :Status');
    query.SQL.Add(',LadisPI = :LadisPI');
    query.SQL.Add('where ID = :ID');
    query.Prepared := true;
    query.Parameters.ParamByName('Status').DataType := ftString;
    query.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TUniLabCSV.TStatus),Ord(aStatus));
    query.Parameters.ParamByName('LadisPI').DataType := ftString;
    query.Parameters.ParamByName('LadisPI').Value := aLadisPI;
    query.Parameters.ParamByName('ID').DataType := ftInteger;
    query.Parameters.ParamByName('ID').Value := aID;
    query.ExecSQL;
  except
    on E : Exception do
      ShowFehlerInfo(E);
  end;
end;

function TdUniLabSql.VersandinHistorie(const aDaten, aAbsenderEmail, aDateiname : String; aEmpfaengerEmail : TStrings): Integer;
begin
  result := 0;
  try
    query.Close;
    query.Sql.Clear;
    query.Parameters.Clear;
    query.SQL.Add('INSERT INTO VersandHistorie( Daten, AbsenderEmail, EmpfaengerEmail, Dateiname)');
    query.SQL.Add('VALUES');
    query.SQL.Add('(:Daten,:AbsenderEmail, :EmpfaengerEmail,:Dateiname) set :ID = scope_identity()');
    query.Parameters.ParamByName('ID').Direction := pdReturnValue;
    query.Parameters.ParamByName('Daten').DataType := ftString;
    query.Parameters.ParamByName('Daten').Value := aDaten;
    query.Parameters.ParamByName('AbsenderEmail').DataType := ftString;
    query.Parameters.ParamByName('AbsenderEmail').Value := aAbsenderEmail;
    query.Parameters.ParamByName('EmpfaengerEmail').DataType := ftString;
    query.Parameters.ParamByName('EmpfaengerEmail').Value := aEmpfaengerEmail.Text;
    query.Parameters.ParamByName('Dateiname').DataType := ftString;
    query.Parameters.ParamByName('Dateiname').Value := aDateiname;
    query.ExecSQL;
    result := (query.Parameters.ParamByName('ID').Value);
  except
     on E : Exception do
     begin
       ShowFehlerInfo(E);
     end;
  end;
end;






// XF - 20190207 - Beginn
// XF - 2019.03.12 - Beginn
// XF - 2019.03.12 - Ende

// XF - 20190207 - Ende

// XF - 20191017 - Beginn
// XF - 20191017 Ende

end.


