unit uLafaktuDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uAuftragKopf, uRechnung, uGutschrift, Typen,
  uAuftragPos, uLafaktu, uNummernliste;

type
  TLafaktuDB = class(TInterfacedObject)
  private
    fIU_AuftragKopf: TADOStoredProc;
    fQR_AuftragKopf: TADOQuery;
    fQR_Buchung: TADOQuery;
    fQR_PaNrBuchung: TADOQuery;
    fQR_FindBuchung: TADOQuery;
    fQR_AuftragPos: TADOQuery;
    fQR_Keyword: TADOQuery;
    fD_Buchung: TADOStoredProc;
    fIU_Faktu: TADOStoredProc;
    fIU_AuftragPos: TADOStoredProc;
    fSelectKopfSql: TStringlist;
    fSelectPosSql: TStringlist;
    fWhereKopfSql: TStringlist;
    fBuchungWhereSql: TStringlist;
    fWherePosSql: TStringlist;
    fIU_Buchung: TADOStoredProc;
    fLafaktuConPtr: TAdoConnection;
    procedure AuftragKopfBeforePost(aDataset: TDataSet);
    procedure AuftragPosBeforePost(aDataset: TDataSet);
    function SaveAuftragPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aBelegArt: Char; aID: Integer = 0): Integer;
    procedure PrepNummerKopfWhere;
    procedure PrepBuchungBelegNrWhere;
    procedure PrepBuchungPaNrWhere(aParaAnzahl: Integer = 1);
    procedure PrepBuchungPB_Where;
    procedure PrepBuchungAenderungsdatumWhere(aSqlWhereTyp: TSqlWhereTyp);
    procedure PrepBuchungPosNrWhere;
    procedure PrepPosWhere;
    procedure PrepNummerPosWhere;
    procedure PrepUlfdPosWhere;
    procedure PrepSelectKopfSql;
    procedure PrepSelectPosSql;
    procedure SetBuchungSql(aQuery: TADOQuery);
    procedure SetKeywordSql(aQuery: TADOQuery);
  public
    type
      TKeywordAttr = (Ohne,
                      ParameterStart,
                      IsNoKeyword,
                      SubPosStart,
                      Express);
    constructor Create;
    destructor Destroy; override;
    function SaveAuftragPosPrim(aAuftragKopfNummer, aBelegNr, aPos: Integer; aBelegArt: Char; aLaNummer: Integer; const aBezeichnung: string; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto: extended; aMwstKz: Integer; aGesamtBrutto: extended; const aEinheit: string; aBemerkungKennz: Integer; aRabattProzent: extended; aBiodataArbeit_, aPaketFlag: Integer; const aStrukturKey: string; aEinzelUsd, aGesamtUsd: extended; aStatus: TLafaktuStatus; aUlfd: Integer; aID: Integer = 0): Integer;
    function SaveAuftragKopf(aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: Integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: Integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: Integer; aBestellDat: TDatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: Integer; aRechDat: TDatetime; const aRechnungNummer: string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: Integer; aSkontoProzent: extended; aNettoTage: Integer; aSkontoZiel: TDatetime; aSkontoAbzug: int64; aNettoZiel: TDatetime; aErledigt, aFibuFertig: Integer; const aKuName3: string; aSprache, aMwstKz, aPaList01, aPaList02,
        aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20, aPaList21, aPaList22, aPaList23, aPaList24, aPaList25, aPaList26, aPaList27, aPaList28, aPaList29, aPaList30: Integer; const aUmstId: string; aAltRgKopf: Integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: Integer; aID: Integer = 0): Integer;
    function SaveGutPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer = 0): Integer;
    function SaveRgPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer = 0): Integer;
    function LadeKopf(aNummer: Integer): Integer;
    //1 Laedt alle Positionen eines Beleg-Kopfes
    function LadePos(aNummer, aUlfd: Integer): Boolean;
    class function StaticLaden(aNummer: Integer): Int64; static;
    function LadeKopfDaten(aQuery: TADOQuery; aNummer: int64): Boolean;
    function LadeBuchDaten(aQuery: TADOQuery; const aPB: string; aBelegNr: int64; aPosNr: Integer; aPaNrListe: TNummernListe; aAenderungsDatum, aVonAenderungsDatum, aBisAenderungsDatum : TDatetime): Boolean;
    function LadeKeywords(aQuery: TADOQuery): Boolean;
    function LadePosDaten(aQuery: TADOQuery; aNummer: int64; aUlfd, aPos: Integer): Boolean;
    function SaveBuchung(aID: Integer; aRechnungNr: int64; aPosNr, aKundenNr, aKonto, aStKz: Integer; aNettobetrag, aBruttobetrag: extended; aBuchText: string; aRechnungdatum: TDatetime; const aWaehrung: string; aPI: int64; const aPB: string; aPA: int64; aAnalyseNr, aPaket: Integer; const aProbenbezeichnung: string; aLaNr: Integer; aAenderungAmUnix: int64; const aParameters: string; aExpress: Integer; const aProbenBezDetails: string): Integer;
    class function StaticSaveBuchung(aID: Integer; aRechnungNr: int64; aPosNr, aKundenNr, aKonto, aStKz: Integer; aNettobetrag, aBruttobetrag: extended; aBuchText: string; aRechnungdatum: TDatetime; const aWaehrung: string; aPI: int64; const aPB: string; aPA: int64; aAnalyseNr, aPaket: Integer; const aProbenbezeichnung: string; aLaNr: Integer; aAenderungAmUnix: int64; const aParameters: string; aExpress: Integer; const aProbenBezDetails: string): Integer; static;
    //1 Gibt die Datensatz-ID zurueck
    function FindBeleg(aBelegNr: int64; aQuery: TADOQuery = nil): Boolean; overload;
    //1 Gibt die Datensatz-ID zurueck
    function FindBuchung(aBelegNr: int64; aPosNr: Integer; aQuery: TADOQuery = nil): Integer; overload;
    //1 Gibt die Datensatz-ID zurueck
    function FindBuchung(aBelegNr: int64; aQuery: TADOQuery = nil): Integer; overload;
    //1 Gibt die Datensatz-ID zurueck
    function FindBuchung(const aPB: string; aQuery: TADOQuery = nil): Integer; overload;
    {{
    Lädt alle Buchungen, die ein kleineres Aenderungs-Datum
    als das im Parameter und die PA-Nummer haben.
    }
    function FindBuchung(aPaNrListe: TNummernListe; aQuery: TADOQuery = nil): Boolean; overload;
    {{
    Lädt alle Buchungen, die ein kleineres Aenderungs-Datum haben,
    als das im Parameter.
    }
    procedure LadeBuchungPerAenderungsDatum(aBisAenderungsDatum: TDatetime; aQuery: TADOQuery = nil);
    procedure LoescheBeleg(aBelegNr: int64);
    procedure LoescheBuchung(aID: Integer; aBelegNr: int64);
    function IU_Lafaktu(aPA, aKundeNr: Integer; aPiDat, aFaktuDat: TDatetime; aAnzahlPBs: Integer; aEndpreis: Extended; aRechNr: Integer; aPaDat: TDatetime; aRechArt, aErweiterbar: Byte; aRec_ID: Integer = 0): Integer;
    property LafaktuConPtr: TAdoConnection read fLafaktuConPtr;
    property QR_AuftragPos: TADOQuery read fQR_AuftragPos;
    property QR_AuftragKopf: TADOQuery read fQR_AuftragKopf;
    property QR_Buchung: TADOQuery read fQR_Buchung;
    property QR_AenderungsDatumBuchung: TADOQuery read fQR_PaNrBuchung;
  end;

implementation

uses Sonstig, uException, Calls, uConvertDatum, dDB;

{
  **************************************************************************************************************************************************************************************************************************************************** TLafaktuDB ****************************************************************************************************************************************************************************************************************************************************
}
{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TLafaktuDB **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TLafaktuDB.Create;
begin
  inherited Create;
  fLafaktuConPtr := DataDB.MainCon;

  fIU_AuftragKopf := TADOStoredProc.Create(nil);
  fIU_AuftragKopf.ProcedureName := 'prcIU_FakturKopf';
  fIU_AuftragKopf.Connection := DataDB.MainCon;
  fIU_AuftragKopf.Prepared := true;
  fIU_AuftragKopf.Parameters.Refresh;

  fIU_AuftragPos := TADOStoredProc.Create(nil);
  fIU_AuftragPos.ProcedureName := 'prcIU_FakturPos';
  fIU_AuftragPos.Connection := DataDB.MainCon;
  fIU_AuftragPos.Prepared := true;
  fIU_AuftragPos.Parameters.Refresh;

  fIU_Faktu:= TADOStoredProc.Create(nil);
  fIU_Faktu.ProcedureName := 'IU_Faktu';
  fIU_Faktu.Connection := DataDB.MainCon;
  fIU_Faktu.Prepared := true;
  fIU_Faktu.Parameters.Refresh;

  fQR_AuftragKopf := TADOQuery.Create(nil);
  fQR_AuftragKopf.Connection := DataDB.MainCon;
  fQR_AuftragKopf.Prepared := true;
  fQR_AuftragKopf.BeforePost := AuftragKopfBeforePost;

  fQR_AuftragPos := TADOQuery.Create(nil);
  fQR_AuftragPos.Connection := DataDB.MainCon;
  fQR_AuftragPos.Prepared := true;
  fQR_AuftragPos.BeforePost := AuftragPosBeforePost;
  fSelectKopfSql := TStringlist.Create();
  fWhereKopfSql := TStringlist.Create();
  fSelectPosSql := TStringlist.Create();
  fWherePosSql := TStringlist.Create();

  fQR_Buchung := TADOQuery.Create(nil);
  fQR_Buchung.Connection := DataDB.MainCon;
  fQR_Buchung.Prepared := true;

  fIU_Buchung := TADOStoredProc.Create(nil);
  fIU_Buchung.ProcedureName := 'IU_Buchung';
  fIU_Buchung.Connection := DataDB.MainCon;
  fIU_Buchung.Prepared := true;
  fIU_Buchung.Parameters.Refresh;

  fQR_FindBuchung := TADOQuery.Create(nil);
  fQR_FindBuchung.Connection := DataDB.MainCon;
  fQR_FindBuchung.Prepared := true;

  fBuchungWhereSql := TStringlist.Create();

  fQR_PaNrBuchung := TADOQuery.Create(nil);
  fQR_PaNrBuchung.Connection := DataDB.MainCon;
  fQR_PaNrBuchung.Prepared := true;

  fQR_Keyword := TADOQuery.Create(nil);
  fQR_Keyword.Connection := DataDB.MainCon;
  fQR_Keyword.Prepared := true;

  fD_Buchung := TADOStoredProc.Create(nil);
  fD_Buchung.ProcedureName := 'D_Buchung';
  fD_Buchung.Connection := DataDB.MainCon;
  fD_Buchung.Prepared := true;
  fD_Buchung.Parameters.Refresh;
end;

destructor TLafaktuDB.Destroy;
begin
  FreeAndNil(fD_Buchung);
  FreeAndNil(fQR_Keyword);
  FreeAndNil(fQR_PaNrBuchung);
  FreeAndNil(fBuchungWhereSql);
  FreeAndNil(fQR_FindBuchung);
  FreeAndNil(fIU_Buchung);
  FreeAndNil(fQR_Buchung);
  FreeAndNil(fWherePosSql);
  FreeAndNil(fSelectPosSql);
  FreeAndNil(fWhereKopfSql);
  FreeAndNil(fSelectKopfSql);
  FreeAndNil(fQR_AuftragPos);
  FreeAndNil(fQR_AuftragKopf);
  FreeAndNil(fIU_AuftragPos);
  FreeAndNil(fIU_Faktu);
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

//1 Gibt die Datensatz-ID zurueck
function TLafaktuDB.FindBeleg(aBelegNr: int64; aQuery: TADOQuery = nil): Boolean;
var
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery)
  then mPtrQuery := aQuery
  else mPtrQuery := fQR_FindBuchung;

  fBuchungWhereSql.Clear;
  PrepBuchungBelegNrWhere;
  LadeBuchDaten(
    mPtrQuery,
    '', // PB
    aBelegNr,
    0, // PosNr,
    nil, // PA-Liste
    0, // AenderungsDatum
    0, // VonAenderungsDatum
    0 // BisAenderungsDatum
    );
  result := not mPtrQuery.IsEmpty;
end;

//1 Gibt die Datensatz-ID zurueck
function TLafaktuDB.FindBuchung(aBelegNr: int64; aPosNr: Integer; aQuery: TADOQuery = nil): Integer;
var
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery) then
    mPtrQuery := aQuery
  else
    mPtrQuery := fQR_FindBuchung;

  fBuchungWhereSql.Clear;
  PrepBuchungBelegNrWhere;
  PrepBuchungPosNrWhere;
  LadeBuchDaten(
    mPtrQuery,
    '', // PB
    aBelegNr,
    aPosNr,
    nil, // PA-Liste
    0, // AenderungsDatum
    0, // VonAenderungsDatum
    0 // BisAenderungsDatum
    );
  result := mPtrQuery.FieldByName('ID').AsInteger;
end;

//1 Gibt die Datensatz-ID zurueck
function TLafaktuDB.FindBuchung(aBelegNr: int64; aQuery: TADOQuery = nil): Integer;
var
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery) then
    mPtrQuery := aQuery
  else
    mPtrQuery := fQR_FindBuchung;

  fBuchungWhereSql.Clear;
  PrepBuchungBelegNrWhere;
  LadeBuchDaten(mPtrQuery, '', // PB
    aBelegNr, 0, // aPosNr,
    nil, // PA-Liste
    0, // AenderungsDatum
    0, // VonAenderungsDatum
    0 // BisAenderungsDatum
    );
  result := mPtrQuery.FieldByName('ID').AsInteger;
