{i. i.}
{ ISEB E.Suhling, Birkenweg 10a, 27721 Ritterhude, Tel. 04292/819155
  Beginn : 01.07.1997
  Stand  : 26.11.2002
  Die Betriebe-Verwaltung wird als Instanz mit einem Formular durchgef�hrt.}

//Historie:
//MD 13.12.2011 pflege des VK- Preises nur mit Programmrecht 16 m�glich
//MD 04.01.2012 Flagge, ob ein Parameter auf dem PB gedruckt werden soll
//MD 06.11.2012 Alternative Methode auf Pr�fberichten

unit DefFP2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, ImgList, Grids, DirOutln,Menus,JclStrings,
  Typen, Calls,Sonstig,NetzIO, Vcl.Mask, Vcl.DBCtrls, Data.DB, JvExMask, JvToolEdit, JvMaskEdit, JvExStdCtrls, JvEdit, dParameter, JvDataSource;

type
  TParaFixEingabe = class(TForm)
    TextD: TEdit;
    TextDLabel: TLabel;
    StatusZeile: TStatusBar;
    OkButton: TButton;
    ErrButton: TButton;
    SaveButton: TButton;
    InfoLabel: TLabel;
    Label8: TLabel;
    VK1: TEdit;
    Label1: TLabel;
    TextE: TEdit;
    MinWertGruen: TEdit;
    Deaktiviert: TCheckBox;
    Fixiert: TCheckBox;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    MaxWertGruen: TEdit;
    MinWertGelb: TEdit;
    MaxWertGelb: TEdit;
    MaxWertNb: TEdit;
    MaxWertNn: TEdit;
    Einheit: TEdit;
    Label9: TLabel;
    Label10: TLabel;
    Dp: TEdit;
    Label11: TLabel;
    Methode: TComboBox;
    ErschNichtAufPB: TCheckBox;
    AltMethode: TComboBox;                                                      //MD 06.11.2012
    Label12: TLabel;
    Label13: TLabel;
    edPreis2: TJvEdit;
    Label14: TLabel;
    srcFixParaEx: TJvDataSource;
    edInterneBezeichnung: TJvEdit;                                                            //MD 06.11.2012
    procedure Load(Nr:integer);
    procedure Save(Nr:integer);
    procedure Decode;
    procedure Encode;
    procedure Run(aListNr,LaNr:integer);
    procedure Fertig(Sender: TObject);
    procedure Abbruch(Sender: TObject);
    procedure SetFeld(Sender : TWinControl; PageInd: integer; InpArt : byte);
    procedure LInput(Sender: TObject; var Key: Char);
    procedure MerkeKeyDown(Sender: TObject; var Key: Word;
                           Shift: TShiftState);
    procedure DoShowHint(Sender: TObject);
    procedure Checkinput(Sender: TObject; Control:integer);
    procedure JobEintragen(Sender: TObject);
    procedure JobAustragen(Sender: TObject; var Action: TCloseAction);
    procedure FormActivate(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure TextDChange(Sender: TObject);
    procedure edInterneBezeichnungxEnter(Sender: TObject);
    procedure TextEEnter(Sender: TObject);
  private
    { Private-Deklarationen }
    NetJobNr : byte;  // eine Unique-Variable zur internen Unterscheidung
    MaxIn : integer;  // Z�hler f�r Eingabe-Felder
    InArr : InArrType;
    MerkHint : TNotifyEvent;
    snr   : integer;  // als Such- und Bl�tter-Merker
    Merk  : ParaFixType;
    fParameterData: TParameterData;
    fAutoUpdateInterneBezeichnung: Boolean;
  public
    { Public-Deklarationen }
    ListNr : integer;
    Data  : ParaFixType;
    fs : TFilestream;
  end;


implementation

uses Druck1, Funktion, TypInfo;

{$R *.DFM}

procedure TParaFixEingabe.SetFeld(Sender : TWinControl;
                           PageInd: integer;
                           InpArt : byte);
begin
  MaxIn:=MaxIn+1;
  InArr[MaxIn].Sender:=Sender;
  InArr[MaxIn].PageIndex:=PageInd;
  InArr[MaxIn].InputArt:=InpArt;
  InArr[0].InputArt:=MaxIn;
end;

procedure TParaFixEingabe.TextDChange(Sender: TObject);
begin
  if fAutoUpdateInterneBezeichnung
  then begin
    srcFixParaEx.DataSetEdit;
    srcFixParaEx.DataSet['InterneBezeichnung'] := TextD.Text;
  end;
end;

procedure TParaFixEingabe.TextEEnter(Sender: TObject);
begin
  srcFixParaEx.DataSetEdit;
end;

procedure TParaFixEingabe.Load(nr:integer);
begin
  LoadParaFix(nr,Data,fs);
  Decode;
  fParameterData.LadeFixParaEx(Data.Nummer);
  srcFixParaEx.DataSet := fParameterData.qrFixParaEx;
  if(fParameterData.qrFixParaEx.IsEmpty)
  then fParameterData.qrFixParaEx.Insert
  else fParameterData.qrFixParaEx.Edit;
  srcFixParaEx.DataSet := fParameterData.qrFixParaEx;
  fAutoUpdateInterneBezeichnung := (Trim(fParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString) = '');
end;

procedure TParaFixEingabe.Save(nr:integer);
begin
  if Data.Nummer=0 then exit;
  if nr=0 then exit;
  if CheckZugriffT(108)=false then exit;
  Encode;
  SaveParaFix(nr,Data,fs);
end;

procedure TParaFixEingabe.Decode;
begin
  TextD.Text:=Strip(Data.TextD);
  TextE.Text:=Strip(Data.TextE);
  VK1.Text:=Rdm64(Data.Preis);
  edPreis2.Text := Rdm64(Data.Preis2);
  MinWertGruen.Text:=Strr(Data.Vorgaben.MinWertGruen);
  MaxWertGruen.Text:=Strr(Data.Vorgaben.MaxWertGruen);
  MinWertGelb.Text:=Strr(Data.Vorgaben.MinWertGelb);
  MaxWertGelb.Text:=Strr(Data.Vorgaben.MaxWertGelb);
  MaxWertNn.Text:=Strr(Data.Vorgaben.MaxWertNn);
  MaxWertNb.Text:=Strr(Data.Vorgaben.MaxWertNb);
  Einheit.Text:=Strip(Data.Vorgaben.Einheit);
  Dp.Text:=Stri(Data.Vorgaben.dp);
  SuchIndexOfBoxInt(Methode,Data.Methode);
  SuchIndexOfBoxInt(AltMethode,Data.AltMethodeNr);                              //MD 06.11.2012
  Deaktiviert.Checked:=Data.deaktiviert=1;
  Fixiert.Checked:=Data.rwFlag=1;
  ErschNichtAufPB.Checked:=Data.PBFlag=1;                                       //MD 04.01.2012
end;

procedure TParaFixEingabe.Encode;
begin
  Data.Nummer:=snr;
  SetStr(TextD.Text,Data.TextD,Sizeof(Data.TextD));
  SetStr(TextE.Text,Data.TextE,Sizeof(Data.TextE));
  Data.Preis:=Val64(VK1.Text);
  Data.Preis2:=Val64(edPreis2.Text);
  Data.Vorgaben.MinWertGruen:=Valr(MinWertGruen.Text);
  Data.Vorgaben.MaxWertGruen:=Valr(MaxWertGruen.Text);
  Data.Vorgaben.MinWertGelb:=Valr(MinWertGelb.Text);
  Data.Vorgaben.MaxWertGelb:=Valr(MaxWertGelb.Text);
  Data.Vorgaben.MaxWertNn:=Valr(MaxWertNn.Text);
  Data.Vorgaben.MaxWertNb:=Valr(MaxWertNb.Text);
  Data.Vorgaben.dp:=ValNr(Dp.Text);
  SetStr(Einheit.Text,Data.Vorgaben.Einheit,Sizeof(Data.Vorgaben.Einheit));
  Data.Methode:=ValNr(Methode.Text);
  Data.AltMethodeNr:= ValNr(AltMethode.Text);                                   //MD 06.11.2012
  Data.deaktiviert:=0;
  if Deaktiviert.Checked then Data.deaktiviert:=1;
  Data.rwFlag:=0;
  if Fixiert.Checked then Data.rwFlag:=1;
  Data.PBFlag:=0;                                                               //MD 04.01.2012
  if ErschNichtAufPB.Checked then Data.PBFlag:=1;                               //MD 04.01.2012
end;

procedure TParaFixEingabe.JobEintragen(Sender: TObject);
begin
  {$I *.txt}
  fs:=nil;
  MerkHint:=Application.OnHint;
  NetJobNr:=AddJob(self,gx('1274:Feste Parameter Eingabe'),1);
  if NetJobNr=0
    then begin Close; exit; end;    // kein weiterer Platz f�r neue Jobs
  SetScreenPosition(self,WFix.Liefer2Koord,NetJobNr);
  if Fix.FixData.Technisch
    then StatusZeile.Panels[2].Text:=gx('1275:Job ')+stri(NetJobNr);
  label8.Caption := 'Preis 1';
  fParameterData := TParameterData.Create(nil);
end;


procedure TParaFixEingabe.JobAustragen(Sender: TObject; var Action: TCloseAction);
begin
  fParameterData.Free;
  FreeAndNil(fs);
  MerkScreenPosition(self,WFix.Liefer2Koord);
  Application.OnHint:=MerkHint;
  DelJob(NetJobNr);
  if snr=0
    then Action:=caHide    // nur Auswahl durchf�hren
    else Action:=caFree;
end;

procedure TParaFixEingabe.SaveButtonClick(Sender: TObject);
var
  s : string;
  p1,p2 : integer;
begin
  Encode;
  if CheckZugriff(108)then
  begin
    fParameterData.IU_FixParaEx(Data.Nummer,
                                edInterneBezeichnung.Text,
                                fParameterData.qrFixParaEx.FieldByName('ID').AsInteger
                                );
    if(fParameterData.qrFixParaEx.State in [dsInsert,dsEdit])
    then fParameterData.qrFixParaEx.Cancel;

    Application.ProcessMessages;
    SaveParaFix(snr,Data,fs);
    MessageAllForms(cRefreshFixPara,
                    [] // Alle aktiven Formulare
                    );
  end;
end;

procedure TParaFixEingabe.Abbruch(Sender: TObject);
begin
  StatusZeile.Panels.Items[0].Text:='';
  Close;
end;

procedure TParaFixEingabe.Fertig(Sender: TObject);
begin
  Encode;
  if snr>0
   then
    if CheckZugriff(108)
    then begin
      fParameterData.IU_FixParaEx(Data.Nummer,
                                  edInterneBezeichnung.Text,
                                  fParameterData.qrFixParaEx.FieldByName('ID').AsInteger
                                  );

      if(fParameterData.qrFixParaEx.State in [dsInsert,dsEdit])
      then fParameterData.qrFixParaEx.Cancel;

      Application.ProcessMessages;
      if (StrCmp(Merk,Data,SizeOf(Data))<>0)
      then SaveParaFix(snr,Data,fs);     // aktuellen Wert abspeichern

      MessageAllForms(cRefreshFixPara,
                      [] // Alle aktiven Formulare
                      );

    end;//if
  Close;
end;

procedure TParaFixEingabe.Run(aListNr,LaNr:integer);
var nr,sn : integer;
    found : boolean;
    MeSatz : MethodeType;
    mPara : TStringlist;
begin
  ListNr:=aListNr;
  if LaNr=0
    then snr:=0       // im Daten-Auswahlfeld f�r Suchfunktionen
    else snr:=LaNr;    // ohne �bersetzungstabelle
  Methode.Items.Clear;
  Methode.Items.Add('');
  AltMethode.Items.Clear;                                                       //MD 06.11.2012
  AltMethode.Items.Add('');                                                     //MD 06.11.2012
  MethodeNrVz.FirstInt(nr,sn,found);
  while found do
    begin
      LoadMethode(sn,MeSatz);
      Methode.Items.Add(Stri(nr)+' '+Strip(MeSatz.Bezeichnung));
      AltMethode.Items.Add(Stri(nr)+' '+Strip(MeSatz.Bezeichnung));             //MD 06.11.2012
      MethodeNrVz.NextInt(nr,sn,found);
    end;
  OpenParaFix(ListNr,fs);
  LoadParaFix(0,Data,fs);
  Caption:=Stri(ListNr)+': '+Strip(Data.TextD);  // Art der Liste
  LoadParaFix(snr,Data,fs);
  Data.Nummer:=LaNr;
  InfoLabel.Caption:=gx('1276:Satznummer: ')+Stri(snr);
  Decode;

  MaxIn:=0;
  SetFeld(TextD,-1,0);
  SetFeld(TextE,-1,0);
  SetFeld(VK1,-1,1);
  SetFeld(edPreis2,-1,1);
  SetFeld(MinWertGruen,-1,1);
  SetFeld(MaxWertGruen,-1,1);
  SetFeld(MinWertGelb,-1,1);
  SetFeld(MaxWertGelb,-1,1);
  SetFeld(MaxWertNb,-1,1);
  SetFeld(MaxWertNn,-1,1);
  SetFeld(Einheit,-1,0);
  SetFeld(Dp,-1,3);
  SetFeld(Methode,-1,0);
  Setfeld(AltMethode,-1,0);                                                     //MD 06.11.2012

  SetFeld(OkButton,-1,0);
  SetFeld(ErrButton,-1,0);

  ActiveControl:=TextD;
  StatusZeile.Panels.Items[1].Text:='';

//MD 13.12.2011 Beginn
  if CheckZugriff(16)=false
    then
      begin
        Vk1.ReadOnly:=true;
      end;
//MD 13.12.2011 Ende

  Merk:=Data;
  if snr>0
  then Show;  // Anzeigen und Eingeben, falls echte Eingabe

  fParameterData.LadeFixParaEx(Data.Nummer);
  if(fParameterData.qrFixParaEx.IsEmpty)
  then fParameterData.qrFixParaEx.Insert
  else fParameterData.qrFixParaEx.Edit;
  fAutoUpdateInterneBezeichnung := (Trim(fParameterData.qrFixParaEx.FieldByName('InterneBezeichnung').AsString) = '');
  srcFixParaEx.DataSet := fParameterData.qrFixParaEx;
end;

procedure TParaFixEingabe.Checkinput(Sender: TObject; Control:integer);
var i,AktIn : integer;
begin
  AktIn:=GetInArr(Sender,InArr);
  case control of
    2 : if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
   13 : begin
          if AktIn<MaxIn then AktIn:=AktIn+1 else AktIn:=1;
          if Sender=OkButton then begin Fertig(Sender); exit; end;
          if Sender=ErrButton then begin Abbruch(Sender); exit; end;
        end;
    8 : if AktIn>1 then AktIn:=AktIn-1 else begin Abbruch(Sender); exit; end;
    3 : begin
          i:=InArr[AktIn].PageIndex;
          repeat
            AktIn:=AktIn+1;
          until (i<>InArr[AktIn].PageIndex) or (AktIn>MaxIn);
          if AktIn>MaxIn then AktIn:=1;
        end;
    9 : begin
          i:=InArr[AktIn].PageIndex;
          repeat
            AktIn:=AktIn-1;
          until (i<>InArr[AktIn].PageIndex) or (AktIn<=1);
          if AktIn=1 then AktIn:=MaxIn-1;
        end;
    1 : AktIn:=MaxIn-2;
    7 : AktIn:=1;
    210 : begin Fertig(Sender);  exit; end;
     27,
    220 : begin Abbruch(Sender); exit; end;
    216 : CheckJobChange(NetJobNr);
  end;
  if AktIn=0 then exit;
  ActiveControl:=InArr[AktIn].Sender;
end;

procedure TParaFixEingabe.LInput(Sender: TObject; var Key: Char);
begin
  KeyInput(GetInArt(Sender,InArr),Key);
end;

procedure TParaFixEingabe.MerkeKeyDown(Sender: TObject; var Key: Word;
                                  Shift: TShiftState);
var control : integer;
begin
  IMerkeKeyDown(Sender,Key,Shift);
  KeyinControl(GetInArt(Sender,InArr),control);
  if control>0 then begin key:=0; Checkinput(Sender,control); end;
end;

procedure TParaFixEingabe.DoShowHint(Sender: TObject);
begin
  StatusZeile.Panels[1].Text:=Application.Hint;
end;

procedure TParaFixEingabe.edInterneBezeichnungxEnter(Sender: TObject);
begin
  srcFixParaEx.DataSetEdit;
end;

procedure TParaFixEingabe.FormActivate(Sender: TObject);
begin
  Application.OnHint:=DoShowHint;
  ShowHint:=true;
  Main.AktStat(gx('1277:Feste Parameter - Eingabe'));
end;

procedure TParaFixEingabe.FormDeactivate(Sender: TObject);
begin
  Application.OnHint:=nil;
  ShowHint:=false;
end;

{s. d. g.}
end.
