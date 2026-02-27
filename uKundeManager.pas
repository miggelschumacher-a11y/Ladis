unit uKundeManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uKundeEx, Typen, dLadisKunde;

type
  TDoKundenFn = reference to function(var aKunde: KundenType; var aInfo: string):Boolean;

  TKundeManager = class(TObject)
  strict private
    {{
    Alle Kundendaten aus Ladis ändern.
    }
    procedure DoKundenDaten(aDoKundenFn: TDoKundenFn; const aTitel: string; aSaveToLadisStruktur: Boolean = true);
  private
    fLadisKundeData: TLadisKundeData;
  public
    constructor Create;
    destructor Destroy; override;
    class procedure StaticInitXML(const aConnectionString: string); static;
    {{
    Zahlziel aller Kundendaten in Ladis ändern.
    }
    class procedure StaticInitZahlziel; static;
    {{
    Exportiert alle Kunden aus Ladis in die DB 
    }
    class procedure StaticExport; static;
    property LadisKundeData: TLadisKundeData read fLadisKundeData;
  end;


implementation


uses InfoText, Sonstig, Calls, uProtokoll, uDatei, uEMail,  uConvertDatum, uString;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TKundeManager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TKundeManager.Create;
begin
  inherited Create;
  fLadisKundeData := TLadisKundeData.Create(nil);
end;

destructor TKundeManager.Destroy;
begin
  FreeAndNil(fLadisKundeData);
  inherited Destroy;
end;

{{
Alle Kundendaten aus Ladis ändern.
}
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

{{
Exportiert alle Kunden aus Ladis in die DB 
}
class procedure TKundeManager.StaticExport;
var
  mKundeManager: TKundeManager;
begin
  mKundeManager := TKundeManager.Create();
  try
    mKundeManager.LadisKundeData.LadeAlleKunden;
    mKundeManager.DoKundenDaten(function(var aKunde: KundenType; var aInfo: string):Boolean
                                var
                                  s: astring;
                                  mRechnungszeit,
                                  mDruckPBNichtNotig: integer;
                                begin
                                  try
                                    if(aKunde.Nummer <= 0)
                                    then exit;

                                    mKundeManager.LadisKundeData.qrAlleKunden.Locate('Nummer',aKunde.Nummer,[]);

                                    if (aKunde.RechZeit_u_koPBn > 4) then
                                    begin
                                      mDruckPBNichtNotig := 1;
                                      mRechnungszeit := aKunde.RechZeit_u_koPBn-5;
                                    end else
                                    begin
                                      mDruckPBNichtNotig := 0;
                                      mRechnungszeit := aKunde.RechZeit_u_koPBn;
                                    end;//if

                                    mKundeManager.LadisKundeData.SpeicherKunde(aKunde.Nummer,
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
                                                                               mKundeManager.LadisKundeData.qrAlleKunden.FieldByName('REC_ID').AsInteger);
//                                    then mKundeManager.LadisKundeData.qrAlleKunden.Edit
//                                    else mKundeManager.LadisKundeData.qrAlleKunden.Insert;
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

{{
Zahlziel aller Kundendaten in Ladis ändern.
}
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

end.
