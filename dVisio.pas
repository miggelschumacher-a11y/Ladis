unit dVisio;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB,uPollenanalyse;

type
  TVisioDB = class(TDataModule)
    Conn: TADOConnection;
    qrVisioImport: TADOQuery;
    prcDoVisioImport: TADOStoredProc;
    prcU_VisioImport: TADOStoredProc;
    prcIU_VisioImportPolle: TADOStoredProc;
    prcDoVisioPolle: TADOStoredProc;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
  private
    fPollenanalyseData: TPollenanalyseData;
  public
    function IU_VisioImport(aImportiertWann: TDatetime; const aImportiertAus, aStudylevel1, aStudylevel2, aName, aImagePath, aLayerDataPath: string; aSUMnectariferousplantandstarch, aSUMPollennectariferousplants, aSUMPollennectarlessplants, aTOTALPolleninclnectarless: Integer; aStarchPrz: Double; const aPI: string; aID: integer = 0): Integer; overload;
    function IU_VisioImport(aImportiertWann: TDatetime; const aImportiertAus, aStudylevel1, aStudylevel2, aName, aImagePath, aLayerDataPath: string; aCountAcaciaMimosaceae, aCountAcanthaceaeundiff, aCountAilanthusSimarubaceae, aCountApiaceaeundiff, aCountArecaceaeundiff, aCountAsphodelusAsphodelaceae, aCountBombacaceaeundiff, aCountBombaxBombacaceae, aCountBrassicaceaeundiff, aCountCitrusRutaceae, aCountCoriandrumApiaceae, aCountEchinopsAsteraceae, aCountEucalyptusMyrtaceae,
        aCountEuphorbiaceaeundiff, aCountHyphaeneArecaceae, aCountLanneaAnacardiaceae, aCountLeucaenaMimosaceae, aCountLitchiSapindaceae, aCountNigellaRanunculaceae, aCountProsopisFabaceae, aCountStarchnonPollen, aCountSyzigiumMyrtaceae, aCountTinosporaMenispermaceae, aCountTrifoliumFabaceae, aCountUndifferentiatedPollen, aCountAsteraceaeundiff, aCountCarthamusAsteraceae, aCountCitrullusCucurbitaceae, aCountEuphorbiaEuphorbiaceae, aCountPhoenixArecaceae, aCountRicinusEuphorbiaceae,
        aCountTaraxacumAsteraceae, aCountTrachyspermumApiaceae, aCountViciaFabaceae, aCountAbutilonMalvaceae, aCountAlliaceaeundiff, aCountAlternantheraAmaranthaceae, aCountAnacardiaceaeundiff, aCountArtemisiaAsteraceae, aCountBarringtoniaLecythidaceae, aCountCalystegiaConvolvulaceae, aCountCannabaceaeundiff, aCountCaryophyllaceaeundiff, aCountChenopodiaceaeundiff, aCountClerodendrumVerbenaceae, aCountCombretaceaeundiff, aCountCommelinaceaeundiff, aCountConvolvulusConvolvulaceae,
        aCountCrotonEuphorbiaceae, aCountCucumisCucurbitaceae, aCountCyperaceaeundiff, aCountFagopyrumPolygonaceae, aCountHygrophilaAcanthaceae, aCountJusticiaAcanthaceae, aCountLagerstroemiaLecythidaceae, aCountLamiaceaeundiff, aCountMacarangaEuphorbiaceae, aCountMalvaceaeundiff, aCountMimosapudicaMimosaceae, aCountMimosaceaeundiff, aCountMoraceaeundiff, aCountMyrtaceaeundiff, aCountOcimumLamiaceae, aCountOnagraceaeundiff, aCountPinaceaeundiff, aCountPoaceaeundiff, aCountRhamnaceaeundiff,
        aCountRubiaceaeundiff, aCountRumexPolygonaceae, aCountSchleicheraSapindaceae, aCountSerratulaAsteraceae, aCountSesamumPedaliaceae, aCountTheacaeaeCamellia, aCountTribulusZygophyllaceae, aCountTrifoliumpratenseFabaceae, aCountUlmusUlmaceae, aCountVernoniaAsteraceae, aCountXanthiumAsteraceae, aCountZeaPoaceae: integer; aStarchPrz: Double; aSUMnectariferousplantandstarch, aSUMPollennectariferousplants, aSUMPollennectarlessplants, aTOTALPolleninclnectarless: integer; const aPI: string; aID:
        integer = 0): Integer; overload;
    function IU_VisioImportPolle(aVisioImportID: Integer; const aVisioName: string; aAnzahl: Double; aID: integer = 0): Integer;
    procedure DoPollenAuftrag(const aPI: string; aPollenauftragPiID, aAnalyseNr: Integer; const aBenutzer: string; aVisioImportID: Integer);
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, uException, dDB;

