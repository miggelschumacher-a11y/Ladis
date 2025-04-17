unit uTcpMessage;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TMessageZiel = ( mzlToServer, mzlToClient);
  TMessageKategorie = ( mkgAnmelden,
                        mkgAbmelden,
                        mkgClientReplyToServerPing,
                        mkgClientLifeSign,
                        mkgServerPingToClient,
                        mkgPcNrInUseToClient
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
    fIP: string;
    fNachname: string;
    fPcNr: Integer;
    fVorname: string;
    fMessageKategorie: TMessageKategorie;
  public
    property Info: string read fInfo write fInfo;
    property IP: string read fIP write fIP;
    property Nachname: string read fNachname write fNachname;
    property PcNr: Integer read fPcNr write fPcNr;
    property Vorname: string read fVorname write fVorname;
    property MessageKategorie: TMessageKategorie read fMessageKategorie write fMessageKategorie;
  end;


implementation



end.
