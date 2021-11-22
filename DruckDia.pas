{ DruckDia.pas: ISEB E. Suhling, Birkenweg 10a, 27721 Ritterhude, 04292/819155
                Beginn : 15.08.1999
                Stand  : 25.03.2000
                Neues Druckersystem mit den Units
                  - Druck1        Schnittstelle für Programme, merken im Stream
                  - DruckDia      Dialog-Abfrage und Aufruf DruPage oder Preview
                  - DruPage       eigentlicher Druck auf Drucker
                  - Preview       für Vorschau auf Bildschirm
                druckt ohne Abstürze, ganz variabel und schnell ! }

unit DruckDia;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Buttons, DruPage, Menus, uPDF, uPoaPara, Typen, uWirkstoffProbenAnalyse,
  uProbenAnalysePDF;

type
  TMethod = procedure of object;
  TDruckDialog = class(TForm)
    AuswahlRadio: TRadioGroup;
    DruBox: TGroupBox;
    CheckAlles: TCheckBox;
    DrBereich: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    VonSeiteEdit: TEdit;
    BisSeiteEdit: TEdit;
    CheckRueckwaerts: TCheckBox;
    Label3: TLabel;
    CopyEdit: TEdit;
    AnzBox: TGroupBox;
    CheckAnzUebersicht: TCheckBox;
    CheckNeuFenster: TCheckBox;
    AnzOkButton: TButton;
    Panel1: TPanel;
    AnzeigeSeiteEdit: TEdit;
    Label5: TLabel;
    LeftTabButton: TSpeedButton;
    LeftButton: TSpeedButton;
    RightButton: TSpeedButton;
    RightTabButton: TSpeedButton;
    AnzAbbruchButton: TButton;
    DruOkButton: TButton;
    DruAbbruchButton: TButton;
    DruckerAuswahlButton: TButton;
    PrinterSetupDialog1: TPrinterSetupDialog;
    DruckerName: TLabel;
    LabelAnzahl: TLabel;
    PopupMenu1: TPopupMenu;
    SpeichernallerDruckseiten1: TMenuItem;
    LadeneinesDruckspeichers1: TMenuItem;
    SaveDialog1: TSaveDialog;
    OpenDialog1: TOpenDialog;
    PopSeiteLoeschen: TMenuItem;
    MehrfachDrucken1: TMenuItem;
    ArchivBox: TCheckBox;
    //procedure Init(S : TFileStream);
    procedure Init(DruckerNr:integer; fn : string; aPOA_Liste : TPoaList; aSprachen : TStringlist);
    procedure FormCreate(Sender: TObject);
    procedure CheckAllesClick(Sender: TObject);
    procedure LeftTabButtonClick(Sender: TObject);
    procedure LeftButtonClick(Sender: TObject);
    procedure RightButtonClick(Sender: TObject);
    procedure RightTabButtonClick(Sender: TObject);
    procedure DruAbbruchButtonClick(Sender: TObject);
    procedure AnzOkButtonClick(Sender: TObject);
    procedure DruckerAuswahlButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure DruOkButtonClick(Sender: TObject);
    procedure AuswahlRadioClick(Sender: TObject);
    procedure CheckNeuFensterClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SpeichernallerDruckseiten1Click(Sender: TObject);
    procedure LadeneinesDruckspeichers1Click(Sender: TObject);
    procedure PopSeiteLoeschenClick(Sender: TObject);
    procedure MehrfachDrucken1Click(Sender: TObject);
    procedure WMSteuerung(var iMessage: TWMChar); message WM_USER+1;
    procedure FormDestroy(Sender: TObject);
  private
    { Private-Deklarationen }
    MaxSeitenzahl : integer;
    AnzUnterJobs : integer;
    PleaseGoToPageNr : integer;
    UnterJobs : array [1..100] of record
                                      Free : TMethod;
                                      Focus : TMethod;
                                      SeiteNr : integer;
                                  end;
    //PStream : TMemoryStream;
    PStream : TFileStream;
    DruckerNummer : integer;
    fConString: string;
    fWirkstoffListPDF: TDatenProbenAnalysePDF_List;
    fBrukerListPDF: TDatenProbenAnalysePDF_List;
  public
    { Public-Deklarationen }
    Titel : string;
    FileName : string;
    POA_Liste : TPoaList;
    ZielTyp : TZielTyp;
    Sprachen : TStringlist;
    // MS 11.02.2021
    property ConString : string read fConString write fConString;
    property WirkstoffListPDF: TDatenProbenAnalysePDF_List read fWirkstoffListPDF write fWirkstoffListPDF;
    property BrukerListPDF: TDatenProbenAnalysePDF_List read fBrukerListPDF write fBrukerListPDF;
  end;


