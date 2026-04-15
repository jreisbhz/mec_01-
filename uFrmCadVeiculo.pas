unit uFrmCadVeiculo;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids,
  uVeiculoController, uVeiculoModel, System.Generics.Collections;

type
  TFrmCadVeiculo = class(TForm)
    pnlTop: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnExcluir: TButton;
    pnlClient: TPanel;
    lblIDCliente: TLabel;
    edtIDCliente: TEdit;
    lblPlaca: TLabel;
    edtPlaca: TEdit;
    lblMarca: TLabel;
    edtMarca: TEdit;
    lblModelo: TLabel;
    edtModelo: TEdit;
    lblAno: TLabel;
    edtAno: TEdit;
    lblCor: TLabel;
    edtCor: TEdit;
    lblKm: TLabel;
    edtKm: TEdit;
    GridVeiculos: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure GridVeiculosSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  private
    FController: TVeiculoController;
    FVeiculoAtual: TVeiculoModel;
    FListaVeiculos: TObjectList<TVeiculoModel>;
    procedure LimparCampos;
    procedure AtualizarGrid;
    procedure PreencherCampos(AVeiculo: TVeiculoModel);
  public
  end;

var
  FrmCadVeiculo: TFrmCadVeiculo;

implementation

{$R *.dfm}

{ TFrmCadVeiculo }

procedure TFrmCadVeiculo.FormCreate(Sender: TObject);
begin
  FController := TVeiculoController.Create;
  FVeiculoAtual := TVeiculoModel.Create;
  FListaVeiculos := nil;

  GridVeiculos.Cells[0, 0] := 'ID';
  GridVeiculos.Cells[1, 0] := 'Placa';
  GridVeiculos.Cells[2, 0] := 'Marca';
  GridVeiculos.Cells[3, 0] := 'Modelo';
  GridVeiculos.Cells[4, 0] := 'Ano';
  GridVeiculos.Cells[5, 0] := 'Cliente';

  AtualizarGrid;
end;

procedure TFrmCadVeiculo.FormDestroy(Sender: TObject);
begin
  FVeiculoAtual.Free;
  FController.Free;
  if Assigned(FListaVeiculos) then
    FListaVeiculos.Free;
end;

procedure TFrmCadVeiculo.AtualizarGrid;
var
  i: Integer;
begin
  if Assigned(FListaVeiculos) then
    FListaVeiculos.Free;

  FListaVeiculos := FController.PesquisarGeral('');
  
  if FListaVeiculos.Count = 0 then
    GridVeiculos.RowCount := 2
  else
    GridVeiculos.RowCount := FListaVeiculos.Count + 1;

  for i := 0 to FListaVeiculos.Count - 1 do
  begin
    GridVeiculos.Cells[0, i+1] := IntToStr(FListaVeiculos[i].ID);
    GridVeiculos.Cells[1, i+1] := FListaVeiculos[i].Placa;
    GridVeiculos.Cells[2, i+1] := FListaVeiculos[i].Marca;
    GridVeiculos.Cells[3, i+1] := FListaVeiculos[i].Modelo;
    GridVeiculos.Cells[4, i+1] := IntToStr(FListaVeiculos[i].AnoFab);
    GridVeiculos.Cells[5, i+1] := FListaVeiculos[i].NomeCliente;
  end;
end;

procedure TFrmCadVeiculo.LimparCampos;
begin
  FVeiculoAtual.ID := 0;
  edtIDCliente.Clear;
  edtPlaca.Clear;
  edtMarca.Clear;
  edtModelo.Clear;
  edtAno.Clear;
  edtCor.Clear;
  edtKm.Clear;
  edtIDCliente.SetFocus;
end;

procedure TFrmCadVeiculo.PreencherCampos(AVeiculo: TVeiculoModel);
begin
  FVeiculoAtual.ID := AVeiculo.ID;
  edtIDCliente.Text := IntToStr(AVeiculo.IdCliente);
  edtPlaca.Text := AVeiculo.Placa;
  edtMarca.Text := AVeiculo.Marca;
  edtModelo.Text := AVeiculo.Modelo;
  edtAno.Text := IntToStr(AVeiculo.AnoFab);
  edtCor.Text := AVeiculo.Cor;
  edtKm.Text := IntToStr(AVeiculo.KmAtual);
end;

procedure TFrmCadVeiculo.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmCadVeiculo.btnSalvarClick(Sender: TObject);
begin
  FVeiculoAtual.IdCliente := StrToIntDef(edtIDCliente.Text, 0);
  FVeiculoAtual.Placa := edtPlaca.Text;
  FVeiculoAtual.Marca := edtMarca.Text;
  FVeiculoAtual.Modelo := edtModelo.Text;
  FVeiculoAtual.AnoFab := StrToIntDef(edtAno.Text, 0);
  FVeiculoAtual.AnoMod := FVeiculoAtual.AnoFab;
  FVeiculoAtual.Cor := edtCor.Text;
  FVeiculoAtual.KmAtual := StrToIntDef(edtKm.Text, 0);
  
  if FVeiculoAtual.IdCliente <= 0 then
  begin
    ShowMessage('Informe um ID de Cliente válido (ex: 1).');
    Exit;
  end;

  if FVeiculoAtual.ID = 0 then
  begin
    if FController.Salvar(FVeiculoAtual) then
    begin
      ShowMessage('Veículo salvo com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end
  else
  begin
    if FController.Salvar(FVeiculoAtual) then
    begin
      ShowMessage('Veículo atualizado com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end;
end;

procedure TFrmCadVeiculo.btnExcluirClick(Sender: TObject);
begin
  if FVeiculoAtual.ID > 0 then
  begin
    if MessageDlg('Tem certeza que deseja excluir a placa ' + FVeiculoAtual.Placa + '?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      if FController.Excluir(FVeiculoAtual.ID) then
      begin
        ShowMessage('Veículo excluído!');
        LimparCampos;
        AtualizarGrid;
      end
      else
        ShowMessage('Erro: ' + FController.UltimoErro);
    end;
  end
  else
    ShowMessage('Selecione um veículo.');
end;

procedure TFrmCadVeiculo.GridVeiculosSelectCell(Sender: TObject; ACol,
  ARow: Integer; var CanSelect: Boolean);
begin
  if (ARow > 0) and Assigned(FListaVeiculos) and (ARow <= FListaVeiculos.Count) then
    PreencherCampos(FListaVeiculos[ARow - 1]);
end;

end.
