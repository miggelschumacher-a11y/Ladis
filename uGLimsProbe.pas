unit uGLimsProbe;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uGlims,
  uStringlistEx, Data.DB, Data.Win.ADODB, Typen, uProbe,uGlimsProbeBasis;

type
  TGLimsProbe = class(TGlimsProbeBasis, IGLimsImport)
  private
    fSelectSql: TStringlistEx;
    fqGlimsProbe: TADOQuery;
    fD_Proc: TADOStoredProc;
    fPiListe: TStringlistEx;
    function OpenImportProben: Boolean;
  public
    constructor Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer); reintroduce;
    destructor Destroy; override;
    procedure Import; stdcall;
    procedure Execute; override;
    procedure Delete(aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer);
  end;


implementation

uses
  Sonstig, uConvertDatum, Calls, uGlimsProbePruefauftrag, dPerformanceInfo,
  uException, dGlimsLog, dDB;

{
*************************************************************************************************************************************************************************************************************************************************** TGLimsProbe ****************************************************************************************************************************************************************************************************************************************************
}
constructor TGLimsProbe.Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection,
                   aMsgWin,
                   aUeberschreiben,
                   aSiteID);
  fImportTitel := 'Probe';
  fSelectSql := TStringlistEx.Create;
  fSelectSql.Add('SELECT');
  fSelectSql.Add(' SiteID');
  fSelectSql.Add(',GLIMS_Schema');
  fSelectSql.Add(',GLIMS_SampleNumber');
  fSelectSql.Add(',ChangedOn');
  fSelectSql.Add(',PiNr');
  fSelectSql.Add(',PIDat');
  fSelectSql.Add(',PILfd');
  fSelectSql.Add(',KundenNummer0');
  fSelectSql.Add(',KundenNummer1');
  fSelectSql.Add(',KundenNummer2');
  fSelectSql.Add(',KopieNr');
  fSelectSql.Add(',StrukturKey');
  fSelectSql.Add(',Abgeschlossen');
  fSelectSql.Add(',Gesamtergebnis');
  fSelectSql.Add(',VorlaeufigKz');
  fSelectSql.Add(',PVDat');
  fSelectSql.Add(',PVLfd');
  fSelectSql.Add(',Reserve1');
  fSelectSql.Add(',ErfassKz');
  fSelectSql.Add(',ProbenEingang');
  fSelectSql.Add(',VerfallDat');
  fSelectSql.Add(',EingangPer');
  fSelectSql.Add(',Verpackung');
  fSelectSql.Add(',Anzahl');
  fSelectSql.Add(',Temperatur');
  fSelectSql.Add(',Sicherung');
  fSelectSql.Add(',Sichtpruefung');
  fSelectSql.Add(',Infos');
  fSelectSql.Add(',Produkt');
  fSelectSql.Add(',Charge1');
  fSelectSql.Add(',Charge2');
  fSelectSql.Add(',Probenentnahme');
  fSelectSql.Add(',TerminDat');
  fSelectSql.Add(',TerminZeit');
  fSelectSql.Add(',IntFirma');
  fSelectSql.Add(',IntLandKz');
  fSelectSql.Add(',LagerraumKz');
  fSelectSql.Add(',HerkunftslandKz');
  fSelectSql.Add(',IntKopierGrund');
  fSelectSql.Add(',PaBemerkung');
  fSelectSql.Add(',Siegelnummer');
  fSelectSql.Add(',Probenlagerzeit');
  fSelectSql.Add(',Historie');
  fSelectSql.Add(',VersenderLand');
  fSelectSql.Add('FROM TOLaDIS_Proben_V');
  fSelectSql.Add('where SiteID = :SiteID');
  fImportTabelle := 'TOLaDIS_Proben_V';

  fqGlimsProbe := TADOQuery.Create(nil);
  fqGlimsProbe.Connection := aConnection;
  fqGlimsProbe.CursorType := TCursorType.ctOpenForwardOnly;
  fqGlimsProbe.Sql.Assign(fSelectSql);
  fqGlimsProbe.Prepared := true;
  fPiListe := TStringlistEx.Create();

  fD_Proc := TADOStoredProc.Create(nil);
  fD_Proc.Connection := aConnection;
  fD_Proc.ProcedureName := 'D_TOLaDIS_Proben_V';
  fD_Proc.Parameters.Refresh;
end;

destructor TGLimsProbe.Destroy;
begin
  FreeAndNil(fD_Proc);
  FreeAndNil(fPiListe);
  fqGlimsProbe.Free;
  fSelectSql.Free;
  inherited Destroy;
end;

