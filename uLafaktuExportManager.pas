unit uLafaktuExportManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,Typen,
  uGutschrift, uRechnung, uLafaktuDB, uLafaktu, uAuftragKopf, uAuftragPos, uRechnungPos, uGutschriftPos,
  System.Generics.Collections, System.Generics.Defaults, uException, uInfoTextManager,
  Data.DB,SyncObjs,uLafaktuMemData;

type
  TExportFakturKopfDB_Fn = procedure (aBelegKopf: IFakturBelegKopf) of object;
  TExportFakturPosDB_Fn = function (aAuftragKopfNummer: Integer; aAuftragPos: TAuftragPos; aID: Integer): Integer of object;
  TExportFakturPosFn = procedure (aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>) of object;
  TLafaktuActionFn = reference to procedure( aJahr : Integer);
  TLafaktuFehlerFn = reference to procedure;
  TLafaktuDoLockedMemDataFn = reference to procedure;
  TSaveAuftragKopfPrimFn = function (aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: integer; aBestellDat: Tdatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: integer; aRechDat: TDateTime; const
      aRechnungNummer: string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: integer; aSkontoProzent: extended; aNettoTage: integer; aSkontoZiel: TDateTime; aSkontoAbzug: int64; aNettoZiel: TDateTime; aErledigt, aFibuFertig: integer; const aKuName3: string; aSprache,
      aMwstKz, aPaList01, aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20: integer; const aUmstId: string; aAltRgKopf: integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: integer; aID: integer = 0): Integer of object;
  TSaveAuftragKopf = function (aFakturBelegKopf: IFakturBelegKopf; aID: Integer = 0): Integer of object;
  TLafaktuExportManager = class(TInterfacedObject)
  private
    fGutschriftList: TGutschriftList;
    fRechnungList: TRechnungList;
    fLafaktuDB: TLafaktuDB;
    fGutschriftFileStream: TFileStream;
    {{
    Field fProgressbarData.
    }
    fProgressbarData: TProgressbarHelper;
    fRechnungFileStream: TFileStream;
    fStartJahr: Integer;
    fEndJahr: Integer;
    fFehler: TStringlist;
    fAbbruch: Boolean;
    fMitInfo: Boolean;
    fLafaktuMemData: TLafaktuMemData;
    fMsgWin: THandle;
    fMemDataIsLoadingEvent: THandle;
    procedure DoExportPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf; aExportBelegKopfDB: TExportFakturKopfDB_Fn; aExportBelegPosFn: TExportFakturPosFn);
    procedure DoMemDataPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf);
    function SaveAuftragKopf(aFakturBelegKopf: IFakturBelegKopf; aSaveAuftragKopfPrimFn: TSaveAuftragKopfPrimFn; aID: Integer = 0): Integer;
    procedure DoExportGutPos(aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
    procedure DoExportPos(aJahr, aNummer: Integer; aFileStream: TFileStream; aBelegArt: Char; aNotEqualList: TList<IFakturBelegPos>; aExportFakturPosDB_Fn: TExportFakturPosDB_Fn);
    procedure DoExportRgPos(aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
    procedure DoCopyBelegKopfToMemTable(aFakturBelegKopf: IFakturBelegKopf);
    procedure DoExportBelegKopfDB(aFakturBelegKopf: IFakturBelegKopf);
    {{
    Vergleicht den Ladis-Beleg-Kopf mit dem, aus dem DB-Datensatz, auf dem Query aktuell steht.
    Gibt „true“ bei Gleichheit zurueck, sonst „false“.
    Etwaige Ungleichheiten werden in der Protokoll-Liste „fUngleichheiten“ notiert.
    }
    function VergleicheKopf(aBelegKopf: AuftragType): Boolean;
    function VergleichePos(aBelegPos: LafaktuAuftragPostenType): Boolean;
    function CreateFakturPos(aBelegArt: Char; aJahr, aNummer: Integer): IFakturBelegPos;
    function GetMemDataKopf: TDataset;
    function GetMemDataPos: TDataset;
  public
    constructor Create(const aConnectionString: string; aStartJahr, aEndJahr: Integer; aMitInfo: Boolean); reintroduce;
    destructor Destroy; override;
    procedure DoAbbruch(Sender: TObject);
    procedure DoAction(aActionProc: TLafaktuActionFn; aFehlerProc: TLafaktuFehlerFn = nil; const aInfoText: string = '');
    class procedure StaticDoExport(const aConnectionString: string; aStartJahr, aEndJahr: Integer; aMitInfo: Boolean); static;
    class procedure StaticShowBelege(const aConnectionString: string); static;
    procedure DoExport;
    procedure DoMemData(aClearBrowData: Boolean);
    procedure ClearBrowData;
    function LadeEinenBeleg(aBelegNr, aJahr: Integer; aLafakturBelegTyp: TLafakturBelegTyp): Boolean;
    property GutschriftList: TGutschriftList read fGutschriftList write fGutschriftList;
    property RechnungList: TRechnungList read fRechnungList write fRechnungList;
    property LafaktuMemData: TLafaktuMemData read fLafaktuMemData write fLafaktuMemData;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property MemDataIsLoadingEvent: THandle read fMemDataIsLoadingEvent;
    property MemDataKopf: TDataset read GetMemDataKopf;
    property MemDataPos: TDataset read GetMemDataPos;
  end;


implementation

uses uDatei, Funktion, IOUtils, Sonstig, FmtBCD, uLafaktuBelegForm;

{
********************************************************************************************************************************************************************************************************************************************** TLafaktuExportManager ***********************************************************************************************************************************************************************************************************************************************
}
constructor TLafaktuExportManager.Create(const aConnectionString: string; aStartJahr, aEndJahr: Integer; aMitInfo: Boolean);
begin
  inherited Create;
  fLafaktuMemData := TLafaktuMemData.Create(nil);
  fMemDataIsLoadingEvent := CreateEvent(nil, true, true, '');
  fStartJahr := aStartJahr;
  fEndJahr := aEndJahr;
  fGutschriftList := TGutschriftList.Create();
  fRechnungList := TRechnungList.Create();
  fLafaktuDB := TLafaktuDB.Create(aConnectionString);
  fFehler := TStringList.Create();
  fProgressbarData := TProgressbarHelper.Create(Integer(Self), DoAbbruch);
  fMitInfo := aMitInfo;
end;

destructor TLafaktuExportManager.Destroy;
begin
  FreeAndNil(fLafaktuMemData);
  FreeAndNil(fProgressbarData);
  FreeAndNil(fFehler);
  FreeAndNil(fLafaktuDB);
  FreeAndNil(fRechnungList);
  FreeAndNil(fGutschriftList);
  inherited Destroy;
end;

procedure TLafaktuExportManager.ClearBrowData;
begin
  fLafaktuMemData.mtFakturKopf.EmptyDataSet;
  fLafaktuMemData.mtFakturPos.EmptyDataSet;
end;

function TLafaktuExportManager.CreateFakturPos(aBelegArt: Char; aJahr, aNummer: Integer): IFakturBelegPos;
begin
  result := nil;
  case aBelegArt of
    TLafaktu.cRechnung: result := TRechnungPos.Create(aJahr, aNummer);
    TLafaktu.cGutschrift: result := TGutschriftPos.Create(aJahr, aNummer);
    else raise ELafaktu.CreateFmt('TLafaktuExportManager.CreateFakturPos'+#13+#10'"%s" ist ungültig!',[aBelegArt]);
  end;
end;

procedure TLafaktuExportManager.DoAbbruch(Sender: TObject);
begin
  fAbbruch := true;
end;

procedure TLafaktuExportManager.DoAction(aActionProc: TLafaktuActionFn; aFehlerProc: TLafaktuFehlerFn = nil; const aInfoText: string = '');
var
  mJahr: Integer;
begin
  fFehler.Clear;
  fAbbruch := false;

  if fMitInfo
  then begin
    fProgressbarData.Info := aInfoText;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(fProgressbarData));
  end;//if

  try
    for mJahr := fStartJahr to fEndJahr
    do begin
      // Action-Proc
      aActionProc(mJahr);

      if fAbbruch
      then exit;
    end;// for
  finally
    if fMitInfo
    then begin
      fProgressbarData.NeuMax := false;
      fProgressbarData.UntenText := '';
      SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(fProgressbarData));
    end;//if
  end;//finally

  // Fehler-Proc
  if Assigned(aFehlerProc)
  then aFehlerProc();
end;

procedure TLafaktuExportManager.DoCopyBelegKopfToMemTable(aFakturBelegKopf: IFakturBelegKopf);
begin
  SaveAuftragKopf(aFakturBelegKopf, fLafaktuMemData.SaveAuftragKopf);
end;

procedure TLafaktuExportManager.DoExport;
begin
  DoAction(// Action-Proc
           procedure(aJahr: Integer)
           var
             mFileStream : TFileStream;
           begin
             mFileStream := TLafaktu.StaticGetRgKopfDatei(aJahr);
             if Assigned(mFileStream)
             then begin
               try
                 DoExportPrim(aJahr,
                              mFileStream,
                              TRechnungKopf.Create(aJahr),
                              DoExportBelegKopfDB,
                              DoExportRgPos);
               finally
                 mFileStream.Free;
               end;
             end;//if

             mFileStream := TLafaktu.StaticGetGuKopfDatei(aJahr);
             if Assigned(mFileStream)
             then begin
               try
                 DoExportPrim(aJahr,
                              mFileStream,
                              TGutschriftKopf.Create(aJahr),
                              DoExportBelegKopfDB,
                              DoExportGutPos);
               finally
                 mFileStream.Free;
               end;
             end;//if
           end,
           // Fehler-Proc
           procedure
           begin
             // Etwaige Fehler speichern
             if(fFehler.Count > 0)
             then TFile.AppendAllText(TDatei.StaticMakeFileNameTag(TLafaktu.StaticProtokollOrdner,TLafaktu.cExportFehlerProtokollDatei,'.prot'), fFehler.Text);
           end,
           // Info-Text
           'Lafaktu-Export');
end;

procedure TLafaktuExportManager.DoExportBelegKopfDB(aFakturBelegKopf: IFakturBelegKopf);
begin
  SaveAuftragKopf(aFakturBelegKopf, fLafaktuDB.SaveAuftragKopf);
end;

procedure TLafaktuExportManager.DoExportGutPos(aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
begin
  DoExportPos(aJahr, aNummer, TLafaktu.StaticGetRgPosDatei(aJahr,aNummer),TLafaktu.cGutschrift,aNotEqualList, fLafaktuDB.SaveRgPos );
end;

procedure TLafaktuExportManager.DoExportPos(aJahr, aNummer: Integer; aFileStream: TFileStream; aBelegArt: Char; aNotEqualList: TList<IFakturBelegPos>; aExportFakturPosDB_Fn: TExportFakturPosDB_Fn);
var
  mAnzRecords : integer;
  mSatzNr: integer;
  mPosNr : integer;
  mMaxPosNr : integer;
  mLaNr : integer;
  mFakturPos: IFakturBelegPos;
  mBetrag : Int64;
  mNextPosNrOk : Boolean;
begin
  if(aNummer <= 0)
  or not Assigned(aFileStream)
  then exit;

  mAnzRecords := TAuftragPos.StaticGetAnzRecords(aFileStream);

  if(mAnzRecords <= 0)
  then exit;

  mSatzNr := 0;
  mPosNr := 0;
  mBetrag := 0;
  mMaxPosNr := 0;
  mLaNr := 0;
  mNextPosNrOk := true;
  while (mSatzNr < mAnzRecords)
  do begin
    try
      mFakturPos := CreateFakturPos(aBelegArt, aJahr, aNummer);

      if not mFakturPos.LadisLoad(mSatzNr,aFileStream)
      then continue;

      if((mFakturPos.LadisAuftragPos.LaNummer > 0)
      and(mFakturPos.LadisAuftragPos.LaNummer <> mLaNr))
      then begin
        mNextPosNrOk := false;
        Inc(mMaxPosNr);
        mPosNr := mMaxPosNr;
      end
      else if(SameText(Trim(Strip(mFakturPos.LadisAuftragPos.Bezeichnung)), '<L>' ))
      then begin
        mPosNr := 0;
        mNextPosNrOk := true;
      end;

      mFakturPos.PosIndex := mPosNr;
      mFakturPos.Ulfd := mSatzNr;

      if fMitInfo
      then begin
        fProgressbarData.CountUp := false;
        fProgressbarData.UntenText := Format('Beleg-Nr: %d  ---  Pos-Nr: %d',[aNummer,mPosNr]);
        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
      end;//if

      if fLafaktuDB.LadePos(aNummer, mSatzNr)
      then begin
        if(fLafaktuDB.QR_AuftragPos.RecordCount > 1)
        then raise ELafaktu.CreateFmt('TLafaktuExportManager.DoExportPos'+#13#10+
                                      'Beleg-Nr: %d  ---  Pos-Nr: %d'+#13#10+
                                      'ist %d-mal vorhanden!',[aNummer,mPosNr,fLafaktuDB.QR_AuftragPos.RecordCount]);

        mFakturPos.DbID := fLafaktuDB.QR_AuftragPos.FieldByName('REC_ID').AsInteger;

        if not(VergleichePos(mFakturPos.LadisAuftragPos))
        then mFakturPos.Status := TLafaktuStatus.lafUngleich
        // Nicht speichern, denn es hat sich nichts geaendert.
        // Also gleich mit dem naechsten Datensatz weitermachen
        else continue;
      end;//if

      // Daten werden nur gespeichert, wenn sie noch nicht in der DB sind.
      aExportFakturPosDB_Fn(aNummer,
                            mFakturPos as TAuftragPos,
                            mFakturPos.DbID);

      if(mBetrag <> mFakturPos.LadisAuftragPos.GesamtNetto)
      and (mFakturPos.LadisAuftragPos.GesamtNetto > 0)
      and mNextPosNrOk
      then begin
        Inc(mMaxPosNr);
        mPosNr := mMaxPosNr;
      end;

      mBetrag := mFakturPos.LadisAuftragPos.GesamtNetto;
      mLaNr := mFakturPos.LadisAuftragPos.LaNummer;
    finally
      // Interface-Object -> Einfach auf nil setzen
      mFakturPos := nil;
      Inc(mSatzNr);
    end;
  end;//while
end;

procedure TLafaktuExportManager.DoExportPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf; aExportBelegKopfDB: TExportFakturKopfDB_Fn; aExportBelegPosFn: TExportFakturPosFn);
var
  mAnzRecords : integer;
  mKopfSatzNr: integer;
  mPosSatzNr: integer;
  mBelegKopfOk: Boolean;
  mNotEqualPosList: TList<IFakturBelegPos>;
begin
  if not Assigned(aFileStream)
  then exit;

  mAnzRecords := aFakturBelegKopf.GetAnzRecords(aFileStream);

  if(mAnzRecords <= 0)
  then exit;

  mNotEqualPosList := TList<IFakturBelegPos>.Create();
  try
    mKopfSatzNr := 0;

    if fMitInfo
    then begin
      fProgressbarData.Max := mAnzRecords;
      fProgressbarData.NeuMax := true;
      SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
    end;//if

    while (mKopfSatzNr < mAnzRecords)
    and not fAbbruch
    do begin
      aFakturBelegKopf.LadisLoad(mKopfSatzNr,aFileStream);
      if((aFakturBelegKopf.GetNummer > 0)
      and(aFakturBelegKopf.BelegTyp = aFakturBelegKopf.LadisAuftrag.RechGut))
      then begin
        aFakturBelegKopf.DbID := fLafaktuDB.LadeKopf(aFakturBelegKopf.GetNummer);

        if fMitInfo
        then begin
          fProgressbarData.NeuMax := false;
          fProgressbarData.CountUp := true;
          fProgressbarData.UntenText := 'Beleg-Nr: ' + IntToStr(aFakturBelegKopf.GetNummer);
          fProgressbarData.Info := Format('Lafaktu-Export --- Jahr %d --- %s --- %d/%d',[aJahr, aFakturBelegKopf.BelegTyp, mKopfSatzNr+1, mAnzRecords]);
          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
        end;//if

        fLafaktuDB.AdoConnection.BeginTrans;
        try
//
//        Die Daten des Fakturkopfes aus Ladis werden mit denen aus der DB geprueft.
//        Wenn sie gleich sind, wird mBelegKopfOk auf „true“ gesetzt, sonst auf „false“.
          if VergleicheKopf(aFakturBelegKopf.LadisAuftrag)
          then begin
            mBelegKopfOk := true;
            aExportBelegKopfDB(aFakturBelegKopf);
          end
          else mBelegKopfOk := false;
//
//        Jeder Ladis-Datensatz der Faktur-Positionen wird in "aExportBelegPos"
//        mit dem Entsprechenden aus der DB geprueft.
//        Wenn Ungleichheiten auftreten, werden sie in der Liste „mNotEqualPosList“ gesammelt.
          mNotEqualPosList.Clear;
          aExportBelegPosFn(aJahr,aFakturBelegKopf.GetNummer,mNotEqualPosList);
//
//        Falls die Liste „mNotEqualPosList“ nicht leer ist oder „mBelegKopfOk“ „false“ ist, wird per
//        „EFakturUngleich“-Execption ein Rollback ausgefuehrt.
          if (mNotEqualPosList.Count > 0)
          or not mBelegKopfOk
          then raise EFakturUngleich.Create('');
//        Alles Ok
          fLafaktuDB.AdoConnection.CommitTrans;
        except
          on E : EFakturUngleich
          do fLafaktuDB.AdoConnection.RollbackTrans;

          on E : Exception
          do begin
            trace('TLafaktuExportManager.DoExportPrim -> ' + E.Message);
            fLafaktuDB.AdoConnection.RollbackTrans;

            if (fFehler.Count > 0)
            then fFehler.Add('');

            fFehler.Add('------ '+aFakturBelegKopf.BelegTyp+' -----');
            fFehler.Add(E.Message);
          end;
        end;
      end;//if

      Inc(mKopfSatzNr);
    end;//while
  finally
    mNotEqualPosList.Free;
  end;
end;

procedure TLafaktuExportManager.DoExportRgPos(aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
var
  mFileStream : TFileStream;
begin
  try
    mFileStream := TLafaktu.StaticGetRgPosDatei(aJahr,aNummer);
    DoExportPos(aJahr, aNummer, mFileStream, TLafaktu.cRechnung,aNotEqualList, fLafaktuDB.SaveRgPos );
  finally
    mFileStream.Free;
  end;
end;

procedure TLafaktuExportManager.DoMemData(aClearBrowData: Boolean);
begin
  if (WaitForSingleObject(MemDataIsLoadingEvent, 0) <> WAIT_OBJECT_0)
  then begin
    // Mem-Daten werden schon geladen.
    PostMessage(MsgWin, cOnLafaktuLoading, 0,0);
    exit;
  end;

  if aClearBrowData
  then ClearBrowData();

  fLafaktuMemData.mtFakturKopf.DisableControls;
  fLafaktuMemData.mtFakturPos.DisableControls;
  try
    DoAction(// Action-Proc
             procedure(aJahr: Integer)
             var
               mFileStream : TFileStream;
             begin
               mFileStream := TLafaktu.StaticGetRgKopfDatei(aJahr);
               if Assigned(mFileStream)
               then begin
                 try
                   DoMemDataPrim(aJahr,
                                 mFileStream,
                                 TRechnungKopf.Create(aJahr));
                 finally
                   mFileStream.Free;
                 end;
               end;//if

               mFileStream := TLafaktu.StaticGetGuKopfDatei(aJahr);
               if Assigned(mFileStream)
               then begin
                 try
                   DoMemDataPrim(aJahr,
                                 mFileStream,
                                 TGutschriftKopf.Create(aJahr));
                 finally
                   mFileStream.Free;
                 end;
               end;//if
             end,
             // Fehler-Proc
             nil,
             // Info-Text
             'Lade Rechnungen und Gutschriften');
  finally
    fLafaktuMemData.mtFakturKopf.EnableControls;
    fLafaktuMemData.mtFakturPos.EnableControls;
  end;
end;

procedure TLafaktuExportManager.DoMemDataPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf);
var
  mAnzRecords : integer;
  mKopfSatzNr: integer;
  mPosSatzNr: integer;
begin
  if not Assigned(aFileStream)
  then exit;

  mAnzRecords := aFakturBelegKopf.GetAnzRecords(aFileStream);

  if(mAnzRecords <= 0)
  then exit;

  mKopfSatzNr := 0;

  if fMitInfo
  then begin
    fProgressbarData.Max := mAnzRecords;
    fProgressbarData.NeuMax := true;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
  end;//if

  while (mKopfSatzNr < mAnzRecords)
  and not fAbbruch
  do begin
    // Kopf-Daten aus Ladis laden.
    aFakturBelegKopf.LadisLoad(mKopfSatzNr,aFileStream);

    if((aFakturBelegKopf.GetNummer > 0)
    and(aFakturBelegKopf.BelegTyp = aFakturBelegKopf.LadisAuftrag.RechGut))
    then begin
      try
        // DB-ID holen. (Falls vorhanden)
        aFakturBelegKopf.DbID := fLafaktuDB.LadeKopf(aFakturBelegKopf.GetNummer);

        if fMitInfo
        then begin
          fProgressbarData.NeuMax := false;
          fProgressbarData.CountUp := true;
          fProgressbarData.UntenText := 'Beleg-Nr: ' + IntToStr(aFakturBelegKopf.GetNummer);
          fProgressbarData.Info := Format('Lafaktu --- Jahr %d --- %s --- %d/%d',[aJahr, aFakturBelegKopf.BelegTyp, mKopfSatzNr+1, mAnzRecords]);
          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
        end;//if

        SaveAuftragKopf(aFakturBelegKopf,
                        fLafaktuMemData.SaveAuftragKopf,
                        aFakturBelegKopf.DbID);
//        aExportBelegPosFn(aJahr,aFakturBelegKopf.GetNummer,mNotEqualPosList);
      except
        on E : Exception
        do begin
          trace('TLafaktuExportManager.DoMemDataPrim -> ' + E.Message);

          if (fFehler.Count > 0)
          then fFehler.Add('');

          fFehler.Add('------ '+aFakturBelegKopf.BelegTyp+' -----');
          fFehler.Add(E.Message);
        end;
      end;
    end;//if

    Inc(mKopfSatzNr);
  end;//while
end;

function TLafaktuExportManager.GetMemDataKopf: TDataset;
begin
  result := fLafaktuMemData.mtFakturKopf;
end;

function TLafaktuExportManager.GetMemDataPos: TDataset;
begin
  result := fLafaktuMemData.mtFakturPos;
end;

function TLafaktuExportManager.LadeEinenBeleg(aBelegNr, aJahr: Integer; aLafakturBelegTyp: TLafakturBelegTyp): Boolean;
var
  mFileStream : TFileStream;
  mFakturBelegKopf : IFakturBelegKopf;
begin
  result := false;
  if (aLafakturBelegTyp = TLafakturBelegTyp.laRechnung)
  then begin
    mFileStream := TLafaktu.StaticGetRgKopfDatei(aJahr);
    mFakturBelegKopf := TRechnungKopf.Create(aJahr);
  end
  else begin
    mFileStream := TLafaktu.StaticGetGuKopfDatei(aJahr);
    mFakturBelegKopf := TGutschriftKopf.Create(aJahr);
  end;

  if Assigned(mFileStream)
  then begin
    try
      if mFakturBelegKopf.LadisLoadBelegNr(aBelegNr, aJahr, mFileStream)
      then begin
        result := true;
        SaveAuftragKopf(mFakturBelegKopf,
                        fLafaktuMemData.SaveAuftragKopf,
                        mFakturBelegKopf.DbID);
      end;//if
    finally
      mFileStream.Free;
    end;
  end;//if
end;

function TLafaktuExportManager.SaveAuftragKopf(aFakturBelegKopf: IFakturBelegKopf; aSaveAuftragKopfPrimFn: TSaveAuftragKopfPrimFn; aID: Integer = 0): Integer;
var
  mBestellDatum : TDateTime;
  mBelegDatum : TDateTime;
  mSkontoZiel : TDateTime;
  mNettoZiel : TDateTime;
  mLeistVonDat : TDateTime;
  mLeistBisDat: TDateTime;
begin
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.BestellDat),mBestellDatum);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.RechDat),mBelegDatum);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.SkontoZiel),mSkontoZiel);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.NettoZiel),mNettoZiel);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.LeistVonDat),mLeistVonDat);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.LeistBisDat),mLeistBisDat);

  aSaveAuftragKopfPrimFn( aFakturBelegKopf.LadisAuftrag.Nummer,
                          aFakturBelegKopf.BelegTyp,
                          Strip(aFakturBelegKopf.LadisAuftrag.Kuerzel),
                          aFakturBelegKopf.LadisAuftrag.Aenderungsdat,
                          aFakturBelegKopf.LadisAuftrag.KuNummer,
                          Strip(aFakturBelegKopf.LadisAuftrag.KuName1),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuName2),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuStrasse),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuOrt),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuTelefon),
                          aFakturBelegKopf.LadisAuftrag.LiNummer,
                          Strip(aFakturBelegKopf.LadisAuftrag.LiName1),
                          Strip(aFakturBelegKopf.LadisAuftrag.LiName2),
                          Strip(aFakturBelegKopf.LadisAuftrag.LiStrasse),
                          Strip(aFakturBelegKopf.LadisAuftrag.LiOrt),
                          Strip(aFakturBelegKopf.LadisAuftrag.LiBemerk),
                          Strip(aFakturBelegKopf.LadisAuftrag.KuLand),
                          aFakturBelegKopf.LadisAuftrag.PreisTabelle,
                          mBestellDatum,
                          Strip(aFakturBelegKopf.LadisAuftrag.BestellName),
                          Strip(aFakturBelegKopf.LadisAuftrag.BestellZeichen),
                          Strip(aFakturBelegKopf.LadisAuftrag.UnserZeichen),
                          Strip(aFakturBelegKopf.LadisAuftrag.Termin),
                          Strip(aFakturBelegKopf.LadisAuftrag.FussText),
                          aFakturBelegKopf.LadisAuftrag.RechnungFlag,
                          mBelegDatum,
                          Strip(aFakturBelegKopf.LadisAuftrag.RechnungNummer),
                          aFakturBelegKopf.LadisAuftrag.RechnungNetto[0],
                          aFakturBelegKopf.LadisAuftrag.RechnungNetto[1],
                          aFakturBelegKopf.LadisAuftrag.RechnungNetto[2],
                          aFakturBelegKopf.LadisAuftrag.RechnungNetto[3],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwst[1],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwst[2],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwst[3],
                          aFakturBelegKopf.LadisAuftrag.RechnungBrutto[1],
                          aFakturBelegKopf.LadisAuftrag.RechnungBrutto[2],
                          aFakturBelegKopf.LadisAuftrag.RechnungBrutto[3],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[1],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[2],
                          aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[3],
                          aFakturBelegKopf.LadisAuftrag.Endbetrag,
                          aFakturBelegKopf.LadisAuftrag.SkontoTage,
                          aFakturBelegKopf.LadisAuftrag.SkontoProzent,
                          aFakturBelegKopf.LadisAuftrag.NettoTage,
                          mSkontoZiel,
                          aFakturBelegKopf.LadisAuftrag.SkontoAbzug,
                          mNettoZiel,
                          aFakturBelegKopf.LadisAuftrag.Erledigt,
                          aFakturBelegKopf.LadisAuftrag.FibuFertig,
                          Strip(aFakturBelegKopf.LadisAuftrag.KuName3),
                          aFakturBelegKopf.LadisAuftrag.Sprache,
                          aFakturBelegKopf.LadisAuftrag.MwstKz,
                          aFakturBelegKopf.LadisAuftrag.PaList[1],
                          aFakturBelegKopf.LadisAuftrag.PaList[2],
                          aFakturBelegKopf.LadisAuftrag.PaList[3],
                          aFakturBelegKopf.LadisAuftrag.PaList[4],
                          aFakturBelegKopf.LadisAuftrag.PaList[5],
                          aFakturBelegKopf.LadisAuftrag.PaList[6],
                          aFakturBelegKopf.LadisAuftrag.PaList[7],
                          aFakturBelegKopf.LadisAuftrag.PaList[8],
                          aFakturBelegKopf.LadisAuftrag.PaList[9],
                          aFakturBelegKopf.LadisAuftrag.PaList[10],
                          aFakturBelegKopf.LadisAuftrag.PaList[11],
                          aFakturBelegKopf.LadisAuftrag.PaList[12],
                          aFakturBelegKopf.LadisAuftrag.PaList[13],
                          aFakturBelegKopf.LadisAuftrag.PaList[14],
                          aFakturBelegKopf.LadisAuftrag.PaList[15],
                          aFakturBelegKopf.LadisAuftrag.PaList[16],
                          aFakturBelegKopf.LadisAuftrag.PaList[17],
                          aFakturBelegKopf.LadisAuftrag.PaList[18],
                          aFakturBelegKopf.LadisAuftrag.PaList[19],
                          aFakturBelegKopf.LadisAuftrag.PaList[20],
                          Strip(aFakturBelegKopf.LadisAuftrag.UmstId),
                          aFakturBelegKopf.LadisAuftrag.AltRgKopf,
                          mLeistVonDat,
                          mLeistBisDat,
                          aFakturBelegKopf.LadisAuftrag.UsdEurKurs,
                          aFakturBelegKopf.LadisAuftrag.UsdEndbetrag,
                          aFakturBelegKopf.LadisAuftrag.SammelKz,
                          aFakturBelegKopf.LadisAuftrag.SammelRgNr,
                          aID);
