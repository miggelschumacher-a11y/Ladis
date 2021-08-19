{i.i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 23.05.2001
  Die Definition der Analysearten wird hier ausgewählt}

//Historie:
//MD 30.10.2012 Analysensuche ohne Berücksichtigung der Struktur
//XF 15.12.2015 Kostenstelleänderungen

unit DefAn1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus;

type
  TDefAnalyseAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    NeueLohnart1: TMenuItem;
    Aendern: TMenuItem;
    Loeschen: TMenuItem;
    N2: TMenuItem;
    Listedrucken1: TMenuItem;
    N1: TMenuItem;
    Panel1: TPanel;
    NeuButton: TSpeedButton;
    HelpButton: TSpeedButton;
    EndButton: TSpeedButton;
    DruButton: TSpeedButton;
    DelButton: TSpeedButton;
    Aktualisieren1: TMenuItem;
    MEnde: TMenuItem;
    HierarchischeDarstellung1: TMenuItem;
    NumerischeDarstellung1: TMenuItem;
    AlphabetischeDarstellung1: TMenuItem;
    N3: TMenuItem;
    HierarchischeDarstellung2: TMenuItem;
    N4: TMenuItem;
    Verwaltungsoptionen1: TMenuItem;
    Kostenstellennderungen1: TMenuItem;
    procedure Run;
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Beenden(Sender: TObject);
    function  SuchSelected : integer;
    procedure NeuButtonClick(Sender: TObject);
    procedure NeuEintrag(var NeuNr,AltNr:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure DelButtonClick(Sender: TObject);
    procedure DrButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SatzEingabe(Nr:integer; NeuFlag:boolean);
    procedure Hierarchie(Sender: TObject);
    procedure Hierarchie_alt(Sender: TObject);
    procedure NumSort(Sender: TObject);
    procedure AlphaSort(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure DatensatzGrossClick(Sender: TObject);
    procedure DatensatzKleinClick(Sender: TObject);
    procedure DatensatzTauschClick(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure AnalysenalsExcelDateiausgeben1Click(Sender: TObject);
    procedure UnterauftragEinwaagealsExcelDatei1Click(Sender: TObject);
    procedure Kostenstellennderungen1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    snr   : integer;  // als Such- und Blätter-Merker
    MerkHint : TNotifyEvent;
    Anzeigeart : integer;
    ErneutAnzeigen: boolean;
    MerkSelected : integer;
    MerkArt : integer;
  public
    { Public-Deklarationen }
    Data : AnalyseType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, DefAn2, Match;

{$R *.DFM}

procedure TDefAnalyseAuswahl.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    13 : if Sender=TreeView then TreeViewClick(Sender);
    27,
    210 : Close;
    208 : MatchClick(nil);
    216 : CheckJobChange(NetJobNr);
    311 : Print;
  end;
end;

procedure TDefAnalyseAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TDefAnalyseAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1034:Auswahl der Analysearten-Definition'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.DefAn1Koord,WFix.DefAn1KoGross,NetJobNr);
end;

//XF 15.12.2015 Beginn
procedure TDefAnalyseAuswahl.Kostenstellennderungen1Click(Sender: TObject);
var
  KostSt_Alt, KostSt_Neu  : integer;
  StrDeaktiv  : string;
  AuchDeaktiv : boolean;
  snr, ii     : integer;
  AnSatz      : AnalyseType;
  maxIter, Iter : integer;
  KSGefunden  : boolean;
begin
    KostSt_Alt:=vali(InputBox('Kostenstellenänderungen (ALT)','Welche Kostenstelle möchten Sie ändern (0=raus)?',''));
    if (KostSt_Alt=0) then exit;

    KostSt_Neu:=vali(InputBox('Kostenstellenänderungen (NEU)','Für welche Kostenstelle (0=raus)?',''));
    if (KostSt_Neu=0) then exit;

    AuchDeaktiv := false;
    StrDeaktiv:=InputBox('Kostenstellenänderungen (Analysearten)','Auch deaktivierten Analysearten (0=raus)?','Nein');
    if (StrDeaktiv='0') then exit;
    AuchDeaktiv := ((StrDeaktiv='ja') or ((StrDeaktiv='JA')));

    StrDeaktiv:=Concat(IntToStr(KostSt_Alt),' / ', IntToStr(KostSt_Neu), ' / ',StrDeaktiv);
    StrDeaktiv:=InputBox('Kostenstellenänderungen (Result)','Alt / Neu / Desktiv', StrDeaktiv);

    if (StrDeaktiv = '') then exit;
    
    // Prozess...
    maxIter := 4;
    Iter := 0;
    for snr:=1 to fFilesize(fAnalyseart)-1 do
    begin
      LoadAnalyseArt(snr,AnSatz);
      if ((AnSatz.Deaktiviert=1) and (Not AuchDeaktiv)) then Continue;
      if (Iter > maxIter) then Continue;
      KSGefunden := false;
      for ii := 1 to 3 do
      begin
        if (AnSatz.Kostenstellen5[ii].Kostenstelle = KostSt_Alt) then
        begin
          StrDeaktiv:=Concat('Kostenstelle: ',IntToStr(KostSt_Alt),' -  Analyse:', IntToStr(AnSatz.Nummer));
          ShowMessage(StrDeaktiv);
          Iter := Iter + 1;
          KSGefunden := true;
          AnSatz.Kostenstellen5[ii].Kostenstelle := KostSt_Neu;
          break; // Jump out of ii Iter...
        end;
      end;
      //
      if (KSGefunden) then
      begin
        SaveAnalyseart(snr, AnSatz);
      end;
      //
    end;
    StrDeaktiv:=Concat('Gelesen / Geändert: ', IntToStr(snr),' - ', IntToStr(Iter));
    ShowMessage(StrDeaktiv);
    //
end;
//XF 15.12.2015 Ende

procedure TDefAnalyseAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  WFix.AnalyseAnzeigeArt:=AnzeigeArt;
  MerkScreenPosSize(self,WFix.DefAn1Koord,WFix.DefAn1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TDefAnalyseAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TDefAnalyseAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TDefAnalyseAuswahl.Run;
begin
  Anzeigeart:=WFix.AnalyseAnzeigeArt; if Anzeigeart>3 then Anzeigeart:=0;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
  //XF 15.12.2015 Beginn
  //Der Benutzer kann der Preis ändern...
  if CheckZugriff(16) then Verwaltungsoptionen1.Visible := true;
  //XF 15.12.2015 Ende
end;

procedure TDefAnalyseAuswahl.NeuEintrag(var NeuNr,AltNr:integer);
var NeuNrFragen: TNeuNrFragen;
    i,Fil,hnr : integer;
begin
  Fil:=Vali(LizPrgNummer);
  if Fil=9999
    then Fil:=1
    else Fil:=Vali(Rights(Stri(Fil),2)); // letzte zwei Stellen aus Programmnummer
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(4,NeuNr);      // neue Nr als Vorgabe und 4=Analysenart
  if NeuNrFragen.ShowModal>0 then;
  AltNr:=NeuNrFragen.ErgAltNr;    // Ergebnis auslesen
  NeuNr:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;            // und das Formular wieder frei geben
  NeuNr:=ValNr(Rights('0'+Stri(Fil),2)+Rights('000000'+Stri(NeuNr),6)+'0');  // 2+6+1: immer filiale +6st+ lfd=0

  AnalyseVz.SetQuickFlag(true);
  snr:=AnalyseVz.ReadInt(NeuNr);
  LoadAnalyseart(snr,Data);
  if Length(Strip(Data.Oberbegriff))>0
    then AltNr:=NeuNr;   // existiert bereits, nicht überschreiben!
  for i:=1 to 9 do       // hier noch die lfd.Korrekturnummer durchsuchen
    begin
      hnr:=ValNr(Rights('0'+Stri(Fil),2)+Rights('000000'+Stri(NeuNr),6)+Rights(Stri(i),1));  // 2+6+1
      if AnalyseVz.ReadInt(hnr)>0
        then AltNr:=hnr;  //  ex. bereits
    end;
  AnalyseVz.SetQuickFlag(false);
end;

procedure TDefAnalyseAuswahl.NeuButtonClick(Sender: TObject);
var i,NeuArt,NeuNr,AltNr,NeuSnr,AltSnr : integer;
    Struktur : StrukturType;
    Match : TMatchAuswahl;
begin
  if CheckZugriffT(11)=false then exit;
  if CheckZugriffT(12)=false then exit;
  if CheckZugriffT(13)=false then exit;
  {if CheckLegitimation(10)=false
    then
      begin
        ZurInfo(gx('1035:Zum Anlegen und Ändern einer Analyse haben Sie keine Berechtigung.'));
        exit;
      end;}
  if Sender=nil
    then NeuArt:=MerkArt
    else
      begin
        i:=Integer(TreeView.Selected.Data);
        NeuArt:=-i;
      end;
  NeuNr:=0;                       // hier ganz neuen Eintrag versuchen
  NeuEintrag(NeuNr,AltNr);        // fragt neue Nummer und Kopiervorlage ab
  Show;
  ActJob(NetJobNr,self);
  if NeuNr=0 then exit;
  NeuSnr:=AnalyseVz.ReadInt(NeuNr);
  if NeuSnr=0
    then
      begin
        InsertIntegerSatz(fAnalyseart,NeuNr,NeuSnr);
        AnalyseVz.InsertInt(NeuNr,NeuSnr);
      end
    else
      begin
        ZurInfo(gx('1036:Die Nummer ')+Stri(NeuNr)+gx('1037: existiert bereits.'));
        exit;
      end;

  if AltNr=0
    then AltSnr:=0
    else AltSnr:=AnalyseVz.ReadInt(AltNr);
  LoadAnalyseart(AltSnr,Data);
  Data.AlteNummer:=0; // 25.05.11 dieses Feld nicht mit übernehmen

  if AltSnr=0
    then
      begin
        Clear(Data,Sizeof(Data));
        SetStr('?',Data.Oberbegriff,SizeOf(Data.Oberbegriff));
      end;
  if Data.Nummer<>NeuNr
    then
      begin
        Data.Nummer:=NeuNr;
        Data.Aenderungsdat:=Now;   // aktuelles Datum+Uhrzeit merken
        Data.AenderungWer:=Zugriff.Kuerzel;
        Data.NeuDat:=Now;                                                       //MD 04.04.2012 Anlegedatum setzen
        Data.NeuWer:=Zugriff.Kuerzel;                                           //MD 04.04.2012 Anleger des Datensatzes merken
        Clear(Data.VkPreis,Sizeof(Data.VkPreis)); // löschen ab 7.7.04
      end;
  if NeuArt=0
    then
      begin
        Application.CreateForm(TMatchAuswahl,Match);
        Match.Init(14,0);
        Match.ShowModal;
        NeuArt:=Match.SuchNummer;
        Match.Free;
      end;
  LoadStruktur(NeuArt,Struktur);
  Data.StrukturKey[1]:=Struktur.Kennung;  // den 1. Eintrag belegen
  fSeek(fAnalyseart,NeuSnr);
  fWrite(fAnalyseart,Data);
  SatzEingabe(NeuNr,true);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TDefAnalyseAuswahl.SatzEingabe(Nr:integer; NeuFlag:boolean);
var Prg : TAnalyseDef;
begin
  if CheckZugriffT(11)=false then exit;
  Application.CreateForm(TAnalyseDef,Prg);
  Prg.Run(Nr,Neuflag);
end;

procedure TDefAnalyseAuswahl.DelButtonClick(Sender: TObject);
var i,j,k,Nr,snr : integer;
    PSatz : ProbenType;
begin
  if CheckZugriffT(14)=false then exit;
  {if CheckLegitimation(10)=false
    then
      begin
        ZurInfo(gx('1038:Für diese Programmfunktion haben Sie keine Berechtigung.'));
        exit;
      end;}

  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then Nr:=MerkSelected
    else Nr:=SuchSelected;
  if Nr<=0 then exit;
  snr:=AnalyseVz.ReadInt(Nr);
  if snr=0 then exit;
  if NetLock(fAnalyseart,snr,NetJobNr)=false then exit;
  LoadAnalyseart(snr,Data);
  j:=0;
  for i:=1 to fFilesize(fProben)-1 do
    begin
      fSeek(fProben,i);
      fRead(fProben,PSatz);
      for k:=1 to MaxPruefAuftrag do
        if PSatz.PruefAuftrag[k].Art=Nr
          then begin j:=j+1; {break;} end;
    end;
  if j>0
    then
      begin
        NetUnlock(fAnalyseart,snr,NetJobNr);
        WinClr(gx('1039:Löschen nicht möglich'));
        WinSet(gx('1040:Das Löschen dieser Analyseart ist nicht mehr möglich,'));
        WinSet(gx('1041:da sie bereits in einer Probe verwendet wurde.'));
        WinSet(gx('1042:Anzahl Datensätze : ')+Stri(j));
        WinShowIcon(0,2,i);
        exit;
      end;
  WinClr(gx('1043:Analyseart löschen'));
  WinSet(gx('1044:Die Analyseart ')+Stri(Data.Nummer)+' = '+Strip(Data.Oberbegriff)+gx('1045: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        AnalyseVz.DeleteInt(Data.Nummer,snr);
        DeleteDatenSatz(fAnalyseart,snr);
      end;
  NetUnlock(fAnalyseart,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TDefAnalyseAuswahl.DrButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    vonnr,bisnr : integer;
    Sofortdruck : boolean;
    procedure Einzelliste;
        var i,nr : integer;
            Drucker : TDru;
            Satz : AnalyseType;
            Film : TFilmanzeige;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1046:Def. Analyse-Arten');
              for nr:=1 to fFilesize(fAnalyseart)-1 do
               with Satz do
                begin
                  fSeek(fAnalyseart,nr);
                  fRead(fAnalyseart,Satz);
                  if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr) and (Length(Strip(Satz.Oberbegriff))>0)
                    then
                      begin
                        StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('1047:Definition der Analysearten'));
                        PrintWord(gx('1048:Analyseart Nr. ')+Stri(nr)+' ');
                        SetStyle(1,0,0);
                        PrintWord(Oberbegriff);
                        SetStyle(-1,0,0);
                        PrintNewline;
                        PrintNewline;
                        SetSchrift(30,0,0,''); // verkleinert
                        PrintXYR(80,-1,gx('1049:letzte Änderung : ')+DateTimeToStr(Aenderungsdat) + ' ' + AenderungWer);
                        SetSchrift(40,0,0,''); // wieder normal
                        PrintTab(1);
                        PrintLine(gx('1050:Analyseart-Nummer  : ')+Stri(nr));
                        PrintLine(gx('1051:Oberbegriff        : ')+Oberbegriff);
                        Printnewline;
                        PrintLine(gx('1052:bestehend aus'));
                        for i:=1 to MaxPruefItems do
                          with Teil[i] do
                           if Length(Strip(BezeichnungD))>0
                            then
                              begin
                                PrintXY(5,-1,Stri(i));
                                PrintXY(9,-1,Strip(BezeichnungD));
                                PrintXY(41,-1,Rights(Space(20)+Strr(MinWertGelbV)+'-'+Strr(MaxWertGelbV),20)+' '+EinheitV);
                                Printnewline;
                              end;

                        PrintNewline;
                        RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
                        PrintNewPage;
                        if Film.Abbruch then break;
                      end;
                end;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Film.Free;
          Drucker.Free;
        end;
    procedure Nummernliste(SortFlag:integer);
        var nr : integer;
            Drucker : TDru;
            Satz : AnalyseType;
            Stl : TStringlist;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1053:Liste der definierten Analysearten'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1054:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                  case SortFlag of
                   0 : begin
                         PrintXY(1,-1,gx('1055:Analyse'));
                         PrintXY(9,-1,gx('1056:Oberbegriff'));
                         PrintXYR(73,-1,gx('1057:VK-Preis'));
                         PrintXY(76,-1,gx('1058:Arten'));
                         PrintNewline;
                       end;
                   1 : begin
                         SetSchrift(32,0,0,'');
                         PrintXY(1,-1,gx('1059:Analyse'));
                         PrintXY(8,-1,gx('1060:Art'));
                         PrintXY(12,-1,gx('1061:Oberbegriff'));
                         PrintNewline;
                       end;
                  end;
                end;
            end;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          Stl:=TStringlist.Create;
          for nr:=1 to fFilesize(fAnalyseart)-1 do
            begin
              fSeek(fAnalyseart,nr);
              fRead(fAnalyseart,Satz);
              if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr) and (Length(Strip(Satz.Oberbegriff))>0)
               then
                if Satz.Deaktiviert=0
                 then
                  case SortFlag of
                   0 : Stl.Add(Rights('00000000'+Stri(Satz.Nummer),8)+Stri(nr));
                   1 : Stl.Add(Lefts(Ups(Strip(Satz.Oberbegriff))+'        ',8)+Stri(nr));
                  end;
            end;
          Stl.Sort;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1062:Liste der Analysearten');

              for nr:=0 to Stl.Count-1 do
                with Satz do
                  begin
                    fSeek(fAnalyseart,Vali(Copy(Stl[nr],9,5)));
                    fRead(fAnalyseart,Satz);
                    if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                      then NewKopf;
                    RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                    case Sortflag of
                     0 : begin
                           PrintXYR(4,-1,Stri(nr));
                           PrintXY(9,-1,Oberbegriff);
                           PrintXYR(73,-1,Rdms(VkPreis[1]));
                           {case StrukturArt_ div 100 of    18.11.2010
                            1 : PrintXY(80,-1,'L');
                            2 : PrintXY(80,-1,'A');
                            3 : PrintXY(80,-1,'S');
                           end;}
                           PrintNewline;
                           PrintNewline;

                         end;
                     1 : begin
                           PrintXY(1,-1,Stri(Satz.Nummer));
                           //PrintXY(8,-1,Stri(Satz.StrukturArt_ div 100)+'.'+Stri(Satz.StrukturArt_ mod 100));
                           PrintXY(12,-1,Oberbegriff);
                           PrintNewline;
                           PrintNewline;
                         end;
                    end;
                    if Film.Abbruch then break;
                  end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Film.Free;
          Drucker.Free;
        end;
    procedure Unterauftragliste(SortFlag:integer);
        var i,m,nr : integer;
            st : string;
            Drucker : TDru;
            Satz : AnalyseType;
            Stl,hStl : TStringlist;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(34,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1063:Unterauftragnehmer und Einwaage'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1064:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,120,PrintNr,1,0,0);
                  SetSchrift(36,0,0,'');
                  PrintXY(1,-1,gx('1065:Analyse'));
                  PrintXY(30,-1,gx('1066:Unterauftragnehmer'));
                  PrintXY(60,-1,gx('1067:Dauer (Tg)'));
                  PrintXY(70,-1,gx('1068:Preis'));
                  PrintXY(80,-1,gx('1069:Einwaage Menge'));
                  PrintNewline;
                end;
            end;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          Stl:=TStringlist.Create;
          for nr:=1 to fFilesize(fAnalyseart)-1 do
            begin
              fSeek(fAnalyseart,nr);
              fRead(fAnalyseart,Satz);
              if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr) and
                 (Length(Strip(Satz.Oberbegriff))>0) and
                 (Satz.Unterauftrag>0) and
                 (Satz.Deaktiviert=0)
                then
                  case SortFlag of
                   0 : Stl.Add(Rights('00000000'+Stri(Satz.Nummer),8)+Stri(nr));
                   1 : Stl.Add(Lefts(Ups(Strip(Satz.Oberbegriff))+'        ',8)+Stri(nr));
                  end;
            end;
          Stl.Sort;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1070:Analysearten');
              hStl:=TStringlist.Create;
              for nr:=0 to Stl.Count-1 do
                with Satz do
                  begin
                    fSeek(fAnalyseart,Vali(Copy(Stl[nr],9,5)));
                    fRead(fAnalyseart,Satz);
                    if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                      then NewKopf;
                    case Sortflag of
                     0,1 : begin
                           PrintXY(1,-1,Stri(Satz.Nummer));
                           PrintXY(7,-1,Strip(Oberbegriff));
                           GetStlFromBuffer(Satz.Unterauftragnehmer,Sizeof(Satz.Unterauftragnehmer),hStl);
                           for i:=0 to hStl.Count-1 do
                             begin
                               st:=hStl[i];
                               PrintXY(30,PrintNr+i,GetStringAbschnitt(st,0));
                               PrintXY(60,PrintNr+i,GetStringAbschnitt(st,1));
                               PrintXY(70,PrintNr+i,GetStringAbschnitt(st,2));
                             end;
                           m:=hStl.Count;
                           GetStlFromBuffer(Satz.Einwaage,Sizeof(Satz.Einwaage),hStl);
                           for i:=0 to hStl.Count-1 do
                             PrintXY(80,PrintNr+i,hStl[i]);
                           i:=hStl.Count;
                           if i>m then m:=i;
                           if m=0 then m:=1;
                           RahmenXY(1,PrintNr,120,PrintNr+m-1,1,0,0);
                           PrintNr:=PrintNr+m;
                         end;
                    end;
                    if Film.Abbruch then break;
                  end;
              hStl.Free;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Film.Free;
          Drucker.Free;
        end;
begin
  DruFrag:=TDruckFrage.Create(Self);
  DruFrag.LabelVon.Caption:=gx('1071:Von Analyseart :');
  DruFrag.LabelBis.Caption:=gx('1072:Bis Analyseart :');
  DruFrag.Caption:=gx('1073:Analyseart-Def.-Liste drucken');
  DruFrag.SortFlag.Visible:=true;
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('1074:Kompletter Stammsatz'));
  DruFrag.ListNr.Items.Add(gx('1075:Kurzliste, 2-zeilig'));
  DruFrag.ListNr.Items.Add(gx('1076:Unterauftrag+Einwaage'));
  DruFrag.ListNr.ItemIndex:=1;  // als Vorgabe
  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  // nun die Liste ausdrucken
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  VonNr:=Vali(DruFrag.Von.Text);
  BisNr:=Vali(DruFrag.Bis.Text);
  case DruFrag.ListNr.ItemIndex of
    0 : Einzelliste;
    1 : Nummernliste(DruFrag.Sortflag.ItemIndex);
    2 : UnterauftragListe(DruFrag.Sortflag.ItemIndex);
  end;
  DruFrag.Free;
end;

procedure TDefAnalyseAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TDefAnalyseAuswahl.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('1077:Zweite Seite vom Hilfesystem'));
end;

procedure TDefAnalyseAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1078:Analysearten - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TDefAnalyseAuswahl.Hierarchie(Sender: TObject);
var j,pn,snr : integer;
    pfound : boolean;
    ps : astring;
    ms : TMemorystream;
    Stl : TStringlist;
    AnSatz : AnalyseType;
    //Struktur : StrukturType;
    n1,n4 : TTreeNode;
    Info : TInfoTextanzeige;
    procedure ZeigePunktUndUnterpunkte(pn,Stufe:integer; n:TTreeNode);
    var i,sn,l,nr,snr : integer;
        b,found : boolean;
        st,sh : astring;
        Satz : StrukturType;
        AnSatz : AnalyseType;
        nx : TTreeNode;
    const le : array [1..5] of byte = (2,4,6,8,0); // Längen, die im Schlüssel gelten
    begin
      Info.Up;
      LoadStruktur(pn,Satz);
      n:=TreeView.Items.AddChildObject(n,'<<'+GetStrukturString(Satz)+'  '+
                                         Strip(Satz.Kuerzel)+'>>',Ptr(-pn));  // als Art merken

      for nr:=0 to (ms.Size div 4)-1 do
        begin
          ms.Position:=nr*4;
          ms.Read(snr,4);
          LoadAnalyseArt(snr,AnSatz);
          b:=false;
          for i:=1 to 5 do
            if AnSatz.StrukturKey[i]=Satz.Kennung then begin b:=true; break; end;
          if b
            then
              if Length(Strip(AnSatz.Oberbegriff))>0
                then
                    begin
                      st:='';
                      if AnSatz.Deaktiviert=1
                        then nx:=n4 // st:=' (deaktiviert)';
                        else nx:=n;
                      TreeView.Items.AddChildObject(nx,Stri(AnSatz.Nummer)+' '+
                                             Strip(AnSatz.Oberbegriff)+st,Ptr(AnSatz.Nummer));
                    end;
        end;


      if not(Stufe in [1..4]) then exit; // es kann keine Unterpunkte mehr geben
      if Satz.Stufe<>Stufe then exit; // Fehler in den Daten, nicht weiter suchen
      l:=le[Stufe];

      Stufe:=Stufe+1;  // auf nächste Stufe schalten
      st:=Stri(Stufe)+Copy(Satz.Kennung,2,10);  // auf nächste Stufe schalten
      st:=Copy(st,1,l);
      sh:=st;  // auf diese Zeichen prüfen
      StrukturVz.SearchStr(st,sn,found);
      while found do
        begin
          if Copy(st,1,l)=sh
            then ZeigePunktUndUnterpunkte(sn,Stufe,n);
          StrukturVz.NextStr(st,sn,found);
          if Copy(st,1,l)<>sh
            then found:=false;
        end;
    end;
begin
  if Sender=HierarchischeDarstellung1 then AnzeigeArt:=0;
  if Sender=HierarchischeDarstellung2 then AnzeigeArt:=3;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fStruktur),gx('1079:Es sind ')+Stri(fFilesize(fAnalyseart)-1)+gx('1080: Datensätze gespeichert'));
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1081:Analysearten'),Ptr(0)); // 0. Stufe = Anker
  TreeView.Items.AddChildObject(n1,gx('1082:<Neuer Eintrag>'),Ptr(-1)); // 1. Unterstufe
  n4:=TreeView.Items.AddObject(n1,gx('1083:<deaktivierte Analysen>'),Ptr(0));

  ms:=TMemorystream.Create;

  if AnzeigeArt=0
    then AnalyseVz.GetSatznrListe(ms)
    else
      begin
        Stl:=TStringlist.Create;
        for snr:=1 to fFilesize(fAnalyseart)-1 do
          begin
            LoadAnalyseArt(snr,AnSatz);
            if (AnSatz.Nummer>0) and (Length(Strip(AnSatz.Oberbegriff))>0)
              then Stl.Add(Lefts(Ups(Strip(AnSatz.Oberbegriff))+'          ',10)+Stri(snr));
          end;
        Stl.Sort;
        ms.Size:=0;
        for snr:=0 to Stl.Count-1 do
          begin
            j:=ValNr(Copy(Stl[snr],11,6));
            ms.Write(j,4);
          end;
        Stl.Free;
      end;
  Info.Up;
  StrukturVz.FirstStr(ps,pn,pfound);
  while pfound do
    begin
      if Copy(ps,1,1)='1'
        then
          begin
            ZeigePunktUndUnterpunkte(pn,1,n1);
            StrukturVz.NextStr(ps,pn,pfound);
          end
        else pfound:=false;
    end;
  ms.Free;
  n1.Expand(true);  // vollständig aufblättern
  n4.Collapse(true); // neu ab 26.07.06
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TDefAnalyseAuswahl.Hierarchie_alt(Sender: TObject);
begin
{var i,h,nr,snr,LastPunkt : integer;
    found : boolean;
    st : string;
    Satz : AnalyseType;
    Struktur : StrukturType;
    n,n1,n2,n3,n4 : TTreeNode;
    Info : TInfoTextanzeige;
    Stl : TStringlist;
begin
  AnzeigeArt:=0;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fAnalyseart)-1,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  Stl:=TStringlist.Create;

  n1:=TreeView.Items.AddObjectFirst(nil,'Analysearten',Ptr(0)); // 0. Stufe = Anker
  TreeView.Items.AddChildObject(n1,'<Neuer Eintrag>',Ptr(-1)); // 1. Unterstufe
  Stl.BeginUpdate;
  for h:=1 to fFilesize(fStruktur)-1 do
    begin
      fSeek(fStruktur,h);
      fRead(fStruktur,Struktur);
      if (Struktur.Punkt>0) and (Length(Strip(Struktur.Kuerzel))>0)
        then Stl.Add(Rights('00000'+Stri(Struktur.Punkt),4));
    end;
  Stl.Sort;
  Stl.EndUpdate;
  Info.SetMax(Stl.Count,'Es sind '+Stri(fFilesize(fAnalyseart)-1)+' Datensätze gespeichert');
  n2:=n1;
  n4:=TreeView.Items.AddObject(n1,'<deaktivierte Analysen>',Ptr(0));
  LastPunkt:=0;
  for h:=0 to Stl.Count-1 do
    begin
      Info.Up;
      i:=Vali(Stl[h]);
      fSeek(fStruktur,i);
      fRead(fStruktur,Struktur);
      if Struktur.Punkt mod 100=0
        then
          begin
            n2:=TreeView.Items.AddChildObject(n1,Strip(Struktur.Kuerzel),Ptr(0));
            LastPunkt:=Struktur.Punkt div 100;
          end
        else
          begin
            if Struktur.Punkt div 100<>LastPunkt
              then
                begin
                  LastPunkt:=Struktur.Punkt div 100;
                  n2:=TreeView.Items.AddChildObject(n1,'Sonstiges-'+Stri(LastPunkt),Ptr(0));
                end;
            n3:=TreeView.Items.AddChildObject(n2,Strip(Struktur.Kuerzel),Ptr(0));
            TreeView.Items.AddChildObject(n3,'<Neuer Eintrag>',
                                             Ptr(-Struktur.Punkt));

            AnalyseVz.FirstInt(nr,snr,found);
            while found do
              begin
                LoadAnalyseArt(snr,Satz);
                if Length(Strip(Satz.Oberbegriff))>0
                  then
                    begin
                      st:='';
                      if Satz.Deaktiviert=1
                        then n:=n4 // st:=' (deaktiviert)';
                        else n:=n3;
                      TreeView.Items.AddChildObject(n,Stri(Satz.Nummer)+' '+
                                             Strip(Satz.Oberbegriff)+st,Ptr(Satz.Nummer));
                    end;
                AnalyseVz.NextInt(nr,snr,found);
              end;
          end;
    end;
  n1.Expand(true);  // vollständig aufblättern
  n4.Collapse(true); // neu ab 26.07.06
  Info.Close;
  Stl.Free;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0); }
