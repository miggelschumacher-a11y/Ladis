unit uGlimsProbePruefauftrag;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uGlims, uStringlistEx, Data.DB, Data.Win.ADODB, Typen, uProbe, uPruefSatz,
  uGlimsProbeBasis;

type
  TGlimsProbePruefauftrag = class(TGlimsProbeBasis, IGLimsImport)
  private
    fPruefauftragSQL: TStringlistEx;
    fqGlimsPruefauftrag: TADOQuery;
    fD_Proc: TADOStoredProc;
    function OpenImportProbenPruefauftraege: Boolean;
    procedure LockFailPrc(Sender: TObject; const aInfo: string); override;
  public
    constructor Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer); reintroduce;
    destructor Destroy; override;
    procedure Import; overload; stdcall;
    {{
    Laedt alle Daten fuer die Proben-Pruefauftraege aus der DB.
    Sie werden geprueft und wenn alles ok ist, in eine Liste gesammelt,ueber die dann
    die jeweilige Probe aus Ladis geladen wird.
    Der Datensatz MUSS in Ladis vorhanden sein!
    Es werden nur die Proben-Pruefauftraege gefuellt.
    Dann wird der Datensatz zurueckgeschrieben.
    Erfolgreich importierte Daten werden zum Schluß aus der DB gelöscht.
    }
    procedure Execute; override;
    procedure Delete(aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber, aULfd: Integer);
  end;


implementation

uses
  uAnalyse, uConvertDatum, Calls, dGlimsLog, dPerformanceInfo, uException,dDB,
  uPrognose, Funktion, uKunde, uPrognoseDB, uPerformanceInfo, Sonstig;

{
********************************************************************************************************************************************************************************************************************************************* TGlimsProbePruefauftrag **********************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsProbePruefauftrag.Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection,
                   aMsgWin,
                   aUeberschreiben,
                   aSiteID);
  fImportTitel := 'Probe-Pruefauftrag';
//  fImportProtHeader := 'Pruefauftrag';
  fPruefauftragSQL := TStringlistEx.Create();

  fPruefauftragSQL.Add('SELECT SiteID');
  fPruefauftragSQL.Add('      ,GLIMS_Schema');
  fPruefauftragSQL.Add('      ,GLIMS_SampleNumber');
  fPruefauftragSQL.Add('      ,GLIMS_TestNumber');
  fPruefauftragSQL.Add('      ,PINr');
  fPruefauftragSQL.Add('      ,P_ULfd');
  fPruefauftragSQL.Add('      ,Art');
  fPruefauftragSQL.Add('      ,PaNr');
  fPruefauftragSQL.Add('      ,PBDat');
  fPruefauftragSQL.Add('      ,PBLfd');
  fPruefauftragSQL.Add('      ,ULfd');
  fPruefauftragSQL.Add('      ,Status');
  fPruefauftragSQL.Add('      ,PruefErgebnis');
  fPruefauftragSQL.Add('      ,Abgesendet');
  fPruefauftragSQL.Add('      ,FibuAusgegeben_');
  fPruefauftragSQL.Add('      ,FuerKunde');
  fPruefauftragSQL.Add('      ,NachuntersuchNr');
  fPruefauftragSQL.Add('      ,WennDannTabNr');
  fPruefauftragSQL.Add('      ,TerminDat');
  fPruefauftragSQL.Add('      ,TerminZeit');
  fPruefauftragSQL.Add('      ,TempSnr');
  fPruefauftragSQL.Add('      ,ABSent');
  fPruefauftragSQL.Add('      ,StatusLabor');
  fPruefauftragSQL.Add('      ,FuerKundeZ1');
  fPruefauftragSQL.Add('      ,FuerKundeZ2');
  fPruefauftragSQL.Add('      ,Genehmigt');
  fPruefauftragSQL.Add('      ,ZusatzPB4KundNr');
  fPruefauftragSQL.Add('  FROM TOLaDIS_Probe_Pruefauftrag_V');
  fPruefauftragSQL.Add('where SiteID = :SiteID');
//  LadisSaveToFile(fPruefauftragSQL);
  fImportTabelle := 'TOLaDIS_Probe_Pruefauftrag_V';

  fqGlimsPruefauftrag := TADOQuery.Create(nil);
  fqGlimsPruefauftrag.Connection := aConnection;
  fqGlimsPruefauftrag.CursorType := TCursorType.ctOpenForwardOnly;
  fqGlimsPruefauftrag.Sql.Assign(fPruefauftragSQL);
  fqGlimsPruefauftrag.Prepared := true;

  fD_Proc := TADOStoredProc.Create(nil);
  fD_Proc.Connection := aConnection;
  fD_Proc.ProcedureName := 'D_TOLaDIS_Probe_Pruefauftrag_V';
  fD_Proc.Parameters.Refresh;
end;

destructor TGlimsProbePruefauftrag.Destroy;
begin
  FreeAndNil(fD_Proc);
  FreeAndNil(fqGlimsPruefauftrag);
  FreeAndNil(fPruefauftragSQL);
  inherited Destroy;
end;

procedure TGlimsProbePruefauftrag.Delete(aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber, aULfd: Integer);
begin
  fD_Proc.Parameters.ParamByName('@GLIMS_SiteID').Value := aGLIMS_SiteID;
  fD_Proc.Parameters.ParamByName('@GLIMS_Schema').Value := aGLIMS_Schema;
  fD_Proc.Parameters.ParamByName('@GLIMS_SampleNumber').Value := aGLIMS_SampleNumber;
  fD_Proc.Parameters.ParamByName('@GLIMS_TestNumber').Value := aGLIMS_TestNumber;
  fD_Proc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fD_Proc.ExecProc;
end;

{{
Laedt alle Daten fuer die Proben-Pruefauftraege aus der DB.
Sie werden geprueft und wenn alles ok ist, in eine Liste gesammelt,ueber die dann
die jeweilige Probe aus Ladis geladen wird.
Der Datensatz MUSS in Ladis vorhanden sein!
Es werden nur die Proben-Pruefauftraege gefuellt.
Dann wird der Datensatz zurueckgeschrieben.
Erfolgreich importierte Daten werden zum Schluß aus der DB gelöscht.
}
procedure TGlimsProbePruefauftrag.Execute;
const
  cPartialSearch = true;
var
  mPtrProbe : TProbe;
  mLadisProbe : ProbenType;
  s : string;
  mUlfd: Integer;
  mPiStr: string;
  mSaveAction : TSaveAction;
  I: Integer;
  mLadisMitarbeiter,
  mGLIMS_MitarbeiterNr: Integer;
  mProbenListe: TProbenListe;
  mKuSatz: KundenType;
  mPrognoseDB : TPrognoseDB;
  mLadisAnalyse: AnalyseType;
  mAnalyse: TAnalyse;
  mZeitpunkt: TDateTime;
  mCanDelete: Boolean;
begin
  mPtrProbe := nil;
  mGLIMS_MitarbeiterNr:= 0;  // TODO : GLIMS_MitarbeiterNr
  mLadisMitarbeiter := 0;
  mZeitpunkt := now;

  if not OpenImportProbenPruefauftraege
  then exit;

  mPrognoseDB := TPrognoseDB.Create(fConnectionPtr);
  mProbenListe:= TProbenListe.Create;
  try
    fqGlimsPruefauftrag.First;
    while (not fqGlimsPruefauftrag.Eof) do
    begin
      mCanDelete := true;
      try
        try
        { TODO : GLIMS-Mitarbeiter-Nr prüfen }
  //  if not mGLIMS_MitarbeiterNrGefunden
  //  then begin
  //    mFehler:= TStringlist.Create;
  //    try
  //      mFehler.Add(Format('GLIMS_SiteID: %d',[aGLIMS_SiteID]));
  //      mFehler.Add(Format('GLIMS_Schema: %s',[aGLIMS_Schema]));
  //      mFehler.Add(Format('GLIMS_SampleNumber: %d',[aGLIMS_SampleNumber]));
  //      mFehler.Add('');
  //      mFehler.Add('GLIMS-Mitarbeiter-Nr. nicht gefunden!');
  //      raise EGLIMS_MitarbeiterNrNichtGefunden.Create(mFehler.Text);
  //    finally
  //      mFehler.Free;
  //    end;
  //  end;//if

          mPiStr := TProbe.Static_GetPI(TProbe.StaticExtractPiDat(fqGlimsPruefauftrag.FieldByName('PiNr').AsString),
                                        TProbe.StaticExtractPiLfd(fqGlimsPruefauftrag.FieldByName('PiNr').AsString));

          if not TProbe.StaticProbeExists(mPiStr)
          then begin
            mCanDelete := false;
            ManageError(MakeInfo(Format( 'PI %s nicht in Ladis gefunden!',[fqGlimsPruefauftrag.FieldByName('PiNr').AsString]) + #13#10 +
                                         'Der Prüfauftrag kann nicht importiert werden, weil die dazugehörige Probe nicht in Ladis vorhanden ist.'+#13#10+
                                         'Der Import-Datensatz wird nicht gelöscht, so dass er importiert werden kann, wenn die entsprechende Probe in Ladis gefunden werden kann',
                                         fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));
            Continue;
          end;//if

          if ((fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger < 1)or(fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger > 30))
          then raise EGLimsImport.Create(MakeInfo(Format('Feld "P_ULfd" (%d) ist ungültig!',[fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger]),
                                         fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));

          ManageInfo(Format('Prüfe PI%s Probe-Prüfauftrag-Analyse -> P_Ulfd %s ',[mPiStr,fqGlimsPruefauftrag.FieldByName('P_ULfd').AsString]));

          if (fqGlimsPruefauftrag.FieldByName('Art').AsInteger <= 0)
          then raise EGLimsImport.Create(MakeInfo(Format('Feld "Art" (%d) ist ungültig!',[fqGlimsPruefauftrag.FieldByName('Art').AsInteger]),
                                         fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));


            // Gibt es in Ladis eine Analyse mit der Nummer?
          if (not TAnalyse.StaticAnalyseExists(fqGlimsPruefauftrag.FieldByName('Art').AsInteger, not cPartialSearch))
          // Es gibt in Ladis keine Analyse mit der Nummer.
          then begin
            mCanDelete := false;
            ManageError(MakeInfo(Format( 'Analyse %s nicht in Ladis gefunden!',[fqGlimsPruefauftrag.FieldByName('Art').AsString]) + #13#10 +
                                         'Der Prüfauftrag kann nicht importiert werden, weil die dazugehörige Analyse nicht in Ladis vorhanden ist.'+#13#10+
                                         'Der Import-Datensatz wird nicht gelöscht, so dass er importiert werden kann, wenn die entsprechende Probe in Ladis gefunden werden kann',
                                         fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));
            Continue;
          end;//if

//          then raise EGLimsImport.Create(MakeInfo(Format('PI%s --- Analyse %d nicht gefunden!',[mPiStr, fqGlimsPruefauftrag.FieldByName('Art').AsInteger]),
//                                         fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
//                                         fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
//                                         fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
//                                         fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));

//          then raise EGLimsImport.CreateFmt(cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Probe mit PI "%s" ist nicht vorhanden!',
//                                           [fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
//                                            fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,mPiStr]);

          // Jede PI nur einmal in die Liste
          if not mProbenListe.FindFirst(mPiStr, mPtrProbe)
          then begin
            mPtrProbe := TProbe.Create;
            FillChar(mLadisProbe,SizeOf(mLadisProbe),0);
            mLadisProbe.PIDat := TProbe.StaticExtractPiDat(fqGlimsPruefauftrag.FieldByName('PiNr').AsString);
            mLadisProbe.PILfd := TProbe.StaticExtractPiLfd(fqGlimsPruefauftrag.FieldByName('PiNr').AsString);
            mPtrProbe.LadisProbe := mLadisProbe;
            mProbenListe.Add(mPtrProbe);
            // Probe aus Ladis laden.
            mPtrProbe.LoadProbe(mPtrProbe.GetPI);
            // mLadisProbe mit dem in Ladis gefundenen Werten fuellen.
            mLadisProbe := mPtrProbe.LadisProbe;
          end;//if

          mUlfd := fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger;
          // Ab hier werden die Daten jetzt in "mLadisProbe.PruefAuftrag" eingetragen.
          // Die anderen Proben-Daten werden nicht ueberschrieben.
          mLadisProbe.PruefAuftrag[mUlfd].Art := fqGlimsPruefauftrag.FieldByName('Art').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].PaNr := fqGlimsPruefauftrag.FieldByName('PaNr').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].PBDat := TConvertDatum.Static_DbDateStrToInt(fqGlimsPruefauftrag.FieldByName('PBDat').AsString);
          mLadisProbe.PruefAuftrag[mUlfd].PBLfd := fqGlimsPruefauftrag.FieldByName('PBLfd').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].ULfd := fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].Status := fqGlimsPruefauftrag.FieldByName('Status').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].PruefErgebnis := fqGlimsPruefauftrag.FieldByName('PruefErgebnis').AsInteger;
    //      GesamtErgebnis? fqGlimsPruefauftrag.FieldByName('GesamtErgebnis').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].Abgesendet := fqGlimsPruefauftrag.FieldByName('Abgesendet').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].FibuAusgegeben_ := fqGlimsPruefauftrag.FieldByName('FibuAusgegeben_').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].FuerKunde := fqGlimsPruefauftrag.FieldByName('FuerKunde').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].NachuntersuchNr := fqGlimsPruefauftrag.FieldByName('NachuntersuchNr').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].WennDannTabNr := fqGlimsPruefauftrag.FieldByName('WennDannTabNr').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].TerminDat:= TConvertDatum.Static_DbDateStrToInt(fqGlimsPruefauftrag.FieldByName('TerminDat').AsString);
          mLadisProbe.PruefAuftrag[mUlfd].TerminZeit := TConvertDatum.Static_DbTimeStrToInt(fqGlimsPruefauftrag.FieldByName('TerminZeit').AsString);
          mLadisProbe.PruefAuftrag[mUlfd].TempSnr := fqGlimsPruefauftrag.FieldByName('TempSnr').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].ABSent := fqGlimsPruefauftrag.FieldByName('ABSent').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].StatusLabor := fqGlimsPruefauftrag.FieldByName('StatusLabor').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].Genehmigt := fqGlimsPruefauftrag.FieldByName('Genehmigt').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].FuerKunde := fqGlimsPruefauftrag.FieldByName('FuerKundeZ1').AsInteger;
          mLadisProbe.PruefAuftrag[mUlfd].ZusatzPB4KundNr :=fqGlimsPruefauftrag.FieldByName('ZusatzPB4KundNr').AsInteger;
          { TODO : POA fehlt  in Import-Daten fuer Pruefauftrag }
          // POA ? mLadisProbe.PruefAuftrag[mUlfd].POA := fqGlimsPruefauftrag.FieldByName('PaNr').AsInteger;

          // GLIMS-Probe-Log
          try
            TGlimsLog.StaticEvalPI_Log(fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('PiNr').AsString,
                                       fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger);
          except
            on E : Exception
            do raise EGLimsImport.Create(MakeInfo(E.Message,
                                                  fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                                  fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
                                                  fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                                  fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));
          end;

          // PerformanceInfo
          try
            FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);
            mAnalyse := TAnalyse.Create(mLadisAnalyse);
            try
              mAnalyse.LoadAnalyse(fqGlimsPruefauftrag.FieldByName('Art').AsInteger, False);
              TPerformanceInfoData.StaticEvalGlimsEintrag(fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                                          fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                                                          fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                                          mGLIMS_MitarbeiterNr,
                                                          now,
                                                          fqGlimsPruefauftrag.FieldByName('PiNr').AsLargeInt,
                                                          fqGlimsPruefauftrag.FieldByName('Art').AsInteger,
                                                          fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger,
                                                          cPerformanceInfoStatus[TPerformanceInfoStatus.pfiNeu],// aStatus
                                                          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aAbschlussDatum
                                                          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aAbschlussZeitpunkt
                                                          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aErstellZeitpunktPB
                                                          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aDruckZeitpunktPBS
                                                          Strip(mAnalyse.LadisAnalyse.Oberbegriff), // aBezeichnung
                                                          0, // aGeloescht
                                                          0, // aMenge,
                                                          0, // aEinzelpreis,
                                                          0, // aRabattPreis,
                                                          0, // aGesamtNetto,
                                                          0, // aGesamtBrutto
                                                          0, // aRabattProzentNeu
                                                          0, // aMwstPrz
                                                          0, // aPaketNr,
                                                          0, // aPaketSubNr
                                                          fqGlimsPruefauftrag.FieldByName('FuerKunde').AsInteger,
                                                          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aVersandZeitpunkt
                                                          StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr), // aFertigFuerVersandZeitpunkt
                                                          '', // aVersandZeitpunktWer
                                                          '', // aAbschlussZeitpunktWer
                                                          fqGlimsPruefauftrag.FieldByName('PaNr').AsInteger,
                                                          now, // aGLIMS_ImportiertWann
                                                          mLadisMitarbeiter,
                                                          fConnectionPtr);

