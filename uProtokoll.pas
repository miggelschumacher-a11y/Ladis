unit uProtokoll;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uDatei,
  uEmail, uProtokollSharedTypes;

type
  TProtokoll = class(TInterfacedObject, IProtokoll)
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
    fFehlerListeFooterNettoLines: Integer;
    fProtokollNettoLines: Integer;
    fProtokollFooterLines: Integer;
    fFehlerListeHeaderLines: Integer;
    fProtokollHeaderLines: Integer;
    fEmailBetreff: string;
    fShowSMTP_Error: Boolean;
    function GetProtDateTimeStr: string;
    function GetProtHeader: string;
    function GetProtFooter: string;
    procedure AddEintraegePrim(aListe: TStringList; aEintraege: TStrings; var aCountHeaderLines, aCountFooterLines: Integer; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddEintragPrim(aListe: TStringList; const aText: string; var aCountHeaderLines, aCountFooterLines: Integer; aEintragFormat: TProtokollEintrag = preKeinDatum);
    function CheckAdd(aListe: TStringList; aAuchWennLeer: Boolean): Boolean;
    procedure AddFooter(aListe: TStringList; var aCountFooterLines: Integer; aAuchWennLeer: Boolean = false);
    procedure AddHeader(aListe: TStringList; var aCountHeaderLines: Integer; aAuchWennLeer: Boolean = false);
    procedure BereinigeListe(aListe: TStrings);
    function GetOrdner: string;
  public
    constructor Create(const aOrdner, aDateiname, aProtExt: string; aTageZurueck, aMaxZeilen: Integer; aUniqueFileTyp: TUniqueFileTyp; const aHeaderSuffix, aFooterSuffix: string; aEmailTyp: TEmail.TEmailTyp; const aEmailBetreff: string); overload;
    destructor Destroy; override;
    procedure CheckProtokollOrdner;
    procedure SaveProtokoll;
    procedure AddFehlerEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddFehlerEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddProtokollEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure AddProtokollEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
    procedure SendeFehler;
    procedure AddFooterFehlerListe(aAuchWennLeer: Boolean = true);
    procedure AddFooterProtokoll(aAuchWennLeer: Boolean = true);
    procedure AddHeaderFehlerListe(aAuchWennLeer: Boolean = true);
    procedure AddHeaderProtokoll(aAuchWennLeer: Boolean = true);
    procedure InsertHeader(aListe: TStringList; aIndex: Integer; aAuchWennLeer: Boolean = false);
    procedure ProtokollEnde;
    procedure ProtokollStart;
    function GetFehlerListe: TStringlist; stdcall;
    function GetShowSMTP_Error: Boolean; stdcall;
    procedure SetShowSMTP_Error(aValue: Boolean); stdcall;
    property Ordner: string read GetOrdner write fOrdner;
    property FehlerListe: TStringlist read GetFehlerListe;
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
    property EmailBetreff: string read fEmailBetreff write fEmailBetreff;
    property ShowSMTP_Error: Boolean read GetShowSMTP_Error write SetShowSMTP_Error;
  end;


implementation

uses
  IOUtils, DateUtils, JclStrings;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TProtokoll **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TProtokoll.Create(const aOrdner, aDateiname, aProtExt: string; aTageZurueck, aMaxZeilen: Integer; aUniqueFileTyp: TUniqueFileTyp; const aHeaderSuffix, aFooterSuffix: string; aEmailTyp: TEmail.TEmailTyp; const aEmailBetreff: string);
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
  fEmailBetreff := aEmailBetreff;
  fFehlerListeFooterNettoLines := 0;
  fProtokollNettoLines := 0;
end;

destructor TProtokoll.Destroy;
begin
  FreeAndNil(fFehlerListe);
  FreeAndNil(fProtokoll);
  inherited Destroy;
end;

procedure TProtokoll.AddEintraegePrim(aListe: TStringList; aEintraege: TStrings; var aCountHeaderLines, aCountFooterLines: Integer; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  if(aEintragFormat in [preEndDatum, preKomplett])
  then AddHeader(aListe,
                 aCountHeaderLines,
                 true // AuchWennLeer
                 );

  aListe.AddStrings(aEintraege);

  if(aEintragFormat in [preEndDatum, preKomplett])
  then AddFooter(aListe,
                 aCountFooterlines,
                 true // AuchWennLeer
                 );

  BereinigeListe(aListe);
end;

procedure TProtokoll.AddEintragPrim(aListe: TStringList; const aText: string; var aCountHeaderLines, aCountFooterLines: Integer; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  if(aEintragFormat in [preEndDatum, preKomplett])
  then AddHeader(aListe,
                 aCountHeaderLines,
                 true // AuchWennLeer
                 );

  aListe.Add(aText);

  if(aEintragFormat in [preEndDatum, preKomplett])
  then AddFooter(aListe,
                 aCountFooterlines,
                 true // AuchWennLeer
                 );

  BereinigeListe(aListe);
end;

procedure TProtokoll.AddFehlerEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  AddEintraegePrim(FehlerListe,
                   aEintraege,
                   fFehlerListeHeaderLines,
                   fFehlerListeFooterLines,
                   aEintragFormat
                   );

  Inc(fFehlerListeFooterNettoLines,aEintraege.Count);

  AddProtokollEintraege(aEintraege,
                        aEintragFormat);
end;

procedure TProtokoll.AddFehlerEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  AddEintragPrim(FehlerListe,
                 aText,
                 fFehlerListeHeaderLines,
                 fFehlerListeFooterLines,
                 aEintragFormat);
  Inc(fFehlerListeFooterNettoLines);

  AddProtokollEintrag(aText,
                      aEintragFormat);
end;

procedure TProtokoll.AddFooter(aListe: TStringList; var aCountFooterLines: Integer; aAuchWennLeer: Boolean = false);
begin
  if not CheckAdd(aListe, aAuchWennLeer)
  then exit;

  aListe.Add(ProtFooter);
  // Leerzeile
  aListe.Add('');
  Inc(aCountFooterLines,2);
end;

procedure TProtokoll.AddFooterFehlerListe(aAuchWennLeer: Boolean = true);
begin
  AddFooter(FehlerListe,
            fFehlerListeFooterLines,
            aAuchWennLeer);
end;

procedure TProtokoll.AddFooterProtokoll(aAuchWennLeer: Boolean = true);
begin
  AddFooter(Protokoll,
            fProtokollFooterLines,
            aAuchWennLeer);
end;

procedure TProtokoll.AddHeader(aListe: TStringList; var aCountHeaderLines: Integer; aAuchWennLeer: Boolean = false);
begin
  if not CheckAdd(aListe, aAuchWennLeer)
  then exit;

  aListe.Add(ProtHeader);
  Inc(aCountHeaderLines);
end;

procedure TProtokoll.AddHeaderFehlerListe(aAuchWennLeer: Boolean = true);
begin
  AddHeader(FehlerListe,
            fFehlerListeHeaderLines,
            aAuchWennLeer);
end;

procedure TProtokoll.AddHeaderProtokoll(aAuchWennLeer: Boolean = true);
begin
  AddHeader(Protokoll,
            fProtokollHeaderLines,
            aAuchWennLeer);
end;

procedure TProtokoll.AddProtokollEintraege(aEintraege: TStrings; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  AddEintraegePrim(Protokoll,
                   aEintraege,
                   fProtokollHeaderLines,
                   fProtokollFooterLines,
                   aEintragFormat);

  Inc(fProtokollNettoLines,aEintraege.Count);
end;

procedure TProtokoll.AddProtokollEintrag(const aText: string; aEintragFormat: TProtokollEintrag = preKeinDatum);
begin
  AddEintragPrim(Protokoll,
                 aText,
                 fProtokollHeaderLines,
                 fProtokollFooterLines,
                 aEintragFormat);

  Inc(fProtokollNettoLines);
end;

procedure TProtokoll.BereinigeListe(aListe: TStrings);
var
  i: integer;
begin
  repeat
    i := aListe.IndexOf('Microsoft OLE DB Provider for SQL Server');
    if(i >= 0)
    then aListe.Delete(i);
  until (i < 0);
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
    if(mDateiHandle = 0)then
    begin
      try
        while (mDateiHandle = 0)
        do begin
          mDatei := TDatei.Create;
          mDatei.SearchRec := mSuchRec;
          mDateiListe.Add(mDatei);
          mDateiHandle  := FindNext(mSuchRec);
        end;
      finally
        SysUtils.FindClose(mSuchRec);   // qualifiziert wegen Windows.FindClose
      end;
    end;//if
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

function TProtokoll.GetFehlerListe: TStringlist;
begin
  result := fFehlerListe;
end;

function TProtokoll.GetOrdner: string;
begin
  Result := IncludeTrailingPathDelimiter(fOrdner);
end;

function TProtokoll.GetProtDateTimeStr: string;
begin
  result := FormatDateTime('dd.mm.yyyy hh:nn:ss', now);
end;

function TProtokoll.GetProtFooter: string;
var
  s: string;
begin
  s := Trim(fFooterSuffix);
  if(s <> '')
  then result := GetProtDateTimeStr + ' ' + s
  else result := GetProtDateTimeStr;
end;

function TProtokoll.GetProtHeader: string;
var
  s: string;
begin
  s := Trim(fHeaderSuffix);
  if(s <> '')
  then result := GetProtDateTimeStr + ' ' + s
  else result := GetProtDateTimeStr;
end;

function TProtokoll.GetShowSMTP_Error: Boolean;
begin
  result := fShowSMTP_Error;
end;

procedure TProtokoll.InsertHeader(aListe: TStringList; aIndex: Integer; aAuchWennLeer: Boolean = false);
begin
  if not CheckAdd(aListe, aAuchWennLeer)
  then exit;

  aListe.Insert(aIndex,ProtHeader);
end;

procedure TProtokoll.ProtokollEnde;
begin
  if(fProtokollNettoLines > 0)
  then begin
    // Kein Footer bei leerer Liste
    AddFooterProtokoll(false);
    // Kein Footer bei leerer Liste
    AddFooterFehlerListe(false);
    SaveProtokoll;
  end;
  CheckProtokollOrdner;
  SendeFehler();
end;

procedure TProtokoll.ProtokollStart;
begin
  fProtokollFooterLines := 0;
  fProtokollHeaderLines := 0;
  fProtokollNettoLines := 0;
  fFehlerListeFooterLines := 0;
  fFehlerListeHeaderLines := 0;
  fFehlerListeFooterNettoLines := 0;
  Protokoll.Clear;
  AddHeaderProtokoll();
  FehlerListe.Clear;
  AddHeaderFehlerListe();
end;

procedure TProtokoll.SaveProtokoll;
var
  mFinalerDateiname : string;
begin
  if(fProtokollNettoLines <= 0)
  then exit;

  ForceDirectories(Ordner);
  mFinalerDateiname := TDatei.StaticUniqueFileName(Ordner,Dateiname,ProtExt,UniqueFileTyp);
  try
    TFile.AppendAllText(mFinalerDateiname,Protokoll.Text);
    Protokoll.Clear;
  except
    // Es gab Probleme beim Schreiben in die Protkoll-Datei.
    // Evtl. hat sie jemand geöffnet.
    // Die Daten in fProtokoll werden gelöscht, wenn mehr als 10000 Zeilen darin sind.   //
    if Protokoll.Count > MaxZeilen
    then Protokoll.Clear;
  end;
end;

procedure TProtokoll.SendeFehler;
var
  i : integer;
  mPara,mAdressen: TStringlist;
begin
  if(fFehlerListeFooterNettoLines <= 0)
  then exit;

  mPara := TStringlist.Create;
  mAdressen := TStringlist.Create;
  try
//    try
      mPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[EmailTyp];
      if TEmail.LadeEmailAdressen(mPara, mAdressen)
      then begin
        mPara.Values['From'] := 'Ladis@intertek.com';
        mPara.Values['subject'] := EmailBetreff;

        for I := 0 to mAdressen.Count-1
        do mPara.Values['to'+ StrPadLeft(IntToStr(i+1),2,'0')] := mAdressen[i];

        for I := 0 to FehlerListe.Count-1
        do mPara.Values['Body'] := mPara.Values['Body'] + FehlerListe[i] + '<br>';

        mPara.Values['Body'] := mPara.Values['Body'] + '<br><br>';
        TEmail.StaticSendeEmailSMTP(mPara, ShowSMTP_Error);
      end;
//    except
//      on E: Exception
//      do trace(EmailBetreff +' ---> ' + E.Message);
//    end;
  finally
    mPara.Free;
    mAdressen.Free;
  end;
end;

procedure TProtokoll.SetShowSMTP_Error(aValue: Boolean);
begin
  fShowSMTP_Error := aValue;
end;




end.