end;

//1 Gibt die Datensatz-ID zurueck
function TLafaktuDB.FindBuchung(const aPB: string; aQuery: TADOQuery = nil): Integer;
var
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery) then
    mPtrQuery := aQuery
  else
    mPtrQuery := fQR_FindBuchung;

  fBuchungWhereSql.Clear;
  PrepBuchungPB_Where;
  LadeBuchDaten(mPtrQuery, aPB, 0, // BelegNr
    0, // PosNr
    nil, // PA-Liste
    0, // AenderungsDatum
    0, // VonAenderungsDatum
    0 // BisAenderungsDatum
    );
  result := mPtrQuery.FieldByName('ID').AsInteger;
end;

{{
Lädt alle Buchungen, die ein kleineres Aenderungs-Datum
als das im Parameter und die PA-Nummer haben.
}
function TLafaktuDB.FindBuchung(aPaNrListe: TNummernListe; aQuery: TADOQuery = nil): Boolean;
var
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery) then
    mPtrQuery := aQuery
  else
    mPtrQuery := fQR_PaNrBuchung;

  fBuchungWhereSql.Clear;
  PrepBuchungPaNrWhere(aPaNrListe.Count);
  LadeBuchDaten(
    mPtrQuery,
    '', // PB
    0, // aBelegNr,
    0, // aPosNr,
    aPaNrListe,
    0, // AenderungsDatum,
    0, // VonAenderungsDatum
    0 // BisAenderungsDatum
    );
  result := (mPtrQuery.RecordCount > 0);
