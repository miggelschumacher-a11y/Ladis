unit uGlimsAktion;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, uStringlistEx, Inifiles,  Data.DB, Data.Win.ADODB,
  uGlims;

type
  TGlimsAktion = class(TInterfacedObject)
  private
      fInifile: TInifile;
      fProtokollHeader: string;
      fFehlerListe: TStringlistEx;
      fProtokoll: TStringlistEx;
      fConnectionPtr: TAdoConnection;
    procedure SendFehlerMail;
    procedure DoProtokoll;
    procedure SaveProtokoll;
    function GetProtokollOrdner: string;
  public
    type
      TAktion =
        (
          impKunde,
          impAnsprechPartner,
          impProbe,
          impProbePruefauftrag,
          impPruef,
          impMesswerte
        );
  public
    const
      cProtokollDateiname = 'GLIMS-Import-Protokoll';
      cProtokollExt = '.prot';
    constructor Create(aConnection: TAdoConnection);
    destructor Destroy; override;
    class procedure StaticImport(aConnection: TAdoConnection); overload; static;
    class procedure StaticImport(aConnection: TAdoConnection; aAktion: TAktion; aMsgWin: THandle; aUeberschreiben, aSendFehlerMail: Boolean; aSiteID: Integer; aProtokoll: TStringlistEx = nil); overload; static;
    procedure DoImport;
    //1 Loescht alte Protokolle
    procedure CheckProtokollOrdner;
    property ProtokollOrdner: string read GetProtokollOrdner;
  end;


implementation

uses
  uGlimsAnsprechPartner, uGlimsKunde, uDatei,uGlimsProbe, uGlimsMesswert, Calls, uEmail,Math,
  JclAnsiStrings, uGlimsPruef, uGlimsProbePruefauftrag, Typen, Sonstig, DateUtils,
  IOUtils, JclStrings, uException, uConvertDatum, dDB;

type
  EStopzeit = class(ELadisException)
  end;

