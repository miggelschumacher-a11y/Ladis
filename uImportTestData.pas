unit uImportTestData;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uException, uProbe, uAnalyse;

type
  TImportTestData = class(TObject)
  private
    fMaxAnzahlAnalysePerPI: Integer;
    fMaxAnzahlPIproTag: Integer;
    fMaxDatum: TDatetime;
    fMinDatum: TDatetime;
    fDateiname: string;
    fAnalysenListe: TAnalysenListe;
    fErzeugtAm: TDatetime;
  protected
    procedure AddPI(const aPI: string); virtual; abstract;
    procedure DoAnalyse(aAnalyseNr, aULfdNr: Integer); virtual;
    procedure DoBeforeCreateTestData; virtual;
    procedure AddAnalyse(aAnalyseNr, aULfdNr: Integer); virtual; abstract;
    procedure AddErgebniss(aWert: Double); virtual; abstract;
    procedure DoAfterCreateTestData; virtual; abstract;
  public
    constructor Create(AMaxDatum, AMinDatum: TDatetime; AMaxAnzahlPIproTag, AMaxAnzahlAnalysePerPI: Integer; const aDateiname: string; aErzeugtAm: TDatetime);
    destructor Destroy; override;
    procedure DoPI(const aPI: string); virtual;
    procedure DoErzeugeTestData; stdcall;
    property MaxAnzahlAnalysePerPI: Integer read fMaxAnzahlAnalysePerPI write fMaxAnzahlAnalysePerPI;
    property MaxAnzahlPIproTag: Integer read fMaxAnzahlPIproTag write fMaxAnzahlPIproTag;
    property MaxDatum: TDatetime read fMaxDatum write fMaxDatum;
    property MinDatum: TDatetime read fMinDatum write fMinDatum;
    property Dateiname: string read fDateiname write fDateiname;
    property ErzeugtAm: TDatetime read fErzeugtAm write fErzeugtAm;
  end;


implementation

uses System.DateUtils;

{
************************************************************************************************************************************************************************************************************************************************* TImportTestData **************************************************************************************************************************************************************************************************************************************************
}
constructor TImportTestData.Create(AMaxDatum, AMinDatum: TDatetime; AMaxAnzahlPIproTag, AMaxAnzahlAnalysePerPI: Integer; const aDateiname: string; aErzeugtAm: TDatetime);
begin
  inherited Create;
  fMaxAnzahlAnalysePerPI := AMaxAnzahlAnalysePerPI;
  fMaxAnzahlPIproTag := AMaxAnzahlPIproTag;
  fMaxDatum := AMaxDatum;
  fMinDatum := AMinDatum;
  fDateiname := ADateiname;
  fErzeugtAm := AErzeugtAm;
  fAnalysenListe := TAnalysenListe.Create();
  fAnalysenListe.FuelleAusLadis();
  fAnalysenListe.Sort;
end;

destructor TImportTestData.Destroy;
begin
  FreeAndNil(fAnalysenListe);
  inherited Destroy;
end;

procedure TImportTestData.DoAnalyse(aAnalyseNr, aULfdNr: Integer);
var
  I: Integer;
begin
  AddAnalyse(aAnalyseNr, aULfdNr);
  for I := 1 to 5
    // Ergebnis-Wert
    // Beispiel: 4,5641 ; 0,1452 ; 2,8981
  do AddErgebniss(Random(50000) / 10000);
end;

procedure TImportTestData.DoBeforeCreateTestData;
begin
  if(fAnalysenListe.count <= 0)
  then raise ELadisException.Create('TImportTestData.DoErzeugeTestData -> Analysen-Liste isrt leer!');

  if(MaxDatum < MinDatum)
  then raise ELadisException.Create('TImport.CreateImportTestData -> MaxDatum < MinDatum');
end;

procedure TImportTestData.DoErzeugeTestData;
var
  mAktuellesDatum: TDateTime;
  mPI_LfdNr: Integer;
begin
  Randomize;
  DoBeforeCreateTestData();
  mAktuellesDatum := MinDatum;
  while (System.DateUtils.CompareDate(mAktuellesDatum,MaxDatum) <= 0)
  do begin
     mPI_LfdNr := 1;
     while (mPI_LfdNr <= MaxAnzahlPIproTag)
     do begin
       DoPI(Tprobe.StaticDateToPI(mAktuellesDatum,mPI_LfdNr));
       Inc(mPI_LfdNr);
     end;//while
     mAktuellesDatum := System.DateUtils.IncDay(mAktuellesDatum);
  end;//while
  DoAfterCreateTestData();
end;

procedure TImportTestData.DoPI(const aPI: string);
var
  I: Integer;
  mVerwendeteAnalysen: TAnalysenListe;
  mAnalyse: TAnalyse;
  mCmpAnalyse: TAnalyse;
begin
  mVerwendeteAnalysen:= TAnalysenListe.Create;
  try
    AddPI(aPI);
    i := 1;
    while (i < MaxAnzahlAnalysePerPI)
    do begin
      repeat
        mAnalyse := fAnalysenListe[Random(fAnalysenListe.count-1)];
        mCmpAnalyse := mVerwendeteAnalysen.FindByAnalyseNr(mAnalyse.LadisAnalyse.Nummer,
                                                          true // ist sortiert
                                                          );
        if(not Assigned(mCmpAnalyse))
        then break;
      until false;

      mVerwendeteAnalysen.Add(mAnalyse);
      DoAnalyse(mAnalyse.LadisAnalyse.Nummer, i);
      Inc(i);
    end;//while
  finally
    mVerwendeteAnalysen.free;
  end;
end;



end.
