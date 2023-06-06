unit uGlimsPruef;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uGlimsAktion, uPruefsatz, Data.DB, Data.Win.ADODB, Typen, uGlims, uStringlistEx,
  uGlimsProbeBasis;

type
  TGlimsPruef = class(TGlimsProbeBasis, IGLimsImport)
  private
    fqDeletePruef: TADOQuery;
    fDeletePruefProc01: TADOStoredProc;
    fDeletePruefProc02: TADOStoredProc;
    fD_Proc: TADOStoredProc;
    fqPruef: TADOQuery;
    fDeletePruefSql: TStringlistEx;
    fSelectPruefSql: TStringlistEx;
    fDeleteWherePruefSql: TStringlistEx;
    fSelectWherePruefSql: TStringlistEx;
    procedure PrepWherePI(aSql: TStringlistEx);
    procedure PrepWhereUlfd(aSql: TStringlistEx);
    {{
    Loescht alle DB-Eintraeg des Datasets, die nicht in "fNichtLoeschenListe" sind.
    }
    procedure LockFailPrc(Sender: TObject; const aInfo: string); override;
    procedure Init(aDB: TAdoConnection);
  protected
    procedure CheckDataTypes(aDataset: TDataSet); override;
  public
    constructor Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
    constructor CreateMitParaDB(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer); reintroduce;
    destructor Destroy; override;
    procedure Delete(aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber, aULfd: Integer);
    function OpenImportPruef(aPI: int64; aULfdNr: Integer): Boolean;
    procedure Import; stdcall;
    {{
    Laedt alle Daten fuer die Pruefsaetze aus der DB.
    Sie werden geprueft und wenn alles ok ist, in eine Liste gesammelt,ueber die dann
    der jeweilige Pruefsatz aus Ladis geladen oder neu angelegt wird.
    Dann wird der Datensatz zurueckgeschrieben.
    Erfolgreich importierte Daten werden zum Schluß aus der DB gelöscht.
    }
    procedure Execute; override;
    procedure FuellePartial(aPI:int64; aULfdNr: Integer; var aLadisPruefSatz: PruefType);
    class procedure StaticFuellePartial(aConnection: TAdoConnection; aPI: int64; aULfdNr: Integer; var aPruefSatz: PruefType; aSiteID: Integer); static;
    procedure FuelleLadisPruefsatz(var aLadisPruefSatz: PruefType; aPartial: Boolean = false);
    procedure LoescheAusDB(aPI: int64; aULfd: Integer); overload;
    procedure LoescheAusDB(const aGLIMS_Schema: string; aSiteID, aGLIMS_SampleNumber, aGLIMS_TestNumber: integer); overload;
  end;


implementation

uses
  Calls,Sonstig,uProbe, uAnalyse, Math, uConvertDatum, dDB;

{
*************************************************************************************************************************************************************************************************************************************************** TGlimsPruef ****************************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsPruef.Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection,
                   aMsgWin,
                   aUeberschreiben,
                   aSiteID);
  Init(aConnection);
end;

constructor TGlimsPruef.CreateMitParaDB(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection,
                   aMsgWin,
                   aUeberschreiben,
                   aSiteID);
  // DB-Connection wird mit Parameter "aConnection" gesetzt.
  Init(aConnection);
end;

destructor TGlimsPruef.Destroy;
begin
  FreeAndNil(fD_Proc);
  FreeAndNil(fDeletePruefProc01);
  FreeAndNil(fDeletePruefProc02);
  FreeAndNil(fSelectPruefSql);
  FreeAndNil(fDeletePruefSql);
  FreeAndNil(fqDeletePruef);
  FreeAndNil(fSelectWherePruefSql);
  FreeAndNil(fqPruef);
  FreeAndNil(fqDeletePruef);
  FreeAndNil(fDeleteWherePruefSql);
  inherited Destroy;
end;

procedure TGlimsPruef.CheckDataTypes(aDataset: TDataSet);
begin
  inherited CheckDataTypes(aDataset);
end;

procedure TGlimsPruef.Delete(aGLIMS_SiteID: integer; const aGLIMS_Schema: string; aGLIMS_SampleNumber, aGLIMS_TestNumber, aULfd: Integer);
begin
  fD_Proc.Parameters.ParamByName('@GLIMS_SiteID').Value := aGLIMS_SiteID;
  fD_Proc.Parameters.ParamByName('@GLIMS_Schema').Value := aGLIMS_Schema;
  fD_Proc.Parameters.ParamByName('@GLIMS_SampleNumber').Value := aGLIMS_SampleNumber;
  fD_Proc.Parameters.ParamByName('@GLIMS_TestNumber').Value := aGLIMS_TestNumber;
  fD_Proc.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fD_Proc.ExecProc;
end;

{{
Laedt alle Daten fuer die Pruefsaetze aus der DB.
Sie werden geprueft und wenn alles ok ist, in eine Liste gesammelt,ueber die dann
der jeweilige Pruefsatz aus Ladis geladen oder neu angelegt wird.
Dann wird der Datensatz zurueckgeschrieben.
Erfolgreich importierte Daten werden zum Schluß aus der DB gelöscht.
}
procedure TGlimsPruef.Execute;
const
  cPartialSearch = true;
var
  I: Integer;
  mLadisPruefSatz: PruefType;
  mPruefSatz : TPruefSatz;
  mLadisAnalyse: AnalyseType;
  mDummy : integer;
  s : string;
  mVorhanden: Boolean;
  mZeitpunkt: TDateTime;
  mCanDelete: Boolean;
begin
  mZeitpunkt := now;
  try
    // Where-Bedingungen der Abfrage loeschen.
    fSelectWherePruefSql.Clear;
    // Abfrage ohne Where-Parameter oeffnen
    OpenImportPruef(mDummy,mDummy);
    while not fqPruef.Eof
    do begin
      mCanDelete := true;
      try
        try
          // Die PI muss in "fqPruef" existieren.
          // Evtl. ist sie sogar mehrfach vorhanden.
          // Existiert die Probe in Ladis?
          if not TProbe.StaticProbeExists(fqPruef.FieldByName('PiNr').AsString)
          // Die Probe existiert nicht in Ladis.
          then begin
            mCanDelete := false;
            ManageError(MakeInfo(Format( 'PI%s nicht in Ladis gefunden!',[fqPruef.FieldByName('PiNr').AsString]) + #13#10 +
                                         'Der Prüfsatz kann nicht importiert werden, weil die dazugehörige Probe nicht in Ladis vorhanden ist.'+#13#10+
                                         'Der Import-Datensatz wird nicht gelöscht, so dass er importiert werden kann, wenn die entsprechende Probe in Ladis gefunden werden kann',
                                         fqPruef.FieldByName('SiteID').AsInteger,
                                         fqPruef.FieldByName('GLIMS_Schema').AsString,
                                         fqPruef.FieldByName('GLIMS_SampleNumber').AsInteger,
                                         fqPruef.FieldByName('GLIMS_TestNumber').AsInteger));
            Continue;
          end;//if
//          then raise EGLimsImport.Create(MakeInfo(Format('"PI" %s nicht gefunden!',[fqPruef.FieldByName('PiNr').AsString]),
//                                                   fqPruef.FieldByName('SiteID').AsInteger,
//                                                   fqPruef.FieldByName('GLIMS_Schema').AsString,
//                                                   fqPruef.FieldByName('GLIMS_SampleNumber').AsInteger,
//                                                   fqPruef.FieldByName('GLIMS_TestNumber').AsInteger));

          FillChar(mLadisPruefSatz, SizeOf(mLadisPruefSatz), 0);
          FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse), 0);

          // Pruefsatz aus Ladis laden
          // Der Datensatz muss nicht vorhanden sein.
          if TPruefSatz.StaticLoadPruefsatz(GetPruefKey( TProbe.StaticExtractPiDat(fqPruef.FieldByName('PiNr').AsString)
                                                        ,TProbe.StaticExtractPiLfd(fqPruef.FieldByName('PiNr').AsString)
                                                        ,fqPruef.FieldByName('ULfd').AsInteger)
                                            ,mLadisPruefSatz
                                            ,fMessageReveiver.MsgReceiver)
          then mVorhanden := true
          else begin
            mVorhanden := false;
            mLadisPruefSatz.PiDat := TProbe.StaticExtractPiDat(fqPruef.FieldByName('PiNr').AsString);
            mLadisPruefSatz.PiLfd := TProbe.StaticExtractPiLfd(fqPruef.FieldByName('PiNr').AsString);
          end; //if

          // Ist der Pruefsatz abgeschlossen?
          if(mLadisPruefSatz.Status > 1)
          then begin
            ManageInfo(MakeInfo(Format('PI%s -> Prüfsatz (Ulfd: %d) ist abgeschlossen!',[fqPruef.FieldByName('PiNr').AsString,fqPruef.FieldByName('Ulfd').AsInteger]),
                                fqPruef.FieldByName('SiteID').AsInteger,
                                fqPruef.FieldByName('GLIMS_Schema').AsString,
                                fqPruef.FieldByName('GLIMS_SampleNumber').AsInteger,
                                fqPruef.FieldByName('GLIMS_TestNumber').AsInteger));
            Continue;
          end;

//          then raise EGLimsImport.Create(MakeInfo(Format('"PI" %s -> Prüfsatz (Ulfd: %d) ist abgeschlossen!',
//                                                         [fqPruef.FieldByName('PiNr').AsString,
//                                                          fqPruef.FieldByName('Ulfd').AsInteger]),
//                                                  fqPruef.FieldByName('SiteID').AsInteger,
//                                                  fqPruef.FieldByName('GLIMS_Schema').AsString,
//                                                  fqPruef.FieldByName('GLIMS_SampleNumber').AsInteger,
//                                                  fqPruef.FieldByName('GLIMS_TestNumber').AsInteger));


          if (fqPruef.FieldByName('Analyseart').AsInteger <= 0)
          then raise EGLimsImport.Create(MakeInfo(Format('Feld "Analyseart" (%d) ist ungültig!',[fqPruef.FieldByName('Analyseart').AsInteger]),
                                         fqPruef.FieldByName('SiteID').AsInteger,
                                         fqPruef.FieldByName('GLIMS_Schema').AsString,
                                         fqPruef.FieldByName('GLIMS_SampleNumber').AsInteger,
                                         fqPruef.FieldByName('GLIMS_TestNumber').AsInteger));

          // Gibt es in Ladis eine Analyse mit der Nummer?
          if (not TAnalyse.StaticAnalyseExists(fqPruef.FieldByName('Analyseart').AsInteger, not cPartialSearch))
          // Es gibt in Ladis keine Analyse mit der Nummer.
          then raise EGLimsImport.Create(MakeInfo(Format('PI%s --- Analyse %d nicht gefunden!',[fqPruef.FieldByName('PiNr').AsString, fqPruef.FieldByName('Analyseart').AsInteger]),
                                         fqPruef.FieldByName('SiteID').AsInteger,
                                         fqPruef.FieldByName('GLIMS_Schema').AsString,
                                         fqPruef.FieldByName('GLIMS_SampleNumber').AsInteger,
                                         fqPruef.FieldByName('GLIMS_TestNumber').AsInteger));


          mLadisAnalyse.Nummer := fqPruef.FieldByName('Analyseart').AsInteger;
          mPruefSatz := TPruefSatz.Create(mLadisPruefSatz,TAnalyse.Create(mLadisAnalyse));
          try
            mPruefSatz.MsgReceiverHandle := fMessageReveiver.MsgReceiver;
            if not mVorhanden
            or mPruefSatz.LockRecord(fMessageReveiver.MsgReceiver) then
            begin
              try
                FuelleLadisPruefsatz(mLadisPruefSatz);
                s := Format('Prüfsatz -- ' +  cImportiert + 'PI %s - Ulfd %d ',[fqPruef.FieldByName('PiNr').AsString,fqPruef.FieldByName('ULfd').AsInteger]);

                case mPruefSatz.SavePruefSatz(mLadisPruefSatz, fMessageReveiver.MsgReceiver) of
                  TSaveAction.svaNeu : s := '(Neu) ' + s;
                  TSaveAction.svaUeberschrieben : s := '(Überschrieben) ' + s;
                end; //case

                ManageInfo(s);
              finally
                mPruefSatz.UnLockRecord;
              end;
            end; //if
          finally
            FreeAndNil(mPruefSatz);
          end;
        except
          on E : Exception
          do ManageError(E.Message,
                         fqPruef.FieldByName('SiteID').AsInteger,
                         fqPruef.FieldByName('GlIMS_Schema').AsString,
                         fqPruef.FieldByName('GLIMS_SampleNumber').AsInteger,
                         fqPruef.FieldByName('GLIMS_TestNumber').AsInteger,
                         0, // ClientID
                         mZeitpunkt, //aImportDatetime
                         1,  // ImportFail0
                         fImportTabelle,
                         fqPruef.FieldByName('Analyseart').AsInteger,
                         fqPruef.FieldByName('PiNr').AsString,
                         fqPruef.FieldByName('ULfd').AsInteger,
                         0   // ParaNr
                     );
        end;
      finally
        if mCanDelete
        then Delete(fqPruef.FieldByName('SiteID').AsInteger,
                    fqPruef.FieldByName('GLIMS_Schema').AsString,
                    fqPruef.FieldByName('GLIMS_SampleNumber').AsInteger,
                    fqPruef.FieldByName('GLIMS_TestNumber').AsInteger,
                    fqPruef.FieldByName('ULfd').AsInteger
                    );

        fqPruef.next;
        Sleep(TGlims.cPauseTime);
      end;
    end;//while
  except
    on E: Exception
    do ManageError(E.Message);
  end; //try
end;

procedure TGlimsPruef.FuelleLadisPruefsatz(var aLadisPruefSatz: PruefType; aPartial: Boolean = false);
begin
  FillChar(aLadisPruefSatz.Beurteilung,SizeOf(aLadisPruefSatz.Beurteilung),0);

  SetStr(fqPruef.FieldByName('Beurteilung').AsString,
         aLadisPruefSatz.Beurteilung ,
         Math.Min(Length(fqPruef.FieldByName('Beurteilung').AsString), SizeOf(aLadisPruefSatz.Beurteilung)));

  aLadisPruefSatz.ErgebnisTextNrArr[1] := fqPruef.FieldByName('ErgebnisTextNrArr1').AsInteger;
  aLadisPruefSatz.ErgebnisTextNrArr[2] := fqPruef.FieldByName('ErgebnisTextNrArr2').AsInteger;
  aLadisPruefSatz.ErgebnisTextNrArr[3] := fqPruef.FieldByName('ErgebnisTextNrArr3').AsInteger;
  aLadisPruefSatz.ErgebnisTextNrArr[4] := fqPruef.FieldByName('ErgebnisTextNrArr4').AsInteger;
  aLadisPruefSatz.ErgebnisTextNrArr[5] := fqPruef.FieldByName('ErgebnisTextNrArr5').AsInteger;

  aLadisPruefSatz.Beginn.Wer := fqPruef.FieldByName('Beginn_Wer').AsInteger;
  aLadisPruefSatz.Beginn.Dat := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('Beginn_Dat').AsString);
  aLadisPruefSatz.Beginn.Zeit := TConvertDatum.Static_DbTimeStrToInt(fqPruef.FieldByName('Beginn_Zeit').AsString);
  aLadisPruefSatz.Ende.Wer := fqPruef.FieldByName('Ende_Wer').AsInteger;
  aLadisPruefSatz.Ende.Dat := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('Ende_Dat').AsString);
  aLadisPruefSatz.Ende.Zeit := TConvertDatum.Static_DbTimeStrToInt(fqPruef.FieldByName('Ende_Zeit').AsString);

  if aPartial
  then exit;

  aLadisPruefSatz.PiDat := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('PiDat').AsString);
  aLadisPruefSatz.ULfd := fqPruef.FieldByName('ULfd').AsInteger;
  aLadisPruefSatz.PiLfd := fqPruef.FieldByName('PiLfd').AsInteger;
  aLadisPruefSatz.StandardTextVerwenden := 1;
  aLadisPruefSatz.Akkreditiert := Integer(TAkkreditierStatus.akkAusAnalyse);
  aLadisPruefSatz.PbDat := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('PbDat').AsString);
  aLadisPruefSatz.PbLfd := fqPruef.FieldByName('PbLfd').AsInteger;
  aLadisPruefSatz.PbKorrNr := fqPruef.FieldByName('PbKorrNr').AsInteger;
  aLadisPruefSatz.PaNr := fqPruef.FieldByName('PaNr').AsInteger;
  aLadisPruefSatz.Analyseart := fqPruef.FieldByName('Analyseart').AsInteger;
  aLadisPruefSatz.UnterschriftNr := fqPruef.FieldByName('UnterschriftNr').AsInteger;
  aLadisPruefSatz.Status := fqPruef.FieldByName('Status').AsInteger;
  aLadisPruefSatz.GesamtErgebnis := fqPruef.FieldByName('GesamtErgebnis').AsInteger;
  aLadisPruefSatz.Akkreditiert := fqPruef.FieldByName('Akkreditiert').AsInteger;
  aLadisPruefSatz.Unterauftrag := fqPruef.FieldByName('Unterauftrag').AsInteger;
  aLadisPruefSatz.UnterauftragWer:= fqPruef.FieldByName('UnterauftragWer').AsInteger;
  aLadisPruefSatz.AbschlussDat := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('AbschlussDat').AsString);
  aLadisPruefSatz.ErfassKz := fqPruef.FieldByName('ErfassKz').AsInteger;
  SetStr(fqPruef.FieldByName('KundenAuftrag').AsString, aLadisPruefSatz.KundenAuftrag, SizeOf(aLadisPruefSatz.KundenAuftrag));
  aLadisPruefSatz.VersDatum :=  TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('VersDatum').AsString);

  SetStr(fqPruef.FieldByName('Historie').AsString,
         aLadisPruefSatz.Historie ,
         SizeOf(aLadisPruefSatz.Historie));

  aLadisPruefSatz.PiInLabor.WerIn := fqPruef.FieldByName('PiInLabor_WerIn').AsInteger;
  aLadisPruefSatz.PiInLabor.DatIn := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('PiInLabor_DatIn').AsString);
  aLadisPruefSatz.PiInLabor.ZeitIn := TConvertDatum.Static_DbTimeStrToInt(fqPruef.FieldByName('PiInLabor_ZeitIn').AsString);
  aLadisPruefSatz.PiInLabor.WerAus := fqPruef.FieldByName('PiInLabor_WerAus').AsInteger;
  aLadisPruefSatz.PiInLabor.DatAus := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('PiInLabor_DatAus').AsString);
  aLadisPruefSatz.PiInLabor.ZeitAus :=  TConvertDatum.Static_DbTimeStrToInt(fqPruef.FieldByName('PiInLabor_ZeitAus').AsString);
  aLadisPruefSatz.PBGenehmigung.Genehmigt  := fqPruef.FieldByName('PBGenehm_Genehmigt').AsInteger;
  aLadisPruefSatz.PBGenehmigung.Wer := fqPruef.FieldByName('PBGenehm_Wer').AsInteger;
  aLadisPruefSatz.PBGenehmigung.Dat := TConvertDatum.Static_DbDateStrToInt(fqPruef.FieldByName('PBGenehm_Dat').AsString);
  aLadisPruefSatz.PBGenehmigung.Zeit := TConvertDatum.Static_DbTimeStrToInt(fqPruef.FieldByName('PBGenehm_Zeit').AsString);
  aLadisPruefSatz.PiInLabor.Status := fqPruef.FieldByName('PiInLabor_Status').AsInteger;
  aLadisPruefSatz.POA := fqPruef.FieldByName('POA').AsInteger;
