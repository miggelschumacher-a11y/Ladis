{i.i.}
unit Nachdruck;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, ComCtrls, StdCtrls, ExtCtrls, Buttons, Grids, DirOutln, Calls,
  Sonstig, Netzio, Typen, DruFrage, Druck1;

type
  TBelegNachdruck = class(TForm)
    LblVonBelgNr: TLabel;
    lblBisBelegNr: TLabel;
    txtVonBelegNr: TEdit;
    txtBisBelegNr: TEdit;
    btnNachdrucken: TButton;
    btnAbbrechen: TButton;
    Belegart: TRadioGroup;
    procedure Init;
    procedure btnAbbrechenClick(Sender: TObject);
    procedure btnNachdruckenClick(Sender: TObject);
  private
    { Private-Deklarationen }
    function GetPIPA_Bemerkung(const aPI: string; aPA: integer):string;
  public
    { Public-Deklarationen }
  end;

var
  BelegNachdruck: TBelegNachdruck;

implementation

uses
  uProbe, Mvz, Funktion, uProbeManager;

{$R *.dfm}
procedure TBelegNachdruck.Init;
begin
  //
  show;
end;

procedure TBelegNachdruck.btnAbbrechenClick(Sender: TObject);
begin
  close();
end;

function TBelegNachdruck.GetPIPA_Bemerkung(const aPI: string; aPA: integer):string;
begin
  result := TProbeManager.StaticGetPIPA_Bemerkung(aPI,aPA);
end;


procedure TBelegNachdruck.btnNachdruckenClick(Sender: TObject);
var i, sn, mj, lfd:Integer;
    Dat: TTag;
    Drucker: TDru;
    FaSatz: FaktuType;
    PiSatz: ProbenType;
    Found,Weiter: Boolean;
    mProbe : TProbe;
    mPruefArr :  PPruefArrayType;
begin
  if Length(txtVonBelegNr.Text) < 2  then exit;
  if Length(txtBisBelegNr.Text) < 2  then exit;
  case Belegart.ItemIndex of
   0: begin {Probenbegleitschein}
        if (Length(txtVonBelegNr.Text) = 10) and (Length(txtBisBelegNr.Text) = 10)
          then
            begin
               lfd := Vali(copy(txtVonBelegNr.Text,7,4));
               Dat := DatumVali(copy(txtVonBelegNr.Text,5,2) + '.' + Copy(txtVonBelegNr.Text,3,2) + '.20' + lefts(txtVonBelegNr.Text,2));
               mj:=0;
               sn:=ProbPiVz.ReadStr(txtVonBelegNr.Text);
               if sn = 0 then
                           begin
                             mj:= GetMJausDat(Dat);
                             OpenArchiv(mj);
                             sn:=ArProbPiVz.ReadStr(txtVonBelegNr.Text);
                             if sn = 0 then ZurInfo('Probe ' + cxPI + txtVonbelegNr.Text +' existiert nicht!')
                           end;

               if mj = 0 then LoadProbe(sn,PiSatz)
                         else LoadARprobe(sn,PiSatz);

               if sn > 0 then Found:= true
                         else Found:= false;
               while Found do
                begin
                  Drucker:=TDru.Create();
                  Drucker.Reset(3); // nur der Archivdrucker
                  { DONE: DruckeProbenBegleitscheine }
                 // MS 28.08.2020
                 // Drucken der Probenbegleitscheine sortiert nach Termin aufsteigend.
                  mProbe := TProbe.Create;
                  New(mPruefArr);
                  try
                    FillChar(mPruefArr^,SizeOf(mPruefArr^),0);
                    Calls.LoadPruefArr(PiSatz,mPruefArr);
                    mProbe.LadisProbe := PiSatz;
                    mProbe.FuellePruefauftragsListe(mPruefArr);
                    // Nach Termin Sortieren
                    mProbe.SortTermin;
                    // Sortierte Daten an Druck-Routine uebergeben
                    DruckeProbenBegleitscheine(PiSatz,Drucker, True, 0, mProbe);  // alle Scheine drucken
                  finally
                    Dispose(mPruefArr);
                    FreeAndNil(mProbe);
                  end;
                  Drucker.Print;
                  Drucker.Free;
                  //Nächste Probe suchen
                  Weiter:=True;
                  while weiter do
                    Begin
                      if lfd <= 1000
                        then lfd:= lfd + 1
                        else
                          Begin
                            lfd := 1;
                            repeat dat:= dat +1; until DatumTest(DatumStri(Dat)) in [1, 2, 3, 4, 5];
                          End;
                      if (Copy(GetPiKey(Dat,lfd),1,6) = Copy(txtBisBelegNr.Text,1,6)) and (lfd > Vali(Copy(txtBisBelegNr.Text,7,4)))
                       then
                        begin
                          Weiter := false;
                          found := false;
                        end
                       else
                         begin
                           sn:=ProbPiVz.ReadStr(GetPiKey(Dat,Lfd));
                           mj:= 0;
                           if sn = 0 then
                                       begin
                                         mj:= GetMJausDat(Dat);
                                         OpenArchiv(mj);
                                         sn:=ArProbPiVz.ReadStr(GetPikey(Dat,lfd));
                                       end;

                           if sn > 0 then
                                       begin
                                         Found:=   true;
                                         Weiter:= False;
                                         if mj = 0 then LoadProbe(sn,PiSatz)
                                                   else LoadARprobe(sn,PiSatz);
                                       end
                                     else
                                       begin
                                         Found:= false;
                                         Weiter:= True;
                                       end;
                        end;
                    End;
                end;
            end
          else
            begin
              ZurInfo('Belegnuummern haben falsches Format!');
            end;
      end;
   1: begin {Prüfauftrag}
        for i:=Vali(txtVonBelegNr.Text) to Vali(txtBisBelegNr.Text) do
          begin
            Drucker:=TDru.Create();
            Drucker.Reset(3); // nur der Archivdrucker
            sn:=FaktuVz.ReadInt(i);
            if sn>0
             then
              begin
               fSeek(fFaktu,sn);
               fRead(fFaktu,FaSatz);
               if FaSatz.FaktuDat>0
                then DruckeProbenPruefauftrag(FaSatz.
                                              PaNr,
                                              FaSatz.KuNr,
                                              2,
                                              FaSatz.
                                              PADat,
                                              Drucker,
                                              nil, // TDoPA_BemerkungPrc
                                              GetPIPA_Bemerkung,
                                              nil, // TSaveProbenAnalysenListe
                                              nil, // TProbenAnalysenListe
                                              nil, // THoleProbenAnalysePA_BemerkungDB
                                              nil, // TDoPruefauftragGedrucktAm
                                              TPruefauftragModus.pamDruck
                                              )   // nur alte
                else DruckeProbenPruefauftrag(FaSatz.PaNr,
                                              FaSatz.KuNr,3,
                                              FaSatz.PADat,
                                              Drucker,
                                              nil, // TDoPA_BemerkungPrc
                                              GetPIPA_Bemerkung,
                                              nil, // TSaveProbenAnalysenListe
                                              nil, // TProbenAnalysenListe
                                              nil, // THoleProbenAnalysePA_BemerkungDB
                                              nil, // TDoPruefauftragGedrucktAm
                                              TPruefauftragModus.pamDruck
                                              );  // auch neue hinzufügen
               Drucker.Print;
              end;
            Drucker.Free;
          end;
      end;
   end;{case}
end;


{s.d.g.}

end.
