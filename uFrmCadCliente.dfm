object FrmCadCliente: TFrmCadCliente
  Left = 0
  Top = 0
  Caption = 'Cadastro de Clientes'
  ClientHeight = 500
  ClientWidth = 700
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 700
    Height = 50
    Align = alTop
    TabOrder = 0
    object btnNovo: TButton
      Left = 10
      Top = 10
      Width = 75
      Height = 30
      Caption = 'Novo'
      TabOrder = 0
      OnClick = btnNovoClick
    end
    object btnSalvar: TButton
      Left = 90
      Top = 10
      Width = 75
      Height = 30
      Caption = 'Salvar'
      TabOrder = 1
      OnClick = btnSalvarClick
    end
    object btnExcluir: TButton
      Left = 170
      Top = 10
      Width = 75
      Height = 30
      Caption = 'Excluir'
      TabOrder = 2
      OnClick = btnExcluirClick
    end
  end
  object pnlClient: TPanel
    Left = 0
    Top = 50
    Width = 700
    Height = 150
    Align = alTop
    TabOrder = 1
    object lblNome: TLabel
      Left = 10
      Top = 10
      Width = 36
      Height = 15
      Caption = 'Nome:'
    end
    object lblCPF: TLabel
      Left = 320
      Top = 10
      Width = 24
      Height = 15
      Caption = 'CPF:'
    end
    object lblCelular: TLabel
      Left = 10
      Top = 60
      Width = 40
      Height = 15
      Caption = 'Celular:'
    end
    object lblEmail: TLabel
      Left = 160
      Top = 60
      Width = 32
      Height = 15
      Caption = 'Email:'
    end
    object edtNome: TEdit
      Left = 10
      Top = 30
      Width = 300
      Height = 23
      TabOrder = 0
    end
    object edtCPF: TEdit
      Left = 320
      Top = 30
      Width = 150
      Height = 23
      TabOrder = 1
    end
    object edtCelular: TEdit
      Left = 10
      Top = 80
      Width = 140
      Height = 23
      TabOrder = 2
    end
    object edtEmail: TEdit
      Left = 160
      Top = 80
      Width = 310
      Height = 23
      TabOrder = 3
    end
  end
  object GridClientes: TStringGrid
    Left = 0
    Top = 200
    Width = 700
    Height = 300
    Align = alClient
    ColCount = 4
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 2
    OnSelectCell = GridClientesSelectCell
    ColWidths = (
      50
      300
      120
      200)
  end
end
