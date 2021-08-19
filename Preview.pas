{ Preview.pas : ISEB E. Suhling, Birkenweg 10a, 27721 Ritterhude, 04292/819155
                Beginn : 15.08.1999
                Stand  : 22.06.2000
                Neues Druckersystem mit den Units
                  - Druck1        Schnittstelle für Programme, merken im Stream
                  - DruckDia      Dialog-Abfrage und Aufruf DruPage oder Preview
                  - DruPage       eigentlicher Druck auf Drucker
                  - Preview       für Vorschau auf Bildschirm
                druckt ohne Abstürze, ganz variabel und schnell ! }

unit Preview;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls,   Clipbrd, ComCtrls, DruPage, Buttons, DruckDia,
  Menus, Typen;

type
  //  TCallProc = procedure (Sender:TObject);
  TCallProc = ^TMethod;
  TPrev = class(TForm)
    DrButton: TButton;
    ImageV: TImage;
    Label1: TLabel;
    Druckbox: TScrollBox;
    Bevel1: TBevel;
    UebersichtBox: TCheckBox;
    OkButton: TButton;
    LeftButton: TSpeedButton;
    RightButton: TSpeedButton;
    LeftTabButton: TSpeedButton;
    RightTabButton: TSpeedButton;
    PopupMenu1: TPopupMenu;
    DieseSeiteausdrucken1: TMenuItem;
    N1Seiteaufsuchen1: TMenuItem;
    nchsteSeite1: TMenuItem;
    vorhergehendeSeite1: TMenuItem;
    letzteSeite1: TMenuItem;
    N1: TMenuItem;
    N2: TMenuItem;
    Beenden1: TMenuItem;
    PopExternHinzu: TMenuItem;
    N3: TMenuItem;
    PopExternLoeschen: TMenuItem;
    procedure PixelEinstellung(Format : integer);
    procedure Darstellung;
    procedure FormCreate(Sender: TObject);
    procedure UebersichtBoxClick(Sender: TObject);
    procedure DrButtonClick(Sender: TObject);
    procedure AnzeigeSeite(Seite:integer);
    procedure OkButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure LeftButtonClick(Sender: TObject);
    procedure RightButtonClick(Sender: TObject);
    procedure LeftTabButtonClick(Sender: TObject);
    procedure RightTabButtonClick(Sender: TObject);
    procedure KeyInControl(InArt : integer; var control:integer);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure PopExternHinzuClick(Sender: TObject);
    procedure PopExternLoeschenClick(Sender: TObject);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState;
                             WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
  private
    { Private-Deklarationen }
    IsSeiteNr : integer;
    FSize,FColor,BColor : integer;
    FSeitenFormat : Integer;
    FStyle: TFontStyles;
    FName: string;
    MaxX,Maxy,MaxCols,MaxLines,DeltaX,DeltaY,RandX,RandY : integer;
    XOffset,YOffset : integer; // zur Feinjustierung, nur im Druck notwendig
    Stauchfaktor : integer;
    VMerkeKeyDown : record
                        Sender  : TObject;
                        Key     : word;
                        Shift   : TShiftState;
                        Control : integer;
                    end;

    function  GetFarbe (Farbwert:integer) : integer;
    procedure DrawBackground(VonPixX,VonPixY,PixWidth,PixHeight,BackgroundFarbByte : integer);
    function  BerechnePixX(CharPosX:integer) : integer;
    function  BerechnePixY(CharPosY:integer) : integer;
    procedure GotoPixXY(x,y:integer);
    procedure Printxy(x,y:integer; st:astring);
    procedure PrintxyR(x,y:integer; st:astring);
    procedure DrawXY(VonX,VonY,NachX,NachY,Dick,Farbe,Art : integer);
    procedure RahmenXY(Left,Top,Right,Bottom,Dick,Farbe,Art : integer);
    procedure RechteckXY(Left,Top,Right,Bottom,Farbe : integer);
    procedure Underline(Left,Top,dx,Dick,Farbe,Art : integer);
    procedure DruckBild(pt : TPoint; StretchFaktor:real; Bitmap:TBitmap);
    procedure InitPage(Seitenformat:integer; Schrift: astring);
  public
    { Public-Deklarationen }
    SeiteNr,MaxSeiten,AnzahlKopien,DruckerNummer : integer;
    ArchivierungsDoppel : boolean;
    Titel : astring;
    FileName : string;
    //VStream : TMemoryStream;
    VStream : TFileStream;
    PleaseFree : boolean;  // T=beim schließen bitte freigeben, F=nur verstecken
    //PtrToParentSeiteNr : ^integer;
    //ParentWunschSeite  : ^integer;
    LfdSpeicherNr : integer;
    ParentHandle : hwnd;
    procedure InitPageEx();
  end;


