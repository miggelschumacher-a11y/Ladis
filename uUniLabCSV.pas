unit uUniLabCSV;
{ DONE -cDokumentation :Doppelte in DB }


interface

uses
  uImpexpcsv, SysUtils, Classes, ImpExp,System.TypInfo, ImpExpUnilab, inifiles,
  uEmail, ExtCtrls, IOUtils, Forms, Typen,Dialogs,DB,ADODB, uEmailForm, csvreader;
{$define MS-UNILAB}

type
  // Delegate
  TProbeNeuFn = procedure(Pnr: Integer; aUniLab : IUniLabImpExp; out aAPI : string)of object;

  TImpExpParaUniLab = class(TImpExpPara)
  private
  public
    // MS 12.01.2018
    // Delegate. Stand jetzt: "procedure TProbenVorabfrage.NeuEingabeUniLab"
    FProbeNeuFn : TProbeNeuFn;
    constructor Create(aOnAddProt : TAddProtFn;
                       aOnAddJob : TAddJobFn;
                       aOnRemoveJob : TRemoveJobFn); reintroduce;
  end;

  TUniLabCSV = class (TImpExpCSV,IUniLabImpExp)
  private
  protected
    type
      TProbe = class
      public
        FProbe, FAnalyse: TStringlist;
        constructor Create; reintroduce;
        destructor Destroy; override;
      end;
    const
      cErledigtOK = 'OK_Erledigt';
      cErledigtErr = 'Fehler_Erledigt';
    var
      FErrPfad : string;
      FAktuelleProbe : TProbe;
      FprpWarteZeit : Integer;
      FprpMaxInfoZeilen : Integer;
      FInifiles : TIniFile;
      FAktuellerProbencode : string;
      FCmpRequestCode : string;
      FprpImportDateiPfad,
      FprpExportDateiPfad,
      FFehlerDateienPfad : string;
      FImpExpParaUniLab : TImpExpParaUniLab;
    procedure doFehler; override;
    function pruefeDatei(const aDateiName : String):Boolean; override;
    function waehleImportArt(aDaten : TStringlist):IUniLabImpExp;
    procedure verschiebeDatei(const aQuellPfad, aZielPfad : string; aDaten : TStrings = nil);
    function getZeilenCode():string;virtual;abstract;
    function isTitelZeile():Boolean;virtual;abstract;
    procedure doImport; override;
    function importMaster:Integer;virtual;abstract;
    procedure pruefeCsmParameter;virtual;abstract;
    procedure importDetail(aMasterID : Integer);virtual;abstract;
    // MS 30.01.2018 >>>
    // Nachdem CSM nun das korrekte Datenformat gesendet hat, kann man die
    // Unterschiede von Rohware und Fertigware nur auf ein Feld beschränken.
    // Deswegen jetzt diese Procedure, die von den vererbten Klassen aufgerufen wird.
    procedure importDetailEx(aMasterID : Integer;
                             const aParameter, aErgebnis, aHighLimit,
                                   aEinheit, aMethode, aCodierung : string);
    // Nachdem CSM nun das korrekte Datenformat gesendet hat, kann man die
    // Unterschiede von Rohware und Fertigware nur auf ein Feld beschränken.
    // Deswegen jetzt diese Procedure, die von den vererbten Klassen aufgerufen wird.
    function importMasterEx(const aSampleCode, aArtikelnummer, aArtikelBez : string):Integer;
    // <<< MS 30.01.2018
    procedure prepDaten;virtual;abstract;
  public
    type
      TUniLabResultCols = (Description,Value_f,Value_s,resUnit);
      TStatus = (Neu,Fertig,NichtVersendet,Versendet, Manuell);
    // Anfrage-Spalten in den CSV-Daten >>>
    const
      Delimiter = ';';
      QuotedChar = #200;// ╚;
      VersandQuotedChar = '"';
    // <<< Anfrage-Spalten in den CSV-Daten
    constructor Create(aPara: TImpExpPara); reintroduce;
    class procedure SendeErgebnis(aSetColumnSizeFn : TSetColumnSizeFn);
    procedure SendeFehler( aEmailTyp : TEmail.TEmailTyp);
    procedure Import(aPara: TImpExpPara);
    function getProdukt:string;virtual;abstract;
    function getHerkunftsland:string;
    function getVersenderland:string;
    function getTemperatur:string;
    procedure setResultPA(aRowID : integer; aResultList : TStringList);virtual;abstract;
    function getAnzahlVerpackungen:string;
    function getAnzahlProben:string;
    function getStruktur:string;
    function isDieseKlasse(const aKopfZeile: string;const aDateiname: String):Boolean;
    function getErrors:TStringlist;
    property prpImportDateiPfad : string read FprpImportDateiPfad;
    property prpExportDateiPfad : string read FprpExportDateiPfad;
    property prpWarteZeit : Integer read FprpWarteZeit;
    property prpMaxInfoZeilen : Integer read FprpMaxInfoZeilen;
  end;

  TUniLabFertigwareCSV = class(TUniLabCSV)
  public
    // Anfrage-Spalten in den CSV-Daten >>>
    type
      TFertigwareHeaderCols = (fwProbencode,fwArtikelnummer,fwArtikelbezeichnung,
                               fwParameter,fwErgebnis,fwHighLimit,fwEinheit,fwMethode,fwCodierung,fwPI_Intertek);
    const
      cAnfrageHeaderCols : array[Low(TFertigwareHeaderCols)..High(TFertigwareHeaderCols)] of String =
                                ('Probencode','Artikelnummer','Artikelbezeichnung','Parameter',
                                 'Ergebnis','High Limit','Einheit','Methode','Codierung', 'PI_Intertek');
    // <<< Anfrage-Spalten in den CSV-Daten
  protected
    function getZeilenCode():string;override;
    function IsTitelZeile():Boolean;override;
    function importMaster:Integer;override;
    procedure importDetail(aMasterID : Integer);override;
    procedure addProtFeld(const aMsg : String; aStatus : TInfoTyp; aFeld : TFertigwareHeaderCols);
    function pruefeKopfzeile(const aZeile: string; aDelimiter, aQuotedChar : char;out aKopfZeile : string; const aDateiname: String = ''):Boolean;override;
    procedure pruefeCsmParameter;override;
  public
    function getProdukt:string; override;
    class function getHeader(aDelimiter : char):string;
  end;

  TUniLabRohwareCSV = class(TUniLabCSV)
  public
    type
      // Probe-Spalten in den CSV-Daten >>>
      TRohwareHeaderCols = (rwProbencode,rwArtikelnummer,rwArtikelbezeichnung,
                            rwParameter,rwErgebnis,rwHighLimit, rwEinheit,rwMethode);

    const
      cRohwareHeaderCols : array[Low(TRohwareHeaderCols)..High(TRohwareHeaderCols)] of string =
                                 ('Probencode','Artikelnummer','Artikelbezeichnung','Parameter',
                                 'Ergebnis','High Limit','Einheit','Methode');

    // <<< Probe-Spalten in den CSV-Daten
    class function getHeader(aDelimiter : char):string;
  protected
    function getProdukt:string; override;
    function getZeilenCode():string;override;
    function IsTitelZeile():Boolean;override;
    function importMaster:Integer;override;
    procedure importDetail(aMasterID : Integer);override;
    procedure prepDaten; override;
    procedure setResultPA(aRowID : integer; aResultList : TStringList);override;
    procedure addProtFeld(const aMsg : String; aStatus : TInfoTyp; aFeld : TRohwareHeaderCols);
    function pruefeKopfzeile(const aZeile: String;aDelimiter, aQuotedChar : char; out aKopfZeile : string; const aDateiname: String = ''):Boolean;override;
    procedure pruefeCsmParameter;override;
  end;

