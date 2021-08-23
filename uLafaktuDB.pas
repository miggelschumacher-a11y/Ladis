unit uLafaktuDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uAuftragKopf, uRechnung, uGutschrift, Typen, uAuftragPos, uLafaktu;

type
  TLafaktuDB = class(TInterfacedObject)
  private
    fIU_AuftragKopf: TADOStoredProc;
    fQR_AuftragKopf: TADOQuery;
    fQR_AuftragPos: TADOQuery;
    fUI_AuftragPos: TADOStoredProc;
    fAdoConnection: TAdoConnection;
    fSelectKopfSql: TStringList;
    fSelectPosSql: TStringList;
    fWhereKopfSql: TStringList;
    fWherePosSql: TStringList;
    procedure AuftragKopfBeforePost(aDataset: TDataSet);
    procedure AuftragPosBeforePost(aDataset: TDataSet);
    function SaveAuftragKopf(aFakturBelegKopf: IFakturBelegKopf; aID: Integer = 0): Integer;
    function SaveAuftragKopfPrim(aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: integer; aBestellDat: Tdatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: integer; aRechDat: TDateTime; const aRechnungNummer:
        string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: integer; aSkontoProzent: extended; aNettoTage: integer; aSkontoZiel: TDateTime; aSkontoAbzug: int64; aNettoZiel: TDateTime; aErledigt, aFibuFertig: integer; const aKuName3: string; aSprache, aMwstKz, aPaList01,
        aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20: integer; const aUmstId: string; aAltRgKopf: integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: integer; aID: integer = 0): Integer;
    function SaveAuftragPos(aAuftragKopfNummer: Integer; aAuftragPos: TAuftragPos; aBelegArt: Char; aID: Integer = 0): Integer;
    function SaveAuftragPosPrim(aAuftragKopfNummer, aBelegNr, aPos: Integer; aBelegArt: char; aLaNummer: integer; const aBezeichnung: string; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto: extended; aMwstKz: integer; aGesamtBrutto: extended; const aEinheit: string; aBemerkungKennz: integer; aRabattProzent: extended; aBiodataArbeit_, aPaketFlag: integer; const aStrukturKey: string; aEinzelUsd, aGesamtUsd: extended; aStatus: TLafaktuStatus; aUlfd: integer; aID: integer = 0): Integer;
    procedure PrepNummerKopfWhere;
    procedure PrepPosWhere;
    procedure PrepNummerPosWhere;
    procedure PrepUlfdPosWhere;
    procedure PrepSelectKopfSql;
    procedure PrepSelectPosSql;
  public
    constructor Create(const aConnectionString: string);
    destructor Destroy; override;
    function SaveGutPos(aAuftragKopfNummer: Integer; aAuftragPos: TAuftragPos; aID: Integer = 0): Integer;
    function SaveRgPos(aAuftragKopfNummer: Integer; aAuftragPos: TAuftragPos; aID: Integer = 0): Integer;
    function SaveGutKopf(aGutschriftKopf: TGutschriftKopf): Integer;
    function SaveRgKopf(aRechnungKopf: TRechnungKopf): Integer;
    function LadeKopf(aNummer: Integer): Integer;
    //1 Laedt alle Positionen eines Beleg-Kopfes
    function LadePos(aNummer, aUlfd: Integer): Boolean;
    class function StaticLaden(const aConnectionString: string; aNummer: Integer): Int64; static;
    function LadeKopfDaten(aQuery: TADOQuery; aNummer: int64): Boolean;
    function LadePosDaten(aQuery: TADOQuery; aNummer: int64; aUlfd, aPos: Integer): Boolean;
    property AdoConnection: TAdoConnection read fAdoConnection;
    property QR_AuftragPos: TADOQuery read fQR_AuftragPos;
  end;


implementation


