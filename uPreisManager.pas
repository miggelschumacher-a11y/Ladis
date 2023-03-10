unit uPreisManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPreisListe,
  uAnalyse, uAnalysenManager, uPaket, uPaketManager, System.Generics.Collections,uFixParaPreis,uFixPara,
  System.Generics.Defaults, uAnalysenPreis, uModulPreis, uFixParaManager, uPreis, Typen,CsvReader ,
  uStringlistEx, uInfoTextManager, uLadisProgressForm;

type
  TPreisManager = class(TInterfacedObject)
  private
    fAnalysenManager: TAnalysenManager;
    fConnectionString: string;
    fFixParaManager: TFixParaManager;
    fPaketManager: TPaketManager;
    fPreisListe: TPreisListe;
    fProgressbarData: TProgressbarHelper;
    function GetAnalysenListe: TAnalysenListe;
    function GetFixParaList: TFixParaList;
    function GetPaketList: TPaketList;
    function GetPreisOrdnerDASI: string;
  public
    type
      TPreisSpaltenCSV = (  Kategorie,
                            Bezeichnung,
                            Nummer,
                            VkPreis,
                            SonderPreis,
                            PreisKat2,
                            PreisKat4,
                            VkPreis2,
                            SatzNr);

    const
      cDelimiterCSV = ';';

    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    {{
    Erzeugt eine CSV-Datei der Preise und gibt den Dateinamen zurueck.
    }
    function ErzeugeDASI(const aDateiname: string = ''): string;
    procedure FuellePreisListe;
    procedure FuellePreisListeAusLadisAnalysen(aClearPreisListe: Boolean = false);
    procedure FuellePreisListeAusLadisFixPara(aClearPreisListe: Boolean = false);
    procedure FuellePreisListeAusLadisPaketen(aClearPreisListe: Boolean = false);
    procedure GetAnalysenPreise(aAnalysenPreise: TList<IModulPreis>);
    procedure GetFixParaPreise(aFixParaPreise: TFixParaPreisListe);
    procedure GetPaketPreise(aPaketPreise: TList<IModulPreis>);
    function RemoveDelimter(const aText: string): string;
    procedure SetzeAnalysePreisAusDASI(var aLadisAnalyse: AnalyseType; aCsvReader: TCsvReader; aZeile: Integer);
    procedure SetzeFixParaPreisAusDASI(var aLadisFixPara: ParaFixType; aCsvReader: TCsvReader; aZeile: Integer);
    procedure SetzePaketPreisAusDASI(var aLadisPaket: PaketType; aCsvReader: TCsvReader; aZeile: Integer);
    procedure SetzePreisAusDASI(const aCsvDateiname: string; aInfo: TStringlistEx);
    {{
    Fordert keinen Speicher an, sondern zeigt nur auf Liste aus TAnalysenManager
    }
    property AnalysenListe: TAnalysenListe read GetAnalysenListe;
    property FixParaList: TFixParaList read GetFixParaList;
    {{
    Fordert keinen Speicher an, sondern zeigt nur auf Liste aus TPaketManager
    }
    property PaketList: TPaketList read GetPaketList;
    property PreisListe: TPreisListe read FPreisListe write FPreisListe;
    property PreisOrdnerDASI: string read GetPreisOrdnerDASI;
  end;


implementation

uses Math, Calls, Sonstig, TypInfo, JclStrings, uDatei;

{
************************************************************************************************************************************************************************************************************************************************** TPreisManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TPreisManager.Create(const aConnectionString: string);
begin
  inherited Create;
  fPreisListe := TPreisListe.Create();
  fAnalysenManager := TAnalysenManager.Create();
  fConnectionString := aConnectionString;
  fPaketManager := TPaketManager.Create();
  fFixParaManager := TFixParaManager.Create();
  fProgressbarData := TProgressbarHelper.Create(Integer(self));
end;

destructor TPreisManager.Destroy;
begin
  FreeAndNil(fProgressbarData);
  FreeAndNil(fFixParaManager);
  FreeAndNil(fPaketManager);
  FreeAndNil(fAnalysenManager);
  FreeAndNil(fPreisListe);
  inherited Destroy;
end;

{{
Erzeugt eine CSV-Datei der Preise und gibt den Dateinamen zurueck.
}
function TPreisManager.ErzeugeDASI(const aDateiname: string = ''): string;
var
  mDateiname : string;
  mCsvDaten : TStringlistEx;
  mAnalyse :  TAnalyse;
  mPaket : TPaket;
  mFixPara : TFixPara;
  i : integer;
begin
  result := '';

  if(AnalysenListe.Count = 0)
  and(PaketList.Count = 0)
  and(FixParaList.Count= 0)
  then raise Exception.Create('TPreisManager.ErzeugeDASI -> Alle benötigten Listen sind leer!');

  mCsvDaten := TStringlistEx.Create;
  try
    if (Trim(aDateiname) = '') then
      mDateiname := TDatei.StaticUniqueFileName(PreisOrdnerDASI, 'Preise', '.csv', TUniqueFileTyp.uqfDateTime)
    else
      mDateiname := aDateiname;

    mCsvDaten.Add(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.Kategorie)) + cDelimiterCSV +
                  GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.Bezeichnung)) + cDelimiterCSV +
                  GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.Nummer)) + cDelimiterCSV +
                  GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.VkPreis)) + cDelimiterCSV +
                  GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.SonderPreis)) + cDelimiterCSV +
                  GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.PreisKat2)) + cDelimiterCSV +
                  GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.PreisKat4)) + cDelimiterCSV +
                  GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.VkPreis2)) + cDelimiterCSV +
                  GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.SatzNr)));

    TLadisProgressForm.StaticShowProgress('Preise',
                                          AnalysenListe.Count,
                                          'Erstelle Datensicherung --- Analysen-Preis-CSV-Daten',
                                          '', // aCaptionBottom1
                                          true, // aShowMemo,
                                          true, // aShowButton
                                          true, // aAutoClose
                                          false, // aResizeable
                                          true, // aFreeOnClose
                                          // TLadisProgressAction
                                          procedure(aLadisProgressForm: TLadisProgressForm)
                                          var
                                            i: integer;
                                          begin
                                            for I := 0 to AnalysenListe.Count-1
                                            do begin
                                              mAnalyse := AnalysenListe[i];

                                              aLadisProgressForm.ProgressBar1.StepBy(1);
                                              aLadisProgressForm.Memo.Lines.Add(Format('Analyse %d --- %s',[mAnalyse.LadisAnalyse.Nummer,Strip(mAnalyse.LadisAnalyse.Oberbegriff)]));
                                              Application.ProcessMessages;

                                              if aLadisProgressForm.Abbruch
                                              then break;

                                              mCsvDaten.Add (cPreisKategorie01[TPreisKategorie01.pkago01Analyse] + cDelimiterCSV +
                                                            RemoveDelimter(Strip(mAnalyse.LadisAnalyse.Oberbegriff)) + cDelimiterCSV +
                                                            IntToStr(mAnalyse.LadisAnalyse.Nummer)   + cDelimiterCSV +
                                                            FormatFloat('0.00', mAnalyse.LadisAnalyse.VkPreis[Integer(pkago02VkPreis)]) + cDelimiterCSV +
                                                            FormatFloat('0.00', mAnalyse.LadisAnalyse.VkPreis[Integer(pkago02SonderPreis)]) + cDelimiterCSV +
                                                            FormatFloat('0.00', mAnalyse.LadisAnalyse.VkPreis[Integer(pkago02PreisKat2)]) + cDelimiterCSV +
                                                            FormatFloat('0.00', mAnalyse.LadisAnalyse.VkPreis[Integer(pkago02PreisKat4)]) + cDelimiterCSV +
                                                            '' + cDelimiterCSV + // Kein VkPreis2
                                                            '' // Keine SatzNr
                                                            );
                                            end; //for

                                            aLadisProgressForm.ProgressBar1.Max := PaketList.Count;
                                            aLadisProgressForm.ProgressBar1.Position := 0;
                                            aLadisProgressForm.lbTopPanel1.Caption := 'Erstelle Datensicherung --- Paket-Preis-CSV-Daten';

                                            for I := 0 to PaketList.Count-1
                                            do begin
                                              mPaket := PaketList[i];

                                              aLadisProgressForm.ProgressBar1.StepBy(1);
                                              aLadisProgressForm.Memo.Lines.Add(Format('Paket %d --- %s',[mPaket.LadisPaket.Nummer,RemoveDelimter(Strip(mPaket.LadisPaket.Kuerzel))]));
                                              Application.ProcessMessages;

                                              mCsvDaten.Add(cPreisKategorie01[TPreisKategorie01.pkago01Paket] + cDelimiterCSV +
                                                            RemoveDelimter(Strip(mPaket.LadisPaket.Kuerzel)) + cDelimiterCSV +
                                                            IntToStr(mPaket.LadisPaket.Nummer)   + cDelimiterCSV +
                                                            FormatFloat('0.00', mPaket.LadisPaket.VkPreis[Integer(pkago02VkPreis)]) + cDelimiterCSV +
                                                            FormatFloat('0.00', mPaket.LadisPaket.VkPreis[Integer(pkago02SonderPreis)]) + cDelimiterCSV +
                                                            FormatFloat('0.00', mPaket.LadisPaket.VkPreis[Integer(pkago02PreisKat2)]) + cDelimiterCSV +
                                                            FormatFloat('0.00', mPaket.LadisPaket.VkPreis[Integer(pkago02PreisKat4)]) + cDelimiterCSV +
                                                            '' + cDelimiterCSV + // Kein VkPreis2
                                                            '' // Keine SatzNr
                                                            );
                                            end; //for

                                            aLadisProgressForm.ProgressBar1.Max := FixParaList.Count;
                                            aLadisProgressForm.ProgressBar1.Position := 0;
                                            aLadisProgressForm.lbTopPanel1.Caption := 'Erstelle Datensicherung --- Fix-Para-Preis-CSV-Daten';

                                            for I := 0 to FixParaList.Count-1
                                            do begin
                                              mFixPara := FixParaList[i];

                                              aLadisProgressForm.ProgressBar1.StepBy(1);
                                              aLadisProgressForm.Memo.Lines.Add(Format('Fix-Para %d --- %s',[mFixPara.ListNr,RemoveDelimter(Strip(mFixPara.LadisParaFix.TextD))]));
                                              Application.ProcessMessages;

                                              mCsvDaten.Add(cPreisKategorie01[TPreisKategorie01.pkago01Fix] + cDelimiterCSV +
                                                            RemoveDelimter(Strip(mFixPara.LadisParaFix.TextD)) + cDelimiterCSV +
                                                            IntToStr(mFixPara.ListNr) + cDelimiterCSV +
                                                            FormatFloat('0.00', mFixPara.LadisParaFix.Preis) + cDelimiterCSV +
                                                            '' + cDelimiterCSV + // Kein Sonderpreis
                                                            '' + cDelimiterCSV + // Kein PreisKat2
                                                            '' + cDelimiterCSV + // Kein PreisKat4
                                                            FormatFloat('0.00', mFixPara.LadisParaFix.Preis2) + cDelimiterCSV +
                                                            IntToStr(mFixPara.SatzNr));
                                            end; //for
                                          end // <<< // TLadisProgressAction
                                          );

