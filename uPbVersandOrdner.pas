unit uPbVersandOrdner;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads,
  SyncObjs, uPbVersandManager, uPbVersandDB, Data.DB, Data.Win.ADODB;

type
  /// zu ZielOrdner.
  /// Quell-Ordner ist normalerweise der OUT-Ordner, der in der Regel im Netzwerk ist, und
  TPbVersandOrdner = class(TBasisThread)
  private
      fZielOrdner: string;
      fPbVersandManager: TPbVersandManager;
      fPbVersandDB: TPbVersandDB;
      fMitarbeiterNr: Integer;
      fMitInfo: Boolean;
      fQuellOrdner: string;
      fMainFormHandle: HWND;
    class var
      fStaticLockZielOrdner: TCriticalSection;
      fStaticLockQuellOrdner: TCriticalSection;
      fStaticLock: TCriticalSection;
    procedure KopiereDateien;
    procedure SetQuellOrdner(const Value: string);
    procedure SetZielOrdner(const Value: string);
    procedure OrdnerDurchsuchen;
    procedure SetMitInfo(const Value: Boolean);
    function GetQuellOrdner: string;
    function GetZielOrdner: string;
    procedure MeldeOrdnerFehler(const aText: string);
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(const aQuellOrdner, aZielOrdner: string; aMitarbeiterNr: Integer; aPbVersandManager: TPbVersandManager); reintroduce;
    destructor Destroy; override;
    //1 Loesche Dateien aus dem Ziel-Ordner, die nicht (mehr) im Quell-Ordner sind.
    procedure SyncZielOrdner;
    property QuellOrdner: string read GetQuellOrdner write SetQuellOrdner;
    property ZielOrdner: string read GetZielOrdner write SetZielOrdner;
    property MitInfo: Boolean read fMitInfo write SetMitInfo;
    class property StaticLock: TCriticalSection read fStaticLock write fStaticLock;
    class property StaticLockQuellOrdner: TCriticalSection read fStaticLockQuellOrdner write fStaticLockQuellOrdner;
    class property StaticLockZielOrdner: TCriticalSection read fStaticLockZielOrdner write fStaticLockZielOrdner;
  end;


implementation


uses Typen, System.IOUtils, uPbVersand, dDB, ActiveX;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPbVersandOrdner ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPbVersandOrdner.Create(const aQuellOrdner, aZielOrdner: string; aMitarbeiterNr: Integer; aPbVersandManager: TPbVersandManager);
begin
  inherited Create;
  Priority := tpLowest;

  // Handle hier holen: Create laeuft im Hauptthread, ExecutePrim nicht.
  if Assigned(Application.MainForm)
  then fMainFormHandle := Application.MainForm.Handle
  else fMainFormHandle := 0;

  ZielOrdner  := aZielOrdner;    // Setter haengt den Backslash bereits an
  QuellOrdner := aQuellOrdner;
  fPbVersandDB := TPbVersandDB.Create(DataDB.VersandCon);
  fMitarbeiterNr := aMitarbeiterNr;
  fPbVersandManager := aPbVersandManager;

  if DirectoryExists(aQuellOrdner)
  and DirectoryExists(aZielOrdner)
  then ContinueWork
  else MeldeOrdnerFehler(Format('TPbVersandOrdner -> Ordner nicht erreichbar, Thread wird nicht gestartet (Quelle: "%s", Ziel: "%s")!',[aQuellOrdner, aZielOrdner]));
end;

destructor TPbVersandOrdner.Destroy;
begin
  // Erst den Thread auslaufen lassen (inherited macht Terminate + WaitFor),
  // danach erst die Ressourcen freigeben, die ExecutePrim noch benutzt.
  inherited Destroy;
  FreeAndNil(fPbVersandDB);
end;

