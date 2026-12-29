unit uPDFCreator;

{ Erzeugt PDF-Dateien über die COM-Schnittstelle von PDFCreator (pdfforge),
  ohne dass das PDFCreator-Fenster zur Eingabe des Dateinamens erscheint.

  Ablauf: Warteschlange übernehmen -> drucken -> auf den Druckauftrag warten
          -> Auftrag unter dem vorgegebenen Namen als PDF speichern.

  Beispiel:

    PrintToPDF('C:\Belege\Rechnung_4711.pdf',
      procedure
      begin
        Printer.Title := 'Rechnung 4711';
        Printer.BeginDoc;
        Printer.Canvas.TextOut(200, 200, 'Hallo PDF');
        Printer.EndDoc;
      end);

  Hinweise:
  - Voraussetzung ist eine PDFCreator-Version mit registrierter
    COM-Schnittstelle (ProgID "PDFCreator.JobQueue").
  - PDFCreator darf beim Aufruf nicht bereits geöffnet sein.
  - Die Druckroutine muss genau EINEN Druckauftrag erzeugen.
  - Nur aus dem Hauptthread aufrufen (TPrinter ist nicht threadsicher).
    Während der Umwandlung ist die Oberfläche blockiert.
  - Der Druckerwechsel setzt die Druckeinstellungen zurück. Seitenausrichtung
    usw. deshalb INNERHALB der Druckroutine setzen.
  - Komponenten mit eigener Druckerauswahl (FastReport, QuickReport, ...):
    dort in der Druckroutine PDFCreator als Drucker wählen und den
    Druckdialog der Komponente abschalten.

  Ab Delphi XE2 (wegen der Unit-Namen wie Vcl.Printers). }

interface

uses
  System.SysUtils;

type
  EPDFCreator = class(Exception)
  end;

  TPDFCreator = class(TObject)
  private
    fPrinterName: string;
    fProfileGuid: string;
    fTitle: string;
    fAuthor: string;
    fOverwrite: Boolean;
    fJobTimeout: Integer;
    fConvertTimeout: Integer;
    procedure CheckTarget(const AFileName: string);
    procedure CheckNotRunning;
    procedure RunPrintProc(const APrintProc: TProc);
    procedure ConvertJob(const AJob: OleVariant; const AFileName: string);
    procedure Execute(const AFileName: string; const APrintProc: TProc);
  public
    constructor Create;
    class function IsAvailable: Boolean;
    class procedure StaticPrintToPDF(const aFileName: string; const aPrintProc, aAfterPrintProc: TProc; aOverwrite: Boolean = False); static;
    procedure Print(const AFileName: string; const APrintProc: TProc);
    property PrinterName: string read fPrinterName write fPrinterName;
    property ProfileGuid: string read fProfileGuid write fProfileGuid;
    property Title: string read fTitle write fTitle;
    property Author: string read fAuthor write fAuthor;
    property Overwrite: Boolean read fOverwrite write fOverwrite;
    property JobTimeout: Integer read fJobTimeout write fJobTimeout;
    property ConvertTimeout: Integer read fConvertTimeout write fConvertTimeout;
  end;


implementation

uses
  Winapi.Windows, Winapi.ActiveX, System.Classes, System.Variants,
  System.Math, System.Win.ComObj, Vcl.Printers;

const
  PROGID_QUEUE      = 'PDFCreator.JobQueue';
  PROGID_PDFCREATOR = 'PDFCreator.PDFCreatorObj';

{ Liefert False bei Null, Unassigned und bei einem leeren IDispatch }
function IsObject(const AValue: OleVariant): Boolean;
begin
  Result := (VarType(AValue) = varDispatch) and
    (TVarData(AValue).VDispatch <> nil);
end;

{ Für Einstellungen, die nur die Anzeige betreffen: Kennt die installierte
  PDFCreator-Version eine davon nicht, soll das PDF trotzdem entstehen. }
procedure TrySetProfileSetting(const AJob: OleVariant;
  const AName, AValue: string);
begin
  try
    AJob.SetProfileSetting(AName, AValue);
  except
    on EOleError do ;
  end;
end;

{ TPDFCreator }

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPDFCreator **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPDFCreator.Create;
begin
  inherited Create;
  FPrinterName := 'PDFCreator';
  FProfileGuid := 'DefaultGuid';
  FJobTimeout := 30;
  FConvertTimeout := 60;
end;

procedure TPDFCreator.CheckNotRunning;
var
  PDFCreatorObj: OleVariant;
