{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 14.06.2000
  Eingabe von Texten in einfacher Form für Zwischenbilanz, G+V und EA.
  Für alle Verwaltungen gemeinsam.}

//Historie:
//XF 16.06.2014 Falls gibt es «Zusammenfassende Beurteilung», geht es IMMER auf Position #1
//XF 04.03.2015 «IKEA Zusammenfassende Beurteilung», neu kode

unit GridAusw;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ComCtrls,fUniLabAuftrag,uUniLabSql,uUniLabCSV,
  Typen, Sonstig, Calls, NetzIO, Grids, CheckLst;

type
  TGridAuswahl = class(TForm)
    InfoLabel: TLabel;
    Grid: TCheckListBox;
    OkButton: TButton;
    procedure Fertig(Sender: TObject);
    procedure JobEintragen(Sender: TObject);
    procedure Init(StrukturStr:string);
    procedure Vorbelegen(var PiSatz : ProbenType; const aCmpPiSatz : ProbenType);
    function Auslesen(var PiSatz : ProbenType):Boolean;
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure FormActivate(Sender: TObject);
    procedure WMSteuerung(var iMessage: TWMChar); message WM_USER+1;
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private-Deklarationen }
    MerkHint : TNotifyEvent;
    NetJobNr : integer;
    ms : TMemorystream;
    FAuftragSqlID : Integer;
    FPiSatz : ProbenType;
    FprpUniLabAuftrag: TUniLabAuftragF;
    FCmpPiSatz : ProbenType;
    function getAnzChecked():Integer;
    procedure VorbelegenPrim(const aPiSatz: ProbenType);
  public
    { Public-Deklarationen }
    property prpUniLabAuftrag: TUniLabAuftragF read FprpUniLabAuftrag write FprpUniLabAuftrag;
  end;


implementation

{$R *.DFM}

uses Funktion, Combo,  Vcl.DBGrids;

procedure TGridAuswahl.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  NetJobNr:=AddJob(self,gx('1521:Analysen auswählen'),0);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz für neue Jobs
  if WFix.GridAuswKoGross.y<600 then WFix.GridAuswKoGross.y:=600;
  if WFix.GridAuswKoGross.x<600 then WFix.GridAuswKoGross.x:=600;
  SetScreenPosSize(self,WFix.GridAuswKoord,WFix.GridAuswKoGross,NetJobNr);
  ms:=TMemorystream.Create;
end;

procedure TGridAuswahl.JobAustragen(Sender: TObject;
                                 var Action: TCloseAction);
begin
  MerkScreenPosSize(self,WFix.GridAuswKoord,WFix.GridAuswKoGross);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  Action:=caHide;
end;

procedure TGridAuswahl.FormDestroy(Sender: TObject);
begin
  ms.Free;
end;

procedure TGridAuswahl.Init(StrukturStr:string);
var i,j,sn,hx : integer;
    b : boolean;
    st : string;
    Struktur,aStruktur : StrukturType;
    AnSatz : AnalyseType;
    Stl : TStringlist;
    function Vergleich(var p1,p2) :boolean;  // p1 zeigt auf Analysenart (Oberstruktur), p2 zeigt auf Probenart
    var i : integer;
        b1 : array [1..5] of byte absolute p1;
        b2 : array [1..5] of byte absolute p2;
    begin
      Result:=false;
      if b1[1]=0 then exit; // kein Eintrag, nicht akzeptieren
      for i:=1 to 5 do
        if b1[i]>0  // nur in die Prüfung einbeziehen, wenn in Analysenart ausgefüllt ist
          then
            if b1[i]<>b2[i] then exit; // ist nicht gleich, keine Zuordnung
      Result:=true;
    end;
