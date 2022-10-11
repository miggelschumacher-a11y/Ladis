unit uBuchung;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uProbenAnalyse;

type
  IBuchung = interface(IProbenAnalyse)
    function GetGegenKonto: Integer; stdcall;
    function GetKonto: Integer; stdcall;
    function GetParameterList: TStringlist; stdcall;
    function GetPosNr: Integer; stdcall;
    function GetBelegNr: Int64; stdcall;
    procedure SetGegenKonto(Value: Integer); stdcall;
    procedure SetKonto(Value: Integer); stdcall;
    procedure SetPosNr(Value: Integer); stdcall;
    procedure SetBelegNr(Value: Int64); stdcall;
    function GetLaNummer: Integer; stdcall;
    procedure SetLaNummer(Value: Integer); stdcall;
    function GetBuchText: string; stdcall;
    procedure SetBuchText(const Value: string); stdcall;
    function GetBruttoBetrag: Extended; stdcall;
    function GetNettoBetrag: Extended; stdcall;
    procedure SetBruttoBetrag(Value: Extended); stdcall;
    procedure SetNettoBetrag(Value: Extended); stdcall;
    function GetSteuerKz: Integer; stdcall;
    procedure SetSteuerKz(Value: Integer); stdcall;
    function GetBelegdatum: TDateTime; stdcall;
    function GetWaehrung: string; stdcall;
    procedure SetBelegdatum(Value: TDateTime); stdcall;
    procedure SetWaehrung(const Value: string); stdcall;
    function GetPaket: Integer; stdcall;
    procedure SetPaket(Value: Integer); stdcall;
    function GetAenderungsdatUnix: Int64; stdcall;
    procedure SetAenderungsdatUnix(Value: Int64); stdcall;
    function GetProbenbezeichnung: string; stdcall;
    procedure SetProbenbezeichnung(const Value: string); stdcall;
    function GetSubPos: Integer; stdcall;
    procedure SetSubPos(Value: Integer); stdcall;
    property ParameterList: TStringlist read GetParameterList;
    property GegenKonto: Integer read GetGegenKonto write SetGegenKonto;
    property Konto: Integer read GetKonto write SetKonto;
    property PosNr: Integer read GetPosNr write SetPosNr;
    property BelegNr: Int64 read GetBelegNr write SetBelegNr;
    property LaNummer: Integer read GetLaNummer write SetLaNummer;
    property BuchText: string read GetBuchText write SetBuchText;
    property BruttoBetrag: Extended read GetBruttoBetrag write SetBruttoBetrag;
    property NettoBetrag: Extended read GetNettoBetrag write SetNettoBetrag;
    property SteuerKz: Integer read GetSteuerKz write SetSteuerKz;
    property Belegdatum: TDateTime read GetBelegdatum write SetBelegdatum;
    property Waehrung: string read GetWaehrung write SetWaehrung;
    property Paket: Integer read GetPaket write SetPaket;
    property AenderungsdatUnix: Int64 read GetAenderungsdatUnix write SetAenderungsdatUnix;
    property Probenbezeichnung: string read GetProbenbezeichnung write SetProbenbezeichnung;
    property SubPos: Integer read GetSubPos write SetSubPos;
  end;

  TBuchung = class(TProbenAnalyse, IBuchung)
  private
    fParameterList: TStringlist;
    fGegenKonto: Integer;
    fKonto: Integer;
    fPosNr: Integer;
    fLaNummer: Integer;
    fBelegNr: Int64;
    fBuchText: string;
    fBruttobetrag: Extended;
    fNettobetrag: Extended;
    fSteuerKz: Integer;
    fWaehrung: string;
    fBelegdatum: TDateTime;
    fPaket: Integer;
    fAenderungsdatUnix: Int64;
    fProbenbezeichnung: string;
    fSubPos: Integer;
    function GetGegenKonto: Integer; stdcall;
    function GetKonto: Integer; stdcall;
    function GetParameterList: TStringlist; stdcall;
    function GetPosNr: Integer; stdcall;
    procedure SetGegenKonto(Value: Integer); stdcall;
    procedure SetKonto(Value: Integer); stdcall;
    procedure SetParameterList(Value: TStringlist); stdcall;
    procedure SetPosNr(Value: Integer); stdcall;
    function GetLaNummer: Integer; stdcall;
    procedure SetLaNummer(Value: Integer); stdcall;
    function GetBuchText: string; stdcall;
    procedure SetBuchText(const Value: string); stdcall;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    function GetBelegNr: Int64; stdcall;
    procedure SetBelegNr(Value: Int64); stdcall;
    function GetBruttobetrag: Extended; stdcall;
    function GetNettobetrag: Extended; stdcall;
    procedure SetBruttobetrag(Value: Extended); stdcall;
    procedure SetNettobetrag(Value: Extended); stdcall;
    function GetSteuerKz: Integer; stdcall;
    procedure SetSteuerKz(Value: Integer); stdcall;
    function GetBelegdatum: TDateTime; stdcall;
    function GetWaehrung: string; stdcall;
    procedure SetBelegdatum(Value: TDateTime); stdcall;
    procedure SetWaehrung(const Value: string); stdcall;
    function GetPaket: Integer; stdcall;
    procedure SetPaket(Value: Integer); stdcall;
    function GetAenderungsdatUnix: Int64; stdcall;
    procedure SetAenderungsdatUnix(Value: Int64); stdcall;
    function GetProbenbezeichnung: string; stdcall;
    procedure SetProbenbezeichnung(const Value: string); stdcall;
    function GetSubPos: Integer; stdcall;
    procedure SetSubPos(Value: Integer); stdcall;
    property ParameterList: TStringlist read GetParameterList;
    property GegenKonto: Integer read GetGegenKonto write SetGegenKonto;
    property Konto: Integer read GetKonto write SetKonto;
    property PosNr: Integer read GetPosNr write SetPosNr;
    property BelegNr: Int64 read GetBelegNr write SetBelegNr;
    property LaNummer: Integer read GetLaNummer write SetLaNummer;
    property BuchText: string read GetBuchText write SetBuchText;
    property Bruttobetrag: Extended read GetBruttobetrag write SetBruttobetrag;
    property Nettobetrag: Extended read GetNettobetrag write SetNettobetrag;
    property SteuerKz: Integer read GetSteuerKz write SetSteuerKz;
    property Belegdatum: TDateTime read GetBelegdatum write SetBelegdatum;
    property Waehrung: string read GetWaehrung write SetWaehrung;
    property Paket: Integer read GetPaket write SetPaket;
    property AenderungsdatUnix: Int64 read GetAenderungsdatUnix write SetAenderungsdatUnix;
    property Probenbezeichnung: string read GetProbenbezeichnung write SetProbenbezeichnung;
    property SubPos: Integer read GetSubPos write SetSubPos;
  end;

  TBuchListe = class(TProbenAnalysenListe)
    type
      TSortBelegNr = class(TComparer<TBuchung>)
        function Compare(const aBuchung1, aBuchung2: TBuchung): Integer; override;
      end;

  end;


