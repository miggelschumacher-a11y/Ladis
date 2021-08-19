unit TestuSaveProbe;
{

  Delphi DUnit-Testfall
  ----------------------
  Diese Unit enthält ein Skeleton einer Testfallklasse, das vom Experten für Testfälle erzeugt wurde.
  Ändern Sie den erzeugten Code so, dass er die Methoden korrekt einrichtet und aus der 
  getesteten Unit aufruft.

}

interface

uses
  TestFramework, Windows, uSaveProbe, uProbe, Forms, Dialogs, Controls, Typen, Classes,
  SysUtils, Graphics, Messages, uLfdNr, uTestNummernKreis;

type
  // Testmethoden für Klasse TSaveProbe

  TestTSaveProbe = class(TTestCase)
  strict private
    fTestNummernKreise : array[0..4] of TTestNummernKreis;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestSave;
    procedure TestSchluesselErzeugen;
  end;

implementation

uses
  uTestKonstanten, Sonstig, Calls, uStringlistEx, ActiveX;


procedure TestTSaveProbe.SetUp;
begin
end;

procedure TestTSaveProbe.TearDown;
begin
end;

procedure TestTSaveProbe.TestSave;
var
  ReturnValue: Integer;
  mProben: array of TProbe;
  mNeuProbe: TProbe;
  mLadisProbe : ProbenType;
  mKundenListe : TStringlistEx;
  mKundeProbenListe : TStringlistEx;
  mAnalysenListe : TStringlistEx;
  I: Integer;
  mLfdnr : TLfdnr;
  s : string;
  j: Integer;
begin
  mKundenListe := TStringlistEx.Create;
  try
    mLfdnr := TLfdnr.Create(uTestKonstanten.cConnString);
    mLfdnr.Free;
    for I := 0 to Length (fTestNummernKreise)-1 do
    begin
      mKundenListe.Clear;
      // Proben per Kunde erzeugen
      for j := 0 to 4 do
      begin
        // Speicherfreigabe erfolgt in Destructor bzw. in Clear von "mKundenListe"
        mKundeProbenListe := TStringlistEx.Create;
        // Speicherfreigabe erfolgt in Destructor bzw. in Clear von "mKundeProbenListe"
        mAnalysenListe := TStringlistEx.Create;

        mAnalysenListe.Add('11012340');
        mAnalysenListe.Add('11052190');
        mAnalysenListe.Add('13037830');
        // Analyse-Nummern an "mKundeProbenListe" hängen.
        mKundeProbenListe.AddObject('Analysen-Nummern',mAnalysenListe);
        mKundeProbenListe.Values['PIDat'] := Sonstig.StrI(Sonstig.DatumVali(FormatDateTime('dd.mm.yyyy',now )));
        mKundeProbenListe.Values['StrukturKey'] := '1.2.7';

        case I of
          0 : mKundenListe.AddObject('24985', mKundeProbenListe);
          1 : mKundenListe.AddObject('19108', mKundeProbenListe);
          2 : mKundenListe.AddObject('20617', mKundeProbenListe);
          3 : mKundenListe.AddObject('20687', mKundeProbenListe);
          else
            mKundenListe.AddObject('23979', mKundeProbenListe);
        end; //case
      end;//for

      // Thread - fTestNummernKreise initialisieren
    end;
    ReturnValue := 0;
    try

    { TODO :  Es werden nicht alle Threads abgearbeitet }
      fTestNummernKreise[0].ContinueWork;
      fTestNummernKreise[1].ContinueWork;
      fTestNummernKreise[2].ContinueWork;
      fTestNummernKreise[3].ContinueWork;
      fTestNummernKreise[4].ContinueWork;
      fTestNummernKreise[0].WaitFor;
      fTestNummernKreise[1].WaitFor;
      fTestNummernKreise[2].WaitFor;
      fTestNummernKreise[3].WaitFor;
      fTestNummernKreise[4].WaitFor;
    except
      on E : Exception do
      begin
        CheckTrue(false, E.Message);
        raise;
      end;
    end;
    CheckTrue(ReturnValue = 0);
  finally
    fTestNummernKreise[0].Free;
    fTestNummernKreise[1].Free;
    fTestNummernKreise[2].Free;
    fTestNummernKreise[3].Free;
    fTestNummernKreise[4].Free;
    mKundenListe.Free;
  end;
end;

procedure TestTSaveProbe.TestSchluesselErzeugen;
var
  aProben: array of TProbe;
begin
  // TODO: Methodenaufrufparameter einrichten
//  FSaveProbe.SchluesselErzeugen(aProben);
  // TODO: Methodenergebnisse prüfen
end;

initialization
  // Alle Testfälle beim Testprogramm registrieren
//  RegisterTest(TestTSaveProbe.Suite);

end.

