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
    fIU_ContactToMatch: TADOStoredProc;
    fSelectSql: TStringlistEx;
    fWhereSql: TStringList;
    {{
    Wenn keine eigene DB-Connection verwendet wird, erfolgt auch keine Speicherfreigabe.
    }
    procedure Init(aConnection : TAdoConnection);
    procedure PrepGLIMS_ClientID;
    procedure PrepGLIMS_ContactId;
    procedure PrepChangedOn;
    procedure PrepGLIMS_SiteID;
    procedure SetzeAnsprechpartner(var aLadisAnsprechpartner: TLadisAnsprechpartner; aQuery: TADOQuery);
  protected
    fProblemListe: TAnsprechpartnerListe;
    procedure PrepImport; override;
    function GetStartzeit: TDateTime; stdcall;
    procedure SetStartzeit(Value: TDateTime); stdcall;
  public
    constructor Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer); reintroduce;
    constructor CreateMitParaDB(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer); reintroduce;
    destructor destroy; override;
    procedure Execute; override;
    procedure Import; stdcall;
    function LadeDaten(aQuery: TADOQuery; aGLIMS_SiteID, aGLIMS_ClientId, aGLIMS_ContactId: integer; aChangedOn: TDateTime): Boolean;
    //1 Laedt die Ansprechpartner eines Kunden
    procedure LadeKundeAnsprechpartner(aGLIMS_SiteID, aGLIMS_ClientId: integer; var aLadisKunde: KundenType); overload;
    //1 Laedt die Ansprechpartner eines Kunden
    function LadeAnsprechpartner(aQuery: TADOQuery): Boolean;
    procedure LogContactToMatch(aGLIMS_SiteID, aKundeNr, aGFL_ContactID, aAnsPos: integer; aDatum: TDateTime);
    procedure Delete(aGLIMS_SiteID: integer; const aGLIMS_ClientId: Integer; aGLIMS_ContactId: Integer);
    procedure LadeKundeAnsprechpartner(aGLIMS_SiteID, aGLIMS_ClientId: integer; aAnsprechpartnerListe: TAnsprechpartnerListe; aKundeNr: Integer); overload;
  end;


implementation

uses
  Sonstig, Math, uGLimsKunde, uKunde, dDB, Calls, uException;

{
********************************************************************************************************************************************************************************************************************************************** TGlimsAnsprechPartner ***********************************************************************************************************************************************************************************************************************************************
}
constructor TGlimsAnsprechPartner.Create(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection,
                   aMsgWin,
                   aUeberschreiben,
                   'Ansprechpartner',
                   aSiteID);
  Init(aConnection);
end;

constructor TGlimsAnsprechPartner.CreateMitParaDB(aConnection: TAdoConnection; aMsgWin: THandle; aUeberschreiben: Boolean; aSiteID: Integer);
begin
  inherited Create(aConnection,
                   aMsgWin,aUeberschreiben,
                   'Ansprechpartner',
                   aSiteID);
  // DB-Connection wird mit Parameter "aConnection" gesetzt.
  Init(aConnection);
end;

destructor TGlimsAnsprechPartner.destroy;
begin
  if Assigned(fWhereSql)
  then FreeAndNil(fWhereSql);

  if Assigned(fD_Proc)
  then FreeAndNil(fD_Proc);

  if Assigned(fIU_ContactToMatch)
  then FreeAndNil(fIU_ContactToMatch);

  if Assigned(fProblemListe)
  then FreeAndNil(fProblemListe);

  if Assigned(fqGlimsAnsprechPartner)
  then FreeAndNil(fqGlimsAnsprechPartner);

  inherited Destroy;
end;

procedure TGlimsAnsprechPartner.Delete(aGLIMS_SiteID: integer; const aGLIMS_ClientId: Integer; aGLIMS_ContactId: Integer);
begin
  fD_Proc.Parameters.ParamByName('@SiteID').Value := aGLIMS_SiteID;
  fD_Proc.Parameters.ParamByName('@GLIMS_ClientId').Value := aGLIMS_ClientId;
  fD_Proc.Parameters.ParamByName('@GLIMS_ContactId').Value := aGLIMS_ContactId;
  fD_Proc.ExecProc;
end;

