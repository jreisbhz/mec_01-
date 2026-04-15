unit uModelBase;
{
  NoMe Oficina - Classe Base para os Models (MVC)
  Todos os Models do sistema herdam desta classe.
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections, System.Variants,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  uConexaoDB;

type
  // Tipo base para IDs
  TID = Integer;

  // Record de erro de validação
  TValidationError = record
    Campo: string;
    Mensagem: string;
    constructor Create(const ACampo, AMensagem: string);
  end;

  // Lista de erros de validação
  TValidationErrors = TList<TValidationError>;

  { TModelBase - Classe ancestral de todos os Models }
  TModelBase = class abstract
  private
    FID: TID;
    FAtivo: Boolean;
    FErros: TValidationErrors;
  protected
    FDB: TConexaoDB;
    // Override nos descendentes para implementar validação
    procedure DoValidar; virtual;
    procedure AdicionarErro(const ACampo, AMensagem: string);
    function CampoObrigatorio(const AValor, ANome: string): Boolean;
    function TamanhoMaximo(const AValor: string; AMax: Integer;
      const ANome: string): Boolean;
  public
    constructor Create; virtual;
    destructor Destroy; override;
    function Validar: Boolean; virtual;
    function ErrosAsString: string;
    property ID: TID read FID write FID;
    property Ativo: Boolean read FAtivo write FAtivo;
    property Erros: TValidationErrors read FErros;
  end;

  { TDAOBase - Classe base para os Data Access Objects }
  TDAOBase<T: TModelBase> = class abstract
  protected
    FDB: TConexaoDB;
    FTabela: string;
    function CriarQuery: TFDQuery;
    function ExecutarSQL(const ASQL: string; AParams: TFDParams = nil): Integer;
    function QueryParaLista(qry: TFDQuery): TObjectList<T>; virtual; abstract;
    procedure MapearParaObjeto(qry: TFDQuery; AObj: T); virtual; abstract;
    procedure MapearParaQuery(AObj: T; qry: TFDQuery); virtual; abstract;
  public
    constructor Create(const ATabela: string); virtual;
    function BuscarPorID(AID: TID): T; virtual;
    function BuscarTodos(AAtivo: Boolean = True): TObjectList<T>; virtual;
    function Inserir(AObj: T): TID; virtual; abstract;
    function Atualizar(AObj: T): Boolean; virtual; abstract;
    function Excluir(AID: TID): Boolean; virtual;
    function ExcluirLogico(AID: TID): Boolean; virtual;
    function Existe(AID: TID): Boolean;
    function ContarRegistros(const AFiltro: string = ''): Integer;
  end;

  { TControllerBase - Classe base para os Controllers (MVC) }
  TControllerBase<T: TModelBase; D: TDAOBase<T>> = class abstract
  protected
    FDAO: D;
    FUltimoErro: string;
  public
    constructor Create; virtual;
    destructor Destroy; override;
    function Salvar(AObj: T): Boolean; virtual;
    function Excluir(AID: TID): Boolean; virtual;
    function BuscarPorID(AID: TID): T; virtual;
    function Listar(AAtivo: Boolean = True): TObjectList<T>; virtual;
    property UltimoErro: string read FUltimoErro;
  end;

implementation

{ TValidationError }

constructor TValidationError.Create(const ACampo, AMensagem: string);
begin
  Campo := ACampo;
  Mensagem := AMensagem;
end;

{ TModelBase }

constructor TModelBase.Create;
begin
  inherited Create;
  FID := 0;
  FAtivo := True;
  FErros := TValidationErrors.Create;
  FDB := TConexaoDB.GetInstance;
end;

destructor TModelBase.Destroy;
begin
  FErros.Free;
  inherited Destroy;
end;

procedure TModelBase.DoValidar;
begin
  // Implementado nos descendentes
end;

procedure TModelBase.AdicionarErro(const ACampo, AMensagem: string);
begin
  FErros.Add(TValidationError.Create(ACampo, AMensagem));
end;

function TModelBase.CampoObrigatorio(const AValor, ANome: string): Boolean;
begin
  Result := Trim(AValor) <> '';
  if not Result then
    AdicionarErro(ANome, Format('O campo "%s" é obrigatório.', [ANome]));
end;

function TModelBase.TamanhoMaximo(const AValor: string; AMax: Integer;
  const ANome: string): Boolean;
begin
  Result := Length(Trim(AValor)) <= AMax;
  if not Result then
    AdicionarErro(ANome,
      Format('O campo "%s" excede o tamanho máximo de %d caracteres.', [ANome, AMax]));
end;

function TModelBase.Validar: Boolean;
begin
  FErros.Clear;
  DoValidar;
  Result := FErros.Count = 0;
end;

function TModelBase.ErrosAsString: string;
var
  E: TValidationError;
  sb: TStringBuilder;
begin
  sb := TStringBuilder.Create;
  try
    for E in FErros do
      sb.AppendLine('• ' + E.Mensagem);
    Result := Trim(sb.ToString);
  finally
    sb.Free;
  end;
end;

{ TDAOBase<T> }

constructor TDAOBase<T>.Create(const ATabela: string);
begin
  inherited Create;
  FTabela := ATabela;
  FDB := TConexaoDB.GetInstance;
end;

function TDAOBase<T>.CriarQuery: TFDQuery;
begin
  Result := FDB.CriarQuery;
end;

function TDAOBase<T>.ExecutarSQL(const ASQL: string; AParams: TFDParams): Integer;
var
  qry: TFDQuery;
  i: Integer;
begin
  Result := 0;
  qry := CriarQuery;
  try
    qry.SQL.Text := ASQL;
    if Assigned(AParams) then
      for i := 0 to AParams.Count - 1 do
        qry.Params[i].Assign(AParams[i]);
    qry.ExecSQL;
    Result := qry.RowsAffected;
  finally
    qry.Free;
  end;
end;

function TDAOBase<T>.BuscarPorID(AID: TID): T;
var
  qry: TFDQuery;
begin
  Result := nil;
  qry := CriarQuery;
  try
    qry.SQL.Text := Format('SELECT * FROM %s WHERE id = :id LIMIT 1', [FTabela]);
    qry.ParamByName('id').AsInteger := AID;
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := T.Create;
      MapearParaObjeto(qry, Result);
    end;
  finally
    qry.Free;
  end;
end;

function TDAOBase<T>.BuscarTodos(AAtivo: Boolean): TObjectList<T>;
var
  qry: TFDQuery;
  filtroAtivo: string;
begin
  if AAtivo then
    filtroAtivo := ' WHERE ativo = 1'
  else
    filtroAtivo := '';

  qry := CriarQuery;
  try
    qry.SQL.Text := Format('SELECT * FROM %s%s ORDER BY id', [FTabela, filtroAtivo]);
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TDAOBase<T>.Excluir(AID: TID): Boolean;
begin
  Result := FDB.ExecutarSQL(
    Format('DELETE FROM %s WHERE id = %d', [FTabela, AID])) > 0;
end;

function TDAOBase<T>.ExcluirLogico(AID: TID): Boolean;
begin
  Result := FDB.ExecutarSQL(
    Format('UPDATE %s SET ativo = 0 WHERE id = %d', [FTabela, AID])) > 0;
end;

function TDAOBase<T>.Existe(AID: TID): Boolean;
var
  v: Variant;
begin
  v := FDB.ExecutarScalar(
    Format('SELECT COUNT(*) FROM %s WHERE id = %d', [FTabela, AID]));
  Result := (not VarIsNull(v)) and (Integer(v) > 0);
end;

function TDAOBase<T>.ContarRegistros(const AFiltro: string): Integer;
var
  sql: string;
  v: Variant;
begin
  sql := Format('SELECT COUNT(*) FROM %s', [FTabela]);
  if AFiltro <> '' then
    sql := sql + ' WHERE ' + AFiltro;
  v := FDB.ExecutarScalar(sql);
  if VarIsNull(v) then
    Result := 0
  else
    Result := Integer(v);
end;

{ TControllerBase<T,D> }

constructor TControllerBase<T, D>.Create;
begin
  inherited Create;
  // FDAO é criado nos descendentes
end;

destructor TControllerBase<T, D>.Destroy;
begin
  FDAO.Free;
  inherited Destroy;
end;

function TControllerBase<T, D>.Salvar(AObj: T): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    if not AObj.Validar then
    begin
      FUltimoErro := AObj.ErrosAsString;
      Exit;
    end;
    if AObj.ID = 0 then
      FDAO.Inserir(AObj)
    else
      FDAO.Atualizar(AObj);
    Result := True;
  except
    on E: Exception do
    begin
      FUltimoErro := E.Message;
      Result := False;
    end;
  end;
end;

function TControllerBase<T, D>.Excluir(AID: TID): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    Result := FDAO.ExcluirLogico(AID);
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TControllerBase<T, D>.BuscarPorID(AID: TID): T;
begin
  Result := FDAO.BuscarPorID(AID);
end;

function TControllerBase<T, D>.Listar(AAtivo: Boolean): TObjectList<T>;
begin
  Result := FDAO.BuscarTodos(AAtivo);
end;

end.
