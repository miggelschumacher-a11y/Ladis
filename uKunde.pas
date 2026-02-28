unit uKunde;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, System.Generics.Defaults, uBasisList;

type
  TPbXmlErstellModus = (
     pxemOhne,
     pxemAllePBinEineDatei,
     pxemProPBeineDatei
  );

  TKunde = class(TInterfacedObject)
  private
    fLadisKunde: KundenType;
    fSatzNr: Integer;
    procedure SaveAltKunde;
    procedure SaveNeuKunde;
    function GetAnsprechpartner(Index: Integer): TLadisAnsprechPartner;
    procedure SetAnsprechpartner(Index: Integer; Value: TLadisAnsprechPartner);
  public
    constructor Create(aLadisKunde: KundenType); reintroduce;
    constructor CreateSimple;
    procedure ClearLadisKunde;
    function Copy: TKunde;
    function LoadKunde(aKundeNr: Integer): Boolean;
    function SaveKunde: TSaveAction;
    function PbXmlErstellModus: TPbXmlErstellModus;
    class function StaticPbXmlErstellModus(aKundeNr: Integer): TPbXmlErstellModus; static;
    procedure ClearKunde;
    property LadisKunde: KundenType read fLadisKunde write fLadisKunde;
    property Ansprechpartner[Index: Integer]: TLadisAnsprechPartner read GetAnsprechpartner write SetAnsprechpartner;
  end;

  TKundenListe = class(TBasisList<TKunde>)
  private
    type
      TSortKundeNr = class(TComparer<TKunde>)
      public
        function Compare(const aKunde1, aKunde2: TKunde): Integer; override;
      end;
  public
    procedure SortByKundeNr();
    function FindByKundeNr(aKundeNr: Integer; aIsSorted: Boolean = false): TKunde; overload;
    function FindByKundeNr(aKundeNr: Integer; aFindList: TKundenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0): Boolean; overload;
    procedure FuelleAusLadis; overload;
    function LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aKundenSatz: KundenType): Boolean;
    function GetAnzRecords(aFileStream: TFileStream = nil): Integer;
  end;

var
  gKundenListe: TKundenListe;

implementation

uses
  Calls, Sonstig, NetzIO, DateUtils, System.IOUtils;

{
****************************************************************************************************************************************************************************************************************************************************** TKunde ******************************************************************************************************************************************************************************************************************************************************
}
constructor TKunde.Create(aLadisKunde: KundenType);
begin
  inherited Create;
  fLadisKunde := aLadisKunde;
end;

constructor TKunde.CreateSimple;
begin
  inherited Create;
  ClearLadisKunde;
end;

procedure TKunde.ClearKunde;
begin
  FillChar(fLadisKunde,SizeOf(fLadisKunde),0);
  fSatzNr := 0;
end;

procedure TKunde.ClearLadisKunde;
begin
  FillChar(fLadisKunde, SizeOf(fLadisKunde), 0);
end;

function TKunde.Copy: TKunde;
begin
  result := TKunde.Create(LadisKunde);
end;

function TKunde.GetAnsprechpartner(Index: Integer): TLadisAnsprechPartner;
begin
  result := fLadisKunde.Ansprechpartner[Index];
end;

function TKunde.LoadKunde(aKundeNr: Integer): Boolean;
begin
  result := false;
  fSatzNr := KundenNrVz.ReadInt(aKundeNr);
  if (fSatzNr > 0) then
  begin
     Calls.LoadKunde(fSatzNr, fLadisKunde);
     result := true;
  end;
end;

function TKunde.PbXmlErstellModus: TPbXmlErstellModus;
begin
{ TODO : TKunde.PbXmlErstellModus: PbXmlErstellModus; }

end;

procedure TKunde.SaveAltKunde;
begin
  Calls.SaveKunde(fSatzNr,self.fLadisKunde);
end;

function TKunde.SaveKunde: TSaveAction;
begin
  if (fSatzNr = 0) then
  begin
    SaveNeuKunde;
    result :=  svaNeu;
  end
  else
  begin
    SaveAltKunde;
    result := svaUeberschrieben;
  end;
end;

procedure TKunde.SaveNeuKunde;
var
  mMemorystream : TMemorystream;
  mRecordIdentifikation : TRecordIdentifikation;
  mJahr, mMonat, mTag : word;
  mHeute : TDateTime;
begin
  mMemorystream := TMemorystream.Create;
  try
    Clear(mRecordIdentifikation,SizeOf(mRecordIdentifikation));
    InsertIntegerSatz(Sonstig.fKunden,
                      self.fLadisKunde.Nummer,
                      mRecordIdentifikation.snr);

    mMemorystream.Write(mRecordIdentifikation,Sizeof(mRecordIdentifikation));
    mMemorystream.Position:= 0;
    mMemorystream.Read(mRecordIdentifikation,Sizeof(mRecordIdentifikation));
    KundenNrVz.InsertInt(self.fLadisKunde.Nummer,mRecordIdentifikation.snr);
    mHeute := now;
    mJahr := YearOf(mHeute);
    mMonat := MonthOf(mHeute);
    mTag := DayOf(mHeute);
    self.fLadisKunde.CreateDate := DatumGeti(mTag, mMonat ,mJahr);
    self.fLadisKunde.CreateUser := Zugriff.Nummer;
    Calls.SaveKunde(mRecordIdentifikation.snr,self.fLadisKunde);

