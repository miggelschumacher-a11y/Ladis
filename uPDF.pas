unit uPDF;

interface

uses
  System.SysUtils, System.Classes, gtPDFClasses, gtCstPDFDoc, gtExPDFDoc,Typen, uProbenAnalyse,
  gtExProPDFDoc, gtPDFDoc, Vcl.Graphics, Vcl.Printers, Types, ExtCtrls, uPoaPara, uStringlistEx,
  uPbVersand;

type
  TPdfNewPageFn = procedure of object;
  TPDFdm = class(TDataModule)
      gtPDFDoc: TgtPDFDocument;
  private
    const
      cKundeNr = 'KundeNr';
      cPI = 'PI';
      cPB = 'PB';
      cAnalyseNr = 'AnalyseNr';
      cUlfd = 'Ulfd';
      cDateiTyp = 'DateiTyp';
      cSprache = 'Sprache';
    var
      FNewPageFn: TPdfNewPageFn;
      fZielTyp: TZielTyp;
      fHFaktor: Double;
      fWFaktor: Double;
      fSprachen: TStringList;
      fStartMitNeuerSeite: Boolean;
      fAbgebrochen: Boolean;
      fMitInfo: Boolean;
      fPbSprache: TSprache;
    function PDFtoCanvasPrim(aCanvasHandle : Cardinal; const aInfoText : string): Boolean;
    procedure NewPage;
    procedure DoBeforeIdentData(aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp); virtual;
  protected
      fPDFdata: TMemoryStream;
      fInfoText: string;
    function PDFtoStreamPrim(aDest : TStream): Boolean; overload;
    function PDFtoStreamPrim(aDest : TStream; const aPDF_File : String): Boolean; overload;
    procedure Init; virtual; abstract;
  public
    constructor CreatePDF_01(aOwner: TComponent; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite, aMitInfo: Boolean);
    constructor CreatePDF_02(aOwner: TComponent; aNewPageFn: TPdfNewPageFn; aStartMitNeuerSeite, aMitInfo: Boolean);
    destructor Destroy; override;
    procedure DoIdentData(aZielTyp: TZielTyp; aIdentData: IBasisProbenAnalyse; aSprache: TSprache; aDateiTyp: TFormularTyp; aUeberschreiben: Boolean = true); overload;
    class function StaticPDFtoStreamEx(aDest, aPDF_Stream: TStream; const aInfoText: string; aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aStartMitNeuerSeite: Boolean): Boolean; overload; static;
    {{
    <param name="aPDF_File"> (String) </param>
    <param name="aPbListe"> (TStringList) </param>
    <param name="aPiListe"> (TStringList) </param>
    <param name="aListeLeeren"> (Boolean) </param>
    Laedt das PDF aus dem Parameter "aPDF-File",
    sucht darin alle PI- und PB-Nummer und kopiert
    diese in die jeweiligen Rueckgabe-Liste.
    }
    class procedure StaticExtractPB(const aPDF_File: String; aPbListe: TStringList; aDateiIndex, aDateiAnz: Integer; out aAbgebrochen: Boolean; aMitInfo: Boolean; aListeLeeren: Boolean = false); overload; static;
    {{
    Laedt das PDF aus dem Parameter "aPDF-File",
    sucht darin alle PI-Nummern und kopiert sie in die Rueckgabe-Liste.
    }
    class procedure StaticExtractPI(const aPDF_File: String; aPiListe: TStringList; aDateiIndex, aDateiAnz: Integer; aListeLeeren: Boolean = false); overload; static;
    class function StaticPDFtoStreamEx(aDest : TStream; const aPDF_File : String; aCanvasHandle : Cardinal): Boolean; overload; static;
    class function PDFtoCanvasEx(const aPDF_File: string; aCanvasHandle: Cardinal; const aInfoText: string; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean): Boolean; overload; static;
    function PDFtoCanvas(aPDF_Stream : TStream; aCanvasHandle : Cardinal; const aInfoText : string): Boolean; overload;
    function PDFtoCanvas(const aPDF_File : String ; aCanvasHandle : Cardinal; const aInfoText : string): Boolean; overload;
    procedure AppendPDF(aSprachen: TStringlist; aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp);
    function GetPdfData(aSprache: TSprache; aZielTyp: TZielTyp): Boolean; virtual; abstract;
    procedure NotOkHandler; virtual; abstract;
    procedure SpracheNotOk; virtual; abstract;
    //1 Sucht in der Datei “gtPDFDoc.FileName” nach allen Analysen-Nummern und gibt sie in „aAnalyseListe“ zurueck.
    procedure ExtractAnalysen(aAnalyseListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; aListeLeeren: Boolean = false);
    //1 Sucht in der Datei “gtPDFDoc.FileName” nach allen PI-Nummern und gibt sie in „aPiListe“ zurueck.
    procedure ExtractKundeNr(aDateiIndex, aDateiAnz: Integer; out aKundeNr: string);
    //1 Sucht in der Datei “gtPDFDoc.FileName” nach allen PI-Nummern und gibt sie in „aPiListe“ zurueck.
    procedure ExtractPI(aPiListe: TStringList; aDateiIndex, aDateiAnz: Integer; aListeLeeren: Boolean = false);
    procedure ExtractPruefbericht(aPB_VersandListe: TPbVersandListe; aDateiIndex, aDateiAnz: Integer; aSuchInKeywords: Boolean; aListeLeeren: Boolean = false); overload;
    procedure ExtractPruefbericht(aPbListe: TStringList; aDateiIndex, aDateiAnz: Integer; aListeLeeren: Boolean = false); overload;
    procedure DurchsuchenAbbrechen(Sender: TObject);
    class function StaticMakeIdentString(aKundeNr: Integer; aPI: LongWord; const aPbNr: string; aAnalyseNr, aUlfd: Integer; aDateiTyp: TFormularTyp; aSprache: TSprache): string; overload; static;
    class function StaticMakeIdentString(const aKundeNr, aPI, aPbNr, aAnalyseNr, aUlfd: string; aDateiTyp: TFormularTyp; aSprache: TSprache): string; overload; static;
    {{
    Sprache des PB bestimmen.
    Deutsch oder Englisch sind möglich.
    }
    function SucheSprache: TSprache;
    procedure SetIdentData(aCanvas: TCanvas; aIdentData: IBasisProbenAnalyse; aDateiTyp: TFormularTyp; aSprache: TSprache); virtual;
    procedure DoIdentData(aCanvas: TCanvas; aZielTyp: TZielTyp; aIdentData: IBasisProbenAnalyse; aSprache: TSprache; aNewPageFn: TPdfNewPageFn; aDateiTyp: TFormularTyp); overload;
    property HFaktor: Double read fHFaktor write fHFaktor;
    property WFaktor: Double read fWFaktor write fWFaktor;
    property ZielTyp: TZielTyp read fZielTyp write fZielTyp;
    property StartMitNeuerSeite: Boolean read fStartMitNeuerSeite write fStartMitNeuerSeite;
    property Abgebrochen: Boolean read fAbgebrochen;
    property MitInfo: Boolean read fMitInfo write fMitInfo;
    property PbSprache: TSprache read fPbSprache write fPbSprache;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{ TPDFdm }

uses
  Windows,InfoText, Forms, TypInfo, uPollenanalyse, Calls, Dialogs, IniFiles, Sonstig, JclStrings,
  System.IOUtils, uInfoTextManager, uException;

const
  // Die Zeilen mit der PB-Nr. sehen in Deutsch so aus "PRÜFBERICHT Nr. XXXXXXXXXX".
  // Die Zeilen mit der PB-Nr. sehen in Englisch so aus "ANALYSIS REPORT No. XXXXXXXXXX".
  // In beiden Faellen kann zusaetzlich ein Versions-Kz. -> Beispiel: "2102030229A".
  cPB_SuchText : array[TSprache.Deutsch..TSprache.Englisch] of string[30] = ('PRÜFBERICHT Nr.','ANALYSIS REPORT No.');
  cAnalyse_SuchText : array[TSprache.Deutsch..TSprache.Englisch] of string[30] = ('PRÜFAUFTRAG:','ANALYSIS REQUESTED:');
{
****************************************************************************************************************************************************************************************************************************************************** TPDFdm ******************************************************************************************************************************************************************************************************************************************************
}
constructor TPDFdm.CreatePDF_01(aOwner: TComponent; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite, aMitInfo: Boolean);
var
  // Die Werte zur Skalierung sind in der Ladis.ini
  mIni : TIniFile;
  mFilePath : string;
  mPrinter : TPrinter;
begin
  CreatePDF_02(aOwner, aNewPageFn, aStartMitNeuerSeite, aMitInfo);
  ZielTyp := aZielTyp;
  HFaktor := 625;
  WFaktor := 600;
 // Evt. muss die Skalierung ge�ndert werden.
  mFilePath := ExtractFilePath(ParamStr(0));
  mIni := TIniFile.Create(mFilePath + 'Ladis.ini');
  try
    if aZielTyp = TZielTyp.ztDrucker then
    begin
      HFaktor := mIni.ReadFloat('Pollenanalyse-Druck','Drucker-Faktor-Hoehe',HFaktor);
      WFaktor := mIni.ReadFloat('Pollenanalyse-Druck','Drucker-Faktor-Breite',WFaktor);
    end
    else if aZielTyp = TZielTyp.ztPDF then
    begin
      HFaktor := mIni.ReadFloat('Pollenanalyse-Druck','PDF-Faktor-Hoehe',HFaktor);
      WFaktor := mIni.ReadFloat('Pollenanalyse-Druck','PDF-Faktor-Breite',WFaktor);
    end;
    HFaktor := HFaktor / 100;
    WFaktor := WFaktor / 100;
  finally
    mIni.Free;
  end;
 fMitInfo := aMitInfo;
end;

constructor TPDFdm.CreatePDF_02(aOwner: TComponent; aNewPageFn: TPdfNewPageFn; aStartMitNeuerSeite, aMitInfo: Boolean);
begin
  inherited Create(aOwner);
  FNewPageFn := aNewPageFn;
  fPDFdata := TMemoryStream.Create();
  fSprachen := TStringList.Create();
  Init();
  fStartMitNeuerSeite := aStartMitNeuerSeite;
  fMitInfo := aMitInfo;
end;

destructor TPDFdm.Destroy;
begin
  FreeAndNil(fSprachen);
  FreeAndNil(fPDFdata);
  inherited Destroy;
end;

procedure TPDFdm.AppendPDF(aSprachen: TStringlist; aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp);
var
  mAktuelleSprache : TSprache;
  mOk : Boolean;
  i : integer;
  mPDFdm : TPDFdm;
begin
  try
    mOk := false;
    fSprachen.Clear;
    fSprachen.AddStrings(aSprachen);

    if aSprachen.Count = 0 then
      SpracheNotOk;

    for I := 0 to fSprachen.Count-1 do
    begin
      // PDF-Daten aus DB oder Datei laden.
      mAktuelleSprache := TSprache(GetEnumValue(TypeInfo(TSprache), aSprachen[i]));
      if GetPdfData(mAktuelleSprache, aZielTyp) then
      begin
        mOk := true;
        PDFtoCanvas(fPDFdata, aCanvasHandle, fInfoText + ' ('+aSprachen[i]+')')
      end;
    end;

    if not mOk then
      NotOkHandler;
  except
    on E : Exception do
    begin
      LadisMessage(E.Message,mtWarning);
      Exit;
    end;
  end;
end;

procedure TPDFdm.DoBeforeIdentData(aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp);
var
  // Ist hier nur Dummy, muss aber an "AppendPDF" uebergeben werden,
  // weil dort geprueft wird, ob mind. eine Sprache gesetzt ist.
  // Wenn das nicht der Fall ist, wirft "AppendPDF" eine Exception!
  mSprachen : TStringlist;
begin
  mSprachen := TStringlist.Create;
  try
    mSprachen.Add(GetEnumName(TypeInfo(TSprache), Ord(TSprache.Englisch)));
    AppendPDF(mSprachen,aCanvasHandle,aNewPageFn,aZielTyp);
  finally
    mSprachen.Free;
  end;
end;

procedure TPDFdm.DoIdentData(aCanvas: TCanvas; aZielTyp: TZielTyp; aIdentData: IBasisProbenAnalyse; aSprache: TSprache; aNewPageFn: TPdfNewPageFn; aDateiTyp: TFormularTyp);
begin
  DoBeforeIdentData(aCanvas.Handle, aNewPageFn, aZielTyp);
  SetIdentData(aCanvas, aIdentData, aDateiTyp, aSprache);
end;

procedure TPDFdm.DoIdentData(aZielTyp: TZielTyp; aIdentData: IBasisProbenAnalyse; aSprache: TSprache; aDateiTyp: TFormularTyp; aUeberschreiben: Boolean = true);
var
  mKeywordsLines : TStringList;
begin
  if GetPdfData(aSprache, aZielTyp)
  then begin
    mKeywordsLines := TStringList.Create;
    try
      mKeywordsLines.Sorted := true;
      mKeywordsLines.Duplicates := TDuplicates.dupIgnore;

      if aUeberschreiben
      then gtPDFDoc.DocInfo.Keywords := '';

      if (Trim(gtPDFDoc.DocInfo.Keywords) <> '')
      then mKeywordsLines.Text := gtPDFDoc.DocInfo.Keywords;

      mKeywordsLines.Add(TPDFdm.StaticMakeIdentString( IntToStr(aIdentData.KundeNr),
                                                       IntToStr(aIdentData.PI),
                                                       IntToStr(aIdentData.PB),
                                                       aIdentData.Analyse,
                                                       IntToStr(aIdentData.Ulfd),
                                                       aDateiTyp,
                                                       aSprache));

      gtPDFDoc.DocInfo.Keywords := mKeywordsLines.Text;
      gtPDFDoc.SaveChanges();
    finally
      mKeywordsLines.Free;
    end;
  end;
end;

procedure TPDFdm.DurchsuchenAbbrechen(Sender: TObject);
begin
  fAbgebrochen := true;
end;

//1 Sucht in der Datei “gtPDFDoc.FileName” nach allen Analysen-Nummern und gibt sie in „aAnalyseListe“ zurueck.
procedure TPDFdm.ExtractAnalysen(aAnalyseListe: TStringListEx; aDateiIndex, aDateiAnz: Integer; aListeLeeren: Boolean = false);
var
  s,s1 : string;
  mProgressbarData : TProgressbarHelper;
  mSearch : TgtSearchElement;
  mFoundList : TgtStringlist;
begin
  mProgressbarData := TProgressbarHelper.Create(Integer(self), DurchsuchenAbbrechen);
  mFoundList := TgtStringlist.Create;
  try
    if MitInfo
    then begin
      mProgressbarData.Max := gtPDFDoc.PageCount;
      mProgressbarData.Info := Format('Suche Analyse-Nummern in "%s" --- Datei %d/%d',[TPath.GetFileName(gtPDFDoc.FileName),aDateiIndex,aDateiAnz]);
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    end;

    if aListeLeeren
    then aAnalyseListe.Clear;

    if Abgebrochen
    then exit;

    if MitInfo
    then begin
      mProgressbarData.UntenText := 'Suche Analyse-Nummer';
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));
    end;

    mSearch := gtPDFDoc.SearchFirst(cAnalyse_SuchText[PbSprache], [stCaseSensitive]);
    // Wurde der Suchbegriff gefunden?
    if not Assigned(mSearch)
    then begin
      // Der Suchbegriff wurde nicht gefunden.
      // Abbruch
      if MitInfo
      then begin
        mProgressbarData.Max := gtPDFDoc.PageCount;
        mProgressbarData.Info := Format('Datei "%s" --- Keine Analysen-Nr. gefunden!',[TPath.GetFileName(gtPDFDoc.FileName)]);
        SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
      end;
      exit;
    end;

    repeat
      // Der Suchbegriff wurde gefunden.
      if Abgebrochen
      then exit;

      if MitInfo
      then SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));

