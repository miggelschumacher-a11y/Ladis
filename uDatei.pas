unit uDatei;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, Typen, uException,
  uInfoTextManager;

type
  EDatei = class(ELadisException)
  end;

  TUniqueFileTyp = ( uqfDateTime, uqfNumber, uqfTag);

  TDatei = class(TObject)
  private
    fSearchRec: TSearchRec;
    fSearchTimestamp: TDateTime;
    fUniqueFileTyp: TUniqueFileTyp;
    {{
    Field fProgressbarData.
    }
    fProgressbarData: TProgressbarHelper;
    procedure SetSearchRec(Value: TSearchRec);
    function MakeFileNameDateTime(const aOrdner, aDateiname, aExt: string): string;
    function MakeFileNameTag(const aOrdner, aDateiname, aExt: string): string;
    function MakeFileNameInteger(const aOrdner, aDateiname, aExt: string; aNr: Integer): string;
  public
    class function StaticMakeFileNameTag(const aOrdner, aDateiname, aExt: string): string; static;
    class function StaticUniqueFileName(const aOrdner, aDateiname, aExt: string; aUniqueFileTyp: TUniqueFileTyp): string; static;
    class function StaticConcatDirectoryAndFilename(const aOrdner, aDateiname: string; aDirMustExist : Boolean = true): string; static;
    function UniqueFileName(const aOrdner, aDateiname, aExt: string; aUniqueFileTyp: TUniqueFileTyp): string;
    procedure ErstelleArchivDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aMitInfo: Boolean; aVonDatum, aBisDatum: TDateTime; aAbbruchFn: TNotifyEvent = nil);
    {{
    Routine zum Durchsuchen des Ordners "aOrdner" nach Dateien des Typs ?aDateiTyp?.
    in "aDateiListe" wird das Gefundene zurueckgegeben.
    }
    procedure ErstelleDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aMitInfo: Boolean; aAbbruchFn: TNotifyEvent = nil);
    class procedure StaticErstelleArchivDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aMitInfo: Boolean; aVonDatum, aBisDatum: TDateTime; aAbbruchFn: TNotifyEvent = nil); static;
    {{
    Routine zum Durchsuchen des Ordners "aOrdner" nach Dateien des Typs ?aDateiTyp?.
    in "aDateiListe" wird das Gefundene zurueckgegeben.
    }
    class procedure StaticErstelleDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aMitInfo: Boolean; aAbbruchFn: TNotifyEvent = nil); static;
    class procedure StaticCheckProtokollOrdner(const aProtokollOrdner, aDateiExt: string; aTageOffset: Integer = 30); static;
    property SearchRec: TSearchRec read fSearchRec write SetSearchRec;
    property SearchTimestamp: TDateTime read fSearchTimestamp write fSearchTimestamp;
    property UniqueFileTyp: TUniqueFileTyp read fUniqueFileTyp write fUniqueFileTyp;
  end;

  TDateiListe = class(TObjectList<TDatei>)
  public
    type
      TSortByTimeStamp = class(TComparer<TDatei>)
      public
        function Compare(const aDatei1, aDatei2: TDatei): Integer; override;
      end;

  end;


implementation

uses
  System.DateUtils, JclStrings;

{
****************************************************************************************************************************************************************************************************************************************************** TDatei ******************************************************************************************************************************************************************************************************************************************************
}
procedure TDatei.ErstelleArchivDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aMitInfo: Boolean; aVonDatum, aBisDatum: TDateTime; aAbbruchFn: TNotifyEvent = nil);
var
  j,m: Integer;
  mVonJahr: word;
  mVonMonat: word;
  mBisJahr: word;
  mBisMonat: word;
  mJahrMonatPrefix: string;
begin
  mVonJahr := YearOf(aVonDatum);
  mVonMonat := MonthOf(aVonDatum);
  mBisJahr := YearOf(aBisDatum);

  for j := mVonJahr to mBisJahr
  do begin
    if(j < mBisJahr)
    then mBisMonat := 12
    else mBisMonat := MonthOf(aBisDatum);

    for m := mVonMonat to mBisMonat
    do begin
      mJahrMonatPrefix := Copy(IntToStr(j),3,2) + StrPadLeft(IntToStr(m),2,'0');
      ErstelleDateiListe(aOrdner, aSuchPrefix + mJahrMonatPrefix , aDateiTyp, aDateiListe, aMitInfo, aAbbruchFn);
    end;//for
    mVonMonat := 1;
  end;//for
end;

{{
Routine zum Durchsuchen des Ordners "aOrdner" nach Dateien des Typs ?aDateiTyp?.
in "aDateiListe" wird das Gefundene zurueckgegeben.
}
procedure TDatei.ErstelleDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aMitInfo: Boolean; aAbbruchFn: TNotifyEvent = nil);
var
  mSuchRec : TSearchRec;
  s1, s2, mSuchOrdner: string;
  mDateiHandle: THandle;
  mProgressbarHelper : TProgressbarHelper;
