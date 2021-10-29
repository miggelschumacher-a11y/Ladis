{i.i.}
unit AusFrage;
//Änderungshistorie:
//MD 28.07.2011 Auch das Proben-Hkz "s. Kunde" berücksichtigen
//MD 02.08.2011 String to aString konvertierung
//MD 05.10.2011 Neue Auswertung zur GVO-Statistik
//MD 07.10.2011 OP-Liste in CSV- Datei speichern
//MD 25.10.2011 Versandliste
//MD 01.11.2011 Offene Probenliste für Kunde
//MD 10.11.2011 Für die Versandliste, die dem UA gegeben wird, einen Tag abziehen
//ES 21.11.2011 Excelausgabe der Kostenstelle und Preis in "Proben-Aller-Kunden"- Statistik
//MD 29.11.2011 Nachuntersuchungen bei Kundenstatistiken berücksichtigen
//MD 07.12.2011 Sortierkriterium bei "offenen Proben" um die Terminzeit erweitert
//MD 29.12.2011 Export aller Prüfberichte eines Prüfauftrags
//MD 27.01.2012 ExcelPiWerteStatistik2 überarbeitet
//MD 03.02.2012 Produktstruktur in "Proben-Aller-Kunden"- Statistik
//MD 10.02.2012 TerminZeil nicht auf Null setzen
//MD 21.02.2012 Neu Auswertung alle Prüfberichte eines Kunden mit Parametern
//MD 18.04.2012 Unterauftrag in "PBs eines Kunden"
//MD 12.10.2012 Erweiterung der "Ergebnisse in Textform" von 40 auf 800 Zeichen
//MD 18.01.2013 Bei "Alle Prüfberichte eines Kunden" Herkunftsland mit ausgeben
//MD 01.10.2013 Proben Stati "OnHold" und "Nachmuster", sowie Anazahl offener Analyse auf "offene Probenliste"
//MD 03.12.2013 Feld Land aus Kundenstamm entfallen
//MD 08.04.2014 Stastistik für das Verterinäramt angepasst
//XF 16.06.2014 Kontrolle von PI in Labor & Autorisierung von PB
//XF 08.02.2019 Add checkbox to send the Open Tests to a DB Worklist

{$WARN UNIT_PLATFORM OFF}
{$WARN SYMBOL_PLATFORM OFF}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons, StdCtrls, ExtCtrls, ComCtrls, FileCtrl,
  Typen, Sonstig, Calls, uUniLabSql;

