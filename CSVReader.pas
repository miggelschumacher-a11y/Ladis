unit CSVReader;

{
  csvreader version 1.0, 03-23-2008

  ©2008 by TMEDIA cross communication, Johannes Teitge

  Ekkehardstr. 33
  D-78224 Singen, Germany

  Phone:  07737 822 819-0
  Fax:    07737 822 819-20
  E-Mail: info@tmedia.de

}

interface
uses
  windows, sysutils, classes, dialogs,Grids;

type

  TCSVReaderAddValue = procedure(row,col:integer; Fieldname: String; var Value: string; var AddValue:boolean) of object;
  TCSVReaderValueToGrid = procedure(row,col:integer; var Value: string) of object;

  TCSVReader = class(TComponent)
  private
    { Private Declarations }
    fFilename : TFileName;
    fLines : TStringlist;
    fSource : TStringlist;
    fErrors : TStringlist;
    fQuoteDelimiter, fCommaSeparator : Char;
    fAddNumbersColumn : Boolean;
    fGrid :TStringgrid;
    fTrimBlanks : Boolean;
    fAddValue : TCSVReaderAddValue;
    fBeforeCopytoGrid : TCSVReaderValueToGrid;
    fActRow : Integer;
  protected
    { Protected Declarations }
    Procedure ClearLines;
    Procedure Parse;
    function GetFields(Text:String):TStringlist;
    function GetErrorCount:Integer;
    function FieldCol(Fieldname:String):Integer;
    function GetFieldsCount:Integer;
    function GetLinesCount:Integer;
    function GetFieldnames:TStringlist;
  public
    { Public Declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure LoadFromString(Text:String);
    procedure LoadFromFilename(Filename: TFilename);

    property Filename: TFilename read fFilename write fFilename;
    property Errorcount : Integer read GetErrorCount;

    function GetValue(Fieldname:String; Linenumber:Integer):String; overload;
    function GetValue(Fieldnumber:Integer; Linenumber:Integer):String; overload;

    property Fieldscount:integer read GetFieldsCount;
    property Fieldnames:TStringlist read GetFieldnames;
    property Linescount:integer read GetLinesCount;
    procedure CopytoGrid(Grid: TStringgrid);
    procedure Clear;

  published
    property QuoteDelimiter: Char read fQuoteDelimiter write fQuoteDelimiter;
    property CommaSeparator: Char read fCommaSeparator write fCommaSeparator;
    property Grid: TStringgrid read fGrid write fGrid;
    property AddNumbersColumn: Boolean read fAddNumbersColumn write fAddNumbersColumn;
    property TrimBlanks: Boolean read fTrimBlanks write fTrimBlanks;

    property OnAddValue : TCSVReaderAddValue read fAddValue write fAddValue;
    property OnBeforeCopyToGrid : TCSVReaderValueToGrid read fBeforeCopytoGrid write fBeforeCopytoGrid;
  end;

procedure Register;

implementation



{--------------------------------------}
{ Register                             }
{--------------------------------------}
procedure Register;
begin
  RegisterComponents('TMEDIA', [TCSVReader]);
end;

constructor TCSVReader.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  fLines := TStringlist.Create;
  fSource := TStringlist.Create;
  fErrors := TStringlist.Create;
  fTrimBlanks := true;
  fAddNumbersColumn := false;
  fQuoteDelimiter := '"';
  fCommaSeparator := ',';
end;

destructor TCSVReader.Destroy;
begin
  fLines.Free;
  fSource.Free;
  fErrors.Free;
  FFilename := '';
  inherited Destroy;
end;

procedure TCSVReader.LoadFromString(Text:String);
begin
  fSource.Text := Text;
  Parse;  
end;

procedure TCSVReader.LoadFromFilename(Filename: TFilename);
begin
  fSource.LoadFromFile(Filename);
  Parse;
end;

Procedure TCSVReader.ClearLines;
begin
  try
    while fLines.Count > 0 do begin
      if assigned(fLines.Objects[0]) then
        TStringlist(fLines.Objects[0]).free;
      fLines.Delete(0);
    end;
  except
  end;
end;

procedure TCSVReader.Clear;
begin
  fErrors.Clear;
  ClearLines;
  fSource.Clear;
end;

function TCSVReader.GetErrorCount:Integer;
begin
  result := FErrors.count;
end;

Procedure TCSVReader.Parse;
var
  i : integer;
  Fields : TStringlist;
begin
  ClearLines;
  fErrors.Clear;
  for i  := 0 to fsource.Count - 1 do begin
    fActRow := i;
    Fields := GetFields(fsource[i]);
    if assigned(Fields) then begin
      fLines.AddObject('',Fields);
    end
    else begin
      fErrors.Add('Line '+inttostr(i));
    end;
  end;
  if assigned(fGrid) then
    CopytoGrid(fGrid);
end;

function TCSVReader.GetFields(Text:String):TStringlist;
var
  Fields : TStringlist;
  lenS,
  FldLen,
  i,j,x: Integer;
  tmpS, S1,S2,S3,resultS, Fieldname: String;
  EOFChar: Char;
  AddValue : Boolean;
begin
  result := nil;
  if trim(Text) = '' then exit;

  Fields := TStringlist.Create;

  if fTrimBlanks then  // Remove Blanks
    Text := Trim(Text);
  lenS := Length(Text);

  i := 1;
  while (i <= lenS) do begin
    if fTrimBlanks then begin     // Check for Blanks
      while Copy(Text,i,1) = ' ' do
        i := i+1;
    end;

    if Copy(Text,i,1) = fQuoteDelimiter then begin
      EOFChar := fQuoteDelimiter;
      i := i + 1;
    end else
      EOFChar := fCommaSeparator;


    tmpS := Copy(Text,i,MaxInt);
    FldLen := Length(tmpS);

    for x := 1 to FldLen do begin  { Seek end of field }
      S1 := Copy(tmpS,x,2);
      S2 := Copy(tmpS,x,1);
      S3 := Copy(tmpS,x-1,2);

      if (EOFChar=fQuoteDelimiter) then begin // if QuoteDelimiter set
        if (S1=fQuoteDelimiter+fCommaSeparator) and
            ((S3<>fQuoteDelimiter+fQuoteDelimiter)) or
            ((x=FldLen) and (S2=fQuoteDelimiter))
        then begin
          FldLen := x - 1;
          break;
        end;
      end
      else begin
        if (Copy(tmpS,x,1)=fCommaSeparator) then begin
          FldLen := x - 1;
          break;
        end;
      end;

    end;

    resultS := Copy(Text,i,FldLen);

    if (EOFChar = fQuoteDelimiter) then begin
      j := Pos(fQuoteDelimiter+fQuoteDelimiter,resultS);
      while j > 0 do begin
        delete(resultS, j,1);
        j := Pos(fQuoteDelimiter+fQuoteDelimiter,resultS);
      end;
    end;

    // Event if assigned
    AddValue := true;
    if assigned(fAddValue) then begin
      if fActRow>0 then
        Fieldname := self.GetValue(Fields.Count+1,0)
      else
        Fieldname := '';
      fAddValue(fActRow, Fields.Count+1, Fieldname, resultS, AddValue);
    end;

    if AddValue then
      Fields.Add(resultS);
    { Set i to start position of next field (including it's delimiters)}
    i := i + FldLen + 1;
    if ((EOFChar = fQuoteDelimiter) and (Copy(Text,i,1) = fCommaSeparator)) then
      i := i + 1;
  end;
  result := Fields;

end;

function TCSVReader.FieldCol(Fieldname:String):Integer;
Var
  Fields : TStringlist;
  i: Integer;
begin
  result := -1;
  try
    Fields := TStringlist(fLines.Objects[0]);

    for i := 0 to Fields.Count - 1 do begin
      if lowercase(Fieldname) = lowercase(Fields[i]) then begin
        result := i;
        break;
      end;
    end;

  except
    result := -1;
  end;
end;

function TCSVReader.GetFieldsCount:Integer;
Var
  Fields : TStringlist;
begin
  try
    Fields := TStringlist(fLines.Objects[0]);
    result := Fields.Count;
  except
    result := -1;
  end;
end;

function TCSVReader.GetLinesCount:Integer;
begin
  result := fLines.Count;
end;

function TCSVReader.GetValue(Fieldname:String; Linenumber:Integer):String;
var
  Fieldnumber : integer;
begin
  Fieldnumber := FieldCol(Fieldname);
  if Fieldnumber > -1 then
    result := GetValue(Fieldnumber,Linenumber)
  else
    result := '';
end;

function TCSVReader.GetValue(Fieldnumber:Integer; Linenumber:Integer):String;
Var
  Fields : TStringlist;
begin
  try
    Fields := TStringlist(fLines.Objects[Linenumber]);
    result := Fields[Fieldnumber];
  except
    result := '';
  end;
end;

function TCSVReader.GetFieldnames:TStringlist;
var
  Fieldnames : TStringlist;
  i : integer;
begin
  if fLines.Count > 0 then begin
    Fieldnames := TStringlist.Create;
    for i  := 0 to self.Fieldscount - 1 do
      Fieldnames.Add(self.GetValue(i,0));
    result := Fieldnames;
  end
  else
    result := nil;
end;

procedure TCSVReader.CopytoGrid(Grid: TStringgrid);
var
  i,j : Integer;
  ValueS : String;
begin
  Grid.ColCount := Fieldscount;
  Grid.RowCount := Linescount;

  if fAddNumbersColumn then begin
    Grid.ColCount := Grid.ColCount+1;
    Grid.FixedCols := 1
  end
  else
    Grid.FixedCols := 0;


  try
    for i := 0 to Linescount - 1 do begin
      if fAddNumbersColumn then begin
        if i > 0 then
          Grid.Cells[0,i] := inttostr(i);
      end;
      for j := 0 to Fieldscount-1 do begin
        ValueS := GetValue(j,i);
        if fAddNumbersColumn then begin
          if assigned(fBeforeCopytoGrid) then
            fBeforeCopytoGrid(i,j+1, ValueS);
          Grid.Cells[j+1,i] := ValueS
        end
        else begin
          if assigned(fBeforeCopytoGrid) then
            fBeforeCopytoGrid(i,j, ValueS);
          Grid.Cells[j,i] := ValueS;
        end;
      end;
    end;
  except
  end;

end;

end.
