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

  TExpressionParser = class
  private
    FText: string;
    FPos: Integer;
    FDegrees: Boolean;
    procedure SkipSpaces;
    function Peek: Char;
    function Consume(const C: Char): Boolean;
    function ParseExpression: Double;
    function ParseTerm: Double;
    function ParseUnary: Double;
    function ParsePower: Double;
    function ParsePrimary: Double;
    function ParseIdentifier: string;
    function ParseFunction(const Name: string): Double;
  public
    constructor Create(const AText: string; ADegrees: Boolean);
    function Evaluate: Double;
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
    procedure ScienceClick(Sender: TObject);
  private
    FDegrees: Boolean;
    FError: Boolean;
    FResultShown: Boolean;
    procedure AddScienceButton(const ACaption, AToken: string;
      ALeft, ATop: Integer);
    procedure AppendText(const S: string);
    procedure ResetCalculator;
    procedure SetError(const AMessage: string);
    procedure ShowValue(const AValue: Double);
    procedure AddConversionButtons;
    procedure ConvertUnit(const Kind: string);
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
  Masks: array[0..9] of Byte =
    ($3F, $06, $5B, $4F, $66, $6D, $7D, $07, $7F, $6F);
var
  T, G, HalfH, Seg: Integer;
  Mask: Byte;
  R: TRect;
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
    Canvas.TextOut(X + 1, Y + H div 3, Ch);
    Canvas.Brush.Style := bsSolid;
    Exit;
  end;

  for Seg := 0 to 6 do
  begin
    if (Mask and (1 shl Seg)) <> 0 then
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
      6: R := Rect(X + T, Y + HalfH - T div 2,
        X + W - T, Y + HalfH + (T + 1) div 2);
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

constructor TExpressionParser.Create(const AText: string; ADegrees: Boolean);
begin
  inherited Create;
  FText := AText;
  FPos := 1;
  FDegrees := ADegrees;
end;

procedure TExpressionParser.SkipSpaces;
begin
  while (FPos <= Length(FText)) and (FText[FPos] <= ' ') do Inc(FPos);
end;

function TExpressionParser.Peek: Char;
begin
  SkipSpaces;
  if FPos <= Length(FText) then Result := FText[FPos] else Result := #0;
end;

function TExpressionParser.Consume(const C: Char): Boolean;
begin
  Result := Peek = C;
  if Result then Inc(FPos);
end;

function TExpressionParser.ParseExpression: Double;
var
  Op: Char;
  V: Double;
begin
  Result := ParseTerm;
  while Peek in ['+', '-'] do
  begin
    Op := Peek;
    Inc(FPos);
    V := ParseTerm;
    if Op = '+' then Result := Result + V else Result := Result - V;
  end;
end;

function TExpressionParser.ParseTerm: Double;
var
  Op: Char;
  V: Double;
begin
  Result := ParseUnary;
  while Peek in ['*', '/'] do
  begin
    Op := Peek;
    Inc(FPos);
    V := ParseUnary;
    if (Op = '/') and (V = 0) then
      raise EDivByZero.Create('Division by zero');
    if Op = '*' then Result := Result * V else Result := Result / V;
  end;
end;

function TExpressionParser.ParseUnary: Double;
begin
  if Consume('+') then Exit(ParseUnary);
  if Consume('-') then Exit(-ParseUnary);
  Result := ParsePower;
end;

function TExpressionParser.ParsePower: Double;
var
  V: Double;
begin
  Result := ParsePrimary;
  if Consume('^') then
  begin
    V := ParseUnary;
    if (Result < 0) and (Frac(V) <> 0) then
      raise EMathError.Create('Invalid power');
    Result := Power(Result, V);
  end;
end;

function TExpressionParser.ParseIdentifier: string;
var
  Start: Integer;
begin
  SkipSpaces;
  Start := FPos;
  while (FPos <= Length(FText)) and
    (FText[FPos] in ['a'..'z', 'A'..'Z', '0'..'9', '_']) do Inc(FPos);
  Result := LowerCase(Copy(FText, Start, FPos - Start));
