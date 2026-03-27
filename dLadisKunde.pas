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
    prcD_Kunde: TADOStoredProc;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fLadisKundeWhere: TStringlist;
  public
    procedure LadeAlleKunden;
    function SpeicherKunde(aNummer : integer; aKategorie_ : integer; aLKuerzel : string; aFirma : string; aZusatz1 : string; aLStrasse : string; aLandKz : string; aPlz : string; aOrt : string; aPostfach : string; aPostfachPlz : string; aTelefon : string; aTelefax : string; aeMail : string; aABeMail : string; aRGeMail : string; aLieferadresse_Firma : string; aLieferadresse_Zusatz : string; aLieferadresse_Strasse : string; aLieferadresse_LandKz : string; aLieferadresse_Plz : string; aLieferadresse_Ort : string; aRechnungadresse_Firma : string; aRechnungadresse_Zusatz : string; aRechnungadresse_Strasse : string; aRechnungadresse_LandKz : string; aRechnungadresse_Plz : string; aRechnungadresse_Ort : string; aBerichtadresse_Firma : string; aBerichtadresse_Zusatz : string; aBerichtadresse_Strasse : string; aBerichtadresse_LandKz : string; aBerichtadresse_Plz : string; aBerichtadresse_Ort : string; aAenderungsdat : TDatetime; aKonto : string; aBLZ : string; aBankname : string; aFormular :
        smallint; aKatalog : integer; aBrief : integer; aValoo : integer; aVersion : string; aBinKuLiNralt : integer; aPharmaFlag : integer; aMailing1 : integer; aMailing2 : integer; aMailDat1 : TDatetime; aMailDat2 : TDatetime; aAktion : TDatetime; aSonstiges : string; aNotizen : string; aSonderkz1 : integer; aSonderkz2 : integer; aSprache : smallint; aInternet : string; aPreisKategorie : smallint; aSperrflag : smallint; aMwstkz : smallint; aRabattProzent_Alt : smallint; aSkontoTage : integer; aSkontoProzent : integer; aNettoTage : integer; aLand : string; aRgLand : string; aBeLand : string; aLiLand : string; aUmstId : string; aFaktuNotizen : string; aPruefberichtNotizen : string; aProbeneingangNotizen : string; aBinKuLiNr : string; aZusatz2 : string; aDeaktiviert : smallint; aPollenInfoDatum : TDatetime; aPBstempeln : smallint; aKKuerzel : string; aKStrasse : string; aBerichtPdfEmail: string; aPbPdfStattPi : smallint; aUmstIdAltern : string; aLetztesAusgabeDatum : TDatetime;
        aVermittler : integer; aKeinAi : smallint; aFaktuNotizen2 : string; aPaNotizen : string; aPartner : smallint; aProbLagerZeit : smallint; aFTP_Verzeichnis : string; aPIistPAKz : smallint; aRabattProzent_Neu: real; aKundeInformiert : string; aInterCompanyKz : smallint; aCreatedByUser : smallint; aCreatedOnDate : TDatetime; aUpdatedByUser : smallint; aUpdatedOnDate : TDatetime; aFibuKundenNummer : integer; aDruckPBNichtNotig : smallint; aRechnungszeit : smallint; aFixParaPreisNr : smallint; aKeineGedruckteRg : smallint; aREC_ID : integer = 0): Integer;
    /// <summary>
    /// Löscht den Kunden mit der aNummer aus der Tabelle "Kunden"
    /// </summary>
    procedure LoescheKunde(aNummer: Integer);
    /// <summary>
    /// Löscht den Kunden mit der aNummer aus der Tabelle "Kunden"
    /// </summary>
    class procedure StaticLoescheKunde(aNummer: Integer); static;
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

/// <summary>
/// Löscht den Kunden mit der aNummer aus der Tabelle "Kunden"
/// </summary>
procedure TLadisKundeData.LoescheKunde(aNummer: Integer);
begin
  try
    prcD_Kunde.Parameters.Refresh;
    prcD_Kunde.Parameters.ParamByName('@KundeNr').Value := aNummer;
    prcD_Kunde.ExecProc;
  except
    on E:Exception
    do raise ELadisException.Create('TLadisKundeData.LoescheKunde-> '+E.Message);
  end;
