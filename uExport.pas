unit uExport;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uStringlistEx
  ,uExportParameter;

type
  TExportKategorie = (Kein,
                      EineDateiProPB,
                      AllePBinEineDatei
                      );
  const
    cExportKategorie: array[TExportKategorie] of string[25] = ('Kein', 'Eine Datei pro PB', 'Alle PB in eine Datei');

type
  IExport = interface(IInterface)
    {{
    Excel-Datei komplett erstellen.
    }
    procedure DoExport(aExportParameterList: TExportParameterList; const aDateiname: string = '');
    procedure CloseFile;
    procedure DoFehler;
    procedure PrepExport;
    function GetFehlerListe: TStringList; stdcall;
    function GetExportKategorie: TExportKategorie; stdcall;
    procedure SetExportKategorie(Value: TExportKategorie); stdcall;
    property FehlerListe: TStringList read GetFehlerListe;
    property ExportKategorie: TExportKategorie read GetExportKategorie write SetExportKategorie;
  end;

  TExportDatei = class(TInterfacedObject, IExport)
  private
      fFehlerListe: TStringList;
      fExportKategorie: TExportKategorie;
    function GetFehlerListe: TStringList; stdcall;
  protected
      fDateiname: string;
      fDatenListe: TStringList;
      fHeaderLines: Integer;
      fKundeNr: Integer;
      fDatenZeilen: TStringListEx;
      fExportParameterList: TExportParameterList;
    class var
      fFileExtension: string;
    {{
    Erstellt aus der PI den Excel-Dateinamen.
    }
    function MakeFilename(const aDateiname: string): string; virtual; abstract;
    function GetFirstEmptyRow: Integer; virtual;
    function MakeFile: string; virtual; abstract;
    {{
    Spalten-Titel erstellen
    }
    procedure MakeHeaderLine(aZeile: Integer = 1); virtual; abstract;
    {{
    Eine Excel-Zeile erstellen
    }
    procedure MakeRow(aZeile: Integer); virtual; abstract;
    procedure PrepExport; virtual; abstract;
  public
    type
      TSpaltenTitel = ( SampleID,
                        ReportID,
                        ReportDate,
                        ReportNo,
                        PaNo,
                        ClientOrderNo,
                        AnalysisNo,
                        AnalysisDescripton,
                        AnalysisStart,
                        AnalysisEnd,
                        ParameterNo,
                        ParameterName,
                        ParameterDescripton,
                        ParameterValue,
                        ParameterUnits,
                        Method
                        );
    constructor Create;
    destructor Destroy; override;
    {{
    Excel-Datei komplett erstellen.
    }
    procedure DoExport(aExportParameterList: TExportParameterList; const aDateiname: string = ''); virtual;
    procedure CloseFile; virtual; abstract;
    procedure DoFehler; virtual;
    class procedure StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; const aDateiname: string = ''); virtual; abstract;
    class function GetFileExtension: string; static;
    function GetExportKategorie: TExportKategorie; stdcall;
    procedure SetExportKategorie(Value: TExportKategorie); stdcall;
    property FehlerListe: TStringList read GetFehlerListe;
    class property FileExtension: string read GetFileExtension;
    property ExportKategorie: TExportKategorie read GetExportKategorie write SetExportKategorie;
  end;

  TExportPB = class(TExportDatei)
  protected
    {{
    Erstellt aus der PI den Dateinamen.
    }
    function MakeFilename(const aDateiname: string): string; override;
  public
    class procedure StaticExportKatgorieToStringlist(aList, aValues: TStrings); static;
  end;


implementation

uses
  Math, Calls, uPB_XML, System.IOUtils;

{
*************************************************************************************************************************************************************************************************************************************************** TExportDatei ***************************************************************************************************************************************************************************************************************************************************
}
constructor TExportDatei.Create;
begin
  inherited Create;
  fDatenZeilen := TStringListEx.Create();
  fFehlerListe := TStringList.Create();
  fExportParameterList := TExportParameterList.Create();
end;

destructor TExportDatei.Destroy;
begin
  FreeAndNil(fExportParameterList);
  FreeAndNil(fFehlerListe);
  FreeAndNil(fDatenZeilen);
  inherited Destroy;
end;

{{
Excel-Datei komplett erstellen.
}
procedure TExportDatei.DoExport(aExportParameterList: TExportParameterList; const aDateiname: string = '');
var
  I: Integer;
  mKundeNr: integer;
begin
  if(aExportParameterList.Count <= 0)
  then exit;

  fExportParameterList.clear;

  for I := 0 to aExportParameterList.Count-1
  do fExportParameterList.Add(aExportParameterList[i]);

  { TODO : TryStrToInt(fExportParameterList.First.KundeNr, fKundeNr); }
//  TryStrToInt(fExportParameterList.First.KundeNr, fKundeNr);
  fDateiname := MakeFilename(aDateiname);
  MakeFile();
  DoFehler();
end;

procedure TExportDatei.DoFehler;
begin
  if(FehlerListe.Count > 0)
  then LadisMessage(FehlerListe.Text);
end;

function TExportDatei.GetExportKategorie: TExportKategorie;
begin
  result := fExportKategorie;
end;

function TExportDatei.GetFehlerListe: TStringList;
begin
  result := fFehlerListe;
end;

class function TExportDatei.GetFileExtension: string;
begin
  result := fFileExtension;
end;

function TExportDatei.GetFirstEmptyRow: Integer;
begin
  result := 1;
end;

procedure TExportDatei.SetExportKategorie(Value: TExportKategorie);
begin
  fExportKategorie := Value;
end;

{
**************************************************************************************************************************************************************************************************************************************************** TExportPB *****************************************************************************************************************************************************************************************************************************************************
}
{{
Erstellt aus der PI den Dateinamen.
}
function TExportPB.MakeFilename(const aDateiname: string): string;
var
  mKundeVerzeichnis: string;
begin
  fDateiname := Trim(aDateiname);
  mKundeVerzeichnis := IncludeTrailingPathDelimiter(TPI_XML_Data.StaticKundeXmlOrdner(fKundeNr));

  if not ForceDirectories(mKundeVerzeichnis)
  then begin
    FehlerListe.Add('Fehler in TExportPB.MakeFilename');
    FehlerListe.Add(Format('Konnte Verzeichnis "%s" nicht erstellen!',[mKundeVerzeichnis]));
    Abort;
  end;

  if (Trim(fDateiname) =  '')
  then begin
    if(ExportKategorie = TExportKategorie.EineDateiProPB)
    then fDateiname := Format(mKundeVerzeichnis + '%s_PI%s_PB%s.' + FileExtension,
                                 [fExportParameterList.First.KundeNr,
                                  fExportParameterList.First.PI,
                                  fExportParameterList.First.PB])
    else fDateiname := Format(mKundeVerzeichnis + '%s_PI%s.' + FileExtension,
                                 [fExportParameterList.First.KundeNr,
                                  fExportParameterList.First.PI]);
  end
  else begin
    fDateiname := TPath.GetFileNameWithoutExtension(fDateiname);
    fDateiname := Format(mKundeVerzeichnis + '%s.' + FileExtension,[fDateiname]);
  end;//if

  result := fDateiname;
end;

class procedure TExportPB.StaticExportKatgorieToStringlist(aList, aValues: TStrings);
var
  I: TExportKategorie;
begin
  aList.Clear;
  aValues.Clear;

  for I := Low(TExportKategorie) to High(TExportKategorie)
  do begin
    aList.Add(cExportKategorie[i]);
    aValues.Add(IntToStr(Integer(i)));
  end;//for
end;



end.
