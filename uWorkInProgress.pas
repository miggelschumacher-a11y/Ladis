unit uWorkInProgress;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uProbenAnalysePA,
  uKostenstelle, uPruefsatz,Data.FmtBCD, uBasisList, dWorkInProgress;

type
  //Legt fest welche Aktion zum Suchen der Daten verwendet werden soll.
  //Bei „wpaCheckFromLadis“ werden die Daten aus den Ladis-Dateien für einen bestimmten Zeitraum durchsucht.
  //Bei „wpaCheckArchive“ werden die Daten aus der DB-Tabelle verwendet.
  TWIP_Action = (wpaCheckArchive,wpaCheckFromLadis);

  TWIP_Paket = class(TObject)
  private
    fLfdNr: Integer;
    fNummer: Integer;
    fPB_Nr: string;
  public
    property LfdNr: Integer read fLfdNr write fLfdNr;
    property Nummer: Integer read fNummer write fNummer;
    property PB_Nr: string read fPB_Nr write fPB_Nr;
  end;

  TWIP_PaketListe = class(TBasisList<TWIP_Paket>)
  end;

  TWorkInProgress = class(TProbenAnalysePA)
  private
    fEndpreis: TBCD;
    fFaktuDatum: TDateTime;
    fKostenstellenList: TKostenstellenList;
    fRabatt: TBCD;
    fVK_Preis: TBCD;
    fPA_Status: TPA_Status;
    fPB_Status: TPruefStatus;
    fKonto: string;
    fWIP_PaketListe: TWIP_PaketListe;
  public
    constructor Create;
    destructor Destroy; override;
    property Endpreis: TBCD read fEndpreis write fEndpreis;
    property FaktuDatum: TDateTime read fFaktuDatum write fFaktuDatum;
    property KostenstellenList: TKostenstellenList read fKostenstellenList;
    property Rabatt: TBCD read fRabatt write fRabatt;
    property VK_Preis: TBCD read fVK_Preis write fVK_Preis;
    property PA_Status: TPA_Status read fPA_Status write fPA_Status;
    property PB_Status: TPruefStatus read fPB_Status write fPB_Status;
    property Konto: string read fKonto write fKonto;
    property WIP_PaketListe: TWIP_PaketListe read fWIP_PaketListe write fWIP_PaketListe;
  end;

  TWorkInProgressList = class(TProbenAnalysePA_Liste)
  end;

  TWIP_Manager = class(TObject)
  private
    fGSum: TBCD;
    fPreisFix: Int64;
    fGSumBCD: TBCD;
    fPreisFixBCD: TBCD;
    fWorkInProgressData: TWorkInProgressData;
    fWorkInProgressList: TWorkInProgressList;
    function GetGSumBCD: TBCD;
    function GetPreisFixBCD: TBCD;
    procedure SetGSum(Value: TBCD);
    property GSum: TBCD read fGSum write SetGSum;
    property PreisFix: Int64 read fPreisFix write fPreisFix;
  public
    constructor Create;
    destructor Destroy; override;
    {{
    Abgrenzung offener Prüfberichte
    }
    procedure ExtractWorkInProgress(aClearList: Boolean = true);
    {{
    Abgrenzung offener Prüfberichte
    }
    class procedure StaticDoWorkInProgress(aClearList: Boolean = true); static;
    procedure WorkInProgessToDB;
    function NormalizeBcdWIP(const aWert: TBCD): TBCD;
    property GSumBCD: TBCD read GetGSumBCD;
    property PreisFixBCD: TBCD read GetPreisFixBCD;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
    property WorkInProgressList: TWorkInProgressList read fWorkInProgressList;
  end;


implementation

uses
  Sonstig, Typen, Calls, NetzIO, uConvertDatum, uException, uProbe, Variants, Inifiles, DateUtils,
  Math;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TWorkInProgress ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWorkInProgress.Create;
begin
  inherited Create(0, // aPaNr,
                   0, // aPI,
                   0, // aUlfd,
                   0, // aAnalyseNr,
                   0 // aKundeNr
                   );
  fKostenstellenList := TKostenstellenList.Create();
  fWIP_PaketListe := TWIP_PaketListe.Create();
end;

destructor TWorkInProgress.Destroy;
begin
  FreeAndNil(fWIP_PaketListe);
  FreeAndNil(fKostenstellenList);
  inherited Destroy;
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWIP_Manager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWIP_Manager.Create;
begin
  inherited Create;
  fWorkInProgressData := TWorkInProgressData.Create(nil);
  fWorkInProgressList := TWorkInProgressList.Create();
end;

destructor TWIP_Manager.Destroy;
begin
  FreeAndNil(fWorkInProgressList);
  FreeAndNil(fWorkInProgressData);
  inherited Destroy;
end;

{{
Abgrenzung offener Prüfberichte
}
procedure TWIP_Manager.ExtractWorkInProgress(aClearList: Boolean = true);
var i,sn,
    mJahr,mMonat,
    mVonJahr,mBisJahr,
    mVonMonat, mBisMonat,
    mMonatOffset,
    mAktuellesJahr,
    mAktuellerMonat: integer;
    mHeute: TDateTime;
    Dat : TTag;
    found,Testflag : boolean;
    mj : TMonatJahr;
//    PreisFix,GSum : int64;
    ProbenSatz : ProbenType;
    PruefSatz : PruefType;
    FaktuSatz : FaktuType;
    AnSatz : AnalyseType;
    ParaFix : ParaFixType;
    KuSatz : KundenType;
    StrukturSatz : StrukturType;
    st,Excelname : string;
    sa : astring;
    ky : astring;
    fs: TFilestream;
    PaketStl : TStringlist;
    mKostenstelle: TKostenstelle;
    mWorkInProgress: TWorkInProgress;
    mInt64: int64;
    mBCD: TBCD;
    mWIP_Paket : TWIP_Paket;
    mWIP_Action: TWIP_ACtion;
    mProbe: TProbe;
    mPB_Status: TPruefStatus;
    mPA_Status: TPA_Status;
    mPaket: string;
    mPI_Str: string;

    procedure Durchsuche(mj:TMonatJahr; var ProbenSatz:ProbenType; aWIP_Action: TWIP_Action);
    var i,j,k,pp,Konto,AnzKs : integer;
        b,MitRabatt : boolean;
        mRabatt,rb,MaxRab : real;
        AnteilSum,KostSum : int64;
        st : string;
        KostArr : array [1..5] of record Kostenstelle,Anteil,Betrag : integer; end;
        PreisArr : array [1..MaxPruefAuftrag] of record Preis:int64; PaketNr:integer; Belegt:boolean; end;
        PaketSatz : PaketType;
        PaketArr : array [1..MaxPruefAuftrag] of record PaketNr,lfdNr:integer; pbnr:char20; end;
        FaktuArr : array [1..MaxPruefAuftrag] of FaktuType;
        procedure PaketDurchsuchen;
        var i,j,k,l,ze,AnzMoeglich : integer;
            b : boolean;
            st : string;
            harr : array [1..15] of integer;
            harn : array [1..15] of integer;
            Stl : TStringlist;
        begin
          Clear(PaketArr,Sizeof(PaketArr));
          if DatumVali(Datum)<DatumGeti(1,4,2010) then exit;
          Stl:=TStringlist.Create;
          Stl.AddStrings(PaketStl);  // 30.10.2017 das vorher einmal aufgebaute Feld hier nur noch übernehmen
          AnzMoeglich:=0;
          for ze:=1 to MaxPruefAuftrag do
            if PaketArr[ze].PaketNr=0  // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
              then
                if ProbenSatz.PruefAuftrag[ze].Art>0
                  then
                    if PreisArr[ze].Belegt   // nur diese Posten werden berücksichtigt, tel.Fr.Gamradt 25.10.2017
                      then AnzMoeglich:=AnzMoeglich+1;

          for k:=Stl.Count-1 downto 0 do // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket)
           if ValNr(Copy(Stl[k],1,2))<=AnzMoeglich
           then  // brauche nicht 5er Paket bei 3 vorhandenen Analysen prüfen. Nach 5er-Paket einbuchen nur noch auf Rest prüfen.
            begin   // prüfe ein Paket, ob es vorhanden ist
              GetPaket(ValNr(Copy(Stl[k],3,8)),PaketSatz);
              Clear(harr,Sizeof(harr));
              Clear(harn,Sizeof(harn));
              b:=false; // keine Einschränkung vorhanden
              for i:=1 to 40 do if PaketSatz.NurKunde[i]>0 then b:=true;  // einschränkung vorhanden
              if b // Einschränkung vorhanden, jetzt auf KuNr prüfen
                then
                  for i:=1 to 40 do if PaketSatz.NurKunde[i]=KuSatz.Nummer then b:=false;  // false= Kunde darf Paket bekommen
              if PaketSatz.Aktiv=false   // 08.03.2024 nur aktive Paketpreise zulassen
                then b:=true; // nicht nehmen

              if b=false
              then // 30.10.2017 Einschränkung-prüfen hierher geholt, statt oben, false=ohne Einschränkung
              begin
               for j:=1 to 15 do
                begin
                  harr[j]:=-1; // muss nicht vorhanden sein, nicht definiert
                  if PaketSatz.AnalyseArr15[j].e[1]>0
                    then
                      begin
                        harr[j]:=0;  // nicht vorhanden, ist zu suchen
                        for ze:=1 to MaxPruefAuftrag do
                          if PaketArr[ze].PaketNr=0  // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
                            then
                              if ProbenSatz.PruefAuftrag[ze].Art>0
                                then
                                  if PreisArr[ze].Belegt   // nur diese Posten werden berücksichtigt, tel.Fr.Gamradt 25.10.2017
                                   then
                                   {if (PrSatz.PruefAuftrag[ze].Status in [1,2])  // 1=erfaßt, 2=fertig, 3=deaktiviert
                                       or
                                       ((PrSatz.PruefAuftrag[ze].Status=0) and NurAuftrag) // zusätzlich ab 2.9.06
                                        then
                                         if ProbenSatz.PruefAuftrag[ze].PaNr=PaNr
                                          then
                                           if (ProbenSatz.PruefAuftrag[ze].PBDat=0) and (NurAuftrag=false)
                                            then NichtOk:=true
                                            else }
                                              for l:=1 to 10 do  // 10 oder-Verknüpfungen möglich
                                                if (ProbenSatz.PruefAuftrag[ze].Art div 10)=(PaketSatz.AnalyseArr15[j].e[l] div 10)
                                                  then
                                                    begin
                                                      harr[j]:=PaketSatz.Nummer;
                                                      harn[j]:=ze;
                                                    end;
                      end;
                end;
               b:=true;
               for i:=1 to 15 do if harr[i]=0 then b:=false; // eine Analyse aus diesem Paket wurde nicht im Auftrag gefunden
               if b
                then   // alle geforderten Analysen wurden im Auftrag gefunden, jetzt Paketnr vermerken
                  begin
                    j:=0;
                    for i:=1 to 15 do
                     if harr[i]>0
                     then
                      begin
                        ze:=harn[i];
                        PaketArr[ze].PaketNr:=PaketSatz.Nummer;
                        if PreisArr[ze].Preis=0
                          then PaketArr[ze].PaketNr:=0 // vorher kein Preis, jetzt auch nicht übernehmen, z.B. Zusammenfassung
                          else
                            begin
                              j:=j+1;
                              PaketArr[ze].lfdNr:=j;  // zur Kennung, nur bei 1 wirklich anzeigen
                            end;
                        st:=GetPiKey(ProbenSatz.PruefAuftrag[ze].PBDat,ProbenSatz.PruefAuftrag[ze].PBLfd);
                        SetStr(st,PaketArr[ze].pbnr,Sizeof(PaketArr[ze].pbnr));
                        AnzMoeglich:=AnzMoeglich-1;  // für weiteres Paketsuchen schränkt das weiter ein
                      end;
                  end;
              end;
            end;
          Stl.Free;
        end;
        procedure PaketeSuchen;
        var j,ze : integer;
            r : real;
        begin
          PaketDurchsuchen;  // baut das PaketArray auf
          for ze:=1 to MaxPruefAuftrag do  // alle gefundenen Pakete müssen jetzt den Analysenpreis verändern
            if PaketArr[ze].PaketNr<>0
              then  // Paket verwenden
                begin
                  if PaketArr[ze].lfdNr=1
                    then
                      begin
                        FaktuSatz:=FaktuArr[ze];
                        {j:=FaktuVz.ReadInt(ProbenSatz.PruefAuftrag[ze].PaNr);  Optimierung: einfach aus Speicher lesen
                        if j>0
                          then
                            begin
                              fSeek(fFaktu,j);
                              fRead(fFaktu,FaktuSatz);
                            end
                          else FaktuSatz.KuNr:=0;}
                        GetKunde(FaktuSatz.KuNr,KuSatz);  //globaler!!  falsch!!! 02.04.2024 hier nochmals korrekt lesen
                        GetPaket(PaketArr[ze].PaketNr,PaketSatz);
                        j:=1;
                        if (KuSatz.PreisKategorie in [1..4]) and (KuSatz.PreisKategorie>j)  // 08.03.2024  4 statt 3 ab 2021
                          then j:=KuSatz.PreisKategorie;
                        r:=PaketSatz.VkPreis[j];  // Preis 1, 2 oder 3 nehmen  oder 4 (2024)
                        if KuSatz.RabattProzent_Neu>0
                          then
                            if PaketSatz.MaxRabatt<255
                              then
                                ;
                      end  // Paketpreis verwendet
                    else r:=0;  // den Paketpreis nur beim 1.Auftreten komplett einrechnen, bei allen anderen auf Null setzen
                  PreisArr[ze].Preis:=Val64(Rdms(r));  // Paketpreis überschreibt den bisher ermittelten Analysenpreis
                end;
        end;
        function PaStatus(PaNr:integer) : TPA_Status;
        var i,sn : integer;
            b1,b2,b3,found : boolean;
            hmj : TMonatJahr;
            st : astring;
            PaSatz : FaktuType;
            PruefSatz : PruefType;
        begin
          Result:=TPA_Status.pasNochOffenNichtFertig; // noch unerledigte
          if PaNr<=0 then exit;
          i:=FaktuVz.ReadInt(PaNr);
          fSeek(fFaktu,i);
          fRead(fFaktu,PaSatz);

          if PaSatz.FaktuDat>0
          then begin
            Result:= pasAbgerechnet;
            exit;
          end; // fertig berechnet

          b1:=false; b2:=false; b3:=false;
          st:=AnsiString(DatumStri(PaSatz.PiDat));
          hmj:=GetMJ(Vali(Copy(st,4,2)),Vali(Copy(st,7,4)));
          st:=GetPruefKey(PaSatz.PiDat,0,0);
          PruefVz.SearchStr(st,sn,found);
          //PruefVz.FirstStr(st,sn,found);
          while found do
            begin
              fSeek(fPruef,sn);
              fRead(fPruef,PruefSatz);
              if PruefSatz.PaNr=PaNr
                then
                  case PruefSatz.Status of
                    1 : b1:=true;   // fertig+offen
                    2 : b2:=true;   // fertig+zu
                    0 : b3:=true;   // noch offen, nicht fertig
                  end;
              if PruefSatz.PiDat>PaSatz.PiDat
                then found:=false  // fertig, mehr gibt es nicht
                else PruefVz.NextStr(st,sn,found); // weitersuchen
            end;
          if mj<>hmj
            then OpenArchiv(hmj);
          st:=GetPruefKey(PaSatz.PiDat,0,0);
          ArPruefVz.SearchStr(st,sn,found);
          while found do
            begin
              fSeek(fArPruef,sn);
              fRead(fArPruef,PruefSatz);
              if PruefSatz.PaNr=PaNr
                then
                  case PruefSatz.Status of
                    1 : b1:=true;   // fertig+offen
                    2 : b2:=true;   // fertig+zu
                    0 : b3:=true;   // noch offen, nicht fertig
                  end;
              if PruefSatz.PiDat>PaSatz.PiDat
                then found:=false  // fertig, mehr gibt es nicht
                else ArPruefVz.NextStr(st,sn,found); // weitersuchen
            end;

          if (mj<>hmj) and (mj>0)
          then OpenArchiv(mj);  // wieder das alte Archiv öffnen

          if b3
          then Result:= pasOffen // noch offen und nicht fertig
          else if b1
          then Result:= pasFertigOffen // noch offenes dabei
          else if b2
          then Result:= pasFertigZu; // nur fertig+zu
        end;
    begin
        Clear(PreisArr,Sizeof(PreisArr));
        Clear(FaktuArr,Sizeof(FaktuArr));
        //GetKunde(FaktuSatz.KuNr,KuSatz);
        GetKunde(ProbenSatz.KundenNummer0,KuSatz);
        for k:=1 to MaxPruefAuftrag do
          if (ProbenSatz.PruefAuftrag[k].Art>0) and
             (ProbenSatz.PruefAuftrag[k].PaNr>0) and    // PA-Nr schon erzeugt (ist immer so)
             (ProbenSatz.PruefAuftrag[k].PBDat>0) and   // PB schon erzeugt,
             (ProbenSatz.PruefAuftrag[k].PBDat<=Dat)    // aber PB nur bis zum Suchdatum
            then
              begin
                b:=false;
                j:=FaktuVz.ReadInt(ProbenSatz.PruefAuftrag[k].PaNr);
                if j>0
                  then
                    begin
                      fSeek(fFaktu,j);
                      fRead(fFaktu,FaktuSatz);
                      FaktuArr[k]:=FaktuSatz;     // Optimierung: parallel zu den Prüfaufträgen den Faktusatz merken
                      GetKunde(FaktuSatz.KuNr,KuSatz);
                      if (FaktuSatz.RechNr=0) or  // noch keine Rechnung geschrieben oder
                         (FaktuSatz.FaktuDat>Dat) // die Rechnung erst später geschrieben
                        then b:=true;             // dann: mit einrechnen
                      if b
                        then
                          if (FaktuSatz.KuNr<10000) or (FaktuSatz.KuNr=29900)
                            then b:=false;
                    end;
                if b
                  then
                    begin
                      if mj=0
                        then j:=PruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k))
                        else j:=ArPruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k));
                    end
                  else j:=0;
                if j>0
                  then
                    begin
                      if mj=0
                        then
                          begin
                            fSeek(fPruef,j);
                            fRead(fPruef,PruefSatz);
                          end
                        else
                          begin
                            fSeek(fArPruef,j);
                            fRead(fArPruef,PruefSatz);
                          end;
                      GetAnalyseart(ProbenSatz.PruefAuftrag[k].Art,AnSatz);
                      PreisFix:=0;
                      for j:=1 to MaxPruefItems do
                        if (AnSatz.Teil[j].FixListeNr>0) and
                           (PruefSatz.Messwert[j].FixListItem>0)
                          then
                                begin
                                  calls.OpenParaFix(AnSatz.Teil[j].FixListeNr,fs);
                                  calls.LoadParaFix(PruefSatz.Messwert[j].FixListItem,ParaFix,fs);
                                  fs.Free;
                                  if ParaFix.Preis>0
                                    then PreisFix:=PreisFix+ParaFix.Preis;
                                end;
                      pp:=1;  // 20.03.2024 Preiskategorie auswerten
                      if KuSatz.PreisKategorie in [1..4] then pp:=KuSatz.PreisKategorie;
                      if AnSatz.VkPreis[pp]=0 then pp:=1;
                      PreisFix:=PreisFix+Val64(Rdms(AnSatz.VkPreis[pp]));
                      PreisArr[k].Preis:= PreisFix;
                      PreisArr[k].PaketNr:=0;
                      {if PreisFix<>0
                        then} PreisArr[k].Belegt:=true; // nur Preisbelegte Datensätze nehmen?
                      if TestFlag  // 01.02.2022 offene PAs suchen
                        then
                          begin
                            st:='PI'+calls.GetPiKey(ProbenSatz.PIDat,ProbenSatz.PILfd)+';'+
                                Stri(ProbenSatz.PruefAuftrag[k].Art)+';'+
                                'PA'+Stri(ProbenSatz.PruefAuftrag[k].PaNr)+';'+
                                'PB'+calls.GetPiKey(ProbenSatz.PruefAuftrag[k].PBDat,ProbenSatz.PruefAuftrag[k].PBDat)+';'+
                                'FA'+Stri(FaktuSatz.PaNr)+';'+
                                'PADat'+DatumStri(FaktuSatz.PaDat)+';'+
                                'Rg'+Stri(FaktuSatz.RechNr)+';'+
                                'RgDat'+DatumStri(FaktuSatz.FaktuDat)+';'+
                                'RgArt'+Stri(FaktuSatz.RechArt)+';'+
                                'Preis'+Rdm64k(PreisFix)+';'+
                                'belegt '+Stri(Ord(PreisArr[k].Belegt));
                            trace(st);
                          end;
                    end;
              end;
        // 25.10.2017 bisher alles aufgebaut und Preise ausgerechnet, jetzt Pakete suchen
        PaketeSuchen; // bei erkennbaren Paketen überschreibt der Paketpreis den Analysenpreis im Array

        // 25.10.2017 jetzt denselben Postenteil durchgehen und die Auswertung schreiben
        for k:=1 to MaxPruefAuftrag do
          if PreisArr[k].Belegt=true
            then  // dieser Posten muss eingerechnet werden
              begin
                FaktuSatz:=FaktuArr[k];  // wurde oben gemerkt, Optimierung
                //j:=FaktuVz.ReadInt(ProbenSatz.PruefAuftrag[k].PaNr);
                //if j>0
                if FaktuSatz.PaNr>0
                  then
                    begin
                      //fSeek(fFaktu,j);
                      //fRead(fFaktu,FaktuSatz);  wurde eben schon aus dem Speicher belegt
                      PreisFix:=PreisArr[k].Preis;
                      if mj=0
                        then
                          begin
                            j:=PruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k));
                            fSeek(fPruef,j);
                            fRead(fPruef,PruefSatz);
                          end
                        else
                          begin
                            j:=ArPruefVz.ReadStr(GetPruefKey(ProbenSatz.PiDat,ProbenSatz.PiLfd,k));
                            fSeek(fArPruef,j);
                            fRead(fArPruef,PruefSatz);
                          end;
                      GetAnalyseart(ProbenSatz.PruefAuftrag[k].Art,AnSatz);

                      if (PreisFix>0) or (PaketArr[k].PaketNr>0) // PreisArr[k].Belegt   //ist oben schon geprüft worden
                        then
                          begin
                            j:=StrukturVz.ReadStr(ProbenSatz.StrukturKey);
                            ReadDatenSatz(fStruktur,j,StrukturSatz);
                            GetKunde(FaktuSatz.KuNr,KuSatz);
                            if KuSatz.Mwstkz>0
                              then
                                begin
                                  Konto:=StrukturSatz.KontoInland;
                                  if Length(Strip(KuSatz.LandKz))>0
                                    then
                                      if Ups(Copy(Strip(KuSatz.LandKz),1,3))<>'DEU'
                                        then Konto:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
                                end
                              else
                                if Length(Strip(KuSatz.UmstId))>0
                                  then Konto:=StrukturSatz.KontoEgAusland
                                  else Konto:=StrukturSatz.KontoSoAusland;
                            Clear(KostArr,Sizeof(KostArr));
                            Anzks:=0;
                            AnteilSum:=0;
                            for i:=1 to 5 do
                            if (AnSatz.Kostenstellen5[i].Kostenstelle>0) and (AnSatz.Kostenstellen5[i].Anteil>0)
                            then
                              begin
                                AnzKs:=AnzKs+1;
                                KostArr[AnzKs].Kostenstelle:=AnSatz.Kostenstellen5[i].Kostenstelle;
                                KostArr[AnzKs].Anteil:=AnSatz.Kostenstellen5[i].Anteil;
                                AnteilSum:=AnteilSum+KostArr[AnzKs].Anteil;
                              end;
                            if Anzks=0 then Anzks:=1; // Kst=Null übergeben
                            if AnteilSum=0
                            then begin
                              AnteilSum:=1;
                              KostArr[AnzKs].Anteil:=1;
                            end; // Faktor 1 vorgeben

                            mRabatt:=0;
                            MitRabatt:=true;
                            if PaketArr[k].PaketNr>0
                              then
                                begin
                                  if PaketSatz.MaxRabatt=255 then MitRabatt:=false; // kein Rabatt
                                  MaxRab:=PaketSatz.MaxRabatt;
                                end
                              else
                                begin
                                  if AnSatz.MaxRabatt=255 then MitRabatt:=false; // kein Rabatt
                                  MaxRab:=AnSatz.MaxRabatt;
                                end;
                            if MitRabatt
                              then
                                begin
                                  rb:=KuSatz.RabattProzent_Neu;
                                  if MaxRab>0
                                  then if rb>MaxRab then rb:=MaxRab;

                                  if rb>0
                                  then mRabatt:=(PreisFix*rb/100)/100;
                                end;
                            mRabatt:=Round(mRabatt);
                            KostSum:=Val64(Rdms(Round(PreisFix/100-mRabatt)));

                            for i:=1 to Anzks do
                            begin
                              KostArr[i].Betrag:=Val64(Rdms(Round(KostSum/100*KostArr[i].Anteil/AnteilSum)));
                              AnteilSum:=AnteilSum-KostArr[i].Anteil;
                              KostSum:=KostSum-KostArr[i].Betrag;
                            end;

                            mPI_Str := GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd);
                            TryStrToInt64(mPI_Str,mInt64);
                            mWorkInProgress:= TWorkInProgress(WorkInProgressList.ExistPI_Ulfd(mInt64,
                                                                                              k // ulfd
                                                                                              ));
                            if(not Assigned(mWorkInProgress))
                            then begin
                              mWorkInProgress:= TWorkInProgress.Create;
                              WorkInProgressList.Add(mWorkInProgress);
                            end;

