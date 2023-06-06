unit uGlimsMesswert;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uGlims,
    System.Generics.Collections, uObjectList, uMesswerte,Data.DB, Data.Win.ADODB,Mvz,
    uStringlistEx, uProbe, uPruefSatz, System.Generics.Defaults, Typen, uMessageReceiver,
    uGlimsProbeBasis,uMesswertInfoDB,uGlimsPruef;

type
  TGlimsMesswert = class(TGlimsProbeBasis, IGLimsImport)
  private
    fGLIMS_Result_ID: Integer;
    fGLIMS_SampleNummer: Integer;
    fGLIMS_Schema: string;
    fD_Proc: TADOStoredProc;
    fGLIMS_TestNumber: Integer;
    fMesswert: TMesswert;
    fDeleteMesswertSql: TStringlistEx;
    fDeleteWhereMesswertSql: TStringlistEx;
    fSelectMesswertSql: TStringlistEx;
    fqDeleteGlimsMesswert: TADOQuery;
    fqGlimsMesswert: TADOQuery;
    fMesswertInfoDB: TMesswertInfoDB;
    fGlimsPruef: TGlimsPruef;
    procedure LoescheAusDB(aPI: int64; aULfd, aParaNr: integer);
    procedure PrepWherePI(aSql: TStringlistEx);
    procedure PrepWhereParaNr(aSql: TStringlistEx);
    procedure PrepWhereUlfd(aSql: TStringlistEx);
    procedure OpenImportMesswerte;
    procedure LockFailPrc(Sender: TObject; const aInfo: string); override;
  protected
    procedure CheckDataTypes(aDataset: TDataSet); override;
  public
    constructor Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer); reintroduce;
    destructor Destroy; override;
    procedure Delete(aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber, aGLIMS_Result_ID: Integer);
    procedure Import; stdcall;
    {{
    Laedt alle Daten fuer die Pruefsaetze aus der DB.
    Sie werden geprueft und wenn alles ok ist, in eine Liste gesammelt,ueber die dann
    der jeweilige Pruefsatz aus Ladis geladen wird.
    Der Datensatz MUSS in Ladis vorhanden sein!
    Es werden die Messwerte, die Beurteilung und die Zusatztexte gefuellt.
    Dann wird der Datensatz zurueckgeschrieben.
    Erfolgreich importierte Daten werden zum Schluß aus der DB gelöscht.
    }
    procedure Execute; override;
    property GLIMS_Result_ID: Integer read fGLIMS_Result_ID write fGLIMS_Result_ID;
    property GLIMS_SampleNummer: Integer read fGLIMS_SampleNummer write fGLIMS_SampleNummer;
    property GLIMS_Schema: string read fGLIMS_Schema write fGLIMS_Schema;
    property GLIMS_TestNumber: Integer read fGLIMS_TestNumber write fGLIMS_TestNumber;
    property Messwert: TMesswert read fMesswert write fMesswert;
  end;

implementation

uses
  Sonstig, uConvertDatum, Calls, uAnalyse, dDB;

{
************************************************************************************************************************************************************************************************************************************************** TGlimsMesswert **************************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsMesswert.Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection,
                   aMsgWin,
                   aUeberschreiben,
                   aSiteID);

  fImportTitel := 'Messwerte';
  fMesswert := TMesswert.Create();
  fSelectMesswertSql := TStringlistEx.Create();
  fSelectMesswertSql.Add('select ');
  fSelectMesswertSql.Add(' SiteID');
  fSelectMesswertSql.Add(',GLIMS_Schema');
  fSelectMesswertSql.Add(',GLIMS_SampleNumber');
  fSelectMesswertSql.Add(',GLIMS_TestNumber');
  fSelectMesswertSql.Add(',GLIMS_Result_ID');
  fSelectMesswertSql.Add(',PiNr');
  fSelectMesswertSql.Add(',ULfd');
  fSelectMesswertSql.Add(',ParaNr');
  fSelectMesswertSql.Add(',PANr');
  fSelectMesswertSql.Add(',Eingetragen');
  fSelectMesswertSql.Add(',Ergebnis');
  fSelectMesswertSql.Add(',FixListItem');
  fSelectMesswertSql.Add(',VarListItem');
  fSelectMesswertSql.Add(',WerListItem');
  fSelectMesswertSql.Add(',Wert');
  fSelectMesswertSql.Add(',MinWertGruen');
  fSelectMesswertSql.Add(',MaxWertGruen');
  fSelectMesswertSql.Add(',MinWertGelb');
  fSelectMesswertSql.Add(',MaxWertGelb');
  fSelectMesswertSql.Add(',MaxWertNn');
  fSelectMesswertSql.Add(',MaxWertNb');
  fSelectMesswertSql.Add(',Einheit');
  fSelectMesswertSql.Add(',DP');
  fSelectMesswertSql.Add(',EingetragenB');
  fSelectMesswertSql.Add(',Altern_Methode');
  fSelectMesswertSql.Add('FROM TOLadis_Messwert_Pruef_V');
  fSelectMesswertSql.Add('where SiteID = :SiteID');
  fImportTabelle := 'TOLadis_Messwert_Pruef_V';

  fqGlimsMesswert := TADOQuery.Create(nil);
  fqGlimsMesswert.Connection := aConnection;
//  fqGlimsMesswert.CursorXXType := TCursorType.ctOpenForwardOnly;
  fqGlimsMesswert.Prepared := true;
  fMesswertInfoDB := TMesswertInfoDB.Create();
  fMesswertInfoDB.LadeMesswerte(TMesswertInfoStatus.misInLadisEingetragen,[]);
  // DB-Connection wird uebergeben, damit beide DB-Aktionen unter der gleichen Transaktion laufen.
  fGlimsPruef := TGlimsPruef.CreateMitParaDB(aConnection,
                                             aMsgWin,
                                             aUeberschreiben,
                                             aSiteID);

  fDeleteMesswertSql := TStringlistEx.Create();
  fDeleteMesswertSql.Add('delete FROM TOLadis_Messwert_Pruef_V where 1=1');
  fDeleteWhereMesswertSql := TStringlistEx.Create();

  fqDeleteGlimsMesswert := TADOQuery.Create(nil);
  fqDeleteGlimsMesswert.SQL.AddStrings(fDeleteWhereMesswertSql);
  fqDeleteGlimsMesswert.Connection := aConnection;
  fqDeleteGlimsMesswert.Prepared := true;

  fD_Proc := TADOStoredProc.Create(nil);
  fD_Proc.Connection := aConnection;
  fD_Proc.ProcedureName := 'D_TOLadis_Messwert_Pruef_V';
  fD_Proc.Parameters.Refresh;
end;

destructor TGlimsMesswert.Destroy;
begin
  FreeAndNil(fD_Proc);
  FreeAndNil(fqDeleteGlimsMesswert);
  FreeAndNil(fDeleteWhereMesswertSql);
  FreeAndNil(fDeleteMesswertSql);
  FreeAndNil(fGlimsPruef);
  FreeAndNil(fMesswertInfoDB);
  FreeAndNil(fSelectMesswertSql);
  FreeAndNil(fqGlimsMesswert);
  FreeAndNil(fMesswert);
  inherited Destroy;
end;

procedure TGlimsMesswert.CheckDataTypes(aDataset: TDataSet);
begin
  inherited CheckDataTypes(aDataset);
  { TODO : Check-Datatypes }
//  CheckFieldIntDataType('');
end;

procedure TGlimsMesswert.Delete(aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber, aGLIMS_Result_ID: Integer);
begin
  fD_Proc.Parameters.ParamByName('@GLIMS_SiteID').Value := aGLIMS_SiteID;
  fD_Proc.Parameters.ParamByName('@GLIMS_Schema').Value := aGLIMS_Schema;
  fD_Proc.Parameters.ParamByName('@GLIMS_SampleNumber').Value := aGLIMS_SampleNumber;
  fD_Proc.Parameters.ParamByName('@GLIMS_TestNumber').Value := aGLIMS_TestNumber;
  fD_Proc.Parameters.ParamByName('@GLIMS_Result_ID').Value := aGLIMS_Result_ID;
  fD_Proc.ExecProc;
end;

{{
Laedt alle Daten fuer die Pruefsaetze aus der DB.
Sie werden geprueft und wenn alles ok ist, in eine Liste gesammelt,ueber die dann
der jeweilige Pruefsatz aus Ladis geladen wird.
Der Datensatz MUSS in Ladis vorhanden sein!
Es werden die Messwerte, die Beurteilung und die Zusatztexte gefuellt.
Dann wird der Datensatz zurueckgeschrieben.
Erfolgreich importierte Daten werden zum Schluß aus der DB gelöscht.
}
procedure TGlimsMesswert.Execute;
var
  I: Integer;
  mLadisPruefSatz: PruefType;
  mPruefSatz : TPruefSatz;
  mLadisAnalyse: AnalyseType;
  mLadisMessWerte : TLadisMesswerte;
  mLadisBestGrenzen: TLadisBestGrenzen;
  mProbenIdent : TProbenIdent;
  mSaveMessage : string;
  mPI_Key: string;
  mZeitpunkt: TDateTime;
  mCanDelete: Boolean;
begin
  mZeitpunkt := now;
  try
    OpenImportMesswerte;
    fqGlimsMesswert.First;
    while (not fqGlimsMesswert.Eof)
    do begin
      try
        mCanDelete := true;
        FillChar(mLadisPruefSatz, SizeOf(mLadisPruefSatz), 0);
        FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse), 0);

        // Die PI muss in "fqGlimsMesswert" existieren.
        // Existiert die Probe in Ladis?
        if not TProbe.StaticProbeExists(fqGlimsMesswert.FieldByName('PiNr').AsString)
        // Die Probe existiert nicht in Ladis.
        then begin
          mCanDelete := false;
          ManageError(MakeInfo(Format( 'PI%s nicht in Ladis gefunden!',[fqGlimsMesswert.FieldByName('PiNr').AsString]) + #13#10 +
                             'Der Messwert kann nicht importiert werden, weil die dazugehörige Probe nicht in Ladis vorhanden ist.'+#13#10+
                             'Der Import-Datensatz wird nicht gelöscht, so dass er importiert werden kann, wenn die entsprechende Probe in Ladis gefunden werden kann',
                             fqGlimsMesswert.FieldByName('SiteID').AsInteger,
                             fqGlimsMesswert.FieldByName('GLIMS_Schema').AsString,
                             fqGlimsMesswert.FieldByName('GLIMS_SampleNumber').AsInteger,
                             fqGlimsMesswert.FieldByName('GLIMS_TestNumber').AsInteger));
          continue;
        end;//if

        // Ist der Pruefsatz in Ladis vorhanden?
        if not TPruefSatz.StaticLoadPruefsatz(GetPruefKey(TProbe.StaticExtractPiDat(fqGlimsMesswert.FieldByName('PiNr').AsString),
                                                          TProbe.StaticExtractPiLfd(fqGlimsMesswert.FieldByName('PiNr').AsString),
                                                          fqGlimsMesswert.FieldByName('ULfd').AsInteger)
                                              ,mLadisPruefSatz
                                              ,fMessageReveiver.MsgReceiver)
        // Der Pruefsatz ist nicht in Ladis vorhanden.
        then begin
          mCanDelete := false;
          ManageError(MakeInfo(Format( 'PI%s nicht in Ladis gefunden!',[fqGlimsMesswert.FieldByName('PiNr').AsString]) + #13#10 +
                             'Der Messwert kann nicht importiert werden, weil der dazugehörige Prüfsatz nicht in Ladis vorhanden ist.'+#13#10+
                             'Der Import-Datensatz wird nicht gelöscht, so dass er importiert werden kann, wenn der entsprechende Prüfsatz in Ladis gefunden werden kann',
                             fqGlimsMesswert.FieldByName('SiteID').AsInteger,
                             fqGlimsMesswert.FieldByName('GLIMS_Schema').AsString,
                             fqGlimsMesswert.FieldByName('GLIMS_SampleNumber').AsInteger,
                             fqGlimsMesswert.FieldByName('GLIMS_TestNumber').AsInteger));
          continue;
        end;//if