end;

function TExpressionParser.ParseFunction(const Name: string): Double;
var
  A: Double;
begin
  if not Consume('(') then
    raise EConvertError.Create('Expected ( after function');
  A := ParseExpression;
  if not Consume(')') then
    raise EConvertError.Create('Missing closing parenthesis');

  if Name = 'sin' then
  begin
    if FDegrees then A := DegToRad(A);
    Result := Sin(A);
  end
  else if Name = 'cos' then
  begin
    if FDegrees then A := DegToRad(A);
    Result := Cos(A);
  end
  else if Name = 'tan' then
  begin
    if FDegrees then A := DegToRad(A);
    if Abs(Cos(A)) < 1E-15 then raise EMathError.Create('Undefined tangent');
    Result := Tan(A);
  end
  else if Name = 'asin' then
  begin
    if Abs(A) > 1 then raise EMathError.Create('Domain error');
    Result := ArcSin(A);
    if FDegrees then Result := RadToDeg(Result);
  end
  else if Name = 'acos' then
  begin
    if Abs(A) > 1 then raise EMathError.Create('Domain error');
    Result := ArcCos(A);
    if FDegrees then Result := RadToDeg(Result);
  end
  else if Name = 'atan' then
  begin
    Result := ArcTan(A);
    if FDegrees then Result := RadToDeg(Result);
  end
  else if Name = 'sqrt' then
  begin
    if A < 0 then raise EMathError.Create('Square root domain error');
    Result := Sqrt(A);
  end
  else if Name = 'ln' then
  begin
    if A <= 0 then raise EMathError.Create('Log domain error');
    Result := Ln(A);
  end
  else if (Name = 'log') or (Name = 'log10') then
  begin
    if A <= 0 then raise EMathError.Create('Log domain error');
    Result := Log10(A);
  end
  else if Name = 'abs' then Result := Abs(A)
  else if Name = 'exp' then Result := Exp(A)
  else if Name = 'sinh' then Result := Sinh(A)
  else if Name = 'cosh' then Result := Cosh(A)
  else if Name = 'tanh' then Result := Tanh(A)
  else
    raise EConvertError.Create('Unknown function: ' + Name);
end;

function TExpressionParser.ParsePrimary: Double;
var
  Start: Integer;
  Token: string;
  FS: TFormatSettings;
begin
  SkipSpaces;
  if Consume('(') then
  begin
    Result := ParseExpression;
    if not Consume(')') then
      raise EConvertError.Create('Missing closing parenthesis');
    Exit;
  end;

  if Peek in ['0'..'9', '.'] then
  begin
    Start := FPos;
    while (FPos <= Length(FText)) and
      (FText[FPos] in ['0'..'9', '.']) do Inc(FPos);
    if (FPos <= Length(FText)) and (FText[FPos] in ['e', 'E']) then
    begin
      Inc(FPos);
      if (FPos <= Length(FText)) and (FText[FPos] in ['+', '-']) then Inc(FPos);
      while (FPos <= Length(FText)) and (FText[FPos] in ['0'..'9']) do Inc(FPos);
    end;
    Token := Copy(FText, Start, FPos - Start);
    FS := TFormatSettings.Invariant;
    if not TryStrToFloat(Token, Result, FS) then
      raise EConvertError.Create('Invalid number');
    Exit;
  end;

  if Peek in ['a'..'z', 'A'..'Z'] then
  begin
    Token := ParseIdentifier;
    if Token = 'pi' then Exit(Pi);
    if Token = 'e' then Exit(Exp(1));
    if Token = 'ans' then
      raise EConvertError.Create('ANS is not available in this expression');
    Result := ParseFunction(Token);
    Exit;
  end;
  raise EConvertError.Create('Invalid expression');
end;

function TExpressionParser.Evaluate: Double;
begin
  Result := ParseExpression;
  SkipSpaces;
  if FPos <= Length(FText) then
    raise EConvertError.Create('Unexpected character: ' + FText[FPos]);
  if IsNan(Result) or IsInfinite(Result) then
    raise EMathError.Create('Result out of range');