{$R *.dfm}


{
***************************************************************************************************************************************************************************************************************************************************** TVisioDB *****************************************************************************************************************************************************************************************************************************************************
}
procedure TVisioDB.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TVisioDB.DataModuleCreate(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
  fPollenanalyseData := TPollenanalyseData.Create(self, Conn);
  prcDoVisioImport.Parameters.Refresh;
  prcU_VisioImport.Parameters.Refresh;
  prcIU_VisioImportPolle.Parameters.Refresh;
  prcDoVisioPolle.Parameters.Refresh;
end;

procedure TVisioDB.DoPollenAuftrag(const aPI: string; aPollenauftragPiID, aAnalyseNr: Integer; const aBenutzer: string; aVisioImportID: Integer);
begin
  try
    prcDoVisioPolle.Parameters.ParamByName('@PI').Value := aPI;
    prcDoVisioPolle.Parameters.ParamByName('@VisioID').Value := aVisioImportID;
    prcDoVisioPolle.Parameters.ParamByName('@PollenauftragPiID').Value := aPollenauftragPiID;
    prcDoVisioPolle.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    prcDoVisioPolle.Parameters.ParamByName('@Benutzer').Value := aBenutzer;
    prcDoVisioPolle.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('TVisioDB.DoPollenAuftrag'+#13#10+E.Message);
  end;
end;

function TVisioDB.IU_VisioImport(aImportiertWann: TDatetime; const aImportiertAus, aStudylevel1, aStudylevel2, aName, aImagePath, aLayerDataPath: string; aSUMnectariferousplantandstarch, aSUMPollennectariferousplants, aSUMPollennectarlessplants, aTOTALPolleninclnectarless: Integer; aStarchPrz: Double; const aPI: string; aID: integer = 0): Integer;
begin
  try
    prcDoVisioImport.Parameters.ParamByName('@ImportiertWann').Value := aImportiertWann;
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@ImportiertAus'),aImportiertAus);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel1'),aStudylevel1);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel2'),aStudylevel2);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Name'),aName);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@ImagePath'),aImagePath);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@LayerDataPath'),aLayerDataPath);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@PI'),aPI);
    prcDoVisioImport.Parameters.ParamByName('@StarchPrz').Value := aStarchPrz;
    prcDoVisioImport.Parameters.ParamByName('@SUMnectariferousplantandstarch').Value := aSUMnectariferousplantandstarch;
    prcDoVisioImport.Parameters.ParamByName('@SUMPollennectariferousplants').Value := aSUMPollennectariferousplants;
    prcDoVisioImport.Parameters.ParamByName('@SUMPollennectarlessplants').Value := aSUMPollennectarlessplants;
    prcDoVisioImport.Parameters.ParamByName('@TOTALPolleninclnectarless').Value := aTOTALPolleninclnectarless;

    prcDoVisioImport.ExecProc;
    result := prcDoVisioImport.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TVisioDB.IU_VisioImport'+#13#10+E.Message);
  end;
end;

