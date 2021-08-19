unit uImpExpXML;

interface

uses
  classes, impexp, Xml.XMLDoc, comobj, MSXML;

type
  TImpExpXML = class abstract(TImportdata)
  protected
    FxmlDoc: IXMLDOMDocument2;
  public
    constructor Create(aPara: TImpExpPara); reintroduce;
  end;

implementation

constructor TImpExpXML.Create(aPara: TImpExpPara);
begin
  inherited Create(aPara);
  // Speicherfreigabe ist nicht nötig, da Interface!
  FxmlDoc := CreateOleObject('Microsoft.XMLDOM') as IXMLDomDocument2;
end;

end.
