unit dParameter;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient, Typen, dHeristo, Data.Win.ADODB;

type
  TParameterData = class(TDataModule)
    cdsParaMst: TClientDataSet;
    cdsParaDtl: TClientDataSet;
    srcMst: TDataSource;
    Conn: TADOConnection;
    qrFixParaEx: TADOQuery;
    prcIU_FixparaEx: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure cdsParaDtlAfterOpen(DataSet: TDataSet);
    procedure cdsParaMstAfterOpen(DataSet: TDataSet);
    procedure ConnBeforeConnect(Sender: TObject);
    procedure qrFixParaExNewRecord(DataSet: TDataSet);
  private
    type
      TParaDtl = class(TObject)
      public
        fAnalyseName: string;
        fAnalyseNr: Integer;
        fListenNr: Integer;
        fListenSatzNr: Integer;
        fKategorie: string;
      end;

  private
    fArbeitsListe: TStringlist;
    fHeristoData: THeristoData;
    fFixParaExWhereSql: TStringList;
    procedure NeuerListensatz(const aParaName, aParaNameEN,aAnalyseName : string;aAnalyseNr,aListenNr,aListenSatzNr : Integer; aKategorie : THeristoParaKetegorie);
    procedure ClearArbeitsliste;
    function MakeFixParaExSql: string;
    {{
    Die Daten kommen aus der SQL-DB
    }
    function LadeFixParaEX(aID, aNummer, aListenNr: Integer): Boolean; overload;
    procedure PrepFixparaWhereListenNr;
    procedure PrepFixparaWhereNummer;
  public
    procedure LadeParameter;
    procedure LadeAnalysenParameter;
    procedure LadeFixParameter;
    procedure LadeVariableParameter;
    {{
    Lädt den Datensatz mit der Nummer aus der SQL-DB
    }
    function LadeFixParaEx: Boolean; overload;
    {{
    Lädt alle Daten einer Listen-Nr aus der SQL-DB.
    }
    function LadeFixParaEx(aListenNr: Integer): Boolean; overload;
    {{
    Lädt alle Daten aus der SQL-DB.
    }
    function LadeFixParaEx(aListenNr, aNummer: Integer): Boolean; overload;
    function IU_FixParaEx(aListenNr, aNummer: Integer; const aInterneBezeichnung, aAngelegtVon: string; aAngelegtAm: TDateTime; aID: Integer = 0): Integer;
    class function StaticFormatInterneBezeichnung(const aInterneBezeichnung: string): string; static;
    procedure InitFixPara;
    class procedure StaticInitFixPara; static;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Calls, Sonstig, TypInfo, InfoText, NetzIO, Forms, dDB, uException,
  Variants, uFixPara;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TParameterData ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TParameterData.cdsParaDtlAfterOpen(DataSet: TDataSet);
begin
  DataSet.FieldByName('AnalyseName').DisplayLabel := 'Analysen oder Listen-Name';
  Dataset.FieldByName('Kategorie').Visible := false;
end;

procedure TParameterData.cdsParaMstAfterOpen(DataSet: TDataSet);
begin
  Dataset.FieldByName('ParaNameEN').Visible := false;
end;

procedure TParameterData.ClearArbeitsliste;
var
  I: Integer;
  mParaDtlListe : TStringlist;
  j: Integer;
begin
  for I := 0 to fArbeitsListe.Count-1 do
  begin
    if Assigned(fArbeitsListe.Objects[i]) then
    begin
      mParaDtlListe := TStringlist(fArbeitsListe.Objects[i]);
      for j := 0 to mParaDtlListe.Count-1 do
      begin
        mParaDtlListe.Objects[j].Free;
      end;
      fArbeitsListe.Objects[i].Free;
    end;
  end;

  fArbeitsListe.Clear;
end;

procedure TParameterData.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := DataDB.MainCon.ConnectionString;
end;

procedure TParameterData.DataModuleCreate(Sender: TObject);
begin
  fFixParaExWhereSql:= TStringList.Create;
  fArbeitsListe := TStringlist.Create;
  fHeristoData := THeristoData.Create(self);

  cdsParaMst.Close;
  cdsParaMst.FieldDefs.Clear;
  cdsParaMst.IndexDefs.Clear;
  cdsParaMst.FieldDefs.Add('ParaName',ftString,40);
  cdsParaMst.FieldDefs.Add('ParaNameEN',ftString,40);
  cdsParaMst.FieldDefs.Add('HeristoNr',ftInteger);
  cdsParaMst.IndexDefs.Add('IDX01','ParaName',[]);
  cdsParaMst.IndexName := 'IDX01';
  cdsParaMst.CreateDataSet;
  cdsParaMst.Open;

  cdsParaDtl.Close;
  cdsParaDtl.FieldDefs.Clear;
  cdsParaDtl.IndexDefs.Clear;
  cdsParaDtl.FieldDefs.Add('ParaName',ftString,40);
  cdsParaDtl.FieldDefs.Add('AnalyseNr',ftInteger);
  cdsParaDtl.FieldDefs.Add('AnalyseName',ftString,40);
  cdsParaDtl.FieldDefs.Add('ListenNr',ftInteger);
  cdsParaDtl.FieldDefs.Add('ListenSatzNr',ftInteger);
  cdsParaDtl.FieldDefs.Add('Kategorie',ftString, 25);
  cdsParaDtl.IndexDefs.Add('IDX01','ParaName',[]);
  cdsParaDtl.IndexName := 'IDX01';
  cdsParaDtl.CreateDataSet;
  cdsParaDtl.Open;
end;

procedure TParameterData.DataModuleDestroy(Sender: TObject);
begin
  ClearArbeitsliste;
  fArbeitsListe.Free;
  fFixParaExWhereSql.Free;
end;

procedure TParameterData.InitFixPara;
var
  mFileStream: TFileStream;
  mLadisParaFix: ParaFixType;
  mListenNr,
  mSatzNr,
  mRecordCount: integer;
begin
  for mListenNr := 1 to 99
  do begin
    LadeFixParaEx(mListenNr);
    mFileStream := TFixPara.StaticOpenListFile(mListenNr);
    try
      if not Assigned(mFileStream)
      then exit;

      mRecordcount := mFileStream.Size div SizeOf(ParaFixType);
      for mSatzNr := 1 to mRecordCount
      do begin
        FillChar(mLadisParaFix, SizeOf(mLadisParaFix), 0);
        Calls.LoadParaFix(mSatzNr, mLadisParaFix, mFileStream);

        if (mLadisParaFix.Nummer <= 0)
        then Continue;

        if qrFixParaEx.Locate('ListenNr;Nummer',VarArrayOf([mListenNr,mLadisParaFix.Nummer]), [])
        then qrFixParaEx.Edit
        else qrFixParaEx.Insert;

        qrFixParaEx['ListenNr'] := mListenNr;
        qrFixParaEx['Nummer'] := mLadisParaFix.Nummer;
        qrFixParaEx['InterneBezeichnung'] := Strip(mLadisParaFix.TextD);
        qrFixParaEx.Post;
      end;//for
    finally
      FreeAndNil(mFileStream);
    end;
  end;//for
end;

function TParameterData.IU_FixParaEx(aListenNr, aNummer: Integer; const aInterneBezeichnung, aAngelegtVon: string; aAngelegtAm: TDateTime; aID: Integer = 0): Integer;
begin
 try
  prcIU_FixparaEx.Parameters.Refresh;
  prcIU_FixparaEx.Parameters.ParamByName('@ID').Value := aID;
  prcIU_FixparaEx.Parameters.ParamByName('@ListenNr').Value := aListenNr;
  prcIU_FixparaEx.Parameters.ParamByName('@Nummer').Value := aNummer;
  prcIU_FixparaEx.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
  prcIU_FixparaEx.Parameters.ParamByName('@AngelegtAm').Value := aAngelegtAm;
  prcIU_FixparaEx.Parameters.ParamByName('@InterneBezeichnung').Value := aInterneBezeichnung;;
  prcIU_FixparaEx.ExecProc;
 except
   on E: Exception
   do raise ELadisException.Create('TParameterData.IU_FixParaEx'+#13#10+E.Message);
 end;
end;

procedure TParameterData.LadeAnalysenParameter;
var
  nr,sn : integer;
  mFound : boolean;
  mAnalyse : AnalyseType;
  I: Integer;
  mInfo : TInfoTextanzeige;
begin
  mInfo := TInfoTextanzeige.Create(nil);
  try
    mInfo.SetMax(fFilesize(fAnalyseart),'');
    mInfo.SetText('Lade Parameter aus Analysen');
    AnalyseVz.FirstInt(nr,sn,mFound);
    while mFound do
    begin
      LoadAnalyseart(sn,mAnalyse);
      if (mAnalyse.DeAktiviert=0)then
      begin
        for I := Low(mAnalyse.Teil) to High(mAnalyse.Teil) do
        begin
          if (Length(Strip(mAnalyse.Teil[i].BezeichnungD))>0) or (mAnalyse.Teil[i].FixListeNr>0) then
            NeuerListensatz(mAnalyse.Teil[i].BezeichnungD,
                            mAnalyse.Teil[i].BezeichnungE,
                            mAnalyse.Oberbegriff,
                            mAnalyse.Nummer,
                            mAnalyse.Teil[i].WerListeNr,
                            i,
                            THeristoParaKetegorie.AnalysePara);
        end;
      end;
      AnalyseVz.NextInt(nr,sn,mFound);
      mInfo.Up;
    end;
  finally
    mInfo.Close;
  end;
  Application.ProcessMessages;
end;

{{
Lädt den Datensatz mit der Nummer aus der SQL-DB
}
function TParameterData.LadeFixParaEx: Boolean;
begin
  result := LadeFixParaEx(0,// ID
                          0, // Nummer
                          0  //
                         );
end;

{{
Lädt alle Daten einer Listen-Nr aus der SQL-DB.
}
function TParameterData.LadeFixParaEx(aListenNr: Integer): Boolean;
begin
  fFixParaExWhereSql.Clear;
  PrepFixparaWhereListenNr();
  result := LadeFixParaEx(0, // ID
                          0, // Nummer,
                          aListenNr
                         );
end;

{{
Lädt alle Daten aus der SQL-DB.
}
function TParameterData.LadeFixParaEx(aListenNr, aNummer: Integer): Boolean;
begin
  fFixParaExWhereSql.Clear;
  PrepFixparaWhereListenNr();
  PrepFixparaWhereNummer();
  result := LadeFixParaEx(0, // ID
                          aNummer,
                          aListenNr
                         );
end;

{{
Die Daten kommen aus der SQL-DB
}
function TParameterData.LadeFixParaEX(aID, aNummer, aListenNr: Integer): Boolean;
var
  mPara : TParameter;
begin
  qrFixParaEx.Sql.Text := MakeFixParaExSql();
  qrFixParaEx.Sql.AddStrings(fFixParaExWhereSql);

  mPara := qrFixParaEx.Parameters.FindParam('ListenNr');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aListenNr;
  end;


  mPara := qrFixParaEx.Parameters.FindParam('Nummer');
  if (mPara <> nil)
  then begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := aNummer;
  end;

//  LadisSaveToFile(mQuery.Sql.Text);
  qrFixParaEx.Open;
  result := not qrFixParaEx.IsEmpty;
end;

procedure TParameterData.LadeFixParameter;
var
  nr,sn, sn1 : integer;
  i : integer;
  FPSatz : ParaFixType;
  fs: TFileStream;
  mListenName : string;
  mInfo : TInfoTextanzeige;
begin
  mInfo := TInfoTextanzeige.Create(nil);
  try
    mInfo.SetMax(99,'');
    mInfo.SetText('Lade Fix-Parameter');
    for sn:=1 to 99 do
    begin
      if FileExists(NormDirVz+'DEFFP'+Stri(sn)+'.DES') then
      begin
        OpenParaFix(sn,fs);
        try
          LoadParaFix(0,FPSatz,fs);
          mListenName := FPSatz.TextD;
          for sn1 :=1 to (fs.Size div Sizeof(FPSatz))-1 do
          begin
            LoadParaFix(sn1,FPSatz,fs);
            if(FPSatz.Nummer > 0)and(FPSatz.deaktiviert = 0) then
            begin
              NeuerListensatz(FPSatz.TextD, FPSatz.TextE, mListenName, 0, sn, sn1, THeristoParaKetegorie.FixPara);
            end;
          end;
        finally
          fs.Free;
        end;
      end;
      mInfo.Up;
    end;
  finally
    mInfo.Close;
  end;
  Application.ProcessMessages;
end;

procedure TParameterData.LadeParameter;
var
  I: Integer;
  mParaDtl : TParaDtl;
  mParaDtlListe : TStringList;
  j: Integer;
  mInfo : TInfoTextanzeige;
begin
  ClearArbeitsliste;
  cdsParaMst.EmptyDataSet;
  cdsParaMst.DisableControls;
  cdsParaDtl.EmptyDataSet;
  cdsParaDtl.DisableControls;
  LadeAnalysenParameter;
//  LadeFixParameter;
//  LadeVariableParameter;
  mInfo := TInfoTextanzeige.Create(nil);
  try
    mInfo.SetMax(fArbeitsListe.Count, '');
    mInfo.SetText('Liste wird zusammengestellt!');
    for I := 0 to fArbeitsListe.Count-1 do
    begin
      mParaDtlListe := TStringlist(fArbeitsListe.Objects[i]);
      for j := 0 to mParaDtlListe.Count-1 do
      begin
        mParaDtl := TParaDtl(mParaDtlListe.Objects[j]);
        cdsParaDtl.Insert;
        cdsParaDtl['ParaName'] := mParaDtlListe[j];
        cdsParaDtl['AnalyseNr'] := mParaDtl.fAnalyseNr;
        cdsParaDtl['AnalyseName'] := mParaDtl.fAnalyseName;
        cdsParaDtl['ListenNr'] := mParaDtl.fListenNr;
        cdsParaDtl['ListenSatzNr'] := mParaDtl.fListenSatzNr;
        cdsParaDtl['Kategorie'] := mParaDtl.fKategorie;
        cdsParaDtl.Post;
        mInfo.Up;
      end;
    end;
  finally
    mInfo.Close;
  end;
  cdsParaMst.First;
  cdsParaMst.EnableControls;
  cdsParaDtl.EnableControls;
end;

procedure TParameterData.LadeVariableParameter;
var
  nr,sn, sn1 : integer;
  i : integer;
  VPSatz : ParaVarType;
  fs: TFileStream;
  mListenName : string;
  mInfo : TInfoTextanzeige;
begin
  mInfo := TInfoTextanzeige.Create(nil);
  try
    mInfo.SetMax(99,'');
    mInfo.SetText('Lade Variable-Parameter');
    for sn:=1 to 99 do
    begin
      if FileExists(NormDirVz+'DEFVP'+Stri(sn)+'.DES')then
      begin
        OpenParaVar(sn,fs);
        try
          LoadParaVar(0,VPSatz,fs);
          mListenName := VPSatz.TextD;
          for sn1 :=1 to (fs.Size div Sizeof(VPSatz))-1 do
          begin
            LoadParaVar(sn1,VPSatz,fs);
            if(VPSatz.Nummer > 0)and(VPSatz.deaktiviert = 0) then
            begin
              NeuerListensatz(VPSatz.TextD, VPSatz.TextE, mListenName, 0, sn, sn1, THeristoParaKetegorie.VariPara);
            end;
          end;
        finally
          fs.Free;
        end;
      end;
      mInfo.Up;
    end;
  finally
    mInfo.Close;
  end;
  Application.ProcessMessages;
end;

function TParameterData.MakeFixParaExSql: string;
var
  mSql: TStringList;
begin
  mSql := TStringList.Create();
  try
    mSql.Add('SELECT');
    mSql.Add(' P.ID');
    mSql.Add(',P.Nummer');
    mSql.Add(',P.InterneBezeichnung');
    mSql.Add(',P.ListenNr');
    mSql.Add(',P.AngelegtVon');
    mSql.Add(',P.AngelegtAm');
    mSql.Add('FROM FixParaEx P');
    mSql.Add('where 1=1');
    result := mSql.Text;
  finally
    mSql.Free;
  end;
end;

procedure TParameterData.NeuerListensatz(const aParaName, aParaNameEN,aAnalyseName : string;aAnalyseNr,aListenNr,aListenSatzNr : Integer; aKategorie : THeristoParaKetegorie);
var
  i : integer;
  mParaDB,
  mParaDtlListe : TStringlist;
  mParaDtl : TParaDtl;
  s1,s2 : string;
begin
  mParaDB := TStringList.Create;
  try
    s1 := Trim(aParaName);
    if(s1 = '' )then
      exit;

    s2 := Uppercase(s1);
    i := fArbeitsListe.IndexOf(s2);
    if i < 0 then
    begin
      // mParaDtlListe erzeugen.
      // Speicher-Freigabe erfolgt bei Freigabe von mParaDtlListe.
      mParaDtlListe := TStringlist.Create;
      // mParaDtlListe an fArbeitsListe anhängen.
      fArbeitsListe.AddObject(s2, mParaDtlListe);
      cdsParaMst.Insert;
      mParaDB.Values['ParaName'] := s1;
      if fHeristoData.DoLadeParameter(mParaDB,nil,nil) then
        cdsParaMst['HeristoNr'] := fHeristoData.qrPara.FieldByName('HeristoNr').AsInteger;
      cdsParaMst['ParaName'] := s1;
      cdsParaMst['ParaNameEN'] := Trim(aParaNameEN);
      cdsParaMst.Post;
    end
    else
      // mParaDtlListe aus fArbeitsListe holen
      mParaDtlListe := TStringlist(fArbeitsListe.Objects[i]);

    mParaDtl := TParaDtl.Create;
    mParaDtl.fAnalyseName := aAnalyseName;
    mParaDtl.fAnalyseNr := aAnalyseNr;
    mParaDtl.fListenNr := aListenNr;
    mParaDtl.fListenSatzNr := aListenSatzNr;
    mParaDtl.fKategorie := GetEnumName(TypeInfo(THeristoParaKetegorie), Ord(aKategorie));
    // mParaDtl an mParaDtlListe anhängen.
    mParaDtlListe.AddObject(s1,mParaDtl);
  finally
    mParaDB.Free;
  end;
end;

procedure TParameterData.PrepFixparaWhereListenNr;
begin
  fFixParaExWhereSql.Add('and p.ListenNr = :ListenNr');
end;

procedure TParameterData.PrepFixparaWhereNummer;
begin
  fFixParaExWhereSql.Add('and p.Nummer = :Nummer');
end;

procedure TParameterData.qrFixParaExNewRecord(DataSet: TDataSet);
begin
  Dataset['AngelegtVon'] := Calls.ZugriffKomplettName;
  Dataset['AngelegtAm'] := now;
end;

class function TParameterData.StaticFormatInterneBezeichnung(const aInterneBezeichnung: string): string;
begin
  result := Trim(aInterneBezeichnung);
end;

class procedure TParameterData.StaticInitFixPara;
var
  mParameterData: TParameterData;
begin
  mParameterData := TParameterData.Create(nil);
  try
    mParameterData.InitFixPara();
  finally
    mParameterData.Free;
  end;
end;


end.




















