{i.i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 11.08.1997
  Die Betrieb-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//MD 05.08.2011 Speichergröße aus dem FastMemoryManager eingeführt
//MD 07.09.2011 Merker für neuen Datensatz
//MD 25.09.2012 Kundenstammänderungsliste drucken
//MD 15.11.2012 Funktion "Kunden, die eine Zeit nichts beauftragt haben, deaktieren" überarbeitet
//MD 03.12.2013 Feld Land aus Kundenstamm entfallen
//KAF 27.05.2015 At the moment of create a new client set create date.

unit Kunden1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls,
  Forms, Dialogs, ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus, DateUtils;

type
  TKundenAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    NeueLohnart1: TMenuItem;            
    Aendern: TMenuItem;
    Loeschen: TMenuItem;
    N2: TMenuItem;
    Listedrucken1: TMenuItem;
    N1: TMenuItem;
    HierarchischeDarstellung1: TMenuItem;
    NumSort: TMenuItem;
    AlphaSort: TMenuItem;
    Panel1: TPanel;
    NeuButton: TSpeedButton;
    HelpButton: TSpeedButton;
    EndButton: TSpeedButton;
    DruButton: TSpeedButton;
    DelButton: TSpeedButton;
    N3: TMenuItem;
    Aktualisieren1: TMenuItem;
    MEnde: TMenuItem;
    AuswahlWord1: TMenuItem;
    Auswahltreffen1: TMenuItem;
    SuchenachFirmenname1: TMenuItem;
    SuchenachAnsprechpartner1: TMenuItem;
    SuchenachTelefonNr1: TMenuItem;
    KundenohneDatendeaktivieren1: TMenuItem;
    Kundenpreisspalte1eintragen1: TMenuItem;
    AuswahlOutlook1: TMenuItem;
    Kundenstammnderungsliste1: TMenuItem;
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
    procedure SatzEingabe(Nr:integer; aNeu: Boolean);
    procedure Hierarchie(Sender: TObject);
    procedure TreeViewClick(Sender: TObject);
    procedure NumSortClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure AlphaSortClick(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure AuswahlWord1Click(Sender: TObject);
    procedure Auswahltreffen1Click(Sender: TObject);
    procedure SuchenachFirmenname1Click(Sender: TObject);
    procedure KundenohneDatendeaktivieren1Click(Sender: TObject);
    procedure Kundenpreisspalte1eintragen1Click(Sender: TObject);
    procedure Kundenstammnderungsliste1Click(Sender: TObject);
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
    Data : KundenType;
  end;


implementation

uses Druck1, Funktion, Film, InfoText, Kunden2, Match, uKundeManager;

{$R *.DFM}

procedure TKundenAuswahl.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    13 : if Sender=TreeView then TreeViewClick(Sender);
    27,
    210 : Close;
    203 : SuchenachFirmenname1Click(SuchenachFirmenname1);
    204 : SuchenachFirmenname1Click(SuchenachAnsprechpartner1);
    205 : SuchenachFirmenname1Click(SuchenachTelefonNr1);
    208 : MatchClick(nil);
    216 : CheckJobChange(NetJobNr);
    311 : Print;
  end;
end;

procedure TKundenAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word;
                             Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(8,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TKundenAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1562:Kundenstamm - Auswahl'),0);
  ErneutAnzeigen:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Kunden1Koord,WFix.Kunden1KoGross,NetJobNr);
end;

procedure TKundenAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  WFix.KundenAnzeigeArt:=Anzeigeart;
  MerkScreenPosSize(self,WFix.Kunden1Koord,WFix.Kunden1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TKundenAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

function TKundenAuswahl.SuchSelected : integer;
begin
  Result:=integer(TreeView.Selected.Data);
end;

procedure TKundenAuswahl.Run;
begin
  Anzeigeart:=WFix.KundenAnzeigeArt;
  if Anzeigeart>2 then Anzeigeart:=2;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TKundenAuswahl.NeuEintrag(var NeuNr,AltNr:integer);
var NeuNrFragen: TNeuNrFragen;
begin
  Application.CreateForm(TNeuNrFragen,NeuNrFragen);
  NeuNrFragen.Init(3,NeuNr);      // neue Nr als Vorgabe und 3=Betrieb
  if NeuNrFragen.ShowModal>0 then;
  AltNr:=NeuNrFragen.ErgAltNr;    // Ergebnis auslesen
  NeuNr:=NeuNrFragen.ErgNeuNr;
  NeuNrFragen.Free;            // und das Formular wieder frei geben
  snr:=KundenNrVz.ReadInt(NeuNr);
  LoadKunde(snr,Data);
  if (Data.Nummer>0) and (Length(Strip(Data.KKuerzel))>0)
  then AltNr:=NeuNr   // existiert bereits, nicht überschreiben!
  else begin
    // MS: 22.10.2018
    // Laut Herrn Kastirr mit "Gedruckten Prüfbericht NICHT nötig" initialsieren.
    Data.RechZeit_u_koPBn := Data.RechZeit_u_koPBn + 5;
    Data.NettoTage := 14;
  end;//if

if AltNr=0
then AltNr:=NeuNr;
end;

procedure TKundenAuswahl.NeuButtonClick(Sender: TObject);
var NeuNr,AltNr,NeuSnr,AltSnr : integer;
    Y, M, D : integer;
    CurrDate : TTag;
    MitSatz : ZugriffType;
begin
  if CheckZugriffT(23)=false then exit;
  NeuNr:=0;                       // hier ganz neuen Eintrag versuchen
  NeuEintrag(NeuNr,AltNr);        // fragt neue Nummer und Kopiervorlage ab
  Show;
  ActJob(NetJobNr,self);
  NeuSnr:=KundenNrVz.ReadInt(NeuNr);
  if NeuNr=0 then exit;
  if NeuSnr>0 then exit;
  Data.Nummer:=NeuNr;
  //trace('Neukunde='+Stri(NeuNr));
  InsertIntegerSatz(fKunden,NeuNr,NeuSnr);  // belegt neuen Speicher
  //trace('Neukunde snr='+Stri(NeusNr));

  if AltNr=0
    then AltSnr:=0
    else AltSnr:=KundenNrVz.ReadInt(AltNr);
  LoadKunde(AltSnr,Data);
  if AltSnr=0 then begin
    SetStr(gx('1563:unbekannt'),Data.KKuerzel,SizeOf(Data.KKuerzel));
      // MS 05.01.2021
    Data.FixParaPreisNr := 1;
  end;
  // MS: 22.10.2018
  // Laut Herrn Kastirr mit "Gedruckten Prüfbericht NICHT nötig" initialsieren.
  Data.RechZeit_u_koPBn := Data.RechZeit_u_koPBn + 5;
  //trace('Neukunde Verz.hinzufügen');
  //KundenNrVz.SetTraceFlag(true);
  KundenNrVz.InsertInt(NeuNr,NeuSnr);
  //trace('Neukunde Verz.hinzugefügt');
  //KundenNrVz.SetTraceFlag(false);
  Data.Nummer:=NeuNr;
  Data.Aenderungsdat:=Now;   // aktuelles Datum+Uhrzeit merken
  //trace('Neukunde vorab speichern');

  Y:=YearOf(Now); //KAF 27.05.2015 Save a date and a creator of form.
  M:=MonthOf(Now);
  D:=DayOf(Now);
  CurrDate:=DatumGeti(D,M,Y);
  Data.CreateUser:=Zugriff.Nummer;
  Data.CreateDate:=CurrDate;
  Data.KeineGedruckteRg := true;
  Data.NettoTage := 14;
  SaveKunde(NeuSnr,Data);

  if Length(Strip(Data.KKuerzel))>0
  then KundenSuVz.InsertStr(Data.KKuerzel,NeuSnr);

  if Length(Strip(Data.Firma))>0
  then KundenFiVz.InsertStr(Data.Firma,NeuSnr);

  TKundeManager.StaticSpeicherKunde(Data);
  //trace('Neukunde korrigieren');
    //MD 07.09.2011
  SatzEingabe(NeuNr, true); // true -> Neu
  //AnzeigeRefresh(Sender);
  ErneutAnzeigen:=true;
end;

procedure TKundenAuswahl.SatzEingabe(Nr:integer; aNeu: Boolean);
var Prg : TKundenStamm;
    MMState: TMemoryManagerState;   //MD 05.08.2011
    MSize: Cardinal;                //MD 05.08.2011
begin
  if CheckZugriffT(21)=false
  then exit;
  //trace('Mem='+Stri(AllocMemSize)+' belegt');
  try
    Prg := nil;
    Application.CreateForm(TKundenStamm,Prg);

    if aNeu
    then begin
      Prg.chkGedruckPBNotig.Checked := true;
      Prg.chbKeineGedruckteRg.Checked := true;
    end;//if

    Prg.Run(Nr);
  except
    on E:Exception
    do begin
      LadisMessage(E.Message);

      if(Assigned(Prg))
      then Prg.Close;
    end;
////MD  05.08.2011 Beginn
//  GetMemoryManagerState(MMState);
//  MSize:= MMState.TotalAllocatedMediumBlockSize + mmstate.TotalAllocatedLargeBlockSize;
////MD 05.08.2011 Ende
//    trace('Mem='+Stri(MSize)+' belegt (Kunden1-#4)');  //MD 05.08.2011
//    ZurInfo(sx1(gx('1564:Der Kunde Nr. %1 kann jetzt nicht eingegeben werden.'),Stri(Nr))+#13+
//            gx('1565:Nicht genügend Speicher vorhanden. Bitte später erneut versuchen.'));
  end;
end;

procedure TKundenAuswahl.DelButtonClick(Sender: TObject);
var i,m,LaNr : integer;
    //sh : string;
    //st : shortstring;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then LaNr:=MerkSelected
    else LaNr:=SuchSelected;
  if LaNr<=0 then exit;
  snr:=KundenNrVz.ReadInt(LaNr);
  if snr=0 then exit;
  if CheckZugriffT(24)=false then exit;
  if NetLock(fKunden,snr,NetJobNr)=false then exit;
  LoadKunde(snr,Data);
  WinClr(gx('1567:Kunden löschen'));
  WinSet(gx('1568:Den Kunden ')+stri(Data.Nummer)+' = '+Strip(Data.KKuerzel)+gx('1569: löschen ?'));
  WinShowIcon(1,3,i);
  if i=0
    then
      begin
        KundenNrVz.DeleteInt(Data.Nummer,snr);
        KundenSuVz.DeleteStr(Data.KKuerzel,snr);
        KundenFiVz.DeleteStr(Data.Firma,snr);
        for m:=1 to 10 do
          if Length(Strip(Data.Ansprechpartner[m].Name))>0
            then KundenNaVz.DeleteStr(Data.Ansprechpartner[m].Name,snr);
        {for m:=1 to 10 do
          if Length(Strip(Data.IsdnZugriff[m].IsdnNummer))>0
            then KundenIsVz.DeleteStr(Data.IsdnZugriff[m].IsdnNummer,snr); 24.05.07}
        {for m:=1 to 10 do
          if Length(Strip(Data.Ansprechpartner[m].Telefon))>0
            then
              begin
                st:=Strip(Data.Ansprechpartner[m].Telefon);
                if Lefts(st,1)='-'
                  then
                    begin
                      sh:=Data.Telefon;
                      if Pos('-',sh)>0 then Delete(sh,Pos('-',sh),100);
                      st:=sh+st;  // Vorwahl+Anschluß bereits erledigt
                    end
                  else
                    if Pos('/',st)=0
                      then
                        begin
                          sh:=Data.Telefon;
                          if Pos('/',sh)>0 then Delete(sh,Pos('/',sh)+1,100);
                          st:=sh+st;  // Vorwahl+Anschluß bereits erledigt
                        end;
                st:=TelStringAufbereiten(st);
                if Length(st)>0
                  then KundenIsVz.DeleteStr(st,snr);
              end; 24.05.07}

        TKundeManager.StaticLoescheKunde(Data.Nummer);
        DeleteDatenSatz(fKunden,snr);
      end;
  NetUnlock(fKunden,snr,NetJobNr);
  AnzeigeRefresh(nil);
end;

procedure TKundenAuswahl.DrButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    Namesort,vonnr,bisnr : integer;
    Sofortdruck : boolean;
    procedure Einzelliste;
        var nr : integer;
            n1 : TTreeNode;
            ms : TMemorystream;
            Drucker : TDru;
            Satz : KundenType;
            Film : TFilmanzeige;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : KundenNrVz.GetSatznrListe(ms);
            1 : KundenSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=KundenNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1570:Kundenstammsätze');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadKunde(nr,Satz);
                  with Satz do
                   if (Nummer>=Vonnr) and (Nummer<=Bisnr) and (Satz.Deaktiviert=0)
                    then
                      begin
                        StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                        PrintStand(gx('1571:Kunden - Stammsatz'));
                        PrintWord(gx('1572:Kundennr. ')+Stri(Nummer)+' ');
                        SetStyle(1,0,0);
                        PrintWord(Strip(KKuerzel));
                        SetStyle(-1,0,0);
                        PrintNewline;
                        PrintNewline;
                        SetSchrift(30,0,0,''); // verkleinert
                        PrintXYR(80,-1,gx('1573:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
                        SetSchrift(40,0,0,''); // wieder normal
                        PrintTab(1);
                        PrintLine(gx('1574:Kundennummer       : ')+Stri(Nummer));
                        PrintLine(gx('1575:Kürzel             : ')+Strip(KKuerzel));
                        PrintLine(gx('1576:Name               : ')+Strip(Name));
                        PrintLine(gx('1577:Zusatz 1           : ')+Strip(Zusatz1));
                        PrintLine(gx('1578:Zusatz 2           : ')+Strip(Zusatz2));
                        PrintLine(gx('1579:Straße             : ')+Strip(KStrasse));
                        PrintLine(gx('1580:PLZ Ort            : ')+Strip(Ort));
                        PrintLine(gx('1581:Telefon            : ')+Strip(Telefon));
                        PrintLine(gx('1582:Telefax            : ')+Strip(Telefax));
                        PrintNewline;
                        RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
                        PrintNewPage;
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
                end;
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
    procedure Nummernliste;
        var nr : integer;
            Drucker : TDru;
            n1 : TTreeNode;
            ms : TMemorystream;
            Satz : KundenType;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1583:Kundenadressen - Nummernliste'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1584:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
              //  PrintRahmen(5);
                  RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                  PrintXY( 1,-1,gx('1585:Kunden-'));
                  PrintXY(10,-1,gx('1586:Kürzel'));
                  PrintXY(60,-1,gx('1587:Telefon'));
                  PrintNr:=PrintNr+1;
                  PrintXY( 1,-1,gx('1588:Nummer '));
                  PrintXY(10,-1,gx('1589:Name und Anschrift'));
                  PrintXY(60,-1,gx('1590:Fax/eMail'));
                  PrintNr:=PrintNr+1;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : KundenNrVz.GetSatznrListe(ms);
            1 : KundenSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=KundenNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1591:Kundenadressen-Kurzliste');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadKunde(nr,Satz);
                  with Satz do
                   if (Nummer>=Vonnr) and (Nummer<=Bisnr) and (Satz.Deaktiviert=0)
                    then
                      begin
                        if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                          then NewKopf;
                        RahmenXY(1,PrintNr,80,PrintNr+4,1,0,0);
                        PrintWord(Stri(Nummer));
                        PrintTab(10); PrintWord(Strip(KKuerzel));
                        PrintNewline;
                        PrintTab(10); PrintWord(Strip(Firma));
                        PrintTab(60); PrintLine(Strip(Telefon));
                        PrintTab(10); PrintWord(Strip(Zusatz1));
                        PrintTab(60); PrintLine(Strip(Telefax));
                        PrintTab(10); PrintLine(Strip(KStrasse));
                        PrintTab(10); PrintWord(Strip(Ort));
                        PrintTab(60); PrintLine(Strip(eMail));
                        PrintNewline;
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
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
    procedure PiVereinbarungliste;
        var i,nr : integer;
            Drucker : TDru;
            n1 : TTreeNode;
            ms : TMemorystream;
            Stl : TStringlist;
            Satz : KundenType;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1592:Vereinbarungen mit Kunden (Probeneingang)'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1593:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                  PrintXY( 1,-1,gx('1594:Kunden-'));
                  PrintXY(10,-1,gx('1595:Kürzel'));
                  PrintXY(60,-1,gx('1596:Telefon'));
                  PrintNr:=PrintNr+1;
                  PrintXY( 1,-1,gx('1597:Nummer '));
                  PrintXY(10,-1,gx('1598:Name und Anschrift'));
                  PrintXY(60,-1,gx('1599:Fax/eMail'));
                  PrintNr:=PrintNr+1;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : KundenNrVz.GetSatznrListe(ms);
            1 : KundenSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=KundenNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          Stl:=TStringlist.Create;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1600:Vereinbarungen Prüfbericht');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadKunde(nr,Satz);
                  GetStlFromBuffer(Satz.ProbeneingangNotizen,Sizeof(Satz.ProbeneingangNotizen),Stl);
                  if Stl.Count>0
                  then
                   if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr) and (Satz.Deaktiviert=0)
                    then
                      begin
                        if (PrintNr=0) or (PrintNr+Stl.Count+1>MaxPageLines)
                          then NewKopf;
                        PrintXY(1,-1,Stri(Satz.Nummer)+'  '+Strip(Satz.KKuerzel));
                        PrintNewline;
                        for i:=0 to Stl.Count-1 do
                          begin
                            PrintXY(15,-1,Stl[i]);
                            PrintNewline;
                          end;
                        RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
                end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Stl.Free;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
    procedure PbVereinbarungliste;
        var i,nr : integer;
            Drucker : TDru;
            n1 : TTreeNode;
            ms : TMemorystream;
            Stl : TStringlist;
            Satz : KundenType;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1601:Vereinbarungen mit Kunden (Prüfbericht)'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1602:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                  PrintXY( 1,-1,gx('1603:Kunden-'));
                  PrintXY(10,-1,gx('1604:Kürzel'));
                  PrintXY(60,-1,gx('1605:Telefon'));
                  PrintNr:=PrintNr+1;
                  PrintXY( 1,-1,gx('1606:Nummer '));
                  PrintXY(10,-1,gx('1607:Name und Anschrift'));
                  PrintXY(60,-1,gx('1608:Fax/eMail'));
                  PrintNr:=PrintNr+1;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : KundenNrVz.GetSatznrListe(ms);
            1 : KundenSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=KundenNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          Stl:=TStringlist.Create;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1609:Vereinbarungen Prüfbericht');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadKunde(nr,Satz);
                  GetStlFromBuffer(Satz.PruefberichtNotizen,Sizeof(Satz.PruefberichtNotizen),Stl);
                  if Stl.Count>0
                  then
                   if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr) and (Satz.Deaktiviert=0)
                    then
                      begin
                        if (PrintNr=0) or (PrintNr+Stl.Count+1>MaxPageLines)
                          then NewKopf;
                        PrintXY(1,-1,Stri(Satz.Nummer)+'  '+Strip(Satz.KKuerzel));
                        PrintNewline;
                        for i:=0 to Stl.Count-1 do
                          begin
                            PrintXY(15,-1,Stl[i]);
                            PrintNewline;
                          end;
                        RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
                end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Stl.Free;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
    procedure FaVereinbarungliste;
        var i,nr : integer;
            Drucker : TDru;
            n1 : TTreeNode;
            ms : TMemorystream;
            Stl : TStringlist;
            Satz : KundenType;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1610:Vereinbarungen mit Kunden (Fakturierung)'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1611:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                  PrintXY( 1,-1,gx('1612:Kunden-'));
                  PrintXY(10,-1,gx('1613:Kürzel'));
                  PrintXY(60,-1,gx('1614:Telefon'));
                  PrintNr:=PrintNr+1;
                  PrintXY( 1,-1,gx('1615:Nummer '));
                  PrintXY(10,-1,gx('1616:Name und Anschrift'));
                  PrintXY(60,-1,gx('1617:Fax/eMail'));
                  PrintNr:=PrintNr+1;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : KundenNrVz.GetSatznrListe(ms);
            1 : KundenSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=KundenNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          Stl:=TStringlist.Create;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1618:Vereinbarungen Prüfbericht');
              ms.Position:=0;
              while ms.Position<ms.Size do
                begin
                  ms.Read(nr,4);
                  LoadKunde(nr,Satz);
                  GetStlFromBuffer(Satz.FaktuNotizen,Sizeof(Satz.FaktuNotizen),Stl);
                  if Stl.Count>0
                  then
                   if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr) and (Satz.Deaktiviert=0)
                    then
                      begin
                        if (PrintNr=0) or (PrintNr+Stl.Count+1>MaxPageLines)
                          then NewKopf;
                        PrintXY(1,-1,Stri(Satz.Nummer)+'  '+Strip(Satz.KKuerzel));
                        PrintNewline;
                        for i:=0 to Stl.Count-1 do
                          begin
                            PrintXY(15,-1,Stl[i]);
                            PrintNewline;
                          end;
                        RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
                end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Stl.Free;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
    procedure Laenderkuerzelliste;
        var nr : integer;
            Drucker : TDru;
            n1 : TTreeNode;
            ms : TMemorystream;
            Stl : TStringlist;
            Satz : KundenType;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1619:Länderkürzel / Kundenzuordnung'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1620:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                  PrintXY( 1,-1,gx('1621:Land-Kz'));
                  PrintXY(10,-1,gx('1622:Kunde-Nr'));
                  PrintXY(20,-1,gx('1623:Kürzel'));
                  PrintNewline;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : KundenNrVz.GetSatznrListe(ms);
            1 : KundenSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=KundenNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          Stl:=TStringlist.Create;
          ms.Position:=0;
          while ms.Position<ms.Size do
            begin
              ms.Read(nr,4);
              LoadKunde(nr,Satz);
              if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr) and (Satz.Deaktiviert=0)
                then Stl.Add(Satz.LandKz+Stri(Satz.Nummer));
            end;
          Stl.Sort;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1624:Länderkürzel/Kundenzuordnung');
              for nr:=0 to Stl.Count-1 do
                begin
                  GetKunde(Vali(Copy(Stl[nr],4,8)),Satz);
                  with Satz do
                   if (Nummer>=Vonnr) and (Nummer<=Bisnr)
                    then
                      begin
                        if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                          then NewKopf;
                        PrintXY(1,-1,Strip(Satz.LandKz));
                        PrintXY(10,-1,Stri(Nummer));
                        PrintXY(20,-1,Strip(KKuerzel));
                        PrintNewline;
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
                end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Stl.Free;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
    procedure Preisstufenliste;
        var nr : integer;
            LastStufe : string;
            Drucker : TDru;
            n1 : TTreeNode;
            ms : TMemorystream;
            Stl : TStringlist;
            Satz : KundenType;
            Film : TFilmanzeige;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1625:Preisstufen und Rabatte'));
                  if (Vonnr>1) or (Bisnr<99999999)
                    then PrintLine(gx('1626:Nummern ')+Stri(Vonnr)+' - '+Stri(Bisnr));
                  RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                  PrintXY( 1,-1,gx('1627:Land-Kz'));
                  PrintXY(10,-1,gx('1628:Kunde-Nr'));
                  PrintXY(20,-1,gx('1629:Kürzel'));
                  PrintXY(40,-1,gx('1630:Firma'));
                  PrintNewline;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          ms:=TMemoryStream.Create;
          case Namesort of
            0 : KundenNrVz.GetSatznrListe(ms);
            1 : KundenSuVz.GetSatznrListe(ms);
            2 : begin
                  ms.Size:=0;
                  n1:=Treeview.TopItem;
                  while n1<>nil do
                    begin
                      if Integer(n1.Data)>0
                        then
                          begin
                            nr:=KundenNrVz.ReadInt(Integer(n1.Data));
                            ms.Write(nr,4);
                          end;
                      n1:=n1.GetNext;
                    end;
                end;
          end;
          Stl:=TStringlist.Create;
          ms.Position:=0;
          while ms.Position<ms.Size do
            begin
              ms.Read(nr,4);
              LoadKunde(nr,Satz);
              if (Satz.Nummer>=Vonnr) and (Satz.Nummer<=Bisnr) and (Satz.Deaktiviert=0)
                then Stl.Add(Rights(Stri(Satz.PreisKategorie),1)+Rdm(Satz.RabattProzent_neu)+
                             Lefts(Ups(Satz.KKuerzel),5)+Stri(Satz.Nummer));
            end;
          Stl.Sort;
          with Drucker do
            begin
              Reset(0);
              Titel:=gx('1631:Preisstufen');
              LastStufe:='';
              for nr:=0 to Stl.Count-1 do
                begin
                  //GetKunde(Vali(Copy(Stl[nr],9,8)),Satz);
                  GetKunde(Vali(Rights(Stl[nr],5)),Satz);
                  with Satz do
                   if (Nummer>=Vonnr) and (Nummer<=Bisnr)
                    then
                      begin
                        if Copy(Stl[nr],1,3)<>LastStufe
                          then
                            begin
                              if Length(LastStufe)>0 then PrintNewline;
                              LastStufe:=Copy(Stl[nr],1,3);
                            end;
                        if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                          then NewKopf;
                        PrintXY(1,-1,Stri(Satz.PreisKategorie));
                        if Satz.RabattProzent_neu>0
                          then PrintXY(4,-1,Strr(Satz.RabattProzent_neu)+'%');
                        PrintXY(10,-1,Stri(Satz.Nummer));
                        PrintXY(20,-1,Strip(Satz.KKuerzel));
                        PrintXY(40,-1,Strip(Satz.Firma));
                        PrintNewline;
                      end;
                  if Film.Abbruch then ms.Position:=ms.Size;
                end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                  if Sofortdruck
                    then Print
                    else Preview;
            end;
          Stl.Free;
          ms.Free;
          Film.Free;
          Drucker.Free;
        end;
begin
  DruFrag:=TDruckFrage.Create(Self);
  DruFrag.LabelVon.Caption:=gx('1632:Von Kunde :');
  DruFrag.LabelBis.Caption:=gx('1633:Bis Kunde :');
  DruFrag.Caption:=gx('1634:Kunden-Liste drucken');
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('1635:Kompletter Stammsatz'));
  DruFrag.ListNr.Items.Add(gx('1636:Kurzliste, 4-zeilig'));
  DruFrag.ListNr.Items.Add(gx('1637:Vereinb. Probeneingang'));
  DruFrag.ListNr.Items.Add(gx('1638:Vereinb. Prüfbericht'));
  DruFrag.ListNr.Items.Add(gx('1639:Vereinb. Fakturierung'));
  DruFrag.ListNr.Items.Add(gx('1640:Länderkürzel-Zuordnung'));
  DruFrag.ListNr.Items.Add(gx('1641:Preisstufen+Rabatte'));
  DruFrag.ListNr.ItemIndex:=1;  // als Vorgabe
  DruFrag.SortFlag.Items.Add(gx('1642:lt. Auswahl'));
  DruFrag.SortFlag.ItemIndex:=2;
  DruFrag.SortFlag.Columns:=2;

  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  if CheckZugriffT(26)=false then begin DruFrag.Free; exit; end;

  // nun die Liste ausdrucken
  NameSort:=DruFrag.SortFlag.ItemIndex;
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  VonNr:=Vali(DruFrag.Von.Text);
  BisNr:=Vali(DruFrag.Bis.Text);
  case DruFrag.ListNr.ItemIndex of
    0 : Einzelliste;
    1 : Nummernliste;
    2 : PiVereinbarungliste;
    3 : PbVereinbarungliste;
    4 : FaVereinbarungliste;
    5 : Laenderkuerzelliste;
    6 : if Legitimation<7   // 12.04.2010 7 statt 8 lt. Mail Fr.Gamradt
          then ZurInfo(gx('1643:Keine Legitimation!'))
          else Preisstufenliste;
  end;
  DruFrag.Free;