implementation

uses Sonstig, Printers, Calls;
{$R *.DFM}

function TPrev.GetFarbe (Farbwert:integer) : integer;
begin
  if (Farbwert and $ff000000)<>0
    then Result:=Farbwert and $00ffffff    // Original-Farbe, neu ab 06.06.05
    else
  case Farbwert of
     0 : Result:=clBlack;
     1 : Result:=clGray;
     2 : Result:=clRed;
     3 : Result:=$008F0000;
     4 : Result:=$00a0a0a0;
     5 : Result:=$00808080;
     6 : Result:=$00d0d0d0;
     7 : Result:=$00e8e8e8;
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

function TPrev.BerechnePixX(CharPosX:integer) : integer;
begin
  Result:=(CharPosX-1)*DeltaX+RandX;
end;

function TPrev.BerechnePixY(CharPosY:integer) : integer;
begin
  Result:=(CharPosY-1)*DeltaY+RandY;
end;

procedure TPrev.KeyInControl(InArt : integer; var control:integer);
  var key:word;
      ShiftState:TShiftState;
  begin
    Key:=VMerkeKeyDown.key;  // vorher bei OnKeyDown gemerkt
    ShiftState:=VMerkeKeyDown.shift;
    control:=0;
    case InArt of
     0..6 : begin   // für alle normalen Eingabefelder
           if key=38 then control:=8;   //als Cursor up merken
           if key=40 then control:=2;   //als Cursor dn merken
           if key=36 then control:=7;   //home
           if key=35 then control:=1;   //ende
           if key=33 then control:=9;   //pg up
           if key=34 then control:=3;   //pg dn
           if key=13 then control:=13;  //Enter
         end;
     9 : begin   // für Grid-Auswahlfelder
           if key=33 then control:=9;   //pg up
           if key=34 then control:=3;   //pg dn
           if key=13 then control:=13;  //Enter
           if key=45 then control:=12;  //Einfügen-Taste
           if key=46 then control:=11;  //Entfernen-Taste
         end;
    end;
    if key=27 then control:=27;    //ESC, gilt immer
    if key=112 then control:=201;  //F1-Taste
    if key=113 then control:=202;  //F2-Taste
    if key=114 then control:=203;  //F3-Taste
    if key=115 then control:=204;  //F4-Taste
    if key=116 then control:=205;  //F5-Taste
    if key=117 then control:=206;  //F6-Taste
    if key=118 then control:=207;  //F7-Taste
    if key=119 then control:=208;  //F8-Taste
    if key=120 then control:=209;  //F9-Taste
    if key=121 then control:=210;  //F10-Taste
    if key=122 then control:=311;  //F11-Taste  = Drucken
    if key=123 then control:=312;  //F12-Taste
    case control of
     201..210 :
        begin
          if ShiftState=[ssShift] then control:=control+10; //mit Shift-Taste
          if ShiftState=[ssCtrl]  then control:=control+20; //mit Strg-Taste
          if ShiftState=[ssAlt]   then control:=control+30; //mit Alt-Taste
        end;
     311..312 :
        begin
          if ShiftState=[ssShift] then control:=control+10; //mit Shift-Taste
          if ShiftState=[ssCtrl]  then control:=control+20; //mit Strg-Taste
          if ShiftState=[ssAlt]   then control:=control+30; //mit Alt-Taste
        end;
     1..27 :
        begin
          if ShiftState=[ssShift] then control:=control+100; //mit Shift-Taste
          if ShiftState=[ssCtrl]  then control:=control+120; //mit Strg-Taste
          if ShiftState=[ssCtrl,ssAlt] then control:=control+140; //mit Alt+Ctrl
        end;
    end;
    VMerkeKeyDown.Control:=control;   // merken für den Folge-Aufruf
  end;

