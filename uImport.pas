unit uImport;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uException;

type
  IImport = interface(IInterface)
    procedure DoImport; stdcall;
  end;

  TImport = class abstract(TInterfacedObject)
  end;


implementation




end.