end;

procedure TGlimsPruef.FuellePartial(aPI:int64; aULfdNr: Integer; var aLadisPruefSatz: PruefType);
const
  cPartial = true;
begin
  fSelectWherePruefSql.Clear;
  PrepWherePI(fSelectWherePruefSql);
  PrepWhereUlfd(fSelectWherePruefSql);
  if OpenImportPruef(aPI, aULfdnr)
  then begin
    FuelleLadisPruefsatz(aLadisPruefSatz,cPartial);
    // Der Datensatz ist abgearbeitet und kann geloescht werden.
    LoescheAusDB(aPi, aUlfdnr);
  end;
end;

procedure TGlimsPruef.Import;
begin
  DoImport;
end;

procedure TGlimsPruef.Init(aDB: TAdoConnection);
begin
  fImportTitel := 'Pruef';
  fSelectPruefSql := TStringlistEx.Create();
  fSelectPruefSql.Add('select SiteID');
  fSelectPruefSql.Add('      ,GLIMS_Schema');
  fSelectPruefSql.Add('      ,GLIMS_SampleNumber');
  fSelectPruefSql.Add('      ,GLIMS_TestNumber');
  fSelectPruefSql.Add('      ,PINr');
  fSelectPruefSql.Add('      ,Ulfd');
  fSelectPruefSql.Add('      ,PiDat');
  fSelectPruefSql.Add('      ,PiLfd');
  fSelectPruefSql.Add('      ,PbDat');
  fSelectPruefSql.Add('      ,PbLfd');
  fSelectPruefSql.Add('      ,PbKorrNr');
  fSelectPruefSql.Add('      ,PaNr');
  fSelectPruefSql.Add('      ,Analyseart');
  fSelectPruefSql.Add('      ,UnterschriftNr');
  fSelectPruefSql.Add('      ,Status');
  fSelectPruefSql.Add('      ,GesamtErgebnis');
  fSelectPruefSql.Add('      ,Akkreditiert');
  fSelectPruefSql.Add('      ,Unterauftrag');
  fSelectPruefSql.Add('      ,UnterauftragWer');
  fSelectPruefSql.Add('      ,Beginn_Wer');
  fSelectPruefSql.Add('      ,Beginn_Dat');
  fSelectPruefSql.Add('      ,Beginn_Zeit');
  fSelectPruefSql.Add('      ,Ende_Wer');
  fSelectPruefSql.Add('      ,Ende_Dat');
  fSelectPruefSql.Add('      ,Ende_Zeit');
  fSelectPruefSql.Add('      ,Beurteilung');
  fSelectPruefSql.Add('      ,AbschlussDat');
  fSelectPruefSql.Add('      ,ErfassKz');
  fSelectPruefSql.Add('      ,KundenAuftrag');
  fSelectPruefSql.Add('      ,VersDatum');
  fSelectPruefSql.Add('      ,ErgebnisTextNrArr1');
  fSelectPruefSql.Add('      ,ErgebnisTextNrArr2');
  fSelectPruefSql.Add('      ,ErgebnisTextNrArr3');
  fSelectPruefSql.Add('      ,ErgebnisTextNrArr4');
  fSelectPruefSql.Add('      ,ErgebnisTextNrArr5');
  fSelectPruefSql.Add('      ,Historie');
  fSelectPruefSql.Add('      ,PBNr');
  fSelectPruefSql.Add('      ,Monat');
  fSelectPruefSql.Add('      ,Satz_Nr');
  fSelectPruefSql.Add('      ,PBGenehm_Genehmigt');
  fSelectPruefSql.Add('      ,PBGenehm_Wer');
  fSelectPruefSql.Add('      ,PBGenehm_Dat');
  fSelectPruefSql.Add('      ,PBGenehm_Zeit');
  fSelectPruefSql.Add('      ,PiInLabor_Status');
  fSelectPruefSql.Add('      ,PiInLabor_WerIn');
  fSelectPruefSql.Add('      ,PiInLabor_DatIn');
  fSelectPruefSql.Add('      ,PiInLabor_ZeitIn');
  fSelectPruefSql.Add('      ,PiInLabor_WerAus');
  fSelectPruefSql.Add('      ,PiInLabor_DatAus');
  fSelectPruefSql.Add('      ,PiInLabor_ZeitAus');
  fSelectPruefSql.Add('      ,POA');
  fSelectPruefSql.Add('from TOLaDIS_Pruef_V');
  fSelectPruefSql.Add('where SiteID = :SiteID');
  fImportTabelle := 'TOLaDIS_Pruef_V';

  fqPruef := TADOQuery.Create(nil);
  fqPruef.SQL.Assign(fSelectPruefSql);
  fqPruef.Connection := aDB;
  fqPruef.CursorType := TCursorType.ctOpenForwardOnly;
  fqPruef.Prepared := true;

  fSelectWherePruefSql := TStringlistEx.Create();
  fDeleteWherePruefSql := TStringlistEx.Create();

  fDeletePruefSql := TStringlistEx.Create();
  fDeletePruefSql.Add('delete from TOLaDIS_Pruef_V where 1=1');
  fqDeletePruef := TADOQuery.Create(nil);
  fqDeletePruef.SQL.Assign(fDeletePruefSql);
  fqDeletePruef.Connection := aDB;
  fqDeletePruef.Prepared := true;

  fDeletePruefProc01:= TADOStoredProc.Create(nil);
  fDeletePruefProc01.Connection := aDB;
  fDeletePruefProc01.ProcedureName := 'prcD_ToLadisPruef';
  fDeletePruefProc01.Parameters.Refresh;
  fDeletePruefProc01.Prepared := true;

  fDeletePruefProc02:= TADOStoredProc.Create(nil);
  fDeletePruefProc02.Connection := aDB;
  fDeletePruefProc02.ProcedureName := 'prcD_ToLadisPruef02';
  fDeletePruefProc02.Parameters.Refresh;
  fDeletePruefProc02.Prepared := true;

  fD_Proc := TADOStoredProc.Create(nil);
  fD_Proc.Connection := aDB;
  fD_Proc.ProcedureName := 'D_TOLaDIS_Pruef_V';
  fD_Proc.Parameters.Refresh;
