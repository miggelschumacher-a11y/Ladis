unit uProtokoll;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uDatei, uEmail;

type
  TProtokoll = class(TObject)
  private
    fOrdner: string;
    fFehlerListe: TStringList;
    fProtokoll: TStringList;
    fTageZurueck: Integer;
    fProtExt: string;
    fMaxZeilen: Integer;
    fDateiname: string;
    fUniqueFileTyp: TUniqueFileTyp;
    fFooterSuffix: string;
    fHeaderSuffix: string;
    fEmailTyp: TEmail.TEmailTyp;
    function GetProtDateTimeStr: string;
    function GetProtHeader: string;
    function GetProtFooter: string;
    procedure AddEintraegePrim(aListe: TStringList; aEintraege: TStrings);
    procedure AddEintragPrim(aListe: TStringList; const aText: string);
  public
    constructor Create(const aOrdner, aDateiname, aProtExt: string; aTageZurueck, aMaxZeilen: Integer; aUniqueFileTyp: TUniqueFileTyp; const aHeaderSuffix, aFooterSuffix: string; aEmailTyp: TEmail.TEmailTyp); overload;
    destructor Destroy; override;
    procedure CheckProtokollOrdner;
    procedure SaveProtokoll;
    procedure AddEintraege(aEintraege: TStrings; aFehler: Boolean = false);
    procedure AddEintrag(const aText: string; aFehler: Boolean = false);
    procedure AddFehlerEintraege(aEintraege: TStrings);
    procedure AddFehlerlEintrag(const aText: string; aFehler: Boolean = false);
    procedure AddProtokollEintraege(aEintraege: TStrings);
    procedure AddProtokollEintrag(const aText: string; aFehler: Boolean = false);
    procedure SendeFehler(const aBetreff: string);
    property Ordner: string read fOrdner write fOrdner;
    property FehlerListe: TStringList read fFehlerListe write fFehlerListe;
    property Protokoll: TStringList read fProtokoll write fProtokoll;
    property TageZurueck: Integer read fTageZurueck write fTageZurueck;
    property ProtExt: string read fProtExt write fProtExt;
    property MaxZeilen: Integer read fMaxZeilen write fMaxZeilen;
    property Dateiname: string read fDateiname write fDateiname;
    property UniqueFileTyp: TUniqueFileTyp read fUniqueFileTyp write fUniqueFileTyp;
    property HeaderSuffix: string read fHeaderSuffix write fHeaderSuffix;
    property ProtHeader: string read GetProtHeader;
    property ProtFooter: string read GetProtFooter;
    property EmailTyp: TEmail.TEmailTyp read fEmailTyp write fEmailTyp;
    property FooterSuffix: string read fFooterSuffix write fFooterSuffix;
  end;


implementation

uses
  IOUtils, DateUtils, JclStrings, Sonstig;

{
**************************************************************************************************************************************************************************************************************************************************** TProtokoll ****************************************************************************************************************************************************************************************************************************************************
}
constructor TProtokoll.Create(const aOrdner, aDateiname, aProtExt: string; aTageZurueck, aMaxZeilen: Integer; aUniqueFileTyp: TUniqueFileTyp; const aHeaderSuffix, aFooterSuffix: string; aEmailTyp: TEmail.TEmailTyp);
begin
  inherited Create();
  fProtokoll := TStringList.Create();
  fTageZurueck := Abs(aTageZurueck);
  fOrdner := aOrdner;
  fProtExt := aProtExt;
  fMaxZeilen := aMaxZeilen;
  fDateiname := aDateiname;
  fUniqueFileTyp := aUniqueFileTyp;
  fHeaderSuffix := aHeaderSuffix;
  fFooterSuffix := aFooterSuffix;
  fFehlerListe := TStringList.Create();
  fEmailTyp := aEmailTyp;
end;

destructor TProtokoll.Destroy;
begin
  FreeAndNil(fFehlerListe);
  FreeAndNil(fProtokoll);
  inherited Destroy;
end;

