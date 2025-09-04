unit uProbenAnalysePDF;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uProbenAnalyse, Typen;

type
  TGetPrinterTitelFn = function (aSprache:TSprache): string of object;
  IProbenAnalysePDF = interface(IProbenAnalyse)
    function CopyAnalysePDF: IProbenAnalysePDF;
    function GetInPBeinbinden: Boolean; stdcall;
    function GetName: string; stdcall;
    procedure SetInPBeinbinden(Value: Boolean); stdcall;
    procedure SetName(Value: string); stdcall;
    function GetonPrinterTitelFn: TGetPrinterTitelFn; stdcall;
    procedure SetonPrinterTitelFn(Value: TGetPrinterTitelFn); stdcall;
    {{
    True -> Das PDF soll in das PB-PDF eingebunden werden.
    False -> Fuer das PDF wird eine eigene Datei erzeugt.
    }
    property InPBeinbinden: Boolean read GetInPBeinbinden write SetInPBeinbinden;
    property Name: string read GetName write SetName;
    property onPrinterTitelFn: TGetPrinterTitelFn read GetonPrinterTitelFn write SetonPrinterTitelFn;
  end;

  //1 Enthält Informationen, ob das PDF Im Prüfbericht eingebunden werden soll oder nicht.
  TProbenAnalysePDF = class(TProbenAnalyse, IProbenAnalysePDF)
  private
    fInPBeinbinden: Boolean;
    fName: string;
  protected
    fonPrinterTitelFn: TGetPrinterTitelFn;
  public
    constructor Create(aID: Integer; aInPBeinbinden: Boolean; const aName: string; aAnalyseNr: Integer; aPB: LongWord; aPI: int64; aPbVersion: string; aUlfd, aKundeNr, aPA: Integer);
    function CopyAnalysePDF: IProbenAnalysePDF; virtual; abstract;
    function GetInPBeinbinden: Boolean; stdcall;
    function GetName: string; stdcall;
    procedure SetInPBeinbinden(Value: Boolean); stdcall;
    procedure SetName(Value: string); stdcall;
    function GetonPrinterTitelFn: TGetPrinterTitelFn; stdcall;
    function QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
    procedure SetonPrinterTitelFn(Value: TGetPrinterTitelFn); stdcall;
    function _AddRef: Integer; stdcall;
    function _Release: Integer; stdcall;
    {{
    True -> Das PDF soll in das PB-PDF eingebunden werden.
    False -> Fuer das PDF wird eine eigene Datei erzeugt.
    }
    property InPBeinbinden: Boolean read GetInPBeinbinden write SetInPBeinbinden;
    property Name: string read GetName write SetName;
    property onPrinterTitelFn: TGetPrinterTitelFn read GetonPrinterTitelFn write SetonPrinterTitelFn;
  end;

  TCopyModeProbenAnalysePDF  = (cmpapAlle, cmpapInPbEingebundene, cmpapSeparatePDF);



  TDatenProbenAnalysePDF_List = class(TList<IProbenAnalysePDF>)
  public
    procedure Copy(aDest: TDatenProbenAnalysePDF_List; aCopyMode: TCopyModeProbenAnalysePDF = TCopyModeProbenAnalysePDF.cmpapAlle);
  end;

implementation

{
************************************************************************************************************************************************************************************************************************************************ TProbenAnalysePDF *************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalysePDF.Create(aID: Integer; aInPBeinbinden: Boolean; const aName: string; aAnalyseNr: Integer; aPB: LongWord; aPI: int64; aPbVersion: string; aUlfd, aKundeNr, aPA: Integer);
begin
  inherited Create(aPB,
                   aPbVersion,aPI,IntToStr(aAnalyseNr),
                   '',
                   aKundenr,
                   '',
                   0,
                   aUlfd,
                   aPA,
                   false,
                   '',
                   0 // Termindatum
                  );
  fInPBeinbinden := aInPBeinbinden;
  fName := aName;
  ID := aID;
end;

function TProbenAnalysePDF.GetInPBeinbinden: Boolean;
begin
  result := fInPBEinbinden;
end;

function TProbenAnalysePDF.GetName: string;
begin
  result := fName;
end;

function TProbenAnalysePDF.GetonPrinterTitelFn: TGetPrinterTitelFn;
begin
  result := fonPrinterTitelFn;
end;

function TProbenAnalysePDF.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;

procedure TProbenAnalysePDF.SetInPBeinbinden(Value: Boolean);
begin
  fInPBEinbinden := value;
end;

procedure TProbenAnalysePDF.SetName(Value: string);
begin
  fName := value;
end;

procedure TProbenAnalysePDF.SetonPrinterTitelFn(Value: TGetPrinterTitelFn);
begin
  fonPrinterTitelFn := Value;
end;

function TProbenAnalysePDF._AddRef: Integer;
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;

function TProbenAnalysePDF._Release: Integer;
begin
  // TODO -cMM : Interface wizard: Implement interface method
end;

{
******************************************************************************************************************************************************************************************************************************************* TDatenProbenAnalysePDF_List ********************************************************************************************************************************************************************************************************************************************
}
procedure TDatenProbenAnalysePDF_List.Copy(aDest: TDatenProbenAnalysePDF_List; aCopyMode: TCopyModeProbenAnalysePDF = TCopyModeProbenAnalysePDF.cmpapAlle);
var
  I: Integer;
begin
  aDest.Clear;
  for I := 0 to Count - 1
  do begin
    case aCopyMode of
      cmpapInPbEingebundene:
        begin
          if Items[I].InPBeinbinden
          then aDest.Add(Items[I].CopyAnalysePDF);
        end; // cmwsInPbEingebundene

      cmpapSeparatePDF:
        begin
          if not Items[I].InPBeinbinden
          then aDest.Add(Items[I].CopyAnalysePDF);
        end; // cmpapSeparatePDF

    else
      aDest.Add(Items[I].CopyAnalysePDF);
    end; // case
  end;
end;




end.
