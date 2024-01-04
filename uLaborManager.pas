unit uLaborManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB,dLabor;

type
  {:
  Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
  Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Delegat-Typ eingeführt.
  }
  TDoOhneBefund = reference to function (      aConnection: TAdoConnection;
                                         const aPI: string;
                                               aULfdNr: integer;
                                               aFehlerListe: TStringlist): Boolean;
  TLaborManager = class(TPersistent)
  private
    fLaborDaten: TLaborDaten;
    fOnDoOhneBefund: TDoOhneBefund;
  public
    constructor Create(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund);
    destructor Destroy; override;
    procedure DoOhneBefund;
    class procedure StaticDoOhneBefund(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund); static;
  published
    {{
    Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
    Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Reference-Typ eingeführt.
    }
    property OnDoOhneBefund: TDoOhneBefund read fOnDoOhneBefund write fOnDoOhneBefund;
  end;


implementation


{
************************************************************************************************************************************************************************************************************************************************** TLaborManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TLaborManager.Create(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund);
begin
  inherited Create;
  //Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
  //Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Reference-Typ eingeführt.
  OnDoOhneBefund := aDoOhneBefund;
  fLaborDaten := TLaborDaten.Create(Application);
  fLaborDaten.Connection.ConnectionString := aConnectionString;
end;

destructor TLaborManager.Destroy;
begin
  FreeAndNil(fLaborDaten);
  inherited Destroy;
end;

procedure TLaborManager.DoOhneBefund;
var
  mFehlerListe: TStringList;
begin
  mFehlerListe := TStringList.Create();
  try
    fLaborDaten.LadeOhneBefund;
    fLaborDaten.qrPruefInOut.First;
    while not fLaborDaten.qrPruefInOut.Eof
    do begin
      try
        mFehlerListe.Clear;
        //Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
        //Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Reference-Typ eingeführt.
        OnDoOhneBefund(fLaborDaten.Connection,
                       fLaborDaten.qrPruefInOut.FieldByName('PiNr').AsString,
                       fLaborDaten.qrPruefInOut.FieldByName('ULfdNr').AsInteger,
                       mFehlerListe);

        //Falls es Probleme gab, wird der Datensatz nicht zurückgesetzt.
        if (mFehlerListe.Count > 0)
        then Continue;

        //Es gab keine Probleme.
        fLaborDaten.SetzeBefund(fLaborDaten.qrPruefInOut.FieldByName('ID').AsInteger,
                                TLaborDaten.TBefundStatus.Erledigt);
        //Prüfsatz sperren
        //Püfsatz-Daten eintragen
        //"Ohne Befund"-Kennzeichen zurücksetzen
      finally
        // Nächsten Datensatz holen
        fLaborDaten.qrPruefInOut.Next;
      end;
    end;//while
  finally
    mFehlerListe.Free;
  end;
end;

class procedure TLaborManager.StaticDoOhneBefund(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund);
var
  mLaborManager: TLaborManager;
begin
  mLaborManager := TLaborManager.Create(aConnectionString, aDoOhneBefund);
  try
    mLaborManager.DoOhneBefund;
  finally
    mLaborManager.Free;
  end;
end;


end.
