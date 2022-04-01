unit uLadisDB;

interface

uses
  System.SysUtils, System.Classes, Datasnap.DBClient, Data.DB, JvMemoryDataset;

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
    ClientDataSet2: TClientDataSet;
    ClientDataSet3: TClientDataSet;
    ClientDataSet4: TClientDataSet;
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
    mtWennDannWdWer: TWordField;
    mtWennDannWdGrp: TByteField;
    mtWennDannWdDat: TIntegerField;
    mtWennDannTerminDat: TIntegerField;
    mtWennDannTerminZeit: TIntegerField;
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

end.
