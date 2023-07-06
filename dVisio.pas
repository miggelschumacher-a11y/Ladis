unit dVisio;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB,uPollenanalyse;

type
  TVisioDB = class(TDataModule)
    Conn: TADOConnection;
    qrVisioImport: TADOQuery;
    prcIU_VisioImport: TADOStoredProc;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
  private
    fPollenanalyseData: TPollenanalyseData;
  public
    function IU_VisioImport(aImportiertWann: TDatetime; const aImportiertAus, aStudylevel1, aStudylevel2, aStudylevel3, aStudylevel4, aName, aImagePath, aLayerDataPath: string; aCountAcaciaMimosaceae, aCountAcanthaceaeundiff, aCountAilanthusSimarubaceae, aCountApiaceaeundiff, aCountArecaceaeundiff, aCountAsphodelusAsphodelaceae, aCountBombacaceaeundiff, aCountBombaxBombacaceae, aCountBrassicaceaeundiff, aCountCitrusRutaceae, aCountCoriandrumApiaceae, aCountEchinopsAsteraceae,
        aCountEucalyptusMyrtaceae, aCountEuphorbiaceaeundiff, aCountHyphaeneArecaceae, aCountLanneaAnacardiaceae, aCountLeucaenaMimosaceae, aCountLitchiSapindaceae, aCountNigellaRanunculaceae, aCountProsopisFabaceae, aCountStarchnonPollen, aCountSyzigiumMyrtaceae, aCountTinosporaMenispermaceae, aCountTrifoliumFabaceae, aCountUndifferentiatedPollen, aCountAsteraceaeundiff, aCountCarthamusAsteraceae, aCountCitrullusCucurbitaceae, aCountEuphorbiaEuphorbiaceae, aCountPhoenixArecaceae,
        aCountRicinusEuphorbiaceae, aCountTaraxacumAsteraceae, aCountTrachyspermumApiaceae, aCountViciaFabaceae, aCountAbutilonMalvaceae, aCountAlliaceaeundiff, aCountAlternantheraAmaranthaceae, aCountAnacardiaceaeundiff, aCountArtemisiaAsteraceae, aCountBarringtoniaLecythidaceae, aCountCalystegiaConvolvulaceae, aCountCannabaceaeundiff, aCountCaryophyllaceaeundiff, aCountChenopodiaceaeundiff, aCountClerodendrumVerbenaceae, aCountCombretaceaeundiff, aCountCommelinaceaeundiff,
        aCountConvolvulusConvolvulaceae, aCountCrotonEuphorbiaceae, aCountCucumisCucurbitaceae, aCountCyperaceaeundiff, aCountFagopyrumPolygonaceae, aCountHygrophilaAcanthaceae, aCountJusticiaAcanthaceae, aCountLabel_081, aCountLabel_082, aCountLabel_083, aCountLabel_084, aCountLabel_085, aCountLabel_086, aCountLabel_087, aCountLabel_088, aCountLabel_089, aCountLabel_090, aCountLabel_091, aCountLabel_092, aCountLabel_093, aCountLabel_094, aCountLabel_095, aCountLabel_096, aCountLabel_097,
        aCountLabel_098, aCountLabel_099, aCountLabel_100, aCountLabel_101, aCountLabel_102, aCountLabel_103, aCountLabel_104, aCountLabel_105, aCountLabel_106, aCountLabel_107, aCountLabel_108, aCountLabel_109, aCountLabel_110, aCountLabel_111, aCountLabel_112, aCountLabel_113, aCountLabel_114, aCountLabel_115, aCountLabel_116, aCountLabel_117, aCountLabel_118, aCountLabel_119, aCountLabel_120, aCountLabel_121, aCountLabel_122, aCountLabel_123, aCountLabel_124, aCountLabel_125, aCountLabel_126,
        aCountLabel_127, aCountLabel_128, aCountLabel_129, aCountLabel_130, aCountLabel_131, aCountLabel_132, aCountLabel_133, aCountLabel_134, aCountLabel_135, aCountLabel_136, aCountLabel_137, aCountLabel_138, aCountLabel_139, aCountLabel_140, aCountLabel_141, aCountLabel_142, aCountLabel_143, aCountLabel_144, aCountLabel_145, aCountLabel_146, aCountLabel_147, aCountLabel_148, aCountLabel_149, aCountLabel_150, aCountLabel_151, aCountLabel_152, aCountLabel_153, aCountLabel_154, aCountLabel_155,
        aCountLabel_156, aCountLabel_157, aCountLabel_158, aCountLabel_159, aCountLabel_160, aCountLabel_161, aCountLabel_162, aCountLabel_163, aCountLabel_164, aCountLabel_165, aCountLabel_166, aCountLabel_167, aCountLabel_168, aCountLabel_169, aCountLabel_170, aCountLabel_171, aCountLabel_172, aCountLabel_173, aCountLabel_174, aCountLabel_175, aCountLabel_176, aCountLabel_177, aCountLabel_178, aCountLabel_179, aCountLabel_180, aCountLabel_181, aCountLabel_182, aCountLabel_183, aCountLabel_184,
        aCountLabel_185, aCountLabel_186, aCountLabel_187, aCountLabel_188, aCountLabel_189, aCountLabel_190, aCountLabel_191, aCountLabel_192, aCountLabel_193, aCountLabel_194, aCountLabel_195, aCountLabel_196, aCountLabel_197, aCountLabel_198, aCountLabel_199, aCountLabel_200, aCountLabel_201, aCountLabel_202, aCountLabel_203, aCountLabel_204, aCountLabel_205, aCountLabel_206, aCountLabel_207, aCountLabel_208, aCountLabel_209, aCountLabel_210, aCountLabel_211, aCountLabel_212, aCountLabel_213,
        aCountLabel_214, aCountLabel_215, aCountLabel_216, aCountLabel_217, aCountLabel_218, aCountLabel_219, aCountLabel_220, aCountLabel_221, aCountLabel_222, aCountLabel_223, aCountLabel_224, aCountLabel_225, aCountLabel_226, aCountLabel_227, aCountLabel_228, aCountLabel_229, aCountLabel_230, aCountLabel_231, aCountLabel_232, aCountLabel_233, aCountLabel_234, aCountLabel_235, aCountLabel_236, aCountLabel_237, aCountLabel_238, aCountLabel_239, aCountLabel_240, aCountLabel_241, aCountLabel_242,
        aCountLabel_243, aCountLabel_244, aCountLabel_245, aCountLabel_246, aCountLabel_247, aCountLabel_248, aCountLabel_249, aCountLabel_250, aCountLabel_251, aCountLabel_252, aCountLabel_253, aCountLabel_254, aCountLagerstroemiaLecythidaceae, aCountLamiaceaeundiff, aCountMacarangaEuphorbiaceae, aCountMalvaceaeundiff, aCountMimosapudicaMimosaceae, aCountMimosaceaeundiff, aCountMoraceaeundiff, aCountMyrtaceaeundiff, aCountOcimumLamiaceae, aCountOnagraceaeundiff, aCountPinaceaeundiff,
        aCountPoaceaeundiff, aCountRhamnaceaeundiff, aCountRubiaceaeundiff, aCountRumexPolygonaceae, aCountSchleicheraSapindaceae, aCountSerratulaAsteraceae, aCountSesamumPedaliaceae, aCountTheacaeaeCamellia, aCountTribulusZygophyllaceae, aCountTrifoliumpratenseFabaceae, aCountUlmusUlmaceae, aCountVernoniaAsteraceae, aCountXanthiumAsteraceae, aCountZeaPoaceae: integer; aStarchPrz: Double; aSUMnectariferousplantandstarch, aSUMPollennectariferousplants, aSUMPollennectarlessplants,
        aTOTALPolleninclnectarless: integer; aID: integer = 0): Integer;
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
  fPollenanalyseData := TPollenanalyseData.Create(self, Conn);
