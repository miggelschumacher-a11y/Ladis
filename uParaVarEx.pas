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

  TParaVarExListe = class(TParaListe)
  public
    function FindAktive(aAktivierte: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindInaktive(aDeaktivierte: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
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
  result := ParaVar.TextD;
end;

function TParaVarEx.GetTextE: string;
begin
  result := ParaVar.TextE;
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

{
************************************************************************************************************************************************************************************************************************************************* TParaVarExListe **************************************************************************************************************************************************************************************************************************************************
}
function TParaVarExListe.FindAktive(aAktivierte: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mParaVarEx: TParaVarEx;
begin
  // Für die Suche nach aktiven Parametern muss die Eigenschaft Deaktiviert 0 sein
  // und das ist mit dem Erzeugen von mParaVarEx bereits getan.
  mParaVarEx := TParaVarEx.Create();
  try
    result := ExractStatusListe(mParaVarEx,aAktivierte,aSorted,aStartIndex);
  finally
    mParaVarEx.Free;
  end;
end;

function TParaVarExListe.FindInaktive(aDeaktivierte: TParaListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mParaVarEx: TParaVarEx;
begin
  mParaVarEx := TParaVarEx.Create();
  try
    // Für die Suche nach aktiven Parametern muss die Eigenschaft Deaktiviert auf 1 gesetzt werden.
    mParaVarEx.Deaktiviert := 1;
    result := ExractStatusListe(mParaVarEx,aDeaktivierte,aSorted,aStartIndex);
  finally
    mParaVarEx.Free;
  end;
end;



end.