implementation

uses Preview, Sonstig, Printers, Calls;

{$R *.DFM}

procedure TDruckDialog.AuswahlRadioClick(Sender: TObject);
begin
  if AuswahlRadio.ItemIndex=0
    then
      begin
        AnzBox.Visible:=false;
        DruBox.Visible:=true;
        ActiveControl:=DruOkButton;
      end
    else
      begin
        AnzBox.Visible:=true;
        DruBox.Visible:=false;
        ActiveControl:=AnzOkButton;
      end;
  AnzOkButton.Caption:=gx('1426:&Anzeigen');
  DruOkButton.Caption:=gx('1427:Dr&ucken');
end;

procedure TDruckDialog.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  MaxSeitenzahl:=0;
  AnzUnterJobs:=0;
  ClientHeight:=162; ClientWidth:=402;
  Top:=0; Left:=Screen.Width-Width;
  AnzBox.Left:=136;
  AnzBox.Top:=8;
  DruBox.Left:=136;
  DruBox.Top:=8;
  VonSeiteEdit.Text:='';
  BisSeiteEdit.Text:='';
  DruckerName.Caption:='';
  PleaseGotoPageNr:=0;
  AuswahlRadio.ItemIndex:=1;  // als Standard belegen
  AuswahlRadioClick(Sender);
  CheckAllesClick(Sender);
  Sprachen := TStringlist.Create;
  POA_Liste := TPoaList.Create;
  fWirkstoffListPDF := TDatenProbenAnalysePDF_List.Create;
  fBrukerListPDF := TDatenProbenAnalysePDF_List.Create;
end;

procedure TDruckDialog.FormDestroy(Sender: TObject);
begin
  fWirkstoffListPDF.Free;
  fBrukerListPDF.Free;
  POA_Liste.Free;
  Sprachen.Free;
end;

//procedure TDruckDialog.Init(S : TFileStream);
procedure TDruckDialog.Init(DruckerNr:integer; fn : string; aPOA_Liste : TPoaList; aSprachen : TStringlist);
var ArchivierungsDoppel : boolean;
begin
  POA_Liste.Assign(aPOA_Liste);
  if Assigned(aSprachen) then
    Sprachen.Assign(aSprachen);
  ArchivierungsDoppel:=(DruckerNr and $10)>0;  // ab 18.01.07 mit Archiv
  DruckerNr:=DruckerNr and $0f;                // Archivierungsbit löschen
  DruckerNummer:=DruckerNr;
  ArchivBox.Checked:=ArchivierungsDoppel;
  FileName:=fn;
  Sonstig.SetPrinterNr(DruckerNummer);      // steht in Sonstig.pas zur Drucker-Auswahl
                                            // vorab einmal einstellen, ist umstellbar
  PStream:=TFileStream.Create(fn,fmOpenRead or fmShareDenyNone);
  try
    //S.Position:=0;
    //PStream.LoadFromStream(S);  // echte Kopie erzeugen, S kann freigegeben werden
    PStream.Position:=0;
    if PStream.Size<4
      then MaxSeitenzahl:=0
      else
        PStream.ReadBuffer(MaxSeitenzahl,SizeOf(MaxSeitenzahl));
  except
    MaxSeitenzahl:=0;
  end;
  if MaxSeitenzahl=0 then begin Close; exit; end;  // nichts zu drucken
  VonSeiteEdit.Text:=IntToStr(1);
  BisSeiteEdit.Text:=IntToStr(MaxSeitenzahl);
  //Printer.PrinterIndex:=-1;
  DruckerName.Caption:=Printer.Printers[Printer.PrinterIndex];
  LabelAnzahl.Caption:=gx('1428:von ')+IntToStr(MaxSeitenZahl);
  if Length(Titel)>0
    then Caption:=gx('1429:Druckerauswahl und Vorschau: ')+Titel;
  //CheckAlles.Caption:='alle Seiten ('+IntToStr(PStream.Size)+' Bytes)'; // test
end;

