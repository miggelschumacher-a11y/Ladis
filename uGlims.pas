unit uGlims;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uStringlistEx, Data.DB, Data.Win.ADODB, uPruefsatz, Typen, uMessageReceiver,
  uGlimsErrorLogDB;

type
  EGLimsImport = class(Exception)
  end;

  IGLimsImport = interface(IInterface)
    procedure Import; stdcall;
    function GetFehlerListe: TStringlistEx; stdcall;
    function GetInfo: TStringlistEx; stdcall;
    function GetImportProtFooter: string;
    function GetImportProtHeader: string;
    function GetStartzeit: TDateTime; stdcall;
    procedure SetStartzeit(Value: TDateTime); stdcall;
    property FehlerListe: TStringlistEx read GetFehlerListe;
    property Info: TStringlistEx read GetInfo;
    property ImportProtFooter: string read GetImportProtFooter;
    property ImportProtHeader: string read GetImportProtHeader;
    property Startzeit: TDateTime read GetStartzeit write SetStartzeit;
  end;

  TGlims = class(TInterfacedObject)
  private
      fMsgWin: THandle;
      fUeberschreiben: Boolean;
      fStartzeit: TDateTime;
      fSiteID: Integer;
      fGlimsErrorLogDB: TGlimsErrorLogDB;
    procedure CheckFieldIntDataType(const aFieldname: string; aDataset: TDataSet);
  protected
      fImportProtHeader: string;
      fInfo: TStringlistEx;
      fFehlerListe: TStringlistEx;
      fImportTitel: string;
    const
      cImportiert = 'Importiert -> ';
      cPauseTime = 0;
    var
      fMessageReveiver: TMessageReceiver;
    const
      cKeinImport = 'Kein Import -> ';
      cNeuerDatenSatz = '(Neu angelegt)';
      cUeberschrieben = '(Überschrieben)';
    var
      fDB: TADOConnection;
      fSaveAction: TSaveAction;
      fImportTabelle: string;
    procedure PrepWhereSiteID(aSql: TStringlistEx);
    procedure CheckDataTypes(aDataset: TDataSet); virtual;
    procedure LockFailPrc(Sender: TObject; const aInfo: string); virtual; abstract;
    procedure WndProc(var msg: TMessage);
    function MakeInfo(const aText: string; aSiteID: Integer; const aGlimsSchema: string; aGlimsSampleNr, aGlimsTestNr: Integer): string;
    procedure LogImportEnde; virtual;
    procedure LogImportStart; virtual;
    procedure ManageInfo(const aText: string; aInsertAtIndex: Integer = -1); virtual;
    procedure ManageError(const aText: string; aInsertAtIndex: Integer = -1); overload; virtual;
    procedure ManageError(const aText: string; aSiteID: Integer; const aGlimsSchema: string; aGlimsSampleNr, aGlimsTestNr, aGlimsClientId: Integer; aImportDatetime: TDatetime; aImportFail0: Integer; const aTableName: string; aAnalyseNr: Integer; const aPiNr: string; aULfd, aParaNr: integer; aInsertAtIndex: Integer = -1); overload; virtual;
    procedure PrepImport; virtual; abstract;
    function GetImportProtHeader: string;
    function GetImportProtFooter: string;
    function GetStartzeit: TDateTime;
    procedure SetStartzeit(Value: TDateTime);
    procedure DoSiteID(aQuery: TADOQuery);
  public
    constructor Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean; const aImportTitel: string; aSiteID: Integer); reintroduce;
    destructor Destroy; override;
    function GetInfo: TStringlistEx; stdcall;
    function GetFehlerListe: TStringlistEx; stdcall;
    procedure DoImport; virtual;
    procedure Execute; virtual; abstract;
    property Info: TStringlistEx read GetInfo;
    property MsgWin: THandle read fMsgWin write fMsgWin;
    property Ueberschreiben: Boolean read fUeberschreiben write fUeberschreiben;
    property FehlerListe: TStringlistEx read GetFehlerListe;
    property ImportProtHeader: string read fImportProtHeader;
    property ImportProtFooter: string read GetImportProtFooter;
    property Startzeit: TDateTime read GetStartzeit write SetStartzeit;
    property SiteID: Integer read fSiteID;
    property GlimsErrorLogDB: TGlimsErrorLogDB read fGlimsErrorLogDB write fGlimsErrorLogDB;
    property ImportTabelle: string read fImportTabelle;
  end;

implementation

uses Sonstig;

{
  ****************************************************************************************************************************************************************************************************************************************************** TGlims ******************************************************************************************************************************************************************************************************************************************************
}
{
****************************************************************************************************************************************************************************************************************************************************** TGlims ******************************************************************************************************************************************************************************************************************************************************
}
constructor TGlims.Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean; const aImportTitel: string; aSiteID: Integer);
begin
  inherited Create;
  fSiteID := aSiteID;
  fInfo := TStringlistEx.Create;
  fDB := TADOConnection.Create(nil);
  fDB.ConnectionString := aConnectionString;
  fDB.LoginPrompt := false;
  fMsgWin := aMsgWin;
  fUeberschreiben := aUeberschreiben;
  fFehlerListe := TStringlistEx.Create();
  fMessageReveiver := TMessageReceiver.Create(WndProc);

  fImportTitel := aImportTitel;
  fImportProtHeader := FormatDateTime('dd.mm.yyyy hh:nn:ss', now) + ' --- Import-Start';
  if Trim(fImportTitel) <> ''
  then fImportProtHeader := fImportProtHeader + ' --- ' + fImportTitel;

  if Ueberschreiben
  then fImportProtHeader := fImportProtHeader + ' (Mit Überschreiben)'
  else fImportProtHeader := fImportProtHeader + ' (Ohne Überschreiben)';

  fGlimsErrorLogDB := TGlimsErrorLogDB.Create(aConnectionString);
