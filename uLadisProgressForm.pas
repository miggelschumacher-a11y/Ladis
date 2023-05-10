unit uLadisProgressForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.StdCtrls, Vcl.ComCtrls, JvExComCtrls, JvProgressBar, JvExStdCtrls, JvMemo, uException, JvListBox, Vcl.Buttons, JvExButtons, JvBitBtn;

type
  TLadisProgressForm = class;
  TLadisProgressAction = reference to procedure(aLadisProgressForm: TLadisProgressForm);
  TLadisProgressListboxItemLeftClick = reference to procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string);
  TLadisProgressListboxItemRightClick = reference to procedure(aLadisProgressForm: TLadisProgressForm; aListItemIndex: integer; const aListBoxItem: string);
  TLadisProgressOnCloseClick = reference to procedure(aLadisProgressForm: TLadisProgressForm);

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
    pnButton: TJvPanel;
    Listbox: TJvListBox;
    btnAktion: TJvBitBtn;
    procedure FormResize(Sender: TObject);
    procedure btnAktionClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure ListboxMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  private
    fAutoClose: Boolean;
    fFreeOnClose: Boolean;
    fLadisProgressAction: TLadisProgressAction;
    fListboxItemClick: TLadisProgressListboxItemLeftClick;
    fInProgress: Boolean;
    fAbbruch: Boolean;
    fLadisProgressOnCloseClick: TLadisProgressOnCloseClick;
    fListboxItemLeftClick: TLadisProgressListboxItemLeftClick;
    fLadisProgressListboxItemRightClick: TLadisProgressListboxItemRightClick;
    fListboxItemRightClick: TLadisProgressListboxItemRightClick;
  public
    procedure ExecuteAutoClose;
    class function StaticCreateProgress(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowListbox, aListBoxScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aVisible: Boolean; aListboxItemLeftClick: TLadisProgressListboxItemLeftClick; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction; const aListboxHint: string; aListboxItemRightClick: TLadisProgressListboxItemRightClick): TLadisProgressForm; static;
    class function StaticCreateProgressTriple(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowListbox, aListBoxScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aListboxItemLeftClick: TLadisProgressListboxItemLeftClick; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction; const aListboxHint: string; aListboxItemRightClick: TLadisProgressListboxItemRightClick): TLadisProgressForm; static;
    class function StaticShowProgressTripleNoNoList(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction): TLadisProgressForm; static;
    class function StaticShowProgressDouble(const aFormularCaption: string; aMax1, aMax2: Integer; const aCaptionTop1, aCaptionTop2, aCaptionBottom1, aCaptionBottom2: string; aShowListbox, aListBoxScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aListboxItemLeftClick: TLadisProgressListboxItemLeftClick; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction; const aListboxHint: string; aListboxItemRightClick: TLadisProgressListboxItemRightClick): TLadisProgressForm; static;
    class function StaticShowProgressDoubleNoList(const aFormularCaption: string; aMax1, aMax2: Integer; const aCaptionTop1, aCaptionTop2, aCaptionBottom1, aCaptionBottom2: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction): TLadisProgressForm; static;
    class function StaticShowProgressSingle(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowListbox, aListboxScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aListboxItemLeftClick: TLadisProgressListboxItemLeftClick; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction; const aListboxHint: string; aListboxItemRightClick: TLadisProgressListboxItemRightClick): TLadisProgressForm; static;
    class function StaticShowProgressSingleNoList(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction): TLadisProgressForm; static;
    procedure SetAktionButtonCaption(const aCaption: string);
    property AutoClose: Boolean read fAutoClose write fAutoClose;
    property FreeOnClose: Boolean read fFreeOnClose write fFreeOnClose;
    property InProgress: Boolean read fInProgress write fInProgress;
    property Abbruch: Boolean read fAbbruch write fAbbruch;
    property ListboxItemLeftClick: TLadisProgressListboxItemLeftClick read fListboxItemLeftClick write fListboxItemLeftClick;
    property LadisProgressAction: TLadisProgressAction read fLadisProgressAction write fLadisProgressAction;
    property LadisProgressOnCloseClick: TLadisProgressOnCloseClick read fLadisProgressOnCloseClick write fLadisProgressOnCloseClick;
    property LadisProgressListboxItemRightClick: TLadisProgressListboxItemRightClick read fLadisProgressListboxItemRightClick write fLadisProgressListboxItemRightClick;
    property ListboxItemRightClick: TLadisProgressListboxItemRightClick read fListboxItemRightClick write fListboxItemRightClick;
  end;


