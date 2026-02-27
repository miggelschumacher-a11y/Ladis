unit uStruktur;

interface

uses Typen, dStruktur, Data.DB;

type
  TStruktur = class(TInterfacedObject)
  private
    fLadisStruktur: StrukturType;
    fStrukturData: TStrukturData;
  public
    constructor Create(aStrukturData: TStrukturData);
    function SpeicherStrukturInDB(aDataset: TDataset): Integer; overload;
    function SpeicherStrukturInDB(aDataset: TDataset; aLadisStruktur: StrukturType): Integer; overload;
    {{
    Erzeugt für jeden Ladis-Struktur-Datensatz einen Eintrag in der StrukturEx-Tabelle
    }
    procedure InitStrukturEx;
    property LadisStruktur: StrukturType read fLadisStruktur write fLadisStruktur;
  end;

implementation

uses Sonstig, Calls, SysUtils;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TStruktur ***************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TStruktur.Create(aStrukturData: TStrukturData);
begin
  inherited Create;
  fStrukturData := aStrukturData;
end;

{{
Erzeugt für jeden Ladis-Struktur-Datensatz einen Eintrag in der StrukturEx-Tabelle
}
procedure TStruktur.InitStrukturEx;
var
  mSatzNr : integer;
  mFound : boolean;
  s : astring;
  mLadisStruktur: StrukturType;
  mAnlageZeitpunkt: TDateTime;
begin
  mAnlageZeitpunkt := now;
  StrukturVz.FirstStr(s,mSatzNr,mFound);
  while mfound
  do begin
    LoadStruktur(mSatzNr,mLadisStruktur);
    if(mLadisStruktur.Nummer > 0)
    then begin
      fStrukturData.LadeStrukturNr(mLadisStruktur.Nummer);
      fStrukturData.SpeicherStrukturEx( mLadisStruktur.Nummer
                                       ,0 // aKontoInland,
                                       ,0 // aKontoEgAusland,
                                       ,0 // aKontoSoAusland
                                       ,mAnlageZeitpunkt
                                       ,fStrukturData.qrStrukturEx.FieldByName('IncoID').AsInteger
                                       );
    end;//if
    StrukturVz.NextStr(s,mSatzNr,mFound);
  end;//while
end;

function TStruktur.SpeicherStrukturInDB(aDataset: TDataset): Integer;
begin
  result := SpeicherStrukturInDB(aDataset,fLadisStruktur);
end;

function TStruktur.SpeicherStrukturInDB(aDataset: TDataset; aLadisStruktur: StrukturType): Integer;
begin
  result := fStrukturData.SpeicherStruktur(aLadisStruktur.Nummer,
                                           aLadisStruktur.Stufe,
                                           Strip(aLadisStruktur.Kuerzel),
                                           aLadisStruktur.KontoInland,
                                           aDataset.FieldByName('IncoKontoInland').AsInteger,
                                           aLadisStruktur.KontoEgAusland,
                                           aDataset.FieldByName('IncoKontoEgAusland').AsInteger,
                                           aLadisStruktur.KontoSoAusland,
                                           aDataset.FieldByName('IncoKontoSoAusland').AsInteger,
                                           aDataset.FieldByName('IncoAngelegtam').AsDatetime,
                                           aLadisStruktur.IP[1],
                                           aLadisStruktur.IP[2],
                                           aLadisStruktur.IP[3],
                                           aLadisStruktur.IP[4],
                                           aLadisStruktur.IP[5],
                                           aLadisStruktur.Punkt,
                                           aLadisStruktur.AutoAuswert,
                                           aDataset.FieldByName('IncoID').AsInteger,
                                           aDataset.FieldByName('REC_ID').AsInteger
                                           );
end;


end.