procedure TDruckDialog.FormClose(Sender: TObject; var Action: TCloseAction);
var i : integer;
begin
  for i:=1 to AnzUnterJobs do
    if UnterJobs[i].SeiteNr>0
      then
        try
          UnterJobs[i].Free;
        finally
        end;
  AnzUnterJobs:=0;
  Action:=caFree;
  FreeAndNil(PStream);
  try
    DeleteFile(FileName);  // Datei nun löschen
    except
    PStream:=nil;          // nicht mehr notwendig, aber Meldung unterdrücken
  end;
end;

procedure TDruckDialog.CheckAllesClick(Sender: TObject);
begin
  DrBereich.Enabled:=not(CheckAlles.Checked);
  if CheckAlles.Checked
    then
      begin
        DrBereich.Font.Color:=clGray;
        VonSeiteEdit.Text:=IntToStr(1);
        BisSeiteEdit.Text:=IntToStr(MaxSeitenzahl);
      end
    else DrBereich.Font.Color:=clWindowText;
end;

procedure TDruckDialog.LeftTabButtonClick(Sender: TObject);
begin
  AnzeigeSeiteEdit.Text:=IntToStr(1);
  AnzOkButtonClick(Sender);
end;

procedure TDruckDialog.LeftButtonClick(Sender: TObject);
var i,j : integer;
begin
  Val(AnzeigeSeiteEdit.Text,i,j);
  if i>1 then i:=i-1 else i:=1;
  AnzeigeSeiteEdit.Text:=IntToStr(i);
  AnzOkButtonClick(Sender);
end;

procedure TDruckDialog.RightButtonClick(Sender: TObject);
var i,j : integer;
begin
  Val(AnzeigeSeiteEdit.Text,i,j);
  if i<MaxSeitenzahl then i:=i+1 else i:=MaxSeitenzahl;
  AnzeigeSeiteEdit.Text:=IntToStr(i);
  AnzOkButtonClick(Sender);
end;

procedure TDruckDialog.RightTabButtonClick(Sender: TObject);
begin
  AnzeigeSeiteEdit.Text:=IntToStr(MaxSeitenzahl);
  AnzOkButtonClick(Sender);
end;

procedure TDruckDialog.DruAbbruchButtonClick(Sender: TObject);
begin
  Close;        // Fenster schließen sich über onclose
end;

procedure TDruckDialog.DruckerAuswahlButtonClick(Sender: TObject);
begin
  PrinterSetupDialog1.Execute;
  DruckerName.Caption:=Printer.Printers[Printer.PrinterIndex];
end;

procedure TDruckDialog.AnzOkButtonClick(Sender: TObject);
var i,j,z,nr : integer;
    Preview : TPrev;
begin
  if not(CheckNeuFenster.Checked)
    then                                        // erst die alte Anzeige löschen
      begin
        for i:=1 to AnzUnterJobs do
          if UnterJobs[i].SeiteNr>0
            then
              try
                UnterJobs[i].Free;   // es könnte sein, daß es schon zu ist
              finally
              end;
          AnzUnterJobs:=0;
        end;

  Val(AnzeigeSeiteEdit.Text,i,j);
  if (i<1) or (i>MaxSeitenzahl) then exit;
  for j:=1 to AnzUnterJobs do
    if UnterJobs[j].SeiteNr=i
      then
        begin
          try
            UnterJobs[j].Focus;
            exit;
          except
            UnterJobs[j].SeiteNr:=0;  // bereits geschlossene Seite
          end;
        end;
  if AnzUnterJobs=100
    then
      begin
        try
          UnterJobs[AnzUnterJobs].Free;
        except
          UnterJobs[AnzUnterJobs].SeiteNr:=0;  // bereits geschlossene Seite
        end;
        AnzUnterJobs:=AnzUnterJobs-1;
      end;
  nr:=0;
  for j:=1 to AnzUnterJobs do
    if UnterJobs[j].SeiteNr=0 then begin nr:=j; break; end;
  if nr=0
    then
      begin
        if AnzUnterJobs<100 then AnzUnterJobs:=AnzUnterJobs+1;
        nr:=AnzUnterJobs;
      end;
  Application.CreateForm(TPrev,Preview);
  UnterJobs[nr].SeiteNr:=i;
  UnterJobs[nr].Free:=Preview.Free; // oder Close;
  UnterJobs[nr].Focus:=Preview.SetFocus;
  if not(CheckNeuFenster.Checked)
    then
      begin
