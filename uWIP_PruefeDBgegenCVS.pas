unit uWIP_PruefeDBgegenCVS;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, CsvReader, dWorkInProgress,
  System.Generics.Collections, Generics.Defaults,uBasisList;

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

  TWIPdataList = class(TBasisList<TWipData>)
  private
  public
    type
      TSortNichtInDB = class(TComparer<TWIPdata>)
      public
        function Compare(const aWIPdata1, aWIPdata2: TWIPdata): Integer; override;
      end;

      TSortPI = class(TComparer<TWIPdata>)
      public
        function Compare(const aWIPdata1, aWIPdata2: TWIPdata): Integer; override;
      end;

      TSortPIundPB = class(TComparer<TWIPdata>)
      public
        function Compare(const aWIPdata1, aWIPdata2: TWIPdata): Integer; override;
      end;

      TSortPA = class(TComparer<TWIPdata>)
      public
        function Compare(const aWIPdata1, aWIPdata2: TWIPdata): Integer; override;
      end;

    procedure SortPI;
    procedure SortPIundPB;
    function FindNichtInDB(aSuchliste: TWIPdataList):Boolean;
    function FindPI(const aPI:string; aSuchliste: TWIPdataList):Boolean;
    function FindPA(aPA: integer; aSuchliste: TWIPdataList):Boolean;
  end;

  TWIP_PruefeDBgegenCVS = class(TInterfacedObject)
  private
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
      function GetProtokollOrdner():string;
      procedure MakeProtList();
      function SuchePI_Eintraege(const aPI: string; aEintraege: TStringlist; var aDateiname: string):Boolean;
  public
    constructor Create(aWorkInProgressData: TWorkInProgressData);
    destructor Destroy; override;
    function Execute(const aDateinameCSV: string; aWIPdataList: TWIPdataList; aMessageWin: THandle = 0):Boolean;
    procedure DoFehler(const aText: string); virtual;
    property CsvReader: TCsvReader read fCsvReader write fCsvReader;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
    property ProtokollOrdner: string read GetProtokollOrdner;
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
end;

destructor TWIP_PruefeDBgegenCVS.Destroy;
begin
  FreeAndNil(fAlleProtokolle);
  FreeAndNil(fCsvReader);
end;

procedure TWIP_PruefeDBgegenCVS.DoFehler(const aText: string);
begin
  LadisMessage(aText);
end;

