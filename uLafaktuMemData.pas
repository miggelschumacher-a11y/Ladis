unit uLafaktuMemData;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient, uLafaktu;

type
  TLafaktuMemData = class(TDataModule)
    mtFakturPos: TClientDataSet;
    mtFakturKopf: TClientDataSet;
    mtFakturPosClientID: TAutoIncField;
    mtFakturPosDB_ID: TIntegerField;
    mtFakturPosLaNummer: TIntegerField;
    mtFakturPosBezeichnung: TStringField;
    mtFakturPosMenge: TFloatField;
    mtFakturPosEinzelpreis: TFloatField;
    mtFakturPosGesamtNetto: TLargeintField;
    mtFakturPosRabattPreis: TLargeintField;
    mtFakturPosCalcRabattPreis: TFloatField;
    mtFakturPosCalcGesamtNetto: TFloatField;
    mtFakturPosMwstKz: TSmallintField;
    mtFakturPosGesamtBrutto: TLargeintField;
    mtFakturPosCalcGesamtBrutto: TFloatField;
    mtFakturPosEinheit: TStringField;
    mtFakturPosBemerkungsKz: TIntegerField;
    mtFakturPosPaketFlag: TSmallintField;
    mtFakturPosStrukturKey: TStringField;
    mtFakturPosEinzelUSD: TFloatField;
    mtFakturPosGesamtUSD: TLargeintField;
    mtFakturPosCalcGesamtUSD: TFloatField;
    mtFakturPosRabattPrz: TFloatField;
    mtFakturPosBold: TSmallintField;
    mtFakturPosStatusTest: TSmallintField;
    mtFakturKopfClientID: TAutoIncField;
    mtFakturKopfDB_ID: TIntegerField;
    mtFakturKopfNummer: TIntegerField;
    mtFakturKopfRechGut: TStringField;
    mtFakturKopfKuerzel: TStringField;
    mtFakturKopfAenderungsDatum: TDateTimeField;
    mtFakturKopfKuNummer: TIntegerField;
    mtFakturKopfKuName1: TStringField;
    mtFakturKopfKuName2: TStringField;
    mtFakturKopfKuStrasse: TStringField;
    mtFakturKopfKuOrt: TStringField;
    mtFakturKopfKuTelefon: TStringField;
    mtFakturKopfLiNummer: TIntegerField;
    mtFakturKopfLiName1: TStringField;
    mtFakturKopfLiName2: TStringField;
    mtFakturKopfLiStrasse: TStringField;
    mtFakturKopfLiBemerkung: TBlobField;
    mtFakturKopfKuLand: TStringField;
    mtFakturKopfPreisTabelle: TIntegerField;
    mtFakturKopfBestellDatum: TDateTimeField;
    mtFakturKopfCalcBestellDatum: TIntegerField;
    mtFakturKopfBestellName: TStringField;
    mtFakturKopfBestellZeichen: TStringField;
    mtFakturKopfUnserZeichen: TStringField;
    mtFakturKopfTermin: TDateTimeField;
    mtFakturKopfCalcTermin: TStringField;
    mtFakturKopfFusstext: TBlobField;
    mtFakturKopfRechnungFlag: TIntegerField;
    mtFakturKopfRechDatum: TDateTimeField;
    mtFakturKopfCalcRechDat: TIntegerField;
    mtFakturKopfRechungNummer: TStringField;
    mtFakturKopfRechnungNetto0: TFloatField;
    mtFakturKopfRechnungNetto1: TFloatField;
    mtFakturKopfRechnungNetto2: TFloatField;
    mtFakturKopfRechnungNetto3: TFloatField;
    mtFakturKopfCalcRechnungNetto0: TIntegerField;
    mtFakturKopfCalcRechnungNetto1: TIntegerField;
    mtFakturKopfCalcRechnungNetto2: TIntegerField;
    mtFakturKopfCalcRechnungNetto3: TIntegerField;
    mtFakturKopfRechnungMwst0: TFloatField;
    mtFakturKopfCalcRechnungMwst0: TIntegerField;
    mtFakturKopfRechnungMwst1: TFloatField;
    mtFakturKopfCalcRechnungMwst1: TIntegerField;
    mtFakturKopfRechnungMwst2: TFloatField;
    mtFakturKopfCalcRechnungMwst2: TIntegerField;
    mtFakturKopfCalcRechnungBrutto: TIntegerField;
    mtFakturKopfRechnungBrutto0: TFloatField;
    mtFakturKopfRechnungBrutto1: TFloatField;
    mtFakturKopfRechnungBrutto2: TFloatField;
    mtFakturKopfCalcRechnungBrutto0: TIntegerField;
    mtFakturKopfCalcRechnungBrutto1: TIntegerField;
    mtFakturKopfCalcRechnungBrutto2: TIntegerField;
    mtFakturKopfRechnungMwstSatz0: TFloatField;
    mtFakturKopfRechnungMwstSatz1: TFloatField;
    mtFakturKopfRechnungMwstSatz2: TFloatField;
    mtFakturKopfEndbetrag: TFloatField;
    mtFakturKopfCalcEndbetrag: TIntegerField;
    mtFakturKopfSkontoTage: TSmallintField;
    mtFakturKopfSkontoProzent: TFloatField;
    mtFakturKopfNettoTage: TSmallintField;
    mtFakturKopfSkontoAbzug: TFloatField;
    mtFakturKopfCalcSkontoAbzug: TIntegerField;
    mtFakturKopfNettoZiel: TDateTimeField;
    mtFakturKopfCalcNettoZiel: TIntegerField;
    mtFakturKopfSkontoZiel: TDateTimeField;
    mtFakturKopfCalcSkontoZiel: TIntegerField;
    mtFakturKopfErledigt: TSmallintField;
    mtFakturKopfFibuFertig: TSmallintField;
    mtFakturKopfKuName3: TStringField;
    mtFakturKopfSprache: TSmallintField;
    mtFakturKopfMwstKz: TSmallintField;
    mtFakturKopfPaList0: TIntegerField;
    mtFakturKopfPaList1: TIntegerField;
    mtFakturKopfPaList2: TIntegerField;
    mtFakturKopfPaList3: TIntegerField;
    mtFakturKopfPaList4: TIntegerField;
    mtFakturKopfPaList5: TIntegerField;
    mtFakturKopfPaList6: TIntegerField;
    mtFakturKopfPaList7: TIntegerField;
    mtFakturKopfPaList8: TIntegerField;
    mtFakturKopfPaList9: TIntegerField;
    mtFakturKopfPaList10: TIntegerField;
    mtFakturKopfPaList11: TIntegerField;
    mtFakturKopfPaList12: TIntegerField;
    mtFakturKopfPaList13: TIntegerField;
    mtFakturKopfPaList14: TIntegerField;
    mtFakturKopfPaList15: TIntegerField;
    mtFakturKopfPaList16: TIntegerField;
    mtFakturKopfPaList17: TIntegerField;
    mtFakturKopfPaList18: TIntegerField;
    mtFakturKopfPaList19: TIntegerField;
    mtFakturKopfAltRgKopf: TSmallintField;
    mtFakturKopfLeistVonDatum: TDateTimeField;
    mtFakturKopfCalcLeistVonDatum: TIntegerField;
    mtFakturKopfLeistBisDat: TDateTimeField;
    mtFakturKopfCalcLeistBisDat: TIntegerField;
    mtFakturKopfUsdEurKurs: TFloatField;
    mtFakturKopfUsdEndbetrag: TFloatField;
    mtFakturKopfCalcUsdEndbetrag: TIntegerField;
    mtFakturKopfSammelKz: TSmallintField;
    mtFakturKopfSammelRgNr: TIntegerField;
    mtFakturKopfUmstId: TStringField;
    procedure DataModuleCreate(Sender: TObject);
  private
  public
    function SaveAuftragPos(aAuftragKopfNummer, aBelegNr, aPos: Integer; aBelegArt: char; aLaNummer: integer; const aBezeichnung: string; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto: extended; aMwstKz: integer; aGesamtBrutto: extended; const aEinheit: string; aBemerkungKennz: integer; aRabattProzent: extended; aBiodataArbeit_, aPaketFlag: integer; const aStrukturKey: string; aEinzelUsd, aGesamtUsd: extended; aStatus: TLafaktuStatus; aUlfd: integer; aID: integer = 0): Integer;
    function SaveAuftragKopf(aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: integer; aBestellDat: Tdatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: integer; aRechDat: TDateTime; const aRechnungNummer:
        string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: integer; aSkontoProzent: extended; aNettoTage: integer; aSkontoZiel: TDateTime; aSkontoAbzug: int64; aNettoZiel: TDateTime; aErledigt, aFibuFertig: integer; const aKuName3: string; aSprache, aMwstKz, aPaList01,
        aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20, aPaList21, aPaList22, aPaList23, aPaList24, aPaList25, aPaList26, aPaList27, aPaList28, aPaList29, aPaList30: integer; const aUmstId: string; aAltRgKopf: integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: integer; aID: integer = 0): Integer;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************* TLafaktuMemData **************************************************************************************************************************************************************************************************************************************************
}
procedure TLafaktuMemData.DataModuleCreate(Sender: TObject);
begin
  if not mtFakturKopf.Active
  then mtFakturKopf.CreateDataSet;

  if not mtFakturPos.Active
  then mtFakturPos.CreateDataSet;
