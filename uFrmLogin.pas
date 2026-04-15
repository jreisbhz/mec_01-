unit uFrmLogin;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, uUsuarioController;

type
  TFrmLogin = class(TForm)
    lblUsuario: TLabel;
    edtUsuario: TEdit;
    lblSenha: TLabel;
    edtSenha: TEdit;
    btnEntrar: TButton;
    btnSair: TButton;
    procedure btnSairClick(Sender: TObject);
    procedure btnEntrarClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure edtSenhaKeyPress(Sender: TObject; var Key: Char);
  private
    FController: TUsuarioController;
    FAutenticado: Boolean;
    FUsuarioLogadoNome: string;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property Autenticado: Boolean read FAutenticado;
    property UsuarioLogadoNome: string read FUsuarioLogadoNome;
  end;

var
  FrmLogin: TFrmLogin;

implementation

{$R *.dfm}

uses uConfig, uConexaoDB;

constructor TFrmLogin.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FController := TUsuarioController.Create;
  FAutenticado := False;
end;

destructor TFrmLogin.Destroy;
begin
  FController.Free;
  inherited Destroy;
end;

procedure TFrmLogin.FormShow(Sender: TObject);
begin
  // Tenta realizar a conexão antes de liberar o uso da tela
  try
    with TConfig.GetInstance.Conexao do
    begin
      TConexaoDB.GetInstance.Conectar(Host, Porta, Banco, Usuario, Senha);
    end;
  except
    on E: Exception do
      ShowMessage('Aviso: Falha ao tentar conectar ao banco de dados.'#13#10'Detalhe: ' + E.Message);
  end;

  edtUsuario.Clear;
  edtSenha.Clear;
  edtUsuario.SetFocus;
end;

procedure TFrmLogin.btnSairClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TFrmLogin.btnEntrarClick(Sender: TObject);
begin
  if FController.Login(edtUsuario.Text, edtSenha.Text) then
  begin
    FAutenticado := True;
    if Assigned(FController.UsuarioLogado) then
      FUsuarioLogadoNome := FController.UsuarioLogado.Nome
    else
      FUsuarioLogadoNome := edtUsuario.Text;

    // Aqui podíamos injetar o usuário na Sessão global, mas o Controller
    // já retém FController.UsuarioLogado
    ModalResult := mrOk;
  end
  else
  begin
    ShowMessage(FController.UltimoErro);
    edtSenha.Clear;
    edtSenha.SetFocus;
  end;
end;

procedure TFrmLogin.edtSenhaKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    btnEntrar.Click;
  end;
end;

end.
