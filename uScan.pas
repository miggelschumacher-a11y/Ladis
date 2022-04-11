unit uScan;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TScanType = ( sctUnbekannt,
                sctEtikett,
                sctPB,
                sctPV_Etikettendrucker,
                sctPI,
                sctPV_Aufruf,
                sctAV_Etikettendrucker,
                sctAV_Aufruf,
                sctDoppelteBarcodeInfo,
                sctPBG
              );

  TScan = class(TInterfacedObject)
  public
    class function StaticEvalScan(const aScanText: string; out aResultText: string; out aUlfd: Integer): Boolean; overload; static;
    class procedure StaticEvalScan(const aScanText: string; out aScanType: TScanType; out aResultText: string; out aUlfd: Integer); overload; static;
    class procedure StaticAV_Etikettendrucker(const aScanText: string; out aPI: string; out aUlfd: Integer); static;
  end;


implementation


uses Sonstig, Calls;

{
****************************************************************************************************************************************************************************************************************************************************** TScan *******************************************************************************************************************************************************************************************************************************************************
}
class procedure TScan.StaticAV_Etikettendrucker(const aScanText: string; out aPI: string; out aUlfd: Integer);
var
  mNr: Integer;
  mLfd: Integer;
  s: string;
begin
  s := aScanText;
  mNr :=Vali(Copy(s,2,4));
  mLfd :=Vali(Copy(s,6,4));
  aUlfd :=Vali(Copy(s,10,2));  // lfd. Nummer im PI-Datensatz
  aPI := GetPiKey(ScanDatumtoDatum(mNr),mLfd);
end;

class function TScan.StaticEvalScan(const aScanText: string; out aResultText: string; out aUlfd: Integer): Boolean;
var
  mScanType : TScanType;
begin
  TScan.StaticEvalScan(aScanText,mScanType,aResultText, aUlfd);
  result := (mScanType <> sctUnbekannt);
end;

class procedure TScan.StaticEvalScan(const aScanText: string; out aScanType: TScanType; out aResultText: string; out aUlfd: Integer);
var
  s: string;
begin
  aScanType := sctUnbekannt;
  aResultText := '';
  if (Length(aScanText) = 0) then
    exit;

  s := aScanText;
  if (Length(s)=13) then
    Delete(s,1,1);

  if (Length(s)=11) then
    // manuelle Eingabe (11 Zeichen, ohne Prüfziffer)
    s := s + '0';

  if (Length(s) <> 12) then
    raise Exception.CreateFmt('TScan.StaticEvalScan -> Länge von Scan-Wert "%s" ist %d muss aber 12 sein!', [aScanText,Length(s)]);

  if (Lefts(s,1)='1') then
    // Etikettendrucker gescannt
    aScanType := sctEtikett
  else if Lefts(s,1)='2' then
    // Kennzeichen für PB
    aScanType := sctPB
  else if (Lefts(s,1)='3') then
    // PV-Etikettendrucker gescannt
    aScanType := sctPV_Etikettendrucker
  else if (Lefts(s,1)='9')then
    // AV-Etikettendrucker gescannt
    aScanType := sctAV_Etikettendrucker
  else if (Lefts(s,1)='7')
        or(Lefts(s,1)='8') then begin
    if (Lefts(s,1)='7') then
      // Probenbegleitschein gescannt
      aScanType := sctPBG
    else if (Lefts(s,1)='8') then
    // Doppelte Barcode-Information
      aScanType := sctDoppelteBarcodeInfo;

    TScan.StaticAV_Etikettendrucker(s,aResultText, aUlfd);
    exit;
  end;

  if (aScanType = sctUnbekannt)then
    exit;

  aResultText := Copy(s,2,10);
end;

end.
