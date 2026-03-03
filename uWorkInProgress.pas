unit uWorkInProgress;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uProbenAnalysePA,
  uKostenstelle, uPruefsatz,Data.FmtBCD, uBasisList, dWorkInProgress,
  uProtokoll, Typen, uPreisermittlung, uWIP_Preisermittlung, uProbe, uWIP_PruefeDBgegenCVS;

type
  TWIPdata = class(TObject)
  private
    fAnalyseName: string;
    fAnalyseNr: Integer;
    fEndpreis: Double;
    fFaktuDat: TDatetime;
    fKonto: Integer;
    fKost1: Integer;
    fKost2: Integer;
    fKost3: Integer;
    fKost4: Integer;
    fKost5: Integer;
    fKostBetrag1: Real;
    fKostBetrag2: Real;
    fKostBetrag3: Real;
    fKostBetrag4: Real;
    fKostBetrag5: Real;
    fKundeNr: Integer;
    fPaketNr: Integer;
    fPA_Dat: TDatetime;
    fPA_Status: string;
    fPB_Nr: string;
    fPB_Status: string;
    fPI_Nr: string;
    fRabatt: Real;
    VkPreis: Real;
  public
    property AnalyseName: string read fAnalyseName write fAnalyseName;
    property AnalyseNr: Integer read fAnalyseNr write fAnalyseNr;
    property Endpreis: Double read fEndpreis write fEndpreis;
    property FaktuDat: TDatetime read fFaktuDat write fFaktuDat;
    property Konto: Integer read fKonto write fKonto;
    property Kost1: Integer read fKost1 write fKost1;
    property Kost2: Integer read fKost2 write fKost2;
    property Kost3: Integer read fKost3 write fKost3;
    property Kost4: Integer read fKost4 write fKost4;
    property Kost5: Integer read fKost5 write fKost5;
    property KostBetrag1: Real read fKostBetrag1 write fKostBetrag1;
    property KostBetrag2: Real read fKostBetrag2 write fKostBetrag2;
    property KostBetrag3: Real read fKostBetrag3 write fKostBetrag3;
    property KostBetrag4: Real read fKostBetrag4 write fKostBetrag4;
    property KostBetrag5: Real read fKostBetrag5 write fKostBetrag5;
    property KundeNr: Integer read fKundeNr write fKundeNr;
    property PaketNr: Integer read fPaketNr write fPaketNr;
    property PA_Dat: TDatetime read fPA_Dat write fPA_Dat;
    property PA_Status: string read fPA_Status write fPA_Status;
    property PB_Nr: string read fPB_Nr write fPB_Nr;
    property PB_Status: string read fPB_Status write fPB_Status;
    property PI_Nr: string read fPI_Nr write fPI_Nr;
    property Rabatt: Real read fRabatt write fRabatt;
  end;

  TWIP_Manager = class(TObject)
  private
    const
      cMaxAnalysenKombination = 15;
      cPaketNichtDefiniert = -1;
      cPaketNichtVorhanden = 0;
      cAnalyseNichtVorhanden = 0;
      cNurDiesePI = 'NurDiesePIinWIP.txt';
      cIgnoriereKundenWIP = 'IgnoriereKundenWIP.txt';
      cOperator = 0;
      cWert = cOperator + 1;
    var
      fGefundenePakete: array [1..MaxPruefAuftrag] of record PaketNr: Integer; lfdNr: Integer; pbnr: char20; end;
      fKostArr: array [1..5] of record Kostenstelle: Integer; Anteil: Integer; Betrag: Integer; end;
      fPreisArr: array [1..MaxPruefAuftrag] of  record Preis: Int64; PaketNr: Integer; Belegt: Boolean; end;
      fProbe: TProbe;
      fFaktuArr: array [1..MaxPruefAuftrag] of FaktuType;
      fUlfdArr: array [1..cMaxAnalysenKombination] of integer;
      fTempPreis: Int64;
      fTempPreisBCD: TBCD;
      fWorkInProgressData: TWorkInProgressData;
      fProtokoll: TProtokoll;
      fPreisKategorie: Integer;
      fNurDiesePI: TStringlist;
      fDieseKundenNicht: TStringlist;
      fWIP_Preisermittlung: TWIP_Preisermittlung;
      fDatum: TTag;
      fWIP_PruefeDBgegenCVS: TWIP_PruefeDBgegenCVS;
    function GetTempPreisBCD: TBCD;
    function IgnorKunde(aKundeNr: Integer): Boolean;
    function IgnorPI(const aPI: string): Boolean;
    function CheckPrim(const aZeile: string; aCompWert: int64): Boolean;
    property TempPreis: Int64 read fTempPreis write fTempPreis;
    property Protokoll: TProtokoll read fProtokoll write fProtokoll;
  public
    constructor Create;
    destructor Destroy; override;
    procedure DoWorkInProgress;
    class procedure StaticDoWorkInProgress; static;
    function NormalizeBcdWIP(const aWert: TBCD): TBCD;
    procedure PruefeDBgegenCVS;
    property PreisFixBCD: TBCD read GetTempPreisBCD;
    property WorkInProgressData: TWorkInProgressData read fWorkInProgressData;
    property WIP_PruefeDBgegenCVS: TWIP_PruefeDBgegenCVS read fWIP_PruefeDBgegenCVS;
  end;