end;

procedure TDefAnalyseAuswahl.NumSort(Sender: TObject);
var i,nr,snr : integer;
    found : boolean;
    st : string;
    Satz : AnalyseType;
    n,n1,n4 : TTreeNode;
begin
  AnzeigeArt:=1;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1084:Analysearten (numerisch)'),Ptr(0)); // 0. Stufe = Anker
  n4:=TreeView.Items.AddObject(n1,gx('1085:<deaktivierte Analysen>'),Ptr(0));
  //TreeView.Items.AddChildObject(n1,'<Neuer Eintrag>',Ptr(-1)); // 1. Unterstufe
  AnalyseVz.FirstInt(nr,snr,found);
  while found do
    begin
      LoadAnalyseArt(snr,Satz);
      if Length(Strip(Satz.Oberbegriff))>0
        then
          begin
            st:='<'+GetStrukturStringAusKey(Satz.StrukturKey[1]);
            for i:=2 to 5 do
              if Valr(Satz.StrukturKey[i])>0 then st:=st+','+GetStrukturStringAusKey(Satz.StrukturKey[i]);
            st:=st+'>';
            if Satz.Deaktiviert=1 then n:=n4 else n:=n1;
            TreeView.Items.AddChildObject(n,Stri(Satz.Nummer)+'  '+st+'  '+
                                             Strip(Satz.Oberbegriff),Ptr(Satz.Nummer));
          end;
      AnalyseVz.NextInt(nr,snr,found);
    end;
  n1.Expand(true);  // vollständig aufblättern
  n4.Collapse(true);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TDefAnalyseAuswahl.AlphaSort(Sender: TObject);
