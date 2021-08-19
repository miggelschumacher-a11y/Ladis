unit Film;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, Buttons, StdCtrls;

type
  TFilmanzeige = class(TForm)
    FilmBox: TGroupBox;
    Timer: TTimer;
    EndButton: TButton;
    FilmImage: TImage;
    BildButton1: TSpeedButton;
    BildButton2: TSpeedButton;
    BildButton3: TSpeedButton;
    BildButton4: TSpeedButton;
    BildButton11: TSpeedButton;
    BildButton12: TSpeedButton;
    BildButton13: TSpeedButton;
    BildButton14: TSpeedButton;
    procedure Run(Filmart_Druck0_Rechne1: integer);
    procedure Ende;
    procedure TimerTick(Sender: TObject);
    procedure EndButtonClick(Sender: TObject);
    function  Abbruch : boolean;
    procedure FormCreate(Sender: TObject);
  private
    { Private-Deklarationen }
    BildCounter : integer;
    FilmArt : integer;  // 0=Drucker, 1=Rechnen
    AbbruchFlag : boolean;
  public
    { Public-Deklarationen }
  end;


implementation

{$R *.DFM}

uses Calls;

procedure TFilmanzeige.Run(Filmart_Druck0_Rechne1: integer);
begin
  Left:=(Screen.Width-Width) div 2;
  Top:=(Screen.Height-Height) div 2;
  FilmArt:=Filmart_Druck0_Rechne1;
  Case FilmArt of
   1 : begin Caption:=gx('1518:Berechnungslauf'); EndButton.Enabled:=false; end;
  end;
  AbbruchFlag:=false;
  BildCounter:=0;
  FilmImage.Left:=(FilmBox.Width-BildButton1.Width) div 2;
  Timer.Enabled:=true;
  TimerTick(nil);
  Show;
  Application.ProcessMessages;
end;

procedure TFilmanzeige.Ende;
begin
  Application.ProcessMessages;
  if AbbruchFlag=false
    then
      while (BildCounter<6) and (AbbruchFlag=false) do // mindestens 1 Sek. angezeigt?
        Application.ProcessMessages;        // alles andere erledigen
  Close;                                    // nun Bild wegnehmen
end;

procedure TFilmanzeige.TimerTick(Sender: TObject);
begin
  BildCounter:=BildCounter+1;
//if AbbruchFlag then exit;
  case (BildCounter and 3)+FilmArt*4 of
   0 : FilmImage.Picture.Bitmap:=BildButton1.Glyph;  // Seite beschreiben
   1 : FilmImage.Picture.Bitmap:=BildButton2.Glyph;
   2 : FilmImage.Picture.Bitmap:=BildButton3.Glyph;
   3 : FilmImage.Picture.Bitmap:=BildButton4.Glyph;
   4 : FilmImage.Picture.Bitmap:=BildButton11.Glyph;  // Rechnen
   5 : FilmImage.Picture.Bitmap:=BildButton12.Glyph;
   6 : FilmImage.Picture.Bitmap:=BildButton13.Glyph;
   7 : FilmImage.Picture.Bitmap:=BildButton14.Glyph;
  end;
  Application.ProcessMessages;
end;

procedure TFilmanzeige.EndButtonClick(Sender: TObject);
begin
  AbbruchFlag:=true;
  Timer.Enabled:=false;
  FilmBox.Caption:=gx('1519:beende den Vorgang...');
end;

function TFilmanzeige.Abbruch : boolean;  // abgebrochen... und Anzeige aktual.
begin
  Application.ProcessMessages;
  Result:=AbbruchFlag;
end;

procedure TFilmanzeige.FormCreate(Sender: TObject);
begin
  {$I *.txt}
end;

end.
