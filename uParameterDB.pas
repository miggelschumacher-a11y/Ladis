unit uParameterDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uStringlistEx, uPruefsatzPara, Datasnap.DBClient,
  JvMemoryDataset;

type
  TKundeParaStatus = ( kpsExistiert, kpsGeloescht );
  TPatchParaType = ( pptNummer, pptName);

  TParameterDB = class(TInterfacedObject)
  private
    fInfo: TStringList;
    fMsgWin: THandle;
    procedure MakeParaSql;
    procedure MakeTeilSql;
    procedure SetParaQueryBezeichnung(aQuery: TADOQuery; const aBezeichnung: string);
    procedure SetParaQueryKundeNummer(aQuery: TADOQuery; aKundeNr: Integer);
    procedure SetParaQueryNurTextID(aQuery: TADOQuery; aNurTextID: Boolean);
    procedure SetParaQueryMaxWertGelb(aQuery: TADOQuery; const aWert: Double);
    procedure SetParaQueryMaxWertGruen(aQuery: TADOQuery; const aWert: Double);
    procedure SetParaQueryMaxWertNB(aQuery: TADOQuery; const aWert: Double);
    procedure SetParaQueryMaxWertNN(aQuery: TADOQuery; const aWert: Double);
    procedure SetParaQueryNummer(aQuery: TADOQuery; aNummer: Integer);
    procedure fdsKundenParaNurTextIDGetText(Sender: TField; var Text: string; DisplayText: Boolean);
  protected
    fDB: TADOConnection;
    fdsKundenPara: TJvMemoryData;
    fKundeParaSelectSql: TStringList;
    fqKundePara: TADOQuery;
    fqTeil: TADOQuery;
    fTeilSelectSql: TStringList;
    fTeilWhereSql: TStringList;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    function CommitToDB(aKundeNr: Integer; aInfo: TStringlistEx): Boolean;
    procedure LadeKundenPara(aKundeNr: Integer; aDatasource: TDataSource);
    procedure LadeLadisParaDB(aDatasource: TDataSource);
    function LadePara(aKundeNr: Integer; aDatasource: TDataSource = nil): Boolean; overload;
    function LadePara(const aParameterBez: string; aKundeNr: Integer; out aPatchValue: string; aPatchParaType: TPatchParaType): Boolean; overload;
    function LadePara(const aParameterBez, aMaxWertGruen, aMaxWertGelb, aMaxWertNN, aMaxWertNB: string; aKundeNr: Integer; out aPatchValue: string; aPatchParaType: TPatchParaType): Boolean; overload;
    function PruefePara(aParameterListe: TStringList; aPruefsatzPara: TPruefsatzPara; aInfo: TStringList; aKundeNr: Integer; aPatchParaType: TPatchParaType): Boolean;
    function SaveParameter(const aBezeichnung: string; aNummer, aKundeNr: Integer): Boolean;
    procedure SetFilter(aParaNummer: Integer);
    class function StaticPruefeKunde(const aConnectionString: string; aParameterListe: TStringList; aPruefsatzPara: TPruefsatzPara; aInfo: TStringList; aKundeNr: Integer; aPatchParaType: TPatchParaType): Boolean; overload; static;
    class function StaticSuche(const aConnectionString: string; aNummer, aKundeNr: Integer): Boolean; overload; static;
    function SuchePara(aNummer, aKundeNr: Integer): Boolean; overload;
    procedure UebernehmeParameter(aParameterListe, aFehler: TStringlistEx);
    property Info: TStringList read fInfo;
    property MsgWin: THandle read fMsgWin write fMsgWin;
  end;


implementation

uses
  Variants,Calls,Sonstig, uPruefParaConst;

