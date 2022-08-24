unit dSyncDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Dialogs, Typen;

type
  TSyncData = class(TDataModule)
    DB: TADOConnection;
    qrAuftraege: TADOQuery;
    prcProbenExtraFields: TADOStoredProc;
    procedure DBBeforeConnect(Sender: TObject);
  public
    function ladeAuftraege(aPI : int64): Boolean;
    class procedure StaticSyncGenehmigungPruefAuftraege(var aData: ProbenType; aUlfd: Integer = 0);
    function SetExtraFields(const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer;
    class function StaticSetExtraFields(const aPI: string; aDruckKz, aOnHold, aNachMuster, aSPBVers: Integer; const aSPB_PAs: string; aSPB_Dat: TDatetime; const aSPB_Beurteilung: string; aRecID: Integer = 0): Integer; static;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Calls, Variants, JclStrings;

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

class procedure TSyncData.StaticSyncGenehmigungPruefAuftraege(var aData: ProbenType; aUlfd: Integer = 0);
var
  mImPortalGeaendert : Boolean;
  mSyncData : TSyncData;
  i : Integer;
  mPI64: int64;
begin
  // MS 17.04.2018 Beginn
  // Pr�fen, ob es �nderungen im Portal gab.
  mSyncData := TSyncData.Create(nil);
  try
    try
      TryStrToInt64(GetPiKey(aData.PiDat,aData.PILfd),mPI64);
//      if mSyncData.ladeAuftraege(StrToInt(GetPiKey(aData.PiDat,aData.PILfd))) then
      if mSyncData.ladeAuftraege(mPI64) then
      begin
          mImPortalGeaendert := false;
          for i:=1 to MaxPruefAuftrag do
          begin
            if(aUlfd > 0)
            and (aUlfd <> i)
            then continue;

            if aData.PruefAuftrag[i].Art>0 then
            begin
              if(mSyncData.qrAuftraege.Locate('P_ULfd',i,[])) then
              begin
                if(mSyncData.qrAuftraege.FieldByName('Status').AsInteger = 1)then
                begin
                  mImPortalGeaendert := mImPortalGeaendert or (aData.PruefAuftrag[i].Genehmigt <> 1);
                  aData.PruefAuftrag[i].Genehmigt := 1
                end
                else
                begin
                  mImPortalGeaendert := mImPortalGeaendert or (aData.PruefAuftrag[i].Genehmigt <> 0);
                  aData.PruefAuftrag[i].Genehmigt := 0;
                end;
              end;
            end;
          end;

          if mImPortalGeaendert then
            SaveProbe(snr,aData);
      end;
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




