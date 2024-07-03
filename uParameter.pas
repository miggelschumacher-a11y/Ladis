unit uParameter;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Typen, Data.DB, Vcl.Grids, Vcl.DBGrids,
  Vcl.ComCtrls, Vcl.ExtCtrls, dParameter, Vcl.DBCtrls, Vcl.StdCtrls;

type
  TParameter = class(TForm)
    Panel1: TPanel;
    grdPara: TDBGrid;
    srcParaDtl: TDataSource;
    Panel2: TPanel;
    Label1: TLabel;
    edSuche: TEdit;
    btnOk: TButton;
    Splitter1: TSplitter;
    grdParaDtl: TDBGrid;
    lbInfo: TLabel;
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure edSucheChange(Sender: TObject);
  private
    type
      ParaTypes = (Analyse, Fix, Variabel);
  private
    fMsgWin: THandle;
    fParameterData: TParameterData;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
  public
    property MsgWin: THandle read fMsgWin write fMsgWin;
  end;


implementation

{$R *.dfm}

{ TParameter }

{
**************************************************************************************************************************************************************************************************************************************************** TParameter ****************************************************************************************************************************************************************************************************************************************************
}
procedure TParameter.edSucheChange(Sender: TObject);
begin
  if grdPara.DataSource.DataSet.Active then
  begin
    grdPara.DataSource.DataSet.Filtered := false;
    grdPara.DataSource.DataSet.Filter := 'ParaName like ' +  System.SysUtils.QuotedStr('%'+ edSuche.Text + '%');
    grdPara.DataSource.DataSet.Filtered := Trim(edSuche.Text) <> '';
    if grdPara.DataSource.DataSet.Filtered then
    begin
      grdPara.Color := clInfoBk;
    end
    else
    begin
      grdPara.Color := clWhite;
    end;
    grdPara.Refresh;
  end;
end;

procedure TParameter.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TParameter.FormCreate(Sender: TObject);
begin
  fParameterData := TParameterData.Create(self);
  grdPara.DataSource := fParameterData.srcMst;
  srcParaDtl.DataSet := fParameterData.cdsParaDtl;
end;

procedure TParameter.FormDestroy(Sender: TObject);
begin
  PostMessage(MsgWin,cOnParameterClosed,0,0);
end;

procedure TParameter.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

procedure TParameter.OnAftershow(var Msg : TMessage);
begin
  Application.ProcessMessages;
  Enabled := false;
  try
    fParameterData.LadeParameter;
    BringToFront;
  finally
    Enabled := true;
  end;
end;

end.
