unit uAnalysenManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uAnalyse;

type
  TAnalysenManager = class(TInterfacedObject)
  private
    fAnalysenListe: TAnalysenListe;
  public
    constructor Create;
    destructor Destroy; override;
    procedure FuelleAnalysenListeAusLadis(aNurAktiveAnalysen: Boolean = true);
    procedure InitPreisKat4;
    procedure InitWirkstoffPflicht;
    class procedure StaticInitPreisKat4;
    class procedure StaticInitWirkstoffPflicht;
    function CheckUnterauftrag(aAnalyseNr: Integer): Boolean;
    class function StaticCheckUnterauftrag(const aConnectionString: string; aAnalyseNr: Integer): Boolean; static;
    property AnalysenListe: TAnalysenListe read fAnalysenListe write fAnalysenListe;
  end;


implementation

uses
  Calls, Typen, Sonstig, uPreis, uInfoTextManager;


{
************************************************************************************************************************************************************************************************************************************************* TAnalysenManager *************************************************************************************************************************************************************************************************************************************************
}
constructor TAnalysenManager.Create;
begin
  inherited Create;
  fAnalysenListe := TAnalysenListe.Create();
end;

destructor TAnalysenManager.Destroy;
begin
  FreeAndNil(fAnalysenListe);
  inherited Destroy;
end;

function TAnalysenManager.CheckUnterauftrag(aAnalyseNr: Integer): Boolean;
begin
  // MS 09.02.2021
  // { TODO : Analyse-Nr. muss hinterlegt werden }
  result := (aAnalyseNr <> 10177000);
end;

procedure TAnalysenManager.FuelleAnalysenListeAusLadis(aNurAktiveAnalysen: Boolean = true);
var
  mSatzNr,mNr : integer;
  mFound : boolean;
  mLadisAnalyse : AnalyseType;
  mAnalyse : TAnalyse;
  mProgressbarData : TProgressbarHelper;
begin
  AnalysenListe.clear;
  AnalyseVz.FirstInt(mNr, mSatzNr, mFound);
  mProgressbarData := TProgressbarHelper.Create(Integer(Self));
  try
    mProgressbarData.Info := 'Lade Analysen';
    mProgressbarData.Max := AnalyseVz.Anzahl;
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    Application.ProcessMessages;
    while mFound do
    begin
      LoadAnalyseart(mSatzNr,mLadisAnalyse);

      if not aNurAktiveAnalysen
      or (mLadisAnalyse.Deaktiviert <> 1) then
        AnalysenListe.Add(TAnalyse.Create(mLadisAnalyse,mSatzNr));

      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));
      Application.ProcessMessages;
      AnalyseVz.NextInt(mNr, mSatzNr, mFound);
    end;// while
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
    Application.ProcessMessages;
  finally
    mProgressbarData.Free;
  end;
end;

procedure TAnalysenManager.InitPreisKat4;
var
  I: Integer;
  mLadisAnalyse : AnalyseType;
  mAnalyse : TAnalyse;
begin
  // Parameter "False" -> Auch nicht aktive laden
  FuelleAnalysenListeAusLadis(false);
  for I := 0 to AnalysenListe.Count-1 do begin
    mAnalyse := AnalysenListe[i];
    mLadisAnalyse := mAnalyse.LadisAnalyse;
//    mLadisAnalyse.VkPreis[Integer(TPreisKategorie02.pkago02PreisKat4)] := mLadisAnalyse.VkPreis[Integer(TPreisKategorie02.pkago02SonderPreis)];
    mLadisAnalyse.VkPreis[Integer(TPreisKategorie02.pkago02PreisKat2)] := mLadisAnalyse.VkPreis[Integer(TPreisKategorie02.pkago02VkPreis)];
    mAnalyse.LadisAnalyse := mLadisAnalyse;
    mAnalyse.SaveAnalyseArt;
  end; //for
end;

procedure TAnalysenManager.InitWirkstoffPflicht;
var
  I: Integer;
  mLadisAnalyse : AnalyseType;
  mAnalyse : TAnalyse;
begin
  // Parameter "False" -> Auch nicht aktive laden
  FuelleAnalysenListeAusLadis(false);
  for I := 0 to AnalysenListe.Count-1 do begin
    mAnalyse := AnalysenListe[i];
    mLadisAnalyse := mAnalyse.LadisAnalyse;
    mLadisAnalyse.WS_Pflicht := false;
    mAnalyse.LadisAnalyse := mLadisAnalyse;
    mAnalyse.SaveAnalyseArt;
  end; //for
end;

class function TAnalysenManager.StaticCheckUnterauftrag(const aConnectionString: string; aAnalyseNr: Integer): Boolean;
var
  mAnalysenManager: TAnalysenManager;
begin
  // MS 09.02.2021
  // { TODO : Noch nicht fertig }
  // aConnectionString wird nicht verwendet
  mAnalysenManager := TAnalysenManager.Create();
  try
    result := mAnalysenManager.CheckUnterauftrag(aAnalyseNr);
  finally
    mAnalysenManager.Free;
  end;
end;

class procedure TAnalysenManager.StaticInitPreisKat4;
var
  mAnalysenManager: TAnalysenManager;
begin
  mAnalysenManager := TAnalysenManager.Create();
  try
    mAnalysenManager.InitPreisKat4;
  finally
    mAnalysenManager.Free;
  end;
end;

class procedure TAnalysenManager.StaticInitWirkstoffPflicht;
var
  mAnalysenManager: TAnalysenManager;
begin
  mAnalysenManager := TAnalysenManager.Create();
  try
    mAnalysenManager.InitWirkstoffPflicht;
  finally
    mAnalysenManager.Free;
  end;
end;



end.
