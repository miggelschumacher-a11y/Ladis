{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 20.04.2001
  Verschiedene Funktionen, die keine Formulare benötigen }

{Derzeit enthält diese UNIT die Unterprogramme zur Lizensierung und und -kontrolle MD 21.07.2011}

//Historie:
//MD 14.12.2011 Programmnummer für Türkei hinzu gefügt

unit Subs;

{$WARN SYMBOL_PLATFORM OFF}
{$WARN UNIT_PLATFORM OFF}

interface
uses Windows,Forms,SysUtils,Classes, FileCtrl, Dialogs,
     NetzIO,Calls,Sonstig;

function  ProgrammCheck : boolean;
procedure LizenzEintrag;


implementation

uses Funktion;

function ProgrammCheck : boolean;
var i,Chk,CLen,CPos,VSum,VLen : integer;
    p : pointer;
    vz : string;
    b4 : array [1..4] of byte;
    procedure GetChk;
    var i,j,k,l,fh : integer;
        buf : array [0..$ffff] of byte;
    begin
      CLen:=0;
      Chk:=0;
      CPos:=0;
      fh:=FileOpen(ParamStr(0),fmOpenRead or fmShareDenyNone);
      if fh>0
        then
          begin
            k:=0;
            p:=addr(LizVorabPruefsumme);
            move(p,l,4); l:=l and $ff;
            repeat
              j:=FileRead(fh,buf,sizeof(buf));
              for i:=0 to j-1 do
                begin
                  chk:=chk+buf[i];
                  if odd(i) then chk:=chk+buf[i]; {Reihenfolge-abhängig}
                end;
              l:=l and $ff;
              while l<j-73 do
                begin
                  if buf[l]=$aa
                    then
                      if buf[l+1]=$55
                        then
                          if (buf[l+72]=$44) and (buf[l+73]=$88)
                            then
                              begin
                                CPos:=l+k;
                                for i:=l+68 to l+71 do
                                  begin
                                    Chk:=Chk-buf[i];
                                    if odd(i) then Chk:=Chk-buf[i];
                                    // die Prüfbytes wurden ohne Prüfsumme
                                    // errechnet, nun wieder herausrechnen!
                                  end;
                              end;
                  l:=l+$100;
                end;
              k:=k+j;
            until j=0;
            CLen:=FileSeek(fh,0,2); // Dateigröße holen
            FileClose(fh);
          end
        else
          begin
            WinClr(gx('3306:Datei fehlt'));
            WinSet(gx('3307:Die Datei'));
            WinSet(paramstr(0));
            WinSet(gx('3308:wurde nicht gefunden'));
            WinShowIcon(0,2,i);
            Application.Terminate;
          end;
    end;
begin
  Result:=false;  // Programm evtl. fehlerhaft
  GetChk;
  if LizVirCheckLen='Vlen'  //##
    then
      begin
        if LizVirCheckLen+LizVirCheckSum='' then;   // Konstanten benutzen,
        if LizUmfang<>0 then;                       // sonst werden sie wegoptimiert
        if LizNachCheckWert<>0 then;                // und fehlen dann im Programmcode
        vz:=ExtractFilePath(paramstr(0));
        { TODO : Die Konstanten-Deklaration stimmt nicht! }
