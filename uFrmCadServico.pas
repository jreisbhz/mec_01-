unit uFrmCadServico;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids,
  uServicoController, uServicoModel, System.Generics.Collections;

type
  TFrmCadServico = class(TForm)
    pnlTop: TPanel;
    btnNovo: TButton;
    btnSalvar: TButton;
    btnExcluir: TButton;
    pnlClient: TPanel;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    lblNome: TLabel;
    edtNome: TEdit;
    lblValor: TLabel;
    edtValor: TEdit;
    lblTempoMinutos: TLabel;
    edtTempoMinutos: TEdit;
    lblIDCategoria: TLabel;
    edtIDCategoria: TEdit;
    GridServicos: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure GridServicosSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  private
    FController: TServicoController;
    FServicoAtual: TServicoModel;
    FListaServicos: TObjectList<TServicoModel>;
    procedure LimparCampos;
    procedure AtualizarGrid;
    procedure PreencherCampos(AServico: TServicoModel);
  public
  end;

var
  FrmCadServico: TFrmCadServico;

implementation

{$R *.dfm}

{ TFrmCadServico }

procedure TFrmCadServico.FormCreate(Sender: TObject);
begin
  FController := TServicoController.Create;
  FServicoAtual := TServicoModel.Create;
  FListaServicos := nil;

  GridServicos.Cells[0, 0] := 'ID';
  GridServicos.Cells[1, 0] := 'Código';
  GridServicos.Cells[2, 0] := 'Nome';
  GridServicos.Cells[3, 0] := 'Valor';
  GridServicos.Cells[4, 0] := 'Tempo(min)';
  GridServicos.Cells[5, 0] := 'Categoria';

  AtualizarGrid;
end;

procedure TFrmCadServico.FormDestroy(Sender: TObject);
begin
  FServicoAtual.Free;
  FController.Free;
  if Assigned(FListaServicos) then
    FListaServicos.Free;
end;

procedure TFrmCadServico.AtualizarGrid;
var
  i: Integer;
begin
  if Assigned(FListaServicos) then
    FListaServicos.Free;

  FListaServicos := FController.PesquisarGeral('');
  
  if FListaServicos.Count = 0 then
    GridServicos.RowCount := 2
  else
    GridServicos.RowCount := FListaServicos.Count + 1;

  for i := 0 to FListaServicos.Count - 1 do
  begin
    GridServicos.Cells[0, i+1] := IntToStr(FListaServicos[i].ID);
    GridServicos.Cells[1, i+1] := FListaServicos[i].Codigo;
    GridServicos.Cells[2, i+1] := FListaServicos[i].Nome;
    GridServicos.Cells[3, i+1] := FormatFloat('#,##0.00', FListaServicos[i].Valor);
    GridServicos.Cells[4, i+1] := IntToStr(FListaServicos[i].TempoMinutos);
    GridServicos.Cells[5, i+1] := FListaServicos[i].NomeCategoria;
  end;
end;

procedure TFrmCadServico.LimparCampos;
begin
  FServicoAtual.ID := 0;
  edtCodigo.Clear;
  edtNome.Clear;
  edtValor.Clear;
  edtTempoMinutos.Clear;
  edtIDCategoria.Clear;
  edtCodigo.SetFocus;
end;

procedure TFrmCadServico.PreencherCampos(AServico: TServicoModel);
begin
  FServicoAtual.ID := AServico.ID;
  edtCodigo.Text := AServico.Codigo;
  edtNome.Text := AServico.Nome;
  edtValor.Text := FloatToStr(AServico.Valor);
  edtTempoMinutos.Text := IntToStr(AServico.TempoMinutos);
  edtIDCategoria.Text := IntToStr(AServico.IdCategoria);
end;

procedure TFrmCadServico.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmCadServico.btnSalvarClick(Sender: TObject);
begin
  FServicoAtual.Codigo := edtCodigo.Text;
  FServicoAtual.Nome := edtNome.Text;
  FServicoAtual.Valor := StrToFloatDef(edtValor.Text, 0);
  FServicoAtual.TempoMinutos := StrToIntDef(edtTempoMinutos.Text, 0);
  FServicoAtual.IdCategoria := StrToIntDef(edtIDCategoria.Text, 0);
  // Obs: a categoria no mysql deve existir, senao da foreign key error, 
  // recomendamos testar colocando pelo menos ID=1 ou criar validacao extra aqui se necessario.

  if FServicoAtual.ID = 0 then
  begin
    if FController.Salvar(FServicoAtual) then
    begin
      ShowMessage('Serviço criado com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end
  else
  begin
    if FController.Salvar(FServicoAtual) then
    begin
      ShowMessage('Serviço atualizado com sucesso!');
      LimparCampos;
      AtualizarGrid;
    end
    else
      ShowMessage('Erro: ' + FController.UltimoErro);
  end;
end;

procedure TFrmCadServico.btnExcluirClick(Sender: TObject);
begin
  if FServicoAtual.ID > 0 then
  begin
    if MessageDlg('Tem certeza que deseja excluir o serviço ' + FServicoAtual.Nome + '?',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      if FController.Excluir(FServicoAtual.ID) then
      begin
        ShowMessage('Serviço excluído!');
        LimparCampos;
        AtualizarGrid;
      end
      else
        ShowMessage('Erro: ' + FController.UltimoErro);
    end;
  end
  else
    ShowMessage('Selecione um serviço.');
end;

procedure TFrmCadServico.GridServicosSelectCell(Sender: TObject; ACol,
  ARow: Integer; var CanSelect: Boolean);
begin
  if (ARow > 0) and Assigned(FListaServicos) and (ARow <= FListaServicos.Count) then
    PreencherCampos(FListaServicos[ARow - 1]);
end;

end.
