unit uPB_XML;

interface

uses
  Classes, XMLDoc, XMLIntf, dFTP;

const
  cXmlKundenPath = '\XMLS\NACH_KUNDEN\';

type
  TPI_XML_Data = class(TObject)
  private
    type
      TKundePI = class(TObject)
      private
        fKundeNr: string;
        fName: string;
        fAdresse1: string;
        fAdresse2: string;
        fStrasse: string;
        fPlz: string;
        fStadt: string;
        fEmail: string;
        fFax: string;
        fXmlPath: string;
        fXmlPathKunde: string;
        fPB_Liste: TStringlist;
        fFTP_Versand: Boolean;
      public
        constructor Create; reintroduce;
        destructor Destroy; override;
        property KundeNr: string read fKundeNr write fKundeNr;
        property Name: string read fName write fName;
        property Adresse1: string read fAdresse1 write fAdresse1;
        property Adresse2: string read fAdresse2 write fAdresse2;
        property Strasse: string read fStrasse write fStrasse;
        property Plz: string read fPlz write fPlz;
        property Stadt: string read fStadt write fStadt;
        property Email: string read fEmail write fEmail;
        property Fax: string read fFax write fFax;
        property XmlPath: string read fXmlPath write fXmlPath;
        property XmlPathKunde: string read fXmlPathKunde write fXmlPathKunde;
        property PB_Liste: TStringlist read fPB_Liste write fPB_Liste;
        property FTP_Versand: Boolean read fFTP_Versand write fFTP_Versand;
      end;

      TPruefbericht = class(TObject)
      private
        fPB_ID: string;
        fPB_Datum: string;
        fNummer: string;
        fPA_Nummer: string;
        fClientOrder: string;
        fInterpretation: string;
        fScientist: string;
        fAnalyseID: string;
        fAnalyseBeschreibung: string;
        fAnalyseStart: string;
        fAnalyseEnde: string;
        fResultsParameter: TStringlist;
        fAnalyseLangID: string;
        fAnalyseKurztext: string;
        fKorrNr: string;
      public
        constructor Create; reintroduce;
        destructor Destroy; override;
        property PB_ID: string read fPB_ID write fPB_ID;
        property PB_Datum: string read fPB_Datum write fPB_Datum;
        property Nummer: string read fNummer write fNummer;
        property KorrNr: string read fKorrNr write fKorrNr;
        property PA_Nummer: string read fPA_Nummer write fPA_Nummer;
        property ClientOrder: string read fClientOrder write fClientOrder;
        property ResultsParameter: TStringlist read fResultsParameter write fResultsParameter;
        property Interpretation: string read fInterpretation write fInterpretation;
        property Scientist: string read fScientist write fScientist;
        property AnalyseID: string read fAnalyseID write fAnalyseID;
        property AnalyseLangID: string read fAnalyseLangID write fAnalyseLangID;
        property AnalyseKurztext: string read fAnalyseKurztext write fAnalyseKurztext;
        property AnalyseBeschreibung: string read fAnalyseBeschreibung write fAnalyseBeschreibung;
        property AnalyseStart: string read fAnalyseStart write fAnalyseStart;
        property AnalyseEnde: string read fAnalyseEnde write fAnalyseEnde;
      end;

  private
    fPI: string;
    fProdukt: string;
    fDescription1: string;
    fDescription2: string;
    fRcvDatum: string;
    fRcvVia: string;
    fRcvTemperatur: string;
    fRcvStored: string;
    fRcvPackaging: string;
    fRcvQuantity: string;
    fRcvSeal: string;
    fKundePI_Liste: TStringlist;
    procedure Speichern(aXML : IXMLDocument; aKundePI : TKundePI; aPB_NummerListe : TStringlist);
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    procedure AddPB(const aPI, aProdukt, aDescription1, aDescription2, aRcvDatum, aRcvVia, aRcvTemperatur, aRcvStored, aRcvPackaging, aRcvQuantity, aRcvSeal, aKundeNr, aName, aAdresse1, aAdresse2, aStrasse, aPlz, aStadt, aEmail, aFTP_Versand, aFax, aPB_ID, aPB_Datum, aNummer, aKorrNr, aPA_Nummer, aClientOrder, aInterpretation, aScientist, aXmlPath, aXmlPathKunde, aAnalyseID, aAnalyseLangID, aAnalyseBeschreibung, aAnalyseKurzText, aAnalyseStart, aAnalyseEnde: string; aResultsParameter :
        TStringlist);
    procedure ErstelleXML01;
    procedure ErstelleXML02;
    {{
    MS: 03.07.2019
    Die Routine wird im Zuge der Prüfberichts-Erstellung aufgerufen.
    Diese Prüfberichte werden als XML-Daten, die später per FTP versendet werden, in der DB gespeichert.
    In den Daten können mehrere PB enthalten sein.
    Jetzt kann es vorkommen, dass für einzelne oder auch mehrere Analysen neue PB erstellt werden.
    Da aber für diese bereits unversendete XML-Daten vorhanden sind, müssen die relevanten PB aus diesen entfernt werden.
    Im Parameter aPB_Liste befinden sich die entsprechenden Prüfberichts-Nummern
    Im Parameter aFTP_Data befindet sich die Query bzw. das Dataset qrFTP_Versand,
    das von aussen geöffnet wurde und das die XML-Daten beinhaltet.
    }
    procedure DoEntfernePIausVersandDaten(aPB_Liste : TObject; aFTP_Data : TFTP_Data);
    class procedure EntfernePIausVersandDaten(aPB_Liste : TStringlist; aStatus : TFTP_Data.TStatus);
    procedure ExtractPB(const aDatei: string; aPbListe: TStringList; aInfoListe: TStringList = nil);
    class procedure StaticExtractPB(const aDatei: string; aPbListe: TStringList; aInfoListe: TStringList = nil); static;
    {{
    Kunden XML-Ordner suchen, der sich im Unterverzeichnis "cXmlKundenPath" befindet.
    }
    class function StaticKundeXmlOrdner(aKundeNr: LongWord): string; static;
    property PI: string read fPI write fPI;
    property Produkt: string read fProdukt write fProdukt;
    property Description1: string read fDescription1 write fDescription1;
    property Description2: string read fDescription2 write fDescription2;
    property RcvDatum: string read fRcvDatum write fRcvDatum;
    property RcvVia: string read fRcvVia write fRcvVia;
    property RcvTemperatur: string read fRcvTemperatur write fRcvTemperatur;
    property RcvStored: string read fRcvStored write fRcvStored;
    property RcvPackaging: string read fRcvPackaging write fRcvPackaging;
    property RcvQuantity: string read fRcvQuantity write fRcvQuantity;
    property RcvSeal: string read fRcvSeal write fRcvSeal;
  end;

implementation

uses
  SysUtils, Sonstig, Calls, TypInfo, System.IOUtils;

{
*************************************************************************************************************************************************************************************************************************************************** TPI_XML_Data ***************************************************************************************************************************************************************************************************************************************************
}
constructor TPI_XML_Data.Create;
begin
  inherited Create;
  fKundePI_Liste := TStringlist.Create;
end;

destructor TPI_XML_Data.Destroy;
var
  I: Integer;
begin
  for I := 0 to fKundePI_Liste.Count-1 do
  begin
    if Assigned(fKundePI_Liste.Objects[i]) then
      fKundePI_Liste.Objects[i].Free;
    fKundePI_Liste.Objects[i] := nil;
  end;
  fKundePI_Liste.Free;
end;

procedure TPI_XML_Data.AddPB(const aPI, aProdukt, aDescription1, aDescription2, aRcvDatum, aRcvVia, aRcvTemperatur, aRcvStored, aRcvPackaging, aRcvQuantity, aRcvSeal, aKundeNr, aName, aAdresse1, aAdresse2, aStrasse, aPlz, aStadt, aEmail, aFTP_Versand, aFax, aPB_ID, aPB_Datum, aNummer, aKorrNr, aPA_Nummer, aClientOrder, aInterpretation, aScientist, aXmlPath, aXmlPathKunde, aAnalyseID, aAnalyseLangID, aAnalyseBeschreibung, aAnalyseKurzText, aAnalyseStart, aAnalyseEnde: string; aResultsParameter :
    TStringlist);
var
  mSuchStr : string;
  mListIndex : Integer;
  mKundePI : TKundePI;
  mPruefbericht : TPruefbericht;
  I: Integer;
  mPara : TStringlist;
  mFTP_Versand : Boolean;
begin
  if not SameText(PI,aPI) then
  begin
    fPI := aPI;
    fProdukt := aProdukt;
    fDescription1 := aDescription1;
    fDescription2 := aDescription2;
    fRcvDatum := aRcvDatum;
    fRcvVia := aRcvVia;
    fRcvTemperatur := aRcvTemperatur;
    fRcvStored := aRcvStored;
    fRcvPackaging := aRcvPackaging;
    fRcvQuantity := aRcvPackaging;
    fRcvSeal := aRcvSeal;
  end;

  mSuchStr := Trim(PI) + Trim(aKundeNr);
  mListIndex := fKundePI_Liste.IndexOf(mSuchStr);
  if mListIndex = -1 then
  begin
    mKundePI := TKundePI.Create;
    mKundePI.KundeNr := aKundeNr;
    mKundePI.Name := aName;
    mKundePI.Adresse1 := aAdresse1;
    mKundePI.Adresse2 := aAdresse2;
    mKundePI.Strasse := aStrasse;
    mKundePI.Plz := aPlz;
    mKundePI.Stadt := aStadt;
    mKundePI.Email := aEmail;
    mKundePI.Fax := aFax;
    mKundePI.XmlPath := aXmlPath;
    mKundePI.XmlPathKunde := aXmlPathKunde;
    TryStrToBool(aFTP_Versand,mFTP_Versand);
    mKundePI.FTP_Versand := mFTP_Versand;
    fKundePI_Liste.AddObject(mSuchStr,mKundePI);
  end
  else
    mKundePI := TKundePI(fKundePI_Liste.Objects[mListIndex]);

  mPruefbericht := TPruefbericht.Create;
  mPruefbericht.PB_ID := aPB_ID;
  mPruefbericht.PB_Datum := aPB_Datum;
  mPruefbericht.Nummer := aNummer;
  mPruefbericht.KorrNr := aKorrNr;
  mPruefbericht.PA_Nummer := aPA_Nummer;
  mPruefbericht.ClientOrder := aClientOrder;
  mPruefbericht.Interpretation := aInterpretation;
  mPruefbericht.Scientist := aScientist;
  mPruefbericht.AnalyseID:= aAnalyseID;
  mPruefbericht.AnalyseLangID := aAnalyseLangID;
  mPruefbericht.AnalyseKurztext := aAnalyseKurzText;
  mPruefbericht.AnalyseBeschreibung := aAnalyseBeschreibung;
  mPruefbericht.AnalyseStart := aAnalyseStart;
  mPruefbericht.AnalyseEnde := aAnalyseEnde;

  if Assigned(aResultsParameter) and (aResultsParameter.Count > 0) then
  begin
    for I := 0 to aResultsParameter.Count-1 do
    begin
      // Für das Resultat eine neue Liste erzeugen und die Werte reinkopieren.
      // Die neue Liste wird in mPruefbericht.ResultsParameter angehängt.
      // Somit kann aResultsParameter.Objects[i] freigegeben werden, ohne das evt. ein Laufzeitfehler entsteht.
      mPara := TStringlist.Create;
      mPara.Values['PARAMETER'] := TStringList(aResultsParameter.Objects[i]).Values['PARAMETER'];
      mPara.Values['PARAM'] := TStringList(aResultsParameter.Objects[i]).Values['PARAM'];
      mPara.Values['DESCRIPTION'] := TStringList(aResultsParameter.Objects[i]).Values['DESCRIPTION'];
      mPara.Values['RESULT_VALUE'] := TStringList(aResultsParameter.Objects[i]).Values['RESULT_VALUE'];
      mPara.Values['RESULT_UNITS'] := TStringList(aResultsParameter.Objects[i]).Values['RESULT_UNITS'];
      mPara.Values['PARAM_METHOD'] := TStringList(aResultsParameter.Objects[i]).Values['PARAM_METHOD'];
      // mPara wird in der Destroy-Routine von mPruefbericht freigegeben.
      mPruefbericht.ResultsParameter.AddObject(aResultsParameter[i],mPara);
    end;
  end;
  mKundePI.PB_Liste.AddObject(aPB_ID,mPruefbericht);
end;

{{
MS: 03.07.2019
Die Routine wird im Zuge der Prüfberichts-Erstellung aufgerufen.
Diese Prüfberichte werden als XML-Daten, die später per FTP versendet werden, in der DB gespeichert.
In den Daten können mehrere PB enthalten sein.
Jetzt kann es vorkommen, dass für einzelne oder auch mehrere Analysen neue PB erstellt werden.
Da aber für diese bereits unversendete XML-Daten vorhanden sind, müssen die relevanten PB aus diesen entfernt werden.
Im Parameter aPB_Liste befinden sich die entsprechenden Prüfberichts-Nummern
Im Parameter aFTP_Data befindet sich die Query bzw. das Dataset qrFTP_Versand,
das von aussen geöffnet wurde und das die XML-Daten beinhaltet.
}
procedure TPI_XML_Data.DoEntfernePIausVersandDaten(aPB_Liste : TObject; aFTP_Data : TFTP_Data);
var
  I: Integer;
  mLoeschListe : TStringlist;
  mXml : IXMLDocument;
  mPI_Node : IXMLNode;
  mOrgAnzPB : Integer;
  mCmpAnzPB : Integer;
begin
  // Falls keine TStringlist übergeben wurde, liegt ein Programmierfehler vor.
  if not(aPB_Liste is TStringlist) then
  begin
    LadisMessage('TPI_XML_Data.DoEntfernePIausVersandDaten -> aPI_Liste ist keine Stringlist!');
    exit;
  end;

  mLoeschListe := TStringlist(aPB_Liste);
  mXml := TXMLDocument.Create(nil);
  // XML-Daten aus DB laden.
  mXml.XML.Add(aFTP_Data.qrFTP_Versand.FieldByName('Daten').AsString);
  mXml.Active:=True;
  // Wenn es keinen PI-Node gibt, kann die Routine verlassen werden.
  mPI_Node := mXml.ChildNodes.FindNode('INTERTEKBREMEN_PI');
  if not Assigned(mPI_Node) then
    exit;

  mOrgAnzPB := 0;
  mCmpAnzPB := 0;
  for i := mPI_Node.ChildNodes.Count-1 downto 0 do
  begin
    // Ist der aktuelle Node ein PB-Node?
    if mPI_Node.ChildNodes[i].NodeName = 'INTERTEKBREMEN_PB' then
    begin
      // Der aktuelle Node ist ein PB-Node.
      // PB-Node zählen
      Inc(mOrgAnzPB);
      // Ist der aktuelle Node in der LoeschListe?
      if(mLoeschListe.IndexOf(mPI_Node.ChildNodes[i].Attributes['ID']) > -1)then
        // Der aktuelle Node ist in der LoeschListe.
        // Node aus XML-Document löschen.
        mPI_Node.ChildNodes.Remove(mPI_Node.ChildNodes[i]);
    end;
  end;

  // Jetzt nochmal die PB-Node zählen
  for i := 0 to mPI_Node.ChildNodes.Count-1 do
  begin
    // Ist der aktuelle Node ein PB-Node?
    if mPI_Node.ChildNodes[i].NodeName = 'INTERTEKBREMEN_PB' then
    begin
      // Der aktuelle Node ist ein PB-Node.
      // PB-Node zählen
      Inc(mCmpAnzPB);
    end;
  end;

  // Sind noch PB-Nodes im XML-Document vorhanden?
  if mCmpAnzPB = 0 then
  begin
    // Es sind kein PB-Nodes im XML-Document vorhanden.
    aFTP_Data.DoLoescheVersand(aFTP_Data.qrFTP_Versand.FieldByName('ID').AsInteger);
  end
  // Es sind noch PB-Nodes im XML-Document vorhanden.
  // Hat sich die Anzahl geändert?
  else if mOrgAnzPB <> mCmpAnzPB then
  begin
    // Die Anzahl hat sich geändert.
    aFTP_Data.qrFTP_Versand.Edit;
    aFTP_Data.qrFTP_Versand.FieldByName('Daten').AsString := mXml.XML.Text;
    aFTP_Data.qrFTP_Versand.Post;
  end;
end;

class procedure TPI_XML_Data.EntfernePIausVersandDaten(aPB_Liste : TStringlist; aStatus : TFTP_Data.TStatus);
var
  mPI_XML_Data : TPI_XML_Data;
  mFTP_Data : TFTP_Data;
begin
  mPI_XML_Data:= TPI_XML_Data.Create();
  mFTP_Data := TFTP_Data.Create(nil);
  try
    // mPI_XML_Data.DoEntfernePIausVersandDaten als Delegate übergeben
    // siehe TPI_XML_Data.DoEntfernePIausVersandDaten
    mFTP_Data.ExecuteExternalVersandProc(aPB_Liste,aStatus, TFTP_Data.TKategorie.Pruefbericht, mPI_XML_Data.DoEntfernePIausVersandDaten);
  finally
    mFTP_Data.Free;
    mPI_XML_Data.Free;
  end;
end;

procedure TPI_XML_Data.ErstelleXML01;
var
  I: Integer;
  mXml : IXMLDocument;
  mRCV_Node: IXMLNode;
  mNode_PI: IXMLNode;
  mPB_List_Node: IXMLNode;
  mPB_Node: IXMLNode;
  mAnalyse_Node: IXMLNode;
  mNode_Kunde: IXMLNode;
  mResult_Node : IXMLNode;
  mResultPara_Node : IXMLNode;
  mResultParaResult_Node : IXMLNode;

  mKundePI : TKundePI;
  mPruefbericht : TPruefbericht;
  j: Integer;
  mResultPara : TStringlist;
  mPB_Nummern : TStringlist;
  mAnalyse: TStringlist;
  k: Integer;
begin
  mPB_Nummern := TStringlist.Create;
  try
    for I := 0 to fKundePI_Liste.Count-1 do
    begin
      // Freigabe ist nicht nötig, da eine Interface-Instanz erzeugt wird!
      mXml:=TXMLDocument.Create(nil);
      mKundePI := TKundePI(fKundePI_Liste.Objects[i]);
      mXml.Active:=True;
      mXml.Options:= mXml.Options + [doNodeAutoIndent];//!
//      mXml.Version := '1.0';
//      mXml.Encoding := 'ISO-8859-1';
      // PI
      mNode_PI := mXml.AddChild ('PINUMBER');
      mNode_PI.Attributes['ID']:= PI;
      mNode_PI.ChildValues ['PRODUCT']:= Produkt;
      mNode_PI.ChildValues ['DESCRIPTION1']:= Description1;
      mNode_PI.ChildValues ['DESCRIPTION2']:= Description2;
      // Received
      mRCV_Node := mNode_PI.AddChild ('RECEIVED');
      mRCV_Node.ChildValues ['DATE']:= RcvDatum;
      mRCV_Node.ChildValues ['VIA']:= RcvVia;
      mRCV_Node.ChildValues ['TEMPERATURE']:= RcvTemperatur;
      mRCV_Node.ChildValues ['STORED']:= RcvStored;
      mRCV_Node.ChildValues ['PACKAGING']:= RcvPackaging;
      mRCV_Node.ChildValues ['QUANTITY']:= RcvQuantity;
      mRCV_Node.ChildValues ['SEAL']:= RcvSeal;
      // Kunde
      mNode_Kunde := mNode_PI.AddChild ('CLIENT');
      mNode_Kunde.Attributes['ID']:= mKundePI.KundeNr;
      mNode_Kunde.ChildValues ['NAME']:= mKundePI.Name;
      mNode_Kunde.ChildValues ['ADDRESS1']:= mKundePI.Adresse1;
      mNode_Kunde.ChildValues ['ADDRESS2']:= mKundePI.Adresse2;
      mNode_Kunde.ChildValues ['STREET']:= mKundePI.Strasse;
      mNode_Kunde.ChildValues ['POSTALCODE']:= mKundePI.Plz;
      mNode_Kunde.ChildValues ['CITY']:= mKundePI.Stadt;
      mNode_Kunde.ChildValues ['EMAIL']:= mKundePI.Email;
      mNode_Kunde.ChildValues ['FAX']:= mKundePI.Fax;
      mPB_List_Node := mNode_PI.AddChild ('PRUEFBERICHTE');
      for j := 0 to mKundePI.PB_Liste.Count-1 do
      begin
        mPruefbericht := TPruefbericht(mKundePI.PB_Liste.Objects[j]);
        // Ein PB
        mPB_Node := mPB_List_Node.AddChild ('PRUEFBERICHT');
        mPB_Node.Attributes['ID']:= mPruefbericht.PB_ID;
        mAnalyse := TStringList.Create;
        mAnalyse.Values['KorrNr'] := mPruefbericht.KorrNr;
        mAnalyse.Values['AnalyseNr'] := mPruefbericht.AnalyseLangID;
        mAnalyse.Values['AnalyseText'] := mPruefbericht.AnalyseKurztext;
        mPB_Nummern.AddObject(mPruefbericht.PB_ID, mAnalyse);
        mPB_Node.ChildValues ['DATE']:= mPruefbericht.PB_Datum;
        mPB_Node.ChildValues ['NUMBER']:= mPruefbericht.Nummer;
        mPB_Node.ChildValues ['PANUMBER']:= mPruefbericht.PA_Nummer;
        mPB_Node.ChildValues ['CLIENTORDER']:= mPruefbericht.ClientOrder;
        // Analyse
        mAnalyse_Node := mPB_Node.AddChild ('ANALYSIS');
        mAnalyse_Node.Attributes['ID']:= mPruefbericht.AnalyseID;
        mAnalyse_Node.ChildValues ['DESCRIPTION']:= mPruefbericht.AnalyseBeschreibung;
        mAnalyse_Node.ChildValues ['START']:= mPruefbericht.AnalyseStart;
        mAnalyse_Node.ChildValues ['END']:= mPruefbericht.AnalyseEnde;
        if Assigned(mPruefbericht.ResultsParameter)and(mPruefbericht.ResultsParameter.Count > 0)then
        begin
          mResult_Node := mPB_Node.AddChild ('RESULTS');
          for k := 0 to mPruefbericht.ResultsParameter.Count-1 do
          begin
            mResultPara := TStringlist(mPruefbericht.ResultsParameter.Objects[k]);
            mResultPara_Node := mResult_Node.AddChild ('PARAMETER');
            mResultPara_Node.Attributes['ID']:= mResultPara.Values['PARAMETER'];
            mResultPara_Node.ChildValues ['PARAM']:= mResultPara.Values['PARAM'];
            mResultPara_Node.ChildValues ['DESCRIPTION']:= mResultPara.Values['DESCRIPTION'];
            mResultParaResult_Node := mResultPara_Node.AddChild ('RESULT');
            mResultParaResult_Node.ChildValues ['VALUE']:= mResultPara.Values['RESULT_VALUE'];
            mResultParaResult_Node.ChildValues ['UNITS']:= mResultPara.Values['RESULT_UNITS'];
            mResultPara_Node.ChildValues ['METHOD']:= mResultPara.Values['PARAM_METHOD'];
          end;
        end;
        mPB_Node.ChildValues ['INTERPRETATION']:= mPruefbericht.Interpretation;
        mPB_Node.ChildValues ['SCIENTIST']:= mPruefbericht.Scientist;
      end;
      mXml.XML.Insert(0,'<?xml version="1.0" encoding="ISO-8859-1"?>');
      Speichern(mXml,mKundePI, mPB_Nummern);
    end;//for
  finally
    for I := 0 to mPB_Nummern.Count-1 do
    begin
      if Assigned(mPB_Nummern.Objects[i]) then
        mPB_Nummern.Objects[i].Free;
    end;

    mPB_Nummern.Free;
  end;
end;

procedure TPI_XML_Data.ErstelleXML02;
var
  I: Integer;
  mXml : IXMLDocument;
  mRCV_Node: IXMLNode;
  mNode_PI: IXMLNode;
  mNode_PI_Number: IXMLNode;
  mPB_List_Node: IXMLNode;
  mNode_PB: IXMLNode;
  mAnalyse_Node: IXMLNode;
  mNode_Kunde: IXMLNode;
  mResult_Node : IXMLNode;
  mResultPara_Node : IXMLNode;
  mResultParaResult_Node : IXMLNode;
  mKundePI : TKundePI;
  mPruefbericht : TPruefbericht;
  j: Integer;
  mResultPara : TStringlist;
  mPB_Nummern : TStringlist;
  mAnalyse : TStringList;
  k: Integer;
begin
  mPB_Nummern := TStringlist.Create;
  try
    for I := 0 to fKundePI_Liste.Count-1 do
    begin
      // Freigabe ist nicht nötig, da eine Interface-Instanz erzeugt wird!
      mXml:=TXMLDocument.Create(nil);
      mKundePI := TKundePI(fKundePI_Liste.Objects[i]);
      mXml.Active:=True;
      mXml.Options:= mXml.Options + [doNodeAutoIndent];
      mNode_PI := mXml.AddChild ('INTERTEKBREMEN_PI');
      mNode_PI.Attributes['ID']:= PI;
      for j := 0 to mKundePI.PB_Liste.Count-1 do
      begin
        // Ein PB
        mPruefbericht := TPruefbericht(mKundePI.PB_Liste.Objects[j]);
        mNode_PB := mNode_PI.AddChild ('INTERTEKBREMEN_PB');
        mNode_PB.Attributes['ID']:= mPruefbericht.PB_ID;
        mAnalyse := TStringList.Create;
        mAnalyse.Values['KorrNr'] := mPruefbericht.KorrNr;
        mAnalyse.Values['AnalyseNr'] := mPruefbericht.AnalyseLangID;
        mAnalyse.Values['AnalyseText'] := mPruefbericht.AnalyseKurztext;
        mPB_Nummern.AddObject(mPruefbericht.PB_ID, mAnalyse);
        mNode_PB.ChildValues ['DATE']:= mPruefbericht.PB_Datum;
        mNode_PB.ChildValues ['NUMBER']:= mPruefbericht.Nummer;
        mNode_PB.ChildValues ['PANUMBER']:= mPruefbericht.PA_Nummer;
        mNode_PB.ChildValues ['CLIENTORDER']:= mPruefbericht.ClientOrder;
        // Kunde
        mNode_Kunde := mNode_PB.AddChild ('CLIENT');
        mNode_Kunde.Attributes['ID']:= mKundePI.KundeNr;
        mNode_Kunde.ChildValues ['NAME']:= mKundePI.Name;
        mNode_Kunde.ChildValues ['ADDRESS1']:= mKundePI.Adresse1;
        mNode_Kunde.ChildValues ['ADDRESS2']:= mKundePI.Adresse2;
        mNode_Kunde.ChildValues ['STREET']:= mKundePI.Strasse;
        mNode_Kunde.ChildValues ['POSTALCODE']:= mKundePI.Plz;
        mNode_Kunde.ChildValues ['CITY']:= mKundePI.Stadt;
        mNode_Kunde.ChildValues ['EMAIL']:= mKundePI.Email;
        mNode_Kunde.ChildValues ['FAX']:= mKundePI.Fax;
        // PI
        mNode_PI_Number := mNode_PB.AddChild ('PINUMBER');
//        mNode_PI_Number.Attributes['ID']:= PI;
        mNode_PI_Number.ChildValues ['PRODUCT']:= Produkt;
        mNode_PI_Number.ChildValues ['DESCRIPTION1']:= Description1;
        mNode_PI_Number.ChildValues ['DESCRIPTION2']:= Description2;
        // Received
        mRCV_Node := mNode_PI_Number.AddChild ('RECEIVED');
        mRCV_Node.ChildValues ['DATE']:= RcvDatum;
        mRCV_Node.ChildValues ['VIA']:= RcvVia;
        mRCV_Node.ChildValues ['TEMPERATURE']:= RcvTemperatur;
        mRCV_Node.ChildValues ['STORED']:= RcvStored;
        mRCV_Node.ChildValues ['PACKAGING']:= RcvPackaging;
        mRCV_Node.ChildValues ['QUANTITY']:= RcvQuantity;
        mRCV_Node.ChildValues ['SEAL']:= RcvSeal;
        // Analyse
        mAnalyse_Node := mNode_PB.AddChild ('ANALYSIS');
        mAnalyse_Node.Attributes['ID']:= mPruefbericht.AnalyseID;
        mAnalyse_Node.ChildValues ['DESCRIPTION']:= mPruefbericht.AnalyseBeschreibung;
        mAnalyse_Node.ChildValues ['START']:= mPruefbericht.AnalyseStart;
        mAnalyse_Node.ChildValues ['END']:= mPruefbericht.AnalyseEnde;
        if Assigned(mPruefbericht.ResultsParameter)and(mPruefbericht.ResultsParameter.Count > 0)then
        begin
          mResult_Node := mNode_PB.AddChild ('RESULTS');
          for k := 0 to mPruefbericht.ResultsParameter.Count-1 do
          begin
            mResultPara := TStringlist(mPruefbericht.ResultsParameter.Objects[k]);
            mResultPara_Node := mResult_Node.AddChild ('PARAMETER');
            mResultPara_Node.Attributes['ID']:= mResultPara.Values['PARAMETER'];
            mResultPara_Node.ChildValues ['PARAM']:= mResultPara.Values['PARAM'];
            mResultPara_Node.ChildValues ['DESCRIPTION']:= mResultPara.Values['DESCRIPTION'];
            mResultParaResult_Node := mResultPara_Node.AddChild ('RESULT');
            mResultParaResult_Node.ChildValues ['VALUE']:= mResultPara.Values['RESULT_VALUE'];
            mResultParaResult_Node.ChildValues ['UNITS']:= mResultPara.Values['RESULT_UNITS'];
            mResultPara_Node.ChildValues ['METHOD']:= mResultPara.Values['PARAM_METHOD'];
          end;
        end;
        mNode_PB.ChildValues ['INTERPRETATION']:= mPruefbericht.Interpretation;
        mNode_PB.ChildValues ['SCIENTIST']:= mPruefbericht.Scientist;
      end;
      mXml.XML.Insert(0,'<?xml version="1.0" encoding="ISO-8859-1"?>');
      Speichern(mXml,mKundePI, mPB_Nummern);
    end;//for
  finally
    for I := 0 to mPB_Nummern.Count-1 do
    begin
      if Assigned(mPB_Nummern.Objects[i]) then
        mPB_Nummern.Objects[i].Free;
    end;
    mPB_Nummern.Free;
  end;
end;

procedure TPI_XML_Data.ExtractPB(const aDatei: string; aPbListe: TStringList; aInfoListe: TStringList = nil);
begin
end;

procedure TPI_XML_Data.Speichern(aXML : IXMLDocument; aKundePI : TKundePI; aPB_NummerListe : TStringlist);
var
  mDaten : TStringlist;
  mResult : TStringlist;
  mDateiname : string;
begin
  mDaten := TStringlist.Create;
  mResult := TStringlist.Create;
  try
    mDaten.Assign(aXML.XML);
    if aKundePI.FTP_Versand then
    begin
      mDateiname := ExtractFilename(aKundePI.XmlPath);
      TFTP_Data.InVersandListeEx(ValI(aKundePI.fKundeNr), mDateiname , TFTP_Data.TKategorie.Pruefbericht ,  mDaten, aPB_NummerListe, mResult);
    end
    else
    begin
      mDaten.SaveToFile(aKundePI.XmlPath);
      mDaten.SaveToFile(aKundePI.XmlPathKunde);
    end;
  finally
    mDaten.Free;
    mResult.Free;
  end;
end;

class procedure TPI_XML_Data.StaticExtractPB(const aDatei: string; aPbListe: TStringList; aInfoListe: TStringList = nil);
begin
end;

{{
Kunden XML-Ordner suchen, der sich im Unterverzeichnis "cXmlKundenPath" befindet.
}
class function TPI_XML_Data.StaticKundeXmlOrdner(aKundeNr: LongWord): string;
begin
  result := TPath.GetDirectoryName(ParamStr(0)) + cXmlKundenPath + 'K' + IntToStr(aKundeNr);
end;

{
********************************************************************************************************************************************************************************************************************************************** TPI_XML_Data.TKundePI ***********************************************************************************************************************************************************************************************************************************************
}
constructor TPI_XML_Data.TKundePI.Create;
begin
  fPB_Liste := TStringlist.Create;
end;

destructor TPI_XML_Data.TKundePI.Destroy;
var
  I: Integer;
begin
  for I := 0 to fPB_Liste.Count-1 do
  begin
    if Assigned(fPB_Liste.Objects[i]) then
      fPB_Liste.Objects[i].Free;
    fPB_Liste.Objects[i] := nil;
  end;
  fPB_Liste.Free;
end;

{
******************************************************************************************************************************************************************************************************************************************** TPI_XML_Data.TPruefbericht ********************************************************************************************************************************************************************************************************************************************
}
constructor TPI_XML_Data.TPruefbericht.Create;
begin
  inherited create;
  ResultsParameter := TStringlist.create;
end;

destructor TPI_XML_Data.TPruefbericht.Destroy;
var
  I: Integer;
begin
  for I := 0 to ResultsParameter.Count-1 do
  begin
    if Assigned(ResultsParameter.Objects[i]) then
      ResultsParameter.Objects[i].Free;
    ResultsParameter.Objects[i] := nil;
  end;
  ResultsParameter.Free;
  ResultsParameter := nil;
  inherited;
end;



end.
