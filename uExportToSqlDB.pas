unit uExportToSqlDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen;

type

// MS: 23.07.2018
// F�r direkten Datenexport zur SQL-DB.
  TExportToSqlDB_Data = class(TDataModule)
    DB: TADOConnection;
    qrProbe: TADOQuery;
    qrPruef: TADOQuery;
    prProbePruefauftrag: TADOQuery;
    qrSuchProbe: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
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
    class procedure DoExport(aProbe : ProbenType; aPruef : PruefType; aUlfdNr, aPruefSatzNr : Integer); static;
    class function FormatDatum(aDatum : TTag):String;
    class function EvalDatum(aDatum : TTag):TDateTime;
    class function EvalZeit(aDatum : TTag):TDateTime;
    class procedure SetTextField( aField : TField; aVal : array of byte);
    function SucheProbe(const aPiNr : string):integer;
    procedure ProbeToDB();
    procedure PruefsatzToDB();
  end;

var
  ExportToSqlDB_Data: TExportToSqlDB_Data;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Calls, Sonstig, Variants, Dialogs, DateUtils;

{$R *.dfm}

constructor TExportToSqlDB_Data.CreateExport(aProbe : ProbenType; aPruef : PruefType; aUlfdNr, aPruefSatzNr : Integer);
begin
  inherited Create(nil);
  FProbe := aProbe;
  FPruef := aPruef;
  FPruefSatzNr := aPruefSatzNr;
  FUlfdNr := aUlfdNr;
end;


procedure TExportToSqlDB_Data.DBBeforeConnect(Sender: TObject);
begin
  DB.ConnectionString := Main.prpConnectionString02;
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

class function TExportToSqlDB_Data.EvalDatum(aDatum : TTag):TDateTime;
var
  mDatum : TDateTime;
begin
  mDatum := 0;
  if(TryStrToDateTime(DatumStri(aDatum),mDatum))then
  begin
    result := mDatum;
  end;
end;

class function TExportToSqlDB_Data.FormatDatum(aDatum : TTag):String;
begin
  // SQL-Server-Format
  result := FormatDateTime('yyyy-mm-dd', EvalDatum(aDatum));
end;

class function TExportToSqlDB_Data.EvalZeit(aDatum : TTag):TDateTime;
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
    if not DB.Connected then
      DB.Connected := true;
    DB.BeginTrans;
    ProbeToDB();
    if(FUlfdNr > 0)and(FUlfdNr <= MaxPruefAuftrag)and(FProbe.PruefAuftrag[FUlfdNr].Art > 0)then
    begin
      ProbePruefsatzToDB(FUlfdNr);
    end
    else
      exit;
    PruefsatzToDB();
    DB.CommitTrans;
  except
    on E : Exception do
    begin
       DB.RollbackTrans;
       LadisMessage(E.Message, mtWarning);
    end;
  end;
end;

