unit uAnalyse;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, Typen,
  System.Generics.Collections, System.Generics.Defaults,uPreis, uBasisList;

type
  TAnalyse = class(TInterfacedObject)
  private
    fLadisAnalyse: AnalyseType;
    fSatzNr: Integer;
  public
    constructor Create(aAnalyse: AnalyseType; aSatzNr: Integer = 0); reintroduce;
    function AnalyseExists(aPartial: Boolean = true): Boolean; overload;
    function AnalyseExists(aAnalyseNr: Integer; aPartial: Boolean = true): Boolean; overload;
    function LoadAnalyse(aAnalyseNr: Integer; aPartial: Boolean = true): Boolean;
    procedure SaveAnalyseArt;
    class function StaticAnalyseExists(aAnalyseNr: Integer; aPartial: Boolean = true): Boolean; static;
    class function StaticNurAnalyseNr(aAnalyseNr: Integer): Integer; static;
    class function StaticTrimAnalyseNr(aAnalyseNr: Integer): Integer; static;
    //1 Ohne Version und Filliale
    function NurAnalyseNr(aAnalyseNr: Integer): Integer;
    function TrimAnalyseNr(aAnalyseNr: Integer): Integer;
    procedure Clear;
    property LadisAnalyse: AnalyseType read fLadisAnalyse write fLadisAnalyse;
    property SatzNr: Integer read fSatzNr;
  end;

  TAnalysenListe = class(TBasisList<TAnalyse>)
  private
    type
      TSortAnalyseNr = class(TComparer<TAnalyse>)
      public
        function Compare(const aAnalyse1, aAnalyse2: TAnalyse): Integer; override;
      end;

      TSortErgebnisDarstellung = class(TComparer<TAnalyse>)
      public
        function Compare(const aAnalyse1, aAnalyse2: TAnalyse): Integer; override;
      end;
  public
    procedure SortByAnalyseNr();
    function FindByAnalyseNr(aAnalyseNr: Integer; aIsSorted: Boolean = false): TAnalyse;
    procedure FuelleAusLadis(aNurAktivePara: Boolean = true); overload;
    function LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aAnSatz: AnalyseType): Boolean;
    function FindErgebnisDarstellung(aErgebnisDarstellung: Integer; aFindList: TAnalysenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function GetAnzRecords(aFileStream: TFileStream): Integer;
    class function StaticFindErgebnisDarstellung(aErgebnisDarstellung: Integer; aFindList: TAnalysenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0): Boolean; static;
    procedure SortErgebnisDarstellung;
  end;

var
  gAnalysenListe:TAnalysenListe;

implementation

uses
  Sonstig, Calls, System.IOUtils, NetzIO;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TAnalyse ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TAnalyse.Create(aAnalyse: AnalyseType; aSatzNr: Integer = 0);
begin
  inherited Create;
  fLadisAnalyse := aAnalyse;
  fSatzNr := aSatzNr;
end;

function TAnalyse.AnalyseExists(aPartial: Boolean = true): Boolean;
begin
  result := AnalyseExists(fLadisAnalyse.Nummer, aPartial);
end;

function TAnalyse.AnalyseExists(aAnalyseNr: Integer; aPartial: Boolean = true): Boolean;
var
  mAnalyseNr : integer;
begin
  if aPartial then
    mAnalyseNr := TrimAnalyseNr(aAnalyseNr)
  else
    mAnalyseNr := aAnalyseNr;

  AnalyseVz.SetQuickFlag(true);
  fSatzNr := AnalyseVz.ReadInt(mAnalyseNr);
  AnalyseVz.SetQuickFlag(false);
  result := (fSatzNr > 0);
end;

procedure TAnalyse.Clear;
begin
  fSatzNr := 0;
  FillChar(fLadisAnalyse,Sizeof(fLadisAnalyse),0);
end;

function TAnalyse.LoadAnalyse(aAnalyseNr: Integer; aPartial: Boolean = true): Boolean;
begin
  result := false;
  if not AnalyseExists(aAnalyseNr, aPartial)
  then exit;

  Calls.LoadAnalyseart(fSatzNr,fLadisAnalyse);
  result := (fLadisAnalyse.Nummer > 0);
end;

//1 Ohne Version und Filliale
function TAnalyse.NurAnalyseNr(aAnalyseNr: Integer): Integer;
var
  s : string;
begin
  result := aAnalyseNr;
  s := IntToStr(aAnalyseNr);
  if(Length(s) > 6)then begin
    s := Copy(s,2,6);
    result := StrToInt(s);
  end;
end;

procedure TAnalyse.SaveAnalyseArt;
begin
  Calls.SaveAnalyseart(fSatzNr,fLadisAnalyse);
end;

class function TAnalyse.StaticAnalyseExists(aAnalyseNr: Integer; aPartial: Boolean = true): Boolean;
var
  mLadisAnalyse : AnalyseType;
begin
  FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse),0);
  mLadisAnalyse.Nummer := aAnalyseNr;
  result := TAnalyse.Create(mLadisAnalyse).AnalyseExists(aPartial);