procedure TProtokoll.AddEintraege(aEintraege: TStrings; aFehler: Boolean = false);
begin
  AddProtokollEintraege(aEintraege);

  if(aFehler)
  then AddFehlerEintraege(aEintraege);
end;

procedure TProtokoll.AddEintraegePrim(aListe: TStringList; aEintraege: TStrings);
begin
  aListe.Add(ProtHeader);
  aListe.AddStrings(aEintraege);
  aListe.Add(ProtFooter);
  // Leerzeile
  aListe.Add('');
end;

procedure TProtokoll.AddEintrag(const aText: string; aFehler: Boolean = false);
begin
  AddEintragPrim(Protokoll, aText);

  if(aFehler)
  then AddEintragPrim(FehlerListe,aText);
end;

procedure TProtokoll.AddEintragPrim(aListe: TStringList; const aText: string);
begin
  aListe.Add(ProtHeader);
  aListe.Add(aText);
  aListe.Add(ProtFooter);
  // Leerzeile
  aListe.Add('');
end;

procedure TProtokoll.AddFehlerEintraege(aEintraege: TStrings);
begin
  AddEintraegePrim(FehlerListe,aEintraege);
end;

procedure TProtokoll.AddFehlerlEintrag(const aText: string; aFehler: Boolean = false);
begin
  Protokoll.Add(ProtHeader);
  Protokoll.Add(aText);
  Protokoll.Add(ProtFooter);
  // Leerzeile
  Protokoll.Add('');

  if(aFehler)
  then begin
    FehlerListe.Add(ProtHeader);
    FehlerListe.Add(aText);
    FehlerListe.Add(ProtFooter);
    // Leerzeile
    FehlerListe.Add('');
  end;
end;

procedure TProtokoll.AddProtokollEintraege(aEintraege: TStrings);
begin
  AddEintraegePrim(Protokoll,aEintraege);
end;

procedure TProtokoll.AddProtokollEintrag(const aText: string; aFehler: Boolean = false);
begin
  Protokoll.Add(ProtHeader);
  Protokoll.Add(aText);
  Protokoll.Add(ProtFooter);
  // Leerzeile
  Protokoll.Add('');

  if(aFehler)
  then begin
    FehlerListe.Add(ProtHeader);
    FehlerListe.Add(aText);
    FehlerListe.Add(ProtFooter);
    // Leerzeile
    FehlerListe.Add('');
  end;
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
  if (TageZurueck <= 0)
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
    mVergleichsZeitpunkt := IncDay(Now, -TageZurueck);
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

function TProtokoll.GetProtDateTimeStr: string;
begin
  result := FormatDateTime('dd.mm.yyyy hh:nn:ss', now);
end;

function TProtokoll.GetProtFooter: string;
begin
  result := GetProtDateTimeStr + fFooterSuffix;
end;

function TProtokoll.GetProtHeader: string;
begin
  result := GetProtDateTimeStr + fHeaderSuffix;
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

procedure TProtokoll.SendeFehler(const aBetreff: string);
var
  i : integer;
  mPara,mAdressen: TStringlist;
begin
  if(FehlerListe.Count <= 0)
  then exit;

  mPara := TStringlist.Create;
  mAdressen := TStringlist.Create;
  try
    try
      mPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[EmailTyp];
      if TEmail.LadeEmailAdressen(mPara, mAdressen)
      then begin
        mPara.Values['From'] := 'Ladis@intertek.com';
        mPara.Values['subject'] := aBetreff;

        for I := 0 to mAdressen.Count-1
        do mPara.Values['to'+ StrPadLeft(IntToStr(i+1),2,'0')] := mAdressen[i];

        for I := 0 to FehlerListe.Count-1
        do mPara.Values['Body'] := mPara.Values['Body'] + FehlerListe[i] + '<br>';

        mPara.Values['Body'] := mPara.Values['Body'] + '<br><br>';
        TEmail.StaticSendeEmailSMTP(mPara);
      end;
    except
      on E: Exception
      do trace(aBetreff +' ---> ' + E.Message);
    end;
  finally
    mPara.Free;
    mAdressen.Free;
  end;
end;



end.
