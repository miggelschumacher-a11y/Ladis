unit uChangeLogKunde;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  dChangeLog, Typen, Data.DB, uChangeLogManager;

type
  TChangeLogKunde = class(TChangeLogManager, IChangeLog)
  private
    fOrgDaten: KundenType;
  public
    constructor CreateChangeLogKunde(aOrgDaten: KundenType; aOrgDataset: TDataset);
    procedure CheckLadisKunden(var aAktuelleDaten; aDatum: TDateTime); overload;
  end;


implementation

uses
  Calls, Sonstig, Rtti;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TChangeLogKunde ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TChangeLogKunde.CreateChangeLogKunde(aOrgDaten: KundenType; aOrgDataset: TDataset);
begin
  inherited Create(TChangeHistoryKategorie01.chkKunde);
  onCheckLadis := CheckLadisKunden;
  fOrgDaten := aOrgDaten;
  ChangeLogData.InitCmpData(aOrgDataset);
end;

procedure TChangeLogKunde.CheckLadisKunden(var aAktuelleDaten; aDatum: TDateTime);
const
  cInfoPrefix = 'Ladis-Struktur -> ';
var
  mAktuelleDaten: KundenType;
  fRttiContext : TRttiContext;
  fRttiFields : TArray<TRttiField>;
  s: string;
  i: integer;
