unit uLarborArbeitsListeData;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient, Typen, MidasLib,
  Data.Win.ADODB;

type
  TLarborArbeitsListeData = class(TDataModule)
    cdListe: TClientDataSet;
    LablistDB: TADOConnection;
    qrList: TADOQuery;
    qrLastPrintDate: TADOQuery;
    qrParaListe: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure cdListeAfterOpen(DataSet: TDataSet);
    procedure LablistDBBeforeConnect(Sender: TObject);
    procedure qrLastPrintDateAfterOpen(DataSet: TDataSet);
    procedure qrParaListeAfterOpen(DataSet: TDataSet);
    procedure qrParaListeBeforeInsert(DataSet: TDataSet);
    procedure qrParaListeNewRecord(DataSet: TDataSet);
    procedure qrParaListeBeforeRefresh(DataSet: TDataSet);
    procedure qrListAfterOpen(DataSet: TDataSet);
  private
    FLetzteSatzNr : integer;
    procedure onChangeListe( aField : TField);
    function getErgebnis(aAnalyseSatz : AnalyseType;
                         aPruefSatz: PruefType): string;
    { Private-Deklarationen }
  public
    type
      TGruppe = ( Salmonella,
                  ListeriaMonocytogenes,
                  EHEC,
                  ClostridiumPerfringens,
                  Listeria24H,
                  ListeriaSpp
                  );
    { Public-Deklarationen }
    function genListe(aPara : TStrings):Boolean;
    procedure setzeZeilenNummern();
    procedure speicherListe;
    function sucheInLaborliste(aParamListeID, aPi: Integer):Integer;
  end;



implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{ TLarborArbeitsListeData }

uses
  NetzIO,Controls,Forms,Calls,Sonstig,Variants,TypInfo, Dialogs, Funktion, InfoText, Mvz;

procedure TLarborArbeitsListeData.cdListeAfterOpen(DataSet: TDataSet);
begin
  cdListe.FieldByName('ID').Visible := false;
  cdListe.FieldByName('Nr').DisplayWidth := 5;
  cdListe.FieldByName('Nr').Visible := false;
  cdListe.FieldByName('FK_ParamListe').Visible := false;
  cdListe.FieldByName('KundenName').DisplayWidth := 35;
  cdListe.FieldByName('KundenName').DisplayLabel := 'Kunde';
  cdListe.FieldByName('Ergebnis').DisplayWidth := 15;
  cdListe.FieldByName('PI').DisplayWidth := 15;
  cdListe.FieldByName('DatIn').DisplayLabel := 'Im Labor seit';
end;

procedure TLarborArbeitsListeData.DataModuleCreate(Sender: TObject);
begin
  cdListe.Close;
  cdListe.FieldDefs.Clear;
  cdListe.FieldDefs.Add('ID',ftAutoInc);
  cdListe.FieldDefs.Add('Nr',ftInteger);
  cdListe.FieldDefs.Add('NrInGruppe',ftInteger);
  cdListe.FieldDefs.Add('PI',ftString, 20);
  cdListe.FieldDefs.Add('Ergebnis',ftString,25);
  cdListe.FieldDefs.Add('KundenName',ftString,100);
  cdListe.FieldDefs.Add('Gruppe',ftString, 30);
  cdListe.FieldDefs.Add('SatzNr',ftInteger);
  cdListe.FieldDefs.Add('FixListeNr',ftInteger);
  cdListe.FieldDefs.Add('FK_ParamListe',ftInteger);
  cdListe.FieldDefs.Add('Termin',ftString, 20);
  cdListe.FieldDefs.Add('DatIn',ftDate);
  cdListe.IndexDefs.Clear;
  cdListe.IndexDefs.Add('IDX01','ID',[ixPrimary,ixUnique]);
  cdListe.IndexDefs.Add('IDX02','Gruppe;DatIn',[]);
  cdListe.IndexDefs.Add('IDX03','FK_ParamListe;PI',[]);
  cdListe.CreateDataSet;
  cdListe.IndexFieldNames := 'Gruppe;DatIn';
  cdListe.IndexFieldNames := 'FK_ParamListe;PI';
  cdListe.Open;
