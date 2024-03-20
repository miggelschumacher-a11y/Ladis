unit dVorblatt;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, dDB, uException;

type
  EVorblattKategorie = class(ELadisException)
  end;

  TVorblattKategorie = (vbkOhne,
                        vbkBio,
                        vbkHandel,
                        vbkSensorik,
                        vbkGefrierschrank,
                        vbkHandelsanalytik,
                        vbkHandel_Peroxid,
                        vbkHandel_Wasseraktivitaet,
                        vbkHandel_Partikelgroeße,
                        vbkHandel_Sulfit
                        );
const
  cVorblattKategorie: array[TVorblattKategorie] of string[25] =
                           ('Ohne',
                            'Bio',
                            'Handel',
                            'Sensorik',
                            'Gefrierschrank',
                            'Handelsanalytik',
                            'Handel_Peroxid',
                            'Handel_Wasseraktivität',
                            'Handel_Partikelgröße',
                            'Handel_Sulfit'
                        );
type

  {{
  Vorblatt-Stammdaten
  }
  TVorblattDB = class(TDataModule)
    qrVorblatt: TADOQuery;
    prcIU_Vorblatt: TADOStoredProc;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    fWhereSql: TStringList;
    function LadeDaten(aID, aVorblattNr: Integer; aLoadImg: Boolean; aQuery: TADOQuery = nil): Boolean;
    procedure MakeSelectSql(aQuery: TADOQuery; aLoadImg: Boolean = true);
    procedure PrepID_WhereSql;
    procedure PrepNameWhereSql;
    procedure KategorieGetText(Sender: TField; var Text: String;DisplayText: Boolean);
    procedure KategorieSetText(Sender: TField; const Text: string);
  public
    function LadeVorblaetter(aAfterLoadVorblatt: TAfterLoad = nil): Boolean;
    function IU_Vorblatt(const aVorblattBez: string; aImage: TStream; aVorblattKategorie: TVorblattKategorie; aID: Integer = 0): Integer;
    class procedure StaticFuelleKategorieListe(aListe: TStrings); static;
    class function StaticStrToKategorie(const aKategorieStr: string): TVorblattKategorie; static;
    function LadeVorblattKategoriePerID(aID: Integer; aLoadImg: Boolean = false): TVorblattKategorie;
    class function StaticLadeVorblattKategoriePerID(aID: Integer; aLoadImg: Boolean = false): TVorblattKategorie; static;
  end;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

uses Funktion;

{$R *.dfm}

{
*************************************************************************************************************************************************************************************************************************************************** TVorblattDB ****************************************************************************************************************************************************************************************************************************************************
}
procedure TVorblattDB.DataModuleCreate(Sender: TObject);
begin
  prcIU_Vorblatt.Parameters.Refresh;
  fWhereSql := TStringlist.Create;
end;

procedure TVorblattDB.DataModuleDestroy(Sender: TObject);
begin
  fWhereSql.Free;
end;

function TVorblattDB.IU_Vorblatt(const aVorblattBez: string; aImage: TStream; aVorblattKategorie: TVorblattKategorie; aID: Integer = 0): Integer;
begin
  try
    prcIU_Vorblatt.Parameters.ParamByName('@ID').Value := aID;
    prcIU_Vorblatt.Parameters.ParamByName('@Img').LoadFromStream(aImage, TFieldType.ftGraphic);
    TDataDB.StaticSetStringProcPara(prcIU_Vorblatt.Parameters.ParamByName('@Name'),aVorblattBez);
    prcIU_Vorblatt.Parameters.ParamByName('@Kategorie').Value := Integer(aVorblattKategorie);
    prcIU_Vorblatt.ExecProc;
    result := prcIU_Vorblatt.Parameters.ParamByName('@ReturnID').Value;
  except
    on E:Exception
    do raise ELadisException.Create('TVorblattDB.IU_Vorblatt'+#13#10+E.Message);
  end;
end;

procedure TVorblattDB.KategorieGetText(Sender: TField; var Text: String;DisplayText: Boolean);
begin
  Text := cVorblattKategorie[TVorblattKategorie(TIntegerField(Sender).AsInteger)];
end;

procedure TVorblattDB.KategorieSetText(Sender: TField; const Text: string);
begin
  Sender.Value := Integer(TVorblattDB.StaticStrToKategorie(Text));
end;

function TVorblattDB.LadeDaten(aID, aVorblattNr: Integer; aLoadImg: Boolean; aQuery: TADOQuery = nil): Boolean;
var
  mPara : TParameter;
  mPtrQuery: TADOQuery;
begin
  if Assigned(aQuery)
  then mPtrQuery := aQuery
  else mPtrQuery := qrVorblatt;

  try
    MakeSelectSql(mPtrQuery);
    mPtrQuery.Sql.AddStrings(fWhereSql);
    mPtrQuery.Prepared := true;

    mPara := mPtrQuery.Parameters.FindParam('ID');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aID;
    end;

    mPara := mPtrQuery.Parameters.FindParam('Name');
    if (mPara <> nil)
    then begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftString;
      mPara.Value := aVorblattNr;
    end;

 //   LadisSaveToFile(aQuery.SQL);
    mPtrQuery.Open;

    if Assigned(mPtrQuery.FindField('Kategorie'))
    then begin
      mPtrQuery.FieldByName('Kategorie').OnGetText := KategorieGetText;
      mPtrQuery.FieldByName('Kategorie').OnSetText := KategorieSetText;
    end;//if

    result := not mPtrQuery.IsEmpty;
  except
    on E : Exception
    do raise Exception.CreateFmt('TVorblattDB.LadeDaten'+#13#10+'%s',[E.Message]);
  end;
end;

function TVorblattDB.LadeVorblaetter(aAfterLoadVorblatt: TAfterLoad = nil): Boolean;
begin
  result := LadeDaten( 0, //aID -- Wird hier nicht verwendet
                       0, // aVorblattNr -- Wird hier nicht verwendet
                       true // aLoadImg -- Bilddaten laden
                       );
  if Assigned(aAfterLoadVorblatt)
  then aAfterLoadVorblatt(qrVorblatt);
end;

function TVorblattDB.LadeVorblattKategoriePerID(aID: Integer; aLoadImg: Boolean = false): TVorblattKategorie;
begin
  result := TVorblattKategorie.vbkOhne;
  fWhereSql.Clear;
  PrepID_WhereSql;
  if LadeDaten(aID,
               0, // aVorblattNr
               aLoadImg
               )
  then result := TVorblattKategorie(qrVorblatt.FieldByName('Kategorie').AsInteger);
end;

procedure TVorblattDB.MakeSelectSql(aQuery: TADOQuery; aLoadImg: Boolean = true);
begin
  aQuery.Close;
  aQuery.Sql.Clear;
  aQuery.Sql.Add('SELECT');
  aQuery.Sql.Add('v.ID');
  aQuery.Sql.Add(',v.name');
  aQuery.Sql.Add(',v.Kategorie');

  if aLoadImg
  then aQuery.Sql.Add(',v.VorblattImg');

  aQuery.Sql.Add('FROM Vorblatt_V v');
  aQuery.Sql.Add('where 1=1');
end;

procedure TVorblattDB.PrepID_WhereSql;
begin
  fWhereSql.Add('and v.ID = :ID');
end;

procedure TVorblattDB.PrepNameWhereSql;
begin
  fWhereSql.Add('and v.Name= :Name');
end;

class procedure TVorblattDB.StaticFuelleKategorieListe(aListe: TStrings);
var
  I: TVorblattKategorie;
begin
  aListe.clear;
  for I := Low(TVorblattKategorie) to High(TVorblattKategorie)
  do aListe.Append(cVorblattKategorie[i]);
end;

class function TVorblattDB.StaticLadeVorblattKategoriePerID(aID: Integer; aLoadImg: Boolean = false): TVorblattKategorie;
var
  mVorblattDB: TVorblattDB;
begin
  mVorblattDB := TVorblattDB.Create(nil);
  try
    result := mVorblattDB.LadeVorblattKategoriePerID(aID, aLoadImg);
  finally
    mVorblattDB.Free;
  end;
end;

class function TVorblattDB.StaticStrToKategorie(const aKategorieStr: string): TVorblattKategorie;
var
  I: TVorblattKategorie;
begin
  result := TVorblattKategorie.vbkOhne;
  for I := Low(TVorblattKategorie) to High(TVorblattKategorie)
  do begin
    if(aKategorieStr = cVorblattKategorie[i])
    then begin
      result := i;
      exit;
    end;//if
  end;//for

  raise EVorblattKategorie.CreateFmt('"%s" ist keine gültige Kategorie!',[aKategorieStr]);
end;

end.






















