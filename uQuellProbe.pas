unit uQuellProbe;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TQuellProbe = class(TObject)
  private
    fPI: string;
    function GetDatum: TDateTime;
    function GetJahr: Integer;
    function GetLfdNr: Integer;
    function GetMonat: Integer;
    function GetTag: Integer;
  public
    property Datum: TDateTime read GetDatum;
    //1 Jahr aus der PI-Nr
    property Jahr: Integer read GetJahr;
    //1 LfdNr aus der PI-Nr
    property LfdNr: Integer read GetLfdNr;
    //1 Monat aus der PI-Nr
    property Monat: Integer read GetMonat;
    property PI: string read fPI write fPI;
    //1 Tag aus der PI-Nr
    property Tag: Integer read GetTag;
  end;


implementation

uses
  Sonstig, uConvertDatum;

{
*************************************************************************************************************************************************************************************************************************************************** TQuellProbe ****************************************************************************************************************************************************************************************************************************************************
}
function TQuellProbe.GetDatum: TDateTime;
var
  mDatum : TDateTime;
begin
  try
    result := StrToDate(Format('%d.%d.%d', [Tag,Monat,Jahr]));
  except
    result := StrToDate(TConvertDatum.Static_GetMinDateTimeStr);
  end;
end;

function TQuellProbe.GetJahr: Integer;
begin
  result := 2000 + ValI(Copy(PI,1,2));
end;

function TQuellProbe.GetLfdNr: Integer;
begin
  result := ValI(Copy(PI,7,4));
end;

function TQuellProbe.GetMonat: Integer;
begin
  result := ValI(Copy(PI,3,2));
end;

function TQuellProbe.GetTag: Integer;
begin
  result := ValI(Copy(PI,5,2));
end;



end.
