unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, JvExStdCtrls, JvMemo, JvExExtCtrls, JvExtComponent, JvPanel;

type
  TSQL_Action = (acSelect,
                 acInsert,
                 acDelphi_Parameter,
                 acSP_Update,
                 acSP_Parameter);
  TBuildFn = reference to function(const aText: string):string;

  TForm1 = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvPanel3: TJvPanel;
    JvPanel4: TJvPanel;
    Input: TJvMemo;
    Output: TJvMemo;
    Button1: TButton;
    RadioGroup1: TRadioGroup;
    edVorgabe: TEdit;
    procedure Button1Click(Sender: TObject);
  private
    { Private-Deklarationen }
   procedure DoSelect;
   procedure DoUpdate;
   procedure DoSP_Body;
   procedure DoSP_Parameter;
   procedure DoInsert;
   procedure Execute(aBuildFn: TBuildFn);
   procedure DoFirstOutputline;
  public
    { Public-Deklarationen }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

uses JclStrings;

procedure TForm1.Button1Click(Sender: TObject);
begin
  case TSQL_Action(RadioGroup1.ItemIndex) of
    acSelect: DoSelect;
    acInsert: DoInsert;
    acSP_Update: DoUpdate;
    acDelphi_Parameter: DoSP_Body;
    acSP_Parameter: DoSP_Parameter;
  end;
end;



procedure TForm1.DoInsert;
var
  mInsertText: TStringlist;
begin
  mInsertText:= TStringlist.Create;
  try
    // Feldnamen
    Execute(function(const aText: string):string
            begin
              result := Trim(aText);

              if (result = '')
              then exit;

              result := StringReplace(result,',<','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,'<','',[rfReplaceAll, rfIgnoreCase]);
              result := StrBefore(',',result);
              result := StringReplace(result,'>','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,',','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,'(','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,')','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,'[','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,']','',[rfReplaceAll, rfIgnoreCase]);
              result := ',' + result;
            end
           );

    DoFirstOutputline;
    mInsertText.AddStrings(Output.Lines);
    mInsertText.Insert(0,'insert into ' + Trim(edVorgabe.Text) + ' (');
    mInsertText.Add(')values(');
    // Jetzt die Values
    Execute(function(const aText: string):string
            begin
              result := Trim(aText);

              if (result = '')
              then exit;

              result := StringReplace(result,',<','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,'<','',[rfReplaceAll, rfIgnoreCase]);
              result := StrBefore(',',result);
              result := StringReplace(result,'>','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,',','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,'(','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,')','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,'[','',[rfReplaceAll, rfIgnoreCase]);
              result := StringReplace(result,']','',[rfReplaceAll, rfIgnoreCase]);
              result := ',@' + result;
            end
           );

    DoFirstOutputline;
    mInsertText.AddStrings(Output.Lines);
    Output.Lines.Clear;
    Output.Lines.AddStrings(mInsertText);
    Output.Lines.Add(')');
  finally
    mInsertText.Free;
  end;
end;

procedure TForm1.DoFirstOutputline;
var
  s: string;
begin
   if(Output.Lines.Count > 0)
   then begin
     s := Output.Lines[0];

     if(Trim(s) <> '')
     then Delete(s,1,1);

     Output.Lines[0] := s;
   end;
end;

procedure TForm1.DoSelect;
var
  I: Integer;
begin
  Execute(function(const aText: string):string
          begin
            result := Format('  mSQL.Add('',%s.%s'');',[edVorgabe.Text,aText]);
          end
         );

  if(Output.Lines.Count > 0)
  then begin
    Output.Lines.Delete(0);
    Output.Lines.Insert(0,'mSQL := TStringlist.Create;');
    Output.Lines.Insert(1,'try');
    Output.Lines.Insert(2,'  mSql.Add(''select'');');
    for I := 0 to Input.Lines.Count-1 do
    begin
      if(Trim(Input.Lines[i]) <> '')
      then begin
        Output.Lines.Insert(3,Format('  mSQL.Add(''%s.%s'');',[edVorgabe.Text,Trim(Input.Lines[1])]));
        break;
      end;
    end;

    Output.Lines.Add(Format('  mSQL.Add(''from %s'');',[edVorgabe.Text]));
    Output.Lines.Add('  mSQL.Add(''where 1=1'');');
    Output.Lines.Add('finally');
    Output.Lines.Add('  mSQL.Free');
    Output.Lines.Add('end;');
  end;
end;

procedure TForm1.DoSP_Body;
begin
  Execute(function(const aText: string):string
          begin
            //prcD_WIP.Parameters.ParamByName('@PI').Value := aPI;
            result := Format('%s.Parameters.ParamByName(''@%s'').Value := a%s;',[edVorgabe.Text,aText,aText]);
          end
         );

  if(Output.Lines.Count > 0)
  then begin
    Output.Lines.Insert(0,Format('%s.Parameters.Refresh;',[edVorgabe.Text]));
  end;
end;

procedure TForm1.DoSP_Parameter;
begin
  Execute(function(const aText: string):string
          begin
            result := Trim(aText);

            if(Trim(result) = '')
            then exit;

            result := StringReplace(result,'<','@',[rfReplaceAll, rfIgnoreCase]);
            result := StringReplace(result,'>','',[rfReplaceAll, rfIgnoreCase]);
            result := StringReplace(result,',','',[rfReplaceAll, rfIgnoreCase]);
            result := Trim(result);

            if(result[1] <> '@')
            then result := '@' + result;

            if (Trim(edVorgabe.Text) <> '')
            then result := result + ' = ' + Trim(edVorgabe.Text);

            result := ',' + result;
          end
         );

   DoFirstOutputline;
end;

procedure TForm1.DoUpdate;
begin
  Execute(function(const aText: string):string
          begin
            result := Format('%s = case when @%s is null then %s else @%s end',[aText,aText,aText,aText]);

            if(Output.Lines.Count > 0)
            then result := ',' + result;
          end
         );

  if(Output.Lines.Count > 0)
  then begin
    Output.Lines.Insert(0,'update '+ edVorgabe.Text +' set');
    Output.Lines.Add('where ID = @ID');
  end;
end;

procedure TForm1.Execute(aBuildFn: TBuildFn);
var
  I: Integer;
  s : string;
begin
  Output.Lines.Clear;

  for I := 0 to Input.Lines.Count-1 do
  begin
    s := Trim(Input.Lines[i]);

    if(s= '')
    then Continue;

    Output.Lines.Add(aBuildFn(s));
  end;//
end;

end.
