unit uLadisDB;

interface

uses
  System.SysUtils, System.Classes, Datasnap.DBClient, Data.DB, JvMemoryDataset,
  JvDataSource, uProbe, uKunde, Typen;

type
  TLadisDB = class(TDataModule)
    mtProbe: TClientDataSet;
    mtProbePIDat: TIntegerField;
    mtProbePILfd: TWordField;
    mtProbeKundennummer0: TIntegerField;
    mtProbeKundennummer1: TWordField;
    mtProbeKundennummer2: TIntegerField;
    mtProbeKopieNr: TIntegerField;
    mtProbeStrukturKey: TStringField;
    mtProbeVorlaeufigKz: TByteField;
    mtProbeAbgeschlossen: TByteField;
    mtProbeGesamtergebnis: TByteField;
    mtProbePVDat: TIntegerField;
    mtProbePVLfd: TWordField;
    mtProbeWDDruckStufe: TByteField;
    mtProbePBSprache: TByteField;
    mtProbeErfassKz: TWordField;
    mtProbeProbenEingang: TIntegerField;
    mtProbeVerfallDat: TIntegerField;
    mtProbeEingangPer: TWordField;
    mtProbeVerpackung: TWordField;
    mtProbeAnzahl: TStringField;
    mtProbeTemperatur: TStringField;
    mtProbeSicherung: TWordField;
    Infos: TStringField;
    mtProbeInfos: TMemoField;
    mtProbeProdukt: TStringField;
    mtProbeCharge1: TStringField;
    mtProbeCharge2: TStringField;
    mtProbeProbenentnahme: TStringField;
    mtProbeTerminDat: TIntegerField;
    mtProbeTerminZeit: TIntegerField;
    mtProbeIntFirma: TStringField;
    mtProbeIntLandKz: TStringField;
    mtProbeLagerraumKz: TWordField;
    mtProbeHerkunftslandKz: TStringField;
    mtProbeIntKopierGrund: TMemoField;
    mtProbePaBemerkung: TMemoField;
    mtProbeSiegelnummer: TStringField;
    mtProbeProbLagerZeit: TWordField;
    mtProbeHistorie: TMemoField;
    mtProbeDruckKz: TByteField;
    mtProbeSPBVers: TByteField;
    mtProbeSPB_PAs: TMemoField;
    mtProbeSPB_Dat: TIntegerField;
    mtProbeSPB_Beurteilung: TMemoField;
    mtProbeOnHold: TByteField;
    mtProbeNachmuster: TByteField;
    mtProbeVersenderLandKz: TStringField;
    mtProbePBSpracheEx: TByteField;
    mtProbeCharge3: TStringField;
    mtWennDann: TClientDataSet;
    mtPruefAuftrag: TClientDataSet;
    ClientDataSet3: TClientDataSet;
    mtPruef: TClientDataSet;
    mtNachuntersuch: TClientDataSet;
    mtProbeID: TAutoIncField;
    mtNachuntersuchID: TAutoIncField;
    mtNachuntersuchRefProbe: TIntegerField;
    mtNachuntersuchNachAm: TIntegerField;
    mtNachuntersuchTerminDat: TIntegerField;
    mtNachuntersuchTerminZeit: TIntegerField;
    mtNachuntersuchNachWer: TWordField;
    mtNachuntersuchNachPer: TByteField;
    mtWennDannID: TAutoIncField;
    mtWennDannRefProbe: TIntegerField;
    mtWennDannArt: TIntegerField;
    mtPruefAuftragID: TAutoIncField;
    mtPruefAuftragRefProbe: TIntegerField;
    mtPruefAuftragArt: TIntegerField;
    mtPruefAuftragPaNr: TIntegerField;
    mtPruefAuftragPBDat: TIntegerField;
    mtPruefAuftragPBLfd: TWordField;
    mtPruefAuftragULfd: TByteField;
    mtPruefAuftragStatus: TByteField;
    mtPruefAuftragPruefErgebnis: TByteField;
    mtPruefAuftragAbgesendet: TByteField;
    mtPruefAuftragFibuAusgegeben_: TByteField;
    mtPruefAuftragFuerKunde: TByteField;
    mtPruefAuftragNachuntersuchNr: TByteField;
    mtPruefAuftragWennDannTabNr: TByteField;
    mtPruefAuftragTerminDat: TIntegerField;
    mtPruefAuftragTerminZeit: TIntegerField;
    mtPruefAuftragTempSnr: TIntegerField;
    mtPruefAuftragABSent: TByteField;
    mtPruefAuftragStatusLabor: TByteField;
    mtPruefAuftragGenehmigt: TByteField;
    mtPruefAuftragZusatzPB4KundNr: TIntegerField;
    mtPruefAuftragPOA: TLongWordField;
    mtPruefID: TAutoIncField;
    mtPruefRefProbe: TIntegerField;
    mtPruefPiDat: TIntegerField;
    mtPruefPiLfd: TWordField;
    mtPruefULfd: TByteField;
    mtPruefPbDat: TIntegerField;
    mtPruefPbLfd: TWordField;
    mtPruefPbKorrNr: TByteField;
    mtPruefPaNr: TIntegerField;
    mtPruefAnalyseart: TIntegerField;
    mtPruefUnterschriftNr: TWordField;
    mtPruefStatus: TByteField;
    mtPruefGesamtErgebnis: TByteField;
    mtPruefAkkreditiert: TByteField;
    mtPruefUnterauftrag: TByteField;
    mtPruefUnterauftragWer: TIntegerField;
    mtPruefBeginnWer: TWordField;
    mtPruefBeginnDat: TIntegerField;
    mtPruefBeginnZeit: TIntegerField;
    mtPruefEndeWer: TWordField;
    mtPruefEndeDat: TIntegerField;
    mtPruefEndeZeit: TIntegerField;
    mtPruefBeurteilung: TMemoField;
    mtPruefAbschlussDat: TIntegerField;
    mtPruefErfassKz: TWordField;
    mtPruefKundenAuftrag: TStringField;
    mtPruefVersDatum: TIntegerField;
    mtPruefErgebnisTextNrArr1: TIntegerField;
    mtPruefErgebnisTextNrArr2: TIntegerField;
    mtPruefErgebnisTextNrArr3: TIntegerField;
    mtPruefErgebnisTextNrArr4: TIntegerField;
    mtPruefErgebnisTextNrArr5: TIntegerField;
    mtPruefHistorie: TMemoField;
    mtPruefPBGenehmigungGenehmigt: TByteField;
    mtPruefPBGenehmigungWer: TWordField;
    mtPruefPBGenehmigungDat: TIntegerField;
    mtPruefPBGenehmigungZeit: TIntegerField;
    mtPruefPiInLaborStatus: TByteField;
    mtPruefPiInLaborWerIn: TWordField;
    mtPruefPiInLaborDatIn: TIntegerField;
    mtPruefPiInLaborZeitIn: TIntegerField;
    mtPruefPiInLaborWerAus: TWordField;
    mtPruefPiInLaborDatAus: TIntegerField;
    mtPruefPiInLaborZeitAus: TIntegerField;
    mtPruefStandardTextVerwenden: TByteField;
    mtPruefPOA: TLongWordField;
    mtPruefPruefauftragKategorie: TByteField;
    mtMesswert: TClientDataSet;
    mtBestGrenze: TClientDataSet;
    mtMesswertID: TAutoIncField;
    mtMesswertRefPruef: TIntegerField;
    mtMesswertEingetragen: TByteField;
    mtMesswertErgebnis: TByteField;
    mtMesswertFixListItem: TWordField;
    mtMesswertVarListItem: TWordField;
    mtMesswertWerListItem: TWordField;
    mtMesswertWert: TFloatField;
    mtMesswertEnAltMeth: TByteField;
    mtBestGrenzeID: TAutoIncField;
    mtBestGrenzeRefPruef: TIntegerField;
    mtBestGrenzeMinWertGruen: TFloatField;
    mtBestGrenzeMaxWertGruen: TFloatField;
    mtBestGrenzeMinWertGelb: TFloatField;
    mtBestGrenzeMaxWertGelb: TFloatField;
    mtBestGrenzeMaxWertNn: TFloatField;
    mtBestGrenzeMaxWertNb: TFloatField;
    mtBestGrenzeEinheit: TStringField;
    mtBestGrenzedp: TByteField;
    mtBestGrenzeEingetragen: TByteField;
    mtWennDannWdWer: TWordField;
    mtWennDannWdGrp: TByteField;
    mtWennDannWdDat: TIntegerField;
    mtWennDannTerminDat: TIntegerField;
    mtWennDannTerminZeit: TIntegerField;
    srcProbe: TJvDataSource;
    srcPruef: TJvDataSource;
    JvDataSource7: TJvDataSource;
    mtProbeCalc_PI: TStringField;
    mtProbeCalc_PI_Datum: TDateTimeField;
    mtProbeK2Firma: TStringField;
    mtProbeK0Firma: TStringField;
    mtProbeK1Firma: TStringField;
    procedure DataModuleCreate(Sender: TObject);
    procedure mtProbeCalcFields(DataSet: TDataSet);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fKunde0: TKunde;
    fKunde1: TKunde;
    fKunde2: TKunde;
  public
    function IU_Probe(aProbe: TProbe): Integer;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Sonstig, uExportToSqlDB, uConvertDatum;

