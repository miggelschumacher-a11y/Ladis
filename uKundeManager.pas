unit uKundeManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uKundeEx, Typen;

type
  TDoKundenFn = reference to function(var aKunde: KundenType; var aInfo: string):Boolean;

  TKundeManager = class(TObject)
  strict private
    {{
    Alle Kundendaten aus Ladis ändern.
    }
    procedure DoKundenDaten(aDoKundenFn: TDoKundenFn; const aTitel: string);
  public
    class procedure StaticInitXML(const aConnectionString: string); static;
    {{
    Zahlziel aller Kundendaten in Ladis ändern.
    }
    class procedure StaticInitZahlziel; static;
  end;


implementation


uses InfoText, Sonstig, Calls, uProtokoll, uDatei, uEMail;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TKundeManager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
{{
Alle Kundendaten aus Ladis ändern.
}
procedure TKundeManager.DoKundenDaten(aDoKundenFn: TDoKundenFn; const aTitel: string);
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
      then SaveKunde(mSatzNr,mKunde);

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