function TWIP_PruefeDBgegenCVS.Execute(const aDateinameCSV: string; aWIPdataList: TWIPdataList; aMessageWin: THandle = 0):Boolean;
var
  mZeile: integer;
  mWIPdata: TWIPdata;
  mPB_Nr: string;
  mProtPI_Eintraege: TStringlist;
  mListIndex: integer;
  I: Integer;
  mDateiname: string;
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
  procedure DoFehler(const aPI, aPB, aText: string);
  begin
    fWorkInProgressData.NewWIP_EntryFromProt(aPI, aText, '');
    PostMessage(aMessageWin, cPruefeDBgegenCVS, Integer(PChar(aText)),0);
    Application.ProcessMessages;
    // Nur Fehlerhafte in die Liste eintragen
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
  result := false;
  WorkInProgressData.cdsWIP_DB.DisableControls;
  WorkInProgressData.cdsWIP_DB.EmptyDataSet;
  aWIPdataList.Clear;
  mProtPI_Eintraege:= TStringlist.Create;
  try
    MakeProtList();

    if not fWorkInProgressData.cdsWIP_DB.Active
    then fWorkInProgressData.cdsWIP_DB.CreateDataSet;

    if not FileExists(aDateinameCSV)
    then begin
      DoFehler('?', '?', Format('Konnte "%s" nicht finden!',[aDateinameCSV]));
      Exit;
    end;

    CsvReader.CommaSeparator := ';';
    CsvReader.LoadFromFilename(aDateinameCSV);

    for mZeile := 1 to CsvReader.Linescount-1 do
    begin
      mPB_Nr := Trim(CsvReader.GetValue('PB-Nr',mZeile));

      if(not fWorkInProgressData.LadeWIP_PB(mPB_Nr))
      then begin
  //      if(aMessageWin > 0)
  //      then begin
  //        if (mPB_Nr = '' )
  //        then DoFehler(CsvReader.GetValue('PI-Nr',mZeile),
  //                      '?', // PB
  //                      Format('PI %s Analyse %s -> PB-Nr. ist nicht gesetzt!',
  //                             [CsvReader.GetValue('PI-Nr',mZeile),
  //                              CsvReader.GetValue('Analyse',mZeile)]))
  //        else DoFehler(CsvReader.GetValue('PI-Nr',mZeile),
  //                      mPB_Nr,
  //                      Format('Konnte PB %s nicht in DB finden!',[mPB_Nr]));
  //
  //      end;//if
  //
  //      continue;
  //    end;//if

        mWIPdata:= TWIPdata.Create;

        mWIPdata.PI_Nr := Trim(CsvReader.GetValue('PI-Nr',mZeile));
        if SuchePI_Eintraege('PI' + mWIPdata.PI_Nr, mProtPI_Eintraege, mDateiname) then
        begin
          for I := 0 to mProtPI_Eintraege.Count-1
          do WorkInProgressData.NewWIP_EntryFromProt(mWIPdata.PI_Nr, mProtPI_Eintraege[i], mDateiname);
        end;

    //    if(mWIPdata.PI_Nr <> fWorkInProgressData.qrWIP.FieldByName('PI').AsString)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                  mPB_Nr,
    //                  Format('CSV--PI %s ungleich DB--PI %s!',[mWIPdata.PI_Nr,fWorkInProgressData.qrWIP.FieldByName('PI').AsString]));

        // Keine Prüfung nötig, denn sonst wäre der DB-Satz nicht geladen worden
        mWIPdata.PB_Nr := CsvReader.GetValue('PB-Nr',mZeile);

        mWIPdata.Pa_NR := GetIntVal(CsvReader.GetValue('PaNr',mZeile));
    //    if(mWIPdata.PA_Nr <> fWorkInProgressData.qrWIP.FieldByName('PA').AsInteger)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                  mPB_Nr,
    //                  Format('CSV--PA %d ungleich DB--PA %d!',[mWIPdata.PA_Nr,fWorkInProgressData.qrWIP.FieldByName('PA').AsInteger]));

        mWIPdata.PA_Dat := CsvReader.GetValue('PaDat',mZeile);
    //    if(mWIPdata.PA_Dat <> fWorkInProgressData.qrWIP.FieldByName('PaDat').AsString)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                  mPB_Nr,
    //                  Format('CSV--PA-Datum %s ungleich DB--PA-Datum %s!',[mWIPdata.PA_Dat,fWorkInProgressData.qrWIP.FieldByName('PaDat').AsString]));

        mWIPdata.FaktuDat := CsvReader.GetValue('FaktuDat',mZeile);
    //    if(mWIPdata.FaktuDat <> fWorkInProgressData.qrWIP.FieldByName('FaktuDatum').AsString)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                  mPB_Nr,
    //                  Format('CSV--Faktu-Datum %s ungleich DB--Faktu-Datum %s!',[mWIPdata.FaktuDat,fWorkInProgressData.qrWIP.FieldByName('FaktuDatum').AsString]));

        mWIPdata.KundeNr := GetIntVal(CsvReader.GetValue('KuNr',mZeile));
    //    if(mWIPdata.KundeNr <> fWorkInProgressData.qrWIP.FieldByName('KundeNr').AsInteger)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                  mPB_Nr,
    //                  Format('CSV--Kunde-Nr %d ungleich DB--Kunde-Nr. %d!',[mWIPdata.KundeNr,fWorkInProgressData.qrWIP.FieldByName('KundeNr').AsInteger]));

        mWIPdata.KundeName := CsvReader.GetValue('Kunde',mZeile);
    //    if(mWIPdata.KundeName <> fWorkInProgressData.qrWIP.FieldByName('KundeName').AsString)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                  mPB_Nr,
    //                  Format('CSV--Kundename %s ungleich DB--Kundename %s!',[mWIPdata.KundeName,fWorkInProgressData.qrWIP.FieldByName('KundeName').AsString]));

        mWIPdata.AnalyseNr := GetIntVal(CsvReader.GetValue('Analyse',mZeile));
    //    if(mWIPdata.AnalyseNr <> fWorkInProgressData.qrWIP.FieldByName('AnalyseNr').AsInteger)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                  mPB_Nr,
    //                  Format('CSV--Analyse-Nr. %d ungleich DB--AnalyseNr %d!',[mWIPdata.AnalyseNr,fWorkInProgressData.qrWIP.FieldByName('AnalyseNr').AsInteger]));

        mWIPdata.AnalyseName := CsvReader.GetValue('Analysenart',mZeile);
    //    if(mWIPdata.AnalyseName <> fWorkInProgressData.qrWIP.FieldByName('AnalyseName').AsString)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                  mPB_Nr,
    //                  Format('CSV--AnalyseName %s ungleich DB--AnalyseName %s!',[mWIPdata.AnalyseName,fWorkInProgressData.qrWIP.FieldByName('AnalyseName').AsString]));

        mWIPdata.VkPreis := GetFloatVal(CsvReader.GetValue('Vk-Preis',mZeile));
    //    CheckFloatFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'VK-Preis', 'VK_Preis',
    //                   mWIPdata.VkPreis);

        mWIPdata.Rabatt := GetFloatVal(CsvReader.GetValue('Rabatt',mZeile));
    //    CheckFloatFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Rabatt', 'Rabatt', mWIPdata.Rabatt);

        mWIPdata.Endpreis := GetFloatVal(CsvReader.GetValue('EndPreis',mZeile));
    //    CheckFloatFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Endpreis', 'Endpreis',
    //                   mWIPdata.Endpreis);

        mWIPdata.Konto := GetIntVal(CsvReader.GetValue('Konto',mZeile));
    //    CheckIntFeld(mWIPdata.PI_Nr,
    //                 mPB_Nr,
    //                 'Konto', 'Konto',
    //                 mWIPdata.Konto);

        mWIPdata.Kost1 := GetIntVal(CsvReader.GetValue('KoSt1',mZeile));
    //    CheckIntFeld(mWIPdata.PI_Nr,
    //                 mPB_Nr,
    //                 'Kostenstelle-1', 'KoSt1',
    //                 mWIPdata.Kost1);

        mWIPdata.Kost2 := GetIntVal(CsvReader.GetValue('KoSt2',mZeile));
    //    CheckIntFeld(mWIPdata.PI_Nr,
    //                 mPB_Nr,
    //                 'Kostenstelle-2', 'KoSt2',
    //                 mWIPdata.Kost2);

        mWIPdata.Kost3 := GetIntVal(CsvReader.GetValue('KoSt3',mZeile));
    //    CheckIntFeld(mWIPdata.PI_Nr,
    //                 mPB_Nr,
    //                 'Kostenstelle-3', 'KoSt3',
    //                 mWIPdata.Kost3);

        mWIPdata.Kost4 := GetIntVal(CsvReader.GetValue('KoSt4',mZeile));
    //    CheckIntFeld(mWIPdata.PI_Nr,
    //                 mPB_Nr,
    //                 'Kostenstelle-4', 'KoSt4',
    //                 mWIPdata.Kost4);

        mWIPdata.Kost5 := GetIntVal(CsvReader.GetValue('KoSt5',mZeile));
    //    CheckIntFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Kostenstelle-5', 'KoSt5',
    //                   mWIPdata.Kost5);

        mWIPdata.KostBetrag1 := GetFloatVal(CsvReader.GetValue('Betrag1',mZeile));
    //    CheckFloatFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Kost-Betrag-1', 'KoSt1Betrag',
    //                   mWIPdata.KostBetrag1);

        mWIPdata.KostBetrag2 := GetFloatVal(CsvReader.GetValue('Betrag2',mZeile));
    //    CheckFloatFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Kost-Betrag-2', 'KoSt2Betrag',
    //                   mWIPdata.KostBetrag2);

        mWIPdata.KostBetrag3 := GetFloatVal(CsvReader.GetValue('Betrag3',mZeile));
    //    CheckFloatFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Kost-Betrag-3', 'KoSt3Betrag',
    //                   mWIPdata.KostBetrag3);

        mWIPdata.KostBetrag4 := GetFloatVal(CsvReader.GetValue('Betrag4',mZeile));
    //    CheckFloatFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Kost-Betrag-4', 'KoSt4Betrag',
    //                   mWIPdata.KostBetrag4);

        mWIPdata.KostBetrag5 := GetFloatVal(CsvReader.GetValue('Betrag5',mZeile));
    //    CheckFloatFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Kost-Betrag-5', 'KoSt5Betrag',
    //                   mWIPdata.KostBetrag5);

        mWIPdata.PaketNr := GetIntVal(CsvReader.GetValue('Paket',mZeile));
    //    CheckIntFeld(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   'Paket-Nr.', 'Paket',
    //                   mWIPdata.PaketNr);

        mWIPdata.PA_Status := CsvReader.GetValue('PA-Status',mZeile);
    //    if(mWIPdata.PA_Status <> fWorkInProgressData.qrWIP.FieldByName('PA_StatusTxt').AsString)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   Format('CSV--PA-Status %s ungleich DB--PA-Status %s!',[mWIPdata.PA_Status,fWorkInProgressData.qrWIP.FieldByName('PA_StatusTxt').AsString]));

        mWIPdata.PB_Status := CsvReader.GetValue('PB-Status',mZeile);
    //    if(mWIPdata.PB_Status <> fWorkInProgressData.qrWIP.FieldByName('PB_StatusTxt').AsString)
    //    then DoFehler(mWIPdata.PI_Nr,
    //                   mPB_Nr,
    //                   Format('CSV--PB-Status %s ungleich DB--PB-Status %s!',[mWIPdata.PA_Status,fWorkInProgressData.qrWIP.FieldByName('PB_StatusTxt').AsString]));

        aWIPdataList.Add(mWIPdata);
        PostMessage(aMessageWin, cPruefeDBgegenCVS, 0,0);
        Application.ProcessMessages;

        if (aWIPdataList.Count > 100)
        then break;
      end;//if
    end;//for
    fWorkInProgressData.cdsWIP_DB.First;
    WorkInProgressData.cdsWIP_DB.EnableControls;
    result := true;
  finally
    mProtPI_Eintraege.Free;
  end;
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


