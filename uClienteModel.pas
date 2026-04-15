unit uClienteModel;
{
  NoMe Oficina - Model e DAO de Clientes
  Padrão MVC — Camada Model
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.Variants, System.Math,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  uModelBase, uConexaoDB;

type

  { TClienteModel - Representa a entidade Cliente }
  TClienteModel = class(TModelBase)
  private
    FTipoPessoa  : string;   // 'F' = Física, 'J' = Jurídica
    FNome        : string;
    FCpfCnpj     : string;
    FRgIe        : string;
    FNascimento  : TDate;
    FSexo        : string;
    FEmail       : string;
    FFone        : string;
    FCelular     : string;
    FCEP         : string;
    FLogradouro  : string;
    FNumero      : string;
    FComplemento : string;
    FBairro      : string;
    FCidade      : string;
    FEstado      : string;
    FObservacao  : string;
    FDtCriacao   : TDateTime;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    function NomeExibicao: string;
    function DocumentoFormatado: string;
    property TipoPessoa  : string    read FTipoPessoa  write FTipoPessoa;
    property Nome        : string    read FNome        write FNome;
    property CpfCnpj     : string    read FCpfCnpj     write FCpfCnpj;
    property RgIe        : string    read FRgIe        write FRgIe;
    property Nascimento  : TDate     read FNascimento  write FNascimento;
    property Sexo        : string    read FSexo        write FSexo;
    property Email       : string    read FEmail       write FEmail;
    property Fone        : string    read FFone        write FFone;
    property Celular     : string    read FCelular     write FCelular;
    property CEP         : string    read FCEP         write FCEP;
    property Logradouro  : string    read FLogradouro  write FLogradouro;
    property Numero      : string    read FNumero      write FNumero;
    property Complemento : string    read FComplemento write FComplemento;
    property Bairro      : string    read FBairro      write FBairro;
    property Cidade      : string    read FCidade      write FCidade;
    property Estado      : string    read FEstado      write FEstado;
    property Observacao  : string    read FObservacao  write FObservacao;
    property DtCriacao   : TDateTime read FDtCriacao   write FDtCriacao;
  end;

  { TClienteDAO - Acesso a dados para Clientes }
  TClienteDAO = class(TDAOBase<TClienteModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TClienteModel); override;
    procedure MapearParaQuery(AObj: TClienteModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TClienteModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TClienteModel): TID; override;
    function Atualizar(AObj: TClienteModel): Boolean; override;
    function BuscarPorNome(const ANome: string): TObjectList<TClienteModel>;
    function BuscarPorCpfCnpj(const ADoc: string): TClienteModel;
    function BuscarPorFone(const AFone: string): TObjectList<TClienteModel>;
    function PesquisarGeral(const ATexto: string): TObjectList<TClienteModel>;
    function TotalVeiculos(AIdCliente: TID): Integer;
    function TotalOS(AIdCliente: TID): Integer;
  end;

implementation

{ TClienteModel }

constructor TClienteModel.Create;
begin
  inherited Create;
  FTipoPessoa := 'F';
  FNascimento := 0;
  FDtCriacao  := Now;
end;

procedure TClienteModel.DoValidar;
begin
  CampoObrigatorio(FNome, 'Nome');
  TamanhoMaximo(FNome, 150, 'Nome');
  TamanhoMaximo(FEmail, 150, 'E-mail');
  TamanhoMaximo(FCelular, 20, 'Celular');

  if (FTipoPessoa <> 'F') and (FTipoPessoa <> 'J') then
    AdicionarErro('TipoPessoa', 'Tipo de pessoa inválido. Use F ou J.');

  if FEmail <> '' then
    if Pos('@', FEmail) = 0 then
      AdicionarErro('Email', 'E-mail inválido.');
end;

function TClienteModel.NomeExibicao: string;
begin
  if FTipoPessoa = 'J' then
    Result := FNome  // Razão social
  else
    Result := FNome;
end;

function TClienteModel.DocumentoFormatado: string;
var
  s: string;
begin
  s := FCpfCnpj.Replace('.','').Replace('-','').Replace('/','').Replace(' ','');
  if (FTipoPessoa = 'F') and (Length(s) = 11) then
    Result := Format('%s.%s.%s-%s',
      [Copy(s,1,3), Copy(s,4,3), Copy(s,7,3), Copy(s,10,2)])
  else if (FTipoPessoa = 'J') and (Length(s) = 14) then
    Result := Format('%s.%s.%s/%s-%s',
      [Copy(s,1,2), Copy(s,3,3), Copy(s,6,3), Copy(s,9,4), Copy(s,13,2)])
  else
    Result := FCpfCnpj;
end;

{ TClienteDAO }

constructor TClienteDAO.Create;
begin
  inherited Create('tb_cliente');
end;

procedure TClienteDAO.MapearParaObjeto(qry: TFDQuery; AObj: TClienteModel);
begin
  AObj.ID          := qry.FieldByName('id').AsInteger;
  AObj.TipoPessoa  := qry.FieldByName('tipo_pessoa').AsString;
  AObj.Nome        := qry.FieldByName('nome').AsString;
  AObj.CpfCnpj     := qry.FieldByName('cpf_cnpj').AsString;
  AObj.RgIe        := qry.FieldByName('rg_ie').AsString;
  AObj.Email       := qry.FieldByName('email').AsString;
  AObj.Fone        := qry.FieldByName('fone').AsString;
  AObj.Celular     := qry.FieldByName('celular').AsString;
  AObj.CEP         := qry.FieldByName('cep').AsString;
  AObj.Logradouro  := qry.FieldByName('logradouro').AsString;
  AObj.Numero      := qry.FieldByName('numero').AsString;
  AObj.Complemento := qry.FieldByName('complemento').AsString;
  AObj.Bairro      := qry.FieldByName('bairro').AsString;
  AObj.Cidade      := qry.FieldByName('cidade').AsString;
  AObj.Estado      := qry.FieldByName('estado').AsString;
  AObj.Observacao  := qry.FieldByName('observacao').AsString;
  AObj.Ativo       := qry.FieldByName('ativo').AsBoolean;
  AObj.DtCriacao   := qry.FieldByName('dt_criacao').AsDateTime;

  if not qry.FieldByName('nascimento').IsNull then
    AObj.Nascimento := qry.FieldByName('nascimento').AsDateTime;
  if not qry.FieldByName('sexo').IsNull then
    AObj.Sexo := qry.FieldByName('sexo').AsString;
end;

procedure TClienteDAO.MapearParaQuery(AObj: TClienteModel; qry: TFDQuery);
begin
  qry.ParamByName('tipo_pessoa').AsString   := AObj.TipoPessoa;
  qry.ParamByName('nome').AsString          := Trim(AObj.Nome);
  qry.ParamByName('cpf_cnpj').AsString      := AObj.CpfCnpj;
  qry.ParamByName('rg_ie').AsString         := AObj.RgIe;
  qry.ParamByName('email').AsString         := AObj.Email;
  qry.ParamByName('fone').AsString          := AObj.Fone;
  qry.ParamByName('celular').AsString       := AObj.Celular;
  qry.ParamByName('cep').AsString           := AObj.CEP;
  qry.ParamByName('logradouro').AsString    := AObj.Logradouro;
  qry.ParamByName('numero').AsString        := AObj.Numero;
  qry.ParamByName('complemento').AsString   := AObj.Complemento;
  qry.ParamByName('bairro').AsString        := AObj.Bairro;
  qry.ParamByName('cidade').AsString        := AObj.Cidade;
  qry.ParamByName('estado').AsString        := AObj.Estado;
  qry.ParamByName('observacao').AsString    := AObj.Observacao;
  qry.ParamByName('ativo').AsInteger        := IfThen(AObj.Ativo, 1, 0);

  if AObj.Nascimento > 0 then
    qry.ParamByName('nascimento').AsDateTime := AObj.Nascimento
  else
    qry.ParamByName('nascimento').Clear;

  if AObj.Sexo <> '' then
    qry.ParamByName('sexo').AsString := AObj.Sexo
  else
    qry.ParamByName('sexo').Clear;
end;

function TClienteDAO.QueryParaLista(qry: TFDQuery): TObjectList<TClienteModel>;
var
  obj: TClienteModel;
begin
  Result := TObjectList<TClienteModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TClienteModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TClienteDAO.Inserir(AObj: TClienteModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_cliente ' +
    '  (tipo_pessoa, nome, cpf_cnpj, rg_ie, nascimento, sexo, email, ' +
    '   fone, celular, cep, logradouro, numero, complemento, bairro, ' +
    '   cidade, estado, observacao, ativo) ' +
    'VALUES ' +
    '  (:tipo_pessoa, :nome, :cpf_cnpj, :rg_ie, :nascimento, :sexo, :email, ' +
    '   :fone, :celular, :cep, :logradouro, :numero, :complemento, :bairro, ' +
    '   :cidade, :estado, :observacao, :ativo)';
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

function TClienteDAO.Atualizar(AObj: TClienteModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_cliente SET ' +
    '  tipo_pessoa = :tipo_pessoa, nome = :nome, cpf_cnpj = :cpf_cnpj, ' +
    '  rg_ie = :rg_ie, nascimento = :nascimento, sexo = :sexo, ' +
    '  email = :email, fone = :fone, celular = :celular, ' +
    '  cep = :cep, logradouro = :logradouro, numero = :numero, ' +
    '  complemento = :complemento, bairro = :bairro, cidade = :cidade, ' +
    '  estado = :estado, observacao = :observacao, ativo = :ativo ' +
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

function TClienteDAO.BuscarPorNome(const ANome: string): TObjectList<TClienteModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_cliente ' +
      'WHERE ativo = 1 AND nome LIKE :nome ' +
      'ORDER BY nome LIMIT 100';
    qry.ParamByName('nome').AsString := '%' + ANome + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TClienteDAO.BuscarPorCpfCnpj(const ADoc: string): TClienteModel;
var
  qry: TFDQuery;
  docLimpo: string;
begin
  Result := nil;
  docLimpo := ADoc.Replace('.','').Replace('-','').Replace('/','').Replace(' ','');
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_cliente ' +
      'WHERE REPLACE(REPLACE(REPLACE(cpf_cnpj,''.'',''''),''-'',''''),''/'','''') = :doc ' +
      'LIMIT 1';
    qry.ParamByName('doc').AsString := docLimpo;
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TClienteModel.Create;
      MapearParaObjeto(qry, Result);
    end;
  finally
    qry.Free;
  end;
end;

function TClienteDAO.BuscarPorFone(const AFone: string): TObjectList<TClienteModel>;
var
  qry: TFDQuery;
  foneLimpo: string;
begin
  foneLimpo := AFone.Replace('(','').Replace(')','').Replace('-','').Replace(' ','');
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_cliente WHERE ativo = 1 ' +
      'AND (REPLACE(REPLACE(fone,''('',''''),''-'','''') LIKE :f ' +
      '  OR REPLACE(REPLACE(celular,''('',''''),''-'','''') LIKE :f) ' +
      'ORDER BY nome LIMIT 50';
    qry.ParamByName('f').AsString := '%' + foneLimpo + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TClienteDAO.PesquisarGeral(const ATexto: string): TObjectList<TClienteModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_cliente WHERE ativo = 1 ' +
      'AND (nome LIKE :t OR cpf_cnpj LIKE :t ' +
      '     OR fone LIKE :t OR celular LIKE :t OR email LIKE :t) ' +
      'ORDER BY nome LIMIT 100';
    qry.ParamByName('t').AsString := '%' + ATexto + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TClienteDAO.TotalVeiculos(AIdCliente: TID): Integer;
begin
  Result := ContarRegistros(
    Format('id_cliente = %d AND ativo = 1', [AIdCliente]));
end;

function TClienteDAO.TotalOS(AIdCliente: TID): Integer;
var
  v: Variant;
begin
  v := FDB.ExecutarScalar(
    Format('SELECT COUNT(*) FROM tb_os WHERE id_cliente = %d', [AIdCliente]));
  if VarIsNull(v) then Result := 0
  else Result := Integer(v);
end;

end.
