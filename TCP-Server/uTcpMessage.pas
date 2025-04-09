unit uTcpMessage;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TMessageZiel = ( mzlToServer, mzlToClient);
  TMessageKategorie = ( mkgAnmelden );

  ITcpMessage = interface(IInterface)
    function GetKategorie: TMessageKategorie; stdcall;
    function GetData: TStrings; stdcall;
    procedure SetKategorie(Value: TMessageKategorie); stdcall;
    procedure SetData(Value: TStrings); stdcall;
    property Kategorie: TMessageKategorie read GetKategorie write SetKategorie;
    property Data: TStrings read GetData write SetData;
  end;

  TTcpMessage = class(TInterfacedObject, ITcpMessage)
  private
    fKategorie: TMessageKategorie;
    fData: TStrings;
    function GetData: TStrings; stdcall;
    function GetKategorie: TMessageKategorie; stdcall;
    procedure SetData(Value: TStrings); stdcall;
    procedure SetKategorie(Value: TMessageKategorie); stdcall;
  protected
  public
    constructor Create;
    destructor Destroy; override;
    property Kategorie: TMessageKategorie read fKategorie write fKategorie;
    property Data: TStrings read fData write fData;
  end;


implementation

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTcpMessage **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTcpMessage.Create;
begin
  fData := TStrings.Create();
end;

destructor TTcpMessage.Destroy;
begin
  FreeAndNil(fData);
  inherited Destroy;
end;

function TTcpMessage.GetData: TStrings;
begin
  result := fData;
end;

function TTcpMessage.GetKategorie: TMessageKategorie;
begin
  result := fKategorie;
end;

procedure TTcpMessage.SetData(Value: TStrings);
begin
  fData := Value;
end;

procedure TTcpMessage.SetKategorie(Value: TMessageKategorie);
begin
  fKategorie := Value;
end;



end.
