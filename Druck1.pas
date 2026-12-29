{ Druck1.pas  : ISEB E. Suhling, Birkenweg 10a, 27721 Ritterhude, 04292/819155
                Beginn : 15.08.1999
                Stand  : 25.03.2000
                Neues Druckersystem mit den Units
                  - Druck1        Schnittstelle für Programme, merken im Stream
                  - DruckDia      Dialog-Abfrage und Aufruf DruPage oder Preview
                  - DruPage       eigentlicher Druck auf Drucker
                  - Preview       für Vorschau auf Bildschirm
                druckt ohne Abstürze, ganz variabel und schnell ! }

//Historie:
//MD 13.09.2012  Neuer Platzhalter bei PrintXYR
//XF 16.06.2014  Neuer procedure: PreviewModal

unit Druck1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Buttons, Typen, uPDF, uPoaPara, uDocuwareTyp, uWirkstoffProbenAnalyse,
  uProbenAnalysePDF, uProbenAnalyse;

type
  TDru = class(TObject)
    procedure Reset(WFixDruckerNr:integer);
    procedure StartPage(Seitenformat:byte; OffsetX,OffsetY:integer);
    procedure WriteStr(st:astring);
    procedure PrintXY(x,y : integer; st : astring);
    procedure PrintXYreal(Xr,Yr : real; st : astring);
    procedure PrintXYR(x,y : integer; st : astring);
    procedure BildXY(Xr,Yr : real; var Bitmap : Graphics.TBitmap; StretchFaktor:real);
    procedure BildXYalternativ(Xr,Yr : real; var Bitmap : Graphics.TBitmap; StretchFaktor:real);
    procedure DrawXY(x1,y1,x2,y2,Dick,Farbe,Art : integer);
    procedure RahmenXY(x1,y1,x2,y2,Dick,Farbe,Art : integer);
    procedure RechteckXY(x1,y1,x2,y2,Farbe : integer);
    procedure Underline(VonX,BisX,y,Dick,Farbe,Art : integer);
    procedure SetSchrift(Groesse,Farbe,Background:integer; st:astring);
    procedure SetFarbe(Farbe:integer);
    procedure SetHintergrundfarbe(Farbe:integer);
    procedure SetGroesse(Size:integer);
    procedure SetStyle(Bold,Underline,Italic : integer);
    procedure GotoPixXY(x,y : integer);
    procedure PrintNewPage;
    procedure PrintNewline;
    procedure PrintStand(st:astring);
    procedure PrintRahmen(abY:integer);
    procedure PrintWord(st:astring);
    procedure PrintLine(st:astring);
    procedure PrintTab(x:integer);
    procedure Preview;
    procedure PreviewModal;                                                     //XF 16.06.2014
    procedure PrintEx(aSofortDruck : Boolean);                                  //MS 24.01.2018
    procedure Print;
    procedure NoPrint;
  private
    { Private-Deklarationen }
      fBrukerListPDF : TDatenProbenAnalysePDF_List;
      fWirkstoffListPDF : TDatenProbenAnalysePDF_List;
      fMemoryStream : TMemoryStream;
      fStream : TFileStream;
      AktPageBegin : integer;
      AktSeitenFormat : integer;
      FileName : string;
      fArchivierungsDoppel : boolean;
      fAnalyseNr : Integer;
      fPI: string;
      fPB_Nr: string;
      fKundeNr: integer;
      fKundenIndex: integer;
      fDocuwareTyp : TDocuwareTyp;
      fTitelAnalyse: string;
      fEinzelDruckPB: Boolean;
      fProbenAnalysenListe: TProbenAnalysenListe;
      fMsgWin: THandle;
    fAfterPrintProc: TProc;
  public
    { Public-Deklarationen }
    PrintPageNr : integer;
    PrintNr : integer;
    MaxPageLines : integer;
    Titel : astring;
    TitelZusatz : astring;
    TitelSpracheKuerzel : astring;
    DruckerNummer : integer; // für Zeiger in WFix, falls für Offset nötig
    FilePcnr,FileLfdNr : integer;
    FileVz : string;
    BildZaehler : integer;
    POA_Liste : TPoaList;
    ZielTyp : TZielTyp;
    Sprachen : TStringlist;
    // MS: 14.06.2019
    // True, falls in Probe2.pas der Button "PDF erstellen" geklickt wurde
    PDF_Erstellen: Boolean;
    constructor create(); reintroduce;
    destructor destroy; override;
    procedure PrintZusatzData(const aFilename: string);
    procedure AddPoaListe(aPoaListe : TStringlist);
    function AktuelleSeitenAnzahl:Integer;
    function ErstelleTitel:string;
    procedure SetPollenRef(aPollenRef, aUlfd: integer);
    property ArchivierungsDoppel : boolean read fArchivierungsDoppel write fArchivierungsDoppel;
    property AnalyseNr: integer read fAnalyseNr write fAnalyseNr;
    property PI: string read fPI write fPI;
    property PB_Nr: string read fPB_Nr write fPB_Nr;
    property KundeNr : integer read fKundeNr write fKundeNr;
    property KundenIndex : integer read fKundenIndex write fKundenIndex;
    property DocuwareTyp : TDocuwareTyp read fDocuwareTyp write fDocuwareTyp;
    // MS: 11.02.2021
    // Wirkstoff-Liste
    property WirkstoffListPDF : TDatenProbenAnalysePDF_List read fWirkstoffListPDF write fWirkstoffListPDF;
    // MS: 19.11.2021
    // Bruker-Liste
    property BrukerListPDF : TDatenProbenAnalysePDF_List read fBrukerListPDF write fBrukerListPDF;
    // MS: 26.09.2023
    // Bruker-Liste
    property EinzelDruckPB: Boolean read fEinzelDruckPB write fEinzelDruckPB;
    //
    property ProbenAnalysenListePtr: TProbenAnalysenListe read fProbenAnalysenListe write fProbenAnalysenListe;
    property MsgWin : THandle read fMsgWin write fMsgWin;
    // Wird weitergereicht an TDruckPage, von der sie letztendlich in der Methode Ausdruck aufgerufen wird.
    property AfterPrintProc: TProc read fAfterPrintProc write fAfterPrintProc;
  end;