implementation

uses
  Sonstig, Calls, NetzIO, uConvertDatum, uException, Variants, Inifiles, DateUtils,
  Math, uLafaktu, uDatei, uEmail, JclStrings;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TWIP_Manager *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TWIP_Manager.Create;
begin
  inherited Create;
  fProbe:= TProbe.Create;
  fNurDiesePI := TStringlist.Create;
  fDieseKundenNicht := TStringlist.Create;
  fWorkInProgressData := TWorkInProgressData.Create(nil);
  fWIP_Preisermittlung:= TWIP_Preisermittlung.Create(fWorkInProgressData);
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
  fWIP_PruefeDBgegenCVS := TWIP_PruefeDBgegenCVS.Create(fWorkInProgressData);
end;

destructor TWIP_Manager.Destroy;
begin
  FreeAndNil(fWIP_PruefeDBgegenCVS);
  FreeAndNil(fProbe);
  FreeAndNil(fWIP_Preisermittlung);
  FreeAndNil(fNurDiesePI);
  FreeAndNil(fDieseKundenNicht);
  FreeAndNil(fProtokoll);
  FreeAndNil(fWorkInProgressData);
  inherited Destroy;
end;

function TWIP_Manager.CheckPrim(const aZeile: string; aCompWert: int64): Boolean;
var
  mWertInt64: int64;
  mSplit: TStringlist;
begin
  result := false;
  mSplit:= TStringlist.Create;
  try
    mSplit.Delimiter := ';';
    mSplit.DelimitedText := aZeile;

    if(mSplit.Count < 2)
    then exit;

    if not TryStrToInt64(mSplit[cWert], mWertInt64)
    then exit;

    if(mSplit[cOperator] = '=')
    then begin
      result := (mWertInt64 = aCompWert);
      exit;
    end;

    if(mSplit[cOperator] = '>')
    then begin
      result := (aCompWert > mWertInt64);
      exit;
    end;

    if(mSplit[cOperator] = '<')
    then result := (aCompWert < mWertInt64);
  finally
    mSplit.Free;
  end;
end;

