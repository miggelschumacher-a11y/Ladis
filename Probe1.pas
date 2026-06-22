{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 11.08.1997
  Die Zeiterfassung-Verwaltung wird als Instanz mit einem Formular durchgeführt.}

//Historie:
//MD 03.11.2011 PB und PI per Funktionstaste wieder öffnen
//MD 10.09.2012 PB auf einen anderen Kunden auch bei archiviertren (abgeschlossenen) Proben
//MD 05.03.2013 Konsistenzprüfung bei Archivierten Proben
//MD 29.11.2013 Meldung von gesperrten Kunden bei Ergebniseingabe
//XF 16.06.2014 Probe In/Aus Labor setzen
//MS 07.11.2017 Menüpunkt "PI anderem Kunden zuordnen" erweitert, so dass
//auch mehrere PI-Sätze einem anderen Kunden zugeordnet werden können.
//MS 28.03.2018
//Die Methode "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen.
//Wenn dieser nil ist, werden die Sprachen in der Unit "Auswert.pas" in der Routine "DruckePruefBerichtSub3" bestimmt.

unit Probe1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList,Probe2,Probe4,uStapelAbschlussPB,
  Typen, Calls,Sonstig,NeuFrage,NetzIO,DruFrage, Grids, DirOutln, Menus,
  uAuftragOhnePI,OleServer, uPDF;

type
  TProbeAuswahl = class(TForm)
    TreeView: TTreeView;
    PopupMenu1: TPopupMenu;
    NeueProbe: TMenuItem;
    Aendern: TMenuItem;
    N2: TMenuItem;
    Listedrucken1: TMenuItem;
    N1: TMenuItem;
    HierarchischeDarstellung1: TMenuItem;
    PiSort: TMenuItem;
    Panel1: TPanel;
    HelpButton: TSpeedButton;
    EndButton: TSpeedButton;
    DruButton: TSpeedButton;
    N3: TMenuItem;
    Aktualisieren1: TMenuItem;
    MEnde: TMenuItem;
    PBSort: TMenuItem;
    PiSortButton: TButton;
    PbSortButton: TButton;
    PruefErfassen: TMenuItem;
    PopProbenEingangsbeleg: TMenuItem;
    PopProbenBegleitschein: TMenuItem;
    Prfberichtezusammenfassen1: TMenuItem;
    PopPruefberichteBrief: TMenuItem;
    PopPruefberichteFax: TMenuItem;
    PrfberichteeinerProbe1: TMenuItem;
    PopPruefberichtBrief: TMenuItem;
    PopPruefberichtPDF: TMenuItem;
    PopPruefberichtFax: TMenuItem;
    AlphaKundePINummerPBNummer1: TMenuItem;
    PiScanButton: TButton;
    AlphaButton: TButton;
    AnalyseButton: TButton;
    OffeneAnalysen: TMenuItem;
    Pruefauftragdrucken1: TMenuItem;
    erweiterteSuchfunktionen1: TMenuItem;
    Schnellsuche1: TMenuItem;
    FreiTextSuche: TMenuItem;
    InfoZeigen: TMenuItem;
    Status1: TMenuItem;
    BeginnundEndederUntersuchung1: TMenuItem;
    StartAnalyse: TMenuItem;
    StopAnalyse: TMenuItem;
    weitereFunktionen1: TMenuItem;
    Loeschen: TMenuItem;
    AndereKundennummer: TMenuItem;
    KuMatch: TMenuItem;
    Pruefauftraege1: TMenuItem;
    FaktuPruefauftraege1: TMenuItem;
    PANummerDeaktivieren1: TMenuItem;
    PANummerAendern1: TMenuItem;
    PopPruefberichtePdf: TMenuItem;
    PIwiederOeffnen1: TMenuItem;
    PBwiederOeffnen1: TMenuItem;
    Sortierung1: TMenuItem;
    PIanderemKundenzuordnen1: TMenuItem;
    ProbenAbschluss1: TMenuItem;
    SchnellsucheperPA1: TMenuItem;
    PopPruefberichtOut: TMenuItem;
    PBsperScannerabschliessen1: TMenuItem;
    ScannerButton: TButton;
    Herkunftslandndern1: TMenuItem;
    PIperScannersuchen1: TMenuItem;
    ZusammenfassendeBeurteilung1: TMenuItem;
    doppeltePisuchen1: TMenuItem;
    allePBsundBerichtswertealsPDF1: TMenuItem;
    PANummerKundenzuordnungndern1: TMenuItem;
    MailButton: TButton;
    PVZusatzfunktionen1: TMenuItem;
    ListederoffenenPVerstellen1: TMenuItem;
    diesePValsPIbernehmen1: TMenuItem;
    ArchivReorganisieren: TMenuItem;
    KonsistenzprfungbeilfdProben1: TMenuItem;
    nfosfreinenKundenoffengeradefertig1: TMenuItem;
    PIWiederoeffnenMitFrage: TMenuItem;
    PBwiederoeffnenMitFrage: TMenuItem;
    KonsistenzprfungbeiarchvProben1: TMenuItem;
    APIalsPIbernehmen1: TMenuItem;
    btnAbschliessen: TSpeedButton;
    mnCSM: TMenuItem;
    SpeedButton1: TSpeedButton;
    procedure WMSteuerung(var iMessage: TWMChar); message WM_USER+1;
    procedure OnGanzePI_Geloescht(var aMsg: TMessage); message cOnGanzePI_Geloescht;
    procedure Run;
    procedure Beenden(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure LInput(Sender: TObject; var Key: Char);
    function SuchSelected(Sender: TObject): Integer;
    procedure SchnellSuch(Such:string);
    procedure KundenEingabe(KuNr : integer);
    procedure NeuPruefbericht(PiDat:TTag; PiLfd:integer);
    procedure NeuEingabe(Pnr: Integer; aAuftragOhnePi : TfAuftragOhnePi = nil);
    procedure NeuPvEingabe(Pnr: Integer);
    procedure NeuButtonClick(Sender: TObject);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure LoadSatz(sn:integer; var Satz:ProbenType);
    procedure SaveSatz(sn:integer; var Satz:ProbenType);
    procedure DelPi(snr:integer);
    procedure DelPiPrim(snr:integer);
    procedure DelPv(snr:integer);
    procedure DelButtonClick(Sender: TObject);
    procedure HardcopyClick(Sender: TObject);
    procedure HelpButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure SatzEingabe(Pnr,Dat,Lfd:integer; ArchivMonat:TMonatJahr;aStapelAbschlussPB: TStapelAbschlussPB = nil);
    procedure SatzPvEingabe(Pnr,Dat,Lfd:integer);
    procedure HierarchieSub(SortArt:integer);
    procedure TreeViewClick(Sender: TObject);
    procedure AnzeigeRefresh(Sender: TObject);
    procedure PiSortClick(Sender: TObject);
    procedure PbSortClick(Sender: TObject);
    procedure OffenSortClick(Sender: TObject);
    procedure TreeViewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure DruButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    procedure InfoZeigenClick(Sender: TObject);
    procedure TreeViewExpanding(Sender: TObject; Node: TTreeNode; var AllowExpansion: Boolean);
    procedure PbSortButtonClick(Sender: TObject);
    procedure PiSortButtonClick(Sender: TObject);
    procedure TreeViewCollapsing(Sender: TObject; Node: TTreeNode; var AllowCollapse: Boolean);
    procedure PopProbenBegleitscheinClick(Sender: TObject);
    procedure PopPruefberichtBriefClick(Sender: TObject);
    procedure PopProbenEingangsbelegClick(Sender: TObject);
    procedure PopPruefberichteOffenClick(Sender: TObject);
    procedure HierarchieNum(Sender: TObject);
    procedure HierarchieSuch(Sender: TObject);
    procedure DruButtonClick(Sender: TObject);
    procedure OffeneAnalysenClick(Sender: TObject);
    procedure Pruefauftragdrucken1Click(Sender: TObject);
    procedure FreiTextSucheClick(Sender: TObject);
    procedure Schnellsuche1Click(Sender: TObject);
    procedure Status1Click(Sender: TObject);
    procedure ProbeStartenClick(Sender: TObject);
    procedure ArchivHinzufuegenClick(Sender: TObject);
    procedure DatenAusArchivReaktivierenClick(Sender: TObject);
    procedure MatchClick(Sender: TObject);
    procedure PANummerAendern1Click(Sender: TObject);
    procedure PIwiederOeffnen1Click(Sender: TObject);
    procedure PBwiederOeffnen1Click(Sender: TObject);
    procedure PIanderemKundenzuordnen1Click(Sender: TObject);
    procedure ProbenAbschluss1Click(Sender: TObject);
    procedure SchnellsucheperPA1Click(Sender: TObject);
    procedure PBsperScannerabschliessen1Click(Sender: TObject);
    procedure Herkunftslandndern1Click(Sender: TObject);
    procedure PIperScannersuchen1Click(Sender: TObject);
    procedure ZusammenfassendeBeurteilung1Click(Sender: TObject);
    procedure doppeltePisuchen1Click(Sender: TObject);
    procedure allePBsundBerichtswertealsPDF1Click(Sender: TObject);
    procedure PANummerKundenzuordnungndern1Click(Sender: TObject);
    procedure TreeViewCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure diesePValsPIbernehmen1Click(Sender: TObject);
    procedure ListederoffenenPVerstellen1Click(Sender: TObject);
    procedure ArchivReorganisierenClick(Sender: TObject);
    procedure KonsistenzprfungbeilfdProben1Click(Sender: TObject);
    procedure nfosfreinenKundenoffengeradefertig1Click(Sender: TObject);
    procedure KonsistenzprfungbeiarchvProben1Click(Sender: TObject);
    procedure SatzAvEingabe(Pnr,Dat,Lfd:integer);
    procedure DelAv(snr:integer);
    procedure APIalsPIbernehmen1Click(Sender: TObject);
    procedure btnAbschliessenClick(Sender: TObject);
    procedure mnCSMClick(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure FormShortCut(var Msg: TWMKey; var Handled: Boolean);
  private
    snr: Integer;
    MerkHint: TNotifyEvent;
    MerkSelected: Integer;
    MerkNode: TTreeNode;
    ErneutAnzeigen: Boolean;
    Anzeigeart: Integer;
    Data: ProbenType;
    AutoScan: Boolean;
    FProbenBegleitscheinScanModus: Boolean;
    FProbeEin: TProbeEin;
    FPruefEinzel: TPruefEinzel;
    FMerkActiveForm: TCustomForm;
    FAuftragOhnePi: TfAuftragOhnePi;
    procedure APIalsPIbernehmen(aAuftragOhnePi : TfAuftragOhnePi);
    procedure StartPbeingabe(var st: string; aStapelAbschlussPB: TStapelAbschlussPB = nil);
    procedure PB_Abschluss(aPI_Liste : TStrings; aStapelAbschlussPB: TStapelAbschlussPB);
    function GetPIPA_Bemerkung(const aPI: string; aPA: integer): string;
    {{
    Dummy
    }
    procedure DoKundeAendernMessageReceiverPrc(var aMsg: TMessage);
  public
    NetJobNr: Byte;
  end;


implementation

uses Druck1, Funktion, Film, Combo, InfoText, Probe6, Probe2a,dPerformanceInfo,
     Kunden2, Kunden3, ProbVor1, Auswert, LegFrage,uStapelVerarbeitung,uProbe,
     Match, AusFrage, GridAusw, GridEin, MVz, uEvalDB, uKunde, uProbeConst,uReturnCheck,
     JclStrings, uPbVersandForm, uException, uLaborDatum, uProbeManager, dProbe,
     dWorkInProgress, uLafaktu, System.Generics.Collections,uLadisProgressForm, uMessageReceiver, uConvertDatum, uPruefsatz;

{$R *.DFM}

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TProbeAuswahl *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TProbeAuswahl.allePBsundBerichtswertealsPDF1Click(Sender: TObject);
{var i,j,KuNr,MerkSn,Merki : integer;
    st,sh,LastPiSt,PdfVerz,PdfArchiv : string;
    ErrFlag : boolean;
    KuSatz : KundenType;
    Drucker : TDru;
    Drucker5 : TDru;
    Stl : TStringlist;
    MerkStl : TStringlist;
    MerkBetreff: TStringlist;
    Info : TInfoTextanzeige;
    procedure PbMailMerken(pbai:integer; pist,pbst:string; var Drucker:TDru);
    begin                            // 8 + 9 + 9 + 1 + 8 + 2
      st:=Rights('00000000'+Stri(KuNr),8)+Copy(pist,3,10)+Copy(pbst,3,10)+Stri(pbai)+Rights('00000000'+Stri(MerkSn),8)+Rights('0'+Stri(Merki),2);
      MerkStl.Add(st);
      //trace('Merk='+st);
    end;
    procedure Dr4(var Drucker4:TDru);
    var st,sh : string;
    begin
          if Drucker4.PrintPageNr>0
            then
              begin
                //trace('im Ausdruck von Titel='+Drucker4.Titel);
                GetDir(0,st);
                //sh:=Strip(Wfix.eMailVerzeichnis);
                sh:=PdfVerz;
                if Length(sh)>0
                  then SetCurrentDir(sh);    // auf EMail-Verzeichnis setzen
                SetPrinterNr(4);             // nun auf PDF-Drucker einstellen
                //Drucker4.Preview;          // PDF als Test vorher anzeigen
                Drucker4.Print;              // PDF direkt schreiben
                GetDir(0,sh);                // wird evtl. umgeschaltet
                if Copy(st,1,2)<>Copy(sh,1,2)
                  then Chdir(Copy(st,1,2));
                if st<>sh
                  then ChDir(st);            // zurückschalten
                GetDir(0,sh);
                if sh<>st
                  then SetCurrentDir(st); // nochmals als Notbremse mit anderem Befehl
              end
            else
              begin
                Drucker4.NoPrint;
                trace('Ausdruck abgebrochen, keine Seite vorhanden'); //##
              end;
    end;
    procedure ErzeugePbs(st:string);
    var i,k,sn : integer;
        b : boolean;
        PSatz : PruefType;
        AnSatz : AnalyseType;
        Drucker4 : TDru;
    begin
      //trace('in ErzeugePBs mit st='+st);
      i:=Vali(Copy(st,10,2));              //
      sn:=ProbPiVz.ReadStr(Copy(st,1,9));  // 9-stell. PI-Schlüssel
      LoadProbe(sn,Data);
      if (i>0) and (i<=MaxPruefAuftrag) and (sn>0)
       then
        begin
          KuNr:=GetKuNrFuerAuftrag(i,Data);
          MerkSn:=sn;
          Merki:=i;
          //PbAnlegen(Data.PiDat,Data.PiLfd);  // falls der Datensatz noch nicht ex.
          st:=GetPruefKey(Data.PiDat,Data.PiLfd,i);
          sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
          if sn>0
            then
              begin
                fSeek(fPruef,sn);
                fRead(fPruef,PSatz);
                GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
                st:=cxPB+GetPiKey(PSatz.PbDat,PSatz.PbLfd);
                //trace('erzeuge PB '+st);
                if KuSatz.PbPdfStattPi=1
                  then
                     begin
                       //trace('drucker4: drucke PB'+GetPiKey(PSatz.PbDat,PSatz.PbLfd));
                       Drucker4:=TDru.Create;      // PB-PDF
                       Drucker4.Reset(4);
                       Drucker4.Titel:='@@PB'+GetPiKey(PSatz.PbDat,PSatz.PbLfd);  //##
                       DruckePruefBericht(true,0,Data,PSatz,AnSatz,Drucker4); // PB-pdf
                       Dr4(Drucker4);
                       Drucker4.Free;
                       Drucker4:=nil;
                     end
                  else
                     begin
                       //trace('drucker5: drucke PB'+GetPiKey(PSatz.PbDat,PSatz.PbLfd));
                       DruckePruefBericht(true,0,Data,PSatz,AnSatz,Drucker5); // PI-pdf
                     end;
                if AnSatz.AdditionalInfo=1
                  then
                    begin
                      st:='AI'+GetPiKey(PSatz.PbDat,PSatz.PbLfd);
                      b:=false;
                      for k:=1 to AnSatz.AnzahlWerte do
                        if PSatz.Messwert[k].Eingetragen<>2
                          then
                            begin
                              if (PSatz.Messwert[k].Wert>0) and
                                 (PSatz.Messwert[k].Wert<AnSatz.Teil[k].MaxWertNb)
                                then b:=true;
                            end;
                      if b
                        then
                          begin
                            //trace('drucker4: drucke AI'+GetPiKey(PSatz.PbDat,PSatz.PbLfd));
                            Drucker4:=TDru.Create;      // AI-PDF immer einzeln erzeugen (vorerst)
                            Drucker4.Reset(4);
                            Drucker4.Titel:='@@AI'+GetPiKey(PSatz.PbDat,PSatz.PbLfd); //##
                            DruckeAiBericht(true,0,Data,PSatz,AnSatz,Drucker4); // AI-pdf
                            if Drucker4.PrintPageNr=0
                              then ZurInfo(sx1('Die Analysenart %1 erzeugt keine AI-PDF.',Stri(AnSatz.Nummer)));
                            Dr4(Drucker4);
                            Drucker4.Free;
                            Drucker4:=nil;
                          end;
                    end;
              end
            else
              begin
                trace('erzeuge PDF: sn=0 bei st='+st);  //##
                ZurInfo('finde PI'+st+' nicht in der Datenbank');
              end;
        end;
    end;

    procedure StartPbeingabe(PerPiNr:boolean; var st:string);
    var i,k,sn : integer;
        ps : string;
        b : boolean;
        PSatz : PruefType;
        AnSatz : AnalyseType;
    begin
      //Zurinfo('startpb mit st='+st);
      if PerPiNr=false
        then    // wird als PB-Nummer übergeben
          begin
            st:=Copy(st,3,10);
            i:=ProbPbVz.ReadStr(st);
            LoadProbe(i,Data);
            j:=0;
            for i:=1 to MaxPruefAuftrag do
              if (Data.PruefAuftrag[i].Art>0) and
                 (GetPiKey(Data.PruefAuftrag[i].PbDat,Data.PruefAuftrag[i].PbLfd)=st)
                then j:=i;
            if j>0
              then
                begin
                  st:=GetPruefKey(Data.PiDat,Data.PiLfd,j);
                end
              else exit;  // gibt es nicht mehr
          end;
      st:=Copy(st,2,10);
      ps:=st;
      i:=Vali(Copy(st,9,2));
      Delete(st,9,2);
      if st[1]>='5' then st:='0'+st else st:='1'+st;  // Jahreszahl 2005 - 2014
      sn:=ProbPiVz.ReadStr(st);  // 9-stell. PI-Schlüssel
      LoadProbe(sn,Data);
      if (i>0) and (i<=MaxPruefAuftrag) and (sn>0)
       then
        begin
          KuNr:=GetKuNrFuerAuftrag(i,Data);
          MerkSn:=sn;
          Merki:=i;
          //PbAnlegen(Data.PiDat,Data.PiLfd);  // falls der Datensatz noch nicht ex. zu aufwändig!
          st:=GetPruefKey(Data.PiDat,Data.PiLfd,i);
          sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
          if sn>0
            then
              begin
                fSeek(fPruef,sn);
                fRead(fPruef,PSatz);
                GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
                st:=cxPB+GetPiKey(PSatz.PbDat,PSatz.PbLfd);
                //trace('merke '+st);
                PbMailMerken(1,'PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd),st,Drucker);
                if AnSatz.AdditionalInfo=1
                  then
                    begin
                      st:='AI'+GetPiKey(PSatz.PbDat,PSatz.PbLfd);
                      b:=false;
                      for k:=1 to AnSatz.AnzahlWerte do
                            if PSatz.Messwert[k].Eingetragen<>2
                              then
                                begin
                                  //if AnSatz.Teil[k].MaxWertNn
                                  //  then b:=true;
                                  if (PSatz.Messwert[k].Wert>0) and
                                     (PSatz.Messwert[k].Wert<AnSatz.Teil[k].MaxWertNb)
                                    then b:=true;
                                end;
                      if b
                        then
                          begin
                            //trace('merke '+st);
                            PbMailMerken(2,'PI'+GetPiKey(PSatz.PiDat,PSatz.PiLfd),st,Drucker);
                          end;
                    end;
              end
            else
              begin
                //trace('sn=0 bei st='+st);
                //zurinfo('finde st='+st+' nicht in der Datenbank');
              end;
        end;
    end;
    procedure KundenAbschlussAusgabe;
    var i : integer;
        MitAi : boolean;
        sh : string;
        Stl : TStringlist;
        procedure pl(st:string);
        begin
          Drucker.PrintLine('@@sa'+st+'@@');
        end;
    begin
      Drucker.PrintNewline;
      Stl:=TStringlist.Create;
      GetStlFromBuffer(KuSatz.BerichtPdfEmail,Sizeof(KuSatz.BerichtPdfEmail),Stl);
      if Stl.Count=0 then Stl.Add(Strip(KuSatz.eMail));
      for i:=0 to Stl.Count-1 do
        begin
          sh:=NoBlank(Stl[i]);
          if Pos('@',sh)>0
            then Drucker.PrintLine('@@aa'+sh+'@@');
        end;
      Stl.Free;
      MitAi:=false;
      for i:=0 to MerkStl.Count-1 do
        if ValNr(Copy(MerkStl[i],1,8))=KuNr
          then if Copy(MerkStl[i],8+9+9+1,1)='2' then MitAi:=true;
      if ValNr(LizPrgNummer)=11001
        then Drucker.PrintLine('@@bcpbs@applica.de@@')  // blindcopy ins Archiv
        else Drucker.PrintLine('@@bcinfo@iseb.de@@');   // zunächst als Test
      st:='';
      for i:=0 to MerkBetreff.Count-1 do
        begin
          if Length(st)>0 then st:=st+',';
          st:=st+MerkBetreff[i];
        end;
      Drucker.PrintLine('@@ed'+st+'@@');
      //Drucker.PrintLine('@@edPrüfberichte vom '+Datum+'@@');
      Drucker.PrintLine('@@mfProtokoll@@');   // Dateiname
      if KuSatz.Sprache=1
        then
          begin
            pl('Enclosed please find the results for your samples.');
            pl('');
            if MitAi
              then
                begin
                  pl('In case of residues below the limits of quantification, separate pdfs are attached to this e-mail.');
                  pl('');
                end;
            pl('The attached documents were created and signed electronically. Original signed documents will follow by postal mail or courier.');
            pl('');
            pl('Best regards');
            pl('');
            pl('i.A. Barbara Blankenship');
            pl('Analysis reports');
            pl('');
            pl('APPLICA GmbH');
            pl('Applied Chemical Analysis');
            pl('');
            pl('Olof-Palme-Str. 8');
            pl('28719 Bremen, Germany');
            pl('Tel.: +49-421-65 72 71');
            pl('Fax: +49-421-65 72 7-222');
            pl('Internet: www.applica.de');
            pl('');
            pl('General Manager: Dr. Kurt-Peter Raezke');
            pl('Civil Court Bremen HRB 17198');
          end
        else
          begin
            pl('Beiliegend erhalten Sie die Ergebnisse der durchgeführten Untersuchungen.');
            pl('');
            if MitAi
              then
                begin
                  pl('Im Falle von Rückständen unterhalb der Bestimmungsgrenzen sind dieser Mail separate PDFs beigefügt.');
                  pl('');
                end;
            pl('Bei den Anlagen handelt es sich um elektronisch erstellte und elektronisch unterschriebene Dokumente. Die unterschriebenen Originale folgen per Post.');
            pl('');
            pl('Mit freundlichen Grüßen');
            pl('');
            pl('i.A. Barbara Blankenship');
            pl('Prüfberichte');
            pl('');
            pl('APPLICA GmbH');
            pl('Angewandte Chemische Analytik');
            pl('Olof-Palme-Str. 8');
            pl('28719 Bremen, Germany');
            pl('Tel.: +49-421-65 72 71');
            pl('Fax: +49-421-65 72 7-222');
            pl('Internet: www.applica.de');
            pl('');
            pl('Geschäftsführer: Dr. Kurt-Peter Raezke');
            pl('Amtsgericht Bremen HRB 17198');

          end;


      {Drucker.PrintLine('@@saSehr geehrte Damen und Herren,@@');
      Drucker.PrintLine('@@saanbei die Prüfberichte als PDF-Dateien.@@');
      if MitAi
        then
          begin
            Drucker.PrintLine('@@saTeilweise sind zusätzliche Informationen vorhanden, die mit der@@');
            Drucker.PrintLine('@@saentsprechenden AI-Nummer zur jeweiligen PB-Nummer gehören.@@');
          end;
      Drucker.PrintLine('@@saDie Datei PROTOKOLL.PDF enthält eine Auflistung der Dateien im Anhang.@@');
      Drucker.PrintLine('@@sa@@');
      Drucker.PrintLine('@@saMit freundlichen Grüßen@@');
      Drucker.PrintLine('@@saIhre APPLICA GmbH@@');

      Drucker.PrintLine('@@bf'+NormDirVz+'PDF@@');
      Stl:=TStringlist.Create;


      for i:=0 to MerkStl.Count-1 do
        begin
          st:=MerkStl[i];
          if ValNr(Copy(st,1,8))=KuNr
          then
            begin
              if Copy(st,8+9+9+1,1)='2'
                then sh:='AI'+Copy(st,8+9+1,9)+'.PDF'
                else
              if KuSatz.PbPdfStattPi=1
                then sh:=cxPB+Copy(st,8+9+1,9)+'.PDF'  // als PB
                else sh:=cxPI+Copy(st,8+1,9)+'.PDF';   // als PI
              //trace('stl.add='+sh+'  bei st='+st);
              if Stl.IndexOf(sh)<0
                then Stl.Add(sh);
            end;
        end;
      for i:=0 to Stl.Count-1 do
        Drucker.PrintLine('@@ma'+Stl[i]+'@@');
      //for i:=0 to Stl.Count-1 do
      //  trace('drucker: @@ma'+Stl[i]);
      Stl.Free;
      Drucker.PrintLine('@@mo@@');
      sh:=PdfVerz;
      if Rights(sh,1)='\' then Delete(sh,Length(sh),1);
      Drucker.PrintLine('@@df'+sh+'@@');   // Definition des Speicherortes der Datei
      Drucker.PrintLine('@@se1@@');        // 1=ex.Datei überschreiben
      Drucker.PrintLine('@@sfPR'+Stri(KuSatz.Nummer)+'@@');        //
      Drucker.PrintLine('@@sd0@@');        // Datei nicht öffnen nach speichern
      Drucker.PrintLine('@@srP@@');        // nur Drucken erlauben, keine Änderungen
      Drucker.PrintLine('@@bp@@');         // ohne Briefpapier, sonst Name angeben
      Drucker.PrintLine('@@od0@@');        // 0=deaktiv, sonst=aktiv. Ausgabedialog
      Drucker.PrintLine('@@ml@@');         // EMail versenden aktivieren
      Drucker.PrintLine('@@sv0@@');        // deaktiv. Speichern des Dokuments
      Drucker.PrintLine('@@jc0@@');        // deaktiv. Sammeln von Druckaufträgen
    end; }
begin
  { raus 17.12.2010
  if calls.CheckZugriffT(72)=false then exit;
  ErneutAnzeigen:=false;
  PdfVerz:=NormDirVz+'PDF\';     //## ist so festgelegt
  PdfArchiv:=PdfVerz+'ARCHIV\';  //## als Unterverzeichnis
  MerkStl:=TStringlist.Create;
  repeat
    AutoScan:=false;
    // hier eine LED auf grün schalten, z.B. über COM1
    Panel1.Color:=clLime;
    st:=Strip(InputBox(sx1('PDF-Dateien per EMail (bisher: %1)',Stri(MerkStl.Count)),
              'Bitte die PB-Nummer abscannen:',''));
    Panel1.Color:=clBtnFace;
    // jetzt die LED auf rot schalten, z.B. über COM1
    if Length(st)>0
     then
     begin
      if Length(st)=13
        then Delete(st,1,1);
      if Length(st)=11
        then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
      if Length(st)=12
       then
        begin
          if Lefts(st,1)='2'  // Kennzeichen für PB, Barcode auf Prüfbericht
            then
              begin
                StartPbeingabe(false,st);
              end
            else
          if Lefts(st,1)='1'  // Kennzeichen für PI
            then ZurInfo('Sie haben den PI-Barcode gescannt !')
            else
          if Lefts(st,1)='8'  // PI-Aufruf für PB-Eingabe, Zifferncode auf Prüfbericht unter Barcode
            then StartPbeingabe(true,st)
            else ZurInfo('falsches Label gescannt !');
        end
      else ZurInfo('falsches Label gescannt !');
     end;
  until Length(st)=0;
  if MerkStl.Count=0
    then   // nichts drucken usw.
      begin
        MerkStl.Free;
        ActiveControl:=TreeView;
        exit;
      end;
  MerkStl.Sort;

  repeat
    KuNr:=0;
    for i:=0 to MerkStl.Count-1 do
      if ValNr(Lefts(MerkStl[i],8))>0
        then
          begin
            KuNr:=ValNr(Lefts(MerkStl[i],8));
            break;
          end;
    if KuNr>0
      then
        begin  // alles für einen Kunden ausgeben
          Application.CreateForm(TInfoTextanzeige,Info);
          Info.SetMax(1,'EMail erstellen...');
          j:=2;
          for i:=0 to MerkStl.Count-1 do
            if ValNr(Lefts(MerkStl[i],8))=KuNr then j:=j+1;
          GetKunde(KuNr,KuSatz);
          Info.SetMax(j,'EMail für '+Strip(KuSatz.KKuerzel)+' erstellen...');
          MerkBetreff:=TStringlist.Create;
          Drucker:=TDru.Create;
          Drucker.Reset(4);  // wieder für PDFmailer
          Drucker.Titel:='PDF-Protokoll';
          LastPiSt:='';
          Drucker5:=nil;
          st:='';
          for i:=0 to MerkStl.Count-1 do
            if ValNr(Lefts(MerkStl[i],8))=KuNr
             then
              begin
                if (KuSatz.PbPdfStattPi<>1) and (LastPiSt<>Copy(MerkStl[i],8+1,9))
                  then     // pro PI gesammelt ausdrucken
                    begin
                      if Length(LastPiSt)>0
                        then
                          begin
                            //trace('Ausdruck von Drucker5 wg. LastPiSt='+LastPiSt);
                            Dr4(Drucker5);
                            Drucker5.Free;
                            Drucker5:=nil;
                          end;
                      LastPiSt:=Copy(MerkStl[i],8+1,9);
                      Drucker5:=TDru.Create;
                      Drucker5.Reset(4);  // wieder für PDFmailer
                      Drucker5.Titel:='@@PI'+LastPiSt; //##
                      //trace('Drucker5 öffnen mit LastPiSt='+LastPiSt);
                    end;
                with Drucker do
                  begin
                    if (PrintNr=0) or (PrintNr>65)
                     then
                      begin
                        if PrintNr>0 then PrintNewpage;
                        StartPage(2,0,0);
                        PrintStand('Protokoll der PDF-Dateien per EMail');
                        PrintLine('für Kunde '+Stri(KuSatz.Nummer)+' '+Strip(KuSatz.LKuerzel));
                        st:='';
                        Stl:=TStringlist.Create;
                        GetStlFromBuffer(KuSatz.BerichtPdfEmail,Sizeof(KuSatz.BerichtPdfEmail),Stl);
                        for j:=0 to Stl.Count-1 do
                          begin
                            if Length(st)>0 then st:=st+';';
                            st:=st+Strip(Stl[j]);
                          end;
                        Stl.Free;
                        if Length(st)=0 then st:=Strip(KuSatz.Email);
                        PrintLine('an EMail-Adresse : '+st);
                        SetSchrift(34,0,0,'');
                        PrintXY(1,PrintNr,'Dateiname');
                        PrintXY(20,PrintNr,'Produkt, Charge');
                        if KuSatz.PbPdfStattPi=1
                          then PrintXYR(80,PrintNr,'unsere PI-Nummer')
                          else PrintXYR(80,PrintNr,'unsere PB-Nummer');
                        RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                        PrintNewline;
                      end;
                    st:=MerkStl[i];
                    LoadProbe(ValNr(Copy(st,1+8+9+9+1,8)),Data);
                    sh:=Strip(Strip(Data.Charge1)+' '+Strip(Data.Charge2));
                    if MerkBetreff.IndexOf(sh)<0 then MerkBetreff.Add(sh);
                    sh:='';
                    case Vali(Copy(st,8+9+9+1,1)) of
                     1 : begin
                           if KuSatz.PbPdfStattPi=1
                             then    // als PB-PDF gespeichert
                               begin
                                 sh:='PB'+Copy(st,8+9+1,9)+'.PDF';
                                 PrintXY(1,-1,sh);
                                 PrintXYR(80,-1,'PI'+GetPiKey(Data.PiDat,Data.PiLfd));
                               end
                             else    // als PI-PDF gespeichert
                               begin
                                 sh:='PI'+Copy(st,8+1,9)+'.PDF';
                                 PrintXY(1,-1,sh);
                                 PrintXYR(80,-1,'PB'+Copy(st,8+9+1,9));
                               end;
                           PrintXY(20,-1,Lefts(Strip(Data.Charge1)+' '+
                                               Strip(Data.Charge2),56));
                         end;
                     2 : begin
                           sh:='AI'+Copy(st,8+9+1,9)+'.PDF';
                           PrintXY(1,-1,sh);
                           if KuSatz.Sprache=1
                             then PrintXY(20,-1,'Additional Info')
                             else PrintXY(20,-1,'Zusätzliche Informationen zu PB'+Copy(st,8+9+1,9));
                           PrintXYR(80,-1,'PI'+GetPiKey(Data.PiDat,Data.PiLfd));
                         end;
                    end;
                    PrintNewline;
                    Info.Up;

                    if Vali(Copy(st,8+9+9+1,1))=1  // immer anlegen, aber nur bei PB
                    //if true // FileExists(PdfVerz+sh)=false wird sonst falsch gemacht
                      then
                        begin
                          st:=Copy(st,8+1,9)+Copy(st,8+9+9+1+8+1,2);
                          //st:=GetPiKey(Data.PiDat,Data.PiLfd)+Copy(st,8+9+9+1+8+1,2);
                          //st:='8'+Copy(st,2,10);
                          //trace('anlegen: st='+st);
                          ErzeugePBs(st); // legt die PDF-Dateien an
                          //StartPbeingabe(true,true,st); // legt die PDF-Dateien notfalls an
                        end;
                      //else trace('AI nicht nochmals anlegen: sh='+pdfverz+sh);

                  end;
              end;
          if Length(LastPiSt)>0
            then
              begin
                //trace('Ausdruck von Drucker5 wg. LastPiSt='+LastPiSt);
                Dr4(Drucker5);
                Drucker5.Free;
                Drucker5:=nil;
              end;
          Info.Up;
          KundenAbschlussAusgabe;
          Drucker.PrintNewpage;
          Drucker.Print;    // sofort PDF erstellen
          Drucker.Free;
          MerkBetreff.Free;
          Info.Up;
          Info.Free;
          WinClr('PBs ins Archiv kopieren');
          WinSet('Können die benutzten PDF-Dateien jetzt ins Archiv verschoben werden ?');
          WinShowIcon(1,3,i);
          if i=0
           then
             begin
               //trace('ins Archiv stellen...');
               ErrFlag:=false;
               Stl:=TStringlist.Create;
               for i:=0 to MerkStl.Count-1 do
                 begin
                   st:=MerkStl[i];
                   if ValNr(Copy(st,1,8))=KuNr
                     then
                       begin
                         if Copy(st,8+9+9+1,1)='2'
                           then sh:='AI'+Copy(st,8+9+1,9)+'.PDF'
                           else
                             if KuSatz.PbPdfStattPi=1
                               then sh:='PB'+Copy(st,8+9+1,9)+'.PDF'  // als PB
                               else sh:='PI'+Copy(st,8+1,9)+'.PDF';   // als PI
                         //trace('stl.add='+sh+'  bei st='+st);
                         if Stl.IndexOf(sh)<0
                           then Stl.Add(sh);
                       end;
                   MerkStl[i]:='';  // und jetzt fertig damit
                 end;
               for i:=0 to Stl.Count-1 do
                 begin
                   //trace('copy '+Stl[i]);
                   sh:=Stl[i];
                   j:=0;
                   st:=sh;
                   if FileExists(PdfArchiv+st)
                     then
                       repeat
                         j:=j+1;
                         st:=Copy(st,1,11)+'-'+Stri(j)+'.PDF';
                       until FileExists(PdfArchiv+st)=false;
                   if CopyFile(PChar(PdfVerz+sh),PChar(PdfArchiv+st),false)
                     then
                       begin
                         try
                           DeleteFile(PdfVerz+sh);  // aus PDF löschen, weil kopiert
                         except
                           ErrFlag:=true;
                         end;
                       end
                     else ErrFlag:=true;
                 end;
               Stl.Free;
               if ErrFlag
                 then ZurInfo('Es ist ein Fehler aufgetreten. Dateien lassen sich nicht kopieren.');
             end;
        end;
  until KuNr=0; // bis kein Kunde mehr gefunden
  MerkStl.Free;
  ActiveControl:=TreeView;
  }
end;

procedure TProbeAuswahl.AnzeigeRefresh(Sender: TObject);
begin
  ErneutAnzeigen:=false;
  case Anzeigeart of
   0 : HierarchieNum(Sender);
   1 : HierarchieSuch(Sender);
   2 : PiSortClick(Sender);
   3 : PbSortClick(Sender);
   4 : OffenSortClick(Sender);
  end;
end;

procedure TProbeAuswahl.APIalsPIbernehmen(aAuftragOhnePi : TfAuftragOhnePi);
var snr,control,LfdNr,NeuPnr,NeuSnr : integer;
    s,mProbenKey,st : string;
    NeuDat : TTag;
    PiSatz : ProbenType;
begin
  FAuftragOhnePi := aAuftragOhnePi;
  st:=Ups(Strip(InputBox('API als PI übernehmen','Welche API-Nummer übernehmen?','')));

  if Copy(st,1,cxAPIl)=cxAPI
    then Delete(st,1,cxAPIl);
  if Copy(st,1,1)='9' then st:=Copy(st,2,10); // wurde per Scanner gelesen
  snr:=AvProbPiVz.ReadStr(st);
  if snr=0
    then begin ZurInfo('Die API'+st+' existiert nicht.'); exit; end;

  LoadAvProbe(snr,PiSatz);
  WinClr(sx2(gx('2718:%1 als %2 übernehmen'),cxAPI,cxPI));
  if Assigned(aAuftragOhnePi) then
    WinSet('Soll die angekündigte Probe '+aAuftragOhnePi.srcMaster.DataSet.FieldByName('SampleCode').AsString)
  else
    WinSet('Soll die angekündigte Probe '+cxAPI+GetPIKey(PiSatz.PiDat,PiSatz.PiLfd));
  WinSet(sx1(gx('2720:als neue %1 übernommen werden ?'),cxPI));
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  DelAv(snr);
  NeuPnr:=PiSatz.KundenNummer0;
  NeuDat:=DatumVali(KurzDatumStr(Date));  // 12.05.2010 korr.
  if NeuPnr=0 then exit; // unvollständiger Datensatz

  OpenArchiv(GetMjAusDat(NeuDat));
  ProbPiVz.SetQuickFlag(true);  // 16.12.2013 versuchen, Leck abzudichten
  ProbPiVz.Lock;                // exclusiven Zugriff sichern
  LfdNr:=0;
  repeat
    LfdNr:=LfdNr+1;
    NeuSnr:=ProbPiVz.ReadStr(GetPiKey(NeuDat,LfdNr));
    if NeuSnr=0
      then NeuSnr:=ArProbPiVz.ReadStr(GetPiKey(NeuDat,LfdNr));
  until (NeuSnr=0) or (LfdNr>9999);
  InsertIntegerSatz(fProben,NeuPnr,NeuSnr);  // belegt neuen Speicher
  mProbenKey := GetPiKey(NeuDat,LfdNr);
  ProbPiVz.InsertStrTemp(mProbenKey,NeuSnr);
  ProbPiVz.Save;                                               // 16.12.2013 speichern
  ProbPiVz.UnLock;                                             // und freigeben
  ProbPiVz.SetQuickFlag(false); // 16.12.2013 Ende Korrekturen zum Leck abdichten

  ProbenVz.InsertStr(GetProbenKey(NeuPnr,NeuDat,LfdNr),NeuSnr);
  //Clear(Data,Sizeof(Data));
  Data:=PiSatz;   // hier komplett übernehmen
  //Data.KundenNummer0:=NeuPnr;  // ist schon belegt
  Data.PiDat:=NeuDat;
  Data.PiLfd:=LfdNr;
  Data.PVDat:=PiSatz.PIDat;  // als Merker für ehemalige Nr, fraglich, ist nicht PV sondern AV (API)
  Data.PVLfd:=PiSatz.PILfd;
  Data.DruckKz:=0;
  // MS 11.01.2018 Beginn
  // Nach Absprache mit Herrn Kastirr soll beim CSM-Import die "Charge1" gleich dem "Produkt" sein.
  if Assigned(aAuftragOhnePi) then
  begin
    FillChar(Data.Charge1,SizeOf(Data.Charge1),0);
    s := Trim(aAuftragOhnePi.srcMaster.DataSet.FieldByName('Artikelnummer').AsString + ' ' + StrPas(PAnsiChar(@Data.Produkt)));
    StrpCopy(PAnsiChar(@Data.Charge1),s);
  end;
  // MS 11.01.2018 Ende

  SaveSatz(NeuSnr,Data);
  AnzeigeRefresh(nil);
  LoadSatz(NeuSnr,Data);
  ActJob(NetJobNr,self);
  SatzEingabe(NeuPnr,NeuDat,LfdNr,0);
  ErneutAnzeigen:=true;
end;

procedure TProbeAuswahl.APIalsPIbernehmen1Click(Sender: TObject);
begin
  APIalsPIbernehmen(nil);
end;

procedure TProbeAuswahl.ArchivHinzufuegenClick(Sender: TObject);
begin
  // gibt es nicht mehr
end;

procedure TProbeAuswahl.ArchivReorganisierenClick(Sender: TObject);
var mj : TMonatJahr;
    st : string;
begin
  if not Main.CheckUniqueUser then
    exit;

  st:=Copy(Datum,4,7);
  st[3]:='/';
  if Copy(st,1,1)='0' then Delete(st,1,1);
  mj:=GetMonatJahr(InputBox(gx('2730:Archiv reorganisieren'),gx('2731:Welchen Monat ?'),st));
  if mj=0 then exit;
  if calls.ArchivExists(mj)=false
    then begin ZurInfo('Das Archiv '+GiveMonatStr(mj)+' ex. nicht'); exit; end;
  OpenArchiv(mj);
  if ArMj=0 then exit;
  calls.ArchivReorganisieren(Funktion.gProgrammStartZeitpunkt);  // gibt eine Fertigmeldung aus
end;

procedure TProbeAuswahl.Beenden(Sender: TObject);
begin
  Close;
end;

procedure TProbeAuswahl.btnAbschliessenClick(Sender: TObject);
var k : integer;
    st : string;
    Drucker : TDru;
    MerkPbStl : TStringlist;
    Info : TInfoTextanzeige;
    Abbruch: Boolean;
begin
  if CheckZugriffT(72)=false then exit;
  Fix.Load;
  ErneutAnzeigen:=false;
  Panel1.Color:=clLime;
  Panel1.Color:=clBtnFace;
  TPbVersandForm.StaticShow(Main.PbVersandManager);
//  TStapelAbschlussPB.DoScan(PB_Abschluss);
  ActiveControl:=TreeView;
end;

procedure TProbeAuswahl.Checkinput(Sender: TObject; Control:integer);
begin
  case Control of
    13 : begin
           if Sender=TreeView then TreeViewClick(Aendern);
         end;
    206 : PIwiederOeffnen1Click(PiWiederOeffnenMitFrage);
    207 : PBwiederOeffnen1Click(PbWiederOeffnenMitFrage);
    208 : MatchClick(KuMatch);
    27,
    210 : Close;
    311 : Print;
    216 : CheckJobChange(NetJobNr);
  end;
end;

procedure TProbeAuswahl.DatenAusArchivReaktivierenClick(Sender: TObject);
begin
  // gibt es nicht mehr
end;

procedure TProbeAuswahl.DelAv(snr:integer);
begin
  if NetLock(fAvProben,snr,NetJobNr)=false then exit;
  LoadAvProbe(snr,Data);
  AvProbPiVz.DeleteStr(GetPiKey(Data.PiDat,Data.PiLfd),snr);
  AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd),snr);
  if Data.KundenNummer1>0
    then AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer1,Data.PiDat,Data.PiLfd),snr);
  if Data.KundenNummer2>0
    then AvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer2,Data.PiDat,Data.PiLfd),snr);
  DeleteDatenSatz(fAvProben,snr);
  NetUnlock(fAvProben,snr,NetJobNr);
