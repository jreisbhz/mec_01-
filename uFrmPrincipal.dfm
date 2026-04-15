object FrmPrincipal: TFrmPrincipal
  Left = 0
  Top = 0
  Caption = 'NoMe Oficina - Menu Principal'
  ClientHeight = 600
  ClientWidth = 800
  Color = clAppWorkSpace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  WindowState = wsMaximized
  Menu = MainMenu1
  TextHeight = 15
  object StatusBar1: TStatusBar
    Left = 0
    Top = 581
    Width = 800
    Height = 19
    Panels = <
      item
        Width = 200
      end
      item
        Width = 200
      end
      item
        Width = 50
      end>
  end
  object MainMenu1: TMainMenu
    Left = 40
    Top = 40
    object mnuCadastros: TMenuItem
      Caption = 'Cadastros'
      object mnuCadClientes: TMenuItem
        Caption = 'Clientes'
        OnClick = mnuCadClientesClick
      end
      object mnuCadVeiculos: TMenuItem
        Caption = 'Veículos'
        OnClick = mnuCadVeiculosClick
      end
      object N1: TMenuItem
        Caption = '-'
      end
      object mnuCadFuncionarios: TMenuItem
        Caption = 'Funcionários / Mecânicos'
        OnClick = mnuCadFuncionariosClick
      end
      object mnuCadFornecedores: TMenuItem
        Caption = 'Fornecedores'
        OnClick = mnuCadFornecedoresClick
      end
      object N2: TMenuItem
        Caption = '-'
      end
      object mnuCadCategorias: TMenuItem
        Caption = 'Categorias'
      end
      object mnuCadServicos: TMenuItem
        Caption = 'Serviços'
        OnClick = mnuCadServicosClick
      end
      object mnuCadPecas: TMenuItem
        Caption = 'Peças / Estoque'
        OnClick = mnuCadPecasClick
      end
      object N3: TMenuItem
        Caption = '-'
      end
      object mnuCadSair: TMenuItem
        Caption = 'Sair do Sistema'
        OnClick = mnuCadSairClick
      end
    end
    object mnuOperacional: TMenuItem
      Caption = 'Operacional'
      object mnuOS: TMenuItem
        Caption = 'Ordens de Serviço (OS)'
        OnClick = mnuOSClick
      end
      object mnuAgenda: TMenuItem
        Caption = 'Agendamentos'
      end
    end
    object mnuEstoque: TMenuItem
      Caption = 'Estoque'
      object mnuMovtoEstoque: TMenuItem
        Caption = 'Movimentação de Estoque'
      end
    end
    object mnuFinanceiro: TMenuItem
      Caption = 'Financeiro'
      object mnuContasReceber: TMenuItem
        Caption = 'Contas a Receber'
        OnClick = mnuContasReceberClick
      end
      object mnuContasPagar: TMenuItem
        Caption = 'Contas a Pagar'
        OnClick = mnuContasPagarClick
      end
      object mnuCaixa: TMenuItem
        Caption = 'Caixa / Movimentações'
      end
    end
    object mnuConfiguracoes: TMenuItem
      Caption = 'Configurações'
      object mnuUsuarios: TMenuItem
        Caption = 'Usuários'
      end
      object mnuParametros: TMenuItem
        Caption = 'Parâmetros do Sistema'
      end
    end
  end
end