end;

function TLadisKundeData.SpeicherKunde(aNummer : integer; aKategorie_ : integer; aLKuerzel : string; aFirma : string; aZusatz1 : string; aLStrasse : string; aLandKz : string; aPlz : string; aOrt : string; aPostfach : string; aPostfachPlz : string; aTelefon : string; aTelefax : string; aeMail : string; aABeMail : string; aRGeMail : string; aLieferadresse_Firma : string; aLieferadresse_Zusatz : string; aLieferadresse_Strasse : string; aLieferadresse_LandKz : string; aLieferadresse_Plz : string; aLieferadresse_Ort : string; aRechnungadresse_Firma : string; aRechnungadresse_Zusatz : string; aRechnungadresse_Strasse : string; aRechnungadresse_LandKz : string; aRechnungadresse_Plz : string; aRechnungadresse_Ort : string; aBerichtadresse_Firma : string; aBerichtadresse_Zusatz : string; aBerichtadresse_Strasse : string; aBerichtadresse_LandKz : string; aBerichtadresse_Plz : string; aBerichtadresse_Ort : string; aAenderungsdat : TDatetime; aKonto : string; aBLZ : string; aBankname : string;
    aFormular : smallint; aKatalog : integer; aBrief : integer; aValoo : integer; aVersion : string; aBinKuLiNralt : integer; aPharmaFlag : integer; aMailing1 : integer; aMailing2 : integer; aMailDat1 : TDatetime; aMailDat2 : TDatetime; aAktion : TDatetime; aSonstiges : string; aNotizen : string; aSonderkz1 : integer; aSonderkz2 : integer; aSprache : smallint; aInternet : string; aPreisKategorie : smallint; aSperrflag : smallint; aMwstkz : smallint; aRabattProzent_Alt : smallint; aSkontoTage : integer; aSkontoProzent : integer; aNettoTage : integer; aLand : string; aRgLand : string; aBeLand : string; aLiLand : string; aUmstId : string; aFaktuNotizen : string; aPruefberichtNotizen : string; aProbeneingangNotizen : string; aBinKuLiNr : string; aZusatz2 : string; aDeaktiviert : smallint; aPollenInfoDatum : TDatetime; aPBstempeln : smallint; aKKuerzel : string; aKStrasse : string; aBerichtPdfEmail: string; aPbPdfStattPi : smallint; aUmstIdAltern : string; aLetztesAusgabeDatum : TDatetime;
    aVermittler : integer; aKeinAi : smallint; aFaktuNotizen2 : string; aPaNotizen : string; aPartner : smallint; aProbLagerZeit : smallint; aFTP_Verzeichnis : string; aPIistPAKz : smallint; aRabattProzent_Neu: real; aKundeInformiert : string; aInterCompanyKz : smallint; aCreatedByUser : smallint; aCreatedOnDate : TDatetime; aUpdatedByUser : smallint; aUpdatedOnDate : TDatetime; aFibuKundenNummer : integer; aDruckPBNichtNotig : smallint; aRechnungszeit : smallint; aFixParaPreisNr : smallint; aKeineGedruckteRg : smallint; aREC_ID : integer = 0): Integer;