{$R *.dfm}

{
***************************************************************************************************************************************************************************************************************************************************** TLadisDB *****************************************************************************************************************************************************************************************************************************************************
}
procedure TLadisDB.DataModuleCreate(Sender: TObject);
begin
  if(not mtProbe.Active)
  then mtProbe.CreateDataSet;

  if(not mtPruef.Active)
  then mtPruef.CreateDataSet;

  if(not mtNachuntersuch.Active)
  then mtNachuntersuch.CreateDataSet;

  if(not mtWennDann.Active)
  then mtWennDann.CreateDataSet;

  if(not mtPruefAuftrag.Active)
  then mtPruefAuftrag.CreateDataSet;

  if(not mtMesswert.Active)
  then mtMesswert.CreateDataSet;

  if(not mtBestGrenze.Active)
  then mtBestGrenze.CreateDataSet;

  fKunde0 := TKunde.CreateSimple;
  fKunde1 := TKunde.CreateSimple;
  fKunde2 := TKunde.CreateSimple;
end;

procedure TLadisDB.DataModuleDestroy(Sender: TObject);
begin
  fKunde0.Free;
  fKunde1.Free;
  fKunde2.Free;
end;

function TLadisDB.IU_Probe(aProbe: TProbe): Integer;
begin
  mtProbe.Insert();
  mtProbe['PIDat'] := aProbe.LadisProbe.PIDat;
  mtProbe['PILfd'] := aProbe.LadisProbe.PILfd;
  mtProbe['Kundennummer0'] := aProbe.LadisProbe.KundenNummer0;
  mtProbe['Kundennummer1'] := aProbe.LadisProbe.KundenNummer1;
  mtProbe['Kundennummer2'] := aProbe.LadisProbe.KundenNummer2;
  mtProbe['KopieNr'] := aProbe.LadisProbe.KopieNr;
  mtProbe['StrukturKey'] := Strip(aProbe.LadisProbe.StrukturKey);
  mtProbe['VorlaeufigKz'] := aProbe.LadisProbe.VorlaeufigKz;
  mtProbe['Abgeschlossen'] := aProbe.LadisProbe.Abgeschlossen;
  mtProbe['Gesamtergebnis'] := aProbe.LadisProbe.Gesamtergebnis;
  mtProbe['PVDat'] := aProbe.LadisProbe.PVDat;
  mtProbe['PVLfd'] := aProbe.LadisProbe.PVLfd;
  mtProbe['WDDruckStufe'] := aProbe.LadisProbe.WDDruckStufe;
  mtProbe['PBSprache'] := aProbe.LadisProbe.PBSprache;
  mtProbe['ErfassKz'] := aProbe.LadisProbe.ErfassKz;
  mtProbe['ProbenEingang'] := aProbe.LadisProbe.ProbenEingang;
  mtProbe['VerfallDat'] := aProbe.LadisProbe.VerfallDat;
  mtProbe['EingangPer'] := aProbe.LadisProbe.EingangPer;
  mtProbe['Verpackung'] := aProbe.LadisProbe.VerfallDat;
  mtProbe['Anzahl'] := Strip(aProbe.LadisProbe.Anzahl);
  mtProbe['Temperatur'] := Strip(aProbe.LadisProbe.Temperatur);
  mtProbe['Sicherung'] := aProbe.LadisProbe.Sicherung;
  TExportToSqlDB_Data.SetTextField(mtProbeInfos,aProbe.LadisProbe.Infos);
  mtProbe['Produkt'] := Strip(aProbe.LadisProbe.Produkt);
  mtProbe['Charge1'] := Strip(aProbe.LadisProbe.Charge1);
  mtProbe['Charge2'] := Strip(aProbe.LadisProbe.Charge2);
  mtProbe['Probenentnahme'] := Strip(aProbe.LadisProbe.Probenentnahme);
  mtProbe['TerminDat'] := aProbe.LadisProbe.TerminDat;
  mtProbe['TerminZeit'] := aProbe.LadisProbe.TerminZeit;
  mtProbe['IntFirma'] := Strip(aProbe.LadisProbe.IntFirma);
  mtProbe['IntLandKz'] := Strip(aProbe.LadisProbe.IntLandKz);
  mtProbe['LagerraumKz'] := aProbe.LadisProbe.LagerraumKz;
  mtProbe['HerkunftslandKz'] := Strip(aProbe.LadisProbe.HerkunftslandKz);
  mtProbe['IntKopierGrund'] := Strip(aProbe.LadisProbe.IntKopierGrund);
  TExportToSqlDB_Data.SetTextField(mtProbePaBemerkung, aProbe.LadisProbe.PaBemerkung);
  mtProbe['Siegelnummer'] := Strip(aProbe.LadisProbe.Siegelnummer);
  mtProbe['ProbLagerZeit'] := aProbe.LadisProbe.ProbLagerZeit;
  TExportToSqlDB_Data.SetTextField(mtProbeHistorie, aProbe.LadisProbe.Historie);
  mtProbe['DruckKz'] := aProbe.LadisProbe.DruckKz;
  mtProbe['SPBVers'] := aProbe.LadisProbe.SPBVers;
  mtProbe['SPB_PAs'] := Strip(aProbe.LadisProbe.SPB_PAs);
  mtProbe['SPB_Dat'] := aProbe.LadisProbe.SPB_Dat;
  TExportToSqlDB_Data.SetTextField(mtProbeSPB_Beurteilung, aProbe.LadisProbe.SPB_Beurteilung);
  mtProbe['OnHold'] := aProbe.LadisProbe.OnHold;
  mtProbe['Nachmuster'] := aProbe.LadisProbe.Nachmuster;
  mtProbe['VersenderLandKz'] := Strip(aProbe.LadisProbe.VersenderLandKz);
  mtProbe['PBSpracheEx'] := aProbe.LadisProbe.PBSpracheEx;
  mtProbe['Charge3'] := Strip(aProbe.LadisProbe.Charge3);

  if(aProbe.LadisProbe.KundenNummer0 > 0)
  then begin
    fKunde0.LoadKunde(aProbe.LadisProbe.KundenNummer0);
    mtProbe['K0Firma'] := Strip(fKunde0.LadisKunde.Firma);
  end;

  if(aProbe.LadisProbe.KundenNummer1 > 0)
  then begin
    fKunde1.LoadKunde(aProbe.LadisProbe.KundenNummer1);
    mtProbe['K1Firma'] := Strip(fKunde1.LadisKunde.Firma);
  end;

  if(aProbe.LadisProbe.KundenNummer2 > 0)
  then begin
    fKunde2.LoadKunde(aProbe.LadisProbe.KundenNummer2);
    mtProbe['K2Firma'] := Strip(fKunde2.LadisKunde.Firma);
  end;

  mtProbe.Post;
end;

procedure TLadisDB.mtProbeCalcFields(DataSet: TDataSet);
begin
  mtProbe['Calc_PI'] := TProbe.Static_GetPI(mtProbePIDat.AsInteger,mtProbePILfd.AsInteger);
  mtProbe['Calc_PI_Datum'] := TConvertDatum.StaticIntDateToDateTime(mtProbePIDat.AsInteger);

end;

end.



