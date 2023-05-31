unit uGlimsProbeBasis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uGlims, System.Generics.Collections, uObjectList, Data.DB, Data.Win.ADODB,Mvz,
  uStringlistEx, uPruefsatz, Typen, uProbe;

type
  TGlimsProbeBasis = class abstract(TGlims)
  protected
    fProblemListe: TProbenIdentListe;
    procedure PrepImport; override;
    function GetStartzeit: TDateTime; stdcall;
    procedure SetStartzeit(Value: TDateTime); stdcall;
  public
    constructor Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer); reintroduce;
    destructor Destroy; override;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TGlimsProbeBasis *************************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsProbeBasis.Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection,
                   aMsgWin,
                   aUeberschreiben,
                   'Probe',
                   aSiteID);
  fProblemListe:= TProbenIdentListe.Create();
end;

destructor TGlimsProbeBasis.Destroy;
begin
  FreeAndNil(fProblemListe);
  inherited Destroy;
end;

function TGlimsProbeBasis.GetStartzeit: TDateTime;
begin
  result := StartZeit;
end;

procedure TGlimsProbeBasis.PrepImport;
begin
  fProblemListe.Clear;
end;

procedure TGlimsProbeBasis.SetStartzeit(Value: TDateTime);
begin
  Startzeit := Value;
end;



end.
