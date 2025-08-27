unit uVersandData;

interface

uses
  System.SysUtils, System.Classes,Typen,  uProbe, Data.DB, JvMemoryDataset,
  uPbVersand, JvDataSource, Datasnap.DBClient, uException;

type
  EVersandData = class(ELadisException)
  end;

  TVersandData = class(TDataModule)
    mtVersandDtl: TClientDataSet;
    scrVersandDatei: TJvDataSource;
    mtVersandDtlMasterRef: TIntegerField;
    mtVersandDtlPI: TLargeintField;
    mtVersandDtlUlfd: TSmallintField;
    mtVersandDtlPbDat: TDateTimeField;
    mtVersandDtlAnalyseNr: TIntegerField;
    mtVersandDtlAnalyseName: TStringField;
    mtVersandDtlPB: TLargeintField;
    mtVersandMst: TClientDataSet;
    mtVersandMstDatei: TStringField;
    mtVersandMstID: TAutoIncField;
    mtVersandMstOk: TSmallintField;
    mtVersandMstStatus: TSmallintField;
    mtVersandMstKundeNr: TLongWordField;
    mtVersandMstKundeName: TStringField;
    mtVersandMstEigeneEmail: TSmallintField;
    mtVersandDtlStatus: TSmallintField;
    mtVersandDtlPbVersion: TStringField;
    mtVersandDtlID: TAutoIncField;
    mtVersandMstAnzPB: TIntegerField;
    srcVersandDtl: TJvDataSource;
    mtVersandMstDateiTyp: TStringField;
    mtVersandDtlPbMitVersion: TStringField;
    mtVersandMstVersandstatus: TSmallintField;
    mtVersandDtlKundeNr: TIntegerField;
    mtVersandDtlKundename: TStringField;
    mtVersandDtlDatei: TStringField;
    mtVersandMstNurDateiname: TStringField;
    mtVersandDtlBemerkung: TBlobField;
    mtVersandDtlBemerkungTitel: TStringField;
    mtVersandDtlBemerkungPbWesen: TBlobField;
    mtVersandDtlBemerkungPbWesenTitel: TStringField;
    mtAbschluss: TClientDataSet;
    mtVersandDtlMitarbeiterNr: TIntegerField;
    mtVersandDtlVorname: TStringField;
    mtVersandDtlNachname: TStringField;
    mtAbschlussPI: TLargeintField;
    mtAbschlussKundeNr: TIntegerField;
    mtAbschlussKundeName: TStringField;
    mtAbschlussMitarbeiterNr: TIntegerField;
    mtAbschlussVorname: TStringField;
    mtAbschlussNachname: TStringField;
    mtAbschlussStatus: TSmallintField;
    mtAbschlussPB: TStringField;
    mtAbschlussNurDatei: TStringField;
    mtVersandMstGenehmigt: TSmallintField;
    mtVersandDtlGenehmigt: TSmallintField;
    mtVersandDtlGenehmigtImg: TBlobField;
    mtVersandDtlPortalBemerkung: TMemoField;
    mtVersandMstNotizVorhanden: TSmallintField;
    mtVersandMstAlleNotizen: TBlobField;
    mtVersandMstVereinbarungen: TMemoField;
    mtVersandMstFormularTyp: TSmallintField;
    mtVersandMstPI: TLargeintField;
    mtVersandDtlTermin: TDateTimeField;
    mtVersandDtlMinTermin: TDateTimeField;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure mtVersandMstNewRecord(DataSet: TDataSet);
    procedure mtVersandMstKundeNrGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure mtVersandMstBeforeDelete(DataSet: TDataSet);
    procedure mtVersandDtlPBGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure mtVersandMstVersandstatusGetText(Sender: TField; var Text: string; DisplayText: Boolean);
    procedure mtVersandMstVersandstatusSetText(Sender: TField; const Text: string);
    {{
    Einige Daten mit dem relevanten Dateinamen in der Versandliste mit den Werten aus dem Dataset synchronisieren.
    Beim Scannen einer einzelnen PI werden die Client-Datasets zunaechst geleert.
    Bestimmte Werte aus der Versandliste werden dann in das  Dataset zurueckgeschrieben.
    }
    procedure mtVersandMstAfterPost(DataSet: TDataSet);
    procedure mtVersandDtlCalcFields(DataSet: TDataSet);
    procedure mtVersandMstGenehmigtGetText(Sender: TField; var Text: string; DisplayText: Boolean);
  private
    fPbVersandListe: TPbVersandListe;
  public
    procedure FuelleDatasets(const aKomplettDatei: string; aKundeNr: Integer; const aKundeName: string; aStatus: TPbVersandStatus; aEigeneMail: Integer; aPI, aPbNr: LongWord; const aPbMitVersion: string; aAnalyse: Integer; const aAnalyseName, aBemerkungPbWesen: string; aOk: Integer; const aBemerkung: string; aUlfd: Integer; aGenehmigt: Boolean; aFormularTyp: TFormularTyp; aTermin, aMinTermin: TDatetime);
    procedure AddInVersandliste(aProbe: TProbe; aPruefsatzIndex: Integer; const aDatei, aPbVersion: string; aOk: Boolean; aFormularTyp: TFormularTyp);
    procedure SetAlleEigeneEmail(aStatus: Boolean);
    procedure SetAlleOk(aStatus: Boolean);
    procedure VersandlisteToDataset;
    function FindPbInDataset(const aPB: string): Boolean;
    {{
    Liste aller PB-Versand-Daten, die in mtVersandDtl enthalten sind.
    Die Master-Detail-Beziehung von mtVersandDtl zu mtVersandMst ist nicht relevant.
    }
    property PbVersandListe: TPbVersandListe read fPbVersandListe;
  end;

implementation

uses
  Sonstig,uPruefsatz, uAnalyse, uKunde, Variants, uProbenAnalyse, System.IOUtils,
  Vcl.Graphics,Vcl.Imaging.pngimage, Bemerkung, uConvertDatum, dProbe;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TVersandData *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TVersandData.AddInVersandliste(aProbe: TProbe; aPruefsatzIndex: Integer; const aDatei, aPbVersion: string; aOk: Boolean; aFormularTyp: TFormularTyp);
var
  mDatum : TDateTime;
  mPruefSatz : TPruefSatz;
  mLadisAnalyse : AnalyseType;
  mAnalyse : TAnalyse;
  mKunde : TKunde;
  mLadisKunde : KundenType;
  mPruefKey : string;
  mBemerkungPI: TStringlist;
  mKundeNr : integer;
  mLadisProbe : ProbenType;
begin
  FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse), 0);
  mAnalyse := TAnalyse.Create(mLadisAnalyse);
  mPruefSatz := TPruefSatz.CreateSimple;
  FillChar(mLadisKunde, SizeOf(mLadisAnalyse),0);
  mKunde := TKunde.Create(mLadisKunde);
  try
    mPruefKey := TPruefSatz.StaticGetPruefKey(aProbe.LadisProbe.PIDat, aProbe.LadisProbe.PILfd, aProbe.PruefsatzListe[aPruefsatzIndex].LadisPruefsatz.ULfd);
    if not mPruefSatz.LoadPruefsatz(mPruefKey)
    then raise EVersandData.CreateFmt('TVersandData.AddInVersandliste' +#13#10+ 'PI "%s" --- Konnte Prüfsatz mit Key "%s" nicht laden!',[aProbe.GetPI, mPruefKey] );

    if not mAnalyse.LoadAnalyse(aProbe.PruefsatzListe[aPruefsatzIndex].LadisPruefsatz.Analyseart, false)
    then raise EVersandData.CreateFmt('TVersandData.AddInVersandliste' +#13#10+ 'PI "%s" --- Konnte Analyse-Nr. "%d" nicht laden!',[aProbe.GetPI, aProbe.PruefsatzListe[aPruefsatzIndex].LadisPruefsatz.Analyseart] );

    mKundeNr := aProbe.HolePruefauftragKundeNr(aProbe.PruefsatzListe[aPruefsatzIndex].LadisPruefsatz.ULfd);
    if not mKunde.LoadKunde(mKundeNr)
    then raise EVersandData.CreateFmt('TVersandData.AddInVersandliste' +#13#10+ 'PI "%s" --- Konnte Kunde-Nr. "%d" nicht laden!',[aProbe.GetPI, mKundeNr]);

    mBemerkungPI := TStringlist.Create;
    try
      mLadisProbe := aProbe.LadisProbe;
      GetStlFromBuffer(mLadisProbe.Infos,Sizeof(mLadisProbe.Infos),mBemerkungPI);
      PbVersandListe.Add(TPbVersand.Create( aDatei,
                                            IntToStr(mPruefSatz.PruefberichtNr) + Trim(aPbVersion),
                                            ValI(aProbe.GetPI),
                                            IntToStr(mAnalyse.LadisAnalyse.Nummer),
                                            Strip(mAnalyse.LadisAnalyse.Oberbegriff),
                                            0, // DatasetRowID
                                            mKunde.LadisKunde.Nummer,
                                            Strip(mKunde.LadisKunde.Firma),
                                            false, // EigeneMail
                                            TPbVersandStatus.pbvsNeu,
                                            aOk,
                                            mPruefSatz.LadisPruefsatz.ULfd,
                                            mBemerkungPI.Text,
                                            BemerkungFileOpen(mLadisProbe, false),
                                            0,// DbID
                                            '', // TimeStamp
                                            aFormularTyp,
                                            false, // Dummy-Version
                                            mPruefSatz.LadisPruefsatz.PaNr,
                                            '', //Portal-Notizen
                                            TConvertDatum.StaticIntDateToDateTime(mLadisProbe.PruefAuftrag[aPruefsatzIndex].TerminDat)
                                            ));
    finally
      mBemerkungPI.Free;
    end;
  finally
    mKunde.Free;
    mPruefSatz.Free;
    mAnalyse.Free;
  end;
end;

procedure TVersandData.DataModuleCreate(Sender: TObject);
begin
  if not mtVersandMst.Active
  then mtVersandMst.CreateDataSet;

  if not mtVersandDtl.Active
  then mtVersandDtl.CreateDataSet;

  if not mtAbschluss.Active
  then mtAbschluss.CreateDataSet;

  fPbVersandListe := TPbVersandListe.Create;
end;

procedure TVersandData.DataModuleDestroy(Sender: TObject);
begin
  mtVersandDtl.Close;
  mtVersandMst.Close;
  fPbVersandListe.Free;
end;

function TVersandData.FindPbInDataset(const aPB: string): Boolean;
var
  mMstOrgFiltered : Boolean;
  mDtlOrgFiltered : Boolean;
  mOrgMasterID : integer;
begin
  result := false;
  mtVersandMst.DisableControls;
  mtVersandDtl.DisableControls;
  mOrgMasterID := mtVersandMstID.AsInteger;
  mMstOrgFiltered := mtVersandMst.Filtered;
  mtVersandMst.Filtered := false;
  mDtlOrgFiltered := mtVersandDtl.Filtered;
  mtVersandDtl.Filtered := false;
  try
    mtVersandMst.First;
    while not mtVersandMst.Eof do begin
      mtVersandDtl.First;
      if mtVersandDtl.Locate('PbMitVersion',aPB,[]) then begin
        result := true;
        exit;
      end;
      mtVersandMst.Next;
    end;
  finally
    mtVersandMst.Filtered := mMstOrgFiltered;
    mtVersandDtl.Filtered := mDtlOrgFiltered;
    mtVersandMst.Locate('ID',mOrgMasterID,[]);
    mtVersandMst.EnableControls;
    mtVersandDtl.EnableControls;
  end;
end;

procedure TVersandData.FuelleDatasets(const aKomplettDatei: string; aKundeNr: Integer; const aKundeName: string; aStatus: TPbVersandStatus; aEigeneMail: Integer; aPI, aPbNr: LongWord; const aPbMitVersion: string; aAnalyse: Integer; const aAnalyseName, aBemerkungPbWesen: string; aOk: Integer; const aBemerkung: string; aUlfd: Integer; aGenehmigt: Boolean; aFormularTyp: TFormularTyp; aTermin, aMinTermin: TDatetime);
var
  mPng : TPngImage;
  mImageStream : TMemoryStream;
  mMustCount: Boolean;
begin
  mMustCount := false;

  if not mtVersandMst.Locate('Datei',aKomplettDatei,[])
  then mtVersandMst.Insert
  else mtVersandMst.Edit;

  mtVersandMst['Datei'] := aKomplettDatei;
  mtVersandMst['NurDateiname'] := TPath.GetFileName(aKomplettDatei);
  mtVersandMst['KundeNr'] := aKundeNr;
  mtVersandMst['KundeName'] := aKundeName;
  mtVersandMst['VersandStatus'] := Integer(aStatus);
  mtVersandMst['Ok'] := aOk;
  mtVersandMst['EigeneEmail'] := aEigeneMail;
  mtVersandMst['FormularTyp'] := aFormularTyp;
  mtVersandMst['PI'] := aPI;
  mtVersandMst.Post;

  if(mtVersandDtl.Locate('PbMitVersion',aPbMitVersion,[]))
  then mtVersandDtl.edit
  else begin
    mtVersandDtl.insert;
    mMustCount := true;
  end;

  mtVersandDtl['MasterRef'] := mtVersandMstID.AsInteger;
  mtVersandDtl['PI'] := aPI;
  mtVersandDtl['PB'] := aPbNr;
  mtVersandDtl['PbMitVersion'] := aPbMitVersion;
  mtVersandDtl['AnalyseNr'] := aAnalyse;
  mtVersandDtl['AnalyseName'] := aAnalyseName;
  mtVersandDtl['KundeNr'] := aKundeNr;
  mtVersandDtl['Bemerkung'] := aBemerkung;
  mtVersandDtl['BemerkungPbWesen'] := aBemerkungPbWesen;
  mtVersandDtl['Ulfd'] := aUlfd;
  mtVersandDtl['Genehmigt'] := Integer(aGenehmigt);
  mtVersandDtl['Termin'] := aTermin;
  mtVersandDtl['MinTermin'] := aMinTermin;
  mtVersandDtl.Post;

  if mMustCount
  then begin
    mtVersandMst.Edit;
    mtVersandMst['AnzPB'] := mtVersandMstAnzPB.AsInteger + 1;
    mtVersandMst.Post;
  end;//if
end;

procedure TVersandData.mtVersandDtlCalcFields(DataSet: TDataSet);
begin
//  Dataset['BemerkungTitel'] := 'Bemerkung --- PI' + mtVersandDtlPI.AsString;
//  Dataset['BemerkungPbWesenTitel'] := 'Bemerkung --- PB-Wesen';
  Dataset['BemerkungTitel'] := 'Bemerkung --- PB-Wesen --- PI' +  Trim(mtVersandDtlPI.AsString);
  Dataset['BemerkungPbWesenTitel'] := 'Bemerkung --- Probe --- PI' + Trim(mtVersandDtlPI.AsString);
end;

procedure TVersandData.mtVersandDtlPBGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := Trim(mtVersandDtlPB.AsString) + Trim(mtVersandDtlPbVersion.AsString);
end;

{{
Einige Daten mit dem relevanten Dateinamen in der Versandliste mit den Werten aus dem Dataset synchronisieren.
Beim Scannen einer einzelnen PI werden die Client-Datasets zunaechst geleert.
Bestimmte Werte aus der Versandliste werden dann in das  Dataset zurueckgeschrieben.
}
procedure TVersandData.mtVersandMstAfterPost(DataSet: TDataSet);
var
  mDateiListe : TPbVersandListe;
  I, mIndex: Integer;
begin
  mDateiListe := TPbVersandListe.Create;
  try
    PbVersandListe.FindDatei(DataSet.FieldByName('Datei').AsString,mDateiListe);
    for I := 0 to mDateiListe.Count-1 do begin
      mIndex := PbVersandListe.IndexOf(mDateiListe.Items[i]);
      TPbVersand(PbVersandListe.Items[mIndex]).Ok := Boolean(DataSet.FieldByName('Ok').AsInteger);
      TPbVersand(PbVersandListe.Items[mIndex]).EigeneMail := Boolean(DataSet.FieldByName('EigeneEmail').AsInteger);
      TPbVersand(PbVersandListe.Items[mIndex]).Status := TPbVersandStatus(DataSet.FieldByName('VersandStatus').AsInteger);
    end; //for
  finally
    mDateiListe.Free;
  end;
end;

procedure TVersandData.mtVersandMstBeforeDelete(DataSet: TDataSet);
begin
  while not mtVersandDtl.IsEmpty do
    mtVersandDtl.Delete;
end;

procedure TVersandData.mtVersandMstGenehmigtGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
end;

procedure TVersandData.mtVersandMstKundeNrGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
end;

procedure TVersandData.mtVersandMstNewRecord(DataSet: TDataSet);
begin
  Dataset['VersandStatus'] := Integer(TPbVersandStatus.pbvsNeu);
  Dataset['Ok'] := 1;
  Dataset['EigeneEmail'] := 1;
  Dataset['Genehmigt'] := 0;
end;

procedure TVersandData.mtVersandMstVersandstatusGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := cPbVersandStatus[TPbVersandStatus(Sender.AsInteger)];
end;

procedure TVersandData.mtVersandMstVersandstatusSetText(Sender: TField; const Text: string);
var
  I: TPbVersandStatus;
begin
  for I := Low(TPbVersandStatus) to High(TPbVersandStatus) do begin
    if (Text = cPbVersandStatus[i]) then begin
      Sender.AsInteger := integer(i);
      exit;
    end;
  end;
end;

procedure TVersandData.SetAlleEigeneEmail(aStatus: Boolean);
var
  mBm : TBookmark;
begin
  mBm := mtVersandMst.Bookmark;
  mtVersandMst.DisableControls;
  try
    mtVersandMst.First;
    while not mtVersandMst.Eof do begin
      mtVersandMst.Edit;
      mtVersandMstEigeneEmail.AsInteger := Integer(aStatus);
      mtVersandMst.Post;
      mtVersandMst.Next;
    end; //while
  finally
    if mtVersandMst.BookmarkValid(mBm)then
      mtVersandMst.GotoBookmark(mBm);
    mtVersandMst.FreeBookmark(mBm);
    mtVersandMst.EnableControls;
  end;
end;

procedure TVersandData.SetAlleOk(aStatus: Boolean);
var
  mBm : TBookmark;
begin
  mBm := mtVersandMst.Bookmark;
  mtVersandMst.DisableControls;
  try
    mtVersandMst.First;
    while not mtVersandMst.Eof do begin
      mtVersandMst.Edit;
      mtVersandMstOk.AsInteger := Integer(aStatus);
      mtVersandMst.Post;
      mtVersandMst.Next;
    end; //while
  finally
    if mtVersandMst.BookmarkValid(mBm)then
      mtVersandMst.GotoBookmark(mBm);
    mtVersandMst.FreeBookmark(mBm);
    mtVersandMst.EnableControls;
  end;
end;

procedure TVersandData.VersandlisteToDataset;
var
  I,j: Integer;
  mPbVersand : TPbVersand;
  mAnalyseNr: integer;
  mPiListe: TStringList;
  mFindList: TPbVersandListe;
  mPi64: int64;
  mProbeData: TProbeData;
  mMinTermin: TDateTime;
begin
//  mtVersandMst.EmptyDataSet;
//  mtVersandDtl.EmptyDataSet;
  mFindList:= TPbVersandListe.Create;
  mPiListe:= TStringList.Create;
  mProbeData:= TProbeData.Create(nil);
  try
    fPbVersandListe.SortPI;
    for i := 0 to fPbVersandListe.Count-1
    do begin
      mPbVersand := TPbVersand(fPbVersandListe[i]);

      if(mPiListe.IndexOf(IntToStr(mPbVersand.PI)) > -1 )
      then Continue;

      mPiListe.Add(IntToStr(mPbVersand.PI));
    end; //for

    for i := 0 to mPiListe.Count-1
    do begin
      mFindList.Clear;

      if(   not (TryStrToInt64(mPiListe[i],mPi64))
         or not fPbVersandListe.FindPI(mPi64, mFindList))
      then Continue;

      mMinTermin := mProbeData.HoleProbenAnalyseMinTermin(mPI64);

      for j := 0 to mFindList.Count-1
      do begin
        mPbVersand := TPbVersand(mFindList[j]);

        if not TryStrToInt(mPbVersand.Analyse, mAnalyseNr)
        then raise EVersandData.CreateFmt('TVersandData.VersandlisteToDataset-> Datei "%s" --- Analysen-Nr. "%s" ist ungültig!',[mPbVersand.Datei,mPbVersand.Analyse]);

        FuelleDatasets(mPbVersand.Datei,
                       mPbVersand.KundeNr,
                       mPbVersand.KundeName,
                       mPbVersand.Status,
                       Integer(mPbVersand.EigeneMail),
                       mPbVersand.PI,
                       mPbVersand.PB,
                       mPbVersand.PbMitVersion,
                       mAnalyseNr,
                       mPbVersand.AnalyseName,
                       mPbVersand.BemerkungPbWesen,
                       Integer(mPbVersand.Ok),
                       mPbVersand.Bemerkung,
                       mPbVersand.ULfd,
                       Boolean(mPbVersand.Genehmigt),
                       mPbVersand.FormularTyp,
                       mPbVersand.TerminDatum,
                       mMinTermin
                       );
        mPbVersand.DataRowID := mtVersandMstID.AsInteger;
      end; //for
    end; //for
  finally
    mProbeData.Free;
    mPiListe.Free;
    mFindList.Free;
  end;
end;



{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.
