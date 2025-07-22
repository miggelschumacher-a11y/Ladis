unit dAnalyse;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TAnalyseAI = (aaiOhne, aaiMit);
  TAnalyseDaten = class(TDataModule)
    qrAnalyse: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
  private
    fConnectionPtr: TAdoConnection;
    fWhereSql: TStringList;
    function MakeSql: string;
    function Lade(aQuery: TADOQuery; aID, aAnalyseNr: integer; aAI: TAnalyseAI): Boolean;
    procedure PrepAnalyseAI_WhereSql;
    procedure PrepAnalyseNrWhereSql;
  public
    destructor Destroy; override;
    class function StaticCreateAnalyseDaten(aOwner: TComponent; const aConnection: TAdoConnection): TAnalyseDaten; static;
    function LadeAnalyseAI(aAI: TAnalyseAI): Boolean;
    function LadeAnalyseNr(aAnalyseNr: Integer): Boolean;
    procedure Init(const aConnection: TAdoConnection);
    property ConnectionPtr: TAdoConnection read fConnectionPtr write fConnectionPtr;
  end;

var
  AnalyseDaten: TAnalyseDaten;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses dDB, Calls;

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TAnalyseDaten *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
destructor TAnalyseDaten.Destroy;
begin
  FreeAndNil(fWhereSql);
  inherited Destroy;
end;

procedure TAnalyseDaten.DataModuleCreate(Sender: TObject);
begin
  fWhereSql := TStringList.Create();
  qrAnalyse.Connection := DataDB.MainCon;
end;

procedure TAnalyseDaten.Init(const aConnection: TAdoConnection);
begin
  ConnectionPtr := aConnection;
  qrAnalyse.Connection := aConnection;
end;

function TAnalyseDaten.Lade(aQuery: TADOQuery; aID, aAnalyseNr: integer; aAI: TAnalyseAI): Boolean;
var
  mPara : TParameter;
begin
  try
    aQuery.Close;
    aQuery.Sql.Text := MakeSql();
    aQuery.Sql.AddStrings(fWhereSql);

    mPara := aQuery.Parameters.FindParam('ID');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := aQuery.Parameters.FindParam('AnalyseNr');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aAnalyseNr;
    end;

    mPara := aQuery.Parameters.FindParam('AI');
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := Integer(aAI);
    end;

