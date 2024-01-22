{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 23.05.2001
  Stand  : 08.06.2001
  Die Eingabe der Analysenarten für Standardzugriffe.}

//Historie:
//MD 04.08.2011 Auswahl der Produktstruktur für die weitere Verarbeitung optimieren
//MD 18.10.2011 Standardunterauftragnehmeer ermöglichen
//MD 03.04.2012 Neuen Druckformular zur Dokumentation und zur Vorbereitung der SOP
//MD 04.04.2012 Angelege- und Änderungsdatum verwalten
//MD 15.08.2012 checkbox für Bestimmungsgrenze nicht auf AB
//MD 07.08.2013 Feld "StdUAuftrNehmer" löschen, wenn "Unterauftrag" nicht gesetzt ist
//XF 07.12.2015 Checkbox «Probenbegl. einzige Spalte»
//XF 25.09.2017 Add Spalte Berechnet in dem Grid (ja ==> 1; blank ==> 0) Wenn JA ist KEIN (a) oder (na) Text in PB gedruckt

unit DefAn2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,dVorblatt,
  Typen, Calls,Sonstig,NetzIO,DateUtils, JvExButtons, JvBitBtn, JvExStdCtrls, JvEdit,
  Vcl.DBCtrls, Data.DB, JvDataSource, uAnalyseDB, JvDBCheckBox, JvExExtCtrls, JvExtComponent, JvPanel, JvExComCtrls, JvComCtrls, JvDBControls, Vcl.DBCGrids, JvDBImage, JvCombobox, JvDBCombobox, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, dAnalyseVorblatt;

