unit uPruefPara;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uBasisThreads, uParameterDB, SyncObjs, uPruefsatz, uStringlistEx;

const
  cPruefparaListeValue = 'ParaListeValue';

type
  TPruefPara = class(TBasisThread)
  private
      fMsgWin: THandle;
      fParameterDB: TParameterDB;
      fParameterListe: TStringListEx;
    class var
      fStaticLock: TCriticalSection;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create(aMsgWin: THandle); reintroduce;
    destructor Destroy; override;
    procedure AddParameter(const aParameter: string; aPruefsatz: TPruefsatz); overload;
    procedure AddParameter(aParameterListe: TStringList); overload;
    class property StaticLock: TCriticalSection read fStaticLock write fStaticLock;
  end;


implementation

uses
  Typen, uPruefsatzPara, uPruefsatzListeEx, Sonstig, Calls;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPruefPara **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPruefPara.Create(aMsgWin: THandle);
begin
  inherited Create;
  fMsgWin := aMsgWin;
  fParameterDB := TParameterDB.Create();
  fParameterListe := TStringlistEx.Create;
  FreeOnTerminate := true;
//  if Status = TThreadStatus.thrAngehalten then
//    ContinueWork;
end;

destructor TPruefPara.Destroy;
begin
  fParameterListe.Free;
  fParameterDB.Free;
  inherited Destroy;
end;

procedure TPruefPara.AddParameter(const aParameter: string; aPruefsatz: TPruefsatz);
var
  mIndex : integer;
  mKundeStr : string;
  mTmpListe : TStringlist;
begin
  StaticLock.Acquire;
  try
    mKundeStr := IntToStr(aPruefsatz.Kunde.LadisKunde.Nummer);
    mIndex := fParameterListe.IndexOf(mKundeStr);
    if (mIndex <= -1) then
      mIndex := fParameterListe.AddObject(mKundeStr,TStringlist.Create);

    mTmpListe := TStringlist(fParameterListe.Objects[mIndex]);
    mTmpListe.Add(aParameter);
  finally
    StaticLock.Release;
  end;

  if (Status = TThreadStatus.thrAngehalten)
  then ContinueWork;
end;

procedure TPruefPara.AddParameter(aParameterListe: TStringList);
var
  mIndex, i, j : integer;
  mPruefSatzKey, mKundeStr : string;
  mPruefSatzParaQuelle,
  mPruefSatzParaZiel : TPruefSatzPara;
  mPruefSatzListeQuelle,
  mPruefSatzListeZiel : TStringlistEx;
  mParaDaten : TStringlistEx;
  k: Integer;
