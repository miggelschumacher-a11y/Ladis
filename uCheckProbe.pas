unit uCheckProbe;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults;

type
  TCheckProbe = class(TInterfacedObject)
  private
    fMvzDatei: string;
    fPI: Int64;
    fSatzNr: Integer;
  public
    function Copy: TCheckProbe;
    property MvzDatei: string read fMvzDatei write fMvzDatei;
    property PI: Int64 read fPI write fPI;
    property SatzNr: Integer read fSatzNr write fSatzNr;
  end;

  TCheckProbeList = class(TObjectList<TCheckProbe>)
  public
    type
      TSortPI = class(TComparer<TCheckProbe>)
        function Compare(const aCheckProbe1 , aCheckProbe2 : TCheckProbe): Integer; override;
      end;

      TSortPiSatzNrDatei = class(TComparer<TCheckProbe>)
        function Compare(const aCheckProbe1 , aCheckProbe2 : TCheckProbe): Integer; override;
      end;

    function Find(aPI: int64; aSatzNr: integer; const aDatei: string; aIsSorted: Boolean = false): Boolean;
    procedure ExtractPItoList(aPI: int64; aProbenListe: TCheckProbeList);
  end;


implementation

{
*************************************************************************************************************************************************************************************************************************************************** TCheckProbe ****************************************************************************************************************************************************************************************************************************************************
}
function TCheckProbe.Copy: TCheckProbe;
begin
  result := TCheckProbe.Create;
  result.PI := self.PI;
  result.SatzNr := self.SatzNr;
  result.MvzDatei := self.MvzDatei;
end;

{
************************************************************************************************************************************************************************************************************************************************* TCheckProbeList **************************************************************************************************************************************************************************************************************************************************
}
procedure TCheckProbeList.ExtractPItoList(aPI: int64; aProbenListe: TCheckProbeList);
var
  I: Integer;
begin
  aProbenListe.clear;
  for I := 0 to Count-1 do
  begin
    if(items[i].Pi = aPi)then
    begin
      aProbenListe.Add(items[i].Copy);
    end;
  end;
end;

function TCheckProbeList.Find(aPI: int64; aSatzNr: integer; const aDatei: string; aIsSorted: Boolean = false): Boolean;
var
  mSuchCheckProbe : TCheckProbe;
  i : integer;
begin
  i := -1;
  mSuchCheckProbe := TCheckProbe.Create;
  try
    if not aIsSorted then
      Sort(TCheckProbeList.TSortPiSatzNrDatei.Create);

    mSuchCheckProbe.PI := aPI;
    mSuchCheckProbe.SatzNr := aSatzNr;
    mSuchCheckProbe.MvzDatei := aDatei;
    result := self.BinarySearch(mSuchCheckProbe, i, TCheckProbeList.TSortPiSatzNrDatei.Create);
  finally
    mSuchCheckProbe.Free;
  end;
end;

{
********************************************************************************************************************************************************************************************************************************************* TCheckProbeList.TSortPI **********************************************************************************************************************************************************************************************************************************************
}
function TCheckProbeList.TSortPI.Compare(const aCheckProbe1 , aCheckProbe2 : TCheckProbe): Integer;
begin
  result := aCheckProbe1.PI - aCheckProbe2.PI;
end;

{
**************************************************************************************************************************************************************************************************************************************** TCheckProbeList.TSortPiSatzNrDatei ****************************************************************************************************************************************************************************************************************************************
}
function TCheckProbeList.TSortPiSatzNrDatei.Compare(const aCheckProbe1 , aCheckProbe2 : TCheckProbe): Integer;
begin
  result := aCheckProbe1.PI - aCheckProbe2.PI;
  if (result = 0) then
  begin
    result := aCheckProbe1.SatzNr - aCheckProbe2.SatzNr;
    if (result = 0) then
      result := CompareStr(aCheckProbe1.MvzDatei,aCheckProbe2.MvzDatei);
  end;
end;



{ TCheckProbeList.TSortPI }

{ TCheckProbeList.TSortPiSatzNr }

end.
