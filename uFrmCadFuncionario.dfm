object FrmCadFuncionario: TFrmCadFuncionario
  Left = 0
  Top = 0
  Caption = 'Cadastro de Funcion'#225'rios / Mec'#226'nicos'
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
    object lblFone: TLabel
      Left = 10
      Top = 60
      Width = 47
      Height = 15
      Caption = 'Telefone:'
    end
    object lblFuncao: TLabel
      Left = 160
      Top = 60
      Width = 42
      Height = 15
      Caption = 'Fun'#231#227'o:'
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
    object edtFone: TEdit
      Left = 10
      Top = 80
      Width = 140
      Height = 23
      TabOrder = 2
    end
    object edtFuncao: TEdit
      Left = 160
      Top = 80
      Width = 200
      Height = 23
      TabOrder = 3
    end
    object chkMecanico: TCheckBox
      Left = 380
      Top = 82
      Width = 90
      Height = 17
      Caption = #201' Mec'#226'nico?'
      TabOrder = 4
    end
  end
  object GridFuncionarios: TStringGrid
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
    OnSelectCell = GridFuncionariosSelectCell
    ColWidths = (
      50
      250
      120
      150
      80)
  end
end