//        if CPos=0 then ZurInfo('Die Konstanten-Deklaration stimmt nicht!');  //##
//        if LizPrgNummer<>'9999    '
//          then
//            begin
//              ZurInfo('Die Versions-Informationsdatei wurde aktualisiert !'); //##
//              Application.Terminate;
//              exit;             // sofort ganz beenden. Einstellung abwarten.
//            end;
      end;
  move(LizVirCheckSum,VSum,4);
  move(LizVirCheckLen,VLen,4);
  i:=Vali(LizPrgNummer);
  if (i<>9999) and (i<>9998)
   then
    if (Chk<>VSum) or (VLen<>CLen)
     then
      begin
        WinClr(gx('3309:Virus gefunden'));
        WinSet(gx('3310:Das Programm wurde durch einen Virus verändert.'));
        WinSet(gx('3311:Bitte den Virus entfernen !'));
      //WinSet('Chk='+stri(chk)+' VSum='+stri(vsum));
      //WinSet('CLen='+stri(clen)+' VLen='+stri(vlen));
        WinShowIcon(0,2,i);
        Application.Terminate;
        exit;
      end;
  if i=999997     // Update-Version, nicht lauffähig wegen fehlender Einstellung
    then
      begin
        WinClr(gx('3312:Update-Verion'));
        WinSet(gx('3313:Dieses ist eine Update-Version und ist'));
        WinSet(gx('3314:als eigenständiges Programm nicht lauffähig!'));
        WinSet(gx('3315:Sie können dieses Programm nur durch '));
        WinSet(gx('3316:eine automatische Aktualisierung einrichten lassen.'));
        WinSet(gx('3317:Diese Datei heißt im Original LADIS.UPD und muss'));
        WinSet(gx('3318:im Arbeitsverzeichnis Ihrer lauffähigen Version stehen.'));
        WinShowIcon(0,2,i);
        Application.Terminate;
        exit;
      end;
  Config:=''; i:=LizUmfang;
  Move(i,b4,4);
  Beraternr:=b4[3];
  if (i and    8)>0 then Config:=Config+'';   // -frei
  if (i and   16)>0 then Config:=Config+'';   // -frei
  if (i and   32)>0 then Config:=Config+'F';  // Fibu-Anschluß
  if (i and   64)>0 then Config:=Config+'';   // -frei
  if (i and  256)>0 then Config:=Config+'';   // -frei
  if (i and  512)>0 then Config:=Config+'';   // -frei-
  if (i and 1024)>0 then Config:=Config+'';   // -frei-
  if (i and 2048)>0 then Config:=Config+'';   // -frei-
  if (i and 4096)>0
    then Config:=Config+'I'+Stri(b4[3]);      // Internet-Demoversion+Beraternr.
  Config:=Config+'P'+chr(48+(i and 7));
  NetWorkFlag:=true;
  for i:=1 to ParamCount do
    if Ups(ParamStr(i))='/NONET' then NetWorkFlag:=false;  //##
  {for i:=1 to ParamCount do
    if Ups(ParamStr(i))='/SECURE' then NetWorkFlag:=true;}

  PCnr:=1;           // Voreinstellung, wird noch genauer bestimmt...
  Result:=true;      // Programm fertig geprüft und für ok befunden
end;