end;

function TLafaktuMemData.SaveAuftragKopf(aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: integer; aBestellDat: Tdatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: integer; aRechDat: TDateTime; const
    aRechnungNummer: string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: integer; aSkontoProzent: extended; aNettoTage: integer; aSkontoZiel: TDateTime; aSkontoAbzug: int64; aNettoZiel: TDateTime; aErledigt, aFibuFertig: integer; const aKuName3: string; aSprache, aMwstKz,
    aPaList01, aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20, aPaList21, aPaList22, aPaList23, aPaList24, aPaList25, aPaList26, aPaList27, aPaList28, aPaList29, aPaList30: integer; const aUmstId: string; aAltRgKopf: integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: integer; aID: integer = 0): Integer;
var
  mDatum : TDateTime;
begin
  if mtFakturKopf.Locate('Nummer',aNummer, [])
  then mtFakturKopf.Edit
  else begin
    mtFakturKopf.Insert;
    mtFakturKopf['Nummer'] := aNummer;
  end;

  mtFakturKopf['RechGut'] := aNummer;
  mtFakturKopf['Kuerzel'] := aKuerzel;
  mtFakturKopf['AenderungsDatum'] := aAenderungsdat;
  mtFakturKopf['KuNummer'] := aKuNummer;
  mtFakturKopf['KuName1'] := aKuName1;
  mtFakturKopf['KuName2'] := aKuName2;
  mtFakturKopf['KuName3'] := aKuName2;
  mtFakturKopf['KuStrasse'] := aKuStrasse;
  mtFakturKopf['KuOrt'] := aKuOrt;
  mtFakturKopf['KuTelefon'] := aKuTelefon;
  mtFakturKopf['LiNummer'] := aLiNummer;
  mtFakturKopf['LiName1'] := aLiName1;
  mtFakturKopf['LiName2'] := aLiName2;
  mtFakturKopf['LiStrasse'] := aLiStrasse;
  mtFakturKopf['LiBemerkung'] := aLiBemerk;
  mtFakturKopf['KuLand'] := aKuLand;
  mtFakturKopf['PreisTabelle'] := aPreisTabelle;
  mtFakturKopf['BestellDatum'] := aBestellDat;
