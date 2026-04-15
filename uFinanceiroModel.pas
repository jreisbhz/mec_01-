unit uFinanceiroModel;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FireDAC.Comp.Client,
  uModelBase, uConexaoDB;

type
  { Status Financeiro }
  TStatusConta = (scAberto, scPagoParcial, scPago, scVencido, scCancelado);
  TFormaPagto = (fpDinheiro, fpDebito, fpCredito, fpPix, fpTransferencia, fpBoleto, fpCheque);
  TTipoCaixa = (tcEntrada, tcSaida);

  // Auxiliares
  function StrToStatusConta(AStatus: string): TStatusConta;
  function StatusContaToStr(AStatus: TStatusConta): string;

type
  { TContaReceberModel }
  TContaReceberModel = class(TModelBase)
  private
    FIdOS: TID;
    FIdCliente: TID;
    FDescricao: string;
    FValor: Currency;
    FValorPagarPago: Currency;
    FDtEmissao: TDate;
    FDtVencimento: TDate;
    FDtPagamento: TDate;
    FStatus: TStatusConta;
    FNomeCliente: string;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    property IdOS: TID read FIdOS write FIdOS;
    property IdCliente: TID read FIdCliente write FIdCliente;
    property Descricao: string read FDescricao write FDescricao;
    property Valor: Currency read FValor write FValor;
    property ValorPago: Currency read FValorPagarPago write FValorPagarPago;
    property DtEmissao: TDate read FDtEmissao write FDtEmissao;
    property DtVencimento: TDate read FDtVencimento write FDtVencimento;
    property DtPagamento: TDate read FDtPagamento write FDtPagamento;
    property Status: TStatusConta read FStatus write FStatus;
    property NomeCliente: string read FNomeCliente write FNomeCliente;
  end;

  { TContaPagarModel }
  TContaPagarModel = class(TModelBase)
  private
    FIdFornecedor: TID;
    FDescricao: string;
    FValor: Currency;
    FValorPago: Currency;
    FDtEmissao: TDate;
    FDtVencimento: TDate;
    FDtPagamento: TDate;
    FStatus: TStatusConta;
    FNomeFornecedor: string;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    property IdFornecedor: TID read FIdFornecedor write FIdFornecedor;
    property Descricao: string read FDescricao write FDescricao;
    property Valor: Currency read FValor write FValor;
    property ValorPago: Currency read FValorPago write FValorPago;
    property DtEmissao: TDate read FDtEmissao write FDtEmissao;
    property DtVencimento: TDate read FDtVencimento write FDtVencimento;
    property DtPagamento: TDate read FDtPagamento write FDtPagamento;
    property Status: TStatusConta read FStatus write FStatus;
    property NomeFornecedor: string read FNomeFornecedor write FNomeFornecedor;
  end;

  { TCaixaModel }
  TCaixaModel = class(TModelBase)
  private
    FIdUsuario: TID;
    FTipo: TTipoCaixa;
    FDescricao: string;
    FValor: Currency;
    FFormaPagto: TFormaPagto;
    FIdReceber: TID;
    FIdPagar: TID;
    FDtMovto: TDateTime;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    property IdUsuario: TID read FIdUsuario write FIdUsuario;
    property Tipo: TTipoCaixa read FTipo write FTipo;
    property Descricao: string read FDescricao write FDescricao;
    property Valor: Currency read FValor write FValor;
    property FormaPagto: TFormaPagto read FFormaPagto write FFormaPagto;
    property IdReceber: TID read FIdReceber write FIdReceber;
    property IdPagar: TID read FIdPagar write FIdPagar;
    property DtMovto: TDateTime read FDtMovto write FDtMovto;
  end;

  { DAOs }
  TContaReceberDAO = class(TDAOBase<TContaReceberModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TContaReceberModel); override;
    procedure MapearParaQuery(AObj: TContaReceberModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TContaReceberModel>; override;
  public
    constructor Create; reintroduce;
    function ListarGeral: TObjectList<TContaReceberModel>;
  end;

  TContaPagarDAO = class(TDAOBase<TContaPagarModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TContaPagarModel); override;
    procedure MapearParaQuery(AObj: TContaPagarModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TContaPagarModel>; override;
  public
    constructor Create; reintroduce;
    function ListarGeral: TObjectList<TContaPagarModel>;
  end;

implementation

{ Auxiliares }

const
  STR_STATUS_CONTA: array[TStatusConta] of string = ('ABERTO', 'PAGO_PARCIAL', 'PAGO', 'VENCIDO', 'CANCELADO');

function StatusContaToStr(AStatus: TStatusConta): string;
begin
  Result := STR_STATUS_CONTA[AStatus];
end;

function StrToStatusConta(AStatus: string): TStatusConta;
var s: TStatusConta;
begin
  Result := scAberto;
  for s := Low(TStatusConta) to High(TStatusConta) do
    if STR_STATUS_CONTA[s] = AStatus then Exit(s);
end;

{ TContaReceberModel }
constructor TContaReceberModel.Create;
begin
  inherited Create;
  FDtEmissao := Date;
  FDtVencimento := Date;
  FStatus := scAberto;
end;

procedure TContaReceberModel.DoValidar;
begin
  if FDescricao = '' then AdicionarErro('Descricao', 'Descrição inválida.');
  if FValor <= 0 then AdicionarErro('Valor', 'Valor tem que ser positivo.');
end;

{ TContaPagarModel }
constructor TContaPagarModel.Create;
begin
  inherited Create;
  FDtEmissao := Date;
  FDtVencimento := Date;
  FStatus := scAberto;
end;

procedure TContaPagarModel.DoValidar;
begin
  if FDescricao = '' then AdicionarErro('Descricao', 'Descrição inválida.');
  if FValor <= 0 then AdicionarErro('Valor', 'Valor tem que ser positivo.');
end;

{ TCaixaModel }
constructor TCaixaModel.Create;
begin
  inherited Create;
  FDtMovto := Now;
  FTipo := tcEntrada;
end;

procedure TCaixaModel.DoValidar;
begin
  if FDescricao = '' then AdicionarErro('Descricao', 'Descrição do caixa vazia.');
  if FValor <= 0 then AdicionarErro('Valor', 'Valor no caixa deve ser maior que zero.');
end;

{ TContaReceberDAO }
constructor TContaReceberDAO.Create;
begin
  inherited Create('tb_conta_receber');
end;

procedure TContaReceberDAO.MapearParaObjeto(qry: TFDQuery; AObj: TContaReceberModel);
begin
  AObj.ID := qry.FieldByName('id').AsInteger;
  AObj.IdCliente := qry.FieldByName('id_cliente').AsInteger;
  AObj.Descricao := qry.FieldByName('descricao').AsString;
  AObj.Valor := qry.FieldByName('valor').AsCurrency;
  AObj.ValorPago := qry.FieldByName('valor_pago').AsCurrency;
  AObj.DtEmissao := qry.FieldByName('dt_emissao').AsDateTime;
  AObj.DtVencimento := qry.FieldByName('dt_vencimento').AsDateTime;
  if not qry.FieldByName('dt_pagamento').IsNull then
    AObj.DtPagamento := qry.FieldByName('dt_pagamento').AsDateTime;
  AObj.Status := StrToStatusConta(qry.FieldByName('status').AsString);
  
  if qry.FindField('cliente') <> nil then
    AObj.NomeCliente := qry.FieldByName('cliente').AsString;
end;

procedure TContaReceberDAO.MapearParaQuery(AObj: TContaReceberModel; qry: TFDQuery);
begin
  qry.ParamByName('id_cliente').AsInteger := AObj.IdCliente;
  qry.ParamByName('descricao').AsString := AObj.Descricao;
  qry.ParamByName('valor').AsCurrency := AObj.Valor;
  qry.ParamByName('dt_emissao').AsDate := AObj.DtEmissao;
  qry.ParamByName('dt_vencimento').AsDate := AObj.DtVencimento;
  qry.ParamByName('status').AsString := StatusContaToStr(AObj.Status);
end;

function TContaReceberDAO.QueryParaLista(qry: TFDQuery): TObjectList<TContaReceberModel>;
var O: TContaReceberModel;
begin
  Result := TObjectList<TContaReceberModel>.Create(True);
  qry.First;
  while not qry.Eof do
  begin
    O := TContaReceberModel.Create;
    MapearParaObjeto(qry, O);
    Result.Add(O);
    qry.Next;
  end;
end;

function TContaReceberDAO.ListarGeral: TObjectList<TContaReceberModel>;
var qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text := 'SELECT r.*, c.nome as cliente FROM tb_conta_receber r LEFT JOIN tb_cliente c ON c.id = r.id_cliente ORDER BY r.dt_vencimento DESC';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

{ TContaPagarDAO }
constructor TContaPagarDAO.Create;
begin
  inherited Create('tb_conta_pagar');
end;

procedure TContaPagarDAO.MapearParaObjeto(qry: TFDQuery; AObj: TContaPagarModel);
begin
  AObj.ID := qry.FieldByName('id').AsInteger;
  AObj.IdFornecedor := qry.FieldByName('id_fornecedor').AsInteger;
  AObj.Descricao := qry.FieldByName('descricao').AsString;
  AObj.Valor := qry.FieldByName('valor').AsCurrency;
  AObj.ValorPago := qry.FieldByName('valor_pago').AsCurrency;
  AObj.DtEmissao := qry.FieldByName('dt_emissao').AsDateTime;
  AObj.DtVencimento := qry.FieldByName('dt_vencimento').AsDateTime;
  if not qry.FieldByName('dt_pagamento').IsNull then
    AObj.DtPagamento := qry.FieldByName('dt_pagamento').AsDateTime;
  AObj.Status := StrToStatusConta(qry.FieldByName('status').AsString);
  
  if qry.FindField('fornecedor') <> nil then
    AObj.NomeFornecedor := qry.FieldByName('fornecedor').AsString;
end;

procedure TContaPagarDAO.MapearParaQuery(AObj: TContaPagarModel; qry: TFDQuery);
begin
  qry.ParamByName('id_fornecedor').AsInteger := AObj.IdFornecedor;
  qry.ParamByName('descricao').AsString := AObj.Descricao;
  qry.ParamByName('valor').AsCurrency := AObj.Valor;
  qry.ParamByName('dt_emissao').AsDate := AObj.DtEmissao;
  qry.ParamByName('dt_vencimento').AsDate := AObj.DtVencimento;
  qry.ParamByName('status').AsString := StatusContaToStr(AObj.Status);
end;

function TContaPagarDAO.QueryParaLista(qry: TFDQuery): TObjectList<TContaPagarModel>;
var O: TContaPagarModel;
begin
  Result := TObjectList<TContaPagarModel>.Create(True);
  qry.First;
  while not qry.Eof do
  begin
    O := TContaPagarModel.Create;
    MapearParaObjeto(qry, O);
    Result.Add(O);
    qry.Next;
  end;
end;

function TContaPagarDAO.ListarGeral: TObjectList<TContaPagarModel>;
var qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text := 'SELECT p.*, f.razao_social as fornecedor FROM tb_conta_pagar p LEFT JOIN tb_fornecedor f ON f.id = p.id_fornecedor ORDER BY p.dt_vencimento DESC';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

end.
