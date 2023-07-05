unit uVisioManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, dVisio,CsvReader;

type
  TVisioManager = class(TObject)
  private
    fVisioDB: TVisioDB;
    fVisioOrdner: string;
    fFehlerListe: TStringList;
    fVisioDateiDaten: TCsvReader;
  public
    constructor Create;
    destructor Destroy; override;
    procedure ImportVisio;
    class procedure StaticImportVisio; static;
    procedure DoFehler(const aFehler: string);
  end;


implementation


uses dKonfig;
{
************************************************************************************************************************************************************************************************************************************************** TVisioManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TVisioManager.Create;
begin
  inherited Create;
  fVisioDB := TVisioDB.Create(Application);
  fFehlerListe := TStringList.Create();
  fVisioDateiDaten := TCsvReader.Create(nil);
end;

destructor TVisioManager.Destroy;
begin
  FreeAndNil(fVisioDateiDaten);
  FreeAndNil(fFehlerListe);
  inherited Destroy;
end;

procedure TVisioManager.DoFehler(const aFehler: string);
begin
  fFehlerListe.Add(aFehler);
end;

procedure TVisioManager.ImportVisio;
var
  mVisioRec :TSearchRec;
  mNurDateiname : string;
  mDateiHandle : THandle;
  mVisioZeile: TStringList;
  I: Integer;
begin
  mVisioZeile := TStringList.Create();
  try
    fVisioOrdner := TKonfigData.StaticLadeVisioOrdner;
    // Prüfen ob, der Visio-Ordner exisitiert
    if not DirectoryExists(fVisioOrdner)
    then begin
      // Visio-Ordner exisitiert NICHT
      if (Trim(fVisioOrdner) = '')
      then DoFehler(ClassName +#13#10+'Visio-Ordner ist nicht gesetzt')
      else DoFehler(Format(ClassName +#13#10+ 'Visio-Ordner (%s) für Importdaten nicht gefunden',[fVisioOrdner]));
      exit;
    end;//if

    fVisioOrdner := IncludeTrailingPathDelimiter(fVisioOrdner);
    FillChar(mVisioRec,SizeOf(mVisioRec),0);
    mDateiHandle := FindFirst(fVisioOrdner + '*',faAnyFile, mVisioRec);
    while (mDateiHandle = 0)
    do begin
      try
        if (mVisioRec.Attr = faDirectory)
        then continue;
        // Datei aus Visio-Ordner gefunden

        fVisioDateiDaten.CommaSeparator := #9;
        fVisioDateiDaten.QuoteDelimiter := ' ';
        fVisioDateiDaten.LoadFromFilename(fVisioOrdner + mVisioRec.Name);
        for I := 1 to fVisioDateiDaten.Linescount-1
        do begin
//          if(fVisioDateiDaten.Count < 1)
//          then continue;
//          // Alle Zeilen ab dem Index 1 (Index 0 -> Spaltentitel) aus Visio-Datei durchgehen
//          for I := 1 to List.Count - 1
//          do begin
//            mVisioZeile.DelimtedText := fVisioDateiDaten[i];
////            fVisioDB.IU_VisioImport(
//          end;//for
        end;//for

      finally
        mDateiHandle  := FindNext(mVisioRec);
      end;
    end; //while
  finally
    mVisioZeile.Free;
  end;
end;

class procedure TVisioManager.StaticImportVisio;
var
  mVisioManager: TVisioManager;
begin
  mVisioManager := TVisioManager.Create();
  try
    mVisioManager.ImportVisio;
  finally
    mVisioManager.Free;
  end;
end;



end.
