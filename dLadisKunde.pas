unit dLadisKunde;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, uException;

type
  TLadisKundeData = class(TDataModule)
    Conn: TADOConnection;
    qrKunde: TADOQuery;
    qrAlleKunden: TADOQuery;
    prcIU_LadisKunde: TADOStoredProc;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fLadisKundeWhere: TStringlist;
  public
    procedure LadeAlleKunden;
    function SpeicherKunde(aNummer, aKategorie_: integer; aLKuerzel, aFirma: string; const aZusatz1, aLStrasse, aLandKz, aPlz, aOrt, aPostfach, aPostfachPlz, aTelefon, aTelefax, aeMail, aABeMail, aRGeMail, aLieferadresse_Firma, aLieferadresse_Zusatz, aLieferadresse_Strasse, aLieferadresse_LandKz, aLieferadresse_Plz, aLieferadresse_Ort, aRechnungadresse_Firma, aRechnungadresse_Zusatz, aRechnungadresse_Strasse, aRechnungadresse_LandKz, aRechnungadresse_Plz, aRechnungadresse_Ort, aBerichtadresse_Firma, aBerichtadresse_Zusatz, aBerichtadresse_Strasse, aBerichtadresse_LandKz, aBerichtadresse_Plz, aBerichtadresse_Ort: string; aAenderungsdat: TDatetime; const aKonto, aBLZ, aBankname: string; aFormular: smallint; aKatalog, aBrief, aValoo: integer; const aVersion: string; aBinKuLiNralt, aPharmaFlag, aMailing1, aMailing2: integer; aMailDat1, aMailDat2, aAktion: TDatetime; const aSonstiges, aNotizen: string; aSonderkz1, aSonderkz2: integer; aSprache: smallint; const aInternet: string;
        aPreisKategorie, aSperrflag, aMwstkz, aRabattProzent_Alt: smallint; aSkontoTage, aSkontoProzent, aNettoTage: integer; const aLand, aRgLand, aBeLand, aLiLand, aUmstId, aFaktuNotizen, aPruefberichtNotizen, aProbeneingangNotizen, aBinKuLiNr, aZusatz2: string; aDeaktiviert: smallint; aPollenInfoDatum: TDatetime; aPBstempeln: smallint; const aKKuerzel, aKStrasse, aBerichtPdfEmail: string; aPbPdfStattPi: smallint; const aUmstIdAltern: string; aLetztesAusgabeDatum: TDatetime; aVermittler: integer; aKeinAi: smallint; const aFaktuNotizen2, aPaNotizen: string; aPartner, aProbLagerZeit: smallint; const aFTP_Verzeichnis: string; aPIistPAKz: smallint; aRabattProzent_Neu: real; const aKundeInformiert: string; aInterCompanyKz, aCreatedByUser: smallint; aCreatedOnDate: TDatetime; aUpdatedByUser: smallint; aUpdatedOnDate: TDatetime; aFibuKundenNummer: integer; aDruckPBNichtNotig, aRechnungszeit, aFixParaPreisNr, aKeineGedruckteRg: smallint; aREC_ID: integer = 0): Integer;
  end;


implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

uses Funktion;

{$R *.dfm}

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TLadisKundeData ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TLadisKundeData.ConnBeforeConnect(Sender: TObject);
begin
  Conn.ConnectionString := Main.CurrentConString;
end;

procedure TLadisKundeData.DataModuleCreate(Sender: TObject);
begin
  fLadisKundeWhere := TStringlist.Create;
end;

procedure TLadisKundeData.DataModuleDestroy(Sender: TObject);
begin
  fLadisKundeWhere.Free;
end;

procedure TLadisKundeData.LadeAlleKunden;
begin
  qrAlleKunden.Close;
  qrAlleKunden.Open;
end;

