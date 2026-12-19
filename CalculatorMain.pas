unit CalculatorMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  System.Math, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TCalculatorForm = class(TForm)
    pnlDisplay: TPanel;
    edtDisplay: TEdit;
    btnPercent: TPanel;
    btnCE: TPanel;
    btnClear: TPanel;
    btnBackspace: TPanel;
    btnReciprocal: TPanel;
    btnSquare: TPanel;
    btnSqrt: TPanel;
    btnDivide: TPanel;
    btn7: TPanel;
    btn8: TPanel;
    btn9: TPanel;
    btnMultiply: TPanel;
    btn4: TPanel;
    btn5: TPanel;
    btn6: TPanel;
    btnSubtract: TPanel;
    btn1: TPanel;
    btn2: TPanel;
    btn3: TPanel;
    btnAdd: TPanel;
    btnSign: TPanel;
    btn0: TPanel;
    btnDecimal: TPanel;
    btnEquals: TPanel;
    procedure FormCreate(Sender: TObject);
    procedure DigitClick(Sender: TObject);
    procedure OperatorClick(Sender: TObject);
    procedure EqualsClick(Sender: TObject);
    procedure ClearClick(Sender: TObject);
    procedure ClearEntryClick(Sender: TObject);
    procedure BackspaceClick(Sender: TObject);
    procedure DecimalClick(Sender: TObject);
    procedure UnaryClick(Sender: TObject);
  private
    FAccumulator: Double;
    FPendingOperator: Char;
    FStartNewEntry: Boolean;
    FError: Boolean;
    function DisplayValue: Double;
    procedure ShowValue(const AValue: Double);
    procedure SetError(const AMessage: string);
    procedure ResetCalculator;
  end;

var
  CalculatorForm: TCalculatorForm;

implementation

{$R *.dfm}

procedure TCalculatorForm.FormCreate(Sender: TObject);
begin
  ResetCalculator;
end;

procedure TCalculatorForm.ResetCalculator;
begin
  FAccumulator := 0;
  FPendingOperator := #0;
  FStartNewEntry := True;
  FError := False;
  edtDisplay.Text := '0';
end;

function TCalculatorForm.DisplayValue: Double;
var
  S: string;
begin
  S := edtDisplay.Text;
  if not TryStrToFloat(S, Result, TFormatSettings.Invariant) then
    Result := 0;
end;

procedure TCalculatorForm.ShowValue(const AValue: Double);
begin
  if IsNan(AValue) or IsInfinite(AValue) then
  begin
    SetError('Calculation error');
    Exit;
  end;
  edtDisplay.Text := FloatToStr(AValue, TFormatSettings.Invariant);
  FStartNewEntry := True;
end;

procedure TCalculatorForm.SetError(const AMessage: string);
begin
  edtDisplay.Text := AMessage;
  FError := True;
  FStartNewEntry := True;
  FPendingOperator := #0;
end;

procedure TCalculatorForm.DigitClick(Sender: TObject);
var
  Digit: string;
begin
  if FError then
    ResetCalculator;
  Digit := (Sender as TPanel).Caption;
  if FStartNewEntry or (edtDisplay.Text = '0') then
  begin
    edtDisplay.Text := Digit;
    FStartNewEntry := False;
  end
  else if Length(edtDisplay.Text) < 18 then
    edtDisplay.Text := edtDisplay.Text + Digit;
end;

procedure TCalculatorForm.DecimalClick(Sender: TObject);
begin
  if FError then
    ResetCalculator;
  if FStartNewEntry then
  begin
    edtDisplay.Text := '0.';
    FStartNewEntry := False;
  end
  else if Pos('.', edtDisplay.Text) = 0 then
    edtDisplay.Text := edtDisplay.Text + '.';
end;

procedure TCalculatorForm.OperatorClick(Sender: TObject);
var
  Op: Char;
  RightValue, R: Double;
begin
  if FError then Exit;
  Op := (Sender as TPanel).Hint[1];
  if (FPendingOperator <> #0) and not FStartNewEntry then
  begin
    RightValue := DisplayValue;
    case FPendingOperator of
      '+': R := FAccumulator + RightValue;
      '-': R := FAccumulator - RightValue;
      '*': R := FAccumulator * RightValue;
      '/':
        begin
          if RightValue = 0 then
          begin
            SetError('Cannot divide by zero');
            Exit;
          end;
          R := FAccumulator / RightValue;
        end;
    else
      R := RightValue;
    end;
    ShowValue(R);
  end;
  FAccumulator := DisplayValue;
  FPendingOperator := Op;
  FStartNewEntry := True;
end;

procedure TCalculatorForm.EqualsClick(Sender: TObject);
var
  RightValue, R: Double;
begin
  if FError or (FPendingOperator = #0) then Exit;
  RightValue := DisplayValue;
  case FPendingOperator of
    '+': R := FAccumulator + RightValue;
    '-': R := FAccumulator - RightValue;
    '*': R := FAccumulator * RightValue;
    '/':
      begin
        if RightValue = 0 then
        begin
          SetError('تقسیم بر صفر');
          Exit;
        end;
        R := FAccumulator / RightValue;
      end;
  else
    R := RightValue;
  end;
  FPendingOperator := #0;
  ShowValue(R);
end;

procedure TCalculatorForm.ClearClick(Sender: TObject);
begin
  ResetCalculator;
end;

procedure TCalculatorForm.ClearEntryClick(Sender: TObject);
begin
  edtDisplay.Text := '0';
  FStartNewEntry := True;
  FError := False;
end;

procedure TCalculatorForm.BackspaceClick(Sender: TObject);
var
  S: string;
begin
  if FError then
  begin
    ResetCalculator;
    Exit;
  end;
  if FStartNewEntry then Exit;
  S := edtDisplay.Text;
  if Length(S) <= 1 then
    edtDisplay.Text := '0'
  else
  begin
    Delete(S, Length(S), 1);
    edtDisplay.Text := S;
  end;
end;

procedure TCalculatorForm.UnaryClick(Sender: TObject);
var
  V: Double;
  Kind: string;
begin
  if FError then Exit;
  V := DisplayValue;
  Kind := (Sender as TPanel).Hint;
  if Kind = 'sign' then
    V := -V
  else if Kind = 'percent' then
    V := V / 100
  else if Kind = 'reciprocal' then
  begin
    if V = 0 then
    begin
      SetError('تقسیم بر صفر');
      Exit;
    end;
    V := 1 / V;
  end
  else if Kind = 'square' then
    V := Sqr(V)
  else if Kind = 'sqrt' then
  begin
    if V < 0 then
    begin
      SetError('Invalid input');
      Exit;
    end;
    V := Sqrt(V);
  end;
  ShowValue(V);
end;

end.