//      AnzUnterJobs:=0;           // doch nicht eintragen in Liste
        Preview.PleaseFree:=true;  // wird sich selbst freigeben
      end;

  Val(CopyEdit.Text,z,j);
  Preview.AnzahlKopien:=z;
  Preview.SeiteNr:=i;
  Preview.MaxSeiten:=MaxSeitenzahl;
  Preview.DruckerNummer:=DruckerNummer;
  Preview.ArchivierungsDoppel:=ArchivBox.Checked;
  //Preview.VStream:=TMemoryStream.Create;
  //Preview.VStream.LoadFromStream(PStream);
  Preview.VStream:=PStream;  // nur den Zeiger weitergeben
  Preview.Titel:=Titel;
  Preview.Filename:=FileName;
  //Preview.ParentWunschSeite:=Addr(PleaseGotoPageNr);  nicht mehr mit message
  Preview.UebersichtBox.Checked:=CheckAnzUebersicht.Checked;
  Preview.ParentHandle:=self.Handle;  // übergeordnetes Fenster
  Preview.LfdSpeicherNr:=nr;
  Preview.AnzeigeSeite(i);

  // Pollenanalyse funktioniert nicht!
  // Gibt es eine Pollenanalyse für den PB?
//  if POA_ID > 0 then
//  begin
    // Pollenanalyse ist vorhanden.
    // Daten an die Druckdaten des PBs anfügen.
    //TPDFdm.ExecutePOA(POA_ID,Sprachen,0,nil,TPDFdm.TZielTyp.Ohne);
//  end;

  Preview.Show; // (i);
end;

procedure TDruckDialog.DruOkButtonClick(Sender: TObject);
var i,Von,Bis,j,z : integer;
    st,sh : string;
    DruckPage : TDruckPage;
