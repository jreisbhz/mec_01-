unit uFornecedorModel;
{
  NoMe Oficina - Model e DAO de Fornecedores
  Padrão MVC — Camada Model
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.Math, System.Variants,
  FireDAC.Comp.Client, FireDAC.Stan.Param,
  uModelBase, uConexaoDB;

type

  { TFornecedorModel - Representa a entidade Fornecedor }
  TFornecedorModel = class(TModelBase)
  private
    FRazaoSocial    : string;
    FNomeFantasia   : string;
    FCNPJ           : string;
    FIE             : string;
    FEmail          : string;
    FFone           : string;
    FCelular        : string;
    FContato        : string;
    FCEP            : string;
    FLogradouro     : string;
    FNumero         : string;
    FComplemento    : string;
    FBairro         : string;
    FCidade         : string;
    FEstado         : string;
    FObservacao     : string;
    FDtCriacao      : TDateTime;
  protected
    procedure DoValidar; override;
  public
    constructor Create; override;
    function CNPJFormatado: string;
    function NomeExibicao: string;
    property RazaoSocial    : string    read FRazaoSocial    write FRazaoSocial;
    property NomeFantasia   : string    read FNomeFantasia   write FNomeFantasia;
    property CNPJ           : string    read FCNPJ           write FCNPJ;
    property IE             : string    read FIE             write FIE;
    property Email          : string    read FEmail          write FEmail;
    property Fone           : string    read FFone           write FFone;
    property Celular        : string    read FCelular        write FCelular;
    property Contato        : string    read FContato        write FContato;
    property CEP            : string    read FCEP            write FCEP;
    property Logradouro     : string    read FLogradouro     write FLogradouro;
    property Numero         : string    read FNumero         write FNumero;
    property Complemento    : string    read FComplemento    write FComplemento;
    property Bairro         : string    read FBairro         write FBairro;
    property Cidade         : string    read FCidade         write FCidade;
    property Estado         : string    read FEstado         write FEstado;
    property Observacao     : string    read FObservacao     write FObservacao;
    property DtCriacao      : TDateTime read FDtCriacao      write FDtCriacao;
  end;

  { TFornecedorDAO - Acesso a dados para Fornecedores }
  TFornecedorDAO = class(TDAOBase<TFornecedorModel>)
  protected
    procedure MapearParaObjeto(qry: TFDQuery; AObj: TFornecedorModel); override;
    procedure MapearParaQuery(AObj: TFornecedorModel; qry: TFDQuery); override;
    function QueryParaLista(qry: TFDQuery): TObjectList<TFornecedorModel>; override;
  public
    constructor Create; reintroduce;
    function Inserir(AObj: TFornecedorModel): TID; override;
    function Atualizar(AObj: TFornecedorModel): Boolean; override;
    function BuscarPorCNPJ(const ACNPJ: string): TFornecedorModel;
    function BuscarPorRazaoSocial(const ARazao: string): TObjectList<TFornecedorModel>;
    function PesquisarGeral(const ATexto: string): TObjectList<TFornecedorModel>;
    function CNPJJaCadastrado(const ACNPJ: string; AIdIgnorar: TID = 0): Boolean;
  end;

implementation

{ TFornecedorModel }

constructor TFornecedorModel.Create;
begin
  inherited Create;
  FDtCriacao := Now;
end;

procedure TFornecedorModel.DoValidar;
begin
  CampoObrigatorio(FRazaoSocial, 'Razão Social');
  TamanhoMaximo(FRazaoSocial, 150, 'Razão Social');
  TamanhoMaximo(FNomeFantasia, 150, 'Nome Fantasia');
  TamanhoMaximo(FCNPJ, 18, 'CNPJ');
  TamanhoMaximo(FEmail, 150, 'E-mail');

  if FEmail <> '' then
    if Pos('@', FEmail) = 0 then
      AdicionarErro('Email', 'E-mail inválido.');
end;

function TFornecedorModel.CNPJFormatado: string;
var
  s: string;
begin
  s := FCNPJ.Replace('.','').Replace('-','').Replace('/','').Replace(' ','');
  if Length(s) = 14 then
    Result := Format('%s.%s.%s/%s-%s',
      [Copy(s,1,2), Copy(s,3,3), Copy(s,6,3), Copy(s,9,4), Copy(s,13,2)])
  else
    Result := FCNPJ;
end;

function TFornecedorModel.NomeExibicao: string;
begin
  if FNomeFantasia <> '' then
    Result := FNomeFantasia
  else
    Result := FRazaoSocial;
end;

{ TFornecedorDAO }

constructor TFornecedorDAO.Create;
begin
  inherited Create('tb_fornecedor');
end;

procedure TFornecedorDAO.MapearParaObjeto(qry: TFDQuery; AObj: TFornecedorModel);
begin
  AObj.ID            := qry.FieldByName('id').AsInteger;
  AObj.RazaoSocial   := qry.FieldByName('razao_social').AsString;
  AObj.NomeFantasia  := qry.FieldByName('nome_fantasia').AsString;
  AObj.CNPJ          := qry.FieldByName('cnpj').AsString;
  AObj.IE            := qry.FieldByName('ie').AsString;
  AObj.Email         := qry.FieldByName('email').AsString;
  AObj.Fone          := qry.FieldByName('fone').AsString;
  AObj.Celular       := qry.FieldByName('celular').AsString;
  AObj.Contato       := qry.FieldByName('contato').AsString;
  AObj.CEP           := qry.FieldByName('cep').AsString;
  AObj.Logradouro    := qry.FieldByName('logradouro').AsString;
  AObj.Numero        := qry.FieldByName('numero').AsString;
  AObj.Complemento   := qry.FieldByName('complemento').AsString;
  AObj.Bairro        := qry.FieldByName('bairro').AsString;
  AObj.Cidade        := qry.FieldByName('cidade').AsString;
  AObj.Estado        := qry.FieldByName('estado').AsString;
  AObj.Observacao    := qry.FieldByName('observacao').AsString;
  AObj.Ativo         := qry.FieldByName('ativo').AsBoolean;
  AObj.DtCriacao     := qry.FieldByName('dt_criacao').AsDateTime;
end;

procedure TFornecedorDAO.MapearParaQuery(AObj: TFornecedorModel; qry: TFDQuery);
begin
  qry.ParamByName('razao_social').AsString   := Trim(AObj.RazaoSocial);
  qry.ParamByName('nome_fantasia').AsString  := AObj.NomeFantasia;
  qry.ParamByName('cnpj').AsString           := AObj.CNPJ;
  qry.ParamByName('ie').AsString             := AObj.IE;
  qry.ParamByName('email').AsString          := AObj.Email;
  qry.ParamByName('fone').AsString           := AObj.Fone;
  qry.ParamByName('celular').AsString        := AObj.Celular;
  qry.ParamByName('contato').AsString        := AObj.Contato;
  qry.ParamByName('cep').AsString            := AObj.CEP;
  qry.ParamByName('logradouro').AsString     := AObj.Logradouro;
  qry.ParamByName('numero').AsString         := AObj.Numero;
  qry.ParamByName('complemento').AsString    := AObj.Complemento;
  qry.ParamByName('bairro').AsString         := AObj.Bairro;
  qry.ParamByName('cidade').AsString         := AObj.Cidade;
  qry.ParamByName('estado').AsString         := AObj.Estado;
  qry.ParamByName('observacao').AsString     := AObj.Observacao;
  qry.ParamByName('ativo').AsInteger         := IfThen(AObj.Ativo, 1, 0);
end;

function TFornecedorDAO.QueryParaLista(qry: TFDQuery): TObjectList<TFornecedorModel>;
var
  obj: TFornecedorModel;
begin
  Result := TObjectList<TFornecedorModel>.Create(True);
  while not qry.Eof do
  begin
    obj := TFornecedorModel.Create;
    MapearParaObjeto(qry, obj);
    Result.Add(obj);
    qry.Next;
  end;
end;

function TFornecedorDAO.Inserir(AObj: TFornecedorModel): TID;
var
  qry: TFDQuery;
const
  SQL =
    'INSERT INTO tb_fornecedor ' +
    '  (razao_social, nome_fantasia, cnpj, ie, email, fone, celular, ' +
    '   contato, cep, logradouro, numero, complemento, bairro, ' +
    '   cidade, estado, observacao, ativo) ' +
    'VALUES ' +
    '  (:razao_social, :nome_fantasia, :cnpj, :ie, :email, :fone, :celular, ' +
    '   :contato, :cep, :logradouro, :numero, :complemento, :bairro, ' +
    '   :cidade, :estado, :observacao, :ativo)';
begin
  Result := 0;
  qry := CriarQuery;
  try
    qry.SQL.Text := SQL;
    MapearParaQuery(AObj, qry);
    qry.ExecSQL;
    Result := qry.Connection.GetLastAutoGenValue('');
    AObj.ID := Result;
  finally
    qry.Free;
  end;
end;

function TFornecedorDAO.Atualizar(AObj: TFornecedorModel): Boolean;
var
  qry: TFDQuery;
const
  SQL =
    'UPDATE tb_fornecedor SET ' +
    '  razao_social = :razao_social, nome_fantasia = :nome_fantasia, ' +
    '  cnpj = :cnpj, ie = :ie, email = :email, fone = :fone, ' +
    '  celular = :celular, contato = :contato, cep = :cep, ' +
    '  logradouro = :logradouro, numero = :numero, complemento = :complemento, ' +
    '  bairro = :bairro, cidade = :cidade, estado = :estado, ' +
    '  observacao = :observacao, ativo = :ativo ' +
    'WHERE id = :id';
begin
  qry := CriarQuery;
  try
    qry.SQL.Text := SQL;
    MapearParaQuery(AObj, qry);
    qry.ParamByName('id').AsInteger := AObj.ID;
    qry.ExecSQL;
    Result := qry.RowsAffected > 0;
  finally
    qry.Free;
  end;
end;

function TFornecedorDAO.BuscarPorCNPJ(const ACNPJ: string): TFornecedorModel;
var
  qry: TFDQuery;
  cnpjLimpo: string;
begin
  Result := nil;
  cnpjLimpo := ACNPJ.Replace('.','').Replace('-','').Replace('/','').Replace(' ','');
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_fornecedor ' +
      'WHERE REPLACE(REPLACE(REPLACE(cnpj,''.'',''''),''-'',''''),''/'','''') = :cnpj ' +
      'LIMIT 1';
    qry.ParamByName('cnpj').AsString := cnpjLimpo;
    qry.Open;
    if not qry.IsEmpty then
    begin
      Result := TFornecedorModel.Create;
      MapearParaObjeto(qry, Result);
    end;
  finally
    qry.Free;
  end;
end;

function TFornecedorDAO.BuscarPorRazaoSocial(const ARazao: string): TObjectList<TFornecedorModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_fornecedor ' +
      'WHERE ativo = 1 AND (razao_social LIKE :t OR nome_fantasia LIKE :t) ' +
      'ORDER BY razao_social LIMIT 100';
    qry.ParamByName('t').AsString := '%' + ARazao + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TFornecedorDAO.PesquisarGeral(const ATexto: string): TObjectList<TFornecedorModel>;
var
  qry: TFDQuery;
begin
  qry := CriarQuery;
  try
    qry.SQL.Text :=
      'SELECT * FROM tb_fornecedor WHERE ativo = 1 ' +
      'AND (razao_social LIKE :t OR nome_fantasia LIKE :t ' +
      '     OR cnpj LIKE :t OR contato LIKE :t OR fone LIKE :t) ' +
      'ORDER BY razao_social LIMIT 100';
    qry.ParamByName('t').AsString := '%' + ATexto + '%';
    qry.Open;
    Result := QueryParaLista(qry);
  finally
    qry.Free;
  end;
end;

function TFornecedorDAO.CNPJJaCadastrado(const ACNPJ: string;
  AIdIgnorar: TID): Boolean;
var
  forn: TFornecedorModel;
begin
  Result := False;
  if ACNPJ = '' then Exit;
  forn := BuscarPorCNPJ(ACNPJ);
  if Assigned(forn) then
  begin
    Result := (AIdIgnorar = 0) or (forn.ID <> AIdIgnorar);
    forn.Free;
  end;
end;

end.