function TVisioDB.IU_VisioImport(aImportiertWann: TDatetime; const aImportiertAus, aStudylevel1, aStudylevel2, aName, aImagePath, aLayerDataPath: string; aCountAcaciaMimosaceae, aCountAcanthaceaeundiff, aCountAilanthusSimarubaceae, aCountApiaceaeundiff, aCountArecaceaeundiff, aCountAsphodelusAsphodelaceae, aCountBombacaceaeundiff, aCountBombaxBombacaceae, aCountBrassicaceaeundiff, aCountCitrusRutaceae, aCountCoriandrumApiaceae, aCountEchinopsAsteraceae, aCountEucalyptusMyrtaceae,
    aCountEuphorbiaceaeundiff, aCountHyphaeneArecaceae, aCountLanneaAnacardiaceae, aCountLeucaenaMimosaceae, aCountLitchiSapindaceae, aCountNigellaRanunculaceae, aCountProsopisFabaceae, aCountStarchnonPollen, aCountSyzigiumMyrtaceae, aCountTinosporaMenispermaceae, aCountTrifoliumFabaceae, aCountUndifferentiatedPollen, aCountAsteraceaeundiff, aCountCarthamusAsteraceae, aCountCitrullusCucurbitaceae, aCountEuphorbiaEuphorbiaceae, aCountPhoenixArecaceae, aCountRicinusEuphorbiaceae,
    aCountTaraxacumAsteraceae, aCountTrachyspermumApiaceae, aCountViciaFabaceae, aCountAbutilonMalvaceae, aCountAlliaceaeundiff, aCountAlternantheraAmaranthaceae, aCountAnacardiaceaeundiff, aCountArtemisiaAsteraceae, aCountBarringtoniaLecythidaceae, aCountCalystegiaConvolvulaceae, aCountCannabaceaeundiff, aCountCaryophyllaceaeundiff, aCountChenopodiaceaeundiff, aCountClerodendrumVerbenaceae, aCountCombretaceaeundiff, aCountCommelinaceaeundiff, aCountConvolvulusConvolvulaceae,
    aCountCrotonEuphorbiaceae, aCountCucumisCucurbitaceae, aCountCyperaceaeundiff, aCountFagopyrumPolygonaceae, aCountHygrophilaAcanthaceae, aCountJusticiaAcanthaceae, aCountLagerstroemiaLecythidaceae, aCountLamiaceaeundiff, aCountMacarangaEuphorbiaceae, aCountMalvaceaeundiff, aCountMimosapudicaMimosaceae, aCountMimosaceaeundiff, aCountMoraceaeundiff, aCountMyrtaceaeundiff, aCountOcimumLamiaceae, aCountOnagraceaeundiff, aCountPinaceaeundiff, aCountPoaceaeundiff, aCountRhamnaceaeundiff,
    aCountRubiaceaeundiff, aCountRumexPolygonaceae, aCountSchleicheraSapindaceae, aCountSerratulaAsteraceae, aCountSesamumPedaliaceae, aCountTheacaeaeCamellia, aCountTribulusZygophyllaceae, aCountTrifoliumpratenseFabaceae, aCountUlmusUlmaceae, aCountVernoniaAsteraceae, aCountXanthiumAsteraceae, aCountZeaPoaceae: integer; aStarchPrz: Double; aSUMnectariferousplantandstarch, aSUMPollennectariferousplants, aSUMPollennectarlessplants, aTOTALPolleninclnectarless: integer; const aPI: string; aID:
    integer = 0): Integer;
