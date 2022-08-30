unit uLafaktu;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uException,Typen,Mvz, System.Generics.Collections, System.Generics.Defaults,
  uBasisList;
type
  ELafaktu = class(ELadisException)
  end;

  EFakturUngleich = class(ELafaktu)
  end;

  TLafaktuStatus = (lafOk, lafUngleich, lafNichtvorhanden);
  TLafaktuBelegTyp = ( laRechnung, laGutschrift);
const
  cLafaktuBelegTyp : array[TLafaktuBelegTyp] of String[1] = ('R', 'G');

type
  IFakturBelegKopf = interface;
  TLafaktuKopfDataListe = class;

  TLafaktuKopfLoadData = class(TObject)
  private
    fAnzahlRecords: Integer;
    fLafaktuBelegTyp: TLafaktuBelegTyp;
    fDateiname: string;
    fTouchedRecords: Integer;
  public
    property AnzahlRecords: Integer read fAnzahlRecords write fAnzahlRecords;
    property LafaktuBelegTyp: TLafaktuBelegTyp read fLafaktuBelegTyp write fLafaktuBelegTyp;
    property Dateiname: string read fDateiname write fDateiname;
    property TouchedRecords: Integer read fTouchedRecords write fTouchedRecords;
  end;

  TLadisKopfData = class(TObject)
  private
    fLadisFakturAuftragType: AuftragType;
    fDatenbankID: Integer;
    fJahr: Integer;
  public
    procedure ClearLadisDaten;
    property LadisFakturAuftragType: AuftragType read fLadisFakturAuftragType write fLadisFakturAuftragType;
    property DatenbankID: Integer read fDatenbankID write fDatenbankID;
    property Jahr: Integer read fJahr write fJahr;
  end;

  TLadisLoadKopfFn = reference to procedure(aKopf: TLadisKopfData; var aLadisKopfFnData: TLafaktuKopfLoadData);
  TLadisBeforeLoadKopfFn = reference to procedure(var aLadisKopfFnData: TLafaktuKopfLoadData);
  TLadisAfterLoadKopfFn = reference to procedure(var aLadisKopfFnData: TLafaktuKopfLoadData);
  TLadisAbbruchKopfFn = reference to function (var aLadisKopfFnData: TLafaktuKopfLoadData): Boolean;

  IFakturBeleg = interface(IInterface)
    function LadisLoad(aSatzNr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType): Boolean;
    function GetAnzRecords(aFileStream: TFileStream = nil): Integer;
    function GetDbID: Integer; stdcall;
    procedure SetDbID(Value: Integer); stdcall;
    property DbID: Integer read GetDbID write SetDbID;
  end;

  IFakturBelegKopf = interface(IFakturBeleg)
    function GetNummer: Integer; stdcall;
    function GetBelegTyp: AnsiChar; stdcall;
    function GetLadisAuftrag: AuftragType; stdcall;
    procedure SetLadisAuftrag(Value: AuftragType); stdcall;
    function GetJahr:integer;
    procedure SetJahr(Value: Integer);
    function LadisLoadBelegNr(aBelegNr, aJahr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean; stdcall;
    procedure LadisLoad(aJahr: Integer; aBelegTyp: TLafaktuBelegTyp; aBeforeLoadFn: TLadisBeforeLoadKopfFn; aLadisLoadFn: TLadisLoadKopfFn; aAbbruchFn: TLadisAbbruchKopfFn; aAfterLoadFn: TLadisAfterLoadKopfFn); overload;
    property BelegTyp: AnsiChar read GetBelegTyp;
    property LadisAuftrag: AuftragType read GetLadisAuftrag write SetLadisAuftrag;
    property Jahr: integer read GetJahr write SetJahr;
  end;

  IFakturBelegPos = interface(IFakturBeleg)
    function GetLadisAuftragPos: LafaktuAuftragPostenType; stdcall;
    procedure SetLadisAuftragPos(Value: LafaktuAuftragPostenType); stdcall;
    function GetPosIndex: Integer; stdcall;
    procedure SetPosIndex(Value: Integer); stdcall;
    function GetStatus: TLafaktuStatus; stdcall;
    procedure SetStatus(Value: TLafaktuStatus); stdcall;
    function GetUlfd: Integer; stdcall;
    procedure SetUlfd(Value: Integer); stdcall;
    property LadisAuftragPos: LafaktuAuftragPostenType read GetLadisAuftragPos write SetLadisAuftragPos;
    property PosIndex: Integer read GetPosIndex write SetPosIndex;
    property Status: TLafaktuStatus read GetStatus write SetStatus;
    property Ulfd: Integer read GetUlfd write SetUlfd;
  end;

  TLafaktu = class(TInterfacedObject)
  private
    //1 Aufrufer muss Instanz von TFileStream freigeben
    function GetAuftragsKopfDatei(aJahr: Integer): TFileStream;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    function GetAuftragsPosDatei(aJahr: Integer; aBelegArt: char; aKopfNummer: Integer): TFileStream;
  public
    const
      cRechnung = 'R';
      cGutschrift = 'G';
      cExportFehlerProtokollDatei = 'Lafaktu-Export-Fehler-Protokoll';
    //1 Aufrufer muss Instanz von TMVerz freigeben
    class function StaticGetAuftragsKopfIndexDatei(aJahr: Integer): TMVerz; static;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    class function StaticGetRgKopfDatei(aJahr:Integer): TFileStream; static;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    class function StaticGetGuKopfDatei(aJahr:Integer): TFileStream; static;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    class function StaticGetGuPosDatei(aJahr, aKopfNummer: Integer): TFileStream; static;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    class function StaticGetRgPosDatei(aJahr, aKopfNummer: Integer): TFileStream; static;
    class function StaticProtokollOrdner: string; static;
  end;

  TLafaktuKopfDataListe = class(TBasislist<TLadisKopfData>)
  end;


implementation

uses
  Sonstig;

{
************************************************************************************************************************************************************************************************************************************************** TLadisKopfData **************************************************************************************************************************************************************************************************************************************************
}
procedure TLadisKopfData.ClearLadisDaten;
begin
  Clear(fLadisFakturAuftragType,Sizeof(fLadisFakturAuftragType));
end;

{
***************************************************************************************************************************************************************************************************************************************************** TLafaktu *****************************************************************************************************************************************************************************************************************************************************
}
//1 Aufrufer muss Instanz von TFileStream freigeben
function TLafaktu.GetAuftragsKopfDatei(aJahr: Integer): TFileStream;
var
  mFilename : string;
begin
  // Auch die Gutschriften sind (trotz des irreführenden '\R') in der Datei.
  mFilename := NormDirVz+'LAFAKTU\R'+ Noblank(Stri(aJahr))+ '\AUFTRAG'+'.DES';
  if FileExists(mFilename)
  then result := TFileStream.Create(mFilename,fmOpenReadWrite or fmShareDenyNone)
  else result := nil;
end;

//1 Aufrufer muss Instanz von TFileStream freigeben
function TLafaktu.GetAuftragsPosDatei(aJahr: Integer; aBelegArt: char; aKopfNummer: Integer): TFileStream;
var
  mFilename : string;
begin
  mFilename := NormDirVz + 'LAFAKTU\R' + Noblank(Stri(aJahr))+ '\' + aBelegArt + Noblank(Stri(abs(aKopfNummer)))+'.DES';
  if FileExists(mFilename)
  then result := TFileStream.Create(mFilename,fmOpenReadWrite or fmShareDenyNone)
  else result := nil;
end;

//1 Aufrufer muss Instanz von TMVerz freigeben
class function TLafaktu.StaticGetAuftragsKopfIndexDatei(aJahr: Integer): TMVerz;
var
  mFilename : string;
begin
  // Auch die Gutschriften sind (trotz des irreführenden '\R') in der Datei.
  mFilename := NormDirVz+'LAFAKTU\R'+ Noblank(Stri(aJahr))+ '\AUFTRNR.VES';
  if not FileExists(mFilename)
  then begin
    result := nil;
    exit;
  end;
  result := TMVerz.Create;
  result.Assign(mFilename,4,0);
end;

//1 Aufrufer muss Instanz von TFileStream freigeben
class function TLafaktu.StaticGetGuKopfDatei(aJahr:Integer): TFileStream;
var
  mLafaktu : TLafaktu;
begin
  mLafaktu := TLafaktu.Create;
  try
    result := mLafaktu.GetAuftragsKopfDatei(aJahr);
  finally
    mLafaktu.Free;
  end;
end;

//1 Aufrufer muss Instanz von TFileStream freigeben
class function TLafaktu.StaticGetGuPosDatei(aJahr, aKopfNummer: Integer): TFileStream;
var
  mLafaktu : TLafaktu;
begin
  mLafaktu := TLafaktu.Create;
  try
    result := mLafaktu.GetAuftragsPosDatei(aJahr, cGutschrift, aKopfNummer);
  finally
    mLafaktu.Free;
  end;
end;

//1 Aufrufer muss Instanz von TFileStream freigeben
class function TLafaktu.StaticGetRgKopfDatei(aJahr:Integer): TFileStream;
var
  mLafaktu : TLafaktu;
begin
  mLafaktu := TLafaktu.Create;
  try
    result := mLafaktu.GetAuftragsKopfDatei(aJahr);
  finally
    mLafaktu.Free;
  end;
end;

//1 Aufrufer muss Instanz von TFileStream freigeben
class function TLafaktu.StaticGetRgPosDatei(aJahr, aKopfNummer: Integer): TFileStream;
var
  mLafaktu : TLafaktu;
begin
  mLafaktu := TLafaktu.Create;
  try
    result := mLafaktu.GetAuftragsPosDatei(aJahr, cRechnung, aKopfNummer );
  finally
    mLafaktu.Free;
  end;
end;

class function TLafaktu.StaticProtokollOrdner: string;
begin
  result := NormDirVz + 'Lafaktu-Protokolle\';
  ForceDirectories(result);
end;



end.
