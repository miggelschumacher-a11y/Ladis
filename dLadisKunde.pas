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
    prcD_LadisKunde: TADOStoredProc;
    qrKundenOhneAktionVorStichtag: TADOQuery;
    procedure ConnBeforeConnect(Sender: TObject);
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fLadisKundeWhere: TStringlist;
    procedure PrepKundeWhereNummer;
    procedure PrepKundeWhereREC_ID;
  public
    /// <summary>
    /// Löscht den Kunden mit der aNummer aus der Tabelle "Kunden"
    /// </summary>
    procedure LoescheKunde(aNummer: Integer);
    procedure LadeAlleKunden;
    function LadeKunde(aREC_ID, aNummer: Integer): Boolean;
    function LadeKundeNr(aNummer: Integer): Boolean;
    function SpeicherKunde(aNummer, aKategorie_: integer; aLKuerzel, aFirma: string; const aZusatz1, aLStrasse, aLandKz, aPlz, aOrt, aPostfach, aPostfachPlz, aTelefon, aTelefax, aeMail, aABeMail, aRGeMail, aLieferadresse_Firma, aLieferadresse_Zusatz, aLieferadresse_Strasse, aLieferadresse_LandKz, aLieferadresse_Plz, aLieferadresse_Ort, aRechnungadresse_Firma, aRechnungadresse_Zusatz, aRechnungadresse_Strasse, aRechnungadresse_LandKz, aRechnungadresse_Plz, aRechnungadresse_Ort, aBerichtadresse_Firma, aBerichtadresse_Zusatz, aBerichtadresse_Strasse, aBerichtadresse_LandKz, aBerichtadresse_Plz, aBerichtadresse_Ort: string; aAenderungsdat: TDatetime; const aKonto, aBLZ, aBankname: string; aFormular: smallint; aKatalog, aBrief, aValoo: integer; const aVersion: string; aBinKuLiNralt, aPharmaFlag, aMailing1, aMailing2: integer; aMailDat1, aMailDat2, aAktion: TDatetime; const aSonstiges, aNotizen: string; aSonderkz1, aSonderkz2: integer; aSprache: smallint; const aInternet: string;
        aPreisKategorie, aSperrflag, aMwstkz, aRabattProzent_Alt: smallint; aSkontoTage, aSkontoProzent, aNettoTage: integer; const aLand, aRgLand, aBeLand, aLiLand, aUmstId, aFaktuNotizen, aPruefberichtNotizen, aProbeneingangNotizen, aBinKuLiNr, aZusatz2: string; aDeaktiviert: smallint; aPollenInfoDatum: TDatetime; aPBstempeln: smallint; const aKKuerzel, aKStrasse, aBerichtPdfEmail: string; aPbPdfStattPi: smallint; const aUmstIdAltern: string; aLetztesAusgabeDatum: TDatetime; aVermittler: integer; aKeinAi: smallint; const aFaktuNotizen2, aPaNotizen: string; aPartner, aProbLagerZeit: smallint; const aFTP_Verzeichnis: string; aPIistPAKz: smallint; aRabattProzent_Neu: real; const aKundeInformiert: string; aInterCompanyKz, aCreatedByUser: smallint; aCreatedOnDate: TDatetime; aUpdatedByUser: smallint; aUpdatedOnDate: TDatetime; aFibuKundenNummer: integer; aDruckPBNichtNotig, aRechnungszeit, aFixParaPreisNr, aKeineGedruckteRg: smallint; aREC_ID: integer = 0): Integer;
    function MakeKundeSql: string;
    /// <summary>
    /// Lädt alle Kunden, deren Nummer > 10 ist und, 
    /// die nicht "vorläufig" und nicht deaktviert sind
    /// und keine Probe oder Rechung ab dem 01.01.2025 haben
    /// </summary>
    function LadeKundenOhneAktionVorStichtag(aStichtag: TDateTime): Boolean;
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