//      gtPDFDoc.SearchInPage(i, cPB_SuchText[fPbSprache], [stCaseSensitive], mFoundList);

      // Wurde eine Analysen-Nr. gefunden?
      if not Assigned(mSearch)
      then
        // Es wurde keine Analysen-Nr. gefunden.
        // Abbruch
        break;

     // Es wurde eine Analysen-Nr. gefunden.
     // ANALYSIS REQUESTED: Honey profiling by NMR (017700)
      s := StrAfter(cAnalyse_SuchText[PbSprache], mSearch.Line);
      s1 := StrReverse(s);
      s1 := JclStrings.StrBefore('(',s1);
      JclStrings.StrReplace(s1,')', '', []);
      s1 := StrReverse(s1);
      aAnalyseListe.Add(s1);
      mSearch := gtPDFDoc.SearchNext(mSearch);
    until not Assigned(mSearch);
  finally
    mFoundList.Free;
    if MitInfo
    then begin
      mProgressbarData.UntenText := Format('Datei "%s" --- Suche nach PI abgeschlossen!',[TPath.GetFileName(gtPDFDoc.FileName)]);
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
    end;
    mProgressbarData.Free;
  end;
end;

//1 Sucht in der Datei “gtPDFDoc.FileName” nach allen PI-Nummern und gibt sie in „aPiListe“ zurueck.
procedure TPDFdm.ExtractKundeNr(aDateiIndex, aDateiAnz: Integer; out aKundeNr: string);
var
  s : string;
  mProgressbarData : TProgressbarHelper;
  mSearch : TgtSearchElement;
