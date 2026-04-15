unit uOSModel;
{
  NoMe Oficina - Model e DAO de Ordem de Serviço (OS)
  Padrão MVC — Camada Model
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.Variants, System.StrUtils,
  FireDAC.Comp.Client,
  uModelBase, uConexaoDB;

type

  // Enumeradores de status
  TOSStatus = (ossAberta, ossEmAndamento, ossAguardandoPeca,
               ossAguardandoAprovacao, ossPronta, ossEntregue, ossCancelada);

  TOSPrioridade = (ospBaixa, ospNormal, ospAlta, ospUrgente);

  TStatusServico = (ssPendente, ssEmAndamento, ssConcluido, ssCancelado);

  // Auxiliares de conversão
  function OSStatusToStr(AStatus: TOSStatus): string;
  function StrToOSStatus(const AStr: string): TOSStatus;
  function OSPrioridadeToStr(APrior: TOSPrioridade): string;

type
  { TItemServicoOS - Item de serviço dentro de uma OS }
  TItemServicoOS = class
  public
    ID           : TID;
    IdOS         : TID;
    IdServico    : TID;
    IdMecanico   : TID;
    Descricao    : string;
    Quantidade   : Double;
    ValorUnit    : Currency;
    DescontoPct  : Double;
    ValorTotal   : Currency;
    Status       : TStatusServico;
    GarantiaDias : Integer;
    DtInicio     : TDateTime;
    DtConclusao  : TDateTime;
    Observacao   : string;
    // Campos de exibição (joins)
    NomeServico  : string;
    NomeMecanico : string;
    function ValorCalc: Currency;
  end;

  { TItemPecaOS - Item de peça dentro de uma OS }
  TItemPecaOS = class
  public
    ID           : TID;
    IdOS         : TID;
    IdPeca       : TID;
    Descricao    : string;
    Quantidade   : Double;
    ValorCusto   : Currency;
    ValorUnit    : Currency;
    DescontoPct  : Double;
    ValorTotal   : Currency;
    // Campos de exibição
    CodigoPeca   : string;
    NomePeca     : string;
    function ValorCalc: Currency;
  end;

  { TOSModel - Representa uma Ordem de Serviço completa }
  TOSModel = class(TModelBase)
  private
    FNumero          : string;
    FIdCliente       : TID;
    FIdVeiculo       : TID;
    FIdAtendente     : TID;
    FStatus          : TOSStatus;
    FPrioridade      : TOSPrioridade;
    FKmEntrada       : Integer;
    FKmSaida         : Integer;
    FDefeitoRelatado : string;
    FDiagnostico     : string;
    FObsInterna      : string;
    FObsCliente      : string;
    FPrevisaoEntrega : TDateTime;
    FDtAbertura      : TDateTime;
    FDtInicio        : TDateTime;
    FDtConclusao     : TDateTime;
    FDtEntrega       : TDateTime;
    FValorServicos   : Currency;
    FValorPecas      : Currency;
    FValorDesconto   : Currency;
    // Campos de exibição (joins)
    FNomeCliente     : string;
    FCelularCliente  : string;
    FDescVeiculo     : string;
    FPlaca           : string;
    FNomeAtendente   : string;
    // Itens
    FServicos        : TObjectList<TItemServicoOS>;
    FPecas           : TObjectList<TItemPecaOS>;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    destructor Destroy; override;
    function ValorTotal: Currency;
    function StatusDescricao: string;
    function PrioridadeDescricao: string;
    procedure RecalcularTotais;
    property Numero          : string         read FNumero          write FNumero;
    property IdCliente       : TID            read FIdCliente       write FIdCliente;
    property IdVeiculo       : TID            read FIdVeiculo       write FIdVeiculo;
    property IdAtendente     : TID            read FIdAtendente     write FIdAtendente;
    property Status          : TOSStatus      read FStatus          write FStatus;
    property Prioridade      : TOSPrioridade  read FPrioridade      write FPrioridade;
    property KmEntrada       : Integer        read FKmEntrada       write FKmEntrada;
    property KmSaida         : Integer        read FKmSaida         write FKmSaida;
    property DefeitoRelatado : string         read FDefeitoRelatado write FDefeitoRelatado;
    property Diagnostico     : string         read FDiagnostico     write FDiagnostico;
    property ObsInterna      : string         read FObsInterna      write FObsInterna;
    property ObsCliente      : string         read FObsCliente      write FObsCliente;
    property PrevisaoEntrega : TDateTime      read FPrevisaoEntrega write FPrevisaoEntrega;
    property DtAbertura      : TDateTime      read FDtAbertura      write FDtAbertura;
    property DtInicio        : TDateTime      read FDtInicio        write FDtInicio;
    property DtConclusao     : TDateTime      read FDtConclusao     write FDtConclusao;
    property DtEntrega       : TDateTime      read FDtEntrega       write FDtEntrega;
    property ValorServicos   : Currency       read FValorServicos   write FValorServicos;
    property ValorPecas      : Currency       read FValorPecas      write FValorPecas;
    property ValorDesconto   : Currency       read FValorDesconto   write FValorDesconto;
    property NomeCliente     : string         read FNomeCliente     write FNomeCliente;
    property CelularCliente  : string         read FCelularCliente  write FCelularCliente;
    property DescVeiculo     : string         read FDescVeiculo     write FDescVeiculo;
    property Placa           : string         read FPlaca           write FPlaca;
    property NomeAtendente   : string         read FNomeAtendente   write FNomeAtendente;
    property Servicos        : TObjectList<TItemServicoOS> read FServicos;
    property Pecas           : TObjectList<TItemPecaOS>   read FPecas;
  end;

  { TOSDAO - Acesso a dados de OS }
  TOSDAO = class(TDAOBase<TOSModel>)
  private
    procedure CarregarItensServico(AOS: TOSModel);
    procedure CarregarItensPeca(AOS: TOSModel);
    procedure SalvarItensServico(AOS: TOSModel);
    procedure SalvarItensPeca(AOS: TOSModel);
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TOSModel); override;
    procedure MapearParaQuery(AObj: TOSModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TOSModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TOSModel): TID; override;
    function Atualizar(AObj: TOSModel): Boolean; override;
    function BuscarCompleta(AID: TID): TOSModel;
    function GerarNumeroOS: string;
    function ListarPorStatus(AStatus: TOSStatus): TObjectList<TOSModel>;
    function ListarPorCliente(AIdCliente: TID): TObjectList<TOSModel>;
    function ListarAbertas: TObjectList<TOSModel>;
    function AlterarStatus(AID: TID; ANovoStatus: TOSStatus): Boolean;
    procedure AtualizarTotais(AID: TID);
    function ContarPorStatus: TArray<Integer>;
    function FaturamentoPeriodo(ADtIni, ADtFim: TDate): Currency;
  end;

