unit uProbenAnalysePA;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbenAnalyse, Typen;

type
  TProbenAnalyseStatusPA = ( papUnbestimmt, papExists, papNotActive, papDeleted );

  IProbenAnalysePA = interface(IBasisProbenAnalyse)
    function GetSafePAPIAnalyse_ID: Integer; stdcall;
    function GetSafePA_ID: Integer; stdcall;
    procedure SetSafePAPIAnalyse_ID(Value: Integer); stdcall;
    procedure SetSafePA_ID(Value: Integer); stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetRechnungNr: Integer; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetRechnungNr(Value: Integer); stdcall;
    function GetAltPA: Integer; stdcall;
    procedure SetAltPA(Value: Integer); stdcall;
    function GetAltKundeNr: Integer; stdcall;
    function GetPruefeDaten: Boolean; stdcall;
    procedure SetAltKundeNr(Value: Integer); stdcall;
    procedure SetPruefeDaten(Value: Boolean); stdcall;
    function GetProbenAnalyseStatusPA: TProbenAnalyseStatusPA; stdcall;
    procedure SetProbenAnalyseStatusPA(Value: TProbenAnalyseStatusPA); stdcall;
    property SafePAPIAnalyse_ID: Integer read GetSafePAPIAnalyse_ID write SetSafePAPIAnalyse_ID;
    property SafePA_ID: Integer read GetSafePA_ID write SetSafePA_ID;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property RechnungNr: Integer read GetRechnungNr write SetRechnungNr;
    property AltPA: Integer read GetAltPA write SetAltPA;
    property AltKundeNr: Integer read GetAltKundeNr write SetAltKundeNr;
    property PruefeDaten: Boolean read GetPruefeDaten write SetPruefeDaten;
    property ProbenAnalyseStatusPA: TProbenAnalyseStatusPA read GetProbenAnalyseStatusPA write SetProbenAnalyseStatusPA;
  end;

  TProbenAnalysePA = class(TProbenAnalyse, IProbenAnalysePA)
  private
    fSafePAPIAnalyse_ID: Integer;
    fSafePA_ID: Integer;
    fPIPABemerkung: string;
    fRechnungNr: Integer;
    fAltPA: Integer;
    fAltKundeNr: Integer;
    fPruefeDaten: Boolean;
    fProbenAnalyseStatusPA: TProbenAnalyseStatusPA;
    function GetSafePAPIAnalyse_ID: Integer; stdcall;
    function GetSafePA_ID: Integer; stdcall;
    procedure SetSafePAPIAnalyse_ID(Value: Integer); stdcall;
    procedure SetSafePA_ID(Value: Integer); stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetRechnungNr: Integer; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetRechnungNr(Value: Integer); stdcall;
    function GetAltPA: Integer; stdcall;
    procedure SetAltPA(Value: Integer); stdcall;
    function GetAltKundeNr: Integer; stdcall;
    function GetPruefeDaten: Boolean; stdcall;
    procedure SetAltKundeNr(Value: Integer); stdcall;
    procedure SetPruefeDaten(Value: Boolean); stdcall;
    function GetProbenAnalyseStatusPA: TProbenAnalyseStatusPA; stdcall;
    procedure SetProbenAnalyseStatusPA(Value: TProbenAnalyseStatusPA); stdcall;
  public
    constructor Create(aPaNr: Integer; aPI: int64; aUlfd, aAnalyseNr, aKundeNr: Integer);
    function Copy: TProbenAnalysePA;
    property SafePAPIAnalyse_ID: Integer read GetSafePAPIAnalyse_ID write SetSafePAPIAnalyse_ID;
    property SafePA_ID: Integer read GetSafePA_ID write SetSafePA_ID;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property RechnungNr: Integer read GetRechnungNr write SetRechnungNr;
    property AltPA: Integer read GetAltPA write SetAltPA;
    property AltKundeNr: Integer read GetAltKundeNr write SetAltKundeNr;
    property PruefeDaten: Boolean read GetPruefeDaten write SetPruefeDaten;
    property ProbenAnalyseStatusPA: TProbenAnalyseStatusPA read GetProbenAnalyseStatusPA write SetProbenAnalyseStatusPA;
  end;

  TProbenAnalysePA_Liste = class(TProbenAnalysenListe)
  public
    procedure AddPA_ProbenAnalyse(const aPI: string; aULfd: Integer; aKunde: KundenType; aPA, aAnalyseNr: Integer; const aBemerkung: string);
  end;

implementation

