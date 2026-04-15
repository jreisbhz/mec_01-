unit uFornecedorController;
{
  NoMe Oficina - Controller de Fornecedores
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uFornecedorModel;

type
  TFornecedorController = class(TControllerBase<TFornecedorModel, TFornecedorDAO>)
  public
    constructor Create; override;
    function PesquisarGeral(const ATexto: string): TObjectList<TFornecedorModel>;
    function BuscarPorCNPJ(const ACNPJ: string): TFornecedorModel;
    function BuscarPorRazaoSocial(const ARazao: string): TObjectList<TFornecedorModel>;
    function CNPJJaCadastrado(const ACNPJ: string; AIdIgnorar: TID = 0): Boolean;
  end;

implementation

{ TFornecedorController }

constructor TFornecedorController.Create;
begin
  inherited Create;
  FDAO := TFornecedorDAO.Create;
end;

function TFornecedorController.PesquisarGeral(const ATexto: string): TObjectList<TFornecedorModel>;
begin
  Result := TFornecedorDAO(FDAO).PesquisarGeral(ATexto);
end;

function TFornecedorController.BuscarPorCNPJ(const ACNPJ: string): TFornecedorModel;
begin
  Result := TFornecedorDAO(FDAO).BuscarPorCNPJ(ACNPJ);
end;

function TFornecedorController.BuscarPorRazaoSocial(const ARazao: string): TObjectList<TFornecedorModel>;
begin
  Result := TFornecedorDAO(FDAO).BuscarPorRazaoSocial(ARazao);
end;

function TFornecedorController.CNPJJaCadastrado(const ACNPJ: string;
  AIdIgnorar: TID): Boolean;
begin
  Result := TFornecedorDAO(FDAO).CNPJJaCadastrado(ACNPJ, AIdIgnorar);
end;

end.
