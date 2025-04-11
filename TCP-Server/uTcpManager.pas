unit uTcpManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uLkJson,dTcp,IdContext;

type
  TTcpManager = class(TInterfacedObject)
  private
    fDefaultClientPort: Integer;
    fDefaultHostPort: Integer;
    fClientPort: Integer;
    fHostPort: Integer;
    fWinHandle: Integer;
    fPC_Nr: Integer;
    fHostIP: string;
    fInfo: string;
    fJSONbase: TlkJSONbase;
    fTCPdata: TTCPdata;
    function GetDefaultClientPort: Integer;
    function GetDefaultHostPort: Integer;
    procedure DoAbmelden;
    procedure DoAnmelden;
  public
    constructor Create(aWinHandle: THandle);
    destructor Destroy; override;
    procedure ServerExecute(AContext: TIdContext); virtual;
    function GetIP_of_PC(const HostName: string): string;
    procedure MessageHeader(aJSON: TlkJSONobject); virtual;
    function ChildValueStr(aChild: TlkJSONbase; const aName: string; aDefaultValue: string = ''): string;
    property DefaultClientPort: Integer read GetDefaultClientPort write fDefaultClientPort;
    property DefaultHostPort: Integer read GetDefaultHostPort write fDefaultHostPort;
    property ClientPort: Integer read fClientPort write fClientPort;
    property HostPort: Integer read fHostPort write fHostPort;
    property WinHandle: Integer read fWinHandle;
    property PC_Nr: Integer read fPC_Nr write fPC_Nr;
    property HostIP: string read fHostIP write fHostIP;
    property TCPdata: TTCPdata read fTCPdata write fTCPdata;
  end;


implementation

uses
  JclStrings,WinSock,JclSysInfo,IniFiles, IdGlobal, uTcpMessage, uMessages;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTcpManager **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpManager.Create(aWinHandle: THandle);
var
  mIniFile : TIniFile;
begin
  inherited Create;
  fWinHandle := aWinHandle;
  TCPdata := TTCPdata.Create(nil);
  TCPdata.WinHandle := aWinHandle;
  mIniFile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  try
    HostPort := mIniFile.ReadInteger('TCP','HostPort', DefaultHostPort);
    HostIP := mIniFile.ReadString('TCP','Server-IP', '');
    ClientPort := mIniFile.ReadInteger('TCP','ClientPort', DefaultClientPort);
  finally
    mIniFile.Free;
  end;
//  Server-IP=172.16.80.1
end;

destructor TTcpManager.Destroy;
begin
  FreeAndNil(fTCPdata);
  inherited Destroy;
end;

function TTcpManager.ChildValueStr(aChild: TlkJSONbase; const aName: string; aDefaultValue: string = ''): string;
var
  tmpIndex: integer;
  tmpStr: {$IF CompilerVersion>=26}WideString{$ELSE}AnsiString{$IFEND};
begin
//  Result:= aDefaultValue;
//
//  if not Assigned(aChild)
//  then exit;
//
//  tmpStr:= (aChild as TlkJSONobject).getString(aName);//{$IF CompilerVersion>=26}getWideString{$ELSE}getString{$IFEND}(Name);
//
//  if tmpStr = '' then
//  begin
//    tmpIndex := (AChild as TlkJSONobject).IndexOfName(aName);
//    if tmpIndex <> -1
//    then Result := (AChild as TlkJSONobject).getString(tmpIndex);
//  end
//  else Result:= tmpStr;
end;

procedure TTcpManager.DoAbmelden;
var
  mTcpMessage: TTcpMessage;
begin
  mTcpMessage:= TTcpMessage.Create;
  mTcpMessage.Info := Format('%s -> %s %s hat Ladis mit PC-Nr. %s beendet.',
                            [ FormatDatetime('dd.mm.yyyy hh:nn:ss',now)
                             ,TlkJSONstring(fJSONbase.Field['Vorname']).Value
                             ,TlkJSONstring(fJSONbase.Field['Nachname']).Value
                             ,TlkJSONstring(fJSONbase.Field['PC_NR']).Value]);
  PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
end;

procedure TTcpManager.DoAnmelden;
var
  mTcpMessage: TTcpMessage;