//    mtFakturKopfCalcBestellDatum: TIntegerField;
  mtFakturKopf['BestellName'] := aBestellName;
  mtFakturKopf['BestellZeichen'] := aBestellZeichen;
  mtFakturKopf['UnserZeichen'] := aUnserZeichen;

  if TryStrToDateTime(aTermin, mDatum)
  then mtFakturKopf['Termin'] := mDatum;
//    mtFakturKopfCalcTermin: TStringField;
  mtFakturKopf['Fusstext'] := aFusstext;
  mtFakturKopf['RechnungFlag'] := aRechnungFlag;
  mtFakturKopf['RechDatum'] := aRechDat;
//    mtFakturKopfCalcRechDat: TIntegerField;
  mtFakturKopf['RechungNummer'] := aRechnungNummer;
  mtFakturKopf['RechnungNetto0'] := aRechnungNetto0 / 100;
  mtFakturKopf['RechnungNetto1'] := aRechnungNetto1 / 100;
  mtFakturKopf['RechnungNetto2'] := aRechnungNetto2 / 100;
  mtFakturKopf['RechnungNetto3'] := aRechnungNetto3 / 100;
//    mtFakturKopfCalcRechnungNetto0: TIntegerField;
//    mtFakturKopfCalcRechnungNetto1: TIntegerField;
//    mtFakturKopfCalcRechnungNetto2: TIntegerField;
//    mtFakturKopfCalcRechnungNetto3: TIntegerField;
  mtFakturKopf['RechnungMwst0'] := aRechnungMwst1 / 100;