var i,nr,snr : integer;
    st : string;
    Satz : AnalyseType;
    n,n1,n4 : TTreeNode;
    Stl : TStringlist;
begin
  AnzeigeArt:=2;
  TreeView.Items.BeginUpdate;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  Stl:=TStringlist.Create;
  for snr:=1 to fFilesize(fAnalyseart)-1 do
    begin
      LoadAnalyseArt(snr,Satz);
      if (Satz.Nummer>0) and (Length(Strip(Satz.Oberbegriff))>0)
        then Stl.Add(Lefts(Ups(Strip(Satz.Oberbegriff))+'          ',10)+Stri(snr));
    end;
  Stl.Sort;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1086:Analysearten (alphabetisch)'),Ptr(0)); // 0. Stufe = Anker
  n4:=TreeView.Items.AddObject(n1,gx('1087:<deaktivierte Analysen>'),Ptr(0));
  //TreeView.Items.AddChildObject(n1,'<Neuer Eintrag>',Ptr(-1)); // 1. Unterstufe
  for nr:=Stl.Count-1 downto 0 do
    begin
      snr:=Vali(Copy(Stl[nr],11,5));
      LoadAnalyseArt(snr,Satz);
      st:='<'+GetStrukturStringAusKey(Satz.StrukturKey[1]);
      for i:=2 to 5 do
        if Valr(Satz.StrukturKey[i])>0 then st:=st+','+GetStrukturStringAusKey(Satz.StrukturKey[i]);
      st:=st+'>';
      if Satz.Deaktiviert=1 then n:=n4 else n:=n1;
      TreeView.Items.AddChildObjectFirst(n,Stri(Satz.Nummer)+'  '+st+'  '+
                                             Strip(Satz.Oberbegriff),Ptr(Satz.Nummer));
    end;
  Stl.Free;
  n1.Expand(true);  // vollständig aufblättern
  n4.Collapse(true);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TDefAnalyseAuswahl.TreeViewClick(Sender: TObject);
