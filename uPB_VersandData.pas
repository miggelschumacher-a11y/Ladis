unit uPB_VersandData;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Datasnap.DBClient, Data.Win.ADODB,System.TypInfo;

type
  TPB_VersandData = class(TDataModule)
    cdEmail: TClientDataSet;
    cdDatei: TClientDataSet;
    DB: TADOConnection;
    qrKunde: TADOQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure DBBeforeConnect(Sender: TObject);
    procedure cdEmailAfterOpen(DataSet: TDataSet);
    procedure cdDateiAfterOpen(DataSet: TDataSet);
  public
    function LadeKunde(aNummer : Integer): Integer;
    function NeueEmailAdresse(aPara : TStrings): Integer;
    procedure FuelleEmailAdressen(aKundenNummer : Integer);
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses
  Typen,Calls,Sonstig, Funktion, uEmail;

{
************************************************************************************************************************************************************************************************************************************************* TPB_VersandData **************************************************************************************************************************************************************************************************************************************************
}
procedure TPB_VersandData.cdDateiAfterOpen(DataSet: TDataSet);
begin
  cdDatei.FieldByName('ID').Visible := false;
  cdDatei.FieldByName('DB_ID').Visible := false;
end;

procedure TPB_VersandData.cdEmailAfterOpen(DataSet: TDataSet);
begin
  cdEmail.FieldByName('ID').Visible := false;
  cdEmail.FieldByName('DB_ID').Visible := false;
  cdEmail.FieldByName('Email').DisplayWidth := 50;
  cdEmail.FieldByName('OK').DisplayWidth := 5;
end;

procedure TPB_VersandData.DataModuleCreate(Sender: TObject);
var
  ms : TMemorystream;
  i, j,mx,snr : integer;
  KundenSatz : KundenType;
  mPara : TStringlist;
  mInsertPara : TStringlist;
  mAdressen : TStringlist;
  s : string;
begin
  cdEmail.FieldDefs.Clear;
  cdEmail.FieldDefs.Add('ID',ftAutoInc);
  cdEmail.FieldDefs.Add('DB_ID',ftInteger);
  cdEmail.FieldDefs.Add('OK',ftBoolean);
  cdEmail.FieldDefs.Add('Email',ftString,150);
  cdEmail.IndexDefs.Clear;
  cdEmail.IndexDefs.Add('IDX01','ID',[]);
  cdEmail.IndexDefs.Add('IDX02','Email',[ixUnique]);
  cdEmail.CreateDataSet;

  cdDatei.FieldDefs.Clear;
  cdDatei.FieldDefs.Add('ID',ftAutoInc );
  cdDatei.FieldDefs.Add('DB_ID',ftInteger);
  cdDatei.FieldDefs.Add('Ok',ftBoolean);
  cdDatei.FieldDefs.Add('Datei',ftString,50);
  cdDatei.IndexDefs.Clear;
  cdDatei.IndexDefs.Add('IDX01','ID',[]);
  cdDatei.IndexDefs.Add('IDX02','Datei',[ixUnique]);
  cdDatei.CreateDataSet;

  // Email-Adressen aus Ladis in SQL-DB �bertragen
//  ms:=TMemorystream.Create;
//  KundenNrVz.GetSatznrListe(ms);
//  mx:=ms.Size div 4;
//  mPara := TStringlist.Create;
//  mAdressen := TStringlist.Create;
//  mInsertPara := TStringlist.Create;
//  try
//    mAdressen.Delimiter := ';';
//    for i:=mx-1 downto 0 do
//    begin
//      ms.Position:=i*4;
//      ms.Read(snr,4);
//      LoadKunde(snr,KundenSatz);
//      if KundenSatz.Deaktiviert = 0 then
//      begin
//        mAdressen.Clear;
//        mAdressen.DelimitedText := Trim(Strip(KundenSatz.BerichtPdfEmail));
//        if mAdressen.Count > 0 then
//        begin
//          mPara.Clear;
//          mPara.Values[cParaKundeNummer] := IntToStr(KundenSatz.Nummer);
//          LadeEmailAdressen(mPara);
//          for j := 0 to mAdressen.Count-1 do
//          begin
//            s := StringReplace(mAdressen[j],',','',[rfReplaceAll]);
//            // Pr�fen, ob die Email-Adresse schon vorhanden ist.
//            if (Pos('@',s) > 0)and  not qrEmailPB.Locate('Email',s,[loCaseInsensitive]) then
//            begin
//              mInsertPara.Clear;
//              mInsertPara.Values[cParaKundeID] := IntToStr(LadeKunde(KundenSatz.Nummer));
//              mInsertPara.Values[cParaEmailTyp] := GetEnumName(TypeInfo(TEmailTyp), ord(TEmailTyp.KundePB));
//              mInsertPara.Values[cParaAktiv] := '1';
//              mInsertPara.Values[cParaEmailAdresse] := s;
//              NeueEmailAdresse(mInsertPara);
//            end;
//          end;
//        end;
//      end;
//    end;
//  finally
//    mInsertPara.Free;
//    mAdressen.Free;
//    mPara.Free;
//  end;
end;

procedure TPB_VersandData.DBBeforeConnect(Sender: TObject);
begin
  if Main.prpDevMode then
    DB.ConnectionString := Main.prpConnectionString02
  else
    DB.ConnectionString := Main.prpConnectionString01;
//  TMain.LogEvent('procedure TPB_VersandData.DBBeforeConnect -> Conn-String: ' +DB.ConnectionString);
end;

procedure TPB_VersandData.FuelleEmailAdressen(aKundenNummer : Integer);
var
  mPara : TStringlist;
  mEmail : TEmail;
begin
  mEmail := TEmail.Create(nil);
  mPara := TStringlist.Create;
  try
    cdEmail.EmptyDataSet;
    mPara.Values[TEmail.cParaKundeNummer] := IntToStr(aKundenNummer);
    mPara.Values[TEmail.cParaEmailTyp] := TEmail.cEmailTyp[TEmail.TEmailTyp.KundePB];
    mEmail.LadeEmailAdressen(mPara);
    while not mEmail.qrEmail.Eof do
    begin
      cdEmail.Insert();
      cdEmail['DB_ID'] := mEmail.qrEmail.FieldByName('ID').AsInteger;
      cdEmail['Ok'] := true;
      cdEmail['Email'] := mEmail.qrEmail.FieldByName('Email').AsString;
      cdEmail.Post;
      mEmail.qrEmail.Next;
    end;
  finally
    mEmail.Free;
    mPara.Free;
  end;
end;

function TPB_VersandData.LadeKunde(aNummer : Integer): Integer;
begin
  qrKunde.Close;
  qrKunde.Parameters.ParamByName('Nummer').Value := aNummer;
  qrKunde.Open;
  result := qrKunde.FieldByName('REC_ID').AsInteger;
end;

function TPB_VersandData.NeueEmailAdresse(aPara : TStrings): Integer;
begin
  result := TEmail.NeueEmailAdresseEx(aPara);
end;


end.
