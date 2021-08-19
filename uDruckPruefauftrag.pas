unit uDruckPruefauftrag;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, frxClass, frxExportPDF, Data.DB, Datasnap.DBClient, frxDBSet, frxPreview,
  uStringlistEx, gtPDFPrinter, gtPDFClasses, gtCstPDFDoc, gtExPDFDoc, gtExProPDFDoc, gtPDFDoc;

type
  TDruckPruefauftrag = class(TForm)
    ExportPDF: TfrxPDFExport;
    Report: TfrxReport;
    repKopfData: TfrxDBDataset;
    repAnalyseData: TfrxDBDataset;
    dsKopf: TClientDataSet;
    dsAnalyse: TClientDataSet;
    dsKopfPruefauftragNr: TIntegerField;
    dsKopfAuftraggeber01: TStringField;
    dsKopfAuftraggeber02: TStringField;
    dsKopfAuftraggeber03: TStringField;
    dsKopfAuftraggeber04: TStringField;
    dsKopfAuftraggeber05: TStringField;
    dsKopfAuftraggeber06: TStringField;
    dsKopfKundeNr: TIntegerField;
    dsKopfSachbearbeiter: TStringField;
    dsKopfKundeAuftragNr: TStringField;
    dsAnalyseLfdNr: TIntegerField;
    dsAnalysePI: TStringField;
    dsAnalyseProbenbez01: TStringField;
    dsAnalyseProbenbez02: TStringField;
    dsAnalyseProbenbez03: TStringField;
    dsAnalyseAnalyseNr: TIntegerField;
    dsAnalyseAnalyseBez: TStringField;
    dsAnalyseID: TAutoIncField;
    dsKopfID: TAutoIncField;
    srcKopf: TDataSource;
    srcDetail: TDataSource;
    dsAnalyseRefKopf: TIntegerField;
    dsAnalyseULfdnr: TIntegerField;
    dsKopfPruefauftragNrCalc: TStringField;
    frxPreview1: TfrxPreview;
    dsWD: TClientDataSet;
    srcWD: TDataSource;
    repWD_Data: TfrxDBDataset;
    dsWDID: TAutoIncField;
    dsWDRefKopf: TIntegerField;
    dsWDAnalyseNr: TIntegerField;
    dsWDAnalseBez: TStringField;
    udsSummenData: TfrxUserDataSet;
    procedure udsSummenDataGetValue(const VarName: string; var Value: Variant);
    procedure FormDestroy(Sender: TObject);
  private
    { Private-Deklarationen }
    fProbe: ProbenType;
    fFaSatz : FaktuType;
    fSummen : TStringlistEx;
    procedure AddAnalyseSumme(const aAnalyseBez : string);
  public
    { Public-Deklarationen }
    constructor Create(aProbe: ProbenType; aFaSatz : FaktuType);reintroduce;
    procedure Drucken;
    class procedure StaticDruckePruefauftrag(aProbe: ProbenType; aFaSatz : FaktuType);static;
  end;



implementation

uses
  Calls,Sonstig, Math;

{$R *.dfm}

constructor TDruckPruefauftrag.Create(aProbe: ProbenType; aFaSatz : FaktuType);
begin
  inherited Create(Application);
  fSummen := TStringlistEx.Create;
  fSummen.Sorted := true;
  fSummen.Duplicates := TDuplicates.dupIgnore;
  ExportPDF.Report := Report;
  fProbe := aProbe;
  fFaSatz := aFASatz;
end;

procedure TDruckPruefauftrag.AddAnalyseSumme(const aAnalyseBez : string);
var
  mIndex : Integer;
  mAnzahl: Integer;
  mAnalyeSum : TStringlist;
  s : String;
