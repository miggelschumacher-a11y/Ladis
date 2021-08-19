unit uDruckPageListe;

interface

uses DruPage, System.Generics.Collections, SyncObjs;

type
  TDruckPagePrintListe = class(TObjectList<TDruckPage>)
  private
    fAmArbeiten: Boolean;
    fLock: TCriticalSection;
  public
    constructor Create; reintroduce;
    destructor destroy; override;
    procedure Add(aDruckPage: TDruckPage); reintroduce;
    function Find(aJobID: Integer): Boolean;
  end;

var
  gDruckPageListe : TDruckPagePrintListe;

implementation

{
*********************************************************************************************************************************************************************************************************************************************** TDruckPagePrintListe ***********************************************************************************************************************************************************************************************************************************************
}
constructor TDruckPagePrintListe.Create;
begin
  inherited Create;
  fLock := TCriticalSection.Create;
end;

destructor TDruckPagePrintListe.destroy;
begin
  fLock.Free;
  inherited destroy;
end;

procedure TDruckPagePrintListe.Add(aDruckPage: TDruckPage);
var
  mDruckPage : TDruckPage;
begin
  fLock.Enter;
  try
    inherited Add(aDruckPage);
  finally
    fLock.Release;
  end;

  if not fAmArbeiten then begin
    fAmArbeiten := true;
    try
      while (Count > 0) do begin
      { TODO : TDruckPagePrintListe.Add }
//        First.Ausdruck();
        fLock.Enter;
        try
          Remove(First);
        finally
          fLock.Release;
        end;
      end; //while
    finally
      fAmArbeiten := false;
    end;
  end;

end;

function TDruckPagePrintListe.Find(aJobID: Integer): Boolean;
var
  I: Integer;
begin
  result := false;

  if(aJobID = 0)then
    exit;

  fLock.Enter;
  try
    for I := 0 to Count-1 do begin
    { TODO : TDruckPagePrintListe.Find }
//      if (Items[i].JobID = aJobID) then begin
//        result := true;
//        exit;
//      end;//if
    end; //for
  finally
    fLock.Release;
  end;
end;

initialization
  gDruckPageListe := TDruckPagePrintListe.Create;

finalization
  gDruckPageListe.Free;

end.
