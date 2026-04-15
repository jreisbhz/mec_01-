unit uFuncionarioController;
{
  NoMe Oficina - Controller de Funcionários
  Padrão MVC — Camada Controller
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uModelBase, uFuncionarioModel;

type
  TFuncionarioController = class(TControllerBase<TFuncionarioModel, TFuncionarioDAO>)
  public
    constructor Create; override;
    function PesquisarGeral(const ATexto: string): TObjectList<TFuncionarioModel>;
    function BuscarPorNome(const ANome: string): TObjectList<TFuncionarioModel>;
    function BuscarPorCPF(const ACPF: string): TFuncionarioModel;
    function ListarMecanicos: TObjectList<TFuncionarioModel>;
    function CPFJaCadastrado(const ACPF: string; AIdIgnorar: TID = 0): Boolean;
  end;

implementation

{ TFuncionarioController }

constructor TFuncionarioController.Create;
begin
  inherited Create;
  FDAO := TFuncionarioDAO.Create;
end;

function TFuncionarioController.PesquisarGeral(const ATexto: string): TObjectList<TFuncionarioModel>;
begin
  Result := TFuncionarioDAO(FDAO).PesquisarGeral(ATexto);
end;

function TFuncionarioController.BuscarPorNome(const ANome: string): TObjectList<TFuncionarioModel>;
begin
  Result := TFuncionarioDAO(FDAO).BuscarPorNome(ANome);
end;

function TFuncionarioController.BuscarPorCPF(const ACPF: string): TFuncionarioModel;
begin
  Result := TFuncionarioDAO(FDAO).BuscarPorCPF(ACPF);
end;

function TFuncionarioController.ListarMecanicos: TObjectList<TFuncionarioModel>;
begin
  Result := TFuncionarioDAO(FDAO).ListarMecanicos;
end;

function TFuncionarioController.CPFJaCadastrado(const ACPF: string;
  AIdIgnorar: TID): Boolean;
begin
  Result := TFuncionarioDAO(FDAO).CPFJaCadastrado(ACPF, AIdIgnorar);
end;

end.
