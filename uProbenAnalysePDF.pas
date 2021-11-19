unit uProbenAnalysePDF;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  System.Generics.Collections, System.Generics.Defaults, uProbenAnalyse;

type
  IProbenAnalysePDF = interface(IProbenAnalyse)
    function CopyAnalysePDF: IProbenAnalysePDF;
    function GetInPBeinbinden: Boolean; stdcall;
    function GetName: string; stdcall;
    procedure SetInPBeinbinden(Value: Boolean); stdcall;
    procedure SetName(Value: string); stdcall;
    {{
    True -> Das Wirkstoff-PDF soll in das PB-PDF eingebunden werden.
    False -> Fuer das Wirkstoff-PDF wird eine eigene Datei erzeugt.
    }
    property InPBeinbinden: Boolean read GetInPBeinbinden write SetInPBeinbinden;
    property Name: string read GetName write SetName;
  end;

  TProbenAnalysePDF = class(TProbenAnalyse, IProbenAnalysePDF)
  private
    fInPBeinbinden: Boolean;
    fName: string;
  public
    constructor Create(aID: Integer; aInPBeinbinden: Boolean; const aName: string; aAnalyseNr: Integer; aPB, aPI: LongWord; aPbVersion: string; aUlfd, aKundeNr: Integer);
    function CopyAnalysePDF: IProbenAnalysePDF; virtual; abstract;
    function GetInPBeinbinden: Boolean; stdcall;
    function GetName: string; stdcall;
    procedure SetInPBeinbinden(Value: Boolean); stdcall;
    procedure SetName(Value: string); stdcall;
    {{
    True -> Das Wirkstoff-PDF soll in das PB-PDF eingebunden werden.
    False -> Fuer das Wirkstoff-PDF wird eine eigene Datei erzeugt.
    }
    property InPBeinbinden: Boolean read GetInPBeinbinden write SetInPBeinbinden;
    property Name: string read GetName write SetName;
  end;

  TCopyModeProbenAnalysePDF  = (cmpapAlle, cmpapInPbEingebundene, cmpapSeparatePDF);


  {{
  19.11.2021
  Proben-Analyse-PDF-Daten
  Wird zur Erstellung der PDF verwendet.
  }
  TDatenProbenAnalysePDF = class(TProbenAnalysePDF, IProbenAnalysePDF)
  public
    function CopyAnalysePDF: IProbenAnalysePDF;
  end;

  TDatenProbenAnalysePDF_List = class(TList<IProbenAnalysePDF>)
  public
    procedure Copy(aDest: TDatenProbenAnalysePDF_List; aCopyMode: TCopyModeProbenAnalysePDF = TCopyModeProbenAnalysePDF.cmpapAlle);
  end;

implementation

{
************************************************************************************************************************************************************************************************************************************************ TProbenAnalysePDF *************************************************************************************************************************************************************************************************************************************************
}
constructor TProbenAnalysePDF.Create(aID: Integer; aInPBeinbinden: Boolean; const aName: string; aAnalyseNr: Integer; aPB, aPI: LongWord; aPbVersion: string; aUlfd, aKundeNr: Integer);
begin
  inherited Create(aPB,aPbVersion,aPI,IntToStr(aAnalyseNr),'',aKundenr,'',0,aUlfd);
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

procedure TProbenAnalysePDF.SetInPBeinbinden(Value: Boolean);
begin
  fInPBEinbinden := value;
end;

procedure TProbenAnalysePDF.SetName(Value: string);
begin
  fName := value;
end;

{
********************************************************************************************************************************************************************************************************************************************** TDatenProbenAnalysePDF **********************************************************************************************************************************************************************************************************************************************
}
function TDatenProbenAnalysePDF.CopyAnalysePDF: IProbenAnalysePDF;
begin
  result := TDatenProbenAnalysePDF.Create(ID, InPBeinbinden, Name, AnalyseAsInt, PB, PI, PbVersion, Ulfd, KundeNr );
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