begin
  aKundeNr := '';

  mProgressbarData := TProgressbarHelper.Create(Integer(self), DurchsuchenAbbrechen);
  try
    if MitInfo
    then begin
      mProgressbarData.Max := gtPDFDoc.PageCount;
      mProgressbarData.Info := Format('Suche Kunde in "%s" --- Datei %d/%d',[TPath.GetFileName(gtPDFDoc.FileName),aDateiIndex,aDateiAnz]);
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    end;

    if Abgebrochen
    then exit;

    mSearch := gtPDFDoc.SearchFirst(cKundeNrStart, [stCaseSensitive]);
    if MitInfo
    then mProgressbarData.UntenText := 'Suche Kunde';

    if MitInfo
    then SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));

    // Wurde der Suchbegriff gefunden?
    if not Assigned(mSearch)
    or Abgebrochen
    then
      // Der Suchbegriff wurde nicht gefunden.
      // Abbruch
      exit;

     s := JclStrings.StrRemoveChars(StrAfter(cKundeNrStart, mSearch.Line), [' ']);
     s := JclStrings.StrRemoveChars(StrBefore(cKundeNrEnde, s), [' ']);
     if StrIsDigit(s)
     then aKundeNr := s;
  finally
    if MitInfo
    then begin
      mProgressbarData.UntenText := Format('Datei "%s" --- Suche nach PI abgeschlossen!',[TPath.GetFileName(gtPDFDoc.FileName)]);
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
    end;
    mProgressbarData.Free;
  end;
