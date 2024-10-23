program Tilkal;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  dDB,
  dTilkal in 'Tilkal\dTilkal.pas' {TilkatData: TDataModule};

var
  mTilkatData: TTilkatData;
begin
  DataDB := TDataDB.Create(nil);
  mTilkatData:= TTilkatData.Create(nil);
  try
    try
      mTilkatData.SendToTilkal();
      //mTilkatData.SendPDF();
      //mTilkatData.Post;
    except
      on E: Exception do
        Writeln(E.ClassName, ': ', E.Message);
    end;
  finally
    mTilkatData.Free;
    DataDB.Free;
  end;
end.
