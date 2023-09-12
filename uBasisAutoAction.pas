unit uBasisAutoAction;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TAutoAction = ( Ungueltig, Pruefbericht );

  TAutoActionPara = class(TObject)
  private
    fPI: Integer;
    fULfd: Integer;
  public
    property PI: Integer read fPI write fPI;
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