//    fProgressbarData.Info := 'Erstelle Paket-Preis-CSV-Daten';
//    fProgressbarData.Max := PaketList.Count;
//    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarData));
//    for I := 0 to PaketList.Count-1 do begin
//      mPaket := PaketList[i];
//      mCsvDaten.Add(cPreisKategorie01[TPreisKategorie01.pkago01Paket] + cDelimiterCSV +
//                    RemoveDelimter(Strip(mPaket.LadisPaket.Kuerzel)) + cDelimiterCSV +
//                    IntToStr(mPaket.LadisPaket.Nummer)   + cDelimiterCSV +
//                    FormatFloat('0.00', mPaket.LadisPaket.VkPreis[Integer(pkago02VkPreis)]) + cDelimiterCSV +
//                    FormatFloat('0.00', mPaket.LadisPaket.VkPreis[Integer(pkago02SonderPreis)]) + cDelimiterCSV +
//                    FormatFloat('0.00', mPaket.LadisPaket.VkPreis[Integer(pkago02PreisKat2)]) + cDelimiterCSV +
//                    FormatFloat('0.00', mPaket.LadisPaket.VkPreis[Integer(pkago02PreisKat4)]) + cDelimiterCSV +
//                    '' + cDelimiterCSV + // Kein VkPreis2
//                    '' // Keine SatzNr
//                    );
//      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarData));
//    end; //for
//    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarData));

