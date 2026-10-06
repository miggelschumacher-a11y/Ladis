{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 02.08.2002   neue Version ohne fnr, mit TFilestream
  Alle Routinen zur BVerz-Verwaltung, die als Instanz erzeugt werden können}

//Historie:
//MD 19.11.2012 Fehlerbeseitung in der Prozedur "GetTeilSatznrListe"

unit MVz;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, Typen;
type
  TMVerz = class(TObject)
    procedure Assign(fName:string; fl,fa:byte);
    procedure Unassign;
    function Lock(aLockFailFn: TLockFailFn = nil):Boolean;overload;
    function Lock(aQuickFlag : Boolean):Boolean;overload;
    procedure UnLock;overload;
    procedure UnLock(aQuickFlag : Boolean);overload;
    function OpenRead:Boolean;
    function Refresh:Boolean;
    procedure Save;
    procedure Init;
    function  ReadInt   (kyy:integer) : integer;
    procedure InsertInt (kyy:integer; kynr: integer);
    function  InsertIntTemp(kyy:integer; kynr: integer) : boolean;
    procedure DeleteInt (kyy:integer; kynr: integer);
    procedure FirstInt  (var kyy,kynr:integer; var found:boolean);
    procedure NextInt   (var kyy,kynr:integer; var found:boolean);
    procedure LastInt   (var kyy,kynr:integer; var found:boolean);
    procedure BackInt   (var kyy,kynr:integer; var found:boolean);
    procedure SearchInt (var kyy,kynr:integer; var found:boolean);
    function  ReadStr   (kyy:astring) : integer;
    procedure InsertStr (kyy:astring; kynr: integer);
    function  InsertStrTemp(kyy:astring; kynr: integer) : boolean;
    procedure DeleteStr (kyy:astring; kynr: integer);
    procedure DeleteStrEx (aKey:astring; aSatzNr: integer);
    procedure FirstStr  (var kyy:astring; var kynr:integer; var found:boolean);
    procedure NextStr   (var kyy:astring; var kynr:integer; var found:boolean);
    procedure LastStr   (var kyy:astring; var kynr:integer; var found:boolean);
    procedure BackStr   (var kyy:astring; var kynr:integer; var found:boolean);
    procedure SearchStr (var kyy:astring; var kynr:integer; var found:boolean);
    procedure SearchStrOld(var kyy:astring; var kynr:integer; var found:boolean);
    procedure GetFieldCopy(var NeuMem : TMemoryStream);
    procedure GetFieldText(var pch : PChar);
    procedure GetSatznrListe(ms:TMemoryStream);
    procedure GetStlListe(Stl:TStringlist);
    procedure GetTeilSatznrListe(st:astring; GueltigLen:integer; ms:TMemoryStream);
    procedure SetQuickFlag(Flag:boolean);
    procedure SetTraceFlag(Flag:boolean);

    private

    Mms       : TMemoryStream;
    fs        : TFileStream;  // öffnen und schließen jeweils nach Wunsch
    FormArt   : byte;         // 0=integer, 1=Upper-String, 3=UpLowString
    FormLen   : byte;         // Länge des 1.Teils, danach folgt Int-Zeiger
    AktStand  : integer;      // aktuelle Datum+Uhrzeit der Datei
    QuickFlag : boolean;
    TraceFlag : boolean;
    fMsgReceiver : THandle;
    procedure GetIntWert(index:integer; var kyy,kynr:integer);
    function  GetStrString(kyy:astring) : astring;
    procedure GetStrWert(index:integer; var kyy:astring; var kynr:integer);

    public
    FileName  : string;
    Anzahl   : integer;
    destructor Destroy;override;
    property MsgReceiver: THandle read fMsgReceiver write fMsgReceiver;
  end;

type
    piType = record sn:integer; key:integer; end;
    PpiType = ^piType;
    psType = record sn:integer; key: array [1..80] of ansichar; end;
    PpsType = ^psType;

implementation

uses
  Sonstig, Calls, NetzIO, uStringlistEx, uString;


procedure TMVerz.GetIntWert(index:integer; var kyy,kynr:integer);
var pi : ^piType;
begin
  kyy:=0; kynr:=0;
  if index>=anzahl then exit;
  pi:=Mms.Memory;
  if index>0 then Inc(pi,index);
  kynr:=pi^.sn;
  kyy:=pi^.key;
end;

function TMVerz.GetStrString(kyy:astring) : astring;
var i : integer;
    st : shortstring;
begin
  st:=kyy;
  if FormArt=1 then
    st:=NoUmlaute(st);    // ohne Blanks und Umlaute
  for i:=1 to length(st) do if st[i]<' ' then st[i]:=' ';
  Result:=Copy(st+Space(FormLen),1,FormLen);
end;

procedure TMVerz.GetStrWert(index:integer; var kyy:astring; var kynr:integer);
var ps : ^psType;
    p : ^byte absolute ps;
begin
  kyy:=''; kynr:=0;
  if index>=anzahl then exit;
  p:=Mms.Memory;
  if index>0 then Inc(p,index*(Formlen+4));
  kynr:=ps^.sn;
  kyy:=Copy(ps^.key,1,FormLen);
end;

procedure TMVerz.Assign(fName:string; fl,fa:byte);
begin
  //trace('Assign '+fName);
  Mms:=TMemoryStream.Create;
  FileName:=fName;
  if fa=0 then fl:=4; // integer = 4 Bytes
  if fl>80 then begin trace('Schlüssellänge zu groß.'); fl:=80; end;  //##
  Anzahl:=0;
  FormArt:=fa;
  FormLen:=fl;
  QuickFlag:=false;
  TraceFlag:=false;
  if FileExists(fName)=false
    then
      begin
        fs:=nil;
        try
          fs:=TFileStream.Create(fName,fmCreate or fmShareExclusive);
          Save;                       // erstmaliges Anlegen
        except
          fs:=nil;
        end;
      end;
  AktStand:=0;                       // auf 0 setzen, damit refresh einliest
  Refresh;
