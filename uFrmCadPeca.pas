unit uFrmCadPeca;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids,
  uPecaController, uPecaModel, System.Generics.Collections;

type
  TFrmCadPeca = class(TForm)
    pnlTop: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnExcluir: TButton;
    pnlClient: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblPreco: TLabel;
    edtPreco: TEdit;
    lblEstoqueMax: TLabel;
    edtEstoqueMax: TEdit;
    lblIDFornecedor: TLabel;
    edtIDFornecedor: TEdit;
    GridPecas: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure GridPecasSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  private
    FController: TPecaController;
    FPecaAtual: TPecaModel;
    FListaPecas: TObjectList<TPecaModel>;
    procedure LimparCampos;
    procedure AtualizarGrid;
    procedure PreencherCampos(APeca: TPecaModel);
  public
  end;

var
  FrmCadPeca: TFrmCadPeca;

implementation

{$R *.dfm}

{ TFrmCadPeca }

procedure TFrmCadPeca.FormCreate(Sender: TObject);
begin
  FController := TPecaController.Create;
  FPecaAtual := TPecaModel.Create;
  FListaPecas := nil;

  GridPecas.Cells[0, 0] := 'ID';
  GridPecas.Cells[1, 0] := 'Código';
  GridPecas.Cells[2, 0] := 'Nome';
  GridPecas.Cells[3, 0] := 'Preço Venda';
  GridPecas.Cells[4, 0] := 'Estoque';
  GridPecas.Cells[5, 0] := 'Fornecedor';

  AtualizarGrid;
end;

procedure TFrmCadPeca.FormDestroy(Sender: TObject);
begin
  FPecaAtual.Free;
  FController.Free;
  if Assigned(FListaPecas) then
    FListaPecas.Free;
end;

procedure TFrmCadPeca.AtualizarGrid;
var
  i: Integer;
begin
  if Assigned(FListaPecas) then
    FListaPecas.Free;

  FListaPecas := FController.PesquisarGeral('');
  
  if FListaPecas.Count = 0 then
    GridPecas.RowCount := 2
  else
    GridPecas.RowCount := FListaPecas.Count + 1;

  for i := 0 to FListaPecas.Count - 1 do
  begin
    GridPecas.Cells[0, i+1] := IntToStr(FListaPecas[i].ID);
    GridPecas.Cells[1, i+1] := FListaPecas[i].Codigo;
    GridPecas.Cells[2, i+1] := FListaPecas[i].Nome;
    GridPecas.Cells[3, i+1] := FormatFloat('#,##0.00', FListaPecas[i].PrecoVenda);
    GridPecas.Cells[4, i+1] := FloatToStr(FListaPecas[i].QtdEstoque);
    GridPecas.Cells[5, i+1] := FListaPecas[i].NomeFornecedor;
  end;
end;

procedure TFrmCadPeca.LimparCampos;
begin
  FPecaAtual.ID := 0;
  edtCodigo.Clear;
  edtNome.Clear;
  edtPreco.Clear;
  edtEstoqueMax.Clear;
  edtIDFornecedor.Clear;
  edtCodigo.SetFocus;
end;

procedure TFrmCadPeca.PreencherCampos(APeca: TPecaModel);
begin
  FPecaAtual.ID := APeca.ID;
  edtCodigo.Text := APeca.Codigo;
  edtNome.Text := APeca.Nome;
  edtPreco.Text := FloatToStr(APeca.PrecoVenda);
  edtEstoqueMax.Text := FloatToStr(APeca.QtdMaxima);
  edtIDFornecedor.Text := IntToStr(APeca.IdFornecedor);
end;

procedure TFrmCadPeca.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmCadPeca.btnSalvarClick(Sender: TObject);
begin
  FPecaAtual.Codigo := edtCodigo.Text;
  FPecaAtual.Nome := edtNome.Text;
  FPecaAtual.PrecoVenda := StrToFloatDef(edtPreco.Text, 0);
  FPecaAtual.QtdMaxima := StrToFloatDef(edtEstoqueMax.Text, 0);
  FPecaAtual.IdFornecedor := StrToIntDef(edtIDFornecedor.Text, 0);

  if FPecaAtual.ID = 0 then
  begin
    if FController.Salvar(FPecaAtual) then
    begin
      ShowMessage('Peça salva com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end
  else
  begin
    if FController.Salvar(FPecaAtual) then
    begin
      ShowMessage('Peça atualizada com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end;
end;

procedure TFrmCadPeca.btnExcluirClick(Sender: TObject);
begin
  if FPecaAtual.ID > 0 then
  begin
    if MessageDlg('Tem certeza que deseja excluir a peça ' + FPecaAtual.Nome + '?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      if FController.Excluir(FPecaAtual.ID) then
      begin
        ShowMessage('Peça excluída!');
        LimparCampos;
        AtualizarGrid;
      end
      else
        ShowMessage('Erro: ' + FController.UltimoErro);
    end;
  end
  else
    ShowMessage('Selecione uma peça.');
end;

procedure TFrmCadPeca.GridPecasSelectCell(Sender: TObject; ACol,
  ARow: Integer; var CanSelect: Boolean);
begin
  if (ARow > 0) and Assigned(FListaPecas) and (ARow <= FListaPecas.Count) then
    PreencherCampos(FListaPecas[ARow - 1]);
end;

end.
