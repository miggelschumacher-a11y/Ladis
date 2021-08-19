unit fUniLabAuftrag;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Grids, Vcl.DBGrids, uUniLabCSV, uUniLabSql,
  Data.DB, Vcl.StdCtrls, Vcl.DBCtrls, Data.Win.ADODB, Sonstig, Calls;

type
  TUniLabAuftragF = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    grdDetail: TDBGrid;
    srcMaster: TDataSource;
    srcDetail: TDataSource;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    DBText1: TDBText;
    DBText2: TDBText;
    DBText3: TDBText;
    DBText4: TDBText;
    Label6: TLabel;
    DBText5: TDBText;
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private-Deklarationen }
    // Unilab-Master-ID
    fID : Integer;
    fUniLabSql : TdUniLabSql;
    FprpProbe: ProbenType;
    procedure MsgUniLabRefresh(var aMsg : TMessage);message cUniLabRefresh;
    procedure MsgUniLabSetData(var aMsg : TMessage);message cUniLabSetData;
  public
    { Public-Deklarationen }
    constructor Create(aOwner : TComponent;
                       aID : Integer);
    class procedure OpenAuftrag(aID : Integer);
    procedure DoRefresh;
    property prpProbe : ProbenType read FprpProbe write FprpProbe;
  end;

implementation

{$R *.dfm}

{ TUniLabAuftragF }

procedure TUniLabAuftragF.DoRefresh;
begin
  fUniLabSql.setDataCSM(prpProbe, [Handle]);
end;

constructor TUniLabAuftragF.Create(aOwner : TComponent;aID: Integer);
begin
  inherited create(aOwner);
  fID := aID;
  fUniLabSql := TdUniLabSql.Create(self);
  srcMaster.DataSet := fUniLabSql.qrMaster;
  srcDetail.DataSet := fUniLabSql.qrDetail;
  fUniLabSql.LoadAuftrag(aID);
end;


procedure TUniLabAuftragF.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
end;

procedure TUniLabAuftragF.FormShow(Sender: TObject);
begin
  PostMessage(handle,cOnAfterShow,0,0);
end;

procedure TUniLabAuftragF.MsgUniLabRefresh(var aMsg: TMessage);
begin
  fUniLabSql.Refresh(srcMaster.DataSet);
  fUniLabSql.Refresh(srcDetail.DataSet);
end;

procedure TUniLabAuftragF.MsgUniLabSetData(var aMsg: TMessage);
begin
  if aMsg.WParam > 0 then
    prpProbe := ProbenType(Pointer(aMsg.WParam)^);
  fUniLabSql.setDataCSM(prpProbe, [Handle]);
end;

class procedure TUniLabAuftragF.OpenAuftrag;
var
  mUniLabAuftragF : TUniLabAuftragF;
begin
  mUniLabAuftragF := TUniLabAuftragF.Create(Application, aID );
end;


end.