implementation

uses uUniLabSql, Calls, Sonstig, Mapi, FileCtrl, Variants;

procedure TUniLabCSV.doImport;
var
  mMasterID : Integer;
  I,j: Integer;
  mFehler,mNeu : Boolean;
begin
  try
    FCSvReader.Clear;
    FCSvReader.LoadFromFilename(FAktuelleDateiName);
    // Erste Zeile und vorletzte Zeilen werden bei CSM ignoriert.
    mNeu := true;
    for I := 1 to FCSvReader.Linescount-2 do
    begin
      try
        CsvReaderGetLine(FDatenZeile,i);
        // In den CSM-Daten werden die Überschriften vor jedem neuen Auftrag wiederholt.
        // Das wird in "IsTitelZeile" geprüft.
        // Wenn es sich also um eine Überschrift handelt, kann gleich die nächste Zeile behandelt werden.
        if IsTitelZeile() then
        begin
          mNeu := true;
          Continue;
        end;

        // Neuer Auftrag?
        if mNeu then
        begin
          mFehler := false;
          if dUniLabSql.UniLabDB.InTransaction then
          begin
            dUniLabSql.UniLabDB.CommitTrans;
            AddProt(Format('Probe "%s" importiert',[FAktuellerProbencode]),TInfoTyp.Ok);
          end;
          dUniLabSql.UniLabDB.BeginTrans;
          mMasterID := importMaster;
          FAktuellerProbencode := Trim(getZeilenCode());
        end;

        // Prüft, ob das Feld "Parameter" in den CSV-Daten von CSM in Ladis bekannt ist.
        // Falls nicht, wird eine EInvalidCsmParamter-Exception geworfen, die weiter unten abgefangen wird.
        pruefeCsmParameter();
        // Wenn ein Fehler vorliegt, sofort mit der Schleife von vorne beginnen und mit nächster Zeile fortfahren.
        // "Fehler"-Flag wird etwas weiter unten in Exception gesetzt.
        if mFehler then
          Continue;
        importDetail(mMasterID);
        mNeu := false;
      except
        on E : EInvalidData do
        begin
          if dUniLabSql.UniLabDB.InTransaction then
            dUniLabSql.UniLabDB.RollbackTrans;
          AddProt(Format('Zeile: %d -> %s',[i+1,  E.Message]),TInfoTyp.Fehler);
          mFehler := true;
          mNeu := false;
        end;

        on E : EInvalidCsmParamter do
        begin
          if dUniLabSql.UniLabDB.InTransaction then
            dUniLabSql.UniLabDB.RollbackTrans;
          AddProt(Format('Zeile: %d -> %s',[i+1,  E.Message]),TInfoTyp.Fehler);
          mFehler := true;
          mNeu := false;
        end;

        on E : Exception do
        begin
          if dUniLabSql.UniLabDB.InTransaction then
            dUniLabSql.UniLabDB.RollbackTrans;
          if Pos('Cannot insert duplicate key row in object', E.Message) > 0 then
          begin
            if not mFehler then
              AddProt(Format('Ein Datensatz mit dem Code "%s" ist bereits eingelesen',[getZeilenCode()]),TInfoTyp.Fehler);
            mFehler := true;
            mNeu := false;
          end
          else
            raise Exception.Create(E.Message);
        end;
      end;
    end;//for
    if dUniLabSql.UniLabDB.InTransaction then
    begin
      dUniLabSql.UniLabDB.CommitTrans;
      AddProt(Format('Probe "%s" importiert',[FAktuellerProbencode]),TInfoTyp.Ok);
    end;
  except
    on E : Exception do
    begin
      if dUniLabSql.UniLabDB.InTransaction then
        dUniLabSql.UniLabDB.RollbackTrans;
      raise Exception.Create(E.Message);
    end;
  end;
end;



constructor TImpExpParaUniLab.Create(aOnAddProt : TAddProtFn;
                                     aOnAddJob : TAddJobFn;
                                     aOnRemoveJob : TRemoveJobFn);
begin
  inherited Create;
  FonAddProt := aOnAddProt;
  FonAddJob := aOnAddJob;
  FonRemoveJob := aOnRemoveJob;
end;

procedure TUniLabCSV.doFehler;
begin
  SendeFehler(TEmail.TEmailTyp.VersandIntern);
end;

function TUniLabCSV.pruefeDatei(const aDateiName: String):Boolean;
var
  mDummy : string;
begin
  result := false;
  FAktuelleDatei.LoadFromFile(aDateiName);
  if FAktuelleDatei.Count = 0 then
    raise EKeineDaten.CreateFmt('Datei "%s" ist leer!',[aDateiName]);
  try
    // Erste Zeile wird ignoriert
    // In der zweiten ist die Kopfzeile.
    result := pruefeKopfzeile(FAktuelleDatei[1],Delimiter,QuotedChar,mDummy, aDateiName);
  except
    on E : Exception do
      raise Exception.Create(E.Message);
  end;
end;