{
*************************************************************************************************************************************************************************************************************************************************** TParameterDB ***************************************************************************************************************************************************************************************************************************************************
}
constructor TParameterDB.Create(const aConnectionString: string);
begin
  inherited Create;
  fDB := TADOConnection.Create(nil);
  fDB.ConnectionString := aConnectionString;
  fDB.LoginPrompt := false;

  fqKundePara := TADOQuery.Create(nil);
  fqKundePara.Connection := fDB;
  fqKundePara.Prepared := true;

  fInfo := TStringlist.Create;
  fKundeParaSelectSql := TStringlist.Create;
  fKundeParaSelectSql.Add('select');
  fKundeParaSelectSql.Add(' ID');
  fKundeParaSelectSql.Add(',Bezeichnung');
  fKundeParaSelectSql.Add(',Nummer KundeParaNr');
  fKundeParaSelectSql.Add(',KundeNummer');
  fKundeParaSelectSql.Add(',RefBezeichnungD');
  fKundeParaSelectSql.Add(',RefMaxWertNB');
  fKundeParaSelectSql.Add(',RefMaxWertNN');
  fKundeParaSelectSql.Add(',RefMaxWertGruen');
  fKundeParaSelectSql.Add(',RefMaxWertGelb');
  fKundeParaSelectSql.Add(',NurTextID');
  fKundeParaSelectSql.Add(',KundeBezeichnung');
  fKundeParaSelectSql.Add('from ParaLadisKunde_V');
  fKundeParaSelectSql.Add('where 1=1');

  fTeilSelectSql:= TStringlist.Create;
  // MS 25.06.2020
  // Tabellen sind in der Test-DB nicht vorhanden.
  fTeilSelectSql.Add('select');
  fTeilSelectSql.Add(' HerkunftNr');
  fTeilSelectSql.Add(',HerkunftBez');
  fTeilSelectSql.Add(',BezeichnungD');
  fTeilSelectSql.Add(',MaxWertGruen');
  fTeilSelectSql.Add(',MaxWertGelb');
  fTeilSelectSql.Add(',MaxWertNb');
  fTeilSelectSql.Add(',MaxWertNn');
  fTeilSelectSql.Add(',Herkunft');
  fTeilSelectSql.Add('from(');
  fTeilSelectSql.Add('	select');
  fTeilSelectSql.Add('  	 ''Analyse '' + CONVERT(varchar(10), Analyseart) HerkunftNr');
  fTeilSelectSql.Add('  	,defana.Oberbegriff HerkunftBez');
  fTeilSelectSql.Add('  	,BezeichnungD');
  fTeilSelectSql.Add('		,MaxWertGruen');
  fTeilSelectSql.Add('		,MaxWertGelb');
  fTeilSelectSql.Add('		,MaxWertNb');
  fTeilSelectSql.Add('		,MaxWertNn');
  fTeilSelectSql.Add('		,''Teil'' ''Herkunft''');
  fTeilSelectSql.Add('		 from [LadisInSQL].[dbo].[teil]');
  fTeilSelectSql.Add('		 join [LadisInSQL].[dbo].[defana]  on defana.Nummer = teil.Analyseart');
  fTeilSelectSql.Add('		where 1=1');
  fTeilSelectSql.Add('		and teil.FixListeNr <= 0');
  fTeilSelectSql.Add('		and Isnull(BezeichnungD, '' '') <> '' ''');
  fTeilSelectSql.Add('	union');
  fTeilSelectSql.Add('select');
  fTeilSelectSql.Add('    ''Analyse/FixListe '' + CONVERT(varchar(10), Analyseart) +''/''+ CONVERT(varchar(4), teil.FixListeNr) HerkunftNr');
  fTeilSelectSql.Add('    ,Liste HerkunftBez');
  fTeilSelectSql.Add('    ,TextD');
  fTeilSelectSql.Add('    ,Vorgaben_MaxWertGruen');
  fTeilSelectSql.Add('    ,Vorgaben_MaxWertGelb');
  fTeilSelectSql.Add('    ,Vorgaben_MaxWertNb');
  fTeilSelectSql.Add('    ,Vorgaben_MaxWertNn');
  fTeilSelectSql.Add('    ,''Fix-Liste '' + CONVERT(varchar(4), teil.FixListeNr) Herkunft');
  fTeilSelectSql.Add('from ladisinsql.dbo.teil');
  fTeilSelectSql.Add('join ladisinsql.dbo.defana on defana.Nummer = teil.Analyseart');
  fTeilSelectSql.Add('join ladisinsql.dbo.fixpara on fixpara.nummer = teil.FixListeNr');
  fTeilSelectSql.Add('where 1=1');
  fTeilSelectSql.Add('and teil.FixListeNr > 0');
  fTeilSelectSql.Add('	union');
  fTeilSelectSql.Add('	SELECT');
  fTeilSelectSql.Add('	     ''Fix-Liste '' + CONVERT(varchar(4),Nummer) HerkunftNr');
  fTeilSelectSql.Add('	    ,Liste HerkunftBez');
  fTeilSelectSql.Add('	    ,TextD');
  fTeilSelectSql.Add('		  ,Vorgaben_MaxWertGruen');
  fTeilSelectSql.Add('		  ,Vorgaben_MaxWertGelb');
  fTeilSelectSql.Add('		  ,Vorgaben_MaxWertNb');
  fTeilSelectSql.Add('		  ,Vorgaben_MaxWertNn');
  fTeilSelectSql.Add('		  ,''FixPara''');
  fTeilSelectSql.Add('	  FROM LadisInSQL.dbo.fixpara');
  fTeilSelectSql.Add('      where 1=1');
  fTeilSelectSql.Add('		and Isnull(TextD, '' '') <> '' ''');
  fTeilSelectSql.Add(') p');

  fTeilWhereSql := TStringlist.Create;
  fTeilWhereSql.Add('where 1=1');