//    fProgressbarData.Info := 'Erstelle Fix-Para-Preis-CSV-Daten';
//    fProgressbarData.Max := FixParaList.Count;
//    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarData));
//    for I := 0 to FixParaList.Count-1 do begin
//      mFixPara := FixParaList[i];
//      mCsvDaten.Add(cPreisKategorie01[TPreisKategorie01.pkago01Fix] + cDelimiterCSV +
//                    RemoveDelimter(Strip(mFixPara.LadisParaFix.TextD)) + cDelimiterCSV +
//                    IntToStr(mFixPara.ListNr) + cDelimiterCSV +
//                    FormatFloat('0.00', mFixPara.LadisParaFix.Preis) + cDelimiterCSV +
//                    '' + cDelimiterCSV + // Kein Sonderpreis
//                    '' + cDelimiterCSV + // Kein PreisKat2
//                    '' + cDelimiterCSV + // Kein PreisKat4
//                    FormatFloat('0.00', mFixPara.LadisParaFix.Preis2) + cDelimiterCSV +
//                    IntToStr(mFixPara.SatzNr));
//      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarData));
//    end; //for
//    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarData));

    Application.ProcessMessages;
    if(mCsvDaten.Count > 0)
    then mCsvDaten.SaveToFile(mDateiname);
  finally
    FreeAndNil(mCsvDaten);
  end;
  result := mDateiName;