//const aConnectionString: string; aGLIMS_SiteID: Integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_MitarbeiterNr: Integer; aDatum: TDateTime;
//aPI: Int64;
//aAnalyseNr,
//aULfdNr: integer;
//const aStatus: string;
//aAbschlussDatum,
//aAbschlussZeitpunkt,
//aErstellZeitpunktPB,
//aDruckZeitpunktPBS: TDateTime;
//const aBezeichnung: string;
//aGeloescht: Integer;
//aMenge,
//aEinzelpreis,
//aRabattPreis,
//aGesamtNetto,
//aGesamtBrutto: Extended;
//    aRabattProzentNeu, aMwstPrz: Double; aPaketNr, aPaketSubNr, aKundeNr: Integer;
//    aVersandZeitpunkt,
//    aFertigFuerVersandZeitpunkt: TDateTime;
//    const aVersandZeitpunktWer, aAbschlussZeitpunktWer: string;
//    aPA: Integer;
//    aGLIMS_ImportiertWann: TDateTime;
//    const aHinweisPA, aHinweisPI: string; var aLadisMitarbeiterNr: Integer): Boolean;

            finally
              mAnalyse.Free;
            end;

            FillChar(mKuSatz, SizeOf(mKuSatz),0);
            { TODO : Ist im Feld "FuerKunde" die Kundennummer ? }
            GetKunde(fqGlimsPruefauftrag.FieldByName('FuerKunde').AsInteger, mKuSatz);
            // Fuer die Prognose
            if not Assigned(mPtrProbe.KundenListe.FindByKundeNr(mKusatz.Nummer))
            then mPtrProbe.KundenListe.Add(TKunde.Create(mKuSatz));
          except
            on E : EGLIMS_MitarbeiterNrNichtGefunden
            do raise EGLimsImport.CreateFmt( 'Probe SiteID/GlIMS_Schema "%d/%s" GLIMS-MitarbeiterNr. %d -> GLIMS-Mitarbeiter-Nr. ist keinem Ladis-Benutzer zugeordnet!',
                                           [fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                            fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                                            fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger,
                                            mGLIMS_MitarbeiterNr]);

            on E : ELadisMitarbeiterNrNichtGefunden
            do raise EGLimsImport.CreateFmt( 'Probe SiteID/GlIMS_Schema "%d/%s" GLIMS-MitarbeiterNr. %d -> Ladis-Mitarbeiter-Nr. ist nicht gesetzt!',
                                           [fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                            fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                                            fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger,
                                            mGLIMS_MitarbeiterNr]);

            on E : Exception
            do raise Exception.Create(E.Message);
          end; // except

          mPtrProbe.LadisProbe := mLadisProbe;
        except
          on E : Exception
          do ManageError(E.Message,
                         fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                         fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                         fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                         fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger,
                         0, // ClientID
                         mZeitpunkt, //aImportDatetime
                         1,  // ImportFail0
                         fImportTabelle,
                         fqGlimsPruefauftrag.FieldByName('Art').AsInteger,
                         fqGlimsPruefauftrag.FieldByName('PiNr').AsString,
                         fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger,
                         0   // ParaNr
                     );
        end;//except
      finally
        if mCanDelete
        then  Delete(fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                     fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                     fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                     fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger,
                     fqGlimsPruefauftrag.FieldByName('P_Ulfd').AsInteger);

        fqGlimsPruefauftrag.Next;
        Sleep(TGlims.cPauseTime);
      end;
    end; //while

    for I := 0 to mProbenListe.Count - 1
    do begin
      mPtrProbe := mProbenListe[i];
      try
        mSaveAction := mPtrProbe.SaveProbe;
        case mSaveAction of
          TSaveAction.svaNeu : ManageInfo(Format('Probe-Prüfauftrag -- ' + cImportiert + '(Neu) PI %s',[mPtrProbe.GetPI]));
          TSaveAction.svaUeberschrieben : ManageInfo(Format('Probe-Prüfauftrag -- ' + cImportiert + '(Überschrieben) PI %s',[mPtrProbe.GetPI]));
          else ManageInfo(Format(cImportiert + 'PI %s',[mPtrProbe.GetPI]));
        end; //case

        // Prognose berechnen
        TPrognose.StaticDoPrognose(mPtrProbe,
                                   mLadisMitarbeiter,
                                   // Kein Prognose-Protokoll
                                   false,
                                   // Im normalen Gebrauch von Ladis werden nach der Berechnung der Prognose
                                   // die Daten per Message an einem Thread vom Typ TPrognoseDB übergeben, der diese dann in die Datenbank einträgt.
                                   // Hier wird eine anonyme Methode verwendet, um die Datenbankeinträge auszuführen.
                                   // Diese Methode ist ein optionaler Parameter.
                                   // Das heißt, wenn sie gesetzt ist, werden keine Daten an dem Thread übergeben.
                                   procedure(aPerformanceInfo: TPerformanceInfo)
                                   begin
                                     mPrognoseDB.SavePrognose( aPerformanceInfo.PI,
                                                               aPerformanceInfo.AnalyseNr,
                                                               aPerformanceInfo.Bezeichnung,
                                                               aPerformanceInfo.Einzelpreis,
                                                               aPerformanceInfo.GesamtBrutto,
                                                               aPerformanceInfo.GesamtNetto,
                                                               aPerformanceInfo.Menge,
                                                               aPerformanceInfo.MwstKz,
                                                               aPerformanceInfo.RabattPreis,
                                                               aPerformanceInfo.RabattPrz,
                                                               aPerformanceInfo.ULfdnr,
                                                               aPerformanceInfo.PaketNr,
                                                               aPerformanceInfo.PaketSubNr,
                                                               aPerformanceInfo.KundeNr,
                                                               aPerformanceInfo.MitarbeiterNr);
                                   end
                                   );
      except
        on E : Exception
        do ManageError(E.Message);
      end;//except
    end;//for
  finally
    mProbenListe.Clear;
    // Der Thread hat hier zwar keine Aufgabe,
    // aber er läuft und muss deshalb beendet werden.
    if Assigned(mPrognoseDB)
    then Main.ThreadBeenden(mPrognoseDB);
  end;
end;

procedure TGlimsProbePruefauftrag.Import;
begin
//
//ManageInfo('Probe-Prüfauftrag-Import ist noch nicht fertig!', true);
//exit;

  DoImport;
end;

procedure TGlimsProbePruefauftrag.LockFailPrc(Sender: TObject; const aInfo: string);
var
  mProbenIdent : TProbenIdent;
begin
  if not fProblemListe.FindPI(fqGlimsPruefauftrag.FieldByName('PiNr').AsInteger) then
  begin
    mProbenIdent := TProbenIdent.Create;
    mProbenIdent.PI := fqGlimsPruefauftrag.FieldByName('PiNr').AsInteger;
    fProblemListe.Add(mProbenIdent);
    ManageInfo(Format('PI %d - Probe-Pruefauftrag - Probensatz -> Recordlock besteht - Versuche die Daten beim nächsten Import einzulesen!',[fqGlimsPruefauftrag.FieldByName('PiNr').AsInteger]));
  end;
end;

function TGlimsProbePruefauftrag.OpenImportProbenPruefauftraege: Boolean;
begin
  DoSiteID(fqGlimsPruefauftrag);
  fqGlimsPruefauftrag.Open;
  result := not fqGlimsPruefauftrag.IsEmpty;
end;



end.
