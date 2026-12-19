program Calculator;

uses
  Vcl.Forms,
  System.SysUtils,
  System.Classes,
  Vcl.Controls,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Graphics,
  Winapi.Windows;

{$R *.res}

type
  TCalculatorForm = class(TForm)
  private
    FDisplay: TEdit;
    FStoredValue: Double;
    FPendingOperator: string;
    FNewNumber: Boolean;
    FError: Boolean;
    procedure BuildUI;
    procedure AddButton(const ACaption: string; ACol, ARow: Integer);
    procedure ButtonClick(Sender: TObject);
    procedure SetDisplay(const AValue: string);
    procedure InputDigit(const ADigit: string);
    procedure ApplyOperator(const AOperator: string);
    procedure Calculate;
    procedure ClearAll;
    procedure UpdateDisplay(const AValue: Double);
  public
    constructor Create(AOwner: TComponent); override;
  end;

constructor TCalculatorForm.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Caption := 'Calculator';
  Width := 340;
  Height := 475;
  Position := poScreenCenter;
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu, biMinimize];
  Color := $00F4F4F4;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  FNewNumber := True;
  BuildUI;
  ClearAll;
end;

procedure TCalculatorForm.BuildUI;
var
  Panel: TPanel;
begin
  Panel := TPanel.Create(Self);
  Panel.Parent := Self;
  Panel.Align := alTop;
  Panel.Height := 105;
  Panel.BevelOuter := bvNone;
  Panel.Color := Color;
  Panel.Padding.SetBounds(12, 14, 12, 8);

  FDisplay := TEdit.Create(Self);
  FDisplay.Parent := Panel;
  FDisplay.Align := alClient;
  FDisplay.ReadOnly := True;
  FDisplay.Alignment := taRightJustify;
  FDisplay.Font.Name := 'Segoe UI';
  FDisplay.Font.Size := 26;
  FDisplay.Color := clWhite;
  FDisplay.BorderStyle := bsNone;
  FDisplay.Text := '0';

  AddButton('%', 0, 0);
  AddButton('CE', 1, 0);
  AddButton('C', 2, 0);
  AddButton('⌫', 3, 0);

  AddButton('1/x', 0, 1);
  AddButton('x²', 1, 1);
  AddButton('√x', 2, 1);
  AddButton('÷', 3, 1);

  AddButton('7', 0, 2);
  AddButton('8', 1, 2);
  AddButton('9', 2, 2);
  AddButton('×', 3, 2);

  AddButton('4', 0, 3);
  AddButton('5', 1, 3);
  AddButton('6', 2, 3);
  AddButton('−', 3, 3);

  AddButton('1', 0, 4);
  AddButton('2', 1, 4);
  AddButton('3', 2, 4);
  AddButton('+', 3, 4);

  AddButton('±', 0, 5);
  AddButton('0', 1, 5);
  AddButton('.', 2, 5);
  AddButton('=', 3, 5);
end;

procedure TCalculatorForm.AddButton(const ACaption: string; ACol, ARow: Integer);
var
  B: TButton;
  W, H: Integer;
begin
  W := (ClientWidth - 24) div 4;
  H := 52;
  B := TButton.Create(Self);
  B.Parent := Self;
  B.SetBounds(12 + ACol * W, 112 + ARow * H, W - 5, H - 5);
  B.Caption := ACaption;
  B.Font.Name := 'Segoe UI';
  B.Font.Size := 12;
  B.Tag := ARow * 4 + ACol;
  B.OnClick := ButtonClick;
  if ACaption = '=' then
  begin
    B.Font.Style := [fsBold];
    B.Font.Color := clWhite;
    B.Font.Size := 15;
  end;
end;

procedure TCalculatorForm.SetDisplay(const AValue: string);
begin
  FDisplay.Text := AValue;
end;

procedure TCalculatorForm.UpdateDisplay(const AValue: Double);
begin
  SetDisplay(FloatToStr(AValue));
end;

procedure TCalculatorForm.ClearAll;
begin
  FStoredValue := 0;
  FPendingOperator := '';
  FNewNumber := True;
  FError := False;
  SetDisplay('0');