end;

procedure TProbeAuswahl.DelButtonClick(Sender: TObject);
var control : integer;
    KuSatz : KundenType;
begin
  ActJob(NetJobNr,self);
  if Sender=Loeschen
    then snr:=MerkSelected
    else snr:=SuchSelected(Sender);
  if snr<=0 then exit;
  if Copy(MerkNode.Text,1,cxPVl)=cxPV
    then
      begin
        if CheckZugriffT(68)=false then exit;
        if NetLock(fPvProben,snr,NetJobNr)=false then exit;
        LoadPvProbe(snr,Data);
        WinClr(gx('2449:Vorläufige Probe löschen'));
        WinSet(sx2(gx('2450:Die vorläufige Probe %1 vom %2'),cxPV+GetPiKey(Data.PiDat,Data.PiLfd),DatumStri(Data.PiDat)));
        GetKunde(Data.KundenNummer0,KuSatz);
        WinSet(gx('2451:für Kunde Nr. ')+stri(Data.KundenNummer0)+' = '+Strip(KuSatz.KKuerzel));
        if Data.KundenNummer1>0
          then
            begin
              GetKunde(Data.KundenNummer1,KuSatz);
              WinSet(gx('2452:und für Kunde Nr. ')+stri(Data.KundenNummer1)+' = '+Strip(KuSatz.KKuerzel));
            end;
        if Data.KundenNummer2>0
          then
            begin
              GetKunde(Data.KundenNummer2,KuSatz);
              WinSet(gx('2453:und für Kunde Nr. ')+stri(Data.KundenNummer2)+' = '+Strip(KuSatz.KKuerzel));
            end;
        WinSet(gx('2454:löschen ?'));
        WinShowIcon(1,3,control);
        NetUnlock(fPvProben,snr,NetJobNr);
        if (control=0)
          then DelPV(snr);
        //AnzeigeRefresh(nil);
        exit;
      end;

  if CheckZugriffT(67)=false then exit;
  if NetLock(fProben,snr,NetJobNr)=false then exit;
  LoadSatz(snr,Data);
  WinClr(gx('2455:Probeneingang löschen'));
  WinSet(sx2(gx('2456:Den Probeneingang %1 vom %2'),cxPI+GetPiKey(Data.PiDat,Data.PiLfd),DatumStri(Data.PiDat)));
  GetKunde(Data.KundenNummer0,KuSatz);
  WinSet(gx('2457:für Kunde Nr. ')+stri(Data.KundenNummer0)+' = '+Strip(KuSatz.KKuerzel));
  if Data.KundenNummer1>0
    then
      begin
        GetKunde(Data.KundenNummer1,KuSatz);
        WinSet(gx('2458:und für Kunde Nr. ')+stri(Data.KundenNummer1)+' = '+Strip(KuSatz.KKuerzel));
      end;
  if Data.KundenNummer2>0
    then
      begin
        GetKunde(Data.KundenNummer2,KuSatz);
        WinSet(gx('2459:und für Kunde Nr. ')+stri(Data.KundenNummer2)+' = '+Strip(KuSatz.KKuerzel));
      end;
  WinSet(gx('2460:löschen ?'));
  WinShowIcon(1,3,control);
  NetUnlock(fProben,snr,NetJobNr);  // zuerst entsperren und gleich wieder sperren
  if (control=0)
    then DelPI(snr);
  //AnzeigeRefresh(nil);
end;

procedure TProbeAuswahl.DelPi(snr:integer);
var
  mEvalData : TEvalData;
  mKuSatz : KundenType;
begin
  if NetLock(fProben,snr,NetJobNr)=false
  then exit;

  // Speicher wird in TMain.OnEvalDB_Call freigegeben
  mEvalData := TEvalData.Create;
  try
    LoadSatz(snr,Data);
    GetKunde(Data.KundenNummer0, mKuSatz);
    mEvalData.Probe.SatzNr := snr;
    mEvalData.Probe.Status := TProbeConst.TStatus.Geloescht;
    mEvalData.Probe.LadisProbe := Data;
    mEvalData.Probe.KundenListe.Add(TKunde.Create(mKuSatz));
    mEvalData.MessageWin := Self.Handle;
    mEvalData.MessageType := cOnGanzePI_Geloescht;
//    TProbeData.StaticLoescheProbeEx(GetPiKey(Data.PIDat,Data.PILfd));
    PostMessage(Application.MainFormHandle,
                cOnEvalDB_Call,
                Integer(mEvalData),
                Integer(cEvalDataFreeMem));
//    Application.ProcessMessages;
  finally
    NetUnlock(fProben,snr,NetJobNr);
    //mEvalData.Free;
  end;
end;

procedure TProbeAuswahl.DelPiPrim(snr:integer);
var i,k,sn,KuNr : integer;
    sh : string;
    n1 : TTreeNode;
    mKuSatz : KundenType;
    mPI64: int64;
    mProbe: TProbe;
    mProbenListe: TProbenListe;
    mTreeNode: TTreeNode;
begin
  if NetLock(fProben,snr,NetJobNr)=false
  then exit;

  try
    LoadSatz(snr,Data);
    GetKunde(Data.KundenNummer0, mKuSatz);

    for i:=1 to MaxPruefAuftrag do
      with Data.PruefAuftrag[i] do
        if Art>0
          then
            begin
              if (PbDat>0) and (PbLfd>0)
                then ProbPbVz.DeleteStr(GetPiKey(PbDat,PbLfd),snr);
              sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
              if sn>0
                then
                  begin
                    DeleteDatenSatz(fPruef,sn);
                    PruefVz.DeleteStr(GetPruefKey(Data.PiDat,Data.PiLfd,i),sn);
                    TryStrToInt64(GetPiKey(Data.PiDat,Data.PiLfd),mPI64);
                    TLaborDatum.StaticLoescheLaborzeit(mPI64, i);
                  end;
            end;
    ProbPiVz.DeleteStr(GetPiKey(Data.PiDat,Data.PiLfd),snr);
    ProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd),snr);

    if Data.KundenNummer1>0
    then ProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer1,Data.PiDat,Data.PiLfd),snr);

    if Data.KundenNummer2>0
    then ProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer2,Data.PiDat,Data.PiLfd),snr);

    DeleteDatenSatz(fProben,snr);
    // Speicher wird, wenn es keine Probleme gibt, in TMain.DelPI freigegeben
    mProbe := TProbe.Create;
    mProbenListe:= TProbenListe.Create;
    try
      mProbenListe.Add(mProbe);
      mProbe.SatzNr := snr;
      mProbe.LadisProbe := Data;
      mProbe.KundenListe.Add(TKunde.Create(mKuSatz));
      PostMessage(Application.MainFormHandle,
                  cDelPI,
                  Integer(mProbenListe),
                  0);
    except
      mProbenListe.Free;
      raise;
    end;

    for k:=0 to 2 do
      begin
        KuNr:=Data.KundenNummer0;
        if k=1 then KuNr:=Data.KundenNummer1;
        if k=2 then KuNr:=Data.KundenNummer2;
        if KuNr>0
          then
            begin
              n1:=nil;
              for i:=1 to TreeView.Items.Count-1 do
                if (TreeView.Items[i].Data=Ptr(-4)) and
                   (ValNr(TreeView.Items[i].Text)=KuNr)
                  then n1:=TreeView.Items[i];
              if n1<>nil
                then
                  begin
                    n1:=n1.getFirstChild;
                    sh:=cxPI+GetPiKey(Data.PiDat,Data.PiLfd);
                    while n1<>nil do
                      if Copy(n1.Text,1,Length(sh))<>sh then n1:=n1.GetNext else break;
                    if n1<>nil
                      then
                        begin
                          while n1.getFirstChild<>nil do
                            n1.getFirstChild.Delete;   // alle Unterknoten löschen
                          n1.Delete;                   // nun diesen Knoten löschen
                        end;
                  end;
            end;
      end;
  finally
    NetUnlock(fProben,snr,NetJobNr);
  end;
//  AnzeigeRefresh(nil);
end;

procedure TProbeAuswahl.DelPv(snr:integer);
var i,k,KuNr : integer;
    sh : string;
    n1 : TTreeNode;
begin
  if NetLock(fPvProben,snr,NetJobNr)=false then exit;
  LoadPvProbe(snr,Data);
  PvProbPiVz.DeleteStr(GetPiKey(Data.PiDat,Data.PiLfd),snr);
  PvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer0,Data.PiDat,Data.PiLfd),snr);
  if Data.KundenNummer1>0
    then PvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer1,Data.PiDat,Data.PiLfd),snr);
  if Data.KundenNummer2>0
    then PvProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer2,Data.PiDat,Data.PiLfd),snr);
  DeleteDatenSatz(fPvProben,snr);
  for k:=0 to 2 do
    begin
      KuNr:=Data.KundenNummer0;
      if k=1 then KuNr:=Data.KundenNummer1;
      if k=2 then KuNr:=Data.KundenNummer2;
      if KuNr>0
        then
          begin
            n1:=nil;
            for i:=1 to TreeView.Items.Count-1 do
              if (TreeView.Items[i].Data=Ptr(-4)) and
                 (ValNr(TreeView.Items[i].Text)=KuNr)
                then n1:=TreeView.Items[i];
            if n1<>nil
              then
                begin
                  n1:=n1.getFirstChild;
                  sh:=cxPV+GetPiKey(Data.PiDat,Data.PiLfd);
                  while n1<>nil do
                    if Copy(n1.Text,1,Length(sh))<>sh then n1:=n1.GetNext else break;
                  if n1<>nil
                    then
                      begin
                        while n1.getFirstChild<>nil do
                          n1.getFirstChild.Delete;   // alle Unterknoten löschen
                        n1.Delete;                   // nun diesen Knoten löschen
                      end;
                end;
          end;
    end;
  NetUnlock(fPvProben,snr,NetJobNr);
end;

procedure TProbeAuswahl.diesePValsPIbernehmen1Click(Sender: TObject);
var snr,control,LfdNr,NeuPnr,NeuSnr : integer;
    NeuDat : TTag;
    PiSatz : ProbenType;
begin
  if not(Assigned(MerkNode)) then if SuchSelected(nil)=0 then;
  if MerkNode=nil then exit;
  if (Integer(MerkNode.Data)<=0) or (Copy(MerkNode.Text,1,2)<>cxPV)
    then exit; // nicht auf PV geklickt
  snr:=Integer(MerkNode.Data);
  LoadPvProbe(snr,PiSatz);
  WinClr(sx2(gx('2718:%1 als %2 übernehmen'),cxPV,cxPI));
  WinSet(gx('2719:Soll die vorläufige Probe ')+cxPV+GetPIKey(PiSatz.PiDat,PiSatz.PiLfd));
  WinSet(sx1(gx('2720:als neue %1 übernommen werden ?'),cxPI));
  WinShowIcon(3,3,control);
  if control<>0 then exit;
  DelPv(snr);
  NeuPnr:=PiSatz.KundenNummer0;
  NeuDat:=DatumVali(KurzDatumStr(Date));  // 12.05.2010 korr.
  if NeuPnr=0 then exit; // unvollständiger Datensatz
  OpenArchiv(GetMjAusDat(NeuDat));
  ProbPiVz.SetQuickFlag(true);  // 16.12.2013 versuchen, Leck abzudichten
  ProbPiVz.Lock;                // exclusiven Zugriff sichern
  LfdNr:=0;
  repeat
    LfdNr:=LfdNr+1;
    NeuSnr:=ProbPiVz.ReadStr(GetPiKey(NeuDat,LfdNr));
    if NeuSnr=0
      then NeuSnr:=ArProbPiVz.ReadStr(GetPiKey(NeuDat,LfdNr));
  until (NeuSnr=0) or (LfdNr>9999);
  InsertIntegerSatz(fProben,NeuPnr,NeuSnr);  // belegt neuen Speicher
  ProbPiVz.InsertStrTemp(GetPiKey(NeuDat,LfdNr),NeuSnr);
  ProbPiVz.Save;                                               // 16.12.2013 speichern
  ProbPiVz.UnLock;                                             // und freigeben
  ProbPiVz.SetQuickFlag(false); // 16.12.2013 Ende Korrekturen zum Leck abdichten

  ProbenVz.InsertStr(GetProbenKey(NeuPnr,NeuDat,LfdNr),NeuSnr);
  //Clear(Data,Sizeof(Data));
  Data:=PiSatz;   // hier komplett übernehmen
  //Data.KundenNummer0:=NeuPnr;  // ist schon belegt
  Data.PiDat:=NeuDat;
  Data.PiLfd:=LfdNr;
  Data.PVDat:=PiSatz.PIDat;
  Data.PVLfd:=PiSatz.PILfd;
  SaveSatz(NeuSnr,Data);
  AnzeigeRefresh(nil);
  LoadSatz(NeuSnr,Data);
  ActJob(NetJobNr,self);

  SatzEingabe(NeuPnr,NeuDat,LfdNr,0);
  ErneutAnzeigen:=true;
end;

{{
Dummy
}
procedure TProbeAuswahl.DoKundeAendernMessageReceiverPrc(var aMsg: TMessage);
begin
end;

procedure TProbeAuswahl.doppeltePisuchen1Click(Sender: TObject);
                                                                  // ab 04.12.06 lokal suchen
var i,j,sn,control : integer;
    st : string;
    b1,b2 : boolean;
    Vz : TMVerz;
    PSatz : ProbenType;
    Info : TInfoTextanzeige;
begin
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.ObenText.Caption:=gx('2695:Die Datenverzeichnisse werden neu aufgebaut.');
  Info.SetMax(fFileSize(fProben) div 64,gx('2696:doppelte Proben suchen...'));
  b1:=false; b2:=false;
  Vz:=TMVerz.Create;
  Vz.Assign(NormDirVz+'TMP'+Stri(PcNr)+'.VES',10,1);  //##
  for sn:=1 to fFilesize(fProben)-1 do
    begin
      if (sn and $3f)=1 then Info.Up;
      fSeek(fProben,sn);
      fRead(fProben,PSatz);
      st:=GetPiKey(PSatz.PiDat,PSatz.PiLfd);
      i:=Vz.ReadStr(st);
      if i>0
        then
          begin
            // doppelt vorhanden
            b1:=true;
            WinClr(gx('2697:doppelte PI vorhanden'));
            WinSet(cxPI+st+gx('2698: ist doppelt vorhanden:'));
            fSeek(fProben,i);
            fRead(fProben,PSatz);
            WinSet(gx('2699:Satznr=')+Stri(i)+gx('2700: für KuNr.')+Stri(PSatz.KundenNummer0)+gx('2701: mit Status=')+Stri(PSatz.Abgeschlossen));
            fSeek(fProben,sn);
            fRead(fProben,PSatz);
            WinSet(gx('2702:Satznr=')+Stri(sn)+gx('2703: für KuNr.')+Stri(PSatz.KundenNummer0)+gx('2704: mit Status=')+Stri(PSatz.Abgeschlossen));
            WinSet(gx('2705:Soll ein Satz gelöscht werden ?'));
            WinShowIcon(1,3,control);
            if control=0
              then
                begin
                  j:=ValNr(InputBox(gx('2706:doppelte Probennummer löschen'),gx('2707:Welchen Satz löschen (')+Stri(i)+gx('2708: oder ')+Stri(sn)+')?',''));
                  if (j=i) or (j=sn)
                    then
                      begin
                        if j=i then begin Vz.DeleteStr(st,i); Vz.InsertStr(st,sn); end;
                        fSeek(fProben,j);
                        fRead(fProben,PSatz);
                        ProbPiVz.DeleteStr(st,j);
                        st:=GetProbenKey(PSatz.KundenNummer0,PSatz.PiDat,PSatz.PiLfd);
                        if ProbenVz.ReadStr(st)>0
                          then ProbenVz.DeleteStr(GetProbenKey(PSatz.KundenNummer0,PSatz.PiDat,PSatz.PiLfd),j);
                        DeleteDatensatz(fProben,j);
                        if j=i then j:=sn else j:=i;  //auf andere Nr wechseln
                        fSeek(fProben,j);
                        fRead(fProben,PSatz);
                        st:=GetProbenKey(PSatz.KundenNummer0,PSatz.PiDat,PSatz.PiLfd);
                        if ProbPiVz.ReadStr(st)<>j
                          then ProbPiVz.InsertStr(st,j);
                        if ProbenVz.ReadStr(st)<>j
                          then ProbenVz.InsertStr(GetProbenKey(PSatz.KundenNummer0,PSatz.PiDat,PSatz.PiLfd),j);
                        b2:=true;
                      end;
                end;
          end
        else Vz.InsertStr(st,sn);
    end;
  vz.Free;
  DeleteFile(NormDirVz+'TMP'+Stri(PcNr)+'.VES');  //##
  Info.Free;
  if b1 and b2
    then ZurInfo(gx('2709:Es wurden Änderungen vorgenommen. Bitte alle ausloggen und Hilfsprogramme/Reorganisieren !'))
    else
      if b1
        then ZurInfo(sx1(gx('2710:Es wurden zwar %1-Doppel gefunden, diese wurden jedoch nicht geändert !!!'),cxPI))
        else ZurInfo(sx1(gx('2711:Es wurden keine %1-Doppel gefunden.'),cxPI));
end;

procedure TProbeAuswahl.DruButtonClick(Sender: TObject);
var DruFrag: TDruckFrage;
    vonnr,bisnr : integer;
    Sofortdruck : boolean;
    procedure OffenePruefberichte(Art:integer);
    var snr : integer;
        found : boolean;
        sh : astring;
        PiSatz : ProbenType;
        AnSatz : AnalyseType;
        Drucker : TDru;
        procedure Drucksub(sn:integer);
        var i,KuNr,mSeite : integer;
            PrSatz : PruefType;
        begin
          mSeite := 1;
          if NetLock(fProben,sn,NetJobNr)=false then exit;
          LoadProbe(sn,PiSatz);
          for i:=1 to MaxPruefAuftrag do
          if PiSatz.PruefAuftrag[i].Art>0
          then
          if PiSatz.PruefAuftrag[i].PruefErgebnis in [1..3]
          then
          if (PiSatz.PruefAuftrag[i].Abgesendet and $01)=0  // noch nicht gedruckt
           then
            begin
             KuNr:=GetKuNrFuerAuftrag(i,PiSatz);
             if (KuNr>=VonNr) and (KuNr<=BisNr)
             then
             begin
              CheckPruefNummer(sn,i,PiSatz);
              GetPruefung(PiSatz.PiDat,PiSatz.PiLfd,i,PrSatz);
              GetAnalyseart(PiSatz.PruefAuftrag[i].Art,AnSatz);
              //MS 28.03.2018
              //Die Methode "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen. (Hier nil)
              DruckePruefBericht(Art in [2,3],false,0,PiSatz,PrSatz,AnSatz,Drucker,true,nil,mSeite);
              if Art in [1,3]
                then
                  PiSatz.PruefAuftrag[i].Abgesendet:=PiSatz.PruefAuftrag[i].Abgesendet or 1;
             end;
            end;
          SaveProbe(sn,PiSatz);
          NetUnlock(fProben,sn,NetJobNr);
        end;
    begin
      Drucker:=TDru.Create();
      case Art of
       1 : Drucker.Reset(2);  // Brief
       2 : Drucker.Reset(1);  // Blanko
       3 : Drucker.Reset(3);  // Fax
       else Drucker.Reset(0);
      end;
      ProbPiVz.FirstStr(sh,snr,found);
      while found do
        begin
          LoadProbe(snr,PiSatz);
          if (PiSatz.Gesamtergebnis>0) and  // bereits fertig
             (PiSatz.Abgeschlossen=0) // aber nicht abgeschlossen
            then
              begin
                DruckSub(snr);
              end;
          ProbPiVz.NextStr(sh,snr,found);
        end;
      if Drucker.PrintPageNr>0
        then if Sofortdruck then Drucker.Print else Drucker.Preview;
      Drucker.Free;
    end;
    procedure WiederholungPruefberichte;
    var i,control,snr,KuNr, mSeite : integer;
        found : boolean;
        st : astring;
        PiSatz : ProbenType;
        PrSatz : PruefType;
        AnSatz : AnalyseType;
        Drucker : TDru;
    begin
      WinClr(gx('2534:Prüfberichte zur Ablage drucken'));
      WinSet(gx('2535:Mit dieser Funktion können Sie die fertigen Prüfberichte eines'));
      WinSet(gx('2536:vergangenen Zeitraums in aufsteigender Reihenfolge ausdrucken.'));
      WinSet(gx('2537:Die Berichte werden auf Blankopapier, also mit Briefkopf gedruckt.'));
      if (VonNr>1) or (BisNr<99999999)
        then WinSet(sx2(gx('2538:Es werden nur die Kunden von %1 bis %2 berücksichtigt.'),Stri(VonNr),Stri(BisNr)))
        else WinSet(gx('2539:Sie haben den Kundenkreis nicht eingeschränkt.'));
      WinShowIcon(2,1,control);
      if control<>0 then exit;

      st:=InputBox(gx('2540:Prüfberichte zur Ablage drucken'),
                   sx1(gx('2541:Von welchem Datum an die %1s drucken?'),cxPB),'');
      st:=FormDatum(st);
      if Length(Strip(st))=0 then exit;
      st:=GetPiKey(DatumVali(st),1);
      Drucker:=TDru.Create();
      Drucker.Reset(1);  // 1=Brief,2=Blanko,3=Fax
      ProbPbVz.SearchStr(st,snr,found);
      while found do
        begin
          mSeite := 1;
          LoadProbe(snr,PiSatz);
          for i:=1 to MaxPruefAuftrag do
            if st=GetPiKey(PiSatz.PruefAuftrag[i].PBDat,PiSatz.PruefAuftrag[i].PBLfd)
              then
                begin
                  KuNr:=GetKuNrFuerAuftrag(i,PiSatz);
                  if (KuNr>=VonNr) and (KuNr<=BisNr)
                   then
                    begin
                      //CheckPruefNummer(sn,i,PiSatz); nicht checken, nicht speichern
                      GetPruefung(PiSatz.PiDat,PiSatz.PiLfd,i,PrSatz);
                      GetAnalyseart(PiSatz.PruefAuftrag[i].Art,AnSatz);
                      //MS 28.03.2018
                      //Die Methode "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen. (Hier nil)
                      DruckePruefBericht(true,false,0,PiSatz,PrSatz,AnSatz,Drucker,true,nil,mSeite);
                    end;
                end;
          ProbPbVz.NextStr(st,snr,found);
        end;
      if Drucker.PrintPageNr>0
        then if Sofortdruck then Drucker.Print else Drucker.Preview;
      Drucker.Free;
    end;
    procedure ListeDerPis;
    var i,snr : integer;
        mj : TMonatJahr;
        PiSatz : ProbenType;
        Drucker : TDru;
        procedure Newkopf;
        begin
          with Drucker do
            begin
                if PrintNr>0 then PrintNewpage;
                StartPage(2,0,0);
                PrintStand(gx('2542:Liste der PIs'));
                SetSchrift(36,0,0,'');
            end;
        end;
    begin
      Drucker:=TDru.Create();
      Drucker.Reset(1);  // 1=Brief,2=Blanko,3=Fax
      for snr:=1 to fFilesize(fProben)-1 do
       with Drucker do
        begin
          LoadProbe(snr,PiSatz);
          if (PrintNr=0) or (PrintNr>68)
            then Newkopf;
          PrintXY(1,-1,Stri(snr));
          if PiSatz.PiDat=0
            then PrintXY(6,-1,gx('2543:leer'))
            else
              begin
                PrintXY(6,-1,cxPI+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd));
                PrintXY(20,-1,gx('2544:Ku')+Stri(PiSatz.Kundennummer0));
                if PiSatz.KundenNummer1>0 then PrintWord('/'+Stri(PiSatz.Kundennummer1));
                if PiSatz.KundenNummer2>0 then PrintWord('/'+Stri(PiSatz.Kundennummer2));
                PrintXY(32,-1,Lefts(Strip(PiSatz.Produkt)+' '+Strip(PiSatz.Charge1),32));
                for i:=1 to 30 do
                 if PiSatz.PruefAuftrag[i].Art>0
                  then
                  begin
                   if PiSatz.PruefAuftrag[i].PbDat=0
                    then PrintXY(65,-1,cxPB+gx('2545:-offen-'))
                    else PrintXY(65,-1,cxPB+GetPiKey(PiSatz.PruefAuftrag[i].PbDat,PiSatz.PruefAuftrag[i].PbLfd));
                   PrintNewline;
                  end;
          end;
          PrintNewline;
        end;
      mj:=GetMonatJahr(Copy(Datum,4,7));
      Drucker.Printline(gx('2546:Archiv ')+GiveMonatStr(mj));
      OpenArchiv(mj);
      for snr:=1 to fFilesize(fArProben)-1 do
       with Drucker do
        begin
          LoadArProbe(snr,PiSatz);
          if (PrintNr=0) or (PrintNr>68)
            then Newkopf;
          PrintXY(1,-1,Stri(snr));
          if PiSatz.PiDat=0
            then PrintXY(6,-1,gx('2547:leer'))
            else
              begin
                PrintXY(6,-1,cxPI+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd));
                PrintXY(20,-1,gx('2548:Ku')+Stri(PiSatz.Kundennummer0));
                if PiSatz.KundenNummer1>0 then PrintWord('/'+Stri(PiSatz.Kundennummer1));
                if PiSatz.KundenNummer2>0 then PrintWord('/'+Stri(PiSatz.Kundennummer2));
                PrintXY(32,-1,Lefts(Strip(PiSatz.Produkt)+' '+Strip(PiSatz.Charge1),32));
                for i:=1 to 30 do
                 if PiSatz.PruefAuftrag[i].Art>0
                  then
                  begin
                   if PiSatz.PruefAuftrag[i].PbDat=0
                    then PrintXY(65,-1,gx('2549:PB-offen-'))
                    else PrintXY(65,-1,cxPB+GetPiKey(PiSatz.PruefAuftrag[i].PbDat,PiSatz.PruefAuftrag[i].PbLfd));
                   PrintNewline;
                  end;
          end;
          PrintNewline;
        end;
      if Drucker.PrintPageNr>0
        then if Sofortdruck then Drucker.Print else Drucker.Preview;
      Drucker.Free;
    end;
    procedure OffeneProbenlisteAufrufen;
    var Prg:TAuswertFrage;
    begin
      Application.CreateForm(TAuswertFrage,Prg);
      Prg.Init(2);
    end;
