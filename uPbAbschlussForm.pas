unit uPbAbschlussForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics, uPbVersandManager,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, uVersandData, Vcl.DBCtrls, JvDBControls, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.StdCtrls, Vcl.Buttons, JvExButtons, JvBitBtn, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource,
  uPbVersand;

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
    procedure onProbenAnalyseAbschluss(var Msg : TMessage); message cProbenAnalyseAbschluss;
  public
    constructor Create(aOwner: TComponent; aVersandManager: TPbVersandManager);
    class procedure StaticShow(aOwner: TComponent; aVersandManager: TPbVersandManager; aStatus: TPbVersandStatus); static;
    property VersandStatus: TPbVersandStatus read fVersandStatus write fVersandStatus;
  end;


implementation



uses
  Funktion, Sonstig, Calls, uProbe, uFehler, uFehlerMemData, uProbenAnalyse,
  dSyncDB, uPruefsatz;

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
    then begin
      fVersandManager.VersandSpeichern(Handle);
      PostMessage(fVersandManager.MsgWin, cRefreshVersandFormNotizen, 0, 0);
    end;
  finally
    Enabled := true;
  end;
end;

procedure TPbAbschlussForm.onProbenAnalyseAbschluss(var Msg : TMessage);
begin
  LadisMessage(PChar(Msg.WParam));
end;

class procedure TPbAbschlussForm.StaticShow(aOwner: TComponent; aVersandManager: TPbVersandManager; aStatus: TPbVersandStatus);
var
  mPbAbschlussForm: TPbAbschlussForm;
  i : integer;
  d: TDateTime;
  mVersandCheck: TVersandCheck;
  mIgnorList: TVersandCheckList;
begin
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
    if not aVersandManager.PruefeGenehmigungen(
       aVersandManager.VersandDatasetDB,
       // TCheckEinenVersandFn
       function(aProbe: TProbe; aVersandCheck: TVersandCheck; const aPbNrText:string):Boolean
       begin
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
                        aVersandCheck
                        );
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
                                   aVersandFehler.FehlerMemData.LocatePB(aVersandManager.VersandDatasetDB.FieldByname('PB').AsString),
                                   fhlProbeManager
                                   );
       end,
       // TPruefeEineGenehmigungFn
       function(aProbe: TProbe):Boolean
       var
         mVersion: TVersion;
       begin
         result := true;

         // Die Prüfung nur bei unversendenten Daten vornehmen
         if(aStatus <> TPbVersandStatus.pbvsNeu)
         then exit;

         mVersion:= TVersion.Create;
         // Prüfen, ob die Genehmigung im Portal geändert wurde.
         try
           mVersion.PbVersion := TProbenAnalyse.StaticGetVersion(aVersandManager.VersandDatasetDB.FieldByname('PB').AsString);
           // Portal-Daten mit der PB-Nummer und Versions-Nummer laden
//           if(aVersandManager.SyncData.LadePerPruefberichtNr(TProbenAnalyse.StaticGetPB(aVersandManager.VersandDatasetDB.FieldByname('PB').AsString),
//                                                             mVersion.PbVersionInt)
//           or aVersandManager.SyncData.LadePerUlfd(aVersandManager.VersandDatasetDB.FieldByname('PI').AsLargeInt,
//                                                   aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger))

             result := aVersandManager.ProbeManager.IstGenehmigt(aVersandManager.VersandDatasetDB.FieldByname('PI').AsLargeInt,
                                                                 aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger,
                                                                 aVersandManager.VersandDatasetDB.FieldByname('PB').AsString);


//           if(aVersandManager.SyncData.LadePerUlfd(aVersandManager.VersandDatasetDB.FieldByname('PI').AsLargeInt,
//                                                   aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger))
//           // Die Daten aus dem Portal konnten geladen werden.
//           // Den Genehmigungs-Status aus dem Portal zurückgeben.
//           then result := (aVersandManager.SyncData.qrAuftraege.FieldByname('Status').AsInteger = 1)
//           // Die Daten aus dem Portal konnten nicht geladen werden.
//           // Den Genehmigungs-Status aus den Prüfaufträgen der Ladis-Probe zurückgeben.
//           else result := aProbe.Genehmigt(aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger);

           if aVersandManager.VersandData.mtVersandMst.Locate('NurDateiName',aVersandManager.VersandDatasetDB.FieldByname('NurDatei').AsString, [])
           then begin
             aVersandManager.VersandData.mtVersandMst.Edit;
             aVersandManager.VersandData.mtVersandMst['Genehmigt'] := integer(result);
             aVersandManager.VersandData.mtVersandMst.Post;

             if aVersandManager.VersandData.mtVersandDtl.Locate('MasterRef;Ulfd',
                                                                VarArrayOf([aVersandManager.VersandData.mtVersandMst.FieldByName('ID').AsInteger,
                                                                            aVersandManager.VersandDatasetDB.FieldByname('Ulfd').AsInteger]), [])
             then aVersandManager.SetGenehmigtAnalyseDatasetPrim(integer(result));
           end;//if
         finally
           mVersion.Free;
         end;
       end,
       mIgnorList,
       // TSucheVersandCheckFn
       function (aDataset: TDataset; aVersandCheckList: TVersandCheckList):TVersandCheck
       var
         mFindVersandCheckList: TVersandCheckList;
       begin
         mFindVersandCheckList:= TVersandCheckList.Create;
         try
           if not aVersandCheckList.FindPB(aDataset.FieldByname('PB').AsString, mFindVersandCheckList)
           then begin
             result := TVersandCheck.Create(aDataset.FieldByname('PB').AsString);
             aVersandCheckList.Add(result);
           end
           else result := TVersandCheck(mFindVersandCheckList[0]);
         finally
           mFindVersandCheckList.Free;
         end;
       end,
       nil, // TSucheVersandNotizenFn -> wird hier nicht gebraucht
       nil, // TAfterCheckAllVersandFn -> wird hier nicht gebraucht
       true // Alle Fehler aus Dataset löschen
       )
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
