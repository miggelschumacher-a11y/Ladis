unit uWirkstoff;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections,  System.Generics.Defaults;

type
  TWirkstoffFehlerFn = reference to procedure(aFehlerListe: TStringlist);

  TWirkstoff = class(TObject)
  private
    fID: Int64;
    fName: string;
  public
    property ID: Int64 read fID write fID;
    property Name: string read fName write fName;
  end;

  TWirkstoffListe = class(TList<TWirkstoff>)
  end;


implementation



end.
