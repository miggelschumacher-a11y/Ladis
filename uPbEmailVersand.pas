unit uPbEmailVersand;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  uPbEmailVersandData, uVersandData, SyncObjs,
  Data.DB, uInfoTextManager,uProbenAnalyse,
  outlook2000,
//   Outlook_TLB,
  ComObj, ActiveX, variants,
  uBasisThreads,Data.Win.ADODB,
  System.Generics.Collections, System.Generics.Defaults,
  uPbVersand, uStringlistEx;

type
  TPbEmailVersand = class(TBasisThread)
  private
    fMailList: TObjectList<TMailItem>;
    fPbEmailVersandDataListe: TPbEmailVersandDataListe;
    fLadisCloseLock: TCriticalSection;
    fListLock: TCriticalSection;
    fMapiNamespace: _NameSpace;
    fOutlook: TOutlookApplication;
    fSentFolder: outlook2000.MAPIFolder;
    fCloseLadis: Boolean;
    fConnection: TAdoConnection;
    {{
    procedure VersendeEmail.
    aPB.
    }
    procedure DoEmail(aPbEmailVersandData : TPbEmailVersandData);
    procedure OnMailSend(Sender: TObject; var Cancel: WordBool);
    {{
    procedure OnMailClose.
    Sender, Cancel.
    }
    procedure OnMailClose(Sender: TObject; var Cancel: WordBool);
    {{
    Es gibt zwei Situationen, in denen die Mail gespeichert wird.

    1.
    Der Anwender will die Mail speichern, um sie spaeter zu versenden.
    Das wird nicht zugelassen.
    Er muss sich entscheiden, ob er versenden oder abbrechen will.

    2.
    Der Anwender hat sich fuer den Versand entschieden.
    In dem Fall speichert Outlook automatisch und das Speichern ist in Ordnung.
    Dieser Handler wird abgeschaltet. Siehe ?OnMailSend?.
    }
    procedure OnMailWrite(Sender: TObject; var Cancel: WordBool);
    function GetCloseLadis: Boolean;
    procedure SetCloseLadis(Value: Boolean);
    procedure CheckEmailListe;
    procedure CheckEmailVerwerfen;
  protected
    procedure ExecutePrim; override;
  public
    constructor Create; reintroduce;
    destructor Destroy; override;
    procedure AddVersandData(aPbEmailVersandData: TPbEmailVersandData);
    property PbEmailVersandDataListe: TPbEmailVersandDataListe read fPbEmailVersandDataListe;
    property MailList: TObjectList<TMailItem> read fMailList;
    property CloseLadis: Boolean read GetCloseLadis write SetCloseLadis;
  end;


implementation

uses
  JclStrings, Typen, Funktion, uEMail, IoUtils, dPerformanceInfo, dDB;

{
************************************************************************************************************************************************************************************************************************************************* TPbEmailVersand **************************************************************************************************************************************************************************************************************************************************
}
constructor TPbEmailVersand.Create;
begin
  inherited Create;
  fConnection := TAdoConnection.Create(Application);
  fConnection.LoginPrompt := false;
  fConnection.ConnectionString := DataDB.MainCon.ConnectionString;
  fConnection.Open;

  fOutlook := TOutlookApplication.Create(Application);
  fMailList := TObjectList<TMailItem>.Create();
  fPbEmailVersandDataListe := TPbEmailVersandDataListe.Create();
  fListLock := TCriticalSection.Create();
  fLadisCloseLock := TCriticalSection.Create();
  ContinueWork;
end;

destructor TPbEmailVersand.Destroy;
begin
  FreeAndNil(fLadisCloseLock);
  FreeAndNil(fListLock);
  FreeAndNil(fPbEmailVersandDataListe);
  FreeAndNil(fMailList);
  inherited Destroy;
end;

procedure TPbEmailVersand.AddVersandData(aPbEmailVersandData: TPbEmailVersandData);
begin
  fListLock.Acquire;
  try
    fPbEmailVersandDataListe.Add(aPbEmailVersandData.Copy);
    if (Status = TThreadStatus.thrAngehalten)
    then ContinueWork;
  finally
    fListLock.Release;
  end;
end;

procedure TPbEmailVersand.CheckEmailListe;
begin
  if (MailList.Count = 0)
  and CloseLadis
  then PostMessage(Application.MainFormHandle, cOnCloseLadis, 0,0);
end;

procedure TPbEmailVersand.CheckEmailVerwerfen;
var
  i : integer;
  j: Integer;
  mRefreshVersandForm : Boolean;
begin
  mRefreshVersandForm := false;
  i := 0;
  while i < MailList.Count
  do begin
    if (TPbEmailVersandData(MailList[i].Tag).Status = TEmailStatus.emsVerwerfen)
    then begin
      mRefreshVersandForm := true;
      TPbEmailVersandData(MailList[i].Tag).Status := TEmailStatus.emsVerworfen;
//      Main.PbVersandManager.SetzeStatusDB(TPbEmailVersandData(MailList[i].Tag).DateiAnhaenge,TPbVersandStatus.pbvsNeu);
//
//      Main.PbVersandManager.DoLocked(procedure
//                                     var j : integer;
//                                     begin
//                                       for j := 0 to TPbEmailVersandData(MailList[i].Tag).DateiAnhaenge.Count-1
//                                       do Main.PbVersandManager.MstVerworfeneListe.Add(TPath.GetFileName(TPbEmailVersandData(MailList[i].Tag).DateiAnhaenge[j]));
//                                     end);

      MailList[i].Close(olDiscard);
      MailList.Remove(MailList[i]);
    end
    else Inc(i);
  end; //for

//  if mRefreshVersandForm
//  then Main.PbVersandManager.RefreshVersandForm;

  CheckEmailListe;
end;

{{
procedure VersendeEmail.
aPB.
}
procedure TPbEmailVersand.DoEmail(aPbEmailVersandData : TPbEmailVersandData);
var
  mMailItem: _MailItem;
  mObjectInspector: _Inspector;
  s : string;
  mMail : TMailItem;
  mProgressbarData : TProgressbarHelper;
  i : integer;
begin
  mMailItem := fOutlook.CreateItem(olMailItem) as _MailItem;
  mProgressbarData := TProgressbarHelper.Create(Integer(Self));
  try
    mMail := TMailItem.Create(Application);
    try
      mMailItem.Subject := aPbEmailVersandData.Subject;
      // Email-Body mit Signatur erstellen
      // mMailItem.GetInspector laedt den Body mit Signatur.
      mObjectInspector := mMailItem.GetInspector;
      // Da die Email ansonsten leer ist, kann sie nur aus der Signatur bestehen.
//      mSignature := mMailItem.HTMLBody;
//
//      // Aktuelles Body-Template laden
//      if (mKunde.LadisKunde.Sprache = 1)
//      // Englisch
//      then mMailItem.HTMLBody := '<HTML>' + LadeEmailTemplate(['HTML', 'BODY'],TSprache.Englisch) + mSignature + '</HTML>'
//        // Deutsch
//      else mMailItem.HTMLBody := '<HTML>' + LadeEmailTemplate(['HTML', 'BODY'],TSprache.Deutsch) + mSignature + '</HTML>';

      // Im Entwicklungs-Modus?
      if Main.prpDevMode
      then
        // Im Entwicklungs-Modus
        // mMailItem.Recipients.Add('michael.schumacher@intertek.com')
        mMailItem.Recipients.Add('mike.schumacher@arcor.de')
      else begin
        // Im Produktiv-Modus
        for I := 0 to aPbEmailVersandData.EmailAdressen.Count - 1
        do mMailItem.Recipients.Add(aPbEmailVersandData.EmailAdressen[I]);
      end;

      mMail.OnSend := OnMailSend;
      mMail.OnWrite := OnMailWrite;
      mMail.OnClose := OnMailClose;
      mMail.ConnectTo(mMailItem);
      mMail.Tag := Integer(aPbEmailVersandData);
//      SetzeVersandStatus(aDateien, TPbVersandStatus.pbvsFertigFuerVersand);

      // Anhaenge
//      mProgressbarData.Info := 'Erstelle Dateianhänge';
//      mProgressbarData.UntenText := '';
//      mProgressbarData.Max := aPbEmailVersandData.DateiAnhaenge.Count;
//      SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaStart), Integer(mProgressbarData));

      try
        for I := 0 to aPbEmailVersandData.DateiAnhaenge.Count - 1
        do begin
//          mMailItem.Attachments.Add(s, olByValue, I + 1, TPath.GetFileName(aPbEmailVersandData.DateiAnhaenge[I]));
          mMailItem.Attachments.Add(aPbEmailVersandData.DateiAnhaenge[I], olByValue, I + 1, TPath.GetFileName(aPbEmailVersandData.DateiAnhaenge[I]));
//          mProgressbarData.UntenText := Format('Datei "%s" angehängt!',[TPath.GetFileName(aPbEmailVersandData.DateiAnhaenge[I])]);
//          SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaProgress), Integer(mProgressbarData));
        end;
      finally
//        mProgressbarData.Info := '';
//        mProgressbarData.UntenText := '';
//        SendMessage(Application.MainFormHandle, cOnProgressbar,Integer(TProgressbarAction.pbaEnd), Integer(mProgressbarData));
      end;

      MailList.Add(mMail);
      mMail.Display(false);
    except
      on E: EOleException
      do SendMessage(Application.MainFormHandle, cOnPbVersandEmailError ,Integer(PChar(E.Message)), 0);
    end;
  finally
    mProgressbarData.Free;
  end;
end;

procedure TPbEmailVersand.ExecutePrim;
begin
  while (fPbEmailVersandDataListe.Count > 0)
  do begin
    if (fOutlook.ActiveWindow = nil)
    then begin
      fMapiNamespace := fOutlook.GetNamespace('MAPI');
      fMapiNamespace.Logon('', '', false, false);
      fSentFolder := fMapiNamespace.GetDefaultFolder(olFolderSentMail);
      fSentFolder.Display;
    end; //if

    DoEmail(fPbEmailVersandDataListe.First);
    fPbEmailVersandDataListe.Remove(fPbEmailVersandDataListe.First);
  end;//while

  if (fMailList.Count > 0)
  then CheckEmailVerwerfen;

  if (fMailList.Count <= 0)
  then SuspendWork;
end;

function TPbEmailVersand.GetCloseLadis: Boolean;
begin
  fLadisCloseLock.Acquire;
  try
    result := fCloseLadis;
  finally
    fLadisCloseLock.Release;
  end;
end;

{{
procedure OnMailClose.
Sender, Cancel.
}
procedure TPbEmailVersand.OnMailClose(Sender: TObject; var Cancel: WordBool);
var
  mPtrMailItem: TMailItem;
begin
  mPtrMailItem := TMailItem(Sender);

  if not(TPbEmailVersandData(mPtrMailItem.Tag).Status in [TEmailStatus.emsVerworfen,TEmailStatus.emsVersendet])
  then begin
    //  Der Anwender hat in Outlook die Email geschlossen ohne zu versenden.
    //  Jetzt wird im onClose-Handler der Email-Status auf emsVerwerfen gesetzt.
    //  Das bedeutet, das Verwerfen der Email ist für Outlook abgeschlossen, aber noch nicht in Ladis.
    Cancel := true;
    TPbEmailVersandData(mPtrMailItem.Tag).Status := TEmailStatus.emsVerwerfen;
  end;//if
end;

procedure TPbEmailVersand.OnMailSend(Sender: TObject; var Cancel: WordBool);
var
  mMailItem: TMailItem;
  I: Integer;
  mPtrPbVersand : TPbVersand;
  mZeitpunkt : TDateTime;
  mAnalyseNr : integer;
begin
  if (Sender is TMailItem)
  then begin
    mMailItem := TMailItem(Sender);
    // Handler abschalten!
    mMailItem.OnWrite := nil;
    TPbEmailVersandData(mMailItem.Tag).Status := TEmailStatus.emsVersendet;
//    Main.PbVersandManager.SetzeStatusDB(TPbEmailVersandData(mMailItem.Tag).DateiAnhaenge, TPbVersandStatus.pbvsVersendet);
//
//    Main.PbVersandManager.DoLocked(procedure
//                                   var
//                                     i : integer;
//                                   begin
//                                     for I := 0 to TPbEmailVersandData(mMailItem.Tag).DateiAnhaenge.Count - 1
//                                     do Main.PbVersandManager.MstVersendetListe.Add(TPath.GetFileName(TPbEmailVersandData(mMailItem.Tag).DateiAnhaenge[i]));
//                                   end
//                                   );


    mZeitpunkt := now;
    for I := 0 to TPbEmailVersandData(mMailItem.Tag).PbVersandListe.Count - 1
    do begin
      mPtrPbVersand := TPbVersand(TPbEmailVersandData(mMailItem.Tag).PbVersandListe[i]);
      TryStrToInt(mPtrPbVersand.Analyse, mAnalyseNr);
      TPerformanceInfoData.StaticErstelleZeitpunktVersand(mPtrPbVersand.PI,
                                                          mAnalyseNr,
                                                          mPtrPbVersand.ULfd,
                                                          mZeitpunkt,
                                                          fConnection);
    end;//for

    MailList.Remove(TMailItem(Sender));
//    Main.PbVersandManager.RefreshVersandForm;
    CheckEmailListe;
  end;//if
end;

{{
Es gibt zwei Situationen, in denen die Mail gespeichert wird.

1.
Der Anwender will die Mail speichern, um sie spaeter zu versenden.
Das wird nicht zugelassen.
Er muss sich entscheiden, ob er versenden oder abbrechen will.

2.
Der Anwender hat sich fuer den Versand entschieden.
In dem Fall speichert Outlook automatisch und das Speichern ist in Ordnung.
Dieser Handler wird abgeschaltet. Siehe ?OnMailSend?.
}
procedure TPbEmailVersand.OnMailWrite(Sender: TObject; var Cancel: WordBool);
var
  mPbEmailVersandData : TPbEmailVersandData;
begin
  Cancel := true;
  mPbEmailVersandData := TPbEmailVersandData(Pointer(TMailItem(Sender).Tag));

  mPbEmailVersandData.MessageText :=          'Das manuelle Speichern dieser Mail ist nicht erlaubt!'
                                     +#13#10+ 'Beim Versand wird automatisch gespeichert!';

  SendMessage(Application.MainFormHandle, cOnPbVersandEmailDontWrite, Integer(mPbEmailVersandData),0 );
end;

procedure TPbEmailVersand.SetCloseLadis(Value: Boolean);
begin
  fLadisCloseLock.Acquire;
  try
    fCloseLadis := Value;
  finally
    fLadisCloseLock.Release;
  end;
end;



end.