type
  TAuswertFrage = class(TForm)
    Label1: TLabel;
    TabPage: TPageControl;
    StatusZeile: TStatusBar;
    CheckDrucker: TCheckBox;
    OkButton: TButton;
    ErrButton: TButton;
    TabSheet0: TTabSheet;
    Von331: TEdit;
    Label19: TLabel;
    Label22: TLabel;
    Herkunftsland3: TComboBox;
    Label23: TLabel;
    GrenzwertListe3: TEdit;
    Label24: TLabel;
    Label25: TLabel;
    Analysearten3: TMemo;
    Bis331: TEdit;
    Label20: TLabel;
    Label21: TLabel;
    Label26: TLabel;
    Von332: TEdit;
    Von333: TEdit;
    Label27: TLabel;
    Label28: TLabel;
    Bis332: TEdit;
    Bis333: TEdit;
    KuNr3: TMemo;
    MitPiBox: TCheckBox;
    ExcelName2: TEdit;
    Label11: TLabel;
    TabSheet1: TTabSheet;
    OffenAnalysenMemo: TMemo;
    Label2: TLabel;
    Label3: TLabel;
    Sortierung: TRadioGroup;
    Label4: TLabel;
    Label5: TLabel;
    SuchButton1: TButton;
    TabSheet2: TTabSheet;
    KuVonDat: TEdit;
    KuBisDat: TEdit;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    KuExcel: TEdit;
    Label9: TLabel;
    KuNr: TEdit;
    MitNullwerteBox: TCheckBox;
    Label10: TLabel;
    CheckExcel: TCheckBox;
    TabSheet3: TTabSheet;
    CheckExcel1: TCheckBox;
    VDatum: TEdit;
    Label12: TLabel;
    UAuftrNehmer: TComboBox;
    Label13: TLabel;
    Label14: TLabel;
    CheckNachuntersuchung: TCheckBox;
    TabSheet4: TTabSheet;
    KuNr2: TComboBox;
    Label15: TLabel;
    Label16: TLabel;
    TabSheet5: TTabSheet;                                                       //MD 29.12.2011
    Label17: TLabel;                                                            //MD 29.12.2011
    PANr: TEdit;
    KuDetailliert: TCheckBox;
    TabSheetPiInLabor: TTabSheet;
    TxtPIInLab_PbNummer: TEdit;
    Label18: TLabel;
    LblPIInLab_BenutzerName: TLabel;
    LblPIInLab_DatumZeit: TLabel;
    CmbPIInLab_InAus: TComboBox;
    Label29: TLabel;
    PersonImLaborKuerzelBox: TComboBox;
    LblPIInLab_Mitteilung: TLabel;
    CmdPIInLab_OK: TButton;
    TabSheetPBGenehmingen: TTabSheet;
    LblPBGnhm_Benutzer: TLabel;
    LblPBGnhm_Datum: TLabel;
    LblPBGnhm_Code: TLabel;
    TxtPBGnhm_PbNummer: TEdit;
    CmdPBGnhm_OK: TButton;
    LblPBGnhm_Mitteilung: TLabel;
    ChkPBGnhm_Genehm: TCheckBox;
    LvwPBGnhm_Letztes: TListView;
    CheckWorklistDB: TCheckBox;
    txtDBWorklistName: TEdit;
    cmbUserAnalysisList: TComboBox;
    Label30: TLabel;                                                            //MD 29.12.2011
    procedure Merke;
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Init(Mode:integer);
    procedure FormCreate(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure ErrButtonClick(Sender: TObject);
    procedure CheckDruckerClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDeactivate(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure ProbenStatistik;                      // Mode=1
    procedure OffeneAnalysenStart;                  // Mode=2
    procedure ExcelStatistik;                       // Mode=3
    procedure AlleProbenEinesKundenStatistik;             // init(4)
    procedure AlleProbenEinesKundenStatistik_Para;        // init(13)
    procedure ExcelPiWerteStatistik(DirektFlag:boolean);  // init(5)
    procedure ExcelPiWerteStatistik2;                     // init(6)
    procedure SuchButton1Click(Sender: TObject);
    procedure VeterinaerMeldung;            // init(8)
    procedure ExcelGVOWerteStatistik(DirektFlag:boolean);                       //MD 05.10.2011 -  init(9)
    procedure VersandlisteStart;                                                //MD 25.10.2011 - init(10)
    procedure OffeneAnalysenStart2;                                             //MD 01.11.2011 - init(11)
    procedure ExcelPBvonPA;                                                     //MD 29.12.2011 - init(12)
    procedure TxtPIInLab_PbNummer1OnExit(Sender: TObject);                      //XF 16.06.2014
    procedure PersonImLaborKuerzelBox1OnChange(Sender: TObject);                //XF 16.06.2014
    procedure CmbPIInLab_InAus1OnChange(Sender: TObject);                       //XF 16.06.2014
    procedure CmdPBGnhm_OKClick(Sender: TObject);
    procedure ChkPBGnhm_GenehmClick(Sender: TObject);                           //XF 16.06.2014
    procedure fillCmbListsFromDB;                                               //XF 12.02.2019
    procedure fillOffenAnalysenMemo(Sender: TObject);                           //XF 12.02.2019

  private
    { Private-Deklarationen }
    NetJobNr : integer;
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    MerkMode : integer;
    StlKuerzeln : TStringlist;                                                  //XF 16.06.2014
    KuerzelBox_SelWer : integer;                                                //XF 16.06.2014
    KuerzelBox_SelStatus : integer;                                             //XF 16.06.2014
    NumLstBoxItems : integer;
    FUniLabSql : TdUniLabSql;

  public
    { Public-Deklarationen }
    VonNr,BisNr : integer;
    SortEnable  : boolean;
    Alphasort   : integer;
  end;

implementation

{$R *.DFM}

uses Funktion, Match, Druck1, NetzIO, InfoText, Mvz;

procedure TAuswertFrage.Merke;
begin
  LoadWFix;
  WFix.DruckFrageKoord.X:=Left;
  WFix.DruckFrageKoord.Y:=Top;
  WFix.PrintSofort:=not(CheckDrucker.Checked);
  SaveWFix;
end;

procedure TAuswertFrage.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TAuswertFrage.Init(Mode:integer);
var i,j,k : integer;
    //found : boolean;
    st : astring;
    Stl : TStringlist;
begin
  MerkMode:=Mode;
  MaxIn:=0;
  HelpContext:=0;
  TabSheet0.TabVisible:=false; // zunächst alle auf unsichtbar schalten
  TabSheet1.TabVisible:=false; // zunächst alle auf unsichtbar schalten
  TabSheet2.TabVisible:=false; // zunächst alle auf unsichtbar schalten
  TabSheet3.TabVisible:=false; // zunächst alle auf unsichtbar schalten //MD 25.10.2011
  Tabsheet4.TabVisible:=false; // zunächst alle auf unsichtbar schalten //MD 01.11.2011
  Tabsheet5.TabVisible:=false; // zunächst alle auf unsichtbar schalten //MD 29.12.2011
  TabSheetPiInLabor.TabVisible:=false; // zunächst alle auf unsichtbar schalten //XF 16.06.2014
  TabSheetPBGenehmingen.TabVisible := false; // zunächst alle auf unsichtbar schalten //XF 16.06.2014
  case Mode of
    1,3,
    5,6,7 : begin                             // detaillierte Auswertung
          TabSheet0.TabVisible:=true;
          SetFeld(Von331,0,4);
          SetFeld(Bis331,0,4);
          SetFeld(Von332,0,4);
          SetFeld(Bis332,0,4);
          SetFeld(Von333,0,4);
          SetFeld(Bis333,0,4);
          SetFeld(KuNr3,0,8);
          SetFeld(Herkunftsland3,0,0);
          GrenzwertListe3.Text:='5, 10, 20, 50';  // 0-4, 5-9, 10-19, 20-49, 50-
          case Mode of
           5,
           6,
           7 : begin
                 Excelname2.Text:=gx('540:EXCEL\AUSWERT.TXT');
                 MitNullwerteBox.Visible:=true;
                 MitNullwerteBox.Checked:=false;
                 MitPiBox.Checked:=true;
               end;
           3 : begin
                 GrenzwertListe3.Text:='';
                 Excelname2.Text:=gx('541:EXCEL\AUSWERT.TXT');
                 Label25.Caption:=gx('542:Liste der PIs :');
                 Label24.Caption:=gx('543:Analysenart :');
               end;
          end;
          Stl:=TStringlist.Create;
          calls.GetZusatzStl(izuHerkunftsland,Stl, True);
          Herkunftsland3.Items.Clear;
          Herkunftsland3.Items.Add(gx('544:- alle Länder -'));
          for i:=0 to Stl.Count-1 do
            begin
              st:=Stl[i];
              j:=Pos('=',st);
              if j>0
                then Delete(st,1,j);
              j:=Pos('|',st);
              if j>0
                then
                  begin
                    st:=Strip(Copy(st,j+1,5))+'  '+Strip(Copy(st,1,j-1));
                    Herkunftsland3.Items.Add(st);
                  end;
            end;
          Stl.Free;
          Von331.Text:='01.01.'+Rights(Datum,4);
          Bis331.Text:=Datum;
          SetFeld(CheckDrucker,-1,0);
        end;
    2 : begin                             // offene Proben
          TabSheet1.TabVisible:=true;
          Sortierung.ItemIndex:=1;
          SetFeld(Sortierung,0,8);
          SetFeld(OffenAnalysenMemo,0,8);
          SetFeld(CheckDrucker,-1,0);
          fillCmbListsFromDB();
        end;
    4 : begin                             // alle Proben eines Kunden
          TabSheet2.TabVisible:=true;
          KuExcel.Text:=gx('545:EXCEL\AUSWERT.TXT');
          KuVonDat.Text:='01.01.'+Copy(Datum,7,4);
          KuBisDat.Text:=Datum;
          SetFeld(KuVonDat,0,4);
          SetFeld(KuBisDat,0,4);
          SetFeld(KuNr,0,3);
          SetFeld(KuExcel,0,0);
          SetFeld(CheckDrucker,-1,0);
        end;
    8 : begin  // 28.09.2009 Veterinäramt, Nicht-EU-Proben
          TabSheet2.TabVisible:=true;
          TabSheet2.Caption:=gx('546:Meldung von Proben aus Nicht-EU-Ländern');
          Label8.Visible:=false;
          Label9.Visible:=false;
          KuExcel.Visible:=false;
          KuNr.Visible:=false;
          KuExcel.Text:=gx('547:EXCEL\AUSWERT.TXT');
          KuBisDat.Text:=Datum;
          KuVonDat.Text:=KuBisDat.Text;   // von Samstag letzter Woche bis heute (Freitag)
          while DatumTest(KuVonDat.Text)<>6 do KuVonDat.Text:=DatumStri(DatumVali(KuVonDat.Text)-1);
          SetFeld(KuVonDat,0,4);
          SetFeld(KuBisDat,0,4);
          //SetFeld(KuExcel,0,0);
          SetFeld(CheckDrucker,-1,0);
        end;
//MD 05.10.2011 Beginn
    9 : begin
          Excelname2.Text:=gx('540:EXCEL\AUSWERT.TXT');
          TabSheet0.TabVisible:=true;
          SetFeld(Von331,0,4);
          SetFeld(Bis331,0,4);
          Von332.Visible:= false;
          Bis332.Visible:= false;
          Von333.Visible:= false;
          Bis333.Visible:= false;
          label21.Visible:= false;
          label26.Visible:= false;
          label23.Visible:= false;
          Herkunftsland3.Visible:= false;
          label28.Visible:= false;
          label27.Visible:= false;
          Grenzwertliste3.Visible:= false;
          KuNr3.Visible:= false;
          label22.Visible:= false;
          SetFeld(KuNr3,0,8);
          MitNullwerteBox.Visible:=true;
          MitNullwerteBox.Checked:=true;
          MitPiBox.Checked:=true;
{         SetFeld(Herkunftsland3,0,0);
          Stl:=TStringlist.Create;
          calls.GetZusatzStl(izuHerkunftsland,Stl);
          Herkunftsland3.Items.Clear;
          Herkunftsland3.Items.Add(gx('544:- alle Länder -'));
          for i:=0 to Stl.Count-1 do
            begin
              st:=Stl[i];
              j:=Pos('=',st);
              if j>0
                then Delete(st,1,j);
              j:=Pos('|',st);
              if j>0
                then
                  begin
                    st:=Strip(Copy(st,j+1,5))+'  '+Strip(Copy(st,1,j-1));
                    Herkunftsland3.Items.Add(st);
                  end;
            end;
          Stl.Free;
} //eine Unterscheidung nach Herkunfsland wird nicht benötigt

          Von331.Text:='01.'+ copy(Datum, 4, 2)+'.'+Rights(Datum,4); //aktueller Monat als Vorschlag
          Bis331.Text:=Datum;
          //zwölf Analysearten mit GVO als Vorschlagswerte
          Stl:=TStringlist.Create;
          Stl.Add('11015060');
          Stl.Add('11015070');
          Analysearten3.Lines.clear;
          Analysearten3.Lines.AddStrings(Stl);
          stl.Free;
//          SetFeld(CheckDrucker,-1,0);
        end;
//MD 07.10.2011 Ende

//MD 25.10.2010 Begin
    10 : begin                             // Versandliste
          TabSheet3.TabVisible:=true;
          LoadLieferantenliste(UAuftrNehmer);
          Vdatum.Text:= Datum;
        end;
    11: begin
          TabSheet4.TabVisible:=true;
          LoadKundenListe(KuNr2);
        end;
//MD 25.10.2011 Ende
//MD 29.12.2011 Beginn
    12: begin
          TabSheet5.TabVisible:=true;
        end;
//MD 29.12.2011 Ende
    13 : begin                             // alle Proben eines KuNDEN MIT pARAMETER
          TabSheet2.TabVisible:=true;
          KuDetailliert.Visible:= True;
          KuExcel.Text:=gx('545:EXCEL\AUSWERT_para.TXT');
          KuVonDat.Text:='01.01.'+Copy(Datum,7,4);
          KuBisDat.Text:=Datum;
          SetFeld(KuVonDat,0,4);
          SetFeld(KuBisDat,0,4);
          SetFeld(KuNr,0,3);
          SetFeld(KuExcel,0,0);
          SetFeld(CheckDrucker,-1,0);
        end;
//XF 16.06.2014 Beginn
    14 : begin                             // Eingang-Ausgang von Proben in Labor
          TabSheetPiInLabor.TabVisible:=true;
          LblPIInLab_Mitteilung.Caption := Zugriff.Nachname;
          LblPIInLab_DatumZeit.Caption := Datum;
          CmbPIInLab_InAus.Items.Clear;
          CmbPIInLab_InAus.Items.Add('0 - Nicht im Labor');
          CmbPIInLab_InAus.Items.Add('1 - Eingang');
          CmbPIInLab_InAus.Items.Add('2 - Ausgang');
          CmbPIInLab_InAus.ItemIndex := 1;
          KuerzelBox_SelStatus := ValNr(Lefts(CmbPIInLab_InAus.Text, 1));
          TxtPIInLab_PbNummer.Text := '';
          Label1.Caption := 'Eingang / Ausgang von Proben in Labor';
          CheckDrucker.Visible := false;
          OkButton.Visible := false;
          SetFeld(KuVonDat,0,4);
          SetFeld(KuBisDat,0,4);
          SetFeld(KuNr,0,3);
          SetFeld(KuExcel,0,0);
          SetFeld(CheckDrucker,-1,0);
          //
          Stl:=TStringlist.Create;
          StlKuerzeln:=TStringlist.Create;
          calls.GetZugriffKuerzelStl(Stl, true);
          Stl.Sort;
          k := 0;
          KuerzelBox_SelWer := 0;
          for i:=0 to Stl.Count-1 do
            begin
              StlKuerzeln.Add(Strip(Stl[i]));
              st:=Stl[i];
              j:=Pos(' ',st);
              if j>0 then Delete(st,j+1,3);
              Stl[i]:=st; // ohne Nummer vorneweg gespeichert
              if Strip(Zugriff.Kuerzel)=Strip(st) then
                begin
                  k:=i;
                  KuerzelBox_SelWer := Vali(Rights(StlKuerzeln[i], 3));
                end;
            end;
          if KuerzelBox_SelWer = 0 then
            KuerzelBox_SelWer := Vali(Rights(StlKuerzeln[0], 3));
          PersonImLaborKuerzelBox.Items.Clear;
          PersonImLaborKuerzelBox.Items.Add('');
          PersonImLaborKuerzelBox.Items.AddStrings(Stl);
          PersonImLaborKuerzelBox.ItemIndex := k+1;
          //stl.Free;
        end;
    15 : begin                                 // Prüfberichte genehmingen
          TabSheetPBGenehmingen.TabVisible := true;
          ChkPBGnhm_Genehm.Checked := true;
          LblPBGnhm_Benutzer.Caption := Strip(Zugriff.Vorname) + ' ' + Strip(Zugriff.Nachname);
          LblPBGnhm_Datum.Caption := Datum;
          TxtPBGnhm_PbNummer.Text := '';
          Label1.Caption := 'Prüfberichte Genehmigung';
          CheckDrucker.Visible := false;
          OkButton.Visible := false;
          NumLstBoxItems := 0;
        end;
//XF 16.06.2014 Ende
   else exit;
  end;

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  case mode of
    14 :
      begin
        TxtPIInLab_PbNummer.Visible := true;
        ActiveControl:=TxtPIInLab_PbNummer;
      end;
    15 :
      begin
        TxtPBGnhm_PbNummer.Visible := true;
        ActiveControl:=TxtPBGnhm_PbNummer;
      end;
    else
      begin
        ActiveControl:=OkButton;
      end;
  end;

  Show;
end;

procedure TAuswertFrage.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  FUniLabSql := TdUniLabSql.Create(self);

  NetJobNr:=AddJob(self,gx('548:Drucklisten-Abfrage'),0);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.DruckFrageKoord,NetJobNr);
  StatusZeile.Panels[2].Text:=gx('549:Job ')+stri(NetJobNr);

  CheckDrucker.Checked:=not(WFix.PrintSofort);
  TabPage.ActivePage:=TabSheet0;
end;

procedure TAuswertFrage.Checkinput(Sender: TObject; Control:integer);
var AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Merke; exit; end;
          if Sender=ErrButton then begin exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn;
    1 : AktIn:=MaxIn-2;
    7 : AktIn:=1;
//MD 01.11.2011 Begin
    208 : if (Sender=KuNr) // or (Sender=....)
            then MatchClick(Sender);
//MD 01.11.2011 Ende
    210 : begin Close; exit; end;
     27,
    220 : begin Close; exit; end;
  end;
  if AktIn>0
    then ActiveControl:=InArr[AktIn].Sender;
end;

procedure TAuswertFrage.ChkPBGnhm_GenehmClick(Sender: TObject);
begin
  ActiveControl:=TxtPBGnhm_PbNummer;
end;

procedure TAuswertFrage.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TAuswertFrage.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(0,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TAuswertFrage.OkButtonClick(Sender: TObject);
begin
  Merke;
 try
  ActiveControl:=ErrButton;
  ErrButton.Caption:=gx('550:Be&enden');
  StatusZeile.Panels.Items[1].Text:=gx('551:Der Druckvorgang läuft...');
  OkButton.Enabled:=false;
  ErrButton.Enabled:=false;
  case MerkMode of
   1 : ProbenStatistik;
   2 : OffeneAnalysenStart;
   3 : ExcelStatistik;
   4 : AlleProbenEinesKundenStatistik;
   5 : ExcelPiWerteStatistik(false);  // 17.06.2008 Herr Linkogel
   6 : ExcelPiWerteStatistik2;  // 24.04.2009 Herr Willers
   7 : ExcelPiWerteStatistik(true);  // 17.06.2008 Herr Linkogel
   8 : VeterinaerMeldung; // 28.09.2009 Frau Kutschawski
   9 : ExcelGVOWerteStatistik(true);
   10 : VersandListeStart;                                                      //MD 25.10.2011
   11 : OffeneAnalysenStart2;                                                   //MD 01.11.2011
   12 : ExcelPBvonPA;                                                           //MD 29.12.2011
   13 : AlleProbenEinesKundenStatistik_Para;
     end;
 finally
  StatusZeile.Panels.Items[1].Text:='';
  OkButton.Enabled:=true;
  ErrButton.Enabled:=true;
  ActiveControl:=ErrButton;
 end;
end;

procedure TAuswertFrage.ErrButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TAuswertFrage.CheckDruckerClick(Sender: TObject);
begin
  if OkButton.Showing then OkButton.SetFocus;
end;

procedure TAuswertFrage.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TAuswertFrage.FormActivate(Sender: TObject);
begin
  MerkHint:=Application.OnHint;
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('552:Druckbereich-Abfrage'));
end;

procedure TAuswertFrage.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TAuswertFrage.FormDeactivate(Sender: TObject);
begin
  ShowHint:=false;
end;

procedure TAuswertFrage.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
 { if Sender=KbKontoVon
    then
      begin
        KbKontoVon.Text:='Auswahl';
        case MerkMode of
         5 : Prg.Init(6);  // Sachkonten
         6 : Prg.Init(2);  // Kunden
         7 : Prg.Init(3);  // Liefer
        end;
        Prg.ShowModal;
        KbKontoVon.Text:=Stri(Prg.SuchNummer);
      end
    else ;  }
//MD 01.11.2011 Beginn
  if Sender=KuNr
    then
      begin
        Prg.Init(2,0);
        Prg.ShowModal;
        if Prg.SuchNummer>0
          then (Sender as TEdit).Text:=Stri(Prg.SuchNummer)+' '+Strip(Prg.SuchName);
      end;
//MD 01.11.2011 Ende
  Prg.Free;
end;

procedure TAuswertFrage.ProbenStatistik;  // init(1)
var i,j,NurKuNrMx : integer;
    NurKuNr : array [1..20] of integer;
    DruckArt : integer;
    SofortDruck,MitPi : boolean;
    xfn,st,NurHerkunft : astring;
    mxc : integer;
    Grenzen : array [1..10] of real;
    //Jahre : array [1..3] of integer;
    VonBis : array [1..3] of record von,bis : TTag; end;
    fsExcel : TFileStream;
    Stl : TStringlist;
    HerkunftStl : TStringlist;
    Analyseartenliste : TStringlist;
    Analyseartenteile : TStringlist;
    AnSatz : AnalyseType;
    Drucker : TDru;
    procedure WriteExcel(st:Astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;
    var i,j,k,{l,}n,sn,z,ze,zz,{ArchivJahr,}VonJahr,BisJahr,{mk,kk,}KuNr{,md,ja,mx} : integer;
        //MerkPos,MerkPos2 : int64;
        Anz : array [1..3,0..100,1..11] of integer;
        MerkSatz : record a3,b100,c11 : byte; PiDat:TTag; PiLfd:word; Produkt:char40; end;
        st,sh{,fn} : astring;
        mj{,VonMon,BisMon} : TMonatJahr;
        von,bis : real;
        found{,b},bk : boolean;
        fs : TFileStream;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        AnSatz,hAnSatz : AnalyseType;
        mms : TMemorystream;
        Info : TInfoTextanzeige;
        procedure Newkopf;
        begin
          with Drucker do
            begin
                      if PrintNr>0 then PrintNewpage;
                      Startpage(2,0,0);
                      PrintStand(gx('553:Statistische Auswertung'));
                      if Length(NurHerkunft)>0 then PrintLine(gx('554:Herkunftsland : ')+NurHerkunft);
                      PrintNr:=6;
                      PrintXY(1,-1,gx('555:Analyten'));
                      PrintXY(30,-1,gx('556:Grenzwerte'));
                     {PrintXYR(60,PrintNr-1,'7/'+Stri(Jahre[1]));
                      PrintXYR(60,-1,'-6/'+Stri(Jahre[2]));
                      PrintXYR(70,PrintNr-1,'7/'+Stri(Jahre[2]));
                      PrintXYR(70,-1,'-6/'+Stri(Jahre[3]));
                      PrintXYR(80,-1,'Summe');}
                      SetSchrift(30,0,0,'');
                      if VonBis[1].bis>0
                       then
                        begin
                          PrintXYR(60,PrintNr-1,DatumStri(VonBis[1].Von));
                          PrintXYR(60,-1,'-'+DatumStri(VonBis[1].Bis));
                        end;
                      if VonBis[2].bis>0
                       then
                        begin
                          PrintXYR(70,PrintNr-1,DatumStri(VonBis[2].Von));
                          PrintXYR(70,-1,'-'+DatumStri(VonBis[2].Bis));
                        end;
                      if VonBis[3].bis>0
                       then
                        begin
                          PrintXYR(80,PrintNr-1,DatumStri(VonBis[3].Von));
                          PrintXYR(80,-1,'-'+DatumStri(VonBis[3].Bis));
                        end;
                      SetSchrift(40,0,0,'');
                      PrintNewline;
            end;
        end;
        procedure EineZeile(Wert:real);
        var //i : integer;
            st : astring;
        begin
          with Drucker do
            begin
              if (PrintNr<=1) or (PrintNr>70)
                then
                  begin
                    if PrintNr>1 then PrintNewpage;
                    StartPage(2,0,0);
                    PrintStand(gx('557:Auflistung der Werte'));
                    //PrintXY(1,4,'Analyse '+Stri(AnArt)+' '+Strip(AnSatz.Oberbegriff));
                    //PrintXY(1,5,'Teilbereich '+Stri(AnTeil)+' '+Strip(AnSatz.Teil[AnTeil].BezeichnungD));
                    //PrintXY(1,6,'Zeitraum '+DatumStri(VonPi)+' - '+DatumStri(BisPi));
                    if Length(NurHerkunft)>0 then Printword(gx('558:   Herkunftsland: ')+NurHerkunft);
                    SetSchrift(38,0,0,'');
                    PrintXY(1,8,sx1(gx('559:%1-Nummer'),cxPI));
                    PrintXY(12,8,gx('560:Messwert'));
                    PrintXY(22,8,gx('561:Herkunft'));
                    PrintXY(30,8,gx('562:Bezeichnung der Probe lt. Kunde'));
                    RahmenXY(1,8,80,8,1,0,0);
                    PrintNr:=10;
                  end;
              PrintXY( 1,-1,GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd));
              PrintXY(12,-1,Strr(Wert));
              st:=Strip(Probensatz.HerkunftslandKz);
              if (Length(st)=0) or (st='_') then st:=Strip(KuSatz.LandKz);   //MD 28.07.2011

              {for i:=0 to HerkunftStl.Count-1 do
                begin
                  sh:=HerkunftStl[i];
                  i:=Pos('|',st);
                  if i>0 then if Strip(Copy(sh,j+1,5))=Strip(Probensatz.HerkunftslandKz)
                  j:=
                  if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
                  then begin st:=HerkunftStl[i]; break; end;
              i:=Pos('=',st); if i>0 then Delete(st,1,i);
              i:=Pos('|',st); if i>0 then Delete(st,i,255);}

              {for i:=0 to HerkunftStl.Count-1 do
                if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
                  then begin st:=HerkunftStl[i]; break; end;
              i:=Pos('=',st); if i>0 then Delete(st,1,i);
              i:=Pos('|',st); if i>0 then Delete(st,i,255);}
              PrintXY(22,-1,Copy(Strip(st),1,8));
              PrintXY(30,-1,Lefts(Strip(ProbenSatz.Charge1)+', '+Strip(ProbenSatz.Charge2),54));
              PrintNewline;
              z:=z+1;
            end;
        end;
        procedure EineExcelZeile(Wert:real);
        var i : integer;
            st,sh,hs : astring;
        begin
          {st:='';
          for i:=0 to HerkunftStl.Count-1 do
            if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
              then begin st:=HerkunftStl[i]; break; end;
          i:=Pos('=',st); if i>0 then Delete(st,1,i);
          i:=Pos('|',st); if i>0 then Delete(st,i,255);
          hs:=Strip(st);}
          hs:=Strip(Probensatz.HerkunftslandKz);
          if (Length(hs)=0) or (hs='_') then hs:=Strip(KuSatz.LandKz);   //MD 28.07.2011
          st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          sh:=DatumStri(ProbenSatz.PiDat);
          st:=st+Copy(sh,7,4)+';'+Copy(sh,4,2)+';'+Copy(sh,1,2)+';';
          sh:=Rdms(Wert);
          i:=Pos('.',sh); if i>0 then sh:=Copy(sh,1,i-1)+','+Copy(sh,i+1,255);
          st:=st+sh+';'+
              hs+';'+
              Strip(KuSatz.LandKz)+';'+
              Strip(KuSatz.KKuerzel)+';'+
              Strip(ProbenSatz.Charge1)+';'+
              Strip(ProbenSatz.Charge2)+
              #13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
        procedure Unterposten(b100,c11:integer);
        var k,mx : integer;
            st : astring;
            Stl1,Stl2,Stl3 : TStringlist;
        begin
          with Drucker do
                      begin
                        Stl1:=TStringlist.Create;
                        Stl2:=TStringlist.Create;
                        Stl3:=TStringlist.Create;
                        mms.Position:=0;
                        while mms.Position<mms.Size do
                          begin
                            mms.Read(MerkSatz,Sizeof(MerkSatz));
                            if (MerkSatz.b100=b100) and (MerkSatz.c11=c11)
                             then
                              case MerkSatz.a3 of
                               1 : Stl1.Add(GetPiKey(MerkSatz.PiDat,MerkSatz.PiLfd)+Strip(MerkSatz.Produkt));
                               2 : Stl2.Add(GetPiKey(MerkSatz.PiDat,MerkSatz.PiLfd)+Strip(MerkSatz.Produkt));
                               3 : Stl3.Add(GetPiKey(MerkSatz.PiDat,MerkSatz.PiLfd)+Strip(MerkSatz.Produkt));
                              end;
                          end;
                        Stl1.Sort;
                        Stl2.Sort;
                        Stl3.Sort;
                        mx:=Max(Stl1.Count,Stl2.Count);
                        mx:=Max(mx,Stl3.Count);
                        {for k:=Stl1.Count+1 to mx do Stl1.Add('');
                        for k:=Stl2.Count+1 to mx do Stl2.Add('');
                        for k:=Stl3.Count+1 to mx do Stl3.Add('');}
                        SetSchrift(28,0,0,'');
                        for k:=0 to mx-1 do
                          begin
                            if (PrintNr>70) or (PrintNr=0)
                              then begin Newkopf; SetSchrift(32,0,0,''); end;
                            if k<Stl1.Count
                              then PrintXYR(60,-1,cxPI+Copy(Stl1[k],1,10));
                            if k<Stl2.Count
                              then PrintXYR(70,-1,cxPI+Copy(Stl2[k],1,10));
                            if k<Stl3.Count
                              then PrintXYR(80,-1,cxPI+Copy(Stl3[k],1,10));
                            PrintNewline;
                            if (Druckart and 2)>0
                              then
                                begin
                                  st:=';;;;;';
                                  if k<Stl1.Count
                                    then st:=st+cxPI+Copy(Stl1[k],1,10);
                                  st:=st+';';
                                  if k<Stl2.Count
                                    then st:=st+cxPI+Copy(Stl2[k],1,10);
                                  st:=st+';';
                                  if k<Stl3.Count
                                    then st:=st+cxPI+Copy(Stl3[k],1,10);
                                  st:=st+';';

                                  {if k<Stl1.Count    // Linkogel 19.05.08 vielleicht
                                    then st:=st+Copy(Stl1[k],11,40);
                                  st:=st+';';
                                  if k<Stl2.Count
                                    then st:=st+Copy(Stl2[k],11,40);
                                  st:=st+';';
                                  if k<Stl3.Count
                                    then st:=st+Copy(Stl3[k],11,40);
                                  st:=st+';';{}

                                  WriteExcel(st);
                                end;
                          end;
                        SetSchrift(40,0,0,'');

                        Stl1.Free;
                        Stl2.Free;
                        Stl3.Free;
                      end;

        end;
        procedure Einzelauswertung(aFlag:boolean);
        var i,j,l,ja,kk : integer;
            b : boolean;
        begin
          for ja:=1 to 3 do
           if VonBis[ja].bis>0
           then
           if (ProbenSatz.PiDat>=VonBis[ja].von) and (ProbenSatz.PiDat<=VonBis[ja].bis)
           then
            begin
             b:=false;
             for kk:=0 to 2 do
               begin
                 KuNr:=ProbenSatz.KundenNummer0;
                 if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                 if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                 if KuNr>0
                   then
                     begin
                       GetKunde(KuNr,KuSatz);
                       sh:=Strip(ProbenSatz.HerkunftslandKz);
                       if (Length(sh)=0) or (sh='_') then sh:=Strip(KuSatz.LandKz);        //MD 28.07.2011 Auch das Proben-Hkz "s. Kunde" berücksichtigen
                       bk:=false;
                       if NurKuNrMx=0 then bk:=true;
                       for i:=1 to NurKuNrMx do
                         if KuNr=NurKuNr[i] then bk:=true;
                       if bk
                         then
                           if (Length(NurHerkunft)=0) or (NurHerkunft=Ups(sh))
                             then
                               for i:=1 to MaxPruefAuftrag do
                                 if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                   then
                                     if Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0
                                       then
                                         begin
                                           if aFlag
                                             then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                             else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                                           if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                             then b:=true;
                                         end;
                     end;
               end;
             if b
              then  // muss einmal gezählt werden
                for i:=1 to MaxPruefAuftrag do
                  if Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0
                   then
                    begin
                      if aFlag
                        then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                        else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      GetAnalyseart(ProbenSatz.PruefAuftrag[i].Art,AnSatz);
                      if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                       then
                        for j:=1 to AnSatz.AnzahlWerte do
                          if PrSatz.Messwert[j].Eingetragen>0
                            then
                              begin
                                k:=Analyseartenteile.IndexOf(Strip(AnSatz.Teil[j].BezeichnungD))+1;
                                if k>0
                                  then
                                    begin
                                      n:=mxc+1;
                                      for l:=mxc downto 1 do
                                        if Round(PrSatz.Messwert[j].Wert)<Grenzen[l]
                                          then n:=l;
                                      if Round(PrSatz.Messwert[j].Wert)=0
                                        then n:=1;
                                      if n>0
                                        then
                                          begin
                                            Anz[ja,k,n]:=Anz[ja,k,n]+1;
                                            MerkSatz.a3:=ja;
                                            MerkSatz.b100:=k;
                                            MerkSatz.c11:=n;
                                            MerkSatz.PiDat:=ProbenSatz.PIDat;
                                            MerkSatz.PiLfd:=ProbenSatz.PILfd;
                                            MerkSatz.Produkt:=ProbenSatz.Produkt;
                                            if MitPi then mms.Write(MerkSatz,Sizeof(MerkSatz));
                                          end;
                                    end;
                              end;
                      z:=z+1;
                    end;
            end;
        end;
    begin
      VonJahr:=Vali(Rights(Datum,4)); BisJahr:=VonJahr;
      for i:=1 to 3 do
        if (VonBis[i].von>0) and (Vali(Rights(DatumStri(VonBis[i].von),4))<VonJahr)
          then VonJahr:=Vali(Rights(DatumStri(VonBis[i].von),4));
      for i:=1 to 3 do
        if (VonBis[i].bis>0) and (Vali(Rights(DatumStri(VonBis[i].bis),4))<VonJahr)
          then VonJahr:=Vali(Rights(DatumStri(VonBis[i].bis),4));
      if VonJahr<2000 then VonJahr:=2000;
      if BisJahr>2050 then BisJahr:=2050;

      z:=0; ze:=0;
      Clear(Anz,Sizeof(Anz));
      mms:=TMemorystream.Create;
      Drucker.Reset(0);
      Drucker.Titel:=gx('564:LaDIS-Auswertung');
      Application.CreateForm(TInfoTextanzeige,Info);

      for mj:=GetMj(1,VonJahr) to GetMJ(12,BisJahr) do
        if ArchivExists(mj)
          then
            begin
              OpenArchiv(mj);
              Info.SetMax(ArProbPiVz.Anzahl div 32,gx('563:Das Archiv wird durchsucht...')+GiveMonatStr(mj));
              zz:=0;
              ArProbPiVz.FirstStr(st,sn,found);
              while found do
                begin
                  zz:=zz+1;
                  if (zz and $1f)=$1f then Info.Up;
                  LoadArProbe(sn,ProbenSatz);
                  Einzelauswertung(true);
                  ArProbPiVz.NextStr(st,sn,found);
                end;
              Info.Up;
            end;


      Info.SetMax(ProbPiVz.Anzahl div 32,gx('567:Die Liste wird vorbereitet...'));
      zz:=0;
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(sn,ProbenSatz);
          Einzelauswertung(false);
          ProbPiVz.NextStr(st,sn,found);
        end;
      Info.Up;

      with Drucker do
        begin
          for j:=1 to Analyseartenteile.Count do
            begin
              if (PrintNr>66) or (PrintNr=0)
                then Newkopf;
              RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
              st:=Analyseartenteile[j-1];
              PrintXY(1,-1,st);
              if (Druckart and 2)>0
                then begin WriteExcel(st+';;;;;;;;'); end;
              for i:=1 to mxc do
                begin
                  if i=1 then von:=0 else von:=Grenzen[i-1];
                  bis:=Grenzen[i]-0.01;
                  PrintXY(30,-1,Rdms(von)+' - '+Rdms(bis));
                  if VonBis[1].bis>0 then PrintXYR(60,-1,Stri(Anz[1,j,i]));
                  if VonBis[2].bis>0 then PrintXYR(70,-1,Stri(Anz[2,j,i]));
                  if VonBis[3].bis>0 then PrintXYR(80,-1,Stri(Anz[3,j,i]));
                  PrintNewline;
                  if (Druckart and 2)>0
                    then
                      begin
                        st:=';'+Rdms(von)+' - '+Rdms(bis)+';';
                        if VonBis[1].bis>0 then st:=st+Stri(Anz[1,j,i]);
                        st:=st+';';
                        if VonBis[2].bis>0 then st:=st+Stri(Anz[2,j,i]);
                        st:=st+';';
                        if VonBis[3].bis>0 then st:=st+Stri(Anz[3,j,i]);
                        st:=st+';;;;';
                        WriteExcel(st);
                      end;
                  if MitPi
                    then Unterposten(j,i);
                end;
              von:=Grenzen[mxc];
              PrintXY(30,-1,Rdms(von)+gx('568: und höher'));
              i:=mxc+1;
              if VonBis[1].bis>0 then PrintXYR(60,-1,Stri(Anz[1,j,i]));
              if VonBis[2].bis>0 then PrintXYR(70,-1,Stri(Anz[2,j,i]));
              if VonBis[3].bis>0 then PrintXYR(80,-1,Stri(Anz[3,j,i]));
              PrintNewline;
              if (Druckart and 2)>0
                then
                  begin
                    st:=';'+Rdms(von)+gx('569: und höher;');
                    if VonBis[1].bis>0 then st:=st+Stri(Anz[1,j,i]);
                    st:=st+';';
                    if VonBis[2].bis>0 then st:=st+Stri(Anz[2,j,i]);
                    st:=st+';';
                    if VonBis[3].bis>0 then st:=st+Stri(Anz[3,j,i]);
                    st:=st+';;;;';
                    WriteExcel(st);
                  end;
              if MitPi
                then Unterposten(j,i);
            end;
          RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
          //if z>0
          //  then PrintLine(Stri(z)+' Proben analysiert.');
          if PrintNr>1 then PrintNewpage;
        end;
      Info.Free;
     { WinClr('Analyse der Proben ');
      WinSet('Ergebnisse der Auswertungen ');
      for i:=1 to mxc do
        begin
          if i=1 then von:=0 else von:=Grenzen[i-1];
          bis:=Grenzen[i]-0.01;
          st:='Anzahl Werte im Bereich '+Rdms(von)+' - '+Rdms(bis)+' : '+Stri(Anz[i]);
          WinSet(st);
        end;
      von:=Grenzen[mxc];
      st:='Anzahl Werte im Bereich '+Rdms(von)+' und höher : '+Stri(Anz[mxc+1]);
      WinSet(st);
      j:=0;
      for i:=1 to mxc+1 do j:=j+Anz[i];
      WinSet('Anzahl Proben insgesamt : '+Stri(j));
      WinShowIcon(0,1,i);}
    end;
begin

  Clear(VonBis,Sizeof(VonBis));
  VonBis[1].von:=DatumVali(FormDatum(Von331.Text));
  VonBis[1].bis:=DatumVali(FormDatum(Bis331.Text));
  VonBis[2].von:=DatumVali(FormDatum(Von332.Text));
  VonBis[2].bis:=DatumVali(FormDatum(Bis332.Text));
  VonBis[3].von:=DatumVali(FormDatum(Von333.Text));
  VonBis[3].bis:=DatumVali(FormDatum(Bis333.Text));

  SofortDruck:=CheckDrucker.Checked=false;
  MitPi:=MitPiBox.Checked;
  xfn:=Strip(ExcelName2.Text);

  NurKuNrMx:=0;
  for i:=0 to KuNr3.Lines.Count-1 do
    begin
      j:=ValNr(KuNr3.Lines[i]);
      if j>0 then begin NurKuNrMx:=NurKuNrMx+1; NurKuNr[NurKuNrMx]:=j; end;
    end;
  st:=Strip(HerKunftsland3.Text);
  i:=Pos(' ',st);
  if i>0 then Delete(st,i,255);
  NurHerkunft:=Ups(st);
  DruckArt:=1;
  if Length(xfn)>0 then DruckArt:=DruckArt or 2;  // mit Excel
  Analyseartenliste:=TStringlist.Create;
  Analyseartenteile:=TStringlist.Create;
  for i:=0 to Analysearten3.Lines.Count-1 do
    begin
      j:=ValNr(Analysearten3.Lines[i]);
      GetAnalyseart(j,AnSatz);
      if AnSatz.Nummer>0 then Analyseartenliste.Add(Stri(AnSatz.Nummer));
      for j:=1 to AnSatz.AnzahlWerte do
        begin
          st:=Strip(AnSatz.Teil[j].BezeichnungD);
          if Analyseartenteile.IndexOf(st)<0
            then Analyseartenteile.Add(st);
        end;

    end;
  Stl:=TStringlist.Create;
  st:=NoBlank(GrenzwertListe3.Text);
  while Length(st)>0 do
    begin
      i:=Pos(',',st);
      if i=0 then i:=Length(st)+1;
      Stl.Add(Rdm(Valr(Copy(st,1,i-1))));
      Delete(st,1,i);
    end;

  // Prg.Free; nicht freigeben wegen endlos
  {winclr('stl');
  winset('stl.count='+stri(stl.count));
  for i:=0 to stl.count-1 do winset(stl[i]);
  winshowicon(0,1,i);}

  Stl.Sort;
  while (Stl.Count>0) and (Valr(Stl[0])=0) do Stl.Delete(0);
  mxc:=Stl.Count;
  if mxc>10 then mxc:=10;
  Clear(Grenzen,Sizeof(Grenzen));
  for i:=1 to mxc do Grenzen[i]:=Valr(Stl[i-1]);
  Stl.Free;

  if mxc>0
    then
      begin
        HerkunftStl:=TStringlist.Create;
        GetZusatzStl(izuHerkunftsland,HerkunftStl,True);
        //HerkunftStl.LoadFromFile(NormDirvz+'HERKUNFT.TXT');  //##
        Drucker:=TDru.Create(Main.CurrentConString);
        Drucker.Reset(0);
        Drucker.Titel:=gx('570:Auswertung');
        if (DruckArt and 2)>0
          then
            begin
              if xfn='' then xfn:='AUSWERT.TXT';   //##
              fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
              fsExcel.Size:=0;
              st:=gx('571:Analyse;Grenzwert;');
              if VonBis[1].bis>0
                then st:=st+DatumStri(VonBis[1].Von)+'-'+DatumStri(VonBis[1].Bis)+';'
                else st:=st+';';
              if VonBis[2].bis>0
                then st:=st+DatumStri(VonBis[2].Von)+'-'+DatumStri(VonBis[2].Bis)+';'
                else st:=st+';';
              if VonBis[3].bis>0
                then st:=st+DatumStri(VonBis[3].Von)+'-'+DatumStri(VonBis[3].Bis)+';'
                else st:=st+';';
              st:=st+sx3(gx('572:%1-Nr(1);%2-Nr(2);%3-Nr(3);'),cxPI,cxPI,cxPI);
              //st:=st+'Bez(1);Bez(2);Bez(3);'   tel.19.05.08 Linkogel vielleicht
              WriteExcel(st);
            end;
        Auswertung;
        HerkunftStl.Free;
        if (DruckArt and 2)>0
          then fsExcel.Free;
        if Drucker.PrintPageNr>0
          then begin if SofortDruck then Drucker.Print else Drucker.Preview; end
          else begin Drucker.NoPrint; ZurInfo(gx('573:Keine Meßwerte gefunden.')); end;
        Drucker.Free;
      end;
end;

procedure TAuswertFrage.OffeneAnalysenStart;
var Sortflag : integer;
    xfn: astring;  //MD 07.10.2011
    fsExcel : TFileStream;  //MD 07.10.2011
//MD 07.10.2011 Beginn
    procedure WriteExcel(st:Astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end; //WriteExcel
//MD 07.10.2011 Ende

//XF 08.02.2019 Beginn
    procedure Send2DB(st:Astring);
    begin
      // ==> This will redirect to a CALL to DB-Stored procedure...
      //CheckWorklistDB
    end;
//XF 08.02.2019 Ende

    procedure OffeneProbenListe;      // nach PI oder Termin
    var i,j,k,l,h,z,snr,knr,AnNr,d : integer;
        found,kfound,ok : boolean;
        c : Ansichar;
        st,Uebertext,wlTermin : astring;
        eSt,stM1, StM2 : astring;              //MD 07.10.2011 Eine EXCEL- Zeile, Feldmerker
        AnaSt : astring;                       //MD 07.10.2011 Merker für die Analysenart
        Excelueberschrift: boolean;            //MD 07.10.2011 Flagge, die anzeigt, ob die Überschrift in die Datei geschriebe´n wird
        KuSatz, LSatz : KundenType;            //MD 07.11.2011 LieferantenSatz für Excelausgabe
        AnSatz : AnalyseType;
        Data : ProbenType;
        PSatz: PruefType;
        //PSatz : PruefType;
        Info : TInfoTextanzeige;
        Stl,aStl : TStringlist;
        Drucker : TDru;
        Analysen : integer;                                                     //MD 01.10.2013
    begin
      Drucker:=TDru.Create(Main.CurrentConString);
      Drucker.Reset(0);
      Application.CreateForm(TInfoTextanzeige,Info);
      Excelueberschrift:= false;

      if CheckExcel.Checked then
      begin
        xfn:='EXCEL\OP-LISTE.CSV';                                                    //MD 07.10.2011
        fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive); //MD 07.10.2011
        fsExcel.Size:=0;                                                              //MD 07.10.2011
        eSt:='';                                                                      //MD 07.10.2011
        ExcelUeberschrift:= True;                                                     //MD 07.10.2011 einmal die Überschrift erzeugen
      end;

      Info.SetMax(ProbPiVz.Anzahl div 32,gx('574:Es sind ')+Stri(ProbPiVz.Anzahl)+gx('575: Proben gespeichert'));
      Stl:=TStringlist.Create;
      Stl.BeginUpdate;
      z:=0;
      ProbPiVz.FirstStr(st,snr,found);
      while found do
      begin
        z:=z+1;
        if (z and $1f)=1 then Info.Up;
        Clear(Data,Sizeof(Data));
        fSeek(fProben,snr);
        fRead(fProben,Data);
        if Data.Abgeschlossen=0 then
        begin
          for i:=1 to MaxPruefAuftrag do
          begin
            with Data.PruefAuftrag[i] do
            begin
              if Art>0 then
              begin
                if PruefErgebnis=0 then
                begin
                  ok:=false;
                  if OffenAnalysenMemo.Lines.Count=0 then
                  begin
                    ok:=true
                  end
                  else begin
                    for j:=0 to OffenAnalysenMemo.Lines.Count-1 do
                    begin
                      if Art=Vali(OffenAnalysenMemo.Lines[j]) then
                        ok:=true;
                    end;
                  end;
                  if ok then
                  begin
                    d:=0;
                    c:=' ';
                    l:=0;
                    j:=Data.PruefAuftrag[i].NachuntersuchNr;
                    if j>0 then
                    begin
                      c:='N';
                    end;
                    if d=0 then
                    begin
                      d:=Data.PiDat;
                      l:= Zeitvali('23:59');
                    end;
                    if SortFlag=1 then  //nach Termin
                    begin
                      d:=0;
                      if d=0 then
                      begin
                        d:=Data.PruefAuftrag[i].TerminDat;
                        l:=Data.PruefAuftrag[i].Terminzeit;
                        if l = 0 then l:=ZeitVali('23:59');
                      end;
                      if d=0 then
                      begin
                        d:=Data.TerminDat;
                        l:=ZeitVali('23:59');
                      end;
                      if d=0 then
                      begin
                        d:=Data.PIDat;
                        h:=5;
                        repeat
                          d:=d+1;
                          if DatumTest(DatumStri(d)) in [1..5] then h:=h-1;
                        until h=0;
                        l:= Zeitvali('23:59');
                      end;
                    end;
                    Stl.Add(Rights('00000000'+Stri(Data.PruefAuftrag[i].Art),8)+            // 8
                            Rights('000000'+Stri(d),5)+Rights('000000'+Stri(l),5)+ c +      //MD 07.12.2011  //19
                            Rights('000000'+Stri(Data.PiDat),5)+                            //24
                            Rights('000'+Stri(Data.PiLfd),3)+                               //27
                            Rights('00'+Stri(i),2)+                                         //29
                            Rights('00000'+Stri(snr),6));                                   //35
                  end;
                end;    // End of "if PruefErgebnis=0 then"
              end;      // End of "if Art>0 then"
            end;        // End of "with Data.PruefAuftrag[i] do"
          end;          // End of "for i:=1 to MaxPruefAuftrag do"
        end;            // End of "if Data.Abgeschlossen=0 then"
        //
        ProbPiVz.NextStr(st,snr,found);
        //
      end;              // End of "while found do"
      Info.Up;
      Stl.EndUpdate;
      Stl.Sort;

      Info.SetMax(AnalyseVz.Anzahl,gx('576:Es sind ')+Stri(AnalyseVz.Anzahl)+gx('577: Analysearten gespeichert'));
      aStl:=TStringlist.Create;
      AnalyseVz.FirstInt(AnNr,knr,kfound);

      while kfound do
      begin
        ok:=false;
        if OffenAnalysenMemo.Lines.Count=0 then
          ok:=true
        else
        begin
            for j:=0 to OffenAnalysenMemo.Lines.Count-1 do
            begin
              if AnNr=Vali(OffenAnalysenMemo.Lines[j]) then
                ok:=true;
            end;
        end;
        if ok then
        begin
          LoadAnalyseart(knr,AnSatz);
          aStl.Add(Copy(AnSatz.Oberbegriff,1,16)+Stri(knr));
        end;
        AnalyseVz.NextInt(AnNr,knr,kfound);
      end;

      Info.SetMax(aStl.Count,gx('578:Es werden ')+Stri(aStl.Count)+gx('579: Analysearten berücksichtigt'));
      aStl.Sort;
      Analysen := 0;                                                            //MD 01.10.2013
      for k:=0 to aStl.Count-1 do
      begin
        Info.Up;
        knr:=Vali(Copy(aStl[k],17,8));
        LoadAnalyseart(knr,AnSatz);
        Uebertext:=Stri(AnSatz.Nummer)+' '+Strip(AnSatz.Oberbegriff);
        AnaSt:= Stri(AnSatz.Nummer)+';'+Strip(AnSatz.Oberbegriff)+';';          //MD 07.10.2011 Analysenart merken
        for j:=0 to Stl.Count-1 do
        begin
          st:=Stl[j];
          if Vali(Lefts(st,8))=AnSatz.Nummer then
          begin
            with Drucker do
            begin
              if (PrintNr=0) or (PrintNr>66) then
              begin
                if PrintNr>1 then PrintNewPage;
                StartPage(2,0,0);
                PrintStand(gx('580:Liste der offenen Proben (PI)'));
                PrintXY(1,4,gx('581:nach Analysearten alphabetisch sortiert'));
                SetSchrift(36,0,0,'');
                if SortFlag=0 then
                begin
                  PrintXY(1,6,gx('582:Datum'));
                  PrintXY(9,6,gx('583:Termin'));
                  eSt:= eSt + gx('582:Datum') + ';' +  gx('583:Termin') + ';'; //MD 07.10.2011
                end
                else begin
                  PrintXY(1,6,gx('584:Termin'));
                  eSt:= eSt + gx('584:Termin') + ';';                     //MD 07.10.2011
                end;
                PrintXY(17,6,gx('585:PI-Nummer'));
                PrintXY(28,6,gx('586:Kunde'));
                PrintXY(41,6,gx('587:Probenbezeichnung'));
                PrintXY(65,6,gx('5645:LKz'));
                PrintXY(70,6,gx('5646:Struktur'));
                PrintXY(80,6,gx('588:Bemerk.'));
                eSt:= eSt + 'WNU' + ';' + gx('585:PI-Nummer') + ';' + 'Analysenart' + ';' + 'Bezeichnung' + ';'; //MD 07.10.2011
                eSt:= eSt + gx('586:Kunde') + ';' +  gx('587:Probenbezeichnung') + ';'; //MD 07.10.2011
                if CheckExcel.Checked then eSt := eSt + gx('5495:Unterauftragnehmer') + ';' +  gx('5501:Versanddatum') + ';';    //MD 07.11.2011

                RahmenXY(1,6,88,6,1,0,0);
                PrintNr:=7;
                Uebertext:=Stri(AnSatz.Nummer)+' '+Strip(AnSatz.Oberbegriff);

                if checkExcel.Checked then
                begin
                  if Excelueberschrift then
                    WriteExcel(eSt);
                  eSt:='';
                  ExcelUeberschrift := false;
                end;
              end;  // End of "if (PrintNr=0) or (PrintNr>66) then"

              if Length(Uebertext)>0 then
              begin
                PrintNewline;
                SetSchrift(38,0,0,'');
                SetStyle(1,0,0);
                PrintLine(Uebertext);
                SetStyle(-1,0,0);
                SetSchrift(32,0,0,'');
                Uebertext:='';
              end;

              LoadProbe(Vali(Copy(st,30,6)),Data);                        //MD 07.12.2011
              i:=Vali(Copy(st,28,2));
              GetKunde(GetKuNrFuerAuftrag(i,Data),KuSatz);

              if SortFlag=0 then   //nach PI
              begin
                d:=Data.PIDat;
                if d=0 then d:=Data.PruefAuftrag[i].TerminDat;
                if d=0 then d:=Data.PiDat;
                st:=Copy(DatumStri(d),1,6);
                PrintXY(1,-1,st);
                StM1:= st + ';';                                            //MD 07.10.2011
              end;

              st:='';
              if (Data.OnHold = 1) or (data.Nachmuster = 1) then
              begin
                if Data.OnHold = 1 then  st:='H';
                if Data.Nachmuster = 1 then st:=st + 'M';
                SetStyle(1,0,0);
                if SortFlag=0 then
                  PrintXY(6,-1,' '+st)
                else
                  PrintXY(14,-1,st);
                SetStyle(-1,0,0);
              end;

              if Data.PruefAuftrag[i].WennDannTabNr>0 then st:='W';
              if Data.PruefAuftrag[i].NachuntersuchNr>0 then st:='N';
              if AnSatz.Unterauftrag>0 then st:=st+'U';
              if SortFlag=0 then
                PrintXY(6,-1,' '+st)
              else
                PrintXY(14,-1,st);
              StM2:= st;

              d:=0;
              l:=0;
              if d=0 then
              begin
                d:=Data.PruefAuftrag[i].TerminDat;
                l:=Data.PruefAuftrag[i].TerminZeit;
              end;
              if d=0 then
              begin
                d:=Data.TerminDat;
                l:=Data.TerminZeit;
              end;
              if d=0 then
              begin
                d:=Data.PIDat;
                h:=5;
                repeat
                  d:=d+1;
                  if DatumTest(DatumStri(d)) in [1..5] then h:=h-1;
                until h=0;
              end;
              st:=DatumStri(d);
              wlTermin:=st;
              //
              if SortFlag=0 then
                Delete(st,7,4)
              else begin
                Delete(st,7,2);
                if l>0 then st:=st+' '+ZeitStri(l);
              end;
              //
              if SortFlag=0 then
                PrintXY(9,-1,st)
              else
                PrintXY(1,-1,st);
              //
              STM1 := st;
              if length(STM1)>0 then
                eSt:= eSt + stM1 + ';' + StM2 + ';'                       //MD 07.10.2011
              else
                eSt:= eSt + StM2 + ';';                                   //MD 07.10.2011

              PrintXY(17,-1,cxPI+GetPiKey(Data.PiDat,Data.PiLfd));
              eSt:= eSt + cxPI+GetPiKey(Data.PiDat,Data.PiLfd) + ';' + AnaSt;    //MD 07.10.2011
              PrintXY(28,-1,Strip(Copy(KuSatz.KKuerzel,1,14)));
              eSt:= eSt + Strip(Copy(KuSatz.KKuerzel,1,14)) + ';';        //MD 07.10.2011
              PrintXY(41,-1,Lefts(Strip(Data.Charge1)+' '+Strip(Data.Charge2),27));
              eSt := eSt + Strip(NoSemikolon(Data.Charge1))+' '+Strip(NoSemikolon(Data.Charge2)) + ';';   //MD 07.10.2011
              if checkExcel.Checked then
              begin
                GetPruefung(Data.PIDat,data.PILfd,i,PSatz);
                GetLiefer(PSatz.UnterauftragWer,LSatz);
                eSt:= eSt + Strip(LSatz.LKuerzel) + ';' + DatumStri(PSatz.VersDatum);
              end;
              PrintXY(65,-1,Strip(Data.HerkunftslandKz));
              PrintXY(70,-1,DecodeStruktur(Data.StrukturKey, false));
              PrintXY(80,-1,'____________');
              PrintNewline;

              if checkExcel.Checked then WriteExcel(eSt);

              // XF - Send to the DB - Beginn..
              if (CheckWorklistDB.Checked) then
              begin
                FUniLabSql.Send2Worklist(GetPiKey(Data.PiDat,Data.PiLfd),
                                     i,
                                     Trim(txtDBWorklistName.Text),
                                     AnSatz.Nummer,
                                     Trim(AnSatz.Oberbegriff),
                                     Copy(wlTermin,7,4)+'/'+Copy(wlTermin,4,2)+'/'+Copy(wlTermin,1,2),
                                     Strip(Copy(KuSatz.KKuerzel,1,14)),
                                     Strip(NoSemikolon(Data.Charge1))+' '+Strip(NoSemikolon(Data.Charge2)),
                                     Data.HerkunftslandKz,
                                     DecodeStruktur(Data.StrukturKey, false),
                                     Strip(Data.Produkt));
              end;
              // XF - Send to the DB - Ende
              eSt:= '';
              Analysen := Analysen + 1;                                   //MD 01.10.2013
            end;    // End of "with Drucker do"
          end;      // End of "if Vali(Lefts(st,8))=AnSatz.Nummer then"
        end;        // End of "for j:=0 to Stl.Count-1 do"
      end;          // End of "for k:=0 to aStl.Count-1 do"

      if (Drucker.PrintNr=0) or (Drucker.PrintNr>66) then
      begin
        if Drucker.PrintNr>1 then
          Drucker.PrintNewPage;
        Drucker.StartPage(2,0,0);
        Drucker.PrintStand(gx('580:Liste der offenen Proben (PI)'));
        Drucker.PrintXY(1,4,gx('581:nach Analysearten alphabetisch sortiert'));
        Drucker.SetSchrift(36,0,0,'');
        if SortFlag=0 then
        begin
          Drucker.PrintXY(1,6,gx('582:Datum'));
          Drucker.PrintXY(9,6,gx('583:Termin'));
        end
        else begin
          Drucker.PrintXY(1,6,gx('584:Termin'));
        end;
        Drucker.PrintXY(17,6,gx('585:PI-Nummer'));
        Drucker.PrintXY(28,6,gx('586:Kunde'));
        Drucker.PrintXY(41,6,gx('587:Probenbezeichnung'));
        Drucker.PrintXY(65,6,gx('5645:LKz'));
        Drucker.PrintXY(70,6,gx('5646:Struktur'));
        Drucker.PrintXY(80,6,gx('588:Bemerk.'));
        Drucker.RahmenXY(1,6,88,6,1,0,0);
        Drucker.PrintNr:=7;
        Uebertext:=Stri(AnSatz.Nummer)+' '+Strip(AnSatz.Oberbegriff);
      end;
      Drucker.PrintNewline;
      Drucker.PrintXY(5,-1,'Anzahl offener Proben: '+ Stri(ProbPiVz.Anzahl));
      Drucker.PrintNewline;
      Drucker.PrintXY(5,-1,'Anzahl offener Analysen: '+ stri(Analysen));

      aStl.Free;
      Info.Close;
      Stl.Free;
      if Drucker.PrintPageNr>0 then
        Drucker.Preview;
      Drucker.Free;
      if checkExcel.Checked then fsExcel.Free;
    end; //OffeneProbenListe
    //
begin
  SortFlag:=Sortierung.ItemIndex;
  OffeneProbenListe;   // nach PI oder Termin
end;

//XF - 20190212 - Beginn
procedure TAuswertFrage.fillCmbListsFromDB;
var
  ii : integer;
  Stl : TStringList;
begin
  Stl := TStringList.Create;
  try
    FUniLabSql.getUserMemoLists(Legitimation, Stl);
    for ii:=0 to Stl.Count-1 do
    begin
      cmbUserAnalysisList.Items.Add(Stl[ii]);
    end;
  finally
    Stl.Free;
  end;
end;

procedure TAuswertFrage.fillOffenAnalysenMemo(Sender: TObject);
var
  ii : integer;
  Stl : TStringList;
begin
  if (cmbUserAnalysisList.Text = '') then
    exit;
  OffenAnalysenMemo.Clear;
  FUniLabSql.getUserMemoAnalysis(Legitimation, cmbUserAnalysisList.Text, Stl);
  for ii:=0 to Stl.Count-1 do
  begin
    OffenAnalysenMemo.Lines.Add(Stl[ii]);
  end;
end;
//XF - 20190212 - Ende

procedure TAuswertFrage.ExcelStatistik;  // init(3)
var i,j,ze,NurKuNrMx,SuchAnalysenart,mxPi : integer;
    NurKuNr : array [1..20] of integer;
    xfn,st,NurHerkunft : astring;
    VonBis : array [1..3] of record von,bis : TTag; end;
    fsExcel : TFileStream;
    HerkunftStl : TStringlist;
    AnSatz : AnalyseType;
    PiArr : array [0..1000] of record
                                   Dat,Lfd : word;
                               end;
    procedure WriteExcel(st:astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;
    var i,sn,zz,VonJahr,BisJahr : integer;
        Anz : array [1..3,0..100,1..11] of integer;
        st : astring;
        mj,VonMon,BisMon : TMonatJahr;
        found,bk : boolean;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        Info : TInfoTextanzeige;
        procedure EineExcelZeile;
        var i,j : integer;
            st,sh : astring;
        begin
          st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          for j:=1 to AnSatz.AnzahlWerte do
            begin
              sh:=Rdms(PrSatz.Messwert[j].Wert);
              i:=Pos('.',sh); if i>0 then sh:=Copy(sh,1,i-1)+','+Copy(sh,i+1,255);
              if PrSatz.Messwert[j].Eingetragen=1
                then st:=st+sh+';'
                else st:=st+'0;';
            end;
          st:=st+#13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
        function InPiListe(PiDat,PiLfd:integer) : boolean;
        var i : integer;
        begin
          Result:=True;
          if mxPi=0 then exit;
          for i:=1 to mxPi do
            if (PiArr[i].Dat=PiDat) and (PiArr[i].Lfd=PiLfd) then exit;
          Result:=False;
        end;
        procedure Einzelauswertung(aFlag:boolean);
        var i,ja,kk,KuNr : integer;
            sh : astring;
        begin
          if InPiListe(ProbenSatz.PiDat,ProbenSatz.PiLfd)
          then
          for ja:=1 to 3 do
           if VonBis[ja].bis>0
           then
           if (ProbenSatz.PiDat>=VonBis[ja].von) and (ProbenSatz.PiDat<=VonBis[ja].bis)
           then
            begin
             for kk:=0 to 2 do
               begin
                 KuNr:=ProbenSatz.KundenNummer0;
                 if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                 if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                 if KuNr>0
                   then
                     begin
                       GetKunde(KuNr,KuSatz);
                       sh:=Strip(ProbenSatz.HerkunftslandKz);
                       if (Length(sh)=0) or (sh='_') then sh:=Strip(KuSatz.LandKz);   //MD 28.07.2011
                       bk:=false;
                       if NurKuNrMx=0 then bk:=true;
                       for i:=1 to NurKuNrMx do
                         if KuNr=NurKuNr[i] then bk:=true;
                       if bk
                         then
                           if (Length(NurHerkunft)=0) or (NurHerkunft=Ups(sh))
                             then
                               for i:=1 to MaxPruefAuftrag do
                                 if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk) and
                                    (ProbenSatz.PruefAuftrag[i].Art=SuchAnalysenart)
                                   then
                                     begin
                                       if aFlag
                                         then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                         else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                                       if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                         then EineExcelZeile;     // ausgeben
                                     end;
                     end;
               end;
            end;
        end;
    begin
      //VonJahr:=Vali(Copy(DatumStri(VonPi),7,4));
      //BisJahr:=Vali(Copy(DatumStri(BisPi),7,4));
      //VonJahr:=2003; BisJahr:=Vali(Rights(Datum,4));
      VonJahr:=Vali(Rights(Datum,4)); BisJahr:=VonJahr;
      for i:=1 to 3 do
        if (VonBis[i].von>0) and (Vali(Rights(DatumStri(VonBis[i].von),4))<VonJahr)
          then VonJahr:=Vali(Rights(DatumStri(VonBis[i].von),4));
      for i:=1 to 3 do
        if (VonBis[i].bis>0) and (Vali(Rights(DatumStri(VonBis[i].bis),4))<VonJahr)
          then VonJahr:=Vali(Rights(DatumStri(VonBis[i].bis),4));
      if VonJahr<2000 then VonJahr:=2000;
      if BisJahr>2050 then BisJahr:=2050;
      VonMon:=GetMJ(1,VonJahr);
      BisMon:=GetMJ(12,BisJahr);

      ze:=0;
      Clear(Anz,Sizeof(Anz));
      if VonMon<GetMJ(1,2011) then VonMon:=GetMJ(1,2011);
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

      Application.CreateForm(TInfoTextanzeige,Info);
      KundenNrVz.SetQuickFlag(true);
      for mj:=VonMon to BisMon do
       if ArchivExists(mj)
       then
        begin
          OpenArchiv(mj);
          Info.SetMax(ArProbPiVz.Anzahl div 32,gx('589:Das Archiv wird durchsucht...')+GiveMonatStr(mj));
          zz:=0;
          ArPruefVZ.SetQuickFlag(true);
          ArProbPiVz.FirstStr(st,sn,found);
          while found do
            begin
              zz:=zz+1;
              if (zz and $1f)=$1f then Info.Up;
              LoadArProbe(sn,ProbenSatz);
              Einzelauswertung(true);
              ArProbPiVz.NextStr(st,sn,found);
            end;
          ArPruefVZ.SetQuickFlag(false);
          Info.Up;
        end;

      Info.SetMax(ProbPiVz.Anzahl div 32,gx('592:Die Liste wird vorbereitet...'));
      zz:=0;
      PruefVZ.SetQuickFlag(true);
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(sn,ProbenSatz);
          Einzelauswertung(false);
          ProbPiVz.NextStr(st,sn,found);
        end;
      PruefVZ.SetQuickFlag(false);

      KundenNrVz.SetQuickFlag(false);
      Info.Free;
    end;
begin
  //if Analysearten3.Lines.Count>1
  //  then begin ZurInfo('Es kann nur eine Analysenart ausgewertet werden.'); exit; end;
  if ValNr(GrenzwertListe3.Text)=0
    then begin ZurInfo(gx('593:Es muss eine Analysenart angegeben werden.')); exit; end;

  Clear(VonBis,Sizeof(VonBis));
  VonBis[1].von:=DatumVali(FormDatum(Von331.Text));
  VonBis[1].bis:=DatumVali(FormDatum(Bis331.Text));
  VonBis[2].von:=DatumVali(FormDatum(Von332.Text));
  VonBis[2].bis:=DatumVali(FormDatum(Bis332.Text));
  VonBis[3].von:=DatumVali(FormDatum(Von333.Text));
  VonBis[3].bis:=DatumVali(FormDatum(Bis333.Text));

  xfn:=Strip(ExcelName2.Text);
  //if Length(xfn)=0 then exit;
  if xfn='' then xfn:=gx('594:AUSWERT.TXT');
  if Ups(Rights(xfn,4))<>'.TXT' then xfn:=xfn+'.txt';

  NurKuNrMx:=0;
  for i:=0 to KuNr3.Lines.Count-1 do
    begin
      j:=ValNr(KuNr3.Lines[i]);
      if j>0 then begin NurKuNrMx:=NurKuNrMx+1; NurKuNr[NurKuNrMx]:=j; end;
    end;
  st:=Strip(HerKunftsland3.Text);
  i:=Pos(' ',st);
  if i>0 then Delete(st,i,255);
  NurHerkunft:=Ups(st);
  SuchAnalysenart:=0;
  j:=ValNr(GrenzwertListe3.Text);
  GetAnalyseart(j,AnSatz);
  if AnSatz.Nummer>0 then SuchAnalysenart:=AnSatz.Nummer;


  {for i:=0 to Analysearten3.Lines.Count-1 do
    begin
      j:=ValNr(Analysearten3.Lines[i]);
      GetAnalyseart(j,AnSatz);
      if AnSatz.Nummer>0 then SuchAnalysenart:=AnSatz.Nummer;
    end;
  j:=SuchAnalysenart;
  GetAnalyseart(j,AnSatz);}
  if SuchAnalysenart=0 then begin ZurInfo(gx('595:Bitte eine Analysenart angeben!')); exit; end;
  Clear(PiArr,Sizeof(PiArr));
  mxPi:=0;
  for i:=0 to Analysearten3.Lines.Count-1 do
    begin
      st:=Strip(Analysearten3.Lines[i]);
      if Length(st) in [9,10]
        then
          begin
            if mxPi<1000
              then mxPi:=mxPi+1;
            PiArr[mxPi].Lfd:=ValNr(Copy(st,7,4));
            st:=st[5]+st[6]+'.'+st[3]+st[4]+'.20'+st[1]+st[2];
            PiArr[mxPi].Dat:=DatumVali(st);
            if (PiArr[mxPi].Dat=0) or (PiArr[mxPi].Lfd=0) then mxPi:=mxPi-1;
          end;
    end;
  if mxPi=1000
    then ZurInfo(gx('596:Begrenzung auf 1000 PIs!'));
  xfn:=ExpandFileName(xfn);
  st:=ExtractFilePath(xfn);
  if Rights(st,1)='\' then Delete(st,Length(st),1);
  try
    SysUtils.ForceDirectories(st);
    except
    ZurInfo(gx('597:Das Dateiverzeichnis ')+st+gx('598: kann nicht angelegt werden.'));
    exit;
  end;
  try
    fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
    except
    ZurInfo(gx('599:Die Datei ')+xfn+gx('600: kann nicht angelegt und beschrieben werden.'));
    exit;
  end;
  fsExcel.Size:=0;
  st:=gx('601:PI-Nr;');
  for i:=1 to AnSatz.AnzahlWerte do
    st:=st+Strip(AnSatz.Teil[i].BezeichnungD)+';';
  WriteExcel(st);
  ze:=0;
  HerkunftStl:=TStringlist.Create;
  GetZusatzStl(izuHerkunftsland,HerkunftStl, True);
  //HerkunftStl.LoadFromFile(NormDirvz+'HERKUNFT.TXT');  //##
  Auswertung;
  HerkunftStl.Free;
  fsExcel.Free;
  ZurInfo(gx('602:Es wurden ')+Stri(ze)+gx('603: Einträge in der Datei ')+xfn+gx('604: vermerkt.'));
end;

procedure TAuswertFrage.AlleProbenEinesKundenStatistik;  // init(4)
var ze : integer;
    NurKuNr : integer;
    xfn,st : astring;
    VonDat,BisDat : TTag;
    fsExcel : TFileStream;
    procedure WriteExcel(st:astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;                                                       //MD 29.11.2011
    var sn,zz,Ku,i : integer;
        mj,VonMon,BisMon : TMonatJahr;
        st : astring;
        found : boolean;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        hAnSatz : AnalyseType;
        Info : TInfoTextanzeige;
        Auswert : Boolean;                                                      //MD 29.11.2011
        procedure EineExcelZeile;
        var st : astring;
            r,ges,su{,fa} : real; //ES 21.11.2011 erweitert
            i : integer;        //ES 21.11.2011
            ParaSatz : ParaFixType;                                             //MD 02.12.2011
        begin
          //st:='PI-Nr;KuNr;Produkt;Probenbez1;Bez2;Bez3;Bez4;AnalyseNr;AnalyseBez;PB-Nr;PB-Datum;PA-Nr;';
          st:=cxPI+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          st:=st+Stri(Ku)+';';
          st:=st+Strip(NoSemikolon(NoKomma(ProbenSatz.Produkt)))+';'+
                 Strip(DecodeStruktur(Probensatz.StrukturKey, True)+'.')+';'+                     //MD 03.02.2012
                 Strip(NoSemikolon(NoKomma(ProbenSatz.Charge1)))+';'+
                 Strip(NoSemikolon(NoKomma(ProbenSatz.Charge2)))+';'+           //MD 18.01.2013
                 Strip(ProbenSatz.HerkunftslandKz)+';';                         //MD 18.01.2013
          st:=st+Stri(PrSatz.Analyseart)+';';
          st:=st+Strip(hAnSatz.Oberbegriff)+';';
          st:=st+stri(PrSatz.Unterauftrag)+';';                                 //MD 18.04.2012
          st:=st+cxPB+GetPiKey(PrSatz.PbDat,PrSatz.PbLfd);
          if PrSatz.PbKorrNr>0 then st:=st+Chr($40+PrSatz.PbKorrNr);
          st:=st+';';
          st:=st+DatumStri(PrSatz.PbDat)+';';
          st:=st+Stri(PrSatz.PaNr)+';';
//ES 21.11.2011 Beginn
          ges:=Round(hAnSatz.VkPreis[1]);  // Listenpreis nehmen
//MD 02.12.2011 Beginn
//Bei Fixlisten -> Preise der beauftragten Parameter ermitteln und aufaddieren
          for i := 1 to MaxPruefitems do
            begin
              if PrSatz.Messwert[i].FixListItem > 0
                then
                  begin
                    GetParaFix(hAnsatz.Teil[i].FixListeNr,PrSatz.Messwert[i].FixListItem,ParaSatz);
                    ges:= ges + round(ParaSatz.Preis / 100); //abgespeichert in Cent
                  end;
            end;
//MD 02.12.2011 Ende
          su:=0;
          for i:=1 to 5 do
            su:=su+hAnSatz.Kostenstellen5[i].Anteil;
          for i:=1 to 5 do
            begin
              if su=0
                then r:=0
                else r:=Round(ges*hAnSatz.Kostenstellen5[i].Anteil/su);
              st:=st+Stri(hAnSatz.Kostenstellen5[i].Kostenstelle)+';'+Rdmk(9,2,r)+';';
              su:=su-hAnSatz.Kostenstellen5[i].Anteil;
              ges:=Round(ges-r);
            end;
//ES 21.11.2011 Ende
          st:=st+#13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
        procedure Einzelauswertung(aFlag:boolean);
        var i,kk : integer;
        begin
             for kk:=0 to 2 do
               begin
                 Ku:=ProbenSatz.KundenNummer0;     // übergeordnet definiert, für Excelzeile
                 if kk=1 then Ku:=ProbenSatz.KundenNummer1;
                 if kk=2 then Ku:=ProbenSatz.KundenNummer2;
                 if (Ku>0) and
                    ((Ku=NurKuNr) or (NurKuNr=0))
                   then
                     begin
                       GetKunde(Ku,KuSatz);
                       for i:=1 to MaxPruefAuftrag do
                         if (ProbenSatz.PruefAuftrag[i].Art>0)
                           then
                             begin
                               if aFlag
                                then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                               if ((PrSatz.PbDat >= VonDat) and (PrSatz.PbDat <= BisDat)) or
                                  ((ProbenSatz.PiDat>=VonDat) and (ProbenSatz.PiDat<=BisDat))
                                 then
                                   if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                     then
                                       begin
                                         if aFlag
                                           then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                           else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                                         GetAnalyseart(PrSatz.Analyseart,hAnSatz);
                                         if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                           then EineExcelZeile;
                                       end;
                             end;
                     end;
               end;
        end;
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('605:Das Archiv wird durchsucht...'));
      VonMon:=GetMjAusDat(VonDat);
      BisMon:=GetMjAusDat(BisDat);
      vonMon := VonMon -3;                                                      //MD 29.11.2011 drei Monate früher beginnen
      if VonMon<GetMJ(1,2011) then VonMon:=GetMJ(1,2011);
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

      ze:=0;
      for mj:=VonMon to BisMon do
        if ArchivExists(mj)
          then
            begin
              zz:=0;
              OpenArchiv(mj);
              Info.SetMax(ArProbPiVz.Anzahl div 32,gx('606:Das Archiv ')+GiveMonatStr(mj)+gx('607: wird durchsucht'));
              ArProbPiVz.FirstStr(st,sn,found);
              while found do
                begin
                  zz:=zz+1;
                  if (zz and $1f)=$1f then Info.Up;
                  LoadArProbe(sn,ProbenSatz);
                  Auswert:= false;                                              //MD 29.11.2011
                  for i := 1 to maxpruefauftrag do                              //MD 29.11.2011
                    begin
                      GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      if ((PrSatz.PbDat >= VonDat) and (PrSatz.PbDat <= BisDat){and (Probensatz.PruefAuftrag[i].NachuntersuchNr > 0)}) //MD 29.11.2011
                        then Auswert := true;                                     //MD 29.11.2011
                    end;
                    if ((ProbenSatz.PiDat>=VonDat) and (ProbenSatz.PiDat<=BisDat)) or Auswert  //MD 29.11.2011
                      then Einzelauswertung(true);
                  ArProbPiVz.NextStr(st,sn,found);
                end;
              Info.Up;
            end;
      OpenArchiv(0);

      Info.SetMax(ProbPiVz.Anzahl div 32,gx('608:Die Liste wird vorbereitet...'));
      zz:=0;
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(sn,ProbenSatz);
          Auswert := false;                                                     //MD 29.11.2011
          for i := 1 to maxpruefauftrag do
            begin                                     //MD 29.11.2011
              GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
              if ((PrSatz.PbDat >= VonDat) and (PrSatz.PbDat <= BisDat){and (Probensatz.PruefAuftrag[i].NachuntersuchNr > 0)}) //MD 29.11.2011
               then Auswert := true;                                     //MD 29.11.2011
            end;
            if ((ProbenSatz.PiDat>=VonDat) and (ProbenSatz.PiDat<=BisDat)) or Auswert  //MD 29.11.2011
              then Einzelauswertung(false);
          ProbPiVz.NextStr(st,sn,found);
        end;
      Info.Free;
    end;
begin
  VonDat:=DatumVali(FormDatum(KuVonDat.Text));
  BisDat:=DatumVali(FormDatum(KuBisDat.Text));
  xfn:=Strip(KuExcel.Text);
  if xfn='' then xfn:='AUSWERT.TXT';  //##
  if Ups(Rights(xfn,4))<>'.TXT' then xfn:=xfn+'.txt';

  NurKuNr:=ValNr(KuNr.Text);

  xfn:=ExpandFileName(xfn);
  st:=ExtractFilePath(xfn);
  if Rights(st,1)='\' then Delete(st,Length(st),1);
  try
    SysUtils.ForceDirectories(st);
    except
    ZurInfo(gx('609:Das Dateiverzeichnis ')+st+gx('610: kann nicht angelegt werden.'));
    exit;
  end;
  try
    fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
    except
    ZurInfo(gx('611:Die Datei ')+xfn+gx('612: kann nicht angelegt und beschrieben werden.'));
    exit;
  end;
  fsExcel.Size:=0;
  st:=gx('613:PI-Nr;KuNr;Produkt;Struktur;Probenbez;Bez2;Herkunft;AnalyseNr;AnalyseBez;Unterauftr.;PB-Nr;PB-Datum;PA-Nr;KoSt1;VK1;KoSt2;VK2;KoSt3;VK3;');  //MD 03.02.2012   //ES 21.11.2011 //MD 18.04.2012 //MD 18.01.2013
  WriteExcel(st);
  ze:=0;
  Auswertung;
  fsExcel.Free;
  ZurInfo(gx('614:Es wurden ')+Stri(ze)+gx('615: Einträge in der Datei ')+xfn+gx('616: vermerkt.'));
end;

//MD 29.12.2011 Beginn
procedure TAuswertFrage.ExcelPBvonPA;                                           //MD 29.12.2011 - Init(12)
var ze, PANum : integer;
    xfn,st : astring;
    fsExcel : TFileStream;
    procedure WriteExcel(st:astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;
    var sn,zz,Ku,i : integer;
        mj,VonMon,BisMon : TMonatJahr;
        st : astring;
        found : boolean;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        hAnSatz : AnalyseType;
        Info : TInfoTextanzeige;
        Lang : Byte;
        procedure ExcelParameterZeilen;
        var st, sth : astring;                                                  //MD 12.10.2012
            i, I1 : integer;                                                    //MD 12.10.2012
            Methode : MethodeType;
            ParaSatz : ParaFixType;
            ParaVarSatz : ParaVarType;
            fs : TFileStream;
            WerListSatz : ParaWerType;
            Wert : Real;
            Stl : TStringList;                                                  //MD 12.10.2012
        begin
          Stl:= TStringList.Create;                                             //MD 12.10.2012
          for i := 1 to MaxPruefItems do
             begin
               if (PrSatz.Messwert[i].Eingetragen > 0) and
                  (((PrSatz.Messwert[i].FixListItem>0) and (hAnSatz.Teil[i].FixListeNr>0)) or
                    (PrSatz.Messwert[i].VarListItem>0) or
                    (PrSatz.Messwert[i].WerListItem>0) or
                    (PrSatz.Messwert[i].Wert<>0))
                 then
                   begin
                      st:=cxPI+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';             //PI-Nr
                      st:=st+Stri(Ku)+';';                                                  //Kundennummer
                      st:=st+Strip(ProbenSatz.Produkt)+';'+                                 //Prduktbezeichnung
                             Strip(ProbenSatz.Charge1)+';'+                                 //Charge 1
                             Strip(ProbenSatz.Charge2)+';';                                 //Charge 2
                      st:=st+cxPB+GetPiKey(PrSatz.PbDat,PrSatz.PbLfd);                      //PB- Nr.
                      if PrSatz.PbKorrNr>0 then st:=st+Chr($40+PrSatz.PbKorrNr);            //geänderte Version ?
                      st:=st+';';
                      st:=st+DatumStri(PrSatz.PbDat)+';';                                   //PB- Datum
                      st:=st+Stri(PrSatz.PaNr)+';';                                         //PA- Nr
                      st:=st+Stri(PrSatz.Analyseart)+';';                                   //Analysennummer
                      if Lang = 1 then st:=st+Strip(hAnSatz.LangtextE)+';'                  //engl. Bezeichnung
                      else st:=st+Strip(hAnSatz.LangtextD)+';';                             //deutsche Bezeichnung
//ab hier die Ergebnisse der Parameter
                      if (PrSatz.Messwert[i].FixListItem=0) and (PrSatz.Messwert[i].VarListItem=0)
                        then
                          begin
                            //Parameter stehen fest im Analysesatz
                            if Lang=1 then st := st + strip(hAnSatz.Teil[i].BezeichnungE) + ';'    //Bezeichnung des Parameters
                                      else st := st + strip(hAnSatz.Teil[i].BezeichnungD) + ';';
                            if PrSatz.Messwert[i].WerListItem > 0
                              then
                                begin
                                 OpenParaWer(hAnSatz.Teil[i].WerListeNr,fs);
                                 LoadParaWer(PrSatz.Messwert[i].WerListItem,WerListSatz,fs);
                                 fs.Free;
                                 if WerListSatz.ZusWert = 1
                                   then st:= st + strr(PrSatz.Messwert[i].Wert) + ';'
                                   else
                                     if Lang=1
                                       then
//MD 12.10.2012 Beginn
                                         begin
                                            GetStlfromBuffer(WerListSatz.TextE,SizeOf(WerListSatz.TextE),Stl);
                                            sth:= '';
                                            for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                            st:= st + Strip(Sth) + ';';
                                            Stl.Clear;
                                         end
                                       else                                     //Ergebinstext
                                         begin
                                            GetStlfromBuffer(WerListSatz.TextE,SizeOf(WerListSatz.TextE),Stl);
                                            sth:= '';
                                            for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                            st:= st + Strip(Sth) + ';';
                                            Stl.Clear;
                                         end;
//MD 12.10.2012 Ende
                                 end
                              else st:= st + strr(PrSatz.Messwert[i].Wert) +';';            //Ergebniswert
                            if Prsatz.BestGrenzen[i].Eingetragen <> 27
                              then
		                            st:= st + strip(hAnSatz.Teil[i].EinheitV) + ';'                 //Unit
                              else
		                            st:= st + strip(PrSatz.BestGrenzen[i].Einheit) + ';';                 //Unit
                          end;

                      if (PrSatz.Messwert[i].FixListItem>0) and (PrSatz.Messwert[i].VarListItem=0)
                        then
                          begin
                            //Parameter sTeht in einer "FixListe"
                            OpenParaFix(hAnSatz.Teil[i].FixListeNr,fs);
                            LoadParaFix(PrSatz.Messwert[i].FixListItem,ParaSatz,fs);
                            fs.Free;

                            if Lang=1 then st := st + strip(ParaSatz.TextE) + ';'                 //Bezeichnung des Parameters
                                      else st := st + strip(ParaSatz.TextD) + ';';
                            if PrSatz.Messwert[i].WerListItem > 0
                              then
                                begin
                                 OpenParaWer(hAnSatz.Teil[i].WerListeNr,fs);
                                 LoadParaWer(PrSatz.Messwert[i].WerListItem,WerListSatz,fs);
                                 fs.Free;
                                 if WerListSatz.ZusWert = 1
                                   then st:= st + strr(PrSatz.Messwert[i].Wert) + ';'
                                   else
                                     if Lang=1
                                       then
//MD 12.10.2012 Beginn
                                         begin
                                            GetStlfromBuffer(WerListSatz.TextE,SizeOf(WerListSatz.TextE),Stl);
                                            Sth:= '';
                                            for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                            st:= st + Strip(Sth) + ';';
                                            Stl.Clear;
                                         end
                                       else                                     //Ergebinstext
                                         begin
                                            GetStlfromBuffer(WerListSatz.TextD,SizeOf(WerListSatz.TextD),Stl);
                                            Sth:= '';
                                            for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                            st:= st + Strip(Sth) + ';';
                                            Stl.Clear;
                                         end;
//MD 12.10.2012 Ende
                                 end
                              else st:= st + strr(PrSatz.Messwert[i].Wert) +';';            //Ergebniswert
                            if PrSatz.BestGrenzen[i].Eingetragen <> 27
                              then
		                            st:= st + strip(hAnSatz.Teil[i].EinheitV) + ';'                 //Unit
                              else
		                            st:= st + strip(PrSatz.BestGrenzen[i].Einheit) + ';';                 //Unit

                          end;
                      if (PrSatz.Messwert[i].FixListItem=0) and (PrSatz.Messwert[i].VarListItem>0) and (hAnSatz.Teil[i].VarListeNr>0)
                        then
                          begin
                            //Parameter steht in einer "VarListe"
                            OpenParaVar(hAnSatz.Teil[i].VarListeNr,fs);
                            LoadParaVar(PrSatz.Messwert[i].VarListItem,ParaVarSatz,fs);
                            fs.Free;

                            if Lang=1 then st := st + strip(ParaVarSatz.TextE) + ';'                 //Bezeichnung des Parameters
                                      else st := st + strip(ParaVarSatz.TextD) + ';';
                            if Lang=1
                              then
//MD 17.10.2012 Beginn
                                begin
                                  GetStlfromBuffer(ParaVarSatz.TextE,SizeOf(ParaVarSatz.TextE),Stl);
                                  Sth:= '';
                                  for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                  st:= st + Strip(Sth) + ';';
                                  Stl.Clear;
                                end
                              else
                                begin
                                  GetStlfromBuffer(ParaVarSatz.TextD,SizeOf(ParaVarSatz.TextD),Stl);
                                  Sth:= '';
                                  for I1 := 0 to Stl.Count -1 do Sth := Sth + Stl[I1] + ' ';
                                  st:= st + Strip(Sth) + ';';
                                  Stl.Clear;
                                end;
//MD 17.10.2012 Ende
                            if PrSatz.Messwert[i].Eingetragen=2
                              then st:= st + gx('758:n.a.') + ';'
                              else
                                begin
                                	if PrSatz.BestGrenzen[i].Eingetragen <> 27
                                  	then
                                      begin
                                        if hAnSatz.Teil[i].dpV>0
                                          then
                                            begin
                                              if lang=1
                                                then st:= st + Rdmke(10,hAnSatz.Teil[i].dpV,PrSatz.Messwert[i].Wert) + ';'
                                                else st:= st + Rdmk(10,hAnSatz.Teil[i].dpV,PrSatz.Messwert[i].Wert) + ';';
                                            end
                                          else
                                            begin
                                              if (hAnSatz.WerteDarstellung=6) and (PrSatz.Messwert[i].Wert=0)
                                                then st:= st +';' // bei Polle3
                                                else
                                                  begin
                                                    Wert := PrSatz.Messwert[i].Wert;
                                                    if (Wert <> 0)
                                                      then Wert:= Nround(PrSatz.Messwert[i].Wert,hAnSatz.Teil[i].dpV);
                                                    st:= st + Strr(Wert) + ';'
                                                  end;
                                            end;
                                        end
                                  else
                                    begin
                                      if PrSatz.BestGrenzen[i].dp>0
                                        then
                                          begin
                                            if lang=1
                                              then st:= st + Rdmke(10,PrSatz.BestGrenzen[i].dp,PrSatz.Messwert[i].Wert) + ';'
                                              else st:= st + Rdmk(10,PrSatz.BestGrenzen[i].dp,PrSatz.Messwert[i].Wert) + ';';
                                          end
                                        else
                                          begin
                                            if (hAnSatz.WerteDarstellung=6) and (PrSatz.Messwert[i].Wert=0)
                                              then st:= st +';' // bei Polle3
                                              else
                                                begin
                                                  Wert := PrSatz.Messwert[i].Wert;
                                                  if (Wert <> 0)
                                                    then Wert:= Nround(PrSatz.Messwert[i].Wert,PrSatz.BestGrenzen[i].dp);
                                                  st:= st + Strr(Wert) + ';'
                                                end;
                                          end;
                                    end;
                                end;
                            if PrSatz.BestGrenzen[i].Eingetragen <> 27
                            	then
		                            st:= st + strip(hAnSatz.Teil[i].EinheitV) + ';'                 //Unit
                              else
                                st:= st + strip(PrSatz.BestGrenzen[i].Einheit) + ';';                 //Unit
		                        end;
//Methodentext
                      if (Length(Strip(hAnSatz.LangtextD))>0) or
                         ((hAnSatz.Teil[i].FixListeNr>0) and (PrSatz.Messwert[i].FixListItem>0))
                        then
                          if (hAnSatz.Teil[i].MethodeNr>0) and (i <= hAnSatz.AnzahlWerte)
                            then
                              begin
                                GetMethode(hAnsatz.Teil[i].MethodeNr, Methode);
                                st:= st + strip(Methode.Bezeichnung) + ';';                         //Methodenbezeichnung
                                if (Methode.AccNac = 1) and (hAnSatz.Akkreditiert=1)
                                  then St:= st + 'a' + ';'                                   //Methodenakkreditierung
                                  else St:= st + 'na' + ';';
                              end
                            else st:= st + ';;'
                        else st:= st + ';;';

                      st:=st+#13#10;
                      fsExcel.Write(st[1],Length(st));
                      ze:=ze+1;
                   end;
             end;
        end;
        procedure Einzelauswertung(aFlag:boolean);
        var i,kk : integer;
        begin
             for kk:=0 to 2 do
               begin
                 Ku:=ProbenSatz.KundenNummer0;     // übergeordnet definiert, für Excelzeile
                 if kk=1 then Ku:=ProbenSatz.KundenNummer1;
                 if kk=2 then Ku:=ProbenSatz.KundenNummer2;
                 if Ku>0
                   then
                     begin
                       GetKunde(Ku,KuSatz);
                       lang:=KuSatz.Sprache;
                       for i:=1 to MaxPruefAuftrag do
                         if (ProbenSatz.PruefAuftrag[i].Art>0)
                           then
                             begin
                               if ProbenSatz.Pruefauftrag[i].PANr = PANum
                                 then
                                   if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                     then
                                       begin
                                         if aFlag
                                           then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                           else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                                         GetAnalyseart(PrSatz.Analyseart,hAnSatz);
                                         if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                           then ExcelParameterZeilen;
                                       end;
                             end;
                     end;
               end;
        end;
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('605:Das Archiv wird durchsucht...'));
      VonMon:=GetMJ(5,2011);                                                    //MD 29.12.2011 Komplettes Archiv durchsuchen
      BisMon:=GetMjAusDat(Datumvali(Datum));
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);

      ze:=0;
      for mj:=VonMon to BisMon do
        if ArchivExists(mj)
          then
            begin
              zz:=0;
              OpenArchiv(mj);
              Info.SetMax(ArProbPiVz.Anzahl div 32,gx('606:Das Archiv ')+GiveMonatStr(mj)+gx('607: wird durchsucht'));
              ArProbPiVz.FirstStr(st,sn,found);
              while found do
                begin
                  zz:=zz+1;
                  if (zz and $1f)=$1f then Info.Up;
                  LoadArProbe(sn,ProbenSatz);
                  for i := 1 to maxpruefauftrag do                              //MD 29.11.2011
                    begin
                      GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      if Probensatz.PruefAuftrag[i].PaNr = PANum
                        then Einzelauswertung(true);
                    end;
                  ArProbPiVz.NextStr(st,sn,found);
                end;
              Info.Up;
            end;
      Info.Free;
    end;
begin
  PANum := vali(PANr.Text);
  if PANum = 0 then exit;
  xfn:='EXCEL\ExportPA_'+Strip(PANr.Text)+'.CSV';
  if Ups(Rights(xfn,4))<>'.CSV' then xfn:=xfn+'.csv';

  xfn:=ExpandFileName(xfn);
  st:=ExtractFilePath(xfn);
  if Rights(st,1)='\' then Delete(st,Length(st),1);
  try
    SysUtils.ForceDirectories(st);
    except
    ZurInfo(gx('609:Das Dateiverzeichnis ')+st+gx('610: kann nicht angelegt werden.'));
    exit;
  end;
  try
    fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
    except
    ZurInfo(gx('611:Die Datei ')+xfn+gx('612: kann nicht angelegt und beschrieben werden.'));
    exit;
  end;
  fsExcel.Size:=0;
  st:=gx('5546:Sample no.;Customer;Product;Sample des. 1;Sample des. 2;Sample Report;Date of SR;Order No;Labcode;Name of test;Analytical parameter;Result;Unit;Method;acc/nac;');
  WriteExcel(st);
  ze:=0;
  Auswertung;
  fsExcel.Free;
  ZurInfo(gx('614:Es wurden ')+Stri(ze)+gx('615: Einträge in der Datei ')+xfn+gx('616: vermerkt.'));
end;
//MD 29.12.2011 Ende

procedure TAuswertFrage.SuchButton1Click(Sender: TObject);
var i,j,nr,sn : integer;
    found : boolean;
    st : astring;
    AnSatz : AnalyseType;
begin
  st:=Ups(InputBox(gx('617:Analysearten suchen'),gx('618:Die ersten relevanten Buchstaben eingeben:'),''));
  if Length(st)=0 then exit;
  AnalyseVz.FirstInt(nr,sn,found);
  while found do
    begin
      LoadAnalyseart(sn,AnSatz);
      if Ups(Copy(AnSatz.Oberbegriff,1,Length(st)))=st
        then
          OffenAnalysenMemo.Lines.Add(Stri(AnSatz.Nummer)+'='+Strip(AnSatz.Oberbegriff));
      AnalyseVz.NextInt(nr,sn,found);
    end;
  for i:=0 to OffenAnalysenMemo.Lines.Count-1 do
    begin
      nr:=ValNr(OffenAnalysenMemo.Lines[i]);
      for j:=i+1 to OffenAnalysenMemo.Lines.Count-1 do
        if ValNr(OffenAnalysenMemo.Lines[j])=nr
          then OffenAnalysenMemo.Lines[j]:='';
    end;
  i:=0;
  while i<OffenAnalysenMemo.Lines.Count do
    if ValNr(OffenAnalysenMemo.Lines[i])=0
      then OffenAnalysenMemo.Lines.Delete(i)
      else i:=i+1;
end;

//XF 16.06.2014 Beginn
procedure TAuswertFrage.TxtPIInLab_PbNummer1OnExit(Sender: TObject);
var st:String;
    nr, lfd: Integer;
    zeileNum: String;
    //
    Procedure SetProbBeglLabor(ST:String);
    var sn, snProbe, iZeileNum: Integer;
        PIAntStatus: Integer;
        PIAntStatusText: String;
        PIAktStatusText: String;
        Data: Probentype;
        PSatz : PruefType;
        tag,mon,jahr : word;
        hour,minute,sec,msec : word;
        stDate,tiTime : string;
        doSave: boolean;
    begin {SetProbBeglLabor}
      if Length(Strip(ST))=0 then exit;
      snProbe:=ProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      if snProbe>0
        then
          begin
            LoadProbe(snProbe,Data);
            iZeileNum := Vali(zeileNum);
            sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd, iZeileNum));
            if sn=0   // Prüflesen zur Fehleranalyse
              then
                  LblPIInLab_Mitteilung.Caption := LblPIInLab_Mitteilung.Caption + sLineBreak +
                                                  'Fehler! Der Pruefauftrag wurde nicht richtig gefunden!'
              else
                begin
                  LblPIInLab_Mitteilung.Caption := LblPIInLab_Mitteilung.Caption + sLineBreak +
                                                   'PI: ' + GetPiKey(Data.PIDat, Data.PILfd);
                  GetPruefung(Data.PIDat, Data.PILfd, Vali(zeileNum), PSatz);
                  if NetLock(fPruef, sn, NetJobNr)
                    then
                      begin
                        //
                        PIAntStatus := PSatz.PiInLabor.Status;
                        PIAntStatusText := 'Nicht im Labor';
                        case PIAntStatus of
                          1: begin
                              PIAntStatusText := 'Im Labor';
                            end;
                          2: begin
                              PIAntStatusText := 'Aus Labor';
                            end;
                        end;
                        PSatz.PiInLabor.Status := KuerzelBox_SelStatus;
                        //
                        DecodeDate(Date,jahr,mon,tag);
                        stDate:=Rights('0'+stri(tag),2)+'.'+Rights('0'+stri(mon),2)+'.'+Rights('0000'+stri(jahr),4);
                        DecodeTime(Time,hour,minute,sec,msec);
                        tiTime:=Rights(' '+stri(hour),2)+':'+Rights('0'+stri(minute),2);
                        //
                        doSave := false;
                        case PSatz.PiInLabor.Status of
                          0: begin
                              PSatz.PiInLabor.WerIn  := 0;
                              PSatz.PiInLabor.DatIn  := 0;
                              PSatz.PiInLabor.ZeitIn := 0;
                              PSatz.PiInLabor.WerAus := 0;
                              PSatz.PiInLabor.DatAus := 0;
                              PSatz.PiInLabor.ZeitAus := 0;
                              PIAktStatusText := 'Nicht im Labor';
                              doSave := true;
                            end;
                          1:
                            begin
                              if PIAntStatus = 0 then
                              begin
                                PSatz.PiInLabor.WerIn  := KuerzelBox_SelWer;
                                PSatz.PiInLabor.DatIn  := DatumVali(FormDatum(stDate));
                                PSatz.PiInLabor.ZeitIn := ZeitVali(FormDatum(tiTime));
                                PSatz.PiInLabor.WerAus := 0;
                                PSatz.PiInLabor.DatAus := 0;
                                PSatz.PiInLabor.ZeitAus := 0;
                                doSave := true;
                              end;
                              PIAktStatusText := 'Im Labor';
                            end;
                          2: begin
                              if PIAntStatus = 1 then
                              begin
                                PSatz.PiInLabor.WerAus  := KuerzelBox_SelWer;
                                PSatz.PiInLabor.DatAus  := DatumVali(FormDatum(stDate));
                                PSatz.PiInLabor.ZeitAus := ZeitVali(FormDatum(tiTime));
                                doSave := true;
                              end;
                              PIAktStatusText := 'Aus Labor';
                          end;
                        end;
                        //
                        if doSave then
                        begin
                          LblPIInLab_Mitteilung.Caption := LblPIInLab_Mitteilung.Caption + sLineBreak +
                                                           'Gegenwärtige Status: (' + Stri(PIAntStatus) +
                                                           ') ' + PIAntStatusText + sLineBreak +
                                                           'Neue Status: (' + Stri(PSatz.PiInLabor.Status) +
                                                           ') ' + PIAktStatusText;
                          fSeek(fPruef,sn);
                          fWrite(fPruef,PSatz);
                          NetUnLock(fPruef,sn,NetJobNr);
                          //
                          if (iZeileNum>0) and (iZeileNum<31) then
                          begin
                            Data.PruefAuftrag[iZeileNum].StatusLabor := KuerzelBox_SelStatus;
                            SaveProbe(snProbe,Data);
                          end;
                          //
                        end
                        else
                          LblPIInLab_Mitteilung.Caption := LblPIInLab_Mitteilung.Caption + sLineBreak +
                                                           'Gegenwärtige Status: (' + Stri(PIAntStatus) +
                                                           ') ' + PIAntStatusText + sLineBreak +
                                                           'Keine Änderung';
                      end
                    else begin
                      LblPIInLab_Mitteilung.Caption := LblPIInLab_Mitteilung.Caption + sLineBreak +
                                                       '*** PI Blockiert! ***';
                    end;
                end;
          end
        else
          LblPIInLab_Mitteilung.Caption := LblPIInLab_Mitteilung.Caption +
                                           'Fehler! Die Probe wurde nicht richtig gefunden!';
    end; {SetProbBeglLabor}
    //