begin
  StaticLock.Acquire;
  try
    for i := 0 to aParameterListe.Count-1 do
    begin
      //  Die Kundennummer aus der Liste holen.
      mKundeStr := aParameterListe[i];
      mIndex := fParameterListe.IndexOf(mKundeStr);
      // Gibt es für den Kunden schon eine Liste?
      if (mIndex <= -1) then
      begin
        // Es gibt für den Kunden noch keine Liste
        // Kunden-PruefSatz-Liste für Liste im Thread erzeugen
        mIndex := fParameterListe.AddObject(mKundeStr,TStringlistEx.Create);
      end;
      // Kunden-PruefSatz-Liste "mPruefSatzListeZiel" holen.
      mPruefSatzListeZiel := TStringlistEx(fParameterListe.Objects[i]);
      // mPruefSatzListeQuelle aus dem Übergabe-Parameter des aktuellen Kunden holen.
      mPruefSatzListeQuelle := TStringlistEx(aParameterListe.Objects[i]);
      // mPruefSatzListeQuelle des aktuellen Kunden durchgehen.
      for j := 0 to mPruefSatzListeQuelle.Count-1 do
      begin
        // mPruefSatzParaQuelle aus mPruefSatzListeQuelle holen.
        mPruefSatzParaQuelle := TPruefSatzPara(mPruefSatzListeQuelle.Objects[j]);
        // Den PruefsatzKey holen.
        mPruefSatzKey := mPruefSatzListeQuelle[j];
        mIndex := mPruefSatzListeZiel.IndexOf(mPruefSatzKey);
        // Gibt es für den Pruefsatz schon eine Liste?
        if (mIndex <= -1) then
        begin
          // Es gibt den Pruefsatz noch nicht in der Liste.
          // Listen-Eintrag für den Pruefsatz und dessen Parameter erzeugen.
          mIndex := mPruefSatzListeZiel.AddObject(mPruefSatzKey, TPruefsatzPara.Create(mPruefSatzParaQuelle.Pruefsatz.Copy) );
        end;
        // mPruefSatzParaZiel holen
        mPruefSatzParaZiel := TPruefSatzPara(mPruefSatzListeZiel.Objects[mIndex]);
        for k := 0 to mPruefSatzParaQuelle.Parameter.Count-1 do
        begin
          mParaDaten := TStringlistEx.Create;
          mParaDaten.AddStrings(TStringlistEx(mPruefSatzParaQuelle.Parameter.Objects[k]));
          // mParaDaten.AddObject(mPruefSatzParaQuelle.Parameter[k], mPruefSatzParaQuelle.Parameter.Objects[k]);
          mPruefSatzParaZiel.Parameter.AddObject(mPruefSatzParaQuelle.Parameter[k], mParaDaten);
        end;
  //      mPruefSatzParaZiel.Parameter.AddStrings(mPruefSatzParaQuelle.Parameter);
      end; //for
    end;
  finally
    StaticLock.Release;
  end;

  if (Status = TThreadStatus.thrAngehalten) then
    ContinueWork;
end;

procedure TPruefPara.ExecutePrim;
var
  // Liste für die Parameter, die zu prüfen sind.
  mArbeitsParaListe : TStringlistEx;
  mPruefSatzListe : TStringlistEx;
  mArbeitsPara : TStringlistEx;
  // Eventuelle Infos, die per Message versendet werden.
  mInfo : TStringlist;
  mKundeNr: integer;
  mArbeitsPruefsatzPara : TPruefsatzPara;
  mArbeitsLadisPruefSatz : PruefType;
  mArbeitsKunde : KundenType;
  mArbeitsLadisAnalyse : AnalyseType;
  I: Integer;