begin
  mAktuelleDaten := KundenType(aAktuelleDaten);

  fRttiContext := TRttiContext.Create;
  try
    fRttiFields := fRttiContext.GetType(TypeInfo(KundenType)).GetFields;
    for i := 0 to High(fRttiFields) do
    begin
     try 
       if(   (fRttiFields[i].Name = 'Lieferadresse')
           or (fRttiFields[i].Name = 'Rechnungadresse')
           or (fRttiFields[i].Name = 'Berichtadresse')
           or (fRttiFields[i].Name = 'Felder_geaendert')
           or (fRttiFields[i].Name = 'Ansprechpartner')
           or (fRttiFields[i].Name = 'Sonstiges')
           or (fRttiFields[i].Name = 'Notizen')
           or (fRttiFields[i].Name = 'Reserve1')
           or (fRttiFields[i].Name = 'FaktuNotizen')
           or (fRttiFields[i].Name = 'PruefberichtNotizen')
           or (fRttiFields[i].Name = 'ProbeneingangNotizen')
           or (fRttiFields[i].Name = 'BerichtPdfEmail')
           or (fRttiFields[i].Name = 'FaktuNotizen2')
           or (fRttiFields[i].Name = 'PaNotizen')
           or (fRttiFields[i].Name = 'AnaUnterAuftr')
           )
        then Continue;

        if (fRttiFields[i].GetValue(@mAktuelleDaten).ToString <> fRttiFields[i].GetValue(@fOrgDaten).ToString)
        then NeuerEintrag( aDatum // GeaendertAm
                          ,fChangeHistoryKategorie01 // Kategorie01
                          ,Calls.ZugriffKomplettName // aGeaendertVon
                          ,fRttiFields[i].GetValue(@mAktuelleDaten).ToString // NewValue
                          ,fRttiFields[i].GetValue(@fOrgDaten).ToString // OldValue
                          ,cInfoPrefix + 'Nummer' // info
                          );
      except
        on E: Exception 
        do LadisMessage('TChangeLogKunde.CheckLadisKunden'+#13#10+fRttiFields[i].Name+#13#10+E.Message);
      end;  
    end;  //for
  finally
    fRttiContext.Free;
  end;

//  if(fOrgDaten.Nummer <> mAktuelleDaten.Nummer)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,IntToStr(mAktuelleDaten.Nummer) // NewValue
//                    ,IntToStr(fOrgDaten.Nummer) // OldValue
//                    ,cInfoPrefix + 'Nummer' // info
//                    );
//  if(fOrgDaten.Kategorie_ <> mAktuelleDaten.Kategorie_)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,IntToStr(mAktuelleDaten.Kategorie_) // NewValue
//                    ,IntToStr(fOrgDaten.Kategorie_) // OldValue
//                    ,cInfoPrefix + 'Kategorie_' // info
//                    );
//  if(fOrgDaten.LKuerzel <> mAktuelleDaten.LKuerzel)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.LKuerzel) // NewValue
//                    ,Strip(fOrgDaten.LKuerzel) // OldValue
//                    ,cInfoPrefix + 'LKuerzel' // info
//                    );
//  if(fOrgDaten.Firma <> mAktuelleDaten.Firma)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Firma) // NewValue
//                    ,Strip(fOrgDaten.Firma) // OldValue
//                    ,cInfoPrefix + '' // info
//                    );
//  if(fOrgDaten.Zusatz1 <> mAktuelleDaten.Zusatz1)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Zusatz1) // NewValue
//                    ,Strip(fOrgDaten.Zusatz1) // OldValue
//                    ,cInfoPrefix + 'Firma' // info
//                    );
//  if(fOrgDaten.LStrasse <> mAktuelleDaten.LStrasse)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.LStrasse) // NewValue
//                    ,Strip(fOrgDaten.LStrasse) // OldValue
//                    ,cInfoPrefix + 'LStrasse' // info
//                    );
//
//  if(fOrgDaten.LandKz <> mAktuelleDaten.LandKz)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.LandKz) // NewValue
//                    ,Strip(fOrgDaten.LandKz) // OldValue
//                    ,cInfoPrefix + 'LandKz' // info
//                    );
//  if(fOrgDaten.Plz <> mAktuelleDaten.Plz)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Plz) // NewValue
//                    ,Strip(fOrgDaten.Plz) // OldValue
//                    ,cInfoPrefix + 'Plz' // info
//                    );
//  if(fOrgDaten.Ort <> mAktuelleDaten.Ort)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Ort) // NewValue
//                    ,Strip(fOrgDaten.Ort) // OldValue
//                    ,cInfoPrefix + 'Ort' // info
//                    );
//  if(fOrgDaten.Postfach <> mAktuelleDaten.Postfach)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Postfach) // NewValue
//                    ,Strip(fOrgDaten.Postfach) // OldValue
//                    ,cInfoPrefix + 'Postfach' // info
//                    );
//  if(fOrgDaten.PostfachPlz <> mAktuelleDaten.PostfachPlz)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.PostfachPlz) // NewValue
//                    ,Strip(fOrgDaten.PostfachPlz) // OldValue
//                    ,cInfoPrefix + 'PostfachPlz' // info
//                    );
//  if(fOrgDaten.Telefon <> mAktuelleDaten.Telefon)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Telefon) // NewValue
//                    ,Strip(fOrgDaten.Telefon) // OldValue
//                    ,cInfoPrefix + 'Telefon' // info
//                    );
//  if(fOrgDaten.Telefax <> mAktuelleDaten.Telefax)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Telefax) // NewValue
//                    ,Strip(fOrgDaten.Telefax) // OldValue
//                    ,cInfoPrefix + 'Telefax' // info
//                    );
//  if(fOrgDaten.eMail <> mAktuelleDaten.eMail)
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.eMail) // NewValue
//                    ,Strip(fOrgDaten.eMail) // OldValue
//                    ,cInfoPrefix + 'eMail' // info
//                    );
//  if(fOrgDaten.Lieferadresse.Firma <> mAktuelleDaten.Lieferadresse.Firma
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Lieferadresse.Firma) // NewValue
//                    ,Strip(fOrgDaten.Lieferadresse.Firma) // OldValue
//                    ,cInfoPrefix + 'Lieferadresse.Firma'// info
//                    );
//  if(fOrgDaten.Lieferadresse.Zusatz <> mAktuelleDaten.Lieferadresse.Zusatz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Lieferadresse.Zusatz) // NewValue
//                    ,Strip(fOrgDaten.Lieferadresse.Zusatz) // OldValue
//                    ,cInfoPrefix + 'Lieferadresse.Zusatz'// info
//                    );
//  if(fOrgDaten.Lieferadresse.Strasse <> mAktuelleDaten.Lieferadresse.Strasse
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Lieferadresse.Strasse) // NewValue
//                    ,Strip(fOrgDaten.Lieferadresse.Strasse) // OldValue
//                    ,cInfoPrefix + 'Lieferadresse.Strasse'// info
//                    );
//  if(fOrgDaten.Lieferadresse.LandKz <> mAktuelleDaten.Lieferadresse.LandKz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Lieferadresse.LandKz) // NewValue
//                    ,Strip(fOrgDaten.Lieferadresse.LandKz) // OldValue
//                    ,cInfoPrefix + 'Lieferadresse.LandKz'// info
//                    );
//  if(fOrgDaten.Lieferadresse.Plz <> mAktuelleDaten.Lieferadresse.Plz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Lieferadresse.Plz) // NewValue
//                    ,Strip(fOrgDaten.Lieferadresse.Plz) // OldValue
//                    ,cInfoPrefix + 'Lieferadresse.Plz'// info
//                    );
//  if(fOrgDaten.Lieferadresse.Ort <> mAktuelleDaten.Lieferadresse.Ort
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Lieferadresse.Ort) // NewValue
//                    ,Strip(fOrgDaten.Lieferadresse.Ort) // OldValue
//                    ,cInfoPrefix + 'Lieferadresse.Ort'// info
//                    );
//  if(fOrgDaten.Rechnungadresse.Firma <> mAktuelleDaten.Rechnungadresse.Firma
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Rechnungadresse.Firma) // NewValue
//                    ,Strip(fOrgDaten.Rechnungadresse.Firma) // OldValue
//                    ,cInfoPrefix + 'Rechnungadresse.Firma'// info
//                    );
//  if(fOrgDaten.Rechnungadresse.Zusatz <> mAktuelleDaten.Rechnungadresse.Zusatz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Rechnungadresse.Zusatz) // NewValue
//                    ,Strip(fOrgDaten.Rechnungadresse.Zusatz) // OldValue
//                    ,cInfoPrefix + 'Rechnungadresse.Zusatz'// info
//                    );
//  if(fOrgDaten.Rechnungadresse.Strasse <> mAktuelleDaten.Rechnungadresse.Strasse
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Rechnungadresse.Strasse) // NewValue
//                    ,Strip(fOrgDaten.Rechnungadresse.Strasse) // OldValue
//                    ,cInfoPrefix + 'Rechnungadresse.Strasse'// info
//                    );
//  if(fOrgDaten.Rechnungadresse.LandKz <> mAktuelleDaten.Rechnungadresse.LandKz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Rechnungadresse.LandKz) // NewValue
//                    ,Strip(fOrgDaten.Rechnungadresse.LandKz) // OldValue
//                    ,cInfoPrefix + 'Rechnungadresse.LandKz'// info
//                    );
//  if(fOrgDaten.Rechnungadresse.Plz <> mAktuelleDaten.Rechnungadresse.Plz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Rechnungadresse.Plz) // NewValue
//                    ,Strip(fOrgDaten.Rechnungadresse.Plz) // OldValue
//                    ,cInfoPrefix + 'Rechnungadresse.Plz'// info
//                    );
//  if(fOrgDaten.Rechnungadresse.Ort <> mAktuelleDaten.Rechnungadresse.Ort
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Rechnungadresse.Ort) // NewValue
//                    ,Strip(fOrgDaten.Rechnungadresse.Ort) // OldValue
//                    ,cInfoPrefix + 'Rechnungadresse.Ort'// info
//                    );
//  if(fOrgDaten.Berichtadresse.Firma <> mAktuelleDaten.Berichtadresse.Firma
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Berichtadresse.Firma) // NewValue
//                    ,Strip(fOrgDaten.Berichtadresse.Firma) // OldValue
//                    ,cInfoPrefix + 'Berichtadresse.Firma'// info
//                    );
//  if(fOrgDaten.Berichtadresse.Zusatz <> mAktuelleDaten.Berichtadresse.Zusatz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Berichtadresse.Zusatz) // NewValue
//                    ,Strip(fOrgDaten.Berichtadresse.Zusatz) // OldValue
//                    ,cInfoPrefix + 'Berichtadresse.Zusatz'// info
//                    );
//  if(fOrgDaten.Berichtadresse.Strasse <> mAktuelleDaten.Berichtadresse.Strasse
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Berichtadresse.Strasse) // NewValue
//                    ,Strip(fOrgDaten.Berichtadresse.Strasse) // OldValue
//                    ,cInfoPrefix + 'Berichtadresse.Strasse'// info
//                    );
//  if(fOrgDaten.Berichtadresse.LandKz <> mAktuelleDaten.Berichtadresse.LandKz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Berichtadresse.LandKz) // NewValue
//                    ,Strip(fOrgDaten.Berichtadresse.LandKz) // OldValue
//                    ,cInfoPrefix + 'Berichtadresse.LandKz'// info
//                    );
//  if(fOrgDaten.Rechnungadresse.Plz <> mAktuelleDaten.Rechnungadresse.Plz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Rechnungadresse.Plz) // NewValue
//                    ,Strip(fOrgDaten.Rechnungadresse.Plz) // OldValue
//                    ,cInfoPrefix + 'Rechnungadresse.Plz'// info
//                    );
//  if(fOrgDaten.Rechnungadresse.Ort <> mAktuelleDaten.Rechnungadresse.Ort
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.Rechnungadresse.Ort) // NewValue
//                    ,Strip(fOrgDaten.Rechnungadresse.Ort) // OldValue
//                    ,cInfoPrefix + 'Rechnungadresse.Ort'// info
//                    );
//  if(fOrgDaten.FTPVerz <> mAktuelleDaten.FTPVerz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.FTPVerz) // NewValue
//                    ,Strip(fOrgDaten.FTPVerz) // OldValue
//                    ,cInfoPrefix + 'FTPVerz'// info
//                    );
//  if(fOrgDaten.FTPVerz <> mAktuelleDaten.FTPVerz
//  then NeuerEintrag( aDatum // GeaendertAm
//                    ,fChangeHistoryKategorie01 // Kategorie01
//                    ,Calls.ZugriffKomplettName // aGeaendertVon
//                    ,Strip(mAktuelleDaten.FTPVerz) // NewValue
//                    ,Strip(fOrgDaten.FTPVerz) // OldValue
//                    ,cInfoPrefix + 'FTPVerz'// info
//                    );
//  for I := i to Length(mAktuelleDaten.Ansprechpartner)
//  do begin
//    if(fOrgDaten.Ansprechpartner[i].Anrede <> mAktuelleDaten.Ansprechpartner[i].Anrede
//    then NeuerEintrag( aDatum // GeaendertAm
//                      ,fChangeHistoryKategorie01 // Kategorie01
//                      ,Calls.ZugriffKomplettName // aGeaendertVon
//                      ,Strip(mAktuelleDaten.FTPVerz) // NewValue
//                      ,Strip(fOrgDaten.FTPVerz) // OldValue
//                      ,cInfoPrefix + 'FTPVerz'// info
//                      );
//
//  end;//for
end;



end.