implementation

{$R *.dfm}

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TLadisProgressForm **********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TLadisProgressForm.btnAktionClick(Sender: TObject);
begin
  btnAktion.Enabled := false;
  if InProgress
  then Abbruch := true
  else if Assigned(LadisProgressOnCloseClick)
  then LadisProgressOnCloseClick(self)
  else Close;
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

procedure TLadisProgressForm.FormCreate(Sender: TObject);
begin
  Listbox.Clear;
end;

procedure TLadisProgressForm.FormResize(Sender: TObject);
begin
//  btnAktion.Left := pnMemo.Left; // left
  btnAktion.Left := pnButton.Left + pnButton.Width div 2 - btnAktion.Width div 2; // middle
//  btnAktion.Left := pnMemo.Left + pnMemo.Width - btnAktion.Width; // right
end;

procedure TLadisProgressForm.ListboxMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  mPos: TPoint;
  i: integer;
begin
  mPos.X := x;
  mPos.Y := Y;
  i := ListBox.ItemAtPos(mPos, true);

  if(Button = TMouseButton.mbLeft)
  and Assigned(ListboxItemLeftClick)
  then begin
    if(i > -1)
    then ListboxItemLeftClick(self,i, ListBox.Items[i])
    else ListboxItemLeftClick(self, i, '')
  end
  else if(Button = TMouseButton.mbRight)
  and Assigned(ListboxItemRightClick)
  then begin
    if(i > -1)
    then ListboxItemRightClick(self,i, ListBox.Items[i])
    else ListboxItemRightClick(self, i, '')
  end;//if
end;

procedure TLadisProgressForm.SetAktionButtonCaption(const aCaption: string);
begin
  btnAktion.Caption := aCaption;
  btnAktion.Width := btnAktion.Canvas.TextWidth(aCaption) + 20;
  btnAktion.Left := pnButton.Left + pnButton.Width div 2 - btnAktion.Width div 2; // middle
end;

class function TLadisProgressForm.StaticCreateProgress(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowListbox, aListBoxScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aVisible: Boolean; aListboxItemLeftClick: TLadisProgressListboxItemLeftClick; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction; const aListboxHint: string; aListboxItemRightClick: TLadisProgressListboxItemRightClick): TLadisProgressForm;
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
  result.pnMemo.Visible := aShowListbox;
  result.Listbox.Visible := aShowListbox;
  result.Listbox.Hint := aListboxHint;
  result.Listbox.ShowHint := (Trim(aListboxHint) <> '');
  result.Visible := aVisible;
  result.LadisProgressOnCloseClick := aLadisProgressOnCloseClick;

  if not result.pnMemo.Visible
  then result.Height := result.Height - result.pnMemo.Height;

  if aListBoxScrollbars
  then result.Listbox.Scrollbars := ssBoth
  else result.Listbox.Scrollbars := ssNone;

  result.pnButton.Visible := aShowButton;
  result.LadisProgressAction := aLadisProgressAction;
  result.ListboxItemLeftClick := aListboxItemLeftClick;
  result.ListboxItemRightClick := aListboxItemRightClick;
  result.FreeOnClose := aFreeOnClose;
  result.AutoClose := aAutoClose;

  if(Trim(aButtonCaption) <> '')
  then result.SetAktionButtonCaption(aButtonCaption);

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