end;

class function TAnalyse.StaticNurAnalyseNr(aAnalyseNr: Integer): Integer;
var
  mAnalyse: TAnalyse;
  mLadisAnalyse: AnalyseType;
begin
  FillChar(mLadisAnalyse,SizeOf(mLadisAnalyse),0);
  mLadisAnalyse.Nummer := aAnalyseNr;
  mAnalyse:= TAnalyse.Create(mLadisAnalyse);
  try
    result := mAnalyse.NurAnalyseNr(aAnalyseNr);
  finally
    mAnalyse.Free;
  end;
end;

class function TAnalyse.StaticTrimAnalyseNr(aAnalyseNr: Integer): Integer;
var
  mAnalyse: TAnalyse;
  mLadisAnalyse: AnalyseType;
begin
  FillChar(mLadisAnalyse,SizeOf(mLadisAnalyse),0);
  mLadisAnalyse.Nummer := aAnalyseNr;
  mAnalyse:= TAnalyse.Create(mLadisAnalyse);
  try
    result := mAnalyse.TrimAnalyseNr(aAnalyseNr);
  finally
    mAnalyse.Free;
  end;
end;

function TAnalyse.TrimAnalyseNr(aAnalyseNr: Integer): Integer;
var
  i,mFiliale,hnr : integer;
begin
  result := 0;
  mFiliale:=Vali(LizPrgNummer);
  if mFiliale=9999 then
    mFiliale:=1
  else
    mFiliale:=Vali(Rights(Stri(mFiliale),2)); // letzte zwei Stellen aus Programmnummer

  result := aAnalyseNr;
  result := ValNr(Rights('0'+Stri(mFiliale),2)+Rights('000000'+Stri(result),6)+'0');  // 2+6+1: immer filiale +6st+ lfd=0
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TAnalysenListe ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TAnalysenListe.FindByAnalyseNr(aAnalyseNr: Integer; aIsSorted: Boolean = false): TAnalyse;
var
  mSuchAnalyse : TAnalyse;
  mIndex : integer;
  mLadisAnalyse : AnalyseType;
begin
  result := nil;
  FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse), 0);
  mLadisAnalyse.Nummer := aAnalyseNr;
  mSuchAnalyse := TAnalyse.Create(mLadisAnalyse);
  try
    if not aIsSorted then
      Sort(TSortAnalyseNr.Create);

    if BinarySearch(mSuchAnalyse, mIndex, TSortAnalyseNr.Create) then begin
      result := Items[mIndex];
    end;
  finally
    mSuchAnalyse.Free;
  end;
end;

