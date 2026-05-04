{i.i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 07.04.2005
  Stand  : 07.04.2005
  Die Personal-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

 //Historie:
 //MD 27.09.2011 Programmiererzugriff einschränken
 //MD 10.01.2012 Zugriffrechte kopieren
 //MD 18.01.2012 Laboranten für Auswahlbox markieren
 //MD 23.08.2012 Neues Recht "Bestimmte Felder im Probeneingang editieren"

unit Leg2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,
  uMitarbeiterOrdner, Typen, Calls,Sonstig,NetzIO, ExtDlgs, CheckLst,
  Vcl.FileCtrl, Vcl.CustomizeDlg, Data.DB, Vcl.DBCtrls, Vcl.Mask;

type
  TLegEin = class(TForm)
    TabPage: TPageControl;
    TabAdresse: TTabSheet;
    Kuerzel: TEdit;
    LabBez1: TLabel;
    StatusZeile: TStatusBar;
    DrButton: TSpeedButton;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    Label1: TLabel;
    Strasse: TEdit;
    Label3: TLabel;
    Ort: TEdit;
    Telefon: TEdit;
    PLZ: TEdit;
    Label13: TLabel;
    Label12: TLabel;
    TabBemerk: TTabSheet;
    Eintritt: TEdit;
    Label24: TLabel;
    Austritt: TEdit;
    Label25: TLabel;
    FirmenPersonalnummer: TEdit;
    Label26: TLabel;
    Selektion: TEdit;
    Label29: TLabel;
    KundenImage1: TImage;
    FotoLabel: TLabel;
    PersonalFoto: TEdit;
    Label45: TLabel;
    OpenPictureDialog1: TOpenPictureDialog;
    Label16: TLabel;
    Handy: TEdit;
    KurzName: TEdit;
    LabBez2: TLabel;
    Telefax: TEdit;
    Label17: TLabel;
    Email: TEdit;
    Label18: TLabel;
    Bevel2: TBevel;
    Nachname: TEdit;
    Label4: TLabel;
    Bemerkung: TMemo;
    Label8: TLabel;
    KennwortButton: TButton;
    TabSheet1: TTabSheet;
    PrgZugriff: TCheckListBox;
    Label2: TLabel;
    Vorname: TEdit;
    Label5: TLabel;
    Laborleiter: TCheckBox;
    Label6: TLabel;
    UnterschriftBild: TEdit;
    SpeedButton1: TSpeedButton;
    SpeedButton2: TSpeedButton;
    Label7: TLabel;
    FunktionD: TEdit;
    AnschreibenButton: TButton;
    KennwortNeuButton: TButton;
    FunktionE: TEdit;
    Laborant: TCheckBox;
    tabOrdner: TTabSheet;
    Panel1: TPanel;
    srcMitarbeiterordner: TDataSource;
    Label10: TLabel;
    DBEdit2: TDBEdit;
    Button1: TButton;                                                        //MD 18.01.2012
    procedure FotoAnzeige1(st:string);
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Auspacken;
    procedure Einpacken;
    procedure Run(LaNr:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbruch(Sender: TObject);
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure DrButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure ButtonMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure FotoLabelDblClick(Sender: TObject);
    procedure KennwortButtonClick(Sender: TObject);
    procedure UnterschriftBildDblClick(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure SpeedButton2Click(Sender: TObject);
    procedure AnschreibenButtonClick(Sender: TObject);
    procedure KennwortNeuButtonClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Zähler für Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    snr   : integer;  // als Such- und Blätter-Merker
    Merk  : ZugriffType;
    FMitarbeiterOrdnerData : TMitarbeiterOrdnerData;
    procedure PruefeOrdnerTab;
  public
    { Public-Deklarationen }
    Data  : ZugriffType;
  end;


implementation

uses Druck1, Funktion;

{$R *.DFM}

procedure TLegEin.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TLegEin.Load(nr:integer);
begin
  LoadZugriff(nr,Data);
  FMitarbeiterOrdnerData.LadeAlleOrdner(Data.Nummer);
  srcMitarbeiterordner.DataSet := FMitarbeiterOrdnerData.qrOrdnerMA;
  Auspacken;
end;

procedure TLegEin.PruefeOrdnerTab;
var
  s : string;
begin
  s := Trim(Strip(Data.Email));
  tabOrdner.TabVisible := s <> '';
  if(s = '')then
    exit;

  FMitarbeiterOrdnerData.LadeAlleOrdner(Data.Nummer);

  if(FMitarbeiterOrdnerData.qrOrdnerMA.IsEmpty)
  then FMitarbeiterOrdnerData.qrOrdnerMA.Insert()
  else FMitarbeiterOrdnerData.qrOrdnerMA.Edit();

  FMitarbeiterOrdnerData.qrOrdnerMA['RefMitarbeiter'] := s;
end;

procedure TLegEin.Save(nr:integer);
begin
  if CheckZugriffT(5)=false then exit;
  if Data.Nummer=0 then exit;
  if nr=0 then exit;
  Einpacken;
  SaveZugriff(nr,Data);

end;

procedure TLegEin.FotoAnzeige1(st:string);
var dx,dy,vx,vy : integer;
    ratio : real;
    bm : TBitmap;
begin
  if Length(st)>0
    then
    if FileExists(st)
    then
      begin
        FotoLabel.Visible:=false;
        bm:=GetJpegBitmap(st,0,0);
        ratio:=0;
        if bm.Width>0 then ratio:=bm.Height/bm.Width;
        if ratio<1
          then begin dx:=97; dy:=Trunc(dx*ratio); end
          else begin dy:=97; dx:=Trunc(dy/ratio); end;
        vx:=0; if dx<90 then vx:=(97-dx) div 2;
        vy:=0; if dy<90 then vy:=(97-dy) div 2;
        KundenImage1.Canvas.StretchDraw(Rect(vx,vy,vx+dx,vy+dy),bm);
        KundenImage1.Transparent:=true;
        KundenImage1.Hint:=ExtractFilename(st);
        bm.Free;
      end;
end;

procedure TLegEin.Auspacken;
var i,nr : integer;
    st : string;
    Stl : TStringlist;
begin
  KurzName.Text:=Strip(Data.KurzName);
  Kuerzel.Text:=Strip(Data.Kuerzel);
  NachName.Text:=Strip(Data.NachName);
  VorName.Text:=Strip(Data.VorName);
  Strasse.Text:=Strip(Data.Strasse);
  Plz.Text:=Strip(Data.Plz);
  Ort.Text:=Strip(Data.Ort);
  Telefon.Text:=Strip(Data.Telefon);
  Telefax.Text:=Strip(Data.Telefax);
  Handy.Text:=Strip(Data.Handy);
  Email.Text:=Strip(Data.Email);
  Stl:=TStringlist.Create;
  GetStlFromBuffer(Data.Bemerkung,Sizeof(Data.Bemerkung),Stl);
  Bemerkung.Lines.Clear;
  Bemerkung.Lines.AddStrings(Stl);
  if Data.Eintritt<>0
    then Eintritt.Text:=DatumStri(Data.Eintritt)
    else Eintritt.Text:='';
  if Data.Austritt<>0
    then Austritt.Text:=DatumStri(Data.Austritt)
    else Austritt.Text:='';
  FirmenPersonalnummer.Text:=Stri(Data.PersonalNummer);
  Selektion.Text:=Data.Selektion;
  FunktionD.Text:=Strip(Data.Funktion);
  FunktionE.Text:=Strip(Data.FunktionE);
  Laborleiter.Checked:=Data.Laborleiter=1;
  Laborant.Checked:=Data.Laborant=1;                                            //MD 18.01.2012
  UnterschriftBild.Text:=Strip(Data.UnterschriftDatei);
  st:=Strip(Data.PersonalFoto);
  PersonalFoto.Text:=st;
  if Length(st)>0
    then
      begin
        FotoLabel.Visible:=false;
        FotoAnzeige1(NormDirvz+gx('1902:PERSON\BILDER\')+st);
      end;
  for i:=0 to PrgZugriff.Items.Count-1 do
    begin
      nr:=ValNr(PrgZugriff.Items[i]);
      if (nr>0) and (nr<800)
        then PrgZugriff.Checked[i]:=Isset(nr,Data.Erlaubt)
        else PrgZugriff.ItemEnabled[i]:=false;
    end;
  PruefeOrdnerTab();
  if(FMitarbeiterOrdnerData.qrOrdnerMA.State in [dsInsert,dsEdit])then
    FMitarbeiterOrdnerData.qrOrdnerMA.Post;
end;

procedure TLegEin.Einpacken;
var i,nr : integer;
    st : string;
    Stl : TStringlist;
begin
  if Length(NachName.Text)=0 then NachName.Text:=Kurzname.Text;
  if Length(Kurzname.Text)=0 then Kurzname.Text:=NachName.Text;
  SetStr(KurzName.Text,Data.KurzName,Sizeof(Data.KurzName));
  SetStr(Kuerzel.Text,Data.Kuerzel,Sizeof(Data.Kuerzel));  // 4 Zeichen
  SetStr(NachName.Text,Data.NachName,Sizeof(Data.NachName));
  SetStr(VorName.Text,Data.VorName,Sizeof(Data.VorName));
  SetStr(Strasse.Text,Data.Strasse,Sizeof(Data.Strasse));
  SetStr(Plz.Text,Data.Plz,Sizeof(Data.Plz));
  SetStr(Ort.Text,Data.Ort,Sizeof(Data.Ort));
  SetStr(Telefon.Text,Data.Telefon,Sizeof(Data.Telefon));
  SetStr(Handy.Text,Data.Handy,Sizeof(Data.Handy));
  SetStr(Telefax.Text,Data.Telefax,Sizeof(Data.Telefax));
  SetStr(Email.Text,Data.Email,Sizeof(Data.Email));
  Stl:=TStringlist.Create;
  Stl.AddStrings(Bemerkung.Lines);
  SetStlToBuffer(Data.Bemerkung,Sizeof(Data.Bemerkung),Stl);
  Stl.Free;
  Data.PersonalNummer:=ValNr(FirmenPersonalnummer.Text);
  Data.Eintritt:=DatumVali(Eintritt.Text);
  Data.Austritt:=DatumVali(Austritt.Text);
  st:=Selektion.Text+space(20);
  Move(st[1],Data.Selektion,Sizeof(Data.Selektion));  // ohne strip()
  if Laborleiter.Checked then Data.Laborleiter:=1 else Data.Laborleiter:=0;
  if Laborant.Checked then Data.Laborant:=1 else Data.Laborant:=0;              //MD 18.01.2012
  SetStr(FunktionD.Text,Data.Funktion,Sizeof(Data.Funktion));
  SetStr(FunktionE.Text,Data.FunktionE,Sizeof(Data.FunktionE));
  SetStr(UnterschriftBild.Text,Data.UnterschriftDatei,Sizeof(Data.UnterschriftDatei));
  SetStr(PersonalFoto.Text,Data.PersonalFoto,Sizeof(Data.PersonalFoto));
  Clear(Data.Erlaubt,Sizeof(Data.Erlaubt));
  for i:=0 to PrgZugriff.Items.Count-1 do
    begin
      nr:=ValNr(PrgZugriff.Items[i]);
      if (nr>0) and (nr<800) and (PrgZugriff.Checked[i]) then SetFlag(nr,Data.Erlaubt);
    end;
end;

procedure TLegEin.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  FMitarbeiterOrdnerData := TMitarbeiterOrdnerData.Create();
  srcMitarbeiterordner.DataSet := FMitarbeiterOrdnerData.qrOrdnerMA;
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1903:Mitarbeiter - Eingabe'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosition(self,WFix.Leg2Koord,NetJobNr);
  StatusZeile.Panels[2].Text:=gx('1904:Job ')+stri(NetJobNr);
end;

procedure TLegEin.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  PruefeOrdnerTab;
  if(FMitarbeiterOrdnerData.qrOrdnerMA.State in [dsInsert,dsEdit])then
    FMitarbeiterOrdnerData.qrOrdnerMA.Post;
  FreeAndNil(FMitarbeiterOrdnerData);

  if snr>0
    then NetUnlock(fZugriff,snr,NetJobNr);
  MerkScreenPosition(self,WFix.Leg2Koord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;

end;

procedure TLegEin.SaveButtonClick(Sender: TObject);
begin
  Save(snr);
  if(FMitarbeiterOrdnerData.qrOrdnerMA.State in [dsInsert,dsEdit])then
    FMitarbeiterOrdnerData.qrOrdnerMA.Post;
  Auspacken;
end;

procedure TLegEin.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  Close;
end;

procedure TLegEin.Fertig(Sender: TObject);
begin
  Einpacken;
  if StrCmp(Merk,Data,SizeOf(Data))<>0
    then
      begin
        Data.Aenderungsdat:=Now;           // neue Datum+Zeit merken
        SaveZugriff(snr,Data);               // aktuellen Satz abspeichern
        if Merk.Kuerzel<>Data.Kuerzel
          then
            begin
              if Length(Strip(Merk.Kuerzel))>0
                then ZugriffSuVz.DeleteStr(Merk.Kuerzel,snr);
              if Length(Strip(Data.Kuerzel))>0
                then ZugriffSuVz.InsertStr(Data.Kuerzel,snr);
            end;
        //DrButtonClick(Sender);
      end;
  Close;
end;

procedure TLegEin.Run(LaNr:integer);
begin
  snr:=ZugriffNrVz.ReadInt(LaNr);
  if (snr=0) or (NetLock(fZugriff,snr,NetJobNr)=false)
    then
      begin
        snr:=0;
        Close;
        exit;      // keine Korrektur möglich
      end;

  PrgZugriff.Items.Clear;
  PrgZugriff.Items.Add(gx('1905:1=Programm starten'));
  PrgZugriff.Items.Add(gx('1906:2=Zugriffsteuerung anwählen (=dieser Punkt)'));
  PrgZugriff.Items.Add(gx('1907:3=Mitarbeiterverwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('1908:4=einen Mitarbeitersatz öffnen'));
  PrgZugriff.Items.Add(gx('1909:5=einen Mitarbeitersatz ändern'));
  PrgZugriff.Items.Add(gx('1910:6=einen neuen Mitarbeitersatz anlegen'));
  PrgZugriff.Items.Add(gx('1911:7=einen Mitarbeitersatz löschen'));
  PrgZugriff.Items.Add(gx('1912:8=Mitarbeiter-Kennwort einrichten'));
  PrgZugriff.Items.Add(gx('5396:9=Prüfleiter-Anwesenheit bearbeiten'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1913:10=Analysenverwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('1914:11=eine Analyse öffnen'));
  PrgZugriff.Items.Add(gx('1915:12=eine Analyse ändern'));
  PrgZugriff.Items.Add(gx('1916:13=eine neue Analyse anlegen'));
  PrgZugriff.Items.Add(gx('1917:14=eine Analyse löschen'));
  PrgZugriff.Items.Add(gx('1918:15=Analysenpreise sehen'));
  PrgZugriff.Items.Add(gx('1919:16=Analysenpreise ändern'));
  PrgZugriff.Items.Add(gx('1920:17=Strukturen ändern'));
  PrgZugriff.Items.Add(gx('5382:18=eine Struktur anlegen oder löschen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1921:20=Kundenverwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('1922:21=einen Kunden öffnen'));
  PrgZugriff.Items.Add(gx('1923:22=einen Kunden ändern'));
  PrgZugriff.Items.Add(gx('1924:23=einen neuen Kunden anlegen'));
  PrgZugriff.Items.Add(gx('1925:24=einen Kunden löschen'));
  PrgZugriff.Items.Add(gx('1926:25=Probeneingang-Notizen verändern'));
  PrgZugriff.Items.Add(gx('1927:26=eine Kundenliste auf Papier abrufen'));
  PrgZugriff.Items.Add(gx('1928:27=eine Kundenliste für Excel speichern'));
  PrgZugriff.Items.Add(gx('5401:28=Faktudaten im Kundensatz sehen'));
  PrgZugriff.Items.Add(gx('5402:29=Faktudaten im Kundensatz ändern'));
  //PrgZugriff.Items.Add(gx('1926:25=einen vorläufigen Kunden erzeugen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1929:30=Lieferantenverwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('1930:31=einen Lieferanten öffnen'));
  PrgZugriff.Items.Add(gx('1931:32=einen Lieferanten ändern'));
  PrgZugriff.Items.Add(gx('1932:33=einen neuen Lieferanten anlegen'));
  PrgZugriff.Items.Add(gx('1933:34=einen Lieferanten löschen'));
  PrgZugriff.Items.Add(gx('1934:35=eine Lieferantenliste auf Papier drucken'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5378:36=Ergebnistext-Verwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('5379:37=einen Ergebnistext öffnen'));
  PrgZugriff.Items.Add(gx('5380:38=einen Ergebnistext ändern'));
  PrgZugriff.Items.Add(gx('5381:39=einen Ergebnistext anlegen oder löschen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1935:40=Artikelverwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('1936:41=einen Artikel öffnen'));
  PrgZugriff.Items.Add(gx('1937:42=einen Artikel ändern'));
  PrgZugriff.Items.Add(gx('1938:43=einen neuen Artikel anlegen'));
  PrgZugriff.Items.Add(gx('1939:44=einen Artikel löschen'));
  PrgZugriff.Items.Add(gx('1940:45=besondere Bearbeitungsschritte'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1941:50=Methodenverwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('1942:51=eine Methode öffnen'));
  PrgZugriff.Items.Add(gx('1943:52=eine Methode ändern'));
  PrgZugriff.Items.Add(gx('1944:53=eine Methode anlegen oder löschen'));
  PrgZugriff.Items.Add(gx('5383:54=eine feste Parameterliste anlegen'));
  PrgZugriff.Items.Add(gx('5384:55=eine feste Parameterliste bearbeiten'));
  PrgZugriff.Items.Add(gx('5385:56=einen festen Parameter anlegen/löschen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1945:60=Probenverwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('1946:61=eine Probe aufrufen'));
  PrgZugriff.Items.Add(gx('1947:62=eine Probe ändern'));
  PrgZugriff.Items.Add(gx('1948:63=eine Probe abschließen'));
  PrgZugriff.Items.Add(gx('1949:64=eine Probe erneut öffnen'));
  PrgZugriff.Items.Add(gx('1950:65=eine Probe ergänzen'));
  PrgZugriff.Items.Add(gx('1951:66=eine vorläufige Probe aufrufen'));
  PrgZugriff.Items.Add(gx('5403:67=eine Probe löschen'));
  PrgZugriff.Items.Add(gx('5404:68=eine vorläufige Probe anlegen/löschen'));
  PrgZugriff.Items.Add(gx('5405:69=eine vorläufige Probe ändern'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1952:70=einen Prüfbericht aufrufen'));
  PrgZugriff.Items.Add(gx('1953:71=einen Prüfbericht eingeben'));
  PrgZugriff.Items.Add(gx('1954:72=einen Prüfbericht abschließen'));
  PrgZugriff.Items.Add(gx('1955:73=einen Prüfbericht drucken'));
  PrgZugriff.Items.Add(gx('1956:74=einen Prüfbericht als PDF drucken'));
  PrgZugriff.Items.Add(gx('1957:75=einen Prüfbericht erneut öffnen'));
  PrgZugriff.Items.Add(gx('5559:76=Bestimmungsgrenzen in Ergebnismaske editieren')); //MD 11.04.2012
  PrgZugriff.Items.Add(gx('5662:77=Bestimmte Felder im Probeneingang editieren'));   //MD 23.08.2012
  PrgZugriff.Items.Add(gx('5728:78=Prüfberichte autorisieren'));                     //XF 16.06.2014
  PrgZugriff.Items.Add(gx('5729:79=PI in/aus Labor setzen'));                        //XF 16.06.2014
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1958:80=Datenaustausch in der Filiale ausgeben'));
  PrgZugriff.Items.Add(gx('1959:81=Datenaustausch in der Filiale einlesen'));
  PrgZugriff.Items.Add(gx('1960:82=Datenaustausch in der Zentrale ausgeben'));
  PrgZugriff.Items.Add(gx('1961:83=Datenaustausch in der Zentrale einlesen'));
  PrgZugriff.Items.Add(gx('1962:84=Systemstammdaten bearbeiten'));
  PrgZugriff.Items.Add(gx('1963:85=Datensicherung des LaDIS ausführen'));
  PrgZugriff.Items.Add(gx('5406:86=Update aus dem Internet einspielen'));
  PrgZugriff.Items.Add(gx('5400:87=Sprachendatei bearbeiten/übersetzen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5386:90=eine variable Parameterliste anlegen'));
  PrgZugriff.Items.Add(gx('5387:91=eine variable Parameterliste bearbeiten'));
  PrgZugriff.Items.Add(gx('5388:92=einen variablen Parameter anlegen/löschen'));
  PrgZugriff.Items.Add(gx('5389:93=einen Wert-in-Textform-Liste anlegen'));
  PrgZugriff.Items.Add(gx('5390:94=einen Wert-in-Textform-Liste bearbeiten'));
  PrgZugriff.Items.Add(gx('5391:95=einen Wert-in-Textform anlegen/löschen'));
  PrgZugriff.Items.Add(gx('5392:96=eine Hilfsliste bearbeiten'));
  PrgZugriff.Items.Add(gx('5393:97=einen Wert in einer Hilfsliste anlegen/löschen'));
  PrgZugriff.Items.Add(gx('5394:98=einen Paketpreis ändern'));
  PrgZugriff.Items.Add(gx('5395:99=einen Paketpreis anlegen/löschen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('1964:100=Auswertungen ansehen/abrufen/drucken'));
  PrgZugriff.Items.Add(gx('1965:101=eine Auftragsbestätigung drucken'));
  PrgZugriff.Items.Add(gx('1966:102=einen Wenn/Dann-Schritt auslösen'));
  PrgZugriff.Items.Add(gx('1967:103=eine Wenn/Dann-Stufe zuordnen'));
  PrgZugriff.Items.Add(gx('1968:104=eine Nachuntersuchung zuordnen'));
  PrgZugriff.Items.Add(gx('1969:105=eine PA-Nummer zum Prüfbericht ändern'));
  PrgZugriff.Items.Add(gx('1970:106=eine PA-Nummer ändern'));
  PrgZugriff.Items.Add(gx('1971:107=eine Textliste ändern'));
  PrgZugriff.Items.Add(gx('1972:108=einen festen Parameter bearbeiten'));
  PrgZugriff.Items.Add(gx('1973:109=eine weitere Probe anlegen (Serie)'));
  PrgZugriff.Items.Add(gx('1974:110=einen Prüfauftrag drucken'));
  PrgZugriff.Items.Add(gx('1975:111=Einwaage-Text in einer Analysenart ändern'));
  PrgZugriff.Items.Add(gx('1976:112=Unterauftragnehmer in Analysenart ändern'));
  PrgZugriff.Items.Add(gx('1977:113=Notizen in Analysenart ändern'));
  PrgZugriff.Items.Add(gx('1978:114=Liste xx abrufen'));
  PrgZugriff.Items.Add(gx('1979:115=Liste xx abrufen'));
  PrgZugriff.Items.Add(gx('1980:116=Liste xx abrufen'));
  PrgZugriff.Items.Add(gx('1981:117=Excel-Ausgabe von Analysenwerten abrufen'));
  PrgZugriff.Items.Add(gx('1982:118=Liste einer wählbaren Analyse abrufen'));
  PrgZugriff.Items.Add(gx('1983:119=Alle Prüfberichte eines Kunden abrufen'));
  PrgZugriff.Items.Add(gx('1984:120=Meldung an Veterinäramt abrufen'));
  PrgZugriff.Items.Add(gx('1985:121=Excel-Ausgabe Liste der Schwermetalle'));
  PrgZugriff.Items.Add(gx('1986:122=Analysenauswertung über mehrere Jahre abrufen'));
  PrgZugriff.Items.Add(gx('1987:123=Welcher Kunde hat eine Analyse gehabt'));
  PrgZugriff.Items.Add(gx('1988:124=Anzahl PIs und PBs ermitteln'));
  PrgZugriff.Items.Add(gx('1989:125=Produktbewertung abrufen'));
  PrgZugriff.Items.Add(gx('1990:126=Statistik der Proben abrufen'));
  PrgZugriff.Items.Add(gx('1991:127=Liste der Proben einer Analyse mit rot/gelb/grün'));
  PrgZugriff.Items.Add(gx('1992:128=Liste xx abrufen'));
  PrgZugriff.Items.Add(gx('1993:129=Liste xx abrufen'));
  PrgZugriff.Items.Add(gx('1994:130=Liste xx abrufen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5525:199=Programmiererzugriff erlauben'));     //MD 27.09.2011
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5397:200=allgemeine Infos bearbeiten'));
  PrgZugriff.Items.Add(gx('5398:201=allgemeine Infos ändern'));
  PrgZugriff.Items.Add(gx('5399:202=allgemeine Infos anlegen oder löschen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5422:209=LaFaktu starten'));
  PrgZugriff.Items.Add(gx('5407:210=einen Briefkopf bearbeiten'));
  PrgZugriff.Items.Add(gx('5408:211=Fibu-Übergabe ausführen'));
  PrgZugriff.Items.Add(gx('5409:212=Rechnungsausgangsliste abrufen'));
  PrgZugriff.Items.Add(gx('5410:213=Prüfauftrag-Nummernliste abrufen'));
  PrgZugriff.Items.Add(gx('5411:214=Kundenumsatzliste abrufen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5412:220=Angebote aufrufen'));
  PrgZugriff.Items.Add(gx('5413:221=ein neues Angebot erstellen'));
  PrgZugriff.Items.Add(gx('5414:222=ein Angebot öffnen'));
  PrgZugriff.Items.Add(gx('5415:223=ein Angebot ändern/löschen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5416:230=Rechnungen aufrufen'));
  PrgZugriff.Items.Add(gx('5417:231=eine neue allgemeine Rechnung erstellen'));
  PrgZugriff.Items.Add(gx('5418:232=eine Rechnung öffnen'));
  PrgZugriff.Items.Add(gx('5419:233=eine Rechnung ändern/löschen'));
  PrgZugriff.Items.Add(gx('5420:234=eine neue Prüfauftrag-Rechnung anlegen'));
  PrgZugriff.Items.Add(gx('5421:235=eine neue Gutschrift anlegen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5467:240=LaBest starten'));
  PrgZugriff.Items.Add(gx('5468:241=einen Briefkopf bearbeiten'));
  PrgZugriff.Items.Add(gx('5469:242=Artikelverwaltung aufrufen'));
  PrgZugriff.Items.Add(gx('5470:243=Artikel eingeben/korrigieren'));
  PrgZugriff.Items.Add(gx('5471:244=Lieferanten aufrufen'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5472:250=eine Bestellung hinzufügen'));
  PrgZugriff.Items.Add(gx('5473:251=eine Bestellliste abrufen'));
  PrgZugriff.Items.Add(gx('5474:252=eine Bestellung korrigieren/löschen'));
  PrgZugriff.Items.Add(gx('5475:253=eine Bestellung zusammenfassen'));
  PrgZugriff.Items.Add(gx('5476:254=eine Bestellung drucken/absenden'));
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add(gx('5665:260=Kundenadressdaten und Ansprechpartner editieren'));
  PrgZugriff.Items.Add(gx('5666:261=Kundenstatus editieren'));
  PrgZugriff.Items.Add(gx('5667:262=Kundensprache ändern'));
  PrgZugriff.Items.Add(gx('5668:263=Berichtsanschrift editieren'));
  PrgZugriff.Items.Add('');
  // MS 22.01.2018 Beginn
  PrgZugriff.Items.Add('264=CSM - Versand');
  PrgZugriff.Items.Add('265=CSM - Email-Adressen Anlegen/Bearbeiten/Löschen');
  // MS 22.01.2018 Ende
  // MS 29.01.2018 Beginn
  PrgZugriff.Items.Add('');
  PrgZugriff.Items.Add('266=Laborliste');
  // MS 29.01.2018 Ende
  // MS 16.04.2018 Beginn
  PrgZugriff.Items.Add('267=Standardtext-Prüfbericht');
  // MS 16.04.2018 Ende
  // MS 06.08.2018 Beginn
  PrgZugriff.Items.Add('268=Pollenanalyse-Setzen');
  // MS 06.08.2018 Ende
  // MS 30.09.2019 Beginn
  PrgZugriff.Items.Add('269=PI- und Analysen-Status ändern');
  // MS 30.09.2019 Ende
  // MS 27.04.2020
  PrgZugriff.Items.Add('270=Analysen-Parameter für Kunden eintragen');
  // MS 23.07.2020
  PrgZugriff.Items.Add('271=Prognosen-Kalkulation in DB prüfen');
  // MS 03.08.2020
  PrgZugriff.Items.Add('272=Import aus Global-LIMS');
  // MS 17.11.2020
  PrgZugriff.Items.Add('273=Preisverwaltung');
  // MS 15.01.2021
  PrgZugriff.Items.Add('274=Zusatztexte im Ergebnis-Formular');
  // MS 10.02.2021
  PrgZugriff.Items.Add('275=Wirkstoffe Anlegen/Ändern');
  // MS 10.02.2021
  PrgZugriff.Items.Add('276=Wirkstoffe im Ergebnis-Formular Anlegen/Ändern');
  // MS 28.09.2021
  PrgZugriff.Items.Add('277=Ergebnis-Max-Werte im Eintragen/Ändern');
  // MS 06.01.2022
  PrgZugriff.Items.Add('278=Fehlende Performance-Info DB-Einträge anlegen');
  // MS 15.02.2022
  PrgZugriff.Items.Add('279=Lafaktu-Export');
  // MS 12.02.2022
  PrgZugriff.Items.Add('280=Prüfaufträge');
  // MS 16.01.2023
  PrgZugriff.Items.Add('281=DB-Auswahl');
  // MS 30.01.2023
  PrgZugriff.Items.Add('282=Versand-BCC-Email-Adresse');
  // MS 09.05.2023
  PrgZugriff.Items.Add('283=Proben abschliessen');
  // MS 12.12.2023
  PrgZugriff.Items.Add('284=AI-Felder im Kundenstamm ändern');
  // MS 22.05.2024
  PrgZugriff.Items.Add('285=Fehlende PA nachtragen');
  // MS 29.05.2024
  PrgZugriff.Items.Add('286=Barcode-Etikett ändern');
  // MS 16.01.2025
  PrgZugriff.Items.Add('287=WIP-Daten erzeugen');
  // MS 04.05.2026
  PrgZugriff.Items.Add('288=A-Version-Text');

  MaxIn:=0;
  SetFeld(KurzName,-1,0);
  SetFeld(Kuerzel ,-1,0);
  SetFeld(NachName,0,0);
  SetFeld(VorName ,0,0);
  SetFeld(Strasse ,0,0);
  SetFeld(Plz     ,0,0);
  SetFeld(Ort     ,0,0);
  SetFeld(Telefon ,0,0);
  SetFeld(Handy   ,0,0);
  SetFeld(Telefax ,0,0);
  SetFeld(Email   ,0,0);
  SetFeld(FirmenPersonalNummer,1,3);
  SetFeld(Selektion,1,0);
  SetFeld(Laborleiter,1,0);
  SetFeld(Laborant,1,0);                                                        //MD 18.01.2012
  SetFeld(FunktionD,1,0);
  SetFeld(FunktionE,1,0);
  SetFeld(UnterschriftBild,1,0);
  SetFeld(PersonalFoto,1,0);
  SetFeld(Eintritt,1,0);
  SetFeld(Austritt,1,0);
  SetFeld(Bemerkung,1,8);
  SetFeld(PrgZugriff,2,9);

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  TabPage.ActivePageIndex:=0;
  ActiveControl:=KurzName;
  StatusZeile.Panels.Items[1].Text:='';

  Load(snr);
  Merk:=Data;
  Caption:=gx('1995:Eingabe des Mitarbeiters ')+Stri(Data.Nummer)+' '+
                  Strip(Kurzname.Text);
  Show;
end;

procedure TLegEin.Checkinput(Sender: TObject; Control:integer);
var i,AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
          if Sender=ErrButton then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else AktIn:=MaxIn-2;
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
    210 : begin Fertig(Sender);  exit; end;
     27,
    220 : begin Abbruch(Sender); exit; end;
    216 : CheckJobChange(NetJobNr);
  end;
  if AktIn=0 then exit;
  if InArr[AktIn].PageIndex>=0
    then TabPage.ActivePageIndex:=InArr[AktIn].PageIndex;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TLegEin.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TLegEin.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TLegEin.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TLegEin.DrButtonClick(Sender: TObject);
var control : integer;
    Sofortdruck : boolean;
    procedure Einzelliste;
        var i, anzBerech : integer;
            Drucker : TDru;
            st : string;
            procedure Newkopf;
            begin
              with Drucker do
                begin
                  StartPage(2,WFix.DruckerOffset[1].x,WFix.DruckerOffset[1].y);
                  PrintStand(gx('1996:Mitarbeiter - Stammsatz'));
                  PrintWord(gx('1997:Mitarbeiter ')+' '+Stri(Data.Nummer)+' ');
                  SetStyle(1,0,0);
                  PrintWord(Strip(Data.Kuerzel));
                  SetStyle(-1,0,0);
                  PrintWord('  '+Strip(Data.Kurzname));
                  PrintNr:=7;
                end;
            end;
        begin
          Drucker:=TDru.Create();
          with Drucker,Data do
            begin
              Reset(0);
              Titel:=gx('1998:Mitarbeiter');
              Newkopf;
              SetSchrift(30,0,0,''); // verkleinert
              PrintXYR(80,-1,gx('1999:letzte Änderung : ')+DateTimeToStr(Aenderungsdat));
              SetSchrift(40,0,0,''); // wieder normal
              PrintTab(1);
              PrintLine(' '+gx('2000:Mitarbeiternummer  : ')+Stri(Nummer));
              PrintLine(' '+gx('2001:Kuerzel            : ')+Strip(Kuerzel));
              PrintLine(' '+gx('2002:Name               : ')+Strip(Vorname)+' '+Strip(Nachname));
              PrintLine(' '+gx('2003:Straße             : ')+Strip(Strasse));
              st:=Strip(Plz);
              if Length(st)>0 then st:=st+' ';
              PrintLine(' '+gx('2004:PLZ Ort            : ')+st+Strip(Ort));
              PrintLine(' '+gx('2005:Telefon            : ')+Strip(Telefon));
              PrintLine(' '+gx('2006:Handy              : ')+Strip(Handy));
              PrintLine(' '+gx('2007:Telefax            : ')+Strip(Telefax));
              PrintLine(' '+gx('2008:eMail-Adresse      : ')+Strip(Email));
              PrintNewline;
              PrintLine(' '+gx('2009:Selektion          : ')+Strip(Selektion));
              PrintNewline;
              PrintLine(' '+gx('2010:Eintritt : ') + DatumStri(Eintritt) +
                        '  -  '+gx('2011:Austritt : ') + DatumStri(Austritt));
              PrintNewline;
              PrintLine(' _____________ Berechtigungsliste für LaDIS/LaFAKTU _____________');
              anzBerech := 0;
              for i:=0 to PrgZugriff.Items.Count-1 do
              begin
                if PrgZugriff.Checked[i] then
                begin
                  anzBerech := anzBerech + 1;
                  if PrintNr>65 then
                  begin
                    RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
                    PrintNewpage;
                    Newkopf;
                  end;
                  PrintXY(1,PrintNr,' '+PrgZugriff.Items[i]);
                  if PrgZugriff.Checked[i] then
                    PrintXY(61,PrintNr,'ja');
                  PrintNewline;
                end;
              end;
              PrintNewline;
              PrintLine(' * Anzahl der Elemente in der Liste: ' + Stri(anzBerech)+' *');
              RahmenXY(1,7,80,PrintNr-1,1,0,0);   // Rahmen um den Datenblock
              // XF 26.10.2016 Beginn - Unterschrift
              PrintNewline;
              PrintXY(5,PrintNr,'____________________');
              PrintXY(30,PrintNr,'______________________________');
              PrintXY(10,PrintNr+1,'Datum');
              PrintXY(35,PrintNr+1,'Unterschrift');
              // XF 26.10.2016 Ende

              // XF 26.10.2016 Beginn - Ulrich Willers ==> Wir möchten dieses Block nicht mehr...
              {
              PrintNewPage;
              StatusZeile.Panels[1].Text:=gx('2012:Ausdruck per Drucker-Symbol zur Dokumentation');
              DokumentFormPerHardcopy(Drucker,self,TabPage,
                        gx('2013:Bildschirm-Ausdrucke des Mitarbeiters'),
                        gx('2014:Nr ')+Stri(Nummer)+' '+Strip(Data.NachName)+','+Strip(Data.Vorname));
              }
              // XF 26.10.2016 Ende
            end;
          if Sofortdruck and false
            then Drucker.Print
            else Drucker.Preview;
          Drucker.Free;
        end;
begin
  SofortDruck:=true;
  if Sender=OkButton
    then
      begin
        WinClr(gx('2015:Datensatz dokumentieren'));
        WinSet(gx('2016:Dieser Datensatz sollte nun zur Dokumentation'));
        WinSet(gx('2017:ausgedruckt werden. Klicken Sie auf OK, um den'));
        WinSet(gx('2018:soeben eingegebenen Datensatz auf dem Standarddrucker'));
        WinSet(gx('2019:auszugeben.'));
        WinShowIcon(2,3,control);
        if control<>0 then exit;
      end;
  Einzelliste;
  if SofortDruck then begin end;

end;

procedure TLegEin.HardcopyClick(Sender: TObject);
begin
  StatusZeile.Panels.Items[1].Text:='';
  Delay(0);
  Print;
end;

procedure TLegEin.Button1Click(Sender: TObject);
var
  mDir : string;
begin
   if SelectDirectory('Pfad für Prüfbericht-PDF', '', mDir) then
   begin
     FMitarbeiterOrdnerData.qrOrdnerMA.Edit;
     FMitarbeiterOrdnerData.qrOrdnerMA['PB_Pfad'] := mDir;
  end;

end;

procedure TLegEin.ButtonMouseDown(Sender: TObject;
                   Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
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

procedure TLegEin.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('2020:Mitarbeiter - Eingabe'));
end;

procedure TLegEin.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

procedure TLegEin.FotoLabelDblClick(Sender: TObject);
var control : integer;
    st,fn : string;
begin
  OpenPictureDialog1.Filter:=gx('2021:Bilddateien|*.jpg;*.bmp');
  OpenPictureDialog1.InitialDir:=NormDirVz+'PERSON\BILDER';   //##
  OpenPictureDialog1.Title:=gx('2022:Personal-Passbild suchen');
  OpenPictureDialog1.FileName:=PersonalFoto.Text;
  OpenPictureDialog1.DefaultExt:='JPG';     //##
  if OpenPictureDialog1.Execute
    then
      begin
        st:=OpenPictureDialog1.FileName;
        fn:=NormDirVz+'PERSON\BILDER\'+ExtractFilename(st);  //##
        if Ups(st)<>Ups(fn)
          then
            begin
              WinClr(sx1(gx('2023:Foto für %1 gefunden'),NachName.Text));
              WinSet(gx('2024:Dieses Foto kann jetzt in den Bilderordner kopiert werden.'));
              WinSet(gx('2025:Kopieren ?'));
              WinShowIcon(1,3,control);
              if control=0
                then Copyfile(PCHar(st),PChar(fn),false)
                else st:='';
            end;
        if Length(st)>0
          then
            begin
              PersonalFoto.Text:=ExtractFilename(st);
              FotoAnzeige1(PersonalFoto.Text);
            end;
      end;

end;

procedure TLegEin.UnterschriftBildDblClick(Sender: TObject);
var control : integer;
    st,fn : string;
begin
  OpenPictureDialog1.Filter:=gx('2026:Bilddateien|*.jpg;*.bmp');
  OpenPictureDialog1.InitialDir:=NormDirVz+'PERSON\SIGN';  //##
  OpenPictureDialog1.Title:=gx('2027:Unterschrift-Bilddatei suchen');
  OpenPictureDialog1.FileName:=UnterschriftBild.Text;
  OpenPictureDialog1.DefaultExt:='JPG';   //##
  if OpenPictureDialog1.Execute
    then
      begin
        st:=OpenPictureDialog1.FileName;
        fn:=NormDirVz+'PERSON\SIGN\'+ExtractFilename(st);  //##
        if Ups(st)<>Ups(fn)
          then
            begin
              WinClr(sx1(gx('2028:Unterschrift für %1 gefunden'),NachName.Text));
              WinSet(gx('2029:Diese Grafik kann jetzt in den Unterschriftenordner kopiert werden.'));
              WinSet(gx('2030:Kopieren ?'));
              WinShowIcon(1,3,control);
              if control=0
                then
                  begin
                    Copyfile(PCHar(st),PChar(fn),false);
                    UnterschriftBild.Text:=ExtractFilename(fn);
                    ZurInfo(gx('2031:Fertig.'));
                  end;
            end
          else UnterschriftBild.Text:=ExtractFilename(fn);
      end;
end;

procedure TLegEin.KennwortButtonClick(Sender: TObject);
var st : astring;
begin
  if CheckZugriffT(8)=false then exit;
  //if Isset(1,MainLeg.Erlaubt)=false then exit;
  st:=Passmuxs(Data.Kennwort);
  st:=Strip(InputBoxE(gx('2032:Kennwort für ')+Kurzname.Text,gx('2033:Kennwort eingeben:'),Strip(st)));
  st:=Copy(st+Space(20),1,Sizeof(Data.Kennwort));
  st:=Passmuxs(st);
  Move(st[1],Data.Kennwort,Sizeof(Data.Kennwort));
end;

procedure TLegEin.SpeedButton1Click(Sender: TObject);
var i : integer;
begin
  for i:=0 to PrgZugriff.Items.Count-1 do
    if PrgZugriff.ItemEnabled[i] then PrgZugriff.Checked[i]:=true;
end;

procedure TLegEin.SpeedButton2Click(Sender: TObject);
var i : integer;
begin
  for i:=0 to PrgZugriff.Items.Count-1 do
    PrgZugriff.Checked[i]:=false;
end;

procedure TLegEin.AnschreibenButtonClick(Sender: TObject);
var i,j : integer;
    fn,st : string;
    Drucker : TDru;
    Stl : TStringlist;
    function Uebersetze(st:string) : string;
    var i : integer;
    begin
        i:=Pos('^01',st);
        if i>0 then begin Delete(st,i,3); Insert(Stri(Data.Nummer),st,i); end;
        i:=Pos('^02',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Nachname),st,i); end;
        i:=Pos('^03',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Vorname),st,i); end;
        i:=Pos('^04',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Strasse),st,i); end;
        i:=Pos('^05',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Plz),st,i); end;
        i:=Pos('^06',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Ort),st,i); end;
        i:=Pos('^07',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Kuerzel),st,i); end;
        i:=Pos('^08',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Email),st,i); end;
        i:=Pos('^09',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Funktion),st,i); end;
        i:=Pos('^10',st);
        if i>0 then begin Delete(st,i,3); Insert(Passmuxs(Strip(Data.Kennwort)),st,i); end;
        i:=Pos('^11',st);
        if i>0 then begin Delete(st,i,3); Insert(Stri(Data.Laborleiter),st,i); end;
        i:=Pos('^12',st);
        if i>0 then begin Delete(st,i,3); Insert(Stri(Data.TaetigkeitKz),st,i); end;
        i:=Pos('^13',st);
        if i>0 then begin Delete(st,i,3); Insert(Strip(Data.Funktion),st,i); end;
      Result:=st;
    end;
begin
  SaveButton.Click;
  ActiveControl:=OkButton;
  fn:=NormDirVz+'PNTEXT.TXT';
  if FileExists(fn)=false
    then begin ZurInfo(fn+' fehlt.'); exit; end;
  Stl:=TStringlist.Create;
  Stl.LoadFromFile(fn);
  Drucker:=TDru.Create();
  Drucker.Reset(0);
  Drucker.Titel:='PN'+Stri(Data.Nummer);
  with Drucker do
    begin
      StartPage(2,0,0);
      SetSchrift(40,0,0,'Arial');
      PrintXY(1,14,Strip(Data.Vorname)+' '+Strip(Data.Nachname));
      PrintXY(1,16,Strip(Data.Strasse));
      PrintXY(1,18,Strip(Data.Plz)+' '+Strip(Data.Ort));
      PrintXY(60,18,'Datum: '+Datum);
      for i:=0 to Stl.Count-1 do
        begin
          PrintXY(1,23+i,'');
          st:=Stl[i];
          st:=Uebersetze(st);
          repeat
           j:=Pos('#',st);
           if j>0
            then
              begin
                if Copy(st,j,3)='#F+'
                  then begin PrintWord(Copy(st,1,j-1)); Delete(st,1,j+2); SetStyle(1,0,0); end;
                if Copy(st,j,3)='#F-'
                  then begin PrintWord(Copy(st,1,j-1)); Delete(st,1,j+2); SetStyle(-1,0,0); end;
                if Copy(st,j,3)='#U+'
                  then begin PrintWord(Copy(st,1,j-1)); Delete(st,1,j+2); SetStyle(0,1,0); end;
                if Copy(st,j,3)='#U-'
                  then begin PrintWord(Copy(st,1,j-1)); Delete(st,1,j+2); SetStyle(0,-1,0); end;
              end;
          until j=0;
          PrintWord(st);
          PrintNewline;
        end;
    end;
  Drucker.Preview;
  Drucker.Free;
  Stl.Free;
end;

procedure TLegEin.KennwortNeuButtonClick(Sender: TObject);
var i,control,offs,bis,x : integer;
    c6 : ARRAY[1..6] of char;   //char6;
    z1,z2,z3 : integer;
    st : astring;
begin
  if CheckZugriffT(8)=false then exit;
  SaveButton.Click;
  ActiveControl:=OkButton;
  WinClr(gx('5560:Kennwort würfeln'));
  WinSet(gx('5561:Diese Funktion würfelt ein neues Kennwort und ersetzt'));
  WinSet(gx('5562:damit das bisher gespeicherte Kennwort.'));
  WinSet(gx('5563:Soll wirklich ein neues Kennwort erzeugt werden?'));
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  Blank(c6,Sizeof(c6));
  Randomize;
  z1:=0; z2:=0; z3:=0;
  for i:=1 to 6 do
    begin
      offs:=0; bis:=26+26+10;
      case i of
       1..4 : begin offs:=0; bis:=9; end;  // 0
       5 : begin offs:=36; bis:=25; end;    // a
       6 : begin offs:=10; bis:=25; end;    // A
      end;
      x:=random(bis)+offs;

      case x of
         0..9 : begin z1:=z1+1; c6[i]:=Chr(x+48);    end; // 0..9
       10..35 : begin z2:=z2+1; c6[i]:=Chr(x-10+64); end; // A..Z
       36..61 : begin z3:=z3+1; c6[i]:=Chr(x-36+96); end; // a..z
       else c6[i]:='*';
      end;
    end;
  if (z1=0) or (z2=0) or (z3=0)
    then ZurInfo(gx('5567:Unsicher: ')+c6);
  WinClr(gx('5564:Kennwort gewürfelt'));
  WinSet(gx('5565:Das neue Kennwort lautet : ')+c6);
  WinSet(gx('5566:Dieses wird jetzt im Personalstamm eingetragen.'));
  WinShowIcon(2,1,control);
  if control=0
    then
      begin
        st:=Copy(c6+Space(10),1,Sizeof(Data.Kennwort));
        st:=Passmuxs(st);
        Move(st[1],Data.Kennwort,Sizeof(Data.Kennwort));
        SaveButton.Click;
      end;
end;
{s.d.g.}
end.
