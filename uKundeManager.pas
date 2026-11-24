unit uKundeManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uKundeEx, Typen, dLadisKunde;

type
  TDoKundenFn = reference to function(var aKunde: KundenType; var aInfo: string):Boolean;

  TKundeManager = class(TObject)
  strict private
    /// Alle Kundendaten aus Ladis ändern.
    procedure DoKundenDaten(aDoKundenFn: TDoKundenFn; const aTitel: string; aSaveToLadisStruktur: Boolean = true);
  private
    fLadisKundeData: TLadisKundeData;
    fKundeEx: TKundeEx;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticInitXML(const aConnectionString: string); static;
    /// <summary>
    /// Deaktiviere alle Kunden, für es keine Rechnung oder Probe nach dem 01.01.2025 gibt.
    /// </summary>
    class procedure StaticDeaktivere; static;
    /// Zahlziel aller Kundendaten in Ladis ändern.
    class procedure StaticInitZahlziel; static;
    /// Exportiert alle Kunden aus Ladis in die DB 
    class procedure StaticExport; static;
    procedure SpeicherKunde(aKunde: KundenType);
    function LadeKunde(aKundeNr: Integer): Boolean;
    procedure LoescheKunde(aKundeNr: Integer);
    class procedure StaticLoescheKunde(aKundeNr: Integer); static;
    class procedure StaticSpeicherKunde(aKunde: KundenType); static;
    property LadisKundeData: TLadisKundeData read fLadisKundeData;
  end;


implementation


uses InfoText, Sonstig, Calls, uProtokoll, uDatei, uEMail,  uConvertDatum, uString, Funktion, uDatumForm;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TKundeManager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TKundeManager.Create;
begin
  inherited Create;
  fLadisKundeData := TLadisKundeData.Create(nil);

  if(Trim(fLadisKundeData.Conn.ConnectionString) <> '')
  then fKundeEx:= TKundeEx.Create(fLadisKundeData.Conn.ConnectionString)
  else fKundeEx:= TKundeEx.Create(Main.CurrentConString);
end;

destructor TKundeManager.Destroy;
begin
  FreeAndNil(fKundeEx);
  FreeAndNil(fLadisKundeData);
  inherited Destroy;
end;

/// Alle Kundendaten aus Ladis ändern.
procedure TKundeManager.DoKundenDaten(aDoKundenFn: TDoKundenFn; const aTitel: string; aSaveToLadisStruktur: Boolean = true);
var
  mKunde : KundenType;
  ms : TMemorystream;
  mInfo : TInfoTextanzeige;
  mx,i,mSatzNr: integer;
  mProtokoll : TProtokoll;
  s: string;
begin
  mProtokoll := TProtokoll.Create( ExtractFilePath(ParamStr(0)) +'Ladis-Initialisierungen' //Ordner
                                 ,aTitel // Dateiname,
                                 ,'.prot' // Prot-Datei-Extension
                                 ,10000 // Datei wird nach x Tagen gelöscht
                                 ,10000 // MaxProtZeilen
                                 ,uqfTag
                                 ,' --- Kunden-Daten-Start' // HeaderSuffix,
                                 ,' --- Kunden-Daten-Ende' // FooterSuffix
                                 ,TEmail.TEmailTyp.OhneBefund
                                 ,'Fehler beim  Ausführen von "DoKundenDaten"');
  ms:=TMemorystream.Create;
  Application.CreateForm(TInfoTextanzeige,mInfo);
  try
    mProtokoll.ProtokollStart;
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    mInfo.SetMax(mx,aTitel);
    for i:=mx-1 downto 0
    do begin
      mInfo.Up;
      ms.Position:=i*4;
      ms.Read(mSatzNr,4);
      LoadKunde(mSatzNr,mKunde);
      s := '';

      if aDoKundenFn(mKunde,s)
      then begin
        if aSaveToLadisStruktur
        then SaveKunde(mSatzNr,mKunde);
      end;

      if (Trim(s) <> '')
      then mProtokoll.AddProtokollEintrag(s);
    end;//for
    mProtokoll.ProtokollEnde;
  finally
    ms.Free;
    mInfo.Close;
    mProtokoll.Free;
  end;
end;

function TKundeManager.LadeKunde(aKundeNr: Integer): Boolean;
begin
  result := fKundeEx.LadeKundeNr(aKundeNr);
end;

procedure TKundeManager.LoescheKunde(aKundeNr: Integer);
begin
  LadisKundeData.LoescheKunde(aKundeNr);
end;

procedure TKundeManager.SpeicherKunde(aKunde: KundenType);
var
  mRecID,
  mRechnungszeit,
  mDruckPBNichtNotig: integer;