end;

procedure TVisioDB.DataModuleCreate(Sender: TObject);
begin
  prcIU_VisioImport.Parameters.Refresh;
end;


function TVisioDB.IU_VisioImport(aImportiertWann: TDatetime; const aImportiertAus, aStudylevel1, aStudylevel2, aStudylevel3, aStudylevel4, aName, aImagePath, aLayerDataPath: string; aCountAcaciaMimosaceae, aCountAcanthaceaeundiff, aCountAilanthusSimarubaceae, aCountApiaceaeundiff, aCountArecaceaeundiff, aCountAsphodelusAsphodelaceae, aCountBombacaceaeundiff, aCountBombaxBombacaceae, aCountBrassicaceaeundiff, aCountCitrusRutaceae, aCountCoriandrumApiaceae, aCountEchinopsAsteraceae,
    aCountEucalyptusMyrtaceae, aCountEuphorbiaceaeundiff, aCountHyphaeneArecaceae, aCountLanneaAnacardiaceae, aCountLeucaenaMimosaceae, aCountLitchiSapindaceae, aCountNigellaRanunculaceae, aCountProsopisFabaceae, aCountStarchnonPollen, aCountSyzigiumMyrtaceae, aCountTinosporaMenispermaceae, aCountTrifoliumFabaceae, aCountUndifferentiatedPollen, aCountAsteraceaeundiff, aCountCarthamusAsteraceae, aCountCitrullusCucurbitaceae, aCountEuphorbiaEuphorbiaceae, aCountPhoenixArecaceae,
    aCountRicinusEuphorbiaceae, aCountTaraxacumAsteraceae, aCountTrachyspermumApiaceae, aCountViciaFabaceae, aCountAbutilonMalvaceae, aCountAlliaceaeundiff, aCountAlternantheraAmaranthaceae, aCountAnacardiaceaeundiff, aCountArtemisiaAsteraceae, aCountBarringtoniaLecythidaceae, aCountCalystegiaConvolvulaceae, aCountCannabaceaeundiff, aCountCaryophyllaceaeundiff, aCountChenopodiaceaeundiff, aCountClerodendrumVerbenaceae, aCountCombretaceaeundiff, aCountCommelinaceaeundiff,
    aCountConvolvulusConvolvulaceae, aCountCrotonEuphorbiaceae, aCountCucumisCucurbitaceae, aCountCyperaceaeundiff, aCountFagopyrumPolygonaceae, aCountHygrophilaAcanthaceae, aCountJusticiaAcanthaceae, aCountLabel_081, aCountLabel_082, aCountLabel_083, aCountLabel_084, aCountLabel_085, aCountLabel_086, aCountLabel_087, aCountLabel_088, aCountLabel_089, aCountLabel_090, aCountLabel_091, aCountLabel_092, aCountLabel_093, aCountLabel_094, aCountLabel_095, aCountLabel_096, aCountLabel_097,
    aCountLabel_098, aCountLabel_099, aCountLabel_100, aCountLabel_101, aCountLabel_102, aCountLabel_103, aCountLabel_104, aCountLabel_105, aCountLabel_106, aCountLabel_107, aCountLabel_108, aCountLabel_109, aCountLabel_110, aCountLabel_111, aCountLabel_112, aCountLabel_113, aCountLabel_114, aCountLabel_115, aCountLabel_116, aCountLabel_117, aCountLabel_118, aCountLabel_119, aCountLabel_120, aCountLabel_121, aCountLabel_122, aCountLabel_123, aCountLabel_124, aCountLabel_125, aCountLabel_126,
    aCountLabel_127, aCountLabel_128, aCountLabel_129, aCountLabel_130, aCountLabel_131, aCountLabel_132, aCountLabel_133, aCountLabel_134, aCountLabel_135, aCountLabel_136, aCountLabel_137, aCountLabel_138, aCountLabel_139, aCountLabel_140, aCountLabel_141, aCountLabel_142, aCountLabel_143, aCountLabel_144, aCountLabel_145, aCountLabel_146, aCountLabel_147, aCountLabel_148, aCountLabel_149, aCountLabel_150, aCountLabel_151, aCountLabel_152, aCountLabel_153, aCountLabel_154, aCountLabel_155,
    aCountLabel_156, aCountLabel_157, aCountLabel_158, aCountLabel_159, aCountLabel_160, aCountLabel_161, aCountLabel_162, aCountLabel_163, aCountLabel_164, aCountLabel_165, aCountLabel_166, aCountLabel_167, aCountLabel_168, aCountLabel_169, aCountLabel_170, aCountLabel_171, aCountLabel_172, aCountLabel_173, aCountLabel_174, aCountLabel_175, aCountLabel_176, aCountLabel_177, aCountLabel_178, aCountLabel_179, aCountLabel_180, aCountLabel_181, aCountLabel_182, aCountLabel_183, aCountLabel_184,
    aCountLabel_185, aCountLabel_186, aCountLabel_187, aCountLabel_188, aCountLabel_189, aCountLabel_190, aCountLabel_191, aCountLabel_192, aCountLabel_193, aCountLabel_194, aCountLabel_195, aCountLabel_196, aCountLabel_197, aCountLabel_198, aCountLabel_199, aCountLabel_200, aCountLabel_201, aCountLabel_202, aCountLabel_203, aCountLabel_204, aCountLabel_205, aCountLabel_206, aCountLabel_207, aCountLabel_208, aCountLabel_209, aCountLabel_210, aCountLabel_211, aCountLabel_212, aCountLabel_213,
    aCountLabel_214, aCountLabel_215, aCountLabel_216, aCountLabel_217, aCountLabel_218, aCountLabel_219, aCountLabel_220, aCountLabel_221, aCountLabel_222, aCountLabel_223, aCountLabel_224, aCountLabel_225, aCountLabel_226, aCountLabel_227, aCountLabel_228, aCountLabel_229, aCountLabel_230, aCountLabel_231, aCountLabel_232, aCountLabel_233, aCountLabel_234, aCountLabel_235, aCountLabel_236, aCountLabel_237, aCountLabel_238, aCountLabel_239, aCountLabel_240, aCountLabel_241, aCountLabel_242,
    aCountLabel_243, aCountLabel_244, aCountLabel_245, aCountLabel_246, aCountLabel_247, aCountLabel_248, aCountLabel_249, aCountLabel_250, aCountLabel_251, aCountLabel_252, aCountLabel_253, aCountLabel_254, aCountLagerstroemiaLecythidaceae, aCountLamiaceaeundiff, aCountMacarangaEuphorbiaceae, aCountMalvaceaeundiff, aCountMimosapudicaMimosaceae, aCountMimosaceaeundiff, aCountMoraceaeundiff, aCountMyrtaceaeundiff, aCountOcimumLamiaceae, aCountOnagraceaeundiff, aCountPinaceaeundiff,
    aCountPoaceaeundiff, aCountRhamnaceaeundiff, aCountRubiaceaeundiff, aCountRumexPolygonaceae, aCountSchleicheraSapindaceae, aCountSerratulaAsteraceae, aCountSesamumPedaliaceae, aCountTheacaeaeCamellia, aCountTribulusZygophyllaceae, aCountTrifoliumpratenseFabaceae, aCountUlmusUlmaceae, aCountVernoniaAsteraceae, aCountXanthiumAsteraceae, aCountZeaPoaceae: integer; aStarchPrz: Double; aSUMnectariferousplantandstarch, aSUMPollennectariferousplants, aSUMPollennectarlessplants,
    aTOTALPolleninclnectarless: integer; aID: integer = 0): Integer;