//  LadisSaveToFile(fTeilSelectSql);

  fqTeil := TADOQuery.Create(nil);
  fqTeil.Connection := fDB;
  fqTeil.Prepared := true;

  fdsKundenPara := TJvMemoryData.Create(nil);
  fdsKundenPara.Close;
  fdsKundenPara.FieldDefs.Clear;
  fdsKundenPara.FieldDefs.Add('ID',ftInteger);
  fdsKundenPara.FieldDefs.Add('Zeile',ftInteger);
  fdsKundenPara.FieldDefs.Add('Bezeichnung',ftString, 45);
  fdsKundenPara.FieldDefs.Add('LadisBezeichnung',ftString, 45);
  fdsKundenPara.FieldDefs.Add('KundeBezeichnung',ftString, 45);
  fdsKundenPara.FieldDefs.Add('MaxWertGruen',ftString, 30);
  fdsKundenPara.FieldDefs.Add('MaxWertGelb',ftString, 30);
  fdsKundenPara.FieldDefs.Add('MaxWertNB',ftString, 30);
  fdsKundenPara.FieldDefs.Add('MaxWertNN',ftString, 30);
  fdsKundenPara.FieldDefs.Add('KundeParaNr', ftString, 15);
  fdsKundenPara.FieldDefs.Add('KundeNummer', ftInteger);
  fdsKundenPara.FieldDefs.Add('Status', ftInteger);
  fdsKundenPara.FieldDefs.Add('NurTextID', ftInteger);
//  fdsKundenPara.KeyFieldNames := 'Bezeichnung';
  SetFilter(0);
  fdsKundenPara.Filtered := true;
  fdsKundenPara.Open;
  fdsKundenPara.FieldByName('NurTextID').OnGetText := fdsKundenParaNurTextIDGetText;
end;

destructor TParameterDB.Destroy;
begin
  fdsKundenPara.Free;
  fqTeil.Free;
  fTeilSelectSql.Free;
  fTeilWhereSql.Free;
  fKundeParaSelectSql.Free;
  fqKundePara.Free;
  fDB.Free;
  inherited Destroy;
end;

function TParameterDB.CommitToDB(aKundeNr: Integer; aInfo: TStringlistEx): Boolean;
var
  mFehler: TStringlistEx;
  mAnzGeaendertOderNeu: integer;
  mAnzGeloescht: integer;
  mZeile: integer;