end;

//1 Sucht in der Datei “gtPDFDoc.FileName” nach allen PI-Nummern und gibt sie in „aPiListe“ zurueck.
procedure TPDFdm.ExtractPI(aPiListe: TStringList; aDateiIndex, aDateiAnz: Integer; aListeLeeren: Boolean = false);
var
  s : string;
  mProgressbarData : TProgressbarHelper;
  mSearch : TgtSearchElement;
begin
  mProgressbarData := TProgressbarHelper.Create(Integer(self), DurchsuchenAbbrechen);
  try
    if MitInfo then begin
      mProgressbarData.Max := gtPDFDoc.PageCount;
      mProgressbarData.Info := Format('Suche PI in "%s" --- Datei %d/%d',[TPath.GetFileName(gtPDFDoc.FileName),aDateiIndex,aDateiAnz]);
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    end;

    if aListeLeeren then
      aPiListe.Clear;

    if Abgebrochen then
      exit;

    mSearch := gtPDFDoc.SearchFirst('PI', [stCaseSensitive]);
    if MitInfo then
      mProgressbarData.UntenText := 'Suche PI';
    repeat
      if MitInfo then
        SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));
      // Wurde der Suchbegriff gefunden?
      if not Assigned(mSearch) then
        // Der Suchbegriff wurde nicht gefunden.
        // Abbruch
        break;
      // Der Suchbegriff wurde gefunden.
      if Abgebrochen then
        exit;

      // Die PI in den Pruefberichten (egal in welcher Sprache) hat dieses Format: PIXXXXXXXXXX
       s := JclStrings.StrRemoveChars(StrAfter('PI', mSearch.Line), [' ']);
       if StrIsDigit(s) and (Length(s) = 10) then begin
         aPiListe.Add(s);
//         break;
       end;
       mSearch := gtPDFDoc.SearchNext(mSearch);
    until not Assigned(mSearch);
  finally
    if MitInfo then begin
      mProgressbarData.UntenText := Format('Datei "%s" --- Suche nach PI abgeschlossen!',[TPath.GetFileName(gtPDFDoc.FileName)]);
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
    end;
    mProgressbarData.Free;
  end;
end;

procedure TPDFdm.ExtractPruefbericht(aPB_VersandListe: TPbVersandListe; aDateiIndex, aDateiAnz: Integer; aSuchInKeywords: Boolean; aListeLeeren: Boolean = false);
var
  s : string;
  mFormularTyp,
  mUlfd, mKundeNr : integer;
  mPi64: Int64;
  mCurrentPage : integer;
  i,j: Integer;
  mProgressbarData : TProgressbarHelper;
  mPbVersand : TPbVersand;
  mSearch : TgtSearchElement;
  mIdentTexte : TStringlist;
  mIdentListe: TStringlist;
  mFindList: TPbVersandListe;