begin
  mArbeitsParaListe := TStringlistEx.Create;
  mInfo := TStringlist.Create;
  try
    mArbeitsPruefsatzPara := nil;
    // Hauptdaten-Liste, die von ausserhalb dieses Threads mit Daten gefüllt wird.
    while fParameterListe.Count > 0 do
    begin
      // Hauptdaten-Liste sperren.
      StaticLock.Acquire;
      try
        // Daten aus erstem Datensatz der Hauptdaten-Liste holen.
        // KundeNr ist der String in fParameterListe[0]
        mKundeNr := StrToInt(fParameterListe[0]);
        // mArbeitsParaListe leeren.
        mArbeitsParaListe.Clear;
        // Pruefsaetze aus dem ersten Object von fParameterListe holen.
        mPruefSatzListe := TStringlistEx(fParameterListe.Objects[0]);
        // Sind Pruefsaetze vorhanden?
        if (mPruefSatzListe.Count > 0) then
        begin
          // Es sind Pruefsaetze vorhanden.
          // Kopie des ersten TPruefSatzPara-Eintrags aus mPruefSatzListe holen.
          mArbeitsPruefsatzPara := TPruefSatzPara(mPruefSatzListe.Objects[0]).Copy;
          // Ersten Eintrag aus mPruefSatzListe loeschen.
          // (Objekte werden automatisch beim Löschen freigegeben.)
          mPruefSatzListe.Delete(0);
        end;

        // Wenn keine Pruefsaetze (mehr) vorhanden sind, kann auch
        // der oberste Listeneintrag von fParameterListe gelöscht werden.
        // Sollten aber noch Pruefsaetze vorhanden sein, wird der oberste
        // Eintrag nicht entfernt und die Schleife wird mit dem gleichen
        // Daten aus fParameterListe wiederholt.
        // Sind (noch) Pruefsaetze vorhanden?
        if (mPruefSatzListe.Count <= 0) then
        begin
          // Es sind keine Pruefsaetze (mehr) vorhanden.
          fParameterListe.Delete(0);
        end;
      finally
        // Die Daten zum Prüfen sind aus dem ersten Eintrag aus fParameterListe in Arbeits-Strukturen kopiert.
        // fParameterListe muss jetzt wieder für die Aufnahme von neuen Daten freigegeben werden.
        StaticLock.Release;
      end;

      if not Assigned(mArbeitsPruefsatzPara) then
        continue;

      // Die Parameter aus mArbeitsPruefsatzPara in mArbeitsParaListe kopieren.
      for I := 0 to mArbeitsPruefsatzPara.Parameter.Count-1 do
      begin
        mArbeitsPara := TStringlistEx.Create;
        mArbeitsPara.AddStrings(TStringListEx(mArbeitsPruefsatzPara.Parameter.Objects[i]));
        mArbeitsParaListe.AddObject(mArbeitsPruefsatzPara.Parameter[i],mArbeitsPara);
      end;
      // LadisPruefSatz in mArbeitsLadisPruefSatz kopieren.
      mArbeitsLadisPruefSatz := mArbeitsPruefsatzPara.Pruefsatz.LadisPruefsatz;
      // KundeNr kopieren
      mArbeitsKunde := mArbeitsPruefsatzPara.Pruefsatz.Kunde.LadisKunde;
      // LadisAnalyse in mArbeitsLadisAnalyse kopieren
      mArbeitsLadisAnalyse := mArbeitsPruefsatzPara.Pruefsatz.Analyse.LadisAnalyse;
      // Alles notwendige zum Prüfen ist kopiert.

      mInfo.Clear;

      try
        // Gibt es Parameter zum Prüfen in mArbeitsParaListe?
        if (mArbeitsParaListe.Count > 0)
        // Es gibt Parameter zum Prüfen in mArbeitsParaListe.
        // Sind die Parameter ok?
        and not fParameterDB.PruefePara(mArbeitsParaListe, mArbeitsPruefsatzPara , mInfo, mKundeNr, TPatchParaType.pptNummer) then
        begin
          // Mindestens ein Parameter ist nicht ok.
          // Entsprechende Fehler-Meldungen sind in mInfo.
          // Jetzt wird in die erste Zeile von mInfo eingetragen
          // um welchen Kunde, welche PI und Analyse es sich handelt.
          mInfo.Insert(0,Format('Kunde %d %s --- PI%s Analyse %d "%s" in Zeile %d',
                            [mArbeitsKunde.Nummer,
                             Trim(Strip(mArbeitsKunde.Firma)),
                             TPruefSatz.StaticGetPI(mArbeitsLadisPruefSatz),
                             mArbeitsLadisAnalyse.Nummer,
                             Trim(Strip(mArbeitsLadisAnalyse.Oberbegriff)),
                             mArbeitsLadisPruefSatz.ULfd]));
          // Jetzt Fehler-Info per SendMessage versenden.
          SendMessage(fMsgWin, cOnParaNichtGefunden, Integer(mInfo), mKundeNr);
        end;
      finally
        FreeAndNil(mArbeitsPruefsatzPara);
      end;
    end;// while
    // fParameterListe ist abgearbeitet.
    // Thread pausieren bis neue Daten eintreffen.
    SuspendWork;
  finally
    mArbeitsParaListe.Free;
    mInfo.Free;
  end;
end;

initialization
  TPruefPara.StaticLock := TCriticalSection.Create;

finalization
  TPruefPara.StaticLock.Free;

end.
