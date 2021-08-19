{i.i.}
unit WrkStop;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, ComCtrls, StdCtrls, ExtCtrls, Buttons, Calls, Sonstig, Netzio, Typen;

type
  TWrkStnStop = class(TForm)
    cbWrkStation: TComboBox;
    btnOk: TButton;
    btnAbbrechen: TButton;
    Label1: TLabel;
    btnStopAlle: TButton;

    Procedure Init;
    procedure btnOkClick(Sender: TObject);
    procedure btnAbbrechenClick(Sender: TObject);
    procedure btnAlleStoppenClick(Sender: TObject);                             //XF 17.09.2014
    Procedure AlleStoppen;                                                      //XF 17.09.2014

  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
  end;

var
  WrkStnStop: TWrkStnStop;


implementation
var                          // interne Variablen, nur innerhalb dieser Unit !
{  NetFile : array [1..MaxNetFile] of record
                      Handle     : integer;    // Handle-Dateivariable
                      Status     : integer;
                      WFlag      : byte;       // zum automatischen Flush
                      CommFileNr : integer;    // netzweite DateiNr lt. Tabelle
                      RecLen     : integer;    // Satzlänge der Datei
                      FileName   : string[60]; // nur zur Info bzw. zum Öffnen
            end;
}
  NetPCs : array [1..MaxNetPCs] of PCListeType;

{$R *.dfm}

procedure TWrkStnStop.btnAlleStoppenClick(Sender: TObject);
begin
  AlleStoppen;
end;

procedure TWrkStnStop.btnAbbrechenClick(Sender: TObject);
begin
  close();
end;

procedure TWrkStnStop.btnOkClick(Sender: TObject);
var fh : integer;
    fn : string;
//    st : string;
    pcnr: Integer;
    PCListe : array [1..MaxNetPCs] of PCListeType;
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
        i:=FileRead(fh,PCListe,SizeOf(PCListe));
        if i<SizeOf(PCListe)
          then
            begin
              Clear(PCListe,SizeOf(PCListe));
              FileSeek(fh,0,0);
              FileWrite(fh,PCListe,SizeOf(PCListe));
            end;
    end;
begin
  pcnr:= Vali(Strip(Copy(cbWrkStation.Text,1,3)));
  if Pcnr=0 then exit;
  fn:=Ups(Strip(NetDirVz+NetPcFile));
  if FileExists(fn)=false then exit; // 29.07.2010 nach Abbruch
  OpenNetzfile(fh);
  PCListe[PCNr].Belegt:=0;   // 0=frei, 1=belegt, 2=andere Art...?
//  st:=Strip(WFix.UserName);
//  SetStr(st,PCListe[PCNr].Mitarb,Sizeof(PCListe[PCNr].Mitarb));
  FileSeek(fh,(PCNr-1)*Sizeof(PcListeType),0);
  FileWrite(fh,PCListe[PCNr],SizeOf(PCListeType));
  FileClose(fh);
  CommonFileNrAustragen(-1, PcNr);  // alle geöffneten Dateien dieses PCs schließen     //MD 22.07.2013
  close();
end;

Procedure TWrkStnStop.Init;
var St: aString;
    I: Integer;

    procedure LoadNetPcListe;
    var i,fh : integer;
        fn : string;
    begin {LoadNetPcListe}
      fn:=Ups(Strip(NetDirVz+NetPcFile));
      repeat
        fh:=FileOpen(fn,fmOpenRead or fmShareDenyNone);  // mehrfachlesen möglich
        if fh=-1
          then
            begin
              fh:=FileCreate(fn);
              FileClose(fh);
              fh:=0;
            end;
        if fh<0 then Delay(100);
      until fh>0;
      FileSeek(fh,0,0);
      i:=FileRead(fh,NetPCs,SizeOf(NetPCs));
      if i<SizeOf(NetPCs) then Clear(NetPCs,SizeOf(NetPCs));
      FileClose(fh);
    end; {LoadNetPcListe}