begin
  for i:=1 to ParamCount do
    if ParamStr(i)='/NOPRINT' then exit;   //## neu ab 22.10.2004 wg. AFH
  DruOkButton.Enabled:=false;
  DruAbbruchButton.Enabled:=false;
  if CheckAlles.Checked
    then begin Von:=1; Bis:=MaxSeitenzahl; end
    else
      begin
        Val(VonSeiteEdit.Text,Von,j);
        Val(BisSeiteEdit.Text,Bis,j);
      end;
  Cursor:=crHourGlass;
  Application.ProcessMessages;
  if ArchivBox.Checked and (Length(Strip(WFix.DruckerAnschluss[3]))>0)
    then  // Archivierungssystem ist angeschlossen
      begin
        i:=Printer.PrinterIndex;
        Sonstig.SetPrinterNr(3);      // steht in Sonstig.pas zur Drucker-Auswahl

        DruckPage:=TDruckPage.Create;
        try
          DruckPage.Titel:= Titel;
          DruckPage.Sprachen := Sprachen;
          DruckPage.POA_Liste.Assign(self.POA_Liste);
          DruckPage.ZielTyp := ZielTyp;
          DruckPage.ConString := ConString;
          try
            DruckPage.Ausdruck(FileName,Von,Bis,true,1);
          except
            trace('Probleme beim Archiv-Ausdruck von '+Filename);
          end;
        finally
          DruckPage.Free;
        end;

        try
          Printer.PrinterIndex:=i;  // wieder auf vorherigen Drucker schalten
        except
          trace(gx('1430:Probleme mit dem Drucker ')+Stri(i));
          Printer.PrinterIndex:=-1;
        end;
        Application.ProcessMessages;
      end;
  //Sonstig.SetPrinterNr(DruckerNummer); nicht nochmals einstellen, könnte umgestellt worden sein

  DruckPage:=TDruckPage.Create;
  try
    Val(CopyEdit.Text,z,j);
    st:=GetCurrentDir;             // merken, was aktuell ist
    DruckPage.Titel:=Titel;
    // Sichergehen, daß Bruker abgeschaltet ist.
    DruckPage.NurBrukerListPDF := false;
    // Sichergehen, daß Wirkstoffliste abgeschaltet ist.
    DruckPage.NurWirkstoffListPDF := false;
    DruckPage.Sprachen := Sprachen;
    DruckPage.POA_Liste.Assign(self.POA_Liste);
    WirkstoffListPDF.Copy(DruckPage.WirkstoffListPDF);
    BrukerListPDF.Copy(DruckPage.BrukerListPDF);
    DruckPage.ZielTyp := ZielTyp;
    // Eventuell Wirkstoffliste in PB-PDF einbinden
    WirkstoffListPDF.Copy(DruckPage.WirkstoffListPDF, TCopyModeProbenAnalysePDF.cmpapInPbEingebundene);
    BrukerListPDF.Copy(DruckPage.BrukerListPDF, TCopyModeProbenAnalysePDF.cmpapInPbEingebundene);
    DruckPage.ConString := ConString;
    DruckPage.Ausdruck(FileName,Von,Bis,not(CheckRueckwaerts.Checked),z);
  finally
    DruckPage.Free;
  end;

  // Wirkstoffliste drucken?
  if (WirkstoffListPDF.Count > 0)
  then begin
    // Wirkstoffliste als eigenes PDF drucken.
    DruckPage:=TDruckPage.Create;
    try
      // Nur Wirkstoff-PDF drucken
      DruckPage.NurWirkstoffListPDF := true;
      // Sichergehen, daß Bruker abgeschaltet ist.
      DruckPage.NurBrukerListPDF := false;
      WirkstoffListPDF.Copy(DruckPage.WirkstoffListPDF, TCopyModeProbenAnalysePDF.cmpapSeparatePDF);
      DruckPage.ZielTyp := ZielTyp;
      DruckPage.Sprachen := self.Sprachen;
      DruckPage.Titel:= Titel;
      DruckPage.ConString := ConString;
      DruckPage.Ausdruck(FileName,Von,Bis,true,1);
    finally
      DruckPage.Free;
    end;
  end;

  // Brukerliste drucken?
  if (BrukerListPDF.Count > 0)
  then begin
    // Brukerliste als eigenes PDF drucken.
    DruckPage:=TDruckPage.Create;
    try
      // Nur Bruker-PDF drucken
      DruckPage.NurBrukerListPDF := true;
      // Sichergehen, daß Wirkstoffliste abgeschaltet ist.
      DruckPage.NurWirkstoffListPDF := false;
      BrukerListPDF.Copy(DruckPage.BrukerListPDF, TCopyModeProbenAnalysePDF.cmpapSeparatePDF);
      DruckPage.ZielTyp := ZielTyp;
      DruckPage.Sprachen := self.Sprachen;
      DruckPage.Titel:= Titel;
      DruckPage.ConString := ConString;
      DruckPage.Ausdruck(FileName,Von,Bis,true,1);
    finally
      DruckPage.Free;
    end;
  end;


  sh:=GetCurrentDir;             // wurde evtl. umgeschaltet
  if st<>sh
    then SetCurrentDir(st);      // zurückschalten auf ehemaliges Verzeichnis, auch LW
  Cursor:=crDefault;
  DruOkButton.Enabled:=true;
  DruAbbruchButton.Enabled:=true;
  DruAbbruchButton.Caption:=gx('1431:F&ertig');
  if Visible then
    ActiveControl:=DruAbbruchButton;
  close;
end;

procedure TDruckDialog.CheckNeuFensterClick(Sender: TObject);
var i : integer;
begin
  for i:=1 to AnzUnterJobs do
    if UnterJobs[i].SeiteNr>0
      then
        try
          UnterJobs[i].Free;
        finally
        end;
  AnzUnterJobs:=0;
end;

procedure TDruckDialog.FormActivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
  if PleaseGotoPageNr<>0
    then
      begin
        AnzeigeSeiteEdit.Text:=IntToStr(PleaseGotoPageNr);
        PleaseGotoPageNr:=0;
        AnzOkButtonClick(Sender);
      end;
end;

procedure TDruckDialog.SpeichernallerDruckseiten1Click(Sender: TObject);
var st : string;
    fs : TFilestream;
