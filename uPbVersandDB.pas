unit uPbVersandDB;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs,
  Data.DB, Data.Win.ADODB, uPbVersand, Typen, uBasisList;

type
  TPbVersandDB = class(TObject)
  private
    fSelectSql: TStringlist;
    fMitarbeiterWhereSql: TStringlist;
    fWhereSql: TStringlist;
    fMitarbeitQuery: TADOQuery;
    fPbVerlaufQuery: TADOQuery;
    fMitarbeiterSelectSql: TStringlist;
    fSelectQuery: TADOQuery;
    fUpdateStatusProc: TADOStoredProc;
    fD_Proc01: TADOStoredProc;
    fProcCleanup: TADOStoredProc;
    fProcCleanup02: TADOStoredProc;
    fProcCleanup03: TADOStoredProc;
    fIU_Proc: TADOStoredProc;
    {{
    Es wid keine Instanz erzeugt.
    }
    fConnectionPtr: TAdoConnection;
    procedure PrepIdWhereSql;
    procedure PrepKundeNrWhereSql;
    procedure PrepMitarbeiterNrWhereSql(aMitarbeiterNr: Array of Integer);
    procedure PrepFileTimeStampWhereSql;
    procedure PrepNurDateiWhereSql;
    procedure PrepPbWhereSql;
    procedure PrepAnalyseNrWhereSql;
    procedure PrepPI_WhereSql;
    procedure PrepFormularTypWhereSql;
    procedure PrepUlfdWhereSql;
    procedure PrepVersandStatusWhereSql(aWhereSql: TStringList; aPbVersandStatus: array of TPbVersandStatus);
    procedure PrepStatusWhereSql(aStatus: array of TPbVersandStatus);
    function LadeDaten(aQuery: TADOQuery; aID: Integer; aMitarbeiterNr: Array of Integer; aPbVersandStatus: array of TPbVersandStatus; aLockType: TADOLockType; const aPbNr, aNurDatei: string; aFileTimeStamp: TDatetime; aKundeNr: Integer; aPI: int64; aUlfd, aAnalyseNr: Integer; aFormularTyp: TFormularTyp): Boolean;
    procedure PrepSelectSql;
    procedure SelectSqlBeforePost(aDataset: TDataset);
    {{
    Ruft die Stored Procedure "prcD_PbVersand01" auf.
    Wenn deren Parameter „@PB“ den Wert null hat oder die Parameter "@Status",
    "@MitarbeiterNr", „@PI“, „@AnalyseNr“ oder „@Ulfd“
    den Default-Wert -1 haben, werden sie nicht berücksichtigt.
    }
    procedure DeleteDbEntryPrim(const aPbNr, aAllePB: string; aStatus: TPbVersandStatus; aMitarbeiterNr: Integer; aPI: Int64; aUlfd, aAnalyseNr: Integer; const aNurDatei: string; aID: int64);
    procedure DeleteFormularTyp(aDateiListe: TStringList; aNotReturnFiles: array of TFormularTyp); overload;
  public
    type
      TCheckFileDelete = class(TObject)
      private
        fKundePruefNr: Integer;
        fFormularTyp: TFormularTyp;
      public
        property KundePruefNr: Integer read fKundePruefNr write fKundePruefNr;
        property FormularTyp: TFormularTyp read fFormularTyp write fFormularTyp;
      end;

      TCheckFileDeleteListe = class(TBasisList<TCheckFileDelete>)
      end;

    constructor Create(aConnection: TAdoConnection);
    destructor Destroy; override;
    function DeleteFromDbIfNotExists(const aDatei: string; aDbID: integer): Boolean;
    function LadeVersandDaten(const aPbNr: string; aKundeNr: Integer; aStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aFormularTyp: TFormularTyp; aQuery: TADOQuery = nil): Boolean; overload;
    function LadeVersandDaten(aPI: LongWord; aMitarbeiterNr: Array of Integer; aQuery: TADOQuery = nil): Boolean; overload;
    function LadeVersandDaten(const aPbNr: string; aStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aQuery: TADOQuery = nil): Boolean; overload;
    function LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; const aNurDatei: string; aMitarbeiterNr: Integer; aQuery: TADOQuery = nil): Boolean; overload;
    function LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; const aNurDatei: string; aFileTimeStamp: TDatetime; aMitarbeiterNr: Integer; aQuery: TADOQuery = nil): Boolean; overload;
    function LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aPI: int64; aUlfd, aAnalyseNr, aKundeNr: Integer; aFormularTyp: TFormularTyp; aQuery: TADOQuery = nil): Boolean; overload;
    {{
    Lädt alle Versand-Daten mit den Status aus dem Array „aPbVersandStatus“, „aPI“ und „ulfd“.
    }
    function LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aPI: int64; aUlfd: Integer; aQuery: TADOQuery = nil): Boolean; overload;
    function LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aPI: int64; aUlfd: Integer; aQuery: TADOQuery = nil): Boolean; overload;
    function LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aLockType: TADOLockType; aMitarbeiterNr: Array of Integer; aQuery: TADOQuery = nil): Boolean; overload;
    function LadeMitarbeiter(aPbVersandStatus: array of TPbVersandStatus): Boolean;
    class function StaticEqualFileTimestamp(aConnection: TAdoConnection; const aNurDatei: string; aPbVersandStatus: array of TPbVersandStatus; aFileTimeStamp: TDatetime; aMitarbeiterNr: Integer): Boolean; static;
    {{
    Laedt den Datensatz entsprechend dem Parameter „aDatei“
    aus der DB und prueft, ob der Kunde darin dem Kunden
    aus dem Parameter „aKunde“ entspricht
    }
    class function StaticEqualKundeNr(aConnection: TAdoConnection; const aNurDatei: string; aPbVersandStatus: array of TPbVersandStatus; aMitarbeiterNr, aKundeNr: Integer): Boolean; static;
    class procedure StaticUpdateVersand(aConnection: TAdoConnection; const aPB: string; aStatus: TPbVersandStatus; aKundeNr: Integer); static;
    procedure UpdateVersandStatus(aID: Integer; aStatus: TPbVersandStatus); overload;
    procedure UpdateVersandStatus(const aNurDatei: string; aStatus: TPbVersandStatus); overload;
    procedure UpdateVersand(const aPB: string; aStatus: TPbVersandStatus; aKundeNr: Integer); overload;
    procedure DeleteDateiDbEntry(const aNurDatei: string; aStatus: TPbVersandStatus; aMitarbeiterNr: Integer);
    {{
    Löscht alle Versand-Einträge mit "aPI" und "aMitarbeiterNr"
    }
    procedure DeleteDbEntry(aPI: Int64; aMitarbeiterNr: Integer); overload;
    {{
    Löscht alle Versand-Einträge mit "aPI", "aUlfd" und "aAnalyseNr"
    }
    procedure DeleteDbEntry(aPI: Int64; aUlfd, aAnalyseNr: Integer); overload;
    {{
    Diese Routine löscht alle Versanddaten, die folgende Bedingungen erfüllen:
    Die PI ist gleich der aus dem Übergabeparameter.
    Ulfd ist gleich der aus dem Übergabeparameter.
    Mitarbeiternummer ist gleich der aus dem Übergabeparameter.
    Der Datensatzstatus ist pbvsUnbestimmt oder pbvsNeu.
    Gegebenenfalls werden auch noch die dazugehörigen Dateien aus den Ordnern gelöscht.
    }
    procedure DeleteMitarbeiterDateien(aPI: Int64; aUlfd, aMitarbeiterNr: Integer; aCheckFileDeletes: TCheckFileDeleteListe; aDeleteFilePrc: TDeleteFilePrc);
    {{
    Diese Routine löscht alle Versanddaten, die folgende Bedingungen erfüllen:
    Die PI ist gleich der aus dem Übergabeparameter.
    Ulfd ist gleich der aus dem Übergabeparameter.
    Der Datensatzstatus ist pbvsUnbestimmt oder pbvsNeu.
    Gegebenenfalls werden auch noch die dazugehörigen Dateien aus den Ordnern gelöscht.
    }
    procedure DeletePI_Ulfd_Dateien(aPI: Int64; aUlfd, aAnalyseNr: Integer; const aPB: string; aCheckFileDeletes: TCheckFileDeleteListe; aDeleteFilePrc: TDeleteFilePrc);
    procedure DeleteFormularTyp(aPI: Int64; aUlfd: Integer; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer; aDateiListe: TStringList; aNotReturnFiles: array of TFormularTyp); overload;
    procedure DeleteFormularTyp(const aPbNr: string; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer; aDateiListe: TStringList; aNotReturnFiles: array of TFormularTyp); overload;
    {{
    Löscht alle Versand-Einträge mit "aPbNr"
    }
    procedure DeleteDbEntry(const aPbNr: string); overload;
    {{
    Löscht alle Versand-Einträge mit "aPbNr", "aStatus" und "aMitarbeiterNr"
    }
    procedure DeleteDbEntry(const aPbNr: string; aStatus: TPbVersandStatus; aMitarbeiterNr: Integer); overload;
    class procedure StaticDeleteDbEntry(aConnection: TAdoConnection; aPI: Int64; aUlfd, aAnalyseNr: Integer); overload; static;
    class procedure StaticDeleteFormularTyp(aConnection: TAdoConnection; aPI: Int64; aUlfd: Integer; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer; aDateiListe: TStringList; aNotReturnFiles: array of TFormularTyp); overload; static;
    {{
    Falls der PB-Versand-Datensatz nicht vorhanden ist, legt die Routine einen neuen an und gibt dessen DB-ID zurück
    Falls der PB-Versand-Datensatz  vorhanden ist, ändert die Routine dessen Daten.
    }
    function IU_Versand(const aPB: string; aPI: Int64; aKundeNr: Integer; aStatus: TPbVersandStatus; aAnalyse, aMitarbeiterNr: Integer; const aDatei, aFileTimeStamp: string; aUlfd: Integer; aFormularTyp: TFormularTyp; aID: Integer = 0): Integer; overload;
    {{
    Falls der PB-Versand-Datensatz nicht vorhanden ist, legt die Routine einen neuen an und gibt dessen DB-ID zurück
    Falls der PB-Versand-Datensatz  vorhanden ist, ändert die Routine dessen Daten.
    }
    class function StaticIU_Versand(aConnection: TAdoConnection; const aPB: string; aPI: Int64; aKundeNr: Integer; aStatus: TPbVersandStatus; aAnalyse, aMitarbeiterNr: Integer; const aDatei, aFileTimeStamp: string; aUlfd: Integer; aFormularTyp: TFormularTyp; aID: Integer = 0): Integer; overload; static;
    procedure DeleteDbEntry(aID: Integer); overload;
    //1 Loescht alle Datensaetze mit dem Status "versendet"
    procedure CleanUp; overload;
    //1 Loescht alle Datensaetze mit dem Status "versendet"
    procedure CleanUp(aMitarbeiterNr: Integer); overload;
    function Genehmigt(aPbNr: int64; aKorrekturNr: Integer): Boolean;
    property SelectQuery: TADOQuery read fSelectQuery;
    property MitarbeitQuery: TADOQuery read fMitarbeitQuery;
  end;


implementation

uses
  System.IOUtils, Sonstig, Calls, System.Generics.Collections, Variants, JclStrings, dDB, uException, Funktion,
  dMitarbeiter, uEMail,outlook2000,dSyncDB,ComObj, ActiveX ;

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************* TPbVersandDB *************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
constructor TPbVersandDB.Create(aConnection: TAdoConnection);
begin
  inherited Create;
  fConnectionPtr := aConnection;
  fSelectSql := TStringList.Create();

  fSelectQuery := TADOQuery.Create(nil);
  fSelectQuery.Connection := fConnectionPtr;
  fSelectQuery.Prepared := true;
  fSelectQuery.BeforePost := SelectSqlBeforePost;

  fUpdateStatusProc := TADOStoredProc.Create(nil);
  fUpdateStatusProc.ProcedureName := 'prcU_PB_Versand';
  fUpdateStatusProc.Connection := fConnectionPtr;
  fUpdateStatusProc.Prepared := true;
  fUpdateStatusProc.Parameters.Refresh;

  fIU_Proc := TADOStoredProc.Create(nil);
  fIU_Proc.ProcedureName := 'prcIU_PB_Versand01';
  fIU_Proc.Connection := fConnectionPtr;
  fIU_Proc.Prepared := true;
  fIU_Proc.Parameters.Refresh;

  fWhereSql := TStringList.Create();

  fMitarbeiterWhereSql := TStringList.Create();
  fMitarbeiterSelectSql := TStringlist.Create();
  fMitarbeiterSelectSql.Add('select Nummer,');
  fMitarbeiterSelectSql.Add('Vorname,');
  fMitarbeiterSelectSql.Add('Nachname');
  fMitarbeiterSelectSql.Add('from Zugriff');
  fMitarbeiterSelectSql.Add('join PbVersand_V V on V.MitarbeiterNr = nummer');
  fMitarbeiterSelectSql.Add('where Nummer = any(select MitarbeiterNr FROM PbVersand_V group by MitarbeiterNr)');

  fMitarbeitQuery := TADOQuery.Create(nil);
  fMitarbeitQuery.Connection := fConnectionPtr;

  fD_Proc01 := TADOStoredProc.Create(nil);
  fD_Proc01.ProcedureName := 'prcD_PbVersand01';
  fD_Proc01.Connection := fConnectionPtr;
  fD_Proc01.Prepared := true;
  fD_Proc01.Parameters.Refresh;

  fProcCleanup := TADOStoredProc.Create(nil);
  fProcCleanup.ProcedureName := 'prcCleanUpPbVersand';
  fProcCleanup.Connection := fConnectionPtr;
  fProcCleanup.Prepared := true;
  fProcCleanup.Parameters.Refresh;

  fPbVerlaufQuery := TADOQuery.Create(nil);
  fPbVerlaufQuery.Connection := fConnectionPtr;
  fPbVerlaufQuery.Sql.Add('select Genehmigt_Dat');
  fPbVerlaufQuery.Sql.Add('from wpbverlauf');
  fPbVerlaufQuery.Sql.Add('where PbNr = :PbNr');
  fPbVerlaufQuery.Sql.Add('and PbKorrNr = :PbKorrNr');
  fPbVerlaufQuery.Prepared := true;

  fProcCleanup02 := TADOStoredProc.Create(nil);
  fProcCleanup02.ProcedureName := 'prcD_PbVersand03';
  fProcCleanup02.Connection := fConnectionPtr;
  fProcCleanup02.Prepared := true;
  fProcCleanup02.Parameters.Refresh;

  fProcCleanup03 := TADOStoredProc.Create(nil);
  fProcCleanup03.ProcedureName := 'prcD_PbVersand04';
  fProcCleanup03.Connection := fConnectionPtr;
  fProcCleanup03.Prepared := true;
  fProcCleanup03.Parameters.Refresh;
end;

destructor TPbVersandDB.Destroy;
begin
  FreeAndNil(fProcCleanup03);
  FreeAndNil(fProcCleanup02);
  FreeAndNil(fPbVerlaufQuery);
  FreeAndNil(fProcCleanup);
  FreeAndNil(fD_Proc01);
  FreeAndNil(fMitarbeiterSelectSql);
  FreeAndNil(fMitarbeiterWhereSql);
  FreeAndNil(fMitarbeitQuery);
  FreeAndNil(fWhereSql);
  FreeAndNil(fUpdateStatusProc);
  FreeAndNil(fSelectQuery);
  FreeAndNil(fSelectSql);
  inherited Destroy;
end;

//1 Loescht alle Datensaetze mit dem Status "versendet"
procedure TPbVersandDB.CleanUp;
begin
  fProcCleanup.ExecProc;
end;

//1 Loescht alle Datensaetze mit dem Status "versendet"
procedure TPbVersandDB.CleanUp(aMitarbeiterNr: Integer);
begin
  fProcCleanup02.Close;
  fProcCleanup02.Parameters.ParamByName('@MitarbeiterNr').Value := aMitarbeiterNr;
  fProcCleanup02.Open;
  fProcCleanup02.First;
  while not fProcCleanup02.Eof
  do begin
    try
      if(FileExist(fProcCleanup02.FieldByName('Dateiname').AsString))
      then TFile.Delete(fProcCleanup02.FieldByName('Dateiname').AsString);
    finally
      fProcCleanup02.Next;
    end;
  end;//while
end;

procedure TPbVersandDB.DeleteDateiDbEntry(const aNurDatei: string; aStatus: TPbVersandStatus; aMitarbeiterNr: Integer);
begin
  DeleteDbEntryPrim('', // aPbNr
                    '', // aAllePB
                    aStatus,
                    aMitarbeiterNr,
                    -1, // aPI
                    -1, // aUlfd
                    -1, // aAnalyseNr
                    aNurDatei,
                    0 // aID
                    );
end;

procedure TPbVersandDB.DeleteDbEntry(aID: Integer);
begin
  DeleteDbEntryPrim( '', // aPbNr
                     '', // aAllePB
                     TPbVersandStatus.pbvsUnbestimmt,
                     -1, // aMitarbeiterNr
                     -1, // aPI
                     -1, // aUlfd
                     -1, // aAnalyseNr
                     '', // aNurDatei
                     aID
                     );
end;

{{
Löscht alle Versand-Einträge mit "aPI" und "aMitarbeiterNr"
}
procedure TPbVersandDB.DeleteDbEntry(aPI: Int64; aMitarbeiterNr: Integer);
begin
  DeleteDbEntryPrim('', // aPbNr
                    '', // aAllePB
                    TPbVersandStatus.pbvsUnbestimmt,
                    aMitarbeiterNr,
                    aPI,
                    -1,// ulfd
                    -1, // AnalyseNr
                    '', // aNurDatei
                    0 // aID
                    );
end;

{{
Löscht alle Versand-Einträge mit "aPI", "aUlfd" und "aAnalyseNr"
}
procedure TPbVersandDB.DeleteDbEntry(aPI: Int64; aUlfd, aAnalyseNr: Integer);
begin
  DeleteDbEntryPrim('', // aPbNr
                    '', // aAllePB
                    TPbVersandStatus.pbvsUnbestimmt,
                    -1, // aMitarbeiterNr
                    aPI,
                    aUlfd,
                    aAnalyseNr,
                    '', // aNurDatei
                    0 // aID
                    );
end;

{{
Löscht alle Versand-Einträge mit "aPbNr"
}
procedure TPbVersandDB.DeleteDbEntry(const aPbNr: string);
begin
  DeleteDbEntryPrim('',
                    aPbNr,
                    TPbVersandStatus.pbvsUnbestimmt,
                    -1,// aMitarbeiterNr
                    -1,// aPI
                    -1,// aUlfd
                    -1,// aAnalyseNr,
                    '',// aNurDatei
                    0  // aID
                    );
end;

{{
Löscht alle Versand-Einträge mit "aPbNr", "aStatus" und "aMitarbeiterNr"
}
procedure TPbVersandDB.DeleteDbEntry(const aPbNr: string; aStatus: TPbVersandStatus; aMitarbeiterNr: Integer);
begin
  DeleteDbEntryPrim(aPbNr,
                    '', // aAllePB
                    aStatus,
                    aMitarbeiterNr,
                    -1,// aPI
                    -1,// aUlfd
                    -1,// aAnalyseNr,
                    '',// aNurDatei
                    0  // aID
                    );
end;

{{
Ruft die Stored Procedure "prcD_PbVersand01" auf.
Wenn deren Parameter „@PB“ den Wert null hat oder die Parameter "@Status",
"@MitarbeiterNr", „@PI“, „@AnalyseNr“ oder „@Ulfd“
den Default-Wert -1 haben, werden sie nicht berücksichtigt.
}
procedure TPbVersandDB.DeleteDbEntryPrim(const aPbNr, aAllePB: string; aStatus: TPbVersandStatus; aMitarbeiterNr: Integer; aPI: Int64; aUlfd, aAnalyseNr: Integer; const aNurDatei: string; aID: int64);
begin
  try
    fD_Proc01.Parameters.ParamByName('@ID').Value := IntToStr(aID);
    fD_Proc01.Parameters.ParamByName('@PB').Value := aPbNr;
    fD_Proc01.Parameters.ParamByName('@AllePB').Value := aAllePB;

    if(aStatus = TPbVersandStatus.pbvsUnbestimmt)
    then fD_Proc01.Parameters.ParamByName('@Status').Value := -1
    else fD_Proc01.Parameters.ParamByName('@Status').Value := Integer(aStatus);

    fD_Proc01.Parameters.ParamByName('@MitarbeiterNr').Value := aMitarbeiterNr;
    fD_Proc01.Parameters.ParamByName('@PI').Value := IntToStr(aPI);
    fD_Proc01.Parameters.ParamByName('@Ulfd').Value := aUlfd;
    fD_Proc01.Parameters.ParamByName('@AnalyseNr').Value := aAnalyseNr;

    TDataDB.StaticSetStringProcPara(fD_Proc01.Parameters.ParamByName('@NurDatei'),aNurDatei);
    //fD_Proc01.Parameters.ParamByName('@NurDatei').Value := aNurDatei;
    fD_Proc01.ExecProc;
  except
    on E: SysUtils.Exception
    do LadisMessage(['DeleteDbEntryPrim',E.Message]);
  end;
end;

procedure TPbVersandDB.DeleteFormularTyp(aPI: Int64; aUlfd: Integer; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer; aDateiListe: TStringList; aNotReturnFiles: array of TFormularTyp);
var
  i: integer;
begin
  i := 0;
  repeat
    try
      fProcCleanup03.Close;
      fProcCleanup03.Parameters.ParamByName('@MitarbeiterNr').Value := aMitarbeiterNr;
      fProcCleanup03.Parameters.ParamByName('@FormularTyp').Value := aFormularTyp;
      fProcCleanup03.Parameters.ParamByName('@PI').Value := aPI;
      fProcCleanup03.Parameters.ParamByName('@Ulfd').Value := aUlfd;
      DeleteFormularTyp(aDateiListe,aNotReturnFiles);
      Break;
    except
      on E : SysUtils.Exception
      do begin
        if(StrFind('Die Verbindung ist mit Ergebnissen eines anderen Befehls beschäftigt',E.Message) > -1)
        then begin
          Inc(i);
          if(i > 4)
          then begin
            LadisMessage(['DeleteFormularTyp(aPI: Int64; aUlfd: Integer; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer)',E.Message]);
            exit;
          end
          else Sleep(50);
        end
        else LadisMessage(['DeleteFormularTyp(aPI: Int64; aUlfd: Integer; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer)',E.Message]);
      end;
    end;
  until (false);
end;

procedure TPbVersandDB.DeleteFormularTyp(const aPbNr: string; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer; aDateiListe: TStringList; aNotReturnFiles: array of TFormularTyp);
begin
  try
    fProcCleanup03.Close;
    fProcCleanup03.Parameters.Refresh;
    fProcCleanup03.Parameters.ParamByName('@MitarbeiterNr').Value := aMitarbeiterNr;
    fProcCleanup03.Parameters.ParamByName('@FormularTyp').Value := aFormularTyp;
    fProcCleanup03.Parameters.ParamByName('@PB').Value := aPbNr;
    DeleteFormularTyp(aDateiListe,aNotReturnFiles);
  except
    on E : SysUtils.Exception
    do LadisMessage(['DeleteFormularTyp(const aPbNr: string; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer)',E.Message]);
  end;
end;

procedure TPbVersandDB.DeleteFormularTyp(aDateiListe: TStringList; aNotReturnFiles: array of TFormularTyp);
var
  I: Integer;
  mOk: Boolean;
begin
  aDateiListe.Clear;
  fProcCleanup03.Close;
  fProcCleanup03.Open;
  while not fProcCleanup03.Eof
  do begin
     mOk := true;
     for I := 0 to Length(aNotReturnFiles) - 1
     do begin
       if(fProcCleanup03.FieldByName('FormularTyp').AsInteger = Integer(aNotReturnFiles[i]))
       then begin
         mOk := false;
         break;
       end;//if
     end;//for

     if mOk
     then aDateiListe.Add(fProcCleanup03.FieldByName('Dateiname').AsString);

     fProcCleanup03.Next;
  end;//while
end;

function TPbVersandDB.DeleteFromDbIfNotExists(const aDatei: string; aDbID: integer): Boolean;
begin
  result := true;
  if not FileExist(aDatei)
  then begin
    result := false;
    DeleteDbEntry(aDbID);
  end;
end;

{{
Diese Routine löscht alle Versanddaten, die folgende Bedingungen erfüllen:
Die PI ist gleich der aus dem Übergabeparameter.
Ulfd ist gleich der aus dem Übergabeparameter.
Mitarbeiternummer ist gleich der aus dem Übergabeparameter.
Der Datensatzstatus ist pbvsUnbestimmt oder pbvsNeu.
Gegebenenfalls werden auch noch die dazugehörigen Dateien aus den Ordnern gelöscht.
}
procedure TPbVersandDB.DeleteMitarbeiterDateien(aPI: Int64; aUlfd, aMitarbeiterNr: Integer; aCheckFileDeletes: TCheckFileDeleteListe; aDeleteFilePrc: TDeleteFilePrc);
var
  i: integer;
  mOkDeleteFile: Boolean;
  mPtrCheckFileDelete: TCheckFileDelete;
begin
  // Die Versanddaten gemäß der Parameter laden
  LadeVersandDaten( [pbvsUnbestimmt,pbvsNeu]
                    ,aMitarbeiterNr
                    ,aPI
                    ,aUlfd);

  // Falls Daten gefunden wurden prüfen, ob auch die dazugehörigen Dateien gelöscht werden müssen.
  SelectQuery.First;
  while not SelectQuery.Eof
  do begin
    // Zunächst davon ausgehen, dass die Datei, deren Dateipfad im Datensatz zu finden ist, gelöscht wird.
    mOkDeleteFile := True;
    // aCheckFileDeletes hat Einträge zur Prüfung, mit denen geprüft wird, ob der jeweilige Datensatz gelöscht werden muss
    for i := 0 to aCheckFileDeletes.count-1
    do begin
      mPtrCheckFileDelete := aCheckFileDeletes[i];
      // Entspricht der Formulartyp des Datensatzes dem aus dem Check-Eintrag?
      if (TFormularTyp(SelectQuery.FieldByName('FormularTyp').AsInteger) = mPtrCheckFileDelete.FormularTyp)
      then begin
        // Der Formulartyp aus dem Check-Eintrag entspricht dem des Datensatzes.
        // Jetzt wird die Kundennummer geprüft.
        // Wenn sie 0 ist oder der Kundennummer aus dem Datensatz entspricht, wird die Datei nicht gelöscht
        if((mPtrCheckFileDelete.KundePruefNr = 0)
        or (mPtrCheckFileDelete.KundePruefNr = SelectQuery.FieldByName('KundeNr').AsInteger))
        then begin
          mOkDeleteFile := false;
          break;
        end;
      end; //if
    end; //for

    // Datei löschen
    if mOkDeleteFile
    // aDeleteFilePrc mit dem Dateinamen aufrufen.
    then aDeleteFilePrc(SelectQuery.FieldByName('KomplettDatei').AsString);

    // Aktuellen Datenbankeintrag löschen
    DeleteDbEntry(SelectQuery.FieldByName('ID').AsInteger);
    SelectQuery.Next;
  end;//while
end;

{{
Diese Routine löscht alle Versanddaten, die folgende Bedingungen erfüllen:
Die PI ist gleich der aus dem Übergabeparameter.
Ulfd ist gleich der aus dem Übergabeparameter.
Der Datensatzstatus ist pbvsUnbestimmt oder pbvsNeu.
Gegebenenfalls werden auch noch die dazugehörigen Dateien aus den Ordnern gelöscht.
}
procedure TPbVersandDB.DeletePI_Ulfd_Dateien(aPI: Int64; aUlfd, aAnalyseNr: Integer; const aPB: string; aCheckFileDeletes: TCheckFileDeleteListe; aDeleteFilePrc: TDeleteFilePrc);
var
  i: integer;
  mOkDeleteFile: Boolean;
  mPtrCheckFileDelete: TCheckFileDelete;
  mMitarbeiterData: TMitarbeiterData;
  mPI_Ulfd_List: TStringlist;
  mPI_Ulfd: string;
begin
  mPI_Ulfd := IntToStr(aPI)+IntToStr(aUlfd);
  // Die Versanddaten gemäß der Parameter laden
  LadeVersandDaten( [pbvsUnbestimmt,pbvsNeu]
                    ,aPI
                    ,aUlfd);

  mPI_Ulfd_List:= TStringlist.Create;
  try
    SelectQuery.First;
    // Falls Daten gefunden wurden prüfen, ob auch die dazugehörigen Dateien gelöscht werden müssen.
    while not SelectQuery.Eof
    do begin
      // Zunächst davon ausgehen, dass die Datei, deren Dateipfad im Datensatz zu finden ist, gelöscht wird.
      mOkDeleteFile := True;
      // aCheckFileDeletes hat Einträge zur Prüfung, mit denen geprüft wird, ob der jeweilige Datensatz gelöscht werden muss
      for i := 0 to aCheckFileDeletes.count-1
      do begin
        mPtrCheckFileDelete := aCheckFileDeletes[i];
        // Entspricht der Formulartyp des Datensatzes dem aus dem Check-Eintrag?
        if (TFormularTyp(SelectQuery.FieldByName('FormularTyp').AsInteger) = mPtrCheckFileDelete.FormularTyp)
        then begin
          // Der Formulartyp aus dem Check-Eintrag entspricht dem des Datensatzes.
          // Jetzt wird die Kundennummer geprüft.
          // Wenn sie 0 ist oder der Kundennummer aus dem Datensatz entspricht, wird die Datei nicht gelöscht
          if((mPtrCheckFileDelete.KundePruefNr = 0)
          or (mPtrCheckFileDelete.KundePruefNr = SelectQuery.FieldByName('KundeNr').AsInteger))
          then begin
            mOkDeleteFile := false;
            break;
          end;
        end; //if
      end; //for

      // Datei löschen
      if mOkDeleteFile
      // aDeleteFilePrc mit dem Dateinamen aufrufen.
      then aDeleteFilePrc(SelectQuery.FieldByName('KomplettDatei').AsString);

      // Aktuellen Datenbankeintrag löschen
      DeleteDbEntry(SelectQuery.FieldByName('ID').AsInteger);

      if(SelectQuery.FieldByName('MitarbeiterNr').AsInteger <> Zugriff.Nummer)
      and(mPI_Ulfd_List.IndexOf(mPI_Ulfd) < 0)
      then begin
        mMitarbeiterData:= TMitarbeiterData.Create(nil);
        try
          mMitarbeiterData.LadePerMitarbeiterNr(SelectQuery.FieldByName('MitarbeiterNr').AsInteger,
                                                // Die anonyme Methode wird ausgeführt, wenn der Parameter „aDataset“ nicht leer ist.
                                                // Das heißt: Beim Aufruf von „mMitarbeiterData.LadePerMitarbeiterNr“ werden Daten gefunden.
                                                procedure(aDataset: TDataset)
                                                var
                                                  mBody: TStringlist;
                                                  mMailItem: _MailItem;
                                                  mMail : TMailItem;
                                                  mOutlook: TOutlookApplication;
                                                  mMapiNamespace: _NameSpace;
                                                  mMustLogOff: Boolean;
                                                  mSentFolder: outlook2000.MAPIFolder;
                                                  mObjectInspector: _Inspector;
                                                  mSignature: string;
                                                begin
                                                  mMustLogOff := false;
                                                  mOutlook := TOutlookApplication.Create(Application);
                                                  try
                                                    if (mOutlook.ActiveWindow = nil)
                                                    then begin
                                                      mMustLogOff := true;
                                                      mMapiNamespace := mOutlook.GetNamespace('MAPI');
                                                      mMapiNamespace.Logon('', '', false, false);
                                                      mSentFolder := mMapiNamespace.GetDefaultFolder(olFolderSentMail);
                                                      mSentFolder.Display;
                                                    end;//if

                                                    mMailItem := mOutlook.CreateItem(olMailItem) as _MailItem;
                                                    mMail := TMailItem.Create(Application);
                                                    mBody:= TStringlist.Create;
                                                    try
                                                      mBody.Add('<h2>Prüfbericht ist geändert worden!</h2>');
                                                      mBody.Add('Hallo,');
                                                      mBody.Add('<br>');
                                                      mBody.Add(Format('Ich habe am %s einen neuen Prüfbericht mit der Nummer <strong>%s</strong> für',
                                                                       [FormatDateTime('dd.mm.yyyy hh:nn',SelectQuery.FieldByName('AngelegtAm').AsDatetime),aPB]));
                                                      mBody.Add(Format('<strong>PI%s</strong>.',[IntToStr(aPI)]));
                                                      mBody.Add(Format('<strong>Zeile %d</strong>.',[aUlfd]));
                                                      mBody.Add(Format('<strong>Analyse %d</strong>.',[aAnalyseNr]));
                                                      mBody.Add('erstellt.');
                                                      mBody.Add('<br>');
                                                      mBody.Add('Alle Dateien bezüglich dieses PB sind aus deinem OUT-Ordner und aus der DB entfernt worden.<br>');
                                                      mBody.Add('Die Daten im Versand-Tool bitte per Klick auf <strong>"Ordner durchsuchen"</strong> auffrischen.<br>');
                                                      mBody.Add('<br>');
                                                      mBody.Add('Viele Grüße');
                                                      mBody.Add('<br>');
                                                      mBody.Add(Strip(Zugriff.Kuerzel));

                                                      mMailItem.Subject := 'PB wurde neu erstellt';
                                                      // Email-Body mit Signatur erstellen
                                                      // mMailItem.GetInspector laedt den Body mit Signatur.
                                                      mObjectInspector := mMailItem.GetInspector;
                                                      // Da die Email bis jetzt leer ist, kann sie nur aus der Signatur bestehen.
                                                      mSignature := mMailItem.HTMLBody;
                                                      mMailItem.HTMLBody := '<HTML>' + mBody.Text + mSignature + '</HTML>';

                                                      if Main.prpDevMode
                                                      // Im Entwicklungs-Modus
                                                      // mMailItem.Recipients.Add('michael.schumacher@intertek.com')
                                                      then mMailItem.Recipients.Add('michael.schumacher@intertek.com').Type_ := olTo
                                                      else begin
                                                        // Im Produktiv-Modus
                                                        if (Trim(Zugriff.Email) = '')
                                                        then exit;

                                                        mMailItem.Recipients.Add(Zugriff.Email).Type_ := olTo
                                                      end; //if

                                                      mMail.ConnectTo(mMailItem);
                                                      mMail.Display(false);
                                                    finally
                                                      mBody.Free;
                                                    end;//finally
                                                  finally
                                                    if mMustLogOff
                                                    then begin
                                                      mMapiNamespace.Logoff;
                                                      mOutlook.Quit;
                                                    end;//if

                                                    FreeAndNil(mOutlook);
                                                  end;//finally
                                                end// procedure
                                                );
        finally
          mMitarbeiterData.Free;
        end;
      end;//if

      mPI_Ulfd_List.Add(mPI_Ulfd);
      SelectQuery.Next;
    end;//while
  finally
    mPI_Ulfd_List.Free;
  end;
end;

function TPbVersandDB.Genehmigt(aPbNr: int64; aKorrekturNr: Integer): Boolean;
begin
  fPbVerlaufQuery.Close;
  fPbVerlaufQuery.Parameters.ParamByname('PbNr').Value := aPbNr;
  fPbVerlaufQuery.Parameters.ParamByname('PbKorrNr').Value := aKorrekturNr;
  fPbVerlaufQuery.Open;
  result := Trim(fPbVerlaufQuery.FieldByName('Genehmigt_Dat').AsString) <> '';
  fPbVerlaufQuery.Close;
end;

{{
Falls der PB-Versand-Datensatz nicht vorhanden ist, legt die Routine einen neuen an und gibt dessen DB-ID zurück
Falls der PB-Versand-Datensatz  vorhanden ist, ändert die Routine dessen Daten.
}
function TPbVersandDB.IU_Versand(const aPB: string; aPI: Int64; aKundeNr: Integer; aStatus: TPbVersandStatus; aAnalyse, aMitarbeiterNr: Integer; const aDatei, aFileTimeStamp: string; aUlfd: Integer; aFormularTyp: TFormularTyp; aID: Integer = 0): Integer;
begin
  // Wenn "aID" 0 ist, wird von der Stored-Procedure ein neuer Datensatz angelegt.
  fIU_Proc.Parameters.ParamByName('@ID').value := aID;
  fIU_Proc.Parameters.ParamByName('@KundeNr').value := aKundeNr;
  fIU_Proc.Parameters.ParamByName('@PB').value := aPB;
  fIU_Proc.Parameters.ParamByName('@PI').value := aPI;
  fIU_Proc.Parameters.ParamByName('@AnalyseNr').value := aAnalyse;
  fIU_Proc.Parameters.ParamByName('@Status').value := Integer(aStatus);
  fIU_Proc.Parameters.ParamByName('@MitarbeiterNr').value := aMitArbeiterNr;
  TDataDB.StaticSetStringProcPara(fIU_Proc.Parameters.ParamByName('@Dateiname'),aDatei);
  fIU_Proc.Parameters.ParamByName('@FileTimeStamp').value := aFileTimeStamp;
  fIU_Proc.Parameters.ParamByName('@Ulfd').value := aUlfd;
  fIU_Proc.Parameters.ParamByName('@FormularTyp').value := Integer(aFormularTyp);

  if (Trim(aDatei)<> '')
  then TDataDB.StaticSetStringProcPara(fIU_Proc.Parameters.ParamByName('@DateiPfad'), ExpandUNCFileName(IncludeTrailingPathDelimiter(TPath.GetDirectoryName(aDatei))))
  else TDataDB.StaticSetStringProcPara(fIU_Proc.Parameters.ParamByName('@DateiPfad'),aDatei);

//  fIU_Proc.Parameters.ParamByName('@NurDatei').value := Copy(TPath.GetFileName(aDatei),1,80);
  TDataDB.StaticSetStringProcPara(fIU_Proc.Parameters.ParamByName('@NurDatei'), TPath.GetFileName(aDatei));
  fIU_Proc.Parameters.ParamByName('@ReturnID').Value := null;
  fIU_Proc.ExecProc;
  result := fIU_Proc.Parameters.ParamByName('@ReturnID').Value;
end;

function TPbVersandDB.LadeDaten(aQuery: TADOQuery; aID: Integer; aMitarbeiterNr: Array of Integer; aPbVersandStatus: array of TPbVersandStatus; aLockType: TADOLockType; const aPbNr, aNurDatei: string; aFileTimeStamp: TDatetime; aKundeNr: Integer; aPI: int64; aUlfd, aAnalyseNr: Integer; aFormularTyp: TFormularTyp): Boolean;
var
  mPara : TParameter;
  I: Integer;
  s : string;
begin
  result := false;
  aQuery.DisableControls;
  try
    aQuery.Close;
    try
      aQuery.LockType := aLockType;
      if(aLockType = TADOLockType.ltBatchOptimistic)
      then aQuery.CursorType := ctStatic
      else aQuery.CursorType := TCursorType.ctStatic;

      aQuery.Sql.Clear;
      PrepSelectSql;
      aQuery.Sql.AddStrings(fSelectSql);
      aQuery.Sql.AddStrings(fWhereSql);
      aQuery.Prepared := true;

      mPara := aQuery.Parameters.FindParam('ID');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aID;
      end;

      mPara := aQuery.Parameters.FindParam('PI');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftLargeInt;
        mPara.Value := aPI;
      end;

      mPara := aQuery.Parameters.FindParam('ULfd');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aUlfd;
      end;

      mPara := aQuery.Parameters.FindParam('AnalyseNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aAnalyseNr;
      end;

      mPara := aQuery.Parameters.FindParam('PB');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aPbNr;
      end;

      for I := 0 to Length(aPbVersandStatus)-1
      do begin
        mPara := aQuery.Parameters.FindParam('Status' + IntToStr(i));
        if (mPara <> nil)
        then begin
          mPara.Direction := TParameterDirection.pdInput;
          mPara.DataType := TFieldType.ftInteger;
          mPara.Value := Integer(aPbVersandStatus[i]);
        end;
      end;//for

      mPara := aQuery.Parameters.FindParam('NurDatei');
      if (mPara <> nil)
      then begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftString;
        mPara.Value := aNurDatei;
      end;

      mPara := aQuery.Parameters.FindParam('FileTimeStamp');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftDateTime;
        mPara.Value := aFileTimeStamp;
      end;

      for I := 0 to Length(aMitarbeiterNr)-1 do begin
        mPara := aQuery.Parameters.FindParam('MitarbeiterNr' + IntToStr(i));
        if (mPara <> nil) then
        begin
          mPara.Direction := TParameterDirection.pdInput;
          mPara.DataType := TFieldType.ftInteger;
          mPara.Value := aMitarbeiterNr[i];
        end;
      end;//for

      mPara := aQuery.Parameters.FindParam('KundeNr');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aKundeNr;
      end;

      mPara := aQuery.Parameters.FindParam('FormularTyp');
      if (mPara <> nil) then
      begin
        mPara.Direction := TParameterDirection.pdInput;
        mPara.DataType := TFieldType.ftInteger;
        mPara.Value := aFormularTyp;
      end;

//      LadisSaveToFile(aQuery.SQL);
      aQuery.Open;
      result := aQuery.Active;
    except
      on E : SysUtils.Exception
      do raise SysUtils.Exception.CreateFmt('TPbVersandDB.LadeDaten'+#13#10+'%s',[E.Message]);
    end;
  finally
    aQuery.EnableControls;
  end;
end;

function TPbVersandDB.LadeMitarbeiter(aPbVersandStatus: array of TPbVersandStatus): Boolean;
var
  I: Integer;
  mPara : TParameter;
  s : string;
begin
  fMitarbeitQuery.Close;
  fMitarbeitQuery.SQL.Clear;
  fMitarbeitQuery.SQL.AddStrings(fMitarbeiterSelectSql);
  fMitarbeiterWhereSql.Clear;
  PrepVersandStatusWhereSql(fMitarbeiterWhereSql,aPbVersandStatus);
  fMitarbeitQuery.SQL.AddStrings(fMitarbeiterWhereSql);
  fMitarbeitQuery.SQL.Add('group by Nachname, Vorname, Nummer');
  fMitarbeitQuery.Prepared := true;

  for I := 0 to Length(aPbVersandStatus)-1 do begin
    mPara := fMitarbeitQuery.Parameters.FindParam('Status' + IntToStr(i));
    if (mPara <> nil) then
    begin
      mPara.Direction := TParameterDirection.pdInput;
      mPara.DataType := TFieldType.ftInteger;
      mPara.Value := aPbVersandStatus[i];
    end;
  end;//for

  fMitarbeitQuery.Open;
end;

function TPbVersandDB.LadeVersandDaten(aPI: LongWord; aMitarbeiterNr: Array of Integer; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql();
  PrepMitarbeiterNrWhereSql(aMitarbeiterNr);
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0, // ID
                      aMitarbeiterNr,
                      [], // aPbVersandStatus
                      TADOLockType.ltOptimistic,
                      '', // PbNR
                      '', // NurDatei
                      0, // FileTimeStamp
                      0, // KundNr
                      aPI,
                      0, // aUlfd
                      0, // aAnalyseNr
                      TFormularTyp.ftUnbestimmt
                      );
end;

function TPbVersandDB.LadeVersandDaten(const aPbNr: string; aKundeNr: Integer; aStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aFormularTyp: TFormularTyp; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepPbWhereSql();
  PrepStatusWhereSql(aStatus);
  PrepMitarbeiterNrWhereSql(aMitarbeiterNr);
  PrepKundeNrWhereSql();
  PrepFormularTypWhereSql();
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0,
                      aMitarbeiterNr,
                      aStatus,
                      TADOLockType.ltOptimistic,
                      aPbNr,
                      '', // NurDatei
                      0, // FileTimeStamp
                      aKundeNr,
                      0, // PI
                      0, // aUlfd
                      0, // aAnalyseNr
                      aFormularTyp
                      );
end;

function TPbVersandDB.LadeVersandDaten(const aPbNr: string; aStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepPbWhereSql();
  PrepStatusWhereSql(aStatus);
  PrepMitarbeiterNrWhereSql(aMitarbeiterNr);
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0, // ID
                      aMitarbeiterNr,
                      aStatus,
                      TADOLockType.ltOptimistic,
                      aPbNr,
                      '', // NurDatei
                      0, // FileTimeStamp
                      0, // KundeNr
                      0, // PI
                      0, // aUlfd
                      0,  // aAnalyseNr
                      TFormularTyp.ftUnbestimmt
                      );
end;

{{
Lädt alle Versand-Daten mit den Status aus dem Array „aPbVersandStatus“, „aPI“ und „ulfd“.
}
function TPbVersandDB.LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aPI: int64; aUlfd: Integer; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdWhereSql;
  PrepStatusWhereSql(aPbVersandStatus);
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0, // ID
                      [], // aMitarbeiterNr
                      aPbVersandStatus,
                      TADOLockType.ltOptimistic,
                      '', // PbNr
                      '', // NurDatei
                      0, // FileTimeStamp
                      0, // KundeNr,
                      aPI,
                      aUlfd,
                      0, // AnalyseNr,
                      TFormularTyp.ftUnbestimmt // Dummy
                      );
end;

function TPbVersandDB.LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; const aNurDatei: string; aMitarbeiterNr: Integer; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepStatusWhereSql(aPbVersandStatus);
  PrepMitarbeiterNrWhereSql(aMitarbeiterNr);
  PrepNurDateiWhereSql();
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0, // ID
                      TArray<Integer>.Create(aMitarbeiterNr) ,
                      aPbVersandStatus,
                      TADOLockType.ltOptimistic,
                      '', // PbNr
                      aNurDatei,
                      0, // FileTimeStamp
                      0, // KundeNr
                      0, // PI
                      0, // aUlfd
                      0,  // aAnalyseNr
                      TFormularTyp.ftUnbestimmt
                      );
end;

function TPbVersandDB.LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; const aNurDatei: string; aFileTimeStamp: TDatetime; aMitarbeiterNr: Integer; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepNurDateiWhereSql();
  PrepFileTimeStampWhereSql();
  PrepStatusWhereSql(aPbVersandStatus);
  PrepMitarbeiterNrWhereSql(aMitarbeiterNr);
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0, // ID
                      TArray<Integer>.Create(aMitarbeiterNr) ,
                      aPbVersandStatus,
                      TADOLockType.ltOptimistic,
                      '', // PbNr
                      aNurDatei,
                      aFileTimeStamp,
                      0, // KundeNr
                      0, // PI
                      0, // aUlfd
                      0,  // aAnalyseNr
                      TFormularTyp.ftUnbestimmt
                      );
end;

function TPbVersandDB.LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aPI: int64; aUlfd, aAnalyseNr, aKundeNr: Integer; aFormularTyp: TFormularTyp; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdWhereSql;
  PrepAnalyseNrWhereSql;
  PrepKundeNrWhereSql;
  PrepMitarbeiterNrWhereSql(aMitarbeiterNr);
  PrepFormularTypWhereSql;
  PrepStatusWhereSql(aPbVersandStatus);
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0, // ID
                      aMitarbeiterNr,
                      aPbVersandStatus,
                      TADOLockType.ltOptimistic,
                      '', // PbNr
                      '', // NurDatei
                      0, // FileTimeStamp
                      aKundeNr,
                      aPI,
                      aUlfd,
                      aAnalyseNr,
                      aFormularTyp
                      );
end;

function TPbVersandDB.LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aMitarbeiterNr: Array of Integer; aPI: int64; aUlfd: Integer; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepPI_WhereSql;
  PrepUlfdWhereSql;
  PrepMitarbeiterNrWhereSql(aMitarbeiterNr);
  PrepStatusWhereSql(aPbVersandStatus);
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0, // ID
                      aMitarbeiterNr,
                      aPbVersandStatus,
                      TADOLockType.ltOptimistic,
                      '', // PbNr
                      '', // NurDatei
                      0, // FileTimeStamp
                      0, // KundeNr,
                      aPI,
                      aUlfd,
                      0, // AnalyseNr,
                      TFormularTyp.ftUnbestimmt // Dummy
                      );
end;

function TPbVersandDB.LadeVersandDaten(aPbVersandStatus: array of TPbVersandStatus; aLockType: TADOLockType; aMitarbeiterNr: Array of Integer; aQuery: TADOQuery = nil): Boolean;
begin
  fWhereSql.Clear;
  PrepStatusWhereSql(aPbVersandStatus);
  PrepMitarbeiterNrWhereSql(aMitarbeiterNr);
  if not Assigned(aQuery )
  then aQuery := fSelectQuery;
  result := LadeDaten(aQuery,
                      0, // PI
                      aMitarbeiterNr,
                      aPbVersandStatus,
                      aLockType,
                      '', // PbNr
                      '', // NurDatei
                      0, // FileTimeStamp
                      0,  // KundeNr
                      0, // PI
                      0, // Ulfd
                      0,  // AnalyseNr
                      TFormularTyp.ftUnbestimmt
                      );
end;

procedure TPbVersandDB.PrepAnalyseNrWhereSql;
begin
  fWhereSql.Add('and V.AnalyseNr = :AnalyseNr');
end;

procedure TPbVersandDB.PrepFileTimeStampWhereSql;
begin
  fWhereSql.Add('and V.FileTimeStamp = :FileTimeStamp');
end;

procedure TPbVersandDB.PrepFormularTypWhereSql;
begin
  fWhereSql.Add('and V.FormularTyp = :FormularTyp');
end;

procedure TPbVersandDB.PrepIdWhereSql;
begin
  fWhereSql.Add('and V.ID = :ID');
end;

procedure TPbVersandDB.PrepKundeNrWhereSql;
begin
  fWhereSql.Add('and V.KundeNr = :KundeNr');
end;

procedure TPbVersandDB.PrepMitarbeiterNrWhereSql(aMitarbeiterNr: Array of Integer);
var
  I: Integer;
  s : string;
begin
  if(Length(aMitarbeiterNr) <= 0)
  then exit;

  s := '';
  for I := 0 to Length(aMitarbeiterNr)-1 do begin
    s := s + ':MitarbeiterNr' + IntToStr(i);
    if(i < Length(aMitarbeiterNr)-1)then
      s := s + ',';
  end;
  fWhereSql.Add('and V.MitarbeiterNr in ('+s+')');
end;

procedure TPbVersandDB.PrepNurDateiWhereSql;
begin
  fWhereSql.Add('and V.NurDatei= :NurDatei');
end;

procedure TPbVersandDB.PrepPbWhereSql;
begin
  fWhereSql.Add('and V.PB = :PB');
end;

procedure TPbVersandDB.PrepPI_WhereSql;
begin
  fWhereSql.Add('and V.PI = :PI');
end;

procedure TPbVersandDB.PrepSelectSql;
begin
  fSelectSql.Clear;
  fSelectSql.Add('SELECT');
  fSelectSql.Add(' V.KundeNr');
  fSelectSql.Add(',K.Firma KundeName');
  fSelectSql.Add(',V.PB');
  fSelectSql.Add(',V.PI');
  fSelectSql.Add(',V.AnalyseNr');
  fSelectSql.Add(',A.Oberbegriff AnalyseName');
  fSelectSql.Add(',V.Status');
  fSelectSql.Add(',V.MitarbeiterNr');
  fSelectSql.Add(',Zugriff.Vorname');
  fSelectSql.Add(',Zugriff.Nachname');
  fSelectSql.Add(',V.ID');
  fSelectSql.Add(',V.Dateiname');
  fSelectSql.Add(',V.FileTimeStamp');
  fSelectSql.Add(',V.DateiPfad');
  fSelectSql.Add(',V.NurDatei');
  fSelectSql.Add(',V.KomplettDatei');
  fSelectSql.Add(',V.Ulfd');
  fSelectSql.Add(',V.FormularTyp');
  fSelectSql.Add(',V.AngelegtAm');
  fSelectSql.Add('FROM PbVersand_V V');
  fSelectSql.Add('join Zugriff on Zugriff.Nummer = V.MitarbeiterNr');
  fSelectSql.Add('left join Kunden K on K.Nummer = V.KundeNr');
  fSelectSql.Add('left join Defana A on A.Nummer = V.AnalyseNr');
  fSelectSql.Add('where 1=1');
// LadisSaveToFile(fSelectSql);
end;

procedure TPbVersandDB.PrepStatusWhereSql(aStatus: array of TPbVersandStatus);
var
  I: Integer;
  s : string;
begin
  s := '';
  for I := 0 to Length(aStatus)-1 do begin
    s := s + ':Status' + IntToStr(i);
    if(i < Length(aStatus)-1)then
      s := s + ',';
  end;
  fWhereSql.Add('and V.Status in ('+s+')');
end;

procedure TPbVersandDB.PrepUlfdWhereSql;
begin
  fWhereSql.Add('and V.ULfd = :ULfd');
end;

procedure TPbVersandDB.PrepVersandStatusWhereSql(aWhereSql: TStringList; aPbVersandStatus: array of TPbVersandStatus);
var
  I: Integer;
  s : string;
begin
  if(Length(aPbVersandStatus) <= 0)
  then exit;

  s := '';
  for I := 0 to Length(aPbVersandStatus)-1 do begin
    s := s + ':Status' + IntToStr(i);
    if(i < Length(aPbVersandStatus)-1)then
      s := s + ',';
  end;
  aWhereSql.Add('and V.Status in ('+s+')');
end;

procedure TPbVersandDB.SelectSqlBeforePost(aDataset: TDataset);
begin
  raise SysUtils.Exception.Create('SelectSqlBeforePost');
end;

class procedure TPbVersandDB.StaticDeleteDbEntry(aConnection: TAdoConnection; aPI: Int64; aUlfd, aAnalyseNr: Integer);
var
 mPbVersandDB : TPbVersandDB;
begin
  mPbVersandDB := TPbVersandDB.Create(aConnection);
  try
    mPbVersandDB.DeleteDbEntry(aPI, aUlfd, aAnalyseNr);
  finally
    mPbVersandDB.Free;
  end;
end;

class procedure TPbVersandDB.StaticDeleteFormularTyp(aConnection: TAdoConnection; aPI: Int64; aUlfd: Integer; aFormularTyp: TFormularTyp; aMitarbeiterNr: Integer; aDateiListe: TStringList; aNotReturnFiles: array of TFormularTyp);
var
  mPbVersandDB : TPbVersandDB;
begin
  mPbVersandDB := TPbVersandDB.Create(aConnection);
  try
    mPbVersandDB.DeleteFormularTyp(aPI, aUlfd, aFormularTyp, aMitarbeiterNr, aDateiListe, aNotReturnFiles);
  finally
    mPbVersandDB.Free;
  end;
end;

class function TPbVersandDB.StaticEqualFileTimestamp(aConnection: TAdoConnection; const aNurDatei: string; aPbVersandStatus: array of TPbVersandStatus; aFileTimeStamp: TDatetime; aMitarbeiterNr: Integer): Boolean;
var
  mPbVersandDB: TPbVersandDB;
begin
  mPbVersandDB := TPbVersandDB.Create(aConnection);
  try
    result := mPbVersandDB.LadeVersandDaten(aPbVersandStatus,aNurDatei,aFileTimeStamp, aMitarbeiterNr) and not mPbVersandDB.SelectQuery.IsEmpty;
  finally
    mPbVersandDB.Free;
  end;
end;

{{
Laedt den Datensatz entsprechend dem Parameter „aDatei“
aus der DB und prueft, ob der Kunde darin dem Kunden
aus dem Parameter „aKunde“ entspricht
}
class function TPbVersandDB.StaticEqualKundeNr(aConnection: TAdoConnection; const aNurDatei: string; aPbVersandStatus: array of TPbVersandStatus; aMitarbeiterNr, aKundeNr: Integer): Boolean;
var
  mPbVersandDB: TPbVersandDB;
begin
  mPbVersandDB := TPbVersandDB.Create(aConnection);
  try
    result := mPbVersandDB.LadeVersandDaten(aPbVersandStatus,aNurDatei, aMitarbeiterNr)
              and not mPbVersandDB.SelectQuery.IsEmpty
              and (mPbVersandDB.SelectQuery.FieldByName('KundeNr').AsInteger = aKundeNr);
  finally
    mPbVersandDB.Free;
  end;
end;

{{
Falls der PB-Versand-Datensatz nicht vorhanden ist, legt die Routine einen neuen an und gibt dessen DB-ID zurück
Falls der PB-Versand-Datensatz  vorhanden ist, ändert die Routine dessen Daten.
}
class function TPbVersandDB.StaticIU_Versand(aConnection: TAdoConnection; const aPB: string; aPI: Int64; aKundeNr: Integer; aStatus: TPbVersandStatus; aAnalyse, aMitarbeiterNr: Integer; const aDatei, aFileTimeStamp: string; aUlfd: Integer; aFormularTyp: TFormularTyp; aID: Integer = 0): Integer;
var
  mPbVersandDB : TPbVersandDB;
begin
  mPbVersandDB := TPbVersandDB.Create(aConnection);
  try
    result := mPbVersandDB.IU_Versand(aPB,
                                      aPI,
                                      aKundeNr,
                                      aStatus,
                                      aAnalyse,
                                      aMitarbeiterNr,
                                      aDatei,
                                      aFileTimeStamp,
                                      aUlfd,
                                      aFormularTyp,
                                      aID);
  finally
    mPbVersandDB.Free;
  end;
end;

class procedure TPbVersandDB.StaticUpdateVersand(aConnection: TAdoConnection; const aPB: string; aStatus: TPbVersandStatus; aKundeNr: Integer);
var
  mPbVersandDB: TPbVersandDB;
begin
  mPbVersandDB := TPbVersandDB.Create(aConnection);
  try
    mPbVersandDB.UpdateVersand(aPB,aStatus, aKundeNr);
  finally
    mPbVersandDB.Free;
  end;
end;

procedure TPbVersandDB.UpdateVersand(const aPB: string; aStatus: TPbVersandStatus; aKundeNr: Integer);
begin
  fUpdateStatusProc.Parameters.ParamByName('@ID').Value := 0;
  fUpdateStatusProc.Parameters.ParamByName('@PB').Value := Trim(aPB);
  fUpdateStatusProc.Parameters.ParamByName('@KundeNr').Value := aKundeNr;
  fUpdateStatusProc.Parameters.ParamByName('@Status').Value := Integer(aStatus);
  fUpdateStatusProc.ExecProc;
end;

procedure TPbVersandDB.UpdateVersandStatus(aID: Integer; aStatus: TPbVersandStatus);
begin
  fUpdateStatusProc.Parameters.ParamByName('@ID').Value := aID;
  fUpdateStatusProc.Parameters.ParamByName('@PB').Value := '';
  fUpdateStatusProc.Parameters.ParamByName('@Status').Value := Integer(aStatus);
  fUpdateStatusProc.ExecProc;
end;

procedure TPbVersandDB.UpdateVersandStatus(const aNurDatei: string; aStatus: TPbVersandStatus);
begin
  TDataDB.StaticSetStringProcPara(fUpdateStatusProc.Parameters.ParamByName('@NurDatei'),Trim(aNurDatei));
  fUpdateStatusProc.Parameters.ParamByName('@Status').Value := Integer(aStatus);
  fUpdateStatusProc.ExecProc;
end;

end.
