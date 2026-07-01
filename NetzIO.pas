{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 11.02.2002
  Alle Routinen zur Netzwerkverwaltung, Satzsperren usw.,
  Sämtliche Dateibearbeitung im Netz steht hier!}

{i.i.}
//Historie:
//MD 01.08.2011 OPenLanAnschlus, OpenCOMAnschluss etc. aus den Probendateien hierher

unit NetzIO;

{$WARN UNIT_PLATFORM OFF}
{$WARN SYMBOL_PLATFORM OFF}

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, Buttons, uStringlistEx, Typen, Sonstig, ExtCtrls;

const
  MaxNetLock  = 200;
  MaxNetFile  = 100;  // maximale Anzahl Dateien vom Programm verwendet
  MaxNetPCs   = 200;  // maximale Anzahl PCs vom Programm unterstützt 09.01.2016 ES von 100 auf 200 erhöht, parallel mit LaFaktu!
  NetLockFile = 'NETLOCK.NES';      //##
  NetFileFile = 'NETFILE.NES';      //##
  NetPCFile   = 'NETPCVZ.NES';      //##

type
  LockArrayType = array [1..maxNetLock] of record
                      CommFnr: integer;  // File-Nummer lt. File-Table
                      Satznr : integer;  // Satznr, -1 = komplett
                      Modus  : byte;     // ??
                      JobNr  : byte;     // zur Identifikation
                      NetNode: word;     // eindeutige PC-Nummer
                  end;
  FileTabType = record
                    //UseCount : word;
                    fn       : string[83]; // zu speichernder Dateiname
                    OpenMap  : array [1..2] of int64;  // 128bit einfach prüfbar, Bitmap pro PC
                end;
  PCListeType = record
                    belegt     : byte;       // 0=frei, 1=belegt
                    PrgKennung : byte;       // 0=LaDis, 1=LaFaktu, 2=LaBest
                    Name       : char20;     // Name des Windows-PCs
                    Mitarb     : char20;     // Name des Mitarbeiters
 //                   Tag        : TDateTime;  // Tag und Uhrzeit des letzten Einloggens MD 19.07.2011
                end;
{
  PCListeTypeAlt = record
                    belegt     : byte;       // 0=frei, 1=belegt
                    PrgKennung : byte;       // 0=LaDis, 1=LaFaktu, 2=LaBest
                    Name       : char20;     // Name des Windows-PCs
                    Mitarb     : char20;     // Name des Mitarbeiters
                end;
}

procedure StopPCnr;
procedure StopFremdPCnr(FremdPCNr:Integer);                                             //MD 22.07.2013
procedure GetAktivePCliste(Stl:TStringlist; aNurName : Boolean = false);
procedure GetINAktivePCliste(var Stl:TStringlist);                              //XF 23.01.2015
procedure WaitNetLock(qFnr:integer; qSatznr:integer; qJobNr:integer);
procedure NetUnLock(qFnr:integer; qSatznr:integer; qJobNr:integer);
procedure LoadNetPcListe;
function  CommonFileNrHolen(FileName:string) : integer;
procedure CommonFileNrAustragen(CommNr:integer; PCNummer: Integer);                //MD 22.07.2013
procedure fAssignRead(var fnr:integer; fName:string; Len:integer);
procedure fAssign(var fnr:integer; fName:string; len:integer);
procedure fUnAssign(var fnr:integer);
procedure fClose(fnr:integer);
procedure fErase(var fnr:integer);
procedure fOpen(fnr,mode:integer);
procedure fSeek(fnr:integer; po: integer);
procedure fFlush(fnr:integer);
procedure fWrite(fnr:integer; var buf);
procedure fRead(fnr:integer; var buf);
procedure fBlockWrite(fnr:integer; var buf; len:integer);
procedure fBlockRead(fnr:integer; var buf; len:integer);
procedure fTeilblockWrite(fnr:integer; var buf; len:integer);
procedure fTeilblockRead(fnr:integer; var buf; len:integer);
//procedure fNetRead(fnr:integer; var buf);  kritische routine, kann abstürzen
procedure fTruncate(fnr:integer; pos:integer);
procedure fUnAssignAll;
procedure fCloseAll;
procedure fFlushAll;
function  fFileSize(fnr:integer) : integer;
procedure fLockFile(fnr:integer);
procedure fUnlockFile(fnr:integer);
procedure ReadDatenSatz(fnr,nr:integer; var Satz);
procedure WriteDatenSatz(fnr,nr:integer; var Satz);
procedure InsertDatenSatz(fnr:integer; var kunr; var satznr:integer);
procedure InsertIntegerSatz(fnr:integer; kunr: integer; var satznr:integer);
procedure DeleteDatenSatz (fnr,nr : integer); // fnr=filenr, nr=satznr
function  GetFileStand(fnr:integer) : integer;
procedure SetFileStand(fnr:integer; Stand:integer);
function  DirSize(st:string):int64;
procedure VerschluesselnPtr(PB:PByte; len:Integer); //DJ9MD 21.11.10
procedure EntschluesselnPtr(PB:PByte; len:Integer); //DJ9MD 21.11.10
procedure VerschluesselnBuf(var buf; len:Integer); //DJ9MD 21.11.10
procedure EntschluesselnBuf(var buf; len:Integer); //DJ9MD 21.11.10
procedure OpenComAnschluss(var fRiKa: Cardinal); //MD 01.08.2011
procedure CloseComAnschluss (var fRiKa: Cardinal); //MD 01.08.2011
procedure SchreibeCom(var fRiKa: Cardinal; st:astring); //MD 01.08.2011
procedure WriteComEtikett(var fRiKa: Cardinal; i: integer; Data: ProbenType; lArt: byte); //MD 01.08.2011 ES 09.01.2016
function HoleLadisPcNr():integer;


type
  TNetSub = class(TForm)
    VersuchTimer: TTimer;
    Bevel1: TBevel;
    LabInfo: TLabel;
    LabSperr: TLabel;
    PauseButton: TButton;
    NeuVersuch: TLabel;
    ErrButton: TButton;
    procedure VersuchTimerTick(Sender: TObject);
    procedure Init(qFnr,qSatznr,qJobnr:integer; HaveToWait:boolean; aLock:integer);
    procedure ErrButtonClick(Sender: TObject);
    procedure PauseButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private-Deklarationen }
    //Abbruch  : boolean;
    Ergebnis : boolean;  // solange warten, bis True oder Abbrechen+False
    MustWait : boolean;  // true: kein abbrechen möglich, false: Abbruch möglich
    Count    : integer;  // Zähler für neue Versuche
    Fnr      : integer;
    Satznr   : integer;
    JobNr    : integer;
    Selbst   : boolean;  // true: eigener PC stört den Zugriff
    StoerJob : integer;  // Jobnummer des störenden Jobs bei Selbstzugriff
    NewFocus : TMethod;  // Diese Methode aufrufen, um weiterzumachen
    fInfoListe : TStringlist;
  public
    { Public-Deklarationen }
    Abbruch  : boolean;
    property InfoListe : TStringlist read fInfoListe;
  end;

  TErrInfo = class;// Forward
  TLockErrInfoFn = procedure(aErrInfo : TErrInfo) of Object;
  TNetSubErrInfoFn = procedure(aNetSub: TNetSub) of Object;
  TErrInfo = class
  private
    FprpInfoTextList: TStringList;
    FonLockErrInfo: TLockErrInfoFn;
    FonNetSubErrInfoFn: TNetSubErrInfoFn;
  public
    constructor CreateErrInfo();
    destructor Destroy;override;
    procedure DoError(aNetSub: TNetSub);
    property onExtraErrInfo : TLockErrInfoFn read FonLockErrInfo write FonLockErrInfo;
    property onNetSubErrInfoFn: TNetSubErrInfoFn read FonNetSubErrInfoFn write FonNetSubErrInfoFn;
    property prpInfoTextList : TStringList read FprpInfoTextList;
  end;

  TExtraPara = class
  private
    FprpErrInfo: TErrInfo;
    FprpParaList : TStringlist;
    FprpMsgWin: THandle;
  public
    constructor createExtraPara1(aParaList : TStringlist;
                                aLockErrInfoFn : TLockErrInfoFn;
                                aNetSubErrInfoFn : TNetSubErrInfoFn = nil);
    constructor createExtraPara2(aParaList : TStringlist;
                                 aMsgWin : THandle);
    destructor Destroy;override;
    property prpErrInfo : TErrInfo read FprpErrInfo;
    property prpParaList : TStringlist read FprpParaList;
    property prpMsgWin : THandle read FprpMsgWin write FprpMsgWin;
  end;

function NetLock(qFnr:integer; qSatznr:integer; qJobNr:integer; aMsgWin : THandle = 0) : boolean;

implementation

uses
Calls, uStapelVerarbeitung, Math, IniFiles;


{$R *.DFM}
var                          // interne Variablen, nur innerhalb dieser Unit !
  NetFile : array [1..MaxNetFile] of record
                      Handle     : integer;    // Handle-Dateivariable
                      Status     : integer;
                      WFlag      : byte;       // zum automatischen Flush
                      CommFileNr : integer;    // netzweite DateiNr lt. Tabelle
                      RecLen     : integer;    // Satzlänge der Datei
                      FileName   : string[60]; // nur zur Info bzw. zum Öffnen
            end;
  NetPCs : array [1..MaxNetPCs] of PCListeType;

function NetLockSub(qFnr:integer; qSatznr:integer; qJobNr:integer) : integer;
var i,fh,FreiPos : integer;
    LockArray : LockArrayType;
begin
  Result:=0;  // zunächst auf 0=ok setzen
//trace('Netlock:   fnr='+stri(qfnr)+' satznr='+stri(qsatznr)+
//      ' pcnr='+stri(pcnr)+' jobnr='+stri(qjobnr));
  qJobNr:=qJobNr and $ff;
  repeat
    fh:=FileOpen(NetDirVz+NetLockFile,fmOpenReadWrite or fmShareExclusive);
    if fh=-1
      then       // Fehler aufgetreten, nicht zu öffnen
        begin
          fh:=FileCreate(NetDirVz+NetLockFile);
          FileClose(fh);
          fh:=0;   // als Fehlerkennung setzen
        end;
    if fh<=0
      then Delay(100);  // darauf warten, daß diese Datei wieder frei wird
  until fh>0;
  FStatistik[6]:=FStatistik[6]+1;
  FileSeek(fh,0,0);
  i:=FileRead(fh,LockArray,SizeOf(LockArray));
  if i<SizeOf(LockArray) then Clear(LockArray,SizeOf(LockArray));
  FreiPos:=0;
  for i:=1 to maxNetLock do
    with LockArray[i] do
      begin
        if CommFnr=NetFile[qFnr].CommFileNr
          then
            if (NetNode<>PCnr) or (JobNr<>qJobNr)      // nicht doppelt sperren
              then
                if Satznr=-1
                  then
                    begin
                      FileClose(fh);
                      Result:=NetNode + (JobNr shl 16); // PCnr und Job zurück
                      //trace(' nicht ok (gesamt)');
                      exit;
                    end
                  else
                    if (Satznr=qSatznr) or (qSatznr=-1)
                      then
                        begin
                          FileClose(fh);
                          Result:=NetNode + (JobNr shl 16);
                          //trace(' nicht ok (einzel)');
                          exit;           // PCnr und Job zurückliefern
                        end;
        if CommFnr=0 then if FreiPos=0 then FreiPos:=i;
      end;
  if FreiPos=0
    then           // Sonderfall: überlastet
      begin
        FileClose(fh);
        Result:=PCnr or $00FF0000;
        exit;
      end
    else
      with LockArray[FreiPos] do
        begin
          NetNode:=PCnr;
          JobNr  :=qJobNr;
          CommFnr:=NetFile[qFnr].CommFileNr;
          Satznr :=qSatznr;
          Modus  :=0;
        end;
  FileSeek(fh,0,0);
  FileWrite(fh,LockArray,SizeOf(LockArray));
  FileClose(fh);
