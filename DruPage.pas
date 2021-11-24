{ DruPage.pas : ISEB E. Suhling, Birkenweg 10a, 27721 Ritterhude, 04292/819155
                Beginn : 15.08.1999
                Stand  : 25.03.2000
                Neues Druckersystem mit den Units
                  - Druck1        Schnittstelle für Programme, merken im Stream
                  - DruckDia      Dialog-Abfrage und Aufruf DruPage oder Preview
                  - DruPage       eigentlicher Druck auf Drucker
                  - Preview       für Vorschau auf Bildschirm
                druckt ohne Abstürze, ganz variabel und schnell ! }

unit DruPage;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, TypInfo,
  StdCtrls, ExtCtrls, Printers, ComCtrls, WinSpool, Typen, Dialogs, uPDF, uPoaPara, uWirkstoffProbenAnalyse,
  uProbenAnalysePDF, uPbVersand;

type
  TDruckPage = class(TObject)
    procedure Ausdruck(fn : string; VonSeite, BisSeite : integer; Vorwaerts:boolean; AnzCopy:integer);
    procedure GetFormSettings(Seitenformat:integer; var MaxCols,MaxLines,RandX,FSize:integer);
  private
    Cap: TPrinterCapabilities;
    FSize: Integer;
    FColor: Integer;
    BColor: Integer;
    PixPI: Integer;
    FStyle: TFontStyles;
    FName: string;
    DeltaY: Real;
    DeltaX: Integer;
    DeltaYi: Integer;
    RandX: Integer;
    RandY: Integer;
    XOffset: Integer;
    YOffset: Integer;
    fPOA_Liste: TPoaList;
    fWirkstoffListPDF: TDatenProbenAnalysePDF_List;
    fBrukerListPDF: TDatenProbenAnalysePDF_List;
    fConString: string;
    fZielTyp: TZielTyp;
    fNurBrukerListPDF: Boolean;
    fNurWirkstoffListPDF: Boolean;
    function GetFarbe(Farbwert:integer): Integer;
    procedure DrawBackground(VonPixX,VonPixY,PixWidth,PixHeight,BackgroundFarbByte : integer);
    function BerechnePixX(CharPosX:integer): Integer;
    function BerechnePixY(CharPosY:integer): Integer;
    procedure GotoPixXY(x,y:integer);
    procedure PrintXY(x,y:integer; st:astring);
    procedure PrintXYR(x,y:integer; st:astring);
    procedure DrawXY(VonX,VonY,NachX,NachY,Dick,Farbe,Art : integer);
    procedure RahmenXY(Left,Top,Right,Bottom,Dick,Farbe,Art : integer);
    procedure RechteckXY(Left,Top,Right,Bottom,Farbe : integer);
    procedure Underline(Left,Top,dx,Dick,Farbe,Art : integer);
    procedure DruckBildNeu(pt : TPoint; StretchFaktor:real; var Bitmap:TBitmap);
    procedure DruckBild(pt : TPoint; StretchFaktor:real; Bitmap:TBitmap);
    procedure DruckSeite(Seite : integer; LetzteSeite:boolean);
    procedure InitPage(Seitenformat:integer; Schrift: ustring);
    procedure InitPageEx;
  public
    Stream: TFileStream;
    Titel: astring;
    Sprachen: TStringlist;
    constructor Create; reintroduce;
    destructor destroy; override;
    property POA_Liste: TPoaList read fPOA_Liste;
    property WirkstoffListPDF: TDatenProbenAnalysePDF_List read fWirkstoffListPDF write fWirkstoffListPDF;
    property BrukerListPDF: TDatenProbenAnalysePDF_List read fBrukerListPDF write fBrukerListPDF;
    property ConString: string read fConString write fConString;
    property ZielTyp: TZielTyp read fZielTyp write fZielTyp;
    property NurWirkstoffListPDF: Boolean read fNurWirkstoffListPDF write fNurWirkstoffListPDF;
    property NurBrukerListPDF: Boolean read fNurBrukerListPDF write fNurBrukerListPDF;
  end;


implementation

//uses Sonstig;
uses Sonstig, Calls, uPollenanalyse,IniFiles, System.IOUtils, uPollenanalysePDF, uWirkstoffPDF,
  uBrukerPDF;

{
**************************************************************************************************************************************************************************************************************************************************** TDruckPage ****************************************************************************************************************************************************************************************************************************************************
}
constructor TDruckPage.Create;
begin
  inherited Create;
  FPOA_Liste := TPoaList.Create;
  fWirkstoffListPDF := TDatenProbenAnalysePDF_List.Create;
  fBrukerListPDF := TDatenProbenAnalysePDF_List.Create;
end;

destructor TDruckPage.destroy;
begin
  FPOA_Liste.Free;
  fWirkstoffListPDF.Free;
  fBrukerListPDF.Free;
  inherited;
end;

procedure TDruckPage.Ausdruck(fn : string; VonSeite, BisSeite : integer; Vorwaerts:boolean; AnzCopy:integer);
                    // Aufruf zum Drucken der Seiten
