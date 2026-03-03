unit uWIP_PruefeDBgegenCVS;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, CsvReader, dWorkInProgress;

type
  TWIP_PruefeDBgegenCVS = class(TInterfacedObject)
  private
    fCsvReader: TCsvReader;
    fWorkInProgressData: TWorkInProgressData;
  public
    constructor Create(aWorkInProgressData: TWorkInProgressData);
    destructor Destroy; override;
    procedure Execute(const aDateinameCSV: string);
    /// Wird evtl. in Ableitungen überschrieben
    procedure DoFehler(const aText: string); virtual;
    property CsvReader: TCsvReader read fCsvReader write fCsvReader;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
  end;

implementation

uses Calls;
{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TWIP_PruefeDBgegenCVS *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWIP_PruefeDBgegenCVS.Create(aWorkInProgressData: TWorkInProgressData);
begin
  fCsvReader := TCsvReader.Create(nil);
end;

destructor TWIP_PruefeDBgegenCVS.Destroy;
begin
  FreeAndNil(fCsvReader);
end;

/// Wird evtl. in Ableitungen überschrieben
procedure TWIP_PruefeDBgegenCVS.DoFehler(const aText: string);
begin
  LadisMessage(aText);
end;

procedure TWIP_PruefeDBgegenCVS.Execute(const aDateinameCSV: string);
begin
  if not FileExists(aDateinameCSV)
  then begin
    DoFehler(Format('Konnte "%s" nicht finden!',[aDateinameCSV]));
    Exit;
  end;

  CsvReader.LoadFromFilename(aDateinameCSV);
//  CsvReader.
end;




end.
