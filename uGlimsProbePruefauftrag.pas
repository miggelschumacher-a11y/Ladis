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
    function OpenImportProbenPruefauftraege: Boolean;
    procedure LockFailPrc(Sender: TObject; const aInfo: string); override;
  public
    constructor Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean); reintroduce;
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
  end;


implementation

uses
  uAnalyse, uConvertDatum, Calls, dGlimsLog, dPerformanceInfo, uException,
  uPrognose, Funktion, uKunde, uPrognoseDB, uPerformanceInfo, Sonstig;

{
********************************************************************************************************************************************************************************************************************************************* TGlimsProbePruefauftrag **********************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsProbePruefauftrag.Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean);
begin
  inherited Create(aConnectionString, aMsgWin, aUeberschreiben);
  fImportTitel := 'Pruefauftrag';
  fImportProtHeader := 'Pruefauftrag';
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
//  LadisSaveToFile(fPruefauftragSQL);

  fqGlimsPruefauftrag := TADOQuery.Create(nil);
  fqGlimsPruefauftrag.Connection := fDB;
  fqGlimsPruefauftrag.Sql.Assign(fPruefauftragSQL);
  fqGlimsPruefauftrag.Prepared := true;
end;

destructor TGlimsProbePruefauftrag.Destroy;
begin
  FreeAndNil(fqGlimsPruefauftrag);
  FreeAndNil(fPruefauftragSQL);
  inherited Destroy;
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
  mProbe : TProbe;
  mLadisProbe : ProbenType;
  mProbenIdent : TProbenIdent;
  s : string;
  mUlfd: Integer;
  mPiStr: string;
  mSaveAction : TSaveAction;
  I: Integer;
  mLadisMitarbeiter,
  mGLIMS_MitarbeiterNr: Integer;
  mProbenListe: TProbenListe;
  mKuSatz: KundenType;
  mProbenIstNeu: Boolean;
  mPrognoseDB : TPrognoseDB;
  mLadisAnalyse: AnalyseType;
  mAnalyse: TAnalyse;