begin
  if AnzeigeArt=4
    then
      begin
        OffeneProbenlisteAufrufen;
        exit;
      end;
  DruFrag:=TDruckFrage.Create(Self);
  DruFrag.LabelVon.Caption:=gx('2550:Von Kunde :');
  DruFrag.LabelBis.Caption:=gx('2551:Bis Kunde :');
  DruFrag.Caption:=gx('2552:Formulare und Listen drucken');
  DruFrag.Von.Text:='1';
  DruFrag.Bis.Text:='99999999';
  DruFrag.Sortflag.Visible:=false;
  DruFrag.ListNr.Items.Clear;
  DruFrag.ListNr.Items.Add(gx('2553:Prüfberichte (Brief)'));
  DruFrag.ListNr.Items.Add(gx('2554:Prüfberichte (Blanko)'));
  DruFrag.ListNr.Items.Add(gx('2555:Prüfberichte (Fax)'));
  DruFrag.ListNr.Items.Add(gx('2556:Prüfberichte zur Ablage'));
  DruFrag.ListNr.Items.Add(gx('2557:Offene Proben als Liste'));
  DruFrag.ListNr.Items.Add(gx('2558:aktuelle Liste der PIs'));
  DruFrag.ListNr.ItemIndex:=1;  // als Vorgabe
  if DruFrag.ShowModal<>mrOK then begin DruFrag.Free; exit; end;
  // nun die Liste ausdrucken
  SofortDruck:=not(DruFrag.CheckDrucker.Checked);
  VonNr:=Vali(DruFrag.Von.Text);
  BisNr:=Vali(DruFrag.Bis.Text);
  case DruFrag.ListNr.ItemIndex of
    0,1,2 : OffenePruefberichte(DruFrag.ListNr.ItemIndex);
    3 : WiederholungPruefberichte;
    4 : OffeneProbenlisteAufrufen;
    5 : ListeDerPis;
  end;
  DruFrag.Free;
end;

procedure TProbeAuswahl.DruButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  case Button of
   mbRight : begin
               if Sender=DruButton then Print;
             end;
  end;
end;

procedure TProbeAuswahl.FormActivate(Sender: TObject);
var n1 : TTreenode;
begin
  Application.OnHint:=Nil;
  Main.AktStat(gx('2461:Proben - Auswahl'));
  if AutoScan then // ab 26.05.05
  begin
    // MS 14.11.2017 Beginn
    // Unterscheiden worauf sich AutoScan bezieht
    if FProbenBegleitscheinScanModus then
      btnAbschliessen.Click
    else
      ScannerButton.Click;
  end;
    // MS 14.11.2017 Ende
  if WFix.Probe1Neuaufbau=1   // nur bei 0 anzeigen, sonst für Archivsuche
    then if ErneutAnzeigen=false then exit;
  n1:=Treeview.Selected;
  if n1=nil then exit;
  if Copy(n1.Text,1,cxPBl)=cxPB then n1:=n1.Parent;
  if Copy(n1.Text,1,cxPIl)=cxPI then n1:=n1.Parent;
  if Copy(n1.Text,1,3)=gx('2462:<ab') then n1:=n1.Parent;
  if WFix.Probe1Neuaufbau=0   // nur bei 0 anzeigen, sonst für Archivsuche
   then
    if Integer(n1.Data)=-4  // Kundensatz
     then
      begin
        TreeView.Items.BeginUpdate;
        n1.Collapse(true);
        n1.Expand(false);
        TreeView.Items.EndUpdate;
        ErneutAnzeigen:=false;
      end;
  if ErneutAnzeigen then AnzeigeRefresh(Sender);
end;

procedure TProbeAuswahl.FormResize(Sender: TObject);
begin
  if Width<275 then Width:=275;
  if Height<200 then Height:=200;
  Panel1.Width:=ClientWidth-1;
  TreeView.Width:=Panel1.Width;
  TreeView.Height:=ClientHeight-TreeView.Top-1;
  HelpButton.Left:=Panel1.Width-62;
  EndButton.Left:=Panel1.Width-30;
end;

procedure TProbeAuswahl.FormShortCut(var Msg: TWMKey; var Handled: Boolean);
begin
  case Msg.CharCode of
    VK_F2:
    begin
      Handled := true;
      PIperScannersuchen1.Click;
    end;

    VK_F3:
    begin
      Handled := true;
      PBsperScannerabschliessen1.Click;
    end;
  end;//case
end;

procedure TProbeAuswahl.FreiTextSucheClick(Sender: TObject);
var snr : integer;
    mj : TMonatJahr;
    st,sh, sh1 : string;                                                        //MD 18.10.2013
    KuNr : integer;
    n,n2,FirstFound : TTreeNode;
    PSatz : ProbenType;
begin
  //if Integer(MerkNode.Data)>0 then MerkNode:=MerkNode.Parent; // aus PI auf Kunde
  //if Integer(MerkNode.Data)>0 then MerkNode:=MerkNode.Parent; // oder aus PB über PI auf Kunde
  while (MerkNode<>nil) and (Integer(MerkNode.Data)<>-4) do   // Kundeneintrag suchen
    MerkNode:=MerkNode.Parent; // nach oben hangeln
  if (MerkNode=nil) or (Integer(MerkNode.Data)<>-4)
    then
      begin
        ZurInfo(gx('2569:Bitte auf einen Kunden oder eine PI eines Kunden klicken.'));
        exit;
      end;
  MerkNode.Selected:=true;
  KuNr:=ValNr(MerkNode.Text);
  st:=InputBox(gx('2570:Freie Textsuche einer Probe für ')+Stri(KuNr),gx('2571:Geben Sie ein passendes Textfragment ein:'),'');
  if Length(st)=0 then exit;
  sh:=NoBlank(Ups(st));

  TreeView.Items.BeginUpdate;
  MerkNode.Expand(true);
  Application.ProcessMessages;                                                  //MD 09.05.2012 zur Sicherheit
  FirstFound:=nil;
  n:=MerkNode.getFirstChild;
  while (n<>nil) do
    begin
      //if (Integer(n.Data)=0) or (Copy(n.Text,1,3)=gx('2572:<ab'))
      //  then if n.HasChildren then n:=n.getFirstChild;  // in Unterzweig gehen
      if Copy(n.Text,1,cxPIl)=cxPI
        then
          begin
            calls.SuchPiEintrag(n.Text,snr,mj);
            if mj=0
              then LoadProbe(snr,PSatz)
              else LoadArProbe(snr,PSatz);
              sh1:= NoBlank(Ups(PSatz.Charge1)) +  NoBlank(Ups(PSatz.Charge2)); //MD 18.10.2013
            if (Pos(sh, sh1)>0)                                                 //MD 18.10.2013
              then
                begin
                  if FirstFound=nil
                    then begin FirstFound:=n; n.Selected:=true; Treeview.Selected:=n; end;
                  n:=n.getNextSibling;
                end
              else
                begin
                  n2:=n;
                  n:=n.getNextSibling;
                  if n=nil
                    then n:=n2.Parent.GetNextSibling;  // nächstes Elternelement
                  if Copy(n2.Text,1,cxPIl)=cxPI then n2.Delete;
                end;
          end
        else n:=n.getNext; //Sibling;   // nur in dieser Ebene
    end;
  if FirstFound<>nil then FirstFound.MakeVisible;
  TreeView.Items.EndUpdate;
end;

function TProbeAuswahl.GetPIPA_Bemerkung(const aPI: string; aPA: integer): string;
begin
  result := TProbeManager.StaticGetPIPA_Bemerkung(aPI,aPA);
end;

procedure TProbeAuswahl.HardcopyClick(Sender: TObject);
begin
  Delay(0);
  Print;
end;

procedure TProbeAuswahl.HelpButtonClick(Sender: TObject);
begin
//  HelpAnzeige('Zweite Seite vom Hilfesystem');
end;

procedure TProbeAuswahl.Herkunftslandndern1Click(Sender: TObject);
var snr : integer;
    mj : TMonatJahr;
    st : string;
begin
  if Lefts(MerkNode.Text,cxPBl)=cxPB then MerkNode:=MerkNode.Parent;
  if Lefts(MerkNode.Text,cxPIl)<>cxPI then exit;
  calls.SuchPiEintrag(MerkNode.Text,snr,mj);
  if snr=0 then exit;
  //if mj=0 then exit;

  {PiSt:=Copy(MerkNode.Text,cxPIl+1,10);
  Data.PiDat:=DatumVali(Pist[5]+Pist[6]+'.'+Pist[3]+Pist[4]+'.'+Pist[1]+Pist[2]);
  Data.PiLfd:=ValNr(Copy(Pist,7,4));
  PiSt:=GetPiKey(Data.PiDat,Data.PiLfd);
  snr:=ProbPiVz.ReadStr(PiSt);
  if snr=0 then exit; }

  if mj=0
    then LoadProbe(snr,Data)
    else LoadArProbe(snr,Data);
  st:=Strip(Data.HerkunftslandKz);
  st:=Strip(InputBox(gx('2684:Herkunftsland'),gx('2685:Herkunftsland: ')+Strip(Data.Charge1)+' '+Strip(Data.Charge2),st));
  SetStr(Ups(st),Data.HerkunftslandKz,Sizeof(Data.HerkunftslandKz));
  if mj=0
    then SaveProbe(snr,Data)
    else SaveArProbe(snr,Data);
end;

procedure TProbeAuswahl.HierarchieNum(Sender: TObject);
begin
  HierarchieSub(0);
end;

procedure TProbeAuswahl.HierarchieSub(SortArt:integer);
var i,knr,m,z : integer;
    st : string;
    KuSatz : KundenType;
    n,n1,n5 : TTreeNode;
    ms : TMemorystream;
    Stl : TStringlist;
    //mStl,Stl : TStringlist;
    Info : TInfoTextanzeige;
begin
  AnzeigeArt:=SortArt;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(0,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('2463:Proben: PI+PB pro Kunde'),Ptr(0));
  //n4:=TreeView.Items.AddChildObject(n1,'<Adressen ohne Kundenstatus>',Ptr(0));
  //{evtl raus, viel schneller
  //n5:=TreeView.Items.AddChildObject(n1,'<Kunden ohne Proben>',Ptr(0));
  {}
  n1.Expand(true);      // alle bisherigen Stufen anzeigen
  Info.SetMax(KundenNrVz.Anzahl div 16,'');
  ms:=TMemorystream.Create;
  //mStl:=TStringlist.Create;
  {Stl:=TStringlist.Create;
  ProbenVz.GetStlListe(Stl);
  l:=0;
  for i:=0 to Stl.Count-1 do
    if ValNr(Copy(Stl[i],1,8))<>l
      then
        begin
          l:=ValNr(Copy(Stl[i],1,8));  // nur die KuNr herausnehmen
          mStl.Add(Stri(l));
        end;
  Stl.Free;}
  //Application.ProcessMessages;  // versuchen, ob es schneller wird

  case SortArt of
    0 : KundenNrVz.GetSatznrListe(ms);
    1 : KundenSuVz.GetSatznrListe(ms);
  end;

  Stl:=TStringlist.Create;
  z:=0;
  for m:=ms.Size div 4 downto 1 do
    begin
      ms.Position:=(m-1)*4;
      ms.Read(knr,4);
      z:=z+1;
      if (z and $0f)=$0f then Info.Up;
      LoadKunde(knr,KuSatz);
      if KuSatz.Sperrflag=2
        then      // noch kein Kunde, 15.11.2007
        else
          begin
            //st:=GetProbenKey(KuSatz.Nummer,0,0);
            //ProbenVz.SearchStr(st,snr,found);  // sucht einen Satz >= Suchschlüssel
            //if Vali(Copy(st,1,8))=KuSatz.Nummer
            if KuSatz.Deaktiviert=0
            //if true //mStl.IndexOf(Stri(KuSatz.Nummer))>=0
              then
                begin
                  if KuSatz.Sperrflag=1 then st:='  (-)' else st:='';
                  n:=TreeView.Items.AddChildObjectFirst(n1,Stri(KuSatz.Nummer)+' '+
                              Strip(KuSatz.KKuerzel)+st,Ptr(-4));  // -4=Kunde mit Proben
                  TreeView.Items.AddChildObjectFirst(n,gx('2465:<Proben durchsuchen>'),Ptr(0));
                end
              else
                Stl.Add(Stri(KuSatz.Nummer)+' '+Strip(KuSatz.KKuerzel));
          end;
    end;
  //mStl.Free;
  ms.Free;
  n5:=TreeView.Items.AddChildObjectFirst(n1,gx('2466:<deaktivierte Kunden>'),Ptr(0));
  //n5.MoveTo(n1,naAddChildFirst);
  for i:=0 to Stl.Count-1 do
    begin
      TreeView.Items.AddChildObjectFirst(n5,Stl[i],Ptr(-5));  // -5=deaktivierte Kunden, vormals Ku ohne Proben
    end;
  Stl.Free;
  TreeView.Items.AddChildObjectFirst(n1,gx('2467:<Neue Probe erfassen>'),Ptr(-1));
  n1.Expand(false);
  Info.Close;
  TreeView.Items.Item[0].Expand(false);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.Item[0];
  TreeView.Items.EndUpdate;
  Application.ProcessMessages;
end;

procedure TProbeAuswahl.HierarchieSuch(Sender: TObject);
begin
  HierarchieSub(1);
end;

procedure TProbeAuswahl.InfoZeigenClick(Sender: TObject);
var j,sn : integer;
    Prg : TKundenInfo;
begin
  while (MerkNode<>nil) and (Integer(MerkNode.Data)<>-4) do   // Kundeneintrag suchen
    MerkNode:=MerkNode.Parent; // nach oben hangeln
  if MerkNode=nil then exit;
  j:=ValNr(MerkNode.Text);
  if j=0 then exit;
  sn:=KundenNrVz.ReadInt(j);
  if sn=0 then exit;
  Application.CreateForm(TKundenInfo,Prg);
  Prg.Run(j);
end;

procedure TProbeAuswahl.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  MerkScreenPosSize(self,WFix.Probe1Koord,WFix.Probe1KoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caFree;
end;

procedure TProbeAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  mnCSM.Visible := CheckZugriff(264);
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('2424:Probeneingang erfassen'),0);
  PiScanButton.Caption:=cxPI+'-Scan';
  PiSortButton.Caption:=cxPI;
  PbSortButton.Caption:=cxPB;
  ErneutAnzeigen:=false;
  AutoScan:=false;
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  SetScreenPosSize(self,WFix.Probe1Koord,WFix.Probe1KoGross,NetJobNr);
  MailButton.Visible:=false; //Pos('MAXX',Ups(WFix.DruckerAnschluss[4]))>0; //## 17.12.2010 unbenutzt
end;

procedure TProbeAuswahl.KonsistenzprfungbeiarchvProben1Click(Sender: TObject);
begin
   MOKonsistenzpruefung;
end;

procedure TProbeAuswahl.KonsistenzprfungbeilfdProben1Click(Sender: TObject);
begin
  LfdKonsistenzpruefung; // ohne Netzwerksperren
end;

procedure TProbeAuswahl.KundenEingabe(KuNr : integer);
var snr : integer;
    Prg : TKundenStamm;
    KuSatz : KundenType;
begin
  if KuNr<=0 then exit;
  snr:=KundenNrVz.ReadInt(KuNr);
  if snr=0
    then
      begin
        if CheckZugriffT(23)=false then exit;
        InsertIntegerSatz(fKunden,KuNr,snr);
        KundenNrVz.InsertInt(KuNr,snr);
        Clear(KuSatz,Sizeof(KuSatz));
        SetStr(gx('2431:unbekannt'),KuSatz.KKuerzel,Sizeof(KuSatz.KKuerzel));
        KuSatz.Nummer:=KuNr;
        SaveKunde(snr,KuSatz);
      end;
  if snr>0
    then
      begin
        if CheckZugriffT(21)=false then exit;
        Application.CreateForm(TKundenStamm,Prg);
        Prg.Run(KuNr);
      end;

end;

procedure TProbeAuswahl.LInput(Sender: TObject; var Key: Char);
begin
  if Sender=TreeView then KeyInput(9,Key) else KeyInput(0,Key);
end;

procedure TProbeAuswahl.ListederoffenenPVerstellen1Click(Sender: TObject);
    var j,snr : integer;
        found : boolean;
        st : astring;
        KuSatz : KundenType;
        Info : TInfoTextanzeige;
        Stl : TStringlist;
        Drucker : TDru;
begin
      Drucker:=TDru.Create();
      Drucker.Reset(0);
      Drucker.Titel:=sx1(gx('2721:Offene %1'),cxPV);
      Application.CreateForm(TInfoTextanzeige,Info);

      Info.SetMax(PvProbPiVz.Anzahl,sx2(gx('2722:Es sind %1 %2-Proben gespeichert'),Stri(PvProbPiVz.Anzahl),cxPV));
      Stl:=TStringlist.Create;
      Stl.BeginUpdate;
      PvProbPiVz.FirstStr(st,snr,found);
      while found do
        begin
          Info.Up;
          LoadPvProbe(snr,Data);
          if Data.KundenNummer0>0
            then
              Stl.Add(Rights('000000'+Stri(Data.PiDat),5)+
                             Rights('000'+Stri(Data.PiLfd),3)+
                             Rights('00000'+Stri(snr),6));
          PvProbPiVz.NextStr(st,snr,found);
        end;
      Stl.EndUpdate;
      Stl.Sort;

      for j:=0 to Stl.Count-1 do
            begin
              st:=Stl[j];
                with Drucker do
                  begin
                    if (PrintNr=0) or (PrintNr>66)
                      then
                        begin
                          if PrintNr>1 then PrintNewPage;
                          StartPage(2,0,0);
                          PrintStand(sx1(gx('2723:Liste der %1-Proben'),cxPV));
                          SetSchrift(36,0,0,'');
                          PrintXY(1,6,cxPV+gx('2724:-Nummer'));
                          PrintXY(15,6,gx('2725:Datum'));
                          PrintXYR(30,6,gx('2726:Kunden-Nr'));
                          PrintXY(32,6,gx('2727:Kunde'));
                          PrintXY(55,6,gx('2728:Probenbezeichnung'));
                          RahmenXY(1,6,80,6,1,0,0);
                          PrintNr:=7;
                        end;
                    LoadPvProbe(Vali(Copy(st,9,6)),Data);
                    GetKunde(Data.KundenNummer0,KuSatz);
                    PrintXY(1,-1,cxPV+GetPiKey(Data.PiDat,Data.PiLfd));
                    PrintXY(15,-1,DatumStri(Data.PIDat));
                    PrintXYR(30,-1,Stri(KuSatz.Nummer));
                    PrintXY(32,-1,Strip(KuSatz.KKuerzel));
                    PrintXY(55,-1,Lefts(Strip(Data.Charge1)+' '+Strip(Data.Charge2),30));
                    PrintNewline;
                  end;
            end;
      Info.Close;
      Stl.Free;
      if Drucker.PrintNr>0 then Drucker.PrintNewpage;
      Drucker.Preview;
      Drucker.Free;
end;

procedure TProbeAuswahl.LoadSatz(sn:integer; var Satz:ProbenType);
begin
  Clear(Satz,Sizeof(Satz));
  if fProben=0 then exit;
  fSeek(fProben,sn);
  fRead(fProben,Satz);
end;

procedure TProbeAuswahl.MatchClick(Sender: TObject);
var Prg : TMatchAuswahl;
    n1 : TTreeNode;
begin
  Application.CreateForm(TMatchAuswahl,Prg);
  Prg.Init(2,0);
  Prg.ShowModal;
  n1:= Treeview.Items.GetFirstNode;
  if n1<>nil then n1:= n1.GetNext;

  while n1<>nil do
    if ValNr(n1.Text)=Prg.SuchNummer
      then begin {n1.Expand(true)}; n1.Selected:=true; n1.MakeVisible; break; end
      else n1:=n1.getNextSibling;
  if n1=nil
    then
      begin
        n1:=TreeView.TopItem.getFirstChild;
        while n1<>nil do
          if Pos(gx('2606:<Kunden'),n1.Text)>0
            then begin n1:=n1.getFirstChild; break; end
            else n1:=n1.getNextSibling;
        while n1<>nil do
          if ValNr(n1.Text)=Prg.SuchNummer
            then begin {n1.Expand(true)}; n1.Selected:=true; n1.MakeVisible; break; end
            else n1:=n1.getNextSibling;
      end;
  Prg.Free;
end;

procedure TProbeAuswahl.MerkeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var Art,control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  Art:=0;
  if Sender=TreeView then Art:=9;
  KeyinControl(Art,control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TProbeAuswahl.mnCSMClick(Sender: TObject);
begin
  TfAuftragOhnePi.ShowAuftragOhnePi(NeuEingabe, PIperScannersuchen1Click);
end;

procedure TProbeAuswahl.NeuButtonClick(Sender: TObject);
var KuNr : integer;
    PiSatz : ProbenType;
begin
  if not(Assigned(MerkNode)) then if SuchSelected(nil)=0 then;
  if (Integer(MerkNode.Data)=-4) or (Integer(MerkNode.Data)=-5)
    then NeuEingabe(ValNr(MerkNode.Text))
    else
      begin
        KuNr:=0;
        if Copy(MerkNode.Text,1,cxPBl)=cxPB
          then MerkNode:=MerkNode.Parent;
        if (Copy(MerkNode.Text,1,cxPIl)=cxPI) and (Integer(MerkNode.Data)>0)
          then
            begin
              LoadProbe(Integer(MerkNode.Data),PiSatz);
              KuNr:=PiSatz.KundenNummer0;
            end;
        NeuEingabe(KuNr);
      end;
end;

procedure TProbeAuswahl.NeuEingabe(Pnr: Integer; aAuftragOhnePi : TfAuftragOhnePi = nil);
var ProbVor : TProbenVorabfrage;
  I: Integer;
  mInfo : TInfoTextanzeige;
begin
  FAuftragOhnePi := aAuftragOhnePi;
  if CheckZugriffT(62)=false then exit;
  // MS 14.02.2018 >>>
  // Wenn aAuftragOhnePi zugewiesen ist, bedeutet dies zurzeit, dass hier jetzt
  // aus einem oder mehrere CSM-Import-Datensätze Aufträge erzeugt werden sollen.
  // aAuftragOhnePi ist ein Formular, in dem die Import-Daten in einem Grid verwaltet werden.
  // Aus den ausgewählten Zeilen dieses Grids werden hier die Aufträge erzeugt.
  if Assigned(aAuftragOhnePi)then
  begin
    // Ist überhaupt eine Zeile ausgewählt?
    if aAuftragOhnePi.grdMaster.SelectedRows.Count = 0 then
      raise Exception.Create('Nichts ausgewählt!');
    // Laufbalken anzeigen.
    mInfo := TInfoTextanzeige.Create(nil);
    // Controls während der ganzen Aktion abschalten.
    aAuftragOhnePi.grdDetail.DataSource.DataSet.DisableControls;
    try
      mInfo.ProgressBar.Max := aAuftragOhnePi.grdMaster.SelectedRows.Count;
      mInfo.SetText('Proben anlegen!');
      // Alle ausgewälhten Datensätze durchlaufen.
      for I := 0 to aAuftragOhnePi.grdMaster.SelectedRows.Count-1  do
      begin
        // Prüfen ob, Dataset-Cursor auf den richtigen Datensatz gesetzt werden kann.
        if not aAuftragOhnePi.grdMaster.DataSource.DataSet.BookmarkValid(aAuftragOhnePi.grdMaster.SelectedRows[i])then
          raise Exception.Create('Datensatz zum Erzeugen eines neuen Auftrages nicht gefunden!');
        // Dataset-Cursor auf den richtigen Datensatz setzen.
        aAuftragOhnePi.grdMaster.DataSource.DataSet.GotoBookmark(aAuftragOhnePi.grdMaster.SelectedRows[i]);
        // Ab hier läuft alles wie bei manueller Anlage.
        // Allerdings entfällt die Auswahl der Analyseart und der Parameter,
        // denn diese Werte werden alle automatisch vorbelegt.
        Application.CreateForm(TProbenVorabfrage,ProbVor);
        // Damit ProbVor "weis", dass es sich um eine automatisierte Auftraganlage
        // handelt, wird das neue property prpUniLab entsprechend gesetzt.
        ProbVor.prpUniLab := aAuftragOhnePi;
        // Es wird immer ein Auftrag angelegt.
        ProbVor.AnzahlPIs.Text := '1';
        ProbVor.Run;  // erstes Vorbelegen und komplette Eingabe ausführen
        ProbVor.OkButton.Click;
        mInfo.Up;
      end;
    finally
      // Info schliessen.
      mInfo.Close;
      // Controls wieder anschalten.
      aAuftragOhnePi.grdDetail.DataSource.DataSet.EnableControls;
    end;
  end
  // <<< MS 14.02.2018
  else
  begin
    Application.CreateForm(TProbenVorabfrage,ProbVor);
    if Pnr>0 then
      ProbVor.KundeNr.Text:=Stri(Pnr);
    ProbVor.Run;  // erstes Vorbelegen und komplette Eingabe ausführen
  end;
  ErneutAnzeigen:=true;
end;

procedure TProbeAuswahl.NeuPruefbericht(PiDat:TTag; PiLfd:integer);
var snr : integer;
    st : string;
    ProbenSatz : ProbenType;
begin
  st:=Ups(InputBox(sx1(gx('2432:%1-Nummer eingeben'),cxPI),sx1(gx('2433:Geben Sie die %1-Nummer ein:'),cxPI),''));
  if Length(Strip(st))=0 then exit;
  if Lefts(st,cxPIl)=cxPI then Delete(st,1,2);
  snr:=ProbPiVz.ReadStr(st);
  if snr=0 then exit;
  if CheckZugriffT(61)=false then exit;
  LoadProbe(snr,ProbenSatz);
  SatzEingabe(ProbenSatz.KundenNummer0,Probensatz.PiDat,Probensatz.PiLfd,0);
end;

procedure TProbeAuswahl.NeuPvEingabe(Pnr: Integer);
var NeuPnr,NeuSnr,LfdNr,control : integer;
    NeuDat : TTag;
    KuSatz : KundenType;
begin
  ZurInfo(gx('2434:Diese Funktion ist deaktiviert.'));
  exit;
  if CheckZugriffT(68)=false then exit;
  if Pnr=0
    then
      begin
        Pnr:=ValNr(InputBox(gx('2436:Kundennummer eingeben'),gx('2437:Von welchem Kunden kommt die vorl.Probe ?'),''));
      end;
  if Pnr=0 then exit;
  NeuPnr:=Pnr;
  NeuDat:=DatumVali(KurzDatumStr(Date));
  if (NeuPnr=0) or (NeuDat=0) then exit;
  if DatumTest(DatumStri(NeuDat))=0 then exit;
  if KundenNrVz.ReadInt(NeuPnr)=0 then exit;
  GetKunde(NeuPnr,KuSatz);
  if KuSatz.Sperrflag=2
    then
      begin
        WinClr(gx('2438:Kunde ist noch "Vorläufig"'));
        WinSet(gx('2439:Achtung !'));
        WinSet(gx('2440:Bei diesem Kunden ist noch der Vorläufigkeitsvermerk im Kundensatz angehakt.'));
        WinSet(gx('2441:Dieser muss zunächst verändert werden, damit die erste Probe eingegeben werden kann.'));
        WinShowIcon(0,4,control);
        exit;
      end;
  if KuSatz.Sperrflag=1
    then
      begin
        WinClr(gx('2442:Achtung: Kunde mit Sperrkennzeichen'));
        WinSet(gx('2443:Achtung !'));
        WinSet(gx('2444:Bei diesem Kunden ist der Sperrvermerk im Stammsatz gesetzt !'));
        WinSet(gx('2445:Soll die neue Probe dennoch angelegt werden ?'));
        WinShowIcon(3,3,control);
        if control<>0 then exit;
      end;

  LfdNr:=0;
  repeat
    LfdNr:=LfdNr+1;
    NeuSnr:=PvProbPiVz.ReadStr(GetPiKey(NeuDat,LfdNr));
  until (NeuSnr=0) or (LfdNr>9999);
  InsertIntegerSatz(fPvProben,NeuPnr,NeuSnr);  // belegt neuen Speicher
  PvProbenVz.InsertStr(GetProbenKey(NeuPnr,NeuDat,LfdNr),NeuSnr);
  PvProbPiVz.InsertStr(GetPiKey(NeuDat,LfdNr),NeuSnr);
  Clear(Data,Sizeof(Data));
  Data.KundenNummer0:=NeuPnr;
  Data.PiDat:=NeuDat;
  Data.PiLfd:=LfdNr;
  SavePvProbe(NeuSnr,Data);
  AnzeigeRefresh(nil);
  LoadPvProbe(NeuSnr,Data);
  //Show;
  ActJob(NetJobNr,self);

  SatzPvEingabe(NeuPnr,NeuDat,LfdNr);
  ErneutAnzeigen:=true;
end;

procedure TProbeAuswahl.nfosfreinenKundenoffengeradefertig1Click(Sender: TObject);
var Prg : TAuswertFrage;
begin
     Application.CreateForm(TAuswertFrage,Prg);
  if (ValNr(MerkNode.Text)>0) and (Integer(MerkNode.Data)<0)
    then Prg.KuNr.Text:=MerkNode.Text;
  Prg.Init(11);
end;

procedure TProbeAuswahl.OffeneAnalysenClick(Sender: TObject);
var Prg:TAuswertFrage;
begin
  Application.CreateForm(TAuswertFrage,Prg);
  Prg.Init(2);
end;

procedure TProbeAuswahl.OffenSortClick(Sender: TObject);
var i,j,snr,knr,m,z : integer;
    st,sh : string;
    KuSatz : KundenType;
    AnSatz : AnalyseType;
    n1,n2 : TTreeNode;
    Info : TInfoTextanzeige;
    Stl : TStringlist;
    ms : TMemorystream;
begin
  AnzeigeArt:=4;
  TreeView.Items.BeginUpdate;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(0,'');
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,gx('2485:offene Proben, sortiert nach Analyseart'),Ptr(0));
  TreeView.Items.AddChildObject(n1,gx('2486:<Neue Probe erfassen>'),Ptr(-1));
  n1.Expand(true);      // alle bisherigen Stufen anzeigen
  Info.SetMax((ProbPiVz.Anzahl div 32)+(AnalyseVz.Anzahl div 8),
              sx1(gx('2487:Es sind %1 Proben gespeichert'),Stri(ProbPiVz.Anzahl)));
  Stl:=TStringlist.Create;
  Stl.BeginUpdate;
  ms:=TMemorystream.Create;
  ProbPiVz.GetSatznrListe(ms);
  for m:=1 to ms.Size div 4 do
    begin
      ms.Position:=(m-1)*4;
      ms.Read(snr,4);
      if (m and $1f)=$1f then Info.Up;
      LoadSatz(snr,Data);
      if Data.Abgeschlossen=0
        then
          for i:=1 to MaxPruefAuftrag do
            with Data.PruefAuftrag[i] do
              if Art>0
                then
                  if Data.PruefAuftrag[i].PruefErgebnis=0
                    then
                      begin
                        Stl.Add(Rights('00000000'+Stri(Data.PruefAuftrag[i].Art),8)+
                                Rights('000000'+Stri(Data.PiDat),5)+
                                Rights('000'+Stri(Data.PiLfd),3)+
                                Rights('00000'+Stri(snr),6));
                      end;
    end;
  Stl.EndUpdate;
  Stl.Sort;
  ms.Free;

  ms:=TMemorystream.Create;
  AnalyseVz.GetSatznrListe(ms);
  z:=0;
  KundenNrVz.SetQuickFlag(true);
  //AnalyseVz.FirstInt(AnNr,knr,kfound);
  //while kfound do
  for m:=0 to (ms.Size div 4)-1 do
    begin
      ms.Position:=m*4;
      ms.Read(knr,4);
      z:=z+1;
      if (z and 7)=7 then Info.Up;
      LoadAnalyseart(knr,AnSatz);
      n2:=TreeView.Items.AddChildObject(n1,Stri(AnSatz.Nummer)+' '+
                       Strip(AnSatz.Oberbegriff),Ptr(-5));  // -5=Analyseart
      for j:=0 to Stl.Count-1 do
        begin
          st:=Stl[j];
          if Vali(Lefts(st,8))=AnSatz.Nummer
           then
            begin
              LoadProbe(Vali(Copy(st,17,6)),Data);
              GetKunde(Data.KundenNummer0,KuSatz);
              sh:=cxPI+GetPiKey(Data.PiDat,Data.PiLfd)+'  : '+Strip(KuSatz.KKuerzel);
              if Data.KundenNummer1>0
                then
                  begin
                    GetKunde(Data.KundenNummer1,KuSatz);
                    sh:=sh+'+'+Strip(KuSatz.KKuerzel);
                  end;
              if Data.KundenNummer2>0
                then
                  begin
                    GetKunde(Data.KundenNummer2,KuSatz);
                    sh:=sh+'+'+Strip(KuSatz.KKuerzel);
                  end;
              TreeView.Items.AddChildObject(n2,sh,Ptr(Vali(Copy(st,17,6)))); // PI darstellen
            end;
        end;
      if n2.Count=0 then n2.Delete;
      //AnalyseVz.NextInt(AnNr,knr,kfound);
    end;
  KundenNrVz.SetQuickFlag(false);
  n1.Expand(false);
  ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Expand(false);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.Item[0];
  TreeView.Items.EndUpdate;
  Stl.Free;
  Delay(0);