var j : integer;
begin
  if Sender=Aendern
    then
      begin
        if MerkSelected=0
          then j:=SuchSelected
          else j:=MerkSelected;      // in Popup gemerkten Wert holen
      end
    else j:=SuchSelected;
  MerkSelected:=0;
  if j>0
    then SatzEingabe(j,false)
    else
      if j<0
        then                      // "Neuen Datensatz" ausgewählt
          begin
            MerkArt:=-j;            // die Art/Struktur steckt in -j
            if (Copy(TreeView.Selected.Text,1,1)='<') and  // irgendwas festes
               (Copy(TreeView.Selected.Text,1,2)<>'<<')    // aber keine Struktur
              then MerkArt:=0;
            NeuButtonClick(nil);
          end;
end;

procedure TDefAnalyseAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  if Sender=HierarchischeDarstellung1 then Anzeigeart:=0;
  if Sender=NumerischeDarstellung1 then Anzeigeart:=1;
  if Sender=AlphabetischeDarstellung1 then Anzeigeart:=2;
  if Sender=HierarchischeDarstellung2 then Anzeigeart:=3;
  case Anzeigeart of
   0,3 : Hierarchie(Sender);
   1 : NumSort(Sender);
   2 : AlphaSort(Sender);
  end;
end;

procedure TDefAnalyseAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
  TreeView.Selected:=TreeView.GetNodeAt(MousePos.x,MousePos.y);
