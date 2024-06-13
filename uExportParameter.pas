unit uExportParameter;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisList,
  uProbenAnalyse ;

type
  IExportParameter = interface(IProbenAnalyse)
    function GetBezeichnungD: string; stdcall;
    function GetEinheit: string; stdcall;
    function GetHochzahl: string; stdcall;
    function GetMaxWertGelbV: string; stdcall;
    function GetMaxWertGruenV: string; stdcall;
    function GetMaxWertNbV: string; stdcall;
    function GetMaxWertNnV: string; stdcall;
    function GetMethode: string; stdcall;
    function GetSpec: string; stdcall;
    function GetWert: string; stdcall;
    procedure SetBezeichnungD(const Value: string); stdcall;
    procedure SetEinheit(const Value: string); stdcall;
    procedure SetHochzahl(const Value: string); stdcall;
    procedure SetMaxWertGelbV(const Value: string); stdcall;
    procedure SetMaxWertGruenV(const Value: string); stdcall;
    procedure SetMaxWertNbV(const Value: string); stdcall;
    procedure SetMaxWertNnV(const Value: string); stdcall;
    procedure SetMethode(const Value: string); stdcall;
    procedure SetSpec(const Value: string); stdcall;
    procedure SetWert(const Value: string); stdcall;
    function GetDescription: string; stdcall;
    function GetIdStr: string; stdcall;
    procedure SetDescription(const Value: string); stdcall;
    procedure SetIdStr(const Value: string); stdcall;
    function GetAnalysisDescripton: string; stdcall;
    function GetAnalysisEnd: string; stdcall;
    function GetAnalysisStart: string; stdcall;
    function GetClientOrder: string; stdcall;
    function GetPbDatum: string; stdcall;
    function GetPbNummer: string; stdcall;
    procedure SetAnalysisDescripton(const Value: string); stdcall;
    procedure SetAnalysisEnd(const Value: string); stdcall;
    procedure SetAnalysisStart(const Value: string); stdcall;
    procedure SetClientOrder(const Value: string); stdcall;
    procedure SetPbDatum(Value: string); stdcall;
    procedure SetPbNummer(Value: string); stdcall;
    function GetParameterName: string; stdcall;
    function GetParameterNo: string; stdcall;
    procedure SetParameterName(const Value: string); stdcall;
    procedure SetParameterNo(const Value: string); stdcall;
    function GetGesamtErgebnis: Integer; stdcall;
    procedure SetGesamtErgebnis(Value: Integer); stdcall;
    function GetProdukt: string; stdcall;
    procedure SetProdukt(const Value: string); stdcall;
    function GetLotNumber: string; stdcall;
    procedure SetLotNumber(const Value: string); stdcall;
    function GetAnzahl: string; stdcall;
    procedure SetAnzahl(const Value: string); stdcall;
    function GetPOA_Referenz: Integer; stdcall;
    procedure SetPOA_Referenz(Value: Integer); stdcall;
    property BezeichnungD: string read GetBezeichnungD write SetBezeichnungD;
    property Einheit: string read GetEinheit write SetEinheit;
    property Hochzahl: string read GetHochzahl write SetHochzahl;
    property MaxWertGelbV: string read GetMaxWertGelbV write SetMaxWertGelbV;
    property MaxWertGruenV: string read GetMaxWertGruenV write SetMaxWertGruenV;
    property MaxWertNbV: string read GetMaxWertNbV write SetMaxWertNbV;
    property MaxWertNnV: string read GetMaxWertNnV write SetMaxWertNnV;
    property Methode: string read GetMethode write SetMethode;
    property Spec: string read GetSpec write SetSpec;
    property Wert: string read GetWert write SetWert;
    property Description: string read GetDescription write SetDescription;
    property IdStr: string read GetIdStr write SetIdStr;
    property AnalysisDescripton: string read GetAnalysisDescripton write SetAnalysisDescripton;
    property AnalysisEnd: string read GetAnalysisEnd write SetAnalysisEnd;
    property AnalysisStart: string read GetAnalysisStart write SetAnalysisStart;
    property ClientOrder: string read GetClientOrder write SetClientOrder;
    property PbDatum: string read GetPbDatum write SetPbDatum;
    property PbNummer: string read GetPbNummer write SetPbNummer;
    property ParameterName: string read GetParameterName write SetParameterName;
    property ParameterNo: string read GetParameterNo write SetParameterNo;
    property GesamtErgebnis: Integer read GetGesamtErgebnis write SetGesamtErgebnis;
    property Produkt: string read GetProdukt write SetProdukt;
    property LotNumber: string read GetLotNumber write SetLotNumber;
    property Anzahl: string read GetAnzahl write SetAnzahl;
    property POA_Referenz: Integer read GetPOA_Referenz write SetPOA_Referenz;
  end;

  TExportParameter = class(TProbenAnalyse, IExportParameter)
  private
    fBezeichnungD: string;
    fEinheit: string;
    fHochzahl: string;
    fMaxWertGelbV: string;
    fMaxWertGruenV: string;
    fMaxWertNbV: string;
    fMaxWertNnV: string;
    fMethode: string;
    fSpec: string;
    fWert: string;
    fDescription: string;
    fIdStr: string;
    fAnalysisDescripton: string;
    fAnalysisEnd: string;
    fAnalysisStart: string;
    fClientOrder: string;
    fPbDatum: string;
    fPbNummer: string;
    fParameterName: string;
    fParameterNo: string;
    fKundeNr: string;
    fGesamtErgebnis: Integer;
    fProdukt: string;
    fLotNumber: string;
    fAnzahl: string;
    fPOA_Referenz: Integer;
    function GetBezeichnungD: string; stdcall;
    function GetEinheit: string; stdcall;
    function GetHochzahl: string; stdcall;
    function GetMaxWertGelbV: string; stdcall;
    function GetMaxWertGruenV: string; stdcall;
    function GetMaxWertNbV: string; stdcall;
    function GetMaxWertNnV: string; stdcall;
    function GetMethode: string; stdcall;
    function GetSpec: string; stdcall;
    function GetWert: string; stdcall;
    function GetDescription: string; stdcall;
    function GetIdStr: string; stdcall;
    function GetAnalysisDescripton: string; stdcall;
    function GetAnalysisEnd: string; stdcall;
    function GetAnalysisStart: string; stdcall;
    function GetClientOrder: string; stdcall;
    function GetPbDatum: string; stdcall;
    function GetPbNummer: string; stdcall;
    procedure SetAnalysisDescripton(const Value: string); stdcall;
    procedure SetAnalysisEnd(const Value: string); stdcall;
    procedure SetAnalysisStart(const Value: string); stdcall;
    procedure SetClientOrder(const Value: string); stdcall;
    procedure SetPbDatum(Value: string); stdcall;
    procedure SetPbNummer(Value: string); stdcall;
    function GetParameterName: string; stdcall;
    function GetParameterNo: string; stdcall;
    procedure SetParameterName(const Value: string); stdcall;
    procedure SetParameterNo(const Value: string); stdcall;
    procedure SetBezeichnungD(const Value: string); stdcall;
    procedure SetDescription(const Value: string); stdcall;
    function GetKundeNr: string; stdcall;
    function GetGesamtErgebnis: Integer; stdcall;
    procedure SetGesamtErgebnis(Value: Integer); stdcall;
    procedure SetKundeNr(const Value: string); stdcall;
    function GetProdukt: string; stdcall;
    procedure SetProdukt(const Value: string); stdcall;
    function GetLotNumber: string; stdcall;
    procedure SetLotNumber(const Value: string); stdcall;
    function GetAnzahl: string; stdcall;
    procedure SetAnzahl(const Value: string); stdcall;
    function GetPOA_Referenz: Integer; stdcall;
    procedure SetPOA_Referenz(Value: Integer); stdcall;
  protected
    procedure SetEinheit(const Value: string); stdcall;
    procedure SetHochzahl(const Value: string); stdcall;
    procedure SetMaxWertGelbV(const Value: string); stdcall;
    procedure SetMaxWertGruenV(const Value: string); stdcall;
    procedure SetMaxWertNbV(const Value: string); stdcall;
    procedure SetMaxWertNnV(const Value: string); stdcall;
    procedure SetMethode(const Value: string); stdcall;
    procedure SetSpec(const Value: string); stdcall;
    procedure SetWert(const Value: string); stdcall;
    procedure SetIdStr(const Value: string); stdcall;
  public
    property BezeichnungD: string read GetBezeichnungD write SetBezeichnungD;
    property Einheit: string read GetEinheit write SetEinheit;
    property Hochzahl: string read GetHochzahl write SetHochzahl;
    property MaxWertGelbV: string read GetMaxWertGelbV write SetMaxWertGelbV;
    property MaxWertGruenV: string read GetMaxWertGruenV write SetMaxWertGruenV;
    property MaxWertNbV: string read GetMaxWertNbV write SetMaxWertNbV;
    property MaxWertNnV: string read GetMaxWertNnV write SetMaxWertNnV;
    property Methode: string read GetMethode write SetMethode;
    property Spec: string read GetSpec write SetSpec;
    property Wert: string read GetWert write SetWert;
    property Description: string read GetDescription write SetDescription;
    property IdStr: string read GetIdStr write SetIdStr;
    property AnalysisDescripton: string read GetAnalysisDescripton write SetAnalysisDescripton;
    property AnalysisEnd: string read GetAnalysisEnd write SetAnalysisEnd;
    property AnalysisStart: string read GetAnalysisStart write SetAnalysisStart;
    property ClientOrder: string read GetClientOrder write SetClientOrder;
    property PbDatum: string read GetPbDatum write SetPbDatum;
    property PbNummer: string read GetPbNummer write SetPbNummer;
    property ParameterName: string read GetParameterName write SetParameterName;
    property ParameterNo: string read GetParameterNo write SetParameterNo;
    property KundeNr: string read GetKundeNr write SetKundeNr;
    property GesamtErgebnis: Integer read GetGesamtErgebnis write SetGesamtErgebnis;
    property Produkt: string read GetProdukt write SetProdukt;
    property LotNumber: string read GetLotNumber write SetLotNumber;
    property Anzahl: string read GetAnzahl write SetAnzahl;
    property POA_Referenz: Integer read GetPOA_Referenz write SetPOA_Referenz;
  end;

  IExportParaList = interface(IInterface)
  end;

  TExportParameterList = class(TProbenAnalysenListe)
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TExportParameter *************************************************************************************************************************************************************************************************************************************************
}
function TExportParameter.GetAnalysisDescripton: string;
begin
  result := fAnalysisDescripton;
