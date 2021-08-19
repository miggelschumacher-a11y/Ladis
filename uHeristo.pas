unit uHeristo;

interface

uses
  System.SysUtils, System.Classes, TypInfo, JclAnsiStrings;

type
  // Feld-Daten sind aus Struktur-Vorlage kopiert.
  THeristo_Feld = (
         // Header für Import in Heristo
         AN_H_START, AN_H_DATE, AN_H_TIME, AN_H_SYSTEM, AN_H_ROWS, AN_H_STEND,
         // Satzart2 für Import in Heristo
         AN_S2_START_H,AN_S2_INSPLOT,ANN_S2_INSPOPER,AN_S2_INSPCHAR,AN_S2_CLOSED,AN_S2_EVALUATED,
         AN_S2_CHAR_ATTR,AN_S2_CHAR_INVAL,AN_S2_EVALUATION,AN_S2_ERR_CLASS,AN_S2_VALID_VALS,
         AN_S2_NONCONF,AN_S2_DEFECTS,AN_S2_VALS_ABOVE,AN_S2_VALS_BELOW,AN_S2_MEAN_VALUE,
         AN_S2_VARIANCE,AN_S2_MAXIMUM,AN_S2_MINIMUM,AN_S2_START_DATE,AN_S2_START_TIME,AN_S2_END_DATE,
         AN_S2_END_TIME,AN_S2_INSPECTOR,AN_S2_RES_ORG,AN_S2_REMARK,AN_S2_CODE1,AN_S2_CODE_GRP1,
         AN_S2_CODE2,AN_S2_CODE_GRP2,AN_S2_CODE3,AN_S2_CODE_GRP3,AN_S2_CODE4,AN_S2_CODE_GRP4,
         AN_S2_CODE5,AN_S2_CODE_GRP5,AN_S2_STEND,
         // Header für Export aus Heristo
         VON_START_H, VON_DATE_H, VON_TIME_H, VON_SYSTEM_H, VON_ROWS_H, VON_STEND_H,
         // SatzartA für Export aus Heristo
         VON_START_A,VON_INSPLOT_A,VON_MATNR_A,VON_MATBZ_A,VON_CHARG_A,VON_LFZLN_A,
         VON_VERKBEZ_A,VON_MHD_A,VON_LOT_KZ_A,VON_ZUS_KZ_A,VON_LEITSATZ_A,VON_QUAL_ST_A,
         VON_KDMAT_A,VON_INFO1_A,VON_INFO2_A,VON_BEM1_A,VON_BEM2_A,VON_SONST1_A,
         VON_SONST2_A,VON_STEND_A,
         // Satzart1 für Export aus Heristo
         VON_START_S1, VON_INSPLOT_S1, VON_INSPOPER_S1 , VON_STEND_S1,
         // Satzart2 für Export aus Heristo
         VON_START_H_S2, VON_INSPLOT_S2, VON_INSPOPER_S2, VON_INSPCHAR_S2, VON_STATUS_S2, VON_CHAR_DESCR_S2,VON_CHAR_TYPE_S2,
         VON_CONFIRM_NO_S2, VON_OBLIGATORY_S2, VON_SINGLE_RES_S2, VON_SAMPLE_RES_S2, VON_CHAR_RES_S2, VON_SAMPLES_S2,
         VON_SAMPLES_NO_S2, VON_SCOPE_S2, VON_SCOPE_IND_S2, VON_DOCU_REQU_S2, VON_SERIALREQU_S2, VON_INSP_POINT_S2, VON_GRID_S2,
         VON_MSTR_CHAR_S2, VON_VMSTR_CHAR_S2, VON_PMSTR_CHAR_S2, VON_METHOD_S2, VON_METHOD_TXT_S2, VON_VMETHOD_S2,
         VON_PMETHOD_S2, VON_SMPL_QUANT_S2, VON_SMPL_UNIT_S2, VON_SMPL_UNITT_S2, VON_SMPL_UNITC_S2, VON_PHYS_SMPL_S2,
         VON_CH_WGT_COD_S2, VON_CH_WGT_FAC_S2, VON_CH_WGT_TXT_S2, VON_FORMULA_S2, VON_INFOFIELD1_S2, VON_INFOFIELD2_S2,
         VON_INFOFIELD3_S2, VON_DEC_PLACES_S2, VON_MEAS_UNIT_S2, VON_MEAS_UNITT_S2, VON_MEAS_UNITC_S2, VON_TARGET_VAL_S2,
         VON_UP_TOL_LMT_S2, VON_LW_TOL_LMT_S2, VON_UP_LMT_1_S2, VON_LW_LMT_1S2, VON_UP_LMT_2_S2, VON_LW_LMT_2_S2,VON_UP_PLS_LMT_S2,
         VON_LW_PLS_LMT_S2, VON_UP_CTRL_1_S2, VON_LW_CTRL_1_S2, VON_UP_CTRL_2_S2, VON_LW_CTRL_2_S2, VON_CC_NO_S2, VON_CC_TYPE_S2,
         VON_CC_TYPE_T_S2, VON_SEL_SET1_S2, VON_PSEL_SET1_S2, VON_CAT_TYPE1_S2, VON_SEL_SET2_S2, VON_PSEL_SET2_S2, VON_CAT_TYPE2_S2,
         VON_SEL_SET3_S2, VON_PSEL_SET3_S2, VON_CAT_TYPE3_S2, VON_SEL_SET4_S2, VON_PSEL_SET4_S2, VON_CAT_TYPE4_S2, VON_SEL_SET5_S2,
         VON_PSEL_SET5_S2, VON_CAT_TYPE5_S2, VON_VALN_TYPE_S2, VON_ACCEPT_NO_S2, VON_REJECT_NO_S2, VON_K_FACTOR_S2, VON_SHARE_CALC_S2,
         VON_CHAR_NAME_S2, VON_RES_ORG_S2, VON_CLASSES_S2, VON_NO_RECORDING_S2, VON_STEND_S2);

   TAnHeristoFeldHeader = AN_H_START..AN_H_STEND;
   TAnHeristoFeldSatzart2 = AN_S2_START_H..AN_S2_STEND;
   TVonHeristoFeldSatzart1 = VON_START_S1..VON_STEND_S1;
   TVonHeristoFeldSatzartA = VON_START_A..VON_STEND_A;
   TVonHeristoFeldHeader = VON_START_H..VON_STEND_H;
   TVonHeristoFeldSatzart2 = VON_START_H_S2..VON_STEND_S2;
