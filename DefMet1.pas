{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 23.05.2001
  Die Definition der Methoden wird hier ausgewählt}

unit DefMet1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus;

type
  TDefMethodenAuswahl = class(TForm)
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
    procedure NumSort(Sender: TObject);
    procedure AlphaSort(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure AnalysenalsExcelDateiausgeben1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    snr   : integer;  // als Such- und Blätter-Merker
    MerkHint : TNotifyEvent;
    Anzeigeart : integer;
    ErneutAnzeigen: boolean;
    MerkSelected : integer;
  public
    { Public-Deklarationen }
    Data : MethodeType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, DefMet2, Match;

{$R *.DFM}

procedure TDefMethodenAuswahl.Checkinput(Sender: TObject; Control:integer);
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

procedure TDefMethodenAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TDefMethodenAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1279:Auswahl der Methoden-Definition'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.DefAn1Koord,WFix.DefAn1KoGross,NetJobNr);
end;

procedure TDefMethodenAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  //WFix.AnalyseAnzeigeArt:=AnzeigeArt;
  MerkScreenPosSize(self,WFix.DefAn1Koord,WFix.DefAn1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TDefMethodenAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TDefMethodenAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TDefMethodenAuswahl.Run;
begin
  Anzeigeart:=2; //WFix.AnalyseAnzeigeArt; if Anzeigeart>2 then Anzeigeart:=0;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TDefMethodenAuswahl.NeuEintrag(var NeuNr,AltNr:integer);
var NeuNrFragen: TNeuNrFragen;
begin
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(10,NeuNr);      // neue Nr als Vorgabe und 10=Methode
  if NeuNrFragen.ShowModal>0 then;
  AltNr:=NeuNrFragen.ErgAltNr;    // Ergebnis auslesen
  NeuNr:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;            // und das Formular wieder frei geben
  snr:=MethodeNrVz.ReadInt(NeuNr);
  LoadMethode(snr,Data);
  if Length(Strip(Data.Bezeichnung))>0
    then AltNr:=NeuNr;   // existiert bereits, nicht überschreiben!
end;

procedure TDefMethodenAuswahl.NeuButtonClick(Sender: TObject);
var NeuNr,AltNr,NeuSnr,AltSnr : integer;
begin
  if CheckZugriffT(53)=false then exit;
  NeuNr:=0;                       // hier ganz neuen Eintrag versuchen
  NeuEintrag(NeuNr,AltNr);        // fragt neue Nummer und Kopiervorlage ab
  Show;
  ActJob(NetJobNr,self);
  if NeuNr=0 then exit;
  NeuSnr:=MethodeNrVz.ReadInt(NeuNr);
  if NeuSnr=0
    then
      begin
        InsertIntegerSatz(fMethode,NeuNr,NeuSnr);
        MethodeNrVz.InsertInt(NeuNr,NeuSnr);
      end
    else
      begin
        ZurInfo(gx('1280:Die Nummer ')+Stri(NeuNr)+gx('1281: existiert bereits.'));
        exit;
      end;

  if AltNr=0
    then AltSnr:=0
    else AltSnr:=MethodeNrVz.ReadInt(AltNr);
  LoadMethode(AltSnr,Data);
  if AltSnr=0
    then
      begin
        Clear(Data,Sizeof(Data));
        SetStr(gx('1282:unbekannt'),Data.Bezeichnung,SizeOf(Data.Bezeichnung));
      end;
  if Data.Nummer<>NeuNr
    then
      begin
        Data.Nummer:=NeuNr;
        Data.Aenderungsdat:=Now;   // aktuelles Datum+Uhrzeit merken
      end;
  MethodeSuVz.InsertStr(Strip(Data.Bezeichnung),NeuSnr);
  fSeek(fMethode,NeuSnr);
  fWrite(fMethode,Data);
  SatzEingabe(NeuNr,true);
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TDefMethodenAuswahl.SatzEingabe(Nr:integer; NeuFlag:boolean);
var Prg : TDefMethodenEingabe;
begin
  if CheckZugriffT(51)=false then exit;
  Application.CreateForm(TDefMethodenEingabe,Prg);
  Prg.Run(Nr,Neuflag);
end;

procedure TDefMethodenAuswahl.DelButtonClick(Sender: TObject);
var i,j,Nr,snr : integer;
    AnSatz : AnalyseType;
begin
  if CheckZugriffT(53)=false then exit;
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then Nr:=MerkSelected
    else Nr:=SuchSelected;
  if Nr<=0 then exit;
  snr:=MethodeNrVz.ReadInt(Nr);
  if snr=0 then exit;
  if NetLock(fMethode,snr,NetJobNr)=false then exit;
  LoadMethode(snr,Data);
  j:=0;
  for i:=1 to fFilesize(fAnalyseart)-1 do
    begin
      fSeek(fAnalyseart,i);
      fRead(fAnalyseart,AnSatz);
     // for k:=1 to MaxPruefItems do
     //   if AnSatz.Teil[k].Methode=Nr
     //     then begin j:=j+1; {break;} end;
    end;
  if j>0
    then
      begin
              WinClr(gx('1283:Löschen nicht möglich'));
              WinSet(gx('1284:Das Löschen dieser Methode ist nicht mehr möglich,'));
              WinSet(gx('1285:da sie bereits in einer Analysenart verwendet wurde.'));
              WinSet(gx('1286:Anzahl Datensätze : ')+Stri(j));
              WinShowIcon(0,2,i);
              exit;
      end;
  WinClr(gx('1287:Methode löschen'));
  WinSet(gx('1288:Die Methode ')+Stri(Data.Nummer)+' = '+Strip(Data.Bezeichnung)+gx('1289: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        MethodeNrVz.DeleteInt(Data.Nummer,snr);
        MethodeSuVz.DeleteStr(Data.Bezeichnung,snr);
        DeleteDatenSatz(fMethode,snr);
      end;
  NetUnlock(fMethode,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TDefMethodenAuswahl.DrButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    vonnr,bisnr : integer;
    Sofortdruck : boolean;
    procedure Nummernliste(SortFlag:integer);
        var sn,nr : integer;
            Drucker : TDru;
            ms : TMemorystream;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1290:Liste der Methoden'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1291:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                  PrintXY(1,-1,gx('1292:Methode'));
                  PrintXY(9,-1,gx('1293:Bezeichnung'));
                  PrintXY(55,-1,gx('1294:offizielles Kürzel'));
                  PrintXY(78,-1,gx('1295:acc'));
                  PrintNewline;
                end;
            end;
        begin
          Drucker:=TDru.Create(Main.CurrentConString);
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemorystream.Create;
          if SortFlag=0
            then MethodeNrVz.GetSatznrListe(ms)
            else MethodeSuVz.GetSatznrListe(ms);
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1296:Liste der Methoden');
              for sn:=0 to (ms.Size div 4)-1 do
                begin
                  ms.Position:=sn*4;
                  ms.Read(nr,4);
                  LoadMethode(nr,Data);
                  if (Data.Nummer>=Vonnr) and (Data.Nummer<=Bisnr)
                  then
                  begin
                    if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                      then NewKopf;
                    RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                    PrintXYR(4,-1,Stri(nr));
                    PrintXY(9,-1,Strip(Data.Bezeichnung));
                    PrintXY(55,-1,Strip(Data.Methode));
                    //PrintXYR(76,-1,Strip(Data.Verfahren));
                    if Data.AccNac=1
                      then PrintXY(79,-1,'X');
                    PrintNewline;
                    if Length(Strip(Data.VerfahrenD))>0 then Printline(Strip(Data.VerfahrenD));
                    if Length(Strip(Data.VerfahrenE))>0 then Printline(Strip(Data.VerfahrenE));
                    PrintNewline;
                    if Film.Abbruch then break;
                  end;
                end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
begin
  DruFrag:=TDruckFrage.Create(Self);
  DruFrag.LabelVon.Caption:=gx('1297:Von Methode :');
  DruFrag.LabelBis.Caption:=gx('1298:Bis Methode :');
  DruFrag.Caption:=gx('1299:Methoden-Liste drucken');
  DruFrag.SortFlag.Visible:=true;
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('1300:Kurzliste, 2-zeilig'));
  DruFrag.ListNr.ItemIndex:=0;  // als Vorgabe
  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  // nun die Liste ausdrucken
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  VonNr:=Vali(DruFrag.Von.Text);
  BisNr:=Vali(DruFrag.Bis.Text);
  case DruFrag.ListNr.ItemIndex of
    0 : Nummernliste(DruFrag.Sortflag.ItemIndex);
  end;
  DruFrag.Free;
end;

procedure TDefMethodenAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TDefMethodenAuswahl.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('1301:Zweite Seite vom Hilfesystem'));
end;

procedure TDefMethodenAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1302:Methoden - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TDefMethodenAuswahl.Hierarchie(Sender: TObject);
var h,snr : integer;
    Satz : MethodeType;
    n1 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=0;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fMethode)-1,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1303:Methoden'),Ptr(0)); // 0. Stufe = Anker
  Info.SetMax(MethodeNrVz.Anzahl,gx('1304:Es sind ')+Stri(fFilesize(fMethode)-1)+gx('1305: Datensätze gespeichert'));
  ms:=TMemorystream.Create;
  MethodeSuVz.GetSatznrListe(ms);
  for h:=(ms.Size div 4)-1 downto 0 do
    begin
      Info.Up;
      ms.Position:=h*4;
      ms.Read(snr,4);
      LoadMethode(snr,Satz);
      if Length(Strip(Satz.Methode))>0
        then TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+' '+
                                             Strip(Satz.Methode),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1306:<Neuer Eintrag>'),Ptr(-1)); // 1. Unterstufe

  n1.Expand(true);  // vollständig aufblättern
  Info.Close;
  ms.Free;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TDefMethodenAuswahl.NumSort(Sender: TObject);
var h,snr : integer;
    Satz : MethodeType;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
    n1 : TTreeNode;
begin
  AnzeigeArt:=1;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fMethode)-1,'');

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1307:Methoden (numerisch)'),Ptr(0)); // 0. Stufe = Anker
  ms:=TMemorystream.Create;
  MethodeNrVz.GetSatznrListe(ms);
  Info.SetMax(MethodeNrVz.Anzahl,gx('1308:Es sind ')+Stri(fFilesize(fMethode)-1)+gx('1309: Datensätze gespeichert'));
  for h:=(ms.Size div 4)-1 downto 0 do
    begin
      Info.Up;
      ms.Position:=h*4;
      ms.Read(snr,4);
      LoadMethode(snr,Satz);
      if Length(Strip(Satz.Bezeichnung))>0
        then
          begin
            TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+'  '+
                                             Strip(Satz.Bezeichnung),Ptr(Satz.Nummer));
          end;
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1310:<Neuer Eintrag>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  ms.Free;
  Info.Free;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TDefMethodenAuswahl.AlphaSort(Sender: TObject);