begin
  mTcpMessage:= TTcpMessage.Create;
  mTcpMessage.Info := Format('%s -> %s %s hat Ladis mit PC-Nr. %s gestartet.',
                            [ FormatDatetime('dd.mm.yyyy hh:nn:ss',now)
                             ,TlkJSONstring(fJSONbase.Field['Vorname']).Value
                             ,TlkJSONstring(fJSONbase.Field['Nachname']).Value
                             ,TlkJSONstring(fJSONbase.Field['PC_NR']).Value]);
  PostMessage(fWinHandle,cOnInfo,Integer(mTcpMessage),0);
end;

function TTcpManager.GetDefaultClientPort: Integer;
begin
  result := 55022;
end;

function TTcpManager.GetDefaultHostPort: Integer;
begin
  result := 55021;
end;

function TTcpManager.GetIP_of_PC(const HostName: string): string;
var
  WSAData: TWSAData;
  R: PHostEnt;
  A: TInAddr;
begin
  Result := '0.0.0.0';
  WSAStartup($101, WSAData);
  R := Winsock.GetHostByName(PAnsiChar(AnsiString(HostName)));
  if Assigned(R) then
  begin
    A := PInAddr(r^.h_Addr_List^)^;
    Result := WinSock.inet_ntoa(A);
  end;
end;

procedure TTcpManager.MessageHeader(aJSON: TlkJSONobject);
begin
  aJSON.Add('PC_Nr',IntToStr(PC_Nr));
end;

procedure TTcpManager.ServerExecute(AContext: TIdContext);
var
  s: string;
  //i,
  i,mBufferSize,mZahl: integer;
  mItem: TlkJSONbase;
  mJSONlist: TlkJSONlist;
  mJSONnumber: TlkJSONobject;
  mJSONtype: TlkJSONtypes;
  mData: TStringlist;
  mVariant: Variant;
begin
  mData:= TStringlist.Create;
  try
    try
    //  i := SizeOf(AContext.Connection.Socket.InputBuffer);
      mBufferSize := AContext.Connection.IOHandler.InputBuffer.Size;
      if (mBufferSize <= 0)
      then exit;

//      AContext.Connection.IOHandler.ReadStrings(mData);
//      fJSONbase := TlkJSON.ParseText(mData.Text);
      s := AContext.Connection.IOHandler.ReadString(mBufferSize);
      fJSONbase := TlkJSON.ParseText(s);

      if not Assigned(fJSONbase)
      then exit;

      try
        mItem := fJSONbase.Field['MessageKategorie'];
        if not Assigned(mItem)
        then exit;

        mVariant := mItem.Value;
        mJSONtype := mItem.SelfType;

        if(mJSONtype <> TlkJSONtypes.jsNumber)
        then exit;

        mZahl := (mItem as TlkJSONnumber).Value;
        case TMessageKategorie(mZahl) of
          TMessageKategorie.mkgAnmelden: TThread.Queue(nil,
                                                       procedure
                                                       begin
                                                         DoAnmelden();
                                                       end);
          TMessageKategorie.mkgAbmelden: TThread.Queue(nil,
                                                       procedure
                                                       begin
                                                         DoAbmelden();
                                                       end);
        end;//case
    //     for I := 0 to mJSONbase.Count - 1
    //     do begin
    //       mItem := mJSONbase.Field['MessageKategorie'] ;
    //       if not Assigned(mItem)
    //       then exit;
    //
    //       mJSONtype := mItem.SelfType;
    //       if mJSONtype = TlkJSONtypes.jsNumber
    //       then mZahl := (mItem as TlkJSONnumber).Value;
    //
    //       s := '';
    //       case TMessageKategorie(mZahl) of
    //         TMessageKategorie.mkgAnmelden: s := DoAnmelden(mJSONbase);
    //       end;//case
    //
    //
    //     tmpStr:= (aChild as TlkJSONobject).getString(aName);//{$IF CompilerVersion>=26}getWideString{$ELSE}getString{$IFEND}(Name);
    //
    //     s := ChildValueStr(mItem,'MessageKategorie');
    //     end;//for
      finally
        AContext.Connection.Socket.Close;
      end;
    except
      on E: Exception
      do begin
        AContext.Connection.Socket.Close;
        raise Exception.Create(E.Message);
      end;
    end;
  finally
    mData.Free;
  end;
// if not AContext.Connection.Socket.InputBufferIsEmpty
// then ; //Move(mBuffer,Length(AContext.Connection.Socket.InputBuffer));
 //.ReadBytes(mBuffer,1,false);

//  s := AContext.Connection.Socket.ReadLn();// .Binding.Receive(mBuffer);
//  if (AContext.Data <> nil)
//  then s := '';
end;

end.