begin
  try
    prcDoVisioImport.Parameters.ParamByName('@ImportiertWann').Value := aImportiertWann;
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@ImportiertAus'),aImportiertAus);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel1'),aStudylevel1);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel2'),aStudylevel2);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Name'),aName);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@ImagePath'),aImagePath);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@LayerDataPath'),aLayerDataPath);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@PI'),aPI);
    prcDoVisioImport.Parameters.ParamByName('@CountAcaciaMimosaceae').Value := aCountAcaciaMimosaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountAcanthaceaeundiff').Value := aCountAcanthaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountAilanthusSimarubaceae').Value := aCountAilanthusSimarubaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountApiaceaeundiff').Value := aCountApiaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountArecaceaeundiff').Value := aCountArecaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountAsphodelusAsphodelaceae').Value := aCountAsphodelusAsphodelaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountBombacaceaeundiff').Value := aCountBombacaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountBombaxBombacaceae').Value := aCountBombaxBombacaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountBrassicaceaeundiff').Value := aCountBrassicaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountCitrusRutaceae').Value := aCountCitrusRutaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountCoriandrumApiaceae').Value := aCountCoriandrumApiaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountEchinopsAsteraceae').Value := aCountEchinopsAsteraceae;
    prcDoVisioImport.Parameters.ParamByName('@CountEucalyptusMyrtaceae').Value := aCountEucalyptusMyrtaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountEuphorbiaceaeundiff').Value := aCountEuphorbiaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountHyphaeneArecaceae').Value := aCountHyphaeneArecaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountLanneaAnacardiaceae').Value := aCountLanneaAnacardiaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountLeucaenaMimosaceae').Value := aCountLeucaenaMimosaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountLitchiSapindaceae').Value := aCountLitchiSapindaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountNigellaRanunculaceae').Value := aCountNigellaRanunculaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountProsopisFabaceae').Value := aCountProsopisFabaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountStarchnonPollen').Value := aCountStarchnonPollen;
    prcDoVisioImport.Parameters.ParamByName('@CountSyzigiumMyrtaceae').Value := aCountSyzigiumMyrtaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountTinosporaMenispermaceae').Value := aCountTinosporaMenispermaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountTrifoliumFabaceae').Value := aCountTrifoliumFabaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountUndifferentiatedPollen').Value := aCountUndifferentiatedPollen;
    prcDoVisioImport.Parameters.ParamByName('@CountAsteraceaeundiff').Value := aCountAsteraceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountCarthamusAsteraceae').Value := aCountCarthamusAsteraceae;
    prcDoVisioImport.Parameters.ParamByName('@CountCitrullusCucurbitaceae').Value := aCountCitrullusCucurbitaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountEuphorbiaEuphorbiaceae').Value := aCountEuphorbiaEuphorbiaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountPhoenixArecaceae').Value := aCountPhoenixArecaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountRicinusEuphorbiaceae').Value := aCountRicinusEuphorbiaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountTaraxacumAsteraceae').Value := aCountTaraxacumAsteraceae;
    prcDoVisioImport.Parameters.ParamByName('@CountTrachyspermumApiaceae').Value := aCountTrachyspermumApiaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountViciaFabaceae').Value := aCountViciaFabaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountAbutilonMalvaceae').Value := aCountAbutilonMalvaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountAlliaceaeundiff').Value := aCountAlliaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountAlternantheraAmaranthaceae').Value := aCountAlternantheraAmaranthaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountAnacardiaceaeundiff').Value := aCountAnacardiaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountArtemisiaAsteraceae').Value := aCountArtemisiaAsteraceae;
    prcDoVisioImport.Parameters.ParamByName('@CountBarringtoniaLecythidaceae').Value := aCountBarringtoniaLecythidaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountCalystegiaConvolvulaceae').Value := aCountCalystegiaConvolvulaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountCannabaceaeundiff').Value := aCountCannabaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountCaryophyllaceaeundiff').Value := aCountCaryophyllaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountChenopodiaceaeundiff').Value := aCountChenopodiaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountClerodendrumVerbenaceae').Value := aCountClerodendrumVerbenaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountCombretaceaeundiff').Value := aCountCombretaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountCommelinaceaeundiff').Value := aCountCommelinaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountConvolvulusConvolvulaceae').Value := aCountConvolvulusConvolvulaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountCrotonEuphorbiaceae').Value := aCountCrotonEuphorbiaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountCucumisCucurbitaceae').Value := aCountCucumisCucurbitaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountCyperaceaeundiff').Value := aCountCyperaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountFagopyrumPolygonaceae').Value := aCountFagopyrumPolygonaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountHygrophilaAcanthaceae').Value := aCountHygrophilaAcanthaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountJusticiaAcanthaceae').Value := aCountJusticiaAcanthaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountLagerstroemiaLecythidaceae').Value := aCountLagerstroemiaLecythidaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountLamiaceaeundiff').Value := aCountLamiaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountMacarangaEuphorbiaceae').Value := aCountMacarangaEuphorbiaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountMalvaceaeundiff').Value := aCountMalvaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountMimosapudicaMimosaceae').Value := aCountMimosapudicaMimosaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountMimosaceaeundiff').Value := aCountMimosaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountMoraceaeundiff').Value := aCountMoraceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountMyrtaceaeundiff').Value := aCountMyrtaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountOcimumLamiaceae').Value := aCountOcimumLamiaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountOnagraceaeundiff').Value := aCountOnagraceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountPinaceaeundiff').Value := aCountPinaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountPoaceaeundiff').Value := aCountPoaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountRhamnaceaeundiff').Value := aCountRhamnaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountRubiaceaeundiff').Value := aCountRubiaceaeundiff;
    prcDoVisioImport.Parameters.ParamByName('@CountRumexPolygonaceae').Value := aCountRumexPolygonaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountSchleicheraSapindaceae').Value := aCountSchleicheraSapindaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountSerratulaAsteraceae').Value := aCountSerratulaAsteraceae;
    prcDoVisioImport.Parameters.ParamByName('@CountSesamumPedaliaceae').Value := aCountSesamumPedaliaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountTheacaeaeCamellia').Value := aCountTheacaeaeCamellia;
    prcDoVisioImport.Parameters.ParamByName('@CountTribulusZygophyllaceae').Value := aCountTribulusZygophyllaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountTrifoliumpratenseFabaceae').Value := aCountTrifoliumpratenseFabaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountUlmusUlmaceae').Value := aCountUlmusUlmaceae;
    prcDoVisioImport.Parameters.ParamByName('@CountVernoniaAsteraceae').Value := aCountVernoniaAsteraceae;
    prcDoVisioImport.Parameters.ParamByName('@CountXanthiumAsteraceae').Value := aCountXanthiumAsteraceae;
    prcDoVisioImport.Parameters.ParamByName('@CountZeaPoaceae').Value := aCountZeaPoaceae;
    prcDoVisioImport.Parameters.ParamByName('@StarchPrz').Value := aStarchPrz;
    prcDoVisioImport.Parameters.ParamByName('@SUMnectariferousplantandstarch').Value := aSUMnectariferousplantandstarch;
    prcDoVisioImport.Parameters.ParamByName('@SUMPollennectariferousplants').Value := aSUMPollennectariferousplants;
    prcDoVisioImport.Parameters.ParamByName('@SUMPollennectarlessplants').Value := aSUMPollennectarlessplants;
    prcDoVisioImport.Parameters.ParamByName('@TOTALPolleninclnectarless').Value := aTOTALPolleninclnectarless;

    prcDoVisioImport.ExecProc;
    result := prcDoVisioImport.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TVisioDB.IU_VisioImport'+#13#10+E.Message);
  end;
end;

function TVisioDB.IU_VisioImportPolle(aVisioImportID: Integer; const aVisioName: string; aAnzahl: Double; aID: integer = 0): Integer;
begin
  try
    prcIU_VisioImportPolle.Parameters.ParamByName('@ID').Value := aID;
    prcIU_VisioImportPolle.Parameters.ParamByName('@FK_VisioImport').Value := aVisioImportID;
    TDataDB.StaticSetStringProcPara(prcIU_VisioImportPolle.Parameters.ParamByName('@VisioName'),aVisioName);
    prcIU_VisioImportPolle.Parameters.ParamByName('@Anzahl').Value := aAnzahl;

    prcIU_VisioImportPolle.ExecProc;
    result := prcIU_VisioImportPolle.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('TVisioDB.IU_VisioImportPolle'+#13#10+E.Message);
  end;
end;


end.




















