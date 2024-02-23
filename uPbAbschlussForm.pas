unit uPbAbschlussForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics, uPbVersandManager,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uVersandData, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.StdCtrls, Vcl.Buttons, JvExButtons, JvBitBtn, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource,
  dSyncDB,uPbVersand;

type
  TPbAbschlussForm = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    btnAbschluss: TJvBitBtn;
    JvBitBtn2: TJvBitBtn;
    Grid: TJvDBUltimGrid;
    JvDBNavigator1: TJvDBNavigator;
    srcAbschluss: TJvDataSource;
    JvPanel4: TJvPanel;
    procedure btnAbschlussClick(Sender: TObject);
  private
    fVersandManager: TPbVersandManager;
    fVersandStatus: TPbVersandStatus;
  public
    constructor Create(aOwner: TComponent; aVersandManager: TPbVersandManager);
    class procedure StaticShow(aOwner: TComponent; aVersandManager: TPbVersandManager; aStatus: TPbVersandStatus); static;
    property VersandStatus: TPbVersandStatus read fVersandStatus write fVersandStatus;
  end;


implementation



uses
  Funktion, Sonstig, Calls, uProbe, uFehler, uFehlerMemData, uProbenAnalyse,
  uPruefsatz, uException;

{
************************************************************************************************************************************************************************************************************************************************* TPbAbschlussForm *************************************************************************************************************************************************************************************************************************************************
}
constructor TPbAbschlussForm.Create(aOwner: TComponent; aVersandManager: TPbVersandManager);
begin
  inherited Create(aOwner);
  fVersandManager:= aVersandManager;
end;

procedure TPbAbschlussForm.btnAbschlussClick(Sender: TObject);
begin
  Enabled := false;
  try
    if (VersandStatus = TPbVersandStatus.pbvsNeu)
    then fVersandManager.Versenden
    else if (VersandStatus = TPbVersandStatus.pbvsVersendet)
    then fVersandManager.VersandSpeichern;
  finally
    Enabled := true;
  end;
end;

class procedure TPbAbschlussForm.StaticShow(aOwner: TComponent; aVersandManager: TPbVersandManager; aStatus: TPbVersandStatus);
var
  mPbAbschlussForm: TPbAbschlussForm;
  i : integer;
  d: TDateTime;
  mVersandCheck: TVersandCheck;
  mIgnorList: TVersandCheckList;
  mOk: Boolean;
