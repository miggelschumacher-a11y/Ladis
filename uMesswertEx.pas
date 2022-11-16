unit uMesswertEx;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, Typen, uBasisList;


//const
//  cMesswertNullMaxWert: integer = -99999;
//  cMesswertNullDigit: integer = -1;

type
  TMesswertEx = class(TInterfacedObject)
  private
    fDB_ID: Integer;
    fMesswertZeileNr: Integer;
    fPI: Int64;
    fUlfd: Integer;
    fDigits: Integer;
    fMaxWert: Double;
    class function StaticGetDigitNull: Integer; static;
    class function StaticGetMaxWertNull: Integer; static;
  public
    constructor Create(aPI: int64; aUlfd, aMesswertZeileNr: Integer; aMaxWert: Double; aDigits: Integer; aDB_ID: Integer = 0);
    property DB_ID: Integer read fDB_ID write fDB_ID;
    property MesswertZeileNr: Integer read fMesswertZeileNr write fMesswertZeileNr;
    property PI: Int64 read fPI write fPI;
    property Ulfd: Integer read fUlfd write fUlfd;
    property MaxWert: Double read fMaxWert write fMaxWert;
    property Digits: Integer read fDigits write fDigits;
    class property StaticMaxWertNull: Integer read StaticGetMaxWertNull;
    class property StaticDigitNull: Integer read StaticGetDigitNull;
  end;

  TMesswertExListe = class(TBasisList<TMesswertEx>)
  public
    type
      TSortOrigin = class(TComparer<TMesswertEx>)
        function Compare(const aMesswertEx1, aMesswertEx2: TMesswertEx): Integer; override;
      end;

    function Find(aPI: Int64; aUlfd, aMesswertZeileNr: Integer; aFindList: TMesswertExListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    procedure SortPI_Ulfd_Messwertzeile;
    function AddOrUpdate(aPI: int64; aUlfd, aMesswertZeileNr: Integer; aMaxWert: Double; aDigits: Integer; aDB_ID: Integer = 0): TMesswertEx;
  end;



implementation


uses uException;

{
*************************************************************************************************************************************************************************************************************************************************** TMesswertEx ****************************************************************************************************************************************************************************************************************************************************
}
constructor TMesswertEx.Create(aPI: int64; aUlfd, aMesswertZeileNr: Integer; aMaxWert: Double; aDigits: Integer; aDB_ID: Integer = 0);
begin
  inherited Create;
  fPI := aPI;
  fUlfd := aUlfd;
  fMesswertZeileNr := aMesswertZeileNr;
  fMaxWert := aMaxWert;
  fDB_ID := aDB_ID;
  fDigits := aDigits;
end;

class function TMesswertEx.StaticGetDigitNull: Integer;
begin
  result := -1;
end;

class function TMesswertEx.StaticGetMaxWertNull: Integer;
begin
  result := -99999;
end;

{
************************************************************************************************************************************************************************************************************************************************* TMesswertExListe *************************************************************************************************************************************************************************************************************************************************
}
function TMesswertExListe.AddOrUpdate(aPI: int64; aUlfd, aMesswertZeileNr: Integer; aMaxWert: Double; aDigits: Integer; aDB_ID: Integer = 0): TMesswertEx;
var
  mFindList: TMesswertExListe;
begin
  mFindList := TMesswertExListe.Create();
  try
    if self.Find(aPI, aUlfd, aMesswertZeileNr, mFindList)
    then begin
      if(mFindList.count > 1)
      then raise ELadisException.CreateFmt('TMesswertExListe.AddOrUpdate -> mFindList.count (%d) darf nur ein Element haben!',[mFindList.count]);

      mFindList.First.MaxWert := aMaxWert;
      mFindList.First.Digits := aDigits;
      result := mFindList.First;
    end
    else begin
      result := TMesswertEx.Create(aPI, aUlfd, aMesswertZeileNr, aMaxWert, aDigits, aDB_ID);
      Add(result);
    end;
  finally
    mFindList.Free;
  end;
end;

function TMesswertExListe.Find(aPI: Int64; aUlfd, aMesswertZeileNr: Integer; aFindList: TMesswertExListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mMesswertEx: TMesswertEx;
begin
  mMesswertEx := TMesswertEx.Create(aPI,
                                    aUlfd,
                                    aMesswertZeileNr,
                                    0, // MaxWert
                                    0 // Digits
                                    );
  try
    result := inherited Find(mMesswertEx, aFindList, TMesswertExListe.TSortOrigin.Create, aSorted, aStartIndex);
  finally
    mMesswertEx.Free;
  end;
end;

procedure TMesswertExListe.SortPI_Ulfd_Messwertzeile;
begin
  Sort(TMesswertExListe.TSortOrigin.Create);
end;

{
******************************************************************************************************************************************************************************************************************************************* TMesswertExListe.TSortOrigin *******************************************************************************************************************************************************************************************************************************************
}
function TMesswertExListe.TSortOrigin.Compare(const aMesswertEx1, aMesswertEx2: TMesswertEx): Integer;
begin
  result := (aMesswertEx1.PI - aMesswertEx2.PI);
  if( result = 0)
  then begin
    result := (aMesswertEx1.Ulfd - aMesswertEx2.Ulfd);
    if( result = 0)
    then result := (aMesswertEx1.MesswertZeileNr - aMesswertEx2.MesswertZeileNr);
  end;
end;


end.