begin
  result := true;
  mAnzGeloescht := 0;
  mAnzGeaendertOderNeu := 0;
  mZeile := 0;
  fdsKundenPara.AfterPost := nil;
  aInfo.Clear;
  LadePara(aKundeNr);
  fdsKundenPara.DisableControls;
  mFehler := TStringlistEx.Create;
  try
    // Eventuell gelöschte sichtbar machen
    fdsKundenPara.Filtered := false;
    fdsKundenPara.First;
    while not fdsKundenPara.Eof do
    begin
      try
        // fdsKundenPara ist ein TClientDataset.
        // Beim Löschen im Browser werden die Datensätze nicht gelöscht,
        // sondern mit dem Status "TKundeParaStatus.kpsGeloescht" versehen und im Dataset gefiltert.
        // Da diese Zeilen also nicht sichtbar sind, wird mZeile auch nicht hochgezaehlt.
        if(TKundeParaStatus(fdsKundenPara.FieldByName('Status').AsInteger) <> TKundeParaStatus.kpsGeloescht) then
          Inc(mZeile);

        if (fdsKundenPara.FieldByName('KundeParaNr').AsString = '')then
          raise Exception.CreateFmt('Zeile %d -> Kunden-Parameter ist nicht gesetzt!',[mZeile]);

        if (fdsKundenPara.FieldByName('ID').AsInteger = 0) then
          fqKundePara.Insert
        else
        begin
          if not fqKundePara.Locate('ID',fdsKundenPara.FieldByName('ID').AsInteger,[]) then
            raise Exception.CreateFmt('Zeile %d -> Konnte Kunden-Parameter nicht in DB-Dataset finden!',[mZeile]);

          if(TKundeParaStatus(fdsKundenPara.FieldByName('Status').AsInteger) = TKundeParaStatus.kpsGeloescht) then
          begin
            fqKundePara.Delete;
            fdsKundenPara.Delete;
            Inc(mAnzGeloescht);
            continue;
          end;

          if  (fqKundePara['Bezeichnung'] = fdsKundenPara.FieldByName('LadisBezeichnung').AsString)
          and (fqKundePara['KundeBezeichnung'] = fdsKundenPara.FieldByName('KundeBezeichnung').AsString)
          and (fqKundePara['KundeParaNr'] = fdsKundenPara.FieldByName('KundeParaNr').AsString)
          and (fqKundePara['KundeNummer'] = fdsKundenPara.FieldByName('KundeNummer').AsInteger)
          and (fqKundePara['RefBezeichnungD'] = fdsKundenPara.FieldByName('LadisBezeichnung').AsString)
          and (fqKundePara['RefMaxWertNB'] = fdsKundenPara.FieldByName('MaxWertNB').AsFloat)
          and (fqKundePara['RefMaxWertNN'] = fdsKundenPara.FieldByName('MaxWertNN').AsFloat)
          and (fqKundePara['RefMaxWertGruen'] = fdsKundenPara.FieldByName('MaxWertGruen').AsFloat)
          and (fqKundePara['RefMaxWertGelb'] = fdsKundenPara.FieldByName('MaxWertGelb').AsFloat)
          and (fqKundePara['NurTextID'] = fdsKundenPara.FieldByName('NurTextID').AsInteger) then
          begin
            fdsKundenPara.Next;
            continue;
          end;

          fqKundePara.Edit;
        end;

        fqKundePara['KundeBezeichnung'] := fdsKundenPara.FieldByName('KundeBezeichnung').AsString;
        fqKundePara['Bezeichnung'] := fdsKundenPara.FieldByName('LadisBezeichnung').AsString;
        fqKundePara['KundeParaNr'] := fdsKundenPara.FieldByName('KundeParaNr').AsString;
        fqKundePara['KundeNummer'] := fdsKundenPara.FieldByName('KundeNummer').AsInteger;
        fqKundePara['RefBezeichnungD'] := fdsKundenPara.FieldByName('LadisBezeichnung').AsString;
        fqKundePara['RefMaxWertNB'] := fdsKundenPara.FieldByName('MaxWertNB').AsFloat;
        fqKundePara['RefMaxWertNN'] := fdsKundenPara.FieldByName('MaxWertNN').AsFloat;
        fqKundePara['RefMaxWertGruen'] := fdsKundenPara.FieldByName('MaxWertGruen').AsFloat;
        fqKundePara['RefMaxWertGelb'] := fdsKundenPara.FieldByName('MaxWertGelb').AsFloat;
        fqKundePara['NurTextID'] := fdsKundenPara.FieldByName('NurTextID').AsInteger;
        fqKundePara.Post;

        if (fdsKundenPara['ID'] <> fqKundePara.FieldByName('ID').AsInteger) then
        begin
          fdsKundenPara.Edit;
          fdsKundenPara['ID'] := fqKundePara.FieldByName('ID').AsInteger;
          fdsKundenPara.Post;
        end;

        Inc(mAnzGeaendertOderNeu);
      except
        on E: Exception do
        begin
          if (Pos('IDX_02', E.Message) > 0) then
          begin
            mFehler.Add(Format('Zeile %d -> Parameter-Nummer %d ist schon vergeben!',[mZeile,fdsKundenPara.FieldByName('KundeParaNr').AsInteger]))
          end
          else
            mFehler.Add(E.Message);

          fqKundePara.Cancel;
          result := false;
        end;
      end;

      fdsKundenPara.Next;
    end; //while

    if (mAnzGeaendertOderNeu = 0) then
      aInfo.Add('Es wurde kein Parameter eingetragen oder geändert!')
    else
      aInfo.Add(Format('Es wurden %d Parameter eingetragen oder geändert!', [mAnzGeaendertOderNeu]));

    if (mAnzGeloescht > 0)then
      aInfo.Add(Format('Es wurden %d Parameter gelöscht!', [mAnzGeloescht]));


    if(mFehler.Count > 0)then
    begin
      aInfo.Add('------------------------');
      aInfo.AddStrings(mFehler);
    end;
  finally
    mFehler.Free;
    fdsKundenPara.Filtered := true;
    fdsKundenPara.EnableControls;
  end;
end;

procedure TParameterDB.fdsKundenParaNurTextIDGetText(Sender: TField; var Text: string; DisplayText: Boolean);
begin
  Text := '';
end;

procedure TParameterDB.LadeKundenPara(aKundeNr: Integer; aDatasource: TDataSource);
var
  mAnz : integer;