//trace('         : ok');
end;

procedure TNetSub.Init(qFnr,qSatznr,qJobnr:integer; HaveToWait:boolean; aLock:integer);
var i : integer;
    st,s,s1 : string;
  function DateiKlartext(fn:shortstring; sn:integer) : shortstring;
      procedure Check(s1,txt:shortstring);
        var i : integer;
            sh : shortstring;
        begin
          if Length(Result)>0 then exit;  // schon übersetzt
          sh:=Rights(fn,Length(s1));
          if sh=s1
            then Result:=txt
            else
              begin
                if Length(sh)<>Length(s1) then exit;
                for i:=1 to Length(s1) do
                  if s1[i]<>'?'
                    then if sh[i]<>s1[i] then exit;
                Result:=txt;
              end;
        end;
  begin
    Result:='';
    fn:=Ups(fn);
    Check(gx('2206:KUNDEN.DES')   ,gx('2207:Die Kunden-Datei'));
    Check(gx('2208:KUNDENNR.VES') ,gx('2209:Das Kundenverzeichnis'));
    Check(gx('2210:KUNDENSU.VES') ,gx('2211:Das Kundenverzeichnis'));
    Check(gx('2212:LIEFER.DES')   ,gx('2213:Die Lieferanten-Datei'));
    Check(gx('2214:LIEFERNR.VES') ,gx('2215:Das Lieferantenverzeichnis'));
    Check(gx('2216:LIEFERSU.VES') ,gx('2217:Das Lieferantenverzeichnis'));
    Check(gx('2218:LAGER.DES')    ,gx('2219:Die Artikeldatei'));
    Check(gx('2220:LAGERNR.VES')  ,gx('2221:Das Artikelverzeichnis'));
    Check(gx('2222:LAGERSU.VES')  ,gx('2223:Das Artikelverzeichnis'));
    Check(gx('2224:PRUEF.DES')    ,gx('2225:Die PB-Prüfdaten-Datei'));
    Check(gx('2226:PROBE.DES')    ,gx('2227:Die PI-Proben-Datei'));
    Check(gx('2228:FAKTU.DES')    ,gx('2229:Die Faktu-Datei'));
    Check(gx('2230:BETRIEB.DES')  ,gx('2231:Die Betriebsadresse'));
    Check(gx('2232:FIXDATEN.DES') ,gx('2233:Die System/Stammdaten-Datei'));
    if Length(Result)>0
      then
        if sn=-1
          then Result:=Result+#13+gx('2234:muss ganz gesperrt werden.')
          else Result:=Result+#13+gx('2235:muss teilweise gesperrt werden.');
  end;
begin
  fInfoListe.Clear; // MS 17.11.2017
  Count:=0;
  if qJobNr>0
    then
      begin
        Top:=Sonstig.JobList[qJobNr].Top+10;   //MD 28.07.2011 Hier nur die Unit als Prefix erwähnt, damit die online- Syntax überprüfung keinen fehler anzeigt.
        Left:=JobList[qJobNr].Left+100;
      end
    else
      begin
        Top:= Application.MainForm.Top+10;
        Left:= Application.MainForm.Left+100;
      end;
  if (Top+Height)*2 div 3>Screen.Height then Top:=(Screen.Height-Height) div 2;
  if (Left+Width)*2 div 3>Screen.Width then Left:=(Screen.Width-Width) div 2;
  if Top<0 then Top:=0;
  if Left<0 then Left:=0;
  Selbst:=(aLock and $ffff)=PCnr;
  StoerJob:=aLock shr 16;
  Abbruch:=false;
  Ergebnis:=false;
  Fnr:=qfnr;
  Satznr:=qSatznr;
  Jobnr:=qJobnr;
  st:=DateiKlartext(NetFile[qfnr].FileName,Satznr);
  if Length(st)=0 then
  begin
    st := Format('Die Datei "%s" muss gesperrt werden.',[NetFile[qfnr].FileName]);
    fInfoListe.Add(st);
  end;
  LabInfo.Caption:=st;
  MustWait:=HaveToWait;    // unbedingt warten oder abbrechen möglich
  //if HaveToWait then ErrButton.Enabled:=false;  // nicht anwählbar
  //if HaveToWait then PauseButton.Enabled:=false;  // nicht anwählbar
  if Selbst
    then
      begin
        VersuchTimer.Enabled:=false;
        PauseButton.Enabled:=false;
        PauseButton.Caption:=gx('2238:Wechseln');
        NeuVersuch.Visible:=false;
        s :=gx('2239:Sie blockieren sich selbst mit einer anderen Teilanwendung!')+#13;
        s:= s + gx('2240:(Job-Nr. ')+stri(aLock shr 16)+')'+#13;
        // MS 17.11.2017 Beginn
        st:= st + s;
        fInfoListe.Add(s);
        // MS 17.11.2017 Ende
        NewFocus:=JobList[aLock shr 16].Focus;  // Umschaltung auf störenden Job
        if MustWait
          then
            begin
              PauseButton.Enabled:=true;
              PauseButton.Caption:=gx('2241:Wechseln');     // auf anderen Job
              ErrButton.Caption:=gx('2242:Fertig');
              if (aLock shr 16)>0
                then
                begin
                  s := gx('2243:Verlassen Sie bitte kurzfristig "')+JobList[aLock shr 16].Name+'".';
                  // MS 17.11.2017 Beginn
                  st:= st + s;
                  fInfoListe.Add(s);
                  // MS 17.11.2017 Ende
                end
                else
                begin
                  s := gx('2244:Verlassen Sie den anderen Bereich kurz, ')+
                       gx('2245:damit es hier weitergehen kann...');
                  // MS 17.11.2017 Beginn
                  st:= st + s;
                  fInfoListe.Add(s);
                  // MS 17.11.2017 Ende
                end;
              //ModalResult:=mrRetry;
              NewFocus;
            end
          else
            begin
              s:= gx('2246:Brechen Sie diesen oder den anderen Vorgang ab!');
              // MS 17.11.2017 Beginn
              st:= st + s;
              fInfoListe.Add(s);
              // MS 17.11.2017 Ende
            end;
        NewFocus:=JobList[aLock shr 16].Focus;  // Umschaltung auf störenden Job
      end
    else
      begin
        VersuchTimer.Interval:=1000;
        VersuchTimer.Enabled:=true;
        NeuVersuch.Visible:=false;
        PauseButton.Caption:=gx('2247:Pause');
        ErrButton.Caption:=gx('2248:Abbrechen');
        i:=aLock and $FFFF;
        if NetPCs[i].belegt=0 then LoadNetPcListe;
        // MS 17.11.2017 Beginn
//        s :=sx1(gx('2249:Diese wird jedoch vom PC "%1" benutzt.'),Strip(NetPCs[i].Name))+#13;
        s := Format('Sie wird jedoch vom PC "%s" -- Mitarbeiter(in) "%s" benutzt.',[Strip(NetPCs[i].Name), Strip(NetPCs[i].Mitarb)]);
        fInfoListe.Add(s);
        st:= s + #13;

        if (qJobnr > 0)
        then begin
          if MustWait
          then begin
            s := gx('2250:Abbrechen ist hier nicht möglich.');
            st:= st + s;
            fInfoListe.Add(s);
          end else
          begin
            s := gx('2251:Warten Sie einen Moment, oder betätigen Sie "Abbrechen",')+#13+
                 gx('2252:um zunächst anderes zu erledigen.')  ;
            st:= st + s;
            fInfoListe.Add(s);
          end;//if
        end;//if
      end;
  LabSperr.Caption:=st;
  Count:=0;
end;

procedure TNetSub.VersuchTimerTick(Sender: TObject);
var i,Lock : integer;
    st : string;
begin
  Visible:=true;
  Count:=Count+1;
  NeuVersuch.Visible:=not(NeuVersuch.Visible);
  Delay(1);
  Lock:=NetLockSub(Fnr,SatzNr,JobNr);
  if Lock=0
    then
      begin
        VersuchTimer.Enabled:=false;
        ModalResult:=mrOk;           // geschafft, ok
      end
    else
  if (Lock and $ffff)=PCnr
    then      // eigener PC wird nicht per Timer geschaltet
    else
      begin
        i:=Lock and $FFFF;
        if NetPCs[i].belegt=0 then LoadNetPcListe;
        fInfoListe.Add(st);
        //st:=sx1(gx('2253:Diese wird jedoch vom PC "%1" benutzt.'),Strip(NetPCs[i].Name))+#13;
        st := Format('Diese wird jedoch vom PC "%s" -- Mitarbeiter(in) "%s" benutzt.',[Strip(NetPCs[i].Name), Strip(NetPCs[i].Mitarb)]);
        fInfoListe.Add(st);
        if MustWait
          then st:=st+gx('2254:Abbrechen ist hier nicht möglich.')
          else st:=st+gx('2255:Warten Sie einen Moment, oder betätigen Sie "Abbrechen",')+#13+
                gx('2256:um zunächst anderes zu erledigen.')  ;
        fInfoListe.Add(st);
        LabSperr.Caption:=st;
      end;
end;

procedure TNetSub.ErrButtonClick(Sender: TObject);
begin
  ModalResult:=mrCancel;
  if Selbst and MustWait then begin Abbruch:=true; Close; end;
end;

procedure TNetSub.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caHide;
end;