begin
  st := Strip(TxtPIInLab_PbNummer.Text);
  zeileNum := '0';
  LblPIInLab_Mitteilung.Caption := '';
  if (Length(st)<11) or (Length(st)>12)
    then
      begin
        LblPIInLab_Mitteilung.Caption := 'Bitte, träg eine Probebegleitscheinnummer ein!';
        exit;
      end;
  if Length(st)=11
    then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
  //
  if (Lefts(st,1)='8') or (Lefts(st,1)='7') // Probenbegleitschein gescannt
  then
    begin
      nr:=Vali(Copy(st,2,4));  // 1=Kennziffer, 2-5=ScanDat, 6-9=lfdnr 10-11=ulfd
      lfd:=Vali(Copy(st,6,4));
      zeileNum:=Copy(st,10,2);
      st:=GetPiKey(ScanDatumtoDatum(nr),lfd);    // umsetzen auf normalen Suchstring
      if (nr>0) and (lfd>0)
        then
          begin
            SetProbBeglLabor(st); // PI aufrufen
          end;
    end
  else
    LblPIInLab_Mitteilung.Caption := gx('2691:falsches Label gescannt !');
  //
  LblPIInLab_Mitteilung.Caption := LblPIInLab_Mitteilung.Caption + '.';
  ActiveControl := TxtPIInLab_PbNummer;
  TxtPIInLab_PbNummer.Text := '';
