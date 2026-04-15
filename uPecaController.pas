unit uPecaController;
{
  NoMe Oficina - Controller de Peças / Estoque
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uPecaModel;

type
  TPecaController = class(TControllerBase<TPecaModel, TPecaDAO>)
  public
    constructor Create; override;
    function PesquisarGeral(const ATexto: string): TObjectList<TPecaModel>;
    function BuscarPorCodigo(const ACodigo: string): TPecaModel;
    function BuscarPorNome(const ANome: string): TObjectList<TPecaModel>;
    function ListarEstoqueCritico: TObjectList<TPecaModel>;
    function ListarPorCategoria(AIdCategoria: TID): TObjectList<TPecaModel>;
    function ListarPorFornecedor(AIdFornecedor: TID): TObjectList<TPecaModel>;
    function ListarTodosComJoins(AAtivo: Boolean = True): TObjectList<TPecaModel>;
    function AtualizarEstoque(AID: TID; AQtd: Double): Boolean;
  end;

implementation

{ TPecaController }

constructor TPecaController.Create;
begin
  inherited Create;
  FDAO := TPecaDAO.Create;
end;

function TPecaController.PesquisarGeral(const ATexto: string): TObjectList<TPecaModel>;
begin
  Result := TPecaDAO(FDAO).PesquisarGeral(ATexto);
end;

function TPecaController.BuscarPorCodigo(const ACodigo: string): TPecaModel;
begin
  Result := TPecaDAO(FDAO).BuscarPorCodigo(ACodigo);
end;

function TPecaController.BuscarPorNome(const ANome: string): TObjectList<TPecaModel>;
begin
  Result := TPecaDAO(FDAO).BuscarPorNome(ANome);
end;

function TPecaController.ListarEstoqueCritico: TObjectList<TPecaModel>;
begin
  Result := TPecaDAO(FDAO).ListarEstoqueCritico;
end;

function TPecaController.ListarPorCategoria(AIdCategoria: TID): TObjectList<TPecaModel>;
begin
  Result := TPecaDAO(FDAO).ListarPorCategoria(AIdCategoria);
end;

function TPecaController.ListarPorFornecedor(AIdFornecedor: TID): TObjectList<TPecaModel>;
begin
  Result := TPecaDAO(FDAO).ListarPorFornecedor(AIdFornecedor);
end;

function TPecaController.ListarTodosComJoins(AAtivo: Boolean): TObjectList<TPecaModel>;
begin
  Result := TPecaDAO(FDAO).ListarTodosComJoins(AAtivo);
end;

function TPecaController.AtualizarEstoque(AID: TID; AQtd: Double): Boolean;
begin
  Result := False;
  FUltimoErro := '';
  try
    Result := TPecaDAO(FDAO).AtualizarEstoque(AID, AQtd);
  except
    on E: Exception do
      FUltimoErro := E.Message;
  end;
end;

end.
