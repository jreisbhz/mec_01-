unit uCategoriaModel;
{
  NoMe Oficina - Model e DAO de Categorias (Serviço / Peça)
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

  TTipoCategoria = (tcServico, tcPeca);

  { TCategoriaModel - Representa a entidade Categoria }
  TCategoriaModel = class(TModelBase)
  private
    FTipo      : TTipoCategoria;
    FNome      : string;
    FDescricao : string;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    function TipoStr: string;
    property Tipo      : TTipoCategoria read FTipo      write FTipo;
    property Nome      : string         read FNome      write FNome;
    property Descricao : string         read FDescricao write FDescricao;
  end;

  { TCategoriaDAO - Acesso a dados para Categorias }
  TCategoriaDAO = class(TDAOBase<TCategoriaModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TCategoriaModel); override;
    procedure MapearParaQuery(AObj: TCategoriaModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TCategoriaModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TCategoriaModel): TID; override;
    function Atualizar(AObj: TCategoriaModel): Boolean; override;
    function ListarPorTipo(ATipo: TTipoCategoria): TObjectList<TCategoriaModel>;
    function ListarServicos: TObjectList<TCategoriaModel>;
    function ListarPecas: TObjectList<TCategoriaModel>;
  end;

implementation

{ TCategoriaModel }

constructor TCategoriaModel.Create;
begin
  inherited Create;
  FTipo := tcServico;
end;

procedure TCategoriaModel.DoValidar;
begin
  CampoObrigatorio(FNome, 'Nome');
  TamanhoMaximo(FNome, 100, 'Nome');
  TamanhoMaximo(FDescricao, 255, 'Descrição');
end;

function TCategoriaModel.TipoStr: string;
begin
  case FTipo of
    tcServico: Result := 'SERVICO';
    tcPeca:    Result := 'PECA';
  else
    Result := 'SERVICO';
  end;
end;

{ TCategoriaDAO }

constructor TCategoriaDAO.Create;
begin
  inherited Create('tb_categoria');
end;

procedure TCategoriaDAO.MapearParaObjeto(qry: TFDQuery; AObj: TCategoriaModel);
begin
  AObj.ID        := qry.FieldByName('id').AsInteger;
  AObj.Nome      := qry.FieldByName('nome').AsString;
  AObj.Descricao := qry.FieldByName('descricao').AsString;
  AObj.Ativo     := qry.FieldByName('ativo').AsBoolean;

  if qry.FieldByName('tipo').AsString = 'PECA' then
    AObj.Tipo := tcPeca
  else
    AObj.Tipo := tcServico;
end;

procedure TCategoriaDAO.MapearParaQuery(AObj: TCategoriaModel; qry: TFDQuery);
begin
  qry.ParamByName('tipo').AsString      := AObj.TipoStr;
  qry.ParamByName('nome').AsString      := Trim(AObj.Nome);
  qry.ParamByName('descricao').AsString := AObj.Descricao;
  qry.ParamByName('ativo').AsInteger    := IfThen(AObj.Ativo, 1, 0);
end;

function TCategoriaDAO.QueryParaLista(qry: TFDQuery): TObjectList<TCategoriaModel>;
var
  obj: TCategoriaModel;
begin
  Result := TObjectList<TCategoriaModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TCategoriaModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TCategoriaDAO.Inserir(AObj: TCategoriaModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_categoria (tipo, nome, descricao, ativo) ' +
    'VALUES (:tipo, :nome, :descricao, :ativo)';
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

function TCategoriaDAO.Atualizar(AObj: TCategoriaModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_categoria SET ' +
    '  tipo = :tipo, nome = :nome, descricao = :descricao, ativo = :ativo ' +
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

function TCategoriaDAO.ListarPorTipo(ATipo: TTipoCategoria): TObjectList<TCategoriaModel>;
var
  qry: TFDQuery;
  tipoStr: string;
begin
  if ATipo = tcPeca then tipoStr := 'PECA'
  else tipoStr := 'SERVICO';

  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_categoria ' +
      'WHERE tipo = :tipo AND ativo = 1 ORDER BY nome';
    qry.ParamByName('tipo').AsString := tipoStr;
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TCategoriaDAO.ListarServicos: TObjectList<TCategoriaModel>;
begin
  Result := ListarPorTipo(tcServico);
end;

function TCategoriaDAO.ListarPecas: TObjectList<TCategoriaModel>;
begin
  Result := ListarPorTipo(tcPeca);
end;

end.