end;

procedure TAuswertFrage.PersonImLaborKuerzelBox1OnChange(Sender: TObject);
var
  i,j:integer;
  st : astring;
begin
  for i:=0 to StlKuerzeln.Count-1 do
    begin
      st:=StlKuerzeln[i];
      j:=Pos(' ',st);
      if Ups(Copy(st,1,j-1))=Ups(Strip(PersonImLaborKuerzelBox.Text))
        then KuerzelBox_SelWer:=ValNr(copy(st,j+1,3))
    end;
    ActiveControl:=TxtPIInLab_PbNummer;
end;

procedure TAuswertFrage.CmbPIInLab_InAus1OnChange(Sender: TObject);
begin
  KuerzelBox_SelStatus := ValNr(Lefts(CmbPIInLab_InAus.Text, 1));
  ActiveControl:=TxtPIInLab_PbNummer;
end;

procedure TAuswertFrage.CmdPBGnhm_OKClick(Sender: TObject);
var st:String;
    i,sn, snData  : integer;
    mj : TMonatJahr;
    Data : ProbenType;
    //
    Abbruch: Boolean;
    //
    procedure GenehmPB();
    var i,sn : integer;
        PSatz : PruefType;
        TmpTTag: TTag;
        TmpPbLfd: word;
        tag,mon,jahr : word;
        hour,minute,sec,msec : word;
        stDate,tiTime : string;
        LstItm : TListItem;
        StrPIDat : string;
        StrPI : string;
    begin
      LblPBGnhm_Mitteilung.Caption := '';
      TmpPbLfd := Vali(Copy(st,7,4));
      TmpTTag := DatumVali(Copy(st,5,2) + '.' + Copy(st,3,2) + '.20'+ Copy(st,1,2));
      StrPIDat := DatumStri(Data.PIDat);
      StrPI := Copy(StrPIDat,7,4) + Copy(StrPIDat,4,2) + Copy(StrPIDat,1,2) + Rights('0000'+stri(Data.PILfd),4);
      for i := 1 to MaxPruefAuftrag do
        begin
          if Data.PruefAuftrag[i].Art > 0
          then begin
            getPruefung(Data.PIDat,Data.PILfd,i,PSatz);
            if (PSatz.PbDat>0) and (PSatz.PbLfd>0) and
              (PSatz.PbDat=TmpTTag) and (PSatz.PbLfd=TmpPbLfd)
              then begin
                LblPBGnhm_Mitteilung.Caption := 'PbDat:' + DatumStri(PSatz.PbDat) + '. St:' + Copy(st,1,6);
                sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd, i));
                NumLstBoxItems := NumLstBoxItems + 1;
                if sn=0   // Prüflesen zur Fehleranalyse
                  then begin
                    LblPBGnhm_Mitteilung.Caption := 'Fehler! Der Prüfbericht wurde nicht richtig gefunden!';
                    //
                    LstItm := LvwPBGnhm_Letztes.Items.Add;
                    LstItm.Caption := Stri(999999-NumLstBoxItems);
                    LstItm.SubItems.Add(stri(NumLstBoxItems));
                    LstItm.SubItems.Add('Fehler');
                    LstItm.SubItems.Add(Copy(st,1,10));
                    LstItm.SubItems.Add(' PI' + StrPI);
                    //LbxPBGnhm_Leztes.Items.Append();
                    //
                    end
                  else begin
                    // MS 13.11.2017 Beginn
                    // if NetLock(fPruef, sn, NetJobNr) then
                    if NetLock(fPruef, sn, NetJobNr)and NetLock(fProben,snData,NetJobNr) then
                    // MS 13.11.2017 Ende
                      begin
                        if ChkPBGnhm_Genehm.Checked then
                        begin
                          DecodeDate(Date,jahr,mon,tag);
                          stDate:=Rights('0'+stri(tag),2)+'.'+Rights('0'+stri(mon),2)+'.'+Rights('0000'+stri(jahr),4);
                          DecodeTime(Time,hour,minute,sec,msec);
                          tiTime:=Rights(' '+stri(hour),2)+':'+Rights('0'+stri(minute),2);

                          // MS 13.11.2017 Beginn
                          Data.PruefAuftrag[i].Genehmigt := 1;
                          // MS 13.11.2017 Ende
                          PSatz.PBGenehmigung.Genehmigt := 1;
                          PSatz.PBGenehmigung.Wer := Zugriff.Nummer;
                          PSatz.PBGenehmigung.Dat := DatumVali(FormDatum(stDate));
                          PSatz.PBGenehmigung.Zeit := ZeitVali(FormDatum(tiTime));
                          //
                          LstItm := LvwPBGnhm_Letztes.Items.Add;
                          LstItm.Caption := Stri(999999-NumLstBoxItems);
                          LstItm.SubItems.Add(stri(NumLstBoxItems));
                          LstItm.SubItems.Add('Genehmigt');
                          LstItm.SubItems.Add(Copy(st,1,10));
                          LstItm.SubItems.Add(' PI' + StrPI);
                          //
                        end
                        else begin
                          PSatz.PBGenehmigung.Genehmigt := 0;
                          PSatz.PBGenehmigung.Wer := 0;
                          PSatz.PBGenehmigung.Dat := 0;
                          PSatz.PBGenehmigung.Zeit := 0;
                          //
                          LstItm := LvwPBGnhm_Letztes.Items.Add;
                          LstItm.Caption := Stri(999999-NumLstBoxItems);
                          LstItm.SubItems.Add(stri(NumLstBoxItems));
                          LstItm.SubItems.Add('- Ungenehm.');
                          LstItm.SubItems.Add(Copy(st,1,10));
                          LstItm.SubItems.Add(' PI' + StrPI);
                          //
                        end;
                        fSeek(fPruef,sn);
                        fWrite(fPruef,PSatz);
                        NetUnLock(fPruef,sn,NetJobNr);
                        // MS 13.11.2017 Beginn
                        SaveProbe(snData, Data);
                        NetUnLock(fProben,snData,NetJobNr);
                        // MS 13.11.2017 Ende
                      end;
                  end;
              end;
          end;
        end;
    end;
    //
    //
