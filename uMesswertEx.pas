unit uMesswertEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults;

type
  TMesswertEx = class(TInterfacedObject)
  private
    fDB_ID: Integer;
    fParaNr: Integer;
    fPI: Integer;
    fUlfd: Integer;
  public
    constructor Create(API, AUlfd, AParaNr: Integer; aDB_ID: Integer = 0);
    property DB_ID: Integer read fDB_ID write fDB_ID;
    property ParaNr: Integer read fParaNr write fParaNr;
    property PI: Integer read fPI write fPI;
    property Ulfd: Integer read fUlfd write fUlfd;
  end;

  TMesswertExListe = class(TList<TMesswertEx>)
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TMesswertEx ****************************************************************************************************************************************************************************************************************************************************
}
constructor TMesswertEx.Create(API, AUlfd, AParaNr: Integer; aDB_ID: Integer = 0);
begin
  inherited Create;
  fPI := aPI;
  fUlfd := aUlfd;
  fParaNr := aParaNr;
  fDB_ID := aDB_ID;
end;



end.