end;

procedure TLarborArbeitsListeData.onChangeListe( aField : TField);
var
  s : string;
  p, mNr : Integer;
begin
  mNr := 0;
  s := Trim(aField.Text);
  if(s <> '')then
  begin
    p := Pos(' ',s);
    if p > 0 then
    begin
      s := Copy(s,1,p-1);
      mNr := ValI(s);
    end;
  end;
  aField.DataSet['ListeNr'] := mNr;
end;

function TLarborArbeitsListeData.getErgebnis(aAnalyseSatz : AnalyseType;
                                             aPruefSatz : PruefType):string;
var
  mParaWer : ParaWerType;
  fsw : TFilestream;
  stl : TStringlist;
  mLastVarListNr,
  I,j,k: Integer;
  st,sth : string;
begin
  stl := TStringlist.Create;
  try
    k := 1;
    for j:=1 to aAnalyseSatz.AnzahlWerte do
    begin
      if (Length(Strip(aAnalyseSatz.Teil[j].BezeichnungD))>0) or
        ((aAnalyseSatz.Teil[j].FixListeNr>0) and (aPruefSatz.Messwert[j].FixListItem>0))then
        k:=j;
    end;

    for j:=1 to k do
    begin
      st:='';
      if aAnalyseSatz.Teil[j].WerListeNr>0 then
      begin
        if Assigned(fsw) then
          FreeAndNil(fsw);
        OpenParaWer(aAnalyseSatz.Teil[j].WerListeNr,fsw);
        mLastVarListNr := aAnalyseSatz.Teil[j].VarListeNr;

        if aPruefSatz.Messwert[j].WerListItem>0 then
        begin
          calls.LoadParaWer(aPruefSatz.Messwert[j].WerListItem,mParaWer,fsw); //MD 12.10.2012
          GetStlfromBuffer(mParaWer.TextD,SizeOf(mParaWer.TextD),Stl);    //MD 12.10.2012
          sth:= '';
          for i := 0 to Stl.Count -1 do
            Sth := Sth + Stl[I] + ' ';      //MD 12.10.2012
          Stl.Clear;
          st:=Stri(aPruefSatz.Messwert[j].WerListItem)+'='+Strip(Strip(Sth));//MD 12.10.2012
          if mParaWer.ZusWert = 1 then
            st:= stri(aPruefSatz.Messwert[j].WerListItem)+'='+Strr(aPruefSatz.Messwert[j].Wert);
        end
        else
        begin
          case aPruefSatz.MessWert[j].Eingetragen of
            1  : st:=Strr(aPruefSatz.MessWert[j].Wert);
            2  : st:=gx('3037:n.a.');
            else st:='';
          end;
        end;//else
      end;//if
    end;//for
  finally
    stl.Free;
  end;
  if st = '0' then
    result := ''
  else
    result := st;
end;

procedure TLarborArbeitsListeData.LablistDBBeforeConnect(Sender: TObject);
begin
  LabListDB.ConnectionString := Main.prpConnectionString01;
//  TMain.LogEvent('procedure TLarborArbeitsListeData.DBBeforeConnect -> Conn-String: ' +LabListDB.ConnectionString);
end;

procedure TLarborArbeitsListeData.qrLastPrintDateAfterOpen(DataSet: TDataSet);
begin
  TDateTimeField(Dataset.FieldByName('LastDate')).DisplayFormat := 'dd.mm.yyyy hh:nn';
end;

procedure TLarborArbeitsListeData.qrListAfterOpen(DataSet: TDataSet);
begin
  Dataset.FieldByName('FK_ParamListe').Visible := false;
end;

procedure TLarborArbeitsListeData.qrParaListeAfterOpen(DataSet: TDataSet);
begin
  Dataset.FieldByName('ID').ReadOnly := true;
  Dataset.FieldByName('SatzNr').DisplayLabel := 'Analyseart';
  Dataset.FieldByName('FixListeNr').Index := Dataset.FieldByName('SatzNr').Index + 1;
