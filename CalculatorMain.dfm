object CalculatorForm: TCalculatorForm
  Left = 0
  Top = 0
  Caption = 'Calculator'
  ClientHeight = 430
  ClientWidth = 320
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -15
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 18
  object pnlDisplay: TPanel
    Left = 0
    Top = 0
    Width = 320
    Height = 100
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object edtDisplay: TEdit
      Left = 12
      Top = 20
      Width = 296
      Height = 62
      Alignment = taRightJustify
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -32
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ReadOnly = True
      TabOrder = 0
      Text = '0'
    end
  end
  object btnPercent: TButton
    Left = 10
    Top = 108
    Width = 70
    Height = 46
    Caption = '%'
    Hint = 'percent'
    OnClick = UnaryClick
    ParentShowHint = False
    ShowHint = False
    TabOrder = 1
  end
  object btnCE: TButton
    Left = 88
    Top = 108
    Width = 70
    Height = 46
    Caption = 'CE'
    OnClick = ClearEntryClick
    TabOrder = 2
  end
  object btnClear: TButton
    Left = 166
    Top = 108
    Width = 70
    Height = 46
    Caption = 'C'
    OnClick = ClearClick
    TabOrder = 3
  end
  object btnBackspace: TButton
    Left = 244
    Top = 108
    Width = 66
    Height = 46
    Caption = 'BS'
    OnClick = BackspaceClick
    TabOrder = 4
  end
  object btnReciprocal: TButton
    Left = 10
    Top = 162
    Width = 70
    Height = 46
    Caption = '1/x'
    Hint = 'reciprocal'
    OnClick = UnaryClick
    TabOrder = 5
  end
  object btnSquare: TButton
    Left = 88
    Top = 162
    Width = 70
    Height = 46
    Caption = 'x^2'
    Hint = 'square'
    OnClick = UnaryClick
    TabOrder = 6
  end
  object btnSqrt: TButton
    Left = 166
    Top = 162
    Width = 70
    Height = 46
    Caption = 'sqrt'
    Hint = 'sqrt'
    OnClick = UnaryClick
    TabOrder = 7
  end
  object btnDivide: TButton
    Left = 244
    Top = 162
    Width = 66
    Height = 46
    Caption = '/'
    Hint = '/'
    OnClick = OperatorClick
    TabOrder = 8
  end
  object btn7: TButton
    Left = 10
    Top = 216
    Width = 70
    Height = 46
    Caption = '7'
    OnClick = DigitClick
    TabOrder = 9
  end
  object btn8: TButton
    Left = 88
    Top = 216
    Width = 70
    Height = 46
    Caption = '8'
    OnClick = DigitClick
    TabOrder = 10
  end
  object btn9: TButton
    Left = 166
    Top = 216
    Width = 70
    Height = 46
    Caption = '9'
    OnClick = DigitClick
    TabOrder = 11
  end
  object btnMultiply: TButton
    Left = 244
    Top = 216
    Width = 66
    Height = 46
    Caption = '*'
    Hint = '*'
    OnClick = OperatorClick
    TabOrder = 12
  end
  object btn4: TButton
    Left = 10
    Top = 270
    Width = 70
    Height = 46
    Caption = '4'
    OnClick = DigitClick
    TabOrder = 13
  end
  object btn5: TButton
    Left = 88
    Top = 270
    Width = 70
    Height = 46
    Caption = '5'
    OnClick = DigitClick
    TabOrder = 14
  end
  object btn6: TButton
    Left = 166
    Top = 270
    Width = 70
    Height = 46
    Caption = '6'
    OnClick = DigitClick
    TabOrder = 15
  end
  object btnSubtract: TButton
    Left = 244
    Top = 270
    Width = 66
    Height = 46
    Caption = '-'
    Hint = '-'
    OnClick = OperatorClick
    TabOrder = 16
  end
  object btn1: TButton
    Left = 10
    Top = 324
    Width = 70
    Height = 46
    Caption = '1'
    OnClick = DigitClick
    TabOrder = 17
  end
  object btn2: TButton
    Left = 88
    Top = 324
    Width = 70
    Height = 46
    Caption = '2'
    OnClick = DigitClick
    TabOrder = 18
  end
  object btn3: TButton
    Left = 166
    Top = 324
    Width = 70
    Height = 46
    Caption = '3'
    OnClick = DigitClick
    TabOrder = 19
  end
  object btnAdd: TButton
    Left = 244
    Top = 324
    Width = 66
    Height = 46
    Caption = '+'
    Hint = '+'
    OnClick = OperatorClick
    TabOrder = 20
  end
  object btnSign: TButton
    Left = 10
    Top = 378
    Width = 70
    Height = 42
    Caption = '+/-'
    Hint = 'sign'
    OnClick = UnaryClick
    TabOrder = 21
  end
  object btn0: TButton
    Left = 88
    Top = 378
    Width = 70
    Height = 42
    Caption = '0'
    OnClick = DigitClick
    TabOrder = 22
  end
  object btnDecimal: TButton
    Left = 166
    Top = 378
    Width = 70
    Height = 42
    Caption = '.'
    OnClick = DecimalClick
    TabOrder = 23
  end
  object btnEquals: TButton
    Left = 244
    Top = 378
    Width = 66
    Height = 42
    Caption = '='
    Default = True
    OnClick = EqualsClick
    TabOrder = 24
  end
end