begin
  SaveDialog1.Title:=gx('1432:Speichern dieser Druckseiten');
  GetDir(0,st);
  SaveDialog1.InitialDir:=st;
  SaveDialog1.DefaultExt:='.PES';
  SaveDialog1.Filter:=gx('1433:Druckspeicher (*.pes)|*.PES');
  SaveDialog1.FilterIndex:=1;
  if SaveDialog1.Execute=false then exit;

  st:=Trim(SaveDialog1.FileName);
  if Length(st)=0 then exit;
  if Pos('.',st)=0 then st:=st+'.PES';
  fs:=nil;
  try
    if FileExists(st)=false
      then fs:=TFilestream.Create(st,fmCreate or fmShareDenyNone)
      else fs:=TFilestream.Create(st,fmOpenWrite or fmShareDenyNone);
    PStream.Position:=0;
    fs.Size:=0;
    fs.CopyFrom(PStream,PStream.Size);
    fs.Free;
  except
    if fs<>nil then fs.Free;
    MessageBox(self.Handle,PChar(gx('1434:Das Speichern in ')+st+gx('1435: ist nicht möglich.')),PChar(gx('1436:Fehler beim Speichern')),mb_Ok);
  end;
end;

procedure TDruckDialog.LadeneinesDruckspeichers1Click(Sender: TObject);
var st : string;
begin
  OpenDialog1.Title:=gx('1437:Druckspeicher laden');
  GetDir(0,st);
  OpenDialog1.InitialDir:=st;
  OpenDialog1.DefaultExt:='.PES';
  OpenDialog1.Filter:=gx('1438:Druckspeicher (*.pes)|*.PES');
  OpenDialog1.FilterIndex:=1;
  if OpenDialog1.Execute=false then exit;
  ChDir(st);   // wieder zurück
  st:=Trim(OpenDialog1.FileName);
  if Length(st)=0 then exit;
  if Pos('.',st)=0 then st:=st+'.PES';
  try
    PStream.Free;   // bisherigen Speicher freigeben
    CopyFile(PChar(st),PChar(Filename),false);
    PStream:=TFileStream.Create(FileName,fmOpenReadWrite or fmShareDenyNone);
    //PStream.LoadFromFile(st);
    PStream.Position:=0;
    PStream.ReadBuffer(MaxSeitenzahl,SizeOf(MaxSeitenzahl));
  except
    MaxSeitenzahl:=0;
  end;
  if MaxSeitenzahl=0
    then
      begin
        Close;    // nichts zu drucken
        //ZurInfo('Die Datei '+st+' enthält keine Druckseiten.');
        exit;
      end;
  VonSeiteEdit.Text:=IntToStr(1);
  BisSeiteEdit.Text:=IntToStr(MaxSeitenzahl);
  AnzeigeSeiteEdit.Text:='1';
  LabelAnzahl.Caption:=gx('1439:von ')+IntToStr(MaxSeitenZahl);
  Titel:=st;
  if Length(Titel)>0
    then Caption:=gx('1440:Druckerauswahl und Vorschau: ')+Titel;
  //CheckAlles.Caption:='alle Seiten ('+IntToStr(PStream.Size)+' Bytes)'; // test

end;

procedure TDruckDialog.PopSeiteLoeschenClick(Sender: TObject);
var i,pp,mx,k,Seite : integer;
    Buf : array [1..10240] of byte;
begin
  Seite:=StrToInt(Trim(InputBox(gx('1441:Seite entfernen'),gx('1442:Welche Seite (1-')+IntToStr(MaxSeitenZahl)+gx('1443:) entfernen ?'),'')));
  if (Seite<=0) or (Seite>MaxSeitenZahl) then exit;

  PStream.Free;    // nur-lesen
  PStream:=TFileStream.Create(FileName,fmOpenReadWrite or fmShareDenyNone);

  PStream.Position:=0;
  PStream.ReadBuffer(mx,SizeOf(mx));
  if Seite>mx then exit;   // Fehler: Seite gibt es nicht
  i:=0;
  pp:=PStream.Position; k:=0;
  while i<Seite do
    begin
      pp:=pp+k;
      if pp>PStream.Size then exit;
      i:=i+1;
      PStream.Position:=pp;
      PStream.ReadBuffer(k,SizeOf(k));   // Seite ist k Bytes lang
      if k<0 then exit;   // Datenschrott
    end;
  mx:=pp+k;               // bis zum Byte vorher geht diese Seite
  if mx>PStream.Size then exit;   // Datenschrott, Programmierfehler
  while mx<PStream.Size do
    begin
      i:=PStream.Size-mx; if i>Sizeof(Buf) then i:=Sizeof(Buf);
      PStream.Position:=mx;
      PStream.ReadBuffer(Buf,i);
      PStream.Position:=pp;
      PStream.WriteBuffer(Buf,i);
      mx:=mx+i;
      pp:=pp+i;
    end;
  PStream.Size:=pp;  // neue Größe setzen, bislang mx, nun pp
  PStream.Position:=0;
  PStream.ReadBuffer(mx,SizeOf(mx));
  mx:=mx-1;  // Seitenzahl verringern
  PStream.Position:=0;
  PStream.WriteBuffer(mx,SizeOf(mx));
  PStream.Free;
  PStream:=TFileStream.Create(FileName,fmOpenRead or fmShareDenyNone);
  MaxSeitenzahl:=mx;
  LabelAnzahl.Caption:=gx('1444:von ')+IntToStr(MaxSeitenZahl);
  i:=StrToInt(AnzeigeSeiteEdit.Text);
  if i>mx then i:=mx;
  AnzeigeSeiteEdit.Text:=IntToStr(i);
