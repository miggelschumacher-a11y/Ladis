unit uGlimsAnsprechPartner;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uGlims, uStringlistEx, Data.DB, Data.Win.ADODB, Typen, uAnsprechpartner;

type
  TGlimsAnsprechPartner = class(TGlims, IGLimsImport)
  private
    fD_Proc: TADOStoredProc;
    fqGlimsAnsprechPartner: TADOQuery;
    fSelectAnsprechpartner: TStringlistEx;
    {{
    Wenn keine eigene DB-Connection verwendet wird, erfolgt auch keine Speicherfreigabe.
    }
    procedure Init(aConnection : TAdoConnection);
  protected
    fProblemListe: TAnsprechpartnerListe;
    procedure PrepImport; override;
  public
    constructor Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean); reintroduce;
    constructor CreateMitParaDB(aMsgWin: THandle; aUeberschreiben: Boolean; aConnection: TAdoConnection); reintroduce;
    destructor Destroy; override;
    procedure Import; stdcall;
    function OpenAnsprechpartner(aGLIMS_ClientId: Integer): Boolean;
    //1 Laedt die Ansprechpartner eines Kunden
    procedure LadeKundeAnsprechpartner(aGLIMS_ClientId: Integer; var aLadisKunde: KundenType); overload;
    procedure Delete(aGLIMS_SiteID: integer; const aGLIMS_ClientId: Integer; aGLIMS_ContactId: Integer);
    //1 Laedt die Ansprechpartner eines Kunden
    class procedure StaticLadeKundeAnsprechpartner(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean; aGLIMS_ClientId: Integer; var aLadisKunde: KundenType); overload; static;
    //1 Laedt die Ansprechpartner eines Kunden
    procedure LadeKundeAnsprechpartner(aGLIMS_ClientId: Integer; aAnsprechpartnerListe: TAnsprechpartnerListe; aKundeNr: Integer); overload;
  end;


implementation

uses
  Sonstig, Math;