procedure TWIP_Manager.DoWorkInProgress;
var i,sn,
    mJahr,mMonat,
    mVonJahr,mBisJahr,
    mVonMonat, mBisMonat,
    mMonateOffset,
    mJahrOffset,
    mAktuellesJahr,
    mAktuellerMonat: integer;
    mHeute,mOffsetDatum: TDateTime;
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
    mPB_Status: TPruefStatus;
    mPA_Status: TPA_Status;
    mPaket: string;
    mPI_Str: string;
    mFakturDatum: TDateTime;
    mID: integer;
    mPaketNr: integer;

    procedure Durchsuche(mj:TMonatJahr; var aProbenSatz:ProbenType);
    var i,j,k,Konto,mAnzKs : integer;
        b,mMitRabatt : boolean;
        mRabatt,rb,mMaxRab : real;
        mAnteilSum,mKostSum : int64;
        st : string;
        mPaketSatz : PaketType;
        //-------------
        procedure PaketDurchsuchen;
        var i,j,k,l,ze,mAnzGueltigerAnalysen, mAnzAnalysenKombis: integer;
            b : boolean;
            st : string;
            // Enthält die Paketnummern, die sich aus dem Vergleich der Analysen-Nummer aus der Probenanalyse mit der Analysen-Nummer aus einem Paket ergeben.
            // Es handelt sich dabei um ein Array mit der gleichen Größe (15), wie das des Paketsatzes.
            mKombiElementPaketNrArr : array [1..15] of integer;
            Stl: TStringlist;
            mPruefAuftragAnalyseNr,
            mPaketSatzAnalyseNr: integer;
        begin
          Clear(fGefundenePakete,Sizeof(fGefundenePakete));

          if DatumVali(Datum)<DatumGeti(1,4,2010)
          then exit;

          Stl:=TStringlist.Create;
          try
            Stl.AddStrings(mPaketStl);  // 30.10.2017 das vorher einmal aufgebaute Feld hier nur noch übernehmen
            mAnzGueltigerAnalysen:=0;
            for ze:=1 to MaxPruefAuftrag do
            begin
              // Bei einer Paket-Nr. > 0, ist bereits ein Paket vorhanden
              if fGefundenePakete[ze].PaketNr=0  // darf noch nicht verwendet worden sein (3 Teilmenge von 5)
              then
                if aProbenSatz.PruefAuftrag[ze].Art>0
                then
                  if fPreisArr[ze].Belegt // nur diese Posten werden berücksichtigt, tel.Fr.Gamradt 25.10.2017
                  then mAnzGueltigerAnalysen := mAnzGueltigerAnalysen + 1;
            end;//for

            for k:=Stl.Count-1 downto 0 do // absteigende Größe (erst 5, danach 3 gleiche Analysen im Paket)
            begin
              mPaketNr := ValNr(Copy(Stl[k],3,Length(Stl[k])));
              mAnzAnalysenKombis := ValNr(Copy(Stl[k],1,2));
              // brauche nicht 5er Paket bei 3 vorhandenen Analysen prüfen. Nach 5er-Paket einbuchen nur noch auf Rest prüfen.
              if (mAnzAnalysenKombis <= mAnzGueltigerAnalysen)
              then begin   // prüfe ein Paket, ob es vorhanden ist
                GetPaket(mPaketNr,mPaketSatz);
                Clear(mKombiElementPaketNrArr,Sizeof(mKombiElementPaketNrArr));
                Clear(fUlfdArr,Sizeof(fUlfdArr));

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

                if b=false // 30.10.2017 Einschränkung-prüfen hierher geholt, statt oben, false=ohne Einschränkung
                then begin
                  // Alle Analysen-Kombination des aktuellen Paketes prüfen
                  for j:=1 to Length(mPaketSatz.AnalyseArr15) do
                  begin
                    // Paket-Nr muss nicht vorhanden sein, nicht definiert
                    mKombiElementPaketNrArr[j] := cPaketNichtDefiniert;
                    // Gibt es in der ersten Analysen-Kombination eine gültige Analysen-Nr?
                    if mPaketSatz.AnalyseArr15[j].e[1] > cAnalyseNichtVorhanden
                    then begin
                      // Paket-Nr nicht vorhanden, ist zu suchen
                      mKombiElementPaketNrArr[j] := cPaketNichtVorhanden;
                      // Im nächsten Schritt werden alle Analysen-Nummern der Probenanalysen-Zeilen mit den Analysen-Nummern
                      // der Paket-Kombinationen verglichen. Wenn es eine Übereinstimmung gibt, wird die Paketnummer in dem entsprechenden
                      // Element von mKombiElementPaketNrArr gesetzt.
                      for ze:=1 to MaxPruefAuftrag do
                      begin
                        // Die Paket-Nr darf noch nicht gesetzt worden sein (3 Teilmenge von 5)
                        if fGefundenePakete[ze].PaketNr = cPaketNichtVorhanden
                        then begin
                          if aProbenSatz.PruefAuftrag[ze].Art>0
                          then begin
                            if fPreisArr[ze].Belegt   // nur diese Posten werden berücksichtigt, tel.Fr.Gamradt 25.10.2017
                            then begin
                              for l:=1 to 10 do  // 10 oder-Verknüpfungen möglich
                              begin
                                mPruefAuftragAnalyseNr := aProbenSatz.PruefAuftrag[ze].Art div 10;
                                mPaketSatzAnalyseNr := mPaketSatz.AnalyseArr15[j].e[l] div 10;
                                // Ist Analysen-Nummer aus der Probenanalyse gleich der Analysen-Nummer aus der Paket-Kombination?
                                if (aProbenSatz.PruefAuftrag[ze].Art div 10)=(mPaketSatz.AnalyseArr15[j].e[l] div 10)
                                then begin
                                  // Die Analysen-Nummer aus der Probenanalyse ist gleich der Analysen-Nummer aus der Paket-Kombinationen
                                  // Paket-Nr merken.
                                  mKombiElementPaketNrArr[j]:=mPaketSatz.Nummer;
                                  // Die Zeile/ulfd der Proben-Analyse für das Paket
                                  fUlfdArr[j]:=ze;
                                end;//if
                              end;//for
                            end;//if
                          end;//if
                        end;//if
                      end;//for
                    end;//if
                  end;//for

                  b:=true;
                  for i:=1 to 15 do
                  begin
                    if mKombiElementPaketNrArr[i] = cPaketNichtVorhanden
                    then begin
                      b:=false; // eine Analyse aus diesem Paket wurde nicht im Auftrag gefunden
                      break;
                    end;//if
                  end;//for

                  if b
                  then begin
                    // alle geforderten Analysen wurden im Auftrag gefunden, jetzt Paket-Nr vermerken
                    j:=0;
                    for i:=1 to 15 do
                    begin
                      if mKombiElementPaketNrArr[i]>0
                      then begin
                        ze:=fUlfdArr[i];
                        fGefundenePakete[ze].PaketNr:=mPaketSatz.Nummer;

                        if fPreisArr[ze].Preis=0
                        then fGefundenePakete[ze].PaketNr:=0 // vorher kein Preis, jetzt auch nicht übernehmen, z.B. Zusammenfassung
                        else begin
                          j:=j+1;
                          fGefundenePakete[ze].lfdNr:=j;  // zur Kennung, nur bei 1 wirklich anzeigen
                        end;//if

                        st:=GetPiKey(aProbenSatz.PruefAuftrag[ze].PBDat,aProbenSatz.PruefAuftrag[ze].PBLfd);
                        SetStr(st,fGefundenePakete[ze].pbnr,Sizeof(fGefundenePakete[ze].pbnr));
                        mAnzGueltigerAnalysen:=mAnzGueltigerAnalysen-1;  // für weiteres Paketsuchen schränkt das weiter ein
                      end;//if
                    end;//for
                  end;//if
                end;//if
              end;//if
            end;//for
          finally
            Stl.Free;
          end;
        end;
        //-------------
        procedure PaketeSuchen;
        var mVK_PreisIndex,ze : integer;
            r : real;
        begin
          PaketDurchsuchen;  // baut das PaketArray auf
          for ze:=1 to MaxPruefAuftrag
          do begin  // alle gefundenen Pakete müssen jetzt den Analysenpreis verändern
            if fGefundenePakete[ze].PaketNr<>0
            then begin
              // Paket verwenden
              if fGefundenePakete[ze].lfdNr=1
              then begin
                mFaktuSatz := fFaktuArr[ze];
                GetKunde(mFaktuSatz.KuNr,mKuSatz);  //globaler!!  falsch!!! 02.04.2024 hier nochmals korrekt lesen
                GetPaket(fGefundenePakete[ze].PaketNr,mPaketSatz);
                mVK_PreisIndex:=1;

                if (mKuSatz.PreisKategorie in [1..4]) and (mKuSatz.PreisKategorie>mVK_PreisIndex)  // 08.03.2024  4 statt 3 ab 2021
                then mVK_PreisIndex:=mKuSatz.PreisKategorie;

                r:=mPaketSatz.VkPreis[mVK_PreisIndex];  // Preis 1, 2 oder 3 nehmen  oder 4 (2024)
                if mKuSatz.RabattProzent_Neu>0
                then
                  if mPaketSatz.MaxRabatt<255
                  then ;
              end //if
              else r:=0;  // den Paketpreis nur beim 1.Auftreten komplett einrechnen, bei allen anderen auf Null setzen

              fPreisArr[ze].Preis:=Val64(Rdms(r));  // Paketpreis überschreibt den bisher ermittelten Analysenpreis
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
      Clear(fPreisArr,Sizeof(fPreisArr));
      Clear(fFaktuArr,Sizeof(fFaktuArr));

      fProbe.LadisProbe := aProbenSatz;
      fProbe.AlleKundenInKundenListe;
      fWIP_Preisermittlung.Execute(fProbe,
                                   false, // Kein Protokoll
                                   function(aProbe: ProbenType; aZeile: integer; aFaktuSatz: Faktutype): Boolean
                                   begin
                                     result := false;

                                     if IgnorKunde(aFaktuSatz.KuNr)
                                     then exit;

                                     if(aProbe.PruefAuftrag[aZeile].Art > 0)
                                     then result := true
                                     else begin
                                       Protokoll.AddFehlerEintrag(Format('PI%s Zeile %d wird nicht berücksichtigt -> Analysen-Nr. ist nicht gesetzt!',[TProbe.Static_GetPI(aProbe),aZeile]));
                                       result := false;
                                     end;

                                     if(aProbe.PruefAuftrag[aZeile].PaNr > 0)
                                     then result := result and true
                                     else begin
                                       Protokoll.AddFehlerEintrag(Format('PI%s Zeile %d wird nicht berücksichtigt -> PA-Nr. ist nicht gesetzt!',[TProbe.Static_GetPI(aProbe),aZeile]));
                                       result := false;
                                     end;

                                     if(aProbe.PruefAuftrag[aZeile].PBDat > 0)
                                     then result := result and true
                                     else begin
                                       Protokoll.AddFehlerEintrag(Format('PI%s Zeile %d wird nicht berücksichtigt -> PB-Datum ist nicht gesetzt!',[TProbe.Static_GetPI(aProbe),aZeile]));
                                       result := false;
                                     end;

                                     if (aProbe.PruefAuftrag[aZeile].PBDat <= fDatum)
                                     then result := result and true
                                     else begin
                                       Protokoll.AddFehlerEintrag(Format('PI%s Zeile %d wird nicht berücksichtigt -> PB-Datum "%s" ist größer als "%s"!',
                                                                         [TProbe.Static_GetPI(aProbe),
                                                                          aZeile,
                                                                          TConvertDatum.StaticIntDateToDateTimeStr(aProbe.PruefAuftrag[k].PBDat),
                                                                          TConvertDatum.StaticIntDateToDateTimeStr(fDatum)]));
                                       result := false;
                                     end;

                                     if((aFaktuSatz.RechNr = 0)or(aFaktuSatz.FaktuDat > fDatum))
                                     then result := result and true
                                     else begin
                                       Protokoll.AddFehlerEintrag(Format('PI%s Zeile %d PA %d wird nicht berücksichtigt -> ist schon in Rechnung %d abgrechnet!',[TProbe.Static_GetPI(aProbe),aZeile,aProbe.PruefAuftrag[aZeile].PaNr,aFaktuSatz.RechNr]));
                                       result := false;
                                     end;
                                   end
                                   );