begin
  mProgressbarData := TProgressbarHelper.Create(Integer(self),DurchsuchenAbbrechen);
  mIdentListe:= TStringlist.Create;
  mFindList:= TPbVersandListe.Create;
  try
    mIdentListe.Sorted := true;
    mIdentListe.Duplicates := TDuplicates.dupIgnore;;

    if MitInfo
    then begin
      mProgressbarData.Info := Format('Suche Identifikationen in "%s" --- Datei %d/%d',[TPath.GetFileName(gtPDFDoc.FileName), aDateiIndex, aDateiAnz]);
      mProgressbarData.Max := gtPDFDoc.PageCount;
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    end;

    if aListeLeeren
    then aPB_VersandListe.Clear;

    if aSuchInKeywords
    then mIdentListe.Text := gtPDFDoc.DocInfo.Keywords
    else begin
      mSearch := gtPDFDoc.SearchFirst(cID_String_Start, [stCaseSensitive]);
      repeat
        if Assigned(mSearch)
        then mIdentListe.Add(mSearch.Line);
        mSearch := gtPDFDoc.SearchNext(mSearch);
      until not Assigned(mSearch);
    end;//if

    // Wurde der Suchbegriff gefunden?
    if (mIdentListe.Count <= 0)
    then begin
      // Der Suchbegriff wurde nicht gefunden.
      // Abbruch
      if MitInfo
      then begin
        mProgressbarData.Max := gtPDFDoc.PageCount;
        mProgressbarData.Info := Format('Datei "%s" --- Keine Identifikationen gefunden!',[TPath.GetFileName(gtPDFDoc.FileName)]);
        SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
      end;
      exit;
    end;

    mIdentTexte := TStringlist.Create;
    try
      mIdentTexte.Delimiter := ';';
      for i := 0 to mIdentListe.Count-1
      do begin
        // Der Suchbegriff wurde gefunden.
        if Abgebrochen
        then exit;

        if MitInfo
        then SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));

        // Es wurde eine Identifikation gefunden.
        s := mIdentListe[i];
        if (Trim(s) = '')
        then continue;

        StrReplace(s,cID_String_Start,'',[]);
        StrReplace(s,cID_String_Ende,'',[]);
        mIdentTexte.DelimitedText := s;

        TryStrToInt(mIdentTexte.Values[TPDFdm.cDateiTyp],mFormularTyp);
        if not(TFormularTyp(mFormularTyp) in  [ TFormularTyp.ftPruefberichtPDF,
                                                TFormularTyp.ftWirkstoff,
                                                TFormularTyp.ftZusatzInfo,
                                                TFormularTyp.ftBruker,
                                                TFormularTyp.ftArfd])
        then mFormularTyp := Integer(TFormularTyp.ftUnbestimmt);

        TryStrToInt64(mIdentTexte.Values[TPDFdm.cPI],mPi64);
        TryStrToInt(mIdentTexte.Values[TPDFdm.cKundeNr],mKundeNr);
        TryStrToInt(mIdentTexte.Values[TPDFdm.cUlfd],mUlfd);

        mFindList.Clear;
        if aPB_VersandListe.FindPbKundeFormularTypDatei(
              TPath.GetFileName(gtPDFDoc.FileName),
              mKundeNr,
              TFormularTyp(mFormularTyp),
              mIdentTexte.Values[cPB],
              mFindList)
        then continue;

        aPB_VersandListe.Add(
          TPbVersand.Create(
              gtPDFDoc.FileName,
              mIdentTexte.Values[cPB],
              mPi64,
              mIdentTexte.Values[cAnalyseNr],
              '', // Strip(mAnalyse.LadisAnalyse.Oberbegriff),
              0, // DatasetRowID
              mKundeNr, //
              '', //
              false, // EigeneMail
              TPbVersandStatus.pbvsNeu,
              true, // aOk,
              mUlfd, // mPruefSatz.LadisPruefsatz.ULfd,
              '', // mBemerkungPI.Text,
              '', //
              0, // DbID
              FormatDateTime(cStrTimeStamp,TFile.GetLastWriteTime(gtPDFDoc.FileName)),
              TFormularTyp(mFormularTyp),
              false,
              0,// PaNr
              '' // Portal-Notizen
              ));
      end;// for
     finally
       mIdentTexte.Free;
     end;

     if MitInfo
     then begin
       mProgressbarData.UntenText := Format('Datei "%s" --- Suche nach PB abgeschlossen!',[TPath.GetFileName(gtPDFDoc.FileName)]);
       SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
     end;
  finally
    mIdentListe.Free;
    mFindList.Free;
    mProgressbarData.Free;
  end;
end;

procedure TPDFdm.ExtractPruefbericht(aPbListe: TStringList; aDateiIndex, aDateiAnz: Integer; aListeLeeren: Boolean = false);
//const
  // Die Zeilen mit der PB-Nr. sehen in Deutsch so aus "PRÜFBERICHT Nr. XXXXXXXXXX".
  // Die Zeilen mit der PB-Nr. sehen in Englisch so aus "ANALYSIS REPORT No. XXXXXXXXXX".
  // In beiden Faellen kann zusaetzlich ein Versions-Kz. -> Beispiel: "2102030229A".
//  cSuchText : array[TSprache.Deutsch..TSprache.Englisch] of string[30] = ('PRÜFBERICHT Nr.','ANALYSIS REPORT No.');
var
  mPbNrOhneVersion,mPbNrMitVersion : string;
  mCurrentPage : integer;
  mFoundList : TgtStringlist;
  j, mSprachZaehler: Integer;
  mProgressbarData : TProgressbarHelper;