end;

procedure TMVerz.Unassign;
begin
  if fs<>nil then fs.Free;
  fs:=nil;
  if Mms=nil then exit;    // wurde nicht initialisiert...
  Mms.SetSize(0);          // hier nicht mehr
  Mms.Free;
  Mms:=nil;
end;

function TMVerz.Lock(aQuickFlag : Boolean):Boolean;
begin
  result := Lock;
  QuickFlag := true;
end;

function TMVerz.Lock(aLockFailFn: TLockFailFn = nil):Boolean;
var i,l,mx,z : integer;
begin
  result := true;
  if fs<>nil then fs.Free;  // 31.05.2007, gab Abstürze
  if TraceFlag then Trace('in Lock '+Filename);  //##
  z:=0;
  repeat
    fs:=nil;
    try
      fs:=TFileStream.Create(FileName,fmOpenReadWrite or fmShareExclusive);
    except
      if TraceFlag then Trace('Lock-Exception z='+Stri(z));  //##
      fs:=nil; z:=z+1;
      Sleep(50);
//      if z=100
      // MS 05.10.2020
      if z=200
        then
          begin
            trace('Warte in Mvz.Lock '+Filename);  //##
            result := false;

            if(Assigned(aLockFailFn))
            then begin
              aLockFailFn('Lock-Fehler in ' + ExtractFileName(FileName));
              exit;
            end;

            if (MsgReceiver > 0) then
            begin
              PostMessage(MsgReceiver, cMsgInfo, Integer(self), Integer(PChar(ExtractFileName(FileName))));
              Application.ProcessMessages;
            end
            else
            begin
              if Application.MessageBox(PChar(gx('2197:Datenzugriff auf ')+FileName+gx('2198: z.Zt. nicht möglich. Weiter warten?')),PChar(gx('2199:Netzwerk-Problem')),mb_YesNo)=idYes
              then
              else Application.MessageBox(PChar(gx('2200:Abbrechen ist an dieser Stelle nicht möglich')),PChar(gx('2201:Netzwerk-Problem')),mb_Ok);
            end;//if

            z:=0;
          end;
    end;
  until fs<>nil;
  if TraceFlag then Trace('Lock beendet, z='+Stri(z)+' fs.size='+Stri(fs.Size)); //##
  if z>=20
    then trace('in Mvz.Lock '+Filename+' '+Stri(z)+'x gewartet');  //##
                  // jetzt automatisch aktualisieren, falls nötig
                  // exclusiv-Zugriff ist hier hergestellt
  if fs.Size<4
    then
      begin
        i:=0;              // ex. noch nicht
        trace('Datei '+Filename+' ex. nicht, war aber schon vorhanden.');  //##
      end
    else
      begin
        fs.Position:=0;
        fs.Read(i,4);
      end;

  if TraceFlag
  then Trace('Lock: i='+Stri(i)+', aktstand='+Stri(AktStand)); //##

  if (i=AktStand) and (i<>-1)
  then exit;  // ist bereits eingelesen, aber fs offen lassen mit r/w-Zugriff

  AktStand:=i;           // aktuelle lfd-Zugriffsnummer merken
  FStatistik[1]:=FStatistik[1]+1;

  Mms.Size:=0;
  Anzahl:=0;
  if fs.Size>4
    then
      begin
        fs.Position:=4;
        l:=FormLen+4;
        mx:=(fs.Size-4) div l;  // Anzahl Datensätze in der Datei
        Anzahl:=mx;
        i:=(((mx*l) div 4096) +1)*4096;
        if TraceFlag then Trace('Lock: Anzahl='+Stri(Anzahl)+' l='+Stri(l)+' i='+Stri(i));  //##

        Mms.Setsize(i);  // auf 4-KB-Block aufrunden, Anzahl als Zeiger
        if TraceFlag then Trace('Lock: mms.size='+Stri(mms.size)); //##
        if Mms.Size<i
          then trace('Memory nicht einstellbar bei '+Filename);  //##
        Mms.CopyFrom(fs,fs.Size-4);  // liest die Datei komplett ein
        if TraceFlag then Trace('Lock: mms.size='+Stri(mms.size)); //##
      end;
end;

procedure TMVerz.UnLock;
begin
  if TraceFlag then Trace('UnLock:');  //##
  if TraceFlag and (fs<>nil) then trace('fs.size='+Stri(fs.size)); //##
  if fs<>nil then fs.Free;
  fs:=nil;
end;

procedure TMVerz.UnLock(aQuickFlag : Boolean);
begin
  UnLock;
  QuickFlag := aQuickFlag;
end;

function TMVerz.OpenRead:Boolean;
var
  z : integer;
begin
  result := true;
  z:=0;
  repeat
    fs:=nil;
    try
      fs:=TFileStream.Create(FileName,fmOpenRead or fmShareDenyWrite); // zum Lesen öffnen
    except
      fs:=nil;
      z:=z+1;
      Sleep(100);                                                               //MD 27.03.2012