end;

procedure TCalculatorForm.FormCreate(Sender: TObject);
begin
  FDegrees := True;
  ClientWidth := 520;
  ClientHeight := 690;
  Caption := 'Engineering Calculator';
  pnlDisplay.Width := 520;
  edtDisplay.Width := 496;
  AddScienceButton('sin', 'sin(', 330, 108);
  AddScienceButton('cos', 'cos(', 425, 108);
  AddScienceButton('tan', 'tan(', 330, 156);
  AddScienceButton('asin', 'asin(', 425, 156);
  AddScienceButton('acos', 'acos(', 330, 204);
  AddScienceButton('atan', 'atan(', 425, 204);
  AddScienceButton('ln', 'ln(', 330, 252);
  AddScienceButton('log', 'log(', 425, 252);
  AddScienceButton('exp', 'exp(', 330, 300);
  AddScienceButton('abs', 'abs(', 425, 300);
  AddScienceButton('x^y', '^', 330, 348);
  AddScienceButton('(', '(', 425, 348);
  AddScienceButton(')', ')', 330, 396);
  AddScienceButton('π', 'pi', 425, 396);
  AddScienceButton('e', 'e', 330, 444);
  AddScienceButton('DEG', 'deg', 425, 444);
  AddConversionButtons;
  ResetCalculator;
end;

procedure TCalculatorForm.AddScienceButton(const ACaption, AToken: string;
  ALeft, ATop: Integer);
var
  P: TPanel;
begin
  P := TPanel.Create(Self);
  P.Parent := Self;
  P.SetBounds(ALeft, ATop, 85, 40);
  P.Caption := ACaption;
  P.Hint := AToken;
  P.ShowHint := False;
  P.BevelOuter := bvNone;
  P.Color := $003B3B3B;
  P.Font.Name := 'Segoe UI';
  P.Font.Size := 10;
  P.Font.Color := clWhite;
  P.ParentBackground := False;
  P.Cursor := crHandPoint;
  P.OnClick := ScienceClick;
end;

procedure TCalculatorForm.AddConversionButtons;
begin
  AddScienceButton('mm → in', 'unit:mm-in', 330, 492);
  AddScienceButton('in → mm', 'unit:in-mm', 425, 492);
  AddScienceButton('°C → °F', 'unit:c-f', 330, 540);
  AddScienceButton('°F → °C', 'unit:f-c', 425, 540);
  AddScienceButton('kg → lb', 'unit:kg-lb', 330, 588);
  AddScienceButton('lb → kg', 'unit:lb-kg', 425, 588);
  AddScienceButton('km/h → mph', 'unit:kmh-mph', 330, 636);
  AddScienceButton('mph → km/h', 'unit:mph-kmh', 425, 636);
end;

procedure TCalculatorForm.ResetCalculator;
begin
  FError := False;
  edtDisplay.Text := '0';
  FResultShown := False;
end;

procedure TCalculatorForm.SetError(const AMessage: string);
begin
  edtDisplay.Text := Copy(AMessage, 1, 14);
  FError := True;
  FResultShown := False;
  MessageBeep(MB_ICONWARNING);
end;

procedure TCalculatorForm.ShowValue(const AValue: Double);
begin
  if IsNan(AValue) or IsInfinite(AValue) then
  begin
    SetError('Calculation error');
    Exit;
  end;
  edtDisplay.Text := FloatToStrF(AValue, ffGeneral, 15, 0,
    TFormatSettings.Invariant);
  FError := False;
  FResultShown := True;
end;

procedure TCalculatorForm.AppendText(const S: string);
begin
  if FError then ResetCalculator;
  if FResultShown then
  begin
    if not ((S = '+') or (S = '-') or (S = '*') or (S = '/') or
      (S = '^') or (S = ')') or (Copy(S, 1, 1) = '^') or
      (S = '/100')) then
      edtDisplay.Text := '';
    FResultShown := False;
  end;
  if edtDisplay.Text = '0' then edtDisplay.Text := '';
  edtDisplay.Text := edtDisplay.Text + S;
