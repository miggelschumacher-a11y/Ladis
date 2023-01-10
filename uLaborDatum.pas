unit uLaborDatum;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB;

type
  TLaborDatum = class(TInterfacedObject)
  private
    fD_LaborDatumPrc: TADOStoredProc;
    fLaborDatumPrc: TADOStoredProc;
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    {{
    Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
    }
    function LadeLaborzeiten(aPI: Int64; aULfd: integer; out aBeginnDatum, aBeginnZeit, aEndDatum, aEndZeit, aBeginnMitarbeiterNr: Integer; out aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname, aBeginnKuerzel: string; out aEndMitarbeiterNr: Integer; out aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel: string): Boolean;
    {{
    Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
    }
    procedure LoescheLaborzeit(aPI: Int64; aUlfd: Integer);
    {{
    Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
    }
    class function StaticLadeLaborzeiten(const aConnectionString: string; aPI: Int64; aULfd: integer; out aBeginnDatum, aBeginnZeit, aEndDatum, aEndZeit, aBeginnMitarbeiterNr: Integer; out aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname, aBeginnKuerzel: string; out aEndMitarbeiterNr: Integer; out aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel: string): Boolean; static;
    {{
    Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
    }
    class procedure StaticLoescheLaborzeit(const aConnectionString: string; aPI: Int64; aUlfd: Integer); static;
  end;


implementation


uses uConvertDatum, JclStrings, uException;
{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TLaborDatum **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TLaborDatum.Create(const aConnectionString: string);
begin
  fLaborDatumPrc := TADOStoredProc.Create(nil);
  fLaborDatumPrc.ConnectionString := aConnectionString;
  fLaborDatumPrc.ProcedureName := 'prcLaborZeitpunkte';
  fLaborDatumPrc.Parameters.Refresh;

  fD_LaborDatumPrc := TADOStoredProc.Create(nil);
  fD_LaborDatumPrc.ProcedureName := 'prcD_LaborZeitpunkt';
  fD_LaborDatumPrc.ConnectionString := aConnectionString;
  fD_LaborDatumPrc.Parameters.Refresh;
end;

destructor TLaborDatum.Destroy;
begin
  FreeAndNil(fLaborDatumPrc);
  FreeAndNil(fD_LaborDatumPrc);
  inherited Destroy;
end;

{{
Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
}
function TLaborDatum.LadeLaborzeiten(aPI: Int64; aULfd: integer; out aBeginnDatum, aBeginnZeit, aEndDatum, aEndZeit, aBeginnMitarbeiterNr: Integer; out aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname, aBeginnKuerzel: string; out aEndMitarbeiterNr: Integer; out aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel: string): Boolean;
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
procedure TLaborDatum.LoescheLaborzeit(aPI: Int64; aUlfd: Integer);
var
  s : string;
begin
  try
    s := IntToStr(aPI) + StrPadLeft(IntToStr(aUlfd), 2, '0');
    fD_LaborDatumPrc.Parameters.ParamByName('@PI').Value := s;
    fD_LaborDatumPrc.ExecProc;
  except
    on E:Exception
    do ELadisException.Create('TLaborDatum.LoescheLaborzeit'+#13#10+E.Message);
  end;
end;

{{
Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
}
class function TLaborDatum.StaticLadeLaborzeiten(const aConnectionString: string; aPI: Int64; aULfd: integer; out aBeginnDatum, aBeginnZeit, aEndDatum, aEndZeit, aBeginnMitarbeiterNr: Integer; out aBeginnMitarbeiterVorname, aBeginnMitarbeiterNachname, aBeginnKuerzel: string; out aEndMitarbeiterNr: Integer; out aEndMitarbeiterVorname, aEndMitarbeiterNachname, aEndKuerzel: string): Boolean;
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

{{
Laedt den Start-, End-Zeitpunkt und die entsprechenden Mitarbeiterdaten für die PI und die laufende Nummer (Ulfd)
}
class procedure TLaborDatum.StaticLoescheLaborzeit(const aConnectionString: string; aPI: Int64; aUlfd: Integer);
var
  mLaborDatum: TLaborDatum;
begin
  mLaborDatum := TLaborDatum.Create(aConnectionString);
  try
    mLaborDatum.LoescheLaborzeit(aPI,aUlfd);
  finally
    mLaborDatum.Free;
  end;
end;



end.
