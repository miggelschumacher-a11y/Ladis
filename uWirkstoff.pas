unit uWirkstoff;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections,  System.Generics.Defaults;

type
  TWirkstoff = class(TObject)
  private
    fID: Integer;
    fName: string;
  public
    property ID: Integer read fID write fID;
    property Name: string read fName write fName;
  end;

  TWirkstoffListe = class(TList<TWirkstoff>)
  end;


implementation



end.
