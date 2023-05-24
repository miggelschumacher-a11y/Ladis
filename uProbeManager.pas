unit uProbeManager;

interface

uses uLadisDB, uProbe, JvDataSource, uPruefsatz, uKunde, uAnalyse, Classes,dProbe,
     uFehlerForm, uFehler, JvDBUltimGrid, Vcl.DBGrids, uException, uLadisProgressForm ;

type
//  ELadeEinenPruefauftrag = class(ELadisException)
//  end;
  TLadisActionContext = (lacOhne,
                         lacProbenDup,
                         lacNullPI);

  TLadisProbenDuplikateFn = reference to procedure(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
  TLadisProbenNullPiFn = reference to procedure(aProbe: TProbe; aLadisActionContext: TLadisActionContext);

  TProbeManagerInfo = class(TFehler)
  public
    procedure Init(aGrid: TJvDBUltimGrid); override; stdcall;
  end;

  TProbeManager = class(TInterfacedObject)
  private
    fLadisDB: TLadisDB;
    fLaufendeProbenListe: TProbenListe;
    fProbenListe: TProbenListe;
    fPruefsatzListe: TPruefsatzListe;
    fKundenListe: TKundenListe;
    fAnalysenListe: TAnalysenListe;
    fMsgWin: THandle;
    fAbbruch: Boolean;
    fInfoForm: TFehlerForm;
    fProbeManagerInfo: IFehler;
    fProbeData: TProbeData;
    fProtokoll: TStringList;
    procedure SetAbbruch(Value: Boolean);
    procedure PruefsatzToMemTable(aPruefsatz: TPruefsatz; aRefToProbe: Integer = 0);
    procedure LadeEinenPruefauftragPrim(const aPI: string; aUlfd: Integer);
    procedure DupInfo(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
    function GetProtokollOrdner: string;
  public
    constructor Create;
    destructor Destroy; override;
    procedure DoDuplikate(aAbDatum: TDateTime; aTraceAction, aNurInfo: Boolean);
    class procedure StaticDoDuplikate(aAbDatum: TDateTime = 0); static;
    procedure LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
    procedure LadePruef(aVonDatum, aBisDatum: TDateTime; aNurLaufende: Boolean; aAbbruchFn: TNotifyEvent);
    procedure SortPruefDataset(const aIndexFieldName: string);
    procedure DoAbbruch(aObject: TObject);
    procedure PBtoPortal;
    {{
    Löscht die selektierten Daten aus mtPruef.
    Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
    Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
    }
    procedure AuswahlLoeschen;
    procedure LadeEinenPruefauftrag(const aPI: string; aUlfd: Integer);
    procedure LadeEineProbe(const aPI: string);
    procedure ShowInfo(aOwner: TComponent; const aCaption: string = 'Info');
    procedure onDestroyFehlerForm(aSender: TObject);
    procedure EvalProbenAbschluss;
    class procedure StaticEvalProbenAbschluss; static;
    procedure StaticPruefeMehrfachPI;
    procedure DoLadisProbenDuplikate(aAbDatum: TDateTime; aDoLadisProbenDuplikateFn: TLadisProbenDuplikateFn; aDoLadisProbenNullPiFn: TLadisProbenNullPiFn; aTraceAction, aNurInfo: Boolean);
    procedure DelProbe(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
    procedure SaveProtokoll;
    property LadisDB: TLadisDB read fLadisDB;
    property ProbenListe: TProbenListe read fProbenListe;
    property PruefsatzListe: TPruefsatzListe read fPruefsatzListe;
    property KundenListe: TKundenListe read fKundenListe;
    property AnalysenListe: TAnalysenListe read fAnalysenListe;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property Abbruch: Boolean read fAbbruch write SetAbbruch;
    property FehlerForm: TFehlerForm read fInfoForm;
    property ProbeManagerFehler: IFehler read fProbeManagerInfo;
    property ProtokollOrdner: string read GetProtokollOrdner;
  end;

implementation

uses Forms, Windows, SysUtils, JclStrings, Typen, uNummernliste, Sonstig, Calls,Inifiles,
  uConvertDatum, DateUtils, uInfoTextManager, Math, Menus, System.IOUtils, NetzIO ,
  Variants, uFehlerMemData, Dialogs, Data.Win.ADODB, uDatei;

{
  ************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
}
{
************************************************************************************************************************************************************************************************************************************************ TProbeManagerInfo *************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeManagerInfo.Init(aGrid: TJvDBUltimGrid);
var
  I: Integer;
begin
  aGrid.Options := aGrid.Options + [dgRowSelect] - [dgEditing];
  for I := 0 to aGrid.Columns.Count - 1
  do begin
    if((SameText(aGrid.Columns[i].FieldName,'ID'))
    or (SameText(aGrid.Columns[i].FieldName,'DB_ID'))
    or (SameText(aGrid.Columns[i].FieldName,'DateinameLangePB_PDF')))
    then begin
      aGrid.Columns[i].Visible := false;
      Continue;
    end;

    if(SameText(aGrid.Columns[i].FieldName,'NurDateinamePB_PDF'))
    then begin
      aGrid.Columns[i].Title.Caption := 'Datei';
      Continue;
    end;

    if(SameText(aGrid.Columns[i].FieldName,'Ok'))
    then aGrid.Columns[i].Title.Caption := 'Status';
  end;//for
end;

{
************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TProbeManager.Create;
begin
  inherited Create;
  fLadisDB := TLadisDB.Create(nil);
  fProbenListe := TProbenListe.Create();
  fPruefsatzListe := TPruefsatzListe.Create();
  fKundenListe := TKundenListe.Create();
  fAnalysenListe := TAnalysenListe.Create();
  fProbeManagerInfo := TProbeManagerInfo.Create('');
  fLaufendeProbenListe := TProbenListe.Create();
  fProbeData := TProbeData.Create(nil);
  fProtokoll := TStringList.Create();
end;

destructor TProbeManager.Destroy;
begin
  FreeAndNil(fProtokoll);
  FreeAndNil(fProbeData);
  FreeAndNil(fLaufendeProbenListe);
  fProbeManagerInfo := nil;
  if Assigned(fInfoForm)
  then fInfoForm.Free;
  FreeAndNil(fAnalysenListe);
  FreeAndNil(fKundenListe);
  FreeAndNil(fPruefsatzListe);
  FreeAndNil(fProbenListe);
  FreeAndNil(fLadisDB);
  inherited Destroy;
end;

{{
Löscht die selektierten Daten aus mtPruef.
Danach wird geprüft, ob es noch weitere Datensätze mit der PI, PB usw. in mtPuef gibt.
Wenn nicht, wird ein Eintrag in die entsprechende Löschliste gemacht, die dann später per Message versendet wird.
}
procedure TProbeManager.AuswahlLoeschen;
var
  mProcLevelID,
  mLoopLevelID : integer;
  mPrtSuchSatz: TPruefSatz;
  mPiListe: TStringList;
  mPbListe: TStringList;
  mKundeNrListe: TStringList;
  mKundeNameListe: TStringList;
  mPaNrListe: TStringList;
  mPBDatumListe: TStringList;
  mAnalyseNrListe: TStringList;
  mAnalyseNameListe: TStringList;
  mLoeschListe: TStringList;
  mPiText: string;
  mPI: Int64;
  mPB: Int64;
  mPA: integer;
  mKundeNr: Integer;
  mKundeName: string;
  mPB_Datum: TDateTime;
  mPB_DatumText: string;
  mAnalyseNr: integer;
  mAnalyseName: string;
  mUlfd: integer;
  mIndex: Integer;
begin
  if LadisDB.mtPruef.IsEmpty
  then exit;

  mLoeschListe:= TStringList.Create;

  mPiListe:= TStringList.Create;
  mPiListe.Duplicates := TDuplicates.dupIgnore;
  mPiListe.Sorted := true;
  mLoeschListe.AddObject('PI', mPiListe);

  mPbListe:= TStringList.Create;
  mPbListe.Duplicates := TDuplicates.dupIgnore;
  mPbListe.Sorted := true;
  mLoeschListe.AddObject('PB', mPbListe);

  mPBDatumListe:= TStringList.Create;
  mPBDatumListe.Duplicates := TDuplicates.dupIgnore;
  mPBDatumListe.Sorted := true;
  mLoeschListe.AddObject('PB-Datum', mPBDatumListe);

  mKundeNrListe:= TStringList.Create;
  mKundeNrListe.Duplicates := TDuplicates.dupIgnore;
  mKundeNrListe.Sorted := true;
  mLoeschListe.AddObject('Kunde-Nr', mKundeNrListe);

  mKundeNameListe:= TStringList.Create;
  mKundeNameListe.Duplicates := TDuplicates.dupIgnore;
  mKundeNameListe.Sorted := true;
  mLoeschListe.AddObject('Kunde-Name', mKundeNameListe);

  mPaNrListe:= TStringList.Create;
  mPaNrListe.Duplicates := TDuplicates.dupIgnore;
  mPaNrListe.Sorted := true;
  mLoeschListe.AddObject('PA', mPaNrListe);

  mAnalyseNrListe:= TStringList.Create;
  mAnalyseNrListe.Duplicates := TDuplicates.dupIgnore;
  mAnalyseNrListe.Sorted := true;
  mLoeschListe.AddObject('Analyse-Nr', mAnalyseNrListe);

  mAnalyseNameListe:= TStringList.Create;
  mAnalyseNameListe.Duplicates := TDuplicates.dupIgnore;
  mAnalyseNameListe.Sorted := true;
  mLoeschListe.AddObject('Analyse-Name', mAnalyseNameListe);

  PruefsatzListe.SortPI_ULfd;
  mProcLevelID := LadisDB.mtPruef.FieldByName('ID').AsInteger;
  LadisDB.mtPruef.DisableControls;
  try
    LadisDB.mtPruef.First;
    while not LadisDB.mtPruef.Eof
    do begin
      if (LadisDB.mtPruef.FieldByName('Ok').AsInteger = 1)
      then begin
        mPrtSuchSatz := PruefsatzListe.FindPI_Ulfd( LadisDB.mtPruefPI.AsString,
                                                    LadisDB.mtPruefUlfd.AsInteger,
                                                    true // Ist sortiert
                                                    );
        mPI:= LadisDB.mtPruefPI.AsLargeInt;
        mPiText:= IntToStr(LadisDB.mtPruefPI.AsLargeInt);
        mUlfd:=LadisDB.mtPruefUlfd.AsInteger;
        mPB:= LadisDB.mtPruefPbNr.AsLargeInt;
        mPA:= LadisDB.mtPruefPaNr.AsInteger;
        mKundeNr:= LadisDB.mtPruefKundeNummer.AsInteger;
        mKundeName:= LadisDB.mtPruefKundeName1.AsString;
        mPB_Datum:= LadisDB.mtPruefPB_Datum.AsDateTime;
        mPB_DatumText:= LadisDB.mtPruefPB_Datum.AsString;
        mAnalyseNr:= LadisDB.mtPruefAnalyseart.AsInteger;
        mAnalyseName:= LadisDB.mtPruefAnalyseName.AsString;

        LadisDB.mtPruef.Delete;
        // Der Datensatz mit "PI;Ulfd" ist aus mtPruef gelöscht worden
        // Dataset-Cursor merken
        mLoopLevelID := LadisDB.mtPruef.FieldByName('ID').AsInteger;

//        // Prüfen, ob es noch weitere Datensätze mit der PI gibt.
//        if not LadisDB.mtPruef.Locate('PI',mPI,[])
//        then mPiListe.Add(IntToStr(mPI));
//
//        // Prüfen, ob es noch weitere Datensätze mit dem PB gibt.
//        if not LadisDB.mtPruef.Locate('PBNr',mPB,[])
//        then mPbListe.Add(IntToStr(mPB));
//
//        // Prüfen, ob es noch weitere Datensätze mit der PA gibt.
//        if not LadisDB.mtPruef.Locate('PaNr',mPA,[])
//        then mPaNrListe.Add(IntToStr(mPA));
//
//        // Prüfen, ob es noch weitere Datensätze mit der Kunden-Nr gibt.
//        if not LadisDB.mtPruef.Locate('KundeNummer',mKundeNr,[])
//        then begin
//          mKundeNrListe.Add(IntToStr(mKundeNr));
//          mKundeNameListe.Add(mKundeName);
//        end;
//
//        // Prüfen, ob es noch weitere Datensätze mit der Analysen-Nr gibt.
//        if not LadisDB.mtPruef.Locate('Analyseart',mAnalyseNr,[])
//        then begin
//          mAnalyseNrListe.Add(IntToStr(mAnalyseNr));
//          mAnalyseNameListe.Add(mAnalyseName);
//        end;
//
//        // Prüfen, ob es noch weitere Datensätze mit dem PB-Datum gibt.
//        if not LadisDB.mtPruef.Locate('PB_Datum',mPB_Datum,[])
//        then mPBDatumListe.Add(mPB_DatumText);

        LadisDB.mtPruef.Locate('ID',mLoopLevelID,[]);
      end
      else LadisDB.mtPruef.Next;
    end;//while
    LadisDB.mtPruef.Locate('ID',mProcLevelID,[]);
    PostMessage(MsgWin, cOnPruefauftragGeloescht, Integer(mLoeschListe),0);
    Application.ProcessMessages;
  finally
    mPiListe.Free;
    mPbListe.Free;
    mKundeNrListe.Free;
    mKundeNameListe.Free;
    mPaNrListe.Free;
    mPBDatumListe.Free;
    mAnalyseNrListe.Free;
    mAnalyseNameListe.Free;
    mLoeschListe.Free;
    LadisDB.mtPruef.EnableControls;
  end;
end;

procedure TProbeManager.DelProbe(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
var
  mProbensatz : ProbenType;
  mPrArr: PruefArraySatznrType;
  mPi64: Int64;
  i: integer;
begin
exit;
  mProbensatz := aProbe.LadisProbe;
  Clear(mPrArr, Sizeof(mPrArr));

  for i := 1 to MaxPruefAuftrag
  do begin
    if (mProbensatz.PruefAuftrag[i].Art > 0)
    then mPrArr[i] := PruefVz.ReadStr(GetPruefKey(mProbensatz.PiDat, mProbensatz.PiLfd, i));
  end; //for

  if (aProbe.MonatJahr > 0)
  then begin
    OpenArchiv(aProbe.MonatJahr);
    try
      DelArchiv(aProbe.SatzNr, mProbensatz, mPrArr);
    finally
      CloseArchiv();
    end;
  end
  else DelOffen(aProbe.SatzNr, mProbensatz, mPrArr);

  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then fProtokoll.Add(Format('Datei: "%s" -> Satz-Nr: %d - Probe gelöscht -> Null-PI',[aProbe.Datei,aProbe.SatzNr]))
  else if(aLadisActionContext = TLadisActionContext.lacProbenDup)
  then fProtokoll.Add(Format('Datei: "%s" -> Satz-Nr: %d - Probe gelöscht -> PI %s ist mehrfach vorhanden',[aProbe.Datei,aProbe.SatzNr,aProbe.GetPI]));
end;

procedure TProbeManager.DoAbbruch(aObject: TObject);
begin
  if LadisJaNein('Abbrechen?')
  then Abbruch := true;
end;

procedure TProbeManager.DoDuplikate(aAbDatum: TDateTime; aTraceAction, aNurInfo: Boolean);
var
  i: integer;
begin
  fProtokoll.Clear;
  fProbeData.LadeProbenDupAllRows(aAbDatum);
  fProbeData.LadeProbenPruefauftrgaDupAllRows(aAbDatum);
  fProbeData.LadePruefDupAllRows(aAbDatum);

  if(aNurInfo)
  then begin
    fProbeData.qrProbeDup.First;
    while not fProbeData.qrProbeDup.Eof
    do begin
      try
        fProtokoll.Add(Format('Probe -> PI %s --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
                              [fProbeData.qrProbeDup.FieldByName('PiNr').AsString,
                               fProbeData.qrProbeDup.FieldByName('REC_ID').AsInteger]));
      finally
        fProbeData.qrProbeDup.Next;
      end;
    end;//while

    fProbeData.qrProbepruefAuftragDup.First;
    while not fProbeData.qrProbepruefAuftragDup.Eof
    do begin
      try
        fProtokoll.Add(Format('Probe-Prüfauftrag -> PI %s P_Ulfd %d --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
                              [fProbeData.qrProbepruefAuftragDup.FieldByName('PiNr').AsString,
                               fProbeData.qrProbepruefAuftragDup.FieldByName('P_Ulfd').AsInteger,
                               fProbeData.qrProbepruefAuftragDup.FieldByName('REC_ID').AsInteger]));

      finally
        fProbeData.qrProbepruefAuftragDup.Next;
      end;
    end;//while

    fProbeData.qrPruefDup.First;
    while not fProbeData.qrPruefDup.Eof
    do begin
      try
        fProtokoll.Add(Format('Prüf -> PI %s Ulfd %d --- DB-Datensatz ist mehrfach vorhanden! - Rec_ID %d',
                              [fProbeData.qrPruefDup.FieldByName('PiNr').AsString,
                               fProbeData.qrPruefDup.FieldByName('Ulfd').AsInteger,
                               fProbeData.qrPruefDup.FieldByName('REC_ID').AsInteger]));

      finally
        fProbeData.qrPruefDup.Next;
      end;
    end;//while

    DoLadisProbenDuplikate(aAbDatum,
                           //TLadisProbenDuplikateFn
                           DupInfo,
                           //TLadisProbenNullPiFn
                           DupInfo,
                           aTraceAction,
                           aNurInfo
                           );
  end else
  begin
    // Loesche DB-Duplikate
    fProbeData.LoescheProbenDuplikate(aAbDatum,
                                      // TAfterDelDup
                                      procedure(aDelProc: TADOStoredProc)
                                      begin
                                        fProbeData.qrProbeDup.First;
                                        while not fProbeData.qrProbeDup.Eof
                                        do begin
                                          try
                                            if(aDelProc.Locate('Rec_ID',fProbeData.qrProbeDup.FieldByName('Rec_ID').AsInteger,[]))
                                            then continue;

                                            Trace(Format('Probe -> DB-Datensatz (Rec_ID %d) Wurde gelöscht! PI %s war mehrfach vorhanden.',
                                                         [fProbeData.qrProbeDup.FieldByName('REC_ID').AsInteger,
                                                          fProbeData.qrProbeDup.FieldByName('PiNr').AsString]))
                                          finally
                                            fProbeData.qrProbeDup.Next;
                                          end;
                                        end;//while
                                      end
                                      );

    fProbeData.LoescheProbePruefauftragDuplikate( aAbDatum,
                                                  // TAfterDelDup
                                                  procedure(aDelProc: TADOStoredProc)
                                                  begin
                                                    fProbeData.qrProbepruefAuftragDup.First;
                                                    while not fProbeData.qrProbepruefAuftragDup.Eof
                                                    do begin
                                                      try
                                                        if(aDelProc.Locate('Rec_ID',fProbeData.qrProbepruefAuftragDup.FieldByName('Rec_ID').AsInteger,[]))
                                                        then continue;

                                                        Trace(Format('Probe-Prüfauftrag -> DB-Datensatz (Rec_ID %d) wurde gelöscht! PI %s und P_Ulfd %d waren mehrfach vorhanden.',
                                                                     [fProbeData.qrProbepruefAuftragDup.FieldByName('REC_ID').AsInteger,
                                                                      fProbeData.qrProbepruefAuftragDup.FieldByName('PiNr').AsString,
                                                                      fProbeData.qrProbepruefAuftragDup.FieldByName('P_Ulfd').AsInteger]))
                                                      finally
                                                        fProbeData.qrProbepruefAuftragDup.Next;
                                                      end;
                                                    end;//while
                                                  end
                                                  );

    fProbeData.LoeschePruefDuplikate( aAbDatum,
                                      // TAfterDelDup
                                      procedure(aDelProc: TADOStoredProc)
                                      begin
                                        fProbeData.qrPruefDup.First;
                                        while not fProbeData.qrPruefDup.Eof
                                        do begin
                                          try
                                            if(aDelProc.Locate('Rec_ID',fProbeData.qrPruefDup.FieldByName('Rec_ID').AsInteger,[]))
                                            then continue;

                                            Trace(Format('Prüf -> DB-Datensatz (Rec_ID %d) wurde gelöscht! PI %s und Ulfd %d waren mehrfach vorhanden.',
                                                         [fProbeData.qrPruefDup.FieldByName('REC_ID').AsInteger,
                                                          fProbeData.qrPruefDup.FieldByName('PiNr').AsString,
                                                          fProbeData.qrPruefDup.FieldByName('Ulfd').AsInteger]))
                                          finally
                                            fProbeData.qrPruefDup.Next;
                                          end;
                                        end;//while
                                      end
                                      );
    // Loesche Ladis-Duplikate
    DoLadisProbenDuplikate(aAbDatum,
                           //TLadisProbenDuplikateFn
                           DelProbe,
                           //TLadisProbenNullPiFn
                           DelProbe,
                           aTraceAction,
                           aNurInfo
                           );
  end;//if

//  for I := 0 to fInfoListe.Count - 1
//  do Trace(fInfoListe[i]);
  SaveProtokoll;
  TDatei.StaticCheckProtokollOrdner(ProtokollOrdner, 'txt');
end;

procedure TProbeManager.DoLadisProbenDuplikate(aAbDatum: TDateTime; aDoLadisProbenDuplikateFn: TLadisProbenDuplikateFn; aDoLadisProbenNullPiFn: TLadisProbenNullPiFn; aTraceAction, aNurInfo: Boolean);
var
  i: Integer;
  mSuchListe: TProbenListe;
  mPiListe: TStringlist;
  mPi64: Int64;
  mSuchListeMin: integer;
begin
  fProbenListe.NurLaufende := false;
  fProbenListe.MitInfo := false;
  fProbenListe.Clear;
  fProbenListe.FuelleAusLadis(aAbDatum, now);

  if(fProbenListe.Count < 2)
  then exit;

  if(aNurInfo)
  // Wenn der Modus "nur Info" ist, müssen Datensätze in der Suchliste sein.
  then mSuchListeMin := 0
  // Wenn der Modus nicht „nur Info“ ist, werden die Datensätze in der Suchliste miteinander auf Duplikate geprüft.
  // Daher muss mehr als ein Datensatz vorhanden sein.
  else mSuchListeMin := 1;

  mPiListe:= TStringlist.Create;
  mSuchListe := TProbenListe.Create();
  try
    mPiListe.Duplicates := TDuplicates.dupIgnore;
    mPiListe.Sorted := true;

    for I := 0 to fProbenListe.Count - 1
    do begin
      TryStrToInt64(fProbenListe[i].GetPI, mPI64);
      if(mPi64 <= 0)
      then begin
        if aTraceAction
        then aDoLadisProbenNullPiFn(fProbenListe[i], TLadisActionContext.lacNullPI)
        else aDoLadisProbenNullPiFn(fProbenListe[i], TLadisActionContext.lacOhne);

        Continue;
      end;//if

      mPiListe.Add(fProbenListe[i].GetPI);
    end;//for

    fProbenListe.Sort(TProbenListe.TSortPi.Create);
    for I := 0 to mPiListe.Count - 1
    do begin
      mSuchListe.Clear;
      fProbenListe.FindPI(mPiListe[i], mSuchListe, true);

      if(mSuchListe.Count < 2)
      then continue;

      while(mSuchListe.Count > mSuchListeMin)
      do begin
        if aTraceAction
        then aDoLadisProbenDuplikateFn(mSuchListe[0], TLadisActionContext.lacProbenDup)
        else aDoLadisProbenDuplikateFn(mSuchListe[0], TLadisActionContext.lacOhne);

        mSuchListe.Delete(0);
      end;//if
    end;//for
  finally
    mPiListe.Free;
    mSuchListe.Free;
  end;
end;

procedure TProbeManager.DupInfo(aProbe: TProbe; aLadisActionContext: TLadisActionContext);
begin
  if(aLadisActionContext = TLadisActionContext.lacNullPI)
  then fProtokoll.Add(Format('Datei: "%s" -> Satz-Nr: %d - Probe -> Null-PI',[aProbe.Datei,aProbe.SatzNr]))
  else if(aLadisActionContext = TLadisActionContext.lacProbenDup)
  then fProtokoll.Add(Format('Datei: "%s" -> Satz-Nr: %d - Probe -> PI %s ist mehrfach vorhanden',[aProbe.Datei,aProbe.SatzNr,aProbe.GetPI]));
end;

procedure TProbeManager.EvalProbenAbschluss;
begin
end;

function TProbeManager.GetProtokollOrdner: string;
begin
  result := IncludeTrailingPathDelimiter(IncludeTrailingPathDelimiter(NormDirVz) + 'Duplikat-Protokolle');
end;

procedure TProbeManager.LadeEinenPruefauftrag(const aPI: string; aUlfd: Integer);
var
  mIndex: integer;
  mPruefSatz: TPruefsatz;
  mPtrProbe: TProbe;
  I: Integer;
begin
  KundenListe.Clear;
  KundenListe.FuelleAusLadis;
  KundenListe.Sort(TKundenListe.TSortKundeNr.Create);
  AnalysenListe.Clear;
  AnalysenListe.FuelleAusLadis;
  AnalysenListe.Sort(TAnalysenListe.TSortAnalyseNr.Create);

  if not ProbenListe.FindFirst(aPI, mPtrProbe)
  then begin
    if not ProbenListe.AddEineProbe(aPI)
    then begin
      SendMessage(MsgWin, cOnProbeNichtGefunden, Integer(PChar(aPI)), 0);
      exit;
    end;
    mPtrProbe := ProbenListe.Last;
  end;


  if(aUlfd <= 0)
  then begin
    for I := 1 to MaxPruefAuftrag
    do LadeEinenPruefauftragPrim(aPI,i);
  end
  else LadeEinenPruefauftragPrim(aPI,aULfd);
end;

procedure TProbeManager.LadeEinenPruefauftragPrim(const aPI: string; aUlfd: Integer);
var
  mIndex: integer;
  mPruefSatz: TPruefsatz;
  I: Integer;
begin
  mPruefSatz := PruefsatzListe.FindPI_Ulfd(aPI, aULfd);
  if(not Assigned(mPruefSatz))
  then begin
    //  Speicher wird für mPrüfAufsatz in AddEinenPrüfauftrag angefordert.
    if not PruefsatzListe.AddEinenPruefauftrag(aPI, aUlfd, mPruefSatz)
    then begin
      SendMessage(MsgWin, cOnPruefauftragNichtGefunden, Integer(PChar(aPI)), 0);
      exit;
    end;
    PruefsatzToMemTable(mPruefSatz);
  end
  else PruefsatzToMemTable(mPruefSatz);
end;

procedure TProbeManager.LadeEineProbe(const aPI: string);
begin
  if ProbenListe.AddEineProbe(aPI)
  then begin

  end
  else SendMessage(MsgWin, cOnProbeNichtGefunden, Integer(PChar(aPI)), 0);
end;

procedure TProbeManager.LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
var
  mPIStr: string;
  I: Integer;
  mLadisProbe: ProbenType;
  mMonatJahrListe: TNummernListe;
begin
  ProbenListe.Clear;
  mMonatJahrListe := TNummernListe.Create;
  LadisDB.mtProbe.DisableControls;
  LadisDB.mtProbe.ReadOnly := False;
  try
    for I := 1 to 12
    do begin
      mPIStr := Copy(IntToStr(aJahr), 3, 2);
      mPIStr := mPIStr + JclStrings.StrPadLeft(IntToStr(I), 2, '0');
      mPIStr := mPIStr + '010001';
      FillChar(mLadisProbe, SizeOf(mLadisProbe), 0);
      mLadisProbe.PIDat := TProbe.StaticExtractPiDat(mPIStr);
      mMonatJahrListe.Add(GetMJausDat(mLadisProbe.PIDat));
    end; // for

    if (mMonatJahrListe.Count > 0)
    then begin
      ProbenListe.FuelleAusArchiv(mMonatJahrListe);

      for I := 0 to ProbenListe.Count - 1
      do LadisDB.IU_Probe(ProbenListe[I]);
    end;

    aDatasource.Dataset := LadisDB.mtProbe;
    LadisDB.mtProbe.ReadOnly := true;
    LadisDB.mtProbe.EnableControls;
  finally
    mMonatJahrListe.Free;
  end;
end;

procedure TProbeManager.LadePruef(aVonDatum, aBisDatum: TDateTime; aNurLaufende: Boolean; aAbbruchFn: TNotifyEvent);
var
  i : integer;
  mCmpJahr: Integer;
  mProgressbarData: TProgressbarHelper;
  mModuloWert : integer;
  mOrgFilterStatus : Boolean;
begin
  Abbruch := false;
  mOrgFilterStatus := LadisDB.mtPruef.Filtered;
  PruefsatzListe.Abbruch := false;
  PruefsatzListe.onAbbruch := aAbbruchFn;
  PruefsatzListe.NurLaufende := aNurLaufende;
  ProbenListe.Abbruch := false;
  ProbenListe.onAbbruch := aAbbruchFn;
  ProbenListe.NurLaufende := aNurLaufende;

  ProbenListe.Clear;
  ProbenListe.FuelleAusLadis(aVonDatum,aBisDatum);

  if Abbruch
  then exit;

  if(ProbenListe.Count = 0)
  then begin
    LadisMessage('Keine Proben gefunden');
    exit;
  end;

  PruefsatzListe.Clear;
  PruefsatzListe.FuelleAusLadis(aVonDatum,aBisDatum);

  if Abbruch
  then exit;

  if(PruefsatzListe.Count = 0)
  then begin
    LadisMessage('Keine Prüfaufträge gefunden');
    exit;
  end;

  KundenListe.Clear;
  KundenListe.FuelleAusLadis;
  AnalysenListe.Clear;
  AnalysenListe.FuelleAusLadis;

  mProgressbarData:= TProgressbarHelper.Create(Integer(self), aAbbruchFn);
  try
    mProgressbarData.Info := 'Lade Prüf-Aufträge';
    mProgressbarData.UntenText := '';
    mProgressbarData.Max := PruefsatzListe.count;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarData));

    LadisDB.mtPruef.LogChanges := false;
    LadisDB.mtPruef.DisableControls;
    LadisDB.mtPruef.Filtered := False;

    AnalysenListe.Sort(TAnalysenListe.TSortAnalyseNr.Create);
    ProbenListe.Sort(TProbenListe.TSortPi.Create);
    KundenListe.Sort(TKundenListe.TSortKundeNr.Create);
    mModuloWert := Max(1, (PruefsatzListe.count-1) div 100);
    mProgressbarData.StepCount := mModuloWert;

    for I := 0 to PruefsatzListe.count-1
    do begin
      if Abbruch
      then exit;

      mProgressbarData.UntenText := Format('%d/%d',[i+1,PruefsatzListe.count]);
      PruefsatzToMemTable(PruefsatzListe[i]);

      if(i mod mModuloWert = 0)
      then begin
        PostMessage(MsgWin,cOnPruefsatzInMemTable,0,0);
        Application.ProcessMessages;
        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));
      end; //if
    end; //for
    LadisDB.mtPruef.LogChanges := true;
    LadisDB.mtPruef.Filtered := mOrgFilterStatus;
    LadisDB.mtPruef.First;
    LadisDB.mtPruef.EnableControls;
  finally
    mProgressbarData.Info := '';
    mProgressbarData.UntenText := '';
    PostMessage(MsgWin,cOnPruefsatzInMemTable,Integer(TProgressbarAction.pbaEnd),0);
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarData));
    Application.ProcessMessages;
    mProgressbarData.Free;
  end;
end;

procedure TProbeManager.onDestroyFehlerForm(aSender: TObject);
begin
  fInfoForm := nil;
end;

procedure TProbeManager.PBtoPortal;
var
  mAltIndex: integer;
  mPtrProbe: TProbe;
  mInfo: TStringlist;
  mPtrAnalyse: TAnalyse;
  mDateiname: string;
  mOk: Boolean;
  mPtrPruefSatz: TPruefsatz;
  mFehlerID: Integer;
begin
  LadisDB.mtPruef.DisableControls;
  mInfo:= TStringlist.Create;
  try
    PruefsatzListe.Sort(TPruefsatzListe.TSortUlfd.Create);
    AnalysenListe.Sort(TAnalysenListe.TSortAnalyseNr.Create);
    ProbenListe.Sort(TProbenListe.TSortPi.Create);
    mAltIndex := LadisDB.mtPruefID.AsInteger;
    fProbeManagerInfo.FehlerMemData.mtFehler.DisableControls;
    fProbeManagerInfo.FehlerMemData.mtFehler.EmptyDataSet;
    LadisDB.mtPruef.First;
    while not LadisDB.mtPruef.Eof
    do begin
      try
        if(LadisDB.mtPruefOk.AsInteger = 1)
        then begin
          mInfo.Clear;
          mOk := true;
          mDateiname := '';
          //
          if (not ProbenListe.FindFirst(LadisDB.mtPruefPI.AsString,mPtrProbe, true))
          then mInfo.Add(Format('Probe nicht gefunden',[LadisDB.mtPruefPI.AsString]));

          if(mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art <= 0)
          then mInfo.Add(Format('Probe %s --- Analyse mit Lfd-Nr. %d --- Analyse-Nr. nicht vorhanden',
                                  [LadisDB.mtPruefPI.AsString,
                                   LadisDB.mtPruefULfd.AsInteger]));

          mPtrAnalyse := AnalysenListe.FindByAnalyseNr(mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art, true);
          if not Assigned(mPtrAnalyse)
          then mInfo.Add(Format('Analyse %d nicht in Arbeitsliste vorhanden!',[mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art]));

          if(not mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].PruefErgebnis in [1..3])
          then mInfo.Add(Format('Probe %s --- Analyse %d mit Lfd-Nr. %d --- Prüf-Ergebnis für PB unzulässig!',
                                  [LadisDB.mtPruefPI.AsString,
                                   mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art,
                                   LadisDB.mtPruefULfd.AsInteger]));

          if(LadisDB.mtPruefPbNr.AsLargeInt <= 0)
          then mInfo.Add(Format('Probe %s --- Analyse %d mit Lfd-Nr. %d --- Keine PB-Nummer vorhanden!',
                                  [LadisDB.mtPruefPI.AsString,
                                   mPtrProbe.ProbePruefauftraege[LadisDB.mtPruefULfd.AsInteger].Art,
                                   LadisDB.mtPruefULfd.AsInteger]));


          // Wenn nichts in mInfo steht, ist alles ok.
          if(mInfo.Count = 0)
          then begin
            mPtrPruefSatz := PruefsatzListe.FindPI_Ulfd(LadisDB.mtPruefPI.AsString,
                                                     LadisDB.mtPruefULfd.AsInteger,
                                                     true // Ist sortiert
                                                     );
            if(Assigned(mPtrPruefSatz))
            then begin
              mDateiname := LogExportPB2Web(mPtrPruefSatz.LadisPruefsatz,
                                            LadisDB.mtPruefKundeNummer.AsInteger);
              mInfo.Add(Format('Daten in Datei "..\%s" geschrieben',[mDateiname]));
            end else
            begin
              mOk := false;
              mInfo.Add('Prüfsatz nicht in Arbeitsliste vorhanden!');
            end;//if
          end else mOk := false;

          if fProbeManagerInfo.FehlerMemData.mtFehler.Locate('PB',LadisDB.mtPruefPbNr.Text,[])
          then mFehlerID := fProbeManagerInfo.FehlerMemData.mtFehler.FieldByName('ID').AsInteger
          else mFehlerID := 0;

          fProbeManagerInfo.AddFehler(LadisDB.mtPruefPI.AsLargeInt,
                                      LadisDB.mtPruefPbNr.Text,
                                      LadisDB.mtPruefAnalyseart.AsInteger,
                                      LadisDB.mtPruefAnalyseName.AsString,
                                      LadisDB.mtPruefKundeNummer.AsInteger,
                                      LadisDB.mtPruefKundeName1.AsString,
                                      mInfo.Text,
                                      TPath.GetFileName(mDateiname),
                                      mOk,
                                      0, // ProbeRef wird hier nicht gebraucht
                                      LadisDB.mtPruefULfd.AsInteger,
                                      mFehlerID,
                                      fhlProbeManager
                                      );

        end;
      finally
        LadisDB.mtPruef.Next;
      end;
    end;//while

    LadisDB.mtPruef.Locate('ID',mAltIndex,[]);
    fProbeManagerInfo.FehlerMemData.mtFehler.First;
    fProbeManagerInfo.FehlerMemData.mtFehler.EnableControls;

    ShowInfo(nil,'Info --- "PB in Portal"');
  finally
    mInfo.Free;
    LadisDB.mtPruef.EnableControls;
  end;
end;

procedure TProbeManager.PruefsatzToMemTable(aPruefsatz: TPruefsatz; aRefToProbe: Integer = 0);
var
  mKundeNr: Integer;
  mFirma: string;
  mAnalysenName: string;
  mPtrAnalyse: TAnalyse;
  mLadisProbe: ProbenType;
  mPtrProbe: TProbe;
  mPrtKunde: TKunde;
begin
  mKundeNr := 0;
  mFirma := '';
  mAnalysenName := '';

  mPtrAnalyse := AnalysenListe.FindByAnalyseNr(aPruefsatz.LadisPruefsatz.Analyseart, true);
  if Assigned(mPtrAnalyse)
  then mAnalysenName := Strip(mPtrAnalyse.LadisAnalyse.Oberbegriff);
  //
  if(ProbenListe.FindFirst(aPruefsatz.GetPI,mPtrProbe, true))
  then begin
    mLadisProbe := mPtrProbe.LadisProbe;
    mPrtKunde := KundenListe.FindByKundeNr(GetKuNrFuerAuftrag(aPruefsatz.LadisPruefsatz.ULfd, mLadisProbe), true);
    if Assigned(mPrtKunde)
    then begin
      mFirma := Strip(mPrtKunde.LadisKunde.Firma);
      mKundeNr := mPrtKunde.LadisKunde.Nummer;
    end;
  end;

  LadisDB.IU_Pruef(aPruefsatz,
                   aRefToProbe,
                   mKundeNr,
                   mFirma,
                   mAnalysenName);
end;

procedure TProbeManager.SaveProtokoll;
begin
  ForceDirectories(ProtokollOrdner);

  if Trim(fProtokoll.Text) = ''
  then exit;

  fProtokoll.Insert(0,FormatDateTime('dd.mm.yyyy hh:nn:ss', now));
  fProtokoll.Add('');

  TFile.AppendAllText(TDatei.StaticUniqueFileName(ProtokollOrdner,'Duplikat-Protokoll','txt',uqfTag),fProtokoll.Text);
end;

procedure TProbeManager.SetAbbruch(Value: Boolean);
begin
  fAbbruch := Value;
  ProbenListe.Abbruch := Value;
  PruefsatzListe.Abbruch := Value;
end;

procedure TProbeManager.ShowInfo(aOwner: TComponent; const aCaption: string = 'Info');
var
  mMenuItem : TMenuItem;
  I: Integer;
begin
  if not Assigned(fInfoForm)
  then begin
    fInfoForm := TFehlerForm.Create(aOwner,self.ProbeManagerFehler);
    fInfoForm.Caption := aCaption;
    fInfoForm.OnDestroy := onDestroyFehlerForm;
    fInfoForm.mnOeffnePB_PDF.Visible := false;
    fInfoForm.mnAllePbOk.Visible := False;
    fInfoForm.mnAlleNichtOk.Visible := false;
    fInfoForm.mnAlleNochmalPruefen.Visible := false;
    fInfoForm.mnExtra01.Visible := False;
  end;//if

  fInfoForm.Show;
  Application.ProcessMessages;
end;

procedure TProbeManager.SortPruefDataset(const aIndexFieldName: string);
begin
  LadisDB.mtPruef.IndexFieldNames := aIndexFieldName;
end;

class procedure TProbeManager.StaticDoDuplikate(aAbDatum: TDateTime = 0);
var
  mProbeManager: TProbeManager;
  mInifile: TInifile;
  mNurInfo,
  mTraceAction,
  mTageZurueck: integer;
  s: string;
  mAbDatum: TDateTime;
begin
  mAbDatum := aAbDatum;
  mTraceAction := 0;

  if(aAbDatum = 0)
  then begin
    mInifile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
    try
      s := mInifile.ReadString('Duplikate','TageZurueckDuplikatKontrolle','180');

      if not TryStrToInt(s,mTageZurueck)
      then mTageZurueck := 180;

      s := mInifile.ReadString('Duplikate','TraceDuplicateAction','0');
      TryStrToInt(s,mTraceAction);

      s := mInifile.ReadString('Duplikate','NurInfo','1');
      TryStrToInt(s,mNurInfo);

      mAbDatum := now - mTageZurueck;
    finally
      mInifile.Free;
    end;
  end;//if

  mProbeManager := TProbeManager.Create();
  try
    mProbeManager.DoDuplikate(mAbDatum, Boolean(mTraceAction), Boolean(mNurInfo));
  finally
    mProbeManager.Free;
  end;
end;

class procedure TProbeManager.StaticEvalProbenAbschluss;
var
  mFileSize : Integer;
  mAbbruch: Boolean;
  mVorlauf: Boolean;
begin
  mAbbruch := false;
  // mFileSize setzen (Laufende Proben)
  mFileSize := fFilesize(fProben);
  mVorlauf := true;
  // Suche nach abzuschliessenden Proben starten
  TLadisProgressForm.StaticShowProgressSingle('Proben abschliessen',
                                              mFileSize,
                                              'Suche abzuschliessende Proben',
                                              '', // aCaptionBottom1
                                              true, // aShowListbox,
                                              true, //aListboxScrollbars
                                              true, // aShowButton
                                              false, // aAutoClose
                                              false, // aResizeable
                                              true, // aFreeOnClose
                                              '', // aButtonCaption
                                              //TListboxItemLeftClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              var
                                                s : string;
                                                mPI64: int64;
                                              begin
                                                s := JclStrings.StrKeepChars(aListBoxItem, Typen.cZiffern);
                                                if TryStrToInt64(s,mPI64)
                                                then PostMessage( Application.MainFormHandle,cOnShowProbe,mPI64,0)
                                                else LadisMessage(Format('PI nicht aus Listen-Eintrag "%s" erkannt!',[aListBoxItem]));
                                              end,
                                              // TLadisProgressOnCloseClick
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                i,j,mAnzahlAbgeschlossen : Integer;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                                s : string;
                                                mPrArr: PruefArraySatznrType;
                                              begin
                                                aLadisProgressForm.Caption := 'Proben abschliessen';
                                                aLadisProgressForm.ProgressBar1.Max := aLadisProgressForm.Listbox.Count;
                                                aLadisProgressForm.btnAktion.Enabled := true;

                                                if not mVorlauf
                                                and(aLadisProgressForm.Listbox.Count > 0)
                                                then begin
                                                  aLadisProgressForm.SetAktionButtonCaption('Abbruch');
                                                  // Den Anwender fragen, ob er die Proben in  der Liste abschließen möchte.
                                                  if not LadisJaNein(Format('%d Proben abschliessen?',[aLadisProgressForm.Listbox.Count]))
                                                  then begin
                                                    // Der Anwender möchte die Proben NICHT abschließen
                                                    mAbbruch := true;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                    aLadisProgressForm.SetAktionButtonCaption('Fenster schliessen');
                                                    aLadisProgressForm.ListboxItemRightClick := nil;
                                                    aLadisProgressForm.Listbox.Hint := '';
                                                    aLadisProgressForm.Listbox.ShowHint := false;
                                                    exit;
                                                  end;//if
                                                  // Der Anwender möchte die Proben abschließen
                                                  mAnzahlAbgeschlossen := 0;
                                                  aLadisProgressForm.Abbruch := false;
                                                  mProbe:= TProbe.Create;
                                                  try
                                                    aLadisProgressForm.InProgress := true;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;

                                                    for i := 0 to aLadisProgressForm.Listbox.Count-1
                                                    do begin
                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        aLadisProgressForm.InProgress := false;
                                                        aLadisProgressForm.ProgressBar1.Position := 0;
                                                        aLadisProgressForm.btnAktion.Enabled := true;
                                                        break;
                                                      end;//if

                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;

                                                      s := JclStrings.StrKeepChars(aLadisProgressForm.Listbox.Items[i], Typen.cZiffern);
                                                      // Die abzuschließende Probe laden
                                                      if not mProbe.LoadProbe(s)
                                                      // Probe konnte nicht geladen werden
                                                      then Continue;

                                                      aLadisProgressForm.ProgressBar1.StepBy(1);
                                                      Application.ProcessMessages;
                                                      mProbensatz := mProbe.LadisProbe;
                                                      // Abschluß-Daten setzen
                                                      mProbensatz.Abgeschlossen := 1;
                                                      Clear(mPrArr, Sizeof(mPrArr));
                                                      for j := 1 to MaxPruefAuftrag
                                                      do begin
                                                        if (mProbensatz.PruefAuftrag[j].Art > 0)
                                                        then mPrArr[j] := PruefVz.ReadStr(GetPruefKey(mProbensatz.PiDat, mProbensatz.PiLfd, j));
                                                      end; //for
                                                      // Proben-Archiv öffnen
                                                      try
                                                        OpenArchiv(GetMjAusDat(mProbensatz.PiDat));
                                                        // Probe in Archiv speichern
                                                        AddArchiv(mProbensatz, mPrArr);
                                                      finally
                                                        CloseArchiv();
                                                      end;
                                                      // Probe aus offenen Daten löschen
                                                      mProbe.LadisProbe := mProbensatz;
                                                      DelOffen(mProbe.SatzNr, mProbensatz, mPrArr);
                                                      aLadisProgressForm.Listbox.Items[i] := Format('PI %s abgeschlossen',[mProbe.GetPI]);
                                                      Inc(mAnzahlAbgeschlossen);
                                                    end;//for

                                                    aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben abgeschlossen - Fenster schliessen',[mAnzahlAbgeschlossen]));
                                                  finally
                                                    mProbe.Free;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                  end;
                                                end;//if
                                              end,
                                              // TLadisProgressAction
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                pn, sn, i : Integer;
                                                found: Boolean;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                              begin
                                                // Nach Proben suchen, die nicht abgeschlossen sind, aber jede ihre Analysen
                                                mProbe:= TProbe.Create;
                                                try
                                                  for sn := 1 to mFileSize-1
                                                  do begin
                                                    FillChar(mProbensatz,SizeOf(mProbensatz),0);
                                                    // Die zu prüfende Probe laden
                                                    LoadProbe(sn, mProbensatz);
                                                    if (mProbensatz.PIDat <= 0)
                                                    // Probe konnte nicht geladen werden
                                                    then continue;

                                                    mProbe.LadisProbe := mProbensatz;
                                                    aLadisProgressForm.ProgressBar1.StepBy(1);
                                                    Application.ProcessMessages;
                                                    // Prüfe, ob die aktuelle Probe nicht abgeschlossen ist, aber jede ihre Analysen
                                                    if mProbe.EvalAbschluss(false, // aAbschlussWennKeineAnalysenVorhanden
                                                                            aLadisProgressForm)
                                                    then begin
                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        break;
                                                      end;//if

                                                      i := aLadisProgressForm.Listbox.Items.Add(Format('PI %s sollte abgeschlossen werden.',[mProbe.GetPI]));
                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;
                                                    end;//if
                                                  end;//for

                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;

                                                  if(aLadisProgressForm.Listbox.Count > 0)
                                                  then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                  else begin
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                    LadisMessage('Keine abzuschliessenden Proben gefunden');
                                                  end;
                                                finally
                                                  mProbe.Free;
                                                  mVorlauf := false;
                                                end;
                                              end,// <<< TLadisProgressAction
                                              'Linksklick öffnet Probe / Rechtsklick löscht Zeile', // aListboxHint
                                              //TListboxItemRightClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              begin
                                                if(aListItemIndex < 0)
                                                then exit;

                                                aLadisProgressForm.Listbox.UnselectAll;
                                                aLadisProgressForm.Listbox.Selected[aListItemIndex] := true;

                                                if LadisJaNein('Zeile löschen?')
                                                then aLadisProgressForm.Listbox.Items.Delete(aListItemIndex);

                                                if(aLadisProgressForm.Listbox.Count > 0)
                                                then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                else begin
                                                  aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;
                                                  aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                end;//if
                                              end
                                              );
end;

procedure TProbeManager.StaticPruefeMehrfachPI;
var
  mFileSize : Integer;
  mAbbruch: Boolean;
  mVorlauf: Boolean;
begin
exit;
  mAbbruch := false;
  // mFileSize setzen (Laufende Proben)
  mFileSize := fFilesize(fProben);
  mVorlauf := true;
  // Suche nach abzuschliessenden Proben starten
  TLadisProgressForm.StaticShowProgressSingle('Proben abschliessen',
                                              mFileSize,
                                              'Suche abzuschliessende Proben',
                                              '', // aCaptionBottom1
                                              true, // aShowListbox,
                                              true, //aListboxScrollbars
                                              true, // aShowButton
                                              false, // aAutoClose
                                              false, // aResizeable
                                              true, // aFreeOnClose
                                              '', // aButtonCaption
                                              //TListboxItemLeftClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              var
                                                s : string;
                                                mPI64: int64;
                                              begin
                                                s := JclStrings.StrKeepChars(aListBoxItem, Typen.cZiffern);
                                                if TryStrToInt64(s,mPI64)
                                                then PostMessage( Application.MainFormHandle,cOnShowProbe,mPI64,0)
                                                else LadisMessage(Format('PI nicht aus Listen-Eintrag "%s" erkannt!',[aListBoxItem]));
                                              end,
                                              // TLadisProgressOnCloseClick
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                i,mAnzahlAbgeschlossen : Integer;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                                s : string;
                                              begin
                                                aLadisProgressForm.Caption := 'Proben abschliessen';
                                                aLadisProgressForm.ProgressBar1.Max := aLadisProgressForm.Listbox.Count;
                                                aLadisProgressForm.btnAktion.Enabled := true;

                                                if not mVorlauf
                                                and(aLadisProgressForm.Listbox.Count > 0)
                                                then begin
                                                  aLadisProgressForm.SetAktionButtonCaption('Abbruch');

                                                  if not LadisJaNein(Format('%d Proben abschliessen?',[aLadisProgressForm.Listbox.Count]))
                                                  then begin
                                                    mAbbruch := true;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                    aLadisProgressForm.SetAktionButtonCaption('Fenster schliessen');
                                                    aLadisProgressForm.ListboxItemRightClick := nil;
                                                    aLadisProgressForm.Listbox.Hint := '';
                                                    aLadisProgressForm.Listbox.ShowHint := false;
                                                    exit;
                                                  end;//if

                                                  mAnzahlAbgeschlossen := 0;
                                                  aLadisProgressForm.Abbruch := false;
                                                  mProbe:= TProbe.Create;
                                                  try
                                                    aLadisProgressForm.InProgress := true;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;

                                                    for i := 0 to aLadisProgressForm.Listbox.Count-1
                                                    do begin
                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        aLadisProgressForm.InProgress := false;
                                                        aLadisProgressForm.ProgressBar1.Position := 0;
                                                        aLadisProgressForm.btnAktion.Enabled := true;
                                                        break;
                                                      end;//if

                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;

                                                      s := JclStrings.StrKeepChars(aLadisProgressForm.Listbox.Items[i], Typen.cZiffern);
                                                      if not mProbe.LoadProbe(s)
                                                      then Continue;

                                                      aLadisProgressForm.ProgressBar1.StepBy(1);
                                                      Application.ProcessMessages;
                                                      mProbensatz := mProbe.LadisProbe;
                                                      mProbensatz.Abgeschlossen := 1;
                                                      mProbe.LadisProbe := mProbensatz;
                                                      mProbe.SaveProbe;
                                                      aLadisProgressForm.Listbox.Items[i] := Format('PI %s abgeschlossen',[mProbe.GetPI]);
                                                      Inc(mAnzahlAbgeschlossen);
                                                    end;//for

                                                    aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben abgeschlossen - Fenster schliessen',[mAnzahlAbgeschlossen]));
                                                  finally
                                                    mProbe.Free;
                                                    aLadisProgressForm.InProgress := false;
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.ProgressBar1.Position := 0;
                                                    aLadisProgressForm.btnAktion.Enabled := true;
                                                  end;
                                                end;//if
                                              end,
                                              // TLadisProgressAction
                                              procedure(aLadisProgressForm: TLadisProgressForm)
                                              var
                                                pn, sn, i : Integer;
                                                found: Boolean;
                                                mProbensatz : ProbenType;
                                                mProbe: TProbe;
                                              begin
                                                // Nach Proben suchen, die nicht abgeschlossen sind, aber jede ihre Analysen
                                                mProbe:= TProbe.Create;
                                                try
                                                  for sn := 1 to mFileSize-1
                                                  do begin
                                                    LoadProbe(sn, mProbensatz);
                                                    mProbe.LadisProbe := mProbensatz;
                                                    aLadisProgressForm.ProgressBar1.StepBy(1);
                                                    Application.ProcessMessages;
                                                    // Prüfe, ob die aktuelle Probe nicht abgeschlossen ist, aber jede ihre Analysen
                                                    if mProbe.EvalAbschluss(false, //aAbschlussWennKeineAnalysenVorhanden
                                                                            aLadisProgressForm)
                                                    then begin

                                                      if aLadisProgressForm.Abbruch
                                                      then begin
                                                        mAbbruch := true;
                                                        break;
                                                      end;//if

                                                      i := aLadisProgressForm.Listbox.Items.Add(Format('PI %s sollte abgeschlossen werden.',[mProbe.GetPI]));
                                                      aLadisProgressForm.Listbox.UnselectAll;
                                                      aLadisProgressForm.Listbox.Selected[i] := true;
                                                    end;//if
                                                  end;//for

                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;

                                                  if(aLadisProgressForm.Listbox.Count > 0)
                                                  then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                  else begin
                                                    aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                    aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                    LadisMessage('Keine abzuschliessenden Proben gefunden');
                                                  end;
                                                finally
                                                  mProbe.Free;
                                                  mVorlauf := false;
                                                end;
                                              end,// <<< TLadisProgressAction
                                              'Linksklick öffnet Probe / Rechtsklick löscht Zeile', // aListboxHint
                                              //TListboxItemRightClick
                                              procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string)
                                              begin
                                                if(aListItemIndex < 0)
                                                then exit;

                                                aLadisProgressForm.Listbox.UnselectAll;
                                                aLadisProgressForm.Listbox.Selected[aListItemIndex] := true;

                                                if LadisJaNein('Zeile löschen?')
                                                then aLadisProgressForm.Listbox.Items.Delete(aListItemIndex);

                                                if(aLadisProgressForm.Listbox.Count > 0)
                                                then aLadisProgressForm.SetAktionButtonCaption(Format('%d Proben können abschlossen werden - Weiter',[aLadisProgressForm.Listbox.Count]))
                                                else begin
                                                  aLadisProgressForm.LadisProgressOnCloseClick := nil;
                                                  aLadisProgressForm.ProgressBar1.Position := 0;
                                                  aLadisProgressForm.InProgress := false;
                                                  aLadisProgressForm.btnAktion.Enabled := true;
                                                  aLadisProgressForm.SetAktionButtonCaption('Schliessen');
                                                end;//if
                                              end
                                              );
end;


end.
