unit uCategoriaController;
{
  NoMe Oficina - Controller de Categorias
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uCategoriaModel;

type
  TCategoriaController = class(TControllerBase<TCategoriaModel, TCategoriaDAO>)
  public
    constructor Create; override;
    function ListarPorTipo(ATipo: TTipoCategoria): TObjectList<TCategoriaModel>;
    function ListarServicos: TObjectList<TCategoriaModel>;
    function ListarPecas: TObjectList<TCategoriaModel>;
  end;

implementation

{ TCategoriaController }

constructor TCategoriaController.Create;
begin
  inherited Create;
  FDAO := TCategoriaDAO.Create;
end;

function TCategoriaController.ListarPorTipo(ATipo: TTipoCategoria): TObjectList<TCategoriaModel>;
begin
  Result := TCategoriaDAO(FDAO).ListarPorTipo(ATipo);
end;

function TCategoriaController.ListarServicos: TObjectList<TCategoriaModel>;
begin
  Result := TCategoriaDAO(FDAO).ListarServicos;
end;

function TCategoriaController.ListarPecas: TObjectList<TCategoriaModel>;
begin
  Result := TCategoriaDAO(FDAO).ListarPecas;
end;

end.