begin
  try
    prcIU_LadisKunde.Parameters.Refresh;
    prcIU_LadisKunde.Parameters.ParamByName('@Nummer').Value := aNummer;
    prcIU_LadisKunde.Parameters.ParamByName('@Kategorie_').Value := aKategorie_;
    prcIU_LadisKunde.Parameters.ParamByName('@LKuerzel').Value := aLKuerzel;
    prcIU_LadisKunde.Parameters.ParamByName('@Firma').Value := aFirma;
    prcIU_LadisKunde.Parameters.ParamByName('@Zusatz1').Value := aZusatz1;
    prcIU_LadisKunde.Parameters.ParamByName('@LStrasse').Value := aLStrasse;
    prcIU_LadisKunde.Parameters.ParamByName('@LandKz').Value := aLandKz;
    prcIU_LadisKunde.Parameters.ParamByName('@Plz').Value := aPlz;
    prcIU_LadisKunde.Parameters.ParamByName('@Ort').Value := aOrt;
    prcIU_LadisKunde.Parameters.ParamByName('@Postfach').Value := aPostfach;
    prcIU_LadisKunde.Parameters.ParamByName('@PostfachPlz').Value := aPostfachPlz;
    prcIU_LadisKunde.Parameters.ParamByName('@Telefon').Value := aTelefon;
    prcIU_LadisKunde.Parameters.ParamByName('@Telefax').Value := aTelefax;
    prcIU_LadisKunde.Parameters.ParamByName('@eMail').Value := aeMail;
    prcIU_LadisKunde.Parameters.ParamByName('@ABeMail').Value := aABeMail;
    prcIU_LadisKunde.Parameters.ParamByName('@RGeMail').Value := aRGeMail;
    prcIU_LadisKunde.Parameters.ParamByName('@Lieferadresse_Firma').Value := aLieferadresse_Firma;
    prcIU_LadisKunde.Parameters.ParamByName('@Lieferadresse_Zusatz').Value := aLieferadresse_Zusatz;
    prcIU_LadisKunde.Parameters.ParamByName('@Lieferadresse_Strasse').Value := aLieferadresse_Strasse;
    prcIU_LadisKunde.Parameters.ParamByName('@Lieferadresse_LandKz').Value := aLieferadresse_LandKz;
    prcIU_LadisKunde.Parameters.ParamByName('@Lieferadresse_Plz').Value := aLieferadresse_Plz;
    prcIU_LadisKunde.Parameters.ParamByName('@Lieferadresse_Ort').Value := aLieferadresse_Ort;
    prcIU_LadisKunde.Parameters.ParamByName('@Rechnungadresse_Firma').Value := aRechnungadresse_Firma;
    prcIU_LadisKunde.Parameters.ParamByName('@Rechnungadresse_Zusatz').Value := aRechnungadresse_Zusatz;
    prcIU_LadisKunde.Parameters.ParamByName('@Rechnungadresse_Strasse').Value := aRechnungadresse_Strasse;
    prcIU_LadisKunde.Parameters.ParamByName('@Rechnungadresse_LandKz').Value := aRechnungadresse_LandKz;
    prcIU_LadisKunde.Parameters.ParamByName('@Rechnungadresse_Plz').Value := aRechnungadresse_Plz;
    prcIU_LadisKunde.Parameters.ParamByName('@Rechnungadresse_Ort').Value := aRechnungadresse_Ort;
    prcIU_LadisKunde.Parameters.ParamByName('@Berichtadresse_Firma').Value := aBerichtadresse_Firma;
    prcIU_LadisKunde.Parameters.ParamByName('@Berichtadresse_Zusatz').Value := aBerichtadresse_Zusatz;
    prcIU_LadisKunde.Parameters.ParamByName('@Berichtadresse_Strasse').Value := aBerichtadresse_Strasse;
    prcIU_LadisKunde.Parameters.ParamByName('@Berichtadresse_LandKz').Value := aBerichtadresse_LandKz;
    prcIU_LadisKunde.Parameters.ParamByName('@Berichtadresse_Plz').Value := aBerichtadresse_Plz;
    prcIU_LadisKunde.Parameters.ParamByName('@Berichtadresse_Ort').Value := aBerichtadresse_Ort;
    prcIU_LadisKunde.Parameters.ParamByName('@Aenderungsdat').Value := aAenderungsdat;
    prcIU_LadisKunde.Parameters.ParamByName('@Konto').Value := aKonto;
    prcIU_LadisKunde.Parameters.ParamByName('@BLZ').Value := aBLZ;
    prcIU_LadisKunde.Parameters.ParamByName('@Bankname').Value := aBankname;
    prcIU_LadisKunde.Parameters.ParamByName('@Formular').Value := aFormular;
    prcIU_LadisKunde.Parameters.ParamByName('@Katalog').Value := aKatalog;
    prcIU_LadisKunde.Parameters.ParamByName('@Brief').Value := aBrief;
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

