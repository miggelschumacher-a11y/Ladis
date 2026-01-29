unit uFixParaManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uFixPara;

type
  TLoadInfoFn = reference to procedure;

  TFixParaManager = class(TObject)
  private
    fFixParaList: TFixParaList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure FuelleFixParaListeAusLadisMitInfo(aNurAktivePara: Boolean = true);
    procedure FuelleFixParaListeAusLadis(aLoadInfoFn: TLoadInfoFn; aNurAktivePara: Boolean = true);
    procedure InitPreis2;
    class procedure StaticInitPreis2;
    property FixParaList: TFixParaList read fFixParaList write fFixParaList;
  end;

var
  gFixParaManager: TFixParaManager;

implementation

uses Typen, uInfoTextManager;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TFixParaManager ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TFixParaManager.Create;
begin
  inherited Create;
  fFixParaList := TFixParaList.Create();
end;

destructor TFixParaManager.Destroy;
begin
  FreeAndNil(fFixParaList);
  inherited Destroy;
end;

procedure TFixParaManager.FuelleFixParaListeAusLadis(aLoadInfoFn: TLoadInfoFn; aNurAktivePara: Boolean = true);
var
  mListenNr,mSatzNr : integer;
  mFound : boolean;
  mLadisParaFix : ParaFixType;
  mFixPara : TFixPara;
  mFixParaFile : TFileStream;
begin
  FixParaList.clear;
  for mListenNr := 1 to 99 do
  begin
    mFixParaFile := TFixPara.StaticOpenListFile(mListenNr);
    try
      if Assigned(mFixParaFile) then begin
        for mSatzNr := 0 to (mFixParaFile.Size div Sizeof(mLadisParaFix))-1 do begin
          mFixPara := TFixPara.StaticLoadParaFix(mListenNr, mSatzNr);

          if Assigned(mFixPara)
          and not aNurAktivePara
          or (mFixPara.LadisParaFix.deaktiviert = 0)
          and (
                 (Trim(mFixPara.LadisParaFix.TextD) <> '')
               or(Trim(mFixPara.LadisParaFix.TextE) <> '')
             )
          then FixParaList.Add(mFixPara);

          if Assigned(aLoadInfoFn)
          then aLoadInfoFn;
        end;// for
      end; //if
    finally
      FreeAndNil(mFixParaFile);
    end;
  end; //for
end;

procedure TFixParaManager.FuelleFixParaListeAusLadisMitInfo(aNurAktivePara: Boolean = true);
var
  mProgressbarData : TProgressbarHelper;
begin
  mProgressbarData := TProgressbarHelper.Create(Integer(Self));
  try
    mProgressbarData.Info := 'Lade Fixpara';
    mProgressbarData.Max := 99;
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    FuelleFixParaListeAusLadis(procedure
                               begin
                                 SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));
                               end,
                               aNurAktivePara);
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
  finally
    mProgressbarData.Free;
  end;
end;

procedure TFixParaManager.InitPreis2;
var
  I: Integer;
  mFixPara : TFixPara;
  mLadisFixPara : ParaFixType;
begin
  FuelleFixParaListeAusLadisMitInfo(false);
  for I := 0 to FixParaList.Count-1 do begin
    mFixPara := FixParaList[i] as TFixPara;
    mLadisFixPara := mFixPara.LadisParaFix;
    mLadisFixPara.Preis2 := mLadisFixPara.Preis;
    mFixPara.LadisParaFix := mLadisFixPara;
    mFixPara.SaveParaFix;
  end;// for
end;

class procedure TFixParaManager.StaticInitPreis2;
var
  mFixParaManager: TFixParaManager;
begin
  mFixParaManager := TFixParaManager.Create();
  try
    mFixParaManager.InitPreis2;
  finally
    mFixParaManager.Free;
  end;
end;

initialization
  gFixParaManager:= TFixParaManager.Create;

finalization
  gFixParaManager.Free;

end.
