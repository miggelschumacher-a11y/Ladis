{i. i.}

//Historie:
//MD 08.12.2011 Umbau ErgebnisText- Match
//MD 12.10.2012 Erweiterung der "Ergebnisse in Textform" von 40 auf 800 Zeichen
//MD 30.10.2012 Analysesuche ohne Berücksichtigung der Struktur

unit Match;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Grids, Typen, Sonstig, Calls, uParameterEx, uParaWerEx;

const
  cFixParaListe                               = 10;
  cVarParaListe                               = 11;
  cWerParaListe                               = 12;
  cFixParaFuerAnalyse                         = 15;
  cVarParaFuerAnalyse                         = 16;
  cWerParaFuerAnalyse                         = 17;

type
  TMatchAuswahl = class(TForm)
    Label1: TLabel;
    Suchfeld: TEdit;
    SuchGrid: TStringGrid;
    Label2: TLabel;
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Init(Art,ListNr : integer; aParaListe : TParaListe = nil);
    procedure SuchfeldKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure SuchGridDblClick(Sender: TObject);
    procedure SuchfeldKeyPress(Sender: TObject; var Key: Char);
    procedure SuchGridKeyPress(Sender: TObject; var Key: Char);
    procedure SuchfeldKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure SuchfeldEnter(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private-Deklarationen }
    SuchArt : integer;
    ZaehlNr : integer;
    // Diese Liste bekommt keinen Speicher zugewiesen.
    // Sie dient nur als Pointer
    fParaListPtr : TParaListe;
    // Diese Liste bekommt Speicher zugewiesen, wird aber evtl. nicht verwendet.
    fParaList : TParaListe;
    procedure FuelleSensorikStringListe();
  public
    { Public-Deklarationen }
    SuchStr : string;
    SuchNummer : integer;
    SuchName   : string;
    SuchStrukturKey : char11;
    //SuchStrukturIp : array [1..5] of byte;
    KuLi,FilKey : integer;
    SensorikStl : TStringlist;
    ListName    : string;
  end;

implementation

{$R *.DFM}

uses NetzIO, Mvz, uFixPara, uParaVarEx;

procedure TMatchAuswahl.Button1Click(Sender: TObject);
begin
  Close;
end;

procedure TMatchAuswahl.FormCreate(Sender: TObject);
begin
  {$I *.txt}
  SensorikStl := TStringlist.Create;
  fParaList := TParaListe.Create;
  Left:=(Screen.Width-Width) div 2;
  Top:=(Screen.Height-Height) div 2;
  SuchGrid.Hint:=gx('2172:|Mit Enter übernehmen Sie diese Auswahl');
  SuchStr:='';
  SuchNummer:=0;
  SuchName:='';
  ZaehlNr:=0;
  KuLi:=0;
  FilKey:=0;
  Clear(SuchStrukturKey,Sizeof(SuchStrukturKey));
  //Clear(SuchStrukturIp,Sizeof(SuchStrukturIp));
  ActiveControl:=Suchfeld;
  SuchGrid.Color:=clLtGray;
  ListName:='';
end;

procedure TMatchAuswahl.FormDestroy(Sender: TObject);
begin
  SensorikStl.Free;
  fParaList.Free;
end;

procedure TMatchAuswahl.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caHide;
end;

procedure TMatchAuswahl.Init(Art,ListNr : integer; aParaListe : TParaListe = nil);
var w : word;
    i,j,k,sn : integer;
    st,sh : string;
    fs : TFilestream;
    Methode : MethodeType;
    ParaFix : ParaFixType;
    ParaVar : ParaVarType;
    ParaWer : ParaWerType;
    Stl     : TStringList;
    mParameter : IParameter;
    mSplitSuchText: TStringlist;
    mSatzNr: integer;