begin
  mAnz := 0;
  fdsKundenPara.DisableControls;
  fdsKundenPara.EmptyTable;
  aDatasource.DataSet := fdsKundenPara;

  fqKundePara.Close;
  fqKundePara.SQL.Clear;
  fqKundePara.Parameters.Clear;
  fqKundePara.SQL.AddStrings(fKundeParaSelectSql);
  SetParaQueryKundeNummer(fqKundePara, aKundeNr);
  fqKundePara.Open;
  while not fqKundePara.Eof do
  begin
    Inc(mAnz);
    fdsKundenPara.Insert;
    fdsKundenPara['ID'] := fqKundePara.FieldByName('ID').AsInteger;
    fdsKundenPara['Bezeichnung'] := fqKundePara.FieldByName('Bezeichnung').AsString;
    fdsKundenPara['KundeBezeichnung'] := fqKundePara.FieldByName('KundeBezeichnung').AsString;
    fdsKundenPara['KundeParaNr'] := fqKundePara.FieldByName('KundeParaNr').AsString;
    fdsKundenPara['KundeNummer'] := fqKundePara.FieldByName('KundeNummer').AsInteger;
    fdsKundenPara['LadisBezeichnung'] := fqKundePara.FieldByName('RefBezeichnungD').AsString;
    fdsKundenPara['MaxWertNB'] := fqKundePara.FieldByName('RefMaxWertNB').AsFloat;
    fdsKundenPara['MaxWertNN'] := fqKundePara.FieldByName('RefMaxWertNN').AsFloat;
    fdsKundenPara['MaxWertGelb'] := fqKundePara.FieldByName('RefMaxWertGelb').AsFloat;
    fdsKundenPara['MaxWertGruen'] := fqKundePara.FieldByName('RefMaxWertGruen').AsFloat;
    fdsKundenPara['Status'] := Integer(TKundeParaStatus.kpsExistiert);

    if(fqKundePara.FieldByName('NurTextID').AsInteger = 1)
    then fdsKundenPara['NurTextID'] := 1
    else fdsKundenPara['NurTextID'] := 0;

    fdsKundenPara.Post;
    fqKundePara.Next;

    if( mAnz mod 50 = 0)then
    begin
      fdsKundenPara.EnableControls;
      fdsKundenPara.Last;
      Application.ProcessMessages;
      fdsKundenPara.DisableControls;
    end;
  end;
  fdsKundenPara.SortOnFields('Bezeichnung');
  fdsKundenPara.First;
  fdsKundenPara.EnableControls;
end;

procedure TParameterDB.LadeLadisParaDB(aDatasource: TDataSource);
begin
  MakeTeilSql();
//  fqTeil.SQL.SaveToFile('sql.txt');
  fqTeil.Close;
  fqTeil.Open;
  aDatasource.DataSet := fqTeil;
end;

function TParameterDB.LadePara(aKundeNr: Integer; aDatasource: TDataSource = nil): Boolean;
begin
  if Assigned(aDatasource)then
     aDatasource.Dataset := fdsKundenPara;

  fqKundePara.Close;
  fqKundePara.SQL.Clear;
  fqKundePara.Parameters.Clear;
  fqKundePara.SQL.AddStrings(fKundeParaSelectSql);
  SetParaQueryKundeNummer(fqKundePara,aKundeNr);
//  LadisSaveToFile(fqKundePara.sql);
  fqKundePara.Open;
  result := not fqKundePara.IsEmpty;
end;

function TParameterDB.LadePara(const aParameterBez: string; aKundeNr: Integer; out aPatchValue: string; aPatchParaType: TPatchParaType): Boolean;
begin
  aPatchValue := '';
  fqKundePara.Close;
  fqKundePara.SQL.Clear;
  fqKundePara.Parameters.Clear;
  fqKundePara.SQL.AddStrings(fKundeParaSelectSql);
  SetParaQueryBezeichnung(fqKundePara,aParameterBez);
  SetParaQueryKundeNummer(fqKundePara,aKundeNr);
  SetParaQueryNurTextID(fqKundePara,true);
//  LadisSaveToFile(fqKundePara.sql);
  fqKundePara.Prepared := true;
  fqKundePara.Open;
  if (not fqKundePara.IsEmpty) then
  begin
    if(aPatchParaType = pptNummer)
    then aPatchValue := fqKundePara.FieldByName('KundeParaNr').AsString
    else aPatchValue := fqKundePara.FieldByName('KundeBezeichnung').AsString;
    result := true;
  end
  else
    result := false;
end;

function TParameterDB.LadePara(const aParameterBez, aMaxWertGruen, aMaxWertGelb, aMaxWertNN, aMaxWertNB: string; aKundeNr: Integer; out aPatchValue: string; aPatchParaType: TPatchParaType): Boolean;
begin
  aPatchValue := '';
  fqKundePara.Close;
  fqKundePara.SQL.Clear;
  fqKundePara.Parameters.Clear;
  fqKundePara.SQL.AddStrings(fKundeParaSelectSql);

  SetParaQueryKundeNummer(fqKundePara,aKundeNr);
  SetParaQueryBezeichnung(fqKundePara,aParameterBez);
  SetParaQueryMaxWertNB(fqKundePara, ValR(aMaxWertNB));
  SetParaQueryMaxWertGelb(fqKundePara,ValR(aMaxWertGelb));
  SetParaQueryMaxWertNN(fqKundePara,ValR(aMaxWertNN));
  SetParaQueryMaxWertGruen(fqKundePara,ValR(aMaxWertGruen));

  fqKundePara.Prepared := true;