end;

procedure TDefAnalyseAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TDefAnalyseAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TDefAnalyseAuswahl.DatensatzGrossClick(Sender: TObject);
{var i,j,control,nr,sn,zeile : integer;
    AnSatz : AnalyseType;
    PSatz : PruefType;
    Info : TInfoTextanzeige;}
begin
{  WinClr(gx('1088:Analyse um einen Posten erweitern'));
  WinSet(gx('1089:Sie möchten eine Analyse um einen Posten erweitern ?'));
  WinSet(gx('1090:Diese Funktion darf nur angewählt werden, wenn kein weiterer PC im Netz arbeitet.'));
  WinSet(gx('1091:Bitte nur mit größter Sorgfalt weitermachen !'));
  WinShowIcon(2,5,control);
  if control<>0 then exit;
  nr:=ValNr(InputBox(gx('1092:Analyseart eingeben'),gx('1093:Welche Analyse-Nummer vergrößern ?'),''));
  if nr=0 then exit;
  sn:=AnalyseVz.ReadInt(nr);
  if sn=0 then exit;
  GetAnalyseart(nr,AnSatz);
  zeile:=ValNr(InputBox(Strip(AnSatz.Kurztext),
                        gx('1094:Welche Zeile einfügen (1-')+Stri(AnSatz.AnzahlWerte+1)+') ?',''));
  if (Zeile<1) or (Zeile>AnSatz.AnzahlWerte+1) or (Zeile>MaxPruefItems)
    then exit;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.Setmax(fFilesize(fPruef) div 64,gx('1095:Die Probendatei wird durchsucht.'));
  for j:=0 to fFilesize(fPruef)-1 do
    begin
      if (j and $3f)=$3f then Info.Up;
      fSeek(fPruef,j);
      fRead(fPruef,PSatz);
      if PSatz.AnalyseArt=nr
        then
          begin
            for i:=AnSatz.AnzahlWerte downto Zeile do
              PSatz.Messwert[i+1]:=PSatz.Messwert[i];
            Clear(PSatz.Messwert[Zeile],Sizeof(PSatz.Messwert[Zeile]));
            PSatz.Messwert[Zeile].Eingetragen:=2;  // nicht analysiert
            fSeek(fPruef,j);
            fWrite(fPruef,PSatz);
          end;
    end;
  Info.Up;
  for j:=AnSatz.AnzahlWerte downto Zeile do
    AnSatz.Teil[j+1]:=AnSatz.Teil[j];
  Clear(AnSatz.Teil[Zeile],Sizeof(AnSatz.Teil[Zeile]));
  AnSatz.AnzahlWerte:=AnSatz.AnzahlWerte+1;
  SaveAnalyseart(sn,AnSatz);
  Info.Free;
  Delay(0);
  ZurInfo(gx('1096:Die Analyse hat nun ')+Stri(AnSatz.AnzahlWerte)+gx('1097: Messwerte.')+#13#10+
          gx('1098:Alle betroffenen Proben wurden entsprechend erweitert.'));
}
end;

