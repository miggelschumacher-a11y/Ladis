unit uArtikelManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uArtikel;

type
  TArtikelManager = class(TInterfacedObject)
  private
    fArtikelListe: TArtikelListe;
    fConString: string;
  public
    constructor Create(const aConString: string);
    destructor Destroy; override;
    {{
    In Lafaktu/Ladis werden die Artikel in der Lagertabelle verwaltet.
    Diese befindet sich in '..\Lafaktu\Lager'!
    }
    procedure LadeLafaktuArtikel(aWithMessage: Boolean = false);
    property ArtikelListe: TArtikelListe read fArtikelListe;
  end;


implementation


uses Typen, uInfoTextManager, Calls, Sonstig;
{
************************************************************************************************************************************************************************************************************************************************* TArtikelManager **************************************************************************************************************************************************************************************************************************************************
}
constructor TArtikelManager.Create(const aConString: string);
begin
  inherited Create;
  fArtikelListe := TArtikelListe.Create();
  fConString := aConString;
end;

destructor TArtikelManager.Destroy;
begin
  FreeAndNil(fArtikelListe);
  inherited Destroy;
end;

{{
In Lafaktu/Ladis werden die Artikel in der Lagertabelle verwaltet.
Diese befindet sich in '..\Lafaktu\Lager'!
}
procedure TArtikelManager.LadeLafaktuArtikel(aWithMessage: Boolean = false);
var
  mSatzNr,mNr : integer;
  mFound : boolean;
  mArtikel : TArtikel;
  mLafafaktuArtikel : ArtikelType;
  mProgressbarData : TProgressbarHelper;
begin
  mProgressbarData := nil;
  mSatzNr := 0;
  ArtikelListe.clear;
  LagerNrVz.FirstInt(mNr, mSatzNr, mFound);

  if(aWithMessage)
  then begin
    mProgressbarData := TProgressbarHelper.Create(Integer(Self));
    mProgressbarData.Info := 'Lade Artikel';
    mProgressbarData.Max := AnalyseVz.Anzahl;
  end;//if

  try
    if(aWithMessage)
    then SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaStart),Integer(mProgressbarData));

    while mFound do
    begin
      LoadLager(mSatzNr,mLafafaktuArtikel);
      mArtikel := TArtikel.Create;
      mArtikel.LafaktuArtikel := mLafafaktuArtikel;
      ArtikelListe.Add(mArtikel);

      if(aWithMessage)
      then SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaProgress),Integer(mProgressbarData));

      LagerNrVz.NextInt(mNr, mSatzNr, mFound);
    end;// while

    if(aWithMessage)
    then SendMessage(Application.MainFormHandle,cOnProgressbar,Integer(TProgressbarAction.pbaEnd),Integer(mProgressbarData));
  finally
    if Assigned(mProgressbarData)
    then mProgressbarData.Free;
  end;
end;



end.
