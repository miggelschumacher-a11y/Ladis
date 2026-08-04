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

  EFakturAutoExport = class(ELafaktu)
  end;

  EFakturRecordisLocked = class(ELafaktu)
  end;

  EFakturFileNotExists = class(ELafaktu)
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
    fDateiname: string;
    fLafaktuBelegTyp: TLafaktuBelegTyp;
    fTouchedRecords: Integer;
  public
    property AnzahlRecords: Integer read fAnzahlRecords write fAnzahlRecords;
    property Dateiname: string read fDateiname write fDateiname;
    property LafaktuBelegTyp: TLafaktuBelegTyp read fLafaktuBelegTyp write fLafaktuBelegTyp;
    property TouchedRecords: Integer read fTouchedRecords write fTouchedRecords;
  end;

  TLadisKopfData = class(TObject)
  private
    fDatenbankID: Integer;
    fJahr: Integer;
    fLadisFakturAuftragType: AuftragType;
  public
    procedure ClearLadisDaten;
    property DatenbankID: Integer read fDatenbankID write fDatenbankID;
    property Jahr: Integer read fJahr write fJahr;
    property LadisFakturAuftragType: AuftragType read fLadisFakturAuftragType write fLadisFakturAuftragType;
  end;

  TLadisLoadKopfFn = reference to procedure(aKopf: TLadisKopfData; var aLadisKopfFnData: TLafaktuKopfLoadData);
  TLadisBeforeLoadKopfFn = reference to procedure(var aLadisKopfFnData: TLafaktuKopfLoadData);
  TLadisAfterLoadKopfFn = reference to procedure(var aLadisKopfFnData: TLafaktuKopfLoadData);
  TLadisAbbruchKopfFn = reference to function (var aLadisKopfFnData: TLafaktuKopfLoadData): Boolean;

  IFakturBeleg = interface(IInterface)
    function GetAnzRecords(aJahr: Integer = 0; aFileStream: TFileStream = nil): Integer;
    function GetDbID: Integer; stdcall;
    function LadisLoad(aSatzNr, aJahr: Integer; aFileStream: TFileStream; var aLadisFakturAuftrag: AuftragType): Boolean;
    procedure SetDbID(Value: Integer); stdcall;
    property DbID: Integer read GetDbID write SetDbID;
  end;

  IFakturBelegKopf = interface(IFakturBeleg)
    function GetBelegTyp: AnsiChar; stdcall;
    function GetJahr: Integer;
    function GetLadisAuftrag: AuftragType; stdcall;
    function GetNummer: Integer; stdcall;
    procedure LadisLoad(aJahr: Integer; aBelegTyp: TLafaktuBelegTyp; aBeforeLoadFn: TLadisBeforeLoadKopfFn; aLadisLoadFn: TLadisLoadKopfFn; aAbbruchFn: TLadisAbbruchKopfFn; aAfterLoadFn: TLadisAfterLoadKopfFn); overload;
    function LadisLoadBelegNr(aBelegNr: Integer; aBelegTyp: TLafaktuBelegTyp): Boolean; overload; stdcall;
    procedure SetJahr(Value: Integer);
    procedure SetLadisAuftrag(Value: AuftragType); stdcall;
    function GetPaListe: TIntegerList; stdcall;
    procedure SetPaListe(Value: TIntegerList); stdcall;
    property BelegTyp: AnsiChar read GetBelegTyp;
    property Jahr: Integer read GetJahr write SetJahr;
    property LadisAuftrag: AuftragType read GetLadisAuftrag write SetLadisAuftrag;
    property PaListe: TIntegerList read GetPaListe write SetPaListe;
  end;

  IFakturBelegPos = interface(IFakturBeleg)
    function GetLadisAuftragPos: LafaktuAuftragPostenType; stdcall;
    function GetPosIndex: Integer; stdcall;
    function GetStatus: TLafaktuStatus; stdcall;
    function GetUlfd: Integer; stdcall;
    procedure SetLadisAuftragPos(Value: LafaktuAuftragPostenType); stdcall;
    procedure SetPosIndex(Value: Integer); stdcall;
    procedure SetStatus(Value: TLafaktuStatus); stdcall;
    procedure SetUlfd(Value: Integer); stdcall;
    property LadisAuftragPos: LafaktuAuftragPostenType read GetLadisAuftragPos write SetLadisAuftragPos;
    property PosIndex: Integer read GetPosIndex write SetPosIndex;
    property Status: TLafaktuStatus read GetStatus write SetStatus;
    property Ulfd: Integer read GetUlfd write SetUlfd;
  end;

  TLafaktu = class(TInterfacedObject)
  private
      fLadisFaktuSatz: FaktuType;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    function GetAuftragsKopfDatei(aJahr: Integer): TFileStream;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    function GetAuftragsPosDatei(aJahr: Integer; aBelegArt: char; aKopfNummer: Integer): TFileStream;
  public
    const
      cExportFehlerProtokollDatei = 'Lafaktu-Export-Fehler-Protokoll';
      cGutschrift = 'G';
      cRechnung = 'R';
    //1 Aufrufer muss Instanz von TMVerz freigeben
    class function StaticGetAuftragsKopfIndexDatei(aJahr: Integer): TMVerz; static;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    class function StaticGetGuKopfDatei(aJahr:Integer): TFileStream; static;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    class function StaticGetGuPosDatei(aJahr, aKopfNummer: Integer): TFileStream; static;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    class function StaticGetRgKopfDatei(aJahr:Integer): TFileStream; static;
    //1 Aufrufer muss Instanz von TFileStream freigeben
    class function StaticGetRgPosDatei(aJahr, aKopfNummer: Integer): TFileStream; static;
    class function StaticGetFakturDatum(aPaNr: Integer): TDateTime; static;
    class function StaticProtokollOrdner: string; static;
    property LadisFaktuSatz: FaktuType read fLadisFaktuSatz write fLadisFaktuSatz;
  end;

  TLafaktuKopfDataListe = class(TBasislist<TLadisKopfData>)
  end;

  TDruckePA = class
  private
    fProbenSatzStream: TMemoryStream;
    fLafaktu: TLafaktu;
    fPI_Liste: TStringlist;
  public
    constructor CreateDruckePA;
    destructor destroy;override;
    property ProbenSatzStream: TMemoryStream read fProbenSatzStream;
    property Lafaktu : TLafaktu read fLafaktu;
    property PI_Liste: TStringlist read fPI_Liste write fPI_Liste;
  end;