var i,Seite : integer;
    procedure DruckerSteuerungen;
    type tbuf =  array [0..20470] of char;
    var i : integer;
        k,n,l : cardinal;
        pdw : pdword;
        PrinterHandle :     nativeUInt; //cardinal;
        pi2 : ^Winspool.PRINTER_INFO_2;
        buf : ^tbuf;
        st: string;
        Stl : TStringlist;
    begin
      n:=0;
      GetMem(pi2,Sizeof(pi2^));
      GetMem(buf,Sizeof(buf^));
      fillchar(pi2^,Sizeof(pi2^),#0);
      fillchar(buf^,Sizeof(buf^),#0);
      st:=Printer.Printers[Printer.PrinterIndex];
      Stl:=TStringlist.Create;
      WinSpool.EnumPrinters(PRINTER_ENUM_LOCAL,nil,2,buf,Sizeof(buf^),n,k);
      l:=0;
      for i:=0 to k-1 do
        begin
          move(buf^[l],pi2^,Sizeof(pi2^));
          l:=l+Sizeof(pi2^);
          Stl.Add(pi2^.pPrinterName);
        end;
      l:=0;
      for i:=0 to Stl.Count-1 do
        if Pos(Stl[i],st)>0 then l:=i;
      st:=Stl[l];
      Stl.Free;
      GetMem(pdw,Sizeof(pdw^));

      WinSpool.OpenPrinter(PChar(st),PrinterHandle,nil);
      Winspool.GetPrinter(PrinterHandle,2,buf,Sizeof(buf^),pdw);
      move(buf^,pi2^,Sizeof(pi2^));
      st:=pi2^.pPrinterName;
      if pi2^.pDevMode<>nil
       then
       begin
        st:=st+gx('1470:,  Papier ');
        if (pi2^.pDevMode.dmFields and DM_PAPERWIDTH)>0
          then st:=st+IntToStr(pi2^.pDevMode.dmPaperWidth)+gx('1471: x ');
        if (pi2^.pDevMode.dmFields and DM_PAPERLENGTH)>0
          then st:=st+IntToStr(pi2^.pDevMode.dmPaperLength)+gx('1472: x0.1 mm ');
       end;
      pi2^.pDevMode.dmOrientation:=1;
      Winspool.SetPrinter(PrinterHandle,2,pi2,0);
      WinSpool.ClosePrinter(PrinterHandle);
      Messagebox(GetActiveWindow,pchar(st),nil,0);

      printer.GetPrinter(pi2^.pPrinterName,pi2^.pDriverName,pi2^.pPortName,Printerhandle);
      Winspool.GetPrinter(PrinterHandle,2,buf,Sizeof(buf^),pdw);
      move(buf^,pi2^,Sizeof(pi2^));
      st:=pi2^.pPrinterName;
      if pi2^.pDevMode<>nil
      then
      begin
        st:=st+gx('1473:,  Papier ');
        if (pi2^.pDevMode.dmFields and DM_PAPERWIDTH)>0
          then st:=st+IntToStr(pi2^.pDevMode.dmPaperWidth)+gx('1474: x ');
        if (pi2^.pDevMode.dmFields and DM_PAPERLENGTH)>0
          then st:=st+IntToStr(pi2^.pDevMode.dmPaperLength)+gx('1475: x0.1 mm ');
      end;
      pi2^.pDevMode.dmFields:=DM_ORIENTATION or DM_PAPERLENGTH;
      pi2^.pDevMode.dmOrientation:=2;       // 1=portrait  2=landscape
      pi2^.pDevMode.dmPaperLength:=1000;
      Winspool.SetPrinter(PrinterHandle,2,pi2,0);
    end;
begin
  for i:=1 to ParamCount do
    if ParamStr(i)='/NOPRINT' then exit; //## kein Druck möglich, 22.10.2004 AFH

  if AnzCopy<1 then AnzCopy:=1;
  Seite:=0;
  try
    i:=Printer.Handle;       // Handle-Abruf erzeugt Instanz
    Seite:=1;
    finally
    if Seite=0 then i:=0;    // test, ob sauber durchlaufen
  end;

  if (i=0) //or (i=-1)
    then
      begin
        MessageBox(0,
                   PChar(gx('1476:Der Drucker ist nicht verfügbar.')+#13+
                         gx('1477:Weichen Sie auf einen anderen Drucker aus.')),
                   PChar(gx('1478:Druckerfehler')),
                   MB_OK);
        exit;   // Drucker ist nicht verfügbar, Aussprung
      end;

    Stream:=TFileStream.Create(fn,fmOpenRead or fmShareDenyNone);
    try
      FSize:=10;
      FStyle:=[];
      FName:='Courier New';
      Printer.Title:= Titel;        // Titel lt. Anwendungsbereich !!
      Printer.Copies:=AnzCopy;     // Anzahl der Kopien
      Cap:=Printer.Capabilities;

      if Vorwaerts
        then
          begin
            for Seite:=VonSeite to BisSeite do DruckSeite(Seite,Seite=BisSeite);
          end
        else
          begin
            for Seite:=BisSeite downto VonSeite do DruckSeite(Seite,Seite=VonSeite);
          end;

      if Printer.Printing then
      begin
        // Auf jeden Fall Printer beenden.
        Printer.EndDoc;  // wurde per Newpage bereits gedruckt
      end;
    finally
      Stream.Free;
    end;
end;

function TDruckPage.BerechnePixX(CharPosX:integer): Integer;
begin
  Result:=(CharPosX-1)*DeltaX+RandX;
end;

function TDruckPage.BerechnePixY(CharPosY:integer): Integer;
begin
  Result:=(CharPosY-1)*DeltaYi+RandY;
end;

procedure TDruckPage.DrawBackground(VonPixX,VonPixY,PixWidth,PixHeight,BackgroundFarbByte : integer);
var Rect : TRect;
begin
  with Printer.Canvas do
    try
      if (BackgroundFarbByte and $ff000000)<>0
        then Brush.Color:=BackgroundFarbByte and $00ffffff
        else
      if (BackgroundFarbByte and $7f)=0
        then Brush.Color:=clWhite
        else Brush.Color:=GetFarbe(BackgroundFarbByte and $7f);
      Brush.Style:=bsSolid;
      Rect.Left:=VonPixX;
      Rect.Top:=VonPixY;
      Rect.Right:=VonPixX+PixWidth+1;   // fillrect läßt letztes Pixel weg
      Rect.Bottom:=VonPixY+PixHeight+1;
      FillRect(Rect);
    finally
    end;
end;

procedure TDruckPage.DrawXY(VonX,VonY,NachX,NachY,Dick,Farbe,Art : integer);
var x,y : integer;
begin
  with Printer.Canvas do
    try
      case Art of
        1 : Pen.Style:=psDash;
        2 : Pen.Style:=psDot;
        3 : Pen.Style:=psDashDot;
        4 : Pen.Style:=psDashDotDot;
       else Pen.Style:=psSolid;
      end;
      if Farbe=-1 then Farbe:=FColor;
      Pen.Color:=GetFarbe(Farbe);
      Pen.Width:=Dick;
      if VonX=-1 then x:=PenPos.x else x:=BerechnePixX(VonX)+4;
      if VonY=-1 then y:=PenPos.y else y:=BerechnePixY(VonY)+4;
      MoveTo(x,y);
      LineTo(BerechnePixX(NachX)+4,BerechnePixY(NachY)+4);
    finally
    end;
end;

procedure TDruckPage.DruckBild(pt : TPoint; StretchFaktor:real; Bitmap:TBitmap);
var re : TRect;
    xlen,ylen : integer;
begin
      // wird mit BrushCopy wegen Abwärtskompatibilität durchgeführt. Geht nicht anders!
  //printxy(10,10,inttostr(Printer.PageWidth)+'x'+inttostr(Printer.PageHeight)+' pixpi='+inttostr(pixpi));
  pt.x:=Trunc(pt.x*DeltaX/1000)+RandX;
  pt.y:=Trunc(pt.y*DeltaY/1000)+RandY;
  StretchFaktor:=StretchFaktor*PixPi/600;  // wird auf 600dpi bezogen gesetzt
  xlen:=Trunc(Bitmap.Width*StretchFaktor);
  ylen:=Trunc(Bitmap.Height*StretchFaktor);
  if (PixPi=98) and (Printer.PageWidth=1679)
    then xlen:=xlen*2; // Fehler der Fritzkarte ausgleichen
  re.Left:=pt.x;
  re.Top :=pt.y;
  re.Right:=pt.x+xlen;
  re.Bottom:=pt.y+ylen;
  try
    Bitmap.Canvas.CopyMode:=cmSrcCopy; //nicht cmSrcPaint cmSrcCopy;  überdeckt nichts ab 3.11.2005
    Bitmap.Canvas.Brush.Style:=bsClear;
    Bitmap.Canvas.Brush.Color:=clBlack;
    Bitmap.Transparent:=true;
    Bitmap.TransparentColor:=clWhite;
    Bitmap.TransparentMode:=tmFixed;
    Printer.Canvas.Brush.Bitmap:=nil;
    Printer.Canvas.CopyMode:=cmSrcCopy; //nicht cmSrcPaint cmSrcCopy;  überdeckt nichts ab 3.11.2005
    Printer.Canvas.Brush.Color:=clBlack; // clBlack;  // geä. 3.11.2005 LaDIS
    Printer.Canvas.Brush.Style:=bsClear; //Solid; // hinzugefügt 3.11.2005 LaDIS
    Printer.Canvas.BrushCopy(re,Bitmap,rect(0,0,Bitmap.Width,Bitmap.Height),1); // clwhite-clblack
  finally
    GDIFlush;  // erst am 1.6.2005 entdeckt: sonst kann das Bild fehlen!
  end;
  pt.x:=pt.x+xlen;
  pt.y:=pt.y+ylen;
  Printer.Canvas.PenPos:=pt;
end;

procedure TDruckPage.DruckBildNeu(pt : TPoint; StretchFaktor:real; var Bitmap:TBitmap);
//MDA 30.01.11 Procedure neu
var re : TRect;          //MDA 30.01.2011 Container für Grafik (Bitmap) auf der Druckseite
    xlen,ylen : integer; //MDA 23.01.2011 Effektive Höhe und Breite der Bitmap auf dem Papier

    procedure PrintBitmap(Canvas: TCanvas; DestRect: TRect; Bitmap: TBitmap);
    var
       BitmapHeader: pBitmapInfo;
       BitmapImage : POINTER;
       HeaderSize : DWORD;   // DWORD wird hier wegen Kompatibilität zu Delphi 3 bis Delphi 5 benutzt
       ImageSize  : DWORD;

    begin
         GetDIBSizes(Bitmap.Handle, HeaderSize, ImageSize);
         GetMem(BitmapHeader, HeaderSize);
         GetMem(BitmapImage, ImageSize);
         try
            GetDIB(Bitmap.Handle, Bitmap.Palette, BitmapHeader^, BitmapImage^);
            StretchDIBits(Canvas.Handle,
                          DestRect.Left, DestRect.Top,    // Destination Ursprungspunkt
                          DestRect.Right - DestRect.Left, // Destination Breite
                          DestRect.Bottom - DestRect.Top, // Destination Höhe
                          0, 0,                           // Ursprungskoordinaten des Bitmaps
                          Bitmap.Width, Bitmap.Height,    // Breite und Höhe des zudruckenden Bitmaps
                          BitmapImage,
                          TBitmapInfo(BitmapHeader^),
                          DIB_RGB_COLORS,
                          SRCCOPY)
         finally
            FreeMem(BitmapHeader);
            FreeMem(BitmapImage)
         end
    end {PrintBitmap};

begin
  pt.x:=Trunc(pt.x*DeltaX/1000)+RandX; //MDA 23.01.2011 Normierung ?
  pt.y:=Trunc(pt.y*DeltaY/1000)+RandY; //MDA 23.01.2011    "
  StretchFaktor:=StretchFaktor*PixPi/600;  // wird auf 600dpi bezogen gesetzt
  if StretchFaktor=0 then StretchFaktor:=1; // Fehler verhindern
  xlen:=Trunc(Bitmap.Width*StretchFaktor); //MDA 23.01.2011 eff. Ausdehung auf dem Papier ermitteln
  ylen:=Trunc(Bitmap.Height*StretchFaktor);
  if (PixPi=98) and (Printer.PageWidth=1679)
    then xlen:=xlen*2; // Fehler der Fritzkarte ausgleichen
//MDA 23.01.2011 Container für Bitmap intialisieren
  re.Left:=pt.x;
  re.Top :=pt.y;
  re.Right:=pt.x+xlen;
  re.Bottom:=pt.y+ylen;
//MDA 23.01.2011 Startpunkt, Höhe und Breite liegen fest

  PrintBitmap (Printer.Canvas, re, Bitmap);

//MDA 30.01.2011 zum Abschluss
  GDIFlush;
end;

procedure TDruckPage.DruckSeite(Seite : integer; LetzteSeite:boolean);
var i,k,mx,pp,co, j : integer;
    b : byte;
    r : real;
    w,wo : smallint;
    pt : TPoint;
    rect : TRect;
    st : ansistring;  // geä. 17.11.05 von string
    ms : TMemorystream;
    Bitmap : TBitmap;
    mPoaReferenz : Integer;
    mSprachenPDF : TStringlist;
    mWirkstoffPDF: IProbenAnalysePDF;
    mBrukerPDF: IProbenAnalysePDF;
  mLetztePoaSeite: integer;
  mSprache: TSprache;
begin
  with Stream do
  if not (NurWirkstoffListPDF or NurBrukerListPDF)
  then begin
    Seek(0,0);
    ReadBuffer(mx,SizeOf(mx));
    if Seite>mx then exit;   // Fehler: Seite gibt es nicht
    i:=0;
    pp:=Position; k:=0;
    while i<Seite do
      begin
        pp:=pp+k;
        if pp>Size then exit;
        i:=i+1;
        Seek(pp,0);
        ReadBuffer(k,SizeOf(k));
        if k<0 then exit;   // Datenschrott
      end;
    mx:=pp+k;               // bis zum Byte vorher geht diese Seite
    if mx>Stream.Size then exit;   // Datenschrott, Programmierfehler
    ReadBuffer(b,1);
    ReadBuffer(XOffset,4);
    ReadBuffer(YOffset,4);
    InitPage(b,'');
    while Stream.Position<mx do
      begin
        Stream.ReadBuffer(b,1);
        case b of
          $01 : begin   // einen Textstring an der aktuellen Pos. drucken
                  ReadBuffer(i,SizeOf(i));
                  SetLength(st,i);
                  if i>0
                    then ReadBuffer(st[1],i);
                  PrintXY(-1,-1,st);
                end;
          $02 : begin  // einen Textstring an der Position x,y drucken
                  ReadBuffer(pt,SizeOf(pt));
                  PrintXY(pt.x,pt.y,'');
                end;
          $03 : begin  // Linie zeichnen von x,y nach x2,y2 Char-Koordinaten
                  ReadBuffer(Rect,SizeOf(Rect));
                  ReadBuffer(w,SizeOf(w));
                  ReadBuffer(wo,SizeOf(wo));
                  ReadBuffer(b,SizeOf(b));
                  DrawXY(Rect.Left,Rect.Top,Rect.Right,Rect.Bottom,w,wo,b);
                end;
          $04 : begin  // Rahmen zeichnen, umrandet die Char-Koordinaten
                  ReadBuffer(Rect,SizeOf(Rect));
                  ReadBuffer(w,SizeOf(w));
                  ReadBuffer(wo,SizeOf(wo));
                  ReadBuffer(b,SizeOf(b));
                  RahmenXY(Rect.Left,Rect.Top,Rect.Right,Rect.Bottom,w,wo,b);
                end;
          $05 : begin  // Schriftgröße und Schrifttyp einstellen
                  ReadBuffer(w,SizeOf(w));
                  if w>0 then FSize:=w;
            //      if w=-2
            //        then Printer.Canvas.Font.PixelsPerInch:=
            //             Printer.Canvas.Font.PixelsPerInch div 4;
                  ReadBuffer(w,SizeOf(w));
                  if w>=0 then FColor:=w;
                  ReadBuffer(w,SizeOf(w));
                  if w>=0 then BColor:=w;
                  ReadBuffer(i,SizeOf(i));
                  SetLength(st,i);
                  if i>0
                    then
                      begin
                        ReadBuffer(st[1],i);
                        FName:=st;
                      end;
                  if (BColor and $100)>0
                    then
                      begin
                        if (BColor and $7f)>0
                          then
                            begin
                              w:=BColor;
                              BColor:=0;
                              PrintXY(-1,-1,'             ');
                              BColor:=w;
                              PrintXY(-1,-1,'');
                              BColor:=0;
                            end;
                      end;
                end;
          $06 : begin  // Rechteckfläche farbig hinterlegen
                  ReadBuffer(Rect,SizeOf(Rect));
                  ReadBuffer(co,SizeOf(co));
                  RechteckXY(Rect.Left,Rect.Top,Rect.Right,Rect.Bottom,co);
                end;
          $07 : begin  // genauere Positionierung mit 1000fachem Wert
                  ReadBuffer(pt,SizeOf(pt));
                  GotoPixXY(pt.x,pt.y);  // genauere Position errechnen
                end;
          $08 : begin  // Text rechtsbündig enden lassen in Pos. x,y
                  ReadBuffer(pt,SizeOf(pt));
                  ReadBuffer(i,SizeOf(i));
                  SetLength(st,i);
                  if i>0
                    then ReadBuffer(st[1],i);
                  PrintXYR(pt.x,pt.y,st);
                end;
          $09 : begin  // Style setzen
                  ReadBuffer(b,1);
                  if (b and 1)>0 then FStyle:=FStyle + [fsBold];
                  if (b and 2)>0 then FStyle:=FStyle + [fsUnderline];
                  if (b and 4)>0 then FStyle:=FStyle + [fsItalic];
                  ReadBuffer(b,1);
                  if (b and 1)>0 then FStyle:=FStyle - [fsBold];
                  if (b and 2)>0 then FStyle:=FStyle - [fsUnderline];
                  if (b and 4)>0 then FStyle:=FStyle - [fsItalic];
                end;
          $0a : begin  // Rahmen zeichnen, umrandet die Char-Koordinaten
                  ReadBuffer(Rect,SizeOf(Rect));
                  ReadBuffer(w,SizeOf(w));
                  ReadBuffer(wo,SizeOf(wo));
                  ReadBuffer(b,SizeOf(b));
                  Underline(Rect.Left,Rect.Top,Rect.Right,w,wo,b);
                end;
          $0b : begin  // Bitmap als Bild zeichnen
                  ReadBuffer(pt,SizeOf(pt));
                  ReadBuffer(r,Sizeof(r));
                  Bitmap:=TBitmap.Create;
                  Bitmap.LoadFromStream(Stream);
                  DruckBild(pt,r,Bitmap);
                  Bitmap.Free;
                end;
          $0c : begin  // neu ab 1.6.05 LaDIS-PDF Bitmap als Bild zeichnen
                  ReadBuffer(pt,SizeOf(pt));
                  ReadBuffer(r,Sizeof(r));
                  ReadBuffer(i,4);
                  ms:=TMemorystream.Create;
                  ms.CopyFrom(Stream,i);
                  ms.Position:=0;
                  Bitmap:=TBitmap.Create;
                  //Bitmap.LoadFromStream(Stream);
                  Bitmap.LoadFromStream(ms);
                  try
                    DruckBildNeu(pt,r,Bitmap);
                    except
                    //trace('Bild nicht druckbar');
                  end;
                  Bitmap.Free;
                  ms.Free;
                end;
          $0d : begin  // Farbe setzen
                  ReadBuffer(FColor,SizeOf(FColor));
                end;
          $0e : begin  // Hintergrundfarbe setzen
                  ReadBuffer(BColor,SizeOf(BColor));
                end;
          $0f : begin  // Größe setzen
                  ReadBuffer(FSize,SizeOf(FSize));
                end;
          $ff : begin  // Ende der Seite, Blattauswurf
                  Seek(mx,0);    // auf jeden Fall beenden
                end;
        end;
      end;

      mSprachenPDF := TStringlist.Create;
      try
        mPoaReferenz := POA_Liste.FindPOA(Seite , Sprachen, mSprachenPDF);
        if LetzteSeite
        then begin
          mLetztePoaSeite := POA_Liste.GetMaxSeitenNr;
          // Die letzte Seite ist erstellt worden.
          // Ist die maximale Seiten-Nr. in POA_Liste groesser als die aktuelle (letzte) Seite-Nr?
          if(mLetztePoaSeite > Seite)
          then
            // Die maximale Seiten-Nr. in POA_Liste ist groesser als die aktuelle (letzte) Seiten-Nr.
            // Das bedeutet, die zuletzt erstellte Seite ist eine Polle, aber das Pollen-PDF ist noch nicht eingebunden.
            // Daher hier jetzt das Pollen-PDF einbinden.
            mPoaReferenz := POA_Liste.FindPOA(mLetztePoaSeite, Sprachen, mSprachenPDF);
        end; //if

        if mPoaReferenz > 0 then
        begin
          // Pollenanalyse ist vorhanden.
          // Daten an die Druckdaten des PBs anfügen.
          // Evt. muss die Skalierung geändert werden. (Z.B bei Drucker)
          TPollenanalysePDF.StaticExecute(mPoaReferenz,mSprachenPDF,Printer.Canvas.Handle,InitPageEx, ZielTyp, true);
        end;
      finally
        mSprachenPDF.Free;
      end;
  end; //if

  if (WirkstoffListPDF.Count > 0)
  then begin
    // MS 11.02.2021
    for j := 0 to WirkstoffListPDF.Count-1
    do begin
      mWirkstoffPDF := WirkstoffListPDF[j];
      if (Sprachen.IndexOf(GetEnumName(TypeInfo(TSprache),Ord(Englisch))) > -1)
      then mSprache := TSprache.Englisch
      else mSprache := TSprache.Deutsch;
      // Wenn die Wirkstoffliste in den PB eingebunden wird, sollte nur eine in der Liste sein.
      // Je nach Kunde wird das Wirkstoff-PDF in das PB-PDF eingebunden, oder separat gedruckt.
      if NurWirkstoffListPDF
      then begin
        // Start - Separater Druck
        // Soll der PB in Englisch gedruckt werden? (Auch, wenn der PB in Englisch UND Deutsch gedruckt werden soll!)
        if (mSprache = TSprache.Englisch)
        then Printer.Title := Format('PI%d - PB%d - %s',[mWirkstoffPDF.PI, mWirkstoffPDF.PB, cWirkstoffDateinameTeilEN ])
        else Printer.Title := Format('PI%d - PB%d - %s',[mWirkstoffPDF.PI, mWirkstoffPDF.PB, cWirkstoffDateinameTeilDE ]);

        Printer.BeginDoc;
      end;

      TWirkstoffPDF.StaticDoIdentData(ConString,
                                      Printer.Canvas,
                                      InitPageEx,
                                      ZielTyp,
                                      not NurWirkstoffListPDF,
                                      mWirkstoffPDF,
                                      mSprache);

      if NurWirkstoffListPDF
      then begin
        // Ende - Separater Druck
        Printer.EndDoc;
        Printer.Title := '';
      end;
    end;
    // Die Wirkstoffe werden nicht in den PB eingebunden, sondern als separates PDF gedruckt.
    // Das soll nur einmal geschehen.
    // Daher hier jetzt die Liste leeren.
    if NurWirkstoffListPDF
    then WirkstoffListPDF.Clear;
  end; //if

  if (BrukerListPDF.Count > 0)
  then begin
    // MS 23.11.2021
    for j := 0 to BrukerListPDF.Count-1
    do begin
      mBrukerPDF := BrukerListPDF[j];
      if (Sprachen.IndexOf(GetEnumName(TypeInfo(TSprache),Ord(Englisch))) > -1)
      then mSprache := TSprache.Englisch
      else mSprache := TSprache.Deutsch;

      Printer.BeginDoc;
      try
        TBrukerPDF.StaticDoIdentData(ConString,
                                     Printer.Canvas,
                                     InitPageEx,
                                     ZielTyp,
                                     true, // Start mit neuer Seite
                                     mBrukerPDF,
                                     mSprache);
      finally
        Printer.EndDoc;
      end;
      Printer.Title := '';
    end;
    // Die Wirkstoffe werden nicht in den PB eingebunden, sondern als separates PDF gedruckt.
    // Das soll nur einmal geschehen.
    // Daher hier jetzt die Liste leeren.
    if NurWirkstoffListPDF
    then WirkstoffListPDF.Clear;
  end; //if
end;

function TDruckPage.GetFarbe(Farbwert:integer): Integer;
begin
  if (Farbwert and $ff000000)<>0
    then Result:=Farbwert and $00ffffff    // Original-Farbe, neu ab 06.06.05
    else
  case Farbwert of
     0 : Result:=clBlack;
     1 : Result:=clGray;
     2 : Result:=clRed;
     3 : Result:=$008F0000;
     4 : Result:=$00b0b0b0;      // Handbuch -V4 1.Kopfzeile
     5 : Result:=$00909090;      // Handbuch -V5 2.Kopfzeile
     6 : Result:=$00d8d8d8;      // Handbuch -V6 Grundfarbe
     7 : Result:=$00e8e8e8;      // Handbuch -V7 Sonstiges
     8 : Result:=$00692400;      // Intertek-Systemfarben
    $40 : Result:=clBlack;
    $41 : Result:=clRed;
    $42 : Result:=clMaroon;
    $43 : Result:=clLime;
    $44 : Result:=clGreen;
    $45 : Result:=clYellow;
    $46 : Result:=clOlive;
    $47 : Result:=clBlue;
    $48 : Result:=clNavy;
    $49 : Result:=clFuchsia;
    $4A : Result:=clPurple;
    $4B : Result:=clAqua;
    $4C : Result:=clTeal;
    $4D : Result:=clSilver;
    $4E : Result:=clGray;
    $4F : Result:=clWhite;   // unsichtbar
    else Result:=clWhite;
  end;
end;

procedure TDruckPage.GetFormSettings(Seitenformat:integer; var MaxCols,MaxLines,RandX,FSize:integer);
begin
  case Seitenformat of
    1 : begin MaxCols:=80;  MaxLines:=68;  RandX:=0;  FSize:=48; end;
    2 : begin MaxCols:=96;  MaxLines:=72;  RandX:=8;  FSize:=40; end;
    3 : begin MaxCols:=132; MaxLines:=80;  RandX:=0;  FSize:=20; end;
    4 : begin MaxCols:=192; MaxLines:=130; RandX:=16; FSize:=14; end;
    5 : begin MaxCols:=96;  MaxLines:=72;  RandX:=1;  FSize:=40; end;
    //6 : begin MaxCols:=120; MaxLines:=102; RandX:=6;  FSize:=32; end; // LSt-Form
    6 : begin MaxCols:=116; MaxLines:=102; RandX:=6;  FSize:=32; end; // LSt-Form+USt-Form
    7 : begin MaxCols:=132; MaxLines:=102; RandX:=8;  FSize:=27; end;
    9 : begin MaxCols:=80;  MaxLines:=72;  RandX:=0;  FSize:=48; end; // 12-Zoll-Nadel (12'einstellen)
   // : begin MaxCols:=240; MaxLines:=204; RandX:=0;  FSize:=14; end; // KK-Erstattungsantrag 2008
    8,
   19 : begin MaxCols:=96;  MaxLines:=74;  RandX:=1;  FSize:=40; end; // 12-Zoll Nadeldrucker
   17 : begin MaxCols:=80;  MaxLines:=70;  RandX:=0;  FSize:=48; end; // 17=formgetreu (DinA4-Programmierung)
   18 : begin MaxCols:=125; MaxLines:=48;  RandX:=0;  FSize:=27; end; // 18=formgetreu CSL-LSt-Karte, Nadel
   33 : begin MaxCols:=118; MaxLines:=46;  RandX:=0;  FSize:=48; end;
   34 : begin MaxCols:=132; MaxLines:=48;  RandX:=8;  FSize:=40; end;
   35 : begin MaxCols:=198; MaxLines:=58;  RandX:=0;  FSize:=27; end; // J-LoKo
   36 : begin MaxCols:=280; MaxLines:=100; RandX:=0;  FSize:=19; end;
   37 : begin MaxCols:=168; MaxLines:=70;  RandX:=0;  FSize:=22; end;
   38 : begin MaxCols:=193; MaxLines:=57;  RandX:=0;  FSize:=28; end;
   39 : begin MaxCols:=198; MaxLines:=48;  RandX:=0;  FSize:=27; end; // LStKarte
   40 : begin MaxCols:=198; MaxLines:=72;  RandX:=0;  FSize:=27; end; // DEÜV+normal
   else begin MaxCols:=80;  MaxLines:=68;  RandX:=0;  FSize:=28; end;
  end;
end;

procedure TDruckPage.GotoPixXY(x,y:integer);
var pt : TPoint;
begin
  with Printer.Canvas do
    try
      pt:=PenPos;
      if x<>-1 then pt.x:=Trunc(x*DeltaX/1000)+RandX;
      if y<>-1 then pt.y:=Trunc(y*DeltaY/1000)+RandY;
      PenPos:=pt;
    finally
    end;
end;

procedure TDruckPage.InitPage(Seitenformat:integer; Schrift: ustring);
var i,MaxCols,MaxLines,MaxY,LogY,LogX,LenX,LenY,OffX,OffY,RandXc,RandYc : integer;
    NadelDruckerFlag : boolean;
    //hp : integer;
    procedure DruckerSteuerungen;        {##}
    type tbuf =  array [0..20470] of char;
    var pdw : pdword;
        PrinterHandle :   nativeUInt; //cardinal;
        pi2 : ^Winspool.PRINTER_INFO_2;
        buf : ^tbuf;
        st: string;
    begin
      GetMem(pi2,Sizeof(pi2^));
      GetMem(buf,Sizeof(buf^));
      GetMem(pdw,Sizeof(pdw^));
      fillchar(pi2^,Sizeof(pi2^),#0);
      fillchar(buf^,Sizeof(buf^),#0);
      st:=Printer.Printers[Printer.PrinterIndex];
      GetMem(pi2^.pPrinterName,200);
      GetMem(pi2^.pDriverName,200);
      GetMem(pi2^.pPortName,200);

      printer.GetPrinter(pi2^.pPrinterName,pi2^.pDriverName,pi2^.pPortName,PrinterHandle);
      Winspool.GetPrinter(PrinterHandle,2,buf,Sizeof(buf^),pdw);
      move(buf^,pi2^,Sizeof(pi2^));
      st:=pi2^.pPrinterName;
      if pi2^.pDevMode<>nil
      then
      begin
        st:=st+',  Papier ';
        if (pi2^.pDevMode.dmFields and DM_PAPERWIDTH)>0
          then st:=st+IntToStr(pi2^.pDevMode.dmPaperWidth)+' x ';
        if (pi2^.pDevMode.dmFields and DM_PAPERLENGTH)>0
          then st:=st+IntToStr(pi2^.pDevMode.dmPaperLength)+' x0.1 mm ';
      end;
      pi2^.pDevMode.dmFields:=DM_ORIENTATION or DM_PAPERLENGTH;
      pi2^.pDevMode.dmOrientation:=2;       // 1=portrait  2=landscape
      pi2^.pDevMode.dmPaperLength:=1000;    // test
      Winspool.SetPrinter(PrinterHandle,2,pi2,0);
      Messagebox(GetActiveWindow,pchar(st),nil,0);

    end;
begin
                                         {##}
  MaxLines:=72;
  MaxCols:=80;
  FName:='Courier New';
  try
  if Printer.Handle=0
    then ; // Handle nochmals geprüft
  case (Seitenformat and 32) of
    0: begin
        if Printer.Orientation<>poPortrait
          then
            begin
              if Printer.Printing then Printer.EndDoc; // Seite bereits mit Begindoc angefangen
              Printer.Orientation:=poPortrait;
            end
          else if Printer.Printing then
            Printer.NewPage;
       end;
   32: begin
        if Printer.Orientation<>poLandscape
          then
            begin
              if Printer.Printing then Printer.EndDoc; // Seite bereits mit Begindoc angefangen
              Printer.Orientation:=poLandscape;
            end
          else if Printer.Printing then
            Printer.NewPage;
       end;
  end;
  except
    // trace('Druckerproblem: Umschaltung auf hoch/quer');
  end;
  if Printer.Printing=false
    then
      begin
       {hp:=Printer.Handle;
        WinSpool.SetPrinter(hp,0,nil,Printer_CONTROL_PAUSE);
        Sleep(0);
        WinSpool.SetPrinter(hp,0,nil,Printer_CONTROL_RESUME);}
        Printer.BeginDoc;
      end;
  PixPi:=GetDeviceCaps(Printer.Canvas.Handle,Technology);
  if PixPi<>DT_RASPRINTER
   then PixPi:=0;  // kein Drucker !
  if PixPi=0 then;
  LenX:=GetDeviceCaps(Printer.Canvas.Handle,PhysicalWidth);
  LenY:=GetDeviceCaps(Printer.Canvas.Handle,PhysicalHeight);

  LogX:=GetDeviceCaps(Printer.Canvas.Handle,LogPixelsX);   // z.B. 600dpi-x
  LogY:=GetDeviceCaps(Printer.Canvas.Handle,LogPixelsY);   // z.B. 300dpi-y
  OffY:=GetDeviceCaps(Printer.Canvas.Handle,PhysicalOffsetY);
  OffX:=GetDeviceCaps(Printer.Canvas.Handle,PhysicalOffsetX);
  if LogY=0 then LogY:=600;   // würde sonst zu Fehlern führen
  if LogX=0 then LogX:=600;

  //PixPI:=Printer.Canvas.Font.PixelsPerInch;   // z.B. 300, HP-LJ1100=600
  PixPI:=LogX;
  MaxY:=Printer.PageHeight;
  //MaxX:=Printer.PageWidth;
    {Beispiel Fritz-Karte, Fax-Drucker:
        Pixels=1679 x 1145 bei 98 dpi (fehlerhafte Rückmeldung) oder
        Pixels=1679 x 2291 bei 196 dpi (feine Auflösung) }

  if Length(Schrift)>0
    then
      with Printer.Fonts do
        for i:=0 to Count-1 do
          if pos(UpperCase(Schrift),UpperCase(Strings[i]))>0
            then FName:=Strings[i];
  FStyle:=[];
  FColor:=GetFarbe(0);
  BColor:=0;
  RandYc:=0; RandXc:=0;
  GetFormSettings(Seitenformat,MaxCols,MaxLines,RandXc,FSize);

  with Printer.Canvas do
    begin
      NadelDruckerFlag:=false;
      Font.Name:='Courier New';
      Font.Height:=-(FSize*PixPi) div 288;
      //DeltaX:=TextWidth('0');
      DeltaX:=Printer.PageWidth div MaxCols;  // irgendwie die 80 Zeichen unterbringen
      MaxCols:=Printer.PageWidth div DeltaX;  // je nach Druckfläche des Druckers
      DeltaYi:=MaxY div MaxLines;
      // Problem 16.10.2003: Seitenformat=19: 12x72dpi=864pix/74 ergibt 11 statt 11.67 als Faktor

      if (LenY/LogY)>11.9 then NadelDruckerFlag:=true; // 12 Zoll eingestellt, nur 11 Zoll drucken
      if Seitenformat=8     // nicht umrechnen bei "Lohntüten für Nadeldrucker"
        then NadelDruckerFlag:=false;
      if NadelDruckerFlag  // bei Nadeldruckern umrechnen von 72 auf Einzelblatt
        then DeltaYi:=(MaxY*68 div 72) div MaxLines; // 12'-Einstellung, aber Einzelblatt drucken
      DeltaY:=DeltaYi;  // real und int sind hier gleich
      RandX:=RandXc*DeltaX+XOffset;
      RandY:=RandYc*DeltaYi+YOffset;

      case Seitenformat of
       17:begin // Größengetreu und Positionsgetreu darstellen, für Etiketten
            DeltaYi:=LogY div 6;   // aus 600dpi mache 100Pixelzeilen pro Buchstabenzeile
            DeltaY:=DeltaYi;
            DeltaX:=LogX div 10;  // aus 600dpi mache 60Pixel pro Zeichen
            MaxCols:=(LenX-OffX-OffX) div DeltaX;   // tatsächliche Zeichenzahl möglich
            MaxLines:=(LenY-OffY-OffY) div DeltaYi;  // tatsächliche Zeilenzahl möglich
            RandX:=RandXc*DeltaX+XOffset-OffX; // Position immer identisch auf linken Papieranfang
            RandY:=RandYc*DeltaYi+YOffset-OffY; // Position immer identisch auf Nullposition bezogen
            // Programmierung ohne Rücksicht auf "Druckbaren Bereich verschiedener Drucker"
            // und deren Auflösung im Rastermaß 10 cpi und 6 lpi (80x70 = DinA4)
          end;
       19:begin // Größengetreu und Positionsgetreu darstellen, für Lohntüten
            DeltaY:=LogY*72/74/6;   // aus 600dpi mache 97Pixelzeilen pro Buchstabenzeile
            DeltaX:=LogX div 12;    // aus 600dpi mache 50Pixel pro Zeichen
            DeltaYi:=Trunc(DeltaY);               // hier umgekehrt: int folgt real
            MaxCols:=(LenX-OffX-OffX) div DeltaX;    // tatsächliche Zeichenzahl möglich
            MaxLines:=(LenY-OffY-OffY) div DeltaYi;  // tatsächliche Zeilenzahl möglich
            RandX:=RandXc*DeltaX+XOffset-OffX; // Position immer identisch auf linken Papieranfang
            RandY:=RandYc*DeltaYi+YOffset-OffY; // Position immer identisch auf Nullposition bezogen
            // Programmierung ohne Rücksicht auf "Druckbaren Bereich verschiedener Drucker"
            // und deren Auflösung im Rastermaß 12 cpi und 6.16 lpi (96x74 = 12Zoll-endlos)
          end;
      end;
    end;
{fsize:=28;
printxy(10,4,'maxx='+inttostr(maxx)+', maxy='+inttostr(maxy)+
     ', textwidth(10)='+inttostr(Printer.canvas.textwidth('          '))
     +', deltax='+inttostr(deltax)+', maxcols='+inttostr(maxcols)+
     ', Pix/Inch='+inttostr(Printer.Canvas.Font.PixelsPerInch));{}

  //DruckerSteuerungen;
end;

procedure TDruckPage.InitPageEx;
begin
  InitPage(2,'');
end;

procedure TDruckPage.PrintXY(x,y:integer; st:astring);
begin
  with Printer.Canvas do
    try
      if x=-1 then x:=PenPos.x else x:=BerechnePixX(x);
      if y=-1 then y:=PenPos.y else y:=BerechnePixY(y);
      Font.Name:=FName;
      Font.Charset:= ANSI_CHARSET;
      Font.Color:=GetFarbe(FColor);  // neu ab 25.09.2000
      Font.Height:=-(FSize*Font.PixelsPerInch) div 288;
      Font.Style:=FStyle;
      case BColor shr 24 of
       0 : begin
             if (BColor>0) and (BColor<=$7f)
               then DrawBackground(x,y,TextWidth(st),DeltaYi,BColor);
             if (BColor and $80)>0
               then DrawBackground(x,y,TextWidth(st),TextHeight(st),BColor);
             if (BColor and $100)>0
               then
                 begin
                   DrawBackground(x,y,80*DeltaX,DeltaYi,BColor);
                   BColor:=0;
                 end;
           end;
       1 : begin
             DrawBackground(x,y,TextWidth(st),DeltaYi,BColor);
           end;
       2 : begin
             DrawBackground(x,y,TextWidth(st),TextHeight(st),BColor);
           end;
       3 : begin
             DrawBackground(x,y,80*DeltaX,DeltaYi,BColor);
             BColor:=0;
           end;
      end;
      Brush.Color:=clWhite;
      Brush.Style:=bsClear;     // ohne die Hintergrundfarbe zu verändern
      TextOut(x,y,st);
    finally
    end;
end;

procedure TDruckPage.PrintXYR(x,y:integer; st:astring);
var w : integer;
begin
  with Printer.Canvas do
    try
      if x=-1 then x:=PenPos.x else x:=BerechnePixX(x+1)-2;
      if y=-1 then y:=PenPos.y else y:=BerechnePixY(y);
      Font.Style:=FStyle;
      Font.Name:=FName;
      Font.Color:=GetFarbe(FColor);  // neu ab 25.09.2000
      Font.Charset:= ANSI_CHARSET;
      Font.Height:=-(FSize*Font.PixelsPerInch) div 288;
      w:=TextWidth(st);      // x -Pixel des Textes bestimmen
      x:=x-w;
      if (BColor>0) and (BColor<=$7f)
        then DrawBackground(x,y,TextWidth(st),DeltaYi,BColor);
      if (BColor and $80)>0
        then DrawBackground(x,y,TextWidth(st),TextHeight(st),BColor);
      if (BColor and $100)>0
        then
          begin
            DrawBackground(x,y,80*DeltaX,DeltaYi,BColor);
            BColor:=0;
          end;
      Brush.Color:=clWhite;
      Brush.Style:=bsClear;     // ohne die Hintergrundfarbe zu verändern
      TextOut(x,y,st);
    finally
    end;
end;

procedure TDruckPage.RahmenXY(Left,Top,Right,Bottom,Dick,Farbe,Art : integer);
var x1,x2,y1,y2 : integer;
begin
  with Printer.Canvas do
    try
      x1:=BerechnePixX(Left);
      x2:=BerechnePixX(Right+1)-1;
      y1:=BerechnePixY(Top);
      y2:=BerechnePixY(Bottom+1)-1;
      if Art=9
        then        // in 1000er Auflösung angegeben
          begin
            x1:=Trunc(Left  *DeltaX/1000+0.1)+RandX;
            x2:=Trunc(Right *DeltaX/1000+0.1)+RandX-Dick;
            y1:=Trunc(Top   *DeltaY/1000+0.1)+RandY;
            y2:=Trunc(Bottom*DeltaY/1000+0.1)+RandY-Dick;
          end;
      case Art of
        1 : Pen.Style:=psDash;
        2 : Pen.Style:=psDot;
        3 : Pen.Style:=psDashDot;
        4 : Pen.Style:=psDashDotDot;
       else Pen.Style:=psSolid;
      end;
      if Farbe=-1 then Farbe:=FColor;
      Pen.Color:=GetFarbe(Farbe);
      Pen.Width:=Dick;
      MoveTo(x1,y1);
      LineTo(x1,y2);
      LineTo(x2,y2);
      LineTo(x2,y1);
      LineTo(x1,y1);
    finally
    end;
end;

procedure TDruckPage.RechteckXY(Left,Top,Right,Bottom,Farbe : integer);
var Rect : TRect;
begin
  with Printer.Canvas do
    try
      if Farbe=-1 then Farbe:=FColor;
      Brush.Color:=GetFarbe(Farbe);
      Brush.Style:=bsSolid;
      Rect.Left:=BerechnePixX(Left);
      Rect.Top:=BerechnePixY(Top);
      Rect.Right:=BerechnePixX(Right+1);
      Rect.Bottom:=BerechnePixY(Bottom+1);
      FillRect(Rect);
    finally
    end;
end;

procedure TDruckPage.Underline(Left,Top,dx,Dick,Farbe,Art : integer);
var pt : TPoint;
begin
  with Printer.Canvas do
    try
      //pt:=PenPos;
      pt.x:=BerechnePixX(Left);
      pt.y:=BerechnePixY(Top)-3; // korr
      case Art and $0f of
        1 : Pen.Style:=psDash;
        2 : Pen.Style:=psDot;
        3 : Pen.Style:=psDashDot;
        4 : Pen.Style:=psDashDotDot;
       else Pen.Style:=psSolid;
      end;
      if Farbe=-1 then Farbe:=FColor;
      Pen.Color:=GetFarbe(Farbe);
      Pen.Width:=Dick;
      MoveTo(pt.x,pt.y+DeltaYi-1);
      LineTo(pt.x+dx*DeltaX  ,pt.y+DeltaYi-1);
      if (Art and $10)>0
        then
          begin
            MoveTo(pt.x,pt.y+DeltaYi-3);
            LineTo(pt.x+dx*DeltaX  ,pt.y+DeltaYi-3);
          end;
      MoveTo(pt.x,pt.y);
    finally
    end;
end;


{procedure TDruckPage.DruckBildNeu_ersterVersuch(pt : TPoint; StretchFaktor:real; var Bitmap:TBitmap);
//MDA 23.01.11 Procedure überarbeitet, doppelte Funktionen elemeniert, Kommentare eingefügt

var //x,y,z : integer;
    re : TRect;       //MDA 23.01.2011 vermutlich Container für Grafik (Bitmap)
    pic : TPicture;   //MDA 23.01.2011 Warum noch'n Container ? Vielleicht um die Datei zu laden ?
    xlen,ylen : integer; //MDA 23.01.2011 Effektive Höhe und Breite der Bitmap auf dem Papier

    procedure MerkProt(st:string);
    //MDA 23.01.2011 Diese Procedure dient wohl zum Debuggen
    var fn : string;
        fs : TFilestream;
    begin
      fn:=NormDirVz+gx('1467:GP.TXT'); //MDA 23.01.2011 Warum hier eine Sprachenumsetzung ?
      if FileExists(fn)=false
        then
          begin
            fs:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
            fs.Free;
          end;
      st:=st+#13#10;
      fs:=TFilestream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
      fs.Position:=fs.Size;
      fs.Write(st[1],Length(st));
      fs.Free;
    end;

begin // wird mit BrushCopy wegen Abwärtskompatibilität durchgeführt. Geht nicht anders!
  //printxy(10,10,inttostr(Printer.PageWidth)+'x'+inttostr(Printer.PageHeight)+' pixpi='+inttostr(pixpi));
  pt.x:=Trunc(pt.x*DeltaX/1000)+RandX; //MDA 23.01.2011 Normierung ?
  pt.y:=Trunc(pt.y*DeltaY/1000)+RandY; //MDA 23.01.2011    "
  StretchFaktor:=StretchFaktor*PixPi/600;  // wird auf 600dpi bezogen gesetzt
  if StretchFaktor=0 then StretchFaktor:=1; // Fehler verhindern
  xlen:=Trunc(Bitmap.Width*StretchFaktor); //MDA 23.01.2011 eff. Ausdehung auf dem Papier ermitteln
  ylen:=Trunc(Bitmap.Height*StretchFaktor);
  if (PixPi=98) and (Printer.PageWidth=1679)
    then xlen:=xlen*2; // Fehler der Fritzkarte ausgleichen
//MDA 23.01.2011 Container für Bitmap intialisieren
  re.Left:=pt.x;
  re.Top :=pt.y;
  re.Right:=pt.x+xlen;
  re.Bottom:=pt.y+ylen;
//MDA 23.01.2011 Startpunkt, Höhe und Breite liegen fest

  {MerkProt('x='+Stri(pt.x)+' y='+Stri(pt.y)+' bm.dx='+Stri(bitmap.Width)+' bm.dy='+Stri(bitmap.Height)+
           '  stretch='+Strr(StretchFaktor)+'  pixform='+Stri(Ord(Bitmap.PixelFormat)));
  z:=0;
  for x:=0 to Bitmap.Width-1 do
    for y:=0 to Bitmap.Height do
      z:=z+Bitmap.Canvas.Pixels[x,y];
  MerkProt('z-sum='+Stri(z)+'  xlen='+stri(xlen)+' ylen='+Stri(ylen)); {}
  {trace('Bild  xl='+Stri(xlen)+' yl='+Stri(ylen)+
        ' pt.x='+Stri(pt.x)+' pt.y='+Stri(pt.y)+' f='+Strr(StretchFaktor)+
        ' adr='+IntToStr(Integer(Bitmap)));{}

{  if true
    then
      try
        //Printer.Canvas.Refresh;          //MDA 23.01.2011 wird weiter unten gemacht

        Bitmap.Canvas.Refresh;
        Bitmap.Transparent:=true;  // einiges geändert am 19.01.2009 wg. Blankenship fehlende Grafiken
        Bitmap.IgnorePalette:=true;       //MDA 23.01.2011 Da die Bitmaps nicht zwingend eine Farbpalette von Haus aus mitbringen, wird die Palette hier gesetzt
        Bitmap.Palette:=0;
        Bitmap.TransparentMode:=tmFixed;
        Bitmap.TransparentColor:=clWhite; //MDA 23.01.2011 Normalerweise wird der Hintergrund der Graphic als transparent
                                          //               gesetzt, also sollte es clWhite sein; war: clBlack

        //Bitmap.Transparent:=false;    //MDA 23.01.2011 auskommentiert, weil schon anders gesetzt
        Bitmap.Canvas.CopyMode:=cmSrcCopy;  // nicht cmSrcPaint statt cmSrcCopy ab 3.11.2005 LaDIS

        if Bitmap.PixelFormat<>pf24bit
          then
            begin
              Bitmap.PixelFormat:=pf24bit;  // einfach mal festlegen, wird hier umgewandelt
              GDIFlush;
              //Bitmap.FreeImage; // Zwischenspeicher freigeben
            end;
        //Bitmap.Dormant;
        //Bitmap.FreeImage;

        pic:=TPicture.Create;
        pic.Assign(Bitmap);
        pic.Graphic.Transparent:=true;
        pic.Graphic.Palette:=0;
        //pic.Bitmap.Dormant;
        //pic.Bitmap.FreeImage;
        pic.Bitmap.Palette:=0;
        pic.Bitmap.Transparent:=false; // ? Printer=true, PDF=false !!!
        pic.Bitmap.TransparentMode:=tmFixed;
        pic.Bitmap.TransparentColor:=clWhite; //MDA 23.01.2011 Normalerweise wird der Hintergrund der Graphic als transparent
                                              //              gesetzt, also sollte es clWhite sein; war: clBlack

        Printer.Canvas.Lock;   //MDA 23.01.2011 Sollte hier erfolgen
        //Printer.Canvas.Pen.Color:=clWhite;
        Printer.Canvas.Pen.Color:=clBlack;
        //Printer.Canvas.Pen.Mode:=pmNop;
        Printer.Canvas.Brush.Color:=clWhite;
        Printer.Canvas.CopyMode:=cmSrcCopy;  // zusätzlich 4.11.05
        //Printer.Canvas.Brush.Color:=clWhite; // clBlack;  // geä. 3.11.2005 LaDIS //MDA 23.01.2011 doppelt
        Printer.Canvas.Brush.Style:=bsSolid; // bsSolid;  // hinzugefügt 3.11.2005 LaDIS
        Printer.Canvas.Brush.Bitmap:=nil;
        GDIFlush;  // zusätzlich ab 19.01.09
        //Printer.Canvas.Lock;    //MDA 23.01.2011 hier weg
        //Printer.Canvas.StretchDraw(re,Bitmap);

        //Printer.Canvas.Pixels[0,0]:=clred;
        //Printer.Canvas.Brush.Color:=clBlack; //MDA 23.01.2011 Weiter oben auf clWhite gesetz, daher hier nicht nötig
        Printer.Canvas.Refresh;
        Printer.Canvas.StretchDraw(re,pic.Graphic);

        //Printer.Canvas.Pixels[0,0]:=clred; //White;
        GDIFlush;  // erst am 1.6.2005 entdeckt: sonst kann das Bild fehlen!
        Printer.Canvas.Unlock;
 { z:=0;
  for x:=0 to pic.Bitmap.Width-1 do
    for y:=0 to pic.Bitmap.Height do
      z:=z+pic.Bitmap.Canvas.Pixels[x,y];
  MerkProt('z-sum='+Stri(z)+'  xlen='+stri(pic.Bitmap.Width)+' ylen='+Stri(pic.Bitmap.Height)+
           '  pixform='+Stri(Ord(pic.Bitmap.PixelFormat)));  {}
 {       pic.Free;
      except
        xlen:=GetLastError;
        Messagebox(Application.Handle,PChar(gx('1468:Der Drucker kann ein Bild nicht ausgeben. Fehler:')+IntToStr(xlen)),PChar(gx('1469:Druckausgabe, Bildelement')),0);
        xlen:=0; ylen:=0;
      end
    else //MDA 23.01.2011 wird nie erreicht, weil oben "if true" steht
      try
        Printer.Canvas.Brush.Bitmap:=nil;
        Printer.Canvas.CopyMode:=cmSrcCopy;
        Printer.Canvas.Brush.Color:=clBlack;
        Printer.Canvas.BrushCopy(re,Bitmap,rect(0,0,Bitmap.Width,Bitmap.Height),clBlack);
      finally
    end;
  pt.x:=pt.x+xlen;    //MDA 23.01.2011 Printcursor weitersetzen
  pt.y:=pt.y+ylen;
  Printer.Canvas.PenPos:=pt;
  GDIFlush;  // erst am 1.6.2005 entdeckt: sonst kann das Bild fehlen!
end;

procedure TDruckPage.DruckBildNeu_org(pt : TPoint; StretchFaktor:real; var Bitmap:TBitmap);
var //x,y,z : integer;
    re : TRect;
    pic : TPicture;
    xlen,ylen : integer;
    procedure MerkProt(st:string);
    var fn : string;
        fs : TFilestream;
    begin
      fn:=NormDirVz+gx('1467:GP.TXT');
      if FileExists(fn)=false
        then
          begin
            fs:=TFilestream.Create(fn,fmCreate or fmShareExclusive);
            fs.Free;
          end;
      st:=st+#13#10;
      fs:=TFilestream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
      fs.Position:=fs.Size;
      fs.Write(st[1],Length(st));
      fs.Free;
    end;
begin // wird mit BrushCopy wegen Abwärtskompatibilität durchgeführt. Geht nicht anders!
  //printxy(10,10,inttostr(Printer.PageWidth)+'x'+inttostr(Printer.PageHeight)+' pixpi='+inttostr(pixpi));
  pt.x:=Trunc(pt.x*DeltaX/1000)+RandX;
  pt.y:=Trunc(pt.y*DeltaY/1000)+RandY;
  StretchFaktor:=StretchFaktor*PixPi/600;  // wird auf 600dpi bezogen gesetzt
  if StretchFaktor=0 then StretchFaktor:=1; // Fehler verhindern
  xlen:=Trunc(Bitmap.Width*StretchFaktor);
  ylen:=Trunc(Bitmap.Height*StretchFaktor);
  if (PixPi=98) and (Printer.PageWidth=1679)
    then xlen:=xlen*2; // Fehler der Fritzkarte ausgleichen
  re.Left:=pt.x;
  re.Top :=pt.y;
  re.Right:=pt.x+xlen;
  re.Bottom:=pt.y+ylen;
  {MerkProt('x='+Stri(pt.x)+' y='+Stri(pt.y)+' bm.dx='+Stri(bitmap.Width)+' bm.dy='+Stri(bitmap.Height)+
           '  stretch='+Strr(StretchFaktor)+'  pixform='+Stri(Ord(Bitmap.PixelFormat)));
  z:=0;
  for x:=0 to Bitmap.Width-1 do
    for y:=0 to Bitmap.Height do
      z:=z+Bitmap.Canvas.Pixels[x,y];
  MerkProt('z-sum='+Stri(z)+'  xlen='+stri(xlen)+' ylen='+Stri(ylen)); {}
  {trace('Bild  xl='+Stri(xlen)+' yl='+Stri(ylen)+
        ' pt.x='+Stri(pt.x)+' pt.y='+Stri(pt.y)+' f='+Strr(StretchFaktor)+
        ' adr='+IntToStr(Integer(Bitmap)));{}
  {if true
    then
      try
        Printer.Canvas.Refresh;
        Bitmap.Canvas.Refresh;
        Bitmap.Transparent:=true;  // einiges geändert am 19.01.2009 wg. Blankenship fehlende Grafiken
        Bitmap.IgnorePalette:=true;
        if Bitmap.PixelFormat<>pf24bit
          then
            begin
              Bitmap.PixelFormat:=pf24bit;  // einfach mal festlegen, wird hier umgewandelt
              GDIFlush;
              //Bitmap.FreeImage; // Zwischenspeicher freigeben
            end;
        //Bitmap.Dormant;
        //Bitmap.FreeImage;
        Bitmap.TransparentMode:=tmFixed;
        Bitmap.TransparentColor:=clBlack;
        Bitmap.Transparent:=false;
        Bitmap.Canvas.CopyMode:=cmSrcCopy;  // nicht cmSrcPaint statt cmSrcCopy ab 3.11.2005 LaDIS
        Bitmap.Palette:=0;

        pic:=TPicture.Create;
        pic.Assign(Bitmap);
        pic.Graphic.Transparent:=true;
        pic.Graphic.Palette:=0;
        //pic.Bitmap.Dormant;
        //pic.Bitmap.FreeImage;
        pic.Bitmap.Palette:=0;
        pic.Bitmap.Transparent:=false; // ? Printer=true, PDF=false !!!

        //Printer.Canvas.Pen.Color:=clWhite;
        Printer.Canvas.Pen.Color:=clBlack;
        //Printer.Canvas.Pen.Mode:=pmNop;
        Printer.Canvas.Brush.Color:=clWhite;
        Printer.Canvas.CopyMode:=cmSrcCopy;  // zusätzlich 4.11.05
        Printer.Canvas.Brush.Color:=clWhite; // clBlack;  // geä. 3.11.2005 LaDIS
        Printer.Canvas.Brush.Style:=bsSolid; // bsSolid;  // hinzugefügt 3.11.2005 LaDIS
        Printer.Canvas.Brush.Bitmap:=nil;
        GDIFlush;  // zusätzlich ab 19.01.09
        Printer.Canvas.Lock;
        //Printer.Canvas.StretchDraw(re,Bitmap);

        //Printer.Canvas.Pixels[0,0]:=clred;
        Printer.Canvas.Brush.Color:=clBlack;
        Printer.Canvas.Refresh;
        Printer.Canvas.StretchDraw(re,pic.Graphic);

        //Printer.Canvas.Pixels[0,0]:=clred; //White;
        GDIFlush;  // erst am 1.6.2005 entdeckt: sonst kann das Bild fehlen!
        Printer.Canvas.Unlock;
 { z:=0;
  for x:=0 to pic.Bitmap.Width-1 do
    for y:=0 to pic.Bitmap.Height do
      z:=z+pic.Bitmap.Canvas.Pixels[x,y];
  MerkProt('z-sum='+Stri(z)+'  xlen='+stri(pic.Bitmap.Width)+' ylen='+Stri(pic.Bitmap.Height)+
           '  pixform='+Stri(Ord(pic.Bitmap.PixelFormat)));  {}
{        pic.Free;
      except
        xlen:=GetLastError;
        Messagebox(Application.Handle,PChar(gx('1468:Der Drucker kann ein Bild nicht ausgeben. Fehler:')+IntToStr(xlen)),PChar(gx('1469:Druckausgabe, Bildelement')),0);
        xlen:=0; ylen:=0;
      end
    else
      try
        Printer.Canvas.Brush.Bitmap:=nil;
        Printer.Canvas.CopyMode:=cmSrcCopy;
        Printer.Canvas.Brush.Color:=clBlack;
        Printer.Canvas.BrushCopy(re,Bitmap,rect(0,0,Bitmap.Width,Bitmap.Height),clBlack);
      finally
      end;
  pt.x:=pt.x+xlen;
  pt.y:=pt.y+ylen;
  Printer.Canvas.PenPos:=pt;
  GDIFlush;  // erst am 1.6.2005 entdeckt: sonst kann das Bild fehlen!
end;
}

end.
