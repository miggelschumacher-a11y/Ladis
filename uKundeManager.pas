unit uKundeManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uKundeEx;

type
  TKundeManager = class(TObject)
  public
    {{
    Alle Kundendaten aus Ladis in der DB anlegen oder ändern.
    }
    class procedure StaticInitXML(const aConnectionString: string); static;
  end;


implementation


uses Typen, InfoText, Sonstig, Calls, uExport;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TKundeManager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
{{
Alle Kundendaten aus Ladis in der DB anlegen oder ändern.
}
class procedure TKundeManager.StaticInitXML(const aConnectionString: string);
var
  mKundeDB: TKundeEx;
  mKunde : KundenType;
  ms : TMemorystream;
  mInfo : TInfoTextanzeige;
  mx,i,sn: integer;
begin
  mKundeDB := TKundeEx.Create(aConnectionString);
  try
    mKundeDB.LadeAlleKunden;
    ms:=TMemorystream.Create;
    Application.CreateForm(TInfoTextanzeige,mInfo);
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    mInfo.SetMax(mx,'DB-Kunden-Initialsieren');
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
      break;
    end;//for
  finally
    ms.Free;
    mInfo.Close;
    mKundeDB.Free;
  end;
end;



end.
