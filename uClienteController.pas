unit uClienteController;
{
  NoMe Oficina - Controller de Clientes
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uClienteModel;

type
  TClienteController = class(TControllerBase<TClienteModel, TClienteDAO>)
  public
    constructor Create; override;
    // Pesquisas especializadas
    function PesquisarGeral(const ATexto: string): TObjectList<TClienteModel>;
    function BuscarPorCpfCnpj(const ADoc: string): TClienteModel;
    function BuscarPorNome(const ANome: string): TObjectList<TClienteModel>;
    // Estatísticas do cliente
    function TotalVeiculos(AIdCliente: TID): Integer;
    function TotalOS(AIdCliente: TID): Integer;
    // Validação extra: CPF/CNPJ único
    function DocumentoJaCadastrado(const ADoc: string; AIdIgnorar: TID = 0): Boolean;
  end;

implementation

{ TClienteController }

constructor TClienteController.Create;
begin
  inherited Create;
  FDAO := TClienteDAO.Create;
end;

function TClienteController.PesquisarGeral(const ATexto: string): TObjectList<TClienteModel>;
begin
  Result := TClienteDAO(FDAO).PesquisarGeral(ATexto);
end;

function TClienteController.BuscarPorCpfCnpj(const ADoc: string): TClienteModel;
begin
  Result := TClienteDAO(FDAO).BuscarPorCpfCnpj(ADoc);
end;

function TClienteController.BuscarPorNome(const ANome: string): TObjectList<TClienteModel>;
begin
  Result := TClienteDAO(FDAO).BuscarPorNome(ANome);
end;

function TClienteController.TotalVeiculos(AIdCliente: TID): Integer;
begin
  Result := TClienteDAO(FDAO).TotalVeiculos(AIdCliente);
end;

function TClienteController.TotalOS(AIdCliente: TID): Integer;
begin
  Result := TClienteDAO(FDAO).TotalOS(AIdCliente);
end;

function TClienteController.DocumentoJaCadastrado(const ADoc: string;
  AIdIgnorar: TID): Boolean;
var
  cli: TClienteModel;
begin
  Result := False;
  if ADoc = '' then Exit;
  cli := BuscarPorCpfCnpj(ADoc);
  if Assigned(cli) then
  begin
    Result := (AIdIgnorar = 0) or (cli.ID <> AIdIgnorar);
    cli.Free;
  end;
end;

end.
