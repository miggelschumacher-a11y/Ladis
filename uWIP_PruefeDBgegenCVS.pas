unit uWIP_PruefeDBgegenCVS;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, CsvReader, dWorkInProgress,
  System.Generics.Collections, Generics.Defaults,uBasisList,uLadisProgressForm;

type
  TWIP_Fehler = (wipKeinFehler,
                 wipNichtInDBgefunden);

  TWIPdata = class(TObject)
  private
    fAnalyseName: string;
    fAnalyseNr: Integer;
    fEndpreis: Double;
    fFaktuDat: string;
    fKonto: Integer;
    fKost1: Integer;
    fKost2: Integer;
    fKost3: Integer;
    fKost4: Integer;
    fKost5: Integer;
    fKostBetrag1: Real;
    fKostBetrag2: Real;
    fKostBetrag3: Real;
    fKostBetrag4: Real;
    fKostBetrag5: Real;
    fKundeNr: Integer;
    fPaketNr: Integer;
    fPA_Dat: string;
    fPA_Status: string;
    fPB_Nr: string;
    fPB_Status: string;
    fPI_Nr: string;
    fRabatt: Real;
    fPA_Nr: Integer;
    fVkPreis: Double;
    fKundeName: string;
    fCheckStatus: TWIP_Fehler;
    function GetFaktuDat: string;
    function GetPA_Dat: string;
    function CheckDatum(const aDatumText: string): string;
    function GetCheckStatusText: string;
  public
    property AnalyseName: string read fAnalyseName write fAnalyseName;
    property AnalyseNr: Integer read fAnalyseNr write fAnalyseNr;
    property Endpreis: Double read fEndpreis write fEndpreis;
    property FaktuDat: string read GetFaktuDat write fFaktuDat;
    property Konto: Integer read fKonto write fKonto;
    property Kost1: Integer read fKost1 write fKost1;
    property Kost2: Integer read fKost2 write fKost2;
    property Kost3: Integer read fKost3 write fKost3;
    property Kost4: Integer read fKost4 write fKost4;
    property Kost5: Integer read fKost5 write fKost5;
    property KostBetrag1: Real read fKostBetrag1 write fKostBetrag1;
    property KostBetrag2: Real read fKostBetrag2 write fKostBetrag2;
    property KostBetrag3: Real read fKostBetrag3 write fKostBetrag3;
    property KostBetrag4: Real read fKostBetrag4 write fKostBetrag4;
    property KostBetrag5: Real read fKostBetrag5 write fKostBetrag5;
    property KundeNr: Integer read fKundeNr write fKundeNr;
    property PaketNr: Integer read fPaketNr write fPaketNr;
    property PA_Dat: string read GetPA_Dat write fPA_Dat;
    property PA_Status: string read fPA_Status write fPA_Status;
    property PB_Nr: string read fPB_Nr write fPB_Nr;
    property PB_Status: string read fPB_Status write fPB_Status;
    property PI_Nr: string read fPI_Nr write fPI_Nr;
    property Rabatt: Real read fRabatt write fRabatt;
    property PA_Nr: Integer read fPA_Nr write fPA_Nr;
    property VkPreis: Double read fVkPreis write fVkPreis;
    property KundeName: string read fKundeName write fKundeName;
    property CheckStatus: TWIP_Fehler read fCheckStatus write fCheckStatus;
    property CheckStatusText: string read GetCheckStatusText;
  end;


  TWIP_PruefeDBgegenCVS = class(TInterfacedObject)
  private
    fLadisProgressForm: TLadisProgressForm;
    type
      TProt = class
      public
        fDatum: TDatetime;
        fName: string;
        fDateiname: string;
      end;

      TProtList = class(TBasislist<TProt>)
      public
        type
          TSortDatumDesc = class(TComparer<TProt>)
        public
          function Compare(const aProt1, aProt2: TProt): Integer; override;
        end;

        procedure SortDatumDesc();
      end;
    var
      fCsvReader: TCsvReader;
      fWorkInProgressData: TWorkInProgressData;
      fAlleProtokolle: TProtlist;
      fProtokollDateiListe: TObjectDictionary<string,TStringlist>;
      function GetProtokollOrdner():string;
      procedure MakeProtList();
      function SuchePI_EintraegeInProtokoll(const aPI: string; aEintraege: TStringlist; var aDateiname: string):Boolean;
  public
    constructor Create(aWorkInProgressData: TWorkInProgressData);
    destructor Destroy; override;
    function Execute(const aDateinameCSV: string; aMessageWin: THandle = 0):Boolean;
    procedure DoFehler(const aText: string); virtual;
    property CsvReader: TCsvReader read fCsvReader write fCsvReader;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
    property ProtokollOrdner: string read GetProtokollOrdner;
    property LadisProgressForm: TLadisProgressForm read fLadisProgressForm;
  end;