// fqKundePara.SQL.SaveToFile('sql.txt');

  fqKundePara.Open;
  if (not fqKundePara.IsEmpty)
  then begin
    if(aPatchParaType = pptNummer)
    then aPatchValue := fqKundePara.FieldByName('KundeParaNr').AsString
    else aPatchValue := fqKundePara.FieldByName('KundeBezeichnung').AsString;
    result := true;
  end
  else result := false;
end;

procedure TParameterDB.MakeParaSql;
begin
  fqKundePara.Close;
  fqKundePara.SQL.Clear;
  fqKundePara.Parameters.Clear;
  fqKundePara.SQL.AddStrings(fKundeParaSelectSql);
end;

procedure TParameterDB.MakeTeilSql;
begin
  fqTeil.Close;
  fqTeil.SQL.Clear;
  fqTeil.SQL.AddStrings(fTeilSelectSql);
  fqTeil.SQL.AddStrings(fTeilWhereSql);
end;

function TParameterDB.PruefePara(aParameterListe: TStringList; aPruefsatzPara: TPruefsatzPara; aInfo: TStringList; aKundeNr: Integer; aPatchParaType: TPatchParaType): Boolean;
var
  I: Integer;
  mParameter : TStringlistEx;
  mPatchValue: string;
begin
  result := true;
  for I := 0 to aParameterListe.Count-1 do
  begin
    { DONE: MS 02.07.2020
       Der Parametername reicht bei Apisol nicht für die Prüfung
    }
    mParameter := TStringlistEx(aParameterListe.Objects[i]);
    // Zuerst den Parameter mit Parameter-Bezeichnung, KundeNr und Werten suchen.
    if LadePara(Trim(aParameterListe[i]),
                Trim(mParameter.Values[TPruefParaConst.MaxWertGruen]),
                Trim(mParameter.Values[TPruefParaConst.MaxWertGelb]),
                Trim(mParameter.Values[TPruefParaConst.MaxWertNN]),
                Trim(mParameter.Values[TPruefParaConst.MaxWertNB]),
                aKundeNr,
                mPatchValue,
                aPatchParaType)
    // Falls nichts gefunden wurde, mit Parameter-Bezeichnung und KundeNr suchen.
    or LadePara(Trim(aParameterListe[i]),
                aKundeNr,
                mPatchValue,
                aPatchParaType)then
    begin
      // Der Parameter wurde gefunden.
      // Wenn der Parametername gepatched werden soll, es aber keinen speziellen
      // Patch-Eintrag für den Parameter gibt, wird der Parameter Name aus Ladis v^erwendet.
      if((aPatchParaType = TPatchParaType.pptName)
      and(Trim(mPatchValue) = ''))
      then begin
        result := false;
        exit;
      end;

      aPruefsatzPara.SetPatchValue(aParameterListe[i], mPatchValue);
    end
    else
    begin
      aInfo.Add(Format('Parameter: "%s" nicht gefunden!',[aParameterListe[i]]));
      result := false;
    end;
  end;// for
end;

function TParameterDB.SaveParameter(const aBezeichnung: string; aNummer, aKundeNr: Integer): Boolean;
begin
  try
//    LadePara(aParameterListe: TStringList; aKundeNr: Integer);
//    fKundeParaSelectSql
//    LadePara(aBezeichnung, aKundeNr);
//
//    if fqPara.IsEmpty then
//      fqPara.Insert
//    else
//      fqPara.Edit;
//
//    fqPara['Bezeichnung'] := aBezeichnung;
//    fqPara['Nummer'] := aNummer;
//    fqPara['KundeNummer'] := aKundeNr;
//    fqPara.Post;

    fKundeParaSelectSql.Add('select');
    fKundeParaSelectSql.Add(' ID');
    fKundeParaSelectSql.Add(',Bezeichnung');
    fKundeParaSelectSql.Add(',Nummer KundeParaNr');
    fKundeParaSelectSql.Add(',KundeNummer');
    fKundeParaSelectSql.Add(',RefBezeichnungD');
    fKundeParaSelectSql.Add(',RefMaxWertNB');
    fKundeParaSelectSql.Add(',RefMaxWertNN');
    fKundeParaSelectSql.Add(',RefMaxWertGruen');
    fKundeParaSelectSql.Add(',RefMaxWertGelb');
    fKundeParaSelectSql.Add('from ParaLadisKunde_V');

    result := true;
  except
    on E: Exception do
    begin
      result := false;
      Info.Add('Fehler in "TParameterDB.SaveParameter"');
      Info.Add(E.Message);
    end;
  end;