end;

procedure TProbeAuswahl.OnGanzePI_Geloescht(var aMsg: TMessage);
begin
  DelPiPrim(aMsg.wParam);
end;

procedure TProbeAuswahl.PANummerAendern1Click(Sender: TObject);
var i,j,k,sn,snr,nr,sf,KuNr,control : integer;
    b : boolean;
    mj : TMonatJahr;
    st : string;
    PrSatz : PruefType;
    FaSatz : FaktuType;
begin
  if Lefts(MerkNode.Text,cxPBl)<>cxPB then exit;
  if Lefts(MerkNode.Parent.Text,cxPIl)<>cxPI then exit;

  j:=Integer(MerkNode.Data);  // lfd Nr von PB in Data
  if not(j in [1..MaxPruefAuftrag]) then exit;
  calls.SuchPiEintrag(MerkNode.Parent.Text,snr,mj);
  if snr=0 then exit;
  if mj=0
    then LoadProbe(snr,Data)
    else LoadArProbe(snr,Data);

  {PiSt:=Copy(MerkNode.Parent.Text,cxPIl+1,10);
  Data.PiDat:=DatumVali(Pist[5]+Pist[6]+'.'+Pist[3]+Pist[4]+'.'+Pist[1]+Pist[2]);
  Data.PiLfd:=ValNr(Copy(Pist,7,4));
  PiSt:=GetPiKey(Data.PiDat,Data.PiLfd);
  snr:=ProbPiVz.ReadStr(PiSt);
  if snr=0 then exit;
  LoadProbe(snr,Data); }

  st:=GetPruefKey(Data.PiDat,Data.PiLfd,j);
  if mj=0
    then
      begin
        sn:=PruefVz.ReadStr(st);
        if sn=0 then exit; // Fehler vermeiden
        fSeek(fPruef,sn);
        fRead(fPruef,PrSatz);
      end
    else
      begin
        sn:=ArPruefVz.ReadStr(st);
        if sn=0 then exit; // Fehler vermeiden
        fSeek(fArPruef,sn);
        fRead(fArPruef,PrSatz);
      end;

  if Sender=PANummerDeaktivieren1
    then PrSatz.PaNr:=-1;
  if Sender=PANummerAendern1
    then
      begin

        KuNr:=0; b:=false;
        for i:=1 to MaxPruefAuftrag do
          if Data.PruefAuftrag[i].Art>0
            then
              begin
                k:=GetKuNrFuerAuftrag(i,Data);
                if KuNr=0 then KuNr:=k;     // 1. Kundeneintrag suchen
                if KuNr<>k then b:=true;    // anderer Kunde im Eintrag? ->fehlerhaft
              end;
        if KuNr=0 then exit;  // nur Blödsinn
        if b
          then
            begin
              WinClr(gx('2607:Fehler bei mehrfachen Kunden'));
              WinSet(gx('2608:Das Setzen einer PA-Nummer funktioniert bei gesplitteten Aufträgen'));
              WinSet(gx('2609:nur innerhalb eines Kunden. Nehmen Sie eine PA-Änderung direkt in'));
              WinSet(gx('2610:den Probendaten vor. Dort lassen sich einzelne Zeilen ändern.'));
              WinShowIcon(0,2,control);
              exit;
            end;


        PrSatz.PaNr:=Vali(InputBox(gx('2611:PA-Nummer ändern'),gx('2612:neue Prüfauftrag-Nr. eingeben :'),Stri(PrSatz.PaNr)));
        if PrSatz.PaNr<0 then PrSatz.PaNr:=-1;  // nur diesen negativen Wert erlauben
        nr:=PrSatz.PaNr;
        if nr<=0
          then sf:=0
          else sf:=FaktuVz.ReadInt(nr);
        if sf>0
          then
            begin
              fSeek(fFaktu,sf);
              fRead(fFaktu,FaSatz);
              if FaSatz.KuNr<>KuNr
                then
                  begin
                    ZurInfo(sx2(gx('2613:Die PA-Nr. %1 ist dem Kunden mit der Nr. %2 zugeordnet.'),Stri(nr),Stri(FaSatz.KuNr)));
                    exit;
                  end;
              if FaSatz.PiDat<>Data.PIDat
                then
                  begin
                    ZurInfo(sx3(gx('2614:Achtung! Das Datum zur PA-Nr. %1 ist %2, nicht %3 !'),
                            Stri(nr),DatumStri(FaSatz.PiDat),DatumStri(Data.PiDat)));
                  end;
            end
          else
            if nr>0 then FaktuAnlegen(nr,KuNr,Data.PiDat);
      end;
  if mj=0
    then
      begin
        fSeek(fPruef,sn);
        fWrite(fPruef,PrSatz);
      end
    else
      begin
        fSeek(fArPruef,sn);
        fWrite(fArPruef,PrSatz);
      end;
  if mj=0
    then
      begin
        LoadProbe(snr,Data);
        if PrSatz.PaNr=-1
          then Data.PruefAuftrag[j].PruefErgebnis:=4    // als Kennung: deaktiviert
          else Data.PruefAuftrag[j].PruefErgebnis:=PrSatz.GesamtErgebnis;
        SaveProbe(snr,Data);
      end
    else
      begin
        LoadArProbe(snr,Data);
        if PrSatz.PaNr=-1
          then Data.PruefAuftrag[j].PruefErgebnis:=4    // als Kennung: deaktiviert
          else Data.PruefAuftrag[j].PruefErgebnis:=PrSatz.GesamtErgebnis;
        SaveArProbe(snr,Data);
      end
end;

procedure TProbeAuswahl.PANummerKundenzuordnungndern1Click(Sender: TObject);
var sn,KuNr,PaNr, i, mAltePaNr : integer;
    KuDat: TTag;
    FaSatz : FaktuType;
    mWorkInProgressData: TWorkInProgressData;
    mProbeData: TProbeData;
begin
  PaNr:=ValNr(InputBox(gx('2712:Prüfauftrag-Nr / Kunde zuordnen'),sx1(gx('2713:Welche %1-Nummer ändern?'),cxPA),''));
  if PaNr<=0 then exit;
  sn:=FaktuVz.ReadInt(PaNr);
  if sn=0
    then        // neuen Faktusatz anlegen
      begin
        ZurInfo(sx1(gx('2714:%1 gibt es nicht.'),cxPA+Stri(PaNr)));
        exit;
      end;
  fSeek(fFaktu,sn);
  fRead(fFaktu,FaSatz);

  mWorkInProgressData:= TWorkInProgressData.Create(nil);
  mProbeData:= TProbeData.Create(nil);
  try
    mAltePaNr := FaSatz.PaNr;
    FaSatz.PaNr:=PaNr;
    KuNr:=FaSatz.KuNr;
    KuNr:=ValNr(InputBox(gx('2715:Prüfauftrag-Nr / Kunde zuordnen'),gx('2716:Welche Kundennummer eintragen?'),Stri(KuNr)));
    FaSatz.KuNr:=KuNr;
    fSeek(fFaktu,sn);
    KuDat:=FaSatz.PiDat;
    KuDat:=DatumVali(InputBox('Prüfauftrag-Nr / Datum ändern','Welches Datum eintragen?',DatumStri(KuDat)));

    // Datensätze mit alter PA-Nr laden.
    mWorkInProgressData.LadeWIP_PA(mAltePaNr);
    mWorkInProgressData.qrWIP.First();
    while not mWorkInProgressData.qrWIP.Eof do
    begin
      mWorkInProgressData.D_WorkInProgess(mWorkInProgressData.qrWIP.FieldByName('ID').AsInteger);
      mProbeData.ResetProbeExPruefauftragGedrucktAm(mWorkInProgressData.qrWIP.FieldByName('PI').AsString);
      mWorkInProgressData.qrWIP.Next;
    end;

    FaSatz.PiDat:=KuDat;
    fWrite(fFaktu,FaSatz);
  finally
    mProbeData.Free;
    mWorkInProgressData.Free;
  end;
end;

procedure TProbeAuswahl.PbSortButtonClick(Sender: TObject);
begin
  Anzeigeart:=3;
  AnzeigeRefresh(Sender);
end;

procedure TProbeAuswahl.PbSortClick(Sender: TObject);
var j,k,m,snr,KuNr,mx : integer;
    found : boolean;
    mj,VonMj,BisMj : TMonatJahr;
    d,VonDat : TTag;
    KuSatz : KundenType;
    n1 : TTreeNode;
    st,sh,sk : astring;
    Info : TInfoTextanzeige;
    Stl : TStringlist;
begin
  AnzeigeArt:=3;
  TreeView.Items.BeginUpdate;
  d:=DatumVali(KurzDatumStr(Date));
  VonDat:=d-1*31;
  BisMj:=GetMjausDat(d);  // aktueller Monat
  VonMj:=BisMj-6;         // max. 6 Monate zurück, kann nur noch Einzelfälle geben
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(ProbPbVz.Anzahl div 32,sx1(gx('2477:Es sind %1 Einträge vorhanden'),Stri(ProbPbVz.Anzahl)));
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,sx1(gx('2478:Proben nach %1-Nummer aufgelistet'),cxPB),Ptr(0));

  //ms:=TMemorystream.Create;           // nicht per ms, da st 2x gebraucht wird
  //ProbPbVz.GetSatznrListe(ms);
  //for m:=ms.Size div 4 downto 1 do
  m:=0;
  Stl:=TStringlist.Create;
  for mj:=VonMj to BisMj do
    if ArchivExists(mj)
      then
        begin
          OpenArchiv(mj);
          Info.Up;
          ArProbPbVz.FirstStr(st,snr,found);
          while found do
            begin
              if DatumGeti(Vali(Copy(st,5,2)),Vali(Copy(st,3,2)),Vali(Copy(st,1,2))+2000)>=VonDat
                then
                  begin
                    Stl.Add(st+Rights(Stri(mj),3)+Stri(snr));  // 10+3+6
                  end;
              ArProbPbVz.NextStr(st,snr,found);
            end;
        end;
  Info.Up;
  ProbPbVz.FirstStr(st,snr,found);
  while found do
    begin
      if DatumGeti(Vali(Copy(st,5,2)),Vali(Copy(st,3,2)),Vali(Copy(st,1,2))+2000)>=VonDat
        then
          begin
            Stl.Add(st+'000'+Stri(snr));  // 10+3+6
          end;
      ProbPbVz.NextStr(st,snr,found);
    end;
  Info.Up;
  Stl.Sort;
  Info.Up;
  mx:=Stl.Count;
  Info.SetMax(mx div 32,sx1(gx('2477:Es sind %1 Einträge vorhanden'),Stri(mx)));

  KundenNrVz.SetQuickFlag(true);
  for k:=0 to mx-1 do      // rückwärts anzeigen ab 18.04.05
    begin
      st:=Stl[k];
      sk:=Copy(st,1,10);
      mj:=Vali(Copy(st,11,3));
      snr:=Vali(Copy(st,14,10));
      m:=m+1;
      if (m and $1f)=$1f then Info.Up;
      if mj=0
        then LoadSatz(snr,Data)
        else
          begin
            OpenArchiv(mj);
            LoadArProbe(snr,Data)
          end;
      if true //Data.PiDat>=VonDat
          then
            begin
              GetKunde(Data.KundenNummer0,KuSatz);
              for j:=1 to MaxPruefAuftrag do
               with Data.PruefAuftrag[j] do
               if Art>0
                then
                 if sk=GetPiKey(PBDat,PBLfd)  // nur den hier gemeinten PB anzeigen!
                  then
                    begin
                      KuNr:=GetKuNrFuerAuftrag(j,Data);
                      if KuNr<>KuSatz.Nummer
                        then GetKunde(KuNr,KuSatz);
                      sh:=cxPB+Copy(st,1,10)+'  : '+Strip(KuSatz.KKuerzel)+' : ';
                      case PruefErgebnis of
                       0 : sh:=sh+gx('2480:offen');
                       1 : sh:=sh+gx('2481:ok');
                       2 : sh:=sh+gx('2482:k.B.');
                       3 : sh:=sh+gx('2483:Beanstandung');
                       4 : sh:=sh+gx('2484:deaktiviert');
                       else sh:=sh+'?';
                      end;
                      TreeView.Items.AddChildObjectFirst(n1,sh,Ptr(0)); // ohne Link anzeigen
                    end;
            end;
      end;
  KundenNrVz.SetQuickFlag(false);
  n1.Expand(false);
  //ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Expand(false);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.Item[0];
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TProbeAuswahl.PBsperScannerabschliessen1Click(Sender: TObject);
var k : integer;
    st : string;
    Drucker : TDru;
    MerkPbStl : TStringlist;
    Info : TInfoTextanzeige;

begin
  if CheckZugriffT(72)=false then exit;
  Fix.Load; // 21.06.2010 hierher verschieben, nicht später, Willers
  ErneutAnzeigen:=false;
  MerkPbStl:=TStringlist.Create;
  // 26.06.2011 vorweg abfragen, danach auswerten, Zeit für Abschlüsse ist sonst zu lang
  repeat
    AutoScan:=false;
    // hier eine LED auf grün schalten, z.B. über COM1
    Panel1.Color:=clLime;
    st:=Strip(InputBoxE(gx('2671:Proben per Scanner abschließen'),
                        sx1(gx('2672:Bitte die %1-Nummer abscannen:'),cxPB),''));
    Panel1.Color:=clBtnFace;
    // jetzt die LED auf rot schalten, z.B. über COM1
    if Length(st)>0
     then
     begin
      if Length(st)=13
        then Delete(st,1,1);
      if Length(st)=11
        then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
      if Length(st)=12
       then
        begin
          if Lefts(st,1)='2'  // Kennzeichen für PB, wird auf dem Prüfbericht-Original verwendet
            then              // besser ist 8 = PK, weil hier direkt im Archiv nachgesehen werden kann
              begin
                MerkPbStl.Add(Copy(st,2,10));  // nur die PB-Nummer merken
              end
            else
          if Lefts(st,1)='1'  // Kennzeichen für PI
            then ZurInfo(sx1(gx('2680:Sie haben den %1-Barcode gescannt !'),cxPI))
            else
          if Lefts(st,1)='3'  // Kennzeichen für PV
            then ZurInfo(sx1(gx('2681:Sie haben den %1-Barcode gescannt !'),cxPV))
            else
          if (Lefts(st,1)='8')  or // PI-Aufruf für PB-Eingabe, wird auf dem Begleitschein verwendet (alt: manuell auf PB)
             (Lefts(st,1)='7')  //MD 28.09.2012 eingefügt wg doppelter Barcode- Information
            then
              StartPbeingabe(st)
            else ZurInfo(gx('2682:falsches Label gescannt !'));
        end
      else ZurInfo(gx('2683:falsches Label gescannt !'));
     end;
  until Length(st)=0;

  // 28.06.2011 jetzt auswerten, abschließen, wegen benötigter Zeit

  if MerkPbStl.Count>0
    then
      begin
        Drucker:=TDru.Create();
        Drucker.Reset(0);
        Drucker.Titel:=gx('2670:Proben-Abschlüsse');
        with Drucker do
          begin
            Application.CreateForm(TInfoTextanzeige,Info);
            Info.SetMax(MerkPbStl.Count,gx('5466:Die Prüfberichte werden jetzt abgeschlossen...'));
            for k:=0 to MerkPbStl.Count-1 do
              begin
                AutoScan:=false;
                if (PrintNr=0) or (PrintNr>65)
                    then
                      begin
                        if PrintNr>0 then PrintNewpage;
                        StartPage(2,0,0);
                        PrintStand(sx1(gx('2673:Protokoll der %1-Abschlüsse per Scanner'),cxPB));
                        SetSchrift(34,0,0,'');
                        PrintXY(1,PrintNr,cxPI+gx('2674:-Nummer'));
                        PrintXY(14,PrintNr,gx('2675:Kunde'));
                        PrintXY(34,PrintNr,gx('2676:Produkt, Charge'));
                        PrintXY(60,PrintNr,cxPB+gx('2677:-Nummer'));
                        PrintXY(71,PrintNr,gx('2678:l.A.'));
                        PrintXY(75,PrintNr,cxPA+gx('2679:-Nr'));
                        RahmenXY(1,PrintNr,80,PrintNr,1,0,0);
                        PrintNewline;
                      end;
                Info.Up;
                st:=MerkPbStl[k];
                PbAbschliessen(cxPB+st,
                               Drucker,
                               Handle // MsgWin
                               );
              end;
            Info.Free;
            if PrintNr>0 then PrintNewpage;
            Preview;
          end;
        Drucker.Free;
      end;
  ActiveControl:=TreeView;
end;

procedure TProbeAuswahl.PBwiederOeffnen1Click(Sender: TObject);
var j,snr,sn,control,l,i : integer;                                             //MD 03.11.2011
    b : boolean;
    mj : TMonatJahr;
    n1 : TTreeNode;
    KuSatz : KundenType;
    PrSatz : PruefType;
    TempLeg : TLegitimationFrage;
    st, sh, s1 : astring; //MD 03.11.2011
    mReturn : TReturn;
  mMerkProbenSatz: ProbenType;

    procedure OeffneOffen;
    begin
      if NetLock(fProben,snr,NetJobNr)=false
      then exit;

      LoadProbe(snr,Data);

      if Data.Abgeschlossen=1
      then begin
        Data.Abgeschlossen:=0;
        Data.Gesamtergebnis:=0;
        Data.KopieNr:=Data.KopieNr+1;
      end; //if

      if Data.PruefAuftrag[j].Art>0
      then begin
        if Data.PruefAuftrag[j].Status=2
        then begin
          Data.PruefAuftrag[j].Status:=1;  // fertig, entschieden, druckbar
          Data.PruefAuftrag[j].FibuAusgegeben_:=0;
          TProbeManager.StaticDoProbenAnalyseAbschluss(TProbe.Static_GetPI(Data),
                                                       j, // ulfd
                                                       TPruefStatus.psFertig,
                                                       TConvertDatum.Static_GetLadisMinDateTime);
        end; //if
        sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,j));

        fSeek(fPruef,sn);
        fRead(fPruef,PrSatz);
        if PrSatz.Status=2  // wirklich abgeschlossen ?
        then begin
          PrSatz.Status:=1;  // von abgeschlossen auf fertig senken
          PrSatz.PbKorrNr:=PrSatz.PbKorrNr+1; // soll raus am 9.10.03
          //Prsatz.AbschlussDat:=0;  vielleicht besser ?
          //PrSatz.GesamtErgebnis:=0;
          fSeek(fPruef,sn);
          fWrite(fPruef,PrSatz);
        end; // if
      end; //if
      SaveProbe(snr,Data);
      NetUnlock(fProben,snr,NetJobNr);
    end;

    procedure OeffneArchiv;
    var i,sn : integer;
        PrArr : PruefArraySatznrType;
    begin
      if NetLock(fArProben,snr,NetJobNr)=false
      then exit;

      LoadArProbe(snr,Data);
      if Data.Abgeschlossen=1
      then
      begin
        Data.Abgeschlossen:=0;
        Data.Gesamtergebnis:=0;
        Data.KopieNr:=Data.KopieNr+1;
      end;

      if Data.PruefAuftrag[j].Art>0
       then
        begin
          if Data.PruefAuftrag[j].Status=2
            then
              begin
                Data.PruefAuftrag[j].Status:=1;  // fertig, entschieden, druckbar
                Data.PruefAuftrag[j].FibuAusgegeben_:=0;
              end;
          sn:=ArPruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,j));

          fSeek(fArPruef,sn);
          fRead(fArPruef,PrSatz);
          if PrSatz.Status=2  // wirklich abgeschlossen ?
            then
              begin
                PrSatz.Status:=1;  // von abgeschlossen auf fertig senken
                PrSatz.PbKorrNr:=PrSatz.PbKorrNr+1; // soll raus am 9.10.03
                //Prsatz.AbschlussDat:=0;  vielleicht besser ?
                //PrSatz.GesamtErgebnis:=0;
                fSeek(fArPruef,sn);
                fWrite(fArPruef,PrSatz);
              end;
        end;
      SaveArProbe(snr,Data);
      Clear(PrArr,Sizeof(PrArr));
      for i:=1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].Art>0
          then PrArr[i]:=ArPruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
      NetUnlock(fArProben,snr,NetJobNr);
      AddOffen(Data,PrArr);
      DelArchiv(snr,Data,PrArr);
      n1.Collapse(true);
    end;
begin
  mMerkProbenSatz := Data;
//MD 03.11.2011 Beginn
  if Sender=PbWiederOeffnenMitFrage
  then begin
    st := '';
    repeat
      st:=InputBox(sx1('%1 wieder öffnen',cxPB),
                   sx1('Geben Sie nur die %1-Nummer ein:',cxPB),st);

      if (Length(Trim(st)) = 0)then
        exit;

      if((Length(st) <> 10)or (not StrIsDigit(st))) then
        LadisMessage('Ihre Eingabe muss aus 10 Ziffern bestehen!')
      else
        break;
    until false;

    s1:= st;
    snr:=ProbPbVz.ReadStr(Copy(st,1,10));
    if snr>0
    then begin
      LoadProbe(snr,Data);
      st:=cxPI+GetPiKey(Data.PiDat,Data.PiLfd);
    end
    else begin
      sh:='';
      mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
      for i:=0 to 11
      do begin
        if ArchivExists(mj-i)
        then begin
          OpenArchiv(mj-i);
          sn:=ArProbPbVz.ReadStr(st);
          if sn>0
          then begin
            LoadArProbe(sn,Data);
            sh:=cxPI+GetPiKey(Data.PiDat,Data.PiLfd);
            break;
          end;//if
        end;//if
      end; //for

      if Length(sh)>0
      then st:=sh
      else st:='';  // nicht gefunden
    end;//if

    J:= 0;
    for I := 1 to MaxPruefAuftrag
    do begin
      if (Data.PruefAuftrag[I].Art > 0)
      and (GetPiKey(Data.PruefAuftrag[I].PBDat, Data.PruefAuftrag[I].PBLfd) = s1)
      then begin
        j:=i;
        break;
      end; //if
    end; //for

    if J=0
    then begin
      LadisMessage('Probe nicht gefunden!');
      exit;
    end; //if
  end
  else begin
    if Lefts(MerkNode.Text,cxPBl)<>cxPB then exit;
    if Lefts(MerkNode.Parent.Text,cxPIl)<>cxPI then exit;
    j:=Integer(MerkNode.Data);  // lfd Nr von PB in Data
    if not(j in [1..MaxPruefAuftrag]) then exit;
    st:= strip(Merknode.Parent.Text);                                       //MD 03.11.2011 st muss für nachfolgende Aktion gesetzt werden
  end; //if

  calls.SuchPiEintrag(st,snr,mj);
  if snr=0
  then exit;

  if mj=0
  then LoadProbe(snr,Data)
  else LoadArProbe(snr,Data);
//MD 03.11.2011 Ende

  {n2:=MerkNode.Parent;
  n1:=n2.Parent;  // muss den Monat enthalten
  snr:=Integer(n2.Data);
  if n2.Level>2
  if mj>0
    then    // im Archiv
      begin
        mj:=GetMonatJahr(n1.Text);
        if (GetJahr(mj)<2010) or (GetJahr(mj)>2050)
          then exit;
        OpenArchiv(mj);
        LoadArProbe(snr,Data);
      end
    else    // im offenen Bereich
      begin
        mj:=0;
        LoadProbe(snr,Data);
      end; }

  GetKunde(Data.KundenNummer0,KuSatz);
//MD 03.11.2011 Beginn
  if Sender=PBWiederOeffnenMitFrage
    then
      begin
        l:=Length(st);
        n1:=Treeview.Items[0];
        while (n1<>nil) and (Integer(n1.Data)<>-4) do
          n1:=n1.GetNext;
        while (n1<>nil) and (Integer(n1.Data)=-4) and (ValNr(n1.Text)<>KuSatz.Nummer) do
          n1:=n1.getNextSibling;
        if (n1<>nil) and (Integer(n1.Data)=-4) and (ValNr(n1.Text)=KuSatz.Nummer)
          then
            begin
              n1.Expand(false);
              if mj>0
                then  // weiterhangeln
                  begin
                    n1:=n1.getFirstChild;
                    while (n1<>nil) and (Copy(n1.Text,1,1)<>'<') do
                      n1:=n1.getNextSibling;
                    if (n1<>nil) and (Copy(n1.Text,1,1)='<')  // abgeschlossene Proben
                      then
                        begin
                          n1.Expand(false);
                          n1:=n1.getFirstChild;  // steht auf einer Monatszahl
                          while (n1<>nil) and (GetMonatJahr(Copy(n1.Text,2,7))<>mj) do
                            n1:=n1.getNextSibling;  // in dieser Ebene
                          if (n1<>nil)
                            then n1.Expand(false); // jetzt aufmachen und fertig, hier muss er sein
                        end;
                  end;
              if (n1<>nil) then   //XF 13.10.2016
                n1:=n1.getFirstChild;
              while (n1<>nil) and (Copy(n1.Text,1,l)<>st) do
                begin
                  n1:=n1.GetNext;
                  if Integer(n1.Data)=-4 then n1:=nil; // mit diesem Kunden fertig, nichts gefunden
                end;
              if n1<>nil
                then
                  begin
                    n1.Selected:=true;
                    n1.MakeVisible;
                  end;
            end;
      end;
