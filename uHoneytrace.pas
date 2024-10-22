unit uHoneytrace;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  THoneytraceStatus = (htsNeu, htsPDF_Vorhanden, htsDatenAnTilkalVersendet);
  THoneytraceActive = (htaNichtAktiv, htaAktiv);
  THoneytraceFields = (pampMitPB_PDF, pampMitJson);
  THoneytraceModus =  (htmNoCreate, htmCreateTest, htmCreateProduction);
const
  cHoneytraceModus: array[THoneytraceModus] of string[15] = ('Nicht erzeugen','Test','Produktion');

type
  THoneytraceMessage = class(TObject)
  private
    fForce: Boolean;
    fisActive: THoneytraceActive;
    fKundeNr: Integer;
    fPI: Int64;
    fUlfd: Integer;
    fJsonData: string;
    fJsonDateiname: string;
    fHoneytraceModus: THoneytraceModus;
  public
    constructor Create(aIsActive: THoneytraceActive; aForce: Boolean; aKundeNr: integer; aHoneytraceModus: THoneytraceModus); reintroduce;
    constructor CreateSimple;
    property Force: Boolean read fForce write fForce;
    property isActive: THoneytraceActive read fisActive write fisActive;
    property KundeNr: Integer read fKundeNr write fKundeNr;
    property PI: Int64 read fPI write fPI;
    property Ulfd: Integer read fUlfd write fUlfd;
    property JsonData: string read fJsonData write fJsonData;
    property JsonDateiname: string read fJsonDateiname write fJsonDateiname;
    property HoneytraceModus: THoneytraceModus read fHoneytraceModus write fHoneytraceModus;
  end;


implementation

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** THoneytraceMessage **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor THoneytraceMessage.Create(aIsActive: THoneytraceActive; aForce: Boolean; aKundeNr: integer; aHoneytraceModus: THoneytraceModus);
begin
  isActive := aIsActive;
  Force := aForce;
  KundeNr := aKundeNr;
  fHoneytraceModus := aHoneytraceModus;
end;

constructor THoneytraceMessage.CreateSimple;
begin
end;



end.