procedure TDefAnalyseAuswahl.DatensatzKleinClick(Sender: TObject);
{var i,j,control,nr,sn,zeile : integer;
    AnSatz : AnalyseType;
    PSatz : PruefType;}
begin
{  WinClr(gx('1099:Analyse um einen Posten verringern'));
  WinSet(gx('1100:Sie möchten einen Meßwert aus einer Analyse streichen ?'));
  WinSet(gx('1101:Diese Funktion darf nur angewählt werden, wenn kein weiterer PC im Netz arbeitet.'));
  WinSet(gx('1102:Bitte nur mit größter Sorgfalt weitermachen !'));
  WinShowIcon(2,5,control);
  if control<>0 then exit;
  nr:=ValNr(InputBox(gx('1103:Analyseart eingeben'),gx('1104:Welche Analyse-Nummer verkleinern ?'),''));
  if nr=0 then exit;
  sn:=AnalyseVz.ReadInt(nr);
  if sn=0 then exit;
  GetAnalyseart(nr,AnSatz);
  zeile:=ValNr(InputBox(Strip(AnSatz.Kurztext),gx('1105:Welche Zeile entfernen (1-')+Stri(AnSatz.AnzahlWerte)+') ?',''));
  if (Zeile<1) or (Zeile>AnSatz.AnzahlWerte)
    then exit;
  for j:=1 to fFilesize(fPruef)-1 do
    begin
      fSeek(fPruef,j);
      fRead(fPruef,PSatz);
      if PSatz.Analyseart=nr
        then
          begin
            for i:=Zeile to AnSatz.AnzahlWerte-1 do
              PSatz.Messwert[i]:=PSatz.Messwert[i+1];
            Clear(PSatz.Messwert[AnSatz.AnzahlWerte],Sizeof(PSatz.Messwert[1]));
            PSatz.Messwert[AnSatz.AnzahlWerte].Eingetragen:=2;  // nicht analysiert
            fSeek(fPruef,j);
            fWrite(fPruef,PSatz);
          end;
    end;
  for j:=Zeile to AnSatz.AnzahlWerte-1 do
    AnSatz.Teil[j]:=AnSatz.Teil[j+1];
  Clear(AnSatz.Teil[AnSatz.AnzahlWerte],Sizeof(AnSatz.Teil[1]));
  AnSatz.AnzahlWerte:=AnSatz.AnzahlWerte-1;
  SaveAnalyseart(sn,AnSatz);
  Delay(0);
  ZurInfo(gx('1106:Die Analyse hat nun ')+Stri(AnSatz.AnzahlWerte)+gx('1107: Messwerte.')+#13#10+
      gx('1108:Alle betroffenen Proben wurden entsprechend verkleinert.'));
 }