end;

procedure TPreisManager.FuellePreisListe;
begin
  fPreisListe.Clear;
  FuellePreisListeAusLadisAnalysen();
  FuellePreisListeAusLadisPaketen();
  FuellePreisListeAusLadisFixPara();
end;

procedure TPreisManager.FuellePreisListeAusLadisAnalysen(aClearPreisListe: Boolean = false);
var
  I: Integer;
  mPreis : TPreis;
  mAnalyse : TAnalyse;
  j: Integer;
  mAnalyseNrStr : string;
begin
  if aClearPreisListe then
    fPreisListe.Clear;
  fAnalysenManager.FuelleAnalysenListeAusLadis(false);
  fProgressbarData.Info := 'Erstelle Analysen-Liste';
  fProgressbarData.Max := fAnalysenManager.AnalysenListe.Count;
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarData));
  for I := 0 to fAnalysenManager.AnalysenListe.Count-1 do
  begin
    mAnalyse := fAnalysenManager.AnalysenListe[i];
    mAnalyseNrStr := IntToStr(mAnalyse.LadisAnalyse.Nummer);
    // VkPreis
    mPreis := TPreis.Create(TPreisKategorie01.pkago01Analyse,
                            TPreisKategorie02.pkago02VkPreis);
    mPreis.Key := mAnalyseNrStr;
    mPreis.Bezeichnung := Strip(mAnalyse.LadisAnalyse.Oberbegriff);
    mPreis.Preis := mAnalyse.LadisAnalyse.VkPreis[Integer(pkago02VkPreis)];
    fPreisListe.Add(mPreis);
    // PreisKat2
    mPreis := TPreis.Create(TPreisKategorie01.pkago01Analyse,
                            TPreisKategorie02.pkago02PreisKat2);
    mPreis.Key := mAnalyseNrStr;
    mPreis.Bezeichnung := Strip(mAnalyse.LadisAnalyse.Oberbegriff);
    mPreis.Preis := mAnalyse.LadisAnalyse.VkPreis[Integer(pkago02PreisKat2)];
    fPreisListe.Add(mPreis);
    // PreisKat4
    mPreis := TPreis.Create(TPreisKategorie01.pkago01Analyse,
                            TPreisKategorie02.pkago02PreisKat4);
    mPreis.Key := mAnalyseNrStr;
    mPreis.Bezeichnung := Strip(mAnalyse.LadisAnalyse.Oberbegriff);
    mPreis.Preis := mAnalyse.LadisAnalyse.VkPreis[Integer(pkago02PreisKat4)];
    fPreisListe.Add(mPreis);
    // Sonderpreis
    mPreis := TPreis.Create(TPreisKategorie01.pkago01Analyse,
                            TPreisKategorie02.pkago02SonderPreis);
    mPreis.Key := mAnalyseNrStr;
    mPreis.Bezeichnung := Strip(mAnalyse.LadisAnalyse.Oberbegriff);
    mPreis.Preis := mAnalyse.LadisAnalyse.VkPreis[Integer(pkago02SonderPreis)];
    fPreisListe.Add(mPreis);
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarData));
  end; //for
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarData));
end;

