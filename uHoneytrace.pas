unit uHoneytrace;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  THoneytraceStatus = (htsNeu, htsPDF_Vorhanden, htsVersandFertig, htsDatenAnTilkalVersendet);
  THoneytraceActive = (htaNichtAktiv, htaAktiv);
  THoneytraceFields = (pampMitPB_PDF, pampMitJson);
  THoneytraceModus =  (htmNoCreate, htmCreateProduction, htmCreateTest);
const
  cHoneytraceModus: array[THoneytraceModus] of string[15] = ('Nicht erzeugen','Produktion','Test');

type
  THoneytraceMessage = class(TObject)
  private
    fForce: Boolean;
    fHoneytraceModus: THoneytraceModus;
    fKundeNr: Integer;
    fPI: Int64;
    fUlfd: Integer;
    fJsonData: string;
    fJsonDateiname: string;
  public
    constructor Create(aHoneytraceModus: THoneytraceModus; aForce: Boolean; aKundeNr: integer); reintroduce;
    constructor CreateSimple;
    property Force: Boolean read fForce write fForce;
    property HoneytraceModus: THoneytraceModus read fHoneytraceModus write fHoneytraceModus;
    property KundeNr: Integer read fKundeNr write fKundeNr;
    property PI: Int64 read fPI write fPI;
    property Ulfd: Integer read fUlfd write fUlfd;
    property JsonData: string read fJsonData write fJsonData;
    property JsonDateiname: string read fJsonDateiname write fJsonDateiname;
  end;


implementation

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** THoneytraceMessage **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor THoneytraceMessage.Create(aHoneytraceModus: THoneytraceModus; aForce: Boolean; aKundeNr: integer);
begin
  HoneytraceModus := aHoneytraceModus;
  Force := aForce;
  KundeNr := aKundeNr;
end;

constructor THoneytraceMessage.CreateSimple;
begin
end;



end.
