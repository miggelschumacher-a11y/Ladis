unit uPA_Nachtragen;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,uProbeManager,Typen,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel, Vcl.StdCtrls, JvExStdCtrls, JvEdit, Vcl.Buttons, Vcl.Grids, Vcl.DBGrids, JvExDBGrids, JvDBGrid, JvDBUltimGrid, Data.DB, JvDataSource, Vcl.Menus;

type
  // Fehlende PA-Nummern in Prüf-Datensätze eintragen.
  TPA_NachtragenForm = class(TForm)
    JvPanel1: TJvPanel;
    Label1: TLabel;
    edPI: TJvEdit;
    btnSave: TSpeedButton;
    grdPA: TJvDBUltimGrid;
    srcPA: TJvDataSource;
    PopupMenu1: TPopupMenu;
    AlledieseNummer1: TMenuItem;
    Label2: TLabel;
    edArchiv: TJvEdit;
    procedure FormShow(Sender: TObject);
    procedure edArchivKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure edPIKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure btnSaveClick(Sender: TObject);
    procedure AlledieseNummer1Click(Sender: TObject);
  private
    { Private-Deklarationen }
    fProbeManager: TProbeManager;
    fArchivMj: Integer;
    fProbenSatzNr: integer;
    fPruefSatzNr: integer;
    fProbenSatz: ProbenType;
    fPruefSatz: PruefType;
    procedure OnAftershow(var Msg : TMessage); message cOnAfterShow;
    procedure Init;
  public
    { Public-Deklarationen }
    property ProbeManager: TProbeManager read fProbeManager write fProbeManager;
  end;


implementation

uses
  Calls, Sonstig, uProbe, NetzIO;

{$R *.dfm}

{ TPA_NachtragenForm }

procedure TPA_NachtragenForm.AlledieseNummer1Click(Sender: TObject);
var
  i : integer;
  mPaNr: integer;
begin
  mPaNr := ProbeManager.ProbeData.mtPA_Nachtragen.FieldByName('PruefauftragPA').AsInteger;
  ProbeManager.ProbeData.mtPA_Nachtragen.First();
  for I := 1 to Length(fProbenSatz.PruefAuftrag)
  do begin
    if(fProbenSatz.PruefAuftrag[i].Art > 0)
    then begin
      ProbeManager.ProbeData.mtPA_Nachtragen.Locate('LfdNr',i,[]);
      ProbeManager.ProbeData.mtPA_Nachtragen.Edit;
      ProbeManager.ProbeData.mtPA_Nachtragen['PruefauftragPA'] := mPaNr;
      ProbeManager.ProbeData.mtPA_Nachtragen.Post;
    end;
  end;//for
  ProbeManager.ProbeData.mtPA_Nachtragen.First();
end;

procedure TPA_NachtragenForm.btnSaveClick(Sender: TObject);
var
  i : integer;
begin
  if(MessageDlg('Daten aus "Prüfauftrag-PA" und "Prüf-PA" eintragen in Ladis?',mtConfirmation, [mbYes,mbNo],0) <>mrYes)
  then exit;

  ProbeManager.ProbeData.mtPA_Nachtragen.First();
  for I := 1 to Length(fProbenSatz.PruefAuftrag)
  do begin
    if(fProbenSatz.PruefAuftrag[i].Art > 0)
    then begin
      ProbeManager.ProbeData.mtPA_Nachtragen.Locate('LfdNr',i,[]);
      fProbenSatz.PruefAuftrag[i].PaNr := ProbeManager.ProbeData.mtPA_Nachtragen.FieldByName('PruefauftragPA').AsInteger;

      if (fArchivMJ=0)
      then begin
        fPruefSatzNr := PruefVz.ReadStr(GetPruefKey(fProbenSatz.PIDat,
                                                    fProbenSatz.PiLfd,
                                                    i));
        GetPruefung(fProbenSatz.PIDat,
                    fProbenSatz.PILfd,
                    i,
                    fPruefSatz);

        fPruefSatz.PaNr := ProbeManager.ProbeData.mtPA_Nachtragen.FieldByName('PruefauftragPA').AsInteger;
        SavePruef(fPruefSatzNr,fPruefSatz);
      end
      else begin
        fPruefSatzNr := ArProbPiVz.ReadStr(GetPruefKey(fProbenSatz.PIDat,
                                                       fProbenSatz.PiLfd,
                                                       i));
        GetArPruefung(fProbenSatz.PIDat,
                      fProbenSatz.PILfd,
                      i,
                      fPruefSatz);

        fPruefSatz.PaNr := ProbeManager.ProbeData.mtPA_Nachtragen.FieldByName('PruefauftragPA').AsInteger;
        SaveArPruef(fPruefSatzNr,fPruefSatz);
      end;
    end;
  end;//for
  ProbeManager.ProbeData.mtPA_Nachtragen.First();

  if (fArchivMJ=0)
  then SaveProbe(fProbenSatzNr,fProbenSatz)
  else SaveArProbe(fProbenSatzNr,fProbenSatz);
end;

