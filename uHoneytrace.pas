unit uHoneytrace;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  THoneytraceKategorie = ( htkNoCreate, htkCreate);
  THoneytraceStatus = (htsNeu, htsPDF_Vorhanden, htsDatenAnTilkalVersendet);
  THoneytraceActive = (htaNichtAktiv, htaAktiv);
  THoneytraceSqlFields = (pampMitPB_PDF, pampMitJson);

  THoneytraceMessage = class(TObject)
  private
    fForce: Boolean;
    fKategorie: THoneytraceKategorie;
    fKundeNr: Integer;
    fPI: Int64;
    fUlfd: Integer;
    fJsonData: string;
    fJsonDateiname: string;
  public
    constructor Create(aKategorie: THoneytraceKategorie; aForce: Boolean; aKundeNr: integer); reintroduce;
    constructor CreateSimple;
    property Force: Boolean read fForce write fForce;
    property Kategorie: THoneytraceKategorie read fKategorie write fKategorie;
    property KundeNr: Integer read fKundeNr write fKundeNr;
    property PI: Int64 read fPI write fPI;
    property Ulfd: Integer read fUlfd write fUlfd;
    property JsonData: string read fJsonData write fJsonData;
    property JsonDateiname: string read fJsonDateiname write fJsonDateiname;
  end;


implementation

{                       ß0
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** THoneytraceMessage **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor THoneytraceMessage.Create(aKategorie: THoneytraceKategorie; aForce: Boolean; aKundeNr: integer);
begin
  Kategorie := aKategorie;
  Force := aForce;
  KundeNr := aKundeNr;
end;

constructor THoneytraceMessage.CreateSimple;
begin
end;



end.