//          raise EGLimsImport.CreateFmt('"PI" %s -> Prüfsatz (Ulfd: %d) nicht gefunden!',
//                                           [fqGlimsMesswert.FieldByName('PiNr').AsString,
//                                            fqGlimsMesswert.FieldByName('Ulfd').AsInteger]);
//        end;//if

        mPI_Key := GetPIKey(mLadisPruefSatz.PiDat,mLadisPruefSatz.PiLfd);
        // Ist die richtige PI geladen worden?
        if(fqGlimsMesswert.FieldByName('PiNr').AsString <> mPI_Key)
        then begin
          mCanDelete := false;
          continue;
        end;//if
//          MakeInfo(Format('"PI" %s -> Die aus Ladis geladene PI (%s) ist falsch!',[mPI_Key,fqGlimsMesswert.FieldByName('PiNr').AsString,
//                  fqGlimsMesswert.FieldByName('Ulfd').AsInteger]),
//                  fqGlimsMesswert.FieldByName('SiteID').AsInteger,
//                  fqGlimsMesswert.FieldByName('GLIMS_Schema').AsString,
//                  fqGlimsMesswert.FieldByName('GLIMS_SampleNumber').AsInteger,
//                  fqGlimsMesswert.FieldByName('GLIMS_TestNumber').AsInteger);
//
//          // Sofort zurueck zum Anfang der Schleife
//          continue;
//        end;

        // Ist der Pruefsatz abgeschlossen?
        if(mLadisPruefSatz.Status > 1)
        // Der Pruefsatz ist abgeschlossen.
        // MS 12.03.2021
        // Nach Absprache mit Xavier und Frau Kuhnert werden die Daten geloescht.
        then raise EGLimsImport.CreateFmt('PI%s -> Prüfsatz (Ulfd: %d) ist schon abgeschlossen!',
                                         [fqGlimsMesswert.FieldByName('PiNr').AsString,
                                          fqGlimsMesswert.FieldByName('Ulfd').AsInteger]);
        try
          DataDB.MainCon.BeginTrans;
          // Analysenummer aus Ladis-Pruefsatz holen
          mLadisAnalyse.Nummer := mLadisPruefSatz.Analyseart;

          // Ladis-Pruefsatz teilweise fuellen.
          // 27.10.2020 -> Zurzeit werden Beurteilungstext und ZusatzTexte gesetzt.
          fGlimsPruef.FuellePartial(fqGlimsMesswert.FieldByName('PiNr').AsLargeInt,
                                    fqGlimsMesswert.FieldByName('Ulfd').AsInteger,
                                    mLadisPruefSatz);

          // PruefSatz-Instanz mit LadisPruefsatz erzeugen
          mPruefSatz := TPruefSatz.Create(mLadisPruefSatz,TAnalyse.Create(mLadisAnalyse));
          try
            mPruefSatz.MsgReceiverHandle := fMessageReveiver.MsgReceiver;
            if mPruefSatz.LockRecord(fMessageReveiver.MsgReceiver) then
            begin
              try
                // Ist ParaNr aus den DB-Daten im Bereich des Arrays mLadisPruefSatz.BestGrenzen?
                if ((fqGlimsMesswert.FieldByName('ParaNr').AsInteger < 1)
                or  (fqGlimsMesswert.FieldByName('ParaNr').AsInteger > Length(mLadisPruefSatz.BestGrenzen)))
                // Der ParaNr aus den DB-Daten ist nicht im Bereich des Arrays mLadisPruefSatz.BestGrenzen.
                then raise EGLimsImport.Create(MakeInfo(Format('Feld "ParaNr" %d ist ungültig!',[fqGlimsMesswert.FieldByName('ParaNr').AsInteger]),
                                                        fqGlimsMesswert.FieldByName('SiteID').AsInteger,
                                                        fqGlimsMesswert.FieldByName('GLIMS_Schema').AsString,
                                                        fqGlimsMesswert.FieldByName('GLIMS_SampleNumber').AsInteger,
                                                        fqGlimsMesswert.FieldByName('GLIMS_TestNumber').AsInteger));

                mSaveMessage := Format('Messwert -- ' + cImportiert + 'PI %s -- Prüfsatz Ulfd %d -- Para-Nr. %d',
                                      [fqGlimsMesswert.FieldByName('PiNr').AsString,
                                       fqGlimsMesswert.FieldByName('ULfd').AsInteger,
                                       fqGlimsMesswert.FieldByName('ParaNr').AsInteger]);
                // Datenmenge ist gefiltert auf PI und Ulfd.
                // Jetzt die Arrays mLadisPruefSatz.Messwert und mLadisPruefSatz.BestGrenzen mit den DB-Daten fuellen
                try
                  // Record mLadisMessWerte intialisieren
                  FillChar(mLadisMessWerte, SizeOf(mLadisMessWerte), 0);
                  mLadisMessWerte.Eingetragen := fqGlimsMesswert.FieldByName('Eingetragen').AsInteger;
                  mLadisMessWerte.Ergebnis := fqGlimsMesswert.FieldByName('Ergebnis').AsInteger;
                  mLadisMessWerte.FixListItem := fqGlimsMesswert.FieldByName('FixListItem').AsInteger;
                  mLadisMessWerte.VarListItem := fqGlimsMesswert.FieldByName('VarListItem').AsInteger;
                  mLadisMessWerte.WerListItem := fqGlimsMesswert.FieldByName('WerListItem').AsInteger;
                  mLadisMessWerte.Wert := fqGlimsMesswert.FieldByName('Wert').AsFloat;
                  mLadisMessWerte.EnAltMeth := fqGlimsMesswert.FieldByName('Altern_Methode').AsInteger;
                  // Record mLadisMessWerte in Array mLadisPruefSatz.Messwert kopieren
                  mLadisPruefSatz.Messwert[fqGlimsMesswert.FieldByName('ParaNr').AsInteger] := mLadisMessWerte;

                  // Record mLadisBestGrenzen intialisieren
                  FillChar(mLadisBestGrenzen, SizeOf(mLadisBestGrenzen), 0);
                  mLadisBestGrenzen.MinWertGruen := fqGlimsMesswert.FieldByName('MinWertGruen').AsFloat;
                  mLadisBestGrenzen.MaxWertGruen := fqGlimsMesswert.FieldByName('MaxWertGruen').AsFloat;
                  mLadisBestGrenzen.MinWertGelb := fqGlimsMesswert.FieldByName('MinWertGelb').AsFloat;
                  mLadisBestGrenzen.MaxWertGelb := fqGlimsMesswert.FieldByName('MaxWertGelb').AsFloat;
                  mLadisBestGrenzen.MaxWertNn := fqGlimsMesswert.FieldByName('MaxWertNn').AsFloat;
                  mLadisBestGrenzen.MaxWertNb := fqGlimsMesswert.FieldByName('MaxWertNb').AsFloat;

                  Sonstig.SetStr(fqGlimsMesswert.FieldByName('Einheit').AsString,
                                 mLadisBestGrenzen.Einheit,
                                 SizeOf(mLadisBestGrenzen.Einheit));

                  mLadisBestGrenzen.dp := fqGlimsMesswert.FieldByName('dp').AsInteger;
                  mLadisBestGrenzen.Eingetragen := fqGlimsMesswert.FieldByName('Eingetragen').AsInteger;
                  // Record mLadisBestGrenzen in Array mLadisPruefSatz.BestGrenzen kopieren
                  mLadisPruefSatz.BestGrenzen[fqGlimsMesswert.FieldByName('ParaNr').AsInteger] := mLadisBestGrenzen;

                  // Alle alten Datensaetze mit dem Status "TMesswertInfoStatus.misInLadisEingetragen" aus der Kontroll-Tabelle loeschen.
                  fMesswertInfoDB.DeleteMesswertInfo(fqGlimsMesswert.FieldByName('PiNr').AsLargeInt,
                                                     fqGlimsMesswert.FieldByName('Ulfd').AsInteger,
                                                     TMesswertInfoStatus.misInLadisEingetragen);

                  // Neuen Datensatz mit dem Status "TMesswertInfoStatus.misInLadisEingetragen" in die Kontroll-Tabelle eintragen.
                  fMesswertInfoDB.InsertMesswertInfo(Calls.ZugriffKomplettName,
                                                     fqGlimsMesswert.FieldByName('PiNr').AsLargeInt,
                                                     fqGlimsMesswert.FieldByName('Ulfd').AsInteger,
                                                     TMesswertInfoStatus.misInLadisEingetragen);
                except
                  on E : EGLimsImport
                  do ManageError(E.Message,
                                 fqGlimsMesswert.FieldByName('SiteID').AsInteger,
                                 fqGlimsMesswert.FieldByName('GlIMS_Schema').AsString,
                                 fqGlimsMesswert.FieldByName('GLIMS_SampleNumber').AsInteger,
                                 fqGlimsMesswert.FieldByName('GLIMS_TestNumber').AsInteger,
                                 0, // ClientID
                                 mZeitpunkt, //aImportDatetime
                                 1,  // ImportFail0
                                 fImportTabelle,
                                 0, // AnalyseNr
                                 fqGlimsMesswert.FieldByName('PiNr').AsString,
                                 fqGlimsMesswert.FieldByName('ULfd').AsInteger,
                                 fqGlimsMesswert.FieldByName('ParaNr').AsInteger
                             );
                end; // except

                case mPruefSatz.SavePruefSatz(mLadisPruefSatz, fMessageReveiver.MsgReceiver) of
                  TSaveAction.svaNeu : mSaveMessage := '(Neu) ' + mSaveMessage;
                  TSaveAction.svaUeberschrieben : mSaveMessage := '(Überschrieben) ' + mSaveMessage;
                end; //case
                ManageInfo(mSaveMessage);
              finally
                mPruefSatz.UnLockRecord;
              end;
            end;//if
          finally
            mPruefSatz.Free;
          end;

          DataDB.MainCon.CommitTrans;
        except
          on E : EGLimsImport
          do begin
            if DataDB.MainCon.InTransaction
            then DataDB.MainCon.RollbackTrans;

            ManageError(E.Message);
          end;
        end;
      finally
        if mCanDelete
        then Delete( fqGlimsMesswert.FieldByName('SiteID').AsInteger,
                     fqGlimsMesswert.FieldByName('GLIMS_Schema').AsString,
                     fqGlimsMesswert.FieldByName('GLIMS_SampleNumber').AsInteger,
                     fqGlimsMesswert.FieldByName('GLIMS_TestNumber').AsInteger,
                     fqGlimsMesswert.FieldByName('GLIMS_Result_ID').AsInteger);

        fqGlimsMesswert.Next;
        // Warten, damit andere Benutzer ihre Locks setzen koennen.
        Sleep(TGlims.cPauseTime);
      end; //finally
    end; //while
  except
    on E: Exception
    do begin
      if DataDB.MainCon.InTransaction
      then DataDB.MainCon.RollbackTrans;
      ManageError(E.Message);
    end;
  end;
