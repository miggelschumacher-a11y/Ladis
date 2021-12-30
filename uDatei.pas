unit uDatei;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, Typen, uException;

type
  EDatei = class(ELadisException)
  end;

  TUniqueFileTyp = ( uqfDateTime, uqfNumber, uqfTag);

  TDatei = class(TObject)
  private
    fSearchRec: TSearchRec;
    fSearchTimestamp: TDateTime;
    fUniqueFileTyp: TUniqueFileTyp;
    procedure SetSearchRec(Value: TSearchRec);
    function MakeFileNameDateTime(const aOrdner, aDateiname, aExt: string): string;
    function MakeFileNameTag(const aOrdner, aDateiname, aExt: string): string;
    function MakeFileNameInteger(const aOrdner, aDateiname, aExt: string; aNr: Integer): string;
  public
    class function StaticMakeFileNameTag(const aOrdner, aDateiname, aExt: string): string; static;
    class function StaticUniqueFileName(const aOrdner, aDateiname, aExt: string; aUniqueFileTyp: TUniqueFileTyp): string; static;
    class function StaticConcatDirectoryAndFilename(const aOrdner, aDateiname: string; aDirMustExist : Boolean = true): string; static;
    function UniqueFileName(const aOrdner, aDateiname, aExt: string; aUniqueFileTyp: TUniqueFileTyp): string;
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
