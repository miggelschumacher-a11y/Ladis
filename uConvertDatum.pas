unit uConvertDatum;

interface

uses
  Data.DB;

type
  TConvertDatum = class(TObject)
  public
    type
      TFormatLand = ( USA, Deutschland);
    function DbDateStrToInt(const aDatumText: string; aDelimiter: Char = '-'): Integer;
    function DbTimeStrToInt(const aDatumtext: string; aDelimiter: Char = ':'): Integer;
    function IntDateToDateTime(const aIntDatum: Integer): TDateTime;
    function DbDateToStr(aDatum : TDatetime; const aFormat : string = 'yyyy-MM-dd'): string;
    function DbTimeToStr(aTime : TDatetime; const aFormat : string = 'hh:nn:ss.zzzzzzz'): string;
    function GetFileLastModified(const aDateiname: string): TDatetime;
    function GetFileLastModifiedUnix(const aDateiname: string): Int64;
    class function StaticGetFileLastModified(const aDateiname: string): TDatetime;
    class function StaticGetFileLastModifiedUnix(const aDateiname: string): Int64;
    class function StaticExtractTimeStr(const aDatum: TDateTime): string; static;
    class function StaticIntDateToDateTime(const aIntDatum: Integer): TDateTime; static;
    class function StaticIntDateToDateTimeStr(const aIntDatum: Integer; const aFormatLand: TFormatLand = Deutschland): string; static;
    class function Static_DbDateStrToInt(const aDatumText: string; aDelimiter: Char = '-'): Integer; static;
    class function Static_DbTimeStrToInt(const aZeittext: string; aDelimiter: Char = ':'): Integer; static;
    class function Static_DbDateToStr(aDatum : TDatetime; const aFormat : string = 'yyyy-MM-dd'): string; static;
    class function Static_DbTimeToStr(aTime : TDatetime; const aFormat : string = 'hh:nn:ss.zzzzzzz'): string; static;
    class function Static_GetDateTimeFormat: string; static;
    class function Static_GetLadisMinDateTime: TDateTime; static;
    class function Static_GetMinDateTimeStr: string; static;
    class function StaticPrepDateTime(aDatum: TDatetime; aNoMSec: Boolean = true): TDatetime; static;
    class function StaticSameDateTime(aDatum1, aDatum2: TDatetime; aNoMSec: Boolean = true): Boolean; static;
    class function StaticCheckDateTimeField(aDateTimeField: TDateTimeField): TDateTime; static;
    class function StaticCheckDateTimeString(const aValue: string): TDateTime; static;
    class function StaticDateStringToDate(const aDateString: string; aNullDateOnNoDate: Boolean = false): Variant; static;
    class function StaticPrepDateForDB(aValue: TDateTime): Variant; static;
    class function StaticPrepDateIntForDB(aDateInt: Integer; aNullDateOnNoDate: Boolean = true): Variant; static;
    class function StaticPrepDateTimeForDB(aValue: TDateTime): Variant; static;
  end;

implementation

uses
  classes, sysutils, sonstig, DateUtils, variants , windows;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TConvertDatum *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TConvertDatum.DbDateStrToInt(const aDatumText: string; aDelimiter: Char = '-'): Integer;
var
  mSplit: TStringlist;
  s : string;
  mDatum : TDateTime;
begin
  result := 0;
  if Trim(aDatumText) = '' then
    exit;

  if TryStrToDateTime(aDatumText, mDatum) then
  begin
    result := DatumVali(FormatDateTime('dd.mm.yyyy', mDatum));
  end
  else
  begin
    mSplit:= TStringlist.Create;
    try
      mSplit.Delimiter := aDelimiter;
      mSplit.DelimitedText := aDatumText;
      s := mSplit[2] + '.' + mSplit[1] + '.' + mSplit[0];
      result := DatumVali(s);
    finally
      mSplit.Free;
    end;
  end;
end;

function TConvertDatum.DbDateToStr(aDatum : TDatetime; const aFormat : string = 'yyyy-MM-dd'): string;
begin
  result := FormatDateTime(aFormat, aDatum);
end;

function TConvertDatum.DbTimeStrToInt(const aDatumtext: string; aDelimiter: Char = ':'): Integer;
var
  mSplit: TStringlist;
  s,s1 : string;
  mDatum : TDateTime;
begin
  result := 0;
  if (Trim(aDatumText) = '') then
    exit;

  if TryStrToDateTime(aDatumText, mDatum) then
  begin
    result := DatumVali(FormatDateTime('hh:nn:ss', mDatum));
  end
  else
  begin
    mSplit:= TStringlist.Create;
    try
      if Pos(aDelimiter, aDatumText) > 1 then
        mSplit.Delimiter := aDelimiter
      else
        exit;

      mSplit.DelimitedText := aDatumText;
      // Beispiel ->  00:00:00.0000000
      if(mSplit.Count >= 3)then
      begin
        // Beispiel ->  00:00:00.0000000
        // mSplit[0] -> 00
        // mSplit[1] -> 00
        // mSplit[2] -> 00.0000000 oder 00
        s := mSplit[0] + '.' + mSplit[1];
        // s -> 00.00
        // mSplit[2] -> 00.0000000 oder 00
        mSplit.Delimiter := '.';
        mSplit.DelimitedText := mSplit[2];
        if (mSplit.Count < 1)then
          exit;
        s := s + '.' + mSplit[0];
      end
      else
        exit;
      result := ZeitVali(s);
    finally
      mSplit.Free;
    end;
  end;
