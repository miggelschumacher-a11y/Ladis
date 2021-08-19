unit uShowPDF;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.ComCtrls, Vcl.OleCtrls, AcroPDFLib_TLB;

type
  TShowPDF = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    Button1: TButton;
    AcroPDF1: TAcroPDF;
    TabControl1: TTabControl;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure TabControl1Change(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    FDeleteFiles : Boolean;
    FDateinamen : TStringlist;
  public
    { Public-Deklarationen }
    constructor Create(aOwner : TComponent; aDateinamen : TStringlist; aDeleteFiles : Boolean);reintroduce;
    class function Prepare(aOwner : TComponent; aDateinamen : TStringlist; aDeleteFiles : Boolean; const aCaption : string = ''):TShowPDF;
    procedure DoDeleteFiles();
    property pDateinamen : TStringlist read FDateinamen;
  end;


implementation

{$R *.dfm}

{ TSchowPDF }

class function TShowPDF.Prepare(aOwner : TComponent; aDateinamen: TStringlist; aDeleteFiles : Boolean; const aCaption : string = ''):TShowPDF;
var
  mSchowPDF : TShowPDF;
begin
  mSchowPDF := TShowPDF.Create(aOwner,aDateinamen,aDeleteFiles);
  if (Trim(aCaption)<> '') then
    mSchowPDF.Caption := aCaption;
  result := mSchowPDF;
end;

procedure TShowPDF.Button1Click(Sender: TObject);
begin
  Close;
end;

constructor TShowPDF.Create(aOwner : TComponent; aDateinamen: TStringlist; aDeleteFiles : Boolean);
var
  i : integer;
begin
  inherited Create(aOwner);
  FDeleteFiles := aDeleteFiles;
  FDateinamen := TStringlist.Create;
  FDateinamen.Assign(aDateinamen);
  for I := 0 to aDateinamen.Count-1 do
    TabControl1.Tabs.Add(ExtractFileName(aDateinamen[i]));

  if(TabControl1.Tabs.Count > 0) then
    TabControl1Change(nil);
end;

procedure TShowPDF.DoDeleteFiles;
var
  I: Integer;
begin
  for I := 0 to FDateinamen.Count-1 do
    DeleteFile(FDateinamen[i]);
end;

procedure TShowPDF.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  if(FDeleteFiles)then
    DoDeleteFiles();
end;

procedure TShowPDF.FormDestroy(Sender: TObject);
begin
  FDateinamen.Free;
end;

procedure TShowPDF.TabControl1Change(Sender: TObject);
begin
  AcroPDF1.LoadFile(FDateinamen[TabControl1.TabIndex]);
  AcroPDF1.setZoom(75);
end;


end.