begin
  st := Strip(TxtPBGnhm_PbNummer.Text);
  if (Length(st)<11) or (Length(st)>12)
    then
      begin
        LblPBGnhm_Mitteilung.Caption := 'Bitte, träg eine Prüfberichtenummer ein!';
        exit;
      end;
  if Length(st)=11
    then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
  //
  if Lefts(st,1)='2'  // Kennzeichen für PB
  then
    begin
      st:=Copy(st,2,10);
      sn:=ProbPbVz.ReadStr(st);  // 10-stell. PB-Schlüssel
      snData := sn;
      if sn>0
        then
          begin
            LoadProbe(sn,Data);
            GenehmPB();
          end
        else
          begin
            mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
            for i:=0 to 11 do      // max 1 Jahr rückwärts durchsuchen
              if ArchivExists(mj-i)
                then
                  begin
                    OpenArchiv(mj-i);
                    sn:=ArProbPbVz.ReadStr(st);
                    if sn>0
                      then
                        begin
                          LoadArProbe(sn,Data);
                          //SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,mj-i);
                          LblPBGnhm_Mitteilung.Caption := stri(Data.KundenNummer0);// + Data.PIDat + Data.PILfd;
                          exit;  // gefunden, Eingabe durchführen
                        end;
                  end;
            LblPBGnhm_Mitteilung.Caption := gx('2688:Diese %1-Nummer existiert nicht!  ');
          end;
    end
  else
    LblPBGnhm_Mitteilung.Caption := gx('5733:Falsches PB gescannt !');
  //
  ActiveControl := TxtPBGnhm_PbNummer;
  TxtPBGnhm_PbNummer.Text := '';
end;

//XF 16.06.2014 Ende

procedure TAuswertFrage.ExcelPiWerteStatistik(DirektFlag:boolean);  // init(5=false 7=true)
var i,j,NurKuNrMx : integer;
    NurKuNr : array [1..20] of integer;
    DruckArt : integer;
    SofortDruck,MitPi,MitNullwerte : boolean;
    xfn,st,NurHerkunft : astring;
    mxc : integer;
    Grenzen : array [1..10] of real;
    //Jahre : array [1..3] of integer;
    VonBis : array [1..3] of record von,bis : TTag; end;
    fsExcel : TFileStream;
    Stl : TStringlist;
    HerkunftStl : TStringlist;
    Analyseartenliste : TStringlist;
    Analyseartenteile : TStringlist;
    AnSatz : AnalyseType;
    Drucker : TDru;
    procedure WriteExcel(st:astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;
    var i,j,n,sn,z,ze{,zz,ArchivJahr,mk,kk,KuNr,md,ja,mx} : integer;
        VonMj,BisMj,mj : TMonatJahr;
        //MerkPos,MerkPos2 : int64;
        Anz : array [1..3,0..100,1..11] of integer;
        MerkSatz : record
                       a3,b100,c11 : byte;
                       PiDat:TTag;
                       PiLfd:word;
                       Messwert:real;
                       Herkunft:char3;
                       KundeNr:integer;
                       Produkt:char75;
                       Analysenart:integer;
                   end;
        st,sh{,fn},shk1,shk2 : astring;
        von,bis : real;
        found{,b,bk} : boolean;
        //fs : TFileStream;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        AnSatz{,hAnSatz} : AnalyseType;
        mms : TMemorystream;
        Info : TInfoTextanzeige;
        procedure Newkopf;
        begin
          with Drucker do
            begin
                      if PrintNr>0 then PrintNewpage;
                      Startpage(2,0,0);
                      PrintStand(gx('619:Statistische Auswertung'));
                      if Length(NurHerkunft)>0 then PrintLine(gx('620:Herkunftsland : ')+NurHerkunft);
                      PrintNr:=6;
                      PrintXY(1,-1,gx('621:Analyten'));
                      PrintXY(30,-1,gx('622:Grenzwerte'));
                     {PrintXYR(60,PrintNr-1,'7/'+Stri(Jahre[1]));
                      PrintXYR(60,-1,'-6/'+Stri(Jahre[2]));
                      PrintXYR(70,PrintNr-1,'7/'+Stri(Jahre[2]));
                      PrintXYR(70,-1,'-6/'+Stri(Jahre[3]));
                      PrintXYR(80,-1,'Summe');}
                      SetSchrift(30,0,0,'');
                      if VonBis[1].bis>0
                       then
                        begin
                          PrintXYR(60,PrintNr-1,DatumStri(VonBis[1].Von));
                          PrintXYR(60,-1,'-'+DatumStri(VonBis[1].Bis));
                        end;
                      if VonBis[2].bis>0
                       then
                        begin
                          PrintXYR(70,PrintNr-1,DatumStri(VonBis[2].Von));
                          PrintXYR(70,-1,'-'+DatumStri(VonBis[2].Bis));
                        end;
                      if VonBis[3].bis>0
                       then
                        begin
                          PrintXYR(80,PrintNr-1,DatumStri(VonBis[3].Von));
                          PrintXYR(80,-1,'-'+DatumStri(VonBis[3].Bis));
                        end;
                      SetSchrift(40,0,0,'');
                      PrintNewline;
            end;
        end;
        procedure EineZeile(Wert:real);
        var //i : integer;
            st : astring;
        begin
          with Drucker do
            begin
              if (PrintNr<=1) or (PrintNr>70)
                then
                  begin
                    if PrintNr>1 then PrintNewpage;
                    StartPage(2,0,0);
                    PrintStand(gx('623:Auflistung der Werte'));
                    //PrintXY(1,4,'Analyse '+Stri(AnArt)+' '+Strip(AnSatz.Oberbegriff));
                    //PrintXY(1,5,'Teilbereich '+Stri(AnTeil)+' '+Strip(AnSatz.Teil[AnTeil].BezeichnungD));
                    //PrintXY(1,6,'Zeitraum '+DatumStri(VonPi)+' - '+DatumStri(BisPi));
                    if Length(NurHerkunft)>0 then Printword(gx('624:   Herkunftsland: ')+NurHerkunft);
                    SetSchrift(38,0,0,'');
                    PrintXY(1,8,gx('625:PI-Nummer'));
                    PrintXY(12,8,gx('626:Messwert'));
                    PrintXY(22,8,gx('627:Herkunft'));
                    PrintXY(30,8,gx('628:Bezeichnung der Probe lt. Kunde'));
                    RahmenXY(1,8,80,8,1,0,0);
                    PrintNr:=10;
                  end;
              PrintXY( 1,-1,GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd));
              PrintXY(12,-1,Strr(Wert));
              st:=Strip(Probensatz.HerkunftslandKz);
              if (Length(st)=0) or (st='_') then st:=Strip(KuSatz.LandKz);   //MD 28.07.2011

              {for i:=0 to HerkunftStl.Count-1 do
                begin
                  sh:=HerkunftStl[i];
                  i:=Pos('|',st);
                  if i>0 then if Strip(Copy(sh,j+1,5))=Strip(Probensatz.HerkunftslandKz)
                  j:=
                  if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
                  then begin st:=HerkunftStl[i]; break; end;
              i:=Pos('=',st); if i>0 then Delete(st,1,i);
              i:=Pos('|',st); if i>0 then Delete(st,i,255);}

              {for i:=0 to HerkunftStl.Count-1 do
                if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
                  then begin st:=HerkunftStl[i]; break; end;
              i:=Pos('=',st); if i>0 then Delete(st,1,i);
              i:=Pos('|',st); if i>0 then Delete(st,i,255);}
              PrintXY(22,-1,Copy(Strip(st),1,8));
              PrintXY(30,-1,Lefts(Strip(ProbenSatz.Charge1)+', '+Strip(ProbenSatz.Charge2),54));
              PrintNewline;
              z:=z+1;
            end;
        end;
        procedure EineExcelZeile(Wert:real);
        var i : integer;
            st,sh,hs : astring;
            sh1,sh2 : astring;
        begin
          {st:='';
          for i:=0 to HerkunftStl.Count-1 do
            if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
              then begin st:=HerkunftStl[i]; break; end;
          i:=Pos('=',st); if i>0 then Delete(st,1,i);
          i:=Pos('|',st); if i>0 then Delete(st,i,255);
          hs:=Strip(st);}
          hs:=Strip(Probensatz.HerkunftslandKz);
          if (Length(hs)=0)  or (hs='_')then hs:=Strip(KuSatz.LandKz);      //MD 28.07.2011
          st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          sh:=DatumStri(ProbenSatz.PiDat);
          st:=st+Copy(sh,7,4)+';'+Copy(sh,4,2)+';'+Copy(sh,1,2)+';';
          sh:=Rdms(Wert);
          i:=Pos('.',sh); if i>0 then sh:=Copy(sh,1,i-1)+','+Copy(sh,i+1,255);
          sh1:=Strip(ProbenSatz.Charge1);
          sh2:=Strip(ProbenSatz.Charge2);
          while Pos(';',sh1)>0 do sh1[Pos(';',sh1)]:=',';
          while Pos(';',sh2)>0 do sh2[Pos(';',sh2)]:=',';
          st:=st+sh+';'+
              hs+';'+
              Strip(KuSatz.LandKz)+';'+
              Strip(KuSatz.KKuerzel)+';'+
              sh1+';'+
              sh2+';'+
              #13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
        procedure Unterposten(b100,c11:integer; shk1,shk2:astring);
        var k,mx : integer;
            st,sh0,sh1,sh2,sh3,sh4,sh5 : astring;
            Stl1,Stl2,Stl3 : TStringlist;
            procedure GetShAusSt(st:astring);
            var ku : integer;
            begin
              sh1:=cxPI+Copy(st,1,10);           // PI
              ku:=Vali(Copy(st,11,8));          // KuNr
              GetKunde(ku,Kusatz);
              sh0:=Copy(st,19,8);               // AnalyseNr
              sh2:=Stri(ku)+';'+Strip(KuSatz.Firma);  // Kunde
              sh3:=Strip(Copy(st,27,3));        // Herkunft
              sh4:=Strip(Copy(st,30,10));       // Messwert
              sh5:=Strip(Copy(st,40,40));       // Produkt
              while Pos(';',sh5)>0 do sh5[Pos(';',sh5)]:=',';
            end;
        begin
          with Drucker do
                      begin
                        Stl1:=TStringlist.Create;
                        Stl2:=TStringlist.Create;
                        Stl3:=TStringlist.Create;
                        mms.Position:=0;
                        while mms.Position<mms.Size do
                          begin
                            mms.Read(MerkSatz,Sizeof(MerkSatz));
                            if (MerkSatz.b100=b100) and (MerkSatz.c11=c11)
                             then
                               begin
                                 st:=GetPiKey(MerkSatz.PiDat,MerkSatz.PiLfd)+
                                     Rights('00000000'+Stri(MerkSatz.KundeNr),8)+
                                     Rights('00000000'+Stri(MerkSatz.Analysenart),8)+
                                     MerkSatz.Herkunft+
                                     Lefts(Strr(MerkSatz.Messwert)+Space(10),10)+
                                     Strip(MerkSatz.Produkt);
                                 case MerkSatz.a3 of
                                   1 : Stl1.Add(st);
                                   2 : Stl2.Add(st);
                                   3 : Stl3.Add(st);
                                 end;
                              end;
                          end;
                        Stl1.Sort;
                        Stl2.Sort;
                        Stl3.Sort;
                        mx:=Max(Stl1.Count,Stl2.Count);
                        mx:=Max(mx,Stl3.Count);
                        {for k:=Stl1.Count+1 to mx do Stl1.Add('');
                        for k:=Stl2.Count+1 to mx do Stl2.Add('');
                        for k:=Stl3.Count+1 to mx do Stl3.Add('');}
                        SetSchrift(32,0,0,'');
                        for k:=0 to mx-1 do
                          begin
                            if (PrintNr>70) or (PrintNr=0)
                              then begin Newkopf; SetSchrift(32,0,0,''); end;
                            if k<Stl1.Count
                              then PrintXYR(60,-1,cxPI+Copy(Stl1[k],1,10));
                            if k<Stl2.Count
                              then PrintXYR(70,-1,cxPI+Copy(Stl2[k],1,10));
                            if k<Stl3.Count
                              then PrintXYR(80,-1,cxPI+Copy(Stl3[k],1,10));
                            PrintNewline;
                            if (Druckart and 2)>0
                              then
                                begin
                                  st:=shk1+';'+shk2+';;;;';
                                  if k<Stl1.Count
                                    then
                                      begin
                                        GetShAusSt(Stl1[k]);
                                        st:=st+sh0+';'+     // Analysenart
                                               sh1+';'+     // PI
                                               sh4+';'+     // Messwert
                                               sh3+';'+     // Herkunft
                                               sh5+';'+     // Produkt
                                               sh2+';';     // KuNr+';'+KuKürzel
                                      end
                                    else st:=st+';;;;;;;';
                                  if k<Stl2.Count
                                    then
                                      begin
                                        GetShAusSt(Stl2[k]);
                                        st:=st+sh0+';'+     // Analysenart
                                               sh1+';'+     // PI
                                               sh4+';'+     // Messwert
                                               sh3+';'+     // Herkunft
                                               sh5+';'+     // Produkt
                                               sh2+';';     // KuNr+';'+KuKürzel
                                      end
                                    else st:=st+';;;;;;;';
                                  if k<Stl3.Count
                                    then
                                      begin
                                        GetShAusSt(Stl3[k]);
                                        st:=st+sh0+';'+     // Analysenart
                                               sh1+';'+     // PI
                                               sh4+';'+     // Messwert
                                               sh3+';'+     // Herkunft
                                               sh5+';'+     // Produkt
                                               sh2+';';     // KuNr+';'+KuKürzel
                                      end
                                    else st:=st+';;;;;;;';

                                  {if k<Stl1.Count    // Linkogel 19.05.08 vielleicht
                                    then st:=st+Copy(Stl1[k],10,40);
                                  st:=st+';';
                                  if k<Stl2.Count
                                    then st:=st+Copy(Stl2[k],10,40);
                                  st:=st+';';
                                  if k<Stl3.Count
                                    then st:=st+Copy(Stl3[k],10,40);
                                  st:=st+';';{}

                                  WriteExcel(st);
                                end;
                          end;
                        SetSchrift(40,0,0,'');

                        Stl1.Free;
                        Stl2.Free;
                        Stl3.Free;
                      end;

        end;
        procedure AuswerteProbe(mj:TMonatJahr; var ProbenSatz:ProbenType);
        var i,j,k,l,ja,kk,KuNr : integer;
            b,bk : boolean;
        begin
          for ja:=1 to 3 do
           if VonBis[ja].bis>0
           then
           if (ProbenSatz.PiDat>=VonBis[ja].von) and (ProbenSatz.PiDat<=VonBis[ja].bis)
           then
            begin
             b:=false;
             for kk:=0 to 2 do
               begin
                 KuNr:=ProbenSatz.KundenNummer0;
                 if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                 if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                 if KuNr>0
                   then
                     begin
                       GetKunde(KuNr,KuSatz);
                       sh:=Strip(ProbenSatz.HerkunftslandKz);
                       if (Length(sh)=0)  or (sh='_') then sh:=Strip(KuSatz.LandKz);   //MD 28.07.2011
                       bk:=false;
                       if NurKuNrMx=0 then bk:=true;
                       for i:=1 to NurKuNrMx do
                         if KuNr=NurKuNr[i] then bk:=true;
                       if bk
                         then
                           if (Length(NurHerkunft)=0) or (NurHerkunft=Ups(sh))
                             then
                               for i:=1 to MaxPruefAuftrag do
                                 if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                  then
                                   begin
                                    if DirektFlag or  // ohne nach ähnlichem Text zu suchen
                                      (Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0)
                                       then
                                         begin
                                           if mj=0
                                             then GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                             else GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                                           if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                             then b:=true;
                                         end;
                                   end;
                     end;
               end;
             if b
              then  // muss einmal gezählt werden
                for i:=1 to MaxPruefAuftrag do
                  if Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0
                   then
                    begin
                      if mj=0
                        then GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                        else GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      GetAnalyseart(ProbenSatz.PruefAuftrag[i].Art,AnSatz);
                      if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                       then
                        for j:=1 to AnSatz.AnzahlWerte do
                          if PrSatz.Messwert[j].Eingetragen>0
                            then
                              begin
                                if DirektFlag // ohne nach ähnlichem Text zu suchen
                                  then k:=j
                                  else
                                    k:=Analyseartenteile.IndexOf(Strip(AnSatz.Teil[j].BezeichnungD))+1;
                                if k>0
                                  then
                                    begin
                                      n:=mxc+1;
                                      for l:=mxc downto 1 do
                                        if Round(PrSatz.Messwert[j].Wert)<Grenzen[l]
                                          then n:=l;
                                      if Round(PrSatz.Messwert[j].Wert)=0
                                        then n:=1;
                                      if n>0
                                        then
                                          begin
                                            Anz[ja,k,n]:=Anz[ja,k,n]+1;
                                            MerkSatz.a3:=ja;
                                            MerkSatz.b100:=k;
                                            MerkSatz.c11:=n;
                                            MerkSatz.PiDat:=ProbenSatz.PIDat;
                                            MerkSatz.PiLfd:=ProbenSatz.PILfd;
                                            MerkSatz.Produkt:=ProbenSatz.Charge1;
                                            MerkSatz.Messwert:=PrSatz.Messwert[j].Wert;
                                            kk:=ProbenSatz.PruefAuftrag[i].FuerKunde;
                                            KuNr:=ProbenSatz.KundenNummer0;
                                            if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                                            if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                                            MerkSatz.KundeNr:=KuNr;
                                            MerkSatz.Herkunft:=ProbenSatz.HerkunftslandKz;
                                            if (Length(Strip(MerkSatz.Herkunft))=0) or (Strip(MerkSatz.Herkunft) = '_')   //MD 28.01.2011
                                              then MerkSatz.Herkunft:=KuSatz.LandKz;
                                            MerkSatz.Analysenart:=ProbenSatz.PruefAuftrag[i].Art;
                                            if MitNullwerte or (n>1)
                                             then  // Nullwerte evtl. ausblenden
                                              if MitPi then mms.Write(MerkSatz,Sizeof(MerkSatz));
                                          end;
                                    end;
                              end;
                      z:=z+1;
                    end;
            end;
        end;
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('629:Das Archiv wird durchsucht...'));
      //VonJahr:=Vali(Copy(DatumStri(VonPi),7,4));
      //BisJahr:=Vali(Copy(DatumStri(BisPi),7,4));
      //VonJahr:=2003; BisJahr:=Vali(Rights(Datum,4));
      VonMj:=GetMjAusDat(DatumVali(Datum));
      BisMj:=VonMj;
      for i:=1 to 3 do
        if (VonBis[i].von>0) and (GetMjAusDat(VonBis[i].von)<VonMj)
          then VonMj:=GetMjAusDat(VonBis[i].von);
      for i:=1 to 3 do
        if (VonBis[i].bis>0) and (GetMjAusDat(VonBis[i].bis)<VonMj)
          then VonMj:=GetMjAusDat(VonBis[i].bis);
      if VonMj<GetMJ(1,2011) then VonMj:=GetMj(1,2011);
      if BisMj>GetMJ(1,2050) then BisMj:=GetMj(1,2050);

      {VonJahr:=Vali(Rights(Datum,4)); BisJahr:=VonJahr;
      for i:=1 to 3 do
        if (VonBis[i].von>0) and (Vali(Rights(DatumStri(VonBis[i].von),4))<VonJahr)
          then VonJahr:=Vali(Rights(DatumStri(VonBis[i].von),4));
      for i:=1 to 3 do
        if (VonBis[i].bis>0) and (Vali(Rights(DatumStri(VonBis[i].bis),4))<VonJahr)
          then VonJahr:=Vali(Rights(DatumStri(VonBis[i].bis),4));
      if VonJahr<2000 then VonJahr:=2000;
      if BisJahr>2050 then BisJahr:=2050;}

      z:=0; ze:=0;
      Clear(Anz,Sizeof(Anz));
      mms:=TMemorystream.Create;
      Drucker.Reset(0);
      //Drucker.StartPage(2,0,0);
      Drucker.Titel:=gx('630:LaDIS-Auswertung');

      Info.SetMax(BisMj-VonMj+3,gx('633:Die Liste wird vorbereitet...'));
      for mj:=VonMj to BisMj do
       if ArchivExists(mj)
       then
        begin
          OpenArchiv(mj);
          Info.Up;
          ArProbPiVz.FirstStr(st,sn,found);
          while found do
            begin
              LoadArProbe(sn,ProbenSatz);
              AuswerteProbe(mj,ProbenSatz);
              ArProbPiVz.NextStr(st,sn,found);
            end;
        end;
      Info.Up;
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          LoadProbe(sn,ProbenSatz);
          AuswerteProbe(0,ProbenSatz);

          ProbPiVz.NextStr(st,sn,found);
        end;
      Info.Up;
      Info.Free;

      with Drucker do
        begin
          for j:=1 to Analyseartenteile.Count do
            begin
              if (PrintNr>66) or (PrintNr=0)
                then Newkopf;
              RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
              st:=Analyseartenteile[j-1];
              shk1:=st;
              while pos(';',shk1)>0 do Delete(shk1,Pos(';',shk1),1);
              PrintXY(1,-1,st);
              if (Druckart and 2)>0
                then begin WriteExcel(st+';;;;;;;;'); end;
              for i:=1 to mxc+1 do
                begin
                  if i=1 then von:=0 else von:=Grenzen[i-1];
                  if i=mxc+1
                    then shk2:=Rdms(von)+gx('634: und höher')
                    else
                      begin
                        bis:=Grenzen[i]-0.01;
                        shk2:=Rdms(von)+' - '+Rdms(bis);
                      end;
                  PrintXY(30,-1,shk2);
                  if VonBis[1].bis>0 then PrintXYR(60,-1,Stri(Anz[1,j,i]));
                  if VonBis[2].bis>0 then PrintXYR(70,-1,Stri(Anz[2,j,i]));
                  if VonBis[3].bis>0 then PrintXYR(80,-1,Stri(Anz[3,j,i]));
                  PrintNewline;
                  if (Druckart and 2)>0
                    then
                      begin
                        st:=shk1+';'+shk2+';';
                        if VonBis[1].bis>0 then st:=st+Stri(Anz[1,j,i]);
                        st:=st+';';
                        if VonBis[2].bis>0 then st:=st+Stri(Anz[2,j,i]);
                        st:=st+';';
                        if VonBis[3].bis>0 then st:=st+Stri(Anz[3,j,i]);
                        st:=st+';;;;';
                        WriteExcel(st);
                      end;
                  if MitPi
                    then Unterposten(j,i,shk1,shk2);
                end;
              {von:=Grenzen[mxc];
              shk2:=Rdms(von)+' und höher';
              PrintXY(30,-1,shk2);
              i:=mxc+1;
              if VonBis[1].bis>0 then PrintXYR(60,-1,Stri(Anz[1,j,i]));
              if VonBis[2].bis>0 then PrintXYR(70,-1,Stri(Anz[2,j,i]));
              if VonBis[3].bis>0 then PrintXYR(80,-1,Stri(Anz[3,j,i]));
              PrintNewline;
              if (Druckart and 2)>0
                then
                  begin
                    st:=shk1+';'+shk2+';';
                    if VonBis[1].bis>0 then st:=st+Stri(Anz[1,j,i]);
                    st:=st+';';
                    if VonBis[2].bis>0 then st:=st+Stri(Anz[2,j,i]);
                    st:=st+';';
                    if VonBis[3].bis>0 then st:=st+Stri(Anz[3,j,i]);
                    st:=st+';;;;';
                    WriteExcel(st);
                  end;
              if MitPi
                then Unterposten(j,i,shk1,shk2);}
            end;
          RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
          //if z>0
          //  then PrintLine(Stri(z)+' Proben analysiert.');
          if PrintNr>1 then PrintNewpage;
        end;
     { WinClr('Analyse der Proben ');
      WinSet('Ergebnisse der Auswertungen ');
      for i:=1 to mxc do
        begin
          if i=1 then von:=0 else von:=Grenzen[i-1];
          bis:=Grenzen[i]-0.01;
          st:='Anzahl Werte im Bereich '+Rdms(von)+' - '+Rdms(bis)+' : '+Stri(Anz[i]);
          WinSet(st);
        end;
      von:=Grenzen[mxc];
      st:='Anzahl Werte im Bereich '+Rdms(von)+' und höher : '+Stri(Anz[mxc+1]);
      WinSet(st);
      j:=0;
      for i:=1 to mxc+1 do j:=j+Anz[i];
      WinSet('Anzahl Proben insgesamt : '+Stri(j));
      WinShowIcon(0,1,i);}
    end;
