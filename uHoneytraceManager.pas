unit uHoneytraceManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJSON, uExport;


type
  TExportHoneytrace = class(TExportPB)
  private
    fJsonData: TStringList;
  protected
    function MakeFile: string; override;
  public
    constructor Create;
    destructor Destroy; override;
  end;

  THoneytraceManager = class(TInterfacedObject)
  end;


implementation

uses
    uExportParameter;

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

function TExportHoneytrace.MakeFile: string;
const cDelimiter = ';';
var
  I: Integer;
  mExportParameterPtr: IExportParameter;
  s: string;
  mJsEintrag,
  mHauptObject,
  mJsAttributeObject,
  mMDA_AttachmentObject: TlkJSONobject;
  mHauptJsArray,
  mMDA_AttachmentJsArray,
  mDestinationJsArray,
  mQuantityJsArray,
  mSourceJsArray,
  mBizTransactionJsArray,
  mInputQuantityJsArray,
  mOutputQuantitJsArray
  : TlkJSONlist;
begin
  if (fExportParameterList.Count <= 0)
  then exit;

  mHauptObject := TlkJSONobject.Create;
  mHauptJsArray := TlkJSONlist.Create;
  mMDA_AttachmentJsArray:= TlkJSONlist.Create;
  mDestinationJsArray:= TlkJSONlist.Create;
  try
    mHauptJsArray.Add(mHauptObject);
    // Datenzeilen
    for I := 0 to fExportParameterList.Count - 1
    do begin
      mExportParameterPtr := TExportParameter(fExportParameterList[i]);
      // Attributes
      mJsAttributeObject := TlkJSONobject.Create;
      mHauptObject.Add('attributes',mJsAttributeObject);
      mJsAttributeObject.Add('urn:tilkal:platform:mda#acceptance',mExportParameterPtr.GesamtErgebnis = 3);
      mJsAttributeObject.Add('urn:tilkal:platform:mda#attachment',mMDA_AttachmentJsArray);
      mMDA_AttachmentObject := TlkJSONobject.Create;
      mMDA_AttachmentObject.Add('hash','hash');
      mMDA_AttachmentObject.Add('id','id');
      mMDA_AttachmentObject.Add('name','name');
      mMDA_AttachmentObject.Add('type','application/pdf');
      mMDA_AttachmentJsArray.Add(mMDA_AttachmentObject);
      // destinationList
      mDestinationJsArray.Add();
    end;//for

  //  fCsvData.SaveToFile(fDateiname);
  finally
    mHauptJsArray.Free;
  end;
end;



end.
