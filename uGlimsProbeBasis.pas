unit uGlimsProbeBasis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uGlims, System.Generics.Collections, uObjectList, Data.DB, Data.Win.ADODB,Mvz,
  uStringlistEx, uPruefsatz, Typen, uProbe;

type
  TGlimsProbeBasis = class abstract(TGlims)
  protected
    fProbenIdentListe: TProbenIdentListe;
    fProblemListe: TProbenIdentListe;
    procedure PrepImport; override;
  public
    constructor Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean); reintroduce;
    destructor Destroy; override;
    procedure DoProbenIdentliste(aPI: int64; aULfdNr: Integer);
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************* TGlimsProbeBasis *************************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsProbeBasis.Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean);
begin
  inherited Create(aConnectionString, aMsgWin, aUeberschreiben,'Probe');
  fProbenIdentListe := TProbenIdentListe.Create();
  fProblemListe:= TProbenIdentListe.Create();
end;

destructor TGlimsProbeBasis.Destroy;
begin
  FreeAndNil(fProblemListe);
  FreeAndNil(fProbenIdentListe);
  inherited Destroy;
end;

procedure TGlimsProbeBasis.DoProbenIdentliste(aPI: int64; aULfdNr: Integer);
var
  mProbenIdent : TProbenIdent;
begin
  // Die Probe existiert in Ladis.
  // Immer neu sortieren, da sonst FindPruefSatz nicht funktioniert!
  fProbenIdentListe.SortByPiUlfd();
  // Ist der Datensatz mit der PI und Ulfd schon in fProbenIdentListe?
  if not fProbenIdentListe.FindSatz(aPI, aUlfdNr) then
  begin
    // Der Datensatz mit der PI und Ulfd ist noch nicht in fProbenIdentListe.
    mProbenIdent := TProbenIdent.Create;
    mProbenIdent.PI := aPI;
    mProbenIdent.Ulfd := aUlfdNr;
    fProbenIdentListe.Add(mProbenIdent);
  end;
end;

procedure TGlimsProbeBasis.PrepImport;
begin
  fProblemListe.Clear;
  // Liste , in der die PI und Ulfd aus den DB-Daten eingetragen werden.
  // Die PI und Ulfd werden weiter unten zum Filtern der DB-Daten verwendet.
  fProbenIdentListe.Clear;
end;



end.
