unit dSyncDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Dialogs, Typen, uPruefsatz,uProbe;

type
  TGenehmigungAenderStatus = ( genKeineAenderung,
                               genNichtGenehmigt,
                               genGenehmigt
                             );
  TSyncData = class(TDataModule)
    qrAuftraege: TADOQuery;
    prc_IU_ProbenExtraFields: TADOStoredProc;
    prcD_wpbverlauf_Genehmigung: TADOStoredProc;
    prcIU_wpbverlauf: TADOStoredProc;
    prcU_wpbverlauf_Genehmigung: TADOStoredProc;
    prc_D_ProbenExtraFields: TADOStoredProc;
    Connection: TADOConnection;
    procedure DBxxxBeforeConnect(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
    procedure ConnectionBeforeConnect(Sender: TObject);
  private
    fWhereSql: TStringList;
    fProbe: TProbe;
    fProbeMonatJahr: Integer;
    fProbensatzNr: Integer;
    procedure MakSelectSql(aSql: TStrings);
    procedure PrepPB_WhereSql;
    procedure PrepPI_WhereSql;
    procedure PrepUlfdWhereSql;
    procedure PrepVersionWhereSql;
    procedure PrepStatusWhereSql(aStatus: array of TGenehmigungAenderStatus); overload;
  public
    constructor Create(aOwner: TComponent); reintroduce;
    function LadeDaten(aQuery: TADOQuery; const aPI: string; aStatus: array of TGenehmigungAenderStatus; aPB: Int64; aPbVersionInt, aULfd: integer): Boolean;
    function LadeProbe(aPI: int64; aStatus: array of TGenehmigungAenderStatus): Boolean;
    class procedure StaticGenehmigungPruefAuftraege(aProbenSatzNr, aMonatJahr: Integer; var aData: ProbenType; aStatus: array of TGenehmigungAenderStatus; aResetChangeStatus: Boolean; aUlfd: Integer = 0); reintroduce;
    class procedure StaticLoescheGenehmigung(const aPI: string; aUlfd: Integer);
    class procedure StaticGenehmigungPruefAuftrag(var aData: ProbenType; aPruefSatz: TPruefsatz; aResetChangeStatus: Boolean);
    procedure GenehmigungPruefAuftraege(var aData: ProbenType; aStatus: array of TGenehmigungAenderStatus; aResetChangeStatus: Boolean; aUlfd: Integer = 0);
    procedure DeleteExtraFields(const aPI: string);
    function SetExtraFields(const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer;
    class procedure StaticDeleteExtraFields(const aPI: string); static;
    class function StaticSetExtraFields(aConnection: TAdoConnection; const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer; static;
    class function StaticLadeNotizenProbenAnalyse(aPI: Int64; aUlfd: Integer; var aNotizen: string): Boolean; static;
    class procedure StaticSetGenehmigt(const aPI: string; aUlfd: Integer; aPbNr: int64; aPbKorrNr, aGenehmigt, aMitarbeiterNr: Integer; aDatum: TDatetime; aStatus: TGenehmigungAenderStatus = genKeineAenderung); static;
    procedure SetGenehmigt(const aPI: string; aUlfd: Integer; aPbNr: int64; aPbKorrNr, aGenehmigt, aMitarbeiterNr: Integer; aDatum: TDatetime; aStatus: TGenehmigungAenderStatus = genKeineAenderung);
    procedure GenehmigungPruefauftrag(var aData: ProbenType; aPruefSatz: TPruefsatz; aResetChangeStatus: Boolean; const aPbNr: string; aSaveProbe: Boolean = false);
    procedure GenehmigungPruefauftrag1(var aData: ProbenType; aPruefSatz: TPruefsatz; aResetChangeStatus: Boolean; const aPbNr: string; aSaveProbe: Boolean = false);
    function LadePerPruefberichtNr(aPB: Int64; aPbVersionInt: integer): Boolean;
    function LadePerUlfd(aPI: Int64; aULfd: integer): Boolean;
    procedure Delete(const aPI: string; aUlfd: Integer);
    function LadeNotizenPI(const aData: ProbenType): Boolean;
    function LadeNotizenProbenAnalyse(aPI: Int64; aULfd: integer; var aNotizen: string): Boolean;
    property ProbeMonatJahr: Integer read fProbeMonatJahr write fProbeMonatJahr;
    property ProbensatzNr: Integer read fProbensatzNr write fProbensatzNr;
    property Probe: TProbe read fProbe write fProbe;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Calls, Variants, JclStrings, uConvertDatum, Sonstig, dDB, uException;

{$R *.dfm}
{
**************************************************************************************************************************************************************************************************************************************************** TSyncData *****************************************************************************************************************************************************************************************************************************************************
}
constructor TSyncData.Create(aOwner: TComponent);
begin
  inherited Create(aOwner);

  fWhereSql := TStringList.Create;
  fProbe := TProbe.Create;
end;

procedure TSyncData.ConnectionBeforeConnect(Sender: TObject);
begin
  Connection.ConnectionString := DataDB.MainCon.ConnectionString;
end;

procedure TSyncData.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
  fProbe.Free;
end;

procedure TSyncData.DBxxxBeforeConnect(Sender: TObject);
begin
//  DB.ConnectionString := Main.CurrentConString;
//  TMain.LogEvent('procedure TSyncData.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

procedure TSyncData.Delete(const aPI: string; aUlfd: Integer);
begin
  try
    TDataDB.StaticSetStringProcPara(prcD_wpbverlauf_Genehmigung.Parameters.ParamByName('@PiNr'), aPI);
    prcD_wpbverlauf_Genehmigung.Parameters.ParamByName('@P_Ulfd').Value := aUlfd;
    prcD_wpbverlauf_Genehmigung.ExecProc;
  except
    on E: Exception
    do ELadisException.Create('TSyncData.Delete' +#13#10+ E.Message);
  end;
end;

procedure TSyncData.DeleteExtraFields(const aPI: string);
begin
  try
    prc_D_ProbenExtraFields.Parameters.ParamByName('@PINr').value := aPI;
    prc_D_ProbenExtraFields.ExecProc;
  except
    on E:Exception
    do raise ELadisException.Create('TSyncData.DeleteExtraFields'+#13#10+E.Message);
  end;
end;

procedure TSyncData.GenehmigungPruefAuftraege(var aData: ProbenType; aStatus: array of TGenehmigungAenderStatus; aResetChangeStatus: Boolean; aUlfd: Integer = 0);
var
  i : Integer;
  mPI64: int64;
  mPiStr: string;
  mPbStr: string;
  mPruefsatz: TPruefsatz;
  mLadisPruefsatz: PruefType;
begin
  // Prüfen, ob es Änderungen im Portal gab.
  try
    mPiStr := GetPiKey(aData.PiDat,aData.PILfd);
    TryStrToInt64(mPiStr,mPI64);
    if LadeProbe(mPI64, aStatus)
    then begin
      for i:=1 to MaxPruefAuftrag
      do begin
        if(aUlfd > 0)
        and (aUlfd <> i)
        or(aData.PruefAuftrag[i].Art <=0)
        then continue;

        mPruefsatz := TPruefsatz.CreateSimple;
        try
          if not (mPruefsatz.LoadPruefsatz(TPruefsatz.StaticGetPruefKey(aData.PIDat,aData.PILfd,i)))
          then raise ELadisException.CreateFmt('Kann Genehmigung aus Portal nicht übernehmen!'
                                               +#13#10+'PI: %s'
                                               +#13#10+'Prüfsatz mit Lfd-Nr: %d konnte nicht geladen werden!',[mPiStr,i]);

          mLadisPruefsatz := mPruefsatz.LadisPruefsatz;
          mPbStr := TPruefsatz.StaticGetPB(mLadisPruefsatz.PbDat,
                                           mLadisPruefsatz.PbLfd);
          GenehmigungPruefauftrag(aData,
                                  mPruefsatz,
                                  aResetChangeStatus,
                                  mPbStr
                                  );
        finally
          mPruefsatz.Free;
        end;
      end;//for
      fProbe.LadisProbe := aData;
      fProbe.SaveProbe();
    end;//if
  except
    on E : Exception
    do LadisMessage(['TSynData.GenehmigungPruefAuftraege',E.Message],mtWarning);
  end;
end;

procedure TSyncData.GenehmigungPruefauftrag(var aData: ProbenType; aPruefSatz: TPruefsatz; aResetChangeStatus: Boolean; const aPbNr: string; aSaveProbe: Boolean = false);
var
  mLadisPruefsatz: PruefType;
  mPbNr: string;
  mPiNr: string;
  mPI64,
  mPbNr64: int64;
begin
  Probe.LadisProbe := aData;
  mLadisPruefsatz := aPruefSatz.LadisPruefsatz;
  // PB-Nummer bilden
  mPbNr := Trim(aPbNr);
  if((mPbNr = '')or(mPbNr = '0000000000'))
  then mPbNr := GetPiKey(aData.PruefAuftrag[mLadisPruefsatz.ULfd].PbDat,
                         aData.PruefAuftrag[mLadisPruefsatz.ULfd].PbLfd);
  // PI-Nummer bilden
  mPiNr := GetPiKey(aData.PiDat,
                    aData.PILfd);

  if not qrAuftraege.Active
  or (qrAuftraege.FieldByName('PiNr').AsString <> mPiNr)
  then begin
    TryStrToInt64(mPiNr,mPI64);
    LadeProbe(mPI64,[]);
  end;//if

  mLadisPruefsatz.PBGenehmigung.Genehmigt := 0;
  aData.PruefAuftrag[mLadisPruefsatz.ULfd].Genehmigt := 0;

  if (aData.PruefAuftrag[mLadisPruefsatz.ULfd].Art>0)
  and (qrAuftraege.Locate('PiNr;PbNr;PbKorrNr;P_Ulfd',
                          VarArrayOf([mPiNr,
                                      mPbNr,
                                      mLadisPruefsatz.PbKorrNr,
                                      mLadisPruefsatz.ULfd
                                      ]),[]))
//  and (qrAuftraege.Locate('PiNr;P_ULfd',VarArrayOf([mPiNr,aPruefSatz.LadisPruefsatz.ULfd]),[]))
  // Gibt es Änderungen aus dem Portal?
//  and (TGenehmigungAenderStatus(qrAuftraege.FieldByName('AenderStatus').AsInteger) <> TGenehmigungAenderStatus.genKeineAenderung)
  then begin
    // Im Feld "Status" ist der Wert für "Genehmigt"
    aData.PruefAuftrag[mLadisPruefsatz.ULfd].Genehmigt := qrAuftraege.FieldByName('Status').AsInteger;
//    if(qrAuftraege.FieldByName('Status').AsInteger = 0)
//    then begin
     // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
//     if(TPruefStatus(aData.PruefAuftrag[i].Status) in [psZu, psKorr, psAll])
//     then aData.PruefAuftrag[i].Status := Integer(psFertig);
     // Im Prüfauftrag der Probe das Ergebnis auf 0 (offen) setzen
//      aData.PruefAuftrag[i].PruefErgebnis := 0;
//    end;

//    aData.PruefAuftrag[i].PruefErgebnis := 0;
    aData.PruefAuftrag[mLadisPruefsatz.ULfd].Genehmigt := qrAuftraege.FieldByName('Status').AsInteger;
    if(aSaveProbe = true )
    then fProbe.SaveProbe();

//    trace(Format('TSyncData.GenehmigungPruefauftrag -> DB %s',[qrAuftraege.Connection.ConnectionString]));
    mLadisPruefsatz.PBGenehmigung.Genehmigt := qrAuftraege.FieldByName('Status').AsInteger;
//    mLadisPruefsatz.Status := aData.PruefAuftrag[i].Status;

    if(qrAuftraege.FieldByName('Status').AsInteger = 1)
    then begin
      mLadisPruefsatz.PBGenehmigung.Wer := qrAuftraege.FieldByName('LaborLeiter').AsInteger;
      mLadisPruefsatz.PBGenehmigung.Dat := Sonstig.DatumVali(FormatDateTime('dd.mm.yyyy',qrAuftraege.FieldByName('Genehmigt_Dat').AsDateTime));
      mLadisPruefsatz.PBGenehmigung.Zeit := Sonstig.ZeitVali(FormatDateTime('hh:nn',qrAuftraege.FieldByName('Genehmigt_Dat').AsDateTime));
    end
    else begin
      mLadisPruefsatz.PBGenehmigung.Wer := 0;
      mLadisPruefsatz.PBGenehmigung.Dat := 0;
      mLadisPruefsatz.PBGenehmigung.Zeit := 0;
    end; // if

//    trace(#13#10);
//    trace(Format('TSyncData.GenehmigungPruefauftrag'
//                 +#13#10+'PI: %s ULfd-Nr: %d'
//                 +#13#10+'mLadisPruefsatz.PBGenehmigung.Wer = %d'
//                 +#13#10+'mLadisPruefsatz.PBGenehmigung.Dat = %d'
//                 +#13#10+'mLadisPruefsatz.PBGenehmigung.Zeit = %d',
//                 [TProbe.Static_GetPI(aData),i,
//                  mLadisPruefsatz.PBGenehmigung.Wer,
//                  mLadisPruefsatz.PBGenehmigung.Dat,
//                  mLadisPruefsatz.PBGenehmigung.Zeit]));

    aPruefsatz.LadisPruefsatz := mLadisPruefsatz;

    if (aPruefsatz.SavePruefSatz = TSaveAction.svaNone)
    then raise ELadisException.CreateFmt('Kann Genehmigung aus Portal nicht übernehmen!'
                                         +#13#10+'PI: %s'
                                         +#13#10+'Konnte Prüfsatz mit Lfd-Nr: %d nicht speichern!',[TProbe.Static_GetPI(aData),aPruefSatz.LadisPruefsatz.ULfd]);

//    trace(Format('TSyncData.GenehmigungPruefauftrag'
//                 +#13#10+'PI: %s ULfd-Nr: %d'
//                 +#13#10+'qrAuftraege.FieldByName("Status").AsInteger = %d'
//                 +#13#10+'Prüfsatz gespeichert.',
//                 [TProbe.Static_GetPI(aData),i,qrAuftraege.FieldByName('Status').AsInteger]));

    if(aResetChangeStatus)
    then begin
      TryStrToInt64(mPbNr,mPbNr64);
      SetGenehmigt( GetPiKey(aData.PiDat,aData.PILfd),
                    aPruefSatz.LadisPruefsatz.ULfd,
                    mPbNr64,
                    aPruefSatz.LadisPruefsatz.PbKorrNr,
                    qrAuftraege.FieldByName('Status').AsInteger,
                    qrAuftraege.FieldByName('Genehmigt_Wer').AsInteger,
                    qrAuftraege.FieldByName('Genehmigt_Dat').AsDatetime);
    end;//if
  end;//if
end;

procedure TSyncData.GenehmigungPruefauftrag1(var aData: ProbenType; aPruefSatz: TPruefsatz; aResetChangeStatus: Boolean; const aPbNr: string; aSaveProbe: Boolean = false);
var
  mLadisPruefsatz: PruefType;
  mPbNr: string;
  mPiNr: string;
  mPbNr64: int64;
begin
  Probe.LadisProbe := aData;
  mLadisPruefsatz := aPruefSatz.LadisPruefsatz;
  // PB-Nummer bilden
  mPbNr := GetPiKey(aData.PruefAuftrag[mLadisPruefsatz.ULfd].PbDat,
                    aData.PruefAuftrag[mLadisPruefsatz.ULfd].PbLfd);
  // PI-Nummer bilden
  mPiNr := GetPiKey(aData.PiDat,
                    aData.PILfd);

  if (aData.PruefAuftrag[mLadisPruefsatz.ULfd].Art>0)
  and (qrAuftraege.Locate('PiNr;PbNr;PbKorrNr;P_Ulfd',
                          VarArrayOf([mPiNr,
                                      mPbNr,
                                      mLadisPruefsatz.PbKorrNr,
                                      mLadisPruefsatz.ULfd
                                      ]),[]))
//  and (qrAuftraege.Locate('PiNr;P_ULfd',VarArrayOf([mPiNr,aPruefSatz.LadisPruefsatz.ULfd]),[]))
  // Gibt es Änderungen aus dem Portal?
//  and (TGenehmigungAenderStatus(qrAuftraege.FieldByName('AenderStatus').AsInteger) <> TGenehmigungAenderStatus.genKeineAenderung)
  then begin
    // Im Feld "Status" ist der Wert für "Genehmigt"
    aData.PruefAuftrag[mLadisPruefsatz.ULfd].Genehmigt := qrAuftraege.FieldByName('Status').AsInteger;
//    if(qrAuftraege.FieldByName('Status').AsInteger = 0)
//    then begin
     // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
//     if(TPruefStatus(aData.PruefAuftrag[i].Status) in [psZu, psKorr, psAll])
//     then aData.PruefAuftrag[i].Status := Integer(psFertig);
     // Im Prüfauftrag der Probe das Ergebnis auf 0 (offen) setzen
//      aData.PruefAuftrag[i].PruefErgebnis := 0;
//    end;

//    aData.PruefAuftrag[i].PruefErgebnis := 0;
    aData.PruefAuftrag[mLadisPruefsatz.ULfd].Genehmigt := qrAuftraege.FieldByName('Status').AsInteger;
    if(aSaveProbe = true )
    then fProbe.SaveProbe();

//    trace(Format('TSyncData.GenehmigungPruefauftrag -> DB %s',[qrAuftraege.Connection.ConnectionString]));
    mLadisPruefsatz.PBGenehmigung.Genehmigt := qrAuftraege.FieldByName('Status').AsInteger;
//    mLadisPruefsatz.Status := aData.PruefAuftrag[i].Status;

    if(qrAuftraege.FieldByName('Status').AsInteger = 1)
    then begin
      mLadisPruefsatz.PBGenehmigung.Wer := qrAuftraege.FieldByName('LaborLeiter').AsInteger;
      mLadisPruefsatz.PBGenehmigung.Dat := Sonstig.DatumVali(FormatDateTime('dd.mm.yyyy',qrAuftraege.FieldByName('Genehmigt_Dat').AsDateTime));
      mLadisPruefsatz.PBGenehmigung.Zeit := Sonstig.ZeitVali(FormatDateTime('hh:nn',qrAuftraege.FieldByName('Genehmigt_Dat').AsDateTime));
    end
    else begin
      mLadisPruefsatz.PBGenehmigung.Wer := 0;
      mLadisPruefsatz.PBGenehmigung.Dat := 0;
      mLadisPruefsatz.PBGenehmigung.Zeit := 0;
    end; // if

//    trace(#13#10);
//    trace(Format('TSyncData.GenehmigungPruefauftrag'
//                 +#13#10+'PI: %s ULfd-Nr: %d'
//                 +#13#10+'mLadisPruefsatz.PBGenehmigung.Wer = %d'
//                 +#13#10+'mLadisPruefsatz.PBGenehmigung.Dat = %d'
//                 +#13#10+'mLadisPruefsatz.PBGenehmigung.Zeit = %d',
//                 [TProbe.Static_GetPI(aData),i,
//                  mLadisPruefsatz.PBGenehmigung.Wer,
//                  mLadisPruefsatz.PBGenehmigung.Dat,
//                  mLadisPruefsatz.PBGenehmigung.Zeit]));

    aPruefsatz.LadisPruefsatz := mLadisPruefsatz;

    if (aPruefsatz.SavePruefSatz = TSaveAction.svaNone)
    then raise ELadisException.CreateFmt('Kann Genehmigung aus Portal nicht übernehmen!'
                                         +#13#10+'PI: %s'
                                         +#13#10+'Konnte Prüfsatz mit Lfd-Nr: %d nicht speichern!',[TProbe.Static_GetPI(aData),aPruefSatz.LadisPruefsatz.ULfd]);

//    trace(Format('TSyncData.GenehmigungPruefauftrag'
//                 +#13#10+'PI: %s ULfd-Nr: %d'
//                 +#13#10+'qrAuftraege.FieldByName("Status").AsInteger = %d'
//                 +#13#10+'Prüfsatz gespeichert.',
//                 [TProbe.Static_GetPI(aData),i,qrAuftraege.FieldByName('Status').AsInteger]));

    if(aResetChangeStatus)
    then begin
      TryStrToInt64(mPbNr,mPbNr64);
      SetGenehmigt( GetPiKey(aData.PiDat,aData.PILfd),
                    aPruefSatz.LadisPruefsatz.ULfd,
                    mPbNr64,
                    aPruefSatz.LadisPruefsatz.PbKorrNr,
                    qrAuftraege.FieldByName('Status').AsInteger,
                    qrAuftraege.FieldByName('Genehmigt_Wer').AsInteger,
                    qrAuftraege.FieldByName('Genehmigt_Dat').AsDatetime);
    end;//if
  end;//if
end;

function TSyncData.LadeDaten(aQuery: TADOQuery; const aPI: string; aStatus: array of TGenehmigungAenderStatus; aPB: Int64; aPbVersionInt, aULfd: integer): Boolean;
var
  mPara : TParameter;
  I: Integer;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Parameters.Clear;
      MakSelectSql(aQuery.Sql);
      aQuery.Sql.Add('where 1=1');
      aQuery.Sql.AddStrings(fWhereSql);
      // MS 17.02.2023
      // Leider sind in der Vergangenheit in der Tabelle "wpbverlauf" die Datensätze mitunter mehrfach angelegt worden.
      // Relevant ist der mit der höchsten Rec_ID der PI und der P_Ulfd.
      aQuery.Sql.Add('and pb.Rec_ID = (select max(mx.Rec_id) from wpbverlauf mx where mx.PINr = pb.PINr and mx.P_Ulfd = pb.P_Ulfd)');

      mPara := aQuery.Parameters.FindParam('PI');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Size := Length(aPI);
        mPara.Value := aPI;
      end;

      mPara := aQuery.Parameters.FindParam('P_ULfd');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aUlfd;
      end;

      for I := 0 to Length(aStatus)-1
      do begin
        mPara := aQuery.Parameters.FindParam('Status' + IntToStr(i));
        if (mPara <> nil)
        then begin
          mPara.Direction := TParameterDirection.pdInput;
          mPara.DataType := TFieldType.ftInteger;
          mPara.Value := Integer(aStatus[i]);
        end;
      end;//for

      mPara := aQuery.Parameters.FindParam('PbNr');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftLargeInt;
        mPara.Value := aPB;
      end;

      mPara := aQuery.Parameters.FindParam('Version');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aPbVersionInt;
      end;

//      LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E : Exception do
      raise Exception.CreateFmt('TSyncData.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

function TSyncData.LadeNotizenPI(const aData: ProbenType): Boolean;
begin
  result := LadeProbe(ValI(TProbe.Static_GetPI(aData)),
                      [] //aStatus:
                      );
end;

function TSyncData.LadeNotizenProbenAnalyse(aPI: Int64; aULfd: integer; var aNotizen: string): Boolean;
begin
  aNotizen := '';
  result := false;

  PrepPI_WhereSql;
  PrepUlfdWhereSql;

  if LadeDaten(qrAuftraege,
               IntToStr(aPI),
               [], // Status
               0, //PB,
               0, //PbVersionInt,
               aUlfd
               )
  then begin
    result := true;
    aNotizen := qrAuftraege.FieldByName('KommentareVSTool').AsString;
  end;//if
end;

function TSyncData.LadePerPruefberichtNr(aPB: Int64; aPbVersionInt: integer): Boolean;
begin
  fWhereSql.Clear;
  PrepPB_WhereSql;
  PrepVersionWhereSql;
  result := LadeDaten(qrAuftraege,
                      '', // PI
                      [], // Status
                      aPB,
                      aPbVersionInt,
                      0 //Ulfd
                      );
end;

function TSyncData.LadePerUlfd(aPI: Int64; aULfd: integer): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdWhereSql;
  result := LadeDaten(qrAuftraege,
                      IntToStr(aPI),
                      [], // Status
                      0, // PB,
                      0, // PbVersionInt
                      aUlfd
                      );
end;

function TSyncData.LadeProbe(aPI: int64; aStatus: array of TGenehmigungAenderStatus): Boolean;
begin
  try
    fWhereSql.Clear;
    PrepPI_WhereSql;

    if(Length(aStatus) > 0)
    then PrepStatusWhereSql(aStatus);

    result := LadeDaten(qrAuftraege,
                        IntToStr(aPI),
                        aStatus,
                        0,// PB,
                        0,// PbVersionInt
                        0 // ulfd
                        );
  except
    on E : Exception do
    raise Exception.CreateFmt('TSyncData.LadeProbe'+#13#10+'%s',[E.Message]);
  end;
end;

procedure TSyncData.MakSelectSql(aSql: TStrings);
begin
  aSql.Clear;
  aSql.Add('select pb.Rec_ID');
  aSql.Add(',pb.DatumZeitE');
  aSql.Add(',pb.DatumZeitL');
  aSql.Add(',pb.PbNr');
  aSql.Add(',pb.PbKorrNr');
  aSql.Add(',pb.PaNr');
  aSql.Add(',pb.PiNr');
  aSql.Add(',pb.P_ULfd');
  aSql.Add(',pb.Art');
  aSql.Add(',pb.KundenNummer');
  aSql.Add(',pb.LaborLeiter');
  aSql.Add(',pb.PBWesen');
  aSql.Add(',pb.Status');
  aSql.Add(',pb.Genehmigt_Wer');
  aSql.Add(',pb.Genehmigt_Dat');
  aSql.Add(',pb.Kommentare');
  aSql.Add(',pb.TerminDatum');
  aSql.Add(',pb.AenderStatus');
  aSql.Add(',pb.KommentareVSTool');
  aSql.Add('from wpbverlauf pb');
end;

procedure TSyncData.PrepPB_WhereSql;
begin
  fWhereSql.Add('and pb.PbNr= :PbNr');
end;

procedure TSyncData.PrepPI_WhereSql;
begin
  fWhereSql.Add('and pb.PiNr = :PI');
end;

procedure TSyncData.PrepStatusWhereSql(aStatus: array of TGenehmigungAenderStatus);
var
  I: Integer;
  s : string;
begin
  s := '';
  for I := 0 to Length(aStatus)-1
  do begin
    s := s + ':Status' + IntToStr(i);
    if(i < Length(aStatus)-1)
    then s := s + ',';
  end;

  if(Trim(s) <> '')
  then fWhereSql.Add('and pb.AenderStatus in ('+s+')');
end;

procedure TSyncData.PrepUlfdWhereSql;
begin
  fWhereSql.Add('and pb.P_ULfd = :P_ULfd');
end;

procedure TSyncData.PrepVersionWhereSql;
begin
  fWhereSql.Add('and pb.PbKorrNr = :Version');
end;

function TSyncData.SetExtraFields(const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer;
begin
  try
    prc_IU_ProbenExtraFields.Parameters.ParamByName('@PINr').value := aPI;
    prc_IU_ProbenExtraFields.Parameters.ParamByName('@DruckKz').value := aDruckKz;
    prc_IU_ProbenExtraFields.Parameters.ParamByName('@OnHold').value := aOnHold;
    prc_IU_ProbenExtraFields.Parameters.ParamByName('@Nachmuster').value := aNachmuster;
    prc_IU_ProbenExtraFields.Parameters.ParamByName('@SPBVers').value := aSPBVers;
    prc_IU_ProbenExtraFields.Parameters.ParamByName('@SPB_PAs').value := aSPB_PAs;

    if(not SameText(DateToStr(aSPB_Dat), '30.12.1899'))
    then prc_IU_ProbenExtraFields.Parameters.ParamByName('@SPB_Dat').value := aSPB_Dat
    else prc_IU_ProbenExtraFields.Parameters.ParamByName('@SPB_Dat').value := NULL;

    prc_IU_ProbenExtraFields.Parameters.ParamByName('@SPB_Beurteilung').value := JclStrings.StrLeft(aSPB_Beurteilung,2000);
    prc_IU_ProbenExtraFields.ExecProc;
    result := prc_IU_ProbenExtraFields.Parameters.ParamByName('@RecID').value;
  except
    on E:Exception
    do raise ELadisException.Create('TSyncData.SetExtraFields'+#13#10+E.Message);
  end;
end;

procedure TSyncData.SetGenehmigt(const aPI: string; aUlfd: Integer; aPbNr: int64; aPbKorrNr, aGenehmigt, aMitarbeiterNr: Integer; aDatum: TDatetime; aStatus: TGenehmigungAenderStatus = genKeineAenderung);
begin
  try
    prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Status').Value := aGenehmigt;

    if(Trim(aPI) = '')
    then prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@PiNr').Value := null
    else prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@PiNr').Value := aPI;

    if(aUlfd <= 0)
    then prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@P_Ulfd').Value := null
    else prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@P_Ulfd').Value := aUlfd;

    if(aPbNr <= 0)
    then prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@PbNr').Value := null
    else prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@PbNr').Value := aPbNr;

    if(aMitarbeiterNr <= 0)
    then prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Wer').Value := null
    else prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Wer').Value := aMitarbeiterNr;

//    if(aDatum <= 0)
//    then prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Dat').Value := null
//    else TDataDB.StaticSetStringProcPara(prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Dat'),
//                                         TConvertDatum.Static_DbDateToStr(aDatum) + ' ' + TConvertDatum.Static_DbTimeToStr(aDatum));

    if(aDatum <= 0)
    then prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Dat').Value := null
    else prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Dat').Value := aDatum;
    //TConvertDatum.StaticCheckDateTimeString(const aValue: string)
                                         //TConvertDatum.Static_DbDateToStr(aDatum) + ' ' + TConvertDatum.Static_DbTimeToStr(aDatum));


    prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@AenderStatus').Value := Integer(aStatus);
    prcU_wpbverlauf_Genehmigung.ExecProc;
  except
    on E:Exception
    do raise ELadisException.Create('TSyncData.SetGenehmigt'+#13#10+E.Message);
  end;
end;

class procedure TSyncData.StaticDeleteExtraFields(const aPI: string);
var
  mSyncData : TSyncData;
begin
  mSyncData := TSyncData.Create(nil);
  try
    mSyncData.DeleteExtraFields(aPI);
  finally
    mSyncData.Free;
  end;
end;

class procedure TSyncData.StaticGenehmigungPruefAuftraege(aProbenSatzNr, aMonatJahr: Integer; var aData: ProbenType; aStatus: array of TGenehmigungAenderStatus; aResetChangeStatus: Boolean; aUlfd: Integer = 0);
var
  mSyncData : TSyncData;
begin
  // Prüfen, ob es Änderungen im Portal gibt.
  mSyncData := TSyncData.Create(nil);
  try
    mSyncData.ProbenSatzNr := aProbenSatzNr;
    mSyncData.ProbeMonatJahr:= aMonatJahr;
    mSyncData.GenehmigungPruefAuftraege(aData,
                                        aStatus,
                                        aResetChangeStatus,
                                        aUlfd);
  finally
    mSyncData.Free;
  end;
end;

class procedure TSyncData.StaticGenehmigungPruefAuftrag(var aData: ProbenType; aPruefSatz: TPruefsatz; aResetChangeStatus: Boolean);
var
  mSyncData : TSyncData;
  mLadisPruefSatz: PruefType;
  mPbStr: string;
begin
  // Pr�fen, ob es �nderungen im Portal gab.
  mSyncData := TSyncData.Create(nil);
  try
    try
      mLadisPruefSatz := aPruefSatz.LadisPruefsatz;
      mPbStr := TPruefsatz.StaticGetPB(mLadisPruefsatz.PbDat,
                                       mLadisPruefsatz.PbLfd);

      mSyncData.GenehmigungPruefauftrag(aData,
                                        aPruefSatz,
                                        aResetChangeStatus,
                                        mPbStr,
                                        false // aSaveProbe
                                        );
    except
      on E : Exception
      do raise Exception.CreateFmt('TSyncData.StaticSyncGenehmigungPruefAuftrag'+#13#10+'%s',[E.Message]);
    end;
  finally
    mSyncData.Free;
  end;
end;

class function TSyncData.StaticLadeNotizenProbenAnalyse(aPI: Int64; aUlfd: Integer; var aNotizen: string): Boolean;
var
  mSyncData : TSyncData;
begin
  mSyncData := TSyncData.Create(nil);
  try
    result := mSyncData.LadeNotizenProbenAnalyse(aPI, aUlfd, aNotizen);
  finally
    mSyncData.Free;
  end;
end;

class procedure TSyncData.StaticLoescheGenehmigung(const aPI: string; aUlfd: Integer);
var
  mSyncData : TSyncData;
begin
  mSyncData := TSyncData.Create(nil);
  try
    mSyncData.Delete(aPI, aUlfd);
  finally
    mSyncData.Free;
  end;
end;

class function TSyncData.StaticSetExtraFields(aConnection: TAdoConnection; const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer;
var
  mSyncData : TSyncData;
begin
  mSyncData := TSyncData.Create(nil);
  try
    mSyncData.qrAuftraege.Connection := aConnection;
    mSyncData.prc_IU_ProbenExtraFields.Connection := aConnection;
    mSyncData.prcD_wpbverlauf_Genehmigung.Connection := aConnection;
    mSyncData.prcIU_wpbverlauf.Connection := aConnection;
    mSyncData.prcU_wpbverlauf_Genehmigung.Connection := aConnection;
    mSyncData.prcU_wpbverlauf_Genehmigung.Parameters.Refresh;
    mSyncData.prc_D_ProbenExtraFields.Connection := aConnection;
    result := mSyncData.SetExtraFields(aPI,aDruckKz, aOnHold, aNachMuster, aSPBVers, aSPB_PAs, aSPB_Dat, aSPB_Beurteilung, aRecID);
  finally
    mSyncData.Free;
  end;
end;

class procedure TSyncData.StaticSetGenehmigt(const aPI: string; aUlfd: Integer; aPbNr: int64; aPbKorrNr, aGenehmigt, aMitarbeiterNr: Integer; aDatum: TDatetime; aStatus: TGenehmigungAenderStatus = genKeineAenderung);
var
  mSyncData : TSyncData;
begin
  mSyncData := TSyncData.Create(nil);
  try
    mSyncData.SetGenehmigt(aPI, aUlfd, aPbNr, aPbKorrNr, aGenehmigt, aMitarbeiterNr, aDatum, aStatus);
  finally
    mSyncData.Free;
  end;
end;

//function TSyncData.NeuPbVerlauf(aDatumZeitE, aDatumZeitL: TDatetime; aPbNr: Int64; aPbKorrNr, aPA: Integer; aPI: Int64; aUlfd, aAnalyseNr, aKundeNr, aLaborleiter, aPbWesen, aGenehmigt, aGenehmigtWer: Integer; aGenehmigtDat: TDatetime; const aKommentar: string; aTerminDatum: TDatetime; aAenderStatus: TGenehmigungAenderStatus): Integer;
//begin
//  try
//    if(aDatumZeitE > 0)
//    then TDataDB.StaticSetStringProcPara(prcI_wpbverlauf.Parameters.ParamByName('@DatumZeitE'),
//                                         TConvertDatum.Static_DbDateToStr(aDatumZeitE) + ' ' + TConvertDatum.Static_DbTimeToStr(aDatumZeitE))
//    else prcI_wpbverlauf.Parameters.ParamByName('@DatumZeitE').Value := null;
//
//    if(aDatumZeitL > 0)
//    then TDataDB.StaticSetStringProcPara(prcI_wpbverlauf.Parameters.ParamByName('@DatumZeitL'),
//                                         TConvertDatum.Static_DbDateToStr(aDatumZeitL) + ' ' + TConvertDatum.Static_DbTimeToStr(aDatumZeitL))
//    else prcI_wpbverlauf.Parameters.ParamByName('@DatumZeitL').Value := null;
//
//
//    prcI_wpbverlauf.Parameters.ParamByName('@PiNr').Value := aPi;
//    prcI_wpbverlauf.Parameters.ParamByName('@PbNr').Value := aPbNr;
//    TDataDB.StaticSetStringProcPara(prcI_wpbverlauf.Parameters.ParamByName('@Kommentare'), aKommentar);
//
//    prcI_wpbverlauf.Parameters.ParamByName('@PbKorrNr').Value := aPbKorrNr;
//    prcI_wpbverlauf.Parameters.ParamByName('@PaNr').Value := aPa;
//    prcI_wpbverlauf.Parameters.ParamByName('@P_ULfd').Value := aUlfd;
//    prcI_wpbverlauf.Parameters.ParamByName('@Art').Value := aAnalyseNr;
//    prcI_wpbverlauf.Parameters.ParamByName('@KundenNummer').Value := aKundeNr;
//    prcI_wpbverlauf.Parameters.ParamByName('@LaborLeiter').Value := aLaborLeiter;
//    prcI_wpbverlauf.Parameters.ParamByName('@PBWesen').Value := aPbWesen;
//    prcI_wpbverlauf.Parameters.ParamByName('@Status').Value := aGenehmigt;
//    prcI_wpbverlauf.Parameters.ParamByName('@Genehmigt_Wer').Value := aGenehmigtWer;
//
//    if(aGenehmigtDat > 0)
//    then TDataDB.StaticSetStringProcPara(prcI_wpbverlauf.Parameters.ParamByName('@Genehmigt_Dat'),
//                                         TConvertDatum.Static_DbDateToStr(aGenehmigtDat) + ' ' + TConvertDatum.Static_DbTimeToStr(aGenehmigtDat))
//    else prcI_wpbverlauf.Parameters.ParamByName('@Genehmigt_Dat').Value := null;
//
//
//    if(aTerminDatum > 0)
//    then TDataDB.StaticSetStringProcPara(prcI_wpbverlauf.Parameters.ParamByName('@TerminDatum'),
//                                         TConvertDatum.Static_DbDateToStr(aTerminDatum) + ' ' + TConvertDatum.Static_DbTimeToStr(aTerminDatum))
//    else prcI_wpbverlauf.Parameters.ParamByName('@TerminDatum').Value := null;
//
//    prcI_wpbverlauf.Parameters.ParamByName('@AenderStatus').Value := Integer(aAenderStatus);
//    prcI_wpbverlauf.ExecProc;
//    result := prcI_wpbverlauf.Parameters.ParamByName('@ID').Value;
//  except
//    on E: Exception
//    do raise Exception.CreateFmt('TSyncData.NeuPbVerlauf'+#13#10+'%s',[E.Message]);
//  end;
//end;

//class function TSyncData.StaticNeuPbVerlauf(aDatumZeitE, aDatumZeitL: TDatetime; aPbNr: Int64; aPbKorrNr, aPA: Integer; aPI: Int64; aUlfd, aAnalyseNr, aKundeNr, aLaborleiter, aPbWesen, aGenehmigt, aGenehmigtWer: Integer; aGenehmigtDat: TDatetime; const aKommentar: string; aTerminDatum: TDatetime; aAenderStatus: TGenehmigungAenderStatus): Integer;
//var
//  mSyncData : TSyncData;
//begin
//  mSyncData := TSyncData.Create(nil);
//  try
//    mSyncData.NeuPbVerlauf(aDatumZeitE
//                           ,aDatumZeitL
//                           ,aPbNr
//                           ,aPbKorrNr
//                           ,aPA
//                           ,aPI
//                           ,aUlfd
//                           ,aAnalyseNr
//                           ,aKundeNr
//                           ,aLaborleiter
//                           ,aPbWesen
//                           ,aGenehmigt
//                           ,aGenehmigtWer
//                           ,aGenehmigtDat
//                           ,aKommentar
//                           ,aTerminDatum
//                           ,aAenderStatus
//                           );
//  finally
//    mSyncData.Free;
//  end;
//end;



end.























































