begin
  fParaListPtr := aParaListe;
  SensorikStl.Clear;
  mSplitSuchText:= TStringlist.Create;
  Stl:= TStringList.Create;
  try
    Suchart:=Art;
    st:=Strip(SuchStr);

    mSplitSuchText.Delimiter := '=';
    mSplitSuchText.DelimitedText := st;
    if(mSplitSuchText.Count > 1)
    then SuchFeld.Text:= Trim(mSplitSuchText[1])
    else begin
      if Length(st)>0
      then begin
        if ValNr(st)>0
        then begin
          w:=Pos(' ',st);
          if w>0
          then Delete(st,1,w);
        end;
      end;//if
      Suchfeld.Text:=st;
    end;//if

    case SuchArt of
     1 : begin
           Label2.Caption:=gx('2173:Analysen');
           SuchfeldKeyUp(nil,w,[]);
         end;
     2 : begin
           Label2.Caption:=gx('2174:Kunden');
           SuchfeldKeyUp(nil,w,[]);
         end;
     3 : begin
           Label2.Caption:=gx('2175:Lieferanten');
           SuchfeldKeyUp(nil,w,[]);
         end;
     4 : begin
           Label2.Caption:=gx('2176:Sonst. Adressen');
           SuchfeldKeyUp(nil,w,[]);
         end;
     5 : begin
           Label2.Caption:=gx('2177:Mitarbeiter');
           SuchfeldKeyUp(nil,w,[]);
         end;
     {5 : begin
           Label2.Caption:='PI-Nummern';
           SuchfeldKeyUp(nil,w,[]);
           ActiveControl:=SuchGrid;
         end;
     6 : begin
           Label2.Caption:='PB-Nummern';
           SuchfeldKeyUp(nil,w,[]);
         end;}
     7 : begin
           Label2.Caption:=gx('2178:Firmennamen');
           SuchfeldKeyUp(nil,w,[]);
         end;
     8 : begin
           Label2.Caption:=gx('2179:Ansprechpartner');
           Width:=Width+100;
           SuchGrid.Width:=SuchGrid.Width+100;
           SuchGrid.ColCount:=3;
           SuchGrid.ColWidths[1]:=80;
           SuchGrid.ColWidths[2]:=120;
           SuchfeldKeyUp(nil,w,[]);
         end;
     9 : begin
           Label2.Caption:=gx('2180:Telefonnummern');
           SuchGrid.ColCount:=3;
           SuchGrid.ColWidths[1]:=80;
           SuchGrid.ColWidths[2]:=120;
           SuchfeldKeyUp(nil,w,[]);
         end;

     cFixParaListe:
     begin
       if not Assigned(fParaListPtr)
       then begin
         fParaList.clear;
         calls.OpenParaFix(ListNr,fs);
         if fs<>nil then
         begin
           LoadParaFix(0,ParaFix,fs);
           ListName:=Strip(ParaFix.TextD);

           for sn:=1 to (fs.Size div Sizeof(ParaFix))-1
           do begin
             LoadParaFix(sn,ParaFix,fs);

             if (ParaFix.Nummer <= 0)
             or (ParaFix.deaktiviert=1)
             then Continue;

             fParaList.add(TFixPara.Create(ParaFix, sn, ListNr));
           end;//for

           fParaList.SortTextD;
           fParaListPtr := fParaList;
         end;//if
         FreeAndNil(fs);
       end;//if

       FuelleSensorikStringListe();

       i:=ValNr(SuchStr);
       if (i>0) and (i<SensorikStl.Count)
         then SuchFeld.Text:=Strip(SensorikStl[i]);
       Label2.Caption:=ListName;
       SuchfeldKeyUp(nil,w,[]);

     end;

     cVarParaListe:
     begin
       if not Assigned(fParaListPtr)
       then begin
         fParaList.Clear;
         calls.OpenParaVar(ListNr,fs);
         if fs<>nil
         then begin
           LoadParaVar(0,ParaVar,fs);
           GetStlFromBuffer(ParaVar.TextD,SizeOf(ParaVar.TextD),Stl);       //MD 17.10.2012
           ListName:=Strip(Stl[0]);                                         //MD 17.10.2012
           Stl.Clear;                                                       //MD 17.10.2012

           for sn:=1 to (fs.Size div Sizeof(ParaVar))-1
           do begin
             LoadParaVar(sn,ParaVar,fs);

             if (ParaVar.Nummer <= 0)
             or (ParaVar.deaktiviert=1)
             then Continue;

             mParameter := TParaVarEx.Create();
             (mParameter as  TParaVarEx).ParaVar := ParaVar;
             mParameter.SatzNr := sn;
             fParaList.add(mParameter);
           end;//for

           fParaList.SortTextD;
           fParaListPtr := fParaList;
         end;//if

         FreeAndNil(fs);
       end; //if

       FuelleSensorikStringListe();

       Label2.Caption:=ListName;
       SuchfeldKeyUp(nil,w,[]);
     end;

     cWerParaListe:
     begin
       if not Assigned(fParaListPtr)
       then begin
         calls.OpenParaWer(ListNr,fs);
         if (fs<>nil)
         then begin
           fParaList.Clear;
           LoadParaWer(0,ParaWer,fs);
           GetStlFromBuffer(ParaWer.TextD,SizeOf(ParaWer.TextD),Stl);       //MD 12.10.2012
           ListName:=Strip(Stl[0]);                                         //MD 12.10.2012
           Stl.Clear;                                                       //MD 12.10.2012

           for sn:=1 to (fs.Size div Sizeof(ParaWer))-1
           do begin
             LoadParaWer(sn,ParaWer,fs);

             if (ParaWer.Nummer <= 0)
             or (ParaWer.deaktiviert=1)
             then Continue;

             mParameter := TWerParaEx.Create;
             (mParameter as TWerParaEx).LadisWerPara := ParaWer;
             mParameter.SatzNr := sn;

             fParaList.Add(mParameter);
           end;//for

           fParaList.SortTextD;
           fParaListPtr := fParaList;
         end;//if
         FreeAndNil(fs);
       end;//if

       FuelleSensorikStringListe();

       i:=ValNr(SuchStr);

       if (i>0)
       and (i<SensorikStl.Count)
       then SuchFeld.Text:=Strip(SensorikStl[i]);

       Label2.Caption:=ListName;
       SuchfeldKeyUp(nil,w,[]);
     end;

     13: begin
           i:=ValNr(SuchStr);
           if (i>0)
             then
               begin
                 i:=MethodeNrVz.ReadInt(i);
                 LoadMethode(i,Methode);
                 SuchFeld.Text:=Strip(Methode.Bezeichnung);
               end;
           Label2.Caption:=gx('2181:Methoden');
           SuchfeldKeyUp(nil,w,[]);
         end;
     14,18: begin
           Label2.Caption:=gx('2182:Strukturen');
           SuchfeldKeyUp(nil,w,[]);
         end;

     cFixParaFuerAnalyse:
     begin
       if not Assigned(fParaListPtr)
       then begin
         fParaList.Clear;

         for i:=1 to 99
         do begin
           calls.OpenParaFix(i,fs);

           if fs<>nil
           then begin
             LoadParaFix(0,ParaFix,fs);
             fs.Free;

             // Hier werden Nummer und SatzNr gesetzt. obwohl i nicht die SatzNr ist.
             // Diese wird aber später zur Anzeige verwendet.
             mParameter := TFixPara.Create(ParaFix,i,i);