procedure TPreisManager.FuellePreisListeAusLadisFixPara(aClearPreisListe: Boolean = false);
var
  I: Integer;
  mPreis : TFixParaPreis;
  mFixPara : TFixPara;
  j: Integer;
  mFixParaNrStr : string;
begin
  if aClearPreisListe then
    fPreisListe.Clear;

  fFixParaManager.FuelleFixParaListeAusLadis(false);

  fProgressbarData.Info := 'Erstelle Fixpara-Liste';
  fProgressbarData.Max := fFixParaManager.FixParaList.Count;
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarData));
  for I := 0 to fFixParaManager.FixParaList.Count-1 do
  begin
    mFixPara := fFixParaManager.FixParaList[i];
    mFixParaNrStr := IntToStr(mFixPara.LadisParaFix.Nummer);
    // VkPreis
    mPreis := TFixParaPreis.Create();
    mPreis.ListNr := mFixPara.ListNr;
    mPreis.LadisSatzNr := mFixPara.SatzNr;
    mPreis.Key := mFixParaNrStr;
    mPreis.Bezeichnung := Strip(mFixPara.LadisParaFix.TextD);
    mPreis.Preis := mFixPara.LadisParaFix.Preis / 100;
    mPreis.Preis2 := mFixPara.LadisParaFix.Preis2 / 100;
    fPreisListe.Add(mPreis);
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarData));
  end; //for
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarData));
end;

procedure TPreisManager.FuellePreisListeAusLadisPaketen(aClearPreisListe: Boolean = false);
var
  I: Integer;
  mPreis : TPreis;
  mPaket : TPaket;
  j: Integer;
  mPaketNrStr : string;
begin
  if aClearPreisListe then
    fPreisListe.Clear;

  fPaketManager.FuellePaketListeAusLadis(false);

  fProgressbarData.Info := 'Erstelle Paket-Liste';
  fProgressbarData.Max := fPaketManager.PaketList.Count;
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(fProgressbarData));
  for I := 0 to fPaketManager.PaketList.Count-1 do
  begin
    mPaket := fPaketManager.PaketList[i];
    mPaketNrStr := IntToStr(mPaket.LadisPaket.Nummer);
    // VkPreis
    mPreis := TPreis.Create(TPreisKategorie01.pkago01Paket,
                            TPreisKategorie02.pkago02VkPreis);
    mPreis.Key := mPaketNrStr;
    mPreis.Bezeichnung := Strip(mPaket.LadisPaket.Kuerzel);
    mPreis.Preis := mPaket.LadisPaket.VkPreis[Integer(pkago02VkPreis)];
    fPreisListe.Add(mPreis);
    // PreisKat2
    mPreis := TPreis.Create(TPreisKategorie01.pkago01Paket,
                            TPreisKategorie02.pkago02PreisKat2);
    mPreis.Key := mPaketNrStr;
    mPreis.Bezeichnung := Strip(mPaket.LadisPaket.Kuerzel);
    mPreis.Preis := mPaket.LadisPaket.VkPreis[Integer(pkago02PreisKat2)];
    fPreisListe.Add(mPreis);
    // PreisKat4
    mPreis := TPreis.Create(TPreisKategorie01.pkago01Paket,
                            TPreisKategorie02.pkago02PreisKat4);
    mPreis.Key := mPaketNrStr;
    mPreis.Bezeichnung := Strip(mPaket.LadisPaket.Kuerzel);
    mPreis.Preis := mPaket.LadisPaket.VkPreis[Integer(pkago02PreisKat4)];
    fPreisListe.Add(mPreis);
    // Sonderpreis
    mPreis := TPreis.Create(TPreisKategorie01.pkago01Paket,
                            TPreisKategorie02.pkago02SonderPreis);
    mPreis.Key := mPaketNrStr;
    mPreis.Bezeichnung := Strip(mPaket.LadisPaket.Kuerzel);
    mPreis.Preis := mPaket.LadisPaket.VkPreis[Integer(pkago02SonderPreis)];
    fPreisListe.Add(mPreis);
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(fProgressbarData));
  end; //for
  SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(fProgressbarData));