{
********************************************************************************************************************************************************************************************************************************************** TGlimsAnsprechPartner ***********************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsAnsprechPartner.Create(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean);
begin
  inherited Create(aConnectionString,aMsgWin,aUeberschreiben,'Ansprechpartner');
  Init(fDB);
end;

constructor TGlimsAnsprechPartner.CreateMitParaDB(aMsgWin: THandle; aUeberschreiben: Boolean; aConnection: TAdoConnection);
begin
  inherited Create(aConnection.ConnectionString,aMsgWin,aUeberschreiben,'Ansprechpartner');
  // DB-Connection wird sofort wieder freigegeben.
  FreeAndNil(fDB);
  // DB-Connection wird mit Parameter "aConnection" gesetzt.
  Init(aConnection);
end;

destructor TGlimsAnsprechPartner.Destroy;
begin
  FreeAndNil(fD_Proc);
  FreeAndNil(fProblemListe);
  FreeAndNil(fqGlimsAnsprechPartner);
  inherited Destroy;
end;

procedure TGlimsAnsprechPartner.Delete(aGLIMS_SiteID: integer; const aGLIMS_ClientId: Integer; aGLIMS_ContactId: Integer);
begin
  fD_Proc.Parameters.ParamByName('@SiteID').Value := aGLIMS_SiteID;
  fD_Proc.Parameters.ParamByName('@GLIMS_ClientId').Value := aGLIMS_ClientId;
  fD_Proc.Parameters.ParamByName('@GLIMS_ContactId').Value := aGLIMS_ContactId;
  fD_Proc.ExecProc;
end;

procedure TGlimsAnsprechPartner.Import;
begin
  DoImport;
end;

{{
Wenn keine eigene DB-Connection verwendet wird, erfolgt auch keine Speicherfreigabe.
}
procedure TGlimsAnsprechPartner.Init(aConnection : TAdoConnection);
begin
  // SQL-Select Command
  fSelectAnsprechpartner := TStringlistEx.Create();
  fSelectAnsprechpartner.Add('Select');
  fSelectAnsprechpartner.Add(' SiteID');
  fSelectAnsprechpartner.Add(',GLIMS_ClientId');
  fSelectAnsprechpartner.Add(',GLIMS_ContactId');
  fSelectAnsprechpartner.Add(',ChangedOn');
  fSelectAnsprechpartner.Add(',Nummer');
  fSelectAnsprechpartner.Add(',AnspPos');
  fSelectAnsprechpartner.Add(',Deaktiviert');
  fSelectAnsprechpartner.Add(',Titel');
  fSelectAnsprechpartner.Add(',Vorname');
  fSelectAnsprechpartner.Add(',Name');
  fSelectAnsprechpartner.Add(',Telefon');
  fSelectAnsprechpartner.Add(',Telefax');
  fSelectAnsprechpartner.Add(',Handy');
  fSelectAnsprechpartner.Add(',eMail');
  fSelectAnsprechpartner.Add(',Notiz');
  fSelectAnsprechpartner.Add('FROM TOLaDIS_Ansprechpartner_V');
  fSelectAnsprechpartner.Add('where GLIMS_ClientId = :GLIMS_ClientId');
  // ADO-Query
  fqGlimsAnsprechPartner := TADOQuery.Create(nil);
  fqGlimsAnsprechPartner.Connection := aConnection;
  fqGlimsAnsprechPartner.SQL.Assign(fSelectAnsprechpartner);
  fqGlimsAnsprechPartner.Parameters.ParamByName('GLIMS_ClientId').DataType := TFieldType.ftInteger;
  fqGlimsAnsprechPartner.Parameters.ParamByName('GLIMS_ClientId').Direction := TParameterDirection.pdInput;
  // Speicher fuer Liste
  fProblemListe := TAnsprechpartnerListe.Create();

  fD_Proc := TADOStoredProc.Create(nil);
  fD_Proc.Connection := aConnection;
  fD_Proc.ProcedureName := 'D_TOLaDIS_Ansprechpartner_V';
  fD_Proc.Parameters.Refresh;
end;

//1 Laedt die Ansprechpartner eines Kunden
procedure TGlimsAnsprechPartner.LadeKundeAnsprechpartner(aGLIMS_ClientId: Integer; var aLadisKunde: KundenType);
var
  mAnsprechpartnerListe: TAnsprechpartnerListe;
  I: Integer;
begin
  mAnsprechpartnerListe := TAnsprechpartnerListe.Create;
  try
    LadeKundeAnsprechpartner(aGLIMS_ClientId, mAnsprechpartnerListe, aLadisKunde.Nummer);
    for I := 0 to Math.Min(mAnsprechpartnerListe.Count - 1, cMaxLadisAnsprechPartner-1)
    do aLadisKunde.Ansprechpartner[i+1] := mAnsprechpartnerListe[i-1].LadisAnsprechPartner;
  finally
    mAnsprechpartnerListe.Free;
  end;
end;

//1 Laedt die Ansprechpartner eines Kunden
procedure TGlimsAnsprechPartner.LadeKundeAnsprechpartner(aGLIMS_ClientId: Integer; aAnsprechpartnerListe: TAnsprechpartnerListe; aKundeNr: Integer);
var
  mLadisAnsprechPartner: TLadisAnsprechPartner;
  s : string;
begin
  aAnsprechpartnerListe.Clear;
  if OpenAnsprechpartner(aGLIMS_ClientId)
  then begin
    fqGlimsAnsprechPartner.First;
    while (not fqGlimsAnsprechPartner.eof
    and (aAnsprechpartnerListe.Count < cMaxLadisAnsprechPartner))
    do begin
      FillChar(mLadisAnsprechPartner,SizeOf(mLadisAnsprechPartner),0);
      // Anrede
      s := Trim(fqGlimsAnsprechPartner.FieldByName('Titel').AsString);
      SetStr(s,mLadisAnsprechPartner.Anrede,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Anrede)));
      // Vorname
      s := Trim(fqGlimsAnsprechPartner.FieldByName('Vorname').AsString);
      SetStr(s,mLadisAnsprechPartner.Vorname,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Vorname)));
      // Name
      s := Trim(fqGlimsAnsprechPartner.FieldByName('Name').AsString);
      SetStr(s,mLadisAnsprechPartner.Name,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Name)));
      // Notiz
      s := Trim(fqGlimsAnsprechPartner.FieldByName('Notiz').AsString);
      SetStr(s,mLadisAnsprechPartner.Notiz,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Notiz)));
      // Email
      s := Trim(fqGlimsAnsprechPartner.FieldByName('Email').AsString);
      SetStr(s,mLadisAnsprechPartner.eMail,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.eMail)));
      // Telefon
      s := Trim(fqGlimsAnsprechPartner.FieldByName('Telefon').AsString);
      SetStr(s,mLadisAnsprechPartner.Telefon,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Telefon)));
      // Handy
      s := Trim(fqGlimsAnsprechPartner.FieldByName('Handy').AsString);
      SetStr(s,mLadisAnsprechPartner.Handy,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Handy)));

      aAnsprechpartnerListe.Add(TAnsprechpartner.Create(mLadisAnsprechPartner, aKundeNr));

      Delete(fqGlimsAnsprechPartner.FieldByName('SiteID').AsInteger,
             fqGlimsAnsprechPartner.FieldByName('GLIMS_ClientId').AsInteger,
             fqGlimsAnsprechPartner.FieldByName('GLIMS_ContactId').AsInteger);

      fqGlimsAnsprechPartner.next;
    end;//while
  end; //if
end;

function TGlimsAnsprechPartner.OpenAnsprechpartner(aGLIMS_ClientId: Integer): Boolean;
begin
  fqGlimsAnsprechPartner.Close;
  fqGlimsAnsprechPartner.Parameters.ParamByName('GLIMS_ClientId').Value := aGLIMS_ClientId;
  fqGlimsAnsprechPartner.Open;
  result := not fqGlimsAnsprechPartner.IsEmpty;
end;

procedure TGlimsAnsprechPartner.PrepImport;
begin
  fProblemListe.Clear;
end;

//1 Laedt die Ansprechpartner eines Kunden
class procedure TGlimsAnsprechPartner.StaticLadeKundeAnsprechpartner(const aConnectionString: string; aMsgWin: THandle; aUeberschreiben: Boolean; aGLIMS_ClientId: Integer; var aLadisKunde: KundenType);
var
  mGlimsAnsprechPartner : TGlimsAnsprechPartner;
begin
  mGlimsAnsprechPartner := TGlimsAnsprechPartner.Create(aConnectionString, aMsgWin , aUeberschreiben);
  try
    mGlimsAnsprechPartner.LadeKundeAnsprechpartner(aGLIMS_ClientId, aLadisKunde);
  finally
    mGlimsAnsprechPartner.Free;
  end;
end;



end.
