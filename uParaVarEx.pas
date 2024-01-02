unit uParaVarEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen, uParameterEx;

type
  TParaVarEx = class(TInterfacedObject, IParameter)
  private
    fParaVar: ParaVarType;
    fSatzNr: Integer;
  public
    constructor Create; reintroduce;
    function GetDeaktiviert: Byte; stdcall;
    function GetNummer: Integer; stdcall;
    function GetrwFlag: Byte; stdcall;
    function GetTextD: string; stdcall;
    function GetTextE: string; stdcall;
    procedure SetDeaktiviert(Value: Byte); stdcall;
    procedure SetNummer(Value: Integer); stdcall;
    procedure SetrwFlag(Value: Byte); stdcall;
    procedure SetTextD(const Value: string); stdcall;
    procedure SetTextE(const Value: string); stdcall;
    function GetSatzNr: Integer; stdcall;
    procedure SetSatzNr(Value: Integer); stdcall;
    property Deaktiviert: Byte read GetDeaktiviert write SetDeaktiviert;
    property Nummer: Integer read GetNummer write SetNummer;
    property ParaVar: ParaVarType read fParaVar write fParaVar;
    property rwFlag: Byte read GetrwFlag write SetrwFlag;
    property TextD: string read GetTextD write SetTextD;
    property TextE: string read GetTextE write SetTextE;
    property SatzNr: Integer read GetSatzNr write SetSatzNr;
  end;

  TVarParaExListe = class(TParaListe)
  end;


implementation

uses Sonstig;

{
**************************************************************************************************************************************************************************************************************************************************** TParaVarEx ****************************************************************************************************************************************************************************************************************************************************
}
constructor TParaVarEx.Create;
begin
  FillChar(fParaVar,SizeOf(fParaVar),0);
end;

function TParaVarEx.GetDeaktiviert: Byte;
begin
  result := ParaVar.deaktiviert;
end;

function TParaVarEx.GetNummer: Integer;
begin
  result := ParaVar.Nummer;
end;

function TParaVarEx.GetrwFlag: Byte;
begin
  result := ParaVar.rwFlag;
end;

function TParaVarEx.GetSatzNr: Integer;
begin
  result := fSatzNr;
end;

function TParaVarEx.GetTextD: string;
begin
  result := Trim(ParaVar.TextD);
end;

function TParaVarEx.GetTextE: string;
begin
  result := Trim(ParaVar.TextE);
end;

procedure TParaVarEx.SetDeaktiviert(Value: Byte);
begin
  fParaVar.deaktiviert := Value;
end;

procedure TParaVarEx.SetNummer(Value: Integer);
begin
  fParaVar.Nummer := Value;
end;

procedure TParaVarEx.SetrwFlag(Value: Byte);
begin
  fParaVar.rwFlag := Value;
end;

procedure TParaVarEx.SetSatzNr(Value: Integer);
begin
  fSatzNr := Value;
end;

procedure TParaVarEx.SetTextD(const Value: string);
begin
  SetStr(Value,fParaVar.TextD,Sizeof(fParaVar.TextD));
end;

procedure TParaVarEx.SetTextE(const Value: string);
begin
  SetStr(Value,fParaVar.TextE,Sizeof(fParaVar.TextE));
end;



end.