end;

function TPreisManager.GetAnalysenListe: TAnalysenListe;
begin
  result := fAnalysenManager.AnalysenListe;
end;

procedure TPreisManager.GetAnalysenPreise(aAnalysenPreise: TList<IModulPreis>);
begin
  fPreisListe.ExtraktAnalysenPreise(aAnalysenPreise);
end;

function TPreisManager.GetFixParaList: TFixParaList;
begin
  result := fFixParaManager.FixParaList;
end;

procedure TPreisManager.GetFixParaPreise(aFixParaPreise: TFixParaPreisListe);
begin
  fPreisListe.ExtraktFixParaPreise(aFixParaPreise);
end;

function TPreisManager.GetPaketList: TPaketList;
begin
  result := fPaketManager.PaketList;
end;

procedure TPreisManager.GetPaketPreise(aPaketPreise: TList<IModulPreis>);
begin
  fPreisListe.ExtraktPaketPreise(aPaketPreise);
end;

function TPreisManager.GetPreisOrdnerDASI: string;
var
  mDateiPfad: string;
begin
  mDateiPfad := NormDirVZ + 'Preis-DASI\';
  ForceDirectories(mDateiPfad);
  result := mDateiPfad;
end;

function TPreisManager.RemoveDelimter(const aText: string): string;
var
  s : string;
begin
  s := aText;
  StrReplace(s,cDelimiterCSV,'',[rfReplaceAll]);
  result := s;
end;

procedure TPreisManager.SetzeAnalysePreisAusDASI(var aLadisAnalyse: AnalyseType; aCsvReader: TCsvReader; aZeile: Integer);
var
  s : string;
  mPreis : Double;
begin
  // VK-Preis
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.VkPreis)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisAnalyse.VkPreis[Integer(pkago02VkPreis)] := mPreis;
  // Sonderpreis
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.SonderPreis)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisAnalyse.VkPreis[Integer(pkago02SonderPreis)] := mPreis;
  // PreisKat2
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.PreisKat2)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisAnalyse.VkPreis[Integer(pkago02PreisKat2)] := mPreis;
  // PreisKat4
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.PreisKat4)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisAnalyse.VkPreis[Integer(pkago02PreisKat4)] := mPreis;
end;

procedure TPreisManager.SetzeFixParaPreisAusDASI(var aLadisFixPara: ParaFixType; aCsvReader: TCsvReader; aZeile: Integer);
var
  s : string;
  mPreis : Double;
begin
  // VK-Preis
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.VkPreis)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisFixPara.Preis := Trunc(mPreis);
  // VK-Preis2
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.VkPreis2)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisFixPara.Preis2 := Trunc(mPreis);
end;

procedure TPreisManager.SetzePaketPreisAusDASI(var aLadisPaket: PaketType; aCsvReader: TCsvReader; aZeile: Integer);
var
  s : string;
  mPreis : Double;
begin
  // VK-Preis
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.VkPreis)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisPaket.VkPreis[Integer(pkago02VkPreis)] := mPreis;
  // Sonderpreis
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.SonderPreis)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisPaket.VkPreis[Integer(pkago02SonderPreis)] := mPreis;
  // PreisKat2
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.PreisKat2)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisPaket.VkPreis[Integer(pkago02PreisKat2)] := mPreis;
  // PreisKat4
  s := aCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.PreisKat4)), aZeile);
  TryStrToFloat(s, mPreis);
  aLadisPaket.VkPreis[Integer(pkago02PreisKat4)] := mPreis;
end;

procedure TPreisManager.SetzePreisAusDASI(const aCsvDateiname: string; aInfo: TStringlistEx);
var
  mCsvReader : TCsvReader;
  I: Integer;
  s : string;
  mKategorieText : string;
  mAnalyse :  TAnalyse;
  mPaket : TPaket;
  mFixPara : TFixPara;
  mNummer : Integer;
  mSatzNr : Integer;
  mLadisAnalyse : AnalyseType;
  mLadisPaket : PaketType;
  mLadisFixPara : ParaFixType;
  mPreis : Double;
