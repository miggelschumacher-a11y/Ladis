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
    procedure U_VisioImport(aID: Integer; const aPI: string; aAnalyseNr: integer);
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
  prcDoVisioImport.Parameters.Refresh;
  prcU_VisioImport.Parameters.Refresh;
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
    prcDoVisioImport.Parameters.ParamByName('@ImportiertWann').Value := aImportiertWann;
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@ImportiertAus'),aImportiertAus);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel1'),aStudylevel1);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel2'),aStudylevel2);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel3'),aStudylevel3);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Studylevel4'),aStudylevel4);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@Name'),aName);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@ImagePath'),aImagePath);
    TDataDB.StaticSetStringProcPara(prcDoVisioImport.Parameters.ParamByName('@LayerDataPath'),aLayerDataPath);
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
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_081').Value := aCountLabel_081;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_082').Value := aCountLabel_082;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_083').Value := aCountLabel_083;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_084').Value := aCountLabel_084;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_085').Value := aCountLabel_085;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_086').Value := aCountLabel_086;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_087').Value := aCountLabel_087;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_088').Value := aCountLabel_088;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_089').Value := aCountLabel_089;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_090').Value := aCountLabel_090;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_091').Value := aCountLabel_091;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_092').Value := aCountLabel_092;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_093').Value := aCountLabel_093;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_094').Value := aCountLabel_094;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_095').Value := aCountLabel_095;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_096').Value := aCountLabel_096;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_097').Value := aCountLabel_097;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_098').Value := aCountLabel_098;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_099').Value := aCountLabel_099;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_100').Value := aCountLabel_100;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_101').Value := aCountLabel_101;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_102').Value := aCountLabel_102;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_103').Value := aCountLabel_103;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_104').Value := aCountLabel_104;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_105').Value := aCountLabel_105;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_106').Value := aCountLabel_106;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_107').Value := aCountLabel_107;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_108').Value := aCountLabel_108;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_109').Value := aCountLabel_109;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_110').Value := aCountLabel_110;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_111').Value := aCountLabel_111;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_112').Value := aCountLabel_112;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_113').Value := aCountLabel_113;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_114').Value := aCountLabel_114;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_115').Value := aCountLabel_115;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_116').Value := aCountLabel_116;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_117').Value := aCountLabel_117;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_118').Value := aCountLabel_118;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_119').Value := aCountLabel_119;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_120').Value := aCountLabel_120;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_121').Value := aCountLabel_121;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_122').Value := aCountLabel_122;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_123').Value := aCountLabel_123;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_124').Value := aCountLabel_124;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_125').Value := aCountLabel_125;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_126').Value := aCountLabel_126;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_127').Value := aCountLabel_127;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_128').Value := aCountLabel_128;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_129').Value := aCountLabel_129;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_130').Value := aCountLabel_130;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_131').Value := aCountLabel_131;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_132').Value := aCountLabel_132;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_133').Value := aCountLabel_133;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_134').Value := aCountLabel_134;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_135').Value := aCountLabel_135;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_136').Value := aCountLabel_136;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_137').Value := aCountLabel_137;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_138').Value := aCountLabel_138;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_139').Value := aCountLabel_139;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_140').Value := aCountLabel_140;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_141').Value := aCountLabel_141;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_142').Value := aCountLabel_142;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_143').Value := aCountLabel_143;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_144').Value := aCountLabel_144;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_145').Value := aCountLabel_145;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_146').Value := aCountLabel_146;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_147').Value := aCountLabel_147;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_148').Value := aCountLabel_148;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_149').Value := aCountLabel_149;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_150').Value := aCountLabel_150;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_151').Value := aCountLabel_151;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_152').Value := aCountLabel_152;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_153').Value := aCountLabel_153;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_154').Value := aCountLabel_154;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_155').Value := aCountLabel_155;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_156').Value := aCountLabel_156;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_157').Value := aCountLabel_157;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_158').Value := aCountLabel_158;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_159').Value := aCountLabel_159;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_160').Value := aCountLabel_160;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_161').Value := aCountLabel_161;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_162').Value := aCountLabel_162;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_163').Value := aCountLabel_163;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_164').Value := aCountLabel_164;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_165').Value := aCountLabel_165;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_166').Value := aCountLabel_166;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_167').Value := aCountLabel_167;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_168').Value := aCountLabel_168;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_169').Value := aCountLabel_169;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_170').Value := aCountLabel_170;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_171').Value := aCountLabel_171;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_172').Value := aCountLabel_172;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_173').Value := aCountLabel_173;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_174').Value := aCountLabel_174;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_175').Value := aCountLabel_175;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_176').Value := aCountLabel_176;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_177').Value := aCountLabel_177;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_178').Value := aCountLabel_178;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_179').Value := aCountLabel_179;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_180').Value := aCountLabel_180;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_181').Value := aCountLabel_181;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_182').Value := aCountLabel_182;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_183').Value := aCountLabel_183;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_184').Value := aCountLabel_184;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_185').Value := aCountLabel_185;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_186').Value := aCountLabel_186;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_187').Value := aCountLabel_187;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_188').Value := aCountLabel_188;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_189').Value := aCountLabel_189;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_190').Value := aCountLabel_190;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_191').Value := aCountLabel_191;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_192').Value := aCountLabel_192;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_193').Value := aCountLabel_193;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_194').Value := aCountLabel_194;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_195').Value := aCountLabel_195;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_196').Value := aCountLabel_196;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_197').Value := aCountLabel_197;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_198').Value := aCountLabel_198;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_199').Value := aCountLabel_199;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_200').Value := aCountLabel_200;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_201').Value := aCountLabel_201;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_202').Value := aCountLabel_202;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_203').Value := aCountLabel_203;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_204').Value := aCountLabel_204;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_205').Value := aCountLabel_205;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_206').Value := aCountLabel_206;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_207').Value := aCountLabel_207;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_208').Value := aCountLabel_208;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_209').Value := aCountLabel_209;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_210').Value := aCountLabel_210;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_211').Value := aCountLabel_211;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_212').Value := aCountLabel_212;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_213').Value := aCountLabel_213;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_214').Value := aCountLabel_214;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_215').Value := aCountLabel_215;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_216').Value := aCountLabel_216;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_217').Value := aCountLabel_217;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_218').Value := aCountLabel_218;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_219').Value := aCountLabel_219;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_220').Value := aCountLabel_220;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_221').Value := aCountLabel_221;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_222').Value := aCountLabel_222;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_223').Value := aCountLabel_223;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_224').Value := aCountLabel_224;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_225').Value := aCountLabel_225;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_226').Value := aCountLabel_226;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_227').Value := aCountLabel_227;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_228').Value := aCountLabel_228;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_229').Value := aCountLabel_229;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_230').Value := aCountLabel_230;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_231').Value := aCountLabel_231;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_232').Value := aCountLabel_232;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_233').Value := aCountLabel_233;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_234').Value := aCountLabel_234;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_235').Value := aCountLabel_235;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_236').Value := aCountLabel_236;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_237').Value := aCountLabel_237;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_238').Value := aCountLabel_238;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_239').Value := aCountLabel_239;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_240').Value := aCountLabel_240;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_241').Value := aCountLabel_241;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_242').Value := aCountLabel_242;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_243').Value := aCountLabel_243;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_244').Value := aCountLabel_244;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_245').Value := aCountLabel_245;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_246').Value := aCountLabel_246;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_247').Value := aCountLabel_247;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_248').Value := aCountLabel_248;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_249').Value := aCountLabel_249;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_250').Value := aCountLabel_250;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_251').Value := aCountLabel_251;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_252').Value := aCountLabel_252;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_253').Value := aCountLabel_253;
    prcDoVisioImport.Parameters.ParamByName('@CountLabel_254').Value := aCountLabel_254;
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
    do ELadisException.Create('TVisioDB.IU_VisioImport'+#13#10+E.Message);
  end;
end;

procedure TVisioDB.U_VisioImport(aID: Integer; const aPI: string; aAnalyseNr: integer);
begin
end;


end.










