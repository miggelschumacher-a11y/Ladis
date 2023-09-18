unit uXmlImport;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uImport, XMLDoc, XMLIntf, uImportTestData;

type
  TXmlImport = class(TInterfacedObject, IImport)
  private
    fXml: IXMLDocument;
  public
    constructor Create;
    procedure CreateImportTestData(aStartDatum, aEndDatum: TDatetime; aMinPIproTrag, aMaxPIproTrag, aMinAnalyseProPI, aMaxAnalyseProPI: Integer); stdcall;
    procedure DoImport; stdcall;
    property Xml: IXMLDocument read fXml write fXml;
  end;

  TXmlImportTestData = class(TImportTestData)
  private
    fXml: IXMLDocument;
    fAnalyseNode: IXmlNode;
    fQuellNode: IXmlNode;
    fErgebnisNode: IXmlNode;
    fProbeNode: IXmlNode;
  protected
    procedure AddPI(const aPI: string); override;
    procedure AddAnalyse(aAnalyseNr, aULfdNr: Integer); override;
    procedure DoBeforeCreateTestData; override;
    procedure AddErgebniss(aWert: Double); override;
    procedure DoAfterCreateTestData; override;
  public
    constructor Create(AMaxDatum, AMinDatum: TDatetime; AMaxAnzahlPIproTag, AMaxAnzahlAnalysePerPI: Integer; const aDateiname: string; aErzeugtAm: TDatetime);
    property Xml: IXMLDocument read fXml write fXml;
  end;


implementation

{
**************************************************************************************************************************************************************************************************************************************************** TXmlImport ****************************************************************************************************************************************************************************************************************************************************
}
constructor TXmlImport.Create;
begin
  inherited Create;
  fXml := TXMLDocument.Create(nil);
  Xml.Active:=True;
  Xml.Options:= Xml.Options + [doNodeAutoIndent];//!
end;

procedure TXmlImport.CreateImportTestData(aStartDatum, aEndDatum: TDatetime; aMinPIproTrag, aMaxPIproTrag, aMinAnalyseProPI, aMaxAnalyseProPI: Integer);
var
  mTmpNode: IXMLNode;
  mAktuellesDatum: TDateTime;
begin
//<?xml version="1.0" encoding="utf-8"?>
//<?xml-stylesheet type="text/xsl" href="stylesheet.xsl"?>
//<Quelle Name="">
//  <!--Für jede Probe ein Eintrag-->
//  <Probe PI="" Quelle-Wann="">
//    <!--Für jede Analyse der Probe ein Eintrag-->
//    <Analysen Analysen-Nr="" Zeilen-Nr="">
//      <!--Für jedes Ergebnis der Analyse ein Eintrag-->
//      <Ergebnis Wert=""></Ergebnis>
//    </Analysen>
//  </Probe>
//</Quelle>

//<?xml version="1.0" encoding="ISO-8859-1"?>;
//<?xml-stylesheet type="text/xsl" href="stylesheet.xsl"?>

  Xml.AddChild('Quelle');
  mTmpNode.Attributes['x'] := 'gg';
end;

procedure TXmlImport.DoImport;
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;

{
************************************************************************************************************************************************************************************************************************************************ TXmlImportTestData ************************************************************************************************************************************************************************************************************************************************
}
constructor TXmlImportTestData.Create(AMaxDatum, AMinDatum: TDatetime; AMaxAnzahlPIproTag, AMaxAnzahlAnalysePerPI: Integer; const aDateiname: string; aErzeugtAm: TDatetime);
begin
  inherited Create(AMaxDatum, AMinDatum, AMaxAnzahlPIproTag, AMaxAnzahlAnalysePerPI, aDateiname, aErzeugtAm);
  fXml := TXMLDocument.Create(nil);
  fXml.Active := true;
  fXml.Options:= Xml.Options + [doNodeAutoIndent];//!
end;

procedure TXmlImportTestData.AddAnalyse(aAnalyseNr, aULfdNr: Integer);
begin
  fAnalyseNode := fProbeNode.AddChild('Analyse');
  fAnalyseNode.Attributes['Analysen-Nr'] := IntToStr(aAnalyseNr);
  fAnalyseNode.Attributes['Zeilen-Nr'] := IntToStr(aULfdNr);
end;

procedure TXmlImportTestData.AddErgebniss(aWert: Double);
begin
  fErgebnisNode := fAnalyseNode.AddChild('Ergebnis');
  fErgebnisNode.Attributes['Wert'] := FloatToStr(aWert);
end;

procedure TXmlImportTestData.AddPI(const aPI: string);
begin
  fProbeNode := fQuellNode.AddChild('Probe');
  fProbeNode.Attributes['PI'] := aPI;
  fProbeNode.Attributes['Quelle-Wann'] := FormatDateTime('dd.mm.yyyy hh:nn:ss', ErzeugtAm);
end;

procedure TXmlImportTestData.DoAfterCreateTestData;
var
  s : string;
begin
  s := ExtractFilePath(ParamStr(0));
  Xml.
  Xml.SaveToFile(s + 'XML-Test_Import.xml');
end;

procedure TXmlImportTestData.DoBeforeCreateTestData;
begin
  inherited DoBeforeCreateTestData;
  Xml.Version := '1.0';
  Xml.Encoding := 'utf-8';
  //<?xml version="1.0" encoding="utf-8"?>
//<?xml-stylesheet type="text/xsl" href="stylesheet.xsl"?>
  fQuellNode := Xml.AddChild('Quelle');
  fQuellNode.Attributes['Name'] := Dateiname;
end;



end.
