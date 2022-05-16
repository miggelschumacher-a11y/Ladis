unit uGLimsKunde;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uGLims, Data.DB, Data.Win.ADODB, uStringlistEx, uGlimsAnsprechpartner, uKunde;

type
  TGLimsKunde = class(TGlims, IGLimsImport)
  private
    fD_Proc: TADOStoredProc;
    fSelectKundeSql: TStringlistEx;
    fqKunde: TADOQuery;
    fAnsprechpartner: TGlimsAnsprechPartner;
    procedure OpenImportKunden;
    procedure LockFailPrc(Sender: TObject; const aInfo: string); override;
    procedure PrepWhereKundeNr(aSql: TStringlistEx);
  protected
    fProblemListe: TKundenListe;
    procedure PrepImport; override;
  public
    constructor Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean); reintroduce;
    destructor Destroy; override;
    procedure Delete(aGLIMS_SiteID: integer; const aGLIMS_ClientId: Integer);
    procedure Import; stdcall;
    procedure Execute; override;
    property GlimsAnsprechpartner: TGlimsAnsprechPartner read fAnsprechpartner;
  end;


implementation

uses
  Typen, Sonstig;

{
*************************************************************************************************************************************************************************************************************************************************** TGLimsKunde ****************************************************************************************************************************************************************************************************************************************************
}
constructor TGLimsKunde.Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean);
begin
  inherited Create(aConnectionString, aMsgWin, aUeberschreiben,'Kunde');
  fImportTitel := 'Kunde';
  fSelectKundeSql := TStringlistEx.Create;
  fSelectKundeSql.Add('SELECT');
  fSelectKundeSql.Add('  SiteID');
  fSelectKundeSql.Add(', GLIMS_ClientId');
  fSelectKundeSql.Add(', ChangedOn ');
  fSelectKundeSql.Add(', Nummer');
  fSelectKundeSql.Add(', Deaktiviert ');
  fSelectKundeSql.Add(', Firma ');
  fSelectKundeSql.Add(', KKuerzel ');
  fSelectKundeSql.Add(', Sprache ');
  fSelectKundeSql.Add(', Mwstkz ');
  fSelectKundeSql.Add(', FibuKundenNummer ');
  fSelectKundeSql.Add(', Zusatz1 ');
  fSelectKundeSql.Add(', Zusatz2 ');
  fSelectKundeSql.Add(', KStrasse ');
  fSelectKundeSql.Add(', Ort ');
  fSelectKundeSql.Add(', Plz ');
  fSelectKundeSql.Add(', Postfach ');
  fSelectKundeSql.Add(', PostfachPlz ');
  fSelectKundeSql.Add(', LandKz ');
  fSelectKundeSql.Add(', Rechnungadresse_Firma ');
  fSelectKundeSql.Add(', Rechnungadresse_Zusatz ');
  fSelectKundeSql.Add(', Rechnungadresse_Strasse ');
  fSelectKundeSql.Add(', Rechnungadresse_LandKz ');
  fSelectKundeSql.Add(', Rechnungadresse_Plz ');
  fSelectKundeSql.Add(', Rechnungadresse_Ort ');
  fSelectKundeSql.Add(', Berichtadresse_Firma ');
  fSelectKundeSql.Add(', Berichtadresse_Zusatz ');
  fSelectKundeSql.Add(', Berichtadresse_Strasse ');
  fSelectKundeSql.Add(', Berichtadresse_LandKz ');
  fSelectKundeSql.Add(', Berichtadresse_Plz ');
  fSelectKundeSql.Add(', Berichtadresse_Ort ');
  fSelectKundeSql.Add(', Telefon ');
  fSelectKundeSql.Add(', eMail ');
  fSelectKundeSql.Add('FROM TOLaDIS_Kunden_V');

  fqKunde := TADOQuery.Create(nil);
  fqKunde.Connection := fDB;
  fqKunde.Sql.Assign(fSelectKundeSql);
  fqKunde.Prepared := true;
  // Ansprechpartner bekommt als Parameter die DB-Connection.
  fAnsprechpartner := TGlimsAnsprechPartner.CreateMitParaDB(aMsgWin, aUeberschreiben, fDB);
  fProblemListe := TKundenListe.Create();

  fD_Proc := TADOStoredProc.Create(nil);
  fD_Proc.Connection := fDB;
  fD_Proc.ProcedureName := 'D_TOLaDIS_Kunden_V';
  fD_Proc.Parameters.Refresh;
