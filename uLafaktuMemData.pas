unit uLafaktuMemData;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient, uLafaktu;

type
  TLafaktuMemData = class(TDataModule)
    memFaktuPos: TClientDataSet;
    memFaktuKopf: TClientDataSet;
    memFaktuPosClientID: TAutoIncField;
    memFaktuPosDB_ID: TIntegerField;
    memFaktuPosLaNummer: TIntegerField;
    memFaktuPosBezeichnung: TStringField;
    memFaktuPosMenge: TFloatField;
    memFaktuPosEinzelpreis: TFloatField;
    memFaktuPosGesamtNetto: TLargeintField;
    memFaktuPosRabattPreis: TLargeintField;
    memFaktuPosCalcRabattPreis: TFloatField;
    memFaktuPosCalcGesamtNetto: TFloatField;
    memFaktuPosMwstKz: TSmallintField;
    memFaktuPosGesamtBrutto: TLargeintField;
    memFaktuPosCalcGesamtBrutto: TFloatField;
    memFaktuPosEinheit: TStringField;
    memFaktuPosBemerkungsKz: TIntegerField;
    memFaktuPosPaketFlag: TSmallintField;
    memFaktuPosStrukturKey: TStringField;
    memFaktuPosEinzelUSD: TFloatField;
    memFaktuPosGesamtUSD: TLargeintField;
    memFaktuPosCalcGesamtUSD: TFloatField;
    memFaktuPosRabattPrz: TFloatField;
    memFaktuPosBold: TSmallintField;
    memFaktuPosStatusTest: TSmallintField;
    memFaktuKopfClientID: TAutoIncField;
    memFaktuKopfDB_ID: TIntegerField;
    memFaktuKopfNummer: TIntegerField;
    memFaktuKopfRechGut: TStringField;
    memFaktuKopfKuerzel: TStringField;
    memFaktuKopfAenderungsDatum: TDateTimeField;
    memFaktuKopfKuNummer: TIntegerField;
    memFaktuKopfKuName1: TStringField;
    memFaktuKopfKuName2: TStringField;
    memFaktuKopfKuStrasse: TStringField;
    memFaktuKopfKuOrt: TStringField;
    memFaktuKopfKuTelefon: TStringField;
    memFaktuKopfLiNummer: TIntegerField;
    memFaktuKopfLiName1: TStringField;
    memFaktuKopfLiName2: TStringField;
    memFaktuKopfLiStrasse: TStringField;
    memFaktuKopfLiBemerkung: TBlobField;
    memFaktuKopfKuLand: TStringField;
    memFaktuKopfPreisTabelle: TIntegerField;
    memFaktuKopfBestellDatum: TDateTimeField;
    memFaktuKopfCalcBestellDatum: TIntegerField;
    memFaktuKopfBestellName: TStringField;
    memFaktuKopfBestellZeichen: TStringField;
    memFaktuKopfUnserZeichen: TStringField;
    memFaktuKopfTermin: TDateTimeField;
    memFaktuKopfCalcTermin: TStringField;
    memFaktuKopfFusstext: TBlobField;
    memFaktuKopfRechnungFlag: TIntegerField;
    memFaktuKopfRechDatum: TDateTimeField;
    memFaktuKopfCalcRechDat: TIntegerField;
    memFaktuKopfRechungNummer: TStringField;
    memFaktuKopfRechnungNetto0: TFloatField;
    memFaktuKopfRechnungNetto1: TFloatField;
    memFaktuKopfRechnungNetto2: TFloatField;
    memFaktuKopfRechnungNetto3: TFloatField;
    memFaktuKopfCalcRechnungNetto0: TIntegerField;
    memFaktuKopfCalcRechnungNetto1: TIntegerField;
    memFaktuKopfCalcRechnungNetto2: TIntegerField;
    memFaktuKopfCalcRechnungNetto3: TIntegerField;
    memFaktuKopfRechnungMwst0: TFloatField;
    memFaktuKopfCalcRechnungMwst0: TIntegerField;
    memFaktuKopfRechnungMwst1: TFloatField;
    memFaktuKopfCalcRechnungMwst1: TIntegerField;
    memFaktuKopfRechnungMwst2: TFloatField;
    memFaktuKopfCalcRechnungMwst2: TIntegerField;
    memFaktuKopfCalcRechnungBrutto: TIntegerField;
    memFaktuKopfRechnungBrutto0: TFloatField;
    memFaktuKopfRechnungBrutto1: TFloatField;
    memFaktuKopfRechnungBrutto2: TFloatField;
    memFaktuKopfCalcRechnungBrutto0: TIntegerField;
    memFaktuKopfCalcRechnungBrutto1: TIntegerField;
    memFaktuKopfCalcRechnungBrutto2: TIntegerField;
    memFaktuKopfRechnungMwstSatz0: TFloatField;
    memFaktuKopfRechnungMwstSatz1: TFloatField;
    memFaktuKopfRechnungMwstSatz2: TFloatField;
    memFaktuKopfEndbetrag: TFloatField;
    memFaktuKopfCalcEndbetrag: TIntegerField;
    memFaktuKopfSkontoTage: TSmallintField;
    memFaktuKopfSkontoProzent: TFloatField;
    memFaktuKopfNettoTage: TSmallintField;
    memFaktuKopfSkontoAbzug: TFloatField;
    memFaktuKopfCalcSkontoAbzug: TIntegerField;
    memFaktuKopfNettoZiel: TDateTimeField;
    memFaktuKopfCalcNettoZiel: TIntegerField;
    memFaktuKopfSkontoZiel: TDateTimeField;
    memFaktuKopfCalcSkontoZiel: TIntegerField;
    memFaktuKopfErledigt: TSmallintField;
    memFaktuKopfFibuFertig: TSmallintField;
    memFaktuKopfKuName3: TStringField;
    memFaktuKopfSprache: TSmallintField;
    memFaktuKopfMwstKz: TSmallintField;
    memFaktuKopfPaList0: TIntegerField;
    memFaktuKopfPaList1: TIntegerField;
    memFaktuKopfPaList2: TIntegerField;
    memFaktuKopfPaList3: TIntegerField;
    memFaktuKopfPaList4: TIntegerField;
    memFaktuKopfPaList5: TIntegerField;
    memFaktuKopfPaList6: TIntegerField;
    memFaktuKopfPaList7: TIntegerField;
    memFaktuKopfPaList8: TIntegerField;
    memFaktuKopfPaList9: TIntegerField;
    memFaktuKopfPaList10: TIntegerField;
    memFaktuKopfPaList11: TIntegerField;
    memFaktuKopfPaList12: TIntegerField;
    memFaktuKopfPaList13: TIntegerField;
    memFaktuKopfPaList14: TIntegerField;
    memFaktuKopfPaList15: TIntegerField;
    memFaktuKopfPaList16: TIntegerField;
    memFaktuKopfPaList17: TIntegerField;
    memFaktuKopfPaList18: TIntegerField;
    memFaktuKopfPaList19: TIntegerField;
    memFaktuKopfUmstId: TStringField;
    memFaktuKopfAltRgKopf: TSmallintField;
    memFaktuKopfLeistVonDatum: TDateTimeField;
    memFaktuKopfCalcLeistVonDatum: TIntegerField;
    memFaktuKopfLeistBisDat: TDateTimeField;
    memFaktuKopfCalcLeistBisDat: TIntegerField;
    memFaktuKopfUsdEurKurs: TFloatField;
    memFaktuKopfUsdEndbetrag: TFloatField;
    memFaktuKopfCalcUsdEndbetrag: TIntegerField;
    memFaktuKopfSammelKz: TSmallintField;
    memFaktuKopfSammelRgNr: TIntegerField;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

procedure TLafaktuMemData.DataModuleCreate(Sender: TObject);
begin
  if not memFaktuKopf.Active
  then memFaktuKopf.CreateDataSet;

  if not memFaktuPos.Active
  then memFaktuPos.CreateDataSet;
end;

end.

