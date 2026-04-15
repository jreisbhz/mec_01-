unit uFrmEdicaoOS;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.StdCtrls, Vcl.Grids,
  uOSModel, uOSController, uServicoController, uServicoModel, uPecaController, uPecaModel;

type
  TFrmEdicaoOS = class(TForm)
    pnlBottom: TPanel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    lblTotal: TLabel;
    PageControl1: TPageControl;
    TabGeral: TTabSheet;
    TabServicos: TTabSheet;
    TabPecas: TTabSheet;
    lblIDCliente: TLabel;
    edtIDCliente: TEdit;
    lblIDVeiculo: TLabel;
    edtIDVeiculo: TEdit;
    lblStatus: TLabel;
    cbxStatus: TComboBox;
    lblDefeito: TLabel;
    memoDefeito: TMemo;
    lblIDServico: TLabel;
    edtIDServico: TEdit;
    lblQtd: TLabel;
    edtQtdSrv: TEdit;
    btnAddSrv: TButton;
    GridServicos: TStringGrid;
    lblIDPeca: TLabel;
    edtIDPeca: TEdit;
    lblQtdPeca: TLabel;
    edtQtdPeca: TEdit;
    btnAddPeca: TButton;
    GridPecas: TStringGrid;
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnAddSrvClick(Sender: TObject);
    procedure btnAddPecaClick(Sender: TObject);
  private
    FIdOSAbrir: Integer;
    FOSController: TOSController;
    FServicoController: TServicoController;
    FPecaController: TPecaController;
    FOSAtual: TOSModel;
    procedure AtualizarTotais;
    procedure DesenharGridServicos;
    procedure DesenharGridPecas;
    procedure CarregarOS;
  public
    property IdOSAbrir: Integer read FIdOSAbrir write FIdOSAbrir;
  end;

var
  FrmEdicaoOS: TFrmEdicaoOS;

implementation

{$R *.dfm}

procedure TFrmEdicaoOS.FormShow(Sender: TObject);
begin
  FOSController := TOSController.Create;
  FServicoController := TServicoController.Create;
  FPecaController := TPecaController.Create;
  FOSAtual := nil;
  
  PageControl1.ActivePageIndex := 0;
  
  GridServicos.Cells[0,0] := 'ID Servico';
  GridServicos.Cells[1,0] := 'Descricao';
  GridServicos.Cells[2,0] := 'Qtde';
  GridServicos.Cells[3,0] := 'Vlr Unit.';
  GridServicos.Cells[4,0] := 'Vlr Total';
  
  GridPecas.Cells[0,0] := 'ID Peca';
  GridPecas.Cells[1,0] := 'Noma da Peca';
  GridPecas.Cells[2,0] := 'Qtde';
  GridPecas.Cells[3,0] := 'Vlr Unit.';
  GridPecas.Cells[4,0] := 'Vlr Total';

  CarregarOS;
end;

procedure TFrmEdicaoOS.FormDestroy(Sender: TObject);
begin
  if Assigned(FOSAtual) then FOSAtual.Free;
  FOSController.Free;
  FServicoController.Free;
  FPecaController.Free;
end;

procedure TFrmEdicaoOS.CarregarOS;
begin
  if FIdOSAbrir > 0 then
  begin
    FOSAtual := FOSController.BuscarCompleta(FIdOSAbrir); // Trás tudo com Servicos e Pecas
    if FOSAtual = nil then
    begin
      ShowMessage('Erro: O.S. não encontrada.');
      Close;
      Exit;
    end;
    
    Caption := 'Edição O.S. Lançada N° ' + FOSAtual.Numero;
    edtIDCliente.Text := IntToStr(FOSAtual.IdCliente);
    edtIDVeiculo.Text := IntToStr(FOSAtual.IdVeiculo);
    cbxStatus.ItemIndex := Ord(FOSAtual.Status);
    memoDefeito.Text := FOSAtual.DefeitoRelatado;
  end
  else
  begin
    Caption := 'Nova O.S. - Inserção';
    FOSAtual := TOSModel.Create;
    FOSAtual.Status := ossAberta;
    cbxStatus.ItemIndex := 0;
  end;
  
  DesenharGridServicos;
  DesenharGridPecas;
  AtualizarTotais;
end;

procedure TFrmEdicaoOS.AtualizarTotais;
begin
  FOSAtual.RecalcularTotais;
  lblTotal.Caption := 'Total Geral: R$ ' + FormatFloat('#,##0.00', FOSAtual.ValorTotal);
end;

procedure TFrmEdicaoOS.DesenharGridServicos;
var
  i: Integer;
begin
  if FOSAtual.Servicos.Count = 0 then
    GridServicos.RowCount := 2
  else
    GridServicos.RowCount := FOSAtual.Servicos.Count + 1;
    
  for i := 0 to FOSAtual.Servicos.Count - 1 do
  begin
    GridServicos.Cells[0, i+1] := IntToStr(FOSAtual.Servicos[i].IdServico);
    GridServicos.Cells[1, i+1] := FOSAtual.Servicos[i].Descricao;
    GridServicos.Cells[2, i+1] := FloatToStr(FOSAtual.Servicos[i].Quantidade);
    GridServicos.Cells[3, i+1] := FormatFloat('#,##0.00', FOSAtual.Servicos[i].ValorUnit);
    GridServicos.Cells[4, i+1] := FormatFloat('#,##0.00', FOSAtual.Servicos[i].ValorCalc);
  end;
