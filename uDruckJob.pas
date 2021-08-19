unit uDruckJob;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, SyncObjs, System.Generics.Defaults, Winspool;

type
  TDruckJob = class(TInterfacedObject)
  private
    fJob: TJobInfo1;
  public
    constructor Create(aJob: TJobInfo1);
    destructor Destroy; override;
    property Job: TJobInfo1 read fJob write fJob;
  end;

  TDruckJobListe = class(TList<TDruckJob>)
  public
    destructor Destroy; override;
  end;


implementation



{ TDruckLobListe }

{
************************************************************************************************************************************************************************************************************************************************** TDruckJobListe **************************************************************************************************************************************************************************************************************************************************
}
destructor TDruckJobListe.Destroy;
var
  I: Integer;
begin
//  for I := 0 to Count-1 do
//    Items[i].Free;

  inherited;
end;

{ TDruckJob }

{
**************************************************************************************************************************************************************************************************************************************************** TDruckJob *****************************************************************************************************************************************************************************************************************************************************
}
constructor TDruckJob.Create(aJob: TJobInfo1);
begin
  inherited Create;
  fJob := aJob;
end;

destructor TDruckJob.Destroy;
var
  i : integer;
begin
  i := 0;
  inherited;
end;

end.
