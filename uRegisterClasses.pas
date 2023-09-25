unit uRegisterClasses;

interface

uses
  Classes,
//  Data.DB,
  Data.Win.ADODB,
  dAnalyse;


type
  TInstanceMaker = class(TObject)
  public
    class function StaticCreateAnalyseDaten(aOwner: TComponent; const aConnection: TAdoConnection): TAnalyseDaten; static;
  end;

implementation

uses
  System.IOUtils,
  Sonstig,
  SysUtils;

{
************************************************************************************************************************************************************************************************************************************************** TInstanceMaker **************************************************************************************************************************************************************************************************************************************************
}
class function TInstanceMaker.StaticCreateAnalyseDaten(aOwner: TComponent; const aConnection: TAdoConnection): TAnalyseDaten;
var
  mClass: TPersistentClass;
begin
  mClass := GetClass('TAnalyseDaten');
  result := TComponentClass(mClass).Create(aOwner) as TAnalyseDaten;
  result.Init(aConnection);
end;



var
  gAnalysePackage      : HModule;
  gAppDir: string;
initialization
  RegisterClass(TAnalyseDaten);
  gAppDir := IncludeTrailingBackslash(TPath.GetDirectoryName(ParamStr(0)));
  gAnalysePackage := LoadPackage(gAppDir + 'AnalysePackage.bpl');

finalization
  UnregisterClass(TAnalyseDaten);
  UnloadPackage(gAnalysePackage);

end.
