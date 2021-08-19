unit TestuLfdNr;
{

  Delphi DUnit-Testfall
  ----------------------
  Diese Unit enthält ein Skeleton einer Testfallklasse, das vom Experten für Testfälle erzeugt wurde.
  Ändern Sie den erzeugten Code so, dass er die Methoden korrekt einrichtet und aus der
  getesteten Unit aufruft.

}

interface

uses
  TestFramework, System.SysUtils, System.Classes, Typen, Data.Win.ADODB, Data.DB, uLfdNr,
  uStringlistEx, SyncObjs, uTestNummernKreis;

const cMaxTestTLfdnr = 4;

type
  // Testmethoden für Klasse TLfdnr

  TestTLfdnr = class(TTestCase)
  strict private
    fResultListen : array[0..cMaxTestTLfdnr] of TStringlistEx;
    fLockListe : array[0..cMaxTestTLfdnr] of TCriticalSection;
    fTestNummernKreisListe : array[0..cMaxTestTLfdnr] of TTestNummernKreis;
    fKomplettResult : TStringlistEx;
    fCompareResult : TStringlistEx;
  public
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestHoleFreieLfdNrVonBis;
  end;

implementation

uses
  uTestKonstanten, Sonstig;

procedure TestTLfdnr.SetUp;
var
  I: Integer;
begin
  fKomplettResult := TStringlistEx.Create;
  fCompareResult := TStringlistEx.Create;

  for I := 0 to Length(fTestNummernKreisListe)-1 do
  begin
    fResultListen[i] := TStringlistEx.Create;
    fLockListe[i] := TCriticalSection.Create;
    fTestNummernKreisListe[i] := TTestNummernKreis.Create(uTestKonstanten.cConnString,fResultListen[i],fLockListe[i]);
  end;
end;

procedure TestTLfdnr.TearDown;
var
  I: Integer;
begin
  for I := 0 to Length(fTestNummernKreisListe)-1 do
  begin
    fResultListen[i].Free;
    fTestNummernKreisListe[i].Free;
    fLockListe[i].Free;
  end;

  fCompareResult.Free;
  fKomplettResult.Free;
end;



procedure TestTLfdnr.TestHoleFreieLfdNrVonBis;
var
  i, mCmpIndex, mErsterWert, mAktuellerWert : integer;
  j: Integer;
  s:string;
begin
  fKomplettResult.Clear;
  fCompareResult.Clear;

  for i := 0 to Length(fTestNummernKreisListe)-1 do
  begin
    fTestNummernKreisListe[i].ContinueWork;
  end;

  fTestNummernKreisListe[0].WaitFor;
  fTestNummernKreisListe[1].WaitFor;
  fTestNummernKreisListe[2].WaitFor;
  fTestNummernKreisListe[3].WaitFor;
  fTestNummernKreisListe[4].WaitFor;

  for i := 0 to Length(fResultListen)-1 do
  begin
    fLockListe[i].Acquire;
    try
      fKomplettResult.AddStrings(fResultListen[i]);
      CheckTrue(fResultListen[i].Count = 5, fKomplettResult[i]);
    finally
      fLockListe[i].Leave;
    end;
  end;

  fCompareResult.AddStrings(fKomplettResult);
  for i := 0 to fKomplettResult.Count-1 do
  begin
    mCmpIndex := fCompareResult.IndexOf(fKomplettResult[i]);
    CheckTrue(mCmpIndex = i, IntToStr(i));
  end;

  for i := 0 to Length(fResultListen)-1 do
  begin
    s := fResultListen[i][0];
    mErsterWert := ValI(s);
    for j := 1 to fResultListen[i].Count-1 do
    begin
      mAktuellerWert := ValI(fResultListen[i][j]);
      CheckTrue(mAktuellerWert = mErsterWert + j , 'Liste ' + IntToStr(i) + #13#10 + fResultListen[i].Text );
    end;
  end;
end;


initialization
  // Alle Testfälle beim Testprogramm registrieren
//  RegisterTest(TestTLfdnr.Suite);
end.