class function TLadisProgressForm.StaticCreateProgressTriple(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowListbox, aListBoxScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aListboxItemLeftClick: TLadisProgressListboxItemLeftClick; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction; const aListboxHint: string; aListboxItemRightClick: TLadisProgressListboxItemRightClick): TLadisProgressForm;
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
                                                    aShowListBox,
                                                    aListBoxScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aListboxItemLeftClick,
                                                    aLadisProgressOnCloseClick,
                                                    aLadisProgressAction,
                                                    aListboxHint,
                                                    aListboxItemRightClick
                                                    );
end;

class function TLadisProgressForm.StaticShowProgressDouble(const aFormularCaption: string; aMax1, aMax2: Integer; const aCaptionTop1, aCaptionTop2, aCaptionBottom1, aCaptionBottom2: string; aShowListbox, aListBoxScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aListboxItemLeftClick: TLadisProgressListboxItemLeftClick; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction; const aListboxHint: string; aListboxItemRightClick: TLadisProgressListboxItemRightClick): TLadisProgressForm;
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
                                                    aShowListBox,
                                                    aListBoxScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aListboxItemLeftClick,
                                                    aLadisProgressOnCloseClick,
                                                    aLadisProgressAction,
                                                    aListboxHint,
                                                    aListboxItemRightClick
                                                    );
end;

class function TLadisProgressForm.StaticShowProgressDoubleNoList(const aFormularCaption: string; aMax1, aMax2: Integer; const aCaptionTop1, aCaptionTop2, aCaptionBottom1, aCaptionBottom2: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction): TLadisProgressForm;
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
                                                    nil, // aListboxItemLeftClick
                                                    aLadisProgressOnCloseClick,
                                                    aLadisProgressAction,
                                                    '', // aListboxHint;
                                                    nil // aListboxItemRightClick
                                                    );
end;

class function TLadisProgressForm.StaticShowProgressSingle(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowListbox, aListboxScrollbars, aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aListboxItemLeftClick: TLadisProgressListboxItemLeftClick; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction; const aListboxHint: string; aListboxItemRightClick: TLadisProgressListboxItemRightClick): TLadisProgressForm;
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
                                                    aShowListbox,
                                                    aListboxScrollbars,
                                                    aShowButton,
                                                    aAutoClose,
                                                    aResizeable,
                                                    aFreeOnClose,
                                                    aButtonCaption,
                                                    true, // Visible
                                                    aListboxItemLeftClick,
                                                    aLadisProgressOnCloseClick,
                                                    aLadisProgressAction,
                                                    aListboxHint,
                                                    aListboxItemRightClick
                                                    );
end;

class function TLadisProgressForm.StaticShowProgressSingleNoList(const aFormularCaption: string; aMax1: Integer; const aCaptionTop1, aCaptionBottom1: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction): TLadisProgressForm;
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
                                                    nil, // aListboxItemClick,
                                                    aLadisProgressOnCloseClick,
                                                    aLadisProgressAction,
                                                    '', // aListboxHint
                                                    nil //aListboxItemLeftClick
                                                    );
end;

class function TLadisProgressForm.StaticShowProgressTripleNoNoList(const aFormularCaption: string; aMax1, aMax2, aMax3: Integer; const aCaptionTop1, aCaptionTop2, aCaptionTop3, aCaptionBottom1, aCaptionBottom2, aCaptionBottom3: string; aShowButton, aAutoClose, aResizeable, aFreeOnClose: Boolean; const aButtonCaption: string; aLadisProgressOnCloseClick: TLadisProgressOnCloseClick; aLadisProgressAction: TLadisProgressAction): TLadisProgressForm;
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
                                                    nil, // aListboxItemClick,
                                                    aLadisProgressOnCloseClick,
                                                    aLadisProgressAction,
                                                    '', // aListboxHint
                                                    nil // aListboxItemLeftClick
                                                    );
end;

end.



















