end;

procedure TGlimsMesswert.Import;
begin
  DoImport;
end;

procedure TGlimsMesswert.LockFailPrc(Sender: TObject; const aInfo: string);
var
  mProbenIdent : TProbenIdent;
begin
  if not fProblemListe.FindSatz(fqGlimsMesswert.FieldByName('PiNr').AsLargeInt,
                                      fqGlimsMesswert.FieldByName('ULfd').AsInteger) then
  begin
    mProbenIdent := TProbenIdent.Create;
    mProbenIdent.PI := fqGlimsMesswert.FieldByName('PiNr').AsLargeInt;
    mProbenIdent.Ulfd := fqGlimsMesswert.FieldByName('ULfd').AsInteger;
    fProblemListe.Add(mProbenIdent);
    ManageInfo(Format('PI %s - Prüfsatz Ulfd %d - Messwerte -> Recordlock besteht - Versuche die Daten beim nächsten Import einzulesen!',[fqGlimsMesswert.FieldByName('PiNr').AsString,fqGlimsMesswert.FieldByName('ULfd').AsInteger]));
  end;
end;

procedure TGlimsMesswert.LoescheAusDB(aPI: int64; aULfd, aParaNr: integer);
var
  mPara : TParameter;
begin
  fDeleteWhereMesswertSql.Clear;
  PrepWherePI(fDeleteWhereMesswertSql);
  PrepWhereUlfd(fDeleteWhereMesswertSql);
  PrepWhereParaNr(fDeleteWhereMesswertSql);

  fqDeleteGlimsMesswert.Sql.Clear;
  fqDeleteGlimsMesswert.Sql.AddStrings(fDeleteMesswertSql);
  fqDeleteGlimsMesswert.Sql.AddStrings(fDeleteWhereMesswertSql);

  mPara := fqDeleteGlimsMesswert.Parameters.FindParam('PINr');
  if (mPara = nil)
  then exit;

  mPara.Direction := TParameterDirection.pdInput;
  mPara.DataType := TFieldType.ftLargeint;
  mPara.Value := aPI;

  mPara := fqDeleteGlimsMesswert.Parameters.FindParam('ULfd');
  if (mPara = nil) then
    exit;

  mPara.Direction := TParameterDirection.pdInput;
  mPara.DataType := TFieldType.ftInteger;
  mPara.Value := aULfd;

  mPara := fqDeleteGlimsMesswert.Parameters.FindParam('ParaNr');
  if (mPara =  nil) then
     exit;

  mPara.Direction := TParameterDirection.pdInput;
  mPara.DataType := TFieldType.ftInteger;
  mPara.Value := aParaNr;

  fqDeleteGlimsMesswert.ExecSQL;
end;

procedure TGlimsMesswert.OpenImportMesswerte;
begin
//  LadisSaveToFile(fqGlimsMesswert.Sql);
  fqGlimsMesswert.SQL.Clear;
  fqGlimsMesswert.SQL.AddStrings(fSelectMesswertSql);
  DoSiteID(fqGlimsMesswert);
  fqGlimsMesswert.Open;
end;

procedure TGlimsMesswert.PrepWhereParaNr(aSql: TStringlistEx);
begin
  aSql.Add('and ParaNr = :ParaNr');
end;

procedure TGlimsMesswert.PrepWherePI(aSql: TStringlistEx);
begin
  aSql.Add('and PiNr = :PiNr');
end;

procedure TGlimsMesswert.PrepWhereUlfd(aSql: TStringlistEx);
begin
  aSql.Add('and Ulfd = :Ulfd');
end;





end.