begin
  mProbe := nil;
  mGLIMS_MitarbeiterNr:= 0;  // TODO : GLIMS_MitarbeiterNr
  mLadisMitarbeiter := 0;

  if not OpenImportProbenPruefauftraege
  then exit;

  mPrognoseDB := TPrognoseDB.Create(fDB.ConnectionString);
  mProbenListe:= TProbenListe.Create;
  try
    fqGlimsPruefauftrag.First;
    while (not fqGlimsPruefauftrag.Eof) do
    begin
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


        if ((fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger < 1)or(fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger > 30))
        then raise EGLimsImport.Create(MakeInfo(Format('Feld "Ulfd" (%d) ist ungültig!',[fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger]),
                                       fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));

        ManageInfo('Prüfe Probe-Prüfauftrag-Analyse -> Ulfd ' + fqGlimsPruefauftrag.FieldByName('Ulfd').AsString, not cIsFehler);

        if (fqGlimsPruefauftrag.FieldByName('Art').AsInteger <= 0)
        then raise EGLimsImport.Create(MakeInfo(Format('Feld "Art" (%d) ist ungültig!',[fqGlimsPruefauftrag.FieldByName('Art').AsInteger]),
                                       fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));


        // Gibt es in Ladis eine Analyse mit der Nummer?
        if (not TAnalyse.StaticAnalyseExists(fqGlimsPruefauftrag.FieldByName('Art').AsInteger, not cPartialSearch))
        // Es gibt in Ladis keine Analyse mit der Nummer.
        then raise EGLimsImport.Create(MakeInfo(Format('Feld "Art" (%d) nicht gefunden!',[fqGlimsPruefauftrag.FieldByName('Art').AsInteger]),
                                       fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_Schema').AsString,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger));

        FillChar(mLadisProbe,SizeOf(mLadisProbe),0);
        mPiStr := TProbe.Static_GetPI(TProbe.StaticExtractPiDat(fqGlimsPruefauftrag.FieldByName('PiNr').AsString),
                                      TProbe.StaticExtractPiLfd(fqGlimsPruefauftrag.FieldByName('PiNr').AsString));

        if not TProbe.StaticProbeExists(mPiStr)
        then raise EGLimsImport.CreateFmt(cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Probe mit PI "%s" ist nicht vorhanden!',
                                         [fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,mPiStr]);

        if not fProbenIdentListe.FindSatz(fqGlimsPruefauftrag.FieldByName('PiNr').AsLargeInt,
                                          fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger)
        then begin
          // Freigabe erfolgt mit fProbenIdentListe.clear oder fProbenIdentListe.Free
          mProbenIdent := TProbenIdent.Create;
          mProbenIdent.PI := fqGlimsPruefauftrag.FieldByName('PiNr').AsLargeInt;
          mProbenIdent.Ulfd := fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger;
          fProbenIdentListe.Add(mProbenIdent);
        end; //if
      except
        on E: EGLimsImport
        do ManageInfo(E.Message, cIsFehler);
      end; //try
      fqGlimsPruefauftrag.Next;
    end;//while

    for I := 0 to fProbenIdentListe.Count-1 do
    begin
      try
        fqGlimsPruefauftrag.Filtered := false;
        // DB-Daten mit der PI und Ulfd des aktuellen Eintrags aus fProbenIdentListe filtern.
        fqGlimsPruefauftrag.Filter := Format('(PiNr = %s and Ulfd = %d)',[IntToStr(fProbenIdentListe[i].PI), fProbenIdentListe[i].Ulfd]);
        fqGlimsPruefauftrag.Filtered := true;
        fqGlimsPruefauftrag.First;

        mPiStr := fqGlimsPruefauftrag.FieldByName('PiNr').AsString;

        if not mProbenListe.FindFirst(mPiStr,mProbe)
        then begin
          mProbe := TProbe.Create;
          mProbenIstNeu := true;
        end
        else mProbenIstNeu := False;

//        mProbe := TProbe.Create;
//        mProbenListe.Add(mProbe);
        try
          // Gibt es die Probe in Ladis?
          if not mProbe.LoadProbe(mPiStr) then
          begin
            // Es gibt die Probe nicht Ladis.
            raise EGLimsImport.CreateFmt(cKeinImport + 'Probe SiteID/GlIMS_Schema "%d/%s" -> Probe mit PI "%s" ist nicht vorhanden!',
                                        [fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                         fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,mPiStr]);
          end;
          // mLadisProbe mit dem in Ladis gefundenen Werten fuellen.
          // mLadisProbe := mProbe.LadisProbe;

          while not fqGlimsPruefauftrag.eof do
          begin
            mUlfd := fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger;
            // Ab hier werden die Daten jetzt in "mLadisProbe.PruefAuftrag" eingetragen.
            // Die anderen Proben-Daten werden nicht ueberschrieben.
            mLadisProbe.PruefAuftrag[mUlfd].Art := fqGlimsPruefauftrag.FieldByName('Art').AsInteger;
            mLadisProbe.PruefAuftrag[mUlfd].PaNr := fqGlimsPruefauftrag.FieldByName('PaNr').AsInteger;
            mLadisProbe.PruefAuftrag[mUlfd].PBDat := TConvertDatum.Static_DbDateStrToInt(fqGlimsPruefauftrag.FieldByName('PBDat').AsString);
            mLadisProbe.PruefAuftrag[mUlfd].PBLfd := fqGlimsPruefauftrag.FieldByName('PBLfd').AsInteger;
            mLadisProbe.PruefAuftrag[mUlfd].ULfd := fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger;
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
            fqGlimsPruefauftrag.Next;
          end;// while
          mProbe.LadisProbe := mLadisProbe;

//          mSaveAction := mProbe.SaveProbe;
//          case mSaveAction of
//            TSaveAction.svaNeu : ManageInfo(Format(cImportiert + '(Neu) PI %s',[mProbe.GetPI]), not cIsFehler);
//            TSaveAction.svaUeberschrieben : ManageInfo(Format(cImportiert + ' Probe-Prüfaufträge (Überschrieben) PI %s',[mProbe.GetPI]), not cIsFehler);
//            else ManageInfo(Format(cImportiert + 'PI %s',[mProbe.GetPI]), not cIsFehler)
//          end; //case
//
          // GLIMS-Probe-Log
          try
            TGlimsLog.StaticEvalPI_Log(self.fDB.ConnectionString,
                                       fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('GLIMS_TestNumber').AsInteger,
                                       fqGlimsPruefauftrag.FieldByName('PiNr').AsString,
                                       fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger);
          except
            on E : Exception do
              raise EGLimsImport.Create(MakeInfo(E.Message,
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
              TPerformanceInfoData.StaticEvalGlimsEintrag(self.fDB.ConnectionString,
                                                          fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                                          fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                                                          fqGlimsPruefauftrag.FieldByName('GLIMS_SampleNumber').AsInteger,
                                                          mGLIMS_MitarbeiterNr,
                                                          now,
                                                          fqGlimsPruefauftrag.FieldByName('PiNr').AsLargeInt,
                                                          fqGlimsPruefauftrag.FieldByName('Art').AsInteger,
                                                          fqGlimsPruefauftrag.FieldByName('Ulfd').AsInteger,
                                                          cPerformanceInfoStatus[TPerformanceInfoStatus.pfiNeu],// aStatus
                                                          StrToDateTime(TConvertDatum.cMinDateTime), // aAbschlussDatum
                                                          StrToDateTime(TConvertDatum.cMinDateTime), // aAbschlussZeitpunkt
                                                          StrToDateTime(TConvertDatum.cMinDateTime), // aErstellZeitpunktPB
                                                          StrToDateTime(TConvertDatum.cMinDateTime), // aDruckZeitpunktPBS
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
                                                          StrToDateTime(TConvertDatum.cMinDateTime), // aVersandZeitpunkt
                                                          StrToDateTime(TConvertDatum.cMinDateTime), // aFertigFuerVersandZeitpunkt
                                                          '', // aVersandZeitpunktWer
                                                          '', // aAbschlussZeitpunktWer
                                                          fqGlimsPruefauftrag.FieldByName('PaNr').AsInteger,
                                                          now, // aGLIMS_ImportiertWann
                                                          mLadisMitarbeiter);
            finally
              mAnalyse.Free;
            end;

            FillChar(mKuSatz, SizeOf(mKuSatz),0);
            { TODO : Ist im Feld "FuerKunde" die Kundennummer ? }
            GetKunde(fqGlimsPruefauftrag.FieldByName('FuerKunde').AsInteger, mKuSatz);
            // Fuer die Prognose
            if not Assigned(mProbe.KundenListe.FindByKundeNr(mKusatz.Nummer))
            then mProbe.KundenListe.Add(TKunde.Create(mKuSatz));
            // Nur neue Proben in die Liste aufnehmen
            if mProbenIstNeu
            then mProbenListe.Add(mProbe);
          except
            on E : EGLIMS_MitarbeiterNrNichtGefunden
            do begin
              raise EGLimsImport.CreateFmt( 'Probe SiteID/GlIMS_Schema "%d/%s" GLIMS-MitarbeiterNr. %d -> GLIMS-Mitarbeiter-Nr. ist keinem Ladis-Benutzer zugeordnet!',
                                          [fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                           fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                                           fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger,
                                           mGLIMS_MitarbeiterNr]);
            end;

            on E : ELadisMitarbeiterNrNichtGefunden
            do begin
              raise EGLimsImport.CreateFmt( 'Probe SiteID/GlIMS_Schema "%d/%s" GLIMS-MitarbeiterNr. %d -> Ladis-Mitarbeiter-Nr. ist nicht gesetzt!',
                                          [fqGlimsPruefauftrag.FieldByName('SiteID').AsInteger,
                                           fqGlimsPruefauftrag.FieldByName('GlIMS_Schema').AsString,
                                           fqGlimsPruefauftrag.FieldByName('P_ULfd').AsInteger,
                                           mGLIMS_MitarbeiterNr]);
            end;
          end;

          fqGlimsPruefauftrag.First;
          while not fqGlimsPruefauftrag.IsEmpty
          do fqGlimsPruefauftrag.Delete;

        finally
          if not mProbenListe.FindFirst(mPiStr,mProbe)
          and mProbenIstNeu
          then mProbe.Free;
        end;
      except
        on E : EGLimsImport do
        begin
          ManageInfo(E.Message, cIsFehler);
        end;
      end;
    end; //for

    for I := 0 to mProbenListe.Count-1
    do begin
      mSaveAction := mProbenListe[i].SaveProbe;
      case mSaveAction of
        TSaveAction.svaNeu : ManageInfo(Format(cImportiert + '(Neu) PI %s',[mProbenListe[i].GetPI]), not cIsFehler);
        TSaveAction.svaUeberschrieben : ManageInfo(Format(cImportiert + ' Probe-Prüfaufträge (Überschrieben) PI %s',[mProbenListe[i].GetPI]), not cIsFehler);
        else ManageInfo(Format(cImportiert + 'PI %s',[mProbenListe[i].GetPI]), not cIsFehler)
      end; //case

      mProbenListe[i].LoadProbe(mProbenListe[i].GetPI);
      // Prognose berechnen
      TPrognose.StaticDoPrognose(mProbenListe[i],
                                 mLadisMitarbeiter,
                                 // Im normalen Gebrauch von Ladis werden nach der Berechnung der Prognose
                                 // die Daten per Message an einem Thread vom Typ TPrognoseDB übergeben, der diese dann in die Datenbank einträgt.
                                 // Hier wird eine anonyme Methode verwendet, um die Datenbankeinträge auszuführen.
                                 // Diese Methode ist ein optionaler Parameter.
                                 // Das heißt, wenn sie gesetzt ist, werden keine Daten an einen Thread übergeben.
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
    end;

  finally
    mProbenListe.Clear;
    fProbenIdentListe.clear;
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
    ManageInfo(Format('PI %d - Probe-Pruefauftrag - Probensatz -> Recordlock besteht - Versuche die Daten beim nächsten Import einzulesen!',[fqGlimsPruefauftrag.FieldByName('PiNr').AsInteger]), not cIsFehler);
  end;
end;

function TGlimsProbePruefauftrag.OpenImportProbenPruefauftraege: Boolean;
begin
  fqGlimsPruefauftrag.Open;
  result := not fqGlimsPruefauftrag.IsEmpty;
end;



end.
