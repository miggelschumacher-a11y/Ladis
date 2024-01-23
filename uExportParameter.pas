unit uExportParameter;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisList;

type
  IExportParameter = interface(IInterface)
    function GetBezeichnungD: string; stdcall;
    function GetEinheit: string; stdcall;
    function GetHochzahl: string; stdcall;
    function GetMaxWertGelbV: string; stdcall;
    function GetMaxWertGruenV: string; stdcall;
    function GetMaxWertNbV: string; stdcall;
    function GetMaxWertNnV: string; stdcall;
    function GetMeth: string; stdcall;
    function GetPara: string; stdcall;
    function GetSpec: string; stdcall;
    function GetWert: string; stdcall;
    procedure SetBezeichnungD(const Value: string); stdcall;
    procedure SetEinheit(const Value: string); stdcall;
    procedure SetHochzahl(const Value: string); stdcall;
    procedure SetMaxWertGelbV(const Value: string); stdcall;
    procedure SetMaxWertGruenV(const Value: string); stdcall;
    procedure SetMaxWertNbV(const Value: string); stdcall;
    procedure SetMaxWertNnV(const Value: string); stdcall;
    procedure SetMeth(const Value: string); stdcall;
    procedure SetPara(const Value: string); stdcall;
    procedure SetSpec(const Value: string); stdcall;
    procedure SetWert(const Value: string); stdcall;
    function GetDescription: string; stdcall;
    function GetIdStr: string; stdcall;
    procedure SetDescription(const Value: string); stdcall;
    procedure SetIdStr(const Value: string); stdcall;
    property BezeichnungD: string read GetBezeichnungD write SetBezeichnungD;
    property Einheit: string read GetEinheit write SetEinheit;
    property Hochzahl: string read GetHochzahl write SetHochzahl;
    property MaxWertGelbV: string read GetMaxWertGelbV write SetMaxWertGelbV;
    property MaxWertGruenV: string read GetMaxWertGruenV write SetMaxWertGruenV;
    property MaxWertNbV: string read GetMaxWertNbV write SetMaxWertNbV;
    property MaxWertNnV: string read GetMaxWertNnV write SetMaxWertNnV;
    property Meth: string read GetMeth write SetMeth;
    property Para: string read GetPara write SetPara;
    property Spec: string read GetSpec write SetSpec;
    property Wert: string read GetWert write SetWert;
    property Description: string read GetDescription write SetDescription;
    property IdStr: string read GetIdStr write SetIdStr;
  end;

  TExportParameter = class(TInterfacedObject, IExportParameter)
  private
    fBezeichnungD: string;
    fEinheit: string;
    fHochzahl: string;
    fMaxWertGelbV: string;
    fMaxWertGruenV: string;
    fMaxWertNbV: string;
    fMaxWertNnV: string;
    fMeth: string;
    fPara: string;
    fSpec: string;
    fWert: string;
    fDescription: string;
    fIdStr: string;
  protected
    function GetBezeichnungD: string; stdcall;
    function GetEinheit: string; stdcall;
    function GetHochzahl: string; stdcall;
    function GetMaxWertGelbV: string; stdcall;
    function GetMaxWertGruenV: string; stdcall;
    function GetMaxWertNbV: string; stdcall;
    function GetMaxWertNnV: string; stdcall;
    function GetMeth: string; stdcall;
    function GetPara: string; stdcall;
    function GetSpec: string; stdcall;
    function GetWert: string; stdcall;
    procedure SetBezeichnungD(const Value: string); stdcall;
    procedure SetEinheit(const Value: string); stdcall;
    procedure SetHochzahl(const Value: string); stdcall;
    procedure SetMaxWertGelbV(const Value: string); stdcall;
    procedure SetMaxWertGruenV(const Value: string); stdcall;
    procedure SetMaxWertNbV(const Value: string); stdcall;
    procedure SetMaxWertNnV(const Value: string); stdcall;
    procedure SetMeth(const Value: string); stdcall;
    procedure SetPara(const Value: string); stdcall;
    procedure SetSpec(const Value: string); stdcall;
    procedure SetWert(const Value: string); stdcall;
    function GetDescription: string; stdcall;
    function GetIdStr: string; stdcall;
    procedure SetDescription(const Value: string); stdcall;
    procedure SetIdStr(const Value: string); stdcall;
  public
    property BezeichnungD: string read GetBezeichnungD write SetBezeichnungD;
    property Einheit: string read GetEinheit write SetEinheit;
    property Hochzahl: string read GetHochzahl write SetHochzahl;
    property MaxWertGelbV: string read GetMaxWertGelbV write SetMaxWertGelbV;
    property MaxWertGruenV: string read GetMaxWertGruenV write SetMaxWertGruenV;
    property MaxWertNbV: string read GetMaxWertNbV write SetMaxWertNbV;
    property MaxWertNnV: string read GetMaxWertNnV write SetMaxWertNnV;
    property Meth: string read GetMeth write SetMeth;
    property Para: string read GetPara write SetPara;
    property Spec: string read GetSpec write SetSpec;
    property Wert: string read GetWert write SetWert;
    property Description: string read GetDescription write SetDescription;
    property IdStr: string read GetIdStr write SetIdStr;
  end;

  IExportParaList = interface(IInterface)
  end;

  TExportParameterList = class(TBasisList<IExportParameter>)
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TExportParameter *************************************************************************************************************************************************************************************************************************************************
}
function TExportParameter.GetBezeichnungD: string;
begin
  result := fBezeichnungD;
end;

function TExportParameter.GetDescription: string;
begin
  result := fDescription;
end;

function TExportParameter.GetEinheit: string;
begin
  result := fEinheit;
end;

function TExportParameter.GetHochzahl: string;
begin
  result := fHochzahl;
end;

function TExportParameter.GetIdStr: string;
begin
  result := fIdStr;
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

function TExportParameter.GetMeth: string;
begin
  result := fMeth;
end;

function TExportParameter.GetPara: string;
begin
  result := fPara;
end;

function TExportParameter.GetSpec: string;
begin
  result := fSpec;
end;

function TExportParameter.GetWert: string;
begin
  result := fWert;
end;

procedure TExportParameter.SetBezeichnungD(const Value: string);
begin
  fBezeichnungD:= Value;
end;

procedure TExportParameter.SetDescription(const Value: string);
begin
  fDescription := Value;
end;

procedure TExportParameter.SetEinheit(const Value: string);
begin
  fEinheit := Value;
end;

procedure TExportParameter.SetHochzahl(const Value: string);
begin
  fHochzahl := Value;
end;

procedure TExportParameter.SetIdStr(const Value: string);
begin
  fIdStr := Value;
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

procedure TExportParameter.SetMeth(const Value: string);
begin
  fMeth := Value;
end;

procedure TExportParameter.SetPara(const Value: string);
begin
  fPara := Value;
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