//    prcIU_LadisKunde.Parameters.ParamByName('@Nummer').Value := aNummer;
//    prcIU_LadisKunde.Parameters.ParamByName('@Firma').Value := aFirma;
//    prcIU_LadisKunde.Parameters.ParamByName('@Ort').Value := aOrt;
//    prcIU_LadisKunde.Parameters.ParamByName('@Version').Value := aVersion;
//    prcIU_LadisKunde.Parameters.ParamByName('@BinKuLiNralt').Value := aBinKuLiNralt;
//    prcIU_LadisKunde.Parameters.ParamByName('@PharmaFlag').Value := aPharmaFlag;
//    prcIU_LadisKunde.Parameters.ParamByName('@Mailing1').Value := aMailing1;
//    prcIU_LadisKunde.Parameters.ParamByName('@Mailing2').Value := aMailing2;
//    prcIU_LadisKunde.Parameters.ParamByName('@MailDat1').Value := aMailDat1;
//    prcIU_LadisKunde.Parameters.ParamByName('@MailDat2').Value := aMailDat2;
//    prcIU_LadisKunde.Parameters.ParamByName('@Aktion').Value := aAktion;
//    prcIU_LadisKunde.Parameters.ParamByName('@Sonstiges').Value := aSonstiges;
//    prcIU_LadisKunde.Parameters.ParamByName('@Notizen').Value := aNotizen;
//    prcIU_LadisKunde.Parameters.ParamByName('@Sonderkz1').Value := aSonderkz1;
//    prcIU_LadisKunde.Parameters.ParamByName('@Sonderkz2').Value := aSonderkz2;
//    prcIU_LadisKunde.Parameters.ParamByName('@Sprache').Value := aSprache;
//    prcIU_LadisKunde.Parameters.ParamByName('@Internet').Value := aInternet;
//    prcIU_LadisKunde.Parameters.ParamByName('@PreisKategorie').Value := aPreisKategorie;
//    prcIU_LadisKunde.Parameters.ParamByName('@Sperrflag').Value := aSperrflag;
//    prcIU_LadisKunde.Parameters.ParamByName('@Mwstkz').Value := aMwstkz;
//    prcIU_LadisKunde.Parameters.ParamByName('@RabattProzent_Alt').Value := aRabattProzent_Alt;
//    prcIU_LadisKunde.Parameters.ParamByName('@SkontoTage').Value := aSkontoTage;
//    prcIU_LadisKunde.Parameters.ParamByName('@SkontoProzent').Value := aSkontoProzent;
//    prcIU_LadisKunde.Parameters.ParamByName('@NettoTage').Value := aNettoTage;
//    prcIU_LadisKunde.Parameters.ParamByName('@Land').Value := aLand;
//    prcIU_LadisKunde.Parameters.ParamByName('@RgLand').Value := aRgLand;
//    prcIU_LadisKunde.Parameters.ParamByName('@BeLand').Value := aBeLand;
//    prcIU_LadisKunde.Parameters.ParamByName('@LiLand').Value := aLiLand;
//    prcIU_LadisKunde.Parameters.ParamByName('@UmstId').Value := aUmstId;
//    prcIU_LadisKunde.Parameters.ParamByName('@FaktuNotizen').Value := aFaktuNotizen;
//    prcIU_LadisKunde.Parameters.ParamByName('@PruefberichtNotizen').Value := aPruefberichtNotizen;
//    prcIU_LadisKunde.Parameters.ParamByName('@ProbeneingangNotizen').Value := aProbeneingangNotizen;
//    prcIU_LadisKunde.Parameters.ParamByName('@BinKuLiNr').Value := aBinKuLiNr;
//    prcIU_LadisKunde.Parameters.ParamByName('@Zusatz2').Value := aZusatz2;
//    prcIU_LadisKunde.Parameters.ParamByName('@Deaktiviert').Value := aDeaktiviert;
//    prcIU_LadisKunde.Parameters.ParamByName('@PollenInfoDatum').Value := aPollenInfoDatum;
//    prcIU_LadisKunde.Parameters.ParamByName('@PBstempeln').Value := aPBstempeln;
//    prcIU_LadisKunde.Parameters.ParamByName('@KKuerzel').Value := aKKuerzel;
//    prcIU_LadisKunde.Parameters.ParamByName('@KStrasse').Value := aKStrasse;
//    prcIU_LadisKunde.Parameters.ParamByName('@BerichtPdfEmail').Value := aBerichtPdfEmail;
//    prcIU_LadisKunde.Parameters.ParamByName('@PbPdfStattPi').Value := aPbPdfStattPi;
//    prcIU_LadisKunde.Parameters.ParamByName('@UmstIdAltern').Value := aUmstIdAltern;
//    prcIU_LadisKunde.Parameters.ParamByName('@LetztesAusgabeDatum').Value := aLetztesAusgabeDatum;
//    prcIU_LadisKunde.Parameters.ParamByName('@Vermittler').Value := aVermittler;
//    prcIU_LadisKunde.Parameters.ParamByName('@KeinAi').Value := aKeinAi;
//    prcIU_LadisKunde.Parameters.ParamByName('@FaktuNotizen2').Value := aFaktuNotizen2;
//    prcIU_LadisKunde.Parameters.ParamByName('@PaNotizen').Value := aPaNotizen;
//    prcIU_LadisKunde.Parameters.ParamByName('@Partner').Value := aPartner;
//    prcIU_LadisKunde.Parameters.ParamByName('@ProbLagerZeit').Value := aProbLagerZeit;
//    prcIU_LadisKunde.Parameters.ParamByName('@FTP_Verzeichnis').Value := aFTP_Verzeichnis;
//    prcIU_LadisKunde.Parameters.ParamByName('@PIistPAKz').Value := aPIistPAKz;
//    prcIU_LadisKunde.Parameters.ParamByName('@RabattProzent_Neu').Value := aRabattProzent_Neu;
//    prcIU_LadisKunde.Parameters.ParamByName('@KundeInformiert').Value := aKundeInformiert;
//    prcIU_LadisKunde.Parameters.ParamByName('@InterCompanyKz').Value := aInterCompanyKz;
//    prcIU_LadisKunde.Parameters.ParamByName('@CreatedByUser').Value := aCreatedByUser;
//    prcIU_LadisKunde.Parameters.ParamByName('@CreatedOnDate').Value := aCreatedOnDate;
//    prcIU_LadisKunde.Parameters.ParamByName('@UpdatedByUser').Value := aUpdatedByUser;
//    prcIU_LadisKunde.Parameters.ParamByName('@UpdatedOnDate').Value := aUpdatedOnDate;
//    prcIU_LadisKunde.Parameters.ParamByName('@FibuKundenNummer').Value := aFibuKundenNummer;
//    prcIU_LadisKunde.Parameters.ParamByName('@DruckPBNichtNotig').Value := aDruckPBNichtNotig;
//    prcIU_LadisKunde.Parameters.ParamByName('@Rechnungszeit').Value := aRechnungszeit;
//    prcIU_LadisKunde.Parameters.ParamByName('@FixParaPreisNr').Value := aFixParaPreisNr;
//    prcIU_LadisKunde.Parameters.ParamByName('@KeineGedruckteRg').Value := aKeineGedruckteRg;
    prcIU_LadisKunde.Parameters.ParamByName('@REC_ID').Value := aREC_ID;
    prcIU_LadisKunde.ExecProc;
    result := prcIU_LadisKunde.Parameters.ParamByName('@REC_ID').Value;
  except
    on E:Exception
    do raise ELadisException.Create('TLadisKundeData.SpeicherKunde -> '+E.Message);
    end;
end;

/// <summary>
/// Löscht den Kunden mit der aNummer aus der Tabelle "Kunden"
/// </summary>
class procedure TLadisKundeData.StaticLoescheKunde(aNummer: Integer);
var
  mLadisKundeData: TLadisKundeData;
begin
  mLadisKundeData := TLadisKundeData.Create(nil);
 try
   mLadisKundeData.LoescheKunde(aNummer);
 finally
   mLadisKundeData.Free;
 end;
end;

end.