function TAnalysenListe.FindErgebnisDarstellung(aErgebnisDarstellung: Integer; aFindList: TAnalysenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mLadisAnalyse : AnalyseType;
begin
  FillChar(mLadisAnalyse, SizeOf(mLadisAnalyse), 0);
  mLadisAnalyse.ErgebnisDarstellung := aErgebnisDarstellung;
  result := Find(TAnalyse.Create(mLadisAnalyse), aFindList, TComparer<TAnalyse>(TSortErgebnisDarstellung.Create), false, aStartIndex);
end;

procedure TAnalysenListe.FuelleAusLadis(aNurAktivePara: Boolean = true);
var
  mSatzNr: Integer;
  mAnzahlRecords: Integer;
  mDateiname: string;
  mFileStream: TFileStream;
  mLadisAnalyse: AnalyseType;
begin
  Clear;
  mFileStream := TFileStream.Create(NormDirVz + 'Defanaly.des', fmOpenReadWrite or fmShareDenyNone);
  try
    mAnzahlRecords := GetAnzRecords(mFileStream);
    mDateiname := TPath.GetFileName(mFileStream.FileName);
    mSatzNr := 1;

    while (mSatzNr < mAnzahlRecords)
    do begin
      if LadisLoad(mSatzNr, mFileStream, mLadisAnalyse)
      and (not aNurAktivePara or (mLadisAnalyse.Deaktiviert = 0))
      then Add(TAnalyse.Create(mLadisAnalyse, mSatzNr));
      Inc(mSatzNr);
    end; //while
  finally
    mFileStream.Free;
  end;
  // Default sort
  SortByAnalyseNr();
end;

function TAnalysenListe.GetAnzRecords(aFileStream: TFileStream): Integer;
begin
  if not Assigned(aFileStream)
  then raise Exception.Create('TAnalysenListe.GetAnzRecords'+#13#10+'FileStream ist nicht gesetzt!');
  result := aFileStream.Size div Sizeof(AnalyseType)
end;

function TAnalysenListe.LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aAnSatz: AnalyseType): Boolean;
begin
  result := false;
  if not Assigned(aFileStream)
  then raise Exception.Create('TAnalysenListe.LadisLoad'+#13#10+'FileStream ist nicht gesetzt!');

  if(aSatzNr >= GetAnzRecords(aFileStream))
  then exit;

  aFileStream.Position := aSatzNr * Sizeof(aAnSatz);
  aFileStream.Read(aAnsatz,Sizeof(aAnSatz));
  EntschluesselnBuf(aAnsatz,sizeOf(aAnSatz));
  result := (aAnsatz.Nummer > 0);
end;

procedure TAnalysenListe.SortByAnalyseNr;
var
  mSortAnalyseNr: TSortAnalyseNr;
begin
  mSortAnalyseNr:= TSortAnalyseNr.Create;
  try
    Sort(mSortAnalyseNr);
  finally
    mSortAnalyseNr.Free;
  end;
end;

procedure TAnalysenListe.SortErgebnisDarstellung;
var
  mSortErgebnisDarstellung: TSortErgebnisDarstellung;
begin
  mSortErgebnisDarstellung := TSortErgebnisDarstellung.Create;
  try
    Sort(mSortErgebnisDarstellung);
  finally
    mSortErgebnisDarstellung.Free;
  end;
end;

class function TAnalysenListe.StaticFindErgebnisDarstellung(aErgebnisDarstellung: Integer; aFindList: TAnalysenListe; aIsSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mAnalysenListe: TAnalysenListe;
begin
  mAnalysenListe := TAnalysenListe.Create();
  try
     result := mAnalysenListe.FindErgebnisDarstellung(aErgebnisDarstellung,aFindList,aIsSorted,aStartIndex);
  finally
    mAnalysenListe.Free;
  end;
end;

{
**************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TAnalysenListe.TSortAnalyseNr *****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TAnalysenListe.TSortAnalyseNr.Compare(const aAnalyse1, aAnalyse2: TAnalyse): Integer;
begin
  result := aAnalyse1.LadisAnalyse.Nummer - aAnalyse2.LadisAnalyse.Nummer;
end;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TAnalysenListe.TSortErgebnisDarstellung ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TAnalysenListe.TSortErgebnisDarstellung.Compare(const aAnalyse1, aAnalyse2: TAnalyse): Integer;
begin
  result := aAnalyse1.LadisAnalyse.ErgebnisDarstellung - aAnalyse2.LadisAnalyse.ErgebnisDarstellung;
end;

initialization
  gAnalysenListe:= TAnalysenListe.Create;

finalization
  gAnalysenListe.Free;

end.