procedure TGlimsAnsprechPartner.Execute;
var
  mKundeNummer: integer;
  mKunde: TKunde;
  mLadisKunde : KundenType;
  mInfo: TStringList;
  mLadisAnsprechPartner: TLadisAnsprechPartner;
  mZeitpunkt: TDatetime;
begin
  try
    mZeitpunkt := now;
    mInfo:= TStringList.Create;
    mKunde:= TKunde.CreateSimple;
    // Lädt alle Datensätze, die zum Import bereitstehen
    LadeAnsprechpartner(fqGlimsAnsprechPartner);
    while not fqGlimsAnsprechPartner.Eof
    do begin
      try
        try
          if not (mKunde.LoadKunde(fqGlimsAnsprechPartner.FieldByName('Nummer').AsInteger))
          then begin
            mInfo.Clear;
            mInfo.Add(Format(cKeinImport + 'Konnte Kunde %d nicht in Ladis finden!',[fqGlimsAnsprechPartner.FieldByName('Nummer').AsInteger]));
            mInfo.Add(Format('SiteID %d',[fqGlimsAnsprechPartner.FieldByName('SiteID').AsInteger]));
            mInfo.Add(Format('GLIMS_ClientId %d',[fqGlimsAnsprechPartner.FieldByName('GLIMS_ClientId').AsInteger]));
            raise EGLimsImport.Create(mInfo.Text);
          end;

          FillChar(mLadisKunde, SizeOf(mLadisKunde), 0);
          mLadisKunde := mKunde.LadisKunde;

          if(Math.InRange(fqGlimsAnsprechPartner.FieldByName('AnspPos').AsInteger, 1, Length(mLadisKunde.Ansprechpartner)) = false)
          then begin
            mInfo.Clear;
            mInfo.Add(Format(cKeinImport + 'AnspPos %d ist ungültig!',[fqGlimsAnsprechPartner.FieldByName('AnspPos').AsInteger]));
            mInfo.Add(Format('SiteID %d',[fqGlimsAnsprechPartner.FieldByName('SiteID').AsInteger]));
            mInfo.Add(Format('GLIMS_ClientId %d',[fqGlimsAnsprechPartner.FieldByName('GLIMS_ClientId').AsInteger]));
            raise EGLimsImport.Create(mInfo.Text);
          end;

          SetzeAnsprechpartner(mLadisAnsprechPartner,fqGlimsAnsprechPartner);
          mLadisKunde.Ansprechpartner[fqGlimsAnsprechPartner.FieldByName('AnspPos').AsInteger] := mLadisAnsprechPartner;
          mKunde.LadisKunde := mLadisKunde;

          mKunde.SaveKunde;
          mInfo.Clear;
          mInfo.Add(Format('Ansprechpartner -- ' + cImportiert + 'Kunde-Nummer %d! ',[mKunde.LadisKunde.Nummer]) + cUeberschrieben);
          mInfo.Add(Format('SiteID %d',[fqGlimsAnsprechPartner.FieldByName('SiteID').AsInteger]));
          mInfo.Add(Format('GLIMS_ClientId %d',[fqGlimsAnsprechPartner.FieldByName('GLIMS_ClientId').AsInteger]));
          mInfo.Add(Format('GLIMS_ContactId %d',[fqGlimsAnsprechPartner.FieldByName('GLIMS_ContactId').AsInteger]));
          ManageInfo(mInfo.Text);

          LogContactToMatch(fqGlimsAnsprechPartner.FieldByName('SiteID').AsInteger,
                            mKunde.LadisKunde.Nummer,
                            fqGlimsAnsprechPartner.FieldByName('GLIMS_ContactId').AsInteger,
                            fqGlimsAnsprechPartner.FieldByName('AnspPos').AsInteger,
                            now);
        except
          on E : Exception
          do ManageError(E.Message,
                         fqGlimsAnsprechPartner.FieldByName('SiteID').AsInteger,
                         '', // GlimsSchema
                         0,  // GlimsSampleNr
                         0,  // GlimsTestNr
                         fqGlimsAnsprechPartner.FieldByName('GLIMS_ClientId').AsInteger,
                         mZeitpunkt, //aImportDatetime
                         1,  // ImportFail0
                         fImportTabelle,
                         0,  // AnalyseNr
                         '', // PiNr
                         0,  // ULfd
                         0   // ParaNr
                     );
        end;
      finally
        Delete(fqGlimsAnsprechPartner.FieldByName('SiteID').AsInteger,
               fqGlimsAnsprechPartner.FieldByName('GLIMS_ClientId').AsInteger,
               fqGlimsAnsprechPartner.FieldByName('GLIMS_ContactId').AsInteger);
        fqGlimsAnsprechPartner.Next;
      end;
    end; // while
  finally
    mInfo.Free;
    FreeAndNil(mKunde);
  end;
