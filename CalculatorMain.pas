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
    btnPercent: TButton;
    btnCE: TButton;
    btnClear: TButton;
    btnBackspace: TButton;
    btnReciprocal: TButton;
    btnSquare: TButton;
    btnSqrt: TButton;
    btnDivide: TButton;
    btn7: TButton;
    btn8: TButton;
    btn9: TButton;
    btnMultiply: TButton;
    btn4: TButton;
    btn5: TButton;
    btn6: TButton;
    btnSubtract: TButton;
    btn1: TButton;
    btn2: TButton;
    btn3: TButton;
    btnAdd: TButton;
    btnSign: TButton;
    btn0: TButton;
    btnDecimal: TButton;
    btnEquals: TButton;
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
  if not TryStrToFloat(S, Result) then
    Result := 0;
end;

procedure TCalculatorForm.ShowValue(const AValue: Double);
begin
  if IsNan(AValue) or IsInfinite(AValue) then
  begin
    SetError('خطای محاسباتی');
    Exit;
  end;
  edtDisplay.Text := FloatToStr(AValue);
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
  Digit := (Sender as TButton).Caption;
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
    edtDisplay.Text := '0' + FormatSettings.DecimalSeparator;
    FStartNewEntry := False;
  end
  else if Pos(FormatSettings.DecimalSeparator, edtDisplay.Text) = 0 then
    edtDisplay.Text := edtDisplay.Text + FormatSettings.DecimalSeparator;
end;

procedure TCalculatorForm.OperatorClick(Sender: TObject);
var
  Op: Char;
  RightValue, R: Double;
begin
  if FError then Exit;
  Op := (Sender as TButton).Hint[1];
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
            SetError('تقسیم بر صفر');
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
  Kind := (Sender as TButton).Hint;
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
      SetError('ورودی نامعتبر');
      Exit;
    end;
    V := Sqrt(V);
  end;
  ShowValue(V);
end;

end.
