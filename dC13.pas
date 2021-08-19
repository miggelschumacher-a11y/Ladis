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
  private
    const
      cC13EALC_Parameter: array [0..13] of string = ('Protein' ,'Honig','Fructose (F)', 'Glucose (G)', 'Disaccharide', 'Trisaccharide', 'Oligosaccharide', 'Delta d13C (F-G)', 'Delta d13C (max.)', 'Gehalt an C4-Zuckern', 'F/G-Verhältnis', 'Disaccharidanteil','Trisaccharidanteil','Oligosaccharidanteil');
      cWertFormat = '0.00';
    procedure PruefeMesswert(const aWertName, aTestWert : string;aPrSatz : PruefType; aMesswertIndex : Integer; aAenderungen : TStrings; const aFormat : string = cWertFormat);
    procedure SetzeMesswert(const aTestWert : string;var aPrSatz : PruefType; aMesswertIndex : Integer; const aFormat : string = cWertFormat);
  public
    type
      TStatus = (Nicht_Uebernommen, Uebernommen, In_Ladis_Geaendert);
  public
    const
      cStatus: array [TStatus] of string = ('Nicht Uebernommen', 'Uebernommen', 'In_Ladis_Geaendert');
    class function C13FindeAenderungenEx(aPI : Integer; aPrSatz : PruefType; aAenderungen : TStrings): Integer;
    function C13PruefeAenderungen(aPI : LongInt; var aPrSatz : PruefType; aAenderungen : TStrings): Boolean;
    function C13Pruefen(aPI : Integer; var aPrSatz : PruefType): Boolean;
    class function C13PruefenEx(aPI : Integer; var aPrSatz : PruefType): Boolean;
    function FindAnalyseInPI(aPI, aAnalyseNr : Integer; aStatus : TStatus; aClose : Boolean = true): Integer;
    class function FindAnalyseInPI_Ex(aPI, aAnalyseNr : Integer; aStatus : array of TStatus): Integer; overload;
    class function FindAnalyseInPI_Ex(aPI, aAnalyseNr : Integer; aStatus : TStatus): Integer; overload;
    //1 Prueft, ob Zusatz-Informationen vorhanden sind.
    function FindZusatzInfo(aPI, aAnalyseNr: Integer): Boolean; overload;
    //1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
    function FindZusatzInfo(aPI, aAnalyseNr: Integer; aZusatzInfoListe: TNummernListe): Boolean; overload;
    procedure SendMail(aMail : TStrings);
    class procedure SendMailEx(aMail : TStrings);
    procedure SetzeStatus(aID : Integer; aStatus : TStatus);
    class procedure SetzeStatusEx(aID : Integer; aStatus : TStatus);
    //1 Prueft, ob Zusatz-Informationen vorhanden sind.
    class function StaticFindZusatzInfo(aPI, aAnalyseNr: Integer): Boolean; overload; static;
    //1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
    class function StaticFindZusatzInfo(aPI, aAnalyseNr: Integer; aZusatzInfoListe: TNummernListe): Boolean; overload; static;
    procedure SetzeZusatztext(aID, aTextNrWert, aTextNrIndex: Integer);
    class procedure StaticSetzeZusatztext(aPI, aAnalyseNr, aTextNrWert, aTextNrIndex: Integer); static;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion,Calls,Sonstig, TypInfo, Data.FmtBcd, StrUtils, Math;

{$R *.dfm}



{
***************************************************************************************************************************************************************************************************************************************************** TC13data *****************************************************************************************************************************************************************************************************************************************************
}
class function TC13data.C13FindeAenderungenEx(aPI : Integer; aPrSatz : PruefType; aAenderungen : TStrings): Integer;
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    mDB.C13PruefeAenderungen(aPI,aPrSatz,aAenderungen);
    result := mDB.qrPI.FieldByName('ID').AsInteger;
  finally
    mDB.Free;
  end;
end;{ TC13data.C13FindeAenderungenEx }

function TC13data.C13PruefeAenderungen(aPI : LongInt; var aPrSatz : PruefType; aAenderungen : TStrings): Boolean;
var
  i : integer;
  mAnsatz : AnalyseType;
  mBez : string;
begin
  aAenderungen.Clear;
  if (FindAnalyseInPI(aPI,aPrSatz.Analyseart, TStatus.Uebernommen, false) > 0) then
  begin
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
end;{ TC13data.C13PruefeAenderungen }

function TC13data.C13Pruefen(aPI : Integer; var aPrSatz : PruefType): Boolean;
var
  i : integer;
  mAnsatz : AnalyseType;
  mBez : string;
begin
  result := false;
  if (FindAnalyseInPI(aPI,aPrSatz.Analyseart, TStatus.Nicht_Uebernommen, False) > 0) then
  begin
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
end;{ TC13data.C13Pruefen }

class function TC13data.C13PruefenEx(aPI : Integer; var aPrSatz : PruefType): Boolean;
var
  mDB : TC13data;
begin
  result := false;
  mDB := TC13data.Create(nil);
  try
    result := mDB.C13Pruefen(aPI,aPrSatz);
  finally
    mDB.Free;
  end;
end;{ TC13data.C13PruefenEx }

procedure TC13data.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
end;{ TC13data.DBBeforeConnect }

function TC13data.FindAnalyseInPI(aPI, aAnalyseNr : Integer; aStatus : TStatus; aClose : Boolean = true): Integer;

