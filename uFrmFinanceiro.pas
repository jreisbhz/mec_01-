unit uFrmFinanceiro;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Grids,
  uFinanceiroController, uFinanceiroModel, System.Generics.Collections;

type
  TFrmFinanceiro = class(TForm)
    PageControl1: TPageControl;
    TabReceber: TTabSheet;
    pnlTopReceber: TPanel;
    btnNovoReceber: TButton;
    btnRealizarBaixa: TButton;
    GridReceber: TStringGrid;
    TabPagar: TTabSheet;
    pnlTopPagar: TPanel;
    btnNovoPagar: TButton;
    btnBaixarPagar: TButton;
    GridPagar: TStringGrid;
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    FReceberController: TContaReceberController;
    FPagarController: TContaPagarController;
    procedure DesenharGridReceber;
    procedure DesenharGridPagar;
  public
  end;

var
  FrmFinanceiro: TFrmFinanceiro;

implementation

{$R *.dfm}

procedure TFrmFinanceiro.FormShow(Sender: TObject);
begin
  FReceberController := TContaReceberController.Create;
  FPagarController := TContaPagarController.Create;

  GridReceber.Cells[0,0] := 'ID';
  GridReceber.Cells[1,0] := 'Descrição';
  GridReceber.Cells[2,0] := 'Cliente';
  GridReceber.Cells[3,0] := 'Valor';
  GridReceber.Cells[4,0] := 'Vencimento';
  GridReceber.Cells[5,0] := 'Status';

  GridPagar.Cells[0,0] := 'ID';
  GridPagar.Cells[1,0] := 'Descrição';
  GridPagar.Cells[2,0] := 'Fornecedor';
  GridPagar.Cells[3,0] := 'Valor';
  GridPagar.Cells[4,0] := 'Vencimento';
  GridPagar.Cells[5,0] := 'Status';

  DesenharGridReceber;
  DesenharGridPagar;
end;

procedure TFrmFinanceiro.FormDestroy(Sender: TObject);
begin
  FReceberController.Free;
  FPagarController.Free;
end;

procedure TFrmFinanceiro.DesenharGridReceber;
var
  Lista: TObjectList<TContaReceberModel>;
  i: Integer;
begin
  try
    Lista := FReceberController.ListarAbertos;
    if Assigned(Lista) then
    begin
      if Lista.Count = 0 then
        GridReceber.RowCount := 2
      else
        GridReceber.RowCount := Lista.Count + 1;

      for i := 0 to Lista.Count - 1 do
      begin
        GridReceber.Cells[0, i+1] := IntToStr(Lista[i].ID);
        GridReceber.Cells[1, i+1] := Lista[i].Descricao;
        GridReceber.Cells[2, i+1] := Lista[i].NomeCliente;
        GridReceber.Cells[3, i+1] := FormatFloat('#,##0.00', Lista[i].Valor);
        GridReceber.Cells[4, i+1] := DateToStr(Lista[i].DtVencimento);
        GridReceber.Cells[5, i+1] := StatusContaToStr(Lista[i].Status);
      end;
      Lista.Free;
    end;
  except
    on E: Exception do ShowMessage('Erro Receber: ' + E.Message);
  end;
end;

procedure TFrmFinanceiro.DesenharGridPagar;
var
  Lista: TObjectList<TContaPagarModel>;
  i: Integer;
begin
  try
    Lista := FPagarController.ListarAbertos;
    if Assigned(Lista) then
    begin
      if Lista.Count = 0 then
        GridPagar.RowCount := 2
      else
        GridPagar.RowCount := Lista.Count + 1;

      for i := 0 to Lista.Count - 1 do
      begin
        GridPagar.Cells[0, i+1] := IntToStr(Lista[i].ID);
        GridPagar.Cells[1, i+1] := Lista[i].Descricao;
        GridPagar.Cells[2, i+1] := Lista[i].NomeFornecedor;
        GridPagar.Cells[3, i+1] := FormatFloat('#,##0.00', Lista[i].Valor);
        GridPagar.Cells[4, i+1] := DateToStr(Lista[i].DtVencimento);
        GridPagar.Cells[5, i+1] := StatusContaToStr(Lista[i].Status);
      end;
      Lista.Free;
    end;
  except
    on E: Exception do ShowMessage('Erro Pagar: ' + E.Message);
  end;
end;

end.
