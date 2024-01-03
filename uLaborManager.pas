unit uLaborManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  dLabor;

type
  ILabor = interface(IInterface)
    ['{E1D8EA84-D690-4C9B-97C6-EDDE1818AFFA}']
    procedure SetConnectionString(const aConnectionString: string); stdcall;
  end;

  TLaborManager = class(TPersistent)
  public
    procedure SetConnectionString(const aConnectionString: string); stdcall;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************** TLaborManager ***************************************************************************************************************************************************************************************************************************************************
}
procedure TLaborManager.SetConnectionString(const aConnectionString: string);
var
  s: string;
begin
  s := 'rrewr';
  // TODO -cMM : Interface wizard: Implement interface method
end;



end.
