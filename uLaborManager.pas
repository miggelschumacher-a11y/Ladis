unit uLaborManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  dLabor;

type
  TLaborManager = class(TPersistent)
  private
    fLaborDaten: TLaborDaten;
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    procedure DoOhneBefund;
  end;


implementation

uses
  Typen;

{
************************************************************************************************************************************************************************************************************************************************** TLaborManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TLaborManager.Create(const aConnectionString: string);
begin
  inherited Create;
  fLaborDaten := TLaborDaten.Create(Application);
  fLaborDaten.Connection.ConnectionString := aConnectionString;
end;

destructor TLaborManager.Destroy;
begin
  FreeAndNil(fLaborDaten);
  inherited Destroy;
end;

procedure TLaborManager.DoOhneBefund;
begin
  fLaborDaten.LadeOhneBefund;
  while not fLaborDaten.qrPruefInOut.Eof
  do begin
    try
      PostMessage(Application.MainForm.Handle,
                  cDoOhneBefund,
                  0,
                  0);
      //Prüfsatz sperren
      //Püfsatz-Daten eintragen
      //"Ohne Befund"-Kennzeichen zurücksetzen
    finally
      // Nächsten Datensatz holen
      fLaborDaten.qrPruefInOut.Next;
    end;
  end;//while
end;


end.