begin
  if (aOrdner <> '')
  then mSuchOrdner := IncludeTrailingBackslash(aOrdner)
  else mSuchOrdner := aOrdner;

  mProgressbarHelper := TProgressbarHelper.Create(Integer(Self), aAbbruchFn);

  if aMitInfo
  then begin
    mProgressbarHelper.UntenText := 'Durchsuche Ordner ' + mSuchOrdner;
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarHelper))
  end;//if

  mDateiHandle := FindFirst(mSuchOrdner + aSuchPrefix + '.' + Trim(aDateiTyp), faAnyFile,mSuchRec);
  while (mDateiHandle = 0) do
  begin
    try
      if (aDateiListe.IndexOf(mSuchOrdner + mSuchRec.Name) > -1)
      then continue;

      aDateiListe.Add(mSuchOrdner + mSuchRec.Name);

      if aMitInfo
      then begin
        mProgressbarHelper.UntenText := mSuchRec.Name + ' gefunden.';
        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarHelper));
      end;//if
    finally
      mDateiHandle := FindNext(mSuchRec);
    end;
  end; // while

  if aMitInfo
  then begin
    mProgressbarHelper.Info := '';
    mProgressbarHelper.UntenText := '';
    SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarHelper));
  end;//if
end;

function TDatei.MakeFileNameDateTime(const aOrdner, aDateiname, aExt: string): string;
const
  cDateTimeFormat = 'ddmmyyyy-hhnnsszzz';
var
  mExt : string;
begin
  mExt := Trim(aExt);
  if(Trim(mExt) <> '')then begin
    StrReplace(mExt, '.', '', [rfReplaceAll]);
    result := Format(aOrdner + aDateiname + '_%s.' + mExt,[FormatDateTime(cDateTimeFormat, now)]);
  end
  else
    result := Format(aOrdner + aDateiname + '_%s',[FormatDateTime(cDateTimeFormat, now)]);
end;

function TDatei.MakeFileNameInteger(const aOrdner, aDateiname, aExt: string; aNr: Integer): string;
var
  mExt : string;
begin
  mExt := Trim(aExt);
  if(Trim(mExt) <> '')then begin
    StrReplace(mExt, '.', '', [rfReplaceAll]);
    if (aNr > 0) then
      result := Format(aOrdner + aDateiname + '_%d.' + mExt,[aNr])
    else
      result := aOrdner + aDateiname + '.' + mExt;
  end
  else begin
    if (aNr > 0) then
      result := Format(aOrdner + aDateiname + '_%d',[aNr])
    else
      result := aOrdner + aDateiname;
  end;
end;

function TDatei.MakeFileNameTag(const aOrdner, aDateiname, aExt: string): string;
const
  cDateTimeFormat = 'ddmmyyyy';
var
  mExt : string;
begin
  mExt := Trim(aExt);
  if(Trim(mExt) <> '')
  then begin
    StrReplace(mExt, '.', '', [rfReplaceAll]);
    result := Format(aOrdner + aDateiname + '_%s.' + mExt,[FormatDateTime(cDateTimeFormat, now)]);
  end
  else
    result := Format(aOrdner + aDateiname + '_%s',[FormatDateTime(cDateTimeFormat, now)]);
end;

procedure TDatei.SetSearchRec(Value: TSearchRec);
begin
  fSearchRec := Value;
  SearchTimestamp := Value.Timestamp;
end;

class procedure TDatei.StaticCheckProtokollOrdner(const aProtokollOrdner, aDateiExt: string; aTageOffset: Integer = 30);
var
  mSuchRec: TSearchRec;
  mDateiListe : TDateiListe;
  mDatei : TDatei;
  mDateiHandle : THandle;
  mVergleichsZeitpunkt : TDateTime;
  i : integer;
begin
  mDateiListe := TDateiListe.Create;
  try
    mDateiHandle := FindFirst(aProtokollOrdner + '*' + aDateiExt, faAnyFile, mSuchRec);
    while (mDateiHandle = 0)
    do begin
      mDatei := TDatei.Create;
      mDatei.SearchRec := mSuchRec;
      mDateiListe.Add(mDatei);
      mDateiHandle  := FindNext(mSuchRec);
    end;

    mDateiListe.Sort(TDateiListe.TSortByTimeStamp.Create);
    mVergleichsZeitpunkt := IncDay(Now, -aTageOffset);
    for I := 0 to mDateiListe.Count-1
    do begin
      // Die Liste ist nach Erstell-Zeitpunkt aufsteigend sortiert.
      // Wenn der Erstell-Zeitpunkt der aktuellen Datei groesser als der "mVergleichsZeitpunkt" ist,
      // werden keine weiteren Dateien gelöscht und die Routine wird verlassen.
      if(mDateiListe[i].SearchTimestamp > mVergleichsZeitpunkt)
      then break;

      SysUtils.DeleteFile(aProtokollOrdner + mDateiListe[i].SearchRec.Name)
    end; //for
  finally
    FreeAndNil(mDateiListe);
  end;
