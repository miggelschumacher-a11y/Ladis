//KAF 28.05.2015 Create text file in a folder 'KUNDEN_BEMERK' in write default string from a file 'KUNDEN_BEMERK\default_header.txt'.
//KAF 08.07.2015 Open text file from a folder 'KUNDEN_BEMERK' by TBemerkungTextForm.
//KAF 10.07.2015 Is exist Bemerkung file

unit Bemerkung;

interface

uses
  Windows, Messages,
  SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, Buttons, Grids, DirOutln, Menus,
  Typen, NetzIO,Sonstig,Calls,NeuFrage,DruFrage, CheckLst,
  ShellAPI;

  function IsExistBemerkungFile(Data : ProbenType) : boolean; //KAF 10.07.2015
  function BemerkungFileOpen(Data : ProbenType; create: boolean) : string;
  procedure BemerkungFileSave(Data : ProbenType; text : String);
  //procedure BemerkungFile(Data : ProbenType; create: boolean);


  implementation

  function IsExistBemerkungFile(Data : ProbenType) : boolean; //KAF 10.07.2015
  var
    str : String;
    FolderName, FileName, DefaultHeader : String;
    tf: TextFile;
    f : TStringList;
  begin
    Result:=false;

    if Data.KundenNummer0 <= 0 then exit;

    str := '00000000' + IntToStr(Data.KundenNummer0);
    FolderName := NormDirVz + 'KUNDEN_BEMERK\' + Copy(str, Length(str) - 7, 8);
    FileName := FolderName + '\' + cxPI + GetPiKey(Data.PiDat,Data.PiLfd) + '.txt';

    if FileExist(FileName) then Result:=true;
  end;

  //KAF 08.07.2015
  function BemerkungFileOpen(Data : ProbenType; create : boolean) : string;
  var
    str : String;
    FolderName, FileName, DefaultHeader : String;
    tf: TextFile;
    f : TStringList;
  begin

    Result:='';

    if Data.KundenNummer0 <= 0 then exit;

    str := '00000000' + IntToStr(Data.KundenNummer0);
    FolderName := NormDirVz + 'KUNDEN_BEMERK\' + Copy(str, Length(str) - 7, 8);
    FileName := FolderName + '\' + cxPI + GetPiKey(Data.PiDat,Data.PiLfd) + '.txt';

    str := '';
    // Get default header.
//    str := NormDirVz + 'KUNDEN_BEMERK\default_header.txt';
//    if FileExist(str) then
//    begin
//      f := TStringList.Create();
//      f.LoadFromFile(str);
//      DefaultHeader := f.Text;
//      f.Free;
//      f.Clear;
//    end;

    if create then
    begin
      if not DirectoryExists(FolderName) then
      begin
        CreateDir(FolderName);
      end;

      if DirectoryExists(FolderName) then
      begin
        if not FileExist(FileName) then
         begin
          AssignFile (tf, FileName);
          Rewrite (tf);
          Write (tf, DefaultHeader);
          {
          WriteLn (tf, '/* ------------------------- */');
          WriteLn (tf, '/*     B E M E R K U N G     */');
          WriteLn (tf, '/* ------------------------- */');
          WriteLn (tf, '');
          WriteLn (tf, '');
          }
          CloseFile (tf);
         end
      end;
    end;

    // Get file content.
    if FileExist(FileName) then
    begin
      f:=TStringList.Create();
      f.LoadFromFile(FileName);
      Result:=f.Text;
      f.Free;
      f.Clear;
    end;
  end;

  //KAF 08.07.2015
  procedure BemerkungFileSave(Data : ProbenType; text : String);
  var
    str : String;
    FolderName, FileName : String;
    tf: TextFile;
  begin

    if Data.KundenNummer0 <= 0 then exit;

    str := '00000000' + IntToStr(Data.KundenNummer0);
    FolderName := NormDirVz + 'KUNDEN_BEMERK\' + Copy(str, Length(str) - 7, 8);
    FileName := FolderName + '\' + cxPI + GetPiKey(Data.PiDat,Data.PiLfd) + '.txt';

    if not DirectoryExists(FolderName) then
    begin
      CreateDir(FolderName);
    end;

    if DirectoryExists(FolderName) then
    begin
      AssignFile (tf, FileName);
      Rewrite (tf);
      Write (tf, text);
      CloseFile (tf);
    end;
  end;

  {
  procedure BemerkungFile(Data : ProbenType; create: boolean);
  var
    str : String;
    FolderName, FileName, DefaultHeader : String;
    tf: TextFile;
    f : TStringList;
  begin
    str := '00000000' + IntToStr(Data.KundenNummer0);
    FolderName := NormDirVz + 'KUNDEN_BEMERK\' + Copy(str, Length(str) - 7, 8);
    FileName := FolderName + '\' + cxPI + GetPiKey(Data.PiDat,Data.PiLfd) + '.txt';

    // Get default header.
    str := NormDirVz + 'KUNDEN_BEMERK\default_header.txt';
    if FileExist(str) then
    begin
      f := TStringList.Create();
      f.LoadFromFile(str);
      DefaultHeader := f.Text;
      f.Free;
      f.Clear;
    end;

    if not DirectoryExists(FolderName) then
    begin
      CreateDir(FolderName);
    end;

    if DirectoryExists(FolderName) then
    begin
      if create then
      begin
        if not FileExist(FileName) then
         begin
          AssignFile (tf, FileName);
          Rewrite (tf);
          Write (tf, DefaultHeader);

          //WriteLn (tf, '/* ------------------------- */');
          //WriteLn (tf, '/*     B E M E R K U N G     */');
          //WriteLn (tf, '/* ------------------------- */');
          //WriteLn (tf, '');
          //WriteLn (tf, '');

          CloseFile (tf);
         end
      end;
    end;

    if FileExist(FileName) then
    begin
      ShellExecute(
      Application.Handle,
      'open',
      'notepad.exe',
      PChar(FileName),
      nil,
      SW_SHOWNORMAL
      );
    end;
  end;
  }

end.
