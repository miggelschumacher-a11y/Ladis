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


    function FindIP_PcNr(const aIP: string; aPcNr: Integer; aSorted: Boolean = true): TClient; overload;
    function FindIP_PcNr(const aIP: string; aPcNr: Integer; aFindList: TClientList; aSorted: Boolean = true): Boolean; overload;
    function IP_PcNrExists(const aIP: string; aPcNr: Integer; aSorted: Boolean = true): Boolean;
    function FindPcNr(aPcNr: Integer; aFindList: TClientList; aSorted: Boolean = true): Boolean;
    procedure SortIP_PcNr;
    procedure SortAngelegtAm;
    procedure DeleteAll_IP_PcNr(const aIP: string; aPcNr: Integer);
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
procedure TClientList.DeleteAll_IP_PcNr(const aIP: string; aPcNr: Integer);
var
  mFindList: TClientList;
  mClient: TClient;
  I, mIndex: Integer;
begin
  mFindList:= TClientList.Create;
  try
    if FindIP_PcNr(aIP,aPcNr,mFindList)
    then begin
      for i := 0 to mFindList.Count -1
      do begin
        mIndex := IndexOf(mFindList[i]);

        if(mIndex > -1)
        then self.Remove(mFindList[i]);
      end; //for
    end;//if
  finally
    mFindList.Free;
  end;
end;

function TClientList.FindIP_PcNr(const aIP: string; aPcNr: Integer; aSorted: Boolean = true): TClient;
var
  mClient: TClient;
  mSorter: TSortIP_PcNr;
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

function TClientList.FindPcNr(aPcNr: Integer; aFindList: TClientList; aSorted: Boolean): Boolean;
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
begin
  Sort((TComparer<TClient>(TSortAngelegtAm.Create)));
end;

procedure TClientList.SortIP_PcNr;
begin
  Sort((TComparer<TClient>(TSortIP_PcNr.Create)));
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


{ TClientList.TSortPcNr }

function TClientList.TSortPcNr.Compare(const aClient1, aClient2: TClient): Integer;
begin
  result := aClient1.PcNr - aClient2.PcNr;
end;

{ TClientList.TSortAngelegtAm }

function TClientList.TSortAngelegtAm.Compare(const aClient1, aClient2: TClient): Integer;
begin
  case CompareDateTime(aClient1.AngelegtAm,aClient2.AngelegtAm) of
    LessThanValue: result := -1;
    GreaterThanValue: result := 1;
    else result := 0;
  end;
end;

end.