uses Sonstig, uException, Calls;
{
**************************************************************************************************************************************************************************************************************************************************** TLafaktuDB ****************************************************************************************************************************************************************************************************************************************************
}
constructor TLafaktuDB.Create(const aConnectionString: string);
begin
  inherited Create;
  fAdoConnection := TAdoConnection.Create(nil);
  fAdoConnection.ConnectionString := aConnectionString;
  fAdoConnection.LoginPrompt := false;

  fIU_AuftragKopf := TADOStoredProc.Create(nil);
  fIU_AuftragKopf.ProcedureName := 'prcIU_FakturKopf';
  fIU_AuftragKopf.Connection := fAdoConnection;
  fIU_AuftragKopf.Prepared := true;
  fIU_AuftragKopf.Parameters.Refresh;

  fUI_AuftragPos := TADOStoredProc.Create(nil);
  fUI_AuftragPos.ProcedureName := 'prcIU_FakturPos';
  fUI_AuftragPos.Connection := fAdoConnection;
  fUI_AuftragPos.Prepared := true;
  fUI_AuftragPos.Parameters.Refresh;

  fQR_AuftragKopf := TADOQuery.Create(nil);
  fQR_AuftragKopf.Connection := fAdoConnection;
  fQR_AuftragKopf.Prepared := true;
  fQR_AuftragKopf.BeforePost := AuftragKopfBeforePost;

  fQR_AuftragPos := TADOQuery.Create(nil);
  fQR_AuftragPos.Connection := fAdoConnection;
  fQR_AuftragPos.Prepared := true;
  fQR_AuftragPos.BeforePost := AuftragPosBeforePost;
  fSelectKopfSql := TStringList.Create();
  fWhereKopfSql := TStringList.Create();
  fSelectPosSql := TStringList.Create();
  fWherePosSql := TStringList.Create();
end;

destructor TLafaktuDB.Destroy;
begin
  FreeAndNil(fWherePosSql);
  FreeAndNil(fSelectPosSql);
  FreeAndNil(fWhereKopfSql);
  FreeAndNil(fSelectKopfSql);
  FreeAndNil(fAdoConnection);
  FreeAndNil(fQR_AuftragPos);
  FreeAndNil(fQR_AuftragKopf);
  FreeAndNil(fUI_AuftragPos);
  FreeAndNil(fIU_AuftragKopf);
  inherited Destroy;
end;

procedure TLafaktuDB.AuftragKopfBeforePost(aDataset: TDataSet);
begin
  raise EStill.Create;
end;

procedure TLafaktuDB.AuftragPosBeforePost(aDataset: TDataSet);
begin
  raise EStill.Create;
end;

function TLafaktuDB.LadeKopf(aNummer: Integer): Integer;
begin
  fWhereKopfSql.Clear;
  PrepNummerKopfWhere;
  if LadeKopfDaten(fQR_AuftragKopf, aNummer)
  then result := fQR_AuftragKopf.FieldByName('REC_ID').AsInteger
  else result := 0;
end;

