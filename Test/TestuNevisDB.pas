unit TestuNevisDB;
{

  Delphi DUnit-Testfall
  ----------------------
  Diese Unit enthält ein Skeleton einer Testfallklasse, das vom Experten für Testfälle erzeugt wurde.
  Ändern Sie den erzeugten Code so, dass er die Methoden korrekt einrichtet und aus der 
  getesteten Unit aufruft.

}

interface

uses
  TestFramework, uNevisDB, Windows, Forms, Dialogs, Controls, Classes, SysUtils, CsvReader,
  Data.Win.ADODB, Graphics, Messages, Data.DB;

type
  // Testmethoden für Klasse TNevisDB

  TestTNevisDB = class(TTestCase)
  strict private
    FNevisDB: TNevisDB;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestLadePara;
    procedure TestLadePara1;
    procedure TestLadePara2;
    procedure TestLadePara3;
    procedure TestSavePara;
  end;

implementation

uses
  uTestKonstanten;

procedure TestTNevisDB.SetUp;
begin
  FNevisDB := TNevisDB.Create(uTestKonstanten.cConnString);
end;

procedure TestTNevisDB.TearDown;
begin
  FNevisDB.Free;
  FNevisDB := nil;
end;

procedure TestTNevisDB.TestLadePara;
var
  mKundeNr: Integer;
  mOk : Boolean;
  mInfo : string;
begin
  mInfo := '';
  mOk := true;
  mKundeNr := 0;
  try
    FNevisDB.LadePara(mKundeNr);
  except
    on E : Exception do
    begin
      mOk := false;
      mInfo := E.Message;
    end;
  end;
  CheckTrue(mOk, mInfo);
end;

procedure TestTNevisDB.TestLadePara1;
var
  mKundeNr: Integer;
  mOk : Boolean;
  mInfo : string;
begin
  mInfo := '';
  mOk := true;
  mKundeNr := 0;
  try
    FNevisDB.LadePara(mKundeNr);
  except
    on E : Exception do
    begin
      mOk := false;
      mInfo := E.Message;
    end;
  end;
  CheckTrue(mOk, mInfo);
end;

procedure TestTNevisDB.TestLadePara2;
var
  mKundeNr: Integer;
  mOk : Boolean;
  mInfo : string;
  mParameter: string;
begin
  mInfo := '';
  mParameter := '';
  mOk := true;
  mKundeNr := 0;
  try
    FNevisDB.LadePara(mKundeNr);
  except
    on E : Exception do
    begin
      mOk := false;
      mInfo := E.Message;
    end;
  end;
  CheckTrue(mOk, mInfo);
end;

procedure TestTNevisDB.TestLadePara3;
var
  mOk : Boolean;
  mInfo : string;
begin
  try
    mInfo := '';
    mOk := true;
    FNevisDB.LadePara(0);
  except
    on E : Exception do
    begin
      mOk := false;
      mInfo := E.Message;
    end;
  end;
  CheckTrue(mOk, mInfo);
end;


procedure TestTNevisDB.TestSavePara;
var
  mOk : Boolean;
  mInfo : string;
begin
  mOk := true;
  try
    FNevisDB.SaveParameter('Test',4711,0815);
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
//  RegisterTest(TestTNevisDB.Suite);
end.

