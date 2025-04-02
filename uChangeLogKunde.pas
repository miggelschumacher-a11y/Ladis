unit uChangeLogKunde;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  dChangeLog, Typen, Data.DB, uChangeLogManager,Rtti;

type
  TChangeLogKunde = class(TChangeLogManager, IChangeLog)
  private
    fOrgDaten: KundenType;
    procedure CheckAdresse(aAktuelleDaten, aOrigDaten: TFirmaAdresse; aDatum: TDateTime; const aAdressInfo: string); overload;
    procedure CheckSonstiges(aAktuelleDaten, aOrigDaten: TKundeSonstiges; aDatum: TDateTime; const aKundeSonstigesInfo: string); overload;
    procedure CheckUnterauftrag(aAktuelleDaten, aOrigDaten: TAnaUnterAuftr; aDatum: TDateTime; const aUnterAuftrInfo: string); overload;
  public
    constructor CreateChangeLogKunde(aOrgDaten: KundenType; aOrgDataset: TDataset);
    procedure CheckLadisKunden(var aAktuelleDaten; aDatum: TDateTime); overload;
  end;


implementation

uses
  Calls, Sonstig;

const
  cInfo = 'Ladis-KundenType -> ';

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TChangeLogKunde ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TChangeLogKunde.CreateChangeLogKunde(aOrgDaten: KundenType; aOrgDataset: TDataset);
begin
  inherited Create(TChangeHistoryKategorie01.chkKunde,aOrgDaten.Nummer);
  onCheckLadis := CheckLadisKunden;
  fOrgDaten := aOrgDaten;
  ChangeLogData.InitCmpData(aOrgDataset);
end;

procedure TChangeLogKunde.CheckAdresse(aAktuelleDaten, aOrigDaten: TFirmaAdresse; aDatum: TDateTime; const aAdressInfo: string);
var
  fRttiContext : TRttiContext;
  fRttiFields : TArray<TRttiField>;
  i: integer;
