object FrmEdicaoOS: TFrmEdicaoOS
  Left = 0
  Top = 0
  Caption = 'Edi'#231#227'o de Ordem de Servi'#231'o'
  ClientHeight = 600
  ClientWidth = 800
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
  object pnlBottom: TPanel
    Left = 0
    Top = 550
    Width = 800
    Height = 50
    Align = alBottom
    TabOrder = 0
    object btnSalvar: TButton
      Left = 10
      Top = 10
      Width = 100
      Height = 30
      Caption = 'Salvar O.S.'
      TabOrder = 0
      OnClick = btnSalvarClick
    end
    object btnCancelar: TButton
      Left = 120
      Top = 10
      Width = 100
      Height = 30
      Caption = 'Fechar / Voltar'
      TabOrder = 1
      OnClick = btnCancelarClick
    end
    object lblTotal: TLabel
      Left = 580
      Top = 15
      Width = 200
      Height = 20
      Alignment = taRightJustify
      Caption = 'Total: R$ 0,00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clNavy
      Font.Height = -16
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 800
    Height = 550
    ActivePage = TabGeral
    Align = alClient
    TabOrder = 1
    object TabGeral: TTabSheet
      Caption = 'Dados Gerais'
      object lblIDCliente: TLabel
        Left = 20
        Top = 20
        Width = 54
        Height = 15
        Caption = 'ID Cliente:'
      end
      object lblIDVeiculo: TLabel
        Left = 200
        Top = 20
        Width = 55
        Height = 15
        Caption = 'ID Ve'#237'culo:'
      end
      object lblStatus: TLabel
        Left = 400
        Top = 20
        Width = 35
        Height = 15
        Caption = 'Status:'
      end
      object lblDefeito: TLabel
        Left = 20
        Top = 80
        Width = 92
        Height = 15
        Caption = 'Defeito Relatado:'
      end
      object edtIDCliente: TEdit
        Left = 20
        Top = 40
        Width = 100
        Height = 23
        NumbersOnly = True
        TabOrder = 0
      end
      object edtIDVeiculo: TEdit
        Left = 200
        Top = 40
        Width = 100
        Height = 23
        NumbersOnly = True
        TabOrder = 1
      end
      object cbxStatus: TComboBox
        Left = 400
        Top = 40
        Width = 145
        Height = 23
        Style = csDropDownList
        TabOrder = 2
        Items.Strings = (
          'ABERTA'
          'EM_ANDAMENTO'
          'AGUARDANDO_PECA'
          'AGUARDANDO_APROVACAO'
          'PRONTA'
          'ENTREGUE'
          'CANCELADA')
      end
      object memoDefeito: TMemo
        Left = 20
        Top = 100
        Width = 525
        Height = 350
        TabOrder = 3
      end
    end
    object TabServicos: TTabSheet
      Caption = 'Servi'#231'os Executados'
      ImageIndex = 1
      object lblIDServico: TLabel
        Left = 20
        Top = 20
        Width = 55
        Height = 15
        Caption = 'ID Servi'#231'o:'
      end
      object lblQtd: TLabel
        Left = 140
        Top = 20
        Width = 23
        Height = 15
        Caption = 'Qtd:'
      end
      object edtIDServico: TEdit
        Left = 20
        Top = 40
        Width = 100
        Height = 23
        NumbersOnly = True
        TabOrder = 0
      end
      object edtQtdSrv: TEdit
        Left = 140
        Top = 40
        Width = 60
        Height = 23
        TabOrder = 1
        Text = '1'
      end
      object btnAddSrv: TButton
        Left = 220
        Top = 39
        Width = 75
        Height = 25
        Caption = 'Adicionar'
        TabOrder = 2
        OnClick = btnAddSrvClick
      end
      object GridServicos: TStringGrid
        Left = 20
        Top = 80
        Width = 740
        Height = 350
        ColCount = 5
        FixedCols = 0
        RowCount = 2
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
        TabOrder = 3
        ColWidths = (
          50
          250
          100
          100
          100)
      end
    end
    object TabPecas: TTabSheet
      Caption = 'Pe'#231'as '#224' Aplicar'
      ImageIndex = 2
      object lblIDPeca: TLabel
        Left = 20
        Top = 20
        Width = 42
        Height = 15
        Caption = 'ID Pe'#231'a:'
      end
      object lblQtdPeca: TLabel
        Left = 140
        Top = 20
        Width = 23
        Height = 15
        Caption = 'Qtd:'
      end
      object edtIDPeca: TEdit
        Left = 20
        Top = 40
        Width = 100
        Height = 23
        NumbersOnly = True
        TabOrder = 0
      end
      object edtQtdPeca: TEdit
        Left = 140
        Top = 40
        Width = 60
        Height = 23
        TabOrder = 1
        Text = '1'
      end
      object btnAddPeca: TButton
        Left = 220
        Top = 39
        Width = 75
        Height = 25
        Caption = 'Adicionar'
        TabOrder = 2
        OnClick = btnAddPecaClick
      end
      object GridPecas: TStringGrid
        Left = 20
        Top = 80
        Width = 740
        Height = 350
        ColCount = 5
        FixedCols = 0
        RowCount = 2
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRangeSelect, goRowSelect]
        TabOrder = 3
        ColWidths = (
          50
          250
          100
          100
          100)
      end
    end
  end
end