begin
  // Speicher-Freigabe erfolgt beim Aufruf des Destrucotrs von fSummen
  s := Trim(aAnalyseBez);
  mAnalyeSum := TStringlist.Create;
  mIndex := fSummen.IndexOf(s);
  if (mIndex = -1) then
  begin
    mAnalyeSum.Values['Anzahl'] := '1';
    fSummen.AddObject(s, mAnalyeSum);
  end
  else
  begin
    mAnalyeSum := TStringlistEx(fSummen.Objects[mIndex]);
    mAnzahl := Math.Max(1, ValI(mAnalyeSum.Values['Anzahl']));
    Inc(mAnzahl);
    mAnalyeSum.Values['Anzahl'] := IntToStr(mAnzahl);
  end;
end;

procedure TDruckPruefauftrag.Drucken;
var
  i : integer;
  mAnsatz : AnalyseType;
begin
  dsKopf.EmptyDataSet;
  dsAnalyse.EmptyDataSet;
  dsWD.EmptyDataSet;

  dsKopf.Insert;
  dsKopf['PruefauftragNr'] := 123;
  dsKopf['Auftraggeber01'] := IntToStr(fProbe.KundenNummer0);
  dsKopf['Auftraggeber02'] := 'Auftraggeber02';
  dsKopf.Post;

  for I := 1 to Length(fProbe.PruefAuftrag) do
  begin
    GetAnalyseArt(fProbe.PruefAuftrag[i].Art,mAnsatz);
    if (fProbe.PruefAuftrag[i].Art > 0) then
    begin
      dsAnalyse.Insert;
      dsAnalyse['RefKopf'] := dsKopf.FieldByName('ID').Asinteger;
      dsAnalyse['PI'] := GetPiKey(fProbe.PIDat, fProbe.PILfd);
      dsAnalyse['Probenbez01'] := Strip(fProbe.Charge1);
      dsAnalyse['Probenbez02'] := Strip(fProbe.Charge1);
      dsAnalyse['Probenbez03'] := Strip(fProbe.Charge1);
      dsAnalyse['AnalyseNr'] := mAnsatz.Nummer;
      dsAnalyse['AnalyseBez'] := Strip(mAnsatz.Oberbegriff);
      dsAnalyse.Post;
      AddAnalyseSumme(mAnsatz.Oberbegriff);
    end;
  end;

  for I := 1 to Length(fProbe.WennDannTab) do
  begin
    GetAnalyseArt(fProbe.WennDannTab[i].Art,mAnsatz);
    if (fProbe.WennDannTab[i].Art > 0) then
    begin
      dsWD.Insert;
      dsWD['RefKopf'] := dsKopf.FieldByName('ID').Asinteger;
      dsWD['AnalyseNr'] := mAnsatz.Nummer;
      dsWD['AnalyseBez'] := Strip(mAnsatz.Oberbegriff);
      dsWD.Post;
      AddAnalyseSumme(mAnsatz.Oberbegriff);
    end;
  end;

  udsSummenData.Open;

//  Report.PrepareReport();
  Report.Export(ExportPDF);
  udsSummenData.Close;
end;

procedure TDruckPruefauftrag.FormDestroy(Sender: TObject);
begin
 fSummen.Free;
end;

class procedure TDruckPruefauftrag.StaticDruckePruefauftrag(aProbe: ProbenType; aFaSatz : FaktuType);
var
  mDruckPruefauftrag: TDruckPruefauftrag;
begin
  mDruckPruefauftrag := TDruckPruefauftrag.Create(aProbe,aFaSatz);
  try
    mDruckPruefauftrag.Drucken;
  finally
//    mDruckPruefauftrag.Free;
  end;
end;

procedure TDruckPruefauftrag.udsSummenDataGetValue(const VarName: string; var Value: Variant);
var
  I: Integer;
  mAnalyeSum : TStringlist;
begin
  value := '';
  for I := 0 to fSummen.Count-1 do
  begin
    mAnalyeSum := TStringlistEx(fSummen.Objects[i]);
    if (i < fSummen.Count-1) then
      value := value + Format('%s x %s, ',[mAnalyeSum.Values['Anzahl'], fSummen[i] ])
    else
      value := value + Format('%s x %s',[mAnalyeSum.Values['Anzahl'], fSummen[i] ]);
  end;
end;

end.