implementation

uses Sonstig, Calls, DruckDia, DruPage, Math, uBrukerPDF, TypInfo;

procedure TDru.Reset(WFixDruckerNr:integer);  {##}
var i : integer;
    mFileName : string;
begin
  fArchivierungsDoppel:=(cArchivierung and WFixDruckerNr)>0;  // ab 18.02.06
  WFixDruckerNr:=WFixDruckerNr and $0f;            // Archivierungsbit ausblenden
  DruckerNummer:=WFixDruckerNr;
  if (DruckerNummer<1) or (DruckerNummer>8) then DruckerNummer:=1;
  FilePcnr:=1;
  FileLfdNr:=0;
  FileVz:=NormDirVz+'NETSUB\';
  if FileExists(FileVz+'NETPCVZ.NES')=false then FileVz:='';
  if FileVz='' then FileVz:=ExtractFileDir(ParamStr(0))+'\';
  FilePcnr:=Sonstig.PcNr;
  Sonstig.SetPrinterNr(WFixDruckerNr);      // steht in Sonstig.pas zur Drucker-Auswahl
  fMemoryStream:=TMemoryStream.Create;
  repeat
    FileLfdNr:=FileLfdNr+1;
    mFileName:=FileVz+'PRINT'+Stri(FilePcNr)+'.'+Stri(FileLfdNr);
  until FileExists(mFileName)=false;
  FileName:=ExpandFilename(mFileName);
  fStream:=TFileStream.Create(mFileName,fmCreate or fmShareExclusive);
  fStream.Size:=0;
  fStream.Free;
  fStream:=TFileStream.Create(mFileName,fmOpenReadWrite or fmShareDenyNone);
  fStream.Size:=0;
  Titel:='';
  i:=0;
  fStream.WriteBuffer(i,SizeOf(i));  // Anzahl Seiten im Stream vorhanden
  AktPageBegin:=0;
  PrintNr:=0;
  PrintPageNr:=0;
  MaxPageLines:=72;
  Bildzaehler:=0;
end;                                          {##}

procedure TDru.StartPage(Seitenformat:byte; OffsetX,OffsetY:integer);
var i,x,y : integer;
begin
  i:=0;
  fMemoryStream.Size:=0;  // neu bei Umstellung auf fStream eingebaut
  if fMemoryStream.Size=0
    then
      begin
        fMemoryStream.SetSize($FFFF);
        //Stream.WriteBuffer(i,SizeOf(i));  // neu initialisiert, neuer Beginn
      end;
  x:=OffsetX+1;
  y:=OffsetY+1;  // damit 0 nicht verwendet wird, z.B. bei HP-LJ1200 nicht ok.
  AktPageBegin:=1; //Stream.Position;
  if fMemoryStream.Size-fMemoryStream.Position<$1000 then fMemoryStream.SetSize(fMemoryStream.Size+$4000);
  fMemoryStream.WriteBuffer(i,SizeOf(i));
  fMemoryStream.WriteBuffer(Seitenformat,SizeOf(Seitenformat));
  fMemoryStream.WriteBuffer(x,SizeOf(x));
  fMemoryStream.WriteBuffer(y,SizeOf(y));
  if PrintPageNr=0 then PrintPageNr:=1;
  PrintNr:=1;
  AktSeitenFormat:=Seitenformat;
end;

procedure TDru.WriteStr(st:astring);
var b : byte;
    l : integer;
begin
  l:=Length(st);
  if l=0 then exit;
  //if AktPageBegin=0
  //  then Trace('Drucken eines Strings vor Öffnen einer Seite: '+st);
  b:=$01;
  fMemoryStream.WriteBuffer(b,1);
  fMemoryStream.WriteBuffer(l,SizeOf(l));
  fMemoryStream.WriteBuffer(st[1],l);
end;

procedure TDru.PrintXY(x,y : integer; st : astring);
var b : byte;
begin
  if (x=-1) and (y=-1)
    then
    else
      begin
        if y=-1 then y:=PrintNr;      // aktuelle Zeile eintragen
        if y=-2 then y:=-1;           // aktuelle Position bestehen lassen
        b:=$02;
        fMemoryStream.WriteBuffer(b,1);
        fMemoryStream.WriteBuffer(x,SizeOf(x));
        fMemoryStream.WriteBuffer(y,SizeOf(y));
      end;
  WriteStr(st);
end;


procedure TDru.AddPoaListe(aPoaListe: TStringlist);
var
  I: Integer;
begin
//  for I := 0 to POA_Liste.Count-1 do


end;


function TDru.AktuelleSeitenAnzahl: Integer;
var
  mOrgPos, mAnz : Integer;
begin
  mOrgPos := fStream.Position;
  fStream.Seek(0,0);
  fStream.ReadBuffer(mAnz,SizeOf(mAnz));    // hier wird in Datei geschrieben
  fStream.Seek(mOrgPos,0);     // File steht wieder ganz hinten
  result := mAnz;
end;

function TDru.ErstelleTitel:string;
begin
  result := Titel;
  if Trim(TitelSpracheKuerzel) <> '' then
    result := result + '_' + Trim(TitelSpracheKuerzel);

  if Trim(TitelZusatz) <> '' then
    result := result + ' ' +Trim(TitelZusatz);
end;


procedure TDru.BildXY(Xr,Yr : real; var Bitmap : Graphics.TBitmap; StretchFaktor:real);
var b : byte;
    pt : TPoint;
begin
  pt.x:=Trunc((Xr-1)*1000);
  pt.y:=Trunc((Yr-1)*1000);
  b:=$0b;
  fMemoryStream.WriteBuffer(b,1);
  fMemoryStream.WriteBuffer(pt,SizeOf(pt));
  fMemoryStream.WriteBuffer(StretchFaktor,SizeOf(StretchFaktor));
  Bitmap.SaveToStream(fMemoryStream);
end;

procedure TDru.BildXYalternativ(Xr,Yr : real; var Bitmap : Graphics.TBitmap; StretchFaktor:real);
var b : byte;
    l : integer;
    pt : TPoint;
    ms : TMemorystream;
begin                             
  BildZaehler:=BildZaehler+1;
  Printxy(BildZaehler,70,' ');
  pt.x:=Trunc((Xr-1)*1000);
  pt.y:=Trunc((Yr-1)*1000);
  b:=$0c; // neues Kommando ab 1.6.05 LaDIS-PDF-Versuche
  fMemoryStream.WriteBuffer(b,1);
  fMemoryStream.WriteBuffer(pt,SizeOf(pt));
  fMemoryStream.WriteBuffer(StretchFaktor,SizeOf(StretchFaktor));
  //Bitmap.SaveToStream(Stream);
  ms:=TMemorystream.Create;
  Bitmap.SaveToStream(ms);
  l:=ms.Size;
  fMemoryStream.WriteBuffer(l,4);
  ms.Position:=0;
  fMemoryStream.CopyFrom(ms,l);
  //ms.SaveToStream(Stream);
  //ms.Position:=0;
  //ms.SaveToFile(NormDirVz+'BILD'+Stri(l));  ausgebaut 18.11.07
  ms.Free;
  Printxy(BildZaehler,71,' ');
  //RahmenXY(BildZaehler,70,BildZaehler,71,1,2,0);
end;

constructor TDru.create();
begin
  POA_Liste := TPoaList.Create;
  fWirkstoffListPDF := TDatenProbenAnalysePDF_List.Create;
  fBrukerListPDF := TDatenProbenAnalysePDF_List.Create;
end;

destructor TDru.destroy;
begin
  POA_Liste.Free;
  fWirkstoffListPDF.Free;
  fBrukerListPDF.Free;
  inherited;
end;

procedure TDru.DrawXY(x1,y1,x2,y2,Dick,Farbe,Art : integer);
var b : byte;
    w : word;
    Rect : TRect;
begin
  b:=$03;
  fMemoryStream.WriteBuffer(b,1);
  Rect.Left:=x1;
  Rect.Top:=y1;
  Rect.Right:=x2;
  Rect.Bottom:=y2;
  fMemoryStream.WriteBuffer(Rect,SizeOf(Rect));
  w:=Dick;
  fMemoryStream.WriteBuffer(w,SizeOf(w));
  w:=Farbe;
  fMemoryStream.WriteBuffer(w,SizeOf(w));
  b:=Art;
  fMemoryStream.WriteBuffer(b,1);
end;

procedure TDru.RahmenXY(x1,y1,x2,y2,Dick,Farbe,Art : integer);
var b : byte;
    w : word;
    Rect : TRect;
begin
  b:=$04;
  fMemoryStream.WriteBuffer(b,1);
  Rect.Left:=x1;
  Rect.Top:=y1;
  Rect.Right:=x2;
  Rect.Bottom:=y2;
  fMemoryStream.WriteBuffer(Rect,SizeOf(Rect));
  w:=Dick;
  fMemoryStream.WriteBuffer(w,SizeOf(w));
  w:=Farbe;
  fMemoryStream.WriteBuffer(w,SizeOf(w));
  b:=Art;
  fMemoryStream.WriteBuffer(b,1);
end;

procedure TDru.RechteckXY(x1,y1,x2,y2,Farbe : integer);
var b : byte;
    Rect : TRect;
begin
  b:=$06;
  fMemoryStream.WriteBuffer(b,1);
  Rect.Left:=x1;
  Rect.Top:=y1;
  Rect.Right:=x2;
  Rect.Bottom:=y2;
  fMemoryStream.WriteBuffer(Rect,SizeOf(Rect));
  fMemoryStream.WriteBuffer(Farbe,SizeOf(Farbe));
end;

procedure TDru.Underline(VonX,BisX,y,Dick,Farbe,Art : integer);
var b : byte;
    w : word;
    Rect : TRect;
begin
  b:=$0a;
  fMemoryStream.WriteBuffer(b,1);
  Rect.Left:=vonx;
  Rect.Top:=y;
  Rect.Right:=bisx;
  Rect.Bottom:=y;
  fMemoryStream.WriteBuffer(Rect,SizeOf(Rect));
  w:=Dick;
  fMemoryStream.WriteBuffer(w,SizeOf(w));
  w:=Farbe;
  fMemoryStream.WriteBuffer(w,SizeOf(w));
  b:=Art;
  fMemoryStream.WriteBuffer(b,1);
end;

procedure TDru.SetSchrift(Groesse,Farbe,Background:integer; st:astring);
var b : byte;
    gr,co,ba : smallint;
    l : integer;
begin
  b:=$05;
  fMemoryStream.WriteBuffer(b,1);
  gr:=Groesse;
  co:=Farbe;
  ba:=Background;
  fMemoryStream.WriteBuffer(gr,SizeOf(gr));
  fMemoryStream.WriteBuffer(co,SizeOf(co));
  fMemoryStream.WriteBuffer(ba,SizeOf(ba));
  l:=Length(st);
  fMemoryStream.WriteBuffer(l,SizeOf(l));
  fMemoryStream.WriteBuffer(st[1],l);
end;

procedure TDru.SetFarbe(Farbe:integer);
var b : byte;
begin
  b:=$0d;
  fMemoryStream.WriteBuffer(b,1);
  fMemoryStream.WriteBuffer(Farbe,SizeOf(Farbe));
end;

procedure TDru.SetHintergrundfarbe(Farbe:integer);
var b : byte;
begin
  b:=$0e;
  fMemoryStream.WriteBuffer(b,1);
  fMemoryStream.WriteBuffer(Farbe,SizeOf(Farbe));
end;

procedure TDru.SetGroesse(Size:integer);
var b : byte;
begin
  b:=$0f;
  fMemoryStream.WriteBuffer(b,1);
  fMemoryStream.WriteBuffer(Size,SizeOf(Size));
end;

procedure TDru.SetPollenRef(aPollenRef, aUlfd:integer);
var b : byte;
begin
  b:=$f1;
  fMemoryStream.WriteBuffer(b,1);
  fMemoryStream.WriteBuffer(aPollenRef,SizeOf(aPollenRef));
  fMemoryStream.WriteBuffer(aUlfd,SizeOf(aUlfd));
end;


procedure TDru.PrintXYR(x,y : integer; st : astring);
var b : byte;
    l : integer;
begin
  if y=-1 then y:=PrintNr;      // aktuelle Zeile eintragen
  if y=-2 then y:=-1;           // aktuelle Position bestehen lassen
  if y=-3 then y:=PrintNr + 1;  // eine Zeile weiter                            //MD 13.09.2012

  b:=$08;
  fMemoryStream.WriteBuffer(b,1);
  fMemoryStream.WriteBuffer(x,SizeOf(x));
  fMemoryStream.WriteBuffer(y,SizeOf(y));
  l:=Length(st);
  fMemoryStream.WriteBuffer(l,SizeOf(l));
  fMemoryStream.WriteBuffer(st[1],l);
end;

procedure TDru.GotoPixXY(x,y : integer);
var b : byte;
begin
  if (x=-1) and (y=-1)
    then
    else
      begin
        b:=$07;
        fMemoryStream.WriteBuffer(b,1);
        fMemoryStream.WriteBuffer(x,SizeOf(x));
        fMemoryStream.WriteBuffer(y,SizeOf(y));
      end;
end;

procedure TDru.SetStyle(Bold,Underline,Italic : integer);
var b,Plus,Minus : byte;
begin
  b:=$09;
  fMemoryStream.WriteBuffer(b,1);
  Plus:=0; Minus:=0;
  if Bold>0      then Plus:=Plus+1;
  if Underline>0 then Plus:=Plus+2;
  if Italic>0    then Plus:=Plus+4;
  if Bold<0      then Minus:=Minus+1;
  if Underline<0 then Minus:=Minus+2;
  if Italic<0    then Minus:=Minus+4;
  fMemoryStream.WriteBuffer(Plus,1);
  fMemoryStream.WriteBuffer(Minus,1);
end;

procedure TDru.PrintNewPage;
var b : byte;
    mx,pp : integer;
begin
  if AktPageBegin=0
    then begin fMemoryStream.Free; Reset(0); exit; end;  // Programmierfehler: ohne Start
  b:=$ff;                          // Seitenabschluss
  fMemoryStream.WriteBuffer(b,1);
  pp:=fMemoryStream.Position;   // pp ist die Speichergröße für diese Seite
  fMemoryStream.Size:=pp;       // Größe beschränken

  mx:=pp; //-AktPageBegin;
  fMemoryStream.Position:=0;
  fMemoryStream.WriteBuffer(mx,SizeOf(mx));
  fMemoryStream.Position:=0;
  fStream.CopyFrom(fMemoryStream,mx);

  pp:=fStream.Position;
  fStream.Seek(0,0);
  fStream.ReadBuffer(mx,SizeOf(mx));    // hier wird in Datei geschrieben
  mx:=mx+1;
  fStream.Seek(0,0);
  fStream.WriteBuffer(mx,SizeOf(mx));
  fStream.Seek(pp,0);     // File steht wieder ganz hinten
  fMemoryStream.Size:=0;         // Speicher wieder freigeben
  AktPageBegin:=0;
  PrintPageNr:=PrintPageNr+1;
  PrintNr:=0;
end;

procedure TDru.PrintNewline;
begin
  PrintNr:=PrintNr+1;
  PrintXY(1,-1,'');
end;

procedure TDru.PrintStand(st:astring);
var z,y,jahr,mon,tag,hh,mm,ss,ms : word;
    s1,s2 : string;
begin
  PrintNr:=1;
  SetSchrift(60,0,0,'Arial');
  SetStyle(0,1,0);
  if false
    then
      begin
        SetSchrift(80,0,0,'Courier New');  //test Anregung Günter (wie im DOS)
      end;
  if Length(Ueberschrift)=0 then
  begin
    //PrintXY(1,1,Strip(ConvertDosToWin(LizLizenzName)))
    PrintXY(1,1,'Intertek Food Services, GmbH');                                // XF 26.10.2016
  end
  else begin
    PrintXY(1,1,Ueberschrift);
  end;
  SetStyle(-1,-1,0);
  SetSchrift(40,0,0,'Courier New');
  case AktSeitenformat of
   4,6,7,37,40 : z:=4;
   36 : z:=5;
   else z:=3;
  end;
  PrintXY(1,z,st);
  DecodeDate(Date,jahr,mon,tag);
  s1:=Rights('0'+stri(tag),2)+'.'+
      Rights('0'+stri(mon),2)+'.'+
      Rights('0000'+stri(jahr),4);
  DecodeTime(Time,hh,mm,ss,ms);
  s2:=Rights('0'+stri(hh),2)+':'+
      Rights('0'+stri(mm),2); // +':'+Rights('0'+stri(ss),2);
  case AktSeitenformat of
   3 : y:=120;
   6 : y:=110;
   7 : y:=120;
   33 : y:=114;
   34 : y:=120;
   35,
   39,
   40 : y:=198;
   else y:=80;
  end;
  PrintXYR(y,z,gx('1423:Stand : ')+s1+'  '+s2+gx('1424:  Seite ')+Stri(PrintPageNr));
  if (Length(Ueberschrift)>0) and (Ueberschrift<>Strip(ConvertDosToWin(LizLizenzName)))
    then
      begin
        SetSchrift(30,0,0,'');
        PrintXYR(y,z+1,Strip(ConvertDosToWin(LizLizenzName)));  // Lizenzhinweis
        SetSchrift(40,0,0,'');
      end;
  PrintNr:=z+2;
  PrintXY(1,PrintNr,'');
end;

procedure TDru.PrintRahmen(abY:integer);
begin
  RahmenXY(1,abY,80,MaxPageLines-abY,1,0,0);
  PrintNr:=abY;
  PrintXY(1,abY,'');
end;

procedure TDru.Printword(st:astring);
begin
  WriteStr(st);
end;

procedure TDru.PrintLine(st:astring);
begin
  WriteStr(st); PrintNewLine;
end;

procedure TDru.PrintTab(x:integer);
begin
  PrintXY(x,-1,'');
end;

procedure TDru.PrintXYreal(Xr,Yr : real; st : astring);
begin
  if (Xr=-1) and (Yr=-1)
    then
    else
      begin
        if Yr=-1 then Yr:=PrintNr;      // aktuelle Zeile eintragen
        GotoPixXY(Trunc((Xr-1)*1000),Trunc((Yr-1)*1000));
        // 1000fachen Wert als int angeben, ersetzt real-Übergabe
      end;
  WriteStr(st);
end;

procedure TDru.Preview;
var mx,d : integer;
    DruckDialog : TDruckDialog;
begin
  if AktPageBegin>0 then PrintNewPage;
  FlushFileBuffers(fStream.Handle);  // neu ab 14.06.05, Fehler/kein Druck bei schnellen XP-PCs
  fStream.Position:=0;
  fStream.ReadBuffer(mx,SizeOf(mx));
  if mx>0
    then
      begin
        d:=DruckerNummer;
        if fArchivierungsDoppel then d:=d or cArchivierung;  // für Archivierung ab 18.01.07
        Application.CreateForm(TDruckDialog,DruckDialog);
        Self.WirkstoffListPDF.Copy(DruckDialog.WirkstoffListPDF);
        Self.BrukerListPDF.Copy(DruckDialog.BrukerListPDF);
        DruckDialog.Titel:=Titel;
        DruckDialog.ZielTyp := ZielTyp;
        DruckDialog.Init(d,FileName,self.POA_Liste, Sprachen); // übernimmt den Namen der Datei für eigenen Stream
        DruckDialog.Show;
      end;
  fStream.Free;
  fMemoryStream.Free;
end;

//XF 16.06.2014 Beginn
procedure TDru.PreviewModal;
var mx,d : integer;
    DruckDialog : TDruckDialog;
begin
  if AktPageBegin>0 then PrintNewPage;
  FlushFileBuffers(fStream.Handle);
  fStream.Position:=0;
  fStream.ReadBuffer(mx,SizeOf(mx));
  if mx>0
    then
      begin
        d:=DruckerNummer;
        if fArchivierungsDoppel then d:=d or cArchivierung;  // für Archivierung ab 18.01.07
        Application.CreateForm(TDruckDialog,DruckDialog);
        DruckDialog.Titel:=Titel;
        DruckDialog.Init(d,FileName,self.POA_Liste, Sprachen); // übernimmt den Namen der Datei für eigenen Stream
             //DruOkButtonClick(Sender: TObject);
        DruckDialog.ShowModal;
      end;
  fStream.Free;
  fMemoryStream.Free;
end;
//XF 16.06.2014 Ende

procedure TDru.Print;
var i,j,mx : integer;
    vz : string;
    DruckPage : TDruckPage;
    mBrukerPDF: IProbenAnalysePDF;
    mSprache : TSprache;
begin
  TraceEx('TDru.Print -> Start', gTraceNummern);
  if AktPageBegin>0 then PrintNewPage;
  //fStream.SetSize(Stream.Position);
  i := fMemoryStream.Size;
  FlushFileBuffers(fStream.Handle);  // neu ab 14.06.05, Fehler/kein Druck bei schnellen XP-PCs
  fStream.Position:=0;
  fStream.ReadBuffer(mx,SizeOf(mx));
  if mx=0 then begin NoPrint; exit; end;  // noprint ergänzt 18.01.07
  for i:=1 to ParamCount do
    if Ups(ParamStr(i))='/NOPRINT' then begin NoPrint; exit; end;  //##
  vz:=GetCurrentDir;
  if fArchivierungsDoppel and (Length(Strip(WFix.DruckerAnschluss[3]))>0)
    then  // Archivierungssystem ist angeschlossen
      begin
        Sonstig.SetPrinterNr(3);      // steht in Sonstig.pas zur Drucker-Auswahl
        DruckPage:=TDruckPage.Create;
        try
          DruckPage.POA_Liste.Assign(self.POA_Liste);
          DruckPage.Titel:= ErstelleTitel;
          DruckPage.ZielTyp := ZielTyp;
          DruckPage.Sprachen := self.Sprachen;
          TraceEx(Format('TDru.Print -> Before DruckPage.Ausdruck 1 (%s)',[FileName]), gTraceNummern);
          DruckPage.Ausdruck(FileName,1,mx ,true,1);
          TraceEx(Format('TDru.Print -> After DruckPage.Ausdruck 1 (%s)',[FileName]), gTraceNummern);
        finally
          DruckPage.Free;
        end;
      end;

  Sonstig.SetPrinterNr(DruckerNummer);      // steht in Sonstig.pas zur Drucker-Auswahl

  DruckPage:=TDruckPage.Create;
  try
    // Vorbereiten Pollen-List.
    DruckPage.POA_Liste.Assign(self.POA_Liste);
    // Vorbereiten der Wirkstoff-Listen-Daten, die in das PB-PDF eingebunden werden sollen.
    WirkstoffListPDF.Copy(DruckPage.WirkstoffListPDF, TCopyModeProbenAnalysePDF.cmpapInPbEingebundene);
    DruckPage.NurWirkstoffListPDF := false;
    DruckPage.ZielTyp := ZielTyp;
    DruckPage.Sprachen := self.Sprachen;
    DruckPage.Titel:= ErstelleTitel;
    TraceEx(Format('TDru.Print -> Before DruckPage.Ausdruck 2 (%s)',[FileName]), gTraceNummern);
    DruckPage.Ausdruck(FileName,1,mx,true,1);
    TraceEx(Format('TDru.Print -> After DruckPage.Ausdruck 2 (%s)',[FileName]), gTraceNummern);
  finally
    DruckPage.Free;
  end;

  if (WirkstoffListPDF.Count > 0)
  then begin
    DruckPage:=TDruckPage.Create;
    try
      // Nur Wirkstoff-PDF drucken
      DruckPage.NurWirkstoffListPDF := true;
      // Vorbereiten der Wirkstoff-Listen-Daten, die als eigenes PBF gedruckt werden sollen
      WirkstoffListPDF.Copy(DruckPage.WirkstoffListPDF, TCopyModeProbenAnalysePDF.cmpapSeparatePDF);
      DruckPage.ZielTyp := ZielTyp;
      DruckPage.Sprachen := self.Sprachen;
      DruckPage.Titel:= ErstelleTitel;
      TraceEx(Format('TDru.Print -> Before DruckPage.Ausdruck 3 (%s)',[FileName]), gTraceNummern);
      DruckPage.Ausdruck(FileName,1,mx,true,1);
      TraceEx(Format('TDru.Print -> After DruckPage.Ausdruck 3 (%s)',[FileName]), gTraceNummern);
    finally
      DruckPage.Free;
    end;
  end;

  BrukerListPDF.Clear;

  if GetCurrentDir<>vz
    then SetCurrentDir(vz);      // zurückschalten auf ehemaliges Verzeichnis, auch LW
  fStream.Size:=0;
  fStream.Free;
  DeleteFile(FileName);
  fMemoryStream.Free;
  TraceEx('TDru.Print -> End', gTraceNummern);
end;

procedure TDru.PrintZusatzData(const aFilename: string);
begin
  //ShellExecute(Handle, nil, PChar(aFileName), nil,  nil, SW_SHOWNORMAL);
end;


procedure TDru.PrintEx;
var mx,d : integer;
    DruckDialog : TDruckDialog;
begin
  if AktPageBegin>0 then PrintNewPage;
  FlushFileBuffers(fStream.Handle);
  fStream.Position:=0;
  fStream.ReadBuffer(mx,SizeOf(mx));
  if mx>0
    then
      begin
        d:=DruckerNummer;
        if fArchivierungsDoppel then d:=d or cArchivierung;  // für Archivierung ab 18.01.07
        Application.CreateForm(TDruckDialog,DruckDialog);
        DruckDialog.Titel:=Titel;
        DruckDialog.Init(d,FileName,self.POA_Liste, Sprachen); // übernimmt den Namen der Datei für eigenen Stream
        if aSofortDruck then
          DruckDialog.DruOkButton.Click
        else
          DruckDialog.ShowModal;
      end;
  fStream.Free;
  fMemoryStream.Free;
end;


procedure TDru.NoPrint;
begin
  fStream.Size:=0;
  fStream.Free;
  DeleteFile(FileName);
  fMemoryStream.Free;
end;

end.