end;

function TGlimsAnsprechPartner.GetStartzeit: TDateTime;
begin
  result := StartZeit;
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
  fSelectSql := TStringlistEx.Create();
  fSelectSql.Add('Select');
  fSelectSql.Add(' SiteID');
  fSelectSql.Add(',GLIMS_ClientId');
  fSelectSql.Add(',GLIMS_ContactId');
  fSelectSql.Add(',ChangedOn');
  fSelectSql.Add(',Nummer');
  fSelectSql.Add(',AnspPos');
  fSelectSql.Add(',Deaktiviert');
  fSelectSql.Add(',Titel');
  fSelectSql.Add(',Vorname');
  fSelectSql.Add(',Name');
  fSelectSql.Add(',Telefon');
  fSelectSql.Add(',Telefax');
  fSelectSql.Add(',Handy');
  fSelectSql.Add(',eMail');
  fSelectSql.Add(',Notiz');
  fSelectSql.Add(',Briefanrede');
  fSelectSql.Add(',Anrede');
  fSelectSql.Add('FROM TOLaDIS_Ansprechpartner_V');
  fSelectSql.Add('where 1=1');
  // ADO-Query
// TODO:
  fqGlimsAnsprechPartner := TADOQuery.Create(nil);
  fqGlimsAnsprechPartner.Connection := aConnection;
//fqGlimsAnsprechPartner.SQL.Assign(fSelectSql);
//fqGlimsAnsprechPartner.Parameters.ParamByName('GLIMS_ClientId').DataType := TFieldType.ftInteger;
//fqGlimsAnsprechPartner.Parameters.ParamByName('GLIMS_ClientId').Direction := TParameterDirection.pdInput;

  fWhereSql := TStringlistEx.Create();
  // ADO-Query
  fqGlimsAnsprechPartner := TADOQuery.Create(nil);
  fqGlimsAnsprechPartner.Connection := aConnection;
  // Speicher fuer Liste
  fProblemListe := TAnsprechpartnerListe.Create();

  fD_Proc := TADOStoredProc.Create(nil);
  fD_Proc.Connection := aConnection;
  fD_Proc.ProcedureName := 'D_TOLaDIS_Ansprechpartner_V';
  fD_Proc.Parameters.Refresh;

  fIU_ContactToMatch:= TADOStoredProc.Create(nil);
  fIU_ContactToMatch.Connection := aConnection;
  fIU_ContactToMatch.ProcedureName := 'IU_Contact2Match_V';
end;

function TGlimsAnsprechPartner.LadeAnsprechpartner(aQuery: TADOQuery): Boolean;
begin
  fWhereSql.Clear;
  PrepGLIMS_SiteID;
  PrepChangedOn;
  result := LadeDaten( fqGlimsAnsprechPartner,
                       SiteID,
                       0, // GLIMS_ClientId,
                       0,  // GLIMS_ContactId
                       Startzeit);
end;