end;

destructor TGlims.Destroy;
begin
  FreeAndNil(fGlimsErrorLogDB);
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
  CheckFieldIntDataType('PiNr', aDataset);
  CheckFieldIntDataType('Ulfd', aDataset);
  CheckFieldIntDataType('SiteID', aDataset);
  CheckFieldIntDataType('GLIMS_TestNumber', aDataset);
  CheckFieldIntDataType('GLIMS_SampleNumber', aDataset);
end;

procedure TGlims.CheckFieldIntDataType(const aFieldname: string; aDataset: TDataSet);
var
  mDummy: Integer;
  mFehlerInfo: TStringlist;
begin
  mFehlerInfo := TStringlist.Create;
  try
    if not TryStrToInt(aDataset.FieldByName(aFieldname).AsString, mDummy) then
    begin
      mFehlerInfo.Add(Format('Feld: "%s" -> Integer erwartet. "%s" gefunden!',[aFieldname, aDataset.FieldByName(aFieldname).AsString]));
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
  // Abstract
  PrepImport;
  // Abstract
  Execute;
end;

procedure TGlims.DoSiteID(aQuery: TADOQuery);
var
  mPara: TParameter;
begin
  mPara := aQuery.Parameters.FindParam('SiteID');
  if (mPara <> nil) then
  begin
    mPara.Direction := TParameterDirection.pdInput;
    mPara.DataType := TFieldType.ftInteger;
    mPara.Value := SiteID;
  end;
end;

function TGlims.GetFehlerListe: TStringlistEx;
begin
  result := fFehlerListe;
end;

function TGlims.GetImportProtFooter: string;
begin
  result := FormatDateTime('dd.mm.yyyy hh:nn:ss', now) + ' --- Import-Ende';
  if (Trim(fImportTitel) <> '') then
    result := result + ' --- ' + fImportTitel;
end;

function TGlims.GetImportProtHeader: string;
begin
  result := FormatDateTime('dd.mm.yyyy hh:nn:ss', now) + ' --- Import-Start';
  if (Trim(fImportTitel) <> '') then
    result := result + ' --- ' + fImportTitel;
end;

function TGlims.GetInfo: TStringlistEx;
begin
  result := fInfo;
end;

function TGlims.GetStartzeit: TDateTime;
begin
  result := fStartzeit;
end;

procedure TGlims.LogImportEnde;
begin
  ManageInfo(ImportProtFooter);
  ManageInfo('');
end;

procedure TGlims.LogImportStart;
begin
  ManageInfo(fImportProtHeader, 0);
end;

function TGlims.MakeInfo(const aText: string; aSiteID: Integer; const aGlimsSchema: string; aGlimsSampleNr, aGlimsTestNr: Integer): string;
begin
  result := Format(cKeinImport + 'SiteID/GlIMS_Schema/GLIMS_SampleNumber/GLIMS_TestNumber "%d/%s/%d/%d" -> %s!',
                   [aSiteID, aGlimsSchema, aGlimsSampleNr, aGlimsTestNr, aText])
end;

procedure TGlims.ManageError(const aText: string; aInsertAtIndex: Integer = -1);
begin
  if (aInsertAtIndex > -1)
  then FehlerListe.Insert(aInsertAtIndex, aText)
  else FehlerListe.Add(aText);

  ManageInfo(aText, aInsertAtIndex);
end;

procedure TGlims.ManageError(const aText: string; aSiteID: Integer; const aGlimsSchema: string; aGlimsSampleNr, aGlimsTestNr, aGlimsClientId: Integer; aImportDatetime: TDatetime; aImportFail0: Integer; const aTableName: string; aAnalyseNr: Integer; const aPiNr: string; aULfd, aParaNr: integer; aInsertAtIndex: Integer = -1);
begin
  ManageError(aText, aInsertAtIndex);
  fGlimsErrorLogDB.SaveError( aImportDatetime,
                              aImportFail0,
                              aTableName,
                              aSiteID,
                              aGlimsSchema,
                              aGlimsSampleNr,
                              aGlimsTestNr,
                              aGlimsClientId,
                              aPiNr,
                              aULfd,
                              aParaNr,
                              aAnalyseNr);
end;

procedure TGlims.ManageInfo(const aText: string; aInsertAtIndex: Integer = -1);
begin
  if (aInsertAtIndex > -1)
  then Info.Insert(aInsertAtIndex, aText)
  else Info.Add(aText);

  PostMessage(MsgWin, cOnImportAusGLIMS, Integer(PChar(aText)), 0);
  Application.ProcessMessages;
end;

procedure TGlims.PrepWhereSiteID(aSql: TStringlistEx);
begin
  aSql.Add('and SiteID = :SiteID');
end;

procedure TGlims.SetStartzeit(Value: TDateTime);
begin
  fStartzeit := Value;
end;

procedure TGlims.WndProc(var msg: TMessage);
begin
  case msg.msg of
    // MS 30.10.2020
    // Diese Nachricht kommt von NetzIo.NetLock
    cMsgInfo:
      LockFailPrc(nil, '');
  end;
end;

end.
