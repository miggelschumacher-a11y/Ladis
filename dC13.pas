unit dC13;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Typen, uEMail,
  uMesswerte, System.Generics.Collections, uZusatzInfo, uNummernliste;

type
  TC13data = class(TDataModule)
      DB: TADOConnection;
      qrFindAnalyse: TADOQuery;
      qrMail: TADOQuery;
      qrPI: TADOQuery;
      upStatus: TADOQuery;
      upTextNr: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    const
      cC13EALC_Parameter: array [0..13] of string = ('Protein' ,'Honig','Fructose (F)', 'Glucose (G)', 'Disaccharide', 'Trisaccharide', 'Oligosaccharide', 'Delta d13C (F-G)', 'Delta d13C (max.)', 'Gehalt an C4-Zuckern', 'F/G-Verhältnis', 'Disaccharidanteil','Trisaccharidanteil','Oligosaccharidanteil');
      cWertFormat = '0.00';
    var
      fWhereSql: TStringList;
    procedure PruefeMesswert(const aWertName, aTestWert : string;aPrSatz : PruefType; aMesswertIndex : Integer; aAenderungen : TStrings; const aFormat : string = cWertFormat);
    procedure SetzeMesswert(const aTestWert : string;var aPrSatz : PruefType; aMesswertIndex : Integer; const aFormat : string = cWertFormat);
    procedure PrepAnalyseWhereSql;
    procedure PrepIdWhereSql;
    procedure PrepPiWhereSql;
    procedure PrepStatusWhereSql;
    procedure MakeSql(aQuery: TADOQuery);
  public
    type
      TStatus = (Nicht_Uebernommen, Uebernommen, In_Ladis_Geaendert);
  public
    const
      cStatus: array [TStatus] of string = ('Nicht Uebernommen', 'Uebernommen', 'In_Ladis_Geaendert');
    class function StaticC13FindeAenderungen(aPI : Int64; aPrSatz : PruefType; aAenderungen : TStrings): Integer;
    function C13PruefeAenderungen(const aPI: string; var aPrSatz: PruefType; aAenderungen: TStrings): Boolean;
    function C13Pruefen(const aPI: string; var aPrSatz: PruefType): Boolean;
    class function StaticC13Pruefen(aPI : Int64; var aPrSatz : PruefType): Boolean;
    function FindAnalyseInPI(const aPI: string; aAnalyseNr: Integer): Integer;
    function LadeDaten(aID: Integer; aPI: Int64; aAnalyseNr: Integer; aStatus: TStatus; aQuery: TADOQuery): Boolean;
    class function StaticFindAnalyseInPI(aPI: Int64; aAnalyseNr: Integer; aStatus: array of TStatus): Integer; overload;
    class function StaticFindAnalyseInPI_Ex(aPI: Int64; aAnalyseNr: Integer; aStatus: TStatus): Integer; overload;
    //1 Prueft, ob Zusatz-Informationen vorhanden sind.
    function FindZusatzInfo(const aPI: string; aAnalyseNr: Integer): Boolean; overload;
    //1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
    function FindZusatzInfo(const aPI: string; aAnalyseNr: Integer; aZusatzInfoListe: TNummernListe): Boolean; overload;
    procedure SendMail(aMail : TStrings);
    class procedure SendMailEx(aMail : TStrings);
    procedure SetzeStatus(aID : Integer; aStatus : TStatus);
    class procedure SetzeStatusEx(aID : Integer; aStatus : TStatus);
    procedure SetzeZusatztext(aID, aTextNrWert, aTextNrIndex: Integer);
    //1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
    class procedure StaticSetzeZusatztext(aPI: Int64; aAnalyseNr, aTextNrWert, aTextNrIndex: Integer); static;
    //1 Prueft, ob Zusatz-Informationen vorhanden sind.
    class function StaticFindZusatzInfo(aPI: Int64; aAnalyseNr: Integer): Boolean; overload;
    //1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
    class function StaticFindZusatzInfo(aPI: Int64; aAnalyseNr: Integer; aZusatzInfoListe: TNummernListe): Boolean; overload;
    function LadePI(aPI: Int64): Boolean;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses
  Funktion,Calls,Sonstig, TypInfo, Data.FmtBcd, StrUtils, Math, uException,
  Variants;

