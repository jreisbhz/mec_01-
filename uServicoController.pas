unit uServicoController;
{
  NoMe Oficina - Controller de Serviços
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uServicoModel;

type
  TServicoController = class(TControllerBase<TServicoModel, TServicoDAO>)
  public
    constructor Create; override;
    function PesquisarGeral(const ATexto: string): TObjectList<TServicoModel>;
    function BuscarPorCodigo(const ACodigo: string): TServicoModel;
    function BuscarPorNome(const ANome: string): TObjectList<TServicoModel>;
    function ListarPorCategoria(AIdCategoria: TID): TObjectList<TServicoModel>;
    function ListarTodosComCategoria(AAtivo: Boolean = True): TObjectList<TServicoModel>;
  end;

implementation

{ TServicoController }

constructor TServicoController.Create;
begin
  inherited Create;
  FDAO := TServicoDAO.Create;
end;

function TServicoController.PesquisarGeral(const ATexto: string): TObjectList<TServicoModel>;
begin
  Result := TServicoDAO(FDAO).PesquisarGeral(ATexto);
end;

function TServicoController.BuscarPorCodigo(const ACodigo: string): TServicoModel;
begin
  Result := TServicoDAO(FDAO).BuscarPorCodigo(ACodigo);
end;

function TServicoController.BuscarPorNome(const ANome: string): TObjectList<TServicoModel>;
begin
  Result := TServicoDAO(FDAO).BuscarPorNome(ANome);
end;

function TServicoController.ListarPorCategoria(AIdCategoria: TID): TObjectList<TServicoModel>;
begin
  Result := TServicoDAO(FDAO).ListarPorCategoria(AIdCategoria);
end;

function TServicoController.ListarTodosComCategoria(AAtivo: Boolean): TObjectList<TServicoModel>;
begin
  Result := TServicoDAO(FDAO).ListarTodosComCategoria(AAtivo);
end;

end.