function TLadisKundeData.LadeKunde(aREC_ID, aNummer: Integer): Boolean;
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  result := false;
  qrKunde.DisableControls;
  try
    qrKunde.Close;
    try
      qrKunde.Sql.Clear;
      qrKunde.Sql.Text := MakeKundeSql;
      qrKunde.Sql.AddStrings(fLadisKundeWhere);
      qrKunde.Prepared := true;

      mPara := qrKunde.Parameters.FindParam('REC_ID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aRec_ID;
      end;

      mPara := qrKunde.Parameters.FindParam('Nummer');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aNummer;
      end;

//      LadisSaveToFile(qrKunde.SQL);
      qrKunde.Open;
      result := not qrKunde.IsEmpty;
    except
      on E : Exception
      do raise Exception.CreateFmt('TKundeManager.LadeKunde'+#13#10+'%s',[E.Message]);
    end;
  finally
    qrKunde.EnableControls;
  end;
end;

/// <summary>
/// Lädt alle Kunden, deren Nummer > 10 ist und, 
/// die nicht "vorläufig" und nicht deaktviert sind
/// und keine Probe oder Rechung ab dem 01.01.2025 haben
/// </summary>
function TLadisKundeData.LadeKundenOhneAktionVorStichtag(aStichtag: TDateTime): Boolean;
begin
  try
    qrKundenOhneAktionVorStichtag.Close;
    qrKundenOhneAktionVorStichtag.Parameters.ParamValues['Stichtag1'] := aStichtag;
    qrKundenOhneAktionVorStichtag.Parameters.ParamValues['Stichtag2'] := aStichtag;
    qrKundenOhneAktionVorStichtag.Open;
    result := not qrKundenOhneAktionVorStichtag.IsEmpty;
  except
    on E:Exception
    do raise ELadisException.Create('TLadisKundeData.LadeKundenOhneAktionVorStichtag-> '+E.Message);
  end;
end;

function TLadisKundeData.LadeKundeNr(aNummer: Integer): Boolean;
begin
  fLadisKundeWhere.Clear;
  PrepKundeWhereNummer;
  result := LadeKunde(0, // Rec_ID
                      aNummer);
end;

/// <summary>
/// Löscht den Kunden mit der aNummer aus der Tabelle "Kunden"
/// </summary>
procedure TLadisKundeData.LoescheKunde(aNummer: Integer);
begin
  try
    prcD_LadisKunde.Parameters.Refresh;
    prcD_LadisKunde.Parameters.ParamByName('@KundeNr').Value := aNummer;
    prcD_LadisKunde.ExecProc;
  except
    on E:Exception
    do raise ELadisException.Create('TLadisKundeData.LoescheKunde-> '+E.Message);
  end;
end;

function TLadisKundeData.MakeKundeSql: string;
var
  mSQL : TStringlist;
begin
  mSQL := TStringlist.Create;
  try
    mSql.Add('select');
    mSQL.Add('Kunden.REC_ID');
    mSQL.Add(',Kunden.Nummer');
    mSQL.Add(',Kunden.Kategorie_');
    mSQL.Add(',Kunden.LKuerzel');
    mSQL.Add(',Kunden.Firma');
    mSQL.Add(',Kunden.Zusatz1');
    mSQL.Add(',Kunden.LStrasse');
    mSQL.Add(',Kunden.LandKz');
    mSQL.Add(',Kunden.Plz');
    mSQL.Add(',Kunden.Ort');
    mSQL.Add(',Kunden.Postfach');
    mSQL.Add(',Kunden.PostfachPlz');
    mSQL.Add(',Kunden.Telefon');
    mSQL.Add(',Kunden.Telefax');
    mSQL.Add(',Kunden.eMail');
    mSQL.Add(',Kunden.ABeMail');
    mSQL.Add(',Kunden.RGeMail');
    mSQL.Add(',Kunden.Lieferadresse_Firma');
    mSQL.Add(',Kunden.Lieferadresse_Zusatz');
    mSQL.Add(',Kunden.Lieferadresse_Strasse');
    mSQL.Add(',Kunden.Lieferadresse_LandKz');
    mSQL.Add(',Kunden.Lieferadresse_Plz');
    mSQL.Add(',Kunden.Lieferadresse_Ort');
    mSQL.Add(',Kunden.Rechnungadresse_Firma');
    mSQL.Add(',Kunden.Rechnungadresse_Zusatz');
    mSQL.Add(',Kunden.Rechnungadresse_Strasse');
    mSQL.Add(',Kunden.Rechnungadresse_LandKz');
    mSQL.Add(',Kunden.Rechnungadresse_Plz');
    mSQL.Add(',Kunden.Rechnungadresse_Ort');
    mSQL.Add(',Kunden.Berichtadresse_Firma');
    mSQL.Add(',Kunden.Berichtadresse_Zusatz');
    mSQL.Add(',Kunden.Berichtadresse_Strasse');
    mSQL.Add(',Kunden.Berichtadresse_LandKz');
    mSQL.Add(',Kunden.Berichtadresse_Plz');
    mSQL.Add(',Kunden.Berichtadresse_Ort');
    mSQL.Add(',Kunden.Aenderungsdat');
    mSQL.Add(',Kunden.Konto');
    mSQL.Add(',Kunden.BLZ');
    mSQL.Add(',Kunden.Bankname');
    mSQL.Add(',Kunden.Formular');
    mSQL.Add(',Kunden.Katalog');
    mSQL.Add(',Kunden.Brief');
    mSQL.Add(',Kunden.Valoo');
    mSQL.Add(',Kunden.Version');
    mSQL.Add(',Kunden.BinKuLiNralt');
    mSQL.Add(',Kunden.PharmaFlag');
    mSQL.Add(',Kunden.Mailing1');
    mSQL.Add(',Kunden.Mailing2');
    mSQL.Add(',Kunden.MailDat1');
    mSQL.Add(',Kunden.MailDat2');
    mSQL.Add(',Kunden.Aktion');
    mSQL.Add(',Kunden.Sonstiges');
    mSQL.Add(',Kunden.Notizen');
    mSQL.Add(',Kunden.Sonderkz1');
    mSQL.Add(',Kunden.Sonderkz2');
    mSQL.Add(',Kunden.Sprache');
    mSQL.Add(',Kunden.Internet');
    mSQL.Add(',Kunden.PreisKategorie');
    mSQL.Add(',Kunden.Sperrflag');
    mSQL.Add(',Kunden.Mwstkz');
    mSQL.Add(',Kunden.RabattProzent_Alt');
    mSQL.Add(',Kunden.SkontoTage');
    mSQL.Add(',Kunden.SkontoProzent');
    mSQL.Add(',Kunden.NettoTage');
    mSQL.Add(',Kunden.Land');
    mSQL.Add(',Kunden.RgLand');
    mSQL.Add(',Kunden.BeLand');
    mSQL.Add(',Kunden.LiLand');
    mSQL.Add(',Kunden.UmstId');
    mSQL.Add(',Kunden.FaktuNotizen');
    mSQL.Add(',Kunden.PruefberichtNotizen');
    mSQL.Add(',Kunden.ProbeneingangNotizen');
    mSQL.Add(',Kunden.BinKuLiNr');
    mSQL.Add(',Kunden.Zusatz2');
    mSQL.Add(',Kunden.Deaktiviert');
    mSQL.Add(',Kunden.PollenInfoDatum');
    mSQL.Add(',Kunden.PBstempeln');
    mSQL.Add(',Kunden.KKuerzel');
    mSQL.Add(',Kunden.KStrasse');
    mSQL.Add(',Kunden.BerichtPdfEmail');
    mSQL.Add(',Kunden.PbPdfStattPi');
    mSQL.Add(',Kunden.UmstIdAltern');
    mSQL.Add(',Kunden.LetztesAusgabeDatum');
    mSQL.Add(',Kunden.Vermittler');
    mSQL.Add(',Kunden.KeinAi');
    mSQL.Add(',Kunden.FaktuNotizen2');
    mSQL.Add(',Kunden.PaNotizen');
    mSQL.Add(',Kunden.Partner');
    mSQL.Add(',Kunden.ProbLagerZeit');
    mSQL.Add(',Kunden.FTP_Verzeichnis');
    mSQL.Add(',Kunden.PIistPAKz');
    mSQL.Add(',Kunden.RabattProzent_Neu');
    mSQL.Add(',Kunden.KundeInformiert');
    mSQL.Add(',Kunden.InterCompanyKz');
    mSQL.Add(',Kunden.CreatedByUser');
    mSQL.Add(',Kunden.CreatedOnDate');
    mSQL.Add(',Kunden.UpdatedByUser');
    mSQL.Add(',Kunden.UpdatedOnDate');
    mSQL.Add(',Kunden.FibuKundenNummer');
    mSQL.Add(',Kunden.DruckPBNichtNotig');
    mSQL.Add(',Kunden.Rechnungszeit');
    mSQL.Add(',Kunden.FixParaPreisNr');
    mSQL.Add(',Kunden.KeineGedruckteRg');
    mSQL.Add('from Kunden');
    mSQL.Add('where 1=1');
    result := mSQL.Text;
  finally
    mSQL.Free
  end;
end;

procedure TLadisKundeData.PrepKundeWhereNummer;
begin
  fLadisKundeWhere.Add('and Kunden.Nummer = :Nummer');
end;

procedure TLadisKundeData.PrepKundeWhereREC_ID;
begin
  fLadisKundeWhere.Add('and Kunden.Rec_ID = :Rec_ID');
end;

function TLadisKundeData.SpeicherKunde(aNummer, aKategorie_: integer; aLKuerzel, aFirma: string; const aZusatz1, aLStrasse, aLandKz, aPlz, aOrt, aPostfach, aPostfachPlz, aTelefon, aTelefax, aeMail, aABeMail, aRGeMail, aLieferadresse_Firma, aLieferadresse_Zusatz, aLieferadresse_Strasse, aLieferadresse_LandKz, aLieferadresse_Plz, aLieferadresse_Ort, aRechnungadresse_Firma, aRechnungadresse_Zusatz, aRechnungadresse_Strasse, aRechnungadresse_LandKz, aRechnungadresse_Plz, aRechnungadresse_Ort, aBerichtadresse_Firma, aBerichtadresse_Zusatz, aBerichtadresse_Strasse, aBerichtadresse_LandKz, aBerichtadresse_Plz, aBerichtadresse_Ort: string; aAenderungsdat: TDatetime; const aKonto, aBLZ, aBankname: string; aFormular: smallint; aKatalog, aBrief, aValoo: integer; const aVersion: string; aBinKuLiNralt, aPharmaFlag, aMailing1, aMailing2: integer; aMailDat1, aMailDat2, aAktion: TDatetime; const aSonstiges, aNotizen: string; aSonderkz1, aSonderkz2: integer; aSprache: smallint; const aInternet: string;
    aPreisKategorie, aSperrflag, aMwstkz, aRabattProzent_Alt: smallint; aSkontoTage, aSkontoProzent, aNettoTage: integer; const aLand, aRgLand, aBeLand, aLiLand, aUmstId, aFaktuNotizen, aPruefberichtNotizen, aProbeneingangNotizen, aBinKuLiNr, aZusatz2: string; aDeaktiviert: smallint; aPollenInfoDatum: TDatetime; aPBstempeln: smallint; const aKKuerzel, aKStrasse, aBerichtPdfEmail: string; aPbPdfStattPi: smallint; const aUmstIdAltern: string; aLetztesAusgabeDatum: TDatetime; aVermittler: integer; aKeinAi: smallint; const aFaktuNotizen2, aPaNotizen: string; aPartner, aProbLagerZeit: smallint; const aFTP_Verzeichnis: string; aPIistPAKz: smallint; aRabattProzent_Neu: real; const aKundeInformiert: string; aInterCompanyKz, aCreatedByUser: smallint; aCreatedOnDate: TDatetime; aUpdatedByUser: smallint; aUpdatedOnDate: TDatetime; aFibuKundenNummer: integer; aDruckPBNichtNotig, aRechnungszeit, aFixParaPreisNr, aKeineGedruckteRg: smallint; aREC_ID: integer = 0): Integer;
begin
  try
    prcIU_LadisKunde.Parameters.Refresh;
    prcIU_LadisKunde.Parameters.ParamByName('@REC_ID').Value := aREC_ID;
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
    prcIU_LadisKunde.ExecProc;
    result := prcIU_LadisKunde.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do raise ELadisException.Create('TLadisKundeData.SpeicherKunde -> '+E.Message);
    end;
end;

end.

