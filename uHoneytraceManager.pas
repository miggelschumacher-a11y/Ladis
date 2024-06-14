unit uHoneytraceManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJSON,uExportParameter, uExport;


type
  TExportHoneytrace = class(TExportPB)
  private
    fJsonData: TStringList;
    function AddToObject(const aName, aValue: string; aAddTo: TlkJSONobject = nil): TlkJSONobject;
    function DocumentID(aExportParameter: IExportParameter): string;
    function EpcClass(aExportParameter: IExportParameter): string;
    function PbDatum(aExportParameter: IExportParameter): string;
    function QuantityList(const aPB: string): TlkJSONlist;
  protected
    function MakeFile: string; override;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; const aDateiname: string = ''); override;
  end;

  THoneytraceManager = class(TInterfacedObject)
  end;


implementation

uses
  Sonstig,uException, JclStrings,  IdHash, uConvertDatum;

{
************************************************************************************************************************************************************************************************************************************************ TExportHoneytrace *************************************************************************************************************************************************************************************************************************************************
}
constructor TExportHoneytrace.Create;
begin
  inherited Create;
  fFileExtension := 'json';
  fJsonData := TStringList.Create();
end;

destructor TExportHoneytrace.Destroy;
begin
  FreeAndNil(fJsonData);
  inherited Destroy;
end;

function TExportHoneytrace.AddToObject(const aName, aValue: string; aAddTo: TlkJSONobject = nil): TlkJSONobject;
begin
  if not Assigned(aAddTo)
  then aAddTo := TlkJSONobject.Create;

  aAddTo.Add(aName,aValue);
  result := aAddTo;
end;

function TExportHoneytrace.DocumentID(aExportParameter: IExportParameter): string;
begin
  result := Format('%s-%s',[IntToStr(aExportParameter.PI),aExportParameter.PbMitVersion]);
end;

function TExportHoneytrace.EpcClass(aExportParameter: IExportParameter): string;
begin
  result := Format('%s.%s',[aExportParameter.Produkt,aExportParameter.LotNumber]);
end;

function TExportHoneytrace.MakeFile: string;
const cDelimiter = ';';
var
  I: Integer;
  mExportParameterPtr: IExportParameter;
  s: string;
  mJsEintrag,
  mDocumentObject,
  mJsAttributeObject,
  mTmpObject,
  mTransformationObject: TlkJSONobject;
  mMDA_AttachmentObject: TlkJSONobject;
  mHauptJsArray,
  mMDA_AttachmentJsArray,
  mDestinationJsArray,
  mQuantityJsArray,
  mSourceJsArray,
  mBizTransactionJsArray,
  mInputQuantityJsArray,
  mOutputQuantitJsArray: TlkJSONlist;
   //--------------
  function AnalyseErgebnisOk(aErgebnis: integer):string;
  begin
    if(aErgebnis in [1,2])
    then result := 'true'
    else result := 'false';
  end;