implementation

uses Calls, Sonstig, uConvertDatum, uException, Math, Typen, JclStrings, System.IOUtils;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TWIPdata ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TWIPdata.CheckDatum(const aDatumText: string): string;
begin
  if(TConvertDatum.StaticDateStringToDate(aDatumText) = TConvertDatum.Static_GetLadisMinDateTime)
  then result := ''
  else result := aDatumText;
end;

function TWIPdata.GetCheckStatusText: string;
begin
  if(CheckStatus = wipNichtInDBgefunden)
  then result := 'Nicht in DB gefunden!'
  else result := '';
end;

function TWIPdata.GetFaktuDat: string;
begin
  Result := CheckDatum(fFaktuDat);
end;

function TWIPdata.GetPA_Dat: string;
begin
  Result := CheckDatum(fPA_Dat);
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TWIP_PruefeDBgegenCVS *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWIP_PruefeDBgegenCVS.Create(aWorkInProgressData: TWorkInProgressData );
begin
  fCsvReader := TCsvReader.Create(nil);
  fWorkInProgressData := aWorkInProgressData;
  fAlleProtokolle:= TProtList.Create;
  fProtokollDateiListe:= TObjectDictionary<string,TStringlist>.Create();
end;

destructor TWIP_PruefeDBgegenCVS.Destroy;
begin
  FreeAndNil(fProtokollDateiListe);
  FreeAndNil(fAlleProtokolle);
  FreeAndNil(fCsvReader);
end;

procedure TWIP_PruefeDBgegenCVS.DoFehler(const aText: string);
begin
  LadisMessage(aText);
end;

function TWIP_PruefeDBgegenCVS.Execute(const aDateinameCSV: string; aMessageWin: THandle = 0):Boolean;
var
  mUTF8_Text: TStringlist;
begin
  result := false;
  MakeProtList();

  if not fWorkInProgressData.cdsWIP.Active
  then fWorkInProgressData.cdsWIP.CreateDataSet;

//    if not FileExists(aDateinameCSV)
//    then begin
//      DoFehler('?', '?', Format('Konnte "%s" nicht finden!',[aDateinameCSV]));
//      Exit;
//    end;

  CsvReader.CommaSeparator := ';';
//  mUTF8_Text:= TStringlist.Create;
  try
//    mUTF8_Text.LoadFromFile(aDateinameCSV, TEncoding.UTF8);
    CsvReader.LoadFromFilename(aDateinameCSV);
//    CsvReader.LoadFromString(mUTF8_Text.Text);
  finally
