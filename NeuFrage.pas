{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 14.06.2000
  Abfrage einer neuen Nummer in einem neuen Fenster,
  Rückgabe der neuen und einer alten Nummer.
  Für alle Verwaltungen gemeinsam.}

//Historie
//MD 10.01.2012 Zugriffsrechte sollen kopiert werden
//KAF 21.07.2015 Rangstufe
//XF 27.07.2015 «Rangstufe» Values are ONLY allowed OVER 1000 and UNDER 26999

unit NeuFrage;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls,
  Typen, Sonstig, Calls, NetzIO;

type
  TNeuNrFragen = class(TForm)
    L1: TLabel;
    NeuNummer: TEdit;
    AltNummer: TComboBox;
    L2: TLabel;
    ErstButton: TButton;
    LastButton: TButton;
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    btnRangstufe: TButton;
    lbRangstufe: TListBox;
    lblRangstufe: TLabel;
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbrechen(Sender: TObject);
    procedure SetFeld(Sender: TWinControl; PageInd: integer; InpArt : byte);
    procedure FormCreate(Sender: TObject);
    procedure Init(AnwendungArt: integer; Vorgeben:integer);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure AltNummerChange(Sender: TObject);
    procedure ErstButtonClick(Sender: TObject);
    procedure LastButtonClick(Sender: TObject);
    procedure DoShowHint(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure lbRangstufeDblClick(Sender: TObject);
    procedure btnRangstufeClick(Sender: TObject);
  private
    { Private-Deklarationen }
    MaxIn : integer;  // Zähler für Eingabe-Felder
    AktIn : integer;  // aktueller EingabeZeiger
    InArr : InArrType;
    Vorgabe : string;
    MerkHint : TNotifyEvent;
    DateiArt : integer;  // 1=Lohnart, 2=KK, 3=Betrieb, 4=Umlagen, 5=Mitarb.,6=Proj
  public
    { Public-Deklarationen }
    ErgAltNr, ErgNeuNr : integer;
    ErsteNr,NaechsteNr : integer;
  end;


implementation

{$R *.DFM}

uses Funktion;

procedure TNeuNrFragen.SetFeld(Sender : TWinControl;
                              PageInd: integer;
                              InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TNeuNrFragen.MerkeKeyDown(Sender: TObject; var Key: Word;
                         Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(0,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TNeuNrFragen.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TNeuNrFragen.Checkinput(Sender: TObject; Control:integer);
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then Close;
          if Sender=ErrButton then begin NeuNummer.Text:=''; Close; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn;
    210 : begin Close; end;
    220 : begin NeuNummer.Text:=''; Close; end;
  end;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TNeuNrFragen.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  Top:=(Screen.Height-Height) div 2;
  Left:=(Screen.Width-Width) div 2;
  Visible:=false;   // wird per showmodal angezeigt...
end;

procedure TNeuNrFragen.Init(AnwendungArt: integer; Vorgeben:integer);
var i,nr,snr : integer;
    found : boolean;
    BeSatz : KundenType;
    AnSatz : AnalyseType;
    Ergebnis : ErgebnisType;
    ErgText : ErgTextType;
    PaketSatz : PaketType;
    MeSatz : MethodeType;
    ZuSatz : ZugriffType;
begin
  DateiArt:=AnwendungArt;
  if Vorgeben=0 then Vorgabe:='' else Vorgabe:=Stri(Vorgeben);
  NeuNummer.Text:='';
  AltNummer.Items.Clear;
  AltNummer.Items.Add(gx('2291:-- ohne Vorgabe --'));
  AltNummer.ItemIndex:=0;
  case DateiArt of
   1 : begin
         Caption:=gx('2292:Neuer Adress-Datensatz');
         L1.Caption:=gx('2293:Welche Nummer soll die neue Adresse erhalten ?');
         L2.Caption:=gx('2294:Welcher bestehende Adresse')+#13+gx('2295:soll zunächst kopiert werden ?');
       end;
   2 : begin
         Caption:=gx('2296:Neuer Lieferant');
         L1.Caption:=gx('2297:Welche Nummer soll der neue Lieferant erhalten ?');
         L2.Caption:=gx('2298:Welcher bestehende Lieferant')+#13+gx('2299:soll zunächst kopiert werden ?');
       end;
   3 : begin
         Caption:=gx('2300:Neuer Kundensatz');
         L1.Caption:=gx('2301:Welche Nummer soll der neue Kunde erhalten ?');
         L2.Caption:=gx('2302:Welcher bestehende Kunde')+#13+gx('2303:soll zunächst kopiert werden ?');
       end;
   4 : begin
         Caption:=gx('2304:Neue Analyseart');
         L1.Caption:=gx('2305:Welche Nummer soll die neue Analyseart erhalten ?');
         L2.Caption:=gx('2306:Welche bestehende Analyseart')+#13+gx('2307:soll zunächst kopiert werden ?');
       end;
   5 : begin
         Caption:=gx('2308:Neue Ergebnis-Definition');
         L1.Caption:=gx('2309:Welche Nr. soll die neue Ergebnis-Darstellung erhalten ?');
         L2.Caption:=gx('2310:Welches ex. Ergebnis')+#13+gx('2311:soll zunächst kopiert werden ?');
       end;
   6 : begin
         Caption:=gx('2312:Neue Ergebnistext-Definition');
         L1.Caption:=gx('2313:Welche Nr. soll der neue Ergebnistext erhalten ?');
         L2.Caption:=gx('2314:Welcher Ergebnistext')+#13+gx('2315:soll zunächst kopiert werden ?');
       end;
   7 : begin
         Caption:=gx('2316:Neuer Mitarbeiter');
         L1.Caption:=gx('2317:Welche Nummer soll der neue Mitarbeiter erhalten ?');
         L2.Caption:=gx('2318:Welcher Mitarbeiter')+#13+gx('2319:soll zunächst kopiert werden ?');
       end;
   8 : begin
         Caption:=gx('2320:Neuer Info-Datensatz');
         L1.Caption:=gx('2321:Datum der')+#13+gx('2322:Information :');
         L2.Caption:=gx('2323:Für welchen Kunden')+#13+gx('2324:erfolgen die Eingaben ?');
         ErstButton.Caption:=gx('2325:Heute');
         LastButton.Visible:=false;
         AltNummer.Items.Clear;
         AltNummer.Items.Add(gx('2326:-- keine Auswahl --'));
         AltNummer.ItemIndex:=0;
         ErstButton.Click;
       end;
   9 : begin
         Caption:=gx('2327:Neuer Paketpreis');
         L1.Caption:=gx('2328:Welche Nummer soll der neue Paketpreis erhalten ?');
         L2.Caption:=gx('2329:Welcher bestehende Paketpreis')+#13+gx('2330:soll zunächst kopiert werden ?');
       end;
   10: begin
         Caption:=gx('2331:Neue Methode');
         L1.Caption:=gx('2332:Welche Nummer soll die neue Methode erhalten ?');
         L2.Caption:=gx('2333:Welche bestehende Methode')+#13+gx('2334:soll zunächst kopiert werden ?');
       end;
   else exit;
  end;
  MaxIn:=0;
  if DateiArt=8
    then SetFeld(NeuNummer,-1,1)     // Datum eintragen
    else SetFeld(NeuNummer,-1,3);
  if not(DateiArt in [5,7]) then SetFeld(AltNummer,-1,1);
  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  case DateiArt of
    1 : begin
          AdressNrVz.FirstInt(nr,snr,found);
          while found do
            begin
              LoadAdress(snr,BeSatz);
              if BeSatz.Nummer>0
                then AltNummer.Items.Add(Stri(BeSatz.Nummer)+' '+Strip(BeSatz.LKuerzel));
              AdressNrVz.NextInt(nr,snr,found);
            end;
        end;
    2 : begin
          LieferNrVz.FirstInt(nr,snr,found);
          while found do
            begin
              LoadLiefer(snr,BeSatz);
              if BeSatz.Nummer>0
                then AltNummer.Items.Add(Stri(BeSatz.Nummer)+' '+Strip(BeSatz.LKuerzel));
              LieferNrVz.NextInt(nr,snr,found);
            end;
        end;
    3,
    8 : begin
          KundenNrVz.FirstInt(nr,snr,found);
          while found do
            begin
              LoadKunde(snr,BeSatz);
              if BeSatz.Nummer>0
                then AltNummer.Items.Add(Stri(BeSatz.Nummer)+' '+Strip(BeSatz.KKuerzel));
              KundenNrVz.NextInt(nr,snr,found);
            end;
        end;
    4 : begin
          AnalyseVz.FirstInt(nr,snr,found);
          while found do
            begin
              LoadAnalyseart(snr,AnSatz);
              if Length(Strip(AnSatz.Oberbegriff))>0
                then AltNummer.Items.Add(Stri(nr)+' '+Strip(AnSatz.Oberbegriff));
              AnalyseVz.NextInt(nr,snr,found);
            end;
        end;
    5 : begin
          for i:=1 to fFilesize(fErgebnis)-1 do
            begin
              fSeek(fErgebnis,i);
              fRead(fErgebnis,Ergebnis);
              if Length(Strip(Ergebnis.Kuerzel))>0
                then AltNummer.Items.Add(Stri(i)+' '+Strip(Ergebnis.Kuerzel));
            end;
        end;
    6 : begin
          for i:=1 to fFilesize(fErgebnistext)-1 do
            begin
              fSeek(fErgebnistext,i);
              fRead(fErgebnistext,Ergtext);
              if Length(Strip(Ergtext.Kuerzel))>0
                then AltNummer.Items.Add(Stri(i)+' '+Strip(Ergtext.Kuerzel));
            end;
        end;
    7 : begin
          ZugriffNrVz.FirstInt(nr,snr,found);
          while found do
            begin
              LoadZugriff(snr,ZuSatz);
              if ZuSatz.Nummer>0
                then AltNummer.Items.Add(Stri(ZuSatz.Nummer)+' '+Strip(ZuSatz.Kuerzel));
              ZugriffNrVz.NextInt(nr,snr,found);
            end;
        end;
    9 : begin
          PaketVz.FirstInt(nr,snr,found);
          while found do
            begin
              LoadPaket(snr,PaketSatz);
              if PaketSatz.Nummer>0
                then AltNummer.Items.Add(Stri(PaketSatz.Nummer)+' '+Strip(PaketSatz.Kuerzel));
              PaketVz.NextInt(nr,snr,found);
            end;
        end;
    10 : begin
          MethodeNrVz.FirstInt(nr,snr,found);
          while found do
            begin
              LoadMethode(snr,MeSatz);
              if MeSatz.Nummer>0
                then AltNummer.Items.Add(Stri(MeSatz.Nummer)+' '+Strip(MeSatz.Bezeichnung));
              MethodeNrVz.NextInt(nr,snr,found);
            end;
        end;
  end;
end;

procedure TNeuNrFragen.Fertig(Sender: TObject);
begin
  Checkinput(Sender,13);
end;

procedure TNeuNrFragen.Abbrechen(Sender: TObject);
begin
  NeuNummer.Text:='';
  AltNummer.ItemIndex:=0;
  Close;
end;

procedure TNeuNrFragen.FormShow(Sender: TObject);
begin
  if Length(Vorgabe)=0 then exit;
  NeuNummer.Text:=Vorgabe;
  AltNummer.SetFocus;     // die Vorgabe überspringen
end;

procedure TNeuNrFragen.FormClose(Sender: TObject;
                                 var Action: TCloseAction);
begin
  Application.OnHint:=MerkHint;
  ErgAltNr:=ValNr(AltNummer.Text);
  ErgNeuNr:=ValNr(NeuNummer.Text);
  //if DateiArt=7 then ErgAltNr:=0;                                             //MD 10.01.2012
  if DateiArt=8 then ErgNeuNr:=DatumVali(FormDatum(NeuNummer.Text));
  Action:=caHide;
end;

procedure TNeuNrFragen.AltNummerChange(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:=gx('2335:Eine bestehende Nummer als Vorlage verwenden');
end;


procedure TNeuNrFragen.ErstButtonClick(Sender: TObject);
var nr,snr,z : integer;
    found : boolean;
    s2 : string;
    Ergebnis : ErgebnisType;
    Ergtext  : ErgTextType;
begin
  ActiveControl:=OkButton;
  case DateiArt of
   1 : AdressNrVz.FirstInt(nr,snr,found);
   2 : LieferNrVz.FirstInt(nr,snr,found);
   3 : KundenNrVz.FirstInt(nr,snr,found);
   4 : begin
         s2:=Rights(Strip(LizPrgNummer),2); if s2='99' then s2:='01'; // mein programm
         z:=0;
         for nr:=1 to 999999 do
           if AnalyseVz.ReadInt(ValNr(s2+Rights('000000'+Stri(nr),6)+'0'))=0
             then begin z:=nr; break; end;  // erste Stelle ohne diese Nr gefunden
         NeuNummer.Text:=Stri(z);
         ActiveControl:=AltNummer;
         exit;  // fertig
       end;
   5 : begin
         snr:=0;
         for nr:=1 to fFilesize(fErgebnis)-1 do
           begin
             fSeek(fErgebnis,nr);
             fRead(fErgebnis,Ergebnis);
             if Ergebnis.Nummer=0
               then begin snr:=nr; break; end;
           end;
         if snr=0
           then snr:=fFilesize(fErgebnis);
         NeuNummer.Text:=Stri(snr);
         exit;
       end;
   6 : begin
         snr:=0;
         for nr:=1 to fFilesize(fErgebnistext)-1 do
           begin
             fSeek(fErgebnistext,nr);
             fRead(fErgebnistext,Ergtext);
             if Ergtext.Nummer=0
               then begin snr:=nr; break; end;
           end;
         if snr=0
           then snr:=fFilesize(fErgebnistext);
         NeuNummer.Text:=Stri(snr);
         exit;
       end;
   7 : ZugriffNrVz.FirstInt(nr,snr,found);
   8 : begin NeuNummer.Text:=FormDatum(KurzdatumStr(Now)); exit; end;
   9 : PaketVz.FirstInt(nr,snr,found);
   10: MethodeNrVz.FirstInt(nr,snr,found);
  end;
  z:=1;
  while found and (nr=z) do
    begin
      z:=z+1;
      case DateiArt of
        1 : AdressNrVz.NextInt(nr,snr,found);
        2 : LieferNrVz.NextInt(nr,snr,found);
        3 : KundenNrVz.NextInt(nr,snr,found);
        4 : ;
        7 : ZugriffNrVz.NextInt(nr,snr,found);
        8 : ;
        9 : PaketVz.NextInt(nr,snr,found);
        10: MethodeNrVz.NextInt(nr,snr,found);
      end;
    end;
  NeuNummer.Text:=Stri(z);
  ActiveControl:=AltNummer;
end;

procedure TNeuNrFragen.LastButtonClick(Sender: TObject);
var nr,snr : integer;
    found : boolean;
    st,s2 : string;
    Ergebnis : ErgebnisType;
    Ergtext  : ErgTextType;
begin
  ActiveControl:=OkButton;
  case DateiArt of
   1 : AdressNrVz.LastInt(nr,snr,found);
   2 : LieferNrVz.LastInt(nr,snr,found);
   3 : KundenNrVz.LastInt(nr,snr,found);
   4 : begin
         s2:=Rights(Strip(LizPrgNummer),2); if s2='99' then s2:='01'; // mein programm
         AnalyseVz.LastInt(nr,snr,found);
         st:=Rights('00000000'+Stri(nr),9);
         while found and (ValNr(Copy(st,1,2))>ValNr(s2)) do
           begin
             AnalyseVz.BackInt(nr,snr,found);
             st:=Rights('00000000'+Stri(nr),9);
           end;
         nr:=ValNr(Copy(st,3,6));  // letzte Nummer extrahieren
       end;
   5 : begin
         snr:=0;
         for nr:=1 to fFilesize(fErgebnis)-1 do
           begin
             fSeek(fErgebnis,nr);
             fRead(fErgebnis,Ergebnis);
             if Ergebnis.Nummer>0
               then snr:=nr;
           end;
         NeuNummer.Text:=Stri(snr+1);
         exit;
       end;
   6 : begin
         snr:=0;
         for nr:=1 to fFilesize(fErgebnistext)-1 do
           begin
             fSeek(fErgebnistext,nr);
             fRead(fErgebnistext,Ergtext);
             if Ergtext.Nummer>0
               then snr:=nr;
           end;
         NeuNummer.Text:=Stri(snr+1);
         exit;
       end;
   7 : ZugriffNrVz.LastInt(nr,snr,found);
   9 : PaketVz.LastInt(nr,snr,found);
   10: MethodeNrVz.LastInt(nr,snr,found);
  end;
  NeuNummer.Text:=Stri(nr+1);
end;

procedure TNeuNrFragen.btnRangstufeClick(Sender: TObject); //KAF 21.07.2015
begin
  lbRangstufe.Visible:=true;
  lblRangstufe.Visible:=true;
end;

procedure TNeuNrFragen.lbRangstufeDblClick(Sender: TObject); //KAF 21.07.2015
var
  ms : TMemorystream;
  i,mx,snr,_low,_high : integer;
  Satz : KundenType;
  selected : string;
  existNummer: array of Integer;
begin
  NeuNummer.Text:='';
  {if lbRangstufe.ItemIndex<>0 then}
  begin
    SetLength(existNummer, 1000);
    selected:=lbRangstufe.Items[lbRangstufe.ItemIndex];
    _low:=strtoint(selected);
    _high:=strtoint(selected)+1000;
    for i:=0 to 1000-1 do existNummer[i]:=-1;

    ms:=TMemorystream.Create;
    KundenSuVz.GetSatznrListe(ms);
    mx:=ms.Size div 4;

    for i:=mx-1 downto 1 do
    begin
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadKunde(snr,Satz);

      if (Satz.Nummer>=_low) and (Satz.Nummer<_high) then
      begin
        existNummer[Satz.Nummer-_low]:=Satz.Nummer;
      end;
    end;

    for i:=1 to 1000-1 do
    begin
      if existNummer[i]<0 then
      begin
        NeuNummer.Text:=inttostr(_low+i);
        break;
      end;
    end;

  end;
  lbRangstufe.Visible:=false;
  lblRangstufe.Visible:=false;

  if NeuNummer.Text='' then ShowMessage('Keine freie Kunden-Nr.');

end;

procedure TNeuNrFragen.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TNeuNrFragen.FormActivate(Sender: TObject);
begin
  MerkHint:=Application.OnHint;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  case DateiArt of
    1 : Main.AktStat(gx('2336:neue Adressen-Nr. erfragen'));
    2 : Main.AktStat(gx('2337:neue Lieferanten-Nr. erfragen'));
    3 : Main.AktStat(gx('2338:neue Kunden-Nr. erfragen'));
    4 : Main.AktStat(gx('2339:neue Analyse-Definition-Nr. erfragen'));
    5 : Main.AktStat(gx('2340:neue Ergebnis-Darstellung-Nr. erfragen'));
    6 : Main.AktStat(gx('2341:neue Ergebnistext-Nr. erfragen'));
    7 : Main.AktStat(gx('2342:neue Mitarbeiter-Nr. erfragen'));
    8 : Main.AktStat(gx('2343:neuen Tageszettel erstellen'));
    9 : Main.AktStat(gx('2344:neue Paketpreis-Nr. erfragen'));
    10: Main.AktStat(gx('2345:neue Methoden-Nr. erfragen'));
  end;
end;

procedure TNeuNrFragen.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
  Application.OnHint:=nil;
end;

{s. d. g.}
end.