//                            if (WorkInProgressData.LadeWIP_PI_Ulfd(GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd),k))
//                            then mID := WorkInProgressData.qrWIP.FieldByName('ID').AsInteger
//                            else mID := 0;

                            // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
                            case PruefSatz.Status of
                              1 : mPB_Status := TPruefStatus.psFertig; //st:=st+'erfasst';  // 1=fertig + offen
                              2 : mPB_Status := TPruefStatus.psZu; // st:=st+'fertig';  // 2=fertig + zu
                              else mPB_Status := TPruefStatus.psOffen;
                            end;

                            case PaStatus(FaktuSatz.PaNr) of
                              pasNochOffenNichtFertig : mPA_Status := TPA_Status.pasNochOffenNichtFertig; // st:=st+'--';
                              pasFertigOffen : mPA_Status:= TPA_Status.pasFertigOffen; // st:=st+'erfasst';
                              pasFertigZu : mPA_Status:= TPA_Status.pasFertigZu; // st:=st+'fertig';
                              pasAbgerechnet : mPA_Status := TPA_Status.pasAbgerechnet; // st:=st+'abgerechnet';
                              pasOffen : mPA_Status:= TPA_Status.pasOffen; // st:=st+'offen';
                            end;//case

                            if PaketArr[k].PaketNr>0
                            then mPaket := IntToStr(PaketArr[k].PaketNr)
                            else mPaket := '';

                            try
                              WorkInProgressData.IU_WorkInProgress( 0
                                                                   ,mPI_Str
                                                                   ,GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd)
                                                                   ,FaktuSatz.PaNr
                                                                   ,TConvertDatum.StaticIntDateToDateTime(FaktuSatz.PaDat)
                                                                   ,FaktuSatz.KuNr
                                                                   ,Strip(KuSatz.KKuerzel)
                                                                   ,AnSatz.Nummer
                                                                   ,Strip(AnSatz.Oberbegriff)
                                                                   ,PreisFix / 100  // VK_Preis
                                                                   ,mRabatt
                                                                   ,PreisFix / 100 - mRabatt // Endpreis
                                                                   ,IntToStr(Konto)
                                                                   ,mPB_Status
                                                                   ,mPA_Status
                                                                   ,KostArr[1].Kostenstelle
                                                                   ,KostArr[2].Kostenstelle
                                                                   ,KostArr[3].Kostenstelle
                                                                   ,KostArr[4].Kostenstelle
                                                                   ,KostArr[5].Kostenstelle
                                                                   ,KostArr[1].Betrag / 100
                                                                   ,KostArr[2].Betrag / 100
                                                                   ,KostArr[3].Betrag / 100
                                                                   ,KostArr[4].Betrag / 100
                                                                   ,KostArr[5].Betrag / 100
                                                                   ,TConvertDatum.StaticIntDateToDateTime(FaktuSatz.FaktuDat) //aFaktuDatum
                                                                   ,mPaket
                                                                   ,k // aUlfd
                                                                   );
                            except
                              on E: Exception
                              do raise Exception.CreateFmt('PI: %s Ulfd: %d'+#13+#10+E.Message, [mPI_Str,k]);
                            end;

                            try
//                              if not WorkInProgressData.qrWIP.Locate( 'PI;Ulfd;PB;AnalyseNr',
//                                                                     VarArrayOf([ GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)
//                                                                                 ,k // ulfd
//                                                                                 ,GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd)
//                                                                                 ,AnSatz.Nummer
//                                                                                ]),[])
//                              then begin
//                                WorkInProgressData.qrWIP.Insert();
//                                WorkInProgressData.qrWIP['AngelegtAm'] := mHeute;
//                              end
//                              else begin
//                                WorkInProgressData.qrWIP.Edit;
//                                WorkInProgressData.qrWIP['GeaendertAm'] := mHeute
//                              end;
//
//                              WorkInProgressData.qrWIP['PI'] := GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd);
//                              WorkInProgressData.qrWIP['Ulfd'] := k;
//                              WorkInProgressData.qrWIP['PB'] := GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd);
//                              WorkInProgressData.qrWIP['PA'] := FaktuSatz.PaNr;
//                              WorkInProgressData.qrWIP['PA_DATUM'] := TConvertDatum.StaticIntDateToDateTime(FaktuSatz.PaDat);
//                              WorkInProgressData.qrWIP['FaktuDATUM'] := TConvertDatum.StaticIntDateToDateTime(FaktuSatz.FaktuDat);
//                              WorkInProgressData.qrWIP['KundeNr'] := FaktuSatz.KuNr;
//                              WorkInProgressData.qrWIP['KundeName'] := Strip(KuSatz.KKuerzel);
//                              WorkInProgressData.qrWIP['AnalyseNr'] := AnSatz.Nummer;
//                              WorkInProgressData.qrWIP['AnalyseName'] := Strip(AnSatz.Oberbegriff);
//                              WorkInProgressData.qrWIP['VK_Preis'] := StrToFloat(Rdm64k(PreisFix));
//                              WorkInProgressData.qrWIP['Rabatt'] := mRabatt;
//                              WorkInProgressData.qrWIP['EndPreis'] := StrToFloat(Rdm64k(PreisFix)) - mRabatt;
//                              WorkInProgressData.qrWIP['Konto'] := Konto;
//
//                              // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
//                              case PruefSatz.Status of
//                                1 : WorkInProgressData.qrWIP['PB_Status'] := Integer(TPruefStatus.psFertig); //st:=st+'erfasst';  // 1=fertig + offen
//                                2 : WorkInProgressData.qrWIP['PB_Status'] := Integer(TPruefStatus.psZu); // st:=st+'fertig';  // 2=fertig + zu
//                              end;
//
//                              case PaStatus(FaktuSatz.PaNr) of
//                                pasNochOffenNichtFertig : WorkInProgressData.qrWIP['PA_STATUS'] := Integer(TPA_Status.pasNochOffenNichtFertig); // st:=st+'--';
//                                pasFertigOffen : WorkInProgressData.qrWIP['PA_STATUS'] := Integer(TPA_Status.pasFertigOffen); // st:=st+'erfasst';
//                                pasFertigZu : WorkInProgressData.qrWIP['PA_STATUS'] := Integer(TPA_Status.pasFertigZu); // st:=st+'fertig';
//                                pasAbgerechnet : WorkInProgressData.qrWIP['PA_STATUS'] := Integer(TPA_Status.pasAbgerechnet); // st:=st+'abgerechnet';
//                                pasOffen : WorkInProgressData.qrWIP['PA_STATUS'] := Integer(TPA_Status.pasOffen); // st:=st+'offen';
//                              end;//case
//
//                              WorkInProgressData.qrWIP['KoSt1'] := Stri(KostArr[1].Kostenstelle);
//                              WorkInProgressData.qrWIP['KoSt1Betrag'] := StrToFloat(Rdm64k(KostArr[1].Betrag));// KostArr[1].Betrag / 100;
//                              WorkInProgressData.qrWIP['KoSt2'] := Stri(KostArr[2].Kostenstelle);
//                              WorkInProgressData.qrWIP['KoSt2Betrag'] := StrToFloat(Rdm64k(KostArr[2].Betrag));
//                              WorkInProgressData.qrWIP['KoSt3'] := Stri(KostArr[3].Kostenstelle);
//                              WorkInProgressData.qrWIP['KoSt3Betrag'] := StrToFloat(Rdm64k(KostArr[3].Betrag));
//                              WorkInProgressData.qrWIP['KoSt4'] := Stri(KostArr[4].Kostenstelle);
//                              WorkInProgressData.qrWIP['KoSt4Betrag'] := StrToFloat(Rdm64k(KostArr[4].Betrag));
//                              WorkInProgressData.qrWIP['KoSt5'] := Stri(KostArr[5].Kostenstelle);
//                              WorkInProgressData.qrWIP['KoSt5Betrag'] := StrToFloat(Rdm64k(KostArr[5].Betrag));
//
//                              if PaketArr[k].PaketNr>0
//                              then WorkInProgressData.qrWIP['Paket'] := IntToStr(PaketArr[k].PaketNr);

//                              WorkInProgressData.qrWIP.Post;

                              // PI setzen
                              mWorkInProgress.PI := mInt64;
                              // PB setzen
                              TryStrToInt64(GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd),mInt64);
                              mWorkInProgress.PB := mInt64;
                              mWorkInProgress.Ulfd := k;
                              mWorkInProgress.PA := FaktuSatz.PaNr;
                              mWorkInProgress.PA_Datum := TConvertDatum.StaticIntDateToDateTime(FaktuSatz.PaDat);
                              mWorkInProgress.FaktuDatum := TConvertDatum.StaticIntDateToDateTime(FaktuSatz.FaktuDat);
                              mWorkInProgress.KundeNr := FaktuSatz.KuNr;
                              mWorkInProgress.KundeName := Strip(KuSatz.KKuerzel);
                              mWorkInProgress.Analyse := IntToStr(AnSatz.Nummer);
                              mWorkInProgress.AnalyseName := Strip(AnSatz.Oberbegriff);
                              TryStrToBcd(Rdm64k(PreisFix), mBCD);
                              mWorkInProgress.VK_Preis := NormalizeBcdWIP(mBCD);
                              DoubleToBcd(mRabatt, mBCD);
                              mWorkInProgress.Rabatt := NormalizeBcdWIP(mBCD);
                              // Enpreis berechnen
                              BcdSubtract(mWorkInProgress.VK_Preis,mWorkInProgress.Rabatt,mBCD);
                              // Enpreis setzen
                              mWorkInProgress.Endpreis := NormalizeBcdWIP(mBCD);
                              mWorkInProgress.Konto := Stri(Konto);

                              // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
                              case PruefSatz.Status of
                                1 : mWorkInProgress.PB_Status := TPruefStatus.psFertig; //st:=st+'erfasst';  // 1=fertig + offen
                                2 : mWorkInProgress.PB_Status := TPruefStatus.psZu; // st:=st+'fertig';  // 2=fertig + zu
                              end;

                              case PaStatus(FaktuSatz.PaNr) of
                                pasNochOffenNichtFertig : mWorkInProgress.PA_Status := TPA_Status.pasNochOffenNichtFertig; // st:=st+'--';
                                pasFertigOffen : mWorkInProgress.PA_Status := TPA_Status.pasFertigOffen; // st:=st+'erfasst';
                                pasFertigZu : mWorkInProgress.PA_Status := TPA_Status.pasFertigZu; // st:=st+'fertig';
                                pasAbgerechnet : mWorkInProgress.PA_Status := TPA_Status.pasAbgerechnet; // st:=st+'abgerechnet';
                                pasOffen : mWorkInProgress.PA_Status := TPA_Status.pasOffen; // st:=st+'offen';
                              end;//case

                              // Kostenstellen
                              for i:=1 to 5 // 03.03.2016 auf 5 erweitert
                              do begin
                                mKostenstelle := TKostenstelle.Create;
                                mWorkInProgress.KostenstellenList.Add(mKostenstelle);
                                mKostenstelle.Name := Stri(KostArr[i].Kostenstelle);
                                mKostenstelle.Betrag := IntegerToBcd(KostArr[i].Betrag div 100);
                              end;

                              if PaketArr[k].PaketNr>0
                              then begin
                                mWIP_Paket:= TWIP_Paket.Create();
                                mWorkInProgress.WIP_PaketListe.Add(mWIP_Paket);
                                mWIP_Paket.Nummer:= PaketArr[k].PaketNr;
                              end;//if
                            except
                              on E: Exception
                              do raise ELadisException.Create('TWorkInProgress.ExtractWorkInProgress'+#13+#10+E.Message);
                            end;

//    st:='PI-Nr;PB-Nr;PaNr;Pa Dat;FaktuDat;KuNr;Kunde;Analyse;Analysenart;VK-Preis;Rabatt;Endpreis;'+
//        'Konto;KoSt1;Betrag1;KoSt2;Betrag2;KoSt3;Betrag3;KoSt4;Betrag4;KoSt5;Betrag5;'+ // 03.03.2016 auf 5 KoSt erweitert
//        'Paket;'+   // 25.10.2017 erweitert
//        'PB-Status;PA-Status;'+ // 22.11.2018 erweitert


                            st:=GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd)+';'+
                                GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd)+';'+
                                Stri(FaktuSatz.PaNr)+';'+DatumStri(FaktuSatz.PaDat)+';'+
                                DatumStri(FaktuSatz.FaktuDat)+';'+ // 17.12.2013 zum Test
                                Stri(FaktuSatz.KuNr)+';'+Strip(KuSatz.KKuerzel)+';'+
                                Stri(AnSatz.Nummer)+';'+Strip(AnSatz.Oberbegriff)+';'+
                                Rdm64k(PreisFix)+';'+
                                Rdm64k(Val64(Rdms(mRabatt)))+';'+
                                Rdm64k(Val64(Rdms(Round(PreisFix/100-mRabatt))))+';'+
                                Stri(Konto)+';';  // 02.12.2013 Konto und Kostenstellen hinzu

                            for i:=1 to 5 // 03.03.2016 auf 5 erweitert
                            do st:=st+Stri(KostArr[i].Kostenstelle)+';'+Rdm64k(KostArr[i].Betrag)+';';

                            if PaketArr[k].PaketNr>0
                            then st:=st+'P'+Stri(PaketArr[k].PaketNr);

                            // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
                            st:=st+';';  // ein weiteres Feld in dieser Excel-Liste
                            case PruefSatz.Status of
                             1 : st:=st+'erfasst';  // 1=fertig + offen
                             2 : st:=st+'fertig';  // 2=fertig + zu
                            end;

                            st:=st+';';  // 22.11.2018 ein weiteres Feld in dieser Excel-Liste