//             (mParameter as TFixPara).ParaVar := ParaVar;
//             mParameter.Nummer := i;
//             mParameter.SatzNr := i;
             fParaList.Add(mParameter);
           end;//if
         end;//for

         fParaList.SortSatzNr;
         fParaListPtr := fParaList;
       end; //if

       FuelleSensorikStringListe();
       TryStrToInt(SuchFeld.Text, mSatzNr);
       mParameter := fParaListPtr.FindSatzNr(mSatzNr);
       if Assigned(mParameter)
       then SuchFeld.Text := mParameter.TextD;

//       SensorikStl.Add('');
//       for i:=1 to 99 do
//         begin
//           calls.OpenParaFix(i,fs);
//           if fs<>nil
//             then
//               begin
//                 LoadParaFix(0,ParaFix,fs);
//                 fs.Free;
//                 ListName:=Strip(ParaFix.TextD);
//                 SensorikStl.Add(ListName);
//               end
//             else SensorikStl.Add('');
//         end;
//       i:=ValNr(SuchStr);
//       if (i>0) and (i<SensorikStl.Count) then SuchFeld.Text:=Strip(SensorikStl[i]);
       Label2.Caption:=gx('2183:Fix-Listen');
       SuchfeldKeyUp(nil,w,[]);
     end;

     cVarParaFuerAnalyse:
     begin
       if not Assigned(fParaListPtr)
       then begin
         fParaList.Clear;

         for i:=1 to 99
         do begin
           calls.OpenParaVar(i,fs);

           if fs<>nil
           then begin
             LoadParaVar(0,ParaVar,fs);
             fs.Free;

             mParameter := TParaVarEx.Create;
             (mParameter as TParaVarEx).ParaVar := ParaVar;
             // Hier werden Nummer und SatzNr gesetzt. obwohl i nicht die SatzNr ist.
             // Diese wird aber später zur Anzeige verwendet.
             mParameter.Nummer := i;
             mParameter.SatzNr := i;
             fParaList.Add(mParameter);
           end;//if
         end;//for

         fParaList.SortSatzNr;
         fParaListPtr := fParaList;
       end; //if

       FuelleSensorikStringListe();
       TryStrToInt(SuchFeld.Text, mSatzNr);
       mParameter := fParaListPtr.FindSatzNr(mSatzNr);
       if Assigned(mParameter)
       then SuchFeld.Text := mParameter.TextD;

       Label2.Caption:=gx('2184:Var-Listen');
       SuchfeldKeyUp(nil,w,[]);
     end;

     cWerParaFuerAnalyse:
     begin
       if not Assigned(fParaListPtr)
       then begin
         fParaList.Clear;

         for i:=1 to 99
         do begin
           calls.OpenParaWer(i,fs);

           if fs<>nil
           then begin
             LoadParaWer(0,ParaWer,fs);
             fs.Free;

             mParameter := TWerParaEx.Create;
             (mParameter as TWerParaEx).LadisWerPara := ParaWer;
             // Hier werden Nummer und SatzNr gesetzt. obwohl i nicht die SatzNr ist.
             // Diese wird aber später zur Anzeige verwendet.
             mParameter.Nummer := i;
             mParameter.SatzNr := i;
             fParaList.Add(mParameter);
           end;//if
         end;//for

         fParaList.SortSatzNr;
         fParaListPtr := fParaList;
       end; //if

       FuelleSensorikStringListe();

       TryStrToInt(SuchFeld.Text, mSatzNr);
       mParameter := fParaListPtr.FindSatzNr(mSatzNr);
       if Assigned(mParameter)
       then SuchFeld.Text := mParameter.TextD;

