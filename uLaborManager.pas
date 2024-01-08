unit uLaborManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB,dLabor,uInterfaces;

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
    fProtokoll: IProtokoll;
  public
    constructor Create(const aConnectionString: string; aDoOhneBefund: TDoOhneBefund; aProtokoll: IProtokoll);
    destructor Destroy; override;
    procedure DoOhneBefund;
  published
    {{
    Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
    Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Reference-Typ eingeführt.
    }
    property OnDoOhneBefund: TDoOhneBefund read fOnDoOhneBefund write fOnDoOhneBefund;
  end;


implementation



//uses uDatei;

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
  fProtokoll := aProtokoll;
// TODO:
//fProtokoll := TProtokoll.Create( ExtractFilePath(ParamStr(0)) +'Ohne-Befund-Protokolle' //Ordner
//                                 ,'Ohne-Befund' // Dateiname,
//                                 ,'.prot' // Prot-Datei-Extension
//                                 ,30 // TageZurueck
//                                 ,10000 // MaxProtZeilen
//                                 ,uqfTag
//                                 ,' --- Ohne-Befund-Start' // HeaderSuffix,
//                                 ,' --- Ohne-Befund-Ende' // FooterSuffix
//                                 ,TEmail.TEmailTyp.OhneBefund
//                                 ,'Fehler bei Prüfen auf "Ohne Befund"');
end;

destructor TLaborManager.Destroy;
begin
  FreeAndNil(fProtokoll);
  FreeAndNil(fLaborDaten);
  inherited Destroy;
end;

procedure TLaborManager.DoOhneBefund;
var
  mFehlerListe: TStringList;
  mOkListe: TStringList;
begin
  mFehlerListe := TStringList.Create();
  mOkListe := TStringList.Create();
  try
    fLaborDaten.LadeOhneBefund;
    fLaborDaten.qrPruefInOut.First;
    while not fLaborDaten.qrPruefInOut.Eof
    do begin
      try
        mFehlerListe.Clear;
        mOkListe.Clear;
        fProtokoll.ProtokollStart;
        //Das Prüfen auf „Ohne Befund“ findet im Ergebnisfenster statt. (Probe4.pas)
        //Damit Probe4.pas nicht Bestandteil des Labor-Packages wird, habe ich einen Reference-Typ eingeführt.
        OnDoOhneBefund(fLaborDaten.Connection,
                       fLaborDaten.qrPruefInOut.FieldByName('PiNr').AsString,
                       fLaborDaten.qrPruefInOut.FieldByName('ULfdNr').AsInteger,
                       mFehlerListe,
                       mOkListe);

        //Falls es keine Probleme gab.
        if (mFehlerListe.Count = 0)
        then begin
          //Ohne-Befund-Status des Datensatzes als erledigt markieren.
          fLaborDaten.SetzeBefund(fLaborDaten.qrPruefInOut.FieldByName('ID').AsInteger,
                                   TLaborDaten.TBefundStatus.Erledigt);

          if(mOkListe.Count > 0)
          then fProtokoll.AddProtokollEintraege(mOkListe);

          continue;
        end; //if

        fProtokoll.AddFehlerEintraege(mFehlerListe);

        //Prüfsatz sperren
        //Püfsatz-Daten eintragen
        //"Ohne Befund"-Kennzeichen zurücksetzen
      finally
        // Nächsten Datensatz holen
        fLaborDaten.qrPruefInOut.Next;
      end;
    end;//while
  finally
    mOkListe.Free;
    mFehlerListe.Free;
  end;
end;


end.
