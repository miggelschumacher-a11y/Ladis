unit TestuKundeDB;
{

  Delphi DUnit-Testfall
  ----------------------
  Diese Unit enthält ein Skeleton einer Testfallklasse, das vom Experten für Testfälle erzeugt wurde.
  Ändern Sie den erzeugten Code so, dass er die Methoden korrekt einrichtet und aus der 
  getesteten Unit aufruft.

}

interface

uses
  TestFramework, uKundeDB, Windows, Forms, Dialogs, Controls, Classes, SysUtils,
  Data.Win.ADODB, Graphics, Messages, Data.DB;

type
  // Testmethoden für Klasse TKundeDB

  TestTKundeDB = class(TTestCase)
  strict private
    FKundeDB: TKundeDB;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestLadeKunde;
    procedure TestLadeKunde1;
    procedure TestLadeKunde2;
  end;

implementation

uses
  uTestKonstanten;

procedure TestTKundeDB.SetUp;
begin
  FKundeDB := TKundeDB.Create(uTestKonstanten.cConnString);
end;

procedure TestTKundeDB.TearDown;
begin
  FKundeDB.Free;
  FKundeDB := nil;
end;

procedure TestTKundeDB.TestLadeKunde;
var
  mKundeNr: Integer;
  mOk : Boolean;
  mInfo : string;
begin
  mInfo := '';
  mOk := true;
  mKundeNr := 0;
  try
    FKundeDB.LadeKunde(mKundeNr);
  except
    on E : Exception do
    begin
      mOk := false;
      mInfo := E.Message;
    end;
  end;
  CheckTrue(mOk, mInfo);
end;

procedure TestTKundeDB.TestLadeKunde1;
var
  mKundeNr: Integer;
  mOk : Boolean;
  mInfo : string;
  mFirma: string;
begin
  mInfo := '';
  mOk := true;
  mKundeNr := 0;
  try
    FKundeDB.LadeKunde(mFirma);
  except
    on E : Exception do
    begin
      mOk := false;
      mInfo := E.Message;
    end;
  end;
  CheckTrue(mOk, mInfo);
end;

procedure TestTKundeDB.TestLadeKunde2;
var
  mOk : Boolean;
  mInfo : string;
begin
  mInfo := '';
  mOk := true;
  try
    FKundeDB.LadeKunde(TKundeOrderedBy.kobNummer);
  except
    on E : Exception do
    begin
      mOk := false;
      mInfo := E.Message;
    end;
  end;
  CheckTrue(mOk, mInfo);
end;

initialization
  // Alle Testfälle beim Testprogramm registrieren
  RegisterTest(TestTKundeDB.Suite);
end.