implementation

uses
  Sonstig,JclStrings, uConvertDatum, NetzIO, Calls;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************ TLadisKopfData ************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TLadisKopfData.ClearLadisDaten;
begin
  Clear(fLadisFakturAuftragType,Sizeof(fLadisFakturAuftragType));
end;

//1 Aufrufer muss Instanz von TFileStream freigeben
{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TLafaktu ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
//1 Aufrufer muss Instanz von TFileStream freigeben
function TLafaktu.GetAuftragsKopfDatei(aJahr: Integer): TFileStream;
var
  mFilename : string;
begin
  result := nil;
  // Auch die Gutschriften sind (trotz des irreführenden '\R') in der Datei.
  mFilename := NormDirVz+'LAFAKTU\R'+ Noblank(Stri(aJahr))+ '\AUFTRAG'+'.DES';
  if FileExists(mFilename)
  then begin
    try
      result := TFileStream.Create(mFilename,fmOpenReadWrite or fmShareDenyNone)
    except
      on E:Exception
      do begin
        if(StrFind('Der Prozess kann nicht auf die Datei zugreifen, da sie von einem anderen Prozess verwendet wird', E.Message) > 0)
        then raise EFakturRecordisLocked.Create(E.Message)
        else raise ELadisException.Create(E.Message);
      end;
    end;
  end
  else raise EFakturFileNotExists.CreateFmt('TLafaktu.GetAuftragsKopfDatei'+#13#10+'Datei "%s" nicht gefunden!',[mFilename]);
end;

//1 Aufrufer muss Instanz von TFileStream freigeben
function TLafaktu.GetAuftragsPosDatei(aJahr: Integer; aBelegArt: char; aKopfNummer: Integer): TFileStream;
var
  mFilename : string;
begin
  result := nil;
  mFilename := NormDirVz + 'LAFAKTU\R' + Noblank(Stri(aJahr))+ '\' + aBelegArt + Noblank(Stri(abs(aKopfNummer)))+'.DES';
  if FileExists(mFilename)
  then begin
    try
      result := TFileStream.Create(mFilename,fmOpenReadWrite or fmShareDenyNone)
    except
      on E:Exception
      do begin
        if(StrFind('Der Prozess kann nicht auf die Datei zugreifen, da sie von einem anderen Prozess verwendet wird', E.Message) > 0)
        then raise EFakturRecordisLocked.Create(E.Message)
        else raise ELadisException.Create(E.Message);
      end;
    end;
  end
  else raise EFakturFileNotExists.CreateFmt('TLafaktu.GetAuftragsPosDatei'+#13#10+'Datei "%s" nicht gefunden!',[mFilename]);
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

class function TLafaktu.StaticGetFakturDatum(aPaNr: Integer): TDateTime;
var
  i: integer;
  mKuSatz: KundenType;
  mFaktuSatz: FaktuType;
begin
  result := 0;
  i:=FaktuVz.ReadInt(aPaNr);
  if (i>0)
  then begin
    fSeek(fFaktu,i);
    fRead(fFaktu,mFaktuSatz);
    GetKunde(mFaktuSatz.KuNr,mKuSatz);
    result := TConvertDatum.StaticIntDateToDateTime(mFaktuSatz.FaktuDat);
  end;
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



{ TDruckePA }

constructor TDruckePA.CreateDruckePA;
begin
  fLafaktu := TLafaktu.Create;
  fProbenSatzStream := TMemoryStream.Create;
  fPI_Liste:= TStringlist.Create;
end;

destructor TDruckePA.destroy;
begin
  fPI_Liste.Free;
  fLafaktu.Free;
  fProbenSatzStream.Free;
  inherited;
end;

end.