function TWIP_PruefeDBgegenCVS.SuchePI_Eintraege(const aPI: string; aEintraege: TStringlist; var aDateiname: string):Boolean;
var
  mProtokoll: TStringlist;
  I, mListIndex: Integer;
begin
  result := false;
  mProtokoll:= TStringlist.Create;
  try
    for mListIndex := 0 to fAlleProtokolle.Count-1 do
    begin
      mProtokoll.LoadFromFile(fAlleProtokolle[mListIndex].fName);
      aEintraege.Clear;

      for I := 0 to mProtokoll.Count-1 do
      begin
        if (StrFind(aPI,mProtokoll[i]) > 0)
        then aEintraege.Add(mProtokoll[i]);
      end;//for

      if(aEintraege.Count > 0)then
      begin
        aDateiname := TPath.GetFileName(fAlleProtokolle[mListIndex].fDateiname);
        result := true;
        break;
      end;
    end;//for
  finally
    mProtokoll.Free;
  end;
end;

{ TWIPdataList.TSortNichtInDB }

function TWIPdataList.TSortNichtInDB.Compare(const aWIPdata1, aWIPdata2: TWipData): Integer;
begin
  result := Integer(aWIPdata1.fCheckStatus) - Integer(aWIPdata2.fCheckStatus);
