unit uExport;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPruefSatz, uStringlistEx;

type

  TExportDatei = class(TInterfacedObject)
  private
    fFehlerListe: TStringList;
  protected
    fDateiname: string;
    fDatenListe: TStringList;
    fHeaderLines: Integer;
    fKundeNr: Integer;
    fDatenZeilen: TStringListEx;
    {{
    Erstellt aus der PI den Excel-Dateinamen.
    Falls es schon eine Datei mit dem Namen gibt,
    wird der Name mit "_" und einer laufenden Nummer
    beginnend mit 1 erweitert.
    }
    procedure MakeFilename(const aDateiname: string); virtual; abstract;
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
  public
    constructor Create;
    destructor Destroy; override;
    procedure AddPruefsatzExportZeile(aPruefsatz: TPruefsatz; aZeilenData: TObject); virtual; abstract;
    {{
    Excel-Datei komplett erstellen.
    }
    procedure DoExport(const aDateiname: string = ''); virtual;
    procedure CloseFile; virtual; abstract;
    procedure DoFehler; virtual;
    procedure PrepExport; virtual; abstract;
    property FehlerListe: TStringList read fFehlerListe;
  end;


implementation

uses
  Math, Calls;

{
*************************************************************************************************************************************************************************************************************************************************** TExportDatei ***************************************************************************************************************************************************************************************************************************************************
}
constructor TExportDatei.Create;
begin
  inherited Create;
  fDatenZeilen := TStringListEx.Create();
  fFehlerListe := TStringList.Create();
end;

destructor TExportDatei.Destroy;
begin
  FreeAndNil(fFehlerListe);
  FreeAndNil(fDatenZeilen);
  inherited Destroy;
end;

{{
Excel-Datei komplett erstellen.
}
procedure TExportDatei.DoExport(const aDateiname: string = '');
begin
  MakeFilename(aDateiname);
  MakeFile();
  DoFehler();
end;

procedure TExportDatei.DoFehler;
begin
  if(FehlerListe.Count > 0)
  then LadisMessage(FehlerListe.Text);
end;

function TExportDatei.GetFirstEmptyRow: Integer;
begin
  result := 1;
end;



end.
