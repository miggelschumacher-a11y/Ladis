program Tilkal;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  dTilkal in 'Tilkal\dTilkal.pas' {TilkatData: TDataModule};

var
  mTilkatData: TTilkatData;
begin
  mTilkatData:= TTilkatData.Create(nil);
  try
    try
      mTilkatData.SendPDF();
      //mTilkatData.Post;
    except
      on E: Exception do
        Writeln(E.ClassName, ': ', E.Message);
    end;
  finally
    mTilkatData.Free;
  end;
end.