end;

function TExportParameter.GetAnalysisEnd: string;
begin
  result := fAnalysisEnd;
end;

function TExportParameter.GetAnalysisStart: string;
begin
  result := fAnalysisStart;
end;

function TExportParameter.GetAnzahl: string;
begin
  result := fAnzahl;
end;

function TExportParameter.GetBezeichnungD: string;
begin
  result := fBezeichnungD;
end;

function TExportParameter.GetClientOrder: string;
begin
  result := fClientOrder;
end;

function TExportParameter.GetDescription: string;
begin
  result := fDescription;
end;

function TExportParameter.GetEinheit: string;
begin
  result := fEinheit;
end;

function TExportParameter.GetGesamtErgebnis: Integer;
begin
  result := fGesamtErgebnis;
end;

function TExportParameter.GetHochzahl: string;
begin
  result := fHochzahl;
end;

function TExportParameter.GetIdStr: string;
begin
  result := fIdStr;
end;

function TExportParameter.GetKundeNr: string;
begin
  result := fKundeNr;
end;

function TExportParameter.GetLotNumber: string;
begin
  result := fLotNumber;
end;

function TExportParameter.GetMaxWertGelbV: string;
begin
  result := fMaxWertGelbV;
end;

function TExportParameter.GetMaxWertGruenV: string;
begin
  result := fMaxWertGruenV;