begin
  if(aKunde.Nummer <= 0)
  then exit;

  mRecID := 0;
  if(LadisKundeData.qrAlleKunden.Active)
  then begin
    if LadisKundeData.qrAlleKunden.Locate('Nummer',aKunde.Nummer,[])
    then mRecID := LadisKundeData.qrAlleKunden.FieldByName('REC_ID').AsInteger
  end
  else if LadisKundeData.LadeKundeNr(aKunde.Nummer)
  then mRecID := LadisKundeData.qrKunde.FieldByName('REC_ID').AsInteger;

  if (aKunde.RechZeit_u_koPBn > 4) then
  begin
    mDruckPBNichtNotig := 1;
    mRechnungszeit := aKunde.RechZeit_u_koPBn-5;
  end else
  begin
    mDruckPBNichtNotig := 0;
    mRechnungszeit := aKunde.RechZeit_u_koPBn;
  end;//if

  LadisKundeData.SpeicherKunde(aKunde.Nummer,
                               aKunde.Kategorie_,
                               Strip(aKunde.LKuerzel),
                               Strip(aKunde.Firma),
                               Strip(aKunde.Zusatz1),
                               Strip(aKunde.LStrasse),
                               Strip(aKunde.LandKz),
                               Strip(aKunde.Plz),
                               Strip(aKunde.Ort),
                               Strip(aKunde.Postfach),
                               Strip(aKunde.PostfachPlz),
                               Strip(aKunde.Telefon),
                               Strip(aKunde.Telefax),
                               Strip(aKunde.eMail),
                               Strip(aKunde.ABeMail),
                               Strip(aKunde.RGeMail),
                               Strip(aKunde.Lieferadresse.Firma),
                               Strip(aKunde.Lieferadresse.Zusatz),
                               Strip(aKunde.Lieferadresse.Strasse),
                               Strip(aKunde.Lieferadresse.LandKz),
                               Strip(aKunde.Lieferadresse.Plz),
                               Strip(aKunde.Lieferadresse.Ort),
                               Strip(aKunde.Rechnungadresse.Firma),
                               Strip(aKunde.Rechnungadresse.Zusatz),
                               Strip(aKunde.Rechnungadresse.Strasse),
                               Strip(aKunde.Rechnungadresse.LandKz),
                               Strip(aKunde.Rechnungadresse.Plz),
                               Strip(aKunde.Rechnungadresse.Ort),
                               Strip(aKunde.Berichtadresse.Firma),
                               Strip(aKunde.Berichtadresse.Zusatz),
                               Strip(aKunde.Berichtadresse.Strasse),
                               Strip(aKunde.Berichtadresse.LandKz),
                               Strip(aKunde.Berichtadresse.Plz),
                               Strip(aKunde.Berichtadresse.Ort),
                               aKunde.Aenderungsdat,
                               Strip(aKunde.Konto),
                               Strip(aKunde.Blz),
                               Strip(aKunde.Bankname),
                               aKunde.Formular,
                               aKunde.Katalog,
                               aKunde.Brief,
                               aKunde.Valoo,
                               Strip(aKunde.Version),
                               aKunde.BinKuLiNralt,
                               aKunde.PharmaFlag,
                               aKunde.Mailing1,
                               aKunde.Mailing2,
                               TConvertDatum.StaticIntDateToDateTime(aKunde.MailDat1),
                               TConvertDatum.StaticIntDateToDateTime(aKunde.MailDat2),
                               TConvertDatum.StaticIntDateToDateTime(aKunde.Aktion),
                               TString.StaticGetText(aKunde.Sonstiges, SizeOf(aKunde.Sonstiges)),
                               TString.StaticGetText(aKunde.Sonstiges, SizeOf(aKunde.Notizen)),
                               aKunde.Sonderkz1,
                               aKunde.Sonderkz2,
                               aKunde.Sprache,
                               Strip(aKunde.Internet),
                               aKunde.PreisKategorie,
                               aKunde.Sperrflag,
                               aKunde.Mwstkz,
                               aKunde.RechnungUSD,
                               aKunde.SkontoTage,
                               aKunde.SkontoProzent,
                               aKunde.NettoTage,
                               LandausLandkz(aKunde.LandKz, True),
                               Strip(aKunde.RgLand),
                               Strip(aKunde.BeLand),
                               Strip(aKunde.LiLand),
                               Strip(aKunde.UmstId),
                               TString.StaticGetText(aKunde.FaktuNotizen,SizeOf(aKunde.FaktuNotizen)),
                               TString.StaticGetText(aKunde.PruefberichtNotizen,SizeOf(aKunde.PruefberichtNotizen)),
                               TString.StaticGetText(aKunde.ProbeneingangNotizen,SizeOf(aKunde.ProbeneingangNotizen)),
                               Strip(aKunde.BinKuLiNr),
                               Strip(aKunde.Zusatz2),
                               aKunde.Deaktiviert,
                               TConvertDatum.StaticIntDateToDateTime(aKunde.PollenInfoDatum),
                               aKunde.PBstempeln,
                               Strip(aKunde.KKuerzel),
                               Strip(aKunde.KStrasse),
                               TString.StaticGetText(aKunde.BerichtPdfEmail, SizeOf(aKunde.BerichtPdfEmail)),
                               aKunde.PbPdfStattPi,
                               Strip(aKunde.UmstIdAltern),
                               TConvertDatum.StaticIntDateToDateTime(aKunde.LetztesAusgabeDatum),
                               aKunde.Vermittler,
                               aKunde.KeinAi,
                               TString.StaticGetText(aKunde.FaktuNotizen2, SizeOf(aKunde.FaktuNotizen2)),
                               TString.StaticGetText(aKunde.PaNotizen, SizeOf(aKunde.PaNotizen)),
                               aKunde.Partner,
                               aKunde.ProbLagerZeit,
                               Strip(aKunde.FTPVerz),
                               aKunde.PIistPAKz,
                               aKunde.RabattProzent_Neu,
                               Strip(aKunde.KundeInformiert),
                               aKunde.InterCompanyKz,
                               aKunde.CreateUser,
                               TConvertDatum.StaticIntDateToDateTime(aKunde.CreateDate),
                               aKunde.UpdateUser,
                               TConvertDatum.StaticIntDateToDateTime(aKunde.UpdateDate),
                               aKunde.FibuKuNr,
                               mDruckPBNichtNotig,
                               mRechnungszeit,
                               aKunde.FixParaPreisNr,
                               smallint(aKunde.KeineGedruckteRg),
                               mRecID);
