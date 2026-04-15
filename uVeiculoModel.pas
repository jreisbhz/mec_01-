unit uVeiculoModel;
{
  NoMe Oficina - Model e DAO de Veículos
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

  { TVeiculoModel - Representa a entidade Veículo }
  TVeiculoModel = class(TModelBase)
  private
    FIdCliente    : TID;
    FPlaca        : string;
    FMarca        : string;
    FModelo       : string;
    FAnoFab       : Integer;
    FAnoMod       : Integer;
    FCor          : string;
    FCombustivel  : string;
    FChassi       : string;
    FRenavam      : string;
    FKmAtual      : Integer;
    FObservacao   : string;
    FDtCriacao    : TDateTime;
    // Campos de exibição (joins)
    FNomeCliente  : string;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    function DescricaoCompleta: string;
    function PlacaFormatada: string;
    property IdCliente    : TID       read FIdCliente    write FIdCliente;
    property Placa        : string    read FPlaca        write FPlaca;
    property Marca        : string    read FMarca        write FMarca;
    property Modelo       : string    read FModelo       write FModelo;
    property AnoFab       : Integer   read FAnoFab       write FAnoFab;
    property AnoMod       : Integer   read FAnoMod       write FAnoMod;
    property Cor          : string    read FCor          write FCor;
    property Combustivel  : string    read FCombustivel  write FCombustivel;
    property Chassi       : string    read FChassi       write FChassi;
    property Renavam      : string    read FRenavam      write FRenavam;
    property KmAtual      : Integer   read FKmAtual      write FKmAtual;
    property Observacao   : string    read FObservacao   write FObservacao;
    property DtCriacao    : TDateTime read FDtCriacao    write FDtCriacao;
    property NomeCliente  : string    read FNomeCliente  write FNomeCliente;
  end;

  { TVeiculoDAO - Acesso a dados para Veículos }
  TVeiculoDAO = class(TDAOBase<TVeiculoModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TVeiculoModel); override;
    procedure MapearParaQuery(AObj: TVeiculoModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TVeiculoModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TVeiculoModel): TID; override;
    function Atualizar(AObj: TVeiculoModel): Boolean; override;
    function BuscarPorPlaca(const APlaca: string): TVeiculoModel;
    function BuscarPorCliente(AIdCliente: TID): TObjectList<TVeiculoModel>;
    function PesquisarGeral(const ATexto: string): TObjectList<TVeiculoModel>;
    function PlacaJaCadastrada(const APlaca: string; AIdIgnorar: TID = 0): Boolean;
    function AtualizarKm(AID: TID; AKm: Integer): Boolean;
  end;

implementation

{ TVeiculoModel }

constructor TVeiculoModel.Create;
begin
  inherited Create;
  FCombustivel := 'FLEX';
  FAnoFab := 0;
  FAnoMod := 0;
  FKmAtual := 0;
  FDtCriacao := Now;
end;

procedure TVeiculoModel.DoValidar;
begin
  if FIdCliente <= 0 then
    AdicionarErro('Cliente', 'Selecione um cliente para o veículo.');
  CampoObrigatorio(FPlaca, 'Placa');
  TamanhoMaximo(FPlaca, 10, 'Placa');
  CampoObrigatorio(FMarca, 'Marca');
  TamanhoMaximo(FMarca, 60, 'Marca');
  CampoObrigatorio(FModelo, 'Modelo');
  TamanhoMaximo(FModelo, 100, 'Modelo');

  if (FAnoFab > 0) and (FAnoFab < 1900) then
    AdicionarErro('AnoFab', 'Ano de fabricação inválido.');
  if (FAnoMod > 0) and (FAnoMod < 1900) then
    AdicionarErro('AnoMod', 'Ano do modelo inválido.');
  if FKmAtual < 0 then
    AdicionarErro('KmAtual', 'Quilometragem não pode ser negativa.');
end;

function TVeiculoModel.DescricaoCompleta: string;
begin
  Result := Trim(FMarca + ' ' + FModelo);
  if FAnoFab > 0 then
  begin
    Result := Result + ' ' + FAnoFab.ToString;
    if (FAnoMod > 0) and (FAnoMod <> FAnoFab) then
      Result := Result + '/' + FAnoMod.ToString;
  end;
end;

function TVeiculoModel.PlacaFormatada: string;
var
  s: string;
begin
  s := UpperCase(Trim(FPlaca));
  // Formato Mercosul: ABC1D23 ou antigo ABC-1234
  if (Length(s) = 7) and (Pos('-', s) = 0) then
    Result := Copy(s, 1, 3) + '-' + Copy(s, 4, 4)
  else
    Result := s;
end;

{ TVeiculoDAO }

constructor TVeiculoDAO.Create;
begin
  inherited Create('tb_veiculo');
end;

procedure TVeiculoDAO.MapearParaObjeto(qry: TFDQuery; AObj: TVeiculoModel);
begin
  AObj.ID          := qry.FieldByName('id').AsInteger;
  AObj.IdCliente   := qry.FieldByName('id_cliente').AsInteger;
  AObj.Placa       := qry.FieldByName('placa').AsString;
  AObj.Marca       := qry.FieldByName('marca').AsString;
  AObj.Modelo      := qry.FieldByName('modelo').AsString;
  AObj.Cor         := qry.FieldByName('cor').AsString;
  AObj.Combustivel := qry.FieldByName('combustivel').AsString;
  AObj.Chassi      := qry.FieldByName('chassi').AsString;
  AObj.Renavam     := qry.FieldByName('renavam').AsString;
  AObj.KmAtual     := qry.FieldByName('km_atual').AsInteger;
  AObj.Observacao  := qry.FieldByName('observacao').AsString;
  AObj.Ativo       := qry.FieldByName('ativo').AsBoolean;
  AObj.DtCriacao   := qry.FieldByName('dt_criacao').AsDateTime;

  if not qry.FieldByName('ano_fab').IsNull then
    AObj.AnoFab := qry.FieldByName('ano_fab').AsInteger;
  if not qry.FieldByName('ano_mod').IsNull then
    AObj.AnoMod := qry.FieldByName('ano_mod').AsInteger;

  // Campo de join (opcional)
  if qry.FindField('nome_cliente') <> nil then
    AObj.NomeCliente := qry.FieldByName('nome_cliente').AsString;
end;

procedure TVeiculoDAO.MapearParaQuery(AObj: TVeiculoModel; qry: TFDQuery);
begin
  qry.ParamByName('id_cliente').AsInteger   := AObj.IdCliente;
  qry.ParamByName('placa').AsString         := UpperCase(Trim(AObj.Placa));
  qry.ParamByName('marca').AsString         := Trim(AObj.Marca);
  qry.ParamByName('modelo').AsString        := Trim(AObj.Modelo);
  qry.ParamByName('cor').AsString           := AObj.Cor;
  qry.ParamByName('combustivel').AsString   := AObj.Combustivel;
  qry.ParamByName('chassi').AsString        := AObj.Chassi;
  qry.ParamByName('renavam').AsString       := AObj.Renavam;
  qry.ParamByName('km_atual').AsInteger     := AObj.KmAtual;
  qry.ParamByName('observacao').AsString    := AObj.Observacao;
  qry.ParamByName('ativo').AsInteger        := IfThen(AObj.Ativo, 1, 0);

  if AObj.AnoFab > 0 then
    qry.ParamByName('ano_fab').AsInteger := AObj.AnoFab
  else
    qry.ParamByName('ano_fab').Clear;

  if AObj.AnoMod > 0 then
    qry.ParamByName('ano_mod').AsInteger := AObj.AnoMod
  else
    qry.ParamByName('ano_mod').Clear;
end;

function TVeiculoDAO.QueryParaLista(qry: TFDQuery): TObjectList<TVeiculoModel>;
var
  obj: TVeiculoModel;
begin
  Result := TObjectList<TVeiculoModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TVeiculoModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TVeiculoDAO.Inserir(AObj: TVeiculoModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_veiculo ' +
    '  (id_cliente, placa, marca, modelo, ano_fab, ano_mod, cor, ' +
    '   combustivel, chassi, renavam, km_atual, observacao, ativo) ' +
    'VALUES ' +
    '  (:id_cliente, :placa, :marca, :modelo, :ano_fab, :ano_mod, :cor, ' +
    '   :combustivel, :chassi, :renavam, :km_atual, :observacao, :ativo)';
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

function TVeiculoDAO.Atualizar(AObj: TVeiculoModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_veiculo SET ' +
    '  id_cliente = :id_cliente, placa = :placa, marca = :marca, ' +
    '  modelo = :modelo, ano_fab = :ano_fab, ano_mod = :ano_mod, ' +
    '  cor = :cor, combustivel = :combustivel, chassi = :chassi, ' +
    '  renavam = :renavam, km_atual = :km_atual, observacao = :observacao, ' +
    '  ativo = :ativo ' +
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

function TVeiculoDAO.BuscarPorPlaca(const APlaca: string): TVeiculoModel;
var
  qry: TFDQuery;
begin
  Result := nil;
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT v.*, c.nome AS nome_cliente ' +
      'FROM tb_veiculo v ' +
      'JOIN tb_cliente c ON c.id = v.id_cliente ' +
      'WHERE v.placa = :placa LIMIT 1';
    qry.ParamByName('placa').AsString := UpperCase(Trim(APlaca));
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TVeiculoModel.Create;
      MapearParaObjeto(qry, Result);
    end;
  finally
    qry.Free;
  end;
end;

function TVeiculoDAO.BuscarPorCliente(AIdCliente: TID): TObjectList<TVeiculoModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT v.*, c.nome AS nome_cliente ' +
      'FROM tb_veiculo v ' +
      'JOIN tb_cliente c ON c.id = v.id_cliente ' +
      'WHERE v.id_cliente = :id_cliente AND v.ativo = 1 ' +
      'ORDER BY v.marca, v.modelo';
    qry.ParamByName('id_cliente').AsInteger := AIdCliente;
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TVeiculoDAO.PesquisarGeral(const ATexto: string): TObjectList<TVeiculoModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT v.*, c.nome AS nome_cliente ' +
      'FROM tb_veiculo v ' +
      'JOIN tb_cliente c ON c.id = v.id_cliente ' +
      'WHERE v.ativo = 1 ' +
      'AND (v.placa LIKE :t OR v.marca LIKE :t OR v.modelo LIKE :t ' +
      '     OR c.nome LIKE :t OR v.chassi LIKE :t) ' +
      'ORDER BY v.marca, v.modelo LIMIT 100';
    qry.ParamByName('t').AsString := '%' + ATexto + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TVeiculoDAO.PlacaJaCadastrada(const APlaca: string;
  AIdIgnorar: TID): Boolean;
var
  v: Variant;
  sql: string;
begin
  sql := Format(
    'SELECT COUNT(*) FROM tb_veiculo WHERE placa = ''%s''',
    [UpperCase(Trim(APlaca))]);
  if AIdIgnorar > 0 then
    sql := sql + Format(' AND id <> %d', [AIdIgnorar]);
  v := FDB.ExecutarScalar(sql);
  Result := (not VarIsNull(v)) and (Integer(v) > 0);
end;

function TVeiculoDAO.AtualizarKm(AID: TID; AKm: Integer): Boolean;
begin
  Result := FDB.ExecutarSQL(
    Format('UPDATE tb_veiculo SET km_atual = %d WHERE id = %d',
      [AKm, AID])) > 0;
end;

end.