begin

  Clear(VonBis,Sizeof(VonBis));
  VonBis[1].von:=DatumVali(FormDatum(Von331.Text));
  VonBis[1].bis:=DatumVali(FormDatum(Bis331.Text));
  VonBis[2].von:=DatumVali(FormDatum(Von332.Text));
  VonBis[2].bis:=DatumVali(FormDatum(Bis332.Text));
  VonBis[3].von:=DatumVali(FormDatum(Von333.Text));
  VonBis[3].bis:=DatumVali(FormDatum(Bis333.Text));

  SofortDruck:=CheckDrucker.Checked=false;
  MitPi:=MitPiBox.Checked;
  MitNullwerte:=MitNullwerteBox.Checked;
  xfn:=Strip(ExcelName2.Text);

  NurKuNrMx:=0;
  for i:=0 to KuNr3.Lines.Count-1 do
    begin
      j:=ValNr(KuNr3.Lines[i]);
      if j>0 then begin NurKuNrMx:=NurKuNrMx+1; NurKuNr[NurKuNrMx]:=j; end;
    end;
  st:=Strip(HerKunftsland3.Text);
  i:=Pos(' ',st);
  if i>0 then Delete(st,i,255);
  NurHerkunft:=Ups(st);
  DruckArt:=1;
  if Length(xfn)>0 then DruckArt:=DruckArt or 2;  // mit Excel
  Analyseartenliste:=TStringlist.Create;
  Analyseartenteile:=TStringlist.Create;
  for i:=0 to Analysearten3.Lines.Count-1 do
    begin
      j:=ValNr(Analysearten3.Lines[i]);
      GetAnalyseart(j,AnSatz);
      if AnSatz.Nummer>0 then Analyseartenliste.Add(Stri(AnSatz.Nummer));
      for j:=1 to AnSatz.AnzahlWerte do
        begin
          st:=Strip(AnSatz.Teil[j].BezeichnungD);
          if Analyseartenteile.IndexOf(st)<0
            then Analyseartenteile.Add(st);
        end;

    end;
  Stl:=TStringlist.Create;
  st:=NoBlank(GrenzwertListe3.Text);
  while Length(st)>0 do
    begin
      i:=Pos(',',st);
      if i=0 then i:=Length(st)+1;
      Stl.Add(Rdm(Valr(Copy(st,1,i-1))));
      Delete(st,1,i);
    end;

  // Prg.Free; nicht freigeben wegen endlos
  {winclr('stl');
  winset('stl.count='+stri(stl.count));
  for i:=0 to stl.count-1 do winset(stl[i]);
  winshowicon(0,1,i);}

  Stl.Sort;
  while (Stl.Count>0) and (Valr(Stl[0])=0) do Stl.Delete(0);
  mxc:=Stl.Count;
  if mxc>10 then mxc:=10;
  Clear(Grenzen,Sizeof(Grenzen));
  for i:=1 to mxc do Grenzen[i]:=Valr(Stl[i-1]);
  Stl.Free;

  if mxc>0
    then
      begin
        HerkunftStl:=TStringlist.Create;
        //HerkunftStl.LoadFromFile(NormDirvz+'HERKUNFT.TXT');  //##
        calls.GetZusatzStl(izuHerkunftsland,HerkunftStl, True);
        for i:=0 to HerkunftStl.Count-1 do
          begin
            j:=Pos('=',HerkunftStl[i]);
            if j>0 then HerkunftStl[i]:=Copy(HerkunftStl[i],j+1,255);
          end;

        Drucker:=TDru.Create(Main.CurrentConString);;
        Drucker.Reset(0);
        Drucker.Titel:=gx('635:Auswertung');
        if (DruckArt and 2)>0
          then
            begin
              if xfn='' then xfn:='AUSWERT.TXT'; //##
              fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
              fsExcel.Size:=0;
              st:=gx('636:Analyse;Grenzwert;');
              if VonBis[1].bis>0
                then st:=st+DatumStri(VonBis[1].Von)+'-'+DatumStri(VonBis[1].Bis)+';'
                else st:=st+';';
              if VonBis[2].bis>0
                then st:=st+DatumStri(VonBis[2].Von)+'-'+DatumStri(VonBis[2].Bis)+';'
                else st:=st+';';
              if VonBis[3].bis>0
                then st:=st+DatumStri(VonBis[3].Von)+'-'+DatumStri(VonBis[3].Bis)+';'
                else st:=st+';';
              st:=st+gx('637:Laborcode;PI-Nr(1);Messwert;Herkunft;Bezeichung;KuNr;Kunde;')+
                     gx('638:Laborcode;PI-Nr(2);Messwert;Herkunft;Bezeichung;KuNr;Kunde;')+
                     gx('639:Laborcode;PI-Nr(3);Messwert;Herkunft;Bezeichung;KuNr;Kunde;');
              //st:=st+'Bez(1);Bez(2);Bez(3);'   tel.19.05.08 Linkogel vielleicht
              WriteExcel(st);
            end;
        Auswertung;
        HerkunftStl.Free;
        if (DruckArt and 2)>0
          then fsExcel.Free;
        if Drucker.PrintPageNr>0
          then begin if SofortDruck then Drucker.Print else Drucker.Preview; end
          else begin Drucker.NoPrint; ZurInfo(gx('640:Keine Meßwerte gefunden.')); end;
        Drucker.Free;
      end;
end;
//MD 27.01.2012 Beginn
procedure TAuswertFrage.ExcelPiWerteStatistik2;  // init(6)
var i,j,NurKuNrMx,ze,FixNr : integer;
    NurKuNr : array [1..20] of integer;
    DruckArt : integer;
    MitNullwerte : boolean;
    xfn,st,NurHerkunft : astring;
    SWerte : array [0..1000] of real;
    von,bis : TTag;
    fsExcel : TFileStream;
    Schwermetalle : TStringlist;
    HerkunftStl : TStringlist;
    Analyseartenliste : TStringlist;
    AnSatz : AnalyseType;
    ParaFix: ParafixType;

    procedure WriteExcel(st:astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;
    var i,j,k,l,n,sn,z,zz,ArchivJahr,VonJahr,BisJahr,mk,kk,KuNr,md,ja,mx,vonmj,bismj,mj : integer;
        MerkPos,MerkPos2 : int64;
        Archiv: Boolean;
        {MerkSatz : record
                       a3,b100,c11 : byte;
                       PiDat:TTag;
                       PiLfd:word;
                       Messwert:real;
                       Herkunft:char3;
                       KundeNr:integer;
                       Produkt:char40;
                       Analysenart:integer;
                   end;}
        st,sh,fn : astring;
        found,b,bk : boolean;
        fs : TFileStream;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        hAnSatz : AnalyseType;
        Info : TInfoTextanzeige;
        procedure EineExcelZeile;
        var i,k : integer;
            st : astring;
            sh,hs : astring;
            sh1,sh2 : astring;
        begin
          {st:='';
          for i:=0 to HerkunftStl.Count-1 do
            if ValNr(HerkunftStl[i])=ProbenSatz.Herkunftsland
              then begin st:=HerkunftStl[i]; break; end;
          i:=Pos('=',st); if i>0 then Delete(st,1,i);
          i:=Pos('|',st); if i>0 then Delete(st,i,255);
          hs:=Strip(st);}
          hs:=Strip(Probensatz.HerkunftslandKz);
          if (Length(hs)=0) or (hs='_') then hs:=Strip(KuSatz.LandKz);   //MD 28.07.2011
          st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          sh:=DatumStri(ProbenSatz.PiDat);
          st:=st+Copy(sh,7,4)+';'+Copy(sh,4,2)+';'+Copy(sh,1,2)+';';
          sh1:=Strip(ProbenSatz.Charge1);
          sh2:=Strip(ProbenSatz.Charge2);
          if Length(sh2)>0 then sh1:=sh1+' '+sh2;
          sh2:=Strip(ProbenSatz.Produkt);
          while Pos(';',sh1)>0 do sh1[Pos(';',sh1)]:=',';
          while Pos(';',sh2)>0 do sh2[Pos(';',sh2)]:=',';
          st:=st+
              hs+';'+
              Strip(KuSatz.LandKz)+';'+
              Strip(KuSatz.KKuerzel)+';'+
              sh2+';'+
              sh1+';'+
              Stri(hAnSatz.Nummer)+' '+Strip(hAnSatz.Oberbegriff)+';';
          for k:=0 to Schwermetalle.Count-1 do
            begin
              if SWerte[k]=-1
                then st:=st+';'
                else
                  begin
                    sh:=Rdms(SWerte[k]);
                    i:=Pos('.',sh); if i>0 then sh:=Copy(sh,1,i-1)+','+Copy(sh,i+1,255);
                    st:=st+sh+';';
                  end;
            end;
          st:=st+#13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;
    begin
      if CheckZugriffT(121)=false then exit;
      // diese Funktion muss umgeschrieben werden auf die allgemeine Fixliste und monatliche Speicherung

      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('641:Das Archiv wird durchsucht...'));
{      VonJahr:=Vali(Rights(Datum,4)); BisJahr:=VonJahr;
      if (von>0) and (Vali(Rights(DatumStri(von),4))<VonJahr)
        then VonJahr:=Vali(Rights(DatumStri(von),4));
      if (bis>0) and (Vali(Rights(DatumStri(bis),4))<VonJahr)
        then VonJahr:=Vali(Rights(DatumStri(bis),4));
      if VonJahr<2000 then VonJahr:=2000;
      if BisJahr>2050 then BisJahr:=2050;
}
      VonMj:=GetMjAusDat(DatumVali(DatumStri(von)));
      BisMj:=GetMjAusDat(DatumVali(DatumStri(bis)));
      if VonMj<GetMJ(1,2011) then VonMj:=GetMj(1,2011);
      if BisMj>GetMJ(1,2050) then BisMj:=GetMj(1,2050);

      FixNr:=Vali(Inputbox('FixListenabfrage',gx('5549: Bitte Nummer der FixListennummer eingeben'),'5'));
      OpenParaFix(FixNr,fs);
      Schwermetalle:=TStringlist.Create;
      for i := 1 to 99 do
        begin
          LoadParaFix(i,ParaFix,fs);
          if ParaFix.Nummer>0
            then Schwermetalle.Add(Rights('00000000'+Stri(ParaFix.Nummer),8)+Strip(ParaFix.TextD));
        end;
      Schwermetalle.Sort;
      st:=gx('642:PI-Nr;Jahr;Monat;Tag;Herkunft;Land;Kunde;Produkt;Probendaten;Laborcode;');
      for k:=0 to Schwermetalle.Count-1 do
        begin
          sh:=Copy(Schwermetalle[k],9,30);
          while Pos(';',sh)>0 do sh[Pos(';',sh)]:=',';
          st:=st+sh+';';
        end;
      WriteExcel(st);

      z:=0; ze:=0;
      Info.SetMax(bismj - vonmj + 2,gx('645:Die Liste wird vorbereitet...'));
      zz:=0;
      st:='';
      Archiv:= False;

      for mj:=0 to BisMj do
       begin
         if mj=0 then
            begin
              ProbPiVz.FirstStr(st,sn,found);
              archiv :=false;
              Info.Up;
            end
         else
           if mj>=VonMj
             then
               if ArchivExists(mj)
                 then
                   begin
                     Info.Up;
                     OpenArchiv(mj);
                     ArProbPiVz.FirstStr(st,sn,found);
                     archiv:= true;
                   end
                 else found:= False;

          while found do
              begin
               if Archiv
                  then
                    LoadArProbe(sn,ProbenSatz)
                  else
                    LoadProbe(sn,ProbenSatz);
                if (ProbenSatz.PiDat>=von) and (ProbenSatz.PiDat<=bis)
                 then
                  begin
                   for kk:=0 to 2 do
                     begin
                       KuNr:=ProbenSatz.KundenNummer0;
                       if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                       if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                       if KuNr>0
                         then
                           begin
                             GetKunde(KuNr,KuSatz);
                             sh:=Strip(ProbenSatz.HerkunftslandKz);
                             if (Length(sh)=0) or (sh='_') then sh:=Strip(KuSatz.LandKz);   //MD 28.07.2011
                             bk:=false;
                             if NurKuNrMx=0 then bk:=true;
                             for i:=1 to NurKuNrMx do
                               if KuNr=NurKuNr[i] then bk:=true;
                             if bk
                               then
                                 if (Length(NurHerkunft)=0) or (NurHerkunft=Ups(sh))
                                  then
                                   begin
                                     for i:=1 to MaxPruefAuftrag do
                                       if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                         then
                                           if Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0
                                             then
                                               begin
                                                 if archiv
                                                   then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                                   else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                                                 if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                                   then
                                                     begin
                                                      GetAnalyseart(PrSatz.Analyseart,hAnsatz);
                                                      for j:=0 to 1000 do SWerte[j]:=-1; // nicht untersucht!
                                                      n:=0;
                                                      b:=false;
                                                      for j:=1 to hAnsatz.AnzahlWerte do
                                                      if (PrSatz.Messwert[j].Eingetragen>0) and
                                                         (PrSatz.Messwert[j].FixListItem>0) and
                                                         (hAnsatz.Teil[j].FixListeNr=FixNr)
                                                      then
                                                      begin
                                                       k:=-1;
                                                       for l:=0 to Schwermetalle.Count-1 do
                                                         if PrSatz.Messwert[j].FixListItem=ValNr(Copy(Schwermetalle[l],1,8))
                                                           then begin k:=l; break; end;  // gefunden
                                                       if (k>=0)
                                                        then
                                                          begin
                                                            SWerte[k]:=PrSatz.Messwert[j].Wert;
                                                            if n=0 then if SWerte[k]>0 then n:=1;
                                                            b:=true;
                                                          end;
                                                      end;
                                                      if b
                                                        then
                                                          if MitNullwerte or (n>0)
                                                            then  // Nullwerte evtl. ausblenden
                                                                begin
                                                                  //MerkSatz.c11:=n;
                                                                  //MerkSatz.PiDat:=ProbenSatz.PIDat;
                                                                  //MerkSatz.PiLfd:=ProbenSatz.PILfd;
                                                                  //KuNr:=ProbenSatz.KundenNummer0;
                                                                  //if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                                                                  //if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                                                                  //MerkSatz.KundeNr:=KuNr;
                                                                  //MerkSatz.Herkunft:=ProbenSatz.HerkunftslandKz;
                                                                  //if Length(Strip(MerkSatz.Herkunft))=0
                                                                  //  then MerkSatz.Herkunft:=KuSatz.LandKz;
                                                                  //MerkSatz.Analysenart:=ProbenSatz.PruefAuftrag[i].Art;
                                                                  EineExcelZeile;
                                                                end;
                                                     end;
                                               end;

                                   end;
                           end;
                     end;
                  end;
                  if Archiv
                    then
                      ArProbPiVz.NextStr(st,sn,found)
                    else
                      ProbPiVz.NextStr(st,sn,found);

              end;
       end;
       info.Free;
       schwermetalle.Free;
    end;
begin
  if CheckZugriffT(121)=false then exit;
  xfn:=Strip(ExcelName2.Text);
  Druckart:=0;
  if Length(xfn)>0 then DruckArt:=DruckArt or 2;  // mit Excel
  if (DruckArt and 2)=0
    then begin ZurInfo(gx('646:Diese Auswertung kann nur als Excel-Liste abgerufen werden.')); exit; end;

  von:=DatumVali(FormDatum(Von331.Text));
  bis:=DatumVali(FormDatum(Bis331.Text));

  MitNullwerte:=MitNullwerteBox.Checked;
  NurKuNrMx:=0;
  for i:=0 to KuNr3.Lines.Count-1 do
    begin
      j:=ValNr(KuNr3.Lines[i]);
      if j>0 then begin NurKuNrMx:=NurKuNrMx+1; NurKuNr[NurKuNrMx]:=j; end;
    end;
  st:=Strip(HerKunftsland3.Text);
  i:=Pos(' ',st);
  if i>0 then Delete(st,i,255);
  NurHerkunft:=Ups(st);
  Analyseartenliste:=TStringlist.Create;
  for i:=0 to Analysearten3.Lines.Count-1 do
    begin
      j:=ValNr(Analysearten3.Lines[i]);
      GetAnalyseart(j,AnSatz);
      if AnSatz.Nummer>0
        then Analyseartenliste.Add(Stri(AnSatz.Nummer));
    end;
  if Analyseartenliste.Count=0
    then  // alle Schwermetalle raussuchen
      begin
        for i:=1 to fFilesize(fAnalyseart)-1 do
          begin
            LoadAnalyseart(i,AnSatz);
            if (AnSatz.Nummer>0) and (AnSatz.WerteDarstellung=13) and (AnSatz.WerteDatei=1)
              then Analyseartenliste.Add(Stri(AnSatz.Nummer));
          end;
      end;
  ze:=0;
  HerkunftStl:=TStringlist.Create;
  HerkunftStl.LoadFromFile(NormDirvz+'HERKUNFT.TXT');  //##
  if xfn='' then xfn:='AUSWERT.TXT';  //##
  fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
  fsExcel.Size:=0;
  Auswertung;
  HerkunftStl.Free;
  fsExcel.Free;
  ZurInfo(sx2(gx('647:Fertig. Die Datei %1 enthält %2 Zeilen.'),xfn,Stri(ze)));
end;
//MD 27.01.2012 Ende

