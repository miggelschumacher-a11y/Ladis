unit uLafaktuFixDaten;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,Typen, Sonstig;

type
  TLafaktuFixDaten = class(TInterfacedObject)
  private
    fFixData: LafaktuFixType;
  public
    procedure LoadFixDaten;
    property FixData: LafaktuFixType read fFixData write fFixData;
  end;


implementation

uses
  Calls;

{
************************************************************************************************************************************************************************************************************************************************* TLafaktuFixDaten *************************************************************************************************************************************************************************************************************************************************
}
procedure TLafaktuFixDaten.LoadFixDaten;
var
  Len : integer;
  fs : TFilestream;
begin

  if FileExists(IncludeTrailingPathDelimiter(NormDirVz)+'Lafaktu\'+'FIXDATEN.DES')=false
  then begin
    LadisMessage(gx('3241:Kein Zugriff auf das Datenverzeichnis ')+NormDirVz);
    Application.Terminate;
    Halt(1);
    exit;
  end;

  repeat
    fs:=TFileStream.Create(IncludeTrailingPathDelimiter(NormDirVz)+'Lafaktu\'+'FIXDATEN.DES',fmOpenRead or fmShareDenyNone);   //##
    try
      Len:=fs.Size;

      if Len=0
      then LadisMessage(gx('3242:Keine Zugriffsberechtigung auf Datei FIXDATEN.DES')+#13+
                        gx('3243:oder die Datei ist defekt.'));

      if Len<SizeOf(fFixData)
      then begin
        Clear(fFixData,Sizeof(fFixData));
        if Len>0
        then fs.Read(fFixData,Len);
      end
      else fs.Read(fFixData,Sizeof(fFixData));
    finally
      fs.Free;
    end;
    Delay(0);  // alles andere muss erledigt sein.
  until (Len>0);

  Clear(Fix.Fixdata.Reserve,Sizeof(Fix.FixData.Reserve));
  Clear(Fix.Fixdata.Reserve2,Sizeof(Fix.FixData.Reserve2));
  Clear(Fix.Fixdata.Reserve3,Sizeof(Fix.FixData.Reserve3));
  Clear(Fix.Fixdata.Reserve4,Sizeof(Fix.FixData.Reserve4));
  Clear(Fix.Fixdata.Reserve5,Sizeof(Fix.FixData.Reserve5));
  Clear(Fix.Fixdata.Reserve6,Sizeof(Fix.FixData.Reserve6));

  Fix.Fixdata.MwstSatz[1] := 19;
  Fix.Fixdata.MwstSatz[3] := 16;


//  if aLetztenProgStartPruefen
//  and (FixData.LetztesPrgDat <= DatumVali('01.01.2011'))//  DatumVali(ErstellDatum)
//  then begin
//    ZurInfo(gx('5721:Das letzte Programmstartdatum liegt zu weit zurück')+#13+
//            gx('3243:oder die Datei ist defekt.'));
//    Application.Terminate;
//    Halt(1);
//    exit;
//  end;
end;



end.
