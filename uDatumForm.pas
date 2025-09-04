unit uDatumForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Buttons, JvExControls, JvCalendar, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel;

type
  TDatumForm = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    Calendar: TJvMonthCalendar2;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    procedure CalendarSelect(Sender: TObject; StartDate, EndDate: TDateTime);
    procedure FormCreate(Sender: TObject);
  private
    fSelectedDate: TDateTime;
  public
    class function StaticSelectDatum(var aDatum: TDateTime; aLeft, aTop: Integer; const aCaption: string = ''): Boolean; static;
    class function StaticSelectDatumScreenCenter(var aDatum: TDateTime; const aCaption: string = ''): Boolean; static;
    property SelectedDate: TDateTime read fSelectedDate;
  end;

implementation

{
************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TDatumForm **************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
procedure TDatumForm.CalendarSelect(Sender: TObject; StartDate, EndDate: TDateTime);
begin
  fSelectedDate := StartDate;
end;

procedure TDatumForm.FormCreate(Sender: TObject);
begin
  Calendar.Today := now;
end;

class function TDatumForm.StaticSelectDatum(var aDatum: TDateTime; aLeft, aTop: Integer; const aCaption: string = ''): Boolean;
var
  mDatumForm: TDatumForm;
begin
  result := false;
  mDatumForm := TDatumForm.Create(nil);
  try
    if (aCaption <> '')
    then mDatumForm.Caption := aCaption;

    if (mDatumForm.Width + aLeft > Screen.Width)
    then mDatumForm.Left := aLeft - mDatumForm.Width
    else mDatumForm.Left := aLeft;

    if (mDatumForm.Height + aTop > Screen.Height)
    then mDatumForm.Top := aTop - mDatumForm.Height
    else mDatumForm.Top := aTop;

    if (aDatum > 0)
    then mDatumForm.Calendar.DateFirst := aDatum
    else mDatumForm.Calendar.DateFirst := now;

    if (mDatumForm.ShowModal = mrOk)
    then begin
      result := true;
      aDatum := mDatumForm.SelectedDate;
    end;
  finally
    mDatumForm.Free;
  end;
end;

class function TDatumForm.StaticSelectDatumScreenCenter(var aDatum: TDateTime; const aCaption: string = ''): Boolean;
var
  mDatumForm: TDatumForm;
begin
  result := false;
  mDatumForm := TDatumForm.Create(nil);
  try
    if (aCaption <> '')
    then mDatumForm.Caption := aCaption;

    mDatumForm.Left := (Screen.Width - mDatumForm.Width) div 2;
    mDatumForm.Top:= (Screen.Height - mDatumForm.Height) div 2;

    if (aDatum > 0)
    then mDatumForm.Calendar.DateFirst := aDatum
    else mDatumForm.Calendar.DateFirst := now;

    mDatumForm.CalendarSelect(nil,
                              aDatum,// Start
                              aDatum // Ende
                              );
    if (mDatumForm.ShowModal = mrOk)
    then begin
      result := true;
      aDatum := mDatumForm.SelectedDate;
    end;
  finally
    mDatumForm.Free;
  end;
end;

{$R *.dfm}

end.



