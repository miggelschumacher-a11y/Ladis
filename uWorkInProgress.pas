unit uWorkInProgress;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uProbenAnalysePA,
  uKostenstelle, uPaket, uPruefsatz,Data.FmtBCD, uBasisList;

type
  TPA_Status = ( pasNochOffenNichtFertig,
                 pasFertigOffen,
                 pasFertigZu,
                 pasAbgerechnet,
                 pasOffen
               );

  TWIP_Paket = class(TObject)
  private
    fLfdNr: Integer;
    fNummer: Integer;
    fPB_Nr: string;
  public
    property LfdNr: Integer read fLfdNr write fLfdNr;
    property Nummer: Integer read fNummer write fNummer;
    property PB_Nr: string read fPB_Nr write fPB_Nr;
  end;

  TWIP_PaketListe = class(TBasisList<TWIP_Paket>)
  end;

  TWorkInProgress = class(TProbenAnalysePA)
  private
    fEndpreis: TBCD;
    fFaktuDatum: TDateTime;
    fKostenstellenList: TKostenstellenList;
    fRabatt: TBCD;
    fVK_Preis: TBCD;
    fPA_Status: TPA_Status;
    fPB_Status: TPruefStatus;
    fKonto: string;
    fWIP_PaketListe: TWIP_PaketListe;
  public
    constructor Create;
    destructor Destroy; override;
    property Endpreis: TBCD read fEndpreis write fEndpreis;
    property FaktuDatum: TDateTime read fFaktuDatum write fFaktuDatum;
    property KostenstellenList: TKostenstellenList read fKostenstellenList;
    property Rabatt: TBCD read fRabatt write fRabatt;
    property VK_Preis: TBCD read fVK_Preis write fVK_Preis;
    property PA_Status: TPA_Status read fPA_Status write fPA_Status;
    property PB_Status: TPruefStatus read fPB_Status write fPB_Status;
    property Konto: string read fKonto write fKonto;
    property WIP_PaketListe: TWIP_PaketListe read fWIP_PaketListe write fWIP_PaketListe;
  end;

  TWorkInProgressList = class(TProbenAnalysePA_Liste)
  end;


implementation

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TWorkInProgress ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWorkInProgress.Create;
begin
  inherited Create(0, // aPaNr,
                   0, // aPI,
                   0, // aUlfd,
                   0, // aAnalyseNr,
                   0 // aKundeNr
                   );
  fKostenstellenList := TKostenstellenList.Create();
  fWIP_PaketListe := TWIP_PaketListe.Create();
end;

destructor TWorkInProgress.Destroy;
begin
  FreeAndNil(fWIP_PaketListe);
  FreeAndNil(fKostenstellenList);
  inherited Destroy;
end;



end.
