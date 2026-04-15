unit uServicoModel;
{
  NoMe Oficina - Model e DAO de Serviços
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

  { TServicoModel - Representa a entidade Serviço }
  TServicoModel = class(TModelBase)
  private
    FIdCategoria    : TID;
    FCodigo         : string;
    FNome           : string;
    FDescricao      : string;
    FValor          : Currency;
    FTempoMinutos   : Integer;
    FGarantiaDias   : Integer;
    FDtCriacao      : TDateTime;
    // Campos de exibição (joins)
    FNomeCategoria  : string;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    function TempoFormatado: string;
    property IdCategoria    : TID       read FIdCategoria    write FIdCategoria;
    property Codigo         : string    read FCodigo         write FCodigo;
    property Nome           : string    read FNome           write FNome;
    property Descricao      : string    read FDescricao      write FDescricao;
    property Valor          : Currency  read FValor          write FValor;
    property TempoMinutos   : Integer   read FTempoMinutos   write FTempoMinutos;
    property GarantiaDias   : Integer   read FGarantiaDias   write FGarantiaDias;
    property DtCriacao      : TDateTime read FDtCriacao      write FDtCriacao;
    property NomeCategoria  : string    read FNomeCategoria  write FNomeCategoria;
  end;

  { TServicoDAO - Acesso a dados para Serviços }
  TServicoDAO = class(TDAOBase<TServicoModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TServicoModel); override;
    procedure MapearParaQuery(AObj: TServicoModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TServicoModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TServicoModel): TID; override;
    function Atualizar(AObj: TServicoModel): Boolean; override;
    function BuscarPorCodigo(const ACodigo: string): TServicoModel;
    function BuscarPorNome(const ANome: string): TObjectList<TServicoModel>;
    function ListarPorCategoria(AIdCategoria: TID): TObjectList<TServicoModel>;
    function PesquisarGeral(const ATexto: string): TObjectList<TServicoModel>;
    function ListarTodosComCategoria(AAtivo: Boolean = True): TObjectList<TServicoModel>;
  end;

implementation

{ TServicoModel }

constructor TServicoModel.Create;
begin
  inherited Create;
  FValor := 0;
  FTempoMinutos := 0;
  FGarantiaDias := 90;
  FDtCriacao := Now;
end;

procedure TServicoModel.DoValidar;
begin
  CampoObrigatorio(FNome, 'Nome');
  TamanhoMaximo(FNome, 150, 'Nome do Serviço');
  TamanhoMaximo(FCodigo, 30, 'Código');

  if FValor < 0 then
    AdicionarErro('Valor', 'O valor do serviço não pode ser negativo.');

  if FTempoMinutos < 0 then
    AdicionarErro('TempoMinutos', 'O tempo estimado não pode ser negativo.');

  if FGarantiaDias < 0 then
    AdicionarErro('GarantiaDias', 'Os dias de garantia não podem ser negativos.');
end;

function TServicoModel.TempoFormatado: string;
var
  h, m: Integer;
begin
  if FTempoMinutos <= 0 then
    Result := '-'
  else
  begin
    h := FTempoMinutos div 60;
    m := FTempoMinutos mod 60;
    if h > 0 then
      Result := Format('%dh%02dmin', [h, m])
    else
      Result := Format('%dmin', [m]);
  end;
end;

{ TServicoDAO }

constructor TServicoDAO.Create;
begin
  inherited Create('tb_servico');
end;

procedure TServicoDAO.MapearParaObjeto(qry: TFDQuery; AObj: TServicoModel);
begin
  AObj.ID            := qry.FieldByName('id').AsInteger;
  AObj.Codigo        := qry.FieldByName('codigo').AsString;
  AObj.Nome          := qry.FieldByName('nome').AsString;
  AObj.Descricao     := qry.FieldByName('descricao').AsString;
  AObj.Valor         := qry.FieldByName('valor').AsCurrency;
  AObj.TempoMinutos  := qry.FieldByName('tempo_minutos').AsInteger;
  AObj.GarantiaDias  := qry.FieldByName('garantia_dias').AsInteger;
  AObj.Ativo         := qry.FieldByName('ativo').AsBoolean;
  AObj.DtCriacao     := qry.FieldByName('dt_criacao').AsDateTime;

  if not qry.FieldByName('id_categoria').IsNull then
    AObj.IdCategoria := qry.FieldByName('id_categoria').AsInteger;

  // Campo de join (opcional)
  if qry.FindField('nome_categoria') <> nil then
    AObj.NomeCategoria := qry.FieldByName('nome_categoria').AsString;
end;

procedure TServicoDAO.MapearParaQuery(AObj: TServicoModel; qry: TFDQuery);
begin
  qry.ParamByName('codigo').AsString         := Trim(AObj.Codigo);
  qry.ParamByName('nome').AsString           := Trim(AObj.Nome);
  qry.ParamByName('descricao').AsString      := AObj.Descricao;
  qry.ParamByName('valor').AsCurrency        := AObj.Valor;
  qry.ParamByName('tempo_minutos').AsInteger := AObj.TempoMinutos;
  qry.ParamByName('garantia_dias').AsInteger := AObj.GarantiaDias;
  qry.ParamByName('ativo').AsInteger         := IfThen(AObj.Ativo, 1, 0);

  if AObj.IdCategoria > 0 then
    qry.ParamByName('id_categoria').AsInteger := AObj.IdCategoria
  else
    qry.ParamByName('id_categoria').Clear;
end;

function TServicoDAO.QueryParaLista(qry: TFDQuery): TObjectList<TServicoModel>;
var
  obj: TServicoModel;
begin
  Result := TObjectList<TServicoModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TServicoModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TServicoDAO.Inserir(AObj: TServicoModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_servico ' +
    '  (id_categoria, codigo, nome, descricao, valor, ' +
    '   tempo_minutos, garantia_dias, ativo) ' +
    'VALUES ' +
    '  (:id_categoria, :codigo, :nome, :descricao, :valor, ' +
    '   :tempo_minutos, :garantia_dias, :ativo)';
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

function TServicoDAO.Atualizar(AObj: TServicoModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_servico SET ' +
    '  id_categoria = :id_categoria, codigo = :codigo, nome = :nome, ' +
    '  descricao = :descricao, valor = :valor, tempo_minutos = :tempo_minutos, ' +
    '  garantia_dias = :garantia_dias, ativo = :ativo ' +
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

function TServicoDAO.BuscarPorCodigo(const ACodigo: string): TServicoModel;
var
  qry: TFDQuery;
begin
  Result := nil;
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT s.*, c.nome AS nome_categoria ' +
      'FROM tb_servico s ' +
      'LEFT JOIN tb_categoria c ON c.id = s.id_categoria ' +
      'WHERE s.codigo = :codigo LIMIT 1';
    qry.ParamByName('codigo').AsString := Trim(ACodigo);
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TServicoModel.Create;
      MapearParaObjeto(qry, Result);
    end;
  finally
    qry.Free;
  end;
end;

function TServicoDAO.BuscarPorNome(const ANome: string): TObjectList<TServicoModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT s.*, c.nome AS nome_categoria ' +
      'FROM tb_servico s ' +
      'LEFT JOIN tb_categoria c ON c.id = s.id_categoria ' +
      'WHERE s.ativo = 1 AND s.nome LIKE :nome ' +
      'ORDER BY s.nome LIMIT 100';
    qry.ParamByName('nome').AsString := '%' + ANome + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TServicoDAO.ListarPorCategoria(AIdCategoria: TID): TObjectList<TServicoModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT s.*, c.nome AS nome_categoria ' +
      'FROM tb_servico s ' +
      'LEFT JOIN tb_categoria c ON c.id = s.id_categoria ' +
      'WHERE s.ativo = 1 AND s.id_categoria = :id_cat ' +
      'ORDER BY s.nome';
    qry.ParamByName('id_cat').AsInteger := AIdCategoria;
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TServicoDAO.PesquisarGeral(const ATexto: string): TObjectList<TServicoModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT s.*, c.nome AS nome_categoria ' +
      'FROM tb_servico s ' +
      'LEFT JOIN tb_categoria c ON c.id = s.id_categoria ' +
      'WHERE s.ativo = 1 ' +
      'AND (s.nome LIKE :t OR s.codigo LIKE :t OR s.descricao LIKE :t) ' +
      'ORDER BY s.nome LIMIT 100';
    qry.ParamByName('t').AsString := '%' + ATexto + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TServicoDAO.ListarTodosComCategoria(AAtivo: Boolean): TObjectList<TServicoModel>;
var
  qry: TFDQuery;
  filtro: string;
begin
  if AAtivo then filtro := 'WHERE s.ativo = 1 '
  else filtro := '';

  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT s.*, c.nome AS nome_categoria ' +
      'FROM tb_servico s ' +
      'LEFT JOIN tb_categoria c ON c.id = s.id_categoria ' +
      filtro +
      'ORDER BY c.nome, s.nome';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

end.
