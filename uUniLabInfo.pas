unit uUniLabInfo;

interface

uses
  uStapelVerarbeitung, SysUtils, Forms, System.Classes, ExtCtrls, Typen, Messages, Windows,
  ImpExp,uUniLabCSV,ProbVor1;
type
  TUniLabImport = class(TStapelVerarbeitungF)
  private
    FUniLabManager : TUniLabCSV;
    FProbVor : TProbenVorabfrage;
    FprpMsgHandle : THandle;
  protected
  public
    constructor Create(aOwner : TComponent);reintroduce;
    destructor Destroy;override;
    /// <url>element://model:project::Ladis/design:node:::8ccn7gpv4mi_n</url>
    procedure doImport(sender: TObject);
    property prpMsgHandle : THandle read FprpMsgHandle write FprpMsgHandle;
  end;


implementation


constructor TUniLabImport.Create(aOwner : TComponent);
begin
  inherited Create(aOwner);
  // Freigabe erfolgt über "Close"
  FProbVor := TProbenVorabfrage.Create(self);
  FUniLabManager := TUniLabCSV.Create(TImpExpParaUniLab.Create(self.addMessage,
                                                               self.AddJob,
                                                               self.RemoveJob));
  prpMaxZeilen := FUniLabManager.prpMaxInfoZeilen;
  self.OnClose := nil;
  self.mmScan.Enabled := true;
  self.mmFehler.Enabled := true;
  self.mmErfolg.Enabled := true;
  self.btnExecute.OnClick := doImport;
  self.btnExecute.Caption := 'Importieren';
  self.btnExecute.Visible := true;
  self.btnClose.Visible := false;
  self.Width := 1300;
  self.pnErfolg.Width := Width div 2;
  self.lbJob.Caption := 'Datei';
  self.Position := poScreenCenter;
  self.InitForm;
end;

destructor TUniLabImport.Destroy;
begin
  FUniLabManager.Free;
  inherited Destroy;
end;

procedure TUniLabImport.doImport(sender : TObject);
begin
  try
    FUniLabManager.Import(TImpExpParaUniLab.Create(self.addMessage,
                                                   self.AddJob,
                                                   self.RemoveJob));
    PostMessage(prpMsgHandle,cUniLabRefresh,0,0);
  except
    on E : EImpExp do
      self.addMessage(E.Message, TInfoTyp.Fehler);
  end;
end;

end.
