unit uEMailForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Grids, CSVReader, TypInfo, Math, uEmail;

type
  TSetColumnSizeFn = procedure(Sender : TObject; aGrid : TStringGrid) of object;

  TEmailF = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    lbAbsender: TLabel;
    lbxEmpfaenger: TListBox;
    Label1: TLabel;
    Panel4: TPanel;
    Panel5: TPanel;
    lbxAnhang: TListBox;
    Label2: TLabel;
    grdVersandDaten: TStringGrid;
    lbVersandDaten: TLabel;
    Panel6: TPanel;
    btnVersand: TButton;
    procedure FormCreate(Sender: TObject);
    procedure lbxAnhangKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure lbxAnhangClick(Sender: TObject);
    procedure btnVersandClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private-Deklarationen }
    FReader : TCSVReader;
    FSetColumnSizeFn : TSetColumnSizeFn;
    FEmailClientData : TStringlist;
    procedure showVersanddaten();
  public
    type
      TReaderSettings = ( DelimiterChar , CommaSeparatorChar);
    { Public-Deklarationen }
    procedure Init(aEmailClientData, aEmpfaenger,aAnhang : TStrings; aSetColumnSizeFn : TSetColumnSizeFn; aReaderSettings : TStrings = nil);
    class function ShowEmail(aEmailClientData, aEmpfaenger,aAnhang : TStrings; aSetColumnSizeFn : TSetColumnSizeFn; aReaderSettings : TStrings = nil):Boolean;
  end;



implementation

{$R *.dfm}

{ TEmailF }
class function TEmailF.ShowEmail(aEmailClientData,aEmpfaenger,aAnhang : TStrings; aSetColumnSizeFn : TSetColumnSizeFn; aReaderSettings : TStrings = nil):Boolean;
var
  mEmailF : TEmailF;
begin
  result := false;
  mEmailF := TEmailF.Create(nil);
  try
    mEmailF.Init(aEmailClientData,aEmpfaenger,aAnhang,aSetColumnSizeFn,aReaderSettings);
    result := (mEmailF.ShowModal = mrOk);
  finally
    mEmailF.Free;
  end;
end;

procedure TEmailF.btnVersandClick(Sender: TObject);
begin
  if TEmail.StaticSendeEmailSMTP(FEmailClientData) then
    ModalResult := mrOk
  else
    ModalResult := mrNone;
end;

procedure TEmailF.FormCreate(Sender: TObject);
begin
  FReader := TCSVReader.Create(self);
  FReader.AddNumbersColumn := true;
  FEmailClientData := TStringlist.Create;
end;

procedure TEmailF.FormDestroy(Sender: TObject);
begin
  FEmailClientData.Free;
end;

procedure TEmailF.lbxAnhangClick(Sender: TObject);
begin
  showVersanddaten;
end;

procedure TEmailF.lbxAnhangKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_UP)then
    lbxAnhang.ItemIndex := Max(0,lbxAnhang.ItemIndex - 1)
  else if(Key = VK_DOWN) then
    lbxAnhang.ItemIndex := Min(lbxAnhang.Count-1, lbxAnhang.ItemIndex + 1);

  showVersanddaten;
end;

procedure TEmailF.Init(aEmailClientData, aEmpfaenger,
  aAnhang: TStrings; aSetColumnSizeFn: TSetColumnSizeFn;
  aReaderSettings: TStrings);
var
  s : string;
  I: Integer;
begin
  FSetColumnSizeFn := aSetColumnSizeFn;
  FEmailClientData.Clear;
  FEmailClientData.AddStrings(aEmailClientData);
  lbAbsender.Caption := aEmailClientData.Values['From'];
  lbxEmpfaenger.Items.Text := aEmpfaenger.Text;
  lbxEmpfaenger.ItemIndex := 0;
  lbxAnhang.Clear;
  for I := 0 to aAnhang.Count-1 do
  begin
    if Assigned(aAnhang.Objects[i]) then
      lbxAnhang.Items.AddObject(aAnhang[i],aAnhang.Objects[i])
    else
      lbxAnhang.Items.Add(aAnhang[i]);
  end;
  lbxAnhang.ItemIndex := 0;

  if Assigned(aReaderSettings) then
  begin
    // FReader.QuoteDelimiter ?
    s := aReaderSettings.Values[GetEnumName(TypeInfo(TReaderSettings), ord(TReaderSettings.DelimiterChar))];
    if s <> '' then
      FReader.QuoteDelimiter := s[1];

    // FReader.CommaSeparator ?
    s := aReaderSettings.Values[GetEnumName(TypeInfo(TReaderSettings), ord(TReaderSettings.CommaSeparatorChar))];
    if s <> '' then
      FReader.CommaSeparator := s[1];
  end
  else
  begin
    FReader.CommaSeparator := ';';
  end;
  showVersanddaten;
end;

procedure TEmailF.showVersanddaten;
var
  I: Integer;
  s : string;
begin
  if lbxAnhang.ItemIndex < 0 then
    exit;
  FReader.Clear;
  s := Trim(lbxAnhang.Items[lbxAnhang.ItemIndex]);
  lbVersandDaten.Caption := 'Versanddaten aus: ' + s;
  FReader.LoadFromFilename(s);
  FReader.CopytoGrid(grdVersandDaten);
  if Assigned(FSetColumnSizeFn) and Assigned(lbxAnhang.Items.Objects[lbxAnhang.ItemIndex]) then
  begin
    FSetColumnSizeFn(lbxAnhang.Items.Objects[lbxAnhang.ItemIndex],grdVersandDaten);
  end;
end;

end.
