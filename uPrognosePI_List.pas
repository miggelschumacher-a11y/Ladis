unit uPrognosePI_List;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Data.DB, JvDataSource, Datasnap.DBClient, Vcl.StdCtrls, Vcl.DBCtrls, JvDBControls;

type
  TPrognosePI_ListForm = class(TForm)
    cdsPI: TClientDataSet;
    srcPI: TJvDataSource;
    cdsPIPI: TStringField;
    JvPanel1: TJvPanel;
    pnProbe: TJvPanel;
    pnErgebnis: TJvPanel;
    JvDBUltimGrid1: TJvDBUltimGrid;
    Button1: TButton;
    JvDBNavigator1: TJvDBNavigator;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure cdsPIAfterInsert(DataSet: TDataSet);
    procedure cdsPIAfterDelete(DataSet: TDataSet);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  public
    class procedure StaticExecute; static;
  end;

implementation

{$R *.dfm}

uses uPrognose, Calls, Sonstig, uProbe, Typen, uKunde;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPrognosePI_ListForm *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TPrognosePI_ListForm.Button1Click(Sender: TObject);
var
  mPI: string;
  mProbe: TProbe;
  mKunde: KundenType;
begin
  mProbe:= TProbe.Create;
  try
    mPI := cdsPI.FieldByName('PI').AsString;
    cdsPI.First;
    while not cdsPI.Eof
    do begin
      if(mProbe.LoadProbe(cdsPI.FieldByName('PI').AsString))
      then begin
        GetKunde(mProbe.LadisProbe.KundenNummer0, mKunde);
        mProbe.KundenListe.Add(TKunde.Create(mKunde));
        TPrognose.StaticDoPrognose(mProbe,
                                   Zugriff.Nummer,
                                   true// Mit Protokoll
                                   );
      end;//if
      cdsPI.Next;
    end;//while
    cdsPI.Locate('PI',mPI,[]);
  finally
    mProbe.Free;
  end;

  LadisMessage('Fertig!', mtInformation);
end;

procedure TPrognosePI_ListForm.cdsPIAfterDelete(DataSet: TDataSet);
begin
  Button1.Enabled := not cdsPI.IsEmpty;
end;

procedure TPrognosePI_ListForm.cdsPIAfterInsert(DataSet: TDataSet);
begin
  Button1.Enabled := true;
end;

procedure TPrognosePI_ListForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TPrognosePI_ListForm.FormCreate(Sender: TObject);
begin
  cdsPI.Close;
  cdsPI.CreateDataSet;
end;

class procedure TPrognosePI_ListForm.StaticExecute;
begin
  TPrognosePI_ListForm.Create(Application.MainForm).Show;
end;

end.