begin
  qrPI.Close;
  qrPI.Parameters.ParamByName('PI').Value := aPI;
  qrPI.Parameters.ParamByName('AnalyseNr').Value := aAnalyseNr;
  qrPI.Parameters.ParamByName('Status').Value := cStatus[aStatus];
  qrPI.Open;
  result := qrPI.FieldByName('ID').AsInteger;
  if aClose then
    qrPI.Close;
end;{ TC13data.FindAnalyseInPI }

class function TC13data.FindAnalyseInPI_Ex(aPI, aAnalyseNr : Integer; aStatus : array of TStatus): Integer;
var
  mDB : TC13data;
  I: Integer;
begin
  result := 0;
  mDB := TC13data.Create(nil);
  try
    for I := 0 to Length(aStatus)-1 do
    begin
      result := mDB.FindAnalyseInPI(aPI,aAnalyseNr,aStatus[i]);
      if result > 0 then
        break;
    end;
  finally
    mDB.Free;
  end;
end;{ TC13data.FindAnalyseInPI_Ex }

class function TC13data.FindAnalyseInPI_Ex(aPI, aAnalyseNr : Integer; aStatus : TStatus): Integer;
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    result := mDB.FindAnalyseInPI(aPI,aAnalyseNr,aStatus);
  finally
    mDB.Free;
  end;
end;{ TC13data.FindAnalyseInPI_Ex }

//1 Prueft, ob Zusatz-Informationen vorhanden sind.
function TC13data.FindZusatzInfo(aPI, aAnalyseNr: Integer): Boolean;
var
  mZusatzInfoListe : TNummernListe;
begin
  mZusatzInfoListe := TNummernListe.Create;
  try
    result := FindZusatzInfo(aPI, aAnalyseNr, mZusatzInfoListe);
  finally
    mZusatzInfoListe.Free;
  end;
end;{ TC13data.FindZusatzInfo }

//1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
function TC13data.FindZusatzInfo(aPI, aAnalyseNr: Integer; aZusatzInfoListe: TNummernListe): Boolean;
var
  mStatus : TStatus;
begin
  result := false;
  aZusatzInfoListe.Clear;
  for mStatus := Low(TStatus) to High(TStatus) do
  begin
    if (mStatus in [TStatus.Nicht_Uebernommen,TStatus.Uebernommen, TStatus.In_Ladis_Geaendert])
    and (FindAnalyseInPI(aPI, aAnalyseNr, mStatus, false ) > 0)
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
end;{ TC13data.FindZusatzInfo }

procedure TC13data.PruefeMesswert(const aWertName, aTestWert : string;aPrSatz : PruefType; aMesswertIndex : Integer; aAenderungen : TStrings; const aFormat : string = cWertFormat);
begin
  TMesswert.PruefeMesswert(aWertName,aTestWert,aPrSatz,aMesswertIndex,aAenderungen,aFormat);
end;{ TC13data.PruefeMesswert }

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
  TEmail.SendeEmailSMTP_Ex(aMail);
end;{ TC13data.SendMail }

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
end;{ TC13data.SendMailEx }

procedure TC13data.SetzeMesswert(const aTestWert : string;var aPrSatz : PruefType; aMesswertIndex : Integer; const aFormat : string = cWertFormat);
begin
  TMesswert.SetzeMesswert(aTestWert,aPrSatz,aMesswertIndex,aFormat);
end;{ TC13data.SetzeMesswert }

procedure TC13data.SetzeStatus(aID : Integer; aStatus : TStatus);
begin
  upStatus.Parameters.ParamByName('Status').Value := cStatus[aStatus];
  upStatus.Parameters.ParamByName('ID').Value := aID;
  upStatus.ExecSQL;
end;{ TC13data.SetzeStatus }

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
end;{ TC13data.SetzeStatusEx }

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
end;{ TC13data.SetzeStatus }


class procedure TC13data.StaticSetzeZusatztext(aPI, aAnalyseNr, aTextNrWert, aTextNrIndex: Integer);
var
  mC13data : TC13data;
  mID : integer;
begin
  mC13data := TC13data.Create(nil);
  try
    mID := mC13data.FindAnalyseInPI_Ex(aPI,aAnalyseNr, [TC13Data.TStatus.Nicht_Uebernommen, TC13Data.TStatus.Uebernommen, TC13Data.TStatus.In_Ladis_Geaendert]);
    if (mID < 1) then
      exit;

    mC13data.SetzeZusatztext(mID, aTextNrWert, aTextNrIndex);
  finally
    mC13data.Free;
  end;
end;


//1 Prueft, ob Zusatz-Informationen vorhanden sind.
class function TC13data.StaticFindZusatzInfo(aPI, aAnalyseNr: Integer): Boolean;
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    result := mDB.FindZusatzInfo(aPI, aAnalyseNr);
  finally
    mDB.Free;
  end;
end;{ TC13data.StaticFindZusatzInfo }

//1 Prueft, ob Zusatz-Informationen vorhanden sind und gibt diese gegebenfalls in "aZusatzInfoListe" zurueck.
class function TC13data.StaticFindZusatzInfo(aPI, aAnalyseNr: Integer; aZusatzInfoListe: TNummernListe): Boolean;
var
  mDB : TC13data;
begin
  mDB := TC13data.Create(nil);
  try
    result := mDB.FindZusatzInfo(aPI, aAnalyseNr, aZusatzInfoListe);
  finally
    mDB.Free;
  end;
end;{ TC13data.StaticFindZusatzInfo }





end.