procedure TGLimsProbe.Delete(aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber: Integer);
begin
  fD_Proc.Parameters.ParamByName('@GLIMS_SiteID').Value := aGLIMS_SiteID;
  fD_Proc.Parameters.ParamByName('@GLIMS_Schema').Value := aGLIMS_Schema;
  fD_Proc.Parameters.ParamByName('@GLIMS_SampleNumber').Value := aGLIMS_SampleNumber;
  fD_Proc.ExecProc;
end;

procedure TGLimsProbe.Execute;
var
  mProbe : TProbe;
  mLadisProbe : ProbenType;
  mKuSatz : KundenType;
  I: Integer;
  mPiStr : string;
  mSaveAction : TSaveAction;
  mGlimsProbePruefauftrag : TGlimsProbePruefauftrag;
  mFehler: TStringList;
  mZeitpunkt: TDateTime;
  mCanDelete: Boolean;
begin
  mSaveAction := TSaveAction.svaNone;
//  mFehler:= TStringList.create;
  try
    mZeitpunkt := now;
    OpenImportProben;
    while not fqGlimsProbe.Eof do
    begin
      mCanDelete := false;
      FillChar(mLadisProbe, SizeOf(mLadisProbe), 0);
      mProbe := TProbe.Create;
      try
        // LadisProbe des Objects initialisieren.
        mProbe.LadisProbe := mLadisProbe;
        try
          if (fqGlimsProbe.FieldByName('PiLfd').AsInteger <= 0)
          then raise EGLimsImport.CreateFmt( cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Feld "PiLfd" (%d) ist ungültig!',
                                            [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                             fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                                             fqGlimsProbe.FieldByName('PiLfdr').AsInteger]);

          mLadisProbe.PIDat := TConvertDatum.Static_DbDateStrToInt(fqGlimsProbe.FieldByName('PiDat').AsString);
          mLadisProbe.PILfd := fqGlimsProbe.FieldByName('PiLfd').AsInteger;
          mPiStr := GetPiKey(mLadisProbe.PIDat, mLadisProbe.PILfd);

          if(Trim(mPiStr) <> Trim(fqGlimsProbe.FieldByName('PiNr').AsString))
          then raise EGLimsImport.Create(
              MakeInfo(Format('Ermittelte PI "%s" aus den Import-Daten (PiDat, PiLfd) ist ungleich der PI "%s" aus Import-Daten  (PiNr)!',[mPiStr,fqGlimsProbe.FieldByName('PiNr').AsString]),
                       fqGlimsProbe.FieldByName('SiteID').AsInteger,
                       fqGlimsProbe.FieldByName('GLIMS_Schema').AsString,
                       fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsInteger,
                       0 // GLIMS_Test-Nr. gibt es hier nicht
                       ));

          if (Trim(fqGlimsProbe.FieldByName('Produkt').AsString) = '')
          then raise EGLimsImport.Create(MakeInfo(Format('PI "%s" --- Feld "Produkt" ist nicht gesetzt!',[mPiStr]),
                                                   fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                                   fqGlimsProbe.FieldByName('GLIMS_Schema').AsString,
                                                   fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsInteger,
                                                   0 // GLIMS_Test-Nr. gibt es hier nicht
                                                   ));

          ManageInfo(Format('Prüfe Probe -> PI%s',[mPiStr]));

          // Gibt es die Probe in Ladis schon?
          if mProbe.LoadProbe(mPiStr) then
          begin
            // Es gibt die Probe in Ladis schon.
            // Ueberschreiben erlaubt?
            if not Ueberschreiben
            // Ueberschreiben ist nicht erlaubt.
            then begin
              mCanDelete := true;
              raise EGLimsImport.CreateFmt(cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Probe mit PI "%s" ist schon vorhanden!',
                                          [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                           fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,mPiStr]);
            end;

           { TODO -cGLIMS : Ist die richtige PI geladen worden? }
            if(mProbe.GetPI <> fqGlimsProbe.FieldByName('PiNr').AsString)
            then begin

