unit uKundeDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uBasisKunde;

type
  {{
  MS 21.01.2021
  Holt die Daten aus der Tabelle Kunden aus der LadisInSql-DB (Schema -> LadisInSql).
  Die Tabelle entspricht weitestgehend der Ladis-Struktur "KundenType".
  }
  TKundeDB = class(TBasisKunde)
  private
    procedure SetQueryFirma(aQuery: TADOQuery; const aFirma: string);
  protected
    procedure Init; override;
  public
    function LadeKunde(const aFirma: string): Boolean; overload;
    function LadeKunde(aOrder: TKundeOrderedBy; aDatasource: TDataSource = nil): Boolean; overload;
    class procedure StaticSucheKunde(const aConnectionString: string; aKundeNr: Integer); overload;
  end;


implementation

uses
  Typen;


{
***************************************************************************************************************************************************************************************************************************************************** TKundeDB *****************************************************************************************************************************************************************************************************************************************************
}
procedure TKundeDB.Init;
begin
  fKundeSelectSql.Add('SELECT');
  fKundeSelectSql.Add('REC_ID');
  fKundeSelectSql.Add(',Nummer');
  fKundeSelectSql.Add(',Kategorie_');
  fKundeSelectSql.Add(',LKuerzel');
  fKundeSelectSql.Add(',Firma');
  fKundeSelectSql.Add(',Zusatz1');
  fKundeSelectSql.Add(',LStrasse');
  fKundeSelectSql.Add(',LandKz');
  fKundeSelectSql.Add(',Plz');
  fKundeSelectSql.Add(',Ort');
  fKundeSelectSql.Add(',Postfach');
  fKundeSelectSql.Add(',PostfachPlz');
  fKundeSelectSql.Add(',Telefon');
  fKundeSelectSql.Add(',Telefax');
  fKundeSelectSql.Add(',eMail');
  fKundeSelectSql.Add(',ABeMail');
  fKundeSelectSql.Add(',RGeMail');
  fKundeSelectSql.Add(',Lieferadresse_Firma');
  fKundeSelectSql.Add(',Lieferadresse_Zusatz');
  fKundeSelectSql.Add(',Lieferadresse_Strasse');
  fKundeSelectSql.Add(',Lieferadresse_LandKz');
  fKundeSelectSql.Add(',Lieferadresse_Plz');
  fKundeSelectSql.Add(',Lieferadresse_Ort');
  fKundeSelectSql.Add(',Rechnungadresse_Firma');
  fKundeSelectSql.Add(',Rechnungadresse_Zusatz');
  fKundeSelectSql.Add(',Rechnungadresse_Strasse');
  fKundeSelectSql.Add(',Rechnungadresse_LandKz');
  fKundeSelectSql.Add(',Rechnungadresse_Plz');
  fKundeSelectSql.Add(',Rechnungadresse_Ort');
  fKundeSelectSql.Add(',Berichtadresse_Firma');
  fKundeSelectSql.Add(',Berichtadresse_Zusatz');
  fKundeSelectSql.Add(',Berichtadresse_Strasse');
  fKundeSelectSql.Add(',Berichtadresse_LandKz');
  fKundeSelectSql.Add(',Berichtadresse_Plz');
  fKundeSelectSql.Add(',Berichtadresse_Ort');
  fKundeSelectSql.Add(',Aenderungsdat');
  fKundeSelectSql.Add(',Konto');
  fKundeSelectSql.Add(',BLZ');
  fKundeSelectSql.Add(',Bankname');
  fKundeSelectSql.Add(',Formular');
  fKundeSelectSql.Add(',Katalog');
  fKundeSelectSql.Add(',Brief');
  fKundeSelectSql.Add(',Valoo');
  fKundeSelectSql.Add(',Version');
  fKundeSelectSql.Add(',BinKuLiNralt');
  fKundeSelectSql.Add(',PharmaFlag');
  fKundeSelectSql.Add(',Mailing1');
  fKundeSelectSql.Add(',Mailing2');
  fKundeSelectSql.Add(',MailDat1');
  fKundeSelectSql.Add(',MailDat2');
  fKundeSelectSql.Add(',Aktion');
  fKundeSelectSql.Add(',Sonstiges');
  fKundeSelectSql.Add(',Notizen');
  fKundeSelectSql.Add(',Sonderkz1');
  fKundeSelectSql.Add(',Sonderkz2');
  fKundeSelectSql.Add(',Sprache');
  fKundeSelectSql.Add(',Internet');
  fKundeSelectSql.Add(',PreisKategorie');
  fKundeSelectSql.Add(',Sperrflag');
  fKundeSelectSql.Add(',Mwstkz');
  fKundeSelectSql.Add(',RabattProzent_Alt');
  fKundeSelectSql.Add(',SkontoTage');
  fKundeSelectSql.Add(',SkontoProzent');
  fKundeSelectSql.Add(',NettoTage');
  fKundeSelectSql.Add(',Land');
  fKundeSelectSql.Add(',RgLand');
  fKundeSelectSql.Add(',BeLand');
  fKundeSelectSql.Add(',LiLand');
  fKundeSelectSql.Add(',UmstId');
  fKundeSelectSql.Add(',FaktuNotizen');
  fKundeSelectSql.Add(',PruefberichtNotizen');
  fKundeSelectSql.Add(',ProbeneingangNotizen');
  fKundeSelectSql.Add(',BinKuLiNr');
  fKundeSelectSql.Add(',Zusatz2');
  fKundeSelectSql.Add(',Deaktiviert');
  fKundeSelectSql.Add(',PollenInfoDatum');
  fKundeSelectSql.Add(',PBstempeln');
  fKundeSelectSql.Add(',KKuerzel');
  fKundeSelectSql.Add(',KStrasse');
  fKundeSelectSql.Add(',BerichtPdfEmail');
  fKundeSelectSql.Add(',PbPdfStattPi');
  fKundeSelectSql.Add(',UmstIdAltern');
  fKundeSelectSql.Add(',LetztesAusgabeDatum');
  fKundeSelectSql.Add(',Vermittler');
  fKundeSelectSql.Add(',KeinAi');
  fKundeSelectSql.Add(',FaktuNotizen2');
  fKundeSelectSql.Add(',PaNotizen');
  fKundeSelectSql.Add(',Partner');
  fKundeSelectSql.Add(',ProbLagerZeit');
  fKundeSelectSql.Add(',FTP_Verzeichnis');
  fKundeSelectSql.Add(',PIistPAKz');
  fKundeSelectSql.Add(',RabattProzent_Neu');
  fKundeSelectSql.Add(',KundeInformiert');
  fKundeSelectSql.Add(',InterCompanyKz');
  fKundeSelectSql.Add(',CreatedByUser');
  fKundeSelectSql.Add(',CreatedOnDate');
  fKundeSelectSql.Add(',UpdatedByUser');
  fKundeSelectSql.Add(',UpdatedOnDate');
  fKundeSelectSql.Add(',FibuKundenNummer');
  fKundeSelectSql.Add(',DruckPBNichtNotig');
  fKundeSelectSql.Add(',Rechnungszeit');
  fKundeSelectSql.Add('FROM kunden');
  fKundeSelectSql.Add('where 1=1');
end;

function TKundeDB.LadeKunde(const aFirma: string): Boolean;
begin
  fKundeSelectQuery.SQL.Clear;
  fKundeSelectQuery.SQL.AddStrings(fKundeSelectSql);
  SetQueryFirma(fKundeSelectQuery, aFirma);
  fKundeSelectQuery.Open;
  result := not fKundeSelectQuery.IsEmpty;
  PostMessage(MsgWin,cOnKundeSelected,Integer(fKundeSelectQuery),0);
  Application.ProcessMessages;
end;

function TKundeDB.LadeKunde(aOrder: TKundeOrderedBy; aDatasource: TDataSource = nil): Boolean;
begin
  if Assigned(aDatasource)then
    aDatasource.DataSet := fKundeSelectQuery;
  fKundeSelectQuery.SQL.Clear;
  fKundeSelectQuery.SQL.AddStrings(fKundeSelectSql);

  if (aOrder = TKundeOrderedBy.kobFirma) then
    fKundeSelectQuery.SQL.Add('order by Firma')
  else if (aOrder = TKundeOrderedBy.kobNummer) then
    fKundeSelectQuery.SQL.Add('order by Nummer');

  fKundeSelectQuery.Open;
  result := not fKundeSelectQuery.IsEmpty;
end;

procedure TKundeDB.SetQueryFirma(aQuery: TADOQuery; const aFirma: string);
begin
  aQuery.SQL.Add('and Firma = :Firma');
  aQuery.Parameters.ParamByName('Firma').DataType := ftString;
  aQuery.Parameters.ParamByName('Firma').Direction := pdInput;
  aQuery.Parameters.ParamByName('Firma').Value := aFirma;
end;

class procedure TKundeDB.StaticSucheKunde(const aConnectionString: string; aKundeNr: Integer);
var
  mKundeDB : TKundeDB;
begin
  mKundeDB := TKundeDB.Create(aConnectionString);
  try
    mKundeDB.SucheKunde(aKundeNr);
  finally
    mKundeDB.Free;
  end;
end;



end.
