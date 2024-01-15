unit uLaborManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB,dLabor, uProtokollSharedTypes;

type
  {:
  Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
  Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Delegat-Typ eingeführt.
  }
  TDoOhneBefund = reference to function (      aConnection: TAdoConnection;
                                         const aPI: string;
                                               aULfdNr: integer;
                                               aFehlerListe: TStringlist;
                                               aOkListe: TStringlist): Boolean;

  TLaborManager = class(TPersistent)
  private
    fLaborDaten: TLaborDaten;
    fOnDoOhneBefund: TDoOhneBefund;
    fProtokollPtr: IProtokoll;
  public
    type
      TFehlerKategorie = (Unspezifiziert,
                          Wirkstoff,
                          Bruker );
    constructor Create(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund; aProtokoll: IProtokoll);
    destructor Destroy; override;
    procedure DoOhneBefund;
    class function StaticFehlerKategorieText(aFehlerKategorie: TLaborManager.TFehlerKategorie): string; static;
  published
    {{
    Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
    Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Reference-Typ eingeführt.
    }
    property OnDoOhneBefund: TDoOhneBefund read fOnDoOhneBefund write fOnDoOhneBefund;
  end;


implementation

uses TypInfo;

{
************************************************************************************************************************************************************************************************************************************************** TLaborManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TLaborManager.Create(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund; aProtokoll: IProtokoll);
begin
  inherited Create;
  //Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
  //Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Reference-Typ eingeführt.
  OnDoOhneBefund := aDoOhneBefund;
  fLaborDaten := TLaborDaten.Create(Application);
  fLaborDaten.Connection.ConnectionString := aConnectionString;
  //Nur mit Prokoll-Pointer arbeiten, damit die Unit "uProtokoll" nicht Bestandteil des Labor-Packages wird.
  fProtokollPtr := aProtokoll;
end;

destructor TLaborManager.Destroy;
begin
  FreeAndNil(fLaborDaten);
  inherited Destroy;
end;

procedure TLaborManager.DoOhneBefund;
var
  mRohFehlerListe: TStringList;
  mFehlerListe: TStringList;
  mOkListe: TStringList;
  mSplit: TStringList;
  i: Integer;
begin
  mSplit := TStringList.Create();
  mRohFehlerListe := TStringList.Create();
  mFehlerListe:= TStringList.Create();
  mOkListe := TStringList.Create();
  try
    if fLaborDaten.LadeOhneBefund
    then begin
      // Es wurden Daten gefunden
      mSplit.Delimiter := ';';
      // Protokoll vorbereiten
      fProtokollPtr.ProtokollStart;
      fLaborDaten.qrPruefInOut.First;
      while not fLaborDaten.qrPruefInOut.Eof
      do begin
        try
          mFehlerListe.Clear;
          mRohFehlerListe.Clear;
          mOkListe.Clear;
          //Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
          //Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Reference-Typ eingeführt.
          OnDoOhneBefund(fLaborDaten.Connection,
                         fLaborDaten.qrPruefInOut.FieldByName('PiNr').AsString,
                         fLaborDaten.qrPruefInOut.FieldByName('ULfdNr').AsInteger,
                         mRohFehlerListe,
                         mOkListe);

          //Falls es keine Probleme gab.
          if (mRohFehlerListe.Count = 0)
          then begin
            //Ohne-Befund-Status des Datensatzes als erledigt markieren.
            fLaborDaten.SetzeBefund(fLaborDaten.qrPruefInOut.FieldByName('ID').AsInteger,
                                    TLaborDaten.TBefundStatus.Erledigt);


            for I := 0 to mOkListe.Count - 1
            do mOkListe[i] := 'OK: ' + mOkListe[i];

            if(mOkListe.Count > 0)
            then fProtokollPtr.AddProtokollEintraege(mOkListe);

            continue;
          end; //if

          for I := 0 to mRohFehlerListe.Count - 1
          do begin
            mSplit.DelimitedText := mRohFehlerListe[i];

            mFehlerListe.Add('Fehler: ' + mSplit[0]);
          end;//for
          fProtokollPtr.AddFehlerEintraege(mFehlerListe);

          //Prüfsatz sperren
          //Püfsatz-Daten eintragen
          //"Ohne Befund"-Kennzeichen zurücksetzen
        finally
          // Nächsten Datensatz holen
          fLaborDaten.qrPruefInOut.Next;
        end;
      end;//while
      fProtokollPtr.ProtokollEnde;
    end;//if
  finally
    mSplit.Free;
    mOkListe.Free;
    mFehlerListe.Free;
    mRohFehlerListe.Free;
  end;
end;

class function TLaborManager.StaticFehlerKategorieText(aFehlerKategorie: TLaborManager.TFehlerKategorie): string;
begin
  result := GetEnumName(TypeInfo(TLaborManager.TFehlerKategorie),Ord(aFehlerKategorie));
end;


end.
