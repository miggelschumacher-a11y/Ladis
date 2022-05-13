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
  public
    constructor Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean); reintroduce;
    destructor Destroy; override;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TGlimsProbeBasis *************************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsProbeBasis.Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean);
begin
  inherited Create(aConnectionString, aMsgWin, aUeberschreiben,'Probe');
  fProblemListe:= TProbenIdentListe.Create();
end;

destructor TGlimsProbeBasis.Destroy;
begin
  FreeAndNil(fProblemListe);
  inherited Destroy;
end;

procedure TGlimsProbeBasis.PrepImport;
begin
  fProblemListe.Clear;
end;



end.
