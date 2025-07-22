unit uRechnungErstellen;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uProbenAnalysePA,
  dWorkInProgress, uProtokoll, dDB, Data.DB, Data.Win.ADODB;

type
  TRechnung = class(TProbenAnalysePA)
  end;

  TRechnungListe = class(TProbenAnalysePA_Liste)
  end;

  TRechnungErstellen = class(TInterfacedObject)
  private
    fRechnungListe: TRechnungListe;
    fProtokoll: TProtokoll;
    fWorkInProgressData: TWorkInProgressData;
    procedure MakeInvoicesPrim(aDataset: TDataset);
  public
    constructor Create;
    destructor Destroy; override;
    procedure MakeInvoices(aAfterLoadPrc: TAfterLoad);
    property RechnungListe: TRechnungListe read fRechnungListe;
    property Protokoll: TProtokoll read fProtokoll;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
  end;


implementation

uses
  uEmail, uDatei;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TRechnungErstellen **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TRechnungErstellen.Create;
begin
  inherited Create;
  fRechnungListe := TRechnungListe.Create();
  fProtokoll := TProtokoll.Create( ExtractFilePath(ParamStr(0)) +'Rechnung erstellen'
                                   ,'Rechnung-Erstellen'
                                   ,'.prot' // Prot-Datei-Extension
                                   ,30 // Dateien, die älter als 30 Tage sind, werden gelöscht
                                   , 100000 // MaxProtZeilen
                                   ,uqfTag
                                   ,' --- Start-Rechnung erstellen' // HeaderSuffix,
                                   ,' --- End-Rechnung erstellen' // FooterSuffix
                                   ,TEmail.TEmailTyp.RechnungErstellen
                                   ,'Fehler beim "Rechnung erstellen"');
  fWorkInProgressData := TWorkInProgressData.Create(nil);
end;

destructor TRechnungErstellen.Destroy;
begin
  FreeAndNil(fWorkInProgressData);
  FreeAndNil(fProtokoll);
  FreeAndNil(fRechnungListe);
  inherited Destroy;
end;

procedure TRechnungErstellen.MakeInvoices(aAfterLoadPrc: TAfterLoad);
begin
  Protokoll.ProtokollStart;
  try
    // Wenn LadeArchivNichtFakturiert Daten gefunden hat, wird MakeInvoicesPrim ausgeführt
    if not WorkInProgressData.LadeArchivNichtFakturiert(MakeInvoicesPrim)
    then begin
      Protokoll.AddProtokollEintrag('Kein Daten zum Fakturieren gefunden!');
      exit;
    end;//if
  finally
    Protokoll.ProtokollEnde;
  end;
end;

procedure TRechnungErstellen.MakeInvoicesPrim(aDataset: TDataset);
begin
  // Hier jetzt die Daten für Docuware/Sage erstellen
  aDataset.First;
  while not aDataset.Eof
  do begin
    try

    finally
      aDataset.Next;
    end;
  end;//while
end;



end.
