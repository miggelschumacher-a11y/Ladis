unit uPbVersandOrdner;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uBasisThreads,
  SyncObjs, uPbVersandManager, uPbVersandDB, Data.DB, Data.Win.ADODB;

type
  /// Thread zum Verschieben der Dateien aus QuellOrdner
  /// zu ZielOrdner.
  /// Quell-Ordner ist normalerweise der OUT-Ordner, der in der Regel im Netzwerk ist, und
  /// Ziel-Ordner ist lokal auf dem PC/Laptop des angemeldeten Anwenders.
  TPbVersandOrdner = class(TBasisThread)
  private
      fZielOrdner: string;
      fPbVersandManager: TPbVersandManager;
      fPbVersandDB: TPbVersandDB;
      fMitarbeiterNr: Integer;
      fMitInfo: Boolean;
      fQuellOrdner: string;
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


uses Typen, System.IOUtils, uPbVersand, dDB;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPbVersandOrdner ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPbVersandOrdner.Create(const aQuellOrdner, aZielOrdner: string; aMitarbeiterNr: Integer; aPbVersandManager: TPbVersandManager);
begin
  inherited Create;
  Priority := tpLowest;
  ZielOrdner := IncludeTrailingBackslash(aZielOrdner);
  QuellOrdner := IncludeTrailingBackslash(aQuellOrdner);
  fPbVersandDB := TPbVersandDB.Create(DataDB.VersandCon);
  fMitarbeiterNr := aMitarbeiterNr;
  fPbVersandManager := aPbVersandManager;

  if DirectoryExists(aQuellOrdner)
  and DirectoryExists(aZielOrdner)
  then ContinueWork;
end;

destructor TPbVersandOrdner.Destroy;
begin
  FreeAndNil(fPbVersandDB);
  inherited Destroy;
end;

procedure TPbVersandOrdner.ExecutePrim;
var
  mInfoListe: TStringList;
begin
  try
    if (Trim(QuellOrdner) = '')
    then PostMessage(Application.MainForm.Handle,cOnOrdnerNotExists,Integer(PChar('TPbVersandOrdner -> Quell-Ordner ist nicht gesetzt!')),0);

    if not (DirectoryExists(QuellOrdner))
    then PostMessage(Application.MainForm.Handle,cOnOrdnerNotExists,Integer(PChar(Format('TPbVersandOrdner -> Kein Zugriff auf Quell-Ordner: "%s"!', [QuellOrdner]))),0);

    if (Trim(ZielOrdner) = '')
    then PostMessage(Application.MainForm.Handle,cOnOrdnerNotExists,Integer(PChar('TPbVersandOrdner -> Ziel-Ordner ist nicht gesetzt!')),0);

    if not (DirectoryExists(ZielOrdner))
    then PostMessage(Application.MainForm.Handle,cOnOrdnerNotExists,Integer(PChar(Format('TPbVersandOrdner -> Kein Zugriff auf Ziel-Ordner: "%s"!', [ZielOrdner]))),0);

    StaticLock.Acquire;
    mInfoListe := TStringList.Create();
    try
      try
        OrdnerDurchsuchen;
      except
        on E : EPbVersandAbbruch
        do exit;
        on E : Exception
        do raise
      end;
    finally
      mInfoListe.Free;
      StaticLock.Release;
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
  cDateiTypen : array[0..2] of string[10] = ('PDF',cExelExtension,'XML');
var
  mQuellRec , mZielRec:TSearchRec;
  mNurDateiname : string;
  mDateiHandle : THandle;
  mQuellFileTime: TFileTime;
  mZielFileTime: TFileTime;
  I: Integer;
begin
  StaticLock.Acquire;
  try
    for I := 0 to Length(cDateiTypen)-1 do begin
      FillChar(mQuellRec,SizeOf(mQuellRec),0);
      mDateiHandle := FindFirst(QuellOrdner + '*.' + cDateiTypen[i],faAnyFile, mQuellRec);
      while (mDateiHandle = 0) do begin
        try
          if (mQuellRec.Attr = faDirectory) then
            continue;

          mNurDateiname := TPath.GetFileName(mQuellRec.Name);
          if (FileExists(ZielOrdner + mNurDateiname))
          then begin
            FindFirst(ZielOrdner + mNurDateiname,faAnyFile, mZielRec);
            FileTimeToLocalFileTime(mQuellRec.FindData.ftLastWriteTime, mQuellFileTime);
            if(mZielRec.TimeStamp = mQuellRec.TimeStamp)
            then continue;
          end; //if

          CopyFile(Pchar(QuellOrdner + mQuellRec.Name),Pchar(ZielOrdner + mNurDateiname),false);
        finally
          mDateiHandle  := FindNext(mQuellRec);
        end;
      end; //while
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
  mZielRec :TSearchRec;
  mNurDateiname : string;
  mDateiHandle : THandle;
  mQuellFileTime: TFileTime;
  mZielFileTime: TFileTime;
begin
  StaticLock.Acquire;
  try
    FillChar(mZielRec,SizeOf(mZielRec),0);
    mDateiHandle := FindFirst(ZielOrdner + '*',faAnyFile, mZielRec);
    while (mDateiHandle = 0) do begin
      try
        if (mZielRec.Attr = faDirectory) then
          continue;

        mNurDateiname := TPath.GetFileName(mZielRec.Name);
        if not (FileExists(QuellOrdner + mNurDateiname)) then
          DeleteFile(PWideChar(ZielOrdner + mNurDateiname));

      finally
        mDateiHandle  := FindNext(mZielRec);
      end;
    end; //while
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