{
*************************************************************************************************************************************************************************************************************************************************** TGlimsAktion ***************************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsAktion.Create(aConnection: TAdoConnection);
var
  mFilePath : string;
begin
  inherited Create;
  mFilePath := ExtractFilePath(ParamStr(0)) + 'Ladis.ini';
  fInifile := TInifile.Create(mFilePath);

  if not (FileExists(mFilePath))
  then raise Exception.CreateFmt('TGlimsAktion.Create -> Ini-Datei "%s" nicht gefunden',[mFilePath])
  else fInifile := TIniFile.Create(mFilePath);

  fFehlerListe := TStringlistEx.Create();
  fProtokoll := TStringlistEx.Create();
  fConnectionPtr := aConnection;
end;

destructor TGlimsAktion.Destroy;
begin
  FreeAndNil(fProtokoll);
  FreeAndNil(fFehlerListe);
  FreeAndNil(fInifile);
  inherited Destroy;
end;

//1 Loescht alte Protokolle
procedure TGlimsAktion.CheckProtokollOrdner;
var
  mSuchRec: TSearchRec;
  mDateiListe : TDateiListe;
  mDatei : TDatei;
  mDateiHandle : THandle;
  mVergleichsZeitpunkt : TDateTime;
  i : integer;
begin
  mDateiListe := TDateiListe.Create;
  try
    mDateiHandle := FindFirst(self.ProtokollOrdner + '*' + cProtokollExt, faAnyFile, mSuchRec);
    while (mDateiHandle = 0)
    do begin
      mDatei := TDatei.Create;
      mDatei.SearchRec := mSuchRec;
      mDateiListe.Add(mDatei);
      mDateiHandle  := FindNext(mSuchRec);
    end;

    mDateiListe.Sort(TDateiListe.TSortByTimeStamp.Create);
    mVergleichsZeitpunkt := IncDay(Now, -30);
    for I := 0 to mDateiListe.Count-1
    do begin
      // Die Liste ist nach Erstell-Zeitpunkt aufsteigend sortiert.
      // Wenn der Erstell-Zeitpunkt der aktuellen Datei groesser als der "mVergleichsZeitpunkt" ist,
      // werden keine weiteren Dateien gelöscht und die Routine wird verlassen.
      if(mDateiListe[i].SearchTimestamp > mVergleichsZeitpunkt)
      then break;

      SysUtils.DeleteFile(self.ProtokollOrdner + mDateiListe[i].SearchRec.Name)
    end; //for
  finally
    FreeAndNil(mDateiListe);
  end;
end;

procedure TGlimsAktion.DoImport;
const
  cGlimsImport = 'GLIMS-Import';
  cKundeSection = 'Import-Kunde-Aus-GLIMS';
  cProbeSection = 'Import-Probe-Aus-GLIMS';
  cProbePruefAuftragSection = 'Import-ProbePruefauftrag-Aus-GLIMS';
  cAnsprechpartnerSection = 'Import-Ansprechpartner-Aus-GLIMS';
  cMesswertPruefSection = 'Import-MesswertPruef-Aus-GLIMS';
  cPruefSection = 'Import-Pruef-Aus-GLIMS';
  cImport = 'Import';
  cUeberschreiben = 'Ueberschreiben';
var
  mAktion: TAktion;
  mGLimsImport : IGLimsImport;
  mGLimsImportFrequenz: integer;
  mAktuelleZeit: TDateTime;
  s,mStopZeitStr: string;
  mStopZeit: TDateTime;
  mJahr, mMonat, mTag, mStunde, mMinute: integer;
  mStartzeit: TDatetime;
  mSiteID: Integer;
  mSearchRec : TSearchRec;
  mMaxStopZeit : TDateTime;
begin
  fFehlerListe.Clear;
  repeat
    // Import-Aktionen aus Ini-Datei holen.
    mGLimsImportFrequenz := Math.Max(fInifile.ReadInteger(cGlimsImport, 'GLimsImportFrequenz', 100),0);
    mStopZeitStr := fInifile.ReadString(cGlimsImport, 'Stopzeit', '');
    mSiteID := fInifile.ReadInteger(cGlimsImport, 'SiteID', 0);

    if(mSiteID <= 0)
    then raise Exception.CreateFmt('TGlimsAktion.DoImport - SiteID (%d) ist ungültig!',[mSiteID]);

    mAktuelleZeit := now;
    mJahr := YearOf(mAktuelleZeit);
    mMonat := MonthOf(mAktuelleZeit);
    mTag := DayOfTheMonth(mAktuelleZeit);
    mMaxStopZeit := EncodeDateTime(mJahr, mMonat, mTag, 19, 30, 0, 0);

    try
      s := StrBefore(':',mStopZeitStr);
      TryStrToInt(s,mStunde);
      if(Math.InRange(mStunde, 0, 24) = false)
      then raise EStopzeit.Create('Stunde');

      s := StrAfter(':',mStopZeitStr);
      TryStrToInt(s,mMinute);
      if(Math.InRange(mMinute, 0, 60) = false)
      then raise EStopzeit.Create('Minute');

      mStopZeit := EncodeDateTime(mJahr, mMonat, mTag, mStunde, mMinute, 0, 0);
      if(mStopZeit > mMaxStopZeit)
      then mStopZeit := mMaxStopZeit;
    except
      on E : EStopzeit
      do mStopZeit := mMaxStopZeit;
    end; //except

//    TConvertDatum.Static_GetMinDateTimeStr;

    if FindFirst(OrigDirVz + 'LAB-IMPORT\AMPEL.ROT', faArchive, mSearchRec) = 0
    then begin
      Application.Terminate;
      exit;
    end;

    mGLimsImport := nil;
    mStartzeit := now;
    for mAktion := Low(TAktion) to High(TAktion) do
    begin
      try
        case mAktion of
          TAktion.impKunde :
          begin
            if fInifile.ReadBool(cKundeSection,cImport, false) then
            begin
              mGLimsImport := TGlimsKunde.Create(fConnectionPtr,
                                                 0, // MsgWin
                                                 fInifile.ReadBool(cKundeSection, cUeberschreiben, false),
                                                 mSiteID);
            end;
          end;

          TAktion.impProbe :
          begin
            if fInifile.ReadBool(cProbeSection,cImport, false) then
            begin
              mGLimsImport := TGLimsProbe.Create(fConnectionPtr,
                                                 0, // MsgWin
                                                 fInifile.ReadBool(cProbeSection, cUeberschreiben, false),
                                                 mSiteID);
            end;
          end;

          TAktion.impProbePruefauftrag :
          begin
            if fInifile.ReadBool(cProbePruefAuftragSection,cImport, false) then
            begin
              mGLimsImport := TGlimsProbePruefauftrag.Create(fConnectionPtr,
                                                             0, // MsgWin
                                                             fInifile.ReadBool(cProbePruefAuftragSection, cUeberschreiben, false),
                                                             mSiteID);
            end;
          end;

          TAktion.impAnsprechPartner :
          begin
            if fInifile.ReadBool(cAnsprechpartnerSection,cImport, false) then
            begin
              mGLimsImport := TGlimsAnsprechPartner.Create(fConnectionPtr,
                                                           0, // MsgWin
                                                           fInifile.ReadBool(cAnsprechpartnerSection, cUeberschreiben, false),
                                                           mSiteID);
            end;
          end;

          TAktion.impMesswerte :
          begin
            if fInifile.ReadBool(cMesswertPruefSection,cImport, false) then
            begin
              mGLimsImport := TGlimsMesswert.Create(fConnectionPtr,
                                                    0, // MsgWin
                                                    fInifile.ReadBool(cMesswertPruefSection, cUeberschreiben, false),
                                                    mSiteID);
            end;
          end;

          TAktion.impPruef :
          begin
            if fInifile.ReadBool(cPruefSection,cImport, false) then
            begin
              mGLimsImport := TGlimsPruef.Create(fConnectionPtr,
                                                 0, // MsgWin
                                                 fInifile.ReadBool(cPruefSection, cUeberschreiben, false),
                                                 mSiteID);
            end;
          end;
        end;//case

        if Assigned(mGLimsImport)
        then begin
          mGLimsImport.Startzeit := mStartzeit;
          mGLimsImport.Import;

          if(mGLimsImport.FehlerListe.Count > 0)
          then begin
            fFehlerListe.Add(mGLimsImport.ImportProtHeader);
            fFehlerListe.AddStrings(mGLimsImport.FehlerListe);
            fFehlerListe.Add(mGLimsImport.ImportProtFooter);
            // Leerzeile
            fFehlerListe.Add('');
          end;

          if(mGLimsImport.Info.Count > 0)
          then begin
            fProtokoll.Add(mGLimsImport.ImportProtHeader);
            fProtokoll.AddStrings(mGLimsImport.Info);
            fProtokoll.Add(mGLimsImport.ImportProtFooter);
            // Leerzeile
            fProtokoll.Add('');
          end;
        end; //if
      finally
        mGLimsImport := nil;
      end;
    end; //for

    if (fFehlerListe.Count > 0)
    then SendFehlerMail;

    if (fProtokoll.Count > 0)
    then DoProtokoll;

    if(now >= mStopzeit)
    then break;

    sleep(mGLimsImportFrequenz);
  until false;
end;

procedure TGlimsAktion.DoProtokoll;
begin
  SaveProtokoll;
  CheckProtokollOrdner;
end;

function TGlimsAktion.GetProtokollOrdner: string;
begin
  result := IncludeTrailingPathDelimiter(NormDirVz + cGlimsImportProtokolle);
end;

procedure TGlimsAktion.SaveProtokoll;
var
  mDateiname : string;
begin
  ForceDirectories(ProtokollOrdner);
  mDateiname := TDatei.StaticUniqueFileName(ProtokollOrdner,cProtokollDateiname,'txt',uqfTag);
  try
    TFile.AppendAllText(mDateiname,fProtokoll.Text);
    fProtokoll.Clear;
  except
    // Es gab Probleme dem Schreiben in die Protkoll-Datei.
    // Evtl. hat sie jemand geöffnet.
    // Die Daten in fProtokoll werden gelöscht, wenn mehr als 10000 Zeilen darin sind.   //
    if fProtokoll.Count > 10000
    then fProtokoll.Clear;
  end;
end;

procedure TGlimsAktion.SendFehlerMail;
var
  mPara, mAdressen : TStringlist;
  i : integer;
begin
  mPara := TStringlist.Create;
  mAdressen := TStringlist.Create;
  try
    try
      mPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.ImportVonGLIMS];
      if TEmail.LadeEmailAdressen(mPara, mAdressen)
      then begin
        mPara.Values['From'] := 'Ladis@intertek.com';
        mPara.Values['subject'] := 'Fehler beim Import von GLIMS';

        for I := 0 to mAdressen.Count-1
        do mPara.Values['to'+ StrPadLeft(IntToStr(i+1),2,'0')] := mAdressen[i];

        for I := 0 to fFehlerListe.Count-1
        do mPara.Values['Body'] := mPara.Values['Body'] + fFehlerListe[i] + '<br>';

        mPara.Values['Body'] := mPara.Values['Body'] + '<br><br>';
        TEmail.StaticSendeEmailSMTP(mPara);
      end;
    except
      on E: Exception
      do trace('TGlimsAktion.SendFehlerMail ---> ' + E.Message);
    end;
  finally
    mPara.Free;
    mAdressen.Free;
  end;