end;

procedure TParameterDB.SetFilter(aParaNummer: Integer);
begin
  fdsKundenPara.DisableControls;
  try
    fdsKundenPara.Filter := Format('(Status = %d)',[Integer(TKundeParaStatus.kpsExistiert)]);
    if(aParaNummer > 0)then
    begin
      fdsKundenPara.Filter := Format('and (KundeParaNr = %d)',[aParaNummer]);
    end;

  finally
    fdsKundenPara.EnableControls;
  end;
end;

procedure TParameterDB.SetParaQueryBezeichnung(aQuery: TADOQuery; const aBezeichnung: string);
begin
  aQuery.SQL.Add('and RefBezeichnungD = :RefBezeichnungD');
  aQuery.Parameters.ParamByName('RefBezeichnungD').DataType := ftString;
  aQuery.Parameters.ParamByName('RefBezeichnungD').Direction := pdInput;
  aQuery.Parameters.ParamByName('RefBezeichnungD').Value := aBezeichnung;
end;

procedure TParameterDB.SetParaQueryKundeNummer(aQuery: TADOQuery; aKundeNr: Integer);
begin
  aQuery.SQL.Add('and KundeNummer = :KundeNummer');
  aQuery.Parameters.ParamByName('KundeNummer').DataType := ftInteger;
  aQuery.Parameters.ParamByName('KundeNummer').Direction := pdInput;
  aQuery.Parameters.ParamByName('KundeNummer').Value := aKundeNr;
end;

procedure TParameterDB.SetParaQueryMaxWertGelb(aQuery: TADOQuery; const aWert: Double);
begin
  aQuery.SQL.Add('and RefMaxWertGelb = :RefMaxWertGelb');
  aQuery.Parameters.ParamByName('RefMaxWertGelb').DataType := ftFloat;
  aQuery.Parameters.ParamByName('RefMaxWertGelb').Direction := pdInput;
  aQuery.Parameters.ParamByName('RefMaxWertGelb').Value := aWert;
end;

procedure TParameterDB.SetParaQueryMaxWertGruen(aQuery: TADOQuery; const aWert: Double);
begin
  aQuery.SQL.Add('and RefMaxWertGruen = :RefMaxWertGruen');
  aQuery.Parameters.ParamByName('RefMaxWertGruen').DataType := ftFloat;
  aQuery.Parameters.ParamByName('RefMaxWertGruen').Direction := pdInput;
  aQuery.Parameters.ParamByName('RefMaxWertGruen').Value := aWert;
end;

procedure TParameterDB.SetParaQueryMaxWertNB(aQuery: TADOQuery; const aWert: Double);
begin
  aQuery.SQL.Add('and RefMaxWertNB = :RefMaxWertNB');
  aQuery.Parameters.ParamByName('RefMaxWertNB').DataType := ftFloat;
  aQuery.Parameters.ParamByName('RefMaxWertNB').Direction := pdInput;
  aQuery.Parameters.ParamByName('RefMaxWertNB').Value := aWert;
end;

procedure TParameterDB.SetParaQueryMaxWertNN(aQuery: TADOQuery; const aWert: Double);
begin
  aQuery.SQL.Add('and RefMaxWertNN = :RefMaxWertNN');
  aQuery.Parameters.ParamByName('RefMaxWertNN').DataType := ftFloat;
  aQuery.Parameters.ParamByName('RefMaxWertNN').Direction := pdInput;
  aQuery.Parameters.ParamByName('RefMaxWertNN').Value := aWert;
end;

procedure TParameterDB.SetParaQueryNummer(aQuery: TADOQuery; aNummer: Integer);
begin
  aQuery.SQL.Add('and KundeParaNr = :KundeParaNr');
  aQuery.Parameters.ParamByName('KundeParaNr').DataType := ftInteger;
  aQuery.Parameters.ParamByName('KundeParaNr').Direction := pdInput;
  aQuery.Parameters.ParamByName('KundeParaNr').Value := aNummer;
end;

procedure TParameterDB.SetParaQueryNurTextID(aQuery: TADOQuery; aNurTextID: Boolean);
begin
  aQuery.SQL.Add('and NurTextID = :NurTextID');
  aQuery.Parameters.ParamByName('NurTextID').DataType := ftInteger;
  aQuery.Parameters.ParamByName('NurTextID').Direction := pdInput;
  aQuery.Parameters.ParamByName('NurTextID').Value := Integer(aNurTextID);
