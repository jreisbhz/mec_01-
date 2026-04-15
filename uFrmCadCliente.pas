unit uFrmCadCliente;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids,
  uClienteController, uClienteModel, System.Generics.Collections;

type
  TFrmCadCliente = class(TForm)
    pnlTop: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnExcluir: TButton;
    pnlClient: TPanel;
    lblNome: TLabel;
    edtNome: TEdit;
    lblCPF: TLabel;
    edtCPF: TEdit;
    lblCelular: TLabel;
    edtCelular: TEdit;
    lblEmail: TLabel;
    edtEmail: TEdit;
    GridClientes: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure GridClientesSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  private
    FController: TClienteController;
    FClienteAtual: TClienteModel;
    FListaClientes: TObjectList<TClienteModel>;
    procedure LimparCampos;
    procedure AtualizarGrid;
    procedure PreencherCampos(ACliente: TClienteModel);
  public
  end;

var
  FrmCadCliente: TFrmCadCliente;

implementation

{$R *.dfm}

{ TFrmCadCliente }

procedure TFrmCadCliente.FormCreate(Sender: TObject);
begin
  FController := TClienteController.Create;
  FClienteAtual := TClienteModel.Create;
  FListaClientes := nil; // Será atualizado logo abaixo

  GridClientes.Cells[0, 0] := 'ID';
  GridClientes.Cells[1, 0] := 'Nome';
  GridClientes.Cells[2, 0] := 'CPF';
  GridClientes.Cells[3, 0] := 'Email';

  AtualizarGrid;
end;

procedure TFrmCadCliente.FormDestroy(Sender: TObject);
begin
  FClienteAtual.Free;
  FController.Free;
  if Assigned(FListaClientes) then
    FListaClientes.Free;
end;

procedure TFrmCadCliente.AtualizarGrid;
var
  i: Integer;
begin
  if Assigned(FListaClientes) then
    FListaClientes.Free;

  FListaClientes := FController.PesquisarGeral('');
  
  if FListaClientes.Count = 0 then
    GridClientes.RowCount := 2
  else
    GridClientes.RowCount := FListaClientes.Count + 1;

  for i := 0 to FListaClientes.Count - 1 do
  begin
    GridClientes.Cells[0, i+1] := IntToStr(FListaClientes[i].ID);
    GridClientes.Cells[1, i+1] := FListaClientes[i].Nome;
    GridClientes.Cells[2, i+1] := FListaClientes[i].CpfCnpj;
    GridClientes.Cells[3, i+1] := FListaClientes[i].Email;
  end;
end;

procedure TFrmCadCliente.LimparCampos;
begin
  FClienteAtual.ID := 0; // zera ID indicando insercao
  edtNome.Clear;
  edtCPF.Clear;
  edtCelular.Clear;
  edtEmail.Clear;
  edtNome.SetFocus;
end;

procedure TFrmCadCliente.PreencherCampos(ACliente: TClienteModel);
begin
  FClienteAtual.ID := ACliente.ID;
  edtNome.Text := ACliente.Nome;
  edtCPF.Text := ACliente.CpfCnpj;
  edtCelular.Text := ACliente.Celular;
  edtEmail.Text := ACliente.Email;
end;

procedure TFrmCadCliente.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmCadCliente.btnSalvarClick(Sender: TObject);
begin
  FClienteAtual.Nome := edtNome.Text;
  FClienteAtual.CpfCnpj := edtCPF.Text;
  FClienteAtual.Celular := edtCelular.Text;
  FClienteAtual.Email := edtEmail.Text;
  
  if FClienteAtual.ID = 0 then
  begin
    if FController.Salvar(FClienteAtual) then
    begin
      ShowMessage('Cliente criado com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end
  else
  begin
    if FController.Salvar(FClienteAtual) then
    begin
      ShowMessage('Cliente atualizado com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end;
end;

procedure TFrmCadCliente.btnExcluirClick(Sender: TObject);
begin
  if FClienteAtual.ID > 0 then
  begin
    if MessageDlg('Tem certeza que deseja excluir o cliente ' + FClienteAtual.Nome + '?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      if FController.Excluir(FClienteAtual.ID) then
      begin
        ShowMessage('Cliente excluído!');
        LimparCampos;
        AtualizarGrid;
      end
      else
        ShowMessage('Erro: ' + FController.UltimoErro);
    end;
  end
  else
    ShowMessage('Selecione um cliente para excluir.');
end;

procedure TFrmCadCliente.GridClientesSelectCell(Sender: TObject; ACol,
  ARow: Integer; var CanSelect: Boolean);
begin
  if (ARow > 0) and Assigned(FListaClientes) and (ARow <= FListaClientes.Count) then
    PreencherCampos(FListaClientes[ARow - 1]);
end;

end.
