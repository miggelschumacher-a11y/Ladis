// Erstellt am 26.03.2019 von Michael Schumacher

unit dAuftrag;

interface

uses
  System.SysUtils, System.Classes, Typen, Data.DB, Datasnap.DBClient;

type
  TAuftragData = class(TDataModule)
    cdsPos: TClientDataSet;
    cdsPosEx: TClientDataSet;
    procedure DataModuleCreate(Sender: TObject);
  private
    { Private-Deklarationen }
    fVon,
    fBis : TDateTime;
    procedure ExecuteRecPos(aAufKopfSatz : AuftragType; aJahr : Integer);
    procedure ExecuteRecPosEx(aAufKopfSatz : AuftragType; aJahr : Integer);
    procedure ExecuteGutPos(aAufKopfSatz : AuftragType; aJahr : Integer);
  public
    { Public-Deklarationen }
    procedure Execute;
    property Von : TDateTime read fVon write fVon;
    property Bis : TDateTime read fBis write fBis;
  end;


implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

uses DateUtils, Sonstig, NetzIO, Forms, InfoText;

{ TAuftragData }

procedure TAuftragData.DataModuleCreate(Sender: TObject);
begin
  cdsPos.Close;
  cdsPos.FieldDefs.Clear;
  cdsPos.IndexDefs.Clear;
  cdsPos.FieldDefs.Add('KuNummer',ftInteger);
  cdsPos.FieldDefs.Add('RechnungNummer',ftString,30);
  cdsPos.FieldDefs.Add('LaNummer',ftInteger);
  cdsPos.FieldDefs.Add('RechDatum',ftString,15);
  cdsPos.FieldDefs.Add('Bezeichnung',ftString,80);
  cdsPos.FieldDefs.Add('Menge',ftFloat);
  cdsPos.FieldDefs.Add('Einzelpreis',ftFloat);
  cdsPos.FieldDefs.Add('RabattPreis',ftFloat);
  cdsPos.FieldDefs.Add('GesamtNetto',ftFloat);
  cdsPos.FieldDefs.Add('MwstKz',ftInteger);
  cdsPos.FieldDefs.Add('GesamtBrutto',ftFloat);
  cdsPos.FieldDefs.Add('Einheit',ftString,10);
  cdsPos.FieldDefs.Add('BemerkungKennz',ftInteger);
  cdsPos.FieldDefs.Add('RabattProzentAlt',ftInteger);
  cdsPos.FieldDefs.Add('BiodataArbeit_',ftInteger);
  cdsPos.FieldDefs.Add('PaketFlag',ftInteger);
  cdsPos.FieldDefs.Add('StrukturKey',ftString,11);
  cdsPos.FieldDefs.Add('EinzelUsd',ftFloat);
  cdsPos.FieldDefs.Add('GesamtUsd',ftFloat);
  cdsPos.FieldDefs.Add('LOQ_Unit',ftString,20);
  cdsPos.FieldDefs.Add('RabattProzentNeu',ftFloat);
  cdsPos.FieldDefs.Add('Bold',ftInteger);
  cdsPos.FieldDefs.Add('StatusTest',ftInteger);
  cdsPos.IndexDefs.Add('IDX','RechDatum', []);
  cdsPos.CreateDataSet;
  cdsPos.Open;
  cdsPos.IndexFieldNames := 'RechDatum';
  TFloatField(cdsPos.FieldByName('Menge')).DisplayFormat := '0.0';
  TFloatField(cdsPos.FieldByName('Einzelpreis')).DisplayFormat := '0.0';
  TFloatField(cdsPos.FieldByName('RabattPreis')).DisplayFormat := '0.0';
  TFloatField(cdsPos.FieldByName('GesamtNetto')).DisplayFormat := '0.0';
  TFloatField(cdsPos.FieldByName('GesamtBrutto')).DisplayFormat := '0.0';
  TFloatField(cdsPos.FieldByName('EinzelUsd')).DisplayFormat := '0.0';
  TFloatField(cdsPos.FieldByName('GesamtUsd')).DisplayFormat := '0.0';

  cdsPosEx.Close;
  cdsPosEx.FieldDefs.Assign(cdsPos.FieldDefs);
  cdsPosEx.IndexDefs.Assign(cdsPos.IndexDefs);
  cdsPosEx.CreateDataSet;
  cdsPosEx.Open;
  cdsPosEx.IndexFieldNames := 'RechDatum';
  TFloatField(cdsPosEx.FieldByName('Menge')).DisplayFormat := '0.0';
  TFloatField(cdsPosEx.FieldByName('Einzelpreis')).DisplayFormat := '0.0';
  TFloatField(cdsPosEx.FieldByName('RabattPreis')).DisplayFormat := '0.0';
  TFloatField(cdsPosEx.FieldByName('GesamtNetto')).DisplayFormat := '0.0';
  TFloatField(cdsPosEx.FieldByName('GesamtBrutto')).DisplayFormat := '0.0';
  TFloatField(cdsPosEx.FieldByName('EinzelUsd')).DisplayFormat := '0.0';
  TFloatField(cdsPosEx.FieldByName('GesamtUsd')).DisplayFormat := '0.0';
