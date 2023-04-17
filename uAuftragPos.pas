unit uAuftragPos;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisList,
  Typen, uLafaktu;

type
  TAuftragPos = class(TInterfacedObject, IFakturBelegPos)
  private
    fDbID: Integer;
    fLadisAuftragPos: LafaktuAuftragPostenType;
    fPosIndex: Integer;
    fStatus: TLafaktuStatus;
    fUlfd: Integer;
  protected
    fFileStream: TFileStream;
    function CreateFileStream(aJahr, aKopfNummer: Integer; aLafaktuBelegTyp: TLafaktuBelegTyp): TFileStream;
  public
    constructor Create(aJahr, aKopfNummer: Integer; aLafaktuBelegTyp: TLafaktuBelegTyp);
    destructor Destroy; override;
    function LadisLoad(aSatzNr, aJahr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType): Boolean;
    function GetAnzRecords(aJahr: Integer = 0; aFileStream: TFileStream = nil): Integer;
    class function StaticGetAnzRecords(aJahr, aBelegnummer: Integer; aFileStream: TFileStream; aLafaktuBelegTyp: TLafaktuBelegTyp): Integer; static;
    procedure LadisSave;
    procedure ClearLadisDaten;
    function GetDbID: Integer; stdcall;
    procedure SetDbID(Value: Integer); stdcall;
    function GetLadisAuftragPos: LafaktuAuftragPostenType; stdcall;
    procedure SetLadisAuftragPos(Value: LafaktuAuftragPostenType); stdcall;
    function GetPosIndex: Integer; stdcall;
    procedure SetPosIndex(Value: Integer); stdcall;
    function GetStatus: TLafaktuStatus; stdcall;
    procedure SetStatus(Value: TLafaktuStatus); stdcall;
    function GetUlfd: Integer; stdcall;
    procedure SetUlfd(Value: Integer); stdcall;
    property DbID: Integer read GetDbID write SetDbID;
    property LadisAuftragPos: LafaktuAuftragPostenType read GetLadisAuftragPos write SetLadisAuftragPos;
    property PosIndex: Integer read GetPosIndex write SetPosIndex;
    property Status: TLafaktuStatus read GetStatus write SetStatus;
    property Ulfd: Integer read GetUlfd write SetUlfd;
  end;

  TAuftragPosList = class(TBasisList<TAuftragPos>)
  end;


implementation

uses NetzIO, DateUtils, Sonstig;

{
*************************************************************************************************************************************************************************************************************************************************** TAuftragPos ****************************************************************************************************************************************************************************************************************************************************
}
constructor TAuftragPos.Create(aJahr, aKopfNummer: Integer; aLafaktuBelegTyp: TLafaktuBelegTyp);
begin
  inherited Create;
  fFileStream := CreateFileStream(aJahr, aKopfNummer, aLafaktuBelegTyp);
end;

destructor TAuftragPos.Destroy;
begin
  if Assigned(fFileStream)
  then FreeAndNil(fFileStream);
  inherited Destroy;
end;

procedure TAuftragPos.ClearLadisDaten;
begin
  Clear(fLadisAuftragPos,Sizeof(AuftragPostenType));
end;

function TAuftragPos.CreateFileStream(aJahr, aKopfNummer: Integer; aLafaktuBelegTyp: TLafaktuBelegTyp): TFileStream;
begin
  if(aLafaktuBelegTyp = TLafaktuBelegTyp.laRechnung )
  then result := TLafaktu.StaticGetRgPosDatei(aJahr, aKopfNummer)
  else result := TLafaktu.StaticGetGuPosDatei(aJahr, aKopfNummer);
end;

function TAuftragPos.GetAnzRecords(aJahr: Integer = 0; aFileStream: TFileStream = nil): Integer;
begin
  if not Assigned(aFileStream)
  then raise Exception.Create('TAuftragPos.GetAnzRecords'+#13#10+'FileStream ist nicht gesetzt!');

  result := aFileStream.Size div Sizeof(AuftragPostenType);
end;

function TAuftragPos.GetDbID: Integer;
begin
  result := fDbID;
end;

function TAuftragPos.GetLadisAuftragPos: LafaktuAuftragPostenType;
begin
  result := fLadisAuftragPos;
end;

function TAuftragPos.GetPosIndex: Integer;
begin
  result := fPosIndex;
end;

function TAuftragPos.GetStatus: TLafaktuStatus;
begin
  result := fStatus;
end;

function TAuftragPos.GetUlfd: Integer;
begin
  result := fULfd;
end;

function TAuftragPos.LadisLoad(aSatzNr, aJahr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType): Boolean;
begin
  result := false;

  if not Assigned(aFileStream)
  then raise Exception.Create('TAuftragPos.LadisLoad'+#13#10+'FileStream ist nicht gesetzt!');

  if(aSatzNr >= GetAnzRecords(aJahr,aFileStream))
  then exit;

  aFileStream.Position := aSatzNr * Sizeof(LafaktuAuftragPostenType);
  aFileStream.Read(fLadisAuftragPos,Sizeof(LafaktuAuftragPostenType));
  result := true;
end;

procedure TAuftragPos.LadisSave;
begin
end;

procedure TAuftragPos.SetDbID(Value: Integer);
begin
  fDbID := Value;
end;

procedure TAuftragPos.SetLadisAuftragPos(Value: LafaktuAuftragPostenType);
begin
  fLadisAuftragPos := Value;
end;

procedure TAuftragPos.SetPosIndex(Value: Integer);
begin
  fPosIndex := Value;
end;

procedure TAuftragPos.SetStatus(Value: TLafaktuStatus);
begin
  fStatus := Value;
end;

procedure TAuftragPos.SetUlfd(Value: Integer);
begin
  fUlfd := Value;
end;

class function TAuftragPos.StaticGetAnzRecords(aJahr, aBelegnummer: Integer; aFileStream: TFileStream; aLafaktuBelegTyp: TLafaktuBelegTyp): Integer;
var
  mAuftragPos: TAuftragPos;
begin
  if not Assigned(aFileStream)
  then raise Exception.Create('TAuftragPos.GetAnzRecords'+#13#10+'FileStream ist nicht gesetzt!');

  mAuftragPos := TAuftragPos.Create(aJahr,aBelegnummer, aLafaktuBelegTyp);
  try
    result := mAuftragPos.GetAnzRecords(aJahr,aFileStream);
  finally
    mAuftragPos.Free;
  end;
end;




end.