const
  // Feld-Längen sind aus Struktur-Vorlage kopiert.
  cHeristoFeldLaengen : array [THeristo_Feld] of Integer =
    (
     // Header für Import in Heristo
     1,8,6,5,10,1,
     // Satzart2 für Import in Heristo
     1,12,4,4,1,1,1,1,1,2,7,7,7,7,7,22,22,22,22,8,6,8,6,20,2,40,4,8,4,8,4,8,4,8,4,8,1,
     // Header für Export aus Heristo
     1,8,6,5,10,1,
     // SatzartA für Export aus Heristo
     1,12,18,40,10,40,255,8,30,30,12,30,15,128,128,128,128,128,128,1,
     // Satzart1 Export
     1,12,4,1,
     // Satzart2 für Export aus Heristo
     1,12,4,4,1,40,2,8,1,1,1,1,1,5,7,1,1,1,1,3,8,6,4,8,40,6,4,6,3,20,3,6,2,4,40,120,10,20,40,3,6,
     20,3,22,22,22,22,22,22,22,22,22,22,22,22,22,12,3,40,8,4,1,8,4,1,8,4,1,8,4,1,8,4,1,1,5,5,16,1,
     40,2,1,1,1
    );

   cHeristoFuellzeichen = ' ';
type
  // Gemeinsame Oberklasse für TExpAusHeristo ind TImpAusHeristo
  THeristo = class(TObject)
  private
    FAnalyseNr: Integer;
    FHeristoNr: string;
    FKundeNr: Integer;
    FLfdNr: Integer;
    FPB_Nr: Integer;
    FPI: string;
    FZeilen: TStringlist;
  protected
    procedure ClearZeilen;
    function GetFeldAusZeilenNr(aZeile : Integer; aFeld : THeristo_Feld): string;
    function GetZeile(aZeile: Integer): string; overload; virtual; abstract;
  public
    constructor Create;
    destructor Destroy; override;
    function AddZeile: Integer;
    function AnzZeilen: Integer;
    function GetFeld(aZeile : TStringlist; aFeld : THeristo_Feld): string;
    function GetFeldAusZeile(aVonFeld, aFeld : THeristo_Feld; aZeile : String): string;
    function GetZeile(aZeile : TStringlist;aVonFeld, aBisFeld : THeristo_Feld): string; overload;
    procedure GetZeilen(aZeilen: TStringlist); virtual;
    procedure SetFeld(aZeile : TStringlist; aFeld : THeristo_Feld; const aWert : String);
    {{
    Sucht in der Klassen-Variablen "fZeilen" nach dem Element
    mit dem Index "aZeile", wenn er vorhanden ist, und ruft dann
    die Methode "SetFeld" auf.
    }
    procedure SetFeldInZeile(aZeile: Integer; aFeld: THeristo_Feld; const aWert: String);
    property AnalyseNr: Integer read FAnalyseNr write FAnalyseNr;
    //1 Wert wie Heristo-Feld "INSPLOT"
    property HeristoNr: string read FHeristoNr write FHeristoNr;
    //1 Wird nicht Versan-Datei geschrieben
    property KundeNr: Integer read FKundeNr write FKundeNr;
    //1 LfdNr aus Ladis
    property LfdNr: Integer read FLfdNr write FLfdNr;
    property PB_Nr: Integer read FPB_Nr write FPB_Nr;
    property PI: string read FPI write FPI;
    property Zeilen: TStringlist read FZeilen;
  end;

  TBasisSatzart2 = class(THeristo)
  protected
    function AddZeile: Integer;
    procedure Init;
    procedure InitZeile(aZeile : Integer); virtual; abstract;
    procedure SetFeldInZeile(aZeile : Integer; aFeld : THeristo_Feld; const aWert : String);
  end;


implementation

// TBasis
{
*********************************************************************************************** THeristo ***********************************************************************************************
}
constructor THeristo.Create;
begin
  inherited Create;
  FZeilen := TStringlist.Create;
end;

destructor THeristo.Destroy;
begin
  ClearZeilen;
  FZeilen.Free;
  inherited destroy;
end;

function THeristo.AddZeile: Integer;
begin
  FZeilen.Add('');
  result := FZeilen.Count;
end;

function THeristo.AnzZeilen: Integer;
begin
  result := FZeilen.Count;
end;

procedure THeristo.ClearZeilen;
var
  i : Integer;
begin
  for I := 0 to FZeilen.Count-1 do
  begin
    if Assigned(FZeilen.Objects[i])then
      FZeilen.Objects[i].Free;
  end;
  FZeilen.Clear;
end;

function THeristo.GetFeld(aZeile : TStringlist; aFeld : THeristo_Feld): string;
begin
  result := aZeile.Values[GetEnumName(TypeInfo(THeristo_Feld),Ord(aFeld))];
end;

function THeristo.GetFeldAusZeile(aVonFeld, aFeld : THeristo_Feld; aZeile : String): string;
var
  I: THeristo_Feld;
  mVonPos : integer;
begin
  result := '';
  mVonPos := 0;
  for I := aVonFeld to Pred(aFeld) do
    Inc(mVonPos,cHeristoFeldLaengen[i]);

  if mVonPos > 0 then
    result := Copy(aZeile,mVonPos+1,cHeristoFeldLaengen[aFeld]);
end;

function THeristo.GetFeldAusZeilenNr(aZeile : Integer; aFeld : THeristo_Feld): string;
var
  mZeile : TStringlist;
begin
  if(aZeile >= Zeilen.Count)then
  begin
    result := '';
    exit;
  end;

  if(Assigned(Zeilen.Objects[aZeile]))then
    mZeile := TStringlist(Zeilen.Objects[aZeile])
  else
    mZeile := Zeilen;

  result := mZeile.Values[GetEnumName(TypeInfo(THeristo_Feld),Ord(aFeld))];
end;

function THeristo.GetZeile(aZeile : TStringlist;aVonFeld, aBisFeld : THeristo_Feld): string;
var
  i : THeristo_Feld;
begin
  result := '';
  for I := aVonFeld to aBisFeld do
    result := result + GetFeld(aZeile,i);
end;

procedure THeristo.GetZeilen(aZeilen: TStringlist);
var
  I: Integer;
begin
  aZeilen.Clear;
  for I := 0 to Zeilen.Count-1 do
  begin
    aZeilen.Add(GetZeile(i));
  end;
end;

procedure THeristo.SetFeld(aZeile : TStringlist; aFeld : THeristo_Feld; const aWert : String);
begin
  aZeile.Values[GetEnumName(TypeInfo(THeristo_Feld),Ord(aFeld))] := aWert;
end;

procedure THeristo.SetFeldInZeile(aZeile: Integer; aFeld: THeristo_Feld; const aWert: String);
var
  mZeile : TStringlist;
begin
  if((FZeilen.Count > 0)and(FZeilen.Count > aZeile)and(Assigned(FZeilen.Objects[aZeile])))then
  begin
    mZeile := TStringlist(FZeilen.Objects[aZeile]);
    SetFeld(mZeile, aFeld, aWert);
  end;
end;

{
******************************************************************************************** TBasisSatzart2 ********************************************************************************************
}
function TBasisSatzart2.AddZeile: Integer;
begin
  fZeilen.AddObject(IntToStr(fZeilen.Count),TStringlist.Create);
  InitZeile(fZeilen.Count-1);
  result := fZeilen.Count;
end;

procedure TBasisSatzart2.Init;
var
  i: Integer;
begin
  for i := 0 to fZeilen.Count-1 do
  begin
    InitZeile(i);
  end;
end;

procedure TBasisSatzart2.SetFeldInZeile(aZeile : Integer; aFeld : THeristo_Feld; const aWert : String);
var
  mZeile : TStringlist;
begin
  if ((fZeilen.Count > 0)and(fZeilen.Count-1 <= aZeile)) then
  begin
    mZeile := TStringlist(fZeilen.Objects[aZeile]);
    inherited SetFeld(mZeile, aFeld, aWert);
  end;
end;


end.