procedure TNetSub.PauseButtonClick(Sender: TObject);
begin
  if VersuchTimer.Enabled
    then
      begin
        VersuchTimer.Enabled:=false;
        PauseButton.Caption:=gx('2257:Weiter');
        NeuVersuch.Visible:=false;
      end
    else
      begin
        if Selbst
          then
            begin
              ModalResult:=mrRetry;
              if StoerJob>0
                then
                  if JobList[StoerJob].Active>0
                    then JobList[StoerJob].Focus // ruft SetFocus des anderen Jobs auf
                    else begin ErrButtonClick(Sender); exit; end;
              if MustWait=false then ErrButtonClick(Sender);
            end
          else
            begin
              VersuchTimer.Enabled:=true;
              PauseButton.Caption:=gx('2258:Pause');
            end;
      end;
end;

//function NetLock(qFnr:integer; qSatznr:integer; qJobNr:integer; aErrInfo : TErrInfo = nil) : boolean;
function NetLock(qFnr:integer; qSatznr:integer; qJobNr:integer; aMsgWin : THandle = 0) : boolean;
var i,mLock, mDelayMilliSec : integer;
    mNetSub : TNetSub;
    mInfiFile: TIniFile;
begin
  NetLock:=true;       // diese Funktion wird bei Erfolg per exit verlassen !
  FStatistik[5]:=FStatistik[5]+1;
  mLock:=NetLockSub(qFnr,qSatznr,qJobNr);

  if mLock=0 then exit;
  if (mLock and $ffff)=PCnr
  then begin
    mNetSub:=TNetSub.Create(Application);
    try
      mNetSub.Init(qFnr,qSatznr,qJobNr,false,mLock);    // mit Abbrechen möglich
      mNetSub.VersuchTimer.Enabled:=false;        // ohne Timer
      mNetSub.PauseButton.Caption:=gx('2259:Wechseln');    // auf anderen Job
      // MS 17.11.2017 Beginn
      // Wenn "aMsgWin" zugewiesen ist, wird nicht das bisherige
      // Standard-Fenster beim Lock-Error gezeigt, sondern eine Message an das entsprechende Handle gesendet.
      if aMsgWin > 0 then
      begin
        PostMessage(aMsgWin,
                    cMsgInfo,
                    Integer(mNetSub.InfoListe),
                    Integer(TInfoTyp.Fehler));
        Application.ProcessMessages;
      end
      else
      // MS 17.11.2017 Ende
      // Es wird, wie bisher, das Standard-Fenster beim Lock-Error gezeigt.
      begin
        i:=mNetSub.Showmodal;
      end;
      if i=mrRetry               // Codierung für Wechseln auf anderen Job
        then mNetSub.NewFocus;    // ruft SetFocus des anderen Jobs auf
    finally
      mNetSub.Free;
    end;
    if i=mrOk then exit;          // Erfolg gehabt, fertig gesperrt
    NetLock:=false;    // hat nicht geklappt oder wurde abgebrochen
    exit;              // eigenen PC als Störer erkannt und erledigt
  end;//if

   delay(200);
   mLock:=NetLockSub(qFnr,qSatznr,qJobNr);

   if mLock=0
   then exit;

//  mInfiFile := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
//  try
//    mDelayMilliSec := mInfiFile.ReadInteger('Ladis','LockDelay',200);
//    // Nicht weniger als 200 Milli-Sekunden
//    mDelayMilliSec := Math.Max(mDelayMilliSec,200);
//    // Nicht mehr als 600 Milli-Sekunden
//    mDelayMilliSec := Math.Min(mDelayMilliSec,600);
//  finally
//    mInfiFile.Free;
//  end;
//
//  // Maximal 10 Warte-Zyklen
//  for I := 0 to 9 do
//  begin
//    // warten
//    delay(mDelayMilliSec);
//    mLock:=NetLockSub(qFnr,qSatznr,qJobNr);
//
//    if mLock=0
//    then exit;
//  end;//for

  mNetSub:=TNetSub.Create(Application);
  try
    mNetSub.Init(qFnr,qSatznr,qJobNr,false,mLock);    // mit Abbrechen möglich
    // MS 20.11.2017 Beginn
    // Wenn "aMsgWin" zugewiesen ist, wird nicht das bisherige
    // Standard-Fenster beim Lock-Error gezeigt, sondern eine Message an das entsprechende Fenster gesendet.
    if aMsgWin > 0 then
    begin
      PostMessage(aMsgWin,
                  cMsgInfo,
                  Integer(mNetSub.InfoListe),
                  Integer(TInfoTyp.Fehler));
      Application.ProcessMessages;
    end
    else
      i:=mNetSub.Showmodal;
    // MS 20.11.2017 Ende
    if i=mrRetry
      then mNetSub.NewFocus;    // ruft SetFocus des anderen Jobs auf
    mNetSub.VersuchTimer.Enabled:=false;  // Timer anhalten
  finally
    mNetSub.Free;
  end;
  if i=mrOk then exit;          // Erfolg gehabt, fertig gesperrt
  NetLock:=false;    // hat nicht geklappt oder wurde abgebrochen
end;

procedure WaitNetLock(qFnr:integer; qSatznr:integer; qJobNr:integer);
var i,Lock : integer;
    NetSub : TNetSub;
begin
  repeat
    Lock:=NetLockSub(qFnr,qSatznr,qJobNr);
    if Lock=0 then exit;
    if (Lock and $ffff)=PCnr
     then     // eigener PC sperrt diesen Datensatz
       begin
         Application.CreateForm(TNetSub,NetSub);
         NetSub.Init(qFnr,qSatznr,qJobNr,true,Lock); // mit Abbrechen möglich
         NetSub.PauseButton.Caption:=gx('2260:Wechseln');     // auf anderen Job
         NetSub.ErrButton.Caption:=gx('2261:Fertig');
         NetSub.Show;
         if NetSub.StoerJob>0
           then
             if JobList[NetSub.StoerJob].Active>0
               then JobList[NetSub.StoerJob].Focus;
         repeat
           Application.ProcessMessages;
           Sleep(100);
         until NetSub.Abbruch or (NetSub.Visible=false);
         NetSub.Free;
       end
     else
       begin
         delay(500); // 1/2 Sekunde warten
         if NetLockSub(qFnr,qSatznr,qJobNr)=0 then exit;
         delay(500); // 1/2 Sekunde warten
         Lock:=NetLockSub(qFnr,qSatznr,qJobNr);
         if Lock=0 then exit;
         NetSub:=TNetSub.Create(Application);
         NetSub.Init(qFnr,qSatznr,qJobNr,true,Lock);  // ohne Abbrechen möglich
         i:=NetSub.Showmodal;
         NetSub.Free;
         if i=mrOk then exit;         // doch Erfolg gehabt
       end;
  until false;    // endlos versuchen, bis der Datensatz gesperrt werden konnte.
end;

procedure NetUnLock(qFnr:integer; qSatznr:integer; qJobNr:integer);
var i,fh : integer;
    LockArray : LockArrayType;
begin
//  trace('NetUnlock: fnr='+stri(qfnr)+' satznr='+stri(qsatznr)+
//        ' pcnr='+stri(pcnr)+' jobnr='+stri(qjobnr));
  if FileExists(NetDirVz+NetLockFile)=false then exit; // 30.07.2010
  qJobNr:=qJobNr and $ff;
  for i:=1 to MaxNetFile do
    if NetFile[i].Wflag>0 then fFlush(i);
  repeat
    fh:=FileOpen(NetDirVz+NetLockFile,fmOpenReadWrite or fmShareExclusive);
    if fh=-1
      then
        begin
          fh:=FileCreate(NetDirVz+NetLockFile);
          FileClose(fh);
          fh:=0;
        end;
    if fh<=0
      then Delay(100);   // darauf warten, daß diese Datei wieder frei wird
  until fh>0;
  FileSeek(fh,0,0);
  i:=FileRead(fh,LockArray,SizeOf(LockArray));
  if i<SizeOf(LockArray) then Clear(LockArray,SizeOf(LockArray));
  for i:=1 to maxNetLock do
    with LockArray[i] do
      begin
        if (qFnr=-1) or (CommFnr=NetFile[qFnr].CommFileNr) // bestimmte Datei oder alle Dateien
          then
            if (NetNode=PCnr)      // ein Prg kann nur eigene Sperren lösen
              then
                if (JobNr=qJobNr) or (qJobNr=$ff) // bestimmter Job oder alle
                  then
                    if (Satznr=qSatznr) or (qSatznr=-1)
                      then Clear(LockArray[i],SizeOf(LockArray[i]));
      end;
  FileSeek(fh,0,0);
  FileWrite(fh,LockArray,SizeOf(LockArray));
  FileClose(fh);
end;

function GetNetPCName : string;
var pc : pchar;
    nSize : cardinal; // entspricht longword
begin
  nSize:=100;
  New(pc);
  GetComputerName(pc,nSize);
  Result:=Copy(pc,1,nSize);
  Dispose(pc);
end;

procedure LoadNetPcListe;
var i,fh : integer;
    fn : string;
