unit uLaborDatum;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB;

type
  TLaborDatum = class(TInterfacedObject)
  private
    fLaborDatumPrc: TADOStoredProc;
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    {{
    Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
    }
    function LadeLaborzeiten(aPI: LongWord; aULfd: integer; out aBeginnDatum, aBeginnZeit, aEndDatum, aEndZeit, aBeginnMitarbeiterNr: Integer; out aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname, aBeginnKuerzel: string; out aEndMitarbeiterNr: Integer; out aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel: string): Boolean;
    {{
    Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
    }
    class function StaticLadeLaborzeiten(const aConnectionString: string; aPI: LongWord; aULfd: integer; out aBeginnDatum, aBeginnZeit, aEndDatum, aEndZeit, aBeginnMitarbeiterNr: Integer; out aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname, aBeginnKuerzel: string; out aEndMitarbeiterNr: Integer; out aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel: string): Boolean; static;
  end;


implementation


uses uConvertDatum;
{
*************************************************************************************************************************************************************************************************************************************************** TLaborDatum ****************************************************************************************************************************************************************************************************************************************************
}
constructor TLaborDatum.Create(const aConnectionString: string);
begin
  fLaborDatumPrc := TADOStoredProc.Create(nil);
  fLaborDatumPrc.ConnectionString := aConnectionString;
  fLaborDatumPrc.ProcedureName := 'prcLaborZeitpunkte';
  fLaborDatumPrc.Parameters.Refresh;
end;

destructor TLaborDatum.Destroy;
begin
  FreeAndNil(fLaborDatumPrc);
  inherited Destroy;
end;

{{
Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
}
function TLaborDatum.LadeLaborzeiten(aPI: LongWord; aULfd: integer; out aBeginnDatum, aBeginnZeit, aEndDatum, aEndZeit, aBeginnMitarbeiterNr: Integer; out aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname, aBeginnKuerzel: string; out aEndMitarbeiterNr: Integer; out aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel: string): Boolean;
begin
  result := false;
  fLaborDatumPrc.Parameters.ParamByName('@PI').Value := aPI;
  fLaborDatumPrc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fLaborDatumPrc.Open;

  aBeginnMitarbeiterNr := fLaborDatumPrc.FieldByName('Beginn_Wer').AsInteger;
  aBeginnMitarbeiterVorname := fLaborDatumPrc.FieldByName('BeginnVorname').AsString;
  aBeginnMitarbeiterNachname := fLaborDatumPrc.FieldByName('BeginnNachname').AsString;
  aBeginnKuerzel := fLaborDatumPrc.FieldByName('BeginnKuerzel').AsString;
  aBeginnDatum := TConvertDatum.Static_DbDateStrToInt(fLaborDatumPrc.FieldByName('Beginn_dat').AsString);
  aBeginnZeit := TConvertDatum.Static_DbTimeStrToInt(fLaborDatumPrc.FieldByName('Beginn_Zeit').AsString);
  aEndMitarbeiterNr := fLaborDatumPrc.FieldByName('Ende_Wer').AsInteger;
  aEndMitarbeiterVorname := fLaborDatumPrc.FieldByName('EndeVorname').AsString;
  aEndKuerzel := fLaborDatumPrc.FieldByName('EndeKuerzel').AsString;
  aBeginnMitarbeiterNachname := fLaborDatumPrc.FieldByName('EndeNachname').AsString;
  aEndDatum := TConvertDatum.Static_DbDateStrToInt(fLaborDatumPrc.FieldByName('Ende_dat').AsString);
  aEndZeit := TConvertDatum.Static_DbTimeStrToInt(fLaborDatumPrc.FieldByName('Ende_Zeit').AsString);
  result := not fLaborDatumPrc.IsEmpty;
end;

{{
Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
}
class function TLaborDatum.StaticLadeLaborzeiten(const aConnectionString: string; aPI: LongWord; aULfd: integer; out aBeginnDatum, aBeginnZeit, aEndDatum, aEndZeit, aBeginnMitarbeiterNr: Integer; out aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname, aBeginnKuerzel: string; out aEndMitarbeiterNr: Integer; out aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel: string): Boolean;
var
  mLaborDatum: TLaborDatum;
begin
  mLaborDatum := TLaborDatum.Create(aConnectionString);
  try
    result := mLaborDatum.LadeLaborzeiten(aPI, aULfd,
                                          aBeginnDatum, aBeginnZeit,
                                          aEndDatum, aEndZeit,
                                          aBeginnMitarbeiterNr, aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname,aBeginnKuerzel,
                                          aEndMitarbeiterNr, aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel);
  finally
    mLaborDatum.Free;
  end;
end;



end.
