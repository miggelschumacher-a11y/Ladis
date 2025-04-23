unit uClientList;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Defaults, System.Generics.Collections, uBasisList, uLkJSON ;

type
  TClient = class(TObject)
  private
    fIP: string;
    fMessage: TlkJSONbase;
    fPort: Integer;
    fPcNr: Integer;
    fAngelegtAm: TDateTime;
    fNeu: Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    property IP: string read fIP write fIP;
    property Message: TlkJSONbase read fMessage write fMessage;
    property Port: Integer read fPort write fPort;
    property PcNr: Integer read fPcNr write fPcNr;
    property AngelegtAm: TDateTime read fAngelegtAm write fAngelegtAm;
    property Neu: Boolean read fNeu write fNeu;
  end;

  TClientList = class(TBasisList<TClient>)
  public
    type
      TSortIP = class(TComparer<TClient>)
      public
        function Compare(const aClient1, aClient2: TClient): Integer; override;
      end;

      TSortIP_PcNr = class(TComparer<TClient>)
      public
        function Compare(const aClient1, aClient2: TClient): Integer; override;
      end;

      TSortPcNr = class(TComparer<TClient>)
      public
        function Compare(const aClient1, aClient2: TClient): Integer; override;
      end;

      TSortAngelegtAm = class(TComparer<TClient>)
      public
        function Compare(const aClient1, aClient2: TClient): Integer; override;
      end;

    function FindIP(const aIP: string; aSorted: Boolean = true): TClient; overload;
    function FindIP(const aIP: string; aFindList: TClientList; aSorted: Boolean = true): Boolean; overload;
    function FindIP_PcNr(const aIP: string; aPcNr: Integer; aSorted: Boolean = true): TClient; overload;
    function FindIP_PcNr(const aIP: string; aPcNr: Integer; aFindList: TClientList; aSorted: Boolean = true): Boolean; overload;
    function IP_PcNrExists(const aIP: string; aPcNr: Integer; aSorted: Boolean = true): Boolean;
    function FindPcNr(aPcNr: Integer; aFindList: TClientList; aSorted: Boolean = true): Boolean;
    procedure SortIP;
    procedure SortIP_PcNr;
    procedure SortAngelegtAm;
    function DeleteAll_IP_PcNr(const aIP: string; aPcNr: Integer): Boolean;
  end;


implementation

uses
  System.Types, System.DateUtils;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TClient ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TClient.Create;
begin
  inherited Create;
  AngelegtAm := now
end;

destructor TClient.Destroy;
begin
  fMessage.Free;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TClientList **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TClientList.DeleteAll_IP_PcNr(const aIP: string; aPcNr: Integer): Boolean;
var
  mFindList: TClientList;
  mClient: TClient;
  I, mIndex: Integer;
begin
  result := false;
  mFindList:= TClientList.Create;
  try
    if FindIP_PcNr(aIP,aPcNr,mFindList)
    then begin
      for i := 0 to mFindList.Count -1
      do begin
        mIndex := IndexOf(mFindList[i]);

        if(mIndex > -1)
        then begin
          self.Remove(mFindList[i]);
          result := true;
        end;
      end; //for
    end;//if
  finally
    mFindList.Free;
  end;
end;

function TClientList.FindIP(const aIP: string; aSorted: Boolean = true): TClient;
var
  mClient: TClient;
  mFindList: TClientList;
begin
  mFindList:= TClientList.Create;
  try
    if FindIP(aIP, mFindList, aSorted)
    then result := mFindList.First
    else result := nil;
  finally
    mFindList.Free;
  end;
end;

function TClientList.FindIP(const aIP: string; aFindList: TClientList; aSorted: Boolean = true): Boolean;
var
  mClient: TClient;
  mSorter: TSortIP;
begin
  mSorter:= TSortIP.Create;
  mClient:= TClient.Create;
  try
    mClient.IP := aIP;
    result := Find(mClient,
                   aFindList,
                   mSorter,
                   aSorted);
  finally
    mSorter.Free;
    mClient.Free;
  end;
