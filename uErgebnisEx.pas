unit uErgebnisEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, System.Generics.Defaults;

type
  TErgebnisEx = class(TInterfacedObject)
  private
    fLadisErgebnis: ErgebnisType;
    fSatzNr: Integer;
  public
    property LadisErgebnis: ErgebnisType read fLadisErgebnis write fLadisErgebnis;
    property SatzNr: Integer read fSatzNr write fSatzNr;
  end;

  TErgebnisListe = class(TObjectList<TErgebnisEx>)
  end;

implementation



end.