end;

procedure TLarborArbeitsListeData.qrParaListeBeforeInsert(DataSet: TDataSet);
begin
  DataSet.Last;
  self.FLetzteSatzNr := DataSet.FieldByName('SatzNr').AsInteger;
end;

procedure TLarborArbeitsListeData.qrParaListeBeforeRefresh(DataSet: TDataSet);
var
  i : Integer;
begin
  i := Dataset.FieldByName('ID').AsInteger;
  Dataset.DisableControls;
  Dataset.Close;
  Dataset.Open;
  Dataset.Locate('ID',i,[]);
  Dataset.EnableControls;
  Abort;
end;

procedure TLarborArbeitsListeData.qrParaListeNewRecord(DataSet: TDataSet);
begin
  DataSet['SatzNr'] := FLetzteSatzNr;
end;

procedure TLarborArbeitsListeData.speicherListe;
var
  mStatus : Boolean;
  mDatum : TDateTime;
begin
  mDatum := now;
  cdListe.DisableControls;
  try
    // MS 16.02.2018
    mStatus := qrList.Active;
    if not qrList.Active then
      qrList.Open;
    cdListe.First;
    while not cdListe.Eof do
    begin
      qrList.Insert;
      qrList['PI'] := cdListe.FieldByName('PI').AsInteger;
      qrList['FK_ParamListe'] := cdListe.FieldByName('FK_ParamListe').AsInteger;
      qrList['Datum'] := mDatum;
      qrList.Post;
      cdListe.Next;
    end;
  finally
    cdListe.EmptyDataSet;
    cdListe.EnableControls;
  end;
  qrList.Active := mStatus;
end;

function TLarborArbeitsListeData.sucheInLaborliste(aParamListeID, aPi : Integer): Integer;
begin
  qrList.Close;
  qrList.Parameters.ParamByName('PI').Value := aPi;
  qrList.Parameters.ParamByName('FK_ParamListe').Value := aParamListeID;
  qrList.Open;
  result := qrList.FieldByName('ID').AsInteger;
  qrList.Close;
end;

function TLarborArbeitsListeData.genListe(aPara : TStrings):Boolean;
var
  PrSatz : PruefType;
  Pisatz : ProbenType;
  mAnalyseSatz : AnalyseType;
  KuSatz : KundenType;
  mFound : Boolean;
  sn, mPruefSatzSn, mKundeSatzNr : Integer;
  st : AnsiString;
  mDatensaetze,
  I,g,k: Integer;
  mGruppenListe : TStringlist;
  s : string;
  mj:TMonatJahr;
  mOrgCursor : TCursor;
  mInfo : TInfoTextanzeige;
  mPi : string;
  mDatum : TDateTime;
  j: Integer;