begin
  PDFCreatorObj := CreateOleObject(PROGID_PDFCREATOR);
  if PDFCreatorObj.IsInstanceRunning then
    raise EPDFCreator.Create('PDFCreator ist bereits geöffnet. ' +
      'Bitte PDFCreator schließen und den Vorgang wiederholen.');
end;

procedure TPDFCreator.CheckTarget(const AFileName: string);
begin
  if not ForceDirectories(ExtractFilePath(AFileName)) then
    raise EPDFCreator.CreateFmt('Der Ordner "%s" kann nicht angelegt werden.',
      [ExtractFilePath(AFileName)]);

  if FileExists(AFileName) then
  begin
    if not FOverwrite then
      raise EPDFCreator.CreateFmt('Die Datei "%s" ist bereits vorhanden.',
        [AFileName]);
    try
      TFileStream.Create(AFileName, fmOpenReadWrite or fmShareExclusive).Free;
    except
      on E: EStreamError do
        raise EPDFCreator.CreateFmt('Die Datei "%s" kann nicht ersetzt ' +
          'werden. Ist sie noch in einem PDF-Programm geöffnet?', [AFileName]);
    end;
  end;
end;

procedure TPDFCreator.ConvertJob(const AJob: OleVariant; const AFileName: string);
var
  Info: OleVariant;
  StartTick: Cardinal;
begin
  AJob.SetProfileByGuid(FProfileGuid);

  // Änderungen gelten nur für diesen Auftrag. Bei 'PdfaGuid' bleibt das
  // PDF/A-Format des Profils erhalten; das Standardprofil könnte dagegen
  // auf ein anderes Format (z. B. JPEG) umgestellt worden sein.
  if SameText(FProfileGuid, 'DefaultGuid') then
    AJob.SetProfileSetting('OutputFormat', 'Pdf');
  TrySetProfileSetting(AJob, 'ShowProgress', 'false');
  TrySetProfileSetting(AJob, 'ShowQuickActions', 'false');
  TrySetProfileSetting(AJob, 'ShowAllNotifications', 'false');

  if (FTitle <> '') or (FAuthor <> '') then
  begin
    Info := AJob.PrintJobInfo;
    if FTitle <> '' then
      Info.PrintJobName := FTitle;
    if FAuthor <> '' then
      Info.PrintJobAuthor := FAuthor;
  end;

  // Ob PDFCreator eine vorhandene Datei überschreibt oder umbenennt, ist
  // nicht dokumentiert. Deshalb wird sie erst jetzt, direkt vor dem
  // Speichern, gelöscht (CheckTarget hat Overwrite schon geprüft).
  if FileExists(AFileName) then
    if not (FOverwrite and System.SysUtils.DeleteFile(AFileName)) then
      raise EPDFCreator.CreateFmt('Die Datei "%s" kann nicht ersetzt werden.',
        [AFileName]);

  AJob.ConvertTo(AFileName);

  // Ob ConvertTo erst nach der Umwandlung zurückkehrt, ist nicht
  // dokumentiert. Deshalb zur Sicherheit auf das Ende warten.
  StartTick := GetTickCount;
  while not AJob.IsFinished do
  begin
    if (GetTickCount - StartTick) div 1000 >= Cardinal(FConvertTimeout) then
      raise EPDFCreator.CreateFmt('PDFCreator hat die Umwandlung nicht ' +
        'innerhalb von %d Sekunden abgeschlossen.', [FConvertTimeout]);
    Sleep(50);
  end;

  if not AJob.IsSuccessful then
    raise EPDFCreator.CreateFmt('PDFCreator konnte "%s" nicht erzeugen.',
      [AFileName]);
  if not FileExists(AFileName) then
    raise EPDFCreator.CreateFmt('PDFCreator meldet Erfolg, aber die Datei ' +
      '"%s" ist nicht vorhanden. Bitte die Dateiendung und das Profil prüfen.',
      [AFileName]);
end;

procedure TPDFCreator.Execute(const AFileName: string; const APrintProc: TProc);
var
  Queue, Job: OleVariant;
  OldMask: TArithmeticExceptionMask;