//       SensorikStl.Add('');
//       for i:=1 to 99 do
//         begin
//           calls.OpenParaWer(i,fs);
//           if fs<>nil
//             then
//               begin
//                 LoadParaWer(0,ParaWer,fs);
//                 fs.Free;
//                 ListName:=Strip(copy(ParaWer.TextD,1,35));
//                 SensorikStl.Add(ListName);
//               end
//             else SensorikStl.Add('');
//         end;
//       i:=ValNr(SuchStr);
//       if (i>0) and (i<SensorikStl.Count) then SuchFeld.Text:=Strip(SensorikStl[i]);
       Label2.Caption:=gx('2185:Werte-Listen');
       SuchfeldKeyUp(nil,w,[]);
     end;

     29..31: begin
           case SuchArt of                     {##}
            cVarParaListe : st:='POHEFE.TXT';
            cWerParaListe : st:='POSTAERK.TXT';
            13 : st:='POFARBEN.TXT';
            14 : st:='POKONSIS.TXT';
            cFixParaFuerAnalyse : st:='POGERUCH.TXT';
            cVarParaFuerAnalyse : st:='POGESMAK.TXT';
            cWerParaFuerAnalyse : st:='POTAUELE.TXT';
            18 : st:='POSONST.TXT';
            19 : st:='POLLEN.TXT';
            29 : st:='GRFARBEN.TXT';
            30 : st:='GRGERUCH.TXT';
            31 : st:='GRGESMAK.TXT';
            else st:='';
           end;                                {##}
           st:=NormDirVz+st;
           if FileExists(st)
             then SensorikStl.LoadFromFile(st);
           if SuchArt=19
             then                       // Pollen umbauen
               begin
                 for i:=0 to SensorikStl.Count-1 do
                   begin
                     st:=SensorikStl[i];
                     k:=Pos('=',st);
                     sh:=Copy(st,1,k);
                     Delete(st,1,k);
                     st:=sh+GetStringAbschnitt(st,3)+','+GetStringAbschnitt(st,2);//+','+GetStringAbschnitt(st,0);
                     {j:=Pos('|',st);
                     if (j>k) and (k>0) then Delete(st,k+1,j-k);
                     j:=Pos('|',st);
                     if (j>k) and (k>0) then Delete(st,k+1,j-k);  // nur botanisch übrig lassen
                     j:=Pos('|',st);
                     st:=Copy(st,1,k)+Copy(st,j+1,255)+' '+Copy(st,k+1,j-k);}
                     SensorikStl[i]:=st;
                   end;
               end;
           j:=ValNr(SuchStr);
           if j>0
             then
               begin
                 for i:=0 to SensorikStl.Count-1 do
                   if ValNr(SensorikStl[i])=j
                     then
                       begin
                         st:=SensorikStl[i];
                         j:=Pos('=',st); if j>0 then Delete(st,1,j);
                         SuchFeld.Text:=Strip(st);
                         break;
                       end;
               end
             else SuchStr:='';
           Label2.Caption:=gx('2186:Pollenanalyse-Teilbereich');
           SuchfeldKeyUp(nil,w,[]);
         end;

     20: begin
           st:=NormDirVz+'POLLEN.TXT';        //##
           if FileExists(st)
           then SensorikStl.LoadFromFile(st);

           i:=ValNr(SuchStr);
           if (i>0) and (i<SensorikStl.Count)
           then SuchFeld.Text:=Strip(SensorikStl[i]);

           Label2.Caption:=gx('2187:Pollen-Auswahl');
           SuchfeldKeyUp(nil,w,[]);
         end;

     21: begin
           st:=NormDirVz+'SENSOR1.TXT';    //##
           if FileExists(st)
             then SensorikStl.LoadFromFile(st);
           i:=ValNr(SuchStr);
           if (i>0) and (i<SensorikStl.Count)
             then SuchFeld.Text:=Strip(SensorikStl[i]);
           Label2.Caption:=gx('2188:Frucht-Sensorik');
           SuchfeldKeyUp(nil,w,[]);
         end;
     22: begin
           Label2.Caption:=gx('2189:Ergebnistexte');
           w:= vali(Suchfeld.Text);
           SuchfeldKeyUp(nil,w,[]);
         end;
     23 : begin    //nach Oberbegriff der Analysearten ohne Vorauswahl der Struktur
           Label2.Caption:=gx('5684:Analysen o. Struktur');
           SuchfeldKeyUp(nil,w,[]);
         end;
    end;
  finally
    mSplitSuchText.Free;
    Stl.Free;
  end;
end;

procedure TMatchAuswahl.SuchfeldKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
var MerkNr,mx : integer;
    function BedingtesCompare(s1,s2:string) : boolean;
    var i,mx : integer;
    begin
      Result:=true;
      mx:=Length(s1);
      if Length(s2)<mx then begin Result:=false; exit; end; // ist kürzer, fällt raus
      for i:=1 to mx do
        if (s1[i]<>'?') and (s1[i]<>Upcase(s2[i]))
          then begin Result:=false; exit; end;
    end;
//MD 30.10.2012 Beginn
    function VolltextCompare(s1,s2:string) : boolean;
    var mx : integer;
    begin
      Result:=true;
      mx:=Length(s1);
      if Length(s2)<mx then begin Result:=false; exit; end; // ist kürzer, fällt raus
      if Pos(UpperCase(s1),UpperCase(s2))=0
          then begin Result:=false; exit; end;
    end;
//MD 30.10.2012 Ende
    procedure SensorikSucheAlt;
    var st,sh : string;
        sn,z : integer;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      for sn:=0 to SensorikStl.Count-1 do
        begin
          st:=NoUmlaute(SensorikStl[sn]);
          if Length(st)>0
          then  // nur belegte Felder anzeigen
          if BedingtesCompare(sh,st)
            then
              begin
                SuchGrid.Cells[0,z]:=Stri(sn);
                SuchGrid.Cells[1,z]:=Strip(SensorikStl[sn]);
                if sn>mx then mx:=sn;
                z:=z+1;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;

    procedure SensorikSuche;
    var st,sh : string;
        sn,z : integer;
        mParaPtr: IParameter;
    begin
      mParaPtr := nil;
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      fParaListPtr.SortTextD;
      for sn:=0 to SensorikStl.Count-1 do
      begin
        st:=NoUmlaute(SensorikStl[sn]);
        if Length(st)>0
        then  // nur belegte Felder anzeigen
        if BedingtesCompare(sh,st)
        then begin
          if(Assigned(fParaListPtr))
          then mParaPtr := fParaListPtr.FindTextD(Trim(Strip(SensorikStl[sn])));

          if(Assigned(mParaPtr))
          then
          begin
            SuchGrid.Cells[0,z]:= StrI(mParaPtr.SatzNr);
            SuchGrid.Cells[1,z]:= mParaPtr.TextD;
          end else
          begin
            SuchGrid.Cells[0,z]:=Stri(sn);
            SuchGrid.Cells[1,z]:=Strip(SensorikStl[sn]);
          end;//if

          if sn>mx then mx:=sn;
          z:=z+1;
        end;

        if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount)
        then break;
      end;//for

      if z<12
      then z:=12;

      SuchGrid.RowCount:=z;
    end;
    procedure PollenanalyseSuche;
    var st,sh : string;
        i,k,sn,z : integer;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      for k:=0 to SensorikStl.Count-1 do
        begin
          st:=NoUmlaute(SensorikStl[k]);   // Format
          i:=Pos('=',st); if i>0 then Delete(st,1,i);
          if BedingtesCompare(sh,st)
            then
              begin
                st:=SensorikStl[k];
                sn:=ValNr(st);
                i:=Pos('=',st); if i>0 then Delete(st,1,i);
                SuchGrid.Cells[0,z]:=Stri(sn);
                SuchGrid.Cells[1,z]:=Strip(st);
                if sn>mx then mx:=sn;
                z:=z+1;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure AnalysenSuche;
    var sh : string;
        nr,sn,z : integer;
        found : boolean;
        hSatz : AnalyseType;
        StrukturStr : string;
        function CheckIp : boolean;
        var i,j : integer;
            st,sh : string;
            Struktur : StrukturType;
        begin
          Result:=false;
          if (hSatz.Deaktiviert and 1)>0 then exit;  // deaktivierte nicht zeigen
          for j:=1 to 5 do
            begin
              sh:=hSatz.StrukturKey[j];
              if calls.GetStrukturLenAusKey(sh)>0
               then
                begin
                  st:=SuchStrukturkey;                              // diese Probe, beim init gemerkt
                  if GetStrukturLenAusKey(st)>GetStrukturLenAusKey(sh) // die prüflänge ist noch zu groß
                    then   // kann Unterpunkt sein, deshalb den Proben-strukturkey temporär kürzen
                      begin
                        calls.SetStrukturString(GetStrukturStringAusKey(st),Struktur);
                        i:=calls.GetStrukturLenAusKey(sh);      // Länge des Analysenstrings
                        if i<5 then Struktur.Ip[i+1]:=0;        // Folgestelle Null = key kürzen
                        st:=calls.GetStrukturString(Struktur);  // gekürzten Strukturstring holen
                        st:=calls.GetStrukturKeyAusString(st);  // jetzt in key umwandeln
                      end;
                  if st=sh  // Suchstruktur ist Unterpunkt von Analysenart, diese darf verwendet werden
                    then begin Result:=true; exit; end; // fertig, gefunden, gehört dazu
                end;
            end;
        end;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      StrukturStr:=calls.GetStrukturStringAusKey(SuchStrukturKey); // beim init gemerkt
      z:=0;
      AnalyseVz.FirstInt(nr,sn,found);
      while found do
      begin
        LoadAnalyseart(sn,hSatz);
        if BedingtesCompare(sh,NoUmlaute(Strip(hSatz.Oberbegriff))) and (sn>0) then
        begin
          //if hSatz.Deaktiviert=0            // nur falls nicht deaktiviert
          if ((hSatz.Deaktiviert=0) or (hSatz.Deaktiviert=2)) then              //XF 24.03.2017
          begin
            if CheckIp then
            begin
              SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
              SuchGrid.Cells[1,z]:=Strip(hSatz.Oberbegriff);
              if (hSatz.Deaktiviert=2) then                                     //XF 24.03.2017
              begin
                SuchGrid.Cells[1,z] := SuchGrid.Cells[1,z] + ' (Rückspr.!)';
              end;
              if hSatz.Nummer>mx then
                mx:=hSatz.Nummer;
              z:=z+1;
            end;
          end;
        end;
        if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
        AnalyseVz.NextInt(nr,sn,found);
      end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure KundenSuche;
    var st,sh : astring;
        sn,z : integer;
        found : boolean;
        hSatz : KundenType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      KundenSuVz.FirstStr(st,sn,found);
      while found do
        begin
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                LoadKunde(sn,hSatz);
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                      SuchGrid.Cells[1,z]:=Strip(hSatz.KKuerzel);
                      if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          KundenSuVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure KundenFirmaSuche;
    var st,sh : astring;
        sn,z : integer;
        found : boolean;
        hSatz : KundenType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      KundenFiVz.FirstStr(st,sn,found);
      while found do
        begin
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                LoadKunde(sn,hSatz);
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                      SuchGrid.Cells[1,z]:=Strip(hSatz.Firma);
                      if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          KundenFiVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure KundenAnsprechSuche;
    var i : integer;
        st,sh : astring;
        sn,z : integer;
        found : boolean;
        hSatz : KundenType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      KundenNaVz.FirstStr(st,sn,found);
      while found do
        begin
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                LoadKunde(sn,hSatz);
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                      SuchGrid.Cells[1,z]:=Strip(hSatz.KKuerzel);
                      for i:=1 to 10 do
                        if Strip(Ups(hSatz.Ansprechpartner[i].Name))=Strip(st)
                          then SuchGrid.Cells[2,z]:=Strip(hSatz.Ansprechpartner[i].Name)+','+
                                                    Strip(hSatz.Ansprechpartner[i].Vorname);
                      if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          KundenNaVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure LieferSuche;
    var st,sh : astring;
        sn,z : integer;
        found : boolean;
        hSatz : KundenType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      LieferSuVz.FirstStr(st,sn,found);
      while found do
        begin
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                LoadLiefer(sn,hSatz);
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                      SuchGrid.Cells[1,z]:=Strip(hSatz.LKuerzel);
                      if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          LieferSuVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure AdressSuche;
    var st,sh : astring;
        sn,z : integer;
        found : boolean;
        hSatz : KundenType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      AdressSuVz.FirstStr(st,sn,found);
      while found do
        begin
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                LoadAdress(sn,hSatz);
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                      SuchGrid.Cells[1,z]:=Strip(hSatz.LKuerzel);
                      if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          AdressSuVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure PaketpreisSuche;
    var st,sh : astring;
        sn,z,nr : integer;
        found : boolean;
        hSatz : PaketType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      PaketVz.FirstInt(nr,sn,found);
      while found do
        begin
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                LoadPaket(sn,hSatz);
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      //hsatz.Kuerzel
                      SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                      SuchGrid.Cells[1,z]:=Strip(hSatz.Kuerzel);
                      if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          AdressSuVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure MethodenSuche;
    var st,sh : astring;
        sn,z : integer;
        found : boolean;
        hSatz : MethodeType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      MethodeSuVz.FirstStr(st,sn,found);
      while found do
        begin
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                LoadMethode(sn,hSatz);
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                      SuchGrid.Cells[1,z]:=Strip(hSatz.Bezeichnung);
                      if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          MethodeSuVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure StrukturenSuche;
    var i,j,sn,z,k : integer;
        st,sh,su : astring;
        found : boolean;
        hSatz : StrukturType;
        ip : array [1..5] of byte;
        const le : array [1..5] of byte = (1,2,2,2,3);
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      for i:=1 to Length(sh) do
        begin
          if sh[i]=',' then sh[i]:='.';
          if sh[i]='/' then sh[i]:='.';
          if Pos(sh[i],'0123456789.')=0 then sh[i]:=' ';
        end;
      sh:=NoBlank(sh);
      if sh<>Suchfeld.Text
        then
          begin
            Suchfeld.Text:=sh;
            Suchfeld.SelStart:=Length(sh);
            Suchfeld.SelLength:=0;
          end;
      Clear(ip,sizeof(ip));
      k:=0;
      st:=sh;
      for j:=1 to 5 do
        begin
          i:=ValNr(st);
          if Length(Stri(i))>le[j] then i:=0;
          IP[j]:=i;
          if i=0
            then break
            else
              begin
                k:=j; // ist noch belegt
                i:=Pos('.',st); if i=0 then i:=Length(st);
                if i>0 then Delete(st,1,i);   // vordere Zahl wegnehmen
              end;
        end;
      hSatz.Stufe:=k;
      for i:=1 to 5 do hSatz.IP[i]:=ip[i];
      st:=calls.GetStrukturString(hSatz);
      st:=calls.GetStrukturKey(hSatz);
      st:='';
      for i:=1 to 5 do
        if IP[i]>0
          then st:=st+Rights('000'+Stri(IP[i]),le[i])
          else break;

      sh:=st; k:=Length(sh);
      z:=0;
      StrukturVz.FirstStr(st,sn,found);
      while found do
        begin
          if (Copy(st,2,k)=sh) and (sn>0)
            then
              begin
                LoadStruktur(sn,hSatz);
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      su:=calls.GetStrukturString(hSatz);
                      SuchGrid.Cells[0,z]:=su;
                      SuchGrid.Cells[1,z]:=Strip(hSatz.Kuerzel);
                      if Length(su)>mx then mx:=Length(su);
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          StrukturVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
      SuchGrid.ColWidths[0]:=9*mx;
      mx:=0;  // keine Einstellung mehr notwendig
    end;
    procedure StrukturenSucheAlpha;
    var sn,z : integer;
        st,sh,su,s1 : astring;
        found : boolean;
        hSatz : StrukturType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      StrukturVz.FirstStr(st,sn,found);
      while found do
        begin
          if (sn>0)
            then
              begin
                LoadStruktur(sn,hSatz);
                s1:=Strip(hSatz.Kuerzel);
                if BedingtesCompare(sh,s1) and (sn>0)
                  then
                    begin
                      su:=calls.GetStrukturString(hSatz);
                      SuchGrid.Cells[0,z]:=su;
                      SuchGrid.Cells[1,z]:=Strip(hSatz.Kuerzel);
                      if Length(su)>mx then mx:=Length(su);
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          StrukturVz.NextStr(st,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
      SuchGrid.ColWidths[0]:=9*mx;
      mx:=0;  // keine Einstellung mehr notwendig
    end;
    procedure ErgebnistextSuche;
    var st,sh : astring;
        sn,z,x : integer;                                                       //MD 08.12.2011
        hSatz : ErgTextType;
    begin
//MD 08.12.2011 Beginn
      x:= vali(Suchfeld.Text);
      LoadErgText(x,hsatz);
      sh:=Strip(hSatz.Kuerzel);
//MD 08.12.2011 Ende
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      for sn:=1 to fFilesize(fErgebnistext)-1 do
        begin
          LoadErgText(sn,hSatz);
          st:=NoUmlaute(hSatz.Kuerzel);
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                if true
                  then     // nur falls nicht deaktiviert
                    begin
                      SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                      SuchGrid.Cells[1,z]:=Strip(hSatz.Kuerzel);
                      if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                      z:=z+1;
                    end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end;
    procedure ZugriffSuche;
    var st,sh : astring;
        sn,z : integer;
        found : boolean;
        hSatz : ZugriffType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';

      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      ZugriffSuVz.FirstStr(st,sn,found);
      while found do
        begin
          if BedingtesCompare(sh,st) and (sn>0)
            then
              begin
                LoadZugriff(sn,hSatz);
                SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                SuchGrid.Cells[1,z]:=Strip(hSatz.KurzName);
                if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                z:=z+1;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          ZugriffSuVz.NextStr(st,sn,found);
        end;
      if z<10 then z:=10;
      SuchGrid.RowCount:=z;
    end;

//MD 30.10.2012 Beginn
    procedure AnalysenSucheOhneStruktur;
    var sh : string;
        nr,sn,z : integer;
        found : boolean;
        hSatz : AnalyseType;
    begin
      sh:=Strip(Suchfeld.Text);
      if sh='*' then sh:='';
      sh:=Copy(NoUmlaute(sh),1,16);
      z:=0;
      AnalyseVz.FirstInt(nr,sn,found);
      while found do
        begin
          LoadAnalyseart(sn,hSatz);
          if VollTextCompare(sh,NoUmlaute(Strip(hSatz.Oberbegriff))) and (sn>0)
            then
              begin
               if hSatz.Deaktiviert=0
                then                    // nur falls nicht deaktiviert
                  begin
                    SuchGrid.Cells[0,z]:=Stri(hSatz.Nummer);
                    SuchGrid.Cells[1,z]:=Strip(hSatz.Oberbegriff);
                    if hSatz.Nummer>mx then mx:=hSatz.Nummer;
                    z:=z+1;
                  end;
              end;
          if (MerkNr<>ZaehlNr) or (z=SuchGrid.RowCount) then break;
          AnalyseVz.NextInt(nr,sn,found);
        end;
      if z<12 then z:=12;
      SuchGrid.RowCount:=z;
    end; {AnalyseSucheOhneStruktur}
//MD 30.10.2012 Ende

begin
  MerkNr:=ZaehlNr;
  SuchGrid.ColCount:=2;
  SuchGrid.ColWidths[0]:=20;
  if SuchArt in [8,9]
    then
      begin
        SuchGrid.ColCount:=3;
        SuchGrid.ColWidths[1]:=100;
        SuchGrid.ColWidths[2]:=200;
      end;
  SuchGrid.RowCount:=300; //100;
  for mx:=0 to 299 do //99 do
    begin
      SuchGrid.Cells[0,mx]:='';
      SuchGrid.Cells[1,mx]:='';
      if SuchArt in [8,9]
        then SuchGrid.Cells[2,mx]:='';
    end;
  mx:=0;
  case SuchArt of
   1 : AnalysenSuche;
   2 : KundenSuche;
   3 : LieferSuche;
   4 : AdressSuche;
   5 : ZugriffSuche;

   7 : KundenFirmaSuche;
   8 : KundenAnsprechSuche;
   9 : PaketpreisSuche;

   cFixParaListe,
   cVarParaListe,
   cWerParaListe,
   cFixParaFuerAnalyse,
   cVarParaFuerAnalyse,
   cWerParaFuerAnalyse : SensorikSuche;

   13 : MethodenSuche;
   14 : StrukturenSuche;
   18 : StrukturenSucheAlpha;

   29..31 : PollenanalyseSuche;

   20,21: SensorikSucheAlt;

   22: ErgebnistextSuche;
   23: AnalysenSucheOhneStruktur;                                               //MD 30.10.2012
  end;

  if (mx>0)
  and not Assigned(fParaListPtr)
  then SuchGrid.ColWidths[0]:=9*Length(Stri(mx))
  else SuchGrid.ColWidths[0]:=30;
end;

procedure TMatchAuswahl.SuchGridDblClick(Sender: TObject);
var i,j,k : integer;
    st,sh : string;
    const le : array [1..5] of byte = (1,2,2,2,3);
begin
  Suchstr:=Strip(SuchGrid.Cells[0,SuchGrid.Row])+' '+
           Strip(SuchGrid.Cells[1,SuchGrid.Row]);
  SuchNummer:=ValNr(SuchGrid.Cells[0,SuchGrid.Row]);
  SuchName:=Strip(SuchGrid.Cells[1,SuchGrid.Row]);
  if Suchart=14
    then
      begin
        k:=0;
        st:=SuchGrid.Cells[0,SuchGrid.Row];
        sh:='';
        for j:=1 to 5 do
          begin
            i:=ValNr(st);
            if Length(Stri(i))>le[j] then i:=0;
            sh:=sh+Rights('0000'+Stri(i),le[j]);
            if i=0
              then break
              else
                begin
                  k:=j; // ist noch belegt
                  i:=Pos('.',st); if i=0 then i:=Length(st);
                  if i>0 then Delete(st,1,i);   // vordere Zahl wegnehmen
                end;
          end;
        sh:=Stri(k)+Copy(sh+'0000000000',1,10);  // ist jetzt genau 11 Stellen, Schlüssel
        SuchNummer:=StrukturVz.ReadStr(sh);      // fertig übersetzt auf Satznummer
      end;
  if Suchart=19
          then
            begin
              SuchName:='';
              for i:=0 to SensorikStl.Count-1 do
                if ValNr(SensorikStl[i])=SuchNummer
                  then begin SuchName:=SensorikStl[i]; break; end;
              if Length(SuchName)>0 then SuchStr:=SuchName;
            end;
  if SuchNummer=0
          then
            case SuchArt of
              1 : SuchStr:=gx('2190:0 alle Analysen');
              2 : SuchStr:=gx('2191:0 alle Kunden');
              3 : SuchStr:=gx('2192:0 alle Lieferanten');
              4 : SuchStr:=gx('2193:0 alle sonst.Adressen');
              5 : SuchStr:='';
              6 : SuchStr:='';
             14 : ;
             else SuchStr:='';
            end;
  ModalResult:=mrOk;
  Close;
end;

procedure TMatchAuswahl.SuchfeldKeyPress(Sender: TObject; var Key: Char);
begin
  if key=#9 then key:=#13;
  if key=#13
    then
      begin
        ActiveControl:=SuchGrid;
        key:=#0;
      end;
  if key=#27
    then
      begin
        key:=#0;
        Suchstr:='';
        ModalResult:=mrCancel;
        Close;
      end;
end;

procedure TMatchAuswahl.SuchGridKeyPress(Sender: TObject; var Key: Char);
begin
  if key=#13
    then begin key:=#0; SuchGridDblClick(Sender); end;
  if key=#27
    then
      begin
        key:=#0;
        Suchstr:='';
        ModalResult:=mrCancel;
        Close;
      end;
end;

procedure TMatchAuswahl.SuchfeldKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  ZaehlNr:=ZaehlNr+1;   // hiermit wird ein langsamer Suchprozeß unterbrochen
end;

procedure TMatchAuswahl.SuchfeldEnter(Sender: TObject);
begin
  SuchGrid.Row:=0;
end;

procedure TMatchAuswahl.FormResize(Sender: TObject);
begin
  if Width<257 then Width:=257;
  if Height<235 then Height:=235;
  SuchGrid.Width:=Width-22;
  SuchGrid.Height:=ClientHeight-SuchGrid.Top-8;
end;

procedure TMatchAuswahl.FuelleSensorikStringListe();
var
  s : string;
  i : integer;
  mParaPtr: IParameter;
begin
  SensorikStl.Clear;
  for I := 0 to fParaListPtr.Count - 1
  do begin
    mParaPtr := fParaListPtr[i];
    if (mParaPtr.Nummer>0)
    then s:= mParaPtr.TextD
    else s:='';

    SensorikStl.Add(s);
  end;//for
end;

{s. d. g.}
end.
