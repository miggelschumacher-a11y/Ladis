unit uExportToSqlDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen;

type

// MS: 23.07.2018
// F�r direkten Datenexport zur SQL-DB.
  TExportToSqlDB_Data = class(TDataModule)
    Conn: TADOConnection;
    qrProbe: TADOQuery;
    qrPruef: TADOQuery;
    prProbePruefauftrag: TADOQuery;
    qrSuchProbe: TADOQuery;
    procedure ConnBeforeConnect(Sender: TObject);
  private
    { Private-Deklarationen }
    FPiStr : string;
    FProbe : ProbenType;
    FPruef : PruefType;
    FPruefSatzNr : Integer;
    FUlfdNr : Integer;
    procedure ProbePruefsatzToDB(aP_Ulfd : integer);
  public
    { Public-Deklarationen }
    constructor CreateExport(aProbe : ProbenType; aPruef : PruefType; aUlfdNr, aPruefSatzNr : Integer);
    procedure Execute();
    class procedure StaticDoExport(aProbe : ProbenType; aPruef : PruefType; aUlfdNr, aPruefSatzNr : Integer); static;
    class function StaticFormatDatum(aDatum : TTag):String;
    class function StaticEvalDatum(aDatum : TTag):TDateTime;
    class function StaticEvalZeit(aDatum : TTag):TDateTime;
    class procedure SetTextField( aField : TField; aVal : array of byte);
    function SucheProbe(const aPiNr : string):integer;
    procedure ProbeToDB();
    procedure PruefsatzToDB();
  end;

var
  ExportToSqlDB_Data: TExportToSqlDB_Data;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Calls, Sonstig, Variants, Dialogs, DateUtils, dDB;

{$R *.dfm}

constructor TExportToSqlDB_Data.CreateExport(aProbe : ProbenType; aPruef : PruefType; aUlfdNr, aPruefSatzNr : Integer);
begin
  inherited Create(nil);
  FProbe := aProbe;
  FPruef := aPruef;
  FPruefSatzNr := aPruefSatzNr;
  FUlfdNr := aUlfdNr;
end;


procedure TExportToSqlDB_Data.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := DataDb.MainCon.ConnectionString;
//  TMain.LogEvent('procedure TExportToSqlDB_Data.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

class procedure TExportToSqlDB_Data.SetTextField;
var
  mText : string;
begin
  SetLength(mText,SizeOf(aVal));
  Move(aVal, Pointer(mText)^, SizeOf(aVal));
  if(Trim(mText) = '')then
    aField.Value := Null
  else
    aField.Value := mText;
end;

class function TExportToSqlDB_Data.StaticEvalDatum(aDatum : TTag):TDateTime;
var
  mDatum : TDateTime;
begin
  mDatum := 0;
  if(TryStrToDateTime(DatumStri(aDatum),mDatum))then
  begin
    result := mDatum;
  end;
end;

class function TExportToSqlDB_Data.StaticFormatDatum(aDatum : TTag):String;
begin
  // SQL-Server-Format
  result := FormatDateTime('yyyy-mm-dd', StaticEvalDatum(aDatum));
end;

class function TExportToSqlDB_Data.StaticEvalZeit(aDatum : TTag):TDateTime;
var
  mDatum : TDateTime;
begin
  mDatum := 0;
  if(TryStrToTime(DatumStri(aDatum),mDatum))then
    result := mDatum;
end;