//      if z=100     // 10 Sekunden warten
      // MS 05.10.2020
      if z=200     // 20 Sekunden warten
        then
          begin
            trace('Warte in Mvz.OpenRead '+FileName+' am/um '+DateTimeToStr(Now)); //##

            if (MsgReceiver > 0) then
            begin
              result := false;
             // s := 'TMVerz.OpenRead';
              //TString.StaticSendString()
            //  PostMessage(MsgReceiver, cMsgInfo, Integer(self), Integer(PChar('TMVerz.OpenRead')));
              Application.ProcessMessages;
            end
            else
            begin
              if Application.MessageBox(PChar(gx('2202:Datenzugriff auf ')+FileName+gx('2203: z.Zt. nicht möglich. Weiter warten?')),PChar(gx('2204:Netzwerk-Problem')),mb_YesNo)=idYes
                then
                else Application.MessageBox(PChar(gx('2200:Abbrechen ist an dieser Stelle nicht möglich')),PChar(gx('2201:Netzwerk-Problem')),mb_Ok); //MD 27.03.2012
            end;
            z:=0;
          end;
    end;
  until fs<>nil;
end;

function TMVerz.Refresh:Boolean;
var i,l,mx,z : integer;
begin
  result := true;
  if QuickFlag then
    exit;     // soll nicht neu eingelesen werden!

  try
    if fs = nil then
    begin
      if not OpenRead then // öffnen
      begin
        result := false;
        exit;
      end;
    end
    else
    begin
      trace('fs war belegt!');    //##
    end;

    if fs=nil then
    begin
      trace('Refresh nicht durchführbar.');
      result := false;
      exit;
    end;  //##

    z:=0;
    repeat
      if fs.Size<4
        then i:=0              // ex. noch nicht oder PC schreibt
        else
          begin
            fs.Position:=0;
            fs.Read(i,4);
            if i<0 then i:=1; // Datensalat führt sonst zum Absturz
          end;
      if i=0
        then
          begin
            z:=z+1;
            Sleep(50);
          end;
    until (i>0) or (z>=200);                    // 200x50msec = 10 Sek. max. warten
    if z>20 then trace(Stri(z)+'x gewartet auf Refresh-Zugriff bei '+Filename+' am/um '+DateTimeToStr(now)); //##
    if i=0 then trace('kein Zugriff auf '+Filename+' bei Refresh am/um '+DateTimeToStr(now));  //##
    if i=0 then begin fs.Free; fs:=nil; exit; end;  // ist gerade ungültig, weil anderer PC langsam schreibt
    if (i<>-1) and (i=AktStand)
      then begin fs.Free; fs:=nil; exit; end;       // ist noch aktuell

    AktStand:=i;           // aktuelle lfd-Zugriffsnummer merken
    FStatistik[1]:=FStatistik[1]+1;

    Mms.Size:=0;
    Anzahl:=0;
    if fs.Size>4
      then
        begin
          fs.Position:=4;      //unwichtig, wurde vorher sicher bis 4 gelesen
          l:=FormLen+4;
          mx:=(fs.Size-4) div l;  // Anzahl Datensätze in der Datei
          Anzahl:=mx;
          i:=(((mx*l) div 4096) +1)*4096;
          Mms.Setsize(i);  // auf 4-KB-Block aufrunden, Anzahl als Zeiger
          if Mms.Size<i
            then trace('Memory nicht einstellbar bei '+Filename);  //##
          Mms.CopyFrom(fs,fs.Size-4);
        end;
  finally
    FreeAndNil(fs);
  end;
end;

procedure TMVerz.Save;
var i,l : integer;
    //p : ^byte;
begin
  // Das netzwerk-gleichzeitige Schreiben wird hier über Exklusiv-Zugriff gesichert.
  // Save ist nur möglich, wenn vorher Lock aufgerufen wurde.
  if fs=nil
    then begin trace('Save '+Filename+' nicht möglich, Datei ist geschlossen.'); exit; end; //##

  if TraceFlag then trace('in Save, fs.size='+Stri(fs.Size));  //##
  if fs.Size<4
    then AktStand:=1                      // auf Anfang setzen
    else
      begin
        fs.Position:=0;
        fs.Read(AktStand,4);
        AktStand:=AktStand+1;
        if AktStand<=0 then AktStand:=1;  // wieder vorne anfangen
      end;
  l:=FormLen+4;

  fs.Size:=0;
  fs.Position:=0;
  Mms.Position:=0;
  //p:=Mms.Memory;
  i:=0;
  fs.Write(i,4);    // zunächst den Stand 0 setzen=ungültig
  if Anzahl>0
    then fs.CopyFrom(Mms,Anzahl*l);
    //fs.Write(p^,Anzahl*l);
  fs.Position:=0;
  fs.Write(AktStand,4);
  fs.Free;
  fs:=nil;
  Sleep(10);  // immer ganz kurz aussetzen, damit andere eine Lesemöglichkeit haben
  //if Fix.Fixdata.Netzwerk then fFlush(fnr);  // endgültiges Schreiben sicherstellen
  FStatistik[2]:=FStatistik[2]+1;
end;

procedure TMVerz.Init;
begin
  Lock;
  Anzahl:=0;
  Mms.Clear;
  Save;
  Unlock;
end;

function TMVerz.ReadInt (kyy:integer) : integer;
var po,bi : integer;
    pi : ^piType;
begin
  Result:=0;
  if not Refresh then // fehlte bis 16.05.02
    exit;
  FStatistik[7]:=FStatistik[7]+1;
  if Anzahl=0 then exit; // Element ist nicht vorhanden, weil leer
  bi:=1;
  while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
  po:=bi;
  repeat
    bi:=bi shr 1;
    if po>Anzahl
      then po:=po-bi
      else
        begin
          pi:=Mms.Memory;
          if po>1 then Inc(pi,po-1);
          if kyy=pi^.key
            then begin bi:=0; Result:=pi^.sn; end
            else
              if kyy>pi^.key
                then po:=po+bi
                else po:=po-bi;
        end;
  until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
end;

procedure TMVerz.InsertInt (kyy:integer; kynr: integer);
begin
  //trace('vor lock');
  Lock;
  //trace('vor insertinttemp('+stri(kyy)+'/'+stri(kynr)+')');
  if InsertIntTemp(kyy,kynr)
    then
      begin
        //trace('vor save');
        Save;
      end;
  //trace('vor unlock');
  Unlock;
  //trace('fertig insertint');
