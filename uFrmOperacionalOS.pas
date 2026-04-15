unit uFrmOperacionalOS;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids,
  uOSController, uOSModel, System.Generics.Collections;

type
  TFrmOperacionalOS = class(TForm)
    pnlTop: TPanel;
    btnNovaOS: TButton;
    btnEditarOS: TButton;
    btnAtualizar: TButton;
    GridOS: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovaOSClick(Sender: TObject);
    procedure btnEditarOSClick(Sender: TObject);
    procedure btnAtualizarClick(Sender: TObject);
  private
    FController: TOSController;
    FListaOS: TObjectList<TOSModel>;
    procedure AtualizarGrid;
  public
  end;

var
  FrmOperacionalOS: TFrmOperacionalOS;

implementation

uses uFrmEdicaoOS; // Para podermos abrir a tela de edição!

{$R *.dfm}

{ TFrmOperacionalOS }

procedure TFrmOperacionalOS.FormCreate(Sender: TObject);
begin
  FController := TOSController.Create;
  FListaOS := nil;

  GridOS.Cells[0, 0] := 'Num OS';
  GridOS.Cells[1, 0] := 'Placa';
  GridOS.Cells[2, 0] := 'Cliente';
  GridOS.Cells[3, 0] := 'Status';
  GridOS.Cells[4, 0] := 'Data Abertura';
  GridOS.Cells[5, 0] := 'Vlr. Peças';
  GridOS.Cells[6, 0] := 'Vlr. Serviços';
  GridOS.Cells[7, 0] := 'Total';

  AtualizarGrid;
end;

procedure TFrmOperacionalOS.FormDestroy(Sender: TObject);
begin
  FController.Free;
  if Assigned(FListaOS) then
    FListaOS.Free;
end;

procedure TFrmOperacionalOS.AtualizarGrid;
var
  i: Integer;
begin
  if Assigned(FListaOS) then
    FListaOS.Free;

  // Vamos listar as OS Abertas ou Em Andamento. Idealmente fariamos um filtro.
  try
    FListaOS := FController.ListarAbertas; // Ajuste no model se precisar de tudo
    
    if FListaOS.Count = 0 then
      GridOS.RowCount := 2
    else
      GridOS.RowCount := FListaOS.Count + 1;

    for i := 0 to FListaOS.Count - 1 do
    begin
      GridOS.Cells[0, i+1] := FListaOS[i].Numero;
      GridOS.Cells[1, i+1] := FListaOS[i].Placa;
      GridOS.Cells[2, i+1] := FListaOS[i].NomeCliente;
      GridOS.Cells[3, i+1] := FListaOS[i].StatusDescricao;
      GridOS.Cells[4, i+1] := DateTimeToStr(FListaOS[i].DtAbertura);
      GridOS.Cells[5, i+1] := FormatFloat('#,##0.00', FListaOS[i].ValorPecas);
      GridOS.Cells[6, i+1] := FormatFloat('#,##0.00', FListaOS[i].ValorServicos);
      GridOS.Cells[7, i+1] := FormatFloat('#,##0.00', FListaOS[i].ValorTotal);
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao carregar OS: ' + E.Message);
  end;
end;

procedure TFrmOperacionalOS.btnAtualizarClick(Sender: TObject);
begin
  AtualizarGrid;
end;

procedure TFrmOperacionalOS.btnNovaOSClick(Sender: TObject);
begin
  FrmEdicaoOS := TFrmEdicaoOS.Create(Self);
  try
    FrmEdicaoOS.IdOSAbrir := 0; // 0 significa Inserção
    FrmEdicaoOS.ShowModal;
    AtualizarGrid;
  finally
    FrmEdicaoOS.Free;
  end;
end;

procedure TFrmOperacionalOS.btnEditarOSClick(Sender: TObject);
var
  IdLocalizado: Integer;
begin
  if GridOS.Row > 0 then
  begin
    if (Assigned(FListaOS)) and (GridOS.Row <= FListaOS.Count) then
    begin
      IdLocalizado := FListaOS[GridOS.Row - 1].ID;
      
      FrmEdicaoOS := TFrmEdicaoOS.Create(Self);
      try
        FrmEdicaoOS.IdOSAbrir := IdLocalizado;
        FrmEdicaoOS.ShowModal;
        AtualizarGrid;
      finally
        FrmEdicaoOS.Free;
      end;
    end;
  end
  else
    ShowMessage('Selecione uma Ordem de Serviço na grade.');
end;

end.
