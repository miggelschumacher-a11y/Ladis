unit uPreis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, typen, uException;

type
  EPreis = class(ELadisException)
  end;

  TPreisKategorie01 = ( pkago01Ohne, pkago01Analyse, pkago01Paket, pkago01Fix);
const
  cPreisKategorie01 : array[TPreisKategorie01] of string[10] = ('Ohne', 'Analyse', 'Paket', 'Fix-Para');

type
  TPreisKategorie02 = ( pkago02Ohne, pkago02VkPreis, pkago02PreisKat2, pkago02SonderPreis, pkago02PreisKat4);

  IPreis = interface(IInterface)
    function GetKategorie01: TPreisKategorie01; stdcall;
    function GetKategorie02: TPreisKategorie02; stdcall;
    function GetKey: string; stdcall;
    function GetPreis: Double; stdcall;
    procedure SetKategorie01(Value: TPreisKategorie01); stdcall;
    procedure SetKategorie02(Value: TPreisKategorie02); stdcall;
    procedure SetKey(const Value: string); stdcall;
    procedure SetPreis(Value: Double); stdcall;
    function GetKategorie01Text: string; stdcall;
    function GetBezeichnung: string; stdcall;
    procedure SetBezeichnung(const Value: string); stdcall;
    function Copy: IPreis; stdcall;
    function GetLadisSatzNr: Integer; stdcall;
    procedure SetLadisSatzNr(Value: Integer); stdcall;
    property Kategorie01: TPreisKategorie01 read GetKategorie01 write SetKategorie01;
    property Kategorie02: TPreisKategorie02 read GetKategorie02 write SetKategorie02;
    property Preis: Double read GetPreis write SetPreis;
    property Key: string read GetKey write SetKey;
    property Kategorie01Text: string read GetKategorie01Text;
    property Bezeichnung: string read GetBezeichnung write SetBezeichnung;
    property LadisSatzNr: Integer read GetLadisSatzNr write SetLadisSatzNr;
  end;

  TPreis = class(TInterfacedObject, IPreis)
  private
    fKategorie01: TPreisKategorie01;
    fKey: string;
    fPreis: Double;
    fBezeichnung: string;
    fKategorie02: TPreisKategorie02;
    fLadisSatzNr: Integer;
  public
    constructor Create(aKategorie01: TPreisKategorie01; aKategorie02: TPreisKategorie02); reintroduce;
    function GetKategorie01: TPreisKategorie01; stdcall;
    function GetKey: string; stdcall;
    function GetPreis: Double; stdcall;
    procedure SetKategorie01(Value: TPreisKategorie01); stdcall;
    procedure SetKey(const Value: string); stdcall;
    procedure SetPreis(Value: Double); stdcall;
    function GetKategorie01Text: string; stdcall;
    function GetBezeichnung: string; stdcall;
    function GetKategorie02: TPreisKategorie02; stdcall;
    procedure SetBezeichnung(const Value: string); stdcall;
    procedure SetKategorie02(Value: TPreisKategorie02); stdcall;
    function Copy: IPreis; virtual; stdcall;
    function GetLadisSatzNr: Integer; stdcall;
    procedure SetLadisSatzNr(Value: Integer); stdcall;
    property Kategorie01: TPreisKategorie01 read GetKategorie01 write SetKategorie01;
    property Key: string read GetKey write SetKey;
    property Preis: Double read GetPreis write SetPreis;
    property Kategorie01Text: string read GetKategorie01Text;
    property Bezeichnung: string read GetBezeichnung write SetBezeichnung;
    property Kategorie02: TPreisKategorie02 read GetKategorie02 write SetKategorie02;
    property LadisSatzNr: Integer read GetLadisSatzNr write SetLadisSatzNr;
  end;


implementation

{
****************************************************************************************************************************************************************************************************************************************************** TPreis ******************************************************************************************************************************************************************************************************************************************************
}
constructor TPreis.Create(aKategorie01: TPreisKategorie01; aKategorie02: TPreisKategorie02);
begin
  inherited Create;
  fKategorie01 := aKategorie01;
  fKategorie02 := aKategorie02;
end;

function TPreis.Copy: IPreis;
begin
  result := TPreis.Create(Kategorie01,Kategorie02);
  result.Key := Key;
  result.Bezeichnung := Bezeichnung;
  result.Preis := Preis;
  result.LadisSatzNr := LadisSatzNr;
end;

function TPreis.GetBezeichnung: string;
begin
  result := fBezeichnung;
end;

function TPreis.GetKategorie01: TPreisKategorie01;
begin
  result := fKategorie01;
end;

function TPreis.GetKategorie01Text: string;
begin
  case Kategorie01  of
    TPreisKategorie01.pkago01Analyse : result := 'Analyse';
    TPreisKategorie01.pkago01Paket : result := 'Paket';
    TPreisKategorie01.pkago01Fix : result := 'Fix';
    else
      result := '?'
  end;//case
end;

function TPreis.GetKategorie02: TPreisKategorie02;
begin
  result := fKategorie02;
end;

function TPreis.GetKey: string;
begin
  result := fKey;
end;

function TPreis.GetLadisSatzNr: Integer;
begin
  result := fLadisSatzNr;
end;

function TPreis.GetPreis: Double;
begin
  result := fPreis;
end;

procedure TPreis.SetBezeichnung(const Value: string);
begin
  fBezeichnung := Value;
end;

procedure TPreis.SetKategorie01(Value: TPreisKategorie01);
begin
  fKategorie01 := Value;
end;

procedure TPreis.SetKategorie02(Value: TPreisKategorie02);
begin
  fKategorie02 := Value;
end;

procedure TPreis.SetKey(const Value: string);
begin
  fKey := Value;
end;

procedure TPreis.SetLadisSatzNr(Value: Integer);
begin
  fLadisSatzNr := Value;
end;

procedure TPreis.SetPreis(Value: Double);
begin
  fPreis := Value;
end;




end.