end;

procedure TAuftragData.Execute;
var
  mAufKopfSatz : AuftragType;
  fh : TFileStream;
  i : integer;
  fn : string;
  snr, mx, aVonJahr, aBisJahr : integer;
  mAuftragDatum : TDateTime;
  mInfo : TInfoTextanzeige;
begin
  cdsPos.EmptyDataSet;
  cdsPos.DisableControls;
  cdsPosEx.EmptyDataSet;
  cdsPosEx.DisableControls;
  aVonJahr := YearOf(Von);
  aBisJahr := YearOf(Bis);
  for I := aVonJahr to aBisJahr do
  begin
    fh:=nil;
    fn:= NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\AUFTRAG'+'.DES'; //##
    if FileExists(fn)=true then
      fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);

    if fh <> nil then
    begin
      try
        mx:=fh.Size div Sizeof(mAufKopfSatz);
        mInfo := TInfoTextanzeige.Create(self);
        mInfo.ProgressBar.Max := mx;
        mInfo.SetText('Daten werden geladen...');
        snr:= 0;
        while (mx > 0) and (SNr < MX)  do
        begin
          Clear(mAufKopfSatz,Sizeof(mAufKopfSatz));
          fh.Position:=SNr*Sizeof(mAufKopfSatz);
          fh.Read(mAufKopfSatz,Sizeof(mAufKopfSatz));
          EntschluesselnBuf(mAufKopfSatz,sizeOf(mAufKopfSatz));
          if(TryStrToDate(DatumStri(mAufKopfSatz.RechDat), mAuftragDatum))
          and (mAuftragDatum >= Von)and (mAuftragDatum <= Bis) then
          begin
            if mAufKopfSatz.RechGut = 'R' then
            begin
              ExecuteRecPos(mAufKopfSatz,i);
              self.ExecuteRecPosEx(mAufKopfSatz,i);
            end
            else if mAufKopfSatz.RechGut = 'G' then
              ExecuteGutPos(mAufKopfSatz,i);
          end;
          mInfo.Up;
          snr:= snr + 1;
        end;
      finally
        fh.Free;
        mInfo.Close;
      end;
    end;
  end;
  cdsPos.EnableControls;
  cdsPosEx.EnableControls;
end;

procedure TAuftragData.ExecuteRecPos(aAufKopfSatz : AuftragType; aJahr : Integer);
var
  mAufPosSatz : AuftragPostenType;
  fh : TFileStream;
  fn : string;
  snr, mx : integer;
