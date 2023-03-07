unit uAutoActionThreads;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads, uAutoAction,
  SyncObjs, uAutoActionDB,IniFiles, uLafaktuManager;

type
  TOpenBelegDateiFn = reference to procedure;
  {{
  Es werden automatisch auszuführende Aktionen
  sowohl aus der Datenbank als auch aus einer Textdatei verarbeitet.
  }
  TAutoActionThread = class(TBasisThread)
  private
    fAutoAction: TAutoAction;
    fAutoActionDB: TAutoActionDB;
    fBelegListe: TStringList;
    fInifile: TInifile;
    fLafaktuManager: TLafaktuManager;
    fMitarbeiterNr: Integer;
    fUndoneBelegListe: TStringList;
    procedure OpenBelegDatei;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(aMitarbeiterNr: Integer; const aConnectionString: string); reintroduce;
    destructor Destroy; override;
  end;


implementation

uses
  Typen, uLafaktu, JclStrings, DateUtils, System.IOUtils;

{
************************************************************************************************************************************************************************************************************************************************ TAutoActionThread *************************************************************************************************************************************************************************************************************************************************
}
constructor TAutoActionThread.Create(aMitarbeiterNr: Integer; const aConnectionString: string);
begin
  inherited Create;
  Priority := tpIdle;
  fMitarbeiterNr := aMitarbeiterNr;
  fAutoActionDB := TAutoActionDB.Create(nil);
  fAutoAction:= TAutoAction.Create;
  fInifile:= TInifile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
  fBelegListe := TStringList.Create();
  fLafaktuManager := TLafaktuManager.Create(aConnectionString,
                                            false, // MitInfo
                                            0 // MsgWin
                                            );
  fUndoneBelegListe := TStringList.Create();
end;

destructor TAutoActionThread.Destroy;
begin
  FreeAndNil(fUndoneBelegListe);
  FreeAndNil(fLafaktuManager);
  FreeAndNil(fBelegListe);
  FreeAndNil(fAutoActionDB);
  FreeAndNil(fAutoAction);
  FreeAndNil(fInifile);
  inherited Destroy;
end;

procedure TAutoActionThread.ExecutePrim;
var
  mBelegDateiName, mBelegNr, mTextZeile: string;
  mJahr,mAktuellesJahr,
  i,mBelegNrInt,mSleepCounter: Integer;
  mLafaktuBelegTyp: TLafaktuBelegTyp;
  mBelegDatei: TextFile;
  mIsOpened: Boolean;
begin
  mIsOpened := False;
  try
    fAutoActionDB.LadeMitarbeiterActions(fMitarbeiterNr, TAutoActionStatus.aasToDo);
    // Alle Daten aus der Query abarbeiten.
    while (not fAutoActionDB.qrAction.Eof)
    do begin
      fAutoActionDB.FuellAutoAction(fAutoAction);
      // Status in DB ändern
      fAutoActionDB.SetStatus(fAutoAction.ID, TAutoActionStatus.aasProcessing);
      SendMessage(Application.MainFormHandle, cOnAutoAction, Integer(fAutoAction),0);
      // Abbrechen falls der terminiert wurde
      if Terminated
      then break;
      fAutoActionDB.qrAction.Next;
    end;//while

    // Jetzt schauen, ob es Jobs in der Textdatei gibt
    // Derzeit (06.03.2023) sind in der Textdatei nur Rechnungs- oder Gutschrifts-Nummern aus Lafaktu.
    mBelegDateiName := fInifile.ReadString('Lafaktu','ImportDatei','');
    if (Trim(mBelegDateiName) = '')
    then raise Exception.Create('Lafaktu-Import ist nicht in Ladis.ini gesetzt!');

    if not FileExists(mBelegDateiName)
    then raise Exception.CreateFmt('Lafaktu-Import aus Ladis.ini existiert nicht!',[mBelegDateiName]);

    mSleepCounter := 0;
    fBelegListe.Clear;
    fUndoneBelegListe.Clear;
    repeat
      try
        try
          // Lafaktu öffnet die Datei exklusiv und schreibt die Belegnummern
          // Hier wird die Datei auch exklusiv geöffnet, die Belegnummern in die Belegnummern-Liste geschrieben und der Dateiinhalt gelöscht.
          // Datei exklusiv öffnen
          FileMode := fmOpenReadWrite or fmExclusive;
          AssignFile(mBelegDatei, mBelegDateiName);
          Reset(mBelegDatei);
          // Merken, dass die Datei geöffnet ist
          mIsOpened := true;
          while not Eof(mBelegDatei)
          do begin
            ReadLn(mBelegDatei, mTextZeile);
            fBelegListe.Add(mTextZeile);
          end;
          // Datei-Inhalt löschen
          Rewrite(mBelegDatei);
          break;
        except
          Inc(mSleepCounter);

          if (mSleepCounter > 4)
          then raise Exception.CreateFmt('Kann die Daten aus Lafaktu-Import-Datei nicht laden!',[mBelegDateiName]);

          sleep(100);
        end;
      finally
        if mIsOpened
        then CloseFile(mBelegDatei);
      end;
    until false;

    for i := 0 to fBelegListe.Count - 1
    do begin
      mBelegNr := Trim(fBelegListe[i]);

      if(mBelegNr = '')
      then Continue;

      if(mBelegNr[1] = 'G')
      then begin
        mLafaktuBelegTyp := TLafaktuBelegTyp.laGutschrift;
        mBelegNr := JclStrings.StrRestOf(mBelegNr, 2);
      end
      else mLafaktuBelegTyp := TLafaktuBelegTyp.laRechnung;

      TryStrToInt(mBelegNr,mBelegNrInt);
      if(mLafaktuBelegTyp = TLafaktuBelegTyp.laGutschrift)
      then mBelegNrInt := -mBelegNrInt;

      mAktuellesJahr := YearOf(now);
      for mJahr := YearOf(now) downto mAktuellesJahr-10
      do begin
        if fLafaktuManager.LadeEinenBeleg(mBelegNrInt,mJahr,mLafaktuBelegTyp)
        then begin
//          fLafaktuManager.
          mBelegNr := '';
          break;
        end;//if
      end;//for
    end;//for
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorAutoActionThread,Integer(PChar('Fehler in TAutoActionThread -> '+E.Message)),0);
  end;
end;

procedure TAutoActionThread.OpenBelegDatei;
begin
end;



end.
