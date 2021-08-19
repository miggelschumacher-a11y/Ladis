unit ImpExpUnilab;

{$define MS-Dev-Unilab}

interface

uses
  System.SysUtils, System.Classes, Xml.xmldom, Xml.XMLIntf, Xml.Win.msxmldom,
  Xml.XMLDoc, ActiveX, MSXML, comobj, Typen, ImpExp;

const
  cHerkunftsLandSieheKunde                  = 'DE';
  cVersenderLandSieheKunde                  = 'DE';

type
  TUniLabType = ( ungueltig, Fertigware,Rohware);
  IUniLabImpExp = interface(IImpExp)
    function getProdukt:string;
    function getHerkunftsland:string;
    function getVersenderland:string;
    function getTemperatur:string;
    function getAnzahlVerpackungen:string;
    function getAnzahlProben:string;
    function getStruktur:string;
    procedure setResultPA(aID : integer; aResultList : TStringList);
    function getErrors:TStringList;
  end;

//  IUniLab = interface
//    procedure importAuftrag();
//    function pruefeDaten: Boolean;
//    function getHerkunftsland:string;
//    function getVersenderland:string;
//    function getTemperatur:string;
//    function getAnzahlVerpackungen:string;
//    function getAnzahlProben:string;
//    function getStruktur:string;
//  end;

  TProbeNeuFn = procedure(Pnr: Integer; aUniLab : IUniLabImpExp)of object;

  TUniLab = class(TImportdata, IUniLabImpExp)
  private
    FprpProbeNeuFn: TProbeNeuFn;
    FprpKundendata: KundenType;
    FprpProbendata: ProbenType;
    function isUniLabFile: Boolean;
    function bestimmeUniLabType():TUniLabType;
    function sucheNode(const aNodeName: String; aParentNode: IXMLNode; aNodeType : TNodeType):IXMLNode;
  protected
    FUniLab : IUniLabImpExp;
    function pruefeDaten: Boolean;virtual;
    procedure importAuftrag;virtual;
  public
    constructor CreateUniLab(aProbeNeuFn : TProbeNeuFn;
                             aProbenData : ProbenType;
                             aKundenData : KundenType;
                             aXMLDoc : IXMLDOMDocument2);
    class procedure importUnilab(aProbeNeuFn : TProbeNeuFn;
                                 aProbenData : ProbenType;
                                 aKundenData : KundenType);
    function getProdukt:string;virtual;
    function getHerkunftsland:string;
    function getVersenderland:string;
    function getTemperatur:string;
    function getAnzahlVerpackungen:string;
    function getAnzahlProben:string;virtual;
    function getStruktur:string;
    function getErrors:TStringList;
    procedure setResultPA(aID : integer; aResultList : TStringList);virtual;abstract;
    property prpProbeNeuFn : TProbeNeuFn read FprpProbeNeuFn write  FprpProbeNeuFn;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

//uses uUniLabRohwareXML, uUniLabFertigwareXML;

class procedure TUniLab.importUnilab(aProbeNeuFn : TProbeNeuFn;
                                     aProbenData : ProbenType;
                                     aKundenData : KundenType);
var
  mXML : TUniLab;
begin
//  mXML := TUniLab.CreateXML();
//  try
//    mXML.prpProbeNeuFn := aProbeNeuFn;
////    mXML.AddFile('C:\Projekte\LaDIS_Test\Unilab\Test RW.xml');
//   mXML.AddFile('C:\Projekte\LaDIS_Test\Unilab\Test FW.xml');
//    mXML.ExecuteImport;
//  finally
//    mXML.Free;
//  end;
end;

function TUniLab.bestimmeUniLabType: TUniLabType;
var
  mDomNode : IXMLDomNode;
begin
  result := TUniLabType.Rohware;
//  if Assigned(XMLDoc.selectSingleNode('//rqls'))then
//    result := TUniLabType.Fertigware;
end;

procedure TUniLab.importAuftrag;
begin
  prpProbeNeuFn(prpKundenNr, self);
//  FprpProbenData.
//  if CheckZugriffT(62)=false then exit;
//  Application.CreateForm(TProbenVorabfrage,ProbVor);
//  if Pnr>0 then ProbVor.KundeNr.Text:=Stri(Pnr);
//  ProbVor.Run;  // erstes Vorbelegen und komplette Eingabe ausführen
//  ErneutAnzeigen:=true;

