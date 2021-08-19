unit TestdPerformanceInfo;
{

  Delphi DUnit-Testfall
  ----------------------
  Diese Unit enthält ein Skeleton einer Testfallklasse, das vom Experten für Testfälle erzeugt wurde.
  Ändern Sie den erzeugten Code so, dass er die Methoden korrekt einrichtet und aus der
  getesteten Unit aufruft.

}

interface

uses
  TestFramework, System.SysUtils, dPerformanceInfo, System.Classes, Data.Win.ADODB, uProbe,
  Data.DB, Typen;

type
  // Testmethoden für Klasse TPerformanceInfoData

  TestTPerformanceInfoData = class(TTestCase)
  strict private
    FPerformanceInfoData: TPerformanceInfoData;
    fProbe: TProbe;
  private
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
  end;

implementation

uses
  uTestKonstanten,Calls,Variants, Sonstig, uProbeConst;

procedure TestTPerformanceInfoData.SetUp;
begin

end;

procedure TestTPerformanceInfoData.TearDown;
begin

end;


initialization
  // Alle Testfälle beim Testprogramm registrieren
//  RegisterTest(TestTPerformanceInfoData.Suite);
end.