end;

function TConvertDatum.DbTimeToStr(aTime : TDatetime; const aFormat : string = 'hh:nn:ss.zzzzzzz'): string;
begin
  result := FormatDateTime(aFormat, aTime);
end;

function TConvertDatum.GetFileLastModified(const aDateiname: string): TDatetime;
var
  SR: TSearchRec;
begin
  Result := 0;
  FindFirst(aDateiname, faAnyFile, SR);
  result := SR.TimeStamp;
end;

function TConvertDatum.GetFileLastModifiedUnix(const aDateiname: string): Int64;
begin
  result := DateTimeToUnix(GetFileLastModified(aDateiname));
end;

function TConvertDatum.IntDateToDateTime(const aIntDatum: Integer): TDateTime;
begin
  result := StrToDateDef(DatumStri(aIntDatum), 0);
end;

class function TConvertDatum.StaticCheckDateTimeField(aDateTimeField: TDateTimeField): TDateTime;
begin
  if(aDateTimeField.IsNull)
  then result := StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr)
  else result := aDateTimeField.AsDateTime;
end;

class function TConvertDatum.StaticCheckDateTimeString(const aValue: string): TDateTime;
var
  mDatum: TDateTime;
begin
  if(Trim(aValue) = '')
  then result := StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr)
  else begin
    if TryStrToDateTime(aValue,mDatum)
    or TryStrToDate(aValue,mDatum)
    then begin
      result := mDatum;
      exit;
    end;

    result := StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr);
  end; //if
end;

class function TConvertDatum.StaticDateStringToDate(const aDateString: string; aNullDateOnNoDate: Boolean = false): Variant;
var
  mDatum : TDateTime;
begin
  TryStrToDateTime(aDateString, mDatum);
  if((mDatum = 0)or(FormatDateTime('dd.mm.yyyy h:ss:nn', mDatum) = Static_GetMinDateTimeStr()))
  then begin
    if aNullDateOnNoDate
    then result := null
    else result := mDatum;
  end
  else result := mDatum;
end;

class function TConvertDatum.StaticExtractTimeStr(const aDatum: TDateTime): string;
begin
  result := FormatDateTime('00:00:00.000',aDatum);
end;

class function TConvertDatum.StaticGetFileLastModified(const aDateiname: string): TDatetime;
var
  mConvertDatum: TConvertDatum;
begin
  mConvertDatum:= TConvertDatum.Create;
  try
    result := mConvertDatum.GetFileLastModified(aDateiname);
  finally
    mConvertDatum.Free
  end;
end;

class function TConvertDatum.StaticGetFileLastModifiedUnix(const aDateiname: string): Int64;
var
  mConvertDatum: TConvertDatum;
begin
  mConvertDatum:= TConvertDatum.Create;
  try
    result := mConvertDatum.GetFileLastModifiedUnix(aDateiname);
  finally
    mConvertDatum.Free
  end;
end;

class function TConvertDatum.StaticIntDateToDateTime(const aIntDatum: Integer): TDateTime;
var
  mConvertDatum: TConvertDatum;
begin
  mConvertDatum:= TConvertDatum.Create;
  try
    result := mConvertDatum.IntDateToDateTime(aIntDatum);
  finally
    mConvertDatum.Free
  end;
end;

class function TConvertDatum.StaticIntDateToDateTimeStr(const aIntDatum: Integer; const aFormatLand: TFormatLand = Deutschland): string;
var
  mConvertDatum: TConvertDatum;
  mDate: TDateTime;
  s: string;
  mDay,mMonth,mYear: word;
begin
  mConvertDatum:= TConvertDatum.Create;
  try
    mDate := mConvertDatum.IntDateToDateTime(aIntDatum);
//    s := FormatDateTime('dd.mm.yyyy', mDate);
    mDay := DayOfTheMonth(mDate);
    mMonth := MonthOf(mDate);
    mYear := YearOf(mDate);

    case aFormatLand of
      USA: result := Format('%.2d-%.2d-%d',[mMonth,mDay,mYear]);
      Deutschland: result := Format('%.2d-%.2d-%d',[mDay,mMonth,mYear]);
      else result := '';
    end;//case
  finally
    mConvertDatum.Free
  end;
end;

class function TConvertDatum.StaticPrepDateForDB(aValue: TDateTime): Variant;
var
  s : string;
  mDatumMitZeit: TDateTime;
