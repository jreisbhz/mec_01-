unit uFrmPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, Vcl.ComCtrls, uUsuarioModel;

type
  TFrmPrincipal = class(TForm)
    MainMenu1: TMainMenu;
    mnuCadastros: TMenuItem;
    mnuCadClientes: TMenuItem;
    mnuCadVeiculos: TMenuItem;
    N1: TMenuItem;
    mnuCadFuncionarios: TMenuItem;
    mnuCadFornecedores: TMenuItem;
    N2: TMenuItem;
    mnuCadCategorias: TMenuItem;
    mnuCadServicos: TMenuItem;
    mnuCadPecas: TMenuItem;
    N3: TMenuItem;
    mnuCadSair: TMenuItem;
    StatusBar1: TStatusBar;
    mnuOperacional: TMenuItem;
    mnuOS: TMenuItem;
    mnuAgenda: TMenuItem;
    mnuEstoque: TMenuItem;
    mnuMovtoEstoque: TMenuItem;
    mnuFinanceiro: TMenuItem;
    mnuContasReceber: TMenuItem;
    mnuContasPagar: TMenuItem;
    mnuCaixa: TMenuItem;
    mnuConfiguracoes: TMenuItem;
    mnuUsuarios: TMenuItem;
    mnuParametros: TMenuItem;
    procedure mnuCadSairClick(Sender: TObject);
    procedure mnuCadClientesClick(Sender: TObject);
    procedure mnuCadVeiculosClick(Sender: TObject);
    procedure mnuCadFuncionariosClick(Sender: TObject);
    procedure mnuCadServicosClick(Sender: TObject);
    procedure mnuCadFornecedoresClick(Sender: TObject);
    procedure mnuCadPecasClick(Sender: TObject);
    procedure mnuOSClick(Sender: TObject);
    procedure mnuContasPagarClick(Sender: TObject);
    procedure mnuContasReceberClick(Sender: TObject);
  private
    FUsuarioLogado: string;
    procedure AbrirFinanceiro(Aba: Integer);
  public
    property UsuarioLogado: string read FUsuarioLogado write FUsuarioLogado;
    procedure ConfigurarStatus;
  end;

var
  FrmPrincipal: TFrmPrincipal;

implementation

{$R *.dfm}

uses uFrmCadCliente, uFrmCadVeiculo, uFrmCadFuncionario, uFrmCadServico, uFrmCadFornecedor, uFrmCadPeca, uFrmOperacionalOS, uFrmFinanceiro;

procedure TFrmPrincipal.ConfigurarStatus;
begin
  StatusBar1.Panels[0].Text := ' Usuário: ' + FUsuarioLogado;
  StatusBar1.Panels[1].Text := ' Data: ' + FormatDateTime('dd/mm/yyyy', Now);
end;

procedure TFrmPrincipal.mnuCadSairClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPrincipal.AbrirFinanceiro(Aba: Integer);
begin
  FrmFinanceiro := TFrmFinanceiro.Create(Self);
  try
    FrmFinanceiro.PageControl1.ActivePageIndex := Aba;
    FrmFinanceiro.ShowModal;
  finally
    FrmFinanceiro.Free;
  end;
end;

procedure TFrmPrincipal.mnuContasPagarClick(Sender: TObject);
begin
  AbrirFinanceiro(1); // 1 = Pagar
end;

procedure TFrmPrincipal.mnuContasReceberClick(Sender: TObject);
begin
  AbrirFinanceiro(0); // 0 = Receber
end;

procedure TFrmPrincipal.mnuOSClick(Sender: TObject);
begin
  FrmOperacionalOS := TFrmOperacionalOS.Create(Self);
  try
    FrmOperacionalOS.ShowModal;
  finally
    FrmOperacionalOS.Free;
  end;
end;

procedure TFrmPrincipal.mnuCadPecasClick(Sender: TObject);
begin
  FrmCadPeca := TFrmCadPeca.Create(Self);
  try
    FrmCadPeca.ShowModal;
  finally
    FrmCadPeca.Free;
  end;
end;

procedure TFrmPrincipal.mnuCadFornecedoresClick(Sender: TObject);
begin
  FrmCadFornecedor := TFrmCadFornecedor.Create(Self);
  try
    FrmCadFornecedor.ShowModal;
  finally
    FrmCadFornecedor.Free;
  end;
end;

procedure TFrmPrincipal.mnuCadServicosClick(Sender: TObject);
begin
  FrmCadServico := TFrmCadServico.Create(Self);
  try
    FrmCadServico.ShowModal;
  finally
    FrmCadServico.Free;
  end;
end;

procedure TFrmPrincipal.mnuCadFuncionariosClick(Sender: TObject);
begin
  FrmCadFuncionario := TFrmCadFuncionario.Create(Self);
  try
    FrmCadFuncionario.ShowModal;
  finally
    FrmCadFuncionario.Free;
  end;
end;

procedure TFrmPrincipal.mnuCadVeiculosClick(Sender: TObject);
begin
  FrmCadVeiculo := TFrmCadVeiculo.Create(Self);
  try
    FrmCadVeiculo.ShowModal;
  finally
    FrmCadVeiculo.Free;
  end;
end;

procedure TFrmPrincipal.mnuCadClientesClick(Sender: TObject);
begin
  FrmCadCliente := TFrmCadCliente.Create(Self);
  try
    FrmCadCliente.ShowModal;
  finally
    FrmCadCliente.Free;
  end;
end;

end.