begin
  aInfo.Clear;

  if(Trim(aCsvDateiname) = '') then
    raise Exception.Create('TPreisManager.SetzePreisAusDASI -> Dateiname ist nicht gesetzt!');

  if (not FileExist(aCsvDateiname)) then
    raise Exception.CreateFmt('TPreisManager.SetzePreisAusDASI -> Datei "%s" existiert nicht!',[aCsvDateiname]);

  mCsvReader := TCsvReader.Create(nil);
  try
    mCsvReader.CommaSeparator := cDelimiterCSV;
    mCsvReader.QuoteDelimiter := ' ';
    mCsvReader.LoadFromFilename(aCsvDateiname);
    for I := 1 to mCsvReader.Linescount-1 do begin
      try
        mKategorieText := mCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.Kategorie)), i);
        s := mCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.Nummer)), i);
        if not TryStrToInt(s, mNummer) then
          raise EPreis.CreateFmt('Nummer %s ist ungueltig!', [s]);

        // Analysen-Zeile?
        if(mKategorieText = cPreisKategorie01[TPreisKategorie01.pkago01Analyse])then begin
          mAnalyse := AnalysenListe.FindByAnalyseNr(mNummer);
          if not Assigned(mAnalyse) then
            raise EPreis.CreateFmt('Analyse mit Nummer %d nicht in Liste gefunden!',[mNummer]);

          mLadisAnalyse := mAnalyse.LadisAnalyse;
          SetzeAnalysePreisAusDASI(mLadisAnalyse, mCsvReader, i);
          mAnalyse.LadisAnalyse := mLadisAnalyse;
          mAnalyse.SaveAnalyseArt;
          PostMessage(Application.MainFormHandle, cOnRefeshAnalyse, mLadisAnalyse.Nummer, 0);
        end //if
        // Paket-Zeile?
        else if(mKategorieText = cPreisKategorie01[TPreisKategorie01.pkago01Paket])then begin
          mPaket := PaketList.FindByPaketNr(mNummer);
          if not Assigned(mPaket) then
            raise EPreis.CreateFmt('Paket mit Nummer %d nicht in Liste gefunden!',[mNummer]);

          mLadisPaket := mPaket.LadisPaket;
          SetzePaketPreisAusDASI(mLadisPaket, mCsvReader, i);
          mPaket.LadisPaket := mLadisPaket;
          mPaket.SavePaket;
          PostMessage(Application.MainFormHandle, cOnRefeshPaket, mLadisPaket.Nummer, 0);
        end //if
        // FixPara-Zeile?
        else if(mKategorieText = cPreisKategorie01[TPreisKategorie01.pkago01Fix])then begin
          s := mCsvReader.GetValue(GetEnumName(TypeInfo(TPreisSpaltenCSV),Ord(TPreisSpaltenCSV.SatzNr)), i);
          if not TryStrToInt(s, mSatzNr) then
            raise EPreis.CreateFmt('Satz-Nr %s ist ungültig!', [s]);

          mFixPara := FixParaList.FindByFixListAndParaNr(mNummer,mSatzNr);
          if not Assigned(mFixPara) then
            raise EPreis.CreateFmt('Fix-Para mit Nummer %d und Satz-Nr. %d nicht in Liste gefunden!',[mNummer,mSatzNr]);

          mLadisFixPara := mFixPara.LadisParaFix;
          SetzeFixParaPreisAusDASI(mLadisFixPara,mCsvReader,i);
          mFixPara.LadisParaFix := mLadisFixPara;
          mFixPara.SaveParaFix;
          PostMessage(Application.MainFormHandle, cOnRefeshFixPara, mNummer,mSatzNr);
        end; //if

        Application.ProcessMessages;
      except
        on E : EPreis do
          aInfo.Add(Format('Datei "%s" Zeile: %d -> %s'  ,[aCsvDateiname,i+1,E.Message]));
      end;
    end; //for
  finally
    mCsvReader.Free;
  end;
end;



end.