end;

/// <summary>
/// Deaktiviere alle Kunden, für es keine Rechnung oder Probe nach dem 01.01.2025 gibt.
/// </summary>
class procedure TKundeManager.StaticDeaktivere;
var
  mKundeManager: TKundeManager;
  mStichtag: TDatetime;
begin
  mStichtag := StrToDateTime('01.01.2025');

  if not TDatumForm.StaticSelectDatumScreenCenter(mStichtag)then
    exit;

  if not LadisJaNein(Format('Alle Kunden, die ab dem %s keine Proben oder Rechnungen haben und keine "vorläufigen" Kunden sind, deaktivieren?',[FormatDateTime('dd.mm.yyyy',mStichtag)])) then
    exit;

  mKundeManager := TKundeManager.Create();
  try
    if mKundeManager.LadisKundeData.LadeKundenOhneAktionVorStichtag(mStichtag) then
      mKundeManager.DoKundenDaten(function(var aKunde: KundenType; var aInfo: string):Boolean
                                  begin
                                    if not (mKundeManager.LadisKundeData.qrKundenOhneAktionVorStichtag.Locate('Nummer',aKunde.Nummer,[])) then
                                      exit;
                                    if (aKunde.Deaktiviert <> 1)and(aKunde.Sperrflag <> 2)
                                    then begin
                                      aKunde.Deaktiviert := 1;
                                      aInfo := Format('%d;Kunde-Nr: %d %s -> Deaktiviert.',[aKunde.Nummer,aKunde.Nummer, Strip(aKunde.Firma)]);
                                      result := true;
                                    end
                                    else
                                      result := false;
                                  end,
                                  'Prüfen Kunden-Deaktivierung'
                                 );
  finally
    mKundeManager.Free;
  end;
end;

/// Exportiert alle Kunden aus Ladis in die DB 
class procedure TKundeManager.StaticExport;
var
  mKundeManager: TKundeManager;
begin
  mKundeManager := TKundeManager.Create();
  try
    mKundeManager.LadisKundeData.LadeAlleKunden;
    mKundeManager.DoKundenDaten(function(var aKunde: KundenType; var aInfo: string):Boolean
                                begin
                                  try
                                    mKundeManager.SpeicherKunde(aKunde)
                                  except
                                    on E:Exception
                                    do aInfo := Format('Kunde-Nr. %d -> %s',[aKunde.Nummer,E.Message]);
                                  end;
                                end,
                                'Export aller Kunden in DB'
                               );
  finally
    mKundeManager.Free;
  end;
end;