end;

class function TParameterDB.StaticPruefeKunde(const aConnectionString: string; aParameterListe: TStringList; aPruefsatzPara: TPruefsatzPara; aInfo: TStringList; aKundeNr: Integer; aPatchParaType: TPatchParaType): Boolean;
var
  mParaDB : TParameterDB;
begin
  mParaDB := TParameterDB.Create(aConnectionString);
  try
    result := mParaDB.PruefePara(aParameterListe,aPruefsatzPara, aInfo, aKundeNr, aPatchParaType);
  finally
    mParaDB.Free;
  end;
end;

class function TParameterDB.StaticSuche(const aConnectionString: string; aNummer, aKundeNr: Integer): Boolean;
var
  mParaDB : TParameterDB;
begin
  mParaDB := TParameterDB.Create(aConnectionString);
  try
    result := mParaDB.SuchePara(aNummer, aKundeNr);
  finally
    mParaDB.Free;
  end;
end;

function TParameterDB.SuchePara(aNummer, aKundeNr: Integer): Boolean;
begin
  fqKundePara.SQL.Clear;
  fqKundePara.SQL.AddStrings(fKundeParaSelectSql);
  fqKundePara.SQL.Add('where 1=1');
  SetParaQueryNummer(fqKundePara,aNummer);
  SetParaQueryKundeNummer(fqKundePara,aKundeNr);
  fqKundePara.Open;
  result := not fqKundePara.IsEmpty;
end;

procedure TParameterDB.UebernehmeParameter(aParameterListe, aFehler: TStringlistEx);
var
  mOrgKeyFieldNames : string;
  mID : Integer;
  mFloatDummy : Extended;
begin
  fdsKundenPara.DisableControls;
  mOrgKeyFieldNames := fdsKundenPara.KeyFieldNames;
  try
    mID := ValI(aParameterListe.Values['ID']);
    if not fdsKundenPara.Locate('LadisBezeichnung;MaxWertGruen;MaxWertGelb;MaxWertNB;MaxWertNN',
                            VarArrayOf([Trim(aParameterListe.Values['LadisBezeichnung']),
                                        Trim(aParameterListe.Values['MaxWertGruen']),
                                        Trim(aParameterListe.Values['MaxWertGelb']),
                                        Trim(aParameterListe.Values['MaxWertNB']),
                                        Trim(aParameterListe.Values['MaxWertNN'])
                                         ]),[]) then
    begin
      fdsKundenPara.Insert;
      fdsKundenPara['LadisBezeichnung'] := Trim(aParameterListe.Values['LadisBezeichnung']);
      fdsKundenPara['Bezeichnung'] := Trim(aParameterListe.Values['Bezeichnung']);
      fdsKundenPara['KundeBezeichnung'] := Trim(aParameterListe.Values['KundeBezeichnung']);
      fdsKundenPara['KundeParaNr'] :=  ValI(aParameterListe.Values['KundeParaNr']);
      fdsKundenPara['KundeNummer'] := ValI(aParameterListe.Values['KundeNummer']);

      TryStrToFloatEx(aParameterListe.Values['MaxWertGruen'],mFloatDummy);
      fdsKundenPara['MaxWertGruen'] := Trim(aParameterListe.Values['MaxWertGruen']);

      TryStrToFloatEx(aParameterListe.Values['MaxWertGelb'],mFloatDummy);
      fdsKundenPara['MaxWertGelb'] := Trim(aParameterListe.Values['MaxWertGelb']);

      TryStrToFloatEx(aParameterListe.Values['MaxWertNB'],mFloatDummy);
      fdsKundenPara['MaxWertNB'] := Trim(aParameterListe.Values['MaxWertNB']);

      TryStrToFloatEx(aParameterListe.Values['MaxWertNN'],mFloatDummy);
      fdsKundenPara['MaxWertNN'] := Trim(aParameterListe.Values['MaxWertNN']);

      fdsKundenPara.Post;
    end;
  finally
    fdsKundenPara.KeyFieldNames := mOrgKeyFieldNames;
    fdsKundenPara.EnableControls;
  end;
end;

//class function TParameterDB.StaticPruefe(const aConnectionString, aParameter: string; aKundeNr: Integer): Boolean;
//var
//  mParaDB : TParameterDB;
//begin
//  mParaDB := TParameterDB.Create(aConnectionString);
//  try
//  { TODO : result := mParaDB.SuchePara(aParameter, aKundeNr); }
////    result := mParaDB.SuchePara(aParameter, aKundeNr);
//  finally
//    mParaDB.Free;
//  end;
//end;



end.