{$R *.dfm}



{
***************************************************************************************************************************************************************************************************************************************************** TC13data *****************************************************************************************************************************************************************************************************************************************************
}
function TC13data.C13PruefeAenderungen(const aPI: string; var aPrSatz: PruefType; aAenderungen: TStrings): Boolean;
var
  i : integer;
  mAnsatz : AnalyseType;
  mBez : string;
begin
  aAenderungen.Clear;
  if ((FindAnalyseInPI(aPI, aPrSatz.Analyseart) > 0)
  and (qrPI.FieldByName('Status').AsString = cStatus[TStatus.Uebernommen]))
  then begin
    GetAnalyseart(aPrSatz.Analyseart,mAnSatz);
    for I := 1 to Length(aPrSatz.Messwert) do
    begin
      mBez := Trim(Strip(mAnSatz.Teil[i].BezeichnungD));
      if mBez = '' then
        continue;

      if Pos('Protein', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Protein').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Honig', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Honig').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Fructose (F)', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Fructose').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Glucose (G)', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Glucose').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Disaccharide', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Disaccharide').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Trisaccharide', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Trisaccharide').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Oligosaccharide', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Oligosaccharide').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Delta d13C (F-G)', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Delta_F_G').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Delta d13C (max.)', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Delta_max').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Gehalt an C4-Zuckern', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('Prz_C4_Zucker').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('F/G-Verhältnis', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('F_G_Verhältnis').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Disaccharidanteil', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('DS_Anteil').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Trisaccharidanteil', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('TS_Anteil').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;

      if Pos('Oligosaccharidanteil', mBez) > 0 then
      begin
        PruefeMesswert(mBez,qrPI.FieldByName('OS_Anteil').AsString,aPrSatz,i,aAenderungen);
        continue;
      end;
    end;
  end;
  result := (aAenderungen.Count > 0);
end;

function TC13data.C13Pruefen(const aPI: string; var aPrSatz: PruefType): Boolean;
var
  i : integer;
  mAnsatz : AnalyseType;
  mBez : string;
begin
  result := false;
  if ((FindAnalyseInPI(aPI,aPrSatz.Analyseart) > 0)
  and(qrPI.FieldByName('Status').AsString = cStatus[TStatus.Nicht_Uebernommen]))
  then begin
      GetAnalyseart(aPrSatz.Analyseart,mAnSatz);
      for I := 1 to Length(aPrSatz.Messwert) do
      begin
        mBez := Trim(Strip(mAnSatz.Teil[i].BezeichnungD));
        if mBez = '' then
          continue;

        if Pos('Protein', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Protein').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Honig', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Honig').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Fructose (F)', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Fructose').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Glucose (G)', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Glucose').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Disaccharide', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Disaccharide').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Trisaccharide', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Trisaccharide').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Oligosaccharide', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Oligosaccharide').AsString,aPrSatz,i);
          result := true;
          continue;
        end;
        if Pos('Delta d13C (F-G)', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Delta_F_G').AsString,aPrSatz,i);
          result := true;
          continue;
        end;
        if Pos('Delta d13C (max.)', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('Delta_max').AsString,aPrSatz,i);
          result := true;
          continue;
        end;
        if Pos('Gehalt an C4-Zuckern', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('PRZ_C4_Zucker').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('F/G-Verhältnis', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('F_G_Verhältnis').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Disaccharidanteil', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('DS_Anteil').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Trisaccharidanteil', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('TS_Anteil').AsString,aPrSatz,i);
          result := true;
          continue;
        end;

        if Pos('Oligosaccharidanteil', mBez) > 0 then
        begin
          SetzeMesswert(qrPI.FieldByName('OS_Anteil').AsString,aPrSatz,i);
          result := true;
          continue;
        end;
      end;

      qrPI.Edit;
      qrPI['Status'] := cStatus[TStatus.Uebernommen];
      qrPI.Post;
  end;
end;

procedure TC13data.DataModuleCreate(Sender: TObject);
begin
  fWhereSql:= TStringList.Create;
end;

procedure TC13data.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

procedure TC13data.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
end;

function TC13data.FindAnalyseInPI(const aPI: string; aAnalyseNr: Integer): Integer;
var
  mPi64: Int64;
begin
  result := 0;
  if not qrPI.Active
  then begin
    TryStrToInt64(aPI,mPI64);
    LadePI(mPi64);
  end;

  if qrPI.Locate('AnalyseNr',aAnalyseNr,[])
  then result := qrPI.FieldByName('ID').AsInteger
end;

//1 Prueft, ob Zusatz-Informationen vorhanden sind.
function TC13data.FindZusatzInfo(const aPI: string; aAnalyseNr: Integer): Boolean;
var
  mZusatzInfoListe : TNummernListe;
begin
  mZusatzInfoListe := TNummernListe.Create;
  try
    result := FindZusatzInfo(aPI,aAnalyseNr, mZusatzInfoListe);
  finally
    mZusatzInfoListe.Free;
  end;
end;

//1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
function TC13data.FindZusatzInfo(const aPI: string; aAnalyseNr: Integer; aZusatzInfoListe: TNummernListe): Boolean;
var
  mStatus : TStatus;
begin
  result := false;
  aZusatzInfoListe.Clear;
  for mStatus := Low(TStatus) to High(TStatus) do
  begin
    if (mStatus in [TStatus.Nicht_Uebernommen,TStatus.Uebernommen, TStatus.In_Ladis_Geaendert])
    and (FindAnalyseInPI(aPi,aAnalyseNr) > 0)
    and (qrPI.FieldByName('Status').AsString = cStatus[mStatus])
    and(
           (qrPI.FieldByName('AI_01').AsInteger > 0)
        or (qrPI.FieldByName('AI_02').AsInteger > 0)
        or (qrPI.FieldByName('AI_03').AsInteger > 0)
       )
    then
    begin
      result := true;
      if(qrPI.FieldByName('AI_01').AsInteger > 0) then
        aZusatzInfoListe.Add(qrPI.FieldByName('AI_01').AsInteger);

      if(qrPI.FieldByName('AI_02').AsInteger > 0) then
        aZusatzInfoListe.Add(qrPI.FieldByName('AI_02').AsInteger);

      if(qrPI.FieldByName('AI_03').AsInteger > 0) then
        aZusatzInfoListe.Add(qrPI.FieldByName('AI_03').AsInteger);
      qrPi.Close;
      exit;
    end;
  end;//for
end;

function TC13data.LadeDaten(aID: Integer; aPI: Int64; aAnalyseNr: Integer; aStatus: TStatus; aQuery: TADOQuery): Boolean;
var
  mPara : TParameter;
begin
  try
    aQuery.Close;
    MakeSql(aQuery);
    aQuery.Sql.AddStrings(fWhereSql);

    mPara := aQuery.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := aQuery.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftLargeInt;
      mPara.Value := aPI;
    end;

    mPara := aQuery.Parameters.FindParam('AnalyseNr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aAnalyseNr;
    end;

    mPara := aQuery.Parameters.FindParam('Status');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := cStatus[aStatus];
    end;

    aQuery.Open;
    result := not aQuery.IsEmpty;
  except
    on E:Exception
    do ELadisException.Create('TC13data.LadeDaten'+#13#10+ E.Message);
  end;
end;

function TC13data.LadePI(aPI: Int64): Boolean;
begin
  fWhereSql.Clear;
  PrepPiWhereSql;
  result := LadeDaten(0, // ID
                      aPI,
                      0, // AnalyseNr
                      TStatus.Nicht_Uebernommen, // Wert ist hier nur Dummy
                      qrPI
                      );
end;

procedure TC13data.MakeSql(aQuery: TADOQuery);
begin
  aQuery.Sql.Clear;
  aQuery.Sql.add('select');
  aQuery.Sql.add('ID');
  aQuery.Sql.add(',PI');
  aQuery.Sql.add(',AngelegtAm');
  aQuery.Sql.add(',AngelegtVon');
  aQuery.Sql.add(',Protein');
  aQuery.Sql.add(',Honig');
  aQuery.Sql.add(',Fructose');
  aQuery.Sql.add(',Glucose');
  aQuery.Sql.add(',Disaccharide');
  aQuery.Sql.add(',Trisaccharide');
  aQuery.Sql.add(',Oligosaccharide');
  aQuery.Sql.add(',Delta_F_G');
  aQuery.Sql.add(',Delta_max');
  aQuery.Sql.add(',PRZ_C4_Zucker');
  aQuery.Sql.add(',F_G_Verhältnis');
  aQuery.Sql.add(',DS_Anteil');
  aQuery.Sql.add(',TS_Anteil');
  aQuery.Sql.add(',OS_Anteil');
  aQuery.Sql.add(',Ergebnis');
  aQuery.Sql.add(',Bemerkung');
  aQuery.Sql.add(',GeaendertAm');
  aQuery.Sql.add(',GeaendertVon');
  aQuery.Sql.add(',AnalyseNr');
  aQuery.Sql.add(',Status');
  aQuery.Sql.add(',AI_01');
  aQuery.Sql.add(',AI_02');
  aQuery.Sql.add(',AI_03');
  aQuery.Sql.add('from C13');
  aQuery.Sql.add('where 1=1');
end;

procedure TC13data.PrepAnalyseWhereSql;
begin
  fWhereSql.Add('and AnalyseNr = :AnalyseNr');
end;

procedure TC13data.PrepIdWhereSql;
begin
  fWhereSql.Add('and ID = :ID');
end;

procedure TC13data.PrepPiWhereSql;
begin
  fWhereSql.Add('and PI = :PI');
end;

procedure TC13data.PrepStatusWhereSql;
begin
  fWhereSql.Add('and Status = :Status');
end;

procedure TC13data.PruefeMesswert(const aWertName, aTestWert : string;aPrSatz : PruefType; aMesswertIndex : Integer; aAenderungen : TStrings; const aFormat : string = cWertFormat);
begin
  TMesswert.PruefeMesswert(aWertName,aTestWert,aPrSatz,aMesswertIndex,aAenderungen,aFormat);
end;

procedure TC13data.SendMail(aMail : TStrings);
var
  i : integer;
begin
  qrMail.Close;
  qrMail.open;
  i := 0;
  while not qrMail.eof do
  begin
    aMail.Values[ Format('to%.2d',[i+1])] := qrMail.FieldbyName('Mail').AsString;
    Inc(i);
    qrMail.Next;
  end;
  TEmail.StaticSendeEmailSMTP(aMail);
end;

class procedure TC13data.SendMailEx(aMail : TStrings);
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    mDB.SendMail(aMail);
  finally
    mDB.Free;
  end;
end;

procedure TC13data.SetzeMesswert(const aTestWert : string;var aPrSatz : PruefType; aMesswertIndex : Integer; const aFormat : string = cWertFormat);
begin
  TMesswert.SetzeMesswert(aTestWert,aPrSatz,aMesswertIndex,aFormat);
end;

procedure TC13data.SetzeStatus(aID : Integer; aStatus : TStatus);
begin
  upStatus.Parameters.ParamByName('Status').Value := cStatus[aStatus];
  upStatus.Parameters.ParamByName('ID').Value := aID;
  upStatus.ExecSQL;
end;

class procedure TC13data.SetzeStatusEx(aID : Integer; aStatus : TStatus);
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    mDB.SetzeStatus(aID, aStatus);
  finally
    mDB.Free;
  end;
end;

procedure TC13data.SetzeZusatztext(aID, aTextNrWert, aTextNrIndex: Integer);
var
  mSql: TStringlist;
begin
  if not Math.InRange(aTextNrIndex,1,3) then
    raise Exception.CreateFmt('TC13data.SetzteZusatztext -> aTextNrIndex (%d) ist außerhalb des gültigen Bereichs (1-3)',[aTextNrIndex]);

  mSql := TStringlist.Create;
  try
    mSql.Add('update C13 set');
    case aTextNrIndex of
      1: mSql.Add('AI_01 = :Wert');
      2: mSql.Add('AI_02 = :Wert');
      3: mSql.Add('AI_03 = :Wert');
    end; // case
    mSql.Add('where ID = :ID');

    upStatus.Sql.Clear;
    upStatus.Sql.Assign(mSql);
    upStatus.Parameters.ParamByName('Wert').Value := aTextNrWert;
    upStatus.Parameters.ParamByName('ID').Value := aID;
    upStatus.ExecSQL;
  finally
    mSql.Free;
  end;
end;

class function TC13data.StaticC13FindeAenderungen(aPI : Int64; aPrSatz : PruefType; aAenderungen : TStrings): Integer;
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    if mDb.LadePI(aPI)
    then begin
      mDB.C13PruefeAenderungen(IntToStr(aPI), aPrSatz,aAenderungen);
      { TODO : TC13data.StaticC13FindeAenderungen }
      result := mDB.qrPI.FieldByName('ID').AsInteger;
    end
    else result := 0;
  finally
    mDB.Free;
  end;
end;

class function TC13data.StaticC13Pruefen(aPI : Int64; var aPrSatz : PruefType): Boolean;
var
  mDB : TC13data;
begin
  result := false;
  mDB := TC13data.Create(nil);
  try
    if mDb.LadePI(aPI)
    then result := mDB.C13Pruefen(IntToStr(aPI),aPrSatz)
    else result := false;
  finally
    mDB.Free;
  end;
end;

class function TC13data.StaticFindAnalyseInPI(aPI: Int64; aAnalyseNr: Integer; aStatus: array of TStatus): Integer;
var
  mDB : TC13data;
  I: Integer;
begin
  result := 0;
  mDB := TC13data.Create(nil);
  try
    for I := 0 to Length(aStatus)-1 do
    begin
      result := mDB.FindAnalyseInPI(IntToStr(aPI),aAnalyseNr);
      if(mDB.qrPI.FieldByName('Status').AsString = cStatus[aStatus[i]])
      then break
      else result := 0;
    end;
  finally
    mDB.Free;
  end;
end;

class function TC13data.StaticFindAnalyseInPI_Ex(aPI: Int64; aAnalyseNr: Integer; aStatus: TStatus): Integer;
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    result := 0;
    if mDB.LadePI(aPI)
    then begin
      if((mDB.FindAnalyseInPI(IntToStr(aPI),aAnalyseNr) > 0)
      and(mDb.qrPI.FieldByName('Status').AsString = cStatus[aStatus]))
      then result := mDb.qrPI.FieldByName('ID').AsInteger;
    end;//if
  finally
    mDB.Free;
  end;
end;

//1 Prueft, ob Zusatz-Informationen vorhanden sind.
class function TC13data.StaticFindZusatzInfo(aPI: Int64; aAnalyseNr: Integer): Boolean;
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    result := mDB.FindZusatzInfo(IntToStr(aPI),aAnalyseNr);
  finally
    mDB.Free;
  end;
end;

//1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
class function TC13data.StaticFindZusatzInfo(aPI: Int64; aAnalyseNr: Integer; aZusatzInfoListe: TNummernListe): Boolean;
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    result := mDB.FindZusatzInfo(IntToStr(aPI), aAnalyseNr, aZusatzInfoListe)
  finally
    mDB.Free;
  end;
end;

//1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
class procedure TC13data.StaticSetzeZusatztext(aPI: Int64; aAnalyseNr, aTextNrWert, aTextNrIndex: Integer);
var
  mC13data : TC13data;
  mID : integer;
begin
  mC13data := TC13data.Create(nil);
  try
    mID := mC13data.StaticFindAnalyseInPI(aPI,aAnalyseNr, [TC13Data.TStatus.Nicht_Uebernommen, TC13Data.TStatus.Uebernommen, TC13Data.TStatus.In_Ladis_Geaendert]);
    if (mID < 1)
    then exit;

    mC13data.SetzeZusatztext(mID, aTextNrWert, aTextNrIndex);
  finally
    mC13data.Free;
  end;
end;







end.