// MS: 23.07.2018
// Stellt Daten per direkten Datenexport zur SQL-DB f�r das Portal bereit.
procedure TExportToSqlDB_Data.Execute();
begin
  try
    if not Conn.Connected
    then Conn.Connected := true;

    Conn.BeginTrans;
    ProbeToDB();

    if(FUlfdNr > 0)
    and(FUlfdNr <= MaxPruefAuftrag)and(FProbe.PruefAuftrag[FUlfdNr].Art > 0)
    then ProbePruefsatzToDB(FUlfdNr)
    else exit;

    PruefsatzToDB();
    Conn.CommitTrans;
  except
    on E : Exception
    do begin
      Conn.RollbackTrans;
      LadisMessage('TExportToSqlDB_Data.Execute'+#13#10+E.Message, mtWarning);
    end;
  end;
end;

class procedure TExportToSqlDB_Data.StaticDoExport;
var
  mDB : TExportToSqlDB_Data;
begin
  mDB := TExportToSqlDB_Data.CreateExport(aProbe,aPruef,aUlfdNr, aPruefSatzNr);
  try
    mDB.Execute();
  finally
    mDB.Free;
  end;
end;

procedure TExportToSqlDB_Data.ProbeToDB();
var
  mStruktur : StrukturType;
begin
  FPiStr := GetPiKey(FProbe.PIDat, FProbe.PILfd);
  qrProbe.Close;
  qrProbe.Parameters.ParamByName('PINr').Value := FPiStr;
  qrProbe.Open;
  if(qrProbe.IsEmpty)then
    qrProbe.Insert()
  else
    qrProbe.Edit();

  qrProbe['PiNr'] := FPiStr;
  qrProbe['PIDat'] := StaticFormatDatum(FProbe.PIDat);
  qrProbe['PILfd'] := FProbe.PILfd;
  qrProbe['KundenNummer0'] := FProbe.KundenNummer0;
  qrProbe['KundenNummer1'] := FProbe.KundenNummer1;
  qrProbe['KundenNummer2'] := FProbe.KundenNummer2;
  qrProbe['KopieNr'] := FProbe.KopieNr;
  LoadStruktur(StrukturVz.ReadStr(FProbe.StrukturKey),mStruktur);
  qrProbe['StrukturKey'] := GetStrukturString(mStruktur);
  qrProbe['Abgeschlossen'] := FProbe.Abgeschlossen;
  qrProbe['Gesamtergebnis'] := FProbe.Gesamtergebnis;
  qrProbe['VorlaeufigKz'] := FProbe.VorlaeufigKz;
  qrProbe['PVDat'] := StaticFormatDatum(FProbe.PvDat);
  qrProbe['PVLfd'] := FProbe.PVLfd;
  qrProbe['ErfassKz'] := FProbe.ErfassKz;
  qrProbe['ProbenEingang'] := FProbe.ProbenEingang;
  qrProbe['VerfallDat'] := StaticFormatDatum(FProbe.VerfallDat);
  qrProbe['EingangPer'] := FProbe.EingangPer;
  qrProbe['Verpackung'] := FProbe.Verpackung;
  qrProbe['Anzahl'] := Strip(FProbe.Anzahl);
  qrProbe['Temperatur'] := Strip(FProbe.Temperatur);
  qrProbe['Sicherung'] := FProbe.Sicherung;
  qrProbe['Sichtpruefung'] := Strip(FProbe.Sichtpruefung);
  SetTextField(qrProbe.FieldByName('Infos'),FProbe.Infos);
  qrProbe['Produkt'] := Strip(FProbe.Produkt);
  qrProbe['Charge1'] := Strip(FProbe.Charge1);
  qrProbe['Charge2'] := Strip(FProbe.Charge2);
  qrProbe['Probenentnahme'] := Strip(FProbe.Probenentnahme);
  SetTextField(qrProbe.FieldByName('PaBemerkung'),FProbe.PaBemerkung);
  qrProbe['TerminDat'] := StaticFormatDatum(FProbe.PvDat);
  qrProbe['TerminZeit'] := StaticEvalZeit(FProbe.PvDat);
  qrProbe['IntFirma'] := Strip(FProbe.IntFirma);
  qrProbe['IntLandKz'] := Strip(FProbe.IntLandKz);
  qrProbe['LagerraumKz'] := FProbe.LagerraumKz;
  qrProbe['HerkunftslandKz'] := Strip(FProbe.HerkunftslandKz);
  qrProbe['IntKopierGrund'] := Strip(FProbe.IntKopierGrund);
  qrProbe['Siegelnummer'] := Strip(FProbe.Siegelnummer);
  qrProbe['Probenlagerzeit'] := FProbe.ProbLagerZeit;
  SetTextField(qrProbe.FieldByName('Historie'),FProbe.Historie);
  qrProbe['VersenderLand'] := Strip(FProbe.VersenderLandKz);
  qrProbe.Post;
end;

procedure TExportToSqlDB_Data.ProbePruefsatzToDB;
begin
  prProbePruefauftrag.Close;
  prProbePruefauftrag.Parameters.ParamByName('PiNr').Value := FPiStr;
  prProbePruefauftrag.Parameters.ParamByName('P_ULfd').Value := aP_Ulfd;
  prProbePruefauftrag.Open;
  if(prProbePruefauftrag.IsEmpty)then
    prProbePruefauftrag.Insert
  else
    prProbePruefauftrag.Edit;

  prProbePruefauftrag['PINr'] := FPiStr;
  prProbePruefauftrag['P_ULfd'] := aP_Ulfd;
  prProbePruefauftrag['Art'] := FProbe.PruefAuftrag[aP_Ulfd].Art;
  prProbePruefauftrag['PaNr'] := FProbe.PruefAuftrag[aP_Ulfd].PaNr;
  prProbePruefauftrag['PBDat'] := StaticFormatDatum(FProbe.PruefAuftrag[aP_Ulfd].PBDat);
  prProbePruefauftrag['PBLfd'] := FProbe.PruefAuftrag[aP_Ulfd].PBLfd;
  prProbePruefauftrag['ULfd'] := FProbe.PruefAuftrag[aP_Ulfd].ULfd;
  prProbePruefauftrag['Status'] := FProbe.PruefAuftrag[aP_Ulfd].Status;
  prProbePruefauftrag['PruefErgebnis'] := FProbe.PruefAuftrag[aP_Ulfd].PruefErgebnis;
  prProbePruefauftrag['Abgesendet'] := FProbe.PruefAuftrag[aP_Ulfd].Abgesendet;
  prProbePruefauftrag['FibuAusgegeben_'] := FProbe.PruefAuftrag[aP_Ulfd].FibuAusgegeben_;
  prProbePruefauftrag['FuerKunde'] := FProbe.PruefAuftrag[aP_Ulfd].FuerKunde;
  prProbePruefauftrag['NachuntersuchNr'] := FProbe.PruefAuftrag[aP_Ulfd].NachuntersuchNr;
  prProbePruefauftrag['WennDannTabNr'] := FProbe.PruefAuftrag[aP_Ulfd].WennDannTabNr;
  prProbePruefauftrag['TerminDat'] := StaticFormatDatum( FProbe.PruefAuftrag[aP_Ulfd].TerminDat);
  prProbePruefauftrag['TerminZeit'] := StaticEvalZeit(FProbe.PruefAuftrag[aP_Ulfd].TerminZeit);
  prProbePruefauftrag['TempSnr'] := FProbe.PruefAuftrag[aP_Ulfd].TempSnr;
  prProbePruefauftrag['ABSent'] := FProbe.PruefAuftrag[aP_Ulfd].ABSent;
  prProbePruefauftrag['StatusLabor'] := FProbe.PruefAuftrag[aP_Ulfd].StatusLabor;
  { DONE : MS: 01.08.2018 -> Ist laut Xavier unwichtig.
//  prProbePruefauftrag['FuerKundeZ1'] := ?
//  prProbePruefauftrag['FuerKundeZ2'] := ? }
  prProbePruefauftrag['FuerKundeZ1'] := 0;
  prProbePruefauftrag['FuerKundeZ2'] := 0;
  prProbePruefauftrag['Genehmigt'] :=  FProbe.PruefAuftrag[aP_Ulfd].Genehmigt;
  prProbePruefauftrag['ZusatzPB4KundNr'] := FProbe.PruefAuftrag[aP_Ulfd].ZusatzPB4KundNr;
  prProbePruefauftrag.Post;
end;


procedure TExportToSqlDB_Data.PruefsatzToDB();
var
  mDatum : TDateTime;
  mPiStr : string;
  mRec_ID : integer;
begin
  mPiStr := GetPiKey( FPruef.PiDat, FPruef.PiLfd);
  qrPruef.Parameters.ParamByName('PiNr').Value := mPiStr;
  qrPruef.Parameters.ParamByName('ULfd').Value := FPruef.ULfd;
  qrPruef.Open;
  if(qrPruef.IsEmpty)then
    qrPruef.Insert()
  else
    qrPruef.Edit();

  qrPruef['PiNr'] := mPiStr;
  qrPruef['PiDat'] := StaticFormatDatum(FPruef.PiDat);
  qrPruef['PiLfd'] := FPruef.PiLfd;
  qrPruef['ULfd'] := FPruef.ULfd;
  qrPruef['Satz_Nr'] := FPruefSatzNr;
  qrPruef['PbDat'] := StaticFormatDatum(FPruef.PbDat);
  qrPruef['PbLfd'] := FPruef.PbLfd;
  qrPruef['PbKorrNr'] := FPruef.PbKorrNr;
  qrPruef['PaNr'] := FPruef.PaNr;
  qrPruef['Analyseart'] := FPruef.Analyseart;
  qrPruef['UnterschriftNr'] := FPruef.UnterschriftNr;
  qrPruef['Status'] := FPruef.Status;
  qrPruef['GesamtErgebnis'] := FPruef.GesamtErgebnis;
  qrPruef['Akkreditiert'] := FPruef.Akkreditiert;
  qrPruef['Unterauftrag'] := FPruef.Unterauftrag;
  qrPruef['UnterauftragWer'] := FPruef.UnterauftragWer;
  qrPruef['Beginn_Wer'] := FPruef.Beginn.Wer;
  qrPruef['Beginn_Dat'] := StaticFormatDatum(FPruef.Beginn.Dat);
  qrPruef['Beginn_Zeit'] := StaticEvalZeit(FPruef.Beginn.Zeit);
  qrPruef['Ende_Wer'] := FPruef.Ende.Wer;
  qrPruef['Ende_Dat'] := StaticFormatDatum(FPruef.Ende.Dat);
  qrPruef['Ende_Zeit'] := StaticEvalZeit(FPruef.Ende.Zeit);
  qrPruef['Beurteilung'] := Strip(FPruef.Beurteilung);
  qrPruef['AbschlussDat'] := StaticFormatDatum(FPruef.AbschlussDat);
  qrPruef['ErfassKz'] := FPruef.ErfassKz;
  qrPruef['KundenAuftrag'] := Strip(FPruef.KundenAuftrag);
  qrPruef['VersDatum'] := StaticFormatDatum(FPruef.VersDatum);
  qrPruef['ErgebnisTextNrArr1'] := FPruef.ErgebnisTextNrArr[1];
  qrPruef['ErgebnisTextNrArr2'] := FPruef.ErgebnisTextNrArr[2];
  qrPruef['ErgebnisTextNrArr3'] := FPruef.ErgebnisTextNrArr[3];
  qrPruef['ErgebnisTextNrArr4'] := FPruef.ErgebnisTextNrArr[4];
  qrPruef['ErgebnisTextNrArr5'] := FPruef.ErgebnisTextNrArr[5];
  SetTextField(qrPruef.FieldByName('Historie'),FPruef.Historie);
  qrPruef['PBNr'] := 'PB'+GetPiKey(FPruef.PbDat,FPruef.PbLfd);
  mDatum := StaticEvalDatum(FPruef.PiDat);
  qrPruef['Monat'] := Format('%d/%d',[MonthOfTheYear(mDatum),YearOf(mDatum)]);
  qrPruef['PBGenehm_Genehmigt'] := FPruef.PBGenehmigung.Genehmigt;
  qrPruef['PBGenehm_Wer'] := FPruef.PBGenehmigung.Wer;
  qrPruef['PBGenehm_Dat'] := StaticFormatDatum(FPruef.PBGenehmigung.Dat);
  qrPruef['PBGenehm_Zeit'] := StaticEvalZeit(FPruef.PBGenehmigung.Zeit);
  qrPruef['PiInLabor_Status'] := FPruef.PiInLabor.Status;
  qrPruef['PiInLabor_WerIn'] := FPruef.PiInLabor.WerIn;
  qrPruef['PiInLabor_DatIn'] := StaticFormatDatum(FPruef.PiInLabor.DatIn);
  qrPruef['PiInLabor_ZeitIn'] := StaticEvalZeit(FPruef.PiInLabor.ZeitIn);
  qrPruef['PiInLabor_WerAus'] := FPruef.PiInLabor.WerAus;
  qrPruef['PiInLabor_DatAus'] := StaticFormatDatum(FPruef.PiInLabor.DatAus);
  qrPruef['PiInLabor_ZeitAus'] := StaticEvalZeit(FPruef.PiInLabor.ZeitAus);
  qrPruef.Post();
end;

function TExportToSqlDB_Data.SucheProbe(const aPiNr: string): integer;
begin
  qrSuchProbe.Close;
  qrSuchProbe.Parameters.ParamByName('PiNr').Value := aPiNr;
  qrSuchProbe.Open;
  if(qrSuchProbe.IsEmpty)then
    result := 0
  else
    result := qrSuchProbe.FieldByName('Rec_ID').AsInteger;
end;

end.


