{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 14.06.2000
  Eingabe von Texten in einfacher Form für Zwischenbilanz, G+V und EA.
  Für alle Verwaltungen gemeinsam.}

unit TextEin;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls,
  Sonstig;

type
  TTextEingabe = class(TForm)
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    Label1: TLabel;
    TextFeld: TMemo;
    SaveButton: TButton;
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbrechen(Sender: TObject);
    procedure SetFeld(Sender: TWinControl; PageInd: integer; InpArt : byte);
    procedure FormCreate(Sender: TObject);
    procedure Save;
    procedure Init(AnwendungArt: integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure AltNummerChange(Sender: TObject);
    procedure DoShowHint(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
  private
    { Private-Deklarationen }
    MaxIn : integer;  // Zähler für Eingabe-Felder
    AktIn : integer;  // aktueller EingabeZeiger
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    DateiArt : integer;  // 1=Pollen
  public
    { Public-Deklarationen }
  end;


implementation

{$R *.DFM}

uses Funktion, Combo, Calls;

procedure TTextEingabe.SetFeld(Sender : TWinControl;
                              PageInd: integer;
                              InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TTextEingabe.MerkeKeyDown(Sender: TObject; var Key: Word;
                         Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(0,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TTextEingabe.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TTextEingabe.Checkinput(Sender: TObject; Control:integer);
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=SaveButton then Save;
          if Sender=OkButton then begin Save; Close; end;
          if Sender=ErrButton then Close;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn;
    210 : begin Close; end;
  end;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TTextEingabe.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Visible:=false;   // wird per showmodal angezeigt...
end;

procedure TTextEingabe.Save;
var i,j,nr,MaxWert : integer;
    st : string;
    Stl : TStringList;
begin
  if CheckZugriffT(107)=false then exit;

  MaxWert:=999;
  Stl:=TStringList.Create;
  if DateiArt in [101..199]
    then
      begin
        for nr:=0 to TextFeld.Lines.Count-1 do
          begin
            Stl.Add(TextFeld.Lines[nr]);
          end;
      end
    else
  if DateiArt in [1..2,4..5]
    then
      for nr:=0 to TextFeld.Lines.Count-1 do
        begin
          st:=Strip(TextFeld.Lines[nr]);
          i:=Pos('=',st);
          j:=ValNr(st);
          if (i>0) and (Length(st)>i) and (j>0) and (j<=MaxWert)
            then Stl.Add(st);
        end
    else
      for nr:=1 to TextFeld.Lines.Count-1 do
        begin
          st:=Strip(TextFeld.Lines[nr]);
          if Length(st)>4
            then Stl.Add(st);
        end;
  if DateiArt=3 then Stl.Sort;
  case DateiArt of                               {##}
   1 : Stl.SaveToFile(NormDirVz+'POLLEN.TXT');
   2 : Stl.SaveToFile(NormDirVz+'METHODEN.TXT');
   3 : Stl.SaveToFile(NormDirVz+'LAND.TXT');
   4 : Stl.SaveToFile(NormDirVz+'PESTIZID.TXT');
   5 : Stl.SaveToFile(NormDirVz+'LABOR.TXT');
   6 : Stl.SaveToFile(NormDirVz+'FARBEND.TXT');
   7 : Stl.SaveToFile(NormDirVz+'FARBENE.TXT');
   8 : Stl.SaveToFile(NormDirVz+'POHEFE.TXT');
   9 : Stl.SaveToFile(NormDirVz+'POSTAERK.TXT');
   10: Stl.SaveToFile(NormDirVz+'POFARBEN.TXT');
   11: Stl.SaveToFile(NormDirVz+'POKONSIS.TXT');
   12: Stl.SaveToFile(NormDirVz+'POGERUCH.TXT');
   13: Stl.SaveToFile(NormDirVz+'POGESMAK.TXT');
   14: Stl.SaveToFile(NormDirVz+'POTAUELE.TXT');
   15: Stl.SaveToFile(NormDirVz+'POSONST.TXT');
   16: Stl.SaveToFile(NormDirVz+'LARAUM.TXT');
   17: Stl.SaveToFile(NormDirVz+'METALLE.TXT');
   18: Stl.SaveToFile(NormDirVz+'SORTEN.TXT');
   19: Stl.SaveToFile(NormDirVz+'GRFARBEN.TXT');
   20: Stl.SaveToFile(NormDirVz+'GRGERUCH.TXT');
   21: Stl.SaveToFile(NormDirVz+'GRGESMAK.TXT');
   22: Stl.SaveToFile(NormDirVz+'MIBI.TXT');
   23: Stl.SaveToFile(NormDirVz+'MINERAL.TXT');
   24: Stl.SaveToFile(NormDirVz+'METALLI.TXT');
   25: Stl.SaveToFile(NormDirVz+'RUECKSTA.TXT');
   26: Stl.SaveToFile(NormDirVz+'FLAVON.TXT');
   27: Stl.SaveToFile(NormDirVz+'ALLERGEN.TXT');
   28: Stl.SaveToFile(NormDirVz+'ALLERPCR.TXT');
   29: Stl.SaveToFile(NormDirVz+'VERMITT.TXT');
   30: begin
         Stl.Clear;
         for i:=0 to 79 do Stl.Add('');
         for i:=0 to TextFeld.Lines.Count-1 do
           begin
             st:=Strip(TextFeld.Lines[i]);
             nr:=ValNr(st);
             j:=Pos('=',st);
             if (j in [2,3,4]) and (nr in [0..79])
               then Stl[nr]:=Copy(st,j+1,255);
           end;
         while (Stl.Count>0) and (Length(Stl[Stl.Count-1])=0) do Stl.Delete(Stl.Count-1);
         Fix.Load;
         SetStlToBuffer(Fix.FixData.UnterschriftPruef_,Sizeof(Fix.FixData.UnterschriftPruef_),Stl);
         Fix.Save;
       end;
   31: Stl.SaveToFile(NormDirVz+'VITAMIN.TXT');
   101..199: Stl.SaveToFile(NormDirVz+'FORM'+Stri(DateiArt-100)+'.DES');
  end;                                           {##}
  Stl.Free;
end;

procedure TTextEingabe.Init(AnwendungArt: integer);
var i : integer;
    Stl : TStringList;
begin
  DateiArt:=AnwendungArt;
  HelpContext:=377;
  case DateiArt of                                {##}
   1 : Caption:='Eingabeliste der Pollenarten';
   2 : Caption:='Eingabeliste der Methoden-Zusatztexte';
   3 : Caption:='Eingabeliste der Herkunftsländer';
   4 : Caption:='Eingabeliste der Pestizide';
   5 : Caption:='Eingabeliste der Laborbereiche';
   6 : Caption:='Liste der Farbbeurteilungen (deutsch)';
   7 : Caption:='Liste der Farbbeurteilungen (englisch)';
   8 : Caption:='Liste der Pollen/Hefe-Beurteilungen';
   9 : Caption:='Liste der Pollen/Stärke-Beurteilungen';
   10: Caption:='Liste der Pollen/Farbe-Beurteilungen';
   11: Caption:='Liste der Pollen/Konsistenz-Beurteilungen';
   12: Caption:='Liste der Pollen/Geruch-Beurteilungen';
   13: Caption:='Liste der Pollen/Geschmack-Beurteilungen';
   14: Caption:='Liste der Pollen/Tauelemente-Beurteilungen';
   15: Caption:='Liste der Pollen/Sonstiges-Beurteilungen';
   16: Caption:='Eingabeliste von Lagerräumen (Raum+Temp)';   // ausgelagert
   17: Caption:='Eingabeliste der Schwermetalle';
   18: Caption:='Eingabeliste von Sorten';
   19: Caption:='Liste der GeleeRoyale/Farb-Beurteilungen';
   20: Caption:='Liste der GeleeRoyale/Geruch-Beurteilungen';
   21: Caption:='Liste der GeleeRoyale/Geschmack-Beurteilungen';
   22: Caption:='Eingabeliste der Mikrobiologie-Parameter';
   23: Caption:='Eingabeliste der Mineralien';
   24: Caption:='Eingabeliste der Schwermetalle in Linden';
   25: Caption:='Eingabeliste der Rückstände-Parameter';
   26: Caption:='Eingabeliste der Flavonoide';
   27: Caption:='Eingabeliste der Allergene';
   28: Caption:='Eingabeliste der Allergene PCR';
   29: Caption:='Eingabeliste der Vermittler';   // ausgelagert
   30: Caption:='Eingabeliste der Laborleiter';
   31: Caption:='Eingabeliste der Vitamine';      {##}
   101..199: Caption:=gx('3321:Briefpapier als Formular');
   else exit;
  end;
  MaxIn:=0;
  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  TextFeld.Lines.Clear;
  Stl:=TStringlist.Create;
  case DateiArt of
    1 : begin                                         {##}
          if FileExists(NormDirvz+'POLLEN.TXT')
            then Stl.LoadFromFile(NormDirvz+'POLLEN.TXT');
          TextFeld.Lines.Add('Eingabeliste der Pollenarten');
          TextFeld.Lines.AddStrings(Stl);
          Width:=580;
          TextFeld.Width:=ClientWidth-20;
        end;
    2 : begin
          if FileExists(NormDirvz+'METHODEN.TXT')
            then Stl.LoadFromFile(NormDirvz+'METHODEN.TXT');
          TextFeld.Lines.Add('Eingabeliste der Methoden-Zusatztexte');
          TextFeld.Lines.AddStrings(Stl);
        end;
    3 : begin
          if FileExists(NormDirvz+'LAND.TXT')
            then Stl.LoadFromFile(NormDirvz+'LAND.TXT');
          TextFeld.Lines.Add('Eingabeliste der Herkunftsländer (kurz|lang)');
          TextFeld.Lines.AddStrings(Stl);
        end;
    4 : begin
          if FileExists(NormDirvz+'PESTIZID.TXT')
            then Stl.LoadFromFile(NormDirvz+'PESTIZID.TXT');
          TextFeld.Lines.Add('Eingabeliste der Pestizide (1-9=Gruppe)');
          TextFeld.Lines.AddStrings(Stl);
        end;
    5 : begin
          if FileExists(NormDirvz+'LABOR.TXT')
            then Stl.LoadFromFile(NormDirvz+'LABOR.TXT');
          TextFeld.Lines.Add('Eingabeliste der Laborbereiche');
          TextFeld.Lines.AddStrings(Stl);
        end;
    6 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'FARBEND.TXT')
            then Stl.LoadFromFile(NormDirvz+'FARBEND.TXT');
          TextFeld.Lines.Add('Farben-Beurteilungen: von-bis | Beurteilung auf deutsch');
          TextFeld.Lines.AddStrings(Stl);
        end;
    7 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'FARBENE.TXT')
            then Stl.LoadFromFile(NormDirvz+'FARBENE.TXT');
          TextFeld.Lines.Add('Farben-Beurteilungen: von-bis | Beurteilung auf englisch');
          TextFeld.Lines.AddStrings(Stl);
        end;
    8 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'POHEFE.TXT')
            then Stl.LoadFromFile(NormDirvz+'POHEFE.TXT');
          TextFeld.Lines.Add('Pollen-Hefegehalt');
          TextFeld.Lines.AddStrings(Stl);
        end;
    9 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'POSTAERK.TXT')
            then Stl.LoadFromFile(NormDirvz+'POSTAERK.TXT');
          TextFeld.Lines.Add('Pollen-Stärkegehalt');
          TextFeld.Lines.AddStrings(Stl);
        end;
   10 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'POFARBEN.TXT')
            then Stl.LoadFromFile(NormDirvz+'POFARBEN.TXT');
          TextFeld.Lines.Add('Pollen-Farben');
          TextFeld.Lines.AddStrings(Stl);
        end;
   11 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'POKONSIS.TXT')
            then Stl.LoadFromFile(NormDirvz+'POKONSIS.TXT');
          TextFeld.Lines.Add('Pollen-Konsistenz');
          TextFeld.Lines.AddStrings(Stl);
        end;
   12 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'POGERUCH.TXT')
            then Stl.LoadFromFile(NormDirvz+'POGERUCH.TXT');
          TextFeld.Lines.Add('Pollen-Geruch');
          TextFeld.Lines.AddStrings(Stl);
        end;
   13 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'POGESMAK.TXT')
            then Stl.LoadFromFile(NormDirvz+'POGESMAK.TXT');
          TextFeld.Lines.Add('Pollen-Geschmack');
          TextFeld.Lines.AddStrings(Stl);
        end;
   14 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'POTAUELE.TXT')
            then Stl.LoadFromFile(NormDirvz+'POTAUELE.TXT');
          TextFeld.Lines.Add('Pollen-Tauelemente');
          TextFeld.Lines.AddStrings(Stl);
        end;
   15 : begin
          TextFeld.WordWrap:=false;
          TextFeld.ScrollBars:=ssBoth;
          if FileExists(NormDirvz+'POSONST.TXT')
            then Stl.LoadFromFile(NormDirvz+'POSONST.TXT');
          TextFeld.Lines.Add('Pollen-Sonstige Sedimente');
          TextFeld.Lines.AddStrings(Stl);
        end;
   16 : begin
          if FileExists(NormDirvz+'LARAUM.TXT')
            then Stl.LoadFromFile(NormDirvz+'LARAUM.TXT');
          TextFeld.Lines.Add('Eingabeliste der Lagerräume (Nr=Name|Temp|Raum)');
          TextFeld.Lines.AddStrings(Stl);
        end;
   17 : begin
          if FileExists(NormDirvz+'METALLE.TXT')
            then Stl.LoadFromFile(NormDirvz+'METALLE.TXT');
          TextFeld.Lines.Add('Eingabeliste der Schwermetalle');
          TextFeld.Lines.AddStrings(Stl);
        end;
   18 : begin
          if FileExists(NormDirvz+'SORTEN.TXT')
            then Stl.LoadFromFile(NormDirvz+'SORTEN.TXT');
          TextFeld.Lines.Add('Eingabeliste der Sorten');
          TextFeld.Lines.AddStrings(Stl);
        end;
   19: begin
          if FileExists(NormDirvz+'GRFARBEN.TXT')
            then Stl.LoadFromFile(NormDirvz+'GRFARBEN.TXT');
          TextFeld.Lines.Add('Gelee-Royale-Farben/Aussehen');
          TextFeld.Lines.AddStrings(Stl);
        end;
   20: begin
          if FileExists(NormDirvz+'GRGERUCH.TXT')
            then Stl.LoadFromFile(NormDirvz+'GRGERUCH.TXT');
          TextFeld.Lines.Add('Gelee-Royale-Geruch');
          TextFeld.Lines.AddStrings(Stl);
        end;
   21: begin
          if FileExists(NormDirvz+'GRGESMAK.TXT')
            then Stl.LoadFromFile(NormDirvz+'GRGESMAK.TXT');
          TextFeld.Lines.Add('Gelee-Royale-Geschmack');
          TextFeld.Lines.AddStrings(Stl);
        end;
   22 : begin
          if FileExists(NormDirvz+'MIBI.TXT')
            then Stl.LoadFromFile(NormDirvz+'MIBI.TXT');
          TextFeld.Lines.Add('Eingabeliste der Mikrobiologie-Parameter');
          TextFeld.Lines.AddStrings(Stl);
        end;
   23 : begin
          if FileExists(NormDirvz+'MINERAL.TXT')
            then Stl.LoadFromFile(NormDirvz+'MINERAL.TXT');
          TextFeld.Lines.Add('Eingabeliste der Mineralien');
          TextFeld.Lines.AddStrings(Stl);
        end;
   24 : begin
          if FileExists(NormDirvz+'METALLI.TXT')
            then Stl.LoadFromFile(NormDirvz+'METALLI.TXT');
          TextFeld.Lines.Add('Eingabeliste der Schwermetalle in Linden');
          TextFeld.Lines.AddStrings(Stl);
        end;
   25 : begin
          if FileExists(NormDirvz+'RUECKSTA.TXT')
            then Stl.LoadFromFile(NormDirvz+'RUECKSTA.TXT');
          TextFeld.Lines.Add('Eingabeliste der Rückstände');
          TextFeld.Lines.AddStrings(Stl);
        end;
   26 : begin
          if FileExists(NormDirvz+'FLAVON.TXT')
            then Stl.LoadFromFile(NormDirvz+'FLAVON.TXT');
          TextFeld.Lines.Add('Eingabeliste der Flavonoide');
          TextFeld.Lines.AddStrings(Stl);
        end;
   27 : begin
          if FileExists(NormDirvz+'ALLERGEN.TXT')
            then Stl.LoadFromFile(NormDirvz+'ALLERGEN.TXT');
          TextFeld.Lines.Add('Eingabeliste der Allergene');
          TextFeld.Lines.AddStrings(Stl);
        end;
   28 : begin
          if FileExists(NormDirvz+'ALLERPCR.TXT')
            then Stl.LoadFromFile(NormDirvz+'ALLERPCR.TXT');
          TextFeld.Lines.Add('Eingabeliste der Allergene PCR');
          TextFeld.Lines.AddStrings(Stl);
        end;
   29 : begin
          if FileExists(NormDirvz+'VERMITT.TXT')
            then Stl.LoadFromFile(NormDirvz+'VERMITT.TXT');
          TextFeld.Lines.Add('Eingabeliste der Vermittler');
          TextFeld.Lines.AddStrings(Stl);
        end;
   30 : begin
          Fix.Load;
          GetStlFromBuffer(Fix.FixData.UnterschriftPruef_,Sizeof(Fix.FixData.UnterschriftPruef_),Stl);
          TextFeld.Lines.Add('Laborleiter im Format: Nr = Name | Titel | Tätigkeit');
          for i:=0 to Stl.Count-1 do
            TextFeld.Lines.Add(Stri(i)+'='+Stl[i]);
        end;
   31 : begin
          if FileExists(NormDirvz+'VITAMIN.TXT')
            then Stl.LoadFromFile(NormDirvz+'VITAMIN.TXT');
          TextFeld.Lines.Add('Eingabeliste der Vitamine');
          TextFeld.Lines.AddStrings(Stl);
        end;                                          {##}
   101..199 : begin
         if FileExists(NormDirvz+gx('3322:FORM')+Stri(DateiArt-100)+'.DES')
           then Stl.LoadFromFile(NormDirVz+gx('3323:FORM')+Stri(DateiArt-100)+'.DES');
         Caption:=gx('3324:Eingabe der Formular/Briefpapier-Definition');
         Label1.Caption:=sx1(gx('3325:Tragen Sie die Definition für das Formular %1 lt. Beschreibung ein.'),Stri(DateiArt-100));
         HelpContext:=378;
         Width:=850; Textfeld.Width:=815;
         TextFeld.Lines.Clear;
         TextFeld.Lines.AddStrings(Stl);
        end;
  end;
  Stl.Free;
  Show;
end;

procedure TTextEingabe.Fertig(Sender: TObject);
begin
  Checkinput(Sender,13);
  if Sender=SaveButton then Init(DateiArt);
end;

procedure TTextEingabe.Abbrechen(Sender: TObject);
begin
  Close;
end;

procedure TTextEingabe.FormClose(Sender: TObject;
                                 var Action: TCloseAction);
begin
  Application.OnHint:=MerkHint;
end;

procedure TTextEingabe.AltNummerChange(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:=gx('3326:Eine bestehende Nummer als Vorlage verwenden');
end;

procedure TTextEingabe.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TTextEingabe.FormActivate(Sender: TObject);
begin
  MerkHint:=Application.OnHint;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  case DateiArt of
    1 : Main.AktStat('Pollenarten eingeben');             {##}
    2 : Main.AktStat('Methoden-Zusatztexte eingeben');
    3 : Main.AktStat('Herkunftsländer eingeben');
    4 : Main.AktStat('Pestizide eingeben');
    5 : Main.AktStat('Laborbereiche eingeben');
    6 : Main.AktStat('Farben eingeben');
    7 : Main.AktStat('Farben eingeben');
    8..15 : Main.AktStat('Pollen-Textdefinitionen eingeben');
    16 : Main.AktStat('Lagerräume eingeben');
    17 : Main.AktStat('Schwermetalle eingeben');
    18 : Main.AktStat('Sorten eingeben');
    19 : Main.AktStat('GeleeRoyale-Farben/Aussehen');
    20 : Main.AktStat('GeleeRoyale-Geruch');
    21 : Main.AktStat('GeleeRoyale-Geschmack');
    22 : Main.AktStat('Mikrobiologie-Parameter eingeben');
    23 : Main.AktStat('Mineralien eingeben');
    24 : Main.AktStat('Schwermetalle in Linden eingeben');
    25 : Main.AktStat('Rückstände-Parameter eingeben');
    26 : Main.AktStat('Flavonoide eingeben');
    27 : Main.AktStat('Allergene eingeben');
    28 : Main.AktStat('Allergene PCR eingeben');
    29 : Main.AktStat('Vermittler eingeben');
    30 : Main.AktStat('Laborleiter eingeben');
    31 : Main.AktStat('Vitamine eingeben');               {##}
    101..199 : Main.AktStat(gx('3327:Briefpapier eingeben'));
  end;
end;

procedure TTextEingabe.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
  Application.OnHint:=nil;
end;

end.

