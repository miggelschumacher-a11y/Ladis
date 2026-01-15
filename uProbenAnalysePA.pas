unit uProbenAnalysePA;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uProbenAnalyse, Typen, uBasisList;

type
  IProbenAnalysePA = interface(IBasisProbenAnalyse)
    function GetSafePAPIAnalyse_ID: Integer; stdcall;
    function GetSafePA_ID: Integer; stdcall;
    procedure SetSafePAPIAnalyse_ID(Value: Integer); stdcall;
    procedure SetSafePA_ID(Value: Integer); stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetRechnungNr: Integer; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetRechnungNr(Value: Integer); stdcall;
    property SafePAPIAnalyse_ID: Integer read GetSafePAPIAnalyse_ID write SetSafePAPIAnalyse_ID;
    property SafePA_ID: Integer read GetSafePA_ID write SetSafePA_ID;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property RechnungNr: Integer read GetRechnungNr write SetRechnungNr;
  end;

  TProbenAnalysePA = class(TProbenAnalyse, IProbenAnalysePA)
  private
    fSafePAPIAnalyse_ID: Integer;
    fSafePA_ID: Integer;
    fPIPABemerkung: string;
    fRechnungNr: Integer;
    function GetSafePAPIAnalyse_ID: Integer; stdcall;
    function GetSafePA_ID: Integer; stdcall;
    procedure SetSafePAPIAnalyse_ID(Value: Integer); stdcall;
    procedure SetSafePA_ID(Value: Integer); stdcall;
    function GetPIPABemerkung: string; stdcall;
    function GetRechnungNr: Integer; stdcall;
    procedure SetPIPABemerkung(const Value: string); stdcall;
    procedure SetRechnungNr(Value: Integer); stdcall;
  public
    constructor Create(aPaNr: Integer; aPI: int64; aUlfd, aAnalyseNr, aKundeNr: Integer);
    function Copy: TProbenAnalysePA;
    property SafePAPIAnalyse_ID: Integer read GetSafePAPIAnalyse_ID write SetSafePAPIAnalyse_ID;
    property SafePA_ID: Integer read GetSafePA_ID write SetSafePA_ID;
    property PIPABemerkung: string read GetPIPABemerkung write SetPIPABemerkung;
    property RechnungNr: Integer read GetRechnungNr write SetRechnungNr;
  end;

  TProbenAnalysePA_Liste = class(TProbenAnalysenListe)
  public
    procedure AddPA_ProbenAnalyse(const aPI: string; aULfd: Integer; aKunde: KundenType; aPA, aAnalyseNr: Integer; const aBemerkung: string);
  end;

  TProbenAnalysePA_ThreadData = class(TObject)
  private
    fProbenAnalysePA_Liste: TProbenAnalysePA_Liste;
    fPruefAuftragDruckPI: string;
    fMessageWin: THandle;
  public
    constructor Create;
    destructor Destroy; override;
    property ProbenAnalysePA_Liste: TProbenAnalysePA_Liste read fProbenAnalysePA_Liste write fProbenAnalysePA_Liste;
    {{
    Die PI, aus dem der Druck des Prüfauftrages angestossen wurde.
    }
    property PruefAuftragDruckPI: string read fPruefAuftragDruckPI write fPruefAuftragDruckPI;
    property MessageWin: THandle read fMessageWin write fMessageWin;
  end;

  TProbenAnalysePA_ThreadDataList = class(TBasisList<TProbenAnalysePA_ThreadData>)
  end;

implementation

uses Calls, uPruefsatz, uProbe, uException;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysePA ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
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
                    '', // Portal-Notizen
                    0 // Termindatum
                    );
end;

function TProbenAnalysePA.Copy: TProbenAnalysePA;
begin
  result := TProbenAnalysePA(inherited Copy);
  result.SafePAPIAnalyse_ID := SafePAPIAnalyse_ID;
  result.SafePA_ID := SafePA_ID;
  result.PIPABemerkung := PIPABemerkung;
  result.RechnungNr := RechnungNr;
end;

function TProbenAnalysePA.GetPIPABemerkung: string;
begin
  result := fPIPABemerkung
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

procedure TProbenAnalysePA.SetPIPABemerkung(const Value: string);
begin
  fPIPABemerkung := Value;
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
******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysePA_Liste ********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TProbenAnalysePA_Liste.AddPA_ProbenAnalyse(const aPI: string; aULfd: Integer; aKunde: KundenType; aPA, aAnalyseNr: Integer; const aBemerkung: string);
var
  mPI64: Int64;
  mSuchliste: TProbenAnalysePA_Liste;
  mProbenAnalysePA_Ptr: TProbenAnalysePA;
  I, mIndex: Integer;
  mPruef: TPruefsatz;
begin
  TryStrToInt64(aPI,mPI64);
  mPruef := TPruefsatz.CreateSimple;
  mSuchListe := TProbenAnalysePA_Liste.Create();
  try
    if not mPruef.LoadPruefsatz(GetPruefKey(TProbe.StaticExtractPiDat(aPI),
                                TProbe.StaticExtractPiDat(aPI),
                                aUlfd))
    then ELadisException.CreateFmt('TProbenAnalysePA_Liste.AddPA_ProbenAnalyse -> PI %s -> Prüfsatz (ulfd %d) konnte nicht geladen werden!',[aPI,aUlfd]);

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

    mProbenAnalysePA_Ptr := TProbenAnalysePA(Items[mIndex]);
    mProbenAnalysePA_Ptr.PIPABemerkung := aBemerkung;
    mProbenAnalysePA_Ptr.FixListe.Clear;

    for I := 1 to Length(mPruef.LadisPruefsatz.Messwert) do
    begin
      if (mPruef.LadisPruefsatz.Messwert[i].FixListItem > 0)
      then begin
        mProbenAnalysePA_Ptr.FixListe.Add('');
      end;//if
    end;
  finally
    mPruef.Free;
    mSuchListe.Free;
  end;
end;

{
***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProbenAnalysePA_ThreadData ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalysePA_ThreadData.Create;
begin
  fProbenAnalysePA_Liste := TProbenAnalysePA_Liste.Create();
end;

destructor TProbenAnalysePA_ThreadData.Destroy;
begin
  FreeAndNil(fProbenAnalysePA_Liste);
end;

end.
