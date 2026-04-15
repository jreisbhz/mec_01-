program NoMeOficina;

uses
  Vcl.Forms,
  Vcl.Controls,
  uConexaoDB in 'uConexaoDB.pas',
  uConfig in 'uConfig.pas',
  uModelBase in 'uModelBase.pas',
  uClienteModel in 'uClienteModel.pas',
  uClienteController in 'uClienteController.pas',
  uOSModel in 'uOSModel.pas',
  uOSController in 'uOSController.pas',
  uVeiculoModel in 'uVeiculoModel.pas',
  uVeiculoController in 'uVeiculoController.pas',
  uFuncionarioModel in 'uFuncionarioModel.pas',
  uFuncionarioController in 'uFuncionarioController.pas',
  uServicoModel in 'uServicoModel.pas',
  uServicoController in 'uServicoController.pas',
  uFornecedorModel in 'uFornecedorModel.pas',
  uFornecedorController in 'uFornecedorController.pas',
  uPecaModel in 'uPecaModel.pas',
  uPecaController in 'uPecaController.pas',
  uCategoriaModel in 'uCategoriaModel.pas',
  uCategoriaController in 'uCategoriaController.pas',
  uUsuarioModel in 'uUsuarioModel.pas',
  uUsuarioController in 'uUsuarioController.pas',
  uEstoqueModel in 'uEstoqueModel.pas',
  uFrmLogin in 'uFrmLogin.pas' {FrmLogin},
  uFrmPrincipal in 'uFrmPrincipal.pas' {FrmPrincipal},
  uFrmCadCliente in 'uFrmCadCliente.pas' {FrmCadCliente},
  uFrmCadVeiculo in 'uFrmCadVeiculo.pas' {FrmCadVeiculo},
  uFrmCadFuncionario in 'uFrmCadFuncionario.pas' {FrmCadFuncionario},
  uFrmCadServico in 'uFrmCadServico.pas' {FrmCadServico},
  uFrmCadFornecedor in 'uFrmCadFornecedor.pas' {FrmCadFornecedor},
  uFrmCadPeca in 'uFrmCadPeca.pas' {FrmCadPeca},
  uFrmOperacionalOS in 'uFrmOperacionalOS.pas' {FrmOperacionalOS},
  uFrmEdicaoOS in 'uFrmEdicaoOS.pas' {FrmEdicaoOS},
  uFinanceiroModel in 'uFinanceiroModel.pas',
  uFinanceiroController in 'uFinanceiroController.pas',
  uFrmFinanceiro in 'uFrmFinanceiro.pas' {FrmFinanceiro};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;

  // Mostra a tela de login primeiro
  uFrmLogin.FrmLogin := TFrmLogin.Create(nil);
  if uFrmLogin.FrmLogin.ShowModal = mrOk then
  begin
    Application.CreateForm(TFrmPrincipal, FrmPrincipal);
    FrmPrincipal.UsuarioLogado := uFrmLogin.FrmLogin.UsuarioLogadoNome;
    FrmPrincipal.ConfigurarStatus;
    uFrmLogin.FrmLogin.Free;
    Application.Run;
  end
  else
  begin
    uFrmLogin.FrmLogin.Free;
    Application.Terminate;
  end;
end.