end;

procedure TDefAnalyseAuswahl.DatensatzTauschClick(Sender: TObject);
{var j,control,nr,sn,Zeile1,Zeile2 : integer;
    AnSatz,An2Satz : AnalyseType;
    P1Satz,P2Satz : PruefType;}
begin
{  WinClr(gx('1109:Tauschen von Meßwerten in einer Analyse'));
  WinSet(gx('1110:Sie möchten zwei Meßwerte vertauschen ?'));
  WinSet(gx('1111:Diese Funktion darf nur angewählt werden, wenn kein weiterer PC im Netz arbeitet.'));
  WinSet(gx('1112:Bitte nur mit größter Sorgfalt weitermachen !'));
  WinShowIcon(2,5,control);
  if control<>0 then exit;
  nr:=ValNr(InputBox(gx('1113:Analyseart eingeben'),gx('1114:Welche Analyse-Nummer verändern ?'),''));
  if nr=0 then exit;
  sn:=AnalyseVz.ReadInt(nr);
  if sn=0 then exit;
  GetAnalyseart(nr,AnSatz);
  zeile1:=ValNr(InputBox(Strip(AnSatz.Kurztext),gx('1115:1. Eingabe: welche Zeile (1-')+Stri(AnSatz.AnzahlWerte)+') ?',''));
  if (Zeile1<1) or (Zeile1>AnSatz.AnzahlWerte)
    then exit;
  zeile2:=ValNr(InputBox(Strip(AnSatz.Kurztext),gx('1116:2. Eingabe: welche Zeile (1-')+Stri(AnSatz.AnzahlWerte)+') ?',''));
  if (Zeile2<1) or (Zeile2>AnSatz.AnzahlWerte) or (Zeile2=Zeile1)
    then exit;
  for j:=0 to fFilesize(fPruef)-1 do
    begin
      fSeek(fPruef,j);
      fRead(fPruef,P1Satz);
      if P1Satz.Analyseart=nr
        then
          begin
            P2Satz:=P1Satz;
            P2Satz.Messwert[Zeile1]:=P1Satz.Messwert[Zeile2];
            P2Satz.Messwert[Zeile2]:=P1Satz.Messwert[Zeile1];
            fSeek(fPruef,j);
            fWrite(fPruef,P2Satz);
          end;
    end;
  An2Satz:=AnSatz;
  AnSatz.Teil[Zeile1]:=An2Satz.Teil[Zeile2];
  AnSatz.Teil[Zeile2]:=An2Satz.Teil[Zeile1];
  SaveAnalyseart(sn,AnSatz);
  Delay(0);
  ZurInfo(gx('1117:Die Analyse hat ')+Stri(AnSatz.AnzahlWerte)+gx('1118: Messwerte.')+#13#10+
          gx('1119:Alle betroffenen Proben wurden entsprechend verändert.'));
 }