//                          TPA_Status = ( pasNochOffenNichtFertig,
//                                         pasFertigOffen,
//                                         pasFertigZu,
//                                         pasAbgerechnet,
//                                         pasOffen
//                                       );
//                            case PaStatus(FaktuSatz.PaNr) of
//                              pasNochOffenNichtFertig : st:=st+'--';
//                              pasFertigOffen : st:=st+'erfasst';
//                              pasFertigZu : st:=st+'fertig';
//                              pasAbgerechnet : st:=st+'abgerechnet';
//                              pasOffen : st:=st+'offen';
//                            end;//case

                            st:=st+';';  // 22.11.2018 ein weiteres Feld in dieser Excel-Liste
                            st:=st+#13#10;
                            sa:=ansistring(st);
                            PreisFix:=Val64(Rdms(Round(PreisFix/100-mRabatt)));
                            GSum:=GSum+PreisFix;
                          end;
                    end;
              end;//if
      Application.ProcessMessages;
    end;
    procedure PaketStlAufbauen;
    var i,j,pn,sn : integer;
        found : boolean;
        PaketSatz : PaketType;
    begin
      PaketVz.FirstInt(pn,sn,found);
      while found do
            begin
              LoadPaket(sn,PaketSatz);
              j:=0;
              for i:=1 to 15 do if PaketSatz.AnalyseArr15[i].e[1]>0 then j:=j+1;
              PaketStl.Add(Rights('0'+Stri(j),2)+Rights('00000000'+Stri(pn),8));
              PaketVz.NextInt(pn,sn,found);
            end;
      PaketStl.Sort;  // das Laden und Aufbauen des Strings einmal vorgezogen
    end;