begin
  // Die PDFCreator-Schnittstelle läuft über .NET. Delphi aktiviert
  // Gleitkomma-Exceptions, mit denen .NET-Code nicht rechnet.
  OldMask := GetExceptionMask;
  SetExceptionMask(exAllArithmeticExceptions);
  try
    CheckNotRunning;

    Queue := CreateOleObject(PROGID_QUEUE);
    Queue.Initialize;
    try
      // Sonst würde womöglich ein fremdes Dokument unter unserem
      // Dateinamen gespeichert. Fremde Aufträge werden nicht gelöscht.
      if Queue.Count > 0 then
        raise EPDFCreator.Create('In der Warteschlange von PDFCreator liegen ' +
          'noch andere Druckaufträge. Bitte zuerst in PDFCreator ' +
          'speichern oder löschen.');

      // Die Druckroutine läuft mit den normalen Delphi-Einstellungen
      SetExceptionMask(OldMask);
      try
        RunPrintProc(APrintProc);
      finally
        SetExceptionMask(exAllArithmeticExceptions);
      end;

      if not Queue.WaitForJob(FJobTimeout) then
        raise EPDFCreator.CreateFmt('Innerhalb von %d Sekunden ist kein ' +
          'Druckauftrag bei PDFCreator angekommen. Wurde wirklich auf ' +
          '"%s" gedruckt?', [FJobTimeout, FPrinterName]);

      Job := Queue.NextJob;
      if not IsObject(Job) then
        raise EPDFCreator.Create(
          'PDFCreator hat keinen Druckauftrag geliefert.');

      ConvertJob(Job, AFileName);
    finally
      Job := Unassigned;
      // Ohne ReleaseCom bleibt PDFCreator für andere Programme blockiert.
      // Ein Fehler hier soll die eigentliche Fehlermeldung nicht verdecken.
      try
        Queue.ReleaseCom;
      except
        on EOleError do ;
      end;
    end;
  finally
    SetExceptionMask(OldMask);
  end;
end;

class function TPDFCreator.IsAvailable: Boolean;
var
  ClassID: TCLSID;
begin
  Result := Succeeded(CLSIDFromProgID(PROGID_QUEUE, ClassID));
end;

procedure TPDFCreator.Print(const AFileName: string; const APrintProc: TProc);
var
  FullName: string;
  InitResult: HRESULT;
begin
  if not Assigned(APrintProc) then
    raise EPDFCreator.Create('Es wurde keine Druckroutine übergeben.');
  if Trim(AFileName) = '' then
    raise EPDFCreator.Create('Es wurde kein Dateiname angegeben.');

  FullName := ExpandFileName(AFileName);

  InitResult := CoInitialize(nil);
  // RPC_E_CHANGED_MODE: COM ist in diesem Thread schon anders initialisiert.
  // Es ist dann nutzbar, darf hier aber nicht wieder freigegeben werden.
  if Failed(InitResult) and (InitResult <> RPC_E_CHANGED_MODE) then
    OleCheck(InitResult);
  try
    if not IsAvailable then
      raise EPDFCreator.Create(
        'Die COM-Schnittstelle von PDFCreator ist nicht registriert. ' +
        'Bitte prüfen, ob PDFCreator installiert ist und die Edition ' +
        'die COM-Schnittstelle enthält.');
    CheckTarget(FullName);
    // Eigene Methode, damit alle COM-Referenzen (auch die vom Compiler
    // angelegten) vor CoUninitialize freigegeben sind.
    try
      Execute(FullName, APrintProc);
    except
      on E: EOleError do
        raise EPDFCreator.Create('Fehler beim Zugriff auf PDFCreator: ' +
          E.Message);
    end;
  finally
    if Succeeded(InitResult) then
      CoUninitialize;
  end;
end;

procedure TPDFCreator.RunPrintProc(const APrintProc: TProc);
var
  OldIndex, NewIndex: Integer;
begin
  NewIndex := Printer.Printers.IndexOf(FPrinterName);
  if NewIndex < 0 then
    raise EPDFCreator.CreateFmt('Der Drucker "%s" wurde nicht gefunden.',
      [FPrinterName]);

  OldIndex := Printer.PrinterIndex;
  Printer.PrinterIndex := NewIndex;
  try
    try
      APrintProc();
    except
      // Angefangenen Druck verwerfen, sonst lässt sich der vorherige
      // Drucker nicht wieder einstellen.
      if Printer.Printing then
        Printer.Abort;
      raise;
    end;
    if Printer.Printing then
    begin
      Printer.Abort;
      raise EPDFCreator.Create(
        'Die Druckroutine hat den Druck nicht mit EndDoc beendet.');
    end;
  finally
    Printer.PrinterIndex := OldIndex;
  end;
end;

class procedure TPDFCreator.StaticPrintToPDF(const aFileName: string; const aPrintProc, aAfterPrintProc: TProc; aOverwrite: Boolean = False);
var
  PDF: TPDFCreator;
begin
  PDF := TPDFCreator.Create;
  try
    PDF.Overwrite := AOverwrite;
    PDF.Print(AFileName, APrintProc);
  finally
    PDF.Free;
  end;

  if Assigned(aAfterPrintProc) then
    aAfterPrintProc;
end;

end.
