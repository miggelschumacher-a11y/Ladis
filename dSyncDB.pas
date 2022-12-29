unit dSyncDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Dialogs, Typen;

type
  TSyncData = class(TDataModule)
    DB: TADOConnection;
    qrAuftraege: TADOQuery;
    prcProbenExtraFields: TADOStoredProc;
    prcU_wpbverlauf_Genehmigung: TADOStoredProc;
    procedure DBBeforeConnect(Sender: TObject);
  public
    function ladeAuftraege(aPI : int64): Boolean;
    class procedure StaticSyncGenehmigungPruefAuftraege(var aData: ProbenType; aUlfd: Integer = 0);
    function SetExtraFields(const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer;
    class function StaticSetExtraFields(const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer; static;
    class procedure StaticSetGenehmigt(const aPI: string; aUlfd, aGenehmigt, aMitarbeiterNr: Integer; aDatum: TDatetime; aImPortalGeaendert: integer = 0); static;
    procedure SetGenehmigt(const aPI: string; aUlfd, aGenehmigt, aMitarbeiterNr: Integer; aDatum: TDatetime; aImPortalGeaendert: integer = 0);
    {{
    Die Datensätze, bei denen das Änderungsdatum ungleich null ist.
    }
    procedure LadeGeaenderteDaten;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Calls, Variants, JclStrings, uPruefsatz, uConvertDatum, Sonstig, dDB;

{$R *.dfm}
{
**************************************************************************************************************************************************************************************************************************************************** TSyncData *****************************************************************************************************************************************************************************************************************************************************
}
procedure TSyncData.DBBeforeConnect(Sender: TObject);
begin
  DB.ConnectionString := Main.prpConnectionString01;
//  TMain.LogEvent('procedure TSyncData.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

function TSyncData.ladeAuftraege(aPI : int64): Boolean;
begin
  result := false;
  try
    qrAuftraege.Close;
    qrAuftraege.Parameters.ParamByName('PI').Value := aPI;
    qrAuftraege.Open;
    result := true;
  except
    on E : Exception do
      LadisMessage(E.Message,mtWarning);
  end;
end;

{{
Die Datensätze, bei denen das Änderungsdatum ungleich null ist.
}
procedure TSyncData.LadeGeaenderteDaten;
begin
end;

function TSyncData.SetExtraFields(const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer;
begin
  prcProbenExtraFields.Parameters.ParamByName('@PINr').value := aPI;
  prcProbenExtraFields.Parameters.ParamByName('@DruckKz').value := aDruckKz;
  prcProbenExtraFields.Parameters.ParamByName('@OnHold').value := aOnHold;
  prcProbenExtraFields.Parameters.ParamByName('@Nachmuster').value := aNachmuster;
  prcProbenExtraFields.Parameters.ParamByName('@SPBVers').value := aSPBVers;
  prcProbenExtraFields.Parameters.ParamByName('@SPB_PAs').value := aSPB_PAs;

  if(not SameText(DateToStr(aSPB_Dat), '30.12.1899'))
  then prcProbenExtraFields.Parameters.ParamByName('@SPB_Dat').value := aSPB_Dat
  else prcProbenExtraFields.Parameters.ParamByName('@SPB_Dat').value := NULL;

  prcProbenExtraFields.Parameters.ParamByName('@SPB_Beurteilung').value := JclStrings.StrLeft(aSPB_Beurteilung,2000);
  prcProbenExtraFields.ExecProc;
  result := prcProbenExtraFields.Parameters.ParamByName('@RecID').value;
end;

procedure TSyncData.SetGenehmigt(const aPI: string; aUlfd, aGenehmigt, aMitarbeiterNr: Integer; aDatum: TDatetime; aImPortalGeaendert: integer = 0);
begin
  prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@PiNr').Value := aPI;
  prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@P_Ulfd').Value := aUlfd;
  prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Status').Value := aGenehmigt;

  if(aMitarbeiterNr > 0)
  then prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Wer').Value := aMitarbeiterNr
  else prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Wer').Value := null;


  if(aDatum > 0)
  then TDataDB.StaticSetStringProcPara(prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Dat'),
                                       TConvertDatum.Static_DbDateToStr(aDatum) + ' ' + TConvertDatum.Static_DbTimeToStr(aDatum))
  else prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@Genehmigt_Dat').Value := null;

  prcU_wpbverlauf_Genehmigung.Parameters.ParamByName('@ImPortalGeaendert').Value := aImPortalGeaendert;
  prcU_wpbverlauf_Genehmigung.ExecProc;
end;

class function TSyncData.StaticSetExtraFields(const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer;
var
  mSyncData : TSyncData;
begin
  mSyncData := TSyncData.Create(nil);
  try
    result := mSyncData.SetExtraFields(aPI,aDruckKz, aOnHold, aNachMuster, aSPBVers, aSPB_PAs, aSPB_Dat, aSPB_Beurteilung, aRecID);
  finally
    mSyncData.Free;
  end;
end;

class procedure TSyncData.StaticSetGenehmigt(const aPI: string; aUlfd, aGenehmigt, aMitarbeiterNr: Integer; aDatum: TDatetime; aImPortalGeaendert: integer = 0);
var
  mSyncData : TSyncData;
begin
  mSyncData := TSyncData.Create(nil);
  try
    mSyncData.SetGenehmigt(aPI, aUlfd, aGenehmigt, aMitarbeiterNr, aDatum, aImPortalGeaendert);
  finally
    mSyncData.Free;
  end;
end;

class procedure TSyncData.StaticSyncGenehmigungPruefAuftraege(var aData: ProbenType; aUlfd: Integer = 0);
var
  mSyncData : TSyncData;
  i : Integer;
  mPI64: int64;
  mPruefsatz: TPruefsatz;
  mLadisPruefsatz: PruefType;
begin
  // MS 17.04.2018 Beginn
  // Pr�fen, ob es �nderungen im Portal gab.
  mSyncData := TSyncData.Create(nil);
  try
    try
      TryStrToInt64(GetPiKey(aData.PiDat,aData.PILfd),mPI64);
      if mSyncData.ladeAuftraege(mPI64)
      then begin
        for i:=1 to MaxPruefAuftrag
        do begin
          if(aUlfd > 0)
          and (aUlfd <> i)
          then continue;

          if (aData.PruefAuftrag[i].Art>0)
          and (mSyncData.qrAuftraege.Locate('P_ULfd',i,[]))
          then begin
            // Im Feld "Status" ist der Wert für "Genehmigt"
            aData.PruefAuftrag[i].Genehmigt := mSyncData.qrAuftraege.FieldByName('Status').AsInteger;
            // 0 bedeutet "nicht genehmigt"
            if(mSyncData.qrAuftraege.FieldByName('Status').AsInteger = 0)
            // Wenn das Feld ImPortalGeaendert den Wert 1 hat, ist die Genehmigung im Portal zurückgesetzt worden
            and(mSyncData.qrAuftraege.FieldByName('ImPortalGeaendert').AsInteger = 1)
            // Im Prüfauftrag der Probe den Status auf 0 (offen) setzen
            then aData.PruefAuftrag[i].Status := 0;

            SaveProbe(snr,aData);
            // Pruefsatz laden
            mPruefsatz := TPruefsatz.CreateSimple;
            try
              if (mPruefsatz.LoadPruefsatz(TPruefsatz.StaticGetPruefKey(aData.PIDat,aData.PILfd,i)))
              then begin
                mLadisPruefsatz := mPruefsatz.LadisPruefsatz;
                mLadisPruefsatz.PBGenehmigung.Wer := 0;
                mLadisPruefsatz.PBGenehmigung.Dat := 0;
                mLadisPruefsatz.PBGenehmigung.Zeit := 0;
                mLadisPruefsatz.PBGenehmigung.Genehmigt := aData.PruefAuftrag[i].Genehmigt;

                if(mLadisPruefsatz.PBGenehmigung.Genehmigt = 1)
                then begin
                  mLadisPruefsatz.PBGenehmigung.Wer := mSyncData.qrAuftraege.FieldByName('PBWesen').AsInteger;
                  mLadisPruefsatz.PBGenehmigung.Dat := Sonstig.DatumVali(mSyncData.qrAuftraege.FieldByName('Genehmigt_Dat').AsString);
                  mLadisPruefsatz.PBGenehmigung.Zeit := Sonstig.ZeitVali(mSyncData.qrAuftraege.FieldByName('Genehmigt_Dat').AsString);
                end; // if

                mPruefsatz.LadisPruefsatz := mLadisPruefsatz;
                mPruefsatz.SavePruefSatz;
              end; //if
            finally
              mPruefsatz.Free;
            end;
          end;//if
        end;//if
      end;//if
    except
      on E : Exception do
      begin
        LadisMessage(E.Message,mtWarning);
      end;
    end;
  finally
    mSyncData.Free;
  end;
  // MS 17.04.2018 Ende
end;



end.