var
  mInifile: TIniFile;
begin
  if aClearList
  then WorkInProgressList.Clear;

//    Dat:=DatumVali(FormDatum(InputBox('Abgrenzung offener Prüfberichte','Zu welchem Datum die Abgrenzung berechnen?',Datum)));
//    if Dat=0 then exit;
  mHeute := now;
  Dat := DatumVali(FormatDateTime('dd.mm.yyyy',mHeute));

  TestFlag:=false;
  for i:=1 to ParamCount do if Ups(ParamStr(i))='/PTEST' then TestFlag:=true;
  st:='PI-Nr;PB-Nr;PaNr;Pa Dat;FaktuDat;KuNr;Kunde;Analyse;Analysenart;VK-Preis;Rabatt;Endpreis;'+
      'Konto;KoSt1;Betrag1;KoSt2;Betrag2;KoSt3;Betrag3;KoSt4;Betrag4;KoSt5;Betrag5;'+ // 03.03.2016 auf 5 KoSt erweitert
      'Paket;'+   // 25.10.2017 erweitert
      'PB-Status;PA-Status;'; // 22.11.2018 erweitert

  st := st + #13#10;
  sa:=ansistring(st);
  //Application.CreateForm(TInfotextAnzeige,Info);
//  Info.SetMax(100,'Die Excel-Liste wird aufbereitet...');
  PaketStl:=TStringlist.Create;
  try
    PaketStlAufbauen;  // das Laden und Aufbauen des Strings einmal vorgezogen

    WorkInProgressData.EmptyWIP;
