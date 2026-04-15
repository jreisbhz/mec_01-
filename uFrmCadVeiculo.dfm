object FrmCadVeiculo: TFrmCadVeiculo
  Left = 0
  Top = 0
  Caption = 'Cadastro de Ve'#237'culos'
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
    object lblIDCliente: TLabel
      Left = 10
      Top = 10
      Width = 54
      Height = 15
      Caption = 'ID Cliente:'
    end
    object lblPlaca: TLabel
      Left = 100
      Top = 10
      Width = 31
      Height = 15
      Caption = 'Placa:'
    end
    object lblMarca: TLabel
      Left = 200
      Top = 10
      Width = 36
      Height = 15
      Caption = 'Marca:'
    end
    object lblModelo: TLabel
      Left = 350
      Top = 10
      Width = 44
      Height = 15
      Caption = 'Modelo:'
    end
    object lblAno: TLabel
      Left = 550
      Top = 10
      Width = 25
      Height = 15
      Caption = 'Ano:'
    end
    object lblCor: TLabel
      Left = 10
      Top = 60
      Width = 22
      Height = 15
      Caption = 'Cor:'
    end
    object lblKm: TLabel
      Left = 150
      Top = 60
      Width = 21
      Height = 15
      Caption = 'Km:'
    end
    object edtIDCliente: TEdit
      Left = 10
      Top = 30
      Width = 80
      Height = 23
      NumbersOnly = True
      TabOrder = 0
    end
    object edtPlaca: TEdit
      Left = 100
      Top = 30
      Width = 90
      Height = 23
      CharCase = ecUpperCase
      TabOrder = 1
    end
    object edtMarca: TEdit
      Left = 200
      Top = 30
      Width = 140
      Height = 23
      TabOrder = 2
    end
    object edtModelo: TEdit
      Left = 350
      Top = 30
      Width = 190
      Height = 23
      TabOrder = 3
    end
    object edtAno: TEdit
      Left = 550
      Top = 30
      Width = 80
      Height = 23
      NumbersOnly = True
      TabOrder = 4
    end
    object edtCor: TEdit
      Left = 10
      Top = 80
      Width = 130
      Height = 23
      TabOrder = 5
    end
    object edtKm: TEdit
      Left = 150
      Top = 80
      Width = 100
      Height = 23
      NumbersOnly = True
      TabOrder = 6
    end
  end
  object GridVeiculos: TStringGrid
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
    OnSelectCell = GridVeiculosSelectCell
    ColWidths = (
      50
      80
      150
      200
      60
      100)
  end
end