//      mRecordIdentifikation.lfd := FLadisProbe.PILfd;
//      mMemorystream.Write(mRecordIdentifikation,Sizeof(mRecordIdentifikation));
//
//      ProbPiVz.InsertStrTemp(GetPiKey(FLadisProbe.PIDat,FLadisProbe.PILfd),mRecordIdentifikation.snr);
//      ProbPiVz.Save;



//      if Length(Strip(Data.KKuerzel))>0
//        then KundenSuVz.InsertStr(Data.KKuerzel,NeuSnr);
//      if Length(Strip(Data.Firma))>0
//        then KundenFiVz.InsertStr(Data.Firma,NeuSnr);
//
//      //trace('Neukunde korrigieren');
//        //MD 07.09.2011
//      SatzEingabe(NeuNr);
//      //AnzeigeRefresh(Sender);
//      ErneutAnzeigen:=true;
  finally
    mMemorystream.Free;
  end;
end;

procedure TKunde.SetAnsprechpartner(Index: Integer; Value: TLadisAnsprechPartner);
begin
  fLadisKunde.Ansprechpartner[Index] := Value;
end;

class function TKunde.StaticPbXmlErstellModus(aKundeNr: Integer): TPbXmlErstellModus;
begin
{ TODO : TKunde.StaticPbXmlErstellModus(aKundeNr: Integer): PbXmlErstellModus; }
end;

{
*************************************************************************************************************************************************************************************************************************************************** TKundenListe ***************************************************************************************************************************************************************************************************************************************************
}
function TKundenListe.FindByKundeNr(aKundeNr: Integer; aIsSorted: Boolean = false): TKunde;
var
  mFindList: TKundenListe;
begin
  result := nil;
  mFindList:= TKundenListe.Create;
  try
    if FindByKundeNr(aKundeNr, mFindList,  aIsSorted, 0)
    then result := mFindList[0];
  finally
    mFindList.Free;
  end;
end;

function TKundenListe.FindByKundeNr(aKundeNr: Integer; aFindList: TKundenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSuchKunde : TKunde;
  mLadisKunde : KundenType;
  mIndex : integer;
  mSortKundeNr: TSortKundeNr;
begin
  FillChar(mLadisKunde, SizeOf(mLadisKunde),0);
  mLadisKunde.Nummer := aKundeNr;
  mSuchKunde := TKunde.Create(mLadisKunde);
  mSortKundeNr:= TSortKundeNr.Create;
  try
    result := Find(mSuchKunde, aFindList, mSortKundeNr, false, aStartIndex);
  finally
    mSortKundeNr.Free;
    mSuchKunde.Free;
  end;
end;

procedure TKundenListe.FuelleAusLadis;
var
  mSatzNr: Integer;
//  mMVerz: TMVerz;
  mAnzahlRecords: Integer;
  mDateiname: string;
  mFileStream: TFileStream;
  mKunde: TKunde;
  mLadisKundenSatz: KundenType;
begin
  Clear;
  mFileStream := TFileStream.Create(NormDirVz + 'Kunden.des', fmOpenReadWrite or fmShareDenyNone);
  try
    mAnzahlRecords := GetAnzRecords(mFileStream);
    mDateiname := TPath.GetFileName(mFileStream.FileName);
    mSatzNr := 1;

    while (mSatzNr < mAnzahlRecords)
    do begin
      if LadisLoad(mSatzNr, mFileStream, mLadisKundenSatz)
      then begin
        mKunde := TKunde.Create(mLadisKundenSatz);
        Add(mKunde);
      end;
      Inc(mSatzNr);
    end; //while
  finally
    mFileStream.Free;
  end;
end;

function TKundenListe.GetAnzRecords(aFileStream: TFileStream = nil): Integer;
begin
  if not Assigned(aFileStream)
  then raise Exception.Create('TKundenListe.GetAnzRecords'+#13#10+'FileStream ist nicht gesetzt!');
  result := aFileStream.Size div Sizeof(KundenType)
end;

function TKundenListe.LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aKundenSatz: KundenType): Boolean;
begin
  result := false;
  if not Assigned(aFileStream)
  then raise Exception.Create('TKundenListe.LadisLoad'+#13#10+'FileStream ist nicht gesetzt!');

  if(aSatzNr >= GetAnzRecords(aFileStream))
  then exit;

  aFileStream.Position := aSatzNr * Sizeof(aKundenSatz);
  aFileStream.Read(aKundenSatz,Sizeof(aKundenSatz));
  EntschluesselnBuf(aKundenSatz,sizeOf(aKundenSatz));
  result := (aKundenSatz.Nummer > 0);
end;

procedure TKundenListe.SortByKundeNr;
var
  mSortKundeNr: TSortKundeNr;
begin
  mSortKundeNr:= TSortKundeNr.Create;
  try
    Sort(mSortKundeNr);
  finally
    mSortKundeNr.Free;
  end;
end;

{
******************************************************************************************************************************************************************************************************************************************** TKundenListe.TSortKundeNr *********************************************************************************************************************************************************************************************************************************************
}
function TKundenListe.TSortKundeNr.Compare(const aKunde1, aKunde2: TKunde): Integer;
begin
  result := aKunde1.LadisKunde.Nummer - aKunde2.LadisKunde.Nummer;
end;


initialization
  gKundenListe:= TKundenListe.Create;

finalization
  gKundenListe.Free;


end.