{ Postet eine Fehlermeldung an das Hauptfenster.

  ACHTUNG: Der String wird auf dem Heap angelegt, weil PostMessage asynchron ist
  und ein lokaler (z.B. per Format erzeugter) String beim Verlassen der Methode
  bereits freigegeben waere. Der Handler von cOnOrdnerNotExists MUSS den Zeiger
  nach dem Auslesen mit StrDispose freigeben. }
procedure TPbVersandOrdner.MeldeOrdnerFehler(const aText: string);
var
  mText: PChar;
begin
  if (fMainFormHandle = 0) then
    exit;

  mText := StrNew(PChar(aText));
  if not PostMessage(fMainFormHandle, cOnOrdnerNotExists, WPARAM(mText), 0) then
    StrDispose(mText);   // Message-Queue voll / Fenster weg -> kein Empfaenger, der freigibt
end;


procedure TPbVersandOrdner.ExecutePrim;
var
  mQuelle, mZiel: string;
  mCoInit: HRESULT;
begin
  try
    // ADO ist COM: jeder Thread braucht seine eigene Initialisierung.
    mCoInit := CoInitializeEx(nil, COINIT_APARTMENTTHREADED);
    try
      mQuelle := QuellOrdner;
      mZiel   := ZielOrdner;

      if (Trim(mQuelle) = '') then begin
        MeldeOrdnerFehler('TPbVersandOrdner -> Quell-Ordner ist nicht gesetzt!');
        exit;
      end;

      if not DirectoryExists(mQuelle) then begin
        MeldeOrdnerFehler(Format('TPbVersandOrdner -> Kein Zugriff auf Quell-Ordner: "%s"!', [mQuelle]));
        exit;
      end;

      if (Trim(mZiel) = '') then begin
        MeldeOrdnerFehler('TPbVersandOrdner -> Ziel-Ordner ist nicht gesetzt!');
        exit;
      end;

      if not DirectoryExists(mZiel) then begin
        MeldeOrdnerFehler(Format('TPbVersandOrdner -> Kein Zugriff auf Ziel-Ordner: "%s"!', [mZiel]));
        exit;
      end;

      StaticLock.Acquire;
      try
        try
          OrdnerDurchsuchen;
        except
          on E: EPbVersandAbbruch
          do exit;
        end;
      finally
        StaticLock.Release;
      end;
    finally
      if Succeeded(mCoInit) then
        CoUninitialize;   // nicht bei RPC_E_CHANGED_MODE
    end;
  finally
    // Thread anhalten.
    SuspendWork;
  end;
end;

function TPbVersandOrdner.GetQuellOrdner: string;
begin
  StaticLockQuellOrdner.Acquire;
  try
    result := fQuellOrdner;
  finally
    StaticLockQuellOrdner.Release;
  end;
end;

function TPbVersandOrdner.GetZielOrdner: string;
begin
  StaticLockZielOrdner.Acquire;
  try
    result := fZielOrdner;
  finally
    StaticLockZielOrdner.Release;
  end;
end;

procedure TPbVersandOrdner.KopiereDateien;
const
  cDateiTypen : array[0..2] of string = ('PDF', cExelExtension, 'XML');
  // FAT/SMB liefert Zeitstempel nur im 2-Sekunden-Raster -> Toleranz statt exaktem Vergleich
  cZeitToleranz = 2 / (24 * 60 * 60);
var
  mQuellRec: TSearchRec;
  mQuelle, mZiel: string;
  mQuellDatei, mZielDatei: string;
  mZielZeit: TDateTime;
  I: Integer;
