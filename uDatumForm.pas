unit uDatumForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Buttons, JvExControls, JvCalendar, Vcl.ExtCtrls, JvExExtCtrls, JvExtComponent, JvPanel;

type
  TDatumForm = class(TForm)
    JvPanel1: TJvPanel;
    JvPanel2: TJvPanel;
    JvMonthCalendar21: TJvMonthCalendar2;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    procedure JvMonthCalendar21Select(Sender: TObject; StartDate, EndDate: TDateTime);
  private
    fSelectedDate: TDateTime;
  public
    class function StaticSelectDatum(var aDatum: TDateTime; aLeft, aTop: Integer): Boolean; static;
    property SelectedDate: TDateTime read fSelectedDate;
  end;

implementation

{
**************************************************************************************************************************************************************************************************************************************************** TDatumForm ****************************************************************************************************************************************************************************************************************************************************
}
procedure TDatumForm.JvMonthCalendar21Select(Sender: TObject; StartDate, EndDate: TDateTime);
begin
  fSelectedDate := StartDate;
end;

class function TDatumForm.StaticSelectDatum(var aDatum: TDateTime; aLeft, aTop: Integer): Boolean;
var
  mDatumForm: TDatumForm;
begin
  result := false;
  mDatumForm := TDatumForm.Create(nil);
  try
    if (mDatumForm.Width + aLeft > Screen.Width) then
      mDatumForm.Left := aLeft - mDatumForm.Width
    else
      mDatumForm.Left := aLeft;

    if (mDatumForm.Height + aTop > Screen.Height) then
      mDatumForm.Top := aTop - mDatumForm.Height
    else
      mDatumForm.Top := aTop;

    if (aDatum > 0)
    then mDatumForm.JvMonthCalendar21.DateFirst := aDatum
    else mDatumForm.JvMonthCalendar21.DateFirst := now;

    if (mDatumForm.ShowModal = mrOk) then begin
      result := true;
      aDatum := mDatumForm.SelectedDate;
    end;
  finally
    mDatumForm.Free;
  end;
end;

{$R *.dfm}

end.