//    mtFakturKopfCalcRechnungMwst0: TIntegerField;
  mtFakturKopf['RechnungMwst1'] := aRechnungMwst2 / 100;
  mtFakturKopf['RechnungMwst2'] := aRechnungMwst3 / 100;
//    mtFakturKopfCalcRechnungMwst1: TIntegerField;
//    mtFakturKopfCalcRechnungMwst2: TIntegerField;
//    mtFakturKopfCalcRechnungBrutto: TIntegerField;
  mtFakturKopf['RechnungBrutto0'] := aRechnungBrutto1;
  mtFakturKopf['RechnungBrutto1'] := aRechnungBrutto2;
  mtFakturKopf['RechnungBrutto2'] := aRechnungBrutto3;
//    mtFakturKopfCalcRechnungBrutto0: TIntegerField;
//    mtFakturKopfCalcRechnungBrutto1: TIntegerField;
//    mtFakturKopfCalcRechnungBrutto2: TIntegerField;
  mtFakturKopf['RechnungMwstSatz0'] := aRechnungMwstSatz1;
  mtFakturKopf['RechnungMwstSatz1'] := aRechnungMwstSatz2;
  mtFakturKopf['RechnungMwstSatz2'] := aRechnungMwstSatz3;
  mtFakturKopf['Endbetrag'] := aEndbetrag;
//    mtFakturKopfCalcEndbetrag: TIntegerField;
  mtFakturKopf['SkontoTage'] := aSkontoTage;
  mtFakturKopf['SkontoProzent'] := aSkontoProzent;
  mtFakturKopf['NettoTage'] := aNettoTage;
  mtFakturKopf['SkontoAbzug'] := aSkontoAbzug;
//    mtFakturKopfCalcSkontoAbzug: TIntegerField;
  mtFakturKopf['NettoZiel'] := aNettoZiel;
//    mtFakturKopfCalcNettoZiel: TIntegerField;
  mtFakturKopf['SkontoZiel'] := aSkontoZiel;