end;

procedure TDruckDialog.MehrfachDrucken1Click(Sender: TObject);
var i,Anzahl : integer;
    st : string;
    Von,Bis,j,z : integer;
    DruckPage : TDruckPage;
begin
  if MaxSeitenzahl=0 then exit;
  if MaxSeitenzahl=1
    then st:=gx('1445:Wie oft soll diese Seite gedruckt werden?')
    else st:=gx('1446:Wie oft sollen die ')+IntToStr(MaxSeitenzahl)+gx('1447: Seiten gedruckt werden?');
  Anzahl:=StrToInt(InputBox(gx('1448:Druckspeicher mehrfach drucken'),st,''));
  if Anzahl=0 then exit;
  Cursor:=crHourGlass;
  Val(CopyEdit.Text,z,j);
  if CheckAlles.Checked
    then begin Von:=1; Bis:=MaxSeitenzahl; end
    else
      begin
        Val(VonSeiteEdit.Text,Von,j);
        Val(BisSeiteEdit.Text,Bis,j);
      end;
  DruOkButton.Enabled:=false;
  DruAbbruchButton.Enabled:=false;
  AnzOkButton.Enabled:=false;
  AnzAbbruchButton.Enabled:=false;
  DruckPage:=TDruckPage.Create;
  DruckPage.Titel:=Titel;
  DruckPage.Stream:=PStream;
  for i:=1 to Anzahl do
    begin
      AnzOkButton.Caption:=IntToStr(i)+gx('1449:. Druck');
      DruOkButton.Caption:=IntToStr(i)+gx('1450:. Druck');
      Application.ProcessMessages;
      DruckPage.Ausdruck(Filename,Von,Bis,not(CheckRueckwaerts.Checked),z);
    end;
  DruckPage.Free;
  AnzOkButton.Caption:=IntToStr(Anzahl)+gx('1451: gedruckt');
  DruOkButton.Caption:=IntToStr(Anzahl)+gx('1452: gedruckt');
  Cursor:=crDefault;
  Application.ProcessMessages;
  DruOkButton.Enabled:=true;
  AnzOkButton.Enabled:=true;
  DruAbbruchButton.Enabled:=true;
  AnzAbbruchButton.Enabled:=true;
  DruAbbruchButton.Caption:=gx('1453:F&ertig');
  AnzAbbruchButton.Caption:=gx('1454:F&ertig');
  if AuswahlRadio.ItemIndex=0
    then ActiveControl:=DruAbbruchButton
    else ActiveControl:=AnzAbbruchButton;
end;

procedure TDruckDialog.WMSteuerung(var iMessage: TWMChar);
begin
  if iMessage.CharCode = 1
    then RightTabButtonClick(nil)
    else
  if iMessage.CharCode = 2
    then LeftTabButtonClick(nil)
    else
  if iMessage.CharCode = 3
    then RightButtonClick(nil)
    else
  if iMessage.CharCode = 4
    then LeftButtonClick(nil)
    else
  if iMessage.CharCode = 5
    then begin CheckAnzUebersicht.Checked:=not(CheckAnzUebersicht.Checked); AnzOkButtonClick(nil); end
    else
  if iMessage.CharCode = 255   // Fenster wurde geschlossen
    then
      begin
        if iMessage.KeyData in [1..100]                 // aktuelle Seitennr
          then UnterJobs[iMessage.KeyData].SeiteNr:=0;
      end
    else
      inherited;   // sucht in der Behandlungsroutine weiter nach oben durch
end;


end.