//    mUTF8_Text.Free;
  end;

  // Speicher wird automatisch freigegeben
  TLadisProgressForm.StaticShowProgressSingleNoList('Prüfe CSV-Daten gegen DB-Daten'
                                                    ,CsvReader.Linescount
                                                    ,'Caption Top 1'
                                                    ,'Caption Bottom 1'
                                                    ,true // ShowButton
                                                    ,true // aAutoClose
                                                    ,false // aResizeable
                                                    ,true // aFreeOnClose
                                                    ,'Abbruch' // aButtonCaption'
                                                    ,nil // aLadisProgressOnCloseClick
                                                    // TLadisProgressAction
                                                    ,procedure(aLadisProgressForm: TLadisProgressForm)
                                                     var
                                                        mZeile: integer;
                                                        mPB_Nr,
                                                        mPI_Nr: string;
                                                        mProtPI_Eintraege: TStringlist;
                                                        mDateiname: string;
                                                        //-----------
                                                        procedure DoFehler(const aPI, aPB, aText: string);
                                                        begin
                                                          PostMessage(aMessageWin, cPruefeDBgegenCVS, Integer(PChar(aText)),0);
                                                          Application.ProcessMessages;
                                                        end;
                                                        //-----------
                                                        function GetIntVal(const aText: string):integer;
                                                        begin
                                                          TryStrToInt(aText,result);
                                                        end;
                                                        //-----------
                                                        function GetDatumVal(const aText: string):TDateTime;
                                                        begin
                                                          result := TConvertDatum.StaticCheckDateTimeString(aText);
                                                        end;
                                                        //-----------
                                                        function GetFloatVal(const aText: string):Double;
                                                        begin
                                                          result := Valr(aText);
                                                        end;
                                                        //-----------
                                                        procedure CheckFloatFeld(const aPI, aPB,aFeldCSV, aFeldDB: string; aValCSV: Double);
                                                        var
                                                          mValDB: Double;
                                                        begin
                                                          aValCSV := RoundTo(GetFloatVal(CsvReader.GetValue('Vk-Preis',mZeile)),2);
                                                          mValDB := RoundTo(fWorkInProgressData.qrWIP.FieldByName(aFeldDB).AsFloat,2);

                                                          if(aValCSV <> mValDB)
                                                          then DoFehler(aPI, aPB,
                                                                        Format('CSV--%s %s ungleich DB--%s %s!',[aFeldCSV,
                                                                                                                 FormatFloat('#####0.00', aValCSV),
                                                                                                                 aFeldDB,
                                                                                                                 FormatFloat('#####0.00', mValDB)]));
                                                        end;
                                                        //-----------
                                                        procedure CheckIntFeld(const aPI, aPB, aFeldCSV, aFeldDB: string; aValCSV: integer);
                                                        begin
                                                          aValCSV := GetIntVal(CsvReader.GetValue('Vk-Preis',mZeile));

                                                          if(aValCSV <> fWorkInProgressData.qrWIP.FieldByName(aFeldDB).AsInteger)
                                                          then DoFehler(aPI, aPB,
                                                                        Format('CSV--%s %d ungleich DB--%s %d!',[aFeldCSV,
                                                                                                                 aValCSV,
                                                                                                                 aFeldDB,
                                                                                                                 fWorkInProgressData.qrWIP.FieldByName(aFeldDB).AsInteger]));
                                                        end;
                                                        //-----------
                                                     begin
                                                        fLadisProgressForm := aLadisProgressForm;
                                                        mProtPI_Eintraege:= TStringlist.Create;
                                                        try
                                                          for mZeile := 1 to CsvReader.Linescount-1 do
                                                          begin
                                                            mPB_Nr := Trim(CsvReader.GetValue('PB-Nr',mZeile));
                                                            mPI_Nr := Trim(CsvReader.GetValue('PI-Nr',mZeile));
                                                            aLadisProgressForm.lbTopPanel1.Caption := Format('PI%s --- PB%s',[mPI_Nr,mPB_Nr]);
                                                            aLadisProgressForm.lbBottomPanel1.Caption := Format('%d/%d',[mZeile,CsvReader.Linescount]);
                                                            aLadisProgressForm.ProgressBar1.Position := aLadisProgressForm.ProgressBar1.Position + 1;
                                                            Application.ProcessMessages;

                                                            if aLadisProgressForm.Abbruch
                                                            then begin
                                                              aLadisProgressForm.InProgress := false;
                                                              exit;
                                                            end;

                                                            if(not fWorkInProgressData.LadeWIP_PB(mPB_Nr))
                                                            then begin
                                                      //                       StaticShowProgressSingleNoList(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction): TLadisProgressForm; static;
                                                          //    if(mWIPdata.PI_Nr <> fWorkInProgressData.qrWIP.FieldByName('PI').AsString)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                  mPB_Nr,
                                                          //                  Format('CSV--PI %s ungleich DB--PI %s!',[mWIPdata.PI_Nr,fWorkInProgressData.qrWIP.FieldByName('PI').AsString]));

                                                          //    if(mWIPdata.PA_Nr <> fWorkInProgressData.qrWIP.FieldByName('PA').AsInteger)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                  mPB_Nr,
                                                          //                  Format('CSV--PA %d ungleich DB--PA %d!',[mWIPdata.PA_Nr,fWorkInProgressData.qrWIP.FieldByName('PA').AsInteger]));

                                                          //    if(mWIPdata.PA_Dat <> fWorkInProgressData.qrWIP.FieldByName('PaDat').AsString)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                  mPB_Nr,
                                                          //                  Format('CSV--PA-Datum %s ungleich DB--PA-Datum %s!',[mWIPdata.PA_Dat,fWorkInProgressData.qrWIP.FieldByName('PaDat').AsString]));

                                                          //    if(mWIPdata.FaktuDat <> fWorkInProgressData.qrWIP.FieldByName('FaktuDatum').AsString)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                  mPB_Nr,
                                                          //                  Format('CSV--Faktu-Datum %s ungleich DB--Faktu-Datum %s!',[mWIPdata.FaktuDat,fWorkInProgressData.qrWIP.FieldByName('FaktuDatum').AsString]));

                                                          //    if(mWIPdata.KundeNr <> fWorkInProgressData.qrWIP.FieldByName('KundeNr').AsInteger)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                  mPB_Nr,
                                                          //                  Format('CSV--Kunde-Nr %d ungleich DB--Kunde-Nr. %d!',[mWIPdata.KundeNr,fWorkInProgressData.qrWIP.FieldByName('KundeNr').AsInteger]));

                                                          //    if(mWIPdata.KundeName <> fWorkInProgressData.qrWIP.FieldByName('KundeName').AsString)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                  mPB_Nr,
                                                          //                  Format('CSV--Kundename %s ungleich DB--Kundename %s!',[mWIPdata.KundeName,fWorkInProgressData.qrWIP.FieldByName('KundeName').AsString]));

                                                          //    if(mWIPdata.AnalyseNr <> fWorkInProgressData.qrWIP.FieldByName('AnalyseNr').AsInteger)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                  mPB_Nr,
                                                          //                  Format('CSV--Analyse-Nr. %d ungleich DB--AnalyseNr %d!',[mWIPdata.AnalyseNr,fWorkInProgressData.qrWIP.FieldByName('AnalyseNr').AsInteger]));

                                                          //    if(mWIPdata.AnalyseName <> fWorkInProgressData.qrWIP.FieldByName('AnalyseName').AsString)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                  mPB_Nr,
                                                          //                  Format('CSV--AnalyseName %s ungleich DB--AnalyseName %s!',[mWIPdata.AnalyseName,fWorkInProgressData.qrWIP.FieldByName('AnalyseName').AsString]));

                                                          //    CheckFloatFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'VK-Preis', 'VK_Preis',
                                                          //                   mWIPdata.VkPreis);

                                                          //    CheckFloatFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Rabatt', 'Rabatt', mWIPdata.Rabatt);

                                                          //    CheckFloatFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Endpreis', 'Endpreis',
                                                          //                   mWIPdata.Endpreis);

                                                          //    CheckIntFeld(mWIPdata.PI_Nr,
                                                          //                 mPB_Nr,
                                                          //                 'Konto', 'Konto',
                                                          //                 mWIPdata.Konto);

                                                          //    CheckIntFeld(mWIPdata.PI_Nr,
                                                          //                 mPB_Nr,
                                                          //                 'Kostenstelle-1', 'KoSt1',
                                                          //                 mWIPdata.Kost1);

                                                          //    CheckIntFeld(mWIPdata.PI_Nr,
                                                          //                 mPB_Nr,
                                                          //                 'Kostenstelle-2', 'KoSt2',
                                                          //                 mWIPdata.Kost2);

                                                          //    CheckIntFeld(mWIPdata.PI_Nr,
                                                          //                 mPB_Nr,
                                                          //                 'Kostenstelle-3', 'KoSt3',
                                                          //                 mWIPdata.Kost3);

                                                          //    CheckIntFeld(mWIPdata.PI_Nr,
                                                          //                 mPB_Nr,
                                                          //                 'Kostenstelle-4', 'KoSt4',
                                                          //                 mWIPdata.Kost4);

                                                          //    CheckIntFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Kostenstelle-5', 'KoSt5',
                                                          //                   mWIPdata.Kost5);

                                                          //    CheckFloatFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Kost-Betrag-1', 'KoSt1Betrag',
                                                          //                   mWIPdata.KostBetrag1);

                                                          //    CheckFloatFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Kost-Betrag-2', 'KoSt2Betrag',
                                                          //                   mWIPdata.KostBetrag2);

                                                          //    CheckFloatFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Kost-Betrag-3', 'KoSt3Betrag',
                                                          //                   mWIPdata.KostBetrag3);

                                                          //    CheckFloatFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Kost-Betrag-4', 'KoSt4Betrag',
                                                          //                   mWIPdata.KostBetrag4);

                                                          //    CheckFloatFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Kost-Betrag-5', 'KoSt5Betrag',
                                                          //                   mWIPdata.KostBetrag5);

                                                          //    CheckIntFeld(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   'Paket-Nr.', 'Paket',
                                                          //                   mWIPdata.PaketNr);

                                                          //    if(mWIPdata.PA_Status <> fWorkInProgressData.qrWIP.FieldByName('PA_StatusTxt').AsString)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   Format('CSV--PA-Status %s ungleich DB--PA-Status %s!',[mWIPdata.PA_Status,fWorkInProgressData.qrWIP.FieldByName('PA_StatusTxt').AsString]));

                                                          //    if(mWIPdata.PB_Status <> fWorkInProgressData.qrWIP.FieldByName('PB_StatusTxt').AsString)
                                                          //    then DoFehler(mWIPdata.PI_Nr,
                                                          //                   mPB_Nr,
                                                          //                   Format('CSV--PB-Status %s ungleich DB--PB-Status %s!',[mWIPdata.PA_Status,fWorkInProgressData.qrWIP.FieldByName('PB_StatusTxt').AsString]));

                                                              SuchePI_EintraegeInProtokoll('PI' + mPI_Nr, mProtPI_Eintraege, mDateiname);
                                                              WorkInProgressData.NewWIP_Entry( mPI_Nr,
                                                                                               mProtPI_Eintraege.Text,
                                                                                               mDateiname,
                                                                                               Trim(CsvReader.GetValue('Analysenart',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('Analyse',mZeile)),
                                                                                               GetFloatVal(CsvReader.GetValue('EndPreis',mZeile)),
                                                                                               TConvertDatum.StaticDateStringToDate(CsvReader.GetValue('FaktuDat',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('Konto',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('KoSt1',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('KoSt2',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('KoSt3',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('KoSt4',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('KoSt5',mZeile)),
                                                                                               GetFloatVal(CsvReader.GetValue('Betrag1',mZeile)),
                                                                                               GetFloatVal(CsvReader.GetValue('Betrag2',mZeile)),
                                                                                               GetFloatVal(CsvReader.GetValue('Betrag3',mZeile)),
                                                                                               GetFloatVal(CsvReader.GetValue('Betrag4',mZeile)),
                                                                                               GetFloatVal(CsvReader.GetValue('Betrag5',mZeile)),
                                                                                               CsvReader.GetValue('Kunde',mZeile),
                                                                                               GetIntVal(CsvReader.GetValue('KuNr',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('Paket',mZeile)),
                                                                                               GetIntVal(CsvReader.GetValue('PaNr',mZeile)),
                                                                                               CsvReader.GetValue('PB-Status',mZeile),
                                                                                               TConvertDatum.StaticDateStringToDate(CsvReader.GetValue('PaDat',mZeile)),
                                                                                               Trim(CsvReader.GetValue('PB-Nr',mZeile)),
                                                                                               CsvReader.GetValue('PA-Status',mZeile),
                                                                                               GetFloatVal(CsvReader.GetValue('Rabatt',mZeile)),
                                                                                               GetFloatVal(CsvReader.GetValue('Vk-Preis',mZeile)));
                                                            end;//if
                                                          end;//for
                                                        finally
                                                          mProtPI_Eintraege.Free;
                                                        end;

                                                     end // <<< TLadisProgressAction
                                                    );// <<< TLadisProgressForm.StaticShowProgressSingleNoList
  fWorkInProgressData.cdsWIP.First;
  result := true;
end;

procedure TWIP_PruefeDBgegenCVS.MakeProtList();
var
  mSuchRec : TSearchRec;
  mDateiHandle: THandle;
  mProt: TProt;
begin
  fAlleProtokolle.Clear;
  if DirectoryExists(ProtokollOrdner) then
  begin
    mDateiHandle := FindFirst(ProtokollOrdner + '*.prot', faAnyFile,mSuchRec);
    while (mDateiHandle = 0) do
    begin
      try
        mProt:= TProt.Create;
        mProt.fDatum := mSuchRec.CreationTime;
        mProt.fName := ProtokollOrdner + mSuchRec.Name;
        mProt.fDateiname := mSuchRec.Name;
        fAlleProtokolle.Add(mProt);
        fProtokollDateiListe.Add(ProtokollOrdner + mSuchRec.Name, TStringlist.Create);
      finally
        mDateiHandle := FindNext(mSuchRec);
      end;
    end; // while
  end;//if
  fAlleProtokolle.SortDatumDesc;
end;

function TWIP_PruefeDBgegenCVS.GetProtokollOrdner: string;
begin
  result := IncludeTrailingBackslash(NormDirVZ) + 'WIP-Protokolle\';
end;


function TWIP_PruefeDBgegenCVS.SuchePI_EintraegeInProtokoll(const aPI: string; aEintraege: TStringlist; var aDateiname: string):Boolean;
var
  mProtokoll: TStringlist;
  I, mListIndex: Integer;
  mKeys: TArray<string>;
begin
  result := false;
  aDateiname := 'In keiner Protokoll-Datei Einträge gefunden!';
//  mProtokoll:= TStringlist.Create;

  try
//    for mListIndex := 0 to fAlleProtokolle.Count-1 do
    mKeys := fProtokollDateiListe.Keys.ToArray();
    for mListIndex := 0 to Length(mKeys)-1 do
    begin
      fProtokollDateiListe.TryGetValue(mKeys[mListIndex],mProtokoll);

      if(mProtokoll.Count <= 0)
      then mProtokoll.LoadFromFile(mKeys[mListIndex]);

//      if not fProtokollDateiListe.ContainsKey(fAlleProtokolle[mListIndex].fDateiname)
//      then begin
//        mProtokoll:= TStringlist.Create;
//        mProtokoll.LoadFromFile(fAlleProtokolle[mListIndex].fName);
//        fProtokollDateiListe.Add(fAlleProtokolle[mListIndex].fDateiname,mProtokoll);
//      end
//      else fProtokollDateiListe.TryGetValue(fAlleProtokolle[mListIndex].fDateiname,mProtokoll);

      aEintraege.Clear;

      for I := 0 to mProtokoll.Count-1 do
      begin
        if (StrFind(aPI,mProtokoll[i]) > 0)
        then aEintraege.Add(mProtokoll[i]);
      end;//for

      if(aEintraege.Count > 0)then
      begin
//        aDateiname := TPath.GetFileName(fAlleProtokolle[mListIndex].fDateiname);
        aDateiname := fAlleProtokolle[mListIndex].fName;
        result := true;
        break;
      end;
    end;//for
  finally
//    mProtokoll.Free;
  end;
end;

procedure TWIP_PruefeDBgegenCVS.TProtList.SortDatumDesc;
var
  mSorter: TProtList.TSortDatumDesc;
begin
  mSorter:= TSortDatumDesc.Create;
  try
    Sort(mSorter);
  finally
    mSorter.Free;
  end;
end;


{ TWIP_PruefeDBgegenCVS.TProtlList.TSortDatum }

function TWIP_PruefeDBgegenCVS.TProtList.TSortDatumDesc.Compare(const aProt1, aProt2: TProt): Integer;
begin
  result := CompareValue(aProt2.fDatum, aProt1.fDatum);
end;

end.
