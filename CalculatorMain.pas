unit CalculatorMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  System.Math, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TSevenSegmentDisplay = class(TCustomControl)
  private
    FText: string;
    procedure SetText(const Value: string);
    procedure DrawDigit(X, Y, W, H: Integer; Ch: Char);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Text: string read FText write SetText;
    property Color;
    property ParentColor;
    property Align;
    property TabOrder;
  end;

  TCalculatorForm = class(TForm)
    pnlDisplay: TPanel;
    edtDisplay: TSevenSegmentDisplay;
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

constructor TSevenSegmentDisplay.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  Color := $00C9D9C7;
  Width := 296;
  Height := 62;
  FText := '0';
end;

procedure TSevenSegmentDisplay.SetText(const Value: string);
begin
  if FText <> Value then
  begin
    FText := Value;
    Invalidate;
  end;
end;

procedure TSevenSegmentDisplay.DrawDigit(X, Y, W, H: Integer; Ch: Char);
const
  Masks: array[0..9] of Byte = (
    $3F, $06, $5B, $4F, $66, $6D, $7D, $07, $7F, $6F
  );
var
  T, G, HalfH: Integer;
  Mask: Byte;
  Seg: Integer;
  R: TRect;
  Active: Boolean;
begin
  T := Max(2, W div 8);
  G := Max(1, T div 2);
  HalfH := H div 2;
  Mask := 0;
  if (Ch >= '0') and (Ch <= '9') then
    Mask := Masks[Ord(Ch) - Ord('0')]
  else if Ch = '-' then
    Mask := $40
  else
  begin
    Canvas.Font.Name := 'Segoe UI';
    Canvas.Font.Size := Max(8, H div 3);
    Canvas.Font.Color := $00203325;
    Canvas.Brush.Style := bsClear;
    Canvas.TextOut(X + 2, Y + H div 3, Ch);
    Canvas.Brush.Style := bsSolid;
    Exit;
  end;

  for Seg := 0 to 6 do
  begin
    Active := (Mask and (1 shl Seg)) <> 0;
    if Active then
      Canvas.Brush.Color := $00203325
    else
      Canvas.Brush.Color := $00B8C8B6;

    case Seg of
      0: R := Rect(X + T, Y, X + W - T, Y + T);
      1: R := Rect(X + W - T, Y + G, X + W, Y + HalfH - G);
      2: R := Rect(X + W - T, Y + HalfH + G, X + W, Y + H - G);
      3: R := Rect(X + T, Y + H - T, X + W - T, Y + H);
      4: R := Rect(X, Y + HalfH + G, X + T, Y + H - G);
      5: R := Rect(X, Y + G, X + T, Y + HalfH - G);
      6: R := Rect(X + T, Y + HalfH - T div 2, X + W - T, Y + HalfH + (T + 1) div 2);
    end;
    Canvas.FillRect(R);
  end;
end;

procedure TSevenSegmentDisplay.Paint;
var
  I, X, Y, H, W, CellW, DotWidth: Integer;
  S: string;
begin
  Canvas.Brush.Color := Color;
  Canvas.FillRect(ClientRect);
  S := FText;
  if S = '' then Exit;

  H := ClientHeight - 14;
  Y := 7;
  CellW := ClientWidth div Max(Length(S), 1);
  W := Min(28, Max(10, CellW - 8));
  DotWidth := Max(4, W div 5);
  X := ClientWidth - 8;

  for I := Length(S) downto 1 do
  begin
    if S[I] = '.' then
    begin
      Canvas.Brush.Color := $00203325;
      Canvas.Ellipse(X - DotWidth, ClientHeight - 12,
        X, ClientHeight - 12 + DotWidth);
      Dec(X, DotWidth + 2);
    end
    else
    begin
      Dec(X, W);
      DrawDigit(X, Y, W, H, S[I]);
      Dec(X, 5);
    end;
  end;
end;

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
