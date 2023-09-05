unit uProtokoll;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uDatei;

type
  TProtokoll = class(TObject)
  private
    fOrdner: string;
    fProtokoll: TStringList;
    fTageZurueck: Integer;
    fProtExt: string;
    fMaxZeilen: Integer;
    fDateiname: string;
    fUniqueFileTyp: TUniqueFileTyp;
  public
    constructor Create(const aOrdner, aDateiname, aProtExt: string; aTageZurueck, aMaxZeilen: Integer; aUniqueFileTyp: TUniqueFileTyp); overload;
    destructor Destroy; override;
    procedure CheckProtokollOrdner;
    procedure SaveProtokoll;
    property Ordner: string read fOrdner write fOrdner;
    property Protokoll: TStringList read fProtokoll write fProtokoll;
    property TageZurueck: Integer read fTageZurueck write fTageZurueck;
    property ProtExt: string read fProtExt write fProtExt;
    property MaxZeilen: Integer read fMaxZeilen write fMaxZeilen;
    property Dateiname: string read fDateiname write fDateiname;
    property UniqueFileTyp: TUniqueFileTyp read fUniqueFileTyp write fUniqueFileTyp;
  end;


implementation

uses
  IOUtils, DateUtils;

{
**************************************************************************************************************************************************************************************************************************************************** TProtokoll ****************************************************************************************************************************************************************************************************************************************************
}
constructor TProtokoll.Create(const aOrdner, aDateiname, aProtExt: string; aTageZurueck, aMaxZeilen: Integer; aUniqueFileTyp: TUniqueFileTyp);
begin
  inherited Create();
  fProtokoll := TStringList.Create();
  fTageZurueck := aTageZurueck;
  fOrdner := aOrdner;
  fProtExt := aProtExt;
  fMaxZeilen := aMaxZeilen;
  fDateiname := aDateiname;
  fUniqueFileTyp := aUniqueFileTyp;
end;

destructor TProtokoll.Destroy;
begin
  FreeAndNil(fProtokoll);
  inherited Destroy;
end;

procedure TProtokoll.CheckProtokollOrdner;
var
  mSuchRec: TSearchRec;
  mDateiListe : TDateiListe;
  mDatei : TDatei;
  mDateiHandle : THandle;
  mVergleichsZeitpunkt : TDateTime;
  i : integer;
begin
  if (TageZurueck >= 0)
  then exit;

  mDateiListe := TDateiListe.Create;
  try
    mDateiHandle := FindFirst(Ordner + '*' + ProtExt, faAnyFile, mSuchRec);
    while (mDateiHandle = 0)
    do begin
      mDatei := TDatei.Create;
      mDatei.SearchRec := mSuchRec;
      mDateiListe.Add(mDatei);
      mDateiHandle  := FindNext(mSuchRec);
    end;

    mDateiListe.Sort(TDateiListe.TSortByTimeStamp.Create);
    mVergleichsZeitpunkt := IncDay(Now, TageZurueck);
    for I := 0 to mDateiListe.Count-1
    do begin
      // Die Liste ist nach Erstell-Zeitpunkt aufsteigend sortiert.
      // Wenn der Erstell-Zeitpunkt der aktuellen Datei groesser als der "mVergleichsZeitpunkt" ist,
      // werden keine weiteren Dateien gelöscht und die Routine wird verlassen.
      if(mDateiListe[i].SearchTimestamp > mVergleichsZeitpunkt)
      then break;

      SysUtils.DeleteFile(Ordner + mDateiListe[i].SearchRec.Name)
    end; //for
  finally
    FreeAndNil(mDateiListe);
  end;
end;

procedure TProtokoll.SaveProtokoll;
var
  mFinalerDateiname : string;
begin
  ForceDirectories(Ordner);
  mFinalerDateiname := TDatei.StaticUniqueFileName(Ordner,Dateiname,ProtExt,UniqueFileTyp);
  try
    TFile.AppendAllText(mFinalerDateiname,Protokoll.Text);
    Protokoll.Clear;
  except
    // Es gab Probleme dem Schreiben in die Protkoll-Datei.
    // Evtl. hat sie jemand geöffnet.
    // Die Daten in fProtokoll werden gelöscht, wenn mehr als 10000 Zeilen darin sind.   //
    if Protokoll.Count > MaxZeilen
    then Protokoll.Clear;
  end;
end;



end.