//MD 03.11.2011 Ende


  {PiSt:=Copy(MerkNode.Parent.Text,3,10);
  Data.PiDat:=DatumVali(Pist[5]+Pist[6]+'.'+Pist[3]+Pist[4]+'.'+Pist[1]+Pist[2]);
  Data.PiLfd:=ValNr(Copy(Pist,7,4));
  PiSt:=GetPiKey(Data.PiDat,Data.PiLfd);
  snr:=ProbPiVz.ReadStr(PiSt);
  if snr=0 then exit;
  //if CheckZugriffT(75)=false then exit; wird erst unten unter anderer Leg geprüft
  LoadProbe(snr,Data);
  GetKunde(Data.KundenNummer0,KuSatz); }


  WinClr(gx('2626:PB wieder öffnen'));
  WinSet(gx('2627:An dieser Stelle können Sie einen abgeschlossenen Prüfauftrag wieder öffnen.'));
  WinSet(gx('2628:Dazu benötigen Sie ein spezielles Kennwort.'));
  WinSet(gx('2629:Nach dem Öffnen ist der Prüfbericht "ungedruckt" und die Probe ist "nicht abgeschlossen".'));
  WinSet(gx('2630:Möchten Sie den Prüfbericht ')+cxPB+GetPiKey(Data.PruefAuftrag[j].PBDat,Data.PruefAuftrag[j].PBLfd));
  WinSet(gx('2631:zur Probe ')+cxPI+GetPiKey(Data.PIDat,Data.PILfd)+gx('2632: von ')+Strip(KuSatz.KKuerzel));
  WinSet(gx('2633:wirklich wieder öffnen ?'));
  WinShowIcon(3,3,control);
  if control<>0 then exit;

  Application.CreateForm(TLegitimationFrage,TempLeg);
  TempLeg.Init(Zugriff.Nummer);
  TempLeg.ShowModal;
  b:=Isset(75,TempLeg.LegSatz.Erlaubt);
  TempLeg.Free;

  if b=false
  then begin
    ZurInfo(gx('2634:Fehlende Berechtigung!'));
    exit;
  end; //if

  if mj>0
  then begin
    { TODO -cDoppelte Proben : MovePiArchivToLfd }
    // hier alle PB-Analysen und PI-Rumpf aus dem Archiv holen und im laufenden Teil speichern und im Archiv löschen
    // und das Kennzeichen "abgeschlossen" wieder wegnehmen
    // einmal komplett ummodeln und neues snr+ArchivMJ merken
     // Ergebnis von MovePiArchivToLfd wird von TReturnCheck.StaticCheck ausgewertet.
     // Bei einem Fehler gibt es eine Fehlermeldung und false zurückgegeben.
    if not(TReturnCheck.StaticCheck(MovePiArchivToLfd( Data.PiDat,
                                                       Data.PiLfd,
                                                       snr,
                                                       mj)))
    then begin
      Data := mMerkProbenSatz;
      exit;
    end;//if

    LoadProbe(snr,Data); // aus dem neuen Datenspeicher holen
    //trace('PI'+GetPiKey(Data.PiDat,Data.PiLfd)+' wurde wieder geöffnet, Analyse hinzugefügt.');
  end;//if

  if mj=0
  then OeffneOffen
  else OeffneArchiv;

  FormActivate(nil);
  ZurInfo(gx('2635:OK: Prüfbericht ist wieder offen'));
end;

procedure TProbeAuswahl.PB_Abschluss(aPI_Liste : TStrings; aStapelAbschlussPB: TStapelAbschlussPB);
var st, stProbe : string;
    Drucker : TDru;
    mWerteZeile,MerkPbStl : TStringlist;
    Info : TInfoTextanzeige;
    j, k,mj, i,PruefSnr, ProbeSnr ,PiDat,PiLfd,Ulfd : integer;
    PiSatz : ProbenType;
    PruefSatz : PruefType;
    mExtraPara : TExtraPara;
    mAusArchiv : Boolean;
begin
  Drucker := nil;
  mj := 0;
  FProbenBegleitscheinScanModus := true;
  MerkPbStl:=TStringlist.Create;
  try
    try
      AutoScan:=false;
      // 26.06.2011 vorweg abfragen, danach auswerten, Zeit für Abschlüsse ist sonst zu lang
      for I := 0 to aPI_Liste.Count-1 do
      begin
        mAusArchiv := false;
        // hier eine LED auf grün schalten, z.B. über COM1
        Panel1.Color:=clLime;
        st:= aPI_Liste[i];
        // jetzt die LED auf rot schalten, z.B. über COM1
        if Length(st)>0
         then
         begin
          if Length(st)=13
            then Delete(st,1,1);
          if Length(st)=11
            then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
          if Length(st)=12 then
          begin
            if not(st[1] in ['7','8']) then
            begin
              aStapelAbschlussPB.addMessage(st + ' ist kein Probenbegleitschein!',TInfoTyp.Fehler);
              continue;
            end;

            PiDat:=ScanDatumToDatum(Vali(Copy(st,2,4)));
            PiLfd:=Vali(Copy(st,6,4));
            ULfd :=Vali(Copy(st,10,2));
            st := GetPiKey(PiDat,PiLfd);
            stProbe := st;
            ProbeSnr := ProbPiVz.ReadStr(st);
            // Probe in laufenden Daten nicht gefunden, daher jetzt im Archiv suchen.
            if ProbeSnr = 0 then
            begin
              mj := GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
              for j :=0 to 11 do // max 1 Jahr rückwärts durchsuchen
              begin
                if ArchivExists(mj-j) then
                begin
                  OpenArchiv(mj-j);
                  ProbeSnr := ArProbPiVz.ReadStr(stProbe);
                  if ProbeSnr > 0 then
                  begin
                    LoadArProbe(ProbeSnr,Data);
                    PruefSnr := ArPruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,ULfd));
                    mAusArchiv := true;
                    break;
                  end;
                end;
              end;//for
            end  //if
            else
              PruefSnr := PruefVZ.ReadStr(GetPruefKey(PiDat,PiLfd,ULfd));

            if ProbeSnr = 0 then
            begin
              aStapelAbschlussPB.addMessage(Format('PI: "%s" -- Konnte Schlüssel für Probensatz nicht finden!',[st]),TInfoTyp.Fehler);
              continue;
            end;

            if PruefSnr = 0 then
            begin
              aStapelAbschlussPB.addMessage(Format('PI: "%s" -- Konnte Schlüssel für Prüfsatz nicht finden!',[st]),TInfoTyp.Fehler);
              continue;
            end;

            if mAusArchiv then
              ReadDatenSatz(fArPruef,PruefSnr,PruefSatz)
            else
              ReadDatenSatz(fPruef,PruefSnr,PruefSatz);

            st := GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd);
            // Freigabe erfolgt weiter unten im finally-Block über Objekt-Free von MerkPbStl.
            mWerteZeile:=TStringlist.Create;
            mWerteZeile.Add('PRUEF_PI='+st);
            mWerteZeile.Add('PROBE_PI='+stProbe);
            mWerteZeile.Add('SNR='+IntToStr(ProbeSnr));
            mWerteZeile.Add('AUS_ARCHIV='+IntToStr(Integer(mAusArchiv)));
            MerkPbStl.AddObject('',mWerteZeile);
          end
          else
            aStapelAbschlussPB.addMessage('Falsches Label gescannt !',TInfoTyp.Fehler);
        end;//if
      end;//for

      // 28.06.2011 jetzt auswerten, abschließen, wegen benötigter Zeit

      if MerkPbStl.Count>0
        then
          begin
            Application.CreateForm(TInfoTextanzeige,Info);
            try
              Info.SetMax(MerkPbStl.Count,gx('5466:Die Prüfberichte werden jetzt abgeschlossen...'));
              for k:=0 to MerkPbStl.Count-1 do
              begin
                AutoScan:=false;
                st:=MerkPbStl[k];
                mWerteZeile := TStringlist(MerkPbStl.Objects[k]);
                PbAbschliessen(cxPB+mWerteZeile.Values['PRUEF_PI'],
                               Drucker,
                               Handle, // MsgWin
                               TExtraPara.createExtraPara2(mWerteZeile,aStapelAbschlussPB.Handle));
              end;//for
            finally
              Info.Free;
            end;

            if Assigned(Drucker) then
              Drucker.Free;
          end;
    except
      on E : ELadisException do
      begin
        aStapelAbschlussPB.addMessage(e.Message,TInfoTyp.Fehler);
      end;
      on E : Exception do
        aStapelAbschlussPB.addMessage(e.Message + #13#10 + e.StackTrace ,TInfoTyp.Fehler);
    end;
  finally
    FProbenBegleitscheinScanModus := false;
    if Assigned(MerkPbStl) then
    begin
      for I := 0 to MerkPbStl.Count-1 do
        MerkPbStl.Objects[i].Free;
      MerkPbStl.Free;
    end;
  end;

  ActiveControl:=TreeView;
end;

procedure TProbeAuswahl.PIanderemKundenzuordnen1Click(Sender: TObject);
var
  i,j,k,mSatzNr,sn,control, mUlfd : integer;
  mj : TMonatJahr;
  //PiSt : string;
  KuSatz : KundenType;
  mPruefSatz : PruefType;
  Stl : TStringlist;
  mAenderListPI : TStringlist;
  VonPI, BisPI,
  mTextAktuellePI : String;
  mAlteKundenNr, ErsteKundeNr,mNeueKundenNr, aktuellePI, cVonPI, cBisPI : Cardinal;
  code : integer;
  ProbenData : ProbenType;
  // MS 07.11.2017
  // Flag wird gebraucht, wenn mehrere PI-Sätze mit einem
  // neuen Kunden versehen.
  // Es wird nur beim ersten gefragt
  Fragen : Boolean;
  Info : TInfoTextanzeige;
  mProbeData: TProbeData;
  mWorkInProgressData: TWorkInProgressData;
  mEffectedPruef_List: TStringlist;
  mEffectedPI_List: TStringlist;
  mPaNr: integer;
  mFaSatz : FaktuType;
  mFaktuDatenGeladen: Boolean;
  mProbe: TProbe;
  mProbenListe: TProbenListe;
  mMessageReveiver: TMessageReceiver;
  // <PA, SatzNr
  mLafaktuSatzListe: TDictionary<integer,integer>;
begin
  mProbeData := TProbeData.Create(nil);
  mMessageReveiver:= TMessageReceiver.CreateMessageReceiver(DoKundeAendernMessageReceiverPrc);
  mFaktuDatenGeladen := false;
  mEffectedPruef_List:= TStringlist.Create;
  mEffectedPI_List:= TStringlist.Create;
  mAenderListPI := TStringlist.Create();
  mLafaktuSatzListe := TDictionary<integer,integer>.Create;
  mProbenListe := TProbenListe.Create;
  mWorkInProgressData:= TWorkInProgressData.Create(nil);
  Application.CreateForm(TInfoTextanzeige,Info);
  try
    mEffectedPruef_List.Sorted := true;
    mEffectedPruef_List.Duplicates := TDuplicates.dupIgnore;
    mEffectedPI_List.Sorted := true;
    mEffectedPI_List.Duplicates := TDuplicates.dupIgnore;
    try
      //Info.BorderIcons := Info.BorderIcons - [biSystemMenu];
      Fragen := true;
      if Lefts(MerkNode.Text,cxPBl)=cxPB then MerkNode:=MerkNode.Parent;
      if Lefts(MerkNode.Text,cxPIl)<>cxPI then exit;
      GetKunde(Data.KundenNummer0,KuSatz);
    //  BisPI := InputBox(gx('2640:Kundennummer ändern'),gx('2641:Bis PI-Nummer:'),'');
      VonPI := Trim(Copy(MerkNode.Text, Pos(cxPI,MerkNode.Text) + Length(cxPI)));
      VonPI := Trim(Copy(VonPI,1, 10));
      Val(VonPI,cVonPI,code);
      { TODO : Sprachen-Array anpassen? }
      BisPI := Trim(InputBox('Obere Grenze PI-Nummer','Bis PI-Nummer:',VonPI));
      if(BisPI = '')then
        exit;

      // Wenn VonPI <> BisPI ist, soll mehr als nur ein PI-Satz
      // einem anderen Kunden zugeorbnet werden
      if(VonPI <> BisPI)then
      begin
        // Ok, es soll mehr als soll mehr als nur ein PI-Satz
        // einem anderen Kunden zugeorbnet werden
        Val(BisPI,cBisPI,code);
        // Ist die obere Grenze kleiner als die obere?
        if(cBisPI < cVonPI)then
        begin
          // Ja -- Die obere Grenze ist kleiner als die obere. FEHLER!
          raise Exception.Create('Obere Grenze ist kleiner untere Grenze!');
        end;

        Info.ObenText.Caption:= 'Prüfe PI-Daten...';
        // Nur bei ersten PI-Satz der Liste
        if(k = 0)then
        begin
          Info.SetMax(cBisPI - cVonPI,'');
        end;

        // Prüfen, welche der gewünschten PI-Sätze vorhanden sind.
        for aktuellePI := cVonPI to cBisPI do
        begin
          mTextAktuellePI := cxPI + IntToStr(aktuellePI);
          calls.SuchPiEintrag(mTextAktuellePI,mSatzNr,mj);
          LoadProbe(mSatzNr,Data);
          GetKunde(Data.KundenNummer0,KuSatz);

          // Die Kundennummer des ersten Daten-Satzes merken
          if(aktuellePI = cVonPI)then
          begin
            ErsteKundeNr := Data.KundenNummer0;
          end;
                       //1709180408
          // Ist der PI-Satz vorhanden und ist die akuelle Kundennummer gleich der ersten?
          if (mSatzNr > 0)and(ErsteKundeNr = Data.KundenNummer0) then
          begin
             // Ja -- Der PI-Satz ist vorhanden und die akuelle Kundennummer ist gleich der ersten.
             // Nummer des Satzes in Liste speichern
             mAenderListPI.Add(mTextAktuellePI);
          end;
          // Falls Info.Owner nil ist, hat der Anwender den Close-Button im Info-Fenster geklickt.
          if(Info.Owner = nil)then
            exit;
          Info.Up();
        end;//for
      end//if
      else
      begin
        // Es soll nur ein PI-Satz einem anderen Kunden zugeorbnet werden.
        mAenderListPI.Add(MerkNode.Text);
      end;
      Info.Close();
      Application.ProcessMessages;
      Application.CreateForm(TInfoTextanzeige,Info);

      for k := 0 to mAenderListPI.Count-1 do
      begin
//        LoadProbe(mSatzNr,Data);
        mProbe := TProbe.Create;
        if not mProbe.LoadProbe(mAenderListPI[k])
        then begin
          mProbe.Free;
          LadisMessage(Format('Kann PI%s nicht laden!'+#13#10+'Vorgang wird abgebrochen!',[mAenderListPI[k]]));
          exit;
        end;

        if not mProbe.LockRecord(mMessageReveiver.MsgReceiver)
        then begin
          mProbe.Free;
          LadisMessage(Format('Kann PI%s nicht sperren!'+#13#10+'Vorgang wird abgebrochen!',[mProbe.GetPI]));
          exit;
        end;

        mProbenListe.Add(mProbe);
      end;//for

      for k := 0 to mProbenListe.Count-1 do
      begin
        mProbe := mProbenListe[k];
        mAenderListPI[k] := mProbe.GetPI;
        Data := mProbe.LadisProbe;
        mSatzNr := mProbe.SatzNr;

//        calls.SuchPiEintrag(mAenderListPI[k],mSatzNr,mj);
//        if(mSatzNr=0)or(mj>0) then
//        begin
//          // Bei nur einem Datensatz in der Liste, wird kein Bereich geändert,
//          // sonder alles läuft so wie bisher.
//          if mAenderListPI.Count = 1 then
//            exit
//          else
//            continue;
//        end;

        GetKunde(Data.KundenNummer0,KuSatz);
        // Die Kundennummer des ersten Daten-Satzes merken
        if(k = 0)then
        begin
          ErsteKundeNr := Data.KundenNummer0;
          Application.ProcessMessages();
        end;

        if mAenderListPI.Count = 1 then
        begin
          WinClr(gx('2636:PI anderem Kunden zuordnen'));
          WinSet(gx('2637:Bislang ist diese Probe dem Kunden ')+Stri(KuSatz.Nummer)+' '+Strip(KuSatz.KKuerzel)+gx('2638: zugeordnet.'));
          WinSet(gx('2639:Möchten Sie diese Probe einem anderen Kunden zuordnen ?'));
          WinShowIcon(3,3,control);
          if control<>0 then exit;
        end
        else if Fragen then
        begin
          WinClr(gx('2636:PI anderem Kunden zuordnen'));
          { TODO : Sprachen-Array anpassen? }
          WinSet(gx('2637:Bislang sind diese Proben anderen Kunden zugeordnet.'));
          WinSet(gx('2639:Möchten Sie diese Probe einem anderen Kunden zuordnen ?'));
          WinShowIcon(3,3,control);
          if control<>0 then exit;
        end;

        if Fragen then
        begin
          // Auf jeden Fall abschalten
          Fragen := false;
          sn:=Data.KundenNummer0;
          sn:=ValNr(InputBox(gx('2640:Kundennummer ändern'),gx('2641:Die neue Kundennummer lautet :'),Stri(sn)));
          mNeueKundenNr := sn;
        end;

        if(mAenderListPI.Count > 0)then
        begin
          Info.ObenText.Caption:= Format('PI-Satz "%s" wird neu zugeordnet.',[mAenderListPI[k]]);
          // Nur bei ersten PI-Satz der Liste
          if(k = 0)then
          begin
            Info.SetMax(mAenderListPI.Count ,Format('Von Kunde "%d" zu Kunde "%d"',[Data.KundenNummer0,mNeueKundenNr]));
            Info.Show();
          end;
        end;

        sn := mNeueKundenNr;
        if sn=Data.KundenNummer0
        then continue;

        if sn=0
        then exit;

        if not mFaktuDatenGeladen
        then begin
          mFaktuDatenGeladen := true;
          TLadisProgressForm.StaticShowProgressSingleNoList('Änderung wird vorbereitet',
                                                            fFilesize(fFaktu)-1,
                                                            '',
                                                            '', // aCaptionBottom1
                                                            false, // aShowButton
                                                            true, // aAutoClose
                                                            false, // aResizeable
                                                            true, // aFreeOnClose
                                                            '', // aButtonCaption
                                                            nil,// TLadisProgressOnCloseClick
                                                            // TLadisProgressAction
                                                            procedure(aLadisProgressForm: TLadisProgressForm)
                                                            var
                                                              i: integer;
                                                            begin
                                                              for i:=1 to fFilesize(fFaktu)-1
                                                              do begin
                                                                aLadisProgressForm.ProgressBar1.StepBy(1);
                                                                fSeek(fFaktu,i);
                                                                fRead(fFaktu,mFaSatz);

                                                                if (mFaSatz.PaNr <= 0)
                                                                then continue;

                                                                try
                                                                  // PA- und Satz-Nr merken
                                                                  mLafaktuSatzListe.Add(mFaSatz.PaNr,i);
                                                                except
                                                                  on E: Exception
                                                                  do raise Exception.CreateFmt('Der PA %d ist offenbar mehrfach in der Faktu-Datei enthalten!'+#13#10+E.Message,[mFaSatz.PaNr]);
                                                                end;
                                                              end;//for
                                                            end // <<< // TLadisProgressAction
                                                           );
        end;//if

        ProbenVz.DeleteStr(GetProbenKey(Data.KundenNummer0,Data.PIDat,Data.PILfd),mSatzNr);
        for j:=1 to MaxPruefAuftrag do
        begin
          if Data.PruefAuftrag[j].Art>0
          then begin
            if (Data.PruefAuftrag[j].PaNr > 0)
            then begin
              if GetKuNrFuerAuftrag(j,Data) = Data.KundenNummer0
              then mEffectedPruef_List.Add(TProbe.Static_GetPI(Data)+';'+IntToStr(j));
            end;//if
          end;//if
        end;//for

        mEffectedPI_List.Add(TProbe.Static_GetPI(Data));
        mAlteKundenNr := Data.KundenNummer0;
        // Neue Kunden-Nr in Probe setzen
        Data.KundenNummer0:=sn;
        SaveProbe(mSatzNr,Data);
        trace(Format('PI-Satz mit Nummer: "%s" wurde von Kunde: "%d" zu Kunde: "%d" verschoben',[mAenderListPI[k],mAlteKundenNr,sn]));
        ProbenVz.InsertStr(GetProbenKey(Data.KundenNummer0,Data.PIDat,Data.PILfd),mSatzNr);
        Stl:=TStringlist.Create;

        for j:=1 to MaxPruefAuftrag do
        begin
          if Data.PruefAuftrag[j].Art>0
          then begin
            sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,j));
            fSeek(fPruef,sn);
            fRead(fPruef,mPruefSatz);
            if GetKuNrFuerAuftrag(j,Data) = mAlteKundenNr
            then mEffectedPruef_List.Add(TProbe.Static_GetPI(Data)+';'+IntToStr(j));
              if (mPruefSatz.PaNr>0)
              and (Stl.IndexOf(Stri(mPruefSatz.PaNr)) < 0)
              then begin
                Stl.Add(Stri(mPruefSatz.PaNr));
                // Datensatz-Nr in der Faktu-Datei aus dem Dictionary mit der PA-Nr als Key holen.
                if mLafaktuSatzListe.TryGetValue(mPruefSatz.PaNr,mSatzNr)
                then begin
                  // Faktu-Satz laden
                  fSeek(fFaktu,mSatzNr);
                  fRead(fFaktu,mFaSatz);
                  // Kunden-Nr im Faktu-Satz aendern
                  mFaSatz.KuNr:=Data.KundenNummer0;
                  // Position des Faktu-Satzes neu suchen
                  fSeek(fFaktu,mSatzNr);
                  // Geaenderten Faktu-Satz schreiben
                  fWrite(fFaktu,mFaSatz);
                  trace(Format('Faktur-Satz Nummer: "%d" wurde von Kunde: "%d" zu Kunde: "%d" geändert',[mFaSatz.PaNr, mAlteKundenNr,mFaSatz.KuNr]));
                end;//if
            end;//if
          end;//if
        end;//for
        // Falls Info.Owner nil ist, hat der Anwender den Close-Button im Info-Fenster geklickt.
        if(Info.Owner = nil)
        then exit;

        Info.Up();
      end;//for

      Info.Hide();
      AnzeigeRefresh(nil);
      WinClr(gx('2642:Kunde getauscht'));
      WinSet(sx1(gx('2643:Diese Probe wurde auf den Kunden %1 gesetzt.'),Stri(mNeueKundenNr)));
      if Stl.Count>0
        then
          begin
            WinSet(gx('2644:Folgende PA-Nummern sind davon betroffen :'));
            for i:=0 to Stl.Count-1 do
              WinSet(Stl[i]);
            WinSet(gx('2645:Falls diese PA-Nummern auch in anderen Proben stecken,'));
            WinSet(gx('2646:müssen sie manuell geändert werden.'));
          end;
      WinShowIcon(0,1,control);
    except
      on ex : Exception do
        trace(ex.StackTrace);
    end
  finally
    try
      for I := 0 to mProbenListe.Count - 1
      do begin
        if mProbenListe[i].Locked
        then mProbenListe[i].UnLockRecord;
      end;//for

      for I := 0 to mEffectedPI_List.Count - 1
      do begin
        // Alle WIP-Eintraege für die PI loeschen
        mWorkInProgressData.D_WorkInProgess(mEffectedPI_List[i]);
        // Jedes Pruefauftrag-Druckdatum für die PI in Tabelle ProbeEx auf Null setzen
        mProbeData.ResetProbeExPruefauftragGedrucktAm(mEffectedPI_List[i]);
      end;//for

      for I := 0 to mEffectedPruef_List.Count - 1
      do begin
        try
          TProbe.StaticExtractPIundUlfd(mEffectedPruef_List[i], mTextAktuellePI, mUlfd);
        except
          on E:Exception
          do LadisMessage(['Es ist ein Fehler aufgetreten',E.Message]);
        end;
        { TODO -cKunden geschoben : update Faktu-DB-Satz }
        mProbeData.SetProbenAnalyseKundeNr(mTextAktuellePI,
                                           mUlfd,
                                           mNeueKundenNr);
      end;//for
    finally
      mProbenListe.Free;
      mProbeData.Free;
      mWorkInProgressData.Free;
      mEffectedPruef_List.Free;
      mLafaktuSatzListe.Free;
      mAenderListPI.Free;
      // MS 07.11.2017 Speicher wird beim Schliessen freigegeben!
      // Falls Info.Owner nil ist, hat der Anwender den Close-Button im Info-Fenster geklickt.
      if(Info.Owner <> nil)then
        Info.Close();
    end;
  end;
end;

procedure TProbeAuswahl.PIperScannersuchen1Click(Sender: TObject);
var st : string;
    nr,lfd,u : integer;
    sn, Ulfd : integer;
    PSatz : PruefType;
    Prg : TPruefEinzel;
    mj : word;
    procedure StartPieingabe(st:string; Ulfd:integer);
    var i,sn : integer;
        mj : TMonatJahr;
        Prsatz: Prueftype;
    begin
      if calls.CheckZugriffT(61)=false then exit;
      Trace('TProbeAuswahl.PIperScannersuchen1Click.StartPieingabe --- Start');
      sn:=ProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      if sn>0
        then
          begin
            Application.ProcessMessages; // 06.05.2011
            LoadProbe(sn,Data);
            for i := 1 to MaxPruefAuftrag do
              begin
                if Data.PruefAuftrag[i].Art > 0
                  then
                    begin
                      getPruefung(Data.PIDat,Data.PILfd,i,PrSatz);
                      GetBestGrenzen(Data.PruefAuftrag[i].Art, PrSatz, False);
                      sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                      fSeek(fPruef,sn);
                      fWrite(fPruef,PrSatz);
                    end;
              end;

            SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,0); // ab 26.05.05
            {if Ulfd>0            hier nicht automatisch starten, nur PI öffnen (andere Benutzer)
              then
                begin
                  sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,Ulfd));
                  if sn>0
                    then
                      begin
                        fSeek(fPruef,sn);
                        fRead(fPruef,PSatz);
                        Application.CreateForm(TPruefEinzel,Prg);
                        Prg.Ulfd:=Ulfd;
                        Prg.Data:=Data;
                        Prg.PSatz:=PSatz;
                        Prg.Run;
                      end;
                end;}
          end
        else
          begin
            mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
            for i:=0 to 11 do      // max 1 Jahr rückwärts durchsuchen
              if ArchivExists(mj-i)
                then
                  begin
                    OpenArchiv(mj-i);
                    sn:=ArProbPiVz.ReadStr(st);
                    if sn>0
                      then
                        begin
                          LoadArProbe(sn,Data);
                          SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,mj-i);
                          exit;  // gefunden, Eingabe durchführen
                        end;
                  end;
            ZurInfo(sx1(gx('2686:Diese %1-Nummer existiert nicht!  '),cxPI)+cxPI+st);
          end;
      Trace('TProbeAuswahl.PIperScannersuchen1Click.StartPieingabe --- Ende');
    end;
    procedure StartPveingabe(st:string);
    var sn : integer;
    begin
      if calls.CheckZugriffT(66)=false then exit;
      sn:=PvProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      if sn>0
        then
          begin
            LoadPvProbe(sn,Data);
            SatzPvEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd);
          end
        else ZurInfo(sx1(gx('2687:Diese %1-Nummer existiert nicht!  '),cxPV)+cxPV+st);
    end;
    procedure StartAveingabe(st:string);
    var sn : integer;
    begin
      if calls.CheckZugriffT(66)=false then exit;
      sn:=AvProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
      if sn>0
        then
          begin
            LoadAvProbe(sn,Data);
            SatzAvEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd);
          end
        else ZurInfo(sx1(gx('2687:Diese %1-Nummer existiert nicht!  '),cxAPI)+cxAPI+st);
    end;
    procedure StartPbeingabe(st:string);
    var i,sn : integer;
        mj : TMonatJahr;
    begin
      if calls.CheckZugriffT(70)=false then exit;
      sn:=ProbPbVz.ReadStr(st);  // 10-stell. PB-Schlüssel
      if sn>0
        then
          begin
            LoadProbe(sn,Data);
            SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,0); // ab 26.05.05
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
                          SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,mj-i);
                          exit;  // gefunden, Eingabe durchführen
                        end;
                  end;
            ZurInfo(sx1(gx('2688:Diese %1-Nummer existiert nicht!  '),cxPB)+cxPB+st);
          end;
    end;

begin
  if CheckZugriffT(61)=false
  then exit;

  ErneutAnzeigen:=false;
  repeat
    AutoScan:=false;
    // hier eine LED auf grün schalten, z.B. über COM1
    if Visible
    then Panel1.Color:=clLime;

    if sender is TfAuftragOhnePi
    then st:= (TfAuftragOhnePi(sender)).srcMaster.DataSet.FieldByName('LadisPI').AsString
    // InputBoxE -> Schließt automatisch
    else st:=Strip(InputBoxE(sx1(gx('2689:%1 per Scanner aufrufen'),cxPI),sx1(gx('2690:Bitte die %1-Nummer abscannen:'),cxPI),''));

    ULfd :=Vali(Copy(st,10,2));
    Panel1.Color:=clBtnFace;
    // jetzt die LED auf rot schalten, z.B. über COM1
    if Length(st)>0
    then begin
      if Length(st)=13
      then Delete(st,1,1);

      if Length(st)=11
      then st:=st+'0'; // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)

      if Length(st)=12
      then begin
          if Lefts(st,1)='2'  // Kennzeichen für PB
          then begin
                st:=Copy(st,2,10);
                StartPbeingabe(st);
                st:='';
              end
            else
          if Lefts(st,1)='1'  // Etikettendrucker gescannt
            then
              begin
                st:=Copy(st,2,10);
                StartPieingabe(st,0);  // PI aufrufen
                st:='';
              end
            else
          if Lefts(st,1)='3'  // PV-Etikettendrucker gescannt
            then
              begin
                st:=Copy(st,2,10);
                StartPveingabe(st);  // PV aufrufen
                st:='';
              end
            else
          if Lefts(st,1)='9'  // AV-Etikettendrucker gescannt
            then
              begin
                st:=Copy(st,2,10);
                StartAveingabe(st);  // AV aufrufen
                st:='';
              end
            else
          if (Lefts(st,1)='8') or // Probenbegleitschein gescannt
             (Lefts(st,1)='7')    //MD 28.09.2012 eingefügt wg. doppelter Barcode- Information
            then
              begin
                nr:=Vali(Copy(st,2,4));  // 1=Kennziffer, 2-5=ScanDat, 6-9=lfdnr 10-11=ulfd
                lfd:=Vali(Copy(st,6,4));
                u:=Vali(Copy(st,10,2));  // lfd. Nummer im PI-Datensatz
                st:=GetPiKey(ScanDatumtoDatum(nr),lfd);    // umsetzen auf normalen Suchstring
                if (nr>0) and (lfd>0)
                  then
                    begin
                      StartPieingabe(st,u); // PI aufrufen
                      if Assigned(FProbeEin) then
                      begin
                        // Zeile im Grid gemäß der lfd. Nummer des PI-Satzes selektieren.
                        FProbeEin.ErgebnisGrid.Row := u;
                        FProbeEin.ErgebnisEingabeButton.Click;
                      end;
                    end;
                st:='';
              end
            else ZurInfo(gx('2691:falsches Label gescannt !'));
        end
      else
      begin
        if sender is TfAuftragOhnePi then
        begin
          if SuchPiEintrag(st,nr,mj)then
            if mj=0 then
              LoadSatz(nr,Data)
            else
              LoadArProbe(nr,Data);
         if Data.PIDat>0 then
            StartPieingabe(st,Data.PILfd); // PI aufrufen
          break;
        end
        else
          ZurInfo(gx('2692:falsches Label gescannt !'));

      end;
     end;
  until Length(st)=0;
  ActiveControl:=TreeView;
end;

procedure TProbeAuswahl.PiSortButtonClick(Sender: TObject);
begin
  Anzeigeart:=2;
  AnzeigeRefresh(Sender);
end;

procedure TProbeAuswahl.PiSortClick(Sender: TObject);
var i,j,k,m,snr,KuNr : integer;
    VonDat : TTag;
    KuSatz : KundenType;
    n1 : TTreeNode;
    sh : string;
    Info : TInfoTextanzeige;
    ms : TMemorystream;
begin
  AnzeigeArt:=2;
  TreeView.Items.BeginUpdate;
  VonDat:=DatumVali(KurzDatumStr(Date))-2*31;
  Application.CreateForm(TInfoTextanzeige,Info);
  Info.SetMax(ProbPiVz.Anzahl div 32,sx1(gx('2469:Es sind %1 Einträge vorhanden'),Stri(ProbPiVz.Anzahl)));
  TreeView.ReadOnly:=true;
  TreeView.Indent:=12;
  TreeView.RightClickSelect:=true;
  TreeView.Items.Clear;

  n1:=TreeView.Items.AddObjectFirst(nil,sx1(gx('2470:Proben nach %1-Nummer aufgelistet'),cxPI),Ptr(0));
  TreeView.Items.AddChildObject(n1,gx('2471:<Neue Probe erfassen>'),Ptr(-1));

  ms:=TMemorystream.Create;
  ProbPiVz.GetSatznrListe(ms);
  KundenNrVz.SetQuickFlag(true);
  for m:=ms.Size div 4 downto 1 do
      begin
        ms.Position:=(m-1)*4;
        ms.Read(snr,4);
        if (m and $1f)=$1f then Info.Up;
        LoadSatz(snr,Data);
        if Data.PiDat>=VonDat
         then
          for k:=0 to 2 do
          begin
           KuNr:=0;
           case k of
            0 : KuNr:=Data.KundenNummer0;
            1 : if Data.KundenNummer1>0 then KuNr:=Data.KundenNummer1;
            2 : if Data.KundenNummer2>0 then KuNr:=Data.KundenNummer2;
           end;
           if KuNr>0
           then
            begin
              GetKunde(KuNr,KuSatz);
              sh:=cxPI+GetPiKey(Data.PiDat,Data.PiLfd);
              sh:=sh+'  : '+Strip(KuSatz.KKuerzel)+' : ';
              j:=0;
              for i:=1 to MaxPruefAuftrag do
                if (Data.PruefAuftrag[i].PruefErgebnis>j) and
                   (Data.PruefAuftrag[i].PruefErgebnis in [1..3])
                  then j:=Data.PruefAuftrag[i].PruefErgebnis;
              case j of
               0 : sh:=sh+gx('2472:offen');
               1 : sh:=sh+gx('2473:ok');
               2 : sh:=sh+gx('2474:k.B.');
               3 : sh:=sh+gx('2475:Beanstandung');
               4 : sh:=sh+gx('2476:deaktiviert');
               else sh:=sh+'?';
              end;
              TreeView.Items.AddChildObject(n1,sh,Ptr(snr));
            end;
          end;
      end;
  KundenNrVz.SetQuickFlag(false);
  n1.Expand(false);
  ms.Free;
  Info.Close;
  TreeView.Items.Item[0].Expand(false);
  TreeView.Items.Item[0].Selected:=true;
  TreeView.TopItem:=TreeView.Items.Item[0];
  TreeView.Items.EndUpdate;
  Delay(0);
