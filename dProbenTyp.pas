unit dProbenTyp;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient, Typen;

type
  TProbenTypData = class(TDataModule)
    cdsProbe: TClientDataSet;
    cdsProbePruefauftrag: TClientDataSet;
    cdsWD: TClientDataSet;
    cdsNU: TClientDataSet;
    srcProbe: TDataSource;
    cdsPruef: TClientDataSet;
    srcProbePruefauftrag: TDataSource;
    cdsMesswert: TClientDataSet;
    srcPruef: TDataSource;
    cdsBestGrenze: TClientDataSet;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure cdsProbeBeforeDelete(DataSet: TDataSet);
    procedure cdsProbeAfterOpen(DataSet: TDataSet);
    procedure cdsPruefAfterOpen(DataSet: TDataSet);
  private
    fInfoListe: TStringlist;
    function MakePI(aDatum : TDateTime; aLfdNr : Integer): Integer;
    function ExtractDatumAusPI(aPI : Int64): TDateTime;
    function ExtractLfdNrAusPI(aPI: int64): Integer;
    procedure FuellePruefauftrag(aProbe : ProbenType; aPI : Integer; mMonatJahr : Integer);
    procedure FuelleNU(aProbe: ProbenType; aPI: Int64);
    procedure FuelleWD(aProbe : ProbenType; aPI : Integer);
    procedure FuelleBestGrenze(aPruef: PruefType; aPI: int64; aULfd: Integer);
    procedure mtBooleanFieldText(Sender: TField; var Text: string; DisplayText: Boolean);
  public
    procedure FuelleProbe(aProbe: ProbenType; aPI: Int64; aRecNo: Integer; const aDatei:string);
    procedure FuellePruef(aPruef: PruefType; aPI: Int64; aRecNo: integer; const aDatei:string);
    procedure FuelleMesswert(aPruef: PruefType; aPI: Int64; aRecNo: Integer; const aDatei: string);
    procedure Lade(aPI: Int64);
    procedure Clear;
    property InfoListe: TStringlist read fInfoListe;
  end;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

uses
  Calls,Sonstig, InfoText, NetzIO, DateUtils, Mvz, uPruefsatz;

{
************************************************************************************************************************************************************************************************************************************************** TProbenTypData **************************************************************************************************************************************************************************************************************************************************
}
procedure TProbenTypData.cdsProbeAfterOpen(DataSet: TDataSet);
begin
  Dataset.FieldByName('select').OnGetText := mtBooleanFieldText;
end;

procedure TProbenTypData.cdsProbeBeforeDelete(DataSet: TDataSet);
begin
  while not cdsBestGrenze.IsEmpty do
    cdsBestGrenze.Delete;
  while not cdsMesswert.IsEmpty do
    cdsMesswert.Delete;
  while not cdsPruef.IsEmpty do
    cdsPruef.Delete;
  while not cdsWD.IsEmpty do
    cdsWD.Delete;
  while not cdsNU.IsEmpty do
    cdsNU.Delete;
  while not cdsProbePruefauftrag.IsEmpty do
    cdsProbePruefauftrag.Delete;
end;

procedure TProbenTypData.cdsPruefAfterOpen(DataSet: TDataSet);
begin
  Dataset.FieldByName('select').OnGetText := mtBooleanFieldText;
end;

procedure TProbenTypData.Clear;
begin
  cdsProbe.EmptyDataSet;
  cdsProbePruefauftrag.EmptyDataSet;
  cdsNU.EmptyDataSet;
  cdsWD.EmptyDataSet;
  cdsPruef.EmptyDataSet;
  cdsMesswert.EmptyDataSet;
  cdsBestGrenze.EmptyDataSet;
end;

procedure TProbenTypData.mtBooleanFieldText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
end;