begin
  fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(aJahr))+ '\R' + Noblank(Stri(abs(aAufKopfSatz.Nummer)))+'.DES'; //##
  if FileExists(fn)=true then
    fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
  if fh = nil then
    exit;

  try
    mx:=fh.Size div Sizeof(mAufPosSatz);
    snr:= 0;
    while (mx > 0) and (SNr < MX)  do
    begin
      try
        Clear(mAufPosSatz,Sizeof(mAufPosSatz));
        fh.Position:= SNr * Sizeof(mAufPosSatz);
        fh.Read(mAufPosSatz,Sizeof(mAufPosSatz));
        EntschluesselnBuf(mAufPosSatz,sizeOf(mAufPosSatz));
        if mAufPosSatz.LaNummer > 0 then
        begin
          cdsPos.Insert;
          cdsPos['RechDatum'] := DatumStri(aAufKopfSatz.RechDat);
          cdsPos['KuNummer'] := aAufKopfSatz.KuNummer;
          cdsPos['RechnungNummer'] := Trim(Strip(aAufKopfSatz.RechnungNummer));
          cdsPos['LaNummer'] := mAufPosSatz.LaNummer;
          cdsPos['Bezeichnung'] := Strip(mAufPosSatz.Bezeichnung);
          cdsPos['Menge'] := mAufPosSatz.Menge;
          cdsPos['Einzelpreis'] := mAufPosSatz.Einzelpreis;
          cdsPos['RabattPreis'] := mAufPosSatz.RabattPreis / 100;
          cdsPos['GesamtNetto'] := mAufPosSatz.GesamtNetto / 100;
          cdsPos['MwstKz'] := mAufPosSatz.MwstKz;
          cdsPos['GesamtBrutto'] := mAufPosSatz.GesamtBrutto / 100;
          cdsPos['Einheit'] := Strip(mAufPosSatz.Einheit);
          cdsPos['BemerkungKennz'] := mAufPosSatz.BemerkungKennz;
          cdsPos['RabattProzentAlt'] := mAufPosSatz.RabattProzentAlt;
          cdsPos['BiodataArbeit_'] := mAufPosSatz.RabattProzentNeu;
          cdsPos['PaketFlag'] := mAufPosSatz.PaketFlag;
          cdsPos['StrukturKey'] := Strip(mAufPosSatz.StrukturKey);
          cdsPos['EinzelUsd'] := mAufPosSatz.Einzelpreis;
          cdsPos['GesamtUsd'] := mAufPosSatz.GesamtUsd / 100;
//          cdsPos['LOQ_Unit'] := Strip(mAufPosSatz.LOQ_Unit);
          cdsPos['RabattProzentNeu'] := mAufPosSatz.RabattProzentNeu;
//          cdsPos['Bold'] := mAufPosSatz.Bold;
  //        cdsPos['StatusTest'] := mAufPosSatz.StatusTest;
          cdsPos.Post;


  //                  CL(true,Stri(abs(Nummer)),fs2);
  //                  CL(true,Stri(P {SNr1+1}),fs2);
  //                  CL(true,RechGut,fs2);
  //                  CL(true,Stri(LaNummer),fs2);
  //                  //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
  //                  CL(true,#0 + st,fs2);
  //                  CL(true,Rdm(Menge),fs2);
  //                  //CL(true,Rdm(Einzelpreis/100),fs2);
  //                  CL(true,Rdm(Einzelpreis),fs2);
  //                  CL(true,Rdm(RabattPreis/100),fs2);
  //                  CL(true,Rdm(GesamtNetto/100),fs2);
  //                  CL(true,Stri(MwstKz),fs2);
  //                  CL(true,Rdm(GesamtBrutto/100),fs2);
  //                  CL(true,Einheit,fs2);
  //                  CL(true,Stri(BemerkungKennz),fs2);
  //                  CL(true,RDM(RabattProzentNeu),fs2);                       //MD 22.08.2012
  //                  CL(true,Stri(BiodataArbeit_),fs2);
  //                  CL(true,Stri(PaketFlag),fs2);
  //                  CL(true,DecodeStruktur(StrukturKey, True),fs2);
  //                  //CL(true,Rdm(EinzelUsd/100),fs2);
  //                  CL(true,Rdm(EinzelUsd),fs2);
  //                  CL(False,Rdm(GesamtUsd/100),fs2);
        end;
      finally
        Inc(snr);
      end;
    end;
  finally
    fh.Free;
  end;
