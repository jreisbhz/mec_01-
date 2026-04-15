object FrmOperacionalOS: TFrmOperacionalOS
  Left = 0
  Top = 0
  Caption = 'Painel Operacional - Ordens de Servi'#231'o'
  ClientHeight = 600
  ClientWidth = 900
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
    Width = 900
    Height = 60
    Align = alTop
    Color = clWhite
    ParentBackground = False
    TabOrder = 0
    object btnNovaOS: TButton
      Left = 10
      Top = 15
      Width = 100
      Height = 30
      Caption = 'Nova O.S.'
      TabOrder = 0
      OnClick = btnNovaOSClick
    end
    object btnEditarOS: TButton
      Left = 120
      Top = 15
      Width = 100
      Height = 30
      Caption = 'Abrir / Editar O.S'
      TabOrder = 1
      OnClick = btnEditarOSClick
    end
    object btnAtualizar: TButton
      Left = 230
      Top = 15
      Width = 100
      Height = 30
      Caption = 'Atualizar Grid'
      TabOrder = 2
      OnClick = btnAtualizarClick
    end
  end
  object GridOS: TStringGrid
    Left = 0
    Top = 60
    Width = 900
    Height = 540
    Align = alClient
    ColCount = 8
    FixedCols = 0
    RowCount = 2
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
    TabOrder = 1
    ColWidths = (
      60
      100
      200
      120
      100
      90
      110
      100)
  end
end
