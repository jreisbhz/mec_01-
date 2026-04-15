unit uPecaModel;
{
  NoMe Oficina - Model e DAO de Peças / Estoque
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

  { TPecaModel - Representa a entidade Peça }
  TPecaModel = class(TModelBase)
  private
    FIdCategoria    : TID;
    FIdFornecedor   : TID;
    FIdUnidade      : TID;
    FCodigo         : string;
    FReferencia     : string;
    FNome           : string;
    FDescricao      : string;
    FLocalizacao    : string;
    FQtdEstoque     : Double;
    FQtdMinima      : Double;
    FQtdMaxima      : Double;
    FCustoMedio     : Currency;
    FPrecoVenda     : Currency;
    FMargemLucro    : Double;
    FDtCriacao      : TDateTime;
    // Campos de exibição (joins)
    FNomeCategoria  : string;
    FNomeFornecedor : string;
    FSiglaUnidade   : string;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    function EstoqueCritico: Boolean;
    function EstoqueExcesso: Boolean;
    function ValorEstoque: Currency;
    procedure CalcularPrecoVenda;
    property IdCategoria    : TID       read FIdCategoria    write FIdCategoria;
    property IdFornecedor   : TID       read FIdFornecedor   write FIdFornecedor;
    property IdUnidade      : TID       read FIdUnidade      write FIdUnidade;
    property Codigo         : string    read FCodigo         write FCodigo;
    property Referencia     : string    read FReferencia     write FReferencia;
    property Nome           : string    read FNome           write FNome;
    property Descricao      : string    read FDescricao      write FDescricao;
    property Localizacao    : string    read FLocalizacao    write FLocalizacao;
    property QtdEstoque     : Double    read FQtdEstoque     write FQtdEstoque;
    property QtdMinima      : Double    read FQtdMinima      write FQtdMinima;
    property QtdMaxima      : Double    read FQtdMaxima      write FQtdMaxima;
    property CustoMedio     : Currency  read FCustoMedio     write FCustoMedio;
    property PrecoVenda     : Currency  read FPrecoVenda     write FPrecoVenda;
    property MargemLucro    : Double    read FMargemLucro    write FMargemLucro;
    property DtCriacao      : TDateTime read FDtCriacao      write FDtCriacao;
    property NomeCategoria  : string    read FNomeCategoria  write FNomeCategoria;
    property NomeFornecedor : string    read FNomeFornecedor write FNomeFornecedor;
    property SiglaUnidade   : string    read FSiglaUnidade   write FSiglaUnidade;
  end;

  { TPecaDAO - Acesso a dados para Peças }
  TPecaDAO = class(TDAOBase<TPecaModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TPecaModel); override;
    procedure MapearParaQuery(AObj: TPecaModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TPecaModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TPecaModel): TID; override;
    function Atualizar(AObj: TPecaModel): Boolean; override;
    function BuscarPorCodigo(const ACodigo: string): TPecaModel;
    function BuscarPorNome(const ANome: string): TObjectList<TPecaModel>;
    function PesquisarGeral(const ATexto: string): TObjectList<TPecaModel>;
    function ListarEstoqueCritico: TObjectList<TPecaModel>;
    function ListarPorCategoria(AIdCategoria: TID): TObjectList<TPecaModel>;
    function ListarPorFornecedor(AIdFornecedor: TID): TObjectList<TPecaModel>;
    function ListarTodosComJoins(AAtivo: Boolean = True): TObjectList<TPecaModel>;
    function AtualizarEstoque(AID: TID; AQtd: Double): Boolean;
    function AtualizarCustoMedio(AID: TID; ACusto: Currency): Boolean;
  end;

implementation

{ TPecaModel }

constructor TPecaModel.Create;
begin
  inherited Create;
  FQtdEstoque := 0;
  FQtdMinima := 0;
  FQtdMaxima := 0;
  FCustoMedio := 0;
  FPrecoVenda := 0;
  FMargemLucro := 0;
  FDtCriacao := Now;
end;

procedure TPecaModel.DoValidar;
begin
  CampoObrigatorio(FNome, 'Nome');
  TamanhoMaximo(FNome, 150, 'Nome da Peça');
  TamanhoMaximo(FCodigo, 50, 'Código');
  TamanhoMaximo(FReferencia, 50, 'Referência');
  TamanhoMaximo(FLocalizacao, 50, 'Localização');

  if FPrecoVenda < 0 then
    AdicionarErro('PrecoVenda', 'O preço de venda não pode ser negativo.');
  if FCustoMedio < 0 then
    AdicionarErro('CustoMedio', 'O custo médio não pode ser negativo.');
  if FQtdMinima < 0 then
    AdicionarErro('QtdMinima', 'A quantidade mínima não pode ser negativa.');
  if (FMargemLucro < 0) or (FMargemLucro > 999) then
    AdicionarErro('MargemLucro', 'Margem de lucro inválida (0-999%).');
end;

function TPecaModel.EstoqueCritico: Boolean;
begin
  Result := (FQtdMinima > 0) and (FQtdEstoque <= FQtdMinima);
end;

function TPecaModel.EstoqueExcesso: Boolean;
begin
  Result := (FQtdMaxima > 0) and (FQtdEstoque > FQtdMaxima);
end;

function TPecaModel.ValorEstoque: Currency;
begin
  Result := FQtdEstoque * FCustoMedio;
end;

procedure TPecaModel.CalcularPrecoVenda;
begin
  if (FCustoMedio > 0) and (FMargemLucro > 0) then
    FPrecoVenda := FCustoMedio * (1 + FMargemLucro / 100);
end;

{ TPecaDAO }

constructor TPecaDAO.Create;
begin
  inherited Create('tb_peca');
end;

procedure TPecaDAO.MapearParaObjeto(qry: TFDQuery; AObj: TPecaModel);
begin
  AObj.ID            := qry.FieldByName('id').AsInteger;
  AObj.Codigo        := qry.FieldByName('codigo').AsString;
  AObj.Referencia    := qry.FieldByName('referencia').AsString;
  AObj.Nome          := qry.FieldByName('nome').AsString;
  AObj.Descricao     := qry.FieldByName('descricao').AsString;
  AObj.Localizacao   := qry.FieldByName('localizacao').AsString;
  AObj.QtdEstoque    := qry.FieldByName('qtd_estoque').AsFloat;
  AObj.QtdMinima     := qry.FieldByName('qtd_minima').AsFloat;
  AObj.QtdMaxima     := qry.FieldByName('qtd_maxima').AsFloat;
  AObj.CustoMedio    := qry.FieldByName('custo_medio').AsCurrency;
  AObj.PrecoVenda    := qry.FieldByName('preco_venda').AsCurrency;
  AObj.MargemLucro   := qry.FieldByName('margem_lucro').AsFloat;
  AObj.Ativo         := qry.FieldByName('ativo').AsBoolean;
  AObj.DtCriacao     := qry.FieldByName('dt_criacao').AsDateTime;

  if not qry.FieldByName('id_categoria').IsNull then
    AObj.IdCategoria := qry.FieldByName('id_categoria').AsInteger;
  if not qry.FieldByName('id_fornecedor').IsNull then
    AObj.IdFornecedor := qry.FieldByName('id_fornecedor').AsInteger;
  if not qry.FieldByName('id_unidade').IsNull then
    AObj.IdUnidade := qry.FieldByName('id_unidade').AsInteger;

  // Campos de join (opcionais)
  if qry.FindField('nome_categoria') <> nil then
    AObj.NomeCategoria := qry.FieldByName('nome_categoria').AsString;
  if qry.FindField('nome_fornecedor') <> nil then
    AObj.NomeFornecedor := qry.FieldByName('nome_fornecedor').AsString;
  if qry.FindField('sigla_unidade') <> nil then
    AObj.SiglaUnidade := qry.FieldByName('sigla_unidade').AsString;
end;

procedure TPecaDAO.MapearParaQuery(AObj: TPecaModel; qry: TFDQuery);
begin
  qry.ParamByName('codigo').AsString         := Trim(AObj.Codigo);
  qry.ParamByName('referencia').AsString     := AObj.Referencia;
  qry.ParamByName('nome').AsString           := Trim(AObj.Nome);
  qry.ParamByName('descricao').AsString      := AObj.Descricao;
  qry.ParamByName('localizacao').AsString    := AObj.Localizacao;
  qry.ParamByName('qtd_estoque').AsFloat     := AObj.QtdEstoque;
  qry.ParamByName('qtd_minima').AsFloat      := AObj.QtdMinima;
  qry.ParamByName('qtd_maxima').AsFloat      := AObj.QtdMaxima;
  qry.ParamByName('custo_medio').AsCurrency  := AObj.CustoMedio;
  qry.ParamByName('preco_venda').AsCurrency  := AObj.PrecoVenda;
  qry.ParamByName('margem_lucro').AsFloat    := AObj.MargemLucro;
  qry.ParamByName('ativo').AsInteger         := IfThen(AObj.Ativo, 1, 0);

  if AObj.IdCategoria > 0 then
    qry.ParamByName('id_categoria').AsInteger := AObj.IdCategoria
  else
    qry.ParamByName('id_categoria').Clear;

  if AObj.IdFornecedor > 0 then
    qry.ParamByName('id_fornecedor').AsInteger := AObj.IdFornecedor
  else
    qry.ParamByName('id_fornecedor').Clear;

  if AObj.IdUnidade > 0 then
    qry.ParamByName('id_unidade').AsInteger := AObj.IdUnidade
  else
    qry.ParamByName('id_unidade').Clear;
end;

function TPecaDAO.QueryParaLista(qry: TFDQuery): TObjectList<TPecaModel>;
var
  obj: TPecaModel;
begin
  Result := TObjectList<TPecaModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TPecaModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TPecaDAO.Inserir(AObj: TPecaModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_peca ' +
    '  (id_categoria, id_fornecedor, id_unidade, codigo, referencia, ' +
    '   nome, descricao, localizacao, qtd_estoque, qtd_minima, qtd_maxima, ' +
    '   custo_medio, preco_venda, margem_lucro, ativo) ' +
    'VALUES ' +
    '  (:id_categoria, :id_fornecedor, :id_unidade, :codigo, :referencia, ' +
    '   :nome, :descricao, :localizacao, :qtd_estoque, :qtd_minima, :qtd_maxima, ' +
    '   :custo_medio, :preco_venda, :margem_lucro, :ativo)';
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

function TPecaDAO.Atualizar(AObj: TPecaModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_peca SET ' +
    '  id_categoria = :id_categoria, id_fornecedor = :id_fornecedor, ' +
    '  id_unidade = :id_unidade, codigo = :codigo, referencia = :referencia, ' +
    '  nome = :nome, descricao = :descricao, localizacao = :localizacao, ' +
    '  qtd_estoque = :qtd_estoque, qtd_minima = :qtd_minima, ' +
    '  qtd_maxima = :qtd_maxima, custo_medio = :custo_medio, ' +
    '  preco_venda = :preco_venda, margem_lucro = :margem_lucro, ativo = :ativo ' +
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

function TPecaDAO.BuscarPorCodigo(const ACodigo: string): TPecaModel;
var
  qry: TFDQuery;
begin
  Result := nil;
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT p.*, c.nome AS nome_categoria, ' +
      '  f.razao_social AS nome_fornecedor, u.sigla AS sigla_unidade ' +
      'FROM tb_peca p ' +
      'LEFT JOIN tb_categoria c ON c.id = p.id_categoria ' +
      'LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor ' +
      'LEFT JOIN tb_unidade u ON u.id = p.id_unidade ' +
      'WHERE p.codigo = :codigo LIMIT 1';
    qry.ParamByName('codigo').AsString := Trim(ACodigo);
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TPecaModel.Create;
      MapearParaObjeto(qry, Result);
    end;
  finally
    qry.Free;
  end;
end;

function TPecaDAO.BuscarPorNome(const ANome: string): TObjectList<TPecaModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT p.*, c.nome AS nome_categoria, ' +
      '  f.razao_social AS nome_fornecedor, u.sigla AS sigla_unidade ' +
      'FROM tb_peca p ' +
      'LEFT JOIN tb_categoria c ON c.id = p.id_categoria ' +
      'LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor ' +
      'LEFT JOIN tb_unidade u ON u.id = p.id_unidade ' +
      'WHERE p.ativo = 1 AND p.nome LIKE :nome ' +
      'ORDER BY p.nome LIMIT 100';
    qry.ParamByName('nome').AsString := '%' + ANome + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TPecaDAO.PesquisarGeral(const ATexto: string): TObjectList<TPecaModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT p.*, c.nome AS nome_categoria, ' +
      '  f.razao_social AS nome_fornecedor, u.sigla AS sigla_unidade ' +
      'FROM tb_peca p ' +
      'LEFT JOIN tb_categoria c ON c.id = p.id_categoria ' +
      'LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor ' +
      'LEFT JOIN tb_unidade u ON u.id = p.id_unidade ' +
      'WHERE p.ativo = 1 ' +
      'AND (p.nome LIKE :t OR p.codigo LIKE :t OR p.referencia LIKE :t ' +
      '     OR p.localizacao LIKE :t) ' +
      'ORDER BY p.nome LIMIT 100';
    qry.ParamByName('t').AsString := '%' + ATexto + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TPecaDAO.ListarEstoqueCritico: TObjectList<TPecaModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT p.*, c.nome AS nome_categoria, ' +
      '  f.razao_social AS nome_fornecedor, u.sigla AS sigla_unidade ' +
      'FROM tb_peca p ' +
      'LEFT JOIN tb_categoria c ON c.id = p.id_categoria ' +
      'LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor ' +
      'LEFT JOIN tb_unidade u ON u.id = p.id_unidade ' +
      'WHERE p.ativo = 1 AND p.qtd_estoque <= p.qtd_minima AND p.qtd_minima > 0 ' +
      'ORDER BY (p.qtd_minima - p.qtd_estoque) DESC';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TPecaDAO.ListarPorCategoria(AIdCategoria: TID): TObjectList<TPecaModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT p.*, c.nome AS nome_categoria, ' +
      '  f.razao_social AS nome_fornecedor, u.sigla AS sigla_unidade ' +
      'FROM tb_peca p ' +
      'LEFT JOIN tb_categoria c ON c.id = p.id_categoria ' +
      'LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor ' +
      'LEFT JOIN tb_unidade u ON u.id = p.id_unidade ' +
      'WHERE p.ativo = 1 AND p.id_categoria = :id_cat ' +
      'ORDER BY p.nome';
    qry.ParamByName('id_cat').AsInteger := AIdCategoria;
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TPecaDAO.ListarPorFornecedor(AIdFornecedor: TID): TObjectList<TPecaModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT p.*, c.nome AS nome_categoria, ' +
      '  f.razao_social AS nome_fornecedor, u.sigla AS sigla_unidade ' +
      'FROM tb_peca p ' +
      'LEFT JOIN tb_categoria c ON c.id = p.id_categoria ' +
      'LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor ' +
      'LEFT JOIN tb_unidade u ON u.id = p.id_unidade ' +
      'WHERE p.ativo = 1 AND p.id_fornecedor = :id_forn ' +
      'ORDER BY p.nome';
    qry.ParamByName('id_forn').AsInteger := AIdFornecedor;
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TPecaDAO.ListarTodosComJoins(AAtivo: Boolean): TObjectList<TPecaModel>;
var
  qry: TFDQuery;
  filtro: string;
begin
  if AAtivo then filtro := 'WHERE p.ativo = 1 '
  else filtro := '';

  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT p.*, c.nome AS nome_categoria, ' +
      '  f.razao_social AS nome_fornecedor, u.sigla AS sigla_unidade ' +
      'FROM tb_peca p ' +
      'LEFT JOIN tb_categoria c ON c.id = p.id_categoria ' +
      'LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor ' +
      'LEFT JOIN tb_unidade u ON u.id = p.id_unidade ' +
      filtro +
      'ORDER BY p.nome';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TPecaDAO.AtualizarEstoque(AID: TID; AQtd: Double): Boolean;
begin
  Result := FDB.ExecutarSQL(
    Format('UPDATE tb_peca SET qtd_estoque = %.3f WHERE id = %d',
      [AQtd, AID], TFormatSettings.Invariant)) > 0;
end;

function TPecaDAO.AtualizarCustoMedio(AID: TID; ACusto: Currency): Boolean;
begin
  Result := FDB.ExecutarSQL(
    Format('UPDATE tb_peca SET custo_medio = %.4f WHERE id = %d',
      [Double(ACusto), AID], TFormatSettings.Invariant)) > 0;
end;

end.
