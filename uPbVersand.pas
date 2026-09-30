unit uPbVersand;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uProbenAnalyse, Typen ;

type
  TPbVersandStatus =  (pbvsUnbestimmt,
                       pbvsNeu,
                       pbvsFertigFuerVersand,
                       pbvsVersendet,
                       pbvsAbgeschlossen,
                       pbvsNeuOhneDatei,
                       pbvsDeleted);
const
  cPbVersandStatus : array[TPbVersandStatus] of string[20] = ('Unbestimmt', 'Neu', 'In Outlook Email', 'Versendet', 'Abgeschlossen', 'NeuOhneDatei', 'Deleted');

type
  IPbVersand = interface(IProbenAnalyse)
    ['{9AFE4409-1C2D-4C96-931F-712DEEB825B3}']
    function GetDatei: string; stdcall;
    function GetNurDateiname: string; stdcall;
    function GetEigeneMail: Boolean; stdcall;
    function GetStatus: TPbVersandStatus; stdcall;
    procedure SetDatei(Value: string); stdcall;
    procedure SetEigeneMail(Value: Boolean); stdcall;
    procedure SetStatus(Value: TPbVersandStatus); stdcall;
    function GetBrukerFehlt: Boolean;
    procedure SetBrukerFehlt(Value: Boolean); stdcall;
    function GetBemerkung: string; stdcall;
    function GetBemerkungPbWesen: string; stdcall;
    procedure SetBemerkung(const Value: string); stdcall;
    procedure SetBemerkungPbWesen(const Value: string); stdcall;
    function GetFormularTyp: TFormularTyp; stdcall;
    procedure SetFormularTyp(Value: TFormularTyp); stdcall;
    property Datei: string read GetDatei write SetDatei;
    property NurDateiname: string read GetNurDateiname;
    property EigeneMail: Boolean read GetEigeneMail write SetEigeneMail;
    property Status: TPbVersandStatus read GetStatus write SetStatus;
    property Bemerkung: string read GetBemerkung write SetBemerkung;
    property BemerkungPbWesen: string read GetBemerkungPbWesen write SetBemerkungPbWesen;
    property FormularTyp: TFormularTyp read GetFormularTyp write SetFormularTyp;
    property BrukerFehlt: Boolean read GetBrukerFehlt write SetBrukerFehlt;
  end;

  TPbVersand = class(TProbenAnalyse, IPbVersand, IProbenAnalyse)
  private
    fDatei: string;
    fEigeneMail: Boolean;
    fStatus: TPbVersandStatus;
    fOk: Boolean;
    fBemerkung: string;
    fBemerkungPbWesen: string;
    fEmailAdressen: TStringlist;
    fUnformatedFileTimeStamp: string;
    fDbID: Integer;
    fFormularTyp: TFormularTyp;
    fBrukerFehlt: Boolean;
    function GetDatei: string; stdcall;
    function GetEigeneMail: Boolean; stdcall;
    function GetStatus: TPbVersandStatus; stdcall;
    procedure SetDatei(Value: string); stdcall;
    procedure SetEigeneMail(Value: Boolean); stdcall;
    procedure SetStatus(Value: TPbVersandStatus); stdcall;
    function GetNurDateiname: string; stdcall;
    function GetFormatedFileTimestamp: string;
    function GetBemerkung: string; stdcall;
    procedure SetBemerkung(const Value: string); stdcall;
    function GetBemerkungPbWesen: string; stdcall;
    procedure SetBemerkungPbWesen(const Value: string); stdcall;
    function GetFormularTyp: TFormularTyp; stdcall;
    procedure SetFormularTyp(Value: TFormularTyp); stdcall;
    function GetBrukerFehlt: Boolean;
    procedure SetBrukerFehlt(Value: Boolean); stdcall;
  public
    constructor Create(const aDatei, aPB: string; aPI: Int64; const aAnalyse, aAnalyseName: string; aDataRowID, aKundeNr: Integer; const aKundeName: string; aEigeneMail: Boolean; aStatus: TPbVersandStatus; AOk: Boolean; aULfd: integer; const aBemerkung, aBemerkungPbWesen: string; aDbID: Integer; const aFileTimeStamp: string; aFormularTyp: TFormularTyp; aGenehmigt: Boolean; aPA: Integer; aPortalNotizen: string; aTerminDatum: TDateTime);
    destructor Destroy; override;
    function Copy: IProbenAnalyse; virtual;
    class procedure StaticFuelleVersandStatusListe(aListe: TStrings); overload; static;
    class procedure StaticFuelleVersandStatusListe(aListe: TStrings; aWeglassen: TArray<TPbVersandStatus>); overload; static;
    property Datei: string read GetDatei write SetDatei;
    property EigeneMail: Boolean read GetEigeneMail write SetEigeneMail;
    property Status: TPbVersandStatus read GetStatus write SetStatus;
    {{
    Wird zurzeit nur verwendet, um zu bestimmen, ob die Daten versendet werden sollen.
    }
    property Ok: Boolean read fOk write fOk;
    property NurDateiname: string read GetNurDateiname;
    property Bemerkung: string read GetBemerkung write SetBemerkung;
    property BemerkungPbWesen: string read GetBemerkungPbWesen write SetBemerkungPbWesen;
    {{
    Die Liste wird im Konstruktor angelegt und im Destruktor freigegeben, gehoert
    also der Klasse. Deswegen kein Schreibzugriff: eine Zuweisung von aussen wuerde
    die vorhandene Liste verwaisen lassen (Leak) und den Destruktor zu einem
    Double-Free machen. Inhalt aendern ueber "EmailAdressen.Assign(...)".
    }
    property EmailAdressen: TStringlist read fEmailAdressen;
    property UnformatedFileTimeStamp: string read fUnformatedFileTimeStamp write fUnformatedFileTimeStamp;
    property DbID: Integer read fDbID write fDbID;
    property FormatedFileTimestamp: string read GetFormatedFileTimestamp;
    property FormularTyp: TFormularTyp read GetFormularTyp write SetFormularTyp;
    property BrukerFehlt: Boolean read GetBrukerFehlt write SetBrukerFehlt;
  end;

  TPbVersandListe = class(TProbenAnalysenListe)
  public
    type
      TSortKundeNrEineMail = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortDatei = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortBrukerFehlt = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortPbKundeFormularTypDatei = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

      TSortPbFormularTypDatei = class(TComparer<IProbenAnalyse>)
        function Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer; override;
      end;

    function FindPB(const aPbMitVersion: string; aFindList: TPbVersandListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindDatei(const aDatei: string; aFindList: TPbVersandListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    function FindPbKundeFormularTypDatei(const aDatei: string; aKundeNr: LongWord; aFormularTyp: TFormularTyp; const aPBmitVersion: string; aFindList: TPbVersandListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
    procedure SortDatei;
    procedure SortPbKundeFormularTypDatei;
    procedure SortPbFormularTypDatei;
  end;


implementation


uses uAnalyse, System.IOUtils, uEMail, System.DateUtils, JclStrings, uException;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPbVersand **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPbVersand.Create(const aDatei, aPB: string; aPI: Int64; const aAnalyse, aAnalyseName: string; aDataRowID, aKundeNr: Integer; const aKundeName: string; aEigeneMail: Boolean; aStatus: TPbVersandStatus; AOk: Boolean; aULfd: integer; const aBemerkung, aBemerkungPbWesen: string; aDbID: Integer; const aFileTimeStamp: string; aFormularTyp: TFormularTyp; aGenehmigt: Boolean; aPA: Integer; aPortalNotizen: string; aTerminDatum: TDateTime);
begin
  inherited Create(TPbVersand.StaticGetPB(aPB),
                   TPbVersand.StaticGetVersion(aPB),
                   aPI,
                   aAnalyse,
                   aAnalyseName,
                   aKundeNr,
                   aKundeName,
                   aDataRowID,
                   aULfd,
                   aPA,
                   aGenehmigt,
                   aPortalNotizen,
                   aTerminDatum);
  fDatei := aDatei;
  fEigeneMail := aEigeneMail;
  fStatus := aStatus;
  fOk := AOk;
  fBemerkung := aBemerkung;
  BemerkungPbWesen := aBemerkungPbWesen;
  fEmailAdressen := TStringList.Create();
  TEmail.StaticExtractEmailAdressen(aBemerkung, fEmailAdressen);
  TEmail.StaticExtractEmailAdressen(aBemerkungPbWesen, fEmailAdressen);
  // Manchmal wird der Dateiname ohne Pfad uebergeben.
  // Dann wirft "TFile.GetLastWriteTime(aDatei)" eine Exception.
  // Deswegen erst mit "FileExists" pruefen.
//  if(FileExists(aDatei))
//  then fFileTimeStamp := TFile.GetLastWriteTime(aDatei);
  fDbID := aDbID;
  fUnformatedFileTimeStamp := aFileTimeStamp;
  fFormularTyp := aFormularTyp;
end;

destructor TPbVersand.Destroy;
begin
  FreeAndNil(fEmailAdressen);
  inherited Destroy;
end;

function TPbVersand.Copy: IProbenAnalyse;
var
  mKopie: IPbVersand;
begin
  mKopie := TPbVersand.Create(Datei,PbMitVersion,PI, Analyse, AnalyseName,DataRowID,
                              KundeNr, KundeName, EigeneMail, Status, Ok, ULfd, Bemerkung,
                              BemerkungPbWesen, DbID, UnformatedFileTimeStamp, FormularTyp,
                              Boolean(Genehmigt), PA, PortalNotizen, Termindatum );
  // "BrukerFehlt" wird nicht ueber den Konstruktor gesetzt und muss deswegen
  // hier ausdruecklich uebernommen werden.
  mKopie.BrukerFehlt := BrukerFehlt;
  result := mKopie;
end;

function TPbVersand.GetBemerkung: string;
begin
  result := fBemerkung;
end;

function TPbVersand.GetBemerkungPbWesen: string;
begin
  result := fBemerkungPbWesen;
end;

function TPbVersand.GetBrukerFehlt: Boolean;
begin
  result := fBrukerFehlt;
end;

function TPbVersand.GetDatei: string;
begin
  result := fDatei;
end;

function TPbVersand.GetEigeneMail: Boolean;
begin
  result := fEigeneMail;
end;

function TPbVersand.GetFormatedFileTimestamp: string;
var
  mDay, mMonth, mYear, mHour, mMinute, mSek : string;
begin
  result := '';

  if(Trim(fUnformatedFileTimeStamp) <> '')
  then begin
    if(length(fUnformatedFileTimeStamp) <> 14)
    then raise ELadisException.CreateFmt('TPbVersand.GetFormatedFileTimestamp' + #13#10 + '"fUnformatedFileTimeStamp" (%s) ist ungültig!',[fUnformatedFileTimeStamp]);

    mDay := StrLeft(fUnformatedFileTimeStamp,2);
    mMonth := StrMid(fUnformatedFileTimeStamp,3,2);
    mYear := StrMid(fUnformatedFileTimeStamp,5,4);
    mHour := StrMid(fUnformatedFileTimeStamp,9,2);
    mMinute := StrMid(fUnformatedFileTimeStamp,11,2);
    mSek := StrRight(fUnformatedFileTimeStamp,2);
    result := Format('%s.%s.%s %s:%s:%s',[mDay, mMonth, mYear, mHour, mMinute, mSek]);
  end;
end;

function TPbVersand.GetFormularTyp: TFormularTyp;
begin
  result := fFormularTyp;
end;

function TPbVersand.GetNurDateiname: string;
begin
  result := TPath.GetFileName(fDatei);
end;

function TPbVersand.GetStatus: TPbVersandStatus;
begin
  result := fStatus;
end;

procedure TPbVersand.SetBemerkung(const Value: string);
begin
  fBemerkung := Value;
end;

procedure TPbVersand.SetBemerkungPbWesen(const Value: string);
begin
  fBemerkungPbWesen := Value;
end;

procedure TPbVersand.SetBrukerFehlt(Value: Boolean);
begin
  fBrukerFehlt := Value;
end;

procedure TPbVersand.SetDatei(Value: string);
begin
  fDatei := Value;
end;

procedure TPbVersand.SetEigeneMail(Value: Boolean);
begin
  fEigeneMail := Value;
end;

procedure TPbVersand.SetFormularTyp(Value: TFormularTyp);
begin
  fFormularTyp := Value;
end;

procedure TPbVersand.SetStatus(Value: TPbVersandStatus);
begin
  fStatus := Value;
end;

class procedure TPbVersand.StaticFuelleVersandStatusListe(aListe: TStrings);
begin
  TPbVersand.StaticFuelleVersandStatusListe(aListe, TArray<TPbVersandStatus>.Create());
end;

class procedure TPbVersand.StaticFuelleVersandStatusListe(aListe: TStrings; aWeglassen: TArray<TPbVersandStatus>);

  // "TArray.BinarySearch" setzt ein sortiertes Array voraus. "aWeglassen" wird
  // von den Aufrufern unsortiert uebergeben, deswegen hier lineare Suche.
  function IstWegzulassen(aStatus: TPbVersandStatus): Boolean;
  var
    mWeglassen: TPbVersandStatus;
  begin
    result := false;
    for mWeglassen in aWeglassen
    do begin
      if(mWeglassen = aStatus)
      then Exit(true);
    end;
  end;

var
  I: TPbVersandStatus;
begin
  aListe.Clear;
  for I := Low(TPbVersandStatus) to High(TPbVersandStatus)
  do begin
    if not IstWegzulassen(I)
    then aListe.Add(cPbVersandStatus[i]);
  end;
end;


{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPbVersandListe ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPbVersandListe.FindDatei(const aDatei: string; aFindList: TPbVersandListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortDatei: TSortDatei;
begin
  mSortDatei:= TSortDatei.Create;
  try
    result := Find(TPbVersand.Create(aDatei,
                                     '',
                                     0,
                                     '',
                                     '',
                                     0,
                                     0,
                                     '',
                                     false,
                                     TPbVersandStatus.pbvsUnbestimmt,
                                     false,
                                     0,
                                     '',
                                     '',
                                     0,
                                     '',
                                     TFormularTyp.ftUnbestimmt,
                                     false,
                                     0,
                                     '',
                                     0),
                                     aFindList,
                                     mSortDatei,
                                     aSorted,
                                     aStartIndex);
  finally
    mSortDatei.Free;
  end;
end;

function TPbVersandListe.FindPB(const aPbMitVersion: string; aFindList: TPbVersandListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortPB_MitVersion: TSortPB_MitVersion;
begin
  mSortPB_MitVersion := TSortPB_MitVersion.Create;
  try
    result := Find(TPbVersand.Create('', // aDatei,
                                     aPbmitVersion,
                                     0,
                                     '',
                                     '',
                                     0,
                                     0, // aKundeNr,
                                     '',
                                     false,
                                     TPbVersandStatus.pbvsUnbestimmt,
                                     false,
                                     0,
                                     '',
                                     '',
                                     0,
                                     '',
                                     TFormularTyp.ftUnbestimmt,
                                     false,
                                     0,
                                     '',
                                     0), // <-- TPbVersand.Create
                                     aFindList,
                                     mSortPB_MitVersion,
                                     aSorted,
                                     aStartIndex);
  finally
    mSortPB_MitVersion.Free;
  end;
end;

function TPbVersandListe.FindPbKundeFormularTypDatei(const aDatei: string; aKundeNr: LongWord; aFormularTyp: TFormularTyp; const aPBmitVersion: string; aFindList: TPbVersandListe; aSorted: Boolean = false; aStartIndex: Integer = 0): Boolean;
var
  mSortPbKundeFormularTypDatei: TSortPbKundeFormularTypDatei;
begin
  mSortPbKundeFormularTypDatei := TSortPbKundeFormularTypDatei.Create;
  try
    result := Find(TPbVersand.Create(aDatei,
                                     aPbmitVersion,
                                     0,
                                     '',
                                     '',
                                     0,
                                     aKundeNr,
                                     '',
                                     false,
                                     TPbVersandStatus.pbvsUnbestimmt,
                                     false,
                                     0,
                                     '',
                                     '',
                                     0,
                                     '',
                                     aFormularTyp,
                                     false,
                                     0,
                                     '',
                                     0), // <-- TPbVersand.Create
                                     aFindList,
                                     mSortPbKundeFormularTypDatei,
                                     aSorted,
                                     aStartIndex);
  finally
    mSortPbKundeFormularTypDatei.Free;
  end;
end;

procedure TPbVersandListe.SortDatei;
var
  mSortDatei: TPbVersandListe.TSortDatei;
begin
  mSortDatei:= TPbVersandListe.TSortDatei.Create;
  try
    Sort(mSortDatei);
  finally
    mSortDatei.Free;
  end;
end;

procedure TPbVersandListe.SortPbFormularTypDatei;
var
  mSortPbFormularTypDatei: TPbVersandListe.TSortPbFormularTypDatei;
begin
  mSortPbFormularTypDatei := TPbVersandListe.TSortPbFormularTypDatei.Create;
  try
    Sort(mSortPbFormularTypDatei);
  finally
    mSortPbFormularTypDatei.Free;
  end;
end;

procedure TPbVersandListe.SortPbKundeFormularTypDatei;
var
  mSortPbKundeFormularTypDatei: TSortPbKundeFormularTypDatei;
begin
  mSortPbKundeFormularTypDatei := TPbVersandListe.TSortPbKundeFormularTypDatei.Create;
  try
    Sort(mSortPbKundeFormularTypDatei);
  finally
    mSortPbKundeFormularTypDatei.Free;
  end;
end;

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPbVersandListe.TSortBrukerFehlt ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPbVersandListe.TSortBrukerFehlt.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mPbVersand1, mPbVersand2: IPbVersand;
begin
  mPbVersand1 := aProbenAnalyse1 as IPbVersand;
  mPbVersand2 := aProbenAnalyse2 as IPbVersand;
  result := Integer(mPbVersand1.BrukerFehlt) - Integer(mPbVersand2.BrukerFehlt);
end;

{
****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPbVersandListe.TSortDatei ******************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPbVersandListe.TSortDatei.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mPbVersand1, mPbVersand2: IPbVersand;
begin
  mPbVersand1 := aProbenAnalyse1 as IPbVersand;
  mPbVersand2 := aProbenAnalyse2 as IPbVersand;
  result := CompareStr(mPbVersand1.NurDateiname,mPbVersand2.NurDateiname);
end;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPbVersandListe.TSortKundeNrEineMail *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPbVersandListe.TSortKundeNrEineMail.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mPbVersand1, mPbVersand2: IPbVersand;
begin
  mPbVersand1 := aProbenAnalyse1 as IPbVersand;
  mPbVersand2 := aProbenAnalyse2 as IPbVersand;
  result := mPbVersand1.KundeNr - mPbVersand2.KundeNr;
  if (result = 0)
  then result := Integer(mPbVersand1.EigeneMail) - Integer(mPbVersand2.EigeneMail);
end;

{
*********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TPbVersandListe.TSortPbFormularTypDatei ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPbVersandListe.TSortPbFormularTypDatei.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mPbVersand1, mPbVersand2: IPbVersand;
begin
  mPbVersand1 := aProbenAnalyse1 as IPbVersand;
  mPbVersand2 := aProbenAnalyse2 as IPbVersand;
  result := CompareStr(mPbVersand1.PbMitVersion, mPbVersand2.PbMitVersion);
  if(result = 0)
  then begin
    result := Integer(mPbVersand1.FormularTyp) - Integer(mPbVersand2.FormularTyp);
    if(result = 0)
    then  result := CompareStr(mPbVersand1.NurDateiname,mPbVersand2.NurDateiname);
  end; //if
end;

{
********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPbVersandListe.TSortPbKundeFormularTypDatei *********************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
function TPbVersandListe.TSortPbKundeFormularTypDatei.Compare(const aProbenAnalyse1, aProbenAnalyse2: IProbenAnalyse): Integer;
var
  mPbVersand1, mPbVersand2: IPbVersand;
begin
  mPbVersand1 := aProbenAnalyse1 as IPbVersand;
  mPbVersand2 := aProbenAnalyse2 as IPbVersand;
  result := CompareStr(mPbVersand1.PbMitVersion, mPbVersand2.PbMitVersion);
  if(result = 0)
  then begin
    result := mPbVersand1.KundeNr - mPbVersand2.KundeNr;
    if(result = 0)
    then begin
      result := Integer(mPbVersand1.FormularTyp) - Integer(mPbVersand2.FormularTyp);
      if(result = 0)
      then  result := CompareStr(mPbVersand1.NurDateiname,mPbVersand2.NurDateiname);
    end; //if
  end; //if
end;

end.