//              raise EGLimsImport.Create(
//              MakeInfo(Format('"PI" %s -> Die aus Ladis geladene PI (%s) ist falsch!',[mProbe.GetPI,fqGlimsProbe.FieldByName('PiNr').AsString]),
//                       fqGlimsProbe.FieldByName('SiteID').AsInteger,
//                       fqGlimsProbe.FieldByName('GLIMS_Schema').AsString,
//                       fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsInteger,
//                       0 // GLIMS_Test-Nr. gibt es hier nicht
//                       ));
            end;
            // mLadisProbe mit dem in Ladis gefundenen Werten fuellen.
            mLadisProbe := mProbe.LadisProbe;
          end;

          if (Trim(fqGlimsProbe.FieldByName('VersenderLand').AsString) = '')
          then raise EGLimsImport.CreateFmt(cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" Sample-No. %s -> Feld "VersenderLand" ist nicht gesetzt!',
                                           [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                           fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                                           fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsString]);

          LoadKunde(KundenNrVz.ReadInt(fqGlimsProbe.FieldByName('KundenNummer0').AsInteger),mKuSatz);
          if(mKuSatz.Nummer = 0)
          then raise EGLimsImport.CreateFmt( cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" Sample-No. %s -> Kunde-Nr. %d nicht in Ladis gefunden!',
                                            [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                             fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                                             fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsString,
                                             fqGlimsProbe.FieldByName('KundenNummer0').AsInteger]);

          Sonstig.SetStr(fqGlimsProbe.FieldByName('StrukturKey').AsString,
                         mLadisProbe.StrukturKey,
                         SizeOf(mLadisProbe.StrukturKey));

          if(Valr(mLadisProbe.StrukturKey) = 0)
          then raise EGLimsImport.CreateFmt( cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" Sample-No. %s -> Feld "StrukturKey" (%s) ist ungültig!',
                                            [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                             fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                                             fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsString,
                                             fqGlimsProbe.FieldByName('StrukturKey').AsString]);

          // Ab hier mLadisProbe mit den Werten aus der DB fuellen.
          // Der Record PruefAuftrag von mLadisProbe wird nicht beschrieben!
          mLadisProbe.KundenNummer0 := fqGlimsProbe.FieldByName('KundenNummer0').AsInteger;
          mLadisProbe.KundenNummer1 := fqGlimsProbe.FieldByName('KundenNummer1').AsInteger;
          mLadisProbe.KundenNummer2 := fqGlimsProbe.FieldByName('KundenNummer2').AsInteger;
          mLadisProbe.KopieNr := fqGlimsProbe.FieldByName('KopieNr').AsInteger;

          mLadisProbe.Abgeschlossen := fqGlimsProbe.FieldByName('Abgeschlossen').AsInteger;
          mLadisProbe.Gesamtergebnis := fqGlimsProbe.FieldByName('Gesamtergebnis').AsInteger;
          mLadisProbe.VorlaeufigKz := fqGlimsProbe.FieldByName('VorlaeufigKz').AsInteger;
          mLadisProbe.PVDat := TConvertDatum.Static_DbDateStrToInt(fqGlimsProbe.FieldByName('PVDat').AsString);
          mLadisProbe.PVLfd := fqGlimsProbe.FieldByName('PVLfd').AsInteger;
       //   mLadisProbe.Reserve := fqGlimsProbe.FieldByName('Reserve').AsInteger;
          mLadisProbe.ErfassKz := fqGlimsProbe.FieldByName('ErfassKz').AsInteger;
          mLadisProbe.ProbenEingang := TConvertDatum.Static_DbDateStrToInt(fqGlimsProbe.FieldByName('ProbenEingang').AsString);
          mLadisProbe.VerfallDat := TConvertDatum.Static_DbDateStrToInt(fqGlimsProbe.FieldByName('VerfallDat').AsString);
          mLadisProbe.EingangPer := fqGlimsProbe.FieldByName('EingangPer').AsInteger;
          mLadisProbe.Verpackung := fqGlimsProbe.FieldByName('Verpackung').AsInteger;

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Anzahl').AsString,
                         mLadisProbe.Anzahl,
                         SizeOf(mLadisProbe.Anzahl));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Temperatur').AsString,
                         mLadisProbe.Temperatur,
                         SizeOf(mLadisProbe.Temperatur));

          mLadisProbe.Sicherung := fqGlimsProbe.FieldByName('Sicherung').AsInteger;

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Sichtpruefung').AsString,
                         mLadisProbe.Sichtpruefung,
                         SizeOf(mLadisProbe.Sichtpruefung));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Infos').AsString,
                         mLadisProbe.Infos,
                         SizeOf(mLadisProbe.Infos));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Produkt').AsString,
                         mLadisProbe.Produkt,
                         SizeOf(mLadisProbe.Produkt));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Charge1').AsString,
                         mLadisProbe.Charge1,
                         SizeOf(mLadisProbe.Charge1));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Charge2').AsString,
                         mLadisProbe.Charge2,
                         SizeOf(mLadisProbe.Charge2));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Probenentnahme').AsString,
                         mLadisProbe.Probenentnahme,
                         SizeOf(mLadisProbe.Probenentnahme));

          mLadisProbe.TerminDat := TConvertDatum.Static_DbDateStrToInt(fqGlimsProbe.FieldByName('TerminDat').AsString);
          mLadisProbe.TerminZeit := TConvertDatum.Static_DbTimeStrToInt(fqGlimsProbe.FieldByName('TerminZeit').AsString);

          Sonstig.SetStr(fqGlimsProbe.FieldByName('IntFirma').AsString,
                         mLadisProbe.IntFirma,
                         SizeOf(mLadisProbe.IntFirma));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('IntLandKz').AsString,
                         mLadisProbe.IntLandKz,
                         SizeOf(mLadisProbe.IntLandKz));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('LagerraumKz').AsString,
                         mLadisProbe.LagerraumKz,
                         SizeOf(mLadisProbe.LagerraumKz));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('HerkunftslandKz').AsString,
                         mLadisProbe.HerkunftslandKz,
                         SizeOf(mLadisProbe.HerkunftslandKz));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('IntKopierGrund').AsString,
                         mLadisProbe.IntKopierGrund,
                         SizeOf(mLadisProbe.IntKopierGrund));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('PaBemerkung').AsString,
                         mLadisProbe.PaBemerkung,
                         SizeOf(mLadisProbe.PaBemerkung));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Siegelnummer').AsString,
                         mLadisProbe.Siegelnummer,
                         SizeOf(mLadisProbe.Siegelnummer));

          mLadisProbe.ProbLagerZeit := fqGlimsProbe.FieldByName('ProbenLagerZeit').AsInteger;

          Sonstig.SetStr(fqGlimsProbe.FieldByName('Historie').AsString,
                         mLadisProbe.Historie,
                         SizeOf(mLadisProbe.Historie));

          Sonstig.SetStr(fqGlimsProbe.FieldByName('VersenderLand').AsString,
                         mLadisProbe.VersenderLandKz,
                         SizeOf(mLadisProbe.VersenderLandKz));

          if (Strip(mLadisProbe.HerkunftslandKz) = '_')
          then mLadisProbe.HerkunftslandKz := mKuSatz.LandKz;

          mProbe.LadisProbe := mLadisProbe;
          mSaveAction := mProbe.SaveProbe;
          case mSaveAction of
            TSaveAction.svaNeu : ManageInfo(Format('Probe -- ' + cImportiert + '(Neu) PI %s',[mProbe.GetPI]));
            TSaveAction.svaUeberschrieben : ManageInfo('Probe -- ' + Format(cImportiert + '(Überschrieben) PI %s',[mProbe.GetPI]));
            else ManageInfo(Format(cImportiert + 'PI %s',[mProbe.GetPI]))
          end; //case

          // Jetzt noch mal kontrollieren, ob die Probe auch wirklich vorhanden ist.
          if not mProbe.LoadProbe(mPiStr)
          then begin
            // Die Probe ist nicht vorhanden.
            // Fehlermeldung erzeugen
            ManageError(Format(cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Die Probe wurde nach dem Speichern nicht in Ladis gefunden!',
                               [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                fqGlimsProbe.FieldByName('GlIMS_Schema').AsString]));
          end;//if

          mCanDelete := true;
        except
          on E : EGLimsImport
          do ManageError(E.Message,
                         fqGlimsProbe.FieldByName('SiteID').AsInteger,
                         fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                         fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsInteger,
                         0, // GLIMS_TestNumber
                         0, // ClientID
                         mZeitpunkt, //aImportDatetime
                         1,  // ImportFail0
                         fImportTabelle,
                         0, // AnalyseNr
                         fqGlimsProbe.FieldByName('PiNr').AsString,
                         0 , // Ulfd
                         0   // ParaNr
                     );
        end;//except
      finally
        mProbe.Free;

        if mCanDelete
        then Delete(fqGlimsProbe.FieldByName('SiteID').AsInteger,
                    fqGlimsProbe.FieldByName('GLIMS_Schema').AsString,
                    fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsInteger);

        fqGlimsProbe.Next;
        Sleep(TGlims.cPauseTime);
      end; //finally
    end; // while
  except
    on E : Exception
    do ManageError(E.Message);
  end;
end;

procedure TGLimsProbe.Import;
begin
//  ManageInfo('Proben-Import ist noch nicht freigegeben!', true);
//  exit;

  DoImport;
end;

function TGLimsProbe.OpenImportProben: Boolean;
begin
  DoSiteID(fqGlimsProbe);
  fqGlimsProbe.Open;
  result := not fqGlimsProbe.IsEmpty;
end;




end.
