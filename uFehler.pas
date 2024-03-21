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
  public
    constructor Create; reintroduce;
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
constructor TFehler.Create;
begin
  inherited Create;
  fFehlerMemData := TFehlerMemData.Create(nil);
end;

destructor TFehler.Destroy;
begin
  FreeAndNil(fFehlerMemData);
  inherited Destroy;
end;

procedure TFehler.AddFehler(aPI: int64; const aPB: string; aAnalyseNr: Integer; const aAnalyseBez: string; aKundeNr: Integer; const aKundeName, aFehlerText, aDateinamePB: string; aOk: Boolean; aDB_ID, aUlfd, aID: Integer; aFehlerTyp: TFehlerType);
var
  mTextCheck: TStringlist;
  mParaTextCheck: TStringlist;
begin
  mTextCheck:= TStringlist.Create;
  mParaTextCheck:= TStringlist.Create;
  try
    if(aID > 0)
    then FehlerMemData.mtFehler.Edit()
    else FehlerMemData.mtFehler.Append();

    mParaTextCheck.Text := aFehlerText;
    mTextCheck.Text := FehlerMemData.mtFehlerFehlerText.AsString;

    if ((mTextCheck.Count > 0)
    and (Trim(mTextCheck[0]) <> '')
    and (mParaTextCheck.count > 0)
    and (Trim(mParaTextCheck[0]) <> ''))
    then mParaTextCheck.Insert(0,'');

    FehlerMemData.mtFehler['PI'] := aPI;
    FehlerMemData.mtFehler['PB'] := aPB;
    FehlerMemData.mtFehler['AnalyseNr'] := aAnalyseNr;
    FehlerMemData.mtFehler['AnalyseBez'] := aAnalyseBez;
    FehlerMemData.mtFehler['KundeNr'] := aKundeNr;
    FehlerMemData.mtFehler['KundeName'] := aKundeName;
    FehlerMemData.mtFehler['FehlerText'] := FehlerMemData.mtFehlerFehlerText.AsString + mParaTextCheck.Text;
    FehlerMemData.mtFehler['DateinameLangePB_PDF'] := aDateinamePB;
    FehlerMemData.mtFehler['Ok'] := Integer(aOk);
    FehlerMemData.mtFehler['DB_ID'] := aDB_ID;
    FehlerMemData.mtFehler['Ulfd'] := aUlfd;
    FehlerMemData.mtFehler['FehlerTyp'] := Integer(aFehlerTyp);
  //  TVersandCheckType
    FehlerMemData.mtFehler.Post;
  finally
    mParaTextCheck.Free;
    mTextCheck.Free;
  end;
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