begin
//  s := FormatDateTime('dd.mm.yyyy', mDatum) = '30.12.1899'))
//  s := DateTimeToStr(aValue);
//  mDatumMitZeit := StrToDateTime(s);
//  if(mDatumMitZeit = StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr))
//  then result := null
//  else result := aValue;


  s := DateToStr(aValue);
  s := DateTimeToStr(aValue);
  mDatumMitZeit := StrToDateTime(s);
  if(mDatumMitZeit = StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr))
  then result := NULL
  else result := Trunc(aValue); // Static_DbDateToStr(mDatumMitZeit);
end;

class function TConvertDatum.StaticPrepDateIntForDB(aDateInt: Integer; aNullDateOnNoDate: Boolean = true): Variant;
begin
  result := StaticDateStringToDate(DateTimeToStr(TConvertDatum.StaticIntDateToDateTime(aDateInt)),aNullDateOnNoDate);
end;

class function TConvertDatum.StaticPrepDateTime(aDatum: TDatetime; aNoMSec: Boolean = true): TDatetime;
var
  mDay, mMonth, mYear, mMilliSek, mSek, mMinute, mHour: word;
begin
  DecodeDate(aDatum,mYear,mMonth,mDay);
  DecodeTime(aDatum,mHour,mMinute,mSek,mMilliSek);
  if aNoMSec
  then mMilliSek := 0;

  result := EncodeDate(mYear,mMonth,mDay) + EncodeTime(mHour,mMinute,mSek,mMilliSek);
end;

class function TConvertDatum.StaticPrepDateTimeForDB(aValue: TDateTime): Variant;
var
  s : string;
  mDatumMitZeit: TDateTime;
begin
  s := DateTimeToStr(aValue);
  mDatumMitZeit := StrToDateTime(s);
  if(mDatumMitZeit = StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr))
  then result := null
  else result := aValue;
end;

class function TConvertDatum.StaticSameDateTime(aDatum1, aDatum2: TDatetime; aNoMSec: Boolean = true): Boolean;
begin
  aDatum1 := TConvertDatum.StaticPrepDateTime(aDatum1, aNoMSec);
  aDatum2 := TConvertDatum.StaticPrepDateTime(aDatum2, aNoMSec);
  result := SameDateTime(aDatum1, aDatum2);
end;

class function TConvertDatum.Static_DbDateStrToInt(const aDatumText: string; aDelimiter: Char = '-'): Integer;
var
  mConvertDatum: TConvertDatum;
begin
  mConvertDatum:= TConvertDatum.Create;
  try
    result := mConvertDatum.DbDateStrToInt(aDatumText, aDelimiter);
  finally
    mConvertDatum.Free
  end;
end;

class function TConvertDatum.Static_DbDateToStr(aDatum : TDatetime; const aFormat : string = 'yyyy-MM-dd'): string;
var
  mConvertDatum: TConvertDatum;
begin
  mConvertDatum:= TConvertDatum.Create;
  try
    result := mConvertDatum.DbDateToStr(aDatum, aFormat);
  finally
    mConvertDatum.Free
  end;
end;

class function TConvertDatum.Static_DbTimeStrToInt(const aZeittext: string; aDelimiter: Char = ':'): Integer;
var
  mConvertDatum: TConvertDatum;
begin
  mConvertDatum:= TConvertDatum.Create;
  try
    result := mConvertDatum.DbTimeStrToInt(aZeittext, aDelimiter);
  finally
    mConvertDatum.Free
  end;
end;

class function TConvertDatum.Static_DbTimeToStr(aTime : TDatetime; const aFormat : string = 'hh:nn:ss.zzzzzzz'): string;
var
  mConvertDatum: TConvertDatum;
begin
  mConvertDatum:= TConvertDatum.Create;
  try
    result := mConvertDatum.DbTimeToStr(aTime, aFormat);
  finally
    mConvertDatum.Free
  end;
end;

class function TConvertDatum.Static_GetDateTimeFormat: string;
var
  mSettings: TFormatSettings;
begin
  GetLocaleFormatSettings(LOCALE_SYSTEM_DEFAULT, mSettings);
  //  'M/d/yyyy' -> USA
  // 'dd/MM/yyyy' -> DEU
  if(mSettings.ShortDateFormat = 'M/d/yyyy')
  then Result := 'MM/dd/yyyy hh:nn:ss:zzz'
  else Result := 'dd.mm.yyyy hh:nn:ss:zzz';
end;

class function TConvertDatum.Static_GetLadisMinDateTime: TDateTime;
begin
  result := StrToDateTime(TConvertDatum.Static_GetMinDateTimeStr);
end;

class function TConvertDatum.Static_GetMinDateTimeStr: string;
var
  mSettings: TFormatSettings;
begin
  if(mSettings.LongDateFormat = 'M/d/yyyy')
  then result := '12/30/1899 00:00:00.000'
  else result := '30.12.1899 00:00:00.000';
end;




end.
