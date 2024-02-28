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
                                               aOkListe: TStringlist;
                                               aUserID: integer;
                                         const aUserKz: string): Boolean;

  TLaborManager = class(TPersistent)
  private
      fLaborDaten: TLaborDaten;
      fOnDoOhneBefund: TDoOhneBefund;
      fProtokollPtr: IProtokoll;
    class var
      fProtDelimiter: Char;
  public
    type
      TOhneBefundStatus = TLaborDaten.TOhneBefundStatus;
    constructor Create(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund; aProtokoll: IProtokoll);
    destructor Destroy; override;
    procedure DoOhneBefund;
    class function StaticEvalFehlerKategorie(const aFehler: string; var aOhneBefundStatus: TOhneBefundStatus): Boolean; static;
    class function StaticFehlerKategorieText(aFehlerKategorie: TOhneBefundStatus): string; static;
    class procedure StaticDoOhneBefundFehler(aFehlerListe: TStringList; const aText: string; aFehlerKategorie: TOhneBefundStatus); static;
    class property ProtDelimiter: Char read fProtDelimiter;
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
  fProtDelimiter := 'Ã';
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
  i : Integer;
  mFehlerCode: TOhneBefundStatus;
  mFehlerHandled: Boolean;
begin
  mSplit := TStringList.Create();
  mRohFehlerListe := TStringList.Create();
  mFehlerListe:= TStringList.Create();
  mOkListe := TStringList.Create();
  try
    fLaborDaten.Connection.Connected := true;
    if fLaborDaten.LadeOhneBefund
    then begin
      // Es wurden Daten gefunden
      mSplit.Delimiter := TLaborManager.ProtDelimiter;
      // Protokoll vorbereiten
      fProtokollPtr.ProtokollStart;
      fLaborDaten.qrPruefInOut.First;
      while not fLaborDaten.qrPruefInOut.Eof
      do begin
        try
          mFehlerListe.Clear;
          mRohFehlerListe.Clear;
          mOkListe.Clear;
          fProtokollPtr.AddProtokollEintrag(Format('PI: %s - Ulfd: %d - Analyse: %s',
                                                [fLaborDaten.qrPruefInOut.FieldByName('NurPiNr').AsString,
                                                 fLaborDaten.qrPruefInOut.FieldByName('ULfd').AsInteger,
                                                 fLaborDaten.qrPruefInOut.FieldByName('AnalyseName').AsString]
                                           ));

          if(fLaborDaten.qrPruefInOut.FieldByName('CheckOhneBefund').AsInteger = 0)
          then TLaborManager.StaticDoOhneBefundFehler( mRohFehlerListe
                                                      ,Format('Analyse: %s - Check-Ohne-Befund ist nicht gesetzt!',[fLaborDaten.qrPruefInOut.FieldByName('AnalyseName').AsString])
                                                      ,TOhneBefundStatus.Check_Ohne_Befund_Ist_nicht_Gesetzt)
          else
            //Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
            OnDoOhneBefund(fLaborDaten.Connection,
                           fLaborDaten.qrPruefInOut.FieldByName('NurPiNr').AsString,
                           fLaborDaten.qrPruefInOut.FieldByName('ULfd').AsInteger,
                           mRohFehlerListe,
                           mOkListe,
                           fLaborDaten.qrPruefInOut.FieldByName('UserID').AsInteger,
                           fLaborDaten.qrPruefInOut.FieldByName('UserKz').AsString);

          //Falls es keine Probleme gab.
          if (mRohFehlerListe.Count = 0)
          then begin
            //Ohne-Befund-Status des Datensatzes als erledigt markieren.
            fLaborDaten.SetzeBefund(fLaborDaten.qrPruefInOut.FieldByName('ID').AsInteger,
                                    TLaborDaten.TOhneBefundStatus.Erledigt);


            for I := 0 to mOkListe.Count - 1
            do mOkListe[i] := 'OK: ' + mOkListe[i];

            if(mOkListe.Count > 0)
            then fProtokollPtr.AddProtokollEintraege(mOkListe);

            continue;
          end; //if

          mFehlerHandled := false;
          for I := 0 to mRohFehlerListe.Count - 1
          do begin
            mSplit.DelimitedText := mRohFehlerListe[i];
            mFehlerListe.Add(mSplit[1]+ ' - '  + mSplit[0]);

            if not mFehlerHandled
            and TLaborManager.StaticEvalFehlerKategorie(mSplit[2], mFehlerCode)
            then begin
            // Stand 18.01.2024
            // In TLaborDaten definiert
