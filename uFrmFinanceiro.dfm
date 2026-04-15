object FrmFinanceiro: TFrmFinanceiro
  Left = 0
  Top = 0
  Caption = 'Gest'#227'o Financeira'
  ClientHeight = 600
  ClientWidth = 850
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnShow = FormShow
  OnDestroy = FormDestroy
  TextHeight = 15
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 850
    Height = 600
    ActivePage = TabReceber
    Align = alClient
    TabOrder = 0
    object TabReceber: TTabSheet
      Caption = 'Contas a Receber'
      object pnlTopReceber: TPanel
        Left = 0
        Top = 0
        Width = 842
        Height = 40
        Align = alTop
        TabOrder = 0
        object btnNovoReceber: TButton
          Left = 10
          Top = 5
          Width = 75
          Height = 25
          Caption = 'Lançar'
          TabOrder = 0
        end
        object btnRealizarBaixa: TButton
          Left = 90
          Top = 5
          Width = 100
          Height = 25
          Caption = 'Realizar Baixa'
          TabOrder = 1
        end
      end
      object GridReceber: TStringGrid
        Left = 0
        Top = 40
        Width = 842
        Height = 530
        Align = alClient
        ColCount = 6
        FixedCols = 0
        RowCount = 2
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect]
        TabOrder = 1
        ColWidths = (
          50
          250
          200
          100
          100
          100)
      end
    end
    object TabPagar: TTabSheet
      Caption = 'Contas a Pagar'
      ImageIndex = 1
      object pnlTopPagar: TPanel
        Left = 0
        Top = 0
        Width = 842
        Height = 40
        Align = alTop
        TabOrder = 0
        object btnNovoPagar: TButton
          Left = 10
          Top = 5
          Width = 75
          Height = 25
          Caption = 'Lançar'
          TabOrder = 0
        end
        object btnBaixarPagar: TButton
          Left = 90
          Top = 5
          Width = 100
          Height = 25
          Caption = 'Realizar Baixa'
          TabOrder = 1
        end
      end
      object GridPagar: TStringGrid
        Left = 0
        Top = 40
        Width = 842
        Height = 530
        Align = alClient
        ColCount = 6
        FixedCols = 0
        RowCount = 2
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect]
        TabOrder = 1
        ColWidths = (
          50
          250
          200
          100
          100
          100)
      end
    end
  end
end