procedure TAuswertFrage.VeterinaerMeldung;{##}  // init(8)
const EULand : array [1..27] of char2 = ('HU','CZ','ES','SK','SI','SE','CY','RO','BG','DK','DE','EE',
                    'FI','FR','IE','IT','LV','NL','AT','PL','PT','BE','GR','LT','LU','MT', 'HR');
var VonDat,BisDat : TTag;                 {##}
    //xfn,st : string;
    Land,Land2 : astring;
    fsExcel : TFileStream;
    Drucker : TDru;
    procedure WriteExcel(st:astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;
    var sn,zz,Ku : integer;
        s2 : astring;
        found : boolean;
        mj,VonMon,BisMon : TMonatJahr;
        //fs : TFileStream;
        Laenderliste : TStringlist;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        hAnSatz : AnalyseType;
        Info : TInfoTextanzeige;
        procedure Newkopf;
        begin
          with Drucker do
            begin
              if PrintNr>0 then PrintNewpage;
              Startpage(2,0,0);
              PrintStand('');
              SetSchrift(40,0,0,'Arial');
              PrintXY(1,3,gx('648:Meldung des Probeneingangs aus Drittländern'));
              PrintXY(1,4,gx('649:(Nicht-EU-Länder) an den'));
              PrintXY(1,5,gx('650:Lebensmittelüberwachungs-, Tierschutz- und Veterinärdienst des Landes Bremen'));
              PrintNewline;
              PrintNewline;
              PrintWord(gx('651:Zeitraum : '));
              SetStyle(1,0,0);
              PrintLine(DatumStri(VonDat)+' - '+DatumStri(BisDat));
              SetStyle(-1,0,0);
              PrintNr:=9;
              SetSchrift(30,0,0,'Arial');
              PrintXY(1,-1,gx('652:PI-Nr.'));
              PrintXY(10,-1,gx('653:Produkt'));
              PrintXY(20,-1,gx('5726:Versenderland'));
              PrintXY(31,-1,gx('655:Kunde'));
              PrintXY(70,-1,gx('656:Anzahl/Menge'));
              RahmenXY(1,PrintNr,80,PrintNr,4,0,0);
              PrintNewline;
              PrintNewline;
            end;
        end;
        procedure ZeileDrucken;
        var st : astring;
        begin
          with Drucker do
            begin
              if (PrintNr=0) or (PrintNr>68) then Newkopf;
              PrintXY(1,-1,cxPI+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd));
              st:=Strip(ProbenSatz.Produkt);
              while GetArialTextLen(30,0,0,0,st)>0.8 do Delete(st,Length(st),1);
              PrintXY(10,-1,st);
              st:=Strip(Land);
              if Pos('=',st)>0 then Delete(st,1,Pos('=',st));
              while GetArialTextLen(30,0,0,0,st)>0.84 do Delete(st,Length(st),1);
              PrintXY(20,-1,st);
              st:=Strip(KuSatz.Firma)+' '+Strip(KuSatz.Zusatz1);
              while GetArialTextLen(30,0,0,0,st)>3.0 do Delete(st,Length(st),1);
              PrintXY(31,-1,st);
              st:=Strip(ProbenSatz.Anzahl);
              while GetArialTextLen(30,0,0,0,st)>0.9 do Delete(st,Length(st),1);
              PrintXY(70,-1,st);
              PrintNewline;
            end;
        end;
        procedure EineExcelZeile;
        var st : astring;
        begin
          //st:='PI-Nr;KuNr;Produkt;Probenbez1;Bez2;AnalyseNr;AnalyseBez;PB-Nr;PB-Datum;PA-Nr;';
          st:=cxPI+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          st:=st+Stri(Ku)+';';
          st:=st+Strip(ProbenSatz.Produkt)+';'+
                 Strip(ProbenSatz.Charge1)+';'+
                 Strip(ProbenSatz.Charge2)+';';
          st:=st+Stri(PrSatz.Analyseart)+';';
          st:=st+Strip(hAnSatz.Oberbegriff)+';';
          st:=st+cxPB+GetPiKey(PrSatz.PbDat,PrSatz.PbLfd);
          if PrSatz.PbKorrNr>0 then st:=st+Chr($40+PrSatz.PbKorrNr);
          st:=st+';';
          st:=st+DatumStri(PrSatz.PbDat)+';';
          st:=st+Stri(PrSatz.PaNr)+';';
          st:=st+#13#10;
          fsExcel.Write(st[1],Length(st));
        end;
        procedure Einzelauswertung;
        var i,j : integer;
            b : boolean;
            s1,sh : astring;
        begin
                 Ku:=ProbenSatz.KundenNummer0;
                 GetKunde(Ku,KuSatz);
                 Land:=Strip(ProbenSatz.VersenderLandKz);                       //MD 08.04.2014
                 if (Length(Strip(Land))=0)                                     //MD 08.04.2014
                   then
                     begin
                       if Length(Strip(KuSatz.LandKz))>0
                         then Land:=Strip(KuSatz.LandKz);
                       if Length(Land)=0
                         then
                           begin
//                             Land:=Strip(KuSatz.Land);
                             // Land:= LandausLandKz(Kusatz.LandKz)             //MD 03.12.2013
                             s1:=Ups(Land);
                             for i:=0 to Laenderliste.Count-1 do
                               begin
                                 sh:=Laenderliste[i];
                                 j:=Pos('|',sh);
                                 if j>1
                                   then
                                     if s1=Ups(Strip(Copy(sh,1,j-1)))
                                       then begin Land:=Strip(Copy(sh,j+1,5)); break; end;
                               end;
                           end;
                       if Land='D' then Land:=gx('658:DE');
                       if Length(Land)=0 then Land:=gx('659:DE');
                     end
                   else
                     begin
                       if (Copy(Land,3,1)=' ') or (Copy(Land,3,1)='=')
                         then Land:=Copy(Land,1,2);  // nur das Kürzel
                     end;
                 Land2:=Ups(Copy(Land,1,3));
                 if Length(Land)=2
                   then
                     begin
                       for i:=0 to Laenderliste.Count-1 do
                         begin
                           sh:=Laenderliste[i];
                           j:=Pos('|',sh);
                           if j>1
                             then
                               if Land2=Strip(Copy(sh,j+1,5))
                                 then begin Land:=Strip(Copy(sh,1,j-1)); break; end;
                         end;
                     end;
                 b:=false;
                 for i:=1 to Length(EuLand) do
                   if Land2=EuLand[i] then b:=true;     // nicht drucken
                 if b=false
                   then Zeiledrucken;
        end;
    begin
      VonMon:=GetMjAusDat(VonDat);
      BisMon:=GetMjAusDat(BisDat);
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(BisMon-VonMon+1,gx('657:Die Liste wird vorbereitet...'));
      Laenderliste:=TStringlist.Create;
      GetZusatzStl(izuHerkunftsland,Laenderliste, True);
      //if FileExists(NormDirvz+'LAND.TXT')         //##
      //  then Laenderliste.LoadFromFile(NormDirvz+'LAND.TXT');  //##
      zz:=0;
      for mj:=VonMon to BisMon do
        begin
          Info.Up;
          if ArchivExists(mj)
           then
            begin
              OpenArchiv(mj);
              ArProbPiVz.FirstStr(s2,sn,found);
              while found do
                begin
                  zz:=zz+1;
                  if (zz and $1f)=$1f then Info.Up;
                  LoadArProbe(sn,ProbenSatz);
                  if (ProbenSatz.PiDat>=VonDat) and (ProbenSatz.PiDat<=BisDat)
                    then EinzelAuswertung;
                  ArProbPiVz.NextStr(s2,sn,found);
                end;
            end;
        end;
      Info.SetMax(ProbPiVz.Anzahl div 32,gx('657:Die Liste wird vorbereitet...'));
      ProbPiVz.FirstStr(s2,sn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(sn,ProbenSatz);
          if (ProbenSatz.PiDat>=VonDat) and (ProbenSatz.PiDat<=BisDat)
            then EinzelAuswertung;
          ProbPiVz.NextStr(s2,sn,found);
        end;
      LaenderListe.Free;
      Info.Free;
    end;
begin
  VonDat:=DatumVali(FormDatum(KuVonDat.Text));
  BisDat:=DatumVali(FormDatum(KuBisDat.Text));
  {xfn:=Strip(KuExcel.Text);
  if xfn='' then xfn:='AUSWERT.TXT';
  if Ups(Rights(xfn,4))<>'.TXT' then xfn:=xfn+'.txt';
  xfn:=ExpandFileName(xfn);
  st:=ExtractFilePath(xfn);
  if Rights(st,1)='\' then Delete(st,Length(st),1);
  try
    ForceDirectories(st);
    except
    ZurInfo('Das Dateiverzeichnis '+st+' kann nicht angelegt werden.');
    exit;
  end;
  try
    fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
    except
    ZurInfo('Die Datei '+xfn+' kann nicht angelegt und beschrieben werden.');
    exit;
  end;
  fsExcel.Size:=0;
  st:='PI-Nr;KuNr;Produkt;Probenbez;Bez2;Bez3;Bez4;AnalyseNr;AnalyseBez;PB-Nr;PB-Datum;PA-Nr;';
  WriteExcel(st);}
  Drucker:=TDru.Create(Main.CurrentConString);
  Drucker.Reset(0);
  Auswertung;
  //fsExcel.Free;
  //ZurInfo('Es wurden '+Stri(ze)+' Einträge in der Datei '+xfn+' vermerkt.');
  if Drucker.PrintPageNr=0
    then begin Drucker.NoPrint; ZurInfo(gx('660:Es sind keine Proben aus Nicht-EU-Ländern im Zeitraum vorhanden.')); end
    else
     with Drucker do
      begin
        PrintNewline;
        SetSchrift(40,0,0,'Arial');
        PrintLine(gx('661:Ca. 6 Monate nach Eingang werden die o.g. Proben ordnungsgemäß entsorgt. Die entsprechenden'));
        PrintLine(gx('662:Nachweise gehen Ihnen nach der Entsorgung in Kopie zu.'));
        PrintNewPage;
        Preview;
      end;
  Drucker.Free;
end;

//MD 05.10.2011 Beginn
procedure TAuswertFrage.ExcelGVOWerteStatistik(DirektFlag:boolean);  // init(5=false 7=true)
var i,j,NurKuNrMx : integer;
    NurKuNr : array [1..20] of integer;
    DruckArt : integer;
    {SofortDruck,}MitPi,MitNullwerte : boolean;
    xfn,st,NurHerkunft : astring;
    mxc : integer;
    Grenzen : array [1..10] of real;
    VonBis : array [1..3] of record von,bis : TTag; end;
    fsExcel : TFileStream;
//    Stl : TStringlist;
//    HerkunftStl : TStringlist;
    Analyseartenliste : TStringlist;
    Analyseartenteile : TStringlist;
    AnSatz : AnalyseType;
    procedure WriteExcel(st:astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;
    var i,j,n,sn,z,ze: integer;
        VonMj,BisMj,mj : TMonatJahr;
        Anz : array [1..3,0..100,1..11] of integer;
        MerkSatz : record
                       a3,b100,c11 : byte;
                       PiDat:TTag;
                       PiLfd:word;
                       Messwert:real;
                       Herkunft:char3;
                       KundeNr:integer;
                       Produkt:char75;
                       Analysenart:integer;
                   end;
        st,sh{,fn},shk1,shk2 : astring;
        von,bis : real;
        found : boolean;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        AnSatz : AnalyseType;
        mms : TMemorystream;
        Info : TInfoTextanzeige;

        procedure EineExcelZeile;
        var {i : integer;}
            st,sh,hs : astring;
            sh1,sh2 : astring;
        begin
          hs:=Strip(Probensatz.HerkunftslandKz);
          if (Length(hs)=0)  or (hs='_')then hs:=Strip(KuSatz.LandKz);      //MD 28.07.2011
          st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          sh:=DatumStri(ProbenSatz.PiDat);
          //st:=st+Copy(sh,7,4)+';'+Copy(sh,4,2)+';'+Copy(sh,1,2)+';';
          //sh:=Rdms(Wert);
          //i:=Pos('.',sh); if i>0 then sh:=Copy(sh,1,i-1)+','+Copy(sh,i+1,255);
          sh1:=Strip(ProbenSatz.Charge1);
          sh2:=Strip(ProbenSatz.Charge2);
          while Pos(';',sh1)>0 do sh1[Pos(';',sh1)]:=',';
          while Pos(';',sh2)>0 do sh2[Pos(';',sh2)]:=',';
          st:=st+                          // PI- Nummer
              sh1+';'+                     // Probenbezeichnung1
              sh2+';'+                     // Probenbezeichnung2
              Strip(KuSatz.KKuerzel)+';'+  // Kunde
              //Strip(KuSatz.LandKz)+';'+
              hs+';'+                      // Herkunftsland
              ';'+                         // Sorte
              ';'+                         // Projekt j/n
              ';'+                         // Labor
              DatumStri(Probensatz.ProbenEingang)+';'+                      // Eingangsdatum
              stri(AnSatz.Nummer)+';'+     // Analysennummer
              #13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
        end;

        procedure Unterposten(b100,c11:integer; shk1,shk2:astring);
        var k,mx : integer;
            st,sh0,sh1,sh2,sh3,sh4,sh5 : astring;
            Stl1,Stl2,Stl3 : TStringlist;
//            Drucker : TDru;

            procedure GetShAusSt(st:astring);
            var ku : integer;
            begin
              sh1:=cxPI+Copy(st,1,10);           // PI
              ku:=Vali(Copy(st,11,8));          // KuNr
              GetKunde(ku,Kusatz);
              sh0:=Copy(st,19,8);               // AnalyseNr
              sh2:=Stri(ku)+';'+Strip(KuSatz.Firma);  // Kunde
              sh3:=Strip(Copy(st,27,3));        // Herkunft
              sh4:=Strip(Copy(st,30,10));       // Messwert
              sh5:=Strip(Copy(st,40,40));       // Produkt
              while Pos(';',sh5)>0 do sh5[Pos(';',sh5)]:=',';
            end;
        begin
//          with Drucker do
                      begin
                        Stl1:=TStringlist.Create;
                        Stl2:=TStringlist.Create;
                        Stl3:=TStringlist.Create;
                        mms.Position:=0;
                        while mms.Position<mms.Size do
                          begin
                            mms.Read(MerkSatz,Sizeof(MerkSatz));
                            if (MerkSatz.b100=b100) and (MerkSatz.c11=c11)
                             then
                               begin
                                 st:=GetPiKey(MerkSatz.PiDat,MerkSatz.PiLfd)+
                                     Rights('00000000'+Stri(MerkSatz.KundeNr),8)+
                                     Rights('00000000'+Stri(MerkSatz.Analysenart),8)+
                                     MerkSatz.Herkunft+
                                     Lefts(Strr(MerkSatz.Messwert)+Space(10),10)+
                                     Strip(MerkSatz.Produkt);
                                 case MerkSatz.a3 of
                                   1 : Stl1.Add(st);
                                   2 : Stl2.Add(st);
                                   3 : Stl3.Add(st);
                                 end;
                              end;
                          end;
                        Stl1.Sort;
                        Stl2.Sort;
                        Stl3.Sort;
                        mx:=Max(Stl1.Count,Stl2.Count);
                        mx:=Max(mx,Stl3.Count);
                        for k:=0 to mx-1 do
                          begin
                            if (Druckart and 2)>0
                              then
                                begin
                                  st:=shk1+';'+shk2+';;;;';
                                  if k<Stl1.Count
                                    then
                                      begin
                                        GetShAusSt(Stl1[k]);
                                        st:=st+sh0+';'+     // Analysenart
                                               sh1+';'+     // PI
                                               sh4+';'+     // Messwert
                                               sh3+';'+     // Herkunft
                                               sh5+';'+     // Produkt
                                               sh2+';';     // KuNr+';'+KuKürzel
                                      end
                                    else st:=st+';;;;;;;';
                                  if k<Stl2.Count
                                    then
                                      begin
                                        GetShAusSt(Stl2[k]);
                                        st:=st+sh0+';'+     // Analysenart
                                               sh1+';'+     // PI
                                               sh4+';'+     // Messwert
                                               sh3+';'+     // Herkunft
                                               sh5+';'+     // Produkt
                                               sh2+';';     // KuNr+';'+KuKürzel
                                      end
                                    else st:=st+';;;;;;;';
                                  if k<Stl3.Count
                                    then
                                      begin
                                        GetShAusSt(Stl3[k]);
                                        st:=st+sh0+';'+     // Analysenart
                                               sh1+';'+     // PI
                                               sh4+';'+     // Messwert
                                               sh3+';'+     // Herkunft
                                               sh5+';'+     // Produkt
                                               sh2+';';     // KuNr+';'+KuKürzel
                                      end
                                    else st:=st+';;;;;;;';

                                  WriteExcel(st);
                                end;
                          end;
//                        SetSchrift(40,0,0,'');

                        Stl1.Free;
                        Stl2.Free;
                        Stl3.Free;
                      end;

        end; {Unterposten}


        procedure AuswerteProbe(mj:TMonatJahr; var ProbenSatz:ProbenType);
        var i,j,k,{l,}ja,kk,KuNr : integer;
            b,bk : boolean;
        begin
          for ja:=1 to 1 do      //nur einen Zeitraum
           if VonBis[ja].bis>0
           then
           if (ProbenSatz.PiDat>=VonBis[ja].von) and (ProbenSatz.PiDat<=VonBis[ja].bis) //liegt das Probendatum innerhalb des Zeitraums
           then
            begin
             b:=false;
             for kk:=0 to 2 do
               begin
                 KuNr:=ProbenSatz.KundenNummer0;
                 if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                 if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                 if KuNr>0
                   then
                     begin
                       GetKunde(KuNr,KuSatz);
                       sh:=Strip(ProbenSatz.HerkunftslandKz);
                       if (Length(sh)=0)  or (sh='_') then sh:=Strip(KuSatz.LandKz);   //MD 28.07.2011
                       bk:=false;
                       if NurKuNrMx=0 then bk:=true;
//                       for i:=1 to NurKuNrMx do                 //wenn NurKuNrMx = 0, dann alle kunden
//                         if KuNr=NurKuNr[i] then bk:=true;
                       if bk
                         then
                           if (Length(NurHerkunft)=0) or (NurHerkunft=Ups(sh))
                             then
                               for i:=1 to MaxPruefAuftrag do
                                 if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                  then
                                   begin
                                    if DirektFlag or  // ohne nach ähnlichem Text zu suchen
                                      (Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0)
                                       then
                                         begin
                                           if mj=0
                                             then GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                             else GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
//                                           if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
//                                             then b:=true;
                                             b:=true; // egal, ob fertig oder nicht
                                           end;
                                   end;
                     end;
               end;
             if b
              then  // muss einmal gezählt werden
                for i:=1 to MaxPruefAuftrag do
                  if Analyseartenliste.IndexOf(Stri(ProbenSatz.PruefAuftrag[i].Art))>=0
                   then
                    begin
                      if mj=0
                        then GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                        else GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      GetAnalyseart(ProbenSatz.PruefAuftrag[i].Art,AnSatz);
//                      if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
//                       then
                        for j:=1 to AnSatz.AnzahlWerte do
                          if PrSatz.Messwert[j].Eingetragen>0
                            then
                              begin
                                if DirektFlag // ohne nach ähnlichem Text zu suchen
                                  then k:=j
                                  else
                                    k:=Analyseartenteile.IndexOf(Strip(AnSatz.Teil[j].BezeichnungD))+1;
                                if k>0
                                  then
                                    begin
//                                      n:=mxc+1;
//                                      for l:=mxc downto 1 do
//                                        if Round(PrSatz.Messwert[j].Wert)<Grenzen[l]
//                                          then n:=l;
//                                      if Round(PrSatz.Messwert[j].Wert)=0
//                                        then n:=1;
//                                      if n>0
//                                        then
                                          begin
//                                            Anz[ja,k,n]:=Anz[ja,k,n]+1;
                                            MerkSatz.a3:=ja;
                                            MerkSatz.b100:=k;
                                            MerkSatz.c11:=n;
                                            MerkSatz.PiDat:=ProbenSatz.PIDat;
                                            MerkSatz.PiLfd:=ProbenSatz.PILfd;
                                            MerkSatz.Produkt:=ProbenSatz.Charge1;
                                            MerkSatz.Messwert:=PrSatz.Messwert[j].Wert;
                                            kk:=ProbenSatz.PruefAuftrag[i].FuerKunde;
                                            KuNr:=ProbenSatz.KundenNummer0;
                                            if kk=1 then KuNr:=ProbenSatz.KundenNummer1;
                                            if kk=2 then KuNr:=ProbenSatz.KundenNummer2;
                                            MerkSatz.KundeNr:=KuNr;
                                            MerkSatz.Herkunft:=ProbenSatz.HerkunftslandKz;
                                            if (Length(Strip(MerkSatz.Herkunft))=0) or (Strip(MerkSatz.Herkunft) = '_')   //MD 28.07.2011
                                              then MerkSatz.Herkunft:=KuSatz.LandKz;
                                            MerkSatz.Analysenart:=ProbenSatz.PruefAuftrag[i].Art;
                                            if MitNullwerte or (n>1)
                                             then  // Nullwerte evtl. ausblenden
                                              if MitPi then mms.Write(MerkSatz,Sizeof(MerkSatz));
                                          end;
                                    end;
                              end;
                      z:=z+1;
                    end;
            end;
        end; //Auswerteprobe
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('629:Das Archiv wird durchsucht...'));
      VonMj:=GetMjAusDat(DatumVali(Datum));
      BisMj:=VonMj;
      for i:=1 to 3 do
        if (VonBis[i].von>0) and (GetMjAusDat(VonBis[i].von)<VonMj)
          then VonMj:=GetMjAusDat(VonBis[i].von);
      for i:=1 to 3 do
        if (VonBis[i].bis>0) and (GetMjAusDat(VonBis[i].bis)<VonMj)
          then VonMj:=GetMjAusDat(VonBis[i].bis);
      if VonMj<GetMJ(1,2011) then VonMj:=GetMj(1,2011);
      if BisMj>GetMJ(1,2050) then BisMj:=GetMj(1,2050);

      z:=0; ze:=0;
      Clear(Anz,Sizeof(Anz));
      mms:=TMemorystream.Create;
      //Drucker.Reset(0);

      Info.SetMax(BisMj-VonMj+3,gx('633:Die Liste wird vorbereitet...'));
      for mj:=VonMj to BisMj do
       if ArchivExists(mj)
       then
        begin
          OpenArchiv(mj);
          Info.Up;
          ArProbPiVz.FirstStr(st,sn,found);
          while found do
            begin
              LoadArProbe(sn,ProbenSatz);
              AuswerteProbe(mj,ProbenSatz);
              ArProbPiVz.NextStr(st,sn,found);
            end;
        end;
      Info.Up;
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          LoadProbe(sn,ProbenSatz);
          AuswerteProbe(0,ProbenSatz);

          ProbPiVz.NextStr(st,sn,found);
        end;
      Info.Up;
      Info.Free;

//      with Drucker do
        begin
          for j:=1 to Analyseartenteile.Count do
            begin
              st:=Analyseartenteile[j-1];
              shk1:=st;
              while pos(';',shk1)>0 do Delete(shk1,Pos(';',shk1),1);
 //             PrintXY(1,-1,st);
              if (Druckart and 2)>0
                then begin WriteExcel(st+';;;;;;;;'); end;
              for i:=1 to mxc+1 do
                begin
                  if i=1 then von:=0 else von:=Grenzen[i-1];
                  if i=mxc+1
                    then shk2:=Rdms(von)+gx('634: und höher')
                    else
                      begin
                        bis:=Grenzen[i]-0.01;
                        shk2:=Rdms(von)+' - '+Rdms(bis);
                      end;
//                PrintXY(30,-1,shk2);
//                  if VonBis[1].bis>0 then PrintXYR(60,-1,Stri(Anz[1,j,i]));
//                  if VonBis[2].bis>0 then PrintXYR(70,-1,Stri(Anz[2,j,i]));
//                  if VonBis[3].bis>0 then PrintXYR(80,-1,Stri(Anz[3,j,i]));
//                  PrintNewline;
                  if (Druckart and 2)>0
                    then
                      begin
                        st:=shk1+';'+shk2+';';
                        if VonBis[1].bis>0 then st:=st+Stri(Anz[1,j,i]);
                        st:=st+';';
                        if VonBis[2].bis>0 then st:=st+Stri(Anz[2,j,i]);
                        st:=st+';';
                        if VonBis[3].bis>0 then st:=st+Stri(Anz[3,j,i]);
                        st:=st+';;;;';
                        WriteExcel(st);
                      end;
                  if MitPi
                    then Unterposten(j,i,shk1,shk2);
                end;
            end;
//          RahmenXY(1,PrintNr,80,PrintNr-1,1,0,0);
//          if PrintNr>1 then PrintNewpage;
        end;
    end;
begin

  Clear(VonBis,Sizeof(VonBis));
  VonBis[1].von:=DatumVali(FormDatum(Von331.Text));
  VonBis[1].bis:=DatumVali(FormDatum(Bis331.Text));
  {VonBis[2].von:=DatumVali(FormDatum(Von332.Text));
  VonBis[2].bis:=DatumVali(FormDatum(Bis332.Text));
  VonBis[3].von:=DatumVali(FormDatum(Von333.Text));
  VonBis[3].bis:=DatumVali(FormDatum(Bis333.Text));}

  //SofortDruck:=CheckDrucker.Checked=false;
  //SofortDruck:=false;  //kein Druck, da nur Excel geschrieben wird
  MitPi:=MitPiBox.Checked;
  MitNullwerte:=MitNullwerteBox.Checked;
  xfn:=Strip(ExcelName2.Text);

  NurKuNrMx:=0;
  for i:=0 to KuNr3.Lines.Count-1 do
    begin
      j:=ValNr(KuNr3.Lines[i]);
      if j>0 then begin NurKuNrMx:=NurKuNrMx+1; NurKuNr[NurKuNrMx]:=j; end;
    end;
  st:=Strip(HerKunftsland3.Text);
  i:=Pos(' ',st);
  if i>0 then Delete(st,i,255);
  NurHerkunft:=Ups(st);
  DruckArt:=1;
  if Length(xfn)>0 then DruckArt:=DruckArt or 2;  // mit Excel
  Analyseartenliste:=TStringlist.Create;
  Analyseartenteile:=TStringlist.Create;
  for i:=0 to Analysearten3.Lines.Count-1 do
    begin
      j:=ValNr(Analysearten3.Lines[i]);
      GetAnalyseart(j,AnSatz);
      if AnSatz.Nummer>0 then Analyseartenliste.Add(Stri(AnSatz.Nummer));
      for j:=1 to AnSatz.AnzahlWerte do
        begin
          st:=Strip(AnSatz.Teil[j].BezeichnungD);
          if Analyseartenteile.IndexOf(st)<0
            then Analyseartenteile.Add(st);
        end;

    end;
{  Stl:=TStringlist.Create;
  st:=NoBlank(GrenzwertListe3.Text);
  while Length(st)>0 do
    begin
      i:=Pos(',',st);
      if i=0 then i:=Length(st)+1;
      Stl.Add(Rdm(Valr(Copy(st,1,i-1))));
      Delete(st,1,i);
    end;

  Stl.Sort;
  while (Stl.Count>0) and (Valr(Stl[0])=0) do Stl.Delete(0);
  mxc:=Stl.Count;
  if mxc>10 then mxc:=10;    // maximal zehn Grenzwerte
  Clear(Grenzen,Sizeof(Grenzen));
  for i:=1 to mxc do Grenzen[i]:=Valr(Stl[i-1]);
  Stl.Free;
 } //Grenzwerte werden in dieser auswertung nicht benötigt
{  if mxc>0
    then
      begin
        HerkunftStl:=TStringlist.Create;
        calls.GetZusatzStl(izuHerkunftsland,HerkunftStl);
        for i:=0 to HerkunftStl.Count-1 do
          begin
            j:=Pos('=',HerkunftStl[i]);
            if j>0 then HerkunftStl[i]:=Copy(HerkunftStl[i],j+1,255);
          end;
      end;
} // das Herkunftsland spielt auch keine Rolle
      if xfn='' then xfn:='AUSWERT.CSV'; //##
      fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
      fsExcel.Size:=0;
      st:=st + 'Lfd. Nr.;PI-Nr.;Probenbezeichnung;Kunde;Herkunft;Sorte;j / n;Labor;p35S;tNOS;CTP2-EPSPS;Summe;Mais;Soja;Raps;MON 810;GT 73;MS 8:T25;Ende';
      WriteExcel(st);
     Auswertung;
//     HerkunftStl.Free;
     if (DruckArt and 2)>0
       then fsExcel.Free;
end;
//MD 06.10.2011 Ende

//MD 25.10.2011 Beginn
procedure TAuswertFrage.VersandlisteStart;
var xfn: astring;  //MD 07.10.2011
    fsExcel : TFileStream;  //MD 07.10.2011
//MD 07.10.2011 Beginn
    procedure WriteExcel(st:Astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end; //WriteExcel

//MD 07.10.2011 Ende
//MD 31.10.2011 beginn
//Prozedure aus AUSWERT.PAS kopiert
   procedure TeileTextInTextfeld(ps:string; Len:real; var Stl:TStringlist);
   var i, j: integer;
       sh : string;
   begin
     Stl.Clear;
     while Length(ps)>0 do
       begin
         if GetArialTextLen(36,0,0,0,ps)<=Len
           then begin Stl.Add(ps); exit; end; // schon fertig, Rest passt, evtl. einzeilig
         i:=Length(ps)-10;
         while (i>0) and (GetArialTextLen(36,0,0,0,Copy(ps,1,i))>Len) do
           i:=i-10;   // in Zehnerschritten, aber nicht negativ
         if i<0 then i:=0;
         j:=i;  // dieser Teil passt auf jeden Fall, ab hier zeichenweise Suche beginnen
         sh:=ps;
         for i:=j+1 to Length(ps) do  // nur noch max. 10mal hochgehen, exaktes Ende suchen
           if GetArialTextLen(36,0,0,0,Copy(ps,1,i))>Len then begin sh:=Copy(ps,1,i-1); break; end;
         if Length(sh)<Length(ps)
           then  // ist noch ein Teilstring, der angepasst werden sollte
             for i:=Length(sh) downto 1 do
               if (sh[i]=' ') or (sh[i]=',') or (sh[i]='.') or (sh[i]=';')
                 then begin sh:=Copy(sh,1,i); break; end;
         Stl.Add(sh);
         i:=Length(sh);  // ohne Trennzeichen: platt umbrechen, sonst am letzten Trennzeichen
         Delete(ps,1,i);
       end;
   end;

   //MD 31.10.2011 Ende
    procedure VersandListe;
    var i,j,k,l,h,y,z,snr,knr,LNr,d, d1 : integer;
        found,kfound,ok : boolean;
        st,Uebertext,sh : astring;
        eSt,stM1, StM2 : astring;                                               //MD 07.10.2011 Eine EXCEL- Zeile, Feldmerker
        LiefSt : astring;                                                       //MD 25.10.2011 Merker für die Lieferantennummer
        Excelueberschrift: boolean;                                             //MD 07.10.2011 Flagge, die anzeigt, ob die Überschrift in die Datei geschriebe´n wird
        LieferSatz : KundenType;
        Data : ProbenType;
        PSatz : PruefType;
        AnSatz : AnalyseType;
        Parafix : ParafixType;
        Info : TInfoTextanzeige;
        Stl,lStl,pStl : TStringlist;
        Drucker : TDru;
        fsp: TFilestream;

    begin
      Drucker:=TDru.Create(Main.CurrentConString);
      Drucker.Reset(0);
      Application.CreateForm(TInfoTextanzeige,Info);
      Excelueberschrift := false;
      if CheckExcel1.Checked
        then
          begin
            xfn:='EXCEL\VERSANDLISTE.CSV';                                                    //MD 07.10.2011
            fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive); //MD 07.10.2011
            fsExcel.Size:=0;                                                              //MD 07.10.2011
            eSt:='';                                                                      //MD 07.10.2011
            ExcelUeberschrift:= True;                                                     //MD 07.10.2011 einmal die Überschrift erzeugen
         end;

      Info.SetMax(ProbPiVz.Anzahl div 32,gx('574:Es sind ')+Stri(ProbPiVz.Anzahl)+gx('575: Proben gespeichert'));
      Stl:=TStringlist.Create;
      Stl.BeginUpdate;
      z:=0;
      ProbPiVz.FirstStr(st,snr,found);
      while found do
         begin
          z:=z+1;
          if (z and $1f)=1 then Info.Up;
          Clear(Data,Sizeof(Data));
          fSeek(fProben,snr);
          fRead(fProben,Data);
          if Data.Abgeschlossen=0
            then
              for i:=1 to MaxPruefAuftrag do
                with Data.PruefAuftrag[i] do
                  if Art>0
                    then
                      begin
                        GetPruefung(Data.PiDat, Data.PILfd, I, PSatz);
                        if (PSatz.Unterauftrag > 0) and (PSatz.VersDatum = DatumVali(Vdatum.Text))
                          then
                            begin
                              //AnaLyseArt oberbegriff holen
                              GetAnalyseArt(PSatz.Analyseart,AnSatz);
                              sh := '';
                              for J := 1 to Ansatz.AnzahlWerte do
                                begin
                                    if (PSatz.Messwert[J].FixListItem > 0)  and (AnSatz.Teil[J].FixListeNr>0)
                                      then
                                        begin
                                          OpenParaFix(AnSatz.Teil[J].FixListeNr,fsp);
                                          LoadParaFix(PSatz.Messwert[J].FixListItem,ParaFix,fsp);
                                          sh:= sh + Strip(ParaFix.TextD) + ', ';
                                        end
                                      else
                                        begin
                                          if (PSatz.Messwert[J].FixListItem = 0)
                                            then
                                              begin
                                                sh:= sh + Strip(AnSatz.Teil[J].BezeichnungD) + ', ';
                                              end;
                                        end;
                                end;
                              sh := copy(sh,1, Length(sh)- 2);                  //MD 31.10.2011 Das letze Komma und Leerzeichen abschneiden
//MD 10.11.2011 Beginn Das Endedatum mit in den Sortierstring einbeziehen
                              d:=0;
                              l:=0;
{                              h:=Data.PruefAuftrag[i].NachuntersuchNr;
                              if h>0
                                then
                                  begin
                                    d:=Data.NachuntersuchTab[h].TerminDat;
                                    l:=Data.NachuntersuchTab[h].TerminZeit;
                                  end;} //auskommentiert am 17.11.2011 wg. Diskussion mit PE und Frau Gamradt
                              if d=0
                                then
                                  begin
                                    d:=Data.PruefAuftrag[i].TerminDat;
                                    l:=Data.PruefAuftrag[i].TerminZeit;
                                  end;
                              if d=0 then begin d:=Data.TerminDat; l:=Data.TerminZeit; end;
                              if d=0
                                then
                                  begin
                                    d:=Data.PIDat;
                                    h:=5;
                                    repeat
                                      d:=d+1;
                                      if DatumTest(DatumStri(d)) in [1..5] then h:=h-1;
                                    until h=0;
                                  end;
                              d1 := d;
                              repeat
                                d1 := d1-1;                                     //MD 10.11.2011 für die Versandliste einen Tag Versand abziehen
                              until DatumTest(DatumStri(d1)) in [1..5];
                              if l>0 then begin end;

//MD 10.11.2011 Ende

                              if CheckNachuntersuchung.Checked and (Data.PruefAuftrag[i].NachuntersuchNr > 0)
                                then
                                  begin
                                    d:= PSatz.VersDatum;
                                    Stl.Add(Rights('00000'+Stri(PSatz.UnterauftragWer),5)+
                                            Rights('00000'+Stri(d1),5)+
                                            Rights('00000'+Stri(Data.PiDat),5)+
                                            Rights('0000'+Stri(Data.PiLfd),4)+
                                            Rights('00000000'+stri(Ansatz.Nummer),8)+
                                            Rights('00'+Stri(i),2)+
                                            Rights('00000'+Stri(d),5)+
                                            Rights('000000'+Stri(snr),6)+
                                            sh);
                                  end;
                              if (CheckNachuntersuchung.Checked = false) and (Data.PruefAuftrag[i].NachuntersuchNr = 0)
                                then
                                  begin
                                    d:= PSatz.VersDatum;
                                    Stl.Add(Rights('00000'+Stri(PSatz.UnterauftragWer),5)+
                                            Rights('00000'+Stri(d1),5)+
                                            Rights('00000'+Stri(Data.PiDat),5)+
                                            Rights('0000'+Stri(Data.PiLfd),4)+
                                            Rights('00000000'+stri(Ansatz.Nummer),8)+
                                            Rights('00'+Stri(i),2)+
                                            Rights('00000'+Stri(d),5)+
                                            Rights('000000'+Stri(snr),6)+
                                            sh);
                                  end;
                              sh:='';
                            end;
                      end;
          ProbPiVz.NextStr(st,snr,found);
         end;
      Info.Up;
      Stl.EndUpdate;
      Stl.Sort;

      pStl:=TStringlist.Create;  //Liste für die Parameter bilden

      Info.SetMax(LieferNrVz.Anzahl,gx('576:Es sind ')+Stri(LieferNrVz.Anzahl)+gx('5492: Lieferanten gespeichert'));
      lStl:=TStringlist.Create;
      LieferNrVz.FirstInt(LNr,knr,kfound);
      while kfound do
        begin
          ok:=false;
          if UAuftrNehmer.Text=''
            then
              begin
                LoadLiefer(knr,LieferSatz);
                lStl.Add(Copy(LieferSatz.LKuerzel,1,16)+Stri(knr));
              end
            else
              begin
                LoadLiefer(knr,LieferSatz);
                if Liefersatz.Nummer=Vali(UAuftrNehmer.Text)
                     then lStl.Add(Copy(LieferSatz.LKuerzel,1,16)+Stri(knr));
              end;
          LieferNrVz.NextInt(LNr,knr,kfound);
        end;
      Info.SetMax(lStl.Count,gx('578:Es werden ')+Stri(lStl.Count)+gx('5493: Lieferanten berücksichtigt'));
      lStl.Sort;

      for k:=0 to lStl.Count-1 do
        begin
          Info.Up;
          knr:=Vali(Copy(lStl[k],17,5));
          LoadLiefer(knr,LieferSatz);
          Uebertext:=Stri(LieferSatz.Nummer)+' '+Strip(LieferSatz.Lkuerzel);
          LiefSt:= Stri(LieferSatz.Nummer)+';'+Strip(LieferSatz.LKuerzel)+';';     //MD 25.10.2011 Lieferant Merken
          for j:=0 to Stl.Count-1 do
            begin
              st:=Stl[j];
              if Vali(Lefts(st,5))=LieferSatz.Nummer
               then
                with Drucker do
                  begin
                    if (PrintNr=0) or (PrintNr>66)
                      then
                        begin
                          if PrintNr>1 then PrintNewPage;
                          StartPage(2,0,0);
                          Setschrift(36,0,0,'');
                          PrintStand(gx('5494:Versandliste am')+' '+VDatum.Text);
                          SetSchrift(40,0,0,'Arial');
                          PrintXY(1,6,gx('584:Termin'));
                          eSt:= eSt + gx('584:Termin') + ';';                    //MD 07.10.2011
                          PrintXY(12,6,gx('585:PI-Nummer'));
                          PrintXY(25,6,gx('5496:Labcode'));
                          PrintXY(37,6,gx('5497:Analysenbezeichnung'));
                          PrintXY(65,6,gx('1011:Parameter'));
                          eSt:= eSt + gx('5495:Unterauftragnehmer') + ';' + gx('585:PI-Nummer') + ';' + gx('5496:Labcode') + ';' + gx('5497:Analysenbezeichnung') + ';';
                          RahmenXY(1,6,88,6,1,0,0);
                          PrintNr:=7;
                          Uebertext:=Stri(LieferSatz.Nummer)+' '+Strip(LieferSatz.Lkuerzel);
                          if CheckNachuntersuchung.Checked then Uebertext := Uebertext + ' (Nachuntersuchungen)';

//MD 07.10.2011 Beginn
                          if checkExcel1.Checked
                            then
                              begin
                                if Excelueberschrift then WriteExcel(eSt);      //MD 07.10.2011
                                eSt:='';
                                ExcelUeberschrift := false;                     //MD 07.10.2011 neue Zeile
                              end;
//MD 07.10.2011 Ende
                        end;
                    if Length(Uebertext)>0
                      then
                        begin
                          PrintNewline;
                          SetSchrift(45,0,0,'Arial');
                          SetStyle(1,0,0);
                          PrintLine(Uebertext);
                          SetStyle(-1,0,0);
                          SetSchrift(40,0,0,'Arial');
                          Uebertext:='';
                        end;
                    LoadProbe(Vali(Copy(st,35,6)),Data);
                    i:=Vali(Copy(st,28,2));
                    GetPruefung(Data.PiDat, Data.PILfd, I, PSatz);
                    //AnaLyseArt oberbegriff holen
                    GetAnalyseArt(PSatz.Analyseart,AnSatz);
                    st:='';
                    d:=0;
                    l:=0;
{                    h:=Data.PruefAuftrag[i].NachuntersuchNr;
                    if h>0
                      then
                        begin
                          d:=Data.NachuntersuchTab[h].TerminDat;
                          l:=Data.NachuntersuchTab[h].TerminZeit;
                        end;} //auskommentiert am 17.11.2011 wg. Diskussion mit PE und Frau Gamradt
                    if d=0
                      then
                        begin
                          d:=Data.PruefAuftrag[i].TerminDat;
                          l:=Data.PruefAuftrag[i].TerminZeit;
                        end;
                    if d=0 then begin d:=Data.TerminDat; l:=Data.TerminZeit; end;
                    if d=0
                      then
                        begin
                          d:=Data.PIDat;
                          h:=5;
                          repeat
                            d:=d+1;
                            if DatumTest(DatumStri(d)) in [1..5] then h:=h-1;
                          until h=0;
                        end;
                    repeat
                      d := d-1;                                                 //MD 10.11.2011 für die Versandliste einen Tag Versand abziehen
                    until DatumTest(DatumStri(d)) in [1..5];
                    st:=DatumStri(d);
                    if l > 0 then st := st + ' ' + Zeitstri(l);                 //MD 10.02.2012

                    PrintXY(1,-1,st);
                    STM1:= st;
                    if length(STM1)>0
                       then eSt:= eSt + stM1 + ';'                              //MD 07.10.2011
                    else eSt:= eSt + StM2 + ';';                                //MD 07.10.2011

                    eSt:= eSt + Strip(Copy(LieferSatz.LKuerzel,1,14)) + ';';    //MD 07.10.2011
                    PrintXY(12,-1,cxPI+GetPiKey(Data.PiDat,Data.PiLfd));
                    eSt:= eSt + cxPI+GetPiKey(Data.PiDat,Data.PiLfd) + ';';     //MD 07.10.2011
                    PrintXY(25,-1,Lefts(Strip(stri(PSatz.Analyseart)),14));
                    eSt := eSt + Lefts(Strip(Stri(PSatz.Analyseart)),14)+ ';';  //MD 07.10.2011
                    PrintXY(37,-1,Strip(AnSatz.Oberbegriff));
                    eSt := eSt + Strip(AnSatz.Oberbegriff)+ ';';                //MD 07.10.2011
                    TeileTextInTextfeld(copy(Stl[J],41,length(Stl[J])),1.95,pStl);   //MD 31.10.2011
                    for y := 0 to pStl.count-1 do
                       begin
                          PrintXY(65,-1,strip(pStl[y]));                        //MD 31.10.2011
                          PrintNewLine;
                       end;

                    PrintNewline;
                    if checkExcel1.Checked then WriteExcel(eSt);
                    eSt:= '';
                  end;
            end;
        end;
      lStl.Free;
      Info.Close;
      Stl.Free;

      if Drucker.PrintPageNr>0
        then
          begin
            if Drucker.PrintNr>60
              then
                begin
                  Drucker.PrintNewPage;
                  Drucker.StartPage(2,0,0);
                  Drucker.Setschrift(36,0,0,'');
                  Drucker.PrintStand(gx('5494:Versandliste'));
                end;
            Drucker.PrintNewLine;
            Drucker.PrintNewLine;
            Drucker.PrintNewLine;
            Drucker.PrintXY(6,-1,'________________________________');
            Drucker.PrintXY(50,-1,'________________________________');
            Drucker.PrintNewLine;
            Drucker.PrintXY(6,-1,gx('5498:Probenversand'));
            Drucker.PrintXY(50,-1,gx('3366:Prüfleiter'));

            Drucker.Preview;
          end;
      Drucker.Free;
      if checkExcel1.Checked then fsExcel.Free;
    end; //VersandListe
begin
  if Length(UAuftrNehmer.Text) > 0 then UAuftrNehmer.Text:= Rights(UAuftrNehmer.Text,5);
  Versandliste;
end;
//MD 25.10.2011 Ende
//MD 01.11.2011 Beginn
procedure TAuswertFrage.OffeneAnalysenStart2;
var NurKuNr : integer;
    procedure OffeneProbenListe;      // nach PI oder Termin
    var j,k,h,z,knr,d,l,LastKunr : integer;
        VonDat : TTag;
        mj : TMonatJahr;
        st,LastPi : astring;
        KuSatz : KundenType;
        AnSatz : AnalyseType;
        Data : ProbenType;
        //PSatz : PruefType;
        Info : TInfoTextanzeige;
        Stl : TStringlist;
        Drucker : TDru;
        ProbeAlt, ProbeAkt : astring;

        procedure Einbuchen(amj:TMonatJahr; var vz:TMVerz; fp:integer);
        var i,k,snr : integer;
            ok,found : boolean;
            st,sh : astring;
        begin
          Vz.FirstStr(st,snr,found);
          while found do
            begin
              z:=z+1;
              if (z and $1f)=1 then Info.Up;
              Clear(Data,Sizeof(Data));
              fSeek(fp,snr);
              fRead(fp,Data);
              ok:=NurKuNr=0;
              if (Data.KundenNummer0=NurKuNr) or (Data.KundenNummer1=NurKuNr) or (Data.KundenNummer2=NurKuNr)
                then ok:=true;
              if ok and (Data.Abgeschlossen>0)
                then
                  for i:=1 to MaxPruefAuftrag do
                    with Data.PruefAuftrag[i] do
                      if Data.PruefAuftrag[i].Art>0
                        then
                          if (Data.PruefAuftrag[i].TerminDat>=VonDat) // neu genug?
                            then ok:=true;
              if ok
                then
                  begin
                    sh:=Rights('000'+Stri(amj),3)+
                        Rights('00000'+Stri(snr),6);
                    k:=NurKuNr;
                    if k=0 then k:=Data.KundenNummer0;
                    Stl.Add(GetProbenKey(k,Data.PIDat,Data.PILfd)+sh); // 8+6+4+3+6
                    if (NurKuNr=0) and (Data.KundenNummer1>0)
                      then Stl.Add(GetProbenKey(Data.KundenNummer1,Data.PIDat,Data.PILfd)+sh);
                    if (NurKuNr=0) and (Data.KundenNummer2>0)
                      then Stl.Add(GetProbenKey(Data.KundenNummer2,Data.PIDat,Data.PILfd)+sh);
                  end;
              Vz.NextStr(st,snr,found);
            end;
        end;
        procedure Newkopf;
        begin
          with Drucker do
            begin
              if PrintNr>1 then PrintNewPage;
              StartPage(2,0,0);
              PrintStand('Liste der offenen und');
              PrintXY(1,4,'kürzlich abgeschlossenen Proben');
              if NurKuNr>0
                then
                  begin
                    GetKunde(NurKuNr,KuSatz);
                    SetStyle(1,0,0);
                    PrintXY(1,5,'Kunde '+Stri(KuSatz.Nummer)+' '+Strip(KuSatz.KKuerzel));
                    SetStyle(-1,0,0);
                    PrintNr:=7;
                  end;
              SetSchrift(36,0,0,'');
              PrintXY(1,-1,'PI-Nummer');
              PrintXY(17,-1,'Analyse');
              PrintXY(55,-1,'Termin');
              PrintXY(68,-1,'Status');
//              PrintXY(77,-1,'Erg');
              PrintNewline;
            end;
        end;
    begin
      VonDat:=DatumVali(Datum);
      j:=5; // Anzahl Tage zurückrechnen
      repeat
        VonDat:=VonDat-1;
        if DatumTest(DatumStri(VonDat))>0 then j:=j-1;  // nur gültige Tage zählen, z.B. 31.Nov auslassen
      until j=0;
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(ProbPiVz.Anzahl div 32,gx('574:Es sind ')+Stri(ProbPiVz.Anzahl)+gx('575: Proben gespeichert'));
      Stl:=TStringlist.Create;
      Stl.BeginUpdate;
      z:=0;
      Einbuchen(0,ProbPiVz,fProben);
      Info.Up;
      for mj:=GetMjAusDat(DatumVali(Datum))-1 to GetMjAusDat(DatumVali(Datum)) do
        begin
          OpenArchiv(mj);
          Info.SetMax(ArProbPiVz.Anzahl div 32,gx('574:Es sind ')+Stri(ArProbPiVz.Anzahl)+gx('575: Proben gespeichert'));
          Einbuchen(mj,ArProbPiVz,fArProben);
        end;

      Stl.EndUpdate;
      Stl.Sort;

      LastKunr:=0; LastPi:='';
      Clear(KuSatz,Sizeof(KuSatz));
      Info.SetMax(Stl.Count,sx1('Es wurden %1 Datensätze gefunden.',Stri(Stl.Count)));
      Drucker:=TDru.Create(Main.CurrentConString);
      Drucker.Reset(0);
      with Drucker do
       for k:=0 to Stl.Count-1 do
        begin
          Info.Up;
          st:=Stl[k];
          mj:=Vali(Copy(st,8+6+4+1,3));
          knr:=Vali(Copy(st,8+6+4+3+1,6));
          if mj=0
            then LoadProbe(knr,Data)
            else
              begin
                OpenArchiv(mj);
                LoadArProbe(knr,Data);
              end;
          if Vali(Copy(st,1,8))<>LastKunr
            then
              begin
                LastKunr:=Vali(Copy(st,1,8));
                GetKunde(LastKunr,KuSatz);
                if (PrintNr=0) or (PrintNr>60)
                  then Newkopf
                  else PrintNewline;
                if (NurKunr=0)
                  then
                    begin
                      SetStyle(1,0,0);
                      Printline('Kunde '+Stri(KuSatz.Nummer)+' '+Strip(KuSatz.KKuerzel));
                      SetStyle(-1,0,0);
                    end;
              end
            else
              if (PrintNr=0) or (PrintNr>65)
                then Newkopf;
//          PrintLine(GetPiKey(Data.PiDat,Data.PiLfd)+' '+Strip(Data.Produkt));
          ProbeAlt:='';

          for j:=1 to MaxPruefAuftrag do
            begin
              if (Data.PruefAuftrag[j].Art>0) and
                 (GetKuNrFuerAuftrag(j,Data)=LastKunr)
                then
                  begin
                    GetAnalyseart(Data.PruefAuftrag[j].Art,AnSatz);
//                    GetKunde(GetKuNrFuerAuftrag(j,Data),KuSatz);
//                    PrintXYR(23,-1,Stri(AnSatz.Nummer));
//                    PrintXY(25,-1,Strip(AnSatz.Oberbegriff));

                    st:='';
                    if Data.PruefAuftrag[j].WennDannTabNr>0 then st:='W';
                    if Data.PruefAuftrag[j].NachuntersuchNr>0 then st:='N';
                    if AnSatz.Unterauftrag>0 then st:=st+'U';
 //                   PrintXY(64,-1,st);

                    d:=0;
                    l:=0;
{                    h:=Data.PruefAuftrag[j].NachuntersuchNr;
                    if h>0
                      then
                        begin
                          d:=Data.NachuntersuchTab[h].TerminDat;
                          //l:=Data.NachuntersuchTab[h].TerminZeit;
                        end;  } //auskommentiert am 17.11.2011 wg. Diskussion mit PE und Frau Gamradt
                    if d=0
                      then
                        begin
                          d:=Data.PruefAuftrag[j].TerminDat;
                          l:=Data.PruefAuftrag[j].TerminZeit;
                        end;
                    if d=0 then begin d:=Data.TerminDat; l:=Data.TerminZeit; end;
                    if d=0
                      then
                        begin
                          d:=Data.PIDat;
                          h:=5;
                          repeat
                            d:=d+1;
                            if DatumTest(DatumStri(d)) in [1..5] then h:=h-1;
                          until h=0;
                        end;
                   if d>VonDat
                      then
                        begin
                          ProbeAkt:= GetPiKey(Data.PiDat,Data.PiLfd)+' '+Strip(Data.Produkt)+' '+Strip(Data.Charge1)+' '+Strip(Data.Charge2);
                          if ProbeAlt <> ProbeAkt
                            then
                              begin
                                PrintNewLine;
                                PrintLine(ProbeAkt);
                                ProbeAlt:= ProbeAkt;
                              end;
                          if Data.PruefAuftrag[j].Status = 0 then SetStyle(1,0,0);
                          PrintXYR(23,-1,Stri(AnSatz.Nummer));
                          PrintXY(25,-1,Strip(AnSatz.Oberbegriff));
                          PrintXY(64,-1,st);

                          st:=DatumStri(d);
                          Delete(st,7,2);
                          PrintXY(55,-1,st);
                          case Data.PruefAuftrag[j].Status of
                           0 : st:='offen';
                           1 : st:='erfasst';
                           2 : st:='fertig';
                           3 : st:='deakt.';
                           else st:='';
                          end;
                          PrintXY(68,-1,st);
       {                   case Data.PruefAuftrag[j].PruefErgebnis of
                           1 : st:='grün';
                           2 : st:='gelb';
                           3 : st:='rot';
                           else st:='-/-';
                          end;
                          PrintXY(77,-1,st);}
                          PrintNewline;
                          if (PrintNr=0) or (PrintNr>65)
                            then Newkopf;
                          SetStyle(-1,0,0);
                       end;
                      if l > 0 then begin end;
                  end;
            end;
        end;

      if Drucker.PrintNr>0 then Drucker.PrintNewpage;
      Info.Close;
      Stl.Free;
      if Drucker.PrintPageNr>0
        then Drucker.Preview;
      Drucker.Free;
    end;
begin
  KuNr2.Text := rights(KuNr2.Text,5);
  NurKuNr:=Vali(KuNr.Text) + Vali(KuNr2.Text);
  OffeneProbenListe;
end;

procedure TAuswertFrage.AlleProbenEinesKundenStatistik_para;  // init(4)
var ze : integer;
    NurKuNr : integer;
    xfn,st : astring;
    VonDat,BisDat : TTag;
    fsExcel : TFileStream;
    DetailFlag : Boolean;
    procedure WriteExcel(st:astring);
    begin
      st:=st+#13#10;
      fsExcel.Write(st[1],Length(st));
    end;
    procedure Auswertung;                                                       //MD 29.11.2011
    var sn,zz,Ku,i : integer;
        mj,VonMon,BisMon : TMonatJahr;
        st : astring;
        found : boolean;
        ProbenSatz : ProbenType;
        PrSatz : PruefType;
        KuSatz : KundenType;
        hAnSatz : AnalyseType;
        Info : TInfoTextanzeige;
        Auswert : Boolean;                                                      //MD 29.11.2011
        procedure EineExcelZeile;
        var st : astring;
            {r,ges,su,fa : real;} //ES 21.11.2011 erweitert
            {i,} k : integer;        //ES 21.11.2011
            {ParaSatz : ParaFixType;}                                             //MD 02.12.2011
            sh: aString;
        begin
          //st:='PI-Nr;KuNr;Produkt;Probenbez1;Bez2;Bez3;Bez4;AnalyseNr;AnalyseBez;PB-Nr;PB-Datum;PA-Nr;';
          st:=cxPI+GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';';
          st:=st+Stri(Ku)+';';
          st:=st+Strip(NoSemikolon(NoKomma(ProbenSatz.Produkt)))+';'+
 //                Strip(DecodeStruktur(Probensatz.StrukturKey)+'.')+';'+                     //MD 03.02.2012
                 Strip(NoSemikolon(NoKomma(ProbenSatz.Charge1)))+';'+
                 Strip(NoSemikolon(NoKomma(ProbenSatz.Charge2)))+';';
          st:=st+Stri(PrSatz.Analyseart)+';';
          if KuSatz.Sprache = 1
            then st:=st+Strip(hAnSatz.LangtextE)+';'
            else st:=st+Strip(hAnSatz.LangtextD)+';';
          st:=st+cxPB+GetPiKey(PrSatz.PbDat,PrSatz.PbLfd);
          if PrSatz.PbKorrNr>0 then st:=st+Chr($40+PrSatz.PbKorrNr);
          st:=st+';';
          st:=st+DatumStri(PrSatz.PbDat)+';';
          st:=st+Stri(PrSatz.PaNr)+';';
//Bei Fixlisten -> Preise der beauftragten Parameter ermitteln und aufaddieren
{          for i := 1 to MaxPruefitems do
            begin
              if PrSatz.Messwert[i].FixListItem > 0
                then
                  begin
                    GetParaFix(hAnsatz.Teil[i].FixListeNr,PrSatz.Messwert[i].FixListItem,ParaSatz);
                    ges:= ges + round(ParaSatz.Preis / 100); //abgespeichert in Cent
                  end;
            end;
//MD 02.12.2011 Ende
          su:=0;
          for i:=1 to 3 do
            su:=su+hAnSatz.Kostenstellen[i].Anteil;
          for i:=1 to 3 do
            begin
              if su=0
                then r:=0
                else r:=Round(ges*hAnSatz.Kostenstellen[i].Anteil/su);
              st:=st+Stri(hAnSatz.Kostenstellen[i].Kostenstelle)+';'+Rdmk(9,2,r)+';';
              su:=su-hAnSatz.Kostenstellen[i].Anteil;
              ges:=Round(ges-r);
            end;
}
//ES 21.11.2011 Ende
          st:=st+#13#10;
          fsExcel.Write(st[1],Length(st));
          ze:=ze+1;
          if DetailFlag
            then
              for k:=1 to hAnSatz.AnzahlWerte do
                begin
                  if PrSatz.Messwert[k].Eingetragen<>2  // 2=n.a.
                    then
                      begin
                        st:=';;;;;;;;;;';
                        if KuSatz.Sprache=1
                          then sh:=Strip(hAnSatz.Teil[k].BezeichnungE)
                          else sh:=Strip(hAnSatz.Teil[k].BezeichnungD);
                        if Length(sh)=0 then sh:=Strip(hAnSatz.Teil[k].BezeichnungD);
                        st:=st+sh+';';
                        if PrSatz.BestGrenzen[k].Eingetragen <> 27
													then
                            begin
                              if hAnSatz.Teil[k].dpV>0
                                then sh:=Strip(Rdmk(10,hAnSatz.Teil[k].dpV,PrSatz.Messwert[k].Wert))
                                else sh:=Strr(PrSatz.Messwert[k].Wert);
                            end
                          else
                            begin
                              if PrSatz.BestGrenzen[k].dp>0
                                then sh:=Strip(Rdmk(10,PrSatz.BestGrenzen[k].dp,PrSatz.Messwert[k].Wert))
                                else sh:=Strr(PrSatz.Messwert[k].Wert);
                            end;
                        // hier noch Übersetzung in Datei-Inhalt als Text möglich
                        st:=st+sh+';';
                        if PrSatz.BestGrenzen[k].Eingetragen <> 27
                        	then
                            st:=st+Strip(hAnSatz.Teil[k].EinheitV)+';'
                          else
                            st:=st+Strip(PrSatz.BestGrenzen[k].Einheit)+';';
                        st:=st+#13#10;
                        fsExcel.Write(st[1],Length(st));
                      end;
                end;
        end;
        procedure Einzelauswertung(aFlag:boolean);
        var i,kk : integer;
        begin
             for kk:=0 to 2 do
               begin
                 Ku:=ProbenSatz.KundenNummer0;     // übergeordnet definiert, für Excelzeile
                 if kk=1 then Ku:=ProbenSatz.KundenNummer1;
                 if kk=2 then Ku:=ProbenSatz.KundenNummer2;
                 if (Ku>0) and
                    ((Ku=NurKuNr) or (NurKuNr=0))
                   then
                     begin
                       GetKunde(Ku,KuSatz);
                       for i:=1 to MaxPruefAuftrag do
                         if (ProbenSatz.PruefAuftrag[i].Art>0)
                           then
                             begin
                               if aFlag
                                then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                               if ((PrSatz.PbDat >= VonDat) and (PrSatz.PbDat <= BisDat)) or
                                  ((ProbenSatz.PiDat>=VonDat) and (ProbenSatz.PiDat<=BisDat))
                                 then
                                   if (ProbenSatz.PruefAuftrag[i].FuerKunde=kk)
                                     then
                                       begin
                                         if aFlag
                                           then GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz)
                                           else GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                                         GetAnalyseart(PrSatz.Analyseart,hAnSatz);
                                         if PrSatz.Status in [1,2]  // druckbar oder fertig gedruckt
                                           then EineExcelZeile;
                                       end;
                             end;
                     end;
               end;
        end;
    begin
      Application.CreateForm(TInfoTextanzeige,Info);
      Info.SetMax(100,gx('605:Das Archiv wird durchsucht...'));
      VonMon:=GetMjAusDat(VonDat);
      BisMon:=GetMjAusDat(BisDat);
      vonMon := VonMon -3;                                                      //MD 29.11.2011 drei Monate früher beginnen
      if VonMon<GetMJ(1,2011) then VonMon:=GetMJ(1,2011);
      if BisMon>GetMJ(12,2050) then BisMon:=GetMJ(12,2050);


      ze:=0;
      for mj:=VonMon to BisMon do
        if ArchivExists(mj)
          then
            begin
              zz:=0;
              OpenArchiv(mj);
              Info.SetMax(ArProbPiVz.Anzahl div 32,gx('606:Das Archiv ')+GiveMonatStr(mj)+gx('607: wird durchsucht'));
              ArProbPiVz.FirstStr(st,sn,found);
              while found do
                begin
                  zz:=zz+1;
                  if (zz and $1f)=$1f then Info.Up;
                  LoadArProbe(sn,ProbenSatz);
                  Auswert:= false;                                              //MD 29.11.2011
                  for i := 1 to maxpruefauftrag do                              //MD 29.11.2011
                    begin
                      GetArPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
                      if ((PrSatz.PbDat >= VonDat) and (PrSatz.PbDat <= BisDat){and (Probensatz.PruefAuftrag[i].NachuntersuchNr > 0)}) //MD 29.11.2011
                        then Auswert := true;                                     //MD 29.11.2011
                    end;
                    if ((ProbenSatz.PiDat>=VonDat) and (ProbenSatz.PiDat<=BisDat)) or Auswert  //MD 29.11.2011
                      then Einzelauswertung(true);
                  ArProbPiVz.NextStr(st,sn,found);
                end;
              Info.Up;
            end;
      OpenArchiv(0);

      Info.SetMax(ProbPiVz.Anzahl div 32,gx('608:Die Liste wird vorbereitet...'));
      zz:=0;
      ProbPiVz.FirstStr(st,sn,found);
      while found do
        begin
          zz:=zz+1;
          if (zz and $1f)=$1f then Info.Up;
          LoadProbe(sn,ProbenSatz);
          Auswert := false;                                                     //MD 29.11.2011
          for i := 1 to maxpruefauftrag do
            begin                                     //MD 29.11.2011
              GetPruefung(ProbenSatz.PiDat,ProbenSatz.PiLfd,i,PrSatz);
              if ((PrSatz.PbDat >= VonDat) and (PrSatz.PbDat <= BisDat){and (Probensatz.PruefAuftrag[i].NachuntersuchNr > 0)}) //MD 29.11.2011
               then Auswert := true;                                     //MD 29.11.2011
            end;
            if ((ProbenSatz.PiDat>=VonDat) and (ProbenSatz.PiDat<=BisDat)) or Auswert  //MD 29.11.2011
              then Einzelauswertung(false);
          ProbPiVz.NextStr(st,sn,found);
        end;
      Info.Free;
    end;
begin
  VonDat:=DatumVali(FormDatum(KuVonDat.Text));
  BisDat:=DatumVali(FormDatum(KuBisDat.Text));
  xfn:=Strip(KuExcel.Text);
  if xfn='' then xfn:='AUSWERT.TXT';  //##
  if Ups(Rights(xfn,4))<>'.TXT' then xfn:=xfn+'.txt';
  DetailFlag:= KuDetailliert.Checked;

  NurKuNr:=ValNr(KuNr.Text);

  xfn:=ExpandFileName(xfn);
  st:=ExtractFilePath(xfn);
  if Rights(st,1)='\' then Delete(st,Length(st),1);
  try
    SysUtils.ForceDirectories(st);
    except
    ZurInfo(gx('609:Das Dateiverzeichnis ')+st+gx('610: kann nicht angelegt werden.'));
    exit;
  end;
  try
    fsExcel:=TFileStream.Create(xfn,fmOpenWrite or fmCreate or fmShareExclusive);
    except
    ZurInfo(gx('611:Die Datei ')+xfn+gx('612: kann nicht angelegt und beschrieben werden.'));
    exit;
  end;
  fsExcel.Size:=0;
//  st:=gx('613:PI-Nr;KuNr;Produkt;Struktur;Probenbez;Bez2;AnalyseNr;AnalyseBez;PB-Nr;PB-Datum;PA-Nr;KoSt1;VK1;KoSt2;VK2;KoSt3;VK3;');  //MD 03.02.2012   //ES 21.11.2011
  st:='PI-Nr;KuNr;Produkt;Probenbez;Bez2;AnalyseNr;AnalyseBez;PB-Nr;PB-Datum;PA-Nr;';
  if DetailFlag then st:=st+'Parameter;Ergebnis;Einheit;';
  WriteExcel(st);
  ze:=0;
  Auswertung;
  fsExcel.Free;
  ZurInfo(gx('614:Es wurden ')+Stri(ze)+gx('615: Einträge in der Datei ')+xfn+gx('616: vermerkt.'));
end;

//MD 01.11.2011 Ende
{s.d.g.}
end.