//    LadisSaveToFile(aQuery.Sql);
    aQuery.Open;
    result := not aQuery.IsEmpty;
  except
    on E:Exception
    do Exception.Create('TAnalyseDaten.LadeDaten'+#13#10+ E.Message);
  end;
end;

function TAnalyseDaten.LadeAnalyseAI(aAI: TAnalyseAI): Boolean;
begin
  fWhereSql.Clear;
  PrepAnalyseAI_WhereSql;
  result := Lade(qrAnalyse,
                 0, // ID
                 0, // aAnalyseNr,
                 aAI
                 );
end;

function TAnalyseDaten.LadeAnalyseNr(aAnalyseNr: Integer): Boolean;
begin
  fWhereSql.Clear;
  PrepAnalyseNrWhereSql;
  result := Lade(qrAnalyse,
                 0, // ID
                 aAnalyseNr,
                 TAnalyseAI.aaiOhne // Nur Dummy
                 );
end;

function TAnalyseDaten.MakeSql: string;
var
  mText: TStringList;
begin
  mText := TStringList.Create();
  try
    mText.Add('SELECT a.REC_ID');
    mText.Add(',a.Nummer');
    mText.Add(',a.AnzahlWerte');
    mText.Add(',a.Oberbegriff');
    mText.Add(',a.Kurztext');
    mText.Add(',a.Aenderungsdat');
    mText.Add(',a.LangtextD');
    mText.Add(',a.LangtextE');
    mText.Add(',a.VkPreis0');
    mText.Add(',a.VkPreis1');
    mText.Add(',a.VkPreis2');
    mText.Add(',a.VkPreis3');
    mText.Add(',a.VkPreis4');
    mText.Add(',a.VkPreis5');
    mText.Add(',a.VkPreis6');
    mText.Add(',a.VkPreis7');
    mText.Add(',a.VkPreis8');
    mText.Add(',a.VkPreis9');
    mText.Add(',a.WerteDarstellung');
    mText.Add(',a.ErgebnisDarstellung');
    mText.Add(',a.Deaktiviert');
    mText.Add(',a.Ruecksprache');
    mText.Add(',a.NurEingetrageneWerte');
    mText.Add(',a.AutoSortWert');
    mText.Add(',a.ProbenscheinMitSollwert');
    mText.Add(',a.UntersuchungsDauer');
    mText.Add(',a.Unterauftrag');
    mText.Add(',a.Akkreditiert');
    mText.Add(',a.ProbenMenge');
    mText.Add(',a.WerteDatei');
    mText.Add(',a.AdditionalInfo');
    mText.Add(',a.LaborGruppe');
    mText.Add(',a.GueltigAb');
    mText.Add(',a.PreislisteSel');
    mText.Add(',a.MaxRabatt');
    mText.Add(',a.Kostenstelle1');
    mText.Add(',a.Anteil1');
    mText.Add(',a.Kostenstelle2');
    mText.Add(',a.Anteil2');
    mText.Add(',a.Kostenstelle3');
    mText.Add(',a.Anteil3');
    mText.Add(',a.Kostenstelle4');
    mText.Add(',a.Anteil4');
    mText.Add(',a.Kostenstelle5');
    mText.Add(',a.Anteil5');
    mText.Add(',a.Unterauftragnehmer');
    mText.Add(',a.Einwaage');
    mText.Add(',a.Notizen');
    mText.Add(',a.StrukturKey0');
    mText.Add(',a.StrukturKey1');
    mText.Add(',a.StrukturKey2');
    mText.Add(',a.StrukturKey3');
    mText.Add(',a.StrukturKey4');
    mText.Add(',a.AlteNummer');
    mText.Add(',a.DauerTage');
    mText.Add(',a.StdUAuftrNehmer');
    mText.Add(',a.NeuDat');
    mText.Add(',a.NeuiWer');
    mText.Add(',a.AenderungWer');
    mText.Add(',a.BGnichtaufAB');
    mText.Add(',a.MaxRabatt_neu');
    mText.Add(',a.DauerTageMin');
    mText.Add(',V.DruckeProbenBegleitschein');
    mText.Add(',V.LetzterTermin');
    mText.Add(',V.MaxLevelTitelDE');
    mText.Add(',V.MaxLevelTitelEN');
    mText.Add(',V.Bruker');
    mText.Add(',V.PBG_VorblattNr');
    mText.Add(',V.VorblattRef');
    mText.Add(',V.Pollenzaehlung');
    mText.Add('from defana a');
    mText.Add('join Analyse_V V on v.nummer = a.Nummer');
    mText.Add('where 1=1');
    result := mText.Text;
  finally
    mText.Free;
  end;
end;

procedure TAnalyseDaten.PrepAnalyseAI_WhereSql;
begin
  fWhereSql.Add('and a.AdditionalInfo = :AI');
end;

procedure TAnalyseDaten.PrepAnalyseNrWhereSql;
begin
  fWhereSql.Add('and a.Nummer = :AnalyseNr');
end;

class function TAnalyseDaten.StaticCreateAnalyseDaten(aOwner: TComponent; const aConnection: TAdoConnection): TAnalyseDaten;
var
  mClass: TPersistentClass;
begin
  mClass := GetClass('TAnalyseDaten');
  result := TComponentClass(mClass).Create(aOwner) as TAnalyseDaten;
  result.Init(aConnection);
end;


end.


//initialization
//   RegisterClass([TAnalyseDatenModule,TAnalyseDaten]);
//
//finalization
//   UnregisterClass([TAnalyseDatenModule.TAnalyseDaten]);


















