unit uFaktuTypeDB;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient;

type
  TFaktuTypeData = class(TDataModule)
    mtFaktuTyp: TClientDataSet;
    mtFaktuTypPA: TIntegerField;
    mtFaktuTypPiDatum: TDateTimeField;
    mtFaktuTypKundeNr: TIntegerField;
    mtFaktuTypFaktuDatum: TDateTimeField;
    mtFaktuTypAnzahlPB: TIntegerField;
    mtFaktuTypEndPreis: TFloatField;
    mtFaktuTypRechnungNr: TIntegerField;
    mtFaktuTypPaDatum: TDateTimeField;
    mtFaktuTypRechnungArt: TSmallintField;
    mtFaktuTypErweiterbar: TSmallintField;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

end.