exit;
      for k:=1 to MaxPruefAuftrag
      do begin
        if (aProbenSatz.PruefAuftrag[k].Art>0) and
           (aProbenSatz.PruefAuftrag[k].PaNr>0) and    // PA-Nr schon erzeugt (ist immer so)
           (aProbenSatz.PruefAuftrag[k].PBDat>0) and   // PB schon erzeugt,
           (aProbenSatz.PruefAuftrag[k].PBDat<=fDatum)    // aber PB nur bis zum Suchdatum
        then begin
          b:=false;
          j:=FaktuVz.ReadInt(aProbenSatz.PruefAuftrag[k].PaNr);
          if j>0
          then begin
            fSeek(fFaktu,j);
            fRead(fFaktu,mFaktuSatz);
            fFaktuArr[k]:=mFaktuSatz;     // Optimierung: parallel zu den Prüfaufträgen den Faktusatz merken
            GetKunde(mFaktuSatz.KuNr,mKuSatz);

            if (mFaktuSatz.RechNr=0) or  // noch keine Rechnung geschrieben oder
               (mFaktuSatz.FaktuDat>fDatum) // die Rechnung erst später geschrieben
            then b:=true;             // dann: mit einrechnen

            if b
            then
              if IgnorKunde(mFaktuSatz.KuNr)
              //if (mFaktuSatz.KuNr<10000) or (mFaktuSatz.KuNr=29900)
              then b:=false;
          end;//if

          if b
          then begin
            j:=FaktuVz.ReadInt(aProbenSatz.PruefAuftrag[k].PaNr);
            fSeek(fFaktu,j);
            fRead(fFaktu,mFaktuSatz);
            fFaktuArr[k]:=mFaktuSatz;     // Optimierung: parallel zu den Prüfaufträgen den Faktusatz merken
            GetKunde(mFaktuSatz.KuNr,mKuSatz);
          end;//if