Begin
  //
  if Zugriff.Nummer>=950
    then btnStopAlle.Visible := true
    else btnStopAlle.Visible := false;
  //
  LoadNetPcListe;
  for i:=1 to MaxNetPCs do
    if NetPCs[i].Belegt=1
      then
        begin
          st:='';
          case NetPCs[i].PrgKennung of
           0 : ;  // st:=' (LaDIS)';
           1 : st:=gx('2262: (LaFaktu)');
           2 : st:=gx('2263: (LaBest)');
          end;
          if Length(Strip(NetPCs[i].Mitarb))>0
            then st:=' * '+Strip(NetPCs[i].Mitarb)+{ ' * ' + Strip(DateTimeToStr(NetPCs[i].Tag)) +} st; //MD 19.07.2011 Ausgabe des Einlog- Datums

          if (i<10) then
            cbWrkStation.items.Add('00'+ Stri(i)+' - '+Strip(NetPCs[i].Name)+st)
          else if (i<100) then
              cbWrkStation.items.Add('0' + Stri(i)+' - '+Strip(NetPCs[i].Name)+st)
          else if (i<1000) then
              cbWrkStation.items.Add(Stri(i)+' - '+Strip(NetPCs[i].Name)+st);
        end;
  //
  Show();
  //
End;

//XF 17.09.2014 Beginn
Procedure TWrkStnStop.AlleStoppen;
var St: aString;
    I: Integer;
    NumServer: Integer;

    procedure LoadNetPcListe;
    var i,fh : integer;
        fn : string;
    begin {LoadNetPcListe}
      fn:=Ups(Strip(NetDirVz+NetPcFile));
      repeat
        fh:=FileOpen(fn,fmOpenRead or fmShareDenyNone);  // mehrfachlesen möglich
        if fh=-1
          then
            begin
              fh:=FileCreate(fn);
              FileClose(fh);
              fh:=0;
            end;
        if fh<0 then Delay(100);
      until fh>0;
      FileSeek(fh,0,0);
      i:=FileRead(fh,NetPCs,SizeOf(NetPCs));
      if i<SizeOf(NetPCs) then Clear(NetPCs,SizeOf(NetPCs));
      FileClose(fh);
    end; {LoadNetPcListe}

    procedure CloseArbeitStation(PCNr:integer);
    var fh : integer;
        fn : string;
        PCListe : array [1..MaxNetPCs] of PCListeType;
        //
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
            i:=FileRead(fh,PCListe,SizeOf(PCListe));
            if i<SizeOf(PCListe)
              then
                begin
                  Clear(PCListe,SizeOf(PCListe));
                  FileSeek(fh,0,0);
                  FileWrite(fh,PCListe,SizeOf(PCListe));
                end;
        end;
        //
    begin
      fn:=Ups(Strip(NetDirVz+NetPcFile));
      if FileExists(fn)=false then exit; // 29.07.2010 nach Abbruch
      OpenNetzfile(fh);
      PCListe[PCNr].Belegt:=0;   // 0=frei, 1=belegt, 2=andere Art...?
      FileSeek(fh,(PCNr-1)*Sizeof(PcListeType),0);
      FileWrite(fh,PCListe[PCNr],SizeOf(PCListeType));
      FileClose(fh);
      CommonFileNrAustragen(-1, PcNr);  // alle geöffneten Dateien dieses PCs schließen     //MD 22.07.2013
      close();
    end;

Begin
  //
  if Zugriff.Nummer<900 then exit;                                              //XF 17.09.2014
  //
  LoadNetPcListe;
  for i:=1 to MaxNetPCs do
    if NetPCs[i].Belegt=1
      then
        begin
          st:='';
          case NetPCs[i].PrgKennung of
           0 : ;  // st:=' (LaDIS)';
           1 : st:=gx('2262: (LaFaktu)');
           2 : st:=gx('2263: (LaBest)');
          end;
          if Length(Strip(NetPCs[i].Mitarb))>0
            then st:=' * '+Strip(NetPCs[i].Mitarb)+{ ' * ' + Strip(DateTimeToStr(NetPCs[i].Tag)) +} st; //MD 19.07.2011 Ausgabe des Einlog- Datums
          //
          //cbWrkStation.items.Add(Stri(i)+' - '+Strip(NetPCs[i].Name)+st);
          //
          NumServer:=pos('APPLICA-SERVER',Strip(NetPCs[i].Name));
          if NumServer < 1 then
            CloseArbeitStation(i);
          //
        end;
  //
End;
//XF 17.09.2014 Ende
//

{s.d.g.}
end.