class procedure TKundeManager.StaticInitXML(const aConnectionString: string);
var
  mKundeDB: TKundeEx;
  mKunde : KundenType;
  ms : TMemorystream;
  mInfo : TInfoTextanzeige;
  mx,i,sn: integer;
begin
  mKundeDB := TKundeEx.Create(aConnectionString);
  ms:=TMemorystream.Create;
  Application.CreateForm(TInfoTextanzeige,mInfo);
  try
    mKundeDB.LadeAlleKunden;
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    mInfo.SetMax(mx,'Kunden-Daten');
    for i:=mx-1 downto 0 do
    begin
      mInfo.Up;
      ms.Position:=i*4;
      ms.Read(sn,4);
      LoadKunde(sn,mKunde);

      if not mKundeDB.KundeSelectQuery.Locate('Nummer',mKunde.Nummer,[])
      then begin
//        mKundeDB.IU_Kunde_V(mKunde.Nummer,
//                            ZugriffKomplettName,
//                            now,
//                            integer(mKunde.RechZeit_u_koPBn > 4),
//                            mKundeDB.KundeSelectQuery.FieldByName('WirkstoffeInPB').AsInteger,
//                            mKundeDB.KundeSelectQuery.FieldByName('ZusatzInfoWeglassen').AsInteger,
//                            mKundeDB.KundeSelectQuery.FieldByName('KompletterAuftragInPB').AsInteger,
//                            mKundeDB.KundeSelectQuery.FieldByName('AnalyseNameInPbDateiname').AsInteger,
//                            mKundeDB.KundeSelectQuery.FieldByName('CsvExport').AsInteger,
//                            mKundeDB.KundeSelectQuery.FieldByName('AnalyseNameInPbDateiname').AsInteger, Integer(mKunde.EinXML),
//                            Integer(mKunde.AutoXML),
//                            Integer(mKunde.Probenbezeichnung1_In_PB_PDF),
//                            Integer(mKunde.ExportToExcel),
//                            Integer(mKunde.PB_PerFTP),
//                            Integer(mKunde.EigeneParameter)
//                            );

      end else
      begin
        mKundeDB.KundeSelectQuery.Edit;
        mKundeDB.KundeSelectQuery.FieldByName('Probenbezeichnung1_In_PB_PDF').AsInteger := Integer(mKunde.Probenbezeichnung1_In_PB_PDF);
        mKundeDB.KundeSelectQuery.FieldByName('ExportToExcel').AsInteger := Integer(mKunde.ExportToExcel);
        mKundeDB.KundeSelectQuery.FieldByName('PB_PerFTP').AsInteger := Integer(mKunde.PB_PerFTP);
        mKundeDB.KundeSelectQuery.FieldByName('EigeneParameter').AsInteger := Integer(mKunde.EigeneParameter);
        mKundeDB.KundeSelectQuery.Post;
      end;//if
    end;//for
  finally
    ms.Free;
    mInfo.Close;
    mKundeDB.Free;
  end;
end;

/// Zahlziel aller Kundendaten in Ladis ändern.
class procedure TKundeManager.StaticInitZahlziel;
var
  mKundeManager: TKundeManager;
begin
  mKundeManager := TKundeManager.Create();
  try
    mKundeManager.DoKundenDaten(function(var aKunde: KundenType; var aInfo: string):Boolean
                                begin
                                  if (aKunde.NettoTage <= 0)
                                  then begin
                                    aKunde.NettoTage := 14;
                                    aInfo := Format('Kunde-Nr: %d %s -> Nettotage auf 14 gesetzt.',[aKunde.Nummer, Strip(aKunde.Firma)]);
                                    result := true;
                                  end
                                  else begin
                                    aInfo := Format('Kunde-Nr: %d %s -> KEINE Änderung! Nettotage bleiben %d.',[aKunde.Nummer, Strip(aKunde.Firma), aKunde.NettoTage]);
                                    result := false;
                                  end;
                                end,
                                'Initialisiere Nettotage'
                               );
  finally
    mKundeManager.Free;
  end;
end;

class procedure TKundeManager.StaticLoescheKunde(aKundeNr: Integer);
var
  mKundeManager: TKundeManager;
begin
  mKundeManager := TKundeManager.Create();
  try
    mKundeManager.LoescheKunde(aKundeNr);
  finally
    mKundeManager.Free;
  end;
end;

class procedure TKundeManager.StaticSpeicherKunde(aKunde: KundenType);
var
  mKundeManager: TKundeManager;
begin
  mKundeManager := TKundeManager.Create();
  try
    mKundeManager.SpeicherKunde(aKunde);
  finally
    mKundeManager.Free;
  end;
end;

end.
