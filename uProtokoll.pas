unit uProtokoll;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uDatei, uEmail;

type
  TProtokollEintrag = (preKeinDatum, preStartDatum, preEndDatum, preKomplett);

  TProtokoll = class(TObject)
  private
    fOrdner: string;
    fFehlerListe: TStringlist;
    fProtokoll: TStringlist;
    fTageZurueck: Integer;
    fProtExt: string;
    fMaxZeilen: Integer;
    fDateiname: string;
    fUniqueFileTyp: TUniqueFileTyp;
    fFooterSuffix: string;
    fHeaderSuffix: string;
    fEmailTyp: TEmail.TEmailTyp;
    fFehlerListeFooterLines: Integer;
    fProtokollFooterLines: Integer;
    fFehlerListeHeaderLines: Integer;
    fProtokollHeaderLines: Integer;
    function GetProtDateTimeStr: string;
    function GetProtHeader: string;
    function GetProtFooter: string;
    procedure AddEintraegePrim(aListe: TStringList; aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddEintragPrim(aListe: TStringList; const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
    function CheckAdd(aListe: TStringList; aAuchWennLeer: Boolean): Boolean;
    procedure AddFooter(aListe: TStringList; aAuchWennLeer: Boolean = false);
    procedure AddHeader(aListe: TStringList; aAuchWennLeer: Boolean = false);
  public
    constructor Create(const aOrdner, aDateiname, aProtExt: string; aTageZurueck, aMaxZeilen: Integer; aUniqueFileTyp: TUniqueFileTyp; const aHeaderSuffix, aFooterSuffix: string; aEmailTyp: TEmail.TEmailTyp); overload;
    destructor Destroy; override;
    procedure CheckProtokollOrdner;
    procedure SaveProtokoll;
    procedure AddFehlerEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddFehlerEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddProtokollEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddProtokollEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure SendeFehler(const aBetreff: string);
    procedure AddFooterFehlerListe(aAuchWennLeer: Boolean = true);
    procedure AddFooterProtokoll(aAuchWennLeer: Boolean = true);
    procedure AddHeaderFehlerListe(aAuchWennLeer: Boolean = true);
    procedure AddHeaderProtokoll(aAuchWennLeer: Boolean = true);
    procedure InsertHeader(aListe: TStringList; aIndex: Integer; aAuchWennLeer: Boolean = false);
    property Ordner: string read fOrdner write fOrdner;
    property FehlerListe: TStringlist read fFehlerListe write fFehlerListe;
    property Protokoll: TStringlist read fProtokoll write fProtokoll;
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
  fProtokollHeaderLines := 0;
  fProtokollFooterLines := 0;
  fFehlerListeHeaderLines := 0;
  fFehlerListeFooterLines := 0;
end;

destructor TProtokoll.Destroy;
begin
  FreeAndNil(fFehlerListe);
  FreeAndNil(fProtokoll);
  inherited Destroy;
end;

procedure TProtokoll.AddEintraegePrim(aListe: TStringList; aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  if(aEintragFormat in [preStartDatum, preKomplett])
  then aListe.Add(ProtHeader);

  aListe.AddStrings(aEintraege);

  if(aEintragFormat in [preEndDatum, preKomplett])
  then begin
    aListe.Add(ProtFooter);
    // Leerzeile
    aListe.Add('');
  end;//if
end;

procedure TProtokoll.AddEintragPrim(aListe: TStringList; const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  if(aEintragFormat in [preStartDatum, preKomplett])
  then AddHeader(aListe);

  aListe.Add(aText);

  if(aEintragFormat in [preEndDatum, preKomplett])
  then AddFooter(aListe);
end;

procedure TProtokoll.AddFehlerEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  AddEintraegePrim(FehlerListe,aEintraege,aEintragFormat);
end;

procedure TProtokoll.AddFehlerEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  AddEintragPrim(Protokoll,aText,aEintragFormat);
  AddEintragPrim(FehlerListe,aText,aEintragFormat);
end;

procedure TProtokoll.AddFooter(aListe: TStringList; aAuchWennLeer: Boolean = false);
begin
  if not CheckAdd(aListe, aAuchWennLeer)
  then exit;

  aListe.Add(ProtFooter);
  // Leerzeile
  aListe.Add('');
end;

procedure TProtokoll.AddFooterFehlerListe(aAuchWennLeer: Boolean = true);
var
  mOrgAnzahl: integer;
begin
  mOrgAnzahl := FehlerListe.Count;
  AddFooter(FehlerListe, aAuchWennLeer);

  Inc(fFehlerListeFooterLines,FehlerListe.Count - mOrgAnzahl);
end;

procedure TProtokoll.AddFooterProtokoll(aAuchWennLeer: Boolean = true);
var
  mOrgAnzahl: integer;
begin
  mOrgAnzahl := Protokoll.Count;
  AddFooter(Protokoll, aAuchWennLeer);

  Inc(fProtokollFooterLines,Protokoll.Count - mOrgAnzahl);
end;

procedure TProtokoll.AddHeader(aListe: TStringList; aAuchWennLeer: Boolean = false);
begin
  if not CheckAdd(aListe, aAuchWennLeer)
  then exit;

  aListe.Add(ProtHeader);
end;

procedure TProtokoll.AddHeaderFehlerListe(aAuchWennLeer: Boolean = true);
var
  mOrgAnzahl: integer;
begin
  mOrgAnzahl := FehlerListe.Count;
  AddHeader(FehlerListe, aAuchWennLeer);

  Inc(fFehlerListeHeaderLines,FehlerListe.Count - mOrgAnzahl);
end;

procedure TProtokoll.AddHeaderProtokoll(aAuchWennLeer: Boolean = true);
var
  mOrgAnzahl: integer;
begin
  mOrgAnzahl := Protokoll.Count;
  AddHeader(Protokoll, aAuchWennLeer);

  Inc(fProtokollHeaderLines,Protokoll.Count - mOrgAnzahl);
end;

procedure TProtokoll.AddProtokollEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  AddEintraegePrim(Protokoll,aEintraege,aEintragFormat);
end;

procedure TProtokoll.AddProtokollEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  AddEintragPrim(Protokoll,aText,aEintragFormat);
end;

function TProtokoll.CheckAdd(aListe: TStringList; aAuchWennLeer: Boolean): Boolean;
begin
  result := ((aAuchWennLeer = true) or (aListe.Count > 0));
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

procedure TProtokoll.InsertHeader(aListe: TStringList; aIndex: Integer; aAuchWennLeer: Boolean = false);
begin
  if not CheckAdd(aListe, aAuchWennLeer)
  then exit;

  aListe.Insert(aIndex,ProtHeader);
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
  if(FehlerListe.Count - fFehlerListeHeaderLines - fFehlerListeFooterLines <= 0)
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