end;

procedure TAuftragData.ExecuteRecPosEx(aAufKopfSatz : AuftragType; aJahr : Integer);
var
  mAufPosSatz : AuftragPostenOrgType;
  fh : TFileStream;
  fn : string;
  snr, mx : integer;
begin
  fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(aJahr))+ '\R' + Noblank(Stri(abs(aAufKopfSatz.Nummer)))+'.DES'; //##
  if FileExists(fn)=true then
    fh:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
  if fh = nil then
    exit;

  try
    mx:=fh.Size div Sizeof(mAufPosSatz);
    snr:= 0;
    while (mx > 0) and (SNr < MX)  do
    begin
      try
        Clear(mAufPosSatz,Sizeof(mAufPosSatz));
        fh.Position:= SNr * Sizeof(mAufPosSatz);
        fh.Read(mAufPosSatz,Sizeof(mAufPosSatz));
        EntschluesselnBuf(mAufPosSatz,sizeOf(mAufPosSatz));
        if mAufPosSatz.LaNummer > 0 then
        begin
          cdsPosEx.Insert;
          cdsPosEx['RechDatum'] := DatumStri(aAufKopfSatz.RechDat);
          cdsPosEx['KuNummer'] := aAufKopfSatz.KuNummer;
          cdsPosEx['RechnungNummer'] := Trim(Strip(aAufKopfSatz.RechnungNummer));
          cdsPosEx['LaNummer'] := mAufPosSatz.LaNummer;
          cdsPosEx['Bezeichnung'] := Strip(mAufPosSatz.Bezeichnung);
          cdsPosEx['Menge'] := mAufPosSatz.Menge;
          cdsPosEx['Einzelpreis'] := mAufPosSatz.Einzelpreis;
          cdsPosEx['RabattPreis'] := mAufPosSatz.RabattPreis / 100;
          cdsPosEx['GesamtNetto'] := mAufPosSatz.GesamtNetto / 100;
          cdsPosEx['MwstKz'] := mAufPosSatz.MwstKz;
          cdsPosEx['GesamtBrutto'] := mAufPosSatz.GesamtBrutto / 100;
          cdsPosEx['Einheit'] := Strip(mAufPosSatz.Einheit);
          cdsPosEx['BemerkungKennz'] := mAufPosSatz.BemerkungKennz;
          cdsPosEx['RabattProzentAlt'] := mAufPosSatz.RabattProzentAlt;
          cdsPosEx['BiodataArbeit_'] := mAufPosSatz.RabattProzentNeu;
          cdsPosEx['PaketFlag'] := mAufPosSatz.PaketFlag;
          cdsPosEx['StrukturKey'] := Strip(mAufPosSatz.StrukturKey);
          cdsPosEx['EinzelUsd'] := mAufPosSatz.Einzelpreis;
          cdsPosEx['GesamtUsd'] := mAufPosSatz.GesamtUsd / 100;
          cdsPosEx['LOQ_Unit'] := Strip(mAufPosSatz.LOQ_Unit);
          cdsPosEx['RabattProzentNeu'] := mAufPosSatz.RabattProzentNeu;
          cdsPosEx['Bold'] := mAufPosSatz.Bold;
          cdsPosEx['StatusTest'] := mAufPosSatz.StatusTest;
          cdsPosEx.Post;


  //                  CL(true,Stri(abs(Nummer)),fs2);
  //                  CL(true,Stri(P {SNr1+1}),fs2);
  //                  CL(true,RechGut,fs2);
  //                  CL(true,Stri(LaNummer),fs2);
  //                  //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
  //                  CL(true,#0 + st,fs2);
  //                  CL(true,Rdm(Menge),fs2);
  //                  //CL(true,Rdm(Einzelpreis/100),fs2);
  //                  CL(true,Rdm(Einzelpreis),fs2);
  //                  CL(true,Rdm(RabattPreis/100),fs2);
  //                  CL(true,Rdm(GesamtNetto/100),fs2);
  //                  CL(true,Stri(MwstKz),fs2);
  //                  CL(true,Rdm(GesamtBrutto/100),fs2);
  //                  CL(true,Einheit,fs2);
  //                  CL(true,Stri(BemerkungKennz),fs2);
  //                  CL(true,RDM(RabattProzentNeu),fs2);                       //MD 22.08.2012
  //                  CL(true,Stri(BiodataArbeit_),fs2);
  //                  CL(true,Stri(PaketFlag),fs2);
  //                  CL(true,DecodeStruktur(StrukturKey, True),fs2);
  //                  //CL(true,Rdm(EinzelUsd/100),fs2);
  //                  CL(true,Rdm(EinzelUsd),fs2);
  //                  CL(False,Rdm(GesamtUsd/100),fs2);
        end;
      finally
        Inc(snr);
      end;
    end;
  finally
    fh.Free;
  end;
