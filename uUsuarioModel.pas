unit uUsuarioModel;
{
  NoMe Oficina - Model e DAO de Usuários
  Padrão MVC — Camada Model
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.Math, System.Variants, System.Hash,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  uModelBase, uConexaoDB;

type

  { TUsuarioModel - Representa a entidade Usuário do sistema }
  TUsuarioModel = class(TModelBase)
  private
    FNome         : string;
    FLogin        : string;
    FSenhaHash    : string;
    FEmail        : string;
    FIdPerfil     : TID;
    FUltimoAcesso : TDateTime;
    FDtCriacao    : TDateTime;
    // Campo de exibição (join)
    FNomePerfil   : string;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    class function GerarHash(const ASenha: string): string;
    property Nome         : string    read FNome         write FNome;
    property Login        : string    read FLogin        write FLogin;
    property SenhaHash    : string    read FSenhaHash    write FSenhaHash;
    property Email        : string    read FEmail        write FEmail;
    property IdPerfil     : TID       read FIdPerfil     write FIdPerfil;
    property UltimoAcesso : TDateTime read FUltimoAcesso write FUltimoAcesso;
    property DtCriacao    : TDateTime read FDtCriacao    write FDtCriacao;
    property NomePerfil   : string    read FNomePerfil   write FNomePerfil;
  end;

  { TUsuarioDAO - Acesso a dados para Usuários }
  TUsuarioDAO = class(TDAOBase<TUsuarioModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TUsuarioModel); override;
    procedure MapearParaQuery(AObj: TUsuarioModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TUsuarioModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TUsuarioModel): TID; override;
    function Atualizar(AObj: TUsuarioModel): Boolean; override;
    function Autenticar(const ALogin, ASenha: string): TUsuarioModel;
    function AlterarSenha(AID: TID; const ASenhaAtual, ASenhaNova: string): Boolean;
    function BuscarPorLogin(const ALogin: string): TUsuarioModel;
    function LoginJaCadastrado(const ALogin: string; AIdIgnorar: TID = 0): Boolean;
    function ListarTodosComPerfil(AAtivo: Boolean = True): TObjectList<TUsuarioModel>;
    procedure RegistrarAcesso(AID: TID);
  end;

implementation

{ TUsuarioModel }

constructor TUsuarioModel.Create;
begin
  inherited Create;
  FIdPerfil := 0;
  FUltimoAcesso := 0;
  FDtCriacao := Now;
end;

procedure TUsuarioModel.DoValidar;
begin
  CampoObrigatorio(FNome, 'Nome');
  TamanhoMaximo(FNome, 100, 'Nome');
  CampoObrigatorio(FLogin, 'Login');
  TamanhoMaximo(FLogin, 50, 'Login');
  TamanhoMaximo(FEmail, 150, 'E-mail');

  if FIdPerfil <= 0 then
    AdicionarErro('Perfil', 'Selecione um perfil de acesso.');

  if FEmail <> '' then
    if Pos('@', FEmail) = 0 then
      AdicionarErro('Email', 'E-mail inválido.');
end;

class function TUsuarioModel.GerarHash(const ASenha: string): string;
begin
  Result := THashSHA2.GetHashString(ASenha, SHA256);
end;

{ TUsuarioDAO }

constructor TUsuarioDAO.Create;
begin
  inherited Create('tb_usuario');
end;

procedure TUsuarioDAO.MapearParaObjeto(qry: TFDQuery; AObj: TUsuarioModel);
begin
  AObj.ID          := qry.FieldByName('id').AsInteger;
  AObj.Nome        := qry.FieldByName('nome').AsString;
  AObj.Login       := qry.FieldByName('login').AsString;
  AObj.SenhaHash   := qry.FieldByName('senha_hash').AsString;
  AObj.Email       := qry.FieldByName('email').AsString;
  AObj.IdPerfil    := qry.FieldByName('id_perfil').AsInteger;
  AObj.Ativo       := qry.FieldByName('ativo').AsBoolean;
  AObj.DtCriacao   := qry.FieldByName('dt_criacao').AsDateTime;

  if not qry.FieldByName('ultimo_acesso').IsNull then
    AObj.UltimoAcesso := qry.FieldByName('ultimo_acesso').AsDateTime;

  // Campo de join (opcional)
  if qry.FindField('nome_perfil') <> nil then
    AObj.NomePerfil := qry.FieldByName('nome_perfil').AsString;
end;

procedure TUsuarioDAO.MapearParaQuery(AObj: TUsuarioModel; qry: TFDQuery);
begin
  qry.ParamByName('nome').AsString        := Trim(AObj.Nome);
  qry.ParamByName('login').AsString       := Trim(AObj.Login);
  qry.ParamByName('email').AsString       := AObj.Email;
  qry.ParamByName('id_perfil').AsInteger  := AObj.IdPerfil;
  qry.ParamByName('ativo').AsInteger      := IfThen(AObj.Ativo, 1, 0);
end;

function TUsuarioDAO.QueryParaLista(qry: TFDQuery): TObjectList<TUsuarioModel>;
var
  obj: TUsuarioModel;
begin
  Result := TObjectList<TUsuarioModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TUsuarioModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TUsuarioDAO.Inserir(AObj: TUsuarioModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_usuario ' +
    '  (nome, login, senha_hash, email, id_perfil, ativo) ' +
    'VALUES ' +
    '  (:nome, :login, :senha_hash, :email, :id_perfil, :ativo)';
begin
  Result := 0;
  qry := CriarQuery;
  try
    qry.SQL.Text := SQL;
    MapearParaQuery(AObj, qry);
    qry.ParamByName('senha_hash').AsString := AObj.SenhaHash;
    qry.ExecSQL;
    Result := qry.Connection.GetLastAutoGenValue('');
    AObj.ID := Result;
  finally
    qry.Free;
  end;
end;

function TUsuarioDAO.Atualizar(AObj: TUsuarioModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_usuario SET ' +
    '  nome = :nome, login = :login, email = :email, ' +
    '  id_perfil = :id_perfil, ativo = :ativo ' +
    'WHERE id = :id';
begin
  qry := CriarQuery;
  try
    qry.SQL.Text := SQL;
    MapearParaQuery(AObj, qry);
    qry.ParamByName('id').AsInteger := AObj.ID;
    qry.ExecSQL;
    Result := qry.RowsAffected > 0;
  finally
    qry.Free;
  end;
end;

function TUsuarioDAO.Autenticar(const ALogin, ASenha: string): TUsuarioModel;
var
  qry: TFDQuery;
  hashSenha: string;
begin
  Result := nil;
  hashSenha := TUsuarioModel.GerarHash(ASenha);
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT u.*, p.nome AS nome_perfil ' +
      'FROM tb_usuario u ' +
      'JOIN tb_perfil p ON p.id = u.id_perfil ' +
      'WHERE u.login = :login AND u.senha_hash = :hash AND u.ativo = 1 ' +
      'LIMIT 1';
    qry.ParamByName('login').AsString := Trim(ALogin);
    qry.ParamByName('hash').AsString := hashSenha;
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TUsuarioModel.Create;
      MapearParaObjeto(qry, Result);
      RegistrarAcesso(Result.ID);
    end;
  finally
    qry.Free;
  end;
end;

function TUsuarioDAO.AlterarSenha(AID: TID; const ASenhaAtual,
  ASenhaNova: string): Boolean;
var
  hashAtual, hashNova: string;
  v: Variant;
begin
  Result := False;
  hashAtual := TUsuarioModel.GerarHash(ASenhaAtual);

  // Verificar senha atual
  v := FDB.ExecutarScalar(Format(
    'SELECT COUNT(*) FROM tb_usuario WHERE id = %d AND senha_hash = ''%s''',
    [AID, hashAtual]));
  if VarIsNull(v) or (Integer(v) = 0) then
    Exit;

  // Atualizar
  hashNova := TUsuarioModel.GerarHash(ASenhaNova);
  Result := FDB.ExecutarSQL(Format(
    'UPDATE tb_usuario SET senha_hash = ''%s'' WHERE id = %d',
    [hashNova, AID])) > 0;
end;

function TUsuarioDAO.BuscarPorLogin(const ALogin: string): TUsuarioModel;
var
  qry: TFDQuery;
begin
  Result := nil;
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT u.*, p.nome AS nome_perfil ' +
      'FROM tb_usuario u ' +
      'JOIN tb_perfil p ON p.id = u.id_perfil ' +
      'WHERE u.login = :login LIMIT 1';
    qry.ParamByName('login').AsString := Trim(ALogin);
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TUsuarioModel.Create;
      MapearParaObjeto(qry, Result);
    end;
  finally
    qry.Free;
  end;
end;

function TUsuarioDAO.LoginJaCadastrado(const ALogin: string;
  AIdIgnorar: TID): Boolean;
var
  usr: TUsuarioModel;
begin
  Result := False;
  if ALogin = '' then Exit;
  usr := BuscarPorLogin(ALogin);
  if Assigned(usr) then
  begin
    Result := (AIdIgnorar = 0) or (usr.ID <> AIdIgnorar);
    usr.Free;
  end;
end;

function TUsuarioDAO.ListarTodosComPerfil(AAtivo: Boolean): TObjectList<TUsuarioModel>;
var
  qry: TFDQuery;
  filtro: string;
begin
  if AAtivo then filtro := 'WHERE u.ativo = 1 '
  else filtro := '';

  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT u.*, p.nome AS nome_perfil ' +
      'FROM tb_usuario u ' +
      'JOIN tb_perfil p ON p.id = u.id_perfil ' +
      filtro +
      'ORDER BY u.nome';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

procedure TUsuarioDAO.RegistrarAcesso(AID: TID);
begin
  FDB.ExecutarSQL(Format(
    'UPDATE tb_usuario SET ultimo_acesso = NOW() WHERE id = %d', [AID]));
end;

end.
