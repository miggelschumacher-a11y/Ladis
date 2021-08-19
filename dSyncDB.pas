unit dSyncDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, Dialogs, Typen;

type
  TSyncData = class(TDataModule)
    DB: TADOConnection;
    qrAuftraege: TADOQuery;
    procedure DBBeforeConnect(Sender: TObject);
  private
    { Private-Deklarationen }
  public
    { Public-Deklarationen }
    function ladeAuftraege(aPI : integer):Boolean;
    class procedure SyncPruefAuftraege(var aData : ProbenType);
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion, Calls;

{$R *.dfm}
procedure TSyncData.DBBeforeConnect(Sender: TObject);
begin
  DB.ConnectionString := Main.prpConnectionString01;
//  TMain.LogEvent('procedure TSyncData.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

function TSyncData.ladeAuftraege(aPI : integer):Boolean;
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

class procedure TSyncData.SyncPruefAuftraege(var aData : ProbenType);
var
  mImPortalGeaendert : Boolean;
  mSyncData : TSyncData;
  i : Integer;
begin
  // MS 17.04.2018 Beginn
  // Pr�fen, ob es �nderungen im Portal gab.
  mSyncData := TSyncData.Create(nil);
  try
    try
      if mSyncData.ladeAuftraege(StrToInt(GetPiKey(aData.PiDat,aData.PILfd))) then
      begin
          mImPortalGeaendert := false;
          for i:=1 to MaxPruefAuftrag do
          begin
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
