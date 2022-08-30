unit uLafaktuManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,Typen,
  uGutschrift, uRechnung, uLafaktuDB, uLafaktu, uAuftragKopf, uAuftragPos, uRechnungPos, uGutschriftPos,
  System.Generics.Collections, System.Generics.Defaults, uException, uInfoTextManager,
  Data.DB,SyncObjs,uLafaktuMemData;

type
  TFakturKopfDB_Fn = procedure (aBelegKopf: IFakturBelegKopf) of object;
  TFakturSavePosFn = function (aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer): Integer of object;
  TFakturPosFn = procedure (aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>) of object;
  TFakturPosCheckFn = reference to function(aPosNr:Integer;aFakturPos: IFakturBelegPos):Boolean;
  TLafaktuActionFn = reference to procedure( aJahr : Integer);
  TLafaktuFehlerFn = reference to procedure;
  TLafaktuDoLockedMemDataFn = reference to procedure;
  TSaveAuftragKopfPrimFn = function (aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: integer; aBestellDat: Tdatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: integer; aRechDat: TDateTime; const
      aRechnungNummer: string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: integer; aSkontoProzent: extended; aNettoTage: integer; aSkontoZiel: TDateTime; aSkontoAbzug: int64; aNettoZiel: TDateTime; aErledigt, aFibuFertig: integer; const aKuName3: string; aSprache,
      aMwstKz, aPaList01, aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20, aPaList21, aPaList22, aPaList23, aPaList24, aPaList25, aPaList26, aPaList27, aPaList28, aPaList29, aPaList30: integer; const aUmstId: string; aAltRgKopf: integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz,
      aSammelRgNr: integer; aID: integer = 0): Integer of object;
  TSaveAuftragPosPrimFn = function (aAuftragKopfNummer, aBelegNr, aPos: Integer; aBelegArt: char; aLaNummer: integer; const aBezeichnung: string; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto: extended; aMwstKz: integer; aGesamtBrutto: extended; const aEinheit: string; aBemerkungKennz: integer; aRabattProzent: extended; aBiodataArbeit_, aPaketFlag: integer; const aStrukturKey: string; aEinzelUsd, aGesamtUsd: extended; aStatus: TLafaktuStatus; aUlfd: integer; aID: integer = 0): Integer of
      object;
  TSaveAuftragKopf = function (aFakturBelegKopf: IFakturBelegKopf; aID: Integer = 0): Integer of object;
  TLafaktuManager = class(TInterfacedObject)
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
    fFehler: TStringlist;
    fAbbruch: Boolean;
    fMitInfo: Boolean;
    fLafaktuMemData: TLafaktuMemData;
    fMsgWin: THandle;
    fMemDataIsLoadingEvent: THandle;
    procedure DoExportPrim(aVonDatum, aBisDatum: TDateTime; aExportBelegKopfDB: TFakturKopfDB_Fn; aExportBelegPosFn: TFakturPosFn; aLafaktuBelegTyp: TLafaktuBelegTyp);
    procedure DoMemDataPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf);
    function SaveAuftragKopf(aFakturBelegKopf: IFakturBelegKopf; aSaveAuftragKopfPrimFn: TSaveAuftragKopfPrimFn): Integer;
    function SaveAuftragPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer): Integer;
    procedure DoExportGutPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
    procedure DoExportPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>; aFileStream: TFileStream; aBelegArt: Char);
    procedure DoPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aFileStream: TFileStream; aBelegArt: Char; aExportFakturSavePosFn: TFakturSavePosFn; aFakturPosCheckFn: TFakturPosCheckFn = nil);
    procedure DoExportRgPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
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
    constructor Create(const aConnectionString: string; aMitInfo: Boolean; aMsgWin: THandle); reintroduce;
    destructor Destroy; override;
    procedure LadisLoadVonBisBelegDatum(aVonDatum, aBisDatum: TDateTime; aBelegListe: TLafaktuKopfDataListe; aBelegTyp: TLafaktuBelegTyp); overload; stdcall;
    procedure DoAbbruch(Sender: TObject);
    procedure DoAction(aActionProc: TLafaktuActionFn; aFehlerProc: TLafaktuFehlerFn = nil; const aInfoText: string = '');
    class procedure StaticDoExport(const aConnectionString: string; aVonDatum, aBisDatum: TDateTime; aMitInfo: Boolean); static;
    class procedure StaticShowBelege(const aConnectionString: string); static;
    procedure DoExport(aVonDatum, aBisDatum: TDateTime);
    procedure DoMemData(aClearBrowData: Boolean);
    procedure ClearBrowData;
    function LadeEinenBeleg(aBelegNr, aJahr: Integer; aLafakturBelegTyp: TLafaktuBelegTyp): Boolean;
    property GutschriftList: TGutschriftList read fGutschriftList write fGutschriftList;
    property RechnungList: TRechnungList read fRechnungList write fRechnungList;
    property LafaktuMemData: TLafaktuMemData read fLafaktuMemData write fLafaktuMemData;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property MemDataIsLoadingEvent: THandle read fMemDataIsLoadingEvent;
    property MemDataKopf: TDataset read GetMemDataKopf;
    property MemDataPos: TDataset read GetMemDataPos;
  end;


