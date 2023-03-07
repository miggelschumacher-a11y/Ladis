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
    procedure OpenBelegDatei(var aBelegDatei: Textfile; const aBelegDateiName: string; aOpenBelegDateiFn: TOpenBelegDateiFn);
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
  fBelegListe.Sorted := true;
  fBelegListe.Duplicates := TDuplicates.dupIgnore;
  fUndoneBelegListe := TStringList.Create();
  fUndoneBelegListe.Sorted := true;
  fUndoneBelegListe.Duplicates := TDuplicates.dupIgnore;
  fLafaktuManager := TLafaktuManager.Create(aConnectionString,
                                            false, // MitInfo
                                            0 // MsgWin
                                            );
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
  i,mBelegNrInt : Integer;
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

    if Terminated
    then exit;

    // Jetzt schauen, ob es Jobs in der Textdatei gibt
    // Derzeit (06.03.2023) sind in der Textdatei nur Rechnungs- oder Gutschrifts-Nummern aus Lafaktu.
    mBelegDateiName := fInifile.ReadString('Lafaktu','ImportDatei','');
    if (Trim(mBelegDateiName) = '')
    then raise Exception.Create('Lafaktu-Import ist nicht in Ladis.ini gesetzt!');

    if not FileExists(mBelegDateiName)
    then raise Exception.CreateFmt('Lafaktu-Import aus Ladis.ini existiert nicht!',[mBelegDateiName]);

    fBelegListe.Clear;
    fUndoneBelegListe.Clear;
    OpenBelegDatei(mBelegDatei,
                   mBelegDateiName,
                   // TOpenBelegDateiFn
                   procedure
                   begin
                     // Hier ist die Datei auch exklusiv geöffnet worden.
                     // Die Belegnummern werden in die Belegnummern-Liste geschrieben und der Dateiinhalt gelöscht.
                     while not Eof(mBelegDatei)
                     do begin
                       ReadLn(mBelegDatei, mTextZeile);
                       fBelegListe.Add(mTextZeile);
                     end;//while
                     // Datei-Inhalt löschen
                     Rewrite(mBelegDatei);
                   end // <<< TOpenBelegDateiFn
                   );
    if(fBelegListe.Count = 0)
    then exit;

    for i := 0 to fBelegListe.Count - 1
    do begin
      mBelegNr := Trim(fBelegListe[i]);

      if(mBelegNr = '')
      then Continue;

      if(mBelegNr[1] = 'G')
      then begin
        mLafaktuBelegTyp := TLafaktuBelegTyp.laGutschrift;
        mBelegNr := JclStrings.StrRestOf(mBelegNr, 2);
        TryStrToInt(mBelegNr,mBelegNrInt);
        mBelegNrInt := -mBelegNrInt;
//        mFakturBelegKopf := TGutschriftKopf.Create(0);
      end
      else begin
        mLafaktuBelegTyp := TLafaktuBelegTyp.laRechnung;
//        mFakturBelegKopf := TRechnungKopf.Create(0)
        TryStrToInt(mBelegNr,mBelegNrInt);
      end;

      if fLafaktuManager.LadeEinenBeleg(mBelegNrInt,
                                        mLafaktuBelegTyp,
                                        // TDoAfterLoadBeleg
                                        procedure(aFakturBelegKopf: IFakturBelegKopf)
                                        begin
                                          fLafaktuManager.DoExportBelegDB(aFakturBelegKopf);
                                        end // <<< TDoAfterLoadBeleg
                                        )
      then break
      else fUndoneBelegListe.Add(mBelegNr);
    end;//for

    fBelegListe.Clear;
    OpenBelegDatei(mBelegDatei,
                   mBelegDateiName,
                   // TOpenBelegDateiFn
                   procedure
                   var
                     i: integer;
                   begin
                     // Hier ist die Datei auch exklusiv geöffnet worden.
                     // Die Belegnummern werden in die Belegnummern-Liste geschrieben und der Dateiinhalt gelöscht.
                     if(Eof(mBelegDatei))
                     then Rewrite(mBelegDatei)
                     else begin
                       while not Eof(mBelegDatei)
                       do begin
                         ReadLn(mBelegDatei, mTextZeile);
                         fBelegListe.Add(mTextZeile);
                       end;//while
                     end;
                     fBelegListe.AddStrings(fUndoneBelegListe);
                     // Datei-Inhalt löschen
                     for I := 0 to fBelegListe.Count - 1
                     do WriteLn(mBelegDatei,fBelegListe[i]);
                   end // <<< TOpenBelegDateiFn
                   );
  except
    on E : Exception
    do SendMessage(Application.MainFormHandle,cOnErrorAutoActionThread,Integer(PChar('Fehler in TAutoActionThread -> '+E.Message)),0);
  end;
end;

procedure TAutoActionThread.OpenBelegDatei(var aBelegDatei: Textfile; const aBelegDateiName: string; aOpenBelegDateiFn: TOpenBelegDateiFn);
var
  mIsOpened: Boolean;
  mSleepCounter: Integer;
begin
  mSleepCounter := 0;
  mIsOpened := false;
  repeat
    try
      try
        // Lafaktu öffnet die Datei exklusiv und schreibt die Belegnummern
        // Hier wird die Datei auch exklusiv geöffnet.
        // Datei exklusiv öffnen
        FileMode := fmOpenReadWrite or fmExclusive;
        AssignFile(aBelegDatei, aBelegDateiName);
        Reset(aBelegDatei);
        // Merken, dass die Datei geöffnet ist
        mIsOpened := true;
        aOpenBelegDateiFn;
        break;
      except
        Inc(mSleepCounter);

        if (mSleepCounter > 4)
        then raise Exception.CreateFmt('Kann die Datei "%s" für die Lafaktu-Belegnummern nicht exklusiv öffnen!',[aBelegDateiName]);

        sleep(100);
      end;
    finally
      if mIsOpened
      then CloseFile(aBelegDatei);
    end;
  until false;
end;



end.
