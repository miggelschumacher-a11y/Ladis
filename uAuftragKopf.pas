unit uAuftragKopf;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragPos, uLafaktu, Typen, Mvz;

type
  TAuftragKopf = class abstract(TInterfacedObject, IFakturBelegKopf)
  private
    fAuftragPosList: TAuftragPosList;
    fFileStream: TFileStream;
    fDbID: Integer;
    fMsgWin: THandle;
    fLadisKopfFnData: TLafaktuKopfLoadData;
    fLadisKopfData: TLadisKopfData;
    fJahr: Integer;
    function GetJahr: Integer;
    procedure SetJahr(Value: Integer);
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
    function LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType): Boolean; overload;
    class function StaticLadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType; aJahr: Integer = 0): IFakturBelegKopf; overload; static;
    procedure LadisLoad(aJahr: Integer; aBelegTyp: TLafaktuBelegTyp; aBeforeLoadFn: TLadisBeforeLoadKopfFn; aLadisLoadFn: TLadisLoadKopfFn; aAbbruchFn: TLadisAbbruchKopfFn; aAfterLoadFn: TLadisAfterLoadKopfFn); overload;
    procedure LadisSave(aSatzNr: Integer; aFileStream: TFileStream = nil);
    function GetNummer: Integer; stdcall;
    function GetLadisAuftrag: AuftragType; stdcall;
    procedure SetLadisAuftrag(Value: AuftragType); stdcall;
    function GetBelegTyp: AnsiChar; virtual; stdcall;
    function GetDbID: Integer; stdcall;
    procedure SetDbID(Value: Integer); stdcall;
    function LadisLoadBelegNr(aBelegNr, aJahr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean; overload; stdcall;
    function LadisLoadBelegNr(aBelegNr: Integer; aBelegTyp: TLafaktuBelegTyp; var aLadisFakturAuftrag: AuftragType): Boolean; overload; stdcall;
    function CreateAuftragsKopf(aJahr: Integer): IFakturBelegKopf; virtual; abstract;
    property AuftragPosList: TAuftragPosList read fAuftragPosList write fAuftragPosList;
    property LadisAuftrag: AuftragType read GetLadisAuftrag write SetLadisAuftrag;
    property BelegTyp: AnsiChar read GetBelegTyp;
    property DbID: Integer read GetDbID write SetDbID;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property LadisKopfData: TLadisKopfData read fLadisKopfData write fLadisKopfData;
    property Jahr: Integer read GetJahr write SetJahr;
  end;


implementation


uses NetzIO, DateUtils, uDatei, Sonstig, uConvertDatum, Math, System.IOUtils;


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
  fLadisKopfFnData := TLafaktuKopfLoadData.Create();
  fLadisKopfData := TLadisKopfData.Create();
end;

destructor TAuftragKopf.Destroy;
begin
  FreeAndNil(fLadisKopfData);
  FreeAndNil(fLadisKopfFnData);
  fAuftragKopfMvz.Free;
  FreeAndNil(fFileStream);
  FreeAndNil(fAuftragPosList);
  inherited Destroy;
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

function TAuftragKopf.GetBelegTyp: AnsiChar;
begin
  result := fLadisKopfData.LadisFakturAuftragType.RechGut;
end;

function TAuftragKopf.GetDbID: Integer;
begin
  result := fDbID;
end;

function TAuftragKopf.GetJahr: Integer;
begin
  result := fJahr;
end;

function TAuftragKopf.GetLadisAuftrag: AuftragType;
begin
  result := self.LadisKopfData.LadisFakturAuftragType;
end;

function TAuftragKopf.GetNummer: Integer;
begin
  result := Abs(self.LadisKopfData.LadisFakturAuftragType.Nummer);
end;

procedure TAuftragKopf.InitIndexDatei(aJahr: Integer; aBelegArt: Char);
begin
end;

function TAuftragKopf.LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType): Boolean;
begin
  result := false;
  if not Assigned(aFileStream)
  then raise Exception.Create('TAuftragKopf.LadisLoad'+#13#10+'FileStream ist nicht gesetzt!');

  if(aSatzNr >= StaticGetAnzRecords(aFileStream))
  then exit;

  aFileStream.Position := aSatzNr * Sizeof(aLadisFakturAuftrag);
  aFileStream.Read(aLadisFakturAuftrag,Sizeof(aLadisFakturAuftrag));
  EntschluesselnBuf(aLadisFakturAuftrag,sizeOf(aLadisFakturAuftrag));
  LadisKopfData.LadisFakturAuftragType := aLadisFakturAuftrag;
  result := (Abs(aLadisFakturAuftrag.Nummer) > 0);
end;

procedure TAuftragKopf.LadisLoad(aJahr: Integer; aBelegTyp: TLafaktuBelegTyp; aBeforeLoadFn: TLadisBeforeLoadKopfFn; aLadisLoadFn: TLadisLoadKopfFn; aAbbruchFn: TLadisAbbruchKopfFn; aAfterLoadFn: TLadisAfterLoadKopfFn);
var
  mKopfSatzNr: Integer;
  mMVerz: TMVerz;
  mLadisKopfData: TLadisKopfData;
  mLadisFakturAuftrag: AuftragType;
begin
  fLadisKopfFnData.AnzahlRecords := 0;
  fLadisKopfFnData.Dateiname := '';
  fLadisKopfFnData.TouchedRecords := 0;
//  mMVerz := TLafaktu.StaticGetAuftragsKopfIndexDatei(aJahr);
    if aBelegTyp = TLafaktuBelegTyp.laRechnung
    then begin
      fLadisKopfFnData.LafaktuBelegTyp := TLafaktuBelegTyp.laRechnung;
      fFileStream := TLafaktu.StaticGetRgKopfDatei(aJahr);
    end
    else begin
      fLadisKopfFnData.LafaktuBelegTyp := TLafaktuBelegTyp.laGutschrift;
      fFileStream := TLafaktu.StaticGetGuKopfDatei(aJahr);
    end;//if

    if not Assigned(fFileStream)
    then exit;

    fLadisKopfFnData.AnzahlRecords := GetAnzRecords(fFileStream);
    fLadisKopfFnData.Dateiname := TPath.GetFileName(fFileStream.FileName);
    mKopfSatzNr := 0;

    if Assigned(aBeforeLoadFn)
    then aBeforeLoadFn(fLadisKopfFnData);

    while (mKopfSatzNr < fLadisKopfFnData.AnzahlRecords)
    do begin
      if Assigned(aAbbruchFn)
      and aAbbruchFn(fLadisKopfFnData)
      then exit;

      try
        if not LadisLoad(mKopfSatzNr, fFileStream, mLadisFakturAuftrag)
        or (mLadisFakturAuftrag.RechGut <> cLafaktuBelegTyp[aBelegTyp])
        then continue;

        mLadisKopfData := TLadisKopfData.Create;
        mLadisKopfData.LadisFakturAuftragType := mLadisFakturAuftrag;
        aLadisLoadFn(mLadisKopfData, fLadisKopfFnData);
      finally
        Inc(mKopfSatzNr);
      end;
    end;//while

    if Assigned(aAfterLoadFn)
    then aAfterLoadFn(fLadisKopfFnData);
end;

function TAuftragKopf.LadisLoadBelegNr(aBelegNr, aJahr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean;
var
  mMVerz : TMVerz;
  mSatzNr : integer;
begin
//  mMVerz := TLafaktu.StaticGetAuftragsKopfIndexDatei(aJahr);
//  try
//    mSatzNr := mMVerz.ReadInt(aBelegNr);
//    result := LadisLoad(mSatzNr,aFileStream);
//  finally
//    mMVerz.Free;
//  end;
end;

function TAuftragKopf.LadisLoadBelegNr(aBelegNr: Integer; aBelegTyp: TLafaktuBelegTyp; var aLadisFakturAuftrag: AuftragType): Boolean;
var
  mMVerz : TMVerz;
  mSatzNr : integer;
  mJahr: Integer;
  mAktuellesJahr: integer;
  mFileStream: TFileStream;
begin
  result := false;
  mAktuellesJahr := YearOf(now);
  for mJahr := mAktuellesJahr downto mAktuellesJahr - 10
  do begin
    if aBelegTyp = TLafaktuBelegTyp.laRechnung
    then mFileStream := TLafaktu.StaticGetRgKopfDatei(mJahr)
    else mFileStream := TLafaktu.StaticGetGuKopfDatei(mJahr);

    mMVerz := TLafaktu.StaticGetAuftragsKopfIndexDatei(mJahr);
    try
      mSatzNr := mMVerz.ReadInt(aBelegNr);
      if LadisLoad(mSatzNr,mFileStream,aLadisFakturAuftrag)
      then begin
        result := true;
        exit;
      end;
    finally
      mMVerz.Free;
    end;
  end;//for
end;

procedure TAuftragKopf.LadisSave(aSatzNr: Integer; aFileStream: TFileStream = nil);
begin
end;

procedure TAuftragKopf.SetDbID(Value: Integer);
begin
  fDbID := Value;
end;

procedure TAuftragKopf.SetJahr(Value: Integer);
begin
  fJahr := Value;
end;

procedure TAuftragKopf.SetLadisAuftrag(Value: AuftragType);
begin
  LadisKopfData.LadisFakturAuftragType := Value;
end;

class function TAuftragKopf.StaticGetAnzRecords(aFileStream: TFileStream): Integer;
begin
  result := aFileStream.Size div Sizeof(AuftragType)
end;

class function TAuftragKopf.StaticLadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType; aJahr: Integer = 0): IFakturBelegKopf;
var
  mAuftragKopf: TAuftragKopf;
begin
  mAuftragKopf := TAuftragKopf.Create(aJahr);
  if not mAuftragKopf.LadisLoad(aSatzNr,aFileStream,aLadisFakturAuftrag)
  then result := nil
  else result := mAuftragKopf;
end;




end.
