unit dWorkInProgress;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Data.FmtBCD, uPruefsatz;


type
  TPA_Status = ( pasNochOffenNichtFertig,
                 pasFertigOffen,
                 pasFertigZu,
                 pasAbgerechnet,
                 pasOffen
               );

  TWorkInProgressData = class(TDataModule)
    Conn: TADOConnection;
    qrWIP: TADOQuery;
    IU_WIP: TADOStoredProc;
    D_WIP: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
  public
    function IU_WorkInProgress(aID: Integer; const aPI, aPB: string; aPA: Integer; aPA_Datum: TDateTime; aKundeNr: Integer; const aKundeName: string; aAnalyseNr: Integer; const aAnalyseName: string; aVK_Preis, aRabatt, aEndPreis: TBCD; const aKonto: string; aPB_Status: TPruefStatus; aPA_Status: TPA_Status; aKostenstelle1, aKostenstelle2, aKostenstelle3, aKostenstelle4, aKostenstelle5: Integer; aKostBetrag1, aKostBetrag2, aKostBetrag3, aKostBetrag4, aKostBetrag5: TBCD; aFaktuDatum: TDateTime; const aPaket: string; aUlfd: Integer): Integer;
    procedure D_WorkInProgess(aID: Integer); overload;
    procedure D_WorkInProgess(const aPI: string; aUlfd: Integer); overload;
  end;


implementation

uses
  Funktion, uException, uConvertDatum;

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWorkInProgressData **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TWorkInProgressData.DataModuleCreate(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TWorkInProgressData.D_WorkInProgess(aID: Integer);
begin
  try
    D_WIP.Parameters.Refresh;
    D_WIP.Parameters.ParamByName('@ID').Value := aID;
    D_WIP.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('D_WorkInProgress -> ID'+#13#10+E.Message);
  end;
end;

procedure TWorkInProgressData.D_WorkInProgess(const aPI: string; aUlfd: Integer);
begin
  try
    D_WIP.Parameters.Refresh;
    D_WIP.Parameters.ParamByName('@PI').Value := aPI;
    D_WIP.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    D_WIP.ExecProc;
  except
    on E: Exception
    do raise ELadisException.Create('D_WorkInProgress -> PI + Ulfd'+#13#10+E.Message);
  end;
end;

function TWorkInProgressData.IU_WorkInProgress(aID: Integer; const aPI, aPB: string; aPA: Integer; aPA_Datum: TDateTime; aKundeNr: Integer; const aKundeName: string; aAnalyseNr: Integer; const aAnalyseName: string; aVK_Preis, aRabatt, aEndPreis: TBCD; const aKonto: string; aPB_Status: TPruefStatus; aPA_Status: TPA_Status; aKostenstelle1, aKostenstelle2, aKostenstelle3, aKostenstelle4, aKostenstelle5: Integer; aKostBetrag1, aKostBetrag2, aKostBetrag3, aKostBetrag4, aKostBetrag5: TBCD; aFaktuDatum: TDateTime; const aPaket: string; aUlfd: Integer): Integer;
begin
  try
    IU_WIP.Parameters.Refresh;
    IU_WIP.Parameters.ParamByName('@ID').Value := aID;
    IU_WIP.Parameters.ParamByName('@PI').Value := aPI;
    IU_WIP.Parameters.ParamByName('@PB').Value := aPB;
    IU_WIP.Parameters.ParamByName('@PA').Value := aPA;

    if (DateToStr(aPA_Datum) <> '30.12.1899')
    then IU_WIP.Parameters.ParamByName('@PA_Datum').Value := aPA_Datum;

    if (DateToStr(aFaktuDatum) <> '30.12.1899')
    then IU_WIP.Parameters.ParamByName('@FaktuDatum').Value := aFaktuDatum;

    IU_WIP.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
    IU_WIP.Parameters.ParamByName('@KundeName').Value := aKundeName;
    IU_WIP.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    IU_WIP.Parameters.ParamByName('@AnalyseName').Value := aAnalyseName;
    IU_WIP.Parameters.ParamByName('@VK_Preis').Value := BcdToDouble(aVK_Preis);
    IU_WIP.Parameters.ParamByName('@Rabatt').Value := BcdToDouble(aRabatt);
    IU_WIP.Parameters.ParamByName('@Endpreis').Value := BcdToDouble(aEndPreis);
    IU_WIP.Parameters.ParamByName('@Konto').Value := aKonto;
    IU_WIP.Parameters.ParamByName('@PB_Status').Value := aPB_Status;
    IU_WIP.Parameters.ParamByName('@PA_Status').Value := aPA_Status;
    IU_WIP.Parameters.ParamByName('@KoSt1').Value := aKostenstelle1;
    IU_WIP.Parameters.ParamByName('@KoSt2').Value := aKostenstelle2;
    IU_WIP.Parameters.ParamByName('@KoSt3').Value := aKostenstelle3;
    IU_WIP.Parameters.ParamByName('@KoSt4').Value := aKostenstelle4;
    IU_WIP.Parameters.ParamByName('@KoSt5').Value := aKostenstelle5;
    IU_WIP.Parameters.ParamByName('@KoSt1Betrag').Value := BcdToDouble(aKostBetrag1);
    IU_WIP.Parameters.ParamByName('@KoSt2Betrag').Value := BcdToDouble(aKostBetrag2);
    IU_WIP.Parameters.ParamByName('@KoSt3Betrag').Value := BcdToDouble(aKostBetrag3);
    IU_WIP.Parameters.ParamByName('@KoSt4Betrag').Value := BcdToDouble(aKostBetrag4);
    IU_WIP.Parameters.ParamByName('@KoSt5Betrag').Value := BcdToDouble(aKostBetrag5);
    IU_WIP.Parameters.ParamByName('@Paket').Value := aPaket;
    IU_WIP.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    IU_WIP.ExecProc;
    result := IU_WIP.Parameters.ParamByName('@ReturnID').Value;
  except
    on E: Exception
    do raise ELadisException.Create('IU_WorkInProgress'+#13#10+E.Message);
  end;
end;

end.