begin
  fRttiContext := TRttiContext.Create;
  try
    fRttiFields := fRttiContext.GetType(TypeInfo(TFirmaAdresse)).GetFields;
    for i := 0 to High(fRttiFields) do
    begin
      try
        CheckRttiField(fRttiFields[i],
                       aAktuelleDaten,
                       aOrigDaten,
                       aDatum,
                       cInfo + aAdressInfo + ' -> '
                       );
      except
        on E: Exception
        do LadisMessage('TChangeLogKunde.CheckAdresse'+#13#10+fRttiFields[i].Name+#13#10+E.Message);
      end;
    end;  //for
  finally
    fRttiContext.Free;
  end;
end;

procedure TChangeLogKunde.CheckLadisKunden(var aAktuelleDaten; aDatum: TDateTime);
var
  mAktuelleDaten: KundenType;
  fRttiContext : TRttiContext;
  fRttiFields : TArray<TRttiField>;
  i,j: integer;
begin
  mAktuelleDaten := KundenType(aAktuelleDaten);
  fRttiContext := TRttiContext.Create;
  try
    fRttiFields := fRttiContext.GetType(TypeInfo(KundenType)).GetFields;
    for i := 0 to High(fRttiFields)
    do begin
     try
       // Nicht beachten
       if(    (fRttiFields[i].Name = 'Felder_geaendert')
           or (fRttiFields[i].Name = 'Ansprechpartner')
           or (fRttiFields[i].Name = 'Reserve1')
           or (fRttiFields[i].Name = 'Aenderungsdat')
           or (fRttiFields[i].Name = 'UpdateUser')
           or (fRttiFields[i].Name = 'UpdateDate')
           // Wird in DB verwaltet
           or (fRttiFields[i].Name = 'EigeneParameter')
           // Wird in DB verwaltet
           or (fRttiFields[i].Name = 'ExportToExcel')
           // Wird in DB verwaltet
           or (fRttiFields[i].Name = 'EinXML')
           // Wird in DB verwaltet
           or (fRttiFields[i].Name = 'AutoXML')
           // Wird in DB verwaltet
           or (fRttiFields[i].Name = 'Probenbezeichnung1_In_PB_PDF')
           // Wird in DB verwaltet
           or (fRttiFields[i].Name = 'ExportToExcel')
           // Wird in DB verwaltet
           or (fRttiFields[i].Name = 'PB_PerFTP')
           )
       then Continue;

       if(fRttiFields[i].Name = 'Lieferadresse')
       then begin
         CheckAdresse(mAktuelleDaten.Lieferadresse,
                      fOrgDaten.Lieferadresse,
                      aDatum,
                      'Lieferadresse');
         Continue;
       end;//if

       if(fRttiFields[i].Name = 'Rechnungadresse')
       then begin
         CheckAdresse(mAktuelleDaten.Rechnungadresse,
                      fOrgDaten.Rechnungadresse,
                      aDatum,
                      'Rechnungadresse');
         Continue;
       end;//if

       if(fRttiFields[i].Name = 'AnaUnterAuftr')
       then begin
         for j := 0 to High(mAktuelleDaten.AnaUnterAuftr)
         do begin
           CheckUnterauftrag(mAktuelleDaten.AnaUnterAuftr[j],
                             fOrgDaten.AnaUnterAuftr[j],
                             aDatum,
                             'Unterauftrag-'+IntToStr(j));
         end;//for
         Continue;
       end;//if

       if(fRttiFields[i].Name = 'Sonstiges')
       then begin
         CheckSonstiges(mAktuelleDaten.Sonstiges,
                        fOrgDaten.Sonstiges,
                        aDatum,
                        'Sonstiges');
         Continue;
       end;//if

       CheckRttiField(fRttiFields[i],
                      mAktuelleDaten,
                      fOrgDaten,
                      aDatum,
                      cInfo);
      except
        on E: Exception
        do LadisMessage('TChangeLogKunde.CheckLadisKunden'+#13#10+fRttiFields[i].Name+#13#10+E.Message);
      end;
    end;  //for
  finally
    fRttiContext.Free;
  end;
end;

procedure TChangeLogKunde.CheckSonstiges(aAktuelleDaten, aOrigDaten: TKundeSonstiges; aDatum: TDateTime; const aKundeSonstigesInfo: string);
var
  fRttiContext : TRttiContext;
  fRttiFields : TArray<TRttiField>;
  i: integer;
begin
  fRttiContext := TRttiContext.Create;
  try
    fRttiFields := fRttiContext.GetType(TypeInfo(TKundeSonstiges)).GetFields;
    for i := 0 to High(fRttiFields) do
    begin
      try
        CheckRttiField(fRttiFields[i],
                       aAktuelleDaten,
                       aOrigDaten,
                       aDatum,
                       cInfo + aKundeSonstigesInfo + ' -> '
                       );
      except
        on E: Exception
        do LadisMessage('TChangeLogKunde.CheckSonstiges'+#13#10+fRttiFields[i].Name+#13#10+E.Message);
      end;
    end;  //for
  finally
    fRttiContext.Free;
  end;
end;

procedure TChangeLogKunde.CheckUnterauftrag(aAktuelleDaten, aOrigDaten: TAnaUnterAuftr; aDatum: TDateTime; const aUnterAuftrInfo: string);
var
  fRttiContext : TRttiContext;
  fRttiFields : TArray<TRttiField>;
  i: integer;
begin
  fRttiContext := TRttiContext.Create;
  try
    fRttiFields := fRttiContext.GetType(TypeInfo(TAnaUnterAuftr)).GetFields;
    for i := 0 to High(fRttiFields) do
    begin
      try
        CheckRttiField(fRttiFields[i],
                       aAktuelleDaten,
                       aOrigDaten,
                       aDatum,
                       cInfo + aUnterAuftrInfo + ' -> '
                       );
      except
        on E: Exception
        do LadisMessage('TChangeLogKunde.CheckUnterauftrag'+#13#10+fRttiFields[i].Name+#13#10+E.Message);
      end;
    end;  //for
  finally
    fRttiContext.Free;
  end;
end;

end.
