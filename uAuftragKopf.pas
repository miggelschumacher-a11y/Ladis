unit uAuftragKopf;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragPos, uLafaktu, Typen, Mvz;

type
  TAuftragKopf = class abstract(TInterfacedObject, IFakturBelegKopf)
  private
    fLadisFakturAuftragKopf: AuftragType;
    fAuftragPosList: TAuftragPosList;
    fFileStream: TFileStream;
    fDbID: Integer;
  protected
    fAuftragKopfMvz: TMVerz;
    fCommFileNr: Integer;
    function CreateFileStream(aJahr: Integer): TFileStream;
    procedure InitIndexDatei(aJahr: Integer; aBelegArt: Char);
  public
    constructor Create(aJahr : integer); reintroduce;
    destructor Destroy; override;
    function GetAnzRecords(aFileStream: TFileStream = nil): Integer;
    class function StaticGetAnzRecords(aFileStream: TFileStream): Integer; static;
    function LadisLoad(aSatzNr: Integer; aFileStream: TFileStream): Boolean;
    procedure LadisSave(aSatzNr: Integer; aFileStream: TFileStream = nil);
    procedure ClearLadisDaten;
    function GetNummer: Integer; stdcall;
    function GetLadisAuftrag: AuftragType; stdcall;
    procedure SetLadisAuftrag(Value: AuftragType); stdcall;
    function GetBelegTyp: AnsiChar; virtual; stdcall; abstract;
    function GetDbID: Integer; stdcall;
    procedure SetDbID(Value: Integer); stdcall;
    function LadisLoadBelegNr(aBelegNr, aJahr: Integer; aFileStream: TFileStream): Boolean; stdcall;
    property AuftragPosList: TAuftragPosList read fAuftragPosList write fAuftragPosList;
    property LadisAuftrag: AuftragType read GetLadisAuftrag write SetLadisAuftrag;
    property BelegTyp: AnsiChar read GetBelegTyp;
    property DbID: Integer read GetDbID write SetDbID;
  end;


implementation


uses NetzIO, DateUtils, uDatei, Sonstig;

{
*************************************************************************************************************************************************************************************************************************************************** TAuftragKopf ***************************************************************************************************************************************************************************************************************************************************
}
constructor TAuftragKopf.Create(aJahr : integer);
var
  mJahr : integer;
begin
  fAuftragPosList := TAuftragPosList.Create();
  mJahr := aJahr;
  fFileStream := CreateFileStream(mJahr);
  fAuftragKopfMvz := TLafaktu.StaticGetAuftragsKopfIndexDatei(mJahr);

//  InitIndexDatei(mJahr,BelegTyp);
end;

destructor TAuftragKopf.Destroy;
begin
  fAuftragKopfMvz.Free;
  FreeAndNil(fFileStream);
  FreeAndNil(fAuftragPosList);
  inherited Destroy;
end;

procedure TAuftragKopf.ClearLadisDaten;
begin
  Clear(fLadisFakturAuftragKopf,Sizeof(fLadisFakturAuftragKopf));
end;

function TAuftragKopf.CreateFileStream(aJahr: Integer): TFileStream;
begin
  result := TLafaktu.StaticGetRgKopfDatei(aJahr);
end;

function TAuftragKopf.GetAnzRecords(aFileStream: TFileStream = nil): Integer;
begin
  if not Assigned(aFileStream)
  then raise Exception.Create('TAuftragKopf.GetAnzRecords'+#13#10+'FileStream ist nicht gesetzt!');

  result := aFileStream.Size div Sizeof(AuftragType)
end;

function TAuftragKopf.GetDbID: Integer;
begin
  result := fDbID;
end;

function TAuftragKopf.GetLadisAuftrag: AuftragType;
begin
  result := fLadisFakturAuftragKopf;
end;

function TAuftragKopf.GetNummer: Integer;
begin
  result := fLadisFakturAuftragKopf.Nummer;
end;

procedure TAuftragKopf.InitIndexDatei(aJahr: Integer; aBelegArt: Char);
begin
end;

function TAuftragKopf.LadisLoad(aSatzNr: Integer; aFileStream: TFileStream): Boolean;
begin
  result := false;
  if not Assigned(aFileStream)
  then raise Exception.Create('TAuftragKopf.LadisLoad'+#13#10+'FileStream ist nicht gesetzt!');

  if(aSatzNr >= StaticGetAnzRecords(aFileStream))
  then exit;

  aFileStream.Position := aSatzNr * Sizeof(fLadisFakturAuftragKopf);
  aFileStream.Read(fLadisFakturAuftragKopf,Sizeof(fLadisFakturAuftragKopf));
  EntschluesselnBuf(fLadisFakturAuftragKopf,sizeOf(fLadisFakturAuftragKopf));
  result := (fLadisFakturAuftragKopf.Nummer > 0);
end;

function TAuftragKopf.LadisLoadBelegNr(aBelegNr, aJahr: Integer; aFileStream: TFileStream): Boolean;
var
  mMVerz : TMVerz;
  mSatzNr : integer;
begin
  mMVerz := TLafaktu.StaticGetAuftragsKopfIndexDatei(aJahr);
  try
    mSatzNr := mMVerz.ReadInt(aBelegNr);
    result := LadisLoad(mSatzNr,aFileStream);
  finally
    mMVerz.Free;
  end;
end;

procedure TAuftragKopf.LadisSave(aSatzNr: Integer; aFileStream: TFileStream = nil);
begin
end;

procedure TAuftragKopf.SetDbID(Value: Integer);
begin
  fDbID := Value;
end;

procedure TAuftragKopf.SetLadisAuftrag(Value: AuftragType);
begin
  fLadisFakturAuftragKopf := Value;
end;

class function TAuftragKopf.StaticGetAnzRecords(aFileStream: TFileStream): Integer;
begin
  result := aFileStream.Size div Sizeof(AuftragType)
end;



end.