function TLafaktuDB.LadeKopfDaten(aQuery: TADOQuery; aNummer: int64): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Sql.Clear;
      PrepSelectKopfSql;
      aQuery.Sql.AddStrings(fSelectKopfSql);
      aQuery.Sql.AddStrings(fWhereKopfSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('Nummer');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aNummer;
      end;

      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E : Exception do
        raise Exception.CreateFmt('TLafaktuDB.LadeKopfDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

//1 Laedt alle Positionen eines Beleg-Kopfes
function TLafaktuDB.LadePos(aNummer, aUlfd: Integer): Boolean;
begin
  fWherePosSql.Clear;
  PrepNummerPosWhere;
  PrepUlfdPosWhere;
  result := LadePosDaten(fQR_AuftragPos, aNummer, aUlfd, -1);
end;

function TLafaktuDB.LadePosDaten(aQuery: TADOQuery; aNummer: int64; aUlfd, aPos: Integer): Boolean;
var
  mPara : TParameter;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Sql.Clear;
      PrepSelectPosSql;
      aQuery.Sql.AddStrings(fSelectPosSql);
      aQuery.Sql.AddStrings(fWherePosSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('Nummer');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aNummer;
      end;//if

      mPara := aQuery.Parameters.FindParam('Ulfd');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aUlfd;
      end;//if

      mPara := aQuery.Parameters.FindParam('Pos');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aPos;
      end;//if

      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E : Exception do
        raise Exception.CreateFmt('TLafaktuDB.LadePosDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

procedure TLafaktuDB.PrepNummerKopfWhere;
begin
  fWhereKopfSql.Add('and Nummer = :Nummer');
end;

procedure TLafaktuDB.PrepNummerPosWhere;
begin
  fWherePosSql.Add('and BelegNr = :Nummer');
end;

procedure TLafaktuDB.PrepPosWhere;
begin
  fWherePosSql.Add('and Pos = :Pos');
end;

procedure TLafaktuDB.PrepSelectKopfSql;
begin
  fSelectKopfSql.Clear;
  fSelectKopfSql.Add('SELECT');
  fSelectKopfSql.Add(' REC_ID');
  fSelectKopfSql.Add(',Nummer');
  fSelectKopfSql.Add(',RechGut');
  fSelectKopfSql.Add(',Kuerzel');
  fSelectKopfSql.Add(',Aenderungsdat');
  fSelectKopfSql.Add(',KuNummer');
  fSelectKopfSql.Add(',KuName1');
  fSelectKopfSql.Add(',KuName2');
  fSelectKopfSql.Add(',KuStrasse');
  fSelectKopfSql.Add(',KuOrt');
  fSelectKopfSql.Add(',KuTelefon');
  fSelectKopfSql.Add(',LiNummer');
  fSelectKopfSql.Add(',LiName1');
  fSelectKopfSql.Add(',LiName2');
  fSelectKopfSql.Add(',LiStrasse');
  fSelectKopfSql.Add(',LiOrt');
  fSelectKopfSql.Add(',LiBemerk');
  fSelectKopfSql.Add(',KuLand');
  fSelectKopfSql.Add(',PreisTabelle');
  fSelectKopfSql.Add(',BestellDat');
  fSelectKopfSql.Add(',BestellName');
  fSelectKopfSql.Add(',BestellZeichen');
  fSelectKopfSql.Add(',UnserZeichen');
  fSelectKopfSql.Add(',Termin');
  fSelectKopfSql.Add(',Fusstext');
  fSelectKopfSql.Add(',RechnungFlag');
  fSelectKopfSql.Add(',RechDat');
  fSelectKopfSql.Add(',RechnungNummer');
  fSelectKopfSql.Add(',RechnungNetto0');
  fSelectKopfSql.Add(',RechnungNetto1');
  fSelectKopfSql.Add(',RechnungNetto2');
  fSelectKopfSql.Add(',RechnungNetto3');
  fSelectKopfSql.Add(',RechnungMwst1');
  fSelectKopfSql.Add(',RechnungMwst2');
  fSelectKopfSql.Add(',RechnungMwst3');
  fSelectKopfSql.Add(',RechnungBrutto1');
  fSelectKopfSql.Add(',RechnungBrutto2');
  fSelectKopfSql.Add(',RechnungBrutto3');
  fSelectKopfSql.Add(',RechnungMwstSatz1');
  fSelectKopfSql.Add(',RechnungMwstSatz2');
  fSelectKopfSql.Add(',RechnungMwstSatz3');
  fSelectKopfSql.Add(',Endbetrag');
  fSelectKopfSql.Add(',SkontoTage');
  fSelectKopfSql.Add(',SkontoProzent');
  fSelectKopfSql.Add(',NettoTage');
  fSelectKopfSql.Add(',SkontoZiel');
  fSelectKopfSql.Add(',SkontoAbzug');
  fSelectKopfSql.Add(',NettoZiel');
  fSelectKopfSql.Add(',Erledigt');
  fSelectKopfSql.Add(',FibuFertig');
  fSelectKopfSql.Add(',KuName3');
  fSelectKopfSql.Add(',Sprache');
  fSelectKopfSql.Add(',MwstKz');
  fSelectKopfSql.Add(',PaList01');
  fSelectKopfSql.Add(',PaList02');
  fSelectKopfSql.Add(',PaList03');
  fSelectKopfSql.Add(',PaList04');
  fSelectKopfSql.Add(',PaList05');
  fSelectKopfSql.Add(',PaList06');
  fSelectKopfSql.Add(',PaList07');
  fSelectKopfSql.Add(',PaList08');
  fSelectKopfSql.Add(',PaList09');
  fSelectKopfSql.Add(',PaList10');
  fSelectKopfSql.Add(',PaList11');
  fSelectKopfSql.Add(',PaList12');
  fSelectKopfSql.Add(',PaList13');
  fSelectKopfSql.Add(',PaList14');
  fSelectKopfSql.Add(',PaList15');
  fSelectKopfSql.Add(',PaList16');
  fSelectKopfSql.Add(',PaList17');
  fSelectKopfSql.Add(',PaList18');
  fSelectKopfSql.Add(',PaList19');
  fSelectKopfSql.Add(',PaList20');
  fSelectKopfSql.Add(',UmstId');
  fSelectKopfSql.Add(',AltRgKopf');
  fSelectKopfSql.Add(',LeistVonDat');
  fSelectKopfSql.Add(',LeistBisDat');
  fSelectKopfSql.Add(',UsdEurKurs');
  fSelectKopfSql.Add(',UsdEndbetrag');
  fSelectKopfSql.Add(',SammelKz');
  fSelectKopfSql.Add(',SammelRgNr');
  fSelectKopfSql.Add('FROM FakturKopf_V');
  fSelectKopfSql.Add('where 1=1');
end;

procedure TLafaktuDB.PrepSelectPosSql;
begin
  fSelectPosSql.Clear;
  fSelectPosSql.Add('SELECT REC_ID');
  fSelectPosSql.Add(',BelegNr');
  fSelectPosSql.Add(',Pos');
  fSelectPosSql.Add(',BelegArt');
  fSelectPosSql.Add(',LaNummer');
  fSelectPosSql.Add(',Bezeichnung');
  fSelectPosSql.Add(',Menge');
  fSelectPosSql.Add(',Einzelpreis');
  fSelectPosSql.Add(',RabattPreis');
  fSelectPosSql.Add(',GesamtNetto');
  fSelectPosSql.Add(',MwstKz');
  fSelectPosSql.Add(',GesamtBrutto');
  fSelectPosSql.Add(',Einheit');
  fSelectPosSql.Add(',BemerkungKennz');
  fSelectPosSql.Add(',RabattProzent');
  fSelectPosSql.Add(',BiodataArbeit_');
  fSelectPosSql.Add(',PaketFlag');
  fSelectPosSql.Add(',StrukturKey');
  fSelectPosSql.Add(',EinzelUsd');
  fSelectPosSql.Add(',GesamtUsd');
  fSelectPosSql.Add(',Status');
  fSelectPosSql.Add(',Ulfd');
  fSelectPosSql.Add('FROM FakturPos_V');
  fSelectPosSql.Add('where 1=1');
end;

procedure TLafaktuDB.PrepUlfdPosWhere;
begin
  fWherePosSql.Add('and Ulfd = :Ulfd');
end;

function TLafaktuDB.SaveAuftragKopf(aFakturBelegKopf: IFakturBelegKopf; aID: Integer = 0): Integer;
var
  mBestellDatum : TDateTime;
  mBelegDatum : TDateTime;
  mSkontoZiel : TDateTime;
  mNettoZiel : TDateTime;
  mLeistVonDat : TDateTime;
  mLeistBisDat: TDateTime;
begin
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.BestellDat),mBestellDatum);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.RechDat),mBelegDatum);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.SkontoZiel),mSkontoZiel);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.NettoZiel),mNettoZiel);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.LeistVonDat),mLeistVonDat);
  TryStrToDate(DatumStri(aFakturBelegKopf.LadisAuftrag.LeistBisDat),mLeistBisDat);

  SaveAuftragKopfPrim(aFakturBelegKopf.LadisAuftrag.Nummer,
                      aFakturBelegKopf.BelegTyp,
                      Strip(aFakturBelegKopf.LadisAuftrag.Kuerzel),
                      aFakturBelegKopf.LadisAuftrag.Aenderungsdat,
                      aFakturBelegKopf.LadisAuftrag.KuNummer,
                      Strip(aFakturBelegKopf.LadisAuftrag.KuName1),
                      Strip(aFakturBelegKopf.LadisAuftrag.KuName2),
                      Strip(aFakturBelegKopf.LadisAuftrag.KuStrasse),
                      Strip(aFakturBelegKopf.LadisAuftrag.KuOrt),
                      Strip(aFakturBelegKopf.LadisAuftrag.KuTelefon),
                      aFakturBelegKopf.LadisAuftrag.LiNummer,
                      Strip(aFakturBelegKopf.LadisAuftrag.LiName1),
                      Strip(aFakturBelegKopf.LadisAuftrag.LiName2),
                      Strip(aFakturBelegKopf.LadisAuftrag.LiStrasse),
                      Strip(aFakturBelegKopf.LadisAuftrag.LiOrt),
                      Strip(aFakturBelegKopf.LadisAuftrag.LiBemerk),
                      Strip(aFakturBelegKopf.LadisAuftrag.KuLand),
                      aFakturBelegKopf.LadisAuftrag.PreisTabelle,
                      mBestellDatum,
                      Strip(aFakturBelegKopf.LadisAuftrag.BestellName),
                      Strip(aFakturBelegKopf.LadisAuftrag.BestellZeichen),
                      Strip(aFakturBelegKopf.LadisAuftrag.UnserZeichen),
                      Strip(aFakturBelegKopf.LadisAuftrag.Termin),
                      Strip(aFakturBelegKopf.LadisAuftrag.FussText),
                      aFakturBelegKopf.LadisAuftrag.RechnungFlag,
                      mBelegDatum,
                      Strip(aFakturBelegKopf.LadisAuftrag.RechnungNummer),
                      aFakturBelegKopf.LadisAuftrag.RechnungNetto[0],
                      aFakturBelegKopf.LadisAuftrag.RechnungNetto[1],
                      aFakturBelegKopf.LadisAuftrag.RechnungNetto[2],
                      aFakturBelegKopf.LadisAuftrag.RechnungNetto[3],
                      aFakturBelegKopf.LadisAuftrag.RechnungMwst[1],
                      aFakturBelegKopf.LadisAuftrag.RechnungMwst[2],
                      aFakturBelegKopf.LadisAuftrag.RechnungMwst[3],
                      aFakturBelegKopf.LadisAuftrag.RechnungBrutto[1],
                      aFakturBelegKopf.LadisAuftrag.RechnungBrutto[2],
                      aFakturBelegKopf.LadisAuftrag.RechnungBrutto[3],
                      aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[1],
                      aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[2],
                      aFakturBelegKopf.LadisAuftrag.RechnungMwstSatz[3],
                      aFakturBelegKopf.LadisAuftrag.Endbetrag,
                      aFakturBelegKopf.LadisAuftrag.SkontoTage,
                      aFakturBelegKopf.LadisAuftrag.SkontoProzent,
                      aFakturBelegKopf.LadisAuftrag.NettoTage,
                      mSkontoZiel,
                      aFakturBelegKopf.LadisAuftrag.SkontoAbzug,
                      mNettoZiel,
                      aFakturBelegKopf.LadisAuftrag.Erledigt,
                      aFakturBelegKopf.LadisAuftrag.FibuFertig,
                      Strip(aFakturBelegKopf.LadisAuftrag.KuName3),
                      aFakturBelegKopf.LadisAuftrag.Sprache,
                      aFakturBelegKopf.LadisAuftrag.MwstKz,
                      aFakturBelegKopf.LadisAuftrag.PaList[1],
                      aFakturBelegKopf.LadisAuftrag.PaList[2],
                      aFakturBelegKopf.LadisAuftrag.PaList[3],
                      aFakturBelegKopf.LadisAuftrag.PaList[4],
                      aFakturBelegKopf.LadisAuftrag.PaList[5],
                      aFakturBelegKopf.LadisAuftrag.PaList[6],
                      aFakturBelegKopf.LadisAuftrag.PaList[7],
                      aFakturBelegKopf.LadisAuftrag.PaList[8],
                      aFakturBelegKopf.LadisAuftrag.PaList[9],
                      aFakturBelegKopf.LadisAuftrag.PaList[10],
                      aFakturBelegKopf.LadisAuftrag.PaList[11],
                      aFakturBelegKopf.LadisAuftrag.PaList[12],
                      aFakturBelegKopf.LadisAuftrag.PaList[13],
                      aFakturBelegKopf.LadisAuftrag.PaList[14],
                      aFakturBelegKopf.LadisAuftrag.PaList[15],
                      aFakturBelegKopf.LadisAuftrag.PaList[16],
                      aFakturBelegKopf.LadisAuftrag.PaList[17],
                      aFakturBelegKopf.LadisAuftrag.PaList[18],
                      aFakturBelegKopf.LadisAuftrag.PaList[19],
                      aFakturBelegKopf.LadisAuftrag.PaList[20],
                      Strip(aFakturBelegKopf.LadisAuftrag.UmstId),
                      aFakturBelegKopf.LadisAuftrag.AltRgKopf,
                      mLeistVonDat,
                      mLeistBisDat,
                      aFakturBelegKopf.LadisAuftrag.UsdEurKurs,
                      aFakturBelegKopf.LadisAuftrag.UsdEndbetrag,
                      aFakturBelegKopf.LadisAuftrag.SammelKz,
                      aFakturBelegKopf.LadisAuftrag.SammelRgNr,
                      aID);