function TGlimsAnsprechPartner.LadeDaten(aQuery: TADOQuery; aGLIMS_SiteID, aGLIMS_ClientId, aGLIMS_ContactId: integer; aChangedOn: TDateTime): Boolean;
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.Sql.Clear;
      aQuery.Sql.AddStrings(fSelectSql);
      aQuery.Sql.AddStrings(fWhereSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('SiteID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aGLIMS_SiteID;
      end;

      mPara := aQuery.Parameters.FindParam('GLIMS_ClientId');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aGLIMS_ClientId;
      end;

      mPara := aQuery.Parameters.FindParam('GLIMS_ContactId');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aGLIMS_ContactId;
      end;

      mPara := aQuery.Parameters.FindParam('ChangedOn');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftDateTime;
        mPara.Value := aChangedOn;
      end;

//      LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
      result := not aQuery.IsEmpty;
    except
      on E : Exception
      do raise Exception.CreateFmt('LadeAnsprechpartner.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

procedure TGlimsAnsprechPartner.LadeKundeAnsprechpartner(aGLIMS_SiteID, aGLIMS_ClientId: integer; var aLadisKunde: KundenType);
var
  mAnsprechpartnerListe: TAnsprechpartnerListe;
  I: Integer;
begin
  mAnsprechpartnerListe := TAnsprechpartnerListe.Create;
  try
    LadeKundeAnsprechpartner(aGLIMS_SiteID, aGLIMS_ClientId, mAnsprechpartnerListe, aLadisKunde.Nummer);
    for I := 0 to Math.Min(mAnsprechpartnerListe.Count - 1, cMaxLadisAnsprechPartner-1)
    do aLadisKunde.Ansprechpartner[i+1] := mAnsprechpartnerListe[i].LadisAnsprechPartner;
  finally
    mAnsprechpartnerListe.Free;
  end;
end;

procedure TGlimsAnsprechPartner.LadeKundeAnsprechpartner(aGLIMS_SiteID, aGLIMS_ClientId: integer; aAnsprechpartnerListe: TAnsprechpartnerListe; aKundeNr: Integer);
var
  mLadisAnsprechPartner: TLadisAnsprechPartner;
begin
  aAnsprechpartnerListe.Clear;
  fWhereSql.Clear;
  PrepGLIMS_SiteID;
  PrepGLIMS_ClientID;
  PrepChangedOn;
  if LadeDaten(fqGlimsAnsprechPartner,
               aGLIMS_SiteID,
               aGLIMS_ClientId,
               0, // GLIMS_ContactId
               Startzeit)
  then begin
    fqGlimsAnsprechPartner.First;
    while (not fqGlimsAnsprechPartner.eof
    and (aAnsprechpartnerListe.Count < cMaxLadisAnsprechPartner))
    do begin
//      FillChar(mLadisAnsprechPartner,SizeOf(mLadisAnsprechPartner),0);
//      // Anrede
//      s := Trim(fqGlimsAnsprechPartner.FieldByName('Titel').AsString);
//      SetStr(s,mLadisAnsprechPartner.Anrede,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Anrede)));
//      // Vorname
//      s := Trim(fqGlimsAnsprechPartner.FieldByName('Vorname').AsString);
//      SetStr(s,mLadisAnsprechPartner.Vorname,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Vorname)));
//      // Name
//      s := Trim(fqGlimsAnsprechPartner.FieldByName('Name').AsString);
//      SetStr(s,mLadisAnsprechPartner.Name,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Name)));
//      // Notiz
//      s := Trim(fqGlimsAnsprechPartner.FieldByName('Notiz').AsString);
//      SetStr(s,mLadisAnsprechPartner.Notiz,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Notiz)));
//      // Email
//      s := Trim(fqGlimsAnsprechPartner.FieldByName('Email').AsString);
//      SetStr(s,mLadisAnsprechPartner.eMail,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.eMail)));
//      // Telefon
//      s := Trim(fqGlimsAnsprechPartner.FieldByName('Telefon').AsString);
//      SetStr(s,mLadisAnsprechPartner.Telefon,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Telefon)));
//      // Handy
//      s := Trim(fqGlimsAnsprechPartner.FieldByName('Handy').AsString);
//      SetStr(s,mLadisAnsprechPartner.Handy,Math.Min(Length(s),SizeOf(mLadisAnsprechPartner.Handy)));
//
      SetzeAnsprechpartner(mLadisAnsprechPartner,
                           fqGlimsAnsprechPartner);

      aAnsprechpartnerListe.Add(TAnsprechpartner.Create(mLadisAnsprechPartner, aKundeNr));

      Delete(fqGlimsAnsprechPartner.FieldByName('SiteID').AsInteger,
             fqGlimsAnsprechPartner.FieldByName('GLIMS_ClientId').AsInteger,
             fqGlimsAnsprechPartner.FieldByName('GLIMS_ContactId').AsInteger);

      fqGlimsAnsprechPartner.next;
    end;//while
  end; //if
end;

procedure TGlimsAnsprechPartner.LogContactToMatch(aGLIMS_SiteID, aKundeNr, aGFL_ContactID, aAnsPos: integer; aDatum: TDateTime);
begin
  try
    fIU_ContactToMatch.Parameters.Refresh;
    fIU_ContactToMatch.Parameters.ParamByName('@SiteId').Value := aGLIMS_SiteID;
    fIU_ContactToMatch.Parameters.ParamByName('@Nummer').Value := aKundeNr;
    fIU_ContactToMatch.Parameters.ParamByName('@GFL_ContactID').Value := aGFL_ContactID;
    fIU_ContactToMatch.Parameters.ParamByName('@AnspPos').Value := aAnsPos;
    fIU_ContactToMatch.Parameters.ParamByName('@UploadOn').Value := aDatum;
    fIU_ContactToMatch.ExecProc;
  except
    on E:Exception
    do raise ELadisException.Create('TGlimsAnsprechPartner.LogContactToMatch'+#13#10+E.Message);
  end;
end;

procedure TGlimsAnsprechPartner.PrepChangedOn;
begin
   fWhereSql.Add('and ChangedOn <= :ChangedOn');
end;

procedure TGlimsAnsprechPartner.PrepGLIMS_ClientID;
begin
  fWhereSql.Add('and GLIMS_ClientId = :GLIMS_ClientId');
end;

procedure TGlimsAnsprechPartner.PrepGLIMS_ContactId;
begin
   fWhereSql.Add('and GLIMS_ContactId = :GLIMS_ContactId');
end;

procedure TGlimsAnsprechPartner.PrepGLIMS_SiteID;
begin
   fWhereSql.Add('and SiteID = :SiteID');
end;

procedure TGlimsAnsprechPartner.PrepImport;
begin
  fProblemListe.Clear;
end;

procedure TGlimsAnsprechPartner.SetStartzeit(Value: TDateTime);
begin
  Startzeit := Value;
end;

procedure TGlimsAnsprechPartner.SetzeAnsprechpartner(var aLadisAnsprechpartner: TLadisAnsprechpartner; aQuery: TADOQuery);
begin
  FillChar(aLadisAnsprechpartner,SizeOf(aLadisAnsprechpartner),0);
  // Anrede
  SetStr(Trim(aQuery.FieldByName('Titel').AsString),
         aLadisAnsprechPartner.Titel,
         SizeOf(aLadisAnsprechPartner.Titel));
  // Vorname
  SetStr(Trim(aQuery.FieldByName('Vorname').AsString),
         aLadisAnsprechPartner.Vorname,
         SizeOf(aLadisAnsprechPartner.Vorname));
  // Name
  SetStr(Trim(aQuery.FieldByName('Name').AsString),
         aLadisAnsprechPartner.Name,
         SizeOf(aLadisAnsprechPartner.Name));
  // Notiz
  SetStr(Trim(aQuery.FieldByName('Notiz').AsString),
         aLadisAnsprechPartner.Notiz,
         SizeOf(aLadisAnsprechPartner.Notiz));
  // Email
  SetStr(Trim(aQuery.FieldByName('Email').AsString),
         aLadisAnsprechPartner.eMail,
         SizeOf(aLadisAnsprechPartner.eMail));
  // Telefon
  SetStr(Trim(aQuery.FieldByName('Telefon').AsString),
         aLadisAnsprechPartner.Telefon,
         SizeOf(aLadisAnsprechPartner.Telefon));
  // Handy
  SetStr(Trim(aQuery.FieldByName('Handy').AsString),
         aLadisAnsprechPartner.Handy,
         SizeOf(aLadisAnsprechPartner.Handy));
  // Briefanrede
  SetStr(Trim(aQuery.FieldByName('Briefanrede').AsString),
         aLadisAnsprechPartner.Briefanrede,
         SizeOf(aLadisAnsprechPartner.Briefanrede));
  // Anrede
  SetStr(Trim(aQuery.FieldByName('Anrede').AsString),
         aLadisAnsprechPartner.Anrede,
         SizeOf(aLadisAnsprechPartner.Anrede));
  // Fax
  SetStr(Trim(aQuery.FieldByName('Telefax').AsString),
         aLadisAnsprechPartner.Telefax,
         SizeOf(aLadisAnsprechPartner.Telefax));

end;

//1 Laedt die Ansprechpartner eines Kunden
//1 Laedt die Ansprechpartner eines Kunden
//1 Laedt die Ansprechpartner eines Kunden


end.