end;

procedure TCalculatorForm.InputDigit(const ADigit: string);
var
  S: string;
begin
  if FError then
    ClearAll;
  if FNewNumber then
  begin
    if ADigit = '.' then
      S := '0.'
    else
      S := ADigit;
    FNewNumber := False;
  end
  else
  begin
    S := FDisplay.Text;
    if (ADigit = '.') and (Pos(FormatSettings.DecimalSeparator, S) > 0) then
      Exit;
    if (S = '0') and (ADigit <> '.') then
      S := ADigit
    else
      S := S + ADigit;
  end;
  SetDisplay(S);
end;

procedure TCalculatorForm.ApplyOperator(const AOperator: string);
begin
  if FError then
    Exit;
  if FPendingOperator <> '' then
    Calculate;
  FStoredValue := StrToFloatDef(FDisplay.Text, 0);
  FPendingOperator := AOperator;
  FNewNumber := True;
end;

procedure TCalculatorForm.Calculate;
var
  Current, ResultValue: Double;
begin
  if FPendingOperator = '' then
    Exit;
  Current := StrToFloatDef(FDisplay.Text, 0);
  ResultValue := FStoredValue;
  if FPendingOperator = '+' then
    ResultValue := FStoredValue + Current
  else if FPendingOperator = '−' then
    ResultValue := FStoredValue - Current
  else if FPendingOperator = '×' then
    ResultValue := FStoredValue * Current
  else if FPendingOperator = '÷' then
  begin
    if Current = 0 then
    begin
      SetDisplay('Cannot divide by zero');
      FError := True;
      FPendingOperator := '';
      FNewNumber := True;
      Exit;
    end;
    ResultValue := FStoredValue / Current;
  end;
  UpdateDisplay(ResultValue);
  FPendingOperator := '';
  FNewNumber := True;
end;

procedure TCalculatorForm.ButtonClick(Sender: TObject);
var
  S: string;
  V: Double;
begin
  S := (Sender as TButton).Caption;
  if (S >= '0') and (S <= '9') then
  begin
    InputDigit(S);
    Exit;
  end;

  if S = '.' then
    InputDigit('.')
  else if S = 'C' then
    ClearAll
  else if S = 'CE' then
  begin
    SetDisplay('0');
    FNewNumber := True;
    FError := False;
  end
  else if S = '⌫' then
  begin
    if not FNewNumber and not FError then
    begin
      V := StrToFloatDef(FDisplay.Text, 0);
      if Length(FDisplay.Text) <= 1 then
        SetDisplay('0')
      else
        SetDisplay(Copy(FDisplay.Text, 1, Length(FDisplay.Text) - 1));
    end;
  end
  else if S = '+' then ApplyOperator('+')
  else if S = '−' then ApplyOperator('−')
  else if S = '×' then ApplyOperator('×')
  else if S = '÷' then ApplyOperator('÷')
  else if S = '=' then Calculate
  else if S = '±' then
  begin
    V := -StrToFloatDef(FDisplay.Text, 0);
    UpdateDisplay(V);
  end
  else if S = '%' then
  begin
    V := StrToFloatDef(FDisplay.Text, 0) / 100;
    UpdateDisplay(V);
    FNewNumber := True;
  end
  else if S = '1/x' then
  begin
    V := StrToFloatDef(FDisplay.Text, 0);
    if V = 0 then
    begin
      SetDisplay('Cannot divide by zero');
      FError := True;
    end
    else
      UpdateDisplay(1 / V);
    FNewNumber := True;
  end
  else if S = 'x²' then
  begin
    V := StrToFloatDef(FDisplay.Text, 0);
    UpdateDisplay(V * V);
    FNewNumber := True;
  end
  else if S = '√x' then
  begin
    V := StrToFloatDef(FDisplay.Text, 0);
    if V < 0 then
    begin
      SetDisplay('Invalid input');
      FError := True;
    end
    else
      UpdateDisplay(Sqrt(V));
    FNewNumber := True;
  end;
end;

var
  CalculatorForm: TCalculatorForm;

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TCalculatorForm, CalculatorForm);
  Application.Run;
end.