var h,snr : integer;
    Satz : MethodeType;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
    n1 : TTreeNode;
begin
  AnzeigeArt:=2;
  TreeView.Items.BeginUpdate;
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(fFilesize(fMethode)-1,'');

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1311:Methoden (alphabetisch)'),Ptr(0)); // 0. Stufe = Anker
  ms:=TMemorystream.Create;
  MethodeSuVz.GetSatznrListe(ms);
  Info.SetMax(MethodeNrVz.Anzahl,gx('1312:Es sind ')+Stri(fFilesize(fMethode)-1)+gx('1313: Datensätze gespeichert'));
  for h:=(ms.Size div 4)-1 downto 0 do
    begin
      Info.Up;
      ms.Position:=h*4;
      ms.Read(snr,4);
      LoadMethode(snr,Satz);
      if Length(Strip(Satz.Bezeichnung))>0
        then
          begin
            TreeView.Items.AddChildObjectFirst(n1,Stri(Satz.Nummer)+'  '+
                                             Strip(Satz.Bezeichnung),Ptr(Satz.Nummer));
          end;
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1314:<Neuer Eintrag>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(true);  // vollständig aufblättern
  ms.Free;
  Info.Free;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TDefMethodenAuswahl.TreeViewClick(Sender: TObject);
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
            NeuButtonClick(nil);
          end;
