unit uLadisDB;

interface

uses
  System.SysUtils, System.Classes, Datasnap.DBClient, Data.DB, JvMemoryDataset,
  JvDataSource;

type
  TLadisDB = class(TDataModule)
    mtProbe: TClientDataSet;
    mtProbePIData: TIntegerField;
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
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

var
  LadisDB: TLadisDB;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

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
end;

end.