function TLadisKundeData.SpeicherKunde(aNummer, aKategorie_: integer; aLKuerzel, aFirma: string; const aZusatz1, aLStrasse, aLandKz, aPlz, aOrt, aPostfach, aPostfachPlz, aTelefon, aTelefax, aeMail, aABeMail, aRGeMail, aLieferadresse_Firma, aLieferadresse_Zusatz, aLieferadresse_Strasse, aLieferadresse_LandKz, aLieferadresse_Plz, aLieferadresse_Ort, aRechnungadresse_Firma, aRechnungadresse_Zusatz, aRechnungadresse_Strasse, aRechnungadresse_LandKz, aRechnungadresse_Plz, aRechnungadresse_Ort, aBerichtadresse_Firma, aBerichtadresse_Zusatz, aBerichtadresse_Strasse, aBerichtadresse_LandKz, aBerichtadresse_Plz, aBerichtadresse_Ort: string; aAenderungsdat: TDatetime; const aKonto, aBLZ, aBankname: string; aFormular: smallint; aKatalog, aBrief, aValoo: integer; const aVersion: string; aBinKuLiNralt, aPharmaFlag, aMailing1, aMailing2: integer; aMailDat1, aMailDat2, aAktion: TDatetime; const aSonstiges, aNotizen: string; aSonderkz1, aSonderkz2: integer; aSprache: smallint; const aInternet: string;
    aPreisKategorie, aSperrflag, aMwstkz, aRabattProzent_Alt: smallint; aSkontoTage, aSkontoProzent, aNettoTage: integer; const aLand, aRgLand, aBeLand, aLiLand, aUmstId, aFaktuNotizen, aPruefberichtNotizen, aProbeneingangNotizen, aBinKuLiNr, aZusatz2: string; aDeaktiviert: smallint; aPollenInfoDatum: TDatetime; aPBstempeln: smallint; const aKKuerzel, aKStrasse, aBerichtPdfEmail: string; aPbPdfStattPi: smallint; const aUmstIdAltern: string; aLetztesAusgabeDatum: TDatetime; aVermittler: integer; aKeinAi: smallint; const aFaktuNotizen2, aPaNotizen: string; aPartner, aProbLagerZeit: smallint; const aFTP_Verzeichnis: string; aPIistPAKz: smallint; aRabattProzent_Neu: real; const aKundeInformiert: string; aInterCompanyKz, aCreatedByUser: smallint; aCreatedOnDate: TDatetime; aUpdatedByUser: smallint; aUpdatedOnDate: TDatetime; aFibuKundenNummer: integer; aDruckPBNichtNotig, aRechnungszeit, aFixParaPreisNr, aKeineGedruckteRg: smallint; aREC_ID: integer = 0): Integer;