end;

procedure TDefMethodenAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  if Sender=HierarchischeDarstellung1 then Anzeigeart:=0;
  if Sender=NumerischeDarstellung1 then Anzeigeart:=1;
  if Sender=AlphabetischeDarstellung1 then Anzeigeart:=2;
  case Anzeigeart of
   0 : Hierarchie(Sender);
   1 : NumSort(Sender);
   2 : AlphaSort(Sender);
  end;
end;

procedure TDefMethodenAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
  TreeView.Selected:=TreeView.GetNodeAt(MousePos.x,MousePos.y);
end;

procedure TDefMethodenAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TDefMethodenAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TDefMethodenAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(14,0);
  Prg.ShowModal;
  n1:=TreeView.TopItem.getFirstChild;
  while n1<>nil do
    if ValNr(n1.Text)=Prg.SuchNummer
      then begin n1.Expand(true); n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNext;
  Prg.Free;
end;


procedure TDefMethodenAuswahl.AnalysenalsExcelDateiausgeben1Click(Sender: TObject);
var control : integer;
    //found : boolean;
    //st : string;
    //ms : TMemorystream;
    procedure wr(st:string);
    begin
      st:=st+#13#10;
      //ms.Write(st[1],Length(st));
    end;
begin
  WinClr(gx('1315:Methoden als Excel-Datei ausgeben'));
  WinSet(gx('1316:Diese Funktion beschreibt die Datei METHODEN.TXT im aktuellen LaDIS-Verzeichnis.'));
  WinShowIcon(2,1,control);
  if control<>0 then exit;
  {ms:=TMemorystream.Create;
  AnalyseVz.FirstInt(nr,sn,found);
  while found do
    begin
      LoadMethode(sn,Data);
      case Data.WerteDarstellung of
       1..4,7,9,12,16..20 : begin
                 for i:=1 to Data.AnzahlWerte do
                   begin
                     st:='"'+Stri(Data.Nummer)+'";"'+Strip(Data.LangtextD)+'";"'+
                         Stri(i)+'";"'+Strip(Data.Teil[i].BezeichnungD)+'";"'+
                         Strip(Data.Teil[i].Einheit)+'";';
                     wr(st);
                   end;
               end;
       10 : begin
              for i:=1 to 20 do
                begin
                  st:='"'+Stri(Data.Nummer)+'";"'+Strip(Data.LangtextD)+'";"'+
                      Stri(i)+'";"'+Strip(Data.Teil[i].BezeichnungD)+'";"'+
                      Strip(Data.Teil[i].Einheit)+'";';
                  wr(st);
                end;
            end;
       5,6,8,11,
       13,15 : begin
              st:='"'+Stri(Data.Nummer)+'";"'+Strip(Data.LangtextD)+'";"";"Einzelwerte";"'+
                      Strip(Data.Teil[1].Einheit)+'";';
              wr(st);
            end;
       14 : begin
              for i:=1 to 19 do
                begin
                  st:='"'+Stri(Data.Nummer)+'";"'+Strip(Data.LangtextD)+'";"'+
                      Stri(i)+'";"'+Strip(Data.Teil[i].BezeichnungD)+'";"'+
                      Strip(Data.Teil[i].Einheit)+'";';
                  wr(st);
                end;
            end;
      end;
      AnalyseVz.NextInt(nr,sn,found);
    end;
  ms.SaveToFile(NormDirVz+'ANALYSEN.TXT');
  ms.Free;}
  ZurInfo(gx('1317:Fertig.'));
end;

end.
