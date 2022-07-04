unit uFehler;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  SyncObjs, uFehlerMemData, JvDBUltimGrid;

type
  IFehler = interface(IInterface)
    function GetFehlerMemData: TFehlerMemData; stdcall;
    procedure Init(aGrid: TJvDBUltimGrid); stdcall;
    procedure AddFehler(aPI: int64; const aPB: string; aAnalyseNr: Integer; const aAnalyseBez: string; aKundeNr: Integer; const aKundeName, aFehlerText, aDateinamePB: string; aOk: Boolean; aDB_ID, aUlfd, aID: Integer; aFehlerTyp: TFehlerType); stdcall;
    procedure Clear; stdcall;
    function LocatePB(const aPB: string): Integer;
    property FehlerMemData: TFehlerMemData read GetFehlerMemData;
  end;

  TFehler = class(TInterfacedObject, IFehler)
  private
    fFehlerMemData: TFehlerMemData;
  protected
    fConString: string;
  public
    constructor Create(const aConnectionString: string); reintroduce;
    destructor Destroy; override;
    function GetFehlerMemData: TFehlerMemData; stdcall;
    procedure Init(aGrid: TJvDBUltimGrid); virtual; stdcall; abstract;
    procedure AddFehler(aPI: int64; const aPB: string; aAnalyseNr: Integer; const aAnalyseBez: string; aKundeNr: Integer; const aKundeName, aFehlerText, aDateinamePB: string; aOk: Boolean; aDB_ID, aUlfd, aID: Integer; aFehlerTyp: TFehlerType); stdcall;
    procedure Clear; stdcall;
    function LocatePB(const aPB: string): Integer;
    property FehlerMemData: TFehlerMemData read GetFehlerMemData;
  end;


implementation


{
***************************************************************************************************************************************************************************************************************************************************** TFehler ******************************************************************************************************************************************************************************************************************************************************
}
constructor TFehler.Create(const aConnectionString: string);
begin
  inherited Create;
  fConString := aConnectionString;
  fFehlerMemData := TFehlerMemData.Create(nil);
end;

destructor TFehler.Destroy;
begin
  FreeAndNil(fFehlerMemData);
  inherited Destroy;
end;

procedure TFehler.AddFehler(aPI: int64; const aPB: string; aAnalyseNr: Integer; const aAnalyseBez: string; aKundeNr: Integer; const aKundeName, aFehlerText, aDateinamePB: string; aOk: Boolean; aDB_ID, aUlfd, aID: Integer; aFehlerTyp: TFehlerType);
begin
  if(aID > 0)
  then FehlerMemData.mtFehler.Edit()
  else FehlerMemData.mtFehler.Append();

  FehlerMemData.mtFehler['PI'] := aPI;
  FehlerMemData.mtFehler['PB'] := aPB;
  FehlerMemData.mtFehler['AnalyseNr'] := aAnalyseNr;
  FehlerMemData.mtFehler['AnalyseBez'] := aAnalyseBez;
  FehlerMemData.mtFehler['KundeNr'] := aKundeNr;
  FehlerMemData.mtFehler['KundeName'] := aKundeName;
  FehlerMemData.mtFehler['FehlerText'] := FehlerMemData.mtFehlerFehlerText.AsString + aFehlerText;
  FehlerMemData.mtFehler['DateinameLangePB_PDF'] := aDateinamePB;
  FehlerMemData.mtFehler['Ok'] := Integer(aOk);
  FehlerMemData.mtFehler['DB_ID'] := aDB_ID;
  FehlerMemData.mtFehler['Ulfd'] := aUlfd;
  FehlerMemData.mtFehler['FehlerTyp'] := Integer(aFehlerTyp);
//  TVersandCheckType
  FehlerMemData.mtFehler.Post;
end;

procedure TFehler.Clear;
begin
  FehlerMemData.mtFehler.EmptyDataset;
end;

function TFehler.GetFehlerMemData: TFehlerMemData;
begin
  result := fFehlerMemData;
end;

function TFehler.LocatePB(const aPB: string): Integer;
begin
  result := FehlerMemData.LocatePB(aPB);
end;



end.