end;

procedure TKundenAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TKundenAuswahl.HelpButtonClick(Sender: TObject);
begin
  //HelpAnzeige('Zweite Seite vom Hilfesystem');
end;

procedure TKundenAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('1644:Kunden - Auswahl'));
  if ErneutAnzeigen
    then AnzeigeRefresh(Sender);
end;

procedure TKundenAuswahl.Hierarchie(Sender: TObject);
var i,mx,snr : integer;
    Satz : KundenType;
    n,n1,n2,n3 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=0;
  TreeView.Items.BeginUpdate;
  //Visible:=false;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1645:Aktuelle Kunden'),Ptr(0)); // 0. Stufe = Anker
  n3:=TreeView.Items.AddObject(nil,gx('1646:Vorläufige Kunden'),Ptr(0));
  n2:=TreeView.Items.AddObject(nil,gx('1647:Deaktivierte Kunden'),Ptr(0));
  Info.SetMax(KundenNrVz.Anzahl div 16,gx('1648:Es sind ')+Stri(KundenNrVz.Anzahl)+gx('1649: Kunden gespeichert'));
  ms:=TMemorystream.Create;
  KundenNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadKunde(snr,Satz);

//      Satz.PBSprache := 0;
//      if Satz.Sprache = 0 then
//        Satz.PBSprache := (Satz.PBSprache or cSprachenBitMasks[TSprache.Deutsch]);
//      if Satz.Sprache = 1 then
//        Satz.PBSprache := (Satz.PBSprache or cSprachenBitMasks[TSprache.Englisch]);
//      SaveKunde(snr,Satz);

      if Satz.Deaktiviert=0
        then n:=n1
        else n:=n2;
      if Satz.Sperrflag=2
        then n:=n3;
      TreeView.Items.AddChildObjectFirst(n,Stri(Satz.Nummer)+' '+
                                             Strip(Satz.KKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1650:<Neuer Kunde>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(false);  // vollständig aufblättern
  n2.Collapse(true); // vollständig schließen
  n3.Collapse(true); // vollständig schließen
  if n3.Count=0 then n3.Delete;
  ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TKundenAuswahl.TreeViewClick(Sender: TObject);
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
    then SatzEingabe(j, false) // false -> Nicht neu
    else
      if j=-1 then NeuButtonClick(Sender);  // "Neuen Datensatz" ausgewählt
end;

procedure TKundenAuswahl.AlphaSortClick(Sender: TObject);
var i,mx,snr : integer;
    Satz : KundenType;
    n,n1,n2,n3 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=2;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('1651:Aktuelle Kunden (alphabetisch)'),Ptr(0));
  n3:=TreeView.Items.AddObject(nil,gx('1652:Vorläufige Kunden'),Ptr(0));
  n2:=TreeView.Items.AddObject(nil,gx('1653:Deaktivierte Kunden'),Ptr(0));

  Info.SetMax(KundenSuVz.Anzahl div 16,gx('1654:Es sind ')+Stri(KundenNrVz.Anzahl)+gx('1655: Kunden gespeichert'));
  ms:=TMemorystream.Create;
  KundenSuVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadKunde(snr,Satz);
      if Satz.Deaktiviert=0
        then n:=n1
        else n:=n2;
      if Satz.Sperrflag=2
        then n:=n3;
      TreeView.Items.AddChildObjectFirst(n,Stri(Satz.Nummer)+' '+Strip(Satz.KKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1656:<Neuer Kunde>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(false);  // vollständig aufblättern
  n2.Collapse(true); // vollständig schließen
  n3.Collapse(true); // vollständig schließen
  if n3.Count=0 then n3.Delete;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  ms.Free;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TKundenAuswahl.NumSortClick(Sender: TObject);
var i,mx,snr : integer;
    Satz : KundenType;
    n,n1,n2,n3 : TTreeNode;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=1;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(100,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObject(nil,gx('1657:Aktuelle Kunden (numerisch)'),Ptr(0));
  n3:=TreeView.Items.AddObject(nil,gx('1658:Vorläufige Kunden'),Ptr(0));
  n2:=TreeView.Items.AddObject(nil,gx('1659:Deaktivierte Kunden'),Ptr(0));

  Info.SetMax(KundenNrVz.Anzahl div 16,gx('1660:Es sind ')+Stri(KundenNrVz.Anzahl)+gx('1661: Kunden gespeichert'));
  ms:=TMemorystream.Create;
  KundenNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  for i:=mx-1 downto 0 do
    begin
      if (i and $0f)=$0f then Info.Up;
      ms.Position:=i*4;
      ms.Read(snr,4);
      LoadKunde(snr,Satz);
      if Satz.Deaktiviert=0
        then n:=n1
        else n:=n2;
      if Satz.Sperrflag=2
        then n:=n3;
      TreeView.Items.AddChildObjectFirst(n,Stri(Satz.Nummer)+
               ' '+Strip(Satz.KKuerzel),Ptr(Satz.Nummer));
    end;
  TreeView.Items.AddChildObjectFirst(n1,gx('1662:<Neuer Kunde>'),Ptr(-1)); // 1. Unterstufe
  n1.Expand(false);  // vollständig aufblättern
  n2.Collapse(true); // vollständig schließen
  n3.Collapse(true); // vollständig schließen
  if n3.Count=0 then n3.Delete;
  TreeView.TopItem:=TreeView.Items.GetFirstNode;
  Info.Close;
  ms.Free;
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TKundenAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   0 : Hierarchie(Sender);
   1 : NumSortClick(Sender);
   2 : AlphaSortClick(Sender);
  end;
end;

procedure TKundenAuswahl.TreeViewContextPopup(Sender: TObject;
  MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected;
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
end;

procedure TKundenAuswahl.DruButtonMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TKundenAuswahl.FormResize(Sender: TObject);
begin
  if Width<210 then Width:=220;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TKundenAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(2,0);
  Prg.ShowModal;
  n1:=Treeview.Items.GetFirstNode;
  if n1<>nil then n1:= n1.GetNext;

  while n1<>nil do
    if Integer(n1.Data)=Prg.SuchNummer
      then begin {n1.Expand(true);} n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNextSibling;
  if n1=nil
    then
      begin
        n1:=Treeview.Items.GetFirstNode;
        n1.Selected:=true;
        n1.MakeVisible;
      end;
  Prg.Free;
end;

procedure TKundenAuswahl.AuswahlWord1Click(Sender: TObject);
var i,j,sn,mx,z,Art : integer;
    ok : boolean;
    fn : string;
    Prg : TKundenStamm;
    Auswahl : KundenType;
    ms : TMemorystream;
    fs : TFilestream;
    Info : TInfoTextanzeige;
    KuSatz : KundenType;
    procedure CheckFeldInt(Org,Ausw:integer);
    begin
      if Ausw=0 then exit;
      if Org<>Ausw then ok:=false;
    end;
    procedure CheckFeld(Org,Ausw:astring);
    begin
      Ausw:=Strip(Ausw);
      if Length(Ausw)=0 then exit;
      if Pos(Ups(Ausw),Ups(Org))=0 then ok:=false;
    end;
    procedure WriteFeld(st:astring; mehr:boolean);
    begin
      st:=Strip(st);
      case Art of
       0 : begin   // Semikolon-Trenner
             while Pos(';',st)>0 do Delete(st,Pos(';',st),1);
             if mehr then st:=st+';' else st:=st+#$0d#$0a;
           end;
       1 : begin   // tab-Trenner
             while Pos(#9,st)>0 do Delete(st,Pos(#9,st),1);
             if mehr then st:=st+#9 else st:=st+#$0d#$0a;
           end;
       2 : begin   // csv-Format
             while Pos(#34,st)>0 do Delete(st,Pos(#34,st),1);
             st:='"'+st+'"';
             if mehr then st:=st+',' else st:=st+#$0d#$0a;
           end;
      end;
      fs.Write(st[1],Length(st));
    end;
    procedure WriteWord;
    begin
      WriteFeld(Stri(KuSatz.Nummer),true);
      WriteFeld(KuSatz.KKuerzel,true);
      WriteFeld(KuSatz.Firma,true);
      WriteFeld(KuSatz.Zusatz1,true);
      WriteFeld(KuSatz.Zusatz2,true);
      WriteFeld(KuSatz.KStrasse,true);
      WriteFeld(LandausLandKz(KuSatz.LandKz, True),true);                             //MD 03.12.2013
      WriteFeld(KuSatz.Plz,true);
      WriteFeld(KuSatz.Ort,true);
      WriteFeld(KuSatz.Postfach,true);
      WriteFeld(KuSatz.PostfachPlz,true);
      WriteFeld(KuSatz.Telefon,true);
      WriteFeld(KuSatz.Telefax,true);
      WriteFeld(KuSatz.eMail,true);
      WriteFeld(KuSatz.Internet,true);
      WriteFeld(KuSatz.Rechnungadresse.Firma,true);
      WriteFeld(KuSatz.Rechnungadresse.Zusatz,true);
      WriteFeld(KuSatz.Rechnungadresse.Strasse,true);
      WriteFeld(KuSatz.RgLand,true);
      WriteFeld(KuSatz.Rechnungadresse.Plz,true);
      WriteFeld(KuSatz.Rechnungadresse.Ort,true);
      WriteFeld(KuSatz.BinKuLiNr,true);
      WriteFeld(Stri(KuSatz.Katalog),true);  // Preisliste
      WriteFeld(Stri(KuSatz.Valoo),true);    // Polleninfoblatt
      WriteFeld(DatumStri(KuSatz.PollenInfoDatum),true);
      WriteFeld(Stri(KuSatz.Brief),true);      // Honig
      WriteFeld(Stri(KuSatz.PharmaFlag),true); // Pharma
      WriteFeld(Stri(KuSatz.Mailing1),true);
      WriteFeld(DatumStri(KuSatz.MailDat1),true);
      WriteFeld(Stri(KuSatz.Mailing2),true);
      WriteFeld(DatumStri(KuSatz.MailDat2),true);
      WriteFeld(Stri(KuSatz.Aktion),true);
      WriteFeld(Stri(KuSatz.SperrFlag),false); // gesperrt o. vorläufig 17.08.08
    end;
    procedure WriteWordKopf;
    begin
      WriteFeld(gx('1663:KuNr'),true);
      WriteFeld(gx('1664:Kürzel'),true);
      WriteFeld(gx('1665:Firma'),true);
      WriteFeld(gx('1666:Zusatz'),true);
      WriteFeld(gx('1667:Zusatz2'),true);
      WriteFeld(gx('1668:Strasse'),true);
      WriteFeld(gx('1669:Land'),true);
      WriteFeld(gx('1670:PLZ'),true);
      WriteFeld(gx('1671:Ort'),true);
      WriteFeld(gx('1672:Postfach'),true);
      WriteFeld(gx('1673:PostfachPlz'),true);
      WriteFeld(gx('1674:Telefon'),true);
      WriteFeld(gx('1675:Telefax'),true);
      WriteFeld(gx('1676:eMail'),true);
      WriteFeld(gx('1677:Internet'),true);
      WriteFeld(gx('1678:RgAdrFirma'),true);
      WriteFeld(gx('1679:RgAdrZusatz'),true);
      WriteFeld(gx('1680:RgAdrStrasse'),true);
      WriteFeld(gx('1681:RgAdrLand'),true);
      WriteFeld(gx('1682:RgAdrPlz'),true);
      WriteFeld(gx('1683:RgAdrOrt'),true);
      WriteFeld(gx('1684:BinKuNr'),true);
      WriteFeld(gx('1685:Preisliste'),true);
      WriteFeld(gx('1686:PollenInfo'),true);
      WriteFeld(gx('1687:InfoDatum'),true);
      WriteFeld(gx('1688:Honig'),true);
      WriteFeld(gx('1689:Pharma'),true);
      WriteFeld(gx('1690:Mailing1'),true);
      WriteFeld(gx('1691:MailDat1'),true);
      WriteFeld(gx('1692:Mailing2'),true);
      WriteFeld(gx('1693:MailDat2'),true);
      WriteFeld(gx('1694:Aktion'),true);
      WriteFeld(gx('1695:Sperr1/Vorl2'),false);   // 17.08.08
    end;
begin
  if CheckZugriffT(27)=false then exit;
  Application.CreateForm(TKundenStamm,Prg);
  Prg.Run(0);
  Prg.ShowModal;
  Auswahl:=Prg.Data;
  Prg.Free;
  if Sender=AuswahlOutlook1
    then fn:=Strip(InputBox(gx('1696:Name der Outlook-Adressendatei'),gx('1697:Dateiname für die Outlook-Adressen ?'),gx('1698:OutlookAdr.txt')))
    else fn:=Strip(InputBox(gx('1699:Name der WORD-Adressendatei'),gx('1700:Dateiname für die WORD-Adressen ?'),gx('1701:WordAdr.txt')));
  if Length(fn)=0 then exit;
  try
    fs:=TFileStream.Create(fn,fmCreate or fmShareExclusive);
  except
    ZurInfo(gx('1702:Die Datei ')+fn+gx('1703: kann nicht beschrieben werden.'));
    exit;
  end;
  Art:=0;
  if Sender=AuswahlOutlook1 then Art:=1;  // per Tab trennen
  if Pos('.CSV',Ups(fn))>0 then Art:=2;   //## im CSV-Format "xxx",
  WriteWordKopf;
  ms:=TMemorystream.Create;
  KundenNrVz.GetSatznrListe(ms);
  mx:=ms.Size div 4;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(mx div 16,'');
  z:=0;
  for j:=0 to mx-1 do
    begin
      if (j and $0f)=$0f then Info.Up;
      ms.Position:=j*4;
      ms.Read(sn,4);
      LoadKunde(sn,KuSatz);
      ok:=true;
      if KuSatz.Deaktiviert<>Auswahl.Deaktiviert  // 19.01.2010 auch deaktivierte sind möglich
        then ok:=false;
      CheckFeld(KuSatz.KKuerzel,Auswahl.KKuerzel);
      CheckFeld(KuSatz.Firma,Auswahl.Firma);
      CheckFeld(KuSatz.Zusatz1,Auswahl.Zusatz1);
      CheckFeld(KuSatz.Zusatz2,Auswahl.Zusatz2);
      CheckFeld(KuSatz.KStrasse,Auswahl.KStrasse);
      //CheckFeld(KuSatz.Land,Auswahl.Land);                                    //MD 03.12.2013
      CheckFeld(KuSatz.Plz,Auswahl.Plz);
      CheckFeld(KuSatz.Ort,Auswahl.Ort);
      CheckFeld(KuSatz.Postfach,Auswahl.Postfach);
      CheckFeld(KuSatz.PostfachPlz,Auswahl.PostfachPlz);
      CheckFeld(KuSatz.Telefon,Auswahl.Telefon);
      CheckFeld(KuSatz.Telefax,Auswahl.Telefax);
      CheckFeld(KuSatz.eMail,Auswahl.eMail);
      CheckFeld(KuSatz.Internet,Auswahl.Internet);
      CheckFeld(KuSatz.Konto,Auswahl.Konto);
      CheckFeld(KuSatz.BLZ,Auswahl.BLZ);
      CheckFeld(KuSatz.BankName,Auswahl.Bankname);
      CheckFeld(KuSatz.Version,Auswahl.Version);

      CheckFeldInt(KuSatz.Nummer,Auswahl.Nummer);
      CheckFeldInt(KuSatz.Katalog,Auswahl.Katalog);
      CheckFeldInt(KuSatz.Brief,Auswahl.Brief);
      CheckFeldInt(KuSatz.Valoo,Auswahl.Valoo);
      CheckFeldInt(KuSatz.PollenInfoDatum,Auswahl.PollenInfoDatum);
      CheckFeld(KuSatz.BinKuLiNr,Auswahl.BinKuLiNr);
      CheckFeldInt(KuSatz.PharmaFlag,Auswahl.PharmaFlag);
      CheckFeldInt(KuSatz.Mailing1,Auswahl.Mailing1);
      CheckFeldInt(KuSatz.Mailing2,Auswahl.Mailing2);
      CheckFeldInt(KuSatz.MailDat1,Auswahl.MailDat1);
      CheckFeldInt(KuSatz.MailDat2,Auswahl.MailDat2);
      CheckFeldInt(KuSatz.Aktion,Auswahl.Aktion);
      CheckFeldInt(KuSatz.Sonderkz1,Auswahl.Sonderkz1);
      CheckFeldInt(KuSatz.Sonderkz2,Auswahl.Sonderkz2);
      CheckFeldInt(KuSatz.Sperrflag,Auswahl.Sperrflag);    // 2=vorläufig 1=gesperrt 0=ok=alle
      if KuSatz.Sprache<>Auswahl.Sprache
        then ok:=false;
      //CheckFeldInt(KuSatz.Sprache,Auswahl.Sprache);  bei Deutsch=alle!!
      if ok
        then begin z:=z+1; WriteWord; end;
    end;
  fs.Free;
  ms.Free;
  Info.Free;
  if Sender=AuswahlOutlook1
    then WinClr(gx('1704:Outlook-Adressenimport vorbereitet'))
    else WinClr(gx('1705:WORD-Serienbrief vorbereitet'));
  WinSet(gx('1706:Es wurden ')+stri(z)+gx('1707: Adressen in die Import-Datei ')+fn+gx('1708: geschrieben.'));
  WinShowIcon(0,1,i);
end;

procedure TKundenAuswahl.Auswahltreffen1Click(Sender: TObject);
var ok : boolean;
    n1,n2 : TTreenode;
    Prg : TKundenStamm;
    Auswahl : KundenType;
    Info : TInfoTextanzeige;
    KuSatz : KundenType;
    procedure CheckFeldInt(Org,Ausw:integer);
    begin
      if Ausw=0 then exit;
      if Org<>Ausw then ok:=false;
    end;
    procedure CheckFeld(Org,Ausw:string);
    begin
      Ausw:=Strip(Ausw);
      if Length(Ausw)=0 then exit;
      if Pos(Ups(Ausw),Ups(Org))=0 then ok:=false;
    end;
begin
  Application.CreateForm(TKundenStamm,Prg);
  Prg.Run(0);
  Prg.ShowModal;
  Auswahl:=Prg.Data;
  Prg.Free;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(TreeView.Items.Count,'');
  n1:=TreeView.TopItem;
  n1.Text:=gx('1709:Kunden (mit Einschränkungen)');
  while n1<>nil do
    begin
      Info.Up;
      if Integer(n1.Data)>0
        then
          begin
            GetKunde(Integer(n1.Data),KuSatz);
            ok:=true;
            if KuSatz.Deaktiviert=1 then ok:=false;
            CheckFeld(KuSatz.KKuerzel,Auswahl.KKuerzel);
            CheckFeld(KuSatz.Firma,Auswahl.Firma);
            CheckFeld(KuSatz.Zusatz1,Auswahl.Zusatz1);
            CheckFeld(KuSatz.Zusatz2,Auswahl.Zusatz2);
            CheckFeld(KuSatz.KStrasse,Auswahl.KStrasse);
            //CheckFeld(KuSatz.Land,Auswahl.Land);                              //MD 03.12.2013
            CheckFeld(KuSatz.Plz,Auswahl.Plz);
            CheckFeld(KuSatz.Ort,Auswahl.Ort);
            CheckFeld(KuSatz.Postfach,Auswahl.Postfach);
            CheckFeld(KuSatz.PostfachPlz,Auswahl.PostfachPlz);
            CheckFeld(KuSatz.Telefon,Auswahl.Telefon);
            CheckFeld(KuSatz.Telefax,Auswahl.Telefax);
            CheckFeld(KuSatz.eMail,Auswahl.eMail);
            CheckFeld(KuSatz.Internet,Auswahl.Internet);
            CheckFeld(KuSatz.Konto,Auswahl.Konto);
            CheckFeld(KuSatz.BLZ,Auswahl.BLZ);
            CheckFeld(KuSatz.BankName,Auswahl.Bankname);
            CheckFeld(KuSatz.Version,Auswahl.Version);

            CheckFeldInt(KuSatz.Nummer,Auswahl.Nummer);
            CheckFeldInt(KuSatz.Katalog,Auswahl.Katalog);
            CheckFeldInt(KuSatz.Brief,Auswahl.Brief);
            CheckFeldInt(KuSatz.Valoo,Auswahl.Valoo);
            CheckFeldInt(KuSatz.PollenInfoDatum,Auswahl.PollenInfoDatum);
            CheckFeld(KuSatz.BinKuLiNr,Auswahl.BinKuLiNr);
            CheckFeldInt(KuSatz.PharmaFlag,Auswahl.PharmaFlag);
            CheckFeldInt(KuSatz.Mailing1,Auswahl.Mailing1);
            CheckFeldInt(KuSatz.Mailing2,Auswahl.Mailing2);
            CheckFeldInt(KuSatz.MailDat1,Auswahl.MailDat1);
            CheckFeldInt(KuSatz.MailDat2,Auswahl.MailDat2);
            CheckFeldInt(KuSatz.Aktion,Auswahl.Aktion);
            CheckFeldInt(KuSatz.Sonderkz1,Auswahl.Sonderkz1);
            CheckFeldInt(KuSatz.Sonderkz2,Auswahl.Sonderkz2);
            CheckFeldInt(KuSatz.Sprache,Auswahl.Sprache);

            if ok=false
              then
                begin
                  n2:=n1.GetPrev;
                  n1.Delete;
                  n1:=n2;
                end;
          end;
      n1:=n1.GetNext;
    end;
  TreeView.TopItem.Selected:=true;
  TreeView.TopItem.Expand(true);
  Info.Free;
  TreeView.Items.EndUpdate;
end;

procedure TKundenAuswahl.SuchenachFirmenname1Click(Sender: TObject);
var i : integer;
    Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  i:=2;
  if Sender=SuchenachFirmenname1 then i:=7;
  if Sender=SuchenachAnsprechpartner1 then i:=8;
  if Sender=SuchenachTelefonNr1 then i:=9;
  Prg.Init(i,0);
  Prg.ShowModal;
  n1:=TreeView.TopItem.getFirstChild;
  while n1<>nil do
    if Integer(n1.Data)=Prg.SuchNummer
      then begin n1.Expand(true); n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.GetNext;
  Prg.Free;
end;

procedure TKundenAuswahl.KundenohneDatendeaktivieren1Click(Sender: TObject);
var control,sn,z,vonmj, bismj, mj : integer;
    found,NurDeaktivieren : boolean;
    st,sh,ds,StDat : astring;
    Stl : TStringlist;
    Info : TInfoTextanzeige;

    procedure Kundeneintragen;
    var z,control,KuNr,sn : integer;
        found : boolean;
        Info : TInfoTextanzeige;
        KuSatz : KundenType;
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(ProbenVz.Anzahl div 64,gx('1710:Die Proben werden durchsucht...'));
      Info.SetMax(KundenNrVz.Anzahl,gx('1711:Die Kundensätze werden angepaßt'));
      z:=0;
      KundenNrVz.FirstInt(Kunr,sn,found);
      while found do
        begin
          Info.Up;
          LoadKunde(sn,KuSatz);
          case KuSatz.Deaktiviert of
            1 : if NurDeaktivieren=false
                then
                if Stl.IndexOf(Rights('00000000'+Stri(Kunr),8))>=0
                  then
                    begin
                      KuSatz.Deaktiviert:=0;   // wieder aktivieren, Sonderfunktion 01.01.01
                      SaveKunde(sn,KuSatz);
                      z:=z+1;
                    end;
            else if Stl.IndexOf(Rights('00000000'+Stri(Kunr),8))<0    // aktivierter Kunde nicht aktiv
                then
                  begin
                    KuSatz.Deaktiviert:=1;    // deaktivieren
                    SaveKunde(sn,KuSatz);
                    z:=z+1;
                  end;
          end;
          KundenNrVz.NextInt(Kunr,sn,found);
        end;
      Info.Free;
      WinClr(gx('1712:Kunden aktiviert/deaktiviert'));
      WinSet(gx('1713:Die Probendatei wurde durchsucht und die Kundenstammsätze aktiviert oder deaktiviert.'));
      WinSet(gx('1714:Es wurden ')+Stri(z)+gx('1715: Kundensätze verändert.'));
      WinSet(gx('1716:Zur Zeit sind ')+Stri(Stl.Count)+gx('1717: Kunden aktiv in der Probendatenbank vorhanden.'));
      WinShowIcon(0,1,control);
      if z>0 then AnzeigeRefresh(nil);
    end;
begin
  WinClr(gx('1718:Kunden deaktivieren'));
  WinSet(gx('1719:Mit dieser Funktion werden alle Kunden automatisch deaktiviert, die seit einem bestimmten Datum'));
  WinSet(gx('1720:keinen Datensatz mehr in der laufenden Proben-Datenbank haben.'));
  WinSet(gx('1721:Dieser Vorgang kann einige Zeit dauern, die Kundendatei sollte während des Durchlaufs nicht'));
  WinSet(gx('1722:bearbeitet werden.'));
  WinSet(gx('1723:Im nächsten Schritt wird ein Datum abgefragt, von dem an mindestens eine Probe vorhanden sein muss.'));
  WinSet(gx('1724:Mit dem speziellen Datum "01.01.2001" können alle Kunden wieder aktiviert werden.'));
  WinSet(gx('1725:Möchten Sie mit dieser Funktion beginnen ?'));
  WinShowIcon(3,1,control);
  if control<>0 then exit;
  ds:=DatumStri(DatumVali(Datum)-12*32);                                        //MD 15.11.2012
  ds:=FormDatum(InputBox(gx('1726:aktive Kunden suchen'),gx('1727:Bis zu welchem Datum muß eine Probe existieren?'),ds));
  if ds='00.00.0000' then exit;
  StDat:= ds;
  NurDeaktivieren:=true;
  ds:=Copy(ds,9,2)+Copy(ds,4,2)+Copy(ds,1,2);
  Stl:=TStringlist.Create;
  if ds='010101'
    then // Sonderkennzeichen: alle aktivieren
      begin
        KundenNrVz.GetStlListe(Stl);
        for sn:=0 to Stl.Count-1 do
          Stl[sn]:=Rights('00000000'+Stri(ValNr(Stl[sn])),8);
        NurDeaktivieren:=false;
        KundenEintragen;
        Stl.Free;
        exit;
      end;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(ProbenVz.Anzahl div 64,gx('1728:Die Proben werden durchsucht...'));

  z:=0;
  ProbenVz.FirstStr(st,sn,found);  // Ku8+Dat6+Lfd3=17 Direktzugriff
  while found do
    begin
      z:=z+1;
      if (z and $3f)=$3f then Info.Up;
      if Copy(st,9,6)>=ds
        then
          begin
            sh:=Copy(st,1,8);
            if Stl.IndexOf(sh)=-1
              then Stl.Add(sh);
          end;
      ProbenVz.NextStr(st,sn,found);
    end;
//MD 15.11.2012 Beginn
  VonMj:=GetMjAusDat(DatumVali(StDat));
  BisMj:=GetMjAusDat(DatumVali(Datum));
  if VonMj<GetMJ(5,2011) then VonMj:=GetMj(5,2011);
  if BisMj>GetMJ(1,2050) then BisMj:=GetMj(1,2050);
  Info.SetMax(Bismj-Vonmj,gx('1729:Die Archive werden durchsucht...'));

  for mj:=Vonmj to Bismj do
   begin
     OpenArchiv(mj);
     ArProbenVz.FirstStr(st,sn,found);
     while found do
       begin
         z:=z+1;
         if (z and $3f)=$3f then Info.Up;
         if Copy(st,9,6)>=ds
           then
             begin
               sh:=Copy(st,1,8);
               if Stl.IndexOf(sh)=-1
                 then Stl.Add(sh);
            end;
         ArProbenVz.NextStr(st,sn,found);
       end;
   end;
//MD 15.11.2012 Ende
  Info.Up;
  Info.Free;
  KundenEintragen;
  Stl.Free;
end;

procedure TKundenAuswahl.Kundenpreisspalte1eintragen1Click(Sender: TObject);
var control,zz,sn,Kunr : integer;
    found : boolean;
begin
  WinClr(gx('1730:Preisspalte 1 nachtragen'));
  WinSet(gx('1731:Diese Funktion setzt die Preiskategorie auf 1, falls kein Eintrag vorhanden ist.'));
  WinShowIcon(2,1,control);
  if control<>0 then exit;
  zz:=0;
  KundenNrVz.FirstInt(KuNr,sn,found);
  while found do
    begin
      LoadKunde(sn,Data);
      if Data.PreisKategorie=0
        then
          begin
            Data.PreisKategorie:=1;
            zz:=zz+1;
            SaveKunde(sn,Data);
          end;
      KundenNrVz.NextInt(KuNr,sn,found);
    end;
  ZurInfo(sx1(gx('1732:Fertig. Es wurden %1 Kunden auf Preiskategorie 1 gesetzt.'),Stri(zz)));
end;

//MD 25.09.2012 Beginn
procedure TKundenAuswahl.Kundenstammnderungsliste1Click(Sender: TObject);
        var nr, sn : integer;
            Drucker : TDru;
            Satz : KundenType;
            Film : TFilmanzeige;
            Stl  : TStringList;
            control, I : Integer;
            found : Boolean;
        procedure Newkopf;
            begin
              with Drucker do
                begin
                  if PrintNr>0 then PrintNewPage;
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('5669:KundenStamm - Änderungsliste'));
              //  PrintRahmen(5);
                  RahmenXY(1,PrintNr,80,PrintNr+1,1,0,0);
                  PrintXY( 1,-1,gx('1585:Kunden-'));
                  PrintXY(10,-1,gx('1586:Kürzel'));
                  PrintXY(45,-1,gx('5670:Was wurde geändert'));
                  PrintNr:=PrintNr+1;
                  PrintXY( 1,-1,gx('1588:Nummer '));
                  PrintNr:=PrintNr+1;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          Application.CreateForm(TFilmanzeige,Film);
          Film.Run(0);
          Stl:= TStringList.Create;

          WinClr(gx('5672:Änderungsstatus zurücksetzen'));
          WinSet(gx('5673:Soll der Änderungsstatus zurückgesetzt werden?'));
          WinShowIcon(3,3,control);


          with Drucker do
            begin
              Reset(0);
              Titel:=gx('5671:KundenStamm- Änderungsliste');
              KundenNrVz.Firstint(nr,sn,found);
              while found do
                begin
                  LoadKunde(sn,Satz);
                  GetStlFromBuffer(Satz.Felder_geaendert,SizeOf(Satz.Felder_geaendert),Stl);
                  if (Stl.Count>0) and (Length(Strip(Stl[0]))=0) then Stl.Delete(0);
                  with Satz do
                   if Stl.Count > 0
                    then
                      begin
                        if (PrintNr=0) or (PrintNr+3>MaxPageLines)
                          then NewKopf;
//                        RahmenXY(1,PrintNr,80,PrintNr+4,1,0,0);
                        PrintXY(1,-1,Stri(Nummer));
                        PrintXY(10,-1,Strip(KKuerzel));
                        for I:=0 to Stl.Count-1 do
                          begin
                            PrintXY(45, -1, Strip(Stl[i]));
                            PrintNewLine;
                          end;
                        PrintNewline;
                        if control = 0
                          then
                            Begin
                              Clear(Felder_geaendert,SizeOf(Felder_geaendert));
                              SaveKunde(sn,Satz);
                            end;
                        stl.Clear;
                      end;
                  KundenNrVz.NextInt(nr,sn,found);
                  if Film.Abbruch then Found:= false;
               end;
              PrintNewPage;
              if Film.Abbruch=false
                then
                   Preview;
            end;
          Stl.Free;
          Film.Free;
          Drucker.Free;
        end;


//MD 25.09.2012 Ende

{s.d.g.}
end.
