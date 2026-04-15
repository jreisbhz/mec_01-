unit uOSController;
{
  NoMe Oficina - Controller de Ordens de Serviço
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uOSModel, uConexaoDB;

type
  TOSController = class
  private
    FDAO: TOSDAO;
    FUltimoErro: string;
    FDB: TConexaoDB;
  public
    constructor Create;
    destructor Destroy; override;
    // CRUD
    function CriarOS(AOS: TOSModel): Boolean;
    function SalvarOS(AOS: TOSModel): Boolean;
    function ExcluirOS(AID: TID): Boolean;
    // Busca
    function BuscarCompleta(AID: TID): TOSModel;
    function BuscarPorID(AID: TID): TOSModel;
    function ListarAbertas: TObjectList<TOSModel>;
    function ListarPorStatus(AStatus: TOSStatus): TObjectList<TOSModel>;
    function ListarPorCliente(AIdCliente: TID): TObjectList<TOSModel>;
    // Workflow da OS
    function IniciarOS(AID: TID): Boolean;
    function ConcluirOS(AID: TID; AIdUsuario: TID): Boolean;
    function EntregarOS(AID: TID): Boolean;
    function CancelarOS(AID: TID): Boolean;
    function ColocarEmEspera(AID: TID; AMotivo: TOSStatus): Boolean;
    // Relatórios
    function ContarPorStatus: TArray<Integer>;
    function FaturamentoPeriodo(ADtIni, ADtFim: TDate): Currency;
    // Erro
    property UltimoErro: string read FUltimoErro;
  end;

implementation

{ TOSController }

constructor TOSController.Create;
begin
  inherited Create;
  FDAO := TOSDAO.Create;
  FDB := TConexaoDB.GetInstance;
end;

destructor TOSController.Destroy;
begin
  FDAO.Free;
  inherited Destroy;
end;

function TOSController.CriarOS(AOS: TOSModel): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    if not AOS.Validar then
    begin
      FUltimoErro := AOS.ErrosAsString;
      Exit;
    end;
    AOS.RecalcularTotais;
    FDAO.Inserir(AOS);
    Result := AOS.ID > 0;
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TOSController.SalvarOS(AOS: TOSModel): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    if not AOS.Validar then
    begin
      FUltimoErro := AOS.ErrosAsString;
      Exit;
    end;
    AOS.RecalcularTotais;
    if AOS.ID = 0 then
      Result := CriarOS(AOS)
    else
    begin
      FDAO.Atualizar(AOS);
      Result := True;
    end;
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TOSController.ExcluirOS(AID: TID): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    Result := CancelarOS(AID);
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TOSController.BuscarCompleta(AID: TID): TOSModel;
begin
  Result := FDAO.BuscarCompleta(AID);
end;

function TOSController.BuscarPorID(AID: TID): TOSModel;
begin
  Result := FDAO.BuscarPorID(AID);
end;

function TOSController.ListarAbertas: TObjectList<TOSModel>;
begin
  Result := FDAO.ListarAbertas;
end;

function TOSController.ListarPorStatus(AStatus: TOSStatus): TObjectList<TOSModel>;
begin
  Result := FDAO.ListarPorStatus(AStatus);
end;

function TOSController.ListarPorCliente(AIdCliente: TID): TObjectList<TOSModel>;
begin
  Result := FDAO.ListarPorCliente(AIdCliente);
end;

function TOSController.IniciarOS(AID: TID): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    Result := FDAO.AlterarStatus(AID, ossEmAndamento);
    if not Result then
      FUltimoErro := 'Não foi possível iniciar a OS.';
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TOSController.ConcluirOS(AID: TID; AIdUsuario: TID): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    // Atualizar os totais antes de fechar
    FDAO.AtualizarTotais(AID);
    // Chamar a stored procedure de fechamento
    FDB.ExecutarSQL(Format(
      'CALL sp_fechar_os(%d, %d)', [AID, AIdUsuario]));
    Result := True;
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TOSController.EntregarOS(AID: TID): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    Result := FDAO.AlterarStatus(AID, ossEntregue);
    if not Result then
      FUltimoErro := 'Não foi possível registrar a entrega.';
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TOSController.CancelarOS(AID: TID): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    Result := FDAO.AlterarStatus(AID, ossCancelada);
    if not Result then
      FUltimoErro := 'Não foi possível cancelar a OS.';
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TOSController.ColocarEmEspera(AID: TID; AMotivo: TOSStatus): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    if not (AMotivo in [ossAguardandoPeca, ossAguardandoAprovacao]) then
    begin
      FUltimoErro := 'Motivo de espera inválido.';
      Exit;
    end;
    Result := FDAO.AlterarStatus(AID, AMotivo);
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

function TOSController.ContarPorStatus: TArray<Integer>;
begin
  Result := FDAO.ContarPorStatus;
end;

function TOSController.FaturamentoPeriodo(ADtIni, ADtFim: TDate): Currency;
begin
  Result := FDAO.FaturamentoPeriodo(ADtIni, ADtFim);
end;

end.
