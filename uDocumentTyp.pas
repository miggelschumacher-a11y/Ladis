unit uDocumentTyp;

interface

uses
  Classes;

type
  TDocumentTyp = ( docPruefauftrag,
                   docProbenbegleitschein,
                   docPruefbericht,
                   docDummy );

const
  cDocumentTyp: array[TDocumentTyp]of string[20] =
     ('Prüfauftrag',
      'Probenbegleitschein',
      'Prüfbericht',
      '' // docDummy
      );

type
  TDocumentTypHelper = class
  public
    class procedure StaticFillList(aList: TStrings; aOmitDummy: Boolean = true);
    class function StaticErmittleDocumentTyp(const aText: string): TDocumentTyp;
  end;

implementation

uses
  Sysutils;

class procedure TDocumentTypHelper.StaticFillList(aList: TStrings; aOmitDummy: Boolean = true);
var
  i : TDocumentTyp;
begin
  aList.Clear;
  for i := Low(TDocumentTyp) to High(TDocumentTyp) do begin
    if not aOmitDummy or (i <> TDocumentTyp.docDummy) then
      aList.Add(cDocumentTyp[i]);
  end; //for
end;

class function TDocumentTypHelper.StaticErmittleDocumentTyp(const aText: string): TDocumentTyp;
var
  i : TDocumentTyp;
begin
  result := docDummy;
  for i := Low(TDocumentTyp) to High(TDocumentTyp) do begin
    if SameText(aText, cDocumentTyp[i]) then begin
      result := i;
      exit;
    end;
  end; //for
end;


end.