end;

procedure TProbeAuswahl.PIwiederOeffnen1Click(Sender: TObject);
var j,snr,sn,control,l: integer;
    b : boolean;
    mj : TMonatJahr;
    n1 : TTreeNode;                                                             //MD 03.11.2011
    KuSatz : KundenType;
    PrSatz : PruefType;
    TempLeg : TLegitimationFrage;
    s,st : aString;
    mMerkProbenSatz: ProbenType;
    //Combo : TComboAuswahl;
begin
  mMerkProbenSatz := Data;
  if Sender=PiWiederOeffnenMitFrage
    then
      begin
        st:=InputBox(sx1('%1 wieder öffnen',cxPI),
                     sx1('Geben Sie nur die %1-Nummer ein:',cxPI),'');
        if (Length(st) > 0) then
        begin
          s := Copy(st, 1, 2);
          if not SameText(s, cxPI) then
            st:=cxPI+st;
        end
        else
          exit; // Abbruch
      end
    else
      begin
        if Lefts(MerkNode.Text,cxPBl)=cxPB then MerkNode:=MerkNode.Parent;
        if Lefts(MerkNode.Text,cxPIl)<>cxPI then exit;
        st:=MerkNode.Text;
      end;
  calls.SuchPiEintrag(st,snr,mj);
  //if mj=0 then exit; doch zulassen ab 16.06.2011

  //if CheckZugriffT(64)=false then exit;
  {n1:=MerkNode.Parent;
  mj:=GetMonatJahr(n1.Text);
  if (GetJahr(mj)<2010) or (GetJahr(mj)>2050)
    then exit;
  OpenArchiv(mj);
  snr:=Integer(MerkNode.Data); }
  if mj=0
    then LoadProbe(snr,Data)
    else LoadArProbe(snr,Data);

  if Data.PIDat = 0 then
  begin
    LadisMessage('Probe nicht gefunden!');
    exit;
  end;

  GetKunde(Data.KundenNummer0,KuSatz);
  if Sender=PiWiederOeffnenMitFrage
    then
      begin
        l:=Length(st);
        n1:=Treeview.Items[0];
        while (n1<>nil) and (Integer(n1.Data)<>-4) do
          n1:=n1.GetNext;
        while (n1<>nil) and (Integer(n1.Data)=-4) and (ValNr(n1.Text)<>KuSatz.Nummer) do
          n1:=n1.getNextSibling;
        if (n1<>nil) and (Integer(n1.Data)=-4) and (ValNr(n1.Text)=KuSatz.Nummer)
          then
            begin
              n1.Expand(false);
              if mj>0
                then  // weiterhangeln
                  begin
                    n1:=n1.getFirstChild;
                    while (n1<>nil) and (Copy(n1.Text,1,1)<>'<') do
                      n1:=n1.getNextSibling;
                    if (n1<>nil) and (Copy(n1.Text,1,1)='<')  // abgeschlossene Proben
                      then
                        begin
                          n1.Expand(false);
                          n1:=n1.getFirstChild;  // steht auf einer Monatszahl
                          while (n1<>nil) and (GetMonatJahr(Copy(n1.Text,2,7))<>mj) do
                            n1:=n1.getNextSibling;  // in dieser Ebene
                          if (n1<>nil)
                            then n1.Expand(false); // jetzt aufmachen und fertig, hier muss er sein
                        end;
                  end;
              if (n1<>nil) then  //XF 13.10.2016
                n1:=n1.getFirstChild;
              while (n1<>nil) and (Copy(n1.Text,1,l)<>st) do
                begin
                  n1:=n1.GetNext;
                  if Integer(n1.Data)=-4 then n1:=nil; // mit diesem Kunden fertig, nichts gefunden
                end;
              if n1<>nil
                then
                  begin
                    n1.Selected:=true;
                    n1.MakeVisible;
                  end;
            end;
      end;

  WinClr(gx('2616:PI wieder öffnen'));
  WinSet(gx('2617:An dieser Stelle können Sie eine abgeschlossene Probe wieder öffnen.'));
  WinSet(gx('2618:Dazu benötigen Sie eine spezielle Berechtigung.'));
  WinSet(gx('2619:Nach dem Öffnen sind alle Prüfberichte "ungedruckt" und "nicht abgeschlossen".'));
  WinSet(gx('2620:Möchten Sie die Probe ')+cxPI+GetPiKey(Data.PIDat,Data.PILfd)+gx('2621: von ')+Strip(KuSatz.KKuerzel));
  WinSet(gx('2622:wirklich wieder öffnen ?'));
  WinShowIcon(3,3,control);
  if control<>0 then exit;

  {Application.CreateForm(TComboauswahl,Combo);     nicht unbedingt notwendig, ist aber möglich
  Combo.InfoLabel.Caption:=gx('54xx:Welche Analyse soll korrigiert werden ?');
  Combo.ComboBox.Items.Add(gx('54xx:alle'));
  for i:=1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[i].Art>0
      then
        begin
          GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
          Combo.ComboBox.Items.Add(Stri(i)+'='+Strip(AnSatz.Oberbegriff));
        end;
  Combo.ComboBox.ItemIndex:=0;
  Combo.ShowModal;
  an:=ValNr(Combo.ComboBox.Text);
  Combo.Free;
  }

  Application.CreateForm(TLegitimationFrage,TempLeg);
  TempLeg.Init(Zugriff.Nummer);
  TempLeg.ShowModal;
  b:=Isset(64,TempLeg.LegSatz.Erlaubt);
  TempLeg.Free;
  if b=false
    then begin ZurInfo(gx('2623:Fehlende Berechtigung!')); exit; end;

  if mj<>0
  then begin
     // verschieben auf mj=0
     { TODO -cDoppelte Proben : MovePiArchivToLfd }
     // Ergebnis von MovePiArchivToLfd wird von TReturnCheck.StaticCheck ausgewertet.
     // Bei einem Fehler gibt es eine Fehlermeldung und false zurückgegeben.
     if not TReturnCheck.StaticCheck(MovePiArchivToLfd(Data.PIDat,
                                                       Data.PILfd,
                                                       snr,
                                                       mj))
    then begin
      Data := mMerkProbenSatz;
      exit;
    end;
  end;//if

  if NetLock(fProben,snr,NetJobNr)=false
  then exit;

  LoadProbe(snr,Data);
  for j:=1 to MaxPruefAuftrag do
    if Data.PruefAuftrag[j].Art>0
      then
        begin
          if Data.PruefAuftrag[j].Status=2
            then
              begin
                Data.PruefAuftrag[j].Status:=1;         // fertig, schon entschieden, druckbar
                //Data.PruefAuftrag[j].PruefErgebnis:=0;
                //Data.PruefAuftrag[j].Abgesendet:=0;   // nicht gedruckt weg ab 28.02.05
                //Data.PruefAuftrag[j].FibuAusgegeben_:=0; // neu an Fibu ausgeben
              end;
          sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,j));
          fSeek(fPruef,sn);
          fRead(fPruef,PrSatz);
          if (PrSatz.Status=2)
            then
              begin
                PrSatz.Status:=1;  // von abgeschlossen auf fertig senken
                PrSatz.PbKorrNr:=PrSatz.PbKorrNr+1; // soll raus am 9.10.03 doch rein 09.06.2011
                fSeek(fPruef,sn);
                fWrite(fPruef,PrSatz);
              end;
        end;
  SaveProbe(snr,Data);
  NetUnlock(fProben,snr,NetJobNr);

  Application.ProcessMessages; // und ausführen, Datei freigeben per netunlock
  FormActivate(nil);
  ZurInfo(gx('2625:OK: Probe ist wieder offen'));
end;

procedure TProbeAuswahl.PopProbenBegleitscheinClick(Sender: TObject);
var st : string;
    Drucker : TDru;
    n : TTreeNode;

    procedure Drucksub(st:String);
    var
      sn : integer;
      mProbe : TProbe;
      mPruefArr :  PPruefArrayType;
    begin
      Delete(st,1,cxPIl);
      st:=Copy(st,1,10);
      sn:=ProbPiVz.ReadStr(st);
      LoadProbe(sn,Data);
      { DONE -cDruckeProbenBegleitscheine : DruckeProbenBegleitscheine }
      // MS 18.08.2020
      // Drucken der Probenbegleitscheine sortiert nach Termin aufsteigend.
      mProbe := TProbe.Create;
      New(mPruefArr);
      try
        FillChar(mPruefArr^,SizeOf(mPruefArr^),0);
        Calls.LoadPruefArr(Data,mPruefArr);
        mProbe.LadisProbe := Data;
        mProbe.FuellePruefauftragsListe(mPruefArr);
        // Nach Termin Sortieren
        mProbe.SortTermin;
        // Sortierte Daten an Druck-Routine uebergeben
        DruckeProbenBegleitscheine(Data,Drucker, True, 0, mProbe);  // alle Varianten abrufen
      finally
        Dispose(mPruefArr);
        FreeAndNil(mProbe);
      end;
    end;
begin
  if MerkNode=nil then exit;
  st:=MerkNode.Text;
  Drucker:=TDru.Create();
  Drucker.Reset(0);
  if Lefts(st,cxPIl)=cxPI
    then DruckSub(st)
    else
  if Lefts(st,cxPBl)=cxPB
    then
      begin
        n:=MerkNode.Parent;
        if Copy(n.Text,1,cxPIl)=cxPI
          then DruckSub(n.Text);
      end
    else
  if Integer(MerkNode.Data)=-4
    then
      begin
        if ValNr(st)>0
          then       // tatsächlich ein Kunde
            begin
              n:=MerkNode.getFirstChild;
              while (n<>nil) do
                begin
                  if Copy(n.Text,1,cxPIl)=cxPI
                    then DruckSub(n.Text);
                  n:=n.GetNextSibling;   // nur in dieser Ebene weitersuchen
                end;
            end;
      end;
  if Drucker.PrintPageNr>0
    then Drucker.Preview;
  Drucker.Free;
end;

procedure TProbeAuswahl.PopProbenEingangsbelegClick(Sender: TObject);
{var sn : integer;
    st : string;
    Drucker : TDru;}
begin
{  st:=MerkNode.Text;
  Drucker:=TDru.Create;
  Drucker.Reset(0);
  if ValNr(st)>0        // auf Kunden geklickt
    then st:=MerkNode.getFirstChild.Text;  // ersten, neuesten PI-Satz
  if Lefts(st,cxPIl)=cxPI   //
    then
      begin
        sn:=ProbPiVz.ReadStr(Copy(st,cxPIl+1,10));
        LoadProbe(sn,Data);
        DruckeProbenEingangsBeleg_(Data,Drucker);
        if Drucker.PrintPageNr>0 then Drucker.Preview;
      end;
  Drucker.Free;}
end;

procedure TProbeAuswahl.PopPruefberichtBriefClick(Sender: TObject);
var DrNr,KuNr : integer;
    st : string;
    Drucker : TDru;
    Drucker4 : TDru;
    n : TTreeNode;
    procedure Drucksub(st:String; DrNr:integer; var Drucker:TDru);
    var i,k,sn,osn, mSeite : integer;
        zu : boolean;
        mj : TMonatJahr;
        Mitkopf: boolean;
        PrSatz : PruefType;
        AnSatz : AnalyseType;
        st2: String;
        st1 : aString;
        Stl : TStringList;
    mBewertung: Integer;
    mAbgeschlossen: Integer;
        procedure MaschinenAusgabe;
        var i : integer;
            fs : TFileStream;
            procedure wr(st:string);
            begin
              st:=Strip(st)+';';
              fs.Write(st[1],Length(st));
            end;
        begin
          fs:=nil;
          try
           fs:=TFileStream.Create(NormDirvz+'NETSUB\F'+GetPiKey(PrSatz.PbDat,PrSatz.PbLfd)+'.CSV', //##
               fmCreate or fmOpenReadWrite or fmShareExclusive);
           fs.Size:=0;
           wr(cxPB+GetPiKey(PrSatz.PbDat,PrSatz.PbLfd));
           wr(Strip(Data.Charge1)+' '+Strip(Data.Charge2));
           wr(DatumStri(PrSatz.Ende.Dat));
           wr(gx('2515:Ergebnis=')+Stri(PrSatz.GesamtErgebnis));
           wr(gx('2516:Analyse=')+Stri(PrSatz.Analyseart));
           wr(AnSatz.LangtextD);
           for i:=1 to AnSatz.AnzahlWerte do
             if PrSatz.Messwert[i].Eingetragen=1
               then
                 begin
                   wr(AnSatz.Teil[i].BezeichnungD);
                   wr(Strr(PrSatz.Messwert[i].Wert));
                   if PrSatz.BestGrenzen[i].Eingetragen <> 27
                    then
                     wr(AnSatz.Teil[i].EinheitV)
                    else
                     wr(PrSatz.BestGrenzen[i].Einheit);
                   wr(Stri(AnSatz.Teil[i].MethodeNr));
                 end;
           wr(gx('2517:ENDE'));
          except
           if fs<>nil then fs.Free;
           ZurInfo(gx('2518:Die Datei kann nicht erstellt werden.'));
          end;
          fs.Free;
        end;
    begin
      MitKopf:=DrNr in [3,4];
      calls.SuchPiEintrag(st,sn,mj);
      if sn=0 then exit;
      if mj=0
        then
          begin
            if NetLock(fProben,sn,NetJobNr)=false then exit;
            LoadProbe(sn,Data);
          end
        else
          begin
            if NetLock(fArProben,sn,NetJobNr)=false then exit;
            LoadArProbe(sn,Data);
          end;
      osn:=sn;  // merken für Fehlerabgleich, dürfte nicht mehr notwendig sein

      {st:=Copy(st,3,10);
      sn:=ProbPiVz.ReadStr(st);
      if NetLock(fProben,sn,NetJobNr)=false then exit;
      LoadProbe(sn,Data);
      osn:=sn; }

      if not Assigned(Drucker)
      then begin
        LadisMessage('Kein Drucker zugewiesen', TMsgDlgType.mtWarning);
        exit;
      end;//if

      if DrNr=4 then Drucker.Titel:=cxPI+GetPiKey(Data.PiDat,Data.PiLfd);
      for i:=1 to MaxPruefAuftrag do
       if Data.PruefAuftrag[i].Art>0
        then
         if Data.PruefAuftrag[i].PruefErgebnis in [1..3]
          then
            begin
              if sn<>osn
                then
                  begin
                    if mj=0
                      then LoadProbe(osn,Data)
                      else LoadArProbe(osn,Data);
                    trace('Fremdkunde/Fehler verhindert #1 bei PI'+GetPiKey(Data.PiDat,Data.PiLfd)); //##
                    sn:=osn;
                  end;
              CheckPruefNummer(sn,i,Data);
              if mj = 0                                                         //MD 10.09.2012
                 then GetPruefung(Data.PiDat,Data.PiLfd,i,PrSatz)               //MD 10.09.2012
                 else GetArPruefung(Data.PiDat,Data.PiLfd,i,PrSatz);            //MD 10.09.2012
              GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
              if DrNr=5
                then MaschinenAusgabe  // test für Fürstenreform 2.9.2004
                else
              if DrNr>0
                then
                  begin
                    try
                      //MS 28.03.2018
                      //Die Methode "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen. (Hier nil)
                      DruckePruefBericht(MitKopf,false,KuNr,Data,PrSatz,AnSatz,Drucker,false,nil,mSeite);
                      if DrNr in [1,2]
                        then  // Kennzeichen setzen, dass PB gedruckt wurde
                          begin
                            if sn<>osn then trace('Fremdkunde/Fehler verhindert #2 bei PI'+GetPiKey(Data.PiDat,Data.PiLfd)); //##
                            sn:=osn;
                            if mj=0
                              then
                                begin
                                  LoadProbe(sn,Data);
                                  Data.PruefAuftrag[i].Abgesendet:=Data.PruefAuftrag[i].Abgesendet or 1;
                                  SaveProbe(sn,Data);
                                end
                              else
                                begin
//MD 10.09.2012 Beginn
                                  Stl:=TStringlist.Create;
                                  LoadArProbe(sn,Data);
                                  k:=ArPruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                                  GetStlFromBuffer(PrSatz.Historie,Sizeof(PrSatz.Historie),Stl);

                                  Data.PruefAuftrag[i].Abgesendet:=Data.PruefAuftrag[i].Abgesendet or 1;

                                  DateTimeToString(St2,'ddddd',Now());
                                  st1:= st2 + ' PB'+ GetPiKey(PrSatz.PBDat,PrSatz.PBLfd) + ' auf Kd-Nr ' + stri(kuNr);
                                  Stl.add(st1);
                                  SetStlToBuffer(PrSatz.Historie,Sizeof(PrSatz.Historie),Stl);
                                  fSeek(fArPruef,k);
                                  fWrite(fArPruef,PrSatz);

                                  SaveArProbe(sn,Data);

                                  stl.free;
//MD 10.09.2012 Ende
                                end;
                          end;
                    except
                      if (Data.PruefAuftrag[i].Abgesendet and 1)=0
                        then ZurInfo(gx('2519:Der Auftrag wird nicht als erledigt angesehen.'));
                    end;
                  end;
            end;
      if DrNr=5 then begin NetUnlock(fProben,sn,NetJobNr); exit; end;  // nur bei Test Fürstenreform
      zu:=true;
      for i:=1 to MaxPruefAuftrag do
       if Data.PruefAuftrag[i].Art>0
        then
         if not(Data.PruefAuftrag[i].Status in [1,2,3])  // fertig, geschlossen oder deaktiviert
           then zu:=false;
      if zu and (Data.Abgeschlossen=0) and (DrNr=2) and (mj=0)
       then
        if calls.CheckZugriff(63) // falls überhaupt dazu berechtigt
         then
          begin
            WinClr(gx('2520:Probe abschließen'));
            WinSet(gx('2521:Die Prüfaufträge sind erstellt, die Probe kann nun abgeschlossen werden.'));
            WinSet(sx1(gx('2522:Möchten Sie die Probe %1 nun abschließen ?'),cxPI+GetPiKey(Data.PiDat,Data.PiLfd)));
            WinShowIcon(3,3,i);

            if i=0
            then begin
              if sn<>osn then trace('Fremdkunde/Fehler verhindert #3 bei PI'+GetPiKey(Data.PiDat,Data.PiLfd)); //##
              sn:=osn;
              LoadProbe(sn,Data);
              mBewertung :=GetPiBewertung(Data);

              if mBewertung in [1,2,3]
              then mAbgeschlossen := 1
              else mAbgeschlossen := 0;

              NetUnlock(fProben,sn,NetJobNr);

              if Data.Abgeschlossen=1
              then calls.MovePiLfdToArchiv(Data.PiDat,
                                           Data.PiLfd,
                                           sn,
                                           mj,
                                           procedure(var aProbe: ProbenType)
                                           begin
                                             if mBewertung in [1,2,3]
                                             then begin
                                               aProbe.Gesamtergebnis:=mBewertung;
                                               aProbe.Abgeschlossen:=mAbgeschlossen;
                                             end
                                             else aProbe.Abgeschlossen:=0;

                                             SaveProbe(sn,aProbe);
                                           end
                                           );  // nur falls wirklich abgeschlossen
              exit; // fertig
            end;//if
          end;//if
      //SaveProbe(sn,Data);  05.08.09 nicht mehr hier speichern, sondern jeweils wo es geändert wurde
      NetUnlock(fProben,sn,NetJobNr);
    end;
begin
  if MerkNode=nil then SuchSelected(nil);
  if MerkNode=nil then exit;
  st:=MerkNode.Text;
  DrNr:=2; KuNr:=0;
  if Sender=PopPruefberichtFax then DrNr:=3;
  if Sender=PopPruefberichtPDF then DrNr:=4;
  if Sender=PopPruefberichtOut then DrNr:=5;
  if Sender=AndereKundennummer
    then
      begin
        DrNr:=2;
        KuNr:=ValNr(InputBox(gx('2524:Prüfbericht an anderen Kunden'),sx1(gx('2525:An welche Kundennummer geht der %1 ?'),cxPB),''));
      end;
  Drucker:=TDru.Create();
  Drucker.Reset(DrNr);
  Drucker.Titel:=gx('2526:Prüfberichte');
  Drucker4:=nil;
  if DrNr=2
    then
      if (Length(Strip(WFix.DruckerAnschluss[4]))>0) and
         (Strip(WFix.DruckerAnschluss[4])<>Strip(WFix.DruckerAnschluss[2]))
        then
          begin
            Drucker4:=TDru.Create();
            Drucker4.Reset(4);
            Drucker4.Titel:=gx('2527:PBs');
          end;

  if Lefts(st,cxPIl)=cxPI
    then
      begin
        DruckSub(st,DrNr,Drucker);
        if DrNr=2
          then DruckSub(st,4,Drucker4);
      end
    else
  if Lefts(st,cxPBl)=cxPB
    then
      begin
        n:=MerkNode.Parent;
        if Copy(n.Text,1,cxPIl)=cxPI
          then
            begin
              DruckSub(n.Text,DrNr,Drucker);
              if DrNr=2
                then DruckSub(n.Text,4,Drucker4);
            end;
      end
    else
  if Integer(MerkNode.Data)=-4
    then
      begin
        if ValNr(st)>0
          then       // tatsächlich ein Kunde
            begin
              MerkNode.Expand(true);
              n:=MerkNode.getFirstChild;
              while (n<>nil) do
                begin
                  if Copy(n.Text,1,cxPIl)=cxPI
                    then
                      begin
                        DruckSub(n.Text,DrNr,Drucker);
                        if DrNr=2
                          then DruckSub(n.Text,4,Drucker4);
                      end;
                  n:=n.GetNextSibling;
                end;
              if DrNr=2 then Drucker4.Titel:=gx('2528:KU')+Stri(ValNr(st));
              if DrNr=4 then Drucker.Titel:=gx('2529:KU')+Stri(ValNr(st));
            end;
      end;
  if (DrNr=2) and (Drucker4<>nil)
    then
      begin
        if Drucker4.PrintPageNr>0
          then
            begin
              SetPrinterNr(4);      // nun auf normalen Drucker umschalten
              Drucker4.Print;
            end;
        Drucker4.Free;

        SetPrinterNr(2);      // nun auf normalen Drucker umschalten
      end;
  if Drucker.PrintPageNr>0
    then
      if DrNr=4
        then Drucker.Print
        else Drucker.Preview;
  Drucker.Free;
end;

procedure TProbeAuswahl.PopPruefberichteOffenClick(Sender: TObject);
var st : astring;
    sn,DrNr, mSeite : integer;
    found : boolean;
    Drucker : TDru;
    n : TTreeNode;
    Info : TInfoTextanzeige;
    procedure Drucksub(st:aString);
    var i,sn : integer;
        MitKopf : boolean;
        PrSatz : PruefType;
        AnSatz : AnalyseType;
    begin
      mSeite := 1;
      MitKopf:=false;
      if Sender=PopPruefberichtePdf then MitKopf:=true;
      if Sender=PopPruefberichteFax then MitKopf:=true;
      st:=Copy(st,3,10);
      sn:=ProbPiVz.ReadStr(st);
      if NetLock(fProben,sn,NetJobNr)=false then exit;
      LoadProbe(sn,Data);
      if DrNr=4 then Drucker.Titel:=cxPI+GetPiKey(Data.PiDat,Data.PiLfd);
      for i:=1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].Art>0
        then
        if Data.PruefAuftrag[i].PruefErgebnis in [1..3]
         then
          if (Data.PruefAuftrag[i].Abgesendet and $01)=0  // noch nicht gedruckt
           then
            begin
              CheckPruefNummer(sn,i,Data);
              GetPruefung(Data.PiDat,Data.PiLfd,i,PrSatz);
              GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
              if DrNr>0
                then
                  begin
                    try
                      GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
                      //MS 28.03.2018
                      //Die Methode "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen. (Hier nil)
                      DruckePruefBericht(MitKopf,false,0,Data,PrSatz,AnSatz,Drucker,true,nil, mSeite);
                      if DrNr in [1,2]
                        then Data.PruefAuftrag[i].Abgesendet:=Data.PruefAuftrag[i].Abgesendet or 1;
                    except
                      if (Data.PruefAuftrag[i].Abgesendet and 1)=0
                        then
                          ZurInfo(gx('2530:Der Auftrag wird nicht als erledigt angesehen.'));
                    end;
                  end;
            end;
      SaveProbe(sn,Data);
      NetUnlock(fProben,sn,NetJobNr);
    end;
begin
  if MerkNode=nil then SuchSelected(nil);
  if MerkNode=nil then exit;
  st:=MerkNode.Text;
  DrNr:=2;
  if Sender=PopPruefberichteFax then DrNr:=3;
  if Sender=PopPruefberichtePdf then DrNr:=4;
  if DrNr>0
    then
      begin
        Drucker:=TDru.Create();
        Drucker.Reset(DrNr);
        Drucker.Titel:=gx('2531:Prüfberichte');
      end;
  if Lefts(st,cxPIl)=cxPI
    then DruckSub(st)
    else
  if Lefts(st,cxPBl)=cxPB
    then
      begin
        n:=MerkNode.Parent;
        if Copy(n.Text,1,cxPIl)=cxPI
          then DruckSub(n.Text);
      end
    else
  if Integer(MerkNode.Data)=-4
    then
      begin
        if ValNr(st)>0
          then       // tatsächlich ein Kunde
            begin
              n:=MerkNode.getFirstChild;
              while (n<>nil) do
                begin
                  if Copy(n.Text,1,cxPIl)=cxPI
                    then DruckSub(n.Text);
                  n:=n.GetNextSibling;
                end;
              if DrNr=4 then Drucker.Titel:=gx('2532:KU')+Stri(ValNr(st));
            end;
      end
    else
  if MerkNode.Parent=nil      // Wurzel: alle Kunden prüfen
    then
      begin
        Application.CreateForm(TInfoTextanzeige,Info);
        Info.SetMax(ProbPiVz.Anzahl,sx1(gx('2533:Es sind %1 Einträge vorhanden'),Stri(ProbPiVz.Anzahl)));
        ProbPiVz.FirstStr(st,sn,found);       // durchläuft alle Proben
        while found do
          begin
            Info.Up;
            DruckSub(cxPI+st);
            ProbPiVz.NextStr(st,sn,found);
          end;
        Info.Close;
      end;
  if DrNr>0
    then
      begin
        if Drucker.PrintPageNr>0
          then
            if DrNr=4
              then Drucker.Print
              else Drucker.Preview;
        Drucker.Free;
      end;
end;

procedure TProbeAuswahl.ProbenAbschluss1Click(Sender: TObject);
var i,k,snr,control : integer;
    b : boolean;
    ArchivMj : TMonatJahr;
    PiSt : string;
    n : TTreeNode;
    Drucker : TDru;
  mAbgeschlossen: Integer;
  mBewertung: Integer;
begin
  if Lefts(MerkNode.Text,cxPBl)=cxPB
    then
      begin
        Drucker:=nil;
        if PbAbschliessen(MerkNode.Text,
                          Drucker,
                          0 // MsgWin
                          )=false
          then ZurInfo(gx('2647:Dieser Prüfbericht kann so nicht abgeschlossen werden.'))
          else
            begin
              MerkNode:=MerkNode.Parent;  // auf PI hochgehen
              MerkNode.Collapse(true);
              ZurInfo(gx('2648:Ok.  Prüfbericht wurde abgeschlossen.'));
              PiSt:=Copy(MerkNode.Text,3,10);
              //Data.PiDat:=DatumVali(Pist[5]+Pist[6]+'.'+Pist[3]+Pist[4]+'.'+Pist[1]+Pist[2]);
              //Data.PiLfd:=ValNr(Copy(Pist,7,4));
              calls.SuchPiEintrag(PiSt,snr,ArchivMj);
              //PiSt:=GetPiKey(Data.PiDat,Data.PiLfd);
              //snr:=ProbPiVz.ReadStr(PiSt);
              b:=false;
              if (snr=0) or (ArchivMj>0)
                then //b:=true  // ex. nicht mehr, war also der letzte Abschluss
                else
                  begin
                    LoadProbe(snr,Data);
                    if (Data.Abgeschlossen=1) and (Data.GesamtErgebnis>0)
                      then b:=true;   // darf jetzt abgeschlossen werden
                  end;
              if b
                then    // das war der letzte Abschluss
                  begin
                    calls.MovePiLfdToArchiv(Data.PiDat,
                                            Data.PiLfd,
                                            snr,
                                            ArchivMj,
                                            nil);
                    if ArchivMj=0
                      then begin ZurInfo('Verschieben nicht möglich.'); exit; end;
                    n:=MerkNode.Parent;
                    MerkNode.Delete;  // wird an dieser Stelle entfernt
                    while n<>nil do
                      if Integer(n.Data)=-10
                        then begin n.Collapse(true); break; end
                        else n:=n.getNextSibling;
                  end;
            end;
        exit;  // fertig, abgeschlossen
        MerkNode:=MerkNode.Parent;
      end;
  if Lefts(MerkNode.Text,cxPIl)<>cxPI then exit;
  PiSt:=Copy(MerkNode.Text,cxPIl+1,10);
  calls.SuchPiEintrag(PiSt,snr,ArchivMj);

  {Data.PiDat:=DatumVali(Pist[5]+Pist[6]+'.'+Pist[3]+Pist[4]+'.'+Pist[1]+Pist[2]);
  Data.PiLfd:=ValNr(Copy(Pist,7,4));
  PiSt:=GetPiKey(Data.PiDat,Data.PiLfd);
  snr:=ProbPiVz.ReadStr(PiSt);
  if snr=0 then exit;}

  if ArchivMj>0
    then begin ZurInfo(gx('2649:Diese Probe ist bereits abgeschlossen.')); exit; end; // nicht doppelt abschließen
  LoadProbe(snr,Data);
  //if (Data.Abgeschlossen=1) and (Data.GesamtErgebnis>0)
  //  then begin ZurInfo(gx('2649:Diese Probe ist bereits abgeschlossen.')); exit; end; // nicht doppelt abschließen

  for i:=1 to MaxPruefAuftrag do
   if Data.PruefAuftrag[i].Art>0
     then
       case Data.PruefAuftrag[i].Status of
         0,1 : begin ZurInfo(gx('2650:Diese Probe ist noch nicht fertig, ein PB steht noch offen.')); exit; end; // min. 1x nicht abgeschlossen
         2 : begin
               if (Data.PruefAuftrag[i].Abgesendet and 1)=0
                 then  // min. 1x nicht abgesendet
                   begin
                     ZurInfo(gx('2651:Diese Probe ist noch nicht fertig, ein PB wurde nicht gedruckt.'));
                     exit;
                   end;
               //if Data.PruefAuftrag[i].FibuAusgegeben=0 then exit; // PA-Nummer noch nicht belegt, geht doch!
             end;
         3 : ; // zählt nicht, deaktiviert
       end;

  WinClr(gx('2652:Abschluss möglich'));
  WinSet(gx('2653:Es sind alle Eingaben und Ausgaben erledigt.'));
  WinSet(gx('2654:Sie können nun den Abschluss dieser Probe vornehmen, der jedoch nicht'));
  WinSet(gx('2655:wieder rückgängig zu machen ist.'));
  WinSet(gx('2656:Soll diese Probe nun endgültig und unwiderruflich abgeschlossen werden ?'));
  WinShowIcon(1,3,control);

  if control=0
  then begin
    LoadProbe(snr,Data);
    mBewertung :=calls.GetPiBewertung(Data);

    if mBewertung in [1,2,3]
    then mAbgeschlossen := 1
    else mAbgeschlossen := 0;

    if (mAbgeschlossen = 1)
    then calls.MovePiLfdToArchiv(Data.PiDat,
                                 Data.PiLfd,
                                 snr,
                                 ArchivMj,
                                 procedure(var aProbe: ProbenType)
                                 begin
                                   if mBewertung in [1,2,3]
                                   then begin
                                     aProbe.Gesamtergebnis:=mBewertung;
                                     aProbe.Abgeschlossen:=mAbgeschlossen;
                                   end
                                   else aProbe.Abgeschlossen:=0;

                                   SaveProbe(snr,aProbe);
                                 end)
    else exit;   // nix abgeschlossen

    //        Unstimmig bei Frau Blankenship ???
    n:=MerkNode.getNextSibling;
    while (n<>nil) and (Integer(n.Data)<>-10) do // gx('2657:<abgeschlossene Proben>')) do
      n:=n.getNextSibling;
    if n=nil
      then MerkNode.Delete
      else
        if n.Text=gx('2658:<abgeschlossene Proben>')
          then
            begin
              if n.Expanded
                then MerkNode.MoveTo(n,naAddChildFirst)
                else MerkNode.Delete;
            end
          else MerkNode.Delete;
  end;//if
