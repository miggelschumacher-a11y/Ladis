unit uDocuwarePara;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen, Druck1, uStringlistEx, uDocuwareTyp;

type
  TDocuwarePara = class(TInterfacedObject)
  private
    fAnalysenListe: TStringlistEx;
    fAnalysenListeWD: TStringlistEx;
    fDocuwareTyp: TDocuwareTyp;
    fDrucker: TDru;
    fKundeNr: Integer;
    fLadisFaktu: FaktuType;
    fLadisProbe: Probentype;
    fPaNotizen: TStringlistEx;
    fPaNr: string;
    fPI_Liste: TStringlistEx;
    fProbenBez: string;
    fSachbearbeiter: string;
    fSummary: TStringlistEx;
    procedure AddAnalyse(aListe: TStringlistEx; aAnalyseNr: integer); overload;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    procedure AddBemerkung(const aPI: string; aBemerkung: TStrings);
    function AddPI(const aPI: string): Integer;
    procedure AddProbenEingangDatum(const aDatum: string);
    procedure AddProdukt(const aProdukt: string);
    procedure AddPruefauftrag(aAnalyseNr: integer); overload;
    procedure AddPruefauftragWD(aAnalyseNr: integer); overload;
    procedure AddSummaryEintrag(const aSummaryEintrag: string);
    function Copy: TDocuwarePara;
    property AnalysenListe: TStringlistEx read fAnalysenListe write fAnalysenListe;
    property AnalysenListeWD: TStringlistEx read fAnalysenListeWD write fAnalysenListeWD;
    property DocuwareTyp: TDocuwareTyp read fDocuwareTyp write fDocuwareTyp;
    property Drucker: TDru read fDrucker write fDrucker;
    property KundeNr: Integer read fKundeNr write fKundeNr;
    property LadisFaktu: FaktuType read fLadisFaktu write fLadisFaktu;
    property LadisProbe: Probentype read fLadisProbe write fLadisProbe;
    property PaNotizen: TStringlistEx read fPaNotizen write fPaNotizen;
    property PaNr: string read fPaNr write fPaNr;
    property PI_Liste: TStringlistEx read fPI_Liste write fPI_Liste;
    property ProbenBez: string read fProbenBez write fProbenBez;
    property Sachbearbeiter: string read fSachbearbeiter write fSachbearbeiter;
    property Summary: TStringlistEx read fSummary write fSummary;
  end;


implementation

uses
  Math, Sonstig;

{
************************************************************************************************************************************************************************************************************************************************** TDocuwarePara ***************************************************************************************************************************************************************************************************************************************************
}
constructor TDocuwarePara.Create;
begin
  inherited Create;
  fAnalysenListe := TStringlistEx.Create;
  fAnalysenListe.Sorted := true;
  fAnalysenListe.Duplicates := TDuplicates.dupIgnore;

  fAnalysenListeWD := TStringlistEx.Create;
  fAnalysenListeWD.Sorted := true;
  fAnalysenListeWD.Duplicates := TDuplicates.dupIgnore;

  fPaNotizen := TStringlistEx.Create;
  fAnalysenListe.Sorted := true;
  fAnalysenListe.Duplicates := TDuplicates.dupIgnore;

  fSummary := TStringlistEx.Create;
  fSummary.Sorted := true;
  fSummary.Duplicates := TDuplicates.dupIgnore;

  fPI_Liste := TStringlistEx.Create;
  fPI_Liste.Sorted := true;
  fPI_Liste.Duplicates := TDuplicates.dupIgnore;
end;

destructor TDocuwarePara.Destroy;
begin
  fAnalysenListe.Free;
  fAnalysenListeWD.Free;
  fPaNotizen.Free;
  fPI_Liste.Free;
  fSummary.Free;
  inherited Destroy;
end;

procedure TDocuwarePara.AddAnalyse(aListe: TStringlistEx; aAnalyseNr: integer);
var
  mIndex, mAnzahl : Integer;
  mKeyStr: string;
  mAnalyseNrStr: string;
  mAnalysenEintrag : TStringlistEx;
begin
  mAnzahl := 0;
  mAnalyseNrStr := IntToStr(aAnalyseNr);
  mKeyStr := mAnalyseNrStr;
  mIndex := aListe.IndexOf(mKeyStr);
  if (mIndex = -1) then
  begin
    // Speicher-Freigabe erfolgt beim Aufruf des Destructors von "aListe"
    mAnalysenEintrag := TStringlistEx.Create;
    mAnalysenEintrag.Values['Analyse'] := mAnalyseNrStr;
    aListe.AddObject(mKeyStr, mAnalysenEintrag);
  end
  else
  begin
    mAnalysenEintrag := TStringlistEx(aListe.Objects[mIndex]);
    mAnzahl := ValI(mAnalysenEintrag.Values['Anzahl']);
  end;

  mAnalysenEintrag.Values['Anzahl'] := IntToStr(mAnzahl + 1);
end;

procedure TDocuwarePara.AddBemerkung(const aPI: string; aBemerkung: TStrings);
var
  mIndex : Integer;
  mBemerkung : TStringlistEx;
begin
  mIndex := PI_Liste.IndexOf(aPI);
  if (mIndex < 0)  then
  begin
    mIndex := AddPI(aPI);
    mBemerkung := TStringlistEx.Create;
  end;

  mBemerkung := TStringlistEx(PI_Liste.Objects[mIndex]);
  mBemerkung.AddStrings(aBemerkung);
end;

function TDocuwarePara.AddPI(const aPI: string): Integer;
begin
  result := fPI_Liste.IndexOf(aPI);

  if (result = -1) then
  begin
    // Speicher-Freigabe des Objects erfolgt beim Aufruf des Destructors von "fPI_Liste"
    result := fPI_Liste.AddObject(aPI, TStringlistEx.Create);
  end;
end;

procedure TDocuwarePara.AddProbenEingangDatum(const aDatum: string);
begin
end;

procedure TDocuwarePara.AddProdukt(const aProdukt: string);
begin
end;

procedure TDocuwarePara.AddPruefauftrag(aAnalyseNr: integer);
begin
  AddAnalyse(fAnalysenListe,aAnalyseNr);
end;

procedure TDocuwarePara.AddPruefauftragWD(aAnalyseNr: integer);
begin
  AddAnalyse(fAnalysenListeWD,aAnalyseNr);
end;

procedure TDocuwarePara.AddSummaryEintrag(const aSummaryEintrag: string);
begin
  fSummary.Add(aSummaryEintrag);
end;

function TDocuwarePara.Copy: TDocuwarePara;
var
  mDest : TDocuwarePara;
  i, j : integer;
begin
   mDest := TDocuwarePara.Create;

   mDest.DocuwareTyp := DocuwareTyp;
   mDest.PaNr := PaNr;

   for i := 0 to PI_Liste.Count-1 do
     mDest.PI_Liste.AddObject(PI_Liste[i],PI_Liste.Objects[i]);

   for i := 0 to AnalysenListe.Count-1 do
     mDest.AddPruefAuftrag(ValI(AnalysenListe[i]));

   for i := 0 to AnalysenListeWD.Count-1 do
     mDest.AddPruefAuftragWD(ValI(AnalysenListeWD[i]));

   for i := 0 to Summary.Count-1 do
     mDest.AddSummaryEintrag(Summary[i]);

   mDest.PaNotizen.Assign(PaNotizen);

   result := mDest;
end;



end.
