unit uStapelVerarbeitung;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons,Typen,
  Vcl.ComCtrls;

type

  TStapelVerarbeitungF = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    pnErfolg: TPanel;
    Panel4: TPanel;
    Label2: TLabel;
    Label3: TLabel;
    lbInfo: TLabel;
    mmErfolg: TMemo;
    mmFehler: TMemo;
    Panel5: TPanel;
    Panel6: TPanel;
    lbJob: TLabel;
    mmScan: TMemo;
    Panel7: TPanel;
    lbPending: TLabel;
    btnExecute: TButton;
    btnClose: TButton;
    ProgressBar1: TProgressBar;
    Splitter1: TSplitter;
    procedure btnCloseClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnExecuteClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    { Private-Deklarationen }
    FScanData : String;
    FprpAmAbarbeiten: Boolean;
    FAnzFehler,
    FAnzErfolg : Integer;
    FprpMaxZeilen : Integer;
    procedure addInfo(const aMessageText: String; aMemo : TMemo);
    procedure refreshPendingInfo;
  protected
    procedure Abarbeiten();virtual;abstract;
    function getScanLines():Integer;
  public
    { Public-Deklarationen }
    procedure AddJob(const aJob : String);
    procedure RemoveJob(const aJob : String);
    procedure refreshInfo();
    procedure showForm();
    procedure InitForm();
    procedure getMessage(var aMsg : TMessage);Message cMsgInfo;
    procedure addMessage(const aMessageText : String;aInfoTyp : TInfoTyp);
    property prpAmAbarbeiten : Boolean read FprpAmAbarbeiten
      write FprpAmAbarbeiten;
    property prpMaxZeilen : Integer read FprpMaxZeilen
      write FprpMaxZeilen;
  end;

implementation

{$R *.dfm}

uses
  Sonstig;

procedure TStapelVerarbeitungF.addInfo(const aMessageText: String; aMemo: TMemo);
begin
  aMemo.Lines.Add(aMessageText);
  if (FprpMaxZeilen > 0)and(aMemo.Lines.Count > FprpMaxZeilen) then
    aMemo.Lines.Delete(0);
  RefreshInfo();
end;

procedure TStapelVerarbeitungF.getMessage(var aMsg : TMessage);
var
  mTextListe : TStringlist;
  I, ln: Integer;
  s : string;
begin
  try
    mTextListe := TStringlist(aMsg.WParam);
  except
    raise Exception.Create('Fehler in TStapelVerarbeitungF.getMessage(var aMsg : TMessage)');
  end;
  addMessage(mTextListe.Text, TInfoTyp(aMsg.LParam));
end;


procedure TStapelVerarbeitungF.addMessage(const aMessageText: String;aInfoTyp : TInfoTyp);
begin
  case aInfoTyp of
    Ok:
    begin
      Inc(FAnzErfolg);
      addInfo(aMessageText,mmErfolg);
    end;
    Fehler:
    begin
      Inc(FAnzFehler);
      addInfo(aMessageText,mmFehler);
    end
    else
      raise Exception.CreateFmt('Infotyp: %d wird nicht unterstützt!',[Integer(aInfoTyp)]);
  end;//case
end;


procedure TStapelVerarbeitungF.refreshPendingInfo();
begin
  lbPending.Caption := 'In Warteliste: ' + IntToStr(mmScan.Lines.Count);
end;

procedure TStapelVerarbeitungF.btnCloseClick(Sender: TObject);
begin
  Close;
end;

procedure TStapelVerarbeitungF.btnExecuteClick(Sender: TObject);
begin
  try
    if getScanLines = 0 then
      MessageDlg('Warteliste ist leer!',mtInformation,[mbOk],0)
    else
    begin
      btnExecute.Enabled := false;
      prpAmAbarbeiten := true;
      Abarbeiten;
      refreshPendingInfo;
    end
  finally
    btnExecute.Enabled := true;
  end;
end;

procedure TStapelVerarbeitungF.InitForm();
begin
  mmErfolg.Clear;
  mmFehler.Clear;
  mmScan.Clear;
  RefreshInfo();
  refreshPendingInfo();
end;


procedure TStapelVerarbeitungF.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
end;

procedure TStapelVerarbeitungF.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  if getScanLines > 0 then
  begin
    CanClose := (MessageDlg('Fenster schliessen und Warteliste verwerfen?',mtConfirmation,[mbNo,mbOk],0, mbNo) = mrOk);
  end;
end;

procedure TStapelVerarbeitungF.FormCreate(Sender: TObject);
begin
  RefreshInfo();
end;

procedure TStapelVerarbeitungF.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  ActiveControl := mmScan;
  if(Key = VK_RETURN) then
  begin
    FScanData := Trim(FScanData);
    // Keine Leer-Strings und keine Doppelten
    if(FScanData <> '')and (mmScan.Lines.IndexOf(FScanData) = -1)then
    begin
      mmScan.Lines.Add(FScanData);
      refreshPendingInfo();
    end;
    FScanData := '';
    mmFehler.Enabled := true;
    mmErfolg.Enabled := true;
    ActiveControl := mmScan;
    Application.ProcessMessages;
  end;
end;

procedure TStapelVerarbeitungF.FormKeyPress(Sender: TObject; var Key: Char);
begin
  FScanData := FScanData + Key;
end;

// Zählt die Zeilen in mmScan, die nicht leer sind.
function TStapelVerarbeitungF.getScanLines: Integer;
var
  I: Integer;
begin
  result := 0;
  for I := 0 to mmScan.Lines.Count-1 do
  begin
    if(Trim(mmScan.Lines[i]) <> '')then
      result := result + 1;
  end;
end;

procedure TStapelVerarbeitungF.RemoveJob(const aJob : String);
var
  i : integer;
begin
  i := mmScan.Lines.IndexOf(aJob);
  if (i > -1) then
    mmScan.Lines.Delete(i);
end;

procedure TStapelVerarbeitungF.AddJob(const aJob : String);
begin
  mmScan.Lines.Add(aJob);
  if (FprpMaxZeilen > 0)and(mmScan.Lines.Count > FprpMaxZeilen) then
    mmScan.Lines.Delete(0);
end;


procedure TStapelVerarbeitungF.refreshInfo();
begin
  lbInfo.Caption := Format('Erfolg: %d -- Fehler: %d -- Gesamt: %d', [FAnzErfolg , FAnzFehler ,FAnzErfolg + FAnzFehler]);
end;

procedure TStapelVerarbeitungF.showForm();
begin
  InitForm;
  ShowModal();
end;





end.