end;


procedure TAuftragData.ExecuteGutPos(aAufKopfSatz : AuftragType; aJahr : Integer);
var
  mAufPosSatz : AuftragPostenType;
  fh : TFileStream;
  i : integer;
  fn : string;
  snr, mx : integer;
begin
//      end;
//           'G': Begin
//                  fh2:=nil;
//                  fn:=NormDirVz+'LAFAKTU\R'+ Noblank(Stri(I))+ '\G' + Noblank(Stri(abs(Nummer)))+'.DES'; //##
//                  if FileExists(fn)=true then fh2:=TFileStream.Create(fn,fmOpenReadWrite or fmShareDenyNone);
//                  if fh2 <> nil
//                    then
//                      begin
//                        mx1:=fh2.Size div Sizeof(AufPosSatz);
//                        snr1:= 0;
//                        while (mx1 > 0) and (SNr1 < MX1)  do
//                          begin
//  //                                                    Trace('G' + Stri(abs(nummer)) + ' Pos');
//                            Clear(AufPosSatz,Sizeof(AufPosSatz));
//                            fh2.Position:=SNr1*Sizeof(AufPosSatz);
//                            fh2.Read(AufPosSatz,Sizeof(AufPosSatz));
//                            // EntschluesselnBuf(AngPosSatz,sizeOf(AngPosSatz));
//                            AuftragsPosten_Verdichten(fh2,AufPosSatz,P,SNr1,st,ArtNr, Mx1);
//                            With AufPosSatz do
//                              begin
//                                if LaNummer > 0 then
//                                  Begin
//                                      CL(true,Stri(abs(Nummer)),fs2);
//                                      CL(true,Stri(P{SNr1+1}),fs2);
//                                      CL(true,RechGut,fs2);
//                                      CL(true,Stri(LaNummer),fs2);
//                                      //GetStr(st, Bezeichnung, SizeOf(Bezeichnung));
//                                      CL(true,#0 + st,fs2);
//                                      CL(true,Rdm(Menge),fs2);
//                                      CL(true,Rdm(Einzelpreis/100),fs2);
//                                      CL(true,Rdm(RabattPreis/100),fs2);
//                                      CL(true,Rdm(GesamtNetto/100),fs2);
//                                      CL(true,Stri(MwstKz),fs2);
//                                      CL(true,Rdm(GesamtBrutto/100),fs2);
//                                      CL(true,Einheit,fs2);
//                                      CL(true,Stri(BemerkungKennz),fs2);
//                                      CL(true,Rdm(RabattProzentNeu),fs2);                       //MD 22.08.2012
//                                      CL(true,Stri(BiodataArbeit_),fs2);
//                                      CL(true,Stri(PaketFlag),fs2);
//                                      CL(true,DecodeStruktur(StrukturKey, True),fs2);
//                                      CL(true,Rdm(EinzelUsd/100),fs2);
//                                      CL(False,Rdm(GesamtUsd/100),fs2);
//                                  End;
//                              end;
//                            //snr1:=snr1 + 1;
//                          end;
//                      end;
//                  fh2.Free;
//                End;
//           else begin Trace(stri(Nummer)+' '+ rechGut + ' nicht gespeichert!'); end;
//         end;{Case}

end;

end.
