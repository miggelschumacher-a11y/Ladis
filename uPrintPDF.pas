unit uPrintPDF;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Printers, PDFCreator_TLB,
  SyncObjs, VBA_TLB, Typen, uPruefsatz, uBasePrinter;

type
  TPrintPDF = class(TBasePrinter)
  private
    fAutoSaveOrdner: string;
    fOrgUseAutosave: Integer;
    fOrgUseAutosaveDirectory: Integer;
    fOrgRunProgramAfterSaving: Integer;
    fOrgAutosaveFormat: Integer;
    fOrgAutosaveDirectory: string;
    fisAutoPrint: Boolean;
    fPruefsatzListe: TPruefsatzListe;
    fMsgWin: THandle;
    function GetAutoPrintDirExists: Boolean;
    function GetAutoSaveOrdner: string;
    procedure SaveOrgSettings;
    procedure FuellePruefsatzListe(aPruefsatzListe: TPruefsatzListe);
    function GetIsPrinterlocked: Boolean;
  protected
    fPDFCreator: TclsPDFCreator;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    function DoAutoPrint(aPdfCreatorPrinter: TPrinter; const aAutoPrintOrdner, aAutosaveDatei: string; aPruefsatzListe: TPruefsatzListe; aMsgWin: THandle): Boolean; stdcall;
    procedure ShowSettings;
    procedure ResetToOrgSettings; stdcall;
    procedure DoNoAutoPrint(aPdfCreatorPrinter: TPrinter); stdcall;
    procedure SetAutoPrint(const aAutosaveDatei: string); stdcall;
    function GetisAutoPrint: Boolean; stdcall;
    procedure SetisAutoPrint(Value: Boolean); stdcall;
    property AutoPrintDirExists: Boolean read GetAutoPrintDirExists;
    property AutoSaveOrdner: string read GetAutoSaveOrdner write fAutoSaveOrdner;
    property isAutoPrint: Boolean read GetisAutoPrint write SetisAutoPrint;
    property IsPrinterlocked: Boolean read GetIsPrinterlocked;
  end;

var
  gPrintPDF : TPrintPDF;

implementation

uses
  System.IOUtils;

const
  cSettingsWaitTime = 250;
  cStartup = '/NoProcessingAtStartup';

{
**************************************************************************************************************************************************************************************************************************************************** TPrintPDF *****************************************************************************************************************************************************************************************************************************************************
}
constructor TPrintPDF.Create;
begin
 inherited Create();
  fPDFCreator := TclsPDFCreator.Create(nil);
  fPDFCreator.cStart(cStartup,true);
  fPDFCreator.cPrinterStop := false;
  fPDFCreator.AutoConnect := true;
  fPruefsatzListe := TPruefsatzListe.Create();
end;

destructor TPrintPDF.Destroy;
begin
  FreeAndNil(fPruefsatzListe);
  FreeAndNil(fPDFCreator);
  inherited Destroy;
end;

function TPrintPDF.DoAutoPrint(aPdfCreatorPrinter: TPrinter; const aAutoPrintOrdner, aAutosaveDatei: string; aPruefsatzListe: TPruefsatzListe; aMsgWin: THandle): Boolean;
const
  cWaitMSecs = 50;
var
  mCompleteFileName : string;
  mSumMSecs: integer;
  mFilename : string;
  I: Integer;
begin
  result := false;
  mSumMSecs := 0;
  if aPdfCreatorPrinter.Printing then begin
    try
      SetAutoPrint(aAutosaveDatei);
      try
        mCompleteFileName := IncludeTrailingPathDelimiter(fPDFCreator.cOption['AutosaveDirectory']) + fPDFCreator.cOption['AutosaveFilename'];
        DeleteFile(PChar(mCompleteFileName));
        aPdfCreatorPrinter.EndDoc;
        // Warten, bis PDF-Creator die Datei erzeugt hat.
        while (mSumMSecs < (1000 * 60 * 3))
        and not FileExists(mCompleteFileName) do begin
          Inc(mSumMSecs, cWaitMSecs);
          Sleep(cWaitMSecs);
        end;
        // Pruefen, ob die Datei erzeugt wurde.
        if not FileExists(mCompleteFileName) then
          // Datei wurde nicht erzeugt.
          raise Exception.CreateFmt('Datei "%s" wurde nicht erzeugt!', [mCompleteFileName]);

        // Datei wurde erzeugt
        // Benachrichtigung senden?
        if(fMsgWin > 0)  then
        begin
          // Benachrichtigung senden!
          mFilename := fPDFCreator.cOption['AutosaveFilename'];
          for I := 0 to fPruefsatzListe.Count-1 do
            SendMessage(fMsgWin, cOnPbPdfErzeugt, Integer(@fPruefsatzListe[i].LadisPruefsatz), Integer(PChar(mFilename)));
        end;

        result := true;
      finally
        ResetToOrgSettings;
      end;
    except
      on E: Exception do begin
        if aPdfCreatorPrinter.Printing then
          aPdfCreatorPrinter.Abort;
        raise Exception.Create('TPrintPDF.DoAutoPrint -> ' + E.Message);
      end;
    end;
  end;