end;

function TClientList.FindIP_PcNr(const aIP: string; aPcNr: Integer; aSorted: Boolean = true): TClient;
var
  mClient: TClient;
  mFindList: TClientList;
begin
  mFindList:= TClientList.Create;
  try
    if FindIP_PcNr(aIP, aPcNr, mFindList, aSorted)
    then result := mFindList.First
    else result := nil;
  finally
    mFindList.Free;
  end;
end;

function TClientList.FindIP_PcNr(const aIP: string; aPcNr: Integer; aFindList: TClientList; aSorted: Boolean = true): Boolean;
var
  mClient: TClient;
  mSorter: TSortIP_PcNr;
begin
  mClient := TClient.Create();
  mSorter:= TSortIP_PcNr.Create;
  try
    mClient.IP := aIP;
    mClient.PcNr := aPcNr;
    result := Find(mClient, aFindList, mSorter, aSorted);
  finally
    mSorter.Free;
    mClient.Free;
  end;
end;

function TClientList.FindPcNr(aPcNr: Integer; aFindList: TClientList; aSorted: Boolean = true): Boolean;
var
  mClient: TClient;
  mSorter: TSortPcNr;
begin
  mClient := TClient.Create();
  mSorter:= TSortPcNr.Create;
  try
    mClient.PcNr := aPcNr;
    result := Find(mClient, aFindList, mSorter, aSorted);
  finally
    mSorter.Free;
    mClient.Free;
  end;
end;

function TClientList.IP_PcNrExists(const aIP: string; aPcNr: Integer; aSorted: Boolean = true): Boolean;
var
  mFindList: TClientList;
begin
  mFindList := TClientList.Create();
  try
    result := FindIP_PcNr(aIP,aPcNr,mFindList, aSorted);
  finally
    mFindList.Free;
  end;
end;

procedure TClientList.SortAngelegtAm;
var
  mSortAngelegtAm: TSortAngelegtAm;
begin
  mSortAngelegtAm:= TSortAngelegtAm.Create;
  try
    Sort((TComparer<TClient>(mSortAngelegtAm)));
  finally
    mSortAngelegtAm.Free;
  end;
end;

procedure TClientList.SortIP;
var
  mSortIP: TSortIP;
begin
  mSortIP:= TSortIP.Create;
  try
    Sort((TComparer<TClient>(mSortIP)));
  finally
    mSortIP.Free;
  end;
end;

procedure TClientList.SortIP_PcNr;
var
  mSortIP_PcNr: TSortIP_PcNr;
begin
  mSortIP_PcNr:= TSortIP_PcNr.Create;
  try
    Sort((TComparer<TClient>(TSortIP_PcNr.Create)));
  finally
    mSortIP_PcNr.Free;
  end;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TClientList.TSortAngelegtAm ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TClientList.TSortAngelegtAm.Compare(const aClient1, aClient2: TClient): Integer;
begin
  case CompareDateTime(aClient1.AngelegtAm,aClient2.AngelegtAm) of
    LessThanValue: result := -1;
    GreaterThanValue: result := 1;
    else result := 0;
  end;
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TClientList.TSortIP **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TClientList.TSortIP.Compare(const aClient1, aClient2: TClient): Integer;
begin
  result := CompareStr(aClient1.IP,aClient2.IP);
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TClientList.TSortIP_PcNr *******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TClientList.TSortIP_PcNr.Compare(const aClient1, aClient2: TClient): Integer;
begin
  result := CompareStr(aClient1.IP,aClient2.IP);

  if(result <> 0)
  then exit;

  result := aClient1.PcNr - aClient2.PcNr;
end;

{
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TClientList.TSortPcNr *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TClientList.TSortPcNr.Compare(const aClient1, aClient2: TClient): Integer;
begin
  result := aClient1.PcNr - aClient2.PcNr;
end;



{ TClientList.TSortPcNr }

{ TClientList.TSortAngelegtAm }

{ TClientList.TSortIP }

end.