//    WorkInProgressData.LadeAngelegtAmWIP(mHeute);
//    mProbe:= TProbe.Create;
//    try
//      WorkInProgressData.LadeArchivNichtFakturiert();
//      WorkInProgressData.qrArchivedWIP.First;
//      while not WorkInProgressData.qrArchivedWIP.Eof
//      do begin
//        try
//          if not mProbe.LoadProbe(WorkInProgressData.qrArchivedWIP.FieldByName('PI').AsString)
//          then begin
//            { TODO : Probe konnte nicht in Ladis geladen werden }
//            continue;
//          end;
//        finally
//          ProbenSatz := mProbe.LadisProbe;
//          // Archivierte WIP-Datensätze kontrollieren.
//          Durchsuche(mProbe.MonatJahr,
//                     ProbenSatz,
//                     wpaCheckArchive
//                    );
//          WorkInProgressData.qrArchivedWIP.Next;
//        end;
//      end;//while
//    finally
//      mProbe.Free;
//    end;

    mAktuellesJahr := YearOf(mHeute);
    mAktuellerMonat := MonthOfTheYear(mHeute);
    mBisJahr:=mAktuellesJahr;
    mBisMonat:=12;

    if WorkInProgressData.isEmptyArchivWIP
    then begin
      // Wenn noch nichts archiviert wurde, sollen die letzten 2 Vorjahre und dieses Jahr bis zum aktuellen Datum untersucht werden.
      mVonJahr:=mBisJahr-2;
      mVonMonat:=1;
    end
    else begin
      // Wenn schon Archivierungsdaten vorhanden sind, wird der Untersuchungs-Zeitraum gemäß der Einstellung in der INI-Datei gesetzt.
      mInifile:= TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
      try
        //Zugelassene Werte sind 1 bis 12.
        mMonatOffset := Math.Min(mInifile.ReadInteger('WIP','Monate',2),12);
        mVonMonat := mAktuellerMonat - mMonatOffset;

        if(mVonMonat < 1)
        then begin
          // Der Startzeitpunkt liegt im Vorjahr
          mVonJahr := mAktuellesJahr - 1;
          mVonMonat := 12 - Abs(mVonMonat);
        end
        else mVonJahr := mAktuellesJahr;
      finally
        mInifile.Free;
      end;
    end;//if
    GSum:=0;
