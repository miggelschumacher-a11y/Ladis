unit dA_Version;

interface

uses
  System.SysUtils, System.Classes, Data.Win.ADODB, Data.DB, Datasnap.Provider, Datasnap.DBClient;

type
  TA_VersionTextKategorie = ( avkVorlage, avkFreiText);

  TA_VersionData = class(TDataModule)
    Conn: TADOConnection;
    qrA_VersionText: TADOQuery;
    prcIU_A_VersionText: TADOStoredProc;
    qrA_VersionProbenAnalyse: TADOQuery;
    prcIU_A_VersionProbenAnalyse: TADOStoredProc;
    prcD_A_VersionText: TADOStoredProc;
    prcD_A_VersionProbenAnalyse: TADOStoredProc;
    cdsA_VersionText: TClientDataSet;
    dpA_VersionText: TDataSetProvider;
    cdsA_VersionTextID: TIntegerField;
    cdsA_VersionTextNummer: TIntegerField;
    cdsA_VersionTextFK_Textbaustein: TIntegerField;
    cdsA_VersionTextKategorie: TStringField;
    cdsA_VersionTextInhaltDE: TWideStringField;
    cdsA_VersionTextInhaltEN: TWideStringField;
    cdsA_VersionTextAngelegtAm: TDateTimeField;
    cdsA_VersionTextAngelegtVon: TWideStringField;
    dpA_VersionProbenAnalyse: TDataSetProvider;
    cdsA_VersionProbenAnalyse: TClientDataSet;
    cdsA_VersionProbenAnalysePI: TWideStringField;
    cdsA_VersionProbenAnalyseKorrekturNr: TByteField;
    cdsA_VersionProbenAnalyseUlfd: TByteField;
    cdsA_VersionProbenAnalyseAngelegtAm: TDateTimeField;
    cdsA_VersionProbenAnalyseAngelegtVon: TWideStringField;
    cdsA_VersionProbenAnalyseNummer: TIntegerField;
    cdsA_VersionProbenAnalyseInhaltDE: TWideStringField;
    cdsA_VersionProbenAnalyseInhaltEN: TWideStringField;
    cdsA_VersionProbenAnalyseFK_Textbaustein: TIntegerField;
    cdsA_VersionProbenAnalyseID: TIntegerField;
    cdsA_VersionProbenAnalyseFK_A_VersionText: TIntegerField;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure cdsA_VersionTextAfterPost(DataSet: TDataSet);
    procedure cdsA_VersionTextNewRecord(DataSet: TDataSet);
    procedure cdsA_VersionTextBeforeDelete(DataSet: TDataSet);
    procedure cdsA_VersionProbenAnalyseAfterPost(DataSet: TDataSet);
    procedure cdsA_VersionProbenAnalyseAfterCancel(DataSet: TDataSet);
    procedure cdsA_VersionTextPostError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
    procedure cdsA_VersionTextAfterInsert(DataSet: TDataSet);
  private
    fA_VersionProbenAnalyseWhere: TStringlist;
    fA_VersionTextWhere: TStringlist;
    fMsgWin: THandle;
    function MakeSqlA_VersionText: string;
    procedure PrepA_VersionProbenAnalyse_ID;
    procedure PrepA_VersionProbenAnalyse_KorrekturNr;
    procedure PrepA_VersionProbenAnalyse_Nummer;
    procedure PrepA_VersionProbenAnalyse_PI;
    procedure PrepA_VersionProbenAnalyse_Ulfd;
    procedure PrepA_VersionText_ID;
    procedure PrepA_VersionText_Nummer;
    function MakeSqlA_VersionProbenAnalyse: string;
  public
    function LadeA_VersionProbenAnalyse(aID: Integer; const aPI: string; aUlfd, aKorrekturNr, aNummer: Integer): Boolean; overload;
    /// <summary>
    /// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd und aKorrekturNr 
    /// </summary>
    function LadeA_VersionProbenAnalyse(const aPI: string; aUlfd, aKorrekturNr: Integer): Boolean; overload;
    /// <summary>
    /// Lädt die A-Version der Proben-Analyse mit der ID aus dem Parameter aID
    /// </summary>
    function LadeA_VersionProbenAnalyse(aID: Integer): Boolean; overload;
    /// <summary>
    /// Lädt die A-Version der Proben-Analyse mit der ID aus dem Parameter aID
    /// </summary>
    function LadeA_VersionProbenAnalyseAll: Boolean; overload;
    /// <summary>
    /// Lädt die A-Version der Proben-Analyse mit der Nummer aus dem Parameter aNummer
    /// </summary>
    function LadeA_VersionProbenAnalyse_Nummer(aNummer: Integer): Boolean; overload;
    function LadeA_VersionText(aID, aNummer: Integer): Boolean;
    /// /// <summary>
    /// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der ID aus dem Parameter aID
    /// /// </summary>
    function LadeA_VersionTextAll: Boolean;
    /// /// <summary>
    /// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der ID aus dem Parameter aID
    /// /// </summary>
    function LadeA_VersionText_ID(aID: Integer): Boolean;
    /// /// <summary>
    /// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der Nummer aus dem Parameter aNummer
    /// /// </summary>
    function LadeA_VersionText_Nummer(aNummer: Integer): Boolean;
    function IU_A_VersionText(aID, aNummer, aFK_Textbaustein: Integer; aAngelegtAm: TDateTime; const aAngelegtVon, aInhaltDE, aInhaltEN: string): Integer;
    procedure IU_A_VersionProbenAnalyse(var aID, aFK_A_VersionText: Integer; const aInhaltEN, aInhaltDE: string; aAngelegtAm: TDateTime; const aAngelegtVon: string; aKorrekturNr: Integer; const aPI: string; aUlfd, aNummer: Integer);
    procedure D_A_VersionProbenAnalyse(aID: Integer); overload;
    procedure D_A_VersionProbenAnalyse(aPI, aUlfd, aKorrekturNr: Integer); overload;
    procedure D_A_VersionText_ID(aID: Integer);
    procedure D_A_VersionText_Nummer(aNummer: Integer);
    property MsgWin: THandle read fMsgWin write fMsgWin;
  end;

