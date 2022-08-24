unit uMethode;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisList, Typen;

type
  TMethode = class(TInterfacedObject)
  private
    fNummer: Integer;
    fTextDEU: TStringList;
    fTextEn: TStringList;
    function GetTextInOneLineDEU: string;
    function GetTextInOneLineEN: string;
    function GetTextInOneLine(aText: TStringList): string;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    property Nummer: Integer read fNummer write fNummer;
    property TextDEU: TStringList read fTextDEU write fTextDEU;
    property TextEn: TStringList read fTextEn write fTextEn;
    property TextInOneLineDEU: string read GetTextInOneLineDEU;
    property TextInOneLineEN: string read GetTextInOneLineEN;
  end;

  TMethodenListe = class(TBasisList<TMethode>)
  end;


implementation

{
***************************************************************************************************************************************************************************************************************************************************** TMethode *****************************************************************************************************************************************************************************************************************************************************
}
constructor TMethode.Create;
begin
  inherited Create;
  fTextEN := TStringList.Create();
  fTextDEU := TStringList.Create();
end;

destructor TMethode.Destroy;
begin
  FreeAndNil(fTextDEU);
  FreeAndNil(fTextEN);
  inherited Destroy;
end;

procedure TMethode.Clear;
begin
  Nummer := 0;
  TextDeu.Clear;
  TextEN.Clear;
end;

function TMethode.GetTextInOneLine(aText: TStringList): string;
var
  I: Integer;
begin
  result := '';
  for I := 0 to aText.Count-1
  do result := result + aText[i] + ' ';
  result := Trim(result);
end;

function TMethode.GetTextInOneLineDEU: string;
begin
  result := GetTextInOneLine(TextDEU);
end;

function TMethode.GetTextInOneLineEN: string;
begin
  result := GetTextInOneLine(TextEN);
end;



end.