{
************************************************************************************************************************************************************************************************************************************************* TProbenAnalysePA *************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalysePA.Create(aPaNr: Integer; aPI: int64; aUlfd, aAnalyseNr, aKundeNr: Integer);
begin
  inherited Create( 0, // PB,
                    '', // aPbVersion
                    aPI,
                    IntToStr(aAnalyseNr),
                    '', // aAnalyseName
                    aKundeNr,
                    '', // aKundeName
                    0, //  ADataRowID,
                    aULfd,
                    aPaNr,
                    false, //Genehmigt,
                    '' // Portal-Notizen
                    );
  AltPA := aPaNr;
end;

function TProbenAnalysePA.Copy: TProbenAnalysePA;
begin
  result := TProbenAnalysePA(inherited Copy);
  result.SafePAPIAnalyse_ID := SafePAPIAnalyse_ID;
  result.SafePA_ID := SafePA_ID;
  result.PIPABemerkung := PIPABemerkung;
  result.RechnungNr := RechnungNr;
  result.AltPA := AltPA;
end;

function TProbenAnalysePA.GetAltKundeNr: Integer;
begin
  result := fAltKundeNr;
end;

function TProbenAnalysePA.GetAltPA: Integer;
begin
  result := fAltPA;
end;

function TProbenAnalysePA.GetPIPABemerkung: string;
begin
  result := fPIPABemerkung;
end;

function TProbenAnalysePA.GetProbenAnalyseStatusPA: TProbenAnalyseStatusPA;
begin
  result := fProbenAnalyseStatusPA ;
end;

function TProbenAnalysePA.GetPruefeDaten: Boolean;
begin
  result := fPruefeDaten;
end;

function TProbenAnalysePA.GetRechnungNr: Integer;
begin
  result := fRechnungNr;
end;

function TProbenAnalysePA.GetSafePAPIAnalyse_ID: Integer;
begin
  result := fSafePAPIAnalyse_ID;
end;

function TProbenAnalysePA.GetSafePA_ID: Integer;
begin
  result := fSafePA_ID;
end;

procedure TProbenAnalysePA.SetAltKundeNr(Value: Integer);
begin
  fAltKundeNr := Value;
end;

procedure TProbenAnalysePA.SetAltPA(Value: Integer);
begin
  fAltPA := Value;
end;

procedure TProbenAnalysePA.SetPIPABemerkung(const Value: string);
begin
  fPIPABemerkung := Value;
end;

procedure TProbenAnalysePA.SetProbenAnalyseStatusPA(Value: TProbenAnalyseStatusPA);
begin
  fProbenAnalyseStatusPA := Value;
end;

procedure TProbenAnalysePA.SetPruefeDaten(Value: Boolean);
begin
  fPruefeDaten := Value;
end;

procedure TProbenAnalysePA.SetRechnungNr(Value: Integer);
begin
  fRechnungNr := Value;
end;

procedure TProbenAnalysePA.SetSafePAPIAnalyse_ID(Value: Integer);
begin
  fSafePAPIAnalyse_ID := Value;
end;

procedure TProbenAnalysePA.SetSafePA_ID(Value: Integer);
begin
  fSafePA_ID := Value;
end;



{ TProbenAnalysePA_Liste }

{
********************************************************************************************************************************************************************************************************************************************** TProbenAnalysePA_Liste **********************************************************************************************************************************************************************************************************************************************
}
procedure TProbenAnalysePA_Liste.AddPA_ProbenAnalyse(const aPI: string; aULfd: Integer; aKunde: KundenType; aPA, aAnalyseNr: Integer; const aBemerkung: string);
var
  mPI64: Int64;
  mSuchliste: TProbenAnalysePA_Liste;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
  I, mIndex: Integer;
begin
  TryStrToInt64(aPI,mPI64);

  mSuchListe := TProbenAnalysePA_Liste.Create();
  try
    if FindAnalysePI_Ulfd(mPI64,aUlfd,mSuchListe)
    then begin
      for I := 0 to mSuchliste.Count - 1
      do begin
        mIndex := IndexOf(mSuchliste[i]);
        if(mIndex > -1)
        then begin
          mProbenAnalysePA_Ptr := TProbenAnalysePA(Items[mIndex]);
          mProbenAnalysePA_Ptr.PA := aPA;
        end;//if
      end;//for
    end
    else mIndex := Add(TProbenAnalysePA.Create(aPA,
                                               mPI64,
                                               aULfd,
                                               aAnalyseNr,
                                               aKunde.Nummer
                                               ));

    TProbenAnalysePA(Items[mIndex]).PA_Bemerkung := aBemerkung;
  finally
    mSuchListe.Free;
  end;
end;

end.