end;

function TLafaktuDB.IU_Lafaktu(aPA, aKundeNr: Integer; aPiDat, aFaktuDat: TDatetime; aAnzahlPBs: Integer; aEndpreis: Extended; aRechNr: Integer; aPaDat: TDatetime; aRechArt, aErweiterbar: Byte; aRec_ID: Integer = 0): Integer;
begin
  try
    fIU_Faktu.Parameters.Refresh;
    fIU_Faktu.Parameters.ParamByName('@Rec_ID').Value := aRec_ID;
    fIU_Faktu.Parameters.ParamByName('@PaNr').Value := aPA;
    fIU_Faktu.Parameters.ParamByName('@KuNr').Value := aKundeNr;
    fIU_Faktu.Parameters.ParamByName('@AnzahlPBs').Value := aAnzahlPBs;
    fIU_Faktu.Parameters.ParamByName('@EndPreis').Value := aEndpreis;
    fIU_Faktu.Parameters.ParamByName('@RechNr').Value := aRechNr;
    fIU_Faktu.Parameters.ParamByName('@RechArt').Value := aRechArt;
    fIU_Faktu.Parameters.ParamByName('@Erweiterbar').Value := aErweiterbar;
    fIU_Faktu.Parameters.ParamByName('@PiDat').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aPiDat),
                                                                                                           true // Gibt null zurueck bei ungültigem Datum
                                                                                                           );
    fIU_Faktu.Parameters.ParamByName('@FaktuDat').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aFaktuDat),
                                                                                                true // Gibt null zurueck bei ungültigem Datum
                                                                                                );
    fIU_Faktu.Parameters.ParamByName('@PaDat').Value := TConvertDatum.StaticDateStringToDate(DateTimeToStr(aPaDat),
                                                                                                true // Gibt null zurueck bei ungültigem Datum
                                                                                                );
    fIU_Faktu.ExecProc;
    result := fIU_Faktu.Parameters.ParamByName('@ID').Value;
  except
    on E: Exception
    do ELadisException.Create('TLafaktuDB.IU_Lafaktu'+#13#10+E.Message);
  end;
end;

function TLafaktuDB.LadeBuchDaten(aQuery: TADOQuery; const aPB: string; aBelegNr: int64; aPosNr: Integer; aPaNrListe: TNummernListe; aAenderungsDatum, aVonAenderungsDatum, aBisAenderungsDatum : TDatetime): Boolean;
var
  mPara: TParameter;
  I: Integer;
begin
  result := false;
  try
    aQuery.Close;
    try
      SetBuchungSql(aQuery);
      aQuery.Sql.Add('where 1=1');
      aQuery.Sql.AddStrings(fBuchungWhereSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('PB');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aPB;
      end; // if

      mPara := aQuery.Parameters.FindParam('Rechnungnr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftLargeInt;
        mPara.Value := aBelegNr;
      end; // if

      mPara := aQuery.Parameters.FindParam('PosNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aPosNr;
      end; // if

      if Assigned(aPaNrListe) then
      begin
        for I := 0 to aPaNrListe.Count - 1 do
        begin
          mPara := aQuery.Parameters.FindParam('PA' + IntToStr(I));
          if (mPara <> nil) then
          begin
            mPara.Direction := TParameterDirection.pdInput;
            mPara.DataType := TFieldType.ftLargeInt;
            mPara.Value := aPaNrListe[I];
          end; // if
        end; // for
      end; // if

      mPara := aQuery.Parameters.FindParam('VonAenderungAm');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftDateTime;
        mPara.Value := aVonAenderungsDatum;
      end; // if

      mPara := aQuery.Parameters.FindParam('BisAenderungAm');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftDateTime;
        // mPara.Value :=  TConvertDatum.Static_DbDateToStr(aBisAenderungsDatum);
        mPara.Value := aBisAenderungsDatum;
      end; // if

      mPara := aQuery.Parameters.FindParam('AenderungAm');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftDateTime;
        mPara.Value := aAenderungsDatum;
      end; // if

      // LadisSaveToFile(aQuery.Sql);

      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E: Exception do
        raise Exception.CreateFmt('TLafaktuDB.LadeBuchDaten' + #13#10 + '%s',
          [E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

{{
Lädt alle Buchungen, die ein kleineres Aenderungs-Datum haben,
als das im Parameter.
}
procedure TLafaktuDB.LadeBuchungPerAenderungsDatum(aBisAenderungsDatum: TDatetime; aQuery: TADOQuery = nil);
var
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery) then
    mPtrQuery := aQuery
  else
    mPtrQuery := fQR_PaNrBuchung;

  fBuchungWhereSql.Clear;
  PrepBuchungAenderungsdatumWhere(swtKleinerGleich);
  LadeBuchDaten(mPtrQuery, '', // PB
    0, // aBelegNr,
    0, // aPosNr,
    nil, // PA-Liste
    0, // AenderungsDatum
    0, // VonAenderungsDatum
    aBisAenderungsDatum);
end;

function TLafaktuDB.LadeKeywords(aQuery: TADOQuery): Boolean;
var
  mPtrQuery: TADOQuery;
begin
  result := false;

  if Assigned(aQuery) then
    mPtrQuery := aQuery
  else
    mPtrQuery := fQR_Keyword;

  mPtrQuery.Close;
  try
    SetKeywordSql(mPtrQuery);
    mPtrQuery.Sql.Add('where 1=1');
    mPtrQuery.Open;
    result := not mPtrQuery.IsEmpty;
  except
    on E: Exception do
      raise Exception.CreateFmt('TLafaktuDB.LadeKeywords' + #13#10 + '%s',
        [E.Message]);
  end;
end;

function TLafaktuDB.LadeKopf(aNummer: Integer): Integer;
begin
  fWhereKopfSql.Clear;
  PrepNummerKopfWhere;
  if LadeKopfDaten(fQR_AuftragKopf, aNummer) then
    result := fQR_AuftragKopf.FieldByName('REC_ID').AsInteger
  else
    result := 0;
end;

function TLafaktuDB.LadeKopfDaten(aQuery: TADOQuery; aNummer: int64): Boolean;
var
  mPara: TParameter;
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
      on E: Exception do
        raise Exception.CreateFmt('TLafaktuDB.LadeKopfDaten' + #13#10 + '%s',
          [E.Message]);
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
  mPara: TParameter;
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
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aNummer;
      end; // if

      mPara := aQuery.Parameters.FindParam('Ulfd');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aUlfd;
      end; // if

      mPara := aQuery.Parameters.FindParam('Pos');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aPos;
      end; // if

      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E: Exception do
        raise Exception.CreateFmt('TLafaktuDB.LadePosDaten' + #13#10 + '%s',
          [E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

procedure TLafaktuDB.LoescheBeleg(aBelegNr: int64);
begin
  LoescheBuchung(0, // ID
                 aBelegNr);
end;

procedure TLafaktuDB.LoescheBuchung(aID: Integer; aBelegNr: int64);
begin
  try
    fD_Buchung.Parameters.ParamByName('@ID').Value := aID;
    fD_Buchung.Parameters.ParamByName('@RechnungNr').Value := aBelegNr;
    fD_Buchung.ExecProc;
  except
    on E: Exception
    do raise ELafaktu.Create('TLafaktuDB.LoescheBuchung' + #13#10 + E.Message);
  end;
end;

procedure TLafaktuDB.PrepBuchungAenderungsdatumWhere(aSqlWhereTyp: TSqlWhereTyp);
begin
  case aSqlWhereTyp of
    swtGroesserGleich:
      fBuchungWhereSql.Add('and AenderungAm >= :VonAenderungAm');
    swtKleinerGleich:
      fBuchungWhereSql.Add('and AenderungAm <= :BisAenderungAm');
    swtGroesser:
      fBuchungWhereSql.Add('and AenderungAm > :VonAenderungAm');
    swtKleiner:
      fBuchungWhereSql.Add('and AenderungAm < :BisAenderungAm');
  else
    fBuchungWhereSql.Add('and AenderungAm = :AenderungAm');
  end; // case
end;

procedure TLafaktuDB.PrepBuchungBelegNrWhere;
begin
  fBuchungWhereSql.Add('and Rechnungnr = :Rechnungnr');
end;

procedure TLafaktuDB.PrepBuchungPaNrWhere(aParaAnzahl: Integer = 1);
var
  I: Integer;
  s: string;
begin
  if (aParaAnzahl < 1) then
    exit;

  if (aParaAnzahl = 1) then
    fBuchungWhereSql.Add('and PA= :PA')
  else
  begin
    s := '';
    for I := 0 to aParaAnzahl - 1 do
    begin
      s := s + ':PA' + IntToStr(I);
      if (I < aParaAnzahl - 1) then
        s := s + ',';
    end; // for

    fBuchungWhereSql.Add(Format('and PA in (%s)', [s]));
  end; // if
end;

procedure TLafaktuDB.PrepBuchungPB_Where;
begin
  fBuchungWhereSql.Add('and PB = :PB');
end;

procedure TLafaktuDB.PrepBuchungPosNrWhere;
begin
  fBuchungWhereSql.Add('and PosNr = :PosNr');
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

function TLafaktuDB.SaveAuftragKopf(aNummer: Integer; aRechGut: AnsiChar; const aKuerzel: string; aAenderungsdat: TDatetime; aKuNummer: Integer; const aKuName1, aKuName2, aKuStrasse, aKuOrt, aKuTelefon: string; aLiNummer: Integer; const aLiName1, aLiName2, aLiStrasse, aLiOrt, aLiBemerk, aKuLand: string; aPreisTabelle: Integer; aBestellDat: TDatetime; const aBestellName, aBestellZeichen, aUnserZeichen, aTermin, aFusstext: string; aRechnungFlag: Integer; aRechDat: TDatetime; const aRechnungNummer: string; aRechnungNetto0, aRechnungNetto1, aRechnungNetto2, aRechnungNetto3, aRechnungMwst1, aRechnungMwst2, aRechnungMwst3, aRechnungBrutto1, aRechnungBrutto2, aRechnungBrutto3: int64; aRechnungMwstSatz1, aRechnungMwstSatz2, aRechnungMwstSatz3, aEndbetrag: extended; aSkontoTage: Integer; aSkontoProzent: extended; aNettoTage: Integer; aSkontoZiel: TDatetime; aSkontoAbzug: int64; aNettoZiel: TDatetime; aErledigt, aFibuFertig: Integer; const aKuName3: string; aSprache, aMwstKz, aPaList01,
    aPaList02, aPaList03, aPaList04, aPaList05, aPaList06, aPaList07, aPaList08, aPaList09, aPaList10, aPaList11, aPaList12, aPaList13, aPaList14, aPaList15, aPaList16, aPaList17, aPaList18, aPaList19, aPaList20, aPaList21, aPaList22, aPaList23, aPaList24, aPaList25, aPaList26, aPaList27, aPaList28, aPaList29, aPaList30: Integer; const aUmstId: string; aAltRgKopf: Integer; aLeistVonDat, aLeistBisDat: TDatetime; aUsdEurKurs: extended; aUsdEndbetrag: int64; aSammelKz, aSammelRgNr: Integer; aID: Integer = 0): Integer;
begin
  try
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
    fIU_AuftragKopf.Parameters.ParamByName('@PaList21').Value := aPaList21;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList22').Value := aPaList22;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList23').Value := aPaList23;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList24').Value := aPaList24;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList25').Value := aPaList25;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList26').Value := aPaList26;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList27').Value := aPaList27;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList28').Value := aPaList28;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList29').Value := aPaList29;
    fIU_AuftragKopf.Parameters.ParamByName('@PaList30').Value := aPaList30;
    fIU_AuftragKopf.Parameters.ParamByName('@UmstId').Value := aUmstId;
    fIU_AuftragKopf.Parameters.ParamByName('@AltRgKopf').Value := aAltRgKopf;
    fIU_AuftragKopf.Parameters.ParamByName('@LeistVonDat').Value := aLeistVonDat;
    fIU_AuftragKopf.Parameters.ParamByName('@LeistBisDat').Value := aLeistBisDat;
    fIU_AuftragKopf.Parameters.ParamByName('@UsdEurKurs').Value := aUsdEurKurs;
    fIU_AuftragKopf.Parameters.ParamByName('@UsdEndbetrag').Value := aUsdEndbetrag;
    fIU_AuftragKopf.Parameters.ParamByName('@SammelKz').Value := aSammelKz;
    fIU_AuftragKopf.Parameters.ParamByName('@SammelRgNr').Value := aSammelRgNr;
    fIU_AuftragKopf.ExecProc;
  except
    on E: Exception
    do raise ELafaktu.Create('TLafaktuDB.SaveAuftragKopf' + #13#10 +  E.Message);
  end;
  result := fIU_AuftragKopf.Parameters.ParamByName('@ReturnID').Value;
end;

function TLafaktuDB.SaveAuftragPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aBelegArt: Char; aID: Integer = 0): Integer;
begin
  result := SaveAuftragPosPrim(
    aBelegKopf.LadisAuftrag.Nummer,
    aBelegKopf.LadisAuftrag.Nummer, // aBelegNr
    aAuftragPos.PosIndex,
    aBelegArt,
    aAuftragPos.LadisAuftragPos.LaNummer,
    // aLaNummer: integer;
    Strip(aAuftragPos.LadisAuftragPos.Bezeichnung),
    aAuftragPos.LadisAuftragPos.Menge, aAuftragPos.LadisAuftragPos.Einzelpreis,
    aAuftragPos.LadisAuftragPos.RabattPreis / 100,
    aAuftragPos.LadisAuftragPos.GesamtNetto / 100,
    aAuftragPos.LadisAuftragPos.MwstKz, aAuftragPos.LadisAuftragPos.GesamtBrutto / 100,
    Strip(aAuftragPos.LadisAuftragPos.Einheit),
    aAuftragPos.LadisAuftragPos.BemerkungKennz,
    aAuftragPos.LadisAuftragPos.RabattProzentNeu,
    aAuftragPos.LadisAuftragPos.BiodataArbeit_,
    aAuftragPos.LadisAuftragPos.PaketFlag,
    Strip(aAuftragPos.LadisAuftragPos.StrukturKey),
    aAuftragPos.LadisAuftragPos.EinzelUsd,
    aAuftragPos.LadisAuftragPos.GesamtUsd/ 100,
    aAuftragPos.Status, aAuftragPos.Ulfd, aID);
end;

function TLafaktuDB.SaveAuftragPosPrim(aAuftragKopfNummer, aBelegNr, aPos: Integer; aBelegArt: Char; aLaNummer: Integer; const aBezeichnung: string; aMenge, aEinzelpreis, aRabattPreis, aGesamtNetto: extended; aMwstKz: Integer; aGesamtBrutto: extended; const aEinheit: string; aBemerkungKennz: Integer; aRabattProzent: extended; aBiodataArbeit_, aPaketFlag: Integer; const aStrukturKey: string; aEinzelUsd, aGesamtUsd: extended; aStatus: TLafaktuStatus; aUlfd: Integer; aID: Integer = 0): Integer;
var
  mFloatNumber: extended;
begin
  fIU_AuftragPos.Parameters.ParamByName('@ID').Value := aID;
  fIU_AuftragPos.Parameters.ParamByName('@BelegNr').Value := Abs(aBelegNr);
  fIU_AuftragPos.Parameters.ParamByName('@Pos').Value := aPos;
  fIU_AuftragPos.Parameters.ParamByName('@BelegArt').Value := aBelegArt;
  fIU_AuftragPos.Parameters.ParamByName('@LaNummer').Value := aLaNummer;
  fIU_AuftragPos.Parameters.ParamByName('@Bezeichnung').Value := aBezeichnung;
  fIU_AuftragPos.Parameters.ParamByName('@Status').Value := Integer(aStatus);
  fIU_AuftragPos.Parameters.ParamByName('@Ulfd').Value := aUlfd;

  TryStrToFloatEx(Rdm(aMenge), mFloatNumber);
  fIU_AuftragPos.Parameters.ParamByName('@Menge').Value := mFloatNumber;

  TryStrToFloatEx(Rdm(aEinzelpreis), mFloatNumber);
  fIU_AuftragPos.Parameters.ParamByName('@Einzelpreis').Value := mFloatNumber;

  TryStrToFloatEx(Rdm(aRabattPreis), mFloatNumber);
  fIU_AuftragPos.Parameters.ParamByName('@RabattPreis').Value := mFloatNumber;

  TryStrToFloatEx(Rdm(aGesamtNetto), mFloatNumber);
  fIU_AuftragPos.Parameters.ParamByName('@GesamtNetto').Value := mFloatNumber;

  fIU_AuftragPos.Parameters.ParamByName('@MwstKz').Value := aMwstKz;

  TryStrToFloatEx(Rdm(aGesamtBrutto), mFloatNumber);
  fIU_AuftragPos.Parameters.ParamByName('@GesamtBrutto').Value := mFloatNumber;

  fIU_AuftragPos.Parameters.ParamByName('@Einheit').Value := aEinheit;
  fIU_AuftragPos.Parameters.ParamByName('@BemerkungKennz').Value :=
    aBemerkungKennz;

  TryStrToFloatEx(Rdm(aRabattProzent), mFloatNumber);
  fIU_AuftragPos.Parameters.ParamByName('@RabattProzent').Value := mFloatNumber;

  fIU_AuftragPos.Parameters.ParamByName('@BiodataArbeit_').Value := aBiodataArbeit_;
  fIU_AuftragPos.Parameters.ParamByName('@PaketFlag').Value := aPaketFlag;
  fIU_AuftragPos.Parameters.ParamByName('@StrukturKey').Value := aStrukturKey;

  TryStrToFloatEx(Rdm(aEinzelUsd), mFloatNumber);
  fIU_AuftragPos.Parameters.ParamByName('@EinzelUsd').Value := mFloatNumber;

  TryStrToFloatEx(Rdm(aGesamtUsd), mFloatNumber);
  fIU_AuftragPos.Parameters.ParamByName('@GesamtUsd').Value := mFloatNumber;

  fIU_AuftragPos.ExecProc;
  result := fIU_AuftragPos.Parameters.ParamByName('@ReturnID').Value;
end;

function TLafaktuDB.SaveBuchung(aID: Integer; aRechnungNr: int64; aPosNr, aKundenNr, aKonto, aStKz: Integer; aNettobetrag, aBruttobetrag: extended; aBuchText: string; aRechnungdatum: TDatetime; const aWaehrung: string; aPI: int64; const aPB: string; aPA: int64; aAnalyseNr, aPaket: Integer; const aProbenbezeichnung: string; aLaNr: Integer; aAenderungAmUnix: int64; const aParameters: string; aExpress: Integer; const aProbenBezDetails: string): Integer;
begin
  try
    fIU_Buchung.Parameters.ParamByName('@ID').Value := aID;
    fIU_Buchung.Parameters.ParamByName('@RechnungNr').Value := aRechnungNr;
    fIU_Buchung.Parameters.ParamByName('@PosNr').Value := aPosNr;
    fIU_Buchung.Parameters.ParamByName('@KundenNr').Value := aKundenNr;
    fIU_Buchung.Parameters.ParamByName('@Konto').Value := aKonto;
    fIU_Buchung.Parameters.ParamByName('@StKz').Value := aStKz;
    fIU_Buchung.Parameters.ParamByName('@Nettobetrag').Value := aNettobetrag;
    fIU_Buchung.Parameters.ParamByName('@Bruttobetrag').Value := aBruttobetrag;
    TDataDB.StaticSetStringProcPara(fIU_Buchung.Parameters.ParamByName('@BuchText'), aBuchText);
    fIU_Buchung.Parameters.ParamByName('@Rechnungdatum').Value :=aRechnungdatum;
    fIU_Buchung.Parameters.ParamByName('@AenderungAmUnix').Value :=aAenderungAmUnix;
    fIU_Buchung.Parameters.ParamByName('@Waehrung').Value := aWaehrung;
    fIU_Buchung.Parameters.ParamByName('@PI').Value := aPI;
    fIU_Buchung.Parameters.ParamByName('@PB').Value := aPB;
    fIU_Buchung.Parameters.ParamByName('@PA').Value := aPA;
    fIU_Buchung.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;
    fIU_Buchung.Parameters.ParamByName('@Paket').Value := aPaket;
    TDataDB.StaticSetStringProcPara(fIU_Buchung.Parameters.ParamByName('@Probenbezeichnung'), aProbenbezeichnung);
    TDataDB.StaticSetStringProcPara(fIU_Buchung.Parameters.ParamByName('@Parameters'), aParameters);
    fIU_Buchung.Parameters.ParamByName('@LaNr').Value := aLaNr;
    fIU_Buchung.Parameters.ParamByName('@Express').Value := aExpress;
    fIU_Buchung.Parameters.ParamByName('@ProbenBezDetails').Value := aProbenBezDetails;
    fIU_Buchung.ExecProc;
  except
    on E: Exception
    do raise ELafaktu.Create('TLafaktuDB.SaveBuchung' + #13#10 + E.Message);
  end;
end;

function TLafaktuDB.SaveGutPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer = 0): Integer;
begin
  result := SaveAuftragPos(aBelegKopf, aAuftragPos, Char(aBelegKopf.BelegTyp), aID)
end;

function TLafaktuDB.SaveRgPos(aBelegKopf: IFakturBelegKopf; aAuftragPos: TAuftragPos; aID: Integer = 0): Integer;
begin
  result := SaveAuftragPos(aBelegKopf, aAuftragPos, Char(aBelegKopf.BelegTyp), aID)
end;

procedure TLafaktuDB.SetBuchungSql(aQuery: TADOQuery);
begin
  aQuery.Sql.Clear;
  aQuery.Sql.Add('select');
  aQuery.Sql.Add('ID');
  aQuery.Sql.Add(',Rechnungnr');
  aQuery.Sql.Add(',PosNr');
  aQuery.Sql.Add(',Kundennr');
  aQuery.Sql.Add(',Konto');
  aQuery.Sql.Add(',StKz');
  aQuery.Sql.Add(',Nettobetrag');
  aQuery.Sql.Add(',Bruttobetrag');
  aQuery.Sql.Add(',BuchText');
  aQuery.Sql.Add(',Rechnungdatum');
  aQuery.Sql.Add(',Waehrung');
  aQuery.Sql.Add(',PI');
  aQuery.Sql.Add(',PA');
  aQuery.Sql.Add(',AnalyseNr');
  aQuery.Sql.Add(',Paket');
  aQuery.Sql.Add(',Probenbezeichnung');
  aQuery.Sql.Add(',AenderungAmUnix');
  aQuery.Sql.Add(',LaNr');
  aQuery.Sql.Add(',PB');
  aQuery.Sql.Add(',Parameters');
  aQuery.Sql.Add('from Buchung_V');
end;

procedure TLafaktuDB.SetKeywordSql(aQuery: TADOQuery);
begin
  aQuery.Sql.Clear;
  aQuery.Sql.Add('select');
  aQuery.Sql.Add('ID');
  aQuery.Sql.Add(',Keyword');
  aQuery.Sql.Add(',Attribute');
  aQuery.Sql.Add('from BuchungKeyword_V');
end;

class function TLafaktuDB.StaticLaden(aNummer: Integer): Int64;
var
  mLafaktuDB: TLafaktuDB;
begin
  mLafaktuDB := TLafaktuDB.Create();
  try
    result := mLafaktuDB.LadeKopf(aNummer);
  finally
    mLafaktuDB.Free;
  end;
end;

class function TLafaktuDB.StaticSaveBuchung(aID: Integer; aRechnungNr: int64; aPosNr, aKundenNr, aKonto, aStKz: Integer; aNettobetrag, aBruttobetrag: extended; aBuchText: string; aRechnungdatum: TDatetime; const aWaehrung: string; aPI: int64; const aPB: string; aPA: int64; aAnalyseNr, aPaket: Integer; const aProbenbezeichnung: string; aLaNr: Integer; aAenderungAmUnix: int64; const aParameters: string; aExpress: Integer; const aProbenBezDetails: string): Integer;
var
  mLafaktuDB: TLafaktuDB;
begin
  mLafaktuDB := TLafaktuDB.Create();
  try
    result := mLafaktuDB.SaveBuchung(aID,
                                     aRechnungNr,
                                     aPosNr,
                                     aKundenNr,
                                     aKonto,
                                     aStKz,
                                     aNettobetrag,
                                     aBruttobetrag,
                                     aBuchText,
                                     aRechnungdatum,
                                     aWaehrung,
                                     aPI,
                                     aPB,
                                     aPA,
                                     aAnalyseNr,
                                     aPaket,
                                     aProbenbezeichnung,
                                     aLaNr,
                                     aAenderungAmUnix,
                                     aParameters,
                                     aExpress,
                                     aProbenBezDetails);
  finally
    mLafaktuDB.Free;
  end;
end;

// 1 Gibt die Datensatz-ID zurueck
// 1 Gibt die Datensatz-ID zurueck
// 1 Gibt die Datensatz-ID zurueck
{ {
  Lädt alle Buchungen, die ein kleineres Aenderungs-Datum
  als das im Parameter und die PA-Nummer haben.
}
{ {
  Lädt alle Buchungen, die ein kleineres Aenderungs-Datum haben,
  als das im Parameter.
}
// 1 Laedt alle Positionen eines Beleg-Kopfes
end.