begin
  calls.SetStrukturString(StrukturStr,Struktur);
  StrukturStr:=calls.GetStrukturString(Struktur);
  hx:=0;
  for i:=1 to 5 do
    if Struktur.IP[i]>0 then hx:=i;
  Stl:=TStringlist.Create;
  for sn:=1 to fFilesize(fAnalyseart)-1 do
    begin
      LoadAnalyseart(sn,AnSatz);
      b:=false;
      if (AnSatz.Nummer>0) and
         ((AnSatz.Deaktiviert and 1)=0)
       then   // nur aktivierte zeigen
         begin
           if hx=0
             then b:=true  // alle, ohne Einschränkung
             else
               for j:=1 to 5 do
                 begin
                   st:=calls.GetStrukturStringAusKey(AnSatz.StrukturKey[j]);
                   calls.SetStrukturString(st,aStruktur);
                   if Vergleich(aStruktur.IP,Struktur.IP)
                     then begin b:=true; break; end;
                   {st:=calls.GetStrukturStringAusKey(AnSatz.StrukturKey[j]);    alte Prüfung, inkorrekt
                   // hier anders abprüfen! nicht einfach auf Stringlänge
                   h:=Length(st);
                   if (h>0) and (st=Copy(StrukturStr,1,h))
                     then begin b:=true; break; end;}
                 end;
         end;
      if b
        then Stl.Add(Copy(NoUmlaute(AnSatz.Oberbegriff)+Space(20),1,20)+Stri(sn));
    end;
  Stl.Sort;
  Grid.Items.Clear;
  ms.Clear;
  ms.SetSize(Stl.Count*4);
  for i:=0 to Stl.Count-1 do
    begin
      LoadAnalyseart(ValNr(Copy(Stl[i],21,6)),AnSatz);
      st:=Stri(AnSatz.Nummer);
      st:=Rights('000000000'+st,9);
      Delete(st,9,1); // letzte Versionsstelle
      Delete(st,1,2); // vordere Filialstelle
      Grid.Items.Add(st+' '+Strip(AnSatz.Oberbegriff));
      ms.Position:=i*4;
      ms.Write(AnSatz.Nummer,4);
    end;
  Stl.Free;
  j:=ClientHeight-Grid.Top-33-8;
  i:=(Grid.Items.Count*14) div j;
  if i>4 then i:=4;
  Grid.Columns:=i+1;
  //Show;
end;

procedure TGridAuswahl.VorbelegenPrim(const aPiSatz : ProbenType);
var i,j,p : integer;
begin
  for j:=1 to MaxPruefAuftrag do
  begin
    if aPiSatz.PruefAuftrag[j].Art>0
      then
        begin
          for i:=0 to Grid.Items.Count-1 do
            begin
              ms.Position:=i*4;
              ms.Read(p,4);
              if p=aPiSatz.PruefAuftrag[j].Art
                then begin Grid.Checked[i]:=true; break; end;
            end;
        end;
  end;

  for j:=1 to 20 do
  begin
    if aPiSatz.WennDannTab[j].Art>0
      then
        begin
          for i:=0 to Grid.Items.Count-1 do
            begin
              ms.Position:=i*4;
              ms.Read(p,4);
              if p=aPiSatz.WennDannTab[j].Art
                then begin Grid.Checked[i]:=true; break; end;
            end;
        end;
  end;
end;

procedure TGridAuswahl.Vorbelegen(var PiSatz : ProbenType; const aCmpPiSatz : ProbenType);
var i,j,p : integer;
begin
  FCmpPiSatz := aCmpPiSatz;
  VorbelegenPrim(PiSatz);
//  VorbelegenPrim(aCmpPiSatz);
//  for j:=1 to MaxPruefAuftrag do
//  begin
//    if PiSatz.PruefAuftrag[j].Art>0
//      then
//        begin
//          for i:=0 to Grid.Items.Count-1 do
//            begin
//              ms.Position:=i*4;
//              ms.Read(p,4);
//              if p=PiSatz.PruefAuftrag[j].Art
//                then begin Grid.Checked[i]:=true; break; end;
//            end;
//        end;
//  end;
//
//  for j:=1 to 20 do
//    if PiSatz.WennDannTab[j].Art>0
//      then
//        begin
//          for i:=0 to Grid.Items.Count-1 do
//            begin
//              ms.Position:=i*4;
//              ms.Read(p,4);
//              if p=PiSatz.WennDannTab[j].Art
//                then begin Grid.Checked[i]:=true; break; end;
//            end;
//        end;
  FPiSatz := PiSatz;
