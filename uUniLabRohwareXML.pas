unit uUniLabRohwareXML;

interface

uses
  System.SysUtils, System.Classes, Xml.XMLDoc, ActiveX, MSXML, comobj,
  ImpExpUniLab;

type
  TUniLabRohwareXML = class(TUniLab)
  public
    function getProdukt:string;override;
    function getAnzahlProben: string;override;
  end;

implementation

{ TUniLabRohware }


{ TUniLabRohware }

function TUniLabRohwareXML.getAnzahlProben: string;
var
   mNodeList : IXMLDomNodeList;
begin
//  mNodeList := XMLDoc.selectNodes('/Unilab/scls/SC');
//  result := IntToStr(mNodeList.length);
end;

function TUniLabRohwareXML.getProdukt: string;
var
   mNode : IXMLDomNode;
begin
//  mNode := XMLDoc.selectSingleNode('/Unilab/scls/SC/description');
//  result := mNode.text;
end;

end.
