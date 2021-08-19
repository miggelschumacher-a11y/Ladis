unit TestuExportToExcelNevis;
{

  Delphi DUnit-Testfall
  ----------------------
  Diese Unit enthält ein Skeleton einer Testfallklasse, das vom Experten für Testfälle erzeugt wurde.
  Ändern Sie den erzeugten Code so, dass er die Methoden korrekt einrichtet und aus der 
  getesteten Unit aufruft.

}

interface

uses
  TestFramework, uExportToExcelNevis, System.Variants, uPruefsatz, SysUtils, Windows,
  Messages, Excel_TLB, Controls, Classes, uExportToExcel, uPruefsatzListe, uProbe, Forms,
  Typen, uCheckDateiParameter, uNevis, Dialogs, Graphics;

type
  // Testmethoden für Klasse TExportToExcelNevis

  TestTExportToExcelNevis = class(TTestCase)
  strict private
    FExportToExcelNevis: TExportToExcelNevis;
  public
  published
    procedure TestEvalExportToExcel;
  end;

implementation


procedure TestTExportToExcelNevis.TestEvalExportToExcel;
var
  aAuftragKundeNr: Integer;
  aMsgWin: THandle;
  aPruefsatzListe: TPruefsatzListe;
  aProbe: TProbe;
  aConnStr: string;
begin
  // TODO: Methodenaufrufparameter einrichten
  //  FExportToExcelNevis.EvalExportToExcel(aConnStr, aProbe, aPruefsatzListe, aMsgWin,
  //      aAuftragKundeNr);
  // TODO: Methodenergebnisse prüfen
end;


initialization
  // Alle Testfälle beim Testprogramm registrieren
  RegisterTest(TestTExportToExcelNevis.Suite);
end.

