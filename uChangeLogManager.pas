unit uChangeLogManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  dChangeLog, Typen, Data.DB, Rtti;

type
  TArrayVal = Array of TValue;
  TCheckLadis = procedure (var aNeu; aDatum: TDateTime) of object;
  IChangeLog = interface(IInterface)
    procedure CheckChanges(aAktuelleDaten: TDataset; var aAktuelleLadisDaten);
  end;

  TChangeLogManager = class abstract(TInterfacedObject)
  private
    fChangeLogData: TChangeLogData;
    fOnCheckLadis: TCheckLadis;
  protected
    fChangeHistoryKategorie01: TChangeLogKategorie01;
    {{
    Kann verschiedenen Werte enthalten.
    Z.B Kundennummer
    }
    fChangeHistoryKategorie02: Variant;
    procedure CheckRttiField(aRttiField: TRttiField; var aAktuelleDaten, aOrigDaten; aDatum: TDateTime; const aInfoPrefix: string);
    property OnCheckLadis: TCheckLadis read fOnCheckLadis write fOnCheckLadis;
  public
    constructor Create(aChangeHistoryKategorie01: TChangeLogKategorie01; const aChangeHistoryKategorie02: Variant);
    destructor Destroy; override;
    procedure CheckChanges(aAktuelleDaten: TDataset; var aAktuelleLadisDaten);
    procedure CheckDB(aAktuelleDaten: TDataset; aDatum: TDateTime); overload;
    function NeuerEintrag(aAngelegtAm: TDateTime; aKategorie01: TChangeLogKategorie01; aKategorie02: Variant; const aGeaendertVon: string; const aNewValue, aOldValue: Variant; const aInfo, aFeld: string; aStrukturTyp: TChangeLogStruktur): Integer;
    property ChangeLogData: TChangeLogData read fChangeLogData;
  end;


implementation

uses
  Sonstig,Calls;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TChangeLogManager ***********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TChangeLogManager.Create(aChangeHistoryKategorie01: TChangeLogKategorie01; const aChangeHistoryKategorie02: Variant);
begin
  inherited Create;
  fChangeLogData := TChangeLogData.Create(nil);
  fChangeHistoryKategorie01 := aChangeHistoryKategorie01;
  fChangeHistoryKategorie02 := aChangeHistoryKategorie02;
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
                      ,fChangeHistoryKategorie01
                      ,fChangeHistoryKategorie02
                      ,Calls.ZugriffKomplettName // aGeaendertVon
                      ,mAktuellField.Value // NewValue
                      ,mOrigField.Value // OldValue
                      ,'DB-Feld: ' + mOrigField.FieldName // info
                      ,mOrigField.FieldName
                      ,TChangeLogStruktur.lstDB
                      );
  end;//for
end;

procedure TChangeLogManager.CheckRttiField(aRttiField: TRttiField; var aAktuelleDaten, aOrigDaten; aDatum: TDateTime; const aInfoPrefix: string);
var
  mNewValue,
  mOldValue: string;
  mVal: TValue;
  mArrayVal: TArrayVal;
  I: Integer;
  mHasChanged: Boolean;
begin
  mHasChanged := false;
  mNewValue := '';
  mOldValue := '';
  FillChar(mArrayVal,SizeOf(mArrayVal),0);

  if(aRttiField.GetValue(@aAktuelleDaten).IsArray)
  then begin
    mVal := aRttiField.GetValue(@aAktuelleDaten);
    for I := 0 to mVal.GetArrayLength- 1
    do mNewValue := mNewValue + mVal.GetArrayElement(i).AsString;

    mVal := aRttiField.GetValue(@aOrigDaten);
    for I := 0 to mVal.GetArrayLength- 1
    do mOldValue := mOldValue + mVal.GetArrayElement(i).AsString;

    mHasChanged := (Trim(mNewValue) <> Trim(mOldValue));
  end else
  begin
    mNewValue:= aRttiField.GetValue(@aAktuelleDaten).ToString;
    mOldValue:= aRttiField.GetValue(@aOrigDaten).ToString;
    mHasChanged := (Trim(aRttiField.GetValue(@aAktuelleDaten).ToString) <> Trim(aRttiField.GetValue(@aOrigDaten).ToString))
  end;//if

  if mHasChanged
  then NeuerEintrag( aDatum // GeaendertAm
                    ,fChangeHistoryKategorie01
                    ,fChangeHistoryKategorie02
                    ,Calls.ZugriffKomplettName // aGeaendertVon
                    ,mNewValue
                    ,mOldValue
                    ,aInfoPrefix + aRttiField.Name // info
                    ,aRttiField.Name
                    ,TChangeLogStruktur.lstLadis
                    );
end;

function TChangeLogManager.NeuerEintrag(aAngelegtAm: TDateTime; aKategorie01: TChangeLogKategorie01; aKategorie02: Variant; const aGeaendertVon: string; const aNewValue, aOldValue: Variant; const aInfo, aFeld: string; aStrukturTyp: TChangeLogStruktur): Integer;
begin
  result := fChangeLogData.IU_Hist( aAngelegtAm
                                    ,aKategorie01
                                    ,aKategorie02
                                    ,aInfo
                                    ,aGeaendertVon
                                    ,aOldValue
                                    ,aNewValue
                                    ,aFeld
                                    ,aStrukturTyp);
end;



end.