begin
  StaticLock.Acquire;
  try
    mQuelle := QuellOrdner;   // Getter nehmen Locks -> nicht in der Schleife aufrufen
    mZiel   := ZielOrdner;

    for I := Low(cDateiTypen) to High(cDateiTypen) do
    begin
      // Kein FillChar auf TSearchRec: Name ist ein managed string, FillChar
      // wuerde den Refcount umgehen und Speicher lecken.
      if (FindFirst(mQuelle + '*.' + cDateiTypen[I], faAnyFile, mQuellRec) <> 0) then
        continue;
      try
        // Continue springt in einer repeat-Schleife auf die until-Bedingung,
        // FindNext wird also in jedem Fall ausgefuehrt.
        repeat
          if ((mQuellRec.Attr and faDirectory) <> 0) then
            continue;

          mQuellDatei := mQuelle + mQuellRec.Name;
          mZielDatei  := mZiel + mQuellRec.Name;

          // FileAge statt FindFirst: kein Suchhandle, keine Exception, kein Leck.
          if FileAge(mZielDatei, mZielZeit)
          and (Abs(mZielZeit - mQuellRec.TimeStamp) < cZeitToleranz) then
            continue;

          if not CopyFile(PChar(mQuellDatei), PChar(mZielDatei), False) then
            MeldeOrdnerFehler(Format('TPbVersandOrdner -> Kopieren von "%s" nach "%s" fehlgeschlagen (Fehler %d)!',[mQuellDatei, mZielDatei, GetLastError]));
        until (FindNext(mQuellRec) <> 0);
      finally
        SysUtils.FindClose(mQuellRec);   // qualifiziert wegen Windows.FindClose
      end;
    end;//for
  finally
    StaticLock.Release;
  end;
end;

procedure TPbVersandOrdner.OrdnerDurchsuchen;
begin
  fPbVersandManager.OrdnerDurchsuchen(QuellOrdner, MitInfo)
end;

procedure TPbVersandOrdner.SetMitInfo(const Value: Boolean);
begin
  StaticLock.Acquire;
  try
    fMitInfo := value;
  finally
    StaticLock.Release;
  end;
end;

procedure TPbVersandOrdner.SetQuellOrdner(const Value: string);
begin
  StaticLockQuellOrdner.Acquire;
  try
    fQuellOrdner := IncludeTrailingPathDelimiter(value);
  finally
    StaticLockQuellOrdner.Release;
  end;
end;

procedure TPbVersandOrdner.SetZielOrdner(const Value: string);
begin
  StaticLockZielOrdner.Acquire;
  try
    fZielOrdner := IncludeTrailingPathDelimiter(value);
  finally
    StaticLockZielOrdner.Release;
  end;
end;

//1 Loesche Dateien aus dem Ziel-Ordner, die nicht (mehr) im Quell-Ordner sind.
procedure TPbVersandOrdner.SyncZielOrdner;
var
  mZielRec: TSearchRec;
  mQuelle, mZiel: string;
  mZielDatei: string;
begin
  StaticLock.Acquire;
  try
    mQuelle := QuellOrdner;
    mZiel   := ZielOrdner;

    if (FindFirst(mZiel + '*', faAnyFile, mZielRec) <> 0) then
      exit;
    try
      repeat
        // Maske '*' liefert auch '.' und '..' -> Bitmaske pruefen, nicht auf Gleichheit
        if ((mZielRec.Attr and faDirectory) <> 0) then
          continue;

        if FileExists(mQuelle + mZielRec.Name) then
          continue;

        mZielDatei := mZiel + mZielRec.Name;
        if not SysUtils.DeleteFile(mZielDatei) then   // qualifiziert wegen Windows.DeleteFile
          MeldeOrdnerFehler(Format('TPbVersandOrdner -> Loeschen von "%s" fehlgeschlagen (Fehler %d)!', [mZielDatei, GetLastError]));
      until (FindNext(mZielRec) <> 0);
    finally
      SysUtils.FindClose(mZielRec);
    end;
  finally
    StaticLock.Release;
  end;
end;

initialization
  TPbVersandOrdner.StaticLock := TCriticalSection.Create;
  TPbVersandOrdner.StaticLockQuellOrdner := TCriticalSection.Create;
  TPbVersandOrdner.StaticLockZielOrdner := TCriticalSection.Create;

finalization
  TPbVersandOrdner.StaticLock.Free;
  TPbVersandOrdner.StaticLockQuellOrdner.Free;
  TPbVersandOrdner.StaticLockZielOrdner.Free;

end.