//    mtFakturKopfCalcSkontoZiel: TIntegerField;
  mtFakturKopf['Erledigt'] := aErledigt;
  mtFakturKopf['FibuFertig'] := aFibuFertig;
  mtFakturKopf['Sprache'] := aSprache;
  mtFakturKopf['MwstKz'] := aMwstKz;
  mtFakturKopf['PaList0'] := aPaList01;
  mtFakturKopf['PaList1'] := aPaList02;
  mtFakturKopf['PaList2'] := aPaList03;
  mtFakturKopf['PaList3'] := aPaList04;
  mtFakturKopf['PaList4'] := aPaList05;
  mtFakturKopf['PaList5'] := aPaList06;
  mtFakturKopf['PaList6'] := aPaList07;
  mtFakturKopf['PaList7'] := aPaList08;
  mtFakturKopf['PaList8'] := aPaList09;
  mtFakturKopf['PaList9'] := aPaList10;
  mtFakturKopf['PaList10'] := aPaList11;
  mtFakturKopf['PaList11'] := aPaList12;
  mtFakturKopf['PaList12'] := aPaList13;
  mtFakturKopf['PaList13'] := aPaList14;
  mtFakturKopf['PaList14'] := aPaList15;
  mtFakturKopf['PaList15'] := aPaList16;
  mtFakturKopf['PaList16'] := aPaList17;
  mtFakturKopf['PaList17'] := aPaList18;
  mtFakturKopf['PaList18'] := aPaList19;
  mtFakturKopf['PaList19'] := aPaList20;
  mtFakturKopfUmstId.AsString := aUmstId;
//  mtFakturKopf['UmstId'] := aUmstId;  geht nicht?
  mtFakturKopf['AltRgKopf'] := aAltRgKopf;
  mtFakturKopf['LeistVonDatum'] := aLeistVonDat;
//    mtFakturKopfCalcLeistVonDatum: TIntegerField;
  mtFakturKopf['LeistBisDat'] := aLeistBisDat;
//    mtFakturKopfCalcLeistBisDat: TIntegerField;
  mtFakturKopf['UsdEurKurs'] := aUsdEurKurs;
  mtFakturKopf['UsdEndbetrag'] := aUsdEndbetrag;
//    mtFakturKopfCalcUsdEndbetrag: TIntegerField;
  mtFakturKopf['SammelKz'] := aSammelKz;
  mtFakturKopf['SammelRgNr'] := aSammelRgNr;
  mtFakturKopf.Post;
end;

function TLafaktuMemData.SaveAuftragPos(aAuftragKopfNummer, aBelegNr, aPos: Integer; aBelegArt: char; aLaNummer: integer; const aBezeichnung: string; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto: extended; aMwstKz: integer; aGesamtBrutto: extended; const aEinheit: string; aBemerkungKennz: integer; aRabattProzent: extended; aBiodataArbeit_, aPaketFlag: integer; const aStrukturKey: string; aEinzelUsd, aGesamtUsd: extended; aStatus: TLafaktuStatus; aUlfd: integer; aID: integer = 0):
    Integer;
var
  mFloatNumber : Extended;
begin
 mFloatNumber  := 0;
//  aAuftragKopfNummer,
//                               aAuftragKopfNummer, //aBelegNr
//                               aAuftragPos.PosIndex,
//                               aBelegArt,
//                               aAuftragPos.LadisAuftragPos.LaNummer, // aLaNummer: integer;
//                               Strip(aAuftragPos.LadisAuftragPos.Bezeichnung),
//                               aAuftragPos.LadisAuftragPos.Menge,
//                               aAuftragPos.LadisAuftragPos.Einzelpreis,
//                               aAuftragPos.LadisAuftragPos.RabattPreis / 100,
//                               aAuftragPos.LadisAuftragPos.GesamtNetto / 100,
//                               aAuftragPos.LadisAuftragPos.MwstKz,
//                               aAuftragPos.LadisAuftragPos.GesamtBrutto / 100,
//                               Strip(aAuftragPos.LadisAuftragPos.Einheit),
//                               aAuftragPos.LadisAuftragPos.BemerkungKennz,
//                               aAuftragPos.LadisAuftragPos.RabattProzentNeu,
//                               aAuftragPos.LadisAuftragPos.BiodataArbeit_,
//                               aAuftragPos.LadisAuftragPos.PaketFlag,
//                               Strip(aAuftragPos.LadisAuftragPos.StrukturKey),
//                               aAuftragPos.LadisAuftragPos.EinzelUsd,
//                               aAuftragPos.LadisAuftragPos.GesamtUsd /100,
//                               aAuftragPos.Status,
//                               aAuftragPos.Ulfd,
//                               aID);

end;

end.



