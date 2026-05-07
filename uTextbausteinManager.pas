unit uTextbausteinManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls,
  System.Generics.Collections, Data.DB, Data.Win.ADODB, dTextbaustein;

type
  TTextbausteinManager = class(TInterfacedObject)
  private
    fTextbausteinDB: TTextbausteinDB;
  public
    constructor Create;
    destructor Destroy; override;
  end;


implementation

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TTextbausteinManager *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TTextbausteinManager.Create;
begin
  inherited Create;
  fTextbausteinDB := TTextbausteinDB.Create(nil);
end;

destructor TTextbausteinManager.Destroy;
begin
  FreeAndNil(fTextbausteinDB);
  inherited Destroy;
end;




end.