implementation

{ Auxiliares }

function OSStatusToStr(AStatus: TOSStatus): string;
const
  STATUS: array[TOSStatus] of string = (
    'ABERTA','EM_ANDAMENTO','AGUARDANDO_PECA',
    'AGUARDANDO_APROVACAO','PRONTA','ENTREGUE','CANCELADA');
begin
  Result := STATUS[AStatus];
end;

function StrToOSStatus(const AStr: string): TOSStatus;
var
  s: TOSStatus;
begin
  Result := ossAberta;
  for s := Low(TOSStatus) to High(TOSStatus) do
    if OSStatusToStr(s) = AStr then
    begin
      Result := s;
      Break;
    end;
end;

function OSPrioridadeToStr(APrior: TOSPrioridade): string;
const
  PRIOR: array[TOSPrioridade] of string = ('BAIXA','NORMAL','ALTA','URGENTE');
begin
  Result := PRIOR[APrior];
end;

{ TItemServicoOS }

function TItemServicoOS.ValorCalc: Currency;
begin
  Result := Quantidade * ValorUnit * (1 - DescontoPct / 100);
end;

{ TItemPecaOS }

function TItemPecaOS.ValorCalc: Currency;
begin
  Result := Quantidade * ValorUnit * (1 - DescontoPct / 100);