end;

function TExportParameter.GetMaxWertNbV: string;
begin
  result := fMaxWertNbV;
end;

function TExportParameter.GetMaxWertNnV: string;
begin
  result := fMaxWertNnV;
end;

function TExportParameter.GetMethode: string;
begin
  result := fMethode;
end;

function TExportParameter.GetParameterName: string;
begin
  result := fParameterName;
end;

function TExportParameter.GetParameterNo: string;
begin
  result := fParameterNo;
end;

function TExportParameter.GetPbDatum: string;
begin
  result := fPbDatum;
end;

function TExportParameter.GetPbNummer: string;
begin
  result := fPbNummer;
end;

function TExportParameter.GetPOA_Referenz: Integer;
begin
  result := fPOA_Referenz;
end;

function TExportParameter.GetProdukt: string;
begin
  result := fProdukt;
end;

function TExportParameter.GetSpec: string;
begin
  result := fSpec;
end;

function TExportParameter.GetWert: string;
begin
  result := fWert;
end;

procedure TExportParameter.SetAnalysisDescripton(const Value: string);
begin
  fAnalysisDescripton := Value;
end;

procedure TExportParameter.SetAnalysisEnd(const Value: string);
begin
   fAnalysisEnd := Value;
end;

procedure TExportParameter.SetAnalysisStart(const Value: string);
begin
  fAnalysisStart := Value;