end;

function TLafaktuDB.SaveAuftragKopfPrim(aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: integer; aBestellDat: Tdatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: integer; aRechDat: TDateTime; const
    aRechnungNummer: string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: integer; aSkontoProzent: extended; aNettoTage: integer; aSkontoZiel: TDateTime; aSkontoAbzug: int64; aNettoZiel: TDateTime; aErledigt, aFibuFertig: integer; const aKuName3: string; aSprache, aMwstKz,
    aPaList01, aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20: integer; const aUmstId: string; aAltRgKopf: integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: integer; aID: integer = 0): Integer;
begin
  fIU_AuftragKopf.Parameters.ParamByName('@RecID').Value := aID;
  fIU_AuftragKopf.Parameters.ParamByName('@Nummer').Value := aNummer;
  fIU_AuftragKopf.Parameters.ParamByName('@RechGut').Value := aRechGut;
  fIU_AuftragKopf.Parameters.ParamByName('@Kuerzel').Value := aKuerzel;
  fIU_AuftragKopf.Parameters.ParamByName('@Aenderungsdat').Value := aAenderungsdat;
  fIU_AuftragKopf.Parameters.ParamByName('@KuNummer').Value := aKuNummer;
  fIU_AuftragKopf.Parameters.ParamByName('@KuName1').Value := aKuName1;
  fIU_AuftragKopf.Parameters.ParamByName('@KuName2').Value := aKuName2;
  fIU_AuftragKopf.Parameters.ParamByName('@KuStrasse').Value := aKuStrasse;
  fIU_AuftragKopf.Parameters.ParamByName('@KuOrt').Value := aKuOrt;
  fIU_AuftragKopf.Parameters.ParamByName('@KuTelefon').Value := aKuTelefon;
  fIU_AuftragKopf.Parameters.ParamByName('@LiNummer').Value := aLiNummer;
  fIU_AuftragKopf.Parameters.ParamByName('@LiName1').Value := aLiName1;
  fIU_AuftragKopf.Parameters.ParamByName('@LiName2').Value := aLiName2;
  fIU_AuftragKopf.Parameters.ParamByName('@LiStrasse').Value := aLiStrasse;
  fIU_AuftragKopf.Parameters.ParamByName('@LiOrt').Value := aLiOrt;
  fIU_AuftragKopf.Parameters.ParamByName('@LiBemerk').Value := aLiBemerk;
  fIU_AuftragKopf.Parameters.ParamByName('@KuLand').Value := aKuLand;
  fIU_AuftragKopf.Parameters.ParamByName('@PreisTabelle').Value := aPreisTabelle;
  fIU_AuftragKopf.Parameters.ParamByName('@BestellDat').Value := aBestellDat;
  fIU_AuftragKopf.Parameters.ParamByName('@BestellName').Value := aBestellName;
  fIU_AuftragKopf.Parameters.ParamByName('@BestellZeichen').Value := aBestellZeichen;
  fIU_AuftragKopf.Parameters.ParamByName('@UnserZeichen').Value := aUnserZeichen;
  fIU_AuftragKopf.Parameters.ParamByName('@Termin').Value := aTermin;
  fIU_AuftragKopf.Parameters.ParamByName('@Fusstext').Value := aFusstext;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungFlag').Value := aRechnungFlag;
  fIU_AuftragKopf.Parameters.ParamByName('@RechDat').Value := aRechDat;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungNummer').Value := aRechnungNummer;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungNetto0').Value := aRechnungNetto0;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungNetto1').Value := aRechnungNetto1;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungNetto2').Value := aRechnungNetto2;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungNetto3').Value := aRechnungNetto3;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungMwst1').Value := aRechnungMwst1;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungMwst2').Value := aRechnungMwst2;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungMwst3').Value := aRechnungMwst3;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungBrutto1').Value := aRechnungBrutto1;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungBrutto2').Value := aRechnungBrutto2;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungBrutto3').Value := aRechnungBrutto3;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungMwstSatz1').Value := aRechnungMwst1;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungMwstSatz2').Value := aRechnungMwst2;
  fIU_AuftragKopf.Parameters.ParamByName('@RechnungMwstSatz3').Value := aRechnungMwst3;
  fIU_AuftragKopf.Parameters.ParamByName('@Endbetrag').Value := aEndbetrag;
  fIU_AuftragKopf.Parameters.ParamByName('@SkontoTage').Value := aSkontoTage;
  fIU_AuftragKopf.Parameters.ParamByName('@SkontoProzent').Value := aSkontoProzent;
  fIU_AuftragKopf.Parameters.ParamByName('@NettoTage').Value := aNettoTage;
  fIU_AuftragKopf.Parameters.ParamByName('@SkontoZiel').Value := aSkontoZiel;
  fIU_AuftragKopf.Parameters.ParamByName('@SkontoAbzug').Value := aSkontoAbzug;
  fIU_AuftragKopf.Parameters.ParamByName('@NettoZiel').Value := aNettoZiel;
  fIU_AuftragKopf.Parameters.ParamByName('@Erledigt').Value := aErledigt;
  fIU_AuftragKopf.Parameters.ParamByName('@FibuFertig').Value := aFibuFertig;
  fIU_AuftragKopf.Parameters.ParamByName('@KuName3').Value := aKuName3;
  fIU_AuftragKopf.Parameters.ParamByName('@Sprache').Value := aSprache;
  fIU_AuftragKopf.Parameters.ParamByName('@MwstKz').Value := aMwstKz;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList01').Value := aPaList01;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList02').Value := aPaList02;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList03').Value := aPaList03;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList04').Value := aPaList04;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList05').Value := aPaList05;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList06').Value := aPaList06;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList07').Value := aPaList07;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList08').Value := aPaList08;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList09').Value := aPaList09;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList10').Value := aPaList10;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList11').Value := aPaList11;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList12').Value := aPaList12;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList13').Value := aPaList13;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList14').Value := aPaList14;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList15').Value := aPaList15;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList16').Value := aPaList16;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList17').Value := aPaList17;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList18').Value := aPaList18;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList19').Value := aPaList19;
  fIU_AuftragKopf.Parameters.ParamByName('@PaList20').Value := aPaList20;
  fIU_AuftragKopf.Parameters.ParamByName('@UmstId').Value := aUmstId;
  fIU_AuftragKopf.Parameters.ParamByName('@AltRgKopf').Value := aAltRgKopf;
  fIU_AuftragKopf.Parameters.ParamByName('@LeistVonDat').Value := aLeistVonDat;
  fIU_AuftragKopf.Parameters.ParamByName('@LeistBisDat').Value := aLeistBisDat;
  fIU_AuftragKopf.Parameters.ParamByName('@UsdEurKurs').Value := aUsdEurKurs;
  fIU_AuftragKopf.Parameters.ParamByName('@UsdEndbetrag').Value := aUsdEndbetrag;
  fIU_AuftragKopf.Parameters.ParamByName('@SammelKz').Value := aSammelKz;
  fIU_AuftragKopf.Parameters.ParamByName('@SammelRgNr').Value := aSammelRgNr;
  try
    fIU_AuftragKopf.ExecProc;
  except
    on E : Exception do
      raise ELafaktu.Create('TLafaktuDB.SaveAuftragKopfPrim' + #13#10 + E.Message);
  end;
  result := fIU_AuftragKopf.Parameters.ParamByName('@ReturnID').Value;
end;

function TLafaktuDB.SaveAuftragPos(aAuftragKopfNummer: Integer; aAuftragPos: TAuftragPos; aBelegArt: Char; aID: Integer = 0): Integer;
begin
  result := SaveAuftragPosPrim(aAuftragKopfNummer,
                               aAuftragKopfNummer, //aBelegNr
                               aAuftragPos.PosIndex,
                               aBelegArt,
                               aAuftragPos.LadisAuftragPos.LaNummer, // aLaNummer: integer;
                               Strip(aAuftragPos.LadisAuftragPos.Bezeichnung),
                               aAuftragPos.LadisAuftragPos.Menge,
                               aAuftragPos.LadisAuftragPos.Einzelpreis,
                               aAuftragPos.LadisAuftragPos.RabattPreis / 100,
                               aAuftragPos.LadisAuftragPos.GesamtNetto / 100,
                               aAuftragPos.LadisAuftragPos.MwstKz,
                               aAuftragPos.LadisAuftragPos.GesamtBrutto / 100,
                               Strip(aAuftragPos.LadisAuftragPos.Einheit),
                               aAuftragPos.LadisAuftragPos.BemerkungKennz,
                               aAuftragPos.LadisAuftragPos.RabattProzentNeu,
                               aAuftragPos.LadisAuftragPos.BiodataArbeit_,
                               aAuftragPos.LadisAuftragPos.PaketFlag,
                               Strip(aAuftragPos.LadisAuftragPos.StrukturKey),
                               aAuftragPos.LadisAuftragPos.EinzelUsd,
                               aAuftragPos.LadisAuftragPos.GesamtUsd /100,
                               aAuftragPos.Status,
                               aAuftragPos.Ulfd,
                               aID);
end;

function TLafaktuDB.SaveAuftragPosPrim(aAuftragKopfNummer, aBelegNr, aPos: Integer; aBelegArt: char; aLaNummer: integer; const aBezeichnung: string; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto: extended; aMwstKz: integer; aGesamtBrutto: extended; const aEinheit: string; aBemerkungKennz: integer; aRabattProzent: extended; aBiodataArbeit_, aPaketFlag: integer; const aStrukturKey: string; aEinzelUsd, aGesamtUsd: extended; aStatus: TLafaktuStatus; aUlfd: integer; aID: integer = 0): Integer;
var
  mFloatNumber : Extended;
begin
  fUI_AuftragPos.Parameters.ParamByName('@ID').Value := aID;
  fUI_AuftragPos.Parameters.ParamByName('@BelegNr').Value := aBelegNr;
  fUI_AuftragPos.Parameters.ParamByName('@Pos').Value := aPos;
  fUI_AuftragPos.Parameters.ParamByName('@BelegArt').Value := aBelegArt;
  fUI_AuftragPos.Parameters.ParamByName('@LaNummer').Value := aLaNummer;
  fUI_AuftragPos.Parameters.ParamByName('@Bezeichnung').Value := aBezeichnung;
  fUI_AuftragPos.Parameters.ParamByName('@Status').Value := Integer(aStatus);
  fUI_AuftragPos.Parameters.ParamByName('@Ulfd').Value := aUlfd;

  TryStrToFloatEx(Rdm(aMenge), mFloatNumber);
  fUI_AuftragPos.Parameters.ParamByName('@Menge').Value := mFloatNumber;

  TryStrToFloatEx(Rdm(aEinzelpreis), mFloatNumber);
  fUI_AuftragPos.Parameters.ParamByName('@Einzelpreis').Value := mFloatNumber;

  TryStrToFloatEx(Rdm(aRabattPreis), mFloatNumber);
  fUI_AuftragPos.Parameters.ParamByName('@RabattPreis').Value := mFloatNumber;

  TryStrToFloatEx(Rdm(aGesamtNetto), mFloatNumber);
  fUI_AuftragPos.Parameters.ParamByName('@GesamtNetto').Value := mFloatNumber;

  fUI_AuftragPos.Parameters.ParamByName('@MwstKz').Value := aMwstKz;

  TryStrToFloatEx(Rdm(aGesamtBrutto), mFloatNumber);
  fUI_AuftragPos.Parameters.ParamByName('@GesamtBrutto').Value := mFloatNumber;

  fUI_AuftragPos.Parameters.ParamByName('@Einheit').Value := aEinheit;
  fUI_AuftragPos.Parameters.ParamByName('@BemerkungKennz').Value := aBemerkungKennz;

  TryStrToFloatEx(Rdm(aRabattProzent), mFloatNumber);
  fUI_AuftragPos.Parameters.ParamByName('@RabattProzent').Value := mFloatNumber;

  fUI_AuftragPos.Parameters.ParamByName('@BiodataArbeit_').Value := aBiodataArbeit_;
  fUI_AuftragPos.Parameters.ParamByName('@PaketFlag').Value := aPaketFlag;
  fUI_AuftragPos.Parameters.ParamByName('@StrukturKey').Value := aStrukturKey;

  TryStrToFloatEx(Rdm(aEinzelUsd), mFloatNumber);
  fUI_AuftragPos.Parameters.ParamByName('@EinzelUsd').Value := mFloatNumber;

  TryStrToFloatEx(Rdm(aGesamtUsd), mFloatNumber);
  fUI_AuftragPos.Parameters.ParamByName('@GesamtUsd').Value := mFloatNumber;

  fUI_AuftragPos.ExecProc;
  result := fUI_AuftragPos.Parameters.ParamByName('@ReturnID').Value;
end;

function TLafaktuDB.SaveGutKopf(aGutschriftKopf: TGutschriftKopf): Integer;
begin
  result := SaveAuftragKopf(aGutschriftKopf, aGutschriftKopf.DbID);
end;

function TLafaktuDB.SaveGutPos(aAuftragKopfNummer: Integer; aAuftragPos: TAuftragPos; aID: Integer = 0): Integer;
begin
  result := SaveAuftragPos(aAuftragKopfNummer, aAuftragPos, TLafaktu.cGutschrift, aID);
end;

function TLafaktuDB.SaveRgKopf(aRechnungKopf: TRechnungKopf): Integer;
begin
  result := SaveAuftragKopf(aRechnungKopf, aRechnungKopf.DbID)
end;

function TLafaktuDB.SaveRgPos(aAuftragKopfNummer: Integer; aAuftragPos: TAuftragPos; aID: Integer = 0): Integer;
begin
  result := SaveAuftragPos(aAuftragKopfNummer, aAuftragPos, TLafaktu.cRechnung, aID);
end;

class function TLafaktuDB.StaticLaden(const aConnectionString: string; aNummer: Integer): Int64;
var
  mLafaktuDB: TLafaktuDB;
begin
  mLafaktuDB := TLafaktuDB.Create(aConnectionString);
  try
    result := mLafaktuDB.LadeKopf(aNummer);
  finally
    mLafaktuDB.Free;
  end;
end;



end.
