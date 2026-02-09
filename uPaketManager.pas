unit uPaketManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uPaket;

type
  TPaketManager = class(TObject)
  private
    fPaketList: TPaketExList<TPaketEx>;
  public
    constructor Create;
    destructor Destroy; override;
    procedure FuellePaketListeAusLadis(aNurAktivePakete: Boolean = true);
    procedure InitPreisKat4;
    class procedure StaticInitPreisKat4;
    property PaketList: TPaketExList<TPaketEx> read fPaketList;
  end;


implementation


uses Typen, Sonstig, Calls, uPreis, uInfoTextManager;

{
************************************************************************************************************************************************************************************************************************************************** TPaketManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TPaketManager.Create;
begin
  inherited Create;
  fPaketList := TPaketExList<TPaketEx>.Create();
end;

destructor TPaketManager.Destroy;
begin
  FreeAndNil(fPaketList);
  inherited Destroy;
end;

procedure TPaketManager.FuellePaketListeAusLadis(aNurAktivePakete: Boolean = true);
var
  mSatzNr,mNr : integer;
  mFound : boolean;
  mLadisPaket : PaketType;
  mPaket : TPaketEx;
  mProgressbarData : TProgressbarHelper;
begin
  PaketList.clear;
  PaketVz.FirstInt(mNr, mSatzNr, mFound);
  mProgressbarData := TProgressbarHelper.Create(Integer(Self));
  try
    mProgressbarData.Info := 'Lade Pakete';
    mProgressbarData.Max := PaketVz.Anzahl;
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));
    Application.ProcessMessages;
    while mFound do
    begin
      LoadPaket(mSatzNr,mLadisPaket);

      if not aNurAktivePakete
      or Boolean(mLadisPaket.Aktiv) then
        PaketList.Add(TPaketEx.CreatePaket(mLadisPaket,mSatzNr));

      SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));
      Application.ProcessMessages;
      PaketVz.NextInt(mNr, mSatzNr, mFound);
    end;// while
    SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
    Application.ProcessMessages;
  finally
    mProgressbarData.Free;
  end;
end;

procedure TPaketManager.InitPreisKat4;
var
  I: Integer;
  mLadisPaket : PaketType;
  mPaket : TPaketEx;
begin
  // Parameter "false" -> Auch nicht aktive Pakete laden
  FuellePaketListeAusLadis(false);
  for I := 0 to PaketList.Count-1 do begin
    mPaket := PaketList[i];
    mLadisPaket := mPaket.LadisPaket;
//    mLadisPaket.VkPreis[Integer(TPreisKategorie02.pkago02PreisKat4)] := mLadisPaket.VkPreis[Integer(TPreisKategorie02.pkago02SonderPreis)];
    mLadisPaket.VkPreis[Integer(TPreisKategorie02.pkago02PreisKat2)] := mLadisPaket.VkPreis[Integer(TPreisKategorie02.pkago02VkPreis)];
    mPaket.LadisPaket := mLadisPaket;
    mPaket.SavePaket;
  end; // for
end;

class procedure TPaketManager.StaticInitPreisKat4;
var
  mPaketManager: TPaketManager;
begin
  mPaketManager := TPaketManager.Create();
  try
    mPaketManager.InitPreisKat4;
  finally
    mPaketManager.Free;
  end;
end;



end.