implementation

uses uDatei, Funktion, IOUtils, Sonstig, FmtBCD, uLafaktuBelegForm, DateUtils,
  Calls, uConvertDatum;

{
************************************************************************************************************************************************************************************************************************************************* TLafaktuManager **************************************************************************************************************************************************************************************************************************************************
}
constructor TLafaktuManager.Create(const aConnectionString: string; aMitInfo: Boolean; aMsgWin: THandle);
begin
  inherited Create;
  fLafaktuMemData := TLafaktuMemData.Create(nil);
  fMemDataIsLoadingEvent := CreateEvent(nil, true, true, '');
  fGutschriftList := TGutschriftList.Create();
  fRechnungList := TRechnungList.Create();
  fLafaktuDB := TLafaktuDB.Create(aConnectionString);
  fFehler := TStringList.Create();
  fProgressbarData := TProgressbarHelper.Create(Integer(Self), DoAbbruch);
  fMitInfo := aMitInfo;
  fMsgWin := aMsgWin;
end;

destructor TLafaktuManager.Destroy;
begin
  FreeAndNil(fLafaktuMemData);
  FreeAndNil(fProgressbarData);
  FreeAndNil(fFehler);
  FreeAndNil(fLafaktuDB);
  FreeAndNil(fRechnungList);
  FreeAndNil(fGutschriftList);
  inherited Destroy;
end;

procedure TLafaktuManager.ClearBrowData;
begin
  fLafaktuMemData.mtFakturKopf.EmptyDataSet;
  fLafaktuMemData.mtFakturPos.EmptyDataSet;
end;