//      TOhneBefundStatus = ( Unbearbeitet,
//                            Erledigt,
//                            // Ab hier Fehler
//                            Allgemeiner_Fehler,
//                            Probe_Existiert_Nicht,
//                            Probe_Konnte_Nicht_Gesperrt_Werden,
//                            Pruef_Existiert_Nicht,
//                            Pruef_Konnte_Nicht_Gesperrt_Werden,
//                            Probe_Ist_Schon_Abgeschlossen,
//                            Analyse_Existiert_Nicht,
//                            Wirkstoff_Fehler,
//                            Bruker_Fehler,
//                            Benutzer_Nicht_In_Ladis_Gefunden,
//                            PruefAuftrag_Ist_Schon_Fertig,
//                            Check_Ohne_Befund_Ist_nicht_Gesetzt

              mFehlerHandled := true;
              fLaborDaten.SetzeBefund(fLaborDaten.qrPruefInOut.FieldByName('ID').AsInteger,
                                      TLaborDaten.TOhneBefundStatus(mFehlerCode));
            end;//if
          end;//for
          fProtokollPtr.AddFehlerEintraege(mFehlerListe);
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

class procedure TLaborManager.StaticDoOhneBefundFehler(aFehlerListe: TStringList; const aText: string; aFehlerKategorie: TOhneBefundStatus);
begin
  aFehlerListe.Add(Format('"%s"'+TLaborManager.ProtDelimiter+'"Fehler-Code %d"'+TLaborManager.ProtDelimiter+'"%s"',
                          [aText,
                           Integer(aFehlerKategorie),
                           TLaborManager.StaticFehlerKategorieText(aFehlerKategorie)]));
end;

class function TLaborManager.StaticEvalFehlerKategorie(const aFehler: string; var aOhneBefundStatus: TOhneBefundStatus): Boolean;
var
  I: TOhneBefundStatus;
begin
            // Stand 26.02.2024
            // In TLaborDaten definiert
//              TOhneBefundStatus = (
//                      Unbearbeitet,
//                      Erledigt,
//                      // Ab hier Fehler
//                      Allgemeiner_Fehler,
//                      Probe_Existiert_Nicht,
//                      Probe_Konnte_Nicht_Gesperrt_Werden,
//                      Pruef_Existiert_Nicht,
//                      Pruef_Konnte_Nicht_Gesperrt_Werden,
//                      Probe_Ist_Schon_Abgeschlossen,
//                      Wirkstoff_Fehler,
//                      Bruker_Fehler
//                      Benutzer_Nicht_In_Ladis_Gefunden,
//                      PruefAuftrag_Ist_Schon_Fertig );

  result := false;
  for I := Allgemeiner_Fehler to High(TOhneBefundStatus)
  do begin
    if (GetEnumName(TypeInfo(TLaborDaten.TOhneBefundStatus),Ord(i)) = Trim(aFehler))
    then begin
      aOhneBefundStatus := i;
      result := true;
      exit;
    end;//if
  end;//for
end;

class function TLaborManager.StaticFehlerKategorieText(aFehlerKategorie: TOhneBefundStatus): string;
begin
  result := GetEnumName(TypeInfo(TLaborDaten.TOhneBefundStatus),Ord(aFehlerKategorie));
end;


end.
