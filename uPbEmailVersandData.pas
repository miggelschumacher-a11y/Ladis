unit uPbEmailVersandData;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, Typen, uPbVersand,
  SyncObjs;

type
  TEmailStatus = ( emsNichtVersendet, emsVersendet, emsVerwerfen, emsVerworfen);
  TDoLockFn = reference to procedure;

  TPbEmailVersandData = class(TInterfacedObject)
  private
    fDateiAnhaenge: TStringList;
    fEmailAdressen: TStringList;
    fSubject: string;
    fLadisKunde: KundenType;
    fMessageText: string;
    fOrdner: string;
    fPbVersandListe: TPbVersandListe;
    fStatus: TEmailStatus;
    fStatusLock: TCriticalSection;
    function GetStatus: TEmailStatus;
    procedure SetStatus(Value: TEmailStatus);
  public
    constructor Create(aEmailAdressen, aDateiAnhaenge: TStringList; const aSubject: string; aLadisKunde: KundenType; const aOrdner: string; aPbVersandListe: TPbVersandListe);
    destructor Destroy; override;
    function Copy: TPbEmailVersandData;
    property DateiAnhaenge: TStringList read fDateiAnhaenge;
    property EmailAdressen: TStringList read fEmailAdressen;
    property MessageText: string read fMessageText write fMessageText;
    property Subject: string read fSubject;
    property Ordner: string read fOrdner;
    property PbVersandListe: TPbVersandListe read fPbVersandListe write fPbVersandListe;
    property Status: TEmailStatus read GetStatus write SetStatus;
  end;

  TPbEmailVersandDataListe = class(TList<TPbEmailVersandData>)
  end;


implementation



{
*********************************************************************************************************************************************************************************************************************************************** TPbEmailVersandData ************************************************************************************************************************************************************************************************************************************************
}
constructor TPbEmailVersandData.Create(aEmailAdressen, aDateiAnhaenge: TStringList; const aSubject: string; aLadisKunde: KundenType; const aOrdner: string; aPbVersandListe: TPbVersandListe);
begin
  inherited Create;
  fEmailAdressen := TStringList.Create();
  fEmailAdressen.AddStrings(aEmailAdressen);
  fDateiAnhaenge := TStringList.Create();
  fDateiAnhaenge.AddStrings(aDateiAnhaenge);
  fSubject := aSubject;
  fLadisKunde := aLadisKunde;
  fOrdner := aOrdner;
  fPbVersandListe := TPbVersandListe.Create;
  fPbVersandListe.AddRange(aPbVersandListe);
  fStatusLock := TCriticalSection.Create();
  Status := TEmailStatus.emsNichtVersendet;
end;

destructor TPbEmailVersandData.Destroy;
begin
  FreeAndNil(fStatusLock);
  FreeAndNil(fPbVersandListe);
  FreeAndNil(fDateiAnhaenge);
  FreeAndNil(fEmailAdressen);
  inherited Destroy;
end;

function TPbEmailVersandData.Copy: TPbEmailVersandData;
begin
  result := TPbEmailVersandData.Create(EmailAdressen,DateiAnhaenge,Subject,fLadisKunde, Ordner, fPbVersandListe);
end;

function TPbEmailVersandData.GetStatus: TEmailStatus;
begin
  fStatusLock.Acquire;
  try
    Result := fStatus;
  finally
    fStatusLock.Release;
  end;
end;

procedure TPbEmailVersandData.SetStatus(Value: TEmailStatus);
begin
  fStatusLock.Acquire;
  try
    fStatus := Value;
  finally
    fStatusLock.Release;
  end;
end;



end.
