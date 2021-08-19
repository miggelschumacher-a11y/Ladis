unit uCheckDateiParameter;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uCheckParameter;

type
  {{
  Einige Kunden haben spezifische Parameter.
  Das heißt, unsere Parameter werden in einer Tabelle denen des Kunden zugeordnet.
  Dieses ist Klasse, die beim PB-Erstellen prüft, ob es für die Ladis-Parameter einen entsprechende Wert vom Kunden gibt.
  }
  TCheckDateiParameter = class(TCheckParameter)
  private
    fDateiname: string;
  protected
    procedure PrepEmail(var aEmailPara: TStringList; aInfo: TStringList; aKundeNr: Integer); override;
  public
    procedure Pruefen(aParameterListe: TStringList); override;
    property Dateiname: string read fDateiname write fDateiname;
  end;


implementation

uses
  Typen, uEMail, uNevis, uPruefsatz, uStringlistEx, uPruefsatzListeEx, uPruefsatzPara;

{
*********************************************************************************************************************************************************************************************************************************************** TCheckDateiParameter ***********************************************************************************************************************************************************************************************************************************************
}
procedure TCheckDateiParameter.PrepEmail(var aEmailPara: TStringList; aInfo: TStringList; aKundeNr: Integer);
begin
  inherited PrepEmail(aEmailPara, aInfo, aKundeNr);
  TEmail.AddFileAttachment(aEmailPara, fDateiname);
end;

procedure TCheckDateiParameter.Pruefen(aParameterListe: TStringList);
var
  i,j,k, mIndex: integer;
  mPruefSatzIndex: integer;
  mDatenZeile: TStringlist;
  mDatenZeilePrim : TStringlist;
  mNevisZeile : TNevisZeile;
  mPruefSatz : TPruefsatz;
  mKundenListe: TStringlistEx;
  mPruefSatzListe : TStringlistEx;
  mPruefSatzParameter : TPruefSatzPara;
  mKundeNr: string;
  mPruefSatzKey : string;
begin
  mKundenListe := TStringlistEx.Create;
  try
    for I := 0 to aParameterListe.Count-1 do
    begin
      mDatenZeile := TStringlist(aParameterListe.Objects[i]);
      mPruefSatzIndex := mDatenZeile.IndexOf(uPruefsatz.cPruefSatz);
      if (mPruefSatzIndex < 0) then
        raise Exception.Create('TCheckDateiParameter.Pruefen -> Prüfsatz nicht gefunden!');

      mPruefSatz := TPruefsatz(mDatenZeile.Objects[mPruefSatzIndex]);
      // Hat der Kunde eigene Parameter?
      if not mPruefSatz.Kunde.LadisKunde.EigeneParameter then
        // Der Kunde hat keine eigenen Parameter.
        // Also muus auch nichts geprüft werden.
        continue;

      mKundeNr := IntToStr(mPruefSatz.Kunde.LadisKunde.Nummer);
      // Gibt es den Kunden schon in der Liste?
      mIndex := mKundenListe.IndexOf(mKundeNr);
      if (mIndex < 0) then
      begin
        // Es gibt den Kunden noch nicht in der Liste.
        // Kunde in die Liste aufnehmen und PruefsatzListe erzeugen
        mIndex := mKundenListe.AddObject(mKundeNr, TStringlistEx.Create);
      end;

      // PruefsatzListe des aktuellen Kunden holen.
      mPruefSatzListe := TStringlistEx(mKundenListe.Objects[mIndex]);
      // Jetzt den Pruefsatz in die Liste aufnehmen, sofern er noch nicht vorhanden ist.
      mPruefSatzKey := TPruefsatzListeEx.MakeKey(mPruefSatz);
      mIndex := mPruefSatzListe.IndexOf(mPruefSatzKey);
      // Gibt es PruefsatzPara schon in der Liste?
      if(mIndex < 0)then
      begin
        // Es gibt PruefsatzPara noch nicht in der Liste.
        // Listen-Eintrag für den Pruefsatz und dessen Parameter erzeugen.
        mIndex := mPruefSatzListe.AddObject(mPruefSatzKey, TPruefsatzPara.Create(mPruefSatz) );
      end;

      // Aktuellen TPruefsatzPara holen.
      mPruefSatzParameter := TPruefsatzPara(mPruefSatzListe.Objects[mIndex]);
      // Jetzt die Parameter von mDatenzeile in mPruefSatzListe aufnehmen.
      // Eine ParameterListe, die keine Duplikate zulässt, ist im Typ TPruefsatzPara enthalten
      for j := 0 to mDatenZeile.Count-1 do
      begin
        // Handelt es sich um einen PruefSatz-Eintrag?
        if (j <> mPruefSatzIndex) then
        begin
          // Es handelt es sich um keinen PruefSatz-Eintrag, sondern um einen Parameter.
          // Es werden keine doppelten Einträge zugelassen!
          if Assigned(mDatenZeile.Objects[j]) then
          begin
            mDatenZeilePrim := TStringlist(mDatenZeile.Objects[j]);
            mPruefSatzParameter.Parameter.AddObject(mDatenZeile[j], mDatenZeilePrim);
          end
          else
            mPruefSatzParameter.Parameter.Add(mDatenZeile[j]);
        end;
      end;
    end; //for

    fPruefPara.AddParameter(mKundenListe);
  finally
    mKundenListe.Free;
  end;
end;



end.
