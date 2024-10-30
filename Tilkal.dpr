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
  try
    DataDB := TDataDB.Create(nil);
    mTilkatData:= TTilkatData.Create(nil);
    try
      mTilkatData.SendToTilkal();
        //mTilkatData.SendPDF();
        //mTilkatData.Post;
    finally
      mTilkatData.Free;
      DataDB.Free;
    end;
  except
    on E:Exception
    do Writeln(E.ClassName, ': ', E.Message);
  end;
end.
