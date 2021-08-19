unit uNevisDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
   Data.DB, Data.Win.ADODB, CsvReader, uParameterDB;

type
  TNevisParaSpalte = (nvpsNummer, nvpsBezeichnung);

  TNevisDB = class(TParameterDB)
  private
    fImportZeilen: TCsvReader;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    //1 Import Parameter-Nummern und die entsprechenden Ladis-Parameter
    procedure Import(const aDateiname: string; aKundeNr: Integer);
    class procedure ImportParameter(const aConnectionString, aDateiname: string; aKundeNr: Integer); static;
  end;


implementation

uses
  Sonstig;

{
***************************************************************************************************************************************************************************************************************************************************** TNevisDB *****************************************************************************************************************************************************************************************************************************************************
}
constructor TNevisDB.Create(const aConnectionString: string);
begin
  inherited Create(aConnectionString);
  fImportZeilen := TCsvReader.Create(nil);
end;

destructor TNevisDB.Destroy;
begin
  fImportZeilen.Free;
  inherited Destroy;
end;

//1 Import Parameter-Nummern und die entsprechenden Ladis-Parameter
procedure TNevisDB.Import(const aDateiname: string; aKundeNr: Integer);
var
  I: Integer;
  mNummer : integer;
  mBezeichnung: string;
begin
  Info.Clear;
  if not FileExists(aDateiname) then
  begin
    Info.Add(Format('Datei: "%s" existiert nicht!',[aDateiname]));
    exit;
  end;
  try
    fImportZeilen.CommaSeparator := ';';
    fImportZeilen.LoadFromFilename(aDateiname);
    for I := 1 to fImportZeilen.Linescount-1 do
    begin
      mBezeichnung := fImportZeilen.GetValue('Parameter',i);
      if(Trim(mBezeichnung) = '')then
        continue;

      mNummer := ValI(fImportZeilen.GetValue('NUMBER',i));
      SaveParameter( mBezeichnung, mNummer, aKundeNr);
    end;//for fImportZeilen.Count-1
  except
    on E : Exception do
    begin
      Info.Add('Fehler in "TNevisDB.ImportApisol"');
      Info.Add(E.Message);
    end;
  end;
end;

class procedure TNevisDB.ImportParameter(const aConnectionString, aDateiname: string; aKundeNr: Integer);
var
  mNevisDB : TNevisDB;
begin
  mNevisDB := TNevisDB.Create(aConnectionString);
  try
    mNevisDB.Import(aDateiname, aKundeNr);
  finally
    mNevisDB.Free;
  end;
end;


end.
