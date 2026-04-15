object FrmCadServico: TFrmCadServico
  Left = 0
  Top = 0
  Caption = 'Cadastro de Servi'#231'os'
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
    object lblCodigo: TLabel
      Left = 10
      Top = 10
      Width = 42
      Height = 15
      Caption = 'C'#243'digo:'
    end
    object lblNome: TLabel
      Left = 100
      Top = 10
      Width = 36
      Height = 15
      Caption = 'Nome do Servi'#231'o:'
    end
    object lblValor: TLabel
      Left = 410
      Top = 10
      Width = 30
      Height = 15
      Caption = 'Valor:'
    end
    object lblTempoMinutos: TLabel
      Left = 520
      Top = 10
      Width = 98
      Height = 15
      Caption = 'Tempo (Minutos):'
    end
    object lblIDCategoria: TLabel
      Left = 10
      Top = 60
      Width = 70
      Height = 15
      Caption = 'ID Categoria:'
    end
    object edtCodigo: TEdit
      Left = 10
      Top = 30
      Width = 80
      Height = 23
      CharCase = ecUpperCase
      TabOrder = 0
    end
    object edtNome: TEdit
      Left = 100
      Top = 30
      Width = 300
      Height = 23
      TabOrder = 1
    end
    object edtValor: TEdit
      Left = 410
      Top = 30
      Width = 100
      Height = 23
      TabOrder = 2
    end
    object edtTempoMinutos: TEdit
      Left = 520
      Top = 30
      Width = 90
      Height = 23
      NumbersOnly = True
      TabOrder = 3
    end
    object edtIDCategoria: TEdit
      Left = 10
      Top = 80
      Width = 80
      Height = 23
      NumbersOnly = True
      TabOrder = 4
    end
  end
  object GridServicos: TStringGrid
    Left = 0
    Top = 200
    Width = 700
    Height = 300
    Align = alClient
    ColCount = 6
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 2
    OnSelectCell = GridServicosSelectCell
    ColWidths = (
      50
      100
      250
      100
      80
      100)
  end
end