class procedure TUniLabCSV.SendeErgebnis(aSetColumnSizeFn : TSetColumnSizeFn);
var
  mPara,
  mEmails,
  mVersandDateien,
  mVersandDateiTyp,
  mDetailIDs : TStringlist;
  mUniLabSql: TdUniLabSql;
  I: Integer;
  mDummy : PruefType;
  mMail : TStringlist;
  mTmpDateiName : string;
  mErgebnisseCSV,
  mErgebnisseJson : TStringlist;
  mIDs : array of Integer;
begin
  mTmpDateiName := '';
  mUniLabSql := TdUniLabSql.Create(nil);
  mPara := TStringlist.Create;
  mEmails := TStringlist.Create;
  mErgebnisseCSV := TStringlist.Create;
  mErgebnisseJson := TStringlist.Create;
  mMail := TStringlist.Create;
  mDetailIDs := TStringlist.Create;
  mVersandDateien := TStringlist.Create;
  try
    // Ergebnisse aus DB zusammenstellen
    if not mUniLabSql.getErgebnis(mErgebnisseCSV, mErgebnisseJson, mDetailIDs) then
    begin
      MessageDlg('Keine Daten zum Versenden gefunden!',mtInformation,[mbOk],0);
      exit;
    end;

//    if mFertigWareErgebnis.Count > 0 then
//      mErgebnisse.Add(GetEnumName(TypeInfo(TUniLabTyp),Ord(TUnilabTyp.Fertigware)));
//    if mRohWareErgebnis.Count > 0 then
//      mErgebnisse.Add(GetEnumName(TypeInfo(TUniLabTyp),Ord(TUnilabTyp.Rohware)));

    // Suche alle aktive Email-Adressen
    mPara.Values['Status01'] := GetEnumName(TypeInfo(TEmail.TEmailStatus),Ord(TEmail.TEmailStatus.Aktiv));
    // mit der "Klassifikation02" "Versand an Kunde"
    mPara.Values['Klassifikation02'] := TEmail.cEmailTyp[TEmail.TEmailTyp.VersandAnKunde];
    mUniLabSql.getVersandEmails(mPara, mEmails);

    if mEmails.Count = 0 then
      raise Exception.Create('Keine Emails-Adresse für den Versand gefunden!');

    for I := 0 to mEmails.Count-1 do
      mMail.Values[ Format('to%.2d',[i+1])] := mEmails[i];

    mMail.Values['From'] := String(Zugriff.Email);
    mMail.Values['subject'] := 'Intertek-Analyse-Ergebnis';
    mMail.Values['body'] := 'Sehr geehrte Damen und Herren,<br><br>' + #13#10 +
                            'im Anhang finden Sie die Dateien mit den Ergebnissen der mikrobiologischen Analyse.<br><br>' + #13#10 +
                            'Mit freundlichen Grüßen,<br>'  + #13#10 +
                            'Ihre Mikrobiologie-Abteilung<br><br>'  + #13#10 +
                            'Direct       +49 421 65727 0<br>'  + #13#10 +
                            'Office      +49 421 65727 1<br>'  + #13#10;
    { DONE : CSM - Email-Body als Paramter übergeben }
    // Temporäre Datei erzeugen und Daten speichern
    mTmpDateiName := ExpandFileName(ExtractFileDir(Application.ExeName));
    mTmpDateiName := mTmpDateiName + '\Fertigware';
    mTmpDateiName := erstelleTmpDatei(mTmpDateiName , 'csv', mErgebnisseCSV);
//    mMail.Values[Format('attachment%.2d',[])] := mTmpDateiName;
    mMail.Values['attachment01'] := mTmpDateiName;
    mVersandDateiTyp := TStringList.Create;
//      mVersandDateiTyp.Add(GetEnumName(TypeInfo(TUniLabTyp),Ord(TUnilabTyp.Fertigware)));
    mVersandDateien.AddObject(mTmpDateiName, mVersandDateiTyp);
    // Temporäre Dateien versenden
    if TEmailF.ShowEmail(mMail, mEmails,mVersandDateien, aSetColumnSizeFn) then
    begin
      // Versand-Daten in Historie speichern
      if mErgebnisseCSV.Count > 0 then
        mUniLabSql.VersandinHistorie(mErgebnisseCSV.Text,
                                     mMail.Values['to'],
                                     ExtractFileName(mTmpDateiName),
                                     mEmails);
      // Alle gesendeten Details auf den Status "Versendet" setzen
      SetLength(mIDs,mDetailIDs.Count);
      for i := 0 to mDetailIDs.Count-1 do
        mIDs[i] := ValI(mDetailIDs[i]);
      mUniLabSql.setDetailStatus(mIDs, TUniLabCSV.TStatus.Versendet);
      MessageDlg('Daten versendet!',mtInformation,[mbOk],0);
    end;
  finally
    mPara.Free;
    mEmails.Free;
    mMail.Free;
    for I := 0 to mVersandDateien.Count-1 do
    begin
      if Assigned(mVersandDateien.Objects[i]) then
        mVersandDateien.Objects[i].Free;
    end;
    mVersandDateien.Free;
    mErgebnisseCSV.Free;
    mErgebnisseJson.Free;
    mUniLabSql.Free;
    // Temporäre Datei löschen
    if mTmpDateiName <> '' then
      DeleteFile(mTmpDateiName);
  end;
end;

procedure TUniLabCSV.SendeFehler;
var
  mPara,
  mEmails,
  mVersandDateien,
  mVersandDateiTyp,
  mFertigWareErgebnis,
  mRohWareErgebnis,
  mFertigWareDetailIDs,
  mRohWareDetailIDs : TStringlist;
  mUniLabSql: TdUniLabSql;
  I: Integer;
  mDummy : PruefType;
  mMail : TStringlist;
  mTmpRohWareDateiName,
  mTmpFertigWareDateiName : string;
  mErgebnisse : TStringlist;
  mHtmlBody : string;
  mIDs : array of Integer;
