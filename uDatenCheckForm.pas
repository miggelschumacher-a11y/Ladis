unit uDatenCheckForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.StdCtrls, JvExStdCtrls,
  JvHtControls, Vcl.Mask, JvExMask, JvToolEdit, JvMaskEdit, JvCheckedMaskEdit, JvExControls, JvSpeedButton,
  Vcl.ComCtrls, JvExComCtrls, JvProgressBar, JvDBProgressBar, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid,
  JvDBUltimGrid, JvComCtrls, uDatenCheckDM, Data.DB, Typen, JvCombobox, JvGroupBox, JvDatePickerEdit;

type
  TDatenCheckForm = class(TForm)
    JvPanel1: TJvPanel;
    JvPageControl1: TJvPageControl;
    TabSheet1: TTabSheet;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    JvPanel4: TJvPanel;
    grdMehrfachProbe: TJvDBUltimGrid;
    pbarMehrfachProben: TJvDBProgressBar;
    btnSuchDoppelte: TJvSpeedButton;
    srcMehrfachProbe: TDataSource;
    edVonPiDoppelt: TJvCheckedMaskEdit;
    JvHTLabel5: TJvHTLabel;
    gpbVonDoppelt: TJvGroupBox;
    lbSuchVonPI: TLabel;
    dapVonDatumDoppelt: TJvDatePickerEdit;
    JvHTLabel1: TJvHTLabel;
    gpbBisDoppelt: TJvGroupBox;
    JvHTLabel2: TJvHTLabel;
    lbSuchBisPI: TLabel;
    JvHTLabel3: TJvHTLabel;
    edBisPiDoppelt: TJvCheckedMaskEdit;
    dapBisDatumDoppelt: TJvDatePickerEdit;
    procedure FormCreate(Sender: TObject);
    procedure btnSuchDoppelteClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure dapVonDatumDoppeltExit(Sender: TObject);
    procedure edVonPiDoppeltChange(Sender: TObject);
    procedure edBisPiDoppeltChange(Sender: TObject);
    procedure dapBisDatumDoppeltExit(Sender: TObject);
  private
    fDatenCheckDM_Form: TDatenCheckDM_Form;
    procedure OnDatenCheckInfo(var Msg : TMessage); message cOnDatenCheckInfo;
    function MakeSuchPi(aDatum : TJvDatePickerEdit; aLfd : TJvCheckedMaskEdit): string;
    procedure OnAfterExit(var Msg : TMessage); message cOnAfterExit;
    function DatumOk(aDatum : TDateTime): Boolean;
  public
    class procedure StaticCheckDaten; static;
  end;

var
  DatenCheckForm: TDatenCheckForm;

implementation

{$R *.dfm}

uses
  Calls,Sonstig, DateUtils, uProbe;

{
************************************************************************************************************************************************************************************************************************************************* TDatenCheckForm **************************************************************************************************************************************************************************************************************************************************
}
procedure TDatenCheckForm.btnSuchDoppelteClick(Sender: TObject);
var
  mVonPI,
  mBisPI : integer;
begin
  pbarMehrfachProben.Position := 0;
  mVonPI := ValI(lbSuchVonPI.Caption);
  mBisPI := ValI(lbSuchBisPI.Caption);
  pbarMehrfachProben.Max := mBisPI - mVonPI + 1;

  fDatenCheckDM_Form.LadeMehrfachProben(mVonPI, mBisPI, srcMehrfachProbe, Handle);
end;

procedure TDatenCheckForm.dapBisDatumDoppeltExit(Sender: TObject);
begin
  if not DatumOk(dapBisDatumDoppelt.Date) then
  begin
    PostMessage(Handle,cOnAfterExit,Integer(dapBisDatumDoppelt),0);
    exit;
  end;

  lbSuchBisPI.Caption := MakeSuchPi(dapBisDatumDoppelt, edBisPiDoppelt);
end;

procedure TDatenCheckForm.dapVonDatumDoppeltExit(Sender: TObject);
begin
  if not DatumOk(dapVonDatumDoppelt.Date) then
  begin
    PostMessage(Handle,cOnAfterExit,Integer(dapVonDatumDoppelt),0);
    exit;
  end;

  lbSuchVonPI.Caption := MakeSuchPi(dapVonDatumDoppelt, edVonPiDoppelt);
end;

function TDatenCheckForm.DatumOk(aDatum : TDateTime): Boolean;
begin
  result := false;
  if(Trunc(aDatum) > Trunc(now)) then
  begin
    LadisMessage('Datum darf nicht größer als Heute sein!');
    exit;
  end;

  if(Trunc(aDatum) < Trunc(StrToDate('01.01.2010'))) then
  begin
    LadisMessage('Datum darf nicht kleiner als 01.01.2010 sein!');
    exit;
  end;

  result := true;
end;

procedure TDatenCheckForm.edBisPiDoppeltChange(Sender: TObject);
begin
  lbSuchBisPI.Caption := MakeSuchPi(dapBisDatumDoppelt, edBisPiDoppelt);
end;

procedure TDatenCheckForm.edVonPiDoppeltChange(Sender: TObject);
begin
  lbSuchVonPI.Caption := MakeSuchPi(dapVonDatumDoppelt, edVonPiDoppelt);
end;

procedure TDatenCheckForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TDatenCheckForm.FormCreate(Sender: TObject);
begin
  fDatenCheckDM_Form := TDatenCheckDM_Form.Create(self);

  lbSuchBisPI.Caption := MakeSuchPi(dapBisDatumDoppelt, edBisPiDoppelt);
  lbSuchBisPI.Visible := true;

  lbSuchVonPI.Caption := MakeSuchPi(dapVonDatumDoppelt, edVonPiDoppelt);
  lbSuchVonPI.Visible := true;
end;

function TDatenCheckForm.MakeSuchPi(aDatum : TJvDatePickerEdit; aLfd : TJvCheckedMaskEdit): string;
var
  mLfd: Integer;
  mLadisDatum : integer;
  mProbeDummy : TProbe;
  mLadisProbeDummy: ProbenType;
begin
  FillChar(mLadisProbeDummy,SizeOf(mLadisProbeDummy),0);
  mProbeDummy := TProbe.Create;
  try
    mLadisProbeDummy.PIDat := DatumVali(FormatDateTime('dd.mm.yyyy', aDatum.Date));
    TryStrToInt(aLfd.Text,mLfd);
    mLadisProbeDummy.PILfd := mLfd;
    mProbeDummy.LadisProbe := mLadisProbeDummy;
    result := mProbeDummy.GetPI;
  finally
    FreeAndNil(mProbeDummy);
  end;
end;

procedure TDatenCheckForm.OnAfterExit(var Msg : TMessage);
begin
  TJvDatePickerEdit(Msg.WParam).SetFocus;
end;

procedure TDatenCheckForm.OnDatenCheckInfo(var Msg : TMessage);
begin
  pbarMehrfachProben.Position := self.pbarMehrfachProben.Position + 1;
end;

class procedure TDatenCheckForm.StaticCheckDaten;
var
  I: Integer;
begin
  for i := 0 to Screen.FormCount-1 do
  begin
    if (Screen.Forms[i] is TDatenCheckForm) then
    begin
      Screen.Forms[i].BringToFront;
      exit;
    end;
  end;

  TDatenCheckForm.Create(Application).Show;
end;

end.