end;

procedure TFrmEdicaoOS.DesenharGridPecas;
var
  i: Integer;
begin
  if FOSAtual.Pecas.Count = 0 then
    GridPecas.RowCount := 2
  else
    GridPecas.RowCount := FOSAtual.Pecas.Count + 1;
    
  for i := 0 to FOSAtual.Pecas.Count - 1 do
  begin
    GridPecas.Cells[0, i+1] := IntToStr(FOSAtual.Pecas[i].IdPeca);
    GridPecas.Cells[1, i+1] := FOSAtual.Pecas[i].Descricao;
    GridPecas.Cells[2, i+1] := FloatToStr(FOSAtual.Pecas[i].Quantidade);
    GridPecas.Cells[3, i+1] := FormatFloat('#,##0.00', FOSAtual.Pecas[i].ValorUnit);
    GridPecas.Cells[4, i+1] := FormatFloat('#,##0.00', FOSAtual.Pecas[i].ValorCalc);
  end;
end;

procedure TFrmEdicaoOS.btnCancelarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmEdicaoOS.btnAddSrvClick(Sender: TObject);
var
  SrvBD: TServicoModel;
  NovoItem: TItemServicoOS;
begin
  if edtIDServico.Text = '' then
  begin
    ShowMessage('Informe o ID do Serviço (da tabela)');
    Exit;
  end;
  
  SrvBD := FServicoController.BuscarPorID(StrToInt(edtIDServico.Text));
  if SrvBD = nil then
  begin
    ShowMessage('Serviço não encontrado na base de dados!');
    Exit;
  end;
  
  NovoItem := TItemServicoOS.Create;
  NovoItem.IdServico := SrvBD.ID;
  NovoItem.Descricao := SrvBD.Nome;
  NovoItem.ValorUnit := SrvBD.Valor;
  NovoItem.Quantidade := StrToFloatDef(edtQtdSrv.Text, 1);
  NovoItem.Status := ssPendente;
  NovoItem.ValorTotal := NovoItem.ValorCalc;
  
  FOSAtual.Servicos.Add(NovoItem);
  SrvBD.Free; // Libera do select db temporario
  
  DesenharGridServicos;
  AtualizarTotais;
  
  edtIDServico.Clear;
  edtQtdSrv.Text := '1';
end;

procedure TFrmEdicaoOS.btnAddPecaClick(Sender: TObject);
var
  PecaBD: TPecaModel;
  NovoItem: TItemPecaOS;
begin
  if edtIDPeca.Text = '' then
  begin
    ShowMessage('Informe o ID da Peça');
    Exit;
  end;
  
  PecaBD := FPecaController.BuscarPorID(StrToInt(edtIDPeca.Text));
  if PecaBD = nil then
  begin
    ShowMessage('Peça não encontrada!');
    Exit;
  end;
  
  // Validacao de Estoque Visual
  if PecaBD.QtdEstoque < StrToFloatDef(edtQtdPeca.Text, 1) then
  begin
    if MessageDlg('Atenção: A peça não tem saldo no estoque! Deseja forçar entrada?',
        mtWarning, [mbYes, mbNo], 0) = mrNo then
    begin
      PecaBD.Free;
      Exit;
    end;
  end;
  
  NovoItem := TItemPecaOS.Create;
  NovoItem.IdPeca := PecaBD.ID;
  NovoItem.Descricao := PecaBD.Nome;
  NovoItem.ValorUnit := PecaBD.PrecoVenda;
  NovoItem.Quantidade := StrToFloatDef(edtQtdPeca.Text, 1);
  NovoItem.ValorTotal := NovoItem.ValorCalc;
  
  FOSAtual.Pecas.Add(NovoItem);
  PecaBD.Free;
  
  DesenharGridPecas;
  AtualizarTotais;
  
  edtIDPeca.Clear;
  edtQtdPeca.Text := '1';
end;

procedure TFrmEdicaoOS.btnSalvarClick(Sender: TObject);
begin
  FOSAtual.IdCliente := StrToIntDef(edtIDCliente.Text, 0);
  FOSAtual.IdVeiculo := StrToIntDef(edtIDVeiculo.Text, 0);
  FOSAtual.Status := TOSStatus(cbxStatus.ItemIndex);
  FOSAtual.DefeitoRelatado := memoDefeito.Text;
  
  // O OS Controller faz Insert e percorre TObjectList atualizando OS_ITENS_...
  if FOSController.SalvarOS(FOSAtual) then
  begin
    ShowMessage('Ordem de serviço enviada e salva com sucesso!');
    Close;
  end
  else
    ShowMessage('Falha ao salvar OS: ' + FOSController.UltimoErro);
end;

end.