implementation

uses
  Funktion, Calls, Windows, Typen, Forms, JclStrings, uException;

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TA_VersionData ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TA_VersionData.cdsA_VersionProbenAnalyseAfterCancel(DataSet: TDataSet);
begin
  PostMessage( MsgWin
              ,cA_VersionAfterCancel
              ,0
              ,0);
end;

procedure TA_VersionData.cdsA_VersionProbenAnalyseAfterPost(DataSet: TDataSet);
var
  mID,
  mFK_A_VersionText: integer;
begin
  mID := Dataset.FieldByName('ID').AsInteger;
  mFK_A_VersionText := Dataset.FieldByName('FK_A_VersionText').AsInteger;
  IU_A_VersionProbenAnalyse(mID,
                            mFK_A_VersionText,
                            Dataset.FieldByName('InhaltEN').AsString,
                            Dataset.FieldByName('InhaltDE').AsString,
                            now,
                            ZugriffKomplettName,
                            Dataset.FieldByName('KorrekturNr').AsInteger,
                            Dataset.FieldByName('PI').AsString,
                            Dataset.FieldByName('Ulfd').AsInteger,
                            Dataset.FieldByName('Nummer').AsInteger);
  PostMessage( MsgWin
              ,cA_VersionAfterPost
              ,0
              ,0);
end;

procedure TA_VersionData.cdsA_VersionTextAfterInsert(DataSet: TDataSet);
begin
  PostMessage( MsgWin,
               cA_VersionTextAfterInsert,
               0,
               0);
end;

procedure TA_VersionData.cdsA_VersionTextAfterPost(DataSet: TDataSet);
var
  mID: integer;
begin
  mID := IU_A_VersionText(Dataset.FieldByName('ID').AsInteger,
                          Dataset.FieldByName('Nummer').AsInteger,
                          Dataset.FieldByName('FK_Textbaustein').AsInteger,
                          Dataset.FieldByName('AngelegtAm').AsDatetime,
                          Dataset.FieldByName('AngelegtVon').AsString,
                          Dataset.FieldByName('InhaltDE').AsString,
                          Dataset.FieldByName('InhaltEN').AsString);

  if (mID <> Dataset.FieldByName('ID').AsInteger)
  then begin
    DataSet.AfterPost := nil;
    DataSet.DisableControls;
    DataSet.Edit;
    Dataset['ID'] := mID;
    DataSet.Post;
    DataSet.EnableControls;
    DataSet.AfterPost := cdsA_VersionTextAfterPost;
  end;//if