function TLafaktuManager.CreateFakturPos(aBelegArt: Char; aJahr, aNummer: Integer): IFakturBelegPos;
begin
  result := nil;
  case aBelegArt of
    TLafaktu.cRechnung: result := TRechnungPos.Create(aJahr, aNummer);
    TLafaktu.cGutschrift: result := TGutschriftPos.Create(aJahr, aNummer);
    else raise ELafaktu.CreateFmt('TLafaktuExportManager.CreateFakturPos'+#13+#10'"%s" ist ungültig!',[aBelegArt]);
  end;
end;

procedure TLafaktuManager.DoAbbruch(Sender: TObject);
begin
  if LadisJaNein('Abbrechen?')
  then fAbbruch := true;
end;

procedure TLafaktuManager.DoAction(aActionProc: TLafaktuActionFn; aFehlerProc: TLafaktuFehlerFn = nil; const aInfoText: string = '');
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
//    for mJahr := fStartJahr to fEndJahr
//    do begin
      // Action-Proc
      aActionProc(mJahr);

//      if fAbbruch
//      then exit;
//    end;// for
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

procedure TLafaktuManager.DoCopyBelegKopfToMemTable(aFakturBelegKopf: IFakturBelegKopf);
begin
  SaveAuftragKopf(aFakturBelegKopf, fLafaktuMemData.SaveAuftragKopf);
end;

procedure TLafaktuManager.DoExport(aVonDatum, aBisDatum: TDateTime);
begin
  if Trunc(aVonDatum) > Trunc(aBisDatum)
  then raise ELadisException.Create('Von-Datum ist größer als Bis-Datum!');
  fAbbruch := false;

  SendMessage(MsgWin,cOnLafaktuExportStart,Integer(PChar('')),0);
  DoAction(// Action-Proc
           procedure(aJahr: Integer)
           begin
             DoExportPrim(aVonDatum,
                          aBisDatum,
                          DoExportBelegKopfDB,
                          DoExportRgPos,
                          TLafaktuBelegTyp.laRechnung);

             DoExportPrim(aVonDatum,
                          aBisDatum,
                          DoExportBelegKopfDB,
                          DoExportGutPos,
                          TLafaktuBelegTyp.laGutschrift);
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

  SendMessage(MsgWin,cOnLafaktuExportEnd,Integer(PChar('')),0);
end;

procedure TLafaktuManager.DoExportBelegKopfDB(aFakturBelegKopf: IFakturBelegKopf);
begin
  SaveAuftragKopf(aFakturBelegKopf, fLafaktuDB.SaveAuftragKopf);
end;

procedure TLafaktuManager.DoExportGutPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
begin
  DoExportPos(aBelegKopf,
              aJahr,
              aNummer,
              aNotEqualList,
              TLafaktu.StaticGetGuPosDatei(aJahr,aNummer),
              TLafaktu.cGutschrift);
end;

procedure TLafaktuManager.DoExportPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>; aFileStream: TFileStream; aBelegArt: Char);
begin
  DoPos(aBelegKopf,
        aJahr,
        aNummer,
        aFileStream,
        aBelegArt,
        fLafaktuDB.SaveRgPos,
        function(aPosNr: integer; aFakturPos: IFakturBelegPos):Boolean
        begin
          if(fLafaktuDB.QR_AuftragPos.RecordCount > 1)
          then raise ELafaktu.CreateFmt('TLafaktuExportManager.DoPos'+#13#10+
                                        'Beleg-Nr: %d  ---  Pos-Nr: %d'+#13#10+
                                        'ist %d-mal vorhanden!',[aNummer,aPosNr,fLafaktuDB.QR_AuftragPos.RecordCount]);

          if not(VergleichePos(aFakturPos.LadisAuftragPos))
          then begin
            aFakturPos.Status := TLafaktuStatus.lafUngleich;
            result := true;
          end
          else result := false;
        end);
end;

procedure TLafaktuManager.DoExportPrim(aVonDatum, aBisDatum: TDateTime; aExportBelegKopfDB: TFakturKopfDB_Fn; aExportBelegPosFn: TFakturPosFn; aLafaktuBelegTyp: TLafaktuBelegTyp);
var
  i : integer;
  mJahr: integer;
  mPosSatzNr: integer;
  mBelegKopfOk: Boolean;
  mNotEqualPosList: TList<IFakturBelegPos>;
  mBelegListe:  TLafaktuKopfDataListe;
//  mLadisKopfData: TLadisKopfData;
  mHilfsBelegKopf: IFakturBelegKopf;
  mExportInfoListe: TStringlist;
  mActionStr: string;
begin
  case aLafaktuBelegTyp of
    laRechnung: mHilfsBelegKopf := TRechnungKopf.Create(0);
    laGutschrift: mHilfsBelegKopf := TGutschriftKopf.Create(0);
    else exit;
  end;

  if fAbbruch
  then exit;

  mExportInfoListe:= TStringlist.Create;
  mBelegListe:= TLafaktuKopfDataListe.Create;
  mNotEqualPosList := TList<IFakturBelegPos>.Create();

  try
    LadisLoadVonBisBelegDatum(aVonDatum,
                              aBisDatum,
                              mBelegListe,
                              aLafaktuBelegTyp);

    if fMitInfo
    then begin
      fProgressbarData.Max := mBelegListe.Count;
      fProgressbarData.NeuMax := true;
      SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
    end;//if

    if (mBelegListe.Count > 0)
    then begin
      if(aLafaktuBelegTyp = laRechnung)
      then SendMessage(MsgWin,cOnLafaktuBelegExportStart, Integer(PChar(Format('Starte Export von %d Rechnungen', [mBelegListe.Count]))), mBelegListe.Count)
      else SendMessage(MsgWin,cOnLafaktuBelegExportStart, Integer(PChar(Format('Starte Export von %d Gutschriften', [mBelegListe.Count]))), mBelegListe.Count);
    end else
    begin
      if(aLafaktuBelegTyp = laRechnung)
      then SendMessage(MsgWin,cOnLafaktuBelegExportStart, Integer(PChar('Keine Rechnungen gefunden')), mBelegListe.Count)
      else SendMessage(MsgWin,cOnLafaktuBelegExportStart, Integer(PChar('Keine Gutschriften gefunden')), mBelegListe.Count);
      exit;
    end;

    for I := 0 to mBelegListe.Count-1
    do begin
      if fAbbruch
      then exit;

      mHilfsBelegKopf.LadisAuftrag := mBelegListe[i].LadisFakturAuftragType;

      if(Abs(mHilfsBelegKopf.LadisAuftrag.Nummer) > 0)
      then begin
        mHilfsBelegKopf.DbID := fLafaktuDB.LadeKopf(Abs(mHilfsBelegKopf.LadisAuftrag.Nummer));

        if fMitInfo
        then begin
          fProgressbarData.NeuMax := false;
          fProgressbarData.CountUp := true;
          fProgressbarData.UntenText := 'Beleg-Nr: ' + IntToStr(Abs(mHilfsBelegKopf.LadisAuftrag.Nummer));
//          fProgressbarData.Info := Format('Lafaktu-Export --- Jahr %d --- %s --- %d/%d',[aJahr, mFakturBelegKopf.BelegTyp, i+1, mBelegListe.Count]);
          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(fProgressbarData));
        end;//if

        fLafaktuDB.AdoConnection.BeginTrans;
        try
  //        Die Daten des Fakturkopfes aus Ladis werden mit denen aus der DB geprueft.
  //        Wenn sie gleich sind, wird mBelegKopfOk auf „true“ gesetzt, sonst auf „false“.
          if VergleicheKopf(mHilfsBelegKopf.LadisAuftrag)
          then begin
            mBelegKopfOk := true;
            aExportBelegKopfDB(mHilfsBelegKopf);
          end
          else mBelegKopfOk := false;
  //        Jeder Ladis-Datensatz der Faktur-Positionen wird in "aExportBelegPos"
  //        mit dem Entsprechenden aus der DB geprueft.
  //        Wenn Ungleichheiten auftreten, werden sie in der Liste „mNotEqualPosList“ gesammelt.
          mNotEqualPosList.Clear;
          aExportBelegPosFn(mHilfsBelegKopf,
                            mBelegListe[i].Jahr,
                            mHilfsBelegKopf.GetNummer,
                            mNotEqualPosList);
