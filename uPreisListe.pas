unit uPreisListe;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uPreis, uAnalysenPreis, uPaketPreis,uModulPreis,uFixPara, uFixParaPreis,
  System.Generics.Collections, System.Generics.Defaults ;

type
  TPreisListe = class(TList<IPreis>)
  private
    function ErzeugeAnalysenPreis(aNummer: Integer; const aBezeichnung: string; aLadisSatzNr: Integer): IModulPreis;
    function ErzeugePaketPreis(aNummer: Integer; const aBezeichnung: string; aLadisSatzNr: Integer): IModulPreis;
    function ExtractPreisListe(aKategorie01: TPreisKategorie01; aIsSorted: Boolean = false): TPreisListe;
  public
    type
      TSortByKategorie01 = class(TComparer<IPreis>)
      public
        function Compare(const aPreis1 , aPreis2 : IPreis): Integer; override;
      end;

      TSortByKey = class(TComparer<IPreis>)
      public
        function Compare(const aPreis1 , aPreis2 : IPreis): Integer; override;
      end;

      TSortBySatzNr = class(TComparer<IPreis>)
      public
        function Compare(const aPreis1 , aPreis2 : IPreis): Integer; override;
      end;

    procedure ExtraktAnalysenPreise(aAnalysenPreise: TList<IModulPreis>);
    procedure ExtraktPreise(aPreise: TList<IModulPreis>; aKategorie01: TPreisKategorie01; aErzeugePreisPrc: TErzeugeModulPreis);
    procedure ExtraktPaketPreise(aPaketPreise: TList<IModulPreis>);
    procedure ExtraktFixParaPreise(aParaFixPreise: TFixParaPreisListe);
  end;


implementation



{
*************************************************************************************************************************************************************************************************************************************************** TPreisListe ****************************************************************************************************************************************************************************************************************************************************
}
function TPreisListe.ErzeugeAnalysenPreis(aNummer: Integer; const aBezeichnung: string; aLadisSatzNr: Integer): IModulPreis;
begin
  result := TAnalysenPreis.Create(aNummer,aBezeichnung, aLadisSatzNr);
end;

function TPreisListe.ErzeugePaketPreis(aNummer: Integer; const aBezeichnung: string; aLadisSatzNr: Integer): IModulPreis;
begin
  result := TPaketPreis.Create(aNummer,aBezeichnung, aLadisSatzNr);
end;

function TPreisListe.ExtractPreisListe(aKategorie01: TPreisKategorie01; aIsSorted: Boolean = false): TPreisListe;
var
  mSuchPreis : TPreis;
  mPreis : IPreis;
  mErsterIndex : integer;
  i : integer;
  mSortByKategorie01 : TSortByKategorie01;
begin
  result := nil;
  mSortByKategorie01 := TSortByKategorie01.Create;
  mSuchPreis := TPreis.Create(aKategorie01,TPreisKategorie02.pkago02Ohne);
  try
    if not aIsSorted then
      Sort(mSortByKategorie01);

    if self.BinarySearch(mSuchPreis, mErsterIndex, mSortByKategorie01) then
    begin
      result := TPreisListe.Create;
      for I := mErsterIndex to Count-1 do
      begin
        mPreis := IPreis(self.Items[i]);
        if(mPreis.Kategorie01 <> aKategorie01)then
          break;

        if(self.Items[i] is TFixParaPreis)then
          result.Add(TFixParaPreis(mPreis).Copy)
        else
          result.Add(mPreis.Copy);
      end;
    end;
  finally
    FreeAndNil(mSortByKategorie01);
    FreeAndNil(mSuchPreis);
  end;
end;

procedure TPreisListe.ExtraktAnalysenPreise(aAnalysenPreise: TList<IModulPreis>);
begin
  ExtraktPreise(aAnalysenPreise,TPreisKategorie01.pkago01Analyse,ErzeugeAnalysenPreis);
end;

procedure TPreisListe.ExtraktFixParaPreise(aParaFixPreise: TFixParaPreisListe);
var
  mTmpPreisListe : TPreisListe;
  mSortByKategorie01 : TSortByKategorie01;
  I: Integer;
begin
  aParaFixPreise.Clear;

  mSortByKategorie01 := TSortByKategorie01.Create;
  try
    Sort(mSortByKategorie01);
  finally
    mSortByKategorie01.Free;
  end;

  mTmpPreisListe := ExtractPreisListe(TPreisKategorie01.pkago01Fix,true);
  try
    for I := 0 to mTmpPreisListe.count-1 do begin
      aParaFixPreise.Add(TFixParaPreis(mTmpPreisListe[i]).Copy);
    end;//for
  finally
    FreeAndNil(mTmpPreisListe);
  end;
end;

procedure TPreisListe.ExtraktPaketPreise(aPaketPreise: TList<IModulPreis>);
begin
  ExtraktPreise(aPaketPreise,TPreisKategorie01.pkago01Paket,ErzeugePaketPreis);
end;

procedure TPreisListe.ExtraktPreise(aPreise: TList<IModulPreis>; aKategorie01: TPreisKategorie01; aErzeugePreisPrc: TErzeugeModulPreis);
var
  mTmpPreisListe : TPreisListe;
  mPreis : IPreis;
  mModulPreis : IModulPreis;
  I: Integer;
  mAktuellerKey : string;
  mNummer : integer;
  mSortByKey : TSortByKey;
begin
  mPreis := nil;
  aPreise.Clear;
  mTmpPreisListe := ExtractPreisListe(aKategorie01);
  mSortByKey := TSortByKey.Create;
  try
    mTmpPreisListe.Sort(mSortByKey);
    mAktuellerKey := '';
    for I := 0 to mTmpPreisListe.Count-1 do
    begin
      mPreis := mTmpPreisListe[i];
      if (mAktuellerKey <> Trim(mPreis.Key))then
      begin
        TryStrToInt(mPreis.Key,mNummer);
        mModulPreis := aErzeugePreisPrc(mNummer,mPreis.Bezeichnung, mPreis.LadisSatzNr);
        aPreise.Add(mModulPreis);
      end;
      mAktuellerKey := Trim(mPreis.Key);
      mModulPreis.SetPreis(mPreis);
    end;
  finally
    FreeAndNil(mTmpPreisListe);
    FreeAndNil(mSortByKey);
  end;
end;

{
****************************************************************************************************************************************************************************************************************************************** TPreisListe.TSortByKategorie01 ******************************************************************************************************************************************************************************************************************************************
}
function TPreisListe.TSortByKategorie01.Compare(const aPreis1 , aPreis2 : IPreis): Integer;
begin
  result := Integer(aPreis1.Kategorie01) - Integer(aPreis2.Kategorie01);
end;

{
********************************************************************************************************************************************************************************************************************************************** TPreisListe.TSortByKey **********************************************************************************************************************************************************************************************************************************************
}
function TPreisListe.TSortByKey.Compare(const aPreis1 , aPreis2 : IPreis): Integer;
begin
  result := CompareStr(aPreis1.Key, aPreis2.Key);
end;

{
******************************************************************************************************************************************************************************************************************************************** TPreisListe.TSortBySatzNr *********************************************************************************************************************************************************************************************************************************************
}
function TPreisListe.TSortBySatzNr.Compare(const aPreis1 , aPreis2 : IPreis): Integer;
begin
  result := aPreis1.LadisSatzNr - aPreis2.LadisSatzNr;
end;



end.
