unit Handbuch;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls;

type
  THandbuchEingabe = class(TForm)
    EndButton: TButton;
    FettEinButton: TButton;
    FettAusButton: TButton;
    ItalicEinButton: TButton;
    ItalicAusButton: TButton;
    DruckButton: TButton;
    UnterEinButton: TButton;
    UnterAusButton: TButton;
    SaveButton: TButton;
    BildButton: TButton;
    Memo: TMemo;
    XOffset: TEdit;
    Label1: TLabel;
    YOffset: TEdit;
    Label2: TLabel;
    GrossButton: TButton;
    Label3: TLabel;
    DateiName: TEdit;
    LoadButton: TButton;
    procedure EndButtonClick(Sender: TObject);
    procedure DruckButtonClick(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure BildButtonClick(Sender: TObject);
    procedure FettEinButtonClick(Sender: TObject);
    procedure FettAusButtonClick(Sender: TObject);
    procedure ItalicEinButtonClick(Sender: TObject);
    procedure ItalicAusButtonClick(Sender: TObject);
    procedure UnterEinButtonClick(Sender: TObject);
    procedure UnterAusButtonClick(Sender: TObject);
    procedure GrossButtonClick(Sender: TObject);
    procedure LoadButtonClick(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;


implementation

{$R *.DFM}

uses Sonstig,Calls, Druck1, Funktion;

procedure THandbuchEingabe.EndButtonClick(Sender: TObject);
begin
  SaveButtonClick(nil);
  Close;
end;

procedure THandbuchEingabe.DruckButtonClick(Sender: TObject);
var i,k,KopfY,FussY : integer;
    st,sh,ps : string;
    KopfStr,FussStr : string;
    Drucker : TDru;
    Bitmap : TBitmap;
    procedure BitmapStretchen(bm:TBitmap; Faktor:real);
    var bm2:TBitmap;
    begin
      bm2:=TBitmap.Create;
      bm2.Width:=Trunc(bm.Width*Faktor);
      bm2.Height:=Trunc(bm.Height*Faktor);
      bm2.Canvas.CopyRect(rect(0,0,bm2.width,bm2.height),
                          bm.Canvas,
                          rect(0,0,bm.width,bm.height));
      bm.Width:=bm2.Width;
      bm.Height:=bm2.Height;
      bm.Canvas.CopyRect(rect(0,0,bm2.width,bm2.height),
                         bm2.Canvas,
                         rect(0,0,bm2.width,bm2.height));
      bm2.Free;
    end;
    procedure Seitenabschluss;
    var i : integer;
    begin
      with Drucker do
        begin
          if (Length(KopfStr)>0) or (Length(FussStr)>0)
            then SetSchrift(36,0,0,'');
          if Length(KopfStr)>0
            then
              begin
                RahmenXY(0,KopfY,53,KopfY,1,0,0);
                i:=Pos('#',KopfStr);
                if i>0
                  then
                    begin
                      PrintXYR(53,KopfY,'Seite '+Stri(PrintPageNr)+' ');
                    end
                  else i:=Length(KopfStr)+1;
                PrintXY(1,KopfY,Copy(KopfStr,1,i-1));
              end;
          if Length(FussStr)>0
            then
              begin
                RahmenXY(0,FussY,53,FussY,1,0,0);
                PrintXY(1,FussY,FussStr);
              end;
          PrintNewpage;
        end;
    end;
    procedure Analysiere(sh:string);
    var i : integer;
        r,rx,ry,Faktor : real;
        st : string;
    begin
      with Drucker do
        begin
          if Length(ps)>0 then begin PrintWord(ps); ps:=''; end;
          if sh='B+' then begin SetStyle( 1,0,0); exit; end;
          if sh='B-' then begin SetStyle(-1,0,0); exit; end;
          if sh='U+' then begin SetStyle(0, 1,0); exit; end;
          if sh='U-' then begin SetStyle(0,-1,0); exit; end;
          if sh='I+' then begin SetStyle(0,0, 1); exit; end;
          if sh='I-' then begin SetStyle(0,0,-1); exit; end;
          if sh='PAGE'
            then
              begin
                Seitenabschluss;
                StartPage(34,0,0);
                SetSchrift(40,0,0,'Arial');
                PrintXY(1,2,'');
              end;
          if Lefts(sh,5)='KOPF=' then begin KopfY:=PrintNr; KopfStr:=Copy(sh,6,200); exit; end;
          if Lefts(sh,5)='FUSS=' then begin FussY:=PrintNr; FussStr:=Copy(sh,6,200); exit; end;
          if Lefts(sh,6)='ZEILE=' then begin PrintNr:=Vali(Copy(sh,7,3)); PrintXY(1,PrintNr,''); exit; end;
          if Lefts(sh,7)='SPALTE=' then begin PrintXYreal(Valr(Copy(sh,8,6)),-2,''); exit; end;
          if Lefts(sh,3)='XY='
            then
              begin
                st:=Copy(sh,4,20);
                i:=Pos(',',st);
                if i>0
                  then begin r:=Valr(Copy(st,i+1,10)); Delete(st,i,100); end
                  else r:=PrintNr;
                PrintXYreal(Valr(st),r,'');
                PrintNr:=Trunc(r);
                exit;
              end;
          if (Copy(sh,1,1)='G') and (Vali(Copy(sh,2,5))>0)
            then begin SetSchrift(Vali(Copy(sh,2,5)),0,0,''); exit; end;
          if Copy(sh,1,8)='SCHRIFT='
            then begin SetSchrift(0,0,0,Copy(sh,9,50)); exit; end;
          if Copy(sh,1,7)='BITMAP='
            then
              begin
                st:=Copy(sh,8,50);
                Faktor:=4;
                rx:=1;
                ry:=PrintNr;
                i:=Pos(',',st);
                if i=0 then i:=Length(st)+1;
                Bitmap.LoadFromFile(Copy(st,1,i-1));
                Delete(st,1,i);
                i:=Pos(',',st);
                if i=0 then i:=Length(st)+1;
                if Length(st)>0 then rx:=Valr(Copy(st,1,i-1));
                Delete(st,1,i);
                i:=Pos(',',st);
                if i=0 then i:=Length(st)+1;
                if Length(st)>0 then ry:=Valr(Copy(st,1,i-1));
                Delete(st,1,i);
                i:=Pos(',',st);
                if i=0 then i:=Length(st)+1;
                if Length(st)>0 then Faktor:=Valr(Copy(st,1,i-1));
                Delete(st,1,i);
                if Faktor<1  // nur verkleinern vorher, sonst später
                  then begin BitmapStretchen(Bitmap,Faktor); Faktor:=1; end;
                Drucker.BildXY(rx,ry,Bitmap,Faktor);
                exit;
              end;
        end;
    end;
begin
  Drucker:=TDru.Create(Main.CurrentConString);
  Bitmap:=TBitmap.Create;
  KopfStr:='';
  FussStr:='';
  with Drucker do
    begin
      Reset(0);
      Titel:='Handbuch-Text';
      StartPage(34,Vali(XOffset.Text),Vali(YOffset.Text));
      PrintXY(1,2,'');
      SetSchrift(40,0,0,'Arial');
      for k:=0 to Memo.Lines.Count-1 do
        begin
          st:=Memo.Lines[k];
          i:=0; ps:='';
          while i<Length(st) do
            begin
              i:=i+1;
              if Copy(st,i,2)='{R'
                then
                  begin
                    i:=i+2;
                    sh:='';
                    while (i<=Length(st)) and (st[i]<>'}') do
                      begin
                        sh:=sh+st[i]; i:=i+1;
                      end;
                    if Vali(sh)>0
                      then PrintXYR(Vali(sh),-1,ps);
                    ps:='';
                  end
                else
              if Copy(st,i,1)='{'
                then
                  begin
                    if Length(ps)>0 then begin PrintWord(ps); ps:=''; end;
                    i:=i+1;
                    sh:='';
                    while (i<=Length(st)) and (st[i]<>'}') do
                      begin
                        sh:=sh+st[i]; i:=i+1;
                      end;
                    if Rights(sh,1)='}' then Delete(sh,Length(sh),1);
                    if Lefts(sh,1)='}'  then Delete(sh,1,1);
                    Analysiere(sh);
                  end
                else
              if Copy(st,i,1)='·'   // · #250
                then
                  begin
                    if Length(ps)>0 then begin PrintWord(ps); ps:=''; end;
                    PrintTab(i);
                    //i:=i+1;
                  end
                else ps:=ps+st[i];
            end;
          if Length(ps)>0 then begin PrintWord(ps); ps:=''; end;
          PrintNewLine;
        end;
      if PrintNr>0
        then Seitenabschluss;
      Preview;
    end;
  Drucker.Free;
  Bitmap.Free;
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.SaveButtonClick(Sender: TObject);
begin
  Memo.Lines.SaveToFile(DateiName.Text);
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.FormCreate(Sender: TObject);
begin
  DateiName.Text:='D:\Winlohn5\Handbuch\Hand.TES';
  LoadButtonClick(nil);
end;

procedure THandbuchEingabe.BildButtonClick(Sender: TObject);
begin
  Memo.ClearSelection;
  Memo.SelText:='{BITMAP=D:\Winlohn5\Handbuch\bild.bmp,1,15,4}';
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.FettEinButtonClick(Sender: TObject);

begin
  Memo.ClearSelection;
  Memo.SelText:='{B+}';
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.FettAusButtonClick(Sender: TObject);
begin
  Memo.ClearSelection;
  Memo.SelText:='{B-}';
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.ItalicEinButtonClick(Sender: TObject);
begin
  Memo.ClearSelection;
  Memo.SelText:='{I+}';
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.ItalicAusButtonClick(Sender: TObject);
begin
  Memo.ClearSelection;
  Memo.SelText:='{I-}';
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.UnterEinButtonClick(Sender: TObject);
begin
  Memo.ClearSelection;
  Memo.SelText:='{U+}';
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.UnterAusButtonClick(Sender: TObject);
begin
  Memo.ClearSelection;
  Memo.SelText:='{U-}';
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.GrossButtonClick(Sender: TObject);
begin
  Memo.ClearSelection;
  Memo.SelText:='{G40}';
  ActiveControl:=Memo;
end;

procedure THandbuchEingabe.LoadButtonClick(Sender: TObject);
begin
  if FileExists(DateiName.Text)
    then Memo.Lines.LoadFromFile(DateiName.Text);
  ActiveControl:=Memo;
end;

end.
