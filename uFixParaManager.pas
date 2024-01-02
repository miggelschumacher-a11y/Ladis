unit uFixParaManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uFixPara;

type
  TFixParaManager = class(TObject)
  private
    fFixParaList: TFixParaList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure FuelleFixParaListeAusLadis(aNurAktivePara: Boolean = true);
    procedure InitPreis2;
    class procedure StaticInitPreis2;
    property FixParaList: TFixParaList read fFixParaList;
  end;


implementation

uses Typen, uInfoTextManager;

{
************************************************************************************************************************************************************************************************************************************************* TFixParaManager **************************************************************************************************************************************************************************************************************************************************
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

procedure TFixParaManager.FuelleFixParaListeAusLadis(aNurAktivePara: Boolean = true);
var
  mListenNr,mSatzNr : integer;
  mFound : boolean;
  mLadisParaFix : ParaFixType;
  mFixPara : TFixPara;
  mFixParaFile : TFileStream;
  mProgressbarData : TProgressbarHelper;
begin
  FixParaList.clear;
  mProgressbarData := TProgressbarHelper.Create(Integer(Self));
  try
    mProgressbarData.Info := 'Lade Fixpara';
    mProgressbarData.Max := 99;
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    for mListenNr := 1 to 99 do begin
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
               )then
              FixParaList.Add(mFixPara);
            SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));
          end;// for
        end; //if
      finally
        FreeAndNil(mFixParaFile);
      end;
    end; //for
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
  FuelleFixParaListeAusLadis(false);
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



end.