begin
  fn:=Ups(Strip(NetDirVz+NetPcFile));
  try
    repeat
      fh:=FileOpen(fn,fmOpenRead or fmShareDenyNone);  // mehrfachlesen möglich
      if fh=-1
        then
          begin
            fh:=FileCreate(fn);
            FileClose(fh);
            fh:=0;
            MasterTrace('30'+#09+'LoadNetPcListe()'+#09+'LaDIS');                 //XF 10.02.2015
          end;
      if fh<0 then Delay(100);
    until fh>0;
    FileSeek(fh,0,0);
    Clear(NetPCs,Sizeof(NetPCs));  // zunächst alles löschen
    i:=FileRead(fh,NetPCs,SizeOf(NetPCs));
    if i<SizeOf(NetPCs) div 2 then
    begin
      Clear(NetPCs,SizeOf(NetPCs)); // weniger als die Hälfte eingelesen, dann ist was defekt
      raise Exception.CreateFmt('Fehler beim Lesen von Datei %s',[fn]);
    end;
  finally
    FileClose(fh);
  end;
end;

// MS 03.11.2020
function HoleLadisPcNr():integer;
var
  mParam : TStringlist;
  mLadisPcNr : integer;
  I: Integer;
begin
  result := -1;
  i := 1;
  repeat
    if (Pos('/pcnr', LowerCase(ParamStr(i))) > 0) then
    begin
      mParam := TStringlist.Create;
      try
        mParam.Delimiter := '=';
        mParam.DelimitedText := ParamStr(i);
        if (mParam.Count > 0) then
          TryStrToInt(mParam[1],mLadisPcNr);
      finally
        mParam.Free;
      end;
      result := mLadisPcNr;
      exit;
    end;
    Inc(i);
  until (i > 10);
end;

procedure OpenNetpcliste(var fh:integer);
var
  nFilename : string;
  j : integer;
begin
  j := 0;
  nFilename := Ups(Strip(NetDirVz+NetPcFile));
  repeat
    fh:=FileOpen(nFilename,fmOpenReadWrite or fmShareExclusive);
    if fh = -1 then
    begin
      Delay(1000);
      fh:=0;
      j:=j+1;
      if j>10 then
      begin
        j:=0;
        ZurInfo(gx('3:Das Programm bekommt nach 10 Versuchen immer noch keinen Zugriff auf das Netzwerk.'));
      end;
    end;

    if fh<0 then
      Delay(100);
  until fh>0;
end;

procedure GetAktivePCliste(Stl:TStringlist; aNurName : Boolean = false);
var i : integer;
    st : astring;
begin
  LoadNetPcListe;
  Stl.Clear;
  for i:=1 to MaxNetPCs do
    if NetPCs[i].Belegt=1 then
    begin
      st:='';
      case NetPCs[i].PrgKennung of
       0 : ;  // st:=' (LaDIS)';
       1 : st:=gx('2262: (LaFaktu)');
       2 : st:=gx('2263: (LaBest)');
      end;

      if aNurName then
      begin
        Stl.Add(Trim(Strip(NetPCs[i].Name)));
      end
      else
      begin
        if Length(Strip(NetPCs[i].Mitarb)) > 0 then
          st:=' * '+Strip(NetPCs[i].Mitarb)+{ ' * ' + Strip(DateTimeToStr(NetPCs[i].Tag)) +} st; //MD 19.07.2011 Ausgabe des Einlog- Datums
        Stl.Add(gx('2264:PC')+Stri(i)+' = '+Strip(NetPCs[i].Name)+st);
      end;
    end;
end;


procedure GetINAktivePCliste(var Stl:TStringlist);
var i : integer;
    st : astring;
begin
  LoadNetPcListe;
  Stl.Clear;
  for i:=1 to MaxNetPCs do
    if NetPCs[i].Belegt<>1
      then
        begin
          st:='';
          case NetPCs[i].Belegt of
           0 : ;  // st:=' (LaDIS)';
           2 : st:=' (Belegt=2)';
          end;
          if Length(Strip(NetPCs[i].Mitarb))>0
            then st:=' * '+Strip(NetPCs[i].Mitarb)+st;
          Stl.Add(gx('2264:PC')+Stri(i)+' = '+Strip(NetPCs[i].Name)+st);
        end;
end;

procedure StopPCnr;
var fh : integer;
    fn : string;
    st : string;
    PCListe : array [1..MaxNetPCs] of PCListeType;
    fileCleared : boolean;
    procedure OpenNetzfile(var fh:integer);
    var i,j : integer;
    begin
        j:=0;
        repeat
          fh:=FileOpen(fn,fmOpenReadWrite or fmShareExclusive);
          if fh=-1
            then
              begin
                Delay(1000);
                fh:=0;
                j:=j+1;
                if j>10
                  then
                    begin
                      j:=0;
                      ZurInfo(gx('2265:Das Programm bekommt nach 10 Versuchen immer noch keinen Zugriff auf das Netzwerk.')+#13+gx('2266:Dateiname: ')+fn);
                    end;
              end;
          if fh<0 then Delay(100);
        until fh>0;
        FileSeek(fh,0,0);
        Clear(PcListe,Sizeof(PcListe));
        i:=FileRead(fh,PCListe,SizeOf(PCListe));
        if i<SizeOf(PCListe) div 2
          then
            begin
              Clear(PCListe,SizeOf(PCListe));
              FileSeek(fh,0,0);
              FileWrite(fh,PCListe,SizeOf(PCListe));
              fileCleared := true;
            end;
    end;
begin
  if Pcnr=0 then exit;
  fn:=Ups(Strip(NetDirVz+NetPcFile));
  if FileExists(fn)=false then exit; // 29.07.2010 nach Abbruch
  fileCleared := false;
  OpenNetzfile(fh);
  PCListe[PCNr].Belegt:=0;   // 0=frei, 1=belegt, 2=andere Art...?
  //PCListe[PCNr].Tag:= StrToDateRime('01.01.2000 00:00'); //Datum und Uhrzeit letzten Einloggens 'löschen' MD 19.07.2011
  st:=Strip(WFix.UserName);
  SetStr(st,PCListe[PCNr].Mitarb,Sizeof(PCListe[PCNr].Mitarb));
  FileSeek(fh,(PCNr-1)*Sizeof(PcListeType),0);
  FileWrite(fh,PCListe[PCNr],SizeOf(PCListeType));
  FileClose(fh);
  CommonFileNrAustragen(-1, PcNr);  // alle geöffneten Dateien dieses PCs schließen     //MD 22.07.2013
  if fileCleared then
    MasterTrace('10'+#09+Stri(PCNr)+#09+'LaDIS');                               //XF 10.02.2015
end;

//MD 22.07.2013 Beginn
procedure StopFremdPCnr(FremdPCNr: Integer);
var fh : integer;
    fn : string;
    st : string;
    PCListe : array [1..MaxNetPCs] of PCListeType;
    fileCleared : boolean;
    procedure OpenNetzfile(var fh:integer);
    var i,j : integer;
    begin
        j:=0;
        repeat
          fh:=FileOpen(fn,fmOpenReadWrite or fmShareExclusive);
          if fh=-1
            then
              begin
                Delay(1000);
                fh:=0;
                j:=j+1;
                if j>10
                  then
                    begin
                      j:=0;
                      ZurInfo(gx('2265:Das Programm bekommt nach 10 Versuchen immer noch keinen Zugriff auf das Netzwerk.')+#13+gx('2266:Dateiname: ')+fn);
                    end;
              end;
          if fh<0 then Delay(100);
        until fh>0;
        FileSeek(fh,0,0);
        Clear(PcListe,Sizeof(PcListe));
        i:=FileRead(fh,PCListe,SizeOf(PCListe));
        if i<SizeOf(PCListe) div 2
          then
            begin
              Clear(PCListe,SizeOf(PCListe));
              FileSeek(fh,0,0);
              FileWrite(fh,PCListe,SizeOf(PCListe));
              fileCleared := true;
            end;
    end;
begin {StopFremdPCNr}
  if FremdPcnr=0 then exit;
  fn:=Ups(Strip(NetDirVz+NetPcFile));
  if FileExists(fn)=false then exit; // 29.07.2010 nach Abbruch
  fileCleared := false;
  OpenNetzfile(fh);
  try
    PCListe[FremdPCNr].Belegt:=0;   // 0=frei, 1=belegt, 2=andere Art...?
    //PCListe[PCNr].Tag:= StrToDateRime('01.01.2000 00:00'); //Datum und Uhrzeit letzten Einloggens 'löschen' MD 19.07.2011
    st:=Strip(WFix.UserName);
    //SetStr(st,PCListe[PCNr].Mitarb,Sizeof(PCListe[FremdPCNr].Mitarb)); ---> XF 10.02.2015!!! PCNr vs FremdPCNR
    SetStr(st,PCListe[FremdPCNr].Mitarb,Sizeof(PCListe[FremdPCNr].Mitarb));
    FileSeek(fh,(FremdPCNr-1)*Sizeof(PcListeType),0);
    FileWrite(fh,PCListe[FremdPCNr],SizeOf(PCListeType));
  finally
    FileClose(fh);
  end;
  CommonFileNrAustragen(-1, FremdPCNr);  // alle geöffneten Dateien dieses PCs schließen
  if fileCleared then
    MasterTrace('20'+#09+Stri(FremdPCNr)+#09+'LaDIS');                          //XF 10.02.2015
end; {StopFremdPCNr}
//MD 22.07.2013 Ende

procedure fAssignMode(var fnr:integer; fName:string; Len:integer; fMode:integer);
var i : integer;
    st,sh1,sh2 : string;
begin
  st:=ExpandFileName(fName);
  sh1:=ups(ExtractFileName(st));  // nicht optimal
  sh2:=ups(ExtractFileDir(st));
  //trace('fAssign: fn='+st+'  mit len='+stri(len));
  sh1:=lefts(NetDirVz,length(NetDirVz)-7);  // dieses ist der Ausgang für alles
  if lefts(st,length(sh1))=sh1              // falls der Anfang identisch ist,
    then st:=copy(st,length(sh1)+1,255);    // dann nur den Rest merken
  sh1:=st;                    // sh1 wird in Tabelle eingetragen und geöffnet
  fnr:=0;
  for i:=1 to MaxNetFile do
    if NetFile[i].CommFileNr=0 then begin fnr:=i; break; end;
  if fnr=0
    then
      begin
        trace(gx('2267:Kein Platz zum Öffnen der Datei ')+fName);
        for i:=1 to MaxNetFile do
          if NetFile[i].CommFileNr>0 then trace(NetFile[i].FileName);
        trace(gx('2268:-Speicher voll-'));
        ZurInfo(gx('2269:Kein Platz zum Öffnen der Datei')+#13+fName);
        exit;
      end;
  FStatistik[4]:=FStatistik[4]+1;
  with NetFile[fnr] do
    begin
      CommFileNr:=0;           // Netzweite Nummer für diese Datei zunächst 0
      RecLen:=Len;             // Recordlänge merken
      Status:=0;               // R/W-Datei für normale Anwendungen
      FileName:=fName;            // Dateiname merken
      repeat
        Handle:=FileOpen(fName,fMode);
        if Handle=-1
          then
            begin
              i:=GetLastError;
              case i of
               32 : begin
                      Handle:=0;      // File-Access denied
                      Delay(100);
                    end;
               2:begin              // Datei ex. noch nicht, anlegen
                   if (fMode and 3)>0
                     then     // mit Schreibzugriff erwünscht: anlegen versuchen
                       begin
                         Handle:=FileCreate(fName);
                         FileClose(Handle);
                       end;
                   if Handle<0
                     then
                       begin
                         ZurInfo(gx('2270:Die Datei ')+fName+#13+gx('2271:kann nicht angelegt werden.'));
                         Clear(NetFile[fnr],SizeOf(NetFile[fnr]));
                         fnr:=0;
                         exit;
                       end;
                   Handle:=-1;
                 end;
               else
                 begin
                   trace('Beim FileOpen trat Fehler '+stri(i)+' auf.'); //##
                   ZurInfo(gx('2272:Die Datei ')+fName+#13+gx('2273:kann nicht geöffnet werden.'));
                   Clear(NetFile[fnr],SizeOf(NetFile[fnr]));
                   fnr:=0;
                   exit;
                 end;
              end;
            end;
      until Handle>0;
      WFlag:=0;
      Status:=0;
      CommFileNr:=CommonFileNrHolen(sh1); // Netzweite Nummer für diese Datei merken
    end;
  //trace('fAssign: fn='+sh1+'  mit len='+stri(len)+' und fnr='+stri(fnr)); // fnr zeigen
end; {}

procedure fAssignRead(var fnr:integer; fName:string; Len:integer);
begin
  fAssignMode(fnr,fName,Len,fmOpenRead or fmShareDenyNone);
end;

procedure fAssign(var fnr:integer; fName:string; Len:integer);
var i : integer;
    st,sh1,sh2 : string;
begin
  st:=ExpandFileName(fName);
  {if Length(st)=0 then exit;
  if Copy(st,1,Length(OrigDirVz))=OrigDirVz
    then sh1:=Copy(st,Length(OrigDirVz)+1,Length(st))
    else sh1:=ExtractFileName(st);
  sh1:=Ups(sh1);  // in Großbuchstaben
   }
  sh1:=ups(ExtractFileName(st));  // nicht optimal
  sh2:=ups(ExtractFileDir(st));
  //trace('fAssign: fn='+st+'  mit len='+stri(len));
  sh1:=lefts(NetDirVz,length(NetDirVz)-7);  // dieses ist der Ausgang für alles
  if lefts(st,length(sh1))=sh1              // falls der Anfang identisch ist,
    then st:=copy(st,length(sh1)+1,255);    // dann nur den Rest merken
  sh1:=st;                    // sh1 wird in Tabelle eingetragen und geöffnet
  fnr:=0;
  for i:=1 to MaxNetFile do
    if NetFile[i].CommFileNr=0 then begin fnr:=i; break; end;
  if fnr=0
    then
      begin
        trace(gx('2274:Kein Platz zum Öffnen der Datei ')+fName);
        for i:=1 to MaxNetFile do
          if NetFile[i].CommFileNr>0 then trace(NetFile[i].FileName);
        trace(gx('2275:-Speicher voll-'));
        ZurInfo(gx('2276:Kein Platz zum Öffnen der Datei')+#13+fName);
        exit;
      end;
  FStatistik[4]:=FStatistik[4]+1;
  with NetFile[fnr] do
    begin
      CommFileNr:=0;           // Netzweite Nummer für diese Datei zunächst 0
      RecLen:=Len;             // Recordlänge merken
      Status:=0;               // R/W-Datei für normale Anwendungen
      FileName:=fName;            // Dateiname merken
      if FileExists(fName)=false
        then
          begin
            trace(gx('2277:Datei ')+fname+gx('2278: muss per create angelegt werden'));
            //Handle:=FileCreate(fName);
            //FileClose(Handle);
          end;
      repeat
        Handle:=FileOpen(fName,fmOpenReadWrite or fmShareDenyNone);
        if Handle=-1
          then
            begin
              i:=GetLastError;
              case i of
               32 : begin
                      Handle:=0;      // File-Access denied
                      Delay(100);
                    end;
               2:begin              // Datei ex. noch nicht, anlegen
                   Handle:=FileCreate(fName);
                   FileClose(Handle);
                   if Handle<0
                     then
                       begin
                         ZurInfo(gx('2279:Die Datei ')+fName+#13+gx('2280:kann nicht angelegt werden.'));
                         Clear(NetFile[fnr],SizeOf(NetFile[fnr]));
                         fnr:=0;
                         exit;
                       end;
                   Handle:=-1;
                 end;
               else
                 begin
                   trace('Beim FileOpen trat Fehler '+stri(i)+' auf.'); //##
                   ZurInfo(gx('2281:Die Datei ')+fName+#13+gx('2282:kann nicht geöffnet werden.'));
                   Clear(NetFile[fnr],SizeOf(NetFile[fnr]));
                   fnr:=0;
                   exit;
                 end;
              end;
            end;
      until Handle>0;
      WFlag:=0;
      Status:=0;
      CommFileNr:=CommonFileNrHolen(sh1); // Netzweite Nummer für diese Datei merken
    end;
  //trace('fAssign: fn='+sh1+'  mit len='+stri(len)+' und fnr='+stri(fnr)); // fnr zeigen
end;

function CommonFileNrHolen(FileName:string) : integer;  // Datei in FileTabelle eintragen und Nr holen
var i,j,mx,Leer : integer;
    FileTab : FileTabType;
    Fst : TFileStream;
begin
  i:=0;
  repeat
     if FileExists(NetDirVz+NetFileFile)=false
       then
         try
           Fst:=TFileStream.Create(NetDirVz+NetFileFile,fmCreate or fmShareExclusive);
           Fst.Free;
           i:=0;
         except
           i:=i+1; Delay(100);
           //if i=1 then trace('Datei NETFILE.NES kann nicht angelegt werden...');
           if i=100
             then
               begin
                 ZurInfo(gx('2283:Die Datei NETFILE.NES kann nicht angelegt werden.'));
                 i:=1;
                 //Application.Terminate; exit;
               end;
         end;
  until i=0;        // solange versuchen, bis Initialisierung erfolgreich
  Fst:=nil;         // nur um den Compiler zu besänftigen: keine Warnmeldung
  repeat
    try
      Fst:=TFileStream.Create(NetDirVz+NetFileFile,fmOpenReadWrite or fmShareExclusive);
      i:=0;
    except
      i:=i+1; Delay(100);
      //if i=1 then trace('muß kurz warten bis NETFILE.NES wieder frei ist...');
      if i=100
        then
          begin
            ZurInfo(gx('2284:NETFILE.NES soll geöffnet werden, allerdings hakt dort etwas.'));
            i:=1;   // nochmals warten
          end;
    end;
  until i=0;        // solange versuchen, bis Initialisierung erfolgreich
  if Fst.Size=0     // FST wurde initialisiert in Schleife oben.
    then            // ersten Eintrag schreiben, Datei initialisieren
      begin
        Clear(FileTab,SizeOf(FileTab));
        Fst.Position:=0;
        Fst.Write(FileTab,Sizeof(FileTab));
      end;
  j:=0; Leer:=0;
  mx:=Fst.Size div Sizeof(FileTab);
  for i:=1 to mx-1 do
    begin
      Fst.Position:=i*Sizeof(FileTab);
      Fst.Read(FileTab,Sizeof(FileTab));
      if (Leer=0) and
         (FileTab.OpenMap[1]=0) and (FileTab.OpenMap[2]=0)
        then Leer:=i;  // falls Neueintrag notwendig
      if FileTab.fn=FileName then begin j:=i; break; end;
    end;
  if j=0
    then
      begin
        if Leer=0 then Leer:=mx;
        Clear(FileTab,SizeOf(FileTab));
        FileTab.fn:=FileName;               // Dateiname speichern
        j:=Leer;                            // neue Position des Eintrags
        Fst.Position:=j*Sizeof(FileTab);
        Fst.Write(FileTab,Sizeof(FileTab)); // Netzweite Tabelle um diese Datei ergänzen
      end;
  Fst.Position:=j*Sizeof(FileTab);
  Fst.Read(FileTab,Sizeof(FileTab));
  if (PcNr>0) and (PcNr<=MaxNetPCs)
    then SetFlag(PcNr,FileTab.OpenMap);  // bit setzen
  //FileTab.UseCount:=FileTab.UseCount+1;  // Benutzungszähler erhöhen
  Fst.Position:=j*Sizeof(FileTab);
  Fst.Write(FileTab,Sizeof(FileTab));
  Fst.Free;
  //trace('Commonfilenr='+stri(j)+': '+Filename);
  Result:=j;          // Netzweite Nummer für diese Datei als Rückgabewert
end;

procedure CommonFileNrAustragen(CommNr:integer; PCNummer:Integer);  // austragen aus der FileTabelle  //MD 22.07.2013
var i,j,mx : integer;
    FileTab : FileTabType;
    Fst : TFileStream;
begin
  if CommNr=0 then exit;
  if FileExists(NetDirVz+NetFileFile)=false
    then exit;
  Fst:=nil;
  i:=0;
  repeat
    try
      Fst:=TFileStream.Create(NetDirVz+NetFileFile,fmOpenReadWrite or fmShareExclusive);
      i:=0;
    except
      i:=i+1; Delay(100);
      //if i=1 then trace('muß kurz warten bis NETFILE.NES wieder frei ist...');
      if i=100
        then
          begin
            ZurInfo(gx('2285:NETFILE.NES soll geöffnet werden, allerdings hakt dort etwas.'));
            i:=1;   // nochmals warten
          end;
    end;
  until i=0;        // solange versuchen, bis Initialisierung erfolgreich
  mx:=Fst.Size div Sizeof(FileTab);
  if CommNr=-1
    then   // alle geöffneten Dateien dieses PCs austragen
      begin
        if (PCNummer>0) and (PCNummer<=MaxNetPCs)                                      //MD 22.07.2013
          then
            for CommNr:=1 to mx-1 do
              begin
                Fst.Seek(CommNr*Sizeof(FileTab),0);
                Fst.Read(FileTab,Sizeof(FileTab));
                if IsSet(PcNr,FileTab.OpenMap)
                  then
                    begin
                      //trace('eine vergessene Datei schließen: '+Strip(Filetab.fn)); //XF 17.11.2014
                      trace('eine vergessene Datei schließen: '+Strip(Filetab.fn) + '. PcNr:'+stri(PcNr)+'-'+NetPCs[PcNr].Name); //##
                      ClrFlag(PCNummer,FileTab.OpenMap);  // bit löschen        //MD 22.07.2013
                      if (FileTab.OpenMap[1]=0) and (FileTab.OpenMap[2]=0)  // ist letzter PC gewesen
                        then Clear(FileTab,SizeOf(FileTab)); // Platz kann anderweitig belegt werden
                      Fst.Seek(CommNr*Sizeof(FileTab),0);
                      Fst.Write(FileTab,Sizeof(FileTab));
                    end;
              end;
      end
    else
  if CommNr<mx    // nur eine Datei austragen
    then
      begin
        Fst.Seek(CommNr*Sizeof(FileTab),0);
        Fst.Read(FileTab,Sizeof(FileTab));
        //FileTab.UseCount:=FileTab.UseCount-1;  // Benutzungszähler vermindern
        if (PCNummer>0) and (PCNummer<=MaxNetPCs)                                      //MD 22.07.2013
          then ClrFlag(PcNr,FileTab.OpenMap);  // bit löschen
        if (FileTab.OpenMap[1]=0) and (FileTab.OpenMap[2]=0)  // ist letzter PC gewesen
          then Clear(FileTab,SizeOf(FileTab)); // Platz kann anderweitig belegt werden
        Fst.Seek(CommNr*Sizeof(FileTab),0);
        Fst.Write(FileTab,Sizeof(FileTab));
        //if FileTab.UseCount=0
        if (FileTab.OpenMap[1]=0) and (FileTab.OpenMap[2]=0)  // ist letzter PC gewesen
          then                        // reorganisieren dieser Tabelle versuchen
            begin
              j:=CommNr-1;          // vor der Stelle, die gerade frei geworden ist
              for i:=CommNr+1 to mx-1 do
                begin
                  Fst.Seek(i*Sizeof(FileTab),0);
                  Fst.Read(FileTab,Sizeof(FileTab));
                  if (FileTab.OpenMap[1]>0) or (FileTab.OpenMap[2]>0)
                    then j:=i;     // suche den letzten Eintrag
                end;
              if j+1<mx
                then Fst.Size:=(j+1)*Sizeof(FileTab);  // Rest der Datei abschneiden
            end;
      end;
  Fst.Free;
end;

procedure fUnAssign(var fnr:integer);  // austragen aus der FileTabelle
var CommNr : integer;
begin
  if fnr<=0 then exit;
  FileClose(NetFile[fnr].Handle);
  CommNr:=NetFile[fnr].CommFileNr;
  Clear(NetFile[fnr],SizeOf(NetFile[fnr]));
  fnr:=0;
  CommonFileNrAustragen(CommNr, PcNr);                                          //MD 22.07.2013
end;

procedure fOpen(fnr,mode:integer);
var m,z : integer;
begin
  if fnr<=0 then exit;
  with NetFile[fnr] do
    begin
      if (Handle>0) and (mode=status) then exit;   // ist noch offen
      if Handle>0 then fClose(fnr);   // zunächst schließen, falls noch offen
      z:=0;
      repeat
        m:=fmOpenReadWrite or fmShareDenyNone;
        case mode of
         1 : m:=fmOpenRead or fmShareDenyWrite;
         2 : m:=fmOpenReadWrite or fmShareExclusive;
         3 : m:=fmOpenReadWrite or fmShareDenyWrite;  // BVz verändern
         4 : m:=fmOpenRead or fmShareDenyNone;        // BVz lesen
        end;
        Handle:=FileOpen(FileName,m);
        //trace('fOpen-Handle='+stri(handle)+'  mode='+stri(mode));
        if Handle=-1
          then
            begin
              delay(50);  // im Netz etwas abwarten, bis es weiter geht...
             { if Handle<0
                then
                  begin
                    st:='allgemeinen Zugriff';
                    case mode of
                     1 : st:='Lese-Zugriff';
                     2 : st:='exclusiven Zugriff';
                    end;
                    ZurInfo('Die Datei '+FileName+#13+
                            'kann im Moment nicht für '+st+
                            #13'geöffnet werden.');
                  end; }
              Handle:=-1;
              z:=z+1;
            end;
      until Handle>0;
      WFlag:=0;
      Status:=Mode;
      if z>0 then trace(Stri(z)+gx('2286: mal fOpen versucht bei ')+FileName);
    end;
end;

procedure fClose(fnr:integer);
begin
  if fnr<=0 then exit;
  with NetFile[fnr] do
    begin
      if Handle=0 then exit;
      //fFlush(fnr);
      Application.ProcessMessages;
      FileClose(Handle);
      Handle:=0;
    end;
end;

procedure fErase(var fnr:integer);
begin
  if fnr<=0 then exit;
  fClose(fnr);
  with NetFile[fnr] do
    begin
      Application.ProcessMessages;
      DeleteFile(FileName);
      Handle:=0;
      CommonFileNrAustragen(CommFileNr, PcNr);                                  //MD 22.07.2013
    end;
  Clear(NetFile[fnr],SizeOf(NetFile[fnr]));
  fnr:=0;
end;

procedure fSeek(fnr:integer; po: integer);
begin
  if fnr<=0 then exit;
  FileSeek(NetFile[fnr].Handle,po*NetFile[fnr].RecLen,0);
end;

procedure fFlush(fnr:integer);
//var ph : PHandle;
begin
  if fnr<=0 then exit;
  FlushFileBuffers(NetFile[fnr].Handle);
  //fclose(fnr);
  //fopen(fnr,0);
  //New(ph);
  //duplicatehandle(Application.Handle,Netfile[fnr].Handle,Application.Handle,ph,0,true,0);
  //CloseHandle(ph^);
  NetFile[fnr].WFlag:=0;
end;

procedure fWrite(fnr:integer; var buf);
//var i : integer;
begin
  if fnr<=0 then exit;
  fBlockWrite(fnr,buf,1);
  //i:=FileWrite(NetFile[fnr].Handle,buf,NetFile[fnr].RecLen);
  //if i<>NetFile[fnr].RecLen
  //  then trace('Schreibfehler, nur '+stri(i)+' Bytes geschrieben');
  {if NetWorkFlag then fFlush(fnr) else} NetFile[fnr].WFlag:=1;
end;

procedure fRead(fnr:integer; var buf);
//var i,j,err,z : integer;
begin
  if fnr<=0 then exit;
  fBlockread(fnr,buf,1); // liest den gewünschten Datensatz ein, evtl. mehrfach-lesen
  {j:=NetFile[fnr].RecLen;
  z:=0; err:=0;
  repeat
    i:=FileRead(NetFile[fnr].Handle,buf,j);
    if i<=0
      then
        begin
          err:=GetLastError;
          //trace('read-error genauer prüfen: err='+stri(err));
          i:=-1;
          z:=z+1;
          case err of
           33 : i:=-2;   // Netzwerk verweigert
            5 : i:=-2;   // Netzwerk verweigert
           {1L        ERROR_INVALID_FUNCTION
           2L        ERROR_FILE_NOT_FOUND
           3L        ERROR_PATH_NOT_FOUND
           4L        ERROR_TOO_MANY_OPEN_FILES
           5L        ERROR_ACCESS_DENIED
           6L        ERROR_INVALID_HANDLE
           7L        ERROR_ARENA_TRASHED
           8L        ERROR_NOT_ENOUGH_MEMORY

           9L        ERROR_INVALID_BLOCK
           10L       ERROR_BAD_ENVIRONMENT
           11L       ERROR_BAD_FORMAT
           12L       ERROR_INVALID_ACCESS
           13L       ERROR_INVALID_DATA
           14L       ERROR_OUTOFMEMORY
           15L       ERROR_INVALID_DRIVE
           16L       ERROR_CURRENT_DIRECTORY
           17L       ERROR_NOT_SAME_DEVICE
           18L       ERROR_NO_MORE_FILES
           19L       ERROR_WRITE_PROTECT
           20L       ERROR_BAD_UNIT
           21L       ERROR_NOT_READY
           22L       ERROR_BAD_COMMAND
           23L       ERROR_CRC
           24L       ERROR_BAD_LENGTH
           25L       ERROR_SEEK

           26L       ERROR_NOT_DOS_DISK
           27L       ERROR_SECTOR_NOT_FOUND
           28L       ERROR_OUT_OF_PAPER
           29L       ERROR_WRITE_FAULT
           30L       ERROR_READ_FAULT
           31L       ERROR_GEN_FAILURE
           32L       ERROR_SHARING_VIOLATION
           33L       ERROR_LOCK_VIOLATION
           34L       ERROR_WRONG_DISK
           36L       ERROR_SHARING_BUFFER_EXCEEDED
           38L       ERROR_HANDLE_EOF
           39L       ERROR_HANDLE_DISK_FULL
           131       Error negativ seek
           {}
  {         0 : begin
                  i:=-3;   // keine Daten
                  if z>=10 then i:=0;  // sonst gibt es einen Absturz!
                end;
           else trace('unbekannter Fehler in FileRead: fnr='+stri(fnr)+' err='+stri(err));
          end;
          Sleep(10);
        end;
  until i>=-1;
  if i<>j then trace('Read: nur '+stri(i)+' Bytes gelesen');
  if i<>j then Clear(buf,j);                 // Fehlerfall, auf #0 korrigieren
  if z>0 then trace('Read mehrfach gelesen: '+stri(z)+'  err='+stri(err)+' '+NetFile[fnr].FileName);
  {}
end;

procedure fBlockWrite(fnr:integer; var buf; len:integer);
var i, RL: Integer;
    P: PByte;
    //c80 : char80;
begin
  if fnr<=0 then exit;

  //DJ9MD Beginn
  RL := NetFile[fnr].RecLen;
  if VerschluesselFlag
    then    // führt Verschlüsselung im Originalspeicher durch
      begin
        //trace('write1='+c80);
        p:= Addr(buf);
        For i:= 0 to len -1 do
          Begin
            VerschluesselnPtr(p, RL);
            inc(p, RL);
          end;
        //trace('write2='+c80);
      end;
  //DJ9MD Ende {}
  FileWrite(NetFile[fnr].Handle,buf,len*NetFile[fnr].RecLen);
  if VerschluesselFlag
    then    // wieder in Originalzustand bringen, Datensatz wird weiter verwendet
      begin
        p:= Addr(buf);
        For i:= 0 to len -1 do
          Begin
            EntschluesselnPtr(p, RL);
            inc(p, RL);
          end;
      end;
  NetFile[fnr].WFlag:=1;
end;

procedure fBlockRead(fnr:integer; var buf; len:integer);
var i,j,h,k,z : integer;
    po : integer;
    b : Pbyte;
    t,rl : integer;
    p : Pbyte;
    hs : THandleStream;
    //c80 : char80 absolute buf;
begin
  if fnr<=0 then exit;
  j:=len*NetFile[fnr].Reclen;
  hs:=THandleStream.Create(NetFile[fnr].Handle);
  if j>hs.Size
    then j:=hs.Size;   // umgesetzt: geht doch nicht größer!    06.01.2005
  po:=hs.Position;
  h:=j;
  //if h>$ffff then h:=$ffff;
  i:=hs.Read(buf,h);
  if i<j
    then       // in weiteren Schritten den Rest lesen versuchen
      begin
        if po+h>hs.Size
          then trace(gx('2287:über Ende hinaus zu lesen versucht bei ')+NetFile[fnr].FileName);
        z:=0;
        repeat
          b:=Addr(buf);
          Inc(b,i);   //gelesene Bytes dazu
          h:=j-i;     // Restbytes noch zu lesen
          hs.Position:=po+i;  // neu positionieren, falls es Fehler gegeben hat
          k:=hs.Read(b^,h);   // die fehlenden Bytes lesen versuchen

          if k>0
            then i:=i+k    // habe im 2.Versuch gelesen
            else
              begin
                z:=z+1;
                if z<20
                  then Sleep(30) // etwas warten, geht gleich weiter...
                  else break;     // erfolglos, kein weiteres Lesen möglich, Datei zu kurz?
              end;
        until i>=j;        // evtl. mehrere Versuche starten
        if i>=j
          then //trace('blockread: per Folgeschritt eingelesen, Lesefehler verhindert, z='+Stri(z))
          else trace('blockread: nur '+Stri(i)+' von '+Stri(j)+' Bytes lesbar. z='+Stri(z)); //##
      end;
  hs.Free;

  {i:=FileRead(NetFile[fnr].Handle,buf,j);
  if i<j
    then       // in weiteren Schritten den Rest lesen versuchen
      begin
        repeat
          b:=Addr(buf);
          Inc(b,i);   //gelesene Bytes dazu
          h:=j-i;     // Restbytes noch zu lesen
          k:=FileRead(NetFile[fnr].Handle,b^,h);   // die fehlenden Bytes lesen versuchen
          if k>0
            then i:=i+k    // habe im 2.Versuch gelesen
            else break;    // erfolglos, kein weiteres Lesen möglich, Datei zu kurz?
        until i>=j;        // evtl. mehrere Versuche starten
        if i>=j
          then trace('blockread: per Folgeschritt eingelesen, Lesefehler verhindert')
          else trace('blockread: nur '+Stri(i)+' von '+Stri(j)+' Bytes lesbar.');
      end;{}

 //MD 21.11.10 Beginn
  if VerschluesselFlag
    then
      begin
        //trace(c80);
        p:=Addr(buf);
        rl:= NetFile[fnr].RecLen;
        for t:=0 to len-1 do
          begin
            EntschluesselnPtr(p,rl);
            inc(p,rl);
          end;
        //trace(c80);
      end;
 //MD Ende {}
  if i<j
    then
      begin
        Clear(buf,j);               // Fehlerfall, auf #0 korrigieren
        trace('blockread: nur '+stri(i)+' von '+Stri(j)+' Bytes gelesen bei '+NetFile[fnr].FileName);//##
      end;
end;

procedure fTeilblockWrite(fnr:integer; var buf; len:integer);
begin
  if fnr<=0 then exit;
  FileWrite(NetFile[fnr].Handle,buf,len);
  NetFile[fnr].WFlag:=1;
end;

procedure fTeilblockRead(fnr:integer; var buf; len:integer);
var i,j : integer;
begin
  if fnr<=0 then exit;
  j:=len;
  i:=FileRead(NetFile[fnr].Handle,buf,j);
  if i<j
    then
      begin
        Clear(buf,j);               // Fehlerfall, auf #0 korrigieren
        trace('blockread: nur '+stri(i)+' von '+Stri(j)+' Bytes gelesen bei '+NetFile[fnr].FileName);//##
      end;
end;

{procedure fNetRead(fnr:integer; var buf);
var i,j,err : integer;
begin
  if fnr<=0 then exit;
//  fLockFile(fnr);
  j:=NetFile[fnr].RecLen;
  repeat
    i:=FileRead(NetFile[fnr].Handle,buf,j);
    if i<=0
      then
        begin
          err:=GetLastError;
          trace('read-error genauer prüfen: err='+stri(err)+' '+NetFile[fnr].FileName);
          i:=-1;
          case err of
           33 : i:=-2;   // Netzwerk verweigert
            0 : i:=-2;   // keine Daten
           else trace('unbekannter Fehler in FileRead: fnr='+stri(fnr)+' err='+stri(err)+' '+NetFile[fnr].FileName);
          end;
        end;
  until i>=-1;
  if i<>j then trace('read: nur '+stri(i)+' Bytes gelesen');
  if i<>j then Clear(buf,j);                 // Fehlerfall, auf #0 korrigieren
//  fUnlockFile(fnr);
end;{}

procedure fTruncate(fnr:integer; pos:integer);
begin
  if fnr<=0 then exit;
  fSeek(fnr,pos);
  SetEndOfFile(NetFile[fnr].Handle);
  fFlush(fnr);
end;

function fFileSize(fnr:integer) : integer;
var {i,j : integer;
    i64 : int64;
    h64 : record l,h : integer end absolute i64;}
    fs : THandleStream;
begin
  Result:=0;
  if fnr=0 then exit;
  if NetFile[fnr].Handle=0 then exit;
  fs:=THandleStream.Create(NetFile[fnr].Handle);
  Result:=fs.Size;
  fs.Free;
  Result:=Result div NetFile[fnr].RecLen;

  //Result:=FileSeek(NetFile[fnr].Handle,0,2);  // dieses setzt den Zeiger um
  {j:=GetFileSize(NetFile[fnr].Handle,addr(i));  // 64 Bit, i=obere 32Bit
  if i=0
    then Result:=j div NetFile[fnr].RecLen      // nur für Dateien bis 2,1 GByte korrekt
    else                                        // erweitert 09.05.2005
      begin
        h64.l:=j; h64.h:=i;                     // umspeichern für beliebig große Dateien
        Result:=i64 div NetFile[fnr].RecLen;
      end;}
end;

procedure fLockFile(fnr:integer);
begin
  repeat
  until LockFile(NetFile[fnr].Handle,0,0,1,0);  // nur ein Byte ab Pos.0 sperren
end;

procedure fUnlockFile(fnr:integer);
begin
  fFlush(fnr);
  UnLockFile(NetFile[fnr].Handle,0,0,1,0);      // nur ein Byte ab Pos.0 lösen
end;

procedure fUnAssignAll;
var i,j : integer;
begin
  for i:=1 to MaxNetFile do
    if NetFile[i].CommFileNr>0 then begin j:=i; fUnAssign(j); end;
end;

procedure fCloseAll;
var i : integer;
begin
  for i:=1 to MaxNetFile do
    if NetFile[i].Handle>0 then fClose(i);  // falls noch offen, dann schließen
end;

procedure fFlushAll;
var i : integer;
begin
  for i:=1 to MaxNetFile do
    if NetFile[i].Handle>0 then fFlush(i);
end;

procedure ReadDatenSatz(fnr,nr:integer; var Satz);
begin
  if fnr=0 then exit;
  if (nr<=0) or (nr>=fFileSize(fnr))
    then Clear(Satz,NetFile[fnr].RecLen)
    else
      begin
        fSeek(fnr,nr);
        fRead(fnr,Satz);
      end;
end;

procedure WriteDatenSatz(fnr,nr:integer; var Satz);
var buf : Pointer;
  ppp : integer;
begin
  if fnr=0 then exit;
  if nr<=0 then exit;
  if nr>fFileSize(fnr)
    then                        // freie Stellen mit definiertem Inhalt versehen
      begin
        ppp:=fFileSize(fnr);
        if nr>fFileSize(fnr)+10
          then
            begin
              ZurInfo(gx('2288:Schreiben auf Satznummer ')+IntToStr(nr)+gx('2289: abgelehnt!'));
              exit;
            end;
        GetMem(buf,NetFile[fnr].RecLen);  // Speicher holen
        Clear(buf^,SizeOf(buf^));
        while nr>fFileSize(fnr) do
          begin
            fSeek(fnr,fFileSize(fnr));
            fWrite(fnr,buf^);
          end;
        FreeMem(buf);
      end;
  fSeek(fnr,nr);
  fWrite(fnr,Satz);
end;

procedure InsertDatenSatz(fnr:integer; var kunr; var satznr:integer);
var i,mx : integer;
    Satz : Pointer;
    c8 : record nr,nextplace : integer; end;
begin
  // Diese Routine geht davon aus, daß der Primärschlüssel als Integer-Wert an
  // der ersten Stelle eines Satzes gespeichert wird. Sobald der Schlüssel in
  // einem Dateisatz 0 ist, wird der Nullsatz in 4 weiteren Bytes als verkettete
  // Liste organisiert und für die Insert-Prozedur zur Verfügung gestellt.
  // Die Delete-Prozedur wiederum trägt freigemachte Datensätze in die Liste ein
  mx:=NetFile[fnr].RecLen;
  if mx<8 then mx:=8;    // mindestens Platz für c8
  GetMem(Satz,mx);  // Speicher holen
  repeat until Netlock(fnr,0,0);
  fSeek(fnr,0);
  fRead(fnr,Satz^);
  Move(Satz^,c8,Sizeof(c8));
  satznr:=c8.nextplace;
  if satznr>=fFileSize(fnr)
    then
      begin  // fehlerhaften Zeiger gefunden. Selbstreparatur durchführen
        satznr:=0;
        c8.nr:=0;       // den Zeiger löschen!
        Move(c8,Satz^,Sizeof(c8));
        fSeek(fnr,0);
        fWrite(fnr,Satz^);
      end;
  if satznr<=0
    then satznr:=fFileSize(fnr)           // kein freigemachter Block vorhanden
    else
      begin                      // freigemachten Block verwenden und austragen
        fSeek(fnr,satznr);
        fRead(fnr,Satz^);
        Move(Satz^,c8,Sizeof(c8));
        i:=c8.nextplace; if i>fFileSize(fnr) then i:=fFileSize(fnr);
        fSeek(fnr,0);
        fRead(fnr,Satz^);
        Move(Satz^,c8,Sizeof(c8));
        c8.nextplace:=i;
        Move(c8,Satz^,Sizeof(c8));
        fSeek(fnr,0);
        fWrite(fnr,Satz^);
      end;
  Clear(Satz^,mx);
  c8.nextplace:=0;
  Move(kunr,c8.nr,4);  // in gewünschter Notation speichern, beliebig pro Datei
  fSeek(fnr,satznr);
  fWrite(fnr,Satz^);
  fFlush(fnr);
  NetUnlock(fnr,0,0);
  FreeMem(Satz);       // gibt den Speicher mit der angegebenen Größe wieder frei
end;

procedure DeleteDatenSatz (fnr,nr : integer); // fnr=filenr, nr=satznr
    var mx : integer;
        Satz : Pointer;
        c8,c8neu,c8alt : record nr,nextplace : integer; end;
    begin
      if nr<=0
      then exit;

      mx:=NetFile[fnr].RecLen;

      if mx<8
      then mx:=8;    // mindestens Platz für c8

      GetMem(Satz,mx);  // Speicher holen
      try
        if nr>0
          then
            begin
              fSeek(fnr,nr);            // Nullsatz darf nicht gelöscht werden!
              fRead(fnr,Satz^);
              Move(Satz^,c8,Sizeof(c8));
              if c8.nr=0
              then nr:=0;
            end;
        if nr>0
          then
            begin
              WaitNetlock(fnr,0,0);
              try
                fSeek (fnr,0);
                fRead (fnr,Satz^);
                Move(Satz^,c8alt,Sizeof(c8alt));
                c8neu.nr:=0;
                c8neu.nextplace:=nr;    // freigemachten Satz merken
                Move(c8neu,Satz^,Sizeof(c8neu));
                fSeek (fnr,0);
                fWrite(fnr,Satz^);
                Clear(Satz^,mx);
                c8alt.nr:=0;
                Move(c8alt,Satz^,Sizeof(c8alt));
                fSeek (fnr,nr);
                fWrite(fnr,Satz^);
                fFlush(fnr);
              finally
                NetUnlock(fnr,0,0);
              end;
            end;
      finally
        FreeMem(Satz);
      end;
    end;

procedure InsertIntegerSatz(fnr:integer; kunr: integer; var satznr:integer);
begin
  Swap4(kunr,kunr);                   // zunächst auf MSB-LSB-Notation tauschen
  InsertDatenSatz(fnr,kunr,satznr);   // und dann einfügen
end;

function GetFileStand(fnr:integer) : integer;
//var FileTime : TFileTime;
begin
  Result:=0; if fnr=0 then exit;
  fOpen(fnr,0);
  //GetFileTime(THandle(NetFile[fnr].Handle), nil, nil, @FileTime);

  //trace('FileGetDate['+stri(fnr)+']='+NetFile[fnr].FileName+'='+
  //    stri(FileTime.dwLowDateTime)+'/'+stri(FileTime.dwHighDateTime)); // prüfen, ob Zahl sich ändert

  Result:=FileGetDate(NetFile[fnr].Handle);
  //trace('FileGetDate['+stri(fnr)+']='+NetFile[fnr].FileName+'='+stri(Result)); // prüfen, ob Zahl sich ändert
  //fClose(fnr);
end;

procedure SetFileStand(fnr:integer; Stand:integer);
begin
  if fnr=0 then exit;
  fOpen(fnr,0);
  fFlush(fnr);
  FileSetDate(NetFile[fnr].Handle,Stand);
  fClose(fnr);
end;

function DirSize(st:string):int64;
var h : integer;
    Dir : TSearchRec;
begin
  Result:=0;
  if Rights(st,1)='.' then exit;
  if Rights(st,1)<>'\' then st:=st+'\';
  h:=FindFirst(st+'*.*',faArchive or faDirectory or faReadOnly,Dir);
  while h=0 do
    begin
      try
        if Dir.Attr=faDirectory
          then Result:=Result+DirSize(st+Dir.Name)
          else Result:=Result+Dir.Size;
        h:=FindNext(Dir);   // weitermachen
      except
        h:=1;
      end;
    end;
  FindClose(Dir);
end;

//MD 21.11.10 Beginn
Procedure VerschluesselnPtr(PB:PByte; len:Integer);
var I : Integer;
    w : word;
    N : Byte;
Begin
  for I:= 0 to len -1 do
    Begin
      N := PB^;
      w:=(n xor $33) shl 5;
      n:=Lo(w) or hi(w);
      {asm
        rol N, 2;
        xor N, $CC;
        rol N, 3
      end;}
      PB^:= N;
      inc(PB, 1);
    end;
end;

Procedure EntschluesselnPtr(PB:PByte; len:Integer);
var I : Integer;
    w : word;
    N : Byte;
Begin
  for I:= 0 to len -1 do
    Begin
      N := PB^;
      w:=n shl 3;
      n:=Lo(w) or hi(w);
      n:=n xor $33;
      {asm
        ror N, 3;
        xor N, $CC;
        ror N, 2
      end;}
      PB^:= N;
      inc(PB, 1);
    end;
end;

Procedure VerschluesselnBuf(var buf; len:Integer);
var I : Integer;
    w : word;
    N : Byte;
    PB : PByte;
Begin
  PB:=Addr(buf);
  for I:= 0 to len -1 do
    Begin
      N := PB^;
      w:=(n xor $33) shl 5;
      n:=Lo(w) or hi(w);
      {asm
        rol N, 2;
        xor N, $CC;
        rol N, 3
      end;}
      PB^:= N;
      inc(PB, 1);
    end;
end;

Procedure EntschluesselnBuf(var buf; len:Integer);
var I : Integer;
    w : word;
    N : Byte;
    PB : PByte;
Begin
  PB:=Addr(buf);
  for I:= 0 to len -1 do
    Begin
      N := PB^;
      w:=n shl 3;
      n:=Lo(w) or hi(w);
      n:=n xor $33;
      {asm
        ror N, 3;
        xor N, $CC;
        ror N, 2
      end;}
      PB^:= N;
      inc(PB, 1);
    end;
end;
//MD 21.11.10 Ende

//MD 01.08.2011 Beginn
procedure OpenComAnschluss(var fRiKa: Cardinal);
var i : integer;
    ComNr : string;
    ok : boolean;
    dc : Dcb;
    tiout : CommTimeOuts;
begin
   ComNr:=Strip(WFix.DruckerAnschluss[5]);   // z.B. COM1
   fRika:=CreateFile(PChar(ComNr),
                     GENERIC_READ or GENERIC_WRITE,
                     FILE_SHARE_READ or FILE_SHARE_Write,
                     nil,
                     OPEN_EXISTING,
                     0, //FILE_FLAG_WRITE_THROUGH,
                     0);
   if fRika=INVALID_HANDLE_VALUE
     then
       begin
         ZurInfo(gx('2942:Der Anschluß ')+ComNr+gx('2943: konnte nicht geöffnet werden...'));
         exit;
       end;
       if Copy(Ups(ComNr),1,3)='COM'
         then
           begin
             SetupComm(fRika,$6000,$100);
             repeat
               if GetCommState(fRika,dc)
                 then
                   begin
                     dc.BaudRate:=9600;
                     dc.ByteSize:=8;
                     dc.Parity:=NOPARITY;
                     dc.StopBits:=0; // 1 Stopbit
                     dc.EvtChar:=#0;
                     dc.XonLim:=$100;
                     dc.XoffLim:=$5800;
                     dc.Flags:=$01; // $01=binary, ohne $04=CTS-flow-control

                     //BuildCommDCB(PChar('baud=115200 parity=N data=8 stop=1'#0),dc); Routine ist defekt
                     dc.DCBlength:=Sizeof(dc);
                     ok:=SetCommState(fRika,dc);
                   end
                 else ok:=false;
                   if ok=false
                     then
                       begin
                         WinClr(gx('2944:COM-Einstellung fehlgeschlagen'));
                         WinSet(gx('2945:Die Einstellung des ')+ComNr+gx('2946:-Anschlusses ist fehlgeschlagen.'));
                         WinSet(gx('2947:Erneut versuchen ? '));
                         WinShowIcon(1,3,i);
                         ok:=i<>0;
                         if ok then begin CloseHandle(fRika); exit; end; // Aussprung
                       end;
             until ok;
           end;
       tiout.ReadIntervalTimeout:=MAXDWORD; // speziell: ohne warten aus read zurück
       tiout.ReadTotalTimeoutMultiplier:=0;
       tiout.ReadTotalTimeoutConstant:=0;
       SetCommTimeouts(fRika,tiout);
       Delay(0);
end;

procedure CloseComAnschluss (var fRiKa: Cardinal);
begin
   CloseHandle(fRika);
end;

procedure SchreibeCom(var fRiKa: Cardinal; st:astring);
var i : integer;
    z : cardinal;
begin
    i:=Length(st);
    if i>0 then WriteFile(fRika,st[1],i,z,nil);
end;

procedure WriteComEtikett(var fRiKa: Cardinal; i: Integer; Data: ProbenType; lArt: byte); // lArt:0=PI, 1=PV, 2=API
var st,sh1 : astring;
    KuSatz : KundenType;
begin
   GetKunde(GetKuNrFuerAuftrag(i,Data),KuSatz);
   //SchreibeCom('S1'#10);
   SchreibeCom(fRiKa, 'D14'#10);
   SchreibeCom(fRiKa, #10'N'#10);
   st:=GetPiKey(Data.PiDat,Data.PiLfd);
   sh1:='1'+st+'0';   // PI einlesbar über Scanlesefunktion

   SchreibeCom(fRiKa, 'B24,2,0,1,2,8,55,N,"'+sh1+'"'#10);    // Code128, ist kürzer
   case lArt of
    0 : SchreibeCom(fRiKa, 'A15,63,0,2,1,1,N,"PI"'#13#10);
    1 : SchreibeCom(fRiKa, 'A15,63,0,2,1,1,N,"PV"'#13#10);
    2 : SchreibeCom(fRiKa, 'A15,63,0,2,1,1,N,"API"'#13#10);   // ES 09.01.2016
   end;
   SchreibeCom(fRiKa, 'A15,92,0,2,1,1,N,"'+Copy(st,1,2)+'"'#13#10);
   SchreibeCom(fRiKa, 'A52,58,0,3,1,2,N,"'+Copy(st,3,2)+'"'#13#10);  // statt bei 60
   SchreibeCom(fRiKa, 'A94,58,0,4,1,2,N,"'+Copy(st,5,2)+'"'#13#10);  // statt bei 118
   SchreibeCom(fRiKa, 'A150,58,0,4,1,2,N,"'+Copy(st,7,4)+'"'#13#10);  // statt bei 178
   {sh1:=ConvertWinToDos(Strip(Data.Charge1));
   sh1:=Copy(sh1,1,16);   // auf 16 gekürzt
   for j:=1 to Length(sh1) do if sh1[j]='"' then sh1[j]:=' ';
   SchreibeCom('A15,135,0,2,1,1,N,"'+sh1+'"'#13#10);}

   st:=ConvertWinToDos(Strip(KuSatz.KKuerzel))+' ';
   st:=Lefts(st,16);
   SchreibeCom(fRiKa, 'A15,140,0,2,1,1,N,"'+st+'"'#13#10);  // urspr. A15,162,0,2,1,1,N,"

   SchreibeCom(fRiKa, 'P1'#10);
end;                            {##}
//MDA 01.08.2011 Ende

procedure TNetSub.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  fInfoListe := TStringlist.Create;
end;

procedure TNetSub.FormDestroy(Sender: TObject);
begin
  fInfoListe.Free;
end;

{ TErrInfo }

constructor TErrInfo.CreateErrInfo;
begin
  inherited Create;
  FprpInfoTextList := TStringList.Create;
end;

destructor TErrInfo.Destroy;
begin
  FprpInfoTextList.Free;
  inherited;
end;


procedure TErrInfo.DoError(aNetSub: TNetSub);
begin
  if Assigned(onExtraErrInfo) then
    onExtraErrInfo(self);
  if not Assigned(onNetSubErrInfoFn) then
    raise Exception.Create(TErrInfo.ClassName + ' -> Parameter: "aNetSub" darf nicht nil sein!');
  onNetSubErrInfoFn(aNetSub);
end;

{ TExtraPara }

constructor TExtraPara.createExtraPara1(aParaList : TStringlist;aLockErrInfoFn: TLockErrInfoFn;
  aNetSubErrInfoFn: TNetSubErrInfoFn = nil);
begin
  inherited create();
  self.FprpParaList := aParaList;
  self.FprpErrInfo := TErrInfo.CreateErrInfo();
  self.FprpErrInfo.FonLockErrInfo := aLockErrInfoFn;
  self.FprpErrInfo.FonNetSubErrInfoFn := aNetSubErrInfoFn;
end;

constructor TExtraPara.createExtraPara2(aParaList: TStringlist;
  aMsgWin: THandle);
begin
  inherited create();
  self.FprpParaList := aParaList;
  self.prpMsgWin := aMsgWin;
end;

destructor TExtraPara.Destroy;
begin
  if Assigned(FprpErrInfo) then
    FprpErrInfo.Free;
  inherited;
end;

initialization
//*****************************************************************************

  clear(NetFile,SizeOf(NetFile));  // die interne Datei-Liste löschen

  {s.d.g.}
end.