begin
  mPara := TStringlist.Create;
  mEmails := TStringlist.Create;
  mMail := TStringlist.Create;
  mUniLabSql := TdUniLabSql.Create(nil);
  try
    try
      // Für die Suche werden gebraucht:
      // Alle aktiven Email-Adressen
      mPara.Values['Status01'] := GetEnumName(TypeInfo(TEmail.TEmailStatus),Ord(TEmail.TEmailStatus.Aktiv));
      // mit der "Klassifikation02" aus dem Übergabe-Parameter
      mPara.Values['Klassifikation02'] := TEmail.cEmailTyp[aEmailTyp];
      // Lade die entsprechenden Email-Adressen
      mUniLabSql.getVersandEmails(mPara, mEmails);

      if mEmails.Count = 0 then
        raise Exception.CreateFmt('Keine Email-Adresse für "%s" gefunden!', [TEmail.cEmailTyp[aEmailTyp]]);

      // Gefundene Email-Adressen in die Parameter für den Email-Versand aufnehmen.
      for I := 0 to mEmails.Count-1 do
        mMail.Values[ Format('to%.2d',[i+1])] := mEmails[i];

    //  mMail.Values['From'] := Zugriff.Email;
      mMail.Values['subject'] := 'Intertek-Import-Fehler --- ' + Trim(ExtractFileName(FAktuelleDateiName));
      mHtmlBody := 'Sehr geehrte Damen und Herren,<br><br>' +
                   'folgende Fehler sind aufgetreten:<br><br>';
      for I := 0 to FErrorList.Count-1 do
        mHtmlBody := mHtmlBody + FErrorList[i] + '<br>';
      mHtmlBody := mHtmlBody + '<br>' +
                  'Mit freundlichen Grüßen,<br>' +
                  'Ihre Mikrobiologie-Abteilung<br><br>' +
                  'Direct      +49 421 65727 0<br>' +
                  'Office      +49 421 65727 1<br>';

      mMail.Values['body'] := mHtmlBody;
      mMail.Values['attachment'] := FAktuelleDateiName;
      { DONE : Fehler Email-Body als Paramter übergeben }
      TEmail.StaticSendeEmailSMTP(mMail);
      { DONE : TUniLabCSV.SendeFehler; }
    except
      on E : Exception do
        LadisMessage(E.Message);
    end;
  finally
    mUniLabSql.Free;
    mPara.Free;
    mEmails.Free;
    mMail.Free;
  end;
end;

procedure TUniLabFertigwareCSV.pruefeCsmParameter;
begin
  if not dUniLabSql.findParameter(FDatenZeile[Integer(TFertigwareHeaderCols.fwParameter)])then
    raise EInvalidCsmParamter.CreateFmt('Unbekannter Parameter: %s', [FDatenZeile[Integer(TFertigwareHeaderCols.fwParameter)]]);

  if (FDatenZeile[Integer(TFertigwareHeaderCols.fwParameter)] = 'K_Listeria / g')
  and  (Trim(FDatenZeile[Integer(TFertigwareHeaderCols.fwHighLimit)]) = '') then
    raise EInvalidCsmParamter.CreateFmt('Parameter: "%s" hat kein HighLimit!', [FDatenZeile[Integer(TFertigwareHeaderCols.fwParameter)]]);
end;

function TUniLabFertigwareCSV.pruefeKopfzeile(const aZeile: String;aDelimiter, aQuotedChar : char; out aKopfZeile : string; const aDateiname: String = ''):Boolean;
var
  I: TFertigwareHeaderCols;
  mFehlerListe,
  mDelimitedLine : TStringList;
  mZeile : string;
  mFehlerAufgetreten : Boolean;
  s : string;
begin
  if not inherited pruefeKopfzeile(aZeile, aDelimiter, aQuotedChar, aKopfZeile) then
  begin
    result := false;
    exit;
  end;
  mZeile := aKopfZeile;
//  FCsvReader.Clear;
//  FCsvReader.LoadFromString(aKopfZeile);
  mFehlerAufgetreten := false;
  mDelimitedLine := TStringList.Create;
  mFehlerListe := TStringList.Create;
  try
    mDelimitedLine.Delimiter := Delimiter;
    mDelimitedLine.QuoteChar := aQuotedChar;
    mDelimitedLine.DelimitedText := mZeile;
//    if FCsvReader.Fieldscount <> Integer(High(TFertigwareHeaderCols))+1 then
    if mDelimitedLine.count <> Integer(High(TFertigwareHeaderCols)) then
    begin
      result := false;
      exit;
//      s := Format('Anzahl der Spalten (%d) ist ungleich der erwarteten Anzahl (%d). Keine Fertigware-Datei.',[mDelimitedLine.Count,Integer(High(TFertigwareHeaderCols))]);
//      addProt(s,TInfoTyp.Fehler);
//      raise EInvalidHeaderLine.Create(s);
    end;

    for I := Low(TFertigwareHeaderCols) to TFertigwareHeaderCols.fwCodierung do
    begin
      if (mDelimitedLine.IndexOf(cAnfrageHeaderCols[i]) = -1)then
      begin
        mFehlerAufgetreten := true;
        if Trim(aDateiname) <> '' then
          self.FAktuelleDateiName := aDateiName;
        addProtFeld(Format('Feld "%s" fehlt',[cAnfrageHeaderCols[i]]),TInfoTyp.Fehler,i);
      end;
    end;//for
    if mFehlerAufgetreten then
      raise EInvalidHeaderLine.Create('Fehler in Kopfzeile');
  finally
    FreeAndNil(mDelimitedLine);
    FreeAndNil(mFehlerListe);
  end;
  result := true;
end;

procedure TUniLabFertigwareCSV.addProtFeld(const aMsg : String; aStatus : TInfoTyp; aFeld : TFertigwareHeaderCols);
begin
  addProt(aMsg,GetEnumName(TypeInfo(TFertigwareHeaderCols),Ord(aFeld)),aStatus);
end;

class function TUniLabFertigwareCSV.getHeader(aDelimiter : char): string;
begin
{
  result := EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwProbencode], VersandQuotedChar) + aDelimiter+
            EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwArtikelnummer], VersandQuotedChar) + aDelimiter+
            EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwArtikelbezeichnung],VersandQuotedChar) + aDelimiter+
            EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwParameter],VersandQuotedChar) + aDelimiter+
            EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwErgebnis],VersandQuotedChar) + aDelimiter+
            EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwHighLimit],VersandQuotedChar) + aDelimiter+
            EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwEinheit],VersandQuotedChar) + aDelimiter+
            EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwMethode],VersandQuotedChar) + aDelimiter+
            EncloseValue(cAnfrageHeaderCols[TFertigwareHeaderCols.fwCodierung],VersandQuotedChar);
                                                }
  result := cAnfrageHeaderCols[TFertigwareHeaderCols.fwProbencode]  + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwArtikelnummer] + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwArtikelbezeichnung] + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwParameter] + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwErgebnis] + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwHighLimit] + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwEinheit] + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwMethode] + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwCodierung] + aDelimiter+
            cAnfrageHeaderCols[TFertigwareHeaderCols.fwPI_Intertek];

end;