begin
  try
//    if not prcIU_VisioImport.Connection.Connected
//    then prcIU_VisioImport.Connection.Connected := true;
    prcIU_VisioImport.Parameters.Refresh;
    prcIU_VisioImport.Parameters.ParamByName('@ImportiertWann').Value := aImportiertWann;
    TDataDB.StaticSetStringProcPara(prcIU_VisioImport.Parameters.ParamByName('@ImportiertAus'),aImportiertAus);
    TDataDB.StaticSetStringProcPara(prcIU_VisioImport.Parameters.ParamByName('@Studylevel1'),aStudylevel1);
    TDataDB.StaticSetStringProcPara(prcIU_VisioImport.Parameters.ParamByName('@Studylevel2'),aStudylevel2);
    TDataDB.StaticSetStringProcPara(prcIU_VisioImport.Parameters.ParamByName('@Studylevel3'),aStudylevel3);
    TDataDB.StaticSetStringProcPara(prcIU_VisioImport.Parameters.ParamByName('@Studylevel4'),aStudylevel4);
    TDataDB.StaticSetStringProcPara(prcIU_VisioImport.Parameters.ParamByName('@Name'),aName);
    TDataDB.StaticSetStringProcPara(prcIU_VisioImport.Parameters.ParamByName('@ImagePath'),aImagePath);
    TDataDB.StaticSetStringProcPara(prcIU_VisioImport.Parameters.ParamByName('@LayerDataPath'),aLayerDataPath);
    prcIU_VisioImport.Parameters.ParamByName('@CountAcaciaMimosaceae').Value := aCountAcaciaMimosaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountAcanthaceaeundiff').Value := aCountAcanthaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountAilanthusSimarubaceae').Value := aCountAilanthusSimarubaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountApiaceaeundiff').Value := aCountApiaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountArecaceaeundiff').Value := aCountArecaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountAsphodelusAsphodelaceae').Value := aCountAsphodelusAsphodelaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountBombacaceaeundiff').Value := aCountBombacaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountBombaxBombacaceae').Value := aCountBombaxBombacaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountBrassicaceaeundiff').Value := aCountBrassicaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountCitrusRutaceae').Value := aCountCitrusRutaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountCoriandrumApiaceae').Value := aCountCoriandrumApiaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountEchinopsAsteraceae').Value := aCountEchinopsAsteraceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountEucalyptusMyrtaceae').Value := aCountEucalyptusMyrtaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountEuphorbiaceaeundiff').Value := aCountEuphorbiaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountHyphaeneArecaceae').Value := aCountHyphaeneArecaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountLanneaAnacardiaceae').Value := aCountLanneaAnacardiaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountLeucaenaMimosaceae').Value := aCountLeucaenaMimosaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountLitchiSapindaceae').Value := aCountLitchiSapindaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountNigellaRanunculaceae').Value := aCountNigellaRanunculaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountProsopisFabaceae').Value := aCountProsopisFabaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountStarchnonPollen').Value := aCountStarchnonPollen;
    prcIU_VisioImport.Parameters.ParamByName('@CountSyzigiumMyrtaceae').Value := aCountSyzigiumMyrtaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountTinosporaMenispermaceae').Value := aCountTinosporaMenispermaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountTrifoliumFabaceae').Value := aCountTrifoliumFabaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountUndifferentiatedPollen').Value := aCountUndifferentiatedPollen;
    prcIU_VisioImport.Parameters.ParamByName('@CountAsteraceaeundiff').Value := aCountAsteraceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountCarthamusAsteraceae').Value := aCountCarthamusAsteraceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountCitrullusCucurbitaceae').Value := aCountCitrullusCucurbitaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountEuphorbiaEuphorbiaceae').Value := aCountEuphorbiaEuphorbiaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountPhoenixArecaceae').Value := aCountPhoenixArecaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountRicinusEuphorbiaceae').Value := aCountRicinusEuphorbiaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountTaraxacumAsteraceae').Value := aCountTaraxacumAsteraceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountTrachyspermumApiaceae').Value := aCountTrachyspermumApiaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountViciaFabaceae').Value := aCountViciaFabaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountAbutilonMalvaceae').Value := aCountAbutilonMalvaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountAlliaceaeundiff').Value := aCountAlliaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountAlternantheraAmaranthaceae').Value := aCountAlternantheraAmaranthaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountAnacardiaceaeundiff').Value := aCountAnacardiaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountArtemisiaAsteraceae').Value := aCountArtemisiaAsteraceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountBarringtoniaLecythidaceae').Value := aCountBarringtoniaLecythidaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountCalystegiaConvolvulaceae').Value := aCountCalystegiaConvolvulaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountCannabaceaeundiff').Value := aCountCannabaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountCaryophyllaceaeundiff').Value := aCountCaryophyllaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountChenopodiaceaeundiff').Value := aCountChenopodiaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountClerodendrumVerbenaceae').Value := aCountClerodendrumVerbenaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountCombretaceaeundiff').Value := aCountCombretaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountCommelinaceaeundiff').Value := aCountCommelinaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountConvolvulusConvolvulaceae').Value := aCountConvolvulusConvolvulaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountCrotonEuphorbiaceae').Value := aCountCrotonEuphorbiaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountCucumisCucurbitaceae').Value := aCountCucumisCucurbitaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountCyperaceaeundiff').Value := aCountCyperaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountFagopyrumPolygonaceae').Value := aCountFagopyrumPolygonaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountHygrophilaAcanthaceae').Value := aCountHygrophilaAcanthaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountJusticiaAcanthaceae').Value := aCountJusticiaAcanthaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_081').Value := aCountLabel_081;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_082').Value := aCountLabel_082;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_083').Value := aCountLabel_083;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_084').Value := aCountLabel_084;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_085').Value := aCountLabel_085;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_086').Value := aCountLabel_086;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_087').Value := aCountLabel_087;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_088').Value := aCountLabel_088;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_089').Value := aCountLabel_089;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_090').Value := aCountLabel_090;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_091').Value := aCountLabel_091;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_092').Value := aCountLabel_092;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_093').Value := aCountLabel_093;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_094').Value := aCountLabel_094;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_095').Value := aCountLabel_095;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_096').Value := aCountLabel_096;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_097').Value := aCountLabel_097;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_098').Value := aCountLabel_098;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_099').Value := aCountLabel_099;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_100').Value := aCountLabel_100;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_101').Value := aCountLabel_101;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_102').Value := aCountLabel_102;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_103').Value := aCountLabel_103;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_104').Value := aCountLabel_104;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_105').Value := aCountLabel_105;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_106').Value := aCountLabel_106;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_107').Value := aCountLabel_107;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_108').Value := aCountLabel_108;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_109').Value := aCountLabel_109;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_110').Value := aCountLabel_110;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_111').Value := aCountLabel_111;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_112').Value := aCountLabel_112;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_113').Value := aCountLabel_113;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_114').Value := aCountLabel_114;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_115').Value := aCountLabel_115;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_116').Value := aCountLabel_116;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_117').Value := aCountLabel_117;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_118').Value := aCountLabel_118;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_119').Value := aCountLabel_119;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_120').Value := aCountLabel_120;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_121').Value := aCountLabel_121;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_122').Value := aCountLabel_122;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_123').Value := aCountLabel_123;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_124').Value := aCountLabel_124;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_125').Value := aCountLabel_125;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_126').Value := aCountLabel_126;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_127').Value := aCountLabel_127;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_128').Value := aCountLabel_128;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_129').Value := aCountLabel_129;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_130').Value := aCountLabel_130;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_131').Value := aCountLabel_131;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_132').Value := aCountLabel_132;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_133').Value := aCountLabel_133;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_134').Value := aCountLabel_134;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_135').Value := aCountLabel_135;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_136').Value := aCountLabel_136;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_137').Value := aCountLabel_137;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_138').Value := aCountLabel_138;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_139').Value := aCountLabel_139;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_140').Value := aCountLabel_140;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_141').Value := aCountLabel_141;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_142').Value := aCountLabel_142;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_143').Value := aCountLabel_143;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_144').Value := aCountLabel_144;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_145').Value := aCountLabel_145;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_146').Value := aCountLabel_146;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_147').Value := aCountLabel_147;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_148').Value := aCountLabel_148;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_149').Value := aCountLabel_149;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_150').Value := aCountLabel_150;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_151').Value := aCountLabel_151;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_152').Value := aCountLabel_152;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_153').Value := aCountLabel_153;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_154').Value := aCountLabel_154;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_155').Value := aCountLabel_155;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_156').Value := aCountLabel_156;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_157').Value := aCountLabel_157;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_158').Value := aCountLabel_158;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_159').Value := aCountLabel_159;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_160').Value := aCountLabel_160;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_161').Value := aCountLabel_161;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_162').Value := aCountLabel_162;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_163').Value := aCountLabel_163;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_164').Value := aCountLabel_164;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_165').Value := aCountLabel_165;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_166').Value := aCountLabel_166;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_167').Value := aCountLabel_167;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_168').Value := aCountLabel_168;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_169').Value := aCountLabel_169;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_170').Value := aCountLabel_170;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_171').Value := aCountLabel_171;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_172').Value := aCountLabel_172;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_173').Value := aCountLabel_173;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_174').Value := aCountLabel_174;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_175').Value := aCountLabel_175;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_176').Value := aCountLabel_176;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_177').Value := aCountLabel_177;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_178').Value := aCountLabel_178;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_179').Value := aCountLabel_179;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_180').Value := aCountLabel_180;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_181').Value := aCountLabel_181;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_182').Value := aCountLabel_182;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_183').Value := aCountLabel_183;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_184').Value := aCountLabel_184;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_185').Value := aCountLabel_185;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_186').Value := aCountLabel_186;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_187').Value := aCountLabel_187;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_188').Value := aCountLabel_188;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_189').Value := aCountLabel_189;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_190').Value := aCountLabel_190;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_191').Value := aCountLabel_191;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_192').Value := aCountLabel_192;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_193').Value := aCountLabel_193;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_194').Value := aCountLabel_194;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_195').Value := aCountLabel_195;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_196').Value := aCountLabel_196;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_197').Value := aCountLabel_197;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_198').Value := aCountLabel_198;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_199').Value := aCountLabel_199;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_200').Value := aCountLabel_200;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_201').Value := aCountLabel_201;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_202').Value := aCountLabel_202;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_203').Value := aCountLabel_203;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_204').Value := aCountLabel_204;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_205').Value := aCountLabel_205;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_206').Value := aCountLabel_206;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_207').Value := aCountLabel_207;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_208').Value := aCountLabel_208;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_209').Value := aCountLabel_209;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_210').Value := aCountLabel_210;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_211').Value := aCountLabel_211;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_212').Value := aCountLabel_212;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_213').Value := aCountLabel_213;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_214').Value := aCountLabel_214;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_215').Value := aCountLabel_215;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_216').Value := aCountLabel_216;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_217').Value := aCountLabel_217;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_218').Value := aCountLabel_218;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_219').Value := aCountLabel_219;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_220').Value := aCountLabel_220;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_221').Value := aCountLabel_221;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_222').Value := aCountLabel_222;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_223').Value := aCountLabel_223;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_224').Value := aCountLabel_224;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_225').Value := aCountLabel_225;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_226').Value := aCountLabel_226;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_227').Value := aCountLabel_227;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_228').Value := aCountLabel_228;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_229').Value := aCountLabel_229;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_230').Value := aCountLabel_230;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_231').Value := aCountLabel_231;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_232').Value := aCountLabel_232;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_233').Value := aCountLabel_233;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_234').Value := aCountLabel_234;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_235').Value := aCountLabel_235;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_236').Value := aCountLabel_236;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_237').Value := aCountLabel_237;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_238').Value := aCountLabel_238;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_239').Value := aCountLabel_239;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_240').Value := aCountLabel_240;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_241').Value := aCountLabel_241;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_242').Value := aCountLabel_242;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_243').Value := aCountLabel_243;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_244').Value := aCountLabel_244;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_245').Value := aCountLabel_245;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_246').Value := aCountLabel_246;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_247').Value := aCountLabel_247;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_248').Value := aCountLabel_248;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_249').Value := aCountLabel_249;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_250').Value := aCountLabel_250;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_251').Value := aCountLabel_251;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_252').Value := aCountLabel_252;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_253').Value := aCountLabel_253;
    prcIU_VisioImport.Parameters.ParamByName('@CountLabel_254').Value := aCountLabel_254;
    prcIU_VisioImport.Parameters.ParamByName('@CountLagerstroemiaLecythidaceae').Value := aCountLagerstroemiaLecythidaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountLamiaceaeundiff').Value := aCountLamiaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountMacarangaEuphorbiaceae').Value := aCountMacarangaEuphorbiaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountMalvaceaeundiff').Value := aCountMalvaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountMimosapudicaMimosaceae').Value := aCountMimosapudicaMimosaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountMimosaceaeundiff').Value := aCountMimosaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountMoraceaeundiff').Value := aCountMoraceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountMyrtaceaeundiff').Value := aCountMyrtaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountOcimumLamiaceae').Value := aCountOcimumLamiaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountOnagraceaeundiff').Value := aCountOnagraceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountPinaceaeundiff').Value := aCountPinaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountPoaceaeundiff').Value := aCountPoaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountRhamnaceaeundiff').Value := aCountRhamnaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountRubiaceaeundiff').Value := aCountRubiaceaeundiff;
    prcIU_VisioImport.Parameters.ParamByName('@CountRumexPolygonaceae').Value := aCountRumexPolygonaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountSchleicheraSapindaceae').Value := aCountSchleicheraSapindaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountSerratulaAsteraceae').Value := aCountSerratulaAsteraceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountSesamumPedaliaceae').Value := aCountSesamumPedaliaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountTheacaeaeCamellia').Value := aCountTheacaeaeCamellia;
    prcIU_VisioImport.Parameters.ParamByName('@CountTribulusZygophyllaceae').Value := aCountTribulusZygophyllaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountTrifoliumpratenseFabaceae').Value := aCountTrifoliumpratenseFabaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountUlmusUlmaceae').Value := aCountUlmusUlmaceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountVernoniaAsteraceae').Value := aCountVernoniaAsteraceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountXanthiumAsteraceae').Value := aCountXanthiumAsteraceae;
    prcIU_VisioImport.Parameters.ParamByName('@CountZeaPoaceae').Value := aCountZeaPoaceae;
    prcIU_VisioImport.Parameters.ParamByName('@StarchPrz').Value := aStarchPrz;
    prcIU_VisioImport.Parameters.ParamByName('@SUMnectariferousplantandstarch').Value := aSUMnectariferousplantandstarch;
    prcIU_VisioImport.Parameters.ParamByName('@SUMPollennectariferousplants').Value := aSUMPollennectariferousplants;
    prcIU_VisioImport.Parameters.ParamByName('@SUMPollennectarlessplants').Value := aSUMPollennectarlessplants;
    prcIU_VisioImport.Parameters.ParamByName('@TOTALPolleninclnectarless').Value := aTOTALPolleninclnectarless;

    prcIU_VisioImport.ExecProc;
    result := prcIU_VisioImport.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do ELadisException.Create('TVisioDB.IU_VisioImport'+#13#10+E.Message);
  end;
end;

end.