//          (aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>) of object;
  //        Falls die Liste „mNotEqualPosList“ nicht leer ist oder „mBelegKopfOk“ „false“ ist, wird per
  //        „EFakturUngleich“-Execption ein Rollback ausgefuehrt.
          if (mNotEqualPosList.Count > 0)
          or not mBelegKopfOk
          then raise EFakturUngleich.Create('');
  //        Alles Ok
          fLafaktuDB.AdoConnection.CommitTrans;

          if (mHilfsBelegKopf.DbID = 0)
          then mActionStr := 'angelegt'
          else mActionStr := 'geändert';

          if(aLafaktuBelegTyp = laRechnung)
          then mExportInfoListe.Add(Format('Rechnung-Nr: %d vom %s in DB %s!', [mHilfsBelegKopf.GetNummer,FormatDateTime('dd.mm.yyyy',TConvertDatum.StaticIntDateToDateTime(mHilfsBelegKopf.LadisAuftrag.RechDat)), mActionStr]))
          else mExportInfoListe.Add(Format('Gutschrift-Nr: %d vom %s in DB %s!', [mHilfsBelegKopf.GetNummer,FormatDateTime('dd.mm.yyyy',TConvertDatum.StaticIntDateToDateTime(mHilfsBelegKopf.LadisAuftrag.RechDat)), mActionStr]))
        except
          on E : EFakturUngleich
          do begin
            fLafaktuDB.AdoConnection.RollbackTrans;
            SendMessage(MsgWin,cOnLafaktuExportError, Integer(PChar(E.Message)), 0);
          end;

          on E : Exception
          do begin
            trace('TLafaktuExportManager.DoExportPrim -> ' + E.Message);
            fLafaktuDB.AdoConnection.RollbackTrans;

            if (fFehler.Count > 0)
            then fFehler.Add('');

            fFehler.Add('------ '+mHilfsBelegKopf.BelegTyp+' -----');
            fFehler.Add(E.Message);

            SendMessage(MsgWin,cOnLafaktuExportError, Integer(PChar(E.Message)), 0);
          end;
        end;
      end;//if

      if(mExportInfoListe.count mod 10 = 0)
      then begin
        SendMessage(MsgWin,cOnLafaktuExportInfo, Integer(PChar(mExportInfoListe.Text)), mExportInfoListe.count);
        mExportInfoListe.Clear;
      end;
      Application.ProcessMessages;
    end;//for

    if(mExportInfoListe.count > 0)
    then SendMessage(MsgWin,cOnLafaktuExportInfo, Integer(PChar(mExportInfoListe.Text)), mExportInfoListe.count);
  finally
    mExportInfoListe.Free;
    mBelegListe.Free;
    mNotEqualPosList.Free;
    mHilfsBelegKopf := nil;
  end;