end;

class function TDatei.StaticConcatDirectoryAndFilename(const aOrdner, aDateiname: string; aDirMustExist : Boolean = true): string;
var
  mOrdner : string;
begin
  mOrdner := Trim(aOrdner);

  if(Trim(mOrdner) = '')then
    raise EDatei.Create('Ordner ist nicht gesetzt!');

  if aDirMustExist
  and not DirectoryExists(mOrdner)then
    raise EDatei.CreateFmt('Ordner "%s" nicht gefunden!',[mOrdner]);

  if (mOrdner<> '') then
    result := IncludeTrailingBackslash(mOrdner) + Trim(aDateiName)
  else
    result := '';
end;

class procedure TDatei.StaticErstelleArchivDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aMitInfo: Boolean; aVonDatum, aBisDatum: TDateTime; aAbbruchFn: TNotifyEvent = nil);
var
  mDatei: TDatei;
begin
  mDatei := TDatei.Create();
  try
    mDatei.ErstelleArchivDateiListe(aOrdner, aSuchPrefix, aDateiTyp, aDateiListe, aMitInfo, aVonDatum, aBisDatum, aAbbruchFn);
  finally
    mDatei.Free;
  end;
end;

{{
Routine zum Durchsuchen des Ordners "aOrdner" nach Dateien des Typs ?aDateiTyp?.
in "aDateiListe" wird das Gefundene zurueckgegeben.
}
class procedure TDatei.StaticErstelleDateiListe(const aOrdner, aSuchPrefix, aDateiTyp: string; aDateiListe: TStringList; aMitInfo: Boolean; aAbbruchFn: TNotifyEvent = nil);
var
  mDatei: TDatei;
begin
  mDatei := TDatei.Create();
  try
    mDatei.ErstelleDateiListe(aOrdner, aSuchPrefix, aDateiTyp, aDateiListe, aMitInfo, aAbbruchFn);
  finally
    mDatei.Free;
  end;
end;

class function TDatei.StaticMakeFileNameTag(const aOrdner, aDateiname, aExt: string): string;
var
  mDatei : TDatei;
begin
  mDatei := TDatei.Create();
  try
    result := mDatei.MakeFileNameTag(aOrdner, aDateiname, aExt);
  finally
    mDatei.Free;
  end;
end;

class function TDatei.StaticUniqueFileName(const aOrdner, aDateiname, aExt: string; aUniqueFileTyp: TUniqueFileTyp): string;
var
  mDatei: TDatei;
begin
  mDatei := TDatei.Create();
  try
    result := mDatei.UniqueFileName(aOrdner, aDateiname, aExt, aUniqueFileTyp);
  finally
    mDatei.Free;
  end;
end;

function TDatei.UniqueFileName(const aOrdner, aDateiname, aExt: string; aUniqueFileTyp: TUniqueFileTyp): string;
var
  mDateiNr : integer;
  mOrdner : string;
begin
  mDateiNr := 0;
  mOrdner := IncludeTrailingPathDelimiter(aOrdner);
  case aUniqueFileTyp of
    uqfDateTime: result := MakeFileNameDateTime(mOrdner, aDateiname, aExt);
    uqfNumber: result := MakeFileNameInteger(mOrdner, aDateiname, aExt, mDateiNr);
    else begin
      result := MakeFileNameTag(mOrdner, aDateiname, aExt);
      exit;
    end;
  end;//case

  repeat
    // Pruefen des Dateinamens
    // Gibt es den Dateinamen schon?
    if not (FileExists(result))
    // Es gibt den Dateinamen nicht.
    // Schleife verlassen.
    then break;

     // Es gibt den Dateinamen schon.
    case aUniqueFileTyp of
      uqfDateTime:
      begin
        // Eine Millisekunde warten, dann neuen Dateinamen erzeugen.
        Sleep(1);
        result := MakeFileNameDateTime(mOrdner, aDateiname, aExt)
      end;

      uqfNumber:
      begin
        Inc(mDateiNr);
        result := MakeFileNameInteger(mOrdner, aDateiname, aExt, mDateiNr);
      end;
    end;//case

    // Schleife von vorne mit dem Pruefen des Dateinamens beginnen
  until false;
end;

{
******************************************************************************************************************************************************************************************************************************************* TDateiListe.TSortByTimeStamp *******************************************************************************************************************************************************************************************************************************************
}
function TDateiListe.TSortByTimeStamp.Compare(const aDatei1, aDatei2: TDatei): Integer;
begin
  result := CompareDateTime(aDatei1.SearchTimeStamp, aDatei2.SearchTimeStamp);
end;





end.