end;

procedure TA_VersionData.cdsA_VersionTextBeforeDelete(DataSet: TDataSet);
begin
  if (Dataset.FieldByName('ID').AsInteger > 0)
  then D_A_VersionText_ID(Dataset.FieldByName('ID').AsInteger);
end;

procedure TA_VersionData.cdsA_VersionTextNewRecord(DataSet: TDataSet);
begin
  DataSet['AngelegtAm'] := now;
  DataSet['AngelegtVon'] := Calls.ZugriffKomplettName;
end;

procedure TA_VersionData.cdsA_VersionTextPostError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
var
  s: string;
begin
  if SameText(E.Message, 'Key violation.')
  then begin
    Action := TDataAction.daAbort;
    LadisMessage(Format('Nummer "%d" ist schon vergeben!',[Dataset.FieldByName('Nummer').AsInteger]));
  end;
end;

procedure TA_VersionData.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TA_VersionData.DataModuleCreate(Sender: TObject);
begin
  fA_VersionProbenAnalyseWhere := TStringList.Create;
  fA_VersionTextWhere := TStringList.Create;
end;

procedure TA_VersionData.DataModuleDestroy(Sender: TObject);
begin
  fA_VersionProbenAnalyseWhere.Free;
  fA_VersionTextWhere.Free;
end;

