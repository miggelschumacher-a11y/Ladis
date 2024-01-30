unit uPrognoseEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbenAnalyse;

type
  IPrognose = interface(IProbenAnalyse)
  end;

  TPrognoseEx = class(TProbenAnalyse, IPrognose)
  end;

  TPrognoseListe<IPrognose> = class(TProbenAnalysenListe)
  end;


implementation



end.