begin
  mFoundList := TgtStringlist.Create;
  try
    mFoundList.Sorted := true;
    // Jede PB-Nummer nur einmal in Liste aufnehmen
    mFoundList.Duplicates := TDuplicates.dupIgnore;

    if MitInfo
    then begin
      mProgressbarData := TProgressbarHelper.Create(Integer(self),DurchsuchenAbbrechen);
      mProgressbarData.Info := Format('Suche PB in "%s" --- Datei %d/%d',[TPath.GetFileName(gtPDFDoc.FileName), aDateiIndex, aDateiAnz]);
      mProgressbarData.Max := gtPDFDoc.PageCount;
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    end;

    if aListeLeeren
    then aPbListe.Clear;

    try
      // Alle Seiten des PB durchlaufen
      for mCurrentPage := 1 to gtPDFDoc.PageCount
      do begin
        if Abgebrochen then
          exit;

        mFoundList.Clear;
        if MitInfo
        then begin
          mProgressbarData.UntenText := Format('Suche PB auf Seite %d/%d',[mCurrentPage,gtPDFDoc.PageCount]);
          SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));
        end;
        gtPDFDoc.SearchInPage(mCurrentPage, cPB_SuchText[fPbSprache], [stCaseSensitive], mFoundList);

        for j := 0 to mFoundList.Count-1
        do begin
          if Abgebrochen
          then exit;

          mPbNrMitVersion := JclStrings.StrRemoveChars(StrAfter(cPB_SuchText[fPbSprache], mFoundList[j]), [' ']);
          // String auf 10 Zeichen begrenzen.
          // Sonst werden solche Dateien  "PI2102030229A.pdf" uebergangen.
          mPbNrOhneVersion := Copy(mPbNrMitVersion,1,10);
          // Pruefberichts-Nr gefunden?
          // In "mPbNrOhneVersion" duerfen jetzt nur noch genau 10 Ziffern enthalten sein.
          if StrIsDigit(mPbNrOhneVersion)
          and (Length(mPbNrOhneVersion) = 10)
          // Wenn noch nicht in der Liste vorhanden, "mPbNrMitVersion" aufnehmen.
          // TDuplicates.dupIgnore kann fuer "aPbListe" nicht verwendet werden,
          // weil dies eine automatische Sortierung nach sich zieht, die hier nicht stattfinden darf,
          // denn die Liste soll die Reihenfolge der PB-Nummern im PDF widerspiegeln.
          and (aPbListe.IndexOf(mPbNrMitVersion) = -1)
          then begin
            // Pruefberichts-Nr gefunden
            aPbListe.Add(mPbNrMitVersion);
          end;
        end;//for
      end;//for
    finally
      if MitInfo
      then begin
        mProgressbarData.UntenText := Format('Datei "%s" --- Suche nach PB abgeschlossen!',[TPath.GetFileName(gtPDFDoc.FileName)]);
        SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
      end;
    end;
  finally
    mFoundList.Free;
    mProgressbarData.Free;
  end;
end;

procedure TPDFdm.NewPage;
begin
  if not Assigned(FNewPageFn)
  then
    { TODO : Fehler -> TPDFdm.NewPage }
    raise Exception.Create('TPDFdm.NewPage');
  FNewPageFn();
end;

function TPDFdm.PDFtoCanvas(const aPDF_File : String ; aCanvasHandle : Cardinal; const aInfoText : string): Boolean;
begin
  if not gtPDFDoc.LoadFromFile(aPDF_File)
  then raise Exception.CreateFmt('TPDFdm.PDFtoCanvas -> %s',[aPDF_File]);
  PDFtoCanvasPrim(aCanvasHandle, aInfoText);
end;

function TPDFdm.PDFtoCanvas(aPDF_Stream : TStream; aCanvasHandle : Cardinal; const aInfoText : string): Boolean;
begin
  if not gtPDFDoc.LoadFromStream(aPDF_Stream) then
  begin
    { TODO : Fehler -> gtPDFDoc.LoadFromStream(aPDF_Stream) }
    raise Exception.Create('Fehlermeldung');
  end;
  PDFtoCanvasPrim(aCanvasHandle, aInfoText);
end;

class function TPDFdm.PDFtoCanvasEx(const aPDF_File: string; aCanvasHandle: Cardinal; const aInfoText: string; aNewPageFn: TPdfNewPageFn; aZielTyp: TZielTyp; aStartMitNeuerSeite: Boolean): Boolean;
var
  mPDFdm : TPDFdm;
begin
  mPDFdm := TPDFdm.CreatePDF_01(nil,aNewPageFn, aZielTyp, aStartMitNeuerSeite, false);
  try
    mPDFdm.PDFtoCanvas(aPDF_File, aCanvasHandle, aInfoText);
  finally
    mPDFdm.Free;
  end;
end;

function TPDFdm.PDFtoCanvasPrim(aCanvasHandle : Cardinal; const aInfoText : string): Boolean;
var
  i : integer;
  mPageSize : TgtPageSize;
  mInfo : TInfoTextanzeige;
begin
  result := false;
  if(gtPDFDoc.PageCount = 0)then
    exit;

  if StartMitNeuerSeite then
    NewPage();

  mInfo := TInfoTextanzeige.Create(self);
  try
    Application.MainForm.Enabled := false;
    mInfo.ProgressBar.Max := gtPDFDoc.PageCount;
    mInfo.SetText(aInfoText);
    for i := 0 to gtPDFDoc.PageCount-1 do
    begin
      mPageSize := gtPDFDoc.GetPageSize(i+1,muPixels);
      gtPDFDoc.RenderToDC(aCanvasHandle, //Printer.Canvas.Handle,
                          System.Round(mPageSize.Width * WFaktor),
                          System.Round(mPageSize.Height * HFaktor),
                          i+1,     // Page number
                          120,     // Horizontal DPI
                          120,     // Vertical DPI
                          0,              // Angle of rotation
                          True,           // Enable anti-aliasing
                          False);         // Not for printing
      if(i < gtPDFDoc.PageCount-1)then
        NewPage();
      mInfo.Up;
    end;
  finally
    Application.MainForm.Enabled := true;
    mInfo.Close;
  end;
