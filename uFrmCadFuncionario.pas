unit uFrmCadFuncionario;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids,
  uFuncionarioController, uFuncionarioModel, System.Generics.Collections;

type
  TFrmCadFuncionario = class(TForm)
    pnlTop: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnExcluir: TButton;
    pnlClient: TPanel;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCPF: TLabel;
    edtCPF: TEdit;
    lblFone: TLabel;
    edtFone: TEdit;
    lblFuncao: TLabel;
    edtFuncao: TEdit;
    chkMecanico: TCheckBox;
    GridFuncionarios: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure GridFuncionariosSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  private
    FController: TFuncionarioController;
    FFuncionarioAtual: TFuncionarioModel;
    FListaFuncionarios: TObjectList<TFuncionarioModel>;
    procedure LimparCampos;
    procedure AtualizarGrid;
    procedure PreencherCampos(AFuncionario: TFuncionarioModel);
  public
  end;

var
  FrmCadFuncionario: TFrmCadFuncionario;

implementation

{$R *.dfm}

procedure TFrmCadFuncionario.FormCreate(Sender: TObject);
begin
  FController := TFuncionarioController.Create;
  FFuncionarioAtual := TFuncionarioModel.Create;
  FListaFuncionarios := nil;

  GridFuncionarios.Cells[0, 0] := 'ID';
  GridFuncionarios.Cells[1, 0] := 'Nome';
  GridFuncionarios.Cells[2, 0] := 'CPF';
  GridFuncionarios.Cells[3, 0] := 'Função';
  GridFuncionarios.Cells[4, 0] := 'Mecânico?';

  AtualizarGrid;
end;

procedure TFrmCadFuncionario.FormDestroy(Sender: TObject);
begin
  FFuncionarioAtual.Free;
  FController.Free;
  if Assigned(FListaFuncionarios) then
    FListaFuncionarios.Free;
end;

procedure TFrmCadFuncionario.AtualizarGrid;
var
  i: Integer;
begin
  if Assigned(FListaFuncionarios) then
    FListaFuncionarios.Free;

  FListaFuncionarios := FController.PesquisarGeral('');
  
  if FListaFuncionarios.Count = 0 then
    GridFuncionarios.RowCount := 2
  else
    GridFuncionarios.RowCount := FListaFuncionarios.Count + 1;

  for i := 0 to FListaFuncionarios.Count - 1 do
  begin
    GridFuncionarios.Cells[0, i+1] := IntToStr(FListaFuncionarios[i].ID);
    GridFuncionarios.Cells[1, i+1] := FListaFuncionarios[i].Nome;
    GridFuncionarios.Cells[2, i+1] := FListaFuncionarios[i].CPF;
    GridFuncionarios.Cells[3, i+1] := FListaFuncionarios[i].Cargo;
    if FListaFuncionarios[i].IsMecanico then
      GridFuncionarios.Cells[4, i+1] := 'Sim'
    else
      GridFuncionarios.Cells[4, i+1] := 'Não';
  end;
end;

procedure TFrmCadFuncionario.LimparCampos;
begin
  FFuncionarioAtual.ID := 0;
  edtNome.Clear;
  edtCPF.Clear;
  edtFone.Clear;
  edtFuncao.Clear;
  chkMecanico.Checked := False;
  edtNome.SetFocus;
end;

procedure TFrmCadFuncionario.PreencherCampos(AFuncionario: TFuncionarioModel);
begin
  FFuncionarioAtual.ID := AFuncionario.ID;
  edtNome.Text := AFuncionario.Nome;
  edtCPF.Text := AFuncionario.CPF;
  edtFone.Text := AFuncionario.Fone;
  edtFuncao.Text := AFuncionario.Cargo;
  chkMecanico.Checked := AFuncionario.IsMecanico;
end;

procedure TFrmCadFuncionario.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmCadFuncionario.btnSalvarClick(Sender: TObject);
begin
  FFuncionarioAtual.Nome := edtNome.Text;
  FFuncionarioAtual.CPF := edtCPF.Text;
  FFuncionarioAtual.Fone := edtFone.Text;
  FFuncionarioAtual.Cargo := edtFuncao.Text;
  // FFuncionarioAtual.IsMecanico := chkMecanico.Checked; // IsMecanico é apenas leitura (calculado pelo Cargo)
  
  if FFuncionarioAtual.ID = 0 then
  begin
    if FController.Salvar(FFuncionarioAtual) then
    begin
      ShowMessage('Funcionário salvo com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end
  else
  begin
    if FController.Salvar(FFuncionarioAtual) then
    begin
      ShowMessage('Funcionário atualizado com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end;
end;

procedure TFrmCadFuncionario.btnExcluirClick(Sender: TObject);
begin
  if FFuncionarioAtual.ID > 0 then
  begin
    if MessageDlg('Tem certeza que deseja excluir o funcionário ' + FFuncionarioAtual.Nome + '?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      if FController.Excluir(FFuncionarioAtual.ID) then
      begin
        ShowMessage('Funcionário excluído!');
        LimparCampos;
        AtualizarGrid;
      end
      else
        ShowMessage('Erro: ' + FController.UltimoErro);
    end;
  end
  else
    ShowMessage('Selecione um funcionário.');
end;

procedure TFrmCadFuncionario.GridFuncionariosSelectCell(Sender: TObject; ACol,
  ARow: Integer; var CanSelect: Boolean);
begin
  if (ARow > 0) and Assigned(FListaFuncionarios) and (ARow <= FListaFuncionarios.Count) then
    PreencherCampos(FListaFuncionarios[ARow - 1]);
end;

end.