begin
  if (fExportParameterList.Count <= 0)
  then exit;

  mHauptJsArray := TlkJSONlist.Create;
  mMDA_AttachmentJsArray:= TlkJSONlist.Create;
  mDestinationJsArray:= TlkJSONlist.Create;
  mQuantityJsArray:= TlkJSONlist.Create;
  mSourceJsArray:= TlkJSONlist.Create;
  try
    // Datenzeilen
    for I := 0 to fExportParameterList.Count - 1
    do begin
      mExportParameterPtr := TExportParameter(fExportParameterList[i]);
      // Document-Object füllen
      mDocumentObject:= TlkJSONobject.Create;
      mHauptJsArray.Add(mDocumentObject);
      // Attributes
      mJsAttributeObject := TlkJSONobject.Create;
      mDocumentObject.Add('attributes',mJsAttributeObject);
      mJsAttributeObject.Add('urn:tilkal:platform:mda#acceptance',mExportParameterPtr.GesamtErgebnis = 3);
      mJsAttributeObject.Add('urn:tilkal:platform:mda#attachment',mMDA_AttachmentJsArray);
      mMDA_AttachmentObject := TlkJSONobject.Create;
      mMDA_AttachmentObject.Add('hash','hash');
      mMDA_AttachmentObject.Add('id','id');
      mMDA_AttachmentObject.Add('name','name');
      mMDA_AttachmentObject.Add('type','application/pdf');
      mMDA_AttachmentJsArray.Add(mMDA_AttachmentObject);
      // destinationList
      mDocumentObject.Add('destinationList',mDestinationJsArray);
      mDestinationJsArray.Add(AddToObject('destination', 'urn:tilkal:platform:id:sgln:loc:NOREVOGmbH.000.0'));
      mDocumentObject.Add('eventTime',mExportParameterPtr.PbDatum);
      mDocumentObject.Add('eventTimeZoneOffset','+02:00');
      mDocumentObject.Add('id','urn:tilkal:platform:TESTING:'+DocumentID(mExportParameterPtr));
      mDocumentObject.Add('kind','Biztransaction');
      // quantityList
      mDocumentObject.Add('quantityList',mQuantityJsArray);
      mQuantityJsArray.Add(AddToObject('epcClass','urn:tilkal:platform:id:lgtin:class:no'+EpcClass(mExportParameterPtr)));
      // sourceList
      mDocumentObject.Add('sourceList',mSourceJsArray);
      mSourceJsArray.Add(AddToObject('source','urn:tilkal:platform:id:sgln:loc:intertek.0001'));
      mDocumentObject.Add('type','TESTING');
      // Transformation-Object füllem
      mTransformationObject := TlkJSONobject.Create;
      mHauptJsArray.Add(mTransformationObject);
      mTransformationObject.Add('action','ADD');
      mTransformationObject.Add('bizLocation','urn:tilkal:platform:id:sgln:loc:intertek.0001');
      mTransformationObject.Add('bizStep','urn:epcglobal:cbv:bizstep:transforming');
      // bizTransactionList
      mBizTransactionJsArray:= TlkJSONlist.Create;
      mTransformationObject.Add('bizTransactionList',mBizTransactionJsArray);
      mTmpObject := TlkJSONobject.Create;
      mTmpObject.Add('bizTransaction','urn:tilkal:platform:TESTING:'+DocumentID(mExportParameterPtr));
      mTmpObject.Add('type','TESTING');
      mBizTransactionJsArray.Add(mTmpObject);
      mTransformationObject.Add('disposition','urn:epcglobal:cbv:disp:active');
      mTransformationObject.Add('eventTime',PbDatum(mExportParameterPtr));
      mTransformationObject.Add('eventTimeZoneOffset','+02:00');
      mTransformationObject.Add('eventType','TransformationEvent');
      mTmpObject := TlkJSONobject.Create;
      mTmpObject.Add('comments','Intertek-sample-test');
      mTransformationObject.Add('extensions',mTmpObject);
      // inputQuantityList
      mTransformationObject.Add('inputQuantityList',QuantityList(mExportParameterPtr.PbMitVersion));
      mTmpObject.Add('kind','Event');
      // outputQuantityList
      mTransformationObject.Add('ioutputQuantityList',QuantityList(mExportParameterPtr.PbMitVersion));
    end;//for

  //  fCsvData.SaveToFile(fDateiname);
  finally
    mTransformationObject.Free;
    mHauptJsArray.Free;
  end;
end;

function TExportHoneytrace.PbDatum(aExportParameter: IExportParameter): string;
var
  mDatum: TDateTime;
begin
  if not TryStrToDateTime(aExportParameter.PbDatum,mDatum)
  then ELadisException.Create('TExportHoneytrace.PbDatum'+#13#10+Format('PB-Datum %s ist ungültig!',[aExportParameter.PbDatum])+#13#10+'Bitte der IT melden!');

  result := TConvertDatum.Static_DbDateToStr(mDatum);
end;

function TExportHoneytrace.QuantityList(const aPB: string): TlkJSONlist;
var
  mPBmitVersionList: TExportParameterList;
  mExportParameterPtr: TExportParameter;
  mTmpObject: TlkJSONobject;
  i: integer;
begin
  result := nil;
  mPBmitVersionList:= TExportParameterList.Create;
  fExportParameterList.SortPB_MitVersion();
  // Suche PB mit Version
  if fExportParameterList.FindPB(aPB,mPBmitVersionList)
  then raise ELadisException.Create('TExportHoneytrace.QuantityList'+#13#10+Format('Konnte PB %s nicht in Liste finden',[aPB]));

  result := TlkJSONlist.Create;
  for I := 0 to mPBmitVersionList.Count - 1
  do begin
    mExportParameterPtr := TExportParameter(fExportParameterList[i]);
    mTmpObject := TlkJSONobject.Create;
    mTmpObject.Add('epcClass','urn:tilkal:platform:id:lgtin:class:no.'+EpcClass(mExportParameterPtr));
    mTmpObject.Add('quantity',mExportParameterPtr.Anzahl);
    mTmpObject.Add('uom',mExportParameterPtr.Einheit);
    result.Add(mTmpObject);
  end;//for
end;

class procedure TExportHoneytrace.StaticDoExport(aExportParameterList: TExportParameterList; aExportKategorie: TExportKategorie; const aDateiname: string = '');
var
  mExportHoneytrace: TExportHoneytrace;
begin
  mExportHoneytrace := TExportHoneytrace.Create();
  try
    mExportHoneytrace.ExportKategorie := aExportKategorie;
    mExportHoneytrace.DoExport(aExportParameterList,aDateiname);
  finally
    mExportHoneytrace.Free;
  end;
end;




end.