begin
  mOk := true;
  aVersandManager.AbschlussMitarbeiterNr.Clear;
  aVersandManager.AbschlussMitarbeiterNr.Add(IntToStr(Zugriff.Nummer));
  aVersandManager.PrepAbschlussDaten(aStatus);

  if aVersandManager.VersandDatasetDB.IsEmpty
  then begin
    // Keine Daten
    LadisMessage(['Keine Daten vorhanden!' ], mtInformation);
    exit;
  end;

  mIgnorList:= TVersandCheckList.Create;
  mPbAbschlussForm := TPbAbschlussForm.Create(aOwner, aVersandManager);
  try
    // Vorherige Fehler aus Mem-Table löschen
    aVersandManager.PbVersandFehler.Clear;
    aVersandManager.VersandDatasetDB.First;
    while not aVersandManager.VersandDatasetDB.Eof
    do begin
      try
        if not aVersandManager.PruefeGenehmigungen(
           aVersandManager.VersandData.mtVersandDtl,
           // TCheckEinenVersandFn
           function(aProbe: TProbe; aVersandCheck: TVersandCheck; const aPbNrText:string):Boolean
           begin
             // Es wird geprüft, ob die Probe mit PB-Nr geladen werden kann.
             result := aVersandManager.CheckEinenVersand(
                                           aVersandManager.VersandDatasetDB.FieldByname('PI').AsLargeInt,
                                           aPbNrText,
                                           aVersandManager.VersandDatasetDB.FieldByname('PB').AsString,
                                           aVersandManager.VersandDatasetDB.FieldByname('AnalyseNr').AsInteger,
                                           aVersandManager.VersandDatasetDB.FieldByname('AnalyseName').AsString,
                                           aVersandManager.VersandDatasetDB.FieldByname('KundeNr').AsInteger,
                                           aVersandManager.VersandDatasetDB.FieldByname('KundeName').AsString,
                                           aVersandManager.VersandDatasetDB.FieldByname('NurDatei').AsString,
                                           aVersandManager.VersandDatasetDB.FieldByname('ID').AsInteger,
                                           aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger,
                                           false, //BrukerFehlt
                                           aProbe,
                                           aVersandCheck);
           end,
           // TAddFehlerFn
           procedure(aVersandFehler: IFehler; aFehlerInfo: TStringlist)
           begin
              aVersandFehler.AddFehler(aVersandManager.VersandDatasetDB.FieldByname('PI').AsLargeInt,
                                       aVersandManager.VersandDatasetDB.FieldByname('PB').AsString,
                                       aVersandManager.VersandDatasetDB.FieldByname('AnalyseNr').AsInteger,
                                       aVersandManager.VersandDatasetDB.FieldByname('AnalyseName').AsString,
                                       aVersandManager.VersandDatasetDB.FieldByname('KundeNr').AsInteger,
                                       aVersandManager.VersandDatasetDB.FieldByname('KundeName').AsString,
                                       aFehlerInfo.Text,
                                       aVersandManager.VersandDatasetDB.FieldByname('NurDatei').AsString,
                                       false, // Ok
                                       aVersandManager.VersandDatasetDB.FieldByname('ID').AsInteger,
                                       aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger,
                                       aVersandFehler.FehlerMemData.LocateDB_ID(aVersandManager.VersandDatasetDB.FieldByname('ID').AsInteger),
                                       fhlProbeManager
                                       );
           end,
           // TPruefeEineGenehmigungFn
           function(aProbe: TProbe):Boolean
           var
             mLadisProbe: ProbenType;
             mPruefsatz: TPruefSatz;
           begin
             // Prüfen, ob die Genehmigungen im Portal geändert wurden.
             mLadisProbe := aProbe.LadisProbe;
    //         Es ist möglich, dass die Routine "StaticGenehmigungPruefAuftraege" mehrfach mit den gleichen Parametern aufgerufen wird.
    //         Das bedeutet, dass die gleichen Datensätze aus der Datenbank mehrfach geladen geladen werden müssen.
    //         Daher muss der Parameter "aResetChangeStatus" auf false gesetzt werden.
    //         Damit wird sichergestellt, dass die Daten aus der Datenbank auch mehr als einmal geladen werden können.
    //         Sonst funktioniert das Prüfen der Genehmigungen mit den gleichen Parametern nur beim ersten Aufruf.
             mPruefsatz:= TPruefSatz.Create;
             try
               if not (mPruefsatz.LoadPruefsatz(TPruefsatz.StaticGetPruefKey(mLadisProbe.PIDat,
                                                                             mLadisProbe.PILfd,
                                                                             aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger)))
               then raise ELadisException.CreateFmt('TPbVersandManager.PruefeDateiGenehmigungen'+#13#10+'PI%s - Ulfd: %d'+#13#10+'Analyse-Nr: %d - Analysename: %s'+#13#10+'Konnte Proben-Analyse nicht aus Ladis-Daten laden!',
                                                    [aVersandManager.VersandDatasetDB.FieldByname('PI').AsString,
                                                     aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger,
                                                     aVersandManager.VersandDatasetDB.FieldByname('AnalyseNr').AsInteger,
                                                     aVersandManager.VersandDatasetDB.FieldByname('AnalyseName').AsString]);

               aVersandManager.SyncData.GenehmigungPruefauftrag(mLadisProbe,
                                                                mPruefsatz,
                                                                false,// aResetChangeStatus -> Die Daten kommen aus der DB. Daher ist ein Update nicht nötig.
                                                                true // Probe speichern
                                                                );
             finally
               mPruefsatz.Free;
             end;

             aProbe.LadisProbe := mLadisProbe;
             result := aProbe.Genehmigt(aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger);
           end,
           mIgnorList,
           // TSucheVersandCheckFn
           function (aDataset: TDataset; aVersandCheckList: TVersandCheckList):TVersandCheck
           var
             mFindVersandCheckList: TVersandCheckList;
           begin
             mFindVersandCheckList:= TVersandCheckList.Create;
             try
               result := TVersandCheck.Create(aDataset.FieldByname('PB').AsString);
               aVersandCheckList.Add(result);

//               if not aVersandCheckList.FindPB(aDataset.FieldByname('PB').AsString, mFindVersandCheckLeist)
//               then begin
//               end
//               else result := TVersandCheck(mFindVersandCheckList[0]);
             finally
               mFindVersandCheckList.Free;
             end;
           end,
           nil, // TSucheVersandNotizenFn -> wird hier nicht gebraucht
           procedure(aGenehmigt: Boolean)
           begin
             if aVersandManager.VersandData.mtVersandMst.Locate('NurDateiname',
                                                                 aVersandManager.VersandDatasetDB.FieldByname('NurDatei').AsString, [])
             then begin
               aVersandManager.VersandData.mtVersandMst.Edit;
               aVersandManager.VersandData.mtVersandMst['Genehmigt'] := Integer(aGenehmigt);
               aVersandManager.VersandData.mtVersandMst.Post;
             end;//if
           end, // TAfterCheckAllVersandFn
           false // Fehler sind schon am Anfang der Schleife aus Dataset gelöscht worden. NICHT nochmal löschen!
           )
        then mOk := false;
      finally
        aVersandManager.VersandDatasetDB.Next;
      end;
    end;//while

    if (mOk = false)
    then begin
      // Die Daten sind gerade geprüft worden.
      // Wenn die Checkliste leer ist, wird kein Prüfen ausgelöst.
      { TODO -ccOnShowPbVersandFehler : cOnShowPbVersandFehler }
      PostMessage(aVersandManager.MsgWin,
                  cOnShowPbVersandFehler,
                  0,
                  0);
      Application.ProcessMessages;
      exit;
    end;//if

    mPbAbschlussForm.VersandStatus := aStatus;
    // aStatus = TPbVersandStatus.pbvsNeu
    if (aStatus = TPbVersandStatus.pbvsNeu)
    then begin