end;

procedure TExportParameter.SetAnzahl(const Value: string);
begin
  fAnzahl := Value;
end;

procedure TExportParameter.SetBezeichnungD(const Value: string);
begin
  fBezeichnungD:= Value;
end;

procedure TExportParameter.SetClientOrder(const Value: string);
begin
  fClientOrder := Value;
end;

procedure TExportParameter.SetDescription(const Value: string);
begin
  fDescription := Value;
end;

procedure TExportParameter.SetEinheit(const Value: string);
begin
  fEinheit := Value;
end;

procedure TExportParameter.SetGesamtErgebnis(Value: Integer);
begin
  fGesamtErgebnis := Value;
end;

procedure TExportParameter.SetHochzahl(const Value: string);
begin
  fHochzahl := Value;
end;

procedure TExportParameter.SetIdStr(const Value: string);
begin
  fIdStr := Value;
end;

procedure TExportParameter.SetKundeNr(const Value: string);
begin
  fKundeNr := Value;
end;

procedure TExportParameter.SetLotNumber(const Value: string);
begin
  fLotNumber := Value;
end;

procedure TExportParameter.SetMaxWertGelbV(const Value: string);
begin
  fMaxWertGelbV := Value;
end;

procedure TExportParameter.SetMaxWertGruenV(const Value: string);
begin
  fMaxWertGruenV := Value;
end;

procedure TExportParameter.SetMaxWertNbV(const Value: string);
begin
  fMaxWertNbV := Value;
end;

procedure TExportParameter.SetMaxWertNnV(const Value: string);
begin
  fMaxWertNnV := Value;
end;

procedure TExportParameter.SetMethode(const Value: string);
begin
  fMethode := Value;
end;

procedure TExportParameter.SetParameterName(const Value: string);
begin
  fParameterName := Value;
end;

procedure TExportParameter.SetParameterNo(const Value: string);
begin
  fParameterNo := Value;
end;

procedure TExportParameter.SetPbDatum(Value: string);
begin
  fPbDatum := Value;
end;

procedure TExportParameter.SetPbNummer(Value: string);
begin
  fPbNummer := Value;
end;

procedure TExportParameter.SetPOA_Referenz(Value: Integer);
begin
  fPOA_Referenz := Value;
end;

procedure TExportParameter.SetProdukt(const Value: string);
begin
  fProdukt := Value;
end;

procedure TExportParameter.SetSpec(const Value: string);
begin
  fSpec := Value;
end;

procedure TExportParameter.SetWert(const Value: string);
begin
  fWert := Value;
end;



end.