end;

{ TWIPdataList }

function TWIPdataList.FindNichtInDB(aSuchliste: TWIPdataList): Boolean;
var
  mSorter: TSortNichtInDB;
  mWIPdata: TWIPdata;
begin
  result := false;
  mWIPdata:= TWIPdata.Create;
  mSorter:= TSortNichtInDB.Create;
  try
    mWIPdata.fCheckStatus := wipNichtInDBgefunden;
    if Find(mWIPdata,
            aSuchliste,
            mSorter)
    then result := true;
  finally
    mSorter.Free;
    mWIPdata.Free;
  end;
end;


function TWIPdataList.FindPA(aPA: integer; aSuchliste: TWIPdataList): Boolean;
var
  mSorter: TSortPA;
  mWIPdata: TWIPdata;
begin
  result := false;
  mWIPdata:= TWIPdata.Create;
  mSorter:= TSortPA.Create;
  try
    mWIPdata.PA_Nr := aPA;
    if Find(mWIPdata,
            aSuchliste,
            mSorter)
    then result := true;
  finally
    mSorter.Free;
    mWIPdata.Free;
  end;
end;

function TWIPdataList.FindPI(const aPI:string; aSuchliste: TWIPdataList): Boolean;
var
  mSorter: TSortPI;
  mWIPdata: TWIPdata;
begin
  result := false;
  mWIPdata:= TWIPdata.Create;
  mSorter:= TSortPI.Create;
  try
    mWIPdata.PI_Nr := aPI;
    if Find(mWIPdata,
            aSuchliste,
            mSorter)
    then result := true;
  finally
    mSorter.Free;
    mWIPdata.Free;
  end;
end;

procedure TWIPdataList.SortPI;
var
  mSorter: TSortPI;
begin
  mSorter:= TSortPI.Create;
  try
    Sort(mSorter);
  finally
    mSorter.Free;
  end;
end;

procedure TWIPdataList.SortPIundPB;
var
  mSorter: TSortPIundPB;
begin
  mSorter:= TSortPIundPB.Create;
  try
    Sort(mSorter);
  finally
    mSorter.Free;
  end;
end;

{ TWIPdataList.TSortPI }

function TWIPdataList.TSortPI.Compare(const aWIPdata1, aWIPdata2: TWIPdata): Integer;
begin
  result := CompareStr(aWIPdata1.PI_Nr,aWIPdata2.PI_Nr);
end;

{ TWIPdataList.TSortPA }

function TWIPdataList.TSortPA.Compare(const aWIPdata1, aWIPdata2: TWIPdata): Integer;
begin
  result := aWIPdata1.PA_Nr - aWIPdata2.PA_Nr;
end;

{ TWIPdataList.TSortPIundPB }

function TWIPdataList.TSortPIundPB.Compare(const aWIPdata1, aWIPdata2: TWIPdata): Integer;
begin
  result := CompareStr(aWIPdata1.PI_Nr,aWIPdata2.PI_Nr);

  if(result = 0)
  then CompareStr(aWIPdata1.PB_Nr,aWIPdata2.PB_Nr);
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