end;

function TPDFdm.PDFtoStreamPrim(aDest : TStream): Boolean;
var
  i : integer;
  mPageSize : TgtPageSize;
  mStream : TMemoryStream;
  mBuffer : array of Byte;
begin
  result := false;
  { TODO : Noch nicht getestet! -> TPDFdm.PDFtoStreamPrim }
  mStream := TMemoryStream.Create;
  try
    for i := 0 to gtPDFDoc.PageCount-1 do
    begin
      mPageSize := gtPDFDoc.GetPageSize(i+1,muMM);
      gtPDFDoc.RenderToStream(mStream, i+1, mPageSize.Width, mPageSize.Height);
      mStream.Seek(0,soFromBeginning);
      SetLength(mBuffer,mStream.Size);
      FillChar(Pointer(mBuffer)^,Length(mBuffer),0);
      mStream.Read(Pointer(mBuffer)^,Length(mBuffer));
      aDest.Seek(aDest.Size, soFromBeginning);
      aDest.Write(Pointer(mBuffer)^,Length(mBuffer));
      mStream.Clear;
    end;
    aDest.Position := 0;
    result := true;
  finally
    mStream.Free;
  end;
end;

function TPDFdm.PDFtoStreamPrim(aDest : TStream; const aPDF_File : String): Boolean;
begin
  if not gtPDFDoc.LoadFromFile(aPDF_File) then
  begin
    raise Exception.CreateFmt('Fehler beim Laden von "%s"',[aPDF_File]);
  end;
  PDFtoStreamPrim(aDest);
end;

procedure TPDFdm.SetIdentData(aCanvas: TCanvas; aIdentData: IBasisProbenAnalyse; aDateiTyp: TFormularTyp; aSprache: TSprache);
var
  mOrgFontSize : integer;
  mOrgFontColor : TColor;
begin
  mOrgFontSize := aCanvas.Font.Size;
  mOrgFontColor := aCanvas.Font.Color;
  aCanvas.Font.Color := clWhite;
  aCanvas.Font.Size := 1;

  aCanvas.TextOut(0,0,
                  TPDFdm.StaticMakeIdentString(
                               IntToStr(aIdentData.KundeNr),
                               IntToStr(aIdentData.PI),
                               IntToStr(aIdentData.PB),
                               aIdentData.Analyse,
                               IntToStr(aIdentData.Ulfd),
                               aDateiTyp,
                               aSprache));

  aCanvas.Font.Color := mOrgFontColor;
  aCanvas.Font.Size := mOrgFontSize;
end;