function TUniLabFertigwareCSV.getProdukt:String;
begin
  result := FDatenZeile[Integer(TFertigwareHeaderCols.fwArtikelbezeichnung)]
end;

function TUniLabFertigwareCSV.getZeilenCode: string;
begin
  result := FDatenZeile[Integer(TFertigwareHeaderCols.fwProbencode)];
end;

procedure TUniLabFertigwareCSV.importDetail;
begin
  importDetailEx(aMasterID,
                 FDatenZeile[Integer(TFertigwareHeaderCols.fwParameter)],
                 FDatenZeile[Integer(TFertigwareHeaderCols.fwErgebnis)],
                 FDatenZeile[Integer(TFertigwareHeaderCols.fwHighLimit)],
                 FDatenZeile[Integer(TFertigwareHeaderCols.fwEinheit)],
                 FDatenZeile[Integer(TFertigwareHeaderCols.fwMethode)],
                 FDatenZeile[Integer(TFertigwareHeaderCols.fwCodierung)]);
end;

function TUniLabFertigwareCSV.importMaster:Integer;
begin
  result := importMasterEx(FDatenZeile[Integer(TFertigwareHeaderCols.fwProbencode)],
                           FDatenZeile[Integer(TFertigwareHeaderCols.fwArtikelnummer)],
                           FDatenZeile[Integer(TFertigwareHeaderCols.fwArtikelbezeichnung)]);
end;

function TUniLabFertigwareCSV.IsTitelZeile: Boolean;
begin
  result := FDatenZeile[Integer(TFertigwareHeaderCols.fwProbencode)] = cAnfrageHeaderCols[TFertigwareHeaderCols.fwProbencode];
end;

function TUniLabCSV.isDieseKlasse(const aKopfZeile: string; const aDateiname: String):Boolean;
var
  mDummy : string;
begin
  FAktuelleDateiName := aDateiname;
  result := self.pruefeKopfzeile(aKopfZeile,Delimiter, QuotedChar, mDummy, aDateiname);
end;

function TUniLabCSV.getErrors:TStringlist;
begin
  result := self.prpErrorList;
end;

function TUniLabCSV.getHerkunftsland:string;
begin
  result := 'DE';
end;

function TUniLabCSV.getVersenderland:string;
begin
  result := 'DE';
end;

function TUniLabCSV.getTemperatur:string;
begin
  result := 'RT';
end;

function TUniLabCSV.getAnzahlVerpackungen:string;
begin
  result := '1';
end;

function TUniLabCSV.getAnzahlProben:string;
begin
  result := '1';
end;

function TUniLabCSV.getStruktur:string;
begin

end;

constructor TUniLabCSV.Create;
var
  mExt, mFilename : string;
begin
  inherited Create(aPara);
  FCsvReader.CommaSeparator := ';';
  FCsvReader.QuoteDelimiter := #200;
  FDatenZeile.Delimiter := Delimiter;
  FImpExpParaUniLab := TImpExpParaUniLab(aPara);
  mExt := ExtractFileExt(ParamStr(0));
  mFilename := ExtractFileName(ParamStr(0));
  FInifiles := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'UniLab.ini');
  FprpKundenNr := FInifiles.ReadInteger('Unilab','KundenNr',0);
  FprpImportDateiPfad := FInifiles.ReadString('Unilab','Import-Pfad','');
  FprpExportDateiPfad := FInifiles.ReadString('Unilab','Export-Pfad','');
  FprpWarteZeit := FInifiles.ReadInteger('Unilab','Minutes-Polling-Freq',0);
  FprpMaxInfoZeilen := FInifiles.ReadInteger('Unilab','Max-Info-Zeilen',0);
  if FprpWarteZeit <> 0 then
    FprpWarteZeit := 1000 * 60 * FprpWarteZeit
  else
    // Default alle 15 Minuten
    FprpWarteZeit := 1000 * 60 * 15;
  {$ifdef MS-UNILAB}
  FprpWarteZeit := 5000;
  {$endif}
end;

procedure TUniLabCSV.Import(aPara: TImpExpPara);
var
  mZeile,
  mImpSuchPfad : string;
  mOkPfad : string;
  mUniLabImpExp : IUniLabImpExp;
  searchResult : TSearchRec;
  mImportStatus : TInfoTyp;
  i,j:Integer;