end;

procedure TPrintPDF.DoNoAutoPrint(aPdfCreatorPrinter: TPrinter);
begin
  fPDFCreator.cStart(cStartup,true);
  fPDFCreator.cOption['UseAutosave'] := 0;
  fPDFCreator.cOption['UseAutosaveDirectory'] := 0;
  fPDFCreator.cOption['RunProgramAfterSaving'] := 0;
  // Etwas warten, damit PDFCreator die Einstellungen uebernehmen kann.
  Sleep(cSettingsWaitTime);
  aPdfCreatorPrinter.EndDoc;
end;

procedure TPrintPDF.FuellePruefsatzListe(aPruefsatzListe: TPruefsatzListe);
var
  I: Integer;
begin
  for I := 0 to aPruefsatzListe.Count-1 do
    fPruefsatzListe.Add(aPruefsatzListe.Items[i].Copy);
end;

function TPrintPDF.GetAutoPrintDirExists: Boolean;
begin
  result := DirectoryExists(fPDFCreator.cOption['AutosaveDirectory']);
end;

function TPrintPDF.GetAutoSaveOrdner: string;
begin
  Result := IncludeTrailingPathDelimiter(fAutoSaveOrdner);
end;

function TPrintPDF.GetisAutoPrint: Boolean;
begin
  result := fIsAutoPrint;
end;

function TPrintPDF.GetIsPrinterlocked: Boolean;
begin
  // MS 28.01.2021
  // PDF-Creator sollte immer nur einen Druck bearbeiten,
  // denn es wird eventuell von Job zu Job zwischen Auto-Druck und mit Druck mit Dialog umgeschaltet.
  // Falls das Umschalten erfolgt, wenn PDF-Creator noch nicht fertig ist, kann er abstuerzen.
  // Daher warten, bis alles fertig ist.
  // Der Job wird z.B. beim Druck mit Dialog erst geloescht, wenn das Dialog-Formular geschlossen wurde!
  result := (fPDFCreator.cCountOfPrintjobs > 0);
end;

procedure TPrintPDF.ResetToOrgSettings;
begin
  fPDFCreator.cStart(cStartup,true);
  fPDFCreator.cOption['UseAutosave'] := fOrgUseAutosave;
  fPDFCreator.cOption['UseAutosaveDirectory'] := fOrgUseAutosaveDirectory;
  fPDFCreator.cOption['RunProgramAfterSaving'] := fOrgRunProgramAfterSaving;
  fPDFCreator.cOption['AutosaveFormat'] := fOrgAutosaveFormat;
  fPDFCreator.cOption['AutosaveDirectory'] := fOrgAutosaveDirectory;
  Sleep(cSettingsWaitTime);
end;

procedure TPrintPDF.SaveOrgSettings;
begin
  fPDFCreator.cStart(cStartup,true);
  fOrgUseAutosave:= fPDFCreator.cOption['UseAutosave'];
  fOrgUseAutosaveDirectory:= fPDFCreator.cOption['UseAutosaveDirectory'];
  fOrgRunProgramAfterSaving:= fPDFCreator.cOption['RunProgramAfterSaving'];
  fOrgAutosaveFormat:= fPDFCreator.cOption['AutosaveFormat'];
  fOrgAutosaveDirectory := fPDFCreator.cOption['AutosaveDirectory'];
end;

procedure TPrintPDF.SetAutoPrint(const aAutosaveDatei: string);
var
  mExtension : string;
begin
  SaveOrgSettings;
  fPDFCreator.cOption['UseAutosave'] := 1;
  fPDFCreator.cOption['UseAutosaveDirectory'] := 1;
  fPDFCreator.cOption['RunProgramAfterSaving'] := 0;
  fPDFCreator.cOption['AutosaveFormat'] := 0;

  if (Trim(fAutosaveOrdner) <> '') then
    fPDFCreator.cOption['AutosaveDirectory'] := fAutosaveOrdner
  else
  begin
    if (Trim(fPDFCreator.cOption['AutosaveDirectory']) = '') then
      raise Exception.Create('"AutosaveDirectory" ist nicht gesetzt!');
  end;

  mExtension := TPath.GetExtension(aAutosaveDatei);

  if SameText(mExtension,'.pdf') then
    fPDFCreator.cOption['AutosaveFilename'] := aAutosaveDatei
  else
    fPDFCreator.cOption['AutosaveFilename'] := TPath.GetFileNameWithoutExtension(aAutosaveDatei) + '.pdf';

  Sleep(cSettingsWaitTime);
end;

procedure TPrintPDF.SetisAutoPrint(Value: Boolean);
begin
  fIsAutoPrint := Value;
end;

procedure TPrintPDF.ShowSettings;
begin
  fPDFCreator.cShowOptionsDialog(true);
end;


//initialization
//  gPrintPDF := TPrintPDF.Create;
//
//finalization
//  gPrintPDF.Free;

end.