end;

{{
Loescht alle DB-Eintraeg des Datasets, die nicht in "fNichtLoeschenListe" sind.
}
procedure TGlimsPruef.LockFailPrc(Sender: TObject; const aInfo: string);
var
  mProbenIdent : TProbenIdent;
begin
  if not fProblemListe.FindSatz(fqPruef.FieldByName('PiNr').AsLargeInt,
                                fqPruef.FieldByName('ULfd').AsInteger)
  then begin
    mProbenIdent := TProbenIdent.Create;
    mProbenIdent.PI := fqPruef.FieldByName('PiNr').AsLargeInt;
    mProbenIdent.Ulfd := fqPruef.FieldByName('ULfd').AsInteger;
    fProblemListe.Add(mProbenIdent);
    ManageInfo(Format('PI %s - Prüfsatz Ulfd %d - Pruefsatz -> Recordlock besteht - Versuche die Daten beim nächsten Import einzulesen!',[fqPruef.FieldByName('PiNr').AsString,fqPruef.FieldByName('ULfd').AsInteger]));
  end;
end;

procedure TGlimsPruef.LoescheAusDB(aPI: int64; aULfd: Integer);
begin
  fDeletePruefProc02.Parameters.ParamByName('@PINr').Value := IntToStr(aPI);
  fDeletePruefProc02.Parameters.ParamByName('@Ulfd').Value := aUlfd;
  fDeletePruefProc02.ExecProc;
end;

procedure TGlimsPruef.LoescheAusDB(const aGLIMS_Schema: string; aSiteID, aGLIMS_SampleNumber, aGLIMS_TestNumber: integer);
begin
  fDeletePruefProc01.Parameters.ParamByName('@SiteID').Value := aSiteID;
  fDeletePruefProc01.Parameters.ParamByName('@GLIMS_Schema').Value := aGLIMS_Schema;
  fDeletePruefProc01.Parameters.ParamByName('@GLIMS_SampleNumber').Value := aGLIMS_SampleNumber;
  fDeletePruefProc01.Parameters.ParamByName('@GLIMS_TestNumber').Value := aGLIMS_TestNumber;
  fDeletePruefProc01.ExecProc;
end;

function TGlimsPruef.OpenImportPruef(aPI: int64; aULfdNr: Integer): Boolean;
var
  mPara : TParameter;
begin
  fqPruef.SQL.Clear;
  fqPruef.SQL.AddStrings(fSelectPruefSql);
  fqPruef.SQL.AddStrings(fSelectWherePruefSql);

  DoSiteID(fqPruef);

  mPara := fqPruef.Parameters.FindParam('PINr');
  if (mPara <> nil) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftLargeInt;
    mPara.Value := aPI;
  end;

  mPara := fqPruef.Parameters.FindParam('ULfd');
  if (mPara <> nil) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aULfdNr;
  end;

  fqPruef.Open;
  result := not fqPruef.IsEmpty;
end;

procedure TGlimsPruef.PrepWherePI(aSql: TStringlistEx);
begin
  aSql.Add('and PiNr = :PiNr');
end;

procedure TGlimsPruef.PrepWhereUlfd(aSql: TStringlistEx);
begin
  aSql.Add('and Ulfd = :Ulfd');
end;

class procedure TGlimsPruef.StaticFuellePartial(aConnection: TAdoConnection; aPI: int64; aULfdNr: Integer; var aPruefSatz: PruefType; aSiteID: Integer);
var
  mGlimsPruef: TGlimsPruef;
begin
  mGlimsPruef:= TGlimsPruef.Create(aConnection,
                                   0,  // MsgWin
                                   false, // Überschreiben
                                   aSiteID);
  try
    mGlimsPruef.FuellePartial(aPI, aUlfdnr, aPruefsatz);
  finally
    mGlimsPruef.Free;
  end;
end;




end.
