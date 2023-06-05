unit uPollenanalyse01;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, uMitarbeiterOrdner, uPollenanalyse, Typen,
  Vcl.StdCtrls, Vcl.FileCtrl, Vcl.Buttons, Vcl.ComCtrls, Vcl.OleCtrls,IoUtils,
  AcroPDFLib_TLB, Vcl.DBCtrls,uShowPDF, Data.DB, TypInfo, Calls;

type
  TPollenanalyse01 = class(TForm)
    Panel1: TPanel;
    Label1: TLabel;
    edPoaPfad: TEdit;
    btnPoaOrdner: TButton;
    BitBtn2: TBitBtn;
    Panel2: TPanel;
    Panel3: TPanel;
    lbInfo01: TLabel;
    ListBox1: TListBox;
    btnOk: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnPoaOrdnerClick(Sender: TObject);
    procedure ListBox1DblClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
  private
    FPoaReferenz: Integer;
    FAnalyseNr: Integer;
    FMitarbeiterRef: string;
    FPollenanalyseData: TPollenanalyseData;
    FMitarbeiterOrdnerData: TMitarbeiterOrdnerData;
    FPDF_Viewer: TShowPDF;
    FSprachen: TStringlist;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    class function PruefePOA(const aMitarbeiterRef : string; aPoaRef, aAnalyseNr : Integer; aSprachen : TStringlist): Boolean;
    function DoPruefePOA(const aMitarbeiterRef : string; aReferenz, aAnalyseNr : Integer): Boolean;
    property pSprachen: TStringlist read FSprachen write FSprachen;
  end;

implementation

{$R *.dfm}


{
************************************************************************************************************************************************************************************************************************************************* TPollenanalyse01 *************************************************************************************************************************************************************************************************************************************************
}
procedure TPollenanalyse01.btnOkClick(Sender: TObject);
var
  mPara : TStringlist;
begin
  mPara := TStringlist.Create;
  try
    mPara.Values['Referenz'] := IntToStr(FPoaReferenz);
    TPollenanalyseData.SaveToFile(edPoaPfad.Text,mPara,FAnalyseNr);
  finally
    mPara.Free;
  end;
end;

procedure TPollenanalyse01.btnPoaOrdnerClick(Sender: TObject);
var
  mDir : string;
begin
  if SelectDirectory('Pfad für Pollenanalyse-PDF', '', mDir) then
  begin
    edPoaPfad.Text := mDir;
  end;
end;

function TPollenanalyse01.DoPruefePOA(const aMitarbeiterRef : string; aReferenz, aAnalyseNr : Integer): Boolean;
begin
  FPoaReferenz := aReferenz;
  FMitarbeiterRef := aMitarbeiterRef;
  FAnalyseNr := aAnalyseNr;
  lbInfo01.Caption := Format('Pollenanalyse für die Analyse-Nr: %d gefunden.',[FAnalyseNr]);
  result := ShowModal = mrOk;
end;

procedure TPollenanalyse01.FormCreate(Sender: TObject);
begin
  FPollenanalyseData := TPollenanalyseData.Create(self);
  FMitarbeiterOrdnerData := TMitarbeiterOrdnerData.Create();
end;

procedure TPollenanalyse01.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FMitarbeiterOrdnerData);
  if Assigned(FPDF_Viewer) then
  begin
    try
      FPDF_Viewer.DoDeleteFiles();
    finally
      FPDF_Viewer.Free;
    end;
  end;
end;

procedure TPollenanalyse01.FormShow(Sender: TObject);
begin
  PostMessage(handle, cOnAfterShow,0,0);
end;

procedure TPollenanalyse01.ListBox1DblClick(Sender: TObject);
begin
  if Assigned(FPDF_Viewer) then
    FPDF_Viewer.Show;
end;

procedure TPollenanalyse01.OnAftershow(var Msg : TMessage);
var
  mTemp : TStringlist;
  i : Integer;
  mSprachen : array of TSprache;
  mSp : TSprache;
  mOrdner : string;
begin
  FMitarbeiterOrdnerData.SucheOrdner(FMitarbeiterRef, TOrdnerTyp.otPollenanalyse,mOrdner,true);
  edPoaPfad.Text := mOrdner;
  ListBox1.Items.Clear;
  mTemp := TStringlist.Create;
  try
    for i := 0 to pSprachen.Count-1 do
    begin
      SetLength(mSprachen, Length(mSprachen)+1);
      try
        mSp := TSprache(GetEnumValue(TypeInfo(TSprache), pSprachen[i]));
      except
        LadisMessage(Format('TPollenanalyse01.OnAftershow -> "%s" ist keine gültige Sprache!',[pSprachen[i]]), mtWarning);
        exit;
      end;
      mSprachen[Length(mSprachen)-1] := mSp;
    end;

    FPDF_Viewer := TPollenanalyseData.StaticPrepPDF(self.Owner,
                                                    FPoaReferenz,
                                                    FAnalyseNr,
                                                    mSprachen,
                                                    nil, // Connection
                                                    mTemp
                                                    );
    for I := 0 to mTemp.Count-1 do
      ListBox1.Items.Add(ExtractFileName(mTemp[i]));
  finally
    mTemp.Free;
  end;
end;

class function TPollenanalyse01.PruefePOA(const aMitarbeiterRef : string; aPoaRef, aAnalyseNr : Integer; aSprachen : TStringlist): Boolean;
var
  mPollenanalyse01: TPollenanalyse01;
begin
  mPollenanalyse01 := TPollenanalyse01.Create(nil);
  try
    mPollenanalyse01.pSprachen := aSprachen;
    result := mPollenanalyse01.DoPruefePOA(aMitarbeiterRef, aPoaRef, aAnalyseNr);
  finally
    mPollenanalyse01.Free;
  end;
end;

end.