implementation

{
***************************************************************************************************************************************************************************************************************************************************** TBuchung *****************************************************************************************************************************************************************************************************************************************************
}
constructor TBuchung.Create;
begin
  inherited Create;
  fParameterList := TStringList.Create();
end;

destructor TBuchung.Destroy;
begin
  FreeAndNil(fParameterList);
  inherited Destroy;
end;

function TBuchung.GetAenderungsdatUnix: Int64;
begin
  result := fAenderungsdatUnix;
end;

function TBuchung.GetBelegdatum: TDateTime;
begin
  result := fBelegdatum;
end;

function TBuchung.GetBelegNr: Int64;
begin
  result := fBelegNr;
end;

function TBuchung.GetBruttobetrag: Extended;
begin
  result := fBruttobetrag;
end;

function TBuchung.GetBuchText: string;
begin
  result := fBuchText;
end;

function TBuchung.GetGegenKonto: Integer;
begin
  result := fGegenKonto;
end;

function TBuchung.GetKonto: Integer;
begin
  result := fKonto;
end;

function TBuchung.GetLaNummer: Integer;
begin
  result := fLaNummer;
end;

function TBuchung.GetNettobetrag: Extended;
begin
  result := fNettobetrag;
end;

function TBuchung.GetPaket: Integer;
begin
  result := fPaket;
end;

function TBuchung.GetParameterList: TStringlist;
begin
  result := fParameterList;
end;

function TBuchung.GetPosNr: Integer;
begin
  result := fPosNr;
end;

function TBuchung.GetProbenbezeichnung: string;
begin
  result :=  fProbenbezeichnung;
end;

function TBuchung.GetSteuerKz: Integer;
begin
  result := fSteuerKz;
end;

function TBuchung.GetSubPos: Integer;
begin
  result := fSubPos;
end;

function TBuchung.GetWaehrung: string;
begin
  result := fWaehrung;
end;

procedure TBuchung.SetAenderungsdatUnix(Value: Int64);
begin
  fAenderungsdatUnix := Value;
end;

procedure TBuchung.SetBelegdatum(Value: TDateTime);
begin
  fBelegDatum := Value;
end;

procedure TBuchung.SetBelegNr(Value: Int64);
begin
  fBelegNr := Value;
end;

procedure TBuchung.SetBruttobetrag(Value: Extended);
begin
  fBruttobetrag := Value;
end;

procedure TBuchung.SetBuchText(const Value: string);
begin
  fBuchText := Value;
end;

procedure TBuchung.SetGegenKonto(Value: Integer);
begin
  fGegenKonto := Value;
end;

procedure TBuchung.SetKonto(Value: Integer);
begin
  fKonto := Value;
end;

procedure TBuchung.SetLaNummer(Value: Integer);
begin
  fLaNummer := Value;
end;

procedure TBuchung.SetNettobetrag(Value: Extended);
begin
  fNettobetrag := Value;
end;

procedure TBuchung.SetPaket(Value: Integer);
begin
  fPaket := Value;
end;

procedure TBuchung.SetParameterList(Value: TStringlist);
begin
  fParameterList := value;
end;

procedure TBuchung.SetPosNr(Value: Integer);
begin
  fPosNr := Value;
end;

procedure TBuchung.SetProbenbezeichnung(const Value: string);
begin
  fProbenbezeichnung := Value;
end;

procedure TBuchung.SetSteuerKz(Value: Integer);
begin
  fSteuerKz := Value;
end;

procedure TBuchung.SetSubPos(Value: Integer);
begin
  fSubPos := Value;
end;

procedure TBuchung.SetWaehrung(const Value: string);
begin
  fWaehrung := Value;
end;

{
********************************************************************************************************************************************************************************************************************************************* TBuchListe.TSortBelegNr **********************************************************************************************************************************************************************************************************************************************
}
function TBuchListe.TSortBelegNr.Compare(const aBuchung1, aBuchung2: TBuchung): Integer;
begin
  result := aBuchung1.BelegNr - aBuchung2.BelegNr;
  if(result = 0)
  then result := aBuchung1.PosNr - aBuchung2.PosNr;
end;



{ TBuchListe.TSortRechnungNr }

end.
