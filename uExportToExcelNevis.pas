unit uExportToExcelNevis;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uExportToExcel, uNevis, Excel_TLB,
  System.Variants, uCheckDateiParameter, Typen, uProbe, uPruefsatz, uPruefsatzListeEx;

type
  TExportToExcelNevis = class(TExportToExcel)
  private
    fDateiParameter: TCheckDateiParameter;
    fPruefsatz: TPruefsatz;
  protected
    procedure CloseExcel; override;
    function GetFirstEmptyRow: Integer; override;
    {{
    Erstellt aus der PI den Excel-Dateinamen.
    Falls es schon eine Datei mit dem Namen gibt,
    wird der Name mit "_" und einer laufenden Nummer
    beginnend mit 1 erweitert.
    }
    procedure MakeFilename; override;
    {{
    Erstellt Spalten-Überschriften gemäß der Vorlage, die der Kunde
    Apisol zur Verfügung gestellt hat.
    }
    procedure MakeHeaderLine(aZeile: Integer = 1); override;
    {{
    Erstellt eine Excel-Zeile. (Für den Export in Nevis-Software)
    }
    procedure MakeRow(aZeile: Integer); override;
    procedure PrepExcelZeilen; override;
  public
    constructor Create(aPruefsatz: TPruefsatz);
    destructor Destroy; override;
    procedure AddExcelExportZeile(aPruefsatz: TPruefsatz; aZeilenData: TObject); override;
    class procedure StaticAddToNevisExcelExportListe(aPI: DWORD; const aBezeichnung1, aBezeichnung2: string; aPara, aExportListe: TStringlist; aPruefSatz: PruefType; aMsgWin: THandle); static;
    class procedure EvalExportToExcel(aProbe: TProbe; aPruefsatzListe: TPruefsatzListeEx; aMsgWin: THandle; aAuftragKundeNr: Integer = 0); static;
    {{
    Die Analysen-Parameter sollen geprüft werden.
    Diese Methode bereitet die Daten so vor, dass die Prüf-Routine sie interpretieren kann.
    Sie braucht die Daten als Typ TStringlist, deren Einträge Objekte
    ebenfalls vom Typ TStringlist sind.
    Diese müssen einen Objekt-Eintrag vonm Typ TPruefsatz haben.
    Alle anderen Einträge sind einfache Strings mit dem Parameternamen.
    Diese Klasse ist ähnlich aufgebaut, allerdings sind in den Sub-Objekten
    nicht einfache Strings der Parameternamen, sonder Objekte vom Typ TNeviszeile.
    }
    procedure Pruefen;
    property DateiParameter: TCheckDateiParameter read fDateiParameter;
    property Pruefsatz: TPruefsatz read fPruefsatz;
  end;


implementation

uses

  Math, System.IOUtils, Sonstig, Calls, uFixPara, uCheckParameter, uAnalyse, uKunde, uStringlistEx, uNevisConst, uPB_XML,
  uParameterDB;

{
*********************************************************************************************************************************************************************************************************************************************** TExportToExcelNevis ************************************************************************************************************************************************************************************************************************************************
}
constructor TExportToExcelNevis.Create(aPruefsatz: TPruefsatz);
begin
  inherited Create();
  fPruefSatz := TPruefSatz.Create(aPruefsatz.LadisPruefsatz,
                                  TAnalyse.Create(aPruefsatz.Analyse.LadisAnalyse),
                                  TKunde.Create(aPruefsatz.Kunde.LadisKunde)  );
  fDateiParameter := TCheckDateiParameter.Create();
end;

destructor TExportToExcelNevis.Destroy;
begin
  fDateiParameter.Free;
  inherited Destroy;
end;

procedure TExportToExcelNevis.AddExcelExportZeile(aPruefsatz: TPruefsatz; aZeilenData: TObject);
var
  mIndex : integer;
  mKey : string;
  mNevisZeilen : TStringlist;
begin
  try
    mKey := TPruefsatzListeEx.MakeKey(aPruefsatz);
    mIndex := fDatenListe.IndexOf(mKey);
    if (mIndex < 0) then
    begin
      mNevisZeilen := TStringlist.Create;
      mNevisZeilen.AddObject(uPruefsatz.cPruefSatz, aPruefsatz.Copy );
      mIndex := fDatenListe.AddObject(mKey, mNevisZeilen);
    end
    else
      mNevisZeilen := TStringlist(fDatenListe.Objects[mIndex]);

    mNevisZeilen.AddObject(TNevisConst.Zeile + IntToStr(mNevisZeilen.Count), aZeilenData as TNevisZeile);
  except
    on E:Exception do
    begin
      self.FehlerListe.Add('Fehler in TExportToExcelNevis.AddExcelExportZeile');
      self.FehlerListe.Add(E.Message);
    end;
  end;
end;

procedure TExportToExcelNevis.CloseExcel;
begin
  inherited CloseExcel;
  if (DateiParameter.Liste.Count > 0) then
  begin
    DateiParameter.Dateiname := fDateiname;
    DateiParameter.Pruefen(DateiParameter.Liste);
  end;
end;

class procedure TExportToExcelNevis.EvalExportToExcel(aProbe: TProbe; aPruefsatzListe: TPruefsatzListeEx; aMsgWin: THandle; aAuftragKundeNr: Integer = 0);
var
  mNevisPara: TStringlistEx;
  mSprache : TSprache;
  mPruefSatz: TPruefsatz;
  mPI: Int64;
  I, j: Integer;
  mExportListe : TStringlistEx;
  mPara: TStringlistEx;
  mExportToExcelNevis : TExportToExcelNevis;
  mNevisZeile : TNevisZeile;
begin
  // MS 20.04.2020
  mNevisPara := TStringlistEx.Create;
  mExportListe := TStringlistEx.Create;
  try
    TryStrToInt64(GetPiKey(aProbe.LadisProbe.PIDat,aProbe.LadisProbe.PILfd),mPI);
    for I := 0 to aPruefsatzListe.Count-1 do
    begin
      mPruefSatz := TPruefsatz(aPruefsatzListe.Objects[i]);
      // Ist der Kunde für den PB-Export nach Excel vorgesehen?
      if mPruefSatz.Kunde.LadisKunde.ExportToExcel then
      begin
        // Der Kunde ist für den PB-Export nach Excel vorgesehen.
        // Handelt es sich um den Kunden aus dem Auftrag?
        if(aAuftragKundeNr > 0)and(mPruefSatz.Kunde.LadisKunde.Nummer = aAuftragKundeNr)then
        begin
          // Es handelt sich um den Kunden aus dem Auftrag.
          // Die Sprache aus dem Auftrag verwenden.
          if istSpracheGesetzt(aProbe.LadisProbe.PBSpracheEx, TSprache.Deutsch) then
            mSprache := TSprache.Deutsch
          else
            mSprache := TSprache.Englisch;
        end
        else
        begin
          // Es handelt sich um einen anderen Kunden.
          // Die Sprache aus dessen Einstellung im Kundenstamm verwenden.
          if istSpracheGesetzt(mPruefSatz.Kunde.LadisKunde.PBSprache, TSprache.Deutsch) then
            mSprache := TSprache.Deutsch
          else
            mSprache := TSprache.Englisch;
        end;

        mPara := TStringlistEx.Create;
        for j := 1 to mPruefSatz.Analyse.LadisAnalyse.AnzahlWerte do
        begin
          mPara.Add(TFixPara.EvalFixParaBezeichnung(mSprache, j, mPruefSatz.Analyse.LadisAnalyse, mPruefSatz.LadisPruefsatz));
        end;//for

        // In Moment werden die Daten nur für den Kunden "Apisol" im Excel-Format exportiert,
        // die er in seiner Software "Nevis" einliest.
        mNevisPara.Clear;
        mNevisPara.Values[TNevisConst.PI] := TPruefsatz.StaticGetPI(mPruefSatz);
        mNevisPara.AddObject(TNevisConst.Pruefsatz, TPruefsatz.Create( mPruefSatz.LadisPruefsatz,
                                                                       TAnalyse.Create( mPruefSatz.Analyse.LadisAnalyse),
                                                                       TKunde.Create( mPruefSatz.Kunde.LadisKunde ) ));
        mNevisPara.Values[TNevisConst.KundeNr] := IntToStr(mPruefSatz.Kunde.LadisKunde.Nummer);
        // Liste für die Bezeichnungen der Parameter,
        mNevisPara.AddObject(TNevisConst.ParameterBez,mPara);
        TExportToExcelNevis.StaticAddToNevisExcelExportListe(mPI,
                                                             Strip(aProbe.LadisProbe.Charge1),
                                                             Strip(aProbe.LadisProbe.Charge2),
                                                             mNevisPara,
                                                             mExportListe,
                                                             mPruefSatz.LadisPruefsatz,
                                                             aMsgWin);
      end;
    end;//for -> aAnalyseListe.Count-1

    for i := 0 to mExportListe.Count-1 do
    begin
      mExportToExcelNevis := TExportToExcelNevis(mExportListe.Objects[i]);
      mExportToExcelNevis.Pruefen();
    end; //for
  finally
    mExportListe.Free;
    mNevisPara.Free;
  end; //finally
end;

function TExportToExcelNevis.GetFirstEmptyRow: Integer;
var
  i : integer;
begin
  // Hier wird in maximal 1000 Excel-Zeilen geprüft, ob das Feld, das die PI birgt, einen Wert hat.
  // Wenn in 1000 Excel-Zeilen immer noch kein Wert gefunden wurde, ist sehr wahrscheinlich in keiner Zeile eine PI vorhanden.
  // Das Prüfen von 1000 Excel-Zeilen sollte mehr als genug sein.
  for i := 1 to 1000 do
  begin
    if (Trim(fWorksheet.Cells.Item[i, Integer(TNevisConst.TSpalten.SampleIntertek) + 1].Value) = '')then
    begin
      result := i - fHeaderLines;
      exit;
    end;
  end;
  result := 0;
end;

{{
Erstellt aus der PI den Excel-Dateinamen.
Falls es schon eine Datei mit dem Namen gibt,
wird der Name mit "_" und einer laufenden Nummer
beginnend mit 1 erweitert.
}
procedure TExportToExcelNevis.MakeFilename;
var
  mDatenZeile : TStringlist;
  mPruefsatz : TPruefsatz;
  mKundeVerzeichnis: string;
  i: Integer;
begin
  // MS 16.03.2020
  // Nach Absprache mit Frau Kreie werden die Excel-Dateien in den XML-Ordner des Kunden gespeichert.
  i := 1;
  mDatenZeile := TStringlist(fDatenListe.Objects[0]);
  mPruefsatz := TPruefsatz(mDatenZeile.Objects[mDatenZeile.IndexOf(uPruefsatz.cPruefSatz)]);
  mKundeVerzeichnis := IncludeTrailingPathDelimiter(TPI_XML_Data.StaticKundeXmlOrdner(self.Pruefsatz.Kunde.LadisKunde.Nummer));
  if not ForceDirectories(mKundeVerzeichnis) then
  begin
    FehlerListe.Add('Fehler in TExportToExcelNevis.MakeFilename');
    FehlerListe.Add(Format('Konnte Verzeichnis "%s" nicht erstellen!',[mKundeVerzeichnis]));
    Abort;
  end;

  if (Trim(fDateiname) =  '') then
    fDateiname := Format(mKundeVerzeichnis + 'PI%s.' + cExelExtension,[TPruefsatz.StaticGetPI(mPruefsatz)])
  else begin
    fDateiname := TPath.GetFileNameWithoutExtension(fDateiname);
    fDateiname := Format(mKundeVerzeichnis + '%s.' + cExelExtension,[fDateiname]);
  end;

  // MS 10.02.2021
  // Laut Markus Vent soll der Dateiname nicht um Versions-Zahlen erweitert werden.
  // Dadurch wird ggf. die bisherige Datei ueberschrieben.

//  repeat
//    // Prüfen des Dateinamens
//    // Gibt es den Dateiname schon?
//    if not (FileExists(fDateiname))then
//      // Es gibt den Dateinamen nicht.
//      // Schleife verlassen.
//      break;
//    // Es gibt den Dateinamen schon.
//    // Daher diesen mit einer laufenden Nummer beginnend mit 1 erweitern.
//    fDateiname := Format(mKundeVerzeichnis + 'PI%s_%d.xlsx',[TPruefsatz.StaticGetPI(mPruefsatz), i]);
//    Inc(i);
//    // Schleife von vorne mit dem Prüfen des Dateinamens beginnen
//  until false;
end;

{{
Erstellt Spalten-Überschriften gemäß der Vorlage, die der Kunde
Apisol zur Verfügung gestellt hat.
}
procedure TExportToExcelNevis.MakeHeaderLine(aZeile: Integer = 1);
var
  mNevisSpalte: TNevisConst.TSpalten;
  mEigeneFeldnamen: Boolean;
begin
  if fKundeEx.LadeKundeNr(fKundeNr)
  then mEigeneFeldnamen := true
  else mEigeneFeldnamen := false;

  for mNevisSpalte := Low(TNevisConst.TSpalten) to High(TNevisConst.TSpalten)
    // Apisol moechte das Excel-Feld "A1" leer haben.
    // Daher die erste Zeile im Excel-Sheet freilassen.
  do begin
    if(mEigeneFeldnamen)
    then fWorksheet.Cells.Item[Max(aZeile + 1,1), Integer(mNevisSpalte) + 1].Value := TNevisConst.NevisSpalten[mNevisSpalte]
    else begin
      case mNevisSpalte of
        TNevisConst.TSpalten.SampleIntertek: fWorksheet.Cells.Item[Max(aZeile + 1,1), Integer(mNevisSpalte) + 1].Value := 'Intertek-Sample--D';
        TNevisConst.TSpalten.Columna1: fWorksheet.Cells.Item[Max(aZeile + 1,1), Integer(mNevisSpalte) + 1].Value := 'Report#';
        TNevisConst.TSpalten.SampleApisolNevis: fWorksheet.Cells.Item[Max(aZeile + 1,1), Integer(mNevisSpalte) + 1].Value := '1. Customer-Sample-ID';
        TNevisConst.TSpalten.SampleApisol2: fWorksheet.Cells.Item[Max(aZeile + 1,1), Integer(mNevisSpalte) + 1].Value := '2. Customer-Sample-ID';


      end;//case
    end;//if
  end;//for


//    for mNevisSpalte := Low(TNevisConst.TSpalten) to High(TNevisConst.TSpalten)
//                 mNevisZeile.SetNevis(IntToStr(aPI),TNevisConst.TSpalten.SampleIntertek);
//        // MS 19.03.2021
//        mNevisZeile.SetNevis(aPara.Values[TNevisConst.PB],TNevisConst.TSpalten.Columna1);
//        // MS 20.01.2021
//        mNevisZeile.SetNevis(aBezeichnung1,TNevisConst.TSpalten.SampleApisolNevis);
//        mNevisZeile.SetNevis(aBezeichnung2,TNevisConst.TSpalten.SampleApisol2);
//        //
//
//        // Der Kunde Apisol möchte den Analysen-Code 6-Stellig.
//        s := IntToStr(aPruefSatz.Analyseart);
//        if Length(s) > 6 then
//        begin
//          s := Copy(s,2,6);
//        end;
//        mNevisZeile.SetNevis(s,TNevisConst.TSpalten.TestCode);
//        mNevisZeile.SetNevis(mBez ,TNevisConst.TSpalten.Parameter);
//        mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.MaxWertGruen],TNevisConst.TSpalten.MaxWertGruen);
//        mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.MaxWertGelb],TNevisConst.TSpalten.MaxWertGelb);
//        mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.MaxWertNn],TNevisConst.TSpalten.MaxWertNn);
//        mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.MaxWertNb],TNevisConst.TSpalten.MaxWertNb);
//        // Beim Messwert ist darauf zu achten, dass der Index mit "+ 1" verwendet wird,
//        // da das Array "fPruefSatz.Messwert" mit 1 beginnt, während "mParaBez" 0-Basiert ist.
//
//        mNevisZeile.SetNevis(FormatFloat('#####0.00', aPruefSatz.Messwert[i+1].Wert),TNevisConst.TSpalten.Result);
//
//        mNevisZeile.SetNevis(Trim(aPara.Values[TNevisConst.Interpretation]),TNevisConst.TSpalten.Columna11);
//        mExportToExcel.AddExcelExportZeile(mParaPruefsatz, mNevisZeile);


end;

{{
Erstellt eine Excel-Zeile. (Für den Export in Nevis-Software)
}
procedure TExportToExcelNevis.MakeRow(aZeile: Integer);
const
  cNurTextID = true;
var
  mNevisSpalte: TNevisConst.TSpalten;
  mNevisZeile: TNevisZeile;
  mNevisZeileNeu: TNevisZeile;
  mGefunden : Boolean;
  mParaValue : string;
begin
  // aZeile kann größer oder gleich fDatenListe.Count sein, wenn z.B.
  // die Daten aus fDatenListe in ein Workbook geschrieben werden, das schon Zeilen hat.
  // Daher muss der Object-Index berechnet werden.
  mNevisZeile := TNevisZeile(fExcelZeilen.Objects[aZeile mod fExcelZeilen.Count]);
  // Benötigt der Kunde eigene Parameternamen?
  if self.fPruefsatz.Kunde.LadisKunde.EigeneParameter then
  begin
    // Der Kunde benötigt eigene Parameternamen.
    // Die Routine prüft, ob es für den Parameter "mNevisZeile.GetColumnData(TNevisSpalten.nevParameter)"
    // eine spezielle Kundenbezeichnung gibt.
    // Falls ja, wird diese in "mParaValue" zurückgegeben.
    // Falls nein, wird "mParaValue" auf die Bezeichnung in "mNevisZeile.GetColumnData(TNevisSpalten.nevParameter)",
    // der als erster Methoden-Parameter übergeben wird, gesetzt. (Default-Wert)

                 // Zuerst den Parameter mit Parameter-Bezeichnung, KundeNr und Werten suchen.
    mGefunden := fParameterDB.LadePara(mNevisZeile.GetColumnData(TNevisConst.TSpalten.Parameter),
                                       mNevisZeile.GetColumnData(TNevisConst.TSpalten.MaxWertGruen),
                                       mNevisZeile.GetColumnData(TNevisConst.TSpalten.MaxWertGelb),
                                       mNevisZeile.GetColumnData(TNevisConst.TSpalten.MaxWertNn),
                                       mNevisZeile.GetColumnData(TNevisConst.TSpalten.MaxWertNb),
                                       self.fPruefsatz.Kunde.LadisKunde.Nummer,
                                       mParaValue,
                                       TPatchParaType.pptNummer)
                 or
                 // Falls nichts gefunden wurde, mit Parameter-Bezeichnung und KundeNr suchen.
                 fParameterDB.LadePara(mNevisZeile.GetColumnData(TNevisConst.TSpalten.Parameter),
                                       self.fPruefsatz.Kunde.LadisKunde.Nummer,
                                       mParaValue,
                                       TPatchParaType.pptNummer);

  end
  else
    mGefunden := false;

  for mNevisSpalte := Low(TNevisConst.TSpalten) to High(TNevisConst.TSpalten) do
  begin
    // Handelt sich um die Apisol-Parameter-Spalte?
    if (mNevisSpalte = TNevisConst.TSpalten.NumberIdentifApisol)and (mGefunden) then
      // Es handelt sich um die Apisol-Parameter-Spalte.
      fWorksheet.Cells.Item[aZeile + 2 + fHeaderLines, Integer(mNevisSpalte) + 1].Value := mParaValue
    else
      // Es handelt sich nicht um die Apisol-Parameter-Spalte.
      fWorksheet.Cells.Item[aZeile + 2 + fHeaderLines, Integer(mNevisSpalte) + 1].Value := mNevisZeile.GetColumnData(mNevisSpalte);
  end;
end;

procedure TExportToExcelNevis.PrepExcelZeilen;
var
  i,j, mIndex: integer;
  mDatenZeile: TStringlist;
  mDatenZeileNeu: TStringlistEx;
  mNevisZeile: TNevisZeile;
  mPruefSatz : TPruefsatz;
  mNevisDatenListe : TStringlistEx;
begin
  // In "fDatenListe" sind verschiedene Objekte enthalten, die nicht
  // alle relevant zur Erstellung der Excel-Daten zu gebrauchen sind.
  // Aus diesen Roh-Daten ("fDatenListe") werden hier die benötigten Daten herausgesucht.
  fExcelZeilen.Clear;
  for I := 0 to fDatenListe.Count-1 do
  begin
    // In "fDatenListe" sind TStringlist-Objekte enthalten, die eine Proben-Analyse repräsentieren.
    // Solch ein TStringlist-Objekt hat ein TPruefsatz-Objekt und ein oder mehrere TNevisZeile-Objekte,
    // die fuer das Generieren der Excel-Daten zu verwenden sind.
    // Eine Datenzeile aus "fDatenListe" holen.
    mDatenZeile := TStringlist(fDatenListe.Objects[i]);
    mIndex := mDatenZeile.IndexOf(uPruefsatz.cPruefSatz);
    mPruefSatz := TPruefsatz(mDatenZeile.Objects[mIndex]);
    // Speicher wird bei Freigabe von "DateiParameter.Liste" freigegeben.
    mDatenZeileNeu := TStringlistEx.Create;
    mDatenZeileNeu.AddObject(uPruefsatz.cPruefSatz,mPruefSatz.Copy);

    // Nur Nevis-Zeilen in der Liste behalten.
    j := 0;
    while(j < mDatenZeile.Count) do
    begin
      // Ist das Objekt vom Typ TNevisZeile?
      if not((mDatenZeile.Objects[j] is TNevisZeile)) then
      begin
        if Assigned(mDatenZeile.Objects[j]) then
        begin
          mDatenZeile.Objects[j].Free;
          mDatenZeile.Objects[j] := nil;
        end;

        mDatenZeile.Delete(j)
      end
      else
        Inc(j);
    end; //for

    for j := 0 to mDatenZeile.Count-1 do
    begin
      // Ist das Objekt vom Typ TNevisZeile?
      if (mDatenZeile.Objects[j] is TNevisZeile) then
      begin
        mNevisZeile := TNevisZeile(mDatenZeile.Objects[j]);
        // Das Objekt ist vom Typ TNevisZeile.
        // TNevisZeile hat eine TStringlist, in der die Ergebnis-Werte fuer die Excel-Spalten sind.
        // Beim Erstellen dieser Werte wird in Spalte "TNevisConst.TSpalten.Columna11" das Test-Ergebnis geschrieben,
        // das in Excel nur in der letzten Ergebnis-Zeile des jeweiligen Tests geschrieben wird.
        // Falls es nur eine Ergebniszeile gibt, ist sie ja sowohl erste als auch letzte Zeile und das Ergebnis wird beibehalten.
        // In allen anderen wird es geloescht.
        // Handelt es sich um die letzte Zeile des Ergebnisses?
        if (j < mDatenZeile.Count-1)then
          // Es handelt sich NICHT um die letzte Zeile des Ergebnisses.
          // Falls es nur eine Zeile gibt, wird das Ergebnis-Feld NICHT geleoscht!
          // Ergebnis-Test loeschen.
          mNevisZeile.SetNevis('',TNevisConst.TSpalten.Columna11);
        // Zeile in endgueltige Excel-Liste aufnehmen.
        fExcelZeilen.AddObject(mDatenZeile[j], mNevisZeile);
        // Speicher wird bei Freigabe von "mDatenZeileNeu" freigegeben.
        mNevisDatenListe := TStringlistEx.Create;
        // Daten aus "mNevisZeile" in "mNevisDatenListe" kopieren.
        mNevisZeile.GetAllData(mNevisDatenListe);
        // Daten sind fuer Excel aufbereitet und werden an "mDatenZeileNeu" angehaengt.
        mDatenZeileNeu.AddObject(mNevisZeile.GetColumnData(TNevisConst.TSpalten.Parameter), mNevisDatenListe);
      end;
    end; //for

    // Daten sind fuer Excel aufbereitet und werden an "DateiParameter.Liste" angehaengt.
    DateiParameter.Liste.AddObject(IntToStr(DateiParameter.Liste.Count + 1), mDatenZeileNeu);
  end; //for
end;

{{
Die Analysen-Parameter sollen geprüft werden.
Diese Methode bereitet die Daten so vor, dass die Prüf-Routine sie interpretieren kann.
Sie braucht die Daten als Typ TStringlist, deren Einträge Objekte
ebenfalls vom Typ TStringlist sind.
Diese müssen einen Objekt-Eintrag vonm Typ TPruefsatz haben.
Alle anderen Einträge sind einfache Strings mit dem Parameternamen.
Diese Klasse ist ähnlich aufgebaut, allerdings sind in den Sub-Objekten
nicht einfache Strings der Parameternamen, sonder Objekte vom Typ TNeviszeile.
}
procedure TExportToExcelNevis.Pruefen;
var
 i,j, mIndex : integer;
 mParameter : TStringlistEx;
 mPruefSatzDaten : TStringlist;
 mNevisZeile : TNevisZeile;
begin
  mParameter := TStringlistEx.Create;
  try
    for I := 0 to fDatenListe.Count-1 do
    begin
      // TStringlist mit dem Prüfsatz und den Neviszeilen holen.
      // Die Liste hat einen Objekt-Eintrag vom Typ TPruefsatz,
      // von dem hier nur der Index in der Liste von Interesse ist.
      mPruefSatzDaten := TStringlist(fDatenListe.Objects[i]);
      // Index merken.
      mIndex := mPruefSatzDaten.IndexOf(uPruefsatz.cPruefSatz);
      if( mIndex < 0) then
        raise Exception.Create('Fehler in "TExportToExcelNevis.Pruefen"!' + #13#10 + 'Pruefsatz nicht gefunden!');

      // Jetzt alle Neviszeilen löschen, aber nicht die Zeile mit dem Pruefsatz.
      j := 0;
      while (j < mPruefSatzDaten.Count) do
      begin
        // Handelt es sich um eine Neviszeile?
        if (Pos(TNevisConst.Zeile,mPruefSatzDaten[j]) > 0) then
        begin
          // Es handelt sich um eine Neviszeile.
          mNevisZeile := TNevisZeile(mPruefSatzDaten.Objects[j]);
          // Parametername der Neviszeile in Parameterliste kopieren.
          mParameter.Add(mNevisZeile.GetColumnData(TNevisConst.TSpalten.Parameter));
          mPruefSatzDaten.Objects[j].Free;
          mPruefSatzDaten.Objects[j] := nil;
          mPruefSatzDaten.Delete(j);
          // Da das Objekt und der Eintrag gelöscht sind, wird der Index "j" nicht erhöht.
          // An der aktuellen Position "j" der Liste ist jetzt ein anderes Objekt.
        end
        else
          // An der aktuellen Position der Liste ist keine Neviszeile.
          // Es wird sich um den Prüfatz handeln
          // Normalerweise ist der Prüfatz das erste Element.
          // Er könnte aber auch an anderer Stelle sein.
          // Daher den Index "j" erhöhen.
          Inc(j);
      end; //while

      // In der Liste ist nur noch das Pruefsatz-Objekt.
      // Jetzt alle Parameternamen anfügen.
      for j := 0 to mParameter.Count-1 do
      begin
        mPruefSatzDaten.Add(mParameter[j]);
      end; //for
    end; //for
    // Jetzt sind Daten so vorbereitet, dass die Prüf-Routine sie interpretieren (DateiParameter.Pruefen) kann.
    DateiParameter.Pruefen(fDatenListe);
  finally
    mParameter.Free;
  end;
end;

class procedure TExportToExcelNevis.StaticAddToNevisExcelExportListe(aPI: DWORD; const aBezeichnung1, aBezeichnung2: string; aPara, aExportListe: TStringlist; aPruefSatz: PruefType; aMsgWin: THandle);
var
  mAnalyseParaListe : TStringlistEx;
  mAnalyseParaWerte : TStringlistEx;
  mNevisZeile : TNevisZeile;
  i, mKundenIndex : Integer;
  mAnsatz : AnalyseType;
  mBez: string;
  mExportToExcel: TExportToExcelNevis;
  mParaPruefsatz : TPruefsatz;
  s : string;
  mWert2 : Extended;
begin
  // MS 17.03.2020
  // Die Werte der Liste betreffen den Export der PB-Daten nach Excel.
  // Sind die mPara-Werte für die PI und den "fPruefSatz"?
  i := aPara.IndexOf(TNevisConst.Pruefsatz);
  mParaPruefsatz := TPruefsatz(aPara.Objects[i]);
  if((ValI(aPara.Values[TNevisConst.PI]) = aPI)
  and(aPruefSatz.ULfd = mParaPruefsatz.LadisPruefsatz.ULfd))
  then begin
    // Die mPara-Werte sind für die PI und den "fPruefSatz".
    mAnalyseParaListe := aPara.Objects[aPara.IndexOf(TNevisConst.ParameterBez)] as TStringlistEx;
    if not Assigned(mAnalyseParaListe) then
    begin
      raise Exception.Create('Fehler in "TExportToExcelNevis.AddToNevisExcelExportListe"'+
                             #13#10 + 'mParaBez ist nicht zugwiesen oder nicht vom Typ TStringlistEx!'+
                             #13#10 + cMeldenBeiIT);
    end;

    GetAnalyseart(aPruefSatz.AnalyseArt,mAnsatz);
    for i := 0 to mAnalyseParaListe.Count-1 do
    begin
      mBez := mAnalyseParaListe[i];
      mAnalyseParaWerte := TStringlistEx(mAnalyseParaListe.Objects[i]);
      // mNevisZeile wird in die Datenliste von fExportToExcel aufgenommen.
      // Die Speicher-Freigabe (von mNevisZeile) erfolgt bei der Freigabe von fExportToExcel,
      // ausser bei einer Exeption. (Siehe unten.)
      mKundenIndex := aExportListe.IndexOf(aPara.Values[TNevisConst.KundeNr]);
      // Gibt es für den Kunden schon eine Liste?
      if(mKundenIndex > -1)
      // Es gibt für den Kunden schon eine Liste.
      then mExportToExcel := TExportToExcelNevis(aExportListe.Objects[mKundenIndex])
      // Es gibt für den Kunden noch keine Liste.
      else begin
        aExportListe.AddObject(aPara.Values[TNevisConst.KundeNr],
                               TExportToExcelNevis.Create(mParaPruefsatz));
        mExportToExcel := TExportToExcelNevis(aExportListe.Objects[aExportListe.Count-1]);
      end;

      mExportToExcel.fKundeNr := StrToInt(aPara.Values[TNevisConst.KundeNr]);
      // TNevisZeile entspricht einer Excel-Zeile.
      mNevisZeile := TNevisZeile.create();
      try
        mNevisZeile.SetNevis(IntToStr(aPI),TNevisConst.TSpalten.SampleIntertek);
        // MS 19.03.2021
        mNevisZeile.SetNevis(aPara.Values[TNevisConst.PB],TNevisConst.TSpalten.Columna1);
        // MS 20.01.2021
        mNevisZeile.SetNevis(aBezeichnung1,TNevisConst.TSpalten.SampleApisolNevis);
        mNevisZeile.SetNevis(aBezeichnung2,TNevisConst.TSpalten.SampleApisol2);
        //

        // Der Kunde Apisol möchte den Analysen-Code 6-Stellig.
        s := IntToStr(aPruefSatz.Analyseart);
        if Length(s) > 6 then
        begin
          s := Copy(s,2,6);
        end;
        mNevisZeile.SetNevis(s,TNevisConst.TSpalten.TestCode);
        mNevisZeile.SetNevis(mBez ,TNevisConst.TSpalten.Parameter);
        mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.MaxWertGruen],TNevisConst.TSpalten.MaxWertGruen);
        mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.MaxWertGelb],TNevisConst.TSpalten.MaxWertGelb);
        mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.MaxWertNn],TNevisConst.TSpalten.MaxWertNn);
        mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.MaxWertNb],TNevisConst.TSpalten.MaxWertNb);
        // Beim Messwert ist darauf zu achten, dass der Index mit "+ 1" verwendet wird,
        // da das Array "fPruefSatz.Messwert" mit 1 beginnt, während "mParaBez" 0-Basiert ist.

        mNevisZeile.SetNevis(FormatFloat('#####0.00', aPruefSatz.Messwert[i+1].Wert),TNevisConst.TSpalten.Result);
//        if(TryStrToFloatEx(mAnalyseParaWerte.Values[TNevisConst.Wert2],mWert2))then
//          mNevisZeile.SetNevis(FormatFloat('#####0.00', mWert2),TNevisConst.TSpalten.Result)
//        else
//          mNevisZeile.SetNevis(mAnalyseParaWerte.Values[TNevisConst.Wert2],TNevisConst.TSpalten.Result);

        mNevisZeile.SetNevis(Trim(aPara.Values[TNevisConst.Interpretation]),TNevisConst.TSpalten.Columna11);
        mExportToExcel.AddExcelExportZeile(mParaPruefsatz, mNevisZeile);
      except
        on E: Exception do
        begin
          mNevisZeile.Free;
          raise Exception(E.Message);
        end;
      end;
    end; // for
  end; // if
end;





end.
