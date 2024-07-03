unit uBarcode;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasislist;

type
  TBarcodeDruckTyp = ( Etikett);

  TBarcode = class(TInterfacedObject)
  private
    fDruckTyp: TBarcodeDruckTyp;
    fID: Integer;
    fName: string;
    fPcName: string;
  public
    function Copy: TBarcode;
    property DruckTyp: TBarcodeDruckTyp read fDruckTyp write fDruckTyp;
    property ID: Integer read fID write fID;
    property Name: string read fName write fName;
    property PcName: string read fPcName write fPcName;
  end;

  TBarcodeList = class(TBasisList<TBarcode>)
  end;


implementation

{
***************************************************************************************************************************************************************************************************************************************************** TBarcode *****************************************************************************************************************************************************************************************************************************************************
}
function TBarcode.Copy: TBarcode;
begin
  result := TBarcode.Create;
  result.ID := ID;
  result.PcName := PcName;
  result.Name := Name;
  result.DruckTyp := DruckTyp;
end;



end.
