unit uBasePrinter;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Printers, WinSpool, Typen, uDruckJob;

type
  EPrinter = class(ELadisException)
  end;

  TBasePrinter = class(TInterfacedObject)
  private
    fPrinter: TPrinter;
    function GetPrintername(aPrinterIndex: Integer = -1): string; overload;
    function GetPrintername(aPrinter: TPrinter): string; overload;
  public
    procedure GetDruckJobListe(const aPrinterName: string; aDruckJobListe: TDruckJobListe); overload;
    procedure GetDruckJobListe(aDruckJobListe: TDruckJobListe); overload;
    procedure GetDruckJobListe(aPrinter: TPrinter; aDruckJobListe: TDruckJobListe); overload;
    property Printer: TPrinter read fPrinter write fPrinter;
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TBasePrinter ***************************************************************************************************************************************************************************************************************************************************
}
procedure TBasePrinter.GetDruckJobListe(const aPrinterName: string; aDruckJobListe: TDruckJobListe);
const
  cInfoLevel = 1;
  cFirstJob = 0;
  cLastJob = 1000;
var
  mJobs: array[cFirstJob..cLastJob] of TJobInfo1;
  mPrintername: string;
  mPrinterHandle, i: NativeUInt;
  mBytesNeeded, mNumJobs : Cardinal;
begin
  aDruckJobListe.Clear;
  // Wirft Exception, wenn kein Name ermittelt werden konnte.
  mPrintername := aPrintername;
  // Printername wurde gefunden
  if OpenPrinter(PChar(mPrinterName), mPrinterHandle, nil) then begin
    try
      if EnumJobs(mPrinterHandle, cFirstJob, cLastJob+1, cInfoLevel, @mJobs, SizeOf(mJobs), mBytesNeeded, mNumJobs) then begin
        if mNumJobs <= 0 then
          exit;

        for i := 0 to mNumJobs - 1 do
          aDruckJobListe.Add(TDruckJob.Create(mJobs[i]));
      end;
    finally
      ClosePrinter(mPrinterHandle);
    end;
  end;
end;

procedure TBasePrinter.GetDruckJobListe(aDruckJobListe: TDruckJobListe);
begin
  // Wirft Exception, wenn kein Name ermittelt werden konnte.
  GetDruckJobListe(GetPrintername(), aDruckJobListe);
end;

procedure TBasePrinter.GetDruckJobListe(aPrinter: TPrinter; aDruckJobListe: TDruckJobListe);
begin
  // Wirft Exception, wenn kein Name ermittelt werden konnte.
  GetDruckJobListe(GetPrintername(aPrinter), aDruckJobListe);
end;

function TBasePrinter.GetPrintername(aPrinterIndex: Integer = -1): string;
begin
  result := '';
  if (aPrinterIndex > -1) then
    result := Printer.Printers[aPrinterIndex]
  else if Assigned(Printer) then
    result := Printer.Printers[Printer.PrinterIndex]
  else
    raise EPrinter.Create('TBasePrinter.GetPrintername -> Printername konnte nicht ermittelt werden!');
end;

function TBasePrinter.GetPrintername(aPrinter: TPrinter): string;
begin
  result := '';
  if Assigned(aPrinter) then
    result := aPrinter.Printers[aPrinter.PrinterIndex]
  else
    raise EPrinter.Create('TBasePrinter.GetPrintername -> Printername konnte nicht ermittelt werden!');
end;


end.
