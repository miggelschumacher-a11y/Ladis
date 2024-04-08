unit uAuftragKopf;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragPos, uLafaktu, Typen, Mvz;

type
  TAuftragKopf = class abstract(TInterfacedObject, IFakturBelegKopf)
  private
    fAuftragPosList: TAuftragPosList;
    fDbID: Integer;
    fFileStream: TFileStream;
    fJahr: Integer;
    fLadisKopfData: TLadisKopfData;
    fLadisKopfFnData: TLafaktuKopfLoadData;
    fMsgWin: THandle;
    fPaListe: TIntegerList;
    function GetJahr: Integer;
    procedure SetJahr(Value: Integer);
    function GetPaListe: TIntegerList; stdcall;
    procedure SetPaListe(Value: TIntegerList); stdcall;
  protected
    fAuftragKopfMvz: TMVerz;
    fCommFileNr: Integer;
    function CreateFileStream(aJahr: Integer): TFileStream;
  public
    constructor Create(aJahr : integer); reintroduce;
    destructor Destroy; override;
    function CreateAuftragsKopf(aJahr: Integer): IFakturBelegKopf; virtual; abstract;
    function GetAnzRecords(aJahr: Integer = 0; aFileStream: TFileStream = nil): Integer;
    function GetBelegTyp: AnsiChar; virtual; stdcall;
    function GetDbID: Integer; stdcall;
    function GetLadisAuftrag: AuftragType; stdcall;
    function GetNummer: Integer; stdcall;
    function LadisLoad(aSatzNr, aJahr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType): Boolean; overload;
    procedure LadisLoad(aJahr: Integer; aBelegTyp: TLafaktuBelegTyp; aBeforeLoadFn: TLadisBeforeLoadKopfFn; aLadisLoadFn: TLadisLoadKopfFn; aAbbruchFn: TLadisAbbruchKopfFn; aAfterLoadFn: TLadisAfterLoadKopfFn); overload;
    function LadisLoadBelegNr(aBelegNr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean; overload; stdcall;
    function LadisLoadBelegNr(aBelegNr: Integer; aBelegTyp: TLafaktuBelegTyp; var aLadisFakturAuftrag: AuftragType): Boolean; overload; stdcall;
    procedure LadisSave(aSatzNr: Integer; aFileStream: TFileStream = nil);
    procedure SetDbID(Value: Integer); stdcall;
    procedure SetLadisAuftrag(Value: AuftragType); stdcall;
    class function StaticGetAnzRecords(aFileStream: TFileStream): Integer; static;
    class function StaticLadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType; aJahr: Integer = 0): IFakturBelegKopf; overload; static;
    property AuftragPosList: TAuftragPosList read fAuftragPosList write fAuftragPosList;
    property BelegTyp: AnsiChar read GetBelegTyp;
    property DbID: Integer read GetDbID write SetDbID;
    property Jahr: Integer read GetJahr write SetJahr;
    property LadisAuftrag: AuftragType read GetLadisAuftrag write SetLadisAuftrag;
    property LadisKopfData: TLadisKopfData read fLadisKopfData write fLadisKopfData;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property PaListe: TIntegerList read GetPaListe write SetPaListe;
  end;

implementation


uses NetzIO, DateUtils, uDatei, Sonstig, uConvertDatum, Math, System.IOUtils, uException;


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
  fPaListe := TIntegerList.Create();
end;

destructor TAuftragKopf.Destroy;
begin
  FreeAndNil(fPaListe);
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

function TAuftragKopf.GetAnzRecords(aJahr: Integer = 0; aFileStream: TFileStream = nil): Integer;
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

function TAuftragKopf.GetPaListe: TIntegerList;
begin
  Result := fPaListe;
end;

function TAuftragKopf.LadisLoad(aSatzNr, aJahr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType): Boolean;
var
  I: Integer;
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

  fPaListe.Clear;

  for I := 1 to Length(fLadisKopfData.LadisFakturAuftragType.PaList)
  do fPaListe.Add(fLadisKopfData.LadisFakturAuftragType.PaList[i]);

  for I := 21 to Length(fLadisKopfData.LadisFakturAuftragType.PaList2)
  do fPaListe.Add(fLadisKopfData.LadisFakturAuftragType.PaList[i]);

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

    fLadisKopfFnData.AnzahlRecords := GetAnzRecords(aJahr,fFileStream);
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
        if not LadisLoad(mKopfSatzNr,aJahr, fFileStream, mLadisFakturAuftrag)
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

function TAuftragKopf.LadisLoadBelegNr(aBelegNr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean;
var
  mLadisFakturAuftrag: AuftragType;
begin
  result := LadisLoadBelegNr(aBelegNr,aBelegTyp, mLadisFakturAuftrag)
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
  Jahr := 0;
  mAktuellesJahr := YearOf(now);
  FillChar(aLadisFakturAuftrag,SizeOf(aLadisFakturAuftrag),0);
  try
    for mJahr := mAktuellesJahr downto mAktuellesJahr - 10
    do begin
      if aBelegTyp = TLafaktuBelegTyp.laRechnung
      then mFileStream := TLafaktu.StaticGetRgKopfDatei(mJahr)
      else mFileStream := TLafaktu.StaticGetGuKopfDatei(mJahr);

      if not Assigned(mFileStream)
      then Continue;

      mMVerz := TLafaktu.StaticGetAuftragsKopfIndexDatei(mJahr);
      try
        mSatzNr := mMVerz.ReadInt(aBelegNr);
        if LadisLoad(mSatzNr,mJahr,mFileStream,aLadisFakturAuftrag)
        then begin
          result := true;
          Jahr := mJahr;
          exit;
        end;
      finally
        mMVerz.Free;
      end;
    end;//for
  finally
    fLadisKopfData.LadisFakturAuftragType := aLadisFakturAuftrag;
  end;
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

procedure TAuftragKopf.SetPaListe(Value: TIntegerList);
begin
  fPaListe := Value;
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
  if not mAuftragKopf.LadisLoad(aSatzNr,aJahr,aFileStream,aLadisFakturAuftrag)
  then result := nil
  else result := mAuftragKopf;
end;




end.