end;

constructor TUniLab.CreateUniLab(aProbeNeuFn: TProbeNeuFn;
                                 aProbenData : ProbenType;
                                 aKundenData : KundenType;
                                 aXMLDoc : IXMLDOMDocument2);
begin
//  inherited  CreateXML();
//  prpProbeNeuFn := aProbeNeuFn;
////  prpKundendata := aKundenData;
////  prpProbendata := aProbenData;
//  self.XMLDoc := aXMLDoc;
end;

function TUniLab.getAnzahlVerpackungen: string;
begin
  {$ifdef MS-Dev-Unilab}
  result := '1';
  {$else}
  { TODO : getAnzahlVerpackungen}
  raise Exception.Create('getAnzahlVerpackungen -> Nicht implementiert');
  {$endif}
end;

function TUniLab.getAnzahlProben: string;
var
   mNodeList : IXMLDomNodeList;
begin
//  mNodeList := XMLDoc.selectNodes('/Unilab/rqls/RQ/scls/SC');
//  result := IntToStr(mNodeList.length);
end;

function TUniLab.getHerkunftsland: string;
begin
  {$ifdef MS-Dev-Unilab}
  result := cHerkunftsLandSieheKunde;
  {$else}
  { TODO : getHerkunftsland }
  raise Exception.Create('getHerkunftsland -> Nicht implementiert');
  {$endif}
end;

function TUniLab.getProdukt: string;
var
   mNode : IXMLDomNode;
begin
//  mNode := XMLDoc.selectSingleNode('/Unilab/rqls/RQ/scls/SC/description');
//  result := mNode.text;
end;

function TUniLab.getStruktur: string;
begin
  {$ifdef MS-Dev-Unilab}
  result := '1 Food';
  {$else}
  { TODO : getStruktur}
  raise Exception.Create('getStruktur-> Nicht implementiert');
  {$endif}
end;

function TUniLab.getErrors:TStringList;
begin
  result := self.FErrorList;
end;


function TUniLab.getTemperatur: string;
begin
  {$ifdef MS-Dev-Unilab}
  result := 'RT';
  {$else}
  { TODO : getTemperatur}
  raise Exception.Create('getTemperatur-> Nicht implementiert');
  {$endif}
end;

function TUniLab.getVersenderland: string;
begin
  {$ifdef MS-Dev-Unilab}
  result := cVersenderLandSieheKunde;
  {$else}
  { TODO : getVersenderland}
  raise Exception.Create('getVersenderland -> Nicht implementiert');
  {$endif}
end;

function TUniLab.isUniLabFile:Boolean;
begin
//  result := XMLDoc.selectSingleNode('//Unilab[@xmlns="xsdUnilab"]') <> nil;
end;

function TUniLab.sucheNode(const aNodeName: String; aParentNode: IXMLNode; aNodeType : TNodeType):IXMLNode;
var
  mNode : IXMLNode;
  i,j : Integer;
  mSearchInChildNodes : Boolean;
begin
  result := nil;
  if aParentNode = nil then
    raise Exception.CreateFmt('%s -> "sucheNode" -> "aParentNode" ist nicht zugewiesen!',[ClassName]);

  if aParentNode.NodeName = aNodeName then
  begin
    result := aParentNode;
    exit;
  end;

  for mSearchInChildNodes := false to true do
  begin
    for i := 0 to aParentNode.ChildNodes.count-1 do
    begin
      try
        mNode:= aParentNode.ChildNodes[i];
        if mNode.NodeType <> aNodeType then
          Continue;

        if mSearchInChildNodes and mNode.HasChildNodes then
        begin
          result := sucheNode(aNodeName,mNode, aNodeType);
          if result <> nil then
            exit;
        end
        else if not mSearchInChildNodes and (mNode.NodeName = aNodeName) then
        begin
          result := mNode;
          exit;
        end;
      except
        on E : Exception do
        begin
          AddProt(E.Message,TInfoTyp.Fehler);
        end;
      end;//except
    end;//for
  end;
end;

function TUniLab.pruefeDaten: Boolean;
begin
  result := true;
end;

end.