end;

{ TOSModel }

constructor TOSModel.Create;
begin
  inherited Create;
  FStatus     := ossAberta;
  FPrioridade := ospNormal;
  FDtAbertura := Now;
  FServicos   := TObjectList<TItemServicoOS>.Create(True);
  FPecas      := TObjectList<TItemPecaOS>.Create(True);
end;

destructor TOSModel.Destroy;
begin
  FServicos.Free;
  FPecas.Free;
  inherited Destroy;
end;

procedure TOSModel.DoValidar;
begin
  if FIdCliente <= 0 then
    AdicionarErro('Cliente', 'Selecione um cliente para a OS.');
  if FIdVeiculo <= 0 then
    AdicionarErro('Veiculo', 'Selecione um veículo para a OS.');
  CampoObrigatorio(FDefeitoRelatado, 'Defeito Relatado');
end;

function TOSModel.ValorTotal: Currency;
begin
  Result := FValorServicos + FValorPecas - FValorDesconto;
end;

function TOSModel.StatusDescricao: string;
const
  DESC: array[TOSStatus] of string = (
    'Aberta','Em andamento','Aguard. peça',
    'Aguard. aprovação','Pronta','Entregue','Cancelada');
begin
  Result := DESC[FStatus];
end;

function TOSModel.PrioridadeDescricao: string;
const
  DESC: array[TOSPrioridade] of string = ('Baixa','Normal','Alta','Urgente');
begin
  Result := DESC[FPrioridade];
end;

procedure TOSModel.RecalcularTotais;
var
  sv: TItemServicoOS;
  pc: TItemPecaOS;
begin
  FValorServicos := 0;
  for sv in FServicos do
    FValorServicos := FValorServicos + sv.ValorCalc;

  FValorPecas := 0;
  for pc in FPecas do
    FValorPecas := FValorPecas + pc.ValorCalc;
end;

{ TOSDAO }

constructor TOSDAO.Create;
begin
  inherited Create('vw_os_resumo');  // Para listagem usa a view
end;

procedure TOSDAO.MapearParaObjeto(qry: TFDQuery; AObj: TOSModel);
begin
  AObj.ID              := qry.FieldByName('id').AsInteger;
  AObj.Numero          := qry.FieldByName('numero').AsString;
  AObj.IdCliente       := qry.FieldByName('id_cliente').AsInteger;
  AObj.IdVeiculo       := qry.FieldByName('id_veiculo').AsInteger;
  AObj.Status          := StrToOSStatus(qry.FieldByName('status').AsString);
  AObj.DefeitoRelatado := qry.FieldByName('defeito_relatado').AsString;
  AObj.ValorServicos   := qry.FieldByName('valor_servicos').AsCurrency;
  AObj.ValorPecas      := qry.FieldByName('valor_pecas').AsCurrency;
  AObj.ValorDesconto   := qry.FieldByName('valor_desconto').AsCurrency;
  AObj.DtAbertura      := qry.FieldByName('dt_abertura').AsDateTime;
  AObj.NomeCliente     := qry.FieldByName('cliente').AsString;

  // Campos opcionais (existem na view)
  if qry.FindField('placa') <> nil then
    AObj.Placa := qry.FieldByName('placa').AsString;
  if qry.FindField('veiculo') <> nil then
    AObj.DescVeiculo := qry.FieldByName('veiculo').AsString;
  if qry.FindField('previsao_entrega') <> nil then
    if not qry.FieldByName('previsao_entrega').IsNull then
      AObj.PrevisaoEntrega := qry.FieldByName('previsao_entrega').AsDateTime;
  if qry.FindField('prioridade') <> nil then
  begin
    case AnsiIndexStr(qry.FieldByName('prioridade').AsString,
      ['BAIXA','NORMAL','ALTA','URGENTE']) of
      0: AObj.Prioridade := ospBaixa;
      1: AObj.Prioridade := ospNormal;
      2: AObj.Prioridade := ospAlta;
      3: AObj.Prioridade := ospUrgente;
    end;
  end;
