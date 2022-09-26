unit uInfoTextManager;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  InfoText, System.Generics.Collections, System.Generics.Defaults;

type
  TIgnorFn = function (const aDateiname: string): Boolean of object;
  TInfoFn = reference to procedure;

  TProgressbarAction = (pbaStart, pbaProgress, pbaEnd);
  TProgressbarHelper = class(TObject)
  private
    fInfoTextID: Integer;
    fMax: Integer;
    fInfo: string;
    fUntenText: string;
    fAbbruchFn: TNotifyEvent;
    fNeuMax: Boolean;
    fCountUp: Boolean;
    fStepCount: Integer;
  public
    constructor Create(aInfoTextID: Integer; aAbbruchFn: TNotifyEvent = nil);
    property Max: Integer read fMax write fMax;
    property NeuMax: Boolean read fNeuMax write fNeuMax;
    property CountUp: Boolean read fCountUp write fCountUp;
    property Info: string read fInfo write fInfo;
    property UntenText: string read fUntenText write fUntenText;
    property InfoTextID: Integer read fInfoTextID;
    property StepCount: Integer read fStepCount write fStepCount;
    property AbbruchFn: TNotifyEvent read fAbbruchFn write fAbbruchFn;
  end;

  IInfoText = interface(IInterface)
    function IsInfo(aID: Integer): IInfoText; stdcall;
    procedure SetMax(aMaxWert: Integer; const aTextUnten: string); stdcall;
    procedure SetText(const aTextOben: string); stdcall;
    procedure SetTextUnten(const aText: string); stdcall;
    procedure Up(aStepAdd: integer = 0); stdcall;
    procedure Show; stdcall;
  end;

  TInfoText = class(TInterfacedObject, IInfoText)
  private
    fInfoForm: TInfoTextAnzeige;
    fID: Integer;
  public
    constructor Create(aID: Integer; aAbbruchFn: TNotifyEvent = nil);
    destructor Destroy; override;
    function IsInfo(aID: Integer): IInfoText; stdcall;
    procedure SetMax(aMaxWert: Integer; const aTextUnten: string); stdcall;
    procedure SetText(const aTextOben: string); stdcall;
    procedure Up(aStepAdd: integer = 0); stdcall;
    procedure Show; stdcall;
    procedure SetTextUnten(const aText: string); stdcall;
  end;

  TInfoTextManager = class(TList<IInfoText>)
  public
    function Find(aInfoTextID: Integer): IInfoText; overload;
    function Find(aInfoTextID: Integer; out aInfoText: IInfoText): Boolean; overload;
    procedure SetMax(aInfoTextID, aMaxWert: Integer; const aTextUnten: string); stdcall;
    procedure SetText(aInfoTextID: Integer; const aTextOben: string); stdcall;
    procedure SetTextUnten(aInfoTextID: Integer; const aTextUnten: string); stdcall;
    procedure Up(aInfoTextID: Integer; aStepAdd: Integer = 1); stdcall;
    procedure Show(aInfoTextID: Integer); stdcall;
    procedure Delete(aInfoTextID: Integer); reintroduce;
  end;

implementation

{
************************************************************************************************************************************************************************************************************************************************ TProgressbarHelper ************************************************************************************************************************************************************************************************************************************************
}
constructor TProgressbarHelper.Create(aInfoTextID: Integer; aAbbruchFn: TNotifyEvent = nil);
begin
  inherited Create;
  fInfoTextID := aInfoTextID;
  fAbbruchFn := aAbbruchFn;
  CountUp := true;
  fStepCount := 1;
end;

{
**************************************************************************************************************************************************************************************************************************************************** TInfoText *****************************************************************************************************************************************************************************************************************************************************
}
constructor TInfoText.Create(aID: Integer; aAbbruchFn: TNotifyEvent = nil);
begin
  inherited Create;
  fInfoForm := TInfoTextAnzeige.Create(Application);
  fInfoForm.Position := TPosition.poScreenCenter;

  if Assigned(aAbbruchFn)
  then begin
    fInfoForm.pnAbbruch.Visible := true;
    fInfoForm.Height := fInfoForm.Height + fInfoForm.pnAbbruch.Height;
    fInfoForm.btnAbbruch.OnClick := aAbbruchFn;
  end
  else
    fInfoForm.pnAbbruch.Visible := false;

  fID := aID;
end;

destructor TInfoText.Destroy;
begin
  FreeAndNil(fInfoForm);
  inherited Destroy;
end;

function TInfoText.IsInfo(aID: Integer): IInfoText;
begin
  if(aID = fID)then
    result := self
  else
    result := nil;
end;

procedure TInfoText.SetMax(aMaxWert: Integer; const aTextUnten: string);
begin
  fInfoForm.SetMax(aMaxWert, aTextUnten);
end;

procedure TInfoText.SetText(const aTextOben: string);
begin
  fInfoForm.SetText(aTextOben);
end;

procedure TInfoText.SetTextUnten(const aText: string);
begin
  fInfoForm.Info.Caption := aText;
end;

procedure TInfoText.Show;
begin
  fInfoForm.Show;
end;

procedure TInfoText.Up(aStepAdd: integer = 0);
begin
  fInfoForm.Up(aStepAdd);
end;

{
************************************************************************************************************************************************************************************************************************************************* TInfoTextManager *************************************************************************************************************************************************************************************************************************************************
}
procedure TInfoTextManager.Delete(aInfoTextID: Integer);
var
  mFindInfoText: IInfoText;
begin
  mFindInfoText := Find(aInfoTextID);
  if Assigned(mFindInfoText) then
    Remove(mFindInfoText);
end;

function TInfoTextManager.Find(aInfoTextID: Integer): IInfoText;
var
  I: Integer;
begin
  result := nil;
  for I := 0 to count-1 do begin
    result := self.Items[i].IsInfo(aInfoTextID);
    if Assigned(result) then
      break;
  end;
end;

function TInfoTextManager.Find(aInfoTextID: Integer; out aInfoText: IInfoText): Boolean;
begin
  aInfoText := Find(aInfoTextID);
  result := Assigned(aInfoText);
end;

procedure TInfoTextManager.SetMax(aInfoTextID, aMaxWert: Integer; const aTextUnten: string);
var
  mInfoText : IInfoText;
begin
  if not Find(aInfoTextID,mInfoText) then
    exit;

  mInfoText.SetMax(aMaxWert, aTextUnten);
end;

procedure TInfoTextManager.SetText(aInfoTextID: Integer; const aTextOben: string);
var
  mInfoText : IInfoText;
begin
  if not Find(aInfoTextID,mInfoText) then
    exit;

  mInfoText.SetText(aTextOben);
end;

procedure TInfoTextManager.SetTextUnten(aInfoTextID: Integer; const aTextUnten: string);
var
  mInfoText : IInfoText;
begin
  if not Find(aInfoTextID,mInfoText) then
    exit;

  mInfoText.SetTextUnten(aTextUnten);
end;

procedure TInfoTextManager.Show(aInfoTextID: Integer);
var
  mInfoText : IInfoText;
begin
  if not Find(aInfoTextID,mInfoText) then
    exit;

  mInfoText.Show;
end;

procedure TInfoTextManager.Up(aInfoTextID: Integer; aStepAdd: Integer = 1);
var
  mInfoText : IInfoText;
begin
  if not Find(aInfoTextID,mInfoText)
  then  exit;

  mInfoText.Up(aStepAdd);
end;




end.
