unit uAuftragKopf;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAuftragPos, uLafaktu, Typen, Mvz;

type
  TLadisLoadKopfFn = reference to procedure(aKopf: IFakturBelegKopf);
  TLadisKopfData = class(TObject)
  private
    fLadisFakturAuftragKopf: AuftragType;
  public
    procedure ClearLadisDaten;
    property LadisFakturAuftragKopf: AuftragType read fLadisFakturAuftragKopf write fLadisFakturAuftragKopf;
  end;

  TAuftragKopf = class abstract(TInterfacedObject, IFakturBelegKopf)
  private
    fAuftragPosList: TAuftragPosList;
    fFileStream: TFileStream;
    fDbID: Integer;
    fLadisKopfData: TLadisKopfData;
    fMsgWin: THandle;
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
    function LadisLoad(aSatzNr: Integer; aFileStream: TFileStream): Boolean; overload;
    procedure LadisLoad(aJahr: Integer; aLadisLoadFn: TLadisLoadKopfFn; aBelegTyp: TLafaktuBelegTyp; aLadisLoadAbbruchFn: TLadisLoadAbbruchFn); overload;
    procedure LadisSave(aSatzNr: Integer; aFileStream: TFileStream = nil);
    procedure ClearLadisDaten;
    function GetNummer: Integer; stdcall;
    function GetLadisAuftrag: AuftragType; stdcall;
    procedure SetLadisAuftrag(Value: AuftragType); stdcall;
    function GetBelegTyp: AnsiChar; virtual; stdcall; abstract;
    function GetDbID: Integer; stdcall;
    procedure SetDbID(Value: Integer); stdcall;
    function LadisLoadBelegNr(aBelegNr, aJahr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean; overload; stdcall;
    function LadisLoadBelegNr(aBelegNr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean; overload; stdcall;
    procedure LadisLoadVonBisBelegDatum(aVonDatum, aBisDatum: TDateTime; aBelegListe: TLafaktuBelegKopfListe; aBelegTyp: TLafaktuBelegTyp; aMsgWin: THandle; aLadisLoadAbbruchFn: TLadisLoadAbbruchFn); overload;
    function CreateAuftragsKopf(aJahr: Integer): IFakturBelegKopf; virtual; abstract;
    property AuftragPosList: TAuftragPosList read fAuftragPosList write fAuftragPosList;
    property LadisAuftrag: AuftragType read GetLadisAuftrag write SetLadisAuftrag;
    property BelegTyp: AnsiChar read GetBelegTyp;
    property DbID: Integer read GetDbID write SetDbID;
    property LadisKopfData: TLadisKopfData read fLadisKopfData write fLadisKopfData;
    property MsgWin: THandle read fMsgWin write fMsgWin;
  end;


implementation


uses NetzIO, DateUtils, uDatei, Sonstig, uConvertDatum, Math;

{
************************************************************************************************************************************************************************************************************************************************** TLadisKopfData **************************************************************************************************************************************************************************************************************************************************
}
procedure TLadisKopfData.ClearLadisDaten;
begin
  Clear(fLadisFakturAuftragKopf,Sizeof(fLadisFakturAuftragKopf));
end;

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
  fLadisKopfData := TLadisKopfData.Create();
end;

destructor TAuftragKopf.Destroy;
begin
  FreeAndNil(fLadisKopfData);
  fAuftragKopfMvz.Free;
  FreeAndNil(fFileStream);
  FreeAndNil(fAuftragPosList);
  inherited Destroy;
end;

procedure TAuftragKopf.ClearLadisDaten;
begin
  LadisKopfData.ClearLadisDaten;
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
  result := self.LadisKopfData.fLadisFakturAuftragKopf;
end;

function TAuftragKopf.GetNummer: Integer;
begin
  result := self.LadisKopfData.fLadisFakturAuftragKopf.Nummer;
end;

procedure TAuftragKopf.InitIndexDatei(aJahr: Integer; aBelegArt: Char);
begin
end;

function TAuftragKopf.LadisLoad(aSatzNr: Integer; aFileStream: TFileStream): Boolean;
var
  mLadisFakturAuftragKopf: AuftragType;
begin
  result := false;
  if not Assigned(aFileStream)
  then raise Exception.Create('TAuftragKopf.LadisLoad'+#13#10+'FileStream ist nicht gesetzt!');

  if(aSatzNr >= StaticGetAnzRecords(aFileStream))
  then exit;

  aFileStream.Position := aSatzNr * Sizeof(mLadisFakturAuftragKopf);
  aFileStream.Read(mLadisFakturAuftragKopf,Sizeof(mLadisFakturAuftragKopf));
  EntschluesselnBuf(mLadisFakturAuftragKopf,sizeOf(mLadisFakturAuftragKopf));
  LadisKopfData.LadisFakturAuftragKopf := mLadisFakturAuftragKopf;
  result := (mLadisFakturAuftragKopf.Nummer > 0);
end;

procedure TAuftragKopf.LadisLoad(aJahr: Integer; aLadisLoadFn: TLadisLoadKopfFn; aBelegTyp: TLafaktuBelegTyp; aLadisLoadAbbruchFn: TLadisLoadAbbruchFn);
var
  mAnzRecords: Integer;
  mKopfSatzNr: Integer;
  mMVerz: TMVerz;
  mAuftragKopf: IFakturBelegKopf;
begin
  mMVerz := TLafaktu.StaticGetAuftragsKopfIndexDatei(aJahr);
  try
    if aBelegTyp = TLafaktuBelegTyp.laRechnung
    then fFileStream := TLafaktu.StaticGetRgKopfDatei(aJahr)
    else fFileStream := TLafaktu.StaticGetGuKopfDatei(aJahr);

    if not Assigned(fFileStream)
    then exit;

    mKopfSatzNr := 0;
    mAnzRecords := GetAnzRecords(fFileStream);
    while (mKopfSatzNr < mAnzRecords)
    do begin
      if aLadisLoadAbbruchFn
      then exit;

      mAuftragKopf:= CreateAuftragsKopf(aJahr);
      try
        if mAuftragKopf.LadisLoad(mKopfSatzNr, fFileStream)
        then aLadisLoadFn(mAuftragKopf)
        else mAuftragKopf := nil;
      except
        on E : Exception
        do begin
          mAuftragKopf := nil;
          raise;
        end;
      end;
      Inc(mKopfSatzNr);
    end;
  finally
    mMVerz.Free;
  end;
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

function TAuftragKopf.LadisLoadBelegNr(aBelegNr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean;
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
      if LadisLoad(mSatzNr,mFileStream)
      then begin
        result := true;
        exit;
      end;
    finally
      mMVerz.Free;
    end;
  end;//for
end;

procedure TAuftragKopf.LadisLoadVonBisBelegDatum(aVonDatum, aBisDatum: TDateTime; aBelegListe: TLafaktuBelegKopfListe; aBelegTyp: TLafaktuBelegTyp; aMsgWin: THandle; aLadisLoadAbbruchFn: TLadisLoadAbbruchFn);
var
  mJahr: Integer;
  i :Integer;
  mVonJahr: Integer;
  mBisJahr: Integer;
begin
  i := 0;
  aBelegListe.Clear;
  mVonJahr := YearOf(aVonDatum);
  mBisJahr := YearOf(aBisDatum);
  for mJahr := mVonJahr to mBisJahr
  do begin
    LadisLoad(mJahr,
              // LadisLoadFn
              procedure(aKopf:IFakturBelegKopf)
              var
                mBelegDatum: TDateTime;
                s : string;
              begin
                mBelegDatum := TConvertDatum.StaticIntDateToDateTime(aKopf.LadisAuftrag.RechDat);

                if (aMsgWin > 0)
                and (i mod 10 = 0)
                then begin
                  s := Format('Prüfe Beleg-Nr: %d',[aKopf.LadisAuftrag.Nummer]);
                  SendMessage(aMsgWin, cOnLafaktuExportInfo, Integer(PChar(s)), 0);
                end;
                Inc(i);
                Application.ProcessMessages;

                if ((mBelegDatum >= Trunc(aVonDatum))and(mBelegDatum < DateUtils.IncDay(Trunc(aBisDatum))))
                then begin
                  aBelegListe.Add(aKopf);
                end;
              end,
              aBelegTyp,
              aLadisLoadAbbruchFn)
  end;//for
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
  LadisKopfData.LadisFakturAuftragKopf := Value;
end;

class function TAuftragKopf.StaticGetAnzRecords(aFileStream: TFileStream): Integer;
begin
  result := aFileStream.Size div Sizeof(AuftragType)
end;



end.