// TODO -cKomplette PI: Nur komplette PI prüfen
      mPbAbschlussForm.srcAbschluss.DataSet := aVersandManager.VersandDatasetDB;
      mPbAbschlussForm.Caption := 'Prüfberichte versenden';
      mPbAbschlussForm.btnAbschluss.Caption := 'Versenden';
      for I := 0 to mPbAbschlussForm.Grid.Columns.Count-1
      do begin
        // Der Versender wird ausgeblendet.
        if SameText(mPbAbschlussForm.Grid.Columns[i].FieldName,'Vorname')
        or SameText(mPbAbschlussForm.Grid.Columns[i].FieldName,'Nachname')
        then begin
          mPbAbschlussForm.Grid.Columns[i].Visible := false;
        end; // if
      end;//for
    end
    // aStatus = TPbVersandStatus.pbvsVersendet
    else if (aStatus = TPbVersandStatus.pbvsVersendet)
    then begin
      mPbAbschlussForm.srcAbschluss.DataSet := aVersandManager.ArbeitDataset;
      // Pruefen, ob der Archiv-Ordner in Ordnung ist.
      aVersandManager.PruefeArchivOrdner;
      // Der Dateiname wird ausgeblendet.
      for I := 0 to mPbAbschlussForm.Grid.Columns.Count-1
      do begin
        if SameText(mPbAbschlussForm.Grid.Columns[i].FieldName,'NurDatei')
        then begin
          mPbAbschlussForm.Grid.Columns[i].Visible := false;
          break;
        end; // if
      end;//for
    end;

    mPbAbschlussForm.ShowModal;
  finally
    mIgnorList.Free;
    aVersandManager.VersandDatasetDB.Filtered := false;
    mPbAbschlussForm.Free;
  end;
end;


{$R *.dfm}

end.