begin
  // Prüfen, ob der Importdatei-Pfad in "Unilab.ini" gesetzt ist.
  if not directoryexists(prpImportDateiPfad)then
  begin
    if Trim(prpImportDateiPfad) = '' then
      raise EImpExp.Create('Unilab.ini -> "Import-Pfad" ist nicht gesetzt!');
    raise EImpExp.CreateFmt('Unilab.ini -> "Import-Pfad" -> Verzeichnis: "%s" existiert nicht!',[prpImportDateiPfad]);
  end;

  mOkPfad := IncludeTrailingPathDelimiter(prpImportDateiPfad) + cErledigtOK;

  // Prüfen, ob der Pfad für fehlerfrei importierte Dateien gesetzt ist.
  if not directoryexists(mOkPfad)then
    raise EImpExp.CreateFmt('Der Ordner für die erledigten Importe fehlt!'+#13#10 +'Er muss folgenden Pfad haben "%s"',[mOkPfad]);

  // Prüfen, ob der Pfad für fehlerhafte Import-Dateien gesetzt ist.
  if not directoryexists(mOkPfad)then
    raise EImpExp.CreateFmt('Der Ordner für fehlerhafte Import-Datein fehlt!'+#13#10 +'Er muss folgenden Pfad haben "%s"',[mOkPfad]);

  // Prüfen, ob der Exportdatei-Pfad in "Unilab.ini" gesetzt ist.
  if not directoryexists(prpExportDateiPfad)then
  begin
    if Trim(prpExportDateiPfad) = '' then
      raise EImpExp.Create('Unilab.ini -> "Export-Pfad" ist nicht gesetzt!');
    raise EImpExp.CreateFmt('Unilab.ini -> "Export-Pfad" -> Verzeichnis: "%s" existiert nicht!',[prpExportDateiPfad]);
  end;

  FErrPfad := IncludeTrailingPathDelimiter(prpImportDateiPfad) + cErledigtErr;

  // Prüfen, ob der Pfad für fehlerfrei exportierte Dateien gesetzt ist.
  if not directoryexists(FErrPfad)then
    raise EImpExp.CreateFmt('Der Ordner für die erledigten Exporte fehlt!'+#13#10 +'Er muss folgenden Pfad haben "%s"',[FErrPfad]);

  // Prüfen, ob der Pfad für fehlerhafte Export-Dateien gesetzt ist.
  if not directoryexists(FErrPfad)then
    raise EImpExp.CreateFmt('Der Ordner für fehlerhafte Exporte fehlt!'+#13#10 +'Er muss folgenden Pfad haben "%s"',[FErrPfad]);

  // Datei holen
  mImpSuchPfad := IncludeTrailingPathDelimiter(prpImportDateiPfad) + '*.csv';
  try
    dUniLabSql.UniLabDB.Connected := true;
  except
    on E : Exception do
      raise EImpExp.Create(E.Message);
  end;

  try
    repeat
      FErrorlist.Clear;
      // Dateien vorhanden?
      if findfirst(mImpSuchPfad,faAnyFile,searchResult) <> 0 then
        // Keine Dateien (mehr) vorhanden. Abbrechen und warten.
        break;

      try
        mImportStatus := TInfoTyp.Fehler;
        FAktuelleDateiName := IncludeTrailingPathDelimiter(prpImportDateiPfad) + searchResult.Name;
        if Assigned(self.onAddJob) then
        begin
          onAddJob(FAktuelleDateiName);
          Application.ProcessMessages;
        end;

        FAktuelleDatei.LoadFromFile(FAktuelleDateiName);
        mUniLabImpExp := waehleImportArt(FAktuelleDatei);
        if not Assigned(mUniLabImpExp)then
          addProt('Keine CSM-Import-Datei!',TInfoTyp.Fehler)
        else
        begin
          mUniLabImpExp.execute(FAktuelleDateiName);
          FErrorlist.AddStrings(mUniLabImpExp.getErrors);
          if FErrorlist.Count = 0 then
            mImportStatus := TInfoTyp.Ok
          else
            mImportStatus := TInfoTyp.Fehler;
        end;
          { DONE : Auf Fehler reagieren }
        if FErrorlist.Count > 0 then
          doFehler();
      finally
        FindClose(searchResult);
        // Um zu verhindern, dass die Dateien mehrfach gelesen werden, die Fertigen je nach Ergebnis in Ordner verschieben.
        if mImportStatus = TInfoTyp.Ok then
          verschiebeDatei(IncludeTrailingPathDelimiter(prpImportDateiPfad) + searchResult.Name,
                          IncludeTrailingPathDelimiter(mOkPfad) + searchResult.Name)
        else
          verschiebeDatei(IncludeTrailingPathDelimiter(prpImportDateiPfad) + searchResult.Name,
                          IncludeTrailingPathDelimiter(FErrPfad) + searchResult.Name);
        if Assigned(onRemoveJob) then
          onRemoveJob(FAktuelleDateiName);
      end;
    until false;
  finally
    dUniLabSql.UniLabDB.Connected := false;
  end;
end;

function TUniLabCSV.importMasterEx(const aSampleCode,aArtikelnummer, aArtikelBez : string):Integer;
begin
  result := 0;
  // Master >>>
  dUniLabSql.Query.SQL.Clear;
  dUniLabSql.Query.Parameters.Clear;
  dUniLabSql.Query.SQL.Add('INSERT INTO csm_master ( SampleCode, Artikelnummer, ArtikelBez, Status, KundenNr, ImportDatei)'+
                           'values (:SampleCode, :Artikelnummer, :ArtikelBez, :Status, :KundenNr, :ImportDatei ) set :ID = scope_identity()');
  dUniLabSql.Query.Parameters.ParamByName('ID').Direction := pdReturnValue;
  dUniLabSql.Query.Parameters.ParamByName('SampleCode').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('SampleCode').Value := aSampleCode;
  dUniLabSql.Query.Parameters.ParamByName('Artikelnummer').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('Artikelnummer').Value := aArtikelnummer;
  dUniLabSql.Query.Parameters.ParamByName('ArtikelBez').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('ArtikelBez').Value := aArtikelBez;
  dUniLabSql.Query.Parameters.ParamByName('Status').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TStatus),Ord(TStatus.Neu));
  dUniLabSql.Query.Parameters.ParamByName('KundenNr').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('KundenNr').Value := self.prpKundenNr;
  dUniLabSql.Query.Parameters.ParamByName('ImportDatei').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('ImportDatei').Value := ExtractFileName(FAktuelleDateiName);
  dUniLabSql.Query.ExecSQL;
  result := (dUniLabSql.Query.Parameters.ParamByName('ID').Value);
end;



procedure TUniLabCSV.importDetailEx(aMasterID : Integer;
                                    const aParameter, aErgebnis, aHighLimit,
                                          aEinheit, aMethode, aCodierung : string);
var
  mLadisSatz, mAnalyseNr, mID : Integer;
begin
  dUniLabSql.qrSatz.Close;
  dUniLabSql.qrSatz.Open;
  dUniLabSql.Query.SQL.Clear;
  dUniLabSql.Query.Parameters.Clear;
  dUniLabSql.Query.SQL.Add('INSERT INTO csm_detail('+
                           'FK_Master, Status,Ergebnis,HighLimit,Einheit,Methode,Codierung, FK_Parameter)'+
                           'values (:FK_Master,:Status,:Ergebnis,:HighLimit,:Einheit,:Methode,:Codierung, :FK_Parameter)');
  dUniLabSql.Query.Parameters.ParamByName('FK_Master').DataType := ftInteger;
  dUniLabSql.Query.Parameters.ParamByName('FK_Master').Value := aMasterID;
  dUniLabSql.Query.Parameters.ParamByName('Status').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('Status').Value := GetEnumName(TypeInfo(TStatus),Ord(TStatus.Neu));
//  dUniLabSql.Query.Parameters.ParamByName('Parameter').DataType := ftString;
//  dUniLabSql.Query.Parameters.ParamByName('Parameter').Value := aParameter;
  dUniLabSql.Query.Parameters.ParamByName('Ergebnis').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('Ergebnis').Value := aErgebnis;
  dUniLabSql.Query.Parameters.ParamByName('HighLimit').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('HighLimit').Value := aHighLimit;
  dUniLabSql.Query.Parameters.ParamByName('Einheit').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('Einheit').Value := aEinheit;
  dUniLabSql.Query.Parameters.ParamByName('Methode').DataType := ftString;
  dUniLabSql.Query.Parameters.ParamByName('Methode').Value := aMethode;
  dUniLabSql.Query.Parameters.ParamByName('Codierung').DataType := ftString;
  dUniLabSql.bestimmeSatz(aParameter, aHighLimit, mLadisSatz, mAnalyseNr, mID);
//  dUniLabSql.Query.Parameters.ParamByName('LadisSatz').DataType := ftInteger;
//  dUniLabSql.Query.Parameters.ParamByName('LadisSatz').Value := mLadisSatz;
//  dUniLabSql.Query.Parameters.ParamByName('LadisAnalyseNr').DataType := ftInteger;
//  dUniLabSql.Query.Parameters.ParamByName('LadisAnalyseNr').Value := mAnalyseNr;
  dUniLabSql.Query.Parameters.ParamByName('FK_Parameter').DataType := ftInteger;
  dUniLabSql.Query.Parameters.ParamByName('FK_Parameter').Value := mID;
  if Trim(aCodierung) <> '' then
    dUniLabSql.Query.Parameters.ParamByName('Codierung').Value := aCodierung
  else
    dUniLabSql.Query.Parameters.ParamByName('Codierung').Value := Null;
//  dUniLabSql.Query.sql.SaveToFile('Sql.Text');
  dUniLabSql.Query.ExecSQL;
end;

procedure TUniLabCSV.verschiebeDatei;
var
  mPfad,
  mDatei,
  mExt,
  mZielPfad : String;
  mPosExt : Integer;
begin
  mZielPfad := aZielPfad;
  mPfad := ExtractFilePath(aZielPfad);
  mDatei := extractfilename(aZielPfad);
  mExt := ExtractFileExt(aZielPfad);
  if Trim(mExt) <> '' then
  begin
    mDatei := Copy(mDatei,1,Pos(mExt,mDatei)-1);
    // Punkt löschen
    Delete(mExt,1,1);
  end;

  mZielPfad  := erstelleTmpDatei(mPfad + mDatei , mExt, aDaten);
  TFile.Move(aQuellPfad, mZielPfad);
end;

function TUniLabCSV.waehleImportArt(aDaten : TStringlist):IUniLabImpExp;
var
  mUniLabAnfrageCSV : TUniLabFertigwareCSV;
  mUniLabProbeCSV : TUniLabRohwareCSV;
begin
  result := nil;
  if aDaten.Count = 0 then
    raise EKeineDaten.Create('Keine Daten!');

  mUniLabAnfrageCSV := TUniLabFertigwareCSV.Create(FImpExpParaUniLab);
  // Erste Zeile wird ignoriert
  if mUniLabAnfrageCSV.isDieseKlasse(aDaten[1], FAktuelleDateiName) then
  begin
    result := mUniLabAnfrageCSV;
    exit;
  end;
  mUniLabAnfrageCSV.Free;

  mUniLabProbeCSV := TUniLabRohwareCSV.Create(FImpExpParaUniLab);
  // Erste Zeile wird ignoriert
  if mUniLabProbeCSV.isDieseKlasse(aDaten[1], FAktuelleDateiName) then
  begin
    result := mUniLabProbeCSV;
    exit;
  end;
  mUniLabProbeCSV.Free;
end;

constructor TUniLabCSV.TProbe.Create;
begin
  inherited Create;
  FProbe := TStringlist.Create;
  FAnalyse := TStringlist.Create;
end;

destructor TUniLabCSV.TProbe.Destroy;
var
  I: Integer;
begin
  for I := 0 to FAnalyse.Count-1 do
  begin
    if Assigned(FAnalyse.Objects[i]) then
      FAnalyse.Objects[i].Free;
  end;
  FAnalyse.Free;

  for I := 0 to FProbe.Count-1 do
  begin
    if Assigned(FProbe.Objects[i]) then
      FProbe.Objects[i].Free;
  end;

  FProbe.Free;
  inherited Destroy;
end;

class function TUniLabRohwareCSV.getHeader(aDelimiter: char): string;
begin
  result := EncloseValue(cRohwareHeaderCols[TRohwareHeaderCols.rwProbencode],QuotedChar) + aDelimiter +
            EncloseValue(cRohwareHeaderCols[TRohwareHeaderCols.rwArtikelnummer],QuotedChar) + aDelimiter +
            EncloseValue(cRohwareHeaderCols[TRohwareHeaderCols.rwArtikelbezeichnung],QuotedChar) + aDelimiter +
            EncloseValue(cRohwareHeaderCols[TRohwareHeaderCols.rwParameter],QuotedChar) + aDelimiter +
            EncloseValue(cRohwareHeaderCols[TRohwareHeaderCols.rwErgebnis],QuotedChar) + aDelimiter +
            EncloseValue(cRohwareHeaderCols[TRohwareHeaderCols.rwHighLimit],QuotedChar) + aDelimiter +
            EncloseValue(cRohwareHeaderCols[TRohwareHeaderCols.rwEinheit],QuotedChar) + aDelimiter +
            EncloseValue(cRohwareHeaderCols[TRohwareHeaderCols.rwMethode],QuotedChar);
end;

function TUniLabRohwareCSV.getProdukt:string;
begin
  result := FDatenZeile[Integer(TRohwareHeaderCols.rwArtikelbezeichnung)]
end;

function TUniLabRohwareCSV.getZeilenCode: string;
begin
  result := FDatenZeile[Integer(TRohwareHeaderCols.rwProbencode)];
end;

procedure TUniLabRohwareCSV.importdetail;
begin
  importDetailEx(aMasterID,
                 FDatenZeile[Integer(TRohwareHeaderCols.rwParameter)],
                 FDatenZeile[Integer(TRohwareHeaderCols.rwErgebnis)],
                 FDatenZeile[Integer(TRohwareHeaderCols.rwHighLimit)],
                 FDatenZeile[Integer(TRohwareHeaderCols.rwEinheit)],
                 FDatenZeile[Integer(TRohwareHeaderCols.rwMethode)],'');
end;

function TUniLabRohwareCSV.importMaster:Integer;
begin
  result := importMasterEx(FDatenZeile[Integer(TRohwareHeaderCols.rwProbencode)],
                           FDatenZeile[Integer(TRohwareHeaderCols.rwArtikelnummer)],
                           FDatenZeile[Integer(TRohwareHeaderCols.rwArtikelbezeichnung)]);
end;

function TUniLabRohwareCSV.IsTitelZeile: Boolean;
begin
  result := FDatenZeile[Integer(TRohwareHeaderCols.rwProbencode)] = cRohwareHeaderCols[TRohwareHeaderCols.rwProbencode];
end;

procedure TUniLabRohwareCSV.prepDaten;
var
  i : integer;
  mAnfrage : TProbe;
  mAnalyse : TStringlist;
begin
//  mAnfrage := nil;
//  FCmpRequestCode := '';
//  FProbenListe.Clear;
//  // Daten vorbereiten...
//  // I mit 1 beginnen, da Spaltentitel nicht eingelesen werden.
//  for I := 1 to FAktuelleDatei.Count-1 do
//  begin
//    FDatenZeile.Clear;
//    FDatenZeile.DelimitedText := doubleQuoteValues(FAktuelleDatei[i],Delimiter);
//    FAktuellerProbencode := FDatenZeile[Integer(TRohwareHeaderCols.scSampleCode)];
//    if(FAktuellerProbencode <> FCmpRequestCode)then
//    begin
//      mAnfrage := TProbe.Create;
//      mAnfrage.FProbe.Add(GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(TRohwareHeaderCols.scSampleCode))+'='+ FDatenZeile[Integer(TRohwareHeaderCols.scSampleCode)]);
//      mAnfrage.FProbe.Add(GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(TRohwareHeaderCols.scgkArtikelnummer))+'='+ FDatenZeile[Integer(TRohwareHeaderCols.scgkArtikelnummer)]);
//      mAnfrage.FProbe.Add(GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(TRohwareHeaderCols.scDescription))+'='+ FDatenZeile[Integer(TRohwareHeaderCols.scDescription)]);
//      FProbenListe.AddObject(FAktuellerProbencode,mAnfrage);
//    end;
//    // Freigabe erfolgt im Destrukctor von TUniLabProbeCSV
//    mAnalyse := TStringlist.Create;
//    mAnalyse.Add(GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(TRohwareHeaderCols.scParameter))+'='+ FDatenZeile[Integer(TRohwareHeaderCols.scParameter)]);
//    mAnalyse.Add(GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(TRohwareHeaderCols.scPaStringValue))+'='+ FDatenZeile[Integer(TRohwareHeaderCols.scPaStringValue)]);
//    mAnalyse.Add(GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(TRohwareHeaderCols.scPaUnit))+'='+ FDatenZeile[Integer(TRohwareHeaderCols.scPaUnit)]);
//    mAnalyse.Add(GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(TRohwareHeaderCols.scPaStatusDescription))+'='+ FDatenZeile[Integer(TRohwareHeaderCols.scPaStatusDescription)]);
//    mAnalyse.Add(GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(TRohwareHeaderCols.scPaDescription))+'='+ FDatenZeile[Integer(TRohwareHeaderCols.scPaDescription)]);
//    mAnfrage.FAnalyse.AddObject(FAktuellerProbencode,mAnalyse);
//    // Letzten SampleCode merken
//    FCmpRequestCode := FAktuellerProbencode;
//  end;//for
end;

procedure TUniLabRohwareCSV.addProtFeld(const aMsg : String; aStatus : TInfoTyp; aFeld : TRohwareHeaderCols);
begin
  addProt(aMsg,GetEnumName(TypeInfo(TRohwareHeaderCols),Ord(aFeld)),aStatus);
end;

procedure TUniLabRohwareCSV.pruefeCsmParameter;
begin
  if not dUniLabSql.findParameter(FDatenZeile[Integer(TRohwareHeaderCols.rwParameter)]) then
    raise EInvalidCsmParamter.CreateFmt('Unbekannter Parameter: %s', [FDatenZeile[Integer(TRohwareHeaderCols.rwParameter)]]);

  if (FDatenZeile[Integer(TRohwareHeaderCols.rwParameter)] = 'K_Listeria / g')
  and  (Trim(FDatenZeile[Integer(TRohwareHeaderCols.rwHighLimit)]) = '') then
    raise EInvalidCsmParamter.CreateFmt('Parameter: "%s" hat kein HighLimit!', [FDatenZeile[Integer(TRohwareHeaderCols.rwParameter)]]);
end;

function TUniLabRohwareCSV.pruefeKopfzeile(const aZeile: string; aDelimiter, aQuotedChar : char; out aKopfZeile : string; const aDateiname: String = ''):Boolean;
var
  I: TRohwareHeaderCols;
  mFehlerListe,
  mDelimitedLine : TStringList;
  s : string;
  mZeile : string;
  mFehlerAufgetreten : Boolean;
begin
  if not inherited pruefeKopfzeile(aZeile, aDelimiter, aQuotedChar, aKopfZeile) then
  begin
    result := false;
    exit;
  end;
  mZeile := aKopfZeile;
//  FCsvReader.Clear;
//  FCsvReader.LoadFromString(aKopfZeile);
  mFehlerAufgetreten := false;
  mDelimitedLine := TStringList.Create;
  mFehlerListe := TStringList.Create;
  try
    mDelimitedLine.Delimiter := Delimiter;
    mDelimitedLine.QuoteChar := aQuotedChar;
    mDelimitedLine.DelimitedText := mZeile;
//    if FCsvReader.Fieldscount <> Integer(High(TRohwareHeaderCols))+1 then
    if mDelimitedLine.count <> Integer(High(TRohwareHeaderCols))+1 then
    begin
      result := false;
      exit;
//      s := Format('Anzahl der Spalten (%d) ist ungleich der erwarteten Anzahl (%d). Keine Rohware-Datei.',[mDelimitedLine.Count,Integer(High(TRohwareHeaderCols))]);
//      addProt(s,TInfoTyp.Fehler);
//      raise EInvalidHeaderLine.Create(s);
    end;

    for I := Low(TRohwareHeaderCols) to High(TRohwareHeaderCols) do
    begin
//      if FCsvReader.GetValue(Integer(i),0) <> cRohwareHeaderCols[i] then
      if (mDelimitedLine.IndexOf(cRohwareHeaderCols[i]) = -1)then
      begin
        mFehlerAufgetreten := true;
        if Trim(aDateiname) <> '' then
          self.FAktuelleDateiName := aDateiname;
        addProtFeld(Format('Feld "%s" fehlt',[cRohwareHeaderCols[i]]),TInfoTyp.Fehler,i)
      end;
    end;//for
    if mFehlerAufgetreten then
      raise EInvalidHeaderLine.Create('Fehler in Kopfzeile');
  finally
    FreeAndNil(mDelimitedLine);
    FreeAndNil(mFehlerListe);
  end;
  result := true;
end;

procedure TUniLabRohwareCSV.setResultPA(aRowID : integer;aResultList: TStringList);
begin

end;

end.