{{
<param name="aPDF_File"> (String) </param>
<param name="aPbListe"> (TStringList) </param>
<param name="aPiListe"> (TStringList) </param>
<param name="aListeLeeren"> (Boolean) </param>
Laedt das PDF aus dem Parameter "aPDF-File",
sucht darin alle PI- und PB-Nummer und kopiert
diese in die jeweiligen Rueckgabe-Liste.
}
class procedure TPDFdm.StaticExtractPB(const aPDF_File: String; aPbListe: TStringList; aDateiIndex, aDateiAnz: Integer; out aAbgebrochen: Boolean; aMitInfo: Boolean; aListeLeeren: Boolean = false);
var
  mPDFdm : TPDFdm;
begin
  mPDFdm := TPDFdm.Create(nil);
  try
    mPDFdm.MitInfo := aMitInfo;
    if not mPDFdm.gtPDFDoc.LoadFromFile(aPDF_File)
    then raise Exception.CreateFmt('Fehler beim Laden von "%s"!',[aPDF_File]);

    mPDFdm.SucheSprache;
    if (mPDFdm.PbSprache = TSprache.Keine)
    // Es wurde keine Sprache gefunden
    then raise ELadisException.CreateFmt('Datei "%s" --- Keine gefunden!',[TPath.GetFileName(aPDF_File)]);

    mPDFdm.ExtractPruefbericht(aPbListe, aDateiIndex, aDateiAnz, aListeLeeren);
  finally
    aAbgebrochen := mPDFdm.Abgebrochen;
    mPDFdm.Free;
  end;
end;

{{
Laedt das PDF aus dem Parameter "aPDF-File",
sucht darin alle PI-Nummern und kopiert sie in die Rueckgabe-Liste.
}
class procedure TPDFdm.StaticExtractPI(const aPDF_File: String; aPiListe: TStringList; aDateiIndex, aDateiAnz: Integer; aListeLeeren: Boolean = false);
var
  mPDFdm : TPDFdm;
begin
  mPDFdm := TPDFdm.Create(nil);
  try
    if not mPDFdm.gtPDFDoc.LoadFromFile(aPDF_File) then
      raise Exception.CreateFmt('Fehler beim Laden von "%s"!',[aPDF_File]);

    mPDFdm.ExtractPI(aPiListe,aDateiIndex, aDateiAnz,  aListeLeeren);
  finally
    mPDFdm.Free;
  end;
end;

class function TPDFdm.StaticMakeIdentString(aKundeNr: Integer; aPI: LongWord; const aPbNr: string; aAnalyseNr, aUlfd: Integer; aDateiTyp: TFormularTyp; aSprache: TSprache): string;
begin
  result :=  StaticMakeIdentString(
               IntToStr(aKundeNr),
               IntToStr(aPI),
               Trim(aPbNr),
               IntToStr(aAnalyseNr),
               IntToStr(aUlfd),
               aDateiTyp,
               aSprache);
end;

class function TPDFdm.StaticMakeIdentString(const aKundeNr, aPI, aPbNr, aAnalyseNr, aUlfd: string; aDateiTyp: TFormularTyp; aSprache: TSprache): string;
begin
  result := cID_String_Start
                  + TPDFdm.cKundeNr   + '=' + Trim(aKundeNr)
            + ';' + TPDFdm.cPI        + '=' + Trim(aPI)
            + ';' + TPDFdm.cPB        + '=' + Trim(aPbNr)
            + ';' + TPDFdm.cAnalyseNr + '=' + Trim(aAnalyseNr)
            + ';' + TPDFdm.cUlfd      + '=' + Trim(aUlfd)
            + ';' + TPDFdm.cDateiTyp  + '=' + IntToStr(Integer(aDateiTyp))
            + ';' + TPDFdm.cSprache   + '=' + IntToStr(Integer(aSprache))
            + cID_String_Ende;
end;

class function TPDFdm.StaticPDFtoStreamEx(aDest : TStream; const aPDF_File : String; aCanvasHandle : Cardinal): Boolean;
var
  mPDFdm : TPDFdm;
begin
  mPDFdm := TPDFdm.Create(nil);
  try
    mPDFdm.PDFtoStreamPrim(aDest,aPDF_File);
  finally
    mPDFdm.Free;
  end;
end;

class function TPDFdm.StaticPDFtoStreamEx(aDest, aPDF_Stream: TStream; const aInfoText: string; aCanvasHandle: Cardinal; aNewPageFn: TPdfNewPageFn; aStartMitNeuerSeite: Boolean): Boolean;
var
  mPDFdm : TPDFdm;
begin
  mPDFdm := TPDFdm.CreatePDF_02(nil, aNewPageFn, aStartMitNeuerSeite, false);
  try
    mPDFdm.PDFtoStreamPrim(aDest);
  finally
    mPDFdm.Free;
  end;
end;

{{
Sprache des PB bestimmen.
Deutsch oder Englisch sind möglich.
}
function TPDFdm.SucheSprache: TSprache;
var
  i : integer;
  mBerichtSprache : TSprache;
  mProgressbarData : TProgressbarHelper;
  mFoundList : TgtStringlist;
begin
  result := TSprache.Keine;
  mBerichtSprache := TSprache.Keine;
  PbSprache := TSprache.Keine;
  mFoundList := TgtStringlist.Create;
  try
    if MitInfo
    then begin
      mProgressbarData := TProgressbarHelper.Create(Integer(self),DurchsuchenAbbrechen);
      mProgressbarData.Info := Format('Suche Sprache in "%s"',[TPath.GetFileName(gtPDFDoc.FileName)]);
      mProgressbarData.Max := gtPDFDoc.PageCount;
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    end;

    for I := 1 to gtPDFDoc.PageCount
    do begin
      if MitInfo then begin
        mProgressbarData.UntenText := Format('Suche Sprache auf Seite %d/%d',[i,gtPDFDoc.PageCount]);
        SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));
      end;

      for mBerichtSprache := TSprache.Deutsch to TSprache.Englisch
      do begin
        if Abgebrochen then
          exit;

        gtPDFDoc.SearchInPage(i, cPB_SuchText[mBerichtSprache], [stCaseSensitive], mFoundList);
        if(mFoundList.Count > 0)
        then begin
          result := mBerichtSprache;
          PbSprache := mBerichtSprache;
          exit;
        end;//if
      end;//for
    end;//for
  finally
    if MitInfo
    then begin
      mProgressbarData.Info := '';
      mProgressbarData.UntenText := '';
      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
      mProgressbarData.Free;
    end;
    mFoundList.Free;
  end;
end;

//class procedure TPDFdm.AddPOAtoCanvas(aPOA_ID : integer; aSprachen : TStringlist; aCanvasHandle : Cardinal; aNewPageFn : TPdfNewPageFn; aZielTyp : TZielTyp);
//var
//  mPoaPDFdata : TMemoryStream;
//  mSprachen : array of TSprache;
//  mSp : TSprache;
//  mOk : Boolean;
//  i : integer;
//  mPDFdm : TPDFdm;
//begin
//  mOk := false;
//  mPDFdm := TPDFdm.CreatePDF_01(nil, aNewPageFn, aZielTyp);
//  mPoaPDFdata := TMemoryStream.Create;
//  try
//    try
//      if aSprachen.Count = 0 then
//        raise Exception.Create('Keine Sprache f�r Pollenanalyse gesetzt!');
//
//      for I := 0 to aSprachen.Count-1 do
//      begin
//        mSp := TSprache(GetEnumValue(TypeInfo(TSprache), aSprachen[i]));
//        SetLength(mSprachen,1);
//        mSprachen[Length(mSprachen)-1] := mSp;
//
//        // PDF-Daten der Pollenanalyse aus DB laden.
//        if TPollenanalyseData.GetPoaData(aPOA_ID, mPoaPDFdata, mSprachen)then
//        begin
//          mOk := true;
//          mPDFdm.PDFtoCanvas(mPoaPDFdata, aCanvasHandle, 'Pollenanalyse zuf�gen. ('+aSprachen[i]+')');
//        end;
//      end;
//
//      if not mOk then
//        raise Exception.CreateFmt('Keine PDF-Daten f�r Pollenanalyse (%d) gefunden!',[aPOA_ID]);
//    except
//      on E : Exception do
//      begin
//        LadisMessage(E.Message,mtWarning);
//        Exit;
//      end;
//    end;
//  finally
//    mPDFdm.Free;
//    mPoaPDFdata.Free;
//  end;
//end;




end.






