end;

destructor TGLimsKunde.Destroy;
begin
  FreeAndNil(fD_Proc);
  FreeAndNil(fProblemListe);
  FreeAndNil(fAnsprechpartner);
  FreeAndNil(fqKunde);
  FreeAndNil(fSelectKundeSql);
  inherited Destroy;
end;

procedure TGLimsKunde.Delete(aGLIMS_SiteID: integer; const aGLIMS_ClientId: Integer);
begin
  fD_Proc.Parameters.ParamByName('@SiteID').Value := aGLIMS_SiteID;
  fD_Proc.Parameters.ParamByName('@GLIMS_ClientId').Value := aGLIMS_ClientId;
  fD_Proc.ExecProc;
end;

procedure TGLimsKunde.Execute;
var
  mKunde : TKunde;
  mLadisKunde : KundenType;
begin
  try
    OpenImportKunden;
    mKunde := TKunde.CreateSimple;
    try
      while not fqKunde.Eof
      do begin
        try
          if (fqKunde.FieldByName('Nummer').AsInteger <= 0)
          then begin
            ManageInfo(Format( cKeinImport + 'Kunde-Nummer "%d" ist ungültig!',
                              [fqKunde.FieldByName('Nummer').AsInteger,
                               fqKunde.FieldByName('Firma').AsString]), cIsFehler);
            continue;
          end;

          if (mKunde.LoadKunde(fqKunde.FieldByName('Nummer').AsInteger))
          and not Ueberschreiben
          then begin
            ManageInfo(Format(cKeinImport + 'Kunde-Nummer "%d" -> %s --- ist schon vorhanden!',
                             [fqKunde.FieldByName('Nummer').AsInteger,
                              fqKunde.FieldByName('Firma').AsString]), cIsFehler);
            continue;
          end;

          FillChar(mLadisKunde, SizeOf(mLadisKunde), 0);
          mLadisKunde := mKunde.LadisKunde;
          mLadisKunde.Nummer := fqKunde.FieldByName('Nummer').AsInteger;
          mLadisKunde.Deaktiviert := fqKunde.FieldByName('Deaktiviert').AsInteger;

          Sonstig.SetStr(fqKunde.FieldByName('Firma').AsString,
                         mLadisKunde.Firma,
                         Length(fqKunde.FieldByName('Firma').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('KKuerzel').AsString,
                         mLadisKunde.KKuerzel,
                         Length(fqKunde.FieldByName('KKuerzel').AsString));

          mLadisKunde.Sprache := fqKunde.FieldByName('Sprache').AsInteger;
          mLadisKunde.Mwstkz := fqKunde.FieldByName('Mwstkz').AsInteger;
          mLadisKunde.FibuKuNr := fqKunde.FieldByName('FibuKundenNummer').AsInteger;

          Sonstig.SetStr(fqKunde.FieldByName('Zusatz1').AsString,
                         mLadisKunde.Zusatz1,
                         Length(fqKunde.FieldByName('Zusatz1').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Zusatz2').AsString,
                         mLadisKunde.Zusatz2,
                         Length(fqKunde.FieldByName('Zusatz2').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('KStrasse').AsString,
                         mLadisKunde.KStrasse,
                         Length(fqKunde.FieldByName('KStrasse').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Ort').AsString,
                         mLadisKunde.Ort,
                         Length(fqKunde.FieldByName('Ort').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Plz').AsString,
                         mLadisKunde.Plz,
                         Length(fqKunde.FieldByName('Plz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Postfach').AsString,
                         mLadisKunde.Postfach,
                         Length(fqKunde.FieldByName('Postfach').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('PostfachPlz').AsString,
                         mLadisKunde.PostfachPlz,
                         Length(fqKunde.FieldByName('PostfachPlz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('LandKz').AsString,
                         mLadisKunde.LandKz,
                         Length(fqKunde.FieldByName('LandKz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Rechnungadresse_Firma').AsString,
                         mLadisKunde.Rechnungadresse.Firma,
                         Length(fqKunde.FieldByName('Rechnungadresse_Firma').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Rechnungadresse_Zusatz').AsString,
                         mLadisKunde.Rechnungadresse.Zusatz,
                         Length(fqKunde.FieldByName('Rechnungadresse_Zusatz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Rechnungadresse_Strasse').AsString,
                         mLadisKunde.Rechnungadresse.Strasse,
                         Length(fqKunde.FieldByName('Rechnungadresse_Strasse').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Rechnungadresse_LandKz').AsString,
                         mLadisKunde.Rechnungadresse.LandKz,
                         Length(fqKunde.FieldByName('Rechnungadresse_LandKz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Rechnungadresse_Plz').AsString,
                         mLadisKunde.Rechnungadresse.Plz,
                         Length(fqKunde.FieldByName('Rechnungadresse_Plz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Rechnungadresse_Ort').AsString,
                         mLadisKunde.Rechnungadresse.Ort,
                         Length(fqKunde.FieldByName('Rechnungadresse_Ort').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Berichtadresse_Firma').AsString,
                          mLadisKunde.Berichtadresse.Firma,
                          Length(fqKunde.FieldByName('Berichtadresse_Firma').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Berichtadresse_Zusatz').AsString,
                         mLadisKunde.Berichtadresse.Zusatz,
                         Length(fqKunde.FieldByName('Berichtadresse_Zusatz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Berichtadresse_Strasse').AsString,
                         mLadisKunde.Berichtadresse.Strasse,
                         Length(fqKunde.FieldByName('Berichtadresse_Strasse').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Berichtadresse_LandKz').AsString,
                         mLadisKunde.Berichtadresse.LandKz,
                         Length(fqKunde.FieldByName('Berichtadresse_LandKz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Berichtadresse_Plz').AsString,
                         mLadisKunde.Berichtadresse.Plz,
                         Length(fqKunde.FieldByName('Berichtadresse_Plz').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Berichtadresse_Ort').AsString,
                         mLadisKunde.Berichtadresse.Ort,
                         Length(fqKunde.FieldByName('Berichtadresse_Ort').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Telefon').AsString,
                         mLadisKunde.Telefon,
                         Length(fqKunde.FieldByName('Telefon').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('eMail').AsString,
                         mLadisKunde.eMail,
                         Length(fqKunde.FieldByName('eMail').AsString));

          GlimsAnsprechPartner.LadeKundeAnsprechpartner(fqKunde.FieldByName('GLIMS_ClientId').AsInteger,mLadisKunde);
          mKunde.LadisKunde := mLadisKunde;

          if (mKunde.SaveKunde = TSaveAction.svaNeu)
          then ManageInfo(Format(cImportiert + 'Kunde-Nummer %d --- %s! ' + cNeuerDatenSatz,
                                 [fqKunde.FieldByName('Nummer').AsInteger,
                                  fqKunde.FieldByName('Firma').AsString]),
                          not cIsFehler)
          else ManageInfo(Format(cImportiert + 'Kunde-Nummer %d --- %s! ' + cUeberschrieben,
                                [fqKunde.FieldByName('Nummer').AsInteger,
                                 fqKunde.FieldByName('Firma').AsString]),
                          not cIsFehler);

          Delete(fqKunde.FieldByName('SiteID').AsInteger,
                 fqKunde.FieldByName('GLIMS_ClientId').AsInteger);
        finally
          fqKunde.Next;
        end;
      end; // while
    finally
      FreeAndNil(mKunde);
    end;
  except
    on E : Exception do
      ManageInfo(E.Message, cIsFehler);
  end;
end;

procedure TGLimsKunde.Import;
begin
  DoImport;
end;

procedure TGLimsKunde.LockFailPrc(Sender: TObject; const aInfo: string);
var
  mLadisKunde : KundenType;
begin
  if (not Assigned(fProblemListe.FindByKundeNr(fqKunde.FieldByName('Nummer').AsInteger))) then
  begin
    FillChar(mLadisKunde, SizeOf(mLadisKunde),0);
    mLadisKunde.Nummer := fqKunde.FieldByName('Nummer').AsInteger;
    fProblemListe.Add(TKunde.Create(mLadisKunde));
    ManageInfo(Format('Kunden %d -> Recordlock besteht - Versuche die Daten beim nächsten Import einzulesen!',[fqKunde.FieldByName('Nummer').AsInteger]), not cIsFehler);
  end;
end;

procedure TGLimsKunde.OpenImportKunden;
begin
  fqKunde.Open;
end;

procedure TGLimsKunde.PrepImport;
begin
  fProblemListe.Clear;
end;

procedure TGLimsKunde.PrepWhereKundeNr(aSql: TStringlistEx);
begin
  aSql.Add('and PiNr = :PiNr');
end;



end.