end;

procedure TLafaktuManager.DoExportRgPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
var
  mFileStream : TFileStream;
begin
  DoExportPos( aBelegKopf,
               aJahr,
               aNummer,
               aNotEqualList,
               TLafaktu.StaticGetRgPosDatei(aJahr,aNummer),
               TLafaktu.cRechnung);
end;

procedure TLafaktuManager.DoMemData(aClearBrowData: Boolean);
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

procedure TLafaktuManager.DoMemDataPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf);
var
  mAnzRecords : integer;
  mKopfSatzNr: integer;
  mPosSatzNr: integer;
  mBelegTyp : Char;
  mAuftragType: AuftragType;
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
    aFakturBelegKopf.LadisLoad(mKopfSatzNr,aFileStream, mAuftragType);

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
                        fLafaktuMemData.SaveAuftragKopf);

        DoPos(aFakturBelegKopf,
              aJahr,
              aFakturBelegKopf.GetNummer,
              TLafaktu.StaticGetRgPosDatei(aJahr,aFakturBelegKopf.GetNummer),
              Char(aFakturBelegKopf.LadisAuftrag.RechGut),
              SaveAuftragPos);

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

procedure TLafaktuManager.DoPos(aBelegKopf: IFakturBelegKopf; aJahr, aNummer: Integer; aFileStream: TFileStream; aBelegArt: Char; aExportFakturSavePosFn: TFakturSavePosFn; aFakturPosCheckFn: TFakturPosCheckFn = nil);
var
  mAnzRecords : integer;
  mSatzNr: integer;
  mPosNr : integer;
  mMaxPosNr : integer;
  mLaNr : integer;
  mFakturPos: IFakturBelegPos;
  mBetrag : Int64;
  mNextPosNrOk : Boolean;
  mAuftragType: AuftragType;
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

      if not mFakturPos.LadisLoad(mSatzNr,aFileStream,mAuftragType)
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

      fLafaktuDB.LadePos(aNummer, mSatzNr);
      mFakturPos.DbID := fLafaktuDB.QR_AuftragPos.FieldByName('REC_ID').AsInteger;

      if Assigned(aFakturPosCheckFn)
      and not aFakturPosCheckFn(mPosNr,mFakturPos)
      then continue;

      aExportFakturSavePosFn(aBelegKopf,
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

function TLafaktuManager.GetMemDataKopf: TDataset;
begin
  result := fLafaktuMemData.mtFakturKopf;
end;

function TLafaktuManager.GetMemDataPos: TDataset;
begin
  result := fLafaktuMemData.mtFakturPos;
end;

function TLafaktuManager.LadeEinenBeleg(aBelegNr, aJahr: Integer; aLafakturBelegTyp: TLafaktuBelegTyp): Boolean;
var
  mFakturBelegKopf : IFakturBelegKopf;
begin
  result := false;
  if (aLafakturBelegTyp = TLafaktuBelegTyp.laRechnung)
  then mFakturBelegKopf := TRechnungKopf.Create(0)
  else mFakturBelegKopf := TGutschriftKopf.Create(0);

  try
    if mFakturBelegKopf.LadisLoadBelegNr(aBelegNr, aJahr, aLafakturBelegTyp)
    then begin
      result := true;
      SaveAuftragKopf(mFakturBelegKopf,
                      fLafaktuMemData.SaveAuftragKopf);

  //        if (aLafakturBelegTyp = TLafakturBelegTyp.laRechnung)
  //        then begin
  //          mFileStream := TLafaktu.StaticGetRgKopfDatei(aJahr);
  //          mFakturBelegKopf := TRechnungKopf.Create(aJahr);
  //        end
  //        else begin
  //          mFileStream := TLafaktu.StaticGetGuKopfDatei(aJahr);
  //          mFakturBelegKopf := TGutschriftKopf.Create(aJahr);
  //        end;
      DoPos(mFakturBelegKopf,
            aJahr,
            aBelegNr,
            TLafaktu.StaticGetRgPosDatei(aJahr,aBelegNr),
            Char(mFakturBelegKopf.BelegTyp),
            SaveAuftragPos,
            nil);
    end;//if
  finally
    mFakturBelegKopf := nil;
  end;
end;

procedure TLafaktuManager.LadisLoadVonBisBelegDatum(aVonDatum, aBisDatum: TDateTime; aBelegListe: TLafaktuKopfDataListe; aBelegTyp: TLafaktuBelegTyp);
var
  mJahr: Integer;
  i :Integer;
  mVonJahr: Integer;
  mBisJahr: Integer;
  mAuftragKopf : IFakturBelegKopf;
begin
  aBelegListe.Clear;
  mVonJahr := YearOf(aVonDatum);
  mBisJahr := YearOf(aBisDatum);
  for mJahr := mVonJahr to mBisJahr
  do begin
    case aBelegTyp of
      TLafaktuBelegTyp.laRechnung: mAuftragKopf := TRechnungKopf.Create(mJahr);
      TLafaktuBelegTyp.laGutschrift: mAuftragKopf := TGutschriftKopf.Create(mJahr);
      else exit;
    end;

    try
      mAuftragKopf.LadisLoad(
                mJahr,
                aBelegTyp,
                // TLadisBeforeLoadKopfFn = reference to procedure(aLadisKopfFnData: TLadisKopfFnData);
                procedure (var aLadisKopfFnData: TLafaktuKopfLoadData)
                var
                  s : string;
                begin
                  if (MsgWin > 0)
                  then begin
                    if(aLadisKopfFnData.LafaktuBelegTyp = TLafaktuBelegTyp.laRechnung)
                    then s := Format('%d Rechnungen in %s gefunden',[aLadisKopfFnData.AnzahlRecords, aLadisKopfFnData.Dateiname])
                    else s := Format('%d Gutschriften in %s gefunden',[aLadisKopfFnData.AnzahlRecords, aLadisKopfFnData.Dateiname]);
                    SendMessage(MsgWin, cOnLafaktuStartBelegPruefung, Integer(PChar(s)), 0);
                  end;
                  Inc(i);
                  Application.ProcessMessages;
                end,
                // TLadisLoadKopfFn = reference to procedure(aKopf: IFakturBelegKopf);
                procedure(aKopf:TLadisKopfData; var aLadisKopfFnData: TLafaktuKopfLoadData)
                var
                  mBelegDatum: TDateTime;
                  s : string;
                begin
                  mBelegDatum := TConvertDatum.StaticIntDateToDateTime(aKopf.LadisFakturAuftragType.RechDat);
                  Application.ProcessMessages;

                  if ((mBelegDatum >= Trunc(aVonDatum))and(mBelegDatum < DateUtils.IncDay(Trunc(aBisDatum))))
                  then begin
                    if(aLadisKopfFnData.LafaktuBelegTyp = TLafaktuBelegTyp.laRechnung)
                    then begin
                      if(aKopf.LadisFakturAuftragType.RechGut <> TLafaktu.cRechnung)
                      then exit;
                      s := Format('Rechnung %d vom %s in Liste eingetragen',[Abs(aKopf.LadisFakturAuftragType.Nummer), FormatDateTime('dd.mm.yyyy',TConvertDatum.StaticIntDateToDateTime(aKopf.LadisFakturAuftragType.RechDat))])
                    end
                    else begin
                      if(aKopf.LadisFakturAuftragType.RechGut <> TLafaktu.cGutschrift)
                      then exit;
                      s := Format('Gutschrift %d vom %s in Liste eingetragen',[Abs(aKopf.LadisFakturAuftragType.Nummer), FormatDateTime('dd.mm.yyyy',TConvertDatum.StaticIntDateToDateTime(aKopf.LadisFakturAuftragType.RechDat))]);
                    end;

                    aKopf.Jahr := mJahr;
                    aBelegListe.Add(aKopf);
                    aLadisKopfFnData.TouchedRecords := aBelegListe.Count;

                    if (MsgWin > 0)
                    then SendMessage(MsgWin, cOnLafaktuExportInfo, Integer(PChar(s)), i);
                  end;
                end,
                // TLadisAbbruchKopfFn = reference to function (var aLadisKopfFnData: TLafaktuKopfLoadData): Boolean;
                function (var aLadisKopfFnData: TLafaktuKopfLoadData):Boolean
                begin
                  result := fAbbruch;
                end,
                //TLadisAfterLoadKopfFn = reference to procedure(aLadisKopfFnData: TLadisKopfFnData);
                procedure (var aLadisKopfFnData: TLafaktuKopfLoadData)
                var
                  s: string;
                begin
                  if (MsgWin > 0)
                  then begin
                    if(aLadisKopfFnData.LafaktuBelegTyp = TLafaktuBelegTyp.laRechnung)
                    then s := Format('%d Rechnungen für den Export vorbereitet',[aLadisKopfFnData.TouchedRecords])
                    else s := Format('%d Gutschriften für den Export vorbereitet',[aLadisKopfFnData.TouchedRecords]);
                    SendMessage(MsgWin, cOnLafaktuEndBelegPruefung, Integer(PChar(s)), i);
                  end;//if
                end
                );
    finally
      mAuftragKopf := nil;
    end;
  end;//for
end;

function TLafaktuManager.SaveAuftragKopf(aFakturBelegKopf: IFakturBelegKopf; aSaveAuftragKopfPrimFn: TSaveAuftragKopfPrimFn): Integer;
var
  mAenderungsDatumStr : string;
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

  mAenderungsDatumStr := DateTimeToStr(aFakturBelegKopf.LadisAuftrag.Aenderungsdat);

  aSaveAuftragKopfPrimFn( Abs(aFakturBelegKopf.LadisAuftrag.Nummer),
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
                          aFakturBelegKopf.LadisAuftrag.PaList2[21],
                          aFakturBelegKopf.LadisAuftrag.PaList2[22],
                          aFakturBelegKopf.LadisAuftrag.PaList2[23],
                          aFakturBelegKopf.LadisAuftrag.PaList2[24],
                          aFakturBelegKopf.LadisAuftrag.PaList2[25],
                          aFakturBelegKopf.LadisAuftrag.PaList2[26],
                          aFakturBelegKopf.LadisAuftrag.PaList2[27],
                          aFakturBelegKopf.LadisAuftrag.PaList2[28],
                          aFakturBelegKopf.LadisAuftrag.PaList2[29],
                          aFakturBelegKopf.LadisAuftrag.PaList2[30],
                          Strip(aFakturBelegKopf.LadisAuftrag.UmstId),
                          aFakturBelegKopf.LadisAuftrag.AltRgKopf,
                          mLeistVonDat,
                          mLeistBisDat,
                          aFakturBelegKopf.LadisAuftrag.UsdEurKurs,
                          aFakturBelegKopf.LadisAuftrag.UsdEndbetrag,
                          aFakturBelegKopf.LadisAuftrag.SammelKz,
                          aFakturBelegKopf.LadisAuftrag.SammelRgNr,
                          aFakturBelegKopf.DbID);
end;

function TLafaktuManager.SaveAuftragPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer): Integer;
begin
  fLafaktuMemData.SaveAuftragPos(aBelegKopf.GetNummer, //aBelegNr
                                 aBelegKopf.GetNummer,
                                 aAuftragPos.PosIndex,
                                 Char(aBelegKopf.BelegTyp) ,//aBelegArt,
                                 aAuftragPos.LadisAuftragPos.LaNummer, // aLaNummer: integer;
                                 Strip(aAuftragPos.LadisAuftragPos.Bezeichnung),
                                 aAuftragPos.LadisAuftragPos.Menge,
                                 aAuftragPos.LadisAuftragPos.Einzelpreis,
                                 aAuftragPos.LadisAuftragPos.RabattPreis / 100,
                                 aAuftragPos.LadisAuftragPos.GesamtNetto / 100,
                                 aAuftragPos.LadisAuftragPos.MwstKz,
                                 aAuftragPos.LadisAuftragPos.GesamtBrutto / 100,
                                 Strip(aAuftragPos.LadisAuftragPos.Einheit),
                                 aAuftragPos.LadisAuftragPos.BemerkungKennz,
                                 aAuftragPos.LadisAuftragPos.RabattProzentNeu,
                                 aAuftragPos.LadisAuftragPos.BiodataArbeit_,
                                 aAuftragPos.LadisAuftragPos.PaketFlag,
                                 Strip(aAuftragPos.LadisAuftragPos.StrukturKey),
                                 aAuftragPos.LadisAuftragPos.EinzelUsd,
                                 aAuftragPos.LadisAuftragPos.GesamtUsd /100,
                                 aAuftragPos.Status,
                                 aAuftragPos.Ulfd,
                                 aID);
end;

class procedure TLafaktuManager.StaticDoExport(const aConnectionString: string; aVonDatum, aBisDatum: TDateTime; aMitInfo: Boolean);
var
  mLafaktuManager: TLafaktuManager;
begin
  mLafaktuManager := TLafaktuManager.Create(aConnectionString, aMitInfo, 0);
  try
    mLafaktuManager.DoExport(aVonDatum, aBisDatum);
  finally
    mLafaktuManager.Free;
  end;
end;

class procedure TLafaktuManager.StaticShowBelege(const aConnectionString: string);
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
function TLafaktuManager.VergleicheKopf(aBelegKopf: AuftragType): Boolean;
begin
  result := true;
end;

function TLafaktuManager.VergleichePos(aBelegPos: LafaktuAuftragPostenType): Boolean;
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
