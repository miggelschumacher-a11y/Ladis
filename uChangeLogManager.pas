unit uChangeLogManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  dChangeLog, Typen, Data.DB;

type
  TCheckLadis = procedure (var aNeu; aDatum: TDateTime) of object;
  IChangeLog = interface(IInterface)
    procedure CheckChanges(aAktuelleDaten: TDataset; var aAktuelleLadisDaten);
  end;

  TChangeLogManager = class abstract(TInterfacedObject)
  private
    fChangeLogData: TChangeLogData;
    fOnCheckLadis: TCheckLadis;
  protected
    fChangeHistoryKategorie01: TChangeHistoryKategorie01;
    property OnCheckLadis: TCheckLadis read fOnCheckLadis write fOnCheckLadis;
  public
    constructor Create(aChangeHistoryKategorie01: TChangeHistoryKategorie01);
    destructor Destroy; override;
    procedure CheckChanges(aAktuelleDaten: TDataset; var aAktuelleLadisDaten);
    procedure CheckDB(aAktuelleDaten: TDataset; aDatum: TDateTime); overload;
    function NeuerEintrag(aAngelegtAm: TDateTime; aKategorie01: TChangeHistoryKategorie01; const aGeaendertVon: string; const aNewValue, aOldValue: Variant; const aInfo: string): Integer;
    property ChangeLogData: TChangeLogData read fChangeLogData;
  end;


implementation

uses
  Calls;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TChangeLogManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TChangeLogManager.Create(aChangeHistoryKategorie01: TChangeHistoryKategorie01);
begin
  inherited Create;
  fChangeLogData := TChangeLogData.Create(nil);
  fChangeHistoryKategorie01 := aChangeHistoryKategorie01;
end;

destructor TChangeLogManager.Destroy;
begin
  FreeAndNil(fChangeLogData);
  inherited Destroy;
end;

procedure TChangeLogManager.CheckChanges(aAktuelleDaten: TDataset; var aAktuelleLadisDaten);
var
  mDatum: TDateTime;
begin
  mDatum := now;
  CheckDB(aAktuelleDaten, mDatum);

  if Assigned(OnCheckLadis)
  then OnCheckLadis(aAktuelleLadisDaten, mDatum);
end;

procedure TChangeLogManager.CheckDB(aAktuelleDaten: TDataset; aDatum: TDateTime);
var
  I: Integer;
  mOrigField: TField;
  mAktuellField: TField;
begin
  for I := 0 to ChangeLogData.cdsCmp.FieldCount- 1
  do begin
    mOrigField := ChangeLogData.cdsCmp.FieldList[i];
    mAktuellField := aAktuelleDaten.FindField(mOrigField.FieldName);

    if(not Assigned(mAktuellField)
    or (mOrigField.DataType = TFieldType.ftAutoInc)
    or (mAktuellField.DataType = TFieldType.ftAutoInc))
    then Continue;

    if(mOrigField.Value <> mAktuellField.Value)
    then NeuerEintrag( aDatum // AngelegtAm
                      ,TChangeHistoryKategorie01.chkKunde // Kategorie01
                      ,Calls.ZugriffKomplettName // aGeaendertVon
                      ,mAktuellField.Value // NewValue
                      ,mOrigField.Value // OldValue
                      ,'DB-Feld: ' + mOrigField.FieldName // info
                      );
  end;//for
end;

function TChangeLogManager.NeuerEintrag(aAngelegtAm: TDateTime; aKategorie01: TChangeHistoryKategorie01; const aGeaendertVon: string; const aNewValue, aOldValue: Variant; const aInfo: string): Integer;
begin
  result := fChangeLogData.IU_Hist( aAngelegtAm
                                    ,aKategorie01
                                    ,aInfo
                                    ,aGeaendertVon
                                    ,aOldValue
                                    ,aNewValue);
end;



end.