begin
  try
    prcIU_LadisKunde.Parameters.Refresh;
    prcIU_LadisKunde.Parameters.ParamByName('@Valoo').Value := aValoo;
    prcIU_LadisKunde.Parameters.ParamByName('@Version').Value := aVersion;
    prcIU_LadisKunde.Parameters.ParamByName('@BinKuLiNralt').Value := aBinKuLiNralt;
    prcIU_LadisKunde.Parameters.ParamByName('@PharmaFlag').Value := aPharmaFlag;
    prcIU_LadisKunde.Parameters.ParamByName('@Mailing1').Value := aMailing1;
    prcIU_LadisKunde.Parameters.ParamByName('@Mailing2').Value := aMailing2;
    prcIU_LadisKunde.Parameters.ParamByName('@MailDat1').Value := aMailDat1;
    prcIU_LadisKunde.Parameters.ParamByName('@MailDat2').Value := aMailDat2;
    prcIU_LadisKunde.Parameters.ParamByName('@Aktion').Value := aAktion;
    prcIU_LadisKunde.Parameters.ParamByName('@Sonstiges').Value := aSonstiges;
    prcIU_LadisKunde.Parameters.ParamByName('@Notizen').Value := aNotizen;
    prcIU_LadisKunde.Parameters.ParamByName('@Sonderkz1').Value := aSonderkz1;
    prcIU_LadisKunde.Parameters.ParamByName('@Sonderkz2').Value := aSonderkz2;
    prcIU_LadisKunde.Parameters.ParamByName('@Sprache').Value := aSprache;
    prcIU_LadisKunde.Parameters.ParamByName('@Internet').Value := aInternet;
    prcIU_LadisKunde.Parameters.ParamByName('@PreisKategorie').Value := aPreisKategorie;
    prcIU_LadisKunde.Parameters.ParamByName('@Sperrflag').Value := aSperrflag;
    prcIU_LadisKunde.Parameters.ParamByName('@Mwstkz').Value := aMwstkz;
    prcIU_LadisKunde.Parameters.ParamByName('@RabattProzent_Alt').Value := aRabattProzent_Alt;
    prcIU_LadisKunde.Parameters.ParamByName('@SkontoTage').Value := aSkontoTage;
    prcIU_LadisKunde.Parameters.ParamByName('@SkontoProzent').Value := aSkontoProzent;
    prcIU_LadisKunde.Parameters.ParamByName('@NettoTage').Value := aNettoTage;
    prcIU_LadisKunde.Parameters.ParamByName('@Land').Value := aLand;
    prcIU_LadisKunde.Parameters.ParamByName('@RgLand').Value := aRgLand;
    prcIU_LadisKunde.Parameters.ParamByName('@BeLand').Value := aBeLand;
    prcIU_LadisKunde.Parameters.ParamByName('@LiLand').Value := aLiLand;
    prcIU_LadisKunde.Parameters.ParamByName('@UmstId').Value := aUmstId;
    prcIU_LadisKunde.Parameters.ParamByName('@FaktuNotizen').Value := aFaktuNotizen;
    prcIU_LadisKunde.Parameters.ParamByName('@PruefberichtNotizen').Value := aPruefberichtNotizen;
    prcIU_LadisKunde.Parameters.ParamByName('@ProbeneingangNotizen').Value := aProbeneingangNotizen;
    prcIU_LadisKunde.Parameters.ParamByName('@BinKuLiNr').Value := aBinKuLiNr;
    prcIU_LadisKunde.Parameters.ParamByName('@Zusatz2').Value := aZusatz2;
    prcIU_LadisKunde.Parameters.ParamByName('@Deaktiviert').Value := aDeaktiviert;
    prcIU_LadisKunde.Parameters.ParamByName('@PollenInfoDatum').Value := aPollenInfoDatum;
    prcIU_LadisKunde.Parameters.ParamByName('@PBstempeln').Value := aPBstempeln;
    prcIU_LadisKunde.Parameters.ParamByName('@KKuerzel').Value := aKKuerzel;
    prcIU_LadisKunde.Parameters.ParamByName('@KStrasse').Value := aKStrasse;
    prcIU_LadisKunde.Parameters.ParamByName('@BerichtPdfEmail').Value := aBerichtPdfEmail;
    prcIU_LadisKunde.Parameters.ParamByName('@PbPdfStattPi').Value := aPbPdfStattPi;
    prcIU_LadisKunde.Parameters.ParamByName('@UmstIdAltern').Value := aUmstIdAltern;
    prcIU_LadisKunde.Parameters.ParamByName('@LetztesAusgabeDatum').Value := aLetztesAusgabeDatum;
    prcIU_LadisKunde.Parameters.ParamByName('@Vermittler').Value := aVermittler;
    prcIU_LadisKunde.Parameters.ParamByName('@KeinAi').Value := aKeinAi;
    prcIU_LadisKunde.Parameters.ParamByName('@FaktuNotizen2').Value := aFaktuNotizen2;
    prcIU_LadisKunde.Parameters.ParamByName('@PaNotizen').Value := aPaNotizen;
    prcIU_LadisKunde.Parameters.ParamByName('@Partner').Value := aPartner;
    prcIU_LadisKunde.Parameters.ParamByName('@ProbLagerZeit').Value := aProbLagerZeit;
    prcIU_LadisKunde.Parameters.ParamByName('@FTP_Verzeichnis').Value := aFTP_Verzeichnis;
    prcIU_LadisKunde.Parameters.ParamByName('@PIistPAKz').Value := aPIistPAKz;
    prcIU_LadisKunde.Parameters.ParamByName('@RabattProzent_Neu').Value := aRabattProzent_Neu;
    prcIU_LadisKunde.Parameters.ParamByName('@KundeInformiert').Value := aKundeInformiert;
    prcIU_LadisKunde.Parameters.ParamByName('@InterCompanyKz').Value := aInterCompanyKz;
    prcIU_LadisKunde.Parameters.ParamByName('@CreatedByUser').Value := aCreatedByUser;
    prcIU_LadisKunde.Parameters.ParamByName('@CreatedOnDate').Value := aCreatedOnDate;
    prcIU_LadisKunde.Parameters.ParamByName('@UpdatedByUser').Value := aUpdatedByUser;
    prcIU_LadisKunde.Parameters.ParamByName('@UpdatedOnDate').Value := aUpdatedOnDate;
    prcIU_LadisKunde.Parameters.ParamByName('@FibuKundenNummer').Value := aFibuKundenNummer;
    prcIU_LadisKunde.Parameters.ParamByName('@DruckPBNichtNotig').Value := aDruckPBNichtNotig;
    prcIU_LadisKunde.Parameters.ParamByName('@Rechnungszeit').Value := aRechnungszeit;
    prcIU_LadisKunde.Parameters.ParamByName('@FixParaPreisNr').Value := aFixParaPreisNr;
    prcIU_LadisKunde.Parameters.ParamByName('@KeineGedruckteRg').Value := aKeineGedruckteRg;
    prcIU_LadisKunde.Parameters.ParamByName('@REC_ID').Value := aREC_ID;
    prcIU_LadisKunde.ExecProc;
    result := prcIU_LadisKunde.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do raise ELadisException.Create('TLadisKundeData.SpeicherKunde -> '+E.Message);
    end;
end;

end.

