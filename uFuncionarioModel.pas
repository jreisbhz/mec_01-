unit uFuncionarioModel;
{
  NoMe Oficina - Model e DAO de Funcionários / Mecânicos
  Padrão MVC — Camada Model
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.Math, System.Variants,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  uModelBase, uConexaoDB;

type

  { TFuncionarioModel - Representa a entidade Funcionário }
  TFuncionarioModel = class(TModelBase)
  private
    FIdUsuario      : TID;
    FNome           : string;
    FCPF            : string;
    FRG             : string;
    FNascimento     : TDate;
    FCargo          : string;
    FEspecialidade  : string;
    FEmail          : string;
    FFone           : string;
    FCelular        : string;
    FCEP            : string;
    FLogradouro     : string;
    FNumero         : string;
    FComplemento    : string;
    FBairro         : string;
    FCidade         : string;
    FEstado         : string;
    FSalario        : Currency;
    FComissaoPct    : Double;
    FDtAdmissao     : TDate;
    FDtDemissao     : TDate;
    FDtCriacao      : TDateTime;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    function CPFFormatado: string;
    function IsMecanico: Boolean;
    property IdUsuario      : TID       read FIdUsuario      write FIdUsuario;
    property Nome           : string    read FNome           write FNome;
    property CPF            : string    read FCPF            write FCPF;
    property RG             : string    read FRG             write FRG;
    property Nascimento     : TDate     read FNascimento     write FNascimento;
    property Cargo          : string    read FCargo          write FCargo;
    property Especialidade  : string    read FEspecialidade  write FEspecialidade;
    property Email          : string    read FEmail          write FEmail;
    property Fone           : string    read FFone           write FFone;
    property Celular        : string    read FCelular        write FCelular;
    property CEP            : string    read FCEP            write FCEP;
    property Logradouro     : string    read FLogradouro     write FLogradouro;
    property Numero         : string    read FNumero         write FNumero;
    property Complemento    : string    read FComplemento    write FComplemento;
    property Bairro         : string    read FBairro         write FBairro;
    property Cidade         : string    read FCidade         write FCidade;
    property Estado         : string    read FEstado         write FEstado;
    property Salario        : Currency  read FSalario        write FSalario;
    property ComissaoPct    : Double    read FComissaoPct    write FComissaoPct;
    property DtAdmissao     : TDate     read FDtAdmissao     write FDtAdmissao;
    property DtDemissao     : TDate     read FDtDemissao     write FDtDemissao;
    property DtCriacao      : TDateTime read FDtCriacao      write FDtCriacao;
  end;

  { TFuncionarioDAO - Acesso a dados para Funcionários }
  TFuncionarioDAO = class(TDAOBase<TFuncionarioModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TFuncionarioModel); override;
    procedure MapearParaQuery(AObj: TFuncionarioModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TFuncionarioModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TFuncionarioModel): TID; override;
    function Atualizar(AObj: TFuncionarioModel): Boolean; override;
    function BuscarPorNome(const ANome: string): TObjectList<TFuncionarioModel>;
    function BuscarPorCPF(const ACPF: string): TFuncionarioModel;
    function ListarMecanicos: TObjectList<TFuncionarioModel>;
    function PesquisarGeral(const ATexto: string): TObjectList<TFuncionarioModel>;
    function CPFJaCadastrado(const ACPF: string; AIdIgnorar: TID = 0): Boolean;
  end;

implementation

{ TFuncionarioModel }

constructor TFuncionarioModel.Create;
begin
  inherited Create;
  FNascimento := 0;
  FSalario := 0;
  FComissaoPct := 0;
  FDtAdmissao := 0;
  FDtDemissao := 0;
  FDtCriacao := Now;
end;

procedure TFuncionarioModel.DoValidar;
begin
  CampoObrigatorio(FNome, 'Nome');
  TamanhoMaximo(FNome, 150, 'Nome');
  TamanhoMaximo(FCPF, 14, 'CPF');
  TamanhoMaximo(FEmail, 150, 'E-mail');
  TamanhoMaximo(FCargo, 80, 'Cargo');

  if FEmail <> '' then
    if Pos('@', FEmail) = 0 then
      AdicionarErro('Email', 'E-mail inválido.');

  if FSalario < 0 then
    AdicionarErro('Salario', 'Salário não pode ser negativo.');

  if (FComissaoPct < 0) or (FComissaoPct > 100) then
    AdicionarErro('ComissaoPct', 'Percentual de comissão deve estar entre 0 e 100.');
end;

function TFuncionarioModel.CPFFormatado: string;
var
  s: string;
begin
  s := FCPF.Replace('.','').Replace('-','').Replace(' ','');
  if Length(s) = 11 then
    Result := Format('%s.%s.%s-%s',
      [Copy(s,1,3), Copy(s,4,3), Copy(s,7,3), Copy(s,10,2)])
  else
    Result := FCPF;
end;

function TFuncionarioModel.IsMecanico: Boolean;
begin
  Result := (UpperCase(FCargo) = 'MECÂNICO') or
            (UpperCase(FCargo) = 'MECANICO') or
            (FEspecialidade <> '');
end;

{ TFuncionarioDAO }

constructor TFuncionarioDAO.Create;
begin
  inherited Create('tb_funcionario');
end;

procedure TFuncionarioDAO.MapearParaObjeto(qry: TFDQuery; AObj: TFuncionarioModel);
begin
  AObj.ID             := qry.FieldByName('id').AsInteger;
  AObj.Nome           := qry.FieldByName('nome').AsString;
  AObj.CPF            := qry.FieldByName('cpf').AsString;
  AObj.RG             := qry.FieldByName('rg').AsString;
  AObj.Cargo          := qry.FieldByName('cargo').AsString;
  AObj.Especialidade  := qry.FieldByName('especialidade').AsString;
  AObj.Email          := qry.FieldByName('email').AsString;
  AObj.Fone           := qry.FieldByName('fone').AsString;
  AObj.Celular        := qry.FieldByName('celular').AsString;
  AObj.CEP            := qry.FieldByName('cep').AsString;
  AObj.Logradouro     := qry.FieldByName('logradouro').AsString;
  AObj.Numero         := qry.FieldByName('numero').AsString;
  AObj.Complemento    := qry.FieldByName('complemento').AsString;
  AObj.Bairro         := qry.FieldByName('bairro').AsString;
  AObj.Cidade         := qry.FieldByName('cidade').AsString;
  AObj.Estado         := qry.FieldByName('estado').AsString;
  AObj.Salario        := qry.FieldByName('salario').AsCurrency;
  AObj.ComissaoPct    := qry.FieldByName('comissao_pct').AsFloat;
  AObj.Ativo          := qry.FieldByName('ativo').AsBoolean;
  AObj.DtCriacao      := qry.FieldByName('dt_criacao').AsDateTime;

  if not qry.FieldByName('id_usuario').IsNull then
    AObj.IdUsuario := qry.FieldByName('id_usuario').AsInteger;
  if not qry.FieldByName('nascimento').IsNull then
    AObj.Nascimento := qry.FieldByName('nascimento').AsDateTime;
  if not qry.FieldByName('dt_admissao').IsNull then
    AObj.DtAdmissao := qry.FieldByName('dt_admissao').AsDateTime;
  if not qry.FieldByName('dt_demissao').IsNull then
    AObj.DtDemissao := qry.FieldByName('dt_demissao').AsDateTime;
end;

procedure TFuncionarioDAO.MapearParaQuery(AObj: TFuncionarioModel; qry: TFDQuery);
begin
  qry.ParamByName('nome').AsString           := Trim(AObj.Nome);
  qry.ParamByName('cpf').AsString            := AObj.CPF;
  qry.ParamByName('rg').AsString             := AObj.RG;
  qry.ParamByName('cargo').AsString          := AObj.Cargo;
  qry.ParamByName('especialidade').AsString  := AObj.Especialidade;
  qry.ParamByName('email').AsString          := AObj.Email;
  qry.ParamByName('fone').AsString           := AObj.Fone;
  qry.ParamByName('celular').AsString        := AObj.Celular;
  qry.ParamByName('cep').AsString            := AObj.CEP;
  qry.ParamByName('logradouro').AsString     := AObj.Logradouro;
  qry.ParamByName('numero').AsString         := AObj.Numero;
  qry.ParamByName('complemento').AsString    := AObj.Complemento;
  qry.ParamByName('bairro').AsString         := AObj.Bairro;
  qry.ParamByName('cidade').AsString         := AObj.Cidade;
  qry.ParamByName('estado').AsString         := AObj.Estado;
  qry.ParamByName('salario').AsCurrency      := AObj.Salario;
  qry.ParamByName('comissao_pct').AsFloat    := AObj.ComissaoPct;
  qry.ParamByName('ativo').AsInteger         := IfThen(AObj.Ativo, 1, 0);

  if AObj.IdUsuario > 0 then
    qry.ParamByName('id_usuario').AsInteger := AObj.IdUsuario
  else
    qry.ParamByName('id_usuario').Clear;

  if AObj.Nascimento > 0 then
    qry.ParamByName('nascimento').AsDateTime := AObj.Nascimento
  else
    qry.ParamByName('nascimento').Clear;

  if AObj.DtAdmissao > 0 then
    qry.ParamByName('dt_admissao').AsDateTime := AObj.DtAdmissao
  else
    qry.ParamByName('dt_admissao').Clear;

  if AObj.DtDemissao > 0 then
    qry.ParamByName('dt_demissao').AsDateTime := AObj.DtDemissao
  else
    qry.ParamByName('dt_demissao').Clear;
end;

function TFuncionarioDAO.QueryParaLista(qry: TFDQuery): TObjectList<TFuncionarioModel>;
var
  obj: TFuncionarioModel;
begin
  Result := TObjectList<TFuncionarioModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TFuncionarioModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TFuncionarioDAO.Inserir(AObj: TFuncionarioModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_funcionario ' +
    '  (id_usuario, nome, cpf, rg, nascimento, cargo, especialidade, ' +
    '   email, fone, celular, cep, logradouro, numero, complemento, ' +
    '   bairro, cidade, estado, salario, comissao_pct, ' +
    '   dt_admissao, dt_demissao, ativo) ' +
    'VALUES ' +
    '  (:id_usuario, :nome, :cpf, :rg, :nascimento, :cargo, :especialidade, ' +
    '   :email, :fone, :celular, :cep, :logradouro, :numero, :complemento, ' +
    '   :bairro, :cidade, :estado, :salario, :comissao_pct, ' +
    '   :dt_admissao, :dt_demissao, :ativo)';
begin
  Result := 0;
  qry := CriarQuery;
  try
    qry.SQL.Text := SQL;
    MapearParaQuery(AObj, qry);
    qry.ExecSQL;
    Result := qry.Connection.GetLastAutoGenValue('');
    AObj.ID := Result;
  finally
    qry.Free;
  end;
end;

function TFuncionarioDAO.Atualizar(AObj: TFuncionarioModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_funcionario SET ' +
    '  id_usuario = :id_usuario, nome = :nome, cpf = :cpf, rg = :rg, ' +
    '  nascimento = :nascimento, cargo = :cargo, especialidade = :especialidade, ' +
    '  email = :email, fone = :fone, celular = :celular, ' +
    '  cep = :cep, logradouro = :logradouro, numero = :numero, ' +
    '  complemento = :complemento, bairro = :bairro, cidade = :cidade, ' +
    '  estado = :estado, salario = :salario, comissao_pct = :comissao_pct, ' +
    '  dt_admissao = :dt_admissao, dt_demissao = :dt_demissao, ativo = :ativo ' +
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

function TFuncionarioDAO.BuscarPorNome(const ANome: string): TObjectList<TFuncionarioModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_funcionario ' +
      'WHERE ativo = 1 AND nome LIKE :nome ' +
      'ORDER BY nome LIMIT 100';
    qry.ParamByName('nome').AsString := '%' + ANome + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TFuncionarioDAO.BuscarPorCPF(const ACPF: string): TFuncionarioModel;
var
  qry: TFDQuery;
  cpfLimpo: string;
begin
  Result := nil;
  cpfLimpo := ACPF.Replace('.','').Replace('-','').Replace(' ','');
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_funcionario ' +
      'WHERE REPLACE(REPLACE(cpf,''.'',''''),''-'','''') = :cpf LIMIT 1';
    qry.ParamByName('cpf').AsString := cpfLimpo;
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TFuncionarioModel.Create;
      MapearParaObjeto(qry, Result);
    end;
  finally
    qry.Free;
  end;
end;

function TFuncionarioDAO.ListarMecanicos: TObjectList<TFuncionarioModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_funcionario ' +
      'WHERE ativo = 1 ' +
      'AND (UPPER(cargo) LIKE ''%MECANICO%'' OR UPPER(cargo) LIKE ''%MECÂNICO%'' ' +
      '     OR especialidade IS NOT NULL AND especialidade <> '''') ' +
      'ORDER BY nome';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TFuncionarioDAO.PesquisarGeral(const ATexto: string): TObjectList<TFuncionarioModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_funcionario WHERE ativo = 1 ' +
      'AND (nome LIKE :t OR cpf LIKE :t OR cargo LIKE :t ' +
      '     OR especialidade LIKE :t OR celular LIKE :t) ' +
      'ORDER BY nome LIMIT 100';
    qry.ParamByName('t').AsString := '%' + ATexto + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TFuncionarioDAO.CPFJaCadastrado(const ACPF: string;
  AIdIgnorar: TID): Boolean;
var
  func: TFuncionarioModel;
begin
  Result := False;
  if ACPF = '' then Exit;
  func := BuscarPorCPF(ACPF);
  if Assigned(func) then
  begin
    Result := (AIdIgnorar = 0) or (func.ID <> AIdIgnorar);
    func.Free;
  end;
end;

end.
