unit uFixParaPreis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uPreis;


type
  IFixParaPreis = interface(IPreis)
    function GetListNr: Integer; stdcall;
    procedure SetListNr(Value: Integer); stdcall;
    function Copy: IFixParaPreis; stdcall;
    function GetPreis2: Double; stdcall;
    procedure SetPreis2(Value: Double); stdcall;
    property ListNr: Integer read GetListNr write SetListNr;
    property Preis2: Double read GetPreis2 write SetPreis2;
  end;

  TFixParaPreis = class(TPreis, IFixParaPreis)
  private
    fListNr: Integer;
    fPreis2: Double;
  public
    constructor Create; reintroduce;
    function Copy: IFixParaPreis; stdcall;
    function GetListNr: Integer; stdcall;
    procedure SetListNr(Value: Integer); stdcall;
    function GetPreis2: Double; stdcall;
    procedure SetPreis2(Value: Double); stdcall;
    property ListNr: Integer read GetListNr write SetListNr;
    property Preis2: Double read GetPreis2 write SetPreis2;
  end;

  TFixParaPreisListe = class(TList<IFixParaPreis>)
  type
    TSortByListNr = class(TComparer<IFixParaPreis>)
    public
      function Compare(const aFixParaPreis1, aFixParaPreis2: IFixParaPreis): Integer; override;
    end;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TFixParaPreis ***************************************************************************************************************************************************************************************************************************************************
}
constructor TFixParaPreis.Create;
begin
  inherited Create(TPreisKategorie01.pkago01Fix, TPreisKategorie02.pkago02VkPreis);
end;

function TFixParaPreis.Copy: IFixParaPreis;
begin
  result := TFixParaPreis.Create;
  result.ListNr := ListNr;
  result.LadisSatzNr := LadisSatzNr;
  result.Bezeichnung := Bezeichnung;
  result.Key := Key;
  result.Kategorie02 := Kategorie02;
  result.Kategorie01 := Kategorie01;
  result.Preis := Preis;
  result.Preis2 := Preis2;
end;

function TFixParaPreis.GetListNr: Integer;
begin
  result := fListNr;
end;

function TFixParaPreis.GetPreis2: Double;
begin
  result := fPreis2;
end;

procedure TFixParaPreis.SetListNr(Value: Integer);
begin
  fListNr := Value;
end;

procedure TFixParaPreis.SetPreis2(Value: Double);
begin
  fPreis2 := Value;
end;

function TFixParaPreisListe.TSortByListNr.Compare(const aFixParaPreis1, aFixParaPreis2: IFixParaPreis): Integer;
begin
  result := aFixParaPreis1.ListNr - aFixParaPreis2.ListNr;
  if(result = 0)then
    result := aFixParaPreis1.LadisSatzNr - aFixParaPreis2.LadisSatzNr;
end;




end.
