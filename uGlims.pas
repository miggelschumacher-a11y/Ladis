unit uGlims;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uStringlistEx, Data.DB, Data.Win.ADODB, uPruefsatz, Typen, uMessageReceiver;

type
  EGLimsImport = class(Exception)
  end;

  IGLimsImport = interface(IInterface)
    procedure Import; stdcall;
    function GetFehlerListe: TStringlistEx; stdcall;
    function GetInfo: TStringlistEx; stdcall;
    property FehlerListe: TStringlistEx read GetFehlerListe;
    property Info: TStringlistEx read GetInfo;
  end;

  TGlims = class(TInterfacedObject)
  private
      fMsgWin: THandle;
      fUeberschreiben: Boolean;
    procedure CheckFieldIntDataType(const aFieldname: string; aDataset: TDataSet);
  protected
      fInfo: TStringlistEx;
      fFehlerListe: TStringlistEx;
      fImportTitel: string;
    const
      cImportiert = 'Importiert -> ';
      cPauseTime = 50;
    var
      fMessageReveiver: TMessageReceiver;
    const
      cKeinImport = 'Kein Import -> ';
      cNeuerDatenSatz = '(Neu angelegt)';
      cUeberschrieben = '(Überschrieben)';
      cIsFehler = true;
    var
      fDB: TADOConnection;
      fSaveAction: TSaveAction;
    procedure CheckDataTypes(aDataset: TDataSet); virtual;
    procedure LockFailPrc(Sender: TObject; const aInfo: string); virtual; abstract;
    procedure WndProc(var msg : TMessage);
    function MakeInfo(const aText: string; aSiteID: Integer; const aGlimsSchema: string; aGlimsSampleNr, aGlimsTestNr: Integer): string;
    procedure LogImportEnde; virtual;
    procedure LogImportStart; virtual;
    procedure ManageInfo(const aText: string; aIsFehler: Boolean); virtual;
    procedure PrepImport; virtual; abstract;
  public
    constructor Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean); reintroduce;
    destructor Destroy; override;
    function GetInfo: TStringlistEx; stdcall;
    function GetFehlerListe: TStringlistEx; stdcall;
    procedure DoImport; virtual;
    procedure Execute; virtual; abstract;
    property Info: TStringlistEx read GetInfo;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property Ueberschreiben: Boolean read fUeberschreiben write fUeberschreiben;
    property FehlerListe: TStringlistEx read GetFehlerListe;
  end;


implementation


{
****************************************************************************************************************************************************************************************************************************************************** TGlims ******************************************************************************************************************************************************************************************************************************************************
}
constructor TGlims.Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean);
begin
  inherited Create;
  fInfo := TStringlistEx.Create;
  fDB := TADOConnection.Create(nil);
  fDB.ConnectionString := aConnectionString;
  fDB.LoginPrompt := false;
  fMsgWin := aMsgWin;
  fUeberschreiben := aUeberschreiben;
  fFehlerListe := TStringlistEx.Create();
  fMessageReveiver := TMessageReceiver.Create(WndProc);
end;

destructor TGlims.Destroy;
begin
  FreeAndNil(fMessageReveiver);
  FreeAndNil(fFehlerListe);
  FreeAndNil(fDB);
  FreeAndNil(fInfo);
  inherited Destroy;
end;

procedure TGlims.CheckDataTypes(aDataset: TDataSet);
begin
// Muss noch geprueft werden
exit;
  CheckFieldIntDataType('PiNr',aDataset);
  CheckFieldIntDataType('Ulfd',aDataset);
  CheckFieldIntDataType('SiteID',aDataset);
  CheckFieldIntDataType('GLIMS_TestNumber',aDataset);
  CheckFieldIntDataType('GLIMS_SampleNumber',aDataset);
end;

procedure TGlims.CheckFieldIntDataType(const aFieldname: string; aDataset: TDataSet);
var
  mDummy: Integer;
  mFehlerInfo : TStringlist;
begin
  mFehlerInfo := TStringlist.Create;
  try
    if not TryStrToInt(aDataset.FieldByName(aFieldname).AsString, mDummy) then begin
      mFehlerInfo.Add(Format('Feld: "%s" -> Integer erwartet. "%s" gefunden!',[aFieldName, aDataset.FieldByName(aFieldname).AsString]));
      mFehlerInfo.Add(Format('GLIMS_Schema: %s',[aDataset.FieldByName('GLIMS_Schema').AsString]));
      mFehlerInfo.Add(Format('GLIMS_SampleNumber: %s',[aDataset.FieldByName('GLIMS_SampleNumber').AsString]));
      mFehlerInfo.Add(Format('GLIMS_TestNumber: %s',[aDataset.FieldByName('GLIMS_TestNumber').AsString]));
      mFehlerInfo.Add(Format('PINr: %s',[aDataset.FieldByName('PINr').AsString]));
      mFehlerInfo.Add(Format('Ulfd: %s',[aDataset.FieldByName('Ulfd').AsString]));
      raise EGLimsImport.Create(mFehlerInfo.Text);
    end;
  finally
    mFehlerInfo.Free;
  end;
end;

procedure TGlims.DoImport;
begin
  fSaveAction := TSaveAction.svaNone;
  try
    // Virtuell
    LogImportStart;
    // Abstract
    PrepImport;
    // Abstract
    Execute;
  finally
    // Virtuell
    LogImportEnde;
  end;//finally
end;

function TGlims.GetFehlerListe: TStringlistEx;
begin
  result := fFehlerListe;
end;

function TGlims.GetInfo: TStringlistEx;
begin
  result := fInfo;
end;

procedure TGlims.LogImportEnde;
var
  s : string;
begin
  s := FormatDateTime('dd.mm.yyyy hh:nn:ss', now) + ' --- Import-Ende';
  if Trim(fImportTitel) <> '' then
    s := s + ' --- ' + fImportTitel;

  ManageInfo(s,not cIsFehler);
  ManageInfo('',not cIsFehler);
end;

procedure TGlims.LogImportStart;
var
  s : string;
begin
  s := FormatDateTime('dd.mm.yyyy hh:nn:ss', now) + ' --- Import-Start';
  if Trim(fImportTitel) <> '' then
    s := s + ' --- ' + fImportTitel;

  if Ueberschreiben then
    s := s + ' (Mit Überschreiben)'
  else
    s := s + ' (Ohne Überschreiben)';

  ManageInfo(s,not cIsFehler);
end;

function TGlims.MakeInfo(const aText: string; aSiteID: Integer; const aGlimsSchema: string; aGlimsSampleNr, aGlimsTestNr: Integer): string;
begin
  result := Format( cKeinImport + 'SiteID/GlIMS_Schema/GLIMS_SampleNumber/GLIMS_TestNumber "%d/%s/%d/%d" -> %s!',[aSiteID,aGlimsSchema,aGlimsSampleNr,aGlimsTestNr ,aText])
end;

procedure TGlims.ManageInfo(const aText: string; aIsFehler: Boolean);
begin
  Info.Add(aText);

  if aIsFehler then
     FehlerListe.add(aText);

  PostMessage(MsgWin, cOnImportAusGLIMS, Integer(PChar(aText)),0);
  Application.ProcessMessages;
end;

procedure TGlims.WndProc(var msg : TMessage);
begin
  case Msg.msg of
    // MS 30.10.2020
    // Diese Nachricht kommt von NetzIo.NetLock
    cMsgInfo: LockFailPrc(nil, '');
  end;
end;



end.
