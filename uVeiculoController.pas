unit uVeiculoController;
{
  NoMe Oficina - Controller de Veículos
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uVeiculoModel;

type
  TVeiculoController = class(TControllerBase<TVeiculoModel, TVeiculoDAO>)
  public
    constructor Create; override;
    // Pesquisas especializadas
    function PesquisarGeral(const ATexto: string): TObjectList<TVeiculoModel>;
    function BuscarPorPlaca(const APlaca: string): TVeiculoModel;
    function BuscarPorCliente(AIdCliente: TID): TObjectList<TVeiculoModel>;
    // Validação
    function PlacaJaCadastrada(const APlaca: string; AIdIgnorar: TID = 0): Boolean;
    // Quilometragem
    function AtualizarKm(AID: TID; AKm: Integer): Boolean;
  end;

implementation

{ TVeiculoController }

constructor TVeiculoController.Create;
begin
  inherited Create;
  FDAO := TVeiculoDAO.Create;
end;

function TVeiculoController.PesquisarGeral(const ATexto: string): TObjectList<TVeiculoModel>;
begin
  Result := TVeiculoDAO(FDAO).PesquisarGeral(ATexto);
end;

function TVeiculoController.BuscarPorPlaca(const APlaca: string): TVeiculoModel;
begin
  Result := TVeiculoDAO(FDAO).BuscarPorPlaca(APlaca);
end;

function TVeiculoController.BuscarPorCliente(AIdCliente: TID): TObjectList<TVeiculoModel>;
begin
  Result := TVeiculoDAO(FDAO).BuscarPorCliente(AIdCliente);
end;

function TVeiculoController.PlacaJaCadastrada(const APlaca: string;
  AIdIgnorar: TID): Boolean;
begin
  Result := TVeiculoDAO(FDAO).PlacaJaCadastrada(APlaca, AIdIgnorar);
end;

function TVeiculoController.AtualizarKm(AID: TID; AKm: Integer): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    Result := TVeiculoDAO(FDAO).AtualizarKm(AID, AKm);
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

end.