//    for mj:=GetMJ(mVonMonat,mVonJahr) to GetMJ(mBisMonat,mBisJahr)
    for mJahr:=mVonJahr to mAktuellesJahr
    do begin
      if(mJahr = mAktuellesJahr)
      // Das aktuelle Jahr bis einschließlich des aktuellen Monats untersuchen
      then begin
         mVonMonat := 1;
         mBisMonat:= mAktuellerMonat;
      end
      // Vorjahre bis einschließlich Dezember untersuchen
      else mBisMonat:= 12;

      for mMonat := mVonMonat to mBisMonat
      do begin
        mj:=GetMJ(mMonat,mJahr);
        OpenArchiv(mj);
        ArProbPiVz.FirstStr(ky,sn,found);
        while found
        do begin
          LoadArProbe(sn,ProbenSatz);
          Durchsuche(mj,
                     ProbenSatz,
                     wpaCheckFromLadis
                     );
          ArProbPiVz.NextStr(ky,sn,found);
        end;   //while
      end; // for
    end; // for

    // Die Laufenden immer untersuchen
    ProbPiVz.FirstStr(ky,sn,found);
    while found
    do begin
      LoadProbe(sn,ProbenSatz);
      Durchsuche(0,
                 ProbenSatz,
                 wpaCheckFromLadis
                 );
      ProbPiVz.NextStr(ky,sn,found);
    end; //while
  finally
    PaketStl.Free;
  end;
