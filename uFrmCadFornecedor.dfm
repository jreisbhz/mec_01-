object FrmCadFornecedor: TFrmCadFornecedor
  Left = 0
  Top = 0
  Caption = 'Cadastro de Fornecedores'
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
    object lblCNPJ: TLabel
      Left = 10
      Top = 10
      Width = 33
      Height = 15
      Caption = 'CNPJ:'
    end
    object lblRazaoSocial: TLabel
      Left = 180
      Top = 10
      Width = 70
      Height = 15
      Caption = 'Raz'#227'o Social:'
    end
    object lblNomeFantasia: TLabel
      Left = 450
      Top = 10
      Width = 83
      Height = 15
      Caption = 'Nome Fantasia:'
    end
    object lblFone: TLabel
      Left = 10
      Top = 60
      Width = 47
      Height = 15
      Caption = 'Telefone:'
    end
    object lblEmail: TLabel
      Left = 180
      Top = 60
      Width = 32
      Height = 15
      Caption = 'Email:'
    end
    object edtCNPJ: TEdit
      Left = 10
      Top = 30
      Width = 160
      Height = 23
      TabOrder = 0
    end
    object edtRazaoSocial: TEdit
      Left = 180
      Top = 30
      Width = 260
      Height = 23
      TabOrder = 1
    end
    object edtNomeFantasia: TEdit
      Left = 450
      Top = 30
      Width = 240
      Height = 23
      TabOrder = 2
    end
    object edtFone: TEdit
      Left = 10
      Top = 80
      Width = 160
      Height = 23
      TabOrder = 3
    end
    object edtEmail: TEdit
      Left = 180
      Top = 80
      Width = 300
      Height = 23
      TabOrder = 4
    end
  end
  object GridFornecedores: TStringGrid
    Left = 0
    Top = 200
    Width = 700
    Height = 300
    Align = alClient
    ColCount = 5
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 2
    OnSelectCell = GridFornecedoresSelectCell
    ColWidths = (
      50
      140
      250
      150
      80)
  end
end