end;

function TMVerz.InsertIntTemp(kyy:integer; kynr: integer):boolean; {##} // nur für Reorg
var j,bi,po : integer;
    p,pi : ^piType;
    buf : array [1..4096] of byte;
begin
  Result:=false;   // wurde nicht angefügt
  FStatistik[8]:=FStatistik[8]+1;

  if TraceFlag then trace('InsertInt, Mms.size='+Stri(Mms.Size));
  j:=Anzahl;    // ganz hinten anfügen (falls kein anderer Fall eintritt)
  if Anzahl>0
    then
      begin
        if TraceFlag then trace('InsertInt, Anzahl='+Stri(Anzahl));
        bi:=1;
        while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
        po:=bi;
        if TraceFlag then trace('InsertInt, bi='+Stri(bi));
        repeat
          bi:=bi shr 1;
          if po>Anzahl
            then po:=po-bi
            else
              begin
                pi:=Mms.Memory;
                if TraceFlag then trace('InsertInt#2, pi='+IntToStr(Integer(pi)));
                if po>1 then Inc(pi,po-1);
                if TraceFlag then trace('InsertInt#3, pi='+IntToStr(Integer(pi)));
                if (kyy=pi^.key) and (kynr=pi^.sn)
                  then begin bi:=0; j:=-1; po:=Anzahl+1; end // entschieden: schon drin
                  else
                    if (kyy>pi^.key) or ((kyy=pi^.key) and (kynr>pi^.sn))
                      then po:=po+bi
                      else po:=po-bi;
              end;
        until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
        if TraceFlag then trace('InsertInt#4, bi='+Stri(bi));
        if po<=Anzahl
          then         // noch nicht drin
            begin
              pi:=Mms.Memory;
              if TraceFlag then trace('InsertInt#5, pi='+IntToStr(Integer(pi)));
              if po>1 then Inc(pi,po-1);
              if TraceFlag then trace('InsertInt#6, pi='+IntToStr(Integer(pi)));
              if (kyy=pi^.key) and (kynr=pi^.sn)
                then begin j:=-1; end
                else
                  if (kyy>pi^.key) or ((kyy=pi^.key) and (kynr>pi^.sn))
                    then j:=po       // neuer Schlüssel größer als hier
                    else j:=po-1;    // neuer Schlüssel kleiner als hier
            end;
      end;
  if j>=0
    then  // Schlüssel einfügen an Stelle j (0..Anzahl)
      begin
        Anzahl:=Anzahl+1;
        if TraceFlag then trace('InsertInt#6, Anzahl='+IntToStr(Anzahl));
        //p:=Mms.Memory;
        if Anzahl*Sizeof(pi^)>Mms.Size
          then
            begin
              if TraceFlag then trace('InsertInt#7, Block hinzufügen '+Stri(Mms.Size));
              Mms.Position:=Mms.Size;
              Clear(buf,Sizeof(buf));
              Mms.Write(buf,Sizeof(buf));
              if TraceFlag then trace('InsertInt#8, Block hinzugefügt '+Stri(Mms.Size));
            end;
        pi:=Mms.Memory;
        {if p<>pi
          then
            begin
              trace('Verzeichnisspeicher wurde im Speicher verschoben: einfügen '+
                    Stri(kyy)+'/'+Stri(kynr));
            end;}
        if j>0 then Inc(pi,j);  // neu aufsuchen
        p:=pi;
        Inc(pi);
        if TraceFlag then trace('InsertInt#9, pi='+IntToStr(Integer(pi))+', p='+IntToStr(Integer(p))); //##
        if TraceFlag then trace('InsertInt#10, verschiebe '+Stri((Anzahl-j-1)*Sizeof(pi^)));
        if j<Anzahl-1
          then Move(p^,pi^,(Anzahl-j-1)*Sizeof(pi^));  // verschieben, checken ????
        if TraceFlag then trace('InsertInt#11, kynr='+Stri(kynr)+', kyy='+Stri(kyy));
        p^.sn:=kynr;
        p^.key:=kyy;  // Schlüssel ist eingefügt
        Result:=true; // anfügen war möglich
        if TraceFlag then trace('InsertInt#12, fertig.');
      end
    else trace('Schlüssel bereits vorhanden');
end;                                              {##}

procedure TMVerz.DeleteInt (kyy:integer; kynr: integer);   {##}
var i : integer;
    p,pi : ^piType;
begin
  FStatistik[8]:=FStatistik[8]+1;
  Lock;            // öffnet Datei zum Schreiben, stellt exclusiven Zugriff her, aktualisiert Daten
  pi:=Mms.Memory;
  for i:=0 to Anzahl-1 do
    if (pi^.key<kyy) or
       ((pi^.key=kyy) and (pi^.sn<kynr))
      then Inc(pi)   // Schlüssel ist größer als aktuelle Stelle
      else // neuer Schlüssel ist kleiner oder gleich als aktuelle Stelle
        begin
          if (pi^.key=kyy) and (pi^.sn=kynr)
            then       // Schlüssel gefunden, hier löschen
              begin
                Anzahl:=Anzahl-1;
                p:=pi;
                Inc(pi);
                if i<Anzahl
                  then Move(pi^,p^,(Anzahl-i)*Sizeof(pi^));  // verschieben, checken ????
                Save;
              end
            else
              trace('Schlüssel nicht auffindbar in '+FileName+': '+Stri(kyy)+'/'+Stri(kynr));
          break;      // Suche beendet
        end;
  Unlock;
end;                                                       {##}

procedure TMVerz.FirstInt (var kyy,kynr:integer; var found:boolean);
begin
  Refresh;   // fehlte bis 16.05.02
  found:=Anzahl>0;
  if found then GetIntWert(0,kyy,kynr) else begin kyy:=0; kynr:=0; end;
  FStatistik[3]:=FStatistik[3]+1;
end;

procedure TMVerz.NextInt (var kyy,kynr:integer; var found:boolean);
var j,m1,m2,bi,po : integer;
    pi : ^piType;
begin
  m1:=kyy; m2:=kynr;
  j:=-1;
  if Anzahl>0
    then
      begin
        bi:=1;
        while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
        po:=bi;
        repeat
          bi:=bi shr 1;
          if po>Anzahl
            then po:=po-bi
            else
              begin
                pi:=Mms.Memory;
                if po>1 then Inc(pi,po-1);
                if (kynr=pi^.sn) and (kyy=pi^.key)
                  then begin bi:=0; j:=po-1; end // gefunden po=1..Anz, j=0..Anz-1
                  else
                    if (kyy>pi^.key) or ((kyy=pi^.key) and (kynr>pi^.sn))
                      then po:=po+bi
                      else po:=po-bi;
              end;
        until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
      end;
  if j=-1
    then found:=false   // Programmierfehler: findet vorigen Wert nicht mehr
    else
      begin
        j:=j+1;
        found:=(j<Anzahl);
      end;
  if found then GetIntWert(j,kyy,kynr) else begin kyy:=0; kynr:=0; end;
  if (m1=kyy) and (m2=kynr) then found:=false;  //Notbremse: Endlosschleife entdeckt
  FStatistik[3]:=FStatistik[3]+1;
end;

procedure TMVerz.LastInt (var kyy,kynr:integer; var found:boolean);
begin
  Refresh;
  found:=Anzahl>0;
  if found then GetIntWert(Anzahl-1,kyy,kynr) else begin kyy:=0; kynr:=0; end;
  FStatistik[3]:=FStatistik[3]+1;
end;

procedure TMVerz.BackInt (var kyy,kynr:integer; var found:boolean);
var j,bi,po : integer;
    pi : ^piType;
begin
  j:=-1;
  if Anzahl>0
    then
      begin
        bi:=1;
        while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
        po:=bi;
        repeat
          bi:=bi shr 1;
          if po>Anzahl
            then po:=po-bi
            else
              begin
                pi:=Mms.Memory;
                if po>1 then Inc(pi,po-1);
                if (kynr=pi^.sn) and (kyy=pi^.key)
                  then begin bi:=0; j:=po-1; end // gefunden po=1..Anz, j=0..Anz-1
                  else
                    if (kyy>pi^.key) or ((kyy=pi^.key) and (kynr>pi^.sn))
                      then po:=po+bi
                      else po:=po-bi;
              end;
        until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
      end;
  if j=-1
    then found:=false   // Programmierfehler: findet vorigen Wert nicht mehr
    else
      begin
        j:=j-1;
        found:=(j>=0);
      end;
  if found then GetIntWert(j,kyy,kynr) else begin kyy:=0; kynr:=0; end;
  FStatistik[3]:=FStatistik[3]+1;
end;

procedure TMVerz.SearchInt(var kyy,kynr:integer; var found:boolean);
var i : integer;
    pi : PpiType;
    mk : PpiType;
begin
  found:=true;
  kynr:=ReadInt(kyy); if kynr>0 then exit;
  i:=Anzahl;
  pi:=Mms.Memory;
  mk:=nil;
  Inc(pi,Anzahl-1);
  while i>0 do
    begin
      i:=i-1;
      if ((pi^.key=kyy) and (pi^.sn>=kynr)) or
         (pi^.key>kyy)
        then begin mk:=pi; Dec(pi); end    // aktuellen Zeiger merken
        else i:=0;                                   // zu klein: aufhören!
    end;
  if mk=nil
    then begin kyy:=0; kynr:=0; found:=false; end
    else
      begin
        kyy :=mk^.key;
        kynr:=mk^.sn;
      end;
end;

function TMVerz.ReadStr (kyy:astring) : integer;
var bi,po : integer;
    st : astring;
    ps : ^psType;
    pb : ^byte absolute ps;
begin
  Result:=0;  // nicht vorhanden - vorbelegen
  kyy:=GetStrString(kyy);
  if not Refresh then    // 24.05.2011 nachgeholt, sonst späte Darstellung im Netzwerk
    exit;
  FStatistik[7]:=FStatistik[7]+1;
  if Anzahl=0 then exit; // Element ist nicht vorhanden, weil leer
  bi:=1;
  while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
  po:=bi;
  repeat
    bi:=bi shr 1;
    if po>Anzahl
      then po:=po-bi
      else
        begin
          ps:=Mms.Memory;
          if po>1 then Inc(pb,(po-1)*(FormLen+4));
          st:=Copy(ps^.key,1,FormLen);
          if kyy=st
            then begin bi:=0; Result:=ps^.sn; end
            else
              if kyy>st
                then po:=po+bi
                else po:=po-bi;
        end;
  until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
end;

procedure TMVerz.InsertStr (kyy:astring; kynr: integer);
begin
  Lock;
  if InsertStrTemp(kyy,kynr)
    then Save;
  Unlock;
end;

function TMVerz.InsertStrTemp(kyy:astring; kynr: integer) : boolean;
var j,bi,po : integer;
    ps : PpsType;
    pb : Pbyte absolute ps;
    p : Pbyte;
    buf : array [1..4096] of byte;
    st : astring;
    Hms : TFilestream;
begin
  Result:=false;
  FStatistik[8]:=FStatistik[8]+1;
  kyy:=GetStrString(kyy);
  ps:=Mms.Memory;
  j:=Anzahl;    // ganz hinten anfügen (falls kein anderer Fall eintritt)
  if Anzahl>0
    then
      begin
        bi:=1;
        while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
        po:=bi;
        repeat
          bi:=bi shr 1;
          if po>Anzahl
            then po:=po-bi
            else
              begin
                ps:=Mms.Memory;
                if po>1 then Inc(pb,(po-1)*(FormLen+4));
                st:=Copy(ps^.key,1,FormLen);
                if (kyy=st) and (kynr=ps^.sn)
                  then begin bi:=0; j:=-1; po:=Anzahl+1; end // entschieden: schon drin
                  else
                    if (kyy>st) or ((kyy=st) and (kynr>ps^.sn))
                      then po:=po+bi
                      else po:=po-bi;
              end;
        until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
        if po<=Anzahl
          then         // noch nicht drin
            begin
              ps:=Mms.Memory;
              if po>1 then Inc(pb,(po-1)*(FormLen+4));
              st:=Copy(ps^.key,1,FormLen);
              if (kyy=st) and (kynr=ps^.sn)
                then begin j:=-1; end
                else
                  if (kyy>st) or ((kyy=st) and (kynr>ps^.sn))
                    then j:=po       // neuer Schlüssel größer als hier
                    else j:=po-1;    // neuer Schlüssel kleiner als hier
            end;
      end;
  if j>=0
    then  // Schlüssel einfügen an Stelle j (0..Anzahl)
      begin
        Anzahl:=Anzahl+1;
        //p:=Mms.Memory;
        if Anzahl*(FormLen+4)>Mms.Size
          then
            begin                         {##}
              Mms.Position:=Mms.Size;
              Clear(buf,Sizeof(buf));
              try
                Mms.Write(buf,Sizeof(buf));  // ein neues Element hinten anfügen, zunächst leer
              except
                trace('Mms nicht schreibbar. Umweg über gespeicherte Datei.');
                //trace('belegter Speicher='+Stri(AllocMemSize)+'  Anz.Blöcke='+Stri(AllocMemCount));
                Hms:=TFileStream.Create(NormDirVz+'HTMP'+Stri(PcNr)+'.$$$',fmCreate or fmOpenReadWrite or fmShareExclusive);
                Mms.Position:=0;
                Mms.SaveToStream(Hms);
                Hms.Write(buf,Sizeof(buf));
                Hms.Free;
                Mms.Free;
                Hms:=TFileStream.Create(NormDirVz+'HTMP'+Stri(PcNr)+'.$$$',fmOpenReadWrite or fmShareExclusive);
                Mms:=TMemoryStream.Create;
                Mms.Clear;
                Mms.SetSize(Hms.Size);
                Mms.Position:=0;
                Mms.LoadFromStream(Hms);
                Hms.Free;
              end;
            end;                          {##}
        ps:=Mms.Memory;   // im Schatten ist pb identisch mit ps
        //if p<>pb then trace('MVerz wurde im Speicher verschoben: einfügen '+kyy+':'+Stri(kynr));
        if j>0 then Inc(pb,j*(FormLen+4));  // neu aufsuchen
        p:=pb;
        Inc(p,FormLen+4);
        if j<Anzahl-1
          then
            begin
              //trace('schiebe Anzahl='+Stri(Anzahl)+' j='+Stri(j)+' Size='+Stri(mms.size)+' kyy='+kyy);
              Move(ps^,p^,(Anzahl-j-1)*(FormLen+4));  // verschieben, checken ????
            end;
        ps^.sn:=kynr;
        Move(kyy[1],ps^.key,FormLen);  // Schlüssel ist eingefügt
        Result:=true;                  // positiv: eingefügt
      end;
end;

procedure TMVerz.DeleteStr (kyy:astring; kynr: integer);
var i : integer;
    p,ps : ^psType;
    pb : ^byte absolute ps;
begin
  kyy:=GetStrString(kyy);
  FStatistik[8]:=FStatistik[8]+1;
  Lock;
  try
    ps:=Mms.Memory;
    for i:=0 to Anzahl-1 do
      if (Copy(ps^.key,1,FormLen)<kyy) or
         ((Copy(ps^.key,1,FormLen)=kyy) and (ps^.sn<kynr))
        then Inc(pb,FormLen+4)   // Schlüssel ist größer als aktuelle Stelle
        else // neuer Schlüssel ist kleiner oder gleich als aktuelle Stelle
          begin
            if (ps^.sn=kynr) and (Copy(ps^.key,1,FormLen)=kyy)
              then       // Schlüssel gefunden, hier löschen
                begin
                  Anzahl:=Anzahl-1;
                  p:=ps;
                  Inc(pb,FormLen+4);
                  if i<Anzahl
                    then Move(ps^,p^,(Anzahl-i)*(FormLen+4));  // verschieben, checken ????
                  Save;
                end;
            break;      // Suche beendet, gefunden+gelöscht oder ex. nicht
          end;
  finally
    Unlock;
  end;
end;

procedure TMVerz.DeleteStrEx (aKey:astring; aSatzNr: integer);
var i : integer;
    p,ps : ^psType;
    pb : ^byte absolute ps;
    mPos: ^byte absolute ps;
    mCmpKey: string;
    mKeyList: TStringlistEx;
    mKeyLine: TStringlist;
begin
  aKey:=GetStrString(aKey);
  FStatistik[8]:=FStatistik[8]+1;
  Lock;

  mKeyList:= TStringlistEx.Create;
  try
    ps:=Mms.Memory;

    for i:=0 to Anzahl-1
    do begin
      mCmpKey := Copy(ps^.key,1,FormLen);

      if((mCmpKey = aKey)
      and(ps^.sn = aSatzNr))
      then mKeyList.Add(mCmpKey+';'+IntToStr(ps^.sn));

      Inc(mPos,FormLen+4);
    end;//for

    if (mKeyList.Count < 2)
    then exit;

    ps:=Mms.Memory;

    for i:=0 to Anzahl-1 do
      if (Copy(ps^.key,1,FormLen) <> aKey) or
         ((Copy(ps^.key,1,FormLen) = aKey) and (ps^.sn <> aSatzNr))
        then Inc(pb,FormLen+4)   // Schlüssel ist größer als aktuelle Stelle
        else // neuer Schlüssel ist kleiner oder gleich als aktuelle Stelle
          begin
            if (ps^.sn = aSatzNr) and (Copy(ps^.key,1,FormLen)= aKey)
              then       // Schlüssel gefunden, hier löschen
                begin
                  Anzahl:=Anzahl-1;
                  p:=ps;
                  Inc(pb,FormLen+4);

                  if i<Anzahl
                  then Move(ps^,p^,(Anzahl-i)*(FormLen+4));  // verschieben, checken ????

                  Save;
                end;
            break;      // Suche beendet, gefunden+gelöscht oder ex. nicht
          end;



//    for I := 0 mKeyList.Count - 1
//    do begin
//      if (ps^.sn=kynr)
//      and (Copy(ps^.key,1,FormLen)=kyy)
//        then       // Schlüssel gefunden, hier löschen
//          begin
//            Anzahl:=Anzahl-1;
//            p:=ps;
//            Inc(pb,FormLen+4);
//            if i<Anzahl
//              then Move(ps^,p^,(Anzahl-i)*(FormLen+4));  // verschieben, checken ????
//            Save;
//          end;
//      break;      // Suche beendet, gefunden+gelöscht oder ex. nicht
//    end;//for


  finally
    mKeyList.Free;
    Unlock;
  end;
end;

destructor TMVerz.destroy;
begin
  UnAssign;
  inherited;
end;

procedure TMVerz.FirstStr (var kyy:astring; var kynr:integer; var found:boolean);
begin
  Refresh;
  found:=Anzahl>0;
  if found then GetStrWert(0,kyy,kynr) else begin kyy:=''; kynr:=0; end;
  FStatistik[3]:=FStatistik[3]+1;
end;

procedure TMVerz.NextStr (var kyy:astring; var kynr:integer; var found:boolean);
var j,bi,po : integer;
    st : astring;
    ps : ^psType;
    pb : ^byte absolute ps;
begin
  kyy:=GetStrString(kyy);
  j:=-1;
  if Anzahl>0
    then
      begin
        bi:=1;
        while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
        po:=bi;
        repeat
          bi:=bi shr 1;
          if po>Anzahl
            then po:=po-bi
            else
              begin
                ps:=Mms.Memory;
                if po>1 then Inc(pb,(po-1)*(FormLen+4));
                st:=Copy(ps^.key,1,FormLen);
                if (kynr=ps^.sn) and (kyy=st)
                  then begin bi:=0; j:=po-1; end // gefunden
                  else
                    if (kyy>st) or ((kyy=st) and (kynr>ps^.sn))
                      then po:=po+bi
                      else po:=po-bi;
              end;
        until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
      end;
  if j=-1
    then found:=false   // Programmierfehler: findet vorigen Wert nicht mehr
    else
      begin
        j:=j+1;
        found:=(j<Anzahl);
      end;
  if found then GetStrWert(j,kyy,kynr) else begin kyy:=''; kynr:=0; end;
  FStatistik[3]:=FStatistik[3]+1;
end;

procedure TMVerz.LastStr (var kyy:astring; var kynr:integer; var found:boolean);
begin
  Refresh;
  found:=Anzahl>0;
  if found then GetStrWert(Anzahl-1,kyy,kynr) else begin kyy:=''; kynr:=0; end;
  FStatistik[3]:=FStatistik[3]+1;
end;

procedure TMVerz.BackStr (var kyy:astring; var kynr:integer; var found:boolean);
var j,bi,po : integer;
    st : astring;
    ps : ^psType;
    pb : ^byte absolute ps;
begin
  kyy:=GetStrString(kyy);
  j:=-1;
  if Anzahl>0
    then
      begin
        bi:=1;
        while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
        po:=bi;
        repeat
          bi:=bi shr 1;
          if po>Anzahl
            then po:=po-bi
            else
              begin
                ps:=Mms.Memory;
                if po>1 then Inc(pb,(po-1)*(FormLen+4));
                st:=Copy(ps^.key,1,FormLen);
                if (kynr=ps^.sn) and (kyy=st)
                  then begin bi:=0; j:=po-1; end // gefunden po=1..Anz, j=0..Anz-1
                  else
                    if (kyy>st) or ((kyy=st) and (kynr>ps^.sn))
                      then po:=po+bi
                      else po:=po-bi;
              end;
        until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
      end;
  if j=-1
    then found:=false   // Programmierfehler: findet vorigen Wert nicht mehr
    else
      begin
        j:=j-1;
        found:=(j>=0);
      end;
  if found then GetStrWert(j,kyy,kynr) else begin kyy:=''; kynr:=0; end;
  FStatistik[3]:=FStatistik[3]+1;
end;

procedure TMVerz.SearchStr (var kyy:astring; var kynr:integer; var found:boolean);
var bi,po : integer;
    st : astring;
    function GiveEintrag(po:integer) : string;
    var ps : ^psType;
        pb : ^byte absolute ps;
    begin
      ps:=Mms.Memory;
      if po>1 then Inc(pb,(po-1)*(FormLen+4));
      Result:=Copy(ps^.key,1,FormLen);
    end;
    function GiveSn(po:integer) : integer;
    var ps : ^psType;
        pb : ^byte absolute ps;
    begin
      ps:=Mms.Memory;
      if po>1 then Inc(pb,(po-1)*(FormLen+4));
      Result:=ps^.sn;
    end;
begin
  //found:=true;
  //kynr:=ReadStr(kyy); if kynr>0 then exit;
  kyy:=GetStrString(kyy);
  Refresh;
  bi:=1;
  while bi shl 1<=Anzahl do bi:=bi shl 1;   // bi= 1 - 2 - 4 - 8 -
  po:=bi;
  repeat
    bi:=bi shr 1;
    if po>Anzahl
      then po:=po-bi
      else
        begin
          st:=GiveEintrag(po);
          if kyy=st
            then begin bi:=0; end // vollen Suchstring gefunden, nun seq. nach vorn laufen
            else
              if kyy>st
                then po:=po+bi
                else po:=po-bi;
        end;
  until bi=0;  // bis keine auf/ab-Veränderung mehr möglich oder gefunden
  while (po>1) and (GiveEintrag(po-1)>=kyy)  do   // solange vorheriger Eintrag möglich, dann runter
    po:=po-1;
  while (po<=Anzahl) and (GiveEintrag(po)<kyy)  do   // solange weitersuchen, bis nicht mehr kleiner
    po:=po+1;
  if (po>=1) and (po<=Anzahl)
    then
      begin
        st:=GiveEintrag(po);
        if st>=kyy
          then
            begin
              kyy:=st; kynr:=GiveSn(po); found:=true;
              exit;
            end;
      end;
  kyy:=''; kynr:=0; found:=false;  // alle nicht-gefunden-Fälle
end;

procedure TMVerz.SearchStrOld(var kyy:astring; var kynr:integer; var found:boolean);
var i : integer;
    ps : PpsType;
    pb : Pbyte absolute ps;
    mk : PpsType;
begin
  found:=true;
  kynr:=ReadStr(kyy); if kynr>0 then exit;
  kyy:=GetStrString(kyy);
  i:=Anzahl;
  ps:=Mms.Memory;
  mk:=nil;
  Inc(pb,(Anzahl-1)*(FormLen+4));
  while i>0 do
    begin
      i:=i-1;
      if (Copy(ps^.key,1,FormLen)>kyy) or
         ((Copy(ps^.key,1,FormLen)=kyy) and (ps^.sn>=kynr))
        then begin mk:=ps; Dec(pb,FormLen+4); end    // aktuellen Zeiger merken
        else i:=0;                                   // zu klein: aufhören!
    end;
  if mk=nil
    then begin kyy:=''; kynr:=0; found:=false; end
    else
      begin
        kyy :=Copy(mk^.key,1,FormLen);
        kynr:=mk^.sn;
      end;
end;

procedure TMVerz.GetFieldCopy(var NeuMem : TMemoryStream);
var pn,pa : ^byte;
begin
  Refresh;   // fehlte bis 16.05.02
  NeuMem.SetSize(Anzahl*(FormLen+4));
  pn:=NeuMem.Memory;
  pa:=Mms.Memory;
  Move(pa^,pn^,Anzahl*(FormLen+4));
end;

procedure TMVerz.GetFieldText(var pch : PChar);
begin
  pch:=Mms.Memory;
end;

procedure TMVerz.GetSatznrListe(ms:TMemoryStream);
var i,j : integer;
    pi : ^piType;
    p : ^byte absolute pi;
begin
  Refresh;   // fehlte bis 16.05.02
  ms.SetSize(Anzahl*4);
  ms.Position:=0;
  pi:=Mms.Memory;
  for i:=0 to Anzahl-1 do
    begin
      j:=pi^.sn;
      ms.Write(j,4);
      Inc(p,FormLen+4);
    end;
end;

procedure TMVerz.GetStlListe(Stl:TStringlist);
var i : integer;
    p : ^byte;
    pi : ^piType absolute p;
    ps : ^psType absolute p;
begin
  Refresh;
  Stl.Clear;
  p:=Mms.Memory;
  for i:=0 to Anzahl-1 do
    begin
      if FormArt=0
        then Stl.Add(Rights('0000000'+Stri(pi^.key),8)+':'+Stri(pi^.sn))
        else Stl.Add(Copy(ps^.key,1,FormLen)+':'+Stri(ps^.sn));
      Inc(p,FormLen+4);
    end;
end;

procedure TMVerz.GetTeilSatznrListe(st:astring; GueltigLen:integer; ms:TMemoryStream);
var i,j,z : integer;
    sh : string;
    p : ^byte;
    pi : ^piType absolute p;
    ps : ^psType absolute p;
begin
  Refresh;                                                                      //MD 19.11.2012
  st:=Copy(st,1,GueltigLen);
  while Length(st)<GueltigLen do st:=st+' ';
  ms.SetSize(Anzahl*4);
  ms.Position:=0;
  z:=0;
  p:=Mms.Memory;
  for i:=0 to Anzahl-1 do
    begin
      if FormArt=0
        then begin sh:=Rights('0000000'+Stri(pi^.key),8); j:=pi^.sn; end
        else begin sh:=Copy(ps^.key,1,FormLen); j:=ps^.sn; end;
      if Copy(sh,1,GueltigLen)=st  // passenden String gefunden
        then
          begin
            ms.Write(j,4);        // Stelle merken
            z:=z+1;
          end;
      Inc(p,FormLen+4);
    end;
  ms.SetSize(z*4); // Größe anpassen
end;

procedure TMVerz.SetQuickFlag(Flag:boolean);
begin
  if Flag=true then Refresh; // noch einmal einlesen und damit aktualisieren
  QuickFlag:=Flag;
end;

procedure TMVerz.SetTraceFlag(Flag:boolean);
begin
  TraceFlag:=Flag;
end;

end.
