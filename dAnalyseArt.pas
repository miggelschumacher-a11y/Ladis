unit dAnalyseArt;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient, Typen;

type
  TAnalyseAdditionalLoad = procedure(aAnSatz : AnalyseType) of object;

  TAnalyseArtData = class(TDataModule)
    dsAnalyseArtMaster: TClientDataSet;
    dsAnalyseArtDetail: TClientDataSet;
    srcAnalyseArtMaster: TDataSource;
    dsAnalyseTeil: TClientDataSet;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private-Deklarationen }
    procedure LoadAnalyseTeilePrim(aAnSatz : AnalyseType);
    procedure LoadAnalyseArtDetails(aAnSatz : AnalyseType);
    procedure LoadAnalyseArtenPrim(aAnalyseAdditionalLoadFn : TAnalyseAdditionalLoad);
  public
    { Public-Deklarationen }
    procedure LoadAnalyseTeile(aDataSource : TDataSource);
    procedure LoadAnalyseArten;
    procedure AnalyseArtenToList(aListe : TStrings);
    procedure AnalyseParaToList(const aNummer : string; aListe : TStrings);
  end;

var
  AnalyseArtData : TAnalyseArtData;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Calls, NetzIO, Sonstig;

function CompareInteger(Item1, Item2: Pointer): Integer;
begin
  Result := Integer(Item1) - Integer(Item2);
end;

procedure TAnalyseArtData.LoadAnalyseTeile(aDataSource : TDataSource);
begin
  dsAnalyseTeil.Close;
  dsAnalyseTeil.Open;
  aDataSource.DataSet := dsAnalyseTeil;
  aDataSource.DataSet.DisableControls;
  self.LoadAnalyseArtenPrim(LoadAnalyseTeilePrim);
  aDataSource.DataSet.EnableControls;
end;

procedure TAnalyseArtData.LoadAnalyseTeilePrim(aAnSatz : AnalyseType);
var
  I: Integer;
begin
  for I := 1 to Length(aAnSatz.Teil) do
  begin
    dsAnalyseTeil.Insert;
    dsAnalyseTeil['Bezeichnung'] := Strip(aAnSatz.Teil[i].BezeichnungD);
    dsAnalyseTeil['MaxWertGruenV'] := aAnSatz.Teil[i].MaxWertGruenV;
    dsAnalyseTeil['MaxWertGelbV'] := aAnSatz.Teil[i].MaxWertGelbV;
    dsAnalyseTeil['MaxWertNnV'] := aAnSatz.Teil[i].MaxWertNnV;
    dsAnalyseTeil['MaxWertNbV'] := aAnSatz.Teil[i].MaxWertNbV;
    dsAnalyseTeil.Post;
  end;//for
end;

procedure TAnalyseArtData.LoadAnalyseArten;
begin
  dsAnalyseArtDetail.Close;
  dsAnalyseArtDetail.Open;
  self.LoadAnalyseArtenPrim(LoadAnalyseArtDetails);
end;


procedure TAnalyseArtData.AnalyseParaToList;
var
  mSortList : TList;
  I: Integer;
begin
  aListe.Clear;
  mSortList := TList.Create;
  try
    dsAnalyseArtDetail.Filtered := false;
    dsAnalyseArtDetail.Filter := 'Nummer = ' + aNummer;
    dsAnalyseArtDetail.Filtered := true;
    dsAnalyseArtDetail.First;
    while not dsAnalyseArtDetail.Eof do
    begin
      if mSortList.IndexOf(Pointer(dsAnalyseArtDetail.FieldByName('ParaNummer').AsInteger)) = -1 then
        mSortList.Add(Pointer(dsAnalyseArtDetail.FieldByName('ParaNummer').AsInteger));
      dsAnalyseArtDetail.Next;
    end;
    mSortList.Sort(CompareInteger);
    for I := 0 to mSortList.Count-1 do
      aListe.Add(IntToStr(Integer(mSortList[i])));
  finally
    mSortList.Free;
  end;
end;