begin
  result := false;
  if aPara.Count = 0 then
  begin
    LadisMessage('Keine Gruppe ausgew�hlt!',mtWarning);
    Exit;
  end;
  qrList.Close;
  cdListe.IndexFieldNames := 'FK_ParamListe;PI';
  mGruppenListe := TStringlist.Create;
  cdListe.DisableControls;
  mOrgCursor := Screen.Cursor;
  mInfo := TInfoTextanzeige.Create(self);
  try
    mInfo.ProgressBar.Max := fFilesize(fProben);
    mInfo.SetText('Liste wird zusammengestellt!');
    cdListe.EmptyDataSet;
    Screen.Cursor := crHourglass;
    OpenArchiv(0);
    ProbPiVz.FirstStr(st,sn,mFound);
    while mFound do
    begin
      LoadProbe(sn, PiSatz);
      if PiSatz.Abgeschlossen = 0 then
      begin
        mKundeSatzNr :=KundenNrVz.ReadInt(PiSatz.KundenNummer0);
        LoadKunde(mKundeSatzNr,KuSatz);
        for I := 1 to Length(PiSatz.PruefAuftrag) do
        begin
          mPi := GetPiKey(PiSatz.PIDat ,PiSatz.PILfd);
          mPruefSatzSn :=PruefVz.ReadStr(GetPruefKey(PiSatz.PiDat,PiSatz.PiLfd,i));

          if(mPruefSatzSn = 0)then
            Continue;
          LoadPruef(mPruefSatzSn ,PrSatz);
          if (PrSatz.PiInLabor.Status = 1)
          and(PrSatz.Status = 0)then
          begin
            GetAnalyseart(PiSatz.PruefAuftrag[i].Art,mAnalyseSatz);
            for k := 1 to Length(PrSatz.Messwert) do
            begin
              for j := 0 to aPara.Count-1 do
              begin
                if qrParaListe.Locate('SatzNr;Gruppe;FixListeNr',
                                      VarArrayOf([PiSatz.PruefAuftrag[i].Art,
                                                  aPara[j],
                                                  PrSatz.Messwert[k].FixListItem]),[]) then
                begin
                  // Sind die PI und die ParamListe-ID schon in der Liste?
                  if cdListe.Locate('PI;FK_ParamListe', VarArrayOf([mPI,qrParaListe.FieldByName('ID').AsInteger]),[])
                  // Sind die PI und die ParamListe-ID schon gedruckt?
                  or (sucheInLaborliste(qrParaListe.FieldByName('ID').AsInteger, ValI(mPI)) > 0 )then
                    // Wenn eine der Bedingungen zutrifft, die Schleife hier abbrechen und von vorne beginnen.
                    continue;

                  cdListe.Append;
                  cdListe['PI'] := mPI;
                  cdListe['FK_ParamListe'] := qrParaListe.FieldByName('ID').AsInteger;
                  cdListe['KundenName'] := String(KuSatz.Firma);
                  cdListe['Ergebnis'] := self.getErgebnis(mAnalyseSatz,PrSatz);
                  cdListe['Gruppe'] := qrParaListe.FieldByName('Gruppe').AsString;
                  cdListe['SatzNr'] := qrParaListe.FieldByName('SatzNr').AsInteger;
                  cdListe['FixListeNr'] := qrParaListe.FieldByName('FixListeNr').AsInteger;
                  // Termin
                  s:=DatumStri(PiSatz.TerminDat);
                  Delete(s,7,2);
                  cdListe['Termin'] := s;
                  // Datum in Labor
                  s:=DatumStri(PrSatz.PiInLabor.DatIn);
                  //Delete(s,7,2);
                  if TryStrToDate(s,mDatum) then
                    cdListe['DatIn'] := mDatum;
                  cdListe.Post;
                end;
              end;//for
            end;//for
          end;
        end;//for
      end;//if
      ProbPiVz.NextStr(st,sn,mFound);
      mInfo.Up;
    end;
    if cdListe.IsEmpty then
      LadisMessage('Keine Daten f�r die Liste gefunden!',mtInformation);
    cdListe.IndexFieldNames := 'Gruppe;DatIn';
    cdListe.First;
    setzeZeilenNummern;
    result := true;
  finally
    mInfo.Close;
    mGruppenListe.Free;
    cdListe.EnableControls;
    Screen.Cursor := mOrgCursor;
  end;
end;

procedure TLarborArbeitsListeData.setzeZeilenNummern;
var
  i : Integer;
  mNrInGruppe,
  mRecNo : Integer;
  mGruppe : string;
begin
  i := cdListe.FieldByName('ID').AsInteger;
  cdListe.DisableControls;
  try
    mNrInGruppe := 1;
    mRecNo := 1;
    while not cdListe.eof do
    begin
      mGruppe := cdListe.FieldByName('Gruppe').AsString;
      cdListe.Edit;
      cdListe['Nr'] := mRecNo;
      cdListe['NrInGruppe'] := mNrInGruppe;
      Inc(mRecNo);
      Inc(mNrInGruppe);
      cdListe.Next;
      if mGruppe <> cdListe.FieldByName('Gruppe').AsString then
        mNrInGruppe := 1;
    end;
    cdListe.Locate('ID',i,[]);
  finally
    cdListe.EnableControls;
  end;
end;

end.