procedure TProbenTypData.DataModuleCreate(Sender: TObject);
begin
  fInfoListe := TStringlist.Create;
  cdsProbe.Close;
  cdsProbe.FieldDefs.Clear;
  cdsProbe.IndexDefs.Clear;
  cdsProbe.FieldDefs.Add('Gruppe',ftInteger);
  cdsProbe.FieldDefs.Add('select',ftInteger);
  cdsProbe.FieldDefs.Add('ID',ftAutoInc);
  cdsProbe.FieldDefs.Add('RecNo',ftInteger);
  cdsProbe.FieldDefs.Add('Datei',ftString,30);
  cdsProbe.FieldDefs.Add('PI',ftString,10);
  cdsProbe.FieldDefs.Add('PIDat',ftInteger);
  cdsProbe.FieldDefs.Add('PILfd',ftInteger);
  cdsProbe.FieldDefs.Add('KundenNummer0',ftInteger);
  cdsProbe.FieldDefs.Add('KundenNummer1',ftInteger);
  cdsProbe.FieldDefs.Add('KundenNummer2',ftInteger);
  cdsProbe.FieldDefs.Add('KopieNr',ftInteger);
  cdsProbe.FieldDefs.Add('StrukturKey',ftString,11);
  cdsProbe.FieldDefs.Add('Abgeschlossen',ftInteger);
  cdsProbe.FieldDefs.Add('Gesamtergebnis',ftInteger);
  cdsProbe.FieldDefs.Add('VorlaeufigKz',ftInteger);
  cdsProbe.FieldDefs.Add('PVDat',ftInteger);
  cdsProbe.FieldDefs.Add('PVLfd',ftInteger);
  cdsProbe.FieldDefs.Add('WDDruckStufe',ftInteger);
  cdsProbe.FieldDefs.Add('PBSprache',ftInteger);
  cdsProbe.FieldDefs.Add('ErfassKz',ftInteger);
  cdsProbe.FieldDefs.Add('ProbenEingang',ftInteger);
  cdsProbe.FieldDefs.Add('VerfallDat',ftInteger);
  cdsProbe.FieldDefs.Add('EingangPer',ftInteger);
  cdsProbe.FieldDefs.Add('Verpackung',ftInteger);
  cdsProbe.FieldDefs.Add('Anzahl',ftString,30);
  cdsProbe.FieldDefs.Add('Temperatur',ftString,5);
  cdsProbe.FieldDefs.Add('Sicherung',ftInteger);
  cdsProbe.FieldDefs.Add('Sichtpruefung',ftString,30);
  cdsProbe.FieldDefs.Add('Infos',ftBlob);
  cdsProbe.FieldDefs.Add('Produkt',ftString,40);
  cdsProbe.FieldDefs.Add('Charge1',ftString,40);
  cdsProbe.FieldDefs.Add('Charge2',ftString,40);
  cdsProbe.FieldDefs.Add('Charge3',ftString,3);
  cdsProbe.FieldDefs.Add('Probenentnahme',ftString,30);
  cdsProbe.FieldDefs.Add('TerminDat',ftString, 15);
  cdsProbe.FieldDefs.Add('TerminZeit',ftInteger);
  cdsProbe.FieldDefs.Add('IntFirma',ftString,20);
  cdsProbe.FieldDefs.Add('IntLandKz',ftString,3);
  cdsProbe.FieldDefs.Add('LagerraumKz',ftInteger);
  cdsProbe.FieldDefs.Add('HerkunftslandKz',ftString,3);
  cdsProbe.FieldDefs.Add('IntKopierGrund',ftString,100);
  cdsProbe.FieldDefs.Add('PaBemerkung',ftBlob);
  cdsProbe.FieldDefs.Add('Siegelnummer',ftString,20);
  cdsProbe.FieldDefs.Add('ProbLagerZeit',ftInteger);
  cdsProbe.FieldDefs.Add('Historie',ftBlob);
  cdsProbe.FieldDefs.Add('DruckKz',ftInteger);
  cdsProbe.FieldDefs.Add('SPBVers',ftInteger);
  cdsProbe.FieldDefs.Add('SPB_PAs',ftString,120);
  cdsProbe.FieldDefs.Add('SPB_Dat',ftInteger);
  cdsProbe.FieldDefs.Add('SPB_Beurteilung',ftBlob);
  cdsProbe.FieldDefs.Add('OnHold',ftInteger);
  cdsProbe.FieldDefs.Add('Nachmuster',ftInteger);
  cdsProbe.FieldDefs.Add('VersenderLandKz',ftString,3);
  cdsProbe.FieldDefs.Add('PBSpracheEx',ftInteger);
  cdsProbe.IndexDefs.Add('IDX','PI',[]);
  cdsProbe.IndexFieldNames := 'PI';
  cdsProbe.CreateDataSet;
  cdsProbe.Open;
  // Langtexte nicht im Grid zeigen.
