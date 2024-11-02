program Tilkal;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  dDB,
  dTilkal in 'Tilkal\dTilkal.pas' {TilkatData: TDataModule};

var
  mTilkalData: TTilkalData;
begin
  try
    DataDB := TDataDB.Create(nil);
    mTilkalData:= TTilkalData.Create(nil);
    try
      mTilkalData.SendToTilkal();
    finally
      mTilkalData.Free;
      DataDB.Free;
    end;
  except
    on E:Exception
    do Writeln(E.ClassName, ': ', E.Message);
  end;
end.