procedure TAnalyseArtData.DataModuleCreate(Sender: TObject);
begin
  dsAnalyseArtMaster.Close;
  dsAnalyseArtMaster.FieldDefs.Clear;
  dsAnalyseArtMaster.IndexDefs.Clear;
  dsAnalyseArtMaster.FieldDefs.Add('Nummer',ftInteger);
  dsAnalyseArtMaster.FieldDefs.Add('Oberbegriff',ftString, 30);
  dsAnalyseArtMaster.IndexDefs.Add('IDX01','Nummer',[]);
  dsAnalyseArtMaster.IndexDefs.Add('IDX02','Oberbegriff',[]);
  dsAnalyseArtMaster.IndexName := 'IDX01';
  dsAnalyseArtMaster.CreateDataSet;

  dsAnalyseArtDetail.Close;
  dsAnalyseArtDetail.FieldDefs.Clear;
  dsAnalyseArtDetail.IndexDefs.Clear;
  dsAnalyseArtDetail.FieldDefs.Add('Nummer',ftInteger);
  dsAnalyseArtDetail.FieldDefs.Add('ParaNummer',ftInteger);
  dsAnalyseArtDetail.FieldDefs.Add('Text',ftString, 30);
  dsAnalyseArtDetail.IndexDefs.Add('IDX01','Nummer;ParaNummer',[]);
  dsAnalyseArtDetail.IndexDefs.Add('IDX02','Nummer;Text',[]);
  dsAnalyseArtDetail.IndexFieldNames := 'Nummer';
  dsAnalyseArtDetail.CreateDataSet;

  dsAnalyseTeil.Close;
  dsAnalyseTeil.FieldDefs.Clear;
  dsAnalyseTeil.IndexDefs.Clear;
  dsAnalyseTeil.FieldDefs.Add('Bezeichnung',ftString, 40);
  dsAnalyseTeil.FieldDefs.Add('MaxWertGruenV',ftFloat);
  dsAnalyseTeil.FieldDefs.Add('MaxWertGelbV',ftFloat);
  dsAnalyseTeil.FieldDefs.Add('MaxWertNnV',ftFloat);
  dsAnalyseTeil.FieldDefs.Add('MaxWertNbV',ftFloat);
  dsAnalyseTeil.IndexDefs.Add('IDX01','Bezeichnung',[]);
  dsAnalyseTeil.IndexName := 'IDX01';
  dsAnalyseTeil.CreateDataSet;
end;

procedure TAnalyseArtData.AnalyseArtenToList(aListe: TStrings);
var
  mSortList : TList;
  I: Integer;
begin
  aListe.Clear;
  dsAnalyseArtMaster.First;
  mSortList := TList.Create;
  try
    while not dsAnalyseArtMaster.Eof do
    begin
      if mSortList.IndexOf(Pointer(dsAnalyseArtMaster.FieldByName('Nummer').AsInteger)) = -1 then
        mSortList.Add(Pointer(dsAnalyseArtMaster.FieldByName('Nummer').AsInteger));
      dsAnalyseArtMaster.Next;
    end;
    mSortList.Sort(CompareInteger);
    for I := 0 to mSortList.Count-1 do
      aListe.Add(IntToStr(Integer(mSortList[i])));
  finally
    mSortList.Free;
  end;
end;

procedure TAnalyseArtData.LoadAnalyseArtenPrim(aAnalyseAdditionalLoadFn : TAnalyseAdditionalLoad);
var
  sn : integer;
  mAnSatz : AnalyseType;
begin
  dsAnalyseArtMaster.Close;
  dsAnalyseArtMaster.Open;
  for sn:=1 to fFilesize(fAnalyseart)-1 do
  begin
    LoadAnalyseart(sn,mAnSatz);
    if (mAnSatz.Nummer>0) and
       (mAnSatz.Deaktiviert = 0) then   // nur aktivierte zeigen
    begin
      dsAnalyseArtMaster.Insert;
      dsAnalyseArtMaster['Nummer'] := mAnSatz.Nummer;
      dsAnalyseArtMaster['Oberbegriff'] := Strip(mAnSatz.Oberbegriff);
      dsAnalyseArtMaster.Post;
      aAnalyseAdditionalLoadFn(mAnSatz);
    end;
  end;
end;

procedure TAnalyseArtData.LoadAnalyseArtDetails;
var
  i,j,sn : integer;
  mFixList : TStringlist;
  mTmp : TStringlist;
  st : string;
  fs : TFilestream;
  mParaFix : ParaFixType;

begin
  mTmp := TStringlist.Create;
  mFixList :=TStringlist.Create;
  try
    for i:=1 to aAnSatz.AnzahlWerte do
    begin
      if aAnSatz.Teil[i].FixListeNr>0 then
      begin
        st := Stri(aAnSatz.Teil[i].FixListeNr);
        if mFixList.IndexOf(st)= -1 then
          mFixList.Add(st);
      end;
    end;

    for i := 0 to mFixList.Count-1 do
    begin
      OpenParaFix(ValI(mFixList[i]), fs);
      LoadParaFix(ValI(mFixList[i]),mParaFix,fs);

      for j:=1 to (fs.Size div Sizeof(mParaFix))-1 do
      begin
        fs.Position:=j*Sizeof(mParaFix);
        fs.Read(mParaFix,Sizeof(mParaFix));
        if mParaFix.Nummer > 0 then
        begin
          dsAnalyseArtDetail.Insert;
          dsAnalyseArtDetail['Nummer'] := dsAnalyseArtMaster.FieldByName('Nummer').AsInteger;
          dsAnalyseArtDetail['ParaNummer'] := mParaFix.Nummer;
          dsAnalyseArtDetail['Text'] := Strip(mParaFix.TextD);
          mTmp.Add(dsAnalyseArtMaster.FieldByName('Nummer').AsString + ' -- '+ IntToStr(mParaFix.Nummer) + ' -- ' + Strip(mParaFix.TextD));
          dsAnalyseArtDetail.Post;
        end;
      end;
    end;
  finally
    mTmp.Free;
    mFixList.Free;
  end;
end;



end.
