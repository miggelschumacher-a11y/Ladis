unit uGLimsKunde;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uGLims, Data.DB, Data.Win.ADODB, uStringlistEx, uGlimsAnsprechpartner, uKunde;

type
  TGLimsKunde = class(TGlims, IGLimsImport)
  private
    fD_Proc: TADOStoredProc;
    IU_KundeToMatch: TADOStoredProc;
    fSelectKundeSql: TStringlistEx;
    fqFindUpload: TADOQuery;
    fqKunde: TADOQuery;
    fAnsprechpartner: TGlimsAnsprechPartner;
    procedure OpenImportKunden;
    procedure LockFailPrc(Sender: TObject; const aInfo: string); override;
    procedure PrepWhereKundeNr(aSql: TStringlistEx);
  protected
    fProblemListe: TKundenListe;
    procedure PrepImport; override;
    function GetStartzeit: TDateTime; stdcall;
    procedure SetStartzeit(Value: TDateTime); stdcall;
  public
    constructor Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer); reintroduce;
    destructor Destroy; override;
    procedure Delete(aGLIMS_SiteID: integer; const aGLIMS_ClientId: Integer);
    procedure Import; stdcall;
    procedure Execute; override;
    function FindUploadedKunde(aGLIMS_SiteID, aGLIMS_ClientId: integer; var aLadisKundeNr: Integer): Boolean;
    class function StaticFindUploadedKunde(aConnection: TAdoConnection; aGLIMS_SiteID, aGLIMS_ClientId: integer; var aLadisKundeNr: Integer): Boolean; static;
    procedure LogKundeToMatch(aGLIMS_SiteID, aGLIMS_ClientId, aKundeNr: integer; aDatum: TDateTime);
    class procedure StaticLogKundeToMatch(aConnection: TAdoConnection; aGLIMS_SiteID, aGLIMS_ClientId, aKundeNr: integer; aDatum: TDateTime); static;
    property GlimsAnsprechpartner: TGlimsAnsprechPartner read fAnsprechpartner;
  end;


implementation

uses
  Typen, Sonstig, dDB;

{
*************************************************************************************************************************************************************************************************************************************************** TGLimsKunde ****************************************************************************************************************************************************************************************************************************************************
}
constructor TGLimsKunde.Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection, aMsgWin, aUeberschreiben,'Kunde',aSiteID);
  fImportTabelle := 'TOLaDIS_Kunden_V';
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
  fSelectKundeSql.Add(', Notizen');
  fSelectKundeSql.Add(', Internet');
  fSelectKundeSql.Add(', Sperrflag');
  fSelectKundeSql.Add(', RabattProzent_Alt');
  fSelectKundeSql.Add(', SkontoTage');
  fSelectKundeSql.Add(', SkontoProzent');
  fSelectKundeSql.Add(', NettoTage');
  fSelectKundeSql.Add(', RgLand');
  fSelectKundeSql.Add(', UmstId');
  fSelectKundeSql.Add(', FaktuNotizen');
  fSelectKundeSql.Add(', PruefberichtNotizen ');
  fSelectKundeSql.Add(', ProbeneingangNotizen');
  fSelectKundeSql.Add(', UmstIdAltern');
  fSelectKundeSql.Add(', FaktuNotizen2');
  fSelectKundeSql.Add(', PaNotizen');
  fSelectKundeSql.Add(', ProbLagerZeit');
  fSelectKundeSql.Add(', RabattProzent_Neu');
  fSelectKundeSql.Add(', KundeInformiert');
  fSelectKundeSql.Add(', InterCompanyKz');
  fSelectKundeSql.Add(', Sonderkz1');
  fSelectKundeSql.Add('FROM TOLaDIS_Kunden_V');
  fSelectKundeSql.Add('where SiteID = :SiteID');

  fqKunde := TADOQuery.Create(nil);
  fqKunde.Connection := fConnectionPtr;
  fqKunde.Sql.Assign(fSelectKundeSql);
  fqKunde.Prepared := true;
  // Ansprechpartner bekommt als Parameter die DB-Connection.
//  fAnsprechpartner := TGlimsAnsprechPartner.CreateMitParaDB(aMsgWin, aUeberschreiben, fDB);
  fProblemListe := TKundenListe.Create();

  fD_Proc := TADOStoredProc.Create(nil);
  fD_Proc.Connection := fConnectionPtr;
  fD_Proc.ProcedureName := 'D_TOLaDIS_Kunden_V';
  fD_Proc.Parameters.Refresh;

  IU_KundeToMatch := TADOStoredProc.Create(nil);
  IU_KundeToMatch.Connection :=  fConnectionPtr;
  IU_KundeToMatch.ProcedureName := 'IU_Kunden2Match_V';
  IU_KundeToMatch.Parameters.Refresh;

  fqFindUpload := TADOQuery.Create(nil);
  fqFindUpload.Connection := fConnectionPtr;
  fqFindUpload.Sql.Add('SELECT Nummer');
  fqFindUpload.Sql.Add('FROM Kunden2Match_V');
  fqFindUpload.Sql.Add('where SiteID = :SiteID');
  fqFindUpload.Sql.Add('and GFL_CLientId = :GLIMS_ClientId');