end;

procedure TCalculatorForm.DigitClick(Sender: TObject);
begin
  AppendText((Sender as TPanel).Caption);
end;

procedure TCalculatorForm.DecimalClick(Sender: TObject);
begin
  if FError then ResetCalculator;
  if (edtDisplay.Text = '0') or (edtDisplay.Text = '') then
    AppendText('0.')
  else
    AppendText('.');
end;

procedure TCalculatorForm.OperatorClick(Sender: TObject);
var
  S: string;
begin
  S := (Sender as TPanel).Hint;
  if S = '*' then S := '*';
  AppendText(S);
end;

procedure TCalculatorForm.EqualsClick(Sender: TObject);
var
  Parser: TExpressionParser;
  V: Double;
begin
  if FError then Exit;
  Parser := TExpressionParser.Create(edtDisplay.Text, FDegrees);
  try
    try
      V := Parser.Evaluate;
      ShowValue(V);
    except
      on E: Exception do SetError(E.Message);
    end;
  finally
    Parser.Free;
  end;
end;

procedure TCalculatorForm.ClearClick(Sender: TObject);
begin
  ResetCalculator;
end;

procedure TCalculatorForm.ClearEntryClick(Sender: TObject);
begin
  ResetCalculator;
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
  S := edtDisplay.Text;
  if Length(S) > 0 then Delete(S, Length(S), 1);
  if S = '' then S := '0';
  edtDisplay.Text := S;
end;

procedure TCalculatorForm.UnaryClick(Sender: TObject);
var
  Kind, S: string;
begin
  if FError then ResetCalculator;
  Kind := (Sender as TPanel).Hint;
  S := edtDisplay.Text;
  if Kind = 'sign' then
    edtDisplay.Text := '-(' + S + ')'
  else if Kind = 'percent' then
    edtDisplay.Text := '(' + S + ')/100'
  else if Kind = 'reciprocal' then
    edtDisplay.Text := '1/(' + S + ')'
  else if Kind = 'square' then
    edtDisplay.Text := '(' + S + ')^2'
  else if Kind = 'sqrt' then
    edtDisplay.Text := 'sqrt(' + S + ')';
  FResultShown := False;
end;

procedure TCalculatorForm.ScienceClick(Sender: TObject);
var
  Token: string;
begin
  Token := (Sender as TPanel).Hint;
  if Token = 'deg' then
  begin
    FDegrees := not FDegrees;
    if FDegrees then
      (Sender as TPanel).Caption := 'DEG'
    else
      (Sender as TPanel).Caption := 'RAD';
    Exit;
  end;
  if Copy(Token, 1, 5) = 'unit:' then
  begin
    ConvertUnit(Copy(Token, 6, MaxInt));
    Exit;
  end;
  AppendText(Token);
end;

procedure TCalculatorForm.ConvertUnit(const Kind: string);
var
  Parser: TExpressionParser;
  V, R: Double;
begin
  Parser := TExpressionParser.Create(edtDisplay.Text, FDegrees);
  try
    try
      V := Parser.Evaluate;
      if Kind = 'mm-in' then R := V / 25.4
      else if Kind = 'in-mm' then R := V * 25.4
      else if Kind = 'c-f' then R := V * 9 / 5 + 32
      else if Kind = 'f-c' then R := (V - 32) * 5 / 9
      else if Kind = 'kg-lb' then R := V * 2.20462262185
      else if Kind = 'lb-kg' then R := V / 2.20462262185
      else if Kind = 'kmh-mph' then R := V / 1.609344
      else if Kind = 'mph-kmh' then R := V * 1.609344
      else R := V;
      ShowValue(R);
    except
      on E: Exception do SetError(E.Message);
    end;
  finally
    Parser.Free;
  end;
end;

initialization
  RegisterClass(TSevenSegmentDisplay);

finalization
  UnRegisterClass(TSevenSegmentDisplay);

end.