procedure TA_VersionData.D_A_VersionProbenAnalyse(aID: Integer);
begin
  try
    prcD_A_VersionProbenAnalyse.Parameters.Refresh;
    prcD_A_VersionProbenAnalyse.Parameters.ParamByName('@ID').Value := aID;
    prcD_A_VersionProbenAnalyse.ExecProc;
  except
    on E:Exception
    do raise ELadisException.CreateFmt('TA_VersionData.D_A_VersionProbenAnalyse_ID'+#13#10+'%s',[E.Message]);
  end;
end;

procedure TA_VersionData.D_A_VersionProbenAnalyse(aPI, aUlfd, aKorrekturNr: Integer);
begin
  try
    prcD_A_VersionProbenAnalyse.Parameters.Refresh;
    prcD_A_VersionProbenAnalyse.Parameters.ParamByName('@PI').Value := aPI;
    prcD_A_VersionProbenAnalyse.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    prcD_A_VersionProbenAnalyse.Parameters.ParamByName('@KorrekturNr').Value := aKorrekturNr;
    prcD_A_VersionProbenAnalyse.ExecProc;
  except
    on E:Exception
    do raise ELadisException.CreateFmt('TA_VersionData.D_A_VersionProbenAnalyse_PI_Ulfd_KorrekturNr'+#13#10+'%s',[E.Message]);
  end;
end;

procedure TA_VersionData.D_A_VersionText_ID(aID: Integer);
begin
  try
    prcD_A_VersionText.Parameters.Refresh;
    prcD_A_VersionText.Parameters.ParamByName('@ID').Value := aID;
    prcD_A_VersionText.ExecProc;
  except
    on E:Exception
    do begin
     if (StrFind('Die DELETE-Anweisung steht in Konflikt mit der REFERENCE-Einschränkung', E.Message ) > -1)
     then raise ELadisException.Create('Der Text kann nicht gelöscht werden,'+#13#10+'da er mindestens einmal referenziert wird!')
     else raise ELadisException.CreateFmt('TA_VersionData.D_A_VersionText_ID'+#13#10+'%s',[E.Message]);
    end;
  end;
end;

procedure TA_VersionData.D_A_VersionText_Nummer(aNummer: Integer);
begin
  try
    prcD_A_VersionText.Parameters.Refresh;
    prcD_A_VersionText.Parameters.ParamByName('@Nummer').Value := aNummer;
    prcD_A_VersionText.ExecProc;
  except
    on E:Exception
    do raise ELadisException.CreateFmt('TA_VersionData.D_A_VersionText_Nummer'+#13#10+'%s',[E.Message]);
  end;
end;

procedure TA_VersionData.IU_A_VersionProbenAnalyse(var aID, aFK_A_VersionText: Integer; const aInhaltEN, aInhaltDE: string; aAngelegtAm: TDateTime; const aAngelegtVon: string; aKorrekturNr: Integer; const aPI: string; aUlfd, aNummer: Integer);
begin
  try
    prcIU_A_VersionProbenAnalyse.Parameters.Refresh;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@ID').Value := aID;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@FK_A_VersionText').Value := aFK_A_VersionText;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@InhaltEN').Value := aInhaltEN;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@InhaltDE').Value := aInhaltDE;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@AngelegtAm').Value := aAngelegtAm;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@KorrekturNr').Value := aKorrekturNr;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@PI').Value := aPI;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@ULfd').Value := aULfd;
    prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@Nummer').Value := aNummer;
    prcIU_A_VersionProbenAnalyse.ExecProc;
    aID := prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@ReturnID').Value;
    aFK_A_VersionText := prcIU_A_VersionProbenAnalyse.Parameters.ParamByName('@ReturnVersionTextID').Value;
  except
    on E:Exception
    do raise ELadisException.CreateFmt('TA_VersionData.IU_A_VersionProbenAnalyse'+#13#10+'%s',[E.Message]);
  end;
end;

function TA_VersionData.IU_A_VersionText(aID, aNummer, aFK_Textbaustein: Integer; aAngelegtAm: TDateTime; const aAngelegtVon, aInhaltDE, aInhaltEN: string): Integer;
begin
  try
    prcIU_A_VersionText.Parameters.Refresh;
    prcIU_A_VersionText.Parameters.ParamByName('@id').Value := aID;
    prcIU_A_VersionText.Parameters.ParamByName('@FK_Textbaustein').Value := aFK_Textbaustein;
    prcIU_A_VersionText.Parameters.ParamByName('@InhaltEN').Value := aInhaltEN;
    prcIU_A_VersionText.Parameters.ParamByName('@InhaltDE').Value := aInhaltDE;
    prcIU_A_VersionText.Parameters.ParamByName('@AngelegtVon').Value := aAngelegtVon;
    prcIU_A_VersionText.Parameters.ParamByName('@AngelegtAm').Value := aAngelegtAm;
    prcIU_A_VersionText.Parameters.ParamByName('@Nummer').Value := aNummer;
    prcIU_A_VersionText.ExecProc;
    result := prcIU_A_VersionText.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do raise ELadisException.CreateFmt('TA_VersionData.IU_A_VersionText'+#13#10+'%s',[E.Message]);
  end;
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit der ID aus dem Parameter aID
/// </summary>
function TA_VersionData.LadeA_VersionProbenAnalyse(aID: Integer): Boolean;
begin
  try
    fA_VersionProbenAnalyseWhere.Clear;
    PrepA_VersionProbenAnalyse_ID;
    result := LadeA_VersionProbenAnalyse(aID,
                                         '',// aPI,
                                         0, // aUlfd,
                                         0, // aKorrekturNr,
                                         0 // aNummer
                                         );
  except
    on E : Exception
    do raise ELadisException.CreateFmt('TA_VersionData.LadeA_VersionProbenAnalyse -aID'+#13#10+'%s',[E.Message]);
  end;
end;

function TA_VersionData.LadeA_VersionProbenAnalyse(aID: Integer; const aPI: string; aUlfd, aKorrekturNr, aNummer: Integer): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  try
    qrA_VersionProbenAnalyse.Close;
    qrA_VersionProbenAnalyse.Sql.Clear;
    qrA_VersionProbenAnalyse.Sql.Text := MakeSqlA_VersionProbenAnalyse();
    qrA_VersionProbenAnalyse.Sql.AddStrings(fA_VersionProbenAnalyseWhere);
    qrA_VersionProbenAnalyse.Prepared := true;

    mPara := qrA_VersionProbenAnalyse.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrA_VersionProbenAnalyse.Parameters.FindParam('PI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aPI;
    end;

    mPara := qrA_VersionProbenAnalyse.Parameters.FindParam('Ulfd');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aUlfd;
    end;

    mPara := qrA_VersionProbenAnalyse.Parameters.FindParam('KorrekturNr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aKorrekturNr;
    end;

    mPara := qrA_VersionProbenAnalyse.Parameters.FindParam('Nummer');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aNummer;
    end;

//    LadisSaveToFile(qrA_VersionProbenAnalyse.SQL);
    qrA_VersionProbenAnalyse.Open;
    result := not qrA_VersionProbenAnalyse.IsEmpty;
  except
    on E : Exception
    do raise ELadisException.CreateFmt('TA_VersionData.LadeA_VersionProbenAnalyse'+#13#10+'%s',[E.Message]);
  end;
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd und aKorrekturNr 
/// </summary>
function TA_VersionData.LadeA_VersionProbenAnalyse(const aPI: string; aUlfd, aKorrekturNr: Integer): Boolean;
begin
  try
    fA_VersionProbenAnalyseWhere.Clear;
    PrepA_VersionProbenAnalyse_PI;
    PrepA_VersionProbenAnalyse_Ulfd;
    PrepA_VersionProbenAnalyse_KorrekturNr;
    result := LadeA_VersionProbenAnalyse(0, // aID
                                         aPI,
                                         aUlfd,
                                         aKorrekturNr,
                                         0 //aNummer
                                         );
  except
    on E : Exception
    do raise Exception.CreateFmt('TA_VersionData.LadeA_VersionProbenAnalyse -aPI-aUlfd-aKorrekturNr'+#13#10+'%s',[E.Message]);
  end;
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit der ID aus dem Parameter aID
/// </summary>
function TA_VersionData.LadeA_VersionProbenAnalyseAll: Boolean;
begin
  try
    fA_VersionProbenAnalyseWhere.Clear;
    result := LadeA_VersionProbenAnalyse(0, // aID,
                                         '',// aPI,
                                         0, // aUlfd,
                                         0, // aKorrekturNr,
                                         0 // aNummer
                                         );
  except
    on E : Exception
    do raise ELadisException.CreateFmt('TA_VersionData.LadeA_VersionProbenAnalyseAll'+#13#10+'%s',[E.Message]);
  end;
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit der Nummer aus dem Parameter aNummer
/// </summary>
function TA_VersionData.LadeA_VersionProbenAnalyse_Nummer(aNummer: Integer): Boolean;
begin
  try
    fA_VersionProbenAnalyseWhere.Clear;
    PrepA_VersionProbenAnalyse_Nummer;
    result := LadeA_VersionProbenAnalyse(0, // aID,
                                         '',// aPI,
                                         0, // aUlfd,
                                         0, // aKorrekturNr,
                                         aNummer
                                         );
  except
    on E : Exception
    do raise ELadisException.CreateFmt('TA_VersionData.LadeA_VersionProbenAnalyse -aID'+#13#10+'%s',[E.Message]);
  end;
end;

function TA_VersionData.LadeA_VersionText(aID, aNummer: Integer): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  try
    qrA_VersionText.Close;
    qrA_VersionText.Sql.Clear;
    qrA_VersionText.Sql.Text := MakeSqlA_VersionText();
    qrA_VersionText.Sql.AddStrings(fA_VersionTextWhere);
    qrA_VersionText.Prepared := true;

    mPara := qrA_VersionText.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := qrA_VersionText.Parameters.FindParam('Nummer');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aNummer;
    end;

//    LadisSaveToFile(qrA_VersionText.SQL);
    qrA_VersionText.Open;
    result := not qrA_VersionText.IsEmpty;
  except
    on E : Exception
    do raise ELadisException.CreateFmt('TA_VersionData.LadeA_VersionText'+#13#10+'%s',[E.Message]);
  end;
end;

/// /// <summary>
/// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der ID aus dem Parameter aID
/// /// </summary>
function TA_VersionData.LadeA_VersionTextAll: Boolean;
begin
  try
    fA_VersionTextWhere.Clear;
    result := LadeA_VersionText(0, // aID,
                                0 // aNummer
                                );
  except
    on E : Exception
    do raise ELadisException.CreateFmt('TA_VersionData.LadeA_VersionTextAll'+#13#10+'%s',[E.Message]);
  end;
end;

/// /// <summary>
/// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der ID aus dem Parameter aID
/// /// </summary>
function TA_VersionData.LadeA_VersionText_ID(aID: Integer): Boolean;
begin
  try
    fA_VersionTextWhere.Clear;
    PrepA_VersionText_ID;
    result := LadeA_VersionText(aID,
                                0 // aNummer
                                );
  except
    on E : Exception
    do raise ELadisException.CreateFmt('TA_VersionData.LadeA_VersionText_ID'+#13#10+'%s',[E.Message]);
  end;
end;

/// /// <summary>
/// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der Nummer aus dem Parameter aNummer
/// /// </summary>
function TA_VersionData.LadeA_VersionText_Nummer(aNummer: Integer): Boolean;
begin
  try
    fA_VersionTextWhere.Clear;
    PrepA_VersionText_Nummer;
    result := LadeA_VersionText(0, // aID,
                                aNummer
                                );
  except
    on E : Exception
    do raise ELadisException.CreateFmt('TA_VersionData.LadeA_VersionText_Nummer'+#13#10+'%s',[E.Message]);
  end;
end;

function TA_VersionData.MakeSqlA_VersionProbenAnalyse: string;
var
  mSQL : TStringlist;
begin
  mSQL := TStringlist.Create;
  try
    mSql.Add('select');
    mSQL.Add(' AV.ID');
    mSQL.Add(',AV.FK_A_VersionText');
    mSQL.Add(',AV.PI');
    mSQL.Add(',AV.ULfd');
    mSQL.Add(',AV.KorrekturNr');
    mSQL.Add(',AV.AngelegtVon');
    mSQL.Add(',AV.AngelegtAm');
    mSQL.Add(',AV.KorrekturNrText');
    mSQL.Add(',AV.Nummer');
    mSQL.Add(',AV.InhaltDE');
    mSQL.Add(',AV.InhaltEN');
    mSQL.Add(',AV.FK_Textbaustein');
    mSQL.Add(',AV.Kategorie');
    mSQL.Add('from A_Version_V AV');
    mSQL.Add('where 1=1');
    result := mSQL.Text;
  finally
    mSQL.Free
  end;
end;

function TA_VersionData.MakeSqlA_VersionText: string;
var
  mSQL : TStringlist;
begin
  mSQL := TStringlist.Create;
  try
    mSql.Add('select');
    mSQL.Add(' A_VersionText_V.ID');
    mSQL.Add(',A_VersionText_V.Nummer');
    mSQL.Add(',A_VersionText_V.FK_Textbaustein');
    mSQL.Add(',A_VersionText_V.AngelegtAm');
    mSQL.Add(',A_VersionText_V.AngelegtVon');
    mSQL.Add(',A_VersionText_V.InhaltDE');
    mSQL.Add(',A_VersionText_V.InhaltEN');
    mSQL.Add(',A_VersionText_V.Kategorie');
    mSQL.Add('from A_VersionText_V');
    mSQL.Add('where Nummer > 0');
    result := mSQL.Text;
  finally
    mSQL.Free
  end;
end;

procedure TA_VersionData.PrepA_VersionProbenAnalyse_ID;
begin
  fA_VersionProbenAnalyseWhere.Add('and AV.ID = :ID');
end;

procedure TA_VersionData.PrepA_VersionProbenAnalyse_KorrekturNr;
begin
  fA_VersionProbenAnalyseWhere.Add('and AV.KorrekturNr = :KorrekturNr');
end;

procedure TA_VersionData.PrepA_VersionProbenAnalyse_Nummer;
begin
  fA_VersionProbenAnalyseWhere.Add('and AV.Nummer = :Nummer');
end;

procedure TA_VersionData.PrepA_VersionProbenAnalyse_PI;
begin
  fA_VersionProbenAnalyseWhere.Add('and AV.PI = :PI');
end;

procedure TA_VersionData.PrepA_VersionProbenAnalyse_Ulfd;
begin
  fA_VersionProbenAnalyseWhere.Add('and AV.Ulfd = :Ulfd');
end;

procedure TA_VersionData.PrepA_VersionText_ID;
begin
  fA_VersionTextWhere.Add('and A_VersionText_V.ID = :ID');
end;

procedure TA_VersionData.PrepA_VersionText_Nummer;
begin
  fA_VersionTextWhere.Add('and A_VersionText_V.Nummer = :Nummer');
end;

/// <summary>
/// Lädt die A-Version der Proben-Analyse mit der ID aus dem Parameter aID
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit PI, Ulfd und KorrekturNr aus den Parametern aPI, aUlfd und aKorrekturNr
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit der ID aus dem Parameter aID
/// </summary>
/// <summary>
/// Lädt die A-Version der Proben-Analyse mit der Nummer aus dem Parameter aNummer
/// </summary>
/// /// <summary>
/// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der ID aus dem Parameter aID
/// /// </summary>
/// /// <summary>
/// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der ID aus dem Parameter aID
/// /// </summary>
/// /// <summary>
/// /// Lädt aus den Stamm-Daten der A-Version-Texte den Text mit der Nummer aus dem Parameter aNummer
/// /// </summary>
end.
