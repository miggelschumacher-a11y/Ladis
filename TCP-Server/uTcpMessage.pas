unit uTcpMessage;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TMessageZiel = ( mzlToServer, mzlToClient);
  TMessageKategorie = ( mkgAnmelden,
                        mkgAbmelden,
                        mkgClientPingToServer,
                        mkgClientReplyToServerPing,
                        mkgClientLifeSign,
                        mkgServerPingToClient,
                        mkgServerReplyToClientPing
                         );

  ITcpMessage = interface(IInterface)
    function GetKategorie: TMessageKategorie; stdcall;
    function GetData: TStrings; stdcall;
    procedure SetKategorie(Value: TMessageKategorie); stdcall;
    procedure SetData(Value: TStrings); stdcall;
    property Kategorie: TMessageKategorie read GetKategorie write SetKategorie;
    property Data: TStrings read GetData write SetData;
  end;

  TTcpMessage = class(TInterfacedObject)
  private
    fInfo: string;
  public
    property Info: string read fInfo write fInfo;
  end;


implementation



end.