procedure TPrev.Checkinput(Sender: TObject; Control:integer); // Spezialanpassung
begin
  case control of
   13 : begin
          if Sender=DrButton then DrButtonClick(Sender);
          if Sender=OkButton then OkButtonClick(Sender);
        end;
    202,
    213 : LeftTabButtonClick(Sender);
    203 : LeftButtonClick(Sender);
    204 : RightButtonClick(Sender);
    214 : RightTabButtonClick(Sender);
      3 : Druckbox.VertScrollBar.Position:=Druckbox.VertScrollBar.Position+300;
      9 : Druckbox.VertScrollBar.Position:=Druckbox.VertScrollBar.Position-300;
      1 : Druckbox.VertScrollBar.Position:=ImageV.Height-Druckbox.Height+10;
      7 : Druckbox.VertScrollBar.Position:=0;
    210,
     27,
    220 : OkButtonClick(Sender);
  end;
end;

procedure TPrev.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  VMerkeKeyDown.Key:=Key;
  VMerkeKeyDown.Shift:=Shift;
  VMerkeKeyDown.Sender:=Sender;
  VMerkeKeyDown.Control:=0;      // zunächst auf Null setzen
  KeyinControl(0,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;


procedure TPrev.Darstellung;
begin
  Druckbox.Left:=8;
  Druckbox.Top:=40;
  Druckbox.Width:=ImageV.Picture.Bitmap.Width+30; // 30
  Druckbox.Height:=ImageV.Picture.Bitmap.Height+30;
  LeftTabButton.Visible:=true;
  LeftButton.Visible:=true;
  RightButton.Visible:=true;
  RightTabButton.Visible:=true;
  ImageV.Stretch:=false;
  if Druckbox.Width>Screen.Width-36
    then Druckbox.Width:=Screen.Width-36;
  if Druckbox.Height>Screen.Height-120
    then Druckbox.Height:=Screen.Height-120;
  Druckbox.HorzScrollBar.Range:=ImageV.Picture.Bitmap.Width;  //+30;
  Druckbox.VertScrollBar.Range:=ImageV.Picture.Bitmap.Height; //+30;
  Self.Width:=Druckbox.Width+18;
  Self.Height:=Druckbox.Height+72;
  if Self.Width<550 then Self.Width:=550;
  if Self.Height<50 then Self.Height:=50;
  if Druckbox.Visible=false then Self.Height:=62;
  Bevel1.Width:=Self.Width-9;
  OkButton.Left:=Self.Width-20-OkButton.Width;
  RightTabButton.Left:=Self.Width-150;
  RightButton.Left:=Self.Width-180;
  LeftButton.Left:=Self.Width-210;
  LeftTabButton.Left:=Self.Width-240;
  Self.Caption:=Titel+gx('2416: Seite ')+IntToStr(SeiteNr)+gx('2417: von ')+IntToStr(MaxSeiten);
end;

procedure TPrev.PixelEinstellung(Format : integer);
var i,x,y : integer;
    st : string;
begin
  Stauchfaktor:=4;
  if UebersichtBox.Checked
    then Stauchfaktor:=6;   // 1,5 fache Größe darstellen
  case Format of
    1,
   17 : begin MaxCols:=80;  MaxLines:=68;  RandX:=0;  FSize:=12; end;
    2 : begin MaxCols:=96;  MaxLines:=72;  RandX:=8;  FSize:=10; end;
    3 : begin MaxCols:=132; MaxLines:=80;  RandX:=0;  FSize:=7;  end;
    4 : begin MaxCols:=192; MaxLines:=130; RandX:=16; FSize:=5;  end;
    5 : begin MaxCols:=96;  MaxLines:=72;  RandX:=1;  FSize:=10; end;
    6 : begin MaxCols:=120; MaxLines:=102; RandX:=6;  FSize:=8;  end; // LSt-Form
    7 : begin MaxCols:=132; MaxLines:=102; RandX:=8;  FSize:=7;  end;
    8,
   19 : begin MaxCols:=96;  MaxLines:=74;  RandX:=1;  FSize:=10; end;
   18 : begin MaxCols:=125; MaxLines:=49;  RandX:=0;  FSize:=7;  end; // CSL-LSt-Karte, Nadel
   33 : begin MaxCols:=118; MaxLines:=46;  RandX:=0;  FSize:=12; end;
   34 : begin MaxCols:=132; MaxLines:=48;  RandX:=8;  FSize:=10; end;
   35 : begin MaxCols:=198; MaxLines:=58;  RandX:=0;  FSize:=7;  end;  // J-Loko
   36 : begin MaxCols:=280; MaxLines:=100; RandX:=0;  FSize:=6;  end;
   37 : begin MaxCols:=168; MaxLines:=70;  RandX:=0;  FSize:=8;  end;
   38 : begin MaxCols:=193; MaxLines:=57;  RandX:=0;  FSize:=7;  end;
   39 : begin MaxCols:=198; MaxLines:=48;  RandX:=0;  FSize:=7;  end; // LStKarte
   40 : begin MaxCols:=198; MaxLines:=72;  RandX:=0;  FSize:=7;  end; // DEÜV+normal
   else begin MaxCols:=80;  MaxLines:=68;  RandX:=0;  FSize:=12; end;
  end;
  ImageV.Canvas.Font.Name:='Courier New';
  ImageV.Canvas.Font.Size:=FSize*Stauchfaktor div 4;
  ImageV.Canvas.Font.Style:=[fsUnderline];
  st:='';
  for i:=1 to MaxCols do st:=st+'0';
  Application.ProcessMessages;
  x:=ImageV.Canvas.TextWidth(st)+1;
  y:=ImageV.Canvas.TextHeight(st)*MaxLines+2;
  ImageV.Picture.Bitmap.Width:=x;
  ImageV.Picture.Bitmap.Height:=y;
  Darstellung;             // zeigt die Grafik an, als Übersicht oder 1:1
end;

procedure TPrev.InitPageEx();
begin
  InitPage(FSeitenFormat,'');
end;

procedure TPrev.InitPage(Seitenformat:integer; Schrift: astring);
var i : integer;
begin
  MaxLines:=72;
  MaxCols:=80;
  FName:='Courier New';
  if Length(Schrift)>0
    then
      with Screen.Fonts do
        for i:=0 to Count-1 do
          if pos(UpperCase(Schrift),UpperCase(Strings[i]))>0
            then FName:=Strings[i];
  PixelEinstellung(Seitenformat);
  MaxX:=ImageV.Picture.Bitmap.Width;
  MaxY:=ImageV.Picture.Bitmap.Height;
  FStyle:=[];
  FColor:=0;
  BColor:=0;
  RandY:=0; //MaxX:=MaxX-RandX; RandX:=0;
  DeltaX:=MaxX div MaxCols;
  DeltaY:=MaxY div MaxLines;
  RandX:=RandX*DeltaX;
  RandY:=RandY*DeltaY;
  ImageV.Canvas.Font.Name:=FName;
  ImageV.Canvas.Font.Size:=FSize*Stauchfaktor div 4;
{ Label1.Caption:=inttostr(Maxx)+'x'+inttostr(maxy)+'  FSize='+inttostr(fsize)+
   ', dx='+inttostr(deltax)+', dy='+inttostr(deltay); }
{ImageV.Canvas.TextOut(1,150,'maxx='+inttostr(maxx)+', maxy='+inttostr(maxy)+
  ', dx='+inttostr(deltax)+', dy='+inttostr(deltay)+
  ', t(10)='+inttostr(ImageV.Canvas.textwidth('          ')));}
end;

procedure TPrev.DrawBackground(VonPixX,VonPixY,PixWidth,PixHeight,BackgroundFarbByte : integer);
var Rect : TRect;
begin
  with ImageV.Canvas do
    try
      if (BackgroundFarbByte and $ff000000)<>0
        then Brush.Color:=GetFarbe(BackgroundFarbByte)
        else
      if (BackgroundFarbByte and $7f)=0
        then Brush.Color:=clWhite
        else Brush.Color:=GetFarbe(BackgroundFarbByte and $7f);
      Brush.Style:=bsSolid;
      Rect.Left:=VonPixX;
      Rect.Top:=VonPixY;
      Rect.Right:=VonPixX+PixWidth+1;    // fillrect läßt letztes Pixel weg
      Rect.Bottom:=VonPixY+PixHeight+1;
      FillRect(Rect);
    finally
    end;
end;

procedure TPrev.GotoPixXY(x,y:integer);
var pt : TPoint;
begin
  with ImageV.Canvas do
    try
      pt:=PenPos;
      if x<>-1 then pt.x:=Trunc(x*DeltaX/1000+0.1)+RandX;
      if y<>-1 then pt.y:=Trunc(y*DeltaY/1000+0.1)+RandY;
      PenPos:=pt;
    finally
    end;
end;

procedure TPrev.Printxy(x,y:integer; st:astring);
begin
  with ImageV.Canvas do
    try
      if x=-1 then x:=PenPos.x else x:=BerechnePixX(x);
      if y=-1 then y:=PenPos.y else y:=BerechnePixY(y);
      Font.Name:=FName;
      Font.Style:=FStyle;
      Font.Color:=GetFarbe(FColor);  // neu ab 25.09.2000
      Font.Charset:= Ansi_CHARSET ;	// ANSI_CHARSET  OEM_Charset;
      Font.Height:=trunc(FSize*Stauchfaktor/4*Font.PixelsPerInch*1.33333/288);
      case BColor shr 24 of
       0 : begin
             if (BColor>0) and (BColor<=$7f)
               then DrawBackground(x,y,TextWidth(st),DeltaY,BColor);
             if (BColor and $80)>0
               then DrawBackground(x,y,TextWidth(st),TextHeight(st),BColor);
             if (BColor and $100)>0
               then
                 begin
                   DrawBackground(x,y,80*DeltaX,DeltaY,BColor);
                   BColor:=0;
                 end;
           end;
       1 : begin
             DrawBackground(x,y,TextWidth(st),DeltaY,BColor);
           end;
       2 : begin
             DrawBackground(x,y,TextWidth(st),TextHeight(st),BColor);
           end;
       3 : begin
             DrawBackground(x,y,80*DeltaX,DeltaY,BColor);
             BColor:=0;
           end;
      end;
      Brush.Color:=clWhite;
      Brush.Style:=bsClear;     // ohne die Hintergrundfarbe zu verändern
      TextOut(x,y,st);
    finally
    end;
end;

procedure TPrev.PrintxyR(x,y:integer; st:astring);
var w : integer;
begin
  with ImageV.Canvas do
    try
      if x=-1 then x:=PenPos.x else x:=BerechnePixX(x+1)-2;
      if y=-1 then y:=PenPos.y else y:=BerechnePixY(y);
      Font.Style:=FStyle;
      Font.Name:=FName;
      Font.Color:=GetFarbe(FColor);  // neu ab 25.09.2000
      Font.Charset:= ANSI_CHARSET;
      Font.Height:=trunc(FSize*Stauchfaktor/4*Font.PixelsPerInch*1.33333/288);
      w:=TextWidth(st);      // x -Pixel des Textes bestimmen
      x:=x-w;
      if (BColor>0) and (BColor<=$7f)
        then DrawBackground(x,y,TextWidth(st),DeltaY,BColor);
      if (BColor and $80)>0
        then DrawBackground(x,y,TextWidth(st),TextHeight(st),BColor);
      if (BColor and $100)>0
        then
          begin
            DrawBackground(x,y,80*DeltaX,DeltaY,BColor);
            BColor:=0;
          end;
      Brush.Color:=clWhite;
      Brush.Style:=bsClear;     // ohne die Hintergrundfarbe zu verändern
      TextOut(x,y,st);
    finally
    end;
end;

procedure TPrev.DrawXY(VonX,VonY,NachX,NachY,Dick,Farbe,Art : integer);
var x,y : integer;
begin
  with ImageV.Canvas do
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
      Pen.Width:=(Dick div 5)+1;
      if VonX=-1 then x:=PenPos.x else x:=BerechnePixX(VonX)+4;
      if VonY=-1 then y:=PenPos.y else y:=BerechnePixY(VonY)+4;
      MoveTo(x,y);
      LineTo(BerechnePixX(NachX)+4,BerechnePixY(NachY)+4);
    finally
    end;
end;

procedure TPrev.RahmenXY(Left,Top,Right,Bottom,Dick,Farbe,Art : integer);
begin
  with ImageV.Canvas do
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
      Pen.Width:=(Dick div 5)+1;
      MoveTo(BerechnePixX(Left)      ,BerechnePixY(Top));
      LineTo(BerechnePixX(Left)      ,BerechnePixY(Bottom+1)-1);
      LineTo(BerechnePixX(Right+1)-1 ,BerechnePixY(Bottom+1)-1);
      LineTo(BerechnePixX(Right+1)-1 ,BerechnePixY(Top));
      LineTo(BerechnePixX(Left)      ,BerechnePixY(Top));
    finally
    end;
end;

procedure TPrev.RechteckXY(Left,Top,Right,Bottom,Farbe : integer);
var Rect : TRect;
begin
  with ImageV.Canvas do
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

procedure TPrev.Underline(Left,Top,dx,Dick,Farbe,Art : integer);
var pt : TPoint;
begin
  with ImageV.Canvas do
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
      MoveTo(pt.x,pt.y+DeltaY+1);
      LineTo(pt.x+dx*DeltaX  ,pt.y+DeltaY+1);
      if (Art and $10)>0
        then
          begin
            MoveTo(pt.x,pt.y+DeltaY+3);
            LineTo(pt.x+dx*DeltaX  ,pt.y+DeltaY+3);
          end;
      MoveTo(pt.x,pt.y);
    finally
    end;
end;

procedure TPrev.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  FSize:=10*Stauchfaktor div 4;
  FStyle:=[];
  FName:='Courier New';
  Label1.Caption:='';
  Self.Width:=Screen.Width;
  Self.Height:=80;
  Self.Top:=0;
  Self.Left:=0;
  Bevel1.Top:=0;
  Bevel1.Left:=0;
  Bevel1.Height:=38;
  Bevel1.Width:=Self.Width-8;
  AnzahlKopien:=1;
  Titel:='';
end;

procedure TPrev.UebersichtBoxClick(Sender: TObject);
begin
  PostMessage(ParentHandle,WM_USER+1,5,0);   // Zoom umschalten
end;

procedure TPrev.OkButtonClick(Sender: TObject);
begin
  if DrButton.Enabled
    then Close;
end;

procedure TPrev.DrButtonClick(Sender: TObject);
var i : integer;
    vz : string;
    DruckPage : TDruckPage;
begin
  DrButton.Enabled:=false;
  Application.ProcessMessages;
  vz:=GetCurrentDir;             // aktuelles LW+Verzeichnis merken
  try
    if ArchivierungsDoppel and (Length(Strip(WFix.DruckerAnschluss[3]))>0)
    then  // Archivierungssystem ist angeschlossen
      begin
        i:=Printer.PrinterIndex;
        Sonstig.SetPrinterNr(3);      // steht in Sonstig.pas zur Drucker-Auswahl
        DruckPage:=TDruckPage.Create;
        DruckPage.Titel:=Titel;
        DruckPage.Ausdruck(FileName,SeiteNr,SeiteNr,true,AnzahlKopien);
        DruckPage.Free;
        try
          Printer.PrinterIndex:=i;  // wieder auf vorherigen Drucker schalten
          except
          trace(gx('2418:Probleme mit dem Drucker ')+Stri(i));
          Printer.PrinterIndex:=-1;
        end;
      end;
  //Sonstig.SetPrinterNr(DruckerNummer); nicht nochmals einstellen, könnte umgestellt worden sein
    DruckPage:=TDruckPage.Create;
    DruckPage.Titel:=Titel;
    DruckPage.Ausdruck(FileName,SeiteNr,SeiteNr,true,AnzahlKopien);
    DruckPage.Free;
  finally
    DrButton.Enabled:=true;
  end;
  if GetCurrentDir<>vz
    then SetCurrentDir(vz);      // zurückschalten auf ehemaliges LW+Verzeichnis
end;

procedure TPrev.DruckBild(pt : TPoint; StretchFaktor:real; Bitmap:TBitmap);
var re : TRect;
    xlen,ylen : integer;
begin
  pt.x:=Trunc(pt.x*DeltaX/1000)+RandX;
  pt.y:=Trunc(pt.y*DeltaY/1000)+RandY;
  xlen:=Trunc(Bitmap.Width*StretchFaktor*Stauchfaktor/4/6);
  ylen:=Trunc(Bitmap.Height*StretchFaktor*Stauchfaktor/4/6);
  re.Left:=pt.x;
  re.Top:=pt.y;
  re.Right:=pt.x+xlen;
  re.Bottom:=pt.y+ylen;
  ImageV.Canvas.CopyMode:=cmSrcCopy;
  try
    ImageV.Canvas.StretchDraw(re,Bitmap);
  finally
    GDIFlush;  // erst am 1.6.2005 entdeckt: sonst kann das Bild fehlen!
  end;
end;

procedure TPrev.AnzeigeSeite(Seite:integer);
var i,k,mx,pp,co : integer;
    r : real;
    pt : TPoint;
    rect : TRect;
    b : byte;
    w,wo : smallint;
    st : ansistring;
    Bitmap : TBitmap;
    ms : TMemorystream;
begin
  IsSeiteNr:=Seite;
  with VStream do
    begin
      Seek(0,0);
      ReadBuffer(mx,SizeOf(mx));
      Label1.Caption:=gx('2419:Seite ')+IntToStr(Seite)+gx('2420: von ')+IntToStr(mx)+gx('2421: Seiten');
      if Seite>mx then exit;   // Fehler: Seite gibt es nicht
      i:=0;
      pp:=VStream.Position; k:=0;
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
      if mx>Size then exit;   // Datenschrott, Programmierfehler
      ReadBuffer(b,1);
      ReadBuffer(XOffset,4);
      ReadBuffer(YOffset,4);
      FSeitenFormat := b;
      InitPage(b,'');
      while VStream.Position<mx do
        begin
          ReadBuffer(b,1);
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
                    ReadBuffer(w,SizeOf(w));
                    if w>=0 then FColor:=w;
                    ReadBuffer(w,SizeOf(w));
                    if w>=0 then BColor:=w;
                    ReadBuffer(i,SizeOf(i));
                    if i>0
                      then
                        begin
                          SetLength(st,i);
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
                          BColor:=0;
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
            $09 : begin  // Schriftart setzen
                    ReadBuffer(b,1);
                    if (b and 1)>0 then FStyle:=FStyle + [fsBold];
                    if (b and 2)>0 then FStyle:=FStyle + [fsUnderline];
                    if (b and 4)>0 then FStyle:=FStyle + [fsItalic];
                    ReadBuffer(b,1);
                    if (b and 1)>0 then FStyle:=FStyle - [fsBold];
                    if (b and 2)>0 then FStyle:=FStyle - [fsUnderline];
                    if (b and 4)>0 then FStyle:=FStyle - [fsItalic];
                  end;
            $0a : begin  // Unterstreichen von-bis
                    ReadBuffer(Rect,SizeOf(Rect));
                    ReadBuffer(w,SizeOf(w));
                    ReadBuffer(wo,SizeOf(wo));
                    ReadBuffer(b,SizeOf(b));
                    Underline(Rect.Left,Rect.Top,Rect.Right,w,wo,b);
                  end;
            $0b : begin  // Bitmap als Bild zeichnen
                    ReadBuffer(pt,SizeOf(pt));
                    ReadBuffer(r,SizeOf(r));
                    Bitmap:=TBitmap.Create;
                    Bitmap.LoadFromStream(VStream);
                    DruckBild(pt,r,Bitmap);
                    Bitmap.Free;
                  end;
            $0c : begin  // neu ab 1.6.05 LaDIS-PDF Bitmap als Bild zeichnen
                    ReadBuffer(pt,SizeOf(pt));
                    ReadBuffer(r,SizeOf(r));

                    Bitmap:=TBitmap.Create;
                    //Bitmap.LoadFromStream(VStream);

                    ReadBuffer(i,SizeOf(i));
                    ms:=TMemorystream.Create;
                    ms.CopyFrom(VStream,i);
                    if i<>ms.Size
                      then ;
                    ms.Position:=0;
                    Bitmap.LoadFromStream(ms);
                    //ms.SaveToFile('Bildv'+IntToStr(i)); ausgebaut 18.11.07
                    ms.Free;
                    if (Bitmap.Width=0) or (Bitmap.Height=0) then;

                    DruckBild(pt,r,Bitmap);
                    Bitmap.Free;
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
                    if Position<>mx
                      then Label1.Caption:=gx('2422:Fehler: Ende der Seite falsch');
                    Darstellung;
                    Seek(mx,0);    // auf jeden Fall beenden
                  end;
          end;
        end;
    end;
end;

procedure TPrev.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if DrButton.Enabled=false then begin Action:=caNone; exit; end;
  if PleaseFree
    then
      begin
        //PtrToParentSeiteNr^:=0;
        Action:=caFree;
        PostMessage(ParentHandle,WM_USER+1,255,LfdSpeicherNr);  // "ich schließe Fenster"
      end
    else Action:=caHide;
end;

procedure TPrev.LeftButtonClick(Sender: TObject);
begin
  PostMessage(ParentHandle,WM_USER+1,4,0);
end;

procedure TPrev.RightButtonClick(Sender: TObject);
begin
  PostMessage(ParentHandle,WM_USER+1,3,0);
end;

procedure TPrev.LeftTabButtonClick(Sender: TObject);
begin
  PostMessage(ParentHandle,WM_USER+1,2,0); // Problem: kommt anschließend wieder hier zurück, ist aber zu
end;

procedure TPrev.RightTabButtonClick(Sender: TObject);
begin
  PostMessage(ParentHandle,WM_USER+1,1,0);
end;

procedure TPrev.PopExternHinzuClick(Sender: TObject);
var i,pp,mx,k,Seite : integer;
    //fOut : file;
    fs : TFileStream;
    Buf : array [1..10240] of byte;
begin
  Seite:=IsSeiteNr;
  with VStream do
    begin
      Seek(0,0);
      ReadBuffer(mx,SizeOf(mx));
      if Seite>mx then exit;   // Fehler: Seite gibt es nicht
      i:=0;
      pp:=VStream.Position; k:=0;
      while i<Seite do
        begin
          pp:=pp+k;
          if pp>Size then exit;
          i:=i+1;
          Seek(pp,0);
          ReadBuffer(k,SizeOf(k));   // Seite ist k Bytes lang
          if k<0 then exit;          // Datenschrott
        end;
      mx:=pp+k;                      // bis zum Byte vorher geht diese Seite
      if mx>Size then exit;          // Datenschrott, Programmierfehler
    end;

  if FileExists('PRINTEMP.PES')=false   //##
    then
      begin
        fs:=TFileStream.Create('PRINTEMP.PES',fmCreate or fmShareExclusive); //##
        i:=0;
        fs.Write(i,Sizeof(i));
        fs.Free;
      end;
  fs:=TFileStream.Create('PRINTEMP.PES',fmOpenReadWrite or fmShareDenyWrite); //##
  fs.Position:=fs.Size;
  while pp<mx do
    begin
      i:=mx-pp; if i>Sizeof(Buf) then i:=Sizeof(Buf);
      VStream.Seek(pp,0);
      VStream.ReadBuffer(Buf,i);
      fs.Write(Buf,i);
      pp:=pp+i;
    end;
  fs.Position:=0;
  fs.Read(mx,SizeOf(mx));
  mx:=mx+1;  // Seitenzahl hinzurechnen
  fs.Position:=0;
  fs.Write(mx,SizeOf(mx));
  fs.Free;

  {
  AssignFile(fOut,'PRINTEMP.PES');
  Reset(fOut,1);
  Seek(fOut,FileSize(fOut));

  while pp<mx do
        begin
          i:=mx-pp; if i>Sizeof(Buf) then i:=Sizeof(Buf);
          VStream.Seek(pp,0);
          VStream.ReadBuffer(Buf,i);
          BlockWrite(fOut,Buf,i);
          pp:=pp+i;
        end;
  Seek(fOut,0);
  BlockRead(fOut,mx,SizeOf(mx));
  mx:=mx+1;  // Seitenzahl hinzurechnen
  Seek(fOut,0);
  BlockWrite(fOut,mx,SizeOf(mx));
  CloseFile(fOut);}
end;

procedure TPrev.PopExternLoeschenClick(Sender: TObject);
begin
  if FileExists('PRINTEMP.PES')       //##
    then DeleteFile('PRINTEMP.PES');  //##
end;

procedure TPrev.FormMouseWheel(Sender: TObject; Shift: TShiftState;
                               WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  if WheelDelta<0
    then Druckbox.VertScrollBar.Position:=Druckbox.VertScrollBar.Position+30
    else Druckbox.VertScrollBar.Position:=Druckbox.VertScrollBar.Position-30;
  Handled:=true;
end;

end.
