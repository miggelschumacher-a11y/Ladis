unit uExportToExcel;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Excel_TLB, System.Win.ComObj, uPruefSatz, Typen, uParameterDB,  ActiveX,
  uStringlistEx, uKundeEx;

type
  IExportToExcel = interface(IInterface)
    procedure AddExcelExportZeile(aPruefsatz: TPruefsatz; aZeilenData: TObject);
    procedure DoFehler;
    function MakeExcel(const aConnectionString, aDateiname: string): string;
  end;

  {{
  Basis-Klasse für den Export nach Excel.
  }
  TExportToExcel = class(TInterfacedObject, IExportToExcel)
  protected
    fKundeEx: TKundeEx;
    fDateiname: string;
    fDatenListe: TStringList;
    fExcel: TExcelApplication;
    fExcelWorkbook: ExcelWorkbook;
    fExcelZeilen: TStringList;
    fFehlerListe: TStringList;
    fHeaderLines: Integer;
    fLCID: Integer;
    fParameterDB: TParameterDB;
    fWorksheet: _Worksheet;
    fKundeNr: Integer;
    procedure CloseExcel; virtual;
    function GetFirstEmptyRow: Integer; virtual; abstract;
    function MakeExcel02: string; virtual;
    {{
    Einen Dateinnamen für Excel erstellen.
    }
    procedure MakeFilename; virtual; abstract;
    {{
    Spalten-Titel erstellen
    }
    procedure MakeHeaderLine(aZeile: Integer = 1); virtual; abstract;
    {{
    Eine Excel-Zeile erstellen
    }
    procedure MakeRow(aZeile: Integer); virtual; abstract;
    procedure PrepExcelZeilen; virtual;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    procedure AddExcelExportZeile(aPruefsatz: TPruefsatz; aZeilenData: TObject); virtual; abstract;
    procedure DoFehler; virtual;
    {{
    Excel-Datei komplett erstellen.
    }
    function MakeExcel(const aConnectionString, aDateiname: string): string;
    class function StaticMakeExcel(aDateiname: string; const aConnectionString: string): string; static;
    class procedure StaticTestExcel(aInfo: TStringlistEx); static;
    property FehlerListe: TStringList read fFehlerListe;
  end;

implementation

uses
  System.Variants,Calls, Math,
  ShellAPI, // SHGetSpecialFolderLocation() und SHGetPathFromIDList()
  ShlObj; // CSIDL_-Konstanten;

{
************************************************************************************************************************************************************************************************************************************************** TExportToExcel **************************************************************************************************************************************************************************************************************************************************
}
constructor TExportToExcel.Create;
begin
  inherited Create;
  fFehlerListe := TStringList.Create;
  // Datenliste erzeugen
  fDatenListe := TStringList.Create;
  // Datenliste muss sortiert sein, damit...
  fDatenListe.Sorted := true;
  // ... sie keine doppelten Einträge akzeptiert.
  fDatenListe.Duplicates := TDuplicates.dupIgnore;
  fHeaderLines := 1;
  fExcelZeilen := TStringList.Create;
  fParameterDB := TParameterDB.Create();
  fKundeEx := TKundeEx.Create('');
end;

destructor TExportToExcel.Destroy;
var
  I: Integer;
  j: Integer;
begin
FreeAndNil(fKundeEx);
  fParameterDB.Free;

  for I := 0 to fDatenListe.Count - 1 do
  begin
    if Assigned(fDatenListe.Objects[I]) then
    begin
      if(fDatenListe.Objects[I] is TStringlist)then
      begin
        for j := 0 to TStringlist(fDatenListe.Objects[I]).Count-1 do
        begin
          if Assigned(TStringlist(fDatenListe.Objects[I]).Objects[j])
          then TStringlist(fDatenListe.Objects[I]).Objects[j].Free;
        end;
      end;

      fDatenListe.Objects[I].Free;
    end;
  end;

  fDatenListe.Free;

  for I := 0 to fExcelZeilen.Count - 1 do
  begin
    if Assigned(fExcelZeilen.Objects[I]) then
    begin
//      fExcelZeilen.Objects[I].Free;
    end;
  end;
  fExcelZeilen.Free;

  fFehlerListe.Free;
  inherited Destroy;
end;

procedure TExportToExcel.CloseExcel;
begin
  // Excel-Workbook speichern und schließen.
  fExcelWorkbook.Close(true, fDateiname, EmptyParam, fLCID);
  fExcel.Quit;
end;

procedure TExportToExcel.DoFehler;
begin
  if(FehlerListe.Count > 0)then
    LadisMessage(FehlerListe.Text);
end;

{{
Excel-Datei komplett erstellen.
}
function TExportToExcel.MakeExcel(const aConnectionString, aDateiname: string): string;
begin
  result := '';
  fDateiname := aDateiname;
  try
    if not Assigned(fExcel)
    then fExcel := TExcelApplication.Create(Application);
  except
    on E : Exception
    do begin
      LadisMessage('TExportToExcel.MakeExcel'+ #13#10 + E.Message);
      exit;
    end;
  end;

  fKundeEx := TKundeEx.Create(aConnectionString);
  try
    result := MakeExcel02();
    DoFehler();
  finally
    fKundeEx.Free;
  end;
end;

function TExportToExcel.MakeExcel02: string;
var
  mZeile: Integer;
  mDaten: TStringList;
  mNeu: Boolean;
  mErsteDatenZeile : Integer;
begin
  if (fDatenListe.Count = 0)
  then exit;

  mDaten := TStringList.Create;
  try
    mNeu := true;
    mErsteDatenZeile := 1;
    fLCID := LOCALE_USER_DEFAULT;
    // unterdrückt die Ausgabe von Hinweisen von Excel
    fExcel.DisplayAlerts[fLCID] := False;
    MakeFilename();
    // Versuche ein Workbook mit dem Dateinamen zu öffnen
    try
      fExcelWorkbook := fExcel.Workbooks.Open(fDateiname, EmptyParam, EmptyParam,
                                              EmptyParam, EmptyParam, EmptyParam,
                                              EmptyParam, EmptyParam, EmptyParam,
                                              EmptyParam, EmptyParam, EmptyParam,
                                              EmptyParam, EmptyParam, EmptyParam, fLCID);
      // Keine Exception -> Es gibt also schon ein Workbook mit dem Dateinamen.
      mNeu := false;
    except
      // Exception -> Es gibt also noch kein Workbook mit dem Dateinamen.
      // Neues Workbook erstellen.
      fExcelWorkbook := fExcel.Workbooks.Add(EmptyParam, fLCID);
    end;

    // Aktives Arbeitsblatt aus Excel
    fWorksheet := fExcel.ActiveSheet as _Worksheet;
    // Neue Datei?
    if mNeu
      // Es ist eine neue Datei.
      // Spalten-Überschriften erstellen
      // MakeHeaderLine ist abstrakt.
    then  MakeHeaderLine()
      // Es ist bereits eine Datei vorhanden.
      // Das heißt, die nächsten Daten-Zeilen werden unter die evt. bestehenden gesetzt.
      // GetFirstEmptyRow ist abstrakt.
    else mErsteDatenZeile := GetFirstEmptyRow();

    PrepExcelZeilen;

    // Alle Datenzeilen durchlaufen und erstellen.
    // MakeRow ist zwar abstrakt, doch hier wird davon ausgegangen,
    // dass eine überschriebene Methode von MakeRow mittels mZeile
    // auf die Elemente von fDatenListe zugreift.
    // Beispiel: fDatenListe.Objects[mZeile]
    // mZeile wird mit mErsteDatenZeile-1 initialisert, aber da mErsteDatenZeile nicht zwingend
    // mit 0 beginnt, muss in der überschriebenen Methode MakeRow der Index für Object
    // aus fDatenListe berechnet werden.
    // Etwa so: fDatenListe.Objects[mZeile mod fDatenListe.Count]
    // mZeile muss mindestens 0 sein.

    for mZeile := Math.Max(mErsteDatenZeile - 1,0) to fExcelZeilen.Count + mErsteDatenZeile - 2
    do MakeRow(mZeile);

    CloseExcel;
  finally
    mDaten.Free;
  end;
end;

procedure TExportToExcel.PrepExcelZeilen;
begin
  fExcelZeilen.Clear;
  fExcelZeilen.Assign(fDatenListe);
end;

class function TExportToExcel.StaticMakeExcel(aDateiname: string; const aConnectionString: string): string;
var
  mExportToExcelData: TExportToExcel;
begin
  mExportToExcelData := TExportToExcel.Create();
  try
    result := mExportToExcelData.MakeExcel(aConnectionString,aDateiname);
  finally
    mExportToExcelData.Free;
  end;
end;

class procedure TExportToExcel.StaticTestExcel(aInfo: TStringlistEx);
var
  mExcel : TExcelApplication;
  mExcelWorkbook : ExcelWorkbook;
  mWorksheet : _Worksheet;
  mLCID : integer;
  mDateiname : string;
  mPit : integer;
begin
  try
    mExcel := TExcelApplication.Create(Application);
    try
      mDateiname := GetUserDocumentFolder + '\ExcelTest_'+ FormatDateTime('dd-mm-yyy--hh-nn-ss-zzz', now)+ '.' + cExelExtension;

      mLCID := LOCALE_USER_DEFAULT;
      mExcel.DisplayAlerts[mLCID] := false;
      // Versuche ein Workbook mit dem Dateinamen zu öffnen
      try
        mExcelWorkbook := mExcel.Workbooks.Open(mDateiname, EmptyParam, EmptyParam,
                                                EmptyParam, EmptyParam, EmptyParam,
                                                EmptyParam, EmptyParam, EmptyParam,
                                                EmptyParam, EmptyParam, EmptyParam,
                                                EmptyParam, EmptyParam, EmptyParam, mLCID);
      except
        // Exception -> Es gibt also noch kein Workbook mit dem Dateinamen.
        // Neues Workbook erstellen.
        mExcelWorkbook := mExcel.Workbooks.Add(EmptyParam, mLCID);
      end;

      mWorksheet := mExcel.ActiveSheet as _Worksheet;
      mWorksheet.Cells.Item[1, 1].Value := 'Test-Datei aus Ladis';
      mWorksheet.Cells.Item[2, 1].Value := 'Excel-Version';
      mWorksheet.Cells.Item[2, 2].Value :=  mExcel.Version[0];
      mExcelWorkbook.Close(true, mDateiname, EmptyParam, mLCID);
      aInfo.Add('Ladis konnte auf Excel zugreifen.');
      aInfo.Add(mExcel.Name);
      aInfo.Add('Version: ' + mExcel.Version[0]);
      aInfo.Add('Eine Test-Datei wurde angelegt: ' + mDateiname);
    finally
      mExcel.Free;
    end;
  except
    on E: Exception do
      aInfo.Add('TExportToExcel.StaticTestExcelDatei: ' + E.Message);
  end; //try
end;

end.
