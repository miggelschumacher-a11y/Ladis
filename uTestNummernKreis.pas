unit uTestNummernKreis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads, uStringlistEx, uLfdnr, SyncObjs;

type
  TTestNummernKreis = class(TBasisThread)
  private
    fConnectionString: string;
    FLfdnr: TLfdnr;
    fResultNrListe: TStringlistEx;
    fLock: TCriticalSection;
    procedure DoTerminate(Sender: TObject);
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(const aConnectionString: string; aResultNrListe: TStringlistEx; aLock: TCriticalSection); reintroduce;
  end;


implementation

uses
  Typen,Sonstig, uTestKonstanten, ActiveX;

{
************************************************************************************************************************************************************************************************************************************************ TTestNummernKreis *************************************************************************************************************************************************************************************************************************************************
}
constructor TTestNummernKreis.Create(const aConnectionString: string; aResultNrListe: TStringlistEx; aLock: TCriticalSection);
begin
  inherited Create;
  FLfdnr := TLfdNr.Create(aConnectionString);
  fResultNrListe := aResultNrListe;
  fLock := aLock;
  fLock.Acquire;
  try
    fResultNrListe.Clear;
  finally
    fLock.Leave;
  end;
  OnTerminate := DoTerminate;
  FreeOnTerminate := false;
  fConnectionString := aConnectionString;
end;

procedure TTestNummernKreis.DoTerminate(Sender: TObject);
begin
  FLfdNr.Free;
end;

procedure TTestNummernKreis.ExecutePrim;
var
  mTmpResult : TStringlistEx;
begin
  mTmpResult := TStringlistEx.Create;
  CoInitialize(nil);
  try
    FLfdnr.HoleFreieLfdNrVonBis(TLfdNrTyp.PI,now + 1,mTmpResult,5);
    fLock.Acquire;
    try
      fResultNrListe.AddStrings(mTmpResult);
    finally
      fLock.Leave;
    end;
  finally
    mTmpResult.Free;
    // Thread anhalten.
    SuspendWork;
    CoUnInitialize();
    Terminate;
  end;
end;



end.