end;

procedure TProbeAuswahl.ProbeStartenClick(Sender: TObject);
var k,sn,z : integer;
    mj : TMonatJahr;
    st : string;
    AnSatz : AnalyseType;
    Combo : TComboAuswahl;
    MerkAr : array [0..MaxPruefAuftrag] of integer;
    procedure Starten(k:integer);
    var i,sn : integer;
        st : string;
        PrSatz : PruefType;
        tag,mon,jahr : word;
        hour,minute,sec,msec : word;
        da,ti : string;
        Combo : TComboAuswahl;
        Stl : TStringlist;
    begin
       sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,k));
       if Netlock(fPruef,sn,0)
        then
          begin
            fSeek(fPruef,sn);
            fRead(fPruef,PrSatz);
            DecodeDate(Date,jahr,mon,tag);
            da:=Rights('0'+stri(tag),2)+'.'+Rights('0'+stri(mon),2)+'.'+
                Rights('0000'+stri(jahr),4);
            DecodeTime(Time,hour,minute,sec,msec);
            ti:=Rights(' '+stri(hour),2)+':'+Rights('0'+stri(minute),2);
            if Sender=StartAnalyse
              then
                begin
                  if PrSatz.Beginn.Dat>0
                    then
                      begin
                        ZurInfo(gx('2592:Der Prüfauftrag für diese Probe wurde bereits am ')+
                          DatumStri(PrSatz.Beginn.Dat)+gx('2593: um ')+
                          ZeitStri(PrSatz.Beginn.Zeit)+gx('2594: von "')+
                          Stri(PrSatz.Beginn.Wer)+gx('2595:" gestartet !'));
                      end
                    else
                      begin
                        PrSatz.Beginn.Dat:=DatumVali(da);
                        PrSatz.Beginn.Zeit:=ZeitVali(ti);
                        Stl:=TStringlist.Create;
                        calls.GetZugriffKuerzelStl(Stl, True);                  //MD 18.01.2012
                        Application.CreateForm(TComboAuswahl,Combo);
                        Combo.InfoLabel.Caption:=gx('2596:Wer startet die Analyse ?');
                        Combo.ComboBox.Items.Add(gx('2597:- bitte auswählen -'));
                        for i:=0 to Stl.Count-1 do
                          Combo.ComboBox.Items.Add(GetStringAbschnitt(Stl[i],0));
                        Combo.ComboBox.ItemIndex:=0;
                        Combo.ShowModal;
                        st:=Combo.ComboBox.Text;
                        if Combo.ComboBox.ItemIndex<=0 then st:='';
                        Combo.Free;
                        i:=Pos('=',st); if i>0 then Delete(st,i,255);
                        SetStr(st,PrSatz.Beginn.Wer,Sizeof(PrSatz.Beginn.Wer));
                        fSeek(fPruef,sn);
                        fWrite(fPruef,PrSatz);
                      end;
                end
              else
            if Sender=StopAnalyse
              then
                begin
                  if PrSatz.Ende.Dat>0
                    then
                      begin
                        ZurInfo(gx('2598:Die Analyse für diese Probe wurde bereits am ')+
                          DatumStri(PrSatz.Ende.Dat)+gx('2599: um ')+
                          ZeitStri(PrSatz.Ende.Zeit)+gx('2600: von "')+
                          Stri(PrSatz.Ende.Wer)+gx('2601:" beendet !'));
                      end
                    else
                      begin
                        PrSatz.Ende.Dat:=DatumVali(da);
                        PrSatz.Ende.Zeit:=ZeitVali(ti);
                        Stl:=TStringlist.Create;
                        calls.GetZugriffKuerzelStl(Stl, True);                  //MD 18.01.2012
                        Application.CreateForm(TComboAuswahl,Combo);
                        Combo.InfoLabel.Caption:=gx('2602:Wer beendet die Analyse ?');
                        Combo.ComboBox.Items.Add(gx('2603:- bitte auswählen -'));
                        for i:=0 to Stl.Count-1 do
                          Combo.ComboBox.Items.Add(GetStringAbschnitt(Stl[i],0));
                        Combo.ComboBox.ItemIndex:=0;
                        Combo.ShowModal;
                        st:=Combo.ComboBox.Text;
                        if Combo.ComboBox.ItemIndex<=0 then st:='';
                        Combo.Free;
                        i:=Pos('=',st); if i>0 then Delete(st,i,255);
                        SetStr(st,PrSatz.Ende.Wer,Sizeof(PrSatz.Ende.Wer));
                        fSeek(fPruef,sn);
                        fWrite(fPruef,PrSatz);
                      end;
                end;
          end;

    end;
begin
  if Copy(MerkNode.Text,1,cxPBl)=cxPB
    then
      begin
        st:=MerkNode.Parent.Text;             // Zugriff auf PI-Nummer
        if Copy(st,1,cxPIl)<>cxPI then exit;
        st:=Copy(st,cxPIl+1,10);
        calls.SuchPiEintrag(st,sn,mj);
        if mj=0
          then // nur bei offenen Proben
            begin
              LoadProbe(sn,Data);
              z:=0;
              for k:=1 to MaxPruefAuftrag do
                if Data.PruefAuftrag[k].Art>0
                  then
                    begin
                      GetAnalyseart(Data.PruefAuftrag[k].Art,AnSatz);
                      if Pos(Strip(AnSatz.Kurztext),MerkNode.Text)>0
                        then z:=k;
                    end;
              if z>0
                then Starten(z);
            end;
        exit;
      end;

  if Copy(MerkNode.Text,1,cxPIl)=cxPI
    then
      begin
        st:=Copy(MerkNode.Text,cxPIl+1,10);
        calls.SuchPiEintrag(st,sn,mj);
        if mj>0
          then exit;  // nicht im Archiv
        LoadProbe(sn,Data);
        Application.CreateForm(TComboAuswahl,Combo);
        Combo.InfoLabel.Caption:=gx('2604:Bitte wählen Sie die Analyse aus');
        z:=0;
        for k:=1 to MaxPruefAuftrag do
          with Data.PruefAuftrag[k] do
            if Art>0
              then
                begin
                  GetAnalyseart(Art,AnSatz);
                  z:=z+1;
                  MerkAr[z]:=k;
                  Combo.ComboBox.Items.Add(Strip(AnSatz.Kurztext));
                end;
        if z>1
          then
            begin
              Combo.ComboBox.ItemIndex:=0;
              Combo.ShowModal;
              k:=Combo.ComboBox.ItemIndex+1;
            end
          else k:=z;
        Combo.Free;
        if k>0 then k:=MerkAr[k];
        if (k>0) and (k<=z)
          then Starten(k);  // falls Analyse ex., dann jetzt starten
        exit;
      end;
end;

procedure TProbeAuswahl.Pruefauftragdrucken1Click(Sender: TObject);
var i,j,sn,KuNr : integer;
    st : string;
    PrArr  : PPruefArrayType;
    ms : TMemorystream;
    Stl : TStringlist;
    FaSatz : FaktuType;
    Drucker : TDru;
    mEvalData: TEvalData;
    procedure CheckEintrag(alles:boolean);
    var i,LastPaNr,KuNrTemp : integer;
        ok : boolean;
        st : string;
    begin
      PbAnlegen(Data.PiDat,Data.PiLfd);  // vervollständigen
      LoadPruefArr(Data,PrArr);
      ok:=false; KuNrTemp:=0;

      for i:=1 to MaxPruefAuftrag do
        if Data.PruefAuftrag[i].Art>0
          then
            if (PrArr^[i].Analyseart>0) and
               (PrArr^[i].PaNr=0) and
               ((KuNr=0) or (KuNr=GetKuNrFuerAuftrag(i,Data)))
              then begin ok:=true; KuNrTemp:=GetKuNrFuerAuftrag(i,Data); end;
      if ok
        then     // nun passende PA suchen oder neue PA vergeben
          begin
            LastPaNr:=0;
            for i:=1 to fFilesize(fFaktu)-1 do
              begin
                fSeek(fFaktu,i);
                fRead(fFaktu,FaSatz);
                if (FaSatz.KuNr=KuNrTemp) and             // dieser Kunde
                   (FaSatz.PiDat=Data.PiDat) and          // nur dieser Tag
                   (FaSatz.FaktuDat=0)          // noch nicht fakturiert oder alles
                  then LastPaNr:=FaSatz.PaNr;
              end;
            if (LastPaNr=0) and ok
              then    // kein passender, offener Tag gefunden für diesen Kunden
                begin
                  LastPaNr:=VerbrauchePaNr;
                  if LastPaNr>0
                    then FaktuAnlegen(LastPaNr,KuNrTemp,Data.PiDat)
                    else
                      begin
                        WinClr(gx('2559:kein Zugriff auf PA-Nummer'));
                        WinSet(gx('2560:Es kann z.Zt. keine PA-Nummer ermittelt werden.'));
                        WinSet(gx('2561:Wahrscheinlich befindet sich ein anderer PC in den Systemstammdaten.'));
                        WinShowIcon(0,2,i);
                      end;
                end;
            for i:=1 to MaxPruefAuftrag do
              if Data.PruefAuftrag[i].Art>0
                then
                  begin
                    if (PrArr^[i].PaNr=0) and (GetKuNrFuerAuftrag(i,Data)=KuNrTemp)
                      then
                        begin
                          sn:=PruefVz.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                          if NetLock(fPruef,sn,0)
                            then
                              begin
                                fSeek(fPruef,sn);
                                fRead(fPruef,PrArr^[i]);
                                PrArr^[i].PaNr:=LastPaNr;
                                fSeek(fPruef,sn);
                                fWrite(fPruef,PrArr^[i]);
                                NetUnlock(fPruef,sn,0);
                              end;
                        end;
                    st:=Stri(PrArr^[i].PaNr);
                    if Stl.IndexOf(st)=-1 then Stl.Add(st);  // falls neu, dann merken
                  end;
          end
        else                                // es ist nichts nachzutragen, aber
          if ((Data.Abgeschlossen=0) or alles) or
             (KuNr=0) or
             (Data.PIDat>=DatumVali(Datum)-10)  // oder noch nicht zu alt (7-10 Tage)
            then                             // noch nicht dicht: prüfen
              begin
                for i:=1 to MaxPruefAuftrag do
                  if Data.PruefAuftrag[i].Art>0
                    then
                      begin
                        st:=Stri(PrArr^[i].PaNr);
                        if Stl.IndexOf(st)=-1 then Stl.Add(st);  // falls neu, dann merken
                      end;
              end;
    end;
begin
  if MerkNode=nil then exit;
  st:=MerkNode.Text;
  Drucker:=TDru.Create();
  Drucker.Titel:=gx('2562:Prüfaufträge');
  Drucker.Reset(0);
  KuNr:=ValNr(Strip(st));  // nur belegt, falls auf Kunde geklickt wurde
  if MerkNode=TreeView.TopItem
    then KuNr:=-1;
  // 1. Klick auf Kunde ergibt eine Liste aller PAs, die noch nicht fakturiert wurden
  // 2. Klick auf Auftrag ergibt eine Liste aller PAs, die im Auftrag enthalten sind
  // 3. Klick auf PB ergibt nur den PA, in dem die PB steckt
  Stl:=TStringlist.Create;
  New(PrArr);
  Clear(PrArr^,Sizeof(PrArr^));
  if KuNr<>0
    then              // allgemein: alles neue ausdrucken
      begin
        ms:=TMemorystream.Create;
        ProbPiVz.GetSatznrListe(ms);
        ms.Position:=0;
        while ms.Position<ms.Size do
          begin
            ms.Read(sn,4);
            LoadProbe(sn,Data);
            if (KuNr=-1) or (Data.KundenNummer0=KuNr) or (Data.KundenNummer1=KuNr) or (Data.KundenNummer2=KuNr)
              then CheckEintrag(false);
          end;
        ms.Free;
        st:='';
      end;
  if Lefts(st,cxPBl)=cxPB
    then
      begin
        sn:=ProbPiVz.ReadStr(Copy(MerkNode.Parent.Text,cxPBl+1,10)); // zeigt auf PI
        LoadProbe(sn,Data);
        if Data.Abgeschlossen=0
          then st:=MerkNode.Parent.Text; // doch alles dieser Probe
      end;
  if Lefts(st,cxPIl)=cxPI
    then
      begin
        KuNr:=ValNr(MerkNode.Parent.Text);
        if KuNr=0 then KuNr:=ValNr(MerkNode.Parent.Parent.Text);
        sn:=ProbPiVz.ReadStr(Copy(st,cxPIl+1,10));
        LoadProbe(sn,Data);
        CheckEintrag(true);  // prüfe, ob etwas zu drucken dabei ist
        st:='';
      end;
  if Lefts(st,cxPBl)=cxPB
    then
      begin
        sn:=ProbPiVz.ReadStr(Copy(MerkNode.Parent.Text,cxPBl+1,10)); // zeigt auf PI
        LoadProbe(sn,Data);
        LoadPruefArr(Data,PrArr);
        j:=0;
        for i:=1 to MaxPruefAuftrag do
          if Data.PruefAuftrag[i].Art>0
            then
              if GetPiKey(Data.PruefAuftrag[i].PBDat,Data.PruefAuftrag[i].PBLfd)=Copy(st,cxPBl+1,10)
                then
                  if PrArr^[i].PaNr>0
                    then j:=PrArr^[i].PaNr;  // die PA-Nr dieser PB
        if j>0
          then    // wiederholter Druck ganz gezielt gewünscht, "den von dieser PB"
            begin
              st:=Stri(j);
              if Stl.IndexOf(st)=-1 then Stl.Add(st);  // falls neu, dann merken
             { sn:=FaktuVz.ReadInt(j);
              if sn>0
                then
                  begin
                    fSeek(fFaktu,sn);
                    fRead(fFaktu,FaSatz);
                    Data.PIDat:=FaSatz.PiDat;
                    DruckeProbenPruefauftrag(FaSatz.PaNr,2,Data,Drucker);  // neuen Pruefauftrag
                  end;}
            end;
      end;
  Dispose(PrArr);

  Stl.Sort;
  j:=0;
  // Speicher wird in TMain.OnEvalDB_Call freigegeben
  mEvalData:= TEvalData.Create;
  try
    for i:=0 to Stl.Count-1 do
     if ValNr(Stl[i])>0
     then
      begin
        sn:=FaktuVz.ReadInt(ValNr(Stl[i]));
        if sn>0
          then
            begin
              fSeek(fFaktu,sn);
              fRead(fFaktu,FaSatz);
              if (FaSatz.FaktuDat=0) or (KuNr=0) // direkte oder allgemeine Anwahl
                then
                  begin
                    if KuNr=0 then KuNr:=FaSatz.KuNr;
                    Data.PIDat:=FaSatz.PiDat;
                    Data.KundenNummer0:=KuNr;
                    sn:=Drucker.PrintPagenr;
                    if FaSatz.FaktuDat>0
                      then DruckeProbenPruefauftrag(FaSatz.PaNr,
                                                    KuNr,
                                                    2,
                                                    Data.PiDat,
                                                    Drucker,
                                                    nil,// TDoPA_BemerkungPrc
                                                    GetPIPA_Bemerkung,
                                                    nil, // TSaveProbenAnalysenListe
                                                    nil, // TProbenAnalysenListe
                                                    nil, // THoleProbenAnalysePA_BemerkungDB
                                                    nil, // TDoPruefauftragGedrucktAm
                                                    TPruefauftragModus.pamDruck
                                                    )   // nur alte
                      else DruckeProbenPruefauftrag(FaSatz.PaNr,
                                                    KuNr,
                                                    3,
                                                    Data.PiDat,
                                                    Drucker,
                                                    nil,// TDoPA_BemerkungPrc
                                                    GetPIPA_Bemerkung,
                                                    nil, // TSaveProbenAnalysenListe
                                                    nil, // TProbenAnalysenListe
                                                    nil, // THoleProbenAnalysePA_BemerkungDB
                                                    nil, // TDoPruefauftragGedrucktAm
                                                    TPruefauftragModus.pamDruck
                                                    );  // auch neue hinzufügen
                    if sn<>Drucker.PrintPagenr
                      then j:=j+1;   // nur zählen, falls gedruckt
                  end;
            end;
      end;

     if (mEvalData.PA_ProbenAnalyseListe.Count > 0)
     then PostMessage(Application.MainFormHandle,
                      cOnEvalDB_Call,
                      Integer(mEvalData),
                      Integer(cEvalDataFreeMem));
  finally
    //mEvalData.Free;
  end;

  if (j>0) and (Sender=FaktuPruefauftraege1)
    then
      begin
        WinClr(gx('2563:Faktu-Abschluss für die Prüfaufträge'));
        if j=1
          then st:=gx('2564:1 Prüfauftrag gefunden.')
          else st:=Stri(j)+gx('2565: Prüfaufträge gefunden.');
        WinSet(st);
        WinSet(gx('2566:Damit diese beim nächsten Suchvorgang nicht wieder erscheinen,'));
        WinSet(gx('2567:können die Fakturierungs-Datensätze nun abgeschlossen werden.'));
        WinSet(gx('2568:Sollen sie als "fakturiert" gekennzeichnet werden ?'));
        WinShowIcon(3,3,i);
        if i=0
          then
            begin
              for i:=0 to Stl.Count-1 do
                begin
                  sn:=FaktuVz.ReadInt(ValNr(Stl[i]));
                  if sn>0
                    then
                      begin
                        fSeek(fFaktu,sn);
                        fRead(fFaktu,FaSatz);
                        FaSatz.FaktuDat:=DatumVali(Datum);
                        fSeek(fFaktu,sn);
                        fWrite(fFaktu,FaSatz);
                      end;
                end;
            end;
      end;
  if Drucker.PrintPageNr>0
    then Drucker.Preview;
  Drucker.Free;
end;

procedure TProbeAuswahl.Run;
begin
  Anzeigeart:=1;
  AnzeigeRefresh(nil);
  Show;
  ActiveControl:=TreeView;
  MerkSelected:=0;
end;

procedure TProbeAuswahl.SatzAvEingabe(Pnr,Dat,Lfd:integer);
var Prg : TAvProbeEin;
begin
  if CheckZugriffT(66)=false then exit;
  Application.CreateForm(TAvProbeEin,Prg);
  Prg.Run(Pnr,Dat,Lfd);
end;

procedure TProbeAuswahl.SatzEingabe(Pnr,Dat,Lfd:integer; ArchivMonat:TMonatJahr;aStapelAbschlussPB: TStapelAbschlussPB = nil);
begin
  if CheckZugriffT(61)=false
  then exit;

  Trace('TProbeAuswahl.SatzEingabe --- Start');
  try
    if FProbenBegleitscheinScanModus
    then FProbeEin := TProbeEin.CreateProbeEin()
    else Application.CreateForm(TProbeEin,FProbeEin);

    FProbeEin.prpAuftragOhnePi := FAuftragOhnePi;
    FProbeEin.prpMsgWin := self.Handle;
    FProbeEin.Visible := false;
    FProbeEin.ParentHandle:=self.Handle;
    FProbeEin.Run(Pnr,
                  Dat,
                  Lfd,
                  ArchivMonat,
                  FProbenBegleitscheinScanModus
                  );
  finally
    Trace('TProbeAuswahl.SatzEingabe --- Ende');
  end;
end;

procedure TProbeAuswahl.SatzPvEingabe(Pnr,Dat,Lfd:integer);
var Prg : TPvProbeEin;
begin
  if CheckZugriffT(66)=false then exit;
  Application.CreateForm(TPvProbeEin,Prg);
  Prg.Run(Pnr,Dat,Lfd);
end;

procedure TProbeAuswahl.SaveSatz(sn:integer; var Satz:ProbenType);
begin
  if fProben=0 then exit;
  fSeek(fProben,sn);
  fWrite(fProben,Satz);
end;

procedure TProbeAuswahl.SchnellSuch(Such:string);
var i,sn,snr,KuNr,control : integer;
    mj : TMonatJahr;
    st : string;
    PiSatz : ProbenType;
    KuSatz : KundenType;
begin
  if CheckZugriffT(61)=false then exit;
  st:=Ups(NoBlank(Such));
  if (Lefts(st,cxPIl)=cxPI) and (CharInSet(st[cxPIl+1], ['0'..'9']))
    then
      begin
        calls.SuchPiEintrag(st,snr,mj);
        if snr=0
          then begin ZurInfo(Such+gx('2425: ist nicht vorhanden.')); exit; end;
        if mj=0
          then
            begin
              LoadProbe(snr,PiSatz);
              SatzEingabe(PiSatz.Kundennummer0,PiSatz.PiDat,PiSatz.PiLfd,0);  // im Offenen Speicher
            end
          else // suche rückwärts im Archiv
            begin
              LoadArProbe(snr,PiSatz);
              SatzEingabe(PiSatz.KundenNummer0,PiSatz.PiDat,PiSatz.PiLfd,mj);
            end;
        exit;
      end;
  if (Lefts(st,cxPBl)=cxPB) and (CharInSet(st[cxPBl+1], ['0'..'9']))
    then
      begin
        Delete(st,1,cxPBl);  // nur die Nummer behalten
        st:=GetPiKey(DatumVali(Copy(st,5,2)+'.'+Copy(st,3,2)+'.'+Copy(st,1,2)),Vali(Copy(st,7,4)));
        snr:=ProbPbVz.ReadStr(st);
        if snr>0
          then
            begin
              LoadProbe(snr,PiSatz);
              SatzEingabe(PiSatz.Kundennummer0,PiSatz.PiDat,PiSatz.PiLfd,0); // offen
            end
          else // suche rückwärts im Archiv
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
                          LoadArProbe(sn,PiSatz);
                          SatzEingabe(PiSatz.KundenNummer0,PiSatz.PiDat,PiSatz.PiLfd,mj-i);
                          exit;  // gefunden, Eingabe durchführen
                        end;
                  end;
              ZurInfo(Such+gx('2426: ist nicht vorhanden.'));
            end;
        exit;
      end;
  if CharInSet(st[1], ['0'..'9'])
    then
      begin
        KuNr:=ValNr(st);
        snr:=KundenNrVz.ReadInt(KuNr);
        if snr>0   // Korrektur, Kunde ist vorhanden
          then
            begin
              LoadKunde(snr,KuSatz);
              KundenEingabe(KuNr);
            end
          else
            begin
              WinClr(gx('2427:Kunde neu anlegen'));
              WinSet(gx('2428:Kunden-Nr. ')+Stri(KuNr)+gx('2429: exisitert noch nicht.'));
              WinSet(gx('2430:Neu anlegen ?'));
              WinShowIcon(3,3,control);
              if control=0 then KundenEingabe(KuNr);
            end;
        exit;
      end;

end;

procedure TProbeAuswahl.Schnellsuche1Click(Sender: TObject);
var st : string;
begin
  st:=InputBox(sx2(gx('2573:Schnellsuche per %1 oder %2'),cxPI,cxPB),
               sx2(gx('2574:Geben Sie die %1- oder %2-Nummer ein:'),cxPI,cxPB),'');
  if Length(st)>0
    then SchnellSuch(NoBlank(Ups(st)));
end;

procedure TProbeAuswahl.SchnellsucheperPA1Click(Sender: TObject);
                                                                   // neu ab 9.6.04
var i,j,h,PaNr,sn,control : integer;
    b : boolean;
    mj : TMonatJahr;
    st : string;
    Stl : TStringlist;
    ms : TMemorystream;
    PiSatz : ProbenType;
    KuSatz : KundenType;
    FaktuSatz : FaktuType;
    //PruefArr : PPruefArrayType;
begin
  st:=Ups(Strip(InputBox(sx1(gx('2659:Suche nach einer %1-Nummer'),cxPA),
                         sx1(gx('2660:Geben Sie die gesuchte %1-Nummer ein:'),cxPA),'')));
  if Lefts(st,cxPAl)=cxPA then Delete(st,1,cxPAl);
  PaNr:=Vali(st);
  if PaNr<=0 then exit;
  j:=FaktuVz.ReadInt(PaNr);
  if j=0
    then
      begin
        ZurInfo(sx2(gx('2661:Die %2-Nr. %1 existiert nicht.'),Stri(PaNr),cxPA));
        exit;
      end;
  fSeek(fFaktu,j);
  fRead(fFaktu,FaktuSatz);
  GetKunde(FaktuSatz.KuNr,KuSatz);
  ZurInfo(sx1(gx('2662:Die %1-Nr. gehört zum Kunden '),cxPA)+Stri(FaktuSatz.KuNr)+' '+Strip(KuSatz.KKuerzel)+' '+
          sx1(gx('2663:und wurde am %1 erstellt.'),DatumStri(FaktuSatz.PiDat)));
  Cursor:=crHourglass;
  Application.ProcessMessages;
  //New(PruefArr);
  //Clear(PruefArr^,Sizeof(PruefArr^));
  Stl:=TStringlist.Create;
  try
    ms:=TMemoryStream.Create;
    try
      st:=GetProbenKey(FaktuSatz.KuNr,FaktuSatz.PiDat,0);    // 8+6+4
      ProbenVz.GetTeilSatznrListe(st,8+6,ms);
      for h:=0 to (ms.Size div 4)-1 do
        begin
          ms.Position:=h*4;
          ms.Read(sn,4);
          LoadProbe(sn,PiSatz);
          b:=false;
          for i:=1 to MaxPruefAuftrag do
            if PiSatz.PruefAuftrag[i].PaNr=PaNr then b:=true;
          if b
            then Stl.Add('000:'+Stri(sn));    // ist dabei, lfd. Daten
        end;
      mj:=GetMjAusDat(FaktuSatz.PiDat);
      OpenArchiv(mj);
      ArProbenVz.GetTeilSatznrListe(st,8+6,ms);
      for h:=0 to (ms.Size div 4)-1 do
        begin
          ms.Position:=h*4;
          ms.Read(sn,4);
          LoadArProbe(sn,PiSatz);
          b:=false;
          for i:=1 to MaxPruefAuftrag do
            if PiSatz.PruefAuftrag[i].PaNr=PaNr then b:=true;
          if b
            then Stl.Add(Rights('000'+Stri(mj),3)+':'+Stri(sn));    // ist dabei, Archiv
        end;
    finally
      ms.Free;
      Cursor:=crDefault;
    end;

    WinClr(cxPA+gx('2664:-Nummer ')+Stri(PaNr)+gx('2665: gefunden'));
    WinSet(sx2(gx('2666:Es wurden %1 %2-Datensätze gefunden.'),Stri(Stl.Count),cxPI));
    for i:=0 to Min(10,Stl.Count-1) do
      begin
        st:=Stl[i];
        mj:=Vali(Copy(st,1,3));
        sn:=Vali(Copy(st,5,6));
        if mj=0
          then LoadProbe(sn,PiSatz)
          else
            begin
              OpenArchiv(mj);
              LoadArProbe(sn,PiSatz);
            end;
        WinSet('  '+cxPI+GetPiKey(PiSatz.PiDat,PiSatz.PiLfd)+'  '+Strip(PiSatz.Produkt)+' '+Strip(PiSatz.Charge1));
      end;
    WinSet(gx('2667:Sollen sie geöffnet werden ?'));
    if Stl.Count=0
      then begin ZurInfo(gx('2668:Es ist kein Datensatz zu finden.')); control:=1; end
      else
    if Stl.Count=1
      then control:=0                 // nicht fragen, öffnen
      else WinShowIcon(3,3,control);  // bei mehr als 1 abfragen
    if control=0
      then
        for i:=0 to Min(20,Stl.Count-1) do
          begin
            st:=Stl[i];
            mj:=Vali(Copy(st,1,3));
            sn:=Vali(Copy(st,5,6));
            if mj=0
              then LoadProbe(sn,PiSatz)
              else
                begin
                  OpenArchiv(mj);
                  LoadArProbe(sn,PiSatz);
                end;
            SatzEingabe(PiSatz.Kundennummer0,PiSatz.PiDat,PiSatz.PiLfd,mj); // je nach Abschluss lfd oder Archiv
          end;
  finally
    Stl.Free;
  end;
end;

procedure TProbeAuswahl.SpeedButton1Click(Sender: TObject);
var k : integer;
    st : string;
    Drucker : TDru;
    MerkPbStl : TStringlist;
    Info : TInfoTextanzeige;
    Abbruch: Boolean;
begin
  if CheckZugriffT(72)=false then exit;
  Fix.Load;
  ErneutAnzeigen:=false;
  Panel1.Color:=clLime;
  Panel1.Color:=clBtnFace;
  TStapelAbschlussPB.DoScan(PB_Abschluss);
  ActiveControl:=TreeView;
end;

procedure TProbeAuswahl.StartPbeingabe(var st: string; aStapelAbschlussPB: TStapelAbschlussPB = nil);
var i,sn,PiDat,PiLfd,Ulfd : integer;
    mj : TMonatJahr;
    PSatz : PruefType;
    Prg : TPruefEinzel;
    PrSatz: PruefType;
    Kusatz: KundenType;
    Abbruch : Boolean;
begin
  PiDat:=ScanDatumToDatum(Vali(Copy(st,2,4)));
  PiLfd:=Vali(Copy(st,6,4));
  ULfd :=Vali(Copy(st,10,2));
  st:=GetPiKey(PiDat,PiLfd); // daraus normalen PI-Schlüssel erzeugen
  sn:=ProbPiVz.ReadStr(st);  // 10-stell. PI-Schlüssel
  if sn>0
    then
      begin
        LoadProbe(sn,Data);
//MD 29.11.2013 Beginn
//Hier die Abfrage einbauen, ob ein Kunden gesperrt ist
        GetKunde(data.KundenNummer0,KuSatz);
        if KuSatz.Sperrflag=1         // 1=gesperrter 2=vorläufiger Kunde wird nicht erfasst
          then
            begin
              WinClr(gx('5376:Probe für gesperrten Kunden'));
              WinSet(sx1(gx('5377:Der Kunde %1 ist z.Zt. gesperrt.'),Strip(KuSatz.KKuerzel)));
              WinSet(gx('5461:Soll die Erfassung dennoch durchgeführt werden ?'));
              WinShowIcon(3,3,i);
              if i<>0
                then
                  begin
//                        Close;
//                        exit;
                    Abbruch:= True;
                  end;
            end;

        if not Abbruch then
          begin
