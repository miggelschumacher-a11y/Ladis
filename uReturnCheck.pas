unit uReturnCheck;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  // MS 18.07.2025
  TReturn = (retNotOk,
             retOk,
             retNoLock,
             retNotArchiv,
             retNoSatzNr);

  TReturnCheck = class(TObject)
  private
    function Check(aReturn: TReturn): Boolean;
  public
    class function StaticCheck(aReturn: TReturn): Boolean; static;
  end;


implementation

uses Calls;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TReturnCheck *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TReturnCheck.Check(aReturn: TReturn): Boolean;
begin
  if(aReturn <> retOk)
  then begin
    if (aReturn = retNoLock)
    then LadisMessage(['Abbruch',
                       'Es gab ein Time-Out beim Sperren!',
                       'Versuchen Sie es bitte später nochmal.'])
    else LadisMessage(['Abbruch','Es ist ein Problem aufgetreten!', Format('Error-Code %d',[Integer(aReturn)])]);
  end;//if

  result := (aReturn = retOk);
end;

class function TReturnCheck.StaticCheck(aReturn: TReturn): Boolean;
var
  mReturnCheck: TReturnCheck;
begin
  mReturnCheck := TReturnCheck.Create();
  try
    mReturnCheck.Check(aReturn);
  finally
    mReturnCheck.Free;
  end;
end;



end.