procedure LizenzEintrag;        {##}
var i,prgnr : integer;
begin
  sLizPrgNummer:=LizPrgNummer;
  LizEintrag1:='';  // wird erst im Startbild auf Demo gesetzt
  LizEintrag2:='';
  LizEintrag3:='';
  LizSprache:='DE';
  LizDezimalKz:=0;
  SprachenDebugFlag:=false;
  cxPI:='PI'; cxAPI:='API';
  cxPB:='PB';
  cxPA:='PA';
  cxPV:='PV';
  prgnr:=ValNr(LizPrgNummer);
  if (prgnr>=11000) and (prgnr<=11100)
    then
      case prgnr-11000 of
       1 : begin   // Bremen
             LizEintrag1:='Intertek Food Services GmbH';
             LizEintrag2:='Dr. Kurt-Peter Raezke';
             LizEintrag3:='Olof-Palme-Str.8, 28719 Bremen';
             LizSprache:='DE';
             LizDezimalKz:=0;
           end;
       2 : begin   // Linden
             LizEintrag1:='Intertek Food Services GmbH';
             LizEintrag2:='Dr. Heino Steinmetz';
             LizEintrag3:='Philipp-Reis-Straße 4, 35440 Linden';
             LizSprache:='DE';
             LizDezimalKz:=0;
           end;
       4 : begin   // Polen
             LizSprache:='EN';
             LizDezimalKz:=1;
           end;
       5 : begin   // Indien
             LizEintrag1:='Intertek India Pvt. Ltd.';
             LizEintrag2:='No.68, Udyog Vihar Phase 1';
             LizEintrag3:='Gurgaon, 122016, Haryana';
             LizSprache:='EN';
             LizDezimalKz:=1;
             cxPI:='SI';  // SampleIdentification beliebig einstellbar, min2, max3 Stellen lang
             cxPB:='SR';  // SampleReport
             cxPA:='TO';  // TestOrder
             cxPV:='TS';  // TemporarySample
           end;
       6 : begin   // Shanghai
             LizEintrag1:='Intertek Shanghai Ltd.';
             //LizEintrag2:='No.68, Udyog Vihar Phase 1';
             //LizEintrag3:='Gurgaon, 122016, Haryana';
             LizSprache:='EN';
             LizDezimalKz:=1;
             cxPI:='SI';  // SampleIdentification beliebig einstellbar, min2, max3 Stellen lang
             cxPB:='SR';  // SampleReport
             cxPA:='TO';  // TestOrder
             cxPV:='TS';  // TemporarySample
           end;
       7 : begin   // Argentinien
             LizEintrag1:='INTERTEK TESTING SERVICES ARGENTINA SA';
             LizEintrag2:='Cerrito 1136 Piso 3 (1010)';
             LizEintrag3:='Buenos Aires';
             LizSprache:='EN';
             LizDezimalKz:=1;
             cxPI:='SI';  // SampleIdentification beliebig einstellbar, min2, max3 Stellen lang
             cxPB:='SR';  // SampleReport
             cxPA:='TO';  // TestOrder
             cxPV:='TS';  // TemporarySample
           end;
       8 : begin   // Türkei, Istanbul
             LizEintrag1:='Intertek Consumer Goods';
             LizEintrag2:='Altindag Plaza Yenibosna';
             LizEintrag3:='34197 Istanbul ';
             LizSprache:='EN';
             LizDezimalKz:=1;
             cxPI:='SI';  // SampleIdentification beliebig einstellbar, min2, max3 Stellen lang
             cxPB:='SR';  // SampleReport
             cxPA:='TO';  // TestOrder
             cxPV:='TS';  // TemporarySample
           end;
       9 : begin   // Türkei, Alasehir
             LizEintrag1:='Intertek Test Hizmetleri Anonim Sirketi Turkey';
             LizEintrag2:='Ticaret Borsasi Binasi';
             LizEintrag3:='45600 Alasehir -Manisa';
             LizSprache:='EN';
             LizDezimalKz:=1;
             cxPI:='SI';  // SampleIdentification beliebig einstellbar, min2, max3 Stellen lang
             cxPB:='SR';  // SampleReport
             cxPA:='TO';  // TestOrder
             cxPV:='TS';  // TemporarySample
           end;
      10 : begin   // Vietnam, Tan Binh, Hochiminh City
             LizEintrag1:='Intertek Vietnam Ltd.';
             LizEintrag2:='364 Cong Hoa';
             LizEintrag3:='Tan Binh, Hochiminh City';
             LizSprache:='EN';
             LizDezimalKz:=1;
             cxPI:='SI';  // SampleIdentification beliebig einstellbar, min2, max3 Stellen lang
             cxPB:='SR';  // SampleReport
             cxPA:='TO';  // TestOrder
             cxPV:='TS';  // TemporarySample
           end;
      11 : begin   // Argentinien, Buenos Aires
             LizEintrag1:='Intertek Argentia';
             LizEintrag2:='Cerrito 1136  - Piso 3 Frente';
             LizEintrag3:='Buenos Aires,  (C1010AAX) ';
             LizSprache:='ES';
             LizDezimalKz:=1;
             cxPI:='SI';  // SampleIdentification beliebig einstellbar, min2, max3 Stellen lang
             cxPB:='SR';  // SampleReport
             cxPA:='TO';  // TestOrder
             cxPV:='TS';  // TemporarySample
           end;
      end;
  if prgnr=999999
    then
      begin
        LizEintrag1:='Labor-Informationssystem für Chemische Analytik';
        LizEintrag2:='Demo-Version';
        LizEintrag3:='ISEB E. Suhling, Ritterhude';
        LizSprache:='DE';
        LizDezimalKz:=0;
      end;
  for i:=1 to ParamCount do
    if Copy(ParamStr(i),1,3)='/L='
      then LizSprache:=Ups(Copy(ParamStr(i),4,3));
  if Length(LizSprache)=0 then LizSprache:='DE';  // notfalls umsetzen
  if (LizSprache='EN') and ((prgnr=11001) or (prgnr=9999))
    then
      begin
        cxPI:='SI';  // SampleIdentification beliebig einstellbar, min2, max3 Stellen lang
        cxPB:='SR';  // SampleReport
        cxPA:='TO';  // TestOrder
        cxPV:='TS';  // TemporarySample
      end;
  cxPIl:=Length(cxPI);   cxAPIl:=Length(cxAPI);
  cxPBl:=Length(cxPB);
  cxPAl:=Length(cxPA);
  cxPVl:=Length(cxPV);
  for i:=1 to ParamCount do
    if Ups(ParamStr(i))='/LDEBUG'
      then SprachenDebugFlag:=true;
end;                                  {##}

{s. d. g.}
end.