procedure TPA_NachtragenForm.edArchivKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  mOk : Boolean;
begin
  if Key = VK_RETURN
  then begin
    fArchivMj := GetMonatJahr(edArchiv.Text);
    mOk := fArchivMj = 0;

    if (fArchivMj > 0)
    and (ArchivExists(fArchivMj)=false)
    then ZurInfo('Archiv '+GiveMonatStr(fArchivMj)+' ex. nicht.')
    else begin
      OpenArchiv(fArchivMj);
      mOk := true;
    end;

    edPI.Enabled := mOk;
    if edPI.Enabled
    then edPI.SetFocus;
  end;
end;

procedure TPA_NachtragenForm.edPIKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  I: Integer;
  mFaktuSatzNr: Integer;
  mFaSatz: FaktuType;
begin
  if Key = VK_RETURN
  then begin
    FillChar(fProbenSatz,SizeOf(fProbenSatz),0);
    if (fArchivMJ = 0)
    then begin
      fProbenSatzNr :=ProbPiVz.ReadStr(edPI.Text);
      LoadProbe(fProbenSatzNr,fProbenSatz);
    end
    else begin
      fProbenSatzNr:=ArProbPiVz.ReadStr(edPI.Text);
      LoadArProbe(fProbenSatzNr,fProbenSatz);
    end;//if

    if(Trim(TProbe.Static_GetPI(fProbenSatz)) = '')
    then LadisMessage('PI nicht gefunden!')
    else begin
      Init;
      ProbeManager.ProbeData.mtPA_Nachtragen.First();
      for I := 1 to Length(fProbenSatz.PruefAuftrag)
      do begin
        if(fProbenSatz.PruefAuftrag[i].Art > 0)
        then begin
          ProbeManager.ProbeData.mtPA_Nachtragen.Locate('LfdNr',i,[]);
          ProbeManager.ProbeData.mtPA_Nachtragen.Edit;
          ProbeManager.ProbeData.mtPA_Nachtragen['PruefauftragPA'] := fProbenSatz.PruefAuftrag[i].PaNr;
          mFaktuSatzNr := FaktuVz.ReadInt(fProbenSatz.PruefAuftrag[i].PaNr);

          if(mFaktuSatzNr > 0)
          then begin
            FillChar(mFaSatz,SizeOf(mFaSatz),0);
            fSeek(fFaktu,mFaktuSatzNr);
            fRead(fFaktu,mFaSatz);
            ProbeManager.ProbeData.mtPA_Nachtragen['FaktuPA'] := mFaSatz.PaNr;
            ProbeManager.ProbeData.mtPA_Nachtragen['RechNr'] := mFaSatz.RechNr;
            ProbeManager.ProbeData.mtPA_Nachtragen['FaktuKundeNr'] := mFaSatz.KuNr;
          end;//if

          FillChar(fPruefSatz, Sizeof(fPruefSatz),0);
          if (fArchivMJ=0)
          then begin
            fPruefSatzNr := PruefVz.ReadStr(GetPruefKey(fProbenSatz.PIDat,
                                                        fProbenSatz.PiLfd,
                                                        i));
            GetPruefung(fProbenSatz.PIDat,
                        fProbenSatz.PILfd,
                        i,
                        fPruefSatz);

          end
          else begin
            fPruefSatzNr := ArProbPiVz.ReadStr(GetPruefKey(fProbenSatz.PIDat,
                                                           fProbenSatz.PiLfd,
                                                           i));
            GetArPruefung(fProbenSatz.PIDat,
                          fProbenSatz.PILfd,
                          i,
                          fPruefSatz);
          end;
          ProbeManager.ProbeData.mtPA_Nachtragen['PruefPA'] := fPruefSatz.PaNr;
          ProbeManager.ProbeData.mtPA_Nachtragen.Post;
        end;
      end;//for
      grdPA.Enabled := true;
      btnSave.Enabled := true;
      ProbeManager.ProbeData.mtPA_Nachtragen.First();
    end;
  end;
end;

procedure TPA_NachtragenForm.FormShow(Sender: TObject);
begin
  PostMessage(Handle,cOnAfterShow,0,0);
end;

procedure TPA_NachtragenForm.OnAftershow(var Msg: TMessage);
begin
  Init;
end;

procedure TPA_NachtragenForm.Init;
var
  I: Integer;
begin
  grdPA.Enabled := false;
  btnSave.Enabled := false;

  srcPA.DataSet := ProbeManager.ProbeData.mtPA_Nachtragen;
  ProbeManager.ProbeData.mtPA_Nachtragen.Open;
  ProbeManager.ProbeData.mtPA_Nachtragen.EmptyDataSet;

  for I := 1 to MaxPruefAuftrag
  do begin
    ProbeManager.ProbeData.mtPA_Nachtragen.Append();
    ProbeManager.ProbeData.mtPA_Nachtragen['LfdNr'] := i;
    ProbeManager.ProbeData.mtPA_Nachtragen.Post();
  end;//for
  ProbeManager.ProbeData.mtPA_Nachtragen.First();
end;

end.
