unit uPBneuErstellt;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisList,
  //System.Generics.Collections,
  System.Generics.Defaults;

type
  TPBneuErstellt = class(TObject)
  private
    fEmailAdresse: string;
    fEmailBody: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    property EmailAdresse: string read fEmailAdresse write fEmailAdresse;
    property EmailBody: TStringList read fEmailBody write fEmailBody;
  end;

  TPBneuErstelltList = class(TBasisList<TPBneuErstellt>)
  private
    type
      TSortEmailAdresse = class(TComparer<TPBneuErstellt>)
        function Compare(const aPBneuErstellt1, aPBneuErstellt2: TPBneuErstellt): Integer; override;
      end;

  public
    function FindEmailAdresse(const aEmailAdresse: string; aSorted: Boolean = true): TPBneuErstellt; overload;
    function FindEmailAdresse(const aEmailAdresse: string; aFindList: TPBneuErstelltList; aSorted: Boolean = true): Boolean; overload;
  end;

  { TPBneuErstelltList.TSortEmailAdresse }



implementation

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TPBneuErstellt ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPBneuErstellt.Create;
begin
  inherited Create;
  fEmailBody := TStringList.Create();
end;

destructor TPBneuErstellt.Destroy;
begin
  FreeAndNil(fEmailBody);
  inherited Destroy;
end;

{ TPBneuErstelltList }

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPBneuErstelltList **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPBneuErstelltList.FindEmailAdresse(const aEmailAdresse: string; aSorted: Boolean = true): TPBneuErstellt;
var
  mSortEmailAdresse: TSortEmailAdresse;
  mPBneuErstellt: TPBneuErstellt;
  mFindList: TPBneuErstelltList;
begin
  mFindList:= TPBneuErstelltList.Create;
  mPBneuErstellt:= TPBneuErstellt.Create;
  mSortEmailAdresse:= TSortEmailAdresse.Create;
  try
    mPBneuErstellt.EmailAdresse := aEmailAdresse;
    if Find(mPBneuErstellt,
            mFindlist,
            mSortEmailAdresse,
            aSorted)
    then result := mFindlist.First
    else result := nil;
  finally
    mPBneuErstellt.Free;
    mSortEmailAdresse.Free;
    mFindList.Free;
  end;
end;

function TPBneuErstelltList.FindEmailAdresse(const aEmailAdresse: string; aFindList: TPBneuErstelltList; aSorted: Boolean = true): Boolean;
var
  mSortEmailAdresse: TSortEmailAdresse;
  mPBneuErstellt: TPBneuErstellt;
begin
  mPBneuErstellt:= TPBneuErstellt.Create;
  mSortEmailAdresse:= TSortEmailAdresse.Create;
  try
    mPBneuErstellt.EmailAdresse := aEmailAdresse;
    result := Find(mPBneuErstellt,
                   aFindlist,
                   mSortEmailAdresse,
                   aSorted);
  finally
    mPBneuErstellt.Free;
    mSortEmailAdresse.Free;
  end;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPBneuErstelltList.TSortEmailAdresse *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPBneuErstelltList.TSortEmailAdresse.Compare(const aPBneuErstellt1, aPBneuErstellt2: TPBneuErstellt): Integer;
begin
  result := CompareStr(aPBneuErstellt1.fEmailAdresse,aPBneuErstellt2.fEmailAdresse);
end;

end.