end;

procedure TOSDAO.MapearParaQuery(AObj: TOSModel; qry: TFDQuery);
begin
  qry.ParamByName('numero').AsString           := AObj.Numero;
  qry.ParamByName('id_cliente').AsInteger      := AObj.IdCliente;
  qry.ParamByName('id_veiculo').AsInteger      := AObj.IdVeiculo;
  qry.ParamByName('status').AsString           := OSStatusToStr(AObj.Status);
  qry.ParamByName('prioridade').AsString       := OSPrioridadeToStr(AObj.Prioridade);
  qry.ParamByName('km_entrada').AsInteger      := AObj.KmEntrada;
  qry.ParamByName('defeito_relatado').AsString := AObj.DefeitoRelatado;
  qry.ParamByName('diagnostico').AsString      := AObj.Diagnostico;
  qry.ParamByName('obs_interna').AsString      := AObj.ObsInterna;
  qry.ParamByName('obs_cliente').AsString      := AObj.ObsCliente;
  qry.ParamByName('valor_servicos').AsCurrency := AObj.ValorServicos;
  qry.ParamByName('valor_pecas').AsCurrency    := AObj.ValorPecas;
  qry.ParamByName('valor_desconto').AsCurrency := AObj.ValorDesconto;

  if AObj.IdAtendente > 0 then
    qry.ParamByName('id_atendente').AsInteger := AObj.IdAtendente
  else
    qry.ParamByName('id_atendente').Clear;

  if AObj.PrevisaoEntrega > 0 then
    qry.ParamByName('previsao_entrega').AsDateTime := AObj.PrevisaoEntrega
  else
    qry.ParamByName('previsao_entrega').Clear;
end;

function TOSDAO.QueryParaLista(qry: TFDQuery): TObjectList<TOSModel>;
var
  obj: TOSModel;
begin
  Result := TObjectList<TOSModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TOSModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TOSDAO.GerarNumeroOS: string;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text := 'CALL sp_proximo_numero_os(@numero)';
    qry.ExecSQL;
    Result := VarToStr(FDB.ExecutarScalar('SELECT @numero'));
  finally
    qry.Free;
  end;
end;

