unit uTilkal;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  ITilkal = interface(IInterface)
  end;

  TTilkal = class(TObject)
  private
    fProbeData: TProbeData;
    fTilkatData: TTilkatData;
  public
    constructor Create;
    destructor Destroy; override;
    procedure SendToTilkal;
    property ProbeData: TProbeData read fProbeData;
    property TilkatData: TTilkatData read fTilkatData write fTilkatData;
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TTilkal ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTilkal.Create;
begin
  inherited Create;
  fProbeData := TProbeData.Create(nil);
  fTilkatData := TTilkatData.Create(nil);
end;

destructor TTilkal.Destroy;
begin
  FreeAndNil(fTilkatData);
  FreeAndNil(fProbeData);
  inherited Destroy;
end;

procedure TTilkal.SendToTilkal;
begin
   ProbeData.LadeHoneytraceForTilkal;

   ProbeData.qrHoneytrace.First;
   while not ProbeData.qrHoneytrace.Eof
   do begin
     TilkatData.SendPDF;
     ProbeData.qrHoneytrace.Next;
   end;//while
end;



end.
