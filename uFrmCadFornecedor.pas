unit uFrmCadFornecedor;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids,
  uFornecedorController, uFornecedorModel, System.Generics.Collections;

type
  TFrmCadFornecedor = class(TForm)
    pnlTop: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnExcluir: TButton;
    pnlClient: TPanel;
    lblCNPJ: TLabel;
    edtCNPJ: TEdit;
    lblRazaoSocial: TLabel;
    edtRazaoSocial: TEdit;
    lblNomeFantasia: TLabel;
    edtNomeFantasia: TEdit;
    lblFone: TLabel;
    edtFone: TEdit;
    lblEmail: TLabel;
    edtEmail: TEdit;
    GridFornecedores: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure GridFornecedoresSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  private
    FController: TFornecedorController;
    FFornecedorAtual: TFornecedorModel;
    FListaFornecedores: TObjectList<TFornecedorModel>;
    procedure LimparCampos;
    procedure AtualizarGrid;
    procedure PreencherCampos(AFornecedor: TFornecedorModel);
  public
  end;

var
  FrmCadFornecedor: TFrmCadFornecedor;

implementation

{$R *.dfm}

{ TFrmCadFornecedor }

procedure TFrmCadFornecedor.FormCreate(Sender: TObject);
begin
  FController := TFornecedorController.Create;
  FFornecedorAtual := TFornecedorModel.Create;
  FListaFornecedores := nil;

  GridFornecedores.Cells[0, 0] := 'ID';
  GridFornecedores.Cells[1, 0] := 'CNPJ';
  GridFornecedores.Cells[2, 0] := 'Razão Social';
  GridFornecedores.Cells[3, 0] := 'Nome Fantasia';
  GridFornecedores.Cells[4, 0] := 'Cel / Fone';

  AtualizarGrid;
end;

procedure TFrmCadFornecedor.FormDestroy(Sender: TObject);
begin
  FFornecedorAtual.Free;
  FController.Free;
  if Assigned(FListaFornecedores) then
    FListaFornecedores.Free;
end;

procedure TFrmCadFornecedor.AtualizarGrid;
var
  i: Integer;
begin
  if Assigned(FListaFornecedores) then
    FListaFornecedores.Free;

  FListaFornecedores := FController.PesquisarGeral('');
  
  if FListaFornecedores.Count = 0 then
    GridFornecedores.RowCount := 2
  else
    GridFornecedores.RowCount := FListaFornecedores.Count + 1;

  for i := 0 to FListaFornecedores.Count - 1 do
  begin
    GridFornecedores.Cells[0, i+1] := IntToStr(FListaFornecedores[i].ID);
    GridFornecedores.Cells[1, i+1] := FListaFornecedores[i].CNPJ;
    GridFornecedores.Cells[2, i+1] := FListaFornecedores[i].RazaoSocial;
    GridFornecedores.Cells[3, i+1] := FListaFornecedores[i].NomeFantasia;
    GridFornecedores.Cells[4, i+1] := FListaFornecedores[i].Fone;
  end;
end;

procedure TFrmCadFornecedor.LimparCampos;
begin
  FFornecedorAtual.ID := 0;
  edtCNPJ.Clear;
  edtRazaoSocial.Clear;
  edtNomeFantasia.Clear;
  edtFone.Clear;
  edtEmail.Clear;
  edtCNPJ.SetFocus;
end;

procedure TFrmCadFornecedor.PreencherCampos(AFornecedor: TFornecedorModel);
begin
  FFornecedorAtual.ID := AFornecedor.ID;
  edtCNPJ.Text := AFornecedor.CNPJ;
  edtRazaoSocial.Text := AFornecedor.RazaoSocial;
  edtNomeFantasia.Text := AFornecedor.NomeFantasia;
  edtFone.Text := AFornecedor.Fone;
  edtEmail.Text := AFornecedor.Email;
end;

procedure TFrmCadFornecedor.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmCadFornecedor.btnSalvarClick(Sender: TObject);
begin
  FFornecedorAtual.CNPJ := edtCNPJ.Text;
  FFornecedorAtual.RazaoSocial := edtRazaoSocial.Text;
  FFornecedorAtual.NomeFantasia := edtNomeFantasia.Text;
  FFornecedorAtual.Fone := edtFone.Text;
  FFornecedorAtual.Email := edtEmail.Text;
  
  if FFornecedorAtual.ID = 0 then
  begin
    if FController.Salvar(FFornecedorAtual) then
    begin
      ShowMessage('Fornecedor salvo com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end
  else
  begin
    if FController.Salvar(FFornecedorAtual) then
    begin
      ShowMessage('Fornecedor atualizado com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end;
end;

procedure TFrmCadFornecedor.btnExcluirClick(Sender: TObject);
begin
  if FFornecedorAtual.ID > 0 then
  begin
    if MessageDlg('Tem certeza que deseja excluir ' + FFornecedorAtual.RazaoSocial + '?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      if FController.Excluir(FFornecedorAtual.ID) then
      begin
        ShowMessage('Fornecedor excluído!');
        LimparCampos;
        AtualizarGrid;
      end
      else
        ShowMessage('Erro: ' + FController.UltimoErro);
    end;
  end
  else
    ShowMessage('Selecione um fornecedor.');
end;

procedure TFrmCadFornecedor.GridFornecedoresSelectCell(Sender: TObject; ACol,
  ARow: Integer; var CanSelect: Boolean);
begin
  if (ARow > 0) and Assigned(FListaFornecedores) and (ARow <= FListaFornecedores.Count) then
    PreencherCampos(FListaFornecedores[ARow - 1]);
end;

end.
