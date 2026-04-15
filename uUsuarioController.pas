unit uUsuarioController;
{
  NoMe Oficina - Controller de Usuários
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uUsuarioModel;

type
  TUsuarioController = class(TControllerBase<TUsuarioModel, TUsuarioDAO>)
  private
    FUsuarioLogado: TUsuarioModel;
  public
    constructor Create; override;
    destructor Destroy; override;
    // Autenticação
    function Login(const AUsuario, ASenha: string): Boolean;
    procedure Logout;
    function EstaLogado: Boolean;
    // Gestão de senha
    function AlterarSenha(AID: TID; const ASenhaAtual, ASenhaNova: string): Boolean;
    // Validação
    function LoginJaCadastrado(const ALogin: string; AIdIgnorar: TID = 0): Boolean;
    // Listagem
    function ListarTodosComPerfil(AAtivo: Boolean = True): TObjectList<TUsuarioModel>;
    // Acesso ao usuário logado
    property UsuarioLogado: TUsuarioModel read FUsuarioLogado;
  end;

implementation

{ TUsuarioController }

constructor TUsuarioController.Create;
begin
  inherited Create;
  FDAO := TUsuarioDAO.Create;
  FUsuarioLogado := nil;
end;

destructor TUsuarioController.Destroy;
begin
  FreeAndNil(FUsuarioLogado);
  inherited Destroy;
end;

function TUsuarioController.Login(const AUsuario, ASenha: string): Boolean;
begin
  Result := False;
  FUltimoErro := '';

  if Trim(AUsuario) = '' then
  begin
    FUltimoErro := 'Informe o usuário.';
    Exit;
  end;
  if ASenha = '' then
  begin
    FUltimoErro := 'Informe a senha.';
    Exit;
  end;

  try
    FreeAndNil(FUsuarioLogado);
    FUsuarioLogado := TUsuarioDAO(FDAO).Autenticar(AUsuario, ASenha);
    if Assigned(FUsuarioLogado) then
      Result := True
    else
      FUltimoErro := 'Usuário ou senha incorretos.';
  except
    on E: Exception do
      FUltimoErro := 'Erro ao autenticar: ' + E.Message;
  end;
end;

procedure TUsuarioController.Logout;
begin
  FreeAndNil(FUsuarioLogado);
end;

function TUsuarioController.EstaLogado: Boolean;
begin
  Result := Assigned(FUsuarioLogado);
end;

function TUsuarioController.AlterarSenha(AID: TID;
  const ASenhaAtual, ASenhaNova: string): Boolean;
begin
  Result := False;
  FUltimoErro := '';

  if ASenhaNova = '' then
  begin
    FUltimoErro := 'A nova senha não pode ser vazia.';
    Exit;
  end;
  if Length(ASenhaNova) < 4 then
  begin
    FUltimoErro := 'A nova senha deve ter pelo menos 4 caracteres.';
    Exit;
  end;

  try
    Result := TUsuarioDAO(FDAO).AlterarSenha(AID, ASenhaAtual, ASenhaNova);
    if not Result then
      FUltimoErro := 'Senha atual incorreta.';
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TUsuarioController.LoginJaCadastrado(const ALogin: string;
  AIdIgnorar: TID): Boolean;
begin
  Result := TUsuarioDAO(FDAO).LoginJaCadastrado(ALogin, AIdIgnorar);
end;

function TUsuarioController.ListarTodosComPerfil(AAtivo: Boolean): TObjectList<TUsuarioModel>;
begin
  Result := TUsuarioDAO(FDAO).ListarTodosComPerfil(AAtivo);
end;

end.