end;

procedure TDefAnalyseAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(23,0);                                                               //MD 30.10.2012
  Prg.ShowModal;
  n1:=Treeview.Items.GetFirstNode;                                              //MD 18.10.2013
  while n1<>nil do
    if ValNr(n1.Text)=Prg.SuchNummer
      then begin n1.Expand(true); n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNext;
//MD 18.10.2013 Beginn
  if n1=nil
    then
      begin
        n1:=Treeview.Items.GetFirstNode;
        n1.Selected:=true;
        n1.MakeVisible;
      end;
//MD 18.10.2013
  Prg.Free;
end;


procedure TDefAnalyseAuswahl.AnalysenalsExcelDateiausgeben1Click(Sender: TObject);
var i,nr,sn,control : integer;
    found : boolean;
    st : string;
    ms : TMemorystream;
    procedure wr(st:string);
    begin
      st:=st+#13#10;
      ms.Write(st[1],Length(st));
    end;
begin
  WinClr(gx('1120:Analysen als Excel-Datei ausgeben'));
  WinSet(gx('1121:Diese Funktion beschreibt die Datei ANALYSEN.TXT im aktuellen LaDIS-Verzeichnis.'));
  WinShowIcon(2,1,control);
  if control<>0 then exit;
  ms:=TMemorystream.Create;
  AnalyseVz.FirstInt(nr,sn,found);
  while found do
    begin
      LoadAnalyseart(sn,Data);
      case Data.WerteDarstellung of
       1..4,7,9,12,16..20 : begin
                 for i:=1 to Data.AnzahlWerte do
                   begin
                     st:='"'+Stri(Data.Nummer)+'";"'+Strip(Data.LangtextD)+'";"'+
                         Stri(i)+'";"'+Strip(Data.Teil[i].BezeichnungD)+'";"'+
                         Strip(Data.Teil[i].EinheitV)+'";';
                     wr(st);
                   end;
               end;
       10 : begin
              for i:=1 to 20 do
                begin
                  st:='"'+Stri(Data.Nummer)+'";"'+Strip(Data.LangtextD)+'";"'+
                      Stri(i)+'";"'+Strip(Data.Teil[i].BezeichnungD)+'";"'+
                      Strip(Data.Teil[i].EinheitV)+'";';
                  wr(st);
                end;
            end;
       5,6,8,11,
       13,15 : begin
              st:='"'+Stri(Data.Nummer)+'";"'+Strip(Data.LangtextD)+gx('1122:";"";"Einzelwerte";"')+
                      Strip(Data.Teil[1].EinheitV)+'";';
              wr(st);
            end;
       14 : begin
              for i:=1 to 19 do
                begin
                  st:='"'+Stri(Data.Nummer)+'";"'+Strip(Data.LangtextD)+'";"'+
                      Stri(i)+'";"'+Strip(Data.Teil[i].BezeichnungD)+'";"'+
                      Strip(Data.Teil[i].EinheitV)+'";';
                  wr(st);
                end;
            end;
      end;
      AnalyseVz.NextInt(nr,sn,found);
    end;
  ms.SaveToFile(NormDirVz+gx('1123:ANALYSEN.TXT'));
  ms.Free;
  ZurInfo(gx('1124:Fertig.'));
end;

procedure TDefAnalyseAuswahl.UnterauftragEinwaagealsExcelDatei1Click(Sender: TObject);
var i,nr,control : integer;
    st,ps : string;
    ms : TMemorystream;
    Stl,hStl1,hStl2 : TStringlist;
    Satz : AnalyseType;
    procedure wr(st:string);
    begin
      st:=st+#13#10;
      ms.Write(st[1],Length(st));
    end;
begin
  WinClr(gx('1125:Unterauftrag+Einwaage als Excel-Datei ausgeben'));
  WinSet(gx('1126:Diese Funktion beschreibt die Datei ANALYSUE.TXT im aktuellen LaDIS-Verzeichnis.'));
  WinShowIcon(2,1,control);
  if control<>0 then exit;
  ms:=TMemorystream.Create;
  Stl:=TStringlist.Create;
  for nr:=1 to fFilesize(fAnalyseart)-1 do
            begin
              fSeek(fAnalyseart,nr);
              fRead(fAnalyseart,Satz);
              if (Satz.Nummer>0) and
                 (Length(Strip(Satz.Oberbegriff))>0) and
                 (Satz.Unterauftrag>0) and
                 (Satz.Deaktiviert=0)
                then Stl.Add(Rights('00000000'+Stri(Satz.Nummer),8)+Stri(nr));
            end;
  Stl.Sort;
  ps:=gx('1127:"AnalyseNr";"Bezeichnung";"Unterauftragnehmer";"Dauer";"Preis";"Einwaage Menge";');
  wr(ps);
  hStl1:=TStringlist.Create;
  hStl2:=TStringlist.Create;
  for nr:=0 to Stl.Count-1 do
    begin
      fSeek(fAnalyseart,Vali(Copy(Stl[nr],9,5)));
      fRead(fAnalyseart,Satz);
      GetStlFromBuffer(Satz.Unterauftragnehmer,Sizeof(Satz.Unterauftragnehmer),hStl1);
      GetStlFromBuffer(Satz.Einwaage,Sizeof(Satz.Einwaage),hStl2);
      while hStl1.Count<hStl2.Count do hStl1.Add('||');
      while hStl2.Count<hStl1.Count do hStl2.Add('');
      for i:=0 to hStl1.Count-1 do
        begin
          ps:='"'+Stri(Satz.Nummer)+'";"'+Strip(Satz.Oberbegriff)+'";"';
          st:=hStl1[i];
          ps:=ps+GetStringAbschnitt(st,0)+'";"';
          ps:=ps+GetStringAbschnitt(st,1)+'";"';
          ps:=ps+GetStringAbschnitt(st,2)+'";"';
          ps:=ps+hStl2[i]+'";';
          wr(ps);
        end;
    end;
  hStl1.Free;
  hStl2.Free;
  ms.SaveToFile(NormDirVz+gx('1128:ANALYSUE.TXT'));
  ms.Free;
  ZurInfo(gx('1129:Fertig. ANALYSUE.TXT wurde erstellt.'));
end;

{s.d.g.}

end.
