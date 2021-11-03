unit uLafaktuExportManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,Typen,
  uGutschrift, uRechnung, uLafaktuDB, uLafaktu, uAuftragKopf, uAuftragPos, uRechnungPos, uGutschriftPos,
  System.Generics.Collections, System.Generics.Defaults, uException, uInfoTextManager;

type
  TExportFakturKopfDB_Fn = procedure (aBelegKopf: IFakturBelegKopf) of object;
  TExportFakturPosDB_Fn = function (aAuftragKopfNummer: Integer; aAuftragPos: TAuftragPos; aID: Integer): Integer of object;
  TExportFakturPosFn = procedure (aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>) of object;
  TLafaktuActionFn = reference to procedure( aJahr : Integer);
  TLafaktuFehlerFn = reference to procedure;
  TSaveAuftragKopfPrimFn = function (aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: integer;
                                     const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string;
                                     aLiNummer: integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string;
                                     aPreisTabelle: integer; aBestellDat: Tdatetime;
                                     const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string;
                                     aRechnungFlag: integer; aRechDat: TDateTime;
                                     const aRechnungNummer: string;
                                     aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: integer; aSkontoProzent: extended; aNettoTage: integer; aSkontoZiel: TDateTime; aSkontoAbzug: int64; aNettoZiel: TDateTime; aErledigt, aFibuFertig: integer;
                                     const aKuName3: string; aSprache, aMwstKz, aPaList01,
                                     aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20: integer; const aUmstId: string; aAltRgKopf: integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: integer; aID: integer = 0): Integer;
   TSaveAuftragKopf = function(aFakturBelegKopf: IFakturBelegKopf; aID: Integer = 0): Integer;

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
    procedure DoExportPrim(aJahr: Integer; aFileStream: TFileStream; aFakturBelegKopf: IFakturBelegKopf; aExportBelegKopfDB: TExportFakturKopfDB_Fn; aExportBelegPosFn: TExportFakturPosFn);
    procedure DoExportGutPos(aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
    procedure DoExportPos(aJahr, aNummer: Integer; aFileStream: TFileStream; aBelegArt: Char; aNotEqualList: TList<IFakturBelegPos>; aExportFakturPosDB_Fn: TExportFakturPosDB_Fn);
    procedure DoExportRgPos(aJahr, aNummer: Integer; aNotEqualList: TList<IFakturBelegPos>);
    procedure DoExportBelegGutKopfDB(aFakturBelegKopf: IFakturBelegKopf);
    procedure DoExportBelegRgKopfDB(aFakturBelegKopf: IFakturBelegKopf);
    {{
    Vergleicht den Ladis-Beleg-Kopf mit dem, aus dem DB-Datensatz, auf dem Query aktuell steht.
    Gibt „true“ bei Gleichheit zurueck, sonst „false“.
    Etwaige Ungleichheiten werden in der Protokoll-Liste „fUngleichheiten“ notiert.
    }
    function VergleicheKopf(aBelegKopf: AuftragType): Boolean;
    function VergleichePos(aBelegPos: LafaktuAuftragPostenType): Boolean;
    procedure DoAbbruch(Sender: TObject);
    function CreateFakturPos(aBelegArt: Char; aJahr, aNummer: Integer): IFakturBelegPos;
  public
    constructor Create(const aConnectionString: string; aStartJahr, aEndJahr: Integer; aMitInfo: Boolean); reintroduce;
    destructor Destroy; override;
    procedure DoAction(aActionProc: TLafaktuActionFn; aFehlerProc: TLafaktuFehlerFn = nil; const aInfoText: string = '');
    class procedure StaticDoExport(const aConnectionString: string; aStartJahr, aEndJahr: Integer; aMitInfo: Boolean); static;
    class procedure StaticShowBelege(const aConnectionString: string); static;
    procedure DoExport;
    procedure SetBrowData;
    procedure DoBrowData(aClearBrowData: Boolean);
    procedure ClearBrowData;
    property GutschriftList: TGutschriftList read fGutschriftList write fGutschriftList;
    property RechnungList: TRechnungList read fRechnungList write fRechnungList;
  end;


implementation

uses uDatei, Funktion, IOUtils, Sonstig, FmtBCD, uLafaktuBelegForm;

{
********************************************************************************************************************************************************************************************************************************************** TLafaktuExportManager ***********************************************************************************************************************************************************************************************************************************************
}
constructor TLafaktuExportManager.Create(const aConnectionString: string; aStartJahr, aEndJahr: Integer; aMitInfo: Boolean);
begin
  inherited Create;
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
  FreeAndNil(fProgressbarData);
  FreeAndNil(fFehler);
  FreeAndNil(fLafaktuDB);
  FreeAndNil(fRechnungList);
  FreeAndNil(fGutschriftList);
  inherited Destroy;
end;

procedure TLafaktuExportManager.ClearBrowData;
begin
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

procedure TLafaktuExportManager.DoBrowData(aClearBrowData: Boolean);
begin
  if aClearBrowData
  then ClearBrowData();

  DoAction(// Action-Proc
           procedure(aJahr: Integer)
           var
             mFileStream : TFileStream;
           begin
             mFileStream := TLafaktu.StaticGetRgKopfDatei(aJahr);
             if Assigned(mFileStream)
             then begin
               try
               finally
                 mFileStream.Free;
               end;
             end;//if

             mFileStream := TLafaktu.StaticGetGuKopfDatei(aJahr);
             if Assigned(mFileStream)
             then begin
               try
               finally
                 mFileStream.Free;
               end;
             end;//if
           end,
           // Fehler-Proc
           nil,
           // Info-Text
           'Lade Rechnungen und Gutschriften');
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
                              DoExportBelegRgKopfDB,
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
                              DoExportBelegGutKopfDB,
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

procedure TLafaktuExportManager.DoExportBelegGutKopfDB(aFakturBelegKopf: IFakturBelegKopf);
begin
  fLafaktuDB.SaveGutKopf(aFakturBelegKopf as TGutschriftKopf);
end;

procedure TLafaktuExportManager.DoExportBelegRgKopfDB(aFakturBelegKopf: IFakturBelegKopf);
begin
  fLafaktuDB.SaveRgKopf(aFakturBelegKopf as TRechnungKopf);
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

procedure TLafaktuExportManager.SetBrowData;
begin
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
