unit InFeld;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls,
  Sonstig, Calls, ComCtrls;


type
  TInfoFeld = class(TForm)
    InfoLabel: TLabel;
    OkButton: TButton;
    ErrButton: TButton;
    Memo1: TMemo;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button5: TButton;
    Button6: TButton;
    Button7: TButton;
    Button8: TButton;
    Button9: TButton;
    MerkButton: TButton;
    procedure FormCreate(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure ErrButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Button1Click(Sender: TObject);
    procedure MerkButtonClick(Sender: TObject);
    procedure LadeText(nr:integer);
  private
    { Private-Deklarationen }
    AktNr : integer;
    Kopf : string;
    Stl : TStringlist;
  public
    { Public-Deklarationen }
    EndeCode : integer;
  end;


implementation
                                          
{$R *.DFM}

procedure TInfoFeld.LadeText(nr:integer);
begin
  Stl.Clear;
  if FileExists(NormDirvz+'MERK'+Stri(nr)+'.TXT')            //##
    then Stl.LoadFromFile(NormDirvz+'MERK'+Stri(nr)+'.TXT'); //##
  if Stl.Count=0
    then Stl.Add('- '+Stri(nr)+gx('1530: - frei -'));
end;

procedure TInfoFeld.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Stl:=TStringlist.Create;
  LadeText(1); Button1.Caption:=Stl[0];
  LadeText(2); Button2.Caption:=Stl[0];
  LadeText(3); Button3.Caption:=Stl[0];
  LadeText(4); Button4.Caption:=Stl[0];
  LadeText(5); Button5.Caption:=Stl[0];
  LadeText(6); Button6.Caption:=Stl[0];
  LadeText(7); Button7.Caption:=Stl[0];
  LadeText(8); Button8.Caption:=Stl[0];
  LadeText(9); Button9.Caption:=Stl[0];
end;

procedure TInfoFeld.OkButtonClick(Sender: TObject);
begin
  EndeCode:=0;
  Close;
end;

procedure TInfoFeld.ErrButtonClick(Sender: TObject);
begin
  EndeCode:=1;
  Close;
end;

procedure TInfoFeld.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caHide;
  Stl.Free;
end;

procedure TInfoFeld.Button1Click(Sender: TObject);
var i,nr : integer;
begin
  nr:=0;
  if Sender=Button1 then nr:=1;
  if Sender=Button2 then nr:=2;
  if Sender=Button3 then nr:=3;
  if Sender=Button4 then nr:=4;
  if Sender=Button5 then nr:=5;
  if Sender=Button6 then nr:=6;
  if Sender=Button7 then nr:=7;
  if Sender=Button8 then nr:=8;
  if Sender=Button9 then nr:=9;
  if nr>0
    then Ladetext(nr);
  AktNr:=nr;
  Kopf:=Stl[0];
  for i:=1 to Stl.Count-1 do
    Memo1.Lines.Add(Stl[i]);   // 1.Zeile ist Button-Text, Rest ist Inhalt
end;

procedure TInfoFeld.MerkButtonClick(Sender: TObject);
var i,nr : integer;
    st : string;
begin
  if Memo1.Lines.Count=0 then exit;  // nichts im Speicher
  if AktNr>0 then st:=Stri(AktNr) else st:='';
  nr:=Vali(InputBox(gx('1531:Textzeilen merken'),gx('1532:Unter welcher Nummer diesen Text speichern ?'),st));
  if nr=0 then exit;
  Stl.Clear;
  Kopf:=Strip(InputBox(gx('1533:Knopfbezeichnung'),gx('1534:Kurztext für den Auswahlknopf eingeben:'),Kopf));
  if Length(Kopf)=0 then Kopf:=Copy(Memo1.Lines[0],1,20);
  Stl.Add(Kopf);
  for i:=0 to Memo1.Lines.Count-1 do
    Stl.Add(Memo1.Lines[i]);
  if nr=1 then Button1.Caption:=Kopf;
  if nr=2 then Button2.Caption:=Kopf;
  if nr=3 then Button3.Caption:=Kopf;
  if nr=4 then Button4.Caption:=Kopf;
  if nr=5 then Button5.Caption:=Kopf;
  if nr=6 then Button6.Caption:=Kopf;
  if nr=7 then Button7.Caption:=Kopf;
  if nr=8 then Button8.Caption:=Kopf;
  if nr=9 then Button9.Caption:=Kopf;
  try
    Stl.SaveToFile(NormDirVz+'MERK'+Stri(nr)+'.TXT');  //##
  except
    ZurInfo(gx('1535:Das Speichern funktioniert nicht - Schreibschutz?'));
  end;
end;

end.
