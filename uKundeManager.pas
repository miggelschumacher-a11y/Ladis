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
  mx,i,sn, mID: integer;
  mAngelegtAm: TDateTime;
  mAngelegtVon: string;
begin
  mKundeDB := TKundeEx.Create(aConnectionString);
  try
    mKundeDB.LadeAlleKunden;
    ms:=TMemorystream.Create;
    Application.CreateForm(TInfoTextanzeige,mInfo);
    mInfo.SetMax(KundenNrVz.Anzahl ,'Kunden-XML-Flags in DB');
    KundenNrVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;
    for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f
      then mInfo.Up;

      ms.Position:=i*4;
      ms.Read(sn,4);
      LoadKunde(sn,mKunde);

      if not mKundeDB.KundeSelectQuery.Locate('Nummer',mKunde.Nummer,[])
      then begin
        mAngelegtAm:= now;
        mAngelegtVon:= ZugriffKomplettName;
        mID := 0;
      end else
      begin
        mAngelegtAm:= mKundeDB.KundeSelectQuery.FieldByName('AngelegtAm').AsDateTime;
        mAngelegtVon:= mKundeDB.KundeSelectQuery.FieldByName('AngelegtVon').AsString;
        mID := mKundeDB.KundeSelectQuery.FieldByName('ID').AsInteger;
      end;//if

      mKundeDB.IU_Kunde_V(mKunde.Nummer,
                          mAngelegtVon,
                          mAngelegtAm,
                          integer(mKunde.RechZeit_u_koPBn > 4),
                          mKundeDB.KundeSelectQuery.FieldByName('WirkstoffeInPB').AsInteger,
                          mKundeDB.KundeSelectQuery.FieldByName('ZusatzInfoWeglassen').AsInteger,
                          mKundeDB.KundeSelectQuery.FieldByName('KompletterAuftragInPB').AsInteger,
                          mKundeDB.KundeSelectQuery.FieldByName('AnalyseNameInPbDateiname').AsInteger,
                          Integer(mKunde.EinXML),
                          Integer(mKunde.AutoXML),
                          mKundeDB.KundeSelectQuery.FieldByName('CsvExport').AsInteger,
                          mID);
    end;
  finally
    ms.Free;
    mInfo.Close;
    mKundeDB.Free;
  end;
end;



end.
