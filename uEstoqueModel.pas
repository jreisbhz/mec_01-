unit uEstoqueModel;
{
  NoMe Oficina - Model e DAO de Movimentação de Estoque
  Padrão MVC — Camada Model
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.Math, System.Variants, System.StrUtils,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  uModelBase, uConexaoDB;

type

  TTipoMovimento = (tmEntrada, tmSaida, tmAjuste);
  TOrigemMovimento = (omCompra, omOS, omAjuste, omDevolucao, omInventario);

  { TEstoqueMovtoModel - Representa uma movimentação de estoque }
  TEstoqueMovtoModel = class(TModelBase)
  private
    FIdPeca       : TID;
    FIdUsuario    : TID;
    FTipo         : TTipoMovimento;
    FOrigem       : TOrigemMovimento;
    FIdReferencia : TID;
    FQuantidade   : Double;
    FCustoUnit    : Currency;
    FPrecoUnit    : Currency;
    FSaldoApos    : Double;
    FObservacao   : string;
    FDtMovto      : TDateTime;
    // Campos de exibição
    FNomePeca     : string;
    FCodigoPeca   : string;
    FNomeUsuario  : string;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    function TipoStr: string;
    function OrigemStr: string;
    property IdPeca       : TID              read FIdPeca       write FIdPeca;
    property IdUsuario    : TID              read FIdUsuario    write FIdUsuario;
    property Tipo         : TTipoMovimento   read FTipo         write FTipo;
    property Origem       : TOrigemMovimento read FOrigem       write FOrigem;
    property IdReferencia : TID              read FIdReferencia write FIdReferencia;
    property Quantidade   : Double           read FQuantidade   write FQuantidade;
    property CustoUnit    : Currency         read FCustoUnit    write FCustoUnit;
    property PrecoUnit    : Currency         read FPrecoUnit    write FPrecoUnit;
    property SaldoApos    : Double           read FSaldoApos    write FSaldoApos;
    property Observacao   : string           read FObservacao   write FObservacao;
    property DtMovto      : TDateTime        read FDtMovto      write FDtMovto;
    property NomePeca     : string           read FNomePeca     write FNomePeca;
    property CodigoPeca   : string           read FCodigoPeca   write FCodigoPeca;
    property NomeUsuario  : string           read FNomeUsuario  write FNomeUsuario;
  end;

  { TEstoqueDAO - Acesso a dados para Movimentação de Estoque }
  TEstoqueDAO = class
  private
    FDB: TConexaoDB;
    function CriarQuery: TFDQuery;
    function MapearMovto(qry: TFDQuery): TEstoqueMovtoModel;
  public
    constructor Create;
    // Movimentações
    function EntradaEstoque(AIdPeca: TID; AQtd: Double;
      ACusto: Currency; AOrigem: TOrigemMovimento;
      AIdRef: TID; AIdUsuario: TID; const AObs: string = ''): Boolean;
    function SaidaEstoque(AIdPeca: TID; AQtd: Double;
      AOrigem: TOrigemMovimento; AIdRef: TID;
      AIdUsuario: TID; const AObs: string = ''): Boolean;
    function AjusteEstoque(AIdPeca: TID; AQtdNova: Double;
      AIdUsuario: TID; const AObs: string = ''): Boolean;
    // Consultas
    function ListarMovimentos(AIdPeca: TID; ALimit: Integer = 50): TObjectList<TEstoqueMovtoModel>;
    function ListarMovimentosPeriodo(ADtIni, ADtFim: TDate): TObjectList<TEstoqueMovtoModel>;
    function SaldoAtual(AIdPeca: TID): Double;
  end;

implementation

{ TEstoqueMovtoModel }

constructor TEstoqueMovtoModel.Create;
begin
  inherited Create;
  FTipo := tmEntrada;
  FOrigem := omAjuste;
  FQuantidade := 0;
  FCustoUnit := 0;
  FPrecoUnit := 0;
  FSaldoApos := 0;
  FDtMovto := Now;
end;

procedure TEstoqueMovtoModel.DoValidar;
begin
  if FIdPeca <= 0 then
    AdicionarErro('Peca', 'Selecione uma peça.');
  if FQuantidade <= 0 then
    AdicionarErro('Quantidade', 'A quantidade deve ser maior que zero.');
end;

function TEstoqueMovtoModel.TipoStr: string;
begin
  case FTipo of
    tmEntrada: Result := 'E';
    tmSaida:   Result := 'S';
    tmAjuste:  Result := 'A';
  else
    Result := 'A';
  end;
end;

function TEstoqueMovtoModel.OrigemStr: string;
begin
  case FOrigem of
    omCompra:     Result := 'COMPRA';
    omOS:         Result := 'OS';
    omAjuste:     Result := 'AJUSTE';
    omDevolucao:  Result := 'DEVOLUCAO';
    omInventario: Result := 'INVENTARIO';
  else
    Result := 'AJUSTE';
  end;
end;

{ TEstoqueDAO }

constructor TEstoqueDAO.Create;
begin
  inherited Create;
  FDB := TConexaoDB.GetInstance;
end;

function TEstoqueDAO.CriarQuery: TFDQuery;
begin
  Result := FDB.CriarQuery;
end;

function TEstoqueDAO.MapearMovto(qry: TFDQuery): TEstoqueMovtoModel;
begin
  Result := TEstoqueMovtoModel.Create;
  Result.ID          := qry.FieldByName('id').AsInteger;
  Result.IdPeca      := qry.FieldByName('id_peca').AsInteger;
  Result.Quantidade  := qry.FieldByName('quantidade').AsFloat;
  Result.CustoUnit   := qry.FieldByName('custo_unit').AsCurrency;
  Result.PrecoUnit   := qry.FieldByName('preco_unit').AsCurrency;
  Result.SaldoApos   := qry.FieldByName('saldo_apos').AsFloat;
  Result.Observacao  := qry.FieldByName('observacao').AsString;
  Result.DtMovto     := qry.FieldByName('dt_movto').AsDateTime;

  if not qry.FieldByName('id_usuario').IsNull then
    Result.IdUsuario := qry.FieldByName('id_usuario').AsInteger;
  if not qry.FieldByName('id_referencia').IsNull then
    Result.IdReferencia := qry.FieldByName('id_referencia').AsInteger;

  // Tipo
  case AnsiIndexStr(qry.FieldByName('tipo').AsString, ['E','S','A']) of
    0: Result.Tipo := tmEntrada;
    1: Result.Tipo := tmSaida;
    2: Result.Tipo := tmAjuste;
  end;

  // Origem
  case AnsiIndexStr(qry.FieldByName('origem').AsString,
    ['COMPRA','OS','AJUSTE','DEVOLUCAO','INVENTARIO']) of
    0: Result.Origem := omCompra;
    1: Result.Origem := omOS;
    2: Result.Origem := omAjuste;
    3: Result.Origem := omDevolucao;
    4: Result.Origem := omInventario;
  end;

  // Campos de join (opcionais)
  if qry.FindField('nome_peca') <> nil then
    Result.NomePeca := qry.FieldByName('nome_peca').AsString;
  if qry.FindField('codigo_peca') <> nil then
    Result.CodigoPeca := qry.FieldByName('codigo_peca').AsString;
  if qry.FindField('nome_usuario') <> nil then
    Result.NomeUsuario := qry.FieldByName('nome_usuario').AsString;
end;

function TEstoqueDAO.SaldoAtual(AIdPeca: TID): Double;
var
  v: Variant;
begin
  v := FDB.ExecutarScalar(Format(
    'SELECT qtd_estoque FROM tb_peca WHERE id = %d', [AIdPeca]));
  if VarIsNull(v) then Result := 0
  else Result := Double(v);
end;

function TEstoqueDAO.EntradaEstoque(AIdPeca: TID; AQtd: Double;
  ACusto: Currency; AOrigem: TOrigemMovimento;
  AIdRef: TID; AIdUsuario: TID; const AObs: string): Boolean;
var
  qry: TFDQuery;
  saldoAtual, saldoNovo: Double;
  origemStr: string;
begin
  Result := False;
  case AOrigem of
    omCompra:     origemStr := 'COMPRA';
    omDevolucao:  origemStr := 'DEVOLUCAO';
    omInventario: origemStr := 'INVENTARIO';
  else
    origemStr := 'AJUSTE';
  end;

  FDB.IniciarTransacao;
  try
    saldoAtual := Self.SaldoAtual(AIdPeca);
    saldoNovo := saldoAtual + AQtd;

    qry := CriarQuery;
    try
      qry.SQL.Text :=
        'INSERT INTO tb_estoque_movto ' +
        '  (id_peca, id_usuario, tipo, origem, id_referencia, ' +
        '   quantidade, custo_unit, saldo_apos, observacao) ' +
        'VALUES ' +
        '  (:id_peca, :id_usuario, ''E'', :origem, :id_ref, ' +
        '   :qtd, :custo, :saldo, :obs)';
      qry.ParamByName('id_peca').AsInteger := AIdPeca;
      qry.ParamByName('id_usuario').AsInteger := AIdUsuario;
      qry.ParamByName('origem').AsString := origemStr;
      qry.ParamByName('qtd').AsFloat := AQtd;
      qry.ParamByName('custo').AsCurrency := ACusto;
      qry.ParamByName('saldo').AsFloat := saldoNovo;
      qry.ParamByName('obs').AsString := AObs;
      if AIdRef > 0 then
        qry.ParamByName('id_ref').AsInteger := AIdRef
      else
        qry.ParamByName('id_ref').Clear;
      qry.ExecSQL;
    finally
      qry.Free;
    end;

    // Atualizar saldo na peça
    FDB.ExecutarSQL(Format(
      'UPDATE tb_peca SET qtd_estoque = %.3f WHERE id = %d',
      [saldoNovo, AIdPeca], TFormatSettings.Invariant));

    // Atualizar custo médio (média ponderada)
    if ACusto > 0 then
      FDB.ExecutarSQL(Format(
        'UPDATE tb_peca SET custo_medio = ' +
        '  ((custo_medio * (%.3f)) + (%.4f * %.3f)) / %.3f ' +
        'WHERE id = %d',
        [saldoAtual, Double(ACusto), AQtd, saldoNovo, AIdPeca],
        TFormatSettings.Invariant));

    FDB.Commit;
    Result := True;
  except
    FDB.Rollback;
    raise;
  end;
end;

function TEstoqueDAO.SaidaEstoque(AIdPeca: TID; AQtd: Double;
  AOrigem: TOrigemMovimento; AIdRef: TID;
  AIdUsuario: TID; const AObs: string): Boolean;
var
  qry: TFDQuery;
  saldoAtual, saldoNovo: Double;
  origemStr: string;
begin
  Result := False;
  case AOrigem of
    omOS:         origemStr := 'OS';
    omDevolucao:  origemStr := 'DEVOLUCAO';
  else
    origemStr := 'AJUSTE';
  end;

  saldoAtual := Self.SaldoAtual(AIdPeca);
  if saldoAtual < AQtd then
    raise Exception.Create('Saldo insuficiente em estoque.');

  saldoNovo := saldoAtual - AQtd;

  FDB.IniciarTransacao;
  try
    qry := CriarQuery;
    try
      qry.SQL.Text :=
        'INSERT INTO tb_estoque_movto ' +
        '  (id_peca, id_usuario, tipo, origem, id_referencia, ' +
        '   quantidade, saldo_apos, observacao) ' +
        'VALUES ' +
        '  (:id_peca, :id_usuario, ''S'', :origem, :id_ref, ' +
        '   :qtd, :saldo, :obs)';
      qry.ParamByName('id_peca').AsInteger := AIdPeca;
      qry.ParamByName('id_usuario').AsInteger := AIdUsuario;
      qry.ParamByName('origem').AsString := origemStr;
      qry.ParamByName('qtd').AsFloat := AQtd;
      qry.ParamByName('saldo').AsFloat := saldoNovo;
      qry.ParamByName('obs').AsString := AObs;
      if AIdRef > 0 then
        qry.ParamByName('id_ref').AsInteger := AIdRef
      else
        qry.ParamByName('id_ref').Clear;
      qry.ExecSQL;
    finally
      qry.Free;
    end;

    FDB.ExecutarSQL(Format(
      'UPDATE tb_peca SET qtd_estoque = %.3f WHERE id = %d',
      [saldoNovo, AIdPeca], TFormatSettings.Invariant));

    FDB.Commit;
    Result := True;
  except
    FDB.Rollback;
    raise;
  end;
end;

function TEstoqueDAO.AjusteEstoque(AIdPeca: TID; AQtdNova: Double;
  AIdUsuario: TID; const AObs: string): Boolean;
var
  qry: TFDQuery;
  saldoAtual, diferenca: Double;
  tipo: string;
begin
  Result := False;
  saldoAtual := Self.SaldoAtual(AIdPeca);
  diferenca := AQtdNova - saldoAtual;

  if diferenca > 0 then tipo := 'E'
  else if diferenca < 0 then tipo := 'S'
  else Exit(True); // Sem mudança

  FDB.IniciarTransacao;
  try
    qry := CriarQuery;
    try
      qry.SQL.Text :=
        'INSERT INTO tb_estoque_movto ' +
        '  (id_peca, id_usuario, tipo, origem, quantidade, saldo_apos, observacao) ' +
        'VALUES ' +
        '  (:id_peca, :id_usuario, :tipo, ''INVENTARIO'', :qtd, :saldo, :obs)';
      qry.ParamByName('id_peca').AsInteger := AIdPeca;
      qry.ParamByName('id_usuario').AsInteger := AIdUsuario;
      qry.ParamByName('tipo').AsString := tipo;
      qry.ParamByName('qtd').AsFloat := Abs(diferenca);
      qry.ParamByName('saldo').AsFloat := AQtdNova;
      qry.ParamByName('obs').AsString :=
        IfThen(AObs <> '', AObs,
          Format('Ajuste de inventário: %.3f → %.3f', [saldoAtual, AQtdNova]));
      qry.ExecSQL;
    finally
      qry.Free;
    end;

    FDB.ExecutarSQL(Format(
      'UPDATE tb_peca SET qtd_estoque = %.3f WHERE id = %d',
      [AQtdNova, AIdPeca], TFormatSettings.Invariant));

    FDB.Commit;
    Result := True;
  except
    FDB.Rollback;
    raise;
  end;
end;

function TEstoqueDAO.ListarMovimentos(AIdPeca: TID;
  ALimit: Integer): TObjectList<TEstoqueMovtoModel>;
var
  qry: TFDQuery;
begin
  Result := TObjectList<TEstoqueMovtoModel>.Create(True);
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT m.*, p.nome AS nome_peca, p.codigo AS codigo_peca, ' +
      '  u.nome AS nome_usuario ' +
      'FROM tb_estoque_movto m ' +
      'JOIN tb_peca p ON p.id = m.id_peca ' +
      'LEFT JOIN tb_usuario u ON u.id = m.id_usuario ' +
      'WHERE m.id_peca = :id_peca ' +
      'ORDER BY m.dt_movto DESC LIMIT :lim';
    qry.ParamByName('id_peca').AsInteger := AIdPeca;
    qry.ParamByName('lim').AsInteger := ALimit;
    qry.Open;
    while not qry.Eof do
    begin
      Result.Add(MapearMovto(qry));
      qry.Next;
    end;
  finally
    qry.Free;
  end;
end;

function TEstoqueDAO.ListarMovimentosPeriodo(ADtIni,
  ADtFim: TDate): TObjectList<TEstoqueMovtoModel>;
var
  qry: TFDQuery;
begin
  Result := TObjectList<TEstoqueMovtoModel>.Create(True);
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT m.*, p.nome AS nome_peca, p.codigo AS codigo_peca, ' +
      '  u.nome AS nome_usuario ' +
      'FROM tb_estoque_movto m ' +
      'JOIN tb_peca p ON p.id = m.id_peca ' +
      'LEFT JOIN tb_usuario u ON u.id = m.id_usuario ' +
      'WHERE DATE(m.dt_movto) BETWEEN :dt_ini AND :dt_fim ' +
      'ORDER BY m.dt_movto DESC';
    qry.ParamByName('dt_ini').AsDate := ADtIni;
    qry.ParamByName('dt_fim').AsDate := ADtFim;
    qry.Open;
    while not qry.Eof do
    begin
      Result.Add(MapearMovto(qry));
      qry.Next;
    end;
  finally
    qry.Free;
  end;
end;

end.