function TOSDAO.Inserir(AObj: TOSModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_os ' +
    '  (numero, id_cliente, id_veiculo, id_atendente, status, prioridade, ' +
    '   km_entrada, defeito_relatado, diagnostico, observacao_interna, ' +
    '   observacao_cliente, previsao_entrega, valor_servicos, ' +
    '   valor_pecas, valor_desconto) ' +
    'VALUES ' +
    '  (:numero, :id_cliente, :id_veiculo, :id_atendente, :status, :prioridade, ' +
    '   :km_entrada, :defeito_relatado, :diagnostico, :obs_interna, ' +
    '   :obs_cliente, :previsao_entrega, :valor_servicos, ' +
    '   :valor_pecas, :valor_desconto)';
begin
  Result := 0;
  if AObj.Numero = '' then
    AObj.Numero := GerarNumeroOS;

  FDB.IniciarTransacao;
  try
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
    if Result > 0 then
    begin
      SalvarItensServico(AObj);
      SalvarItensPeca(AObj);
    end;
    FDB.Commit;
  except
    FDB.Rollback;
    raise;
  end;
end;

function TOSDAO.Atualizar(AObj: TOSModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_os SET ' +
    '  id_atendente = :id_atendente, status = :status, ' +
    '  prioridade = :prioridade, km_entrada = :km_entrada, ' +
    '  defeito_relatado = :defeito_relatado, diagnostico = :diagnostico, ' +
    '  observacao_interna = :obs_interna, observacao_cliente = :obs_cliente, ' +
    '  previsao_entrega = :previsao_entrega, valor_servicos = :valor_servicos, ' +
    '  valor_pecas = :valor_pecas, valor_desconto = :valor_desconto ' +
    'WHERE id = :id';
begin
  FDB.IniciarTransacao;
  try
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
    // Regrava os itens (apaga e reinserere)
    FDB.ExecutarSQL(Format('DELETE FROM tb_os_servico WHERE id_os = %d', [AObj.ID]));
    FDB.ExecutarSQL(Format('DELETE FROM tb_os_peca    WHERE id_os = %d', [AObj.ID]));
    SalvarItensServico(AObj);
    SalvarItensPeca(AObj);
    FDB.Commit;
  except
    FDB.Rollback;
    raise;
  end;
end;

procedure TOSDAO.SalvarItensServico(AOS: TOSModel);
var
  qry: TFDQuery;
  sv: TItemServicoOS;
const
  SQL =
    'INSERT INTO tb_os_servico ' +
    '  (id_os, id_servico, id_mecanico, descricao, quantidade, ' +
    '   valor_unit, desconto_pct, status, garantia_dias, observacao) ' +
    'VALUES ' +
    '  (:id_os, :id_servico, :id_mecanico, :descricao, :quantidade, ' +
    '   :valor_unit, :desconto_pct, :status, :garantia_dias, :observacao)';
begin
  if AOS.Servicos.Count = 0 then Exit;
  qry := CriarQuery;
  try
    for sv in AOS.Servicos do
    begin
      if sv.Status = ssCancelado then Continue;
      qry.SQL.Text := SQL;
      qry.ParamByName('id_os').AsInteger        := AOS.ID;
      qry.ParamByName('descricao').AsString     := sv.Descricao;
      qry.ParamByName('quantidade').AsFloat     := sv.Quantidade;
      qry.ParamByName('valor_unit').AsCurrency  := sv.ValorUnit;
      qry.ParamByName('desconto_pct').AsFloat   := sv.DescontoPct;
      qry.ParamByName('garantia_dias').AsInteger:= sv.GarantiaDias;
      qry.ParamByName('observacao').AsString    := sv.Observacao;
      case sv.Status of
        ssPendente:    qry.ParamByName('status').AsString := 'PENDENTE';
        ssEmAndamento: qry.ParamByName('status').AsString := 'EM_ANDAMENTO';
        ssConcluido:   qry.ParamByName('status').AsString := 'CONCLUIDO';
        ssCancelado:   qry.ParamByName('status').AsString := 'CANCELADO';
      end;

      if sv.IdServico > 0 then
        qry.ParamByName('id_servico').AsInteger := sv.IdServico
      else
        qry.ParamByName('id_servico').Clear;

      if sv.IdMecanico > 0 then
        qry.ParamByName('id_mecanico').AsInteger := sv.IdMecanico
      else
        qry.ParamByName('id_mecanico').Clear;

      qry.ExecSQL;
    end;
  finally
    qry.Free;
  end;
end;

procedure TOSDAO.SalvarItensPeca(AOS: TOSModel);
var
  qry: TFDQuery;
  pc: TItemPecaOS;
const
  SQL =
    'INSERT INTO tb_os_peca ' +
    '  (id_os, id_peca, descricao, quantidade, valor_custo, valor_unit, desconto_pct) ' +
    'VALUES ' +
    '  (:id_os, :id_peca, :descricao, :quantidade, :valor_custo, :valor_unit, :desconto_pct)';
begin
  if AOS.Pecas.Count = 0 then Exit;
  qry := CriarQuery;
  try
    for pc in AOS.Pecas do
    begin
      qry.SQL.Text := SQL;
      qry.ParamByName('id_os').AsInteger       := AOS.ID;
      qry.ParamByName('descricao').AsString    := pc.Descricao;
      qry.ParamByName('quantidade').AsFloat    := pc.Quantidade;
      qry.ParamByName('valor_custo').AsCurrency:= pc.ValorCusto;
      qry.ParamByName('valor_unit').AsCurrency := pc.ValorUnit;
      qry.ParamByName('desconto_pct').AsFloat  := pc.DescontoPct;
      if pc.IdPeca > 0 then
        qry.ParamByName('id_peca').AsInteger := pc.IdPeca
      else
        qry.ParamByName('id_peca').Clear;
      qry.ExecSQL;
    end;
  finally
    qry.Free;
  end;
end;

procedure TOSDAO.CarregarItensServico(AOS: TOSModel);
var
  qry: TFDQuery;
  sv: TItemServicoOS;
begin
  AOS.Servicos.Clear;
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT s.*, srv.nome AS nome_servico, f.nome AS nome_mecanico ' +
      'FROM tb_os_servico s ' +
      'LEFT JOIN tb_servico srv ON srv.id = s.id_servico ' +
      'LEFT JOIN tb_funcionario f ON f.id = s.id_mecanico ' +
      'WHERE s.id_os = :id_os ORDER BY s.id';
    qry.ParamByName('id_os').AsInteger := AOS.ID;
    qry.Open;
    while not qry.Eof do
    begin
      sv := TItemServicoOS.Create;
      sv.ID           := qry.FieldByName('id').AsInteger;
      sv.IdOS         := AOS.ID;
      sv.IdServico    := qry.FieldByName('id_servico').AsInteger;
      sv.IdMecanico   := qry.FieldByName('id_mecanico').AsInteger;
      sv.Descricao    := qry.FieldByName('descricao').AsString;
      sv.Quantidade   := qry.FieldByName('quantidade').AsFloat;
      sv.ValorUnit    := qry.FieldByName('valor_unit').AsCurrency;
      sv.DescontoPct  := qry.FieldByName('desconto_pct').AsFloat;
      sv.ValorTotal   := qry.FieldByName('valor_total').AsCurrency;
      sv.GarantiaDias := qry.FieldByName('garantia_dias').AsInteger;
      sv.Observacao   := qry.FieldByName('observacao').AsString;
      sv.NomeServico  := qry.FieldByName('nome_servico').AsString;
      sv.NomeMecanico := qry.FieldByName('nome_mecanico').AsString;
      AOS.Servicos.Add(sv);
      qry.Next;
    end;
  finally
    qry.Free;
  end;
end;

procedure TOSDAO.CarregarItensPeca(AOS: TOSModel);
var
  qry: TFDQuery;
  pc: TItemPecaOS;
begin
  AOS.Pecas.Clear;
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT p.*, pe.codigo AS cod_peca, pe.nome AS nome_peca ' +
      'FROM tb_os_peca p ' +
      'LEFT JOIN tb_peca pe ON pe.id = p.id_peca ' +
      'WHERE p.id_os = :id_os ORDER BY p.id';
    qry.ParamByName('id_os').AsInteger := AOS.ID;
    qry.Open;
    while not qry.Eof do
    begin
      pc := TItemPecaOS.Create;
      pc.ID          := qry.FieldByName('id').AsInteger;
      pc.IdOS        := AOS.ID;
      pc.IdPeca      := qry.FieldByName('id_peca').AsInteger;
      pc.Descricao   := qry.FieldByName('descricao').AsString;
      pc.Quantidade  := qry.FieldByName('quantidade').AsFloat;
      pc.ValorCusto  := qry.FieldByName('valor_custo').AsCurrency;
      pc.ValorUnit   := qry.FieldByName('valor_unit').AsCurrency;
      pc.DescontoPct := qry.FieldByName('desconto_pct').AsFloat;
      pc.ValorTotal  := qry.FieldByName('valor_total').AsCurrency;
      pc.CodigoPeca  := qry.FieldByName('cod_peca').AsString;
      pc.NomePeca    := qry.FieldByName('nome_peca').AsString;
      AOS.Pecas.Add(pc);
      qry.Next;
    end;
  finally
    qry.Free;
  end;
end;

function TOSDAO.BuscarCompleta(AID: TID): TOSModel;
var
  qry: TFDQuery;
begin
  Result := nil;
  qry := CriarQuery;
  try
    qry.SQL.Text := 'SELECT * FROM tb_os WHERE id = :id LIMIT 1';
    qry.ParamByName('id').AsInteger := AID;
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TOSModel.Create;
      MapearParaObjeto(qry, Result);
      CarregarItensServico(Result);
      CarregarItensPeca(Result);
    end;
  finally
    qry.Free;
  end;
end;

function TOSDAO.ListarPorStatus(AStatus: TOSStatus): TObjectList<TOSModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM vw_os_resumo WHERE status = :status ORDER BY dt_abertura DESC';
    qry.ParamByName('status').AsString := OSStatusToStr(AStatus);
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TOSDAO.ListarPorCliente(AIdCliente: TID): TObjectList<TOSModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM vw_os_resumo WHERE id_cliente = :id ORDER BY dt_abertura DESC';
    qry.ParamByName('id').AsInteger := AIdCliente;
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TOSDAO.ListarAbertas: TObjectList<TOSModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM vw_os_resumo ' +
      'WHERE status NOT IN (''ENTREGUE'',''CANCELADA'') ' +
      'ORDER BY ' +
      '  CASE prioridade WHEN ''URGENTE'' THEN 1 WHEN ''ALTA'' THEN 2 ' +
      '  WHEN ''NORMAL'' THEN 3 ELSE 4 END, dt_abertura';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TOSDAO.AlterarStatus(AID: TID; ANovoStatus: TOSStatus): Boolean;
var
  campos: string;
begin
  campos := Format('status = ''%s''', [OSStatusToStr(ANovoStatus)]);
  case ANovoStatus of
    ossEmAndamento: campos := campos + ', dt_inicio = NOW()';
    ossPronta:      campos := campos + ', dt_conclusao = NOW()';
    ossEntregue:    campos := campos + ', dt_entrega = NOW()';
  end;
  Result := FDB.ExecutarSQL(
    Format('UPDATE tb_os SET %s WHERE id = %d', [campos, AID])) > 0;
end;

procedure TOSDAO.AtualizarTotais(AID: TID);
begin
  FDB.ExecutarSQL(Format(
    'UPDATE tb_os SET ' +
    '  valor_servicos = (SELECT COALESCE(SUM(valor_total),0) FROM tb_os_servico WHERE id_os = %0:d AND status <> ''CANCELADO''), ' +
    '  valor_pecas    = (SELECT COALESCE(SUM(valor_total),0) FROM tb_os_peca    WHERE id_os = %0:d) ' +
    'WHERE id = %0:d', [AID]));
end;

function TOSDAO.ContarPorStatus: TArray<Integer>;
var
  qry: TFDQuery;
  st: TOSStatus;
begin
  SetLength(Result, 7);
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT status, COUNT(*) AS qtd FROM tb_os ' +
      'WHERE status NOT IN (''CANCELADA'') ' +
      'GROUP BY status';
    qry.Open;
    while not qry.Eof do
    begin
      st := StrToOSStatus(qry.FieldByName('status').AsString);
      Result[Ord(st)] := qry.FieldByName('qtd').AsInteger;
      qry.Next;
    end;
  finally
    qry.Free;
  end;
end;

function TOSDAO.FaturamentoPeriodo(ADtIni, ADtFim: TDate): Currency;
var
  v: Variant;
begin
  v := FDB.ExecutarScalar(Format(
    'SELECT COALESCE(SUM(valor_total),0) FROM tb_os ' +
    'WHERE status = ''ENTREGUE'' ' +
    '  AND DATE(dt_entrega) BETWEEN ''%s'' AND ''%s''',
    [FormatDateTime('yyyy-mm-dd', ADtIni),
     FormatDateTime('yyyy-mm-dd', ADtFim)]));
  if VarIsNull(v) then Result := 0
  else Result := Currency(v);
end;

end.
