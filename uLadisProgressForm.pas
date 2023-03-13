unit uLadisProgressForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.StdCtrls, Vcl.ComCtrls, JvExComCtrls, JvProgressBar, JvExStdCtrls, JvMemo, uException;

type
  TLadisProgressForm = class;
  TLadisProgressAction = reference to procedure(aLadisProgressForm: TLadisProgressForm);

  TLadisProgressForm = class(TForm)
    JvPanel1: TJvPanel;
    pnPanel1: TJvPanel;
    ProgressBar1: TJvProgressBar;
    lbBottomPanel1: TLabel;
    lbTopPanel1: TLabel;
    pnPanel2: TJvPanel;
    lbBottomPanel2: TLabel;
    lbTopPanel2: TLabel;
    ProgressBar2: TJvProgressBar;
    pnPanel3: TJvPanel;
    lbBottomPanel3: TLabel;
    lbTopPanel3: TLabel;
    ProgressBar3: TJvProgressBar;
    pnMemo: TJvPanel;
    Memo: TJvMemo;
    btnAktion: TButton;
    pnButton: TJvPanel;
    procedure FormResize(Sender: TObject);
    procedure btnAktionClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    fAutoClose: Boolean;
    fFreeOnClose: Boolean;
    fLadisProgressAction: TLadisProgressAction;
    fInProgress: Boolean;
    fAbbruch: Boolean;
  public
    procedure ExecuteAutoClose;
    class function StaticCreateProgress(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowMemo, aMemoScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aVisible: Boolean; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm; static;
    class function StaticCreateProgressTriple(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowMemo, aMemoScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm; static;
    class function StaticShowProgressTripleNoNoMemo(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm; static;
    class function StaticShowProgressDouble(const aFormularCaption: string; aMax1, aMax2: Integer; const aCaptionTop1, aCaptionTop2, aCaptionBottom1, aCaptionBottom2: string; aShowMemo, aMemoScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm; static;
    class function StaticShowProgressDoubleNoMemo(const aFormularCaption: string; aMax1, aMax2: Integer; const aCaptionTop1, aCaptionTop2, aCaptionBottom1, aCaptionBottom2: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm; static;
    class function StaticShowProgressSingle(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowMemo, aMemoScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm; static;
    class function StaticShowProgressSingleNoMemo(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm; static;
    property AutoClose: Boolean read fAutoClose write fAutoClose;
    property FreeOnClose: Boolean read fFreeOnClose write fFreeOnClose;
    property InProgress: Boolean read fInProgress write fInProgress;
    property Abbruch: Boolean read fAbbruch write fAbbruch;
    property LadisProgressAction1: TLadisProgressAction read fLadisProgressAction write fLadisProgressAction;
    property LadisProgressAction: TLadisProgressAction read fLadisProgressAction write fLadisProgressAction;
  end;


implementation

{$R *.dfm}

{
************************************************************************************************************************************************************************************************************************************************ TLadisProgressForm ************************************************************************************************************************************************************************************************************************************************
}
procedure TLadisProgressForm.btnAktionClick(Sender: TObject);
begin
  try
    btnAktion.Enabled := false;
    if InProgress
    then Abbruch := true
    else Close;
  finally
    InProgress := false;
  end;
end;

procedure TLadisProgressForm.ExecuteAutoClose;
begin
  try
    if not Visible
    then Show;

    LadisProgressAction(self);
  finally
    Close;
  end;
end;

procedure TLadisProgressForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if FreeOnClose
  then Action := caFree;
end;

procedure TLadisProgressForm.FormResize(Sender: TObject);
begin
//  btnAktion.Left := pnMemo.Left; // left
  btnAktion.Left := pnButton.Left + pnButton.Width div 2 - btnAktion.Width div 2; // middle
//  btnAktion.Left := pnMemo.Left + pnMemo.Width - btnAktion.Width; // right
end;

class function TLadisProgressForm.StaticCreateProgress(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowMemo, aMemoScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aVisible: Boolean; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm;
begin
  result := TLadisProgressForm.Create(Application);
  result.Caption := aFormularCaption;
  result.pnPanel1.Visible := (aMax1 > 0);
  result.pnPanel2.Visible := (aMax2 > 0);
  result.pnPanel3.Visible := (aMax3 > 0);
  result.ProgressBar1.Max := aMax1;
  result.ProgressBar2.Max := aMax2;
  result.ProgressBar3.Max := aMax3;
  result.lbTopPanel1.Caption := aCaptionTop1;
  result.lbTopPanel2.Caption := aCaptionTop2;
  result.lbTopPanel3.Caption := aCaptionTop3;
  result.lbBottomPanel1.Caption := aCaptionBottom1;
  result.lbBottomPanel2.Caption := aCaptionBottom2;
  result.lbBottomPanel3.Caption := aCaptionBottom3;
  result.pnMemo.Visible := aShowMemo;
  result.Memo.Visible := aShowMemo;
  result.Visible := aVisible;

  if not result.pnMemo.Visible
  then result.Height := result.Height - result.pnMemo.Height;

  if aMemoScrollbars
  then result.Memo.Scrollbars := ssBoth
  else result.Memo.Scrollbars := ssNone;

  result.pnButton.Visible := aShowButton;
  result.LadisProgressAction := aLadisProgressAction;
  result.FreeOnClose := aFreeOnClose;
  result.AutoClose := aAutoClose;

  if(Trim(aButtonCaption) <> '')
  then result.btnAktion.Caption := aButtonCaption;

  if(aResizeable)
  then result.BorderStyle := bsSizeable
  else result.BorderStyle := bsSingle;

  result.LadisProgressAction := aLadisProgressAction;

  if Assigned(aLadisProgressAction)
  then begin
    result.InProgress := true;
    if(aAutoClose)
    then result.ExecuteAutoClose
    else aLadisProgressAction(result);
  end;
end;

class function TLadisProgressForm.StaticCreateProgressTriple(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowMemo, aMemoScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm;
begin
  result := TLadisProgressForm.StaticCreateProgress(aFormularCaption,
                                                    aMax1,
                                                    aMax2,
                                                    aMax3,
                                                    aCaptionTop1,
                                                    aCaptionTop2,
                                                    aCaptionTop3,
                                                    aCaptionBottom1,
                                                    aCaptionBottom2,
                                                    aCaptionBottom3,
                                                    aShowMemo,
                                                    aMemoScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aLadisProgressAction);
end;

class function TLadisProgressForm.StaticShowProgressDouble(const aFormularCaption: string; aMax1, aMax2: Integer; const aCaptionTop1, aCaptionTop2, aCaptionBottom1, aCaptionBottom2: string; aShowMemo, aMemoScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm;
begin
  result := TLadisProgressForm.StaticCreateProgress(aFormularCaption,
                                                    aMax1,
                                                    aMax2,
                                                    0, // aMax3
                                                    aCaptionTop1,
                                                    aCaptionTop2,
                                                    '', // aCaptionTop3,
                                                    aCaptionBottom1,
                                                    aCaptionBottom2,
                                                    '', // aCaptionBottom3;
                                                    aShowMemo,
                                                    aMemoScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aLadisProgressAction);
end;

class function TLadisProgressForm.StaticShowProgressDoubleNoMemo(const aFormularCaption: string; aMax1, aMax2: Integer; const aCaptionTop1, aCaptionTop2, aCaptionBottom1, aCaptionBottom2: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm;
begin
  result := TLadisProgressForm.StaticCreateProgress(aFormularCaption,
                                                    aMax1,
                                                    aMax2,
                                                    0, // aMax3
                                                    aCaptionTop1,
                                                    aCaptionTop2,
                                                    '', // aCaptionTop3,
                                                    aCaptionBottom1,
                                                    aCaptionBottom2,
                                                    '', // aCaptionBottom3;
                                                    false, // aShowMemo,
                                                    false, // aMemoScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aLadisProgressAction);
end;

class function TLadisProgressForm.StaticShowProgressSingle(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowMemo, aMemoScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm;
begin
  result := TLadisProgressForm.StaticCreateProgress(aFormularCaption,
                                                    aMax1,
                                                    0, //aMax2,
                                                    0, // aMax3
                                                    aCaptionTop1,
                                                    '', // aCaptionTop2,
                                                    '', // aCaptionTop3,
                                                    aCaptionBottom1,
                                                    '', // aCaptionBottom2,
                                                    '', // aCaptionBottom3;
                                                    aShowMemo,
                                                    aMemoScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aLadisProgressAction);
end;

class function TLadisProgressForm.StaticShowProgressSingleNoMemo(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm;
begin
  result := TLadisProgressForm.StaticCreateProgress(aFormularCaption,
                                                    aMax1,
                                                    0, //aMax2,
                                                    0, // aMax3
                                                    aCaptionTop1,
                                                    '', // aCaptionTop2,
                                                    '', // aCaptionTop3,
                                                    aCaptionBottom1,
                                                    '', // aCaptionBottom2,
                                                    '', // aCaptionBottom3;
                                                    false, // aShowMemo,
                                                    false, // aMemoScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aLadisProgressAction);
end;

class function TLadisProgressForm.StaticShowProgressTripleNoNoMemo(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressAction: TLadisProgressAction = nil): TLadisProgressForm;
begin
  result := TLadisProgressForm.StaticCreateProgress(aFormularCaption,
                                                    aMax1,
                                                    aMax2,
                                                    aMax3,
                                                    aCaptionTop1,
                                                    aCaptionTop2,
                                                    aCaptionTop3,
                                                    aCaptionBottom1,
                                                    aCaptionBottom2,
                                                    aCaptionBottom3,
                                                    false, // aShowMemo,
                                                    false, // aMemoScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aLadisProgressAction);
end;

end.



























