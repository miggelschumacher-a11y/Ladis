unit uWorkInProgress;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uProbenAnalysePA,
  uKostenstelle, uPruefsatz,Data.FmtBCD, uBasisList, dWorkInProgress,
  uProtokoll, Typen;

type
  TWIP_Manager = class(TObject)
  private
    type
      TPaketArrayElement = class(TObject)
      public
        lfdNr: Integer;
        pbnr: string;
      end;

      TPaketMoeglichkeit = class
      public
        PaketNr: integer;
        Moeglichkeiten: integer;
      end;

      TPaketMoeglichkeitListe = class(TBasisList<TPaketMoeglichkeit>)
      private
        type
          TSortPaketNr = class(TComparer<TPaketMoeglichkeit>)
            function Compare(const aPaketMoeglichkeit1, aPaketMoeglichkeit2: TPaketMoeglichkeit): Integer; override;
         end;
          TSortPaketNrDescMoeglichkeit = class(TComparer<TPaketMoeglichkeit>)
            function Compare(const aPaketMoeglichkeit1, aPaketMoeglichkeit2: TPaketMoeglichkeit): Integer; override;
         end;
      public
        procedure SortPaketNrMoeglichkeiten;
        function FindPaketNr(aPaketNr: integer): TPaketMoeglichkeit;
      end;
  private
    fPreisFix: Int64;
    fPreisFixBCD: TBCD;
    fWorkInProgressData: TWorkInProgressData;
    fProtokoll: TProtokoll;
    fPaketArrayElementPtr: TWIP_Manager.TPaketArrayElement;
    fPaketArrayElementDict: TDictionary<integer,TPaketArrayElement>;
    fPaketMoeglichkeitListe: TPaketMoeglichkeitListe;
    function GetPreisFixBCD: TBCD;
    function GetPaketElement(aPaketNr: Integer): TWIP_Manager.TPaketArrayElement;
    procedure SetPaketMoeglichkeit(aPaketNr, aAnzMoeglichkeiten: integer);
    property PreisFix: Int64 read fPreisFix write fPreisFix;
    property Protokoll: TProtokoll read fProtokoll write fProtokoll;
  public
    constructor Create;
    destructor Destroy; override;
    {{
    Abgrenzung offener Prüfberichte
    }
    procedure DoWorkInProgress;
    {{
    Abgrenzung offener Prüfberichte
    }
    class procedure StaticDoWorkInProgress; static;
    function NormalizeBcdWIP(const aWert: TBCD): TBCD;
    property PreisFixBCD: TBCD read GetPreisFixBCD;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
  end;


implementation

uses
  Sonstig, Calls, NetzIO, uConvertDatum, uException, uProbe, Variants, Inifiles, DateUtils,
  Math, uLafaktu, uDatei, uEmail;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWIP_Manager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWIP_Manager.Create;
begin
  inherited Create;
  fWorkInProgressData := TWorkInProgressData.Create(nil);
  fProtokoll := TProtokoll.Create( ExtractFilePath(ParamStr(0)) +'WIP-Protokolle' //Ordner
                                   ,'WIP' // Dateiname,
                                   ,'.prot' // Prot-Datei-Extension
                                   ,30 // TageZurueck
                                   ,10000 // MaxProtZeilen
                                   ,uqfTag
                                   ,' --- WIP-Start' // HeaderSuffix,
                                   ,' --- WIP-Ende' // FooterSuffix
                                   ,TEmail.TEmailTyp.WIP
                                   ,'Fehler bei Prüfen von "WIP"');
  fPaketArrayElementDict := TDictionary<integer,TPaketArrayElement>.Create;
  fPaketMoeglichkeitListe:= TPaketMoeglichkeitListe.Create;
end;

destructor TWIP_Manager.Destroy;
begin
  fPaketMoeglichkeitListe.Free;
  fPaketArrayElementDict.Free;
  FreeAndNil(fProtokoll);
  FreeAndNil(fWorkInProgressData);
  inherited Destroy;
end;

{{
Abgrenzung offener Prüfberichte
}
procedure TWIP_Manager.DoWorkInProgress;
var i,sn,
    mJahr,mMonat,
    mVonJahr,mBisJahr,mStartJahr,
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
    mFaktuSatz : FaktuType;
    AnSatz : AnalyseType;
    ParaFix : ParaFixType;
    mKuSatz : KundenType;
    StrukturSatz : StrukturType;
    st,Excelname : string;
    sa : astring;
    ky : astring;
    fs: TFilestream;
    mPaketStl : TStringlist;
    mKostenstelle: TKostenstelle;
    mInt64: int64;
    mBCD: TBCD;
    mProbe: TProbe;
    mPB_Status: TPruefStatus;
    mPA_Status: TPA_Status;
    mPaket: string;
    mPI_Str: string;
    mFakturDatum: TDateTime;
    mPA_Liste: TStringlist;
    mID: integer;
    mPaketNr: integer;

    procedure Durchsuche(mj:TMonatJahr; var ProbenSatz:ProbenType);
    var i,j,k,mPreisKategorie,Konto,AnzKs : integer;
        b,MitRabatt : boolean;
        mRabatt,rb,MaxRab : real;
        AnteilSum,KostSum : int64;
        st : string;
        mKostArr : array [1..5] of record Kostenstelle,Anteil,Betrag : integer; end;
        mPreisArr : array [1..MaxPruefAuftrag] of record Preis:int64; PaketNr:integer; Belegt:boolean; end;
        mPaketSatz : PaketType;
        mPaketArr : array [1..MaxPruefAuftrag] of record PaketNr,lfdNr:integer;pbnr:char20; end;
        mFaktuArr : array [1..MaxPruefAuftrag] of FaktuType;
        //-------------
        procedure PaketDurchsuchen;
        var i,j,k,l,ze,mAnzMoeglich, mCmpAnzMoeglich: integer;
            b : boolean;
            st : string;
            harr : array [1..15] of integer;
            harn : array [1..15] of integer;
            //Stl : TStringlist;
        begin
          Clear(mPaketArr,Sizeof(mPaketArr));

          if DatumVali(Datum)<DatumGeti(1,4,2010)
          then exit;

          //Stl:=TStringlist.Create;
          try
//            Stl.AddStrings(mPaketStl);  // 30.10.2017 das vorher einmal aufgebaute Feld hier nur noch übernehmen
            mAnzMoeglich:=0;
            for ze:=1 to MaxPruefAuftrag do
            begin
              if mPaketArr[ze].PaketNr=0  // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
              then
                if ProbenSatz.PruefAuftrag[ze].Art>0
                then
                  if mPreisArr[ze].Belegt // nur diese Posten werden berücksichtigt, tel.Fr.Gamradt 25.10.2017
                  then mAnzMoeglich := mAnzMoeglich + 1;
            end;//for

            fPaketMoeglichkeitListe.SortPaketNrMoeglichkeiten;

            for k:=0 to fPaketMoeglichkeitListe.Count-1 do // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket)
            begin
              // brauche nicht 5er Paket bei 3 vorhandenen Analysen prüfen. Nach 5er-Paket einbuchen nur noch auf Rest prüfen.
              //mPaketNr := ValNr(Copy(Stl[k],3,Length(Stl[k])));
              //mCmpAnzMoeglich := ValNr(Copy(Stl[k],1,2));
              mCmpAnzMoeglich := fPaketMoeglichkeitListe[k].Moeglichkeiten;

              if (mCmpAnzMoeglich <= mAnzMoeglich)
              then begin   // prüfe ein Paket, ob es vorhanden ist
                GetPaket(fPaketMoeglichkeitListe[k].PaketNr ,mPaketSatz);
                Clear(harr,Sizeof(harr));
                Clear(harn,Sizeof(harn));

                b:=false; // keine Einschränkung vorhanden
                for i:=1 to 40
                do begin
                  if mPaketSatz.NurKunde[i]>0
                  then b:=true;  // einschränkung vorhanden
                end;//if

                if b // Einschränkung vorhanden, jetzt auf KuNr prüfen
                then begin
                  for i:=1 to 40
                  do begin
                    if mPaketSatz.NurKunde[i]=mKuSatz.Nummer
                    then b:=false;  // false= Kunde darf Paket bekommen
                  end;//for
                end;// if

                if mPaketSatz.Aktiv=false   // 08.03.2024 nur aktive Paketpreise zulassen
                then b:=true; // nicht nehmen

                if b=false
                then // 30.10.2017 Einschränkung-prüfen hierher geholt, statt oben, false=ohne Einschränkung
                begin
                 for j:=1 to 15 do
                  begin
                    harr[j]:=-1; // muss nicht vorhanden sein, nicht definiert
                    if mPaketSatz.AnalyseArr15[j].e[1]>0
                      then
                        begin
                          harr[j]:=0;  // nicht vorhanden, ist zu suchen
                          for ze:=1 to MaxPruefAuftrag do
                            if mPaketArr[ze].PaketNr=0  // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
                              then
                                if ProbenSatz.PruefAuftrag[ze].Art>0
                                  then
                                    if mPreisArr[ze].Belegt   // nur diese Posten werden berücksichtigt, tel.Fr.Gamradt 25.10.2017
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
                                                  if (ProbenSatz.PruefAuftrag[ze].Art div 10)=(mPaketSatz.AnalyseArr15[j].e[l] div 10)
                                                    then
                                                      begin
                                                        harr[j]:=mPaketSatz.Nummer;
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
                          mPaketArr[ze].PaketNr:=mPaketSatz.Nummer;

                          if mPreisArr[ze].Preis=0
                          then begin
                            fPaketArrayElementDict.Remove(mPaketArr[ze].PaketNr);
                            mPaketArr[ze].PaketNr:=0 // vorher kein Preis, jetzt auch nicht übernehmen, z.B. Zusammenfassung
                          end
                          else begin
                            j:=j+1;
                            mPaketArr[ze].lfdNr:=j;  // zur Kennung, nur bei 1 wirklich anzeigen
                          end;//if

                          st:=GetPiKey(ProbenSatz.PruefAuftrag[ze].PBDat,ProbenSatz.PruefAuftrag[ze].PBLfd);
                          SetStr(st,mPaketArr[ze].pbnr,Sizeof(mPaketArr[ze].pbnr));

                          if(mPaketArr[ze].PaketNr > 0)
                          then begin
                            GetPaketElement(mPaketArr[ze].PaketNr).pbNr := mPaketArr[ze].pbNr;
                            GetPaketElement(mPaketArr[ze].PaketNr).lfdnr := j;
                          end;
                          mAnzMoeglich:=mAnzMoeglich-1;  // für weiteres Paketsuchen schränkt das weiter ein
                        end;
                    end;
                end;
              end;
            end;
          finally
//            Stl.Free;
          end;
        end;
        //-------------
        procedure PaketeSuchen;
        var j,ze : integer;
            r : real;
        begin
          PaketDurchsuchen;  // baut das PaketArray auf
          for ze:=1 to MaxPruefAuftrag
          do begin  // alle gefundenen Pakete müssen jetzt den Analysenpreis verändern
            if mPaketArr[ze].PaketNr<>0
            then begin
              // Paket verwenden
              if mPaketArr[ze].lfdNr=1
              then begin
                mFaktuSatz := mFaktuArr[ze];
                GetKunde(mFaktuSatz.KuNr,mKuSatz);  //globaler!!  falsch!!! 02.04.2024 hier nochmals korrekt lesen
                GetPaket(mPaketArr[ze].PaketNr,mPaketSatz);
                j:=1;

                if (mKuSatz.PreisKategorie in [1..4]) and (mKuSatz.PreisKategorie>j)  // 08.03.2024  4 statt 3 ab 2021
                then j:=mKuSatz.PreisKategorie;

                r:=mPaketSatz.VkPreis[j];  // Preis 1, 2 oder 3 nehmen  oder 4 (2024)
                if mKuSatz.RabattProzent_Neu>0
                then
                  if mPaketSatz.MaxRabatt<255
                  then ;
              // Paketpreis verwendet
              end //if
              else r:=0;  // den Paketpreis nur beim 1.Auftreten komplett einrechnen, bei allen anderen auf Null setzen

              mPreisArr[ze].Preis:=Val64(Rdms(r));  // Paketpreis überschreibt den bisher ermittelten Analysenpreis
            end;//if
          end;//for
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
      Clear(mPreisArr,Sizeof(mPreisArr));
      Clear(mFaktuArr,Sizeof(mFaktuArr));
        //GetKunde(FaktuSatz.KuNr,KuSatz);
      GetKunde(ProbenSatz.KundenNummer0,mKuSatz);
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
                    fRead(fFaktu,mFaktuSatz);
                    mFaktuArr[k]:=mFaktuSatz;     // Optimierung: parallel zu den Prüfaufträgen den Faktusatz merken
                    GetKunde(mFaktuSatz.KuNr,mKuSatz);
                    if (mFaktuSatz.RechNr=0) or  // noch keine Rechnung geschrieben oder
                       (mFaktuSatz.FaktuDat>Dat) // die Rechnung erst später geschrieben
                      then b:=true;             // dann: mit einrechnen
                    if b
                      then
                        if (mFaktuSatz.KuNr<10000) or (mFaktuSatz.KuNr=29900)
                          then b:=false;
                  end;

              if b
              then begin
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
                    begin
                      if (AnSatz.Teil[j].FixListeNr>0)
                      and (PruefSatz.Messwert[j].FixListItem>0)
                      then begin
                        try
                          calls.OpenParaFix(AnSatz.Teil[j].FixListeNr,fs);
                          calls.LoadParaFix(PruefSatz.Messwert[j].FixListItem,ParaFix,fs);
                        finally
                          fs.Free;
                        end;

                        if ParaFix.Preis>0
                        then PreisFix := PreisFix + ParaFix.Preis;
                      end;
                    end;//for
                    mPreisKategorie:=1;  // 20.03.2024 Preiskategorie auswerten

                    if mKuSatz.PreisKategorie in [1..4]
                    then mPreisKategorie:=mKuSatz.PreisKategorie;

                    if AnSatz.VkPreis[mPreisKategorie]=0
                    then mPreisKategorie:=1;

                    PreisFix:=PreisFix+Val64(Rdms(AnSatz.VkPreis[mPreisKategorie]));
                    mPreisArr[k].Preis:= PreisFix;
                    mPreisArr[k].PaketNr:=0;
                    mPreisArr[k].Belegt:=true; // nur Preisbelegte Datensätze nehmen?

                    if TestFlag  // 01.02.2022 offene PAs suchen
                      then
                        begin
                          st:='PI'+calls.GetPiKey(ProbenSatz.PIDat,ProbenSatz.PILfd)+';'+
                              Stri(ProbenSatz.PruefAuftrag[k].Art)+';'+
                              'PA'+Stri(ProbenSatz.PruefAuftrag[k].PaNr)+';'+
                              'PB'+calls.GetPiKey(ProbenSatz.PruefAuftrag[k].PBDat,ProbenSatz.PruefAuftrag[k].PBDat)+';'+
                              'FA'+Stri(mFaktuSatz.PaNr)+';'+
                              'PADat'+DatumStri(mFaktuSatz.PaDat)+';'+
                              'Rg'+Stri(mFaktuSatz.RechNr)+';'+
                              'RgDat'+DatumStri(mFaktuSatz.FaktuDat)+';'+
                              'RgArt'+Stri(mFaktuSatz.RechArt)+';'+
                              'Preis'+Rdm64k(PreisFix)+';'+
                              'belegt '+Stri(Ord(mPreisArr[k].Belegt));
                          trace(st);
                        end;
                  end;
            end;
      // 25.10.2017 bisher alles aufgebaut und Preise ausgerechnet, jetzt Pakete suchen
      PaketeSuchen; // bei erkennbaren Paketen überschreibt der Paketpreis den Analysenpreis im Array

      // 25.10.2017 jetzt denselben Postenteil durchgehen und die Auswertung schreiben
      for k:=1 to MaxPruefAuftrag do
        if mPreisArr[k].Belegt=true
          then  // dieser Posten muss eingerechnet werden
            begin
              mFaktuSatz:=mFaktuArr[k];  // wurde oben gemerkt, Optimierung
              //j:=FaktuVz.ReadInt(ProbenSatz.PruefAuftrag[k].PaNr);
              //if j>0
              if mFaktuSatz.PaNr>0
                then
                  begin
                    //fSeek(fFaktu,j);
                    //fRead(fFaktu,FaktuSatz);  wurde eben schon aus dem Speicher belegt
                    PreisFix:=mPreisArr[k].Preis;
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

                    if (PreisFix>0) or (mPaketArr[k].PaketNr>0) // PreisArr[k].Belegt   //ist oben schon geprüft worden
                      then
                        begin
                          j:=StrukturVz.ReadStr(ProbenSatz.StrukturKey);
                          ReadDatenSatz(fStruktur,j,StrukturSatz);
                          GetKunde(mFaktuSatz.KuNr,mKuSatz);
                          if mKuSatz.Mwstkz>0
                            then
                              begin
                                Konto:=StrukturSatz.KontoInland;
                                if Length(Strip(mKuSatz.LandKz))>0
                                  then
                                    if Ups(Copy(Strip(mKuSatz.LandKz),1,3))<>'DEU'
                                      then Konto:=4003; // 23.02.2012 Sonderfälle mit MWSt+ohne UStID festgelegt
                              end
                            else
                              if Length(Strip(mKuSatz.UmstId))>0
                                then Konto:=StrukturSatz.KontoEgAusland
                                else Konto:=StrukturSatz.KontoSoAusland;
                          Clear(mKostArr,Sizeof(mKostArr));
                          if mPaketArr[k].PaketNr>0  // 07.07.2025 bei Paketen gilt die Analysen-Kostenstelle nicht mehr,
                          then                    // durch Paket ersetzen
                            begin
                              GetPaket(mPaketArr[k].PaketNr,mPaketSatz);
                              for i:=1 to 5 do  // einfach die bisher gespeicherten Kostenstellen durch Paket-KoSt ersetzen
                                begin
                                  AnSatz.Kostenstellen5[i].Kostenstelle:=mPaketSatz.Kostenstellen[i].Kostenstelle;
                                  AnSatz.Kostenstellen5[i].Anteil:=mPaketSatz.Kostenstellen[i].Anteil;
                                end;
                            end;
                          Anzks:=0;
                          AnteilSum:=0;
                          for i:=1 to 5 do
                          if (AnSatz.Kostenstellen5[i].Kostenstelle>0) and (AnSatz.Kostenstellen5[i].Anteil>0)
                          then
                            begin
                              AnzKs:=AnzKs+1;
                              mKostArr[AnzKs].Kostenstelle:=AnSatz.Kostenstellen5[i].Kostenstelle;
                              mKostArr[AnzKs].Anteil:=AnSatz.Kostenstellen5[i].Anteil;
                              AnteilSum:=AnteilSum+mKostArr[AnzKs].Anteil;
                            end;
                          if Anzks=0 then Anzks:=1; // Kst=Null übergeben
                          if AnteilSum=0
                          then begin
                            AnteilSum:=1;
                            mKostArr[AnzKs].Anteil:=1;
                          end; // Faktor 1 vorgeben

                          mRabatt:=0;
                          MitRabatt:=true;
                          if mPaketArr[k].PaketNr>0
                            then
                              begin
                                if mPaketSatz.MaxRabatt=255 then MitRabatt:=false; // kein Rabatt
                                MaxRab:=mPaketSatz.MaxRabatt;
                              end
                            else
                              begin
                                if AnSatz.MaxRabatt=255 then MitRabatt:=false; // kein Rabatt
                                MaxRab:=AnSatz.MaxRabatt;
                              end;
                          if MitRabatt
                            then
                              begin
                                rb:=mKuSatz.RabattProzent_Neu;
                                if MaxRab>0
                                then if rb>MaxRab then rb:=MaxRab;

                                if rb>0
                                then mRabatt:=(PreisFix*rb/100)/100;
                              end;
                          mRabatt:=Round(mRabatt);
                          KostSum:=Val64(Rdms(Round(PreisFix/100-mRabatt)));

                          for i:=1 to Anzks do
                          begin
                            mKostArr[i].Betrag:=Val64(Rdms(Round(KostSum/100*mKostArr[i].Anteil/AnteilSum)));
                            AnteilSum:=AnteilSum-mKostArr[i].Anteil;
                            KostSum:=KostSum-mKostArr[i].Betrag;
                          end;

                          mPI_Str := GetPiKey(ProbenSatz.PiDat,ProbenSatz.PiLfd);
                          TryStrToInt64(mPI_Str,mInt64);

                          // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
                          case PruefSatz.Status of
                            1 : mPB_Status := TPruefStatus.psFertig; //st:=st+'erfasst';  // 1=fertig + offen
                            2 : mPB_Status := TPruefStatus.psZu; // st:=st+'fertig';  // 2=fertig + zu
                            else mPB_Status := TPruefStatus.psOffen;
                          end;

                          case PaStatus(mFaktuSatz.PaNr) of
                            pasNochOffenNichtFertig : mPA_Status := TPA_Status.pasNochOffenNichtFertig; // st:=st+'--';
                            pasFertigOffen : mPA_Status:= TPA_Status.pasFertigOffen; // st:=st+'erfasst';
                            pasFertigZu : mPA_Status:= TPA_Status.pasFertigZu; // st:=st+'fertig';
                            pasAbgerechnet : mPA_Status := TPA_Status.pasAbgerechnet; // st:=st+'abgerechnet';
                            pasOffen : mPA_Status:= TPA_Status.pasOffen; // st:=st+'offen';
                          end;//case

                          if mPaketArr[k].PaketNr>0
                          then mPaket := IntToStr(mPaketArr[k].PaketNr)
                          else mPaket := '';

                          if (WorkInProgressData.LadeWIP_PI_Ulfd(mPI_Str, k))
                          then mID := WorkInProgressData.qrWIP.FieldByName('ID').AsInteger
                          else mID := 0;

                          try
                            WorkInProgressData.IU_WorkInProgress( mID
                                                                 ,mPI_Str
                                                                 ,GetPiKey(PruefSatz.PbDat,PruefSatz.PbLfd)
                                                                 ,mFaktuSatz.PaNr
                                                                 ,TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.PaDat)
                                                                 ,mFaktuSatz.KuNr
                                                                 ,Strip(mKuSatz.KKuerzel)
                                                                 ,AnSatz.Nummer
                                                                 ,Strip(AnSatz.Oberbegriff)
                                                                 ,PreisFix / 100  // VK_Preis
                                                                 ,mRabatt
                                                                 ,PreisFix / 100 - mRabatt // Endpreis
                                                                 ,IntToStr(Konto)
                                                                 ,mPB_Status
                                                                 ,mPA_Status
                                                                 ,mKostArr[1].Kostenstelle
                                                                 ,mKostArr[2].Kostenstelle
                                                                 ,mKostArr[3].Kostenstelle
                                                                 ,mKostArr[4].Kostenstelle
                                                                 ,mKostArr[5].Kostenstelle
                                                                 ,mKostArr[1].Betrag / 100
                                                                 ,mKostArr[2].Betrag / 100
                                                                 ,mKostArr[3].Betrag / 100
                                                                 ,mKostArr[4].Betrag / 100
                                                                 ,mKostArr[5].Betrag / 100
                                                                 ,TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.FaktuDat) //aFaktuDatum
                                                                 ,mPaket
                                                                 ,k // aUlfd
                                                                 );
                          except
                            on E: Exception
                            do raise Exception.CreateFmt('TWIP_Manager.ExtractWorkInProgress'+#13#10+
                                                         'IU_ArchivedWIP -> PI: %s Ulfd: %d'+#13+#10+E.Message, [mPI_Str,k]);
                          end;

                          PreisFix:=Val64(Rdms(Round(PreisFix/100-mRabatt)));
                        end;
                  end;
            end;//if
      Application.ProcessMessages;
    end;

    // Alle Pakete in die Liste PaketStl aufnehmen.
    procedure PaketStlAufbauen;
    var i,j,pn,sn : integer;
        found : boolean;
        PaketSatz : PaketType;
        s1,s2: string;
    begin
      PaketVz.FirstInt(pn,sn,found);
      while found
      do begin
        LoadPaket(sn,PaketSatz);
        j:=0;
        fPaketArrayElementDict.Add(pn,TPaketArrayElement.Create());

       // Jedes Paket hat ein Array mit einer Kapazität von 15 für die Kombinationen von Analysen,
       // von denen jedes Element ebenfalls ein Array mit einer Kapazität von 10 für eine Kombination von Analysen hat.
        for i:=1 to 15
        do begin
          // PaketSatz.AnalyseArr15 -> Alle Analysen-Kombinationen für dieses Paket
          // PaketSatz.AnalyseArr15[i] -> Die jetzt zu pruefende Analysen-Kombinationen
          // Wenn es im ersten Feld in der Analysen-Kombination eine gültige Analyse gibt, die eine Paket- Möglichkeit vorhanden.
          // Ist im ersten Feld in der Analysen-Kombination PaketSatz.AnalyseArr15[i].e[1] eine gültige Analyse?
          if PaketSatz.AnalyseArr15[i].e[1]>0
          then j:=j+1;

//          s1 := Rights('0'+Stri(j),2);
//          s2 := Rights('00000000'+Stri(pn),8);
//          PaketStl.Add(s1+s2);
          SetPaketMoeglichkeit(pn, j);
          mPaketStl.Add(  Rights('0'+Stri(j),2) // Die Anzahl der möglichen Pakete
                        + Rights('00000000'+Stri(pn),8) // Die Paket-Nr
                        );
        end;
        PaketVz.NextInt(pn,sn,found);
      end;
      mPaketStl.Sort;  // das Laden und Aufbauen des Strings einmal vorgezogen
    end;
var
  mInifile: TIniFile;
begin
  mHeute := now;
  Protokoll.ProtokollStart;
  Dat := DatumVali(FormatDateTime('dd.mm.yyyy',mHeute));
  mPaketStl:=TStringlist.Create;
  try
    try
      PaketStlAufbauen;  // das Laden und Aufbauen des Strings einmal vorgezogen
      mPA_Liste:= TStringlist.Create;
      mProbe:= TProbe.Create;
      try
        mPA_Liste.Sorted := true;
        mPA_Liste.Duplicates := TDuplicates.dupIgnore;
        // Vorprüfen "WorkInProgress"
        // Prüfen, ob alle DB Datensätze, die den Status „Nicht fakturiert“ haben, mittlerweile in Lafaktu abgerechnet wurden.
        // Das Faktur-Datum dieser Datensätze ist NULL (Nicht fakturiert).
        // Falls der entsprechende Datensatz in Lafaktu ein gültiges Faktur-Datum hat, wird dieses in den DB-Datensatz übernommen.
        // Jetzt mit dem Laden aller nicht fakturierten Datensätze aus der Tabelle "WorkInProgress" fortfahren.
        WorkInProgressData.LadeNichtFakturiert();
        if(not WorkInProgressData.qrWIP.IsEmpty)
        then begin
          Protokoll.AddProtokollEintrag('Prüfe, ob bereits vorhandene, nicht fakturierte PA in der Zwischenzeit abgerechnet wurden.');
          WorkInProgressData.qrWIP.First;
          // Jede PA-Nummer einmal in die Liste aufnehmen.
          while not WorkInProgressData.qrWIP.Eof
          do begin
            mPA_Liste.Add(WorkInProgressData.qrWIP.FieldByName('PA').AsString);
            WorkInProgressData.qrWIP.Next;
          end;//while

          // Prüfen, ob die gesammelten PA-Nummern bereits fakturiert wurden.
          for I := 0 to mPA_Liste.Count - 1
          do begin
            // Faktur-Datum aus Faktu-Datensatz holen.
            mFakturDatum := TLafaktu.StaticGetFakturDatum(StrToInt(mPA_Liste[i]));

            if (mFakturDatum > 0)
            // Das Faktur-Datum ist grösser 0.
            // Es wurde also fakturiert.
            then begin
              // Das Faktur-Datum in jedem Datensatz der Tabelle "WorkInProgress" mit der PA -> mPA_Liste[i] setzen
              WorkInProgressData.U_WIP_FakturDatum(StrToInt(mPA_Liste[i]), mFakturDatum);
              Protokoll.AddProtokollEintrag(Format('PA %s -> Wurde in der Zwischenzeit abgerechnet. Faktur-Datum "%s" gesetzt!',
                                                   [mPA_Liste[i],FormatDateTime('dd.mm.yyyy', mFakturDatum)]));
            end
            else Protokoll.AddProtokollEintrag(Format('PA %s -> Wurde in der Zwischenzeit nicht abgerechnet!',[mPA_Liste[i]]));
          end;//for
          Protokoll.AddProtokollEintrag('Alle bereits vorhandenen, nicht fakturierten PA sind geprüft.');
        end;//if
      finally
        mPA_Liste.Free;
        mProbe.Free;
      end;

      mAktuellesJahr := YearOf(mHeute);
      mAktuellerMonat := MonthOfTheYear(mHeute);
      mBisJahr:=mAktuellesJahr;
      mBisMonat:=12;

      if WorkInProgressData.isEmptyWIP
      then begin
        // Wenn noch nichts geprüft wurde, sollen das Vorjahr und dieses Jahr bis zum aktuellen Datum untersucht werden.
        mVonJahr:=mBisJahr-1;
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
            mStartJahr := mVonJahr;
            mVonMonat := 12 - Abs(mVonMonat);
          end
          else begin
            mVonJahr := mAktuellesJahr;
            mStartJahr := mAktuellesJahr;
          end;
        finally
          mInifile.Free;
        end;
      end;//if

      for mJahr:=mVonJahr to mAktuellesJahr
      do begin
        if(mJahr = mAktuellesJahr)
        // Das aktuelle Jahr bis einschließlich des aktuellen Monats untersuchen
        then begin
          if mStartJahr <> mAktuellesJahr
          then mVonMonat := 1;

          mBisMonat:= mAktuellerMonat;
        end
        // Vorjahre bis einschließlich Dezember untersuchen
        else mBisMonat:= 12;

        for mMonat := mVonMonat to mBisMonat
        do begin
          Protokoll.AddProtokollEintrag(Format('Prüfe Proben aus Ladis-Archiv Jahr: %d Monat: %d.',[mJahr,mMonat]));
          mj:=GetMJ(mMonat,mJahr);
          OpenArchiv(mj);
          ArProbPiVz.FirstStr(ky,sn,found);
          while found
          do begin
            LoadArProbe(sn,ProbenSatz);

            if (TProbe.StaticExtractPiLfd(TProbe.Static_GetPI(ProbenSatz)) > 0)
            then begin
              Protokoll.AddProtokollEintrag(Format('PI%s -> wird untersucht.',[TProbe.Static_GetPI(ProbenSatz)]));
              Durchsuche(mj,ProbenSatz);
            end;// if
            ArProbPiVz.NextStr(ky,sn,found);
          end;   //while

          Protokoll.AddProtokollEintrag(Format('Prüfung Proben aus Ladis-Archiv Jahr: %d Monat: %d abgeschlossen.',[mJahr,mMonat]));
        end; // for
      end; // for

      // Die Laufenden immer untersuchen
      Protokoll.AddProtokollEintrag('Prüfe laufende Proben.');
      ProbPiVz.FirstStr(ky,sn,found);
      while found
      do begin
        LoadProbe(sn,ProbenSatz);
        try
//          if TProbe.Static_GetPI(ProbenSatz) <> '2509080001'
//          then continue;

          if (TProbe.StaticExtractPiLfd(TProbe.Static_GetPI(ProbenSatz)) > 0)
          then begin
            Protokoll.AddProtokollEintrag(Format('PI%s -> wird untersucht.',[TProbe.Static_GetPI(ProbenSatz)]));
            Durchsuche(0,ProbenSatz);
          end;// if
        finally
          ProbPiVz.NextStr(ky,sn,found);
        end;
      end; //while
      Protokoll.AddProtokollEintrag('Prüfung laufende Proben abgeschlossen.');
    except
      on E: Exception
      do Protokoll.AddFehlerEintrag('DoWorkInProgress -> '+ E.Message);
    end;
  finally
    mPaketStl.Free;
  end;
   Protokoll.ProtokollEnde;
end;

function TWIP_Manager.GetPaketElement(aPaketNr: Integer): TWIP_Manager.TPaketArrayElement;
begin
  if not fPaketArrayElementDict.TryGetValue(aPaketNr,fPaketArrayElementPtr)
  then begin
    fPaketArrayElementPtr := TPaketArrayElement.Create();
    fPaketArrayElementDict.Add(aPaketNr,fPaketArrayElementPtr);
  end;

  result := fPaketArrayElementPtr;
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

procedure TWIP_Manager.SetPaketMoeglichkeit(aPaketNr, aAnzMoeglichkeiten: integer);
var
  mPaketMoeglichkeit: TPaketMoeglichkeit;
begin
  mPaketMoeglichkeit := fPaketMoeglichkeitListe.FindPaketNr(aPaketNr);

  if not Assigned(mPaketMoeglichkeit)
  then begin
    mPaketMoeglichkeit := TPaketMoeglichkeit.Create;
    mPaketMoeglichkeit.PaketNr := aPaketNr;
    fPaketMoeglichkeitListe.Add(mPaketMoeglichkeit);
  end;

  mPaketMoeglichkeit.Moeglichkeiten := aAnzMoeglichkeiten;
end;

{{
Abgrenzung offener Prüfberichte
}
class procedure TWIP_Manager.StaticDoWorkInProgress;
var
  mWIP_Manager: TWIP_Manager;
begin
  mWIP_Manager:= TWIP_Manager.Create();
  try
    mWIP_Manager.DoWorkInProgress();
  finally
    mWIP_Manager.Free;
  end;
end;





{ TWIP_Manager.TPaketMoeglichkeitListe.TSortPaketNrDescMoeglichkeit }

function TWIP_Manager.TPaketMoeglichkeitListe.TSortPaketNrDescMoeglichkeit.Compare(const aPaketMoeglichkeit1, aPaketMoeglichkeit2: TPaketMoeglichkeit): Integer;
begin
  result := aPaketMoeglichkeit2.Moeglichkeiten - aPaketMoeglichkeit1.Moeglichkeiten;
end;

{ TWIP_Manager.TPaketMoeglichkeitListe }

function TWIP_Manager.TPaketMoeglichkeitListe.FindPaketNr(aPaketNr: integer): TPaketMoeglichkeit;
var
  mSortPaketNr: TSortPaketNr;
  mPaketMoeglichkeit: TPaketMoeglichkeit;
  mFindList: TPaketMoeglichkeitListe;
begin
  mSortPaketNr:= TSortPaketNr.Create;
  mPaketMoeglichkeit:= TPaketMoeglichkeit.Create;
  mFindList:= TPaketMoeglichkeitListe.Create;
  try
    mPaketMoeglichkeit.PaketNr := aPaketNr;
    if Find(mPaketMoeglichkeit,
            mFindList,
            mSortPaketNr,
            false, // not sorted
            0 // Startindex
            )
    then result := mFindList[0]
    else result := nil;
  finally
    mFindList.Free;
    mPaketMoeglichkeit.Free;
    mSortPaketNr.Free;
  end;
end;

procedure TWIP_Manager.TPaketMoeglichkeitListe.SortPaketNrMoeglichkeiten;
var
  mSortPaketNrDescMoeglichkeit: TSortPaketNrDescMoeglichkeit;
begin
  mSortPaketNrDescMoeglichkeit:= TSortPaketNrDescMoeglichkeit.Create;
  try
    Sort(mSortPaketNrDescMoeglichkeit);
  finally
    mSortPaketNrDescMoeglichkeit.Free;
  end;
end;

{ TWIP_Manager.TPaketMoeglichkeitListe.TSortPaketNr }

function TWIP_Manager.TPaketMoeglichkeitListe.TSortPaketNr.Compare(const aPaketMoeglichkeit1, aPaketMoeglichkeit2: TPaketMoeglichkeit): Integer;
begin
  result := aPaketMoeglichkeit1.PaketNr - aPaketMoeglichkeit2.PaketNr;
end;

end.