end;

class procedure TGlimsAktion.StaticImport(aConnection: TAdoConnection);
var
  mGlimsAktion : TGlimsAktion;
begin
  mGlimsAktion := TGlimsAktion.Create(aConnection);
  try
    mGlimsAktion.DoImport;
  finally
    mGlimsAktion.Free;
  end;
end;

class procedure TGlimsAktion.StaticImport(aConnection: TAdoConnection; aAktion: TAktion; aMsgWin: THandle; aUeberschreiben, aSendFehlerMail: Boolean; aSiteID: Integer; aProtokoll: TStringlistEx = nil);
var
  mGLimsImport : IGLimsImport;
begin
  case aAktion of
    TAktion.impKunde : mGLimsImport := TGlimsKunde.Create(aConnection,aMsgWin, aUeberschreiben, aSiteID);
    TAktion.impAnsprechPartner : mGLimsImport := TGlimsAnsprechPartner.Create(aConnection,aMsgWin, aUeberschreiben, aSiteID);
    TAktion.impProbe : mGLimsImport := TGLimsProbe.Create(aConnection,aMsgWin, aUeberschreiben, aSiteID);
    TAktion.impMesswerte : mGLimsImport := TGLimsMesswert.Create(aConnection,aMsgWin, aUeberschreiben, aSiteID);
    TAktion.impPruef : mGLimsImport := TGLimsPruef.Create(aConnection,aMsgWin, aUeberschreiben, aSiteID);
    TAktion.impProbePruefauftrag : mGLimsImport := TGlimsProbePruefauftrag.Create(aConnection,aMsgWin, aUeberschreiben, aSiteID);
    else exit;
  end;

  mGLimsImport.Import;
  if Assigned(aProtokoll)
  then aProtokoll.AddStrings(mGLimsImport.Info);
end;




end.
