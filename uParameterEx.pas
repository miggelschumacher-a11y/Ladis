unit uParameterEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisList;

type
  TParameterEx = class(TInterfacedObject)
  private
    fBezeichnungD: string;
    fBezeichnungE: string;
    fKundeBezeichnung: string;
    fKundeNummer: Integer;
    fKundeParaNr: Integer;
    fMaxWertGelb: Extended;
    fMaxWertGruen: Extended;
    fMaxWertNB: Extended;
    fMaxWertNN: Extended;
  public
    property BezeichnungD: string read fBezeichnungD write fBezeichnungD;
    property BezeichnungE: string read fBezeichnungE write fBezeichnungE;
    property KundeBezeichnung: string read fKundeBezeichnung write fKundeBezeichnung;
    property KundeNummer: Integer read fKundeNummer write fKundeNummer;
    property KundeParaNr: Integer read fKundeParaNr write fKundeParaNr;
    property MaxWertGelb: Extended read fMaxWertGelb write fMaxWertGelb;
    property MaxWertGruen: Extended read fMaxWertGruen write fMaxWertGruen;
    property MaxWertNB: Extended read fMaxWertNB write fMaxWertNB;
    property MaxWertNN: Extended read fMaxWertNN write fMaxWertNN;
  end;

  TParameterListe = class(TBasisList<TParameterEx>)
  end;


implementation



end.