//  cdsProbe.FieldByName('Infos').Visible := false;
//  cdsProbe.FieldByName('PaBemerkung').Visible := false;
//  cdsProbe.FieldByName('Historie').Visible := false;
//  cdsProbe.FieldByName('SPB_Beurteilung').Visible := false;

  cdsProbePruefauftrag.Close;
  cdsProbePruefauftrag.FieldDefs.Clear;
  cdsProbePruefauftrag.IndexDefs.Clear;
  cdsProbePruefauftrag.FieldDefs.Add('RecNo',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('PI',ftLargeInt);
  cdsProbePruefauftrag.FieldDefs.Add('Art',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('PaNr',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('PBDat',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('PBLfd',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('ULfd',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('PseudoULfd',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('Status',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('PruefErgebnis',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('Abgesendet',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('FibuAusgegeben_',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('FuerKunde',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('NachuntersuchNr',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('WennDannTabNr',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('TerminDat',ftString, 15);
  cdsProbePruefauftrag.FieldDefs.Add('TerminZeit',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('TempSnr',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('ABSent',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('StatusLabor',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('Genehmigt',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('ZusatzPB4KundNr',ftInteger);
  cdsProbePruefauftrag.FieldDefs.Add('POA',ftInteger);
  cdsProbePruefauftrag.IndexDefs.Add('IDX','PI;PseudoULfd',[]);
  cdsProbePruefauftrag.IndexFieldNames := 'PI;PseudoULfd';
  cdsProbePruefauftrag.CreateDataSet;
  cdsProbePruefauftrag.Open;
  //cdsProbePruefauftrag.FieldByName('PI').Visible := false;
  //cdsProbePruefauftrag.FieldByName('PseudoULfd').DisplayLabel := 'Array-Index';

  cdsNU.Close;
  cdsNU.FieldDefs.Clear;
  cdsNU.IndexDefs.Clear;
  cdsNU.FieldDefs.Add('RecNo',ftInteger);
  cdsNU.FieldDefs.Add('PI',ftLargeInt);
  cdsNU.FieldDefs.Add('NachAm',ftInteger);
  cdsNU.FieldDefs.Add('TerminDat',ftInteger);
  cdsNU.FieldDefs.Add('TerminZeit',ftInteger);
  cdsNU.FieldDefs.Add('NachWer',ftInteger);
  cdsNU.FieldDefs.Add('NachPer',ftInteger);
  cdsNU.IndexDefs.Add('IDX','PI',[]);
  cdsNU.IndexFieldNames := 'PI';
  cdsNU.CreateDataSet;
  cdsNU.Open;
  cdsNU.FieldByName('PI').Visible := false;

  cdsWD.Close;
  cdsWD.FieldDefs.Clear;
  cdsWD.IndexDefs.Clear;
  cdsWD.FieldDefs.Add('RecNo',ftInteger);
  cdsWD.FieldDefs.Add('PI',ftLargeInt);
  cdsWD.FieldDefs.Add('Art',ftInteger);
  cdsWD.FieldDefs.Add('WdWer',ftInteger);
  cdsWD.FieldDefs.Add('WdGrp',ftInteger);
  cdsWD.FieldDefs.Add('WdDat',ftInteger);
  cdsWD.FieldDefs.Add('TerminDat',ftInteger);
  cdsWD.FieldDefs.Add('TerminZeit',ftInteger);
  cdsWD.IndexDefs.Add('IDX','PI',[]);
  cdsWD.IndexFieldNames := 'PI';
  cdsWD.CreateDataSet;
  cdsWD.Open;
  //cdsWD.FieldByName('PI').Visible := false;

  cdsPruef.Close;
  cdsPruef.FieldDefs.Clear;
  cdsPruef.IndexDefs.Clear;
  cdsPruef.FieldDefs.Add('Select',ftInteger);
  cdsPruef.FieldDefs.Add('ID',ftAutoInc);
  cdsPruef.FieldDefs.Add('RecNo',ftInteger);
  cdsPruef.FieldDefs.Add('PI',ftString,10);
  cdsPruef.FieldDefs.Add('Dateiname',ftString,30);
  cdsPruef.FieldDefs.Add('PiDat',ftInteger);
  cdsPruef.FieldDefs.Add('PiLfd',ftInteger);
  cdsPruef.FieldDefs.Add('ULfd',ftInteger);
  cdsPruef.FieldDefs.Add('PbDat',ftInteger);
  cdsPruef.FieldDefs.Add('PbLfd',ftInteger);
  cdsPruef.FieldDefs.Add('PbKorrNr',ftInteger);
  cdsPruef.FieldDefs.Add('PB_Nr',ftString,12);
  cdsPruef.FieldDefs.Add('PaNr',ftInteger);
  cdsPruef.FieldDefs.Add('Analyseart',ftInteger);
  cdsPruef.FieldDefs.Add('UnterschriftNr',ftInteger);
  cdsPruef.FieldDefs.Add('Status',ftInteger);
  cdsPruef.FieldDefs.Add('GesamtErgebnis',ftInteger);
  cdsPruef.FieldDefs.Add('Akkreditiert',ftInteger);
  cdsPruef.FieldDefs.Add('Unterauftrag',ftInteger);
  cdsPruef.FieldDefs.Add('UnterauftragWer',ftInteger);
  cdsPruef.FieldDefs.Add('Beginn_Wer',ftInteger);
  cdsPruef.FieldDefs.Add('Beginn_Dat',ftInteger);
  cdsPruef.FieldDefs.Add('Beginn_Zeit',ftInteger);
  cdsPruef.FieldDefs.Add('Ende_Wer',ftInteger);
  cdsPruef.FieldDefs.Add('Ende_Dat',ftInteger);
  cdsPruef.FieldDefs.Add('Ende_Zeit',ftInteger);
  cdsPruef.FieldDefs.Add('Beurteilung',ftBlob);
  cdsPruef.FieldDefs.Add('AbschlussDat',ftInteger);
  cdsPruef.FieldDefs.Add('ErfassKz',ftInteger);
  cdsPruef.FieldDefs.Add('KundenAuftrag',ftString,30);
  cdsPruef.FieldDefs.Add('VersDatum',ftInteger);
  cdsPruef.FieldDefs.Add('ErgebnisTextNrArr_01',ftInteger);
  cdsPruef.FieldDefs.Add('ErgebnisTextNrArr_02',ftInteger);
  cdsPruef.FieldDefs.Add('ErgebnisTextNrArr_03',ftInteger);
  cdsPruef.FieldDefs.Add('ErgebnisTextNrArr_04',ftInteger);
  cdsPruef.FieldDefs.Add('ErgebnisTextNrArr_05',ftInteger);
  cdsPruef.FieldDefs.Add('Historie',ftBlob);
  cdsPruef.FieldDefs.Add('PBGenehmigung_Genehmigt',ftInteger);
  cdsPruef.FieldDefs.Add('PBGenehmigung_Wer',ftInteger);
  cdsPruef.FieldDefs.Add('PBGenehmigung_Dat',ftInteger);
  cdsPruef.FieldDefs.Add('PBGenehmigung_zeit',ftInteger);
  cdsPruef.FieldDefs.Add('PiInLabor_Status',ftInteger);
  cdsPruef.FieldDefs.Add('PiInLabor_WerIn',ftInteger);
  cdsPruef.FieldDefs.Add('PiInLabor_DatIn',ftInteger);
  cdsPruef.FieldDefs.Add('PiInLabor_ZeitIn',ftInteger);
  cdsPruef.FieldDefs.Add('PiInLabor_WerAus',ftInteger);
  cdsPruef.FieldDefs.Add('PiInLabor_DatAus',ftInteger);
  cdsPruef.FieldDefs.Add('PiInLabor_ZeitAus',ftInteger);
  cdsPruef.FieldDefs.Add('StandardTextVerwenden',ftInteger);
  cdsPruef.FieldDefs.Add('POA',ftInteger);
  cdsPruef.FieldDefs.Add('Gruppe',ftInteger);
  cdsPruef.IndexDefs.Add('IDX','PI;ULfd;Dateiname;RecNo',[]);
  cdsPruef.IndexFieldNames := 'PI;ULfd;Dateiname;RecNo';
  cdsPruef.CreateDataSet;
  cdsPruef.Open;
//  cdsPruef.FieldByName('PI').Visible := false;

  cdsMesswert.Close;
  cdsMesswert.FieldDefs.Clear;
  cdsMesswert.IndexDefs.Clear;
  cdsMesswert.FieldDefs.Add('Dateiname',ftString,30);
  cdsMesswert.FieldDefs.Add('RecNo',ftInteger);
  cdsMesswert.FieldDefs.Add('PI',ftLargeInt);
  cdsMesswert.FieldDefs.Add('ULfd',ftInteger);
  cdsMesswert.FieldDefs.Add('Eingetragen',ftInteger);
  cdsMesswert.FieldDefs.Add('Ergebnis',ftInteger);
  cdsMesswert.FieldDefs.Add('FixListItem',ftInteger);
  cdsMesswert.FieldDefs.Add('VarListItem',ftInteger);
  cdsMesswert.FieldDefs.Add('WerListItem',ftInteger);
  cdsMesswert.FieldDefs.Add('Wert',ftFloat);
  cdsMesswert.FieldDefs.Add('EnAltMeth',ftInteger);
  cdsMesswert.IndexDefs.Add('IDX','PI;ULfd;Dateiname;RecNo',[]);
  cdsMesswert.IndexFieldNames := 'PI;ULfd;Dateiname;RecNo';
  cdsMesswert.CreateDataSet;
  cdsMesswert.Open;
  //cdsMesswert.FieldByName('PI').Visible := false;
  //cdsMesswert.FieldByName('ULfd').Visible := false;

  cdsBestGrenze.Close;
  cdsBestGrenze.FieldDefs.Clear;
  cdsBestGrenze.IndexDefs.Clear;
  cdsBestGrenze.FieldDefs.Add('RecNo',ftInteger);
  cdsBestGrenze.FieldDefs.Add('PI',ftLargeInt);
  cdsBestGrenze.FieldDefs.Add('ULfd',ftInteger);
  cdsBestGrenze.FieldDefs.Add('MaxWertGruen',ftFloat);
  cdsBestGrenze.FieldDefs.Add('MinWertGruen',ftFloat);
  cdsBestGrenze.FieldDefs.Add('MaxWertGelb',ftFloat);
  cdsBestGrenze.FieldDefs.Add('MinWertGelb',ftFloat);
  cdsBestGrenze.FieldDefs.Add('MaxWertNn',ftFloat);
  cdsBestGrenze.FieldDefs.Add('MaxWertNb',ftFloat);
  cdsBestGrenze.FieldDefs.Add('Einheit',ftString,20);
  cdsBestGrenze.FieldDefs.Add('dp',ftInteger);
  cdsBestGrenze.FieldDefs.Add('Eingetragen',ftInteger);
  cdsBestGrenze.IndexDefs.Add('IDX','PI;ULfd',[]);
  cdsBestGrenze.IndexFieldNames := 'PI;ULfd';
  cdsBestGrenze.CreateDataSet;
  cdsBestGrenze.Open;
  //cdsBestGrenze.FieldByName('PI').Visible := false;
  //cdsBestGrenze.FieldByName('ULfd').Visible := false;
end;

procedure TProbenTypData.DataModuleDestroy(Sender: TObject);
begin
  fInfoListe.Free;
end;

function TProbenTypData.ExtractDatumAusPI(aPI : Int64): TDateTime;
var
  s : string;
begin
  s := IntToStr(aPI);
  s := Format('%s.%s.%s',[Copy(s,5,2),Copy(s,3,2),Copy(s,1,2)]);
  result := StrToDate(s);
end;

function TProbenTypData.ExtractLfdNrAusPI(aPI: int64): Integer;
var
  s : string;
begin
  s := IntToStr(aPI);
  result := StrToInt64(Copy(s,7,Length(s)));
end;

procedure TProbenTypData.FuelleBestGrenze(aPruef: PruefType; aPI: int64; aULfd: Integer);
var
  I : Integer;
begin
  for I := 1 to Length(aPruef.BestGrenzen) do
  begin
    cdsBestGrenze.Insert;
    cdsBestGrenze['RecNo'] := i;
    cdsBestGrenze['PI'] := aPI;
    cdsBestGrenze['ULfd'] := aULfd;
    cdsBestGrenze['MaxWertGruen'] := aPruef.BestGrenzen[i].MaxWertGruen;
    cdsBestGrenze['MinWertGruen'] := aPruef.BestGrenzen[i].MinWertGruen;
    cdsBestGrenze['MaxWertGelb'] := aPruef.BestGrenzen[i].MaxWertGelb;
    cdsBestGrenze['MinWertGelb'] := aPruef.BestGrenzen[i].MinWertGelb;
    cdsBestGrenze['MaxWertNn'] := aPruef.BestGrenzen[i].MaxWertNn;
    cdsBestGrenze['MaxWertNb'] := aPruef.BestGrenzen[i].MaxWertNb;
    cdsBestGrenze['Einheit'] := Strip(aPruef.BestGrenzen[i].Einheit);
    cdsBestGrenze['dp'] := aPruef.BestGrenzen[i].dp;
    cdsBestGrenze['Eingetragen'] := aPruef.BestGrenzen[i].Eingetragen;
    cdsBestGrenze.Post;
  end;
end;

procedure TProbenTypData.FuelleMesswert(aPruef: PruefType; aPI: Int64; aRecNo: Integer; const aDatei: string);
var
  I: Integer;
begin
  for I := 1 to Length(aPruef.Messwert) do
  begin
    cdsMesswert.Insert;
    cdsMesswert['Dateiname']:= aDatei;
    cdsMesswert['RecNo']:= aRecNo;
    cdsMesswert['Ulfd']:= aPruef.ULfd;
    cdsMesswert['PI']:= aPi;
    cdsMesswert['Eingetragen']:= aPruef.Messwert[i].Eingetragen;
    cdsMesswert['Ergebnis']:= aPruef.Messwert[i].Ergebnis;
    cdsMesswert['FixListItem']:= aPruef.Messwert[i].FixListItem;
    cdsMesswert['VarListItem']:= aPruef.Messwert[i].VarListItem;
    cdsMesswert['WerListItem']:= aPruef.Messwert[i].WerListItem;
    cdsMesswert['Wert']:= aPruef.Messwert[i].Wert;
    cdsMesswert['EnAltMeth']:= aPruef.Messwert[i].EnAltMeth;
    cdsMesswert.Post;
  end;
end;

procedure TProbenTypData.FuelleNU(aProbe: ProbenType; aPI: Int64);
var
  I: Integer;
begin
  for I := 1 to Length(aProbe.NachuntersuchTab) do
  begin
    cdsNU.Insert;
    cdsNU['RecNo'] := i;
    cdsNU['PI'] := aPI;
    cdsNU['NachAm'] := aProbe.NachuntersuchTab[i].NachAm;
    cdsNU['TerminDat'] := aProbe.NachuntersuchTab[i].TerminDat;
    cdsNU['TerminZeit'] := aProbe.NachuntersuchTab[i].TerminZeit;
    cdsNU['NachWer'] := aProbe.NachuntersuchTab[i].NachWer;
    cdsNU['NachPer'] := aProbe.NachuntersuchTab[i].NachPer;
    cdsNU.Post;
  end;
end;

procedure TProbenTypData.FuelleProbe(aProbe: ProbenType; aPI: Int64; aRecNo: Integer; const aDatei:string);
var
  mTextListe : TStringlist;
  mGruppe: integer;
  mCmpPI64: int64;
begin
  mTextListe := TStringlist.Create;
  try
    mGruppe := cdsProbe.FieldByname('Gruppe').AsInteger;
    TryStrToInt64(cdsProbe.FieldByname('PI').AsString, mCmpPI64);
    if (mCmpPI64 <> aPI)
    then Inc(mGruppe);

    cdsProbe.Insert;
    cdsProbe['Gruppe'] := mGruppe;
    cdsProbe['Datei'] := aDatei;
    cdsProbe['RecNo'] := aRecNo;
    cdsProbe['PI'] := aPI;
    cdsProbe['PIDat'] := aProbe.PIDat;
    cdsProbe['PILfd'] := aProbe.PILfd;
    cdsProbe['KundenNummer0'] := aProbe.KundenNummer0;
    cdsProbe['KundenNummer1'] := aProbe.KundenNummer1;
    cdsProbe['KundenNummer2'] := aProbe.KundenNummer2;
    cdsProbe['KopieNr'] := aProbe.KopieNr;
    cdsProbe['StrukturKey'] := Strip(aProbe.StrukturKey);
    cdsProbe['Abgeschlossen'] :=  aProbe.Abgeschlossen;
    cdsProbe['Gesamtergebnis'] := aProbe.Gesamtergebnis;
    cdsProbe['VorlaeufigKz'] := aProbe.VorlaeufigKz;
    cdsProbe['PVDat'] := aProbe.PVDat;
    cdsProbe['PVLfd'] := aProbe.PVLfd;
    cdsProbe['WDDruckStufe'] := aProbe.WDDruckStufe;
    cdsProbe['PBSprache'] := aProbe.PBSprache;
    cdsProbe['ErfassKz'] := aProbe.ErfassKz;
    cdsProbe['ProbenEingang'] := aProbe.ProbenEingang;
    cdsProbe['VerfallDat'] := aProbe.VerfallDat;
    cdsProbe['EingangPer'] := aProbe.EingangPer;
    cdsProbe['Verpackung'] := aProbe.Verpackung;
    cdsProbe['Anzahl'] := Strip(aProbe.Anzahl);
    cdsProbe['Temperatur'] := Strip(aProbe.Temperatur);
    cdsProbe['Sicherung'] := aProbe.Sicherung;
    cdsProbe['Sichtpruefung'] := Strip(aProbe.Sichtpruefung);
    mTextListe.Clear;
    GetStlFromBuffer(aProbe.Infos,Sizeof(aProbe.Infos),mTextListe);
    cdsProbe['Infos'] := mTextListe.Text;
    cdsProbe['Produkt'] := Strip(aProbe.Produkt);
    cdsProbe['Charge1'] := Strip(aProbe.Charge1);
    cdsProbe['Charge2'] := Strip(aProbe.Charge2);
    cdsProbe['Charge3'] := Strip(aProbe.Charge3);
    cdsProbe['Probenentnahme'] := Strip(aProbe.Probenentnahme);
    cdsProbe['TerminDat'] := DatumStri(aProbe.TerminDat);
    cdsProbe['TerminZeit'] := aProbe.TerminZeit;
    cdsProbe['IntFirma'] := Strip(aProbe.IntFirma);
    cdsProbe['IntLandKz'] := Strip(aProbe.IntLandKz);
    cdsProbe['LagerraumKz'] := aProbe.LagerraumKz;
    cdsProbe['HerkunftslandKz'] := Strip(aProbe.HerkunftslandKz);
    cdsProbe['IntKopierGrund']:= Strip(aProbe.IntKopierGrund);
    mTextListe.Clear;
    GetStlFromBuffer(aProbe.PaBemerkung,Sizeof(aProbe.PaBemerkung),mTextListe);
    cdsProbe['PaBemerkung'] := mTextListe.Text;
    cdsProbe['Siegelnummer'] := Strip(aProbe.Siegelnummer);
    cdsProbe['ProbLagerZeit'] := aProbe.ProbLagerZeit;
    mTextListe.Clear;
    GetStlFromBuffer(aProbe.Historie,Sizeof(aProbe.Historie),mTextListe);
    cdsProbe['Historie'] := mTextListe.Text;
    cdsProbe['DruckKz'] := aProbe.DruckKz;
    cdsProbe['SPBVers'] := aProbe.SPBVers;
    cdsProbe['SPB_PAs'] := Strip(aProbe.SPB_PAs);
    cdsProbe['SPB_Dat'] := aProbe.SPB_Dat;
    mTextListe.Clear;
    GetStlFromBuffer(aProbe.SPB_Beurteilung,Sizeof(aProbe.SPB_Beurteilung),mTextListe);
    cdsProbe['SPB_Beurteilung'] := mTextListe.Text;
    cdsProbe['OnHold'] := aProbe.OnHold;
    cdsProbe['Nachmuster'] := aProbe.Nachmuster;
    cdsProbe['VersenderLandKz'] := Strip(aProbe.VersenderLandKz);
    cdsProbe['PBSpracheEx'] := aProbe.PBSpracheEx;
    cdsProbe.Post;
  finally
    mTextListe.Free;
  end;
end;

procedure TProbenTypData.FuellePruef(aPruef: PruefType; aPI: Int64; aRecNo: integer; const aDatei:string);
var
  mTextListe : TStringlist;
  mGruppe: integer;
  mCmpPI64: int64;
begin
  mTextListe := TStringlist.Create;
  try
    mGruppe := cdsPruef.FieldByname('Gruppe').AsInteger;
    TryStrToInt64(cdsPruef.FieldByname('PI').AsString, mCmpPI64);
    if (mCmpPI64 <> aPI)
    then Inc(mGruppe);

    cdsPruef.Insert;
    cdsPruef['Gruppe'] := mGruppe;
    cdsPruef['PI'] := aPI;
    cdsPruef['RecNo'] := aRecNo;
    cdsPruef['Dateiname'] := aDatei;
    cdsPruef['PiDat'] := aPruef.PiDat;
    cdsPruef['PiLfd'] := aPruef.PiLfd;
    cdsPruef['ULfd'] := aPruef.ULfd;
    cdsPruef['PbDat'] := aPruef.PiDat;
    cdsPruef['PbLfd'] :=  aPruef.PbLfd;
    cdsPruef['PB_Nr'] :=  TPruefSatz.StaticGetPB(aPruef);;
    cdsPruef['PbKorrNr'] :=  aPruef.PbKorrNr;
    cdsPruef['PaNr'] :=  aPruef.PaNr;
    cdsPruef['Analyseart'] :=  aPruef.Analyseart;
    cdsPruef['UnterschriftNr'] :=  aPruef.UnterschriftNr;
    cdsPruef['Status'] :=  aPruef.Status;
    cdsPruef['GesamtErgebnis'] :=  aPruef.GesamtErgebnis;
    cdsPruef['Akkreditiert'] :=  aPruef.Akkreditiert;
    cdsPruef['Unterauftrag'] :=  aPruef.Unterauftrag;
    cdsPruef['UnterauftragWer'] :=  aPruef.UnterauftragWer;
    cdsPruef['Beginn_Wer'] :=  aPruef.Beginn.Wer;
    cdsPruef['Beginn_Dat'] :=  aPruef.Beginn.Dat;
    cdsPruef['Beginn_Zeit'] :=  aPruef.Beginn.Zeit;
    cdsPruef['Ende_Wer'] :=  aPruef.Ende.Wer;
    cdsPruef['Ende_Dat'] :=  aPruef.Ende.Dat;
    cdsPruef['Ende_Zeit'] :=  aPruef.Ende.Zeit;
    cdsPruef['Beurteilung'] := Strip(aPruef.Beurteilung);
    cdsPruef['AbschlussDat'] :=  aPruef.AbschlussDat ;
    cdsPruef['ErfassKz'] :=  aPruef.ErfassKz;
    cdsPruef['KundenAuftrag'] :=  Strip(aPruef.KundenAuftrag);
    cdsPruef['VersDatum'] :=  aPruef.VersDatum;
    cdsPruef['ErgebnisTextNrArr_01'] :=  aPruef.ErgebnisTextNrArr[1];
    cdsPruef['ErgebnisTextNrArr_02'] :=  aPruef.ErgebnisTextNrArr[2];
    cdsPruef['ErgebnisTextNrArr_03'] :=  aPruef.ErgebnisTextNrArr[3];
    cdsPruef['ErgebnisTextNrArr_04'] :=  aPruef.ErgebnisTextNrArr[4];
    cdsPruef['ErgebnisTextNrArr_05'] :=  aPruef.ErgebnisTextNrArr[5];
    mTextListe.Clear;
    GetStlFromBuffer(aPruef.Historie,Sizeof(aPruef.Historie),mTextListe);
    cdsPruef['Historie'] := mTextListe.Text;
    cdsPruef['PBGenehmigung_Genehmigt'] := aPruef.PBGenehmigung.Genehmigt;
    cdsPruef['PBGenehmigung_Wer'] :=  aPruef.PBGenehmigung.Wer;
    cdsPruef['PBGenehmigung_Dat'] :=  aPruef.PBGenehmigung.Dat;
    cdsPruef['PBGenehmigung_zeit'] := aPruef.PBGenehmigung.Zeit;
    cdsPruef['PiInLabor_Status'] :=  aPruef.PiInLabor.Status;
    cdsPruef['PiInLabor_WerIn'] :=  aPruef.PiInLabor.WerIn;
    cdsPruef['PiInLabor_DatIn'] :=  aPruef.PiInLabor.DatIn;
    cdsPruef['PiInLabor_ZeitIn'] :=  aPruef.PiInLabor.ZeitIn;
    cdsPruef['PiInLabor_WerAus'] :=  aPruef.PiInLabor.WerAus;
    cdsPruef['PiInLabor_DatAus'] :=  aPruef.PiInLabor.DatAus;
    cdsPruef['PiInLabor_ZeitAus'] :=  aPruef.PiInLabor.ZeitAus;
    cdsPruef['StandardTextVerwenden'] :=  aPruef.StandardTextVerwenden;
    cdsPruef['POA'] :=  aPruef.POA;
    cdsPruef.Post;
  finally
    mTextListe.Free;
  end;
end;

procedure TProbenTypData.FuellePruefauftrag(aProbe : ProbenType; aPI : Integer; mMonatJahr : Integer);
var
  I,mRecNo, mPruefSatzNr : Integer;
  mPruef: PruefType;
begin
  mRecNo := 1;
  for I := 1 to Length(aProbe.PruefAuftrag) do
  begin
    if aProbe.PruefAuftrag[i].Art > 0 then
    begin
      cdsProbePruefauftrag.Insert;
      cdsProbePruefauftrag['RecNo'] := mRecNo;
      Inc(mRecNo);
      cdsProbePruefauftrag['PI'] := aPI;
      cdsProbePruefauftrag['Art'] := aProbe.PruefAuftrag[i].Art;
      cdsProbePruefauftrag['PaNr'] := aProbe.PruefAuftrag[i].PaNr;
      cdsProbePruefauftrag['PBDat'] := aProbe.PruefAuftrag[i].PaNr;
      cdsProbePruefauftrag['PBLfd'] := aProbe.PruefAuftrag[i].PBLfd;
      cdsProbePruefauftrag['ULfd'] := aProbe.PruefAuftrag[i].ULfd;
      cdsProbePruefauftrag['PseudoULfd'] := i;
      cdsProbePruefauftrag['Status'] := aProbe.PruefAuftrag[i].Status;
      cdsProbePruefauftrag['PruefErgebnis'] := aProbe.PruefAuftrag[i].PruefErgebnis;
      cdsProbePruefauftrag['Abgesendet'] := aProbe.PruefAuftrag[i].Abgesendet;
      cdsProbePruefauftrag['FibuAusgegeben_'] := aProbe.PruefAuftrag[i].FibuAusgegeben_;
      cdsProbePruefauftrag['FuerKunde'] := aProbe.PruefAuftrag[i].FuerKunde;
      cdsProbePruefauftrag['NachuntersuchNr'] := aProbe.PruefAuftrag[i].NachuntersuchNr;
      cdsProbePruefauftrag['WennDannTabNr'] := aProbe.PruefAuftrag[i].WennDannTabNr;
      cdsProbePruefauftrag['TerminDat'] := DatumStri(aProbe.PruefAuftrag[i].TerminDat);
      cdsProbePruefauftrag['TerminZeit'] := aProbe.PruefAuftrag[i].TerminZeit;
      cdsProbePruefauftrag['TempSnr'] := aProbe.PruefAuftrag[i].TempSnr;
      cdsProbePruefauftrag['ABSent'] := aProbe.PruefAuftrag[i].ABSent;
      cdsProbePruefauftrag['StatusLabor'] := aProbe.PruefAuftrag[i].StatusLabor;
      cdsProbePruefauftrag['Genehmigt'] := aProbe.PruefAuftrag[i].Genehmigt;
      cdsProbePruefauftrag['ZusatzPB4KundNr'] := aProbe.PruefAuftrag[i].ZusatzPB4KundNr;
      cdsProbePruefauftrag['POA'] := aProbe.PruefAuftrag[i].POA;
      cdsProbePruefauftrag.Post;
      mPruefSatzNr := PruefVZ.ReadStr(GetPruefKey(aProbe.PiDat,aProbe.PiLfd,i));
      if mPruefSatzNr <= 0 then
      begin
        OpenArchiv(mMonatJahr);
        mPruefSatzNr := ArPruefVZ.ReadStr(GetPruefKey(aProbe.PiDat,aProbe.PiLfd,i));
        if mPruefSatzNr <= 0 then
        begin
          fInfoListe.Add(Format('PI: %d --- Prüfauftrag %d -- Prüfsatz nicht gefunden!',[aPI,i]));
          exit;
        end
        else
          ReadDatenSatz(fArPruef,mPruefSatzNr,mPruef);
      end
      else
        ReadDatenSatz(fPruef,mPruefSatzNr,mPruef);

      { TODO : FuellePruef -> aDatei }
      FuellePruef(mPruef, aPI, mPruefSatzNr,'?');
      { TODO : FuelleMesswert -> aDatei }
      FuelleMesswert(mPruef,
                     aPI,
                     mPruefSatzNr,
                     '?');
      FuelleBestGrenze(mPruef, aPI,i);
    end;
  end;
end;

procedure TProbenTypData.FuelleWD(aProbe : ProbenType; aPI : Integer);
var
  I: Integer;
begin
  for I := 1 to Length(aProbe.WennDannTab) do
  begin
    cdsWD.Insert;
    cdsWD['RecNo'] := i;
    cdsWD['PI'] := aPI;
    cdsWD['Art'] := aProbe.WennDannTab[i].Art;
    cdsWD['WdWer'] := aProbe.WennDannTab[i].WdWer;
    cdsWD['WdGrp'] := aProbe.WennDannTab[i].WdGrp;
    cdsWD['WdDat'] := aProbe.WennDannTab[i].WdDat;
    cdsWD['TerminDat'] := aProbe.WennDannTab[i].TerminDat;
    cdsWD['TerminZeit'] := aProbe.WennDannTab[i].TerminZeit;
    cdsWD.Post;
  end;
end;

procedure TProbenTypData.Lade(aPI: Int64);
var
  sn, mj, i, mRecNo : integer;
  st : string;
  mProbe : ProbenType;
begin
  if aPI < 0 then
    exit;
  mRecNo := 1;
  fInfoListe.Clear;
  cdsProbe.DisableControls;
  cdsProbePruefauftrag.DisableControls;
  cdsNU.DisableControls;
  cdsWD.DisableControls;
  cdsPruef.DisableControls;
  cdsMesswert.DisableControls;
  cdsBestGrenze.DisableControls;
  try
    cdsProbe.First;
    if cdsProbe.Locate('PI',aPI,[]) then
      exit;
    st := IntToStr(aPI);
    sn:= ProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
    if sn>0 then
    begin
      LoadProbe(sn,mProbe);
    end
    else
    begin
      mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
      for i := 0 to 11 do
      begin
        if ArchivExists(mj-i) then
        begin
          OpenArchiv(mj-i);
          sn:=ArProbPiVz.ReadStr(st);
          if sn>0 then
          begin
            LoadArProbe(sn,mProbe);
            break;
          end;
        end;
      end;
    end;

    if sn > 0 then
    begin
      FuelleProbe(mProbe,aPI, mRecNo, '?');
      FuellePruefauftrag(mProbe,aPI, mj);
      FuelleNU(mProbe,aPI);
      FuelleWD(mProbe,aPI);
      Inc(mRecNo);
    end;
  finally
    cdsProbe.EnableControls;
    cdsProbePruefauftrag.EnableControls;
    cdsNU.EnableControls;
    cdsWD.EnableControls;
    cdsPruef.EnableControls;
    cdsMesswert.EnableControls;
    cdsBestGrenze.EnableControls;
  end;
end;

function TProbenTypData.MakePI(aDatum : TDateTime; aLfdNr : Integer): Integer;
var
  s : string;
begin
  s := FormatDateTime('yymmdd',aDatum) + Format('%.*d',[4,aLfdNr]);
  result := StrToInt(s);
end;

end.

