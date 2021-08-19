program LadisTests;
{

  Delphi DUnit-Testprojekt
  -------------------------
  Dieses Projekt enthält das DUnit-Test-Framework und die GUI/Konsolen-Test-Runner.
  Fügen Sie den Bedingungen in den Projektoptionen "CONSOLE_TESTRUNNER" hinzu,
  um den Konsolen-Test-Runner zu verwenden.  Ansonsten wird standardmäßig der
  GUI-Test-Runner verwendet.

}

{$IFDEF CONSOLE_TESTRUNNER}
{$APPTYPE CONSOLE}
{$ENDIF}



uses
  {$ifdef DEBUG}
  FastMM4,
  {$endif}
  DUnitTestRunner,
  uTestAnalyse in 'uTestAnalyse.pas',
  uTestPruefsatz in 'uTestPruefsatz.pas',
  uTestProbe in 'uTestProbe.pas',
  TestuNevisDB in 'TestuNevisDB.pas',
  uNevisDB in '..\uNevisDB.pas',
  TestuKundeDB in 'TestuKundeDB.pas',
  uKundeDB in '..\uKundeDB.pas',
  uEvalDB in '..\uEvalDB.pas' {$R *.RES},
  TestuQuellProbe in 'TestuQuellProbe.pas',
  uQuellProbe in '..\uQuellProbe.pas',
  TestuLfdNr in 'TestuLfdNr.pas',
  uLfdNr in '..\uLfdNr.pas',
  TestuSaveProbe in 'TestuSaveProbe.pas',
  uSaveProbe in '..\uSaveProbe.pas',
  dPerformanceInfo in '..\dPerformanceInfo.pas',
  TestdPerformanceInfo in 'TestdPerformanceInfo.pas',
  uGlimsAktion in '..\uGlimsAktion.pas',
  uTestGlimsMesswert in 'uTestGlimsMesswert.pas',
  uProbe in '..\uProbe.pas',
  uPruefsatz in '..\uPruefsatz.pas',
  uAnalyse in '..\uAnalyse.pas',
  uTestKonstanten in 'uTestKonstanten.pas',
  uUnitTestHelper in 'uUnitTestHelper.pas',
  uPreisManager in '..\uPreisManager.pas',
  uTestPreisData in 'uTestPreisData.pas',
  uPreisData in '..\uPreisData.pas';

{$R *.RES}

begin
  DUnitTestRunner.RunRegisteredTests;

end.



