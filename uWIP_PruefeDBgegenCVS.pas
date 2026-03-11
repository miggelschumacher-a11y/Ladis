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
    fCsvReader: TCsvReader;
    fWorkInProgressData: TWorkInProgressData;
  public
    constructor Create(aWorkInProgressData: TWorkInProgressData);
    destructor Destroy; override;
    function Execute(const aDateinameCSV: string; aWIPdataList: TWIPdataList): Boolean;
    procedure DoFehler(const aText: string); virtual;
    property CsvReader: TCsvReader read fCsvReader write fCsvReader;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
  end;

implementation

uses Calls, Sonstig, uConvertDatum;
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
constructor TWIP_PruefeDBgegenCVS.Create(aWorkInProgressData: TWorkInProgressData);
begin
  fCsvReader := TCsvReader.Create(nil);
end;

destructor TWIP_PruefeDBgegenCVS.Destroy;
begin
  FreeAndNil(fCsvReader);
end;

procedure TWIP_PruefeDBgegenCVS.DoFehler(const aText: string);
begin
  LadisMessage(aText);
end;

function TWIP_PruefeDBgegenCVS.Execute(const aDateinameCSV: string; aWIPdataList: TWIPdataList): Boolean;
var
  mZeile: integer;
  mWIPdata: TWIPdata;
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
begin
  result := true;
  aWIPdataList.Clear;

  if not FileExists(aDateinameCSV)
  then begin
    DoFehler(Format('Konnte "%s" nicht finden!',[aDateinameCSV]));
    result := false;
    Exit;
  end;

  CsvReader.CommaSeparator := ';';
  CsvReader.LoadFromFilename(aDateinameCSV);

  for mZeile := 1 to CsvReader.Linescount-1 do
  begin
    mWIPdata:= TWIPdata.Create;
    mWIPdata.PI_Nr := CsvReader.GetValue('PI-Nr',mZeile);
    mWIPdata.PB_Nr := CsvReader.GetValue('PB-Nr',mZeile);
    mWIPdata.Pa_NR := GetIntVal(CsvReader.GetValue('PaNr',mZeile));
    mWIPdata.PA_Dat := CsvReader.GetValue('PaDat',mZeile);
    mWIPdata.FaktuDat := CsvReader.GetValue('FaktuDat',mZeile);
    mWIPdata.KundeNr := GetIntVal(CsvReader.GetValue('KuNr',mZeile));
    mWIPdata.KundeName := CsvReader.GetValue('Kunde',mZeile);
    mWIPdata.AnalyseNr := GetIntVal(CsvReader.GetValue('Analyse',mZeile));
    mWIPdata.AnalyseName := CsvReader.GetValue('Analysenart',mZeile);
    mWIPdata.VkPreis := GetFloatVal(CsvReader.GetValue('Vk-Preis',mZeile));
    mWIPdata.Rabatt := GetFloatVal(CsvReader.GetValue('Rabatt',mZeile));
    mWIPdata.Endpreis := GetFloatVal(CsvReader.GetValue('EndPreis',mZeile));
    mWIPdata.Konto := GetIntVal(CsvReader.GetValue('Konto',mZeile));
    mWIPdata.Kost1 := GetIntVal(CsvReader.GetValue('KoSt1',mZeile));
    mWIPdata.Kost2 := GetIntVal(CsvReader.GetValue('KoSt2',mZeile));
    mWIPdata.Kost3 := GetIntVal(CsvReader.GetValue('KoSt3',mZeile));
    mWIPdata.Kost4 := GetIntVal(CsvReader.GetValue('KoSt4',mZeile));
    mWIPdata.Kost5 := GetIntVal(CsvReader.GetValue('KoSt5',mZeile));
    mWIPdata.KostBetrag1 := GetFloatVal(CsvReader.GetValue('Betrag1',mZeile));
    mWIPdata.KostBetrag2 := GetFloatVal(CsvReader.GetValue('Betrag2',mZeile));
    mWIPdata.KostBetrag3 := GetFloatVal(CsvReader.GetValue('Betrag3',mZeile));
    mWIPdata.KostBetrag4 := GetFloatVal(CsvReader.GetValue('Betrag4',mZeile));
    mWIPdata.KostBetrag5 := GetFloatVal(CsvReader.GetValue('Betrag5',mZeile));
    mWIPdata.PaketNr := GetIntVal(CsvReader.GetValue('Paket',mZeile));
    mWIPdata.PA_Status := CsvReader.GetValue('PA-Status',mZeile);
    mWIPdata.PB_Status := CsvReader.GetValue('PB-Status',mZeile);
    aWIPdataList.Add(mWIPdata);
  end;//for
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

end.