//          continue;

          if b
          then begin
            if mj=0
            then j:=PruefVz.ReadStr(GetPruefKey(aProbenSatz.PiDat,aProbenSatz.PiLfd,k))
            else j:=ArPruefVz.ReadStr(GetPruefKey(aProbenSatz.PiDat,aProbenSatz.PiLfd,k));
          end
          else j:=0;

          GetAnalyseart(aProbenSatz.PruefAuftrag[k].Art,AnSatz);

          if(j <= 0)
          then Protokoll.AddFehlerEintrag(Format('PI%s -> Prüfsatz in Zeile %d "%s" nicht gefunden!',[TProbe.Static_GetPI(aProbenSatz),k,Strip(Ansatz.Oberbegriff)]));

          // Wenn j > 0 ist, wurde der Pruefsatz gefunden.
          // Wenn nicht, kann nicht weiter gemacht werden!
          if j>0
          then begin
            if mj=0
            then begin
              fSeek(fPruef,j);
              fRead(fPruef,PruefSatz);
            end else
            begin
              fSeek(fArPruef,j);
              fRead(fArPruef,PruefSatz);
            end;//if

            TempPreis:=0;
            for j:=1 to MaxPruefItems do
            begin
              if (AnSatz.Teil[j].FixListeNr>0)
              and (PruefSatz.Messwert[j].FixListItem>0)
              then begin
                calls.OpenParaFix(AnSatz.Teil[j].FixListeNr,fs);
                try
                  calls.LoadParaFix(PruefSatz.Messwert[j].FixListItem,ParaFix,fs);
                finally
                  fs.Free;
                end;

                if ParaFix.Preis>0
                then TempPreis := TempPreis + ParaFix.Preis;
              end;//if
            end;//for

            fPreisKategorie:=1;  // 20.03.2024 Preiskategorie auswerten

            if mKuSatz.PreisKategorie in [1..4]
            then fPreisKategorie:=mKuSatz.PreisKategorie;

            if AnSatz.VkPreis[fPreisKategorie]=0
            then fPreisKategorie:=1;

            TempPreis := TempPreis + Val64(Rdms(AnSatz.VkPreis[fPreisKategorie]));
            fPreisArr[k].Preis:= TempPreis;
            fPreisArr[k].PaketNr:=0;
            fPreisArr[k].Belegt:=true; // nur Preisbelegte Datensätze nehmen?

            if TestFlag  // 01.02.2022 offene PAs suchen
            then begin
              st:='PI'+ calls.GetPiKey(aProbenSatz.PIDat,aProbenSatz.PILfd)+';'
                      + Stri(aProbenSatz.PruefAuftrag[k].Art)+';'
                      + 'PA'+Stri(aProbenSatz.PruefAuftrag[k].PaNr)+';'
                      +  'PB'+calls.GetPiKey(aProbenSatz.PruefAuftrag[k].PBDat,aProbenSatz.PruefAuftrag[k].PBDat)
                      +';'
                      +'FA'+Stri(mFaktuSatz.PaNr)
                      +';'
                      +'PADat'+DatumStri(mFaktuSatz.PaDat)
                      +';'
                      +'Rg'+Stri(mFaktuSatz.RechNr)+';'
                      +'RgDat'+DatumStri(mFaktuSatz.FaktuDat)+';'
                      +'RgArt'+Stri(mFaktuSatz.RechArt)+';'
                      +'Preis'+Rdm64k(TempPreis)+';'
                      +'belegt '+Stri(Ord(fPreisArr[k].Belegt));
                    trace(st);
            end;//if
          end;//if
        end;//if
      end;//for
      // 25.10.2017 bisher alles aufgebaut und Preise ausgerechnet, jetzt Pakete suchen

      PaketeSuchen; // bei erkennbaren Paketen überschreibt der Paketpreis den Analysenpreis im Array

      // 25.10.2017 jetzt denselben Postenteil durchgehen und die Auswertung schreiben
      for k:=1 to MaxPruefAuftrag do
      begin
        if fPreisArr[k].Belegt=true
        // dieser Posten muss eingerechnet werden
        then begin
          mFaktuSatz:=fFaktuArr[k];  // wurde oben gemerkt, Optimierung
          //j:=FaktuVz.ReadInt(ProbenSatz.PruefAuftrag[k].PaNr);
          //if j>0
          if mFaktuSatz.PaNr>0
          then begin
            TempPreis := fPreisArr[k].Preis;
            if mj=0
            then begin
              j:=PruefVz.ReadStr(GetPruefKey(aProbenSatz.PiDat,aProbenSatz.PiLfd,k));
              fSeek(fPruef,j);
              fRead(fPruef,PruefSatz);
            end
            else begin
              j:=ArPruefVz.ReadStr(GetPruefKey(aProbenSatz.PiDat,aProbenSatz.PiLfd,k));
              fSeek(fArPruef,j);
              fRead(fArPruef,PruefSatz);
            end;//if

            GetAnalyseart(aProbenSatz.PruefAuftrag[k].Art,AnSatz);

            if (TempPreis> 0) or (fGefundenePakete[k].PaketNr>0) // PreisArr[k].Belegt   //ist oben schon geprüft worden
            then begin
              j:=StrukturVz.ReadStr(aProbenSatz.StrukturKey);
              ReadDatenSatz(fStruktur,j,StrukturSatz);
              GetKunde(mFaktuSatz.KuNr,mKuSatz);
              if mKuSatz.Mwstkz>0
              then begin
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

              Clear(fKostArr,Sizeof(fKostArr));
              if fGefundenePakete[k].PaketNr>0  // 07.07.2025 bei Paketen gilt die Analysen-Kostenstelle nicht mehr,
              // durch Paket ersetzen
              then begin
                GetPaket(fGefundenePakete[k].PaketNr,mPaketSatz);
                for i:=1 to 5 do  // einfach die bisher gespeicherten Kostenstellen durch Paket-KoSt ersetzen
                begin
                  AnSatz.Kostenstellen5[i].Kostenstelle:=mPaketSatz.Kostenstellen[i].Kostenstelle;
                  AnSatz.Kostenstellen5[i].Anteil:=mPaketSatz.Kostenstellen[i].Anteil;
                end;
              end;//if

              mAnzKs:=0;
              mAnteilSum:=0;

              for i:=1 to 5 do
              begin
                if (AnSatz.Kostenstellen5[i].Kostenstelle>0) and (AnSatz.Kostenstellen5[i].Anteil>0)
                then
                begin
                  mAnzKs:=mAnzKs+1;
                  fKostArr[mAnzKs].Kostenstelle:=AnSatz.Kostenstellen5[i].Kostenstelle;
                  fKostArr[mAnzKs].Anteil:=AnSatz.Kostenstellen5[i].Anteil;
                  mAnteilSum:=mAnteilSum+fKostArr[mAnzKs].Anteil;
                end;
              end;//for

              if mAnzKs=0
              then mAnzKs:=1; // Kst=Null übergeben

              if mAnteilSum=0
              then begin
                mAnteilSum:=1;
                fKostArr[mAnzKs].Anteil:=1;
              end; // Faktor 1 vorgeben

              mRabatt:=0;
              mMitRabatt:=true;
              if fGefundenePakete[k].PaketNr>0
              then begin
                if mPaketSatz.MaxRabatt=255
                then mMitRabatt:=false; // kein Rabatt

                mMaxRab:=mPaketSatz.MaxRabatt;
              end
              else begin
                if AnSatz.MaxRabatt=255
                then mMitRabatt:=false; // kein Rabatt

                mMaxRab:=AnSatz.MaxRabatt;
              end;//if

              if mMitRabatt
              then begin
                rb:=mKuSatz.RabattProzent_Neu;
                if mMaxRab>0
                then if rb>mMaxRab then rb:=mMaxRab;

                if rb>0
                then mRabatt:=(TempPreis * rb/100)/100;
              end;//if

              mRabatt:=Round(mRabatt);
              mKostSum:=Val64(Rdms(Round(TempPreis/100-mRabatt)));

              for i:=1 to mAnzKs do
              begin
                fKostArr[i].Betrag:=Val64(Rdms(Round(mKostSum/100*fKostArr[i].Anteil/mAnteilSum)));
                mAnteilSum:=mAnteilSum-fKostArr[i].Anteil;
                mKostSum:=mKostSum-fKostArr[i].Betrag;
              end;//for

              mPI_Str := GetPiKey(aProbenSatz.PiDat,aProbenSatz.PiLfd);
              TryStrToInt64(mPI_Str,mInt64);

              // TPruefStatus = ( psOffen, psFertig, psZu, psKorr, psAll);
              case PruefSatz.Status of
                1 : mPB_Status := TPruefStatus.psFertig; //st:=st+'erfasst';  // 1=fertig + offen
                2 : mPB_Status := TPruefStatus.psZu; // st:=st+'fertig';  // 2=fertig + zu
                else mPB_Status := TPruefStatus.psOffen;
              end;//case

              case PaStatus(mFaktuSatz.PaNr) of
                pasNochOffenNichtFertig : mPA_Status := TPA_Status.pasNochOffenNichtFertig; // st:=st+'--';
                pasFertigOffen : mPA_Status:= TPA_Status.pasFertigOffen; // st:=st+'erfasst';
                pasFertigZu : mPA_Status:= TPA_Status.pasFertigZu; // st:=st+'fertig';
                pasAbgerechnet : mPA_Status := TPA_Status.pasAbgerechnet; // st:=st+'abgerechnet';
                pasOffen : mPA_Status:= TPA_Status.pasOffen; // st:=st+'offen';
              end;//case

              if fGefundenePakete[k].PaketNr>0
              then mPaket := IntToStr(fGefundenePakete[k].PaketNr)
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
                                                     ,TempPreis / 100  // VK_Preis
                                                     ,mRabatt
                                                     ,TempPreis / 100 - mRabatt // Endpreis
                                                     ,IntToStr(Konto)
                                                     ,mPB_Status
                                                     ,mPA_Status
                                                     ,fKostArr[1].Kostenstelle
                                                     ,fKostArr[2].Kostenstelle
                                                     ,fKostArr[3].Kostenstelle
                                                     ,fKostArr[4].Kostenstelle
                                                     ,fKostArr[5].Kostenstelle
                                                     ,fKostArr[1].Betrag / 100
                                                     ,fKostArr[2].Betrag / 100
                                                     ,fKostArr[3].Betrag / 100
                                                     ,fKostArr[4].Betrag / 100
                                                     ,fKostArr[5].Betrag / 100
                                                     ,TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.FaktuDat) //aFaktuDatum
                                                     ,mPaket
                                                     ,k // aUlfd
                                                     );
              except
                on E: Exception
                do raise Exception.CreateFmt('TWIP_Manager.ExtractWorkInProgress'+#13#10+
                                             'IU_ArchivedWIP -> PI: %s Ulfd: %d'+#13+#10+E.Message, [mPI_Str,k]);
              end;

              TempPreis := Val64(Rdms(Round(TempPreis/100-mRabatt)));
            end;//if
          end;//if
        end;//if
      end;//for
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
//          SetPaketMoeglichkeit(pn, j);
          mPaketStl.Add(  Rights('0'+Stri(j),2) // Die Anzahl der möglichen Analysen-Kombinationen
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
//  mHeute := StrToDate('01.03.2026');
  Protokoll.ProtokollStart;
  fDatum := DatumVali(FormatDateTime('dd.mm.yyyy',mHeute));
  mPaketStl:=TStringlist.Create;
  try
    try
      WorkInProgressData.EmptyWIP;
      PaketStlAufbauen;  // das Laden und Aufbauen des Strings einmal vorgezogen
      mInifile:= TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'Ladis.ini');
      try
        mAktuellesJahr := YearOf(mHeute);
        mAktuellerMonat := MonthOfTheYear(mHeute);
        mBisJahr:=mAktuellesJahr;
        mBisMonat:= DateUtils.MonthOf(mHeute);
        // Monate zurück, die geprüft werden sollen.
        // Zugelassene Werte sind 1 bis 12.
        mMonateOffset := Abs(Math.Min(mInifile.ReadInteger('WIP','Monate',12),52));
        mOffsetDatum := DateUtils.IncWeek(mHeute, -mMonateOffset);
        mJahrOffset := DateUtils.YearOf(mOffsetDatum);
        mVonMonat := DateUtils.MonthOf(mOffsetDatum);

        if(mJahrOffset < mAktuellesJahr)
        // Der Startzeitpunkt liegt im Vorjahr
        then mVonJahr := mJahrOffset
        else mVonJahr := mAktuellesJahr;
      finally
        mInifile.Free;
      end;

      if FileExist(NormDirVz +  cNurDiesePI)
      then fNurDiesePI.LoadFromFile(NormDirVz + cNurDiesePI);

      if FileExist(NormDirVz + cIgnoriereKundenWIP)
      then fDieseKundenNicht.LoadFromFile(NormDirVz + cIgnoriereKundenWIP);

      for mJahr:=mVonJahr to mAktuellesJahr
      do begin
        if(mJahr = mAktuellesJahr)
        // Das aktuelle Jahr bis einschließlich des aktuellen Monats untersuchen
        then begin
          mVonMonat := 1;
          mBisMonat:= DateUtils.MonthOf(mHeute);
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
            try
              LoadArProbe(sn,ProbenSatz);
              mPI_Str := TProbe.Static_GetPI(ProbenSatz);

              // Wird aktuell (07. 01.2026) nur zum Testen während der Entwicklung aufgerufen.
              if IgnorPI(mPI_Str)
              then continue;

              if (TProbe.StaticExtractPiLfd(mPI_Str) > 0)
              then begin
                Protokoll.AddProtokollEintrag(Format('PI%s -> wird untersucht.',[TProbe.Static_GetPI(ProbenSatz)]));
                Durchsuche(mj,ProbenSatz);
              end;// if
            finally
              ArProbPiVz.NextStr(ky,sn,found);
            end;
          end;   //while

          Protokoll.AddProtokollEintrag(Format('Prüfung Proben aus Ladis-Archiv Jahr: %d Monat: %d abgeschlossen.',[mJahr,mMonat]));
        end; // for
      end; // for

      // Die Laufenden immer untersuchen
      Protokoll.AddProtokollEintrag('Prüfe laufende Proben.');
      ProbPiVz.FirstStr(ky,sn,found);
      while found
      do begin
        try
          LoadProbe(sn,ProbenSatz);
          mPI_Str := TProbe.Static_GetPI(ProbenSatz);
          // Wird aktuell (07. 01.2026) nur zum Testen während der Entwicklung aufgerufen.
          if IgnorPI(mPI_Str)
          then continue;

          if (TProbe.StaticExtractPiLfd(mPI_Str) > 0)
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
    Protokoll.ProtokollEnde;
  end;
end;

function TWIP_Manager.GetTempPreisBCD: TBCD;
begin
  TryStrToBcd(Rdm64k(TempPreis), fTempPreisBCD);
  result := fTempPreisBCD;
end;

function TWIP_Manager.IgnorKunde(aKundeNr: Integer): Boolean;
var
  i: integer;
begin
  // Den Kunden mit der Kunden-Nr. in aKundeNr erstmal nicht ignorieren
  result := false;

  if(fDieseKundenNicht.Count = 0)
  // Den Kunden mit der Kunden-Nr. in aKundeNr nicht ignorieren
  then exit;

  for I := 0 to fDieseKundenNicht.Count - 1
  do begin
    if CheckPrim(fDieseKundenNicht[I], aKundeNr)
    then begin
      // Den Kunden mit der Kunden-Nr. in aKundeNr ignorieren
      result := true;
      exit;
    end;
  end;
end;

function TWIP_Manager.IgnorPI(const aPI: string): Boolean;
var
  I: Integer;
  mPI64: Int64;
begin
  // PI in aPI erstmal ignorien
  result := true;

  if(fNurDiesePI.Count = 0)
  then begin
    // PI in aPI nicht ignorien
    result := false;
    exit;
  end;

  for I := 0 to fNurDiesePI.Count - 1 do
  begin
    if not TryStrToInt64(aPI,mPI64)
    then continue;

    if CheckPrim(fNurDiesePI[I], mPI64)
    then begin
      // PI in aPI nicht ignorien
      result := false;
      exit;
    end;
  end;
end;

function TWIP_Manager.NormalizeBcdWIP(const aWert: TBCD): TBCD;
var
  mNormalized: TBCD;
begin
  if not NormalizeBcd(aWert,mNormalized,10,2)
  then raise ELadisException.Create('TWIP_Manager.NormalizeBcdWIP');
  result := mNormalized;
end;

procedure TWIP_Manager.PruefeDBgegenCVS;
begin
//  if not Assigned(WIP_CSVgegenDB_Form)
//  then WIP_CSVgegenDB_Form := TWIP_CSVgegenDB_Form.Create(nil);
//
//  WIP_CSVgegenDB_Form.WindowState := wsNormal;
//  WIP_CSVgegenDB_Form.BringToFront;

end;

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


end.
