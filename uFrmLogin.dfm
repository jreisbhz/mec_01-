object FrmLogin: TFrmLogin
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Login - NoMe Oficina'
  ClientHeight = 220
  ClientWidth = 350
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnShow = FormShow
  TextHeight = 15
  object lblUsuario: TLabel
    Left = 40
    Top = 30
    Width = 46
    Height = 15
    Caption = 'Usuário:'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblSenha: TLabel
    Left = 40
    Top = 90
    Width = 38
    Height = 15
    Caption = 'Senha:'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object edtUsuario: TEdit
    Left = 40
    Top = 50
    Width = 270
    Height = 23
    TabOrder = 0
  end
  object edtSenha: TEdit
    Left = 40
    Top = 110
    Width = 270
    Height = 23
    PasswordChar = '*'
    TabOrder = 1
    OnKeyPress = edtSenhaKeyPress
  end
  object btnEntrar: TButton
    Left = 140
    Top = 160
    Width = 80
    Height = 30
    Caption = 'Entrar'
    Default = True
    TabOrder = 2
    OnClick = btnEntrarClick
  end
  object btnSair: TButton
    Left = 230
    Top = 160
    Width = 80
    Height = 30
    Cancel = True
    Caption = 'Sair'
    TabOrder = 3
    OnClick = btnSairClick
  end
end