type
  TAnalyseDef = class(TForm)
    Kuerzel: TEdit;
    LabBez1: TLabel;
    StatusZeile: TStatusBar;
    HelpButton: TSpeedButton;
    DrButton: TSpeedButton;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    TeilString: TStringGrid;
    Label1: TLabel;
    Kurztext: TEdit;
    Label2: TLabel;
    BeschreibungD: TEdit;
    Label3: TLabel;
    AnzahlWerte: TEdit;
    Label4: TLabel;
    Label5: TLabel;
    InlandAktivBox: TCheckBox;
    WerteDarstellung: TComboBox;
    ErgebnisDarstellung: TComboBox;
    ProbenscheinBox: TCheckBox;
    StrukturLabel: TLabel;
    StrukturPopupMenu: TPopupMenu;
    StrukturZuordnungverndern1: TMenuItem;
    AnzahlWertePopupMenu: TPopupMenu;
    FreigabePruefen: TMenuItem;
    Label7: TLabel;
    Dauer: TEdit;
    BeschreibungE: TEdit;
    Label12: TLabel;
    UnterauftragBox: TCheckBox;
    Label13: TLabel;
    LaborGruppe: TComboBox;
    EinwaageButton: TButton;
    UnterauftragnehmerButton: TButton;
    NotizenButton: TButton;
    Label16: TLabel;
    ProbenMenge: TEdit;
    AdditionalInfoBox: TCheckBox;
    SuchButton: TSpeedButton;
    AkkreditiertBox: TCheckBox;
    NurEingetrageneWerteBox: TCheckBox;
    Label6: TLabel;
    SpeedButton1: TSpeedButton;
    Button1: TButton;
    ImportButton: TSpeedButton;
    AlteNr: TLabel;
    PreisBox: TGroupBox;
    VK1: TEdit;
    Label9: TLabel;
    VK3: TEdit;
    Label11: TLabel;
    MaxRabatt: TEdit;
    Label14: TLabel;
    KostenGrid: TStringGrid;
    DauerTage: TEdit;
    Label8: TLabel;
    Label10: TLabel;
    StdUAuftragnehmer: TComboBox;
    Ruecksprache: TCheckBox;
    Label15: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    cbBGNichtaufAB: TCheckBox;
    Label20: TLabel;
    DauerTageMin: TEdit;
    Label21: TLabel;
    ProbenscheinEinzSpltBox: TCheckBox;
    chbPollenanalyse: TCheckBox;
    VK2: TEdit;
    Label22: TLabel;
    Label23: TLabel;
    edVk4: TEdit;
    edWirkstoff: TJvEdit;
    btnWirkstoff: TJvBitBtn;
    chbPflichtWS: TCheckBox;
    srcAnalyse: TJvDataSource;
    chbLetzteTermin: TDBCheckBox;
    edMaxwertTitel: TJvEdit;
    Label24: TLabel;
    Label25: TLabel;
    JvEdit1: TJvEdit;
    DBComboBox1: TDBComboBox;
    Label26: TLabel;
    JvDBCheckBox1: TJvDBCheckBox;
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPageControl1: TJvPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    srcVorblatt: TJvDataSource;
    JvPanel4: TJvPanel;
    JvPanel5: TJvPanel;
    imgVorblatt: TJvDBImage;
    btnVorblattZuweisen: TButton;
    pnLeft: TJvPanel;
    pnProbe: TJvPanel;
    btnVorblattEntfernen: TButton;
    srcGridVorblatt: TJvDataSource;
    JvDBCheckBox2: TJvDBCheckBox;
    JvDBCheckBox3: TJvDBCheckBox;
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode(var Data:AnalyseType);
    procedure Encode(var Data:AnalyseType);
    procedure Run(Nr:integer; NeuFlag:boolean);
    procedure Fertig(Sender: TObject);
    procedure Abbruch(Sender: TObject);
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure DrButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure ButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure AnzahlWerteExit(Sender: TObject);
    procedure StrukturLabelDblClick(Sender: TObject);
    procedure FreigabePruefenClick(Sender: TObject);
    procedure EinwaageButtonClick(Sender: TObject);
    procedure UnterauftragnehmerButtonClick(Sender: TObject);
    procedure NotizenButtonClick(Sender: TObject);
    procedure TeilStringDblClick(Sender: TObject);
    procedure TeilStringSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
    procedure SpeedButton1Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure ImportButtonClick(Sender: TObject);
    procedure UnterauftragBoxClick(Sender: TObject);
    procedure ProbenscheinBoxClick(Sender: TObject);
    procedure ProbenscheinEinzSpltBoxClick(Sender: TObject);
    procedure btnWirkstoffClick(Sender: TObject);
    procedure edWirkstoffExit(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure imgVorblattGetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
    procedure btnVorblattZuweisenClick(Sender: TObject);
    procedure srcVorblattDataChange(Sender: TObject; Field: TField);
    procedure btnVorblattEntfernenClick(Sender: TObject);
  private
    NetJobNr: Byte;
    MaxIn: Integer;
    InArr: InArrType;
    MerkHint: TNotifyEvent;
    snr: Integer;
    Merk: AnalyseType;
    MerkAnz: Integer;
    MerkNeuflag: Boolean;
    fFkWirkstoffID: Integer;
    fAnalyseWirkstoffID: Integer;
    fAnalyseDB: TAnalyseDB;
    fAnalyseVorblattDB: TAnalyseVorblattDB;
    procedure SetWirkstoff;
    procedure SelectWirkstoff(const aNameFilter: string = '');
    procedure OnAfterExit(var Msg : TMessage); message cOnAfterExit;
    procedure SpeicherAnalyseDB(aForceInsert: Boolean = false);
    procedure SpeicherWirkstoffDB;
  public
    Data: AnalyseType;
  end;


implementation

uses
  Druck1, Funktion, InText, Match, uWirkstoffAnalyse, uWirkstoffDocManager, uWirkstoffForm , uWirkstoff,
  Vcl.Imaging.pngimage , uVorblattManager, uVorblattForm, dDB;

{$R *.DFM}

{
*************************************************************************************************************************************************************************************************************************************************** TAnalyseDef ****************************************************************************************************************************************************************************************************************************************************
}
procedure TAnalyseDef.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  NetUnLock(fAnalyseart,snr,NetJobNr);
  Close;
end;

procedure TAnalyseDef.AnzahlWerteExit(Sender: TObject);
var i : integer;
begin
  i:=ValNr(AnzahlWerte.Text);
  if i>MaxPruefItems then exit;
  if i<=0 then exit;
  Data.AnzahlWerte:=i;
  TeilString.RowCount:=i+1;
  for i:=1 to TeilString.RowCount-1 do TeilString.Cells[0,i]:=Stri(i);
end;

procedure TAnalyseDef.btnVorblattEntfernenClick(Sender: TObject);
begin
  if not (fAnalyseDB.SelectQuery.State in [dsInsert,dsEdit])
  then fAnalyseDB.SelectQuery.Edit;

  fAnalyseDB.SelectQuery.FieldByName('VorblattRef').AsInteger := 0;

  if not (srcVorblatt.Dataset.State in [dsInsert,dsEdit])
  then srcVorblatt.Dataset.Edit;

  srcVorblatt.Dataset.FieldByName('VorblattImg').clear;

  Calls.MessageAllForms(cOnVorblaetterAuffrischen,
                        [] // aExcludeForms
                        );
end;

procedure TAnalyseDef.btnVorblattZuweisenClick(Sender: TObject);
begin
  TVorblattManager.StaticShowVorblatt(true, // aOkButtonVisible
                                      fAnalyseDB.SelectQuery.FieldByName('ID').AsInteger, // aAnalyseID
                                      fAnalyseDB.SelectQuery.FieldByName('VorblattRef').AsInteger, // ID -> AnalyseVorblatt_NM_Vorblatt_V
                                      true, // ShowModal
                                      Handle, // aCallerHandle
                                      Format('Vorblatt für "%s" auswählen',[Strip(Data.Oberbegriff)]),
                                      // aAfterOkClick
                                      procedure (aDataset: TDataset;aVorblattForm: TVorblattForm)
                                      var
                                        mImg: TMemoryStream;
                                      begin
                                        try
                                          if not (fAnalyseDB.SelectQuery.State in [dsInsert,dsEdit])
                                          then fAnalyseDB.SelectQuery.Edit;

                                          fAnalyseDB.SelectQuery.FieldByName('VorblattRef').AsInteger := aDataSet.FieldByName('ID').AsInteger;

                                          if not (srcVorblatt.Dataset.State in [dsInsert,dsEdit])
                                          then srcVorblatt.Dataset.Edit;

                                          mImg:= TMemoryStream.Create;
                                          try
                                            TBlobField(aDataSet.FieldByName('VorblattImg')).SaveToStream(mImg);
                                            TBlobField(srcVorblatt.Dataset.FieldByName('VorblattImg')).LoadFromStream(mImg);
                                            imgVorblatt.Visible := true;
                                          finally
                                            mImg.Free;
                                          end;
                                        finally
                                          aVorblattForm.Close;
                                        end;
                                      end
                                      );
end;

procedure TAnalyseDef.btnWirkstoffClick(Sender: TObject);
begin
  SelectWirkstoff();
end;

procedure TAnalyseDef.Button1Click(Sender: TObject);
var k,sn,control : integer;
    action : TCloseAction;
begin
  WinClr(gx('1197:Neue Version anlegen'));
  WinSet(gx('1198:Möchten Sie aus dieser Analysenart eine identische Kopie anlegen,'));
  WinSet(gx('1199:die Sie dann bearbeiten können ?'));
  WinShowIcon(3,3,control);
  if control<>0 then exit;

  k:=Data.Nummer;
  if Vali(Rights(Stri(k),2))>=99
    then begin ZurInfo(gx('1200:Es sind max. 99 Versionen möglich!')); exit; end;
  repeat
    k:=k+1; // einfach Version hochzählen, bis freie Nr gefunden
  until AnalyseVz.ReadInt(k)=0;
  InsertIntegerSatz(fAnalyseart,k,sn);
  if sn>0
    then
      if NetLock(fAnalyseart,sn,NetJobNr)
        then
          begin
            Data.Nummer:=k;
            Data.Deaktiviert:=0;
            WriteDatenSatz(fAnalyseart,sn,Data);
            AnalyseVz.InsertInt(k,sn);
            NetUnlock(fAnalyseart,sn,NetJobNr);
          end;
  self.JobAustragen(nil,action);
  self.JobEintragen(nil);
  self.Run(k,true);
end;

procedure TAnalyseDef.ButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DrButton
                 then
                   begin
                     StatusZeile.Panels.Items[1].Text:='';
                     Delay(0);
                     Print;
                   end;
             end;
   mbLeft  : begin
             end;
  end;
end;

procedure TAnalyseDef.Checkinput(Sender: TObject; Control:integer);
var i,AktIn : integer;
    Match : TMatchAuswahl;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
          if Sender=ErrButton then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else begin Abbruch(Sender); exit; end;
    3 : begin
          i:=InArr[AktIn].PageIndex;
          repeat
            AktIn:=AktIn+1;
          until (i<>InArr[AktIn].PageIndex) or (AktIn>MaxIn);
          if AktIn>MaxIn then AktIn:=1;
        end;
    9 : begin
          i:=InArr[AktIn].PageIndex;
          repeat
            AktIn:=AktIn-1;
          until (i<>InArr[AktIn].PageIndex) or (AktIn<=1);
          if AktIn=1 then AktIn:=MaxIn-1;
        end;
    1 : AktIn:=MaxIn-2;
    7 : AktIn:=1;
    208 : begin
            if Sender=TeilString
              then
                case TeilString.Col of
                 11 : begin
                        Application.CreateForm(TMatchAuswahl,Match);
                        Match.SuchStr:=TeilString.Cells[TeilString.Col,TeilString.Row];
                        Match.Init(13,0);  // Methodensuche
                        Match.ShowModal;
                        //Match.su
                        i:=Match.SuchNummer;
                        Match.Free;
                        if i>0
                          then TeilString.Cells[TeilString.Col,TeilString.Row]:=Stri(i);
                      end;
//MD 05.11.2012 Beginn
                 12 : begin
                        Application.CreateForm(TMatchAuswahl,Match);
                        Match.SuchStr:=TeilString.Cells[TeilString.Col,TeilString.Row];
                        Match.Init(13,0);  // Methodensuche
                        Match.ShowModal;
                        //Match.su
                        i:=Match.SuchNummer;
                        Match.Free;
                        if i>0
                          then TeilString.Cells[TeilString.Col,TeilString.Row]:=Stri(i);
                      end;
//MD 05.11.2012 Ende
                 13 : begin
                        Application.CreateForm(TMatchAuswahl,Match);
                        Match.SuchStr:=TeilString.Cells[TeilString.Col,TeilString.Row];
                        Match.Init(15,0);  // FixListe aussuchen
                        Match.ShowModal;
                        i:=Match.SuchNummer;
                        if i>0
                          then TeilString.Cells[TeilString.Col,TeilString.Row]:=Stri(i);
                        Match.Free;
                      end;
                 14 : begin
                        Application.CreateForm(TMatchAuswahl,Match);
                        Match.SuchStr:=TeilString.Cells[TeilString.Col,TeilString.Row];
                        Match.Init(16,0);  // VarListe aussuchen
                        Match.ShowModal;
                        i:=Match.SuchNummer;
                        if i>0
                          then TeilString.Cells[TeilString.Col,TeilString.Row]:=Stri(i);
                        Match.Free;
                      end;
                 15 : begin
                        Application.CreateForm(TMatchAuswahl,Match);
                        Match.SuchStr:=TeilString.Cells[TeilString.Col,TeilString.Row];
                        Match.Init(17,0);  // WerListe aussuchen
                        Match.ShowModal;
                        i:=Match.SuchNummer;
                        if i>0
                          then TeilString.Cells[TeilString.Col,TeilString.Row]:=Stri(i);
                        Match.Free;
                      end;
                end;
          end;
    210 : begin Fertig(Sender);  exit; end;
     27,
    220 : begin Abbruch(Sender); exit; end;
    216 : CheckJobChange(NetJobNr);
  end;
  if AktIn=0 then exit;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TAnalyseDef.Decode(var Data:AnalyseType);
var i,j : integer;
    st : string;
    //Struktur : StrukturType;
    LSatz : KundenType;
begin
  //GetStruktur(Data.StrukturKey,Struktur);
  MerkAnz:=Data.AnzahlWerte;
  if MerkAnz=0
    then
      begin
        TeilString.RowCount:=MaxPruefItems+1;
        AnzahlWerte.Text:='';    // noch offen, evtl. automatisch
      end
    else
      begin
        TeilString.RowCount:=MerkAnz+1;
        AnzahlWerte.Text:=Stri(MerkAnz);
      end;
  AlteNr.Caption:='alte Nr. '+Stri(Data.AlteNummer);
  AlteNr.Visible:=Data.AlteNummer>0;
  AnzahlWerte.Enabled:=false;
  if MerkNeuflag
    then AnzahlWerte.Enabled:=true;
  if AnzahlWerte.Enabled
    then TeilString.RowCount:=MaxPruefItems+1;  // alles offen lassen
  Kuerzel.Text:=Strip(Data.Oberbegriff);
  BeschreibungD.Text:=Strip(Data.LangtextD);
  BeschreibungE.Text:=Strip(Data.LangtextE);
  Kurztext.Text:=Strip(Data.Kurztext);
  InlandAktivBox.Checked:=(Data.Deaktiviert and 1)=0;    // 1=deakt. Inl
  Ruecksprache.Checked:=(Data.Deaktiviert and 2)>0;    // 2=mit Rücksprache     //MD 03.11.2011
  AdditionalInfoBox.Checked:=Data.AdditionalInfo=1;  // 16.02.08 für PDF - AI
  ProbenscheinBox.Checked:=Data.ProbenscheinMitSollwert>0;
  ProbenscheinEinzSpltBox.Checked:=Data.ProbenscheinGanzeZeile>0;               //XF 07.12.2015
  UnterauftragBox.Checked:=Data.Unterauftrag>0;
  AkkreditiertBox.Checked:=Data.Akkreditiert>0;
  cbBGnichtaufAB.Checked:=Data.BGnichtaufAB>0;                                  //MD 15.08.2012
  NurEingetrageneWerteBox.Checked:=Data.NurEingetrageneWerte>0;
  chbPollenanalyse.Checked := Data.POA_Erlaubt;
  SetWirkstoff();
  // MS 01.03.2021
  // Flag, ob eine Wirkstoff-Liste der Analyse in der Probe zugewiesen werden muss.
  chbPflichtWS.Checked := Data.WS_Pflicht;
  WerteDarstellung.Text:=Stri(Data.WerteDarstellung);
  Dauer.Text:=ZeitStri(Data.UntersuchungsDauer);
  DauerTage.Text:=Stri(Data.DauerTage);
  DauerTageMin.Text:=Stri(Data.DauerTageMin);                                   //XF 16.06.2014

  for i:=0 to WerteDarstellung.Items.Count-1 do
    if ValNr(WerteDarstellung.Items[i])=Data.WerteDarstellung
      then WerteDarstellung.Text:=WerteDarstellung.Items[i];
  ErgebnisDarstellung.Text:=Stri(Data.ErgebnisDarstellung);
  for i:=0 to ErgebnisDarstellung.Items.Count-1 do
    if ValNr(ErgebnisDarstellung.Items[i])=Data.ErgebnisDarstellung
      then ErgebnisDarstellung.Text:=ErgebnisDarstellung.Items[i];
  VK1.Text:=Rdms(Data.VkPreis[1]);
  VK2.Text:=Rdms(Data.VkPreis[2]);
  VK3.Text:=Rdms(Data.VkPreis[3]);
  // MS 18.12.2020
  edVk4.Text:=Rdms(Data.VkPreis[4]);
  MaxRabatt.Text:=Stri(Data.MaxRabatt); //MD 28.08.2012
  for i:=1 to 5 do
    begin
      KostenGrid.Cells[0,i]:=Stri(Data.Kostenstellen5[i].Kostenstelle);
      KostenGrid.Cells[1,i]:=Stri(Data.Kostenstellen5[i].Anteil);
    end;
  //PreislistenSel.Text:=Strip(Data.PreislisteSel);
  ProbenMenge.Text:=Stri(Data.ProbenMenge);
  Laborgruppe.Text:=Stri(Data.LaborGruppe);
  if Data.LaborGruppe>0
    then SuchIndexofBoxInt(LaborGruppe,Data.LaborGruppe)
    else Laborgruppe.Text:='';
  st:='';
  for i:=1 to 5 do
    if Data.StrukturKey[i]>='1'
      then
        begin
          if Length(st)>0 then st:=st+', ';
          st:=st+calls.GetStrukturStringAusKey(Data.StrukturKey[i]);
        end;
  StrukturLabel.Caption:=st;
  if (Length(BeschreibungD.Text)>0) or (Length(BeschreibungE.Text)>0)
    then ImportButton.Visible:=false;
  Label17.Caption:= DateTimeToStr(Data.Aenderungsdat) + ' ' + Data.AenderungWer;
  if data.NeuDat >= EncodeDateTime(2011,5,15,0,0,0,0)
    then Label19.Caption:= DateTimeToStr(Data.Neudat) + ' ' + Data.NeuWer
    else Label19.Caption:= DateTimeToStr(EncodeDateTime(2011,5,15,0,0,0,0));
  for i:=1 to TeilString.RowCount-1 do TeilString.Cells[0,i]:=Stri(i);
  for i:=1 to MerkAnz do
    begin
      for j:=1 to 7 do TeilString.Cells[j,i]:='';
      with Data.Teil[i] do
        if (Length(Strip(BezeichnungD))>0) or (FixListeNr>0)
          then
            begin
              TeilString.Cells[1,i]:=Strip(BezeichnungD);
              TeilString.Cells[2,i]:=Strip(BezeichnungE);
              TeilString.Cells[3,i]:=Strr(MinWertGruenV);
              TeilString.Cells[4,i]:=Strr(MaxWertGruenV);
              TeilString.Cells[5,i]:=Strr(MinWertGelbV);
              TeilString.Cells[6,i]:=Strr(MaxWertGelbV);
              TeilString.Cells[7,i]:=Strr(MaxWertNbV);
              TeilString.Cells[8,i]:=Strr(MaxWertNnV);
              TeilString.Cells[9,i]:=Strip(EinheitV);
              TeilString.Cells[10,i]:=Stri(dpV);
              TeilString.Cells[11,i]:=Stri(MethodeNr);
              TeilString.Cells[12,i]:=Stri(AltMethodeNr);
              if FixListeNr>0 then st:=Stri(FixListeNr) else st:='';
              TeilString.Cells[13,i]:=st;
              if VarListeNr>0 then st:=Stri(VarListeNr) else st:='';
              TeilString.Cells[14,i]:=st;
              if WerListeNr>0 then st:=Stri(WerListeNr) else st:='';
              TeilString.Cells[15,i]:=st;
              TeilString.Cells[16,i]:=Strip(Formel);
              if (IsBerechnet = 1) then                                          // XF 25.09.2017
                TeilString.Cells[17,i]:='ja'
              else
                TeilString.Cells[17,i]:='';
            end;
    end;
//MD 18.10.2011 Beginn
  if data.Unterauftrag > 0
    then
      begin
          GetLiefer(Data.StdUAuftrNehmer,LSatz);
          stdUAuftragnehmer.Text := Strip(LSatz.LKuerzel) + ' - ' + Stri(data.StdUAuftrNehmer);
          stdUAuftragnehmer.visible := True;
      end
    else
      begin
        stdUAuftragnehmer.visible := false;
        label10.Visible := false;
      end;

//MD 28.10.2011 Ende
end;

procedure TAnalyseDef.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TAnalyseDef.DrButtonClick(Sender: TObject);
var control : integer;
    Sofortdruck : boolean;
    Procedure Kopf(var Drucker: TDru; var seite: Integer);
    var s1,s2: aString;
        Tag, Mon, Jahr, hh, mm, ss, ms: Word;
        Bitmap: TBitmap;

    begin
      With Drucker do
        begin
          PrintNewpage;
          StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
          Seite:= Seite + 1;
          StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
          if FileExists(NormDirVz+'INTERTEK-LOGO.JPG') or //##
             FileExists(NormDirVz+'INTERTEK-LOGO.BMP')    //##
            then
              begin
                if FileExists(NormDirVz+'INTERTEK-LOGO.JPG')
                      then
                        begin
                          Bitmap:=GetJpegBitmap(NormDirVz+'INTERTEK-LOGO.JPG',0,0); // Grafik in Originalgröße aus JPG laden
                        end
                      else
                        begin
                          Bitmap:=TBitmap.Create;
                          Bitmap.LoadFromFile(NormDirVz+'INTERTEK-LOGO.BMP');
                        end;
                BildXYalternativ(3,2.2,Bitmap,1.85);
                Bitmap.Free;
              end;
          SetSchrift(45,0,0,'Arial');                //##
          SetStyle(1,0,0);
          PrintXYreal(59.5,2.9,Strip(ConvertDosToWin(LizLizenzName)));
          RahmenXY(1,6,85,8,1,0,0);
          RahmenXY(19,6,58,8,1,0,0);
          SetSchrift(80,0,0,'Arial');                //##
          PrintXYReal(8.5,5.75,gx('5627:F'));
          SetSchrift(40,0,0,'Arial');
          PrintXYReal(5,7.75,gx('5628:DE01.XXX'));
          PrintXYReal(27,6.5,gx('5622:Anlegen und Ändern von'));
          PrintXYreal(28.5,7.5,gx('5623:Analysearten in LaDIS'));
          DecodeDate(Date,jahr,mon,tag);
          s1:=Rights('0'+stri(tag),2)+'.'+
              Rights('0'+stri(mon),2)+'.'+
              Rights('0000'+stri(jahr),4);
          DecodeTime(Time,hh,mm,ss,ms);
          s2:=Rights('0'+stri(hh),2)+':'+
              Rights('0'+stri(mm),2);
          PrintXYReal(60,6.5,gx('5624:Druckdatum: ')+s1 + ' '+s2);
          PrintXYReal(60,7.5,gx('5625:Seite: ')+stri(seite));
          Printnr:= 12;
        end;
    end;
    procedure Einzelliste;
        var i : integer;
            Drucker : TDru;
            StrukSatz: StrukturType;
            st: astring;
            Stl: TStringList;
            Ergebnis : ErgebnisType;
            fs : TFilestream;
            Zusatz : ZusatzTextType;
            ParaFix: ParaFixtype;
            Seite: integer;
            LSatz: KundenType;
        begin
          Drucker:=TDru.Create();
          with Drucker,Data do
            begin
              Reset(0);
              Seite:=0;
              Kopf(Drucker, Seite);
              SetSchrift(40,0,0,'Arial');
              setStyle(1,0,0);
              Printxy(2,Printnr,gx('5568:Vorabinformationen'));
              SetStyle(0,0,0);
              Printnr:= Printnr+1;
              RahmenXY(1,Printnr,85,Printnr+2,1,0,0);
              RahmenXY(20,Printnr,40,Printnr+2,1,0,0);
              SetSchrift(35,0,0,'Arial');
              RahmenXY(2,Printnr+1,3,Printnr+1,1,0,0);
              PrintXY(6,Printnr+1,gx('5569:Neue Analysenart'));
              RahmenXY(22,Printnr+1,23,Printnr+1,1,0,0);
              PrintXY(25,Printnr+1,gx('5570:Neue Version'));
              RahmenXY(42,Printnr+1,43,Printnr+1,1,0,0);
              PrintXY(45,Printnr+1,gx('5571:Analysenart aus Kopie von Nr.: ________________'));

              Printnr:= Printnr + 4;
              SetSchrift(40,0,0,'Arial');
              setStyle(1,0,0);
              Printxy(2,Printnr,gx('5572:Allgemeine Angaben'));
              Printnr:= Printnr+1;
              RahmenXY(1,Printnr,85,Printnr+2,0,0,0);
              RahmenXY(25,Printnr,72,Printnr+2,0,0,0);
              SetSchrift(35,0,0,'Arial');
              PrintXY(2,Printnr,gx('5573:Feld'));
              PrintXY(26,Printnr,gx('5574:Inhalt'));
              PrintXY(74,Printnr,gx('5575:geprüft'));
              SetStyle(0,0,0);
              Printnr:=Printnr+1;
              RahmenXY(1,Printnr,85,Printnr,0,0,0);
              RahmenXY(25,Printnr,72,Printnr,0,0,0);
              //RahmenXY(73,Printnr,74,Printnr,1,0,0);
              PrintXY(2,Printnr,gx('5576:Labcode:'));
              PrintXY(26,Printnr,Stri(Nummer));
              Printnr:=Printnr+1;
              RahmenXY(1,Printnr,85,Printnr,0,0,0);
              RahmenXY(25,Printnr,72,Printnr,0,0,0);
              //RahmenXY(73,Printnr,74,Printnr,1,0,0);
              PrintXY(2,Printnr,gx('1165:Oberbegriff   : '));
              PrintXY(26,Printnr,Oberbegriff);
              Printnr:=Printnr+1;
              RahmenXY(1,Printnr,85,Printnr,0,0,0);
              RahmenXY(25,Printnr,72,Printnr,0,0,0);
              //RahmenXY(73,Printnr,74,Printnr,1,0,0);
              PrintXY(2,Printnr,gx('5577:Kurztext:'));
              PrintXY(26,Printnr,Kurztext);
              Printnr:=Printnr+1;
              RahmenXY(1,Printnr,85,Printnr,0,0,0);
              RahmenXY(25,Printnr,72,Printnr,0,0,0);
              //RahmenXY(73,Printnr,74,Printnr,0,0,0);
              PrintXY(2,Printnr,gx('1166:Beschreibung D: '));
              if Length(Strip(LangtextD))>60
                then
                  begin
                    SetSchrift(36,0,0,'');
                    PrintXY(26,Printnr,Strip(LangtextD));
                    SetSchrift(40,0,0,'');
                  end
                else PrintXY(26,Printnr,Strip(LangtextD));
              Printnr:=Printnr+1;
              RahmenXY(1,Printnr,85,Printnr,0,0,0);
              RahmenXY(25,Printnr,72,Printnr,0,0,0);
              //RahmenXY(73,Printnr,74,Printnr,0,0,0);
              PrintXY(2,Printnr,gx('1167:Beschreibung E: '));
              if Length(Strip(LangtextD))>60
                then
                  begin
                    SetSchrift(36,0,0,'');
                    PrintXY(26,Printnr,Strip(LangtextE));
                    SetSchrift(40,0,0,'');
                  end
                else PrintXY(26,Printnr,Strip(LangtextE));
              Printnr:=Printnr+1;

              for i := 1 to 5 do
                begin
                 st:=calls.GetStrukturStringAusKey(StrukturKey[i]);
                 GetStruktur(StrukturKey[i],StrukSatz);
                 RahmenXY(1,Printnr,85,Printnr,1,0,0);
                 RahmenXY(25,Printnr,72,Printnr,1,0,0);
                 //RahmenXY(73,Printnr,74,Printnr,1,0,0);
                 PrintXY(2,Printnr,stri(i) + gx('5578:. Struktur:'));
                 if length(strip(st)) > 0 then PrintXY(26,Printnr,st + ' = ' + StrukSatz.Kuerzel)
                                          else PrintXY(74,Printnr,'------------');
                 Printnr:=Printnr+1;
                end;

              Printnr:= Printnr +1;

              SetSchrift(40,0,0,'Arial');
              setStyle(1,0,0);
              Printxy(2,Printnr,gx('5579:Parameter und parameterbezogene Angaben (Tabelle 1)'));
              Printnr:= Printnr+1;
              RahmenXY(1,Printnr,85,Printnr+1,0,0,0);
//              RahmenXY(5,Printnr,30,Printnr+1,0,0,0);
//              RahmenXY(37,Printnr,44,Printnr+1,0,0,0);
//              RahmenXY(51,Printnr,58,Printnr+1,0,0,0);
//              RahmenXY(65,Printnr,70,Printnr+1,0,0,0);
//              RahmenXY(81,Printnr,85,Printnr+1,0,0,0);
              PrintXY(2,PrintNr+1,gx('1168:lfd'));
              PrintXY(6,PrintNr+1,gx('1169:Bezeichnung'));
              PrintXY(35,PrintNr,gx('1170:grün'));
              PrintXY(32,PrintNr+1,gx('1171:von'));
              PrintXY(38,PrintNr+1,gx('1172:bis'));
              PrintXY(50,PrintNr,gx('1173:gelb'));
              PrintXY(47,PrintNr+1,gx('1174:von'));
              PrintXY(54,PrintNr+1,gx('1175:bis'));
              PrintXY(61,PrintNr+1,gx('1176:n.n.'));
              PrintXY(67,PrintNr+1,gx('1177:n.b.'));
              PrintXY(73,PrintNr+1,gx('1178:Einheit'));
              PrintXY(82,PrintNr+1,gx('5580:dp'));

              Printnr:= Printnr + 2;

              SetSchrift(32,0,0,'');
              for i:=1 to Anzahlwerte do                                        //MD 27.11.2012 nur bis "Anzahl Werte" drucken
                with Teil[i] do
                if Length(Strip(BezeichnungD))>0
                  then
                    begin
                      if FixListeNr > 0
                        then
                          Begin
                            OpenParaFix(FixListeNr,fs);
                            LoadParaFix(i,ParaFix,fs);
                            if Length(Strip(ParaFix.TextD))>0
                              then
                                begin
                                  PrintXY(2,PrintNr,Stri(i));
                                  PrintXY(6,PrintNr,Strip(ParaFix.TextD));
                                  PrintXY(32,PrintNr,Strr(ParaFix.Vorgaben.MinWertGruen));
                                  PrintXY(39,PrintNr,Strr(ParaFix.Vorgaben.MaxWertGruen));
                                  PrintXY(47,PrintNr,Strr(ParaFix.Vorgaben.MinWertGelb));
                                  PrintXY(53,PrintNr,Strr(ParaFix.Vorgaben.MaxWertGelb));
                                  PrintXY(62,PrintNr,Strr(ParaFix.Vorgaben.MaxWertNn));
                                  PrintXY(68,PrintNr,Strr(ParaFix.Vorgaben.MaxWertNb));
                                  PrintXY(73,PrintNr,Strip(ParaFix.Vorgaben.Einheit));
                                  PrintXY(82,PrintNr,Stri(ParaFix.Vorgaben.dp));
                                  RahmenXY(1,Printnr,85,Printnr,0,0,0);
                                  RahmenXY(5,Printnr,30,Printnr,0,0,0);
                                  RahmenXY(37,Printnr,44,Printnr,0,0,0);
                                  RahmenXY(51,Printnr,58,Printnr,0,0,0);
                                  RahmenXY(65,Printnr,70,Printnr,0,0,0);
                                  RahmenXY(81,Printnr,85,Printnr,0,0,0);
                                  Printnr:=PrintNr+1;
                                end;
                            fs.Free;
                          end
                        else
                          Begin
                            PrintXY(2,PrintNr,Stri(i));
                            PrintXY(6,PrintNr,Strip(BezeichnungD));
                            PrintXY(32,PrintNr,Strr(Teil[i].MinWertGruenV));
                            PrintXY(39,PrintNr,Strr(Teil[i].MaxWertGruenV));
                            PrintXY(47,PrintNr,Strr(Teil[i].MinWertGelbV));
                            PrintXY(53,PrintNr,Strr(Teil[i].MaxWertGelbV));
                            PrintXY(62,PrintNr,Strr(Teil[i].MaxWertNnV));
                            PrintXY(68,PrintNr,Strr(Teil[i].MaxWertNbV));
                            PrintXY(73,PrintNr,Strip(Teil[i].EinheitV));
                            PrintXY(82,PrintNr,Stri(Teil[i].dpV));
                            RahmenXY(1,Printnr,85,Printnr,0,0,0);
                            RahmenXY(5,Printnr,30,Printnr,0,0,0);
                            RahmenXY(37,Printnr,44,Printnr,0,0,0);
                            RahmenXY(51,Printnr,58,Printnr,0,0,0);
                            RahmenXY(65,Printnr,70,Printnr,0,0,0);
                            RahmenXY(81,Printnr,85,Printnr,0,0,0);
                            Printnr:=PrintNr+1;
                          End;
                      if (Drucker.PrintNr>60) and (Length(Strip(Teil[i+1].BezeichnungD))>0)
                        then
                          begin
                            Kopf(Drucker,Seite);
                            RahmenXY(1,Printnr,85,Printnr+1,0,0,0);
                            PrintXY(2,PrintNr+1,gx('1168:lfd'));
                            PrintXY(6,PrintNr+1,gx('1169:Bezeichnung'));
                            PrintXY(35,PrintNr,gx('1170:grün'));
                            PrintXY(32,PrintNr+1,gx('1171:von'));
                            PrintXY(38,PrintNr+1,gx('1172:bis'));
                            PrintXY(50,PrintNr,gx('1173:gelb'));
                            PrintXY(47,PrintNr+1,gx('1174:von'));
                            PrintXY(54,PrintNr+1,gx('1175:bis'));
                            PrintXY(61,PrintNr+1,gx('1176:n.n.'));
                            PrintXY(67,PrintNr+1,gx('1177:n.b.'));
                            PrintXY(73,PrintNr+1,gx('1178:Einheit'));
                            PrintXY(82,PrintNr+1,gx('5580:dp'));

                            Printnr:= Printnr + 2;
                            SetSchrift(32,0,0,'');
                          end;
                    End;
             if Drucker.PrintNr>60
                then
                  begin
                    Kopf(Drucker, Seite);
                  end
                else
                  begin
                    Printnr:= Printnr +1;
                  end;

            SetSchrift(40,0,0,'Arial');
            setStyle(1,0,0);
            Printxy(2,Printnr,gx('5581:Parameter und parameterbezogene Angaben (Tabelle 2)'));
            Printnr:= Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(5,Printnr,37,Printnr,0,0,0);
            RahmenXY(48,Printnr,58,Printnr,0,0,0);
            RahmenXY(68,Printnr,78,Printnr,0,0,0);
            //RahmenXY(65,Printnr,70,Printnr+1,0,0,0);
            //RahmenXY(81,Printnr,85,Printnr+1,0,0,0);
            PrintXY(2,PrintNr,gx('1168:lfd'));
            PrintXY(6,PrintNr,gx('5582:Bezeichnung E'));
            PrintXY(38,PrintNr,gx('5583:Methode'));
            PrintXY(49,PrintNr,gx('5584:Fix-Liste'));
            PrintXY(60,PrintNr,gx('5585:Var-Liste'));
            PrintXY(69,PrintNr,gx('5586:W-Liste'));
            PrintXY(79,PrintNr,gx('5587:Format'));

            Printnr:= Printnr + 1;

            SetSchrift(32,0,0,'');
            for i:=1 to MaxPruefItems do
              with Teil[i] do
              if Length(Strip(BezeichnungD))>0
                then
                  begin
                    if FixListeNr > 0
                      then
                        Begin
                          OpenParaFix(FixListeNr,fs);
                          LoadParaFix(i,ParaFix,fs);
                          if Length(Strip(ParaFix.TextD))>0
                            then
                              begin
                                PrintXYR(2,PrintNr,Stri(i));
                                PrintXY(6,-1,Strip(ParaFix.TextE));
                                if ParaFix.Methode > 0 then PrintXY(39,Printnr,Stri(ParaFix.Methode));
                                if Teil[i].FixListeNr > 0 then PrintXY(49,Printnr,Stri(Teil[i].FixListeNr));
                                if Teil[i].VarListeNr > 0 then PrintXY(60,Printnr,Stri(Teil[i].VarListeNr));
                                if Teil[i].WerListeNr > 0 then PrintXY(69,Printnr,Stri(Teil[i].WerListeNr));
                                PrintXY(79,Printnr,Teil[i].Formel);
                                RahmenXY(1,Printnr,85,Printnr,0,0,0);
                                RahmenXY(5,Printnr,37,Printnr,0,0,0);
                                RahmenXY(48,Printnr,58,Printnr,0,0,0);
                                RahmenXY(68,Printnr,78,Printnr,0,0,0);
                                Printnr:=PrintNr+1;
                              end;
                          fs.Free;
                        end
                      else
                        Begin
                          PrintXYR(2,PrintNr,Stri(i));
                          PrintXY(6,PrintNr,Strip(BezeichnungE));
                          if Teil[i].MethodeNr > 0 then PrintXY(39,Printnr,Stri(Teil[i].MethodeNr));
                          if Teil[i].FixListeNr > 0 then PrintXY(49,Printnr,Stri(Teil[i].FixListeNr));
                          if Teil[i].VarListeNr > 0 then PrintXY(60,Printnr,Stri(Teil[i].VarListeNr));
                          if Teil[i].WerListeNr > 0 then PrintXY(69,Printnr,Stri(Teil[i].WerListeNr));
                          PrintXY(79,Printnr,Teil[i].Formel);
                          RahmenXY(1,Printnr,85,Printnr,0,0,0);
                          RahmenXY(5,Printnr,37,Printnr,0,0,0);
                          RahmenXY(48,Printnr,58,Printnr,0,0,0);
                          RahmenXY(68,Printnr,78,Printnr,0,0,0);
                          Printnr:=PrintNr+1;
                        End;
                    if (Drucker.PrintNr>60) and (Length(Strip(Teil[i+1].BezeichnungD))>0)
                      then
                        begin
                          Kopf(Drucker,Seite);
                          RahmenXY(1,Printnr,85,Printnr,0,0,0);
                          RahmenXY(5,Printnr,37,Printnr,0,0,0);
                          RahmenXY(48,Printnr,58,Printnr,0,0,0);
                          RahmenXY(68,Printnr,78,Printnr,0,0,0);
                          //RahmenXY(65,Printnr,70,Printnr+1,0,0,0);
                          //RahmenXY(81,Printnr,85,Printnr+1,0,0,0);
                          PrintXY(2,PrintNr,gx('1168:lfd'));
                          PrintXY(6,PrintNr,gx('5582:Bezeichnung E'));
                          PrintXY(38,PrintNr,gx('5583:Methode'));
                          PrintXY(49,PrintNr,gx('5584:Fix-Liste'));
                          PrintXY(60,PrintNr,gx('5585:Var-Liste'));
                          PrintXY(69,PrintNr,gx('5586:W-Liste'));
                          PrintXY(79,PrintNr,gx('5587:Format'));
                          SetSchrift(32,0,0,'');
                          Printnr:=Printnr + 1;
                        end;
                  end;
            if Drucker.PrintNr>50
              then
                begin
                  Kopf(Drucker, Seite);
                end
              else
                begin
                  Printnr:= Printnr +1;
                end;

            SetSchrift(40,0,0,'Arial');
            setStyle(1,0,0);
            Printxy(2,Printnr,gx('5588:Weitere technische Angaben'));
            Printnr:= Printnr+1;
            RahmenXY(1,Printnr,85,Printnr+2,0,0,0);
            RahmenXY(26,Printnr,72,Printnr+2,0,0,0);
            SetSchrift(35,0,0,'Arial');
            //PrintXY(2,Printnr,'Feld');
            //PrintXY(26,Printnr,'Inhalt');
            PrintXY(74,Printnr,gx('5575:geprüft'));
            SetStyle(0,0,0);
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5589:Nummer des Datensatzes'));
            PrintXY(27,Printnr,Stri(snr));                                      //<- snr ist übergordnet definiert
            PrintXY(74,Printnr,'------------');
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5558:neu angelegt'));
            if NeuDat >= EncodeDateTime(2011,5,15,0,0,0,0)
              then PrintXY(27,Printnr,DateTimeToStr(Neudat) + NeuWer)
              else PrintXY(27,Printnr,DateTimeToStr(EncodeDateTime(2011,5,15,0,0,0,0)));
            PrintXY(74,Printnr,'------------');
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('1163:letzte Änderung : '));
            if Length(strip(AenderungWer)) > 0
              then PrintXY(27,Printnr,DateTimeToStr(Aenderungsdat) + AenderungWer)
              else PrintXY(27,Printnr,DateTimeToStr(Aenderungsdat));
            PrintXY(74,Printnr,'------------');
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5590:Aktiviert'));
            if (deaktiviert and 1) = 0
              then PrintXY(27,Printnr,gx('5591:Ja'))
              else PrintXY(27,Printnr,gx('5592:Nein'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5593:Angebot nur nach Rücksprache'));
            if (deaktiviert and 2) > 0
              then PrintXY(27,Printnr,gx('5591:Ja'))
              else PrintXY(27,Printnr,gx('5592:Nein'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5594:als AI drucken'));
            if AdditionalInfo > 0
              then PrintXY(27,Printnr,gx('5591:Ja'))
              else PrintXY(27,Printnr,gx('5592:Nein'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5595:Akkreditiert, wenn Meth. acc.'));
            if Akkreditiert > 0
              then PrintXY(27,Printnr,gx('5591:Ja'))
              else PrintXY(27,Printnr,gx('5592:Nein'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5596:Min/Max/Soll auf Probenschein'));
            if ProbenscheinMitSollwert > 0
              then PrintXY(27,Printnr,gx('5591:Ja'))
              else PrintXY(27,Printnr,gx('5592:Nein'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5597:Unterauftragsvergabe'));
            if Unterauftrag > 0
              then
                begin
                  GetLiefer(StdUAuftrNehmer,LSatz);
                  PrintXY(27,Printnr,gx('5591:Ja'));
                  PrintXY(30,Printnr,gx('5598:Unterauftragnehmer: ')+ Stri(StdUAuftrNehmer) + ' - ' + LSatz.LKuerzel);
                end
              else PrintXY(27,Printnr,gx('5592:Nein'));
            Printnr:=Printnr+1;
            Stl:=TStringList.Create;
            GetStlFromBuffer(Unterauftragnehmer,SizeOf(Unterauftragnehmer),Stl);
            PrintXY(2,Printnr,gx('5599:Infos zum Unterauftragnehmer:'));
            for I := 0 to Stl.Count-1 do PrintXY(27,Printnr+I,Strip(Stl[i]));
            if Stl.Count = 0
              then
                begin
                  RahmenXY(1,Printnr,85,Printnr,0,0,0);
                  RahmenXY(26,Printnr,72,Printnr,0,0,0);
                end
              else
                begin
                  RahmenXY(1,Printnr,85,Printnr+Stl.Count-1,0,0,0);
                  RahmenXY(26,Printnr,72,Printnr+Stl.Count-1,0,0,0);
                end;
            Stl.Free;
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5600:Nur eingetragene Werte drucken'));
            if NurEingetrageneWerte > 0
              then PrintXY(27,Printnr,gx('5591:Ja'))
              else PrintXY(27,Printnr,gx('5592:Nein'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5601:Wertedarstellung'));
            case WerteDarstellung of
              0: PrintXY(27,Printnr,gx('1153:0=keine Darstellung'));
              1: PrintXY(27,Printnr,gx('1154:1=Ergebnis, Einheit, Methode'));
              2: PrintXY(27,Printnr,gx('1155:2=Ergebnistext, Ergebnis, Einheit, Methode'));
              3: PrintXY(27,Printnr,gx('1156:3=Ergebnis, Methode'));
              4: PrintXY(27,Printnr,gx('1157:4=Pharma-Darstellung (mit Sollwerten)'));
              5: PrintXY(27,Printnr,gx('5424:5=Zusammenfassende Beurteilung'));
              6: PrintXY(27,Printnr,gx('5430:6=Ergebnistext, Ergebnis, Methode'));
            end;
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5602:Ergebnisdarstellung'));
            for i:=1 to fFilesize(fErgebnis)-1 do
              begin
                LoadErgebnis(i,Ergebnis);
                if (Ergebnis.Nummer = Ergebnisdarstellung)
                  then PrintXY(27,Printnr,Stri(Ergebnisdarstellung) + '=' + Strip(Ergebnis.Kuerzel));
              end;
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5603:Dauer der Untersuchung'));
            //XF 16.06.2014. Beginn. Komment folgende & ersetz durch die andere
            //PrintXY(27,Printnr,Stri(DauerTage) + gx('5604: Tage'));
            PrintXY(27,Printnr,Stri(DauerTage) + gx('5604: Tage') + gx('5778:    Minimum:') + Stri(DauerTageMin));
            //XF 16.06.2014 Ende
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5605:Laborbereich'));
            OpenZusatz(3,fs);
            if fs<>nil
              then
                begin
                  for i:=1 to (fs.Size div Sizeof(Zusatz))-1 do
                    begin
                      fs.Position:=i*Sizeof(Zusatz);
                      fs.Read(Zusatz,Sizeof(Zusatz));
                      if (Zusatz.Nummer=Laborgruppe)
                        then PrintXY(27,Printnr,Stri(Laborgruppe) + '=' + GetStringAbschnitt(Strip(Zusatz.TextD),0));
                    end;
                  fs.Free;
                end;
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5605:benötigte Probenmenge'));
            PrintXY(27,Printnr,Stri(ProbenMenge) + ' g');
            Printnr:=Printnr+1;
            Stl:=TStringList.Create;
            GetStlFromBuffer(Einwaage,SizeOf(Einwaage),Stl);
            PrintXY(2,Printnr,gx('5606:Infos für Probenvorbereitung:'));
            for I := 0 to Stl.Count-1 do PrintXY(27,Printnr+I,Strip(Stl[i]));
            if Stl.Count = 0
              then
                begin
                  RahmenXY(1,Printnr,85,Printnr,0,0,0);
                  RahmenXY(26,Printnr,72,Printnr,0,0,0);
                end
              else
                begin
                  RahmenXY(1,Printnr,85,Printnr+Stl.Count-1,0,0,0);
                  RahmenXY(26,Printnr,72,Printnr+Stl.Count-1,0,0,0);
                end;
            Stl.Free;
            Printnr:=Printnr+1;
            Stl:=TStringList.Create;
            GetStlFromBuffer(Notizen,SizeOf(Notizen),Stl);
            PrintXY(2,Printnr,gx('5608:Notizen:'));
            for I := 0 to Stl.Count-1 do PrintXY(27,Printnr+I,Strip(Stl[i]));
            if Stl.Count = 0
              then
                begin
                  RahmenXY(1,Printnr,85,Printnr,0,0,0);
                  RahmenXY(26,Printnr,72,Printnr,0,0,0);
                end
              else
                begin
                  RahmenXY(1,Printnr,85,Printnr+Stl.Count-1,0,0,0);
                  RahmenXY(26,Printnr,72,Printnr+Stl.Count-1,0,0,0);
                end;
            Stl.Free;
            Printnr:=printnr+1;

            if Drucker.PrintNr>60
              then
                begin
                  Kopf(Drucker, Seite);
                end
              else
                begin
                  Printnr:= Printnr +2;
                end;

            SetSchrift(40,0,0,'Arial');
            setStyle(1,0,0);
            Printxy(2,Printnr,gx('5609:Kaufmännische Angaben'));
            Printnr:= Printnr+1;
            RahmenXY(1,Printnr,85,Printnr+2,0,0,0);
            RahmenXY(26,Printnr,72,Printnr+2,0,0,0);
            SetSchrift(35,0,0,'Arial');
            //PrintXY(2,Printnr,'Feld');
            //PrintXY(26,Printnr,'Inhalt');
            PrintXY(74,Printnr,gx('5575:geprüft'));
            SetStyle(0,0,0);
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5610:Listenpreis'));
            PrintXY(27,Printnr,Rdms(VkPreis[1]) + gx('5611: EUR'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5612:Sonderpreis'));
            PrintXY(27,Printnr,Rdms(VkPreis[3]) + gx('5611: EUR'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,'Preiskategorie 2');
            PrintXY(27,Printnr,Rdms(VkPreis[2]) + gx('5611: EUR'));
            Printnr:=Printnr+1;
            RahmenXY(1,Printnr,85,Printnr,0,0,0);
            RahmenXY(26,Printnr,72,Printnr,0,0,0);
            PrintXY(2,Printnr,gx('5613:max. Rabatt'));
            PrintXY(27,Printnr,Stri(MaxRabatt) + gx('5614: % (255 = kein Rabatt bei Unterauftrag)'));      //MD 28.08.2012
            for i := 1 to 5 do
                begin
                  if Kostenstellen5[i].Kostenstelle > 0
                    then
                      begin
                        Printnr:=Printnr+1;
                        RahmenXY(1,Printnr,85,Printnr,0,0,0);
                        RahmenXY(26,Printnr,72,Printnr,0,0,0);
                        PrintXY(2,Printnr,Stri(i)+gx('5615:. Kostenstelle'));
                        PrintXY(27,Printnr,Stri(Kostenstellen5[i].Kostenstelle) + gx('5615: Anteil : ') + Stri(kostenstellen5[i].Anteil));
                      end;
                end;

// Unterschriftenblock hier
            if Drucker.PrintNr>55
              then
                begin
                  Kopf(Drucker, Seite);
                end
              else
                begin
                  Printnr:= Printnr +2;
                end;

            SetSchrift(40,0,0,'Arial');
            setStyle(1,0,0);
            Printxy(2,Printnr,gx('5617:Unterschriften'));
            Printnr:= Printnr+3;
//            RahmenXY(1,Printnr,85,Printnr+2,0,0,0);
//            RahmenXY(26,Printnr,72,Printnr+2,0,0,0);
            SetSchrift(35,0,0,'Arial');
            PrintXY(2,Printnr,gx('5618:Erstellt (PL):'));
            PrintXY(25,Printnr,'________________________________________________');
            Printnr:=Printnr+1;
            PrintXY(25,Printnr,gx('5621:(Datum, Unterschrift)'));
            Printnr:=Printnr+3;
            PrintXY(2,Printnr,gx('5619:Geprüft (LL):'));
            PrintXY(25,Printnr,'________________________________________________');
            Printnr:=Printnr+1;
            PrintXY(25,Printnr,gx('5621:(Datum, Unterschrift)'));
            Printnr:=Printnr+3;
            PrintXY(2,Printnr,gx('5620:Geprüft und aktiviert (CS):'));
            PrintXY(25,Printnr,'________________________________________________');
            Printnr:=Printnr+1;
            PrintXY(25,Printnr,gx('5621:(Datum, Unterschrift)'));

          end;
          if Sofortdruck
            then Drucker.Print
            else Drucker.Preview;
          Drucker.Free;
        end;
begin
  SofortDruck:=false;
  if Sender=OkButton
    then
      begin
        WinClr(gx('1181:Datensatz dokumentieren'));
        WinSet(gx('1182:Dieser Datensatz sollte nun zur Dokumentation'));
        WinSet(gx('1183:ausgedruckt werden. Klicken Sie auf OK, um den'));
        WinSet(gx('1184:soeben eingegebenen Datensatz auf dem Standarddrucker'));
        WinSet(gx('1185:auszugeben.'));
        WinShowIcon(2,3,control);
        if control<>0 then exit;
      end;
  Einzelliste;
end;

procedure TAnalyseDef.edWirkstoffExit(Sender: TObject);
begin
  PostMessage(Handle, cOnAfterExit, 0,0);
end;

procedure TAnalyseDef.EinwaageButtonClick(Sender: TObject);
var InFeld : TInputTextfeld;
    Stl : TStringlist;
begin
  if CheckZugriffT(111)=false then exit;
  SaveButton.Click;
  Stl:=TStringlist.Create;
  Application.CreateForm(TInputTextfeld,InFeld);
  InFeld.SetGroesse(500,150,gx('1190:Einwaage-Text eingeben'),gx('1191:Tragen Sie hier die Einwaage-Vorschrift ein:'));
  GetStlFromBuffer(Data.Einwaage,Sizeof(Data.Einwaage),Stl);
  InFeld.Memo1.Lines.Clear;
  InFeld.Memo1.Lines.AddStrings(Stl);
  InFeld.Memo1.MaxLength:=Sizeof(Data.Einwaage);
  Stl.Free;
  InFeld.ActiveControl:=InFeld.Memo1;
  InFeld.ShowModal;
  if InFeld.EndeCode=0
    then
      begin
        //LoadAll;
        Stl:=TStringlist.Create;
        Stl.AddStrings(InFeld.Memo1.Lines);
        SetStlToBuffer(Data.Einwaage,Sizeof(Data.Einwaage),Stl);
        Stl.Free;
        //SaveAll;
      end;
  InFeld.Free;
//  ZurInfo('noch nicht fertig');
end;

procedure TAnalyseDef.Encode(var Data:AnalyseType);
var i,j : integer;
    st : string;
begin
  j:=ValNr(AnzahlWerte.Text);
  if AnzahlWerte.Enabled then j:=0;
  if j=0
    then
      for i:=1 to TeilString.RowCount-1 do
        if (Length(Strip(TeilString.Cells[1,i]))>0) or (ValNr(TeilString.Cells[13,i])>0) //MD 05.11.2012
          then j:=i;
  if AnzahlWerte.Enabled
    then
      begin
        if ValNr(AnzahlWerte.Text)>j then j:=ValNr(AnzahlWerte.Text);
        Data.AnzahlWerte:=j;  // nur ändern, falls "offen"
      end;
  SetStr(Kuerzel.Text,Data.Oberbegriff,Sizeof(Data.Oberbegriff));
  SetStr(Kurztext.Text,Data.Kurztext,Sizeof(Data.Kurztext));
  SetStr(BeschreibungD.Text,Data.LangtextD,Sizeof(Data.LangtextD));
  SetStr(BeschreibungE.Text,Data.LangtextE,Sizeof(Data.LangtextE));
  Data.Deaktiviert:=0;
  if InlandAktivBox.Checked=false then Data.Deaktiviert:=Data.Deaktiviert or 1;
  if Ruecksprache.Checked then Data.Deaktiviert:=Data.Deaktiviert or 2;         //MD 03.11.2011
  Data.AdditionalInfo:=0;
  if AdditionalInfoBox.Checked then Data.AdditionalInfo:=1;
  Data.ProbenscheinMitSollwert:=0;
  if ProbenscheinBox.Checked then Data.ProbenscheinMitSollwert:=1;
  //
  Data.ProbenscheinGanzeZeile:=0;                                               //XF 07.12.2015
  if ProbenscheinEinzSpltBox.Checked then Data.ProbenscheinGanzeZeile:=1;       //XF 07.12.2015
  //
  Data.Unterauftrag:=0;
  if UnterauftragBox.Checked then Data.Unterauftrag:=1;
  Data.Akkreditiert:=0;
  if AkkreditiertBox.Checked then Data.Akkreditiert:=1;
  Data.NurEingetrageneWerte:=0;
  if NurEingetrageneWerteBox.Checked then Data.NurEingetrageneWerte:=1;
  if cbBGnichtaufAB.Checked then Data.BGnichtaufAB:=1;                          //MD 15.08.2012

  Data.POA_Erlaubt := chbPollenanalyse.Checked;
  Data.WerteDarstellung:=ValNr(WerteDarstellung.Text);
  Data.ErgebnisDarstellung:=ValNr(ErgebnisDarstellung.Text);
  Data.UntersuchungsDauer:=ZeitVali(Dauer.Text);
  Data.DauerTage:=ValNr(DauerTage.Text);
  Data.DauerTageMin:=ValNr(DauerTageMin.Text);                                  //XF 16.06.2014
  Data.VkPreis[1]:=Valr(VK1.Text);
  //Data.VkPreis[2]:=0; //Valr(VK2.Text);
  Data.VkPreis[2]:=Valr(VK2.Text);                                              //XF 16.05.2019
  Data.VkPreis[3]:=Valr(VK3.Text);
  // MS 18.12.2020
  Data.VkPreis[4]:= ValR(edVk4.Text);
  // MS 01.03.2021
  Data.WS_Pflicht := chbPflichtWS.Checked;

  Data.MaxRabatt:=Vali(MaxRabatt.Text);                                         //MD 28.08.2012
  Data.ProbenMenge:=Vali(ProbenMenge.Text);
  st:='';
{  for i:=1 to 26 do
    if (Pos(Chr(64+i),PreislistenSel.Text)>0) or (Pos(Chr(96+i),PreislistenSel.Text)>0)
      then st:=st+Chr(64+i);
  SetStr(st,Data.PreislisteSel,Sizeof(Data.PreislisteSel)); // sortiert aufbereitet}
  for i:=1 to 5 do
    begin
      Data.Kostenstellen5[i].Kostenstelle:=ValNr(KostenGrid.Cells[0,i]);
      Data.Kostenstellen5[i].Anteil:=ValNr(KostenGrid.Cells[1,i]);
    end;
  Data.LaborGruppe:=ValNr(Laborgruppe.Text);
  for i:=1 to Data.AnzahlWerte do
    begin
      st:=Strip(TeilString.Cells[1,i]);
      if (Length(st)>0) or (ValNr(TeilString.Cells[13,i])>0)  // Text oder FixListe    //MD 05.11.2012
        then
          begin
            SetStr(st,Data.Teil[i].BezeichnungD,Sizeof(Data.Teil[i].BezeichnungD));
            st:=Strip(TeilString.Cells[2,i]);
            if Length(st)=0 then st:=Strip(TeilString.Cells[1,i]);
            SetStr(st,Data.Teil[i].BezeichnungE,Sizeof(Data.Teil[i].BezeichnungE));
            Data.Teil[i].MinWertGruenV:=Valr(TeilString.Cells[3,i]);
            Data.Teil[i].MaxWertGruenV:=Valr(TeilString.Cells[4,i]);
            Data.Teil[i].MinWertGelbV:=Valr(TeilString.Cells[5,i]);
            Data.Teil[i].MaxWertGelbV:=Valr(TeilString.Cells[6,i]);
            Data.Teil[i].MaxWertNbV:=Valr(TeilString.Cells[7,i]);
            Data.Teil[i].MaxWertNnV:=Valr(TeilString.Cells[8,i]);
            SetStr(Strip(TeilString.Cells[9,i]),Data.Teil[i].EinheitV,Sizeof(Data.Teil[i].EinheitV));
            Data.Teil[i].dpV:=ValNr(TeilString.Cells[10,i]);
            Data.Teil[i].MethodeNr:=ValNr(TeilString.Cells[11,i]);
            Data.Teil[i].AltMethodeNr:=ValNr(TeilString.Cells[12,i]);           //MD 05.11.2012
            Data.Teil[i].FixListeNr:=ValNr(TeilString.Cells[13,i]);             //MD 05.11.2012
            Data.Teil[i].VarListeNr:=ValNr(TeilString.Cells[14,i]);             //MD 05.11.2012
            Data.Teil[i].WerListeNr:=ValNr(TeilString.Cells[15,i]);             //MD 05.11.2012
            SetStr(Strip(TeilString.Cells[16,i]),Data.Teil[i].Formel,Sizeof(Data.Teil[i].Formel)); //MD 05.11.2012
            //XF 25.09.2017
            if ((TeilString.Cells[17,i] = 'ja') or
                (TeilString.Cells[17,i] = 'Ja') or
                (TeilString.Cells[17,i] = '1')) then
              Data.Teil[i].IsBerechnet := 1
            else
              Data.Teil[i].IsBerechnet := 0;
            //XF 25.09.2017 Ende
          end
        else Clear(Data.Teil[i],Sizeof(Data.Teil[i]));
    end;
//MD 18.10.2011 Beginn
if UnterauftragBox.checked then Data.StdUAuftrNehmer := vali(strip(rights(StdUAuftragNehmer.text,5)))
                           else Data.StdUAuftrNehmer := 0;                      //MD 07.08.2013


//MD 18.10.2011 Ende
end;

procedure TAnalyseDef.Fertig(Sender: TObject);
begin
  Encode(Data);
  if (StrCmp(Merk,Data,SizeOf(Data))<>0) and CheckZugriff(12)
  then begin
    if CheckZugriff(12)
    then begin
              Data.Aenderungsdat:=Now;   // neue Datum+Zeit merken
              Data.AenderungWer:=Zugriff.Kuerzel;                               //MD 04.04.2012 merken des
              fSeek(fAnalyseart,snr);
              fWrite(fAnalyseart,Data);
    end
    else ZurInfo(gx('1134:Zum Speichern dieser Analyse haben Sie keine Berechtigung.'));
  end;
  NetUnlock(fAnalyseart,snr,NetJobNr);

  if CheckZugriff(12)
  then begin
    SpeicherWirkstoffDB;
    SpeicherAnalyseDB;
  end;//if

  Close;
end;

procedure TAnalyseDef.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1187:Kundenstammdaten - Eingabe'));
end;

procedure TAnalyseDef.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

procedure TAnalyseDef.FormDestroy(Sender: TObject);
begin
  fAnalyseDB.Free;
end;

procedure TAnalyseDef.FreigabePruefenClick(Sender: TObject);
var i,j : integer;
    PSatz : ProbenType;
begin
  if MerkNeuflag
    then AnzahlWerte.Enabled:=true;
  if AnzahlWerte.Enabled=true then exit;
  AnzahlWerte.Enabled:=true;
  for i:=1 to fFilesize(fProben)-1 do
    begin
      LoadProbe(i,PSatz);
      for j:=1 to MaxPruefauftrag do
        if PSatz.PruefAuftrag[j].Art=Data.Nummer
          then
            begin
              AnzahlWerte.Enabled:=false;
              ZurInfo('bereits verwendet in '+cxPI+GetPiKey(PSatz.PiDat,PSatz.PiLfd)); // 26.05.11
              break;
            end;
    end;
  if AnzahlWerte.Enabled
    then TeilString.RowCount:=MaxPruefItems+1;  // alles offen lassen
  for i:=1 to TeilString.RowCount-1 do TeilString.Cells[0,i]:=Stri(i);
  if AnzahlWerte.Enabled=false
    then
      begin
        j:=0;
        for i:=1 to TeilString.RowCount-1 do
          if Length(Strip(TeilString.Cells[1,i]))+Length(Strip(TeilString.Cells[2,i]))>0
            then j:=i;
        AnzahlWerte.Text:=Stri(j);
        Data.AnzahlWerte:=j;
      end;
end;

procedure TAnalyseDef.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TAnalyseDef.HelpButtonClick(Sender: TObject);
begin
  HelpAnzeige(gx('1186:Zweite Seite vom Hilfesystem'));
end;

procedure TAnalyseDef.imgVorblattGetGraphicClass(Sender: TObject; AStream: TMemoryStream; var GraphicClass: TGraphicClass);
begin
  GraphicClass := TPngImage;
end;

procedure TAnalyseDef.ImportButtonClick(Sender: TObject);
var i,j : integer;
    fn,dpst : string;
    Stl : TStringlist;
begin
  if (Length(BeschreibungD.Text)>0) or (Length(BeschreibungE.Text)>0)
    then begin ImportButton.Visible:=false; exit; end;
  fn:='C:\LADISAN.DES';
  if fileExists(fn)=false then exit;
  Stl:=TStringlist.Create;
  Stl.LoadFromFile(fn);
  for i:=Stl.Count to 450 do Stl.Add('');  // ausreichend auffüllen, falls abgeschnitten
  Kuerzel.Text:=Stl[1];
  Kurztext.Text:=Stl[2];
  BeschreibungD.Text:=Stl[3];
  BeschreibungE.Text:=Stl[4];
  Vk1.Text:=Stl[5];
  Vk3.Text:=Stl[6];
  MaxRabatt.Text:=Stl[7];
  KostenGrid.Cells[0,1]:=Stl[8];
  KostenGrid.Cells[0,2]:=Stl[9];
  KostenGrid.Cells[0,3]:=Stl[10];
  KostenGrid.Cells[1,1]:=Stl[11];
  KostenGrid.Cells[1,2]:=Stl[12];
  KostenGrid.Cells[1,3]:=Stl[13];
  Dauer.Text:=Stl[14];
  //PreislistenSel.Text:=Stl[15];
  ProbenMenge.Text:=Stl[16];
  InlandAktivBox.Checked:=true;
  AdditionalInfoBox.Checked:=false;
  if Stl[17]='J' then AdditionalInfoBox.Checked:=true;
  ProbenscheinBox.Checked:=false;
  if Stl[18]='J' then ProbenscheinBox.Checked:=true;
  UnterauftragBox.Checked:=false;
  if Stl[20]='J' then UnterauftragBox.Checked:=true;
  dpst:=Stl[21];
  j:=22;
  for i:=1 to 50 do
    begin
      TeilString.Cells[1,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[2,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[3,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[4,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[5,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[6,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[7,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[8,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[9,i]:=Stl[j]; j:=j+1;
      TeilString.Cells[10,i]:=dpst;
    end;

  fn:='C:\LADISAN2.DES';
  Stl.LoadFromFile(fn);
  SetStlToBuffer(Data.Einwaage,Sizeof(Data.Einwaage),Stl);
  fn:='C:\LADISAN3.DES';
  Stl.LoadFromFile(fn);
  SetStlToBuffer(Data.Unterauftragnehmer,Sizeof(Data.Unterauftragnehmer),Stl);
  fn:='C:\LADISAN4.DES';
  Stl.LoadFromFile(fn);
  SetStlToBuffer(Data.Notizen,Sizeof(Data.Notizen),Stl);

  Stl.Free;
end;

procedure TAnalyseDef.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosition(self,WFix.JobKoordinate[NetJobNr]);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TAnalyseDef.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  JvPageControl1.TabIndex := 0;
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1132:Analysen-Definition'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.JobKoordinate[NetJobNr],NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1133:Job ')+stri(NetJobNr);

end;

procedure TAnalyseDef.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TAnalyseDef.Load(Nr:integer);
begin
  LoadLieferantenListe(StdUAuftragnehmer);
  fSeek(fAnalyseart,nr);
  fRead(fAnalyseart,Data);
  Decode(Data);
end;

procedure TAnalyseDef.MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TAnalyseDef.NotizenButtonClick(Sender: TObject);
var InFeld : TInputTextfeld;
    Stl : TStringlist;
begin
  if CheckZugriffT(113)=false then exit;
  SaveButton.Click;
  Stl:=TStringlist.Create;
  Application.CreateForm(TInputTextfeld,InFeld);
  InFeld.SetGroesse(500,150,gx('1195:Notizen hinterlegen'),gx('1196:Hier können Sie beliebige Notizen speichern:'));
  GetStlFromBuffer(Data.Notizen,Sizeof(Data.Notizen),Stl);
  InFeld.Memo1.Lines.Clear;
  InFeld.Memo1.Lines.AddStrings(Stl);
  InFeld.Memo1.MaxLength:=Sizeof(Data.Einwaage);
  Stl.Free;
  InFeld.ActiveControl:=InFeld.Memo1;
  InFeld.ShowModal;
  if InFeld.EndeCode=0
    then
      begin
        //LoadAll;
        Stl:=TStringlist.Create;
        Stl.AddStrings(InFeld.Memo1.Lines);
        SetStlToBuffer(Data.Notizen,Sizeof(Data.Notizen),Stl);
        Stl.Free;
        //SaveAll;
      end;
  InFeld.Free;
end;

procedure TAnalyseDef.OnAfterExit(var Msg : TMessage);
var
  mWirkstoffListe : TWirkstoffListe;
begin
  mWirkstoffListe := TWirkstoffListe.Create;
  try
    // Ist der Wirkstoffname geaendert und nicht leer?
    if edWirkstoff.Modified and (Trim(edWirkStoff.Text) <> '') then begin
      // Der Wirkstoffname ist geaendert und nicht leer.
      // Suche die Wirkstoffe, deren Name mit edWirkstoff.Text beginnt der DB
      if TWirkstoffDocManager.StaticFindDoc(edWirkStoff.Text, mWirkstoffListe, TWirkstoffAktivMode.wsaAktiv ) then begin
        // Es wurden Wirkstoffe in der DB gefunden und in mWirkstoffListe zurueckgegeben.
        // Fall nur ein Wert in der Liste vorhanden ist, wird dieser uebernommen.
        if (mWirkstoffListe.Count = 1) then begin
          fFkWirkstoffID := mWirkstoffListe.First.ID;
          edWirkStoff.Text := mWirkstoffListe.First.Name;
        end else begin
          // Es wurden mehrere Wirkstoffe gefunden, deren Name mit dem Text aus edWirkStoff beginnt.
          // Es ist also noch nicht eindeutig, was verwendet werden soll.
          // Deshalb wird der Focus wieder auf edWirkStoff gesetzt.
          // Dann wird das Formular zur Auswahl eines Wirkstoffes geoeffnet.
          // Die Daten werden beim Aufruf mit dem Text aus edWirkStoff gefiltert.
          edWirkStoff.SetFocus;
          SelectWirkstoff(edWirkStoff.Text);
        end;
      end
      else
      begin
        // edWirkstoff.Text wurde nicht in der DB gefunden.
        LadisMessage(Format('Wirkstoff-Liste mit Namen "%s" nicht gefunden!',[edWirkStoff.Text]));
        // Der Anwender wird wieder auf das Edit-Feld edWirkstoff zurueckgefuehrt, bis er einen
        // gueltigen Namen eingegeben hat, oder den Text in edWirkstoff komplett geloescht hat.
        edWirkstoff.SetFocus;
      end;
    end;
  finally
    mWirkstoffListe.Free;
  end;
end;

procedure TAnalyseDef.ProbenscheinBoxClick(Sender: TObject);
var control : integer;
begin
  if (ProbenscheinEinzSpltBox.Checked) and (ProbenscheinBox.Checked) then
  begin
    control:=0;
    WinClr('Achtung:');
    WinSet('«Min/Max/Soll drucken» und «Probenbegl. einzige Spalte»');
    WinSet('passen nicht zusammen.');
    WinSet('«Probenbegl. einzige Spalte» wird nicht ausgewählt.');
    WinShowIcon(0,1,control);
    ProbenscheinEinzSpltBox.Checked :=  false;
  end;
end;

procedure TAnalyseDef.ProbenscheinEinzSpltBoxClick(Sender: TObject);
var control : integer;
begin
  if (ProbenscheinEinzSpltBox.Checked) and (ProbenscheinBox.Checked) then
  begin
    control:=0;
    WinClr('Achtung:');
    WinSet('«Min/Max/Soll drucken» und «Probenbegl. einzige Spalte»');
    WinSet('passen nicht zusammen.');
    WinSet('«Min/Max/Soll drucken» wird nicht ausgewählt.');
    WinShowIcon(0,1,control);
    ProbenscheinBox.Checked :=  false;
  end;
end;

procedure TAnalyseDef.Run(Nr:integer; NeuFlag:boolean);
var i : integer;
    Ergebnis : ErgebnisType;
    Zusatz : ZusatzTextType;
    fs : TFilestream;
begin
  MerkNeuFlag:=NeuFlag;
  snr:=AnalyseVz.ReadInt(Nr);
  if NetLock(fAnalyseart,snr,NetJobNr)=false
    then
      begin
        Close;
        exit;      // keine Korrektur möglich
      end;
  KostenGrid.ColWidths[0]:=74;
  KostenGrid.ColWidths[1]:=54;
  KostenGrid.Cells[0,0]:=gx('1135:Kostenstelle');
  KostenGrid.Cells[1,0]:=gx('1136:Anteil');

  TeilString.ColCount:=18;                                                      //XF 25.09.2017 //MD 05.11.2012
  TeilString.ColWidths[0]:=20;
  TeilString.ColWidths[1]:=102;
  TeilString.ColWidths[2]:=102;
  TeilString.ColWidths[3]:=50;
  TeilString.ColWidths[4]:=50;
  TeilString.ColWidths[5]:=50;
  TeilString.ColWidths[6]:=50;
  TeilString.ColWidths[7]:=50;
  TeilString.ColWidths[8]:=50;
  TeilString.ColWidths[9]:=50;
  TeilString.ColWidths[10]:=18;
  TeilString.ColWidths[11]:=52;
  TeilString.ColWidths[12]:=52;                                                 //MD 05.11.2012
  TeilString.ColWidths[13]:=52;                                                 //MD 05.11.2012
  TeilString.ColWidths[14]:=52;                                                 //MD 05.11.2012
  TeilString.ColWidths[15]:=52;                                                 //MD 05.11.2012
  TeilString.ColWidths[16]:=48;                                                 //MD 05.11.2012
  TeilString.ColWidths[17]:=80;                                                 //XF 25.09.2017

  TeilString.Cells[0,0]:=gx('1137:lfd');
  TeilString.Cells[1,0]:=gx('1138:Bezeichnung D');
  TeilString.Cells[2,0]:=gx('1139:Bezeichnung E');
  TeilString.Cells[3,0]:=gx('1140:von-grün');
  TeilString.Cells[4,0]:=gx('1141:bis-grün');
  TeilString.Cells[5,0]:=gx('1142:von-gelb');
  TeilString.Cells[6,0]:=gx('1143:bis-gelb');
  TeilString.Cells[7,0]:=gx('1144:0- n.b.');
  TeilString.Cells[8,0]:=gx('1145:0- n.n.');
  TeilString.Cells[9,0]:=gx('1146:Einheit');
  TeilString.Cells[10,0]:=gx('1147:dp');
  TeilString.Cells[11,0]:=gx('1148:Methode');                                   //MD 05.11.2012
  TeilString.Cells[12,0]:=gx('5685:alt. Methode');                              //MD 05.11.2012
  TeilString.Cells[13,0]:=gx('1149:Fix-Liste');                                 //MD 05.11.2012
  TeilString.Cells[14,0]:=gx('1150:Var-Liste');                                 //MD 05.11.2012
  TeilString.Cells[15,0]:=gx('1151:Wert-Liste');                                //MD 05.11.2012
  TeilString.Cells[16,0]:=gx('1152:Format');                                    //MD 05.11.2012
  TeilString.Cells[17,0]:=gx('5819:Berechnet?');                                //XF 25.09.2017

  WerteDarstellung.Items.Clear;
  WerteDarstellung.Items.Add(gx('1153:0=keine Darstellung'));
  WerteDarstellung.Items.Add(gx('1154:1=Ergebnis, Einheit, Methode'));
  WerteDarstellung.Items.Add(gx('1155:2=Ergebnistext, Ergebnis, Einheit, Methode'));
  WerteDarstellung.Items.Add(gx('1156:3=Ergebnis, Methode'));
  WerteDarstellung.Items.Add(gx('1157:4=Pharma-Darstellung (mit Sollwerten)'));
  WerteDarstellung.Items.Add(gx('5424:5=Zusammenfassende Beurteilung'));
  WerteDarstellung.Items.Add(gx('5430:6=Ergebnistext, Ergebnis, Methode'));

  ErgebnisDarstellung.Items.Clear;
  ErgebnisDarstellung.Items.Add(gx('1158:0=keine'));
  for i:=1 to fFilesize(fErgebnis)-1 do
    begin
      LoadErgebnis(i,Ergebnis);
      if (Ergebnis.Nummer>0) and (Length(Strip(Ergebnis.Kuerzel))>0)
        then ErgebnisDarstellung.Items.Add(Stri(i)+'='+Strip(Ergebnis.Kuerzel));
    end;
  LaborGruppe.Items.Clear;
  LaborGruppe.Items.Add(gx('1159:0=undefiniert'));
  OpenZusatz(3,fs);
  if fs<>nil
    then
      begin
        for i:=1 to (fs.Size div Sizeof(Zusatz))-1 do
          begin
            fs.Position:=i*Sizeof(Zusatz);
            fs.Read(Zusatz,Sizeof(Zusatz));
            if (Zusatz.Nummer>0) and (Zusatz.deaktiviert=0)
              then LaborGruppe.Items.Add(Stri(i)+' '+GetStringAbschnitt(Strip(Zusatz.TextD),0));
          end;
        fs.Free;
      end;

  MaxIn:=0;
  SetFeld(Kuerzel ,-1,0);
  SetFeld(Kurztext   ,-1,0);
  SetFeld(BeschreibungD,-1,0);
  SetFeld(BeschreibungE,-1,0);
  SetFeld(TeilString ,-1,9);
  SetFeld(InlandAktivBox ,-1,0);
  SetFeld(AdditionalInfoBox,-1,0);
  SetFeld(AkkreditiertBox ,-1,0);
  SetFeld(ProbenscheinBox ,-1,0);
  SetFeld(ProbenscheinEinzSpltBox, -1, 0);                                      //XF 07.12.2015

  SetFeld(UnterauftragBox ,-1,0);
  SetFeld(NurEingetrageneWerteBox,-1,0);

  SetFeld(WerteDarstellung ,-1,0);
  SetFeld(ErgebnisDarstellung ,-1,0);
  SetFeld(DauerTage,-1,3);
  SetFeld(DauerTageMin,-1,3);                                                   //XF 16.06.2014
  SetFeld(Dauer,-1,0);
  SetFeld(VK1,-1,1);
  SetFeld(VK2,-1,1);
  SetFeld(VK3,-1,1);
  SetFeld(edVk4,-1,1);
  SetFeld(MaxRabatt,-1,3);
  SetFeld(KostenGrid,-1,9);
  SetFeld(Laborgruppe,-1,3);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);
  SetFeld(SaveButton,-1,0);

  if CheckZugriff(284)
  then begin
    btnVorblattZuweisen.Enabled := true;
    btnVorblattEntfernen.Enabled := true;
  end else
  begin
    btnVorblattZuweisen.Enabled := false;
    btnVorblattEntfernen.Enabled := false;
  end;//if

  btnVorblattEntfernen.ShowHint := not btnVorblattEntfernen.Enabled;
  btnVorblattZuweisen.ShowHint := not btnVorblattZuweisen.Enabled;


  if CheckZugriff(16)=false
    then
      begin
        Vk1.ReadOnly:=true;
        Vk2.ReadOnly:=true;
        Vk3.ReadOnly:=true;
        edVk4.ReadOnly:=true;
        MaxRabatt.ReadOnly:=true;
        KostenGrid.Options:=KostenGrid.Options-[goEditing];
        //cbBGnichtaufAB.Enabled:=false;
      end;
  if CheckZugriff(15)=false
    then PreisBox.Visible:=false
    else PreisBox.Visible:=true;

  ActiveControl:=Kuerzel;
  StatusZeile.Panels.Items[1].Text:='';

  Load(snr);
  Merk:=Data;
  Caption:=gx('1160:Eingabe/Korrektur der Analysen-Definition ')+Stri(Nr)+' '+ Strip(Kuerzel.Text);

  fAnalyseDB := TAnalyseDB.Create();
  if not fAnalyseDB.LadeAnalyseNummer(Data.Nummer)
  then SpeicherAnalyseDB(true {aForceInsert} );

  srcAnalyse.DataSet := fAnalyseDB.SelectQuery;

  fAnalyseVorblattDB := TAnalyseVorblattDB.Create(self);
  fAnalyseVorblattDB.LadePerAnalyseID(fAnalyseDB.SelectQuery.FieldByName('ID').AsInteger,
                                      // TAfterLoad
                                      procedure(aDataset : TDataset)
                                      begin
                                        srcVorblatt.DataSet := aDataset;
                                      end
                                      );

  Show;
end;

procedure TAnalyseDef.Save(Nr:integer);
var
  mTmpWirkstoffAnalyseID : integer;
  mTmpWirkstoffID : integer;
  mTmpName : String;
begin
  if nr=0 then
  begin
    LadisMessage('Fehler: "nr" darf nicht null sein!',mtInformation);
    exit;
  end;
  if CheckZugriffT(12)=false then
  begin
    LadisMessage('Sie haben keine Berechtigung zum Speichern!',mtInformation);
    exit;
  end;
  Encode(Data);

  fSeek(fAnalyseart,nr);
  fWrite(fAnalyseart,Data);

  SpeicherWirkstoffDB;
  SpeicherAnalyseDB;
end;

procedure TAnalyseDef.SaveButtonClick(Sender: TObject);
begin
  Save(snr);
end;

procedure TAnalyseDef.SelectWirkstoff(const aNameFilter: string = '');
var
  mName : string;
  mSelectedWirkstoffID : integer;
begin
  // MS 09.02.2021
  // Wirkstoff aus Liste waehlen.
  if TWirkstoffForm.StaticSelectDoc(mSelectedWirkstoffID, mName, aNameFilter) then begin
    // Wirkstoff gewaehlt.
    // Der Wirkstoff mit dem Namen ist vorhanden.
    // Die DB-ID ist in mSelectedWirkstoffID
    // Name in Edit-Feld kopieren
    fFkWirkstoffID := mSelectedWirkstoffID;
    edWirkstoff.Text := mName;
  end;
end;

procedure TAnalyseDef.SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TAnalyseDef.SetWirkstoff;
var
  mName : string;
begin
  // MS 09.02.2021
  // Ist der Wirkstoff mit der AnalyseNr vorhanden?
  if TWirkstoffAnalyse.StaticFindByAnalyseNr(DataDB.WirkstoffCon,
                                             Data.Nummer,
                                             fAnalyseWirkstoffID,
                                             fFkWirkstoffID,
                                             mName)
    // Der Wirkstoff mit der AnalyseNr ist vorhanden.
    // Die DB-ID sind in fFkWirkstoffID und fAnalyseWirkstoffID.
    // Name in Edit-Feld kopieren
  then edWirkstoff.Text := mName
  else begin
    // Der Wirkstoff mit der AnalyseNr ist nicht vorhanden.
    edWirkstoff.Text := '';
    fAnalyseWirkstoffID := 0;
    fFkWirkstoffID := 0;
  end;
end;

procedure TAnalyseDef.SpeedButton1Click(Sender: TObject);
var i,k : integer;
begin
  k:=TeilString.Row;
  if k>=TeilString.RowCount-1 then exit;
  for i:=1 to TeilString.ColCount-1 do
    if Length(Strip(TeilString.Cells[i,k+1]))>0 then exit;  // schon belegt
  for i:=1 to TeilString.ColCount-1 do
    TeilString.Cells[i,k+1]:=TeilString.Cells[i,k];
  TeilString.Row:=k+1;
end;

procedure TAnalyseDef.SpeicherAnalyseDB(aForceInsert: Boolean = false);
begin
  if (aForceInsert)
  or(fAnalyseDB.SelectQuery.State in [dsInsert,dsEdit])
  then begin
    fAnalyseDB.IU_Analyse(Data.Nummer,
                          fAnalyseDB.SelectQuery.FieldByName('DruckeProbenBegleitschein').AsInteger,
                          fAnalyseDB.SelectQuery.FieldByName('LetzterTermin').AsInteger,
                          fAnalyseDB.SelectQuery.FieldByName('MaxLevelTitelDE').AsString,
                          fAnalyseDB.SelectQuery.FieldByName('MaxLevelTitelEN').AsString,
                          fAnalyseDB.SelectQuery.FieldByName('Bruker').AsInteger,
                          fAnalyseDB.SelectQuery.FieldByName('VorblattRef').AsInteger,
                          fAnalyseDB.SelectQuery.FieldByName('Pollenzaehlung').AsInteger,
                          Boolean(fAnalyseDB.SelectQuery.FieldByName('CheckOhneBefund').AsInteger),
                          fAnalyseDB.SelectQuery.FieldByName('ID').AsInteger,
                          );

//  (aNummer,
//   aDruckeProbenBegleitschein,
//   aLetzterTermin: Integer;
//   const aMaxLevelTitelDE,
//   aMaxLevelTitelEN: string;
//   aBruker: Integer;
//   aID: Integer = 0);

    if (fAnalyseDB.SelectQuery.State in [dsInsert,dsEdit])
    then fAnalyseDB.SelectQuery.Cancel;

    fAnalyseDB.LadeAnalyseNummer(Data.Nummer);
  end;

  Calls.MessageAllForms(cOnVorblaetterAuffrischen,
                        [] // aExcludeForms
                        );
end;

procedure TAnalyseDef.SpeicherWirkstoffDB;
begin
  if (Trim(edWirkstoff.Text) = '')and(fAnalyseWirkstoffID > 0)
  then TWirkstoffAnalyse.StaticDeleteByID(DataDB.WirkstoffCon,
                                          fAnalyseWirkstoffID)
  else if(fFkWirkstoffID > 0)
  then fAnalyseWirkstoffID := TWirkstoffAnalyse.StaticSave(DataDB.WirkstoffCon,
                                                           fAnalyseWirkstoffID,
                                                           fFkWirkstoffID,
                                                           Data.Nummer,
                                                           Calls.ZugriffKomplettName);
end;

procedure TAnalyseDef.srcVorblattDataChange(Sender: TObject; Field: TField);
begin
  imgVorblatt.Visible := not srcVorblatt.Dataset.FieldByName('VorblattImg').IsNull;

end;

procedure TAnalyseDef.StrukturLabelDblClick(Sender: TObject);
var i,j : integer;
    st : string;
    Struktur : StrukturType;
    Match : TMatchAuswahl;
begin
  for j:=1 to 5 do
    begin
      st:=calls.GetStrukturStringAusKey(Data.StrukturKey[j]);
      Application.CreateForm(TMatchAuswahl,Match);
      Match.SuchStr:=st;
      Match.Init(14,0);
      Match.Caption:=Stri(j)+gx('1188:. Zuordnung');
      Match.ShowModal;
      i:=Match.SuchNummer;
      LoadStruktur(i,Struktur);
      st:=Match.SuchStr;
      Match.Free;
      Data.StrukturKey[j]:=Struktur.Kennung;
    end;
  st:='';
//MD 04.08.2011 Beginn
// Falls "Lücken" im Strukturkey- Array auftreten, sollen sie geschlossen werden, d. h. das Array umsortiert werden
  for j := 1 to 4 do //Falls das fünfte Feld leer ist, bleibt es leer, sonst gibt es einen Laufzeitfehler
     if Data.StrukturKey[j][1] = #0 then
       for I := j+1 to 5 do Data.StrukturKey[I-1] := Data.StrukturKey[I];
//MD 04.08.2011 Ende
  for j:=1 to 5 do
    if Data.StrukturKey[j][1]>'0'
      then
        begin
          if Length(st)>0 then st:=st+', ';
          st:=st+calls.GetStrukturStringAusKey(Data.StrukturKey[j]);
        end;
  StrukturLabel.Caption:=st;
end;

procedure TAnalyseDef.TeilStringDblClick(Sender: TObject);
begin
  Checkinput(TeilString,208);  // auf Suche gehen im Grid, abhängig von Position
end;

procedure TAnalyseDef.TeilStringSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
begin
  if aCol in [11,12,13,14,15] then                                              //MD 05.11.2012
  begin
    SuchButton.Enabled:=true;
  end
  else begin
    SuchButton.Enabled:=false;
  end;
  //
  if aCol = 17 then                                                             //XF 26.09.2017
  begin
    TeilString.Hint := 'Ist dieser Parameter berechnet? ja / nein';
  end
  else begin
    TeilString.Hint := '';
  end;
end;

procedure TAnalyseDef.UnterauftragBoxClick(Sender: TObject);
begin
if UnterAuftragBox.Checked
  then
    begin
      label10.Visible := true;
      StdUAuftragNehmer.Visible := true;
    end
  else
    begin
      label10.Visible := false;
      StdUAuftragNehmer.Visible := false;
    end;
end;

procedure TAnalyseDef.UnterauftragnehmerButtonClick(Sender: TObject);
var InFeld : TInputTextfeld;
    Stl : TStringlist;
begin
  {if CheckLegitimation(16)=false   Aufruf für alle zugelassen am 24.04.09
    then
      begin
        ZurInfo('Für diese Eingabe haben Sie keine Berechtigung.');
        exit;
      end;  }
  SaveButton.Click;
  Stl:=TStringlist.Create;
  Application.CreateForm(TInputTextfeld,InFeld);
  InFeld.SetGroesse(500,150,gx('1192:Unterauftragnehmer hinterlegen'),gx('1193:Tragen Sie hier die Unterauftragnehmer (Name|Dauer|Preis) ein:'));
  GetStlFromBuffer(Data.Unterauftragnehmer,Sizeof(Data.Unterauftragnehmer),Stl);
  InFeld.Memo1.Lines.Clear;
  InFeld.Memo1.Lines.AddStrings(Stl);
  InFeld.Memo1.MaxLength:=Sizeof(Data.Unterauftragnehmer);
  Stl.Free;
  InFeld.ActiveControl:=InFeld.Memo1;
  InFeld.ShowModal;
  if InFeld.EndeCode=0
    then
    if CheckZugriff(112)  // nur speichern bei zugelassener Legitimation
     then
      begin
        //LoadAll;
        Stl:=TStringlist.Create;
        Stl.AddStrings(InFeld.Memo1.Lines);
        SetStlToBuffer(Data.Unterauftragnehmer,Sizeof(Data.Unterauftragnehmer),Stl);
        Stl.Free;
        //SaveAll;
      end;
  InFeld.Free;
end;



//MD 03.04.2012 Beginn

//MD 03.04.2012 Ende
//MD 18.10.2011 Beginn
//MD 18.10.2011 Ende

//XF 07.12.2015 -- Beginn
//XF 07.12.2015 -- Ende

{s. d. g.}

end.



