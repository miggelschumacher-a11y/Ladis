unit uProbeManager;

interface

uses uLadisDB, uProbe, JvDataSource;

type
  TProbeManager = class(TInterfacedObject)
  private
    fLadisDB: TLadisDB;
    fProbenListe: TProbenListe;
  public
    constructor Create;
    destructor Destroy; override;
    procedure LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
    property LadisDB: TLadisDB read fLadisDB;
    property ProbenListe: TProbenListe read fProbenListe;
  end;

implementation

uses SysUtils, JclStrings, Typen, uNummernliste, Sonstig;

{
************************************************************************************************************************************************************************************************************************************************** TProbeManager ***************************************************************************************************************************************************************************************************************************************************
}
constructor TProbeManager.Create;
begin
  inherited Create;
  fLadisDB := TLadisDB.Create(nil);
  fProbenListe := TProbenListe.Create();
end;

destructor TProbeManager.Destroy;
begin
  FreeAndNil(fProbenListe);
  FreeAndNil(fLadisDB);
  inherited Destroy;
end;

procedure TProbeManager.LadeProben(aJahr: Integer; aDatasource: TJvDataSource);
var
  mPIStr : string;
  I: Integer;
  mLadisProbe: ProbenType;
  mMonatJahrListe: TNummernListe;
begin
  ProbenListe.Clear;
  mMonatJahrListe:= TNummernListe.Create;
  try
    for I := 1 to 12
    do begin
      mPIStr := Copy(IntToStr(aJahr),3,2);
      mPIStr := mPIStr + JclStrings.StrPadLeft(IntToStr(i), 2, '0');
      mPIStr := mPIStr + '010001';
      FillChar(mLadisProbe,SizeOf(mLadisProbe),0);
      mLadisProbe.PIDat := TProbe.StaticExtractPiDat(mPIStr);
      mMonatJahrListe.Add(GetMJausDat(mLadisProbe.PIDat));
    end; //for

    if(mMonatJahrListe.Count > 0)
    then begin
      ProbenListe.FuelleAusArchiv(mMonatJahrListe);

      for I := 0 to ProbenListe.Count-1
      do LadisDB.IU_Probe(ProbenListe[i]);
    end;
    aDatasource.Dataset := LadisDB.mtProbe;
  finally
    mMonatJahrListe.Free;
  end;

//    class function StaticExtractPiJahr(const aPI: string): Integer; static;
//    class function StaticExtractPiLfd(const aPI: string): Integer; static;
//    class function StaticExtractPiMonat(const aPI: string): Integer; static;

end;


end.


