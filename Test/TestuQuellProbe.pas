unit TestuQuellProbe;
{

  Delphi DUnit-Testfall
  ----------------------
  Diese Unit enthält ein Skeleton einer Testfallklasse, das vom Experten für Testfälle erzeugt wurde.
  Ändern Sie den erzeugten Code so, dass er die Methoden korrekt einrichtet und aus der 
  getesteten Unit aufruft.

}

interface

uses
  TestFramework, Windows, Forms, Dialogs, Controls, Classes, SysUtils, uQuellProbe, Graphics,
  Messages;

type
  // Testmethoden für Klasse TQuellProbe

  TestTQuellProbe = class(TTestCase)
  strict private
    FQuellProbe: TQuellProbe;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure GetTag;
    procedure GetMonat;
    procedure GetJahr;
    procedure GetLfdNr;
  end;

implementation

procedure TestTQuellProbe.GetJahr;
begin
  CheckTrue(FQuellProbe.Jahr = 2020, 'Fehler bei Jahr in PI!');
end;

procedure TestTQuellProbe.GetLfdNr;
begin
  CheckTrue(FQuellProbe.LfdNr = 1234, 'Fehler bei Lfdnr in PI!');
end;

procedure TestTQuellProbe.GetMonat;
begin
  CheckTrue(FQuellProbe.Monat = 4, 'Fehler bei Monat in PI!');
end;

procedure TestTQuellProbe.GetTag;
begin
  CheckTrue(FQuellProbe.Tag = 10, 'Fehler bei Tag in PI!');
end;

procedure TestTQuellProbe.SetUp;
begin
  FQuellProbe := TQuellProbe.Create;
  FQuellProbe.PI := '2004101234';
end;

procedure TestTQuellProbe.TearDown;
begin
  FQuellProbe.Free;
  FQuellProbe := nil;
end;

initialization
  // Alle Testfälle beim Testprogramm registrieren
//   RegisterTest(TestTQuellProbe.Suite);
end.

