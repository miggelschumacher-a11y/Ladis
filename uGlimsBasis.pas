unit uGlimsBasis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uStringlistEx, System.Generics.Collections, uGlimsAnsprechPartner,
  uGlimsKunde;

type
  IGLimsImport = interface(IInterface)
    procedure Import; stdcall;
  end;

  TGlims = class(TInterfacedObject)
  private
    fInfo: Integer;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    property Info: Integer read fInfo write fInfo;
  end;


implementation

{
****************************************************************************************************************************************************************************************************************************************************** TGlims ******************************************************************************************************************************************************************************************************************************************************
}
constructor TGlims.Create;
begin
  inherited Create;
  fInfo := TStringlistEx.Create;
end;

destructor TGlims.Destroy;
begin
  fInfo.Free;
  inherited Destroy;
end;



end.