end;

function TGridAuswahl.Auslesen(var PiSatz : ProbenType):Boolean;
var i,j,p,pZusmn,jz: integer;
    mBenoetigteMenge : Double;
    mAnalyseSatz : AnalyseType;
begin
  result := true;
  Clear(PiSatz.PruefAuftrag,Sizeof(PiSatz.PruefAuftrag));
  j:=0;
  for i:=0 to Grid.Items.Count-1 do
    if Grid.Checked[i]
      then
        begin
          ms.Position:=i*4;
          ms.Read(p,4);
          j:=j+1;
          if j<=MaxPruefauftrag then
          begin
            //XF 16.06.2014 Beginn
            pZusmn := p div 10; // Test Nr. ohne version
            // Falls gibt es «Zusammenfassende Beurteilung», geht es IMMER auf Position #1
            if (j>1) and
              ((pZusmn=1101997) or (pZusmn=1102999) or (pZusmn=1103016) or (pZusmn=1107579)
              or (pZusmn=1108037) or  (pZusmn=1303716)) then
            begin
              jz := j;
              while jz>1 do
              begin
                PiSatz.PruefAuftrag[jz].Art:=PiSatz.PruefAuftrag[jz-1].Art;
                jz:=jz-1;
              end;
              PiSatz.PruefAuftrag[1].Art:=p;
            end
            //XF 16.06.2014 Ende
            else
              PiSatz.PruefAuftrag[j].Art:=p;
          end;
        end;
  FPiSatz := PiSatz;
end;

procedure TGridAuswahl.Fertig(Sender: TObject);
begin
  Close;
end;

function TGridAuswahl.getAnzChecked: Integer;
var
  I: Integer;
begin
  result := 0;
  for I := 0 to Grid.Items.Count-1 do
  begin
    if Grid.Checked[i] then
      result := result + 1;
  end;
end;

procedure TGridAuswahl.FormActivate(Sender: TObject);
begin
  Application.OnHint:=nil;
end;

procedure TGridAuswahl.WMSteuerung(var iMessage: TWMChar);
begin
  if iMessage.CharCode = 11
    then Close;
end;

procedure TGridAuswahl.FormResize(Sender: TObject);
begin
  OkButton.Top:=ClientHeight-33;
  OkButton.Left:=(ClientWidth-OkButton.Width) div 2;
  Grid.Width:=ClientWidth-2*Grid.Left;
  Grid.Height:=ClientHeight-Grid.Top-33-8;
end;

procedure TGridAuswahl.FormShow(Sender: TObject);
begin
//   if Assigned(prpUniLabAuftrag) then
//   begin
//     prpUniLabAuftrag.srcDetail.DataSet.First;
//     while not prpUniLabAuftrag.srcDetail.DataSet.Eof do
//     begin
//       if not prpUniLabAuftrag.srcDetail.DataSet.FieldByName('LadisPruefAuftrag').IsNull then
//       begin
//         for I := 0 to Grid.Items.Count do
//         begin
//            mAuftragArt := Vali(Copy(Grid.Items[i], 1,6));
//            if prpUniLabAuftrag.srcDetail.DataSet.FieldByName('LadisPruefAuftrag').AsInteger = mAuftragArt then
//            begin
//              Grid.Checked[i] := true;
//              break;
//            end;
//         end;
//       end;
//       prpUniLabAuftrag.srcDetail.DataSet.Next;
//     end;
//     prpUniLabAuftrag.srcDetail.DataSet.First;
//     prpUniLabAuftrag.Show;
//   end;
end;

end.