//MD 29.11.2013 Ende

            if (Ulfd>0) and (Ulfd<=MaxPruefAuftrag) and (sn>0)
              then
                begin
                  //PbAnlegen(Data.PiDat,Data.PiLfd);  // falls der Datensatz noch nicht ex.
                  for i := 1 to MaxPruefAuftrag do
                    begin
                      if Data.PruefAuftrag[i].Art > 0
                        then
                          begin
                            getPruefung(Data.PIDat,Data.PILfd,i,PrSatz);
                            GetBestGrenzen(Data.PruefAuftrag[i].Art, PrSatz, False);
                            sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,i));
                            fSeek(fPruef,sn);
                            fWrite(fPruef,PrSatz);
                          end;
                    end;

                  FProbeEin := nil;
                  try
                    //FProbeEin wird eventuell in SatzEingabe instanziert.
                    SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,0,aStapelAbschlussPB); // ab 26.05.05
                    sn:=PruefVZ.ReadStr(GetPruefKey(Data.PiDat,Data.PiLfd,Ulfd));
                    if sn>0 then
                    begin
                      fSeek(fPruef,sn);
                      fRead(fPruef,PSatz);
                      Application.CreateForm(TPruefEinzel,Prg);
                      try
                        Prg.Ulfd:=Ulfd;
                        Prg.Data:=Data;
                        Prg.PSatz:=PSatz;
                        Prg.Run(FProbenBegleitscheinScanModus);
                      finally
                        if FProbenBegleitscheinScanModus then
                          Prg.Close;
                      end;

                      if not FProbenBegleitscheinScanModus then
                      begin
                        FormActivate(nil);
                        AutoScan:=true;    // ruft anschließend diese Funktion wieder auf
                      end;
                      st:='';
                    end;
                  finally
                    if FProbenBegleitscheinScanModus then
                    begin
                      if Assigned(FProbeEin) then
                        FProbeEin.Close;
                      AutoScan:=false;
                    end;
                  end;//finally
                end;
          end                                                               //MD 29.11.2013
      end
    else
      begin
        mj:=GetMJ(Vali(Copy(st,3,2)),2000+Vali(Copy(st,1,2)));
        for i:=0 to 11 do      // max 1 Jahr rückwärts durchsuchen
           if ArchivExists(mj-i)
             then
               begin
                 OpenArchiv(mj-i);
                 sn:=ArProbPiVz.ReadStr(st);
                 if sn>0
                   then
                     begin
                       // MS 14.11.2017 Beginn
                       if FProbenBegleitscheinScanModus then
                       begin
                       // MS 01.12.2017
                       // Laut Frau Küstner soll beim Abschluss per Scanner nur die Fehlermeldungen erscheinen, die ein LOCK betreffen.
                       // aStapelAbschlussPB.addMessage(Format('PI-Nr: "%s" -- ist schon abgeschlossen!',[st]),TInfoTyp.Error);
                         exit;
                       end;
                       // MS 14.11.2017 Ende

                       LoadArProbe(sn,Data);
                       SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,mj-i); // im Archivmonat öffnen
                       exit;  // gefunden, Eingabe durchführen
                     end;
               end;
         // MS 01.12.2017
         // Laut Frau Küstner soll beim Abschluss per Scanner nur die Fehlermeldungen erscheinen, die ein LOCK betreffen.
         // aStapelAbschlussPB.addMessage(Format('PI-Nr: "%s" -- ist schon abgeschlossen!',[st]),TInfoTyp.Error);
         // VORHER
//         if FProbenBegleitscheinScanModus then
//           aStapelAbschlussPB.addMessage(Format('PI-Nr: "%s" -- Diese Nummer existiert nicht!',[st]),TInfoTyp.Error)
//         else if notFProbenBegleitscheinScanModus then
//            ZurInfo(sx1(gx('2686:Diese %1-Nummer existiert nicht!  '),cxPI)+cxPI+st);
         // NACHHER
         if not FProbenBegleitscheinScanModus then
            ZurInfo(sx1(gx('2686:Diese %1-Nummer existiert nicht!  '),cxPI)+cxPI+st);
      end;
end;

procedure TProbeAuswahl.Status1Click(Sender: TObject);
var i,control,z, mSeite : integer;
    mj : TMonatJahr;
    st,sh : string;
    PSatz : ProbenType;
    PrSatz : PruefType;
    AnSatz : AnalyseType;
    Drucker : TDru;
    MerkAr : array [0..MaxPruefAuftrag] of integer;
begin
  if MerkNode=nil then SuchSelected(nil);
  if Integer(MerkNode.Data)<=0 then exit;
  if Copy(MerkNode.Text,1,cxPBl)=cxPB
    then MerkNode:=MerkNode.Parent;   // von PB auf PI gehen
  if Copy(MerkNode.Text,1,cxPIl)<>cxPI then exit;
  calls.SuchPiEintrag(MerkNode.Text,snr,mj);
  if mj=0
    then LoadProbe(snr,PSatz)    // lfd
    else LoadArProbe(snr,PSatz); // Archiv
  WinClr(gx('2575:Status der Probe ')+Copy(MerkNode.Text,1,11));
  WinSet(gx('2576:Infos zu ')+Strip(PSatz.Charge1)+' '+Strip(PSatz.Charge2));
  WinSet(gx('2577:Probeneingang : ')+DatumStri(PSatz.ProbenEingang)+gx('2578:, erfasst von "')+Stri(PSatz.ErfassKz)+'"');
  z:=0;
  mSeite := 1;
  for i:=1 to MaxPruefAuftrag do
    if PSatz.PruefAuftrag[i].Art>0
      then
        begin
          GetAnalyseart(PSatz.PruefAuftrag[i].Art,Ansatz);
          case PSatz.PruefAuftrag[i].PruefErgebnis of
            0 : sh:=gx('2579:offen');
            1 : sh:='ok';
            2 : sh:=gx('2580:k.B.');
            3 : sh:=gx('2581:Beanstandung');
            4 : sh:=gx('2582:deaktiviert');
            else sh:='?';
          end;
          WinSet(gx('2583:Analyse : ')+Strip(AnSatz.Kurztext)+' = '+sh);
          GetPruefung(PSatz.PiDat,PSatz.PiLfd,i,PrSatz);
          if PrSatz.Beginn.Dat=0
            then st:='- - -'
            else st:=DatumStri(PrSatz.Beginn.Dat)+gx('2584: um ')+ZeitStri(PrSatz.Beginn.Zeit);
          WinSet(gx('2585:  gestartet : ')+st);
          if PrSatz.Ende.Dat>0
            then st:=DatumStri(PrSatz.Ende.Dat)+gx('2586: um ')+ZeitStri(PrSatz.Ende.Zeit)
            else st:=gx('2587:läuft noch, Dauer ca. ')+ZeitStri(AnSatz.UntersuchungsDauer);
          if PrSatz.Beginn.Dat>0
            then WinSet(gx('2588:  beendet  : ')+st);
          if PSatz.PruefAuftrag[i].PBDat>0
            then
              begin
                WinSet(gx('2589:  Der Prüfbericht hat die Nummer ')+cxPB+
                       GetPiKey(PSatz.PruefAuftrag[i].PBDat,PSatz.PruefAuftrag[i].PBLfd));
                z:=z+1; MerkAr[z]:=i;
              end;
        end;
  if z>0
    then
      begin
        WinSet(gx('2590:Prüfberichte nochmals drucken ?'));
        WinShowIcon(3,3,control);
        if control=0
          then
            begin
              Drucker:=TDru.Create();
              Drucker.Titel:=gx('2591:Prüfberichte');
              for i:=1 to z do
                begin
                  GetPruefung(PSatz.PiDat,PSatz.PiLfd,MerkAr[i],PrSatz);
                  GetAnalyseart(PSatz.PruefAuftrag[MerkAr[i]].Art,AnSatz);
                  //MS 28.03.2018
                  //Die Methode "DruckePruefBericht" wird mit einem zusätzlichen Parameter für Sprachen aufgerufen. (Hier nil)
                  DruckePruefbericht(true,false,0,PSatz,PrSatz,AnSatz,Drucker,true,nil,mSeite);
                end;
              Drucker.Preview;
              Drucker.Free;
            end;
      end
    else WinShowIcon(0,1,control);
end;

function TProbeAuswahl.SuchSelected(Sender: TObject): Integer;
begin
  MerkNode:=TreeView.Selected;
  Result:=integer(MerkNode.Data);
end;

procedure TProbeAuswahl.TreeViewClick(Sender: TObject);
var j : integer;
    mj : TMonatJahr;
    n : TTreeNode;
    sh : string;
begin
  Trace('TProbeAuswahl.TreeViewClick --- Start');
  try
    if (Sender=Aendern) or (Sender=PruefErfassen)
    then begin
      if MerkSelected=0
      then j:=SuchSelected(nil)
      else j:=MerkSelected;      // in Popup gemerkten Wert holen
    end
    else j:=SuchSelected(nil);

    MerkSelected:=0;

    if j>0
      then
        begin
          if (Copy(MerkNode.Text,1,cxPVl)=cxPV)  // 05.05.2010
            then
              begin
                sh:=MerkNode.Text;
                sh:=Copy(sh,cxPVl+1,10); // 10 Stellen hinter PV
                j:=PvProbPiVz.ReadStr(sh);
                LoadPvProbe(j,Data);
                if j>0
                  then SatzPvEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd)
                  else ZurInfo('Der Datensatz '+cxPV+sh+' existiert nicht mehr.');
              end
            else
              begin
                n:=MerkNode;
                if (Copy(n.Text,1,cxPBl)=cxPB) and (Anzeigeart<>3)
                  then
                    begin
                      n:=n.Parent;
                      //j:=Integer(n.Data);
                    end;
                sh:=n.Text;
                sh:=Copy(sh,cxPIl+1,10); // 10 Stellen hinter PI
                if Valr(sh)=0
                  then Clear(Data,Sizeof(Data))
                  else
                    if SuchPiEintrag(sh,j,mj)  // suche aus Textbaustein (ohne cxPI) die Satznr und Archivmonat
                      then
                        Trace('TProbeAuswahl.TreeViewClick --- LoadSatz/LoadArProbe --- Start');
                        try
                          if mj=0
                            then LoadSatz(j,Data)
                            else LoadArProbe(j,Data);
                        finally
                          Trace('TProbeAuswahl.TreeViewClick --- LoadSatz/LoadArProbe --- Ende');
                        end;
                if Data.PIDat>0
                  then SatzEingabe(Data.KundenNummer0,Data.PiDat,Data.PiLfd,mj)
                  else ZurInfo('Der Datensatz '+cxPI+sh+' existiert nicht mehr.');
              end;
        end
      else
        begin
          if j=-1 then NeuEingabe(0);  // "Neuer Datensatz" ausgewählt
          if (j=-4) or (j=-5)
            then
              begin
                if Sender=Aendern
                  then Kundeneingabe(ValNr(MerkNode.Text)); // Ku ändern
                if Sender=NeueProbe
                  then NeuEingabe(ValNr(MerkNode.Text));    // Neu für Ku...
              end;
          if j=-8
            then NeuPruefbericht(0,0);
        end;
  finally
    Trace('TProbeAuswahl.TreeViewClick --- Ende');
  end;
end;

procedure TProbeAuswahl.TreeViewCollapsing(Sender: TObject; Node: TTreeNode; var AllowCollapse: Boolean);
begin
  AllowCollapse:=true;
  if not(Anzeigeart in [0,1]) then exit;
  case Integer(Node.Data) of
   -4 : begin                          // verringert die Zahl der Knoten
          TreeView.Items.BeginUpdate;
          Node.DeleteChildren;
          TreeView.Items.AddChildObjectFirst(Node,gx('2514:<abgeschlossene Proben>'),Ptr(-10));
          TreeView.Items.EndUpdate;
        end;
  end;
end;

procedure TProbeAuswahl.TreeViewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  MerkSelected:=SuchSelected(Sender);
  Aendern.Enabled:=MerkSelected<>0;
  Loeschen.Enabled:=MerkSelected>0;
  Handled:=false;
  ProbenAbschluss1.Default:=Copy(MerkNode.Text,1,cxPIl)=cxPI;
  PruefErfassen.Default:=Copy(MerkNode.Text,1,cxPBl)=cxPB;
  NeueProbe.Default:=ValNr(MerkNode.Text)>0;
end;

procedure TProbeAuswahl.TreeViewCustomDrawItem(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; var DefaultDraw: Boolean);
//var st : shortstring;
//    uColor : integer;
begin
  DefaultDraw:=true;
{  st:=Node.Text;
  if Pos(Copy(st,1,1),'0123456789')>0
    then
      begin
        //Treeview.Canvas.Brush.Color:=clYellow;
        if cdsSelected in State
          then
            begin
              Treeview.Canvas.Font.Color:=clWhite;
              Treeview.Canvas.Brush.Color:=clMaroon;
            end
          else Treeview.Canvas.Font.Color:=clMaroon;
        Treeview.Canvas.Font.Style:=[];
      end
    else
  if Copy(st,1,2)='PI'
    then
      begin
        //Treeview.Canvas.Brush.Color:=clYellow;
        if cdsSelected in State
          then
            begin
              Treeview.Canvas.Font.Color:=clYellow;
              Treeview.Canvas.Brush.Color:=clBlue;
            end
          else Treeview.Canvas.Font.Color:=clBlue;
        //Treeview.Canvas.Font.Style:=[fsBold];
      end
    else
  if Copy(st,1,2)='PB'
    then
      begin
        //Treeview.Canvas.Brush.Color:=clYellow;
        uColor:=clGray;
        if Rights(st,4)='k.B.' then uColor:=clOlive else
        if Rights(st,2)='ok' then uColor:=clGreen else
        if Rights(st,12)='Beanstandung' then uColor:=clRed;
        if cdsSelected in State
          then
            begin
              Treeview.Canvas.Font.Color:=clYellow;
              Treeview.Canvas.Brush.Color:=uColor;
            end
          else Treeview.Canvas.Font.Color:=uColor;
        //Treeview.Canvas.Font.Style:=[fsBold];
      end; {}
end;

procedure TProbeAuswahl.TreeViewExpanding(Sender: TObject; Node: TTreeNode; var AllowExpansion: Boolean);
var i,snr,KuNr : integer;
    found : boolean;
    mj,VonMj : TMonatJahr;
    st,sh,sp : astring;
    n2,n3,npv : TTreeNode;
    AnSatz : AnalyseType;
    Data : ProbenType;
    shLabor : astring;                                                          //XF 16.06.2014
begin
  AllowExpansion:=true;
  if not(Anzeigeart in [0,1]) then exit;
  if (Integer(Node.Data)>0) and (Lefts(Node.Text,cxPIl)=cxPI)
    then
      begin
        n2:=Node.Parent;
        st:=n2.Text;
        if Copy(st,1,1)='-'
          then
            begin
              st:=Copy(st,2,7); if Rights(st,1)='-' then st:=Copy(st,1,Length(st)-1);
              mj:=GetMonatJahr(st);
              if ArchivExists(mj)=false then exit; // dieses Archiv gibt es nicht
              OpenArchiv(mj);
              if fArProben=0 then exit; // dürfte nicht auftreten
              i:=ArProbPiVz.ReadStr(Copy(Node.Text,3,10));
              LoadArProbe(i,Data);
            end
          else
            begin
              i:=ProbPiVz.ReadStr(Copy(Node.Text,3,10));
              LoadProbe(i,Data);
            end;

        TreeView.Items.BeginUpdate;
        Node.DeleteChildren;
        //TreeView.Items.AddChildObjectFirst(node,cxPB+GetPiKey(PBDat,PBLfd)+' : '+sh,Ptr(i));
        n3:=node;
                      for i:=MaxPruefAuftrag downto 1 do
                        with Data.PruefAuftrag[i] do
                         if Art>0
                          then
                            if PBDat>0
                             then
                              begin
                                //XF 16.06.2014 Beginn
                                case StatusLabor of
                                  1 : shLabor := ' ('+gx('5730:Im Labor')+')';
                                  2 : shLabor := ' ('+gx('5733:Aus Lab.')+')';
                                  else shLabor := '';
                                end;
                                //XF 16.06.2014 Ende
                                case PruefErgebnis of
                                  //0 : sh:=gx('2488:offen');                   //XF 16.06.2014
                                  0 : sh:=(gx('2488:offen')+shLabor);
                                  1 : sh:='ok';
                                  2 : sh:=gx('2489:k.B.');
                                  3 : sh:=gx('2490:Beanstandung');
                                  4 : sh:=gx('2491:deaktiviert');
                                  else sh:='?';
                                end;
                                GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
                                sh:=Strip(AnSatz.KurzText)+': '+sh;
                                if Abgesendet=0
                                  then sh:=sh+gx('2492: (noch nicht abgesendet)');
                                TreeView.Items.AddChildObjectFirst(n3,cxPB+GetPiKey(PBDat,PBLfd)+' : '+sh,Ptr(i));
                              end
                             else
                              begin
                                //XF 16.06.2014 Beginn
                                case StatusLabor of
                                  1 : shLabor := ' ('+gx('5730:Im Labor')+')';
                                  2 : shLabor := ' ('+gx('5733:Aus Lab.')+')';
                                  else shLabor := '';
                                end;
                                //XF 16.06.2014 Ende
                                case PruefErgebnis of
                                  //0 : sh:=gx('2493:offen');                   //XF 16.06.2014
                                  0 : sh:=(gx('2493:offen')+shLabor);
                                  1 : sh:='ok';
                                  2 : sh:=gx('2494:k.B.');
                                  3 : sh:=gx('2495:Beanstandung');
                                  4 : sh:=gx('2496:deaktiviert');
                                  else sh:='?';
                                end;
                                GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
                                sh:=cxPB+gx('2497:-offen- : ')+Strip(AnSatz.KurzText)+': '+sh;
                                if PruefErgebnis in [1..3]
                                  then sh:=sh+gx('2498:, Bericht drucken!');
                                TreeView.Items.AddChildObjectFirst(n3,sh,Ptr(i));
                              end;

        TreeView.Items.EndUpdate;
        exit;
      end;
  case Integer(Node.Data) of
   -4 : begin   // ein Kunde wird geöffnet und partiell dargestellt, ohne PBs, ohne abgeschlossen
          KuNr:=ValNr(Node.Text);
          if KuNr=0 then exit;
          TreeView.Items.BeginUpdate;
          Node.DeleteChildren;
          st:=GetProbenKey(KuNr,0,0);
          PvProbenVz.SearchStr(st,snr,found);
          if Vali(Copy(st,1,8))=KuNr
            then
              begin
                npv:=TreeView.Items.AddChildObjectFirst(Node,'<'+cxPV+'>',Ptr(-11)); // Spezieller Knoten
                if npv<>nil
                  then TreeView.Items.AddChildObjectFirst(npv,'PVs',Ptr(0)); //## leerer Unterknoten
              end;
          n2:=TreeView.Items.AddChildObjectFirst(Node,gx('2500:<abgeschlossene Proben>'),Ptr(-10)); // Spezieller Knoten
          st:=GetProbenKey(KuNr,0,0);
          ProbenVz.SearchStr(st,snr,found);
          while found do
              begin
                if Vali(Copy(st,1,8))=KuNr
                  then
                    begin
                      LoadProbe(snr,Data);
                      sp:=Lefts(Strip(Data.Charge1)+' '+Strip(Data.Charge2),60);
                      sp:=Strip(sp);
                      if Data.Gesamtergebnis>0
                        then
                          begin
                            sh:='';
                            case Data.Gesamtergebnis of
                             1 : sh:=gx('2501: ok');
                             2 : sh:=gx('2502: k.B.');
                             3 : sh:=gx('2503: NICHT OK');
                            end;
                            if Data.Abgeschlossen=0
                              then n3:=Node
                              else
                                begin
                                  trace('PI'+GetPiKey(Data.PiDat,Data.PiLfd)+' ist abgeschlossen');
                                  DeleteDatensatz(fProben,snr);
                                  n3:=nil; //n2;  // wirklich alles fertig, jetzt später anzeigen
                                end;
                            if n3<>nil
                             then
                              n3:=TreeView.Items.AddChildObjectFirst(n3,cxPI+GetPiKey(Data.PiDat,Data.PiLfd)+sh+' '+sp,Ptr(snr));
                          end
                        else
                          begin
                            n3:=TreeView.Items.AddChildObjectFirst(Node,cxPI+GetPiKey(Data.PiDat,Data.PiLfd)+' '+sp,Ptr(snr));
                          end;
                      if n3<>nil
                       then TreeView.Items.AddChildObjectFirst(n3,'PBs',Ptr(0));  //## neu einfügen

                     {for i:=MaxPruefAuftrag downto 1 do
                        with Data.PruefAuftrag[i] do
                         if Art>0
                          then
                            if PBDat>0
                             then
                              begin
                                case PruefErgebnis of
                                  0 : sh:='offen';
                                  1 : sh:='ok';
                                  2 : sh:='k.B.';
                                  3 : sh:='Beanstandung';
                                  4 : sh:='deaktiviert';
                                  else sh:='?';
                                end;
                                GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
                                sh:=Strip(AnSatz.KurzText)+': '+sh;
                                if Abgesendet=0
                                  then sh:=sh+' (noch nicht abgesendet)';
                                TreeView.Items.AddChildObjectFirst(n3,cxPB+GetPiKey(PBDat,PBLfd)+' : '+sh,Ptr(i));
                              end
                             else
                              begin
                                case PruefErgebnis of
                                  0 : sh:='offen';
                                  1 : sh:='ok';
                                  2 : sh:='k.B.';
                                  3 : sh:='Beanstandung';
                                  4 : sh:='deaktiviert';
                                  else sh:='?';
                                end;
                                GetAnalyseart(Data.PruefAuftrag[i].Art,AnSatz);
                                sh:='PB-offen- : '+Strip(AnSatz.KurzText)+': '+sh;
                                if PruefErgebnis in [1..3]
                                  then sh:=sh+', Bericht drucken!';
                                TreeView.Items.AddChildObjectFirst(n3,sh,Ptr(i));
                              end;  }
                      ProbenVz.NextStr(st,snr,found);
                    end
                  else found:=false;  // Abbruch dieser Schleife
              end;
          TreeView.Items.AddChildObjectFirst(n2,'PIs',Ptr(0));  //## weitere aufrufbar
          TreeView.Items.EndUpdate;
        end;
   -10: begin             // von einem Kunden die abgeschlossenen Proben nachholen 14.02.05
          if Node.Text<>gx('2504:<abgeschlossene Proben>')
            then exit;  // falscher Zugriff
          KuNr:=ValNr(Node.Parent.Text);
          if KuNr=0 then exit;
          TreeView.Items.BeginUpdate;
          Node.DeleteChildren;
          n2:=Node;
          mj:=GetMJ(Vali(Copy(Datum,4,2)),Vali(Copy(Datum,7,4)));
          VonMj:=GetMJ(1,GetJahr(mj)-1);
          if VonMj<Getmj(1,2011) then VonMj:=Getmj(1,2011);
          for i:=VonMj to mj do
            begin
              n3:=TreeView.Items.AddChildObjectFirst(n2,'-'+Strip(GiveMonatStr(i))+'-',Ptr(-12)); // spezieller Knoten
              TreeView.Items.AddChildObjectFirst(n3,'aPIs',Ptr(0));  //##
            end;
          TreeView.Items.EndUpdate;
        end;
   -12: begin       // von einem Kunden in einem Archivmonat die abgeschlossenen Proben nachholen
          if Copy(Node.Text,1,1)<>'-'
            then exit;  // falscher Zugriff
          Node.DeleteChildren;
          n2:=Node.Parent;
          KuNr:=ValNr(n2.Parent.Text);
          if KuNr=0 then exit;
          st:=Copy(Node.Text,2,7); if Rights(st,1)='-' then st:=Copy(st,1,Length(st)-1);
          mj:=GetMonatJahr(st);
          if ArchivExists(mj)=false then exit; // dieses Archiv gibt es nicht
          OpenArchiv(mj);
          if fArProben=0 then exit; // dürfte nicht auftreten
          n2:=Node;
          st:=GetProbenKey(KuNr,0,0);  // nur nach diesem Schlüssel suchen, aufsteigend
          ArProbenVz.SearchStr(st,snr,found);
          while found do
              begin
                if Vali(Copy(st,1,8))=KuNr
                  then
                    begin
                      ReadDatenSatz(fArProben,snr,Data);
                      sp:=Lefts(Strip(Data.Charge1)+' '+Strip(Data.Charge2),60);
                      sp:=Strip(sp);
                      if {(Data.Gesamtergebnis>=0) and} (Data.Abgeschlossen>0)
                        then   // wirklich alles fertig
                          begin
                            sh:='';
                            case Data.Gesamtergebnis of
                             1 : sh:=gx('2505: ok');
                             2 : sh:=gx('2506: k.B.');
                             3 : sh:=gx('2507: NICHT OK');
                             else sh:='error: open';
                            end;
                            n3:=TreeView.Items.AddChildObjectFirst(n2,cxPI+GetPiKey(Data.PiDat,Data.PiLfd)+sh+' '+sp,Ptr(snr));
                            TreeView.Items.AddChildObjectFirst(n3,'PBs',Ptr(0)); //##
                          end;
                      ArProbenVz.NextStr(st,snr,found);
                    end
                  else found:=false;  // Abbruch dieser Schleife
              end;
          TreeView.Items.EndUpdate;
        end;
   -11: begin             // von einem Kunden die PVs nachholen 05.05.2010
          if Node.Text<>'<'+cxPV+'>'
            then exit;  // falscher Zugriff
          KuNr:=ValNr(Node.Parent.Text);
          if KuNr=0 then exit;
          TreeView.Items.BeginUpdate;
          Node.DeleteChildren;
          n2:=Node;
          st:=GetProbenKey(KuNr,0,0);
          PvProbenVz.SearchStr(st,snr,found);
          while found do
              begin
                if Vali(Copy(st,1,8))=KuNr
                  then
                    begin
                      LoadPvProbe(snr,Data);
                      sp:=Lefts(Strip(Data.Charge1)+' '+Strip(Data.Charge2),60);
                      sp:=Strip(sp);
                      TreeView.Items.AddChildObjectFirst(n2,cxPV+GetPiKey(Data.PiDat,Data.PiLfd)+' '+sp,Ptr(snr));
                      PvProbenVz.NextStr(st,snr,found);
                    end
                  else found:=false;  // Abbruch dieser Schleife
              end;
          TreeView.Items.EndUpdate;
        end;
   -6,
   -7 : begin   // falls abgeschlossene oder archivierte Proben geöffnet werden
          n2:=Node.Parent;
          KuNr:=ValNr(n2.Text);
          if KuNr=0 then exit;
          TreeView.Items.BeginUpdate;
          Node.DeleteChildren;
          st:=GetProbenKey(KuNr,0,0);
          ProbenVz.SearchStr(st,snr,found);
          while found do
              begin
                if Vali(Copy(st,1,8))=KuNr
                  then
                    begin
                      LoadProbe(snr,Data);
                      sp:=Strip(Data.Charge1)+' '+Strip(Data.Charge2);
                      sp:=Strip(sp);
                      if (Data.Gesamtergebnis>0) //or (Integer(Node.Data)=-7)
                       then
                       begin
                        n3:=TreeView.Items.AddChildObjectFirst(Node,cxPI+GetPiKey(Data.PiDat,Data.PiLfd)+' '+sp,Ptr(snr));
                        for i:=1 to MaxPruefAuftrag do
                         with Data.PruefAuftrag[i] do
                          if PBDat>0
                            then
                              begin
                                //XF 16.06.2014 Beginn
                                case StatusLabor of
                                  1 : shLabor := ' ('+gx('5730:Im Labor')+')';
                                  2 : shLabor := ' ('+gx('5733:Aus Lab.')+')';
                                  else shLabor := '';
                                end;
                                //XF 16.06.2014 Ende
                                case PruefErgebnis of
                                  //0 : sh:=gx('2510:offen');                   //XF 16.06.2014
                                  0 : sh:=(gx('2510:offen')+shLabor);
                                  1 : sh:='ok';
                                  2 : sh:=gx('2511:k.B.');
                                  3 : sh:=gx('2512:Beanstandung');
                                  4 : sh:=gx('2513:deaktiviert');
                                  else sh:='?';
                                end;
                                TreeView.Items.AddChildObjectFirst(n3,cxPB+GetPiKey(PBDat,PBLfd)+' : '+sh,Ptr(snr));
                              end;
                       end;
                      ProbenVz.NextStr(st,snr,found);
                    end
                  else found:=false;  // Abbruch dieser Schleife
              end;
          TreeView.Items.EndUpdate;
        end;
  end;
end;

procedure TProbeAuswahl.WMSteuerung(var iMessage: TWMChar);
var n,n1 : TTreeNode;
    KuNr : integer;
begin
  if iMessage.CharCode = 20  // Schließen dieses Zweiges, da der Inhalt der Verweise nicht mehr stimmt
    then
      begin
        if Anzeigeart>1 then exit; // nur bei hierarchischer Darstellung möglich
        KuNr:=iMessage.KeyData;
        n:=MerkNode;
        if n<>nil
          then
            begin
              if Copy(n.Text,1,cxPBl)=cxPB then n:=n.Parent;
              if Copy(n.Text,1,cxPIl)=cxPI then n:=n.Parent;
              if Copy(n.Text,1,1)='-'
                then
                  begin
                    n1:=n;
                    n:=n.Parent;
                    n:=n.Parent; // auf KuNr
                    if ValNr(n.Text)=KuNr
                      then begin n1.Collapse(true); exit; end;
                  end;
              if ValNr(n.Text)=KuNr
                then begin n.Collapse(true); exit; end;
              n:=TreeView.Items.GetFirstNode;
              if n<>nil then n:=n.getFirstChild;
              while (n<>nil) and (ValNr(n.Text)<>KuNr) do n:=n.getNextSibling;
              if n=nil then exit; // nichts gefunden
              if ValNr(n.Text)=KuNr
                then n.Collapse(true); // das wollte ich haben
            end;
      end
    else
  if iMessage.CharCode = 21  // Entfernen eines Knotens, da der Inhalt der Verweise nicht mehr stimmt
    then
      begin
        //if Anzeigeart>1 then exit; // nur bei hierarchischer Darstellung möglich
        snr:=iMessage.KeyData; // der Zeiger in die Probendatei
        n:=Treeview.Items.GetFirstNode;
        if snr<=0 then n:=nil; // keien Unsinn versuchen
        while n<>nil do
            begin
              if Integer(n.Data)=snr
                then begin n.Delete; n:=nil; end
                else n:=n.GetNext;  // bis hinten durchlaufen, alle Knoten durchsuchen
            end;
      end
    else
  if iMessage.CharCode = 22 // frei
    then
      begin
        //if iMessage.KeyData in [1..MaxPruefauftrag]
        //  then ErgebnisGrid.Row:=iMessage.KeyData;
      end
    else
      inherited;   // sucht in der Behandlungsroutine weiter nach oben durch
end;

procedure TProbeAuswahl.ZusammenfassendeBeurteilung1Click(Sender: TObject);
var i,snr,UnterschriftNr : integer;
    PiSt,st : string;
    Drucker : TDru;
    Combo : TComboAuswahl;
    Stl : TStringlist;
    PSatz : PruefType;
begin
  if Lefts(MerkNode.Text,cxPBl)=cxPB
    then MerkNode:=MerkNode.Parent;
  if Lefts(MerkNode.Text,cxPIl)<>cxPI then exit;
  PiSt:=Copy(MerkNode.Text,cxPIl+1,10);
  Data.PiDat:=DatumVali(Pist[5]+Pist[6]+'.'+Pist[3]+Pist[4]+'.'+Pist[1]+Pist[2]);
  Data.PiLfd:=ValNr(Copy(Pist,7,4));
  PiSt:=GetPiKey(Data.PiDat,Data.PiLfd);
  snr:=ProbPiVz.ReadStr(PiSt);
  if snr=0 then exit;
  LoadProbe(snr,Data);

  for i:=1 to MaxPruefAuftrag do
   if Data.PruefAuftrag[i].Art>0
     then
       case Data.PruefAuftrag[i].Status of
         0,1 : begin ZurInfo(gx('2693:Diese Probe ist noch nicht fertig, ein Prüfbericht ist noch offen.')); exit; end; // min. 1x nicht abgeschlossen
         2 : begin  // fertig
               {if Data.PruefAuftrag[i].Abgesendet=0
                 then  // min. 1x nicht abgesendet
                   begin
                     ZurInfo('Diese Probe ist noch nicht fertig, ein PB wurde nicht gedruckt.');
                     exit;
                   end;}
               //if Data.PruefAuftrag[i].FibuAusgegeben=0 then exit; // PA-Nummer noch nicht belegt, geht doch!
             end;
         3 : ; // zählt nicht, deaktiviert
       end;

  Application.CreateForm(TComboAuswahl,Combo);
  Stl:=TStringlist.Create;
  GetStlFromBuffer(Fix.FixData.UnterschriftPruef_,Sizeof(Fix.FixData.UnterschriftPruef_),Stl);
  if Stl.Count=0
    then Stl.Add('');
  Combo.ComboBox.Items.Clear;
  for i:=0 to Stl.Count-1 do
    begin
      st:=Stl[i];
      if Rights(st,1)<>'*'
        then Combo.ComboBox.Items.Add(Stri(i)+'='+GetStringAbschnitt(st,0));
    end;
  Stl.Free;
  Combo.ComboBox.ItemIndex:=0;
  Combo.ShowModal;
  UnterschriftNr:=Combo.Ergebnis;
  Combo.Free;
  if UnterschriftNr<0 then exit;
  Clear(PSatz,Sizeof(PSatz));
  Drucker:=TDru.Create();
  Drucker.Reset(0);
  Drucker.Titel:=gx('2694:Prüfbericht-Abschlüsse');
  {Zusammenfassung(false,Data.KundenNummer0,UnterschriftNr,Data,PSatz,Drucker);
  if Data.KundenNummer1>0
    then Zusammenfassung(false,Data.KundenNummer1,UnterschriftNr,Data,PSatz,Drucker);
  if Data.KundenNummer2>0
    then Zusammenfassung(false,Data.KundenNummer2,UnterschriftNr,Data,PSatz,Drucker);}
  Drucker.Preview;
  Drucker.Free;
end;









//MD 05.03.2013 Beginn
//MD 05.03.2013 Ende



end.