end;

function TWIP_Manager.GetGSumBCD: TBCD;
begin
  TryStrToBcd(Rdm64k(PreisFix), fGSumBCD);
  result := fGSumBCD;
end;

function TWIP_Manager.GetPreisFixBCD: TBCD;
begin
  TryStrToBcd(Rdm64k(PreisFix), fPreisFixBCD);
  result := fPreisFixBCD;
end;

function TWIP_Manager.NormalizeBcdWIP(const aWert: TBCD): TBCD;
var
  mNormalized: TBCD;
begin
  if not NormalizeBcd(aWert,mNormalized,10,2)
  then raise ELadisException.Create('TWIP_Manager.NormalizeBcdWIP');
  result := mNormalized;
end;

procedure TWIP_Manager.SetGSum(Value: TBCD);
begin
  fGSum := Value;
end;

{{
Abgrenzung offener Prüfberichte
}
class procedure TWIP_Manager.StaticDoWorkInProgress(aClearList: Boolean = true);
var
  mWIP_Manager: TWIP_Manager;
begin
  mWIP_Manager:= TWIP_Manager.Create();
  try
    mWIP_Manager.ExtractWorkInProgress(aClearList);
    mWIP_Manager.WorkInProgessToDB();
  finally
    mWIP_Manager.Free;
  end;
end;

procedure TWIP_Manager.WorkInProgessToDB;
var
  I, mArchivID: Integer;
  mWorkInProgressPtr: TWorkInProgress;
  mPaket: string;
begin
  WorkInProgressData.LadeArchivNichtFakturiert;
  for I := 0 to WorkInProgressList.Count - 1
  do begin
    mWorkInProgressPtr := TWorkInProgress(WorkInProgressList[i]);

    if (mWorkInProgressPtr.WIP_PaketListe.Count > 0)
    then mPaket := 'P' + IntToStr(mWorkInProgressPtr.WIP_PaketListe.First.Nummer)
    else mPaket := '';

//    mWorkInProgressPtr.ID := WorkInProgressData.IU_WorkInProgress(  0 // aID
//                                                                   ,IntToStr(mWorkInProgressPtr.PI)
//                                                                   ,IntToStr(mWorkInProgressPtr.PB)
//                                                                   ,mWorkInProgressPtr.PA
//                                                                   ,mWorkInProgressPtr.PA_Datum
//                                                                   ,mWorkInProgressPtr.KundeNr
//                                                                   ,mWorkInProgressPtr.KundeName
//                                                                   ,mWorkInProgressPtr.AnalyseAsInt
//                                                                   ,mWorkInProgressPtr.AnalyseName
//                                                                   ,mWorkInProgressPtr.VK_Preis
//                                                                   ,mWorkInProgressPtr.Rabatt
//                                                                   ,mWorkInProgressPtr.Endpreis
//                                                                   ,mWorkInProgressPtr.Konto
//                                                                   ,mWorkInProgressPtr.PB_Status
//                                                                   ,mWorkInProgressPtr.PA_Status
//                                                                   ,mWorkInProgressPtr.KostenstellenList[0].NameAsInt
//                                                                   ,mWorkInProgressPtr.KostenstellenList[1].NameAsInt
//                                                                   ,mWorkInProgressPtr.KostenstellenList[2].NameAsInt
//                                                                   ,mWorkInProgressPtr.KostenstellenList[3].NameAsInt
//                                                                   ,mWorkInProgressPtr.KostenstellenList[4].NameAsInt
//                                                                   ,mWorkInProgressPtr.KostenstellenList[0].Betrag
//                                                                   ,mWorkInProgressPtr.KostenstellenList[1].Betrag
//                                                                   ,mWorkInProgressPtr.KostenstellenList[2].Betrag
//                                                                   ,mWorkInProgressPtr.KostenstellenList[3].Betrag
//                                                                   ,mWorkInProgressPtr.KostenstellenList[4].Betrag
//                                                                   ,mWorkInProgressPtr.FaktuDatum
//                                                                   ,mPaket
//                                                                   ,mWorkInProgressPtr.ULfd);

    if WorkInProgressData.qrArchivedWIP.Locate('PI;Ulfd;PB;AnalyseNr',
                                              VarArrayOf([ IntToStr(mWorkInProgressPtr.PI)
                                                          ,mWorkInProgressPtr.ULfd
                                                          ,IntToStr(mWorkInProgressPtr.PB)
                                                          ,mWorkInProgressPtr.AnalyseAsInt
                                                         ]),[]
                                              )
    then mArchivID := WorkInProgressData.qrArchivedWIP.FieldByName('').AsInteger
    else mArchivID := 0;

    WorkInProgressData.IU_ArchivedWIP( mArchivID
                                      ,IntToStr(mWorkInProgressPtr.PI)
                                      ,IntToStr(mWorkInProgressPtr.PB)
                                      ,mWorkInProgressPtr.PA
                                      ,mWorkInProgressPtr.PA_Datum
                                      ,mWorkInProgressPtr.KundeNr
                                      ,mWorkInProgressPtr.KundeName
                                      ,mWorkInProgressPtr.AnalyseAsInt
                                      ,mWorkInProgressPtr.AnalyseName
                                      ,mWorkInProgressPtr.VK_Preis
                                      ,mWorkInProgressPtr.Rabatt
                                      ,mWorkInProgressPtr.Endpreis
                                      ,mWorkInProgressPtr.Konto
                                      ,mWorkInProgressPtr.PB_Status
                                      ,mWorkInProgressPtr.PA_Status
                                      ,mWorkInProgressPtr.KostenstellenList[0].NameAsInt
                                      ,mWorkInProgressPtr.KostenstellenList[1].NameAsInt
                                      ,mWorkInProgressPtr.KostenstellenList[2].NameAsInt
                                      ,mWorkInProgressPtr.KostenstellenList[3].NameAsInt
                                      ,mWorkInProgressPtr.KostenstellenList[4].NameAsInt
                                      ,mWorkInProgressPtr.KostenstellenList[0].Betrag
                                      ,mWorkInProgressPtr.KostenstellenList[1].Betrag
                                      ,mWorkInProgressPtr.KostenstellenList[2].Betrag
                                      ,mWorkInProgressPtr.KostenstellenList[3].Betrag
                                      ,mWorkInProgressPtr.KostenstellenList[4].Betrag
                                      ,mWorkInProgressPtr.FaktuDatum
                                      ,mPaket
                                      ,mWorkInProgressPtr.ULfd);
    Application.ProcessMessages;
  end;//for
end;



end.