class procedure TExportToSqlDB_Data.DoExport;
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
  qrProbe['PIDat'] := FormatDatum(FProbe.PIDat);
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
  qrProbe['PVDat'] := FormatDatum(FProbe.PvDat);
  qrProbe['PVLfd'] := FProbe.PVLfd;
  qrProbe['ErfassKz'] := FProbe.ErfassKz;
  qrProbe['ProbenEingang'] := FProbe.ProbenEingang;
  qrProbe['VerfallDat'] := FormatDatum(FProbe.VerfallDat);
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
  qrProbe['TerminDat'] := FormatDatum(FProbe.PvDat);
  qrProbe['TerminZeit'] := EvalZeit(FProbe.PvDat);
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
  prProbePruefauftrag['PBDat'] := FormatDatum(FProbe.PruefAuftrag[aP_Ulfd].PBDat);
  prProbePruefauftrag['PBLfd'] := FProbe.PruefAuftrag[aP_Ulfd].PBLfd;
  prProbePruefauftrag['ULfd'] := FProbe.PruefAuftrag[aP_Ulfd].ULfd;
  prProbePruefauftrag['Status'] := FProbe.PruefAuftrag[aP_Ulfd].Status;
  prProbePruefauftrag['PruefErgebnis'] := FProbe.PruefAuftrag[aP_Ulfd].PruefErgebnis;
  prProbePruefauftrag['Abgesendet'] := FProbe.PruefAuftrag[aP_Ulfd].Abgesendet;
  prProbePruefauftrag['FibuAusgegeben_'] := FProbe.PruefAuftrag[aP_Ulfd].FibuAusgegeben_;
  prProbePruefauftrag['FuerKunde'] := FProbe.PruefAuftrag[aP_Ulfd].FuerKunde;
  prProbePruefauftrag['NachuntersuchNr'] := FProbe.PruefAuftrag[aP_Ulfd].NachuntersuchNr;
  prProbePruefauftrag['WennDannTabNr'] := FProbe.PruefAuftrag[aP_Ulfd].WennDannTabNr;
  prProbePruefauftrag['TerminDat'] := FormatDatum( FProbe.PruefAuftrag[aP_Ulfd].TerminDat);
  prProbePruefauftrag['TerminZeit'] := EvalZeit(FProbe.PruefAuftrag[aP_Ulfd].TerminZeit);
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
  qrPruef['PiDat'] := FormatDatum(FPruef.PiDat);
  qrPruef['PiLfd'] := FPruef.PiLfd;
  qrPruef['ULfd'] := FPruef.ULfd;
  qrPruef['Satz_Nr'] := FPruefSatzNr;
  qrPruef['PbDat'] := FormatDatum(FPruef.PbDat);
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
  qrPruef['Beginn_Dat'] := FormatDatum(FPruef.Beginn.Dat);
  qrPruef['Beginn_Zeit'] := EvalZeit(FPruef.Beginn.Zeit);
  qrPruef['Ende_Wer'] := FPruef.Ende.Wer;
  qrPruef['Ende_Dat'] := FormatDatum(FPruef.Ende.Dat);
  qrPruef['Ende_Zeit'] := EvalZeit(FPruef.Ende.Zeit);
  qrPruef['Beurteilung'] := Strip(FPruef.Beurteilung);
  qrPruef['AbschlussDat'] := FormatDatum(FPruef.AbschlussDat);
  qrPruef['ErfassKz'] := FPruef.ErfassKz;
  qrPruef['KundenAuftrag'] := Strip(FPruef.KundenAuftrag);
  qrPruef['VersDatum'] := FormatDatum(FPruef.VersDatum);
  qrPruef['ErgebnisTextNrArr1'] := FPruef.ErgebnisTextNrArr[1];
  qrPruef['ErgebnisTextNrArr2'] := FPruef.ErgebnisTextNrArr[2];
  qrPruef['ErgebnisTextNrArr3'] := FPruef.ErgebnisTextNrArr[3];
  qrPruef['ErgebnisTextNrArr4'] := FPruef.ErgebnisTextNrArr[4];
  qrPruef['ErgebnisTextNrArr5'] := FPruef.ErgebnisTextNrArr[5];
  SetTextField(qrPruef.FieldByName('Historie'),FPruef.Historie);
  qrPruef['PBNr'] := 'PB'+GetPiKey(FPruef.PbDat,FPruef.PbLfd);
  mDatum := EvalDatum(FPruef.PiDat);
  qrPruef['Monat'] := Format('%d/%d',[MonthOfTheYear(mDatum),YearOf(mDatum)]);
  qrPruef['PBGenehm_Genehmigt'] := FPruef.PBGenehmigung.Genehmigt;
  qrPruef['PBGenehm_Wer'] := FPruef.PBGenehmigung.Wer;
  qrPruef['PBGenehm_Dat'] := FormatDatum(FPruef.PBGenehmigung.Dat);
  qrPruef['PBGenehm_Zeit'] := EvalZeit(FPruef.PBGenehmigung.Zeit);
  qrPruef['PiInLabor_Status'] := FPruef.PiInLabor.Status;
  qrPruef['PiInLabor_WerIn'] := FPruef.PiInLabor.WerIn;
  qrPruef['PiInLabor_DatIn'] := FormatDatum(FPruef.PiInLabor.DatIn);
  qrPruef['PiInLabor_ZeitIn'] := EvalZeit(FPruef.PiInLabor.ZeitIn);
  qrPruef['PiInLabor_WerAus'] := FPruef.PiInLabor.WerAus;
  qrPruef['PiInLabor_DatAus'] := FormatDatum(FPruef.PiInLabor.DatAus);
  qrPruef['PiInLabor_ZeitAus'] := EvalZeit(FPruef.PiInLabor.ZeitAus);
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


