unit uBasisAutoAction;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TAutoAction = ( Ungueltig, Pruefbericht );

  TAutoActionPara = class(TObject)
  private
    fPI: Int64;
    fULfd: Integer;
  public
    property PI: Int64 read fPI write fPI;
    property ULfd: Integer read fULfd write fULfd;
  end;

  IAutoAction = interface(IInterface)
    procedure Execute(aPara: TAutoActionPara); stdcall;
  end;

  TBasisAutoAction = class(TInterfacedObject, IAutoAction)
  public
    procedure Execute(aPara: TAutoActionPara); virtual; stdcall; abstract;
  end;


implementation



end.