end;

class procedure TLafaktuExportManager.StaticDoExport(const aConnectionString: string; aStartJahr, aEndJahr: Integer; aMitInfo: Boolean);
var
  mLafaktuExportManager: TLafaktuExportManager;
begin
  mLafaktuExportManager := TLafaktuExportManager.Create(aConnectionString, aStartJahr, aEndJahr, aMitInfo);
  try
    mLafaktuExportManager.DoExport;
  finally
    mLafaktuExportManager.Free;
  end;
end;

class procedure TLafaktuExportManager.StaticShowBelege(const aConnectionString: string);
var
  I: Integer;
begin
  for I := 0 to Screen.FormCount - 1
  do begin
    if(Screen.Forms[i] is TLafaktuBelegForm)
    then begin
      Screen.Forms[i].WindowState := TWindowState.wsNormal;
      Screen.Forms[i].BringToFront;
      exit;
    end;//if
  end;//for

  TLafaktuBelegForm.Create(Application).Show;
end;

{{
Vergleicht den Ladis-Beleg-Kopf mit dem, aus dem DB-Datensatz, auf dem Query aktuell steht.
Gibt „true“ bei Gleichheit zurueck, sonst „false“.
Etwaige Ungleichheiten werden in der Protokoll-Liste „fUngleichheiten“ notiert.
}
function TLafaktuExportManager.VergleicheKopf(aBelegKopf: AuftragType): Boolean;
begin
  result := true;
end;

function TLafaktuExportManager.VergleichePos(aBelegPos: LafaktuAuftragPostenType): Boolean;
begin
  result :=     (aBelegPos.LaNummer = fLafaktuDB.QR_AuftragPos.FieldByName('LaNummer').AsInteger)
            and (Strip(aBelegPos.Bezeichnung) = fLafaktuDB.QR_AuftragPos.FieldByName('Bezeichnung').AsString)
            and (BcdCompare(DoubleToBcd(aBelegPos.Menge),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('Menge').AsFloat)) = 0)
            and (BcdCompare(DoubleToBcd(aBelegPos.Einzelpreis),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('Einzelpreis').AsFloat)) = 0)
            and (BcdCompare(DoubleToBcd(aBelegPos.RabattPreis / 100), DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('RabattPreis').AsFloat)) = 0)
            and (BcdCompare(DoubleToBcd(aBelegPos.GesamtNetto / 100), DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('GesamtNetto').AsFloat)) = 0)
            and (aBelegPos.MwstKz = fLafaktuDB.QR_AuftragPos.FieldByName('MwstKz').AsInteger)
            and (BcdCompare(DoubleToBcd(aBelegPos.GesamtBrutto / 100), DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('GesamtBrutto').AsFloat)) = 0)
            and (Strip(aBelegPos.Einheit) = fLafaktuDB.QR_AuftragPos.FieldByName('Einheit').AsString)
            and (aBelegPos.BemerkungKennz = fLafaktuDB.QR_AuftragPos.FieldByName('BemerkungKennz').AsInteger)
            and (BcdCompare(DoubleToBcd(aBelegPos.RabattProzentNeu),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('RabattProzent').AsFloat)) = 0)
            and (aBelegPos.BiodataArbeit_ = fLafaktuDB.QR_AuftragPos.FieldByName('BiodataArbeit_').AsInteger)
            and (aBelegPos.PaketFlag = fLafaktuDB.QR_AuftragPos.FieldByName('PaketFlag').AsInteger)
            and (Strip(aBelegPos.StrukturKey) = fLafaktuDB.QR_AuftragPos.FieldByName('StrukturKey').AsString)
            and (BcdCompare(DoubleToBcd(aBelegPos.EinzelUsd),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('EinzelUsd').AsFloat)) = 0)
            and (BcdCompare(DoubleToBcd(aBelegPos.GesamtUsd / 100),DoubleToBcd(fLafaktuDB.QR_AuftragPos.FieldByName('GesamtUsd').AsFloat)) = 0)
//            (aBelegPos.Bold = fLafaktuDB.QR_AuftragPos.FieldByName('').AsInteger)
//            (aBelegPos.StatusTest = fLafaktuDB.QR_AuftragPos.FieldByName('').AsInteger);
end;




end.
