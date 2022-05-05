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
    fPiListe: TStringlistEx;
    function OpenImportProben: Boolean;
  public
    constructor Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean); reintroduce;
    destructor Destroy; override;
    procedure Import; stdcall;
    procedure Execute; override;
  end;


implementation

uses
  Sonstig, uConvertDatum, Calls, uGlimsProbePruefauftrag, dPerformanceInfo,
  uException, dGlimsLog;

{
*************************************************************************************************************************************************************************************************************************************************** TGLimsProbe ****************************************************************************************************************************************************************************************************************************************************
}
constructor TGLimsProbe.Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean);
begin
  inherited Create(aConnectionString, aMsgWin, aUeberschreiben);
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

  fqGlimsProbe := TADOQuery.Create(nil);
  fqGlimsProbe.Connection := fDB;
  fqGlimsProbe.Sql.Assign(fSelectSql);
  fqGlimsProbe.Prepared := true;
  fPiListe := TStringlistEx.Create();
end;

destructor TGLimsProbe.Destroy;
begin
  FreeAndNil(fPiListe);
  fqGlimsProbe.Free;
  fSelectSql.Free;
  inherited Destroy;
end;

procedure TGLimsProbe.Execute;
var
  mProbe : TProbe;
  mLadisProbe : ProbenType;
  mKuSatz : KundenType;
  mDatum : TDateTime;
  I: Integer;
  mPiStr : string;
  mSaveAction : TSaveAction;
  mGlimsProbePruefauftrag : TGlimsProbePruefauftrag;
  mGLIMS_MitarbeiterNr: Integer;
begin
  mGLIMS_MitarbeiterNr:= 0;  // TODO : GLIMS_MitarbeiterNr
  mSaveAction := TSaveAction.svaNone;
  try
    OpenImportProben;
    while not fqGlimsProbe.Eof do
    begin
      FillChar(mLadisProbe, SizeOf(mLadisProbe), 0);
      mProbe := TProbe.Create;
      try
        // LadisProbe des Objects initialisieren.
        mProbe.LadisProbe := mLadisProbe;
        try
          if (fqGlimsProbe.FieldByName('PiLfd').AsInteger <= 0) then
          begin
            raise EGLimsImport.CreateFmt( cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Feld "PiLfd" (%d) ist ungültig!',
                                        [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                         fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                                         fqGlimsProbe.FieldByName('PiLfdr').AsInteger]);
          end;

          mLadisProbe.PIDat := TConvertDatum.Static_DbDateStrToInt(fqGlimsProbe.FieldByName('PiDat').AsString);
          mLadisProbe.PILfd := fqGlimsProbe.FieldByName('PiLfd').AsInteger;
          mPiStr := GetPiKey(mLadisProbe.PIDat, mLadisProbe.PILfd);
          ManageInfo(Format('Prüfe Probe -> PI%s',[mPiStr]), not cIsFehler);

          // Gibt es die Probe in Ladis schon?
          if mProbe.LoadProbe(mPiStr) then
          begin
            // Es gibt die Probe in Ladis schon.
            // Ueberschreiben erlaubt?
            if not Ueberschreiben then
              // Ueberschreiben ist nicht erlaubt.
              raise EGLimsImport.CreateFmt(cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Probe mit PI "%s" ist schon vorhanden!',
                                         [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                          fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,mPiStr]);
            // mLadisProbe mit dem in Ladis gefundenen Werten fuellen.
            mLadisProbe := mProbe.LadisProbe;
          end;

          if (Trim(fqGlimsProbe.FieldByName('VersenderLand').AsString) = '')then
          begin
            raise EGLimsImport.CreateFmt(cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Feld "VersenderLand" ist nicht gesetzt!',
                                        [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                         fqGlimsProbe.FieldByName('GlIMS_Schema').AsString]);
          end;

          // Ab hier mLadisProbe mit den Werten aus der DB fuellen.
          // Der Record PruefAuftrag von mLadisProbe wird nicht beschrieben!
          mLadisProbe.KundenNummer0 := fqGlimsProbe.FieldByName('KundenNummer0').AsInteger;
          mLadisProbe.KundenNummer1 := fqGlimsProbe.FieldByName('KundenNummer1').AsInteger;
          mLadisProbe.KundenNummer2 := fqGlimsProbe.FieldByName('KundenNummer2').AsInteger;
          mLadisProbe.KopieNr := fqGlimsProbe.FieldByName('KopieNr').AsInteger;

          Sonstig.SetStr(fqGlimsProbe.FieldByName('StrukturKey').AsString,
                         mLadisProbe.StrukturKey,
                         SizeOf(mLadisProbe.StrukturKey));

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

          if Strip(mLadisProbe.HerkunftslandKz) = '_' then
          begin
            GetKunde(mLadisProbe.KundenNummer0, mKuSatz);
            mLadisProbe.HerkunftslandKz := mKuSatz.LandKz;
          end;

          mSaveAction := mProbe.SaveProbe;
          case mSaveAction of
            TSaveAction.svaNeu :
            begin
              ManageInfo(Format(cImportiert + '(Neu) PI %s',[mProbe.GetPI]), not cIsFehler);
            end;

            TSaveAction.svaUeberschrieben :
            begin
              ManageInfo(Format(cImportiert + '(Überschrieben) PI %s',[mProbe.GetPI]), not cIsFehler);
            end;

            else
              ManageInfo(Format(cImportiert + 'PI %s',[mProbe.GetPI]), not cIsFehler)
          end; //case
          fqGlimsProbe.Delete;
        finally
          mProbe.Free;
        end;

        // PerformanceInfo
        try
          TPerformanceInfoData.StaticEvalGlimsEintrag(self.fDB.ConnectionString,
                                                      fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                                      fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                                                      fqGlimsProbe.FieldByName('GLIMS_SampleNumber').AsInteger,
                                                      mGLIMS_MitarbeiterNr
                                                      );
        except
          on E : EGLIMS_MitarbeiterNrNichtGefunden
          do begin
            raise EGLimsImport.CreateFmt( 'Probe SiteID/GlIMS_Schema "%d/%s" GLIMS-MitarbeiterNr. %d -> GLIMS-Mitarbeiter-Nr. ist keinem Ladis-Benutzer zugeordnet!',
                                        [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                         fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                                         fqGlimsProbe.FieldByName('PiLfdr').AsInteger,
                                         mGLIMS_MitarbeiterNr]);
          end;

          on E : ELadisMitarbeiterNrNichtGefunden
          do begin
            raise EGLimsImport.CreateFmt( 'Probe SiteID/GlIMS_Schema "%d/%s" GLIMS-MitarbeiterNr. %d -> Ladis-Mitarbeiter-Nr. ist nicht gesetzt!',
                                        [fqGlimsProbe.FieldByName('SiteID').AsInteger,
                                         fqGlimsProbe.FieldByName('GlIMS_Schema').AsString,
                                         fqGlimsProbe.FieldByName('PiLfdr').AsInteger,
                                         mGLIMS_MitarbeiterNr]);
          end;
        end;

      except
        on E : EGLimsImport do begin
          ManageInfo(E.Message, cIsFehler);
          fqGlimsProbe.Next;
        end;
      end;
    end; // while
  except
    on E : Exception do
      ManageInfo(E.Message, cIsFehler);
  end;
end;

procedure TGLimsProbe.Import;
begin
  ManageInfo('Proben-Import ist noch nicht freigegeben!', true);
  exit;

  DoImport;
end;

function TGLimsProbe.OpenImportProben: Boolean;
begin
  fqGlimsProbe.Open;
  result := not fqGlimsProbe.IsEmpty;
end;




end.