end;

destructor TGLimsKunde.Destroy;
begin
  FreeAndNil(IU_KundeToMatch);
  FreeAndNil(fqFindUpload);
  FreeAndNil(fD_Proc);
  FreeAndNil(fProblemListe);
//  FreeAndNil(fAnsprechpartner);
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
  mZeitpunkt: TDateTime;
begin
  OpenImportKunden;
  mKunde := TKunde.CreateSimple;
  try
    mZeitpunkt := now;
    while not fqKunde.Eof
    do begin
      try
        try
          if (fqKunde.FieldByName('Nummer').AsInteger <= 0)
          then raise EGLimsImport.CreateFmt(cKeinImport + 'Kunde-Nummer "%d" ist ungültig!',
                                            [fqKunde.FieldByName('Nummer').AsInteger,
                                             fqKunde.FieldByName('Firma').AsString]);
          // Kunde in Ladis suchen
          if (mKunde.LoadKunde(fqKunde.FieldByName('Nummer').AsInteger))
          and not Ueberschreiben
          then raise EGLimsImport.CreateFmt(cKeinImport + 'Kunde-Nummer "%d" -> %s --- ist schon vorhanden!',
                                           [fqKunde.FieldByName('Nummer').AsInteger,
                                            fqKunde.FieldByName('Firma').AsString]);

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
                         mLadisKunde.BeLand, // .Berichtadresse.LandKz,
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

          Sonstig.SetStr(fqKunde.FieldByName('Notizen').AsString,
                         mLadisKunde.Notizen,
                         Length(fqKunde.FieldByName('Notizen').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('Internet').AsString,
                         mLadisKunde.Internet,
                         Length(fqKunde.FieldByName('Internet').AsString));

          mLadisKunde.Sperrflag := fqKunde.FieldByName('Sperrflag').AsInteger;
//          mLadisKunde.RabattProzent_Alt := fqKunde.FieldByName('RabattProzent_Alt').AsInteger;
          mLadisKunde.SkontoTage := fqKunde.FieldByName('SkontoTage').AsInteger;
          mLadisKunde.SkontoProzent := fqKunde.FieldByName('SkontoProzent').AsInteger;
          mLadisKunde.NettoTage := fqKunde.FieldByName('NettoTage').AsInteger;

          Sonstig.SetStr(fqKunde.FieldByName('RgLand').AsString,
                         mLadisKunde.RgLand,
                         Length(fqKunde.FieldByName('RgLand').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('UmstId').AsString,
                         mLadisKunde.UmstId,
                         Length(fqKunde.FieldByName('UmstId').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('FaktuNotizen').AsString,
                         mLadisKunde.FaktuNotizen,
                         Length(fqKunde.FieldByName('FaktuNotizen').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('PruefberichtNotizen').AsString,
                         mLadisKunde.PruefberichtNotizen,
                         Length(fqKunde.FieldByName('PruefberichtNotizen').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('ProbeneingangNotizen').AsString,
                         mLadisKunde.ProbeneingangNotizen,
                         Length(fqKunde.FieldByName('ProbeneingangNotizen').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('UmstIdAltern').AsString,
                         mLadisKunde.UmstIdAltern,
                         Length(fqKunde.FieldByName('UmstIdAltern').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('FaktuNotizen2').AsString,
                         mLadisKunde.FaktuNotizen2,
                         Length(fqKunde.FieldByName('FaktuNotizen2').AsString));

          Sonstig.SetStr(fqKunde.FieldByName('PaNotizen').AsString,
                         mLadisKunde.PaNotizen,
                         Length(fqKunde.FieldByName('PaNotizen').AsString));

          mLadisKunde.ProbLagerZeit := fqKunde.FieldByName('ProbLagerZeit').AsInteger;
          mLadisKunde.RabattProzent_Neu := fqKunde.FieldByName('RabattProzent_Neu').AsFloat;

          Sonstig.SetStr(fqKunde.FieldByName('KundeInformiert').AsString,
                         mLadisKunde.KundeInformiert,
                         Length(fqKunde.FieldByName('KundeInformiert').AsString));

          mLadisKunde.InterCompanyKz := fqKunde.FieldByName('InterCompanyKz').AsInteger;
          mLadisKunde.Sonderkz1 := fqKunde.FieldByName('Sonderkz1').AsInteger;

//          GlimsAnsprechPartner.LadeKundeAnsprechpartner(fqKunde.FieldByName('GLIMS_ClientId').AsInteger,mLadisKunde);
          mKunde.LadisKunde := mLadisKunde;

          if (mKunde.SaveKunde = TSaveAction.svaNeu)
          then ManageInfo(Format('Kunde -- ' + cImportiert + 'Nummer %d --- %s! ' + cNeuerDatenSatz,
                                 [fqKunde.FieldByName('Nummer').AsInteger,
                                  fqKunde.FieldByName('Firma').AsString]))
          else ManageInfo(Format('Kunde -- ' + cImportiert + 'Nummer %d --- %s! ' + cUeberschrieben,
                                [fqKunde.FieldByName('Nummer').AsInteger,
                                 fqKunde.FieldByName('Firma').AsString]));

          LogKundeToMatch(fqKunde.FieldByName('SiteID').AsInteger,
                          fqKunde.FieldByName('GLIMS_ClientId').AsInteger,
                          mKunde.LadisKunde.Nummer,
                          now);
        except
          on E : Exception
          do ManageError(E.Message,
                         fqKunde.FieldByName('SiteID').AsInteger,
                         '', // GlimsSchema
                         0,  // GlimsSampleNr
                         0,  // GlimsTestNr
                         fqKunde.FieldByName('GLIMS_ClientId').AsInteger,
                         mZeitpunkt, //aImportDatetime
                         1,  // ImportFail0
                         fImportTabelle,
                         0,  // AnalyseNr
                         '', // PiNr
                         0,  // ULfd
                         0   // ParaNr
                     );
        end; // except
      finally
        Delete(fqKunde.FieldByName('SiteID').AsInteger,
               fqKunde.FieldByName('GLIMS_ClientId').AsInteger);

        fqKunde.Next;
      end;

    end; // while
  finally
    FreeAndNil(mKunde);
  end;
end;

function TGLimsKunde.FindUploadedKunde(aGLIMS_SiteID, aGLIMS_ClientId: integer; var aLadisKundeNr: Integer): Boolean;
begin
  fqFindUpload.Close;
  fqFindUpload.Parameters.ParamByName('SiteID').Value := aGLIMS_SiteID;
  fqFindUpload.Parameters.ParamByName('GLIMS_ClientId').Value := aGLIMS_ClientId;
  fqFindUpload.Open;

  if(fqFindUpload.IsEmpty = false)
  then begin
    result := true;
    aLadisKundeNr := fqFindUpload.FieldByName('Nummer').AsInteger;
  end
  else result := false;

  fqFindUpload.Close;
end;

function TGLimsKunde.GetStartzeit: TDateTime;
begin
  result := StartZeit;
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
    ManageInfo(Format('Kunden %d -> Recordlock besteht - Versuche die Daten beim nächsten Import einzulesen!',[fqKunde.FieldByName('Nummer').AsInteger]));
  end;
end;

procedure TGLimsKunde.LogKundeToMatch(aGLIMS_SiteID, aGLIMS_ClientId, aKundeNr: integer; aDatum: TDateTime);
begin
  IU_KundeToMatch.Parameters.ParamByName('@SiteID').Value := aGLIMS_SiteID;
  IU_KundeToMatch.Parameters.ParamByName('@GFL_CLientId').Value := aGLIMS_ClientId;
  IU_KundeToMatch.Parameters.ParamByName('@Nummer').Value := aKundeNr;
  IU_KundeToMatch.Parameters.ParamByName('@UploadOn').Value := aDatum;
  IU_KundeToMatch.ExecProc;
end;

procedure TGLimsKunde.OpenImportKunden;
begin
  DoSiteID(fqKunde);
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

procedure TGLimsKunde.SetStartzeit(Value: TDateTime);
begin
  Startzeit := Value;
end;

class function TGLimsKunde.StaticFindUploadedKunde(aConnection: TAdoConnection; aGLIMS_SiteID, aGLIMS_ClientId: integer; var aLadisKundeNr: Integer): Boolean;
var
  mGLimsKunde: TGLimsKunde;
begin
  mGLimsKunde:= TGLimsKunde.Create(aConnection,
                                   0, //MsgWin
                                   false, // Ueberschreiben
                                   aGLIMS_ClientId);
  try
    result := mGLimsKunde.FindUploadedKunde(aGLIMS_SiteID, aGLIMS_ClientId, aLadisKundeNr);
  finally
    mGLimsKunde.Free;
  end;
end;

class procedure TGLimsKunde.StaticLogKundeToMatch(aConnection: TAdoConnection; aGLIMS_SiteID, aGLIMS_ClientId, aKundeNr: integer; aDatum: TDateTime);
var
  mGLimsKunde: TGLimsKunde;
begin
  mGLimsKunde:= TGLimsKunde.Create(aConnection,
                                   0, //MsgWin
                                   false, // Ueberschreiben
                                   aGLIMS_ClientId);
  try
    mGLimsKunde.LogKundeToMatch(aGLIMS_SiteID, aGLIMS_ClientId, aKundeNr, aDatum);
  finally
    mGLimsKunde.Free;
  end;
end;



end.
